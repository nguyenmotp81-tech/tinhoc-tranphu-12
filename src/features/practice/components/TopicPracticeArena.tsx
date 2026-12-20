import {
  ArrowLeft,
  ArrowRight,
  BookOpen,
  CheckCircle2,
  ClipboardList,
  Code2,
  RefreshCw,
  RotateCcw,
  Send,
  Sparkles,
  Trophy,
  XCircle,
} from 'lucide-react';
import { useEffect, useMemo, useRef, useState } from 'react';
import { Link } from 'react-router-dom';
import { EmptyState } from '@/components/common/EmptyState';
import { ErrorState } from '@/components/common/ErrorState';
import { MarkdownRenderer } from '@/components/common/MarkdownRenderer';
import { OptionText } from '@/components/common/OptionText';
import { Badge } from '@/components/ui/Badge';
import { Button } from '@/components/ui/Button';
import { Card, CardContent, CardHeader } from '@/components/ui/Card';
import { Skeleton } from '@/components/ui/Skeleton';
import { useToast } from '@/components/ui/useToast';
import { COGNITIVE_LEVEL_LABELS } from '@/lib/constants';
import { getErrorMessage } from '@/lib/utils';
import type {
  CognitiveLevel,
  McqAnswer,
  McqOption,
  PracticeSubmitResponse,
  QuestionAnswer,
  QuestionType,
  TrueFalseAnswer,
  TrueFalseOption,
} from '@/types/domain';
import {
  usePracticeGroupQuestions,
  usePracticeGroups,
  useSubmitPracticeAnswer,
  useTopicPracticeQuestions,
} from '../hooks/usePractice';
import type {
  CodeLanguageFilter,
  PracticeMode,
  PracticeQuestionItem,
} from '../services/practiceService';

interface TopicPracticeArenaProps {
  /** null = luyện ngẫu nhiên trên mọi chủ đề */
  topicId: string | null;
  topicCode?: string;
  topicTitle?: string;
  compactHeader?: boolean;
}

const SESSION_SIZES = [10, 20, 30, 50] as const;

/** Chỉ các chủ đề Mạng (12-B), Chủ đề F (10-F, 11-F, 12-F), F-ICT và F-CS mới có dạng câu Đúng/Sai theo ma trận đề TN THPT. */
const TRUE_FALSE_TOPIC_CODES = new Set([
  '12-B',
  '10-F',
  '11-F',
  '12-F',
  '11-F-ICT',
  '12-F-ICT',
  '11-F-CS',
  '12-F-CS',
]);

const CODE_LANGUAGE_LABELS: Record<CodeLanguageFilter, string> = {
  any: 'Mọi đoạn mã',
  html: 'HTML',
  css: 'CSS',
  python: 'Python',
  sql: 'SQL',
};

/** Điểm tối đa theo thang đề thi: trắc nghiệm 0,25đ; Đúng/Sai 1,00đ. */
const MAX_POINTS: Record<QuestionType, number> = {
  mcq: 0.25,
  true_false_group: 1,
};

