// Bộ khung kiểm thử cơ sở dữ liệu: dựng Postgres trong bộ nhớ (PGlite), chạy
// toàn bộ supabase/migrations rồi cho mỗi bài kiểm thử chạy trong một giao dịch
// được hoàn tác (ROLLBACK) để các bài không ảnh hưởng lẫn nhau.
// Không kết nối tới Supabase thật.
import { readFileSync, readdirSync, existsSync, writeFileSync } from 'node:fs';
import { join, resolve } from 'node:path';
import { tmpdir } from 'node:os';
import { createHash } from 'node:crypto';
import { PGlite } from '@electric-sql/pglite';
import { pgcrypto } from '@electric-sql/pglite/contrib/pgcrypto';

const ROOT = resolve(__dirname, '..', '..');
const MIGRATIONS_DIR = join(ROOT, 'supabase', 'migrations');
const SHIM = join(__dirname, 'supabase-shim.sql');

function migrationFiles() {
  return readdirSync(MIGRATIONS_DIR)
    .filter((f) => f.endsWith('.sql'))
    .sort();
}

function cacheKey() {
  const h = createHash('sha1');
  h.update(readFileSync(SHIM));
  for (const f of migrationFiles()) h.update(f).update(readFileSync(join(MIGRATIONS_DIR, f)));
  return h.digest('hex').slice(0, 16);
}

/** Dựng CSDL đã chạy đủ migrations; lần sau dùng lại bản chụp trong thư mục tạm. */
export async function createDb(): Promise<PGlite> {
  const snap = join(tmpdir(), `tinhoc-pglite-${cacheKey()}.tar.gz`);
  if (existsSync(snap)) {
    const blob = new Blob([readFileSync(snap)]);
    const db = new PGlite({ extensions: { pgcrypto }, loadDataDir: blob });
    await db.waitReady;
    return db;
  }
  const db = new PGlite({ extensions: { pgcrypto } });
  await db.waitReady;
  await db.exec(readFileSync(SHIM, 'utf8'));
  for (const f of migrationFiles()) {
    try {
      await db.exec(readFileSync(join(MIGRATIONS_DIR, f), 'utf8').replace(/^\uFEFF/, ''));
    } catch (err) {
      throw new Error(`Migration ${f} lỗi: ${(err as Error).message}`);
    }
  }
  const dump = await db.dumpDataDir('gzip');
  writeFileSync(snap, Buffer.from(await dump.arrayBuffer()));
  return db;
}

export type Role = 'student' | 'teacher' | 'admin';

export class TestDb {
  constructor(public db: PGlite) {}

  async begin() {
    await this.db.exec('BEGIN');
  }

  async rollback() {
    await this.db.exec('ROLLBACK');
  }

  /** Chạy với quyền quản trị CSDL (bỏ qua RLS) — chỉ để dựng dữ liệu mẫu. */
  async asSuper() {
    await this.db.exec(`RESET ROLE; SELECT set_config('request.jwt.claims', '', true);`);
  }

  /** Chạy như người dùng đã đăng nhập (role authenticated + JWT sub), giống PostgREST. */
  async as(uid: string) {
    await this.db.exec('RESET ROLE');
    await this.db.query(`SELECT set_config('request.jwt.claims', $1, true)`, [
      JSON.stringify({ sub: uid, role: 'authenticated' }),
    ]);
    await this.db.exec('SET LOCAL ROLE authenticated');
  }

  async asAnon() {
    await this.db.exec(`RESET ROLE; SELECT set_config('request.jwt.claims', '', true); SET LOCAL ROLE anon;`);
  }

  async q<T = Record<string, unknown>>(sql: string, params: unknown[] = []): Promise<T[]> {
    const res = await this.db.query<T>(sql, params);
    return res.rows;
  }

