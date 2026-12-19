import { zodResolver } from '@hookform/resolvers/zod';
import { Award, Camera, KeyRound, Lock, Save, UserCheck } from 'lucide-react';
import { useState, type ChangeEvent } from 'react';
import { useForm } from 'react-hook-form';
import { Link } from 'react-router-dom';
import { z } from 'zod';
import { Badge } from '@/components/ui/Badge';
import { Button } from '@/components/ui/Button';
import { Card, CardContent, CardHeader } from '@/components/ui/Card';
import { Input } from '@/components/ui/Input';
import { Select } from '@/components/ui/Select';
import { Skeleton } from '@/components/ui/Skeleton';
import { useToast } from '@/components/ui/useToast';
import { useAuth } from '@/features/auth/hooks/useAuth';
import { updateOwnProfile, uploadOwnAvatar } from '@/features/auth/services/authService';
import { useMyBadges } from '@/features/student-dashboard/hooks/useStudentDashboard';
import { ROLE_LABELS, STUDY_TRACK_LABELS } from '@/lib/constants';
import { formatDateVN, getErrorMessage, getInitials } from '@/lib/utils';

const profileSchema = z.object({
  full_name: z.string().trim().min(2, 'Họ và tên phải có tối thiểu 2 ký tự.'),
  display_name: z.string().trim().min(2, 'Tên hiển thị phải có tối thiểu 2 ký tự.'),
  class_name: z.string().trim().max(32, 'Tên lớp tối đa 32 ký tự.'),
  track: z.enum(['cs', 'ict']),
});

type ProfileFormValues = z.infer<typeof profileSchema>;

