// Luyện tập và phân quyền xem đáp án.
import { afterAll, afterEach, beforeAll, beforeEach, describe, expect, test } from 'vitest';
import { createDb, MCQ_OPTIONS, TestDb, TF_OPTIONS } from './harness';
import { createTeacherExam, KEYS } from './fixtures';

let t: TestDb;
let teacher: string;
let student: string;
let mcqId: string;
let tfId: string;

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
  const topic = await t.topicId('10-F');
  await t.as(teacher);
  mcqId = await t.rpc<string>('teacher_upsert_question', [
    null, topic, null, 'mcq', 'biet', 'Câu luyện tập trắc nghiệm kiểm thử', JSON.stringify(MCQ_OPTIONS),
    JSON.stringify({ answer: 'C' }), 'Giải thích C', true,
  ]);
  tfId = await t.rpc<string>('teacher_upsert_question', [
    null, topic, null, 'true_false_group', 'van_dung', 'Câu luyện tập đúng sai kiểm thử', JSON.stringify(TF_OPTIONS),
    JSON.stringify({ a: true, b: true, c: false, d: false }), 'Giải thích Đ/S', true,
  ]);
});
afterEach(async () => {
  await t.rollback();
});

describe('Luyện tập', () => {
  test('tải câu luyện tập không kèm đáp án', async () => {
    await t.as(student);
    const topic = await t.topicId('10-F');
    await t.as(student);
    const rows = await t.q<Record<string, unknown>>(
      `SELECT * FROM public.get_practice_questions($1, NULL, NULL, NULL, 'random', 50, NULL)`,
      [topic],
    );
    expect(rows.length).toBeGreaterThan(0);
    expect(Object.keys(rows[0])).not.toContain('correct_answer');
    expect(JSON.stringify(rows)).not.toContain('Giải thích C');
  });

  test('chấm trắc nghiệm, trả đáp án + lời giải sau khi nộp', async () => {
    await t.as(student);
    const wrong = await t.rpc<Record<string, unknown>>('submit_practice_answer', [mcqId, JSON.stringify({ answer: 'A' }), 10]);
    expect(wrong.is_correct).toBe(false);
    expect(wrong.correct_answer).toEqual({ answer: 'C' });
    expect(wrong.explanation_md).toBe('Giải thích C');
    expect(wrong.xp_earned).toBe(0);
    const right = await t.rpc<Record<string, unknown>>('submit_practice_answer', [mcqId, JSON.stringify({ answer: 'c' }), 10]);
    expect(right.is_correct).toBe(true);
    expect(right.xp_earned).toBe(5);
  });

  test('chấm Đúng/Sai theo số ý đúng', async () => {
    await t.as(student);
    const r = await t.rpc<{ is_correct: boolean; score_ratio: number }>('submit_practice_answer', [
      tfId, JSON.stringify({ a: true, b: true, c: true, d: false }), 0,
    ]);
    expect(r.is_correct).toBe(false);
    expect(Number(r.score_ratio)).toBe(0.5);
  });

  test('XP chỉ cộng lần đúng đầu tiên trong ngày', async () => {
    await t.as(student);
    const a = await t.rpc<{ xp_earned: number }>('submit_practice_answer', [tfId, JSON.stringify({ a: true, b: true, c: false, d: false }), 0]);
    const b = await t.rpc<{ xp_earned: number }>('submit_practice_answer', [tfId, JSON.stringify({ a: true, b: true, c: false, d: false }), 0]);
    expect(a.xp_earned).toBe(12);
    expect(b.xp_earned).toBe(0);
  });

  test.each([
    ['mcq', { answer: 'E' }],
    ['mcq', {}],
    ['tf', { a: true, b: true, c: false }],
    ['tf', { a: 'true', b: true, c: false, d: false }],
  ])('từ chối bài làm sai định dạng (%s %j) — không cho dò đáp án', async (kind, value) => {
    await t.as(student);
    const msg = await t.rpcError('submit_practice_answer', [kind === 'mcq' ? mcqId : tfId, JSON.stringify(value), 0]);
    expect(msg).toMatch(/Hãy chọn|không hợp lệ/);
  });

  test('chế độ "câu làm sai" chỉ trả câu đã làm sai gần nhất', async () => {
    await t.as(student);
    await t.rpc('submit_practice_answer', [mcqId, JSON.stringify({ answer: 'A' }), 0]);
    await t.rpc('submit_practice_answer', [tfId, JSON.stringify({ a: true, b: true, c: false, d: false }), 0]);
    const topic = await t.topicId('10-F');
    await t.as(student);
    const rows = await t.q<{ id: string }>(
      `SELECT id FROM public.get_practice_questions($1, NULL, NULL, NULL, 'wrong_only', 50, NULL)`,
      [topic],
    );
    expect(rows.map((r) => r.id)).toEqual([mcqId]);
  });

  test('lịch sử luyện tập chỉ chủ sở hữu (và giáo viên) xem được', async () => {
    await t.as(student);
    await t.rpc('submit_practice_answer', [mcqId, JSON.stringify({ answer: 'A' }), 0]);
    const other = await t.createUser('student', 'hs.khac');
    await t.as(other);
    expect(await t.q(`SELECT * FROM public.practice_attempts`)).toEqual([]);
    await t.as(teacher);
    expect((await t.q(`SELECT * FROM public.practice_attempts`)).length).toBe(1);
  });
});

