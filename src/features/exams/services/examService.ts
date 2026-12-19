import { supabase } from '@/lib/supabase';
import type { Database, Json } from '@/types/database.types';
import type { QuestionAnswer, QuestionType, StudyTrack } from '@/types/domain';

export type ExamType = Database['public']['Enums']['exam_type'];
export type ExamSection = Database['public']['Enums']['exam_section'];
export type AttemptStatus = Database['public']['Enums']['attempt_status'];

export interface ExamCatalogItem {
  id: string;
  slug: string;
  title: string;
  description: string;
  exam_type: ExamType;
  exam_year: number | null;
  source: string;
  duration_minutes: number;
  total_score: number;
  part1_count: number;
  part2_common_count: number;
  part2_cs_count: number;
  part2_ict_count: number;
  my_attempt_count: number;
  my_best_score: number | null;
  my_last_attempt_id: string | null;
  in_progress_attempt_id: string | null;
  assignment: { id: string; title: string; due_at: string | null; status: string } | null;
}

export interface ExamHistoryItem {
  attempt_id: string;
  exam_id: string;
  exam_title: string;
  exam_type: ExamType;
  attempt_number: number;
  chosen_track: StudyTrack;
  status: AttemptStatus;
  score: number | null;
  total_score: number;
  correct_count: number;
  time_spent_sec: number;
  xp_earned: number;
  started_at: string;
  submitted_at: string | null;
}

export interface AttemptQuestion {
  question_id: string;
  section: ExamSection;
  order_index: number;
  points: number;
  question_type: QuestionType;
  content_md: string;
  options: Json;
  selected_answer: QuestionAnswer | null;
}

export interface AttemptPayload {
  attempt: {
    id: string;
    exam_id: string;
    exam_title: string;
    chosen_track: StudyTrack;
    attempt_number: number;
    started_at: string;
    deadline_at: string;
    server_now: string;
  };
  questions: AttemptQuestion[];
}

export interface SubmitResult {
  attempt_id: string;
  status: AttemptStatus;
  score: number;
  correct_count: number;
  time_spent_sec: number;
  xp_earned: number;
}

export interface ReviewQuestion extends AttemptQuestion {
  cognitive_level: string;
  topic_id: string;
  correct_answer: QuestionAnswer;
  explanation_md: string;
  is_correct: boolean;
  score_awarded: number;
}

export interface ReviewPayload {
  attempt: {
    id: string;
    exam_id: string;
    exam_title: string;
    attempt_number: number;
    chosen_track: StudyTrack;
    status: AttemptStatus;
    score: number | null;
    total_score: number;
    correct_count: number;
    time_spent_sec: number;
    xp_earned: number;
    started_at: string;
    submitted_at: string | null;
  };
  questions: ReviewQuestion[];
}

function asNumber(v: unknown): number {
  return typeof v === 'number' ? v : Number(v ?? 0);
}

export async function fetchExamCatalog(): Promise<ExamCatalogItem[]> {
  const { data, error } = await supabase.rpc('get_exam_catalog');
  if (error) throw new Error(error.message);
  return ((data ?? []) as unknown as ExamCatalogItem[]).map((e) => ({
    ...e,
    total_score: asNumber(e.total_score),
    my_best_score: e.my_best_score === null ? null : asNumber(e.my_best_score),
  }));
}

export async function fetchMyExamHistory(): Promise<ExamHistoryItem[]> {
  const { data, error } = await supabase.rpc('get_my_exam_history', { p_limit: 100 });
  if (error) throw new Error(error.message);
  return ((data ?? []) as unknown as ExamHistoryItem[]).map((h) => ({
    ...h,
    score: h.score === null ? null : asNumber(h.score),
    total_score: asNumber(h.total_score),
  }));
}

export async function startExamAttempt(examId: string, track: StudyTrack): Promise<string> {
  const { data, error } = await supabase.rpc('start_exam_attempt', {
    p_exam_id: examId,
    p_chosen_track: track,
  });
  if (error) throw new Error(error.message);
  return data;
}

export async function fetchAttemptQuestions(attemptId: string): Promise<AttemptPayload> {
  const { data, error } = await supabase.rpc('get_exam_attempt_questions', {
    p_attempt_id: attemptId,
  });
  if (error) throw new Error(error.message);
  const payload = data as unknown as AttemptPayload;
  return {
    ...payload,
    questions: payload.questions.map((q) => ({ ...q, points: asNumber(q.points) })),
  };
}

export async function saveExamAnswer(
  attemptId: string,
  questionId: string,
  answer: QuestionAnswer | null,
): Promise<void> {
  const { error } = await supabase.rpc('save_exam_answer', {
    p_attempt_id: attemptId,
    p_question_id: questionId,
    p_selected_answer: answer as unknown as Json,
  });
  if (error) throw new Error(error.message);
}

export async function submitExamAttempt(attemptId: string): Promise<SubmitResult> {
  const { data, error } = await supabase.rpc('submit_exam_attempt', { p_attempt_id: attemptId });
  if (error) throw new Error(error.message);
  const r = data as unknown as SubmitResult;
  return { ...r, score: asNumber(r.score) };
}

export async function fetchAttemptReview(attemptId: string): Promise<ReviewPayload> {
  const { data, error } = await supabase.rpc('get_exam_attempt_review', {
    p_attempt_id: attemptId,
  });
  if (error) throw new Error(error.message);
  const payload = data as unknown as ReviewPayload;
  return {
    attempt: {
      ...payload.attempt,
      score: payload.attempt.score === null ? null : asNumber(payload.attempt.score),
      total_score: asNumber(payload.attempt.total_score),
    },
    questions: payload.questions.map((q) => ({
      ...q,
      points: asNumber(q.points),
      score_awarded: asNumber(q.score_awarded),
    })),
  };
}
