import { useQuery } from '@tanstack/react-query';
import {
  AlertTriangle,
  CheckCircle2,
  ChevronLeft,
  ChevronRight,
  Clock,
  CloudOff,
  Flag,
  Loader2,
  Send,
} from 'lucide-react';
import { useCallback, useEffect, useMemo, useRef, useState } from 'react';
import { Link, useNavigate, useParams } from 'react-router-dom';
import { ErrorState } from '@/components/common/ErrorState';
import { MarkdownRenderer } from '@/components/common/MarkdownRenderer';
import { Button } from '@/components/ui/Button';
import { Modal } from '@/components/ui/Modal';
import { Skeleton } from '@/components/ui/Skeleton';
import { useToast } from '@/components/ui/useToast';
import { STUDY_TRACK_LABELS } from '@/lib/constants';
import { getErrorMessage } from '@/lib/utils';
import type {
  McqAnswer,
  McqOption,
  QuestionAnswer,
  TrueFalseAnswer,
  TrueFalseOption,
} from '@/types/domain';
import { EXAM_SECTION_LABELS, EXAM_SECTION_SHORT, formatDuration } from '../examLabels';
import { useSubmitExamAttempt } from '../hooks/useExams';
import {
  fetchAttemptQuestions,
  saveExamAnswer,
  type AttemptQuestion,
} from '../services/examService';

type SaveState = 'saving' | 'saved' | 'error';

const SAVE_DEBOUNCE_MS = 500;
const RETRY_MS = 4000;

function isAnswered(q: AttemptQuestion, ans: QuestionAnswer | null | undefined): boolean {
  if (!ans) return false;
  if (q.question_type === 'mcq') return Boolean((ans as McqAnswer).answer);
  const tf = ans as TrueFalseAnswer;
  return (['a', 'b', 'c', 'd'] as const).every((k) => typeof tf[k] === 'boolean');
}

function isPartlyAnswered(q: AttemptQuestion, ans: QuestionAnswer | null | undefined): boolean {
  if (!ans || q.question_type === 'mcq') return false;
  return Object.values(ans).some((v) => typeof v === 'boolean');
}

function flagStorageKey(attemptId: string) {
  return `exam-flags:${attemptId}`;
}

function readFlags(attemptId: string): Set<string> {
  try {
    const raw = localStorage.getItem(flagStorageKey(attemptId));
    return new Set(raw ? (JSON.parse(raw) as string[]) : []);
  } catch {
    return new Set();
  }
}

