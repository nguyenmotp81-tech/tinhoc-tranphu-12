// Giáo viên: nhập câu hỏi, nhập đề, xuất bản, giao đề, theo dõi kết quả.
import { afterAll, afterEach, beforeAll, beforeEach, describe, expect, test } from 'vitest';
import { createDb, examRow, MCQ_OPTIONS, TestDb, TF_OPTIONS } from './harness';
import { answerAll, createTeacherExam } from './fixtures';

let t: TestDb;
let teacher: string;

beforeAll(async () => {
  t = new TestDb(await createDb());
});
afterAll(async () => {
  await t.db.close();
});
beforeEach(async () => {
  await t.begin();
  teacher = await t.createUser('teacher', 'gv.kiemthu');
});
afterEach(async () => {
  await t.rollback();
});

type ImportResult = { row: number; ok: boolean; id?: string; message?: string }[];

function bankRow(row: number, extra: Record<string, unknown> = {}) {
  return {
    row,
    topic_code: '10-F',
    lesson_slug: null,
    question_type: 'mcq',
    cognitive_level: 'biet',
    content_md: `Câu hỏi ngân hàng kiểm thử số ${row}`,
    options: MCQ_OPTIONS,
    correct_answer: { answer: 'B' },
    explanation_md: 'Giải thích',
    ...extra,
  };
}

describe('Nhập ngân hàng câu hỏi', () => {
  test('dòng hợp lệ được lưu kèm đáp án, dòng lỗi báo đúng lý do và không làm hỏng dòng khác', async () => {
    await t.as(teacher);
    const res = await t.rpc<ImportResult>('teacher_import_questions', [
      JSON.stringify([
        bankRow(2),
        bankRow(3, { topic_code: 'XX-Y' }),
        bankRow(4, { correct_answer: { answer: 'E' } }),
        bankRow(5, { question_type: 'true_false_group', options: TF_OPTIONS, correct_answer: { a: true, b: false, c: true } }),
        bankRow(6, { options: MCQ_OPTIONS.slice(0, 3) }),
        bankRow(7, { cognitive_level: 'kho' }),
        bankRow(8, { question_type: 'true_false_group', options: MCQ_OPTIONS, correct_answer: { a: true, b: false, c: true, d: false } }),
      ]),
    ]);
    expect(res.map((r) => r.ok)).toEqual([true, false, false, false, false, false, false]);
    expect(res[1].message).toMatch(/Không tìm thấy chủ đề/);
    expect(res[2].message).toMatch(/A, B, C hoặc D/);
    expect(res[3].message).toMatch(/đủ 4 ý/);
    expect(res[4].message).toMatch(/đúng 4/);
    expect(res[5].message).toMatch(/Mức độ/);
    expect(res[6].message).toMatch(/thứ tự a, b, c, d/);
    const key = await t.one<{ correct_answer: unknown }>(`SELECT correct_answer FROM public.question_keys WHERE question_id = $1`, [res[0].id]);
    expect(key.correct_answer).toEqual({ answer: 'B' });
  });

  test('chặn câu trùng nội dung trong cùng chủ đề (kể cả khác khoảng trắng/hoa thường)', async () => {
    await t.as(teacher);
    const res = await t.rpc<ImportResult>('teacher_import_questions', [
      JSON.stringify([bankRow(2), bankRow(3, { content_md: '  CÂU HỎI ngân   hàng kiểm thử số 2 ' })]),
    ]);
    expect(res[0].ok).toBe(true);
    expect(res[1].ok).toBe(false);
    expect(res[1].message).toMatch(/trùng nội dung/);
  });

  test('hai câu trùng nhau trong cùng một tệp: dòng sau bị chặn', async () => {
    await t.as(teacher);
    const res = await t.rpc<ImportResult>('teacher_import_questions', [JSON.stringify([bankRow(2), bankRow(2)])]);
    expect(res.map((r) => r.ok)).toEqual([true, false]);
  });

  test('quá 500 dòng bị từ chối', async () => {
    await t.as(teacher);
    const rows = Array.from({ length: 501 }, (_, i) => bankRow(i + 2));
    expect(await t.rpcError('teacher_import_questions', [JSON.stringify(rows)])).toMatch(/tối đa 500/);
  });
});

