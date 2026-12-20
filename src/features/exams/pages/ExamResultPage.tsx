import { ArrowLeft, Award, CheckCircle2, Clock, RotateCcw, Sparkles, XCircle } from 'lucide-react';
import { useState } from 'react';
import { Link, useParams } from 'react-router-dom';
import { ErrorState } from '@/components/common/ErrorState';
import { MarkdownRenderer } from '@/components/common/MarkdownRenderer';
import { Badge } from '@/components/ui/Badge';
import { Card, CardContent } from '@/components/ui/Card';
import { Skeleton } from '@/components/ui/Skeleton';
import { STUDY_TRACK_LABELS } from '@/lib/constants';
import { getErrorMessage } from '@/lib/utils';
import type { McqAnswer, McqOption, TrueFalseAnswer, TrueFalseOption } from '@/types/domain';
import {
  ATTEMPT_STATUS_LABELS,
  EXAM_SECTION_LABELS,
  formatDateTime,
  formatDuration,
  formatScore,
} from '../examLabels';
import { useAttemptReview } from '../hooks/useExams';
import type { ExamSection, ReviewQuestion } from '../services/examService';

type Filter = 'all' | 'wrong' | 'right';

function sectionSummary(questions: ReviewQuestion[], section: ExamSection) {
  const items = questions.filter((q) => q.section === section);
  return {
    count: items.length,
    score: items.reduce((s, q) => s + q.score_awarded, 0),
    max: items.reduce((s, q) => s + q.points, 0),
    correct: items.filter((q) => q.is_correct).length,
  };
}

function ReviewItem({ q, no }: { q: ReviewQuestion; no: string }) {
  const full = q.score_awarded >= q.points;
  const zero = q.score_awarded === 0;
  return (
    <Card className={full ? 'border-emerald-200' : zero ? 'border-rose-200' : 'border-amber-200'}>
      <CardContent className="space-y-3 p-4">
        <div className="flex flex-wrap items-center justify-between gap-2">
          <p className="font-extrabold text-slate-900">Câu {no}</p>
          <Badge tone={full ? 'green' : zero ? 'rose' : 'gold'}>
            {formatScore(q.score_awarded)}/{formatScore(q.points)} điểm
          </Badge>
        </div>
        <MarkdownRenderer preserveLineBreaks content={q.content_md} className="text-sm" />

        {q.question_type === 'mcq' ? (
          <div className="grid gap-1.5">
            {(q.options as unknown as McqOption[]).map((opt) => {
              const chosen = (q.selected_answer as McqAnswer | null)?.answer === opt.key;
              const correct = (q.correct_answer as McqAnswer).answer === opt.key;
              return (
                <div
                  key={opt.key}
                  className={`flex items-start gap-2 rounded-lg border p-2 text-sm ${
                    correct
                      ? 'border-emerald-400 bg-emerald-50'
                      : chosen
                        ? 'border-rose-400 bg-rose-50'
                        : 'border-slate-200'
                  }`}
                >
                  <span className="font-bold">{opt.key}.</span>
                  <MarkdownRenderer preserveLineBreaks content={opt.text} className="min-w-0 flex-1 text-sm" />
                  {correct && <CheckCircle2 className="h-4 w-4 shrink-0 text-emerald-600" />}
                  {chosen && !correct && <XCircle className="h-4 w-4 shrink-0 text-rose-600" />}
                </div>
              );
            })}
            {!(q.selected_answer as McqAnswer | null)?.answer && (
              <p className="text-xs text-rose-600">Em chưa chọn đáp án câu này.</p>
            )}
          </div>
        ) : (
          <div className="overflow-x-auto">
            <table className="w-full text-sm">
              <thead className="text-xs text-slate-500">
                <tr>
                  <th className="py-1 text-left">Ý</th>
                  <th className="py-1">Em chọn</th>
                  <th className="py-1">Đáp án</th>
                </tr>
              </thead>
              <tbody>
                {(q.options as unknown as TrueFalseOption[]).map((opt) => {
                  const mine = (q.selected_answer as TrueFalseAnswer | null)?.[opt.key];
                  const key = (q.correct_answer as TrueFalseAnswer)[opt.key];
                  const ok = mine === key;
                  return (
                    <tr key={opt.key} className="border-t border-slate-100 align-top">
                      <td className="py-1.5 pr-2">
                        <div className="flex gap-1">
                          <b>{opt.key})</b>
                          <MarkdownRenderer preserveLineBreaks content={opt.text} className="min-w-0 flex-1 text-sm" />
                        </div>
                      </td>
                      <td className={`py-1.5 text-center font-semibold ${ok ? 'text-emerald-600' : 'text-rose-600'}`}>
                        {mine === undefined ? '—' : mine ? 'Đúng' : 'Sai'}
                      </td>
                      <td className="py-1.5 text-center font-semibold text-slate-900">{key ? 'Đúng' : 'Sai'}</td>
                    </tr>
                  );
                })}
              </tbody>
            </table>
          </div>
        )}

        {q.explanation_md && (
          <div className="rounded-xl bg-indigo-50/70 p-3">
            <p className="mb-1 text-xs font-bold text-indigo-700">Lời giải</p>
            <MarkdownRenderer preserveLineBreaks content={q.explanation_md} className="text-sm" />
          </div>
        )}
      </CardContent>
    </Card>
  );
}

