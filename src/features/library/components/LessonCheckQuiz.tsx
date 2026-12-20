import {
  Award,
  CheckCircle2,
  HelpCircle,
  Sparkles,
  XCircle,
} from 'lucide-react';
import { useState } from 'react';
import { MarkdownRenderer } from '@/components/common/MarkdownRenderer';
import { OptionText } from '@/components/common/OptionText';
import { Badge } from '@/components/ui/Badge';
import { Button } from '@/components/ui/Button';
import { Card, CardContent, CardHeader } from '@/components/ui/Card';
import { useToast } from '@/components/ui/useToast';
import {
  CelebrationOverlay,
  type CelebrationPayload,
} from '@/features/gamification/components/CelebrationOverlay';
import { COGNITIVE_LEVEL_LABELS } from '@/lib/constants';
import { getErrorMessage } from '@/lib/utils';
import type {
  McqAnswer,
  McqOption,
  PracticeSubmitResponse,
  QuestionAnswer,
  QuestionRow,
  TrueFalseAnswer,
  TrueFalseOption,
} from '@/types/domain';
import { useCompleteLesson, useSubmitLessonCheck } from '../hooks/useLibrary';

interface LessonCheckQuestionItem extends QuestionRow {
  latest_attempt: {
    is_correct: boolean;
    score_ratio: number;
    selected_answer: QuestionAnswer;
  } | null;
}

interface LessonCheckQuizProps {
  lessonId: string;
  topicSlug: string;
  lessonSlug: string;
  xpReward: number;
  isCompleted: boolean;
  questions: LessonCheckQuestionItem[];
}

