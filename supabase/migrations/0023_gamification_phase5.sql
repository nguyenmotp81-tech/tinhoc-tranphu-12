-- ============================================================================
-- 0023_gamification_phase5.sql
-- Giai đoạn 5: Hệ thống game hoá học tập
--   * 6 cấp độ, 8 huy hiệu, 5 nhiệm vụ hằng ngày (danh mục do migration quản lý)
--   * XP từ hoạt động thật: bài lý thuyết, câu hỏi, bộ luyện tập 10 câu/chủ đề,
--     nhiệm vụ (hằng ngày & giáo viên giao), tiến bộ điểm đề thi
--   * Nhân vật đồng hành (profiles.companion) tăng cấp theo XP
--   * Bảng xếp hạng tuần / toàn thời gian / theo lớp / tiến bộ nhiều nhất
--   * RPC trang chủ học sinh get_student_home
-- Không có XP cho đăng nhập hay tải lại trang: mọi XP đều phát sinh trong RPC/
-- trigger chấm bài ở máy chủ. Chạy lại nhiều lần an toàn.
-- ============================================================================

-- ---------------------------------------------------------------------------
-- 1. Cột mới
-- ---------------------------------------------------------------------------
ALTER TABLE public.profiles
  ADD COLUMN IF NOT EXISTS companion text NOT NULL DEFAULT 'bit';

DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM pg_constraint WHERE conname = 'profiles_companion_check'
  ) THEN
    ALTER TABLE public.profiles
      ADD CONSTRAINT profiles_companion_check CHECK (companion IN ('bit', 'byte', 'pixel', 'code'));
  END IF;
END;
$$;

-- Tham số luật huy hiệu (vd danh sách mã chủ đề, tỉ lệ đúng tối thiểu)
ALTER TABLE public.badges
  ADD COLUMN IF NOT EXISTS rule_params jsonb NOT NULL DEFAULT '{}'::jsonb;

-- ---------------------------------------------------------------------------
-- 2. Cấp độ: 6 danh hiệu
-- ---------------------------------------------------------------------------
UPDATE public.profiles SET level = 1 WHERE level <> 1;
DELETE FROM public.levels WHERE level > 1;
UPDATE public.levels SET title = 'Tân binh Tin học', min_xp = 0, badge_icon = 'sprout' WHERE level = 1;
INSERT INTO public.levels (level, title, min_xp, badge_icon) VALUES
  (2, 'Người khám phá',      300,  'compass'),
  (3, 'Chiến binh tri thức', 1000, 'swords'),
  (4, 'Cao thủ Tin học',     2500, 'zap'),
  (5, 'Bậc thầy Tin học',    5000, 'crown'),
  (6, 'Nhà chinh phục',      9000, 'trophy')
ON CONFLICT (level) DO UPDATE SET
  title = EXCLUDED.title, min_xp = EXCLUDED.min_xp, badge_icon = EXCLUDED.badge_icon;

UPDATE public.profiles p
SET level = (SELECT max(l.level) FROM public.levels l WHERE l.min_xp <= p.xp)
WHERE p.level IS DISTINCT FROM (SELECT max(l.level) FROM public.levels l WHERE l.min_xp <= p.xp);

-- ---------------------------------------------------------------------------
-- 3. Huy hiệu: 8 huy hiệu
-- ---------------------------------------------------------------------------
DELETE FROM public.badges
WHERE code NOT IN (
  'FIRST_DAY', 'STREAK_7', 'TOPICS_5', 'MCQ_MASTER',
  'HTML_CSS_EXPERT', 'PYTHON_MASTER', 'EXAM_CONQUEROR', 'BIG_PROGRESS'
);

