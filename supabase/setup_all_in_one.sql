-- ============================================================================
-- 0001_init_enums_and_core.sql
-- Khởi tạo schema private, 13 ENUMs, bảng cốt lõi (theo từng học sinh) & triggers
-- ============================================================================

CREATE EXTENSION IF NOT EXISTS pgcrypto;

-- 1. Schema nội bộ (KHÔNG expose qua PostgREST)
CREATE SCHEMA IF NOT EXISTS private;
REVOKE ALL ON SCHEMA private FROM PUBLIC, anon, authenticated;

-- Ngăn hàm mới tự động mở quyền EXECUTE cho PUBLIC
ALTER DEFAULT PRIVILEGES IN SCHEMA public  REVOKE EXECUTE ON FUNCTIONS FROM PUBLIC;
ALTER DEFAULT PRIVILEGES IN SCHEMA private REVOKE EXECUTE ON FUNCTIONS FROM PUBLIC;

-- 2. Định nghĩa 13 ENUMs chuẩn (DATABASE_SCHEMA.md mục 1)
CREATE TYPE public.user_role AS ENUM ('student', 'teacher', 'admin');
CREATE TYPE public.study_track AS ENUM ('cs', 'ict');
CREATE TYPE public.topic_track AS ENUM ('common', 'cs', 'ict');
CREATE TYPE public.progress_status AS ENUM ('not_started', 'in_progress', 'completed');
CREATE TYPE public.question_type AS ENUM ('mcq', 'true_false_group');
CREATE TYPE public.cognitive_level AS ENUM ('biet', 'hieu', 'van_dung');
CREATE TYPE public.exam_type AS ENUM ('official', 'sample', 'mock', 'topic_test');
CREATE TYPE public.exam_section AS ENUM ('part1_mcq', 'part2_common', 'part2_cs', 'part2_ict');
CREATE TYPE public.attempt_status AS ENUM ('in_progress', 'submitted', 'expired');
CREATE TYPE public.xp_source AS ENUM ('lesson', 'practice', 'exam', 'mission', 'streak', 'badge');
CREATE TYPE public.mission_action AS ENUM ('complete_lesson', 'answer_practice_correct', 'submit_exam', 'earn_xp');
CREATE TYPE public.assignment_type AS ENUM ('lesson', 'practice_topic', 'exam');
CREATE TYPE public.submission_status AS ENUM ('pending', 'in_progress', 'completed', 'late');

-- 3. Bảng cấp độ (levels - tạo trước vì profiles tham chiếu tới levels)
CREATE TABLE public.levels (
  level      integer PRIMARY KEY CHECK (level >= 1),
  title      text NOT NULL,
  min_xp     integer UNIQUE NOT NULL CHECK (min_xp >= 0),
  badge_icon text NULL
);

INSERT INTO public.levels (level, title, min_xp, badge_icon)
VALUES (1, 'Khởi động Bit', 0, 'sparkles')
ON CONFLICT (level) DO NOTHING;

-- 4. Bảng hồ sơ người dùng (profiles) — học sinh tự khai báo tên lớp qua class_name
CREATE TABLE public.profiles (
  id                   uuid PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  full_name            text NOT NULL,
  display_name         text NOT NULL,
  class_name           text NULL CHECK (class_name IS NULL OR length(trim(class_name)) <= 32),
  username             text UNIQUE NOT NULL CHECK (username ~ '^[a-z0-9._]{3,32}$'),
  must_change_password boolean NOT NULL DEFAULT true,
  avatar_url           text NULL,
  role                 public.user_role NOT NULL DEFAULT 'student',
  track                public.study_track NOT NULL DEFAULT 'ict',
  xp                   integer NOT NULL DEFAULT 0 CHECK (xp >= 0),
  level                integer NOT NULL DEFAULT 1 REFERENCES public.levels(level),
  streak_days          integer NOT NULL DEFAULT 0 CHECK (streak_days >= 0),
  longest_streak       integer NOT NULL DEFAULT 0 CHECK (longest_streak >= 0),
  last_active_date     date NULL,
  is_active            boolean NOT NULL DEFAULT true,
  created_at           timestamptz NOT NULL DEFAULT now(),
  updated_at           timestamptz NOT NULL DEFAULT now()
);

-- 5. Bảng nhật ký kiểm toán (audit_logs)
CREATE TABLE public.audit_logs (
  id          uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  actor_id    uuid NULL REFERENCES public.profiles(id) ON DELETE SET NULL,
  action      text NOT NULL,
  entity_type text NOT NULL,
  entity_id   uuid NULL,
  metadata    jsonb NOT NULL DEFAULT '{}'::jsonb,
  created_at  timestamptz NOT NULL DEFAULT now()
);

-- ============================================================================
-- Hàm & Trigger nội bộ trong schema private
-- ============================================================================

CREATE OR REPLACE FUNCTION private.set_updated_at()
RETURNS trigger
LANGUAGE plpgsql
AS $$
BEGIN
  NEW.updated_at := now();
  RETURN NEW;
END;
$$;

CREATE TRIGGER trg_profiles_updated_at
  BEFORE UPDATE ON public.profiles
  FOR EACH ROW EXECUTE FUNCTION private.set_updated_at();

-- Kiểm tra tài khoản đang hoạt động và đã đổi mật khẩu ban đầu (gọi ở đầu mọi RPC)
CREATE OR REPLACE FUNCTION private.assert_can_use()
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_uid uuid := auth.uid();
  v_active boolean;
  v_must_change boolean;
BEGIN
  IF v_uid IS NULL THEN
    RAISE EXCEPTION 'Bạn cần đăng nhập để thực hiện thao tác này.' USING ERRCODE = '42501';
  END IF;

  SELECT p.is_active, p.must_change_password
  INTO v_active, v_must_change
  FROM public.profiles p
  WHERE p.id = v_uid;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'Không tìm thấy hồ sơ người dùng.' USING ERRCODE = '42501';
  END IF;

  IF NOT v_active THEN
    RAISE EXCEPTION 'Tài khoản đã bị khóa. Vui lòng liên hệ giáo viên hoặc quản trị viên.' USING ERRCODE = '42501';
  END IF;

  IF v_must_change THEN
    RAISE EXCEPTION 'Bạn cần đổi mật khẩu ban đầu trước khi sử dụng hệ thống.' USING ERRCODE = '42501';
  END IF;
