import { History } from 'lucide-react';
import { useMemo } from 'react';
import { Badge } from '@/components/ui/Badge';
import { Card, CardContent } from '@/components/ui/Card';
import { Skeleton } from '@/components/ui/Skeleton';
import { getErrorMessage } from '@/lib/utils';
import type { TopicRow } from '@/types/domain';
import { useMyPracticeHistory } from '../hooks/usePractice';

interface PracticeHistoryPanelProps {
  topics: TopicRow[];
}

const dayFormatter = new Intl.DateTimeFormat('vi-VN', {
  timeZone: 'Asia/Ho_Chi_Minh',
  weekday: 'short',
  day: '2-digit',
  month: '2-digit',
});
const dayKeyFormatter = new Intl.DateTimeFormat('en-CA', { timeZone: 'Asia/Ho_Chi_Minh' });

export function PracticeHistoryPanel({ topics }: PracticeHistoryPanelProps) {
  const { data, isLoading, error } = useMyPracticeHistory();

  const topicById = useMemo(() => new Map(topics.map((t) => [t.id, t])), [topics]);

  const { byDay, byTopic, total, correct } = useMemo(() => {
    const rows = data ?? [];
    const dayMap = new Map<string, { label: string; total: number; correct: number; xp: number }>();
    const topicMap = new Map<string, { total: number; correct: number }>();
    for (const r of rows) {
      const d = new Date(r.created_at);
      const key = dayKeyFormatter.format(d);
      const day = dayMap.get(key) ?? { label: dayFormatter.format(d), total: 0, correct: 0, xp: 0 };
      day.total += 1;
      day.correct += r.is_correct ? 1 : 0;
      day.xp += r.xp_earned;
      dayMap.set(key, day);

      const t = topicMap.get(r.topic_id) ?? { total: 0, correct: 0 };
      t.total += 1;
      t.correct += r.is_correct ? 1 : 0;
      topicMap.set(r.topic_id, t);
    }
    return {
      byDay: [...dayMap.entries()].slice(0, 7),
      byTopic: [...topicMap.entries()].sort((a, b) => b[1].total - a[1].total),
      total: rows.length,
      correct: rows.filter((r) => r.is_correct).length,
    };
  }, [data]);

  return (
    <Card>
      <CardContent className="space-y-3 p-4">
        <h2 className="flex items-center gap-2 text-sm font-extrabold text-slate-900">
          <History className="h-4 w-4 text-indigo-600" />
          Lịch sử luyện tập của em
        </h2>

        {isLoading ? (
          <Skeleton className="h-24 w-full" />
        ) : error ? (
          <p className="text-xs text-rose-600">{getErrorMessage(error)}</p>
        ) : total === 0 ? (
          <p className="text-xs text-slate-500">
            Chưa có lượt làm nào. Kết quả mỗi câu em nộp sẽ được lưu tại đây.
          </p>
        ) : (
          <>
            <p className="text-xs text-slate-600">
              {total} lượt gần nhất · đúng hoàn toàn{' '}
              <b>
                {correct}/{total}
              </b>{' '}
              ({Math.round((correct / total) * 100)}%)
            </p>

            <div className="space-y-1">
              {byDay.map(([key, d]) => (
                <div
                  key={key}
                  className="flex items-center justify-between rounded-lg bg-slate-50 px-2.5 py-1.5 text-xs"
                >
                  <span className="font-semibold text-slate-700">{d.label}</span>
                  <span className="text-slate-600">
                    {d.correct}/{d.total} câu đúng · +{d.xp} XP
                  </span>
                </div>
              ))}
            </div>

            <div className="flex flex-wrap gap-1.5 pt-1">
              {byTopic.map(([topicId, t]) => {
                const pct = Math.round((t.correct / t.total) * 100);
                return (
                  <Badge key={topicId} tone={pct >= 80 ? 'green' : pct >= 50 ? 'gold' : 'rose'}>
                    {topicById.get(topicId)?.code ?? '—'}: {pct}% ({t.total})
                  </Badge>
                );
              })}
            </div>
          </>
        )}
      </CardContent>
    </Card>
  );
}
