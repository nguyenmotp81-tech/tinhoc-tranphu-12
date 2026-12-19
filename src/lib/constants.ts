import type {
  AssignmentType,
  CognitiveLevel,
  GradeLevel,
  StudyTrack,
  SubmissionStatus,
  TopicTrack,
  UserRole,
} from '@/types/domain';

export const ROLE_LABELS: Record<UserRole, string> = {
  student: 'Học sinh',
  teacher: 'Giáo viên',
  admin: 'Quản trị viên',
};

export const STUDY_TRACK_LABELS: Record<StudyTrack, string> = {
  cs: 'Khoa học máy tính (CS)',
  ict: 'Tin học ứng dụng (ICT)',
};

export const STUDY_TRACK_SHORT: Record<StudyTrack, string> = {
  cs: 'CS',
  ict: 'ICT',
};

export const TOPIC_TRACK_LABELS: Record<TopicTrack, string> = {
  common: 'Phần chung',
  cs: 'Định hướng CS',
  ict: 'Định hướng ICT',
};

/** Thứ tự hiển thị lớp trong thư viện: lớp 12 (trọng tâm thi) trước, rồi kiến thức nền lớp 11, 10. */
export const GRADE_LEVELS: readonly GradeLevel[] = [12, 11, 10];

export const GRADE_LEVEL_LABELS: Record<GradeLevel, string> = {
  12: 'Lớp 12',
  11: 'Lớp 11',
  10: 'Lớp 10',
};

export const GRADE_LEVEL_DESCRIPTIONS: Record<GradeLevel, string> = {
  12: 'Kiến thức trọng tâm của chương trình Tin học 12',
  11: 'Kiến thức nền Tin học 11 (CSDL, kĩ thuật lập trình) cần ôn cho kỳ thi',
  10: 'Kiến thức nền Tin học 10 (lập trình Python) cần ôn cho kỳ thi',
};

/** Chuẩn hóa giá trị grade_level từ DB (smallint) về GradeLevel; giá trị lạ coi như lớp 12. */
export function toGradeLevel(value: number | null | undefined): GradeLevel {
  return value === 10 || value === 11 ? value : 12;
}

export const COGNITIVE_LEVEL_LABELS: Record<CognitiveLevel, string> = {
  biet: 'Nhận biết',
  hieu: 'Thông hiểu',
  van_dung: 'Vận dụng',
};

export const ASSIGNMENT_TYPE_LABELS: Record<AssignmentType, string> = {
  lesson: 'Bài học lý thuyết',
  practice_topic: 'Luyện tập chủ đề',
  exam: 'Đề thi thử',
};

export const SUBMISSION_STATUS_LABELS: Record<SubmissionStatus, string> = {
  pending: 'Chưa bắt đầu',
  in_progress: 'Đang làm',
  completed: 'Đã hoàn thành',
  late: 'Nộp muộn',
};

export const ATTENTION_REASON_LABELS: Record<string, string> = {
  inactive_7d: 'Chưa hoạt động ≥ 7 ngày',
  low_score: 'Điểm TB < 5.0',
  overdue: 'Có nhiệm vụ quá hạn',
};

export const USERNAME_REGEX = /^[a-z0-9._]{3,32}$/;