export function ProfilePage() {
  const { profile, refreshProfile } = useAuth();
  const { toast } = useToast();
  const { data: badges, isLoading: loadingBadges } = useMyBadges();
  const [uploadingAvatar, setUploadingAvatar] = useState(false);

  const {
    register,
    handleSubmit,
    formState: { errors, isSubmitting },
  } = useForm<ProfileFormValues>({
    resolver: zodResolver(profileSchema),
    values: {
      full_name: profile?.full_name ?? '',
      display_name: profile?.display_name ?? '',
      class_name: profile?.class_name ?? '',
      track: profile?.track ?? 'ict',
    },
  });

  if (!profile) return null;

  const onSubmit = async (values: ProfileFormValues) => {
    try {
      await updateOwnProfile(profile.id, {
        full_name: values.full_name,
        display_name: values.display_name,
        class_name: values.class_name.trim() || null,
        track: values.track,
      });
      await refreshProfile();
      toast({
        variant: 'success',
        title: 'Đã lưu hồ sơ',
        description: 'Thông tin cá nhân và định hướng học tập đã được cập nhật.',
      });
    } catch (err) {
      toast({
        variant: 'error',
        title: 'Cập nhật thất bại',
        description: getErrorMessage(err),
      });
    }
  };

  const handleAvatarChange = async (e: ChangeEvent<HTMLInputElement>) => {
    const file = e.target.files?.[0];
    if (!file) return;
    setUploadingAvatar(true);
    try {
      const publicUrl = await uploadOwnAvatar(profile.id, file);
      await updateOwnProfile(profile.id, { avatar_url: publicUrl });
      await refreshProfile();
      toast({
        variant: 'success',
        title: 'Đã cập nhật ảnh đại diện',
      });
    } catch (err) {
      toast({
        variant: 'error',
        title: 'Không thể tải ảnh',
        description: getErrorMessage(err),
      });
    } finally {
      setUploadingAvatar(false);
      e.target.value = '';
    }
  };

  return (
    <div className="space-y-6">
      <div className="flex flex-col justify-between gap-3 sm:flex-row sm:items-center">
        <div>
          <h1 className="text-2xl font-extrabold text-slate-900">Hồ sơ học tập</h1>
          <p className="text-sm text-slate-500">
            Quản lý thông tin hiển thị, định hướng dự thi và bộ sưu tập huy hiệu
          </p>
        </div>
        <Link to="/change-password">
          <Button variant="outline" size="sm" leftIcon={<KeyRound className="h-4 w-4" />}>
            Đổi mật khẩu
          </Button>
        </Link>
      </div>

      <div className="grid gap-6 lg:grid-cols-12">
        {/* Cột thông tin tài khoản */}
        <Card className="lg:col-span-5">
          <CardHeader>
            <h2 className="text-base font-bold text-slate-900">Thông tin cá nhân</h2>
            <Badge tone="indigo">{ROLE_LABELS[profile.role]}</Badge>
          </CardHeader>
          <CardContent className="space-y-5">
            <div className="flex items-center gap-4">
              <div className="relative">
                {profile.avatar_url ? (
                  <img
                    src={profile.avatar_url}
                    alt={profile.display_name}
                    className="h-18 w-18 rounded-2xl object-cover ring-2 ring-indigo-100"
                  />
                ) : (
                  <div className="flex h-18 w-18 items-center justify-center rounded-2xl bg-gradient-to-br from-blue-600 to-indigo-600 text-xl font-extrabold text-white">
                    {getInitials(profile.display_name)}
                  </div>
                )}
                <label className="absolute -right-1.5 -bottom-1.5 flex h-7 w-7 cursor-pointer items-center justify-center rounded-full bg-amber-400 text-slate-900 shadow hover:bg-amber-500">
                  <Camera className="h-3.5 w-3.5" />
                  <input
                    type="file"
                    accept="image/jpeg,image/png,image/webp"
                    className="hidden"
                    disabled={uploadingAvatar}
                    onChange={(e) => void handleAvatarChange(e)}
                  />
                </label>
              </div>
              <div className="min-w-0">
                <p className="truncate font-bold text-slate-900">{profile.full_name}</p>
                <p className="text-xs text-slate-500">Tên đăng nhập: @{profile.username}</p>
                {profile.class_name ? (
                  <p className="mt-1 text-xs font-semibold text-indigo-600">
                    Lớp: {profile.class_name}
                  </p>
                ) : (
                  <p className="mt-1 text-xs font-medium text-amber-600">
                    Chưa khai báo lớp học
                  </p>
                )}
              </div>
            </div>

            <form onSubmit={handleSubmit(onSubmit)} className="space-y-4">
              <Input
                label="Họ và tên"
                error={errors.full_name?.message}
                {...register('full_name')}
              />
              <Input
                label="Tên hiển thị (trên bảng xếp hạng)"
                error={errors.display_name?.message}
                {...register('display_name')}
              />
              <Input
                label="Lớp học"
                placeholder="Ví dụ: 12A1"
                helperText="Em tự khai báo tên lớp học hiện tại của mình (không bắt buộc định dạng cứng)."
                error={errors.class_name?.message}
                {...register('class_name')}
              />
              <Select
                label="Định hướng dự thi Phần II"
                error={errors.track?.message}
                {...register('track')}
              >
                <option value="ict">{STUDY_TRACK_LABELS.ict}</option>
                <option value="cs">{STUDY_TRACK_LABELS.cs}</option>
              </Select>

              <Button
                type="submit"
                variant="primary"
                className="w-full"
                isLoading={isSubmitting}
                leftIcon={<Save className="h-4 w-4" />}
              >
                Lưu thay đổi
              </Button>
            </form>
          </CardContent>
        </Card>

        {/* Cột huy hiệu */}
        <Card className="lg:col-span-7">
          <CardHeader>
            <div>
              <h2 className="text-base font-bold text-slate-900">Bộ sưu tập huy hiệu</h2>
              <p className="text-xs text-slate-500">
                Hoàn thành các cột mốc học tập để tự động mở khóa huy hiệu và nhận XP thưởng
              </p>
            </div>
            <Award className="h-5 w-5 text-amber-500" />
          </CardHeader>
          <CardContent>
            {loadingBadges ? (
              <div className="grid gap-3 sm:grid-cols-2">
                <Skeleton className="h-24 w-full" />
                <Skeleton className="h-24 w-full" />
                <Skeleton className="h-24 w-full" />
                <Skeleton className="h-24 w-full" />
              </div>
            ) : (
              <div className="grid gap-3 sm:grid-cols-2">
                {(badges ?? []).map((badge) => {
                  const unlocked = Boolean(badge.earned_at);
                  return (
                    <div
                      key={badge.id}
                      className={`rounded-2xl border p-4 transition ${
                        unlocked
                          ? 'border-amber-200 bg-amber-50/60'
                          : 'border-slate-200 bg-slate-50/70 opacity-75'
                      }`}
                    >
                      <div className="flex items-start justify-between gap-2">
                        <div className="flex items-center gap-2.5">
                          <div
                            className={`flex h-9 w-9 items-center justify-center rounded-xl ${
                              unlocked
                                ? 'bg-amber-400 text-slate-900'
                                : 'bg-slate-200 text-slate-500'
                            }`}
                          >
                            {unlocked ? (
                              <UserCheck className="h-4 w-4" />
                            ) : (
                              <Lock className="h-4 w-4" />
                            )}
                          </div>
                          <div>
                            <p className="text-sm font-bold text-slate-900">{badge.name}</p>
                            <p className="text-[11px] font-medium text-amber-700">
                              +{badge.xp_bonus} XP
                            </p>
                          </div>
                        </div>
                      </div>
                      <p className="mt-2 text-xs text-slate-600">{badge.description}</p>
                      <p className="mt-2 text-[11px] font-medium text-slate-500">
                        {unlocked
                          ? `Đạt ngày ${formatDateVN(badge.earned_at)}`
                          : 'Chưa mở khóa'}
                      </p>
                    </div>
                  );
                })}
              </div>
            )}
          </CardContent>
        </Card>
      </div>
    </div>
  );
}
