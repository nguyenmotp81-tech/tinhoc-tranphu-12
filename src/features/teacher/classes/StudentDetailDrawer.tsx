import {
  AlertCircle,
  BookCheck,
  BookOpen,
  ClipboardCheck,
  ExternalLink,
  Flame,
  History,
  Send,
  TrendingUp,
  Zap,
} from 'lucide-react';
import { Link } from 'react-router-dom';
import {
  Area,
  AreaChart,
  CartesianGrid,
  ResponsiveContainer,
  Tooltip,
  XAxis,
  YAxis,
} from 'recharts';
import { EmptyState } from '@/components/common/EmptyState';
import { ErrorState } from '@/components/common/ErrorState';
import { Badge } from '@/components/ui/Badge';
import { Button } from '@/components/ui/Button';
import { Modal } from '@/components/ui/Modal';
import { Skeleton } from '@/components/ui/Skeleton';
import { CompanionAvatar } from '@/features/gamification/components/CompanionAvatar';
import { COGNITIVE_LEVEL_LABELS, STUDY_TRACK_LABELS } from '@/lib/constants';
import { formatDateTimeVN, formatDateVN, getErrorMessage } from '@/lib/utils';
import type { AssignmentPreset } from '../analytics/components/SupportSuggestionsPanel';
import { useStudentDetailReport } from '../hooks/useTeacherAnalytics';

interface StudentDetailDrawerProps {
  studentId: string | null;
  onClose: () => void;
  onAssignStudent: (preset: AssignmentPreset) => void;
}

