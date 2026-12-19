import { slugifyVietnamese } from '@/lib/markdown';
import { supabase } from '@/lib/supabase';
import type { Database, Json } from '@/types/database.types';
import type {
  CognitiveLevel,
  GradeLevel,
  LessonAttachment,
  LessonRow,
  QuestionAnswer,
  QuestionKeyRow,
  QuestionOptions,
  QuestionRow,
  QuestionType,
  TopicRow,
  TopicTrack,
} from '@/types/domain';

export interface CmsTopicWithLessons extends TopicRow {
  lessons: LessonRow[];
}

export interface CmsLessonCheckQuestion extends QuestionRow {
  question_keys: QuestionKeyRow | null;
}

export async function fetchAllTopicsWithLessons(): Promise<CmsTopicWithLessons[]> {
  const [{ data: topics, error: tErr }, { data: lessons, error: lErr }] = await Promise.all([
    supabase
      .from('topics')
      .select('*')
      .order('order_index', { ascending: true })
      .order('code', { ascending: true }),
    supabase
      .from('lessons')
      .select('*')
      .order('order_index', { ascending: true })
      .order('created_at', { ascending: true }),
  ]);

  if (tErr) throw new Error(tErr.message);
  if (lErr) throw new Error(lErr.message);

  const byTopic = new Map<string, LessonRow[]>();
  for (const l of lessons ?? []) {
    const arr = byTopic.get(l.topic_id) ?? [];
    arr.push(l);
    byTopic.set(l.topic_id, arr);
  }

  return (topics ?? []).map((t) => ({
    ...t,
    lessons: byTopic.get(t.id) ?? [],
  }));
}

export async function createTopic(input: {
  code: string;
  title: string;
  description: string;
  track: TopicTrack;
  grade_level: GradeLevel;
  order_index: number;
  is_published: boolean;
  created_by: string;
}): Promise<TopicRow> {
  const slug =
    slugifyVietnamese(`${input.code}-${input.title}`).slice(0, 80) ||
    `chu-de-${Date.now()}`;

  const { data, error } = await supabase
    .from('topics')
    .insert({
      code: input.code.trim().toUpperCase(),
      title: input.title.trim(),
      slug,
      description: input.description.trim(),
      track: input.track,
      grade_level: input.grade_level,
      order_index: input.order_index,
      is_published: input.is_published,
      created_by: input.created_by,
    })
    .select('*')
    .single();

  if (error || !data) throw new Error(error?.message ?? 'Không thể tạo chủ đề.');
  return data;
}

export async function updateTopic(
  topicId: string,
  updates: Partial<{
    code: string;
    title: string;
    description: string;
    track: TopicTrack;
    grade_level: GradeLevel;
    order_index: number;
    is_published: boolean;
  }>,
): Promise<TopicRow> {
  const { data, error } = await supabase
    .from('topics')
    .update(updates)
    .eq('id', topicId)
    .select('*')
    .single();

  if (error || !data) throw new Error(error?.message ?? 'Không thể cập nhật chủ đề.');
  return data;
}

export async function deleteTopic(topicId: string): Promise<void> {
  const { error } = await supabase.from('topics').delete().eq('id', topicId);
  if (error) {
    throw new Error(
      error.code === '23503'
        ? 'Không thể xóa chủ đề đang có câu hỏi hoặc lịch sử học tập liên kết.'
        : error.message,
    );
  }
}

export async function createLesson(input: {
  topic_id: string;
  title: string;
  summary: string;
  content_md: string;
  estimated_minutes: number;
  xp_reward: number;
  order_index: number;
  is_published: boolean;
  is_key_lesson: boolean;
  attachments: LessonAttachment[];
  created_by: string;
}): Promise<LessonRow> {
  const baseSlug = slugifyVietnamese(input.title).slice(0, 70) || 'bai-hoc';
  const slug = `${baseSlug}-${Date.now().toString(36).slice(-4)}`;

  const { data, error } = await supabase
    .from('lessons')
    .insert({
      topic_id: input.topic_id,
      title: input.title.trim(),
      slug,
      summary: input.summary.trim(),
      content_md: input.content_md,
      estimated_minutes: input.estimated_minutes,
      xp_reward: input.xp_reward,
      order_index: input.order_index,
      is_published: input.is_published,
      is_key_lesson: input.is_key_lesson,
      attachments: input.attachments as unknown as never,
      created_by: input.created_by,
    })
    .select('*')
    .single();

  if (error || !data) throw new Error(error?.message ?? 'Không thể tạo bài học.');
  return data;
}

export async function updateLesson(
  lessonId: string,
  updates: Partial<{
    title: string;
    summary: string;
    content_md: string;
    estimated_minutes: number;
    xp_reward: number;
    order_index: number;
    is_published: boolean;
    is_key_lesson: boolean;
    attachments: LessonAttachment[];
  }>,
): Promise<LessonRow> {
  const { attachments, ...rest } = updates;
  const payload: Database['public']['Tables']['lessons']['Update'] = {
    ...rest,
    ...(attachments !== undefined ? { attachments: attachments as unknown as Json } : {}),
  };

  const { data, error } = await supabase
    .from('lessons')
    .update(payload)
    .eq('id', lessonId)
    .select('*')
    .single();

  if (error || !data) throw new Error(error?.message ?? 'Không thể cập nhật bài học.');
  return data;
}

