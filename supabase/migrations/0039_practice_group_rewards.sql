-- ============================================================================
-- 0039_practice_group_rewards.sql
-- Phần thưởng khuyến khích hoàn thành các nhóm "Luyện đề các tỉnh" + theo dõi
-- tiến độ cho giáo viên. Cần chạy sau 0038 (giá trị ENUM mới).
--   * Hoàn thành nhóm = đã trả lời mọi câu hiện có trong nhóm (lượt gần nhất):
--     +40 XP một lần; sao theo tỉ lệ đúng (>=50% 1 sao, >=70% 2 sao, >=90% 3 sao),
--     mỗi sao +10 XP. Làm lại để lên sao chỉ cộng phần sao tăng thêm (tối đa
--     40 + 30 = 70 XP/nhóm), nên không cày lại được.
--   * Bảng public.practice_group_completions chỉ ghi qua trigger máy chủ
--     (học sinh chỉ đọc của mình; giáo viên/quản trị đọc tất cả).
--   * 4 huy hiệu mới, 1 nhiệm vụ hằng ngày mới "Hoàn thành 1 nhóm luyện đề".
--   * get_practice_groups trả thêm số sao; RPC giáo viên
--     get_students_practice_group_progress (lọc tùy chọn theo lớp tự khai báo).
-- Không thay đổi câu hỏi hay đáp án. Chạy lại nhiều lần an toàn.
-- ============================================================================

-- ---------------------------------------------------------------------------
-- 1. Bảng ghi nhận nhóm đã hoàn thành
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.practice_group_completions (
  id                 uuid NOT NULL DEFAULT gen_random_uuid() UNIQUE,
  user_id            uuid NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  topic_id           uuid NOT NULL REFERENCES public.topics(id) ON DELETE RESTRICT,
  group_no           integer NOT NULL CHECK (group_no >= 1),
  question_count     integer NOT NULL CHECK (question_count >= 1),
  correct_count      integer NOT NULL CHECK (correct_count >= 0),
  stars              smallint NOT NULL CHECK (stars BETWEEN 0 AND 3),
  best_stars         smallint NOT NULL CHECK (best_stars BETWEEN 0 AND 3),
  xp_awarded         integer NOT NULL DEFAULT 0 CHECK (xp_awarded >= 0),
  first_completed_at timestamptz NOT NULL DEFAULT now(),
  updated_at         timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (user_id, topic_id, group_no)
);

CREATE INDEX IF NOT EXISTS idx_practice_group_completions_topic
  ON public.practice_group_completions (topic_id);

ALTER TABLE public.practice_group_completions ENABLE ROW LEVEL SECURITY;

REVOKE ALL ON public.practice_group_completions FROM anon;
REVOKE INSERT, UPDATE, DELETE, TRUNCATE ON public.practice_group_completions FROM authenticated;
GRANT SELECT ON public.practice_group_completions TO authenticated;

DROP POLICY IF EXISTS "practice_group_completions_select" ON public.practice_group_completions;
CREATE POLICY "practice_group_completions_select"
  ON public.practice_group_completions FOR SELECT TO authenticated
  USING (user_id = auth.uid() OR public.is_teacher_or_admin());

-- ---------------------------------------------------------------------------
-- 2. Hàm nội bộ: số sao & cập nhật nhóm sau mỗi lượt luyện tập
-- ---------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION private.practice_group_stars(p_correct integer, p_total integer)
RETURNS smallint
LANGUAGE sql
IMMUTABLE
SET search_path = public
AS $$
  SELECT CASE
    WHEN COALESCE(p_total, 0) <= 0 THEN 0
    WHEN p_correct * 100 >= p_total * 90 THEN 3
    WHEN p_correct * 100 >= p_total * 70 THEN 2
    WHEN p_correct * 100 >= p_total * 50 THEN 1
    ELSE 0
  END::smallint;
$$;
REVOKE ALL ON FUNCTION private.practice_group_stars(integer, integer) FROM PUBLIC, anon, authenticated;

CREATE OR REPLACE FUNCTION private.refresh_practice_group(
  p_user_id uuid,
  p_topic_id uuid,
  p_question_id uuid
)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_group integer;
  v_total integer;
  v_answered integer;
  v_correct integer;
  v_stars smallint;
  v_row record;
  v_xp integer;
  v_new_id uuid;
