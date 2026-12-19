import { BarChart3, CheckCircle2, ClipboardList, TrendingUp } from 'lucide-react';
import { useState } from 'react';
import {
  Bar,
  BarChart,
  CartesianGrid,
  Cell,
  ComposedChart,
  Legend,
  Line,
  Pie,
  PieChart,
  ResponsiveContainer,
  Tooltip,
  XAxis,
  YAxis,
} from 'recharts';
import { EmptyState } from '@/components/common/EmptyState';
import { Card, CardContent, CardHeader } from '@/components/ui/Card';
import { Select } from '@/components/ui/Select';
import { Skeleton } from '@/components/ui/Skeleton';
import type { StudentTopicStatRow } from '@/types/domain';
import { useExamDistributionStats } from '../../hooks/useTeacherAnalytics';
import type { TeacherAnalytics } from '../../services/teacherAnalyticsService';

interface TeacherAnalyticsChartsProps {
  analytics: TeacherAnalytics | undefined;
  topicStats: StudentTopicStatRow[] | undefined;
  classFilter: string;
  isLoading: boolean;
}

const PIE_COLORS = ['#10b981', '#f43f5e'];

export function TeacherAnalyticsCharts({
  analytics,
  topicStats,
  classFilter,
  isLoading,
}: TeacherAnalyticsChartsProps) {
  const exams = analytics?.exam_comparison ?? [];
  const [selectedExamId, setSelectedExamId] = useState<string>('');
  const activeExamId =
    selectedExamId && exams.some((e) => e.exam_id === selectedExamId)
      ? selectedExamId
      : (exams[0]?.exam_id ?? null);

  const { data: examDist, isLoading: loadingDist } = useExamDistributionStats(
    activeExamId,
    classFilter,
  );

  if (isLoading) {
    return (
      <div className="grid gap-6 lg:grid-cols-12">
        <Skeleton className="h-80 w-full lg:col-span-7" />
        <Skeleton className="h-80 w-full lg:col-span-5" />
        <Skeleton className="h-80 w-full lg:col-span-6" />
        <Skeleton className="h-80 w-full lg:col-span-6" />
      </div>
    );
  }

  const summary = analytics?.summary;
  const totalPractice = summary?.total_practice_attempts ?? 0;
  const totalCorrect = summary?.total_practice_correct ?? 0;
  const totalWrong = summary?.total_practice_wrong ?? 0;
  const accuracyPct =
    totalPractice > 0 ? Math.round((totalCorrect / totalPractice) * 1000) / 10 : 0;

  const pieData = [
    { name: 'Trả lời đúng', value: totalCorrect },
    { name: 'Trả lời sai', value: totalWrong },
  ];

  const topicChartData = (topicStats ?? []).map((t) => ({
    code: t.code,
    title: t.title,
    lessonPct: t.lesson_completion_rate ?? 0,
    practicePct: t.practice_accuracy ?? 0,
    examPct: t.exam_accuracy ?? 0,
  }));

  const weeklyData = (analytics?.weekly_trend ?? []).map((w) => ({
    week: w.week_label,
    practice: w.practice_attempts,
    lessons: w.lessons_completed,
    accuracy: w.practice_accuracy ?? 0,
    xp: w.total_xp,
  }));

  const examCompareData = exams.map((e) => ({
    name: e.title.length > 22 ? `${e.title.slice(0, 22)}…` : e.title,
    fullTitle: e.title,
    avg: e.avg_score ?? 0,
    max: e.max_score ?? 0,
    count: e.submitted_count,
  }));

  return (
    <div className="grid gap-6 lg:grid-cols-12">
      {/* 1. Biểu đồ kết quả theo chủ đề */}
      <Card className="lg:col-span-7">
        <CardHeader>
          <div>
            <h2 className="text-base font-bold text-slate-900">Kết quả theo chủ đề</h2>
            <p className="text-xs text-slate-500">
              So sánh tỷ lệ hoàn thành lý thuyết (%) và tỷ lệ trả lời đúng luyện tập (%)
            </p>
          </div>
          <BarChart3 className="h-5 w-5 text-indigo-600" />
        </CardHeader>
        <CardContent>
          {topicChartData.length === 0 ? (
            <EmptyState
              icon={<BarChart3 className="h-6 w-6" />}
              title="Chưa có dữ liệu chủ đề"
              description="Biểu đồ sẽ hiển thị ngay khi học sinh bắt đầu học bài và luyện tập."
            />
          ) : (
            <div className="h-72 w-full">
              <ResponsiveContainer width="100%" height="100%">
                <BarChart data={topicChartData} margin={{ top: 8, right: 8, left: -16, bottom: 4 }}>
                  <CartesianGrid strokeDasharray="3 3" stroke="#e2e8f0" />
                  <XAxis dataKey="code" tick={{ fontSize: 11, fill: '#475569' }} />
                  <YAxis domain={[0, 100]} unit="%" tick={{ fontSize: 11, fill: '#64748b' }} />
                  <Tooltip
                    formatter={(val, name) => [`${val}%`, name]}
                    labelFormatter={(label) => {
                      const found = topicChartData.find((item) => item.code === label);
                      return found ? `${found.code} — ${found.title}` : String(label);
                    }}
                  />
                  <Legend wrapperStyle={{ fontSize: 12 }} />
                  <Bar
                    dataKey="lessonPct"
                    name="Hoàn thành lý thuyết"
                    fill="#3b82f6"
                    radius={[6, 6, 0, 0]}
                    maxBarSize={24}
                  />
                  <Bar
                    dataKey="practicePct"
                    name="Tỷ lệ đúng luyện tập"
                    fill="#6366f1"
                    radius={[6, 6, 0, 0]}
                    maxBarSize={24}
                  />
                </BarChart>
              </ResponsiveContainer>
            </div>
          )}
        </CardContent>
      </Card>

      {/* 2. Biểu đồ tỷ lệ Đúng và Sai */}
      <Card className="lg:col-span-5">
        <CardHeader>
          <div>
            <h2 className="text-base font-bold text-slate-900">Tỷ lệ Đúng và Sai</h2>
            <p className="text-xs text-slate-500">
              Tổng hợp toàn bộ lượt làm câu hỏi luyện tập thực tế
            </p>
          </div>
          <CheckCircle2 className="h-5 w-5 text-emerald-600" />
        </CardHeader>
        <CardContent>
          {totalPractice === 0 ? (
            <EmptyState
              icon={<CheckCircle2 className="h-6 w-6" />}
              title="Chưa có lượt trả lời câu hỏi"
              description="Số liệu Đúng / Sai sẽ xuất hiện ngay khi học sinh luyện tập."
            />
          ) : (
            <div className="flex flex-col items-center">
              <div className="h-56 w-full">
                <ResponsiveContainer width="100%" height="100%">
                  <PieChart>
                    <Pie
                      data={pieData}
                      dataKey="value"
                      nameKey="name"
                      cx="50%"
                      cy="50%"
                      innerRadius={56}
                      outerRadius={86}
                      paddingAngle={3}
                    >
                      {pieData.map((entry, idx) => (
                        <Cell key={entry.name} fill={PIE_COLORS[idx % PIE_COLORS.length]} />
                      ))}
                    </Pie>
                    <Tooltip formatter={(val) => [`${Number(val).toLocaleString('vi-VN')} lượt`]} />
                    <Legend wrapperStyle={{ fontSize: 12 }} />
                  </PieChart>
                </ResponsiveContainer>
              </div>
              <div className="mt-2 grid w-full grid-cols-3 gap-2 rounded-2xl bg-slate-50 p-3 text-center">
                <div>
                  <p className="text-[11px] font-medium text-slate-500">Tổng lượt</p>
                  <p className="text-base font-extrabold text-slate-900">
                    {totalPractice.toLocaleString('vi-VN')}
                  </p>
                </div>
                <div>
                  <p className="text-[11px] font-medium text-emerald-600">Đúng</p>
                  <p className="text-base font-extrabold text-emerald-700">
                    {totalCorrect.toLocaleString('vi-VN')} ({accuracyPct}%)
                  </p>
                </div>
                <div>
                  <p className="text-[11px] font-medium text-rose-600">Sai</p>
                  <p className="text-base font-extrabold text-rose-600">
                    {totalWrong.toLocaleString('vi-VN')}
                  </p>
                </div>
              </div>
            </div>
          )}
        </CardContent>
      </Card>

      {/* 3. Biểu đồ tiến bộ qua từng tuần */}
      <Card className="lg:col-span-6">
        <CardHeader>
          <div>
            <h2 className="text-base font-bold text-slate-900">Tiến bộ qua từng tuần</h2>
            <p className="text-xs text-slate-500">
              Số câu luyện tập, bài lý thuyết hoàn thành và tỷ lệ đúng trong 8 tuần gần nhất
            </p>
          </div>
          <TrendingUp className="h-5 w-5 text-emerald-600" />
        </CardHeader>
        <CardContent>
          {weeklyData.every((w) => w.practice === 0 && w.lessons === 0 && w.xp === 0) ? (
            <EmptyState
              icon={<TrendingUp className="h-6 w-6" />}
              title="Chưa có dữ liệu hoạt động 8 tuần qua"
              description="Xu hướng tiến bộ theo tuần sẽ cập nhật tự động theo dữ liệu học tập."
            />
          ) : (
            <div className="h-72 w-full">
              <ResponsiveContainer width="100%" height="100%">
                <ComposedChart data={weeklyData} margin={{ top: 8, right: 8, left: -12, bottom: 4 }}>
                  <CartesianGrid strokeDasharray="3 3" stroke="#e2e8f0" />
                  <XAxis dataKey="week" tick={{ fontSize: 11, fill: '#475569' }} />
                  <YAxis yAxisId="left" tick={{ fontSize: 11, fill: '#64748b' }} />
                  <YAxis
                    yAxisId="right"
                    orientation="right"
                    domain={[0, 100]}
                    unit="%"
                    tick={{ fontSize: 11, fill: '#10b981' }}
                  />
                  <Tooltip />
                  <Legend wrapperStyle={{ fontSize: 12 }} />
                  <Bar
                    yAxisId="left"
                    dataKey="practice"
                    name="Câu luyện tập"
                    fill="#6366f1"
                    radius={[5, 5, 0, 0]}
                    maxBarSize={22}
                  />
                  <Bar
                    yAxisId="left"
                    dataKey="lessons"
                    name="Bài lý thuyết xong"
                    fill="#38bdf8"
                    radius={[5, 5, 0, 0]}
                    maxBarSize={22}
                  />
                  <Line
                    yAxisId="right"
                    type="monotone"
                    dataKey="accuracy"
                    name="Tỷ lệ đúng (%)"
                    stroke="#10b981"
                    strokeWidth={2.5}
                    dot={{ r: 3.5 }}
                  />
                </ComposedChart>
              </ResponsiveContainer>
            </div>
          )}
        </CardContent>
      </Card>

      {/* 4. Biểu đồ so sánh các lần thi & phổ điểm từng đề */}
      <Card className="lg:col-span-6">
        <CardHeader className="flex-col items-stretch gap-3 sm:flex-row sm:items-center sm:justify-between">
          <div>
            <h2 className="text-base font-bold text-slate-900">So sánh các lần thi &amp; Phổ điểm</h2>
            <p className="text-xs text-slate-500">
              Điểm quy đổi thang 10 theo lượt làm đầu tiên của học sinh
            </p>
          </div>
          <ClipboardList className="h-5 w-5 shrink-0 text-amber-500" />
        </CardHeader>
        <CardContent className="space-y-4">
          {examCompareData.length === 0 ? (
            <EmptyState
              icon={<ClipboardList className="h-6 w-6" />}
              title="Chưa có học sinh nộp đề thi"
              description="Biểu đồ so sánh giữa các đề thi và phổ điểm 0–10 sẽ hiện khi có bài thi đã nộp."
            />
          ) : (
            <>
              <div className="h-52 w-full">
                <ResponsiveContainer width="100%" height="100%">
                  <BarChart data={examCompareData} margin={{ top: 8, right: 8, left: -18, bottom: 4 }}>
                    <CartesianGrid strokeDasharray="3 3" stroke="#e2e8f0" />
                    <XAxis dataKey="name" tick={{ fontSize: 10, fill: '#475569' }} />
                    <YAxis domain={[0, 10]} tick={{ fontSize: 11, fill: '#64748b' }} />
                    <Tooltip
                      labelFormatter={(label) => {
                        const found = examCompareData.find((item) => item.name === label);
                        return found ? `${found.fullTitle} (${found.count} HS)` : String(label);
                      }}
                    />
                    <Legend wrapperStyle={{ fontSize: 12 }} />
                    <Bar
                      dataKey="avg"
                      name="Điểm TB"
                      fill="#f59e0b"
                      radius={[5, 5, 0, 0]}
                      maxBarSize={26}
                    />
                    <Bar
                      dataKey="max"
                      name="Cao nhất"
                      fill="#10b981"
                      radius={[5, 5, 0, 0]}
                      maxBarSize={26}
                    />
                  </BarChart>
                </ResponsiveContainer>
              </div>

              {/* Phổ điểm chi tiết của 1 đề */}
              <div className="rounded-2xl border border-slate-200/80 bg-slate-50/70 p-3.5">
                <div className="flex flex-col justify-between gap-2 sm:flex-row sm:items-center">
                  <span className="text-xs font-bold text-slate-700">Phổ điểm chi tiết đề:</span>
                  <div className="w-full sm:w-64">
                    <Select
                      value={activeExamId ?? ''}
                      onChange={(e) => setSelectedExamId(e.target.value)}
                    >
                      {exams.map((e) => (
                        <option key={e.exam_id} value={e.exam_id}>
                          {e.title} ({e.submitted_count} HS)
                        </option>
                      ))}
                    </Select>
                  </div>
                </div>

                {loadingDist ? (
                  <Skeleton className="mt-3 h-28 w-full" />
                ) : examDist ? (
                  <div className="mt-3 space-y-2">
                    <div className="flex flex-wrap gap-3 text-xs text-slate-600">
                      <span>
                        TB Phần I:{' '}
                        <strong className="text-indigo-700">
                          {examDist.part1_avg !== null ? `${examDist.part1_avg}đ` : '—'}
                        </strong>
                      </span>
                      <span>
                        TB Phần II:{' '}
                        <strong className="text-amber-700">
                          {examDist.part2_avg !== null ? `${examDist.part2_avg}đ` : '—'}
                        </strong>
                      </span>
                    </div>
                    <div className="h-28 w-full">
                      <ResponsiveContainer width="100%" height="100%">
                        <BarChart
                          data={examDist.distribution}
                          margin={{ top: 4, right: 4, left: -24, bottom: 0 }}
                        >
                          <XAxis dataKey="bucket" tick={{ fontSize: 10, fill: '#475569' }} />
                          <YAxis allowDecimals={false} tick={{ fontSize: 10, fill: '#64748b' }} />
                          <Tooltip formatter={(val) => [`${val} học sinh`, 'Số lượng']} />
                          <Bar dataKey="count" fill="#4f46e5" radius={[4, 4, 0, 0]} maxBarSize={24} />
                        </BarChart>
                      </ResponsiveContainer>
                    </div>
                  </div>
                ) : null}
              </div>
            </>
          )}
        </CardContent>
      </Card>
    </div>
  );
}
