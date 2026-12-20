// Phần thưởng "Luyện đề các tỉnh" theo nhóm: XP hoàn thành, sao, huy hiệu, nhiệm vụ,
// quyền đọc bảng hoàn thành và RPC tiến độ cho giáo viên.
import { afterAll, afterEach, beforeAll, beforeEach, describe, expect, test } from 'vitest';
import { createDb, TestDb } from './harness';

let t: TestDb;
let teacher: string;
let student: string;
let other: string;
let topic: string;

interface GroupQ {
  id: string;
  answer: Record<string, unknown>;
  wrong: Record<string, unknown>;
}

beforeAll(async () => {
  t = new TestDb(await createDb());
});
afterAll(async () => {
  await t.db.close();
});
beforeEach(async () => {
  await t.begin();
  teacher = await t.createUser('teacher', 'gv.nhom');
  student = await t.createUser('student', 'hs.nhom', { className: '12A1' });
  other = await t.createUser('student', 'hs.khac', { className: '12A2' });
  topic = await t.topicId('12-D');
});
afterEach(async () => {
  await t.rollback();
});

/** Câu của nhóm kèm đáp án đúng/sai (đọc bằng quyền quản trị chỉ để dựng dữ liệu). */
async function groupQuestions(groupNo: number): Promise<GroupQ[]> {
  await t.asSuper();
  const rows = await t.q<{ id: string; question_type: string; correct_answer: Record<string, unknown> }>(
    `SELECT q.id, q.question_type::text, qk.correct_answer
     FROM private.practice_group_map($1) m
     JOIN public.questions q ON q.id = m.question_id
     JOIN public.question_keys qk ON qk.question_id = q.id
     WHERE m.group_no = $2
     ORDER BY m.pos_no`,
    [topic, groupNo],
  );
  return rows.map((r) => {
    if (r.question_type === 'mcq') {
      const a = String(r.correct_answer.answer);
      return { id: r.id, answer: r.correct_answer, wrong: { answer: a === 'A' ? 'B' : 'A' } };
    }
    return { id: r.id, answer: r.correct_answer, wrong: { ...r.correct_answer, a: !r.correct_answer.a } };
  });
}

async function submit(uid: string, q: GroupQ, correct: boolean) {
  await t.as(uid);
  await t.rpc('submit_practice_answer', [q.id, JSON.stringify(correct ? q.answer : q.wrong), 15]);
}

/** Trong một giao dịch kiểm thử now() không đổi: lùi giờ các lượt cũ để lượt mới là "gần nhất". */
async function ageAttempts(uid: string) {
  await t.asSuper();
  await t.q(`UPDATE public.practice_attempts SET created_at = created_at - interval '1 hour' WHERE user_id = $1`, [uid]);
}

async function groupXp(uid: string) {
  await t.asSuper();
  const r = await t.one<{ s: number }>(
    `SELECT COALESCE(sum(amount), 0)::int AS s FROM public.xp_logs WHERE user_id = $1 AND source_type = 'practice_group'`,
    [uid],
  );
  return r.s;
}

async function myGroups(uid: string) {
  await t.as(uid);
  return t.q<{ group_no: number; answered_count: number; question_count: number; stars: number | null; best_stars: number | null }>(
    `SELECT group_no, answered_count, question_count, stars, best_stars FROM public.get_practice_groups($1)`,
    [topic],
  );
}

