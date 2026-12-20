/**
 * Kênh phát sự kiện "hoàn thành nội dung" để nhân vật đồng hành hiện ra chúc mừng.
 * Chỉ để hiển thị: XP và kết quả luôn do máy chủ tính, ở đây chỉ nhận lại để khen.
 */
export type CheerEvent =
  | { kind: 'lesson'; xp?: number; score?: number }
  | { kind: 'practice_group'; groupNo: number; correct: number; total: number; stars?: number; xp?: number }
  | { kind: 'exam'; score: number; xp?: number }
  | { kind: 'mission'; xp?: number };

type Listener = (event: CheerEvent) => void;
const listeners = new Set<Listener>();

export function cheer(event: CheerEvent) {
  listeners.forEach((fn) => fn(event));
}

export function onCheer(fn: Listener): () => void {
  listeners.add(fn);
  return () => {
    listeners.delete(fn);
  };
}
