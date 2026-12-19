import { supabase } from '@/lib/supabase';
import type {
  CompleteLessonResponse,
  LessonAttachment,
  LessonNoteRow,
  LessonProgressRow,
  LessonRow,
  PracticeSubmitResponse,
  QuestionAnswer,
  QuestionRow,
  TopicRow,
} from '@/types/domain';

export interface LibraryTopicWithLessons extends TopicRow {
  lessons: Array<
    Pick<
      LessonRow,
      | 'id'
      | 'topic_id'
      | 'title'
      | 'slug'
      | 'summary'
      | 'estimated_minutes'
      | 'xp_reward'
      | 'order_index'
      | 'is_key_lesson'
    > & {
      progress: LessonProgressRow | null;
    }
  >;
}

export interface LessonDetailData {
  topic: TopicRow;
  lesson: LessonRow;
  attachments: LessonAttachment[];
  siblingLessons: Array<
    Pick<LessonRow, 'id' | 'title' | 'slug' | 'order_index' | 'is_key_lesson'> & {
      is_completed: boolean;
    }
  >;
  progress: LessonProgressRow | null;
  note: LessonNoteRow | null;
  checkQuestions: Array<
    QuestionRow & {
      latest_attempt: {
        is_correct: boolean;
        score_ratio: number;
        selected_answer: QuestionAnswer;
      } | null;
    }
  >;
}

export function parseLessonAttachments(raw: unknown): LessonAttachment[] {
  if (!Array.isArray(raw)) return [];
  return raw.filter((item): item is LessonAttachment => {
    if (!item || typeof item !== 'object') return false;
    const candidate = item as Record<string, unknown>;
    return typeof candidate.name === 'string' && typeof candidate.url === 'string';
  });
}

export async function fetchPublishedLibrary(userId: string): Promise<LibraryTopicWithLessons[]> {
  const [
    { data: topics, error: topicsErr },
    { data: lessons, error: lessonsErr },
    { data: progressRows, error: progressErr },
  ] = await Promise.all([
    supabase
      .from('topics')
      .select('*')
      .eq('is_published', true)
      .order('order_index', { ascending: true })
      .order('code', { ascending: true }),
    supabase
      .from('lessons')
      .select(
        'id, topic_id, title, slug, summary, estimated_minutes, xp_reward, order_index, is_key_lesson',
      )
      .eq('is_published', true)
      .order('order_index', { ascending: true }),
    supabase.from('lesson_progress').select('*').eq('user_id', userId),
  ]);

  if (topicsErr) throw new Error(topicsErr.message);
  if (lessonsErr) throw new Error(lessonsErr.message);
  if (progressErr) throw new Error(progressErr.message);

  const progressMap = new Map<string, LessonProgressRow>();
  for (const row of progressRows ?? []) {
    progressMap.set(row.lesson_id, row);
  }

  const lessonsByTopic = new Map<string, LibraryTopicWithLessons['lessons']>();
  for (const lesson of lessons ?? []) {
    const list = lessonsByTopic.get(lesson.topic_id) ?? [];
    list.push({
      ...lesson,
      progress: progressMap.get(lesson.id) ?? null,
    });
    lessonsByTopic.set(lesson.topic_id, list);
  }

  return (topics ?? []).map((topic) => ({
    ...topic,
    lessons: lessonsByTopic.get(topic.id) ?? [],
  }));
}

export async function searchPublishedLessons(keyword: string): Promise<
  Array<{
    id: string;
    title: string;
    slug: string;
    summary: string;
    is_key_lesson: boolean;
    topic_slug: string;
    topic_code: string;
    topic_title: string;
    topic_track: TopicRow['track'];
  }>
> {
  const q = keyword.trim();
  if (q.length < 2) return [];

  const { data, error } = await supabase
    .from('lessons')
    .select(
      'id, title, slug, summary, is_key_lesson, topics!inner(slug, code, title, track, is_published)',
    )
    .eq('is_published', true)
    .eq('topics.is_published', true)
    .or(`title.ilike.%${q}%,summary.ilike.%${q}%,content_md.ilike.%${q}%`)
    .limit(20);

  if (error) throw new Error(error.message);

  return (data ?? []).map((item) => {
    const topic = item.topics as unknown as Pick<
      TopicRow,
      'slug' | 'code' | 'title' | 'track'
    >;
    return {
      id: item.id,
      title: item.title,
      slug: item.slug,
      summary: item.summary,
      is_key_lesson: item.is_key_lesson,
      topic_slug: topic.slug,
      topic_code: topic.code,
      topic_title: topic.title,
      topic_track: topic.track,
    };
  });
}

