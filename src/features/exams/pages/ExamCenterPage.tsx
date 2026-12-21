import { CalendarClock, ClipboardCheck, History, Search, Trophy } from 'lucide-react';
import { useMemo, useState } from 'react';
import { Link } from 'react-router-dom';
import { EmptyState } from '@/components/common/EmptyState';
import { ErrorState } from '@/components/common/ErrorState';
import { Badge } from '@/components/ui/Badge';
import { Button } from '@/components/ui/Button';
import { Card, CardContent } from '@/components/ui/Card';
import { Skeleton } from '@/components/ui/Skeleton';
import { getErrorMessage } from '@/lib/utils';
import { ExamInfoModal } from '../components/ExamInfoModal';
import {
  ATTEMPT_STATUS_LABELS,
  EXAM_TYPE_LABELS,
  EXAM_TYPE_ORDER,
  EXAM_TYPE_SHORT,
  formatDateTime,
  formatDuration,
  formatScore,
} from '../examLabels';
import { useExamCatalog, useMyExamHistory } from '../hooks/useExams';
import type { ExamCatalogItem, ExamType } from '../services/examService';

type Tab = 'all' | ExamType | 'history';

function normalize(text: string): string {
  return text
    .normalize('NFD')
    .replace(/[\u0300-\u036f]/g, '')
    .replace(/đ/gi, 'd')
    .toLowerCase();
}

const TYPE_DOT: Record<ExamType, string> = {
  official: 'bg-rose-500',
  sample: 'bg-indigo-500',
  mock: 'bg-amber-500',
  topic_test: 'bg-emerald-500',
};

/** Sắp xếp trong nhóm: năm mới trước, rồi theo tên gọn. */
function compareExams(a: ExamCatalogItem, b: ExamCatalogItem): number {
  const ya = a.exam_year ?? 0;
  const yb = b.exam_year ?? 0;
  if (ya !== yb) return yb - ya;
  return shortName(a).localeCompare(shortName(b), 'vi');
}

/** Tên gọn của đề: nơi ra đề (bỏ tiền tố "Sở GD&ĐT", "Trường"). */
function shortName(e: ExamCatalogItem): string {
  const source = e.source
    .replace(/^Sở\s+GD\s*&\s*ĐT\s+/i, '')
    .replace(/^Trường\s+/i, '')
    .trim();
  if (e.exam_type === 'official') return `TN THPT ${e.exam_year ?? ''}`.trim();
  return source || e.title;
}

/** Các nhãn phụ lấy từ tiêu đề: "Lần 2", "Mã 0525". */
function examTags(e: ExamCatalogItem): string[] {
  const tags: string[] = [];
  const round = /lần\s*(\d+)/i.exec(e.title);
  if (round) tags.push(`Lần ${round[1]}`);
  const code = /mã\s*đề\s*([\w-]+)/i.exec(e.title);
  if (code) tags.push(`Mã ${code[1]}`);
  return tags;
}

function ExamRow({ exam: e, onOpen }: { exam: ExamCatalogItem; onOpen: () => void }) {
  const tags = examTags(e);
  return (
    <div className="flex items-center gap-3 px-4 py-2.5 hover:bg-indigo-50/40">
      <div className="min-w-0 flex-1">
        <p className="truncate text-sm font-bold text-slate-900" title={e.title}>
          {shortName(e)}
          {tags.length > 0 && (
            <span className="font-semibold text-slate-500"> · {tags.join(' · ')}</span>
          )}
        </p>
        <div className="mt-0.5 flex flex-wrap items-center gap-1.5 text-xs text-slate-500">
          <span>{e.duration_minutes} phút</span>
          {e.in_progress_attempt_id ? (
            <Badge tone="gold">Đang làm dở</Badge>
          ) : e.my_attempt_count > 0 ? (
            <Badge tone="green">
              Cao nhất {formatScore(e.my_best_score)} · {e.my_attempt_count} lần
            </Badge>
          ) : (
            <Badge tone="slate">Chưa làm</Badge>
          )}
          {e.assignment && <Badge tone="blue">Được giao</Badge>}
        </div>
      </div>
      <Button size="sm" variant={e.in_progress_attempt_id ? 'gold' : e.my_attempt_count > 0 ? 'outline' : 'primary'} onClick={onOpen}>
        {e.in_progress_attempt_id ? 'Làm tiếp' : e.my_attempt_count > 0 ? 'Làm lại' : 'Làm đề'}
      </Button>
    </div>
  );
}

