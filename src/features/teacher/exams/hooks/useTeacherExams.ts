import { useMutation, useQuery, useQueryClient } from '@tanstack/react-query';
import {
  addExamQuestions,
  assignExam,
  fetchExamAssignments,
  fetchExamItems,
  fetchExamResults,
  fetchTeacherExams,
  importExamQuestions,
  publishExam,
  removeExamQuestion,
  setAssignmentPublished,
  setExamArchived,
  unpublishExam,
  type AssignExamInput,
  type ExamImportRow,
} from '../services/teacherExamService';
import type { ExamSection } from '@/features/exams/services/examService';

export function useTeacherExams() {
  return useQuery({ queryKey: ['teacher-exams'], queryFn: fetchTeacherExams, staleTime: 1000 * 30 });
}

export function useExamItems(examId: string | null) {
  return useQuery({
    queryKey: ['teacher-exam-items', examId],
    enabled: Boolean(examId),
    queryFn: () => fetchExamItems(examId!),
  });
}

export function useExamAssignments(examId: string | null) {
  return useQuery({
    queryKey: ['teacher-exam-assignments', examId],
    enabled: Boolean(examId),
    queryFn: () => fetchExamAssignments(examId!),
  });
}

export function useExamResults(examId: string | null, className: string | null) {
  return useQuery({
    queryKey: ['teacher-exam-results', examId, className],
    enabled: Boolean(examId),
    queryFn: () => fetchExamResults(examId!, className),
  });
}

function useInvalidateExam() {
  const qc = useQueryClient();
  return (examId?: string) => {
    void qc.invalidateQueries({ queryKey: ['teacher-exams'] });
    void qc.invalidateQueries({ queryKey: ['exam-catalog'] });
    if (examId) {
      void qc.invalidateQueries({ queryKey: ['teacher-exam-items', examId] });
      void qc.invalidateQueries({ queryKey: ['teacher-exam-assignments', examId] });
      void qc.invalidateQueries({ queryKey: ['teacher-exam-results', examId] });
    }
  };
}

export function usePublishExam() {
  const invalidate = useInvalidateExam();
  return useMutation({
    mutationFn: (examId: string) => publishExam(examId),
    onSuccess: (_r, examId) => invalidate(examId),
  });
}

export function useUnpublishExam() {
  const invalidate = useInvalidateExam();
  return useMutation({
    mutationFn: (examId: string) => unpublishExam(examId),
    onSuccess: (_r, examId) => invalidate(examId),
  });
}

export function useSetExamArchived() {
  const invalidate = useInvalidateExam();
  return useMutation({
    mutationFn: ({ examId, archived }: { examId: string; archived: boolean }) =>
      setExamArchived(examId, archived),
    onSuccess: (_r, v) => invalidate(v.examId),
  });
}

export function useAddExamQuestions() {
  const invalidate = useInvalidateExam();
  return useMutation({
    mutationFn: ({
      examId,
      items,
    }: {
      examId: string;
      items: { question_id: string; section: ExamSection; order_index: number; points: number }[];
    }) => addExamQuestions(examId, items),
    onSuccess: (_r, v) => invalidate(v.examId),
  });
}

export function useRemoveExamQuestion() {
  const invalidate = useInvalidateExam();
  return useMutation({
    mutationFn: ({ examId, questionId }: { examId: string; questionId: string }) =>
      removeExamQuestion(examId, questionId),
    onSuccess: (_r, v) => invalidate(v.examId),
  });
}

export function useImportExamQuestions() {
  const invalidate = useInvalidateExam();
  const qc = useQueryClient();
  return useMutation({
    mutationFn: ({ examId, rows }: { examId: string; rows: ExamImportRow[] }) =>
      importExamQuestions(examId, rows),
    onSuccess: (_r, v) => {
      invalidate(v.examId);
      void qc.invalidateQueries({ queryKey: ['question-bank'] });
    },
  });
}

export function useAssignExam() {
  const invalidate = useInvalidateExam();
  return useMutation({
    mutationFn: (input: AssignExamInput) => assignExam(input),
    onSuccess: (_r, v) => invalidate(v.examId),
  });
}

export function useSetAssignmentPublished(examId: string) {
  const invalidate = useInvalidateExam();
  return useMutation({
    mutationFn: ({ id, published }: { id: string; published: boolean }) =>
      setAssignmentPublished(id, published),
    onSuccess: () => invalidate(examId),
  });
}