export async function fetchLessonDetail(
  userId: string,
  topicSlug: string,
  lessonSlug: string,
): Promise<LessonDetailData> {
  const { data: topic, error: topicErr } = await supabase
    .from('topics')
    .select('*')
    .eq('slug', topicSlug)
    .eq('is_published', true)
    .maybeSingle();

  if (topicErr) throw new Error(topicErr.message);
  if (!topic) throw new Error('Không tìm thấy chủ đề bài học.');

  const { data: lesson, error: lessonErr } = await supabase
    .from('lessons')
    .select('*')
    .eq('topic_id', topic.id)
    .eq('slug', lessonSlug)
    .eq('is_published', true)
    .maybeSingle();

  if (lessonErr) throw new Error(lessonErr.message);
  if (!lesson) throw new Error('Không tìm thấy bài học hoặc bài học chưa được xuất bản.');

  const [
    { data: siblings, error: siblingsErr },
    { data: allTopicProgress, error: progressErr },
    { data: note, error: noteErr },
    { data: questions, error: qErr },
  ] = await Promise.all([
    supabase
      .from('lessons')
      .select('id, title, slug, order_index, is_key_lesson')
      .eq('topic_id', topic.id)
      .eq('is_published', true)
      .order('order_index', { ascending: true }),
    supabase.from('lesson_progress').select('*').eq('user_id', userId),
    supabase
      .from('lesson_notes')
      .select('*')
      .eq('user_id', userId)
      .eq('lesson_id', lesson.id)
      .maybeSingle(),
    supabase
      .from('questions')
      .select('*')
      .eq('lesson_id', lesson.id)
      .eq('is_lesson_check', true)
      .eq('is_published', true)
      .eq('is_archived', false)
      .order('created_at', { ascending: true }),
  ]);

  if (siblingsErr) throw new Error(siblingsErr.message);
  if (progressErr) throw new Error(progressErr.message);
  if (noteErr) throw new Error(noteErr.message);
  if (qErr) throw new Error(qErr.message);

  const progressMap = new Map<string, LessonProgressRow>();
  for (const p of allTopicProgress ?? []) {
    progressMap.set(p.lesson_id, p);
  }

  const questionIds = (questions ?? []).map((q) => q.id);
  const latestAttemptMap = new Map<
    string,
    { is_correct: boolean; score_ratio: number; selected_answer: QuestionAnswer }
  >();

  if (questionIds.length > 0) {
    const { data: attempts } = await supabase
      .from('practice_attempts')
      .select('question_id, is_correct, score_ratio, selected_answer, created_at')
      .eq('user_id', userId)
      .in('question_id', questionIds)
      .order('created_at', { ascending: false });

    for (const att of attempts ?? []) {
      if (!latestAttemptMap.has(att.question_id)) {
        latestAttemptMap.set(att.question_id, {
          is_correct: att.is_correct,
          score_ratio: att.score_ratio,
          selected_answer: att.selected_answer as unknown as QuestionAnswer,
        });
      }
    }
  }

  return {
    topic,
    lesson,
    attachments: parseLessonAttachments(lesson.attachments),
    siblingLessons: (siblings ?? []).map((item) => ({
      ...item,
      is_completed: progressMap.get(item.id)?.status === 'completed',
    })),
    progress: progressMap.get(lesson.id) ?? null,
    note: note ?? null,
    checkQuestions: (questions ?? []).map((q) => ({
      ...q,
      latest_attempt: latestAttemptMap.get(q.id) ?? null,
    })),
  };
}

export async function markLessonViewed(lessonId: string): Promise<void> {
  const { error } = await supabase.rpc('mark_lesson_viewed', {
    p_lesson_id: lessonId,
  });
  if (error) throw new Error(error.message);
}

export async function recordLessonStudyTime(
  lessonId: string,
  deltaSeconds: number,
): Promise<number> {
  const { data, error } = await supabase.rpc('record_lesson_study_time', {
    p_lesson_id: lessonId,
    p_delta_seconds: deltaSeconds,
  });
  if (error) throw new Error(error.message);
  return Number(data ?? 0);
}

export async function submitLessonCheckAnswer(
  questionId: string,
  selectedAnswer: QuestionAnswer,
  timeSpentSec = 0,
): Promise<PracticeSubmitResponse> {
  const { data, error } = await supabase.rpc('submit_practice_answer', {
    p_question_id: questionId,
    p_selected_answer: selectedAnswer as unknown as never,
    p_time_spent_sec: timeSpentSec,
  });
  if (error) throw new Error(error.message);
  return data as unknown as PracticeSubmitResponse;
}

export async function completeLesson(lessonId: string): Promise<CompleteLessonResponse> {
  const { data, error } = await supabase.rpc('complete_lesson', {
    p_lesson_id: lessonId,
  });
  if (error) throw new Error(error.message);
  return data as unknown as CompleteLessonResponse;
}

export async function saveLessonNote(
  userId: string,
  lessonId: string,
  content: string,
): Promise<LessonNoteRow> {
  const { data, error } = await supabase
    .from('lesson_notes')
    .upsert(
      { user_id: userId, lesson_id: lessonId, content },
      { onConflict: 'user_id,lesson_id' },
    )
    .select('*')
    .single();

  if (error || !data) {
    throw new Error(error?.message ?? 'Không thể lưu ghi chú cá nhân.');
  }
  return data;
}
