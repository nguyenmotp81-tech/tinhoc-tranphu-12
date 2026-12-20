import {
  ArrowRight,
  Award,
  BookMarked,
  BookOpen,
  CalendarClock,
  CheckCircle2,
  ClipboardCheck,
  Flame,
  History,
  PlayCircle,
  Sparkles,
  Target,
  Shirt,
  Wand2,
  Zap,
} from 'lucide-react';
import { useState } from 'react';
import { Link } from 'react-router-dom';
import { EmptyState } from '@/components/common/EmptyState';
import { ErrorState } from '@/components/common/ErrorState';
import { Badge } from '@/components/ui/Badge';
import { Button } from '@/components/ui/Button';
import { Card, CardContent, CardHeader } from '@/components/ui/Card';
import { Skeleton } from '@/components/ui/Skeleton';
import { useToast } from '@/components/ui/useToast';
import { useAuth } from '@/features/auth/hooks/useAuth';
import { BadgeGrid } from '@/features/gamification/components/BadgeGrid';
import {
  CelebrationOverlay,
  type CelebrationPayload,
} from '@/features/gamification/components/CelebrationOverlay';
import { COMPANION_STAGES, COMPANIONS } from '@/features/gamification/companions';
import { CompanionAvatar } from '@/features/gamification/components/CompanionAvatar';
import { CompanionPickerModal } from '@/features/gamification/components/CompanionPickerModal';
import { WardrobeModal } from '@/features/gamification/components/WardrobeModal';
import { sanitizeOutfit } from '@/features/gamification/wardrobe';
import { DailyMissionsCard } from '@/features/gamification/components/DailyMissionsCard';
import { LeaderboardCard } from '@/features/gamification/components/LeaderboardCard';
import { XpHistoryList } from '@/features/gamification/components/XpHistoryList';
import { useStudentHome } from '@/features/gamification/hooks/useGamification';
import { useMilestones } from '@/features/gamification/hooks/useMilestones';
import {
  ASSIGNMENT_TYPE_LABELS,
  STUDY_TRACK_LABELS,
  SUBMISSION_STATUS_LABELS,
  TOPIC_TRACK_LABELS,
} from '@/lib/constants';
import { formatDateVN, getErrorMessage } from '@/lib/utils';
import type { DailyMissionItem } from '@/types/domain';
import {
  useClaimDailyMission,
  useDailyMissions,
  useMyTopicMastery,
  useStudentAssignments,
} from '../hooks/useStudentDashboard';

function greetingByHour(): string {
  const hour = new Date().getHours();
  if (hour < 12) return 'Chào buổi sáng';
  if (hour < 18) return 'Chào buổi chiều';
  return 'Chào buổi tối';
}

