-- ============================================================================
-- 0006_rpc_functions.sql
-- Hàm nội bộ (schema private) & các RPC công khai SECURITY DEFINER
-- ============================================================================

-- ----------------------------------------------------------------------------
-- 1. Hàm nội bộ trong schema private (không gọi được từ PostgREST)
-- ----------------------------------------------------------------------------

CREATE OR REPLACE FUNCTION private.today_vn()
RETURNS date
LANGUAGE sql
STABLE
AS $$
  SELECT (now() AT TIME ZONE 'Asia/Ho_Chi_Minh')::date;
$$;

CREATE OR REPLACE FUNCTION private.week_start_vn()
RETURNS timestamptz
LANGUAGE sql
STABLE
AS $$
  SELECT date_trunc('week', now() AT TIME ZONE 'Asia/Ho_Chi_Minh') AT TIME ZONE 'Asia/Ho_Chi_Minh';
$$;

-- Chấm điểm chuẩn Bộ GD&ĐT cho 1 câu hỏi
CREATE OR REPLACE FUNCTION private.score_question(
  p_question_type public.question_type,
  p_selected jsonb,
  p_correct jsonb
)
RETURNS TABLE(is_correct boolean, score_ratio numeric(4,2))
LANGUAGE plpgsql
IMMUTABLE
AS $$
DECLARE
  v_matches integer := 0;
  v_key text;
BEGIN
  IF p_selected IS NULL OR p_correct IS NULL THEN
    RETURN QUERY SELECT false, 0.00::numeric(4,2);
    RETURN;
  END IF;

  IF p_question_type = 'mcq' THEN
    IF upper(COALESCE(p_selected ->> 'answer', '')) = upper(COALESCE(p_correct ->> 'answer', ''))
       AND COALESCE(p_correct ->> 'answer', '') <> '' THEN
      RETURN QUERY SELECT true, 1.00::numeric(4,2);
    ELSE
      RETURN QUERY SELECT false, 0.00::numeric(4,2);
    END IF;
    RETURN;
  END IF;

  -- true_false_group: 4 ý a, b, c, d -> 1 ý = 0.10, 2 ý = 0.25, 3 ý = 0.50, 4 ý = 1.00
  FOREACH v_key IN ARRAY ARRAY['a', 'b', 'c', 'd'] LOOP
    IF (p_selected ? v_key) AND (p_correct ? v_key)
       AND (p_selected ->> v_key) IN ('true', 'false')
       AND (p_selected ->> v_key)::boolean = (p_correct ->> v_key)::boolean THEN
      v_matches := v_matches + 1;
    END IF;
  END LOOP;

  RETURN QUERY SELECT
    (v_matches = 4),
    CASE v_matches
      WHEN 1 THEN 0.10::numeric(4,2)
      WHEN 2 THEN 0.25::numeric(4,2)
      WHEN 3 THEN 0.50::numeric(4,2)
      WHEN 4 THEN 1.00::numeric(4,2)
      ELSE 0.00::numeric(4,2)
    END;
END;
$$;

-- Cập nhật tiến độ nhiệm vụ hằng ngày
CREATE OR REPLACE FUNCTION private.bump_mission(
  p_user_id uuid,
  p_action public.mission_action,
  p_delta integer DEFAULT 1
)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_today date := private.today_vn();
BEGIN
  IF p_delta <= 0 THEN
    RETURN;
  END IF;

  -- Đảm bảo nhiệm vụ ngày hôm nay đã được khởi tạo
  INSERT INTO public.user_daily_missions (user_id, template_id, mission_date, target_count)
  SELECT p_user_id, t.id, v_today, t.target_count
  FROM public.daily_mission_templates t
  WHERE t.is_active = true
  ON CONFLICT (user_id, template_id, mission_date) DO NOTHING;

  UPDATE public.user_daily_missions udm
  SET
    current_count = LEAST(udm.target_count, udm.current_count + p_delta),
    is_completed  = (LEAST(udm.target_count, udm.current_count + p_delta) >= udm.target_count),
    completed_at  = CASE
                      WHEN NOT udm.is_completed AND (udm.current_count + p_delta) >= udm.target_count
                      THEN now()
                      ELSE udm.completed_at
                    END
  FROM public.daily_mission_templates dmt
  WHERE udm.template_id = dmt.id
    AND udm.user_id = p_user_id
    AND udm.mission_date = v_today
    AND dmt.action_type = p_action
    AND udm.is_completed = false;
END;
$$;

-- Cộng XP, tính lại cấp độ, ghi xp_logs
CREATE OR REPLACE FUNCTION private.award_xp(
  p_user_id uuid,
  p_source public.xp_source,
  p_source_id uuid,
  p_amount integer
)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_new_xp integer;
  v_new_level integer;
