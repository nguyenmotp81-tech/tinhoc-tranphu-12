import { supabase } from '@/lib/supabase';
import type { Json } from '@/types/database.types';
import type {
  CognitiveLevel,
  QuestionAnswer,
  QuestionKeyRow,
  QuestionOptions,
  QuestionRow,
} from '@/types/domain';
import type { ExamSection, ExamType } from '@/features/exams/services/examService';

export interface TeacherExam {
  id: string;
  title: string;
  slug: string;
  description: string;
  exam_type: ExamType;
  exam_year: number | null;
  source: string;
  duration_minutes: number;
  total_score: number;
  is_published: boolean;
  is_archived: boolean;
  created_at: string;
  counts: Record<ExamSection, number>;
}

export interface ExamItem {
  question_id: string;
  section: ExamSection;
  order_index: number;
  points: number;
  question: QuestionRow;
  key: QuestionKeyRow | null;
}

export interface ExamFormValues {
  title: string;
  description: string;
  exam_type: ExamType;
  exam_year: number | null;
  source: string;
  duration_minutes: number;
}

const EMPTY_COUNTS: Record<ExamSection, number> = {
  part1_mcq: 0,
  part2_common: 0,
  part2_cs: 0,
  part2_ict: 0,
};

function slugify(text: string): string {
  return text
    .normalize('NFD')
    .replace(/[\u0300-\u036f]/g, '')
    .replace(/đ/gi, 'd')
    .toLowerCase()
    .replace(/[^a-z0-9]+/g, '-')
    .replace(/^-+|-+$/g, '')
    .slice(0, 60);
}

export async function fetchTeacherExams(): Promise<TeacherExam[]> {
  const { data: exams, error } = await supabase
    .from('exams')
    .select('*')
    .order('is_archived', { ascending: true })
    .order('created_at', { ascending: false });
  if (error) throw new Error(error.message);

  const ids = (exams ?? []).map((e) => e.id);
  const countMap = new Map<string, Record<ExamSection, number>>();
  if (ids.length > 0) {
    const { data: rows, error: qErr } = await supabase
      .from('exam_questions')
      .select('exam_id, section')
      .in('exam_id', ids);
    if (qErr) throw new Error(qErr.message);
    for (const r of rows ?? []) {
      const c = countMap.get(r.exam_id) ?? { ...EMPTY_COUNTS };
      c[r.section] += 1;
      countMap.set(r.exam_id, c);
    }
  }

  return (exams ?? []).map((e) => ({
    ...e,
    total_score: Number(e.total_score),
    counts: countMap.get(e.id) ?? { ...EMPTY_COUNTS },
  }));
}

export async function saveExam(id: string | null, values: ExamFormValues, userId: string): Promise<string> {
  const payload = {
    title: values.title.trim(),
    description: values.description.trim(),
    exam_type: values.exam_type,
    exam_year: values.exam_year,
    source: values.source.trim(),
    duration_minutes: values.duration_minutes,
  };
  if (id) {
    const { error } = await supabase.from('exams').update(payload).eq('id', id);
    if (error) throw new Error(error.message);
    return id;
  }
  const slug = `${slugify(values.title) || 'de-thi'}-${Date.now().toString(36)}`;
  const { data, error } = await supabase
    .from('exams')
    .insert({ ...payload, slug, total_score: 10, is_published: false, created_by: userId })
    .select('id')
    .single();
  if (error) throw new Error(error.message);
  return data.id;
}

export async function setExamArchived(id: string, archived: boolean): Promise<void> {
  const { error } = await supabase
    .from('exams')
    .update(archived ? { is_archived: true, is_published: false } : { is_archived: false })
    .eq('id', id);
  if (error) throw new Error(error.message);
}

export async function unpublishExam(id: string): Promise<void> {
  const { error } = await supabase.from('exams').update({ is_published: false }).eq('id', id);
  if (error) throw new Error(error.message);
}

export interface PublishResult {
  ok: boolean;
  errors?: { code: string; message: string; section?: string; question_id?: string }[];
}

export async function publishExam(id: string): Promise<PublishResult> {
  const { data, error } = await supabase.rpc('publish_exam', { p_exam_id: id });
  if (error) throw new Error(error.message);
  return data as unknown as PublishResult;
}

export async function fetchExamItems(examId: string): Promise<ExamItem[]> {
  const { data: rows, error } = await supabase
    .from('exam_questions')
    .select('question_id, section, order_index, points')
    .eq('exam_id', examId);
  if (error) throw new Error(error.message);
  const ids = (rows ?? []).map((r) => r.question_id);
  if (ids.length === 0) return [];

  const [{ data: questions, error: qErr }, { data: keys, error: kErr }] = await Promise.all([
    supabase.from('questions').select('*').in('id', ids),
    supabase.from('question_keys').select('*').in('question_id', ids),
  ]);
  if (qErr) throw new Error(qErr.message);
  if (kErr) throw new Error(kErr.message);
  const qMap = new Map((questions ?? []).map((q) => [q.id, q]));
  const kMap = new Map((keys ?? []).map((k) => [k.question_id, k]));
  const sectionOrder: Record<ExamSection, number> = { part1_mcq: 1, part2_common: 2, part2_cs: 3, part2_ict: 4 };

  return (rows ?? [])
    .filter((r) => qMap.has(r.question_id))
    .map((r) => ({
      question_id: r.question_id,
      section: r.section,
      order_index: r.order_index,
      points: Number(r.points),
      question: qMap.get(r.question_id)!,
      key: kMap.get(r.question_id) ?? null,
    }))
    .sort((a, b) => sectionOrder[a.section] - sectionOrder[b.section] || a.order_index - b.order_index);
}

