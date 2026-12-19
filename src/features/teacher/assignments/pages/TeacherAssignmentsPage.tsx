import {
  BookOpen,
  CalendarClock,
  CheckCircle2,
  ClipboardCheck,
  Eye,
  EyeOff,
  Plus,
  Target,
  Users,
} from 'lucide-react';
import { useState } from 'react';
import { EmptyState } from '@/components/common/EmptyState';
import { ErrorState } from '@/components/common/ErrorState';
import { Badge } from '@/components/ui/Badge';
import { Button } from '@/components/ui/Button';
import { Card, CardContent, CardHeader } from '@/components/ui/Card';
import { Modal } from '@/components/ui/Modal';
import { Select } from '@/components/ui/Select';
import { Skeleton } from '@/components/ui/Skeleton';
import { useToast } from '@/components/ui/useToast';
import { ASSIGNMENT_TYPE_LABELS, SUBMISSION_STATUS_LABELS } from '@/lib/constants';
import { formatDateTimeVN, formatDateVN, getErrorMessage } from '@/lib/utils';
import type { AssignmentType } from '@/types/domain';
import { useStudentsOverview } from '../../hooks/useTeacher';
import {
  useTeacherAssignmentDetail,
  useTeacherAssignments,
  useToggleAssignmentPublished,
} from '../../hooks/useTeacherAnalytics';
import { CreateAssignmentModal } from '../components/CreateAssignmentModal';

function scopeLabel(targetClassName: string | null, assignedCount: number): string {
  if (targetClassName === '__CA_NHAN__') {
    return assignedCount === 1 ? 'Cá nhân (1 HS)' : `Nhóm (${assignedCount} HS)`;
  }
  if (!targetClassName) return 'Toàn trường';
  return `Lớp ${targetClassName}`;
}

