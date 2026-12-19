import { useMutation, useQuery, useQueryClient } from '@tanstack/react-query';
import {
  createLesson,
  createLessonCheckQuestion,
  createTopic,
  deleteLesson,
  deleteTopic,
  fetchAllTopicsWithLessons,
  fetchCmsLessonCheckQuestions,
  removeOrArchiveCheckQuestion,
  swapLessonOrders,
  updateLesson,
  updateTopic,
} from '../services/cmsService';

export function useCmsTopicsWithLessons() {
  return useQuery({
    queryKey: ['cms-topics'],
    queryFn: fetchAllTopicsWithLessons,
  });
}

export function useCreateTopic() {
  const qc = useQueryClient();
  return useMutation({
    mutationFn: createTopic,
    onSuccess: () => {
      void qc.invalidateQueries({ queryKey: ['cms-topics'] });
      void qc.invalidateQueries({ queryKey: ['published-library'] });
    },
  });
}

export function useUpdateTopic() {
  const qc = useQueryClient();
  return useMutation({
    mutationFn: ({
      topicId,
      updates,
    }: {
      topicId: string;
      updates: Parameters<typeof updateTopic>[1];
    }) => updateTopic(topicId, updates),
    onSuccess: () => {
      void qc.invalidateQueries({ queryKey: ['cms-topics'] });
      void qc.invalidateQueries({ queryKey: ['published-library'] });
    },
  });
}

export function useDeleteTopic() {
  const qc = useQueryClient();
  return useMutation({
    mutationFn: deleteTopic,
    onSuccess: () => {
      void qc.invalidateQueries({ queryKey: ['cms-topics'] });
      void qc.invalidateQueries({ queryKey: ['published-library'] });
    },
  });
}

export function useCreateLesson() {
  const qc = useQueryClient();
  return useMutation({
    mutationFn: createLesson,
    onSuccess: () => {
      void qc.invalidateQueries({ queryKey: ['cms-topics'] });
      void qc.invalidateQueries({ queryKey: ['published-library'] });
    },
  });
}

export function useUpdateLesson() {
  const qc = useQueryClient();
  return useMutation({
    mutationFn: ({
      lessonId,
      updates,
    }: {
      lessonId: string;
      updates: Parameters<typeof updateLesson>[1];
    }) => updateLesson(lessonId, updates),
    onSuccess: () => {
      void qc.invalidateQueries({ queryKey: ['cms-topics'] });
      void qc.invalidateQueries({ queryKey: ['published-library'] });
      void qc.invalidateQueries({ queryKey: ['lesson-detail'] });
    },
  });
}

export function useDeleteLesson() {
  const qc = useQueryClient();
  return useMutation({
    mutationFn: deleteLesson,
    onSuccess: () => {
      void qc.invalidateQueries({ queryKey: ['cms-topics'] });
      void qc.invalidateQueries({ queryKey: ['published-library'] });
    },
  });
}

export function useSwapLessonOrders() {
  const qc = useQueryClient();
  return useMutation({
    mutationFn: ({
      first,
      second,
    }: {
      first: { id: string; order_index: number };
      second: { id: string; order_index: number };
    }) => swapLessonOrders(first, second),
    onSuccess: () => {
      void qc.invalidateQueries({ queryKey: ['cms-topics'] });
      void qc.invalidateQueries({ queryKey: ['published-library'] });
    },
  });
}

export function useCmsLessonChecks(lessonId: string | null) {
  return useQuery({
    queryKey: ['cms-lesson-checks', lessonId],
    queryFn: () => fetchCmsLessonCheckQuestions(lessonId!),
    enabled: Boolean(lessonId),
  });
}

export function useCreateLessonCheckQuestion() {
  const qc = useQueryClient();
  return useMutation({
    mutationFn: createLessonCheckQuestion,
    onSuccess: (_data, vars) => {
      void qc.invalidateQueries({ queryKey: ['cms-lesson-checks', vars.lesson_id] });
      void qc.invalidateQueries({ queryKey: ['lesson-detail'] });
    },
  });
}

export function useRemoveCheckQuestion(lessonId: string | null) {
  const qc = useQueryClient();
  return useMutation({
    mutationFn: removeOrArchiveCheckQuestion,
    onSuccess: () => {
      void qc.invalidateQueries({ queryKey: ['cms-lesson-checks', lessonId] });
      void qc.invalidateQueries({ queryKey: ['lesson-detail'] });
    },
  });
}
