import { examRow, type TestDb } from './harness';

export interface ExamFixture {
  examId: string;
  /** question_id theo nhãn: m1..m4 (Phần I), common, cs, ict (Phần II) */
  q: Record<string, string>;
}

/**
 * Đề nhỏ do giáo viên biên soạn (topic_test), tổng 3 điểm mỗi nhánh:
 *   4 câu Phần I × 0.25 = 1.00 · 1 câu Phần II chung × 1.00 · 1 câu KHMT × 1.00 · 1 câu THƯD × 1.00
 * Đáp án: m1=A m2=B m3=C m4=D; common = Đ S Đ S; cs = Đ Đ S S; ict = S S Đ Đ.
 */
export const KEYS = {
  m1: { answer: 'A' },
  m2: { answer: 'B' },
  m3: { answer: 'C' },
  m4: { answer: 'D' },
  common: { a: true, b: false, c: true, d: false },
  cs: { a: true, b: true, c: false, d: false },
  ict: { a: false, b: false, c: true, d: true },
} as const;

export async function createTeacherExam(
  t: TestDb,
  teacherId: string,
  opts: { slug?: string; examType?: string; duration?: number; publish?: boolean } = {},
): Promise<ExamFixture> {
  await t.as(teacherId);
  const exam = await t.one<{ id: string }>(
    `INSERT INTO public.exams (title, slug, exam_type, duration_minutes, total_score)
     VALUES ('Đề kiểm thử', $1, $2, $3, 3.00) RETURNING id`,
    [opts.slug ?? `de-kiem-thu-${Math.random().toString(36).slice(2, 8)}`, opts.examType ?? 'topic_test', opts.duration ?? 50],
  );
  const rows = [
    examRow(1, 'part1_mcq', 1, KEYS.m1),
    examRow(2, 'part1_mcq', 2, KEYS.m2),
    examRow(3, 'part1_mcq', 3, KEYS.m3),
    examRow(4, 'part1_mcq', 4, KEYS.m4),
    examRow(5, 'part2_common', 1, KEYS.common),
    examRow(6, 'part2_cs', 2, KEYS.cs),
    examRow(7, 'part2_ict', 2, KEYS.ict),
  ];
  const result = await t.rpc<{ row: number; ok: boolean; id?: string; message?: string }[]>(
    'teacher_import_exam_questions',
    [exam.id, JSON.stringify(rows)],
  );
  const failed = result.filter((r) => !r.ok);
  if (failed.length) throw new Error(`Nhập đề lỗi: ${JSON.stringify(failed)}`);
  const labels = ['m1', 'm2', 'm3', 'm4', 'common', 'cs', 'ict'];
  const q: Record<string, string> = {};
  result.forEach((r, i) => (q[labels[i]] = r.id as string));

  if (opts.publish !== false) {
    const pub = await t.rpc<{ ok: boolean; errors?: unknown }>('publish_exam', [exam.id]);
    if (!pub.ok) throw new Error(`Xuất bản lỗi: ${JSON.stringify(pub)}`);
  }
  return { examId: exam.id, q };
}

/** Trả lời đúng toàn bộ đề theo nhánh. */
export async function answerAll(
  t: TestDb,
  attemptId: string,
  ex: ExamFixture,
  track: 'cs' | 'ict',
  overrides: Record<string, unknown> = {},
) {
  const labels = ['m1', 'm2', 'm3', 'm4', 'common', track];
  for (const label of labels) {
    const value = label in overrides ? overrides[label] : KEYS[label as keyof typeof KEYS];
    await t.rpc('save_exam_answer', [attemptId, ex.q[label], value === null ? null : JSON.stringify(value)]);
  }
}
