// Giai đoạn 6: Dashboard giáo viên — phân tích tổng quan, hồ sơ chi tiết học sinh,
// gợi ý hỗ trợ tự động và giao nhiệm vụ đa đối tượng (bài lý thuyết / luyện tập / đề thi).
import { afterAll, afterEach, beforeAll, beforeEach, describe, expect, test } from 'vitest';
import { createDb, TestDb } from './harness';
import { answerAll, createTeacherExam } from './fixtures';

let t: TestDb;
let teacher: string;
let hs1: string;
let hs2: string;
let hs3: string;

beforeAll(async () => {
  t = new TestDb(await createDb());
});
afterAll(async () => {
  await t.db.close();
});
beforeEach(async () => {
  await t.begin();
  teacher = await t.createUser('teacher', 'gv.dash');
  hs1 = await t.createUser('student', 'hs.dash1', { className: '12A1' });
  hs2 = await t.createUser('student', 'hs.dash2', { className: '12A1' });
  hs3 = await t.createUser('student', 'hs.dash3', { className: '12A2' });
});
afterEach(async () => {
  await t.rollback();
});

async function pickMcq(topicCode: string, limit: number) {
  await t.asSuper();
  const rows = await t.q<{ id: string; answer: string }>(
    `SELECT q.id, qk.correct_answer->>'answer' AS answer
     FROM public.questions q
     JOIN public.question_keys qk ON qk.question_id = q.id
     JOIN public.topics tp ON tp.id = q.topic_id
     WHERE tp.code = $1 AND q.question_type = 'mcq' AND q.is_published AND NOT q.is_archived
     ORDER BY q.id LIMIT $2`,
    [topicCode, limit],
  );
  return rows.map((r) => ({
    id: r.id,
    right: { answer: r.answer },
    wrong: { answer: r.answer === 'A' ? 'B' : 'A' },
  }));
}

describe('Phân quyền RPC Dashboard giáo viên', () => {
  test('học sinh và anon không thể gọi các RPC thống kê/giao bài của giáo viên', async () => {
    await t.as(hs1);
    expect(await t.rpcError('get_teacher_analytics', [null])).toMatch(/Chỉ giáo viên/);
    expect(await t.rpcError('get_student_detail_report', [hs1])).toMatch(/Chỉ giáo viên/);
    expect(await t.rpcError('get_teacher_assignments', [null])).toMatch(/Chỉ giáo viên/);

    const topicId = await t.topicId('10-F');
    await t.as(hs1);
    expect(
      await t.rpcError('teacher_create_assignment', [
        'practice_topic',
        topicId,
        'Giao lậu',
        '',
        5,
        null,
        null,
        null,
      ]),
    ).toMatch(/Chỉ giáo viên/);

    await t.asAnon();
    expect(await t.expectError(`SELECT public.get_teacher_analytics(NULL)`)).toMatch(
      /permission denied/,
    );
  });
});

describe('Tổng quan, Phân tích kết quả & Gợi ý hỗ trợ', () => {
  test('tính đúng số HS đã học / chưa học, đúng-sai, chủ đề yếu và lọc theo lớp', async () => {
    const qs = await pickMcq('10-F', 4);
    expect(qs.length).toBe(4);

    // hs1 (12A1): làm 4 câu (1 đúng, 3 sai = 25% -> yếu chủ đề 10-F)
    await t.as(hs1);
    await t.rpc('submit_practice_answer', [qs[0].id, JSON.stringify(qs[0].right), 15]);
    for (const q of qs.slice(1)) {
      await t.rpc('submit_practice_answer', [q.id, JSON.stringify(q.wrong), 15]);
    }
    // hs2 (12A1) và hs3 (12A2): chưa học gì

    await t.as(teacher);
    const all = await t.rpc<{
      summary: {
        student_count: number;
        active_students_count: number;
        inactive_students_count: number;
        total_practice_attempts: number;
        total_practice_correct: number;
        total_practice_wrong: number;
      };
      weekly_trend: unknown[];
      support_groups: {
        not_started: { student_id: string }[];
        weak_topics: { student_id: string; topic_code: string; accuracy: number }[];
      };
    }>('get_teacher_analytics', [null]);

    expect(all.summary.student_count).toBe(3);
    expect(all.summary.active_students_count).toBe(1);
    expect(all.summary.inactive_students_count).toBe(2);
    expect(all.summary.total_practice_attempts).toBe(4);
    expect(all.summary.total_practice_correct).toBe(1);
    expect(all.summary.total_practice_wrong).toBe(3);
    expect(all.weekly_trend.length).toBe(8);
    expect(all.support_groups.not_started.map((x) => x.student_id).sort()).toEqual(
      [hs2, hs3].sort(),
    );
    expect(all.support_groups.weak_topics).toEqual(
      expect.arrayContaining([
        expect.objectContaining({ student_id: hs1, topic_code: '10-F', accuracy: 25 }),
      ]),
    );

    // Lọc riêng lớp 12A1 chỉ có 2 HS (1 đã học, 1 chưa học)
    const cls = await t.rpc<{
      summary: { student_count: number; active_students_count: number; inactive_students_count: number };
    }>('get_teacher_analytics', ['12A1']);
    expect(cls.summary.student_count).toBe(2);
    expect(cls.summary.active_students_count).toBe(1);
    expect(cls.summary.inactive_students_count).toBe(1);
  });

  test('so sánh kết quả đề thi quy về thang 10', async () => {
    const ex = await createTeacherExam(t, teacher);
    await t.as(hs1);
    const att = await t.rpc<string>('start_exam_attempt', [ex.examId, 'ict']);
    await answerAll(t, att, ex, 'ict');
    await t.rpc('submit_exam_attempt', [att]);

    await t.as(teacher);
    const data = await t.rpc<{
      summary: { avg_exam_score: number | null };
      exam_comparison: { exam_id: string; submitted_count: number; avg_score: number; pass_rate: number }[];
    }>('get_teacher_analytics', ['12A1']);

    expect(data.summary.avg_exam_score).toBe(10);
    expect(data.exam_comparison).toHaveLength(1);
    expect(data.exam_comparison[0].submitted_count).toBe(1);
    expect(data.exam_comparison[0].avg_score).toBe(10);
    expect(data.exam_comparison[0].pass_rate).toBe(100);
  });
});

