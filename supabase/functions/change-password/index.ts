import { createClient } from 'https://esm.sh/@supabase/supabase-js@2.49.4';
import { z } from 'https://esm.sh/zod@3.24.3';
import { requireCaller, ResponseError } from '../_shared/auth.ts';
import { buildCorsHeaders, jsonResponse } from '../_shared/cors.ts';

const payloadSchema = z.object({
  current_password: z.string().min(1, 'Vui lòng nhập mật khẩu hiện tại.'),
  new_password: z.string().min(8, 'Mật khẩu mới phải có tối thiểu 8 ký tự.'),
});

Deno.serve(async (req) => {
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: buildCorsHeaders(req) });
  }
  if (req.method !== 'POST') {
    return jsonResponse(req, { error: 'Phương thức không được hỗ trợ.' }, 405);
  }

  try {
    const { adminClient, caller, authEmail } = await requireCaller(req, {
      allowMustChangePassword: true,
    });

    const parsed = payloadSchema.safeParse(await req.json());
    if (!parsed.success) {
      throw new ResponseError(400, parsed.error.issues[0]?.message ?? 'Dữ liệu đầu vào không hợp lệ.');
    }

    const { current_password, new_password } = parsed.data;

    if (current_password === new_password) {
      throw new ResponseError(400, 'Mật khẩu mới phải khác mật khẩu hiện tại.');
    }

    const url = Deno.env.get('SUPABASE_URL')!;
    const anonKey = Deno.env.get('SUPABASE_ANON_KEY')!;
    const verifyClient = createClient(url, anonKey, {
      auth: { autoRefreshToken: false, persistSession: false },
    });

    const { error: signInError } = await verifyClient.auth.signInWithPassword({
      email: authEmail,
      password: current_password,
    });

    if (signInError) {
      throw new ResponseError(400, 'Mật khẩu hiện tại không chính xác.');
    }

    const { error: updateErr } = await adminClient.auth.admin.updateUserById(caller.id, {
      password: new_password,
    });

    if (updateErr) {
      throw new ResponseError(500, 'Không thể cập nhật mật khẩu mới.');
    }

    const { error: profileErr } = await adminClient
      .from('profiles')
      .update({ must_change_password: false })
      .eq('id', caller.id);

    if (profileErr) {
      throw new ResponseError(500, 'Đã đổi mật khẩu nhưng chưa cập nhật được trạng thái hồ sơ.');
    }

    await adminClient.from('audit_logs').insert({
      actor_id: caller.id,
      action: 'password_changed',
      entity_type: 'profiles',
      entity_id: caller.id,
      metadata: { username: caller.username },
    });

    return jsonResponse(req, { ok: true });
  } catch (error) {
    if (error instanceof ResponseError) {
      return jsonResponse(req, { error: error.message }, error.status);
    }
    return jsonResponse(req, { error: 'Đã xảy ra lỗi hệ thống khi đổi mật khẩu.' }, 500);
  }
});
