import { z } from 'zod';
import { supabase } from '@/lib/supabase';
import type { CompanionOutfit } from '../wardrobe';

export const COMPANION_KINDS = [
  'panda',
  'capy',
  'duck',
  'bunny',
  'code',
  'byte',
  'bit',
  'pixel',
  'unicorn',
  'axolotl',
  'fox',
  'penguin',
] as const;
export type CompanionKind = (typeof COMPANION_KINDS)[number];
export type LeaderboardPeriod = 'weekly' | 'all_time' | 'improved';
export type LeaderboardScope = 'school' | 'class';

const num = z.coerce.number();

const homeSchema = z.object({
  display_name: z.string(),
  class_name: z.string().nullable(),
  companion: z.enum(COMPANION_KINDS).catch('bit'),
  xp: num,
  level: num,
  level_title: z.string().nullable(),
  level_min_xp: num.nullable(),
  next_level: num.nullable(),
  next_level_title: z.string().nullable(),
  next_level_min_xp: num.nullable(),
  streak_days: num,
  longest_streak: num,
  studied_today: z.boolean(),
  today_xp: num,
  week_xp: num,
  continue_lessons: z.array(
    z.object({
      title: z.string(),
      lesson_slug: z.string(),
      topic_slug: z.string(),
      topic_title: z.string(),
      topic_code: z.string(),
      last_viewed_at: z.string().nullable(),
    }),
  ),
  badges: z.array(
    z.object({
      code: z.string(),
      name: z.string(),
      description: z.string(),
      icon: z.string(),
      xp_bonus: num,
      earned_at: z.string().nullable(),
    }),
  ),
  recent_xp: z.array(
    z.object({
      source_type: z.string(),
      amount: num,
      created_at: z.string(),
    }),
  ),
});

export type StudentHome = z.infer<typeof homeSchema>;
export type HomeBadge = StudentHome['badges'][number];

const rowSchema = z.object({
  rank: num,
  display_name: z.string(),
  avatar_url: z.string().nullable(),
  class_name: z.string().nullable(),
  level: num,
  level_title: z.string().nullable(),
  companion: z.enum(COMPANION_KINDS).catch('bit'),
  value: num,
  is_me: z.boolean(),
});

const leaderboardSchema = z.object({
  period: z.enum(['weekly', 'all_time', 'improved']),
  scope: z.enum(['school', 'class']),
  class_name: z.string().nullable(),
  need_class: z.boolean(),
  participants: num,
  rows: z.array(rowSchema),
  me: z
    .object({
      rank: num.nullable(),
      value: num,
      in_top: z.boolean(),
      gap_to_top: num,
    })
    .nullable(),
  most_improved: z
    .object({
      display_name: z.string(),
      class_name: z.string().nullable(),
      companion: z.enum(COMPANION_KINDS).catch('bit'),
      level: num,
      value: num,
      is_me: z.boolean(),
    })
    .nullable(),
});

export type Leaderboard = z.infer<typeof leaderboardSchema>;
export type LeaderboardRow = Leaderboard['rows'][number];

export async function fetchStudentHome(): Promise<StudentHome> {
  const { data, error } = await supabase.rpc('get_student_home');
  if (error) throw new Error(error.message);
  return homeSchema.parse(data);
}

export async function fetchLeaderboard(
  period: LeaderboardPeriod,
  scope: LeaderboardScope,
  limit = 10,
): Promise<Leaderboard> {
  const { data, error } = await supabase.rpc('get_leaderboard_v2', {
    p_period: period,
    p_scope: scope,
    p_limit: limit,
  });
  if (error) throw new Error(error.message);
  return leaderboardSchema.parse(data);
}

export async function saveMyCompanion(kind: CompanionKind): Promise<CompanionKind> {
  const { error } = await supabase.rpc('set_my_companion', { p_companion: kind });
  if (error) throw new Error(error.message);
  return kind;
}

/** Lưu bộ đồ cho nhân vật; máy chủ kiểm tra món tồn tại, đúng ô và đã mở khóa. */
export async function saveMyCompanionOutfit(outfit: CompanionOutfit): Promise<CompanionOutfit> {
  const { data, error } = await supabase.rpc('set_my_companion_outfit', { p_outfit: outfit });
  if (error) throw new Error(error.message);
  return z.record(z.string(), z.string()).parse(data) as CompanionOutfit;
}
