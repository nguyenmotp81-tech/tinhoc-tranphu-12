// Game hoá: XP, cấp độ, huy hiệu, nhiệm vụ hằng ngày, bảng xếp hạng, nhân vật đồng hành.
import { afterAll, afterEach, beforeAll, beforeEach, describe, expect, test } from 'vitest';
import { randomUUID } from 'node:crypto';
import { createDb, TestDb } from './harness';
import { answerAll, createTeacherExam } from './fixtures';

let t: TestDb;
let teacher: string;
let student: string;

interface Bank {
  id: string;
  answer: unknown;
  wrong: unknown;
}

beforeAll(async () => {
  t = new TestDb(await createDb());
});
afterAll(async () => {
  await t.db.close();
});
beforeEach(async () => {
  await t.begin();
  teacher = await t.createUser('teacher', 'gv.game');
  student = await t.createUser('student', 'hs.game', { className: '12A1' });
});
afterEach(async () => {
  await t.rollback();
});

/** Lấy n câu trắc nghiệm đã xuất bản của một chủ đề kèm đáp án đúng/sai (chỉ dùng để dựng dữ liệu). */
async function mcqBank(topicCode: string, n: number): Promise<Bank[]> {
  await t.asSuper();
  const rows = await t.q<{ id: string; answer: string }>(
    `SELECT q.id, qk.correct_answer->>'answer' AS answer
     FROM public.questions q
     JOIN public.question_keys qk ON qk.question_id = q.id
     JOIN public.topics tp ON tp.id = q.topic_id
     WHERE tp.code = $1 AND q.question_type = 'mcq' AND q.is_published AND NOT q.is_archived
     ORDER BY q.id LIMIT $2`,
    [topicCode, n],
  );
  expect(rows.length).toBe(n);
  return rows.map((r) => ({
    id: r.id,
    answer: { answer: r.answer },
    wrong: { answer: r.answer === 'A' ? 'B' : 'A' },
  }));
}

async function answer(uid: string, q: Bank, correct = true) {
  await t.as(uid);
  return t.rpc<{ is_correct: boolean; xp_earned: number }>('submit_practice_answer', [
    q.id,
    JSON.stringify(correct ? q.answer : q.wrong),
    20,
  ]);
}

async function profile(uid: string) {
  await t.asSuper();
  return t.one<{ xp: number; level: number }>(`SELECT xp, level FROM public.profiles WHERE id = $1`, [uid]);
}

async function earned(uid: string): Promise<string[]> {
  await t.asSuper();
  const rows = await t.q<{ code: string }>(
    `SELECT b.code FROM public.user_badges ub JOIN public.badges b ON b.id = ub.badge_id WHERE ub.user_id = $1 ORDER BY b.code`,
    [uid],
  );
  return rows.map((r) => r.code);
}

async function missions(uid: string) {
  await t.as(uid);
  const rows = await t.q<{ id: string; code: string; current_count: number; is_completed: boolean; is_claimed: boolean }>(
    `SELECT id, code, current_count, is_completed, is_claimed FROM public.ensure_daily_missions()`,
  );
  return Object.fromEntries(rows.map((r) => [r.code, r]));
}

async function awardXp(uid: string, amount: number, daysAgo = 0) {
  await t.asSuper();
  const tag = randomUUID();
  await t.q(`SELECT private.award_xp($1, 'practice', $3, $2)`, [uid, amount, tag]);
  if (daysAgo > 0) {
    await t.q(`UPDATE public.xp_logs SET created_at = now() - make_interval(days => $2) WHERE source_id = $1`, [tag, daysAgo]);
  }
}

