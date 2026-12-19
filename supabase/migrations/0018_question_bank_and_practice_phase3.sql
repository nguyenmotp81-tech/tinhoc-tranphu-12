-- ============================================================================
-- 0018_question_bank_and_practice_phase3.sql
-- Giai đoạn 3 — Ngân hàng câu hỏi & Luyện tập theo chủ đề
--   1) Kiểm tra hợp lệ câu hỏi ở máy chủ: private.validate_question_payload
--   2) RPC giáo viên: teacher_upsert_question (thêm/sửa thủ công, ghi câu hỏi +
--      đáp án trong một giao dịch) và teacher_import_questions (nhập hàng loạt
--      từ Excel/CSV, báo kết quả từng dòng).
--   3) get_practice_questions: thêm bộ lọc câu đọc hiểu mã (HTML/CSS/Python/SQL)
--      và trả kèm lesson_id; chặn câu thuộc đề kiểm tra do giáo viên ra
--      (mock/topic_test) mà học sinh chưa nộp bài.
--   4) submit_practice_answer: áp dụng cùng quy tắc chặn, kiểm tra định dạng bài
--      làm, trả kèm bài học/chủ đề liên quan để gợi ý xem lại lý thuyết.
--   5) Gắn bài học liên quan (lesson_id) cho câu hỏi ngân hàng đề các tỉnh và
--      đề chính thức (không đổi cấu trúc bảng).
-- Không thay đổi bảng/cột. Chạy lại nhiều lần an toàn.
-- ============================================================================

-- 1) Kiểm tra hợp lệ nội dung câu hỏi ----------------------------------------
CREATE OR REPLACE FUNCTION private.validate_question_payload(
  p_question_type public.question_type,
  p_content_md text,
  p_options jsonb,
  p_correct_answer jsonb
)
RETURNS void
LANGUAGE plpgsql
IMMUTABLE
SET search_path = public
AS $$
DECLARE
  v_keys text[];
  v_expected text[];
  v_item jsonb;
  v_k text;
BEGIN
  IF p_content_md IS NULL OR length(btrim(p_content_md)) < 5 THEN
    RAISE EXCEPTION 'Nội dung câu hỏi quá ngắn.' USING ERRCODE = '22023';
  END IF;

  IF p_options IS NULL OR jsonb_typeof(p_options) <> 'array' OR jsonb_array_length(p_options) <> 4 THEN
    RAISE EXCEPTION 'Câu hỏi phải có đúng 4 phương án/ý.' USING ERRCODE = '22023';
  END IF;

  v_expected := CASE WHEN p_question_type = 'mcq'
                     THEN ARRAY['A', 'B', 'C', 'D']
                     ELSE ARRAY['a', 'b', 'c', 'd'] END;

  v_keys := ARRAY[]::text[];
  FOR v_item IN SELECT * FROM jsonb_array_elements(p_options) LOOP
    IF jsonb_typeof(v_item) <> 'object'
       OR COALESCE(btrim(v_item ->> 'text'), '') = '' THEN
      RAISE EXCEPTION 'Mỗi phương án phải có nội dung.' USING ERRCODE = '22023';
    END IF;
    v_keys := v_keys || (v_item ->> 'key');
  END LOOP;

  IF v_keys IS DISTINCT FROM v_expected THEN
    RAISE EXCEPTION 'Khóa phương án phải theo thứ tự %.', array_to_string(v_expected, ', ')
      USING ERRCODE = '22023';
  END IF;

  IF p_correct_answer IS NULL OR jsonb_typeof(p_correct_answer) <> 'object' THEN
    RAISE EXCEPTION 'Thiếu đáp án đúng.' USING ERRCODE = '22023';
  END IF;

  IF p_question_type = 'mcq' THEN
    IF COALESCE(p_correct_answer ->> 'answer', '') NOT IN ('A', 'B', 'C', 'D') THEN
      RAISE EXCEPTION 'Đáp án trắc nghiệm phải là A, B, C hoặc D.' USING ERRCODE = '22023';
    END IF;
  ELSE
    FOREACH v_k IN ARRAY ARRAY['a', 'b', 'c', 'd'] LOOP
      IF jsonb_typeof(p_correct_answer -> v_k) IS DISTINCT FROM 'boolean' THEN
        RAISE EXCEPTION 'Đáp án Đúng/Sai phải có đủ 4 ý a, b, c, d.' USING ERRCODE = '22023';
      END IF;
    END LOOP;
  END IF;
END;
$$;

REVOKE ALL ON FUNCTION private.validate_question_payload(public.question_type, text, jsonb, jsonb) FROM PUBLIC;

-- Câu hỏi thuộc đề kiểm tra do giáo viên ra (mock/topic_test) đang mở mà học
-- sinh chưa nộp → không được luyện/xem đáp án trước.
CREATE OR REPLACE FUNCTION private.is_question_locked_for_user(p_question_id uuid, p_uid uuid)
RETURNS boolean
LANGUAGE sql
STABLE
SET search_path = public
AS $$
  SELECT
    -- đang thi dở bất kì đề nào chứa câu này
    EXISTS (
      SELECT 1
      FROM public.exam_questions eq
      JOIN public.exam_attempts ea ON ea.exam_id = eq.exam_id
      WHERE eq.question_id = p_question_id
        AND ea.user_id = p_uid
        AND ea.status = 'in_progress'
    )
    OR
    -- thuộc đề kiểm tra của giáo viên đang xuất bản mà chưa nộp lượt nào
    EXISTS (
      SELECT 1
      FROM public.exam_questions eq
      JOIN public.exams e ON e.id = eq.exam_id
      WHERE eq.question_id = p_question_id
        AND e.exam_type IN ('mock', 'topic_test')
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

REVOKE ALL ON FUNCTION private.is_question_locked_for_user(uuid, uuid) FROM PUBLIC;

-- 2a) Giáo viên thêm/sửa câu hỏi ----------------------------------------------
CREATE OR REPLACE FUNCTION public.teacher_upsert_question(
  p_id uuid,
  p_topic_id uuid,
  p_lesson_id uuid,
  p_question_type public.question_type,
  p_cognitive_level public.cognitive_level,
  p_content_md text,
  p_options jsonb,
  p_correct_answer jsonb,
  p_explanation_md text,
  p_is_published boolean DEFAULT true
)
RETURNS uuid
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_uid uuid := auth.uid();
  v_track public.topic_track;
  v_id uuid;
  v_old_type public.question_type;
  v_has_attempts boolean;
BEGIN
  PERFORM private.assert_can_use();

  IF NOT public.is_teacher_or_admin() THEN
    RAISE EXCEPTION 'Chỉ giáo viên hoặc quản trị viên mới được quản lí ngân hàng câu hỏi.' USING ERRCODE = '42501';
  END IF;

  SELECT t.track INTO v_track FROM public.topics t WHERE t.id = p_topic_id;
  IF NOT FOUND THEN
    RAISE EXCEPTION 'Chủ đề không tồn tại.' USING ERRCODE = 'P0002';
  END IF;

  IF p_lesson_id IS NOT NULL AND NOT EXISTS (
    SELECT 1 FROM public.lessons l WHERE l.id = p_lesson_id AND l.topic_id = p_topic_id
  ) THEN
    RAISE EXCEPTION 'Bài học liên quan không thuộc chủ đề đã chọn.' USING ERRCODE = '22023';
  END IF;

  PERFORM private.validate_question_payload(p_question_type, p_content_md, p_options, p_correct_answer);

  IF p_id IS NULL THEN
    INSERT INTO public.questions (
      topic_id, lesson_id, question_type, cognitive_level, track,
      content_md, options, is_lesson_check, is_published, is_archived, created_by
    )
    VALUES (
      p_topic_id, p_lesson_id, p_question_type, p_cognitive_level, v_track,
      btrim(p_content_md), p_options, false, COALESCE(p_is_published, true), false, v_uid
    )
    RETURNING id INTO v_id;
  ELSE
    SELECT q.question_type INTO v_old_type FROM public.questions q WHERE q.id = p_id FOR UPDATE;
    IF NOT FOUND THEN
      RAISE EXCEPTION 'Không tìm thấy câu hỏi cần sửa.' USING ERRCODE = 'P0002';
    END IF;

    SELECT EXISTS (SELECT 1 FROM public.practice_attempts pa WHERE pa.question_id = p_id)
        OR EXISTS (SELECT 1 FROM public.exam_attempt_answers ea WHERE ea.question_id = p_id)
      INTO v_has_attempts;

    IF v_has_attempts AND v_old_type <> p_question_type THEN
      RAISE EXCEPTION 'Câu hỏi đã có học sinh làm nên không thể đổi định dạng. Hãy tạo câu mới.' USING ERRCODE = '22023';
    END IF;

    UPDATE public.questions SET
      topic_id = p_topic_id,
      lesson_id = p_lesson_id,
      question_type = p_question_type,
      cognitive_level = p_cognitive_level,
      track = v_track,
      content_md = btrim(p_content_md),
      options = p_options,
      is_published = COALESCE(p_is_published, true)
    WHERE id = p_id;
    v_id := p_id;
  END IF;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES (v_id, p_correct_answer, COALESCE(btrim(p_explanation_md), ''))
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  RETURN v_id;
END;
$$;

REVOKE EXECUTE ON FUNCTION public.teacher_upsert_question(uuid, uuid, uuid, public.question_type, public.cognitive_level, text, jsonb, jsonb, text, boolean) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.teacher_upsert_question(uuid, uuid, uuid, public.question_type, public.cognitive_level, text, jsonb, jsonb, text, boolean) TO authenticated;

-- 2b) Giáo viên nhập hàng loạt -------------------------------------------------
-- p_rows: mảng tối đa 500 phần tử, mỗi phần tử:
--   { "row": 2, "topic_code": "10-F", "lesson_slug": "..." | null,
--     "question_type": "mcq" | "true_false_group", "cognitive_level": "biet|hieu|van_dung",
--     "content_md": "...", "options": [{"key":"A","text":"..."},...],
--     "correct_answer": {"answer":"B"} | {"a":true,...}, "explanation_md": "..." }
-- Trả về mảng { row, ok, id?, message? }; dòng lỗi không làm hỏng các dòng khác.
CREATE OR REPLACE FUNCTION public.teacher_import_questions(p_rows jsonb)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_uid uuid := auth.uid();
  v_item jsonb;
  v_row integer;
  v_topic record;
  v_lesson_id uuid;
  v_type public.question_type;
  v_level public.cognitive_level;
  v_id uuid;
  v_results jsonb := '[]'::jsonb;
  v_msg text;
