-- ============================================================================
-- 0034_practice_groups_official_first.sql
-- "Luyện đề các tỉnh" theo nhóm: ưu tiên câu hỏi trong ĐỀ THI CHÍNH THỨC
-- TN THPT (2025, 2026 lần 1, 2026 lần 2) và đề tham khảo của Bộ vào các nhóm
-- đầu tiên của mỗi chủ đề. Phần còn lại giữ nguyên cách chia cũ
-- (trộn đủ dạng câu × mức độ, theo thứ tự bài học → thời điểm tạo).
-- Chỉ thay hàm nội bộ private.practice_group_map; RPC công khai không đổi.
-- ============================================================================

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
      COALESCE(CASE WHEN l.topic_id = q.topic_id THEN l.order_index END, 999) AS lesson_order,
      CASE
        WHEN q.content_md ~ '^> 🏛️ \*\*Nguồn:\*\* Đề thi chính thức TN THPT 2025' THEN 1
        WHEN q.content_md ~ '^> 🏛️ \*\*Nguồn:\*\* Đề thi chính thức TN THPT 2026 \(Lần 2\)' THEN 3
        WHEN q.content_md ~ '^> 🏛️ \*\*Nguồn:\*\* Đề thi chính thức TN THPT 2026' THEN 2
        WHEN q.content_md ~ '^> 🏛️ \*\*Đề tham khảo chính thức' THEN 4
        ELSE 9
      END AS priority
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
        ORDER BY b.priority, b.lesson_order, b.created_at, b.id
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
      ORDER BY x.cognitive_level, x.question_type, x.priority, x.lesson_order, x.created_at, x.id
    )::integer
  FROM grouped x;
$$;

REVOKE ALL ON FUNCTION private.practice_group_map(uuid) FROM PUBLIC, anon, authenticated;
