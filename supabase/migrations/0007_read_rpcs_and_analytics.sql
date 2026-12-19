-- ============================================================================
-- 0007_read_rpcs_and_analytics.sql
-- RPC đọc dữ liệu, xuất bản đề thi, tìm kiếm quản trị & thống kê từng học sinh
-- ============================================================================

-- 1. Ghi nhận đã mở bài học (không cộng XP)
CREATE OR REPLACE FUNCTION public.mark_lesson_viewed(p_lesson_id uuid)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_uid uuid := auth.uid();
BEGIN
  PERFORM private.assert_can_use();

  IF NOT EXISTS (
    SELECT 1
    FROM public.lessons l
    JOIN public.topics t ON t.id = l.topic_id
    WHERE l.id = p_lesson_id
      AND l.is_published = true
      AND t.is_published = true
  ) THEN
    RAISE EXCEPTION 'Bài học không tồn tại hoặc chưa xuất bản.' USING ERRCODE = 'P0002';
  END IF;

  INSERT INTO public.lesson_progress (user_id, lesson_id, status, last_viewed_at)
  VALUES (v_uid, p_lesson_id, 'in_progress', now())
  ON CONFLICT (user_id, lesson_id)
  DO UPDATE SET last_viewed_at = now();
END;
$$;

-- 2. Tải câu hỏi luyện tập (KHÔNG kèm đáp án, loại câu thuộc đề đang thi dở)
CREATE OR REPLACE FUNCTION public.get_practice_questions(
  p_topic_id uuid DEFAULT NULL,
  p_track public.topic_track DEFAULT NULL,
  p_cognitive_level public.cognitive_level DEFAULT NULL,
  p_question_type public.question_type DEFAULT NULL,
  p_mode text DEFAULT 'random',
  p_limit integer DEFAULT 10
)
RETURNS TABLE (
  id uuid,
  topic_id uuid,
  question_type public.question_type,
  cognitive_level public.cognitive_level,
  track public.topic_track,
  content_md text,
  options jsonb
)
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_uid uuid := auth.uid();
  v_limit integer := LEAST(50, GREATEST(1, COALESCE(p_limit, 10)));
BEGIN
  PERFORM private.assert_can_use();

  IF p_mode NOT IN ('random', 'unanswered', 'wrong_only') THEN
    RAISE EXCEPTION 'Chế độ luyện tập không hợp lệ.' USING ERRCODE = '22023';
  END IF;

  RETURN QUERY
  WITH eligible AS (
    SELECT q.id, q.topic_id, q.question_type, q.cognitive_level, q.track, q.content_md, q.options
    FROM public.questions q
    WHERE q.is_published = true
      AND q.is_archived = false
      AND (p_topic_id IS NULL OR q.topic_id = p_topic_id)
      AND (p_track IS NULL OR q.track = p_track)
      AND (p_cognitive_level IS NULL OR q.cognitive_level = p_cognitive_level)
      AND (p_question_type IS NULL OR q.question_type = p_question_type)
      AND NOT EXISTS (
        SELECT 1
        FROM public.exam_questions eq
        JOIN public.exam_attempts ea ON ea.exam_id = eq.exam_id
        WHERE eq.question_id = q.id
          AND ea.user_id = v_uid
          AND ea.status = 'in_progress'
      )
  )
  SELECT e.id, e.topic_id, e.question_type, e.cognitive_level, e.track, e.content_md, e.options
  FROM eligible e
  LEFT JOIN LATERAL (
    SELECT pa.is_correct
    FROM public.practice_attempts pa
    WHERE pa.user_id = v_uid AND pa.question_id = e.id
    ORDER BY pa.created_at DESC
    LIMIT 1
  ) latest ON true
  WHERE (
    p_mode = 'random'
    OR (p_mode = 'unanswered' AND latest.is_correct IS NULL)
    OR (p_mode = 'wrong_only' AND latest.is_correct = false)
  )
  ORDER BY random()
  LIMIT v_limit;
END;
$$;

-- 3. Tải đề thi & đáp án nháp cho lượt đang thi (KHÔNG trả đáp án đúng)
CREATE OR REPLACE FUNCTION public.get_exam_attempt_questions(p_attempt_id uuid)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_uid uuid := auth.uid();
  v_attempt record;
  v_allowed_section public.exam_section;
  v_questions jsonb;