INSERT INTO public.badges (code, name, description, icon, rule_type, rule_threshold, xp_bonus, rule_params) VALUES
  ('FIRST_DAY',       'Ngày đầu tiên',       'Có ngày học đầu tiên: hoàn thành một bài học, câu hỏi hoặc đề thi.', 'sunrise',  'active_days',         1,   30,  '{}'),
  ('STREAK_7',        'Chăm chỉ 7 ngày',     'Học liên tiếp 7 ngày không nghỉ.',                                    'flame',    'streak_days',         7,   80,  '{}'),
  ('TOPICS_5',        'Hoàn thành 5 chủ đề', 'Hoàn thành toàn bộ bài lý thuyết của 5 chủ đề.',                      'map',      'topics_completed',    5,   150, '{}'),
  ('MCQ_MASTER',      'Bậc thầy trắc nghiệm','Trả lời đúng 100 câu trắc nghiệm khác nhau.',                         'target',   'mcq_correct',         100, 120, '{}'),
  ('HTML_CSS_EXPERT', 'Chuyên gia HTML/CSS', 'Làm đúng 30 câu về HTML/CSS, tỉ lệ đúng từ 80% trở lên.',             'code',     'topic_group_correct', 30,  100, '{"topics":["12-F","12-F-ICT"],"min_accuracy":80}'),
  ('PYTHON_MASTER',   'Cao thủ Python',      'Làm đúng 30 câu về lập trình Python, tỉ lệ đúng từ 80% trở lên.',     'terminal', 'topic_group_correct', 30,  100, '{"topics":["10-F","11-F-CS"],"min_accuracy":80}'),
  ('EXAM_CONQUEROR',  'Chinh phục đề thi',   'Đạt từ 8 điểm (thang 10) ở lượt làm đầu tiên của một đề.',            'trophy',   'exam_score10',        8,   150, '{}'),
  ('BIG_PROGRESS',    'Tiến bộ vượt bậc',    'Điểm đề thi (lượt đầu) cao hơn đề đầu tiên em làm từ 2 điểm trở lên.','trending-up','exam_progress',     2,   150, '{}')
ON CONFLICT (code) DO UPDATE SET
  name = EXCLUDED.name,
  description = EXCLUDED.description,
  icon = EXCLUDED.icon,
  rule_type = EXCLUDED.rule_type,
  rule_threshold = EXCLUDED.rule_threshold,
  xp_bonus = EXCLUDED.xp_bonus,
  rule_params = EXCLUDED.rule_params;

-- ---------------------------------------------------------------------------
-- 4. Nhiệm vụ hằng ngày: 5 nhiệm vụ
-- ---------------------------------------------------------------------------
UPDATE public.daily_mission_templates
SET is_active = false
WHERE code NOT IN ('READ_1_LESSON', 'ANSWER_10', 'REVIEW_WRONG', 'PRACTICE_SET', 'FINISH_1_EXAM');

INSERT INTO public.daily_mission_templates (code, title, description, action_type, target_count, xp_reward, is_active) VALUES
  ('READ_1_LESSON', 'Học một bài lý thuyết',   'Đọc xong và vượt qua kiểm tra nhanh 1 bài học.',               'complete_lesson',       1,  30, true),
  ('ANSWER_10',     'Làm 10 câu hỏi',          'Trả lời 10 câu luyện tập bất kỳ.',                             'answer_practice',       10, 30, true),
  ('REVIEW_WRONG',  'Ôn tập câu sai',          'Làm đúng lại 3 câu em đã từng làm sai ở những ngày trước.',    'review_wrong',          3,  40, true),
  ('PRACTICE_SET',  'Hoàn thành một chủ đề',   'Làm đủ 10 câu khác nhau của cùng một chủ đề trong hôm nay.',   'complete_practice_set', 1,  40, true),
  ('FINISH_1_EXAM', 'Làm một bài kiểm tra ngắn','Nộp hoàn chỉnh 1 đề kiểm tra hoặc đề thi thử.',               'submit_exam',           1,  50, true)
ON CONFLICT (code) DO UPDATE SET
  title = EXCLUDED.title,
  description = EXCLUDED.description,
  action_type = EXCLUDED.action_type,
  target_count = EXCLUDED.target_count,
  xp_reward = EXCLUDED.xp_reward,
  is_active = EXCLUDED.is_active;

