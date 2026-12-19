// Chấm điểm từng câu (private.score_question) — thang điểm Bộ GD&ĐT.
import { afterAll, beforeAll, describe, expect, test } from 'vitest';
import { createDb, TestDb } from './harness';

let t: TestDb;
beforeAll(async () => {
  t = new TestDb(await createDb());
});
afterAll(async () => {
  await t.db.close();
});

async function score(type: 'mcq' | 'true_false_group', selected: unknown, correct: unknown) {
  return t.one<{ is_correct: boolean; score_ratio: string }>(
    `SELECT is_correct, score_ratio::text FROM private.score_question($1::public.question_type, $2::jsonb, $3::jsonb)`,
    [type, selected === null ? null : JSON.stringify(selected), correct === null ? null : JSON.stringify(correct)],
  );
}

describe('Trắc nghiệm 4 phương án', () => {
  test.each([
    [{ answer: 'B' }, { answer: 'B' }, true, '1.00'],
    [{ answer: 'b' }, { answer: 'B' }, true, '1.00'],
    [{ answer: 'A' }, { answer: 'B' }, false, '0.00'],
    [{}, { answer: 'B' }, false, '0.00'],
    [null, { answer: 'B' }, false, '0.00'],
    [{ answer: '' }, { answer: '' }, false, '0.00'],
  ])('chọn %j, đáp án %j → đúng=%s, tỉ lệ %s', async (sel, key, ok, ratio) => {
    const r = await score('mcq', sel, key);
    expect(r.is_correct).toBe(ok);
    expect(r.score_ratio).toBe(ratio);
  });
});

describe('Đúng/Sai 4 ý (1 ý 0.10 · 2 ý 0.25 · 3 ý 0.50 · 4 ý 1.00)', () => {
  const key = { a: true, b: false, c: true, d: false };
  test.each([
    [{ a: true, b: false, c: true, d: false }, true, '1.00'],
    [{ a: true, b: false, c: true, d: true }, false, '0.50'],
    [{ a: true, b: false, c: false, d: true }, false, '0.25'],
    [{ a: true, b: true, c: false, d: true }, false, '0.10'],
    [{ a: false, b: true, c: false, d: true }, false, '0.00'],
    // Bỏ trống một số ý: chỉ tính các ý đã chọn đúng
    [{ a: true }, false, '0.10'],
    [{ a: true, c: true }, false, '0.25'],
    [{}, false, '0.00'],
    // Giá trị không phải boolean không được tính
    [{ a: 'true', b: 'false', c: 'true', d: 'false' }, true, '1.00'],
    [{ a: 1, b: 0, c: 1, d: 0 }, false, '0.00'],
  ])('chọn %j → đúng=%s, tỉ lệ %s', async (sel, ok, ratio) => {
    const r = await score('true_false_group', sel, key);
    expect(r.is_correct).toBe(ok);
    expect(r.score_ratio).toBe(ratio);
  });
});
