import {
  Download,
  KeyRound,
  Lock,
  Search,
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
import { exportToCsv, formatDateVN, getErrorMessage } from '@/lib/utils';
import {
  useManageAccount,
  useStudentsOverview,
  useStudentsProgress,
} from '../hooks/useTeacher';
import { fetchStudentsProgress } from '../services/teacherService';
import { ProvisionAccountsModal } from './ProvisionAccountsModal';
import { ResetPasswordModal } from './ResetPasswordModal';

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
  const [exporting, setExporting] = useState(false);

  const { data: overview } = useStudentsOverview();
  const {
    data: students,
    isLoading,
    error,
    refetch,
  } = useStudentsProgress(classFilter);

  const manageMutation = useManageAccount();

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

  const handleToggleLock = async (studentId: string, username: string, currentlyActive: boolean) => {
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

  const handleExportCsv = async () => {
    setExporting(true);
    try {
      const rows = await fetchStudentsProgress(classFilter, true);
      const suffix = classFilter && classFilter !== '__UNSET__' ? `-${classFilter}` : '-toan-khoi';
      exportToCsv(
        `danh-sach-hoc-sinh${suffix}.csv`,
        [
          'Tên đăng nhập',
          'Họ và tên',
          'Lớp khai báo',
          'Định hướng',
          'Cấp độ',
          'XP',
          'Chuỗi ngày',
          'Bài học hoàn thành',
          'Câu luyện tập',
          'Điểm thi TB',
          'Trạng thái MK',
          'Trạng thái tài khoản',
        ],
        rows.map((r) => [
          r.username,
          r.full_name,
          r.class_name ?? 'Chưa khai báo',
          STUDY_TRACK_SHORT[r.track],
          r.level,
          r.xp,
          r.streak_days,
          r.lessons_completed,
          r.practice_answered,
          r.avg_exam_score ?? '',
          r.must_change_password ? 'Chưa đổi MK đầu' : 'Đã đổi',
          r.is_active ? 'Đang hoạt động' : 'Đã khóa',
        ]),
      );
      toast({
        variant: 'success',
        title: 'Đã xuất báo cáo CSV',
        description: 'Tệp định dạng UTF-8 mở chuẩn tiếng Việt trong Excel.',
      });
    } catch (err) {
      toast({
        variant: 'error',
        title: 'Xuất báo cáo thất bại',
        description: getErrorMessage(err),
      });
    } finally {
      setExporting(false);
    }
  };

  return (
    <div className="space-y-6">
      <div className="flex flex-col justify-between gap-4 sm:flex-row sm:items-center">
        <div>
          <p className="text-xs font-bold tracking-wider text-indigo-600 uppercase">
            Quản lý tài khoản
          </p>
          <h1 className="mt-1 text-2xl font-extrabold text-slate-900">
            Danh sách &amp; Tài khoản học sinh
          </h1>
          <p className="text-sm text-slate-500">
            Cấp tài khoản lẻ hoặc hàng loạt, đặt lại mật khẩu tạm và lọc nhanh theo lớp học sinh khai báo
          </p>
        </div>

        <div className="flex flex-wrap gap-2">
          <Button
            variant="outline"
            size="sm"
            isLoading={exporting}
            leftIcon={<Download className="h-4 w-4" />}
            onClick={() => void handleExportCsv()}
          >
            Xuất CSV
          </Button>
          <Button
            variant="primary"
            size="sm"
            leftIcon={<UserPlus className="h-4 w-4" />}
            onClick={() => setProvisionOpen(true)}
          >
            Cấp tài khoản học sinh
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
            <Select
              value={classFilter}
              onChange={(e) => setClassFilter(e.target.value)}
            >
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
                    : 'Bấm "Cấp tài khoản học sinh" để tạo lẻ hoặc nhập danh sách học sinh từ tệp CSV / Excel.'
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
              <table className="w-full min-w-[780px] text-left text-sm">
                <thead className="border-b border-slate-100 bg-slate-50/80 text-xs font-semibold text-slate-600">
                  <tr>
                    <th className="px-5 py-3">Học sinh</th>
                    <th className="px-4 py-3">Lớp khai báo</th>
                    <th className="px-4 py-3">Nhánh</th>
                    <th className="px-4 py-3">Tiến độ / XP</th>
                    <th className="px-4 py-3">Hoạt động gần nhất</th>
                    <th className="px-4 py-3">Trạng thái</th>
                    <th className="px-5 py-3 text-right">Thao tác</th>
                  </tr>
                </thead>
                <tbody className="divide-y divide-slate-100">
                  {filteredStudents.map((st) => (
                    <tr key={st.student_id} className="hover:bg-slate-50/60">
                      <td className="px-5 py-3.5">
                        <p className="font-semibold text-slate-900">{st.full_name}</p>
                        <p className="font-mono text-xs text-slate-500">@{st.username}</p>
                      </td>
                      <td className="px-4 py-3.5">
                        {st.class_name ? (
                          <Badge tone="blue">{st.class_name}</Badge>
                        ) : (
                          <span className="text-xs text-slate-400">Chưa khai báo</span>
                        )}
                      </td>
                      <td className="px-4 py-3.5">
                        <Badge tone={st.track === 'cs' ? 'indigo' : 'slate'}>
                          {STUDY_TRACK_SHORT[st.track]}
                        </Badge>
                      </td>
                      <td className="px-4 py-3.5 text-xs">
                        <p className="font-semibold text-slate-900">
                          Cấp {st.level} • {st.xp} XP
                        </p>
                        <p className="text-slate-500">
                          {st.lessons_completed} bài • {st.practice_answered} câu
                        </p>
                      </td>
                      <td className="px-4 py-3.5 text-xs text-slate-600">
                        {formatDateVN(st.last_active_date)}
                      </td>
                      <td className="px-4 py-3.5">
                        {!st.is_active ? (
                          <Badge tone="rose">Đã khóa</Badge>
                        ) : st.must_change_password ? (
                          <Badge tone="gold">Chưa đổi MK đầu</Badge>
                        ) : (
                          <Badge tone="green">Hoạt động</Badge>
                        )}
                      </td>
                      <td className="px-5 py-3.5">
                        <div className="flex justify-end gap-1.5">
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
                            className="rounded-lg border border-slate-200 p-1.5 text-slate-600 hover:border-indigo-300 hover:bg-indigo-50 hover:text-indigo-700 cursor-pointer"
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
                            className="rounded-lg border border-slate-200 p-1.5 text-slate-600 hover:border-amber-300 hover:bg-amber-50 hover:text-amber-700 cursor-pointer"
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
                  ))}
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
