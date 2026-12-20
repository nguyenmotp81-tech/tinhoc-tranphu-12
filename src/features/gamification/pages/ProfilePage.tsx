import { zodResolver } from '@hookform/resolvers/zod';
import { useQueryClient } from '@tanstack/react-query';
import { Award, Camera, Flame, History, KeyRound, Save, Shirt, Sparkles, Wand2, Zap } from 'lucide-react';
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
import { ROLE_LABELS, STUDY_TRACK_LABELS } from '@/lib/constants';
import { getErrorMessage, getInitials } from '@/lib/utils';
import { BadgeGrid } from '../components/BadgeGrid';
import { COMPANION_STAGES, COMPANIONS } from '../companions';
import { CompanionAvatar } from '../components/CompanionAvatar';
import { CompanionPickerModal } from '../components/CompanionPickerModal';
import { WardrobeModal } from '../components/WardrobeModal';
import { sanitizeOutfit } from '../wardrobe';
import { XpHistoryList } from '../components/XpHistoryList';
import { useStudentHome } from '../hooks/useGamification';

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
  const qc = useQueryClient();
  const { data: home, isLoading: loadingHome } = useStudentHome();
  const [uploadingAvatar, setUploadingAvatar] = useState(false);
  const [pickerOpen, setPickerOpen] = useState(false);
  const [wardrobeOpen, setWardrobeOpen] = useState(false);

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

  const companion = home?.companion ?? 'bit';
  const level = home?.level ?? profile.level;
  const outfit = sanitizeOutfit(profile.companion_outfit, level);
  const xp = home?.xp ?? profile.xp;
  const levelTitle = home?.level_title ?? 'Tân binh Tin học';
  const streakDays = home?.streak_days ?? profile.streak_days;
  const badges = home?.badges ?? [];
  const earnedCount = badges.filter((b) => Boolean(b.earned_at)).length;
  const stageIdx = Math.min(6, Math.max(1, Math.round(level)));

  const onSubmit = async (values: ProfileFormValues) => {
    try {
      await updateOwnProfile(profile.id, {
        full_name: values.full_name,
        display_name: values.display_name,
        class_name: values.class_name.trim() || null,
        track: values.track,
      });
      await Promise.all([
        refreshProfile(),
        qc.invalidateQueries({ queryKey: ['student-home'] }),
        qc.invalidateQueries({ queryKey: ['leaderboard'] }),
      ]);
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
      await Promise.all([
        refreshProfile(),
        qc.invalidateQueries({ queryKey: ['leaderboard'] }),
      ]);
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
      <CompanionPickerModal
        key={`${companion}-${pickerOpen ? 'open' : 'closed'}`}
        open={pickerOpen}
        current={companion}
        level={level}
        onClose={() => setPickerOpen(false)}
      />

      <WardrobeModal
        key={`wardrobe-${companion}-${wardrobeOpen ? 'open' : 'closed'}`}
        open={wardrobeOpen}
        kind={companion}
        level={level}
        current={outfit}
        onClose={() => setWardrobeOpen(false)}
      />

      <div className="flex flex-col justify-between gap-3 sm:flex-row sm:items-center">
        <div>
          <h1 className="text-2xl font-extrabold text-slate-900">Hồ sơ học tập</h1>
          <p className="text-sm text-slate-500">
            Quản lý thông tin hiển thị, nhân vật đồng hành, bộ sưu tập huy hiệu và lịch sử XP
          </p>
        </div>
        <Link to="/change-password">
          <Button variant="outline" size="sm" leftIcon={<KeyRound className="h-4 w-4" />}>
            Đổi mật khẩu
          </Button>
        </Link>
      </div>

      <div className="grid gap-6 lg:grid-cols-12">
        {/* Cột trái: Nhân vật đồng hành & Thông tin cá nhân */}
        <div className="space-y-6 lg:col-span-5">
          {/* Thẻ nhân vật đồng hành */}
          <Card className="overflow-hidden">
            <div className="bg-gradient-to-br from-blue-600 via-indigo-600 to-indigo-800 p-5 text-white">
              <div className="flex items-center gap-4">
                <div className="flex h-20 w-20 shrink-0 items-center justify-center rounded-2xl bg-white/15 ring-1 ring-white/25">
                  <CompanionAvatar kind={companion} level={level} outfit={outfit} size={74} animated />
                </div>
                <div className="min-w-0 flex-1">
                  <span className="inline-flex items-center gap-1 rounded-full bg-white/15 px-2.5 py-0.5 text-[11px] font-bold text-amber-300">
                    <Sparkles className="h-3 w-3" />
                    Cấp {level} • {levelTitle}
                  </span>
                  <p className="mt-1.5 text-base font-extrabold">
                    {COMPANIONS[companion].species} {COMPANIONS[companion].name}
                  </p>
                  <p className="text-xs text-blue-100">
                    Giai đoạn: {COMPANION_STAGES[stageIdx - 1]}
                  </p>
                </div>
              </div>

              <div className="mt-4 flex flex-wrap items-center justify-between gap-2 border-t border-white/15 pt-3 text-xs">
                <div className="flex items-center gap-3 font-bold">
                  <span className="inline-flex items-center gap-1 text-amber-300">
                    <Zap className="h-3.5 w-3.5" />
                    {xp.toLocaleString('vi-VN')} XP
                  </span>
                  <span className="inline-flex items-center gap-1 text-orange-200">
                    <Flame className="h-3.5 w-3.5" />
                    {streakDays} ngày
                  </span>
                </div>
                <div className="flex flex-wrap gap-1.5">
                  <button
                    type="button"
                    onClick={() => setWardrobeOpen(true)}
                    className="inline-flex cursor-pointer items-center gap-1 rounded-xl bg-pink-400/90 px-3 py-1.5 text-xs font-bold text-white ring-1 ring-white/30 transition hover:bg-pink-400"
                  >
                    <Shirt className="h-3.5 w-3.5" />
                    Tủ đồ
                  </button>
                  <button
                    type="button"
                    onClick={() => setPickerOpen(true)}
                    className="inline-flex cursor-pointer items-center gap-1 rounded-xl bg-white/15 px-3 py-1.5 text-xs font-semibold text-white ring-1 ring-white/20 transition hover:bg-white/25"
                  >
                    <Wand2 className="h-3.5 w-3.5 text-amber-300" />
                    Đổi nhân vật
                  </button>
                </div>
              </div>
            </div>
          </Card>

          {/* Thông tin tài khoản */}
          <Card>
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
                  helperText="Em tự khai báo tên lớp học hiện tại của mình (dùng để xem bảng xếp hạng cùng lớp)."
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
        </div>

        {/* Cột phải: Bộ sưu tập huy hiệu & Lịch sử XP */}
        <div className="space-y-6 lg:col-span-7">
          <Card>
            <CardHeader>
              <div>
                <div className="flex items-center gap-2">
                  <h2 className="text-base font-bold text-slate-900">Bộ sưu tập huy hiệu</h2>
                  <Badge tone="gold">
                    {earnedCount}/{badges.length || 8} đã đạt
                  </Badge>
                </div>
                <p className="mt-0.5 text-xs text-slate-500">
                  Hoàn thành các cột mốc học tập thật để tự động mở khóa huy hiệu và nhận thưởng XP
                </p>
              </div>
              <Award className="h-5 w-5 text-amber-500" />
            </CardHeader>
            <CardContent>
              {loadingHome ? (
                <div className="grid gap-3 sm:grid-cols-2">
                  <Skeleton className="h-28 w-full" />
                  <Skeleton className="h-28 w-full" />
                  <Skeleton className="h-28 w-full" />
                  <Skeleton className="h-28 w-full" />
                </div>
              ) : (
                <BadgeGrid badges={badges} />
              )}
            </CardContent>
          </Card>

          <Card>
            <CardHeader>
              <div>
                <h2 className="text-base font-bold text-slate-900">Lịch sử XP gần đây</h2>
                <p className="text-xs text-slate-500">
                  Các mốc cộng điểm kinh nghiệm được ghi nhận trực tiếp từ máy chủ
                </p>
              </div>
              <History className="h-5 w-5 text-indigo-500" />
            </CardHeader>
            <CardContent>
              {loadingHome ? (
                <div className="space-y-2.5">
                  <Skeleton className="h-12 w-full" />
                  <Skeleton className="h-12 w-full" />
                  <Skeleton className="h-12 w-full" />
                </div>
              ) : (
                <XpHistoryList items={home?.recent_xp ?? []} />
              )}
            </CardContent>
          </Card>
        </div>
      </div>
    </div>
  );
}