BEGIN
  IF p_amount IS NULL OR p_amount <= 0 THEN
    RETURN;
  END IF;

  INSERT INTO public.xp_logs (user_id, source_type, source_id, amount)
  VALUES (p_user_id, p_source, p_source_id, p_amount);

  UPDATE public.profiles
  SET xp = xp + p_amount
  WHERE id = p_user_id
  RETURNING xp INTO v_new_xp;

  SELECT COALESCE(MAX(l.level), 1)
  INTO v_new_level
  FROM public.levels l
  WHERE l.min_xp <= v_new_xp;

  UPDATE public.profiles
  SET level = v_new_level
  WHERE id = p_user_id AND level IS DISTINCT FROM v_new_level;

  -- Tránh đệ quy vô hạn khi nhận thưởng nhiệm vụ earn_xp
  IF p_source <> 'mission' THEN
    PERFORM private.bump_mission(p_user_id, 'earn_xp', p_amount);
  END IF;
END;
$$;

-- Cập nhật chuỗi ngày học theo giờ Việt Nam
CREATE OR REPLACE FUNCTION private.touch_streak(p_user_id uuid)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_today date := private.today_vn();
  v_last date;
  v_streak integer;
  v_longest integer;
BEGIN
  SELECT last_active_date, streak_days, longest_streak
  INTO v_last, v_streak, v_longest
  FROM public.profiles
  WHERE id = p_user_id
  FOR UPDATE;

  IF v_last = v_today THEN
    RETURN;
  ELSIF v_last = (v_today - 1) THEN
    v_streak := v_streak + 1;
  ELSE
    v_streak := 1;
  END IF;

  v_longest := GREATEST(v_longest, v_streak);

  UPDATE public.profiles
  SET
    streak_days = v_streak,
    longest_streak = v_longest,
    last_active_date = v_today
  WHERE id = p_user_id;
END;
$$;

-- Kiểm tra và mở khóa huy hiệu tự động
CREATE OR REPLACE FUNCTION private.check_badges(
  p_user_id uuid,
  p_allow_exam_score_badge boolean DEFAULT false
)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_badge record;
  v_streak integer;
  v_lessons_done integer;
  v_practice_correct integer;
  v_exams_distinct integer;
  v_best_first_score numeric(4,2);
  v_qualified boolean;
BEGIN
  SELECT streak_days INTO v_streak FROM public.profiles WHERE id = p_user_id;
  SELECT count(*) INTO v_lessons_done FROM public.lesson_progress WHERE user_id = p_user_id AND status = 'completed';
  SELECT count(*) INTO v_practice_correct FROM public.practice_attempts WHERE user_id = p_user_id AND is_correct = true;
  SELECT count(DISTINCT exam_id) INTO v_exams_distinct
    FROM public.exam_attempts
    WHERE user_id = p_user_id AND status IN ('submitted', 'expired');
  SELECT COALESCE(MAX(score), 0) INTO v_best_first_score
    FROM public.exam_attempts
    WHERE user_id = p_user_id AND attempt_number = 1 AND status IN ('submitted', 'expired');

  FOR v_badge IN
    SELECT b.*
    FROM public.badges b
    WHERE NOT EXISTS (
      SELECT 1 FROM public.user_badges ub
      WHERE ub.user_id = p_user_id AND ub.badge_id = b.id
    )
  LOOP
    v_qualified := false;
    IF v_badge.rule_type = 'streak_days' AND v_streak >= v_badge.rule_threshold THEN
      v_qualified := true;
    ELSIF v_badge.rule_type = 'lessons_completed' AND v_lessons_done >= v_badge.rule_threshold THEN
      v_qualified := true;
    ELSIF v_badge.rule_type = 'practice_correct' AND v_practice_correct >= v_badge.rule_threshold THEN
      v_qualified := true;
    ELSIF v_badge.rule_type = 'exams_submitted' AND v_exams_distinct >= v_badge.rule_threshold THEN
      v_qualified := true;
    ELSIF v_badge.rule_type = 'exam_score_9' AND p_allow_exam_score_badge AND v_best_first_score >= v_badge.rule_threshold THEN
      v_qualified := true;
    END IF;

    IF v_qualified THEN
      INSERT INTO public.user_badges (user_id, badge_id)
      VALUES (p_user_id, v_badge.id)
      ON CONFLICT (user_id, badge_id) DO NOTHING;

      IF v_badge.xp_bonus > 0 THEN
        PERFORM private.award_xp(p_user_id, 'badge', v_badge.id, v_badge.xp_bonus);
      END IF;
    END IF;
  END LOOP;
END;
$$;

-- Đồng bộ trạng thái nhiệm vụ giáo viên giao (khớp theo target_class_name hoặc toàn khối)
CREATE OR REPLACE FUNCTION private.sync_assignment_submission(
  p_user_id uuid,
  p_type public.assignment_type,
  p_target_id uuid,
  p_score numeric DEFAULT NULL
)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_assign record;
  v_done_count integer;
  v_status public.submission_status;
  v_student_class text;