BEGIN
  WITH m AS MATERIALIZED (
    SELECT * FROM private.practice_group_map(p_topic_id)
  ),
  g AS (
    SELECT m.group_no FROM m WHERE m.question_id = p_question_id
  )
  SELECT
    g.group_no,
    count(*)::integer,
    count(latest.is_correct)::integer,
    count(*) FILTER (WHERE latest.is_correct = true)::integer
  INTO v_group, v_total, v_answered, v_correct
  FROM g
  JOIN m ON m.group_no = g.group_no
  LEFT JOIN LATERAL (
    SELECT pa.is_correct
    FROM public.practice_attempts pa
    WHERE pa.user_id = p_user_id AND pa.question_id = m.question_id
    ORDER BY pa.created_at DESC, pa.id DESC
    LIMIT 1
  ) latest ON true
  GROUP BY g.group_no;

  -- Câu không thuộc nhóm nào hoặc nhóm chưa làm đủ
  IF v_group IS NULL OR v_total = 0 OR v_answered < v_total THEN
    RETURN;
  END IF;

  v_stars := private.practice_group_stars(v_correct, v_total);

  SELECT c.* INTO v_row
  FROM public.practice_group_completions c
  WHERE c.user_id = p_user_id AND c.topic_id = p_topic_id AND c.group_no = v_group
  FOR UPDATE;

  IF NOT FOUND THEN
    v_xp := 40 + v_stars * 10;

    INSERT INTO public.practice_group_completions (
      user_id, topic_id, group_no, question_count, correct_count, stars, best_stars, xp_awarded
    )
    VALUES (p_user_id, p_topic_id, v_group, v_total, v_correct, v_stars, v_stars, v_xp)
    ON CONFLICT (user_id, topic_id, group_no) DO NOTHING
    RETURNING id INTO v_new_id;

    IF v_new_id IS NOT NULL THEN
      PERFORM private.award_xp(p_user_id, 'practice_group', v_new_id, v_xp);
      PERFORM private.bump_mission(p_user_id, 'complete_practice_group', 1);
    END IF;
  ELSE
    v_xp := GREATEST(0, v_stars - v_row.best_stars) * 10;

    UPDATE public.practice_group_completions c
    SET question_count = v_total,
        correct_count  = v_correct,
        stars          = v_stars,
        best_stars     = GREATEST(c.best_stars, v_stars),
        xp_awarded     = c.xp_awarded + v_xp,
        updated_at     = now()
    WHERE c.user_id = p_user_id AND c.topic_id = p_topic_id AND c.group_no = v_group;

    IF v_xp > 0 THEN
      PERFORM private.award_xp(p_user_id, 'practice_group', v_row.id, v_xp);
    END IF;
  END IF;
END;
$$;
REVOKE ALL ON FUNCTION private.refresh_practice_group(uuid, uuid, uuid) FROM PUBLIC, anon, authenticated;

-- ---------------------------------------------------------------------------
-- 3. Trigger luyện tập (giữ nguyên logic 0023, thêm cập nhật nhóm)
-- ---------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION private.on_practice_attempt()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_today date := private.today_vn();
  v_prev record;
  v_distinct integer;
BEGIN
  PERFORM private.bump_mission(NEW.user_id, 'answer_practice', 1);

  -- Ôn tập câu sai: làm đúng một câu mà lần gần nhất trước đó (ở ngày trước) làm sai
  IF NEW.is_correct THEN
    SELECT pa.is_correct, pa.created_at INTO v_prev
    FROM public.practice_attempts pa
    WHERE pa.user_id = NEW.user_id
      AND pa.question_id = NEW.question_id
      AND pa.id <> NEW.id
    ORDER BY pa.created_at DESC
    LIMIT 1;

    IF FOUND AND v_prev.is_correct = false
       AND (v_prev.created_at AT TIME ZONE 'Asia/Ho_Chi_Minh')::date < v_today THEN
      PERFORM private.bump_mission(NEW.user_id, 'review_wrong', 1);
    END IF;
  END IF;

  -- Hoàn thành bộ luyện tập: 10 câu khác nhau của cùng chủ đề trong ngày → +15 XP (1 lần/chủ đề/ngày)
  SELECT count(DISTINCT pa.question_id) INTO v_distinct
  FROM public.practice_attempts pa
  WHERE pa.user_id = NEW.user_id
    AND pa.topic_id = NEW.topic_id
    AND (pa.created_at AT TIME ZONE 'Asia/Ho_Chi_Minh')::date = v_today;

  IF v_distinct >= 10 AND NOT EXISTS (
    SELECT 1 FROM public.xp_logs xl
    WHERE xl.user_id = NEW.user_id
      AND xl.source_type = 'practice'
      AND xl.source_id = NEW.topic_id
      AND (xl.created_at AT TIME ZONE 'Asia/Ho_Chi_Minh')::date = v_today
  ) THEN
    PERFORM private.award_xp(NEW.user_id, 'practice', NEW.topic_id, 15);
    PERFORM private.bump_mission(NEW.user_id, 'complete_practice_set', 1);
  END IF;

  -- Hoàn thành / nâng sao một nhóm "Luyện đề các tỉnh"
  PERFORM private.refresh_practice_group(NEW.user_id, NEW.topic_id, NEW.question_id);

  RETURN NEW;
