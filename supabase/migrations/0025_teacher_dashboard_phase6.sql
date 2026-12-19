-- ============================================================================
-- 0025_teacher_dashboard_phase6.sql
-- Giai đoạn 6: Hoàn thiện Dashboard Giáo viên (100% dữ liệu thực tế từ CSDL)
--   1) get_teacher_analytics(p_class_name): tổng quan KPI, tỷ lệ đúng/sai,
--      tiến bộ 8 tuần gần nhất, so sánh các đề thi, và 4 nhóm gợi ý hỗ trợ
--      (chưa học, chậm tiến độ, yếu theo chủ đề, có tiến bộ).
--   2) get_student_detail_report(p_student_id): hồ sơ chi tiết 1 học sinh
--      (chủ đề đã/chưa hoàn thành, câu thường sai, kết quả các lần thi,
--      tiến bộ 8 tuần, lịch sử học tập) — KHÔNG đọc lesson_notes hay email.
--   3) teacher_create_assignment / get_teacher_assignments /
--      teacher_get_assignment_detail: giao bài lý thuyết, luyện tập, đề thi
--      cho toàn trường, cả lớp, nhóm học sinh hoặc từng học sinh.
-- Không thay đổi cấu trúc bảng/cột hiện có. Chạy lại nhiều lần an toàn.
-- ============================================================================

-- ---------------------------------------------------------------------------
-- 1. Phân tích tổng quan, biểu đồ & gợi ý hỗ trợ cho giáo viên
-- ---------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.get_teacher_analytics(p_class_name text DEFAULT NULL)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_filter text := NULLIF(trim(COALESCE(p_class_name, '')), '');
  v_today date := private.today_vn();
  v_week_start timestamptz := private.week_start_vn();
  v_week_start_date date := (v_week_start AT TIME ZONE 'Asia/Ho_Chi_Minh')::date;
  v_prev_week_start timestamptz := v_week_start - interval '7 days';
  v_total_published_lessons integer := 0;
  v_classes text[] := ARRAY[]::text[];
  v_summary jsonb;
  v_weekly_trend jsonb;
  v_exam_comparison jsonb;
  v_not_started jsonb;
  v_slow_progress jsonb;
  v_weak_topics jsonb;
  v_improving jsonb;