BEGIN
  SELECT NULLIF(trim(class_name), '') INTO v_student_class
  FROM public.profiles
  WHERE id = p_user_id;

  FOR v_assign IN
    SELECT a.*
    FROM public.assignments a
    WHERE a.is_published = true
      AND a.assignment_type = p_type
      AND a.target_id = p_target_id
      AND (
        a.target_class_name IS NULL
        OR (v_student_class IS NOT NULL AND lower(trim(a.target_class_name)) = lower(v_student_class))
      )
  LOOP
    IF p_type = 'practice_topic' THEN
      SELECT count(*) INTO v_done_count
      FROM public.practice_attempts pa
      WHERE pa.user_id = p_user_id
        AND pa.topic_id = p_target_id
        AND pa.created_at >= v_assign.created_at;

      IF v_done_count < v_assign.target_count THEN
        INSERT INTO public.assignment_submissions (assignment_id, student_id, status)
        VALUES (v_assign.id, p_user_id, 'in_progress')
        ON CONFLICT (assignment_id, student_id)
        DO UPDATE SET status = CASE WHEN assignment_submissions.status IN ('completed', 'late') THEN assignment_submissions.status ELSE 'in_progress' END;
        CONTINUE;
      END IF;
    END IF;

    v_status := CASE
      WHEN v_assign.due_at IS NOT NULL AND now() > v_assign.due_at THEN 'late'
      ELSE 'completed'
    END;

    INSERT INTO public.assignment_submissions (assignment_id, student_id, status, score, completed_at)
    VALUES (v_assign.id, p_user_id, v_status, p_score, now())
    ON CONFLICT (assignment_id, student_id)
    DO UPDATE SET
      status       = CASE WHEN assignment_submissions.status IN ('completed', 'late') THEN assignment_submissions.status ELSE EXCLUDED.status END,
      score        = COALESCE(EXCLUDED.score, assignment_submissions.score),
      completed_at = COALESCE(assignment_submissions.completed_at, EXCLUDED.completed_at);
  END LOOP;
END;
$$;

-- ----------------------------------------------------------------------------
-- 2. RPC công khai (SECURITY DEFINER, SET search_path = public)
-- ----------------------------------------------------------------------------

-- 2.1 Khởi tạo & trả về nhiệm vụ hằng ngày
CREATE OR REPLACE FUNCTION public.ensure_daily_missions()
RETURNS TABLE (
  id uuid,
  template_id uuid,
  code text,
  title text,
  description text,
  action_type public.mission_action,
  current_count integer,
  target_count integer,
  xp_reward integer,
  is_completed boolean,
  is_claimed boolean,
  mission_date date
)
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_uid uuid := auth.uid();
  v_today date := private.today_vn();
BEGIN
  PERFORM private.assert_can_use();

  INSERT INTO public.user_daily_missions (user_id, template_id, mission_date, target_count)
  SELECT v_uid, t.id, v_today, t.target_count
  FROM public.daily_mission_templates t
  WHERE t.is_active = true
  ON CONFLICT (user_id, template_id, mission_date) DO NOTHING;

  RETURN QUERY
  SELECT
    udm.id,
    udm.template_id,
    dmt.code,
    dmt.title,
    dmt.description,
    dmt.action_type,
    udm.current_count,
    udm.target_count,
    dmt.xp_reward,
    udm.is_completed,
    udm.is_claimed,
    udm.mission_date
  FROM public.user_daily_missions udm
  JOIN public.daily_mission_templates dmt ON dmt.id = udm.template_id
  WHERE udm.user_id = v_uid
    AND udm.mission_date = v_today
  ORDER BY dmt.code;
END;
$$;

-- 2.2 Nhận thưởng nhiệm vụ hằng ngày
CREATE OR REPLACE FUNCTION public.claim_daily_mission(p_user_mission_id uuid)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_uid uuid := auth.uid();
  v_mission record;
BEGIN
  PERFORM private.assert_can_use();

  SELECT udm.id, udm.is_completed, udm.is_claimed, dmt.xp_reward
  INTO v_mission
  FROM public.user_daily_missions udm
  JOIN public.daily_mission_templates dmt ON dmt.id = udm.template_id
  WHERE udm.id = p_user_mission_id
    AND udm.user_id = v_uid
  FOR UPDATE;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'Không tìm thấy nhiệm vụ.' USING ERRCODE = 'P0002';
  END IF;

  IF NOT v_mission.is_completed THEN
    RAISE EXCEPTION 'Bạn chưa hoàn thành mục tiêu của nhiệm vụ này.' USING ERRCODE = '22023';
  END IF;

  IF v_mission.is_claimed THEN
    RETURN jsonb_build_object('claimed', false, 'xp_earned', 0);
  END IF;

  UPDATE public.user_daily_missions
  SET is_claimed = true
  WHERE id = v_mission.id;

  PERFORM private.award_xp(v_uid, 'mission', v_mission.id, v_mission.xp_reward);

  RETURN jsonb_build_object('claimed', true, 'xp_earned', v_mission.xp_reward);
END;
$$;

-- 2.3 Hoàn thành bài học (tự tính điểm kiểm tra nhanh >= 80% tại máy chủ)
CREATE OR REPLACE FUNCTION public.complete_lesson(p_lesson_id uuid)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_uid uuid := auth.uid();
  v_lesson record;
  v_total_checks integer;
  v_correct_checks integer;
  v_check_score numeric(5,2);
  v_already_completed boolean := false;
  v_xp_earned integer := 0;
