-- ============================================================================
-- 0032_practice_groups.sql
-- "Luyện đề các tỉnh" theo NHÓM: chia ngân hàng câu hỏi của mỗi chủ đề thành
-- các nhóm ~25–30 câu để học sinh hoàn thành lần lượt Nhóm 1, Nhóm 2, ...
--   * Không thêm bảng mới: nhóm được tính tất định từ ngân hàng câu hỏi
--     (thứ tự bài học → mức độ → thời điểm tạo).
--   * Mỗi nhóm trộn đủ các tầng (dạng câu × mức độ); nhóm đầu bám các bài đầu.
--   * Số nhóm = round(số câu / 27,5), tối thiểu 1.
-- RPC công khai: get_practice_groups, get_practice_group_questions
-- (SECURITY DEFINER, assert_can_use, không trả đáp án).
-- ============================================================================

-- Hàm nội bộ: ánh xạ câu hỏi → (nhóm, vị trí trong nhóm) của một chủ đề
CREATE OR REPLACE FUNCTION private.practice_group_map(p_topic_id uuid)
RETURNS TABLE (question_id uuid, group_no integer, pos_no integer)
LANGUAGE sql
STABLE
SET search_path = public
AS $$
  WITH base AS (
    SELECT
      q.id,
      q.question_type,
      q.cognitive_level,
      q.created_at,
      COALESCE(CASE WHEN l.topic_id = q.topic_id THEN l.order_index END, 999) AS lesson_order
    FROM public.questions q
    LEFT JOIN public.lessons l ON l.id = q.lesson_id
    WHERE q.topic_id = p_topic_id
      AND q.is_published = true
      AND q.is_archived = false
  ),
  g AS (
    SELECT GREATEST(1, round(count(*) / 27.5))::integer AS groups FROM base
  ),
  ranked AS (
    SELECT
      b.*,
      (row_number() OVER (
        PARTITION BY b.question_type, b.cognitive_level
        ORDER BY b.lesson_order, b.created_at, b.id
      ) - 1) AS rn,
      count(*) OVER (PARTITION BY b.question_type, b.cognitive_level) AS cnt
    FROM base b
  ),
  grouped AS (
    SELECT
      r.*,
      (LEAST(g.groups - 1, (r.rn * g.groups) / r.cnt) + 1)::integer AS grp
    FROM ranked r
    CROSS JOIN g
  )
  SELECT
    x.id,
    x.grp,
    row_number() OVER (
      PARTITION BY x.grp
      ORDER BY x.cognitive_level, x.question_type, x.lesson_order, x.created_at, x.id
    )::integer
  FROM grouped x;
$$;

REVOKE ALL ON FUNCTION private.practice_group_map(uuid) FROM PUBLIC, anon, authenticated;

-- Danh sách nhóm của một chủ đề + tiến độ của học sinh hiện tại
CREATE OR REPLACE FUNCTION public.get_practice_groups(p_topic_id uuid)
RETURNS TABLE (
  group_no integer,
  question_count integer,
  biet_count integer,
  hieu_count integer,
  van_dung_count integer,
  answered_count integer,
  correct_count integer
)
LANGUAGE plpgsql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_uid uuid := auth.uid();
BEGIN
  PERFORM private.assert_can_use();

  IF p_topic_id IS NULL THEN
    RAISE EXCEPTION 'Cần chọn chủ đề để luyện theo nhóm.' USING ERRCODE = '22023';
  END IF;

  RETURN QUERY
  SELECT
    m.group_no,
    count(*)::integer,
    count(*) FILTER (WHERE q.cognitive_level = 'biet')::integer,
    count(*) FILTER (WHERE q.cognitive_level = 'hieu')::integer,
    count(*) FILTER (WHERE q.cognitive_level = 'van_dung')::integer,
    count(latest.is_correct)::integer,
    count(*) FILTER (WHERE latest.is_correct = true)::integer
  FROM private.practice_group_map(p_topic_id) m
  JOIN public.questions q ON q.id = m.question_id
  LEFT JOIN LATERAL (
    SELECT pa.is_correct
    FROM public.practice_attempts pa
    WHERE pa.user_id = v_uid AND pa.question_id = m.question_id
    ORDER BY pa.created_at DESC
    LIMIT 1
  ) latest ON true
  GROUP BY m.group_no
  ORDER BY m.group_no;
END;
$$;

-- Câu hỏi của một nhóm (không kèm đáp án), theo thứ tự Biết → Hiểu → Vận dụng
CREATE OR REPLACE FUNCTION public.get_practice_group_questions(p_topic_id uuid, p_group_no integer)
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
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_uid uuid := auth.uid();
BEGIN
  PERFORM private.assert_can_use();

  IF p_topic_id IS NULL OR p_group_no IS NULL OR p_group_no < 1 THEN
    RAISE EXCEPTION 'Nhóm luyện tập không hợp lệ.' USING ERRCODE = '22023';
  END IF;

  RETURN QUERY
  SELECT q.id, q.topic_id, q.lesson_id, q.question_type, q.cognitive_level, q.track, q.content_md, q.options
  FROM private.practice_group_map(p_topic_id) m
  JOIN public.questions q ON q.id = m.question_id
  WHERE m.group_no = p_group_no
    AND NOT private.is_question_locked_for_user(q.id, v_uid)
  ORDER BY m.pos_no;
END;
$$;

REVOKE EXECUTE ON FUNCTION public.get_practice_groups(uuid) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.get_practice_groups(uuid) TO authenticated;
REVOKE EXECUTE ON FUNCTION public.get_practice_group_questions(uuid, integer) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.get_practice_group_questions(uuid, integer) TO authenticated;
