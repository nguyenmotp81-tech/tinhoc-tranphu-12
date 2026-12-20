import {
  BookOpen,
  ClipboardCheck,
  Flame,
  GraduationCap,
  Home,
  LayoutDashboard,
  LogOut,
  PanelLeftClose,
  PanelLeftOpen,
  Target,
  Trophy,
  UserCircle,
  Zap,
} from 'lucide-react';
import { useEffect, useState } from 'react';
import { Link, NavLink, Outlet, useNavigate } from 'react-router-dom';
import { SupabaseConfigBanner } from '@/components/common/SupabaseConfigBanner';
import { useAuth } from '@/features/auth/hooks/useAuth';
import { CompanionCheer } from '@/features/gamification/components/CompanionCheer';
import { CompanionOnboarding } from '@/features/gamification/components/CompanionOnboarding';
import { STUDY_TRACK_SHORT } from '@/lib/constants';
import { cn, getInitials } from '@/lib/utils';

const NAV_ITEMS = [
  { to: '/dashboard', label: 'Trang chủ', icon: Home },
  { to: '/library', label: 'Lý thuyết', icon: BookOpen },
  { to: '/practice', label: 'Luyện tập', icon: Target },
  { to: '/exams', label: 'Chinh phục đề thi', short: 'Đề thi', icon: ClipboardCheck },
  { to: '/leaderboard', label: 'Xếp hạng', icon: Trophy },
  { to: '/profile', label: 'Hồ sơ', icon: UserCircle },
];

const SIDEBAR_COLLAPSED_KEY = 'tp.sidebarCollapsed';

function readSidebarCollapsed(): boolean {
  try {
    return window.localStorage.getItem(SIDEBAR_COLLAPSED_KEY) === '1';
  } catch {
    return false;
  }
}

