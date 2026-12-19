import { z } from 'https://esm.sh/zod@3.24.3';
import { getLoginIdDomain, requireCaller, ResponseError } from '../_shared/auth.ts';
import { buildCorsHeaders, jsonResponse } from '../_shared/cors.ts';

const USERNAME_REGEX = /^[a-z0-9._]{3,32}$/;

const rowSchema = z.object({
  username: z.string(),
  full_name: z.string(),
  class_name: z.string().max(32).optional(),
  track: z.enum(['cs', 'ict']).optional(),
});

const payloadSchema = z.object({
  role: z.enum(['student', 'teacher']),
  initial_password: z.string().min(8, 'Mật khẩu ban đầu phải có tối thiểu 8 ký tự.'),
  rows: z.array(rowSchema).min(1, 'Danh sách cấp tài khoản không được trống.').max(200, 'Tối đa 200 tài khoản mỗi lần cấp.'),
});

interface RowResult {
  row: number;
  username: string;
  full_name: string;
  status: 'created' | 'duplicate' | 'invalid' | 'error';
  message: string;
}

Deno.serve(async (req) => {
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: buildCorsHeaders(req) });
  }
  if (req.method !== 'POST') {
    return jsonResponse(req, { error: 'Phương thức không được hỗ trợ.' }, 405);
  }

  try {
    const { adminClient, caller } = await requireCaller(req);

    if (caller.role !== 'teacher' && caller.role !== 'admin') {
      throw new ResponseError(403, 'Chỉ giáo viên hoặc quản trị viên mới có quyền cấp tài khoản.');
    }

    const rawBody = await req.json();
    const parsed = payloadSchema.safeParse(rawBody);
    if (!parsed.success) {
      throw new ResponseError(400, parsed.error.issues[0]?.message ?? 'Dữ liệu đầu vào không hợp lệ.');
    }

    const { role, initial_password, rows } = parsed.data;

    if (role === 'teacher' && caller.role !== 'admin') {
      throw new ResponseError(403, 'Chỉ quản trị viên mới được cấp tài khoản giáo viên.');
    }

    const normalizedUsernames = rows.map((r) => r.username.trim().toLowerCase());
    const uniqueCandidates = Array.from(new Set(normalizedUsernames.filter((u) => USERNAME_REGEX.test(u))));

    const existingSet = new Set<string>();
    if (uniqueCandidates.length > 0) {
      const { data: existingProfiles } = await adminClient
        .from('profiles')
        .select('username')
        .in('username', uniqueCandidates);

      for (const item of existingProfiles ?? []) {
        existingSet.add(item.username);
      }
    }

    const domain = getLoginIdDomain();
    const seenInBatch = new Set<string>();
    const results: RowResult[] = [];
    const createdUsernames: string[] = [];

    let created = 0;
    let duplicate = 0;
    let invalid = 0;
    let failed = 0;

    for (let i = 0; i < rows.length; i += 1) {
      const rowNum = i + 1;
      const username = rows[i].username.trim().toLowerCase();
      const fullName = rows[i].full_name.trim();
      const className = (rows[i].class_name ?? '').trim() || undefined;
      const track = rows[i].track ?? 'ict';

      if (!USERNAME_REGEX.test(username)) {
        invalid += 1;
        results.push({
          row: rowNum,
          username,
          full_name: fullName,
          status: 'invalid',
          message: 'Tên đăng nhập chỉ gồm chữ thường, số, dấu chấm hoặc gạch dưới (3–32 ký tự).',
        });
        continue;
      }

      if (fullName.length < 2) {
        invalid += 1;
        results.push({
          row: rowNum,
          username,
          full_name: fullName,
          status: 'invalid',
          message: 'Họ và tên phải có tối thiểu 2 ký tự.',
        });
        continue;
      }

      if (seenInBatch.has(username) || existingSet.has(username)) {
        duplicate += 1;
        results.push({
          row: rowNum,
          username,
          full_name: fullName,
          status: 'duplicate',
          message: seenInBatch.has(username)
            ? 'Trùng tên đăng nhập trong cùng danh sách.'
            : 'Tên đăng nhập đã tồn tại trong hệ thống.',
        });
        continue;
      }

      seenInBatch.add(username);

      const { data: createdAuth, error: createError } = await adminClient.auth.admin.createUser({
        email: `${username}@${domain}`,
        password: initial_password,
        email_confirm: true,
        app_metadata: {
          role,
          username,
          full_name: fullName,
          class_name: className,
          track,
        },
      });

      if (createError || !createdAuth.user) {
        failed += 1;
        results.push({
          row: rowNum,
          username,
          full_name: fullName,
          status: 'error',
          message: createError?.message ?? 'Không thể tạo tài khoản.',
        });
        continue;
      }

      created += 1;
      createdUsernames.push(username);
      results.push({
        row: rowNum,
        username,
        full_name: fullName,
        status: 'created',
        message: 'Tạo tài khoản thành công.',
      });
    }

    if (created > 0) {
      await adminClient.from('audit_logs').insert({
        actor_id: caller.id,
        action: 'accounts_provisioned',
        entity_type: 'profiles',
        entity_id: null,
        metadata: {
          role,
          created,
          duplicate,
          invalid,
          failed,
          usernames: createdUsernames,
        },
      });
    }

    return jsonResponse(req, { created, duplicate, invalid, failed, results }, 200);
  } catch (error) {
    if (error instanceof ResponseError) {
      return jsonResponse(req, { error: error.message }, error.status);
    }
    return jsonResponse(req, { error: 'Đã xảy ra lỗi hệ thống khi cấp tài khoản.' }, 500);
  }
});
