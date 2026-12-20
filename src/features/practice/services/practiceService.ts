import { supabase } from '@/lib/supabase';
import type { Json } from '@/types/database.types';
import type {
  CognitiveLevel,
  PracticeSubmitResponse,
  QuestionAnswer,
  QuestionType,
  TopicRow,
  TopicTrack,
} from '@/types/domain';

export type PracticeMode = 'random' | 'unanswered' | 'wrong_only';
export type CodeLanguageFilter = 'any' | 'html' | 'css' | 'python' | 'sql';

export interface PracticeQuestionItem {
  id: string;
  topic_id: string;
  lesson_id: string | null;
  question_type: QuestionType;
  cognitive_level: CognitiveLevel;
  track: TopicTrack;
  content_md: string;
  options: Json;
}

export interface PracticeFilterParams {
  topicId?: string | null;
  track?: TopicTrack | null;
  cognitiveLevel?: CognitiveLevel | null;
  questionType?: QuestionType | null;
  mode?: PracticeMode;
  limit?: number;
  codeLanguage?: CodeLanguageFilter | null;
}

export async function fetchPracticeQuestions(
  params: PracticeFilterParams,
): Promise<PracticeQuestionItem[]> {
  const { data, error } = await supabase.rpc('get_practice_questions', {
    p_topic_id: params.topicId ?? null,
    p_track: params.track ?? null,
    p_cognitive_level: params.cognitiveLevel ?? null,
    p_question_type: params.questionType ?? null,
    p_mode: params.mode ?? 'random',
    p_limit: params.limit ?? 50,
    p_code_language: params.codeLanguage ?? null,
  });

  if (error) throw new Error(error.message);
  return data ?? [];
}

/** Một nhóm luyện đề các tỉnh (~25–30 câu) của chủ đề, kèm tiến độ của học sinh. */
export interface PracticeGroupSummary {
  group_no: number;
  question_count: number;
  biet_count: number;
  hieu_count: number;
  van_dung_count: number;
  answered_count: number;
  correct_count: number;
  /** Sao của lượt hoàn thành gần nhất (null = nhóm chưa hoàn thành) */
  stars: number | null;
  /** Sao cao nhất từng đạt (dùng để hiển thị & tính thưởng) */
  best_stars: number | null;
  completed_at: string | null;
}

export async function fetchPracticeGroups(topicId: string): Promise<PracticeGroupSummary[]> {
  const { data, error } = await supabase.rpc('get_practice_groups', {
    p_topic_id: topicId,
  });
  if (error) throw new Error(error.message);
  return data ?? [];
}

export async function fetchPracticeGroupQuestions(
  topicId: string,
  groupNo: number,
): Promise<PracticeQuestionItem[]> {
  const { data, error } = await supabase.rpc('get_practice_group_questions', {
    p_topic_id: topicId,
    p_group_no: groupNo,
  });
  if (error) throw new Error(error.message);
  return data ?? [];
}

export async function fetchPublishedTopics(): Promise<TopicRow[]> {
  const { data, error } = await supabase
    .from('topics')
    .select('*')
    .eq('is_published', true)
    .order('order_index', { ascending: true })
    .order('code', { ascending: true });

  if (error) throw new Error(error.message);
  return data ?? [];
}

export async function fetchTopicQuestionCounts(): Promise<Record<string, number>> {
  const { data, error } = await supabase
    .from('questions')
    .select('topic_id')
    .eq('is_published', true)
    .eq('is_archived', false);

  if (error) throw new Error(error.message);

  const counts: Record<string, number> = {};
  for (const row of data ?? []) {
    counts[row.topic_id] = (counts[row.topic_id] ?? 0) + 1;
  }
  return counts;
}

export async function submitPracticeQuestionAnswer(
  questionId: string,
  selectedAnswer: QuestionAnswer,
  timeSpentSec = 0,
): Promise<PracticeSubmitResponse> {
  const { data, error } = await supabase.rpc('submit_practice_answer', {
    p_question_id: questionId,
    p_selected_answer: selectedAnswer as unknown as Json,
    p_time_spent_sec: Math.max(0, Math.round(timeSpentSec)),
  });

  if (error) throw new Error(error.message);
  return data as unknown as PracticeSubmitResponse;
}

export interface PracticeHistoryItem {
  id: string;
  question_id: string;
  topic_id: string;
  is_correct: boolean;
  score_ratio: number;
  xp_earned: number;
  time_spent_sec: number;
  created_at: string;
}

/** Lịch sử luyện tập của chính học sinh (RLS + lọc user_id). */
export async function fetchMyPracticeHistory(
  userId: string,
  limit = 200,
): Promise<PracticeHistoryItem[]> {
  const { data, error } = await supabase
    .from('practice_attempts')
    .select(
      'id, question_id, topic_id, is_correct, score_ratio, xp_earned, time_spent_sec, created_at',
    )
    .eq('user_id', userId)
    .order('created_at', { ascending: false })
    .limit(limit);

  if (error) throw new Error(error.message);
  return (data ?? []).map((row) => ({
    ...row,
    score_ratio: Number(row.score_ratio),
  }));
}