export function ExamRoomPage() {
  const { attemptId = '' } = useParams<{ attemptId: string }>();
  const navigate = useNavigate();
  const { toast } = useToast();
  const { mutateAsync: submitAttempt } = useSubmitExamAttempt();

  const { data, isLoading, error, refetch } = useQuery({
    queryKey: ['exam-attempt', attemptId],
    enabled: Boolean(attemptId),
    queryFn: () => fetchAttemptQuestions(attemptId),
    staleTime: Infinity,
    gcTime: 0,
    refetchOnWindowFocus: false,
    retry: 1,
  });

  const [answers, setAnswers] = useState<Record<string, QuestionAnswer | null>>({});
  const [saveState, setSaveState] = useState<Record<string, SaveState>>({});
  const [flags, setFlags] = useState<Set<string>>(() => readFlags(attemptId));
  const [current, setCurrent] = useState(0);
  const [remainingSec, setRemainingSec] = useState<number | null>(null);
  const [confirmOpen, setConfirmOpen] = useState(false);
  const [submitting, setSubmitting] = useState(false);

  // Hàng đợi lưu: giữ bản đáp án mới nhất chưa lưu của từng câu
  const pendingRef = useRef<Map<string, QuestionAnswer | null>>(new Map());
  const timersRef = useRef<Map<string, ReturnType<typeof setTimeout>>>(new Map());
  const inflightRef = useRef<Map<string, Promise<void>>>(new Map());
  const submittedRef = useRef(false);

  const finished = error && /kết thúc/i.test(getErrorMessage(error));

  useEffect(() => {
    if (finished) navigate(`/exams/result/${attemptId}`, { replace: true });
  }, [finished, attemptId, navigate]);

  // Khởi tạo đáp án đã lưu trên máy chủ
  useEffect(() => {
    if (!data) return;
    const init: Record<string, QuestionAnswer | null> = {};
    const states: Record<string, SaveState> = {};
    for (const q of data.questions) {
      init[q.question_id] = q.selected_answer;
      if (q.selected_answer) states[q.question_id] = 'saved';
    }
    setAnswers(init);
    setSaveState(states);
  }, [data]);

  useEffect(() => {
    localStorage.setItem(flagStorageKey(attemptId), JSON.stringify([...flags]));
  }, [flags, attemptId]);

  const questions = useMemo(() => data?.questions ?? [], [data]);

  // ----- Lưu tự động ---------------------------------------------------------
  const flushOne = useCallback(
    async (questionId: string): Promise<void> => {
      const prev = inflightRef.current.get(questionId);
      if (prev) await prev.catch(() => undefined);
      if (!pendingRef.current.has(questionId)) return;
      const value = pendingRef.current.get(questionId) ?? null;
      pendingRef.current.delete(questionId);
      setSaveState((s) => ({ ...s, [questionId]: 'saving' }));
      const p = saveExamAnswer(attemptId, questionId, value)
        .then(() => {
          setSaveState((s) => ({
            ...s,
            [questionId]: pendingRef.current.has(questionId) ? 'saving' : 'saved',
          }));
        })
        .catch((err: unknown) => {
          // Giữ lại để thử lưu lại, trừ khi đã có bản mới hơn
          if (!pendingRef.current.has(questionId)) pendingRef.current.set(questionId, value);
          setSaveState((s) => ({ ...s, [questionId]: 'error' }));
          throw err;
        })
        .finally(() => {
          inflightRef.current.delete(questionId);
        });
      inflightRef.current.set(questionId, p);
      return p;
    },
    [attemptId],
  );

  const scheduleSave = useCallback(
    (questionId: string, value: QuestionAnswer | null) => {
      pendingRef.current.set(questionId, value);
      setSaveState((s) => ({ ...s, [questionId]: 'saving' }));
      const t = timersRef.current.get(questionId);
      if (t) clearTimeout(t);
      timersRef.current.set(
        questionId,
        setTimeout(() => {
          timersRef.current.delete(questionId);
          void flushOne(questionId).catch(() => undefined);
        }, SAVE_DEBOUNCE_MS),
      );
    },
    [flushOne],
  );

  const flushAll = useCallback(async (): Promise<boolean> => {
    for (const t of timersRef.current.values()) clearTimeout(t);
    timersRef.current.clear();
    const ids = [...pendingRef.current.keys()];
    const results = await Promise.allSettled(ids.map((id) => flushOne(id)));
    await Promise.allSettled([...inflightRef.current.values()]);
    return results.every((r) => r.status === 'fulfilled') && pendingRef.current.size === 0;
  }, [flushOne]);

  // Thử lưu lại các câu lỗi (mất mạng)
  const hasErrors = Object.values(saveState).includes('error');
  useEffect(() => {
    if (!hasErrors) return;
    const id = setInterval(() => {
      for (const qid of pendingRef.current.keys()) {
        if (!timersRef.current.has(qid) && !inflightRef.current.has(qid)) {
          void flushOne(qid).catch(() => undefined);
        }
      }
    }, RETRY_MS);
    return () => clearInterval(id);
  }, [hasErrors, flushOne]);

  const hasPending = Object.values(saveState).some((s) => s !== 'saved');
  useEffect(() => {
    const handler = (e: BeforeUnloadEvent) => {
      if (pendingRef.current.size > 0 || inflightRef.current.size > 0) {
        e.preventDefault();
      }
    };
    window.addEventListener('beforeunload', handler);
    return () => window.removeEventListener('beforeunload', handler);
  }, []);

  // ----- Nộp bài -------------------------------------------------------------
  const doSubmit = useCallback(
    async (auto: boolean) => {
      if (submittedRef.current) return;
      submittedRef.current = true;
      setSubmitting(true);
      setConfirmOpen(false);
      const allSaved = await flushAll();
      if (!allSaved && !auto) {
        submittedRef.current = false;
        setSubmitting(false);
        toast({
          variant: 'error',
          title: 'Còn câu chưa lưu được',
          description: 'Kiểm tra kết nối mạng rồi bấm Nộp bài lần nữa. Đáp án đã lưu vẫn an toàn.',
        });
        return;
      }
      try {
        const result = await submitAttempt(attemptId);
        localStorage.removeItem(flagStorageKey(attemptId));
        toast({
          variant: 'success',
          title: auto ? 'Hết giờ – bài đã được tự động nộp' : 'Đã nộp bài',
          description: `Điểm của em: ${result.score.toLocaleString('vi-VN')}`,
        });
        navigate(`/exams/result/${attemptId}`, { replace: true });
      } catch (err) {
        submittedRef.current = false;
        setSubmitting(false);
        toast({ variant: 'error', title: 'Chưa nộp được bài', description: getErrorMessage(err) });
      }
    },
    [attemptId, flushAll, navigate, submitAttempt, toast],
  );

  // ----- Đồng hồ theo giờ máy chủ ---------------------------------------------
  useEffect(() => {
    if (!data) return;
    const offset = new Date(data.attempt.server_now).getTime() - Date.now();
    const deadline = new Date(data.attempt.deadline_at).getTime();
    const tick = () => {
      const left = Math.floor((deadline - (Date.now() + offset)) / 1000);
      setRemainingSec(left);
    };
    tick();
    const id = setInterval(tick, 1000);
    return () => clearInterval(id);
  }, [data]);

  const timeUp = remainingSec !== null && remainingSec <= 0;
  const autoTriedRef = useRef(false);
  useEffect(() => {
    if (timeUp && !autoTriedRef.current) {
      autoTriedRef.current = true;
      void doSubmit(true);
    }
  }, [timeUp, doSubmit]);

  // ----- Thao tác trả lời -----------------------------------------------------
  const q = questions[current];

  const setAnswer = (questionId: string, value: QuestionAnswer | null) => {
    if (timeUp || submitting) return;
    setAnswers((a) => ({ ...a, [questionId]: value }));
    scheduleSave(questionId, value);
  };

  const toggleFlag = (questionId: string) => {
    setFlags((prev) => {
      const next = new Set(prev);
      if (next.has(questionId)) next.delete(questionId);
      else next.add(questionId);
      return next;
    });
  };

  // Phím tắt: ← → chuyển câu, A–D chọn đáp án Phần I
  useEffect(() => {
    const handler = (e: KeyboardEvent) => {
      const tag = (e.target as HTMLElement | null)?.tagName;
      if (tag === 'INPUT' || tag === 'TEXTAREA' || tag === 'SELECT' || confirmOpen) return;
      if (e.key === 'ArrowRight') setCurrent((c) => Math.min(questions.length - 1, c + 1));
      if (e.key === 'ArrowLeft') setCurrent((c) => Math.max(0, c - 1));
    };
    window.addEventListener('keydown', handler);
    return () => window.removeEventListener('keydown', handler);
  }, [questions.length, confirmOpen]);

  if (isLoading || finished) {
    return (
      <div className="space-y-4">
        <Skeleton className="h-16" />
        <Skeleton className="h-96" />
      </div>
    );
  }
  if (error || !data) {
    return (
      <ErrorState
        message={getErrorMessage(error, 'Không tải được bài thi.')}
        onRetry={() => void refetch()}
      />
    );
  }

  const answeredCount = questions.filter((x) => isAnswered(x, answers[x.question_id])).length;
  const unanswered = questions.length - answeredCount;
  const flaggedCount = questions.filter((x) => flags.has(x.question_id)).length;
  const lowTime = remainingSec !== null && remainingSec <= 300;

  const sections = [...new Set(questions.map((x) => x.section))];
  const displayNo = (idx: number) => {
    const item = questions[idx];
    return item.section === 'part1_mcq'
      ? `${item.order_index}`
      : `${questions.filter((x, i) => i <= idx && x.section !== 'part1_mcq').length}`;
  };

  const saveIndicator = hasErrors ? (
    <span className="inline-flex items-center gap-1 text-rose-600">
      <CloudOff className="h-3.5 w-3.5" /> Mất kết nối – đang thử lưu lại
    </span>
  ) : hasPending ? (
    <span className="inline-flex items-center gap-1 text-slate-500">
      <Loader2 className="h-3.5 w-3.5 animate-spin" /> Đang lưu…
    </span>
  ) : (
    <span className="inline-flex items-center gap-1 text-emerald-600">
      <CheckCircle2 className="h-3.5 w-3.5" /> Đã lưu tất cả
    </span>
  );

  return (
    <div className="space-y-4 pb-20">
      {/* Thanh trạng thái cố định */}
      <div className="sticky top-0 z-20 -mx-1 rounded-2xl border border-slate-200 bg-white/95 px-4 py-3 shadow-sm backdrop-blur">
        <div className="flex flex-wrap items-center justify-between gap-3">
          <div className="min-w-0">
            <p className="truncate text-sm font-extrabold text-slate-900">{data.attempt.exam_title}</p>
            <p className="text-xs text-slate-500">
              Lần {data.attempt.attempt_number} · Phần II: {STUDY_TRACK_LABELS[data.attempt.chosen_track]} ·{' '}
              {saveIndicator}
            </p>
          </div>
          <div className="flex items-center gap-2">
            <div
              className={`flex items-center gap-1.5 rounded-xl px-3 py-1.5 font-mono text-lg font-extrabold tabular-nums ${
                lowTime ? 'animate-pulse bg-rose-100 text-rose-700' : 'bg-indigo-50 text-indigo-700'
              }`}
              aria-live="polite"
              title="Thời gian còn lại"
            >
              <Clock className="h-4 w-4" />
              {remainingSec === null ? '--:--' : formatDuration(remainingSec)}
            </div>
            <Button
              variant="gold"
              leftIcon={<Send className="h-4 w-4" />}
              isLoading={submitting}
              onClick={() => setConfirmOpen(true)}
            >
              Nộp bài
            </Button>
          </div>
        </div>
        <div className="mt-2 h-1.5 overflow-hidden rounded-full bg-slate-100">
          <div
            className="h-full rounded-full bg-emerald-500 transition-all"
            style={{ width: `${(answeredCount / Math.max(1, questions.length)) * 100}%` }}
          />
        </div>
      </div>

      <div className="grid gap-4 lg:grid-cols-[1fr_280px]">
        {/* Câu hỏi hiện tại */}
        {q && (
          <div className="rounded-2xl border border-slate-200 bg-white p-4 shadow-sm sm:p-6">
            <div className="mb-3 flex flex-wrap items-center justify-between gap-2">
              <div>
                <p className="text-xs font-semibold uppercase tracking-wide text-indigo-600">
                  {EXAM_SECTION_LABELS[q.section]}
                </p>
                <p className="text-lg font-extrabold text-slate-900">
                  Câu {displayNo(current)}{' '}
                  <span className="text-xs font-medium text-slate-500">
                    ({q.points.toLocaleString('vi-VN')} điểm)
                  </span>
                </p>
              </div>
              <button
                type="button"
                onClick={() => toggleFlag(q.question_id)}
                className={`inline-flex cursor-pointer items-center gap-1.5 rounded-lg px-3 py-1.5 text-xs font-semibold transition ${
                  flags.has(q.question_id)
                    ? 'bg-amber-400 text-amber-950'
                    : 'bg-slate-100 text-slate-600 hover:bg-amber-100'
                }`}
              >
                <Flag className="h-3.5 w-3.5" />
                {flags.has(q.question_id) ? 'Đã đánh dấu xem lại' : 'Đánh dấu xem lại'}
              </button>
            </div>

            <MarkdownRenderer preserveLineBreaks content={q.content_md} className="text-[15px]" />

            {q.question_type === 'mcq' ? (
              <div className="mt-4 grid gap-2">
                {(q.options as unknown as McqOption[]).map((opt) => {
                  const chosen = (answers[q.question_id] as McqAnswer | null | undefined)?.answer === opt.key;
                  return (
                    <button
                      key={opt.key}
                      type="button"
                      disabled={timeUp || submitting}
                      onClick={() =>
                        setAnswer(q.question_id, chosen ? null : { answer: opt.key })
                      }
                      className={`flex cursor-pointer items-start gap-3 rounded-xl border-2 p-3 text-left text-sm transition disabled:cursor-not-allowed ${
                        chosen
                          ? 'border-indigo-600 bg-indigo-50'
                          : 'border-slate-200 hover:border-indigo-300 hover:bg-slate-50'
                      }`}
                    >
                      <span
                        className={`flex h-7 w-7 shrink-0 items-center justify-center rounded-full text-sm font-bold ${
                          chosen ? 'bg-indigo-600 text-white' : 'bg-slate-100 text-slate-700'
                        }`}
                      >
                        {opt.key}
                      </span>
                      <MarkdownRenderer preserveLineBreaks content={opt.text} className="min-w-0 flex-1 text-sm" />
                    </button>
                  );
                })}
                <p className="text-[11px] text-slate-400">Bấm lại phương án đã chọn để bỏ chọn.</p>
              </div>
            ) : (
              <div className="mt-4 space-y-2">
                {(q.options as unknown as TrueFalseOption[]).map((opt) => {
                  const tf = (answers[q.question_id] as TrueFalseAnswer | null | undefined) ?? {};
                  const val = tf[opt.key];
                  return (
                    <div
                      key={opt.key}
                      className="flex flex-col gap-2 rounded-xl border border-slate-200 p-3 sm:flex-row sm:items-start"
                    >
                      <div className="flex min-w-0 flex-1 gap-2 text-sm">
                        <span className="font-bold text-slate-900">{opt.key})</span>
                        <MarkdownRenderer preserveLineBreaks content={opt.text} className="min-w-0 flex-1 text-sm" />
                      </div>
                      <div className="flex shrink-0 gap-1.5">
                        {([true, false] as const).map((v) => (
                          <button
                            key={String(v)}
                            type="button"
                            disabled={timeUp || submitting}
                            onClick={() => {
                              const next: TrueFalseAnswer = { ...tf };
                              if (val === v) delete next[opt.key];
                              else next[opt.key] = v;
                              setAnswer(q.question_id, Object.keys(next).length ? next : null);
                            }}
                            className={`min-w-16 cursor-pointer rounded-lg px-3 py-1.5 text-xs font-bold transition disabled:cursor-not-allowed ${
                              val === v
                                ? v
                                  ? 'bg-emerald-600 text-white'
                                  : 'bg-rose-600 text-white'
                                : 'bg-slate-100 text-slate-600 hover:bg-slate-200'
                            }`}
                          >
                            {v ? 'Đúng' : 'Sai'}
                          </button>
                        ))}
                      </div>
                    </div>
                  );
                })}
              </div>
            )}

            <div className="mt-6 flex items-center justify-between gap-2 border-t border-slate-100 pt-4">
              <Button
                variant="outline"
                leftIcon={<ChevronLeft className="h-4 w-4" />}
                disabled={current === 0}
                onClick={() => setCurrent((c) => Math.max(0, c - 1))}
              >
                Câu trước
              </Button>
              <span className="text-xs text-slate-500">
                {current + 1}/{questions.length}
              </span>
              {current < questions.length - 1 ? (
                <Button
                  rightIcon={<ChevronRight className="h-4 w-4" />}
                  onClick={() => setCurrent((c) => Math.min(questions.length - 1, c + 1))}
                >
                  Câu tiếp
                </Button>
              ) : (
                <Button variant="gold" onClick={() => setConfirmOpen(true)}>
                  Nộp bài
                </Button>
              )}
            </div>
          </div>
        )}

        {/* Bảng câu hỏi */}
        <aside className="h-fit space-y-3 rounded-2xl border border-slate-200 bg-white p-4 shadow-sm lg:sticky lg:top-28">
          <p className="text-sm font-bold text-slate-900">
            Đã làm {answeredCount}/{questions.length} câu
          </p>
          {sections.map((sec) => (
            <div key={sec}>
              <p className="mb-1.5 text-[11px] font-semibold uppercase text-slate-500">
                {EXAM_SECTION_SHORT[sec]}
              </p>
              <div className="grid grid-cols-6 gap-1.5">
                {questions.map((item, idx) =>
                  item.section !== sec ? null : (
                    <button
                      key={item.question_id}
                      type="button"
                      onClick={() => setCurrent(idx)}
                      title={flags.has(item.question_id) ? 'Đã đánh dấu xem lại' : undefined}
                      className={`relative h-8 cursor-pointer rounded-md text-xs font-bold transition ${
                        idx === current ? 'ring-2 ring-indigo-600 ring-offset-1' : ''
                      } ${
                        isAnswered(item, answers[item.question_id])
                          ? 'bg-emerald-500 text-white'
                          : isPartlyAnswered(item, answers[item.question_id])
                            ? 'bg-emerald-100 text-emerald-800'
                            : 'bg-slate-100 text-slate-600 hover:bg-slate-200'
                      }`}
                    >
                      {displayNo(idx)}
                      {flags.has(item.question_id) && (
                        <Flag className="absolute -right-1 -top-1 h-3 w-3 fill-amber-400 text-amber-600" />
                      )}
                      {saveState[item.question_id] === 'error' && (
                        <span className="absolute -bottom-0.5 -right-0.5 h-2 w-2 rounded-full bg-rose-500" />
                      )}
                    </button>
                  ),
                )}
              </div>
            </div>
          ))}
          <div className="space-y-1 border-t border-slate-100 pt-2 text-[11px] text-slate-500">
            <p><span className="mr-1 inline-block h-2.5 w-2.5 rounded-sm bg-emerald-500" />Đã trả lời</p>
            <p><span className="mr-1 inline-block h-2.5 w-2.5 rounded-sm bg-emerald-100" />Đúng/Sai còn thiếu ý</p>
            <p><span className="mr-1 inline-block h-2.5 w-2.5 rounded-sm bg-slate-200" />Chưa trả lời</p>
            <p><Flag className="mr-1 inline h-3 w-3 fill-amber-400 text-amber-600" />Cần xem lại ({flaggedCount})</p>
          </div>
          <Link to="/exams" className="block text-center text-xs text-slate-500 hover:underline">
            Rời phòng thi (đồng hồ vẫn chạy)
          </Link>
        </aside>
      </div>

      <Modal
        open={confirmOpen}
        onClose={() => setConfirmOpen(false)}
        title="Nộp bài thi?"
        description="Sau khi nộp em không sửa được đáp án nữa."
      >
        <div className="space-y-3 text-sm">
          <ul className="space-y-1">
            <li>Đã trả lời đầy đủ: <b>{answeredCount}/{questions.length}</b> câu</li>
            {unanswered > 0 && (
              <li className="flex items-center gap-1 text-amber-700">
                <AlertTriangle className="h-4 w-4" /> Còn {unanswered} câu chưa trả lời đủ
              </li>
            )}
            {flaggedCount > 0 && (
              <li className="flex items-center gap-1 text-amber-700">
                <Flag className="h-4 w-4" /> {flaggedCount} câu đang đánh dấu xem lại
              </li>
            )}
            {remainingSec !== null && remainingSec > 0 && (
              <li>Thời gian còn lại: <b>{formatDuration(remainingSec)}</b></li>
            )}
          </ul>
          <div className="flex justify-end gap-2">
            <Button variant="outline" onClick={() => setConfirmOpen(false)}>
              Làm tiếp
            </Button>
            <Button variant="gold" isLoading={submitting} onClick={() => void doSubmit(false)}>
              Nộp bài
            </Button>
          </div>
        </div>
      </Modal>
    </div>
  );
}
