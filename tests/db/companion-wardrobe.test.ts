// Tủ đồ nhân vật đồng hành: nhân vật mới, danh mục món đồ, lưu bộ đồ có kiểm tra cấp.
import { afterAll, afterEach, beforeAll, beforeEach, describe, expect, test } from 'vitest';
import { createDb, TestDb } from './harness';
import { WARDROBE_ITEMS } from '../../src/features/gamification/wardrobe';
import { COMPANION_KINDS } from '../../src/features/gamification/services/gamificationService';

let t: TestDb;
let student: string;

beforeAll(async () => {
  t = new TestDb(await createDb());
});
afterAll(async () => {
  await t.db.close();
});
beforeEach(async () => {
  await t.begin();
  student = await t.createUser('student', 'hs.tudo', { className: '12A1' });
});
afterEach(async () => {
  await t.rollback();
});

async function setLevel(uid: string, level: number) {
  await t.asSuper();
  await t.q(`UPDATE public.profiles SET level = $2 WHERE id = $1`, [uid, level]);
}

async function outfitOf(uid: string) {
  await t.asSuper();
  const r = await t.one<{ o: Record<string, string> }>(
    `SELECT companion_outfit AS o FROM public.profiles WHERE id = $1`,
    [uid],
  );
  return r.o;
}

describe('tủ đồ nhân vật', () => {
  test('danh mục máy chủ trùng với danh mục trên app', async () => {
    await t.as(student);
    const rows = await t.q<{ id: string; slot: string; unlock_level: number }>(
      `SELECT id, slot, unlock_level FROM public.companion_items ORDER BY id`,
    );
    const app = WARDROBE_ITEMS.map((i) => ({ id: i.id, slot: i.slot, unlock_level: i.unlockLevel })).sort(
      (a, b) => (a.id < b.id ? -1 : 1),
    );
    expect(rows).toEqual(app);
  });

  test('chọn được cả 12 nhân vật', async () => {
    await t.as(student);
    for (const kind of COMPANION_KINDS) {
      expect(await t.rpc('set_my_companion', [kind])).toBe(kind);
    }
    expect(await t.rpcError('set_my_companion', ['dragon'])).toMatch(/không hợp lệ/);
  });

  test('lưu bộ đồ đã mở khóa, bỏ ô trống', async () => {
    await t.as(student);
    const saved = await t.rpc('set_my_companion_outfit', [
      JSON.stringify({ hat: 'hat_flower', neck: 'neck_bow', glasses: null, color: 'color_pink', bg: 'bg_hearts' }),
    ]);
    expect(saved).toEqual({ hat: 'hat_flower', neck: 'neck_bow', color: 'color_pink', bg: 'bg_hearts' });
    expect(await outfitOf(student)).toEqual(saved);
  });

  test('từ chối món chưa mở khóa, sai ô hoặc không tồn tại', async () => {
    await t.as(student);
    expect(await t.rpcError('set_my_companion_outfit', [JSON.stringify({ hat: 'hat_tiara' })])).toMatch(/cấp 5/);
    expect(await t.rpcError('set_my_companion_outfit', [JSON.stringify({ hat: 'neck_bow' })])).toMatch(/không hợp lệ/);
    expect(await t.rpcError('set_my_companion_outfit', [JSON.stringify({ hat: 'hat_gold' })])).toMatch(/không hợp lệ/);
    expect(await t.rpcError('set_my_companion_outfit', [JSON.stringify({ shoes: 'hat_cap' })])).toMatch(/không hợp lệ/);
    expect(await t.rpcError('set_my_companion_outfit', [JSON.stringify(['hat_cap'])])).toMatch(/không hợp lệ/);

    await setLevel(student, 5);
    await t.as(student);
    expect(await t.rpc('set_my_companion_outfit', [JSON.stringify({ hat: 'hat_tiara' })])).toEqual({ hat: 'hat_tiara' });
  });

  test('học sinh không tự ghi bộ đồ hay danh mục', async () => {
    await t.as(student);
    expect(
      await t.expectError(`UPDATE public.profiles SET companion_outfit = '{"hat":"hat_tiara"}' WHERE id = $1`, [
        student,
      ]),
    ).toMatch(/permission denied/);
    expect(
      await t.expectError(`INSERT INTO public.companion_items (id, slot, name, unlock_level) VALUES ('x','hat','x',1)`),
    ).toMatch(/permission denied/);
  });
});