BEGIN
  PERFORM private.assert_can_use();

  SELECT ea.*, e.title AS exam_title, e.duration_minutes
  INTO v_attempt
  FROM public.exam_attempts ea
  JOIN public.exams e ON e.id = ea.exam_id
  WHERE ea.id = p_attempt_id;

  IF NOT FOUND OR v_attempt.user_id <> v_uid THEN
    RAISE EXCEPTION 'Không tìm thấy lượt làm bài hợp lệ.' USING ERRCODE = '42501';
  END IF;

  IF v_attempt.status <> 'in_progress' THEN
    RAISE EXCEPTION 'Lượt thi đã kết thúc. Vui lòng xem lại bài thi.' USING ERRCODE = '22023';
  END IF;

  v_allowed_section := CASE v_attempt.chosen_track
    WHEN 'cs' THEN 'part2_cs'::public.exam_section
    ELSE 'part2_ict'::public.exam_section
  END;

  SELECT COALESCE(jsonb_agg(row_data ORDER BY section_order, order_index), '[]'::jsonb)
  INTO v_questions
  FROM (
    SELECT
      CASE eq.section
        WHEN 'part1_mcq' THEN 1
        WHEN 'part2_common' THEN 2
        ELSE 3
      END AS section_order,
      eq.order_index,
      jsonb_build_object(
        'question_id', q.id,
        'section', eq.section,
        'order_index', eq.order_index,
        'points', eq.points,
        'question_type', q.question_type,
        'content_md', q.content_md,
        'options', q.options,
        'selected_answer', eaa.selected_answer
      ) AS row_data
    FROM public.exam_questions eq
    JOIN public.questions q ON q.id = eq.question_id
    LEFT JOIN public.exam_attempt_answers eaa
      ON eaa.attempt_id = p_attempt_id AND eaa.question_id = eq.question_id
    WHERE eq.exam_id = v_attempt.exam_id
      AND eq.section IN ('part1_mcq', 'part2_common', v_allowed_section)
  ) sub;

  RETURN jsonb_build_object(
    'attempt', jsonb_build_object(
      'id', v_attempt.id,
      'exam_id', v_attempt.exam_id,
      'exam_title', v_attempt.exam_title,
      'chosen_track', v_attempt.chosen_track,
      'attempt_number', v_attempt.attempt_number,
      'started_at', v_attempt.started_at,
      'deadline_at', v_attempt.started_at + make_interval(mins => v_attempt.duration_minutes),
      'server_now', now()
    ),
    'questions', v_questions
  );
END;
$$;

-- 4. Xuất bản đề thi sau khi kiểm tra cấu trúc chuẩn Bộ GD&ĐT (mục 5.4)
CREATE OR REPLACE FUNCTION public.publish_exam(p_exam_id uuid)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_exam record;
  v_errors jsonb := '[]'::jsonb;
  v_row record;
  v_p1_count integer := 0;
  v_p2c_count integer := 0;
  v_p2cs_count integer := 0;
  v_p2ict_count integer := 0;
  v_p1_sum numeric(6,2) := 0;
  v_p2c_sum numeric(6,2) := 0;
  v_p2cs_sum numeric(6,2) := 0;
  v_p2ict_sum numeric(6,2) := 0;
  v_total_count integer := 0;
