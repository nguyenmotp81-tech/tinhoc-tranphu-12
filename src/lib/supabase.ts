import { createClient } from '@supabase/supabase-js';
import type { Database } from '@/types/database.types';

const supabaseUrl = (import.meta.env.VITE_SUPABASE_URL as string | undefined)?.trim() ?? '';
const supabaseAnonKey = (import.meta.env.VITE_SUPABASE_ANON_KEY as string | undefined)?.trim() ?? '';

export const LOGIN_ID_DOMAIN =
  ((import.meta.env.VITE_LOGIN_ID_DOMAIN as string | undefined)?.trim().toLowerCase()) ||
  'tk.tranphu.edu.vn';

export const isSupabaseConfigured =
  supabaseUrl.length > 0 &&
  supabaseAnonKey.length > 0 &&
  !supabaseUrl.includes('your-project-ref') &&
  !supabaseAnonKey.includes('your-supabase-anon-key');

export const supabase = createClient<Database>(
  supabaseUrl || 'https://placeholder.supabase.co',
  supabaseAnonKey || 'placeholder-anon-key',
  {
    auth: {
      persistSession: true,
      autoRefreshToken: true,
      detectSessionInUrl: false,
    },
  },
);

export function buildLoginEmail(username: string): string {
  const normalized = username.trim().toLowerCase();
  if (normalized.includes('@')) {
    return normalized;
  }
  return `${normalized}@${LOGIN_ID_DOMAIN}`;
}
