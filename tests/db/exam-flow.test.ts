// Luồng làm đề thi: bắt đầu, lưu nháp, tải lại, nộp bài, hết giờ, lịch sử.
import { afterAll, afterEach, beforeAll, beforeEach, describe, expect, test } from 'vitest';
import { createDb, TestDb } from './harness';
import { answerAll, createTeacherExam, KEYS, type ExamFixture } from './fixtures';

let t: TestDb;
let teacher: string;
let student: string;
let student2: string;
let ex: ExamFixture;

beforeAll(async () => {
  t = new TestDb(await createDb());
});
afterAll(async () => {
  await t.db.close();
});
beforeEach(async () => {
  await t.begin();
  teacher = await t.createUser('teacher', 'gv.kiemthu');
  student = await t.createUser('student', 'hs.mot', { className: '12A1' });
  student2 = await t.createUser('student', 'hs.hai', { className: '12A2' });
  ex = await createTeacherExam(t, teacher);
});
afterEach(async () => {
  await t.rollback();
});

async function start(uid: string, track: 'cs' | 'ict' = 'ict') {
  await t.as(uid);
  return t.rpc<string>('start_exam_attempt', [ex.examId, track]);
}

describe('Bắt đầu và tải câu hỏi', () => {
  test('chỉ trả câu của nhánh đã chọn, không lộ đáp án', async () => {
    const attempt = await start(student, 'cs');
    const payload = await t.rpc<{ attempt: Record<string, unknown>; questions: Record<string, unknown>[] }>(
      'get_exam_attempt_questions',
      [attempt],
    );
    const ids = payload.questions.map((q) => q.question_id);
    expect(ids).toHaveLength(6);
    expect(ids).toContain(ex.q.cs);
    expect(ids).not.toContain(ex.q.ict);
    const text = JSON.stringify(payload);
    expect(text).not.toContain('correct_answer');
    expect(text).not.toContain('explanation');
    expect(text).not.toContain('Lời giải');
    expect(payload.attempt.deadline_at).toBeTruthy();
    expect(payload.attempt.server_now).toBeTruthy();
  });

  test('mở 2 lần (2 tab) dùng chung một lượt đang làm', async () => {
    const a1 = await start(student);
    const a2 = await start(student);
    expect(a2).toBe(a1);
  });

  test('không bắt đầu được đề chưa xuất bản', async () => {
    const draft = await createTeacherExam(t, teacher, { publish: false });
    await t.as(student);
    const msg = await t.rpcError('start_exam_attempt', [draft.examId, 'ict']);
    expect(msg).toMatch(/chưa được xuất bản/);
  });

  test('học sinh khác không xem được câu hỏi lượt thi của bạn', async () => {
    const attempt = await start(student);
    await t.as(student2);
    expect(await t.rpcError('get_exam_attempt_questions', [attempt])).toMatch(/không tìm thấy lượt/i);
  });
});

describe('Lưu nháp và tải lại trang', () => {
  test('đáp án đã lưu được trả lại khi tải lại', async () => {
    const attempt = await start(student);
    await t.rpc('save_exam_answer', [attempt, ex.q.m2, JSON.stringify({ answer: 'C' })]);
    await t.rpc('save_exam_answer', [attempt, ex.q.m2, JSON.stringify({ answer: 'B' })]);
    await t.rpc('save_exam_answer', [attempt, ex.q.common, JSON.stringify({ a: true, c: false })]);
    const payload = await t.rpc<{ questions: { question_id: string; selected_answer: unknown }[] }>(
      'get_exam_attempt_questions',
      [attempt],
    );
    const byId = Object.fromEntries(payload.questions.map((q) => [q.question_id, q.selected_answer]));
    expect(byId[ex.q.m2]).toEqual({ answer: 'B' });
    expect(byId[ex.q.common]).toEqual({ a: true, c: false });
    expect(byId[ex.q.m1]).toBeNull();
  });

  test('xóa lựa chọn (null) được lưu', async () => {
    const attempt = await start(student);
    await t.rpc('save_exam_answer', [attempt, ex.q.m1, JSON.stringify({ answer: 'A' })]);
    await t.rpc('save_exam_answer', [attempt, ex.q.m1, null]);
    const payload = await t.rpc<{ questions: { question_id: string; selected_answer: unknown }[] }>(
      'get_exam_attempt_questions',
      [attempt],
    );
    expect(payload.questions.find((q) => q.question_id === ex.q.m1)?.selected_answer).toBeNull();
  });

  test.each([
    ['m1', { answer: 'E' }],
    ['m1', { answer: 'a' }],
    ['m1', ['A']],
    ['common', { a: 'true' }],
    ['common', { e: true }],
    ['common', { a: 1 }],
  ])('từ chối định dạng sai: câu %s, %j', async (label, value) => {
    const attempt = await start(student);
    expect(await t.rpcError('save_exam_answer', [attempt, ex.q[label], JSON.stringify(value)])).toMatch(
      /không hợp lệ|phải là A, B, C hoặc D|chỉ gồm các ý/,
    );
  });

  test('không lưu được câu thuộc nhánh không chọn', async () => {
    const attempt = await start(student, 'ict');
    expect(await t.rpcError('save_exam_answer', [attempt, ex.q.cs, JSON.stringify(KEYS.cs)])).toMatch(
      /không thuộc phần thi/,
    );
  });

  test('không lưu hộ vào lượt thi của người khác', async () => {
    const attempt = await start(student);
    await t.as(student2);
    expect(await t.rpcError('save_exam_answer', [attempt, ex.q.m1, JSON.stringify({ answer: 'A' })])).toMatch(
      /không tìm thấy lượt/i,
    );
  });

  test('học sinh không ghi trực tiếp vào bảng đáp án/lượt thi', async () => {
    const attempt = await start(student);
    await t.as(student);
    expect(
      await t.expectError(
        `INSERT INTO public.exam_attempt_answers (attempt_id, question_id, selected_answer, is_correct, score_awarded) VALUES ($1, $2, '{"answer":"A"}', true, 99)`,
        [attempt, ex.q.m1],
      ),
    ).toMatch(/permission denied/);
    expect(await t.expectError(`UPDATE public.exam_attempts SET score = 10 WHERE id = $1`, [attempt])).toMatch(
      /permission denied/,
    );
  });
});

