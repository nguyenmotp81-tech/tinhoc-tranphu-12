import { useMutation, useQuery, useQueryClient } from '@tanstack/react-query';
import { useAuth } from '@/features/auth/hooks/useAuth';
import type { QuestionAnswer } from '@/types/domain';
import {
  completeLesson,
  fetchLessonDetail,
  fetchPublishedLibrary,
  saveLessonNote,
  searchPublishedLessons,
  submitLessonCheckAnswer,
} from '../services/libraryService';

export function usePublishedLibrary() {
  const { user } = useAuth();
  return useQuery({
    queryKey: ['published-library', user?.id],
    queryFn: () => fetchPublishedLibrary(user!.id),
    enabled: Boolean(user?.id),
  });
}

export function useSearchLessons(keyword: string) {
  return useQuery({
    queryKey: ['search-lessons', keyword.trim()],
    queryFn: () => searchPublishedLessons(keyword),
    enabled: keyword.trim().length >= 2,
    staleTime: 15_000,
  });
}

export function useLessonDetail(topicSlug?: string, lessonSlug?: string) {
  const { user } = useAuth();
  return useQuery({
    queryKey: ['lesson-detail', user?.id, topicSlug, lessonSlug],
    queryFn: () => fetchLessonDetail(user!.id, topicSlug!, lessonSlug!),
    enabled: Boolean(user?.id && topicSlug && lessonSlug),
  });
}

export function useSubmitLessonCheck(topicSlug?: string, lessonSlug?: string) {
  const qc = useQueryClient();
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
    }) => submitLessonCheckAnswer(questionId, selectedAnswer, timeSpentSec),
    onSuccess: async () => {
      await Promise.all([
        qc.invalidateQueries({ queryKey: ['lesson-detail', undefined, topicSlug, lessonSlug], exact: false }),
        qc.invalidateQueries({ queryKey: ['daily-missions'] }),
        qc.invalidateQueries({ queryKey: ['my-topic-mastery'] }),
        qc.invalidateQueries({ queryKey: ['student-home'] }),
        qc.invalidateQueries({ queryKey: ['leaderboard'] }),
        qc.invalidateQueries({ queryKey: ['my-badges'] }),
        refreshProfile(),
      ]);
    },
  });
}

export function useCompleteLesson() {
  const qc = useQueryClient();
  const { refreshProfile } = useAuth();

  return useMutation({
    mutationFn: (lessonId: string) => completeLesson(lessonId),
    onSuccess: async () => {
      await Promise.all([
        qc.invalidateQueries({ queryKey: ['lesson-detail'] }),
        qc.invalidateQueries({ queryKey: ['published-library'] }),
        qc.invalidateQueries({ queryKey: ['daily-missions'] }),
        qc.invalidateQueries({ queryKey: ['my-topic-mastery'] }),
        qc.invalidateQueries({ queryKey: ['my-badges'] }),
        qc.invalidateQueries({ queryKey: ['student-home'] }),
        qc.invalidateQueries({ queryKey: ['leaderboard'] }),
        refreshProfile(),
      ]);
    },
  });
}

export function useSaveLessonNote() {
  const { user } = useAuth();
  const qc = useQueryClient();

  return useMutation({
    mutationFn: ({ lessonId, content }: { lessonId: string; content: string }) =>
      saveLessonNote(user!.id, lessonId, content),
    onSuccess: () => {
      void qc.invalidateQueries({ queryKey: ['lesson-detail'] });
    },
  });
}