BEGIN
  PERFORM private.assert_can_use();

  IF NOT public.is_teacher_or_admin() THEN
    RAISE EXCEPTION 'Chỉ giáo viên hoặc quản trị viên mới có quyền xem phân tích lớp học.' USING ERRCODE = '42501';
  END IF;

  SELECT count(*)::integer INTO v_total_published_lessons
  FROM public.lessons l
  JOIN public.topics t ON t.id = l.topic_id
  WHERE l.is_published = true AND t.is_published = true;

  SELECT COALESCE(ARRAY_AGG(DISTINCT trim(p.class_name) ORDER BY trim(p.class_name)), ARRAY[]::text[])
  INTO v_classes
  FROM public.profiles p
  WHERE p.role = 'student'
    AND NULLIF(trim(COALESCE(p.class_name, '')), '') IS NOT NULL;

  -- A) Tổng quan KPI + tổng đúng/sai
  WITH target_students AS (
    SELECT p.id, p.last_active_date, p.xp, p.level, p.full_name, p.username, p.class_name
    FROM public.profiles p
    WHERE p.role = 'student'
      AND (
        v_filter IS NULL
        OR (v_filter = '__UNSET__' AND NULLIF(trim(COALESCE(p.class_name, '')), '') IS NULL)
        OR (v_filter <> '__UNSET__' AND p.class_name IS NOT NULL AND lower(trim(p.class_name)) = lower(v_filter))
      )
  ),
  per_student AS (
    SELECT
      ts.id,
      ts.last_active_date,
      (SELECT count(*) FROM public.lesson_progress lp WHERE lp.user_id = ts.id AND lp.status = 'completed') AS lessons_done,
      (SELECT count(*) FROM public.lesson_progress lp WHERE lp.user_id = ts.id) AS lessons_touched,
      (SELECT count(*) FROM public.practice_attempts pa WHERE pa.user_id = ts.id) AS practice_total,
      (SELECT count(*) FROM public.practice_attempts pa WHERE pa.user_id = ts.id AND pa.is_correct = true) AS practice_correct,
      (SELECT count(*) FROM public.exam_attempts ea WHERE ea.user_id = ts.id AND ea.status IN ('submitted', 'expired')) AS exams_done,
      (
        SELECT round(AVG(private.attempt_score10(ea.id)), 2)
        FROM public.exam_attempts ea
        WHERE ea.user_id = ts.id AND ea.attempt_number = 1 AND ea.status IN ('submitted', 'expired')
      ) AS avg_score10
    FROM target_students ts
  ),
  assign_stats AS (
    SELECT
      count(*) AS total_pairs,
      count(*) FILTER (WHERE s.status IN ('completed', 'late')) AS done_pairs
    FROM target_students ts
    JOIN public.assignments a ON a.is_published = true
      AND (
        a.target_class_name IS NULL
        OR (ts.class_name IS NOT NULL AND lower(trim(a.target_class_name)) = lower(trim(ts.class_name)))
        OR EXISTS (
          SELECT 1 FROM public.assignment_submissions s2
          WHERE s2.assignment_id = a.id AND s2.student_id = ts.id
        )
      )
    LEFT JOIN public.assignment_submissions s ON s.assignment_id = a.id AND s.student_id = ts.id
  )
  SELECT jsonb_build_object(
    'student_count', count(*),
    'active_students_count', count(*) FILTER (
      WHERE ps.last_active_date IS NOT NULL
         OR ps.lessons_touched > 0
         OR ps.practice_total > 0
         OR ps.exams_done > 0
    ),
    'inactive_students_count', count(*) FILTER (
      WHERE ps.last_active_date IS NULL
        AND ps.lessons_touched = 0
        AND ps.practice_total = 0
        AND ps.exams_done = 0
    ),
    'active_this_week', count(*) FILTER (WHERE ps.last_active_date >= v_week_start_date),
    'total_lessons_completed', COALESCE(SUM(ps.lessons_done), 0),
    'total_published_lessons', v_total_published_lessons,
    'total_practice_attempts', COALESCE(SUM(ps.practice_total), 0),
    'total_practice_correct', COALESCE(SUM(ps.practice_correct), 0),
    'total_practice_wrong', COALESCE(SUM(ps.practice_total - ps.practice_correct), 0),
    'avg_exam_score', round(AVG(ps.avg_score10), 2),
    'assignment_completion_rate', (
      SELECT CASE WHEN total_pairs > 0 THEN round((done_pairs::numeric / total_pairs::numeric) * 100, 1) ELSE NULL END
      FROM assign_stats
    ),
    'available_classes', v_classes
  )
  INTO v_summary
  FROM per_student ps;

  -- B) Tiến bộ qua 8 tuần gần nhất (giờ VN)
  WITH target_students AS (
    SELECT p.id
    FROM public.profiles p
    WHERE p.role = 'student'
      AND (
        v_filter IS NULL
        OR (v_filter = '__UNSET__' AND NULLIF(trim(COALESCE(p.class_name, '')), '') IS NULL)
        OR (v_filter <> '__UNSET__' AND p.class_name IS NOT NULL AND lower(trim(p.class_name)) = lower(v_filter))
      )
  ),
  weeks AS (
    SELECT
      gs AS offset_w,
      v_week_start - make_interval(weeks => gs) AS w_start,
      v_week_start - make_interval(weeks => gs - 1) AS w_end
    FROM generate_series(7, 0, -1) AS gs
  )
  SELECT COALESCE(jsonb_agg(jsonb_build_object(
    'week_label', to_char(w.w_start AT TIME ZONE 'Asia/Ho_Chi_Minh', 'DD/MM'),
    'week_start', (w.w_start AT TIME ZONE 'Asia/Ho_Chi_Minh')::date,
    'active_students', (
      SELECT count(DISTINCT uid)
      FROM (
        SELECT lp.user_id AS uid FROM public.lesson_progress lp
          JOIN target_students ts ON ts.id = lp.user_id
          WHERE lp.completed_at >= w.w_start AND lp.completed_at < w.w_end
        UNION
        SELECT pa.user_id FROM public.practice_attempts pa
          JOIN target_students ts ON ts.id = pa.user_id
          WHERE pa.created_at >= w.w_start AND pa.created_at < w.w_end
        UNION
        SELECT ea.user_id FROM public.exam_attempts ea
          JOIN target_students ts ON ts.id = ea.user_id
          WHERE ea.submitted_at >= w.w_start AND ea.submitted_at < w.w_end
      ) act
    ),
    'lessons_completed', (
      SELECT count(*)
      FROM public.lesson_progress lp
      JOIN target_students ts ON ts.id = lp.user_id
      WHERE lp.status = 'completed' AND lp.completed_at >= w.w_start AND lp.completed_at < w.w_end
    ),
    'practice_attempts', (
      SELECT count(*)
      FROM public.practice_attempts pa
      JOIN target_students ts ON ts.id = pa.user_id
      WHERE pa.created_at >= w.w_start AND pa.created_at < w.w_end
    ),
    'practice_accuracy', (
      SELECT round(AVG(pa.score_ratio) * 100, 1)
      FROM public.practice_attempts pa
      JOIN target_students ts ON ts.id = pa.user_id
      WHERE pa.created_at >= w.w_start AND pa.created_at < w.w_end
    ),
    'exams_submitted', (
      SELECT count(*)
      FROM public.exam_attempts ea
      JOIN target_students ts ON ts.id = ea.user_id
      WHERE ea.status IN ('submitted', 'expired') AND ea.submitted_at >= w.w_start AND ea.submitted_at < w.w_end
    ),
    'avg_exam_score', (
      SELECT round(AVG(private.attempt_score10(ea.id)), 2)
      FROM public.exam_attempts ea
      JOIN target_students ts ON ts.id = ea.user_id
      WHERE ea.attempt_number = 1 AND ea.status IN ('submitted', 'expired')
        AND ea.submitted_at >= w.w_start AND ea.submitted_at < w.w_end
    ),
    'total_xp', COALESCE((
      SELECT SUM(xl.amount)
      FROM public.xp_logs xl
      JOIN target_students ts ON ts.id = xl.user_id
      WHERE xl.created_at >= w.w_start AND xl.created_at < w.w_end
    ), 0)
  ) ORDER BY w.w_start ASC), '[]'::jsonb)
  INTO v_weekly_trend
  FROM weeks w;

  -- C) So sánh kết quả các lần thi / đề thi (quy về thang 10, lượt đầu)
  WITH target_students AS (
    SELECT p.id
    FROM public.profiles p
    WHERE p.role = 'student'
      AND (
        v_filter IS NULL
        OR (v_filter = '__UNSET__' AND NULLIF(trim(COALESCE(p.class_name, '')), '') IS NULL)
        OR (v_filter <> '__UNSET__' AND p.class_name IS NOT NULL AND lower(trim(p.class_name)) = lower(v_filter))
      )
  ),
  scored_exams AS (
    SELECT
      e.id AS exam_id,
      e.title,
      e.exam_type,
      private.attempt_score10(ea.id) AS score10,
      ea.submitted_at
    FROM public.exam_attempts ea
    JOIN target_students ts ON ts.id = ea.user_id
    JOIN public.exams e ON e.id = ea.exam_id
    WHERE ea.attempt_number = 1
      AND ea.status IN ('submitted', 'expired')
  )
  SELECT COALESCE(jsonb_agg(row_data ORDER BY first_submitted ASC), '[]'::jsonb)
  INTO v_exam_comparison
  FROM (
    SELECT
      MIN(se.submitted_at) AS first_submitted,
      jsonb_build_object(
        'exam_id', se.exam_id,
        'title', se.title,
        'exam_type', se.exam_type,
        'submitted_count', count(*),
        'avg_score', round(AVG(se.score10), 2),
        'max_score', MAX(se.score10),
        'min_score', MIN(se.score10),
        'pass_rate', round((count(*) FILTER (WHERE se.score10 >= 5.0)::numeric / GREATEST(1, count(*))::numeric) * 100, 1),
        'good_rate', round((count(*) FILTER (WHERE se.score10 >= 8.0)::numeric / GREATEST(1, count(*))::numeric) * 100, 1)
      ) AS row_data
    FROM scored_exams se
    WHERE se.score10 IS NOT NULL
    GROUP BY se.exam_id, se.title, se.exam_type
  ) sub;

  -- D) 4 nhóm gợi ý hỗ trợ từ dữ liệu thật
  -- D1. Học sinh chưa học
  WITH target_students AS (
    SELECT p.id, p.full_name, p.username, p.class_name, p.must_change_password, p.created_at
    FROM public.profiles p
    WHERE p.role = 'student' AND p.is_active = true
      AND (
        v_filter IS NULL
        OR (v_filter = '__UNSET__' AND NULLIF(trim(COALESCE(p.class_name, '')), '') IS NULL)
        OR (v_filter <> '__UNSET__' AND p.class_name IS NOT NULL AND lower(trim(p.class_name)) = lower(v_filter))
      )
      AND p.last_active_date IS NULL
      AND NOT EXISTS (SELECT 1 FROM public.lesson_progress lp WHERE lp.user_id = p.id)
      AND NOT EXISTS (SELECT 1 FROM public.practice_attempts pa WHERE pa.user_id = p.id)
      AND NOT EXISTS (SELECT 1 FROM public.exam_attempts ea WHERE ea.user_id = p.id)
  )
  SELECT COALESCE(jsonb_agg(jsonb_build_object(
    'student_id', ts.id,
    'full_name', ts.full_name,
    'username', ts.username,
    'class_name', ts.class_name,
    'must_change_password', ts.must_change_password,
    'days_since_created', GREATEST(0, (v_today - (ts.created_at AT TIME ZONE 'Asia/Ho_Chi_Minh')::date))
  ) ORDER BY COALESCE(ts.class_name, 'ZZZ'), ts.full_name), '[]'::jsonb)
  INTO v_not_started
  FROM target_students ts;

  -- D2. Học sinh chậm tiến độ (đã học nhưng ngừng >= 7 ngày, hoặc trễ nhiệm vụ, hoặc điểm TB < 5, hoặc học < 2 bài khi đã hoạt động)
  WITH base AS (
    SELECT
      g.student_id, g.full_name, g.username, g.class_name,
      g.lessons_completed, g.practice_answered, g.avg_exam_score,
      g.assignments_overdue, g.last_active_date, g.xp
    FROM public.get_students_progress(p_class_name, false) g
    WHERE g.is_active = true
      AND (g.last_active_date IS NOT NULL OR g.lessons_completed > 0 OR g.practice_answered > 0 OR g.exams_submitted > 0)
  ),
  flagged AS (
    SELECT
      b.*,
      ARRAY_REMOVE(ARRAY[
        CASE WHEN b.last_active_date IS NOT NULL AND (v_today - b.last_active_date) >= 7 THEN 'Ngừng học ≥ 7 ngày' ELSE NULL END,
        CASE WHEN b.assignments_overdue > 0 THEN 'Có nhiệm vụ quá hạn (' || b.assignments_overdue || ')' ELSE NULL END,
        CASE WHEN b.avg_exam_score IS NOT NULL AND b.avg_exam_score < 5.0 THEN 'Điểm thi TB dưới 5,0' ELSE NULL END,
        CASE WHEN v_total_published_lessons >= 4 AND b.lessons_completed < 2 AND b.practice_answered < 10 THEN 'Mới học rất ít nội dung' ELSE NULL END
      ], NULL) AS reasons
    FROM base b
  )
  SELECT COALESCE(jsonb_agg(jsonb_build_object(
    'student_id', f.student_id,
    'full_name', f.full_name,
    'username', f.username,
    'class_name', f.class_name,
    'lessons_completed', f.lessons_completed,
    'practice_answered', f.practice_answered,
    'avg_exam_score', f.avg_exam_score,
    'last_active_date', f.last_active_date,
    'reasons', f.reasons
  ) ORDER BY cardinality(f.reasons) DESC, f.lessons_completed ASC, f.full_name ASC), '[]'::jsonb)
  INTO v_slow_progress
  FROM flagged f
  WHERE cardinality(f.reasons) > 0;

  -- D3. Học sinh yếu ở một số chủ đề (làm >= 3 câu trong chủ đề, tỷ lệ đúng < 60%)
  WITH target_students AS (
    SELECT p.id, p.full_name, p.username, p.class_name
    FROM public.profiles p
    WHERE p.role = 'student' AND p.is_active = true
      AND (
        v_filter IS NULL
        OR (v_filter = '__UNSET__' AND NULLIF(trim(COALESCE(p.class_name, '')), '') IS NULL)
        OR (v_filter <> '__UNSET__' AND p.class_name IS NOT NULL AND lower(trim(p.class_name)) = lower(v_filter))
      )
  ),
  weak AS (
    SELECT
      ts.id AS student_id,
      ts.full_name,
      ts.username,
      ts.class_name,
      t.id AS topic_id,
      t.code AS topic_code,
      t.title AS topic_title,
      count(*) AS attempts,
      round(AVG(pa.score_ratio) * 100, 1) AS accuracy
    FROM public.practice_attempts pa
    JOIN target_students ts ON ts.id = pa.user_id
    JOIN public.topics t ON t.id = pa.topic_id AND t.is_published = true
    GROUP BY ts.id, ts.full_name, ts.username, ts.class_name, t.id, t.code, t.title
    HAVING count(*) >= 3 AND AVG(pa.score_ratio) * 100 < 60.0
  )
  SELECT COALESCE(jsonb_agg(jsonb_build_object(
    'student_id', w.student_id,
    'full_name', w.full_name,
    'username', w.username,
    'class_name', w.class_name,
    'topic_id', w.topic_id,
    'topic_code', w.topic_code,
    'topic_title', w.topic_title,
    'attempts', w.attempts,
    'accuracy', w.accuracy
  ) ORDER BY w.accuracy ASC, w.attempts DESC, w.full_name ASC), '[]'::jsonb)
  INTO v_weak_topics
  FROM (SELECT * FROM weak ORDER BY accuracy ASC, attempts DESC LIMIT 20) w;

  -- D4. Học sinh có kết quả tiến bộ (XP tuần này tăng so với tuần trước >= 30 XP hoặc điểm thi đề sau tăng >= 0.5đ)
  WITH target_students AS (
    SELECT p.id, p.full_name, p.username, p.class_name, p.xp, p.level
    FROM public.profiles p
    WHERE p.role = 'student' AND p.is_active = true
      AND (
        v_filter IS NULL
        OR (v_filter = '__UNSET__' AND NULLIF(trim(COALESCE(p.class_name, '')), '') IS NULL)
        OR (v_filter <> '__UNSET__' AND p.class_name IS NOT NULL AND lower(trim(p.class_name)) = lower(v_filter))
      )
  ),
  prog AS (
    SELECT
      ts.id AS student_id,
      ts.full_name,
      ts.username,
      ts.class_name,
      ts.xp,
      ts.level,
      COALESCE((SELECT SUM(xl.amount) FROM public.xp_logs xl WHERE xl.user_id = ts.id AND xl.created_at >= v_week_start), 0)::integer AS week_xp,
      COALESCE((SELECT SUM(xl.amount) FROM public.xp_logs xl WHERE xl.user_id = ts.id AND xl.created_at >= v_prev_week_start AND xl.created_at < v_week_start), 0)::integer AS prev_week_xp,
      (
        SELECT round(
          (SELECT private.attempt_score10(ea2.id) FROM public.exam_attempts ea2
            WHERE ea2.user_id = ts.id AND ea2.attempt_number = 1 AND ea2.status IN ('submitted', 'expired')
            ORDER BY ea2.submitted_at DESC LIMIT 1)
          -
          (SELECT private.attempt_score10(ea1.id) FROM public.exam_attempts ea1
            WHERE ea1.user_id = ts.id AND ea1.attempt_number = 1 AND ea1.status IN ('submitted', 'expired')
            ORDER BY ea1.submitted_at ASC LIMIT 1),
          2
        )
        WHERE (
          SELECT count(*) FROM public.exam_attempts ea0
          WHERE ea0.user_id = ts.id AND ea0.attempt_number = 1 AND ea0.status IN ('submitted', 'expired')
        ) >= 2
      ) AS score_delta
    FROM target_students ts
  )
  SELECT COALESCE(jsonb_agg(jsonb_build_object(
    'student_id', p.student_id,
    'full_name', p.full_name,
    'username', p.username,
    'class_name', p.class_name,
    'xp', p.xp,
    'level', p.level,
    'week_xp', p.week_xp,
    'xp_delta', GREATEST(0, p.week_xp - p.prev_week_xp),
    'score_delta', p.score_delta
  ) ORDER BY COALESCE(p.score_delta, 0) DESC, (p.week_xp - p.prev_week_xp) DESC, p.full_name ASC), '[]'::jsonb)
  INTO v_improving
  FROM (
    SELECT * FROM prog
    WHERE (week_xp - prev_week_xp) >= 30 OR COALESCE(score_delta, 0) >= 0.5
    ORDER BY COALESCE(score_delta, 0) DESC, (week_xp - prev_week_xp) DESC
    LIMIT 15
  ) p;

  RETURN jsonb_build_object(
    'summary', v_summary,
    'weekly_trend', v_weekly_trend,
    'exam_comparison', v_exam_comparison,
    'support_groups', jsonb_build_object(
      'not_started', v_not_started,
      'slow_progress', v_slow_progress,
      'weak_topics', v_weak_topics,
      'improving', v_improving
    )
  );
