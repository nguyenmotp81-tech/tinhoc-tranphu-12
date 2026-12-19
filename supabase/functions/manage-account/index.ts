import { z } from 'https://esm.sh/zod@3.24.3';
import { requireCaller, ResponseError } from '../_shared/auth.ts';
import { buildCorsHeaders, jsonResponse } from '../_shared/cors.ts';

const payloadSchema = z
  .object({
    target_user_id: z.string().uuid('ID người dùng không hợp lệ.'),
    action: z.enum(['reset_password', 'lock', 'unlock']),
    temporary_password: z.string().optional(),
  })
  .superRefine((data, ctx) => {
    if (data.action === 'reset_password') {
      if (!data.temporary_password || data.temporary_password.length < 8) {
        ctx.addIssue({
          code: z.ZodIssueCode.custom,
          message: 'Mật khẩu tạm phải có tối thiểu 8 ký tự.',
          path: ['temporary_password'],
        });
      }
    }
  });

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
      throw new ResponseError(403, 'Chỉ giáo viên hoặc quản trị viên mới có quyền quản lý tài khoản.');
    }

    const parsed = payloadSchema.safeParse(await req.json());
    if (!parsed.success) {
      throw new ResponseError(400, parsed.error.issues[0]?.message ?? 'Dữ liệu đầu vào không hợp lệ.');
    }

    const { target_user_id, action, temporary_password } = parsed.data;

    if (target_user_id === caller.id && action === 'lock') {
      throw new ResponseError(400, 'Không thể tự khóa tài khoản của chính mình.');
    }

    const { data: target, error: targetErr } = await adminClient
      .from('profiles')
      .select('id, username, role, is_active')
      .eq('id', target_user_id)
      .single();

    if (targetErr || !target) {
      throw new ResponseError(404, 'Không tìm thấy tài khoản mục tiêu.');
    }

    if (caller.role === 'teacher' && target.role !== 'student') {
      throw new ResponseError(403, 'Giáo viên chỉ có quyền thao tác trên tài khoản học sinh.');
    }

    if (action === 'reset_password') {
      const { error: authErr } = await adminClient.auth.admin.updateUserById(target_user_id, {
        password: temporary_password!,
      });
      if (authErr) {
        throw new ResponseError(500, 'Không thể đặt lại mật khẩu cho tài khoản này.');
      }

      await adminClient
        .from('profiles')
        .update({ must_change_password: true })
        .eq('id', target_user_id);

      await adminClient.from('audit_logs').insert({
        actor_id: caller.id,
        action: 'password_reset',
        entity_type: 'profiles',
        entity_id: target_user_id,
        metadata: { username: target.username },
      });

      return jsonResponse(req, { ok: true, action: 'reset_password' });
    }

    if (action === 'lock') {
      const { error: authErr } = await adminClient.auth.admin.updateUserById(target_user_id, {
        ban_duration: '876000h',
      });
      if (authErr) {
        throw new ResponseError(500, 'Không thể khóa tài khoản.');
      }

      await adminClient
        .from('profiles')
        .update({ is_active: false })
        .eq('id', target_user_id);

      await adminClient.from('audit_logs').insert({
        actor_id: caller.id,
        action: 'account_locked',
        entity_type: 'profiles',
        entity_id: target_user_id,
        metadata: { username: target.username },
      });

      return jsonResponse(req, { ok: true, action: 'lock' });
    }

    const { error: authErr } = await adminClient.auth.admin.updateUserById(target_user_id, {
      ban_duration: 'none',
    });
    if (authErr) {
      throw new ResponseError(500, 'Không thể mở khóa tài khoản.');
    }

    await adminClient
      .from('profiles')
      .update({ is_active: true })
      .eq('id', target_user_id);

    await adminClient.from('audit_logs').insert({
      actor_id: caller.id,
      action: 'account_unlocked',
      entity_type: 'profiles',
      entity_id: target_user_id,
      metadata: { username: target.username },
    });

    return jsonResponse(req, { ok: true, action: 'unlock' });
  } catch (error) {
    if (error instanceof ResponseError) {
      return jsonResponse(req, { error: error.message }, error.status);
    }
    return jsonResponse(req, { error: 'Đã xảy ra lỗi hệ thống khi xử lý tài khoản.' }, 500);
  }
});
