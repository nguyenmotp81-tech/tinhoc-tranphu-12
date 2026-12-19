import {
  History,
  KeyRound,
  Lock,
  Search,
  Shield,
  Unlock,
  UserPlus,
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
import { useAuth } from '@/features/auth/hooks/useAuth';
import { ROLE_LABELS } from '@/lib/constants';
import { formatDateTimeVN, getErrorMessage } from '@/lib/utils';
import type { UserRole } from '@/types/domain';
import { ProvisionAccountsModal } from '../classes/ProvisionAccountsModal';
import { ResetPasswordModal } from '../classes/ResetPasswordModal';
import {
  useAdminSearchUsers,
  useAdminSetUserRole,
  useAuditLogs,
  useManageAccount,
} from '../hooks/useTeacher';

export function UserRoleManagerPage() {
  const { user: currentUser } = useAuth();
  const { toast } = useToast();

  const [query, setQuery] = useState('');
  const [roleFilter, setRoleFilter] = useState<UserRole | ''>('');
  const [provisionTeacherOpen, setProvisionTeacherOpen] = useState(false);
  const [resetTarget, setResetTarget] = useState<{
    id: string;
    username: string;
    full_name: string;
  } | null>(null);

  const {
    data: users,
    isLoading,
    error,
    refetch,
  } = useAdminSearchUsers({ query, role: roleFilter, limit: 50, offset: 0 });
  const { data: auditLogs } = useAuditLogs();

  const roleMutation = useAdminSetUserRole();
  const manageMutation = useManageAccount();

  const handleRoleChange = async (targetUserId: string, username: string, newRole: UserRole) => {
    try {
      await roleMutation.mutateAsync({ targetUserId, newRole });
      toast({
        variant: 'success',
        title: `Đã đổi vai trò @${username}`,
        description: `Vai trò mới: ${ROLE_LABELS[newRole]}`,
      });
    } catch (err) {
      toast({
        variant: 'error',
        title: 'Không thể đổi vai trò',
        description: getErrorMessage(err),
      });
    }
  };

  const handleToggleLock = async (targetUserId: string, username: string, isActive: boolean) => {
    try {
      await manageMutation.mutateAsync({
        target_user_id: targetUserId,
        action: isActive ? 'lock' : 'unlock',
      });
      toast({
        variant: 'success',
        title: isActive ? `Đã khóa @${username}` : `Đã mở khóa @${username}`,
      });
    } catch (err) {
      toast({
        variant: 'error',
        title: 'Thao tác thất bại',
        description: getErrorMessage(err),
      });
    }
  };

  return (
    <div className="space-y-6">
      <div className="flex flex-col justify-between gap-4 sm:flex-row sm:items-center">
        <div>
          <p className="text-xs font-bold tracking-wider text-amber-600 uppercase">
            Quản trị hệ thống
          </p>
          <h1 className="mt-1 text-2xl font-extrabold text-slate-900">
            Quản lý tài khoản &amp; Phân quyền
          </h1>
          <p className="text-sm text-slate-500">
            Cấp tài khoản giáo viên, điều chỉnh vai trò và giám sát nhật ký bảo mật
          </p>
        </div>

        <Button
          variant="primary"
          leftIcon={<UserPlus className="h-4 w-4" />}
          onClick={() => setProvisionTeacherOpen(true)}
        >
          Cấp tài khoản Giáo viên
        </Button>
      </div>

      {/* Bảng tài khoản */}
      <Card>
        <CardHeader className="flex-col gap-3 sm:flex-row sm:items-center">
          <div className="relative flex-1">
            <Input
              placeholder="Tìm theo tên đăng nhập hoặc họ tên..."
              className="pl-9"
              value={query}
              onChange={(e) => setQuery(e.target.value)}
            />
            <Search className="pointer-events-none absolute top-3 left-3 h-4 w-4 text-slate-400" />
          </div>
          <div className="w-full sm:w-48">
            <Select
              value={roleFilter}
              onChange={(e) => setRoleFilter(e.target.value as UserRole | '')}
            >
              <option value="">Tất cả vai trò</option>
              <option value="student">Học sinh</option>
              <option value="teacher">Giáo viên</option>
              <option value="admin">Quản trị viên</option>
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
          ) : !users || users.length === 0 ? (
            <div className="p-6">
              <EmptyState
                icon={<Shield className="h-6 w-6" />}
                title="Không tìm thấy tài khoản nào"
                description="Thử thay đổi từ khóa tìm kiếm hoặc bộ lọc vai trò."
              />
            </div>
          ) : (
            <div className="overflow-x-auto">
              <table className="w-full min-w-[760px] text-left text-sm">
                <thead className="border-b border-slate-100 bg-slate-50 text-xs font-semibold text-slate-600">
                  <tr>
                    <th className="px-5 py-3">Tài khoản</th>
                    <th className="px-4 py-3">Lớp</th>
                    <th className="px-4 py-3">Vai trò</th>
                    <th className="px-4 py-3">Trạng thái</th>
                    <th className="px-4 py-3">Đăng nhập gần nhất</th>
                    <th className="px-5 py-3 text-right">Thao tác</th>
                  </tr>
                </thead>
                <tbody className="divide-y divide-slate-100">
                  {users.map((item) => {
                    const isSelf = item.id === currentUser?.id;
                    return (
                      <tr key={item.id} className="hover:bg-slate-50/60">
                        <td className="px-5 py-3">
                          <p className="font-semibold text-slate-900">{item.full_name}</p>
                          <p className="font-mono text-xs text-slate-500">@{item.username}</p>
                        </td>
                        <td className="px-4 py-3 text-xs text-slate-600">
                          {item.class_name ?? '—'}
                        </td>
                        <td className="px-4 py-3">
                          <select
                            aria-label={`Vai trò của ${item.username}`}
                            disabled={isSelf || roleMutation.isPending}
                            value={item.role}
                            onChange={(e) =>
                              void handleRoleChange(
                                item.id,
                                item.username,
                                e.target.value as UserRole,
                              )
                            }
                            className="rounded-lg border border-slate-300 bg-white px-2.5 py-1 text-xs font-semibold text-slate-800 disabled:bg-slate-100"
                          >
                            <option value="student">Học sinh</option>
                            <option value="teacher">Giáo viên</option>
                            <option value="admin">Quản trị viên</option>
                          </select>
                        </td>
                        <td className="px-4 py-3">
                          {!item.is_active ? (
                            <Badge tone="rose">Đã khóa</Badge>
                          ) : item.must_change_password ? (
                            <Badge tone="gold">Chưa đổi MK</Badge>
                          ) : (
                            <Badge tone="green">Hoạt động</Badge>
                          )}
                        </td>
                        <td className="px-4 py-3 text-xs text-slate-500">
                          {formatDateTimeVN(item.last_sign_in_at)}
                        </td>
                        <td className="px-5 py-3">
                          <div className="flex justify-end gap-1.5">
                            <button
                              type="button"
                              title="Đặt lại mật khẩu tạm"
                              onClick={() =>
                                setResetTarget({
                                  id: item.id,
                                  username: item.username,
                                  full_name: item.full_name,
                                })
                              }
                              className="rounded-lg border border-slate-200 p-1.5 text-slate-600 hover:bg-indigo-50 hover:text-indigo-700 cursor-pointer"
                            >
                              <KeyRound className="h-4 w-4" />
                            </button>
                            {!isSelf && (
                              <button
                                type="button"
                                title={item.is_active ? 'Khóa tài khoản' : 'Mở khóa tài khoản'}
                                disabled={manageMutation.isPending}
                                onClick={() =>
                                  void handleToggleLock(item.id, item.username, item.is_active)
                                }
                                className="rounded-lg border border-slate-200 p-1.5 text-slate-600 hover:bg-amber-50 hover:text-amber-700 cursor-pointer"
                              >
                                {item.is_active ? (
                                  <Lock className="h-4 w-4" />
                                ) : (
                                  <Unlock className="h-4 w-4" />
                                )}
                              </button>
                            )}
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

      {/* Nhật ký bảo mật gần đây */}
      <Card>
        <CardHeader>
          <div>
            <h2 className="text-base font-bold text-slate-900">Nhật ký thao tác bảo mật</h2>
            <p className="text-xs text-slate-500">20 sự kiện quản trị gần nhất (audit_logs)</p>
          </div>
          <History className="h-5 w-5 text-indigo-600" />
        </CardHeader>
        <CardContent>
          {!auditLogs || auditLogs.length === 0 ? (
            <p className="text-sm text-slate-500">Chưa có nhật ký thao tác nào.</p>
          ) : (
            <div className="divide-y divide-slate-100 text-xs">
              {auditLogs.map((log) => (
                <div key={log.id} className="flex flex-wrap items-center justify-between gap-2 py-2.5">
                  <div className="flex items-center gap-2">
                    <Badge tone="indigo">{log.action}</Badge>
                    <span className="font-medium text-slate-700">{log.entity_type}</span>
                  </div>
                  <span className="text-slate-500">{formatDateTimeVN(log.created_at)}</span>
                </div>
              ))}
            </div>
          )}
        </CardContent>
      </Card>

      <ProvisionAccountsModal
        open={provisionTeacherOpen}
        onClose={() => setProvisionTeacherOpen(false)}
        role="teacher"
      />

      <ResetPasswordModal target={resetTarget} onClose={() => setResetTarget(null)} />
    </div>
  );
}
