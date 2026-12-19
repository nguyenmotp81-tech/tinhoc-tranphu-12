import {
  ArrowLeft,
  ArrowRight,
  CheckCircle2,
  ClipboardList,
  RefreshCw,
  Sparkles,
  XCircle,
} from 'lucide-react';
import { useEffect, useMemo, useRef, useState } from 'react';
import { EmptyState } from '@/components/common/EmptyState';
import { ErrorState } from '@/components/common/ErrorState';
import { MarkdownRenderer } from '@/components/common/MarkdownRenderer';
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
import { useSubmitPracticeAnswer, useTopicPracticeQuestions } from '../hooks/usePractice';
import type { PracticeMode } from '../services/practiceService';

interface TopicPracticeArenaProps {
  topicId: string | null;
  topicCode?: string;
  topicTitle?: string;
  compactHeader?: boolean;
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
  const [currentIdx, setCurrentIdx] = useState(0);
  const [draftAnswers, setDraftAnswers] = useState<Record<string, QuestionAnswer>>({});
  const [feedbackMap, setFeedbackMap] = useState<Record<string, PracticeSubmitResponse>>({});
  const questionStartRef = useRef<number>(Date.now());

  const queryParams = useMemo(
    () => ({
      topicId,
      cognitiveLevel: cognitiveLevel === 'all' ? null : cognitiveLevel,
      questionType: questionType === 'all' ? null : questionType,
      mode,
      limit: 50,
    }),
    [topicId, cognitiveLevel, questionType, mode],
  );

  const { data: questions, isLoading, isFetching, error, refetch } = useTopicPracticeQuestions(
    queryParams,
    true,
  );
  const submitMutation = useSubmitPracticeAnswer();

  useEffect(() => {
    setCurrentIdx(0);
    questionStartRef.current = Date.now();
  }, [topicId, mode, cognitiveLevel, questionType]);

  useEffect(() => {
    questionStartRef.current = Date.now();
  }, [currentIdx]);

  const list = questions ?? [];
  const safeIdx = list.length > 0 ? Math.min(currentIdx, list.length - 1) : 0;
  const activeQuestion = list[safeIdx] ?? null;

  const answeredCount = list.filter((q) => Boolean(feedbackMap[q.id])).length;
  const correctCount = list.filter((q) => feedbackMap[q.id]?.is_correct).length;
  const accuracyPct = answeredCount > 0 ? Math.round((correctCount / answeredCount) * 100) : 0;

  const handleRefreshSet = () => {
    setDraftAnswers({});
    setFeedbackMap({});
    setCurrentIdx(0);
    void refetch();
  };

  const handleSelectMcq = (questionId: string, key: McqOption['key']) => {
    setDraftAnswers((prev) => ({ ...prev, [questionId]: { answer: key } }));
  };

  const handleSelectTf = (questionId: string, key: TrueFalseOption['key'], value: boolean) => {
    setDraftAnswers((prev) => {
      const current = (prev[questionId] as TrueFalseAnswer | undefined) ?? {};
      return {
        ...prev,
        [questionId]: {
          ...current,
          [key]: value,
        },
      };
    });
  };

  const handleSubmitCurrent = async () => {
    if (!activeQuestion) return;
    const selected = draftAnswers[activeQuestion.id];
    if (!selected) {
      toast({
        variant: 'info',
        title: 'Em chưa chọn đáp án',
        description: 'Hãy chọn phương án trước khi bấm kiểm tra.',
      });
      return;
    }

    if (activeQuestion.question_type === 'true_false_group') {
      const tf = selected as TrueFalseAnswer;
      if (
        typeof tf.a !== 'boolean' ||
        typeof tf.b !== 'boolean' ||
        typeof tf.c !== 'boolean' ||
        typeof tf.d !== 'boolean'
      ) {
        toast({
          variant: 'info',
          title: 'Chưa chọn đủ 4 ý a, b, c, d',
          description: 'Câu Đúng/Sai cần chọn Đúng hoặc Sai cho cả 4 phát biểu.',
        });
        return;
      }
    }

    const elapsedSec = Math.max(1, Math.round((Date.now() - questionStartRef.current) / 1000));
    try {
      const res = await submitMutation.mutateAsync({
        questionId: activeQuestion.id,
        selectedAnswer: selected,
        timeSpentSec: Math.min(elapsedSec, 600),
      });
      setFeedbackMap((prev) => ({ ...prev, [activeQuestion.id]: res }));
      if (res.xp_earned > 0) {
        toast({
          variant: 'success',
          title: `Chính xác! +${res.xp_earned} XP`,
        });
      }
    } catch (err) {
      toast({
        variant: 'error',
        title: 'Không thể chấm câu hỏi',
        description: getErrorMessage(err),
      });
    }
  };

