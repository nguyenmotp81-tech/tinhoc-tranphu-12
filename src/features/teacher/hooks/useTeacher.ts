import { useMutation, useQuery, useQueryClient } from '@tanstack/react-query';
import { useAuth } from '@/features/auth/hooks/useAuth';
import type {
  ManageAccountPayload,
  ProvisionAccountsPayload,
  UserRole,
} from '@/types/domain';
import {
  adminSearchUsers,
  adminSetUserRole,
  fetchAuditLogs,
  fetchStudentsOverview,
  fetchStudentsProgress,
  fetchStudentsTopicStats,
  manageAccount,
  provisionAccounts,
} from '../services/teacherService';

export function useStudentsOverview(classFilter?: string) {
  const { profile } = useAuth();
  return useQuery({
    queryKey: ['students-overview', classFilter ?? ''],
    queryFn: () => fetchStudentsOverview(classFilter),
    enabled: Boolean(profile && (profile.role === 'teacher' || profile.role === 'admin')),
  });
}

export function useStudentsProgress(classFilter?: string) {
  const { profile } = useAuth();
  return useQuery({
    queryKey: ['students-progress', classFilter ?? ''],
    queryFn: () => fetchStudentsProgress(classFilter, false),
    enabled: Boolean(profile && (profile.role === 'teacher' || profile.role === 'admin')),
  });
}

export function useStudentsTopicStats(classFilter?: string) {
  const { profile } = useAuth();
  return useQuery({
    queryKey: ['students-topic-stats', classFilter ?? ''],
    queryFn: () => fetchStudentsTopicStats(classFilter),
    enabled: Boolean(profile && (profile.role === 'teacher' || profile.role === 'admin')),
  });
}

export function useProvisionAccounts() {
  const qc = useQueryClient();
  return useMutation({
    mutationFn: (payload: ProvisionAccountsPayload) => provisionAccounts(payload),
    onSuccess: () => {
      void qc.invalidateQueries({ queryKey: ['students-overview'] });
      void qc.invalidateQueries({ queryKey: ['students-progress'] });
      void qc.invalidateQueries({ queryKey: ['admin-users'] });
      void qc.invalidateQueries({ queryKey: ['audit-logs'] });
    },
  });
}

export function useManageAccount() {
  const qc = useQueryClient();
  return useMutation({
    mutationFn: (payload: ManageAccountPayload) => manageAccount(payload),
    onSuccess: () => {
      void qc.invalidateQueries({ queryKey: ['students-progress'] });
      void qc.invalidateQueries({ queryKey: ['students-overview'] });
      void qc.invalidateQueries({ queryKey: ['admin-users'] });
      void qc.invalidateQueries({ queryKey: ['audit-logs'] });
    },
  });
}

export function useAdminSearchUsers(params: {
  query: string;
  role: UserRole | '';
  limit?: number;
  offset?: number;
}) {
  const { profile } = useAuth();
  return useQuery({
    queryKey: ['admin-users', params],
    queryFn: () => adminSearchUsers(params),
    enabled: profile?.role === 'admin',
  });
}

export function useAdminSetUserRole() {
  const qc = useQueryClient();
  return useMutation({
    mutationFn: ({ targetUserId, newRole }: { targetUserId: string; newRole: UserRole }) =>
      adminSetUserRole(targetUserId, newRole),
    onSuccess: () => {
      void qc.invalidateQueries({ queryKey: ['admin-users'] });
      void qc.invalidateQueries({ queryKey: ['audit-logs'] });
    },
  });
}

export function useAuditLogs() {
  const { profile } = useAuth();
  return useQuery({
    queryKey: ['audit-logs'],
    queryFn: () => fetchAuditLogs(20),
    enabled: profile?.role === 'admin',
  });
}