BEGIN
  PERFORM private.assert_can_use();

  IF NOT public.is_teacher_or_admin() THEN
    RAISE EXCEPTION 'Chỉ giáo viên hoặc quản trị viên mới có quyền xuất bản đề thi.' USING ERRCODE = '42501';
  END IF;

  SELECT * INTO v_exam FROM public.exams WHERE id = p_exam_id FOR UPDATE;
  IF NOT FOUND THEN
    RAISE EXCEPTION 'Không tìm thấy đề thi.' USING ERRCODE = 'P0002';
  END IF;

  IF v_exam.is_archived THEN
    v_errors := v_errors || jsonb_build_array(jsonb_build_object(
      'code', 'EXAM_ARCHIVED',
      'message', 'Đề thi đang ở trạng thái lưu trữ, không thể xuất bản.'
    ));
  END IF;

  FOR v_row IN
    SELECT
      eq.question_id, eq.section, eq.points,
      q.question_type, q.track, q.is_archived,
      (qk.question_id IS NOT NULL) AS has_key
    FROM public.exam_questions eq
    JOIN public.questions q ON q.id = eq.question_id
    LEFT JOIN public.question_keys qk ON qk.question_id = eq.question_id
    WHERE eq.exam_id = p_exam_id
  LOOP
    v_total_count := v_total_count + 1;

    IF NOT v_row.has_key THEN
      v_errors := v_errors || jsonb_build_array(jsonb_build_object(
        'code', 'MISSING_KEY',
        'message', 'Câu hỏi chưa có đáp án chuẩn.',
        'section', v_row.section,
        'question_id', v_row.question_id
      ));
    END IF;

    IF v_row.is_archived THEN
      v_errors := v_errors || jsonb_build_array(jsonb_build_object(
        'code', 'QUESTION_ARCHIVED',
        'message', 'Câu hỏi đang bị lưu trữ.',
        'section', v_row.section,
        'question_id', v_row.question_id
      ));
    END IF;

    IF (v_row.section = 'part1_mcq' AND v_row.question_type <> 'mcq')
       OR (v_row.section <> 'part1_mcq' AND v_row.question_type <> 'true_false_group') THEN
      v_errors := v_errors || jsonb_build_array(jsonb_build_object(
        'code', 'SECTION_TYPE_MISMATCH',
        'message', 'Loại câu hỏi không khớp với phần thi.',
        'section', v_row.section,
        'question_id', v_row.question_id
      ));
    END IF;

    IF (v_row.section IN ('part1_mcq', 'part2_common') AND v_row.track <> 'common')
       OR (v_row.section = 'part2_cs' AND v_row.track <> 'cs')
       OR (v_row.section = 'part2_ict' AND v_row.track <> 'ict') THEN
      v_errors := v_errors || jsonb_build_array(jsonb_build_object(
        'code', 'SECTION_TRACK_MISMATCH',
        'message', 'Định hướng câu hỏi không khớp với phần thi.',
        'section', v_row.section,
        'question_id', v_row.question_id
      ));
    END IF;

    IF v_row.section = 'part1_mcq' THEN
      v_p1_count := v_p1_count + 1; v_p1_sum := v_p1_sum + v_row.points;
    ELSIF v_row.section = 'part2_common' THEN
      v_p2c_count := v_p2c_count + 1; v_p2c_sum := v_p2c_sum + v_row.points;
    ELSIF v_row.section = 'part2_cs' THEN
      v_p2cs_count := v_p2cs_count + 1; v_p2cs_sum := v_p2cs_sum + v_row.points;
    ELSIF v_row.section = 'part2_ict' THEN
      v_p2ict_count := v_p2ict_count + 1; v_p2ict_sum := v_p2ict_sum + v_row.points;
    END IF;
  END LOOP;

  IF v_total_count = 0 THEN
    v_errors := v_errors || jsonb_build_array(jsonb_build_object(
      'code', 'EMPTY_EXAM',
      'message', 'Đề thi chưa có câu hỏi nào.'
    ));
  ELSE
    IF (v_p2cs_count > 0 AND v_p2ict_count = 0) OR (v_p2ict_count > 0 AND v_p2cs_count = 0) THEN
      v_errors := v_errors || jsonb_build_array(jsonb_build_object(
        'code', 'BRANCH_MISSING',
        'message', 'Đề thi có phân nhánh tự chọn phải đủ cả Phần II - CS và Phần II - ICT.'
      ));
    END IF;

    IF v_exam.exam_type IN ('official', 'sample', 'mock') THEN
      IF v_p1_count <> 24 OR v_p1_sum <> 6.00
         OR v_p2c_count <> 2 OR v_p2c_sum <> 2.00
         OR v_p2cs_count <> 2 OR v_p2cs_sum <> 2.00
         OR v_p2ict_count <> 2 OR v_p2ict_sum <> 2.00 THEN
        v_errors := v_errors || jsonb_build_array(jsonb_build_object(
          'code', 'STRUCTURE_INVALID',
          'message', 'Đề chuẩn phải có 24 câu Phần I (0.25đ), 2 câu Phần II chung (1.0đ), 2 câu Phần II CS (1.0đ) và 2 câu Phần II ICT (1.0đ).'
        ));
      END IF;
    END IF;

    IF v_p2cs_count > 0 OR v_p2ict_count > 0 THEN
      IF (v_p1_sum + v_p2c_sum + v_p2cs_sum) <> v_exam.total_score
         OR (v_p1_sum + v_p2c_sum + v_p2ict_sum) <> v_exam.total_score THEN
        v_errors := v_errors || jsonb_build_array(jsonb_build_object(
          'code', 'TOTAL_SCORE_MISMATCH',
          'message', 'Tổng điểm của mỗi nhánh (CS và ICT) phải bằng tổng điểm đề thi.'
        ));
      END IF;
    ELSIF (v_p1_sum + v_p2c_sum) <> v_exam.total_score THEN
      v_errors := v_errors || jsonb_build_array(jsonb_build_object(
        'code', 'TOTAL_SCORE_MISMATCH',
        'message', 'Tổng điểm các câu hỏi không khớp tổng điểm đề thi.'
      ));
    END IF;
  END IF;

  IF jsonb_array_length(v_errors) > 0 THEN
    RETURN jsonb_build_object('ok', false, 'errors', v_errors);
  END IF;

  UPDATE public.exams SET is_published = true WHERE id = p_exam_id;
  RETURN jsonb_build_object('ok', true);
END;
$$;

-- 5. Tìm kiếm tài khoản dành cho Admin (KHÔNG trả định danh email nội bộ)
CREATE OR REPLACE FUNCTION public.admin_search_users(
  p_query text DEFAULT NULL,
  p_role public.user_role DEFAULT NULL,
  p_limit integer DEFAULT 50,
  p_offset integer DEFAULT 0
)
RETURNS TABLE (
  id uuid,
  username text,
  full_name text,
  display_name text,
  class_name text,
  role public.user_role,
  track public.study_track,
  is_active boolean,
  must_change_password boolean,
  created_at timestamptz,
  last_sign_in_at timestamptz,
  total_count bigint
)
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_limit integer := LEAST(100, GREATEST(1, COALESCE(p_limit, 50)));
  v_offset integer := GREATEST(0, COALESCE(p_offset, 0));
  v_q text := NULLIF(trim(COALESCE(p_query, '')), '');
