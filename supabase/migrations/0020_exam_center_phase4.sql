-- ============================================================================
-- 0020_exam_center_phase4.sql
-- Giai đoạn 4 — Khu vực "Chinh phục đề thi"
--   1) Chấm bài thi dùng chung (private.grade_exam_attempt) + tự chấm lượt quá giờ
--      mà học sinh chưa nộp (đóng máy, mất mạng) để không treo lượt "đang làm".
--   2) save_exam_answer kiểm tra chặt định dạng đáp án.
--   3) RPC học sinh: get_exam_catalog (danh sách đề + trạng thái của em),
--      get_my_exam_history (lịch sử làm đề).
--   4) RPC giáo viên: teacher_import_exam_questions (tải đề từ Excel/CSV),
--      teacher_assign_exam (giao đề cho lớp hoặc từng học sinh),
--      get_exam_student_results (theo dõi kết quả từng học sinh).
--   5) publish_exam: đề "chính thức"/"tham khảo" phải ghi nguồn Bộ GD&ĐT.
--   6) Chỉ khóa luyện tập với câu thuộc đề giáo viên biên soạn (topic_test).
--   7) Nạp 4 đề thi chính thức TN THPT đã có đủ câu hỏi và nguồn (2025: mã 0504,
--      0505; 2026: mã 0505; 2026 lần 2: mã 0501).
-- Không thay đổi bảng/cột. Chạy lại nhiều lần an toàn.
-- ============================================================================

-- 1) Chấm một lượt thi (nội bộ) ----------------------------------------------
CREATE OR REPLACE FUNCTION private.grade_exam_attempt(p_attempt_id uuid)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_attempt record;
  v_allowed_section public.exam_section;
  v_q record;
  v_selected jsonb;
  v_is_correct boolean;
  v_ratio numeric(4,2);
  v_awarded numeric(4,2);
  v_total_score numeric(5,2) := 0;
  v_correct_count integer := 0;
  v_time_spent integer;
  v_status public.attempt_status;
  v_xp_earned integer := 0;
BEGIN
  SELECT ea.*, e.duration_minutes
  INTO v_attempt
  FROM public.exam_attempts ea
  JOIN public.exams e ON e.id = ea.exam_id
  WHERE ea.id = p_attempt_id
  FOR UPDATE OF ea;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'Không tìm thấy lượt làm bài.' USING ERRCODE = 'P0002';
  END IF;

  IF v_attempt.status <> 'in_progress' THEN
    RETURN jsonb_build_object(
      'attempt_id', v_attempt.id,
      'status', v_attempt.status,
      'score', v_attempt.score,
      'correct_count', v_attempt.correct_count,
      'time_spent_sec', v_attempt.time_spent_sec,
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
    v_selected := NULL;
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

  v_total_score := LEAST(v_total_score, 99.99);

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

  PERFORM private.touch_streak(v_attempt.user_id);
  IF v_xp_earned > 0 THEN
    PERFORM private.award_xp(v_attempt.user_id, 'exam', p_attempt_id, v_xp_earned);
  END IF;
  PERFORM private.bump_mission(v_attempt.user_id, 'submit_exam', 1);
  PERFORM private.check_badges(v_attempt.user_id, (v_attempt.attempt_number = 1));
  PERFORM private.sync_assignment_submission(v_attempt.user_id, 'exam', v_attempt.exam_id, v_total_score);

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

REVOKE ALL ON FUNCTION private.grade_exam_attempt(uuid) FROM PUBLIC;

-- Tự chấm các lượt đã quá giờ mà chưa nộp (dùng saved answers đã lưu)
CREATE OR REPLACE FUNCTION private.finalize_expired_attempts(p_user_id uuid, p_exam_id uuid DEFAULT NULL)
RETURNS integer
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_id uuid;
  v_count integer := 0;
BEGIN
  FOR v_id IN
    SELECT ea.id
    FROM public.exam_attempts ea
    JOIN public.exams e ON e.id = ea.exam_id
    WHERE ea.user_id = p_user_id
      AND ea.status = 'in_progress'
      AND (p_exam_id IS NULL OR ea.exam_id = p_exam_id)
      AND now() > ea.started_at + make_interval(mins => e.duration_minutes) + interval '30 seconds'
  LOOP
    PERFORM private.grade_exam_attempt(v_id);
    v_count := v_count + 1;
  END LOOP;
  RETURN v_count;
END;
$$;

REVOKE ALL ON FUNCTION private.finalize_expired_attempts(uuid, uuid) FROM PUBLIC;

-- Câu thuộc đề giáo viên biên soạn (topic_test) đang mở mà học sinh chưa nộp
-- → chưa được luyện tập/xem đáp án. Đề chính thức, tham khảo, thi thử Sở là đề
-- công khai nên vẫn luyện tập được ngoài giờ thi.
CREATE OR REPLACE FUNCTION private.is_question_locked_for_user(p_question_id uuid, p_uid uuid)
RETURNS boolean
LANGUAGE sql
STABLE
SET search_path = public
AS $$
  SELECT
    EXISTS (
      SELECT 1
      FROM public.exam_questions eq
      JOIN public.exam_attempts ea ON ea.exam_id = eq.exam_id
      JOIN public.exams e ON e.id = ea.exam_id
      WHERE eq.question_id = p_question_id
        AND ea.user_id = p_uid
        AND ea.status = 'in_progress'
        AND now() <= ea.started_at + make_interval(mins => e.duration_minutes) + interval '30 seconds'
    )
    OR
    EXISTS (
      SELECT 1
      FROM public.exam_questions eq
      JOIN public.exams e ON e.id = eq.exam_id
      WHERE eq.question_id = p_question_id
        AND e.exam_type = 'topic_test'
        AND e.is_published = true
        AND e.is_archived = false
        AND NOT EXISTS (
          SELECT 1 FROM public.exam_attempts ea
          WHERE ea.exam_id = e.id
            AND ea.user_id = p_uid
            AND ea.status IN ('submitted', 'expired')
        )
    );
$$;

-- 2) Bắt đầu lượt thi ------------------------------------------------------------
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

  IF p_chosen_track IS NULL THEN
    RAISE EXCEPTION 'Hãy chọn định hướng Phần II (Khoa học máy tính hoặc Tin học ứng dụng).' USING ERRCODE = '22023';
  END IF;

  -- Khóa mức user+exam chống tạo 2 lượt song song khi mở 2 tab
  PERFORM pg_advisory_xact_lock(hashtext(v_uid::text || ':' || p_exam_id::text));

  -- Lượt cũ quá giờ chưa nộp → chấm luôn bằng đáp án đã lưu
  PERFORM private.finalize_expired_attempts(v_uid, p_exam_id);

  SELECT ea.id
  INTO v_existing_id
  FROM public.exam_attempts ea
  WHERE ea.user_id = v_uid
    AND ea.exam_id = p_exam_id
    AND ea.status = 'in_progress'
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