export function StudentLayout() {
  const { profile, signOut } = useAuth();
  const navigate = useNavigate();
  // Thu gọn thanh bên trái thành cột biểu tượng để vùng nội dung rộng hơn (nhớ theo máy)
  const [collapsed, setCollapsed] = useState(readSidebarCollapsed);

  useEffect(() => {
    try {
      window.localStorage.setItem(SIDEBAR_COLLAPSED_KEY, collapsed ? '1' : '0');
    } catch {
      // Trình duyệt chặn lưu trữ: chỉ không nhớ được lựa chọn
    }
  }, [collapsed]);

  const containerWidth = collapsed ? 'max-w-[96rem]' : 'max-w-7xl';

  const handleSignOut = async () => {
    await signOut();
    navigate('/login', { replace: true });
  };

  return (
    <div className="flex min-h-screen flex-col bg-slate-50 pb-16 lg:pb-0">
      <SupabaseConfigBanner />

      {/* Topbar trẻ trung cho học sinh */}
      <header className="sticky top-0 z-30 border-b border-indigo-100 bg-white/95 backdrop-blur-md">
        <div
          className={cn(
            'mx-auto flex h-16 items-center justify-between gap-4 px-4 sm:px-6',
            containerWidth,
          )}
        >
          <Link to="/dashboard" className="flex items-center gap-3">
            <div className="flex h-10 w-10 items-center justify-center rounded-xl bg-gradient-to-br from-blue-600 to-indigo-600 text-amber-300 shadow-sm shadow-indigo-200">
              <GraduationCap className="h-5 w-5" />
            </div>
            <div className="hidden sm:block">
              <p className="text-[11px] font-bold tracking-wider text-indigo-600 uppercase">
                THPT Trần Phú
              </p>
              <p className="text-sm font-bold text-slate-900">Tin học 12 — Ôn thi TN THPT</p>
            </div>
          </Link>

          {/* Chỉ số động lực nhanh (XP & Streak) */}
          <div className="flex items-center gap-2 sm:gap-3">
            {profile && (
              <>
                <div className="inline-flex items-center gap-1.5 rounded-full bg-amber-50 px-3 py-1.5 text-xs font-bold text-amber-700 ring-1 ring-amber-200">
                  <Flame className="h-3.5 w-3.5 text-amber-500" />
                  <span>{profile.streak_days} ngày</span>
                </div>

                <div className="inline-flex items-center gap-1.5 rounded-full bg-indigo-50 px-3 py-1.5 text-xs font-bold text-indigo-700 ring-1 ring-indigo-200">
                  <Zap className="h-3.5 w-3.5 text-indigo-500" />
                  <span>{profile.xp} XP</span>
                </div>

                <span className="hidden rounded-full bg-blue-50 px-2.5 py-1 text-xs font-semibold text-blue-700 md:inline-flex">
                  Nhánh {STUDY_TRACK_SHORT[profile.track]}
                </span>
              </>
            )}

            {(profile?.role === 'teacher' || profile?.role === 'admin') && (
              <Link
                to="/teacher"
                className="hidden items-center gap-1.5 rounded-xl bg-slate-900 px-3 py-1.5 text-xs font-semibold text-amber-300 hover:bg-slate-800 sm:inline-flex"
              >
                <LayoutDashboard className="h-3.5 w-3.5" />
                Không gian Giáo viên
              </Link>
            )}

            <Link
              to="/profile"
              className="flex items-center gap-2 rounded-full border border-slate-200 bg-white py-1 pr-3 pl-1 transition hover:border-indigo-300"
            >
              {profile?.avatar_url ? (
                <img
                  src={profile.avatar_url}
                  alt={profile.display_name}
                  className="h-7 w-7 rounded-full object-cover"
                />
              ) : (
                <div className="flex h-7 w-7 items-center justify-center rounded-full bg-gradient-to-br from-blue-600 to-indigo-600 text-xs font-bold text-white">
                  {getInitials(profile?.display_name ?? 'HS')}
                </div>
              )}
              <span className="hidden max-w-28 truncate text-xs font-semibold text-slate-800 md:inline">
                {profile?.display_name}
              </span>
            </Link>

            <button
              type="button"
              onClick={() => void handleSignOut()}
              title="Đăng xuất"
              aria-label="Đăng xuất"
              className="rounded-xl p-2 text-slate-500 transition hover:bg-rose-50 hover:text-rose-600 cursor-pointer"
            >
              <LogOut className="h-4 w-4" />
            </button>
          </div>
        </div>
      </header>

      <div className={cn('mx-auto flex w-full flex-1 gap-6 px-4 py-6 sm:px-6', containerWidth)}>
        {/* Desktop Sidebar gọn gàng, có nút thu gọn */}
        <aside className={cn('hidden shrink-0 transition-[width] lg:block', collapsed ? 'w-16' : 'w-56')}>
          <nav
            className={cn(
              'sticky top-22 space-y-1.5 rounded-2xl border border-slate-200/80 bg-white shadow-sm',
              collapsed ? 'p-2' : 'p-3',
            )}
          >
            <button
              type="button"
              onClick={() => setCollapsed((value) => !value)}
              title={collapsed ? 'Mở rộng thanh bên' : 'Thu gọn thanh bên'}
              aria-label={collapsed ? 'Mở rộng thanh bên' : 'Thu gọn thanh bên'}
              aria-expanded={!collapsed}
              className={cn(
                'flex w-full items-center gap-3 rounded-xl py-2 text-xs font-semibold text-slate-500 transition hover:bg-slate-100 hover:text-indigo-700 cursor-pointer',
                collapsed ? 'justify-center px-0' : 'px-3.5',
              )}
            >
              {collapsed ? (
                <PanelLeftOpen className="h-4 w-4 shrink-0" />
              ) : (
                <>
                  <PanelLeftClose className="h-4 w-4 shrink-0" />
                  <span>Thu gọn</span>
                </>
              )}
            </button>
            {NAV_ITEMS.map((item) => (
              <NavLink
                key={item.to}
                to={item.to}
                title={collapsed ? item.label : undefined}
                aria-label={collapsed ? item.label : undefined}
                className={({ isActive }) =>
                  cn(
                    'flex items-center gap-3 rounded-xl py-2.5 text-sm font-semibold transition-all',
                    collapsed ? 'justify-center px-0' : 'px-3.5',
                    isActive
                      ? 'bg-gradient-to-r from-blue-600 to-indigo-600 text-white shadow-sm shadow-indigo-200'
                      : 'text-slate-600 hover:bg-indigo-50/70 hover:text-indigo-700',
                  )
                }
              >
                <item.icon className="h-4 w-4 shrink-0" />
                {!collapsed && <span>{item.label}</span>}
              </NavLink>
            ))}
          </nav>
        </aside>

        {/* Main Content */}
        <main className="min-w-0 flex-1">
          <Outlet />
          <CompanionOnboarding />
          <CompanionCheer />
        </main>
      </div>

      {/* Mobile Bottom Navigation */}
      <nav className="fixed right-0 bottom-0 left-0 z-30 border-t border-slate-200 bg-white/95 backdrop-blur-md lg:hidden">
        <div className="grid grid-cols-5 px-1 py-1.5">
          {NAV_ITEMS.slice(0, 5).map((item) => (
            <NavLink
              key={item.to}
              to={item.to}
              className={({ isActive }) =>
                cn(
                  'flex flex-col items-center gap-0.5 rounded-xl py-1.5 text-[11px] font-semibold transition',
                  isActive ? 'text-indigo-600' : 'text-slate-500',
                )
              }
            >
              <item.icon className="h-5 w-5" />
              <span>{item.short ?? item.label}</span>
            </NavLink>
          ))}
        </div>
      </nav>
    </div>
  );
}
