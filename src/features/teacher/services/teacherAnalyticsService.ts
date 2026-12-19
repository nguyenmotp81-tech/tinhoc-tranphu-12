import { z } from 'zod';
import { supabase } from '@/lib/supabase';
import type { AssignmentType } from '@/types/domain';

const num = z.coerce.number();
const nullableNum = z.union([z.null(), num]).transform((v) => (v === null ? null : v));

const analyticsSchema = z.object({
  summary: z.object({
    student_count: num,
    active_students_count: num,
    inactive_students_count: num,
    active_this_week: num,
    total_lessons_completed: num,
    total_published_lessons: num,
    total_practice_attempts: num,
    total_practice_correct: num,
    total_practice_wrong: num,
    avg_exam_score: nullableNum,
    assignment_completion_rate: nullableNum,
    available_classes: z.array(z.string()),
  }),
  weekly_trend: z.array(
    z.object({
      week_label: z.string(),
      week_start: z.string(),
      active_students: num,
      lessons_completed: num,
      practice_attempts: num,
      practice_accuracy: nullableNum,
      exams_submitted: num,
      avg_exam_score: nullableNum,
      total_xp: num,
    }),
  ),
  exam_comparison: z.array(
    z.object({
      exam_id: z.string(),
      title: z.string(),
      exam_type: z.enum(['official', 'sample', 'mock', 'topic_test']),
      submitted_count: num,
      avg_score: nullableNum,
      max_score: nullableNum,
      min_score: nullableNum,
      pass_rate: num,
      good_rate: num,
    }),
  ),
  support_groups: z.object({
    not_started: z.array(
      z.object({
        student_id: z.string(),
        full_name: z.string(),
        username: z.string(),
        class_name: z.string().nullable(),
        must_change_password: z.boolean(),
        days_since_created: num,
      }),
    ),
    slow_progress: z.array(
      z.object({
        student_id: z.string(),
        full_name: z.string(),
        username: z.string(),
        class_name: z.string().nullable(),
        lessons_completed: num,
        practice_answered: num,
        avg_exam_score: nullableNum,
        last_active_date: z.string().nullable(),
        reasons: z.array(z.string()),
      }),
    ),
    weak_topics: z.array(
      z.object({
        student_id: z.string(),
        full_name: z.string(),
        username: z.string(),
        class_name: z.string().nullable(),
        topic_id: z.string(),
        topic_code: z.string(),
        topic_title: z.string(),
        attempts: num,
        accuracy: num,
      }),
    ),
    improving: z.array(
      z.object({
        student_id: z.string(),
        full_name: z.string(),
        username: z.string(),
        class_name: z.string().nullable(),
        xp: num,
        level: num,
        week_xp: num,
        xp_delta: num,
        score_delta: nullableNum,
      }),
    ),
  }),
});

export type TeacherAnalytics = z.infer<typeof analyticsSchema>;

const examDistSchema = z.object({
  exam_id: z.string(),
  distribution: z.array(
    z.object({
      bucket: z.string(),
      count: num,
    }),
  ),
  part1_avg: nullableNum,
  part2_avg: nullableNum,
});

export type ExamDistributionStats = z.infer<typeof examDistSchema>;

const topicProgressSchema = z.object({
  topic_id: z.string(),
  code: z.string(),
  title: z.string(),
  track: z.enum(['common', 'cs', 'ict']),
  grade_level: num,
  lessons_completed: num,
  lessons_total: num,
  practice_answered: num,
  practice_accuracy: nullableNum,
  next_lesson: z
    .object({
      id: z.string(),
      title: z.string(),
    })
    .nullable()
    .optional(),
});

