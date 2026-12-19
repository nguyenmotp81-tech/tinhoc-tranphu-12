import { useEffect, useRef, useState } from 'react';
import type { StudentHome } from '../services/gamificationService';

interface Seen {
  level: number;
  badges: string[];
}

export type Milestone =
  | { kind: 'level'; level: number; title: string }
  | { kind: 'badge'; code: string; name: string; description: string; icon: string; xp: number };

/**
 * So sánh cấp độ / huy hiệu hiện tại (từ máy chủ) với lần xem trước (lưu trên máy)
 * để biết khi nào cần hiện hiệu ứng chúc mừng. Chỉ phục vụ hiển thị: XP, cấp độ,
 * huy hiệu luôn do máy chủ tính.
 */
export function useMilestones(userId: string | undefined, home: StudentHome | undefined) {
  const [queue, setQueue] = useState<Milestone[]>([]);
  const lastHome = useRef<StudentHome | undefined>(undefined);

  useEffect(() => {
    if (!userId || !home || lastHome.current === home) return;
    lastHome.current = home;
    const key = `tinhoc-milestones:${userId}`;
    const earned = home.badges.filter((b) => b.earned_at).map((b) => b.code);
    let seen: Seen | null = null;
    try {
      seen = JSON.parse(localStorage.getItem(key) ?? 'null') as Seen | null;
    } catch {
      seen = null;
    }
    localStorage.setItem(key, JSON.stringify({ level: home.level, badges: earned } satisfies Seen));
    if (!seen) return; // lần đầu mở: chỉ ghi nhớ, không chúc mừng thành tích cũ

    const next: Milestone[] = [];
    if (home.level > seen.level) {
      next.push({ kind: 'level', level: home.level, title: home.level_title ?? `Cấp ${home.level}` });
    }
    for (const b of home.badges) {
      if (b.earned_at && !seen.badges.includes(b.code)) {
        next.push({ kind: 'badge', code: b.code, name: b.name, description: b.description, icon: b.icon, xp: b.xp_bonus });
      }
    }
    if (next.length) setQueue((q) => [...q, ...next]);
  }, [userId, home]);

  return {
    current: queue[0] ?? null,
    dismiss: () => setQueue((q) => q.slice(1)),
  };
}
