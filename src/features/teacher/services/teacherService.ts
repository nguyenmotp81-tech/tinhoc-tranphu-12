import { FunctionsHttpError } from '@supabase/supabase-js';
import { supabase } from '@/lib/supabase';
import type {
  AdminUserSearchRow,
  AuditLogRow,
  ManageAccountPayload,
  ProvisionAccountsPayload,
  ProvisionAccountsResponse,
  StudentProgressRow,
  StudentsOverview,
  StudentTopicStatRow,
  UserRole,
} from '@/types/domain';

export async function fetchStudentsOverview(classFilter?: string): Promise<StudentsOverview> {
  const { data, error } = await supabase.rpc('get_students_overview', {
    p_class_name: classFilter?.trim() || null,
  });

  if (error) {
    throw new Error(error.message);
  }

  const parsed = data as Partial<StudentsOverview> | null;
  return {
    student_count: Number(parsed?.student_count ?? 0),
    active_this_week: Number(parsed?.active_this_week ?? 0),
    avg_exam_score: parsed?.avg_exam_score ?? null,
    assignment_completion_rate: parsed?.assignment_completion_rate ?? null,
    needs_attention_count: Number(parsed?.needs_attention_count ?? 0),
    available_classes: Array.isArray(parsed?.available_classes) ? parsed.available_classes : [],
  };
}

export async function fetchStudentsProgress(
  classFilter?: string,
  forExport = false,
): Promise<StudentProgressRow[]> {
  const { data, error } = await supabase.rpc('get_students_progress', {
    p_class_name: classFilter?.trim() || null,
    p_for_export: forExport,
  });

  if (error) {
    throw new Error(error.message);
  }
  return data ?? [];
}

export async function fetchStudentsTopicStats(
  classFilter?: string,
): Promise<StudentTopicStatRow[]> {
  const { data, error } = await supabase.rpc('get_students_topic_stats', {
    p_class_name: classFilter?.trim() || null,
  });

  if (error) {
    throw new Error(error.message);
  }
  return data ?? [];
}

async function edgeFunctionErrorMessage(error: Error, fallback: string): Promise<string> {
  if (error instanceof FunctionsHttpError) {
    const payload = (await error.context.json().catch(() => null)) as { error?: string } | null;
    if (payload?.error) return payload.error;
  }
  return fallback;
}

export async function provisionAccounts(
  payload: ProvisionAccountsPayload,
): Promise<ProvisionAccountsResponse> {
  const { data, error } = await supabase.functions.invoke<
    ProvisionAccountsResponse & { error?: string }
  >('provision-accounts', { body: payload });

  if (error) {
    throw new Error(
      await edgeFunctionErrorMessage(error, 'Không thể kết nối dịch vụ cấp tài khoản. Vui lòng thử lại sau.'),
    );
  }
  if (!data) {
    throw new Error('Không nhận được phản hồi từ máy chủ cấp tài khoản.');
  }
  if (data.error) {
    throw new Error(data.error);
  }
  return data;
}

export async function manageAccount(payload: ManageAccountPayload): Promise<void> {
  const { data, error } = await supabase.functions.invoke<{ ok?: boolean; error?: string }>(
    'manage-account',
    { body: payload },
  );

  if (error) {
    throw new Error(
      await edgeFunctionErrorMessage(error, 'Không thể kết nối dịch vụ quản lý tài khoản. Vui lòng thử lại sau.'),
    );
  }
  if (data?.error) {
    throw new Error(data.error);
  }
}

export async function adminSearchUsers(params: {
  query?: string;
  role?: UserRole | '';
  limit?: number;
  offset?: number;
}): Promise<AdminUserSearchRow[]> {
  const { data, error } = await supabase.rpc('admin_search_users', {
    p_query: params.query?.trim() || null,
    p_role: params.role || null,
    p_limit: params.limit ?? 50,
    p_offset: params.offset ?? 0,
  });

  if (error) {
    throw new Error(error.message);
  }
  return data ?? [];
}

export async function adminSetUserRole(
  targetUserId: string,
  newRole: UserRole,
): Promise<void> {
  const { error } = await supabase.rpc('admin_set_user_role', {
    p_target_user_id: targetUserId,
    p_new_role: newRole,
  });

  if (error) {
    throw new Error(error.message);
  }
}

export async function fetchAuditLogs(limit = 20): Promise<AuditLogRow[]> {
  const { data, error } = await supabase
    .from('audit_logs')
    .select('*')
    .order('created_at', { ascending: false })
    .limit(limit);

  if (error) {
    throw new Error(error.message);
  }
  return data ?? [];
}
