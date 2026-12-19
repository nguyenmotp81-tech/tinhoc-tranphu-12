import { useMutation, useQuery, useQueryClient } from '@tanstack/react-query';
import { useAuth } from '@/features/auth/hooks/useAuth';
import {
  createTeacherAssignment,
  fetchAssignableCatalog,
  fetchExamDistributionStats,
  fetchStudentDetailReport,
  fetchTeacherAnalytics,
  fetchTeacherAssignmentDetail,
  fetchTeacherAssignments,
  toggleAssignmentPublished,
  type CreateAssignmentPayload,
} from '../services/teacherAnalyticsService';

function useIsTeacher() {
  const { profile } = useAuth();
  return Boolean(profile && (profile.role === 'teacher' || profile.role === 'admin'));
}

export function useTeacherAnalytics(classFilter?: string) {
  const enabled = useIsTeacher();
  return useQuery({
    queryKey: ['teacher-analytics', classFilter ?? ''],
    queryFn: () => fetchTeacherAnalytics(classFilter),
    enabled,
  });
}

export function useExamDistributionStats(examId: string | null, classFilter?: string) {
  const enabled = useIsTeacher();
  return useQuery({
    queryKey: ['teacher-exam-dist', examId, classFilter ?? ''],
    queryFn: () => fetchExamDistributionStats(examId!, classFilter),
    enabled: enabled && Boolean(examId),
  });
}

export function useStudentDetailReport(studentId: string | null) {
  const enabled = useIsTeacher();
  return useQuery({
    queryKey: ['teacher-student-detail', studentId],
    queryFn: () => fetchStudentDetailReport(studentId!),
    enabled: enabled && Boolean(studentId),
  });
}

export function useTeacherAssignments(classFilter?: string) {
  const enabled = useIsTeacher();
  return useQuery({
    queryKey: ['teacher-assignments', classFilter ?? ''],
    queryFn: () => fetchTeacherAssignments(classFilter),
    enabled,
  });
}

export function useTeacherAssignmentDetail(assignmentId: string | null) {
  const enabled = useIsTeacher();
  return useQuery({
    queryKey: ['teacher-assignment-detail', assignmentId],
    queryFn: () => fetchTeacherAssignmentDetail(assignmentId!),
    enabled: enabled && Boolean(assignmentId),
  });
}

export function useAssignableCatalog() {
  const enabled = useIsTeacher();
  return useQuery({
    queryKey: ['teacher-assignable-catalog'],
    queryFn: fetchAssignableCatalog,
    enabled,
    staleTime: 2 * 60_000,
  });
}

export function useCreateTeacherAssignment() {
  const qc = useQueryClient();
  return useMutation({
    mutationFn: (payload: CreateAssignmentPayload) => createTeacherAssignment(payload),
    onSuccess: () => {
      void qc.invalidateQueries({ queryKey: ['teacher-assignments'] });
      void qc.invalidateQueries({ queryKey: ['teacher-analytics'] });
      void qc.invalidateQueries({ queryKey: ['students-overview'] });
      void qc.invalidateQueries({ queryKey: ['students-progress'] });
    },
  });
}

export function useToggleAssignmentPublished() {
  const qc = useQueryClient();
  return useMutation({
    mutationFn: ({ id, isPublished }: { id: string; isPublished: boolean }) =>
      toggleAssignmentPublished(id, isPublished),
    onSuccess: () => {
      void qc.invalidateQueries({ queryKey: ['teacher-assignments'] });
      void qc.invalidateQueries({ queryKey: ['teacher-assignment-detail'] });
    },
  });
}
