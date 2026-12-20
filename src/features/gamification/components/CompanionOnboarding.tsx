import { ArrowLeft, Check, Shuffle, Sparkles } from 'lucide-react';
import { useState } from 'react';
import { Button } from '@/components/ui/Button';
import { useToast } from '@/components/ui/useToast';
import { useAuth } from '@/features/auth/hooks/useAuth';
import { cn, getErrorMessage } from '@/lib/utils';
import { COMPANIONS } from '../companions';
import { useSetCompanion } from '../hooks/useGamification';
import { COMPANION_KINDS, type CompanionKind } from '../services/gamificationService';
import { CompanionAvatar } from './CompanionAvatar';

const CONFETTI_COLORS = ['#f59e0b', '#3b82f6', '#ec4899', '#10b981', '#facc15', '#8b5cf6'];
const CONFETTI = Array.from({ length: 30 }, (_, i) => ({
  id: i,
  left: `${(i * 31 + 5) % 98}%`,
  color: CONFETTI_COLORS[i % CONFETTI_COLORS.length],
  delay: `${((i * 17) % 10) * 0.09}s`,
  duration: `${2.4 + ((i * 13) % 7) * 0.2}s`,
}));

/**
 * Màn chào mừng ở lần đầu vào học: học sinh chọn một bạn đồng hành.
 * Hiện khi profiles.companion_chosen_at còn trống (chỉ với học sinh).
 */