BEGIN
  PERFORM private.assert_can_use();

  IF NOT public.is_teacher_or_admin() THEN
    RAISE EXCEPTION 'Chỉ giáo viên hoặc quản trị viên mới được nhập câu hỏi.' USING ERRCODE = '42501';
  END IF;

  IF p_rows IS NULL OR jsonb_typeof(p_rows) <> 'array' THEN
    RAISE EXCEPTION 'Dữ liệu nhập không hợp lệ.' USING ERRCODE = '22023';
  END IF;

  IF jsonb_array_length(p_rows) > 500 THEN
    RAISE EXCEPTION 'Mỗi lần chỉ nhập tối đa 500 câu hỏi.' USING ERRCODE = '22023';
  END IF;

  FOR v_item IN SELECT * FROM jsonb_array_elements(p_rows) LOOP
    v_row := COALESCE((v_item ->> 'row')::integer, 0);
    BEGIN
      SELECT t.id, t.track INTO v_topic
      FROM public.topics t
      WHERE upper(t.code) = upper(btrim(COALESCE(v_item ->> 'topic_code', '')));
      IF NOT FOUND THEN
        RAISE EXCEPTION 'Không tìm thấy chủ đề "%".', v_item ->> 'topic_code' USING ERRCODE = '22023';
      END IF;

      v_lesson_id := NULL;
      IF COALESCE(btrim(v_item ->> 'lesson_slug'), '') <> '' THEN
        SELECT l.id INTO v_lesson_id
        FROM public.lessons l
        WHERE l.slug = btrim(v_item ->> 'lesson_slug') AND l.topic_id = v_topic.id;
        IF NOT FOUND THEN
          RAISE EXCEPTION 'Bài học "%" không thuộc chủ đề %.', v_item ->> 'lesson_slug', v_item ->> 'topic_code'
            USING ERRCODE = '22023';
        END IF;
      END IF;

      IF COALESCE(v_item ->> 'question_type', '') NOT IN ('mcq', 'true_false_group') THEN
        RAISE EXCEPTION 'Loại câu hỏi không hợp lệ.' USING ERRCODE = '22023';
      END IF;
      IF COALESCE(v_item ->> 'cognitive_level', '') NOT IN ('biet', 'hieu', 'van_dung') THEN
        RAISE EXCEPTION 'Mức độ nhận thức không hợp lệ.' USING ERRCODE = '22023';
      END IF;
      v_type := (v_item ->> 'question_type')::public.question_type;
      v_level := (v_item ->> 'cognitive_level')::public.cognitive_level;

      PERFORM private.validate_question_payload(
        v_type, v_item ->> 'content_md', v_item -> 'options', v_item -> 'correct_answer'
      );

      IF EXISTS (
        SELECT 1 FROM public.questions q
        WHERE q.topic_id = v_topic.id
          AND q.is_archived = false
          AND md5(lower(regexp_replace(q.content_md, '\s+', '', 'g')))
            = md5(lower(regexp_replace(v_item ->> 'content_md', '\s+', '', 'g')))
      ) THEN
        RAISE EXCEPTION 'Câu hỏi trùng nội dung với một câu đã có trong chủ đề.' USING ERRCODE = '23505';
      END IF;

      INSERT INTO public.questions (
        topic_id, lesson_id, question_type, cognitive_level, track,
        content_md, options, is_lesson_check, is_published, is_archived, created_by
      )
      VALUES (
        v_topic.id, v_lesson_id, v_type, v_level, v_topic.track,
        btrim(v_item ->> 'content_md'), v_item -> 'options', false, true, false, v_uid
      )
      RETURNING id INTO v_id;

      INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
      VALUES (v_id, v_item -> 'correct_answer', COALESCE(btrim(v_item ->> 'explanation_md'), ''));

      v_results := v_results || jsonb_build_object('row', v_row, 'ok', true, 'id', v_id);
    EXCEPTION WHEN OTHERS THEN
      GET STACKED DIAGNOSTICS v_msg = MESSAGE_TEXT;
      v_results := v_results || jsonb_build_object('row', v_row, 'ok', false, 'message', v_msg);
    END;
  END LOOP;

  RETURN v_results;
END;
$$;

REVOKE EXECUTE ON FUNCTION public.teacher_import_questions(jsonb) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.teacher_import_questions(jsonb) TO authenticated;

-- 3) Tải câu hỏi luyện tập (thêm lọc câu đọc hiểu mã, trả lesson_id) -----------
DROP FUNCTION IF EXISTS public.get_practice_questions(uuid, public.topic_track, public.cognitive_level, public.question_type, text, integer);

CREATE OR REPLACE FUNCTION public.get_practice_questions(
  p_topic_id uuid DEFAULT NULL,
  p_track public.topic_track DEFAULT NULL,
  p_cognitive_level public.cognitive_level DEFAULT NULL,
  p_question_type public.question_type DEFAULT NULL,
  p_mode text DEFAULT 'random',
  p_limit integer DEFAULT 10,
  p_code_language text DEFAULT NULL
)
RETURNS TABLE (
  id uuid,
  topic_id uuid,
  lesson_id uuid,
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
  v_lang text := lower(NULLIF(btrim(COALESCE(p_code_language, '')), ''));
BEGIN
  PERFORM private.assert_can_use();

  IF p_mode NOT IN ('random', 'unanswered', 'wrong_only') THEN
    RAISE EXCEPTION 'Chế độ luyện tập không hợp lệ.' USING ERRCODE = '22023';
  END IF;

  IF v_lang IS NOT NULL AND v_lang NOT IN ('any', 'html', 'css', 'python', 'sql') THEN
    RAISE EXCEPTION 'Ngôn ngữ đoạn mã không hợp lệ.' USING ERRCODE = '22023';
  END IF;

  RETURN QUERY
  WITH eligible AS (
    SELECT q.id, q.topic_id, q.lesson_id, q.question_type, q.cognitive_level, q.track, q.content_md, q.options
    FROM public.questions q
    WHERE q.is_published = true
      AND q.is_archived = false
      AND (p_topic_id IS NULL OR q.topic_id = p_topic_id)
      AND (p_track IS NULL OR q.track = p_track)
      AND (p_cognitive_level IS NULL OR q.cognitive_level = p_cognitive_level)
      AND (p_question_type IS NULL OR q.question_type = p_question_type)
      AND (
        v_lang IS NULL
        OR (v_lang = 'any' AND q.content_md ~* '```(html|css|python|sql)')
        OR (v_lang <> 'any' AND q.content_md ~* ('```' || v_lang || '\M'))
      )
      AND NOT private.is_question_locked_for_user(q.id, v_uid)
  )
  SELECT e.id, e.topic_id, e.lesson_id, e.question_type, e.cognitive_level, e.track, e.content_md, e.options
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

REVOKE EXECUTE ON FUNCTION public.get_practice_questions(uuid, public.topic_track, public.cognitive_level, public.question_type, text, integer, text) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.get_practice_questions(uuid, public.topic_track, public.cognitive_level, public.question_type, text, integer, text) TO authenticated;

-- 4) Nộp câu luyện tập (kiểm tra định dạng, chặn đề kiểm tra, gợi ý lý thuyết) --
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
  v_is_correct boolean;
  v_score_ratio numeric(4,2);
  v_already_correct_today boolean;
  v_xp_earned integer := 0;
  v_attempt_id uuid;
  v_lesson jsonb;
  v_topic jsonb;
  v_k text;
BEGIN
  PERFORM private.assert_can_use();

  SELECT q.id, q.topic_id, q.lesson_id, q.question_type, q.cognitive_level
  INTO v_q
  FROM public.questions q
  WHERE q.id = p_question_id
    AND q.is_published = true
    AND q.is_archived = false;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'Câu hỏi không tồn tại hoặc không khả dụng.' USING ERRCODE = 'P0002';
  END IF;

  IF private.is_question_locked_for_user(p_question_id, v_uid) THEN
    RAISE EXCEPTION 'Câu hỏi này thuộc đề kiểm tra bạn chưa làm xong nên chưa thể luyện tập hoặc xem đáp án.' USING ERRCODE = '42501';
  END IF;

  -- Kiểm tra định dạng bài làm (không cho nộp rỗng để dò đáp án)
  IF p_selected_answer IS NULL OR jsonb_typeof(p_selected_answer) <> 'object' THEN
    RAISE EXCEPTION 'Bài làm không hợp lệ.' USING ERRCODE = '22023';
  END IF;
  IF v_q.question_type = 'mcq' THEN
    IF upper(COALESCE(p_selected_answer ->> 'answer', '')) NOT IN ('A', 'B', 'C', 'D') THEN
      RAISE EXCEPTION 'Hãy chọn một phương án A, B, C hoặc D.' USING ERRCODE = '22023';
    END IF;
  ELSE
    FOREACH v_k IN ARRAY ARRAY['a', 'b', 'c', 'd'] LOOP
      IF jsonb_typeof(p_selected_answer -> v_k) IS DISTINCT FROM 'boolean' THEN
        RAISE EXCEPTION 'Hãy chọn Đúng hoặc Sai cho cả 4 ý a, b, c, d.' USING ERRCODE = '22023';
      END IF;
    END LOOP;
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
    v_is_correct, v_score_ratio, v_xp_earned, LEAST(3600, GREATEST(0, COALESCE(p_time_spent_sec, 0)))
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

  SELECT jsonb_build_object('id', t.id, 'code', t.code, 'title', t.title, 'slug', t.slug)
  INTO v_topic
  FROM public.topics t WHERE t.id = v_q.topic_id;

  IF v_q.lesson_id IS NOT NULL THEN
    SELECT jsonb_build_object('id', l.id, 'title', l.title, 'slug', l.slug)
    INTO v_lesson
    FROM public.lessons l
    WHERE l.id = v_q.lesson_id AND l.is_published = true;
  END IF;

  RETURN jsonb_build_object(
    'attempt_id', v_attempt_id,
    'is_correct', v_is_correct,
    'score_ratio', v_score_ratio,
    'correct_answer', v_key.correct_answer,
    'explanation_md', v_key.explanation_md,
    'xp_earned', v_xp_earned,
    'topic', v_topic,
    'lesson', v_lesson
  );
END;
$$;

REVOKE EXECUTE ON FUNCTION public.submit_practice_answer(uuid, jsonb, integer) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.submit_practice_answer(uuid, jsonb, integer) TO authenticated;