BEGIN
  PERFORM private.assert_can_use();

  IF NOT public.is_admin() THEN
    RAISE EXCEPTION 'Chỉ quản trị viên mới có quyền tìm kiếm tài khoản.' USING ERRCODE = '42501';
  END IF;

  RETURN QUERY
  WITH filtered AS (
    SELECT
      p.id,
      p.username,
      p.full_name,
      p.display_name,
      p.class_name,
      p.role,
      p.track,
      p.is_active,
      p.must_change_password,
      p.created_at,
      au.last_sign_in_at
    FROM public.profiles p
    LEFT JOIN auth.users au ON au.id = p.id
    WHERE (p_role IS NULL OR p.role = p_role)
      AND (
        v_q IS NULL
        OR p.username ILIKE '%' || v_q || '%'
        OR p.full_name ILIKE '%' || v_q || '%'
        OR p.display_name ILIKE '%' || v_q || '%'
        OR COALESCE(p.class_name, '') ILIKE '%' || v_q || '%'
      )
  )
  SELECT
    f.id, f.username, f.full_name, f.display_name, f.class_name, f.role, f.track,
    f.is_active, f.must_change_password, f.created_at, f.last_sign_in_at,
    COUNT(*) OVER () AS total_count
  FROM filtered f
  ORDER BY f.created_at DESC
  LIMIT v_limit OFFSET v_offset;
END;
$$;

-- 6. Độ thành thạo theo chủ đề của học sinh đang đăng nhập
CREATE OR REPLACE FUNCTION public.get_my_topic_mastery()
RETURNS TABLE (
  topic_id uuid,
  code text,
  title text,
  track public.topic_track,
  lessons_completed bigint,
  lessons_total bigint,
  practice_accuracy_biet numeric,
  practice_accuracy_hieu numeric,
  practice_accuracy_van_dung numeric,
  mastery numeric
)
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_uid uuid := auth.uid();
  v_track public.study_track;
BEGIN
  PERFORM private.assert_can_use();

  SELECT p.track INTO v_track FROM public.profiles p WHERE p.id = v_uid;

  RETURN QUERY
  SELECT
    t.id AS topic_id,
    t.code,
    t.title,
    t.track,
    (
      SELECT count(*)
      FROM public.lessons l
      JOIN public.lesson_progress lp ON lp.lesson_id = l.id AND lp.user_id = v_uid
      WHERE l.topic_id = t.id AND l.is_published = true AND lp.status = 'completed'
    ) AS lessons_completed,
    (
      SELECT count(*)
      FROM public.lessons l
      WHERE l.topic_id = t.id AND l.is_published = true
    ) AS lessons_total,
    (
      SELECT round(AVG(pa.score_ratio) * 100, 1)
      FROM public.practice_attempts pa
      JOIN public.questions q ON q.id = pa.question_id
      WHERE pa.user_id = v_uid AND pa.topic_id = t.id AND q.cognitive_level = 'biet'
    ) AS practice_accuracy_biet,
    (
      SELECT round(AVG(pa.score_ratio) * 100, 1)
      FROM public.practice_attempts pa
      JOIN public.questions q ON q.id = pa.question_id
      WHERE pa.user_id = v_uid AND pa.topic_id = t.id AND q.cognitive_level = 'hieu'
    ) AS practice_accuracy_hieu,
    (
      SELECT round(AVG(pa.score_ratio) * 100, 1)
      FROM public.practice_attempts pa
      JOIN public.questions q ON q.id = pa.question_id
      WHERE pa.user_id = v_uid AND pa.topic_id = t.id AND q.cognitive_level = 'van_dung'
    ) AS practice_accuracy_van_dung,
    (
      SELECT round(AVG(recent.score_ratio) * 100, 1)
      FROM (
        SELECT pa.score_ratio
        FROM public.practice_attempts pa
        WHERE pa.user_id = v_uid AND pa.topic_id = t.id
        ORDER BY pa.created_at DESC
        LIMIT 20
      ) recent
    ) AS mastery
  FROM public.topics t
  WHERE t.is_published = true
    AND (t.track = 'common' OR t.track::text = v_track::text)
  ORDER BY t.order_index, t.code;
END;
$$;

-- ----------------------------------------------------------------------------
-- 7. Nhóm RPC thống kê theo từng học sinh cho Giáo viên (lọc tùy chọn class_name)
-- ----------------------------------------------------------------------------