function cleanSnippet(md: string): string {
  return md
    .replace(/```[\s\S]*?```/g, '[đoạn mã]')
    .replace(/[#*_>`]/g, '')
    .replace(/\s+/g, ' ')
    .trim();
}

export function StudentDetailDrawer({
  studentId,
  onClose,
  onAssignStudent,
}: StudentDetailDrawerProps) {
  const { data, isLoading, error, refetch } = useStudentDetailReport(studentId);

  return (
    <Modal
      open={Boolean(studentId)}
      onClose={onClose}
      title={data ? `Hồ sơ học tập: ${data.student.full_name}` : 'Chi tiết học sinh'}
      description={
        data
          ? `@${data.student.username} • ${data.student.class_name ? `Lớp ${data.student.class_name}` : 'Chưa khai báo lớp'} • ${STUDY_TRACK_LABELS[data.student.track]}`
          : 'Đang tải dữ liệu học tập từ Supabase...'
      }
      maxWidthClass="max-w-4xl"
    >
      {isLoading ? (
        <div className="space-y-4">
          <Skeleton className="h-24 w-full" />
          <Skeleton className="h-48 w-full" />
          <Skeleton className="h-40 w-full" />
        </div>
      ) : error ? (
        <ErrorState message={getErrorMessage(error)} onRetry={() => void refetch()} />
      ) : !data ? null : (
        <div className="space-y-6">
          {/* 1. Thẻ tóm tắt & hành động nhanh */}
          <div className="flex flex-col justify-between gap-4 rounded-2xl bg-gradient-to-br from-slate-900 via-indigo-950 to-blue-950 p-4 text-white sm:flex-row sm:items-center">
            <div className="flex items-center gap-3.5">
              <div className="flex h-16 w-16 shrink-0 items-center justify-center rounded-2xl bg-white/15">
                <CompanionAvatar
                  kind={data.student.companion}
                  level={data.student.level}
                  size={60}
                />
              </div>
              <div>
                <div className="flex flex-wrap items-center gap-2">
                  <span className="text-base font-extrabold">{data.student.full_name}</span>
                  {data.student.class_name && (
                    <span className="rounded-full bg-white/15 px-2.5 py-0.5 text-xs font-semibold text-blue-100">
                      Lớp {data.student.class_name}
                    </span>
                  )}
                  <span className="rounded-full bg-amber-400 px-2.5 py-0.5 text-xs font-bold text-slate-950">
                    Cấp {data.student.level} • {data.student.level_title ?? 'Tân binh'}
                  </span>
                </div>
                <div className="mt-2 flex flex-wrap gap-3 text-xs text-blue-100">
                  <span className="inline-flex items-center gap-1 font-bold text-amber-300">
                    <Zap className="h-3.5 w-3.5" />
                    {data.student.xp.toLocaleString('vi-VN')} XP
                  </span>
                  <span className="inline-flex items-center gap-1 text-orange-200">
                    <Flame className="h-3.5 w-3.5" />
                    Chuỗi {data.student.streak_days} ngày (kỷ lục {data.student.longest_streak})
                  </span>
                  <span>
                    Tiến độ lý thuyết: <strong>{data.student.lessons_completed}/{data.student.total_published_lessons} bài ({data.student.progress_pct}%)</strong>
                  </span>
                </div>
              </div>
            </div>

            <Button
              size="sm"
              variant="gold"
              leftIcon={<Send className="h-3.5 w-3.5" />}
              onClick={() =>
                onAssignStudent({
                  assignmentType: 'practice_topic',
                  title: `Nhiệm vụ ôn tập riêng — ${data.student.full_name}`,
                  studentIds: [data.student.id],
                })
              }
            >
              Giao bài cho em này
            </Button>
          </div>

          {/* 4 ô chỉ số chi tiết */}
          <div className="grid grid-cols-2 gap-3 sm:grid-cols-4">
            <div className="rounded-xl border border-slate-200 bg-slate-50/70 p-3">
              <p className="text-[11px] font-semibold text-slate-500">Bài lý thuyết xong</p>
              <p className="mt-1 text-xl font-extrabold text-slate-900">
                {data.student.lessons_completed}
                <span className="text-xs font-medium text-slate-400">
                  /{data.student.total_published_lessons}
                </span>
              </p>
            </div>
            <div className="rounded-xl border border-slate-200 bg-slate-50/70 p-3">
              <p className="text-[11px] font-semibold text-slate-500">Luyện tập đã làm</p>
              <p className="mt-1 text-xl font-extrabold text-indigo-700">
                {data.student.practice_answered} câu
              </p>
              <p className="text-[11px] text-slate-500">
                {data.student.practice_accuracy !== null
                  ? `Đúng ${data.student.practice_accuracy}%`
                  : 'Chưa có lượt làm'}
              </p>
            </div>
            <div className="rounded-xl border border-slate-200 bg-slate-50/70 p-3">
              <p className="text-[11px] font-semibold text-slate-500">Điểm thi TB (thang 10)</p>
              <p className="mt-1 text-xl font-extrabold text-amber-600">
                {data.student.avg_exam_score !== null ? data.student.avg_exam_score.toFixed(2) : '—'}
              </p>
              <p className="text-[11px] text-slate-500">{data.student.exams_submitted} đề đã thi</p>
            </div>
            <div className="rounded-xl border border-slate-200 bg-slate-50/70 p-3">
              <p className="text-[11px] font-semibold text-slate-500">Hoạt động gần nhất</p>
              <p className="mt-1 text-base font-extrabold text-slate-900">
                {data.student.last_active_date ? formatDateVN(data.student.last_active_date) : 'Chưa học'}
              </p>
              <p className="text-[11px] text-slate-500">
                {data.student.must_change_password ? 'Chưa đổi MK đầu' : 'Đang hoạt động'}
              </p>
            </div>
          </div>

          {/* 2. Sự tiến bộ theo tuần (8 tuần gần nhất) */}
          <section className="rounded-2xl border border-slate-200 bg-white p-4">
            <div className="mb-3 flex items-center justify-between">
              <div className="flex items-center gap-2">
                <TrendingUp className="h-4 w-4 text-emerald-600" />
                <h3 className="text-sm font-bold text-slate-900">Sự tiến bộ theo tuần (8 tuần gần nhất)</h3>
              </div>
              <span className="text-xs text-slate-500">XP &amp; số câu luyện tập mỗi tuần</span>
            </div>
            {data.weekly_progress.every((w) => w.xp_earned === 0 && w.practice_attempts === 0) ? (
              <p className="py-4 text-center text-xs text-slate-500">
                Chưa có hoạt động nào trong 8 tuần gần nhất.
              </p>
            ) : (
              <div className="h-48 w-full">
                <ResponsiveContainer width="100%" height="100%">
                  <AreaChart
                    data={data.weekly_progress}
                    margin={{ top: 6, right: 8, left: -18, bottom: 0 }}
                  >
                    <CartesianGrid strokeDasharray="3 3" stroke="#e2e8f0" />
                    <XAxis dataKey="week_label" tick={{ fontSize: 11, fill: '#475569' }} />
                    <YAxis tick={{ fontSize: 11, fill: '#64748b' }} />
                    <Tooltip />
                    <Area
                      type="monotone"
                      dataKey="xp_earned"
                      name="XP tuần"
                      stroke="#4f46e5"
                      fill="#c7d2fe"
                      strokeWidth={2}
                    />
                    <Area
                      type="monotone"
                      dataKey="practice_attempts"
                      name="Câu luyện tập"
                      stroke="#10b981"
                      fill="#a7f3d0"
                      strokeWidth={2}
                    />
                  </AreaChart>
                </ResponsiveContainer>
              </div>
            )}
          </section>

          {/* 3. Chủ đề đã hoàn thành & Chưa hoàn thành */}
          <div className="grid gap-4 md:grid-cols-2">
            <section className="rounded-2xl border border-emerald-200/80 bg-emerald-50/30 p-4">
              <div className="mb-3 flex items-center justify-between">
                <span className="inline-flex items-center gap-1.5 text-sm font-bold text-emerald-900">
                  <BookCheck className="h-4 w-4 text-emerald-600" />
                  Chủ đề đã hoàn thành ({data.topics_completed.length})
                </span>
              </div>
              {data.topics_completed.length === 0 ? (
                <p className="text-xs text-slate-500">Chưa hoàn thành trọn vẹn chủ đề nào.</p>
              ) : (
                <div className="space-y-2">
                  {data.topics_completed.map((t) => (
                    <div
                      key={t.topic_id}
                      className="rounded-xl border border-emerald-200/70 bg-white px-3 py-2 text-xs"
                    >
                      <div className="flex items-center justify-between gap-2">
                        <span className="font-bold text-emerald-700">Chủ đề {t.code}</span>
                        <span className="font-semibold text-slate-600">
                          {t.practice_accuracy !== null
                            ? `${t.practice_accuracy}% đúng (${t.practice_answered} câu)`
                            : `${t.lessons_completed}/${t.lessons_total} bài`}
                        </span>
                      </div>
                      <p className="mt-0.5 text-slate-800">{t.title}</p>
                    </div>
                  ))}
                </div>
              )}
            </section>

            <section className="rounded-2xl border border-amber-200/80 bg-amber-50/30 p-4">
              <div className="mb-3 flex items-center justify-between">
                <span className="inline-flex items-center gap-1.5 text-sm font-bold text-amber-900">
                  <BookOpen className="h-4 w-4 text-amber-600" />
                  Chủ đề chưa hoàn thành ({data.topics_incomplete.length})
                </span>
              </div>
              {data.topics_incomplete.length === 0 ? (
                <p className="text-xs text-emerald-700">Em đã hoàn thành tất cả các chủ đề!</p>
              ) : (
                <div className="max-h-64 space-y-2 overflow-y-auto pr-1">
                  {data.topics_incomplete.map((t) => (
                    <div
                      key={t.topic_id}
                      className="rounded-xl border border-amber-200/70 bg-white px-3 py-2 text-xs"
                    >
                      <div className="flex items-center justify-between gap-2">
                        <span className="font-bold text-slate-800">
                          {t.code} • {t.lessons_completed}/{t.lessons_total} bài
                        </span>
                        <button
                          type="button"
                          onClick={() =>
                            onAssignStudent({
                              assignmentType: t.next_lesson ? 'lesson' : 'practice_topic',
                              targetId: t.next_lesson ? t.next_lesson.id : t.topic_id,
                              title: t.next_lesson
                                ? `Học bài: ${t.next_lesson.title}`
                                : `Luyện tập Chủ đề ${t.code}`,
                              studentIds: [data.student.id],
                            })
                          }
                          className="cursor-pointer font-semibold text-indigo-600 hover:underline"
                        >
                          Giao bài
                        </button>
                      </div>
                      <p className="mt-0.5 line-clamp-1 text-slate-600">{t.title}</p>
                    </div>
                  ))}
                </div>
              )}
            </section>
          </div>

          {/* 4. Các câu hỏi thường sai */}
          <section className="rounded-2xl border border-slate-200 bg-white p-4">
            <div className="mb-3 flex items-center gap-2">
              <AlertCircle className="h-4 w-4 text-rose-600" />
              <h3 className="text-sm font-bold text-slate-900">
                Các câu hỏi thường sai ({data.frequent_wrong_questions.length})
              </h3>
            </div>
            {data.frequent_wrong_questions.length === 0 ? (
              <p className="text-xs text-slate-500">Học sinh chưa có câu luyện tập nào bị sai.</p>
            ) : (
              <div className="divide-y divide-slate-100">
                {data.frequent_wrong_questions.map((q) => (
                  <div key={q.question_id} className="py-2.5 text-xs">
                    <div className="flex flex-wrap items-center gap-1.5">
                      <Badge tone="blue">{q.topic_code}</Badge>
                      <Badge tone="slate">{COGNITIVE_LEVEL_LABELS[q.cognitive_level]}</Badge>
                      <Badge tone="rose">
                        Sai {q.wrong_count}/{q.total_attempts} lần
                      </Badge>
                      {q.last_wrong_at && (
                        <span className="text-slate-400">
                          Gần nhất: {formatDateVN(q.last_wrong_at)}
                        </span>
                      )}
                    </div>
                    <p className="mt-1 line-clamp-2 text-slate-800">{cleanSnippet(q.content_md)}</p>
                  </div>
                ))}
              </div>
            )}
          </section>

          {/* 5. Kết quả các lần thi */}
          <section className="rounded-2xl border border-slate-200 bg-white p-4">
            <div className="mb-3 flex items-center gap-2">
              <ClipboardCheck className="h-4 w-4 text-amber-500" />
              <h3 className="text-sm font-bold text-slate-900">
                Kết quả các lần thi ({data.exam_history.length})
              </h3>
            </div>
            {data.exam_history.length === 0 ? (
              <EmptyState
                icon={<ClipboardCheck className="h-5 w-5" />}
                title="Chưa có lượt thi nào"
                description="Khi học sinh nộp đề thi thử hoặc đề kiểm tra, kết quả chi tiết sẽ hiện tại đây."
              />
            ) : (
              <div className="overflow-x-auto">
                <table className="w-full min-w-[560px] text-left text-xs">
                  <thead className="border-b border-slate-100 text-slate-500">
                    <tr>
                      <th className="py-2 pr-3">Đề thi</th>
                      <th className="px-2 py-2">Lượt</th>
                      <th className="px-2 py-2">Nhánh</th>
                      <th className="px-2 py-2">Điểm</th>
                      <th className="px-2 py-2">Nộp lúc</th>
                      <th className="py-2 pl-2 text-right">Xem bài</th>
                    </tr>
                  </thead>
                  <tbody className="divide-y divide-slate-100">
                    {data.exam_history.map((ex) => (
                      <tr key={ex.attempt_id}>
                        <td className="py-2 pr-3 font-semibold text-slate-900">{ex.exam_title}</td>
                        <td className="px-2 py-2 text-slate-600">Lượt {ex.attempt_number}</td>
                        <td className="px-2 py-2 uppercase text-slate-600">{ex.chosen_track}</td>
                        <td className="px-2 py-2 font-bold text-indigo-700">
                          {ex.score !== null ? `${ex.score}đ` : '—'}
                          {ex.score10 !== null && ex.total_score !== 10 && (
                            <span className="ml-1 font-normal text-slate-400">
                              ({ex.score10}/10)
                            </span>
                          )}
                        </td>
                        <td className="px-2 py-2 text-slate-500">
                          {ex.submitted_at ? formatDateTimeVN(ex.submitted_at) : '—'}
                        </td>
                        <td className="py-2 pl-2 text-right">
                          <Link
                            to={`/exams/result/${ex.attempt_id}`}
                            className="inline-flex items-center gap-1 font-semibold text-indigo-600 hover:underline"
                          >
                            <span>Chi tiết</span>
                            <ExternalLink className="h-3 w-3" />
                          </Link>
                        </td>
                      </tr>
                    ))}
                  </tbody>
                </table>
              </div>
            )}
          </section>

          {/* 6. Lịch sử học tập gần đây */}
          <section className="rounded-2xl border border-slate-200 bg-white p-4">
            <div className="mb-3 flex items-center gap-2">
              <History className="h-4 w-4 text-indigo-600" />
              <h3 className="text-sm font-bold text-slate-900">Lịch sử học tập gần đây</h3>
            </div>
            {data.recent_activity.length === 0 ? (
              <p className="text-xs text-slate-500">Chưa có lịch sử hoạt động.</p>
            ) : (
              <div className="max-h-56 divide-y divide-slate-100 overflow-y-auto pr-1">
                {data.recent_activity.map((act, idx) => (
                  <div key={`${act.at}-${idx}`} className="flex items-center justify-between gap-3 py-2 text-xs">
                    <div className="min-w-0">
                      <p className="truncate font-semibold text-slate-900">{act.title}</p>
                      <p className="truncate text-slate-500">{act.detail}</p>
                    </div>
                    <span className="shrink-0 text-[11px] text-slate-400">
                      {act.at ? formatDateTimeVN(act.at) : ''}
                    </span>
                  </div>
                ))}
              </div>
            )}
          </section>
        </div>
      )}
    </Modal>
  );
}