export function ExamCenterPage() {
  const { data: exams, isLoading, error, refetch } = useExamCatalog();
  const history = useMyExamHistory();
  const [tab, setTab] = useState<Tab>('all');
  const [year, setYear] = useState<string>('all');
  const [search, setSearch] = useState('');
  const [selected, setSelected] = useState<ExamCatalogItem | null>(null);

  const list = useMemo(() => exams ?? [], [exams]);
  const years = useMemo(
    () =>
      [...new Set(list.map((e) => e.exam_year).filter((y): y is number => y !== null))].sort(
        (a, b) => b - a,
      ),
    [list],
  );

  const filtered = list.filter((e) => {
    if (tab !== 'all' && tab !== 'history' && e.exam_type !== tab) return false;
    if (year !== 'all' && String(e.exam_year ?? '') !== year) return false;
    if (search.trim()) {
      const q = normalize(search.trim());
      if (!normalize(`${e.title} ${e.source}`).includes(q)) return false;
    }
    return true;
  });

  const countByType = (t: ExamType) => list.filter((e) => e.exam_type === t).length;
  const pendingAssignments = list.filter(
    (e) => e.assignment && !['completed', 'late'].includes(e.assignment.status),
  );

  return (
    <div className="space-y-6">
      <section className="rounded-3xl bg-gradient-to-br from-rose-700 via-indigo-700 to-blue-900 p-6 text-white shadow-md">
        <div className="flex flex-col justify-between gap-4 md:flex-row md:items-center">
          <div>
            <span className="inline-flex items-center gap-1.5 rounded-full bg-white/15 px-3 py-1 text-xs font-semibold text-amber-300">
              <Trophy className="h-3.5 w-3.5" /> Phòng thi thử chuẩn cấu trúc Bộ GD&amp;ĐT
            </span>
            <h1 className="mt-3 text-2xl font-extrabold sm:text-3xl">Chinh phục đề thi</h1>
            <p className="mt-1 max-w-2xl text-sm text-blue-100">
              Làm đề tốt nghiệp THPT môn Tin học với đồng hồ 50 phút, tự động lưu bài, đánh dấu câu
              cần xem lại, chấm điểm ngay và xem lời giải chi tiết.
            </p>
          </div>
          <div className="grid grid-cols-2 gap-3 text-center">
            <div className="rounded-2xl bg-white/12 px-4 py-3 ring-1 ring-white/20">
              <p className="text-2xl font-extrabold text-amber-300">{list.length}</p>
              <p className="text-xs text-blue-100">Đề đang mở</p>
            </div>
            <div className="rounded-2xl bg-white/12 px-4 py-3 ring-1 ring-white/20">
              <p className="text-2xl font-extrabold text-amber-300">
                {(history.data ?? []).filter((h) => h.status !== 'in_progress').length}
              </p>
              <p className="text-xs text-blue-100">Lượt em đã nộp</p>
            </div>
          </div>
        </div>
      </section>

      {pendingAssignments.length > 0 && (
        <Card className="border-amber-300">
          <CardContent className="flex flex-wrap items-center gap-2 p-3 text-sm">
            <CalendarClock className="h-4 w-4 text-amber-600" />
            <span className="font-semibold text-slate-900">Đề giáo viên giao cho em:</span>
            {pendingAssignments.map((e) => (
              <button
                key={e.id}
                type="button"
                onClick={() => setSelected(e)}
                className="cursor-pointer rounded-lg bg-amber-100 px-2.5 py-1 text-xs font-semibold text-amber-900 hover:bg-amber-200"
              >
                {e.title}
                {e.assignment?.due_at ? ` · hạn ${formatDateTime(e.assignment.due_at)}` : ''}
              </button>
            ))}
          </CardContent>
        </Card>
      )}

      <div className="flex flex-wrap gap-1.5">
        {(
          [
            { key: 'all', label: `Tất cả (${list.length})` },
            ...EXAM_TYPE_ORDER.map((t) => ({ key: t, label: `${EXAM_TYPE_LABELS[t]} (${countByType(t)})` })),
            { key: 'history', label: 'Lịch sử làm đề' },
          ] as { key: Tab; label: string }[]
        ).map((item) => (
          <button
            key={item.key}
            type="button"
            onClick={() => setTab(item.key)}
            className={`cursor-pointer rounded-xl px-3 py-2 text-xs font-semibold transition ${
              tab === item.key
                ? 'bg-indigo-600 text-white'
                : 'bg-white text-slate-600 ring-1 ring-slate-200 hover:bg-indigo-50'
            }`}
          >
            {item.key === 'history' && <History className="mr-1 inline h-3.5 w-3.5" />}
            {item.label}
          </button>
        ))}
      </div>

      {tab === 'history' ? (
        <Card>
          <CardContent className="p-0">
            {history.isLoading ? (
              <Skeleton className="m-4 h-40" />
            ) : history.error ? (
              <ErrorState message={getErrorMessage(history.error)} onRetry={() => void history.refetch()} />
            ) : (history.data ?? []).length === 0 ? (
              <EmptyState
                icon={<History className="h-6 w-6" />}
                title="Em chưa làm đề nào"
                description="Chọn một đề ở các mục bên cạnh để bắt đầu."
              />
            ) : (
              <div className="overflow-x-auto">
                <table className="w-full text-left text-sm">
                  <thead className="bg-slate-50 text-xs text-slate-500">
                    <tr>
                      <th className="px-3 py-2">Đề thi</th>
                      <th className="px-3 py-2">Lần</th>
                      <th className="px-3 py-2">Bắt đầu</th>
                      <th className="px-3 py-2">Thời gian</th>
                      <th className="px-3 py-2">Điểm</th>
                      <th className="px-3 py-2">Trạng thái</th>
                      <th className="px-3 py-2" />
                    </tr>
                  </thead>
                  <tbody>
                    {(history.data ?? []).map((h) => (
                      <tr key={h.attempt_id} className="border-t border-slate-100">
                        <td className="px-3 py-2">
                          <p className="font-semibold text-slate-900">{h.exam_title}</p>
                          <p className="text-xs text-slate-500">{EXAM_TYPE_SHORT[h.exam_type]} · {h.chosen_track.toUpperCase()}</p>
                        </td>
                        <td className="px-3 py-2">{h.attempt_number}</td>
                        <td className="px-3 py-2 text-xs">{formatDateTime(h.started_at)}</td>
                        <td className="px-3 py-2 text-xs">{h.status === 'in_progress' ? '—' : formatDuration(h.time_spent_sec)}</td>
                        <td className="px-3 py-2 font-bold">
                          {h.status === 'in_progress' ? '—' : `${formatScore(h.score)}/${formatScore(h.total_score)}`}
                        </td>
                        <td className="px-3 py-2">
                          <Badge tone={h.status === 'in_progress' ? 'gold' : h.status === 'expired' ? 'slate' : 'green'}>
                            {ATTEMPT_STATUS_LABELS[h.status]}
                          </Badge>
                        </td>
                        <td className="px-3 py-2 text-right">
                          <Link
                            to={h.status === 'in_progress' ? `/exams/attempt/${h.attempt_id}` : `/exams/result/${h.attempt_id}`}
                            className="text-xs font-semibold text-indigo-600 hover:underline"
                          >
                            {h.status === 'in_progress' ? 'Làm tiếp' : 'Xem lời giải'}
                          </Link>
                        </td>
                      </tr>
                    ))}
                  </tbody>
                </table>
              </div>
            )}
          </CardContent>
        </Card>
      ) : (
        <>
          <Card>
            <CardContent className="flex flex-wrap items-center gap-2 p-3">
              <div className="relative min-w-52 flex-1">
                <Search className="absolute left-2.5 top-2.5 h-4 w-4 text-slate-400" />
                <input
                  value={search}
                  onChange={(e) => setSearch(e.target.value)}
                  placeholder="Tìm theo tỉnh, trường hoặc mã đề (vd: Khánh Hòa, Nghi Lộc, 0504)…"
                  className="w-full rounded-lg border border-slate-200 py-2 pl-8 pr-3 text-sm"
                />
              </div>
              <select
                aria-label="Lọc theo năm"
                value={year}
                onChange={(e) => setYear(e.target.value)}
                className="rounded-lg border border-slate-200 bg-white px-3 py-2 text-sm font-semibold text-slate-700"
              >
                <option value="all">Mọi năm</option>
                {years.map((y) => (
                  <option key={y} value={String(y)}>
                    Năm {y}
                  </option>
                ))}
              </select>
            </CardContent>
          </Card>

          {isLoading ? (
            <div className="grid gap-4 md:grid-cols-2">
              <Skeleton className="h-44" />
              <Skeleton className="h-44" />
            </div>
          ) : error ? (
            <ErrorState message={getErrorMessage(error)} onRetry={() => void refetch()} />
          ) : filtered.length === 0 ? (
            <EmptyState
              icon={<ClipboardCheck className="h-6 w-6" />}
              title="Chưa có đề thi trong mục này"
              description="Đề sẽ xuất hiện khi giáo viên tải lên và xuất bản. Em thử chọn mục khác hoặc bỏ bớt bộ lọc."
            />
          ) : (
            <div className="space-y-4">
              {EXAM_TYPE_ORDER.map((type) => {
                const group = filtered.filter((e) => e.exam_type === type).sort(compareExams);
                if (group.length === 0) return null;
                return (
                  <Card key={type}>
                    <CardContent className="p-0">
                      <div className="flex items-center justify-between gap-2 border-b border-slate-100 px-4 py-2.5">
                        <h2 className="flex items-center gap-2 text-sm font-extrabold text-slate-900">
                          <span className={`h-2.5 w-2.5 rounded-full ${TYPE_DOT[type]}`} />
                          {EXAM_TYPE_LABELS[type]}
                        </h2>
                        <span className="text-xs font-semibold text-slate-500">{group.length} đề</span>
                      </div>
                      <ul className="divide-y divide-slate-100">
                        {group.map((e, i) => (
                          <li key={e.id}>
                            {(i === 0 || group[i - 1].exam_year !== e.exam_year) && (
                              <p className="bg-slate-50 px-4 py-1 text-[11px] font-bold uppercase tracking-wide text-slate-500">
                                {e.exam_year ? `Năm ${e.exam_year}` : 'Không rõ năm'}
                              </p>
                            )}
                            <ExamRow exam={e} onOpen={() => setSelected(e)} />
                          </li>
                        ))}
                      </ul>
                    </CardContent>
                  </Card>
                );
              })}
            </div>
          )}
        </>
      )}

      <ExamInfoModal exam={selected} onClose={() => setSelected(null)} />
    </div>
  );
}