const studentDetailSchema = z.object({
  student: z.object({
    id: z.string(),
    username: z.string(),
    full_name: z.string(),
    display_name: z.string(),
    class_name: z.string().nullable(),
    track: z.enum(['cs', 'ict']),
    companion: z.enum(['bit', 'byte', 'pixel', 'code']).catch('bit'),
    xp: num,
    level: num,
    level_title: z.string().nullable(),
    streak_days: num,
    longest_streak: num,
    last_active_date: z.string().nullable(),
    is_active: z.boolean(),
    must_change_password: z.boolean(),
    lessons_completed: num,
    total_published_lessons: num,
    progress_pct: num,
    practice_answered: num,
    practice_correct: num,
    practice_accuracy: nullableNum,
    exams_submitted: num,
    avg_exam_score: nullableNum,
  }),
  topics_completed: z.array(topicProgressSchema),
  topics_incomplete: z.array(topicProgressSchema),
  frequent_wrong_questions: z.array(
    z.object({
      question_id: z.string(),
      topic_id: z.string(),
      topic_code: z.string(),
      topic_title: z.string(),
      question_type: z.enum(['mcq', 'true_false_group']),
      cognitive_level: z.enum(['biet', 'hieu', 'van_dung']),
      content_md: z.string(),
      wrong_count: num,
      total_attempts: num,
      last_wrong_at: z.string().nullable(),
    }),
  ),
  exam_history: z.array(
    z.object({
      attempt_id: z.string(),
      exam_id: z.string(),
      exam_title: z.string(),
      exam_type: z.enum(['official', 'sample', 'mock', 'topic_test']),
      attempt_number: num,
      chosen_track: z.enum(['cs', 'ict']),
      score: nullableNum,
      score10: nullableNum,
      total_score: num,
      correct_count: num,
      time_spent_sec: num,
      status: z.enum(['in_progress', 'submitted', 'expired']),
      submitted_at: z.string().nullable(),
    }),
  ),
  weekly_progress: z.array(
    z.object({
      week_label: z.string(),
      week_start: z.string(),
      lessons_completed: num,
      practice_attempts: num,
      practice_accuracy: nullableNum,
      exams_submitted: num,
      avg_exam_score: nullableNum,
      xp_earned: num,
    }),
  ),
  recent_activity: z.array(
    z.object({
      kind: z.enum(['lesson', 'exam', 'xp']),
      title: z.string(),
      detail: z.string(),
      at: z.string().nullable(),
    }),
  ),
});

export type StudentDetailReport = z.infer<typeof studentDetailSchema>;

const teacherAssignmentSchema = z.object({
  id: z.string(),
  title: z.string(),
  description: z.string(),
  assignment_type: z.enum(['lesson', 'practice_topic', 'exam']),
  target_id: z.string(),
  target_title: z.string().nullable(),
  target_count: num,
  target_class_name: z.string().nullable(),
  due_at: z.string().nullable(),
  is_published: z.boolean(),
  created_at: z.string(),
  assigned_count: num,
  completed_count: num,
  late_count: num,
  in_progress_count: num,
  pending_count: num,
});

export type TeacherAssignmentSummary = z.infer<typeof teacherAssignmentSchema>;

const assignmentDetailSchema = z.object({
  id: z.string(),
  title: z.string(),
  description: z.string(),
  assignment_type: z.enum(['lesson', 'practice_topic', 'exam']),
  target_id: z.string(),
  target_count: num,
  target_class_name: z.string().nullable(),
  due_at: z.string().nullable(),
  is_published: z.boolean(),
  submissions: z.array(
    z.object({
      student_id: z.string(),
      full_name: z.string(),
      username: z.string(),
      class_name: z.string().nullable(),
      status: z.enum(['pending', 'in_progress', 'completed', 'late']),
      score: nullableNum,
      completed_at: z.string().nullable(),
    }),
  ),
});

export type TeacherAssignmentDetail = z.infer<typeof assignmentDetailSchema>;

export interface CreateAssignmentPayload {
  assignmentType: AssignmentType;
  targetId: string;
  title: string;
  description?: string;
  targetCount?: number;
  dueAt?: string | null;
  className?: string | null;
  studentIds?: string[] | null;
}

export async function fetchTeacherAnalytics(classFilter?: string): Promise<TeacherAnalytics> {
  const { data, error } = await supabase.rpc('get_teacher_analytics', {
    p_class_name: classFilter?.trim() || null,
  });
  if (error) throw new Error(error.message);
  return analyticsSchema.parse(data);
}