export function TeacherAssignmentsPage() {
  const { toast } = useToast();
  const [classFilter, setClassFilter] = useState<string>('');
  const [typeFilter, setTypeFilter] = useState<AssignmentType | ''>('');
  const [createOpen, setCreateOpen] = useState(false);
  const [detailId, setDetailId] = useState<string | null>(null);

  const { data: overview } = useStudentsOverview();
  const {
    data: assignments,
    isLoading,
    error,
    refetch,
  } = useTeacherAssignments(classFilter);
  const { data: detail, isLoading: loadingDetail } = useTeacherAssignmentDetail(detailId);
  const toggleMutation = useToggleAssignmentPublished();

  const filtered = (assignments ?? []).filter((a) =>
    typeFilter ? a.assignment_type === typeFilter : true,
  );

  const handleToggle = async (id: string, currentlyPublished: boolean) => {
    try {
      await toggleMutation.mutateAsync({ id, isPublished: !currentlyPublished });
      toast({
        variant: 'success',
        title: currentlyPublished ? 'Đã ẩn nhiệm vụ khỏi học sinh' : 'Đã mở lại nhiệm vụ',
      });
    } catch (err) {
      toast({
        variant: 'error',
        title: 'Không thể cập nhật trạng thái',
        description: getErrorMessage(err),
      });
    }
  };

  return (
    <div className="space-y-6">
      {createOpen && <CreateAssignmentModal open onClose={() => setCreateOpen(false)} />}

      <Modal
        open={Boolean(detailId)}
        onClose={() => setDetailId(null)}
        title={detail?.title ?? 'Tiến độ nộp nhiệm vụ'}
        description={
          detail
            ? `${ASSIGNMENT_TYPE_LABELS[detail.assignment_type]} • ${detail.due_at ? `Hạn: ${formatDateTimeVN(detail.due_at)}` : 'Không giới hạn hạn nộp'}`
            : 'Đang tải danh sách học sinh...'
        }
        maxWidthClass="max-w-3xl"
      >
        {loadingDetail ? (
          <div className="space-y-2.5">
            <Skeleton className="h-10 w-full" />
            <Skeleton className="h-10 w-full" />
            <Skeleton className="h-10 w-full" />
          </div>
        ) : !detail ? null : detail.submissions.length === 0 ? (
          <EmptyState
            icon={<Users className="h-6 w-6" />}
            title="Chưa có học sinh trong danh sách nộp"
            description="Khi học sinh thuộc lớp được giao hoàn thành bài, hệ thống sẽ tự động ghi nhận tại đây."
          />
        ) : (
          <div className="overflow-x-auto">
            <table className="w-full min-w-[540px] text-left text-xs">
              <thead className="border-b border-slate-100 text-slate-500">
                <tr>
                  <th className="py-2 pr-3">Học sinh</th>
                  <th className="px-2 py-2">Lớp</th>
                  <th className="px-2 py-2">Trạng thái</th>
                  <th className="px-2 py-2">Điểm / Kết quả</th>
                  <th className="py-2 pl-2 text-right">Hoàn thành lúc</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-slate-100">
                {detail.submissions.map((sub) => (
                  <tr key={sub.student_id}>
                    <td className="py-2.5 pr-3">
                      <p className="font-semibold text-slate-900">{sub.full_name}</p>
                      <p className="text-[11px] text-slate-400">@{sub.username}</p>
                    </td>
                    <td className="px-2 py-2.5 text-slate-600">{sub.class_name ?? '—'}</td>
                    <td className="px-2 py-2.5">
                      <Badge
                        tone={
                          sub.status === 'completed'
                            ? 'green'
                            : sub.status === 'late'
                              ? 'gold'
                              : sub.status === 'in_progress'
                                ? 'blue'
                                : 'slate'
                        }
                      >
                        {SUBMISSION_STATUS_LABELS[sub.status]}
                      </Badge>
                    </td>
                    <td className="px-2 py-2.5 font-semibold text-indigo-700">
                      {sub.score !== null ? sub.score : '—'}
                    </td>
                    <td className="py-2.5 pl-2 text-right text-slate-500">
                      {sub.completed_at ? formatDateTimeVN(sub.completed_at) : '—'}
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        )}
      </Modal>

      <div className="flex flex-col justify-between gap-4 sm:flex-row sm:items-end">
        <div>
          <p className="text-xs font-bold tracking-wider text-indigo-600 uppercase">
            Quản lý nhiệm vụ
          </p>
          <h1 className="mt-1 text-2xl font-extrabold text-slate-900">
            Giao bài &amp; Theo dõi hoàn thành
          </h1>
          <p className="text-sm text-slate-500">
            Giao bài lý thuyết, bài luyện tập theo chủ đề hoặc đề thi cho cả lớp, nhóm học sinh hoặc từng học sinh
          </p>
        </div>

        <Button
          variant="primary"
          leftIcon={<Plus className="h-4 w-4" />}
          onClick={() => setCreateOpen(true)}
        >
          Giao nhiệm vụ mới
        </Button>
      </div>

      {/* Bộ lọc */}
      <Card>
        <CardHeader className="flex-col gap-3 sm:flex-row sm:items-center">
          <div className="grid w-full gap-3 sm:grid-cols-2 lg:max-w-lg">
            <Select
              label="Lọc theo phạm vi"
              value={classFilter}
              onChange={(e) => setClassFilter(e.target.value)}
            >
              <option value="">Tất cả phạm vi</option>
              <option value="__ALL__">Toàn trường</option>
              <option value="__CA_NHAN__">Nhóm / Cá nhân</option>
              {(overview?.available_classes ?? []).map((cls) => (
                <option key={cls} value={cls}>
                  Lớp {cls}
                </option>
              ))}
            </Select>
            <Select
              label="Loại nhiệm vụ"
              value={typeFilter}
              onChange={(e) => setTypeFilter(e.target.value as AssignmentType | '')}
            >
              <option value="">Tất cả loại</option>
              <option value="lesson">Bài lý thuyết</option>
              <option value="practice_topic">Bài luyện tập</option>
              <option value="exam">Đề thi</option>
            </Select>
          </div>
        </CardHeader>

        <CardContent>
          {isLoading ? (
            <div className="space-y-3">
              <Skeleton className="h-24 w-full" />
              <Skeleton className="h-24 w-full" />
              <Skeleton className="h-24 w-full" />
            </div>
          ) : error ? (
            <ErrorState message={getErrorMessage(error)} onRetry={() => void refetch()} />
          ) : filtered.length === 0 ? (
            <EmptyState
              icon={<CalendarClock className="h-6 w-6" />}
              title="Chưa có nhiệm vụ nào được giao"
              description="Bấm 'Giao nhiệm vụ mới' để giao bài lý thuyết, luyện tập hoặc đề thi cho học sinh."
              action={
                <Button
                  variant="primary"
                  leftIcon={<Plus className="h-4 w-4" />}
                  onClick={() => setCreateOpen(true)}
                >
                  Giao nhiệm vụ đầu tiên
                </Button>
              }
            />
          ) : (
            <div className="space-y-3">
              {filtered.map((item) => {
                const done = item.completed_count + item.late_count;
                const pct =
                  item.assigned_count > 0
                    ? Math.min(100, Math.round((done / item.assigned_count) * 100))
                    : 0;
                const Icon =
                  item.assignment_type === 'lesson'
                    ? BookOpen
                    : item.assignment_type === 'practice_topic'
                      ? Target
                      : ClipboardCheck;

                return (
                  <div
                    key={item.id}
                    className="flex flex-col justify-between gap-4 rounded-2xl border border-slate-200/80 bg-white p-4 transition hover:border-indigo-300 lg:flex-row lg:items-center"
                  >
                    <div className="min-w-0 flex-1 space-y-1.5">
                      <div className="flex flex-wrap items-center gap-2">
                        <Badge tone="indigo">
                          <Icon className="h-3 w-3" />
                          {ASSIGNMENT_TYPE_LABELS[item.assignment_type]}
                        </Badge>
                        <Badge tone="blue">
                          {scopeLabel(item.target_class_name, item.assigned_count)}
                        </Badge>
                        {!item.is_published && <Badge tone="slate">Đang ẩn</Badge>}
                        {item.assignment_type === 'practice_topic' && (
                          <span className="text-xs font-medium text-slate-500">
                            Mục tiêu: {item.target_count} câu
                          </span>
                        )}
                      </div>

                      <h3 className="text-base font-bold text-slate-900">{item.title}</h3>
                      {item.target_title && (
                        <p className="text-xs text-slate-600">Nội dung: {item.target_title}</p>
                      )}
                      {item.description && (
                        <p className="text-xs text-slate-500">{item.description}</p>
                      )}

                      <div className="flex flex-wrap items-center gap-4 pt-1 text-xs text-slate-500">
                        <span>Giao ngày {formatDateVN(item.created_at)}</span>
                        {item.due_at && (
                          <span className="font-medium text-amber-700">
                            Hạn nộp: {formatDateTimeVN(item.due_at)}
                          </span>
                        )}
                      </div>
                    </div>

                    {/* Tiến độ nộp bài & thao tác */}
                    <div className="flex flex-col gap-3 sm:flex-row sm:items-center lg:w-80 lg:justify-end">
                      <div className="min-w-36 flex-1">
                        <div className="flex items-center justify-between text-xs font-semibold">
                          <span className="inline-flex items-center gap-1 text-emerald-700">
                            <CheckCircle2 className="h-3.5 w-3.5" />
                            {done}/{item.assigned_count} đã xong
                          </span>
                          <span className="text-slate-600">{pct}%</span>
                        </div>
                        <div className="mt-1.5 h-2 overflow-hidden rounded-full bg-slate-100">
                          <div
                            className="h-full rounded-full bg-gradient-to-r from-blue-600 to-emerald-500"
                            style={{ width: `${pct}%` }}
                          />
                        </div>
                      </div>

                      <div className="flex items-center gap-1.5">
                        <Button
                          size="sm"
                          variant="outline"
                          onClick={() => setDetailId(item.id)}
                        >
                          Tiến độ
                        </Button>
                        <Button
                          size="sm"
                          variant="ghost"
                          title={item.is_published ? 'Ẩn nhiệm vụ' : 'Hiện nhiệm vụ'}
                          onClick={() => void handleToggle(item.id, item.is_published)}
                        >
                          {item.is_published ? (
                            <EyeOff className="h-4 w-4 text-slate-500" />
                          ) : (
                            <Eye className="h-4 w-4 text-indigo-600" />
                          )}
                        </Button>
                      </div>
                    </div>
                  </div>
                );
              })}
            </div>
          )}
        </CardContent>
      </Card>
    </div>
  );
}
