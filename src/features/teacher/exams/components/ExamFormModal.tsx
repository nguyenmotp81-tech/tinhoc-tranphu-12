import { useEffect, useState, type FormEvent } from 'react';
import { Button } from '@/components/ui/Button';
import { Input } from '@/components/ui/Input';
import { Modal } from '@/components/ui/Modal';
import { Select } from '@/components/ui/Select';
import { useToast } from '@/components/ui/useToast';
import { useAuth } from '@/features/auth/hooks/useAuth';
import { EXAM_TYPE_LABELS, EXAM_TYPE_ORDER } from '@/features/exams/examLabels';
import type { ExamType } from '@/features/exams/services/examService';
import { getErrorMessage } from '@/lib/utils';
import { useQueryClient } from '@tanstack/react-query';
import { saveExam, type TeacherExam } from '../services/teacherExamService';

interface ExamFormModalProps {
  open: boolean;
  exam: TeacherExam | null;
  onClose: () => void;
  onSaved?: (examId: string) => void;
}

const SOURCE_HINT: Record<ExamType, string> = {
  official: 'Bắt buộc ghi "Bộ GD&ĐT" và năm thi. Chỉ dùng cho đề thi chính thức có nguồn xác thực.',
  sample: 'Bắt buộc ghi "Bộ GD&ĐT" và năm. Chỉ dùng cho đề tham khảo do Bộ công bố.',
  mock: 'Ghi rõ Sở ra đề, ví dụ: Sở GD&ĐT Hà Nội.',
  topic_test: 'Đề do thầy cô tự biên soạn, ví dụ: Tổ Tin học – Trường THPT Trần Phú.',
};

const DEFAULT_SOURCE: Record<ExamType, string> = {
  official: 'Bộ GD&ĐT',
  sample: 'Bộ GD&ĐT',
  mock: 'Sở GD&ĐT ',
  topic_test: 'Trường THPT Trần Phú',
};

export function ExamFormModal({ open, exam, onClose, onSaved }: ExamFormModalProps) {
  const { user } = useAuth();
  const { toast } = useToast();
  const qc = useQueryClient();
  const [title, setTitle] = useState('');
  const [description, setDescription] = useState('');
  const [examType, setExamType] = useState<ExamType>('topic_test');
  const [year, setYear] = useState('');
  const [source, setSource] = useState(DEFAULT_SOURCE.topic_test);
  const [duration, setDuration] = useState('50');
  const [saving, setSaving] = useState(false);

  useEffect(() => {
    if (!open) return;
    setTitle(exam?.title ?? '');
    setDescription(exam?.description ?? '');
    setExamType(exam?.exam_type ?? 'topic_test');
    setYear(exam?.exam_year ? String(exam.exam_year) : String(new Date().getFullYear()));
    setSource(exam?.source ?? DEFAULT_SOURCE.topic_test);
    setDuration(String(exam?.duration_minutes ?? 50));
  }, [open, exam]);

  const handleSubmit = async (e: FormEvent) => {
    e.preventDefault();
    if (!user) return;
    const yearNum = year.trim() ? Number(year) : null;
    const durationNum = Number(duration);
    if (title.trim().length < 5) {
      toast({ variant: 'error', title: 'Tên đề cần ít nhất 5 ký tự' });
      return;
    }
    if (yearNum !== null && (!Number.isInteger(yearNum) || yearNum < 2018 || yearNum > 2100)) {
      toast({ variant: 'error', title: 'Năm không hợp lệ' });
      return;
    }
    if (!Number.isInteger(durationNum) || durationNum < 5 || durationNum > 180) {
      toast({ variant: 'error', title: 'Thời gian làm bài từ 5 đến 180 phút' });
      return;
    }
    if ((examType === 'official' || examType === 'sample') && !/bộ gd|bộ giáo dục/i.test(source)) {
      toast({
        variant: 'error',
        title: 'Thiếu nguồn xác thực',
        description: 'Đề chính thức hoặc đề tham khảo phải ghi nguồn "Bộ GD&ĐT".',
      });
      return;
    }
    setSaving(true);
    try {
      const id = await saveExam(
        exam?.id ?? null,
        {
          title,
          description,
          exam_type: examType,
          exam_year: yearNum,
          source: source.trim() || DEFAULT_SOURCE[examType],
          duration_minutes: durationNum,
        },
        user.id,
      );
      void qc.invalidateQueries({ queryKey: ['teacher-exams'] });
      void qc.invalidateQueries({ queryKey: ['exam-catalog'] });
      toast({ variant: 'success', title: exam ? 'Đã cập nhật đề thi' : 'Đã tạo đề thi' });
      onSaved?.(id);
      onClose();
    } catch (err) {
      toast({ variant: 'error', title: 'Không lưu được đề thi', description: getErrorMessage(err) });
    } finally {
      setSaving(false);
    }
  };

  return (
    <Modal open={open} onClose={onClose} title={exam ? 'Sửa thông tin đề' : 'Tạo đề thi mới'} maxWidthClass="max-w-xl">
      <form className="space-y-3" onSubmit={(e) => void handleSubmit(e)}>
        <Input label="Tên đề" value={title} onChange={(e) => setTitle(e.target.value)} placeholder="Ví dụ: Đề thi thử lần 1 – Tổ Tin học" />
        <Select
          label="Loại đề"
          value={examType}
          onChange={(e) => {
            const t = e.target.value as ExamType;
            setExamType(t);
            if (!exam) setSource(DEFAULT_SOURCE[t]);
          }}
        >
          {EXAM_TYPE_ORDER.map((t) => (
            <option key={t} value={t}>
              {EXAM_TYPE_LABELS[t]}
            </option>
          ))}
        </Select>
        <div>
          <Input label="Nguồn đề" value={source} onChange={(e) => setSource(e.target.value)} />
          <p className="mt-1 text-xs text-slate-500">{SOURCE_HINT[examType]}</p>
        </div>
        <div className="grid grid-cols-2 gap-3">
          <Input label="Năm" inputMode="numeric" value={year} onChange={(e) => setYear(e.target.value)} />
          <Input label="Thời gian (phút)" inputMode="numeric" value={duration} onChange={(e) => setDuration(e.target.value)} />
        </div>
        <div className="space-y-1.5">
          <label htmlFor="exam-desc" className="block text-sm font-medium text-slate-700">
            Mô tả
          </label>
          <textarea
            id="exam-desc"
            rows={3}
            value={description}
            onChange={(e) => setDescription(e.target.value)}
            className="w-full rounded-xl border border-slate-300 px-3.5 py-2.5 text-sm"
          />
        </div>
        {(examType === 'official' || examType === 'sample') && (
          <p className="rounded-xl bg-rose-50 p-3 text-xs text-rose-800">
            Chỉ chọn loại này khi đề lấy từ văn bản chính thức của Bộ GD&amp;ĐT. Hệ thống sẽ không cho
            xuất bản nếu thiếu nguồn hoặc năm thi.
          </p>
        )}
        <div className="flex justify-end gap-2 pt-2">
          <Button type="button" variant="outline" onClick={onClose}>
            Hủy
          </Button>
          <Button type="submit" isLoading={saving}>
            {exam ? 'Lưu thay đổi' : 'Tạo đề'}
          </Button>
        </div>
      </form>
    </Modal>
  );
}