export async function fetchExamDistributionStats(
  examId: string,
  classFilter?: string,
): Promise<ExamDistributionStats> {
  const { data, error } = await supabase.rpc('get_students_exam_stats', {
    p_exam_id: examId,
    p_class_name: classFilter?.trim() || null,
  });
  if (error) throw new Error(error.message);
  return examDistSchema.parse(data);
}

export async function fetchStudentDetailReport(studentId: string): Promise<StudentDetailReport> {
  const { data, error } = await supabase.rpc('get_student_detail_report', {
    p_student_id: studentId,
  });
  if (error) throw new Error(error.message);
  return studentDetailSchema.parse(data);
}

export async function createTeacherAssignment(payload: CreateAssignmentPayload): Promise<string> {
  const { data, error } = await supabase.rpc('teacher_create_assignment', {
    p_assignment_type: payload.assignmentType,
    p_target_id: payload.targetId,
    p_title: payload.title,
    p_description: payload.description ?? '',
    p_target_count: payload.targetCount ?? 1,
    p_due_at: payload.dueAt ?? null,
    p_class_name: payload.className ?? null,
    p_student_ids: payload.studentIds ?? null,
  });
  if (error) throw new Error(error.message);
  return String(data);
}

export async function fetchTeacherAssignments(
  classFilter?: string,
): Promise<TeacherAssignmentSummary[]> {
  const { data, error } = await supabase.rpc('get_teacher_assignments', {
    p_class_name: classFilter?.trim() || null,
  });
  if (error) throw new Error(error.message);
  return z.array(teacherAssignmentSchema).parse(data);
}

export async function fetchTeacherAssignmentDetail(
  assignmentId: string,
): Promise<TeacherAssignmentDetail> {
  const { data, error } = await supabase.rpc('teacher_get_assignment_detail', {
    p_assignment_id: assignmentId,
  });
  if (error) throw new Error(error.message);
  return assignmentDetailSchema.parse(data);
}

export async function toggleAssignmentPublished(
  assignmentId: string,
  isPublished: boolean,
): Promise<void> {
  const { error } = await supabase
    .from('assignments')
    .update({ is_published: isPublished })
    .eq('id', assignmentId);
  if (error) throw new Error(error.message);
}

export interface AssignableCatalog {
  topics: Array<{ id: string; code: string; title: string; grade_level: number }>;
  lessons: Array<{ id: string; topic_id: string; topic_code: string; title: string }>;
  exams: Array<{ id: string; title: string; exam_type: string }>;
}

export async function fetchAssignableCatalog(): Promise<AssignableCatalog> {
  const [topicsRes, lessonsRes, examsRes] = await Promise.all([
    supabase
      .from('topics')
      .select('id, code, title, grade_level')
      .eq('is_published', true)
      .order('order_index', { ascending: true }),
    supabase
      .from('lessons')
      .select('id, topic_id, title, order_index')
      .eq('is_published', true)
      .order('order_index', { ascending: true }),
    supabase
      .from('exams')
      .select('id, title, exam_type')
      .eq('is_published', true)
      .eq('is_archived', false)
      .order('created_at', { ascending: false }),
  ]);

  if (topicsRes.error) throw new Error(topicsRes.error.message);
  if (lessonsRes.error) throw new Error(lessonsRes.error.message);
  if (examsRes.error) throw new Error(examsRes.error.message);

  const topicCodeMap = new Map<string, string>();
  for (const t of topicsRes.data ?? []) {
    topicCodeMap.set(t.id, t.code);
  }

  return {
    topics: topicsRes.data ?? [],
    lessons: (lessonsRes.data ?? [])
      .filter((l) => topicCodeMap.has(l.topic_id))
      .map((l) => ({
        id: l.id,
        topic_id: l.topic_id,
        topic_code: topicCodeMap.get(l.topic_id) ?? '',
        title: l.title,
      })),
    exams: examsRes.data ?? [],
  };
}