END;
$$;

REVOKE EXECUTE ON FUNCTION public.get_teacher_analytics(text) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.get_teacher_analytics(text) TO authenticated;

-- ---------------------------------------------------------------------------
-- 2. Hồ sơ chi tiết 1 học sinh cho giáo viên (KHÔNG đọc lesson_notes / email)
-- ---------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.get_student_detail_report(p_student_id uuid)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_p record;
  v_today date := private.today_vn();
  v_week_start timestamptz := private.week_start_vn();
  v_total_published_lessons integer := 0;
  v_lessons_done integer := 0;
  v_practice_total integer := 0;
  v_practice_correct integer := 0;
  v_exams_done integer := 0;
  v_avg_score10 numeric := NULL;
  v_topics_completed jsonb;
  v_topics_incomplete jsonb;
  v_wrong_questions jsonb;
  v_exam_history jsonb;
  v_weekly_progress jsonb;
  v_recent_activity jsonb;
BEGIN
  PERFORM private.assert_can_use();

  IF NOT public.is_teacher_or_admin() THEN
    RAISE EXCEPTION 'Chỉ giáo viên hoặc quản trị viên mới có quyền xem báo cáo chi tiết học sinh.' USING ERRCODE = '42501';
  END IF;

  SELECT
    p.id, p.username, p.full_name, p.display_name, p.class_name, p.track,
    p.companion, p.xp, p.level, p.streak_days, p.longest_streak,
    p.last_active_date, p.is_active, p.must_change_password,
    l.title AS level_title
  INTO v_p
  FROM public.profiles p
  LEFT JOIN public.levels l ON l.level = p.level
  WHERE p.id = p_student_id AND p.role = 'student';

  IF NOT FOUND THEN
    RAISE EXCEPTION 'Không tìm thấy học sinh.' USING ERRCODE = 'P0002';
  END IF;

  SELECT count(*)::integer INTO v_total_published_lessons
  FROM public.lessons l
  JOIN public.topics t ON t.id = l.topic_id
  WHERE l.is_published = true AND t.is_published = true;

  SELECT count(*)::integer INTO v_lessons_done
  FROM public.lesson_progress lp
  WHERE lp.user_id = p_student_id AND lp.status = 'completed';

  SELECT count(*)::integer, count(*) FILTER (WHERE pa.is_correct = true)::integer
  INTO v_practice_total, v_practice_correct
  FROM public.practice_attempts pa
  WHERE pa.user_id = p_student_id;

  SELECT count(*)::integer, round(AVG(private.attempt_score10(ea.id)), 2)
  INTO v_exams_done, v_avg_score10
  FROM public.exam_attempts ea
  WHERE ea.user_id = p_student_id AND ea.attempt_number = 1 AND ea.status IN ('submitted', 'expired');

  -- Chủ đề đã hoàn thành / chưa hoàn thành
  WITH topic_rows AS (
    SELECT
      t.id AS topic_id,
      t.code,
      t.title,
      t.track,
      t.grade_level,
      t.order_index,
      (SELECT count(*)::integer FROM public.lessons l WHERE l.topic_id = t.id AND l.is_published = true) AS lessons_total,
      (
        SELECT count(*)::integer
        FROM public.lesson_progress lp
        JOIN public.lessons l ON l.id = lp.lesson_id
        WHERE lp.user_id = p_student_id AND l.topic_id = t.id AND l.is_published = true AND lp.status = 'completed'
      ) AS lessons_completed,
      (SELECT count(*)::integer FROM public.practice_attempts pa WHERE pa.user_id = p_student_id AND pa.topic_id = t.id) AS practice_answered,
      (SELECT round(AVG(pa.score_ratio) * 100, 1) FROM public.practice_attempts pa WHERE pa.user_id = p_student_id AND pa.topic_id = t.id) AS practice_accuracy,
      (
        SELECT jsonb_build_object('id', l.id, 'title', l.title)
        FROM public.lessons l
        WHERE l.topic_id = t.id AND l.is_published = true
          AND NOT EXISTS (
            SELECT 1 FROM public.lesson_progress lp
            WHERE lp.user_id = p_student_id AND lp.lesson_id = l.id AND lp.status = 'completed'
          )
        ORDER BY l.order_index ASC
        LIMIT 1
      ) AS next_lesson
    FROM public.topics t
    WHERE t.is_published = true
  )
  SELECT
    COALESCE(jsonb_agg(jsonb_build_object(
      'topic_id', tr.topic_id, 'code', tr.code, 'title', tr.title, 'track', tr.track, 'grade_level', tr.grade_level,
      'lessons_completed', tr.lessons_completed, 'lessons_total', tr.lessons_total,
      'practice_answered', tr.practice_answered, 'practice_accuracy', tr.practice_accuracy
    ) ORDER BY tr.order_index) FILTER (WHERE tr.lessons_total > 0 AND tr.lessons_completed >= tr.lessons_total), '[]'::jsonb),
    COALESCE(jsonb_agg(jsonb_build_object(
      'topic_id', tr.topic_id, 'code', tr.code, 'title', tr.title, 'track', tr.track, 'grade_level', tr.grade_level,
      'lessons_completed', tr.lessons_completed, 'lessons_total', tr.lessons_total,
      'practice_answered', tr.practice_answered, 'practice_accuracy', tr.practice_accuracy,
      'next_lesson', tr.next_lesson
    ) ORDER BY tr.order_index) FILTER (WHERE tr.lessons_total = 0 OR tr.lessons_completed < tr.lessons_total), '[]'::jsonb)
  INTO v_topics_completed, v_topics_incomplete
  FROM topic_rows tr;

  -- Các câu hỏi thường sai (top 10)
  SELECT COALESCE(jsonb_agg(jsonb_build_object(
    'question_id', w.question_id,
    'topic_id', w.topic_id,
    'topic_code', w.topic_code,
    'topic_title', w.topic_title,
    'question_type', w.question_type,
    'cognitive_level', w.cognitive_level,
    'content_md', w.content_md,
    'wrong_count', w.wrong_count,
    'total_attempts', w.total_attempts,
    'last_wrong_at', w.last_wrong_at
  ) ORDER BY w.wrong_count DESC, w.last_wrong_at DESC), '[]'::jsonb)
  INTO v_wrong_questions
  FROM (
    SELECT
      q.id AS question_id,
      t.id AS topic_id,
      t.code AS topic_code,
      t.title AS topic_title,
      q.question_type,
      q.cognitive_level,
      q.content_md,
      count(*) FILTER (WHERE pa.is_correct = false)::integer AS wrong_count,
      count(*)::integer AS total_attempts,
      MAX(pa.created_at) FILTER (WHERE pa.is_correct = false) AS last_wrong_at
    FROM public.practice_attempts pa
    JOIN public.questions q ON q.id = pa.question_id
    JOIN public.topics t ON t.id = q.topic_id
    WHERE pa.user_id = p_student_id
    GROUP BY q.id, t.id, t.code, t.title, q.question_type, q.cognitive_level, q.content_md
    HAVING count(*) FILTER (WHERE pa.is_correct = false) > 0
    ORDER BY count(*) FILTER (WHERE pa.is_correct = false) DESC, MAX(pa.created_at) DESC
    LIMIT 10
  ) w;

  -- Kết quả các lần thi
  SELECT COALESCE(jsonb_agg(jsonb_build_object(
    'attempt_id', ea.id,
    'exam_id', e.id,
    'exam_title', e.title,
    'exam_type', e.exam_type,
    'attempt_number', ea.attempt_number,
    'chosen_track', ea.chosen_track,
    'score', ea.score,
    'score10', private.attempt_score10(ea.id),
    'total_score', e.total_score,
    'correct_count', ea.correct_count,
    'time_spent_sec', ea.time_spent_sec,
    'status', ea.status,
    'submitted_at', ea.submitted_at
  ) ORDER BY ea.submitted_at DESC NULLS LAST, ea.started_at DESC), '[]'::jsonb)
  INTO v_exam_history
  FROM public.exam_attempts ea
  JOIN public.exams e ON e.id = ea.exam_id
  WHERE ea.user_id = p_student_id AND ea.status IN ('submitted', 'expired');

  -- Sự tiến bộ theo tuần (8 tuần gần nhất)
  WITH weeks AS (
    SELECT
      v_week_start - make_interval(weeks => gs) AS w_start,
      v_week_start - make_interval(weeks => gs - 1) AS w_end
    FROM generate_series(7, 0, -1) AS gs
  )
  SELECT COALESCE(jsonb_agg(jsonb_build_object(
    'week_label', to_char(w.w_start AT TIME ZONE 'Asia/Ho_Chi_Minh', 'DD/MM'),
    'week_start', (w.w_start AT TIME ZONE 'Asia/Ho_Chi_Minh')::date,
    'lessons_completed', (
      SELECT count(*) FROM public.lesson_progress lp
      WHERE lp.user_id = p_student_id AND lp.status = 'completed'
        AND lp.completed_at >= w.w_start AND lp.completed_at < w.w_end
    ),
    'practice_attempts', (
      SELECT count(*) FROM public.practice_attempts pa
      WHERE pa.user_id = p_student_id AND pa.created_at >= w.w_start AND pa.created_at < w.w_end
    ),
    'practice_accuracy', (
      SELECT round(AVG(pa.score_ratio) * 100, 1) FROM public.practice_attempts pa
      WHERE pa.user_id = p_student_id AND pa.created_at >= w.w_start AND pa.created_at < w.w_end
    ),
    'exams_submitted', (
      SELECT count(*) FROM public.exam_attempts ea
      WHERE ea.user_id = p_student_id AND ea.status IN ('submitted', 'expired')
        AND ea.submitted_at >= w.w_start AND ea.submitted_at < w.w_end
    ),
    'avg_exam_score', (
      SELECT round(AVG(private.attempt_score10(ea.id)), 2) FROM public.exam_attempts ea
      WHERE ea.user_id = p_student_id AND ea.status IN ('submitted', 'expired')
        AND ea.submitted_at >= w.w_start AND ea.submitted_at < w.w_end
    ),
    'xp_earned', COALESCE((
      SELECT SUM(xl.amount) FROM public.xp_logs xl
      WHERE xl.user_id = p_student_id AND xl.created_at >= w.w_start AND xl.created_at < w.w_end
    ), 0)
  ) ORDER BY w.w_start ASC), '[]'::jsonb)
  INTO v_weekly_progress
  FROM weeks w;

  -- Lịch sử học tập gần đây (gộp bài học, luyện tập theo phiên ngày, nộp đề)
  SELECT COALESCE(jsonb_agg(jsonb_build_object(
    'kind', act.kind,
    'title', act.title,
    'detail', act.detail,
    'at', act.at
  ) ORDER BY act.at DESC), '[]'::jsonb)
  INTO v_recent_activity
  FROM (
    (
      SELECT
        'lesson'::text AS kind,
        l.title AS title,
        CASE WHEN lp.status = 'completed'
          THEN 'Hoàn thành bài lý thuyết (' || t.code || ')'
          ELSE 'Đang học bài lý thuyết (' || t.code || ')'
        END AS detail,
        COALESCE(lp.completed_at, lp.last_viewed_at) AS at
      FROM public.lesson_progress lp
      JOIN public.lessons l ON l.id = lp.lesson_id
      JOIN public.topics t ON t.id = l.topic_id
      WHERE lp.user_id = p_student_id
      ORDER BY COALESCE(lp.completed_at, lp.last_viewed_at) DESC
      LIMIT 10
    )
    UNION ALL
    (
      SELECT
        'exam'::text AS kind,
        e.title AS title,
        'Nộp bài thi lượt ' || ea.attempt_number || ' — ' || COALESCE(round(ea.score, 2)::text, '0') || 'đ' AS detail,
        COALESCE(ea.submitted_at, ea.started_at) AS at
      FROM public.exam_attempts ea
      JOIN public.exams e ON e.id = ea.exam_id
      WHERE ea.user_id = p_student_id AND ea.status IN ('submitted', 'expired')
      ORDER BY COALESCE(ea.submitted_at, ea.started_at) DESC
      LIMIT 10
    )
    UNION ALL
    (
      SELECT
        'xp'::text AS kind,
        '+' || xl.amount || ' XP' AS title,
        CASE xl.source_type
          WHEN 'lesson' THEN 'Hoàn thành bài lý thuyết'
          WHEN 'practice' THEN 'Luyện tập câu hỏi / chủ đề'
          WHEN 'exam' THEN 'Hoàn thành đề thi thử'
          WHEN 'mission' THEN 'Hoàn thành nhiệm vụ hằng ngày'
          WHEN 'badge' THEN 'Mở khóa huy hiệu mới'
          WHEN 'progress' THEN 'Tiến bộ điểm đề thi'
          WHEN 'assignment' THEN 'Hoàn thành nhiệm vụ giáo viên giao'
          ELSE 'Hoạt động học tập'
        END AS detail,
        xl.created_at AS at
      FROM public.xp_logs xl
      WHERE xl.user_id = p_student_id
      ORDER BY xl.created_at DESC
      LIMIT 10
    )
    ORDER BY at DESC NULLS LAST
    LIMIT 20
  ) act;

  RETURN jsonb_build_object(
    'student', jsonb_build_object(
      'id', v_p.id,
      'username', v_p.username,
      'full_name', v_p.full_name,
      'display_name', v_p.display_name,
      'class_name', v_p.class_name,
      'track', v_p.track,
      'companion', v_p.companion,
      'xp', v_p.xp,
      'level', v_p.level,
      'level_title', v_p.level_title,
      'streak_days', CASE WHEN v_p.last_active_date >= v_today - 1 THEN v_p.streak_days ELSE 0 END,
      'longest_streak', v_p.longest_streak,
      'last_active_date', v_p.last_active_date,
      'is_active', v_p.is_active,
      'must_change_password', v_p.must_change_password,
      'lessons_completed', v_lessons_done,
      'total_published_lessons', v_total_published_lessons,
      'progress_pct', CASE WHEN v_total_published_lessons > 0 THEN round((v_lessons_done::numeric / v_total_published_lessons::numeric) * 100, 1) ELSE 0 END,
      'practice_answered', v_practice_total,
      'practice_correct', v_practice_correct,
      'practice_accuracy', CASE WHEN v_practice_total > 0 THEN round((v_practice_correct::numeric / v_practice_total::numeric) * 100, 1) ELSE NULL END,
      'exams_submitted', v_exams_done,
      'avg_exam_score', v_avg_score10
    ),
    'topics_completed', v_topics_completed,
    'topics_incomplete', v_topics_incomplete,
    'frequent_wrong_questions', v_wrong_questions,
    'exam_history', v_exam_history,
    'weekly_progress', v_weekly_progress,
    'recent_activity', v_recent_activity
  );