export async function addExamQuestions(
  examId: string,
  items: { question_id: string; section: ExamSection; order_index: number; points: number }[],
): Promise<void> {
  if (items.length === 0) return;
  const { error } = await supabase
    .from('exam_questions')
    .insert(items.map((i) => ({ ...i, exam_id: examId })));
  if (error) {
    if (error.code === '23505') throw new Error('Câu hỏi đã có trong đề hoặc trùng số thứ tự.');
    throw new Error(error.message);
  }
}

export async function removeExamQuestion(examId: string, questionId: string): Promise<void> {
  const { error } = await supabase
    .from('exam_questions')
    .delete()
    .eq('exam_id', examId)
    .eq('question_id', questionId);
  if (error) throw new Error(error.message);
}

export interface ExamImportRow {
  row: number;
  section: ExamSection;
  order_index: number;
  points: number | null;
  topic_code: string;
  lesson_slug: string | null;
  cognitive_level: CognitiveLevel;
  content_md: string;
  options: QuestionOptions;
  correct_answer: QuestionAnswer;
  explanation_md: string;
}

export async function importExamQuestions(
  examId: string,
  rows: ExamImportRow[],
): Promise<{ row: number; ok: boolean; id?: string; message?: string }[]> {
  const { data, error } = await supabase.rpc('teacher_import_exam_questions', {
    p_exam_id: examId,
    p_rows: rows as unknown as Json,
  });
  if (error) throw new Error(error.message);
  return (data ?? []) as unknown as { row: number; ok: boolean; id?: string; message?: string }[];
}

export interface AssignExamInput {
  examId: string;
  title: string;
  description: string;
  dueAt: string | null;
  className: string | null;
  studentIds: string[] | null;
}

export async function assignExam(input: AssignExamInput): Promise<string> {
  const { data, error } = await supabase.rpc('teacher_assign_exam', {
    p_exam_id: input.examId,
    p_title: input.title,
    p_description: input.description,
    p_due_at: input.dueAt,
    p_class_name: input.className,
    p_student_ids: input.studentIds,
  });
  if (error) throw new Error(error.message);
  return data;
}

export interface ExamAssignment {
  id: string;
  title: string;
  target_class_name: string | null;
  due_at: string | null;
  created_at: string;
  is_published: boolean;
  submissions: number;
  completed: number;
}

export async function fetchExamAssignments(examId: string): Promise<ExamAssignment[]> {
  const { data, error } = await supabase
    .from('assignments')
    .select('id, title, target_class_name, due_at, created_at, is_published')
    .eq('assignment_type', 'exam')
    .eq('target_id', examId)
    .order('created_at', { ascending: false });
  if (error) throw new Error(error.message);
  const ids = (data ?? []).map((a) => a.id);
  const subs = new Map<string, { total: number; done: number }>();
  if (ids.length > 0) {
    const { data: rows, error: sErr } = await supabase
      .from('assignment_submissions')
      .select('assignment_id, status')
      .in('assignment_id', ids);
    if (sErr) throw new Error(sErr.message);
    for (const r of rows ?? []) {
      const s = subs.get(r.assignment_id) ?? { total: 0, done: 0 };
      s.total += 1;
      if (r.status === 'completed' || r.status === 'late') s.done += 1;
      subs.set(r.assignment_id, s);
    }
  }
  return (data ?? []).map((a) => ({
    ...a,
    submissions: subs.get(a.id)?.total ?? 0,
    completed: subs.get(a.id)?.done ?? 0,
  }));
}

export async function setAssignmentPublished(id: string, published: boolean): Promise<void> {
  const { error } = await supabase.from('assignments').update({ is_published: published }).eq('id', id);
  if (error) throw new Error(error.message);
}

export interface ExamStudentResult {
  student_id: string;
  full_name: string;
  username: string;
  class_name: string | null;
  assigned: boolean;
  assignment_status: string | null;
  due_at: string | null;
  done_count: number;
  first_score: number | null;
  best_score: number | null;
  last_submitted_at: string | null;
  has_in_progress: boolean;
  last_attempt_id: string | null;
}

export interface ExamResultsPayload {
  summary: { student_count: number; done_count: number; avg_first_score: number | null };
  students: ExamStudentResult[];
}

export async function fetchExamResults(examId: string, className: string | null): Promise<ExamResultsPayload> {
  const { data, error } = await supabase.rpc('get_exam_student_results', {
    p_exam_id: examId,
    p_class_name: className,
  });
  if (error) throw new Error(error.message);
  const payload = data as unknown as ExamResultsPayload;
  return {
    summary: {
      ...payload.summary,
      avg_first_score:
        payload.summary.avg_first_score === null ? null : Number(payload.summary.avg_first_score),
    },
    students: payload.students.map((s) => ({
      ...s,
      first_score: s.first_score === null ? null : Number(s.first_score),
      best_score: s.best_score === null ? null : Number(s.best_score),
    })),
  };
}