BEGIN
  PERFORM private.assert_can_use();

  SELECT l.id, l.xp_reward
  INTO v_lesson
  FROM public.lessons l
  JOIN public.topics t ON t.id = l.topic_id
  WHERE l.id = p_lesson_id
    AND l.is_published = true
    AND t.is_published = true;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'Bài học không tồn tại hoặc chưa được xuất bản.' USING ERRCODE = 'P0002';
  END IF;

  SELECT count(*) INTO v_total_checks
  FROM public.questions q
  WHERE q.lesson_id = p_lesson_id
    AND q.is_lesson_check = true
    AND q.is_published = true
    AND q.is_archived = false;

  IF v_total_checks > 0 THEN
    SELECT count(*) INTO v_correct_checks
    FROM public.questions q
    JOIN LATERAL (
      SELECT pa.is_correct
      FROM public.practice_attempts pa
      WHERE pa.user_id = v_uid AND pa.question_id = q.id
      ORDER BY pa.created_at DESC
      LIMIT 1
    ) latest ON true
    WHERE q.lesson_id = p_lesson_id
      AND q.is_lesson_check = true
      AND q.is_published = true
      AND q.is_archived = false
      AND latest.is_correct = true;

    v_check_score := round((v_correct_checks::numeric / v_total_checks::numeric) * 100.0, 2);
    IF v_check_score < 80.00 THEN
      RAISE EXCEPTION 'Cần đạt tối thiểu 80%% câu kiểm tra nhanh để hoàn thành bài học (hiện tại: %s%%).', v_check_score
        USING ERRCODE = '22023';
    END IF;
  ELSE
    v_check_score := 100.00;
  END IF;

  SELECT (status = 'completed') INTO v_already_completed
  FROM public.lesson_progress
  WHERE user_id = v_uid AND lesson_id = p_lesson_id;

  INSERT INTO public.lesson_progress (user_id, lesson_id, status, check_score, completed_at, last_viewed_at)
  VALUES (v_uid, p_lesson_id, 'completed', v_check_score, now(), now())
  ON CONFLICT (user_id, lesson_id)
  DO UPDATE SET
    status = 'completed',
    check_score = EXCLUDED.check_score,
    completed_at = COALESCE(lesson_progress.completed_at, now()),
    last_viewed_at = now();

  IF NOT COALESCE(v_already_completed, false) THEN
    v_xp_earned := v_lesson.xp_reward;
    PERFORM private.touch_streak(v_uid);
    PERFORM private.award_xp(v_uid, 'lesson', p_lesson_id, v_xp_earned);
    PERFORM private.bump_mission(v_uid, 'complete_lesson', 1);
    PERFORM private.check_badges(v_uid, false);
  END IF;

  PERFORM private.sync_assignment_submission(v_uid, 'lesson', p_lesson_id, v_check_score);

  RETURN jsonb_build_object(
    'completed', true,
    'check_score', v_check_score,
    'xp_earned', v_xp_earned
  );
END;
$$;

