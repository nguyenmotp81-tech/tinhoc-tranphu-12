import { cheer } from '@/features/gamification/cheer';
import { useMutation, useQuery, useQueryClient } from '@tanstack/react-query';
import { useAuth } from '@/features/auth/hooks/useAuth';
import type { StudyTrack } from '@/types/domain';
import {
  fetchAttemptReview,
  fetchExamCatalog,
  fetchMyExamHistory,
  startExamAttempt,
  submitExamAttempt,
} from '../services/examService';

export function useExamCatalog() {
  const { user } = useAuth();
  return useQuery({
    queryKey: ['exam-catalog', user?.id],
    enabled: Boolean(user?.id),
    staleTime: 1000 * 30,
    queryFn: fetchExamCatalog,
  });
}

export function useMyExamHistory() {
  const { user } = useAuth();
  return useQuery({
    queryKey: ['exam-history', user?.id],
    enabled: Boolean(user?.id),
    staleTime: 1000 * 30,
    queryFn: fetchMyExamHistory,
  });
}

export function useStartExamAttempt() {
  return useMutation({
    mutationFn: ({ examId, track }: { examId: string; track: StudyTrack }) =>
      startExamAttempt(examId, track),
  });
}

export function useSubmitExamAttempt() {
  const qc = useQueryClient();
  const { refreshProfile } = useAuth();
  return useMutation({
    mutationFn: (attemptId: string) => submitExamAttempt(attemptId),
    onSuccess: (result) => {
      cheer({ kind: 'exam', score: result.score, xp: result.xp_earned });
      void qc.invalidateQueries({ queryKey: ['exam-catalog'] });
      void qc.invalidateQueries({ queryKey: ['exam-history'] });
      void qc.invalidateQueries({ queryKey: ['profile'] });
      void qc.invalidateQueries({ queryKey: ['student-dashboard'] });
      void qc.invalidateQueries({ queryKey: ['student-home'] });
      void qc.invalidateQueries({ queryKey: ['daily-missions'] });
      void qc.invalidateQueries({ queryKey: ['leaderboard'] });
      void qc.invalidateQueries({ queryKey: ['my-badges'] });
      void qc.invalidateQueries({ queryKey: ['my-topic-mastery'] });
      void refreshProfile();
    },
  });
}

export function useAttemptReview(attemptId: string | undefined) {
  return useQuery({
    queryKey: ['exam-review', attemptId],
    enabled: Boolean(attemptId),
    queryFn: () => fetchAttemptReview(attemptId!),
  });
}
