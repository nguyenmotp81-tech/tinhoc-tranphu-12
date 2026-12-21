import {
  Download,
  Eye,
  FileSpreadsheet,
  KeyRound,
  Lock,
  Search,
  Send,
  Unlock,
  UserPlus,
  Users,
} from 'lucide-react';
import { useState } from 'react';
import { EmptyState } from '@/components/common/EmptyState';
import { ErrorState } from '@/components/common/ErrorState';
import { Badge } from '@/components/ui/Badge';
import { Button } from '@/components/ui/Button';
import { Card, CardContent, CardHeader } from '@/components/ui/Card';
import { Input } from '@/components/ui/Input';
import { Select } from '@/components/ui/Select';
import { Skeleton } from '@/components/ui/Skeleton';
import { useToast } from '@/components/ui/useToast';
import { STUDY_TRACK_SHORT } from '@/lib/constants';
import { formatDateVN, getErrorMessage } from '@/lib/utils';
import type { AssignmentPreset } from '../analytics/components/SupportSuggestionsPanel';
import { CreateAssignmentModal } from '../assignments/components/CreateAssignmentModal';
import {
  useManageAccount,
  useStudentsOverview,
  useStudentsProgress,
  useStudentsTopicStats,
} from '../hooks/useTeacher';
import { useTeacherAnalytics } from '../hooks/useTeacherAnalytics';
import {
  exportStudentsReportCsv,
  exportStudentsReportExcel,
} from '../services/teacherExport';
import { fetchStudentsProgress } from '../services/teacherService';
import { ProvisionAccountsModal } from './ProvisionAccountsModal';
import { ResetPasswordModal } from './ResetPasswordModal';
import { StudentDetailDrawer } from './StudentDetailDrawer';