-- 7.1 Tiến độ từng học sinh (p_class_name = NULL lấy tất cả; '__UNSET__' lấy HS chưa khai báo lớp)
CREATE OR REPLACE FUNCTION public.get_students_progress(
  p_class_name text DEFAULT NULL,
  p_for_export boolean DEFAULT false
)
RETURNS TABLE (
  student_id uuid,
  username text,
  full_name text,
  display_name text,
  class_name text,
  track public.study_track,
  xp integer,
  level integer,
  streak_days integer,
  last_active_date date,
  must_change_password boolean,
  is_active boolean,
  lessons_completed bigint,
  practice_answered bigint,
  practice_accuracy numeric,
  exams_submitted bigint,
  avg_exam_score numeric,
  assignments_total bigint,
  assignments_completed bigint,
  assignments_overdue bigint,
  needs_attention boolean,
  attention_reasons text[]
)
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_today date := private.today_vn();
  v_filter text := NULLIF(trim(COALESCE(p_class_name, '')), '');
BEGIN
  PERFORM private.assert_can_use();

  IF NOT public.is_teacher_or_admin() THEN
    RAISE EXCEPTION 'Chỉ giáo viên hoặc quản trị viên mới có quyền xem thống kê học sinh.' USING ERRCODE = '42501';
  END IF;

  IF COALESCE(p_for_export, false) THEN
    INSERT INTO public.audit_logs (actor_id, action, entity_type, entity_id, metadata)
    VALUES (
      auth.uid(),
      'report_exported',
      'students',
      NULL,
      jsonb_build_object('format', 'csv', 'class_filter', v_filter)
    );
  END IF;

  RETURN QUERY
  WITH stats AS (
    SELECT
      p.id AS student_id,
      p.username,
      p.full_name,
      p.display_name,
      p.class_name,
      p.track,
      p.xp,
      p.level,
      p.streak_days,
      p.last_active_date,
      p.must_change_password,
      p.is_active,
      (
        SELECT count(*)
        FROM public.lesson_progress lp
        WHERE lp.user_id = p.id AND lp.status = 'completed'
      ) AS lessons_completed,
      (
        SELECT count(*)
        FROM public.practice_attempts pa
        WHERE pa.user_id = p.id
      ) AS practice_answered,
      (
        SELECT round(AVG(pa.score_ratio) * 100, 1)
        FROM public.practice_attempts pa
        WHERE pa.user_id = p.id
      ) AS practice_accuracy,
      (
        SELECT count(*)
        FROM public.exam_attempts ea
        WHERE ea.user_id = p.id AND ea.attempt_number = 1 AND ea.status IN ('submitted', 'expired')
      ) AS exams_submitted,
      (
        SELECT round(AVG(ea.score), 2)
        FROM public.exam_attempts ea
        WHERE ea.user_id = p.id AND ea.attempt_number = 1 AND ea.status IN ('submitted', 'expired')
      ) AS avg_exam_score,
      (
        SELECT count(*)
        FROM public.assignments a
        WHERE a.is_published = true
          AND (
            a.target_class_name IS NULL
            OR (p.class_name IS NOT NULL AND lower(trim(a.target_class_name)) = lower(trim(p.class_name)))
          )
      ) AS assignments_total,
      (
        SELECT count(*)
        FROM public.assignments a
        JOIN public.assignment_submissions s ON s.assignment_id = a.id AND s.student_id = p.id
        WHERE a.is_published = true
          AND s.status IN ('completed', 'late')
          AND (
            a.target_class_name IS NULL
            OR (p.class_name IS NOT NULL AND lower(trim(a.target_class_name)) = lower(trim(p.class_name)))
          )
      ) AS assignments_completed,
      (
        SELECT count(*)
        FROM public.assignments a
        LEFT JOIN public.assignment_submissions s ON s.assignment_id = a.id AND s.student_id = p.id
        WHERE a.is_published = true
          AND a.due_at IS NOT NULL
          AND a.due_at < now()
          AND COALESCE(s.status, 'pending') NOT IN ('completed', 'late')
          AND (
            a.target_class_name IS NULL
            OR (p.class_name IS NOT NULL AND lower(trim(a.target_class_name)) = lower(trim(p.class_name)))
          )
      ) AS assignments_overdue
    FROM public.profiles p
    WHERE p.role = 'student'
      AND (
        v_filter IS NULL
        OR (v_filter = '__UNSET__' AND NULLIF(trim(COALESCE(p.class_name, '')), '') IS NULL)
        OR (v_filter <> '__UNSET__' AND p.class_name IS NOT NULL AND lower(trim(p.class_name)) = lower(v_filter))
      )
  ),
  annotated AS (
    SELECT
      s.*,
      ARRAY_REMOVE(ARRAY[
        CASE WHEN s.last_active_date IS NULL OR (v_today - s.last_active_date) >= 7 THEN 'inactive_7d' ELSE NULL END,
        CASE WHEN s.avg_exam_score IS NOT NULL AND s.avg_exam_score < 5.00 THEN 'low_score' ELSE NULL END,
        CASE WHEN s.assignments_overdue > 0 THEN 'overdue' ELSE NULL END
      ], NULL) AS reasons
    FROM stats s
  )
  SELECT
    a.student_id, a.username, a.full_name, a.display_name, a.class_name, a.track,
    a.xp, a.level, a.streak_days, a.last_active_date,
    a.must_change_password, a.is_active,
    a.lessons_completed, a.practice_answered, a.practice_accuracy,
    a.exams_submitted, a.avg_exam_score,
    a.assignments_total, a.assignments_completed, a.assignments_overdue,
    (cardinality(a.reasons) > 0) AS needs_attention,
    a.reasons AS attention_reasons
  FROM annotated a
  ORDER BY COALESCE(a.class_name, 'ZZZ') ASC, a.full_name ASC;
