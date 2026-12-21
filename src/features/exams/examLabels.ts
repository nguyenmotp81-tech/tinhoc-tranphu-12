import type { AttemptStatus, ExamSection, ExamType } from './services/examService';

/** Phân loại hiển thị của khu vực Chinh phục đề thi. */
export const EXAM_TYPE_LABELS: Record<ExamType, string> = {
  official: 'Đề thi TN THPT chính thức',
  sample: 'Đề tham khảo của Bộ GD&ĐT',
  mock: 'Đề thi thử các tỉnh/trường',
  topic_test: 'Đề giáo viên biên soạn',
};

export const EXAM_TYPE_SHORT: Record<ExamType, string> = {
  official: 'Chính thức',
  sample: 'Tham khảo Bộ',
  mock: 'Thi thử',
  topic_test: 'Giáo viên biên soạn',
};

export const EXAM_TYPE_ORDER: readonly ExamType[] = ['official', 'sample', 'mock', 'topic_test'];

export const EXAM_SECTION_LABELS: Record<ExamSection, string> = {
  part1_mcq: 'Phần I – Trắc nghiệm nhiều lựa chọn',
  part2_common: 'Phần II – Đúng/Sai (phần chung)',
  part2_cs: 'Phần II – Đúng/Sai (Khoa học máy tính)',
  part2_ict: 'Phần II – Đúng/Sai (Tin học ứng dụng)',
};

export const EXAM_SECTION_SHORT: Record<ExamSection, string> = {
  part1_mcq: 'Phần I',
  part2_common: 'Phần II chung',
  part2_cs: 'Phần II KHMT',
  part2_ict: 'Phần II THƯD',
};

export const ATTEMPT_STATUS_LABELS: Record<AttemptStatus, string> = {
  in_progress: 'Đang làm',
  submitted: 'Đã nộp',
  expired: 'Hết giờ (tự nộp)',
};

export function formatDuration(totalSec: number): string {
  const s = Math.max(0, Math.floor(totalSec));
  const h = Math.floor(s / 3600);
  const m = Math.floor((s % 3600) / 60);
  const sec = s % 60;
  const mm = String(m).padStart(2, '0');
  const ss = String(sec).padStart(2, '0');
  return h > 0 ? `${h}:${mm}:${ss}` : `${mm}:${ss}`;
}

export function formatScore(value: number | null | undefined): string {
  if (value === null || value === undefined) return '—';
  return value.toLocaleString('vi-VN', { minimumFractionDigits: 2, maximumFractionDigits: 2 });
}

const dateTimeFormatter = new Intl.DateTimeFormat('vi-VN', {
  timeZone: 'Asia/Ho_Chi_Minh',
  hour: '2-digit',
  minute: '2-digit',
  day: '2-digit',
  month: '2-digit',
  year: 'numeric',
});

export function formatDateTime(iso: string | null | undefined): string {
  return iso ? dateTimeFormatter.format(new Date(iso)) : '—';
}