describe('Danh mục', () => {
  test('6 cấp độ, 12 huy hiệu, 6 nhiệm vụ hằng ngày', async () => {
    await t.asSuper();
    const levels = await t.q<{ title: string }>(`SELECT title FROM public.levels ORDER BY level`);
    expect(levels.map((l) => l.title)).toEqual([
      'Tân binh Tin học',
      'Người khám phá',
      'Chiến binh tri thức',
      'Cao thủ Tin học',
      'Bậc thầy Tin học',
      'Nhà chinh phục',
    ]);
    const badges = await t.q<{ name: string }>(`SELECT name FROM public.badges ORDER BY name`);
    expect(badges.map((b) => b.name).sort()).toEqual(
      [
        'Ngày đầu tiên',
        'Chăm chỉ 7 ngày',
        'Hoàn thành 5 chủ đề',
        'Bậc thầy trắc nghiệm',
        'Chuyên gia HTML/CSS',
        'Cao thủ Python',
        'Chinh phục đề thi',
        'Tiến bộ vượt bậc',
        'Khởi động luyện đề',
        'Chinh phục 10 nhóm',
        'Phủ kín một chủ đề',
        'Bậc thầy 3 sao',
      ].sort(),
    );
    const m = await missions(student);
    expect(Object.keys(m).sort()).toEqual(['ANSWER_10', 'FINISH_1_EXAM', 'PRACTICE_GROUP', 'PRACTICE_SET', 'READ_1_LESSON', 'REVIEW_WRONG']);
  });
});

describe('XP chỉ đến từ hoạt động thật', () => {
  test('mở trang chủ, nhiệm vụ, bảng xếp hạng, xem bài nhiều lần: không có XP', async () => {
    await t.asSuper();
    const lesson = await t.one<{ id: string }>(
      `SELECT l.id FROM public.lessons l JOIN public.topics tp ON tp.id = l.topic_id
       WHERE l.is_published AND tp.is_published ORDER BY l.id LIMIT 1`,
    );
    await t.as(student);
    for (let i = 0; i < 3; i++) {
      await t.rpc('get_student_home');
      await t.q(`SELECT * FROM public.ensure_daily_missions()`);
      await t.rpc('get_leaderboard_v2', ['weekly', 'school', 10]);
      await t.rpc('mark_lesson_viewed', [lesson.id]);
    }
    expect((await profile(student)).xp).toBe(0);
    await t.asSuper();
    const logs = await t.one<{ n: number }>(`SELECT count(*)::int n FROM public.xp_logs WHERE user_id = $1`, [student]);
    expect(logs.n).toBe(0);
    expect(await earned(student)).toEqual([]);
    const home = await t.as(student).then(() => t.rpc<{ streak_days: number; studied_today: boolean }>('get_student_home'));
    expect(home.streak_days).toBe(0);
    expect(home.studied_today).toBe(false);
  });

  test('học sinh không tự sửa được XP, cấp độ, nhân vật bằng truy vấn trực tiếp', async () => {
    await t.as(student);
    expect(await t.expectError(`UPDATE public.profiles SET companion = 'code' WHERE id = auth.uid()`)).toMatch(
      /permission denied/,
    );
    expect(await t.expectError(`INSERT INTO public.user_badges (user_id, badge_id) SELECT auth.uid(), id FROM public.badges LIMIT 1`)).toMatch(
      /permission denied/,
    );
    expect(await t.expectError(`SELECT private.award_xp(auth.uid(), 'practice', NULL, 100)`)).toMatch(/permission denied/);
  });
});

