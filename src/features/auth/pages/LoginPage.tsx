import { zodResolver } from '@hookform/resolvers/zod';
import { Eye, EyeOff, GraduationCap, HelpCircle, Lock, LogIn, User } from 'lucide-react';
import { useState } from 'react';
import { useForm } from 'react-hook-form';
import { Link, Navigate, useNavigate } from 'react-router-dom';
import { z } from 'zod';
import { SupabaseConfigBanner } from '@/components/common/SupabaseConfigBanner';
import { Button } from '@/components/ui/Button';
import { Card, CardContent } from '@/components/ui/Card';
import { Input } from '@/components/ui/Input';
import { USERNAME_REGEX } from '@/lib/constants';
import { getErrorMessage, normalizeUsername } from '@/lib/utils';
import { getHomePathForRole } from '../authPaths';
import { useAuth } from '../hooks/useAuth';
import { signInWithUsername } from '../services/authService';

const loginSchema = z.object({
  username: z
    .string()
    .trim()
    .min(3, 'Vui lòng nhập tên đăng nhập (tối thiểu 3 ký tự).')
    .transform((v) => normalizeUsername(v))
    .refine(
      (v) => USERNAME_REGEX.test(v),
      'Tên đăng nhập chỉ gồm chữ thường, số, dấu chấm hoặc gạch dưới.',
    ),
  password: z.string().min(1, 'Vui lòng nhập mật khẩu.'),
});

type LoginFormValues = z.infer<typeof loginSchema>;

export function LoginPage() {
  const { profile, isLoading } = useAuth();
  const navigate = useNavigate();
  const [showPassword, setShowPassword] = useState(false);
  const [serverError, setServerError] = useState<string | null>(null);

  const {
    register,
    handleSubmit,
    formState: { errors, isSubmitting },
  } = useForm<LoginFormValues>({
    resolver: zodResolver(loginSchema),
    defaultValues: { username: '', password: '' },
  });

  if (!isLoading && profile) {
    if (profile.must_change_password) {
      return <Navigate to="/change-password" replace />;
    }
    return <Navigate to={getHomePathForRole(profile.role)} replace />;
  }

  const onSubmit = async (values: LoginFormValues) => {
    setServerError(null);
    try {
      const loggedProfile = await signInWithUsername(values.username, values.password);
      if (loggedProfile.must_change_password) {
        navigate('/change-password', { replace: true });
      } else {
        navigate(getHomePathForRole(loggedProfile.role), { replace: true });
      }
    } catch (err) {
      setServerError(getErrorMessage(err, 'Không thể đăng nhập. Vui lòng kiểm tra lại.'));
    }
  };

  return (
    <div className="flex min-h-screen flex-col bg-gradient-to-br from-blue-50 via-indigo-50/70 to-amber-50/50">
      <SupabaseConfigBanner />

      <div className="flex flex-1 items-center justify-center px-4 py-10">
        <div className="w-full max-w-md">
          <Link to="/" className="mb-6 flex flex-col items-center text-center">
            <div className="flex h-14 w-14 items-center justify-center rounded-2xl bg-gradient-to-br from-blue-600 to-indigo-600 text-amber-300 shadow-lg shadow-indigo-200">
              <GraduationCap className="h-8 w-8" />
            </div>
            <p className="mt-3 text-xs font-bold tracking-wider text-indigo-600 uppercase">
              Trường THPT Trần Phú
            </p>
            <h1 className="mt-1 text-2xl font-extrabold text-slate-900">
              Đăng nhập hệ thống ôn thi
            </h1>
            <p className="mt-1 text-sm text-slate-600">
              Dành cho học sinh lớp 12 và giáo viên môn Tin học
            </p>
          </Link>

          <Card className="overflow-hidden border-slate-200/90 shadow-xl shadow-indigo-100/60">
            <div className="h-1.5 bg-gradient-to-r from-blue-600 via-indigo-600 to-amber-400" />
            <CardContent className="p-6 sm:p-7">
              <form onSubmit={handleSubmit(onSubmit)} className="space-y-4" noValidate>
                {serverError && (
                  <div className="rounded-xl border border-rose-200 bg-rose-50 px-4 py-3 text-sm font-medium text-rose-700">
                    {serverError}
                  </div>
                )}

                <div className="relative">
                  <Input
                    label="Tên đăng nhập"
                    placeholder="Ví dụ: 12a1.nguyenvanan"
                    autoComplete="username"
                    autoFocus
                    className="pl-10"
                    error={errors.username?.message}
                    {...register('username')}
                  />
                  <User className="pointer-events-none absolute top-[38px] left-3.5 h-4 w-4 text-slate-400" />
                </div>

                <div className="relative">
                  <Input
                    label="Mật khẩu"
                    type={showPassword ? 'text' : 'password'}
                    placeholder="Nhập mật khẩu của bạn"
                    autoComplete="current-password"
                    className="pr-10 pl-10"
                    error={errors.password?.message}
                    {...register('password')}
                  />
                  <Lock className="pointer-events-none absolute top-[38px] left-3.5 h-4 w-4 text-slate-400" />
                  <button
                    type="button"
                    onClick={() => setShowPassword((prev) => !prev)}
                    aria-label={showPassword ? 'Ẩn mật khẩu' : 'Hiện mật khẩu'}
                    className="absolute top-[34px] right-2.5 rounded-lg p-1.5 text-slate-400 hover:bg-slate-100 hover:text-slate-600 cursor-pointer"
                  >
                    {showPassword ? <EyeOff className="h-4 w-4" /> : <Eye className="h-4 w-4" />}
                  </button>
                </div>

                <Button
                  type="submit"
                  variant="primary"
                  size="lg"
                  className="w-full"
                  isLoading={isSubmitting}
                  leftIcon={<LogIn className="h-4 w-4" />}
                >
                  Đăng nhập
                </Button>
              </form>

              <div className="mt-6 rounded-xl border border-blue-100 bg-blue-50/70 p-3.5 text-xs leading-relaxed text-slate-600">
                <div className="flex items-start gap-2.5">
                  <HelpCircle className="mt-0.5 h-4 w-4 shrink-0 text-blue-600" />
                  <div>
                    <p className="font-semibold text-slate-800">
                      Chưa có tài khoản hoặc quên mật khẩu?
                    </p>
                    <p className="mt-0.5">
                      Tài khoản do giáo viên bộ môn Tin học cấp trực tiếp cho từng học sinh. Em vui
                      lòng liên hệ giáo viên để nhận tài khoản hoặc đặt lại mật khẩu mới.
                    </p>
                  </div>
                </div>
              </div>
            </CardContent>
          </Card>

          <p className="mt-5 text-center text-xs text-slate-500">
            <Link to="/" className="font-medium text-indigo-600 hover:text-indigo-700">
              ← Quay về trang giới thiệu
            </Link>
          </p>
        </div>
      </div>
    </div>
  );
}
