import {
  BookMarked,
  CalendarCheck2,
  ClipboardList,
  Database,
  GraduationCap,
  Layers,
  LayoutDashboard,
  LogOut,
  Menu,
  Shield,
  Users,
  X,
} from 'lucide-react';
import { useState } from 'react';
import { Link, NavLink, Outlet, useNavigate } from 'react-router-dom';
import { SupabaseConfigBanner } from '@/components/common/SupabaseConfigBanner';
import { Badge } from '@/components/ui/Badge';
import { useAuth } from '@/features/auth/hooks/useAuth';
import { ROLE_LABELS } from '@/lib/constants';
import { cn, getInitials } from '@/lib/utils';

interface NavEntry {
  to: string;
  label: string;
  icon: typeof LayoutDashboard;
  end?: boolean;
  adminOnly?: boolean;
}

const TEACHER_NAV: NavEntry[] = [
  { to: '/teacher', label: 'Tổng quan & Phân tích', icon: LayoutDashboard, end: true },
  { to: '/teacher/students', label: 'Theo dõi học sinh', icon: Users },
  { to: '/teacher/practice-groups', label: 'Tiến độ luyện đề', icon: Layers },
  { to: '/teacher/assignments', label: 'Giao nhiệm vụ', icon: CalendarCheck2 },
  { to: '/teacher/cms', label: 'Kho nội dung', icon: BookMarked },
  { to: '/teacher/questions', label: 'Ngân hàng câu hỏi', icon: Database },
  { to: '/teacher/exams', label: 'Quản lý đề thi', icon: ClipboardList },
  { to: '/admin/users', label: 'Quản trị tài khoản', icon: Shield, adminOnly: true },
];