describe('Nộp bài và độ chính xác điểm', () => {
  test('làm đúng hết nhánh THƯD = 3.00 điểm, 6 câu đúng', async () => {
    const attempt = await start(student, 'ict');
    await answerAll(t, attempt, ex, 'ict');
    const r = await t.rpc<{ score: number; correct_count: number; status: string }>('submit_exam_attempt', [attempt]);
    expect(Number(r.score)).toBe(3);
    expect(r.correct_count).toBe(6);
    expect(r.status).toBe('submitted');
  });

  test('điểm từng phần: sai 1 câu TN, Đ/S đúng 3 ý và 1 ý', async () => {
    const attempt = await start(student, 'cs');
    await answerAll(t, attempt, ex, 'cs', {
      m2: { answer: 'A' }, // sai → 0
      common: { a: true, b: false, c: true, d: true }, // 3 ý → 0.50
      cs: { a: true, b: false, c: true, d: true }, // 1 ý (a) → 0.10
    });
    const r = await t.rpc<{ score: number; correct_count: number }>('submit_exam_attempt', [attempt]);
    // 3 × 0.25 + 0.50 + 0.10 = 1.35
    expect(Number(r.score)).toBeCloseTo(1.35, 2);
    expect(r.correct_count).toBe(3);
    await t.as(student);
    const rows = await t.q<{ question_id: string; score_awarded: string; is_correct: boolean }>(
      `SELECT question_id, score_awarded::text, is_correct FROM public.exam_attempt_answers WHERE attempt_id = $1`,
      [attempt],
    );
    const s = Object.fromEntries(rows.map((x) => [x.question_id, x.score_awarded]));
    expect(s[ex.q.m1]).toBe('0.25');
    expect(s[ex.q.m2]).toBe('0.00');
    expect(s[ex.q.common]).toBe('0.50');
    expect(s[ex.q.cs]).toBe('0.10');
  });

  test('bỏ trống toàn bộ = 0 điểm, vẫn ghi nhận đủ câu', async () => {
    const attempt = await start(student);
    const r = await t.rpc<{ score: number; correct_count: number }>('submit_exam_attempt', [attempt]);
    expect(Number(r.score)).toBe(0);
    expect(r.correct_count).toBe(0);
    await t.as(student);
    const n = await t.one<{ n: number }>(
      `SELECT count(*)::int n FROM public.exam_attempt_answers WHERE attempt_id = $1`,
      [attempt],
    );
    expect(n.n).toBe(6);
  });

  test('nộp 2 lần không chấm lại, không cộng XP 2 lần', async () => {
    const attempt = await start(student);
    await answerAll(t, attempt, ex, 'ict');
    const r1 = await t.rpc<{ score: number; xp_earned: number }>('submit_exam_attempt', [attempt]);
    const r2 = await t.rpc<{ score: number; xp_earned: number }>('submit_exam_attempt', [attempt]);
    expect(Number(r2.score)).toBe(Number(r1.score));
    await t.asSuper();
    const xp = await t.one<{ n: number }>(
      `SELECT count(*)::int n FROM public.xp_logs WHERE user_id = $1 AND source_type = 'exam'`,
      [student],
    );
    expect(xp.n).toBe(1);
  });

  test('sau khi nộp không sửa được đáp án', async () => {
    const attempt = await start(student);
    await t.rpc('submit_exam_attempt', [attempt]);
    expect(await t.rpcError('save_exam_answer', [attempt, ex.q.m1, JSON.stringify({ answer: 'A' })])).toMatch(
      /đã kết thúc/,
    );
    expect(await t.rpcError('get_exam_attempt_questions', [attempt])).toMatch(/đã kết thúc/);
  });

  test('XP chỉ cộng cho lượt làm đầu tiên', async () => {
    const a1 = await start(student);
    await answerAll(t, a1, ex, 'ict');
    const r1 = await t.rpc<{ xp_earned: number }>('submit_exam_attempt', [a1]);
    const a2 = await start(student);
    expect(a2).not.toBe(a1);
    await answerAll(t, a2, ex, 'ict');
    const r2 = await t.rpc<{ xp_earned: number }>('submit_exam_attempt', [a2]);
    expect(r1.xp_earned).toBeGreaterThan(0);
    expect(r2.xp_earned).toBe(0);
  });
});