describe('Nhập đề và xuất bản', () => {
  test('trùng số thứ tự trong cùng phần thi báo lỗi dễ hiểu', async () => {
    await t.as(teacher);
    const exam = await t.one<{ id: string }>(
      `INSERT INTO public.exams (title, slug, exam_type) VALUES ('Đề', 'de-trung-stt', 'topic_test') RETURNING id`,
    );
    const res = await t.rpc<ImportResult>('teacher_import_exam_questions', [
      exam.id,
      JSON.stringify([examRow(1, 'part1_mcq', 1, { answer: 'A' }), examRow(2, 'part1_mcq', 1, { answer: 'B' })]),
    ]);
    expect(res[0].ok).toBe(true);
    expect(res[1].ok).toBe(false);
    expect(res[1].message).toBe('Trùng số thứ tự câu trong cùng phần thi.');
  });

  test('không xuất bản đề "chính thức" khi chưa ghi nguồn Bộ GD&ĐT', async () => {
    const ex = await createTeacherExam(t, teacher, { examType: 'official', publish: false });
    await t.as(teacher);
    const pub = await t.rpc<{ ok: boolean; errors: { code: string }[] }>('publish_exam', [ex.examId]);
    expect(pub.ok).toBe(false);
    expect(pub.errors.map((e) => e.code)).toEqual(expect.arrayContaining(['SOURCE_REQUIRED', 'STRUCTURE_INVALID']));
  });

  test('không xuất bản đề lệch tổng điểm', async () => {
    await t.as(teacher);
    const exam = await t.one<{ id: string }>(
      `INSERT INTO public.exams (title, slug, exam_type, total_score) VALUES ('Đề', 'de-lech-diem', 'topic_test', 10) RETURNING id`,
    );
    await t.rpc('teacher_import_exam_questions', [exam.id, JSON.stringify([examRow(1, 'part1_mcq', 1, { answer: 'A' })])]);
    const pub = await t.rpc<{ ok: boolean; errors: { code: string }[] }>('publish_exam', [exam.id]);
    expect(pub.errors.map((e) => e.code)).toContain('TOTAL_SCORE_MISMATCH');
  });

  test('giáo viên không tự bật xuất bản trực tiếp (bỏ qua kiểm tra)', async () => {
    const ex = await createTeacherExam(t, teacher, { publish: false });
    await t.as(teacher);
    expect(await t.expectError(`UPDATE public.exams SET is_published = true WHERE id = $1`, [ex.examId])).toMatch(/publish_exam/);
  });

  test('đề đã có học sinh làm thì không thêm/bớt câu được', async () => {
    const ex = await createTeacherExam(t, teacher);
    const s = await t.createUser('student', 'hs.mot');
    await t.as(s);
    await t.rpc('start_exam_attempt', [ex.examId, 'ict']);
    await t.as(teacher);
    await t.asSuper();
    await t.q(`UPDATE public.exams SET is_published = false WHERE id = $1`, [ex.examId]);
    await t.as(teacher);
    expect(
      await t.rpcError('teacher_import_exam_questions', [ex.examId, JSON.stringify([examRow(9, 'part1_mcq', 9, { answer: 'A' })])]),
    ).toMatch(/đã có học sinh làm/);
    expect(await t.expectError(`DELETE FROM public.exam_questions WHERE exam_id = $1`, [ex.examId])).toMatch(/đã có học sinh/);
  });

  test('giáo viên sửa đáp án câu đã có bài nộp → các bài đã nộp được chấm lại', async () => {
    const ex = await createTeacherExam(t, teacher);
    const s = await t.createUser('student', 'hs.mot');
    await t.as(s);
    const attempt = await t.rpc<string>('start_exam_attempt', [ex.examId, 'ict']);
    await answerAll(t, attempt, ex, 'ict');
    await t.rpc('submit_exam_attempt', [attempt]);
    await t.as(teacher);
    await t.q(`UPDATE public.question_keys SET correct_answer = '{"answer":"D"}' WHERE question_id = $1`, [ex.q.m1]);
    await t.as(s);
    const review = await t.rpc<{ attempt: { score: number }; questions: { question_id: string; is_correct: boolean; correct_answer: unknown }[] }>(
      'get_exam_attempt_review',
      [attempt],
    );
    const m1 = review.questions.find((q) => q.question_id === ex.q.m1)!;
    expect(m1.correct_answer).toEqual({ answer: 'D' });
    expect(m1.is_correct).toBe(false);
    expect(Number(review.attempt.score)).toBe(2.75);

    // Sửa đáp án Đúng/Sai: học sinh trả lời ict = S S Đ Đ; đổi đáp án thành S S Đ S → còn 3/4 ý = 0,50
    await t.as(teacher);
    await t.q(
      `UPDATE public.question_keys SET correct_answer = '{"a":false,"b":false,"c":true,"d":false}' WHERE question_id = $1`,
      [ex.q.ict],
    );
    await t.as(s);
    const r2 = await t.rpc<{ attempt: { score: number; correct_count: number }; questions: { question_id: string; score_awarded: number }[] }>(
      'get_exam_attempt_review',
      [attempt],
    );
    expect(Number(r2.questions.find((q) => q.question_id === ex.q.ict)!.score_awarded)).toBe(0.5);
    expect(Number(r2.attempt.score)).toBe(2.25);
    expect(Number(r2.attempt.correct_count)).toBe(4);
  });

  test('chấm lại cập nhật điểm nhiệm vụ đã giao; lượt đang làm không bị đụng', async () => {
    const ex = await createTeacherExam(t, teacher);
    const s = await t.createUser('student', 'hs.giao', { className: '12A9' });
    const s2 = await t.createUser('student', 'hs.dang.lam', { className: '12A9' });
    await t.as(teacher);
    const assignmentId = await t.rpc<string>('teacher_assign_exam', [ex.examId, 'Bài giao', '', null, '12A9', null]);
    await t.as(s);
    const attempt = await t.rpc<string>('start_exam_attempt', [ex.examId, 'ict']);
    await answerAll(t, attempt, ex, 'ict');
    await t.rpc('submit_exam_attempt', [attempt]);
    await t.as(s2);
    const open = await t.rpc<string>('start_exam_attempt', [ex.examId, 'ict']);
    await answerAll(t, open, ex, 'ict');
    await t.as(teacher);
    await t.q(`UPDATE public.question_keys SET correct_answer = '{"answer":"D"}' WHERE question_id = $1`, [ex.q.m1]);
    await t.asSuper();
    const sub = await t.one<{ score: string }>(
      `SELECT score::text FROM public.assignment_submissions WHERE assignment_id = $1 AND student_id = $2`,
      [assignmentId, s],
    );
    expect(sub.score).toBe('2.75');
    const openRow = await t.one<{ status: string; score: string | null }>(
      `SELECT status::text, score::text FROM public.exam_attempts WHERE id = $1`,
      [open],
    );
    expect(openRow).toEqual({ status: 'in_progress', score: null });
    // nộp sau khi sửa → chấm theo đáp án mới
    await t.as(s2);
    const r = await t.rpc<{ score: number }>('submit_exam_attempt', [open]);
    expect(Number(r.score)).toBe(2.75);
  });
});

