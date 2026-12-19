-- Kiểm tra toàn vẹn nội dung câu hỏi/đáp án (CHỈ ĐỌC, không sửa dữ liệu).
-- Dùng trong kiểm thử và có thể chạy trên CSDL thật ở chế độ chỉ đọc.
-- Mỗi dòng kết quả là một vấn đề: kind, ref, detail.
WITH q AS (
  SELECT q.id, q.question_type, q.options, q.content_md, q.is_published, q.is_archived, q.topic_id,
         qk.correct_answer, qk.explanation_md, (qk.question_id IS NOT NULL) AS has_key
  FROM public.questions q
  LEFT JOIN public.question_keys qk ON qk.question_id = q.id
  WHERE q.is_archived = false
),
issues AS (
  -- 1) Câu đang dùng chưa có đáp án
  SELECT 'MISSING_KEY' AS kind, id::text AS ref, left(content_md, 80) AS detail
  FROM q WHERE is_published AND NOT has_key

  UNION ALL
  -- 2) Đáp án trắc nghiệm không thuộc A–D
  SELECT 'BAD_MCQ_KEY', id::text, correct_answer::text
  FROM q WHERE has_key AND question_type = 'mcq'
    AND COALESCE(correct_answer ->> 'answer', '') NOT IN ('A', 'B', 'C', 'D')

  UNION ALL
  -- 3) Đáp án Đúng/Sai không đủ 4 ý boolean
  SELECT 'BAD_TF_KEY', id::text, correct_answer::text
  FROM q WHERE has_key AND question_type = 'true_false_group'
    AND NOT (
      jsonb_typeof(correct_answer -> 'a') = 'boolean' AND jsonb_typeof(correct_answer -> 'b') = 'boolean'
      AND jsonb_typeof(correct_answer -> 'c') = 'boolean' AND jsonb_typeof(correct_answer -> 'd') = 'boolean'
    )

  UNION ALL
  -- 4) Phương án không đúng 4 mục theo thứ tự A–D / a–d, hoặc có mục rỗng
  SELECT 'BAD_OPTIONS', id::text, left(options::text, 120)
  FROM q
  WHERE jsonb_typeof(options) <> 'array'
     OR jsonb_array_length(options) <> 4
     OR (SELECT array_agg(o ->> 'key' ORDER BY ord) FROM jsonb_array_elements(options) WITH ORDINALITY AS x(o, ord))
        IS DISTINCT FROM CASE WHEN question_type = 'mcq' THEN ARRAY['A','B','C','D'] ELSE ARRAY['a','b','c','d'] END
     OR EXISTS (SELECT 1 FROM jsonb_array_elements(options) o WHERE COALESCE(btrim(o ->> 'text'), '') = '')

  UNION ALL
  -- 5) Câu trong đề đã xuất bản: sai loại theo phần thi, câu bị lưu trữ/ẩn, thiếu đáp án
  SELECT 'EXAM_QUESTION_PROBLEM', e.slug || ' #' || eq.section || '-' || eq.order_index,
         concat_ws(' ',
           CASE WHEN (eq.section = 'part1_mcq') <> (qq.question_type = 'mcq') THEN 'sai_loai' END,
           CASE WHEN qq.is_archived THEN 'luu_tru' END,
           CASE WHEN NOT qq.is_published THEN 'an' END,
           CASE WHEN qk.question_id IS NULL THEN 'thieu_dap_an' END)
  FROM public.exams e
  JOIN public.exam_questions eq ON eq.exam_id = e.id
  JOIN public.questions qq ON qq.id = eq.question_id
  LEFT JOIN public.question_keys qk ON qk.question_id = qq.id
  WHERE e.is_published AND NOT e.is_archived
    AND ((eq.section = 'part1_mcq') <> (qq.question_type = 'mcq') OR qq.is_archived OR NOT qq.is_published OR qk.question_id IS NULL)

  UNION ALL
  -- 6) Tổng điểm mỗi nhánh của đề đã xuất bản khác tổng điểm đề
  SELECT 'EXAM_TOTAL_MISMATCH', e.slug,
         format('CS=%s ICT=%s tong=%s', s.p1 + s.p2c + s.cs, s.p1 + s.p2c + s.ict, e.total_score)
  FROM public.exams e
  CROSS JOIN LATERAL (
    SELECT
      COALESCE(sum(points) FILTER (WHERE section = 'part1_mcq'), 0) AS p1,
      COALESCE(sum(points) FILTER (WHERE section = 'part2_common'), 0) AS p2c,
      COALESCE(sum(points) FILTER (WHERE section = 'part2_cs'), 0) AS cs,
      COALESCE(sum(points) FILTER (WHERE section = 'part2_ict'), 0) AS ict
    FROM public.exam_questions WHERE exam_id = e.id
  ) s
  WHERE e.is_published AND NOT e.is_archived
    AND (s.p1 + s.p2c + s.cs <> e.total_score OR (s.ict > 0 AND s.p1 + s.p2c + s.ict <> e.total_score))

  UNION ALL
  -- 7) Câu trùng nội dung trong cùng chủ đề (đang dùng)
  SELECT 'DUPLICATE_CONTENT', string_agg(id::text, ',' ORDER BY id), left(min(content_md), 80)
  FROM q WHERE is_published
  GROUP BY topic_id, md5(lower(regexp_replace(content_md, '\s+', '', 'g')))
  HAVING count(*) > 1
)
SELECT kind, ref, detail FROM issues ORDER BY kind, ref;
