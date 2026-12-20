import { Sparkles, Trophy, X } from 'lucide-react';
import { useEffect, useMemo } from 'react';
import { Button } from '@/components/ui/Button';
import { useAuth } from '@/features/auth/hooks/useAuth';
import { COMPANIONS } from '../companions';
import { COMPANION_KINDS, type CompanionKind } from '../services/gamificationService';
import { CompanionAvatar } from './CompanionAvatar';
import { useMyCompanionOutfit } from '../hooks/useCompanionOutfit';

export interface CelebrationPayload {
  title: string;
  subtitle?: string;
  xpEarned?: number;
  highlight?: string;
  /** Câu nhân vật đồng hành nói (không có thì chọn ngẫu nhiên một câu khen chung) */
  companionLine?: string;
}

const GENERIC_CHEERS = [
  'Em làm được rồi! Mình tự hào về em lắm!',
  'Thêm một bước tiến nữa! Nghỉ một chút rồi mình đi tiếp nhé.',
  'Giỏi quá đi! Mình nhảy lên vì vui luôn nè.',
  'Từng chút một, em đang tiến bộ thật đó!',
];

function asCompanion(value: string | null | undefined): CompanionKind {
  return (COMPANION_KINDS as readonly string[]).includes(value ?? '') ? (value as CompanionKind) : 'bit';
}

interface CelebrationOverlayProps {
  data: CelebrationPayload | null;
  onClose: () => void;
}

const CONFETTI_COLORS = ['#f59e0b', '#3b82f6', '#6366f1', '#10b981', '#ec4899', '#facc15', '#06b6d4'];

const CONFETTI_PIECES = Array.from({ length: 34 }, (_, idx) => ({
  id: idx,
  left: `${(idx * 29 + 7) % 98}%`,
  color: CONFETTI_COLORS[idx % CONFETTI_COLORS.length],
  delay: `${((idx * 17) % 10) * 0.08}s`,
  duration: `${2.2 + ((idx * 13) % 7) * 0.22}s`,
  drift: `${((idx % 2 === 0 ? 1 : -1) * (24 + ((idx * 19) % 70)))}px`,
}));

export function CelebrationOverlay({ data, onClose }: CelebrationOverlayProps) {
  const { profile } = useAuth();
  const kind = asCompanion(profile?.companion);
  const outfit = useMyCompanionOutfit();
  const buddy = COMPANIONS[kind];
  const line = useMemo(
    () => data?.companionLine ?? GENERIC_CHEERS[Math.floor(Math.random() * GENERIC_CHEERS.length)],
    [data],
  );
  useEffect(() => {
    if (!data) return;
    const onKey = (e: KeyboardEvent) => {
      if (e.key === 'Escape') onClose();
    };
    const timer = window.setTimeout(onClose, 5500);
    window.addEventListener('keydown', onKey);
    return () => {
      window.clearTimeout(timer);
      window.removeEventListener('keydown', onKey);
    };
  }, [data, onClose]);

  if (!data) return null;

  return (
    <div
      className="fixed inset-0 z-50 flex items-center justify-center bg-slate-950/45 p-4 backdrop-blur-xs"
      role="dialog"
      aria-modal="true"
      aria-label={data.title}
      onClick={onClose}
    >
      {/* Pháo giấy rơi nhẹ (tự ẩn khi prefers-reduced-motion) */}
      <div className="pointer-events-none fixed inset-0 overflow-hidden" aria-hidden="true">
        {CONFETTI_PIECES.map((piece) => (
          <span
            key={piece.id}
            className="confetti-piece"
            style={{
              left: piece.left,
              backgroundColor: piece.color,
              animationDelay: piece.delay,
              ['--dur' as string]: piece.duration,
              ['--drift' as string]: piece.drift,
            }}
          />
        ))}
      </div>

      {/* Thẻ chúc mừng trung tâm */}
      <div
        className="celebrate-pop relative w-full max-w-md overflow-hidden rounded-3xl border border-amber-200 bg-white p-6 text-center shadow-2xl"
        onClick={(e) => e.stopPropagation()}
      >
        <button
          type="button"
          onClick={onClose}
          aria-label="Đóng thông báo chúc mừng"
          className="absolute top-3.5 right-3.5 cursor-pointer rounded-xl p-1.5 text-slate-400 transition hover:bg-slate-100 hover:text-slate-700"
        >
          <X className="h-4 w-4" />
        </button>

        {/* Nhân vật đồng hành hiện ra chúc mừng */}
        <div className="flex flex-col items-center">
          <div className="relative max-w-xs rounded-2xl bg-amber-50 px-3.5 py-2 text-sm font-semibold text-amber-900 ring-1 ring-amber-200">
            <span className="font-extrabold">{buddy.name}:</span> {buddy.sound} {line}
            <span
              className="absolute -bottom-1.5 left-1/2 h-3 w-3 -translate-x-1/2 rotate-45 bg-amber-50 ring-1 ring-amber-200 [clip-path:polygon(100%_0,100%_100%,0_100%)]"
              aria-hidden="true"
            />
          </div>
          <CompanionAvatar
            kind={kind}
            level={profile?.level ?? 1}
            outfit={outfit}
            size={116}
            animated
            className="mt-1"
          />
        </div>

        <p className="mt-4 inline-flex items-center gap-1 rounded-full bg-amber-50 px-3 py-1 text-xs font-bold text-amber-700 ring-1 ring-amber-200">
          <Sparkles className="h-3.5 w-3.5" />
          Chúc mừng thành tích mới!
        </p>

        <h3 className="mt-2 text-xl font-extrabold text-slate-900">{data.title}</h3>
        {data.subtitle && <p className="mt-1.5 text-sm text-slate-600">{data.subtitle}</p>}

        {typeof data.xpEarned === 'number' && data.xpEarned > 0 && (
          <div className="mt-4 inline-flex items-center gap-2 rounded-2xl bg-gradient-to-r from-indigo-600 to-blue-600 px-5 py-2.5 text-base font-extrabold text-amber-300 shadow-md shadow-indigo-200">
            <Trophy className="h-5 w-5" />
            <span>+{data.xpEarned} XP</span>
          </div>
        )}

        {data.highlight && (
          <p className="mt-3 rounded-xl bg-emerald-50 px-3.5 py-2 text-xs font-semibold text-emerald-700 ring-1 ring-emerald-200">
            {data.highlight}
          </p>
        )}

        <div className="mt-5">
          <Button variant="primary" className="w-full" onClick={onClose}>
            Tiếp tục chinh phục
          </Button>
        </div>
      </div>
    </div>
  );
}