describe('Luyện tập, nhiệm vụ và huy hiệu đầu tiên', () => {
  test('câu đúng đầu tiên → XP câu hỏi + huy hiệu "Ngày đầu tiên" (+30); nhiệm vụ Làm 10 câu tăng', async () => {
    const [q] = await mcqBank('12-B', 1);
    const r = await answer(student, q);
    expect(r.is_correct).toBe(true);
    expect(r.xp_earned).toBeGreaterThan(0);
    expect(await earned(student)).toEqual(['FIRST_DAY']);
    expect((await profile(student)).xp).toBe(r.xp_earned + 30);
    const m = await missions(student);
    expect(m.ANSWER_10.current_count).toBe(1);
    // câu sai cũng tính là đã làm
    const [q2] = await mcqBank('12-D', 1);
    await answer(student, q2, false);
    expect((await missions(student)).ANSWER_10.current_count).toBe(2);
  });

  test('10 câu khác nhau cùng chủ đề trong ngày → +15 XP một lần và hoàn thành nhiệm vụ chủ đề', async () => {
    const bank = await mcqBank('12-A', 11);
    for (let i = 0; i < 9; i++) await answer(student, bank[i], i % 2 === 0);
    await t.asSuper();
    const before = await t.one<{ n: number }>(
      `SELECT count(*)::int n FROM public.xp_logs WHERE user_id = $1 AND source_type = 'practice' AND amount = 15 AND source_id = (SELECT id FROM public.topics WHERE code = '12-A')`,
      [student],
    );
    expect(before.n).toBe(0);
    expect((await missions(student)).PRACTICE_SET.is_completed).toBe(false);

    await answer(student, bank[9], false);
    await answer(student, bank[10]);
    await answer(student, bank[0]); // làm lại câu cũ
    await t.asSuper();
    const after = await t.one<{ n: number }>(
      `SELECT count(*)::int n FROM public.xp_logs WHERE user_id = $1 AND source_type = 'practice' AND amount = 15 AND source_id = (SELECT id FROM public.topics WHERE code = '12-A')`,
      [student],
    );
    expect(after.n).toBe(1);
    const m = await missions(student);
    expect(m.PRACTICE_SET.is_completed).toBe(true);
    expect(m.ANSWER_10.is_completed).toBe(true);
  });

  test('ôn tập câu sai chỉ tính khi câu đó sai ở ngày trước', async () => {
    const [a, b] = await mcqBank('12-G', 2);
    // a: sai từ hôm qua
    await answer(student, a, false);
    await t.asSuper();
    await t.q(`UPDATE public.practice_attempts SET created_at = now() - interval '1 day' WHERE user_id = $1 AND question_id = $2`, [
      student,
      a.id,
    ]);
    // b: sai rồi đúng ngay trong hôm nay → không tính
    await answer(student, b, false);
    await answer(student, b, true);
    expect((await missions(student)).REVIEW_WRONG.current_count).toBe(0);
    await answer(student, a, true);
    expect((await missions(student)).REVIEW_WRONG.current_count).toBe(1);
  });

  test('nhận thưởng nhiệm vụ: chưa xong thì bị từ chối, xong thì +XP đúng một lần', async () => {
    const bank = await mcqBank('11-F', 10);
    let m = await missions(student);
    expect(await t.rpcError('claim_daily_mission', [m.ANSWER_10.id])).toMatch(/chưa hoàn thành/);
    for (const q of bank) await answer(student, q);
    m = await missions(student);
    const xpBefore = (await profile(student)).xp;
    await t.as(student);
    const r1 = await t.rpc<{ claimed: boolean; xp_earned: number }>('claim_daily_mission', [m.ANSWER_10.id]);
    expect(r1).toEqual({ claimed: true, xp_earned: 30 });
    const r2 = await t.rpc<{ claimed: boolean; xp_earned: number }>('claim_daily_mission', [m.ANSWER_10.id]);
    expect(r2.claimed).toBe(false);
    expect((await profile(student)).xp).toBe(xpBefore + 30);
    // học sinh khác không nhận hộ được
    const other = await t.createUser('student', 'hs.khac');
    await t.as(other);
    expect(await t.rpcError('claim_daily_mission', [m.ANSWER_10.id])).toMatch(/Không tìm thấy/);
  });
});

describe('Cấp độ', () => {
  test('lên cấp đúng mốc XP', async () => {
    await awardXp(student, 299);
    expect((await profile(student)).level).toBe(1);
    await awardXp(student, 1);
    expect((await profile(student)).level).toBe(2);
    await awardXp(student, 8700);
    expect((await profile(student)).level).toBe(6);
    await t.as(student);
    const home = await t.rpc<{ level_title: string; next_level: number | null }>('get_student_home');
    expect(home.level_title).toBe('Nhà chinh phục');
    expect(home.next_level).toBeNull();
  });
});

