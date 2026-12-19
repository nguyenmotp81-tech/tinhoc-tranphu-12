import { Clock, FileCheck2, PlayCircle, RotateCcw, ShieldCheck } from 'lucide-react';
import { useEffect, useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { Badge } from '@/components/ui/Badge';
import { Button } from '@/components/ui/Button';
import { Modal } from '@/components/ui/Modal';
import { useToast } from '@/components/ui/useToast';
import { useAuth } from '@/features/auth/hooks/useAuth';
import { STUDY_TRACK_LABELS } from '@/lib/constants';
import { getErrorMessage } from '@/lib/utils';
import type { StudyTrack } from '@/types/domain';
import { EXAM_TYPE_LABELS, formatDateTime, formatScore } from '../examLabels';
import { useStartExamAttempt } from '../hooks/useExams';
import type { ExamCatalogItem } from '../services/examService';

interface ExamInfoModalProps {
  exam: ExamCatalogItem | null;
  onClose: () => void;
}

export function ExamInfoModal({ exam, onClose }: ExamInfoModalProps) {
  const { profile } = useAuth();
  const { toast } = useToast();
  const navigate = useNavigate();
  const startMutation = useStartExamAttempt();
  const [track, setTrack] = useState<StudyTrack>(profile?.track ?? 'ict');

  useEffect(() => {
    if (exam) setTrack(profile?.track ?? 'ict');
  }, [exam, profile?.track]);

  if (!exam) return null;

  const hasBranches = exam.part2_cs_count > 0 || exam.part2_ict_count > 0;
  const branchCount = track === 'cs' ? exam.part2_cs_count : exam.part2_ict_count;
  const totalQuestions =
    exam.part1_count + exam.part2_common_count + (hasBranches ? branchCount : 0);

  const handleStart = async () => {
    try {
      const attemptId = await startMutation.mutateAsync({ examId: exam.id, track });
      navigate(`/exams/attempt/${attemptId}`);
    } catch (err) {
      toast({ variant: 'error', title: 'Không thể bắt đầu làm bài', description: getErrorMessage(err) });
    }
  };

  return (
    <Modal open={Boolean(exam)} onClose={onClose} title={exam.title} maxWidthClass="max-w-2xl">
      <div className="space-y-4 text-sm">
        <div className="flex flex-wrap gap-2">
          <Badge tone={exam.exam_type === 'official' ? 'rose' : exam.exam_type === 'sample' ? 'indigo' : 'gold'}>
            {EXAM_TYPE_LABELS[exam.exam_type]}
          </Badge>
          {exam.exam_year && <Badge tone="slate">Năm {exam.exam_year}</Badge>}
          <Badge tone="blue">Nguồn: {exam.source}</Badge>
        </div>

        {exam.description && <p className="text-slate-700">{exam.description}</p>}

        <div className="grid gap-2 sm:grid-cols-3">
          <div className="rounded-xl bg-slate-50 p-3 text-center">
            <Clock className="mx-auto h-5 w-5 text-indigo-600" />
            <p className="mt-1 text-lg font-extrabold">{exam.duration_minutes} phút</p>
            <p className="text-xs text-slate-500">Thời gian làm bài</p>
          </div>
          <div className="rounded-xl bg-slate-50 p-3 text-center">
            <FileCheck2 className="mx-auto h-5 w-5 text-indigo-600" />
            <p className="mt-1 text-lg font-extrabold">{totalQuestions} câu</p>
            <p className="text-xs text-slate-500">Thang điểm {formatScore(exam.total_score)}</p>
          </div>
          <div className="rounded-xl bg-slate-50 p-3 text-center">
            <RotateCcw className="mx-auto h-5 w-5 text-indigo-600" />
            <p className="mt-1 text-lg font-extrabold">{exam.my_attempt_count} lần</p>
            <p className="text-xs text-slate-500">
              Đã làm · cao nhất {formatScore(exam.my_best_score)}
            </p>
          </div>
        </div>

        <table className="w-full text-left text-xs">
          <thead className="text-slate-500">
            <tr>
              <th className="py-1">Phần</th>
              <th className="py-1">Số câu</th>
              <th className="py-1">Cách tính điểm</th>
            </tr>
          </thead>
          <tbody className="text-slate-700">
            <tr className="border-t border-slate-100">
              <td className="py-1.5">Phần I – Trắc nghiệm</td>
              <td>{exam.part1_count}</td>
              <td>Mỗi câu đúng 0,25 điểm</td>
            </tr>
            {exam.part2_common_count > 0 && (
              <tr className="border-t border-slate-100">
                <td className="py-1.5">Phần II – Đúng/Sai (chung)</td>
                <td>{exam.part2_common_count}</td>
                <td rowSpan={hasBranches ? 2 : 1}>
                  Mỗi câu 4 ý: đúng 1 ý 0,1 · 2 ý 0,25 · 3 ý 0,5 · 4 ý 1 điểm
                </td>
              </tr>
            )}
            {hasBranches && (
              <tr className="border-t border-slate-100">
                <td className="py-1.5">Phần II – Đúng/Sai (tự chọn)</td>
                <td>{branchCount}</td>
              </tr>
            )}
          </tbody>
        </table>

        {hasBranches && (
          <div className="space-y-2 rounded-xl border border-indigo-200 bg-indigo-50/60 p-3">
            <p className="text-xs font-bold text-slate-900">Chọn định hướng cho Phần II tự chọn</p>
            <div className="flex flex-wrap gap-2">
              {(['ict', 'cs'] as const).map((t) => (
                <button
                  key={t}
                  type="button"
                  disabled={Boolean(exam.in_progress_attempt_id)}
                  onClick={() => setTrack(t)}
                  className={`cursor-pointer rounded-lg px-3 py-2 text-xs font-semibold transition disabled:cursor-not-allowed disabled:opacity-60 ${
                    track === t
                      ? 'bg-indigo-600 text-white'
                      : 'bg-white text-slate-700 ring-1 ring-slate-200 hover:bg-indigo-50'
                  }`}
                >
                  {STUDY_TRACK_LABELS[t]}
                </button>
              ))}
            </div>
            {exam.in_progress_attempt_id && (
              <p className="text-[11px] text-slate-500">
                Em đang có lượt làm dở nên giữ nguyên định hướng đã chọn trước đó.
              </p>
            )}
          </div>
        )}

        <div className="flex items-start gap-2 rounded-xl bg-amber-50 p-3 text-xs text-amber-900">
          <ShieldCheck className="mt-0.5 h-4 w-4 shrink-0" />
          <ul className="list-disc space-y-0.5 pl-4">
            <li>Đồng hồ đếm ngược tính theo giờ máy chủ, không dừng khi em tắt trang.</li>
            <li>Mỗi lựa chọn được lưu tự động; mất mạng hay tải lại trang vẫn làm tiếp được.</li>
            <li>Có thể đánh dấu câu cần xem lại trước khi nộp.</li>
            <li>Hết giờ hệ thống tự nộp và chấm bằng các đáp án đã lưu.</li>
          </ul>
        </div>

        {exam.assignment && (
          <p className="text-xs text-indigo-700">
            Nhiệm vụ giáo viên giao: <b>{exam.assignment.title}</b>
            {exam.assignment.due_at ? ` · hạn ${formatDateTime(exam.assignment.due_at)}` : ''}
          </p>
        )}

        <div className="flex flex-wrap justify-end gap-2 border-t border-slate-100 pt-3">
          {exam.my_last_attempt_id && (
            <Button
              variant="outline"
              onClick={() => navigate(`/exams/result/${exam.my_last_attempt_id}`)}
            >
              Xem kết quả lần gần nhất
            </Button>
          )}
          <Button
            leftIcon={<PlayCircle className="h-4 w-4" />}
            isLoading={startMutation.isPending}
            onClick={() => void handleStart()}
          >
            {exam.in_progress_attempt_id
              ? 'Làm tiếp bài đang dở'
              : exam.my_attempt_count > 0
                ? 'Làm lại đề này'
                : 'Bắt đầu làm bài'}
          </Button>
        </div>
      </div>
    </Modal>
  );
}