describe('Tính thời gian và hết giờ', () => {
  test('thời gian làm bài tính theo máy chủ', async () => {
    const attempt = await start(student);
    await t.shiftAttemptStart(attempt, 12, 30);
    await t.as(student);
    const r = await t.rpc<{ time_spent_sec: number }>('submit_exam_attempt', [attempt]);
    expect(r.time_spent_sec).toBe(12 * 60 + 30);
  });

  test('trong 30 giây ân hạn sau giờ vẫn lưu được, trạng thái "đã nộp"', async () => {
    const attempt = await start(student);
    await t.shiftAttemptStart(attempt, 50, 20);
    await t.as(student);
    await t.rpc('save_exam_answer', [attempt, ex.q.m1, JSON.stringify({ answer: 'A' })]);
    const r = await t.rpc<{ status: string; time_spent_sec: number }>('submit_exam_attempt', [attempt]);
    expect(r.status).toBe('submitted');
    expect(r.time_spent_sec).toBe(50 * 60);
  });

  test('quá giờ + 30 giây: không lưu được nữa, nộp ra trạng thái "hết giờ" và vẫn chấm đáp án đã lưu', async () => {
    const attempt = await start(student);
    await answerAll(t, attempt, ex, 'ict');
    await t.shiftAttemptStart(attempt, 51);
    await t.as(student);
    expect(await t.rpcError('save_exam_answer', [attempt, ex.q.m1, JSON.stringify({ answer: 'B' })])).toMatch(
      /hết thời gian/,
    );
    const r = await t.rpc<{ status: string; score: number; time_spent_sec: number }>('submit_exam_attempt', [attempt]);
    expect(r.status).toBe('expired');
    expect(Number(r.score)).toBe(3);
    expect(r.time_spent_sec).toBe(50 * 60);
  });

  test('bỏ dở (đóng máy) → tự chấm khi học sinh mở danh sách đề', async () => {
    const attempt = await start(student);
    await t.rpc('save_exam_answer', [attempt, ex.q.m1, JSON.stringify({ answer: 'A' })]);
    await t.shiftAttemptStart(attempt, 60);
    await t.as(student);
    await t.rpc('get_exam_catalog');
    await t.as(student);
    const row = await t.one<{ status: string; score: string }>(
      `SELECT status::text, score::text FROM public.exam_attempts WHERE id = $1`,
      [attempt],
    );
    expect(row.status).toBe('expired');
    expect(row.score).toBe('0.25');
  });

  test('lượt quá giờ chưa nộp → bắt đầu lại sẽ tạo lượt mới (lượt cũ được chấm)', async () => {
    const a1 = await start(student);
    await t.shiftAttemptStart(a1, 60);
    const a2 = await start(student);
    expect(a2).not.toBe(a1);
    await t.as(student);
    const rows = await t.q<{ attempt_number: number; status: string }>(
      `SELECT attempt_number, status::text FROM public.exam_attempts WHERE user_id = $1 ORDER BY attempt_number`,
      [student],
    );
    expect(rows).toEqual([
      { attempt_number: 1, status: 'expired' },
      { attempt_number: 2, status: 'in_progress' },
    ]);
  });

  test('lượt bỏ dở không làm câu nào không được cộng XP', async () => {
    const attempt = await start(student);
    await t.shiftAttemptStart(attempt, 60);
    await t.as(student);
    await t.rpc('get_exam_catalog');
    await t.as(student);
    const row = await t.one<{ xp_earned: number; score: string }>(
      `SELECT xp_earned, score::text FROM public.exam_attempts WHERE id = $1`,
      [attempt],
    );
    expect(row.score).toBe('0.00');
    expect(row.xp_earned).toBe(0);
    const logs = await t.one<{ n: number }>(
      `SELECT count(*)::int AS n FROM public.xp_logs WHERE user_id = $1 AND source_type = 'exam'`,
      [student],
    );
    expect(logs.n).toBe(0);
  });

  test('lượt 1 có trả lời ít nhất 1 câu vẫn được cộng XP như cũ', async () => {
    const attempt = await start(student);
    await t.rpc('save_exam_answer', [attempt, ex.q.m1, JSON.stringify({ answer: 'B' })]);
    const r = await t.rpc<{ xp_earned: number }>('submit_exam_attempt', [attempt]);
    expect(r.xp_earned).toBe(40);
  });
});