END;
$$;

-- 7.2 Tổng quan KPI học sinh + danh sách các tên lớp học sinh đã khai báo
CREATE OR REPLACE FUNCTION public.get_students_overview(p_class_name text DEFAULT NULL)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_week_start_date date := (private.week_start_vn() AT TIME ZONE 'Asia/Ho_Chi_Minh')::date;
  v_student_count bigint := 0;
  v_active_this_week bigint := 0;
  v_avg_exam_score numeric := NULL;
  v_assign_pairs bigint := 0;
  v_assign_done bigint := 0;
  v_needs_attention bigint := 0;
  v_classes text[] := ARRAY[]::text[];
BEGIN
  PERFORM private.assert_can_use();

  IF NOT public.is_teacher_or_admin() THEN
    RAISE EXCEPTION 'Chỉ giáo viên hoặc quản trị viên mới có quyền xem tổng quan.' USING ERRCODE = '42501';
  END IF;

  SELECT
    count(*),
    count(*) FILTER (WHERE last_active_date >= v_week_start_date),
    round(AVG(avg_exam_score), 2),
    COALESCE(SUM(assignments_total), 0),
    COALESCE(SUM(assignments_completed), 0),
    count(*) FILTER (WHERE needs_attention = true)
  INTO
    v_student_count,
    v_active_this_week,
    v_avg_exam_score,
    v_assign_pairs,
    v_assign_done,
    v_needs_attention
  FROM public.get_students_progress(p_class_name, false);

  SELECT COALESCE(ARRAY_AGG(DISTINCT trim(p.class_name) ORDER BY trim(p.class_name)), ARRAY[]::text[])
  INTO v_classes
  FROM public.profiles p
  WHERE p.role = 'student'
    AND NULLIF(trim(COALESCE(p.class_name, '')), '') IS NOT NULL;

  RETURN jsonb_build_object(
    'student_count', v_student_count,
    'active_this_week', v_active_this_week,
    'avg_exam_score', v_avg_exam_score,
    'assignment_completion_rate', CASE WHEN v_assign_pairs > 0 THEN round((v_assign_done::numeric / v_assign_pairs::numeric) * 100, 1) ELSE NULL END,
    'needs_attention_count', v_needs_attention,
    'available_classes', v_classes
  );
END;
$$;

-- 7.3 Thống kê độ chính xác theo chủ đề của học sinh (lọc tùy chọn class_name)
CREATE OR REPLACE FUNCTION public.get_students_topic_stats(p_class_name text DEFAULT NULL)
RETURNS TABLE (
  topic_id uuid,
  code text,
  title text,
  track public.topic_track,
  lesson_completion_rate numeric,
  practice_attempts bigint,
  practice_accuracy numeric,
  exam_answers bigint,
  exam_accuracy numeric
)
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_filter text := NULLIF(trim(COALESCE(p_class_name, '')), '');
  v_student_count bigint;
