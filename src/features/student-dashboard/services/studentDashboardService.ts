import { supabase } from '@/lib/supabase';
import type {
  BadgeRow,
  DailyMissionItem,
  LevelInfo,
  StudentAssignmentItem,
  SubmissionStatus,
  TopicMasteryItem,
} from '@/types/domain';

export async function fetchLevels(): Promise<LevelInfo[]> {
  const { data, error } = await supabase
    .from('levels')
    .select('*')
    .order('level', { ascending: true });

  if (error) {
    throw new Error(error.message);
  }
  return data ?? [];
}

export async function fetchDailyMissions(): Promise<DailyMissionItem[]> {
  const { data, error } = await supabase.rpc('ensure_daily_missions');
  if (error) {
    throw new Error(error.message);
  }
  return data ?? [];
}

export async function claimDailyMissionReward(userMissionId: string): Promise<{
  claimed: boolean;
  xp_earned: number;
}> {
  const { data, error } = await supabase.rpc('claim_daily_mission', {
    p_user_mission_id: userMissionId,
  });

  if (error) {
    throw new Error(error.message);
  }

  const parsed = data as { claimed?: boolean; xp_earned?: number } | null;
  return {
    claimed: Boolean(parsed?.claimed),
    xp_earned: Number(parsed?.xp_earned ?? 0),
  };
}

export async function fetchMyTopicMastery(): Promise<TopicMasteryItem[]> {
  const { data, error } = await supabase.rpc('get_my_topic_mastery');
  if (error) {
    throw new Error(error.message);
  }
  return data ?? [];
}

export async function fetchStudentAssignments(userId: string): Promise<StudentAssignmentItem[]> {
  const { data: assignments, error } = await supabase
    .from('assignments')
    .select('id, title, description, assignment_type, target_count, due_at, target_class_name')
    .eq('is_published', true)
    .order('due_at', { ascending: true, nullsFirst: false })
    .limit(6);

  if (error) {
    throw new Error(error.message);
  }

  const ids = (assignments ?? []).map((a) => a.id);
  const submissionMap = new Map<string, { status: SubmissionStatus; score: number | null }>();

  if (ids.length > 0) {
    const { data: submissions, error: subErr } = await supabase
      .from('assignment_submissions')
      .select('assignment_id, status, score')
      .eq('student_id', userId)
      .in('assignment_id', ids);

    if (subErr) {
      throw new Error(subErr.message);
    }

    for (const sub of submissions ?? []) {
      submissionMap.set(sub.assignment_id, {
        status: sub.status,
        score: sub.score,
      });
    }
  }

  return (assignments ?? []).map((item) => {
    const sub = submissionMap.get(item.id);
    return {
      id: item.id,
      title: item.title,
      description: item.description,
      assignment_type: item.assignment_type,
      target_count: item.target_count,
      due_at: item.due_at,
      target_class_name: item.target_class_name,
      status: sub?.status ?? 'pending',
      score: sub?.score ?? null,
    };
  });
}

export async function fetchBadgesWithEarnedStatus(userId: string): Promise<
  Array<BadgeRow & { earned_at: string | null }>
> {
  const [{ data: allBadges, error: badgesErr }, { data: earned, error: earnedErr }] =
    await Promise.all([
      supabase.from('badges').select('*').order('rule_threshold', { ascending: true }),
      supabase.from('user_badges').select('badge_id, earned_at').eq('user_id', userId),
    ]);

  if (badgesErr) throw new Error(badgesErr.message);
  if (earnedErr) throw new Error(earnedErr.message);

  const earnedMap = new Map<string, string>();
  for (const row of earned ?? []) {
    earnedMap.set(row.badge_id, row.earned_at);
  }

  return (allBadges ?? []).map((badge) => ({
    ...badge,
    earned_at: earnedMap.get(badge.id) ?? null,
  }));
}