END;
$$;

-- Trigger tự tạo profiles khi Edge Function provision-accounts hoặc admin tạo user
-- CHỈ đọc role/username/full_name/track/class_name từ raw_app_meta_data
CREATE OR REPLACE FUNCTION private.handle_new_user()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_app_meta jsonb := COALESCE(NEW.raw_app_meta_data, '{}'::jsonb);
  v_role_text text := COALESCE(v_app_meta ->> 'role', 'student');
  v_role public.user_role := 'student';
  v_track_text text := COALESCE(v_app_meta ->> 'track', 'ict');
  v_track public.study_track := 'ict';
  v_class_name text := NULLIF(trim(COALESCE(v_app_meta ->> 'class_name', '')), '');
  v_username text;
  v_full_name text;
BEGIN
  IF v_role_text IN ('student', 'teacher', 'admin') THEN
    v_role := v_role_text::public.user_role;
  END IF;

  IF v_track_text IN ('cs', 'ict') THEN
    v_track := v_track_text::public.study_track;
  END IF;

  v_username := lower(trim(COALESCE(
    NULLIF(v_app_meta ->> 'username', ''),
    split_part(COALESCE(NEW.email, ''), '@', 1)
  )));

  IF v_username !~ '^[a-z0-9._]{3,32}$' THEN
    v_username := 'u' || substr(replace(NEW.id::text, '-', ''), 1, 12);
  END IF;

  v_full_name := trim(COALESCE(NULLIF(v_app_meta ->> 'full_name', ''), v_username));

  INSERT INTO public.profiles (
    id,
    full_name,
    display_name,
    class_name,
    username,
    must_change_password,
    role,
    track
  )
  VALUES (
    NEW.id,
    v_full_name,
    v_full_name,
    v_class_name,
    v_username,
    true,
    v_role,
    v_track
  );

  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE FUNCTION private.handle_new_user();

-- Lớp bảo vệ thứ hai chặn client trực tiếp sửa cột nhạy cảm trên profiles
CREATE OR REPLACE FUNCTION private.guard_profile_sensitive_columns()
RETURNS trigger
LANGUAGE plpgsql
AS $$
BEGIN
  IF current_user IN ('authenticated', 'anon') THEN
    IF NEW.role IS DISTINCT FROM OLD.role
       OR NEW.username IS DISTINCT FROM OLD.username
       OR NEW.must_change_password IS DISTINCT FROM OLD.must_change_password
       OR NEW.xp IS DISTINCT FROM OLD.xp
       OR NEW.level IS DISTINCT FROM OLD.level
       OR NEW.streak_days IS DISTINCT FROM OLD.streak_days
       OR NEW.longest_streak IS DISTINCT FROM OLD.longest_streak
       OR NEW.last_active_date IS DISTINCT FROM OLD.last_active_date
       OR NEW.is_active IS DISTINCT FROM OLD.is_active THEN
      RAISE EXCEPTION 'Không được phép tự chỉnh sửa thông tin bảo mật hoặc điểm tiến trình.' USING ERRCODE = '42501';
    END IF;
  END IF;
  RETURN NEW;
END;
$$;

CREATE TRIGGER trg_guard_profile_sensitive_columns
  BEFORE UPDATE ON public.profiles
  FOR EACH ROW EXECUTE FUNCTION private.guard_profile_sensitive_columns();


-- ============================================================================
-- 0002_curriculum_and_questions.sql
-- Thư viện lý thuyết, ngân hàng câu hỏi (tách đáp án question_keys) & luyện tập
-- ============================================================================

-- 4. Chủ đề Tin học 12 GDPT 2018
CREATE TABLE public.topics (
  id           uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  code         text UNIQUE NOT NULL,
  title        text NOT NULL,
  slug         text UNIQUE NOT NULL,
  description  text NOT NULL DEFAULT '',
  track        public.topic_track NOT NULL DEFAULT 'common',
  icon         text NULL,
  order_index  integer NOT NULL DEFAULT 0,
  is_published boolean NOT NULL DEFAULT false,
  created_by   uuid NULL REFERENCES public.profiles(id) ON DELETE SET NULL,
  created_at   timestamptz NOT NULL DEFAULT now(),
  updated_at   timestamptz NOT NULL DEFAULT now()
);

CREATE TRIGGER trg_topics_updated_at
  BEFORE UPDATE ON public.topics
  FOR EACH ROW EXECUTE FUNCTION private.set_updated_at();

-- 5. Bài học lý thuyết
CREATE TABLE public.lessons (
  id                uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  topic_id          uuid NOT NULL REFERENCES public.topics(id) ON DELETE CASCADE,
  title             text NOT NULL,
  slug              text UNIQUE NOT NULL,
  summary           text NOT NULL DEFAULT '',
  content_md        text NOT NULL,
  estimated_minutes integer NOT NULL DEFAULT 15 CHECK (estimated_minutes > 0),
  xp_reward         integer NOT NULL DEFAULT 30 CHECK (xp_reward >= 0),
  order_index       integer NOT NULL DEFAULT 0,
  is_published      boolean NOT NULL DEFAULT false,
  created_by        uuid NULL REFERENCES public.profiles(id) ON DELETE SET NULL,
  created_at        timestamptz NOT NULL DEFAULT now(),
  updated_at        timestamptz NOT NULL DEFAULT now()
);

CREATE TRIGGER trg_lessons_updated_at
  BEFORE UPDATE ON public.lessons
  FOR EACH ROW EXECUTE FUNCTION private.set_updated_at();

-- 6. Tiến độ học bài lý thuyết
CREATE TABLE public.lesson_progress (
  id             uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id        uuid NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  lesson_id      uuid NOT NULL REFERENCES public.lessons(id) ON DELETE CASCADE,
  status         public.progress_status NOT NULL DEFAULT 'in_progress',
  check_score    numeric(5,2) NULL,
  completed_at   timestamptz NULL,
  last_viewed_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (user_id, lesson_id)
);

