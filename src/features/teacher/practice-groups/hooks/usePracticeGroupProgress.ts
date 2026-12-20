import { useQuery } from '@tanstack/react-query';
import { useAuth } from '@/features/auth/hooks/useAuth';
import { fetchPracticeGroupProgress } from '../services/practiceGroupProgressService';

export function usePracticeGroupProgress(classFilter?: string) {
  const { profile } = useAuth();
  const enabled = Boolean(profile && (profile.role === 'teacher' || profile.role === 'admin'));
  return useQuery({
    queryKey: ['teacher-practice-group-progress', classFilter ?? ''],
    queryFn: () => fetchPracticeGroupProgress(classFilter),
    enabled,
    staleTime: 1000 * 60,
    retry: false,
  });
}