END;
$$;
REVOKE ALL ON FUNCTION private.on_practice_attempt() FROM PUBLIC;

DROP TRIGGER IF EXISTS trg_practice_attempt_gamification ON public.practice_attempts;
CREATE TRIGGER trg_practice_attempt_gamification
  AFTER INSERT ON public.practice_attempts
  FOR EACH ROW EXECUTE FUNCTION private.on_practice_attempt();

-- ---------------------------------------------------------------------------
-- 4. Huy hiệu & nhiệm vụ hằng ngày mới
-- ---------------------------------------------------------------------------
INSERT INTO public.badges (code, name, description, icon, rule_type, rule_threshold, xp_bonus, rule_params) VALUES
  ('PRACTICE_GROUP_1',     'Khởi động luyện đề', 'Hoàn thành nhóm "Luyện đề các tỉnh" đầu tiên (làm đủ mọi câu trong nhóm).', 'rocket',   'practice_groups_completed', 1,  30,  '{}'),
  ('PRACTICE_GROUP_10',    'Chinh phục 10 nhóm', 'Hoàn thành 10 nhóm "Luyện đề các tỉnh".',                                   'mountain', 'practice_groups_completed', 10, 120, '{}'),
  ('PRACTICE_TOPIC_CLEAR', 'Phủ kín một chủ đề', 'Hoàn thành tất cả các nhóm luyện đề của một chủ đề.',                         'flag',     'practice_topic_cleared',    1,  100, '{}'),
  ('PRACTICE_3STAR_10',    'Bậc thầy 3 sao',     'Đạt 3 sao (đúng từ 90% trở lên) ở 10 nhóm luyện đề.',                         'star',     'practice_groups_3star',     10, 150, '{}')
ON CONFLICT (code) DO UPDATE SET
  name = EXCLUDED.name,
  description = EXCLUDED.description,
  icon = EXCLUDED.icon,
  rule_type = EXCLUDED.rule_type,
  rule_threshold = EXCLUDED.rule_threshold,
  xp_bonus = EXCLUDED.xp_bonus,
  rule_params = EXCLUDED.rule_params;

INSERT INTO public.daily_mission_templates (code, title, description, action_type, target_count, xp_reward, is_active) VALUES
  ('PRACTICE_GROUP', 'Hoàn thành 1 nhóm luyện đề', 'Làm đủ mọi câu của một nhóm trong "Luyện đề các tỉnh".', 'complete_practice_group', 1, 40, true)
ON CONFLICT (code) DO UPDATE SET
  title = EXCLUDED.title,
  description = EXCLUDED.description,
  action_type = EXCLUDED.action_type,
  target_count = EXCLUDED.target_count,
  xp_reward = EXCLUDED.xp_reward,
  is_active = EXCLUDED.is_active;

-- ---------------------------------------------------------------------------
-- 5. Xét huy hiệu (0023 + 3 luật nhóm luyện đề)
-- ---------------------------------------------------------------------------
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
  v_active boolean;
  v_streak integer;
  v_topics_done integer;
  v_mcq_correct integer;
  v_best10 numeric;
  v_progress numeric;
  v_group_correct integer;
  v_group_total integer;
  v_qualified boolean;
  v_groups_done integer;
  v_groups_3star integer;
  v_topics_cleared integer;
