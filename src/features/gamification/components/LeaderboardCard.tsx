import {
  ArrowRight,
  Crown,
  Medal,
  Sparkles,
  TrendingUp,
  Trophy,
  Users,
} from 'lucide-react';
import { useState } from 'react';
import { Link } from 'react-router-dom';
import { EmptyState } from '@/components/common/EmptyState';
import { ErrorState } from '@/components/common/ErrorState';
import { Badge } from '@/components/ui/Badge';
import { Button } from '@/components/ui/Button';
import { Card, CardContent, CardHeader } from '@/components/ui/Card';
import { Skeleton } from '@/components/ui/Skeleton';
import { cn, getErrorMessage } from '@/lib/utils';
import { useLeaderboard } from '../hooks/useGamification';
import type {
  Leaderboard,
  LeaderboardPeriod,
  LeaderboardScope,
} from '../services/gamificationService';
import { CompanionAvatar } from './CompanionAvatar';

interface LeaderboardCardProps {
  /** Chế độ thu gọn hiển thị trên Trang chủ học sinh */
  compact?: boolean;
  defaultPeriod?: LeaderboardPeriod;
  defaultScope?: LeaderboardScope;
  limit?: number;
}

const PERIOD_TABS: Array<{ id: LeaderboardPeriod; label: string; shortLabel: string }> = [
  { id: 'weekly', label: 'Tuần này', shortLabel: 'Tuần này' },
  { id: 'all_time', label: 'Toàn thời gian', shortLabel: 'Tích lũy' },
  { id: 'improved', label: 'Tiến bộ nhiều nhất', shortLabel: 'Tiến bộ' },
];

function valueUnit(period: LeaderboardPeriod): string {
  if (period === 'improved') return 'XP tăng';
  if (period === 'weekly') return 'XP tuần';
  return 'XP';
}

function formatEncouragement(data: Leaderboard): string {
  const me = data.me;
  if (!me) {
    return 'Học đều mỗi ngày giúp em tích lũy XP và tiến bộ vững vàng cho kỳ thi Tốt nghiệp THPT.';
  }
  if (me.value <= 0) {
    if (data.period === 'improved') {
      return 'Tuần này chỉ cần học nhiều hơn tuần trước là em đã ghi dấu bước tiến mới rồi — thử bắt đầu bằng 1 bài lý thuyết hoặc 5 câu luyện tập nhé!';
    }
    return 'Em chưa có điểm trong kỳ này. Chỉ cần hoàn thành 1 bài học hoặc vài câu luyện tập là tên em sẽ xuất hiện ngay!';
  }
  if (me.in_top) {
    if (me.rank === 1) {
      return 'Em đang dẫn đầu nhóm tích cực kỳ này — tiếp tục giữ nhịp học đều đặn và hỗ trợ bạn bè cùng tiến bộ nhé!';
    }
    return `Tuyệt vời! Em đang góp mặt trong nhóm dẫn đầu với ${me.value.toLocaleString('vi-VN')} ${valueUnit(data.period)}.`;
  }
  if (me.gap_to_top > 0) {
    return `Em đã tích lũy ${me.value.toLocaleString('vi-VN')} ${valueUnit(data.period)}. Chỉ cần thêm khoảng ${me.gap_to_top.toLocaleString('vi-VN')} XP nữa để chạm top hiển thị — mỗi ngày cố thêm một chút là được!`;
  }
  return `Em đã đạt ${me.value.toLocaleString('vi-VN')} ${valueUnit(data.period)} — mỗi bước tiến nhỏ hôm nay đều rất đáng tự hào!`;
}

function RankBadge({ rank }: { rank: number }) {
  if (rank === 1) {
    return (
      <span className="flex h-8 w-8 shrink-0 items-center justify-center rounded-xl bg-amber-400 text-slate-950 shadow-xs">
        <Crown className="h-4 w-4" />
      </span>
    );
  }
  if (rank === 2) {
    return (
      <span className="flex h-8 w-8 shrink-0 items-center justify-center rounded-xl bg-slate-200 text-slate-700">
        <Medal className="h-4 w-4" />
      </span>
    );
  }
  if (rank === 3) {
    return (
      <span className="flex h-8 w-8 shrink-0 items-center justify-center rounded-xl bg-orange-100 text-orange-700">
        <Medal className="h-4 w-4" />
      </span>
    );
  }
  return (
    <span className="flex h-8 w-8 shrink-0 items-center justify-center rounded-xl bg-slate-100 text-xs font-extrabold text-slate-600">
      #{rank}
    </span>
  );
}