-- 7. Ngân hàng câu hỏi (KHÔNG chứa đáp án)
CREATE TABLE public.questions (
  id              uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  topic_id        uuid NOT NULL REFERENCES public.topics(id) ON DELETE RESTRICT,
  lesson_id       uuid NULL REFERENCES public.lessons(id) ON DELETE SET NULL,
  question_type   public.question_type NOT NULL,
  cognitive_level public.cognitive_level NOT NULL,
  track           public.topic_track NOT NULL DEFAULT 'common',
  content_md      text NOT NULL,
  options         jsonb NOT NULL,
  is_lesson_check boolean NOT NULL DEFAULT false,
  is_published    boolean NOT NULL DEFAULT false,
  is_archived     boolean NOT NULL DEFAULT false,
  created_by      uuid NULL REFERENCES public.profiles(id) ON DELETE SET NULL,
  created_at      timestamptz NOT NULL DEFAULT now(),
  updated_at      timestamptz NOT NULL DEFAULT now()
);

CREATE TRIGGER trg_questions_updated_at
  BEFORE UPDATE ON public.questions
  FOR EACH ROW EXECUTE FUNCTION private.set_updated_at();

-- 8. Đáp án & lời giải (tách riêng 1-1 để chống lộ qua RLS)
CREATE TABLE public.question_keys (
  question_id    uuid PRIMARY KEY REFERENCES public.questions(id) ON DELETE CASCADE,
  correct_answer jsonb NOT NULL,
  explanation_md text NOT NULL DEFAULT '',
  updated_at     timestamptz NOT NULL DEFAULT now()
);

CREATE TRIGGER trg_question_keys_updated_at
  BEFORE UPDATE ON public.question_keys
  FOR EACH ROW EXECUTE FUNCTION private.set_updated_at();

-- 9. Lịch sử luyện tập từng câu
CREATE TABLE public.practice_attempts (
  id              uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id         uuid NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  question_id     uuid NOT NULL REFERENCES public.questions(id) ON DELETE RESTRICT,
  topic_id        uuid NOT NULL REFERENCES public.topics(id),
  selected_answer jsonb NOT NULL,
  is_correct      boolean NOT NULL,
  score_ratio     numeric(4,2) NOT NULL CHECK (score_ratio BETWEEN 0 AND 1),
  xp_earned       integer NOT NULL DEFAULT 0 CHECK (xp_earned >= 0),
  time_spent_sec  integer NOT NULL DEFAULT 0 CHECK (time_spent_sec >= 0),
  created_at      timestamptz NOT NULL DEFAULT now()
);


-- ============================================================================
-- 0003_exams_and_attempts.sql
-- Đề thi tốt nghiệp THPT, cấu trúc câu hỏi, lượt thi & đáp án lưu nháp
-- ============================================================================

-- 10. Đề thi
CREATE TABLE public.exams (
  id               uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  title            text NOT NULL,
  slug             text UNIQUE NOT NULL,
  description      text NOT NULL DEFAULT '',
  exam_type        public.exam_type NOT NULL,
  exam_year        smallint NULL,
  source           text NOT NULL DEFAULT 'Trường THPT Trần Phú',
  duration_minutes integer NOT NULL DEFAULT 50 CHECK (duration_minutes > 0),
  total_score      numeric(4,2) NOT NULL DEFAULT 10.00 CHECK (total_score > 0),
  is_published     boolean NOT NULL DEFAULT false,
  is_archived      boolean NOT NULL DEFAULT false,
  created_by       uuid NULL REFERENCES public.profiles(id) ON DELETE SET NULL,
  created_at       timestamptz NOT NULL DEFAULT now(),
  updated_at       timestamptz NOT NULL DEFAULT now()
);

CREATE TRIGGER trg_exams_updated_at
  BEFORE UPDATE ON public.exams
  FOR EACH ROW EXECUTE FUNCTION private.set_updated_at();

-- 11. Ma trận câu hỏi trong đề thi
CREATE TABLE public.exam_questions (
  id          uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  exam_id     uuid NOT NULL REFERENCES public.exams(id) ON DELETE CASCADE,
  question_id uuid NOT NULL REFERENCES public.questions(id) ON DELETE RESTRICT,
  section     public.exam_section NOT NULL,
  order_index integer NOT NULL CHECK (order_index >= 1),
  points      numeric(4,2) NOT NULL CHECK (points > 0),
  UNIQUE (exam_id, question_id),
  UNIQUE (exam_id, section, order_index)
);

-- 12. Lượt làm đề thi
CREATE TABLE public.exam_attempts (
  id             uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  exam_id        uuid NOT NULL REFERENCES public.exams(id) ON DELETE RESTRICT,
  user_id        uuid NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  attempt_number integer NOT NULL CHECK (attempt_number >= 1),
  chosen_track   public.study_track NOT NULL DEFAULT 'ict',
  status         public.attempt_status NOT NULL DEFAULT 'in_progress',
  started_at     timestamptz NOT NULL DEFAULT now(),
  submitted_at   timestamptz NULL,
  time_spent_sec integer NOT NULL DEFAULT 0 CHECK (time_spent_sec >= 0),
  score          numeric(4,2) NULL,
  correct_count  integer NOT NULL DEFAULT 0,
  xp_earned      integer NOT NULL DEFAULT 0,
  UNIQUE (user_id, exam_id, attempt_number)
);

-- 13. Đáp án từng câu trong lượt thi (chỉ ghi qua RPC save_exam_answer & submit_exam_attempt)
CREATE TABLE public.exam_attempt_answers (
  id              uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  attempt_id      uuid NOT NULL REFERENCES public.exam_attempts(id) ON DELETE CASCADE,
  question_id     uuid NOT NULL REFERENCES public.questions(id) ON DELETE RESTRICT,
  selected_answer jsonb NULL,
  is_correct      boolean NULL,
  score_awarded   numeric(4,2) NOT NULL DEFAULT 0,
  updated_at      timestamptz NOT NULL DEFAULT now(),
  UNIQUE (attempt_id, question_id)
);

CREATE TRIGGER trg_exam_attempt_answers_updated_at
  BEFORE UPDATE ON public.exam_attempt_answers
  FOR EACH ROW EXECUTE FUNCTION private.set_updated_at();


-- ============================================================================
-- 0004_gamification_and_assignments.sql
-- Gamification (XP, nhiệm vụ hằng ngày, huy hiệu) & nhiệm vụ giáo viên giao
-- ============================================================================

