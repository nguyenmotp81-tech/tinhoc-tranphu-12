import { Download } from 'lucide-react';
import { useState } from 'react';
import { Link } from 'react-router-dom';
import { ErrorState } from '@/components/common/ErrorState';
import { Badge } from '@/components/ui/Badge';
import { Button } from '@/components/ui/Button';
import { Card, CardContent } from '@/components/ui/Card';
import { Skeleton } from '@/components/ui/Skeleton';
import { formatDateTime, formatScore } from '@/features/exams/examLabels';
import { exportToCsv, getErrorMessage } from '@/lib/utils';
import { useExamResults } from '../hooks/useTeacherExams';
import type { TeacherExam } from '../services/teacherExamService';

export function ExamResultsTab({ exam }: { exam: TeacherExam }) {
  const [classInput, setClassInput] = useState('');
  const [className, setClassName] = useState<string | null>(null);
  const { data, isLoading, error, refetch } = useExamResults(exam.id, className);

  const rows = data?.students ?? [];

  return (
    <div className="space-y-3">
      <div className="flex flex-wrap items-center gap-2">
        <input
          value={classInput}
          onChange={(e) => setClassInput(e.target.value)}
          placeholder="Lọc theo lớp (vd: 12A1)"
          className="rounded-xl border border-slate-300 px-3 py-2 text-sm"
        />
        <Button size="sm" variant="outline" onClick={() => setClassName(classInput.trim() || null)}>
          Lọc
        </Button>
        <Button
          size="sm"
          variant="ghost"
          leftIcon={<Download className="h-4 w-4" />}
          disabled={rows.length === 0}
          onClick={() =>
            exportToCsv(
              `ket-qua-${exam.slug}.csv`,
              ['Họ tên', 'Tên đăng nhập', 'Lớp', 'Được giao', 'Số lần nộp', 'Điểm lần 1', 'Điểm cao nhất', 'Nộp gần nhất'],
              rows.map((r) => [
                r.full_name,
                r.username,
                r.class_name,
                r.assigned ? 'Có' : '',
                r.done_count,
                r.first_score,
                r.best_score,
                formatDateTime(r.last_submitted_at),
              ]),
            )
          }
        >
          Xuất CSV
        </Button>
      </div>

      {isLoading ? (
        <Skeleton className="h-48" />
      ) : error ? (
        <ErrorState message={getErrorMessage(error)} onRetry={() => void refetch()} />
      ) : (
        <>
          <div className="grid gap-3 sm:grid-cols-3">
            <Card>
              <CardContent className="p-3">
                <p className="text-xs text-slate-500">Học sinh liên quan (được giao hoặc đã làm)</p>
                <p className="text-2xl font-extrabold">{data?.summary.student_count ?? 0}</p>
              </CardContent>
            </Card>
            <Card>
              <CardContent className="p-3">
                <p className="text-xs text-slate-500">Đã nộp bài</p>
                <p className="text-2xl font-extrabold">{data?.summary.done_count ?? 0}</p>
              </CardContent>
            </Card>
            <Card>
              <CardContent className="p-3">
                <p className="text-xs text-slate-500">Điểm trung bình lần 1</p>
                <p className="text-2xl font-extrabold">{formatScore(data?.summary.avg_first_score)}</p>
              </CardContent>
            </Card>
          </div>
          <Card>
            <CardContent className="overflow-x-auto p-0">
              <table className="w-full text-left text-sm">
                <thead className="bg-slate-50 text-xs text-slate-500">
                  <tr>
                    <th className="px-3 py-2">Học sinh</th>
                    <th className="px-3 py-2">Lớp</th>
                    <th className="px-3 py-2">Trạng thái</th>
                    <th className="px-3 py-2">Lần 1</th>
                    <th className="px-3 py-2">Cao nhất</th>
                    <th className="px-3 py-2">Nộp gần nhất</th>
                    <th className="px-3 py-2" />
                  </tr>
                </thead>
                <tbody>
                  {rows.length === 0 && (
                    <tr>
                      <td colSpan={7} className="px-3 py-6 text-center text-slate-500">
                        Chưa có học sinh nào được giao hoặc làm đề này.
                      </td>
                    </tr>
                  )}
                  {rows.map((r) => (
                    <tr key={r.student_id} className="border-t border-slate-100">
                      <td className="px-3 py-2">
                        <p className="font-semibold">{r.full_name}</p>
                        <p className="text-xs text-slate-500">{r.username}</p>
                      </td>
                      <td className="px-3 py-2 text-xs">{r.class_name ?? '—'}</td>
                      <td className="px-3 py-2">
                        {r.done_count > 0 ? (
                          <Badge tone={r.assignment_status === 'late' ? 'gold' : 'green'}>
                            Đã nộp {r.done_count} lần{r.assignment_status === 'late' ? ' (trễ hạn)' : ''}
                          </Badge>
                        ) : r.has_in_progress ? (
                          <Badge tone="blue">Đang làm</Badge>
                        ) : (
                          <Badge tone="rose">Chưa làm</Badge>
                        )}
                      </td>
                      <td className="px-3 py-2 font-bold">{formatScore(r.first_score)}</td>
                      <td className="px-3 py-2">{formatScore(r.best_score)}</td>
                      <td className="px-3 py-2 text-xs">{formatDateTime(r.last_submitted_at)}</td>
                      <td className="px-3 py-2 text-right">
                        {r.last_attempt_id && (
                          <Link
                            to={`/exams/result/${r.last_attempt_id}`}
                            className="text-xs font-semibold text-indigo-600 hover:underline"
                          >
                            Xem bài
                          </Link>
                        )}
                      </td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </CardContent>
          </Card>
        </>
      )}
    </div>
  );
}
