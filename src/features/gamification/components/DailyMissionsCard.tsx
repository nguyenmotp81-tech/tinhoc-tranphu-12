import {
  ArrowRight,
  BookOpen,
  CheckCircle2,
  ClipboardCheck,
  Gift,
  Layers,
  RotateCcw,
  Sparkles,
  Target,
  Trophy,
} from 'lucide-react';
import { Link } from 'react-router-dom';
import { EmptyState } from '@/components/common/EmptyState';
import { ErrorState } from '@/components/common/ErrorState';
import { Badge } from '@/components/ui/Badge';
import { Button } from '@/components/ui/Button';
import { Card, CardContent, CardHeader } from '@/components/ui/Card';
import { Skeleton } from '@/components/ui/Skeleton';
import { cn, getErrorMessage } from '@/lib/utils';
import type { DailyMissionItem } from '@/types/domain';

interface MissionMeta {
  to: string;
  cta: string;
  icon: typeof BookOpen;
  tone: string;
}

const MISSION_META: Record<string, MissionMeta> = {
  READ_1_LESSON: {
    to: '/library',
    cta: 'Học ngay',
    icon: BookOpen,
    tone: 'bg-blue-50 text-blue-600',
  },
  ANSWER_10: {
    to: '/practice',
    cta: 'Luyện ngay',
    icon: Target,
    tone: 'bg-indigo-50 text-indigo-600',
  },
  REVIEW_WRONG: {
    to: '/practice',
    cta: 'Ôn câu sai',
    icon: RotateCcw,
    tone: 'bg-rose-50 text-rose-600',
  },
  PRACTICE_SET: {
    to: '/practice',
    cta: 'Làm chủ đề',
    icon: Layers,
    tone: 'bg-emerald-50 text-emerald-600',
  },
  FINISH_1_EXAM: {
    to: '/exams',
    cta: 'Vào thi',
    icon: ClipboardCheck,
    tone: 'bg-amber-50 text-amber-600',
  },
};

const MISSION_ORDER = ['READ_1_LESSON', 'ANSWER_10', 'REVIEW_WRONG', 'PRACTICE_SET', 'FINISH_1_EXAM'];

interface DailyMissionsCardProps {
  missions: DailyMissionItem[] | undefined;
  isLoading: boolean;
  error: unknown;
  onRetry: () => void;
  onClaim: (mission: DailyMissionItem) => void;
  claimingId: string | null;
}

