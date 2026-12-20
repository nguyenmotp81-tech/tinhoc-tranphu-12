import { cheer } from '@/features/gamification/cheer';
import { useEffect, useRef } from 'react';
import { useMutation, useQuery, useQueryClient } from '@tanstack/react-query';
import { useAuth } from '@/features/auth/hooks/useAuth';
import type { QuestionAnswer } from '@/types/domain';
import {
  fetchMyPracticeHistory,
  fetchPracticeGroupQuestions,
  fetchPracticeGroups,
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

export function usePracticeGroups(topicId: string | null) {
  const { user } = useAuth();
  const query = useQuery({
    queryKey: ['practice-groups', user?.id, topicId],
    enabled: Boolean(user?.id) && Boolean(topicId),
    staleTime: 1000 * 30,
    queryFn: () => fetchPracticeGroups(topicId!),
  });

  // Nhân vật đồng hành chúc mừng khi một nhóm vừa chuyển từ "đang làm" sang "đã làm hết"
  // (so sánh tiến độ do máy chủ trả về giữa hai lần tải, không tự đếm ở trình duyệt).
  const previous = useRef<{ topicId: string | null; answered: Map<number, number> } | null>(null);
  useEffect(() => {
    const groups = query.data;
    if (!groups) return;
    const before = previous.current;
    if (before && before.topicId === topicId) {
      for (const g of groups) {
        const was = before.answered.get(g.group_no);
        if (was !== undefined && was < g.question_count && g.answered_count >= g.question_count) {
          // Thưởng do máy chủ ghi khi nhóm vừa hoàn thành: 40 XP + 10 XP/sao (chỉ lần đầu)
          const fresh = g.completed_at !== null && Date.now() - new Date(g.completed_at).getTime() < 5 * 60_000;
          cheer({
            kind: 'practice_group',
            groupNo: g.group_no,
            correct: g.correct_count,
            total: g.question_count,
            stars: g.stars ?? undefined,
            xp: fresh && g.stars !== null ? 40 + g.stars * 10 : undefined,
          });
          break;
        }
      }
    }
    previous.current = { topicId, answered: new Map(groups.map((g) => [g.group_no, g.answered_count])) };
  }, [query.data, topicId]);

  return query;
}

export function usePracticeGroupQuestions(topicId: string | null, groupNo: number | null) {
  const { user } = useAuth();
  return useQuery({
    queryKey: ['practice-group-questions', user?.id, topicId, groupNo],
    enabled: Boolean(user?.id) && Boolean(topicId) && groupNo !== null,
    staleTime: 1000 * 60 * 3,
    queryFn: () => fetchPracticeGroupQuestions(topicId!, groupNo!),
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
      void queryClient.invalidateQueries({ queryKey: ['practice-groups'] });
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