describe('Huy hiệu theo luật', () => {
  test('Chăm chỉ 7 ngày theo chuỗi dài nhất; thưởng XP chỉ một lần', async () => {
    await t.asSuper();
    await t.q(`UPDATE public.profiles SET longest_streak = 7, streak_days = 2, last_active_date = private.today_vn() WHERE id = $1`, [student]);
    await t.q(`SELECT private.check_badges($1, false)`, [student]);
    await t.q(`SELECT private.check_badges($1, false)`, [student]);
    expect(await earned(student)).toEqual(['FIRST_DAY', 'STREAK_7']);
    expect((await profile(student)).xp).toBe(30 + 80);
  });

  test('Hoàn thành 5 chủ đề: cần đủ mọi bài của 5 chủ đề', async () => {
    await t.asSuper();
    const topics = await t.q<{ id: string }>(
      `SELECT tp.id FROM public.topics tp WHERE tp.is_published
         AND EXISTS (SELECT 1 FROM public.lessons l WHERE l.topic_id = tp.id AND l.is_published)
       ORDER BY tp.code LIMIT 5`,
    );
    expect(topics.length).toBe(5);
    const done = async (topicIds: string[]) => {
      await t.q(
        `INSERT INTO public.lesson_progress (user_id, lesson_id, status, completed_at, last_viewed_at)
         SELECT $1, l.id, 'completed', now(), now() FROM public.lessons l
         WHERE l.topic_id = ANY($2::uuid[]) AND l.is_published
         ON CONFLICT (user_id, lesson_id) DO UPDATE SET status = 'completed'`,
        [student, topicIds],
      );
      await t.q(`SELECT private.check_badges($1, false)`, [student]);
    };
    await done(topics.slice(0, 4).map((x) => x.id));
    expect(await earned(student)).not.toContain('TOPICS_5');
    await done([topics[4].id]);
    expect(await earned(student)).toContain('TOPICS_5');
  });

  test('Chuyên gia HTML/CSS: 30 câu đúng và tỉ lệ ≥ 80% theo lần làm gần nhất', async () => {
    const bank = await mcqBank('12-F', 38);
    for (let i = 30; i < 38; i++) await answer(student, bank[i], false);
    await t.asSuper();
    await t.q(`UPDATE public.practice_attempts SET created_at = now() - interval '1 hour' WHERE user_id = $1`, [student]);
    for (let i = 0; i < 29; i++) await answer(student, bank[i]);
    expect(await earned(student)).not.toContain('HTML_CSS_EXPERT');
    await answer(student, bank[29]);
    // 30/38 = 79% → chưa đạt
    expect(await earned(student)).not.toContain('HTML_CSS_EXPERT');
    await answer(student, bank[30]);
    // 31/38 = 81.6% → đạt
    expect(await earned(student)).toContain('HTML_CSS_EXPERT');
    expect(await earned(student)).not.toContain('PYTHON_MASTER');
  });

  test('Chinh phục đề thi, Tiến bộ vượt bậc và XP tiến bộ (quy về thang 10)', async () => {
    const ex1 = await createTeacherExam(t, teacher, { slug: 'de-game-1' });
    const ex2 = await createTeacherExam(t, teacher, { slug: 'de-game-2' });
    const ex3 = await createTeacherExam(t, teacher, { slug: 'de-game-3' });

    // Đề 1: chỉ đúng câu m1 → 0,25/3 điểm ≈ 0,83/10
    await t.as(student);
    const a1 = await t.rpc<string>('start_exam_attempt', [ex1.examId, 'ict']);
    await t.rpc('save_exam_answer', [a1, ex1.q.m1, JSON.stringify({ answer: 'A' })]);
    await t.rpc('submit_exam_attempt', [a1]);
    expect(await earned(student)).not.toContain('EXAM_CONQUEROR');
    await t.asSuper();
    await t.q(`UPDATE public.exam_attempts SET started_at = started_at - interval '1 day', submitted_at = submitted_at - interval '1 day' WHERE id = $1`, [a1]);

    // Đề 2: đúng hết → 10/10 → tiến bộ +30 XP, 2 huy hiệu
    await t.as(student);
    const a2 = await t.rpc<string>('start_exam_attempt', [ex2.examId, 'ict']);
    await answerAll(t, a2, ex2, 'ict');
    await t.rpc('submit_exam_attempt', [a2]);
    const codes = await earned(student);
    expect(codes).toContain('EXAM_CONQUEROR');
    expect(codes).toContain('BIG_PROGRESS');
    await t.asSuper();
    const prog = await t.q<{ amount: number }>(`SELECT amount FROM public.xp_logs WHERE user_id = $1 AND source_type = 'progress'`, [student]);
    expect(prog.map((p) => p.amount)).toEqual([30]);

    // Làm lại đề 1 (lượt 2) điểm cao: không có XP tiến bộ
    await t.as(student);
    const a1b = await t.rpc<string>('start_exam_attempt', [ex1.examId, 'ict']);
    await answerAll(t, a1b, ex1, 'ict');
    await t.rpc('submit_exam_attempt', [a1b]);
    // Đề 3 điểm thấp hơn đề 2: không có XP tiến bộ
    await t.as(student);
    const a3 = await t.rpc<string>('start_exam_attempt', [ex3.examId, 'ict']);
    await t.rpc('save_exam_answer', [a3, ex3.q.m1, JSON.stringify({ answer: 'A' })]);
    await t.rpc('submit_exam_attempt', [a3]);
    await t.asSuper();
    const prog2 = await t.one<{ n: number }>(`SELECT count(*)::int n FROM public.xp_logs WHERE user_id = $1 AND source_type = 'progress'`, [student]);
    expect(prog2.n).toBe(1);
  });
});

