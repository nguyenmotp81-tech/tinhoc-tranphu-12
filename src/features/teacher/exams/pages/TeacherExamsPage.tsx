import { ClipboardList, Plus } from 'lucide-react';
import { useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { EmptyState } from '@/components/common/EmptyState';
import { ErrorState } from '@/components/common/ErrorState';
import { Badge } from '@/components/ui/Badge';
import { Button } from '@/components/ui/Button';
import { Card, CardContent } from '@/components/ui/Card';
import { Skeleton } from '@/components/ui/Skeleton';
import { EXAM_TYPE_LABELS, EXAM_TYPE_ORDER, EXAM_TYPE_SHORT } from '@/features/exams/examLabels';
import type { ExamType } from '@/features/exams/services/examService';
import { getErrorMessage } from '@/lib/utils';
import { ExamFormModal } from '../components/ExamFormModal';
import { useTeacherExams } from '../hooks/useTeacherExams';

export function TeacherExamsPage() {
  const navigate = useNavigate();
  const { data, isLoading, error, refetch } = useTeacherExams();
  const [type, setType] = useState<ExamType | 'all'>('all');
  const [showArchived, setShowArchived] = useState(false);
  const [creating, setCreating] = useState(false);

  const list = (data ?? []).filter(
    (e) => (type === 'all' || e.exam_type === type) && e.is_archived === showArchived,
  );

  return (
    <div className="space-y-5">
      <div className="flex flex-wrap items-center justify-between gap-3">
        <div>
          <h1 className="text-2xl font-extrabold text-slate-900">Quản lý đề thi</h1>
          <p className="text-sm text-slate-500">
            Tạo đề, nhập câu hỏi và đáp án, tải đề từ Excel/CSV, xuất bản, giao cho lớp hoặc từng học sinh
            và theo dõi kết quả.
          </p>
        </div>
        <Button leftIcon={<Plus className="h-4 w-4" />} onClick={() => setCreating(true)}>
          Tạo đề mới
        </Button>
      </div>

      <div className="flex flex-wrap items-center gap-1.5">
        {(['all', ...EXAM_TYPE_ORDER] as const).map((t) => (
          <button
            key={t}
            type="button"
            onClick={() => setType(t)}
            className={`cursor-pointer rounded-xl px-3 py-2 text-xs font-semibold ${
              type === t ? 'bg-indigo-600 text-white' : 'bg-white text-slate-600 ring-1 ring-slate-200'
            }`}
          >
            {t === 'all' ? 'Tất cả' : EXAM_TYPE_LABELS[t]}
          </button>
        ))}
        <label className="ml-auto flex items-center gap-1.5 text-xs text-slate-600">
          <input type="checkbox" checked={showArchived} onChange={(e) => setShowArchived(e.target.checked)} />
          Xem đề đã lưu trữ
        </label>
      </div>

      {isLoading ? (
        <Skeleton className="h-64" />
      ) : error ? (
        <ErrorState message={getErrorMessage(error)} onRetry={() => void refetch()} />
      ) : list.length === 0 ? (
        <EmptyState
          icon={<ClipboardList className="h-6 w-6" />}
          title="Chưa có đề thi"
          description="Bấm “Tạo đề mới” để bắt đầu."
        />
      ) : (
        <Card>
          <CardContent className="overflow-x-auto p-0">
            <table className="w-full text-left text-sm">
              <thead className="bg-slate-50 text-xs text-slate-500">
                <tr>
                  <th className="px-3 py-2">Đề thi</th>
                  <th className="px-3 py-2">Loại</th>
                  <th className="px-3 py-2">Số câu (P1 / P2 chung / KHMT / THƯD)</th>
                  <th className="px-3 py-2">Trạng thái</th>
                </tr>
              </thead>
              <tbody>
                {list.map((e) => (
                  <tr
                    key={e.id}
                    onClick={() => navigate(`/teacher/exams/${e.id}`)}
                    className="cursor-pointer border-t border-slate-100 hover:bg-indigo-50/50"
                  >
                    <td className="px-3 py-2">
                      <p className="font-semibold text-slate-900">{e.title}</p>
                      <p className="text-xs text-slate-500">
                        {e.source}
                        {e.exam_year ? ` · ${e.exam_year}` : ''} · {e.duration_minutes} phút
                      </p>
                    </td>
                    <td className="px-3 py-2">
                      <Badge tone={e.exam_type === 'official' ? 'rose' : e.exam_type === 'sample' ? 'indigo' : 'gold'}>
                        {EXAM_TYPE_SHORT[e.exam_type]}
                      </Badge>
                    </td>
                    <td className="px-3 py-2 font-mono text-xs">
                      {e.counts.part1_mcq} / {e.counts.part2_common} / {e.counts.part2_cs} / {e.counts.part2_ict}
                    </td>
                    <td className="px-3 py-2">
                      {e.is_archived ? (
                        <Badge tone="slate">Lưu trữ</Badge>
                      ) : e.is_published ? (
                        <Badge tone="green">Đã xuất bản</Badge>
                      ) : (
                        <Badge tone="gold">Bản nháp</Badge>
                      )}
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </CardContent>
        </Card>
      )}

      <ExamFormModal
        open={creating}
        exam={null}
        onClose={() => setCreating(false)}
        onSaved={(id) => navigate(`/teacher/exams/${id}`)}
      />
    </div>
  );
}