export async function deleteLesson(lessonId: string): Promise<void> {
  const { error } = await supabase.from('lessons').delete().eq('id', lessonId);
  if (error) throw new Error(error.message);
}

export async function swapLessonOrders(
  first: { id: string; order_index: number },
  second: { id: string; order_index: number },
): Promise<void> {
  const [res1, res2] = await Promise.all([
    supabase.from('lessons').update({ order_index: second.order_index }).eq('id', first.id),
    supabase.from('lessons').update({ order_index: first.order_index }).eq('id', second.id),
  ]);
  if (res1.error) throw new Error(res1.error.message);
  if (res2.error) throw new Error(res2.error.message);
}

const ALLOWED_MEDIA_TYPES = new Set([
  'image/jpeg',
  'image/png',
  'image/webp',
  'image/svg+xml',
  'application/pdf',
  'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
]);
const MAX_MEDIA_BYTES = 15 * 1024 * 1024;

export async function uploadLessonMedia(file: File): Promise<LessonAttachment> {
  if (!ALLOWED_MEDIA_TYPES.has(file.type)) {
    throw new Error('Chỉ hỗ trợ ảnh (JPG, PNG, WebP, SVG) hoặc tài liệu PDF, DOCX.');
  }
  if (file.size > MAX_MEDIA_BYTES) {
    throw new Error('Dung lượng tệp tối đa là 15MB.');
  }

  const ext = file.name.split('.').pop()?.toLowerCase() ?? 'bin';
  const safeBase = slugifyVietnamese(file.name.replace(/\.[^.]+$/, '')).slice(0, 40) || 'file';
  const path = `lessons/${Date.now()}-${safeBase}.${ext}`;

  const { error: uploadErr } = await supabase.storage
    .from('lesson-media')
    .upload(path, file, { upsert: false, contentType: file.type });

  if (uploadErr) throw new Error(`Không thể tải tệp lên Storage: ${uploadErr.message}`);

  const { data } = supabase.storage.from('lesson-media').getPublicUrl(path);
  return {
    name: file.name,
    url: data.publicUrl,
    size: file.size,
    mime_type: file.type,
  };
}

export async function fetchCmsLessonCheckQuestions(
  lessonId: string,
): Promise<CmsLessonCheckQuestion[]> {
  const { data: questions, error: qErr } = await supabase
    .from('questions')
    .select('*')
    .eq('lesson_id', lessonId)
    .eq('is_lesson_check', true)
    .eq('is_archived', false)
    .order('created_at', { ascending: true });

  if (qErr) throw new Error(qErr.message);

  const ids = (questions ?? []).map((q) => q.id);
  const keyMap = new Map<string, QuestionKeyRow>();

  if (ids.length > 0) {
    const { data: keys, error: kErr } = await supabase
      .from('question_keys')
      .select('*')
      .in('question_id', ids);

    if (kErr) throw new Error(kErr.message);
    for (const k of keys ?? []) {
      keyMap.set(k.question_id, k);
    }
  }

  return (questions ?? []).map((q) => ({
    ...q,
    question_keys: keyMap.get(q.id) ?? null,
  }));
}

export async function createLessonCheckQuestion(input: {
  topic_id: string;
  lesson_id: string;
  track: TopicTrack;
  question_type: QuestionType;
  cognitive_level: CognitiveLevel;
  content_md: string;
  options: QuestionOptions;
  correct_answer: QuestionAnswer;
  explanation_md: string;
  created_by: string;
}): Promise<void> {
  const { data: question, error: qErr } = await supabase
    .from('questions')
    .insert({
      topic_id: input.topic_id,
      lesson_id: input.lesson_id,
      track: input.track,
      question_type: input.question_type,
      cognitive_level: input.cognitive_level,
      content_md: input.content_md.trim(),
      options: input.options as unknown as never,
      is_lesson_check: true,
      is_published: true,
      is_archived: false,
      created_by: input.created_by,
    })
    .select('id')
    .single();

  if (qErr || !question) {
    throw new Error(qErr?.message ?? 'Không thể tạo câu hỏi kiểm tra.');
  }

  const { error: kErr } = await supabase.from('question_keys').insert({
    question_id: question.id,
    correct_answer: input.correct_answer as unknown as never,
    explanation_md: input.explanation_md.trim(),
  });

  if (kErr) {
    await supabase.from('questions').delete().eq('id', question.id);
    throw new Error(kErr.message);
  }
}

export async function removeOrArchiveCheckQuestion(questionId: string): Promise<'deleted' | 'archived'> {
  const { error } = await supabase.from('questions').delete().eq('id', questionId);
  if (!error) return 'deleted';

  if (error.code === '23503') {
    const { error: archErr } = await supabase
      .from('questions')
      .update({ is_archived: true, is_published: false })
      .eq('id', questionId);
    if (archErr) throw new Error(archErr.message);
    return 'archived';
  }

  throw new Error(error.message);
}
