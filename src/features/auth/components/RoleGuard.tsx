import { Loader2 } from 'lucide-react';
import type { ReactNode } from 'react';
import { Navigate, useLocation } from 'react-router-dom';
import type { UserRole } from '@/types/domain';
import { getHomePathForRole } from '../authPaths';
import { useAuth } from '../hooks/useAuth';

interface RoleGuardProps {
  allowedRoles?: UserRole[];
  allowMustChangePassword?: boolean;
  children: ReactNode;
}

export function RoleGuard({
  allowedRoles,
  allowMustChangePassword = false,
  children,
}: RoleGuardProps) {
  const { user, profile, isLoading } = useAuth();
  const location = useLocation();

  if (isLoading) {
    return (
      <div className="flex min-h-screen flex-col items-center justify-center gap-3 bg-slate-50">
        <div className="flex h-12 w-12 items-center justify-center rounded-2xl bg-gradient-to-br from-blue-600 to-indigo-600 text-amber-300 shadow-lg">
          <Loader2 className="h-6 w-6 animate-spin" />
        </div>
        <p className="text-sm font-medium text-slate-600">Đang xác thực tài khoản...</p>
      </div>
    );
  }

  if (!user || !profile) {
    return <Navigate to="/login" state={{ from: location.pathname }} replace />;
  }

  if (profile.must_change_password && !allowMustChangePassword) {
    return <Navigate to="/change-password" replace />;
  }

  if (allowedRoles && !allowedRoles.includes(profile.role)) {
    return <Navigate to={getHomePathForRole(profile.role)} replace />;
  }

  return <>{children}</>;
}
