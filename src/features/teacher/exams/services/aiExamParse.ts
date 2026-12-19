import { FunctionsHttpError } from '@supabase/supabase-js';
import { supabase } from '@/lib/supabase';
import type { CognitiveLevel } from '@/types/domain';
import type { ExamSection } from '@/features/exams/services/examService';

export type AnswerSource = 'document' | 'ai_inferred' | 'missing';

export interface AiParsedQuestion {
  section: ExamSection;
  order_index: number;
  topic_code: string;
  cognitive_level: CognitiveLevel;
  content_md: string;
  options: string[];
  mcq_answer: '' | 'A' | 'B' | 'C' | 'D';
  tf_answers: (boolean | null)[];
  answer_source: AnswerSource;
  explanation_md: string;
  note: string;
  /** Đáp án AI tự giải độc lập để đối chiếu (rỗng/null nếu chưa có). */
  ai_mcq_answer?: '' | 'A' | 'B' | 'C' | 'D';
  ai_tf_answers?: (boolean | null)[];
}

export interface AiParseResult {
  exam: { title: string; year: number | null; source: string };
  questions: AiParsedQuestion[];
  warnings: string[];
}

const MAX_PDF_MB = 15;

function toBase64(buffer: ArrayBuffer): string {
  const bytes = new Uint8Array(buffer);
  let binary = '';
  const chunk = 0x8000;
  for (let i = 0; i < bytes.length; i += chunk) {
    binary += String.fromCharCode(...bytes.subarray(i, i + chunk));
  }
  return btoa(binary);
}

/** Đọc tệp đề (.pdf gửi nguyên tệp, .docx trích văn bản trên trình duyệt) rồi gọi AI nhận dạng. */
export async function parseExamWithAi(file: File): Promise<AiParseResult> {
  const name = file.name.toLowerCase();
  let body: Record<string, unknown>;
  if (name.endsWith('.pdf')) {
    if (file.size > MAX_PDF_MB * 1024 * 1024) throw new Error(`Tệp PDF tối đa ${MAX_PDF_MB} MB.`);
    body = { kind: 'pdf', pdf_base64: toBase64(await file.arrayBuffer()), file_name: file.name };
  } else if (name.endsWith('.docx')) {
    const mammoth = await import('mammoth');
    const { value } = await mammoth.extractRawText({ arrayBuffer: await file.arrayBuffer() });
    body = { kind: 'text', text: value, file_name: file.name };
  } else {
    throw new Error('Chỉ hỗ trợ tệp Word (.docx) hoặc PDF (.pdf). Tệp .doc cũ hãy lưu lại thành .docx.');
  }

  const data = await invokeParser<AiParseResult>(body);
  return { exam: data.exam, questions: data.questions ?? [], warnings: data.warnings ?? [] };
}

export interface AiClassifyResult {
  index: number;
  topic_code: string;
  cognitive_level: CognitiveLevel;
  mcq_answer: '' | 'A' | 'B' | 'C' | 'D';
  tf_answers: (boolean | null)[];
  explanation_md: string;
}

/** Gửi danh sách câu đã tách cho AI phân loại chủ đề, mức độ và tự giải đáp án. */
export async function classifyWithAi(
  questions: { index: number; section: ExamSection; content_md: string; options: string[] }[],
): Promise<AiClassifyResult[]> {
  const data = await invokeParser<{ results: AiClassifyResult[] }>({
    kind: 'classify',
    questions: questions.map((q) => ({
      index: q.index,
      type: q.section === 'part1_mcq' ? 'mcq' : 'true_false',
      content_md: q.content_md,
      options: q.options,
    })),
  });
  return data.results ?? [];
}

async function invokeParser<T>(body: Record<string, unknown>): Promise<T> {
  const { data, error } = await supabase.functions.invoke<T & { ok?: boolean; error?: string }>(
    'parse-exam-document',
    { body },
  );
  if (error) {
    if (error instanceof FunctionsHttpError) {
      const payload = (await error.context.json().catch(() => null)) as { error?: string } | null;
      throw new Error(payload?.error ?? 'Không nhận dạng được đề thi.');
    }
    throw new Error(
      'Không gọi được chức năng nhận dạng đề. Kiểm tra Edge Function "parse-exam-document" đã được triển khai.',
    );
  }
  if (!data || data.error) throw new Error(data?.error ?? 'Không nhận dạng được đề thi.');
  return data;
}
