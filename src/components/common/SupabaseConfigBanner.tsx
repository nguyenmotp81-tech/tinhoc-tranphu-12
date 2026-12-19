import { Database } from 'lucide-react';
import { isSupabaseConfigured } from '@/lib/supabase';

export function SupabaseConfigBanner() {
  if (isSupabaseConfigured) return null;

  return (
    <div className="border-b border-amber-300 bg-amber-50 px-4 py-3 text-amber-950">
      <div className="mx-auto flex max-w-6xl items-start gap-3 text-sm">
        <Database className="mt-0.5 h-5 w-5 shrink-0 text-amber-600" />
        <div>
          <p className="font-semibold">
            Chưa cấu hình kết nối Supabase thực tế (.env.local)
          </p>
          <p className="mt-0.5 text-amber-900/90">
            Hãy sao chép <code className="rounded bg-amber-100 px-1.5 py-0.5 font-mono text-xs">.env.example</code>{' '}
            thành <code className="rounded bg-amber-100 px-1.5 py-0.5 font-mono text-xs">.env.local</code>,
            điền <code className="rounded bg-amber-100 px-1.5 py-0.5 font-mono text-xs">VITE_SUPABASE_URL</code>{' '}
            và <code className="rounded bg-amber-100 px-1.5 py-0.5 font-mono text-xs">VITE_SUPABASE_ANON_KEY</code>{' '}
            từ dự án Supabase của bạn rồi khởi động lại máy chủ phát triển.
          </p>
        </div>
      </div>
    </div>
  );
}