-- 2.4 Nộp câu luyện tập (chặn câu thuộc đề đang thi in_progress)
CREATE OR REPLACE FUNCTION public.submit_practice_answer(
  p_question_id uuid,
  p_selected_answer jsonb,
  p_time_spent_sec integer DEFAULT 0
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_uid uuid := auth.uid();
  v_q record;
  v_key record;
  v_in_active_exam boolean;
  v_is_correct boolean;
  v_score_ratio numeric(4,2);
  v_already_correct_today boolean;
  v_xp_earned integer := 0;
  v_attempt_id uuid;
BEGIN
  PERFORM private.assert_can_use();

  SELECT q.id, q.topic_id, q.question_type, q.cognitive_level
  INTO v_q
  FROM public.questions q
  WHERE q.id = p_question_id
    AND q.is_published = true
    AND q.is_archived = false;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'Câu hỏi không tồn tại hoặc không khả dụng.' USING ERRCODE = 'P0002';
  END IF;

  -- Chặn xem đáp án câu thuộc đề đang thi dở
  SELECT EXISTS (
    SELECT 1
    FROM public.exam_questions eq
    JOIN public.exam_attempts ea ON ea.exam_id = eq.exam_id
    WHERE eq.question_id = p_question_id
      AND ea.user_id = v_uid
      AND ea.status = 'in_progress'
  ) INTO v_in_active_exam;

  IF v_in_active_exam THEN
    RAISE EXCEPTION 'Câu hỏi này thuộc đề thi bạn đang làm dở nên không thể xem đáp án lúc này.' USING ERRCODE = '42501';
  END IF;

  SELECT qk.correct_answer, qk.explanation_md
  INTO v_key
  FROM public.question_keys qk
  WHERE qk.question_id = p_question_id;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'Câu hỏi chưa có đáp án chuẩn.' USING ERRCODE = 'P0002';
  END IF;

  SELECT s.is_correct, s.score_ratio
  INTO v_is_correct, v_score_ratio
  FROM private.score_question(v_q.question_type, p_selected_answer, v_key.correct_answer) s;

  -- Chống spam lặp lại cùng 1 câu trong ngày
  SELECT EXISTS (
    SELECT 1
    FROM public.practice_attempts pa
    WHERE pa.user_id = v_uid
      AND pa.question_id = p_question_id
      AND pa.is_correct = true
      AND (pa.created_at AT TIME ZONE 'Asia/Ho_Chi_Minh')::date = private.today_vn()
  ) INTO v_already_correct_today;

  IF v_is_correct AND NOT v_already_correct_today THEN
    v_xp_earned := CASE v_q.cognitive_level
      WHEN 'biet' THEN 5
      WHEN 'hieu' THEN 8
      WHEN 'van_dung' THEN 12
      ELSE 5
    END;
  END IF;

  INSERT INTO public.practice_attempts (
    user_id, question_id, topic_id, selected_answer,
    is_correct, score_ratio, xp_earned, time_spent_sec
  )
  VALUES (
    v_uid, p_question_id, v_q.topic_id, p_selected_answer,
    v_is_correct, v_score_ratio, v_xp_earned, GREATEST(0, COALESCE(p_time_spent_sec, 0))
  )
  RETURNING id INTO v_attempt_id;

  PERFORM private.touch_streak(v_uid);

  IF v_xp_earned > 0 THEN
    PERFORM private.award_xp(v_uid, 'practice', v_attempt_id, v_xp_earned);
  END IF;

  IF v_is_correct THEN
    PERFORM private.bump_mission(v_uid, 'answer_practice_correct', 1);
  END IF;

  PERFORM private.check_badges(v_uid, false);
  PERFORM private.sync_assignment_submission(v_uid, 'practice_topic', v_q.topic_id, NULL);

  RETURN jsonb_build_object(
    'attempt_id', v_attempt_id,
    'is_correct', v_is_correct,
    'score_ratio', v_score_ratio,
    'correct_answer', v_key.correct_answer,
    'explanation_md', v_key.explanation_md,
    'xp_earned', v_xp_earned
  );
END;
$$;

-- 2.5 Bắt đầu lượt thi
CREATE OR REPLACE FUNCTION public.start_exam_attempt(
  p_exam_id uuid,
  p_chosen_track public.study_track
)
RETURNS uuid
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_uid uuid := auth.uid();
  v_exam record;
  v_existing_id uuid;
  v_next_num integer;
  v_attempt_id uuid;
BEGIN
  PERFORM private.assert_can_use();

  SELECT e.id, e.duration_minutes
  INTO v_exam
  FROM public.exams e
  WHERE e.id = p_exam_id
    AND e.is_published = true
    AND e.is_archived = false;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'Đề thi không tồn tại hoặc chưa được xuất bản.' USING ERRCODE = 'P0002';
  END IF;

  -- Khóa mức user+exam chống tạo 2 lượt song song khi mở 2 tab
  PERFORM pg_advisory_xact_lock(hashtext(v_uid::text || ':' || p_exam_id::text));

  -- Nếu có lượt đang làm dở và còn hạn -> trả về lượt đó
  SELECT ea.id
  INTO v_existing_id
  FROM public.exam_attempts ea
  WHERE ea.user_id = v_uid
    AND ea.exam_id = p_exam_id
    AND ea.status = 'in_progress'
    AND now() <= ea.started_at + make_interval(mins => v_exam.duration_minutes) + interval '30 seconds'
  ORDER BY ea.started_at DESC
  LIMIT 1;

  IF v_existing_id IS NOT NULL THEN
    RETURN v_existing_id;
  END IF;

  SELECT COALESCE(MAX(ea.attempt_number), 0) + 1
  INTO v_next_num
  FROM public.exam_attempts ea
  WHERE ea.user_id = v_uid AND ea.exam_id = p_exam_id;

  INSERT INTO public.exam_attempts (exam_id, user_id, attempt_number, chosen_track, status)
  VALUES (p_exam_id, v_uid, v_next_num, p_chosen_track, 'in_progress')
  RETURNING id INTO v_attempt_id;

  RETURN v_attempt_id;
END;
$$;

-- 2.6 Lưu nháp đáp án thi (cách duy nhất để ghi exam_attempt_answers)
CREATE OR REPLACE FUNCTION public.save_exam_answer(
  p_attempt_id uuid,
  p_question_id uuid,
  p_selected_answer jsonb
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_uid uuid := auth.uid();
  v_attempt record;
  v_eq record;
  v_allowed_section public.exam_section;
BEGIN
  PERFORM private.assert_can_use();

  SELECT ea.id, ea.exam_id, ea.user_id, ea.chosen_track, ea.status, ea.started_at, e.duration_minutes
  INTO v_attempt
  FROM public.exam_attempts ea
  JOIN public.exams e ON e.id = ea.exam_id
  WHERE ea.id = p_attempt_id;

  IF NOT FOUND OR v_attempt.user_id <> v_uid THEN
    RAISE EXCEPTION 'Không tìm thấy lượt làm bài hợp lệ.' USING ERRCODE = '42501';
  END IF;

  IF v_attempt.status <> 'in_progress' THEN
    RAISE EXCEPTION 'Lượt thi đã kết thúc, không thể chỉnh sửa đáp án.' USING ERRCODE = '22023';
  END IF;

  IF now() > v_attempt.started_at + make_interval(mins => v_attempt.duration_minutes) + interval '30 seconds' THEN
    RAISE EXCEPTION 'Đã hết thời gian làm bài.' USING ERRCODE = '22023';
  END IF;

  v_allowed_section := CASE v_attempt.chosen_track
    WHEN 'cs' THEN 'part2_cs'::public.exam_section
    ELSE 'part2_ict'::public.exam_section
  END;

  SELECT eq.section, q.question_type
  INTO v_eq
  FROM public.exam_questions eq
  JOIN public.questions q ON q.id = eq.question_id
  WHERE eq.exam_id = v_attempt.exam_id
    AND eq.question_id = p_question_id
    AND eq.section IN ('part1_mcq', 'part2_common', v_allowed_section);

  IF NOT FOUND THEN
    RAISE EXCEPTION 'Câu hỏi không thuộc phần thi bạn đã chọn.' USING ERRCODE = '22023';
  END IF;

  IF p_selected_answer IS NOT NULL THEN
    IF v_eq.question_type = 'mcq' AND NOT (p_selected_answer ? 'answer') THEN
      RAISE EXCEPTION 'Định dạng đáp án trắc nghiệm không hợp lệ.' USING ERRCODE = '22023';
    END IF;
    IF v_eq.question_type = 'true_false_group' AND jsonb_typeof(p_selected_answer) <> 'object' THEN
      RAISE EXCEPTION 'Định dạng đáp án Đúng/Sai không hợp lệ.' USING ERRCODE = '22023';
    END IF;
  END IF;

  INSERT INTO public.exam_attempt_answers (attempt_id, question_id, selected_answer, updated_at)
  VALUES (p_attempt_id, p_question_id, p_selected_answer, now())
  ON CONFLICT (attempt_id, question_id)
  DO UPDATE SET
    selected_answer = EXCLUDED.selected_answer,
    updated_at = now();

  RETURN jsonb_build_object('saved', true, 'updated_at', now());
END;
$$;

-- 2.7 Nộp bài thi & chấm điểm chuẩn Bộ GD&ĐT tại máy chủ
CREATE OR REPLACE FUNCTION public.submit_exam_attempt(p_attempt_id uuid)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_uid uuid := auth.uid();
  v_attempt record;
  v_allowed_section public.exam_section;
  v_q record;
  v_selected jsonb;
  v_is_correct boolean;
  v_ratio numeric(4,2);
  v_awarded numeric(4,2);
  v_total_score numeric(4,2) := 0;
  v_correct_count integer := 0;
  v_time_spent integer;
  v_status public.attempt_status;
  v_xp_earned integer := 0;
BEGIN
  PERFORM private.assert_can_use();

  SELECT ea.*, e.duration_minutes
  INTO v_attempt
  FROM public.exam_attempts ea
  JOIN public.exams e ON e.id = ea.exam_id
  WHERE ea.id = p_attempt_id
  FOR UPDATE OF ea;

  IF NOT FOUND OR v_attempt.user_id <> v_uid THEN
    RAISE EXCEPTION 'Không tìm thấy lượt làm bài hợp lệ.' USING ERRCODE = '42501';
  END IF;

  IF v_attempt.status <> 'in_progress' THEN
    RETURN jsonb_build_object(
      'attempt_id', v_attempt.id,
      'status', v_attempt.status,
      'score', v_attempt.score,
      'correct_count', v_attempt.correct_count,
      'xp_earned', v_attempt.xp_earned
    );
  END IF;

  v_allowed_section := CASE v_attempt.chosen_track
    WHEN 'cs' THEN 'part2_cs'::public.exam_section
    ELSE 'part2_ict'::public.exam_section
  END;

  FOR v_q IN
    SELECT eq.question_id, eq.points, q.question_type, qk.correct_answer
    FROM public.exam_questions eq
    JOIN public.questions q ON q.id = eq.question_id
    JOIN public.question_keys qk ON qk.question_id = eq.question_id
    WHERE eq.exam_id = v_attempt.exam_id
      AND eq.section IN ('part1_mcq', 'part2_common', v_allowed_section)
  LOOP
    SELECT eaa.selected_answer
    INTO v_selected
    FROM public.exam_attempt_answers eaa
    WHERE eaa.attempt_id = p_attempt_id AND eaa.question_id = v_q.question_id;

    SELECT s.is_correct, s.score_ratio
    INTO v_is_correct, v_ratio
    FROM private.score_question(v_q.question_type, v_selected, v_q.correct_answer) s;

    v_awarded := round(v_q.points * v_ratio, 2);
    v_total_score := v_total_score + v_awarded;
    IF v_is_correct THEN
      v_correct_count := v_correct_count + 1;
    END IF;

    INSERT INTO public.exam_attempt_answers (attempt_id, question_id, selected_answer, is_correct, score_awarded, updated_at)
    VALUES (p_attempt_id, v_q.question_id, v_selected, v_is_correct, v_awarded, now())
    ON CONFLICT (attempt_id, question_id)
    DO UPDATE SET
      is_correct = EXCLUDED.is_correct,
      score_awarded = EXCLUDED.score_awarded,
      updated_at = now();
  END LOOP;

  v_time_spent := LEAST(
    v_attempt.duration_minutes * 60,
    GREATEST(0, floor(extract(epoch FROM (now() - v_attempt.started_at)))::integer)
  );

  v_status := CASE
    WHEN now() > v_attempt.started_at + make_interval(mins => v_attempt.duration_minutes) + interval '30 seconds'
    THEN 'expired'::public.attempt_status
    ELSE 'submitted'::public.attempt_status
  END;

  -- XP & huy hiệu điểm đề thi CHỈ áp dụng cho lượt attempt_number = 1
  IF v_attempt.attempt_number = 1 THEN
    v_xp_earned := 40
      + CASE WHEN v_total_score >= 9.00 THEN 40 WHEN v_total_score >= 8.00 THEN 20 ELSE 0 END;
  END IF;

  UPDATE public.exam_attempts
  SET
    status = v_status,
    submitted_at = now(),
    time_spent_sec = v_time_spent,
    score = v_total_score,
    correct_count = v_correct_count,
    xp_earned = v_xp_earned
  WHERE id = p_attempt_id;

  PERFORM private.touch_streak(v_uid);
  IF v_xp_earned > 0 THEN
    PERFORM private.award_xp(v_uid, 'exam', p_attempt_id, v_xp_earned);
  END IF;
  PERFORM private.bump_mission(v_uid, 'submit_exam', 1);
  PERFORM private.check_badges(v_uid, (v_attempt.attempt_number = 1));
  PERFORM private.sync_assignment_submission(v_uid, 'exam', v_attempt.exam_id, v_total_score);

  RETURN jsonb_build_object(
    'attempt_id', p_attempt_id,
    'status', v_status,
    'score', v_total_score,
    'correct_count', v_correct_count,
    'time_spent_sec', v_time_spent,
    'xp_earned', v_xp_earned
  );
END;
$$;

-- 2.8 Xem lại bài thi đã nộp (chỉ khi status IN ('submitted', 'expired'))
CREATE OR REPLACE FUNCTION public.get_exam_attempt_review(p_attempt_id uuid)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_uid uuid := auth.uid();
  v_attempt record;
  v_allowed_section public.exam_section;
  v_items jsonb;
BEGIN
  PERFORM private.assert_can_use();

  SELECT ea.*, e.title AS exam_title, e.total_score
  INTO v_attempt
  FROM public.exam_attempts ea
  JOIN public.exams e ON e.id = ea.exam_id
  WHERE ea.id = p_attempt_id;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'Không tìm thấy lượt làm bài.' USING ERRCODE = 'P0002';
  END IF;

  IF v_attempt.user_id <> v_uid AND NOT public.is_teacher_or_admin() THEN
    RAISE EXCEPTION 'Bạn không có quyền xem lượt làm bài này.' USING ERRCODE = '42501';
  END IF;

  IF v_attempt.status NOT IN ('submitted', 'expired') THEN
    RAISE EXCEPTION 'Chỉ có thể xem đáp án sau khi đã nộp bài.' USING ERRCODE = '42501';
  END IF;

  v_allowed_section := CASE v_attempt.chosen_track
    WHEN 'cs' THEN 'part2_cs'::public.exam_section
    ELSE 'part2_ict'::public.exam_section
  END;

  SELECT COALESCE(jsonb_agg(row_data ORDER BY section_order, order_index), '[]'::jsonb)
  INTO v_items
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
        'cognitive_level', q.cognitive_level,
        'topic_id', q.topic_id,
        'content_md', q.content_md,
        'options', q.options,
        'selected_answer', eaa.selected_answer,
        'correct_answer', qk.correct_answer,
        'explanation_md', qk.explanation_md,
        'is_correct', COALESCE(eaa.is_correct, false),
        'score_awarded', COALESCE(eaa.score_awarded, 0)
      ) AS row_data
    FROM public.exam_questions eq
    JOIN public.questions q ON q.id = eq.question_id
    JOIN public.question_keys qk ON qk.question_id = eq.question_id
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
      'attempt_number', v_attempt.attempt_number,
      'chosen_track', v_attempt.chosen_track,
      'status', v_attempt.status,
      'score', v_attempt.score,
      'total_score', v_attempt.total_score,
      'correct_count', v_attempt.correct_count,
      'time_spent_sec', v_attempt.time_spent_sec,
      'xp_earned', v_attempt.xp_earned,
      'started_at', v_attempt.started_at,
      'submitted_at', v_attempt.submitted_at
    ),
    'questions', v_items
  );