describe('Lịch sử và xem lại bài', () => {
  test('lịch sử ghi đủ các lượt kèm điểm, thời gian, nhánh', async () => {
    const a1 = await start(student, 'cs');
    await answerAll(t, a1, ex, 'cs');
    await t.rpc('submit_exam_attempt', [a1]);
    const a2 = await start(student, 'ict');
    await t.rpc('submit_exam_attempt', [a2]);
    const h = await t.rpc<{ attempt_id: string; attempt_number: number; score: number; chosen_track: string; status: string }[]>(
      'get_my_exam_history',
      [100],
    );
    expect(h.map((x) => x.attempt_number).sort()).toEqual([1, 2]);
    const first = h.find((x) => x.attempt_id === a1);
    expect(Number(first?.score)).toBe(3);
    expect(first?.chosen_track).toBe('cs');
    // học sinh khác không thấy lịch sử này
    await t.as(student2);
    expect(await t.rpc<unknown[]>('get_my_exam_history', [100])).toEqual([]);
  });

  test('xem lời giải chỉ sau khi nộp; có đáp án, lời giải, điểm từng câu', async () => {
    const attempt = await start(student);
    expect(await t.rpcError('get_exam_attempt_review', [attempt])).toMatch(/sau khi đã nộp/);
    await answerAll(t, attempt, ex, 'ict', { m1: { answer: 'D' } });
    await t.rpc('submit_exam_attempt', [attempt]);
    const r = await t.rpc<{ questions: Record<string, unknown>[] }>('get_exam_attempt_review', [attempt]);
    const m1 = r.questions.find((q) => q.question_id === ex.q.m1)!;
    expect(m1.correct_answer).toEqual({ answer: 'A' });
    expect(m1.selected_answer).toEqual({ answer: 'D' });
    expect(m1.is_correct).toBe(false);
    expect(m1.explanation_md).toBe('Lời giải câu 1');
    expect(r.questions).toHaveLength(6);
  });

  test('học sinh khác không xem được bài làm; giáo viên xem được', async () => {
    const attempt = await start(student);
    await t.rpc('submit_exam_attempt', [attempt]);
    await t.as(student2);
    expect(await t.rpcError('get_exam_attempt_review', [attempt])).toMatch(/không có quyền/);
    await t.as(teacher);
    const r = await t.rpc<{ questions: unknown[] }>('get_exam_attempt_review', [attempt]);
    expect(r.questions).toHaveLength(6);
  });

  test('đang làm lượt 2 thì không mở được lời giải lượt 1; nộp xong mở lại được', async () => {
    const a1 = await start(student);
    await t.rpc('submit_exam_attempt', [a1]);
    const a2 = await start(student);
    expect(await t.rpcError('get_exam_attempt_review', [a1])).toMatch(/đang làm lại đề này/);
    // giáo viên vẫn xem được
    await t.as(teacher);
    const tr = await t.rpc<{ questions: unknown[] }>('get_exam_attempt_review', [a1]);
    expect(tr.questions).toHaveLength(6);
    await t.as(student);
    await t.rpc('submit_exam_attempt', [a2]);
    const review = await t.rpc<{ questions: unknown[] }>('get_exam_attempt_review', [a1]);
    expect(review.questions).toHaveLength(6);
  });

  test('lượt 2 đã quá giờ thì được tự chấm và lời giải lượt 1 mở lại', async () => {
    const a1 = await start(student);
    await t.rpc('submit_exam_attempt', [a1]);
    const a2 = await start(student);
    await t.shiftAttemptStart(a2, 60);
    await t.as(student);
    const review = await t.rpc<{ questions: unknown[] }>('get_exam_attempt_review', [a1]);
    expect(review.questions).toHaveLength(6);
    const st = await t.one<{ status: string }>(`SELECT status::text FROM public.exam_attempts WHERE id = $1`, [a2]);
    expect(st.status).toBe('expired');
  });
});