BEGIN
  PERFORM private.assert_can_use();

  IF NOT public.is_teacher_or_admin() THEN
    RAISE EXCEPTION 'Chỉ giáo viên hoặc quản trị viên mới có quyền xem thống kê chủ đề.' USING ERRCODE = '42501';
  END IF;

  SELECT count(*) INTO v_student_count
  FROM public.profiles p
  WHERE p.role = 'student'
    AND (
      v_filter IS NULL
      OR (v_filter = '__UNSET__' AND NULLIF(trim(COALESCE(p.class_name, '')), '') IS NULL)
      OR (v_filter <> '__UNSET__' AND p.class_name IS NOT NULL AND lower(trim(p.class_name)) = lower(v_filter))
    );

  RETURN QUERY
  WITH target_students AS (
    SELECT p.id
    FROM public.profiles p
    WHERE p.role = 'student'
      AND (
        v_filter IS NULL
        OR (v_filter = '__UNSET__' AND NULLIF(trim(COALESCE(p.class_name, '')), '') IS NULL)
        OR (v_filter <> '__UNSET__' AND p.class_name IS NOT NULL AND lower(trim(p.class_name)) = lower(v_filter))
      )
  )
  SELECT
    t.id AS topic_id,
    t.code,
    t.title,
    t.track,
    (
      SELECT CASE
        WHEN v_student_count = 0 OR count(DISTINCT l.id) = 0 THEN NULL
        ELSE round(
          (
            SELECT count(*)::numeric
            FROM public.lesson_progress lp
            JOIN target_students ts ON ts.id = lp.user_id
            JOIN public.lessons l2 ON l2.id = lp.lesson_id
            WHERE l2.topic_id = t.id AND l2.is_published = true AND lp.status = 'completed'
          ) / (v_student_count * count(DISTINCT l.id))::numeric * 100,
          1
        )
      END
      FROM public.lessons l
      WHERE l.topic_id = t.id AND l.is_published = true
    ) AS lesson_completion_rate,
    (
      SELECT count(*)
      FROM public.practice_attempts pa
      JOIN target_students ts ON ts.id = pa.user_id
      WHERE pa.topic_id = t.id
    ) AS practice_attempts,
    (
      SELECT round(AVG(pa.score_ratio) * 100, 1)
      FROM public.practice_attempts pa
      JOIN target_students ts ON ts.id = pa.user_id
      WHERE pa.topic_id = t.id
    ) AS practice_accuracy,
    (
      SELECT count(*)
      FROM public.exam_attempt_answers eaa
      JOIN public.exam_attempts ea ON ea.id = eaa.attempt_id
      JOIN target_students ts ON ts.id = ea.user_id
      JOIN public.questions q ON q.id = eaa.question_id
      WHERE q.topic_id = t.id AND ea.attempt_number = 1 AND ea.status IN ('submitted', 'expired')
    ) AS exam_answers,
    (
      SELECT CASE WHEN COALESCE(SUM(eq.points), 0) > 0
        THEN round(SUM(eaa.score_awarded) / SUM(eq.points) * 100, 1)
        ELSE NULL
      END
      FROM public.exam_attempt_answers eaa
      JOIN public.exam_attempts ea ON ea.id = eaa.attempt_id
      JOIN target_students ts ON ts.id = ea.user_id
      JOIN public.questions q ON q.id = eaa.question_id
      JOIN public.exam_questions eq ON eq.exam_id = ea.exam_id AND eq.question_id = eaa.question_id
      WHERE q.topic_id = t.id AND ea.attempt_number = 1 AND ea.status IN ('submitted', 'expired')
    ) AS exam_accuracy
  FROM public.topics t
  WHERE t.is_published = true
  ORDER BY COALESCE(
    (
      SELECT round(AVG(pa.score_ratio) * 100, 1)
      FROM public.practice_attempts pa
      JOIN target_students ts ON ts.id = pa.user_id
      WHERE pa.topic_id = t.id
    ), 101
  ) ASC, t.order_index ASC;
END;
$$;