END;
$$;

REVOKE EXECUTE ON FUNCTION public.get_student_detail_report(uuid) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.get_student_detail_report(uuid) TO authenticated;

-- ---------------------------------------------------------------------------
-- 3. Giao nhiệm vụ tổng hợp (Bài lý thuyết / Luyện tập / Đề thi)
--    cho toàn trường, cả lớp, nhóm học sinh hoặc từng học sinh
-- ---------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.teacher_create_assignment(
  p_assignment_type public.assignment_type,
  p_target_id uuid,
  p_title text,
  p_description text DEFAULT '',
  p_target_count integer DEFAULT 1,
  p_due_at timestamptz DEFAULT NULL,
  p_class_name text DEFAULT NULL,
  p_student_ids uuid[] DEFAULT NULL
)
RETURNS uuid
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_uid uuid := auth.uid();
  v_assignment_id uuid;
  v_class text := NULLIF(upper(btrim(COALESCE(p_class_name, ''))), '');
  v_individual boolean := p_student_ids IS NOT NULL AND cardinality(p_student_ids) > 0;
  v_count integer := GREATEST(1, COALESCE(p_target_count, 1));
  v_assigned_students integer := 0;
BEGIN
  PERFORM private.assert_can_use();

  IF NOT public.is_teacher_or_admin() THEN
    RAISE EXCEPTION 'Chỉ giáo viên hoặc quản trị viên mới được giao nhiệm vụ.' USING ERRCODE = '42501';
  END IF;

  IF COALESCE(btrim(p_title), '') = '' THEN
    RAISE EXCEPTION 'Hãy nhập tên nhiệm vụ.' USING ERRCODE = '22023';
  END IF;

  IF p_due_at IS NOT NULL AND p_due_at < now() THEN
    RAISE EXCEPTION 'Hạn nộp phải sau thời điểm hiện tại.' USING ERRCODE = '22023';
  END IF;

  IF p_assignment_type = 'lesson' THEN
    IF NOT EXISTS (
      SELECT 1 FROM public.lessons l
      JOIN public.topics t ON t.id = l.topic_id
      WHERE l.id = p_target_id AND l.is_published = true AND t.is_published = true
    ) THEN
      RAISE EXCEPTION 'Chỉ giao được bài lý thuyết đã xuất bản.' USING ERRCODE = '22023';
    END IF;
    v_count := 1;
  ELSIF p_assignment_type = 'practice_topic' THEN
    IF NOT EXISTS (
      SELECT 1 FROM public.topics t WHERE t.id = p_target_id AND t.is_published = true
    ) THEN
      RAISE EXCEPTION 'Chỉ giao được chủ đề luyện tập đã xuất bản.' USING ERRCODE = '22023';
    END IF;
    v_count := LEAST(100, GREATEST(1, COALESCE(p_target_count, 10)));
  ELSIF p_assignment_type = 'exam' THEN
    IF NOT EXISTS (
      SELECT 1 FROM public.exams e WHERE e.id = p_target_id AND e.is_published = true AND e.is_archived = false
    ) THEN
      RAISE EXCEPTION 'Chỉ giao được đề thi đã xuất bản.' USING ERRCODE = '22023';
    END IF;
    v_count := 1;
  END IF;

  INSERT INTO public.assignments (
    target_class_name, teacher_id, title, description,
    assignment_type, target_id, target_count, due_at, is_published
  )
  VALUES (
    CASE WHEN v_individual THEN '__CA_NHAN__' ELSE v_class END,
    v_uid, btrim(p_title), COALESCE(btrim(p_description), ''),
    p_assignment_type, p_target_id, v_count, p_due_at, true
  )
  RETURNING id INTO v_assignment_id;

  INSERT INTO public.assignment_submissions (assignment_id, student_id, status)
  SELECT v_assignment_id, p.id, 'pending'
  FROM public.profiles p
  WHERE p.role = 'student'
    AND p.is_active = true
    AND (
      (v_individual AND p.id = ANY (p_student_ids))
      OR (NOT v_individual AND (v_class IS NULL OR upper(btrim(COALESCE(p.class_name, ''))) = v_class))
    )
  ON CONFLICT (assignment_id, student_id) DO NOTHING;

  GET DIAGNOSTICS v_assigned_students = ROW_COUNT;

  IF v_individual AND v_assigned_students = 0 THEN
    RAISE EXCEPTION 'Không tìm thấy học sinh hợp lệ để giao nhiệm vụ.' USING ERRCODE = '22023';
  END IF;

  INSERT INTO public.audit_logs (actor_id, action, entity_type, entity_id, metadata)
  VALUES (
    v_uid,
    'assignment_created',
    'assignments',
    v_assignment_id,
    jsonb_build_object(
      'assignment_type', p_assignment_type,
      'target_id', p_target_id,
      'scope', CASE WHEN v_individual THEN 'students' WHEN v_class IS NOT NULL THEN 'class' ELSE 'all' END,
      'class_name', v_class,
      'student_count', v_assigned_students
    )
  );

  RETURN v_assignment_id;