-- Nhiệm vụ hôm nay chưa làm của mẫu đã tắt thì bỏ đi để danh sách gọn
DELETE FROM public.user_daily_missions udm
USING public.daily_mission_templates t
WHERE t.id = udm.template_id
  AND t.is_active = false
  AND udm.mission_date = private.today_vn()
  AND udm.is_claimed = false;


-- ---------------------------------------------------------------------------
-- 4b. Sửa lỗi ensure_daily_missions: tên cột trả về (template_id...) trùng tên cột
--     trong ON CONFLICT gây lỗi "column reference is ambiguous" → ưu tiên tên cột.
-- ---------------------------------------------------------------------------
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
#variable_conflict use_column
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
REVOKE EXECUTE ON FUNCTION public.ensure_daily_missions() FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.ensure_daily_missions() TO authenticated;

-- ---------------------------------------------------------------------------
-- 5. Điểm đề thi quy về thang 10 (đề kiểm tra của giáo viên có thể khác 10 điểm)
-- ---------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION private.attempt_score10(p_attempt_id uuid)
RETURNS numeric
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT CASE WHEN COALESCE(t.total, 0) > 0 THEN round(ea.score * 10 / t.total, 2) ELSE NULL END
  FROM public.exam_attempts ea
  CROSS JOIN LATERAL (
    SELECT sum(eq.points) AS total
    FROM public.exam_questions eq
    WHERE eq.exam_id = ea.exam_id
      AND (
        eq.section IN ('part1_mcq', 'part2_common')
        OR (ea.chosen_track = 'cs' AND eq.section = 'part2_cs')
        OR (ea.chosen_track = 'ict' AND eq.section = 'part2_ict')
      )
  ) t
  WHERE ea.id = p_attempt_id AND ea.score IS NOT NULL;
$$;
REVOKE ALL ON FUNCTION private.attempt_score10(uuid) FROM PUBLIC;

-- ---------------------------------------------------------------------------
-- 6. Xét huy hiệu (viết lại theo bộ luật mới)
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
-- 7. Trigger: mỗi câu luyện tập → nhiệm vụ + thưởng bộ 10 câu/chủ đề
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

  RETURN NEW;
END;
$$;
REVOKE ALL ON FUNCTION private.on_practice_attempt() FROM PUBLIC;

DROP TRIGGER IF EXISTS trg_practice_attempt_gamification ON public.practice_attempts;
CREATE TRIGGER trg_practice_attempt_gamification
  AFTER INSERT ON public.practice_attempts
  FOR EACH ROW EXECUTE FUNCTION private.on_practice_attempt();

-- ---------------------------------------------------------------------------
-- 8. Trigger: nộp đề lượt đầu → XP tiến bộ + xét huy hiệu điểm số
-- ---------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION private.on_exam_attempt_finished()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_now numeric;
  v_prev numeric;
BEGIN
  -- Chỉ lượt đầu có trả lời (xp_earned > 0 do grade_exam_attempt quyết định)
  IF NEW.attempt_number <> 1 OR NEW.xp_earned <= 0 THEN
    RETURN NEW;
  END IF;

  v_now := private.attempt_score10(NEW.id);

  SELECT max(private.attempt_score10(ea.id)) INTO v_prev
  FROM public.exam_attempts ea
  WHERE ea.user_id = NEW.user_id
    AND ea.id <> NEW.id
    AND ea.exam_id <> NEW.exam_id
    AND ea.attempt_number = 1
    AND ea.status IN ('submitted', 'expired');

  -- Có tiến bộ: vượt điểm cao nhất của các đề trước từ 0,5 điểm (thang 10) → +30 XP
  IF v_now IS NOT NULL AND v_prev IS NOT NULL AND v_now - v_prev >= 0.5
     AND NOT EXISTS (
       SELECT 1 FROM public.xp_logs xl
       WHERE xl.user_id = NEW.user_id AND xl.source_type = 'progress' AND xl.source_id = NEW.id
     ) THEN
    PERFORM private.award_xp(NEW.user_id, 'progress', NEW.id, 30);
  END IF;

  PERFORM private.check_badges(NEW.user_id, true);
  RETURN NEW;