-- Sổ cái cộng XP
CREATE TABLE public.xp_logs (
  id          uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id     uuid NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  source_type public.xp_source NOT NULL,
  source_id   uuid NULL,
  amount      integer NOT NULL CHECK (amount > 0),
  created_at  timestamptz NOT NULL DEFAULT now()
);

-- Mẫu nhiệm vụ hằng ngày
CREATE TABLE public.daily_mission_templates (
  id           uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  code         text UNIQUE NOT NULL,
  title        text NOT NULL,
  description  text NOT NULL DEFAULT '',
  action_type  public.mission_action NOT NULL,
  target_count integer NOT NULL CHECK (target_count > 0),
  xp_reward    integer NOT NULL CHECK (xp_reward > 0),
  is_active    boolean NOT NULL DEFAULT true
);

-- Tiến độ nhiệm vụ hằng ngày của học sinh
CREATE TABLE public.user_daily_missions (
  id            uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id       uuid NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  template_id   uuid NOT NULL REFERENCES public.daily_mission_templates(id) ON DELETE CASCADE,
  mission_date  date NOT NULL,
  current_count integer NOT NULL DEFAULT 0 CHECK (current_count >= 0),
  target_count  integer NOT NULL CHECK (target_count > 0),
  is_completed  boolean NOT NULL DEFAULT false,
  is_claimed    boolean NOT NULL DEFAULT false,
  completed_at  timestamptz NULL,
  UNIQUE (user_id, template_id, mission_date)
);

-- Danh mục huy hiệu
CREATE TABLE public.badges (
  id             uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  code           text UNIQUE NOT NULL,
  name           text NOT NULL,
  description    text NOT NULL,
  icon           text NOT NULL,
  rule_type      text NOT NULL,
  rule_threshold integer NOT NULL CHECK (rule_threshold > 0),
  xp_bonus       integer NOT NULL DEFAULT 50 CHECK (xp_bonus >= 0)
);

-- Huy hiệu học sinh đã đạt
CREATE TABLE public.user_badges (
  id        uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id   uuid NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  badge_id  uuid NOT NULL REFERENCES public.badges(id) ON DELETE CASCADE,
  earned_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (user_id, badge_id)
);

-- Nhiệm vụ giáo viên giao (target_class_name = NULL nghĩa là giao toàn khối 12)
CREATE TABLE public.assignments (
  id                uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  target_class_name text NULL,
  teacher_id        uuid NOT NULL REFERENCES public.profiles(id) ON DELETE RESTRICT,
  title             text NOT NULL,
  description       text NOT NULL DEFAULT '',
  assignment_type   public.assignment_type NOT NULL,
  target_id         uuid NOT NULL,
  target_count      integer NOT NULL DEFAULT 1 CHECK (target_count > 0),
  due_at            timestamptz NULL,
  is_published      boolean NOT NULL DEFAULT true,
  created_at        timestamptz NOT NULL DEFAULT now(),
  updated_at        timestamptz NOT NULL DEFAULT now()
);

CREATE TRIGGER trg_assignments_updated_at
  BEFORE UPDATE ON public.assignments
  FOR EACH ROW EXECUTE FUNCTION private.set_updated_at();

-- Tiến độ nộp nhiệm vụ của học sinh
CREATE TABLE public.assignment_submissions (
  id            uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  assignment_id uuid NOT NULL REFERENCES public.assignments(id) ON DELETE CASCADE,
  student_id    uuid NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  status        public.submission_status NOT NULL DEFAULT 'pending',
  score         numeric(5,2) NULL,
  completed_at  timestamptz NULL,
  updated_at    timestamptz NOT NULL DEFAULT now(),
  UNIQUE (assignment_id, student_id)
);

CREATE TRIGGER trg_assignment_submissions_updated_at
  BEFORE UPDATE ON public.assignment_submissions
  FOR EACH ROW EXECUTE FUNCTION private.set_updated_at();


-- ============================================================================
-- 0005_indexes_and_rls.sql
-- Chỉ mục, Helper RLS, Row Level Security cho 20 bảng, GRANT theo cột,
-- Triggers bảo vệ nội dung/đề thi & Supabase Storage Buckets
-- ============================================================================

-- ----------------------------------------------------------------------------
-- 1. Chỉ mục hiệu năng
-- ----------------------------------------------------------------------------
CREATE INDEX idx_lessons_topic_order
  ON public.lessons(topic_id, order_index) WHERE is_published = true;

CREATE INDEX idx_questions_filter
  ON public.questions(topic_id, cognitive_level, question_type, track)
  WHERE is_published = true AND is_archived = false;

CREATE INDEX idx_questions_lesson_check
  ON public.questions(lesson_id)
  WHERE is_lesson_check = true AND is_published = true AND is_archived = false;

CREATE INDEX idx_exam_questions_question
  ON public.exam_questions(question_id);

CREATE INDEX idx_exam_attempts_user_in_progress
  ON public.exam_attempts(user_id) WHERE status = 'in_progress';

CREATE INDEX idx_practice_user_topic
  ON public.practice_attempts(user_id, topic_id, created_at DESC);

CREATE INDEX idx_practice_user_question_day
  ON public.practice_attempts(user_id, question_id, created_at DESC);

CREATE INDEX idx_exam_questions_exam_section
  ON public.exam_questions(exam_id, section, order_index);

CREATE INDEX idx_exam_attempts_user_exam
  ON public.exam_attempts(user_id, exam_id, started_at DESC);

CREATE INDEX idx_exam_attempt_answers_attempt
  ON public.exam_attempt_answers(attempt_id);

CREATE INDEX idx_xp_logs_created_user
  ON public.xp_logs(created_at DESC, user_id);

CREATE INDEX idx_user_daily_missions_user_date
  ON public.user_daily_missions(user_id, mission_date);

CREATE INDEX idx_profiles_xp_desc
  ON public.profiles(xp DESC) WHERE role = 'student' AND is_active = true;

CREATE INDEX idx_profiles_class_name
  ON public.profiles(lower(trim(class_name))) WHERE role = 'student' AND class_name IS NOT NULL;

CREATE INDEX idx_assignments_target_due
  ON public.assignments(target_class_name, due_at);

