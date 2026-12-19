import type {
  AssignmentType,
  CognitiveLevel,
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
