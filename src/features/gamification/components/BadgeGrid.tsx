import {
  Award,
  Code,
  Flag,
  Flame,
  Lock,
  Map,
  Mountain,
  Rocket,
  Star,
  Sunrise,
  Target,
  Terminal,
  TrendingUp,
  Trophy,
  type LucideIcon,
} from 'lucide-react';
import { cn, formatDateVN } from '@/lib/utils';
import type { HomeBadge } from '../services/gamificationService';

const BADGE_ICON_MAP: Record<string, LucideIcon> = {
  sunrise: Sunrise,
  flame: Flame,
  map: Map,
  target: Target,
  code: Code,
  terminal: Terminal,
  trophy: Trophy,
  'trending-up': TrendingUp,
  rocket: Rocket,
  mountain: Mountain,
  flag: Flag,
  star: Star,
};

interface BadgeGridProps {
  badges: HomeBadge[];
  compact?: boolean;
  className?: string;
}

export function BadgeGrid({ badges, compact = false, className }: BadgeGridProps) {
  return (
    <div
      className={cn(
        'grid gap-3',
        compact ? 'grid-cols-2 sm:grid-cols-4' : 'sm:grid-cols-2',
        className,
      )}
    >
      {badges.map((badge) => {
        const unlocked = Boolean(badge.earned_at);
        const Icon = BADGE_ICON_MAP[badge.icon] ?? Award;

        if (compact) {
          return (
            <div
              key={badge.code}
              title={badge.description}
              className={cn(
                'flex flex-col items-center rounded-2xl border p-3 text-center transition',
                unlocked
                  ? 'border-amber-200 bg-gradient-to-b from-amber-50/90 to-white shadow-xs'
                  : 'border-slate-200/80 bg-slate-50/70 opacity-75',
              )}
            >
              <div
                className={cn(
                  'relative flex h-11 w-11 items-center justify-center rounded-xl',
                  unlocked
                    ? 'bg-gradient-to-br from-amber-400 to-orange-500 text-white shadow-sm shadow-amber-200'
                    : 'bg-slate-200 text-slate-500',
                )}
              >
                <Icon className="h-5 w-5" />
                {!unlocked && (
                  <span className="absolute -right-1 -bottom-1 flex h-4 w-4 items-center justify-center rounded-full bg-slate-500 text-white">
                    <Lock className="h-2.5 w-2.5" />
                  </span>
                )}
              </div>
              <p className="mt-2 line-clamp-2 text-xs font-bold text-slate-900">{badge.name}</p>
              <p className="mt-0.5 text-[11px] font-semibold text-amber-700">
                {unlocked ? `Đạt ${formatDateVN(badge.earned_at)}` : `+${badge.xp_bonus} XP`}
              </p>
            </div>
          );
        }

        return (
          <div
            key={badge.code}
            className={cn(
              'rounded-2xl border p-4 transition',
              unlocked
                ? 'border-amber-200 bg-gradient-to-br from-amber-50/80 to-white shadow-xs'
                : 'border-slate-200 bg-slate-50/70 opacity-80',
            )}
          >
            <div className="flex items-start justify-between gap-2">
              <div className="flex items-center gap-3">
                <div
                  className={cn(
                    'relative flex h-10 w-10 shrink-0 items-center justify-center rounded-xl',
                    unlocked
                      ? 'bg-gradient-to-br from-amber-400 to-orange-500 text-white shadow-sm shadow-amber-200'
                      : 'bg-slate-200 text-slate-500',
                  )}
                >
                  <Icon className="h-5 w-5" />
                  {!unlocked && (
                    <span className="absolute -right-1 -bottom-1 flex h-4 w-4 items-center justify-center rounded-full bg-slate-500 text-white">
                      <Lock className="h-2.5 w-2.5" />
                    </span>
                  )}
                </div>
                <div>
                  <p className="text-sm font-bold text-slate-900">{badge.name}</p>
                  <p className="text-[11px] font-semibold text-amber-700">+{badge.xp_bonus} XP</p>
                </div>
              </div>
            </div>
            <p className="mt-2.5 text-xs leading-relaxed text-slate-600">{badge.description}</p>
            <p className="mt-2 text-[11px] font-semibold text-slate-500">
              {unlocked ? `Đã mở khóa ngày ${formatDateVN(badge.earned_at)}` : 'Chưa mở khóa'}
            </p>
          </div>
        );
      })}
    </div>
  );
}