export function CompanionOnboarding() {
  const { profile } = useAuth();
  const { toast } = useToast();
  const mutation = useSetCompanion();
  const [selected, setSelected] = useState<CompanionKind | null>(null);
  const [done, setDone] = useState<CompanionKind | null>(null);

  const needsPick =
    profile?.role === 'student' && !profile.must_change_password && profile.companion_chosen_at == null;

  if (!profile || (!needsPick && !done)) return null;

  if (done) {
    const info = COMPANIONS[done];
    return (
      <div
        className="fixed inset-0 z-50 flex items-center justify-center bg-gradient-to-br from-indigo-700/95 via-blue-700/95 to-sky-600/95 p-4 backdrop-blur-sm"
        role="dialog"
        aria-modal="true"
        aria-label={`${info.name} đã sẵn sàng`}
      >
        <div className="pointer-events-none fixed inset-0 overflow-hidden" aria-hidden="true">
          {CONFETTI.map((c) => (
            <span
              key={c.id}
              className="confetti-piece"
              style={{ left: c.left, backgroundColor: c.color, animationDelay: c.delay, animationDuration: c.duration }}
            />
          ))}
        </div>
        <div className="celebrate-pop relative w-full max-w-md rounded-3xl bg-white p-6 text-center shadow-2xl">
          <div className="flex justify-center">
            <CompanionAvatar kind={done} level={profile.level} size={140} animated />
          </div>
          <h2 className="mt-2 text-xl font-extrabold text-slate-900">{info.name} đã sẵn sàng!</h2>
          <p className="mt-2 rounded-2xl bg-amber-50 px-3 py-2 text-sm font-medium text-amber-900 ring-1 ring-amber-200">
            “{info.hello}”
          </p>
          <p className="mt-3 text-xs text-slate-500">
            {info.name} sẽ lớn lên mỗi khi em lên cấp. Muốn đổi bạn khác, em vào Hồ sơ nhé.
          </p>
          <Button variant="gold" size="lg" className="mt-4 w-full" onClick={() => setDone(null)}>
            Bắt đầu học thôi!
          </Button>
        </div>
      </div>
    );
  }

  const save = async (kind: CompanionKind) => {
    try {
      await mutation.mutateAsync(kind);
      setDone(kind);
    } catch (err) {
      toast({ variant: 'error', title: 'Chưa lưu được nhân vật', description: getErrorMessage(err) });
    }
  };

  const random = () => {
    const kind = COMPANION_KINDS[Math.floor(Math.random() * COMPANION_KINDS.length)];
    setSelected(kind);
  };

  const info = selected ? COMPANIONS[selected] : null;

  return (
    <div
      className="fixed inset-0 z-50 overflow-y-auto bg-gradient-to-br from-indigo-700/95 via-blue-700/95 to-sky-600/95 p-4 backdrop-blur-sm"
      role="dialog"
      aria-modal="true"
      aria-labelledby="onboarding-title"
    >
      <div className="mx-auto flex min-h-full max-w-4xl flex-col justify-center py-6">
        <div className="text-center text-white">
          <span className="inline-flex items-center gap-1.5 rounded-full bg-white/15 px-3 py-1 text-xs font-bold text-amber-200 ring-1 ring-white/25">
            <Sparkles className="h-3.5 w-3.5" />
            Chào mừng {profile.display_name} đến với Tin học 12
          </span>
          <h1 id="onboarding-title" className="mt-3 text-2xl font-extrabold sm:text-3xl">
            Chọn một bạn đồng hành cùng em ôn thi
          </h1>
          <p className="mx-auto mt-2 max-w-xl text-sm text-blue-100">
            Bạn ấy sẽ pha trò, nhắc em nghỉ giải lao và lớn lên mỗi khi em lên cấp. Học mệt thì ghé chơi với bạn ấy nhé!
          </p>
        </div>

        <div className="mt-6 grid grid-cols-2 gap-3 sm:grid-cols-4">
          {COMPANION_KINDS.map((kind) => {
            const c = COMPANIONS[kind];
            const active = selected === kind;
            return (
              <button
                key={kind}
                type="button"
                onClick={() => setSelected(kind)}
                className={cn(
                  'group relative flex flex-col items-center rounded-3xl bg-white p-3 text-center shadow-lg transition hover:-translate-y-1',
                  active ? 'ring-4 ring-amber-300' : 'ring-1 ring-white/40',
                )}
              >
                {active && (
                  <span className="absolute top-2 right-2 flex h-6 w-6 items-center justify-center rounded-full bg-amber-400 text-indigo-900">
                    <Check className="h-4 w-4" />
                  </span>
                )}
                <CompanionAvatar kind={kind} level={1} size={96} animated={active} />
                <p className="mt-1 text-base font-extrabold text-slate-900">{c.name}</p>
                <p className="text-xs font-semibold text-indigo-600">{c.species}</p>
              </button>
            );
          })}
        </div>

        <div className="mt-5 rounded-3xl bg-white p-5 shadow-xl">
          {info && selected ? (
            <div className="flex flex-col items-center gap-4 sm:flex-row">
              <CompanionAvatar kind={selected} level={1} size={110} animated />
              <div className="min-w-0 flex-1 text-center sm:text-left">
                <p className="text-lg font-extrabold text-slate-900">
                  {info.name} · <span className="text-indigo-600">{info.species}</span>
                </p>
                <p className="mt-1 text-sm text-slate-600">{info.blurb}</p>
                <p className="mt-2 rounded-2xl bg-amber-50 px-3 py-2 text-sm font-medium text-amber-900 ring-1 ring-amber-200">
                  “{info.lines[0]}”
                </p>
              </div>
              <div className="flex w-full shrink-0 flex-col gap-2 sm:w-auto">
                <Button variant="gold" size="lg" isLoading={mutation.isPending} onClick={() => void save(selected)}>
                  Chọn {info.name}!
                </Button>
                <Button variant="outline" onClick={() => setSelected(null)}>
                  <ArrowLeft className="h-4 w-4" />
                  Xem bạn khác
                </Button>
              </div>
            </div>
          ) : (
            <div className="flex flex-col items-center justify-between gap-3 sm:flex-row">
              <p className="text-sm text-slate-600">Bấm vào một bạn để làm quen. Đổi bạn khác lúc nào cũng được.</p>
              <Button variant="outline" onClick={random}>
                <Shuffle className="h-4 w-4" />
                Chọn ngẫu nhiên giúp em
              </Button>
            </div>
          )}
        </div>
      </div>
    </div>
  );
}