describe('Giao đề', () => {
  test('giao cho lớp: học sinh lớp đó thấy nhiệm vụ, lớp khác không thấy; nộp bài → hoàn thành', async () => {
    const ex = await createTeacherExam(t, teacher);
    const a1 = await t.createUser('student', 'hs.a1', { className: '12A1' });
    const a2 = await t.createUser('student', 'hs.a2', { className: '12a1 ' });
    const b1 = await t.createUser('student', 'hs.b1', { className: '12B1' });
    await t.as(teacher);
    const assignmentId = await t.rpc<string>('teacher_assign_exam', [ex.examId, 'Kiểm tra 15 phút', '', null, '12a1', null]);
    expect(assignmentId).toBeTruthy();

    const cat = async (uid: string) => {
      await t.as(uid);
      const list = await t.rpc<{ id: string; assignment: { status: string } | null }[]>('get_exam_catalog');
      return list.find((e) => e.id === ex.examId)!.assignment;
    };
    expect((await cat(a1))?.status).toBe('pending');
    expect((await cat(a2))?.status).toBe('pending');
    expect(await cat(b1)).toBeNull();

    await t.as(a1);
    const attempt = await t.rpc<string>('start_exam_attempt', [ex.examId, 'ict']);
    await answerAll(t, attempt, ex, 'ict');
    await t.rpc('submit_exam_attempt', [attempt]);
    expect((await cat(a1))?.status).toBe('completed');

    await t.as(teacher);
    const res = await t.rpc<{ summary: { student_count: number; done_count: number }; students: { student_id: string; assignment_status: string; first_score: number }[] }>(
      'get_exam_student_results',
      [ex.examId, null],
    );
    expect(res.summary.student_count).toBe(2);
    expect(res.summary.done_count).toBe(1);
    const row = res.students.find((s) => s.student_id === a1)!;
    expect(row.assignment_status).toBe('completed');
    expect(Number(row.first_score)).toBe(3);
  });

  test('giao từng học sinh: chỉ học sinh được chọn thấy', async () => {
    const ex = await createTeacherExam(t, teacher);
    const s1 = await t.createUser('student', 'hs.s1', { className: '12A1' });
    const s2 = await t.createUser('student', 'hs.s2', { className: '12A1' });
    await t.as(teacher);
    await t.q(`SELECT public.teacher_assign_exam($1, 'Riêng', '', NULL, NULL, ARRAY[$2]::uuid[])`, [ex.examId, s1]);
    await t.as(s1);
    expect((await t.rpc<{ id: string; assignment: unknown }[]>('get_exam_catalog')).find((e) => e.id === ex.examId)?.assignment).not.toBeNull();
    await t.as(s2);
    expect((await t.rpc<{ id: string; assignment: unknown }[]>('get_exam_catalog')).find((e) => e.id === ex.examId)?.assignment).toBeNull();
    expect(await t.q(`SELECT * FROM public.assignments`)).toEqual([]);
  });

  test('nộp sau hạn → trạng thái "nộp muộn"', async () => {
    const ex = await createTeacherExam(t, teacher);
    const s = await t.createUser('student', 'hs.s', { className: '12A1' });
    await t.as(teacher);
    const id = await t.rpc<string>('teacher_assign_exam', [ex.examId, 'Có hạn', '', new Date(Date.now() + 3600_000).toISOString(), '12A1', null]);
    await t.asSuper();
    await t.q(`UPDATE public.assignments SET due_at = now() - interval '1 minute' WHERE id = $1`, [id]);
    await t.as(s);
    const attempt = await t.rpc<string>('start_exam_attempt', [ex.examId, 'ict']);
    await t.rpc('submit_exam_attempt', [attempt]);
    await t.as(s);
    const sub = await t.one<{ status: string }>(`SELECT status::text FROM public.assignment_submissions WHERE assignment_id = $1`, [id]);
    expect(sub.status).toBe('late');
  });

  test('không giao được đề nháp, hạn nộp trong quá khứ, hoặc khi là học sinh', async () => {
    const draft = await createTeacherExam(t, teacher, { publish: false });
    const ex = await createTeacherExam(t, teacher);
    await t.as(teacher);
    expect(await t.rpcError('teacher_assign_exam', [draft.examId, 'X', '', null, null, null])).toMatch(/đã xuất bản/);
    expect(await t.rpcError('teacher_assign_exam', [ex.examId, 'X', '', '2020-01-01T00:00:00Z', null, null])).toMatch(/Hạn nộp/);
    const s = await t.createUser('student', 'hs.s');
    await t.as(s);
    expect(await t.rpcError('teacher_assign_exam', [ex.examId, 'X', '', null, null, null])).toMatch(/Chỉ giáo viên/);
  });
});
