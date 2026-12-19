import { zodResolver } from '@hookform/resolvers/zod';
import { KeyRound, LogOut, ShieldAlert } from 'lucide-react';
import { useState } from 'react';
import { useForm } from 'react-hook-form';
import { useNavigate } from 'react-router-dom';
import { z } from 'zod';
import { Button } from '@/components/ui/Button';
import { Card, CardContent } from '@/components/ui/Card';
import { Input } from '@/components/ui/Input';
import { useToast } from '@/components/ui/useToast';
import { getErrorMessage } from '@/lib/utils';
import { getHomePathForRole } from '../authPaths';
import { useAuth } from '../hooks/useAuth';
import { changeAccountPassword } from '../services/authService';

const changePasswordSchema = z
  .object({
    currentPassword: z.string().min(1, 'Vui lòng nhập mật khẩu hiện tại.'),
    newPassword: z.string().min(8, 'Mật khẩu mới phải có tối thiểu 8 ký tự.'),
    confirmPassword: z.string().min(1, 'Vui lòng nhập lại mật khẩu mới.'),
  })
  .refine((data) => data.newPassword !== data.currentPassword, {
    message: 'Mật khẩu mới phải khác mật khẩu hiện tại.',
    path: ['newPassword'],
  })
  .refine((data) => data.newPassword === data.confirmPassword, {
    message: 'Xác nhận mật khẩu mới chưa khớp.',
    path: ['confirmPassword'],
  });

type ChangePasswordValues = z.infer<typeof changePasswordSchema>;

export function ChangePasswordPage() {
  const { profile, refreshProfile, signOut } = useAuth();
  const navigate = useNavigate();
  const { toast } = useToast();
  const [serverError, setServerError] = useState<string | null>(null);

  const {
    register,
    handleSubmit,
    formState: { errors, isSubmitting },
  } = useForm<ChangePasswordValues>({
    resolver: zodResolver(changePasswordSchema),
  });

  const isForced = Boolean(profile?.must_change_password);

  const onSubmit = async (values: ChangePasswordValues) => {
    setServerError(null);
    try {
      await changeAccountPassword(values.currentPassword, values.newPassword);
      const updated = await refreshProfile();
      toast({
        variant: 'success',
        title: 'Đổi mật khẩu thành công',
        description: 'Tài khoản của bạn đã sẵn sàng sử dụng.',
      });
      const role = updated?.role ?? profile?.role ?? 'student';
      navigate(getHomePathForRole(role), { replace: true });
    } catch (err) {
      setServerError(getErrorMessage(err, 'Không thể đổi mật khẩu. Vui lòng thử lại.'));
    }
  };

  return (
    <div className="flex min-h-screen items-center justify-center bg-gradient-to-br from-blue-50 via-indigo-50/70 to-amber-50/50 px-4 py-10">
      <div className="w-full max-w-md">
        <Card className="overflow-hidden shadow-xl shadow-indigo-100/60">
          <div className="h-1.5 bg-gradient-to-r from-amber-400 via-indigo-600 to-blue-600" />
          <CardContent className="p-6 sm:p-7">
            <div className="mb-5 flex items-center gap-3">
              <div className="flex h-12 w-12 items-center justify-center rounded-2xl bg-indigo-100 text-indigo-600">
                <KeyRound className="h-6 w-6" />
              </div>
              <div>
                <h1 className="text-xl font-extrabold text-slate-900">
                  {isForced ? 'Đổi mật khẩu lần đầu' : 'Đổi mật khẩu tài khoản'}
                </h1>
                <p className="text-xs text-slate-500">
                  Tài khoản: <strong className="text-slate-700">{profile?.username}</strong>
                </p>
              </div>
            </div>

            {isForced && (
              <div className="mb-5 flex items-start gap-2.5 rounded-xl border border-amber-200 bg-amber-50 p-3.5 text-xs leading-relaxed text-amber-900">
                <ShieldAlert className="mt-0.5 h-4 w-4 shrink-0 text-amber-600" />
                <span>
                  Để bảo vệ tài khoản học tập của em, hệ thống yêu cầu đặt mật khẩu cá nhân mới
                  (tối thiểu 8 ký tự) trước khi bắt đầu sử dụng.
                </span>
              </div>
            )}

            <form onSubmit={handleSubmit(onSubmit)} className="space-y-4" noValidate>
              {serverError && (
                <div className="rounded-xl border border-rose-200 bg-rose-50 px-4 py-3 text-sm font-medium text-rose-700">
                  {serverError}
                </div>
              )}

              <Input
                label="Mật khẩu hiện tại"
                type="password"
                autoComplete="current-password"
                error={errors.currentPassword?.message}
                {...register('currentPassword')}
              />

              <Input
                label="Mật khẩu mới"
                type="password"
                autoComplete="new-password"
                helperText="Tối thiểu 8 ký tự và khác mật khẩu ban đầu."
                error={errors.newPassword?.message}
                {...register('newPassword')}
              />

              <Input
                label="Nhập lại mật khẩu mới"
                type="password"
                autoComplete="new-password"
                error={errors.confirmPassword?.message}
                {...register('confirmPassword')}
              />

              <Button type="submit" variant="primary" size="lg" className="w-full" isLoading={isSubmitting}>
                Lưu mật khẩu mới
              </Button>
            </form>

            <div className="mt-5 flex items-center justify-between border-t border-slate-100 pt-4 text-xs">
              {!isForced ? (
                <button
                  type="button"
                  onClick={() => navigate(-1)}
                  className="font-medium text-slate-600 hover:text-slate-900 cursor-pointer"
                >
                  ← Quay lại
                </button>
              ) : (
                <span className="text-slate-400">Bắt buộc hoàn tất để tiếp tục</span>
              )}

              <button
                type="button"
                onClick={() => void signOut()}
                className="inline-flex items-center gap-1 font-medium text-rose-600 hover:text-rose-700 cursor-pointer"
              >
                <LogOut className="h-3.5 w-3.5" />
                Đăng xuất
              </button>
            </div>
          </CardContent>
        </Card>
      </div>
    </div>
  );
}
