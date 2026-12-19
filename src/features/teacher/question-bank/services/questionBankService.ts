import { supabase } from '@/lib/supabase';
import type { Json } from '@/types/database.types';
import type {
  CognitiveLevel,
  QuestionAnswer,
  QuestionKeyRow,
  QuestionOptions,
  QuestionRow,
  QuestionType,
} from '@/types/domain';

export interface BankQuestion extends QuestionRow {
  question_keys: QuestionKeyRow | null;
}

export interface BankFilters {
  topicId: string | null;
  lessonId: string | null;
  cognitiveLevel: CognitiveLevel | null;
  questionType: QuestionType | null;
  status: 'active' | 'archived' | 'draft';
  search: string;
  page: number;
  pageSize: number;
}

export interface BankPage {
  rows: BankQuestion[];
  total: number;
}

/** Danh sách câu hỏi ngân hàng cho giáo viên (RLS: chỉ teacher/admin đọc được question_keys). */
export async function fetchBankQuestions(filters: BankFilters): Promise<BankPage> {
  const from = filters.page * filters.pageSize;
  const to = from + filters.pageSize - 1;

  let query = supabase
    .from('questions')
    .select('*', { count: 'exact' })
    .eq('is_lesson_check', false)
    .order('created_at', { ascending: false })
    .range(from, to);

  if (filters.status === 'archived') query = query.eq('is_archived', true);
  else if (filters.status === 'draft')
    query = query.eq('is_archived', false).eq('is_published', false);
  else query = query.eq('is_archived', false).eq('is_published', true);

  if (filters.topicId) query = query.eq('topic_id', filters.topicId);
  if (filters.lessonId) query = query.eq('lesson_id', filters.lessonId);
  if (filters.cognitiveLevel) query = query.eq('cognitive_level', filters.cognitiveLevel);
  if (filters.questionType) query = query.eq('question_type', filters.questionType);
  const search = filters.search.trim().replace(/[%_,()]/g, ' ');
  if (search) query = query.ilike('content_md', `%${search}%`);

  const { data: questions, error, count } = await query;
  if (error) throw new Error(error.message);

  const ids = (questions ?? []).map((q) => q.id);
  const keyMap = new Map<string, QuestionKeyRow>();
  if (ids.length > 0) {
    const { data: keys, error: kErr } = await supabase
      .from('question_keys')
      .select('*')
      .in('question_id', ids);
    if (kErr) throw new Error(kErr.message);
    for (const k of keys ?? []) keyMap.set(k.question_id, k);
  }

  return {
    rows: (questions ?? []).map((q) => ({ ...q, question_keys: keyMap.get(q.id) ?? null })),
    total: count ?? 0,
  };
}

export interface UpsertQuestionInput {
  id: string | null;
  topicId: string;
  lessonId: string | null;
  questionType: QuestionType;
  cognitiveLevel: CognitiveLevel;
  contentMd: string;
  options: QuestionOptions;
  correctAnswer: QuestionAnswer;
  explanationMd: string;
  isPublished: boolean;
}

/** Thêm/sửa câu hỏi + đáp án trong một giao dịch qua RPC (máy chủ kiểm tra hợp lệ). */
export async function upsertBankQuestion(input: UpsertQuestionInput): Promise<string> {
  const { data, error } = await supabase.rpc('teacher_upsert_question', {
    p_id: input.id,
    p_topic_id: input.topicId,
    p_lesson_id: input.lessonId,
    p_question_type: input.questionType,
    p_cognitive_level: input.cognitiveLevel,
    p_content_md: input.contentMd,
    p_options: input.options as unknown as Json,
    p_correct_answer: input.correctAnswer as unknown as Json,
    p_explanation_md: input.explanationMd,
    p_is_published: input.isPublished,
  });
  if (error) throw new Error(error.message);
  return data;
}

export async function setQuestionArchived(questionId: string, archived: boolean): Promise<void> {
  const { error } = await supabase
    .from('questions')
    .update(archived ? { is_archived: true, is_published: false } : { is_archived: false, is_published: true })
    .eq('id', questionId);
  if (error) throw new Error(error.message);
}

export interface ImportRowPayload {
  row: number;
  topic_code: string;
  lesson_slug: string | null;
  question_type: QuestionType;
  cognitive_level: CognitiveLevel;
  content_md: string;
  options: QuestionOptions;
  correct_answer: QuestionAnswer;
  explanation_md: string;
}

export interface ImportRowResult {
  row: number;
  ok: boolean;
  id?: string;
  message?: string;
}

export async function importBankQuestions(rows: ImportRowPayload[]): Promise<ImportRowResult[]> {
  const { data, error } = await supabase.rpc('teacher_import_questions', {
    p_rows: rows as unknown as Json,
  });
  if (error) throw new Error(error.message);
  return (data ?? []) as unknown as ImportRowResult[];
}