-- ----------------------------------------------------------------------------
-- 2. Helper RLS (SECURITY DEFINER để tránh đệ quy RLS trên bảng profiles)
-- ----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.is_admin()
RETURNS boolean
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT EXISTS (
    SELECT 1
    FROM public.profiles p
    WHERE p.id = auth.uid()
      AND p.role = 'admin'
      AND p.is_active = true
  );
$$;

CREATE OR REPLACE FUNCTION public.is_teacher_or_admin()
RETURNS boolean
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT EXISTS (
    SELECT 1
    FROM public.profiles p
    WHERE p.id = auth.uid()
      AND p.role IN ('teacher', 'admin')
      AND p.is_active = true
  );
$$;

REVOKE EXECUTE ON FUNCTION public.is_admin() FROM PUBLIC, anon;
REVOKE EXECUTE ON FUNCTION public.is_teacher_or_admin() FROM PUBLIC, anon;

GRANT EXECUTE ON FUNCTION public.is_admin() TO authenticated;
GRANT EXECUTE ON FUNCTION public.is_teacher_or_admin() TO authenticated;

-- ----------------------------------------------------------------------------
-- 3. Quyền mức GRANT (lớp bổ sung cho RLS — DATABASE_SCHEMA.md mục 6.1)
-- ----------------------------------------------------------------------------
GRANT USAGE ON SCHEMA public TO authenticated;
GRANT SELECT ON ALL TABLES IN SCHEMA public TO authenticated;
GRANT INSERT, UPDATE, DELETE ON
  public.topics,
  public.lessons,
  public.questions,
  public.question_keys,
  public.exams,
  public.exam_questions,
  public.assignments,
  public.assignment_submissions,
  public.levels,
  public.daily_mission_templates,
  public.badges
TO authenticated;

-- profiles: client chỉ được sửa thông tin cá nhân (gồm tên lớp học sinh tự khai báo)
REVOKE INSERT, UPDATE, DELETE ON public.profiles FROM anon, authenticated;
GRANT  UPDATE (full_name, display_name, class_name, avatar_url, track) ON public.profiles TO authenticated;

-- Các bảng chỉ được ghi bởi RPC / trigger SECURITY DEFINER
REVOKE INSERT, UPDATE, DELETE ON
  public.lesson_progress,
  public.practice_attempts,
  public.exam_attempts,
  public.exam_attempt_answers,
  public.xp_logs,
  public.user_daily_missions,
  public.user_badges,
  public.audit_logs
FROM anon, authenticated;

-- Thu hồi toàn bộ quyền bảng public khỏi anon
REVOKE ALL ON ALL TABLES IN SCHEMA public FROM anon;

-- ----------------------------------------------------------------------------
-- 4. Bật Row Level Security trên TẤT CẢ 20 bảng trong schema public
-- ----------------------------------------------------------------------------
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.topics ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.lessons ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.lesson_progress ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.questions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.question_keys ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.practice_attempts ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.exams ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.exam_questions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.exam_attempts ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.exam_attempt_answers ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.levels ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.xp_logs ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.daily_mission_templates ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.user_daily_missions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.badges ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.user_badges ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.assignments ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.assignment_submissions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.audit_logs ENABLE ROW LEVEL SECURITY;

-- ----------------------------------------------------------------------------
-- 5. Chính sách RLS cho từng bảng (tất cả đều TO authenticated)
-- ----------------------------------------------------------------------------

-- 5.1 profiles (học sinh chỉ xem bản thân; giáo viên xem toàn bộ học sinh; admin xem tất cả)
CREATE POLICY "profiles_select_self_teacher_admin"
  ON public.profiles FOR SELECT TO authenticated
  USING (
    id = auth.uid()
    OR public.is_admin()
    OR (public.is_teacher_or_admin() AND role = 'student')
  );

CREATE POLICY "profiles_update_self"
  ON public.profiles FOR UPDATE TO authenticated
  USING (id = auth.uid() AND is_active = true)
  WITH CHECK (id = auth.uid() AND is_active = true);

-- 5.2 topics
CREATE POLICY "topics_select"
  ON public.topics FOR SELECT TO authenticated
  USING (is_published = true OR public.is_teacher_or_admin());

CREATE POLICY "topics_manage_teacher_admin"
  ON public.topics FOR ALL TO authenticated
  USING (public.is_teacher_or_admin())
  WITH CHECK (public.is_teacher_or_admin());

-- 5.3 lessons
CREATE POLICY "lessons_select"
  ON public.lessons FOR SELECT TO authenticated
  USING (
    (is_published = true AND EXISTS (
      SELECT 1 FROM public.topics t WHERE t.id = lessons.topic_id AND t.is_published = true
    ))
    OR public.is_teacher_or_admin()
  );

CREATE POLICY "lessons_manage_teacher_admin"
  ON public.lessons FOR ALL TO authenticated
  USING (public.is_teacher_or_admin())
  WITH CHECK (public.is_teacher_or_admin());

-- 5.4 lesson_progress
CREATE POLICY "lesson_progress_select"
  ON public.lesson_progress FOR SELECT TO authenticated
  USING (user_id = auth.uid() OR public.is_teacher_or_admin());

-- 5.5 questions (KHÔNG chứa đáp án)
CREATE POLICY "questions_select"
  ON public.questions FOR SELECT TO authenticated
  USING (
    (is_published = true AND is_archived = false)
    OR public.is_teacher_or_admin()
  );

CREATE POLICY "questions_manage_teacher_admin"
  ON public.questions FOR ALL TO authenticated
  USING (public.is_teacher_or_admin())
  WITH CHECK (public.is_teacher_or_admin());

-- 5.6 question_keys (TUYỆT ĐỐI CHỈ teacher & admin)
CREATE POLICY "question_keys_teacher_admin_only"
  ON public.question_keys FOR ALL TO authenticated
  USING (public.is_teacher_or_admin())
  WITH CHECK (public.is_teacher_or_admin());

-- 5.7 practice_attempts
CREATE POLICY "practice_attempts_select"
  ON public.practice_attempts FOR SELECT TO authenticated
  USING (user_id = auth.uid() OR public.is_teacher_or_admin());

-- 5.8 exams
CREATE POLICY "exams_select"
  ON public.exams FOR SELECT TO authenticated
  USING (
    (is_published = true AND is_archived = false)
    OR public.is_teacher_or_admin()
  );