export function TeacherLayout() {
  const { profile, signOut } = useAuth();
  const navigate = useNavigate();
  const [mobileMenuOpen, setMobileMenuOpen] = useState(false);

  const visibleNav = TEACHER_NAV.filter((item) => !item.adminOnly || profile?.role === 'admin');

  const handleSignOut = async () => {
    await signOut();
    navigate('/login', { replace: true });
  };

  const sidebarContent = (
    <div className="flex h-full flex-col bg-gradient-to-b from-slate-900 via-indigo-950 to-blue-950 text-white">
      <div className="flex items-center justify-between border-b border-white/10 px-5 py-4">
        <Link to="/teacher" className="flex items-center gap-3" onClick={() => setMobileMenuOpen(false)}>
          <div className="flex h-10 w-10 items-center justify-center rounded-xl bg-amber-400 text-slate-950 shadow-md">
            <GraduationCap className="h-6 w-6" />
          </div>
          <div>
            <p className="text-[11px] font-bold tracking-wider text-amber-300 uppercase">
              THPT Trần Phú
            </p>
            <p className="text-sm font-bold text-white">Cổng Giáo viên</p>
          </div>
        </Link>
        <button
          type="button"
          onClick={() => setMobileMenuOpen(false)}
          className="rounded-lg p-1.5 text-slate-300 hover:bg-white/10 lg:hidden cursor-pointer"
          aria-label="Đóng menu"
        >
          <X className="h-5 w-5" />
        </button>
      </div>

      <nav className="flex-1 space-y-1.5 px-3 py-5">
        <p className="px-3 pb-1 text-[11px] font-semibold tracking-wider text-indigo-300/80 uppercase">
          Điều hành giảng dạy
        </p>
        {visibleNav.map((item) => (
          <NavLink
            key={item.to}
            to={item.to}
            end={item.end}
            onClick={() => setMobileMenuOpen(false)}
            className={({ isActive }) =>
              cn(
                'flex items-center gap-3 rounded-xl px-3.5 py-2.5 text-sm font-semibold transition-all',
                isActive
                  ? 'bg-amber-400 text-slate-950 shadow-md shadow-amber-400/20'
                  : 'text-indigo-100/85 hover:bg-white/10 hover:text-white',
              )
            }
          >
            <item.icon className="h-4 w-4 shrink-0" />
            <span>{item.label}</span>
          </NavLink>
        ))}

        <div className="pt-4">
          <p className="px-3 pb-1 text-[11px] font-semibold tracking-wider text-indigo-300/80 uppercase">
            Chuyển góc nhìn
          </p>
          <Link
            to="/dashboard"
            onClick={() => setMobileMenuOpen(false)}
            className="flex items-center gap-3 rounded-xl px-3.5 py-2.5 text-sm font-medium text-indigo-200 hover:bg-white/10 hover:text-white"
          >
            <GraduationCap className="h-4 w-4 shrink-0 text-amber-300" />
            <span>Xem giao diện học sinh</span>
          </Link>
          <Link
            to="/exams"
            onClick={() => setMobileMenuOpen(false)}
            className="flex items-center gap-3 rounded-xl px-3.5 py-2.5 text-sm font-medium text-indigo-200 hover:bg-white/10 hover:text-white"
          >
            <ClipboardList className="h-4 w-4 shrink-0 text-amber-300" />
            <span>Làm thử đề như học sinh</span>
          </Link>
        </div>
      </nav>

      <div className="border-t border-white/10 p-4">
        <div className="flex items-center gap-3 rounded-xl bg-white/5 p-3">
          <div className="flex h-9 w-9 shrink-0 items-center justify-center rounded-full bg-indigo-500 text-xs font-bold text-white">
            {getInitials(profile?.full_name ?? 'GV')}
          </div>
          <div className="min-w-0 flex-1">
            <p className="truncate text-sm font-semibold text-white">{profile?.full_name}</p>
            <p className="truncate text-xs text-indigo-200">
              @{profile?.username} • {profile ? ROLE_LABELS[profile.role] : ''}
            </p>
          </div>
        </div>
        <button
          type="button"
          onClick={() => void handleSignOut()}
          className="mt-3 flex w-full items-center justify-center gap-2 rounded-xl border border-white/15 bg-white/5 px-3 py-2 text-xs font-semibold text-indigo-100 transition hover:bg-rose-600 hover:text-white cursor-pointer"
        >
          <LogOut className="h-4 w-4" />
          Đăng xuất
        </button>
      </div>
    </div>
  );

  return (
    <div className="flex min-h-screen flex-col bg-slate-100/80">
      <SupabaseConfigBanner />

      <div className="flex flex-1">
        {/* Desktop Sidebar */}
        <aside className="hidden w-64 shrink-0 lg:sticky lg:top-0 lg:block lg:h-screen">
          {sidebarContent}
        </aside>

        {/* Mobile Drawer */}
        {mobileMenuOpen && (
          <div
            className="fixed inset-0 z-50 flex bg-slate-950/60 backdrop-blur-xs lg:hidden"
            onClick={() => setMobileMenuOpen(false)}
          >
            <div className="w-72 max-w-[85vw]" onClick={(e) => e.stopPropagation()}>
              {sidebarContent}
            </div>
          </div>
        )}

        {/* Main area */}
        <div className="flex min-w-0 flex-1 flex-col">
          <header className="sticky top-0 z-20 flex h-16 items-center justify-between border-b border-slate-200 bg-white px-4 sm:px-6">
            <div className="flex items-center gap-3">
              <button
                type="button"
                onClick={() => setMobileMenuOpen(true)}
                className="rounded-xl p-2 text-slate-600 hover:bg-slate-100 lg:hidden cursor-pointer"
                aria-label="Mở menu quản trị"
              >
                <Menu className="h-5 w-5" />
              </button>
              <div>
                <h2 className="text-sm font-bold text-slate-900 sm:text-base">
                  Hệ thống quản trị giảng dạy Tin học 12
                </h2>
              </div>
            </div>

            <div className="flex items-center gap-2">
              {profile && (
                <Badge tone={profile.role === 'admin' ? 'gold' : 'indigo'}>
                  {ROLE_LABELS[profile.role]}
                </Badge>
              )}
              <Link
                to="/change-password"
                className="hidden rounded-lg px-2.5 py-1.5 text-xs font-medium text-slate-600 hover:bg-slate-100 sm:inline-block"
              >
                Đổi mật khẩu
              </Link>
            </div>
          </header>

          <main className="mx-auto w-full max-w-6xl flex-1 p-4 sm:p-6">
            <Outlet />
          </main>
        </div>
      </div>
    </div>
  );
}