-- 3) Lưu nháp đáp án (kiểm tra định dạng chặt) --------------------------------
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
  v_key text;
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
    IF jsonb_typeof(p_selected_answer) <> 'object' THEN
      RAISE EXCEPTION 'Định dạng đáp án không hợp lệ.' USING ERRCODE = '22023';
    END IF;
    IF v_eq.question_type = 'mcq' THEN
      IF COALESCE(p_selected_answer ->> 'answer', '') NOT IN ('A', 'B', 'C', 'D') THEN
        RAISE EXCEPTION 'Đáp án trắc nghiệm phải là A, B, C hoặc D.' USING ERRCODE = '22023';
      END IF;
    ELSE
      FOR v_key IN SELECT jsonb_object_keys(p_selected_answer) LOOP
        IF v_key NOT IN ('a', 'b', 'c', 'd')
           OR jsonb_typeof(p_selected_answer -> v_key) <> 'boolean' THEN
          RAISE EXCEPTION 'Đáp án Đúng/Sai chỉ gồm các ý a, b, c, d với giá trị Đúng hoặc Sai.' USING ERRCODE = '22023';
        END IF;
      END LOOP;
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

-- 4) Nộp bài ---------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.submit_exam_attempt(p_attempt_id uuid)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_uid uuid := auth.uid();
  v_owner uuid;
BEGIN
  PERFORM private.assert_can_use();

  SELECT ea.user_id INTO v_owner FROM public.exam_attempts ea WHERE ea.id = p_attempt_id;
  IF NOT FOUND OR v_owner <> v_uid THEN
    RAISE EXCEPTION 'Không tìm thấy lượt làm bài hợp lệ.' USING ERRCODE = '42501';
  END IF;

  RETURN private.grade_exam_attempt(p_attempt_id);
END;
$$;

-- 5) Danh sách đề cho học sinh ----------------------------------------------------
CREATE OR REPLACE FUNCTION public.get_exam_catalog()
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_uid uuid := auth.uid();
  v_class text;
  v_result jsonb;
BEGIN
  PERFORM private.assert_can_use();
  PERFORM private.finalize_expired_attempts(v_uid, NULL);

  SELECT NULLIF(trim(class_name), '') INTO v_class FROM public.profiles WHERE id = v_uid;

  SELECT COALESCE(jsonb_agg(row_data ORDER BY type_order, exam_year DESC NULLS LAST, title), '[]'::jsonb)
  INTO v_result
  FROM (
    SELECT
      CASE e.exam_type WHEN 'official' THEN 1 WHEN 'sample' THEN 2 WHEN 'mock' THEN 3 ELSE 4 END AS type_order,
      e.exam_year,
      e.title,
      jsonb_build_object(
        'id', e.id,
        'slug', e.slug,
        'title', e.title,
        'description', e.description,
        'exam_type', e.exam_type,
        'exam_year', e.exam_year,
        'source', e.source,
        'duration_minutes', e.duration_minutes,
        'total_score', e.total_score,
        'part1_count', (SELECT count(*) FROM public.exam_questions eq WHERE eq.exam_id = e.id AND eq.section = 'part1_mcq'),
        'part2_common_count', (SELECT count(*) FROM public.exam_questions eq WHERE eq.exam_id = e.id AND eq.section = 'part2_common'),
        'part2_cs_count', (SELECT count(*) FROM public.exam_questions eq WHERE eq.exam_id = e.id AND eq.section = 'part2_cs'),
        'part2_ict_count', (SELECT count(*) FROM public.exam_questions eq WHERE eq.exam_id = e.id AND eq.section = 'part2_ict'),
        'my_attempt_count', (SELECT count(*) FROM public.exam_attempts ea WHERE ea.exam_id = e.id AND ea.user_id = v_uid AND ea.status IN ('submitted', 'expired')),
        'my_best_score', (SELECT max(ea.score) FROM public.exam_attempts ea WHERE ea.exam_id = e.id AND ea.user_id = v_uid AND ea.status IN ('submitted', 'expired')),
        'my_last_attempt_id', (
          SELECT ea.id FROM public.exam_attempts ea
          WHERE ea.exam_id = e.id AND ea.user_id = v_uid AND ea.status IN ('submitted', 'expired')
          ORDER BY ea.submitted_at DESC NULLS LAST LIMIT 1
        ),
        'in_progress_attempt_id', (
          SELECT ea.id FROM public.exam_attempts ea
          WHERE ea.exam_id = e.id AND ea.user_id = v_uid AND ea.status = 'in_progress'
          ORDER BY ea.started_at DESC LIMIT 1
        ),
        'assignment', (
          SELECT jsonb_build_object('id', a.id, 'title', a.title, 'due_at', a.due_at,
                                    'status', COALESCE(s.status::text, 'pending'))
          FROM public.assignments a
          LEFT JOIN public.assignment_submissions s ON s.assignment_id = a.id AND s.student_id = v_uid
          WHERE a.is_published = true
            AND a.assignment_type = 'exam'
            AND a.target_id = e.id
            AND (
              (a.target_class_name IS NULL)
              OR (v_class IS NOT NULL AND lower(trim(a.target_class_name)) = lower(v_class))
              OR s.id IS NOT NULL
            )
          ORDER BY a.due_at NULLS LAST, a.created_at DESC
          LIMIT 1
        )
      ) AS row_data
    FROM public.exams e
    WHERE e.is_published = true AND e.is_archived = false
  ) sub;

  RETURN v_result;
END;
$$;

-- 6) Lịch sử làm đề của học sinh -------------------------------------------------
CREATE OR REPLACE FUNCTION public.get_my_exam_history(p_limit integer DEFAULT 100)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_uid uuid := auth.uid();
  v_result jsonb;
BEGIN
  PERFORM private.assert_can_use();
  PERFORM private.finalize_expired_attempts(v_uid, NULL);

  SELECT COALESCE(jsonb_agg(row_data ORDER BY started_at DESC), '[]'::jsonb)
  INTO v_result
  FROM (
    SELECT ea.started_at,
      jsonb_build_object(
        'attempt_id', ea.id,
        'exam_id', e.id,
        'exam_title', e.title,
        'exam_type', e.exam_type,
        'attempt_number', ea.attempt_number,
        'chosen_track', ea.chosen_track,
        'status', ea.status,
        'score', ea.score,
        'total_score', e.total_score,
        'correct_count', ea.correct_count,
        'time_spent_sec', ea.time_spent_sec,
        'xp_earned', ea.xp_earned,
        'started_at', ea.started_at,
        'submitted_at', ea.submitted_at
      ) AS row_data
    FROM public.exam_attempts ea
    JOIN public.exams e ON e.id = ea.exam_id
    WHERE ea.user_id = v_uid
    ORDER BY ea.started_at DESC
    LIMIT LEAST(500, GREATEST(1, COALESCE(p_limit, 100)))
  ) sub;

  RETURN v_result;
END;
$$;