BEGIN
  -- Chỉ xét những huy hiệu chưa có; nếu đã có đủ thì thôi
  IF NOT EXISTS (
    SELECT 1 FROM public.badges b
    WHERE NOT EXISTS (SELECT 1 FROM public.user_badges ub WHERE ub.user_id = p_user_id AND ub.badge_id = b.id)
  ) THEN
    RETURN;
  END IF;

  SELECT (p.last_active_date IS NOT NULL), GREATEST(p.streak_days, p.longest_streak)
  INTO v_active, v_streak
  FROM public.profiles p WHERE p.id = p_user_id;

  SELECT count(*) INTO v_topics_done
  FROM public.topics t
  WHERE t.is_published = true
    AND EXISTS (SELECT 1 FROM public.lessons l WHERE l.topic_id = t.id AND l.is_published = true)
    AND NOT EXISTS (
      SELECT 1 FROM public.lessons l
      WHERE l.topic_id = t.id AND l.is_published = true
        AND NOT EXISTS (
          SELECT 1 FROM public.lesson_progress lp
          WHERE lp.user_id = p_user_id AND lp.lesson_id = l.id AND lp.status = 'completed'
        )
    );

  SELECT count(DISTINCT pa.question_id) INTO v_mcq_correct
  FROM public.practice_attempts pa
  JOIN public.questions q ON q.id = pa.question_id
  WHERE pa.user_id = p_user_id AND pa.is_correct = true AND q.question_type = 'mcq';

  -- Điểm đề thi (lượt đầu, thang 10) theo thứ tự thời gian nộp
  WITH firsts AS (
    SELECT private.attempt_score10(ea.id) AS s10, ea.submitted_at, ea.started_at
    FROM public.exam_attempts ea
    WHERE ea.user_id = p_user_id AND ea.attempt_number = 1 AND ea.status IN ('submitted', 'expired')
  ), base AS (
    SELECT s10 FROM firsts WHERE s10 IS NOT NULL ORDER BY submitted_at, started_at LIMIT 1
  )
  SELECT max(f.s10), max(f.s10) - (SELECT s10 FROM base)
  INTO v_best10, v_progress
  FROM firsts f WHERE f.s10 IS NOT NULL;

  -- Nhóm luyện đề các tỉnh đã hoàn thành / đạt 3 sao
  SELECT count(*), count(*) FILTER (WHERE c.best_stars = 3)
  INTO v_groups_done, v_groups_3star
  FROM public.practice_group_completions c
  WHERE c.user_id = p_user_id;

  FOR v_badge IN
    SELECT b.*
    FROM public.badges b
    WHERE NOT EXISTS (
      SELECT 1 FROM public.user_badges ub
      WHERE ub.user_id = p_user_id AND ub.badge_id = b.id
    )
  LOOP
    v_qualified := false;

    IF v_badge.rule_type = 'active_days' THEN
      v_qualified := COALESCE(v_active, false);
    ELSIF v_badge.rule_type = 'streak_days' THEN
      v_qualified := COALESCE(v_streak, 0) >= v_badge.rule_threshold;
    ELSIF v_badge.rule_type = 'topics_completed' THEN
      v_qualified := v_topics_done >= v_badge.rule_threshold;
    ELSIF v_badge.rule_type = 'mcq_correct' THEN
      v_qualified := v_mcq_correct >= v_badge.rule_threshold;
    ELSIF v_badge.rule_type = 'exam_score10' THEN
      v_qualified := COALESCE(v_best10, 0) >= v_badge.rule_threshold;
    ELSIF v_badge.rule_type = 'exam_progress' THEN
      v_qualified := COALESCE(v_progress, 0) >= v_badge.rule_threshold;
    ELSIF v_badge.rule_type = 'topic_group_correct' THEN
      -- Mỗi câu tính theo lượt trả lời gần nhất
      SELECT count(*) FILTER (WHERE latest.is_correct), count(*)
      INTO v_group_correct, v_group_total
      FROM (
        SELECT DISTINCT ON (pa.question_id) pa.is_correct
        FROM public.practice_attempts pa
        JOIN public.topics t ON t.id = pa.topic_id
        WHERE pa.user_id = p_user_id
          AND t.code IN (SELECT jsonb_array_elements_text(COALESCE(v_badge.rule_params -> 'topics', '[]'::jsonb)))
        ORDER BY pa.question_id, pa.created_at DESC
      ) latest;

      v_qualified := v_group_correct >= v_badge.rule_threshold
        AND v_group_total > 0
        AND (v_group_correct * 100.0 / v_group_total) >= COALESCE((v_badge.rule_params ->> 'min_accuracy')::numeric, 0);
    ELSIF v_badge.rule_type = 'practice_groups_completed' THEN
      v_qualified := COALESCE(v_groups_done, 0) >= v_badge.rule_threshold;
    ELSIF v_badge.rule_type = 'practice_groups_3star' THEN
      v_qualified := COALESCE(v_groups_3star, 0) >= v_badge.rule_threshold;
    ELSIF v_badge.rule_type = 'practice_topic_cleared' THEN
      -- Chủ đề "phủ kín": đã hoàn thành mọi nhóm hiện có (1..N) của chủ đề
      IF COALESCE(v_groups_done, 0) > 0 THEN
        SELECT count(*) INTO v_topics_cleared
        FROM (
          SELECT DISTINCT c.topic_id
          FROM public.practice_group_completions c
          WHERE c.user_id = p_user_id
        ) d
        CROSS JOIN LATERAL (
          SELECT count(DISTINCT m.group_no)::integer AS total
          FROM private.practice_group_map(d.topic_id) m
        ) g
        WHERE g.total > 0
          AND NOT EXISTS (
            SELECT 1
            FROM generate_series(1, g.total) s(n)
            WHERE NOT EXISTS (
              SELECT 1 FROM public.practice_group_completions c2
              WHERE c2.user_id = p_user_id AND c2.topic_id = d.topic_id AND c2.group_no = s.n
            )
          );
        v_qualified := COALESCE(v_topics_cleared, 0) >= v_badge.rule_threshold;
      END IF;
    END IF;

    IF v_qualified THEN
      INSERT INTO public.user_badges (user_id, badge_id)
      VALUES (p_user_id, v_badge.id)
      ON CONFLICT (user_id, badge_id) DO NOTHING;

      IF FOUND AND v_badge.xp_bonus > 0 THEN
        PERFORM private.award_xp(p_user_id, 'badge', v_badge.id, v_badge.xp_bonus);
      END IF;
    END IF;
  END LOOP;