  return (
    <Card className="overflow-hidden border-indigo-200/80">
      <div className="h-1.5 bg-gradient-to-r from-blue-600 via-indigo-600 to-amber-400" />
      <CardHeader className="flex-col gap-3 sm:flex-row sm:items-center sm:justify-between">
        <div>
          <div className="flex flex-wrap items-center gap-2">
            <ClipboardList className="h-5 w-5 text-indigo-600" />
            <h2 className="text-lg font-extrabold text-slate-900">
              {compactHeader
                ? `Luyện đề các tỉnh — Chủ đề ${topicCode ?? ''}`
                : topicTitle
                  ? `Chủ đề ${topicCode}: ${topicTitle}`
                  : 'Ngân hàng câu hỏi đề thi các tỉnh'}
            </h2>
          </div>
          <p className="mt-0.5 text-xs text-slate-500">
            Câu hỏi tuyển chọn từ đề thi thử các Sở GD&amp;ĐT và tài liệu ôn thi TN THPT (chấm điểm
            tức thì, cộng XP luyện tập).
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
            Trộn đề
          </Button>
        </div>
      </CardHeader>

      <CardContent className="space-y-5">
        {/* Bộ lọc nhanh gọn */}
        <div className="flex flex-wrap items-center justify-between gap-2.5 rounded-2xl border border-slate-200/80 bg-slate-50/70 p-3">
          <div className="flex flex-wrap items-center gap-1.5">
            {(
              [
                { key: 'random', label: 'Tất cả' },
                { key: 'unanswered', label: 'Chưa làm' },
                { key: 'wrong_only', label: 'Làm lại câu sai' },
              ] as const
            ).map((item) => (
              <button
                key={item.key}
                type="button"
                onClick={() => setMode(item.key)}
                className={`rounded-lg px-2.5 py-1.5 text-xs font-semibold transition cursor-pointer ${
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
              value={questionType}
              onChange={(e) => setQuestionType(e.target.value as QuestionType | 'all')}
              className="rounded-lg border border-slate-200 bg-white px-2.5 py-1.5 text-xs font-semibold text-slate-700"
            >
              <option value="all">Mọi dạng câu</option>
              <option value="mcq">Trắc nghiệm 4 lựa chọn</option>
              <option value="true_false_group">Đúng / Sai (4 ý)</option>
            </select>

            <select
              aria-label="Lọc mức độ nhận thức"
              value={cognitiveLevel}
              onChange={(e) => setCognitiveLevel(e.target.value as CognitiveLevel | 'all')}
              className="rounded-lg border border-slate-200 bg-white px-2.5 py-1.5 text-xs font-semibold text-slate-700"
            >
              <option value="all">Mọi mức độ</option>
              <option value="biet">Mức Biết</option>
              <option value="hieu">Mức Hiểu</option>
              <option value="van_dung">Mức Vận dụng</option>
            </select>
          </div>
        </div>

        {/* Trạng thái tải / lỗi / rỗng */}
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
            title="Không có câu hỏi khớp bộ lọc hiện tại"
            description="Em hãy chuyển chế độ sang 'Tất cả' hoặc bỏ bớt bộ lọc mức độ/dạng câu để làm tiếp nhé."
            action={
              <Button
                size="sm"
                variant="outline"
                onClick={() => {
                  setMode('random');
                  setCognitiveLevel('all');
                  setQuestionType('all');
                }}
              >
                Đặt lại bộ lọc
              </Button>
            }
          />
        ) : (
          <div className="space-y-4">
            {/* Thanh nhảy nhanh số câu 1..N */}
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
                    onClick={() => setCurrentIdx(idx)}
                    className={`flex h-8 w-8 items-center justify-center rounded-lg text-xs font-bold transition cursor-pointer ${pillClass}`}
                  >
                    {idx + 1}
                  </button>
                );
              })}
            </div>

            {/* Khung hiển thị câu hỏi hiện tại */}
            {(() => {
              const q = activeQuestion;
              const selected = draftAnswers[q.id];
              const feedback = feedbackMap[q.id];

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
                            {Math.round(feedback.score_ratio * 100)}%)
                          </>
                        )}
                      </span>
                    )}
                  </div>

                  <MarkdownRenderer content={q.content_md} className="text-sm" />

                  {/* Phương án MCQ */}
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
                            onClick={() => handleSelectMcq(q.id, opt.key)}
                            className={`flex items-start gap-3 rounded-xl border p-3 text-left text-sm transition cursor-pointer ${
                              correctKey === opt.key
                                ? 'border-emerald-400 bg-emerald-50 text-emerald-950'
                                : feedback && isPicked && correctKey !== opt.key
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
                                  : isPicked
                                    ? 'bg-indigo-600 text-white'
                                    : 'bg-slate-100 text-slate-700'
                              }`}
                            >
                              {opt.key}
                            </span>
                            <span className="leading-6">{opt.text}</span>
                          </button>
                        );
                      })}
                    </div>
                  )}

                  {/* Phương án Đúng/Sai 4 ý */}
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
                            className="flex flex-col justify-between gap-3 rounded-xl border border-slate-200 bg-white p-3 sm:flex-row sm:items-center"
                          >
                            <div className="flex items-start gap-2 text-sm text-slate-800">
                              <span className="font-bold text-indigo-700">{opt.key})</span>
                              <span>{opt.text}</span>
                            </div>
                            <div className="flex shrink-0 items-center gap-2">
                              <button
                                type="button"
                                onClick={() => handleSelectTf(q.id, opt.key, true)}
                                className={`rounded-lg px-3 py-1.5 text-xs font-bold transition cursor-pointer ${
                                  tfSelected === true
                                    ? 'bg-blue-600 text-white'
                                    : 'bg-slate-100 text-slate-600 hover:bg-slate-200'
                                }`}
                              >
                                Đúng
                              </button>
                              <button
                                type="button"
                                onClick={() => handleSelectTf(q.id, opt.key, false)}
                                className={`rounded-lg px-3 py-1.5 text-xs font-bold transition cursor-pointer ${
                                  tfSelected === false
                                    ? 'bg-indigo-600 text-white'
                                    : 'bg-slate-100 text-slate-600 hover:bg-slate-200'
                                }`}
                              >
                                Sai
                              </button>
                              {typeof tfCorrect === 'boolean' && (
                                <span
                                  className={`text-xs font-bold ${
                                    tfSelected === tfCorrect ? 'text-emerald-600' : 'text-rose-600'
                                  }`}
                                >
                                  ({tfCorrect ? 'Đúng' : 'Sai'})
                                </span>
                              )}
                            </div>
                          </div>
                        );
                      })}
                    </div>
                  )}

                  {/* Thanh điều hướng & Kiểm tra */}
                  <div className="mt-5 flex flex-wrap items-center justify-between gap-3">
                    <Button
                      size="sm"
                      variant="outline"
                      disabled={safeIdx === 0}
                      leftIcon={<ArrowLeft className="h-4 w-4" />}
                      onClick={() => setCurrentIdx((i) => Math.max(0, i - 1))}
                    >
                      Câu trước
                    </Button>

                    <div className="flex items-center gap-2">
                      <Button
                        size="sm"
                        variant="primary"
                        isLoading={submitMutation.isPending}
                        onClick={() => void handleSubmitCurrent()}
                      >
                        Kiểm tra đáp án
                      </Button>

                      <Button
                        size="sm"
                        variant="secondary"
                        disabled={safeIdx >= list.length - 1}
                        rightIcon={<ArrowRight className="h-4 w-4" />}
                        onClick={() => setCurrentIdx((i) => Math.min(list.length - 1, i + 1))}
                      >
                        Câu tiếp
                      </Button>
                    </div>
                  </div>

                  {/* Phản hồi & lời giải */}
                  {feedback && (
                    <div
                      className={`mt-4 rounded-xl border p-3.5 text-sm ${
                        feedback.is_correct
                          ? 'border-emerald-200 bg-emerald-50/80 text-emerald-950'
                          : 'border-amber-200 bg-amber-50/80 text-amber-950'
                      }`}
                    >
                      <p className="font-bold">
                        {feedback.is_correct
                          ? 'Chính xác! Rất tốt!'
                          : `Chưa hoàn toàn chính xác (${Math.round(feedback.score_ratio * 100)}%). Xem giải thích bên dưới:`}
                      </p>
                      {feedback.explanation_md && (
                        <div className="mt-2 border-t border-black/10 pt-2">
                          <MarkdownRenderer content={feedback.explanation_md} className="text-sm" />
                        </div>
                      )}
                    </div>
                  )}
                </div>
              );
            })()}
          </div>
        )}
      </CardContent>
    </Card>
  );
}
