import { createClient, type SupabaseClient } from 'https://esm.sh/@supabase/supabase-js@2.49.4';

export interface CallerProfile {
  id: string;
  username: string;
  full_name: string;
  role: 'student' | 'teacher' | 'admin';
  is_active: boolean;
  must_change_password: boolean;
}

export interface AuthContext {
  adminClient: SupabaseClient;
  caller: CallerProfile;
  authEmail: string;
}

export function getLoginIdDomain(): string {
  return (Deno.env.get('LOGIN_ID_DOMAIN') ?? 'tk.tranphu.edu.vn').trim().toLowerCase();
}

export function createAdminClient(): SupabaseClient {
  const url = Deno.env.get('SUPABASE_URL');
  const serviceRoleKey = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY');
  if (!url || !serviceRoleKey) {
    throw new Error('Thiếu cấu hình SUPABASE_URL hoặc SUPABASE_SERVICE_ROLE_KEY trên Edge Function.');
  }
  return createClient(url, serviceRoleKey, {
    auth: { autoRefreshToken: false, persistSession: false },
  });
}

export async function requireCaller(
  req: Request,
  options: { allowMustChangePassword?: boolean } = {},
): Promise<AuthContext> {
  const authHeader = req.headers.get('Authorization') ?? '';
  const token = authHeader.replace(/^Bearer\s+/i, '').trim();
  if (!token) {
    throw new ResponseError(401, 'Thiếu mã xác thực phiên đăng nhập.');
  }

  const adminClient = createAdminClient();
  const { data: userData, error: userError } = await adminClient.auth.getUser(token);
  if (userError || !userData.user) {
    throw new ResponseError(401, 'Phiên đăng nhập không hợp lệ hoặc đã hết hạn.');
  }

  const { data: profile, error: profileError } = await adminClient
    .from('profiles')
    .select('id, username, full_name, role, is_active, must_change_password')
    .eq('id', userData.user.id)
    .single<CallerProfile>();

  if (profileError || !profile) {
    throw new ResponseError(403, 'Không tìm thấy hồ sơ người dùng.');
  }

  if (!profile.is_active) {
    throw new ResponseError(403, 'Tài khoản đã bị khóa.');
  }

  if (!options.allowMustChangePassword && profile.must_change_password) {
    throw new ResponseError(403, 'Bạn cần đổi mật khẩu ban đầu trước khi thực hiện thao tác này.');
  }

  return {
    adminClient,
    caller: profile,
    authEmail: userData.user.email ?? `${profile.username}@${getLoginIdDomain()}`,
  };
}

export class ResponseError extends Error {
  status: number;
  constructor(status: number, message: string) {
    super(message);
    this.status = status;
  }
}