describe('Hồ sơ chi tiết từng học sinh', () => {
  test('trả đủ chủ đề, câu hay sai, lịch sử thi, tiến bộ tuần — không rò rỉ lesson_notes hay email', async () => {
    const qs = await pickMcq('10-F', 2);
    await t.as(hs1);
    // Làm sai cùng 1 câu 2 lần
    await t.rpc('submit_practice_answer', [qs[0].id, JSON.stringify(qs[0].wrong), 10]);
    await t.rpc('submit_practice_answer', [qs[0].id, JSON.stringify(qs[0].wrong), 10]);

    // Tạo ghi chú cá nhân riêng tư của học sinh
    await t.asSuper();
    const lesson = await t.one<{ id: string }>(
      `SELECT id FROM public.lessons WHERE is_published = true LIMIT 1`,
    );
    await t.as(hs1);
    await t.q(`INSERT INTO public.lesson_notes (user_id, lesson_id, content) VALUES ($1, $2, $3)`, [
      hs1,
      lesson.id,
      'GHI_CHU_RIENG_TU_BI_MAT',
    ]);

    await t.as(teacher);
    const report = await t.rpc<{
      student: Record<string, unknown>;
      topics_completed: unknown[];
      topics_incomplete: unknown[];
      frequent_wrong_questions: { question_id: string; wrong_count: number }[];
      weekly_progress: unknown[];
    }>('get_student_detail_report', [hs1]);

    expect(report.student.username).toBe('hs.dash1');
    expect(Object.keys(report.student)).not.toContain('email');
    expect(JSON.stringify(report)).not.toContain('GHI_CHU_RIENG_TU_BI_MAT');
    expect(JSON.stringify(report)).not.toContain('@test.local');
    expect(report.topics_incomplete.length).toBeGreaterThan(0);
    expect(report.frequent_wrong_questions[0]).toMatchObject({
      question_id: qs[0].id,
      wrong_count: 2,
    });
    expect(report.weekly_progress).toHaveLength(8);
  });
});

describe('Giao nhiệm vụ tổng hợp (Lý thuyết / Luyện tập / Đề thi)', () => {
  test('giao bài luyện tập cho nhóm 2 học sinh, đồng bộ tự động khi học sinh làm đủ câu', async () => {
    const topicId = await t.topicId('10-F');
    const qs = await pickMcq('10-F', 2);

    await t.as(teacher);
    const assignId = await t.rpc<string>('teacher_create_assignment', [
      'practice_topic',
      topicId,
      'Ôn tập Python nhóm 12A1',
      'Làm đủ 2 câu',
      2,
      null,
      null,
      [hs1, hs2],
    ]);

    // hs1 hoàn thành 2 câu luyện tập thuộc chủ đề 10-F
    await t.as(hs1);
    await t.rpc('submit_practice_answer', [qs[0].id, JSON.stringify(qs[0].right), 10]);
    await t.rpc('submit_practice_answer', [qs[1].id, JSON.stringify(qs[1].right), 10]);

    await t.as(teacher);
    const list = await t.rpc<
      { id: string; assigned_count: number; completed_count: number; pending_count: number }[]
    >('get_teacher_assignments', ['__CA_NHAN__']);
    const created = list.find((a) => a.id === assignId);
    expect(created).toBeDefined();
    expect(created?.assigned_count).toBe(2);
    expect(created?.completed_count).toBe(1);
    expect(created?.pending_count).toBe(1);

    const detail = await t.rpc<{
      submissions: { student_id: string; status: string }[];
    }>('teacher_get_assignment_detail', [assignId]);
    const statusMap = Object.fromEntries(detail.submissions.map((s) => [s.student_id, s.status]));
    expect(statusMap[hs1]).toBe('completed');
    expect(statusMap[hs2]).toBe('pending');
    expect(statusMap[hs3]).toBeUndefined();
  });

  test('giao bài lý thuyết cho cả lớp 12A1 chỉ tạo danh sách nộp cho 12A1', async () => {
    await t.asSuper();
    const lesson = await t.one<{ id: string }>(
      `SELECT l.id FROM public.lessons l JOIN public.topics tp ON tp.id = l.topic_id
       WHERE l.is_published = true AND tp.is_published = true LIMIT 1`,
    );

    await t.as(teacher);
    const assignId = await t.rpc<string>('teacher_create_assignment', [
      'lesson',
      lesson.id,
      'Đọc bài lý thuyết lớp 12A1',
      '',
      1,
      null,
      '12A1',
      null,
    ]);

    const detail = await t.rpc<{ submissions: { student_id: string }[] }>(
      'teacher_get_assignment_detail',
      [assignId],
    );
    expect(detail.submissions.map((s) => s.student_id).sort()).toEqual([hs1, hs2].sort());
  });
});
