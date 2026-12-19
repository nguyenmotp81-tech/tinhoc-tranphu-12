import { useMutation, useQuery, useQueryClient } from '@tanstack/react-query';
import { useAuth } from '@/features/auth/hooks/useAuth';
import type { QuestionAnswer } from '@/types/domain';
import {
  fetchMyPracticeHistory,
  fetchPracticeQuestions,
  fetchPublishedTopics,
  fetchTopicQuestionCounts,
  submitPracticeQuestionAnswer,
  type PracticeFilterParams,
} from '../services/practiceService';

export function useTopicPracticeQuestions(params: PracticeFilterParams, enabled = true) {
  const { user } = useAuth();
  return useQuery({
    queryKey: ['practice-questions', user?.id, params],
    enabled: Boolean(user?.id) && enabled,
    staleTime: 1000 * 60 * 3,
    queryFn: () => fetchPracticeQuestions(params),
  });
}

export function usePracticeTopics() {
  const { user } = useAuth();
  return useQuery({
    queryKey: ['practice-topics', user?.id],
    enabled: Boolean(user?.id),
    staleTime: 1000 * 60 * 5,
    queryFn: fetchPublishedTopics,
  });
}

export function useTopicQuestionCounts() {
  const { user } = useAuth();
  return useQuery({
    queryKey: ['topic-question-counts', user?.id],
    enabled: Boolean(user?.id),
    staleTime: 1000 * 60 * 5,
    queryFn: fetchTopicQuestionCounts,
  });
}

export function useSubmitPracticeAnswer() {
  const queryClient = useQueryClient();
  const { refreshProfile } = useAuth();
  return useMutation({
    mutationFn: ({
      questionId,
      selectedAnswer,
      timeSpentSec,
    }: {
      questionId: string;
      selectedAnswer: QuestionAnswer;
      timeSpentSec?: number;
    }) => submitPracticeQuestionAnswer(questionId, selectedAnswer, timeSpentSec),
    onSuccess: () => {
      void queryClient.invalidateQueries({ queryKey: ['profile'] });
      void queryClient.invalidateQueries({ queryKey: ['student-dashboard'] });
      void queryClient.invalidateQueries({ queryKey: ['student-home'] });
      void queryClient.invalidateQueries({ queryKey: ['daily-missions'] });
      void queryClient.invalidateQueries({ queryKey: ['leaderboard'] });
      void queryClient.invalidateQueries({ queryKey: ['my-badges'] });
      void queryClient.invalidateQueries({ queryKey: ['my-topic-mastery'] });
      void queryClient.invalidateQueries({ queryKey: ['practice-history'] });
      void refreshProfile();
    },
  });
}

export function useMyPracticeHistory() {
  const { user } = useAuth();
  return useQuery({
    queryKey: ['practice-history', user?.id],
    enabled: Boolean(user?.id),
    staleTime: 1000 * 30,
    queryFn: () => fetchMyPracticeHistory(user!.id),
  });
}