END;
$$;

-- 2.9 Bảng xếp hạng (chỉ trả dữ liệu tối thiểu, KHÔNG trả email; lọc tùy chọn theo class_name)
CREATE OR REPLACE FUNCTION public.get_leaderboard(
  p_scope text DEFAULT 'all_school',
  p_period text DEFAULT 'weekly',
  p_class_name text DEFAULT NULL,
  p_limit integer DEFAULT 50
)
RETURNS TABLE (
  rank bigint,
  display_name text,
  avatar_url text,
  class_name text,
  level integer,
  xp integer,
  period_xp bigint,
  is_current_user boolean
)
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_uid uuid := auth.uid();
  v_limit integer := LEAST(100, GREATEST(1, COALESCE(p_limit, 50)));
  v_week_start timestamptz := private.week_start_vn();
  v_target_class text := NULLIF(trim(COALESCE(p_class_name, '')), '');
BEGIN
  PERFORM private.assert_can_use();

  IF p_scope = 'my_class' AND v_target_class IS NULL THEN
    SELECT NULLIF(trim(p.class_name), '') INTO v_target_class
    FROM public.profiles p
    WHERE p.id = v_uid;
  END IF;

  RETURN QUERY
  WITH base_students AS (
    SELECT
      p.id,
      p.display_name,
      p.avatar_url,
      p.class_name,
      p.level,
      p.xp,
      CASE
        WHEN p_period = 'weekly' THEN COALESCE((
          SELECT SUM(xl.amount)::bigint
          FROM public.xp_logs xl
          WHERE xl.user_id = p.id AND xl.created_at >= v_week_start
        ), 0::bigint)
        ELSE p.xp::bigint
      END AS computed_xp
    FROM public.profiles p
    WHERE p.role = 'student'
      AND p.is_active = true
      AND (
        p_scope <> 'my_class'
        OR v_target_class IS NULL
        OR (p.class_name IS NOT NULL AND lower(trim(p.class_name)) = lower(v_target_class))
      )
  )
  SELECT
    DENSE_RANK() OVER (ORDER BY bs.computed_xp DESC, bs.xp DESC) AS rank,
    bs.display_name,
    bs.avatar_url,
    bs.class_name,
    bs.level,
    bs.xp,
    bs.computed_xp AS period_xp,
    (bs.id = v_uid) AS is_current_user
  FROM base_students bs
  ORDER BY bs.computed_xp DESC, bs.xp DESC, bs.display_name ASC
  LIMIT v_limit;
