import { z } from 'zod';
import { supabase } from '@/lib/supabase';

const num = z.coerce.number();

const progressSchema = z.object({
  classes: z.array(z.string()),
  total_groups: num,
  topics: z.array(
    z.object({
      topic_id: z.string(),
      code: z.string(),
      title: z.string(),
      group_count: num,
    }),
  ),
  students: z.array(
    z.object({
      student_id: z.string(),
      full_name: z.string(),
      username: z.string(),
      class_name: z.string().nullable(),
      groups_completed: num,
      stars: num,
      three_star_groups: num,
      last_completed_at: z.string().nullable(),
      topics: z.record(z.string(), z.object({ done: num, stars: num })),
    }),
  ),
});

export type PracticeGroupProgress = z.infer<typeof progressSchema>;
export type PracticeGroupStudentRow = PracticeGroupProgress['students'][number];

/** Tiến độ "Luyện đề các tỉnh" theo nhóm của từng học sinh (lọc tùy chọn theo lớp tự khai báo). */
export async function fetchPracticeGroupProgress(classFilter?: string): Promise<PracticeGroupProgress> {
  const { data, error } = await supabase.rpc('get_students_practice_group_progress', {
    p_class_name: classFilter?.trim() || null,
  });
  if (error) throw new Error(error.message);
  return progressSchema.parse(data);
}