export function StudentsManagementPage() {
  const { toast } = useToast();

  const [classFilter, setClassFilter] = useState('');
  const [search, setSearch] = useState('');
  const [provisionOpen, setProvisionOpen] = useState(false);
  const [resetTarget, setResetTarget] = useState<{
    id: string;
    username: string;
    full_name: string;
  } | null>(null);
  const [selectedStudentId, setSelectedStudentId] = useState<string | null>(null);
  const [checkedIds, setCheckedIds] = useState<string[]>([]);
  const [assignPreset, setAssignPreset] = useState<AssignmentPreset | null>(null);
  const [assignOpen, setAssignOpen] = useState(false);
  const [exporting, setExporting] = useState<'csv' | 'excel' | null>(null);

  const { data: overview } = useStudentsOverview();
  const { data: analytics } = useTeacherAnalytics(classFilter);
  const { data: topicStats } = useStudentsTopicStats(classFilter);
  const {
    data: students,
    isLoading,
    error,
    refetch,
  } = useStudentsProgress(classFilter);

  const manageMutation = useManageAccount();
  const totalPublishedLessons = analytics?.summary.total_published_lessons ?? 0;

  const filteredStudents = (students ?? []).filter((st) => {
    const q = search.trim().toLowerCase();
    if (!q) return true;
    return (
      st.full_name.toLowerCase().includes(q) ||
      st.username.toLowerCase().includes(q) ||
      st.display_name.toLowerCase().includes(q) ||
      (st.class_name ?? '').toLowerCase().includes(q)
    );
  });

  const activeVisibleIds = filteredStudents
    .filter((s) => s.is_active)
    .map((s) => s.student_id);
  const allChecked =
    activeVisibleIds.length > 0 && activeVisibleIds.every((id) => checkedIds.includes(id));

  const toggleAll = () => {
    if (allChecked) {
      setCheckedIds((prev) => prev.filter((id) => !activeVisibleIds.includes(id)));
    } else {
      setCheckedIds((prev) => [...new Set([...prev, ...activeVisibleIds])]);
    }
  };

  const toggleOne = (id: string) => {
    setCheckedIds((prev) =>
      prev.includes(id) ? prev.filter((item) => item !== id) : [...prev, id],
    );
  };

  const openAssign = (preset?: AssignmentPreset) => {
    setAssignPreset(preset ?? null);
    setAssignOpen(true);
  };

  const handleToggleLock = async (
    studentId: string,
    username: string,
    currentlyActive: boolean,
  ) => {
    try {
      await manageMutation.mutateAsync({
        target_user_id: studentId,
        action: currentlyActive ? 'lock' : 'unlock',
      });
      toast({
        variant: 'success',
        title: currentlyActive
          ? `Đã khóa tài khoản @${username}`
          : `Đã mở khóa tài khoản @${username}`,
      });
    } catch (err) {
      toast({
        variant: 'error',
        title: 'Thao tác thất bại',
        description: getErrorMessage(err),
      });
    }
  };

  const handleExport = async (kind: 'csv' | 'excel') => {
    setExporting(kind);
    try {
      const rows = await fetchStudentsProgress(classFilter, true);
      if (kind === 'excel') {
        exportStudentsReportExcel(classFilter, rows, totalPublishedLessons, topicStats ?? []);
        toast({
          variant: 'success',
          title: 'Đã xuất báo cáo Excel (.xls)',
          description: 'Gồm trang tính Tiến độ học sinh và Kết quả theo chủ đề.',
        });
      } else {
        exportStudentsReportCsv(classFilter, rows, totalPublishedLessons);
        toast({
          variant: 'success',
          title: 'Đã xuất báo cáo CSV',
          description: 'Tệp định dạng UTF-8 BOM mở chuẩn tiếng Việt trong Excel.',
        });
      }
    } catch (err) {
      toast({
        variant: 'error',
        title: 'Xuất báo cáo thất bại',
        description: getErrorMessage(err),
      });
    } finally {
      setExporting(null);
    }
  };

  return (
    <div className="space-y-6">
      {assignOpen && (
        <CreateAssignmentModal
          open
          preset={assignPreset}
          onClose={() => {
            setAssignOpen(false);
            setAssignPreset(null);
          }}
        />
      )}

      <StudentDetailDrawer
        studentId={selectedStudentId}
        onClose={() => setSelectedStudentId(null)}
        onAssignStudent={(preset) => {
          setSelectedStudentId(null);
          openAssign(preset);
        }}
      />

      <div className="flex flex-col justify-between gap-4 sm:flex-row sm:items-center">
        <div>
          <p className="text-xs font-bold tracking-wider text-indigo-600 uppercase">
            Theo dõi từng học sinh
          </p>
          <h1 className="mt-1 text-2xl font-extrabold text-slate-900">
            Danh sách, Tiến độ &amp; Tài khoản học sinh
          </h1>
          <p className="text-sm text-slate-500">
            Nhấn vào tên học sinh để xem lịch sử học tập, chủ đề đã/chưa xong, câu hay sai, kết quả thi và biểu đồ tiến bộ theo tuần
          </p>
        </div>

        <div className="flex flex-wrap gap-2">
          {checkedIds.length > 0 && (
            <Button
              variant="gold"
              size="sm"
              leftIcon={<Send className="h-4 w-4" />}
              onClick={() =>
                openAssign({
                  studentIds: checkedIds,
                  title: `Nhiệm vụ ôn tập nhóm (${checkedIds.length} học sinh)`,
                })
              }
            >
              Giao bài cho {checkedIds.length} HS
            </Button>
          )}
          <Button
            variant="outline"
            size="sm"
            isLoading={exporting === 'excel'}
            leftIcon={<FileSpreadsheet className="h-4 w-4 text-emerald-600" />}
            onClick={() => void handleExport('excel')}
          >
            Xuất Excel
          </Button>
          <Button
            variant="outline"
            size="sm"
            isLoading={exporting === 'csv'}
            leftIcon={<Download className="h-4 w-4" />}
            onClick={() => void handleExport('csv')}
          >
            Xuất CSV
          </Button>
          <Button
            variant="primary"
            size="sm"
            leftIcon={<UserPlus className="h-4 w-4" />}
            onClick={() => setProvisionOpen(true)}
          >
            Cấp tài khoản
          </Button>
        </div>
      </div>

      <Card>
        <CardHeader className="flex-col gap-3 sm:flex-row sm:items-center">
          <div className="relative flex-1">
            <Input
              placeholder="Tìm họ tên, username hoặc tên lớp..."
              className="pl-9"
              value={search}
              onChange={(e) => setSearch(e.target.value)}
            />
            <Search className="pointer-events-none absolute top-3 left-3 h-4 w-4 text-slate-400" />
          </div>
          <div className="w-full sm:w-52">
            <Select value={classFilter} onChange={(e) => setClassFilter(e.target.value)}>
              <option value="">Tất cả lớp ({overview?.student_count ?? 0})</option>
              {(overview?.available_classes ?? []).map((clsName) => (
                <option key={clsName} value={clsName}>
                  Lớp {clsName}
                </option>
              ))}
              <option value="__UNSET__">Chưa khai báo lớp</option>
            </Select>
          </div>
        </CardHeader>

        <CardContent className="p-0">
          {isLoading ? (
            <div className="space-y-3 p-5">
              <Skeleton className="h-12 w-full" />
              <Skeleton className="h-12 w-full" />
              <Skeleton className="h-12 w-full" />
            </div>
          ) : error ? (
            <div className="p-5">
              <ErrorState message={getErrorMessage(error)} onRetry={() => void refetch()} />
            </div>
          ) : filteredStudents.length === 0 ? (
            <div className="p-6">
              <EmptyState
                icon={<Users className="h-6 w-6" />}
                title={
                  search.trim() || classFilter
                    ? 'Không tìm thấy học sinh phù hợp'
                    : 'Chưa có tài khoản học sinh nào'
                }
                description={
                  search.trim() || classFilter
                    ? 'Hãy thử thay đổi bộ lọc lớp hoặc từ khóa tìm kiếm.'
                    : 'Bấm "Cấp tài khoản" để tạo lẻ hoặc nhập danh sách học sinh từ tệp Excel (.xlsx).'
                }
                action={
                  !search.trim() && !classFilter ? (
                    <Button
                      variant="primary"
                      leftIcon={<UserPlus className="h-4 w-4" />}
                      onClick={() => setProvisionOpen(true)}
                    >
                      Cấp tài khoản học sinh
                    </Button>
                  ) : undefined
                }
              />
            </div>
          ) : (
            <div className="overflow-x-auto">
              <table className="w-full min-w-[960px] text-left text-sm">
                <thead className="border-b border-slate-100 bg-slate-50/80 text-xs font-semibold text-slate-600">
                  <tr>
                    <th className="w-10 py-3 pl-5">
                      <input
                        type="checkbox"
                        checked={allChecked}
                        onChange={toggleAll}
                        aria-label="Chọn tất cả học sinh"
                        className="h-3.5 w-3.5 accent-indigo-600"
                      />
                    </th>
                    <th className="px-3 py-3">Họ tên</th>
                    <th className="px-3 py-3">Lớp</th>
                    <th className="px-3 py-3">Lý thuyết</th>
                    <th className="px-3 py-3">Luyện tập</th>
                    <th className="px-3 py-3">Điểm TB</th>
                    <th className="px-3 py-3">Tổng XP</th>
                    <th className="px-3 py-3">Tiến độ học tập</th>
                    <th className="px-3 py-3">Trạng thái</th>
                    <th className="px-5 py-3 text-right">Thao tác</th>
                  </tr>
                </thead>
                <tbody className="divide-y divide-slate-100">
                  {filteredStudents.map((st) => {
                    const progressPct =
                      totalPublishedLessons > 0
                        ? Math.min(
                            100,
                            Math.round((st.lessons_completed / totalPublishedLessons) * 100),
                          )
                        : 0;
                    const checked = checkedIds.includes(st.student_id);

                    return (
                      <tr key={st.student_id} className="hover:bg-indigo-50/30">
                        <td className="py-3.5 pl-5">
                          <input
                            type="checkbox"
                            disabled={!st.is_active}
                            checked={checked}
                            onChange={() => toggleOne(st.student_id)}
                            aria-label={`Chọn ${st.full_name}`}
                            className="h-3.5 w-3.5 accent-indigo-600"
                          />
                        </td>
                        <td className="px-3 py-3.5">
                          <button
                            type="button"
                            onClick={() => setSelectedStudentId(st.student_id)}
                            className="cursor-pointer text-left group"
                          >
                            <p className="font-semibold text-slate-900 group-hover:text-indigo-700 group-hover:underline">
                              {st.full_name}
                            </p>
                            <p className="font-mono text-xs text-slate-500">
                              @{st.username} • {STUDY_TRACK_SHORT[st.track]}
                            </p>
                          </button>
                        </td>
                        <td className="px-3 py-3.5">
                          {st.class_name ? (
                            <Badge tone="blue">{st.class_name}</Badge>
                          ) : (
                            <span className="text-xs text-slate-400">Chưa rõ</span>
                          )}
                        </td>
                        <td className="px-3 py-3.5 text-xs font-semibold text-slate-800">
                          {st.lessons_completed}
                          {totalPublishedLessons > 0 && (
                            <span className="font-normal text-slate-400">
                              /{totalPublishedLessons} bài
                            </span>
                          )}
                        </td>
                        <td className="px-3 py-3.5 text-xs">
                          <p className="font-semibold text-slate-800">{st.practice_answered} câu</p>
                          {st.practice_accuracy !== null && (
                            <p className="text-[11px] text-slate-500">
                              Đúng {st.practice_accuracy}%
                            </p>
                          )}
                        </td>
                        <td className="px-3 py-3.5 text-xs">
                          <p className="font-bold text-amber-700">
                            {st.avg_exam_score !== null ? `${st.avg_exam_score.toFixed(2)}đ` : '—'}
                          </p>
                          <p className="text-[11px] text-slate-400">{st.exams_submitted} đề</p>
                        </td>
                        <td className="px-3 py-3.5 text-xs">
                          <p className="font-bold text-indigo-700">
                            {st.xp.toLocaleString('vi-VN')} XP
                          </p>
                          <p className="text-[11px] text-slate-500">Cấp {st.level}</p>
                        </td>
                        <td className="px-3 py-3.5">
                          <div className="w-28">
                            <div className="flex items-center justify-between text-[11px] font-semibold">
                              <span className="text-slate-700">{progressPct}%</span>
                              <span className="text-slate-400">
                                {st.last_active_date ? formatDateVN(st.last_active_date) : 'Chưa học'}
                              </span>
                            </div>
                            <div className="mt-1 h-1.5 overflow-hidden rounded-full bg-slate-200">
                              <div
                                className="h-full rounded-full bg-gradient-to-r from-blue-600 to-indigo-600"
                                style={{ width: `${progressPct}%` }}
                              />
                            </div>
                          </div>
                        </td>
                        <td className="px-3 py-3.5">
                          {!st.is_active ? (
                            <Badge tone="rose">Đã khóa</Badge>
                          ) : st.must_change_password ? (
                            <Badge tone="gold">Chưa đổi MK</Badge>
                          ) : (
                            <Badge tone="green">Hoạt động</Badge>
                          )}
                        </td>
                        <td className="px-5 py-3.5">
                          <div className="flex justify-end gap-1.5">
                            <button
                              type="button"
                              title="Xem chi tiết học tập"
                              onClick={() => setSelectedStudentId(st.student_id)}
                              className="cursor-pointer rounded-lg border border-slate-200 p-1.5 text-slate-600 hover:border-indigo-300 hover:bg-indigo-50 hover:text-indigo-700"
                            >
                              <Eye className="h-4 w-4" />
                            </button>
                            <button
                              type="button"
                              title="Giao nhiệm vụ riêng"
                              disabled={!st.is_active}
                              onClick={() =>
                                openAssign({
                                  studentIds: [st.student_id],
                                  title: `Nhiệm vụ ôn tập riêng — ${st.full_name}`,
                                })
                              }
                              className="cursor-pointer rounded-lg border border-slate-200 p-1.5 text-slate-600 hover:border-emerald-300 hover:bg-emerald-50 hover:text-emerald-700 disabled:opacity-40"
                            >
                              <Send className="h-4 w-4" />
                            </button>
                            <button
                              type="button"
                              title="Đặt lại mật khẩu tạm"
                              onClick={() =>
                                setResetTarget({
                                  id: st.student_id,
                                  username: st.username,
                                  full_name: st.full_name,
                                })
                              }
                              className="cursor-pointer rounded-lg border border-slate-200 p-1.5 text-slate-600 hover:border-indigo-300 hover:bg-indigo-50 hover:text-indigo-700"
                            >
                              <KeyRound className="h-4 w-4" />
                            </button>
                            <button
                              type="button"
                              title={st.is_active ? 'Khóa tài khoản' : 'Mở khóa tài khoản'}
                              disabled={manageMutation.isPending}
                              onClick={() =>
                                void handleToggleLock(st.student_id, st.username, st.is_active)
                              }
                              className="cursor-pointer rounded-lg border border-slate-200 p-1.5 text-slate-600 hover:border-amber-300 hover:bg-amber-50 hover:text-amber-700"
                            >
                              {st.is_active ? (
                                <Lock className="h-4 w-4" />
                              ) : (
                                <Unlock className="h-4 w-4" />
                              )}
                            </button>
                          </div>
                        </td>
                      </tr>
                    );
                  })}
                </tbody>
              </table>
            </div>
          )}
        </CardContent>
      </Card>

      <ProvisionAccountsModal
        open={provisionOpen}
        onClose={() => setProvisionOpen(false)}
        role="student"
      />

      <ResetPasswordModal target={resetTarget} onClose={() => setResetTarget(null)} />
    </div>
  );
}
