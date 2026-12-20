import { Layers, Search, Star } from 'lucide-react';
import { useMemo, useState } from 'react';
import { EmptyState } from '@/components/common/EmptyState';
import { ErrorState } from '@/components/common/ErrorState';
import { Card, CardContent, CardHeader } from '@/components/ui/Card';
import { Input } from '@/components/ui/Input';
import { Select } from '@/components/ui/Select';
import { Skeleton } from '@/components/ui/Skeleton';
import { formatDateVN } from '@/lib/utils';
import { usePracticeGroupProgress } from '../hooks/usePracticeGroupProgress';

function Stat({ label, value, hint }: { label: string; value: string; hint?: string }) {
  return (
    <div className="rounded-2xl border border-slate-200 bg-white p-4">
      <p className="text-xs font-semibold text-slate-500">{label}</p>
      <p className="mt-1 text-2xl font-extrabold text-slate-900">{value}</p>
      {hint && <p className="mt-0.5 text-xs text-slate-500">{hint}</p>}
    </div>
  );
}

export function PracticeGroupProgressPage() {
  const [classFilter, setClassFilter] = useState('');
  const [search, setSearch] = useState('');
  const { data, isLoading, error, refetch } = usePracticeGroupProgress(classFilter);

  const students = useMemo(() => {
    const list = data?.students ?? [];
    const term = search.trim().toLowerCase();
    if (!term) return list;
    return list.filter(
      (s) => s.full_name.toLowerCase().includes(term) || s.username.toLowerCase().includes(term),
    );
  }, [data, search]);

  const summary = useMemo(() => {
    const list = data?.students ?? [];
    const started = list.filter((s) => s.groups_completed > 0).length;
    const avg = list.length ? list.reduce((sum, s) => sum + s.groups_completed, 0) / list.length : 0;
    const threeStar = list.reduce((sum, s) => sum + s.three_star_groups, 0);
    return { count: list.length, started, avg, threeStar };
  }, [data]);

  const total = data?.total_groups ?? 0;

  return (
    <div className="space-y-5">
      <div>
        <h1 className="text-2xl font-extrabold text-slate-900">Tiến độ luyện đề các tỉnh</h1>
        <p className="mt-1 text-sm text-slate-600">
          Số nhóm câu hỏi mỗi học sinh đã làm hết và số sao đạt được (★ đúng từ 50%, ★★ từ 70%, ★★★ từ 90%).
        </p>
      </div>

      <div className="grid gap-3 sm:grid-cols-2 lg:grid-cols-4">
        <Stat label="Học sinh" value={String(summary.count)} hint={classFilter ? 'trong lớp đã chọn' : 'toàn trường'} />
        <Stat
          label="Đã hoàn thành ít nhất 1 nhóm"
          value={String(summary.started)}
          hint={summary.count ? `${Math.round((summary.started * 100) / summary.count)}% học sinh` : undefined}
        />
        <Stat
          label="Trung bình nhóm đã xong"
          value={summary.avg.toLocaleString('vi-VN', { maximumFractionDigits: 1 })}
          hint={`trên tổng ${total} nhóm`}
        />
        <Stat label="Lượt nhóm đạt 3 sao" value={String(summary.threeStar)} />
      </div>

      <Card>
        <CardHeader>
          <div className="flex flex-wrap items-end justify-between gap-3">
            <div className="relative w-full max-w-xs">
              <Search className="pointer-events-none absolute top-3 left-3 h-4 w-4 text-slate-400" />
              <Input
                value={search}
                onChange={(e) => setSearch(e.target.value)}
                placeholder="Tìm theo họ tên / tên đăng nhập"
                className="pl-9"
              />
            </div>
            <div className="w-56">
              <Select value={classFilter} onChange={(e) => setClassFilter(e.target.value)}>
                <option value="">Tất cả lớp</option>
                {(data?.classes ?? []).map((cls) => (
                  <option key={cls} value={cls}>
                    Lớp {cls}
                  </option>
                ))}
                <option value="__UNSET__">Chưa khai báo lớp</option>
              </Select>
            </div>
          </div>
        </CardHeader>

        <CardContent className="p-0">
          {isLoading ? (
            <div className="space-y-2 p-4">
              {Array.from({ length: 6 }).map((_, i) => (
                <Skeleton key={i} className="h-10 w-full" />
              ))}
            </div>
          ) : error && /could not find the function|PGRST202|does not exist/i.test(error.message) ? (
            <div className="p-4">
              <EmptyState
                icon={<Layers className="h-6 w-6" />}
                title="Tính năng đang chờ kích hoạt"
                description="Phần theo dõi tiến độ luyện đề sẽ hiển thị sau khi cơ sở dữ liệu được cập nhật."
              />
            </div>
          ) : error ? (
            <div className="p-4">
              <ErrorState message={error.message} onRetry={() => void refetch()} />
            </div>
          ) : students.length === 0 ? (
            <div className="p-4">
              <EmptyState
                icon={<Layers className="h-6 w-6" />}
                title="Chưa có học sinh"
                description="Không có học sinh nào khớp bộ lọc hiện tại."
              />
            </div>
          ) : (
            <div className="overflow-x-auto">
              <table className="w-full text-left text-sm">
                <thead className="bg-slate-50 text-xs font-bold text-slate-600 uppercase">
                  <tr>
                    <th className="px-4 py-2.5">Học sinh</th>
                    <th className="px-4 py-2.5">Lớp</th>
                    <th className="px-4 py-2.5">Nhóm đã xong</th>
                    <th className="px-4 py-2.5">Sao</th>
                    <th className="px-4 py-2.5">Theo chủ đề</th>
                    <th className="px-4 py-2.5">Gần nhất</th>
                  </tr>
                </thead>
                <tbody className="divide-y divide-slate-100">
                  {students.map((s) => {
                    const pct = total ? Math.round((s.groups_completed * 100) / total) : 0;
                    return (
                      <tr key={s.student_id} className="align-top">
                        <td className="px-4 py-3">
                          <p className="font-semibold text-slate-900">{s.full_name}</p>
                          <p className="text-xs text-slate-500">{s.username}</p>
                        </td>
                        <td className="px-4 py-3 text-slate-700">{s.class_name ?? '—'}</td>
                        <td className="min-w-40 px-4 py-3">
                          <p className="font-semibold text-slate-800">
                            {s.groups_completed}/{total}
                          </p>
                          <div className="mt-1 h-1.5 w-full rounded-full bg-slate-100">
                            <div className="h-1.5 rounded-full bg-emerald-500" style={{ width: `${pct}%` }} />
                          </div>
                        </td>
                        <td className="px-4 py-3">
                          <span className="inline-flex items-center gap-1 font-semibold text-amber-600">
                            <Star className="h-3.5 w-3.5 fill-amber-400 text-amber-500" />
                            {s.stars}
                          </span>
                          {s.three_star_groups > 0 && (
                            <p className="text-xs text-slate-500">{s.three_star_groups} nhóm 3 sao</p>
                          )}
                        </td>
                        <td className="px-4 py-3">
                          <div className="flex max-w-md flex-wrap gap-1">
                            {(data?.topics ?? [])
                              .filter((tp) => s.topics[tp.topic_id])
                              .map((tp) => {
                                const st = s.topics[tp.topic_id];
                                const full = st.done >= tp.group_count;
                                return (
                                  <span
                                    key={tp.topic_id}
                                    title={`${tp.title}: ${st.done}/${tp.group_count} nhóm, ${st.stars} sao`}
                                    className={`rounded-md px-1.5 py-0.5 text-xs font-medium ${
                                      full ? 'bg-emerald-100 text-emerald-800' : 'bg-indigo-50 text-indigo-800'
                                    }`}
                                  >
                                    {tp.code} {st.done}/{tp.group_count}
                                  </span>
                                );
                              })}
                            {Object.keys(s.topics).length === 0 && (
                              <span className="text-xs text-slate-400">Chưa hoàn thành nhóm nào</span>
                            )}
                          </div>
                        </td>
                        <td className="px-4 py-3 text-xs text-slate-600">{formatDateVN(s.last_completed_at)}</td>
                      </tr>
                    );
                  })}
                </tbody>
              </table>
            </div>
          )}
        </CardContent>
      </Card>
    </div>
  );
}