-- 5) Gắn bài học liên quan cho câu hỏi ngân hàng --------------------------------
-- Chỉ cập nhật câu chưa có bài học; bài học xác định theo slug và phải cùng chủ đề.
UPDATE public.questions q
SET lesson_id = l.id
FROM (VALUES
  ('a987470f-0627-4444-a1a3-9c074233fbe9'::uuid, 'bai-1-cau-truc-dieu-khien-list-ham-python'),
  ('6feb66d6-af0c-4bb8-ab55-30c2d79555cb'::uuid, 'bai-1-cau-truc-dieu-khien-list-ham-python'),
  ('f66424c3-8ea1-4271-ab94-ba90df21dece'::uuid, 'bai-1-cau-truc-dieu-khien-list-ham-python'),
  ('70adbe46-cac0-4edb-a891-5562c5fa6b34'::uuid, 'bai-1-cau-truc-dieu-khien-list-ham-python'),
  ('f0da1f6b-6864-4b60-a2d2-8d5ebe1e2b53'::uuid, 'bai-1-cau-truc-dieu-khien-list-ham-python'),
  ('93d10d1d-f764-4ce4-a5cc-fe7473e65ac1'::uuid, 'bai-1-cau-truc-dieu-khien-list-ham-python'),
  ('6a7b52ef-8770-44bd-a228-3c3ae71b1e7b'::uuid, 'bai-1-cau-truc-dieu-khien-list-ham-python'),
  ('81fe8206-c29d-4f11-a807-b9b4f45f3827'::uuid, 'bai-1-cau-truc-dieu-khien-list-ham-python'),
  ('71a99def-a04d-4c87-ac54-d0d968d530f3'::uuid, 'bai-1-cau-truc-html-lien-ket-bang-bieu-mau'),
  ('d7b0b6a7-f3c4-49e2-a9fa-26ba39bccc85'::uuid, 'bai-1-cau-truc-html-lien-ket-bang-bieu-mau'),
  ('3886c72e-209d-4f19-a3a7-a14e64de20ca'::uuid, 'bai-1-cau-truc-html-lien-ket-bang-bieu-mau'),
  ('6b28d62a-e11d-40dd-a64b-0a8d0bc5ad7c'::uuid, 'bai-1-cau-truc-html-lien-ket-bang-bieu-mau'),
  ('0f037455-8de0-4ea5-a0da-db7380c28b98'::uuid, 'bai-1-cau-truc-html-lien-ket-bang-bieu-mau'),
  ('03833e2f-a86d-46ff-aa4a-2d823d8fda06'::uuid, 'bai-1-cau-truc-html-lien-ket-bang-bieu-mau'),
  ('8f36568d-3c36-4341-a705-377d6226307b'::uuid, 'bai-1-cau-truc-html-lien-ket-bang-bieu-mau'),
  ('3501671a-f0ad-40e8-a73b-f232a2e3ac4c'::uuid, 'bai-1-cau-truc-html-lien-ket-bang-bieu-mau'),
  ('939721e1-6042-40bf-a790-1905db791e50'::uuid, 'bai-1-cau-truc-html-lien-ket-bang-bieu-mau'),
  ('437be224-358d-464b-a052-12f9fb7c857a'::uuid, 'bai-1-cau-truc-html-lien-ket-bang-bieu-mau'),
  ('646beb72-1d3f-4763-a2fa-c8156823466b'::uuid, 'bai-1-cau-truc-html-lien-ket-bang-bieu-mau'),
  ('87750e0d-3ed6-4ee5-ae67-7e1e668ff63e'::uuid, 'bai-1-cau-truc-html-lien-ket-bang-bieu-mau'),
  ('e0790e95-8937-4246-aae7-78edc146dea5'::uuid, 'bai-1-cs-hoc-may-va-khoa-hoc-du-lieu'),
  ('b1736279-8e62-4a6d-a9c4-36bec4b8ce5d'::uuid, 'bai-1-cs-hoc-may-va-khoa-hoc-du-lieu'),
  ('eaf48241-e1a6-439a-a837-dde637cabfa7'::uuid, 'bai-1-cs-hoc-may-va-khoa-hoc-du-lieu'),
  ('62bcb267-911a-4e72-a8c2-f4a6bb4141b1'::uuid, 'bai-1-cs-hoc-may-va-khoa-hoc-du-lieu'),
  ('94a5c7ed-59fc-40c4-ae80-1d3117378f46'::uuid, 'bai-1-cs-hoc-may-va-khoa-hoc-du-lieu'),
  ('936d0b7d-2a50-43c1-aa92-1dbfce993b33'::uuid, 'bai-1-cs-hoc-may-va-khoa-hoc-du-lieu'),
  ('7c6bcee7-13df-4ffc-ad39-e5d277bd13ff'::uuid, 'bai-1-cs-tim-kiem-nhi-phan-sap-xep-do-phuc-tap'),
  ('5f3e6458-d89e-4d2d-a50e-eafea9728a68'::uuid, 'bai-1-cs-tim-kiem-nhi-phan-sap-xep-do-phuc-tap'),
  ('69c0d507-5101-4ccc-aa5f-ac4de91ff990'::uuid, 'bai-1-cs-tim-kiem-nhi-phan-sap-xep-do-phuc-tap'),
  ('f4d2bb8e-9668-446e-a0aa-adbace343318'::uuid, 'bai-1-cs-tim-kiem-nhi-phan-sap-xep-do-phuc-tap'),
  ('4425e434-0fa6-4cd6-a2a3-ac1bf33a56cb'::uuid, 'bai-1-cs-tim-kiem-nhi-phan-sap-xep-do-phuc-tap'),
  ('293f2fe7-1e66-40f6-a745-71063a265bda'::uuid, 'bai-1-csdl-quan-he-khoa-va-sql-co-ban'),
  ('18af7c1f-0928-4eda-adbd-0c2ca00a94be'::uuid, 'bai-1-csdl-quan-he-khoa-va-sql-co-ban'),
  ('4ab9e0df-000d-4b91-aa6a-a120e01c2ed3'::uuid, 'bai-1-csdl-quan-he-khoa-va-sql-co-ban'),
  ('487206df-d87b-4577-a095-f66e729cd507'::uuid, 'bai-1-csdl-quan-he-khoa-va-sql-co-ban'),
  ('889f3fb7-c4df-4a0f-aba1-9719f3dec570'::uuid, 'bai-1-csdl-quan-he-khoa-va-sql-co-ban'),
  ('2cc3afe1-ec4b-492b-af3c-879c60ab3fc7'::uuid, 'bai-1-gioi-thieu-tri-tue-nhan-tao-ai'),
  ('ad39c33e-8f33-487a-a9d9-d37aff840f21'::uuid, 'bai-1-gioi-thieu-tri-tue-nhan-tao-ai'),
  ('03c70bbd-d82c-4e9e-a31c-44fa75a5c57c'::uuid, 'bai-1-gioi-thieu-tri-tue-nhan-tao-ai'),
  ('a4a6900d-dfdd-4cc1-a345-df366e59b01d'::uuid, 'bai-1-gioi-thieu-tri-tue-nhan-tao-ai'),
  ('875db222-5436-4fd4-a441-0fdaba419d84'::uuid, 'bai-1-gioi-thieu-tri-tue-nhan-tao-ai'),
  ('06e25c88-d92d-4c8b-afa8-6a8f11dab5c3'::uuid, 'bai-1-gioi-thieu-tri-tue-nhan-tao-ai'),
  ('44b22611-1980-4559-ae08-7a53a30e7308'::uuid, 'bai-1-gioi-thieu-tri-tue-nhan-tao-ai'),
  ('3ec6fbe6-9237-46a1-a33e-16243165e26e'::uuid, 'bai-1-gioi-thieu-tri-tue-nhan-tao-ai'),
  ('401fc79a-f88c-413f-a3af-233c41114af3'::uuid, 'bai-1-gioi-thieu-tri-tue-nhan-tao-ai'),
  ('c6d4abd5-69ae-4298-aca1-35dca49be6c5'::uuid, 'bai-1-gioi-thieu-tri-tue-nhan-tao-ai'),
  ('bacb46e4-fa65-4069-a056-4a5e0ff99531'::uuid, 'bai-1-gioi-thieu-tri-tue-nhan-tao-ai'),
  ('ed842a8a-91fd-4db3-a877-7eee63713ebd'::uuid, 'bai-1-gioi-thieu-tri-tue-nhan-tao-ai'),
  ('d2628943-da89-497c-af41-8d06a1711a4a'::uuid, 'bai-1-gioi-thieu-tri-tue-nhan-tao-ai'),
  ('a18fb158-9d6b-42b8-a613-703669518e36'::uuid, 'bai-1-gioi-thieu-tri-tue-nhan-tao-ai'),
  ('f58b0cc7-8285-4268-a838-6be14e7bf0da'::uuid, 'bai-1-gioi-thieu-tri-tue-nhan-tao-ai'),
  ('f1591726-4c0d-4160-afd2-f851295d8311'::uuid, 'bai-1-gioi-thieu-tri-tue-nhan-tao-ai'),
  ('e9dda557-6b6f-485c-a593-44b86cd1d5af'::uuid, 'bai-1-gioi-thieu-tri-tue-nhan-tao-ai'),
  ('cfc4acf6-f31c-48f6-aeea-4fe78d99dceb'::uuid, 'bai-1-gioi-thieu-tri-tue-nhan-tao-ai'),
  ('0b6c619b-d603-42e8-a57c-2c4b2f91c6bf'::uuid, 'bai-1-gioi-thieu-tri-tue-nhan-tao-ai'),
  ('fd7f3a16-b48e-4a5b-ad02-bf975cd500a1'::uuid, 'bai-1-gioi-thieu-tri-tue-nhan-tao-ai'),
  ('53a64f83-c880-485a-ab42-98144359d4d4'::uuid, 'bai-1-gioi-thieu-tri-tue-nhan-tao-ai'),
  ('0e0f76de-7595-41cd-ad30-a11d1d990406'::uuid, 'bai-1-gioi-thieu-tri-tue-nhan-tao-ai'),
  ('9404ebbe-cd44-49bc-a763-ec6c104003ae'::uuid, 'bai-1-gioi-thieu-tri-tue-nhan-tao-ai'),
  ('442b950a-25df-4839-aad1-291599bb2c46'::uuid, 'bai-1-giu-gin-tinh-nhan-van-the-gioi-ao'),
  ('ea83260c-5e32-4533-a7c5-4e05ed45744d'::uuid, 'bai-1-giu-gin-tinh-nhan-van-the-gioi-ao'),
  ('540e5dbf-7955-4caf-a07a-c304cebdeac4'::uuid, 'bai-1-giu-gin-tinh-nhan-van-the-gioi-ao'),
  ('234d873d-1c6a-4707-a682-b8d557a57342'::uuid, 'bai-1-giu-gin-tinh-nhan-van-the-gioi-ao'),
  ('be8c7dfe-1f39-417e-a21a-35611cafa4ec'::uuid, 'bai-1-giu-gin-tinh-nhan-van-the-gioi-ao'),
  ('7ba8da31-fc47-4edc-a5e2-291e71ca7bcd'::uuid, 'bai-1-giu-gin-tinh-nhan-van-the-gioi-ao'),
  ('424d24d1-a057-4943-a667-2f9a85d91e93'::uuid, 'bai-1-giu-gin-tinh-nhan-van-the-gioi-ao'),
  ('14544bb1-8c59-4c61-ac20-d7e0d4ce033c'::uuid, 'bai-1-giu-gin-tinh-nhan-van-the-gioi-ao'),
  ('287ea07e-05e0-40f0-ac31-3df6f84e71f7'::uuid, 'bai-1-giu-gin-tinh-nhan-van-the-gioi-ao'),
  ('0bc3efef-9325-458f-acf0-a4ad2fd2b00f'::uuid, 'bai-1-giu-gin-tinh-nhan-van-the-gioi-ao'),
  ('4301e4ae-8d34-4167-a959-5032a68e20bd'::uuid, 'bai-1-giu-gin-tinh-nhan-van-the-gioi-ao'),
  ('a4b77d49-d22b-4732-a96b-1f1abce512f1'::uuid, 'bai-1-giu-gin-tinh-nhan-van-the-gioi-ao'),
  ('1dcd8595-ad0a-4c8f-a30e-c9857e419620'::uuid, 'bai-1-giu-gin-tinh-nhan-van-the-gioi-ao'),
  ('7dd6107d-ae6a-4559-a760-6db7d9132448'::uuid, 'bai-1-giu-gin-tinh-nhan-van-the-gioi-ao'),
  ('4ddc18b6-5544-418e-a687-f7611a6f9404'::uuid, 'bai-1-giu-gin-tinh-nhan-van-the-gioi-ao'),
  ('daedb34e-af6d-4a3d-a510-745930e0c3ee'::uuid, 'bai-1-giu-gin-tinh-nhan-van-the-gioi-ao'),
  ('2dc4ead8-dd63-401f-ad64-0940f388852c'::uuid, 'bai-1-giu-gin-tinh-nhan-van-the-gioi-ao'),
  ('94ce7487-ffe0-4fb3-a868-4a843642298a'::uuid, 'bai-1-giu-gin-tinh-nhan-van-the-gioi-ao'),
  ('47bf597b-56ea-41cc-aa8c-c6c100b255db'::uuid, 'bai-1-giu-gin-tinh-nhan-van-the-gioi-ao'),
  ('6a873eb7-ccea-4e23-a44a-15d20ea80d0f'::uuid, 'bai-1-giu-gin-tinh-nhan-van-the-gioi-ao'),
  ('275619ce-a93b-4303-a97d-16992830a3de'::uuid, 'bai-1-giu-gin-tinh-nhan-van-the-gioi-ao'),
  ('e79be08c-3a68-439c-af97-0a564549e610'::uuid, 'bai-1-giu-gin-tinh-nhan-van-the-gioi-ao'),
  ('fb20507e-bd1f-4caa-a22e-c0c2f89de1c1'::uuid, 'bai-1-giu-gin-tinh-nhan-van-the-gioi-ao'),
  ('e39a79c2-1c73-48ed-ad27-f0a813d3e8d3'::uuid, 'bai-1-giu-gin-tinh-nhan-van-the-gioi-ao'),
  ('89c88411-e29d-441a-ad81-c1874fd6860c'::uuid, 'bai-1-giu-gin-tinh-nhan-van-the-gioi-ao'),
  ('e8fce9a8-35c8-4bbc-a82e-031172349e51'::uuid, 'bai-1-giu-gin-tinh-nhan-van-the-gioi-ao'),
  ('49d9a1c9-81d5-4952-a2b7-ae811c981dc0'::uuid, 'bai-1-ict-phan-mem-tao-trang-web'),
  ('54c123b4-20e9-46cf-ad52-826fe5880bd6'::uuid, 'bai-1-ict-phan-mem-tao-trang-web'),
  ('df649d80-662e-4730-a696-cefe4afbaa28'::uuid, 'bai-1-ict-phan-mem-tao-trang-web'),
  ('a515699c-647e-4cb3-a8ee-93456e4927f5'::uuid, 'bai-1-ict-phan-mem-tao-trang-web'),
  ('48d2aa16-89c8-4550-a152-62ed13a124cb'::uuid, 'bai-1-ict-phan-mem-tao-trang-web'),
  ('538cfb2e-1b30-4c31-a380-749cac5d2142'::uuid, 'bai-1-ict-phan-mem-tao-trang-web'),
  ('5d052ea6-305d-474b-ac60-5dd1709c12bf'::uuid, 'bai-1-ict-phan-mem-tao-trang-web'),
  ('1a6de1ce-340c-4a6c-ae1b-cf5a168e2386'::uuid, 'bai-1-ict-phan-mem-tao-trang-web'),
  ('2c0aabf9-9f48-4c2f-a568-b9ce19823d78'::uuid, 'bai-1-ict-phan-mem-tao-trang-web'),
  ('995e53cc-194d-4c3c-aef8-e323f2d4ad96'::uuid, 'bai-1-ict-phan-mem-tao-trang-web'),
  ('d6c95c27-0012-4097-aa91-c09f6ea88164'::uuid, 'bai-1-ict-phan-mem-tao-trang-web'),
  ('07b90bb2-4cb3-45bb-a573-9ddb3e31fe80'::uuid, 'bai-1-ict-phan-mem-tao-trang-web'),
  ('c74541c5-5952-4791-a75e-fc6b613414fd'::uuid, 'bai-1-ict-phan-mem-tao-trang-web'),
  ('722c4d87-209b-4347-ae53-8fab2e088ec5'::uuid, 'bai-1-ict-phan-mem-tao-trang-web'),
  ('933b09b8-cf56-49d5-ad69-6726bd5f5f21'::uuid, 'bai-1-ict-phan-mem-tao-trang-web'),
  ('c7b575d6-270a-4886-a0b5-27ed17dc1820'::uuid, 'bai-1-ict-phan-mem-tao-trang-web'),
  ('bd5131e7-a2eb-446b-a693-2d8c375758af'::uuid, 'bai-1-ict-phan-mem-tao-trang-web'),
  ('4c3ff214-4c3a-4af0-aa4e-cc1653d193c1'::uuid, 'bai-1-ict-thiet-ke-va-khai-thac-csdl-quan-li'),
  ('50ac43c2-a95a-4766-a136-5e49cd77d039'::uuid, 'bai-1-ict-thiet-ke-va-khai-thac-csdl-quan-li'),
  ('783c1638-5470-4ece-a68c-471e218ea9cb'::uuid, 'bai-1-ict-thiet-ke-va-khai-thac-csdl-quan-li'),
  ('7bd52723-035e-4351-a739-61d383b7e368'::uuid, 'bai-1-ict-thiet-ke-va-khai-thac-csdl-quan-li'),
  ('50a779ec-f67a-4217-ada8-542755243444'::uuid, 'bai-1-ict-thiet-ke-va-khai-thac-csdl-quan-li'),
  ('670c6602-6b3d-4001-a2a0-a2c7d40100ea'::uuid, 'bai-1-ict-thiet-ke-va-khai-thac-csdl-quan-li'),
  ('a6fcb756-c045-43b9-a367-4dbb7ad00454'::uuid, 'bai-1-ict-thiet-ke-va-khai-thac-csdl-quan-li'),
  ('8393ffcc-81ac-452b-ac8f-0f1cbec3bbee'::uuid, 'bai-1-ict-thiet-ke-va-khai-thac-csdl-quan-li'),
  ('4213aa60-e202-4f5f-ac0e-6600b6b53c4a'::uuid, 'bai-1-nhom-nghe-dich-vu-va-quan-tri-cntt'),
  ('dc3a0e4d-d13a-4add-a974-c8029393116d'::uuid, 'bai-1-nhom-nghe-dich-vu-va-quan-tri-cntt'),
  ('8c6c1ea7-a4b8-482e-a52b-a03a7bb4581d'::uuid, 'bai-1-nhom-nghe-dich-vu-va-quan-tri-cntt'),
  ('e214f111-fbdf-4da1-ad71-8ef1f1386d7b'::uuid, 'bai-1-nhom-nghe-dich-vu-va-quan-tri-cntt'),
  ('86207e3c-2ee0-4f24-a47e-5000829f3319'::uuid, 'bai-1-nhom-nghe-dich-vu-va-quan-tri-cntt'),
  ('44b0bef5-bfb2-481a-a3c5-3c92ce6e0ac0'::uuid, 'bai-1-nhom-nghe-dich-vu-va-quan-tri-cntt'),
  ('88292bad-4944-44cb-a20b-3d7fddce185f'::uuid, 'bai-1-nhom-nghe-dich-vu-va-quan-tri-cntt'),
  ('1a5625c4-c8b1-4f98-ab39-f9ff0e3442a4'::uuid, 'bai-1-nhom-nghe-dich-vu-va-quan-tri-cntt'),
  ('f62f1e7e-d74e-47d1-a469-c04410bdf2dc'::uuid, 'bai-1-nhom-nghe-dich-vu-va-quan-tri-cntt'),
  ('2bdb644e-145c-4ca0-a587-cce68d30fa4c'::uuid, 'bai-1-nhom-nghe-dich-vu-va-quan-tri-cntt'),
  ('96af47ac-bd72-453b-af83-68be5622b44c'::uuid, 'bai-1-nhom-nghe-dich-vu-va-quan-tri-cntt'),
  ('9df6e6d5-beda-4ba2-a28a-d57c7ff63064'::uuid, 'bai-1-thiet-bi-mang-va-giao-thuc-tcp-ip'),
  ('e1dee731-17a3-45d2-ad03-0013b62e4dae'::uuid, 'bai-1-thiet-bi-mang-va-giao-thuc-tcp-ip'),
  ('ee2852ea-3256-4fba-a5ad-f790f24a9ba5'::uuid, 'bai-1-thiet-bi-mang-va-giao-thuc-tcp-ip'),
  ('6e91b196-899b-46ee-aa25-33756e8b2153'::uuid, 'bai-1-thiet-bi-mang-va-giao-thuc-tcp-ip'),
  ('2107e91d-2523-42d2-ab76-550689cd34ad'::uuid, 'bai-1-thiet-bi-mang-va-giao-thuc-tcp-ip'),
  ('0a4f0768-28d0-48f5-a0a0-e9adc101e481'::uuid, 'bai-1-thiet-bi-mang-va-giao-thuc-tcp-ip'),
  ('3a89dfaa-67a5-495b-a6e3-59d7e34eba52'::uuid, 'bai-1-thiet-bi-mang-va-giao-thuc-tcp-ip'),
  ('587479ac-b896-4e65-a064-d1a73b4c73cc'::uuid, 'bai-1-thiet-bi-mang-va-giao-thuc-tcp-ip'),
  ('617d8ac2-d0f6-431b-adb2-7899e98a1e11'::uuid, 'bai-1-thiet-bi-mang-va-giao-thuc-tcp-ip'),
  ('30bfe0a9-df40-4d28-af12-8cb4e93807ae'::uuid, 'bai-1-thiet-bi-mang-va-giao-thuc-tcp-ip'),
  ('81e0085f-6b3c-4838-a134-6e679acd8f89'::uuid, 'bai-1-thiet-bi-mang-va-giao-thuc-tcp-ip'),
  ('ace8d950-2aae-4267-a15d-716164e126f7'::uuid, 'bai-1-thiet-bi-mang-va-giao-thuc-tcp-ip'),
  ('cf8ed772-8d2e-4205-a033-7ef223e24d77'::uuid, 'bai-1-thiet-bi-mang-va-giao-thuc-tcp-ip'),
  ('5a01773f-1e25-4571-abaa-e57d53645ca7'::uuid, 'bai-1-thiet-bi-mang-va-giao-thuc-tcp-ip'),
  ('71b0808b-98f4-4cc0-a5fc-a79446604fb2'::uuid, 'bai-1-thiet-bi-mang-va-giao-thuc-tcp-ip'),
  ('27771d06-3188-497b-ade6-152e15d43255'::uuid, 'bai-1-thiet-bi-mang-va-giao-thuc-tcp-ip'),
  ('2e7ea6d8-abc8-438c-aec1-7bf13bfe5e7f'::uuid, 'bai-1-thiet-bi-mang-va-giao-thuc-tcp-ip'),
  ('83178ff2-cc2c-47f9-a34a-c939d3d47495'::uuid, 'bai-1-thiet-bi-mang-va-giao-thuc-tcp-ip'),
  ('e8db3849-0bf9-4c96-aaab-9d737878d77a'::uuid, 'bai-1-thiet-bi-mang-va-giao-thuc-tcp-ip'),
  ('e9af7a61-910c-4c71-ab27-aa4d8cdcff86'::uuid, 'bai-1-thiet-bi-mang-va-giao-thuc-tcp-ip'),
  ('937c5ce0-650c-4c6a-a158-6ebbbe184ef7'::uuid, 'bai-1-thiet-bi-mang-va-giao-thuc-tcp-ip'),
  ('348b76c2-926a-4aad-a2ac-e5eead4dd775'::uuid, 'bai-1-thiet-bi-mang-va-giao-thuc-tcp-ip'),
  ('1d77814e-1823-4f24-afd0-5148632704e2'::uuid, 'bai-1-thiet-bi-mang-va-giao-thuc-tcp-ip'),
  ('66b7f277-997a-4d70-a2e6-b26916b106af'::uuid, 'bai-2-bao-ve-du-lieu-va-phap-luat-so'),
  ('c4b9fd37-e50a-424d-a60a-c4ff45751959'::uuid, 'bai-2-bao-ve-du-lieu-va-phap-luat-so'),
  ('c06d9948-2b50-4c67-aaed-6894945abcf7'::uuid, 'bai-2-bao-ve-du-lieu-va-phap-luat-so'),
  ('4d232f4e-2ab1-4aa2-a801-b8fe32268f99'::uuid, 'bai-2-bao-ve-du-lieu-va-phap-luat-so'),
  ('c67ae270-a93c-4da9-a7e0-4c329e634ebf'::uuid, 'bai-2-bao-ve-du-lieu-va-phap-luat-so'),
  ('ae442f43-10b5-4831-a750-4fe01a004ae5'::uuid, 'bai-2-bao-ve-du-lieu-va-phap-luat-so'),
  ('c4b02674-eb0a-47d8-a13a-74a29f12e933'::uuid, 'bai-2-chia-se-tai-nguyen-mang-va-thiet-bi-di-dong'),
  ('38b4cedb-ae33-459a-ab94-1545fad2a7b2'::uuid, 'bai-2-chia-se-tai-nguyen-mang-va-thiet-bi-di-dong'),
  ('ad18e892-957c-4b56-ae52-bc387489076c'::uuid, 'bai-2-chia-se-tai-nguyen-mang-va-thiet-bi-di-dong'),
  ('fca79309-7b7c-4962-a1cc-9e8379ae48e4'::uuid, 'bai-2-cs-cac-thuat-toan-sap-xep-va-de-quy'),
  ('70a9e4d3-49de-46d7-a562-fbf8c3515ca0'::uuid, 'bai-2-cs-cac-thuat-toan-sap-xep-va-de-quy'),
  ('cef69885-1796-4f0c-a0d9-863356315415'::uuid, 'bai-2-cs-cac-thuat-toan-sap-xep-va-de-quy'),
  ('f01c1539-c3fd-4259-add5-5caa6893964d'::uuid, 'bai-2-cs-cac-thuat-toan-sap-xep-va-de-quy'),
  ('c1c57a53-14b5-409a-af8d-4924f3ddbc51'::uuid, 'bai-2-cs-cac-thuat-toan-sap-xep-va-de-quy'),
  ('2395f6a9-4d01-42b3-ace9-c535622aa817'::uuid, 'bai-2-cs-cac-thuat-toan-sap-xep-va-de-quy'),
  ('93b23a26-a4ea-47b6-a8ae-552a99244635'::uuid, 'bai-2-cs-cac-thuat-toan-sap-xep-va-de-quy'),
  ('4a109685-7bd2-4ab2-aac9-e0b46963fc4a'::uuid, 'bai-2-cs-cac-thuat-toan-sap-xep-va-de-quy'),
  ('f7492cd4-7b49-4150-af08-7ade403cc64b'::uuid, 'bai-2-cs-cac-thuat-toan-sap-xep-va-de-quy'),
  ('9a35cc3a-249d-4827-a55d-9080e0b689a5'::uuid, 'bai-2-cs-cac-thuat-toan-sap-xep-va-de-quy'),
  ('8e9733d6-f1ad-4177-a38c-0ed61572eb42'::uuid, 'bai-2-cs-cac-thuat-toan-sap-xep-va-de-quy'),
  ('fa0c9986-0339-46ea-a8db-63af10cba2af'::uuid, 'bai-2-cs-khoa-hoc-du-lieu'),
  ('238fc97f-35ff-4392-a8a4-5e84d5f2af78'::uuid, 'bai-2-cs-khoa-hoc-du-lieu'),
  ('831b14aa-bc03-4b6b-abc0-3b5597871d03'::uuid, 'bai-2-cs-khoa-hoc-du-lieu'),
  ('75e5bd2a-4eeb-4f89-a573-64ade4b19a7c'::uuid, 'bai-2-cs-khoa-hoc-du-lieu'),
  ('9e9cd4ac-26ae-4306-a72a-50d3ef963e46'::uuid, 'bai-2-cs-khoa-hoc-du-lieu'),
  ('b8ef5fe6-3c97-4fc2-a95f-435ce3c2c86a'::uuid, 'bai-2-cs-khoa-hoc-du-lieu'),
  ('d9aea55b-ff50-4595-af31-d3501fdc5b61'::uuid, 'bai-2-cs-khoa-hoc-du-lieu'),
  ('5dd36761-47e9-4275-a207-e31192c1f2a6'::uuid, 'bai-2-cs-khoa-hoc-du-lieu'),
  ('57c7b750-5189-48ea-abf2-25920b4f8eef'::uuid, 'bai-2-cs-khoa-hoc-du-lieu'),
  ('f1f70c38-7ae0-435e-a829-e5d28d441954'::uuid, 'bai-2-cs-thiet-ke-mo-dun-mang-2-chieu-kiem-thu'),
  ('6bcd0d7a-b457-4fa0-a3e9-d0ad07ae9765'::uuid, 'bai-2-cs-thiet-ke-mo-dun-mang-2-chieu-kiem-thu'),
  ('41cd7c75-4e99-45f2-ac52-32f7c6aeaa50'::uuid, 'bai-2-cs-thiet-ke-mo-dun-mang-2-chieu-kiem-thu'),
  ('ba1f3c65-de51-4253-ae67-9ef588d24c00'::uuid, 'bai-2-cs-thiet-ke-mo-dun-mang-2-chieu-kiem-thu'),
  ('454ed98e-ce2b-4ce0-aa37-9d449ea492c6'::uuid, 'bai-2-cs-thiet-ke-mo-dun-mang-2-chieu-kiem-thu'),
  ('609abe2a-e000-4cd1-a216-c3d15c28703c'::uuid, 'bai-2-cs-thiet-ke-mo-dun-mang-2-chieu-kiem-thu'),
  ('a060ba08-f5f8-4f36-ad93-28e0883bc516'::uuid, 'bai-2-cs-thiet-ke-mo-dun-mang-2-chieu-kiem-thu'),
  ('1484f930-99c7-4786-a8dd-760b166588f2'::uuid, 'bai-2-cs-thiet-ke-mo-dun-mang-2-chieu-kiem-thu'),
  ('35684855-1218-4183-aed5-e5b1874fe288'::uuid, 'bai-2-da-phuong-tien-va-bo-cuc-html5'),
  ('237d995e-4c6d-4b16-ac68-1ed043e04f61'::uuid, 'bai-2-da-phuong-tien-va-bo-cuc-html5'),
  ('eb504009-b512-41b2-a148-64b9ea2c6de6'::uuid, 'bai-2-da-phuong-tien-va-bo-cuc-html5'),
  ('6bf0dbe6-317b-4c6f-a602-5f4f8f438cd8'::uuid, 'bai-2-da-phuong-tien-va-bo-cuc-html5'),
  ('70b502c9-b9ca-4b25-ac6d-e7a14e019e41'::uuid, 'bai-2-da-phuong-tien-va-bo-cuc-html5'),
  ('107a4f77-d7a9-45a9-a650-495fa9531e2a'::uuid, 'bai-2-da-phuong-tien-va-bo-cuc-html5'),
  ('630fbce3-9c72-4603-a5ae-1feb29203247'::uuid, 'bai-2-da-phuong-tien-va-bo-cuc-html5'),
  ('d6f1016a-78bc-4dd3-a41a-bd7b3fc97312'::uuid, 'bai-2-danh-sach-bang-va-lien-ket-html'),
  ('7262a8a7-565e-441a-af75-d8fdc0c70b00'::uuid, 'bai-2-danh-sach-bang-va-lien-ket-html'),
  ('422945fc-79fc-4c4e-aba0-912728893b2a'::uuid, 'bai-2-danh-sach-bang-va-lien-ket-html'),
  ('357a2117-5ae6-467b-a883-fbcf2a699a41'::uuid, 'bai-2-danh-sach-bang-va-lien-ket-html'),
  ('9b3988cd-7c93-479c-a957-2d572b39bdab'::uuid, 'bai-2-danh-sach-bang-va-lien-ket-html'),
  ('b52fa437-f780-45eb-aeb0-771acaaaa702'::uuid, 'bai-2-danh-sach-bang-va-lien-ket-html'),
  ('44e8c588-5e36-4d04-a367-0bc7bf93085b'::uuid, 'bai-2-danh-sach-bang-va-lien-ket-html'),
  ('adcae104-075c-49a3-a73e-1c5538853f25'::uuid, 'bai-2-danh-sach-bang-va-lien-ket-html'),
  ('b9a80612-016a-424f-a82f-d55aafa80082'::uuid, 'bai-2-danh-sach-bang-va-lien-ket-html'),
  ('52b22c58-1527-4abf-ab91-5288d7affa68'::uuid, 'bai-2-danh-sach-bang-va-lien-ket-html'),
  ('3ff022fc-fd28-42af-a989-f7601615c7ca'::uuid, 'bai-2-danh-sach-bang-va-lien-ket-html'),
  ('32a8f264-4f89-4dad-af89-00e08e7033a6'::uuid, 'bai-2-danh-sach-bang-va-lien-ket-html'),
  ('0e5950c1-d85b-4aff-a3be-016f17641b8b'::uuid, 'bai-2-danh-sach-bang-va-lien-ket-html'),
  ('21616ecf-d92e-4402-a102-dd70035cbc2c'::uuid, 'bai-2-danh-sach-bang-va-lien-ket-html'),
  ('f4f59daa-1450-4318-a4e6-ec5ef062eb65'::uuid, 'bai-2-danh-sach-bang-va-lien-ket-html'),
  ('b5183433-5c81-4249-a1dc-7399e03cd185'::uuid, 'bai-2-danh-sach-bang-va-lien-ket-html'),
  ('2ccd86ad-063f-4cdb-ac17-792ce456a79a'::uuid, 'bai-2-danh-sach-bang-va-lien-ket-html'),
  ('492bb6cf-c4f2-4fec-a2d0-b5d6a186eefb'::uuid, 'bai-2-dinh-dang-css-bo-chon-box-model'),
  ('4afc94a2-4b4d-4847-ac58-a1b4ae66fd31'::uuid, 'bai-2-dinh-dang-css-bo-chon-box-model'),
  ('7859e24b-80df-4334-aa4c-29a3f3b0ac4b'::uuid, 'bai-2-dinh-dang-css-bo-chon-box-model'),
  ('c44a9c17-46d5-4b80-a3a7-34d77e2aaa10'::uuid, 'bai-2-dinh-dang-css-bo-chon-box-model'),
  ('1c86dcdf-ee5c-4b77-a710-4b4ca35e685b'::uuid, 'bai-2-giao-thuc-mang-tcp-ip-va-dia-chi-ip'),
  ('5f99e610-cb87-4af1-aaa5-3363ecc9289d'::uuid, 'bai-2-giao-thuc-mang-tcp-ip-va-dia-chi-ip'),
  ('91f3b73d-cd54-4d00-a961-cae1081e9d07'::uuid, 'bai-2-giao-thuc-mang-tcp-ip-va-dia-chi-ip'),
  ('ecadad21-983d-4382-a8da-ec8579cbf000'::uuid, 'bai-2-giao-thuc-mang-tcp-ip-va-dia-chi-ip'),
  ('94d86e7b-8d7b-40cc-a723-b426abc0847a'::uuid, 'bai-2-giao-thuc-mang-tcp-ip-va-dia-chi-ip'),
  ('e55a6f1f-b5a5-4413-a568-afeb1a9ba6a9'::uuid, 'bai-2-giao-thuc-mang-tcp-ip-va-dia-chi-ip'),
  ('ed47663a-8f81-465c-a717-c7518a3400b0'::uuid, 'bai-2-giao-thuc-mang-tcp-ip-va-dia-chi-ip'),
  ('8f00a064-039e-40dc-a16a-cd6957b30618'::uuid, 'bai-2-giao-thuc-mang-tcp-ip-va-dia-chi-ip'),
  ('4d8d0efe-7be9-4d16-a654-f7cbad1ecf3f'::uuid, 'bai-2-giao-thuc-mang-tcp-ip-va-dia-chi-ip'),
  ('506dc999-d888-4a5b-a7b5-ab26bd7a71a3'::uuid, 'bai-2-giao-thuc-mang-tcp-ip-va-dia-chi-ip'),
  ('32742cf5-a242-4ec4-ad10-045ac022e5a8'::uuid, 'bai-2-giao-thuc-mang-tcp-ip-va-dia-chi-ip'),
  ('98b627f9-9543-4942-a812-6b6d05b2f233'::uuid, 'bai-2-giao-thuc-mang-tcp-ip-va-dia-chi-ip'),
  ('5428db86-194c-455f-a613-70ede7eb695e'::uuid, 'bai-2-giao-thuc-mang-tcp-ip-va-dia-chi-ip'),
  ('422b8b4a-6df6-4976-a2df-8662e006be53'::uuid, 'bai-2-giao-thuc-mang-tcp-ip-va-dia-chi-ip'),
  ('fc012d2c-2528-4582-ae03-566c2db16a79'::uuid, 'bai-2-he-qtcsdl-kien-truc-va-bao-mat-csdl'),
  ('aad73edf-811f-423c-a207-3cf154f92990'::uuid, 'bai-2-he-qtcsdl-kien-truc-va-bao-mat-csdl'),
  ('3786e1b9-76e8-4085-a53d-3d5c3bfa0125'::uuid, 'bai-2-he-qtcsdl-kien-truc-va-bao-mat-csdl'),
  ('2b843bef-8670-4871-a42b-1057674ae21a'::uuid, 'bai-2-he-qtcsdl-kien-truc-va-bao-mat-csdl'),
  ('f9ea9f33-f048-4429-a110-1246eeea528f'::uuid, 'bai-2-he-qtcsdl-kien-truc-va-bao-mat-csdl'),
  ('e8d0c27a-f7bb-42c5-a82c-80dacdbded45'::uuid, 'bai-2-he-qtcsdl-kien-truc-va-bao-mat-csdl'),
  ('4d36179f-a8a5-4a2d-ad5b-50af3f49b869'::uuid, 'bai-2-he-qtcsdl-kien-truc-va-bao-mat-csdl'),
  ('16d25025-6b2e-4219-a61e-0226d0abb0b4'::uuid, 'bai-2-ict-da-phuong-tien-bieu-mau-xuat-ban-web'),
  ('3a0a0551-31c4-440b-a7bc-3e8096918d53'::uuid, 'bai-2-ict-da-phuong-tien-bieu-mau-xuat-ban-web'),
  ('6eb54091-c141-4e4d-aa9a-e61f420cb5e5'::uuid, 'bai-2-ict-da-phuong-tien-bieu-mau-xuat-ban-web'),
  ('c0c587d5-9dbf-4ac1-a8b2-3c67b9966968'::uuid, 'bai-2-ict-da-phuong-tien-bieu-mau-xuat-ban-web'),
  ('a5e3eaae-4286-4222-a657-01b14c690f27'::uuid, 'bai-2-ict-da-phuong-tien-bieu-mau-xuat-ban-web'),
  ('5c791938-c732-4540-ae19-92669dd401a7'::uuid, 'bai-2-ict-da-phuong-tien-bieu-mau-xuat-ban-web'),
  ('a44c40ef-ad94-4b98-ac2d-c29257bacd5b'::uuid, 'bai-2-ict-da-phuong-tien-bieu-mau-xuat-ban-web'),
  ('4d6db5ea-44f1-480b-ac3d-8870ace321f1'::uuid, 'bai-2-ict-truy-van-thong-ke-khai-thac-csdl'),
  ('dd2f154f-c4b8-48dd-a0fd-7d0ae7e5acea'::uuid, 'bai-2-ict-truy-van-thong-ke-khai-thac-csdl'),
  ('2bba8c67-c783-4be1-a813-4192abcac76b'::uuid, 'bai-2-ict-truy-van-thong-ke-khai-thac-csdl'),
  ('fce0549c-b933-4aa8-a0e7-e1df1a229ef3'::uuid, 'bai-2-ict-truy-van-thong-ke-khai-thac-csdl'),
  ('817e946a-5532-4eaa-af16-a193770d6a0d'::uuid, 'bai-2-ict-truy-van-thong-ke-khai-thac-csdl'),
  ('e92995b3-9f51-44c1-abc7-df7d33c9f3dc'::uuid, 'bai-2-ict-truy-van-thong-ke-khai-thac-csdl'),
  ('13ffa3dc-f947-45b6-a991-68eef5ce5a92'::uuid, 'bai-2-ict-truy-van-thong-ke-khai-thac-csdl'),
  ('84157d0b-a986-4a9e-a1ed-b7c6b2745bc0'::uuid, 'bai-2-ict-truy-van-thong-ke-khai-thac-csdl'),
  ('c3d2fa72-b0b7-4ff8-afb8-79a6e1f56b60'::uuid, 'bai-2-ict-truy-van-thong-ke-khai-thac-csdl'),
  ('2048eadd-9ae7-4580-a41b-dcbc71dd59e7'::uuid, 'bai-2-ict-truy-van-thong-ke-khai-thac-csdl'),
  ('1964e525-a4db-49bf-ae09-3fe48a38fc78'::uuid, 'bai-2-ict-truy-van-thong-ke-khai-thac-csdl'),
  ('e6f4c66a-866c-4312-ab82-888ad54e756e'::uuid, 'bai-2-ict-truy-van-thong-ke-khai-thac-csdl'),
  ('ef35029f-acd1-47a5-a795-05d4e898cc08'::uuid, 'bai-2-ict-truy-van-thong-ke-khai-thac-csdl'),
  ('9136faa6-5b09-4e0e-a007-21c5ce25c7b5'::uuid, 'bai-2-ict-truy-van-thong-ke-khai-thac-csdl'),
  ('55e71d30-3df6-4669-a4fa-c60c8165daeb'::uuid, 'bai-2-ict-truy-van-thong-ke-khai-thac-csdl'),
  ('901a1258-1d68-470f-a29d-ce10a5ff8751'::uuid, 'bai-2-ict-truy-van-thong-ke-khai-thac-csdl'),
  ('aea48e5f-f7f1-4121-ad20-2d89ab47f79e'::uuid, 'bai-2-ict-truy-van-thong-ke-khai-thac-csdl'),
  ('70aad8bf-41e1-4504-a9c2-262d63834830'::uuid, 'bai-2-ngon-ngu-truy-van-sql-co-ban'),
  ('bfbb3556-f27b-448f-a752-e7c9f60a3a2c'::uuid, 'bai-2-ngon-ngu-truy-van-sql-co-ban'),
  ('d545ee6e-2a73-481f-afe0-4aad6d8dfa00'::uuid, 'bai-2-ngon-ngu-truy-van-sql-co-ban'),
  ('028e1196-8d53-49c8-a3aa-d8fd9c92f387'::uuid, 'bai-2-ngon-ngu-truy-van-sql-co-ban'),
  ('2e8a0c6b-6a7c-4663-a3e0-0b6f8b6de913'::uuid, 'bai-2-ngon-ngu-truy-van-sql-co-ban'),
  ('988635a3-5656-4808-a40b-24f104738c96'::uuid, 'bai-2-nhom-nghe-quan-tri-cntt'),
  ('40034920-7d6a-435f-a961-aa9b7c7ef2ff'::uuid, 'bai-2-nhom-nghe-quan-tri-cntt'),
  ('a98156fb-01e6-4278-ae21-70c292f76685'::uuid, 'bai-2-nhom-nghe-quan-tri-cntt'),
  ('0ef96a75-0fff-4396-a6fc-e5a887e475cd'::uuid, 'bai-2-nhom-nghe-quan-tri-cntt'),
  ('8eabcc5a-f60c-4a7d-a786-71b1aa34b101'::uuid, 'bai-2-nhom-nghe-quan-tri-cntt'),
  ('e20d52ab-05eb-4647-af54-9568bc73a48e'::uuid, 'bai-2-nhom-nghe-quan-tri-cntt'),
  ('aa87f28f-66fc-4c37-a555-aa6a9ae1628f'::uuid, 'bai-2-nhom-nghe-quan-tri-cntt'),
  ('60d7d095-04bb-41aa-a44f-11e93a7352e9'::uuid, 'bai-2-nhom-nghe-quan-tri-cntt'),
  ('ece0b876-6d94-42fa-af9a-8b1d46119102'::uuid, 'bai-2-nhom-nghe-quan-tri-cntt'),
  ('d77f600e-c784-4a7e-ab53-55df796d2c23'::uuid, 'bai-2-nhom-nghe-quan-tri-cntt'),
  ('86507e63-015c-4160-af3c-d072d620a358'::uuid, 'bai-2-ung-dung-va-canh-bao-rui-ro-ai'),
  ('c07f7aaf-6af3-4796-a84c-41195de22ee8'::uuid, 'bai-2-ung-dung-va-canh-bao-rui-ro-ai'),
  ('c91c80f1-41e4-4063-a6ac-0ef2cef8f44f'::uuid, 'bai-2-ung-dung-va-canh-bao-rui-ro-ai'),
  ('5b364b5b-3c1c-4b94-a4b4-e47cfcc00922'::uuid, 'bai-2-ung-dung-va-canh-bao-rui-ro-ai'),
  ('4ea2da4b-bf39-4cac-ae6a-db28a6e25462'::uuid, 'bai-2-ung-dung-va-canh-bao-rui-ro-ai'),
  ('9d37b605-a12b-4c22-a263-3ec18385099a'::uuid, 'bai-2-ung-dung-va-canh-bao-rui-ro-ai'),
  ('3a88c04e-35c2-436c-a005-2e454ec2babf'::uuid, 'bai-2-ung-dung-va-canh-bao-rui-ro-ai'),
  ('24972a0a-9f97-499c-aa6d-488cf93376ee'::uuid, 'bai-2-vong-lap-xau-va-danh-sach-python'),
  ('4e6f7f22-2a78-4097-acf8-638db836a60c'::uuid, 'bai-2-vong-lap-xau-va-danh-sach-python'),
  ('347995f2-4886-4fbe-aa33-ea612097396f'::uuid, 'bai-2-vong-lap-xau-va-danh-sach-python'),
  ('78c2ab16-b6e9-4fee-a59a-61f5740a4698'::uuid, 'bai-2-vong-lap-xau-va-danh-sach-python'),
  ('70e53231-54e7-47fb-aa52-58d26b7fdba6'::uuid, 'bai-2-vong-lap-xau-va-danh-sach-python'),
  ('ba28c14f-cae4-4ffa-ae4a-314ba4015e90'::uuid, 'bai-2-vong-lap-xau-va-danh-sach-python'),
  ('4b490981-0868-46b0-af4e-bdf6c3bd11dd'::uuid, 'bai-3-ai-tri-thuc-suy-luan-hoc-va-linh-vuc-phat-trien'),
  ('64cf4690-e363-4b51-a3f8-ce7dcce461eb'::uuid, 'bai-3-ai-tri-thuc-suy-luan-hoc-va-linh-vuc-phat-trien'),
  ('95a9a37b-e948-496f-ae0a-c8319d986beb'::uuid, 'bai-3-ai-tri-thuc-suy-luan-hoc-va-linh-vuc-phat-trien'),
  ('92977a34-5733-4336-a994-a2e0417d5664'::uuid, 'bai-3-ai-tri-thuc-suy-luan-hoc-va-linh-vuc-phat-trien'),
  ('9ec497eb-a476-4825-a008-ece016368072'::uuid, 'bai-3-ai-tri-thuc-suy-luan-hoc-va-linh-vuc-phat-trien'),
  ('85785296-0067-455e-aad4-e2a2d3ffa5c8'::uuid, 'bai-3-ai-tri-thuc-suy-luan-hoc-va-linh-vuc-phat-trien'),
  ('eebafffd-c604-42dc-aa11-215aa69f8e1c'::uuid, 'bai-3-ai-tri-thuc-suy-luan-hoc-va-linh-vuc-phat-trien'),
  ('15e4e36e-052c-47aa-a969-7f9b53a9addf'::uuid, 'bai-3-ai-tri-thuc-suy-luan-hoc-va-linh-vuc-phat-trien'),
  ('e03a4118-54d6-4fc7-a46c-b767059a06f2'::uuid, 'bai-3-ai-tri-thuc-suy-luan-hoc-va-linh-vuc-phat-trien'),
  ('d75deebe-294e-4ad1-af03-193f1c47f43a'::uuid, 'bai-3-ai-tri-thuc-suy-luan-hoc-va-linh-vuc-phat-trien'),
  ('1251c56e-a0ae-4633-a868-97073f174977'::uuid, 'bai-3-ai-tri-thuc-suy-luan-hoc-va-linh-vuc-phat-trien'),
  ('3c3a814e-c8c6-4750-a997-a16cf0dac6a0'::uuid, 'bai-3-ai-tri-thuc-suy-luan-hoc-va-linh-vuc-phat-trien'),
  ('12369c11-5c4a-4695-a1b6-af18a0e5cd2e'::uuid, 'bai-3-ai-tri-thuc-suy-luan-hoc-va-linh-vuc-phat-trien'),
  ('635d9b4f-d39b-44a9-a967-0b9e7ea8618f'::uuid, 'bai-3-ai-tri-thuc-suy-luan-hoc-va-linh-vuc-phat-trien'),
  ('efce5c3d-a0dd-4022-aced-e766c8ff247c'::uuid, 'bai-3-ai-tri-thuc-suy-luan-hoc-va-linh-vuc-phat-trien'),
  ('60475716-8685-4dd1-a9e8-d58c35e1ad62'::uuid, 'bai-3-ai-tri-thuc-suy-luan-hoc-va-linh-vuc-phat-trien'),
  ('8649dfce-3e87-42f4-a37a-097b8693b7e4'::uuid, 'bai-3-ai-tri-thuc-suy-luan-hoc-va-linh-vuc-phat-trien'),
  ('c2049178-1887-4340-a07a-0a3742824643'::uuid, 'bai-3-ai-tri-thuc-suy-luan-hoc-va-linh-vuc-phat-trien'),
  ('8acb8dd9-af82-4cad-adb1-4a2d898e3761'::uuid, 'bai-3-cs-ki-thuat-mo-phong'),
  ('773e61a6-65eb-4cd3-a712-13709b3615f8'::uuid, 'bai-3-cs-ki-thuat-mo-phong'),
  ('c6075f53-a37a-48de-a648-f072b94e3e08'::uuid, 'bai-3-cs-ki-thuat-mo-phong'),
  ('ab0e0996-b888-46fc-a76d-37954531debe'::uuid, 'bai-3-cs-ki-thuat-mo-phong'),
  ('3c7148fd-f358-4699-a258-88c1c869df74'::uuid, 'bai-3-cs-ki-thuat-mo-phong'),
  ('74cfeb96-f6c8-4362-a48d-588b278a1ec4'::uuid, 'bai-3-cs-ki-thuat-mo-phong'),
  ('664567ed-d73d-45e2-ab5d-1b8634b1bedb'::uuid, 'bai-3-ham-def-va-pham-vi-bien-python'),
  ('d7030c75-0402-45c6-ad37-5e3ec10cc10f'::uuid, 'bai-3-ham-def-va-pham-vi-bien-python'),
  ('7ad9d248-25bb-43a9-ab4f-3522d8296960'::uuid, 'bai-3-ham-def-va-pham-vi-bien-python'),
  ('ede55de1-71cc-4d37-a93a-15410394a33f'::uuid, 'bai-3-ham-def-va-pham-vi-bien-python'),
  ('1cb9efaf-19b6-493b-a4be-50e3b4b5894d'::uuid, 'bai-3-ham-def-va-pham-vi-bien-python'),
  ('5892d504-62a4-4741-aeb5-c7d1a6fa6fbd'::uuid, 'bai-3-ict-heidisql-sao-luu-phuc-hoi-ung-dung-csdl'),
  ('55a821d5-fab1-426e-ae9e-fd39627a2356'::uuid, 'bai-3-ict-heidisql-sao-luu-phuc-hoi-ung-dung-csdl'),
  ('d7f0aa69-8a12-4fcb-a2b5-fadc79779bb7'::uuid, 'bai-3-ict-heidisql-sao-luu-phuc-hoi-ung-dung-csdl'),
  ('da5e2f7b-2e0b-42dd-a06a-ab956c7457a9'::uuid, 'bai-3-ict-heidisql-sao-luu-phuc-hoi-ung-dung-csdl'),
  ('6076e7bf-a72f-445d-a1cf-40043dafe8e2'::uuid, 'bai-3-ict-heidisql-sao-luu-phuc-hoi-ung-dung-csdl'),
  ('8ac1311a-01cb-459e-ae12-eb2d9cb75240'::uuid, 'bai-3-ict-mau-thiet-ke-responsive-ten-mien-chia-se-quyen'),
  ('033ca3f9-2057-4f08-a04a-dff9003326f2'::uuid, 'bai-3-ict-mau-thiet-ke-responsive-ten-mien-chia-se-quyen'),
  ('0ca127d9-7f7f-43f0-a0af-1df563f6853f'::uuid, 'bai-3-ict-mau-thiet-ke-responsive-ten-mien-chia-se-quyen'),
  ('2a880781-a4c5-4c1b-ad24-63a78fcc50b8'::uuid, 'bai-3-ict-mau-thiet-ke-responsive-ten-mien-chia-se-quyen'),
  ('033bddd4-ac71-47b6-ae9b-ee817a912bfb'::uuid, 'bai-3-ict-mau-thiet-ke-responsive-ten-mien-chia-se-quyen'),
  ('ddc93705-46b9-466f-aee3-4f996e1e9e4f'::uuid, 'bai-3-quan-tri-bao-tri-he-thong-nganh-hoc-nhu-cau-nhan-luc'),
  ('b7ab1628-344e-4c16-a3d0-7688648b73e0'::uuid, 'bai-3-quan-tri-bao-tri-he-thong-nganh-hoc-nhu-cau-nhan-luc'),
  ('16972b2c-e1fe-4387-a029-33ef99e91b5e'::uuid, 'bai-3-quan-tri-bao-tri-he-thong-nganh-hoc-nhu-cau-nhan-luc'),
  ('b654d4b2-e26e-4d4d-a820-947d1b9c48c8'::uuid, 'bai-3-quan-tri-bao-tri-he-thong-nganh-hoc-nhu-cau-nhan-luc'),
  ('2406a7ec-5423-4d9d-adba-87a00d9beac0'::uuid, 'bai-3-quan-tri-bao-tri-he-thong-nganh-hoc-nhu-cau-nhan-luc'),
  ('49ef7320-2d80-4719-a103-85b7208d07e0'::uuid, 'bai-3-quan-tri-bao-tri-he-thong-nganh-hoc-nhu-cau-nhan-luc'),
  ('f787f004-ac2c-40ae-a709-ac22935bfd3d'::uuid, 'bai-3-quan-tri-bao-tri-he-thong-nganh-hoc-nhu-cau-nhan-luc'),
  ('d515565b-957b-4e86-aa0f-34fba22a757d'::uuid, 'bai-3-quan-tri-bao-tri-he-thong-nganh-hoc-nhu-cau-nhan-luc'),
  ('1ea5967e-cbc4-4eb7-a11c-35eac6e3f39d'::uuid, 'bai-3-quan-tri-bao-tri-he-thong-nganh-hoc-nhu-cau-nhan-luc'),
  ('547232b5-a7b7-47f6-a2d3-94b96b11eeb8'::uuid, 'bai-3-quan-tri-bao-tri-he-thong-nganh-hoc-nhu-cau-nhan-luc'),
  ('7eb55e79-9c05-442d-a87d-ae8d51c1c316'::uuid, 'bai-3-quan-tri-bao-tri-he-thong-nganh-hoc-nhu-cau-nhan-luc'),
  ('182beed4-9969-4ff4-ae6c-5946ba5fb972'::uuid, 'bai-3-quan-tri-bao-tri-he-thong-nganh-hoc-nhu-cau-nhan-luc'),
  ('bb86bfba-6248-402d-a3b8-1c0d9436a9da'::uuid, 'bai-3-quan-tri-bao-tri-he-thong-nganh-hoc-nhu-cau-nhan-luc'),
  ('e867d060-1362-41d8-a5a4-0a645f6a4dc6'::uuid, 'bai-3-quan-tri-bao-tri-he-thong-nganh-hoc-nhu-cau-nhan-luc'),
  ('5b0673c0-690e-4114-ae7f-e6bc2dc64a08'::uuid, 'bai-3-quan-tri-bao-tri-he-thong-nganh-hoc-nhu-cau-nhan-luc'),
  ('3db3df37-30bf-4ee8-ae22-ffc6bbf77b97'::uuid, 'bai-3-quan-tri-bao-tri-he-thong-nganh-hoc-nhu-cau-nhan-luc'),
  ('99411268-3121-4073-ae33-00491e73e258'::uuid, 'bai-3-quan-tri-bao-tri-he-thong-nganh-hoc-nhu-cau-nhan-luc'),
  ('45e48218-f43b-41c8-a7c4-0adabb33ee01'::uuid, 'bai-3-quan-tri-bao-tri-he-thong-nganh-hoc-nhu-cau-nhan-luc'),
  ('fae7ea0d-04b0-42a3-a3ba-8538a39cc253'::uuid, 'bai-3-quan-tri-bao-tri-he-thong-nganh-hoc-nhu-cau-nhan-luc'),
  ('4f86bc63-cd50-47fb-a6ba-55f7eaca1128'::uuid, 'bai-3-quan-tri-bao-tri-he-thong-nganh-hoc-nhu-cau-nhan-luc'),
  ('5d0a3ed2-c1c7-4777-a1ab-9931f8221208'::uuid, 'bai-3-quan-tri-bao-tri-he-thong-nganh-hoc-nhu-cau-nhan-luc'),
  ('c485e4f4-651f-428d-ae0b-1e644b1d26ce'::uuid, 'bai-3-ung-xu-mang-bao-ve-tai-khoan-phong-lua-dao'),
  ('3d463997-7319-4752-ac43-3fc505b302c9'::uuid, 'bai-3-ung-xu-mang-bao-ve-tai-khoan-phong-lua-dao'),
  ('731ac49c-6cd5-4854-a5a6-aa233c9952d7'::uuid, 'bai-3-ung-xu-mang-bao-ve-tai-khoan-phong-lua-dao'),
  ('87907019-c9cc-4951-ac0b-eee66279aea5'::uuid, 'bai-3-ung-xu-mang-bao-ve-tai-khoan-phong-lua-dao'),
  ('810aa410-168e-44f5-a158-77c327bd20a8'::uuid, 'bai-3-ung-xu-mang-bao-ve-tai-khoan-phong-lua-dao'),
  ('edab33ee-e813-444d-abab-d7b0d2a4e8f6'::uuid, 'bai-3-ung-xu-mang-bao-ve-tai-khoan-phong-lua-dao'),
  ('d82de526-4802-46fc-a026-21191a54235c'::uuid, 'bai-3-ung-xu-mang-bao-ve-tai-khoan-phong-lua-dao'),
  ('f54dd8ef-0e3d-4b2d-ae37-bacf8f32dd84'::uuid, 'bai-3-ung-xu-mang-bao-ve-tai-khoan-phong-lua-dao'),
  ('6b058df0-149b-4507-a03c-9a994847ea67'::uuid, 'bai-4-bieu-mau-html-form'),
  ('fca4263e-5aeb-47c8-ada5-939c67dfe30c'::uuid, 'bai-4-bieu-mau-html-form'),
  ('1465545c-c0d1-4a7c-a3ef-ec7832b92d01'::uuid, 'bai-4-bieu-mau-html-form'),
  ('00d9be81-fbc0-4081-a5a3-e766eaaba9c9'::uuid, 'bai-4-bieu-mau-html-form'),
  ('1a4b8531-e5bd-4a10-a947-80ccd6825f0f'::uuid, 'bai-4-bieu-mau-html-form'),
  ('2e2b743f-b5b5-4b85-aaf9-bebcf8d89dd8'::uuid, 'bai-4-bieu-mau-html-form'),
  ('e795358f-3d7c-4d33-ae73-962e3f66f673'::uuid, 'bai-4-bieu-mau-html-form'),
  ('18835644-81bb-4da6-a6c4-442e1f97e001'::uuid, 'bai-4-bieu-mau-html-form'),
  ('046ccdf4-a76d-49a6-ab18-28670d4a4d3b'::uuid, 'bai-4-bieu-mau-html-form'),
  ('d26d5487-bac2-4839-aefd-0447ed222f8b'::uuid, 'bai-4-cs-phep-toan-tich-cuc-lam-min-dan-thu-vien'),
  ('04cb5c5a-10a6-43bc-ad62-4234ff7f973a'::uuid, 'bai-4-cs-phep-toan-tich-cuc-lam-min-dan-thu-vien'),
  ('a1b4c18b-8cbe-4a0a-af02-7fefc7e4aee3'::uuid, 'bai-4-cs-phep-toan-tich-cuc-lam-min-dan-thu-vien'),
  ('fced19d6-95fd-4b00-a527-d51b4df1e496'::uuid, 'bai-4-cs-phep-toan-tich-cuc-lam-min-dan-thu-vien'),
  ('4a5be9e5-51b2-460f-a4a0-ea58167d4b65'::uuid, 'bai-4-cs-phep-toan-tich-cuc-lam-min-dan-thu-vien'),
  ('bad99164-3cfd-4144-af86-e2076bfb5243'::uuid, 'bai-4-cs-phep-toan-tich-cuc-lam-min-dan-thu-vien'),
  ('41b6f20b-4573-45d9-ad86-88311c2acf42'::uuid, 'bai-4-cs-quy-trinh-hoc-may-ung-dung-thanh-tuu-khdl'),
  ('bc8c8f11-dedd-4f34-a380-265adc643e3b'::uuid, 'bai-4-cs-quy-trinh-hoc-may-ung-dung-thanh-tuu-khdl'),
  ('f2acd547-669c-4a2f-aa5d-6ae14c86bb4d'::uuid, 'bai-4-cs-quy-trinh-hoc-may-ung-dung-thanh-tuu-khdl'),
  ('6cca7f30-60ae-4b38-a217-873433311aa3'::uuid, 'bai-4-cs-quy-trinh-hoc-may-ung-dung-thanh-tuu-khdl'),
  ('4e345742-0d53-419a-a1af-9510f7c4c778'::uuid, 'bai-4-cs-quy-trinh-hoc-may-ung-dung-thanh-tuu-khdl'),
  ('d1faf925-5598-47f6-a6e5-c4d24fa2813a'::uuid, 'bai-4-cs-quy-trinh-hoc-may-ung-dung-thanh-tuu-khdl'),
  ('14738904-4b08-4277-ac5d-f36dd379533f'::uuid, 'bai-4-cs-quy-trinh-hoc-may-ung-dung-thanh-tuu-khdl'),
  ('9a111307-0437-4605-aa71-c27a0a1112cb'::uuid, 'bai-4-cs-quy-trinh-hoc-may-ung-dung-thanh-tuu-khdl'),
  ('051086d1-3b60-443c-adf8-caf047295675'::uuid, 'bai-4-cs-quy-trinh-hoc-may-ung-dung-thanh-tuu-khdl'),
  ('66d7f6cd-b409-499a-a222-0ccc58938065'::uuid, 'bai-4-cs-quy-trinh-hoc-may-ung-dung-thanh-tuu-khdl'),
  ('f1bcb672-753f-4ae0-a691-d9d7e0b149be'::uuid, 'bai-4-khai-niem-nen-tang-csdl-khoa-truy-van-loc'),
  ('ef85ff9c-5059-42fa-af86-50a726dbf229'::uuid, 'bai-4-khai-niem-nen-tang-csdl-khoa-truy-van-loc'),
  ('29450e79-e5e3-4991-a4ec-4b26a493ddc5'::uuid, 'bai-4-khai-niem-nen-tang-csdl-khoa-truy-van-loc'),
  ('0f45903b-4daf-462e-af01-d83be7dc7556'::uuid, 'bai-4-khai-niem-nen-tang-csdl-khoa-truy-van-loc'),
  ('78314038-cf6e-47c6-afcf-fdaead6eeadf'::uuid, 'bai-4-khai-niem-nen-tang-csdl-khoa-truy-van-loc'),
  ('8f6bb1c9-7e58-4446-a69a-62d23214a1ca'::uuid, 'bai-4-khai-niem-nen-tang-csdl-khoa-truy-van-loc'),
  ('bc4a0b26-ad9f-4b38-a756-63885c4de76a'::uuid, 'bai-4-khai-niem-nen-tang-csdl-khoa-truy-van-loc'),
  ('344a8c68-b2ef-4946-a890-aa0d2f6c99ef'::uuid, 'bai-4-khai-niem-nen-tang-csdl-khoa-truy-van-loc'),
  ('034c2f1b-23b9-43df-a058-189601e77412'::uuid, 'bai-4-khai-niem-nen-tang-csdl-khoa-truy-van-loc'),
  ('21032ed8-feaa-4062-a2ea-00eb4fc386ea'::uuid, 'bai-4-khai-niem-nen-tang-csdl-khoa-truy-van-loc'),
  ('0e173e3d-014c-4813-ac31-bd3aa34b9f72'::uuid, 'bai-4-khai-niem-nen-tang-csdl-khoa-truy-van-loc'),
  ('74fac6f1-62b3-44e9-a278-55057faa783f'::uuid, 'bai-4-khai-niem-nen-tang-csdl-khoa-truy-van-loc'),
  ('143f594f-d599-417c-ab26-f0b3f2926401'::uuid, 'bai-4-khai-niem-nen-tang-csdl-khoa-truy-van-loc'),
  ('81c62c85-e79b-42bc-a3bf-3d3e3e7cee57'::uuid, 'bai-4-khai-niem-nen-tang-csdl-khoa-truy-van-loc'),
  ('89abc59f-fd22-44b3-acb8-dff870b4f958'::uuid, 'bai-4-khai-niem-nen-tang-csdl-khoa-truy-van-loc'),
  ('1deb91c9-7e1a-47d9-abbb-eb99cefd2bfb'::uuid, 'bai-4-khai-niem-nen-tang-csdl-khoa-truy-van-loc'),
  ('6c974e59-6d28-4a5d-aa1b-58569c3b578b'::uuid, 'bai-4-khai-niem-nen-tang-csdl-khoa-truy-van-loc'),
  ('648f752c-7869-455c-a3bb-4f9fa76de16d'::uuid, 'bai-4-khai-niem-nen-tang-csdl-khoa-truy-van-loc'),
  ('1b89779b-8523-4093-a53c-316d79ee37a8'::uuid, 'bai-4-khai-niem-nen-tang-csdl-khoa-truy-van-loc'),
  ('d5241772-b320-4022-a7a3-e03924eb59f8'::uuid, 'bai-4-khai-niem-nen-tang-csdl-khoa-truy-van-loc'),
  ('2fbe5094-86c0-409c-aa39-64972e7fb5d9'::uuid, 'bai-4-khai-niem-nen-tang-csdl-khoa-truy-van-loc'),
  ('9639151c-1a32-4bf7-acd6-fcd5f90d7f61'::uuid, 'bai-4-lan-wan-giao-thuc-ung-dung-diem-phat-song'),
  ('bdb0da18-2fc7-4d14-aaa6-58a318e19496'::uuid, 'bai-4-lan-wan-giao-thuc-ung-dung-diem-phat-song'),
  ('c7e8d50c-4f35-47f3-af7f-f5578fb5909b'::uuid, 'bai-4-lan-wan-giao-thuc-ung-dung-diem-phat-song'),
  ('b98265ce-4539-4425-a0ad-d93c194cd952'::uuid, 'bai-4-lan-wan-giao-thuc-ung-dung-diem-phat-song'),
  ('b709df00-cf5a-402d-ae4d-52d111fa9afa'::uuid, 'bai-4-lan-wan-giao-thuc-ung-dung-diem-phat-song'),
  ('aa9beb09-cc84-4d51-a8b5-99626313c270'::uuid, 'bai-4-lan-wan-giao-thuc-ung-dung-diem-phat-song'),
  ('fa61110d-dee2-43dd-a178-733cdd508e64'::uuid, 'bai-4-phuong-thuc-xau-danh-sach-break-continue-go-loi'),
  ('22f8e674-bedb-4f2c-a36e-96d04eb8ee81'::uuid, 'bai-4-phuong-thuc-xau-danh-sach-break-continue-go-loi'),
  ('f461c53c-3153-416e-a6ee-00d4c7690e36'::uuid, 'bai-4-phuong-thuc-xau-danh-sach-break-continue-go-loi'),
  ('6dbf50b2-22de-45d1-a441-e75d14838477'::uuid, 'bai-4-phuong-thuc-xau-danh-sach-break-continue-go-loi'),
  ('71b643ad-0e93-49bf-a61d-f70001197f66'::uuid, 'bai-4-phuong-thuc-xau-danh-sach-break-continue-go-loi'),
  ('2b7f749b-8450-4c13-ab9f-7d5574c8c0f2'::uuid, 'bai-4-phuong-thuc-xau-danh-sach-break-continue-go-loi'),
  ('421766c9-45b1-4246-a644-63474ac4a059'::uuid, 'bai-4-phuong-thuc-xau-danh-sach-break-continue-go-loi'),
  ('161372d1-e6b1-4193-af86-86a964c4d76b'::uuid, 'bai-4-phuong-thuc-xau-danh-sach-break-continue-go-loi'),
  ('aafbae54-d4c9-454c-a8b5-08b8388ba644'::uuid, 'bai-4-phuong-thuc-xau-danh-sach-break-continue-go-loi'),
  ('6472fdc7-a6e3-4754-a4d2-82dd776fde6d'::uuid, 'bai-4-phuong-thuc-xau-danh-sach-break-continue-go-loi'),
  ('7721745b-275f-4d62-adcf-b4f067a6682d'::uuid, 'bai-4-phuong-thuc-xau-danh-sach-break-continue-go-loi'),
  ('c1abbe39-fac0-4041-a8fc-1a9811bc347d'::uuid, 'bai-4-phuong-thuc-xau-danh-sach-break-continue-go-loi'),
  ('1736c0a4-65a4-4877-ad03-f45ca7928a29'::uuid, 'bai-4-phuong-thuc-xau-danh-sach-break-continue-go-loi'),
  ('9a45b499-08fa-4187-a4ec-7feef98d1e65'::uuid, 'bai-4-phuong-thuc-xau-danh-sach-break-continue-go-loi'),
  ('4e380efc-47a9-4b64-ab73-9730da8270df'::uuid, 'bai-4-phuong-thuc-xau-danh-sach-break-continue-go-loi'),
  ('c0c39fe8-d512-428b-af5a-62251a345115'::uuid, 'bai-4-phuong-thuc-xau-danh-sach-break-continue-go-loi'),
  ('ac521d5f-a866-4959-aae4-6aaedaa4a0a9'::uuid, 'bai-4-phuong-thuc-xau-danh-sach-break-continue-go-loi'),
  ('45cb20ff-8c3c-40a1-a943-92dc19a1eb6a'::uuid, 'bai-4-phuong-thuc-xau-danh-sach-break-continue-go-loi'),
  ('b9a7ad01-123d-4eff-a881-34ab7a72fac7'::uuid, 'bai-4-phuong-thuc-xau-danh-sach-break-continue-go-loi'),
  ('f977a376-2d86-4ad4-a004-f7a7d4201322'::uuid, 'bai-4-phuong-thuc-xau-danh-sach-break-continue-go-loi'),
  ('55932f15-c37b-43ce-a34c-6393baa982f2'::uuid, 'bai-5-gioi-thieu-css-va-dinh-dang-van-ban'),
  ('8ad99881-c1fb-4b7d-ac3d-6959d3cc021a'::uuid, 'bai-5-gioi-thieu-css-va-dinh-dang-van-ban'),
  ('46d24e50-9499-4881-afcc-c306678a7b5b'::uuid, 'bai-5-gioi-thieu-css-va-dinh-dang-van-ban'),
  ('fe6ce054-2507-4dde-a364-9ef171562bf1'::uuid, 'bai-5-gioi-thieu-css-va-dinh-dang-van-ban'),
  ('29b64712-bfbc-4d86-a3c0-c2b5fe52fdc4'::uuid, 'bai-5-gioi-thieu-css-va-dinh-dang-van-ban'),
  ('39580289-2b04-4112-a46e-4a0816a30cef'::uuid, 'bai-5-gioi-thieu-css-va-dinh-dang-van-ban'),
  ('75298d80-fed2-488e-a215-1e72dfc10ae5'::uuid, 'bai-5-gioi-thieu-css-va-dinh-dang-van-ban'),
  ('b4a5a3ff-bf2c-40bb-a9ec-bba05a4e8579'::uuid, 'bai-5-gioi-thieu-css-va-dinh-dang-van-ban'),
  ('9eef9759-b16d-4d3d-a1ee-f5472fdeb775'::uuid, 'bai-5-gioi-thieu-css-va-dinh-dang-van-ban'),
  ('6f41efbd-728c-4102-ae6e-18d255fb8a91'::uuid, 'bai-5-gioi-thieu-css-va-dinh-dang-van-ban'),
  ('3b8e8563-9762-43f8-a96f-24a69347c5bf'::uuid, 'bai-5-gioi-thieu-css-va-dinh-dang-van-ban'),
  ('c10e8948-2741-4eb3-a0db-25fbcef28bf7'::uuid, 'bai-5-gioi-thieu-css-va-dinh-dang-van-ban'),
  ('a7e712b8-f106-4e97-a0b2-be96a63450c0'::uuid, 'bai-5-gioi-thieu-css-va-dinh-dang-van-ban'),
  ('081c0de7-dd8b-41e6-ae7b-d62511eda859'::uuid, 'bai-5-gioi-thieu-css-va-dinh-dang-van-ban'),
  ('50d24475-b636-4c54-a3a0-208029f231d2'::uuid, 'bai-5-gioi-thieu-css-va-dinh-dang-van-ban'),
  ('9818c6cb-667f-49fd-a526-b0524eb54487'::uuid, 'bai-5-gioi-thieu-css-va-dinh-dang-van-ban'),
  ('efed7399-d1fa-4b3b-a74b-f26970a557a8'::uuid, 'bai-5-gioi-thieu-css-va-dinh-dang-van-ban'),
  ('922fea36-9de9-4c07-a72b-fa718b06c6fd'::uuid, 'bai-5-gioi-thieu-css-va-dinh-dang-van-ban'),
  ('1655b03e-8e22-4918-abdb-b2f93b61ef61'::uuid, 'bai-5-gioi-thieu-css-va-dinh-dang-van-ban'),
  ('c599cb37-cd64-4f5c-adbc-69397c0d2b95'::uuid, 'bai-7-css-duong-vien-nen-kich-thuoc-ke-thua'),
  ('9676522e-d303-45be-a5b4-a0f26337b39e'::uuid, 'bai-7-css-duong-vien-nen-kich-thuoc-ke-thua'),
  ('eb159826-721a-4fab-a12f-893aa245cead'::uuid, 'bai-7-css-duong-vien-nen-kich-thuoc-ke-thua'),
  ('fffe4d87-8b79-45b9-a841-1684f5e25885'::uuid, 'bai-7-css-duong-vien-nen-kich-thuoc-ke-thua'),
  ('24e50f66-ac23-4d65-a4d6-1c137695b0ac'::uuid, 'bai-7-css-duong-vien-nen-kich-thuoc-ke-thua'),
  ('299dd712-d823-4317-a99c-0c4fe051aa80'::uuid, 'bai-7-css-duong-vien-nen-kich-thuoc-ke-thua'),
  ('9657fc4a-cc1a-47cd-a4c3-6bd24f47420c'::uuid, 'bai-7-css-duong-vien-nen-kich-thuoc-ke-thua'),
  ('3f9ff7a8-8a4a-4a81-aebe-1df4dd2ae510'::uuid, 'bai-7-css-duong-vien-nen-kich-thuoc-ke-thua'),
  ('c666fefe-69b6-4b80-a8e4-a30c74782712'::uuid, 'bai-7-css-duong-vien-nen-kich-thuoc-ke-thua'),
  ('e50e5ad8-5cf5-40bb-a91f-5ad222feb9ba'::uuid, 'bai-7-css-duong-vien-nen-kich-thuoc-ke-thua')
) AS m(question_id, lesson_slug)
JOIN public.lessons l ON l.slug = m.lesson_slug
WHERE q.id = m.question_id
  AND q.lesson_id IS NULL
  AND q.is_lesson_check = false
  AND l.topic_id = q.topic_id;