CREATE POLICY "exams_manage_teacher_admin"
  ON public.exams FOR ALL TO authenticated
  USING (public.is_teacher_or_admin())
  WITH CHECK (public.is_teacher_or_admin());

-- 5.9 exam_questions
CREATE POLICY "exam_questions_select"
  ON public.exam_questions FOR SELECT TO authenticated
  USING (
    public.is_teacher_or_admin()
    OR EXISTS (
      SELECT 1 FROM public.exams e
      WHERE e.id = exam_questions.exam_id
        AND e.is_published = true
        AND e.is_archived = false
    )
  );

CREATE POLICY "exam_questions_manage_teacher_admin"
  ON public.exam_questions FOR ALL TO authenticated
  USING (public.is_teacher_or_admin())
  WITH CHECK (public.is_teacher_or_admin());

-- 5.10 exam_attempts
CREATE POLICY "exam_attempts_select"
  ON public.exam_attempts FOR SELECT TO authenticated
  USING (user_id = auth.uid() OR public.is_teacher_or_admin());

-- 5.11 exam_attempt_answers
CREATE POLICY "exam_attempt_answers_select"
  ON public.exam_attempt_answers FOR SELECT TO authenticated
  USING (
    public.is_teacher_or_admin()
    OR EXISTS (
      SELECT 1 FROM public.exam_attempts ea
      WHERE ea.id = exam_attempt_answers.attempt_id
        AND ea.user_id = auth.uid()
    )
  );

-- 5.12 levels, daily_mission_templates, badges
CREATE POLICY "levels_select" ON public.levels FOR SELECT TO authenticated USING (true);
CREATE POLICY "levels_manage_admin" ON public.levels FOR ALL TO authenticated
  USING (public.is_admin()) WITH CHECK (public.is_admin());

CREATE POLICY "daily_mission_templates_select" ON public.daily_mission_templates FOR SELECT TO authenticated USING (true);
CREATE POLICY "daily_mission_templates_manage_admin" ON public.daily_mission_templates FOR ALL TO authenticated
  USING (public.is_admin()) WITH CHECK (public.is_admin());

CREATE POLICY "badges_select" ON public.badges FOR SELECT TO authenticated USING (true);
CREATE POLICY "badges_manage_admin" ON public.badges FOR ALL TO authenticated
  USING (public.is_admin()) WITH CHECK (public.is_admin());

-- 5.13 xp_logs, user_daily_missions, user_badges
CREATE POLICY "xp_logs_select"
  ON public.xp_logs FOR SELECT TO authenticated
  USING (user_id = auth.uid() OR public.is_teacher_or_admin());

CREATE POLICY "user_daily_missions_select"
  ON public.user_daily_missions FOR SELECT TO authenticated
  USING (user_id = auth.uid() OR public.is_teacher_or_admin());

CREATE POLICY "user_badges_select"
  ON public.user_badges FOR SELECT TO authenticated
  USING (user_id = auth.uid() OR public.is_teacher_or_admin());

-- 5.14 assignments (target_class_name IS NULL = giao toàn khối 12)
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
      )
    )
  );

CREATE POLICY "assignments_manage_teacher_admin"
  ON public.assignments FOR ALL TO authenticated
  USING (public.is_teacher_or_admin())
  WITH CHECK (public.is_teacher_or_admin());

-- 5.15 assignment_submissions
CREATE POLICY "assignment_submissions_select"
  ON public.assignment_submissions FOR SELECT TO authenticated
  USING (student_id = auth.uid() OR public.is_teacher_or_admin());

CREATE POLICY "assignment_submissions_manage_teacher_admin"
  ON public.assignment_submissions FOR ALL TO authenticated
  USING (public.is_teacher_or_admin())
  WITH CHECK (public.is_teacher_or_admin());

-- 5.16 audit_logs (chỉ admin đọc; chỉ RPC/trigger SECURITY DEFINER ghi)
CREATE POLICY "audit_logs_select_admin"
  ON public.audit_logs FOR SELECT TO authenticated
  USING (public.is_admin());

-- ----------------------------------------------------------------------------
-- 6. Triggers bảo vệ nội dung, đề thi & audit xóa nội dung
-- ----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION private.log_content_deletion()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_meta jsonb := '{}'::jsonb;
BEGIN
  IF TG_TABLE_NAME = 'topics' THEN
    v_meta := jsonb_build_object('code', OLD.code, 'title', OLD.title);
  ELSIF TG_TABLE_NAME = 'lessons' THEN
    v_meta := jsonb_build_object('slug', OLD.slug, 'title', OLD.title);
  ELSIF TG_TABLE_NAME = 'exams' THEN
    v_meta := jsonb_build_object('slug', OLD.slug, 'title', OLD.title);
  ELSIF TG_TABLE_NAME = 'questions' THEN
    v_meta := jsonb_build_object('topic_id', OLD.topic_id, 'question_type', OLD.question_type);
  END IF;

  INSERT INTO public.audit_logs (actor_id, action, entity_type, entity_id, metadata)
  VALUES (auth.uid(), TG_TABLE_NAME || '_deleted', TG_TABLE_NAME, OLD.id, v_meta);

  RETURN OLD;
END;
$$;

CREATE TRIGGER trg_topics_audit_delete
  AFTER DELETE ON public.topics
  FOR EACH ROW EXECUTE FUNCTION private.log_content_deletion();

CREATE TRIGGER trg_lessons_audit_delete
  AFTER DELETE ON public.lessons
  FOR EACH ROW EXECUTE FUNCTION private.log_content_deletion();

CREATE TRIGGER trg_questions_audit_delete
  AFTER DELETE ON public.questions
  FOR EACH ROW EXECUTE FUNCTION private.log_content_deletion();

CREATE TRIGGER trg_exams_audit_delete
  AFTER DELETE ON public.exams
  FOR EACH ROW EXECUTE FUNCTION private.log_content_deletion();