END;
$$;

REVOKE EXECUTE ON FUNCTION public.teacher_create_assignment(public.assignment_type, uuid, text, text, integer, timestamptz, text, uuid[]) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.teacher_create_assignment(public.assignment_type, uuid, text, text, integer, timestamptz, text, uuid[]) TO authenticated;

-- ---------------------------------------------------------------------------
-- 4. Danh sách nhiệm vụ giáo viên đã giao + thống kê tiến độ nộp
-- ---------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.get_teacher_assignments(p_class_name text DEFAULT NULL)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_filter text := NULLIF(trim(COALESCE(p_class_name, '')), '');
  v_result jsonb;
BEGIN
  PERFORM private.assert_can_use();

  IF NOT public.is_teacher_or_admin() THEN
    RAISE EXCEPTION 'Chỉ giáo viên hoặc quản trị viên mới có quyền xem danh sách nhiệm vụ.' USING ERRCODE = '42501';
  END IF;

  SELECT COALESCE(jsonb_agg(row_data ORDER BY created_at DESC), '[]'::jsonb)
  INTO v_result
  FROM (
    SELECT
      a.created_at,
      jsonb_build_object(
        'id', a.id,
        'title', a.title,
        'description', a.description,
        'assignment_type', a.assignment_type,
        'target_id', a.target_id,
        'target_title', CASE a.assignment_type
          WHEN 'lesson' THEN (SELECT l.title FROM public.lessons l WHERE l.id = a.target_id)
          WHEN 'practice_topic' THEN (SELECT t.code || ' — ' || t.title FROM public.topics t WHERE t.id = a.target_id)
          WHEN 'exam' THEN (SELECT e.title FROM public.exams e WHERE e.id = a.target_id)
        END,
        'target_count', a.target_count,
        'target_class_name', a.target_class_name,
        'due_at', a.due_at,
        'is_published', a.is_published,
        'created_at', a.created_at,
        'assigned_count', (SELECT count(*) FROM public.assignment_submissions s WHERE s.assignment_id = a.id),
        'completed_count', (SELECT count(*) FROM public.assignment_submissions s WHERE s.assignment_id = a.id AND s.status = 'completed'),
        'late_count', (SELECT count(*) FROM public.assignment_submissions s WHERE s.assignment_id = a.id AND s.status = 'late'),
        'in_progress_count', (SELECT count(*) FROM public.assignment_submissions s WHERE s.assignment_id = a.id AND s.status = 'in_progress'),
        'pending_count', (SELECT count(*) FROM public.assignment_submissions s WHERE s.assignment_id = a.id AND s.status = 'pending')
      ) AS row_data
    FROM public.assignments a
    WHERE v_filter IS NULL
       OR (v_filter = '__CA_NHAN__' AND a.target_class_name = '__CA_NHAN__')
       OR (v_filter = '__ALL__' AND a.target_class_name IS NULL)
       OR (a.target_class_name IS NOT NULL AND lower(trim(a.target_class_name)) = lower(v_filter))
  ) sub;

  RETURN v_result;
