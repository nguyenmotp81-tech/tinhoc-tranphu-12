-- ============================================================================
-- 0021_exam_integrity_fixes.sql
-- Sửa lỗi phát hiện khi kiểm thử (tests/db):
--   1) get_exam_attempt_review: học sinh đang làm lại đề thì chưa được xem lời
--      giải lượt trước (chống chép đáp án sang lượt mới).
--   2) private.grade_exam_attempt: lượt bỏ dở không trả lời câu nào thì không
--      được cộng XP (trước đây vẫn được 40 XP khi hệ thống tự chấm).
--   3) Giáo viên sửa đáp án chuẩn → tự chấm lại các lượt thi đã nộp.
-- Không thay đổi bảng/cột. Chạy lại nhiều lần an toàn.
-- ============================================================================

-- 1) Xem lời giải ------------------------------------------------------------------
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

  -- Chống chép đáp án: học sinh đang làm lượt khác của cùng đề thì chưa xem lời giải.
  IF v_attempt.user_id = v_uid AND NOT public.is_teacher_or_admin() THEN
    PERFORM private.finalize_expired_attempts(v_uid, v_attempt.exam_id);
    IF EXISTS (
      SELECT 1 FROM public.exam_attempts ea
      WHERE ea.user_id = v_uid
        AND ea.exam_id = v_attempt.exam_id
        AND ea.status = 'in_progress'
    ) THEN
      RAISE EXCEPTION 'Em đang làm lại đề này. Hãy nộp bài lượt đang làm rồi mới xem lời giải.' USING ERRCODE = '42501';
    END IF;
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
REVOKE EXECUTE ON FUNCTION public.get_exam_attempt_review(uuid) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.get_exam_attempt_review(uuid) TO authenticated;

-- 2) Chấm bài thi ------------------------------------------------------------------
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
  v_answered integer := 0;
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

    IF v_selected IS NOT NULL AND v_selected <> '{}'::jsonb THEN
      v_answered := v_answered + 1;
    END IF;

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
  -- và lượt đó phải có ít nhất 1 câu được trả lời (bỏ dở không làm câu nào → 0 XP).
  IF v_attempt.attempt_number = 1 AND v_answered > 0 THEN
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

-- 3) Tự chấm lại khi giáo viên sửa đáp án ---------------------------------------
-- Khi đáp án chuẩn của một câu thay đổi, chấm lại câu đó trong mọi lượt thi đã
-- nộp/hết giờ, rồi tính lại điểm và số câu đúng của lượt. Điểm nhiệm vụ được
-- giao cập nhật theo điểm mới. XP đã cộng giữ nguyên (không trừ XP học sinh).
CREATE OR REPLACE FUNCTION private.regrade_question_after_key_change()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_type public.question_type;
  v_row record;
  v_ok boolean;
  v_ratio numeric(4,2);
  v_attempt record;
BEGIN
  IF TG_OP = 'UPDATE' AND NEW.correct_answer IS NOT DISTINCT FROM OLD.correct_answer THEN
    RETURN NEW;
  END IF;

  SELECT q.question_type INTO v_type FROM public.questions q WHERE q.id = NEW.question_id;

  -- a) Chấm lại câu này trong các lượt đã kết thúc
  FOR v_row IN
    SELECT eaa.id, eaa.selected_answer, eq.points
    FROM public.exam_attempt_answers eaa
    JOIN public.exam_attempts ea ON ea.id = eaa.attempt_id
    JOIN public.exam_questions eq ON eq.exam_id = ea.exam_id AND eq.question_id = eaa.question_id
    WHERE eaa.question_id = NEW.question_id
      AND ea.status IN ('submitted', 'expired')
  LOOP
    SELECT s.is_correct, s.score_ratio INTO v_ok, v_ratio
    FROM private.score_question(v_type, v_row.selected_answer, NEW.correct_answer) s;

    UPDATE public.exam_attempt_answers
    SET is_correct = v_ok,
        score_awarded = round(v_row.points * v_ratio, 2),
        updated_at = now()
    WHERE id = v_row.id;
  END LOOP;

  -- b) Tính lại tổng điểm từng lượt có câu này
  FOR v_attempt IN
    SELECT ea.id, ea.user_id, ea.exam_id,
      LEAST(99.99, COALESCE(sum(eaa.score_awarded), 0)) AS new_score,
      count(*) FILTER (WHERE eaa.is_correct) AS new_correct
    FROM public.exam_attempts ea
    JOIN public.exam_attempt_answers eaa ON eaa.attempt_id = ea.id
    WHERE ea.status IN ('submitted', 'expired')
      AND EXISTS (
        SELECT 1 FROM public.exam_attempt_answers x
        WHERE x.attempt_id = ea.id AND x.question_id = NEW.question_id
      )
    GROUP BY ea.id, ea.user_id, ea.exam_id
  LOOP
    UPDATE public.exam_attempts
    SET score = v_attempt.new_score, correct_count = v_attempt.new_correct
    WHERE id = v_attempt.id;
  END LOOP;

  -- c) Điểm nhiệm vụ giao đề = điểm lượt nộp đầu tiên sau khi giao
  UPDATE public.assignment_submissions s
  SET score = (
    SELECT ea.score
    FROM public.exam_attempts ea
    WHERE ea.user_id = s.student_id
      AND ea.exam_id = a.target_id
      AND ea.status IN ('submitted', 'expired')
      AND ea.submitted_at >= a.created_at
    ORDER BY ea.submitted_at
    LIMIT 1
  )
  FROM public.assignments a
  WHERE a.id = s.assignment_id
    AND a.assignment_type = 'exam'
    AND s.score IS NOT NULL
    AND a.target_id IN (SELECT eq.exam_id FROM public.exam_questions eq WHERE eq.question_id = NEW.question_id);

  RETURN NEW;
END;
$$;

REVOKE ALL ON FUNCTION private.regrade_question_after_key_change() FROM PUBLIC;

DROP TRIGGER IF EXISTS trg_regrade_after_key_change ON public.question_keys;
CREATE TRIGGER trg_regrade_after_key_change
  AFTER UPDATE OF correct_answer ON public.question_keys
  FOR EACH ROW EXECUTE FUNCTION private.regrade_question_after_key_change();