export function ExamResultPage() {
  const { attemptId } = useParams<{ attemptId: string }>();
  const { data, isLoading, error, refetch } = useAttemptReview(attemptId);
  const [filter, setFilter] = useState<Filter>('all');

  if (isLoading) {
    return (
      <div className="space-y-4">
        <Skeleton className="h-40" />
        <Skeleton className="h-72" />
      </div>
    );
  }
  if (error || !data) {
    return <ErrorState message={getErrorMessage(error, 'Không tải được kết quả.')} onRetry={() => void refetch()} />;
  }

  const { attempt, questions } = data;
  const sections = [...new Set(questions.map((q) => q.section))];
  const numbering = new Map<string, string>();
  let p2 = 0;
  for (const q of questions) {
    if (q.section === 'part1_mcq') numbering.set(q.question_id, String(q.order_index));
    else numbering.set(q.question_id, String(++p2));
  }
  const shown = questions.filter((q) =>
    filter === 'all' ? true : filter === 'right' ? q.score_awarded >= q.points : q.score_awarded < q.points,
  );
  const wrongCount = questions.filter((q) => q.score_awarded < q.points).length;
  const score = attempt.score ?? 0;

  return (
    <div className="space-y-5">
      <Link to="/exams" className="inline-flex items-center gap-1 text-sm font-semibold text-indigo-600 hover:underline">
        <ArrowLeft className="h-4 w-4" /> Về Chinh phục đề thi
      </Link>

      <section className="rounded-3xl bg-gradient-to-br from-indigo-700 to-blue-900 p-6 text-white shadow-md">
        <p className="text-xs text-blue-100">
          {ATTEMPT_STATUS_LABELS[attempt.status]} · Lần {attempt.attempt_number} · Phần II:{' '}
          {STUDY_TRACK_LABELS[attempt.chosen_track]} · nộp lúc {formatDateTime(attempt.submitted_at)}
        </p>
        <h1 className="mt-1 text-xl font-extrabold sm:text-2xl">{attempt.exam_title}</h1>
        <div className="mt-4 flex flex-wrap items-end gap-6">
          <div>
            <p className="text-5xl font-extrabold text-amber-300">{formatScore(score)}</p>
            <p className="text-xs text-blue-100">trên {formatScore(attempt.total_score)} điểm</p>
          </div>
          <div className="flex flex-wrap gap-3 text-sm">
            <span className="inline-flex items-center gap-1 rounded-xl bg-white/12 px-3 py-1.5">
              <CheckCircle2 className="h-4 w-4" /> {attempt.correct_count}/{questions.length} câu trọn điểm
            </span>
            <span className="inline-flex items-center gap-1 rounded-xl bg-white/12 px-3 py-1.5">
              <Clock className="h-4 w-4" /> {formatDuration(attempt.time_spent_sec)}
            </span>
            <span className="inline-flex items-center gap-1 rounded-xl bg-white/12 px-3 py-1.5">
              <Sparkles className="h-4 w-4" />
              {attempt.xp_earned > 0 ? `+${attempt.xp_earned} XP` : 'Lần làm lại không cộng XP'}
            </span>
            {score >= 8 && (
              <span className="inline-flex items-center gap-1 rounded-xl bg-amber-400 px-3 py-1.5 font-bold text-amber-950">
                <Award className="h-4 w-4" /> {score >= 9 ? 'Xuất sắc!' : 'Giỏi!'}
              </span>
            )}
          </div>
        </div>
      </section>

      <div className="grid gap-3 sm:grid-cols-3">
        {sections.map((sec) => {
          const s = sectionSummary(questions, sec);
          return (
            <Card key={sec}>
              <CardContent className="p-3">
                <p className="text-xs font-semibold text-slate-500">{EXAM_SECTION_LABELS[sec]}</p>
                <p className="text-lg font-extrabold text-slate-900">
                  {formatScore(s.score)} / {formatScore(s.max)}
                </p>
                <p className="text-xs text-slate-500">
                  {s.correct}/{s.count} câu trọn điểm
                </p>
              </CardContent>
            </Card>
          );
        })}
      </div>

      <div className="flex flex-wrap items-center gap-1.5">
        {(
          [
            ['all', `Tất cả (${questions.length})`],
            ['wrong', `Câu sai/thiếu điểm (${wrongCount})`],
            ['right', `Câu trọn điểm (${questions.length - wrongCount})`],
          ] as [Filter, string][]
        ).map(([k, label]) => (
          <button
            key={k}
            type="button"
            onClick={() => setFilter(k)}
            className={`cursor-pointer rounded-xl px-3 py-2 text-xs font-semibold ${
              filter === k ? 'bg-indigo-600 text-white' : 'bg-white text-slate-600 ring-1 ring-slate-200'
            }`}
          >
            {label}
          </button>
        ))}
        <Link
          to="/exams"
          className="ml-auto inline-flex items-center gap-1 text-xs font-semibold text-indigo-600 hover:underline"
        >
          <RotateCcw className="h-3.5 w-3.5" /> Làm lại hoặc chọn đề khác
        </Link>
      </div>

      <div className="space-y-3">
        {shown.map((q) => (
          <ReviewItem key={q.question_id} q={q} no={numbering.get(q.question_id) ?? ''} />
        ))}
      </div>
    </div>
  );
}