-- Chặn xuất bản đề trực tiếp từ client (chỉ được qua RPC publish_exam)
CREATE OR REPLACE FUNCTION private.guard_exam_publish()
RETURNS trigger
LANGUAGE plpgsql
AS $$
BEGIN
  IF current_user IN ('authenticated', 'anon') THEN
    IF TG_OP = 'INSERT' AND NEW.is_published = true THEN
      RAISE EXCEPTION 'Đề thi chỉ được xuất bản thông qua hệ thống kiểm tra cấu trúc (publish_exam).' USING ERRCODE = '42501';
    END IF;
    IF TG_OP = 'UPDATE' AND OLD.is_published = false AND NEW.is_published = true THEN
      RAISE EXCEPTION 'Đề thi chỉ được xuất bản thông qua hệ thống kiểm tra cấu trúc (publish_exam).' USING ERRCODE = '42501';
    END IF;
  END IF;
  RETURN NEW;
END;
$$;

CREATE TRIGGER trg_guard_exam_publish
  BEFORE INSERT OR UPDATE ON public.exams
  FOR EACH ROW EXECUTE FUNCTION private.guard_exam_publish();

-- Khóa chỉnh sửa danh sách câu hỏi khi đề đang xuất bản hoặc đã có lượt làm
CREATE OR REPLACE FUNCTION private.guard_exam_questions()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_exam_id uuid := COALESCE(NEW.exam_id, OLD.exam_id);
  v_is_published boolean;
  v_has_attempts boolean;
BEGIN
  SELECT e.is_published INTO v_is_published
  FROM public.exams e
  WHERE e.id = v_exam_id;

  IF NOT FOUND THEN
    RETURN COALESCE(NEW, OLD);
  END IF;

  IF v_is_published THEN
    RAISE EXCEPTION 'Không thể thay đổi câu hỏi khi đề đang xuất bản. Hãy gỡ xuất bản trước.' USING ERRCODE = '42501';
  END IF;

  SELECT EXISTS (
    SELECT 1 FROM public.exam_attempts ea WHERE ea.exam_id = v_exam_id
  ) INTO v_has_attempts;

  IF v_has_attempts THEN
    RAISE EXCEPTION 'Đề thi đã có học sinh làm bài nên không thể thay đổi danh sách câu hỏi.' USING ERRCODE = '42501';
  END IF;

  RETURN COALESCE(NEW, OLD);
END;
$$;

CREATE TRIGGER trg_guard_exam_questions
  BEFORE INSERT OR UPDATE OR DELETE ON public.exam_questions
  FOR EACH ROW EXECUTE FUNCTION private.guard_exam_questions();

-- ----------------------------------------------------------------------------
-- 7. Supabase Storage Buckets & Policies (avatars, lesson-media)
-- ----------------------------------------------------------------------------
INSERT INTO storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
VALUES
  ('avatars', 'avatars', true, 2097152, ARRAY['image/jpeg', 'image/png', 'image/webp']),
  ('lesson-media', 'lesson-media', true, 5242880, ARRAY['image/jpeg', 'image/png', 'image/webp'])
ON CONFLICT (id) DO UPDATE SET
  public = EXCLUDED.public,
  file_size_limit = EXCLUDED.file_size_limit,
  allowed_mime_types = EXCLUDED.allowed_mime_types;

CREATE POLICY "avatars_public_read"
  ON storage.objects FOR SELECT
  USING (bucket_id = 'avatars');

CREATE POLICY "avatars_owner_write"
  ON storage.objects FOR INSERT TO authenticated
  WITH CHECK (
    bucket_id = 'avatars'
    AND (storage.foldername(name))[1] = auth.uid()::text
  );

CREATE POLICY "avatars_owner_update"
  ON storage.objects FOR UPDATE TO authenticated
  USING (
    bucket_id = 'avatars'
    AND (storage.foldername(name))[1] = auth.uid()::text
  );

CREATE POLICY "avatars_owner_delete"
  ON storage.objects FOR DELETE TO authenticated
  USING (
    bucket_id = 'avatars'
    AND (storage.foldername(name))[1] = auth.uid()::text
  );

CREATE POLICY "lesson_media_public_read"
  ON storage.objects FOR SELECT
  USING (bucket_id = 'lesson-media');

CREATE POLICY "lesson_media_teacher_admin_write"
  ON storage.objects FOR INSERT TO authenticated
  WITH CHECK (bucket_id = 'lesson-media' AND public.is_teacher_or_admin());

CREATE POLICY "lesson_media_teacher_admin_update"
  ON storage.objects FOR UPDATE TO authenticated
  USING (bucket_id = 'lesson-media' AND public.is_teacher_or_admin());

CREATE POLICY "lesson_media_teacher_admin_delete"
  ON storage.objects FOR DELETE TO authenticated
  USING (bucket_id = 'lesson-media' AND public.is_teacher_or_admin());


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


-- ============================================================================
-- supabase/seed.sql
-- Dữ liệu khởi tạo chuẩn (levels, badges, daily_mission_templates, topics GDPT 2018)
-- KHÔNG seed tài khoản người dùng ở đây (xem DATABASE_SCHEMA.md mục 9.5)
-- ============================================================================

-- 1. 20 mốc cấp độ (levels)
INSERT INTO public.levels (level, title, min_xp, badge_icon) VALUES
  (1,  'Khởi động Bit',         0,     'sparkles'),
  (2,  'Tân binh Byte',         100,   'zap'),
  (3,  'Người mở khóa Logic',   250,   'cpu'),
  (4,  'Khám phá Internet',     450,   'globe'),
  (5,  'Chiến binh HTML',       700,   'code'),
  (6,  'Nghệ nhân CSS',         1000,  'palette'),
  (7,  'Kỹ sư Mạng tập sự',     1400,  'network'),
  (8,  'Người gác cổng Số',     1900,  'shield'),
  (9,  'Nhà phân tích Dữ liệu', 2500,  'database'),
  (10, 'Chuyên gia Thuật toán', 3200,  'binary'),
  (11, 'Kỹ sư Trí tuệ nhân tạo',4000,  'brain'),
  (12, 'Bậc thầy Đúng/Sai',     5000,  'check-circle'),
  (13, 'Cao thủ Luyện đề',      6200,  'file-check'),
  (14, 'Ngọn lửa Kiên trì',     7600,  'flame'),
  (15, 'Chinh phục 8+',         9200,  'award'),
  (16, 'Chinh phục 9+',         11200, 'medal'),
  (17, 'Ngôi sao Tin học 12',   13500, 'star'),
  (18, 'Kiện tướng Trần Phú',   16500, 'trophy'),
  (19, 'Á khoa Kỳ thi',         20500, 'crown'),
  (20, 'Thủ khoa Trần Phú',     25000, 'crown')
