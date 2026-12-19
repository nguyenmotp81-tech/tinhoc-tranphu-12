import { buildLoginEmail, isSupabaseConfigured, supabase } from '@/lib/supabase';
import type { Profile, StudyTrack } from '@/types/domain';

function translateAuthError(message: string): string {
  const lower = message.toLowerCase();
  if (lower.includes('invalid login credentials')) {
    return 'Tên đăng nhập hoặc mật khẩu không chính xác.';
  }
  if (lower.includes('banned') || lower.includes('user is banned')) {
    return 'Tài khoản này đang bị khóa. Vui lòng liên hệ giáo viên phụ trách lớp.';
  }
  if (lower.includes('too many requests') || lower.includes('rate limit')) {
    return 'Bạn thử đăng nhập quá nhiều lần. Vui lòng đợi ít phút rồi thử lại.';
  }
  return message;
}

export async function fetchProfileById(userId: string): Promise<Profile | null> {
  const { data, error } = await supabase
    .from('profiles')
    .select('*')
    .eq('id', userId)
    .maybeSingle();

  if (error) {
    throw new Error(`Không thể tải hồ sơ người dùng: ${error.message}`);
  }
  return data;
}

export async function signInWithUsername(
  username: string,
  password: string,
): Promise<Profile> {
  if (!isSupabaseConfigured) {
    throw new Error('Chưa cấu hình kết nối Supabase (.env.local). Vui lòng thiết lập trước khi đăng nhập.');
  }

  const email = buildLoginEmail(username);
  const { data, error } = await supabase.auth.signInWithPassword({
    email,
    password,
  });

  if (error || !data.user) {
    throw new Error(translateAuthError(error?.message ?? 'Đăng nhập thất bại.'));
  }

  const profile = await fetchProfileById(data.user.id);
  if (!profile) {
    await supabase.auth.signOut();
    throw new Error('Tài khoản chưa được khởi tạo hồ sơ. Vui lòng liên hệ giáo viên.');
  }

  if (!profile.is_active) {
    await supabase.auth.signOut();
    throw new Error('Tài khoản của bạn đang bị khóa. Vui lòng liên hệ giáo viên phụ trách lớp.');
  }

  return profile;
}

export async function signOutAccount(): Promise<void> {
  const { error } = await supabase.auth.signOut();
  if (error) {
    throw new Error(error.message);
  }
}

export async function changeAccountPassword(
  currentPassword: string,
  newPassword: string,
): Promise<void> {
  const { data, error } = await supabase.functions.invoke<{ ok?: boolean; error?: string }>(
    'change-password',
    {
      body: {
        current_password: currentPassword,
        new_password: newPassword,
      },
    },
  );

  if (error) {
    throw new Error(error.message || 'Không thể kết nối dịch vụ đổi mật khẩu.');
  }

  if (data?.error) {
    throw new Error(data.error);
  }
}

export async function updateOwnProfile(
  userId: string,
  updates: {
    full_name?: string;
    display_name?: string;
    class_name?: string | null;
    track?: StudyTrack;
    avatar_url?: string | null;
  },
): Promise<Profile> {
  const { data, error } = await supabase
    .from('profiles')
    .update(updates)
    .eq('id', userId)
    .select('*')
    .single();

  if (error || !data) {
    throw new Error(error?.message ?? 'Không thể cập nhật hồ sơ cá nhân.');
  }

  return data;
}

const ALLOWED_AVATAR_TYPES = new Set(['image/jpeg', 'image/png', 'image/webp']);
const MAX_AVATAR_BYTES = 2 * 1024 * 1024;

export async function uploadOwnAvatar(userId: string, file: File): Promise<string> {
  if (!ALLOWED_AVATAR_TYPES.has(file.type)) {
    throw new Error('Chỉ hỗ trợ ảnh định dạng JPG, PNG hoặc WebP.');
  }
  if (file.size > MAX_AVATAR_BYTES) {
    throw new Error('Dung lượng ảnh đại diện tối đa là 2MB.');
  }

  const ext = file.type === 'image/png' ? 'png' : file.type === 'image/webp' ? 'webp' : 'jpg';
  const filePath = `${userId}/avatar.${ext}`;

  const { error: uploadError } = await supabase.storage
    .from('avatars')
    .upload(filePath, file, { upsert: true, contentType: file.type });

  if (uploadError) {
    throw new Error(`Không thể tải ảnh đại diện: ${uploadError.message}`);
  }

  const { data } = supabase.storage.from('avatars').getPublicUrl(filePath);
  return `${data.publicUrl}?t=${Date.now()}`;
}