END;
$$;

REVOKE EXECUTE ON FUNCTION public.get_teacher_assignments(text) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.get_teacher_assignments(text) TO authenticated;

-- ---------------------------------------------------------------------------
-- 5. Chi tiết tiến độ từng học sinh trong 1 nhiệm vụ
-- ---------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.teacher_get_assignment_detail(p_assignment_id uuid)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_a record;
  v_subs jsonb;
BEGIN
  PERFORM private.assert_can_use();

  IF NOT public.is_teacher_or_admin() THEN
    RAISE EXCEPTION 'Chỉ giáo viên hoặc quản trị viên mới có quyền xem tiến độ nhiệm vụ.' USING ERRCODE = '42501';
  END IF;

  SELECT * INTO v_a FROM public.assignments WHERE id = p_assignment_id;
  IF NOT FOUND THEN
    RAISE EXCEPTION 'Không tìm thấy nhiệm vụ.' USING ERRCODE = 'P0002';
  END IF;

  SELECT COALESCE(jsonb_agg(jsonb_build_object(
    'student_id', p.id,
    'full_name', p.full_name,
    'username', p.username,
    'class_name', p.class_name,
    'status', s.status,
    'score', s.score,
    'completed_at', s.completed_at
  ) ORDER BY
    CASE s.status WHEN 'completed' THEN 1 WHEN 'late' THEN 2 WHEN 'in_progress' THEN 3 ELSE 4 END,
    COALESCE(p.class_name, 'ZZZ'), p.full_name
  ), '[]'::jsonb)
  INTO v_subs
  FROM public.assignment_submissions s
  JOIN public.profiles p ON p.id = s.student_id
  WHERE s.assignment_id = p_assignment_id;

  RETURN jsonb_build_object(
    'id', v_a.id,
    'title', v_a.title,
    'description', v_a.description,
    'assignment_type', v_a.assignment_type,
    'target_id', v_a.target_id,
    'target_count', v_a.target_count,
    'target_class_name', v_a.target_class_name,
    'due_at', v_a.due_at,
    'is_published', v_a.is_published,
    'submissions', v_subs
  );
END;
$$;

REVOKE EXECUTE ON FUNCTION public.teacher_get_assignment_detail(uuid) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.teacher_get_assignment_detail(uuid) TO authenticated;
