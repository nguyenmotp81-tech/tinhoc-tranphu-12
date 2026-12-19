// Toàn vẹn nội dung câu hỏi/đáp án được nạp sẵn qua migrations (chỉ đọc).
import { readFileSync } from 'node:fs';
import { join } from 'node:path';
import { afterAll, beforeAll, expect, test } from 'vitest';
import { createDb, TestDb } from './harness';

let t: TestDb;
beforeAll(async () => {
  t = new TestDb(await createDb());
});
afterAll(async () => {
  await t.db.close();
});

test('mọi câu đang dùng có đáp án hợp lệ, phương án đủ 4, đề đủ điểm', async () => {
  const sql = readFileSync(join(__dirname, 'content-integrity.sql'), 'utf8');
  const issues = await t.q<{ kind: string; ref: string; detail: string }>(sql);
  expect(issues).toEqual([]);
});

test('4 đề chính thức đã xuất bản đúng cấu trúc 24 + 2 + 2 + 2 câu', async () => {
  const rows = await t.q<{ slug: string; p1: number; p2c: number; cs: number; ict: number }>(`
    SELECT e.slug,
      count(*) FILTER (WHERE eq.section = 'part1_mcq')::int p1,
      count(*) FILTER (WHERE eq.section = 'part2_common')::int p2c,
      count(*) FILTER (WHERE eq.section = 'part2_cs')::int cs,
      count(*) FILTER (WHERE eq.section = 'part2_ict')::int ict
    FROM public.exams e JOIN public.exam_questions eq ON eq.exam_id = e.id
    WHERE e.exam_type = 'official' AND e.is_published
    GROUP BY e.slug ORDER BY e.slug`);
  expect(rows.length).toBeGreaterThanOrEqual(4);
  for (const r of rows) expect([r.p1, r.p2c, r.cs, r.ict]).toEqual([24, 2, 2, 2]);
});