describe('Phần thưởng nhóm luyện đề', () => {
  test('nhóm chưa làm đủ thì chưa được thưởng', async () => {
    const qs = await groupQuestions(1);
    expect(qs.length).toBeGreaterThan(5);
    for (const q of qs.slice(0, qs.length - 1)) await submit(student, q, true);
    expect(await groupXp(student)).toBe(0);
    const g1 = (await myGroups(student)).find((g) => g.group_no === 1)!;
    expect(g1.answered_count).toBe(qs.length - 1);
    expect(g1.best_stars).toBeNull();
  });

  test('làm đúng hết: +40 XP hoàn thành, 3 sao (+30), nhiệm vụ và huy hiệu đầu tiên', async () => {
    const qs = await groupQuestions(1);
    for (const q of qs) await submit(student, q, true);

    expect(await groupXp(student)).toBe(70);
    const g1 = (await myGroups(student)).find((g) => g.group_no === 1)!;
    expect(g1.stars).toBe(3);
    expect(g1.best_stars).toBe(3);

    await t.as(student);
    const missions = await t.q<{ code: string; is_completed: boolean }>(
      `SELECT code, is_completed FROM public.ensure_daily_missions()`,
    );
    expect(missions.find((m) => m.code === 'PRACTICE_GROUP')?.is_completed).toBe(true);

    await t.asSuper();
    const badges = await t.q<{ code: string }>(
      `SELECT b.code FROM public.user_badges ub JOIN public.badges b ON b.id = ub.badge_id WHERE ub.user_id = $1`,
      [student],
    );
    expect(badges.map((b) => b.code)).toContain('PRACTICE_GROUP_1');

    // Làm lại cả nhóm không được thêm XP nhóm
    await ageAttempts(student);
    for (const q of qs.slice(0, 3)) await submit(student, q, true);
    expect(await groupXp(student)).toBe(70);
  });

  test('làm lại để lên sao chỉ cộng phần sao tăng thêm', async () => {
    const qs = await groupQuestions(1);
    const wrongCount = Math.ceil(qs.length * 0.45); // đúng ~55% → 1 sao
    const wrongs = qs.slice(0, wrongCount);
    for (const q of wrongs) await submit(student, q, false);
    for (const q of qs.slice(wrongCount)) await submit(student, q, true);

    let g1 = (await myGroups(student)).find((g) => g.group_no === 1)!;
    expect(g1.best_stars).toBe(1);
    expect(await groupXp(student)).toBe(50);

    await ageAttempts(student);
    for (const q of wrongs) await submit(student, q, true);
    g1 = (await myGroups(student)).find((g) => g.group_no === 1)!;
    expect(g1.best_stars).toBe(3);
    expect(await groupXp(student)).toBe(70);

    // Làm sai lại một câu: sao hiện tại giảm nhưng sao cao nhất và XP giữ nguyên
    await ageAttempts(student);
    await submit(student, wrongs[0], false);
    g1 = (await myGroups(student)).find((g) => g.group_no === 1)!;
    expect(g1.best_stars).toBe(3);
    expect(await groupXp(student)).toBe(70);
  });

  test('học sinh không tự ghi được bảng hoàn thành và chỉ đọc của mình', async () => {
    const qs = await groupQuestions(1);
    for (const q of qs) await submit(student, q, true);

    await t.as(other);
    const err = await t.expectError(
      `INSERT INTO public.practice_group_completions (user_id, topic_id, group_no, question_count, correct_count, stars, best_stars)
       VALUES ($1, $2, 2, 10, 10, 3, 3)`,
      [other, topic],
    );
    expect(err).toMatch(/permission denied/i);
    const seen = await t.q(`SELECT * FROM public.practice_group_completions`);
    expect(seen).toHaveLength(0);

    await t.as(student);
    const own = await t.q(`SELECT * FROM public.practice_group_completions`);
    expect(own).toHaveLength(1);
    const upd = await t.expectError(`UPDATE public.practice_group_completions SET best_stars = 0`);
    expect(upd).toMatch(/permission denied/i);
  });

  test('giáo viên xem tiến độ từng học sinh, lọc theo lớp; học sinh bị từ chối', async () => {
    const qs = await groupQuestions(1);
    for (const q of qs) await submit(student, q, true);

    await t.as(teacher);
    const all = await t.rpc<{
      classes: string[];
      topics: { topic_id: string; group_count: number }[];
      total_groups: number;
      students: { student_id: string; groups_completed: number; stars: number; topics: Record<string, { done: number; stars: number }> }[];
    }>('get_students_practice_group_progress', [null]);
    expect(all.classes).toEqual(expect.arrayContaining(['12A1', '12A2']));
    expect(all.total_groups).toBeGreaterThan(0);
    expect(all.topics.find((x) => x.topic_id === topic)?.group_count).toBeGreaterThan(0);
    const me = all.students.find((s) => s.student_id === student)!;
    expect(me.groups_completed).toBe(1);
    expect(me.stars).toBe(3);
    expect(me.topics[topic]).toEqual({ done: 1, stars: 3 });
    expect(JSON.stringify(all)).not.toContain('@');

    const a2 = await t.rpc<{ students: { student_id: string }[] }>('get_students_practice_group_progress', ['12A2']);
    expect(a2.students.map((s) => s.student_id)).toEqual([other]);

    await t.as(student);
    const denied = await t.rpcError('get_students_practice_group_progress', [null]);
    expect(denied).toMatch(/giáo viên/);
  });
});