END;
$$;
REVOKE ALL ON FUNCTION private.check_badges(uuid, boolean) FROM PUBLIC;

-- ---------------------------------------------------------------------------
-- 6. Danh sách nhóm của học sinh: thêm số sao (đổi kiểu trả về → tạo lại)
-- ---------------------------------------------------------------------------
DROP FUNCTION IF EXISTS public.get_practice_groups(uuid);

CREATE FUNCTION public.get_practice_groups(p_topic_id uuid)
RETURNS TABLE (
  group_no integer,
  question_count integer,
  biet_count integer,
  hieu_count integer,
  van_dung_count integer,
  answered_count integer,
  correct_count integer,
  stars integer,
  best_stars integer,
  completed_at timestamptz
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
    s.group_no,
    s.question_count,
    s.biet_count,
    s.hieu_count,
    s.van_dung_count,
    s.answered_count,
    s.correct_count,
    c.stars::integer,
    c.best_stars::integer,
    c.first_completed_at
  FROM (
    SELECT
      m.group_no,
      count(*)::integer AS question_count,
      count(*) FILTER (WHERE q.cognitive_level = 'biet')::integer AS biet_count,
      count(*) FILTER (WHERE q.cognitive_level = 'hieu')::integer AS hieu_count,
      count(*) FILTER (WHERE q.cognitive_level = 'van_dung')::integer AS van_dung_count,
      count(latest.is_correct)::integer AS answered_count,
      count(*) FILTER (WHERE latest.is_correct = true)::integer AS correct_count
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
  ) s
  LEFT JOIN public.practice_group_completions c
    ON c.user_id = v_uid AND c.topic_id = p_topic_id AND c.group_no = s.group_no
  ORDER BY s.group_no;
END;
$$;
REVOKE EXECUTE ON FUNCTION public.get_practice_groups(uuid) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.get_practice_groups(uuid) TO authenticated;

-- ---------------------------------------------------------------------------
-- 7. Giáo viên: tiến độ luyện đề các tỉnh của từng học sinh
--    p_class_name: NULL = tất cả; '__UNSET__' = chưa khai báo lớp.
-- ---------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.get_students_practice_group_progress(p_class_name text DEFAULT NULL)
RETURNS jsonb
LANGUAGE plpgsql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_filter text := NULLIF(trim(COALESCE(p_class_name, '')), '');
  v_classes text[];
  v_topics jsonb;
  v_total_groups integer;
  v_students jsonb;
BEGIN
  PERFORM private.assert_can_use();

  IF NOT public.is_teacher_or_admin() THEN
    RAISE EXCEPTION 'Chỉ giáo viên hoặc quản trị viên mới có quyền xem tiến độ luyện đề.' USING ERRCODE = '42501';
  END IF;

  SELECT COALESCE(ARRAY_AGG(DISTINCT trim(p.class_name) ORDER BY trim(p.class_name)), ARRAY[]::text[])
  INTO v_classes
  FROM public.profiles p
  WHERE p.role = 'student'
    AND NULLIF(trim(COALESCE(p.class_name, '')), '') IS NOT NULL;

  WITH tp AS MATERIALIZED (
    SELECT t.id, t.code, t.title, t.order_index, g.cnt AS group_count
    FROM public.topics t
    CROSS JOIN LATERAL (
      SELECT count(DISTINCT m.group_no)::integer AS cnt FROM private.practice_group_map(t.id) m
    ) g
    WHERE t.is_published = true AND g.cnt > 0
  ),
  topics_json AS (
    SELECT
      COALESCE(jsonb_agg(jsonb_build_object(
        'topic_id', tp.id, 'code', tp.code, 'title', tp.title, 'group_count', tp.group_count
      ) ORDER BY tp.order_index, tp.code), '[]'::jsonb) AS topics,
      COALESCE(sum(tp.group_count), 0)::integer AS total_groups
    FROM tp
  ),
  st AS (
    SELECT p.id, p.full_name, p.username, p.class_name
    FROM public.profiles p
    WHERE p.role = 'student'
      AND (
        v_filter IS NULL
        OR (v_filter = '__UNSET__' AND NULLIF(trim(COALESCE(p.class_name, '')), '') IS NULL)
        OR (v_filter <> '__UNSET__' AND p.class_name IS NOT NULL AND lower(trim(p.class_name)) = lower(v_filter))
      )
  ),
  c AS (
    SELECT c.user_id, c.topic_id, c.best_stars, c.first_completed_at, c.updated_at
    FROM public.practice_group_completions c
    JOIN tp ON tp.id = c.topic_id AND c.group_no <= tp.group_count
    WHERE c.user_id IN (SELECT st.id FROM st)
  ),
  per_topic AS (
    SELECT c.user_id, c.topic_id, count(*)::integer AS done, sum(c.best_stars)::integer AS stars
    FROM c GROUP BY c.user_id, c.topic_id
  ),
  per_student AS (
    SELECT
      c.user_id,
      count(*)::integer AS done,
      sum(c.best_stars)::integer AS stars,
      count(*) FILTER (WHERE c.best_stars = 3)::integer AS three_star,
      max(GREATEST(c.first_completed_at, c.updated_at)) AS last_at
    FROM c GROUP BY c.user_id
  ),
  topic_map AS (
    SELECT pt.user_id,
      jsonb_object_agg(pt.topic_id::text, jsonb_build_object('done', pt.done, 'stars', pt.stars)) AS topics
    FROM per_topic pt GROUP BY pt.user_id
  ),
  students_json AS (
    SELECT COALESCE(jsonb_agg(jsonb_build_object(
        'student_id', st.id,
        'full_name', st.full_name,
        'username', st.username,
        'class_name', st.class_name,
        'groups_completed', COALESCE(ps.done, 0),
        'stars', COALESCE(ps.stars, 0),
        'three_star_groups', COALESCE(ps.three_star, 0),
        'last_completed_at', ps.last_at,
        'topics', COALESCE(tm.topics, '{}'::jsonb)
      ) ORDER BY COALESCE(ps.done, 0) DESC, COALESCE(ps.stars, 0) DESC, st.full_name), '[]'::jsonb) AS students
    FROM st
    LEFT JOIN per_student ps ON ps.user_id = st.id
    LEFT JOIN topic_map tm ON tm.user_id = st.id
  )
  SELECT tj.topics, tj.total_groups, sj.students
  INTO v_topics, v_total_groups, v_students
  FROM topics_json tj CROSS JOIN students_json sj;

  RETURN jsonb_build_object(
    'classes', to_jsonb(v_classes),
    'topics', v_topics,
    'total_groups', v_total_groups,
    'students', v_students
  );
END;
$$;
REVOKE EXECUTE ON FUNCTION public.get_students_practice_group_progress(text) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.get_students_practice_group_progress(text) TO authenticated;