END;
$$;
REVOKE ALL ON FUNCTION private.on_exam_attempt_finished() FROM PUBLIC;

DROP TRIGGER IF EXISTS trg_exam_attempt_finished ON public.exam_attempts;
CREATE TRIGGER trg_exam_attempt_finished
  AFTER UPDATE OF status ON public.exam_attempts
  FOR EACH ROW
  WHEN (OLD.status = 'in_progress' AND NEW.status IN ('submitted', 'expired'))
  EXECUTE FUNCTION private.on_exam_attempt_finished();

-- ---------------------------------------------------------------------------
-- 9. Trigger: hoàn thành nhiệm vụ giáo viên giao → XP (đúng hạn 20, nộp muộn 10)
-- ---------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION private.on_assignment_completed()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
  IF NEW.status NOT IN ('completed', 'late') THEN
    RETURN NEW;
  END IF;
  IF TG_OP = 'UPDATE' AND OLD.status IN ('completed', 'late') THEN
    RETURN NEW;
  END IF;
  IF EXISTS (
    SELECT 1 FROM public.xp_logs xl
    WHERE xl.user_id = NEW.student_id AND xl.source_type = 'assignment' AND xl.source_id = NEW.assignment_id
  ) THEN
    RETURN NEW;
  END IF;

  PERFORM private.award_xp(
    NEW.student_id, 'assignment', NEW.assignment_id,
    CASE WHEN NEW.status = 'completed' THEN 20 ELSE 10 END
  );
  RETURN NEW;
END;
$$;
REVOKE ALL ON FUNCTION private.on_assignment_completed() FROM PUBLIC;

DROP TRIGGER IF EXISTS trg_assignment_completed_xp ON public.assignment_submissions;
CREATE TRIGGER trg_assignment_completed_xp
  AFTER INSERT OR UPDATE OF status ON public.assignment_submissions
  FOR EACH ROW EXECUTE FUNCTION private.on_assignment_completed();

-- ---------------------------------------------------------------------------
-- 10. RPC: chọn nhân vật đồng hành
-- ---------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.set_my_companion(p_companion text)
RETURNS text
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
  PERFORM private.assert_can_use();
  IF p_companion IS NULL OR p_companion NOT IN ('bit', 'byte', 'pixel', 'code') THEN
    RAISE EXCEPTION 'Nhân vật không hợp lệ.' USING ERRCODE = '22023';
  END IF;
  UPDATE public.profiles SET companion = p_companion WHERE id = auth.uid();
  RETURN p_companion;
END;
$$;
REVOKE EXECUTE ON FUNCTION public.set_my_companion(text) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.set_my_companion(text) TO authenticated;

-- ---------------------------------------------------------------------------
-- 11. RPC: bảng xếp hạng (tuần / toàn thời gian / tiến bộ; toàn trường / lớp)
--     Không trả id, email; chỉ liệt kê học sinh có XP > 0 trong kỳ.
-- ---------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.get_leaderboard_v2(
  p_period text DEFAULT 'weekly',
  p_scope text DEFAULT 'school',
  p_limit integer DEFAULT 10
)
RETURNS jsonb
LANGUAGE plpgsql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_uid uuid := auth.uid();
  v_limit integer := LEAST(50, GREATEST(3, COALESCE(p_limit, 10)));
  v_week_start timestamptz := private.week_start_vn();
  v_prev_start timestamptz := private.week_start_vn() - interval '7 days';
  v_class text;
  v_result jsonb;