describe('XP nhiệm vụ giáo viên giao', () => {
  test('hoàn thành đề được giao → +20 XP một lần', async () => {
    const ex = await createTeacherExam(t, teacher);
    await t.as(teacher);
    await t.rpc('teacher_assign_exam', [ex.examId, 'Bài giao', '', null, '12A1', null]);
    await t.as(student);
    const a = await t.rpc<string>('start_exam_attempt', [ex.examId, 'ict']);
    await answerAll(t, a, ex, 'ict');
    await t.rpc('submit_exam_attempt', [a]);
    const b = await t.rpc<string>('start_exam_attempt', [ex.examId, 'ict']);
    await t.rpc('submit_exam_attempt', [b]);
    await t.asSuper();
    const rows = await t.q<{ amount: number }>(`SELECT amount FROM public.xp_logs WHERE user_id = $1 AND source_type = 'assignment'`, [student]);
    expect(rows.map((r) => r.amount)).toEqual([20]);
  });
});

describe('Bảng xếp hạng', () => {
  test('tuần, toàn thời gian, lớp; không lộ id/email; học sinh 0 XP không bị liệt kê', async () => {
    const b = await t.createUser('student', 'hs.b', { className: '12a1' });
    const c = await t.createUser('student', 'hs.c', { className: '12B2' });
    const d = await t.createUser('student', 'hs.d', { className: '12A1' }); // chưa học
    await awardXp(student, 100);
    await awardXp(b, 300);
    await awardXp(c, 200);
    await awardXp(c, 900, 30); // XP cũ, không tính tuần này

    await t.as(student);
    const week = await t.rpc<{ rows: { display_name: string; value: number; rank: number; is_me: boolean }[]; me: { rank: number; in_top: boolean }; participants: number }>(
      'get_leaderboard_v2',
      ['weekly', 'school', 10],
    );
    expect(week.rows.map((r) => [r.display_name, r.value, r.rank])).toEqual([
      ['hs.b', 300, 1],
      ['hs.c', 200, 2],
      ['hs.game', 100, 3],
    ]);
    expect(week.me).toMatchObject({ rank: 3, in_top: true });
    expect(week.participants).toBe(3);
    expect(JSON.stringify(week)).not.toMatch(/@test\.local|"id"|user_id/);
    expect(week.rows.find((r) => r.display_name === 'hs.d')).toBeUndefined();

    const all = await t.rpc<{ rows: { display_name: string; value: number }[] }>('get_leaderboard_v2', ['all_time', 'school', 10]);
    expect(all.rows[0]).toMatchObject({ display_name: 'hs.c', value: 1100 });

    const cls = await t.rpc<{ rows: { display_name: string }[]; class_name: string }>('get_leaderboard_v2', ['weekly', 'class', 10]);
    expect(cls.class_name).toBe('12A1');
    expect(cls.rows.map((r) => r.display_name)).toEqual(['hs.b', 'hs.game']);

    // học sinh chưa học: có dòng "me" với khoảng cách tới top, không có hạng
    await t.as(d);
    const dw = await t.rpc<{ me: { rank: number | null; value: number; in_top: boolean; gap_to_top: number } }>('get_leaderboard_v2', [
      'weekly',
      'school',
      3,
    ]);
    expect(dw.me).toEqual({ rank: null, value: 0, in_top: false, gap_to_top: 101 });
  });

  test('tiến bộ nhiều nhất so với tuần trước; lớp chưa khai báo thì báo cần khai báo', async () => {
    const b = await t.createUser('student', 'hs.b');
    await awardXp(student, 500, 7); // tuần trước nhiều
    await awardXp(student, 100);
    await awardXp(b, 50, 7);
    await awardXp(b, 250);
    await t.as(b);
    const imp = await t.rpc<{ rows: { display_name: string; value: number }[]; most_improved: { display_name: string; value: number; is_me: boolean } }>(
      'get_leaderboard_v2',
      ['improved', 'school', 10],
    );
    expect(imp.rows).toEqual([expect.objectContaining({ display_name: 'hs.b', value: 200 })]);
    expect(imp.most_improved).toMatchObject({ display_name: 'hs.b', value: 200, is_me: true });
    const cls = await t.rpc<{ need_class: boolean; rows: unknown[] }>('get_leaderboard_v2', ['weekly', 'class', 10]);
    expect(cls).toMatchObject({ need_class: true, rows: [] });
    expect(await t.rpcError('get_leaderboard_v2', ['monthly', 'school', 10])).toMatch(/không hợp lệ/);
  });

  test('khách chưa đăng nhập không gọi được', async () => {
    await t.asAnon();
    expect(await t.expectError(`SELECT public.get_leaderboard_v2('weekly','school',10)`)).toMatch(/permission denied/);
    expect(await t.expectError(`SELECT public.get_student_home()`)).toMatch(/permission denied/);
  });
});

