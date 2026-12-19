import {
  ArrowRight,
  BookOpen,
  CalendarClock,
  CheckCircle2,
  ClipboardCheck,
  Flame,
  Gift,
  Sparkles,
  Target,
  Trophy,
  Zap,
} from 'lucide-react';
import { Link } from 'react-router-dom';
import { EmptyState } from '@/components/common/EmptyState';
import { ErrorState } from '@/components/common/ErrorState';
import { Badge } from '@/components/ui/Badge';
import { Button } from '@/components/ui/Button';
import { Card, CardContent, CardHeader } from '@/components/ui/Card';
import { Skeleton } from '@/components/ui/Skeleton';
import { useToast } from '@/components/ui/useToast';
import { useAuth } from '@/features/auth/hooks/useAuth';
import {
  ASSIGNMENT_TYPE_LABELS,
  STUDY_TRACK_LABELS,
  SUBMISSION_STATUS_LABELS,
  TOPIC_TRACK_LABELS,
} from '@/lib/constants';
import { formatDateVN, getErrorMessage } from '@/lib/utils';
import {
  useClaimDailyMission,
  useDailyMissions,
  useLevels,
  useMyTopicMastery,
  useStudentAssignments,
} from '../hooks/useStudentDashboard';

export function StudentDashboardPage() {
  const { profile } = useAuth();
  const { toast } = useToast();

  const { data: levels } = useLevels();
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

  if (!profile) return null;

  const currentLevel = levels?.find((l) => l.level === profile.level);
  const nextLevel = levels?.find((l) => l.level === profile.level + 1);
  const xpProgressPct = nextLevel
    ? Math.min(
        100,
        Math.max(
          0,
          Math.round(
            ((profile.xp - (currentLevel?.min_xp ?? 0)) /
              Math.max(1, nextLevel.min_xp - (currentLevel?.min_xp ?? 0))) *
              100,
          ),
        ),
      )
    : 100;

  const handleClaimMission = async (missionId: string) => {
    try {
      const res = await claimMutation.mutateAsync(missionId);
      if (res.claimed) {
        toast({
          variant: 'success',
          title: `Nhận thưởng +${res.xp_earned} XP!`,
          description: 'Tiến độ và cấp độ của em đã được cập nhật.',
        });
      }
    } catch (err) {
      toast({
        variant: 'error',
        title: 'Không thể nhận thưởng',
        description: getErrorMessage(err),
      });
    }
  };

  return (
    <div className="space-y-6">
      {/* Hero Banner trẻ trung (Xanh dương - Xanh tím - Vàng) */}
      <section className="relative overflow-hidden rounded-3xl bg-gradient-to-br from-blue-600 via-indigo-600 to-indigo-800 p-6 text-white shadow-lg shadow-indigo-200/70 sm:p-7">
        <div className="pointer-events-none absolute -top-16 -right-16 h-52 w-52 rounded-full bg-amber-400/25 blur-2xl" />
        <div className="relative flex flex-col gap-6 lg:flex-row lg:items-center lg:justify-between">
          <div className="space-y-2">
            <div className="flex flex-wrap items-center gap-2">
              <span className="inline-flex items-center gap-1.5 rounded-full bg-white/15 px-3 py-1 text-xs font-semibold text-amber-300 ring-1 ring-white/20">
                <Sparkles className="h-3.5 w-3.5" />
                Cấp {profile.level} • {currentLevel?.title ?? 'Khởi động Bit'}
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
              Xin chào, {profile.display_name}!
            </h1>
            <p className="max-w-xl text-sm text-blue-100">
              Mỗi ngày ôn một chút, vững vàng chinh phục điểm cao kỳ thi Tốt nghiệp THPT môn Tin học.
            </p>
          </div>

          {/* XP & Streak Card */}
          <div className="w-full rounded-2xl bg-white/12 p-4 ring-1 ring-white/20 backdrop-blur-sm lg:w-80">
            <div className="flex items-center justify-between text-xs font-semibold">
              <span className="inline-flex items-center gap-1.5 text-amber-300">
                <Zap className="h-4 w-4" />
                {profile.xp} XP
              </span>
              <span className="inline-flex items-center gap-1 text-blue-100">
                <Flame className="h-4 w-4 text-amber-400" />
                Chuỗi {profile.streak_days} ngày
              </span>
            </div>
            <div className="mt-2.5 h-2.5 overflow-hidden rounded-full bg-white/20">
              <div
                className="h-full rounded-full bg-gradient-to-r from-amber-300 to-yellow-400 transition-all duration-500"
                style={{ width: `${xpProgressPct}%` }}
              />
            </div>
            <p className="mt-2 text-[11px] text-blue-100">
              {nextLevel
                ? `Còn ${Math.max(0, nextLevel.min_xp - profile.xp)} XP nữa để lên Cấp ${nextLevel.level} (${nextLevel.title})`
                : 'Em đã đạt cấp độ tối đa của hệ thống!'}
            </p>
          </div>
        </div>
      </section>

      {/* Lối tắt 3 chức năng học tập cốt lõi (đơn giản, trực quan) */}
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
            <div className={`flex h-12 w-12 shrink-0 items-center justify-center rounded-xl transition ${item.accent}`}>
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

      {/* 2 cột dữ liệu thật từ Supabase */}
      <div className="grid gap-6 lg:grid-cols-12">
        {/* Cột trái: Nhiệm vụ lớp & Tiến độ chủ đề */}
        <div className="space-y-6 lg:col-span-7">
          {/* Nhiệm vụ từ giáo viên */}
          <Card>
            <CardHeader>
              <div>
                <h2 className="text-base font-bold text-slate-900">Nhiệm vụ giáo viên giao</h2>
                <p className="text-xs text-slate-500">
                  Bài học và đề luyện tập mới nhất của lớp em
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
                  {assignments.map((task) => (
                    <div
                      key={task.id}
                      className="flex flex-col justify-between gap-3 rounded-xl border border-slate-200/80 p-4 sm:flex-row sm:items-center"
                    >
                      <div className="min-w-0">
                        <div className="flex flex-wrap items-center gap-2">
                          <Badge tone="blue">
                            {task.target_class_name ? `Lớp ${task.target_class_name}` : 'Toàn khối 12'}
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
                    </div>
                  ))}
                </div>
              )}
            </CardContent>
          </Card>

          {/* Lộ trình chủ đề GDPT 2018 */}
          <Card>
            <CardHeader>
              <div>
                <h2 className="text-base font-bold text-slate-900">
                  Tiến độ chủ đề Tin học 12
                </h2>
                <p className="text-xs text-slate-500">
                  Phần chung &amp; {STUDY_TRACK_LABELS[profile.track]}
                </p>
              </div>
              <BookOpen className="h-5 w-5 text-blue-600" />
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

        {/* Cột phải: Nhiệm vụ hằng ngày */}
        <div className="space-y-6 lg:col-span-5">
          <Card>
            <CardHeader>
              <div>
                <h2 className="text-base font-bold text-slate-900">Nhiệm vụ hằng ngày</h2>
                <p className="text-xs text-slate-500">Hoàn thành để nhận thêm XP mỗi ngày</p>
              </div>
              <Trophy className="h-5 w-5 text-amber-500" />
            </CardHeader>
            <CardContent>
              {loadingMissions ? (
                <div className="space-y-3">
                  <Skeleton className="h-20 w-full" />
                  <Skeleton className="h-20 w-full" />
                  <Skeleton className="h-20 w-full" />
                </div>
              ) : missionsError ? (
                <ErrorState
                  message={getErrorMessage(missionsError)}
                  onRetry={() => void refetchMissions()}
                />
              ) : !missions || missions.length === 0 ? (
                <EmptyState
                  icon={<Gift className="h-6 w-6" />}
                  title="Chưa có nhiệm vụ hôm nay"
                  description="Hệ thống chưa kích hoạt mẫu nhiệm vụ hằng ngày."
                />
              ) : (
                <div className="space-y-3">
                  {missions.map((mission) => {
                    const pct = Math.min(
                      100,
                      Math.round((mission.current_count / Math.max(1, mission.target_count)) * 100),
                    );
                    return (
                      <div
                        key={mission.id}
                        className="rounded-xl border border-slate-200/80 p-3.5"
                      >
                        <div className="flex items-start justify-between gap-2">
                          <div>
                            <p className="text-sm font-semibold text-slate-900">{mission.title}</p>
                            <p className="mt-0.5 text-xs text-slate-500">
                              Tiến độ: {mission.current_count}/{mission.target_count}
                            </p>
                          </div>
                          <Badge tone="gold">+{mission.xp_reward} XP</Badge>
                        </div>

                        <div className="mt-2.5 h-2 overflow-hidden rounded-full bg-slate-100">
                          <div
                            className="h-full rounded-full bg-gradient-to-r from-amber-400 to-yellow-500 transition-all"
                            style={{ width: `${pct}%` }}
                          />
                        </div>

                        <div className="mt-3 flex justify-end">
                          {mission.is_claimed ? (
                            <span className="inline-flex items-center gap-1 text-xs font-semibold text-emerald-600">
                              <CheckCircle2 className="h-4 w-4" />
                              Đã nhận thưởng
                            </span>
                          ) : mission.is_completed ? (
                            <Button
                              size="sm"
                              variant="gold"
                              isLoading={claimMutation.isPending}
                              onClick={() => void handleClaimMission(mission.id)}
                            >
                              Nhận +{mission.xp_reward} XP
                            </Button>
                          ) : (
                            <span className="text-xs font-medium text-slate-400">
                              Đang thực hiện ({pct}%)
                            </span>
                          )}
                        </div>
                      </div>
                    );
                  })}
                </div>
              )}
            </CardContent>
          </Card>
        </div>
      </div>
    </div>
  );
}
