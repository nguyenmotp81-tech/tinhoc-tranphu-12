import type { Database } from './database.types';

export type UserRole = Database['public']['Enums']['user_role'];
export type StudyTrack = Database['public']['Enums']['study_track'];
export type TopicTrack = Database['public']['Enums']['topic_track'];
/** Lớp của chủ đề theo CT GDPT 2018 (cột topics.grade_level, CHECK 10/11/12). */
export type GradeLevel = 10 | 11 | 12;
export type QuestionType = Database['public']['Enums']['question_type'];
export type CognitiveLevel = Database['public']['Enums']['cognitive_level'];
export type AssignmentType = Database['public']['Enums']['assignment_type'];
export type SubmissionStatus = Database['public']['Enums']['submission_status'];

export type Profile = Database['public']['Tables']['profiles']['Row'];
export type LevelInfo = Database['public']['Tables']['levels']['Row'];
export type BadgeRow = Database['public']['Tables']['badges']['Row'];
export type AuditLogRow = Database['public']['Tables']['audit_logs']['Row'];
export type TopicRow = Database['public']['Tables']['topics']['Row'];
export type LessonRow = Database['public']['Tables']['lessons']['Row'];
export type LessonProgressRow = Database['public']['Tables']['lesson_progress']['Row'];
export type LessonNoteRow = Database['public']['Tables']['lesson_notes']['Row'];
export type QuestionRow = Database['public']['Tables']['questions']['Row'];
export type QuestionKeyRow = Database['public']['Tables']['question_keys']['Row'];

export interface LessonAttachment {
  name: string;
  url: string;
  size: number;
  mime_type: string;
}

export interface PracticeSubmitResponse {
  attempt_id: string;
  is_correct: boolean;
  score_ratio: number;
  correct_answer: QuestionAnswer;
  explanation_md: string;
  xp_earned: number;
  topic?: { id: string; code: string; title: string; slug: string } | null;
  lesson?: { id: string; title: string; slug: string } | null;
}

export interface CompleteLessonResponse {
  completed: boolean;
  check_score: number;
  xp_earned: number;
}

export interface McqOption {
  key: 'A' | 'B' | 'C' | 'D';
  text: string;
}

export interface TrueFalseOption {
  key: 'a' | 'b' | 'c' | 'd';
  text: string;
}

export interface McqAnswer {
  answer: 'A' | 'B' | 'C' | 'D';
}

export interface TrueFalseAnswer {
  a?: boolean;
  b?: boolean;
  c?: boolean;
  d?: boolean;
}

export type QuestionOptions = McqOption[] | TrueFalseOption[];
export type QuestionAnswer = McqAnswer | TrueFalseAnswer;

export type DailyMissionItem =
  Database['public']['Functions']['ensure_daily_missions']['Returns'][number];

export type TopicMasteryItem =
  Database['public']['Functions']['get_my_topic_mastery']['Returns'][number];

export type StudentProgressRow =
  Database['public']['Functions']['get_students_progress']['Returns'][number];

export type StudentTopicStatRow =
  Database['public']['Functions']['get_students_topic_stats']['Returns'][number];

export type AdminUserSearchRow =
  Database['public']['Functions']['admin_search_users']['Returns'][number];

export interface StudentsOverview {
  student_count: number;
  active_this_week: number;
  avg_exam_score: number | null;
  assignment_completion_rate: number | null;
  needs_attention_count: number;
  available_classes: string[];
}

export interface ProvisionRowInput {
  username: string;
  full_name: string;
  class_name?: string;
  track?: StudyTrack;
}

export interface ProvisionAccountsPayload {
  role: 'student' | 'teacher';
  initial_password: string;
  rows: ProvisionRowInput[];
}

export interface ProvisionRowResult {
  row: number;
  username: string;
  full_name: string;
  status: 'created' | 'duplicate' | 'invalid' | 'error';
  message: string;
}

export interface ProvisionAccountsResponse {
  created: number;
  duplicate: number;
  invalid: number;
  failed: number;
  results: ProvisionRowResult[];
}

export interface ManageAccountPayload {
  target_user_id: string;
  action: 'reset_password' | 'lock' | 'unlock';
  temporary_password?: string;
}

export interface StudentAssignmentItem {
  id: string;
  title: string;
  description: string;
  assignment_type: AssignmentType;
  target_count: number;
  due_at: string | null;
  target_class_name: string | null;
  status: SubmissionStatus;
  score: number | null;
}