export function LessonCheckQuiz({
  lessonId,
  topicSlug,
  lessonSlug,
  xpReward,
  isCompleted,
  questions,
}: LessonCheckQuizProps) {
  const { toast } = useToast();
  const submitMutation = useSubmitLessonCheck(topicSlug, lessonSlug);
  const completeMutation = useCompleteLesson();

  const [draftAnswers, setDraftAnswers] = useState<Record<string, QuestionAnswer>>({});
  const [feedbackMap, setFeedbackMap] = useState<Record<string, PracticeSubmitResponse>>({});
  const [submittingId, setSubmittingId] = useState<string | null>(null);
  const [celebration, setCelebration] = useState<CelebrationPayload | null>(null);

  const totalCount = questions.length;
  const passedCount = questions.filter((q) => {
    const live = feedbackMap[q.id];
    if (live) return live.is_correct;
    return q.latest_attempt?.is_correct ?? false;
  }).length;

  const passPercent = totalCount > 0 ? Math.round((passedCount / totalCount) * 100) : 100;
  const canComplete = totalCount === 0 || passPercent >= 80;

  const getSelected = (q: LessonCheckQuestionItem): QuestionAnswer | undefined => {
    return draftAnswers[q.id] ?? q.latest_attempt?.selected_answer;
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

  const handleCheckQuestion = async (q: LessonCheckQuestionItem) => {
    const selected = getSelected(q);
    if (!selected) {
      toast({
        variant: 'info',
        title: 'Em chưa chọn đáp án',
        description: 'Hãy chọn phương án trước khi kiểm tra.',
      });
      return;
    }

    if (q.question_type === 'true_false_group') {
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

    setSubmittingId(q.id);
    try {
      const res = await submitMutation.mutateAsync({
        questionId: q.id,
        selectedAnswer: selected,
      });
      setFeedbackMap((prev) => ({ ...prev, [q.id]: res }));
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
    } finally {
      setSubmittingId(null);
    }
  };

  const handleCompleteLesson = async () => {
    try {
      const res = await completeMutation.mutateAsync(lessonId);
      if (res.xp_earned > 0) {
        setCelebration({
          title: 'Hoàn thành bài lý thuyết!',
          subtitle: `Kết quả kiểm tra nhanh đạt ${res.check_score}%. Em đã ghi thêm một cột mốc mới hôm nay!`,
          xpEarned: res.xp_earned,
          highlight: 'Tiến độ nhiệm vụ hằng ngày, chuỗi ngày học và huy hiệu của em đã được cập nhật.',
        });
      } else {
        toast({
          variant: 'success',
          title: 'Đã ghi nhận hoàn thành bài học',
          description: `Kết quả kiểm tra nhanh: ${res.check_score}%. Em có thể xem lại bài bất cứ lúc nào.`,
        });
      }
    } catch (err) {
      toast({
        variant: 'error',
        title: 'Chưa đủ điều kiện hoàn thành',
        description: getErrorMessage(err),
      });
    }
  };

  return (
    <>
      <CelebrationOverlay data={celebration} onClose={() => setCelebration(null)} />
      <Card id="tu-kiem-tra" className="scroll-mt-24 overflow-hidden border-indigo-200/80">
      <div className="h-1.5 bg-gradient-to-r from-blue-600 via-indigo-600 to-amber-400" />
      <CardHeader className="flex-col gap-3 sm:flex-row sm:items-center">
        <div>
          <div className="flex items-center gap-2">
            <HelpCircle className="h-5 w-5 text-indigo-600" />
            <h2 className="text-lg font-extrabold text-slate-900">
              Câu hỏi tự kiểm tra cuối bài
            </h2>
          </div>
          <p className="mt-0.5 text-xs text-slate-500">
            {totalCount > 0
              ? `Đạt tối thiểu 80% câu kiểm tra đúng để ghi nhận hoàn thành bài học và nhận +${xpReward} XP.`
              : `Bài học này không yêu cầu kiểm tra nhanh. Em có thể đánh dấu hoàn thành ngay để nhận +${xpReward} XP.`}
          </p>
        </div>

        {totalCount > 0 && (
          <Badge tone={passPercent >= 80 ? 'green' : 'gold'}>
            Đạt {passedCount}/{totalCount} câu ({passPercent}%)
          </Badge>
        )}
      </CardHeader>

      <CardContent className="space-y-5">
        {questions.map((q, index) => {
          const selected = getSelected(q);
          const feedback = feedbackMap[q.id];
          const passed = feedback ? feedback.is_correct : q.latest_attempt?.is_correct;

          return (
            <div
              key={q.id}
              className="rounded-2xl border border-slate-200/90 bg-slate-50/60 p-4 sm:p-5"
            >
              <div className="mb-3 flex flex-wrap items-center justify-between gap-2">
                <div className="flex flex-wrap items-center gap-2">
                  <span className="rounded-lg bg-indigo-600 px-2.5 py-0.5 text-xs font-bold text-white">
                    Câu {index + 1}
                  </span>
                  <Badge tone="blue">{COGNITIVE_LEVEL_LABELS[q.cognitive_level]}</Badge>
                  <Badge tone="slate">
                    {q.question_type === 'mcq' ? 'Trắc nghiệm 4 lựa chọn' : 'Đúng / Sai (4 ý)'}
                  </Badge>
                </div>

                {passed === true && (
                  <span className="inline-flex items-center gap-1 text-xs font-bold text-emerald-600">
                    <CheckCircle2 className="h-4 w-4" />
                    Đã đạt
                  </span>
                )}
                {passed === false && (
                  <span className="inline-flex items-center gap-1 text-xs font-bold text-rose-600">
                    <XCircle className="h-4 w-4" />
                    Chưa đúng — làm lại được
                  </span>
                )}
              </div>

              <MarkdownRenderer preserveLineBreaks content={q.content_md} className="text-sm" />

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
                            : isPicked
                              ? 'border-indigo-500 bg-indigo-50 text-indigo-950 ring-1 ring-indigo-300'
                              : 'border-slate-200 bg-white text-slate-700 hover:border-indigo-300'
                        }`}
                      >
                        <span
                          className={`flex h-6 w-6 shrink-0 items-center justify-center rounded-full text-xs font-bold ${
                            isPicked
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
                          <OptionText text={opt.text} />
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

              <div className="mt-4 flex items-center justify-end">
                <Button
                  size="sm"
                  variant="secondary"
                  isLoading={submittingId === q.id}
                  onClick={() => void handleCheckQuestion(q)}
                >
                  Kiểm tra câu {index + 1}
                </Button>
              </div>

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
                      ? 'Chính xác!'
                      : `Chưa hoàn toàn chính xác (tỷ lệ đúng: ${Math.round(feedback.score_ratio * 100)}%). Em hãy xem giải thích rồi thử lại nhé!`}
                  </p>
                  {feedback.explanation_md && (
                    <div className="mt-2 border-t border-black/10 pt-2">
                      <MarkdownRenderer preserveLineBreaks content={feedback.explanation_md} className="text-sm" />
                    </div>
                  )}
                </div>
              )}
            </div>
          );
        })}

        {/* Khối hoàn thành bài học */}
        <div className="flex flex-col items-start justify-between gap-4 rounded-2xl border border-indigo-100 bg-gradient-to-r from-blue-50 via-indigo-50 to-amber-50 p-4 sm:flex-row sm:items-center">
          <div className="flex items-start gap-3">
            <div className="flex h-10 w-10 shrink-0 items-center justify-center rounded-xl bg-indigo-600 text-amber-300">
              {isCompleted ? <Award className="h-5 w-5" /> : <Sparkles className="h-5 w-5" />}
            </div>
            <div>
              <p className="font-bold text-slate-900">
                {isCompleted
                  ? 'Em đã hoàn thành bài học này!'
                  : canComplete
                    ? 'Đủ điều kiện hoàn thành bài học'
                    : 'Hoàn thành câu kiểm tra nhanh (≥ 80%) để mở khóa hoàn thành'}
              </p>
              <p className="text-xs text-slate-600">
                {isCompleted
                  ? 'Em có thể xem lại lý thuyết và làm lại câu hỏi kiểm tra không giới hạn số lần.'
                  : `Nhấn nút bên cạnh để lưu tiến độ và nhận +${xpReward} XP cho lần hoàn thành đầu tiên.`}
              </p>
            </div>
          </div>

          <Button
            variant={isCompleted ? 'outline' : 'gold'}
            disabled={!canComplete}
            isLoading={completeMutation.isPending}
            leftIcon={<CheckCircle2 className="h-4 w-4" />}
            onClick={() => void handleCompleteLesson()}
          >
            {isCompleted ? 'Cập nhật kết quả kiểm tra' : 'Đánh dấu hoàn thành bài'}
          </Button>
        </div>
      </CardContent>
    </Card>
    </>
  );
}