BEGIN
  PERFORM private.assert_can_use();

  IF p_period NOT IN ('weekly', 'all_time', 'improved') THEN
    RAISE EXCEPTION 'Kỳ xếp hạng không hợp lệ.' USING ERRCODE = '22023';
  END IF;
  IF p_scope NOT IN ('school', 'class') THEN
    RAISE EXCEPTION 'Phạm vi xếp hạng không hợp lệ.' USING ERRCODE = '22023';
  END IF;

  SELECT NULLIF(trim(p.class_name), '') INTO v_class FROM public.profiles p WHERE p.id = v_uid;

  IF p_scope = 'class' AND v_class IS NULL THEN
    RETURN jsonb_build_object(
      'period', p_period, 'scope', p_scope, 'class_name', NULL, 'need_class', true,
      'rows', '[]'::jsonb, 'me', NULL, 'participants', 0, 'most_improved', NULL
    );
  END IF;

  WITH base AS (
    SELECT
      p.id, p.display_name, p.avatar_url, p.class_name, p.level, p.companion, p.xp,
      COALESCE((SELECT sum(xl.amount) FROM public.xp_logs xl
                WHERE xl.user_id = p.id AND xl.created_at >= v_week_start), 0)::integer AS week_xp,
      COALESCE((SELECT sum(xl.amount) FROM public.xp_logs xl
                WHERE xl.user_id = p.id AND xl.created_at >= v_prev_start AND xl.created_at < v_week_start), 0)::integer AS prev_xp
    FROM public.profiles p
    WHERE p.role = 'student'
      AND p.is_active = true
      AND (p_scope = 'school' OR lower(trim(p.class_name)) = lower(v_class))
  ), scored AS (
    SELECT b.*,
      CASE p_period
        WHEN 'weekly' THEN b.week_xp
        WHEN 'all_time' THEN b.xp
        ELSE GREATEST(b.week_xp - b.prev_xp, 0)
      END AS value,
      GREATEST(b.week_xp - b.prev_xp, 0) AS improved
    FROM base b
  ), ranked AS (
    SELECT s.*, RANK() OVER (ORDER BY s.value DESC) AS rnk,
      row_number() OVER (ORDER BY s.value DESC, s.xp DESC, s.display_name) AS pos
    FROM scored s
    WHERE s.value > 0
  )
  SELECT jsonb_build_object(
    'period', p_period,
    'scope', p_scope,
    'class_name', CASE WHEN p_scope = 'class' THEN v_class ELSE NULL END,
    'need_class', false,
    'participants', (SELECT count(*) FROM ranked),
    'rows', COALESCE((
      SELECT jsonb_agg(jsonb_build_object(
        'rank', r.rnk,
        'display_name', r.display_name,
        'avatar_url', r.avatar_url,
        'class_name', r.class_name,
        'level', r.level,
        'level_title', (SELECT l.title FROM public.levels l WHERE l.level = r.level),
        'companion', r.companion,
        'value', r.value,
        'is_me', r.id = v_uid
      ) ORDER BY r.pos)
      FROM ranked r WHERE r.pos <= v_limit
    ), '[]'::jsonb),
    'me', (
      SELECT jsonb_build_object(
        'rank', (SELECT r.rnk FROM ranked r WHERE r.id = v_uid),
        'value', s.value,
        'in_top', EXISTS (SELECT 1 FROM ranked r WHERE r.id = v_uid AND r.pos <= v_limit),
        'gap_to_top', GREATEST(0, COALESCE(
          (SELECT r.value FROM ranked r WHERE r.pos = v_limit), 0) - s.value + 1)
      )
      FROM scored s WHERE s.id = v_uid
    ),
    'most_improved', (
      SELECT jsonb_build_object(
        'display_name', s.display_name,
        'class_name', s.class_name,
        'companion', s.companion,
        'level', s.level,
        'value', s.improved,
        'is_me', s.id = v_uid
      )
      FROM scored s
      WHERE s.improved > 0
      ORDER BY s.improved DESC, s.week_xp DESC, s.display_name
      LIMIT 1
    )
  ) INTO v_result;

  RETURN v_result;
END;
$$;
REVOKE EXECUTE ON FUNCTION public.get_leaderboard_v2(text, text, integer) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.get_leaderboard_v2(text, text, integer) TO authenticated;