  async one<T = Record<string, unknown>>(sql: string, params: unknown[] = []): Promise<T> {
    const rows = await this.q<T>(sql, params);
    if (rows.length !== 1) throw new Error(`Kỳ vọng 1 dòng, nhận ${rows.length}: ${sql}`);
    return rows[0];
  }

  /** Gọi RPC và trả về giá trị cột đầu tiên. */
  async rpc<T = unknown>(fn: string, args: unknown[] = []): Promise<T> {
    const placeholders = args.map((_, i) => `$${i + 1}`).join(', ');
    const row = await this.one<{ r: T }>(`SELECT public.${fn}(${placeholders}) AS r`, args);
    return row.r;
  }

  /** Gọi RPC kỳ vọng lỗi; trả về thông báo lỗi. Dùng SAVEPOINT để giao dịch không bị hỏng. */
  async rpcError(fn: string, args: unknown[] = []): Promise<string> {
    return this.expectError(
      `SELECT public.${fn}(${args.map((_, i) => `$${i + 1}`).join(', ')})`,
      args,
    );
  }

  async expectError(sql: string, params: unknown[] = []): Promise<string> {
    await this.db.exec('SAVEPOINT expect_err');
    try {
      await this.db.query(sql, params);
    } catch (err) {
      await this.db.exec('ROLLBACK TO SAVEPOINT expect_err');
      return (err as Error).message;
    }
    await this.db.exec('RELEASE SAVEPOINT expect_err');
    throw new Error(`Kỳ vọng lỗi nhưng câu lệnh chạy thành công: ${sql}`);
  }

  /** Tạo tài khoản (qua trigger handle_new_user) đã đổi mật khẩu, đang hoạt động. */
  async createUser(role: Role, username: string, opts: { className?: string; track?: 'cs' | 'ict' } = {}) {
    await this.asSuper();
    const row = await this.one<{ id: string }>(
      `INSERT INTO auth.users (email, raw_app_meta_data) VALUES ($1, $2) RETURNING id`,
      [
        `${username}@test.local`,
        JSON.stringify({ role, username, full_name: username, class_name: opts.className, track: opts.track }),
      ],
    );
    await this.q(`UPDATE public.profiles SET must_change_password = false WHERE id = $1`, [row.id]);
    return row.id;
  }

  async topicId(code: string) {
    await this.asSuper();
    const r = await this.one<{ id: string }>(`SELECT id FROM public.topics WHERE code = $1`, [code]);
    return r.id;
  }

  /** Lùi giờ bắt đầu lượt thi để giả lập thời gian đã trôi qua. */
  async shiftAttemptStart(attemptId: string, minutesAgo: number, secondsAgo = 0) {
    await this.asSuper();
    await this.q(
      `UPDATE public.exam_attempts SET started_at = now() - make_interval(mins => $2, secs => $3) WHERE id = $1`,
      [attemptId, minutesAgo, secondsAgo],
    );
  }
}

export const MCQ_OPTIONS = ['A', 'B', 'C', 'D'].map((key) => ({ key, text: `Phương án ${key}` }));
export const TF_OPTIONS = ['a', 'b', 'c', 'd'].map((key) => ({ key, text: `Ý ${key}` }));

/** Dòng nhập đề cho teacher_import_exam_questions. */
export function examRow(
  row: number,
  section: 'part1_mcq' | 'part2_common' | 'part2_cs' | 'part2_ict',
  order: number,
  correct: Record<string, unknown>,
  extra: Record<string, unknown> = {},
) {
  const isMcq = section === 'part1_mcq';
  return {
    row,
    section,
    order_index: order,
    topic_code: section === 'part2_cs' ? '11-F-CS' : section === 'part2_ict' ? '11-F-ICT' : '10-F',
    cognitive_level: 'hieu',
    content_md: `Câu hỏi kiểm thử số ${row} (${section})`,
    options: isMcq ? MCQ_OPTIONS : TF_OPTIONS,
    correct_answer: correct,
    explanation_md: `Lời giải câu ${row}`,
    ...extra,
  };
}