export function DailyMissionsCard({
  missions,
  isLoading,
  error,
  onRetry,
  onClaim,
  claimingId,
}: DailyMissionsCardProps) {
  const sorted = [...(missions ?? [])].sort((a, b) => {
    const ia = MISSION_ORDER.indexOf(a.code);
    const ib = MISSION_ORDER.indexOf(b.code);
    return (ia === -1 ? 99 : ia) - (ib === -1 ? 99 : ib);
  });

  const claimedCount = sorted.filter((m) => m.is_claimed).length;
  const readyCount = sorted.filter((m) => m.is_completed && !m.is_claimed).length;

  return (
    <Card>
      <CardHeader>
        <div>
          <div className="flex items-center gap-2">
            <h2 className="text-base font-bold text-slate-900">Nhiệm vụ hôm nay</h2>
            {sorted.length > 0 && (
              <Badge tone={claimedCount === sorted.length ? 'green' : readyCount > 0 ? 'gold' : 'indigo'}>
                {claimedCount}/{sorted.length} đã nhận
              </Badge>
            )}
          </div>
          <p className="mt-0.5 text-xs text-slate-500">
            Hoàn thành hoạt động thật mỗi ngày để nhận thưởng XP và nuôi nhân vật lên cấp
          </p>
        </div>
        <Trophy className="h-5 w-5 shrink-0 text-amber-500" />
      </CardHeader>

      <CardContent>
        {isLoading ? (
          <div className="space-y-3">
            <Skeleton className="h-20 w-full" />
            <Skeleton className="h-20 w-full" />
            <Skeleton className="h-20 w-full" />
          </div>
        ) : error ? (
          <ErrorState message={getErrorMessage(error)} onRetry={onRetry} />
        ) : sorted.length === 0 ? (
          <EmptyState
            icon={<Gift className="h-6 w-6" />}
            title="Chưa có nhiệm vụ hôm nay"
            description="Hệ thống chưa kích hoạt mẫu nhiệm vụ hằng ngày."
          />
        ) : (
          <div className="space-y-3">
            {sorted.map((mission) => {
              const pct = Math.min(
                100,
                Math.round((mission.current_count / Math.max(1, mission.target_count)) * 100),
              );
              const meta = MISSION_META[mission.code] ?? {
                to: '/practice',
                cta: 'Thực hiện',
                icon: Target,
                tone: 'bg-slate-100 text-slate-600',
              };
              const Icon = meta.icon;
              const isReady = mission.is_completed && !mission.is_claimed;

              return (
                <div
                  key={mission.id}
                  className={cn(
                    'rounded-2xl border p-3.5 transition',
                    mission.is_claimed
                      ? 'border-emerald-200/80 bg-emerald-50/40'
                      : isReady
                        ? 'border-amber-300 bg-amber-50/60 shadow-xs'
                        : 'border-slate-200/80 bg-white',
                  )}
                >
                  <div className="flex items-start gap-3">
                    <div
                      className={cn(
                        'flex h-9 w-9 shrink-0 items-center justify-center rounded-xl',
                        mission.is_claimed ? 'bg-emerald-100 text-emerald-600' : meta.tone,
                      )}
                    >
                      <Icon className="h-4 w-4" />
                    </div>

                    <div className="min-w-0 flex-1">
                      <div className="flex items-start justify-between gap-2">
                        <div>
                          <p className="text-sm font-bold text-slate-900">{mission.title}</p>
                          {mission.description && (
                            <p className="mt-0.5 text-xs text-slate-500">{mission.description}</p>
                          )}
                        </div>
                        <Badge tone={mission.is_claimed ? 'green' : 'gold'}>
                          +{mission.xp_reward} XP
                        </Badge>
                      </div>

                      <div className="mt-2.5 flex items-center gap-2.5">
                        <div className="h-2 flex-1 overflow-hidden rounded-full bg-slate-100">
                          <div
                            className={cn(
                              'h-full rounded-full transition-all duration-500',
                              mission.is_claimed
                                ? 'bg-emerald-500'
                                : isReady
                                  ? 'bg-gradient-to-r from-amber-400 to-orange-500'
                                  : 'bg-gradient-to-r from-blue-500 to-indigo-600',
                            )}
                            style={{ width: `${pct}%` }}
                          />
                        </div>
                        <span className="shrink-0 text-[11px] font-semibold text-slate-600">
                          {mission.current_count}/{mission.target_count}
                        </span>
                      </div>

                      <div className="mt-2.5 flex items-center justify-between gap-2">
                        {mission.is_claimed ? (
                          <span className="inline-flex items-center gap-1 text-xs font-semibold text-emerald-600">
                            <CheckCircle2 className="h-4 w-4" />
                            Đã nhận thưởng hôm nay
                          </span>
                        ) : isReady ? (
                          <>
                            <span className="inline-flex items-center gap-1 text-xs font-semibold text-amber-700">
                              <Sparkles className="h-3.5 w-3.5" />
                              Đã hoàn thành!
                            </span>
                            <Button
                              size="sm"
                              variant="gold"
                              isLoading={claimingId === mission.id}
                              onClick={() => onClaim(mission)}
                            >
                              Nhận +{mission.xp_reward} XP
                            </Button>
                          </>
                        ) : (
                          <>
                            <span className="text-[11px] font-medium text-slate-400">
                              Tiến độ {pct}%
                            </span>
                            <Link
                              to={meta.to}
                              className="inline-flex items-center gap-1 text-xs font-semibold text-indigo-600 hover:text-indigo-700"
                            >
                              <span>{meta.cta}</span>
                              <ArrowRight className="h-3.5 w-3.5" />
                            </Link>
                          </>
                        )}
                      </div>
                    </div>
                  </div>
                </div>
              );
            })}
          </div>
        )}
      </CardContent>
    </Card>
  );
}