export function LeaderboardCard({
  compact = false,
  defaultPeriod = 'weekly',
  defaultScope = 'school',
  limit,
}: LeaderboardCardProps) {
  const [period, setPeriod] = useState<LeaderboardPeriod>(defaultPeriod);
  const [scope, setScope] = useState<LeaderboardScope>(defaultScope);
  const effectiveLimit = limit ?? (compact ? 5 : 20);

  const { data, isLoading, error, refetch } = useLeaderboard(period, scope, effectiveLimit);

  return (
    <Card>
      <CardHeader className="flex-col items-stretch gap-3 sm:flex-row sm:items-center sm:justify-between">
        <div>
          <div className="flex items-center gap-2">
            <h2 className="text-base font-bold text-slate-900">Bảng xếp hạng học tập</h2>
            {data && !data.need_class && data.participants > 0 && (
              <Badge tone="indigo">{data.participants} bạn tích cực</Badge>
            )}
          </div>
          <p className="mt-0.5 text-xs text-slate-500">
            Tôn vinh nỗ lực học đều mỗi ngày — thi đua vui vẻ, cùng nhau tiến bộ
          </p>
        </div>

        <div className="flex flex-wrap items-center gap-2">
          {/* Chuyển phạm vi Toàn trường / Theo lớp */}
          <div className="inline-flex rounded-xl bg-slate-100 p-1">
            {(
              [
                ['school', 'Toàn trường'],
                ['class', 'Lớp em'],
              ] as const
            ).map(([val, label]) => (
              <button
                key={val}
                type="button"
                onClick={() => setScope(val)}
                className={cn(
                  'cursor-pointer rounded-lg px-2.5 py-1 text-xs font-semibold transition',
                  scope === val
                    ? 'bg-white text-indigo-700 shadow-xs'
                    : 'text-slate-600 hover:text-slate-900',
                )}
              >
                {label}
              </button>
            ))}
          </div>

          {compact && (
            <Link
              to="/leaderboard"
              className="inline-flex items-center gap-1 rounded-xl bg-indigo-50 px-3 py-1.5 text-xs font-semibold text-indigo-700 transition hover:bg-indigo-100"
            >
              <span>Xem đầy đủ</span>
              <ArrowRight className="h-3.5 w-3.5" />
            </Link>
          )}
        </div>
      </CardHeader>

      <CardContent className="space-y-4">
        {/* Bộ lọc kỳ xếp hạng */}
        <div className="flex flex-wrap gap-1.5">
          {PERIOD_TABS.map((tab) => (
            <button
              key={tab.id}
              type="button"
              onClick={() => setPeriod(tab.id)}
              className={cn(
                'cursor-pointer rounded-xl border px-3 py-1.5 text-xs font-semibold transition',
                period === tab.id
                  ? 'border-indigo-600 bg-indigo-600 text-white shadow-xs'
                  : 'border-slate-200 bg-white text-slate-600 hover:border-indigo-300 hover:text-indigo-700',
              )}
            >
              {compact ? tab.shortLabel : tab.label}
            </button>
          ))}
        </div>

        {isLoading ? (
          <div className="space-y-2.5">
            <Skeleton className="h-16 w-full" />
            <Skeleton className="h-14 w-full" />
            <Skeleton className="h-14 w-full" />
          </div>
        ) : error ? (
          <ErrorState message={getErrorMessage(error)} onRetry={() => void refetch()} />
        ) : data?.need_class ? (
          <div className="rounded-2xl border border-amber-200 bg-amber-50/70 p-4 text-center">
            <Users className="mx-auto h-7 w-7 text-amber-600" />
            <p className="mt-2 text-sm font-bold text-slate-900">Em chưa khai báo tên lớp</p>
            <p className="mt-1 text-xs text-slate-600">
              Cập nhật lớp học trong hồ sơ (ví dụ 12A1) để xem bảng xếp hạng cùng các bạn trong lớp nhé.
            </p>
            <Link to="/profile" className="mt-3 inline-block">
              <Button size="sm" variant="primary">
                Cập nhật lớp ngay
              </Button>
            </Link>
          </div>
        ) : !data ? null : (
          <>
            {/* Danh hiệu Tiến bộ nhiều nhất */}
            {data.most_improved && (
              <div className="flex items-center gap-3 rounded-2xl border border-emerald-200 bg-gradient-to-r from-emerald-50 via-teal-50/70 to-white p-3.5">
                <div className="flex h-12 w-12 shrink-0 items-center justify-center rounded-2xl bg-white shadow-xs ring-1 ring-emerald-200">
                  <CompanionAvatar
                    kind={data.most_improved.companion}
                    level={data.most_improved.level}
                    size={44}
                  />
                </div>
                <div className="min-w-0 flex-1">
                  <div className="flex flex-wrap items-center gap-1.5">
                    <span className="inline-flex items-center gap-1 rounded-full bg-emerald-600 px-2 py-0.5 text-[10px] font-bold text-white uppercase">
                      <TrendingUp className="h-3 w-3" />
                      Tiến bộ nhiều nhất tuần
                    </span>
                    {data.most_improved.is_me && <Badge tone="gold">Là em đó!</Badge>}
                  </div>
                  <p className="mt-1 truncate text-sm font-extrabold text-slate-900">
                    {data.most_improved.display_name}
                    {data.most_improved.class_name && (
                      <span className="ml-1.5 text-xs font-semibold text-slate-500">
                        • Lớp {data.most_improved.class_name}
                      </span>
                    )}
                  </p>
                </div>
                <div className="shrink-0 text-right">
                  <p className="text-sm font-extrabold text-emerald-700">
                    +{data.most_improved.value.toLocaleString('vi-VN')} XP
                  </p>
                  <p className="text-[11px] text-emerald-600">so với tuần trước</p>
                </div>
              </div>
            )}

            {/* Danh sách xếp hạng */}
            {data.rows.length === 0 ? (
              <EmptyState
                icon={<Trophy className="h-6 w-6" />}
                title={
                  period === 'improved'
                    ? 'Chưa có mốc tăng trưởng tuần này'
                    : 'Chưa có bảng xếp hạng kỳ này'
                }
                description={
                  scope === 'class' && data.class_name
                    ? `Lớp ${data.class_name} chưa có bạn nào ghi điểm trong kỳ này. Em có thể là người mở màn!`
                    : 'Hoàn thành bài học hoặc luyện tập để mở màn bảng xếp hạng tuần mới nhé!'
                }
              />
            ) : (
              <div className="space-y-2">
                {data.rows.map((row, idx) => (
                  <div
                    key={`${row.display_name}-${row.rank}-${idx}`}
                    className={cn(
                      'flex items-center gap-3 rounded-2xl border px-3 py-2.5 transition',
                      row.is_me
                        ? 'border-indigo-300 bg-indigo-50/75 ring-1 ring-indigo-200'
                        : 'border-slate-200/70 bg-white hover:border-slate-300',
                    )}
                  >
                    <RankBadge rank={row.rank} />

                    <div className="flex h-10 w-10 shrink-0 items-center justify-center rounded-xl bg-slate-50">
                      <CompanionAvatar kind={row.companion} level={row.level} size={38} />
                    </div>

                    <div className="min-w-0 flex-1">
                      <div className="flex flex-wrap items-center gap-1.5">
                        <p className="truncate text-sm font-bold text-slate-900">
                          {row.display_name}
                        </p>
                        {row.is_me && <Badge tone="indigo">Em</Badge>}
                        {row.class_name && (
                          <span className="rounded-md bg-slate-100 px-1.5 py-0.5 text-[11px] font-semibold text-slate-600">
                            {row.class_name}
                          </span>
                        )}
                      </div>
                      <p className="truncate text-[11px] text-slate-500">
                        Cấp {row.level}
                        {row.level_title ? ` • ${row.level_title}` : ''}
                      </p>
                    </div>

                    <div className="shrink-0 text-right">
                      <p className="text-sm font-extrabold text-indigo-700">
                        {period === 'improved' ? '+' : ''}
                        {row.value.toLocaleString('vi-VN')}
                      </p>
                      <p className="text-[10px] font-semibold text-slate-400">
                        {valueUnit(period)}
                      </p>
                    </div>
                  </div>
                ))}
              </div>
            )}

            {/* Thông điệp động viên riêng — không gây áp lực khi thứ hạng chưa cao */}
            <div className="flex items-start gap-2.5 rounded-2xl bg-slate-50 p-3.5 text-xs leading-relaxed text-slate-600 ring-1 ring-slate-200/70">
              <Sparkles className="mt-0.5 h-4 w-4 shrink-0 text-amber-500" />
              <div className="space-y-1">
                {data.me && !data.me.in_top && data.me.value > 0 && (
                  <p className="font-bold text-slate-800">
                    Điểm của em kỳ này: {data.me.value.toLocaleString('vi-VN')} {valueUnit(period)}
                  </p>
                )}
                <p>{formatEncouragement(data)}</p>
              </div>
            </div>
          </>
        )}
      </CardContent>
    </Card>
  );
}