describe('Phân quyền xem đáp án', () => {
  test('học sinh không đọc được bảng đáp án', async () => {
    await t.as(student);
    expect(await t.q(`SELECT * FROM public.question_keys`)).toEqual([]);
    // RLS: câu lệnh sửa không tác động dòng nào
    expect(await t.q(`UPDATE public.question_keys SET explanation_md = 'x' RETURNING question_id`)).toEqual([]);
  });

  test('giáo viên đọc được bảng đáp án', async () => {
    await t.as(teacher);
    const rows = await t.q(`SELECT * FROM public.question_keys WHERE question_id = $1`, [mcqId]);
    expect(rows).toHaveLength(1);
  });

  test('khách chưa đăng nhập không gọi được RPC và không đọc được bảng', async () => {
    await t.asAnon();
    expect(await t.expectError(`SELECT public.get_exam_catalog()`)).toMatch(/permission denied/);
    expect(await t.expectError(`SELECT * FROM public.questions`)).toMatch(/permission denied/);
  });

  test('học sinh không gọi được RPC của giáo viên', async () => {
    await t.as(student);
    expect(await t.rpcError('teacher_import_questions', ['[]'])).toMatch(/Chỉ giáo viên/);
    const ex = await t.expectError(`SELECT public.publish_exam(gen_random_uuid())`);
    expect(ex).toMatch(/Chỉ giáo viên/);
  });

  test('học sinh không tự sửa điểm XP/vai trò trong hồ sơ', async () => {
    await t.as(student);
    expect(await t.expectError(`UPDATE public.profiles SET xp = 9999 WHERE id = auth.uid()`)).toMatch(/permission denied/);
    expect(await t.expectError(`UPDATE public.profiles SET role = 'teacher' WHERE id = auth.uid()`)).toMatch(/permission denied/);
  });

  test('tài khoản bị khóa hoặc chưa đổi mật khẩu không làm bài được', async () => {
    await t.asSuper();
    await t.q(`UPDATE public.profiles SET is_active = false WHERE id = $1`, [student]);
    await t.as(student);
    expect(await t.rpcError('submit_practice_answer', [mcqId, JSON.stringify({ answer: 'C' }), 0])).toMatch(/bị khóa/);
    await t.asSuper();
    await t.q(`UPDATE public.profiles SET is_active = true, must_change_password = true WHERE id = $1`, [student]);
    await t.as(student);
    expect(await t.rpcError('submit_practice_answer', [mcqId, JSON.stringify({ answer: 'C' }), 0])).toMatch(/đổi mật khẩu/);
  });

  test('câu thuộc đề giáo viên giao (chưa nộp) bị khóa luyện tập; nộp xong mới mở', async () => {
    const ex = await createTeacherExam(t, teacher);
    await t.as(student);
    expect(await t.rpcError('submit_practice_answer', [ex.q.m1, JSON.stringify({ answer: 'A' }), 0])).toMatch(
      /chưa làm xong/,
    );
    const attempt = await t.rpc<string>('start_exam_attempt', [ex.examId, 'ict']);
    await t.rpc('submit_exam_attempt', [attempt]);
    const r = await t.rpc<{ is_correct: boolean }>('submit_practice_answer', [ex.q.m1, JSON.stringify(KEYS.m1), 0]);
    expect(r.is_correct).toBe(true);
  });

  test('đang thi đề chính thức thì không luyện tập được câu của đề đó', async () => {
    await t.asSuper();
    const off = await t.one<{ exam_id: string; question_id: string }>(
      `SELECT e.id exam_id, eq.question_id FROM public.exams e JOIN public.exam_questions eq ON eq.exam_id = e.id
       WHERE e.exam_type = 'official' AND e.is_published AND eq.section = 'part1_mcq' ORDER BY e.slug, eq.order_index LIMIT 1`,
    );
    await t.as(student);
    await t.rpc('start_exam_attempt', [off.exam_id, 'ict']);
    expect(await t.rpcError('submit_practice_answer', [off.question_id, JSON.stringify({ answer: 'A' }), 0])).toMatch(
      /chưa làm xong/,
    );
  });
});
