import { keepPreviousData, useMutation, useQuery, useQueryClient } from '@tanstack/react-query';
import {
  fetchBankQuestions,
  importBankQuestions,
  setQuestionArchived,
  upsertBankQuestion,
  type BankFilters,
  type ImportRowPayload,
  type UpsertQuestionInput,
} from '../services/questionBankService';

export function useBankQuestions(filters: BankFilters) {
  return useQuery({
    queryKey: ['question-bank', filters],
    queryFn: () => fetchBankQuestions(filters),
    placeholderData: keepPreviousData,
  });
}

function useInvalidateBank() {
  const qc = useQueryClient();
  return () => {
    void qc.invalidateQueries({ queryKey: ['question-bank'] });
    void qc.invalidateQueries({ queryKey: ['topic-question-counts'] });
    void qc.invalidateQueries({ queryKey: ['practice-questions'] });
  };
}

export function useUpsertBankQuestion() {
  const invalidate = useInvalidateBank();
  return useMutation({
    mutationFn: (input: UpsertQuestionInput) => upsertBankQuestion(input),
    onSuccess: invalidate,
  });
}

export function useSetQuestionArchived() {
  const invalidate = useInvalidateBank();
  return useMutation({
    mutationFn: ({ id, archived }: { id: string; archived: boolean }) =>
      setQuestionArchived(id, archived),
    onSuccess: invalidate,
  });
}

export function useImportBankQuestions() {
  const invalidate = useInvalidateBank();
  return useMutation({
    mutationFn: (rows: ImportRowPayload[]) => importBankQuestions(rows),
    onSuccess: invalidate,
  });
}