-- 7) Giáo viên tải câu hỏi của đề từ Excel/CSV -----------------------------------
-- p_rows: tối đa 60 phần tử { row, section, order_index, points, topic_code,
--   lesson_slug?, cognitive_level, content_md, options, correct_answer, explanation_md }
-- Loại câu và định hướng (track) suy ra từ phần thi.
CREATE OR REPLACE FUNCTION public.teacher_import_exam_questions(p_exam_id uuid, p_rows jsonb)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_uid uuid := auth.uid();
  v_exam record;
  v_item jsonb;
  v_row integer;
  v_section public.exam_section;
  v_type public.question_type;
  v_track public.topic_track;
  v_level public.cognitive_level;
  v_topic_id uuid;
  v_lesson_id uuid;
  v_order integer;
  v_points numeric(4,2);
  v_id uuid;
  v_results jsonb := '[]'::jsonb;
  v_msg text;
BEGIN
  PERFORM private.assert_can_use();

  IF NOT public.is_teacher_or_admin() THEN
    RAISE EXCEPTION 'Chỉ giáo viên hoặc quản trị viên mới được tải đề.' USING ERRCODE = '42501';
  END IF;

  SELECT * INTO v_exam FROM public.exams WHERE id = p_exam_id;
  IF NOT FOUND THEN
    RAISE EXCEPTION 'Không tìm thấy đề thi.' USING ERRCODE = 'P0002';
  END IF;
  IF v_exam.is_published THEN
    RAISE EXCEPTION 'Hãy gỡ xuất bản đề trước khi thêm câu hỏi.' USING ERRCODE = '22023';
  END IF;
  IF EXISTS (SELECT 1 FROM public.exam_attempts ea WHERE ea.exam_id = p_exam_id) THEN
    RAISE EXCEPTION 'Đề đã có học sinh làm nên không thể thay đổi câu hỏi.' USING ERRCODE = '22023';
  END IF;

  IF p_rows IS NULL OR jsonb_typeof(p_rows) <> 'array' OR jsonb_array_length(p_rows) > 60 THEN
    RAISE EXCEPTION 'Dữ liệu tải lên không hợp lệ (tối đa 60 câu mỗi đề).' USING ERRCODE = '22023';
  END IF;

  FOR v_item IN SELECT * FROM jsonb_array_elements(p_rows) LOOP
    v_row := COALESCE((v_item ->> 'row')::integer, 0);
    BEGIN
      IF COALESCE(v_item ->> 'section', '') NOT IN ('part1_mcq', 'part2_common', 'part2_cs', 'part2_ict') THEN
        RAISE EXCEPTION 'Phần thi không hợp lệ.' USING ERRCODE = '22023';
      END IF;
      v_section := (v_item ->> 'section')::public.exam_section;
      v_type := CASE WHEN v_section = 'part1_mcq' THEN 'mcq' ELSE 'true_false_group' END::public.question_type;
      v_track := CASE v_section WHEN 'part2_cs' THEN 'cs' WHEN 'part2_ict' THEN 'ict' ELSE 'common' END::public.topic_track;

      IF COALESCE(v_item ->> 'cognitive_level', '') NOT IN ('biet', 'hieu', 'van_dung') THEN
        RAISE EXCEPTION 'Mức độ nhận thức không hợp lệ.' USING ERRCODE = '22023';
      END IF;
      v_level := (v_item ->> 'cognitive_level')::public.cognitive_level;

      v_order := (v_item ->> 'order_index')::integer;
      IF v_order IS NULL OR v_order < 1 THEN
        RAISE EXCEPTION 'Số thứ tự câu phải từ 1 trở lên.' USING ERRCODE = '22023';
      END IF;
      v_points := COALESCE((v_item ->> 'points')::numeric, CASE WHEN v_section = 'part1_mcq' THEN 0.25 ELSE 1.00 END);
      IF v_points <= 0 OR v_points > 10 THEN
        RAISE EXCEPTION 'Điểm của câu không hợp lệ.' USING ERRCODE = '22023';
      END IF;

      SELECT t.id INTO v_topic_id FROM public.topics t
      WHERE upper(t.code) = upper(btrim(COALESCE(v_item ->> 'topic_code', '')));
      IF NOT FOUND THEN
        RAISE EXCEPTION 'Không tìm thấy chủ đề "%".', v_item ->> 'topic_code' USING ERRCODE = '22023';
      END IF;

      v_lesson_id := NULL;
      IF COALESCE(btrim(v_item ->> 'lesson_slug'), '') <> '' THEN
        SELECT l.id INTO v_lesson_id FROM public.lessons l
        WHERE l.slug = btrim(v_item ->> 'lesson_slug') AND l.topic_id = v_topic_id;
        IF NOT FOUND THEN
          RAISE EXCEPTION 'Bài học "%" không thuộc chủ đề đã chọn.', v_item ->> 'lesson_slug' USING ERRCODE = '22023';
        END IF;
      END IF;

      PERFORM private.validate_question_payload(v_type, v_item ->> 'content_md', v_item -> 'options', v_item -> 'correct_answer');

      INSERT INTO public.questions (
        topic_id, lesson_id, question_type, cognitive_level, track,
        content_md, options, is_lesson_check, is_published, is_archived, created_by
      )
      VALUES (
        v_topic_id, v_lesson_id, v_type, v_level, v_track,
        btrim(v_item ->> 'content_md'), v_item -> 'options', false, true, false, v_uid
      )
      RETURNING id INTO v_id;

      INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
      VALUES (v_id, v_item -> 'correct_answer', COALESCE(btrim(v_item ->> 'explanation_md'), ''));

      INSERT INTO public.exam_questions (exam_id, question_id, section, order_index, points)
      VALUES (p_exam_id, v_id, v_section, v_order, v_points);

      v_results := v_results || jsonb_build_object('row', v_row, 'ok', true, 'id', v_id);
    EXCEPTION WHEN OTHERS THEN
      GET STACKED DIAGNOSTICS v_msg = MESSAGE_TEXT;
      IF v_msg LIKE '%exam_questions_exam_id_section_order_index_key%' THEN
        v_msg := 'Trùng số thứ tự câu trong cùng phần thi.';
      END IF;
      v_results := v_results || jsonb_build_object('row', v_row, 'ok', false, 'message', v_msg);
    END;
  END LOOP;

  RETURN v_results;
END;
$$;