ON CONFLICT (level) DO UPDATE SET
  title = EXCLUDED.title,
  min_xp = EXCLUDED.min_xp,
  badge_icon = EXCLUDED.badge_icon;

-- 2. Danh mục huy hiệu (badges)
INSERT INTO public.badges (code, name, description, icon, rule_type, rule_threshold, xp_bonus) VALUES
  ('FIRST_LESSON',     'Bước chân đầu tiên',  'Hoàn thành bài học lý thuyết đầu tiên.',          'book-open',   'lessons_completed', 1,   30),
  ('FIVE_LESSONS',     'Học giả Tin học',     'Hoàn thành 5 bài học lý thuyết.',                 'graduation-cap','lessons_completed', 5, 60),
  ('STREAK_7',         'Ngọn lửa 7 ngày',     'Duy trì chuỗi học tập liên tiếp 7 ngày.',         'flame',       'streak_days',       7,   80),
  ('STREAK_30',        'Bền bỉ 30 ngày',      'Duy trì chuỗi học tập liên tiếp 30 ngày.',        'flame',       'streak_days',       30,  200),
  ('PRACTICE_20',      'Khởi động Luyện tập', 'Trả lời đúng 20 câu hỏi luyện tập.',              'target',      'practice_correct',  20,  50),
  ('PRACTICE_100',     'Chiến binh Luyện tập','Trả lời đúng 100 câu hỏi luyện tập.',             'swords',      'practice_correct',  100, 150),
  ('FIRST_EXAM',       'Chạm ngõ Phòng thi',  'Hoàn thành đề thi thử đầu tiên.',                 'clipboard-check','exams_submitted', 1,   60),
  ('EXAM_SCORE_9',     'Chinh phục 9+',       'Đạt từ 9.0 điểm trở lên ở lượt làm đầu tiên.',    'trophy',      'exam_score_9',      9,   200)
ON CONFLICT (code) DO UPDATE SET
  name = EXCLUDED.name,
  description = EXCLUDED.description,
  icon = EXCLUDED.icon,
  rule_type = EXCLUDED.rule_type,
  rule_threshold = EXCLUDED.rule_threshold,
  xp_bonus = EXCLUDED.xp_bonus;

-- 3. Mẫu nhiệm vụ hằng ngày (daily_mission_templates)
INSERT INTO public.daily_mission_templates (code, title, description, action_type, target_count, xp_reward, is_active) VALUES
  ('READ_1_LESSON',     'Hoàn thành 1 bài lý thuyết',     'Đọc xong và vượt qua kiểm tra nhanh 1 bài học hôm nay.', 'complete_lesson',         1,   30, true),
  ('SOLVE_10_PRACTICE', 'Trả lời đúng 10 câu luyện tập',  'Rèn luyện kỹ năng với 10 câu đúng theo chủ đề.',         'answer_practice_correct', 10,  40, true),
  ('FINISH_1_EXAM',     'Hoàn thành 1 đề thi thử',        'Nộp hoàn chỉnh 1 đề thi thử hoặc đề kiểm tra.',          'submit_exam',             1,   50, true),
  ('EARN_100_XP',       'Tích lũy 100 XP trong ngày',     'Đạt tổng cộng 100 điểm kinh nghiệm hôm nay.',            'earn_xp',                 100, 30, true)
ON CONFLICT (code) DO UPDATE SET
  title = EXCLUDED.title,
  description = EXCLUDED.description,
  action_type = EXCLUDED.action_type,
  target_count = EXCLUDED.target_count,
  xp_reward = EXCLUDED.xp_reward,
  is_active = EXCLUDED.is_active;

-- 4. Danh mục chủ đề chuẩn Tin học 12 GDPT 2018 (topics)
INSERT INTO public.topics (code, title, slug, description, track, icon, order_index, is_published) VALUES
  ('A',     'Máy tính và xã hội tri thức (Trí tuệ nhân tạo)',           'chu-de-a-tri-tue-nhan-tao',         'Giới thiệu Trí tuệ nhân tạo (AI), ứng dụng và cảnh báo an toàn trong xã hội tri thức.', 'common', 'brain',      1, true),
  ('B',     'Mạng máy tính và Internet',                                 'chu-de-b-mang-may-tinh-internet',   'Thiết bị mạng, giao thức mạng, thực hành kết nối và chia sẻ tài nguyên mạng.',          'common', 'network',    2, true),
  ('D',     'Đạo đức, pháp luật và văn hóa trong môi trường số',        'chu-de-d-dao-duc-moi-truong-so',    'Giữ gìn tính nhân văn, giao tiếp lịch sự và tuân thủ pháp luật trên không gian mạng.',  'common', 'shield',     3, true),
  ('F',     'Giải quyết vấn đề với sự trợ giúp của máy tính (HTML & CSS)','chu-de-f-html-css',                 'Tạo trang web bằng HTML, định dạng bố cục và giao diện bằng CSS chuẩn GDPT 2018.',       'common', 'code',       4, true),
  ('G',     'Hướng nghiệp với Tin học',                                  'chu-de-g-huong-nghiep-tin-hoc',     'Nhóm nghề dịch vụ và quản trị trong ngành Công nghệ thông tin.',                         'common', 'briefcase',  5, true),
  ('CS-1',  'Định hướng Khoa học máy tính (Mạng nâng cao, Mô phỏng & AI)','chu-de-cs-khoa-hoc-may-tinh',       'Cấu trúc dữ liệu, mạng nâng cao, mô phỏng và học máy/khoa học dữ liệu cơ bản.',         'cs',     'cpu',        6, true),
  ('ICT-1', 'Định hướng Tin học ứng dụng (Thiết bị số & Web nâng cao)', 'chu-de-ict-tin-hoc-ung-dung',       'Thực hành kết nối thiết bị số, bảo trì máy tính và tạo trang web bằng phần mềm.',       'ict',    'monitor',    7, true)
ON CONFLICT (code) DO UPDATE SET
  title = EXCLUDED.title,
  description = EXCLUDED.description,
  track = EXCLUDED.track,
  icon = EXCLUDED.icon,
  order_index = EXCLUDED.order_index,
  is_published = EXCLUDED.is_published;
