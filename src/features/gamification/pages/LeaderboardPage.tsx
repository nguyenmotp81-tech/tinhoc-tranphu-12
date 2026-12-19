import { BookOpen, ClipboardCheck, Flame, HeartHandshake, Sparkles, Target, Trophy, Zap } from 'lucide-react';
import { Link } from 'react-router-dom';
import { Button } from '@/components/ui/Button';
import { Card, CardContent } from '@/components/ui/Card';
import { Skeleton } from '@/components/ui/Skeleton';
import { COMPANIONS } from '../companions';
import { CompanionAvatar } from '../components/CompanionAvatar';
import { LeaderboardCard } from '../components/LeaderboardCard';
import { useStudentHome } from '../hooks/useGamification';

const XP_GUIDE = [
  { icon: BookOpen, label: 'Hoàn thành bài lý thuyết', value: '+30 XP', tone: 'bg-blue-50 text-blue-600' },
  { icon: Target, label: 'Đúng câu hỏi (Biết / Hiểu / VD)', value: '+5 / +8 / +12 XP', tone: 'bg-indigo-50 text-indigo-600' },
  { icon: Sparkles, label: 'Đủ 10 câu cùng 1 chủ đề/ngày', value: '+15 XP', tone: 'bg-emerald-50 text-emerald-600' },
  { icon: ClipboardCheck, label: 'Đề thi thử lượt đầu & tiến bộ', value: '+40 → +110 XP', tone: 'bg-amber-50 text-amber-600' },
];

export function LeaderboardPage() {
  const { data: home, isLoading } = useStudentHome();

  return (
    <div className="space-y-6">
      {/* Banner tôn vinh nỗ lực tích cực */}
      <section className="relative overflow-hidden rounded-3xl bg-gradient-to-br from-indigo-700 via-blue-700 to-indigo-900 p-6 text-white shadow-lg shadow-indigo-200/70">
        <div className="pointer-events-none absolute -top-12 -right-12 h-44 w-44 rounded-full bg-amber-400/25 blur-2xl" />
        <div className="relative flex flex-col gap-5 md:flex-row md:items-center md:justify-between">
          <div className="space-y-2">
            <span className="inline-flex items-center gap-1.5 rounded-full bg-white/15 px-3 py-1 text-xs font-bold text-amber-300 ring-1 ring-white/20">
              <Trophy className="h-3.5 w-3.5" />
              Bảng vàng nỗ lực — THPT Trần Phú
            </span>
            <h1 className="text-2xl font-extrabold tracking-tight sm:text-3xl">
              Bảng xếp hạng &amp; Danh hiệu tiến bộ
            </h1>
            <p className="max-w-xl text-sm text-blue-100">
              Điểm XP chỉ đến từ hoạt động học tập thực tế: đọc bài, luyện câu hỏi, hoàn thành nhiệm vụ và tiến bộ qua từng đề thi.
            </p>
          </div>

          {isLoading ? (
            <Skeleton className="h-24 w-full rounded-2xl bg-white/15 md:w-72" />
          ) : home ? (
            <div className="flex items-center gap-3.5 rounded-2xl bg-white/12 p-3.5 ring-1 ring-white/20 backdrop-blur-xs md:min-w-72">
              <div className="flex h-16 w-16 shrink-0 items-center justify-center rounded-2xl bg-white/15">
                <CompanionAvatar kind={home.companion} level={home.level} size={60} animated />
              </div>
              <div className="min-w-0">
                <p className="truncate text-sm font-extrabold text-white">
                  {home.display_name}
                </p>
                <p className="text-xs text-blue-100">
                  Cấp {home.level} • {home.level_title ?? 'Tân binh Tin học'} ({COMPANIONS[home.companion].name})
                </p>
                <div className="mt-1.5 flex flex-wrap items-center gap-2 text-xs font-bold">
                  <span className="inline-flex items-center gap-1 text-amber-300">
                    <Zap className="h-3.5 w-3.5" />
                    {home.week_xp.toLocaleString('vi-VN')} XP tuần
                  </span>
                  <span className="text-white/40">•</span>
                  <span className="inline-flex items-center gap-1 text-orange-200">
                    <Flame className="h-3.5 w-3.5" />
                    {home.streak_days} ngày
                  </span>
                </div>
              </div>
            </div>
          ) : null}
        </div>
      </section>

      <div className="grid gap-6 lg:grid-cols-12">
        {/* Cột chính: Bảng xếp hạng đầy đủ */}
        <div className="lg:col-span-8">
          <LeaderboardCard limit={20} />
        </div>

        {/* Cột phụ: Cách tích lũy XP & tinh thần thi đua lành mạnh */}
        <div className="space-y-5 lg:col-span-4">
          <Card>
            <CardContent className="space-y-3.5">
              <div className="flex items-center gap-2">
                <Zap className="h-5 w-5 text-amber-500" />
                <h2 className="text-sm font-extrabold text-slate-900">Cách tích lũy XP minh bạch</h2>
              </div>
              <div className="space-y-2.5">
                {XP_GUIDE.map((item) => (
                  <div
                    key={item.label}
                    className="flex items-center justify-between gap-2 rounded-xl border border-slate-100 bg-slate-50/70 p-2.5"
                  >
                    <div className="flex min-w-0 items-center gap-2.5">
                      <div className={`flex h-8 w-8 shrink-0 items-center justify-center rounded-lg ${item.tone}`}>
                        <item.icon className="h-4 w-4" />
                      </div>
                      <span className="text-xs font-medium text-slate-700">{item.label}</span>
                    </div>
                    <span className="shrink-0 text-xs font-extrabold text-indigo-700">
                      {item.value}
                    </span>
                  </div>
                ))}
              </div>
              <p className="text-[11px] leading-relaxed text-slate-500">
                Đăng nhập hay tải lại trang không cộng XP. Tất cả điểm kinh nghiệm, huy hiệu và thứ hạng được máy chủ tự động xác thực.
              </p>
            </CardContent>
          </Card>

          <Card className="border-emerald-200/80 bg-gradient-to-br from-emerald-50/70 to-white">
            <CardContent className="space-y-3">
              <div className="flex items-center gap-2 text-emerald-700">
                <HeartHandshake className="h-5 w-5" />
                <h2 className="text-sm font-extrabold">Mỗi ngày giỏi hơn 1%</h2>
              </div>
              <p className="text-xs leading-relaxed text-slate-600">
                Bảng xếp hạng chỉ là nguồn cảm hứng để cùng cố gắng. Điều quan trọng nhất là em giữ thói quen ôn tập đều đặn và tự tin hơn so với chính mình tuần trước!
              </p>
              <div className="flex flex-wrap gap-2 pt-1">
                <Link to="/practice">
                  <Button size="sm" variant="primary">
                    Luyện tập ngay
                  </Button>
                </Link>
                <Link to="/library">
                  <Button size="sm" variant="outline">
                    Ôn lý thuyết
                  </Button>
                </Link>
              </div>
            </CardContent>
          </Card>
        </div>
      </div>
    </div>
  );
}