-- 7.4 Thống kê đề thi & phổ điểm học sinh (lọc tùy chọn class_name)
CREATE OR REPLACE FUNCTION public.get_students_exam_stats(
  p_exam_id uuid DEFAULT NULL,
  p_class_name text DEFAULT NULL
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_filter text := NULLIF(trim(COALESCE(p_class_name, '')), '');
  v_exams jsonb;
  v_dist jsonb;
  v_part1_avg numeric;
  v_part2_avg numeric;
BEGIN
  PERFORM private.assert_can_use();

  IF NOT public.is_teacher_or_admin() THEN
    RAISE EXCEPTION 'Chỉ giáo viên hoặc quản trị viên mới có quyền xem thống kê đề thi.' USING ERRCODE = '42501';
  END IF;

  IF p_exam_id IS NULL THEN
    SELECT COALESCE(jsonb_agg(row_data ORDER BY first_submitted_at ASC), '[]'::jsonb)
    INTO v_exams
    FROM (
      SELECT
        MIN(ea.submitted_at) AS first_submitted_at,
        jsonb_build_object(
          'exam_id', e.id,
          'title', e.title,
          'submitted_count', count(*),
          'avg_score', round(AVG(ea.score), 2),
          'max_score', MAX(ea.score),
          'min_score', MIN(ea.score),
          'first_submitted_at', MIN(ea.submitted_at)
        ) AS row_data
      FROM public.exam_attempts ea
      JOIN public.profiles p ON p.id = ea.user_id AND p.role = 'student'
      JOIN public.exams e ON e.id = ea.exam_id
      WHERE ea.attempt_number = 1
        AND ea.status IN ('submitted', 'expired')
        AND (
          v_filter IS NULL
          OR (v_filter = '__UNSET__' AND NULLIF(trim(COALESCE(p.class_name, '')), '') IS NULL)
          OR (v_filter <> '__UNSET__' AND p.class_name IS NOT NULL AND lower(trim(p.class_name)) = lower(v_filter))
        )
      GROUP BY e.id, e.title
    ) sub;

    RETURN jsonb_build_object('exams', v_exams);
  END IF;

  SELECT COALESCE(jsonb_agg(jsonb_build_object('bucket', b.label, 'count', COALESCE(c.cnt, 0)) ORDER BY b.idx), '[]'::jsonb)
  INTO v_dist
  FROM (
    SELECT generate_series(0, 9) AS idx,
           CASE WHEN generate_series(0, 9) = 9 THEN '[9,10]'
                ELSE '[' || generate_series(0, 9) || ',' || (generate_series(0, 9) + 1) || ')'
           END AS label
  ) b
  LEFT JOIN (
    SELECT LEAST(9, GREATEST(0, floor(ea.score)::integer)) AS idx, count(*) AS cnt
    FROM public.exam_attempts ea
    JOIN public.profiles p ON p.id = ea.user_id AND p.role = 'student'
    WHERE ea.exam_id = p_exam_id
      AND ea.attempt_number = 1
      AND ea.status IN ('submitted', 'expired')
      AND (
        v_filter IS NULL
        OR (v_filter = '__UNSET__' AND NULLIF(trim(COALESCE(p.class_name, '')), '') IS NULL)
        OR (v_filter <> '__UNSET__' AND p.class_name IS NOT NULL AND lower(trim(p.class_name)) = lower(v_filter))
      )
    GROUP BY 1
  ) c ON c.idx = b.idx;

  SELECT
    round(AVG(part1_score), 2),
    round(AVG(part2_score), 2)
  INTO v_part1_avg, v_part2_avg
  FROM (
    SELECT
      ea.id,
      COALESCE(SUM(eaa.score_awarded) FILTER (WHERE eq.section = 'part1_mcq'), 0) AS part1_score,
      COALESCE(SUM(eaa.score_awarded) FILTER (WHERE eq.section <> 'part1_mcq'), 0) AS part2_score
    FROM public.exam_attempts ea
    JOIN public.profiles p ON p.id = ea.user_id AND p.role = 'student'
    LEFT JOIN public.exam_attempt_answers eaa ON eaa.attempt_id = ea.id
    LEFT JOIN public.exam_questions eq ON eq.exam_id = ea.exam_id AND eq.question_id = eaa.question_id
    WHERE ea.exam_id = p_exam_id
      AND ea.attempt_number = 1
      AND ea.status IN ('submitted', 'expired')
      AND (
        v_filter IS NULL
        OR (v_filter = '__UNSET__' AND NULLIF(trim(COALESCE(p.class_name, '')), '') IS NULL)
        OR (v_filter <> '__UNSET__' AND p.class_name IS NOT NULL AND lower(trim(p.class_name)) = lower(v_filter))
      )
    GROUP BY ea.id
  ) per_attempt;

  RETURN jsonb_build_object(
    'exam_id', p_exam_id,
    'distribution', v_dist,
    'part1_avg', v_part1_avg,
    'part2_avg', v_part2_avg
  );
END;
$$;

-- Quyền EXECUTE tường minh cho toàn bộ RPC của migration 0007
REVOKE EXECUTE ON FUNCTION public.mark_lesson_viewed(uuid) FROM PUBLIC, anon;
REVOKE EXECUTE ON FUNCTION public.get_practice_questions(uuid, public.topic_track, public.cognitive_level, public.question_type, text, integer) FROM PUBLIC, anon;
REVOKE EXECUTE ON FUNCTION public.get_exam_attempt_questions(uuid) FROM PUBLIC, anon;
REVOKE EXECUTE ON FUNCTION public.publish_exam(uuid) FROM PUBLIC, anon;
REVOKE EXECUTE ON FUNCTION public.admin_search_users(text, public.user_role, integer, integer) FROM PUBLIC, anon;
REVOKE EXECUTE ON FUNCTION public.get_my_topic_mastery() FROM PUBLIC, anon;
REVOKE EXECUTE ON FUNCTION public.get_students_progress(text, boolean) FROM PUBLIC, anon;
REVOKE EXECUTE ON FUNCTION public.get_students_overview(text) FROM PUBLIC, anon;
REVOKE EXECUTE ON FUNCTION public.get_students_topic_stats(text) FROM PUBLIC, anon;
REVOKE EXECUTE ON FUNCTION public.get_students_exam_stats(uuid, text) FROM PUBLIC, anon;

GRANT EXECUTE ON FUNCTION public.mark_lesson_viewed(uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_practice_questions(uuid, public.topic_track, public.cognitive_level, public.question_type, text, integer) TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_exam_attempt_questions(uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.publish_exam(uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.admin_search_users(text, public.user_role, integer, integer) TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_my_topic_mastery() TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_students_progress(text, boolean) TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_students_overview(text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_students_topic_stats(text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_students_exam_stats(uuid, text) TO authenticated;