function detectCodeLanguage(contentMd: string): Exclude<CodeLanguageFilter, 'any'> | null {
  const match = /```(html|css|python|sql)\b/i.exec(contentMd);
  return match ? (match[1].toLowerCase() as Exclude<CodeLanguageFilter, 'any'>) : null;
}

function isAnswerComplete(q: PracticeQuestionItem, answer: QuestionAnswer | undefined): boolean {
  if (!answer) return false;
  if (q.question_type === 'mcq') return Boolean((answer as McqAnswer).answer);
  const tf = answer as TrueFalseAnswer;
  return (['a', 'b', 'c', 'd'] as const).every((k) => typeof tf[k] === 'boolean');
}

function formatPoints(value: number): string {
  return value.toLocaleString('vi-VN', {
    minimumFractionDigits: 2,
    maximumFractionDigits: 2,
  });
}

function TheoryLink({ feedback }: { feedback: PracticeSubmitResponse }) {
  const topic = feedback.topic;
  if (!topic) return null;
  const lesson = feedback.lesson;
  return (
    <Link
      to={lesson ? `/library/${topic.slug}/${lesson.slug}` : '/library'}
      className="inline-flex items-center gap-1.5 rounded-lg bg-white/80 px-2.5 py-1.5 text-xs font-semibold text-blue-700 ring-1 ring-blue-200 hover:bg-blue-50"
    >
      <BookOpen className="h-3.5 w-3.5" />
      {lesson ? `Xem lại lý thuyết: ${lesson.title}` : `Xem lại lý thuyết chủ đề ${topic.code}`}
    </Link>
  );
}

export function TopicPracticeArena({
  topicId,
  topicCode,
  topicTitle,
  compactHeader = false,
}: TopicPracticeArenaProps) {
  const { toast } = useToast();
  const [mode, setMode] = useState<PracticeMode>('random');
  const [cognitiveLevel, setCognitiveLevel] = useState<CognitiveLevel | 'all'>('all');
  const [questionType, setQuestionType] = useState<QuestionType | 'all'>('all');
  const [codeLanguage, setCodeLanguage] = useState<CodeLanguageFilter | 'all'>('all');
  const [sessionSize, setSessionSize] = useState<number>(20);
  /** Trong một chủ đề: mặc định luyện theo nhóm 25–30 câu; "free" = bộ lọc ngẫu nhiên như cũ. */
  const [practiceView, setPracticeView] = useState<'group' | 'free'>('group');
  const [groupNo, setGroupNo] = useState<number | null>(null);
  const [currentIdx, setCurrentIdx] = useState(0);
  const [draftAnswers, setDraftAnswers] = useState<Record<string, QuestionAnswer>>({});
  const [feedbackMap, setFeedbackMap] = useState<Record<string, PracticeSubmitResponse>>({});
  const [showSummary, setShowSummary] = useState(false);
  const [isSubmittingAll, setIsSubmittingAll] = useState(false);
  const questionStartRef = useRef<number>(Date.now());
  const timeSpentRef = useRef<Record<string, number>>({});

  const supportsTrueFalse = !topicCode || TRUE_FALSE_TOPIC_CODES.has(topicCode);
  const effectiveQuestionType: QuestionType | 'all' =
    !supportsTrueFalse && questionType === 'true_false_group' ? 'all' : questionType;

  const queryParams = useMemo(
    () => ({
      topicId,
      cognitiveLevel: cognitiveLevel === 'all' ? null : cognitiveLevel,
      questionType: effectiveQuestionType === 'all' ? null : effectiveQuestionType,
      codeLanguage: codeLanguage === 'all' ? null : codeLanguage,
      mode,
      limit: sessionSize,
    }),
    [topicId, cognitiveLevel, effectiveQuestionType, codeLanguage, mode, sessionSize],
  );

  const groupMode = topicId !== null && practiceView === 'group';
  const groupsQuery = usePracticeGroups(topicId);
  const groups = useMemo(() => groupsQuery.data ?? [], [groupsQuery.data]);

  // Đổi chủ đề → chọn lại nhóm
  useEffect(() => {
    setGroupNo(null);
  }, [topicId]);

  // Mặc định mở nhóm đầu tiên chưa làm xong
  useEffect(() => {
    if (groupNo !== null || groups.length === 0) return;
    const firstUnfinished = groups.find((g) => g.answered_count < g.question_count);
    setGroupNo((firstUnfinished ?? groups[0]).group_no);
  }, [groups, groupNo]);

  const freeQuery = useTopicPracticeQuestions(queryParams, !groupMode);
  const groupQuery = usePracticeGroupQuestions(
    groupMode ? topicId : null,
    groupMode ? groupNo : null,
  );
  const activeQuery = groupMode ? groupQuery : freeQuery;
  const { data: questions, isFetching, error, refetch } = activeQuery;
  const isLoading =
    activeQuery.isLoading ||
    (groupMode && groupsQuery.isLoading) ||
    (groupMode && groupNo === null && groups.length > 0);
  const activeGroup = groups.find((g) => g.group_no === groupNo) ?? null;
  const nextGroup =
    groupNo !== null ? (groups.find((g) => g.group_no === groupNo + 1) ?? null) : null;
  const submitMutation = useSubmitPracticeAnswer();

  const resetSession = () => {
    setDraftAnswers({});
    setFeedbackMap({});
    setShowSummary(false);
    setCurrentIdx(0);
    timeSpentRef.current = {};
    questionStartRef.current = Date.now();
  };

  useEffect(() => {
    setDraftAnswers({});
    setFeedbackMap({});
    setShowSummary(false);
    setCurrentIdx(0);
    timeSpentRef.current = {};
    questionStartRef.current = Date.now();
  }, [
    topicId,
    mode,
    cognitiveLevel,
    questionType,
    codeLanguage,
    sessionSize,
    practiceView,
    groupNo,
  ]);

  const list = useMemo(() => questions ?? [], [questions]);
  const safeIdx = list.length > 0 ? Math.min(currentIdx, list.length - 1) : 0;
  const activeQuestion = list[safeIdx] ?? null;

  // Cộng dồn thời gian làm từng câu khi chuyển câu
  const trackTimeAndGo = (nextIdx: number) => {
    if (activeQuestion) {
      const spent = (Date.now() - questionStartRef.current) / 1000;
      timeSpentRef.current[activeQuestion.id] =
        (timeSpentRef.current[activeQuestion.id] ?? 0) + spent;
    }
    questionStartRef.current = Date.now();
    setCurrentIdx(nextIdx);
  };

  const takeTimeSpent = (questionId: string): number => {
    let spent = timeSpentRef.current[questionId] ?? 0;
    if (activeQuestion?.id === questionId) {
      spent += (Date.now() - questionStartRef.current) / 1000;
      questionStartRef.current = Date.now();
    }
    timeSpentRef.current[questionId] = 0;
    return Math.min(600, Math.max(1, Math.round(spent)));
  };

  const answeredCount = list.filter((q) => Boolean(feedbackMap[q.id])).length;
  const correctCount = list.filter((q) => feedbackMap[q.id]?.is_correct).length;
  const accuracyPct = answeredCount > 0 ? Math.round((correctCount / answeredCount) * 100) : 0;
  const pendingCount = list.filter(
    (q) => !feedbackMap[q.id] && isAnswerComplete(q, draftAnswers[q.id]),
  ).length;

  const summary = useMemo(() => {
    let earned = 0;
    let max = 0;
    let xp = 0;
    for (const q of list) {
      max += MAX_POINTS[q.question_type];
      const fb = feedbackMap[q.id];
      if (fb) {
        earned += MAX_POINTS[q.question_type] * fb.score_ratio;
        xp += fb.xp_earned;
      }
    }
    return { earned, max, xp, scaled: max > 0 ? (earned / max) * 10 : 0 };
  }, [list, feedbackMap]);

  const handleRefreshSet = () => {
    resetSession();
    void refetch();
  };

  const handleRetryWrong = () => {
    resetSession();
    if (groupMode) {
      setPracticeView('free');
      setMode('wrong_only');
      return;
    }
    if (mode === 'wrong_only') void refetch();
    else setMode('wrong_only');
  };

  const handleGoNextGroup = () => {
    if (!nextGroup) return;
    setGroupNo(nextGroup.group_no);
  };

  const handleSelectMcq = (questionId: string, key: McqOption['key']) => {
    if (feedbackMap[questionId]) return;
    setDraftAnswers((prev) => ({ ...prev, [questionId]: { answer: key } }));
  };

  const handleSelectTf = (questionId: string, key: TrueFalseOption['key'], value: boolean) => {
    if (feedbackMap[questionId]) return;
    setDraftAnswers((prev) => {
      const current = (prev[questionId] as TrueFalseAnswer | undefined) ?? {};
      return { ...prev, [questionId]: { ...current, [key]: value } };
    });
  };

  const handleSubmitCurrent = async () => {
    if (!activeQuestion || feedbackMap[activeQuestion.id]) return;
    const selected = draftAnswers[activeQuestion.id];
    if (!isAnswerComplete(activeQuestion, selected)) {
      toast({
        variant: 'info',
        title:
          activeQuestion.question_type === 'mcq'
            ? 'Em chưa chọn đáp án'
            : 'Chưa chọn đủ 4 ý a, b, c, d',
        description:
          activeQuestion.question_type === 'mcq'
            ? 'Hãy chọn phương án trước khi bấm kiểm tra.'
            : 'Câu Đúng/Sai cần chọn Đúng hoặc Sai cho cả 4 phát biểu.',
      });
      return;
    }

    try {
      const res = await submitMutation.mutateAsync({
        questionId: activeQuestion.id,
        selectedAnswer: selected,
        timeSpentSec: takeTimeSpent(activeQuestion.id),
      });
      setFeedbackMap((prev) => ({ ...prev, [activeQuestion.id]: res }));
      if (res.xp_earned > 0) {
        toast({ variant: 'success', title: `Chính xác! +${res.xp_earned} XP` });
      }
    } catch (err) {
      toast({
        variant: 'error',
        title: 'Không thể chấm câu hỏi',
        description: getErrorMessage(err),
      });
    }
  };

  /** Nộp bài: chấm toàn bộ câu đã chọn đủ đáp án nhưng chưa chấm, rồi hiện tổng kết. */
  const handleSubmitAll = async () => {
    const pending = list.filter(
      (q) => !feedbackMap[q.id] && isAnswerComplete(q, draftAnswers[q.id]),
    );
    const blank = list.filter(
      (q) => !feedbackMap[q.id] && !isAnswerComplete(q, draftAnswers[q.id]),
    );

    if (pending.length === 0 && answeredCount === 0) {
      toast({
        variant: 'info',
        title: 'Em chưa làm câu nào',
        description: 'Hãy chọn đáp án cho ít nhất một câu trước khi nộp bài.',
      });
      return;
    }

    if (
      blank.length > 0 &&
      !window.confirm(
        `Còn ${blank.length} câu chưa chọn đủ đáp án. Các câu này sẽ không được chấm. Em vẫn muốn nộp bài?`,
      )
    ) {
      return;
    }

    setIsSubmittingAll(true);
    const results: Record<string, PracticeSubmitResponse> = {};
    let failed = 0;
    let firstError = '';
    for (const q of pending) {
      try {
        results[q.id] = await submitMutation.mutateAsync({
          questionId: q.id,
          selectedAnswer: draftAnswers[q.id],
          timeSpentSec: takeTimeSpent(q.id),
        });
      } catch (err) {
        failed += 1;
        if (!firstError) firstError = getErrorMessage(err);
      }
    }
    setFeedbackMap((prev) => ({ ...prev, ...results }));
    setIsSubmittingAll(false);
    setShowSummary(true);

    if (failed > 0) {
      toast({
        variant: 'error',
        title: `Có ${failed} câu chưa chấm được`,
        description: firstError,
      });
    }
  };

  const filterSelectClass =
    'rounded-lg border border-slate-200 bg-white px-2.5 py-1.5 text-xs font-semibold text-slate-700';

  return (
    <Card className="overflow-hidden border-indigo-200/80">
      <div className="h-1.5 bg-gradient-to-r from-blue-600 via-indigo-600 to-amber-400" />
      <CardHeader className="flex-col gap-3 sm:flex-row sm:items-center sm:justify-between">
        <div>
          <div className="flex flex-wrap items-center gap-2">
            <ClipboardList className="h-5 w-5 text-indigo-600" />
            <h2 className="text-lg font-extrabold text-slate-900">
              {topicId === null
                ? 'Luyện ngẫu nhiên — Tất cả chủ đề'
                : compactHeader
                  ? `Luyện đề các tỉnh — Chủ đề ${topicCode ?? ''}${groupMode && activeGroup ? ` · Nhóm ${activeGroup.group_no}/${groups.length}` : ''}`
                  : groupMode && activeGroup && topicTitle
                    ? `Chủ đề ${topicCode} · Nhóm ${activeGroup.group_no}/${groups.length}`
                    : topicTitle
                      ? `Chủ đề ${topicCode}: ${topicTitle}`
                      : 'Ngân hàng câu hỏi'}
            </h2>
          </div>
          <p className="mt-0.5 text-xs text-slate-500">
            Chọn đáp án rồi bấm "Kiểm tra" từng câu hoặc "Nộp bài" để chấm cả lượt. Máy chủ chấm
            điểm theo thang Bộ GD&amp;ĐT và lưu vào lịch sử luyện tập.
          </p>
        </div>

        <div className="flex flex-wrap items-center gap-2">
          <Badge tone={accuracyPct >= 80 && answeredCount > 0 ? 'green' : 'gold'}>
            Đúng {correctCount}/{answeredCount} câu {answeredCount > 0 ? `(${accuracyPct}%)` : ''}
          </Badge>
          <Button
            size="sm"
            variant="outline"
            isLoading={isFetching}
            leftIcon={<RefreshCw className="h-3.5 w-3.5" />}
            onClick={handleRefreshSet}
          >
            {groupMode ? 'Làm lại nhóm' : 'Bộ câu mới'}
          </Button>
        </div>
      </CardHeader>

      <CardContent className="space-y-5">
        {topicId !== null && (
          <div className="space-y-3 rounded-2xl border border-indigo-200/80 bg-indigo-50/50 p-3">
            <div className="flex flex-wrap items-center justify-between gap-2">
              <div>
                <p className="text-xs font-semibold text-slate-700">
                  {groupMode
                    ? 'Làm lần lượt từng nhóm (khoảng 25–30 câu, đủ mức Biết – Hiểu – Vận dụng).'
                    : 'Tự chọn bộ câu theo bộ lọc.'}
                </p>
                {groupMode && groups.some((g) => g.best_stars !== undefined) && (
                  <p className="mt-0.5 text-[11px] text-slate-500">
                    Làm hết một nhóm: <b className="text-indigo-700">+40 XP</b>, thêm{' '}
                    <b className="text-amber-600">+10 XP mỗi sao</b> (★ đúng từ 50%, ★★ từ 70%, ★★★ từ 90%).
                    Làm lại câu sai để lên sao.
                  </p>
                )}
              </div>
              <div className="flex gap-1.5">
                {(
                  [
                    { key: 'group', label: 'Luyện theo nhóm' },
                    { key: 'free', label: 'Tự chọn bộ lọc' },
                  ] as const
                ).map((item) => (
                  <button
                    key={item.key}
                    type="button"
                    onClick={() => setPracticeView(item.key)}
                    className={`cursor-pointer rounded-lg px-2.5 py-1.5 text-xs font-semibold transition ${
                      practiceView === item.key
                        ? 'bg-indigo-600 text-white'
                        : 'bg-white text-slate-600 ring-1 ring-slate-200 hover:bg-indigo-50'
                    }`}
                  >
                    {item.label}
                  </button>
                ))}
              </div>
            </div>

            {groupMode && groups.length > 0 && (
              <div className="flex flex-wrap gap-1.5">
                {groups.map((g) => {
                  const done = g.answered_count >= g.question_count;
                  const isCurrent = g.group_no === groupNo;
                  return (
                    <button
                      key={g.group_no}
                      type="button"
                      onClick={() => setGroupNo(g.group_no)}
                      title={`Biết ${g.biet_count} · Hiểu ${g.hieu_count} · Vận dụng ${g.van_dung_count}`}
                      className={`flex cursor-pointer flex-col items-start rounded-xl px-3 py-1.5 text-left text-xs transition ${
                        isCurrent
                          ? 'bg-indigo-600 text-white ring-2 ring-indigo-300'
                          : done
                            ? 'bg-emerald-50 text-emerald-800 ring-1 ring-emerald-300 hover:bg-emerald-100'
                            : 'bg-white text-slate-700 ring-1 ring-slate-200 hover:bg-indigo-50'
                      }`}
                    >
                      <span className="flex items-center gap-1 font-bold">
                        {done && <CheckCircle2 className="h-3.5 w-3.5" />}
                        Nhóm {g.group_no}
                      </span>
                      <span className={isCurrent ? 'text-indigo-100' : 'text-slate-500'}>
                        {g.answered_count}/{g.question_count} câu · đúng {g.correct_count}
                      </span>
                      {g.best_stars != null && (
                        <span
                          className={`tracking-wider ${isCurrent ? 'text-amber-200' : 'text-amber-500'}`}
                          aria-label={`Đạt ${g.best_stars}/3 sao`}
                          title="Sao theo tỉ lệ đúng: từ 50% được 1 sao, từ 70% 2 sao, từ 90% 3 sao"
                        >
                          {'★'.repeat(g.best_stars)}
                          {'☆'.repeat(3 - g.best_stars)}
                        </span>
                      )}
                    </button>
                  );
                })}
              </div>
            )}
          </div>
        )}

        {/* Bộ lọc */}
        {!groupMode && (
          <div className="flex flex-wrap items-center justify-between gap-2.5 rounded-2xl border border-slate-200/80 bg-slate-50/70 p-3">
            <div className="flex flex-wrap items-center gap-1.5">
              {(
                [
                  { key: 'random', label: 'Ngẫu nhiên' },
                  { key: 'unanswered', label: 'Chưa làm' },
                  { key: 'wrong_only', label: 'Làm lại câu sai' },
                ] as const
              ).map((item) => (
                <button
                  key={item.key}
                  type="button"
                  onClick={() => setMode(item.key)}
                  className={`cursor-pointer rounded-lg px-2.5 py-1.5 text-xs font-semibold transition ${
                    mode === item.key
                      ? 'bg-indigo-600 text-white'
                      : 'bg-white text-slate-600 ring-1 ring-slate-200 hover:bg-indigo-50'
                  }`}
                >
                  {item.label}
                </button>
              ))}
            </div>

            <div className="flex flex-wrap items-center gap-2">
              <select
                aria-label="Lọc dạng câu hỏi"
                value={effectiveQuestionType}
                onChange={(e) => setQuestionType(e.target.value as QuestionType | 'all')}
                className={filterSelectClass}
              >
                <option value="all">
                  {supportsTrueFalse ? 'Mọi dạng câu' : 'Trắc nghiệm 4 lựa chọn'}
                </option>
                {supportsTrueFalse && (
                  <>
                    <option value="mcq">Trắc nghiệm 4 lựa chọn</option>
                    <option value="true_false_group">Đúng / Sai (4 ý)</option>
                  </>
                )}
              </select>

              <select
                aria-label="Lọc mức độ nhận thức"
                value={cognitiveLevel}
                onChange={(e) => setCognitiveLevel(e.target.value as CognitiveLevel | 'all')}
                className={filterSelectClass}
              >
                <option value="all">Mọi mức độ</option>
                <option value="biet">Mức Biết</option>
                <option value="hieu">Mức Hiểu</option>
                <option value="van_dung">Mức Vận dụng</option>
              </select>

              <select
                aria-label="Lọc câu đọc hiểu đoạn mã"
                value={codeLanguage}
                onChange={(e) => setCodeLanguage(e.target.value as CodeLanguageFilter | 'all')}
                className={filterSelectClass}
              >
                <option value="all">Mọi câu hỏi</option>
                <option value="any">Câu đọc hiểu mã (mọi ngôn ngữ)</option>
                <option value="html">Đọc mã HTML</option>
                <option value="css">Đọc mã CSS</option>
                <option value="python">Đọc mã Python</option>
                <option value="sql">Đọc mã SQL</option>
              </select>

              <select
                aria-label="Số câu mỗi lượt"
                value={sessionSize}
                onChange={(e) => setSessionSize(Number(e.target.value))}
                className={filterSelectClass}
              >
                {SESSION_SIZES.map((n) => (
                  <option key={n} value={n}>
                    {n} câu / lượt
                  </option>
                ))}
              </select>
            </div>
          </div>
        )}

        {isLoading ? (
          <div className="space-y-3">
            <Skeleton className="h-10 w-full" />
            <Skeleton className="h-56 w-full" />
          </div>
        ) : error ? (
          <ErrorState message={getErrorMessage(error)} onRetry={() => void refetch()} />
        ) : list.length === 0 || !activeQuestion ? (
          <EmptyState
            icon={<Sparkles className="h-6 w-6" />}
            title={
              mode === 'wrong_only'
                ? 'Không còn câu sai nào cần làm lại'
                : 'Không có câu hỏi khớp bộ lọc hiện tại'
            }
            description="Em hãy chuyển chế độ sang 'Ngẫu nhiên' hoặc bỏ bớt bộ lọc để làm tiếp nhé."
            action={
              <Button
                size="sm"
                variant="outline"
                onClick={() => {
                  setMode('random');
                  setCognitiveLevel('all');
                  setQuestionType('all');
                  setCodeLanguage('all');
                }}
              >
                Đặt lại bộ lọc
              </Button>
            }
          />
        ) : showSummary ? (
          <div className="space-y-4">
            <div className="rounded-2xl bg-gradient-to-br from-indigo-600 to-blue-700 p-5 text-white">
              <div className="flex flex-wrap items-center justify-between gap-4">
                <div className="flex items-center gap-3">
                  <Trophy className="h-9 w-9 text-amber-300" />
                  <div>
                    <p className="text-xs font-semibold uppercase tracking-wide text-blue-100">
                      Kết quả lượt luyện tập
                    </p>
                    <p className="text-3xl font-extrabold">
                      {formatPoints(summary.scaled)}
                      <span className="text-base font-semibold text-blue-100"> / 10 điểm</span>
                    </p>
                  </div>
                </div>
                <div className="grid grid-cols-3 gap-3 text-center text-xs">
                  <div className="rounded-xl bg-white/15 px-3 py-2">
                    <p className="text-lg font-extrabold">
                      {correctCount}/{list.length}
                    </p>
                    <p className="text-blue-100">Câu đúng hoàn toàn</p>
                  </div>
                  <div className="rounded-xl bg-white/15 px-3 py-2">
                    <p className="text-lg font-extrabold">
                      {formatPoints(summary.earned)}/{formatPoints(summary.max)}
                    </p>
                    <p className="text-blue-100">Điểm theo thang đề</p>
                  </div>
                  <div className="rounded-xl bg-white/15 px-3 py-2">
                    <p className="text-lg font-extrabold text-amber-300">+{summary.xp}</p>
                    <p className="text-blue-100">XP nhận được</p>
                  </div>
                </div>
              </div>
              <p className="mt-3 text-xs text-blue-100">
                Trắc nghiệm 0,25đ/câu; Đúng/Sai 1,00đ/câu (đúng 1 ý 0,10 · 2 ý 0,25 · 3 ý 0,50 · 4 ý
                1,00). Câu bỏ trống tính 0 điểm và không lưu vào lịch sử.
              </p>
            </div>

            <div className="flex flex-wrap gap-2">
              {groupMode && nextGroup && (
                <Button
                  size="sm"
                  variant="primary"
                  rightIcon={<ArrowRight className="h-4 w-4" />}
                  onClick={handleGoNextGroup}
                >
                  Sang Nhóm {nextGroup.group_no}
                </Button>
              )}
              <Button
                size="sm"
                variant="gold"
                leftIcon={<RotateCcw className="h-4 w-4" />}
                onClick={handleRetryWrong}
              >
                Làm lại các câu sai
              </Button>
              <Button
                size="sm"
                variant="outline"
                leftIcon={<RefreshCw className="h-4 w-4" />}
                onClick={handleRefreshSet}
              >
                {groupMode ? 'Làm lại nhóm này' : 'Làm bộ câu mới'}
              </Button>
              <Button size="sm" variant="ghost" onClick={() => setShowSummary(false)}>
                Xem lại từng câu
              </Button>
            </div>

            <ol className="space-y-2.5">
              {list.map((q, idx) => {
                const fb = feedbackMap[q.id];
                const status = !fb ? 'blank' : fb.is_correct ? 'correct' : 'wrong';
                return (
                  <li
                    key={q.id}
                    className={`rounded-xl border p-3 ${
                      status === 'correct'
                        ? 'border-emerald-200 bg-emerald-50/60'
                        : status === 'wrong'
                          ? 'border-rose-200 bg-rose-50/60'
                          : 'border-slate-200 bg-slate-50'
                    }`}
                  >
                    <div className="flex flex-wrap items-center justify-between gap-2">
                      <button
                        type="button"
                        className="cursor-pointer text-left text-sm font-bold text-slate-900 hover:text-indigo-700"
                        onClick={() => {
                          setShowSummary(false);
                          trackTimeAndGo(idx);
                        }}
                      >
                        Câu {idx + 1} · {COGNITIVE_LEVEL_LABELS[q.cognitive_level]} ·{' '}
                        {q.question_type === 'mcq' ? 'Trắc nghiệm' : 'Đúng/Sai'}
                      </button>
                      <span
                        className={`inline-flex items-center gap-1 text-xs font-bold ${
                          status === 'correct'
                            ? 'text-emerald-700'
                            : status === 'wrong'
                              ? 'text-rose-700'
                              : 'text-slate-500'
                        }`}
                      >
                        {status === 'correct' && <CheckCircle2 className="h-4 w-4" />}
                        {status === 'wrong' && <XCircle className="h-4 w-4" />}
                        {status === 'blank'
                          ? 'Bỏ trống'
                          : `${formatPoints(MAX_POINTS[q.question_type] * (fb?.score_ratio ?? 0))}/${formatPoints(MAX_POINTS[q.question_type])}đ`}
                      </span>
                    </div>
                    {fb && !fb.is_correct && (
                      <div className="mt-2 space-y-2 text-sm text-slate-800">
                        <p className="text-xs font-semibold text-slate-600">
                          Đáp án đúng:{' '}
                          {q.question_type === 'mcq'
                            ? (fb.correct_answer as McqAnswer).answer
                            : (['a', 'b', 'c', 'd'] as const)
                                .map(
                                  (k) =>
                                    `${k}) ${(fb.correct_answer as TrueFalseAnswer)[k] ? 'Đúng' : 'Sai'}`,
                                )
                                .join(' · ')}
                        </p>
                        {fb.explanation_md && (
                          <MarkdownRenderer preserveLineBreaks content={fb.explanation_md} className="text-sm" />
                        )}
                        <TheoryLink feedback={fb} />
                      </div>
                    )}
                  </li>
                );
              })}
            </ol>
          </div>
        ) : (
          <div className="space-y-4">
            {/* Thanh nhảy nhanh số câu */}
            <div className="flex flex-wrap items-center gap-1.5">
              {list.map((q, idx) => {
                const fb = feedbackMap[q.id];
                const isCurrent = idx === safeIdx;
                let pillClass = 'bg-white text-slate-600 ring-1 ring-slate-200 hover:bg-indigo-50';
                if (isCurrent) {
                  pillClass = 'bg-indigo-600 text-white ring-2 ring-indigo-300 shadow-xs';
                } else if (fb?.is_correct) {
                  pillClass = 'bg-emerald-100 text-emerald-800 ring-1 ring-emerald-300';
                } else if (fb && !fb.is_correct) {
                  pillClass = 'bg-rose-100 text-rose-800 ring-1 ring-rose-300';
                } else if (draftAnswers[q.id]) {
                  pillClass = 'bg-amber-100 text-amber-900 ring-1 ring-amber-300';
                }

                return (
                  <button
                    key={q.id}
                    type="button"
                    onClick={() => trackTimeAndGo(idx)}
                    className={`flex h-8 w-8 cursor-pointer items-center justify-center rounded-lg text-xs font-bold transition ${pillClass}`}
                  >
                    {idx + 1}
                  </button>
                );
              })}
            </div>

            {(() => {
              const q = activeQuestion;
              const selected = draftAnswers[q.id];
              const feedback = feedbackMap[q.id];
              const locked = Boolean(feedback);
              const codeLang = detectCodeLanguage(q.content_md);

              return (
                <div className="rounded-2xl border border-slate-200/90 bg-slate-50/60 p-4 sm:p-5">
                  <div className="mb-3 flex flex-wrap items-center justify-between gap-2">
                    <div className="flex flex-wrap items-center gap-2">
                      <span className="rounded-lg bg-indigo-600 px-2.5 py-0.5 text-xs font-bold text-white">
                        Câu {safeIdx + 1} / {list.length}
                      </span>
                      <Badge tone="blue">{COGNITIVE_LEVEL_LABELS[q.cognitive_level]}</Badge>
                      <Badge tone="slate">
                        {q.question_type === 'mcq' ? 'Trắc nghiệm 4 lựa chọn' : 'Đúng / Sai (4 ý)'}
                      </Badge>
                      {codeLang && (
                        <Badge tone="indigo" className="inline-flex items-center gap-1">
                          <Code2 className="h-3 w-3" />
                          Đọc mã {CODE_LANGUAGE_LABELS[codeLang]}
                        </Badge>
                      )}
                    </div>

                    {feedback && (
                      <span
                        className={`inline-flex items-center gap-1 text-xs font-bold ${
                          feedback.is_correct ? 'text-emerald-600' : 'text-rose-600'
                        }`}
                      >
                        {feedback.is_correct ? (
                          <>
                            <CheckCircle2 className="h-4 w-4" /> Chính xác
                          </>
                        ) : (
                          <>
                            <XCircle className="h-4 w-4" /> Chưa đúng (
                            {Math.round(feedback.score_ratio * 100)}% số điểm)
                          </>
                        )}
                      </span>
                    )}
                  </div>

                  <MarkdownRenderer preserveLineBreaks content={q.content_md} className="text-sm" />

                  {q.question_type === 'mcq' && (
                    <div className="mt-4 grid gap-2.5">
                      {(q.options as unknown as McqOption[]).map((opt) => {
                        const currentAns = (selected as McqAnswer | undefined)?.answer;
                        const isPicked = currentAns === opt.key;
                        const correctKey = feedback
                          ? (feedback.correct_answer as McqAnswer).answer
                          : undefined;

                        return (
                          <button
                            key={opt.key}
                            type="button"
                            disabled={locked}
                            onClick={() => handleSelectMcq(q.id, opt.key)}
                            className={`flex items-start gap-3 rounded-xl border p-3 text-left text-sm transition ${
                              locked ? 'cursor-default' : 'cursor-pointer'
                            } ${
                              correctKey === opt.key
                                ? 'border-emerald-400 bg-emerald-50 text-emerald-950'
                                : feedback && isPicked
                                  ? 'border-rose-400 bg-rose-50 text-rose-950'
                                  : isPicked
                                    ? 'border-indigo-500 bg-indigo-50 text-indigo-950 ring-1 ring-indigo-300'
                                    : 'border-slate-200 bg-white text-slate-700 hover:border-indigo-300'
                            }`}
                          >
                            <span
                              className={`flex h-6 w-6 shrink-0 items-center justify-center rounded-full text-xs font-bold ${
                                correctKey === opt.key
                                  ? 'bg-emerald-600 text-white'
                                  : feedback && isPicked
                                    ? 'bg-rose-600 text-white'
                                    : isPicked
                                      ? 'bg-indigo-600 text-white'
                                      : 'bg-slate-100 text-slate-700'
                              }`}
                            >
                              {opt.key}
                            </span>
                            <OptionText text={opt.text} className="leading-6" />
                          </button>
                        );
                      })}
                    </div>
                  )}

                  {q.question_type === 'true_false_group' && (
                    <div className="mt-4 space-y-2.5">
                      {(q.options as unknown as TrueFalseOption[]).map((opt) => {
                        const tfSelected = (selected as TrueFalseAnswer | undefined)?.[opt.key];
                        const tfCorrect = feedback
                          ? (feedback.correct_answer as TrueFalseAnswer)[opt.key]
                          : undefined;

                        return (
                          <div
                            key={opt.key}
                            className={`flex flex-col justify-between gap-3 rounded-xl border bg-white p-3 sm:flex-row sm:items-center ${
                              typeof tfCorrect === 'boolean'
                                ? tfSelected === tfCorrect
                                  ? 'border-emerald-300'
                                  : 'border-rose-300'
                                : 'border-slate-200'
                            }`}
                          >
                            <div className="flex items-start gap-2 text-sm text-slate-800">
                              <span className="font-bold text-indigo-700">{opt.key})</span>
                              <OptionText text={opt.text} />
                            </div>
                            <div className="flex shrink-0 items-center gap-2">
                              {([true, false] as const).map((val) => (
                                <button
                                  key={String(val)}
                                  type="button"
                                  disabled={locked}
                                  onClick={() => handleSelectTf(q.id, opt.key, val)}
                                  className={`rounded-lg px-3 py-1.5 text-xs font-bold transition ${
                                    locked ? 'cursor-default' : 'cursor-pointer'
                                  } ${
                                    tfSelected === val
                                      ? val
                                        ? 'bg-blue-600 text-white'
                                        : 'bg-indigo-600 text-white'
                                      : 'bg-slate-100 text-slate-600 hover:bg-slate-200'
                                  }`}
                                >
                                  {val ? 'Đúng' : 'Sai'}
                                </button>
                              ))}
                              {typeof tfCorrect === 'boolean' && (
                                <span
                                  className={`text-xs font-bold ${
                                    tfSelected === tfCorrect ? 'text-emerald-600' : 'text-rose-600'
                                  }`}
                                >
                                  (Đáp án: {tfCorrect ? 'Đúng' : 'Sai'})
                                </span>
                              )}
                            </div>
                          </div>
                        );
                      })}
                    </div>
                  )}

                  <div className="mt-5 flex flex-wrap items-center justify-between gap-3">
                    <Button
                      size="sm"
                      variant="outline"
                      disabled={safeIdx === 0}
                      leftIcon={<ArrowLeft className="h-4 w-4" />}
                      onClick={() => trackTimeAndGo(Math.max(0, safeIdx - 1))}
                    >
                      Câu trước
                    </Button>

                    <div className="flex flex-wrap items-center gap-2">
                      {!locked && (
                        <Button
                          size="sm"
                          variant="primary"
                          isLoading={submitMutation.isPending && !isSubmittingAll}
                          disabled={isSubmittingAll}
                          onClick={() => void handleSubmitCurrent()}
                        >
                          Kiểm tra câu này
                        </Button>
                      )}
                      <Button
                        size="sm"
                        variant="secondary"
                        disabled={safeIdx >= list.length - 1}
                        rightIcon={<ArrowRight className="h-4 w-4" />}
                        onClick={() => trackTimeAndGo(Math.min(list.length - 1, safeIdx + 1))}
                      >
                        Câu tiếp
                      </Button>
                    </div>
                  </div>

                  {feedback && (
                    <div
                      className={`mt-4 space-y-2 rounded-xl border p-3.5 text-sm ${
                        feedback.is_correct
                          ? 'border-emerald-200 bg-emerald-50/80 text-emerald-950'
                          : 'border-amber-200 bg-amber-50/80 text-amber-950'
                      }`}
                    >
                      <p className="font-bold">
                        {feedback.is_correct
                          ? 'Chính xác! Rất tốt!'
                          : `Chưa hoàn toàn chính xác (${Math.round(feedback.score_ratio * 100)}% số điểm). Xem giải thích bên dưới:`}
                      </p>
                      {feedback.explanation_md && (
                        <div className="border-t border-black/10 pt-2">
                          <MarkdownRenderer preserveLineBreaks content={feedback.explanation_md} className="text-sm" />
                        </div>
                      )}
                      <TheoryLink feedback={feedback} />
                    </div>
                  )}
                </div>
              );
            })()}

            {/* Nộp bài cả lượt */}
            <div className="flex flex-wrap items-center justify-between gap-3 rounded-2xl border border-indigo-200 bg-indigo-50/60 p-3">
              <p className="text-xs text-slate-600">
                Đã chấm <b>{answeredCount}</b>/{list.length} câu · chờ chấm <b>{pendingCount}</b>{' '}
                câu đã chọn đủ đáp án.
              </p>
              <Button
                size="sm"
                variant="gold"
                isLoading={isSubmittingAll}
                leftIcon={<Send className="h-4 w-4" />}
                onClick={() => void handleSubmitAll()}
              >
                Nộp bài &amp; xem kết quả
              </Button>
            </div>
          </div>
        )}
      </CardContent>
    </Card>
  );
}
