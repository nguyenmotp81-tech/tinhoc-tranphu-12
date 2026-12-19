import {
  Award,
  BookOpen,
  ClipboardCheck,
  Flame,
  Gift,
  Target,
  TrendingUp,
  Zap,
  type LucideIcon,
} from 'lucide-react';
import { formatDateTimeVN } from '@/lib/utils';
import type { StudentHome } from '../services/gamificationService';

const SOURCE_META: Record<string, { label: string; icon: LucideIcon; tone: string }> = {
  lesson: { label: 'Hoàn thành bài lý thuyết', icon: BookOpen, tone: 'bg-blue-50 text-blue-600' },
  practice: { label: 'Luyện tập câu hỏi / chủ đề', icon: Target, tone: 'bg-indigo-50 text-indigo-600' },
  exam: { label: 'Hoàn thành đề thi thử', icon: ClipboardCheck, tone: 'bg-amber-50 text-amber-600' },
  mission: { label: 'Thưởng nhiệm vụ hằng ngày', icon: Gift, tone: 'bg-emerald-50 text-emerald-600' },
  badge: { label: 'Mở khóa huy hiệu mới', icon: Award, tone: 'bg-yellow-50 text-amber-600' },
  progress: { label: 'Tiến bộ điểm đề thi', icon: TrendingUp, tone: 'bg-teal-50 text-teal-600' },
  assignment: { label: 'Hoàn thành bài giáo viên giao', icon: ClipboardCheck, tone: 'bg-purple-50 text-purple-600' },
  streak: { label: 'Thưởng chuỗi ngày học', icon: Flame, tone: 'bg-orange-50 text-orange-600' },
};

interface XpHistoryListProps {
  items: StudentHome['recent_xp'];
}

export function XpHistoryList({ items }: XpHistoryListProps) {
  if (items.length === 0) {
    return (
      <p className="rounded-2xl bg-slate-50 p-4 text-center text-xs text-slate-500">
        Chưa có hoạt động nhận XP gần đây. Hãy hoàn thành 1 bài học hoặc câu hỏi để bắt đầu tích lũy XP!
      </p>
    );
  }

  return (
    <div className="divide-y divide-slate-100">
      {items.map((item, idx) => {
        const meta = SOURCE_META[item.source_type] ?? {
          label: 'Hoạt động học tập',
          icon: Zap,
          tone: 'bg-slate-100 text-slate-600',
        };
        const Icon = meta.icon;

        return (
          <div key={`${item.created_at}-${idx}`} className="flex items-center justify-between gap-3 py-2.5">
            <div className="flex min-w-0 items-center gap-3">
              <div className={`flex h-8 w-8 shrink-0 items-center justify-center rounded-xl ${meta.tone}`}>
                <Icon className="h-4 w-4" />
              </div>
              <div className="min-w-0">
                <p className="truncate text-xs font-semibold text-slate-800">{meta.label}</p>
                <p className="text-[11px] text-slate-400">{formatDateTimeVN(item.created_at)}</p>
              </div>
            </div>
            <span className="shrink-0 rounded-full bg-amber-50 px-2.5 py-0.5 text-xs font-extrabold text-amber-700 ring-1 ring-amber-200">
              +{item.amount} XP
            </span>
          </div>
        );
      })}
    </div>
  );
}