export function StudentDashboardPage() {
  const { profile } = useAuth();
  const { toast } = useToast();

  const [pickerOpen, setPickerOpen] = useState(false);
  const [wardrobeOpen, setWardrobeOpen] = useState(false);
  const [claimingId, setClaimingId] = useState<string | null>(null);
  const [celebration, setCelebration] = useState<CelebrationPayload | null>(null);

  const {
    data: home,
    isLoading: loadingHome,
    error: homeError,
    refetch: refetchHome,
  } = useStudentHome();
  const {
    data: missions,
    isLoading: loadingMissions,
    error: missionsError,
    refetch: refetchMissions,
  } = useDailyMissions();
  const {
    data: assignments,
    isLoading: loadingAssignments,
    error: assignmentsError,
    refetch: refetchAssignments,
  } = useStudentAssignments();
  const {
    data: masteryList,
    isLoading: loadingMastery,
    error: masteryError,
    refetch: refetchMastery,
  } = useMyTopicMastery();

  const claimMutation = useClaimDailyMission();
  const milestone = useMilestones(profile?.id, home);

  if (!profile) return null;

  const xp = home?.xp ?? profile.xp;
  const level = home?.level ?? profile.level;
  const levelTitle = home?.level_title ?? 'Tân binh Tin học';
  const levelMinXp = home?.level_min_xp ?? 0;
  const nextLevel = home?.next_level ?? null;
  const nextLevelTitle = home?.next_level_title ?? null;
  const nextLevelMinXp = home?.next_level_min_xp ?? null;
  const companion = home?.companion ?? 'bit';
  const outfit = sanitizeOutfit(profile.companion_outfit, level);
  const streakDays = home?.streak_days ?? profile.streak_days;
  const longestStreak = home?.longest_streak ?? profile.longest_streak;
  const studiedToday = home?.studied_today ?? false;
  const todayXp = home?.today_xp ?? 0;
  const weekXp = home?.week_xp ?? 0;
  const continueLessons = home?.continue_lessons ?? [];
  const badges = home?.badges ?? [];
  const earnedBadgesCount = badges.filter((b) => Boolean(b.earned_at)).length;
  const recentXp = home?.recent_xp ?? [];
  const stageIdx = Math.min(6, Math.max(1, Math.round(level)));

  const xpProgressPct =
    nextLevelMinXp !== null
      ? Math.min(
          100,
          Math.max(
            0,
            Math.round(((xp - levelMinXp) / Math.max(1, nextLevelMinXp - levelMinXp)) * 100),
          ),
        )
      : 100;

  const weakestTopic = (masteryList ?? [])
    .filter((t) => t.mastery !== null)
    .sort((a, b) => (a.mastery ?? 101) - (b.mastery ?? 101))[0];

  const handleClaimMission = async (mission: DailyMissionItem) => {
    setClaimingId(mission.id);
    const prevLevel = level;
    const prevXp = xp;
    try {
      const res = await claimMutation.mutateAsync(mission.id);
      if (res.claimed) {
        const projectedXp = prevXp + res.xp_earned;
        const leveledUp = nextLevel !== null && nextLevelMinXp !== null && projectedXp >= nextLevelMinXp;
        setCelebration({
          title: `Hoàn thành: ${mission.title}`,
          subtitle: 'Nỗ lực hôm nay của em đã được ghi nhận và quy đổi thành XP thật!',
          xpEarned: res.xp_earned,
          highlight: leveledUp
            ? `Nhân vật ${COMPANIONS[companion].name} vừa thăng lên Cấp ${prevLevel + 1}${nextLevelTitle ? ` — ${nextLevelTitle}` : ''}!`
            : `${COMPANIONS[companion].name} rất vui khi được đồng hành học Tin học cùng em hôm nay!`,
        });
      }
    } catch (err) {
      toast({
        variant: 'error',
        title: 'Không thể nhận thưởng',
        description: getErrorMessage(err),
      });
    } finally {
      setClaimingId(null);
    }
  };

  const activeCelebration: CelebrationPayload | null =
    celebration ??
    (milestone.current
      ? milestone.current.kind === 'level'
        ? {
            title: `Thăng lên Cấp ${milestone.current.level}: ${milestone.current.title}!`,
            subtitle: `Bạn đồng hành ${COMPANIONS[companion].name} đã tiến hoá lên giai đoạn ${COMPANION_STAGES[Math.min(6, Math.max(1, milestone.current.level)) - 1]}!`,
            highlight: 'Nỗ lực ôn luyện mỗi ngày của em đã mang lại kết quả xứng đáng!',
          }
        : {
            title: `Mở khóa huy hiệu: ${milestone.current.name}`,
            subtitle: milestone.current.description,
            xpEarned: milestone.current.xp,
            highlight: 'Huy hiệu mới đã được lưu vào bộ sưu tập trong Hồ sơ học tập của em.',
          }
      : null);

  const handleCloseCelebration = () => {
    if (celebration) {
      setCelebration(null);
    } else if (milestone.current) {
      milestone.dismiss();
    }
  };

  return (
    <div className="space-y-6">
      <CelebrationOverlay data={activeCelebration} onClose={handleCloseCelebration} />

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

      {homeError && (
        <ErrorState
          message={getErrorMessage(homeError)}
          onRetry={() => void refetchHome()}
        />
      )}

      {/* Hero: Lời chào + Nhân vật đồng hành + Thanh cấp độ */}
      <section className="relative overflow-hidden rounded-3xl bg-gradient-to-br from-blue-600 via-indigo-600 to-indigo-900 p-6 text-white shadow-lg shadow-indigo-200/70 sm:p-7">
        <div className="pointer-events-none absolute -top-20 -right-16 h-64 w-64 rounded-full bg-amber-400/20 blur-3xl" />
        <div className="pointer-events-none absolute -bottom-24 -left-12 h-56 w-56 rounded-full bg-sky-400/20 blur-3xl" />

        <div className="relative flex flex-col gap-6 lg:flex-row lg:items-center lg:justify-between">
          {/* Cột trái: Lời chào & huy hiệu thông tin */}
          <div className="flex flex-col gap-5 sm:flex-row sm:items-center">
            {/* Khung Nhân vật đồng hành */}
            <div className="flex flex-col items-center">
              <div className="relative flex h-28 w-28 items-center justify-center rounded-3xl bg-white/14 ring-2 ring-white/25 backdrop-blur-xs">
                {loadingHome ? (
                  <Skeleton className="h-20 w-20 rounded-2xl bg-white/20" />
                ) : (
                  <CompanionAvatar kind={companion} level={level} outfit={outfit} size={96} animated />
                )}
                <span className="absolute -bottom-2.5 rounded-full bg-amber-400 px-2.5 py-0.5 text-[11px] font-extrabold text-slate-950 shadow-sm">
                  Cấp {level}
                </span>
              </div>
              <div className="mt-4 flex flex-wrap justify-center gap-1.5">
                <button
                  type="button"
                  onClick={() => setWardrobeOpen(true)}
                  className="inline-flex cursor-pointer items-center gap-1 rounded-full bg-pink-400/90 px-3 py-1 text-[11px] font-bold text-white ring-1 ring-white/30 transition hover:bg-pink-400"
                >
                  <Shirt className="h-3 w-3" />
                  <span>Tủ đồ</span>
                </button>
                <button
                  type="button"
                  onClick={() => setPickerOpen(true)}
                  className="inline-flex cursor-pointer items-center gap-1 rounded-full bg-white/15 px-3 py-1 text-[11px] font-semibold text-blue-100 ring-1 ring-white/20 transition hover:bg-white/25 hover:text-white"
                >
                  <Wand2 className="h-3 w-3 text-amber-300" />
                  <span>Đổi nhân vật</span>
                </button>
              </div>
            </div>

            <div className="space-y-2">
              <div className="flex flex-wrap items-center gap-2">
                <span className="inline-flex items-center gap-1.5 rounded-full bg-white/15 px-3 py-1 text-xs font-bold text-amber-300 ring-1 ring-white/20">
                  <Sparkles className="h-3.5 w-3.5" />
                  {levelTitle}
                </span>
                {profile.class_name ? (
                  <span className="rounded-full bg-white/15 px-3 py-1 text-xs font-semibold text-blue-100">
                    Lớp {profile.class_name}
                  </span>
                ) : (
                  <Link
                    to="/profile"
                    className="rounded-full bg-amber-400/25 px-3 py-1 text-xs font-semibold text-amber-200 underline decoration-amber-300/70 underline-offset-2 hover:bg-amber-400/35"
                  >
                    Chưa khai báo lớp • Cập nhật
                  </Link>
                )}
                <span className="rounded-full bg-amber-400/20 px-3 py-1 text-xs font-semibold text-amber-200">
                  {STUDY_TRACK_LABELS[profile.track]}
                </span>
              </div>

              <h1 className="text-2xl font-extrabold tracking-tight sm:text-3xl">
                {greetingByHour()}, {home?.display_name ?? profile.display_name}!
              </h1>
              <p className="max-w-xl text-sm text-blue-100">
                Bạn đồng hành <strong>{COMPANIONS[companion].name}</strong> ({COMPANION_STAGES[stageIdx - 1]}) đang cùng em ôn luyện kỳ thi Tốt nghiệp THPT môn Tin học.{' '}
                {studiedToday
                  ? 'Hôm nay em đã giữ vững nhịp học rồi — rất đáng khen!'
                  : 'Hoàn thành 1 bài học hoặc vài câu hỏi để thắp sáng chuỗi ngày hôm nay nhé!'}
              </p>
            </div>
          </div>

          {/* Cột phải: Tiến trình lên cấp */}
          <div className="w-full rounded-2xl bg-white/12 p-4 ring-1 ring-white/20 backdrop-blur-xs lg:w-80">
            <div className="flex items-center justify-between text-xs font-bold">
              <span className="inline-flex items-center gap-1.5 text-amber-300">
                <Zap className="h-4 w-4" />
                {xp.toLocaleString('vi-VN')} XP
              </span>
              <span className="text-blue-100">
                Cấp {level}/6
              </span>
            </div>

            <div className="mt-2.5 h-3 overflow-hidden rounded-full bg-white/20">
              <div
                className="h-full rounded-full bg-gradient-to-r from-amber-300 via-yellow-400 to-orange-400 transition-all duration-500"
                style={{ width: `${xpProgressPct}%` }}
              />
            </div>

            <p className="mt-2 text-xs text-blue-100">
              {nextLevel !== null && nextLevelMinXp !== null
                ? `Còn ${Math.max(0, nextLevelMinXp - xp).toLocaleString('vi-VN')} XP để thăng Cấp ${nextLevel} (${nextLevelTitle})`
                : 'Em đã đạt danh hiệu cao nhất — Nhà chinh phục!'}
            </p>

            <div className="mt-3 grid grid-cols-2 gap-2 border-t border-white/15 pt-3 text-center">
              <div className="rounded-xl bg-white/10 px-2 py-1.5">
                <p className="text-[10px] font-semibold text-blue-100 uppercase">Hôm nay</p>
                <p className="text-sm font-extrabold text-amber-300">+{todayXp} XP</p>
              </div>
              <div className="rounded-xl bg-white/10 px-2 py-1.5">
                <p className="text-[10px] font-semibold text-blue-100 uppercase">Tuần này</p>
                <p className="text-sm font-extrabold text-white">+{weekXp} XP</p>
              </div>
            </div>
          </div>
        </div>
      </section>

      {/* 4 Chỉ số nổi bật: Tổng XP, Cấp độ, Chuỗi ngày học, Thành tích huy hiệu */}
      <section className="grid gap-3.5 sm:grid-cols-2 lg:grid-cols-4">
        <Card>
          <CardContent className="flex items-center justify-between gap-3">
            <div>
              <p className="text-xs font-semibold text-slate-500">Tổng điểm XP</p>
              <p className="mt-1 text-2xl font-extrabold text-slate-900">
                {xp.toLocaleString('vi-VN')}
              </p>
              <p className="mt-0.5 text-xs font-medium text-indigo-600">
                Hôm nay +{todayXp} XP
              </p>
            </div>
            <div className="flex h-11 w-11 items-center justify-center rounded-2xl bg-indigo-50 text-indigo-600">
              <Zap className="h-5 w-5" />
            </div>
          </CardContent>
        </Card>

        <Card>
          <CardContent className="flex items-center justify-between gap-3">
            <div className="min-w-0">
              <p className="text-xs font-semibold text-slate-500">Cấp độ hiện tại</p>
              <p className="mt-1 truncate text-lg font-extrabold text-slate-900">
                Cấp {level} • {levelTitle}
              </p>
              <p className="mt-0.5 text-xs text-slate-500">
                {COMPANIONS[companion].name}: {COMPANION_STAGES[stageIdx - 1]}
              </p>
            </div>
            <div className="flex h-11 w-11 shrink-0 items-center justify-center rounded-2xl bg-blue-50 text-blue-600">
              <Sparkles className="h-5 w-5" />
            </div>
          </CardContent>
        </Card>

        <Card>
          <CardContent className="flex items-center justify-between gap-3">
            <div>
              <p className="text-xs font-semibold text-slate-500">Chuỗi ngày học</p>
              <p className="mt-1 text-2xl font-extrabold text-amber-600">
                {streakDays} ngày
              </p>
              <p className="mt-0.5 text-xs text-slate-500">
                Kỷ lục: {longestStreak} ngày
              </p>
            </div>
            <div className="flex h-11 w-11 items-center justify-center rounded-2xl bg-amber-50 text-amber-500">
              <Flame className="h-5 w-5" />
            </div>
          </CardContent>
        </Card>

        <Card>
          <CardContent className="flex items-center justify-between gap-3">
            <div>
              <p className="text-xs font-semibold text-slate-500">Huy hiệu thành tích</p>
              <p className="mt-1 text-2xl font-extrabold text-emerald-600">
                {earnedBadgesCount}/{badges.length || 8}
              </p>
              <p className="mt-0.5 text-xs text-slate-500">
                <Link to="/profile" className="font-semibold text-indigo-600 hover:underline">
                  Xem chi tiết bộ sưu tập
                </Link>
              </p>
            </div>
            <div className="flex h-11 w-11 items-center justify-center rounded-2xl bg-emerald-50 text-emerald-600">
              <Award className="h-5 w-5" />
            </div>
          </CardContent>
        </Card>
      </section>

      {/* Lối tắt 3 khu vực học tập chính */}
      <section className="grid gap-4 sm:grid-cols-3">
        {[
          {
            to: '/library',
            title: 'Thư viện lý thuyết',
            subtitle: 'Hệ thống bài học Tin học 12 theo chủ đề',
            icon: BookOpen,
            accent: 'bg-blue-50 text-blue-600 group-hover:bg-blue-600 group-hover:text-white',
          },
          {
            to: '/practice',
            title: 'Luyện tập chủ đề',
            subtitle: 'Trắc nghiệm & Đúng/Sai theo mức độ',
            icon: Target,
            accent: 'bg-indigo-50 text-indigo-600 group-hover:bg-indigo-600 group-hover:text-white',
          },
          {
            to: '/exams',
            title: 'Phòng thi thử 50 phút',
            subtitle: 'Đề chuẩn Bộ GD&ĐT chọn nhánh CS/ICT',
            icon: ClipboardCheck,
            accent: 'bg-amber-50 text-amber-600 group-hover:bg-amber-500 group-hover:text-white',
          },
        ].map((item) => (
          <Link
            key={item.to}
            to={item.to}
            className="group flex items-center gap-4 rounded-2xl border border-slate-200/80 bg-white p-4 shadow-sm transition hover:-translate-y-0.5 hover:border-indigo-300 hover:shadow-md"
          >
            <div
              className={`flex h-12 w-12 shrink-0 items-center justify-center rounded-xl transition ${item.accent}`}
            >
              <item.icon className="h-6 w-6" />
            </div>
            <div className="min-w-0 flex-1">
              <p className="font-bold text-slate-900">{item.title}</p>
              <p className="mt-0.5 truncate text-xs text-slate-500">{item.subtitle}</p>
            </div>
            <ArrowRight className="h-4 w-4 shrink-0 text-slate-400 transition group-hover:translate-x-0.5 group-hover:text-indigo-600" />
          </Link>
        ))}
      </section>

      {/* Bố cục chính 2 cột */}
      <div className="grid gap-6 lg:grid-cols-12">
        {/* Cột trái (7/12): Bài học đang học dở, Nhiệm vụ giáo viên, Thành tích huy hiệu, Tiến độ chủ đề */}
        <div className="space-y-6 lg:col-span-7">
          {/* Bài học đang học dở */}
          <Card>
            <CardHeader>
              <div>
                <h2 className="text-base font-bold text-slate-900">Bài học đang học dở</h2>
                <p className="text-xs text-slate-500">
                  Quay lại học tiếp các bài em vừa mở gần đây để hoàn thành và nhận XP
                </p>
              </div>
              <BookMarked className="h-5 w-5 text-blue-600" />
            </CardHeader>
            <CardContent>
              {loadingHome ? (
                <div className="space-y-3">
                  <Skeleton className="h-16 w-full" />
                  <Skeleton className="h-16 w-full" />
                </div>
              ) : continueLessons.length === 0 ? (
                <EmptyState
                  icon={<BookOpen className="h-6 w-6" />}
                  title="Chưa có bài học nào đang dở"
                  description="Mở một bài lý thuyết trong thư viện để bắt đầu hành trình ôn tập hôm nay."
                  action={
                    <Link to="/library">
                      <Button size="sm" variant="primary" rightIcon={<ArrowRight className="h-4 w-4" />}>
                        Mở thư viện lý thuyết
                      </Button>
                    </Link>
                  }
                />
              ) : (
                <div className="space-y-2.5">
                  {continueLessons.map((lesson) => (
                    <Link
                      key={`${lesson.topic_slug}/${lesson.lesson_slug}`}
                      to={`/library/${lesson.topic_slug}/${lesson.lesson_slug}`}
                      className="group flex items-center justify-between gap-3 rounded-2xl border border-slate-200/80 bg-slate-50/60 p-3.5 transition hover:border-blue-300 hover:bg-blue-50/40"
                    >
                      <div className="min-w-0">
                        <div className="flex flex-wrap items-center gap-2">
                          <Badge tone="blue">Chủ đề {lesson.topic_code}</Badge>
                          <span className="truncate text-[11px] font-medium text-slate-500">
                            {lesson.topic_title}
                          </span>
                        </div>
                        <p className="mt-1 truncate text-sm font-bold text-slate-900 group-hover:text-blue-700">
                          {lesson.title}
                        </p>
                      </div>
                      <span className="inline-flex shrink-0 items-center gap-1 rounded-xl bg-blue-600 px-3 py-1.5 text-xs font-semibold text-white shadow-xs transition group-hover:bg-blue-700">
                        <PlayCircle className="h-3.5 w-3.5" />
                        Học tiếp
                      </span>
                    </Link>
                  ))}
                </div>
              )}
            </CardContent>
          </Card>

          {/* Bộ sưu tập thành tích & Huy hiệu */}
          <Card>
            <CardHeader>
              <div>
                <div className="flex items-center gap-2">
                  <h2 className="text-base font-bold text-slate-900">Thành tích &amp; Huy hiệu</h2>
                  <Badge tone="gold">
                    {earnedBadgesCount}/{badges.length || 8} đã mở khóa
                  </Badge>
                </div>
                <p className="mt-0.5 text-xs text-slate-500">
                  Mở khóa tự động từ dữ liệu học tập thật và nhận thưởng XP kèm theo
                </p>
              </div>
              <Link
                to="/profile"
                className="inline-flex items-center gap-1 text-xs font-semibold text-indigo-600 hover:text-indigo-700"
              >
                <span>Xem tất cả</span>
                <ArrowRight className="h-3.5 w-3.5" />
              </Link>
            </CardHeader>
            <CardContent>
              {loadingHome ? (
                <div className="grid grid-cols-2 gap-3 sm:grid-cols-4">
                  <Skeleton className="h-28 w-full" />
                  <Skeleton className="h-28 w-full" />
                  <Skeleton className="h-28 w-full" />
                  <Skeleton className="h-28 w-full" />
                </div>
              ) : (
                <BadgeGrid badges={badges} compact />
              )}
            </CardContent>
          </Card>

          {/* Nhiệm vụ từ giáo viên */}
          <Card>
            <CardHeader>
              <div>
                <h2 className="text-base font-bold text-slate-900">Nhiệm vụ giáo viên giao</h2>
                <p className="text-xs text-slate-500">
                  Hoàn thành đúng hạn nhận +20 XP (nộp muộn +10 XP)
                </p>
              </div>
              <CalendarClock className="h-5 w-5 text-indigo-500" />
            </CardHeader>
            <CardContent>
              {loadingAssignments ? (
                <div className="space-y-3">
                  <Skeleton className="h-16 w-full" />
                  <Skeleton className="h-16 w-full" />
                </div>
              ) : assignmentsError ? (
                <ErrorState
                  message={getErrorMessage(assignmentsError)}
                  onRetry={() => void refetchAssignments()}
                />
              ) : !assignments || assignments.length === 0 ? (
                <EmptyState
                  icon={<CheckCircle2 className="h-6 w-6" />}
                  title="Chưa có nhiệm vụ mới"
                  description="Hiện tại giáo viên chưa giao nhiệm vụ nào cho lớp. Em có thể chủ động ôn tập lý thuyết và luyện câu hỏi."
                />
              ) : (
                <div className="space-y-3">
                  {assignments.map((task) => {
                    const targetHref =
                      task.assignment_type === 'exam'
                        ? '/exams'
                        : task.assignment_type === 'lesson'
                          ? '/library'
                          : '/practice';
                    return (
                      <Link
                        key={task.id}
                        to={targetHref}
                        className="flex flex-col justify-between gap-3 rounded-xl border border-slate-200/80 p-4 transition hover:border-indigo-300 hover:bg-indigo-50/30 sm:flex-row sm:items-center"
                      >
                        <div className="min-w-0">
                          <div className="flex flex-wrap items-center gap-2">
                            <Badge tone="blue">
                              {task.target_class_name
                                ? `Lớp ${task.target_class_name}`
                                : 'Toàn khối 12'}
                            </Badge>
                            <Badge tone="slate">{ASSIGNMENT_TYPE_LABELS[task.assignment_type]}</Badge>
                          </div>
                          <p className="mt-1.5 font-semibold text-slate-900">{task.title}</p>
                          {task.due_at && (
                            <p className="mt-0.5 text-xs text-slate-500">
                              Hạn nộp: {formatDateVN(task.due_at)}
                            </p>
                          )}
                        </div>
                        <Badge
                          tone={
                            task.status === 'completed'
                              ? 'green'
                              : task.status === 'late'
                                ? 'gold'
                                : 'indigo'
                          }
                        >
                          {SUBMISSION_STATUS_LABELS[task.status]}
                        </Badge>
                      </Link>
                    );
                  })}
                </div>
              )}
            </CardContent>
          </Card>

          {/* Lộ trình chủ đề GDPT 2018 */}
          <Card>
            <CardHeader>
              <div>
                <h2 className="text-base font-bold text-slate-900">Tiến độ chủ đề Tin học 12</h2>
                <p className="text-xs text-slate-500">
                  Phần chung &amp; {STUDY_TRACK_LABELS[profile.track]}
                </p>
              </div>
              {weakestTopic ? (
                <Link to="/practice">
                  <Button size="sm" variant="outline">
                    Ôn chủ đề {weakestTopic.code} ({weakestTopic.mastery}%)
                  </Button>
                </Link>
              ) : (
                <BookOpen className="h-5 w-5 text-blue-600" />
              )}
            </CardHeader>
            <CardContent>
              {loadingMastery ? (
                <div className="space-y-3">
                  <Skeleton className="h-14 w-full" />
                  <Skeleton className="h-14 w-full" />
                  <Skeleton className="h-14 w-full" />
                </div>
              ) : masteryError ? (
                <ErrorState
                  message={getErrorMessage(masteryError)}
                  onRetry={() => void refetchMastery()}
                />
              ) : !masteryList || masteryList.length === 0 ? (
                <EmptyState
                  icon={<BookOpen className="h-6 w-6" />}
                  title="Chưa có chủ đề được xuất bản"
                  description="Thư viện chủ đề GDPT 2018 sẽ xuất hiện ngay sau khi giáo viên xuất bản bài học."
                />
              ) : (
                <div className="space-y-3">
                  {masteryList.map((topic) => {
                    const lessonPct =
                      topic.lessons_total > 0
                        ? Math.round((topic.lessons_completed / topic.lessons_total) * 100)
                        : 0;
                    return (
                      <div
                        key={topic.topic_id}
                        className="rounded-xl border border-slate-100 bg-slate-50/70 p-3.5"
                      >
                        <div className="flex items-start justify-between gap-3">
                          <div className="min-w-0">
                            <div className="flex items-center gap-2">
                              <Badge tone={topic.track === 'common' ? 'blue' : 'gold'}>
                                Chủ đề {topic.code}
                              </Badge>
                              <span className="text-[11px] font-medium text-slate-500">
                                {TOPIC_TRACK_LABELS[topic.track]}
                              </span>
                            </div>
                            <p className="mt-1 text-sm font-semibold text-slate-900">
                              {topic.title}
                            </p>
                          </div>
                          <span className="shrink-0 text-xs font-bold text-indigo-700">
                            {topic.mastery !== null ? `${topic.mastery}%` : 'Chưa luyện'}
                          </span>
                        </div>
                        <div className="mt-2.5 flex items-center gap-3">
                          <div className="h-2 flex-1 overflow-hidden rounded-full bg-slate-200">
                            <div
                              className="h-full rounded-full bg-gradient-to-r from-blue-600 to-indigo-600"
                              style={{ width: `${lessonPct}%` }}
                            />
                          </div>
                          <span className="text-[11px] text-slate-500">
                            {topic.lessons_completed}/{topic.lessons_total} bài
                          </span>
                        </div>
                      </div>
                    );
                  })}
                </div>
              )}
            </CardContent>
          </Card>
        </div>

        {/* Cột phải (5/12): Nhiệm vụ hôm nay, Bảng xếp hạng nhanh, Hoạt động XP gần đây */}
        <div className="space-y-6 lg:col-span-5">
          <DailyMissionsCard
            missions={missions}
            isLoading={loadingMissions}
            error={missionsError}
            onRetry={() => void refetchMissions()}
            onClaim={(mission) => void handleClaimMission(mission)}
            claimingId={claimingId}
          />

          <LeaderboardCard compact limit={5} />

          <Card>
            <CardHeader>
              <div>
                <h2 className="text-base font-bold text-slate-900">Hoạt động XP gần đây</h2>
                <p className="text-xs text-slate-500">
                  Mọi điểm kinh nghiệm đều ghi nhận từ hoạt động học tập thật
                </p>
              </div>
              <History className="h-5 w-5 text-indigo-500" />
            </CardHeader>
            <CardContent>
              {loadingHome ? (
                <div className="space-y-2.5">
                  <Skeleton className="h-11 w-full" />
                  <Skeleton className="h-11 w-full" />
                </div>
              ) : (
                <XpHistoryList items={recentXp} />
              )}
            </CardContent>
          </Card>
        </div>
      </div>
    </div>
  );
}