END;
$$;

-- 2.10 Đổi vai trò người dùng (CHỈ admin + ghi audit_logs)
CREATE OR REPLACE FUNCTION public.admin_set_user_role(
  p_target_user_id uuid,
  p_new_role public.user_role
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_uid uuid := auth.uid();
  v_old_role public.user_role;
BEGIN
  PERFORM private.assert_can_use();

  IF NOT public.is_admin() THEN
    RAISE EXCEPTION 'Chỉ quản trị viên mới có quyền phân quyền tài khoản.' USING ERRCODE = '42501';
  END IF;

  IF p_target_user_id = v_uid AND p_new_role <> 'admin' THEN
    RAISE EXCEPTION 'Không thể tự hạ quyền quản trị viên của chính mình.' USING ERRCODE = '22023';
  END IF;

  SELECT role INTO v_old_role
  FROM public.profiles
  WHERE id = p_target_user_id
  FOR UPDATE;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'Không tìm thấy tài khoản.' USING ERRCODE = 'P0002';
  END IF;

  UPDATE public.profiles
  SET role = p_new_role
  WHERE id = p_target_user_id;

  INSERT INTO public.audit_logs (actor_id, action, entity_type, entity_id, metadata)
  VALUES (
    v_uid,
    'role_changed',
    'profiles',
    p_target_user_id,
    jsonb_build_object('old_role', v_old_role, 'new_role', p_new_role)
  );

  RETURN jsonb_build_object('updated', true, 'old_role', v_old_role, 'new_role', p_new_role);
END;
$$;

-- Cấp quyền EXECUTE tường minh cho authenticated, thu hồi khỏi PUBLIC & anon
REVOKE EXECUTE ON FUNCTION public.ensure_daily_missions() FROM PUBLIC, anon;
REVOKE EXECUTE ON FUNCTION public.claim_daily_mission(uuid) FROM PUBLIC, anon;
REVOKE EXECUTE ON FUNCTION public.complete_lesson(uuid) FROM PUBLIC, anon;
REVOKE EXECUTE ON FUNCTION public.submit_practice_answer(uuid, jsonb, integer) FROM PUBLIC, anon;
REVOKE EXECUTE ON FUNCTION public.start_exam_attempt(uuid, public.study_track) FROM PUBLIC, anon;
REVOKE EXECUTE ON FUNCTION public.save_exam_answer(uuid, uuid, jsonb) FROM PUBLIC, anon;
REVOKE EXECUTE ON FUNCTION public.submit_exam_attempt(uuid) FROM PUBLIC, anon;
REVOKE EXECUTE ON FUNCTION public.get_exam_attempt_review(uuid) FROM PUBLIC, anon;
REVOKE EXECUTE ON FUNCTION public.get_leaderboard(text, text, text, integer) FROM PUBLIC, anon;
REVOKE EXECUTE ON FUNCTION public.admin_set_user_role(uuid, public.user_role) FROM PUBLIC, anon;

GRANT EXECUTE ON FUNCTION public.ensure_daily_missions() TO authenticated;
GRANT EXECUTE ON FUNCTION public.claim_daily_mission(uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.complete_lesson(uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.submit_practice_answer(uuid, jsonb, integer) TO authenticated;
GRANT EXECUTE ON FUNCTION public.start_exam_attempt(uuid, public.study_track) TO authenticated;
GRANT EXECUTE ON FUNCTION public.save_exam_answer(uuid, uuid, jsonb) TO authenticated;
GRANT EXECUTE ON FUNCTION public.submit_exam_attempt(uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_exam_attempt_review(uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_leaderboard(text, text, text, integer) TO authenticated;
GRANT EXECUTE ON FUNCTION public.admin_set_user_role(uuid, public.user_role) TO authenticated;
