import { Check, Sparkles } from 'lucide-react';
import { useState } from 'react';
import { Button } from '@/components/ui/Button';
import { Modal } from '@/components/ui/Modal';
import { useToast } from '@/components/ui/useToast';
import { cn, getErrorMessage } from '@/lib/utils';
import { useSetCompanion } from '../hooks/useGamification';
import { COMPANION_KINDS, type CompanionKind } from '../services/gamificationService';
import { COMPANION_STAGES, COMPANIONS } from '../companions';
import { CompanionAvatar } from './CompanionAvatar';

interface CompanionPickerModalProps {
  open: boolean;
  current: CompanionKind;
  level: number;
  onClose: () => void;
}

const KINDS: readonly CompanionKind[] = COMPANION_KINDS;

export function CompanionPickerModal({
  open,
  current,
  level,
  onClose,
}: CompanionPickerModalProps) {
  const [selected, setSelected] = useState<CompanionKind>(current);
  const setCompanion = useSetCompanion();
  const { toast } = useToast();

  const stageIdx = Math.min(6, Math.max(1, Math.round(level)));

  const handleSave = async () => {
    try {
      await setCompanion.mutateAsync(selected);
      toast({
        variant: 'success',
        title: `Đã chọn ${COMPANIONS[selected].species} ${COMPANIONS[selected].name}!`,
        description: 'Bạn đồng hành mới sẽ lớn lên cùng em qua từng mốc XP.',
      });
      onClose();
    } catch (err) {
      toast({
        variant: 'error',
        title: 'Không thể đổi nhân vật',
        description: getErrorMessage(err),
      });
    }
  };

  return (
    <Modal
      open={open}
      onClose={onClose}
      title="Chọn nhân vật đồng hành"
      description="Nhân vật của em sẽ tiến hoá ngoại hình theo cấp độ (Cấp 1 đến Cấp 6) khi em tích lũy XP từ hoạt động học tập."
      maxWidthClass="max-w-2xl"
    >
      <div className="space-y-5">
        {/* Chọn 1 trong 12 nhân vật */}
        <div className="grid gap-3 sm:grid-cols-2">
          {KINDS.map((kind) => {
            const info = COMPANIONS[kind];
            const active = selected === kind;
            return (
              <button
                key={kind}
                type="button"
                onClick={() => setSelected(kind)}
                className={cn(
                  'relative flex cursor-pointer items-center gap-3.5 rounded-2xl border p-3.5 text-left transition',
                  active
                    ? 'border-indigo-500 bg-indigo-50/70 ring-2 ring-indigo-200'
                    : 'border-slate-200 bg-white hover:border-indigo-300 hover:bg-slate-50',
                )}
              >
                <div className="flex h-20 w-20 shrink-0 items-center justify-center rounded-2xl bg-slate-50">
                  <CompanionAvatar kind={kind} level={level} size={76} animated={active} />
                </div>
                <div className="min-w-0 flex-1">
                  <div className="flex items-center gap-2">
                    <span className="text-sm font-extrabold text-slate-900">{info.name}</span>
                    <span className="rounded-full bg-slate-100 px-2 py-0.5 text-[11px] font-semibold text-slate-600">
                      {info.species}
                    </span>
                  </div>
                  <p className="mt-1 text-xs leading-relaxed text-slate-600">{info.blurb}</p>
                </div>
                {active && (
                  <span className="absolute top-2.5 right-2.5 flex h-5 w-5 items-center justify-center rounded-full bg-indigo-600 text-white">
                    <Check className="h-3.5 w-3.5" />
                  </span>
                )}
              </button>
            );
          })}
        </div>

        {/* Lộ trình tiến hoá theo 6 cấp độ */}
        <div className="rounded-2xl border border-slate-200/80 bg-slate-50/70 p-4">
          <div className="flex items-center gap-1.5 text-xs font-bold text-indigo-700">
            <Sparkles className="h-3.5 w-3.5" />
            <span>
              Lộ trình tiến hoá của {COMPANIONS[selected].name} (hiện tại: Cấp {stageIdx} —{' '}
              {COMPANION_STAGES[stageIdx - 1]})
            </span>
          </div>
          <div className="mt-3 grid grid-cols-3 gap-2 sm:grid-cols-6">
            {COMPANION_STAGES.map((stageName, idx) => {
              const lv = idx + 1;
              const unlocked = lv <= stageIdx;
              return (
                <div
                  key={stageName}
                  className={cn(
                    'flex flex-col items-center rounded-xl border p-2 text-center',
                    unlocked
                      ? 'border-indigo-200 bg-white'
                      : 'border-slate-200/70 bg-slate-100/60 opacity-60',
                  )}
                >
                  <CompanionAvatar kind={selected} level={lv} size={48} />
                  <span className="mt-1 text-[10px] font-bold text-slate-700">Cấp {lv}</span>
                  <span className="line-clamp-1 text-[10px] text-slate-500">{stageName}</span>
                </div>
              );
            })}
          </div>
        </div>

        <div className="flex justify-end gap-2">
          <Button variant="outline" onClick={onClose}>
            Đóng
          </Button>
          <Button variant="primary" isLoading={setCompanion.isPending} onClick={() => void handleSave()}>
            Chọn {COMPANIONS[selected].name} đồng hành
          </Button>
        </div>
      </div>
    </Modal>
  );
}