describe('Nhân vật đồng hành và trang chủ', () => {
  test('chọn nhân vật hợp lệ; trang chủ trả đủ thông tin', async () => {
    await t.as(student);
    expect(await t.rpc('set_my_companion', ['pixel'])).toBe('pixel');
    expect(await t.rpcError('set_my_companion', ['dragon'])).toMatch(/không hợp lệ/);
    const [q] = await mcqBank('12-B', 1);
    await answer(student, q);
    await t.as(student);
    const home = await t.rpc<Record<string, unknown> & { badges: { code: string; earned_at: string | null }[] }>('get_student_home');
    expect(home).toMatchObject({
      companion: 'pixel',
      level: 1,
      level_title: 'Tân binh Tin học',
      next_level: 2,
      next_level_min_xp: 300,
      streak_days: 1,
      studied_today: true,
    });
    expect(home.badges).toHaveLength(12);
    expect(home.badges.find((b) => b.code === 'FIRST_DAY')?.earned_at).toBeTruthy();
    expect(Number(home.today_xp)).toBe(Number(home.xp));
  });
});

describe('Chọn nhân vật khi bắt đầu học', () => {
  test('tài khoản mới chưa chọn; chọn xong ghi thời điểm, đổi lại không mất mốc', async () => {
    const read = async () => {
      await t.asSuper();
      return t.one<{ companion: string; chosen: string | null }>(
        `SELECT companion, companion_chosen_at::text AS chosen FROM public.profiles WHERE id = $1`,
        [student],
      );
    };
    expect((await read()).chosen).toBeNull();
    await t.as(student);
    for (const kind of ['panda', 'capy', 'duck', 'bunny']) {
      expect(await t.rpc('set_my_companion', [kind])).toBe(kind);
    }
    const first = await read();
    expect(first.companion).toBe('bunny');
    expect(first.chosen).not.toBeNull();
    await t.as(student);
    await t.rpc('set_my_companion', ['bit']);
    expect(await read()).toEqual({ companion: 'bit', chosen: first.chosen });
  });

  test('học sinh không tự ghi cột đã chọn bằng truy vấn trực tiếp', async () => {
    await t.as(student);
    expect(
      await t.expectError(`UPDATE public.profiles SET companion_chosen_at = now() WHERE id = auth.uid()`),
    ).toMatch(/permission denied/);
  });
});