-- 8) Giao đề cho lớp hoặc từng học sinh -------------------------------------------
-- Giao từng học sinh: target_class_name = '__CA_NHAN__' (không trùng tên lớp nào)
-- và tạo sẵn dòng assignment_submissions cho các học sinh được chọn.
CREATE OR REPLACE FUNCTION public.teacher_assign_exam(
  p_exam_id uuid,
  p_title text,
  p_description text DEFAULT '',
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
BEGIN
  PERFORM private.assert_can_use();

  IF NOT public.is_teacher_or_admin() THEN
    RAISE EXCEPTION 'Chỉ giáo viên hoặc quản trị viên mới được giao đề.' USING ERRCODE = '42501';
  END IF;

  IF NOT EXISTS (SELECT 1 FROM public.exams e WHERE e.id = p_exam_id AND e.is_published = true AND e.is_archived = false) THEN
    RAISE EXCEPTION 'Chỉ giao được đề đã xuất bản.' USING ERRCODE = '22023';
  END IF;

  IF COALESCE(btrim(p_title), '') = '' THEN
    RAISE EXCEPTION 'Hãy nhập tên nhiệm vụ.' USING ERRCODE = '22023';
  END IF;

  IF p_due_at IS NOT NULL AND p_due_at < now() THEN
    RAISE EXCEPTION 'Hạn nộp phải sau thời điểm hiện tại.' USING ERRCODE = '22023';
  END IF;

  INSERT INTO public.assignments (target_class_name, teacher_id, title, description, assignment_type, target_id, target_count, due_at, is_published)
  VALUES (
    CASE WHEN v_individual THEN '__CA_NHAN__' ELSE v_class END,
    v_uid, btrim(p_title), COALESCE(p_description, ''), 'exam', p_exam_id, 1, p_due_at, true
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

  RETURN v_assignment_id;
END;
$$;

-- Ghi nhận hoàn thành nhiệm vụ: thêm trường hợp giao từng học sinh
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
        OR EXISTS (
          SELECT 1 FROM public.assignment_submissions s
          WHERE s.assignment_id = a.id AND s.student_id = p_user_id
        )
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
      score        = COALESCE(assignment_submissions.score, EXCLUDED.score),
      completed_at = COALESCE(assignment_submissions.completed_at, EXCLUDED.completed_at);
  END LOOP;
END;
$$;

-- Học sinh thấy được nhiệm vụ giao riêng cho mình
DROP POLICY IF EXISTS "assignments_select" ON public.assignments;
CREATE POLICY "assignments_select"
  ON public.assignments FOR SELECT TO authenticated
  USING (
    public.is_teacher_or_admin()
    OR (
      is_published = true
      AND (
        target_class_name IS NULL
        OR EXISTS (
          SELECT 1 FROM public.profiles p
          WHERE p.id = auth.uid()
            AND p.class_name IS NOT NULL
            AND lower(trim(p.class_name)) = lower(trim(assignments.target_class_name))
        )
        OR EXISTS (
          SELECT 1 FROM public.assignment_submissions s
          WHERE s.assignment_id = assignments.id
            AND s.student_id = auth.uid()
        )
      )
    )
  );

-- 9) Giáo viên theo dõi kết quả từng học sinh --------------------------------------
CREATE OR REPLACE FUNCTION public.get_exam_student_results(
  p_exam_id uuid,
  p_class_name text DEFAULT NULL
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_filter text := NULLIF(trim(COALESCE(p_class_name, '')), '');
  v_rows jsonb;
  v_summary jsonb;
BEGIN
  PERFORM private.assert_can_use();

  IF NOT public.is_teacher_or_admin() THEN
    RAISE EXCEPTION 'Chỉ giáo viên hoặc quản trị viên mới xem được kết quả.' USING ERRCODE = '42501';
  END IF;

  WITH students AS (
    SELECT p.id, p.full_name, p.username, p.class_name
    FROM public.profiles p
    WHERE p.role = 'student'
      AND p.is_active = true
      AND (v_filter IS NULL OR lower(trim(COALESCE(p.class_name, ''))) = lower(v_filter))
  ),
  assigned AS (
    SELECT DISTINCT ON (s.student_id) s.student_id, s.status, a.due_at
    FROM public.assignment_submissions s
    JOIN public.assignments a ON a.id = s.assignment_id
    WHERE a.assignment_type = 'exam' AND a.target_id = p_exam_id
    ORDER BY s.student_id, a.created_at DESC
  ),
  att AS (
    SELECT ea.user_id,
      count(*) FILTER (WHERE ea.status IN ('submitted', 'expired')) AS done_count,
      max(ea.score) FILTER (WHERE ea.status IN ('submitted', 'expired')) AS best_score,
      max(ea.score) FILTER (WHERE ea.attempt_number = 1 AND ea.status IN ('submitted', 'expired')) AS first_score,
      max(ea.submitted_at) AS last_submitted_at,
      bool_or(ea.status = 'in_progress') AS has_in_progress,
      (array_agg(ea.id ORDER BY ea.submitted_at DESC NULLS LAST) FILTER (WHERE ea.status IN ('submitted', 'expired')))[1] AS last_attempt_id
    FROM public.exam_attempts ea
    WHERE ea.exam_id = p_exam_id
    GROUP BY ea.user_id
  )
  SELECT COALESCE(jsonb_agg(jsonb_build_object(
      'student_id', st.id,
      'full_name', st.full_name,
      'username', st.username,
      'class_name', st.class_name,
      'assigned', ag.student_id IS NOT NULL,
      'assignment_status', ag.status,
      'due_at', ag.due_at,
      'done_count', COALESCE(att.done_count, 0),
      'first_score', att.first_score,
      'best_score', att.best_score,
      'last_submitted_at', att.last_submitted_at,
      'has_in_progress', COALESCE(att.has_in_progress, false),
      'last_attempt_id', att.last_attempt_id
    ) ORDER BY st.class_name NULLS LAST, st.full_name), '[]'::jsonb)
  INTO v_rows
  FROM students st
  LEFT JOIN assigned ag ON ag.student_id = st.id
  LEFT JOIN att ON att.user_id = st.id
  WHERE ag.student_id IS NOT NULL OR att.user_id IS NOT NULL;

  SELECT jsonb_build_object(
    'student_count', jsonb_array_length(v_rows),
    'done_count', (SELECT count(*) FROM jsonb_array_elements(v_rows) r WHERE (r ->> 'done_count')::int > 0),
    'avg_first_score', (SELECT round(avg((r ->> 'first_score')::numeric), 2) FROM jsonb_array_elements(v_rows) r WHERE r ->> 'first_score' IS NOT NULL)
  ) INTO v_summary;

  RETURN jsonb_build_object('summary', v_summary, 'students', v_rows);
END;
$$;

-- Quyền thực thi ----------------------------------------------------------------
REVOKE EXECUTE ON FUNCTION public.start_exam_attempt(uuid, public.study_track) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.start_exam_attempt(uuid, public.study_track) TO authenticated;
REVOKE EXECUTE ON FUNCTION public.save_exam_answer(uuid, uuid, jsonb) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.save_exam_answer(uuid, uuid, jsonb) TO authenticated;
REVOKE EXECUTE ON FUNCTION public.submit_exam_attempt(uuid) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.submit_exam_attempt(uuid) TO authenticated;
REVOKE EXECUTE ON FUNCTION public.get_exam_catalog() FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.get_exam_catalog() TO authenticated;
REVOKE EXECUTE ON FUNCTION public.get_my_exam_history(integer) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.get_my_exam_history(integer) TO authenticated;
REVOKE EXECUTE ON FUNCTION public.teacher_import_exam_questions(uuid, jsonb) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.teacher_import_exam_questions(uuid, jsonb) TO authenticated;
REVOKE EXECUTE ON FUNCTION public.teacher_assign_exam(uuid, text, text, timestamptz, text, uuid[]) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.teacher_assign_exam(uuid, text, text, timestamptz, text, uuid[]) TO authenticated;
REVOKE EXECUTE ON FUNCTION public.get_exam_student_results(uuid, text) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.get_exam_student_results(uuid, text) TO authenticated;

-- publish_exam: thêm kiểm tra nguồn đề (giữ nguyên các kiểm tra cấu trúc cũ)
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

  -- Không gắn nhãn đề chính thức/tham khảo khi không ghi nguồn Bộ GD&ĐT
  IF v_exam.exam_type IN ('official', 'sample')
     AND (v_exam.source !~* '(Bộ GD|Bộ Giáo dục)' OR v_exam.exam_year IS NULL) THEN
    v_errors := v_errors || jsonb_build_array(jsonb_build_object(
      'code', 'SOURCE_REQUIRED',
      'message', 'Đề thi chính thức hoặc đề tham khảo phải ghi rõ nguồn "Bộ GD&ĐT" và năm thi. Đề do giáo viên biên soạn hãy chọn loại "Đề giáo viên biên soạn".'
    ));
  END IF;
  IF v_exam.exam_type = 'mock' AND btrim(v_exam.source) IN ('', 'Trường THPT Trần Phú') THEN
    v_errors := v_errors || jsonb_build_array(jsonb_build_object(
      'code', 'SOURCE_REQUIRED',
      'message', 'Đề thi thử của Sở phải ghi rõ nguồn (ví dụ: Sở GD&ĐT Hà Nội).'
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

-- 10) Nạp 4 đề thi chính thức đã đủ 30 câu (24 Phần I + 2 chung + 2 KHMT + 2 THƯD) --
-- Nguồn: Bộ GD&ĐT. Đề 2026 mã 0504 chưa đủ câu Phần I nên chưa đưa vào.
DO $do$
DECLARE
  v_count integer;
BEGIN

  INSERT INTO public.exams (id, title, slug, description, exam_type, exam_year, source, duration_minutes, total_score, is_published, is_archived)
  VALUES ('a0250504-0000-4000-8000-000000002025', 'Đề thi chính thức TN THPT 2025 – Mã đề 0504', 'de-thi-chinh-thuc-tn-thpt-2025-ma-0504', 'Đề thi chính thức môn Tin học – Kì thi tốt nghiệp THPT năm 2025, mã đề 0504. Gồm Phần I (24 câu trắc nghiệm, 6 điểm), Phần II phần chung (2 câu Đúng/Sai, 2 điểm) và Phần II tự chọn Khoa học máy tính hoặc Tin học ứng dụng (2 câu, 2 điểm). Thời gian 50 phút.', 'official', 2025, 'Bộ GD&ĐT', 50, 10.00, false, false)
  ON CONFLICT (slug) DO NOTHING;

  IF NOT EXISTS (SELECT 1 FROM public.exam_questions WHERE exam_id = 'a0250504-0000-4000-8000-000000002025') THEN
    INSERT INTO public.exam_questions (exam_id, question_id, section, order_index, points)
    SELECT 'a0250504-0000-4000-8000-000000002025', v.qid, v.sec, v.ord, v.pts
    FROM (VALUES
      ('182beed4-9969-4ff4-ae6c-5946ba5fb972'::uuid, 'part1_mcq'::public.exam_section, 1, 0.25),
      ('47bf597b-56ea-41cc-aa8c-c6c100b255db'::uuid, 'part1_mcq'::public.exam_section, 2, 0.25),
      ('081c0de7-dd8b-41e6-ae7b-d62511eda859'::uuid, 'part1_mcq'::public.exam_section, 3, 0.25),
      ('f62f1e7e-d74e-47d1-a469-c04410bdf2dc'::uuid, 'part1_mcq'::public.exam_section, 4, 0.25),
      ('2e7ea6d8-abc8-438c-aec1-7bf13bfe5e7f'::uuid, 'part1_mcq'::public.exam_section, 5, 0.25),
      ('83178ff2-cc2c-47f9-a34a-c939d3d47495'::uuid, 'part1_mcq'::public.exam_section, 6, 0.25),
      ('f58b0cc7-8285-4268-a838-6be14e7bf0da'::uuid, 'part1_mcq'::public.exam_section, 7, 0.25),
      ('f1591726-4c0d-4160-afd2-f851295d8311'::uuid, 'part1_mcq'::public.exam_section, 8, 0.25),
      ('50d24475-b636-4c54-a3a0-208029f231d2'::uuid, 'part1_mcq'::public.exam_section, 9, 0.25),
      ('98b627f9-9543-4942-a812-6b6d05b2f233'::uuid, 'part1_mcq'::public.exam_section, 10, 0.25),
      ('2bdb644e-145c-4ca0-a587-cce68d30fa4c'::uuid, 'part1_mcq'::public.exam_section, 11, 0.25),
      ('4ea2da4b-bf39-4cac-ae6a-db28a6e25462'::uuid, 'part1_mcq'::public.exam_section, 12, 0.25),
      ('6a873eb7-ccea-4e23-a44a-15d20ea80d0f'::uuid, 'part1_mcq'::public.exam_section, 13, 0.25),
      ('4afc94a2-4b4d-4847-ac58-a1b4ae66fd31'::uuid, 'part1_mcq'::public.exam_section, 14, 0.25),
      ('edab33ee-e813-444d-abab-d7b0d2a4e8f6'::uuid, 'part1_mcq'::public.exam_section, 15, 0.25),
      ('299dd712-d823-4317-a99c-0c4fe051aa80'::uuid, 'part1_mcq'::public.exam_section, 16, 0.25),
      ('c1abbe39-fac0-4041-a8fc-1a9811bc347d'::uuid, 'part1_mcq'::public.exam_section, 17, 0.25),
      ('70b502c9-b9ca-4b25-ac6d-e7a14e019e41'::uuid, 'part1_mcq'::public.exam_section, 18, 0.25),
      ('1736c0a4-65a4-4877-ad03-f45ca7928a29'::uuid, 'part1_mcq'::public.exam_section, 19, 0.25),
      ('7859e24b-80df-4334-aa4c-29a3f3b0ac4b'::uuid, 'part1_mcq'::public.exam_section, 20, 0.25),
      ('0e5950c1-d85b-4aff-a3be-016f17641b8b'::uuid, 'part1_mcq'::public.exam_section, 21, 0.25),
      ('38b4cedb-ae33-459a-ab94-1545fad2a7b2'::uuid, 'part1_mcq'::public.exam_section, 22, 0.25),
      ('21616ecf-d92e-4402-a102-dd70035cbc2c'::uuid, 'part1_mcq'::public.exam_section, 23, 0.25),
      ('12369c11-5c4a-4695-a1b6-af18a0e5cd2e'::uuid, 'part1_mcq'::public.exam_section, 24, 0.25),
      ('e9af7a61-910c-4c71-ab27-aa4d8cdcff86'::uuid, 'part2_common'::public.exam_section, 1, 1.00),
      ('487206df-d87b-4577-a095-f66e729cd507'::uuid, 'part2_common'::public.exam_section, 2, 1.00),
      ('051086d1-3b60-443c-adf8-caf047295675'::uuid, 'part2_cs'::public.exam_section, 3, 1.00),
      ('1484f930-99c7-4786-a8dd-760b166588f2'::uuid, 'part2_cs'::public.exam_section, 4, 1.00),
      ('c7b575d6-270a-4886-a0b5-27ed17dc1820'::uuid, 'part2_ict'::public.exam_section, 5, 1.00),
      ('aea48e5f-f7f1-4121-ad20-2d89ab47f79e'::uuid, 'part2_ict'::public.exam_section, 6, 1.00)
    ) AS v(qid, sec, ord, pts)
    JOIN public.questions q ON q.id = v.qid AND q.is_archived = false;
  END IF;

  SELECT count(*) INTO v_count FROM public.exam_questions WHERE exam_id = 'a0250504-0000-4000-8000-000000002025';
  IF v_count = 30 THEN
    UPDATE public.exams SET is_published = true WHERE id = 'a0250504-0000-4000-8000-000000002025' AND is_published = false;
  ELSE
    RAISE NOTICE 'Đề % chỉ có % câu, chưa xuất bản.', 'de-thi-chinh-thuc-tn-thpt-2025-ma-0504', v_count;
  END IF;

  INSERT INTO public.exams (id, title, slug, description, exam_type, exam_year, source, duration_minutes, total_score, is_published, is_archived)
  VALUES ('a0250505-0000-4000-8000-000000002025', 'Đề thi chính thức TN THPT 2025 – Mã đề 0505', 'de-thi-chinh-thuc-tn-thpt-2025-ma-0505', 'Đề thi chính thức môn Tin học – Kì thi tốt nghiệp THPT năm 2025, mã đề 0505. Gồm Phần I (24 câu trắc nghiệm, 6 điểm), Phần II phần chung (2 câu Đúng/Sai, 2 điểm) và Phần II tự chọn Khoa học máy tính hoặc Tin học ứng dụng (2 câu, 2 điểm). Thời gian 50 phút.', 'official', 2025, 'Bộ GD&ĐT', 50, 10.00, false, false)
  ON CONFLICT (slug) DO NOTHING;

  IF NOT EXISTS (SELECT 1 FROM public.exam_questions WHERE exam_id = 'a0250505-0000-4000-8000-000000002025') THEN
    INSERT INTO public.exam_questions (exam_id, question_id, section, order_index, points)
    SELECT 'a0250505-0000-4000-8000-000000002025', v.qid, v.sec, v.ord, v.pts
    FROM (VALUES
      ('5a01773f-1e25-4571-abaa-e57d53645ca7'::uuid, 'part1_mcq'::public.exam_section, 1, 0.25),
      ('3c3a814e-c8c6-4750-a997-a16cf0dac6a0'::uuid, 'part1_mcq'::public.exam_section, 2, 0.25),
      ('1a5625c4-c8b1-4f98-ab39-f9ff0e3442a4'::uuid, 'part1_mcq'::public.exam_section, 3, 0.25),
      ('7eb55e79-9c05-442d-a87d-ae8d51c1c316'::uuid, 'part1_mcq'::public.exam_section, 4, 0.25),
      ('ece0b876-6d94-42fa-af9a-8b1d46119102'::uuid, 'part1_mcq'::public.exam_section, 5, 0.25),
      ('c10e8948-2741-4eb3-a0db-25fbcef28bf7'::uuid, 'part1_mcq'::public.exam_section, 6, 0.25),
      ('3ff022fc-fd28-42af-a989-f7601615c7ca'::uuid, 'part1_mcq'::public.exam_section, 7, 0.25),
      ('a7e712b8-f106-4e97-a0b2-be96a63450c0'::uuid, 'part1_mcq'::public.exam_section, 8, 0.25),
      ('5b364b5b-3c1c-4b94-a4b4-e47cfcc00922'::uuid, 'part1_mcq'::public.exam_section, 9, 0.25),
      ('71b0808b-98f4-4cc0-a5fc-a79446604fb2'::uuid, 'part1_mcq'::public.exam_section, 10, 0.25),
      ('d2628943-da89-497c-af41-8d06a1711a4a'::uuid, 'part1_mcq'::public.exam_section, 11, 0.25),
      ('32a8f264-4f89-4dad-af89-00e08e7033a6'::uuid, 'part1_mcq'::public.exam_section, 12, 0.25),
      ('27771d06-3188-497b-ade6-152e15d43255'::uuid, 'part1_mcq'::public.exam_section, 13, 0.25),
      ('ba28c14f-cae4-4ffa-ae4a-314ba4015e90'::uuid, 'part1_mcq'::public.exam_section, 14, 0.25),
      ('a18fb158-9d6b-42b8-a613-703669518e36'::uuid, 'part1_mcq'::public.exam_section, 15, 0.25),
      ('646beb72-1d3f-4763-a2fa-c8156823466b'::uuid, 'part1_mcq'::public.exam_section, 16, 0.25),
      ('492bb6cf-c4f2-4fec-a2d0-b5d6a186eefb'::uuid, 'part1_mcq'::public.exam_section, 17, 0.25),
      ('7721745b-275f-4d62-adcf-b4f067a6682d'::uuid, 'part1_mcq'::public.exam_section, 18, 0.25),
      ('32742cf5-a242-4ec4-ad10-045ac022e5a8'::uuid, 'part1_mcq'::public.exam_section, 19, 0.25),
      ('87750e0d-3ed6-4ee5-ae67-7e1e668ff63e'::uuid, 'part1_mcq'::public.exam_section, 20, 0.25),
      ('94ce7487-ffe0-4fb3-a868-4a843642298a'::uuid, 'part1_mcq'::public.exam_section, 21, 0.25),
      ('24e50f66-ac23-4d65-a4d6-1c137695b0ac'::uuid, 'part1_mcq'::public.exam_section, 22, 0.25),
      ('87907019-c9cc-4951-ac0b-eee66279aea5'::uuid, 'part1_mcq'::public.exam_section, 23, 0.25),
      ('810aa410-168e-44f5-a158-77c327bd20a8'::uuid, 'part1_mcq'::public.exam_section, 24, 0.25),
      ('e8db3849-0bf9-4c96-aaab-9d737878d77a'::uuid, 'part2_common'::public.exam_section, 1, 1.00),
      ('4ab9e0df-000d-4b91-aa6a-a120e01c2ed3'::uuid, 'part2_common'::public.exam_section, 2, 1.00),
      ('9a111307-0437-4605-aa71-c27a0a1112cb'::uuid, 'part2_cs'::public.exam_section, 3, 1.00),
      ('f7492cd4-7b49-4150-af08-7ade403cc64b'::uuid, 'part2_cs'::public.exam_section, 4, 1.00),
      ('933b09b8-cf56-49d5-ad69-6726bd5f5f21'::uuid, 'part2_ict'::public.exam_section, 5, 1.00),
      ('901a1258-1d68-470f-a29d-ce10a5ff8751'::uuid, 'part2_ict'::public.exam_section, 6, 1.00)
    ) AS v(qid, sec, ord, pts)
    JOIN public.questions q ON q.id = v.qid AND q.is_archived = false;
  END IF;

  SELECT count(*) INTO v_count FROM public.exam_questions WHERE exam_id = 'a0250505-0000-4000-8000-000000002025';
  IF v_count = 30 THEN
    UPDATE public.exams SET is_published = true WHERE id = 'a0250505-0000-4000-8000-000000002025' AND is_published = false;
  ELSE
    RAISE NOTICE 'Đề % chỉ có % câu, chưa xuất bản.', 'de-thi-chinh-thuc-tn-thpt-2025-ma-0505', v_count;
  END IF;

  INSERT INTO public.exams (id, title, slug, description, exam_type, exam_year, source, duration_minutes, total_score, is_published, is_archived)
  VALUES ('a0260505-0000-4000-8000-000000002026', 'Đề thi chính thức TN THPT 2026 – Mã đề 0505', 'de-thi-chinh-thuc-tn-thpt-2026-ma-0505', 'Đề thi chính thức môn Tin học – Kì thi tốt nghiệp THPT năm 2026, mã đề 0505. Gồm Phần I (24 câu trắc nghiệm, 6 điểm), Phần II phần chung (2 câu Đúng/Sai, 2 điểm) và Phần II tự chọn Khoa học máy tính hoặc Tin học ứng dụng (2 câu, 2 điểm). Thời gian 50 phút.', 'official', 2026, 'Bộ GD&ĐT', 50, 10.00, false, false)
  ON CONFLICT (slug) DO NOTHING;

  IF NOT EXISTS (SELECT 1 FROM public.exam_questions WHERE exam_id = 'a0260505-0000-4000-8000-000000002026') THEN
    INSERT INTO public.exam_questions (exam_id, question_id, section, order_index, points)
    SELECT 'a0260505-0000-4000-8000-000000002026', v.qid, v.sec, v.ord, v.pts
    FROM (VALUES
      ('648f752c-7869-455c-a3bb-4f9fa76de16d'::uuid, 'part1_mcq'::public.exam_section, 1, 0.25),
      ('9a45b499-08fa-4187-a4ec-7feef98d1e65'::uuid, 'part1_mcq'::public.exam_section, 2, 0.25),
      ('9d37b605-a12b-4c22-a263-3ec18385099a'::uuid, 'part1_mcq'::public.exam_section, 3, 0.25),
      ('9657fc4a-cc1a-47cd-a4c3-6bd24f47420c'::uuid, 'part1_mcq'::public.exam_section, 4, 0.25),
      ('3f9ff7a8-8a4a-4a81-aebe-1df4dd2ae510'::uuid, 'part1_mcq'::public.exam_section, 5, 0.25),
      ('e9dda557-6b6f-485c-a593-44b86cd1d5af'::uuid, 'part1_mcq'::public.exam_section, 6, 0.25),
      ('275619ce-a93b-4303-a97d-16992830a3de'::uuid, 'part1_mcq'::public.exam_section, 7, 0.25),
      ('2e2b743f-b5b5-4b85-aaf9-bebcf8d89dd8'::uuid, 'part1_mcq'::public.exam_section, 8, 0.25),
      ('1b89779b-8523-4093-a53c-316d79ee37a8'::uuid, 'part1_mcq'::public.exam_section, 9, 0.25),
      ('e79be08c-3a68-439c-af97-0a564549e610'::uuid, 'part1_mcq'::public.exam_section, 10, 0.25),
      ('635d9b4f-d39b-44a9-a967-0b9e7ea8618f'::uuid, 'part1_mcq'::public.exam_section, 11, 0.25),
      ('5428db86-194c-455f-a613-70ede7eb695e'::uuid, 'part1_mcq'::public.exam_section, 12, 0.25),
      ('6a7b52ef-8770-44bd-a228-3c3ae71b1e7b'::uuid, 'part1_mcq'::public.exam_section, 13, 0.25),
      ('fb20507e-bd1f-4caa-a22e-c0c2f89de1c1'::uuid, 'part1_mcq'::public.exam_section, 14, 0.25),
      ('9818c6cb-667f-49fd-a526-b0524eb54487'::uuid, 'part1_mcq'::public.exam_section, 15, 0.25),
      ('efce5c3d-a0dd-4022-aced-e766c8ff247c'::uuid, 'part1_mcq'::public.exam_section, 16, 0.25),
      ('cfc4acf6-f31c-48f6-aeea-4fe78d99dceb'::uuid, 'part1_mcq'::public.exam_section, 17, 0.25),
      ('4e380efc-47a9-4b64-ab73-9730da8270df'::uuid, 'part1_mcq'::public.exam_section, 18, 0.25),
      ('ad18e892-957c-4b56-ae52-bc387489076c'::uuid, 'part1_mcq'::public.exam_section, 19, 0.25),
      ('f4f59daa-1450-4318-a4e6-ec5ef062eb65'::uuid, 'part1_mcq'::public.exam_section, 20, 0.25),
      ('bb86bfba-6248-402d-a3b8-1c0d9436a9da'::uuid, 'part1_mcq'::public.exam_section, 21, 0.25),
      ('e867d060-1362-41d8-a5a4-0a645f6a4dc6'::uuid, 'part1_mcq'::public.exam_section, 22, 0.25),
      ('5b0673c0-690e-4114-ae7f-e6bc2dc64a08'::uuid, 'part1_mcq'::public.exam_section, 23, 0.25),
      ('3db3df37-30bf-4ee8-ae22-ffc6bbf77b97'::uuid, 'part1_mcq'::public.exam_section, 24, 0.25),
      ('b709df00-cf5a-402d-ae4d-52d111fa9afa'::uuid, 'part2_common'::public.exam_section, 1, 1.00),
      ('e795358f-3d7c-4d33-ae73-962e3f66f673'::uuid, 'part2_common'::public.exam_section, 2, 1.00),
      ('9a35cc3a-249d-4827-a55d-9080e0b689a5'::uuid, 'part2_cs'::public.exam_section, 3, 1.00),
      ('66d7f6cd-b409-499a-a222-0ccc58938065'::uuid, 'part2_cs'::public.exam_section, 4, 1.00),
      ('670c6602-6b3d-4001-a2a0-a2c7d40100ea'::uuid, 'part2_ict'::public.exam_section, 5, 1.00),
      ('a44c40ef-ad94-4b98-ac2d-c29257bacd5b'::uuid, 'part2_ict'::public.exam_section, 6, 1.00)
    ) AS v(qid, sec, ord, pts)
    JOIN public.questions q ON q.id = v.qid AND q.is_archived = false;
  END IF;

  SELECT count(*) INTO v_count FROM public.exam_questions WHERE exam_id = 'a0260505-0000-4000-8000-000000002026';
  IF v_count = 30 THEN
    UPDATE public.exams SET is_published = true WHERE id = 'a0260505-0000-4000-8000-000000002026' AND is_published = false;
  ELSE
    RAISE NOTICE 'Đề % chỉ có % câu, chưa xuất bản.', 'de-thi-chinh-thuc-tn-thpt-2026-ma-0505', v_count;
  END IF;

  INSERT INTO public.exams (id, title, slug, description, exam_type, exam_year, source, duration_minutes, total_score, is_published, is_archived)
  VALUES ('a0260501-0000-4000-8000-000000002026', 'Đề thi chính thức TN THPT 2026 (Lần 2) – Mã đề 0501', 'de-thi-chinh-thuc-tn-thpt-2026-lan-2-ma-0501', 'Đề thi chính thức môn Tin học – Kì thi tốt nghiệp THPT năm 2026 (đợt 2), mã đề 0501. Gồm Phần I (24 câu trắc nghiệm, 6 điểm), Phần II phần chung (2 câu Đúng/Sai, 2 điểm) và Phần II tự chọn Khoa học máy tính hoặc Tin học ứng dụng (2 câu, 2 điểm). Thời gian 50 phút.', 'official', 2026, 'Bộ GD&ĐT', 50, 10.00, false, false)
  ON CONFLICT (slug) DO NOTHING;

  IF NOT EXISTS (SELECT 1 FROM public.exam_questions WHERE exam_id = 'a0260501-0000-4000-8000-000000002026') THEN
    INSERT INTO public.exam_questions (exam_id, question_id, section, order_index, points)
    SELECT 'a0260501-0000-4000-8000-000000002026', v.qid, v.sec, v.ord, v.pts
    FROM (VALUES
      ('89c88411-e29d-441a-ad81-c1874fd6860c'::uuid, 'part1_mcq'::public.exam_section, 1, 0.25),
      ('efed7399-d1fa-4b3b-a74b-f26970a557a8'::uuid, 'part1_mcq'::public.exam_section, 2, 0.25),
      ('45cb20ff-8c3c-40a1-a943-92dc19a1eb6a'::uuid, 'part1_mcq'::public.exam_section, 3, 0.25),
      ('c2049178-1887-4340-a07a-0a3742824643'::uuid, 'part1_mcq'::public.exam_section, 4, 0.25),
      ('922fea36-9de9-4c07-a72b-fa718b06c6fd'::uuid, 'part1_mcq'::public.exam_section, 5, 0.25),
      ('53a64f83-c880-485a-ab42-98144359d4d4'::uuid, 'part1_mcq'::public.exam_section, 6, 0.25),
      ('2e8a0c6b-6a7c-4663-a3e0-0b6f8b6de913'::uuid, 'part1_mcq'::public.exam_section, 7, 0.25),
      ('e8fce9a8-35c8-4bbc-a82e-031172349e51'::uuid, 'part1_mcq'::public.exam_section, 8, 0.25),
      ('b9a7ad01-123d-4eff-a881-34ab7a72fac7'::uuid, 'part1_mcq'::public.exam_section, 9, 0.25),
      ('c44a9c17-46d5-4b80-a3a7-34d77e2aaa10'::uuid, 'part1_mcq'::public.exam_section, 10, 0.25),
      ('937c5ce0-650c-4c6a-a158-6ebbbe184ef7'::uuid, 'part1_mcq'::public.exam_section, 11, 0.25),
      ('348b76c2-926a-4aad-a2ac-e5eead4dd775'::uuid, 'part1_mcq'::public.exam_section, 12, 0.25),
      ('f54dd8ef-0e3d-4b2d-ae37-bacf8f32dd84'::uuid, 'part1_mcq'::public.exam_section, 13, 0.25),
      ('0e0f76de-7595-41cd-ad30-a11d1d990406'::uuid, 'part1_mcq'::public.exam_section, 14, 0.25),
      ('630fbce3-9c72-4603-a5ae-1feb29203247'::uuid, 'part1_mcq'::public.exam_section, 15, 0.25),
      ('9404ebbe-cd44-49bc-a763-ec6c104003ae'::uuid, 'part1_mcq'::public.exam_section, 16, 0.25),
      ('1655b03e-8e22-4918-abdb-b2f93b61ef61'::uuid, 'part1_mcq'::public.exam_section, 17, 0.25),
      ('f977a376-2d86-4ad4-a004-f7a7d4201322'::uuid, 'part1_mcq'::public.exam_section, 18, 0.25),
      ('2fbe5094-86c0-409c-aa39-64972e7fb5d9'::uuid, 'part1_mcq'::public.exam_section, 19, 0.25),
      ('046ccdf4-a76d-49a6-ab18-28670d4a4d3b'::uuid, 'part1_mcq'::public.exam_section, 20, 0.25),
      ('96af47ac-bd72-453b-af83-68be5622b44c'::uuid, 'part1_mcq'::public.exam_section, 21, 0.25),
      ('fae7ea0d-04b0-42a3-a3ba-8538a39cc253'::uuid, 'part1_mcq'::public.exam_section, 22, 0.25),
      ('4f86bc63-cd50-47fb-a6ba-55f7eaca1128'::uuid, 'part1_mcq'::public.exam_section, 23, 0.25),
      ('5d0a3ed2-c1c7-4777-a1ab-9931f8221208'::uuid, 'part1_mcq'::public.exam_section, 24, 0.25),
      ('e50e5ad8-5cf5-40bb-a91f-5ad222feb9ba'::uuid, 'part2_common'::public.exam_section, 1, 1.00),
      ('1d77814e-1823-4f24-afd0-5148632704e2'::uuid, 'part2_common'::public.exam_section, 2, 1.00),
      ('bad99164-3cfd-4144-af86-e2076bfb5243'::uuid, 'part2_cs'::public.exam_section, 3, 1.00),
      ('936d0b7d-2a50-43c1-aa92-1dbfce993b33'::uuid, 'part2_cs'::public.exam_section, 4, 1.00),
      ('8393ffcc-81ac-452b-ac8f-0f1cbec3bbee'::uuid, 'part2_ict'::public.exam_section, 5, 1.00),
      ('033bddd4-ac71-47b6-ae9b-ee817a912bfb'::uuid, 'part2_ict'::public.exam_section, 6, 1.00)
    ) AS v(qid, sec, ord, pts)
    JOIN public.questions q ON q.id = v.qid AND q.is_archived = false;
  END IF;

  SELECT count(*) INTO v_count FROM public.exam_questions WHERE exam_id = 'a0260501-0000-4000-8000-000000002026';
  IF v_count = 30 THEN
    UPDATE public.exams SET is_published = true WHERE id = 'a0260501-0000-4000-8000-000000002026' AND is_published = false;
  ELSE
    RAISE NOTICE 'Đề % chỉ có % câu, chưa xuất bản.', 'de-thi-chinh-thuc-tn-thpt-2026-lan-2-ma-0501', v_count;
  END IF;
END
$do$;