-- ---------------------------------------------------------------------------
-- 12. RPC: dữ liệu trang chủ học sinh
-- ---------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.get_student_home()
RETURNS jsonb
LANGUAGE plpgsql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_uid uuid := auth.uid();
  v_today date := private.today_vn();
  v_p record;
  v_result jsonb;
BEGIN
  PERFORM private.assert_can_use();

  SELECT p.* INTO v_p FROM public.profiles p WHERE p.id = v_uid;
  IF NOT FOUND THEN
    RAISE EXCEPTION 'Không tìm thấy hồ sơ.' USING ERRCODE = 'P0002';
  END IF;

  SELECT jsonb_build_object(
    'display_name', v_p.display_name,
    'class_name', v_p.class_name,
    'companion', v_p.companion,
    'xp', v_p.xp,
    'level', v_p.level,
    'level_title', (SELECT l.title FROM public.levels l WHERE l.level = v_p.level),
    'level_min_xp', (SELECT l.min_xp FROM public.levels l WHERE l.level = v_p.level),
    'next_level', (SELECT l.level FROM public.levels l WHERE l.level = v_p.level + 1),
    'next_level_title', (SELECT l.title FROM public.levels l WHERE l.level = v_p.level + 1),
    'next_level_min_xp', (SELECT l.min_xp FROM public.levels l WHERE l.level = v_p.level + 1),
    -- Chuỗi đã đứt (không học hôm qua lẫn hôm nay) thì hiển thị 0
    'streak_days', CASE WHEN v_p.last_active_date >= v_today - 1 THEN v_p.streak_days ELSE 0 END,
    'longest_streak', v_p.longest_streak,
    'studied_today', COALESCE(v_p.last_active_date = v_today, false),
    'today_xp', COALESCE((SELECT sum(xl.amount) FROM public.xp_logs xl
                          WHERE xl.user_id = v_uid AND (xl.created_at AT TIME ZONE 'Asia/Ho_Chi_Minh')::date = v_today), 0),
    'week_xp', COALESCE((SELECT sum(xl.amount) FROM public.xp_logs xl
                         WHERE xl.user_id = v_uid AND xl.created_at >= private.week_start_vn()), 0),
    'continue_lessons', COALESCE((
      SELECT jsonb_agg(x ORDER BY x.last_viewed_at DESC)
      FROM (
        SELECT l.title, l.slug AS lesson_slug, t.slug AS topic_slug, t.title AS topic_title,
               t.code AS topic_code, lp.last_viewed_at
        FROM public.lesson_progress lp
        JOIN public.lessons l ON l.id = lp.lesson_id
        JOIN public.topics t ON t.id = l.topic_id
        WHERE lp.user_id = v_uid AND lp.status = 'in_progress'
          AND l.is_published = true AND t.is_published = true
        ORDER BY lp.last_viewed_at DESC NULLS LAST
        LIMIT 3
      ) x
    ), '[]'::jsonb),
    'badges', COALESCE((
      SELECT jsonb_agg(jsonb_build_object(
        'code', b.code, 'name', b.name, 'description', b.description, 'icon', b.icon,
        'xp_bonus', b.xp_bonus, 'earned_at', ub.earned_at
      ) ORDER BY ub.earned_at NULLS LAST, b.xp_bonus, b.code)
      FROM public.badges b
      LEFT JOIN public.user_badges ub ON ub.badge_id = b.id AND ub.user_id = v_uid
    ), '[]'::jsonb),
    'recent_xp', COALESCE((
      SELECT jsonb_agg(x ORDER BY x.created_at DESC)
      FROM (
        SELECT xl.source_type, xl.amount, xl.created_at
        FROM public.xp_logs xl
        WHERE xl.user_id = v_uid
        ORDER BY xl.created_at DESC
        LIMIT 8
      ) x
    ), '[]'::jsonb)
  ) INTO v_result;

  RETURN v_result;
END;
$$;
REVOKE EXECUTE ON FUNCTION public.get_student_home() FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.get_student_home() TO authenticated;
