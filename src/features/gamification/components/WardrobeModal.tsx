import { Check, Lock, Shirt } from 'lucide-react';
import { useState } from 'react';
import { Button } from '@/components/ui/Button';
import { Modal } from '@/components/ui/Modal';
import { useToast } from '@/components/ui/useToast';
import { cn, getErrorMessage } from '@/lib/utils';
import { COMPANIONS } from '../companions';
import { useSetCompanionOutfit } from '../hooks/useGamification';
import type { CompanionKind } from '../services/gamificationService';
import {
  WARDROBE_ITEMS,
  WARDROBE_SLOTS,
  type CompanionOutfit,
  type WardrobeSlot,
} from '../wardrobe';
import { CompanionAvatar } from './CompanionAvatar';

interface WardrobeModalProps {
  open: boolean;
  kind: CompanionKind;
  level: number;
  current: CompanionOutfit;
  onClose: () => void;
}

export function WardrobeModal({ open, kind, level, current, onClose }: WardrobeModalProps) {
  const [draft, setDraft] = useState<CompanionOutfit>(current);
  const [slot, setSlot] = useState<WardrobeSlot>('hat');
  const save = useSetCompanionOutfit();
  const { toast } = useToast();
  const name = COMPANIONS[kind].name;

  const items = WARDROBE_ITEMS.filter((i) => i.slot === slot);
  const unlockedCount = WARDROBE_ITEMS.filter((i) => i.unlockLevel <= level).length;

  const toggle = (id: string) =>
    setDraft((d) => {
      const next = { ...d };
      if (next[slot] === id) delete next[slot];
      else next[slot] = id;
      return next;
    });

  const handleSave = async () => {
    try {
      await save.mutateAsync(draft);
      toast({ variant: 'success', title: `${name} đã thay đồ xong!`, description: 'Trông thật dễ thương!' });
      onClose();
    } catch (err) {
      toast({ variant: 'error', title: 'Không thể lưu bộ đồ', description: getErrorMessage(err) });
    }
  };

  return (
    <Modal
      open={open}
      onClose={onClose}
      title={`Tủ đồ của ${name}`}
      description="Chọn mũ, kính, đồ đeo cổ, màu lông và phông nền. Học chăm để lên cấp và mở khóa thêm đồ mới nhé!"
      maxWidthClass="max-w-3xl"
    >
      <div className="grid gap-5 md:grid-cols-[220px_1fr]">
        {/* Xem trước */}
        <div className="flex flex-col items-center gap-3 rounded-3xl bg-gradient-to-br from-pink-50 via-violet-50 to-sky-50 p-4 ring-1 ring-pink-100">
          <CompanionAvatar kind={kind} level={level} outfit={draft} size={170} animated />
          <p className="text-center text-xs font-semibold text-violet-700">
            Đã mở khóa {unlockedCount}/{WARDROBE_ITEMS.length} món
          </p>
          <Button variant="outline" size="sm" onClick={() => setDraft({})}>
            Cởi hết đồ
          </Button>
        </div>

        <div className="min-w-0">
          {/* Các ô đồ */}
          <div className="flex flex-wrap gap-1.5">
            {WARDROBE_SLOTS.map((s) => (
              <button
                key={s.slot}
                type="button"
                onClick={() => setSlot(s.slot)}
                className={cn(
                  'cursor-pointer rounded-full px-3 py-1.5 text-xs font-bold transition',
                  slot === s.slot
                    ? 'bg-pink-500 text-white shadow-sm shadow-pink-200'
                    : 'bg-slate-100 text-slate-600 hover:bg-pink-100 hover:text-pink-700',
                )}
              >
                {s.label}
              </button>
            ))}
          </div>

          <div className="mt-3 grid grid-cols-3 gap-2.5 sm:grid-cols-4">
            {items.map((item) => {
              const locked = item.unlockLevel > level;
              const active = draft[slot] === item.id;
              return (
                <button
                  key={item.id}
                  type="button"
                  disabled={locked}
                  onClick={() => toggle(item.id)}
                  title={locked ? `Mở khóa ở cấp ${item.unlockLevel}` : item.name}
                  className={cn(
                    'relative flex flex-col items-center rounded-2xl border p-2 text-center transition',
                    locked
                      ? 'cursor-not-allowed border-slate-200 bg-slate-50'
                      : active
                        ? 'cursor-pointer border-pink-400 bg-pink-50 ring-2 ring-pink-200'
                        : 'cursor-pointer border-slate-200 bg-white hover:border-pink-300 hover:bg-pink-50/50',
                  )}
                >
                  <div className={cn(locked && 'opacity-40 grayscale')}>
                    <CompanionAvatar kind={kind} level={level} outfit={{ [slot]: item.id }} size={64} />
                  </div>
                  <span className="mt-1 line-clamp-2 text-[11px] leading-tight font-semibold text-slate-700">
                    {item.name}
                  </span>
                  {locked ? (
                    <span className="mt-0.5 inline-flex items-center gap-0.5 text-[10px] font-bold text-slate-500">
                      <Lock className="h-3 w-3" /> Cấp {item.unlockLevel}
                    </span>
                  ) : null}
                  {active && (
                    <span className="absolute top-1.5 right-1.5 flex h-5 w-5 items-center justify-center rounded-full bg-pink-500 text-white">
                      <Check className="h-3.5 w-3.5" />
                    </span>
                  )}
                </button>
              );
            })}
          </div>
        </div>
      </div>

      <div className="mt-5 flex justify-end gap-2">
        <Button variant="outline" onClick={onClose}>
          Đóng
        </Button>
        <Button variant="primary" isLoading={save.isPending} onClick={() => void handleSave()}>
          <Shirt className="h-4 w-4" />
          Mặc bộ này
        </Button>
      </div>
    </Modal>
  );
}
