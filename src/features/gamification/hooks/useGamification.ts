import { useMutation, useQuery, useQueryClient } from '@tanstack/react-query';
import { useAuth } from '@/features/auth/hooks/useAuth';
import {
  fetchLeaderboard,
  fetchStudentHome,
  saveMyCompanion,
  saveMyCompanionOutfit,
  type LeaderboardPeriod,
  type LeaderboardScope,
} from '../services/gamificationService';

export function useStudentHome() {
  const { user, profile } = useAuth();
  return useQuery({
    queryKey: ['student-home', user?.id],
    queryFn: fetchStudentHome,
    enabled: Boolean(user?.id) && !profile?.must_change_password,
  });
}

export function useLeaderboard(period: LeaderboardPeriod, scope: LeaderboardScope, limit = 10) {
  const { user, profile } = useAuth();
  return useQuery({
    queryKey: ['leaderboard', user?.id, period, scope, limit, profile?.class_name ?? null],
    queryFn: () => fetchLeaderboard(period, scope, limit),
    enabled: Boolean(user?.id) && !profile?.must_change_password,
    staleTime: 60_000,
  });
}

export function useSetCompanion() {
  const qc = useQueryClient();
  const { refreshProfile } = useAuth();
  return useMutation({
    mutationFn: saveMyCompanion,
    onSuccess: async () => {
      await Promise.all([
        qc.invalidateQueries({ queryKey: ['student-home'] }),
        qc.invalidateQueries({ queryKey: ['leaderboard'] }),
        refreshProfile(),
      ]);
    },
  });
}

export function useSetCompanionOutfit() {
  const { refreshProfile } = useAuth();
  return useMutation({
    mutationFn: saveMyCompanionOutfit,
    onSuccess: async () => {
      await refreshProfile();
    },
  });
}

/** Sau khi có hoạt động được cộng XP: làm mới mọi số liệu game hoá. */
export function useRefreshGamification() {
  const qc = useQueryClient();
  return () =>
    Promise.all([
      qc.invalidateQueries({ queryKey: ['student-home'] }),
      qc.invalidateQueries({ queryKey: ['daily-missions'] }),
      qc.invalidateQueries({ queryKey: ['leaderboard'] }),
      qc.invalidateQueries({ queryKey: ['my-badges'] }),
    ]);
}
