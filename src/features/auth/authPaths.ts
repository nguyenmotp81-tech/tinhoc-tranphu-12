import type { UserRole } from '@/types/domain';

export function getHomePathForRole(role: UserRole): string {
  return role === 'student' ? '/dashboard' : '/teacher';
}
