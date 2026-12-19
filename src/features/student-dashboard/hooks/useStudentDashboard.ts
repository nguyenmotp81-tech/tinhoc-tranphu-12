import { useMutation, useQuery, useQueryClient } from '@tanstack/react-query';
import { useAuth } from '@/features/auth/hooks/useAuth';
import {
  claimDailyMissionReward,
  fetchBadgesWithEarnedStatus,
  fetchDailyMissions,
  fetchLevels,
  fetchMyTopicMastery,
  fetchStudentAssignments,
} from '../services/studentDashboardService';

export function useLevels() {
  return useQuery({
    queryKey: ['levels'],
    queryFn: fetchLevels,
    staleTime: 10 * 60_000,
  });
}

export function useDailyMissions() {
  const { user, profile } = useAuth();
  return useQuery({
    queryKey: ['daily-missions', user?.id],
    queryFn: fetchDailyMissions,
    enabled: Boolean(user?.id) && !profile?.must_change_password,
  });
}

export function useClaimDailyMission() {
  const qc = useQueryClient();
  const { refreshProfile } = useAuth();

  return useMutation({
    mutationFn: claimDailyMissionReward,
    onSuccess: async () => {
      await Promise.all([
        qc.invalidateQueries({ queryKey: ['daily-missions'] }),
        qc.invalidateQueries({ queryKey: ['student-home'] }),
        qc.invalidateQueries({ queryKey: ['leaderboard'] }),
        qc.invalidateQueries({ queryKey: ['my-badges'] }),
        refreshProfile(),
      ]);
    },
  });
}

export function useMyTopicMastery() {
  const { user, profile } = useAuth();
  return useQuery({
    queryKey: ['my-topic-mastery', user?.id, profile?.track],
    queryFn: fetchMyTopicMastery,
    enabled: Boolean(user?.id) && !profile?.must_change_password,
  });
}

export function useStudentAssignments() {
  const { user } = useAuth();
  return useQuery({
    queryKey: ['student-assignments', user?.id],
    queryFn: () => fetchStudentAssignments(user!.id),
    enabled: Boolean(user?.id),
  });
}

export function useMyBadges() {
  const { user } = useAuth();
  return useQuery({
    queryKey: ['my-badges', user?.id],
    queryFn: () => fetchBadgesWithEarnedStatus(user!.id),
    enabled: Boolean(user?.id),
  });
}
