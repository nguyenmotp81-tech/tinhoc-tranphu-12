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
-- 0008_theory_library_enhancements.sql
-- Giai đoạn 2: Thư viện lý thuyết — đánh dấu trọng tâm, tệp đính kèm,
-- thời gian học bài, ghi chú cá nhân (RLS đầy đủ) & mở rộng Storage lesson-media
-- ============================================================================

-- 1. Bổ sung cột đánh dấu kiến thức trọng tâm & tệp đính kèm cho bảng lessons
ALTER TABLE public.lessons
  ADD COLUMN IF NOT EXISTS is_key_lesson boolean NOT NULL DEFAULT false,
  ADD COLUMN IF NOT EXISTS attachments jsonb NOT NULL DEFAULT '[]'::jsonb;

-- 2. Bổ sung cột thời gian học bài (giây) cho lesson_progress
ALTER TABLE public.lesson_progress
  ADD COLUMN IF NOT EXISTS study_seconds integer NOT NULL DEFAULT 0 CHECK (study_seconds >= 0);

-- 3. Bảng ghi chú cá nhân của từng học sinh theo bài học (lesson_notes)
CREATE TABLE IF NOT EXISTS public.lesson_notes (
  id         uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id    uuid NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  lesson_id  uuid NOT NULL REFERENCES public.lessons(id) ON DELETE CASCADE,
  content    text NOT NULL DEFAULT '' CHECK (length(content) <= 10000),
  updated_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (user_id, lesson_id)
);

CREATE INDEX IF NOT EXISTS idx_lesson_notes_user_lesson
  ON public.lesson_notes(user_id, lesson_id);

DROP TRIGGER IF EXISTS trg_lesson_notes_updated_at ON public.lesson_notes;
CREATE TRIGGER trg_lesson_notes_updated_at
  BEFORE UPDATE ON public.lesson_notes
  FOR EACH ROW EXECUTE FUNCTION private.set_updated_at();

-- Bật RLS & quyền GRANT chặt chẽ (ghi chú cá nhân chỉ chủ sở hữu đọc/ghi)
ALTER TABLE public.lesson_notes ENABLE ROW LEVEL SECURITY;

REVOKE ALL ON public.lesson_notes FROM anon;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.lesson_notes TO authenticated;

DROP POLICY IF EXISTS "lesson_notes_select_own" ON public.lesson_notes;
CREATE POLICY "lesson_notes_select_own"
  ON public.lesson_notes FOR SELECT TO authenticated
  USING (user_id = auth.uid());

DROP POLICY IF EXISTS "lesson_notes_insert_own" ON public.lesson_notes;
CREATE POLICY "lesson_notes_insert_own"
  ON public.lesson_notes FOR INSERT TO authenticated
  WITH CHECK (user_id = auth.uid());

DROP POLICY IF EXISTS "lesson_notes_update_own" ON public.lesson_notes;
CREATE POLICY "lesson_notes_update_own"
  ON public.lesson_notes FOR UPDATE TO authenticated
  USING (user_id = auth.uid())
  WITH CHECK (user_id = auth.uid());

DROP POLICY IF EXISTS "lesson_notes_delete_own" ON public.lesson_notes;
CREATE POLICY "lesson_notes_delete_own"
  ON public.lesson_notes FOR DELETE TO authenticated
  USING (user_id = auth.uid());

-- 4. RPC ghi nhận thời gian học lý thuyết (chỉ tăng study_seconds hợp lệ, chống gian lận)
CREATE OR REPLACE FUNCTION public.record_lesson_study_time(
  p_lesson_id uuid,
  p_delta_seconds integer
)
RETURNS integer
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_uid uuid := auth.uid();
  v_delta integer := LEAST(300, GREATEST(0, COALESCE(p_delta_seconds, 0)));
  v_total integer;
BEGIN
  PERFORM private.assert_can_use();

  IF v_delta <= 0 THEN
    SELECT COALESCE(lp.study_seconds, 0) INTO v_total
    FROM public.lesson_progress lp
    WHERE lp.user_id = v_uid AND lp.lesson_id = p_lesson_id;
    RETURN COALESCE(v_total, 0);
  END IF;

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

  INSERT INTO public.lesson_progress (user_id, lesson_id, status, study_seconds, last_viewed_at)
  VALUES (v_uid, p_lesson_id, 'in_progress', v_delta, now())
  ON CONFLICT (user_id, lesson_id)
  DO UPDATE SET
    study_seconds = public.lesson_progress.study_seconds + v_delta,
    last_viewed_at = now()
  RETURNING study_seconds INTO v_total;

  RETURN v_total;
END;
$$;

REVOKE EXECUTE ON FUNCTION public.record_lesson_study_time(uuid, integer) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.record_lesson_study_time(uuid, integer) TO authenticated;

-- 5. Mở rộng bucket lesson-media cho phép giáo viên tải ảnh + tài liệu PDF/DOCX (tối đa 15MB)
UPDATE storage.buckets
SET
  file_size_limit = 15728800,
  allowed_mime_types = ARRAY[
    'image/jpeg',
    'image/png',
    'image/webp',
    'image/svg+xml',
    'application/pdf',
    'application/vnd.openxmlformats-officedocument.wordprocessingml.document'
  ]
WHERE id = 'lesson-media';

-- ============================================================================
-- 0009_seed_gdpt2018_theory_library.sql
-- Danh mục 11 chủ đề chuẩn CT GDPT 2018 (Phân tách Chung / ICT / CS)
-- kèm các bài học chuyên sâu 10 mục (HTML, CSS, Python, SQL, AI, Mạng)
-- và bộ câu hỏi tự kiểm tra cuối bài (MCQ + Đúng/Sai 4 ý)
-- ============================================================================

-- 1. Cập nhật / bổ sung danh mục 11 chủ đề chuẩn CT GDPT 2018
INSERT INTO public.topics (code, title, slug, description, track, icon, order_index, is_published) VALUES
  ('A',     'Máy tính và xã hội tri thức: Trí tuệ nhân tạo (AI)',       'chu-de-a-tri-tue-nhan-tao',         'Khái niệm AI, đặc trưng, phân loại AI hẹp/AI tổng quát, ứng dụng điển hình và cảnh báo rủi ro (CT Tin học 12 - Chủ đề A).', 'common', 'brain',      1, true),
  ('B',     'Mạng máy tính và Internet: Thiết bị & Giao thức mạng',     'chu-de-b-mang-may-tinh-internet',   'Thiết bị mạng (Hub, Switch, Router, Modem, WAP), giao thức TCP/IP, địa chỉ IP và chia sẻ tài nguyên mạng (CT Tin học 12 - Chủ đề B).', 'common', 'network', 2, true),
  ('D',     'Đạo đức, pháp luật và văn hóa trong môi trường số',        'chu-de-d-dao-duc-moi-truong-so',    'Giao tiếp nhân văn trong không gian mạng, bảo vệ dữ liệu cá nhân, bản quyền số và phòng tránh rủi ro trực tuyến (CT Tin học 12 - Chủ đề D).', 'common', 'shield', 3, true),
  ('F',     'Tạo trang Web với HTML và CSS',                            'chu-de-f-html-css',                 'Cấu trúc văn bản HTML, liên kết, danh sách, bảng, biểu mẫu và định dạng giao diện, bố cục bằng CSS (CT Tin học 12 - Chủ đề F).', 'common', 'code', 4, true),
  ('CSDL',  'Hệ Cơ sở dữ liệu quan hệ và Ngôn ngữ SQL',                 'chu-de-csdl-quan-he-sql',           'Mô hình CSDL quan hệ, khóa chính, khóa ngoài, toàn vẹn tham chiếu và các câu lệnh truy vấn SQL cơ bản (CT Tin học 11 - Chủ đề F).', 'common', 'database', 5, true),
  ('LT',    'Lập trình cơ bản với Python',                              'chu-de-lt-lap-trinh-python',        'Biến, kiểu dữ liệu, cấu trúc rẽ nhánh, vòng lặp, danh sách, xâu kí tự và hàm trong Python (CT Tin học 10 - Chủ đề F).', 'common', 'terminal', 6, true),
  ('G',     'Hướng nghiệp với Tin học: Nhóm nghề dịch vụ & quản trị',   'chu-de-g-huong-nghiep-tin-hoc',     'Nhóm nghề dịch vụ (sửa chữa, bảo trì máy tính) và nhóm nghề quản trị trong ngành CNTT, yêu cầu năng lực và đào tạo (CT Tin học 12 - Chủ đề G).', 'common', 'briefcase', 7, true),
  ('ICT-1', 'Định hướng ICT: Tạo, khai thác CSDL & Kết nối thiết bị số','chu-de-ict-csdl-thiet-bi-so',       'Nội dung chuyên sâu nhánh Tin học ứng dụng: thực hành tạo bảng, liên kết khóa, truy vấn CSDL quản lí và kết nối thiết bị số.', 'ict', 'monitor', 8, true),
  ('ICT-2', 'Định hướng ICT: Phần mềm tạo trang Web & Khai thác dữ liệu','chu-de-ict-tao-web-du-lieu',       'Nội dung chuyên sâu nhánh Tin học ứng dụng: xây dựng trang web bằng phần mềm tạo web và tổ chức, khai thác dữ liệu thực tế.', 'ict', 'layout', 9, true),
  ('CS-1',  'Định hướng CS: Học máy, Khoa học dữ liệu & Mô phỏng',      'chu-de-cs-hoc-may-khdl',            'Nội dung chuyên sâu nhánh Khoa học máy tính: giới thiệu Học máy (có giám sát/không giám sát), Khoa học dữ liệu và phần mềm mô phỏng.', 'cs', 'cpu', 10, true),
  ('CS-2',  'Định hướng CS: Kĩ thuật lập trình, CTDL & Thuật toán',     'chu-de-cs-thuat-toan-ctdl',         'Nội dung chuyên sâu nhánh Khoa học máy tính: thiết kế mô-đun, cấu trúc dữ liệu (mảng, danh sách liên kết, ngăn xếp, hàng đợi), tìm kiếm, sắp xếp và đệ quy.', 'cs', 'binary', 11, true)
ON CONFLICT (code) DO UPDATE SET
  title = EXCLUDED.title,
  description = EXCLUDED.description,
  track = EXCLUDED.track,
  icon = EXCLUDED.icon,
  order_index = EXCLUDED.order_index,
  is_published = EXCLUDED.is_published;

-- 2. Chèn các bài học chuyên sâu 10 mục & bộ câu hỏi tự kiểm tra (idempotent)
DO $$
DECLARE
  v_topic_a     uuid;
  v_topic_b     uuid;
  v_topic_d     uuid;
  v_topic_f     uuid;
  v_topic_csdl  uuid;
  v_topic_lt    uuid;
  v_topic_g     uuid;
  v_topic_ict1  uuid;
  v_topic_ict2  uuid;
  v_topic_cs1   uuid;
  v_topic_cs2   uuid;

  v_lesson_id   uuid;
  v_q_id        uuid;
BEGIN
  SELECT id INTO v_topic_a    FROM public.topics WHERE code = 'A';
  SELECT id INTO v_topic_b    FROM public.topics WHERE code = 'B';
  SELECT id INTO v_topic_d    FROM public.topics WHERE code = 'D';
  SELECT id INTO v_topic_f    FROM public.topics WHERE code = 'F';
  SELECT id INTO v_topic_csdl FROM public.topics WHERE code = 'CSDL';
  SELECT id INTO v_topic_lt   FROM public.topics WHERE code = 'LT';
  SELECT id INTO v_topic_g    FROM public.topics WHERE code = 'G';
  SELECT id INTO v_topic_ict1 FROM public.topics WHERE code = 'ICT-1';
  SELECT id INTO v_topic_ict2 FROM public.topics WHERE code = 'ICT-2';
  SELECT id INTO v_topic_cs1  FROM public.topics WHERE code = 'CS-1';
  SELECT id INTO v_topic_cs2  FROM public.topics WHERE code = 'CS-2';

  -- ==========================================================================
  -- BÀI 1 (Chủ đề A - Phần chung): Trí tuệ nhân tạo (AI)
  -- ==========================================================================
  INSERT INTO public.lessons (topic_id, title, slug, summary, content_md, estimated_minutes, xp_reward, order_index, is_published, is_key_lesson)
  VALUES (
    v_topic_a,
    'Bài 1. Giới thiệu Trí tuệ nhân tạo (AI), phân loại và cảnh báo ứng dụng',
    'bai-1-gioi-thieu-tri-tue-nhan-tao-ai',
    'Hiểu đúng bản chất Trí tuệ nhân tạo, 5 đặc trưng cốt lõi của hệ thống AI, phân biệt AI hẹp và AI tổng quát cùng các nguy cơ khi ứng dụng AI.',
    $MD$## 1. Mục tiêu bài học
- Giải thích được sơ lược khái niệm **Trí tuệ nhân tạo (AI – Artificial Intelligence)** và nêu được các khả năng đặc trưng của AI.
- Phân biệt được **AI hẹp (ANI)** và **AI tổng quát (AGI)** qua các ví dụ cụ thể.
- Nêu được một số ứng dụng điển hình của AI trong học tập, y tế, giao thông, sản xuất và chỉ ra được những cảnh báo về quyền riêng tư, đạo đức, việc làm.

## 2. Kiến thức trọng tâm
> **Trí tuệ nhân tạo (AI)** là khả năng của máy tính thực hiện các công việc mang tính trí tuệ của con người như: **học** từ dữ liệu, **suy luận**, **nhận thức** môi trường, **hiểu ngôn ngữ tự nhiên** và **giải quyết vấn đề**.

## 3. Nội dung lý thuyết chi tiết
### 3.1. Các đặc trưng cơ bản của Trí tuệ nhân tạo
Một hệ thống được coi là có ứng dụng AI thường thể hiện một hoặc nhiều khả năng sau:
1. **Khả năng học (Learning):** Thu thập tri thức từ dữ liệu lịch sử để tự điều chỉnh và cải thiện hiệu quả (ví dụ: bộ lọc thư rác ngày càng chính xác hơn khi có nhiều mẫu thư).
2. **Khả năng suy luận (Reasoning):** Vận dụng quy tắc logic và tri thức đã có để rút ra kết luận mới (ví dụ: hệ chuyên gia hỗ trợ chẩn đoán bệnh dựa trên triệu chứng).
3. **Khả năng nhận thức (Perception):** Cảm nhận môi trường xung quanh thông qua cảm biến, camera, micro để nhận dạng hình ảnh, khuôn mặt, giọng nói.
4. **Khả năng hiểu ngôn ngữ tự nhiên (NLP):** Đọc hiểu, dịch thuật, tóm tắt văn bản và hội thoại với con người.
5. **Khả năng giải quyết vấn đề:** Tìm đường đi tối ưu, lập kế hoạch, chơi cờ hoặc điều khiển xe tự hành.

### 3.2. Phân loại Trí tuệ nhân tạo theo phạm vi năng lực
| Tiêu chí | AI hẹp (ANI – Artificial Narrow Intelligence) | AI tổng quát (AGI – Artificial General Intelligence) |
| :--- | :--- | :--- |
| **Phạm vi** | Thiết kế để giải quyết **một nhiệm vụ cụ thể**. | Tự học và giải quyết **nhiều nhiệm vụ đa dạng** như con người. |
| **Thực trạng hiện nay** | Đã phát triển rất mạnh và ứng dụng rộng rãi. | **Vẫn là mục tiêu nghiên cứu**, chưa hoàn thiện trong thực tế. |
| **Ví dụ** | Nhận dạng khuôn mặt, dịch máy, trợ lí ảo, hệ thống gợi ý video. | Robot tự thích nghi mọi tình huống mới chưa từng lập trình trước. |

### 3.3. Cảnh báo và rủi ro khi phát triển AI
- **Áp lực thất nghiệp:** Tự động hóa thay thế một số công việc lặp đi lặp lại.
- **Ảnh hưởng quyền riêng tư & bảo mật:** Thu thập dữ liệu cá nhân diện rộng, nguy cơ bị lạm dụng để tạo giả mạo giọng nói/hình ảnh (**Deepfake**).
- **Thiếu minh bạch và thiên lệch dữ liệu (Bias):** Nếu dữ liệu huấn luyện bị thiên lệch, AI có thể đưa ra quyết định thiếu công bằng.
- **An toàn và trách nhiệm pháp lí:** Khi xe tự lái gây tai nạn hoặc hệ thống y tế gợi ý sai, việc xác định trách nhiệm cần khung pháp lí rõ ràng.

## 4. Khái niệm và thuật ngữ cần nhớ
- **AI (Artificial Intelligence):** Trí tuệ nhân tạo.
- **ANI (AI hẹp / AI yếu):** Hệ thống AI chuyên biệt cho từng bài toán đơn lẻ.
- **AGI (AI tổng quát / AI mạnh):** Mục tiêu nghiên cứu hướng tới AI có trí tuệ linh hoạt tương đương con người.
- **Deepfake:** Công nghệ dùng AI tổng hợp hình ảnh, âm thanh, video giả mạo giống thật.

## 5. Ví dụ minh họa
- **Hệ thống nhận dạng chữ viết tay / biển số xe tại bãi giữ xe thông minh:** Sử dụng khả năng *nhận thức thị giác máy tính* để đọc biển số tự động.
- **Mô hình ngôn ngữ lớn (như ChatGPT, Gemini):** Sử dụng khả năng *hiểu và sinh ngôn ngữ tự nhiên* để hỗ trợ tóm tắt tài liệu, giải thích mã nguồn.
- **MYCIN (hệ chuyên gia y học lịch sử):** Minh họa khả năng *suy luận* dựa trên tập luật chẩn đoán nhiễm khuẩn.

## 6. Hình ảnh và sơ đồ trực quan
```text
Dữ liệu đầu vào (Ảnh / Văn bản / Cảm biến)
        │
        ▼
[ Huấn luyện mô hình AI (Học từ dữ liệu) ]
        │
        ▼
[ Suy luận & Dự đoán ] ──► Ứng dụng (Y tế, Giáo dục, Giao thông, Tài chính)
        │
        ▼
Kiểm chứng bởi con người (Đảm bảo đạo đức, chính xác, an toàn)
```

## 7. Tình huống thực tế
Một học sinh dùng công cụ AI tạo sinh để viết báo cáo tìm hiểu lịch sử ngành Tin học nhưng **không kiểm chứng lại thông tin**. Kết quả là bài viết xuất hiện một số mốc năm không chính xác (hiện tượng *ảo giác thông tin* của AI). Bài học rút ra: AI là công cụ hỗ trợ tư duy, **con người luôn phải kiểm chứng nguồn dữ liệu chính thống**.

## 8. Lỗi học sinh thường gặp
- **Nhầm lẫn 1:** Cho rằng mọi máy móc tự động (như máy giặt chạy theo hẹn giờ cố định) đều là AI. **Khắc phục:** Máy chỉ chạy theo quy trình cứng không có khả năng học/suy luận/thích nghi không phải là AI.
- **Nhầm lẫn 2:** Cho rằng ChatGPT hay xe tự lái hiện nay đã là **AGI (AI tổng quát)**. **Khắc phục:** Các hệ thống thương mại hiện tại vẫn thuộc nhóm **AI hẹp (ANI)** dù phạm vi xử lí ngôn ngữ rất rộng.

## 9. Nội dung cần ghi nhớ
1. 5 đặc trưng tiêu biểu của AI: **Học, Suy luận, Nhận thức, Hiểu ngôn ngữ, Giải quyết vấn đề**.
2. Phân biệt rõ **AI hẹp (đang phổ biến)** và **AI tổng quát (mục tiêu tương lai)**.
3. Sử dụng AI có trách nhiệm: tôn trọng quyền riêng tư, kiểm chứng thông tin, cảnh giác với Deepfake.

## 10. Hướng dẫn tự kiểm tra
Em hãy làm 3 câu hỏi tự kiểm tra ngay bên dưới (đạt từ **80%** trở lên) để hoàn thành bài học.$MD$,
    20, 30, 1, true, true
  )
  ON CONFLICT (slug) DO UPDATE SET
    title = EXCLUDED.title,
    summary = EXCLUDED.summary,
    content_md = EXCLUDED.content_md,
    is_key_lesson = EXCLUDED.is_key_lesson,
    is_published = EXCLUDED.is_published
  RETURNING id INTO v_lesson_id;

  IF NOT EXISTS (SELECT 1 FROM public.questions WHERE lesson_id = v_lesson_id AND is_lesson_check = true) THEN
    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_topic_a, v_lesson_id, 'mcq', 'biet', 'common',
      'Phát biểu nào sau đây mô tả **đúng nhất** về Trí tuệ nhân tạo hẹp (ANI)?',
      '[{"key":"A","text":"Hệ thống được thiết kế để thực hiện tốt một nhiệm vụ cụ thể như nhận dạng khuôn mặt hoặc dịch ngôn ngữ."},{"key":"B","text":"Hệ thống có ý thức và cảm xúc giống hệt con người trong mọi lĩnh vực."},{"key":"C","text":"Mọi thiết bị điện tử có gắn công tắc hẹn giờ tự động."},{"key":"D","text":"Hệ thống chỉ hoạt động được khi không có bất kì dữ liệu huấn luyện nào."}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"A"}'::jsonb, 'AI hẹp (ANI) tập trung giải quyết hiệu quả từng nhiệm vụ cụ thể (nhận dạng ảnh, dịch máy, lọc thư rác...).');

    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_topic_a, v_lesson_id, 'mcq', 'hieu', 'common',
      'Tình huống nào sau đây thể hiện rõ nhất **khả năng nhận thức** của hệ thống AI?',
      '[{"key":"A","text":"Camera giao thông tự động phát hiện và đọc biển số xe vi phạm trong điều kiện ánh sáng thay đổi."},{"key":"B","text":"Đồng hồ báo thức đổ chuông đúng 6 giờ sáng mỗi ngày theo lịch đã cài."},{"key":"C","text":"Máy tính cầm tay tính kết quả phép nhân hai số nguyên."},{"key":"D","text":"Phần mềm soạn thảo lưu tệp văn bản vào ổ đĩa cứng."}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"A"}'::jsonb, 'Nhận thức (Perception) là khả năng cảm nhận môi trường qua cảm biến/camera để nhận dạng hình ảnh, vật thể hoặc giọng nói.');

    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_topic_a, v_lesson_id, 'true_false_group', 'hieu', 'common',
      'Một trường THPT triển khai trợ lí ảo AI hỗ trợ học sinh giải đáp thắc mắc về quy chế thi và ôn tập môn Tin học. Xét các nhận định sau:',
      '[{"key":"a","text":"Trợ lí ảo này vận dụng khả năng xử lí ngôn ngữ tự nhiên (NLP) để hiểu câu hỏi của học sinh."},{"key":"b","text":"Hệ thống trợ lí ảo trên đã đạt trình độ AI tổng quát (AGI) vì có thể trả lời câu hỏi tiếng Việt."},{"key":"c","text":"Học sinh vẫn cần đối chiếu câu trả lời của AI với văn bản quy chế chính thức của Bộ GD&ĐT."},{"key":"d","text":"Nếu dữ liệu đầu vào cung cấp cho AI bị lỗi thời, câu trả lời sinh ra có thể sai lệch."}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"a":true,"b":false,"c":true,"d":true}'::jsonb, '- **a) Đúng:** Giao tiếp bằng văn bản/giọng nói là ứng dụng của NLP.\n- **b) Sai:** Trợ lí ảo vẫn là AI hẹp (ANI), chưa phải AGI.\n- **c) Đúng:** Luôn cần kiểm chứng thông tin do AI sinh ra.\n- **d) Đúng:** Chất lượng đầu ra của AI phụ thuộc chặt chẽ vào dữ liệu huấn luyện/dữ liệu nguồn.');
  END IF;

  -- ==========================================================================
  -- BÀI 2 (Chủ đề B - Phần chung): Mạng máy tính & Giao thức TCP/IP
  -- ==========================================================================
  INSERT INTO public.lessons (topic_id, title, slug, summary, content_md, estimated_minutes, xp_reward, order_index, is_published, is_key_lesson)
  VALUES (
    v_topic_b,
    'Bài 1. Thiết bị mạng thông dụng và giao thức truyền thông TCP/IP',
    'bai-1-thiet-bi-mang-va-giao-thuc-tcp-ip',
    'Phân biệt chức năng của Hub, Switch, Router, Modem, Access Point; nắm vững địa chỉ IP, MAC và cơ chế truyền tin tin cậy của bộ giao thức TCP/IP.',
    $MD$## 1. Mục tiêu bài học
- Trình bày được chức năng chính của các thiết bị mạng thông dụng: **Hub, Switch, Wireless Access Point (WAP), Router, Modem**.
- Giải thích được vai trò của **giao thức mạng**, đặc biệt là bộ giao thức **TCP/IP**, địa chỉ **IP** và địa chỉ **MAC**.
- Vận dụng lựa chọn thiết bị phù hợp khi kết nối mạng LAN trong phòng máy hoặc gia đình.

## 2. Kiến thức trọng tâm
> Trong mạng LAN, **Switch** chuyển tiếp dữ liệu dựa vào **địa chỉ MAC** tới đúng cổng đích; còn khi kết nối nhiều mạng khác nhau và ra Internet, **Router** định tuyến gói tin dựa vào **địa chỉ IP**.

## 3. Nội dung lý thuyết chi tiết
### 3.1. So sánh các thiết bị mạng thông dụng
| Thiết bị | Chức năng chính | Phạm vi hoạt động tiêu biểu |
| :--- | :--- | :--- |
| **Hub** | Nhận tín hiệu ở 1 cổng và phát quảng bá ra **tất cả** cổng còn lại (dễ gây xung đột tín hiệu). | Mạng LAN nhỏ (hiện ít dùng). |
| **Switch (Bộ chuyển mạch)** | Lưu bảng **địa chỉ MAC**, chỉ chuyển khung dữ liệu tới **đúng cổng thiết bị đích**, giảm xung đột. | Kết nối các máy tính trong mạng **LAN** (phòng máy trường học). |
| **Access Point (WAP)** | Mở rộng kết nối không dây (Wi-Fi) cho các thiết bị di động vào mạng LAN có dây. | Lớp học, văn phòng, gia đình. |
| **Router (Bộ định tuyến)** | Kết nối các mạng khác nhau, tìm đường đi tối ưu cho gói tin dựa trên **địa chỉ IP**. | Kết nối mạng LAN với Internet hoặc liên kết nhiều LAN. |
| **Modem** | Điều chế và giải điều chế tín hiệu (chuyển đổi giữa tín hiệu số của máy tính và tín hiệu truyền trên đường truyền vật lí của nhà mạng). | Đầu nối đường truyền từ nhà cung cấp dịch vụ Internet (ISP). |

### 3.2. Bộ giao thức TCP/IP và địa chỉ mạng
- **Giao thức mạng (Protocol):** Tập hợp các quy tắc quy định cách thức trao đổi dữ liệu giữa các thiết bị trong mạng.
- **Giao thức IP (Internet Protocol):** Quy định cách đánh **địa chỉ IP** cho thiết bị và dẫn đường gói tin từ mạng nguồn tới mạng đích.
  - **IPv4:** Dài **32 bit**, thường viết thành 4 số thập phân phân cách bởi dấu chấm (mỗi số từ `0` đến `255`), ví dụ `192.168.1.10`.
  - **IPv6:** Dài **128 bit**, mở rộng không gian địa chỉ cho hàng tỉ thiết bị IoT.
- **Giao thức TCP (Transmission Control Protocol):** Đảm bảo truyền dữ liệu **tin cậy** giữa hai đầu cuối bằng cách chia nhỏ dữ liệu thành các gói tin có đánh số thứ tự, kiểm tra lỗi và yêu cầu truyền lại nếu thất lạc.
- **Địa chỉ MAC:** Địa chỉ vật lí dài 48 bit gắn cố định trên card mạng (NIC) từ nhà sản xuất, dùng để phân biệt thiết bị trong cùng mạng LAN.

## 4. Khái niệm và thuật ngữ cần nhớ
- **LAN (Local Area Network):** Mạng cục bộ trong phạm vi hẹp (phòng học, tòa nhà).
- **IP (Internet Protocol):** Giao thức định địa chỉ và định tuyến gói tin trên liên mạng.
- **TCP (Transmission Control Protocol):** Giao thức kiểm soát truyền tải đảm bảo dữ liệu đến đủ và đúng thứ tự.
- **DNS (Domain Name System):** Hệ thống phân giải tên miền thân thiện (vd: `thpttranphu.edu.vn`) sang địa chỉ IP tương ứng.

## 5. Ví dụ minh họa
**Kịch bản:** Phòng thực hành Tin học có 30 máy tính để bàn cần kết nối với nhau thành mạng nội bộ để chia sẻ tệp bài tập và cùng truy cập Internet qua đường truyền cáp quang của nhà mạng.
- **Thiết bị cần dùng:**
  1. **Modem quang (ONT)** nhận đường truyền từ ISP.
  2. **Router** cấp địa chỉ IP nội bộ (qua DHCP) và định tuyến gói tin ra Internet.
  3. **Switch** (ví dụ Switch 48 cổng hoặc hai Switch 24 cổng nối nhau) nối cáp xoắn đôi (RJ45) tới 30 máy tính trong phòng.
  4. *(Tùy chọn)* **Access Point** nếu muốn laptop/điện thoại của giáo viên bắt Wi-Fi chung mạng.

## 6. Hình ảnh và sơ đồ trực quan
```text
[ Internet (ISP) ]
        │ (Cáp quang)
        ▼
  [ Modem / ONT ] ──► [ Router (Định tuyến bằng IP) ]
                              │
                   ┌──────────┴──────────┐
                   ▼                     ▼
      [ Switch (Chuyển mạch MAC) ]   [ Access Point (Wi-Fi) ]
        ├── Máy trạm 01               ├── Laptop GV
        ├── Máy trạm 02               └── Điện thoại
        └── Máy in mạng LAN
```

## 7. Tình huống thực tế
Khi học sinh gõ địa chỉ website của trường nhưng trình duyệt báo *"DNS_PROBE_FINISHED_NXDOMAIN"*, nguyên nhân không phải hỏng cáp Switch mà là hệ thống **DNS chưa phân giải được tên miền sang địa chỉ IP** (hoặc gõ sai chính tả tên miền).

## 8. Lỗi học sinh thường gặp
- **Nhầm Switch với Router:** Nhớ mẹo nhanh — *Switch nối máy trong cùng 1 LAN (dùng MAC)*; *Router nối nhiều mạng khác nhau / ra Internet (dùng IP)*.
- **Nhầm IPv4 có số > 255:** Ví dụ `192.168.300.1` là **không hợp lệ** vì mỗi octet của IPv4 chỉ có 8 bit (tối đa `255`).

## 9. Nội dung cần ghi nhớ
1. **Switch** tối ưu hơn **Hub** vì chuyển dữ liệu đúng cổng dựa trên địa chỉ **MAC**.
2. **Router** định tuyến gói tin liên mạng dựa trên địa chỉ **IP** (IPv4 = 32 bit, IPv6 = 128 bit).
3. **TCP** đảm bảo truyền dữ liệu tin cậy, đúng thứ tự; **IP** lo đánh địa chỉ và dẫn đường.

## 10. Hướng dẫn tự kiểm tra
Hoàn thành bộ câu hỏi tự kiểm tra bên dưới để ghi nhận tiến độ bài học.$MD$,
    20, 30, 1, true, true
  )
  ON CONFLICT (slug) DO UPDATE SET
    title = EXCLUDED.title,
    summary = EXCLUDED.summary,
    content_md = EXCLUDED.content_md,
    is_key_lesson = EXCLUDED.is_key_lesson,
    is_published = EXCLUDED.is_published
  RETURNING id INTO v_lesson_id;

  IF NOT EXISTS (SELECT 1 FROM public.questions WHERE lesson_id = v_lesson_id AND is_lesson_check = true) THEN
    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_topic_b, v_lesson_id, 'mcq', 'biet', 'common',
      'Thiết bị nào có chức năng định tuyến gói tin giữa các mạng khác nhau dựa trên **địa chỉ IP**?',
      '[{"key":"A","text":"Router"},{"key":"B","text":"Hub"},{"key":"C","text":"Cáp xoắn đôi"},{"key":"D","text":"Card âm thanh"}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"A"}'::jsonb, 'Router (bộ định tuyến) kết nối các mạng khác nhau và chuyển tiếp gói tin dựa vào bảng định tuyến địa chỉ IP.');

    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_topic_b, v_lesson_id, 'mcq', 'hieu', 'common',
      'Địa chỉ IPv4 nào sau đây là **hợp lệ**?',
      '[{"key":"A","text":"192.168.10.254"},{"key":"B","text":"192.168.256.1"},{"key":"C","text":"10.0.500.2"},{"key":"D","text":"172.16.1"}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"A"}'::jsonb, 'IPv4 gồm 4 số nguyên từ 0 đến 255 ngăn cách bởi dấu chấm. Các phương án B, C có số > 255; phương án D thiếu 1 octet.');

    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_topic_b, v_lesson_id, 'true_false_group', 'hieu', 'common',
      'Xét hoạt động của phòng máy 24 máy tính dùng chung một Switch và kết nối Internet qua Router Wi-Fi của nhà trường:',
      '[{"key":"a","text":"Switch chuyển tiếp dữ liệu giữa hai máy tính trong phòng dựa vào địa chỉ MAC để tránh xung đột."},{"key":"b","text":"Giao thức TCP có nhiệm vụ chia nhỏ dữ liệu, đánh số thứ tự và kiểm tra truyền lại gói tin bị lỗi."},{"key":"c","text":"Địa chỉ IPv4 có độ dài 128 bit nên đáp ứng không giới hạn thiết bị IoT."},{"key":"d","text":"Nếu thay Switch bằng Hub thì nguy cơ xung đột tín hiệu trong mạng LAN sẽ tăng lên."}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"a":true,"b":true,"c":false,"d":true}'::jsonb, '- **a) Đúng:** Switch dùng bảng địa chỉ MAC.\n- **b) Đúng:** TCP bảo đảm truyền tin cậy, đúng thứ tự.\n- **c) Sai:** IPv4 chỉ dài 32 bit; IPv6 mới dài 128 bit.\n- **d) Đúng:** Hub phát quảng bá ra tất cả các cổng nên dễ xung đột tín hiệu.');
  END IF;

  -- ==========================================================================
  -- BÀI 3 (Chủ đề F - Phần chung): HTML cơ bản, Liên kết, Bảng & Biểu mẫu
  -- ==========================================================================
  INSERT INTO public.lessons (topic_id, title, slug, summary, content_md, estimated_minutes, xp_reward, order_index, is_published, is_key_lesson)
  VALUES (
    v_topic_f,
    'Bài 1. Cấu trúc tài liệu HTML, liên kết, danh sách, bảng và biểu mẫu',
    'bai-1-cau-truc-html-lien-ket-bang-bieu-mau',
    'Làm chủ cấu trúc chuẩn HTML5, các thẻ tiêu đề, đoạn văn, ảnh, siêu liên kết, danh sách có/không thứ tự, bảng dữ liệu và biểu mẫu nhập liệu kèm mã nguồn giải thích.',
    $MD$## 1. Mục tiêu bài học
- Hiểu rõ cấu trúc phân cấp cây DOM của một văn bản **HTML5**.
- Viết và đọc hiểu chính xác mã nguồn các thẻ trọng tâm: `<h1>..<h6>`, `<p>`, `<a>`, `<img>`, `<ul>`, `<ol>`, `<table>`, `<form>`, `<input>`, `<label>`.
- Phân biệt được thuộc tính bắt buộc (`href`, `src`, `alt`, `colspan`, `rowspan`, `type`, `name`).

## 2. Kiến thức trọng tâm
> HTML (HyperText Markup Language) dùng để **xác định cấu trúc và nội dung** của trang web bằng các phần tử (element). Mỗi phần tử thông thường gồm **thẻ mở**, **nội dung** và **thẻ đóng**; một số thẻ đơn như `<img>`, `<input>`, `<br>`, `<hr>` không có thẻ đóng.

## 3. Nội dung lý thuyết chi tiết
### 3.1. Nhóm thẻ cấu trúc & nội dung cơ bản
| Nhóm thẻ | Thẻ tiêu biểu | Chức năng & Thuộc tính cần chú ý |
| :--- | :--- | :--- |
| **Cấu trúc trang** | `<!DOCTYPE html>`, `<html>`, `<head>`, `<body>` | `<head>` chứa `<meta charset="UTF-8">`, `<title>`; `<body>` chứa nội dung hiển thị. |
| **Văn bản** | `<h1>`–`<h6>`, `<p>`, `<strong>`, `<em>`, `<br>` | `<h1>` cỡ lớn nhất (tiêu đề chính), `<p>` tạo đoạn văn bản. |
| **Siêu liên kết** | `<a href="..." target="_blank">` | `href` chỉ địa chỉ đích; `target="_blank"` mở ở tab mới. |
| **Hình ảnh** | `<img src="..." alt="..." width="...">` | Thẻ đơn; `src` là đường dẫn ảnh, `alt` là văn bản thay thế khi ảnh lỗi. |
| **Danh sách** | `<ul>`, `<ol>`, `<li>` | `<ul>` không thứ tự (dấu chấm), `<ol>` có thứ tự (`type="1|a|A|i|I"`). |
| **Bảng** | `<table>`, `<tr>`, `<th>`, `<td>` | `<tr>` là hàng, `<th>` là ô tiêu đề (in đậm, căn giữa), `<td>` là ô dữ liệu; gộp cột dùng `colspan`, gộp hàng dùng `rowspan`. |
| **Biểu mẫu** | `<form>`, `<label>`, `<input>`, `<select>`, `<textarea>`, `<button>` | `input` có các `type`: `text`, `password`, `radio` (chọn 1 trong nhóm cùng `name`), `checkbox` (chọn nhiều), `submit`. |

## 4. Khái niệm và thuật ngữ cần nhớ
- **Phần tử HTML (Element):** Toàn bộ cặp thẻ mở, nội dung và thẻ đóng (ví dụ `<p>Xin chào</p>`).
- **Thuộc tính (Attribute):** Khai báo bên trong thẻ mở theo dạng `tên="giá trị"` (ví dụ `href="https://..."`).
- **Đường dẫn tương đối vs tuyệt đối:** `images/logo.png` là đường dẫn tương đối; `https://thpttranphu.edu.vn/logo.png` là đường dẫn tuyệt đối.

## 5. Ví dụ minh họa (kèm mã nguồn HTML & giải thích chi tiết)
```html
<!DOCTYPE html>
<html lang="vi">
<head>
  <meta charset="UTF-8">
  <title>Đăng kí ôn thi Tin học 12</title>
</head>
<body>
  <h1>CLB Tin học — Trường THPT Trần Phú</h1>
  <p>Xem đề minh họa tại <a href="https://moet.gov.vn" target="_blank">Cổng Bộ GD&amp;ĐT</a>.</p>

  <!-- Bảng lịch ôn tập có gộp cột -->
  <table border="1">
    <tr>
      <th>Buổi</th>
      <th colspan="2">Nội dung ôn tập</th>
    </tr>
    <tr>
      <td>Thứ Ba</td>
      <td>HTML cơ bản</td>
      <td>Thực hành bảng &amp; biểu mẫu</td>
    </tr>
  </table>

  <!-- Biểu mẫu chọn định hướng -->
  <form action="/dang-ki" method="post">
    <label for="hoten">Họ và tên:</label>
    <input id="hoten" name="hoten" type="text" required><br>

    <p>Chọn định hướng dự thi Phần II:</p>
    <input id="ict" type="radio" name="track" value="ICT" checked>
    <label for="ict">Tin học ứng dụng (ICT)</label>
    <input id="cs" type="radio" name="track" value="CS">
    <label for="cs">Khoa học máy tính (CS)</label><br>

    <button type="submit">Gửi đăng kí</button>
  </form>
</body>
</html>
```
**Giải thích chi tiết mã nguồn:**
- Dòng `<meta charset="UTF-8">` giúp trình duyệt hiển thị đúng tiếng Việt có dấu.
- Thẻ `<th colspan="2">` gộp 2 cột tiêu đề trên hàng đầu của bảng.
- Hai nút `type="radio"` có **cùng thuộc tính `name="track"`** nên học sinh chỉ được chọn **duy nhất 1** định hướng (`ICT` hoặc `CS`).
- Thuộc tính `for="hoten"` trên `<label>` khớp với `id="hoten"` trên `<input>`, giúp khi nhấp chuột vào nhãn con trỏ tự nhảy vào ô nhập.

## 6. Hình ảnh và sơ đồ trực quan
```text
html
 ├── head
 │    ├── meta (charset="UTF-8")
 │    └── title
 └── body
      ├── h1
      ├── p ──► a (href)
      ├── table ──► tr ──► th / td
      └── form ──► label, input, button
```

## 7. Tình huống thực tế
Khi thiết kế form đăng kí dự thi tốt nghiệp trực tuyến, nếu quên đặt chung `name` cho nhóm nút radio `ICT` và `CS`, thí sinh có thể tích chọn đồng thời cả hai định hướng, gây sai dữ liệu đầu vào.

## 8. Lỗi học sinh thường gặp
- **Nhầm `href` và `src`:** Thẻ `<a>` dùng **`href`**; thẻ `<img>` dùng **`src`**.
- **Nhầm `colspan` và `rowspan`:** `colspan` gộp ngang nhiều **cột** (column); `rowspan` gộp dọc nhiều **hàng** (row).
- **Quên thuộc tính `name` trong nhóm `radio`:** Làm các nút radio không loại trừ lẫn nhau.

## 9. Nội dung cần ghi nhớ
1. `<a>` dùng `href`; `<img>` dùng `src` và `alt` (thẻ đơn).
2. `<table>` gồm hàng `<tr>`, ô tiêu đề `<th>`, ô dữ liệu `<td>`; gộp cột `colspan`, gộp hàng `rowspan`.
3. Nhóm nút chọn đơn `type="radio"` bắt buộc có **cùng giá trị `name`**.

## 10. Hướng dẫn tự kiểm tra
Hoàn thành 3 câu hỏi tự kiểm tra ngay bên dưới để ghi nhận hoàn thành bài học.$MD$,
    25, 35, 1, true, true
  )
  ON CONFLICT (slug) DO UPDATE SET
    title = EXCLUDED.title,
    summary = EXCLUDED.summary,
    content_md = EXCLUDED.content_md,
    is_key_lesson = EXCLUDED.is_key_lesson,
    is_published = EXCLUDED.is_published
  RETURNING id INTO v_lesson_id;

  IF NOT EXISTS (SELECT 1 FROM public.questions WHERE lesson_id = v_lesson_id AND is_lesson_check = true) THEN
    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_topic_f, v_lesson_id, 'mcq', 'biet', 'common',
      'Cặp thẻ và thuộc tính nào sau đây dùng để chèn hình ảnh `logo.png` vào trang web HTML?',
      '[{"key":"A","text":"<img src=\"logo.png\" alt=\"Logo trường\">"},{"key":"B","text":"<img href=\"logo.png\" alt=\"Logo trường\">"},{"key":"C","text":"<a src=\"logo.png\">Logo trường</a>"},{"key":"D","text":"<image link=\"logo.png\">"}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"A"}'::jsonb, 'Thẻ chèn ảnh là thẻ đơn `<img>` với thuộc tính nguồn `src` và văn bản thay thế `alt`.');

    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_topic_f, v_lesson_id, 'mcq', 'hieu', 'common',
      'Để tạo nhóm 2 nút chọn tròn cho phép người dùng **chỉ chọn 1 trong 2** phương án "Nam" hoặc "Nữ" trong biểu mẫu HTML, điều kiện bắt buộc là gì?',
      '[{"key":"A","text":"Cả hai thẻ <input> dùng type=\"radio\" và có cùng giá trị thuộc tính name."},{"key":"B","text":"Cả hai thẻ <input> dùng type=\"checkbox\" và có cùng id."},{"key":"C","text":"Cả hai thẻ <input> dùng type=\"radio\" và có cùng giá trị value."},{"key":"D","text":"Cả hai thẻ <input> đặt trong hai thẻ <form> riêng biệt."}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"A"}'::jsonb, 'Các nút `type="radio"` chỉ tạo thành một nhóm loại trừ nhau khi có chung thuộc tính `name` (còn `id` phải duy nhất trên toàn trang).');

    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_topic_f, v_lesson_id, 'true_false_group', 'van_dung', 'common',
      'Cho đoạn mã HTML sau:\n```html\n<table border="1">\n  <tr><th colspan="2">Bảng điểm</th></tr>\n  <tr><td>Tin học</td><td>9.5</td></tr>\n</table>\n```\nXét các nhận định sau về kết quả hiển thị:',
      '[{"key":"a","text":"Bảng gồm 2 hàng và 2 cột."},{"key":"b","text":"Ô \"Bảng điểm\" được gộp ngang qua 2 cột trên hàng đầu tiên."},{"key":"c","text":"Thẻ <td> mặc định hiển thị chữ in đậm và căn giữa giống thẻ <th>."},{"key":"d","text":"Nếu muốn gộp dọc 2 hàng ở cùng một cột thì cần dùng thuộc tính rowspan=\"2\"."}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"a":true,"b":true,"c":false,"d":true}'::jsonb, '- **a) Đúng:** Có 2 thẻ `<tr>`, hàng 2 có 2 ô `<td>`.\n- **b) Đúng:** `colspan="2"` gộp 2 cột.\n- **c) Sai:** Chỉ `<th>` mặc định in đậm, căn giữa; `<td>` là chữ thường căn trái.\n- **d) Đúng:** Gộp hàng theo chiều dọc dùng `rowspan`.');
  END IF;

  -- ==========================================================================
  -- BÀI 4 (Chủ đề F - Phần chung): CSS, Bộ chọn, Box Model & Độ ưu tiên
  -- ==========================================================================
  INSERT INTO public.lessons (topic_id, title, slug, summary, content_md, estimated_minutes, xp_reward, order_index, is_published, is_key_lesson)
  VALUES (
    v_topic_f,
    'Bài 2. Định dạng trang web với CSS: Bộ chọn, Mô hình hộp và Độ ưu tiên',
    'bai-2-dinh-dang-css-bo-chon-box-model',
    'Phân biệt 3 cách nhúng CSS, cú pháp bộ chọn phần tử/lớp/ID/tổ hợp, mô hình hộp (margin, border, padding, content) và quy tắc tính độ ưu tiên CSS.',
    $MD$## 1. Mục tiêu bài học
- Phân biệt được 3 cách áp dụng CSS: **Nội tuyến (Inline)**, **Trong (Internal)** và **Ngoài (External)**.
- Sử dụng đúng các bộ chọn: phần tử (`p`), lớp (`.class`), định danh (`#id`), lớp giả (`:hover`), tổ hợp con cháu (`div p`) và con trực tiếp (`div > p`).
- Hiểu rõ **Mô hình hộp (Box Model)** và **quy tắc ưu tiên CSS** để dự đoán chính xác màu sắc, kích thước hiển thị của phần tử.

## 2. Kiến thức trọng tâm
> Thứ tự ưu tiên chuẩn trong CSS từ cao xuống thấp: **`!important` → Inline CSS (`style="..."`) → Bộ chọn `#id` → Bộ chọn `.class` / `:hover` → Bộ chọn thẻ (`p`, `h1`)**. Nếu cùng mức ưu tiên, quy tắc viết **sau cùng** sẽ được áp dụng.

## 3. Nội dung lý thuyết chi tiết
### 3.1. Ba cách nhúng CSS vào trang HTML
1. **CSS ngoài (External — khuyên dùng cho dự án nhiều trang):** Dùng `<link rel="stylesheet" href="style.css">` trong `<head>`.
2. **CSS trong (Internal):** Viết bên trong cặp thẻ `<style>...</style>` đặt ở `<head>`.
3. **CSS nội tuyến (Inline):** Viết trực tiếp trong thuộc tính `style="..."` của thẻ mở.

### 3.2. Bảng các bộ chọn CSS thường gặp
| Cú pháp bộ chọn | Ý nghĩa | Ví dụ |
| :--- | :--- | :--- |
| `p` | Chọn tất cả thẻ `<p>` | `p { color: navy; }` |
| `.highlight` | Chọn mọi phần tử có `class="highlight"` | `.highlight { background: yellow; }` |
| `#banner` | Chọn phần tử duy nhất có `id="banner"` | `#banner { font-size: 24px; }` |
| `h1, h2` | Chọn đồng thời cả `<h1>` và `<h2>` | `h1, h2 { color: #1d4ed8; }` |
| `div p` | Chọn mọi `<p>` nằm **bên trong** `<div>` (mọi cấp) | `div p { line-height: 1.6; }` |
| `div > p` | Chọn `<p>` là **con trực tiếp** của `<div>` | `div > p { font-weight: bold; }` |
| `a:hover` | Áp dụng khi di chuột lên thẻ `<a>` | `a:hover { color: orange; }` |

### 3.3. Mô hình hộp (CSS Box Model)
Mỗi phần tử khối trong CSS gồm 4 lớp từ trong ra ngoài:
- **Content:** Nội dung chữ/ảnh (`width`, `height`).
- **Padding:** Khoảng đệm giữa nội dung và đường viền (nằm **bên trong** viền).
- **Border:** Đường viền bao quanh phần tử.
- **Margin:** Khoảng lề ngăn cách với phần tử lân cận (nằm **bên ngoài** viền).

## 4. Khái niệm và thuật ngữ cần nhớ
- **Selector (Bộ chọn):** Phần xác định các thẻ HTML chịu tác động của luật CSS.
- **Declaration (Khai báo):** Cặp `thuộc-tính: giá-trị;` nằm trong `{ }`.
- **Specificity (Độ đặc hiệu / ưu tiên):** Trọng số quyết định luật CSS nào thắng khi nhiều luật cùng nhắm tới một phần tử.

## 5. Ví dụ minh họa (kèm mã nguồn CSS & giải thích chi tiết)
```css
/* Luật 1: Bộ chọn thẻ (độ ưu tiên thấp) */
p {
  color: gray;
  font-size: 16px;
}

/* Luật 2: Bộ chọn lớp (độ ưu tiên trung bình) */
.note {
  color: #1d4ed8;
  padding: 12px 16px;      /* Đệm trên-dưới 12px, trái-phải 16px */
  border: 2px solid #4f46e5;
  margin-bottom: 16px;     /* Cách phần tử phía dưới 16px */
  border-radius: 10px;
}

/* Luật 3: Bộ chọn ID (độ ưu tiên cao hơn class và thẻ) */
#important-note {
  color: #b45309;
}
```
```html
<p id="important-note" class="note">Ôn kĩ phần độ ưu tiên CSS!</p>
```
**Giải thích chi tiết:**
- Thẻ `<p>` khớp đồng thời cả 3 luật (`p`, `.note`, `#important-note`).
- Do `#important-note` là bộ chọn **ID** có độ ưu tiên cao nhất trong 3 luật, chữ sẽ có màu `#b45309` (vàng cam đậm), đồng thời vẫn thừa hưởng `padding`, `border`, `margin-bottom`, `border-radius` từ `.note` và `font-size: 16px` từ `p` vì các thuộc tính này không bị ghi đè!

## 6. Hình ảnh và sơ đồ trực quan
```text
+----------------- Margin (lề ngoài) -----------------+
|  +--------------- Border (đường viền) -----------+  |
|  |  +------------ Padding (đệm trong) --------+  |  |
|  |  |             Content (Nội dung)          |  |  |
|  |  +-----------------------------------------+  |  |
|  +-----------------------------------------------+  |
+-----------------------------------------------------+
```

## 7. Tình huống thực tế
Một học sinh viết `.card { color: blue; }` ở cuối tệp CSS nhưng chữ trong `<p style="color: red;" class="card">` vẫn hiện màu đỏ. Nguyên nhân là **CSS nội tuyến (`style="..."`)** luôn có độ ưu tiên cao hơn bộ chọn lớp `.card`.

## 8. Lỗi học sinh thường gặp
- **Nhầm `padding` và `margin`:** Muốn tạo khoảng trống giữa chữ và khung viền thì phải dùng **`padding`**, không phải `margin`.
- **Quên dấu chấm `.` cho class hoặc dấu `#` cho id** khi viết selector.
- **Nhầm thứ tự ưu tiên:** Nghĩ luật viết sau luôn thắng dù độ ưu tiên thấp hơn (ví dụ viết `p { color: red; }` sau `#title { color: blue; }` thì màu chữ **vẫn là xanh** vì `#id` mạnh hơn bộ chọn thẻ).

## 9. Nội dung cần ghi nhớ
1. Bộ chọn `#id` > `.class` > `thẻ`; CSS nội tuyến thắng `#id`.
2. Thứ tự Box Model từ trong ra ngoài: **Content → Padding → Border → Margin**.
3. Dùng **External CSS** (`<link rel="stylesheet">`) để dễ bảo trì đồng bộ nhiều trang web.

## 10. Hướng dẫn tự kiểm tra
Hoàn thành 3 câu hỏi tự kiểm tra bên dưới để ghi nhận hoàn thành bài học.$MD$,
    25, 35, 2, true, true
  )
  ON CONFLICT (slug) DO UPDATE SET
    title = EXCLUDED.title,
    summary = EXCLUDED.summary,
    content_md = EXCLUDED.content_md,
    is_key_lesson = EXCLUDED.is_key_lesson,
    is_published = EXCLUDED.is_published
  RETURNING id INTO v_lesson_id;

  IF NOT EXISTS (SELECT 1 FROM public.questions WHERE lesson_id = v_lesson_id AND is_lesson_check = true) THEN
    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_topic_f, v_lesson_id, 'mcq', 'biet', 'common',
      'Thuộc tính CSS nào quy định khoảng trống nằm **giữa nội dung phần tử và đường viền (border)**?',
      '[{"key":"A","text":"padding"},{"key":"B","text":"margin"},{"key":"C","text":"border-style"},{"key":"D","text":"outline"}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"A"}'::jsonb, '`padding` tạo khoảng đệm bên trong viền; `margin` tạo khoảng lề bên ngoài viền.');

    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_topic_f, v_lesson_id, 'mcq', 'van_dung', 'common',
      'Cho CSS:\n```css\n#box { color: blue; }\n.highlight { color: green; }\np { color: red; }\n```\nThẻ `<p id="box" class="highlight">Tin học 12</p>` sẽ hiển thị chữ màu gì?',
      '[{"key":"A","text":"Màu xanh dương (blue)"},{"key":"B","text":"Màu xanh lá (green)"},{"key":"C","text":"Màu đỏ (red)"},{"key":"D","text":"Màu đen mặc định"}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"A"}'::jsonb, 'Bộ chọn định danh `#box` có độ ưu tiên cao hơn `.highlight` và bộ chọn thẻ `p`, bất kể vị trí viết trước hay sau.');

    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_topic_f, v_lesson_id, 'true_false_group', 'hieu', 'common',
      'Xét các phát biểu về bộ chọn và cách áp dụng CSS:',
      '[{"key":"a","text":"Thẻ <link rel=\"stylesheet\" href=\"main.css\"> dùng để liên kết tệp CSS ngoài trong phần <head>."},{"key":"b","text":"Bộ chọn div > p chọn tất cả các thẻ <p> là con trực tiếp của <div>."},{"key":"c","text":"Bộ chọn lớp .menu có độ ưu tiên cao hơn thuộc tính style=\"...\" viết trực tiếp trên thẻ."},{"key":"d","text":"Khi hai luật CSS có cùng độ ưu tiên tác động lên cùng thuộc tính color, luật viết sau sẽ được áp dụng."}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"a":true,"b":true,"c":false,"d":true}'::jsonb, '- **a, b, d) Đúng.**\n- **c) Sai:** Inline CSS (`style="..."`) có độ ưu tiên cao hơn bộ chọn lớp `.menu`.');
  END IF;

  -- ==========================================================================
  -- BÀI 5 (Chủ đề CSDL - Phần chung): CSDL quan hệ & SQL cơ bản
  -- ==========================================================================
  INSERT INTO public.lessons (topic_id, title, slug, summary, content_md, estimated_minutes, xp_reward, order_index, is_published, is_key_lesson)
  VALUES (
    v_topic_csdl,
    'Bài 1. Cơ sở dữ liệu quan hệ, khóa chính – khóa ngoài và truy vấn SQL',
    'bai-1-csdl-quan-he-khoa-va-sql-co-ban',
    'Hiểu rõ bảng, bản ghi, trường, khóa chính (Primary Key), khóa ngoài (Foreign Key), toàn vẹn tham chiếu và viết thành thạo câu lệnh SQL (SELECT, WHERE, JOIN, ORDER BY).',
    $MD$## 1. Mục tiêu bài học
- Phân biệt được **bảng (table)**, **trường/cột (field/column)**, **bản ghi/hàng (record/row)** trong CSDL quan hệ.
- Xác định đúng **khóa chính (Primary Key)**, **khóa ngoài (Foreign Key)** và vai trò của ràng buộc **toàn vẹn tham chiếu**.
- Đọc hiểu và viết được các câu lệnh SQL truy vấn cơ bản (`SELECT`, `FROM`, `WHERE`, `INNER JOIN`, `ORDER BY`).

## 2. Kiến thức trọng tâm
> Trong CSDL quan hệ, **khóa chính** xác định duy nhất mỗi bản ghi trong một bảng (không trùng lặp, không rỗng `NULL`), còn **khóa ngoài** liên kết hai bảng với nhau bằng cách tham chiếu tới khóa chính của bảng khác.

## 3. Nội dung lý thuyết chi tiết
### 3.1. Các thành phần của CSDL quan hệ
- **Bảng (Quan hệ):** Lưu dữ liệu về một đối tượng/thực thể (ví dụ `HOCSINH`, `MONHOC`, `DIEM`).
- **Trường (Cột / Thuộc tính):** Mỗi cột biểu diễn một thuộc tính cùng kiểu dữ liệu (`ma_hs`, `ho_ten`, `lop`).
- **Bản ghi (Hàng / Bộ):** Mỗi hàng chứa thông tin của một đối tượng cụ thể.
- **Khóa chính (PRIMARY KEY):** Một hoặc tập hợp cột có giá trị **duy nhất** và **khác NULL** cho từng hàng.
- **Khóa ngoài (FOREIGN KEY):** Cột trong bảng con tham chiếu đến khóa chính của bảng cha, đảm bảo **toàn vẹn tham chiếu** (không thể nhập điểm cho một `ma_hs` chưa tồn tại trong bảng `HOCSINH`).

### 3.2. Cấu trúc câu lệnh truy vấn SQL chuẩn
Thứ tự viết câu lệnh truy vấn trong SQL:
1. `SELECT` — chọn các cột cần hiển thị (hoặc hàm tổng hợp `COUNT`, `AVG`, `MAX`, `MIN`).
2. `FROM` — chỉ định bảng dữ liệu nguồn.
3. `INNER JOIN ... ON ...` — kết nối các bảng có liên quan thông qua cặp khóa chính – khóa ngoài.
4. `WHERE` — lọc các bản ghi thỏa mãn điều kiện.
5. `ORDER BY ... ASC | DESC` — sắp xếp kết quả tăng dần (`ASC`) hoặc giảm dần (`DESC`).

## 4. Khái niệm và thuật ngữ cần nhớ
- **Hệ QTCSDL (DBMS):** Phần mềm tạo lập, cập nhật và khai thác CSDL (ví dụ: MySQL, PostgreSQL, SQLite).
- **Khóa chính (Primary Key):** Giá trị duy nhất, `NOT NULL`, nhận diện từng bản ghi.
- **Khóa ngoài (Foreign Key):** Trường liên kết bảng con với khóa chính bảng cha.
- **Toàn vẹn tham chiếu:** Giá trị khóa ngoài phải khớp với một giá trị khóa chính đang tồn tại ở bảng tham chiếu (hoặc `NULL` nếu cho phép).

## 5. Ví dụ minh họa (kèm mã nguồn SQL & giải thích chi tiết)
```sql
-- Bảng cha: Danh sách học sinh
CREATE TABLE hoc_sinh (
  ma_hs   VARCHAR(10) PRIMARY KEY,
  ho_ten  VARCHAR(100) NOT NULL,
  lop     VARCHAR(10)  NOT NULL
);

-- Bảng con: Điểm kiểm tra (khóa ngoài tham chiếu tới hoc_sinh)
CREATE TABLE diem_tin (
  id       INT PRIMARY KEY,
  ma_hs    VARCHAR(10) NOT NULL,
  diem_so  DECIMAL(4,2) CHECK (diem_so >= 0 AND diem_so <= 10),
  FOREIGN KEY (ma_hs) REFERENCES hoc_sinh(ma_hs)
);

-- Truy vấn: Lấy họ tên, lớp và điểm Tin học của học sinh đạt từ 8.0 trở lên, sắp xếp điểm giảm dần
SELECT hs.ho_ten, hs.lop, d.diem_so
FROM hoc_sinh AS hs
INNER JOIN diem_tin AS d ON hs.ma_hs = d.ma_hs
WHERE d.diem_so >= 8.0
ORDER BY d.diem_so DESC;
```
**Giải thích chi tiết mã nguồn:**
- `ma_hs` là **khóa chính** của bảng `hoc_sinh` và đóng vai trò **khóa ngoài** trong bảng `diem_tin`.
- Mệnh đề `INNER JOIN diem_tin AS d ON hs.ma_hs = d.ma_hs` ghép mỗi dòng điểm với đúng học sinh có cùng mã `ma_hs`.
- `WHERE d.diem_so >= 8.0` chỉ giữ lại các dòng có điểm từ `8.0` trở lên.
- `ORDER BY d.diem_so DESC` sắp xếp danh sách từ điểm cao nhất xuống thấp nhất.

## 6. Hình ảnh và sơ đồ trực quan
```text
+-----------------------+            +------------------------+
|       hoc_sinh        | 1        ∞ |        diem_tin        |
+-----------------------+------------+------------------------+
| PK  ma_hs             |<-----------| FK  ma_hs              |
|     ho_ten            |            | PK  id                 |
|     lop               |            |     diem_so            |
+-----------------------+            +------------------------+
```

## 7. Tình huống thực tế
Trong phần mềm quản lí điểm nhà trường, nếu lưu chung toàn bộ họ tên, ngày sinh, lớp lặp lại trong từng dòng điểm của mỗi môn học sẽ gây **dư thừa dữ liệu** và dễ sai lệch khi học sinh chuyển lớp. Tách thành bảng `hoc_sinh` và `diem_tin` nối bằng khóa `ma_hs` giúp chỉ cần sửa thông tin học sinh ở **1 chỗ duy nhất**.

## 8. Lỗi học sinh thường gặp
- **Chọn `ho_ten` làm khóa chính:** Sai vì nhiều học sinh có thể trùng họ tên; phải dùng mã định danh duy nhất như `ma_hs`.
- **Quên điều kiện nối `ON` khi `JOIN` hai bảng:** Dẫn tới tích Đề-các (ghép nhầm mọi học sinh với mọi điểm số).
- **Nhầm `ASC` và `DESC`:** `ASC` là tăng dần (mặc định), `DESC` là giảm dần.

## 9. Nội dung cần ghi nhớ
1. Khóa chính: **duy nhất** và **không rỗng (`NOT NULL`)**.
2. Khóa ngoài liên kết hai bảng để tránh dư thừa dữ liệu và đảm bảo toàn vẹn tham chiếu.
3. Câu lệnh truy vấn nhiều bảng dùng `SELECT ... FROM ... INNER JOIN ... ON ... WHERE ... ORDER BY ...`.

## 10. Hướng dẫn tự kiểm tra
Hoàn thành 3 câu hỏi tự kiểm tra bên dưới để ghi nhận hoàn thành bài học.$MD$,
    25, 35, 1, true, true
  )
  ON CONFLICT (slug) DO UPDATE SET
    title = EXCLUDED.title,
    summary = EXCLUDED.summary,
    content_md = EXCLUDED.content_md,
    is_key_lesson = EXCLUDED.is_key_lesson,
    is_published = EXCLUDED.is_published
  RETURNING id INTO v_lesson_id;

  IF NOT EXISTS (SELECT 1 FROM public.questions WHERE lesson_id = v_lesson_id AND is_lesson_check = true) THEN
    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_topic_csdl, v_lesson_id, 'mcq', 'biet', 'common',
      'Thuộc tính nào sau đây là phù hợp nhất để chọn làm **khóa chính** của bảng `HOC_SINH(ma_hs, ho_ten, ngay_sinh, lop)`?',
      '[{"key":"A","text":"ma_hs"},{"key":"B","text":"ho_ten"},{"key":"C","text":"ngay_sinh"},{"key":"D","text":"lop"}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"A"}'::jsonb, '`ma_hs` là mã định danh duy nhất cho từng học sinh, không bị trùng lặp như họ tên, ngày sinh hay tên lớp.');

    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_topic_csdl, v_lesson_id, 'mcq', 'hieu', 'common',
      'Câu lệnh SQL nào lấy ra `ho_ten` của các học sinh lớp `12A1` sắp xếp theo tên từ A đến Z?',
      '[{"key":"A","text":"SELECT ho_ten FROM hoc_sinh WHERE lop = ''12A1'' ORDER BY ho_ten ASC;"},{"key":"B","text":"SELECT ho_ten FROM hoc_sinh ORDER BY lop = ''12A1'';"},{"key":"C","text":"GET ho_ten FROM hoc_sinh WHERE lop = ''12A1'';"},{"key":"D","text":"SELECT * FROM hoc_sinh WHERE lop = ''12A1'' ORDER BY ho_ten DESC;"}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"A"}'::jsonb, 'Dùng `SELECT ho_ten`, lọc điều kiện bằng `WHERE lop = ''12A1''` và sắp xếp tăng dần A→Z bằng `ORDER BY ho_ten ASC`.');

    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_topic_csdl, v_lesson_id, 'true_false_group', 'van_dung', 'common',
      'Cho 2 bảng `sach(ma_sach PK, ten_sach)` và `muon_tra(id PK, ma_sach FK, ngay_muon)` có ràng buộc khóa ngoài `muon_tra.ma_sach` tham chiếu tới `sach.ma_sach`. Xét các phát biểu sau:',
      '[{"key":"a","text":"Không thể thêm một bản ghi vào muon_tra với giá trị ma_sach chưa tồn tại trong bảng sach."},{"key":"b","text":"Một cuốn sách (cùng một ma_sach) có thể xuất hiện ở nhiều dòng khác nhau trong bảng muon_tra."},{"key":"c","text":"Giá trị của khóa chính ma_sach trong bảng sach được phép để trống (NULL)."},{"key":"d","text":"Khi muốn lấy ten_sach kèm ngay_muon, cần nối hai bảng qua điều kiện sach.ma_sach = muon_tra.ma_sach."}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"a":true,"b":true,"c":false,"d":true}'::jsonb, '- **a) Đúng:** Quy tắc toàn vẹn tham chiếu.\n- **b) Đúng:** Quan hệ 1-nhiều giữa sách và các lượt mượn.\n- **c) Sai:** Khóa chính không bao giờ được nhận giá trị `NULL`.\n- **d) Đúng:** Dùng `INNER JOIN` theo cặp khóa chính – khóa ngoài.');
  END IF;

  -- ==========================================================================
  -- BÀI 6 (Chủ đề LT - Phần chung): Lập trình Python cơ bản
  -- ==========================================================================
  INSERT INTO public.lessons (topic_id, title, slug, summary, content_md, estimated_minutes, xp_reward, order_index, is_published, is_key_lesson)
  VALUES (
    v_topic_lt,
    'Bài 1. Cấu trúc điều khiển, danh sách (list) và hàm trong Python',
    'bai-1-cau-truc-dieu-khien-list-ham-python',
    'Ôn tập đọc hiểu chương trình Python: toán tử // và %, lệnh if-elif-else, vòng lặp for/while, chỉ số danh sách (0-based) và định nghĩa hàm có giá trị trả về.',
    $MD$## 1. Mục tiêu bài học
- Đọc hiểu và chạy tay (trace) được giá trị biến trong các đoạn mã Python cơ bản.
- Phân biệt chính xác phép chia `/`, chia nguyên `//`, chia lấy dư `%` và hàm `range(start, stop, step)`.
- Sử dụng đúng danh sách (`list`), xâu kí tự (`str`) và hàm `def ... return ...`.

## 2. Kiến thức trọng tâm
> Trong Python, chỉ số danh sách/xâu bắt đầu từ **`0`**, hàm **`range(a, b)`** sinh các số từ `a` đến **`b - 1`** (không gồm `b`), và khối lệnh được xác định bằng **mức thụt lề (indentation)**.

## 3. Nội dung lý thuyết chi tiết
### 3.1. Các phép toán và lệnh cốt lõi
| Cú pháp Python | Kết quả / Ý nghĩa | Ví dụ minh họa |
| :--- | :--- | :--- |
| `a // b` | Chia lấy phần nguyên | `17 // 5` cho `3` |
| `a % b` | Chia lấy phần dư | `17 % 5` cho `2` |
| `range(1, 6)` | Sinh dãy `1, 2, 3, 4, 5` (dừng trước `6`) | `for i in range(1, 6):` |
| `len(A)` | Trả về số phần tử của danh sách `A` | `len([4, 7, 9])` cho `3` |
| `A.append(x)` | Thêm phần tử `x` vào cuối danh sách `A` | `A.append(10)` |
| `def f(x): return ...` | Định nghĩa hàm có tham số `x` và trả kết quả | `def binh_phuong(x): return x * x` |

## 4. Khái niệm và thuật ngữ cần nhớ
- **Biến cục bộ (Local variable):** Biến khai báo bên trong hàm, chỉ có tác dụng trong hàm đó.
- **Tham số hình thức & đối số thực sự:** Tham số khai báo trong `def f(n):` và giá trị truyền vào khi gọi `f(5)`.
- **Chạy tay (Trace):** Lập bảng theo dõi giá trị từng biến sau mỗi bước lặp để xác định chính xác đầu ra của chương trình.

## 5. Ví dụ minh họa (kèm mã nguồn Python & bảng theo dõi biến)
```python
def dem_so_chan(ds):
    dem = 0
    tong = 0
    for x in ds:
        if x % 2 == 0:
            dem = dem + 1
            tong = tong + x
    return dem, tong

diem = [5, 8, 7, 10, 6]
so_luong, tong_chan = dem_so_chan(diem)
print(so_luong, tong_chan)
```
**Bảng theo dõi biến (Trace table):**
| Bước lặp | Giá trị `x` | `x % 2 == 0`? | `dem` sau bước | `tong` sau bước |
| :--- | :---: | :---: | :---: | :---: |
| Khởi tạo | — | — | `0` | `0` |
| Lần 1 | `5` | Sai | `0` | `0` |
| Lần 2 | `8` | Đúng | `1` | `8` |
| Lần 3 | `7` | Sai | `1` | `8` |
| Lần 4 | `10` | Đúng | `2` | `18` |
| Lần 5 | `6` | Đúng | `3` | `24` |

**Kết quả in ra màn hình:** `3 24`

## 6. Hình ảnh và sơ đồ trực quan
```text
[ Danh sách diem = [5, 8, 7, 10, 6] ]
                │
                ▼
      Duyệt từng phần tử x
                │
         ┌──────┴──────┐
      x % 2 == 0?      │
      (Đúng)         (Sai)
        │              │
   dem += 1         Bỏ qua
   tong += x           │
        └──────┬───────┘
               ▼
       Trả về (dem, tong)
```

## 7. Tình huống thực tế
Khi xử lí bảng điểm học sinh trong bài tập lập trình, giáo viên cần đếm nhanh số bài đạt điểm giỏi (`>= 8.0`) và tính trung bình cộng của nhóm đó. Việc viết thành hàm `def` giúp tái sử dụng cho nhiều lớp khác nhau mà không phải viết lại vòng lặp.

## 8. Lỗi học sinh thường gặp
- **Đếm nhầm cận trên của `range(1, n)`:** `range(1, 5)` chỉ lặp tới `4`, muốn tính tổng từ 1 đến `n` phải viết **`range(1, n + 1)`**.
- **Nhầm `=` (gán giá trị) với `==` (so sánh bằng)** trong điều kiện `if`.
- **Truy cập `A[len(A)]`:** Gây lỗi `IndexError` vì phần tử cuối cùng nằm ở chỉ số `len(A) - 1`.

## 9. Nội dung cần ghi nhớ
1. `range(a, b)` chạy từ `a` đến `b - 1`; chỉ số danh sách chạy từ `0` đến `len(A) - 1`.
2. Chia nguyên dùng `//`, chia dư dùng `%`, so sánh bằng dùng `==`.
3. Luôn lập bảng theo dõi biến khi làm câu hỏi đọc hiểu đoạn mã Python.

## 10. Hướng dẫn tự kiểm tra
Hoàn thành 3 câu hỏi tự kiểm tra bên dưới để ghi nhận hoàn thành bài học.$MD$,
    25, 35, 1, true, true
  )
  ON CONFLICT (slug) DO UPDATE SET
    title = EXCLUDED.title,
    summary = EXCLUDED.summary,
    content_md = EXCLUDED.content_md,
    is_key_lesson = EXCLUDED.is_key_lesson,
    is_published = EXCLUDED.is_published
  RETURNING id INTO v_lesson_id;

  IF NOT EXISTS (SELECT 1 FROM public.questions WHERE lesson_id = v_lesson_id AND is_lesson_check = true) THEN
    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_topic_lt, v_lesson_id, 'mcq', 'hieu', 'common',
      'Đoạn chương trình Python sau in ra kết quả nào?\n```python\ns = 0\nfor i in range(1, 6):\n    if i % 2 == 1:\n        s = s + i\nprint(s)\n```',
      '[{"key":"A","text":"9"},{"key":"B","text":"15"},{"key":"C","text":"6"},{"key":"D","text":"12"}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"A"}'::jsonb, '`range(1, 6)` sinh các số `1, 2, 3, 4, 5`. Các số lẻ (`i % 2 == 1`) là `1, 3, 5` nên `s = 1 + 3 + 5 = 9`.');

    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_topic_lt, v_lesson_id, 'mcq', 'biet', 'common',
      'Với danh sách `a = [10, 20, 30, 40]`, biểu thức `a[2]` trả về giá trị nào?',
      '[{"key":"A","text":"30"},{"key":"B","text":"20"},{"key":"C","text":"40"},{"key":"D","text":"10"}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"A"}'::jsonb, 'Chỉ số danh sách bắt đầu từ 0: `a[0]=10`, `a[1]=20`, `a[2]=30`, `a[3]=40`.');

    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_topic_lt, v_lesson_id, 'true_false_group', 'van_dung', 'common',
      'Cho hàm Python:\n```python\ndef tinh(a):\n    m = a[0]\n    for x in a:\n        if x > m:\n            m = x\n    return m\n```\nXét lời gọi `tinh([3, 9, 4, 9, 2])`:',
      '[{"key":"a","text":"Hàm tinh(a) tìm giá trị lớn nhất trong danh sách a."},{"key":"b","text":"Kết quả trả về của tinh([3, 9, 4, 9, 2]) là 9."},{"key":"c","text":"Nếu thay điều kiện x > m thành x < m thì hàm sẽ tìm giá trị nhỏ nhất."},{"key":"d","text":"Nếu truyền danh sách rỗng [] vào hàm thì hàm trả về 0."}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"a":true,"b":true,"c":true,"d":false}'::jsonb, '- **a, b, c) Đúng.**\n- **d) Sai:** Với danh sách rỗng `[]`, dòng `m = a[0]` sẽ phát sinh lỗi `IndexError`.');
  END IF;

  -- ==========================================================================
  -- BÀI 7 (Chủ đề ICT-1 - Định hướng ICT): Thực hành tạo & khai thác CSDL
  -- ==========================================================================
  INSERT INTO public.lessons (topic_id, title, slug, summary, content_md, estimated_minutes, xp_reward, order_index, is_published, is_key_lesson)
  VALUES (
    v_topic_ict1,
    'Bài 1 (ICT). Thiết kế bảng, ràng buộc và truy vấn thống kê CSDL quản lí',
    'bai-1-ict-thiet-ke-va-khai-thac-csdl-quan-li',
    'Nội dung chuyên sâu định hướng Tin học ứng dụng: tổ chức CSDL đa bảng, chuẩn hóa khóa ngoài, dùng GROUP BY / COUNT / AVG trong bài toán quản lí thực tế.',
    $MD$## 1. Mục tiêu bài học *(Định hướng Tin học ứng dụng – ICT)*
- Thiết kế được CSDL gồm 2–3 bảng liên kết cho bài toán quản lí thực tế (quản lí thư viện, quản lí điểm, quản lí bán hàng).
- Vận dụng được các câu lệnh SQL tổng hợp dữ liệu (`GROUP BY`, `COUNT`, `SUM`, `AVG`, `HAVING`) để lập báo cáo thống kê.
- Nhận diện được các thao tác cập nhật dữ liệu (`INSERT`, `UPDATE`, `DELETE`) an toàn theo ràng buộc khóa ngoài.

## 2. Kiến thức trọng tâm
> Khi thống kê theo nhóm trong SQL (ví dụ: tính điểm trung bình theo từng lớp, đếm số lượt mượn theo từng đầu sách), ta kết hợp **hàm tổng hợp (`COUNT`, `AVG`, `SUM`)** với mệnh đề **`GROUP BY`**, và lọc trên kết quả sau khi gom nhóm bằng **`HAVING`** (không dùng `WHERE`).

## 3. Nội dung lý thuyết chi tiết
### 3.1. Phân biệt `WHERE` và `HAVING`
| Mệnh đề | Thời điểm lọc | Có dùng được với `COUNT()`, `AVG()`? |
| :--- | :--- | :---: |
| **`WHERE`** | Lọc từng bản ghi **trước khi** gom nhóm (`GROUP BY`). | Không |
| **`HAVING`** | Lọc trên kết quả **sau khi** đã gom nhóm. | Có |

### 3.2. Nhóm lệnh cập nhật dữ liệu (DML)
- **Thêm bản ghi:** `INSERT INTO ten_bang(cot1, cot2) VALUES (gt1, gt2);`
- **Cập nhật bản ghi:** `UPDATE ten_bang SET cot = gt_moi WHERE dieu_kien;` *(luôn có `WHERE` để tránh sửa nhầm toàn bộ bảng!)*
- **Xóa bản ghi:** `DELETE FROM ten_bang WHERE dieu_kien;`

## 4. Khái niệm và thuật ngữ cần nhớ
- **Hàm tổng hợp (Aggregate Function):** `COUNT(*)`, `SUM(cot)`, `AVG(cot)`, `MAX(cot)`, `MIN(cot)`.
- **Gom nhóm (`GROUP BY`):** Gộp các dòng có cùng giá trị ở một cột thành một nhóm để tính toán thống kê.

## 5. Ví dụ minh họa (kèm mã nguồn SQL & giải thích chi tiết)
```sql
-- Thống kê số lượng học sinh và điểm trung bình môn Tin theo từng lớp,
-- chỉ hiển thị các lớp có điểm trung bình >= 8.0
SELECT
  hs.lop,
  COUNT(hs.ma_hs) AS si_so,
  ROUND(AVG(d.diem_so), 2) AS diem_tb
FROM hoc_sinh hs
INNER JOIN diem_tin d ON hs.ma_hs = d.ma_hs
GROUP BY hs.lop
HAVING AVG(d.diem_so) >= 8.0
ORDER BY diem_tb DESC;
```
**Giải thích chi tiết:**
- `INNER JOIN` nối bảng `hoc_sinh` với `diem_tin` theo `ma_hs`.
- `GROUP BY hs.lop` gom tất cả bản ghi cùng lớp (`12A1`, `12A2`...) vào từng nhóm.
- `COUNT(hs.ma_hs)` đếm số bản ghi điểm trong mỗi lớp; `AVG(d.diem_so)` tính điểm trung bình.
- `HAVING AVG(d.diem_so) >= 8.0` lọc giữ lại những lớp có điểm trung bình từ 8.0 trở lên.

## 6. Hình ảnh và sơ đồ trực quan
```text
FROM & JOIN (Ghép bảng)
     │
     ▼
WHERE (Lọc từng dòng thô)
     │
     ▼
GROUP BY (Gom nhóm theo cột)
     │
     ▼
HAVING (Lọc theo điều kiện tổng hợp COUNT/AVG)
     │
     ▼
SELECT & ORDER BY (Hiển thị & sắp xếp kết quả)
```

## 7. Tình huống thực tế
Thủ thư trường THPT Trần Phú cần biết 5 đầu sách được học sinh mượn nhiều nhất trong học kì I để đặt mua bổ sung. Truy vấn `GROUP BY ma_sach` kết hợp `ORDER BY COUNT(*) DESC LIMIT 5` trả lời bài toán này chỉ trong 1 giây.

## 8. Lỗi học sinh thường gặp
- **Viết `WHERE AVG(diem_so) >= 8.0`:** Lỗi cú pháp SQL vì hàm tổng hợp phải đặt trong **`HAVING`**.
- **Chạy `UPDATE` hoặc `DELETE` quên `WHERE`:** Làm ghi đè hoặc xóa sạch dữ liệu của cả bảng.

## 9. Nội dung cần ghi nhớ
1. `WHERE` lọc dòng trước khi gom nhóm; `HAVING` lọc nhóm sau `GROUP BY`.
2. Luôn đảm bảo thứ tự tạo bảng cha trước, bảng con có `FOREIGN KEY` sau.
3. Khi xóa dữ liệu có khóa ngoài, cần kiểm tra xem bảng con còn bản ghi tham chiếu hay không.

## 10. Hướng dẫn tự kiểm tra
Hoàn thành câu hỏi tự kiểm tra bên dưới để ghi nhận hoàn thành bài học nhánh ICT.$MD$,
    25, 35, 1, true, true
  )
  ON CONFLICT (slug) DO UPDATE SET
    title = EXCLUDED.title,
    summary = EXCLUDED.summary,
    content_md = EXCLUDED.content_md,
    is_key_lesson = EXCLUDED.is_key_lesson,
    is_published = EXCLUDED.is_published
  RETURNING id INTO v_lesson_id;

  IF NOT EXISTS (SELECT 1 FROM public.questions WHERE lesson_id = v_lesson_id AND is_lesson_check = true) THEN
    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_topic_ict1, v_lesson_id, 'mcq', 'hieu', 'ict',
      'Trong SQL, mệnh đề nào dùng để lọc các nhóm có số lượng bản ghi `COUNT(*) > 5` sau khi đã `GROUP BY`?',
      '[{"key":"A","text":"HAVING COUNT(*) > 5"},{"key":"B","text":"WHERE COUNT(*) > 5"},{"key":"C","text":"ORDER BY COUNT(*) > 5"},{"key":"D","text":"FILTER COUNT(*) > 5"}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"A"}'::jsonb, 'Điều kiện lọc trên hàm tổng hợp (`COUNT`, `AVG`, `SUM`) bắt buộc viết trong mệnh đề `HAVING`.');

    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_topic_ict1, v_lesson_id, 'true_false_group', 'van_dung', 'ict',
      'Xét câu lệnh SQL thống kê số lượt mượn sách theo từng học sinh:\n```sql\nSELECT ma_hs, COUNT(*) AS so_luot\nFROM muon_tra\nGROUP BY ma_hs\nHAVING COUNT(*) >= 3;\n```',
      '[{"key":"a","text":"Mỗi dòng kết quả tương ứng với một mã học sinh có từ 3 lượt mượn trở lên."},{"key":"b","text":"Nếu thay HAVING bằng WHERE thì câu lệnh vẫn chạy đúng không báo lỗi."},{"key":"c","text":"AS so_luot dùng để đặt tên hiển thị (bí danh) cho cột kết quả đếm."},{"key":"d","text":"Nếu muốn sắp xếp học sinh mượn nhiều nhất lên đầu, ta thêm ORDER BY so_luot DESC ở cuối."}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"a":true,"b":false,"c":true,"d":true}'::jsonb, '- **a, c, d) Đúng.**\n- **b) Sai:** `WHERE` không chấp nhận hàm tổng hợp `COUNT(*)`.');
  END IF;

  -- ==========================================================================
  -- BÀI 8 (Chủ đề CS-2 - Định hướng CS): Tìm kiếm, Sắp xếp & Độ phức tạp (Python)
  -- ==========================================================================
  INSERT INTO public.lessons (topic_id, title, slug, summary, content_md, estimated_minutes, xp_reward, order_index, is_published, is_key_lesson)
  VALUES (
    v_topic_cs2,
    'Bài 1 (CS). Thuật toán tìm kiếm nhị phân, sắp xếp chèn và đánh giá độ phức tạp',
    'bai-1-cs-tim-kiem-nhi-phan-sap-xep-do-phuc-tap',
    'Nội dung chuyên sâu định hướng Khoa học máy tính: so sánh tìm kiếm tuần tự O(n) và tìm kiếm nhị phân O(log n), cài đặt bằng Python và phân tích độ phức tạp thời gian.',
    $MD$## 1. Mục tiêu bài học *(Định hướng Khoa học máy tính – CS)*
- Hiểu rõ điều kiện áp dụng và cơ chế chia đôi khoảng tìm kiếm của **Tìm kiếm nhị phân (Binary Search)**.
- Cài đặt và đọc hiểu được mã nguồn Python của **Tìm kiếm nhị phân** và **Sắp xếp chèn (Insertion Sort)**.
- Đánh giá được độ phức tạp thời gian theo kí hiệu **Big-O**: `O(1)`, `O(log n)`, `O(n)`, `O(n^2)`.

## 2. Kiến thức trọng tâm
> **Tìm kiếm nhị phân** chỉ áp dụng được khi dãy **đã được sắp xếp** (tăng dần hoặc giảm dần). Nhờ chia đôi không gian tìm kiếm sau mỗi bước, độ phức tạp thời gian giảm mạnh từ `O(n)` xuống còn **`O(log n)`**.

## 3. Nội dung lý thuyết chi tiết
### 3.1. So sánh Tìm kiếm tuần tự và Tìm kiếm nhị phân
| Tiêu chí | Tìm kiếm tuần tự (Linear Search) | Tìm kiếm nhị phân (Binary Search) |
| :--- | :--- | :--- |
| **Điều kiện dãy đầu vào** | Không cần sắp xếp trước. | **Bắt buộc đã sắp xếp thứ tự.** |
| **Cách thực hiện** | Duyệt lần lượt từ đầu đến cuối dãy. | So sánh với phần tử giữa `mid`, loại bỏ một nửa dãy sau mỗi bước. |
| **Độ phức tạp xấu nhất** | `O(n)` | `O(log n)` |
| **Số bước tối đa với `n = 1024`** | `1024` phép so sánh | Chỉ tối đa `10`–`11` phép so sánh! |

### 3.2. Nguyên lí Sắp xếp chèn (Insertion Sort)
- Coi phần tử đầu tiên `a[0]` là dãy con đã sắp xếp.
- Với mỗi phần tử `key = a[i]` (`i` chạy từ `1` đến `n - 1`), dịch chuyển các phần tử lớn hơn `key` ở phía trước sang phải 1 vị trí rồi chèn `key` vào đúng chỗ.
- Độ phức tạp trường hợp xấu nhất: **`O(n^2)`**; trường hợp dãy đã gần sắp xếp: **`O(n)`**.

## 4. Khái niệm và thuật ngữ cần nhớ
- **Độ phức tạp thời gian (Big-O):** Đánh giá tốc độ tăng số phép toán cơ bản khi kích thước đầu vào `n` tăng lớn.
- **Chia để trị (Divide and Conquer):** Chiến lược chia bài toán lớn thành bài toán con nhỏ hơn cùng dạng (tiêu biểu: Tìm kiếm nhị phân, Sắp xếp trộn Merge Sort).

## 5. Ví dụ minh họa (kèm mã nguồn Python & giải thích chi tiết)
```python
def tim_kiem_nhi_phan(a, x):
    left = 0
    right = len(a) - 1
    while left <= right:
        mid = (left + right) // 2
        if a[mid] == x:
            return mid          # Tìm thấy tại chỉ số mid
        elif a[mid] < x:
            left = mid + 1      # Bỏ nửa trái, tìm ở nửa phải
        else:
            right = mid - 1     # Bỏ nửa phải, tìm ở nửa trái
    return -1                   # Không tìm thấy

def sap_xep_chen(a):
    for i in range(1, len(a)):
        key = a[i]
        j = i - 1
        while j >= 0 and a[j] > key:
            a[j + 1] = a[j]
            j -= 1
        a[j + 1] = key
    return a

ds = [12, 4, 19, 7, 15]
sap_xep_chen(ds)                # ds trở thành [4, 7, 12, 15, 19]
print("Vị trí số 15:", tim_kiem_nhi_phan(ds, 15))
```
**Giải thích chi tiết:**
- Với `ds = [4, 7, 12, 15, 19]` và `x = 15`:
  - **Bước 1:** `left = 0, right = 4` → `mid = 2` (`a[2] = 12 < 15`) → cập nhật `left = 3`.
  - **Bước 2:** `left = 3, right = 4` → `mid = 3` (`a[3] = 15 == 15`) → trả về chỉ số **`3`**.
- Trong `sap_xep_chen`, vòng lặp `while` dịch các phần tử lớn hơn `key` sang phải, giữ ổn định thứ tự tương đối giữa các phần tử bằng nhau.

## 6. Hình ảnh và sơ đồ trực quan
```text
Dãy đã sắp xếp: [ 4 | 7 | 12 | 15 | 19 ]   (Tìm x = 15)
                  L       M         R
                  0       2         4
                  a[2]=12 < 15 ──► bỏ nửa trái, đặt L = 3

Khoảng còn lại:               [ 15 | 19 ]
                                L,M   R
                                 3    4
                  a[3]=15 == 15 ──► TRẢ VỀ CHỈ SỐ 3!
```

## 7. Tình huống thực tế
Khi tra cứu số báo danh của 1 thí sinh trong danh sách 1 triệu thí sinh đã sắp xếp tăng dần, tìm kiếm tuần tự có thể mất tới 1.000.000 bước, trong khi tìm kiếm nhị phân chỉ cần tối đa **20 phép so sánh** ($\log_2(10^6) \approx 20$).

## 8. Lỗi học sinh thường gặp
- **Dùng tìm kiếm nhị phân trên dãy chưa sắp xếp:** Sẽ bỏ sót phần tử dù nó có tồn tại trong dãy!
- **Viết `while left < right:` thay vì `while left <= right:`:** Bỏ sót trường hợp phần tử cần tìm nằm ở vị trí duy nhất khi `left == right`.
- **Viết `left = mid` thay vì `left = mid + 1`:** Có thể gây **vòng lặp vô hạn** khi `left` và `right` kề nhau.

## 9. Nội dung cần ghi nhớ
1. Tìm kiếm nhị phân: dãy phải **đã sắp xếp**, độ phức tạp `O(log n)`, điều kiện dừng `left <= right`.
2. Sắp xếp chèn (`Insertion Sort`): độ phức tạp xấu nhất `O(n^2)`.
3. So sánh tốc độ tăng trưởng: `O(1) < O(log n) < O(n) < O(n log n) < O(n^2)`.

## 10. Hướng dẫn tự kiểm tra
Hoàn thành câu hỏi tự kiểm tra bên dưới để ghi nhận hoàn thành bài học nhánh CS.$MD$,
    25, 35, 1, true, true
  )
  ON CONFLICT (slug) DO UPDATE SET
    title = EXCLUDED.title,
    summary = EXCLUDED.summary,
    content_md = EXCLUDED.content_md,
    is_key_lesson = EXCLUDED.is_key_lesson,
    is_published = EXCLUDED.is_published
  RETURNING id INTO v_lesson_id;

  IF NOT EXISTS (SELECT 1 FROM public.questions WHERE lesson_id = v_lesson_id AND is_lesson_check = true) THEN
    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_topic_cs2, v_lesson_id, 'mcq', 'biet', 'cs',
      'Điều kiện bắt buộc để áp dụng thuật toán **Tìm kiếm nhị phân** là gì?',
      '[{"key":"A","text":"Dãy dữ liệu phải được sắp xếp theo thứ tự tăng dần hoặc giảm dần."},{"key":"B","text":"Dãy dữ liệu phải có số lượng phần tử là số chẵn."},{"key":"C","text":"Tất cả các phần tử trong dãy phải là số nguyên dương."},{"key":"D","text":"Dãy không được chứa phần tử nhỏ hơn 0."}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"A"}'::jsonb, 'Tìm kiếm nhị phân dựa trên tính đơn điệu của dãy đã sắp xếp để loại bỏ một nửa không gian tìm kiếm ở mỗi bước.');

    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_topic_cs2, v_lesson_id, 'true_false_group', 'van_dung', 'cs',
      'Xét dãy đã sắp xếp `a = [2, 5, 8, 12, 16, 23, 38]` (7 phần tử, chỉ số từ 0 đến 6) khi chạy tìm kiếm nhị phân tìm `x = 23`:',
      '[{"key":"a","text":"Ở bước đầu tiên, chỉ số giữa mid = (0 + 6) // 2 = 3 tương ứng a[3] = 12."},{"key":"b","text":"Vì 12 < 23 nên thuật toán cập nhật left = 4 và giữ nguyên right = 6."},{"key":"c","text":"Ở bước thứ hai, mid = (4 + 6) // 2 = 5 tương ứng a[5] = 23, thuật toán kết thúc và trả về 5."},{"key":"d","text":"Độ phức tạp thời gian của thuật toán trong trường hợp xấu nhất là O(n^2)."}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"a":true,"b":true,"c":true,"d":false}'::jsonb, '- **a, b, c) Đúng:** Chỉ cần 2 bước để tìm thấy `23` tại chỉ số `5`.\n- **d) Sai:** Độ phức tạp thời gian của tìm kiếm nhị phân là `O(log n)`.');
  END IF;

  -- ==========================================================================
  -- KHUNG BÀI HỌC CHUẨN 10 MỤC CHO CÁC CHỦ ĐỀ CÒN LẠI (D, G, ICT-2, CS-1)
  -- Để giáo viên bổ sung & kiểm duyệt chuyên sâu trực tiếp trên CMS
  -- ==========================================================================
  INSERT INTO public.lessons (topic_id, title, slug, summary, content_md, estimated_minutes, xp_reward, order_index, is_published, is_key_lesson)
  VALUES
  (
    v_topic_d,
    'Bài 1. Giữ gìn tính nhân văn trong thế giới ảo và pháp luật môi trường số',
    'bai-1-giu-gin-tinh-nhan-van-the-gioi-ao',
    'Khung bài học chuẩn 10 mục CT GDPT 2018 (Chủ đề D) — giáo viên có thể mở rộng ví dụ và câu hỏi tình huống ngay trong CMS.',
    $MD$## 1. Mục tiêu bài học
- Phân tích được ưu và nhược điểm của giao tiếp qua không gian mạng.
- Thực hành ứng xử nhân văn, lịch sự, tôn trọng quyền riêng tư và bản quyền số; nhận diện các hành vi vi phạm pháp luật mạng (bắt nạt mạng, phát tán tin giả, xâm phạm dữ liệu cá nhân).

## 2. Kiến thức trọng tâm
> Giao tiếp trong không gian mạng giúp kết nối không giới hạn khoảng cách nhưng dễ thiếu tín hiệu phi ngôn ngữ và ẩn danh; do đó học sinh cần **ứng xử đồng cảm, kiểm chứng thông tin và tuân thủ Luật An ninh mạng**.

## 3. Nội dung lý thuyết chi tiết
- **Ưu điểm của giao tiếp qua mạng:** Nhanh chóng, không phụ thuộc khoảng cách địa lí, lưu trữ được lịch sử trao đổi, mở rộng cộng đồng học tập.
- **Hạn chế & rủi ro:** Dễ hiểu nhầm cảm xúc do thiếu nét mặt/giọng điệu, nguy cơ lộ thông tin cá nhân, mạo danh lừa đảo, nghiện mạng xã hội.
- **Nguyên tắc ứng xử nhân văn:** Tôn trọng người đối thoại, không bình luận miệt thị (cyberbullying), không chia sẻ thông tin chưa kiểm chứng, bảo vệ hình ảnh và dữ liệu riêng tư của bản thân và bạn bè.

## 4. Khái niệm và thuật ngữ cần nhớ
- **Bắt nạt trực tuyến (Cyberbullying):** Hành vi quấy rối, xúc phạm, cô lập người khác qua mạng xã hội hoặc tin nhắn.
- **Dấu chân số (Digital Footprint):** Dữ liệu lưu vết hoạt động trực tuyến của người dùng trên Internet.

## 5. Ví dụ minh họa
*(Khung chờ giáo viên bổ sung thêm tình huống cụ thể tại trường học qua mục **Kho nội dung → Sửa**.)*

## 6. Hình ảnh và sơ đồ trực quan
*(Giáo viên có thể tải sơ đồ quy tắc ứng xử số từ nút **Tải ảnh & chèn** trong CMS.)*

## 7. Tình huống thực tế
Khi nhận được một bài đăng có tiêu đề gây sốc về lịch thi THPT trên mạng xã hội không rõ nguồn, học sinh cần kiểm tra trên cổng thông tin chính thức của **Bộ GD&ĐT / Sở GD&ĐT** trước khi chia sẻ.

## 8. Lỗi học sinh thường gặp
- Cho rằng tài khoản ẩn danh trên mạng không phải chịu trách nhiệm pháp lí.
- Vô tình đăng tải công khai ảnh thẻ học sinh, số điện thoại, CCCD lên mạng xã hội.

## 9. Nội dung cần ghi nhớ
1. Cân nhắc trước khi bình luận và chia sẻ trên không gian mạng.
2. Bảo vệ dữ liệu cá nhân của mình và tôn trọng quyền riêng tư của người khác.
3. Báo ngay cho thầy cô, gia đình khi phát hiện dấu hiệu lừa đảo hoặc bắt nạt mạng.

## 10. Hướng dẫn tự kiểm tra
*(Giáo viên bổ sung câu hỏi tự kiểm tra cho bài học này tại nút **Kiểm tra** trong CMS.)*$MD$,
    15, 25, 1, true, false
  ),
  (
    v_topic_g,
    'Bài 1. Nhóm nghề dịch vụ và nhóm nghề quản trị trong ngành Công nghệ thông tin',
    'bai-1-nhom-nghe-dich-vu-va-quan-tri-cntt',
    'Phân biệt nhóm nghề dịch vụ (sửa chữa, bảo trì máy tính) và nhóm nghề quản trị (quản trị mạng, bảo mật hệ thống, quản trị CSDL) theo CT Tin học 12.',
    $MD$## 1. Mục tiêu bài học
- Trình bày được công việc đặc thù của **nhóm nghề dịch vụ** (kĩ thuật viên sửa chữa, bảo trì máy tính) và **nhóm nghề quản trị** (quản trị mạng, bảo mật hệ thống thông tin, quản trị và bảo trì hệ thống).
- Nêu được nhu cầu nhân lực và định hướng chọn ngành học liên quan đến Tin học ở bậc đại học/cao đẳng.

## 2. Kiến thức trọng tâm
> Ngành CNTT không chỉ có lập trình phần mềm mà còn có hai nhóm nghề thiết yếu vận hành hạ tầng số: **Nhóm nghề dịch vụ (phần cứng/phần mềm người dùng)** và **Nhóm nghề quản trị (mạng, máy chủ, an toàn thông tin)**.

## 3. Nội dung lý thuyết chi tiết
| Nhóm nghề | Công việc chính | Yêu cầu kiến thức – kĩ năng |
| :--- | :--- | :--- |
| **Dịch vụ (Sửa chữa & bảo trì máy tính)** | Lắp ráp, nâng cấp phần cứng; cài đặt hệ điều hành, phần mềm; chẩn đoán và khắc phục sự cố máy tính. | Hiểu kiến trúc máy tính, hệ điều hành, kĩ năng giao tiếp và hỗ trợ khách hàng. |
| **Quản trị (Quản trị mạng, bảo mật, hệ thống)** | Thiết lập, giám sát hạ tầng mạng và máy chủ; phân quyền, sao lưu dữ liệu; phát hiện và ngăn chặn tấn công mạng. | Kiến thức sâu về mạng máy tính, giao thức, bảo mật thông tin và tuân thủ pháp luật. |

## 4. Khái niệm và thuật ngữ cần nhớ
- **Quản trị mạng (Network Administrator):** Người chịu trách nhiệm vận hành ổn định và an toàn hạ tầng mạng tổ chức.
- **Chuyên viên an toàn thông tin (Security Specialist):** Người bảo vệ hệ thống trước rủi ro xâm nhập, mã độc, rò rỉ dữ liệu.

## 5. Ví dụ minh họa
*(Khung mở để giáo viên bổ sung thêm thông tin tuyển sinh các trường đại học CNTT tại Việt Nam.)*

## 6. Hình ảnh và sơ đồ trực quan
*(Giáo viên có thể tải sơ đồ phân nhánh nghề nghiệp CNTT trong CMS.)*

## 7. Tình huống thực tế
Một doanh nghiệp có 200 máy tính thường cần cả bộ phận **IT Helpdesk (nhóm dịch vụ)** hỗ trợ nhân viên hằng ngày lẫn **Quản trị hệ thống/mạng (nhóm quản trị)** vận hành máy chủ và tường lửa.

## 8. Lỗi học sinh thường gặp
- Nhầm lẫn công việc cài đặt phần mềm/sửa phần cứng máy cá nhân với quản trị an ninh mạng doanh nghiệp.

## 9. Nội dung cần ghi nhớ
1. Nhóm **dịch vụ**: tập trung vào bảo trì, sửa chữa, cài đặt và hỗ trợ thiết bị đầu cuối.
2. Nhóm **quản trị**: tập trung vào quản trị mạng, bảo mật hệ thống thông tin và dữ liệu tổ chức.

## 10. Hướng dẫn tự kiểm tra
*(Giáo viên bổ sung câu hỏi tự kiểm tra tại mục **Kiểm tra** trong CMS.)*$MD$,
    15, 25, 1, true, false
  ),
  (
    v_topic_ict2,
    'Bài 1 (ICT). Xây dựng trang web bằng phần mềm tạo trang web (Khung kiểm duyệt)',
    'bai-1-ict-phan-mem-tao-trang-web',
    'Khung bài học chuẩn 10 mục cho định hướng Tin học ứng dụng (12E ICT) để giáo viên bổ sung hướng dẫn thực hành trực quan (Mobirise / Google Sites).',
    $MD$## 1. Mục tiêu bài học *(Định hướng Tin học ứng dụng – ICT)*
- Nắm được quy trình chuẩn bị, thiết kế cấu trúc trang chủ, thanh điều hướng, nội dung đa phương tiện và xuất bản trang web bằng phần mềm tạo trang web.

## 2. Kiến thức trọng tâm
> Phần mềm tạo trang web (như Google Sites, Mobirise) giúp xây dựng website hoàn chỉnh qua thao tác kéo-thả theo mẫu khối nội dung mà vẫn cần tư duy bố cục rõ ràng (Header, Navigation, Main Content, Footer).

## 3. Nội dung lý thuyết chi tiết
*(Khung bài học đã chuẩn hóa theo mạch kiến thức 12E ICT — giáo viên vui lòng bổ sung ảnh chụp màn hình thao tác theo phần mềm nhà trường giảng dạy trong mục **Kho nội dung → Sửa**.)*

## 4. Khái niệm và thuật ngữ cần nhớ
- **Header (Phần đầu trang):** Chứa logo, tên trang, thanh điều hướng.
- **Navigation (Thanh điều hướng):** Giúp người dùng di chuyển giữa các trang con.
- **Footer (Chân trang):** Chứa thông tin liên hệ, bản quyền.

## 5. Ví dụ minh họa
Thiết kế website giới thiệu Câu lạc bộ Tin học Trường THPT Trần Phú gồm 3 trang: *Trang chủ*, *Hoạt động*, *Liên hệ*.

## 6. Hình ảnh và sơ đồ trực quan
```text
+------------------------------------------+
|  HEADER: Logo + Thanh điều hướng (Menu)  |
+------------------------------------------+
|  HERO BANNER: Ảnh bìa & Tiêu đề chính    |
+------------------------------------------+
|  NỘI DUNG: Các khối bài viết / Thư viện  |
+------------------------------------------+
|  FOOTER: Địa chỉ trường & Liên hệ        |
+------------------------------------------+
```

## 7. Tình huống thực tế
Học sinh lập website kỉ yếu lớp 12 nhanh chóng bằng công cụ kéo-thả và chia sẻ đường dẫn cho cả lớp xem trên điện thoại.

## 8. Lỗi học sinh thường gặp
- Chèn ảnh độ phân giải quá nặng làm trang tải chậm; thiếu liên kết quay về Trang chủ ở các trang con.

## 9. Nội dung cần ghi nhớ
1. Xác định rõ mục tiêu và sơ đồ trang (sitemap) trước khi thiết kế.
2. Đảm bảo giao diện dễ đọc trên cả máy tính và điện thoại.

## 10. Hướng dẫn tự kiểm tra
*(Giáo viên bổ sung bộ câu hỏi Đúng/Sai chuyên sâu nhánh ICT trong CMS.)*$MD$,
    20, 30, 1, true, false
  ),
  (
    v_topic_cs1,
    'Bài 1 (CS). Giới thiệu Học máy (Machine Learning) và Khoa học dữ liệu (Khung kiểm duyệt)',
    'bai-1-cs-hoc-may-va-khoa-hoc-du-lieu',
    'Khung bài học chuẩn 10 mục cho định hướng Khoa học máy tính (12F CS): học có giám sát, học không giám sát và quy trình Khoa học dữ liệu.',
    $MD$## 1. Mục tiêu bài học *(Định hướng Khoa học máy tính – CS)*
- Phân biệt được **Học có giám sát (Supervised Learning)** và **Học không giám sát (Unsupervised Learning)**.
- Trình bày được mục tiêu và các bước cơ bản trong quy trình **Khoa học dữ liệu (Data Science)**.

## 2. Kiến thức trọng tâm
> **Học máy (Machine Learning)** là nhánh cốt lõi của AI giúp máy tính tự rút ra quy luật từ dữ liệu. Học có giám sát sử dụng dữ liệu **đã gán nhãn** (phân lớp, hồi quy); học không giám sát tìm cấu trúc ẩn trên dữ liệu **chưa gán nhãn** (phân cụm).

## 3. Nội dung lý thuyết chi tiết
| Loại Học máy | Dữ liệu huấn luyện | Bài toán tiêu biểu |
| :--- | :--- | :--- |
| **Học có giám sát** | Có nhãn đầu ra biết trước | Phân loại thư rác (spam/không spam), dự báo điểm thi/giá nhà (hồi quy). |
| **Học không giám sát** | Không có nhãn | Phân cụm khách hàng có hành vi tương đồng, gợi ý nhóm sở thích. |

## 4. Khái niệm và thuật ngữ cần nhớ
- **Tập huấn luyện (Training set) & Tập kiểm thử (Test set):** Tách dữ liệu để huấn luyện mô hình và đánh giá khách quan độ chính xác trên dữ liệu mới.
- **Khoa học dữ liệu (Data Science):** Lĩnh vực liên ngành (Toán – Thống kê, Tin học, Tri thức miền) nhằm khai phá tri thức từ dữ liệu lớn.

## 5. Ví dụ minh họa
*(Khung mở để giáo viên bổ sung thêm ví dụ phân tích dữ liệu điểm thi bằng bảng tính/Python.)*

## 6. Hình ảnh và sơ đồ trực quan
```text
Thu thập dữ liệu ─► Làm sạch & Tiền xử lí ─► Huấn luyện mô hình ─► Đánh giá ─► Ứng dụng
```

## 7. Tình huống thực tế
Ứng dụng nghe nhạc phân cụm người dùng có gu âm nhạc giống nhau (học không giám sát) để đề xuất danh sách bài hát mới phù hợp.

## 8. Lỗi học sinh thường gặp
- Nhầm bài toán **phân loại (classification — có nhãn)** với **phân cụm (clustering — không nhãn)**.
- Đánh giá mô hình trên chính dữ liệu đã dùng để huấn luyện (dẫn tới học vẹt / overfitting).

## 9. Nội dung cần ghi nhớ
1. Học có giám sát dùng dữ liệu **có nhãn**; học không giám sát dùng dữ liệu **không nhãn**.
2. Chất lượng dữ liệu (làm sạch, đủ đại diện) quyết định chất lượng mô hình học máy.

## 10. Hướng dẫn tự kiểm tra
*(Giáo viên bổ sung câu hỏi Đúng/Sai chuyên sâu nhánh CS trong CMS.)*$MD$,
    20, 30, 1, true, false
  )
  ON CONFLICT (slug) DO UPDATE SET
    title = EXCLUDED.title,
    summary = EXCLUDED.summary,
    content_md = EXCLUDED.content_md,
    is_published = EXCLUDED.is_published;
END $$;

-- ============================================================================
-- 0010_topics_by_grade_level.sql
-- Phân loại chủ đề theo lớp (10 / 11 / 12) để học sinh dễ học theo mạch kiến thức:
--   * Thêm cột topics.grade_level
--   * Đổi mã chủ đề sang dạng <lớp>-<chủ đề>[-<nhánh>] (vd 12-F, 11-F-ICT, 10-F)
--   * Tách chủ đề ICT-1 cũ: chỉ giữ phần "Thực hành tạo & khai thác CSDL" (lớp 11),
--     bỏ phần "Kết nối thiết bị số" theo quyết định của chủ dự án
--   * order_index đánh liên tục: lớp 12 → 11 → 10 (các truy vấn ORDER BY order_index
--     sẵn có vẫn hiển thị đúng thứ tự)
-- Chạy lại nhiều lần an toàn (idempotent): mỗi dòng khớp theo mã cũ HOẶC mã mới.
-- ============================================================================

-- 1. Cột lớp của chủ đề
ALTER TABLE public.topics
  ADD COLUMN IF NOT EXISTS grade_level smallint NOT NULL DEFAULT 12;

DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM pg_constraint
    WHERE conname = 'topics_grade_level_check' AND conrelid = 'public.topics'::regclass
  ) THEN
    ALTER TABLE public.topics
      ADD CONSTRAINT topics_grade_level_check CHECK (grade_level IN (10, 11, 12));
  END IF;
END;
$$;

CREATE INDEX IF NOT EXISTS idx_topics_grade_order
  ON public.topics(grade_level, order_index) WHERE is_published = true;

-- 2. Đổi mã, tên, slug, lớp, thứ tự của 11 chủ đề GDPT 2018
WITH mapping (old_code, new_code, grade_level, track, title, slug, description, icon, order_index) AS (
  VALUES
    -- Lớp 12
    ('A',     '12-A',     12, 'common'::public.topic_track,
     'Máy tính và xã hội tri thức: Trí tuệ nhân tạo (AI)',
     'lop-12-a-tri-tue-nhan-tao',
     'Khái niệm AI, đặc trưng, phân loại AI hẹp/AI tổng quát, ứng dụng điển hình và cảnh báo rủi ro (Tin học 12 - Chủ đề A).',
     'brain', 1),
    ('B',     '12-B',     12, 'common'::public.topic_track,
     'Mạng máy tính và Internet: Thiết bị & Giao thức mạng',
     'lop-12-b-mang-may-tinh-internet',
     'Thiết bị mạng (Hub, Switch, Router, Modem, WAP), giao thức TCP/IP, địa chỉ IP và chia sẻ tài nguyên mạng (Tin học 12 - Chủ đề B).',
     'network', 2),
    ('D',     '12-D',     12, 'common'::public.topic_track,
     'Đạo đức, pháp luật và văn hóa trong môi trường số',
     'lop-12-d-dao-duc-moi-truong-so',
     'Giao tiếp nhân văn trong không gian mạng, bảo vệ dữ liệu cá nhân, bản quyền số và phòng tránh rủi ro trực tuyến (Tin học 12 - Chủ đề D).',
     'shield', 3),
    ('F',     '12-F',     12, 'common'::public.topic_track,
     'Tạo trang web với HTML và CSS',
     'lop-12-f-html-css',
     'Cấu trúc văn bản HTML, liên kết, danh sách, bảng, biểu mẫu và định dạng giao diện, bố cục bằng CSS (Tin học 12 - Chủ đề F).',
     'code', 4),
    ('G',     '12-G',     12, 'common'::public.topic_track,
     'Hướng nghiệp với Tin học',
     'lop-12-g-huong-nghiep-tin-hoc',
     'Nhóm nghề dịch vụ (sửa chữa, bảo trì máy tính) và nhóm nghề quản trị trong ngành CNTT, yêu cầu năng lực và đào tạo (Tin học 12 - Chủ đề G).',
     'briefcase', 5),
    ('ICT-2', '12-F-ICT', 12, 'ict'::public.topic_track,
     'Thực hành tạo trang web bằng phần mềm',
     'lop-12-f-ict-phan-mem-tao-trang-web',
     'Định hướng Tin học ứng dụng: xây dựng trang web bằng phần mềm tạo web, bố cục, chèn nội dung đa phương tiện và xuất bản (Tin học 12 - Chủ đề F, ICT).',
     'layout', 6),
    ('CS-1',  '12-F-CS',  12, 'cs'::public.topic_track,
     'Học máy, Khoa học dữ liệu & Mô phỏng',
     'lop-12-f-cs-hoc-may-khdl-mo-phong',
     'Định hướng Khoa học máy tính: giới thiệu Học máy (có giám sát/không giám sát), Khoa học dữ liệu và phần mềm mô phỏng (Tin học 12 - Chủ đề F, CS).',
     'cpu', 7),
    -- Lớp 11
    ('CSDL',  '11-F',     11, 'common'::public.topic_track,
     'Cơ sở dữ liệu quan hệ và ngôn ngữ SQL',
     'lop-11-f-csdl-quan-he-sql',
     'Mô hình CSDL quan hệ, khóa chính, khóa ngoài, toàn vẹn tham chiếu và các câu lệnh truy vấn SQL cơ bản (Tin học 11 - Chủ đề F).',
     'database', 8),
    ('ICT-1', '11-F-ICT', 11, 'ict'::public.topic_track,
     'Thực hành tạo và khai thác CSDL',
     'lop-11-f-ict-thuc-hanh-csdl',
     'Định hướng Tin học ứng dụng: thực hành tạo bảng, thiết lập khóa và liên kết, cập nhật và truy vấn thống kê trên CSDL quản lí (Tin học 11 - Chủ đề F, ICT).',
     'monitor', 9),
    ('CS-2',  '11-F-CS',  11, 'cs'::public.topic_track,
     'Kĩ thuật lập trình, Cấu trúc dữ liệu & Thuật toán',
     'lop-11-f-cs-ky-thuat-lap-trinh-thuat-toan',
     'Định hướng Khoa học máy tính: thiết kế mô-đun, cấu trúc dữ liệu (mảng, danh sách liên kết, ngăn xếp, hàng đợi), tìm kiếm, sắp xếp, đệ quy và độ phức tạp (Tin học 11 - Chủ đề F, CS).',
     'binary', 10),
    -- Lớp 10
    ('LT',    '10-F',     10, 'common'::public.topic_track,
     'Lập trình cơ bản với Python',
     'lop-10-f-lap-trinh-python',
     'Biến, kiểu dữ liệu, cấu trúc rẽ nhánh, vòng lặp, danh sách, xâu kí tự và hàm trong Python (Tin học 10 - Chủ đề F).',
     'terminal', 11)
)
UPDATE public.topics AS t
SET
  code        = m.new_code,
  grade_level = m.grade_level,
  track       = m.track,
  title       = m.title,
  slug        = m.slug,
  description = m.description,
  icon        = m.icon,
  order_index = m.order_index
FROM mapping AS m
WHERE t.code IN (m.old_code, m.new_code);

-- ============================================================================
-- 0011_full_gdpt2018_theory_with_infographics.sql
-- Bổ sung trọn bộ lý thuyết chuyên sâu từ tài liệu ôn thi GDPT 2018 (16 bài học
-- đầy đủ 10 mục cho toàn bộ 11 chủ đề phân theo lớp 12 / 11 / 10: 7 Phần chung,
-- 2 ICT, 2 CS) kèm bộ hình ảnh Infographic trực quan & câu hỏi tự kiểm tra
-- (MCQ + Đúng/Sai 4 ý). Chạy lại nhiều lần an toàn (idempotent).
-- ============================================================================

DO $$
DECLARE
  v_topic_a     uuid;
  v_topic_b     uuid;
  v_topic_d     uuid;
  v_topic_f     uuid;
  v_topic_csdl  uuid;
  v_topic_lt    uuid;
  v_topic_g     uuid;
  v_topic_ict1  uuid;
  v_topic_ict2  uuid;
  v_topic_cs1   uuid;
  v_topic_cs2   uuid;

  v_lesson_id   uuid;
  v_q_id        uuid;
BEGIN
  -- Tương thích cả mã mới theo lớp (0010_topics_by_grade_level.sql) và mã cũ (0009)
  SELECT id INTO v_topic_a    FROM public.topics WHERE code IN ('12-A', 'A') LIMIT 1;
  SELECT id INTO v_topic_b    FROM public.topics WHERE code IN ('12-B', 'B') LIMIT 1;
  SELECT id INTO v_topic_d    FROM public.topics WHERE code IN ('12-D', 'D') LIMIT 1;
  SELECT id INTO v_topic_f    FROM public.topics WHERE code IN ('12-F', 'F') LIMIT 1;
  SELECT id INTO v_topic_g    FROM public.topics WHERE code IN ('12-G', 'G') LIMIT 1;
  SELECT id INTO v_topic_ict2 FROM public.topics WHERE code IN ('12-F-ICT', 'ICT-2') LIMIT 1;
  SELECT id INTO v_topic_cs1  FROM public.topics WHERE code IN ('12-F-CS', 'CS-1') LIMIT 1;
  SELECT id INTO v_topic_csdl FROM public.topics WHERE code IN ('11-F', 'CSDL') LIMIT 1;
  SELECT id INTO v_topic_ict1 FROM public.topics WHERE code IN ('11-F-ICT', 'ICT-1') LIMIT 1;
  SELECT id INTO v_topic_cs2  FROM public.topics WHERE code IN ('11-F-CS', 'CS-2') LIMIT 1;
  SELECT id INTO v_topic_lt   FROM public.topics WHERE code IN ('10-F', 'LT') LIMIT 1;

  -- ==========================================================================
  -- 1. CẬP NHẬT INFOGRAPHIC & BỔ SUNG KIẾN THỨC TÀI LIỆU CHO 8 BÀI ĐÃ CÓ
  -- ==========================================================================

  -- 1A. Chủ đề 12-A - Bài 1 (Bổ sung lịch sử Dartmouth 1956, Phép thử Turing 1950 + Infographic AI)
  UPDATE public.lessons
  SET content_md = regexp_replace(
    content_md,
    E'## 6\\. Hình ảnh và sơ đồ trực quan\\r?\\n```text',
    E'## 6. Hình ảnh và sơ đồ trực quan\n![Infographic Trí tuệ nhân tạo: 5 đặc trưng cốt lõi và so sánh AI hẹp (ANI) với AI tổng quát (AGI)](/infographics/infographic-ai.jpg)\n\n*Ghi chú lịch sử cần nhớ (theo tài liệu ôn thi):* Thuật ngữ **Trí tuệ nhân tạo (AI)** chính thức được đề xuất tại **Hội thảo khoa học Dartmouth năm 1956** (John McCarthy). Trước đó, năm **1950**, Alan Turing đề xuất **Phép thử Turing (Turing Test)** nhằm đánh giá khả năng thể hiện hành vi thông minh như con người của máy tính.\n\n```text'
  )
  WHERE slug = 'bai-1-gioi-thieu-tri-tue-nhan-tao-ai'
    AND content_md NOT LIKE '%infographic-ai.jpg%';

  -- 1B. Chủ đề 12-B - Bài 1 (Gắn Infographic Mạng & TCP/IP + Quy trình gửi/nhận gói tin)
  UPDATE public.lessons
  SET content_md = regexp_replace(
    content_md,
    E'## 6\\. Hình ảnh và sơ đồ trực quan\\r?\\n```text',
    E'## 6. Hình ảnh và sơ đồ trực quan\n![Infographic Thiết bị mạng thông dụng (Modem, Router, Switch, Access Point) và bộ giao thức TCP/IP](/infographics/infographic-network.jpg)\n\n*Quy trình hoạt động của giao thức mạng (theo tài liệu ôn tập):*\n- **Trên thiết bị gửi:** Đóng gói dữ liệu → Xác định địa chỉ IP đích → Xác định địa chỉ MAC → Truyền gói dữ liệu qua đường truyền.\n- **Trên thiết bị nhận:** Tiếp nhận gói dữ liệu → Kiểm tra địa chỉ MAC → Kiểm tra địa chỉ IP → Kiểm tra lỗi/sắp xếp lại (TCP) → Giải nén dữ liệu.\n\n```text'
  )
  WHERE slug = 'bai-1-thiet-bi-mang-va-giao-thuc-tcp-ip'
    AND content_md NOT LIKE '%infographic-network.jpg%';

  -- 1C. Chủ đề 12-F - Bài 1 (Gắn Infographic Cây DOM & Cấu trúc HTML5)
  UPDATE public.lessons
  SET content_md = regexp_replace(
    content_md,
    E'## 6\\. Hình ảnh và sơ đồ trực quan\\r?\\n```text',
    E'## 6. Hình ảnh và sơ đồ trực quan\n![Infographic Cấu trúc cây DOM HTML5 và bố cục ngữ nghĩa trang web](/infographics/infographic-html-dom.jpg)\n\n```text'
  )
  WHERE slug = 'bai-1-cau-truc-html-lien-ket-bang-bieu-mau'
    AND content_md NOT LIKE '%infographic-html-dom.jpg%';

  -- 1D. Chủ đề 12-F - Bài 2 -> đẩy order_index = 3 (vì bổ sung Bài 2 đa phương tiện & khung ngữ nghĩa) + gắn Infographic CSS Box Model
  UPDATE public.lessons
  SET
    title = 'Bài 3. Định dạng trang web với CSS: Bộ chọn, Mô hình hộp và Độ ưu tiên',
    order_index = 3,
    content_md = regexp_replace(
      content_md,
      E'## 6\\. Hình ảnh và sơ đồ trực quan\\r?\\n```text',
      E'## 6. Hình ảnh và sơ đồ trực quan\n![Infographic Mô hình hộp CSS Box Model và Tháp độ ưu tiên bộ chọn CSS](/infographics/infographic-css-box-model.jpg)\n\n```text'
    )
  WHERE slug = 'bai-2-dinh-dang-css-bo-chon-box-model'
    AND content_md NOT LIKE '%infographic-css-box-model.jpg%';

  -- 1E. Chủ đề 11-F - Bài 1 (Gắn Infographic ERD & SQL Pipeline)
  UPDATE public.lessons
  SET content_md = regexp_replace(
    content_md,
    E'## 6\\. Hình ảnh và sơ đồ trực quan\\r?\\n```text',
    E'## 6. Hình ảnh và sơ đồ trực quan\n![Infographic Sơ đồ quan hệ khóa chính – khóa ngoài và thứ tự thực thi câu lệnh SQL](/infographics/infographic-sql-erd.jpg)\n\n```text'
  )
  WHERE slug = 'bai-1-csdl-quan-he-khoa-va-sql-co-ban'
    AND content_md NOT LIKE '%infographic-sql-erd.jpg%';

  -- 1F. Chủ đề 10-F - Bài 1 (Gắn Infographic Python cơ bản)
  UPDATE public.lessons
  SET content_md = regexp_replace(
    content_md,
    E'## 6\\. Hình ảnh và sơ đồ trực quan\\r?\\n```text',
    E'## 6. Hình ảnh và sơ đồ trực quan\n![Infographic Tổng hợp cấu trúc điều khiển, vòng lặp range, chỉ số danh sách và hàm trong Python](/infographics/infographic-python-basics.jpg)\n\n```text'
  )
  WHERE slug = 'bai-1-cau-truc-dieu-khien-list-ham-python'
    AND content_md NOT LIKE '%infographic-python-basics.jpg%';

  -- 1G. Chủ đề 11-F-ICT - Bài 1 (Gắn Infographic SQL & ERD)
  UPDATE public.lessons
  SET content_md = regexp_replace(
    content_md,
    E'## 6\\. Hình ảnh và sơ đồ trực quan\\r?\\n```text',
    E'## 6. Hình ảnh và sơ đồ trực quan\n![Infographic Quy trình xử lí truy vấn tổng hợp GROUP BY và HAVING trong SQL](/infographics/infographic-sql-erd.jpg)\n\n```text'
  )
  WHERE slug = 'bai-1-ict-thiet-ke-va-khai-thac-csdl-quan-li'
    AND content_md NOT LIKE '%infographic-sql-erd.jpg%';

  -- 1H. Chủ đề 11-F-CS - Bài 1 (Gắn Infographic Tìm kiếm nhị phân & Big-O)
  UPDATE public.lessons
  SET content_md = regexp_replace(
    content_md,
    E'## 6\\. Hình ảnh và sơ đồ trực quan\\r?\\n```text',
    E'## 6. Hình ảnh và sơ đồ trực quan\n![Infographic Cơ chế chia đôi Tìm kiếm nhị phân O(log n) và Đồ thị tăng trưởng độ phức tạp Big-O](/infographics/infographic-algorithms-bigo.jpg)\n\n```text'
  )
  WHERE slug = 'bai-1-cs-tim-kiem-nhi-phan-sap-xep-do-phuc-tap'
    AND content_md NOT LIKE '%infographic-algorithms-bigo.jpg%';

  -- ==========================================================================
  -- 2. BỔ SUNG CÁC BÀI HỌC CHUYÊN SÂU MỚI TỪ TÀI LIỆU ÔN THI GDPT 2018
  -- ==========================================================================

  -- 2A. Chủ đề 12-A - Bài 2: Ứng dụng điển hình của AI và Cảnh báo rủi ro trong xã hội số
  INSERT INTO public.lessons (topic_id, title, slug, summary, content_md, estimated_minutes, xp_reward, order_index, is_published, is_key_lesson)
  VALUES (
    v_topic_a,
    'Bài 2. Ứng dụng điển hình của AI và Cảnh báo rủi ro trong xã hội số',
    'bai-2-ung-dung-va-canh-bao-rui-ro-ai',
    'Hệ thống hóa các lĩnh vực ứng dụng AI nổi bật (Thị giác máy tính, NLP, y tế, giáo dục, nông nghiệp thông minh) và phân tích các cảnh báo rủi ro (vi phạm quyền riêng tư, thiên lệch dữ liệu, Deepfake, mất việc làm, an toàn).',
    $MD$## 1. Mục tiêu bài học
- Nêu được các lĩnh vực đời sống và khoa học công nghệ đang phát triển mạnh mẽ nhờ thành tựu của **Trí tuệ nhân tạo (AI)**.
- Nhận biết được các nhánh ứng dụng phổ biến: **Thị giác máy tính (Computer Vision)**, **Xử lí ngôn ngữ tự nhiên (NLP)**, **Điều khiển tự động & Robotics**.
- Phân tích được các **cảnh báo rủi ro và thách thức đạo đức** khi ứng dụng AI trong đời sống (quyền riêng tư, Deepfake, thiên lệch thuật toán, lệ thuộc công nghệ, dịch chuyển việc làm).

## 2. Kiến thức trọng tâm
> AI mang lại bước đột phá lớn trong **y tế, giáo dục, tài chính, giao thông, nông nghiệp thông minh và an ninh**, nhưng đồng thời đặt ra nhiều **cảnh báo rủi ro** đòi hỏi con người phải kiểm soát chặt chẽ về **an toàn, minh bạch, quyền riêng tư và trách nhiệm pháp lí**.

## 3. Nội dung lý thuyết chi tiết
### 3.1. Các lĩnh vực ứng dụng điển hình của AI
| Lĩnh vực | Ứng dụng cụ thể | Nhánh kĩ thuật AI chủ đạo |
| :--- | :--- | :--- |
| **An ninh & Xác thực** | Nhận dạng khuôn mặt mở khóa điện thoại, xác minh danh tính tại sân bay, phát hiện giao dịch gian lận. | Thị giác máy tính (Computer Vision) & Học máy |
| **Y tế** | Hỗ trợ đọc ảnh X-quang/MRI phát hiện sớm khối u, dự đoán nguy cơ bệnh, hỗ trợ nghiên cứu dược phẩm. | Học sâu (Deep Learning) & Thị giác máy tính |
| **Giáo dục & Giao tiếp** | Dịch tự động đa ngôn ngữ, chuyển giọng nói thành văn bản, trợ lí học tập cá nhân hóa. | Xử lí ngôn ngữ tự nhiên (NLP) & AI tạo sinh |
| **Giao thông & Công nghiệp** | Xe tự hành nhận diện biển báo/vật cản, robot phân loại sản phẩm, tối ưu tuyến đường vận tải. | Điều khiển tự động & Học tăng cường |
| **Nông nghiệp thông minh** | Hệ thống tưới tiêu tự động theo cảm biến độ ẩm, máy bay không người lái phân tích sâu bệnh trên cây trồng. | Cảm biến IoT & Thị giác máy tính |

### 3.2. Các cảnh báo rủi ro của AI cần nắm vững
1. **Rủi ro về quyền riêng tư và bảo mật dữ liệu:** Các hệ thống AI thu thập lượng dữ liệu cá nhân khổng lồ (giọng nói, khuôn mặt, hành vi tiêu dùng); nếu lộ lọt hoặc bị khai thác trái phép sẽ xâm phạm nghiêm trọng quyền riêng tư.
2. **Thông tin sai lệch, ảo giác AI và Deepfake:** AI tạo sinh có thể tạo văn bản sai sự thật nghe rất thuyết phục (*hallucination*), hoặc giả mạo khuôn mặt, giọng nói (**Deepfake**) để lừa đảo chiếm đoạt tài sản, bôi nhọ danh dự.
3. **Thiên lệch thuật toán (AI Bias) và thiếu minh bạch:** Nếu tập dữ liệu huấn luyện mang định kiến hoặc mất cân bằng, AI có thể đưa ra quyết định thiếu công bằng trong tuyển dụng, tín dụng hay xét duyệt hồ sơ.
4. **Tác động tới việc làm và sự lệ thuộc công nghệ:** Các công việc lặp đi lặp lại dễ bị tự động hóa thay thế; nếu học sinh lạm dụng AI làm bài hộ sẽ suy giảm năng lực tư duy phản biện và sáng tạo.
5. **Rủi ro an toàn và trách nhiệm pháp lí:** Khi xe tự hành hoặc hệ thống hỗ trợ y tế gặp lỗi, bản thân AI **không có tư cách pháp nhân** nên không thể tự chịu trách nhiệm pháp lí; trách nhiệm luôn thuộc về tổ chức, nhà phát triển và người vận hành.

## 4. Khái niệm và thuật ngữ cần nhớ
- **Thị giác máy tính (Computer Vision):** Lĩnh vực giúp máy tính phân tích, nhận diện nội dung từ hình ảnh và video.
- **Xử lí ngôn ngữ tự nhiên (NLP):** Lĩnh vực giúp máy tính hiểu, dịch thuật, chuyển đổi giọng nói ↔ văn bản và đối thoại tự nhiên.
- **Deepfake:** Công nghệ học sâu tạo ra hình ảnh, âm thanh hoặc video giả mạo chân dung/giọng nói của một người như thật.
- **Thiên lệch dữ liệu (Data Bias):** Hiện tượng dữ liệu huấn luyện không đại diện đầy đủ hoặc chứa định kiến, làm kết quả dự đoán của AI bị sai lệch.

## 5. Ví dụ minh họa
- **Tình huống sử dụng AI có trách nhiệm trong học tập:**
  - *Cách dùng đúng:* Nhờ công cụ AI giải thích một khái niệm khó trong SQL, tạo thêm câu hỏi luyện tập, rồi tự đối chiếu lại với sách giáo khoa Tin học 12.
  - *Cách dùng sai:* Sao chép nguyên văn câu trả lời do AI sinh ra mà không kiểm chứng thông tin, nguồn trích dẫn và đạo văn trong bài tập nộp cho giáo viên.

## 6. Hình ảnh và sơ đồ trực quan
![Infographic Tổng quan Trí tuệ nhân tạo và các nhánh ứng dụng tiêu biểu](/infographics/infographic-ai.jpg)

## 7. Tình huống thực tế
Một kẻ lừa đảo dùng công nghệ **Deepfake** cắt ghép khuôn mặt và giả giọng nói của người thân để gọi video vay tiền khẩn cấp qua mạng xã hội. Để phòng tránh, học sinh cần nhận diện dấu hiệu bất thường (hình ảnh hơi giật ở vùng miệng/mắt, âm thanh thiếu tự nhiên) và **gọi điện thoại trực tiếp qua số di động đã lưu** để xác minh trước khi chuyển tiền.

## 8. Lỗi học sinh thường gặp
- **Tin tuyệt đối vào câu trả lời của chatbot AI:** AI tạo sinh dự đoán từ ngữ theo xác suất nên vẫn có thể tạo ra thông tin, số liệu hoặc đoạn mã sai (*ảo giác AI*).
- **Cho rằng AI có thể tự chịu trách nhiệm pháp lí hoặc thay thế hoàn toàn bác sĩ/giáo viên:** AI là công cụ hỗ trợ ra quyết định; phán quyết cuối cùng và trách nhiệm đạo đức, pháp lí luôn thuộc về con người.

## 9. Nội dung cần ghi nhớ
1. Thị giác máy tính xử lí ảnh/video; NLP xử lí văn bản/giọng nói; Robotics/Điều khiển tự động vận hành máy móc thông minh.
2. 5 nhóm rủi ro lớn của AI: quyền riêng tư dữ liệu, tin giả/Deepfake, thiên lệch thuật toán, dịch chuyển việc làm/lệ thuộc công nghệ, an toàn & trách nhiệm pháp lí.
3. Sử dụng AI có trách nhiệm: luôn kiểm chứng thông tin, bảo vệ dữ liệu cá nhân và tôn trọng bản quyền.

## 10. Hướng dẫn tự kiểm tra
Hoàn thành 3 câu hỏi tự kiểm tra bên dưới để ghi nhận hoàn thành bài học.$MD$,
    20, 30, 2, true, false
  )
  ON CONFLICT (slug) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    title = EXCLUDED.title,
    summary = EXCLUDED.summary,
    content_md = EXCLUDED.content_md,
    estimated_minutes = EXCLUDED.estimated_minutes,
    xp_reward = EXCLUDED.xp_reward,
    order_index = EXCLUDED.order_index,
    is_published = EXCLUDED.is_published,
    is_key_lesson = EXCLUDED.is_key_lesson
  RETURNING id INTO v_lesson_id;

  IF NOT EXISTS (SELECT 1 FROM public.questions WHERE lesson_id = v_lesson_id AND is_lesson_check = true) THEN
    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_topic_a, v_lesson_id, 'mcq', 'biet', 'common',
      'Kĩ thuật AI tạo ra video hoặc giọng nói giả mạo giống như thật nhằm mạo danh người khác thường được gọi là gì?',
      '[{"key":"A","text":"Deepfake"},{"key":"B","text":"Firewall"},{"key":"C","text":"Router"},{"key":"D","text":"Compiler"}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"A"}'::jsonb, 'Deepfake kết hợp học sâu (Deep Learning) để tổng hợp khuôn mặt, biểu cảm hoặc giọng nói giả mạo, là một trong những rủi ro phổ biến cần cảnh giác.');

    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_topic_a, v_lesson_id, 'mcq', 'biet', 'common',
      'Lĩnh vực nghiên cứu nào của AI giúp máy tính chuyển đổi giọng nói thành văn bản và dịch thuật tự động?',
      '[{"key":"A","text":"Xử lí ngôn ngữ tự nhiên (NLP)"},{"key":"B","text":"Thị giác máy tính (Computer Vision)"},{"key":"C","text":"Quản trị cơ sở dữ liệu"},{"key":"D","text":"Thiết kế mạch phần cứng"}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"A"}'::jsonb, 'Xử lí ngôn ngữ tự nhiên (NLP) chuyên giải quyết các bài toán hiểu văn bản, dịch máy và nhận dạng/tổng hợp tiếng nói.');

    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_topic_a, v_lesson_id, 'true_false_group', 'hieu', 'common',
      'Xét các phát biểu về ứng dụng và cảnh báo rủi ro của Trí tuệ nhân tạo (AI):',
      '[{"key":"a","text":"Nhận dạng chữ viết tay và nhận dạng khuôn mặt là các ứng dụng điển hình của Thị giác máy tính."},{"key":"b","text":"Nếu dữ liệu huấn luyện bị mất cân bằng hoặc chứa định kiến, mô hình AI có thể đưa ra dự đoán thiên lệch."},{"key":"c","text":"Mọi thông tin do chatbot AI tạo ra đều chính xác tuyệt đối nên học sinh không cần kiểm chứng lại."},{"key":"d","text":"AI có thể tự chịu trách nhiệm pháp lí hoàn toàn thay con người khi xảy ra sự cố y khoa."}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"a":true,"b":true,"c":false,"d":false}'::jsonb, E'- **a, b) Đúng.**\n- **c) Sai:** Chatbot AI tạo sinh vẫn có thể mắc lỗi "ảo giác AI", cần luôn kiểm chứng bằng nguồn tin cậy.\n- **d) Sai:** AI không có tư cách pháp nhân nên không thể tự chịu trách nhiệm pháp lí.');
  END IF;

  -- 2B. Chủ đề B - Bài 2: Chức năng mạng của HĐH & Thiết bị di động
  INSERT INTO public.lessons (topic_id, title, slug, summary, content_md, estimated_minutes, xp_reward, order_index, is_published, is_key_lesson)
  VALUES (
    v_topic_b,
    'Bài 2. Chia sẻ tài nguyên mạng trong Hệ điều hành và Kết nối thiết bị di động',
    'bai-2-chia-se-tai-nguyen-mang-va-thiet-bi-di-dong',
    'Thực hành chức năng mạng của hệ điều hành Windows (chia sẻ thư mục, phân quyền Read/Change/Full Control, chia sẻ máy in LAN) và kết nối mạng cho điện thoại/tablet.',
    $MD$## 1. Mục tiêu bài học
- Biết sử dụng các chức năng mạng của hệ điều hành để **chia sẻ tệp, thư mục và máy in** trong mạng cục bộ (LAN).
- Phân biệt rõ 3 mức phân quyền chia sẻ thư mục: **Read**, **Change**, **Full Control**.
- Biết cách kết nối thiết bị di động vào mạng máy tính qua **Wi-Fi**, **cáp chuyển đổi USB-C sang LAN (RJ45)** và phát điểm truy cập di động (**Mobile Hotspot**).

## 2. Kiến thức trọng tâm
> Để chia sẻ an toàn một thư mục dữ liệu trong mạng LAN của lớp học mà chỉ cho các máy khác **xem và sao chép, không được sửa hay xóa**, giáo viên cần chọn mức phân quyền **`Read`**.

## 3. Nội dung lý thuyết chi tiết
### 3.1. Các bước chia sẻ thư mục và máy in trong mạng LAN (Windows)
1. **Bật tính năng khám phá mạng & chia sẻ:** Mở *Network and Sharing Center* → *Change advanced sharing settings* → bật **Turn on network discovery** và **Turn on file and printer sharing**.
2. **Chia sẻ thư mục:** Nháy chuột phải vào thư mục → *Properties* → thẻ *Sharing* → *Advanced Sharing* → tích **Share this folder** → bấm **Permissions** để phân quyền.
3. **Chia sẻ máy in mạng:** Mở *Settings* → *Printers & scanners* → chọn máy in → *Printer properties* → thẻ *Sharing* → tích **Share this printer**.

### 3.2. Phân biệt 3 mức phân quyền chia sẻ (Share Permissions)
| Mức quyền | Xem & Sao chép tệp | Sửa & Tạo tệp mới | Xóa tệp | Đổi quyền truy cập |
| :--- | :---: | :---: | :---: | :---: |
| **Read** | Có | Không | Không | Không |
| **Change** | Có | Có | Có | Không |
| **Full Control** | Có | Có | Có | Có |

### 3.3. Kết nối mạng cho thiết bị thông minh
- **Qua Wi-Fi:** Mở *Settings → Wi-Fi*, chọn đúng tên mạng (SSID) của Access Point và nhập mật khẩu bảo mật (WPA2/WPA3).
- **Qua cáp chuyển đổi USB-C sang LAN (RJ45):** Dùng khi khu vực không có Wi-Fi hoặc cần đường truyền có dây ổn định tốc độ cao cho máy tính bảng/điện thoại có cổng USB-C.
- **Điểm truy cập di động (Mobile Hotspot):** Biến điện thoại đang có kết nối 4G/5G thành điểm phát Wi-Fi tạm thời cho laptop.

## 4. Khái niệm và thuật ngữ cần nhớ
- **Network Discovery:** Chức năng cho phép máy tính nhìn thấy và được nhìn thấy bởi các máy khác trong cùng mạng LAN.
- **Permissions (Phân quyền):** Cơ chế kiểm soát người dùng mạng được làm gì (đọc, sửa, xóa) trên tài nguyên được chia sẻ.
- **Mobile Hotspot:** Tính năng chia sẻ kết nối Internet di động từ điện thoại sang thiết bị khác qua Wi-Fi.

## 5. Ví dụ minh họa
**Tình huống phòng thực hành:** Giáo viên muốn chia sẻ thư mục `De_On_Thi_Tin12` từ máy chủ cho 30 máy học sinh tải đề về làm nhưng **ngăn học sinh lỡ tay xóa mất đề gốc**.
- **Cách thiết lập chuẩn:** Trong *Advanced Sharing → Permissions*, chọn nhóm `Everyone` và **chỉ đánh dấu chọn `Read`** (bỏ chọn `Change` và `Full Control`).

## 6. Hình ảnh và sơ đồ trực quan
![Infographic Kết nối mạng LAN, chia sẻ máy in và truy cập không dây Access Point](/infographics/infographic-network.jpg)

## 7. Tình huống thực tế
Khi học sinh chia sẻ máy in từ máy tính A sang máy tính B trong cùng mạng LAN nhưng máy B không in được khi máy A đã tắt nguồn. Nguyên nhân: máy in đang cắm trực tiếp vào máy A qua USB nên **máy A phải bật và kết nối mạng** thì các máy khác mới in qua chia sẻ được (trừ trường hợp máy in có cổng mạng riêng cắm thẳng vào Switch/Wi-Fi).

## 8. Lỗi học sinh thường gặp
- **Cấp nhầm `Full Control` cho `Everyone`:** Khiến bất kì ai trong mạng LAN cũng có thể xóa toàn bộ dữ liệu chia sẻ.
- **Quên bật `File and printer sharing` trong Advanced sharing settings:** Làm máy khác không nhìn thấy thư mục dù đã bấm Share.

## 9. Nội dung cần ghi nhớ
1. Phân quyền tối thiểu để chỉ cho đọc/sao chép là **`Read`**.
2. Thiết bị di động cổng USB-C có thể nối mạng LAN có dây nhờ cáp chuyển **USB-C sang LAN (RJ45)**.
3. Chia sẻ máy in trực tiếp qua một máy trạm yêu cầu máy trạm đó phải đang bật.

## 10. Hướng dẫn tự kiểm tra
Hoàn thành 3 câu hỏi tự kiểm tra bên dưới để hoàn thành bài học.$MD$,
    20, 30, 2, true, false
  )
  ON CONFLICT (slug) DO UPDATE SET
    title = EXCLUDED.title,
    summary = EXCLUDED.summary,
    content_md = EXCLUDED.content_md,
    order_index = EXCLUDED.order_index,
    is_published = EXCLUDED.is_published
  RETURNING id INTO v_lesson_id;

  IF NOT EXISTS (SELECT 1 FROM public.questions WHERE lesson_id = v_lesson_id AND is_lesson_check = true) THEN
    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_topic_b, v_lesson_id, 'mcq', 'hieu', 'common',
      'Khi chia sẻ thư mục tài liệu ôn tập trong mạng LAN, giáo viên muốn học sinh **chỉ xem và sao chép được tệp, không thể sửa hay xóa tệp gốc** thì cần cấp quyền nào cho nhóm `Everyone`?',
      '[{"key":"A","text":"Read"},{"key":"B","text":"Change"},{"key":"C","text":"Full Control"},{"key":"D","text":"Write Only"}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"A"}'::jsonb, 'Quyền `Read` cho phép đọc và sao chép tệp về máy, nhưng không cho chỉnh sửa hay xóa tệp gốc trên máy chia sẻ.');

    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_topic_b, v_lesson_id, 'mcq', 'biet', 'common',
      'Tính năng **Mobile Hotspot** trên điện thoại thông minh dùng để làm gì?',
      '[{"key":"A","text":"Chia sẻ kết nối mạng di động (4G/5G) thành điểm phát Wi-Fi cho thiết bị khác truy cập."},{"key":"B","text":"Tăng dung lượng bộ nhớ RAM của điện thoại."},{"key":"C","text":"Tự động sao lưu ổ đĩa cứng máy tính lên Switch."},{"key":"D","text":"Khóa toàn bộ kết nối Bluetooth của điện thoại."}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"A"}'::jsonb, 'Mobile Hotspot biến điện thoại đang có kết nối dữ liệu di động thành điểm phát Wi-Fi cho laptop hoặc máy tính bảng.');

    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_topic_b, v_lesson_id, 'true_false_group', 'hieu', 'common',
      'Xét tình huống chia sẻ máy in và tệp trong phòng thực hành Tin học nối chung mạng LAN:',
      '[{"key":"a","text":"Cần bật tính năng File and printer sharing trong cài đặt mạng của hệ điều hành trước khi chia sẻ."},{"key":"b","text":"Nếu cấp quyền Full Control cho Everyone thì học sinh có thể xóa nhầm tệp gốc trong thư mục chia sẻ."},{"key":"c","text":"Máy tính bảng có cổng USB-C không thể kết nối vào mạng LAN có dây dù có cáp chuyển đổi USB-C sang LAN."},{"key":"d","text":"Nếu máy in nối trực tiếp bằng cáp USB vào máy chủ giáo viên, các máy khác sẽ không in được khi máy giáo viên tắt nguồn."}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"a":true,"b":true,"c":false,"d":true}'::jsonb, E'- **a, b, d) Đúng.**\n- **c) Sai:** Thiết bị có cổng USB-C hoàn toàn nối được mạng LAN có dây thông qua cáp chuyển đổi USB-C sang cổng RJ45.');
  END IF;

  -- 2C. Chủ đề D - Bài 1 (HOÀN THIỆN CHUYÊN SÂU + Infographic + 3 câu kiểm tra)
  INSERT INTO public.lessons (topic_id, title, slug, summary, content_md, estimated_minutes, xp_reward, order_index, is_published, is_key_lesson)
  VALUES (
    v_topic_d,
    'Bài 1. Giao tiếp trong thế giới ảo, ứng xử nhân văn và pháp luật môi trường số',
    'bai-1-giu-gin-tinh-nhan-van-the-gioi-ao',
    'Phân tích sâu ưu/nhược điểm của giao tiếp trong không gian mạng, 4 quy tắc ứng xử nhân văn, Luật An ninh mạng, Bộ Quy tắc ứng xử trên MXH và bảo vệ dữ liệu cá nhân.',
    $MD$## 1. Mục tiêu bài học
- Phân tích được **ưu điểm** và **nhược điểm** của giao tiếp trong không gian mạng qua các ví dụ cụ thể.
- Vận dụng được nguyên tắc **ứng xử nhân văn** trong các tình huống thực tế trên mạng xã hội, diễn đàn, lớp học trực tuyến.
- Nhận biết được các quy định cốt lõi của **Luật An ninh mạng** và **Bộ Quy tắc ứng xử trên mạng xã hội** tại Việt Nam.

## 2. Kiến thức trọng tâm
> Không gian mạng giúp kết nối không giới hạn khoảng cách nhưng dễ thiếu tín hiệu cảm xúc trực tiếp và tiềm ẩn nguy cơ ẩn danh, lừa đảo. Học sinh cần giữ vững 4 chuẩn mực: **Tôn trọng – Lịch sự – Kiểm chứng thông tin – Bảo vệ dữ liệu cá nhân**.

## 3. Nội dung lý thuyết chi tiết
### 3.1. So sánh ưu điểm và hạn chế của giao tiếp trong thế giới ảo
| Ưu điểm nổi bật | Hạn chế & Nguy cơ cần cảnh giác |
| :--- | :--- |
| Không phụ thuộc khoảng cách địa lí và múi giờ; trao đổi tức thì. | **Thiếu tín hiệu phi ngôn ngữ** (nét mặt, ánh mắt, ngữ điệu) nên dễ hiểu nhầm cảm xúc. |
| Cho phép giao tiếp đồng thời với nhiều người (nhóm học tập, lớp trực tuyến). | Nguy cơ **bắt nạt trực tuyến (cyberbullying)**, bình luận tiêu cực núp bóng tài khoản ẩn danh. |
| Lưu trữ được lịch sử trao đổi, dễ chia sẻ học liệu đa phương tiện. | Dễ bị **mạo danh, lừa đảo trực tuyến (phishing)**, lộ thông tin cá nhân hoặc nghiện mạng xã hội. |
| Giúp người rụt rè dễ dàng bày tỏ ý kiến học thuật hơn. | Lan truyền nhanh tin giả (**fake news**) nếu người dùng chia sẻ thiếu kiểm chứng. |

### 3.2. Bộ Quy tắc ứng xử trên mạng xã hội (4 quy tắc cốt lõi)
1. **Quy tắc Tôn trọng, tuân thủ pháp luật:** Tuân thủ pháp luật Việt Nam (Luật An ninh mạng, Luật Sở hữu trí tuệ), tôn trọng quyền và lợi ích hợp pháp của tổ chức, cá nhân.
2. **Quy tắc Lành mạnh:** Hành vi ứng xử phù hợp giá trị đạo đức, văn hóa truyền thống tốt đẹp của dân tộc.
3. **Quy tắc An toàn, bảo mật thông tin:** Tự bảo vệ tài khoản bằng mật khẩu mạnh/xác thực 2 bước; không chia sẻ công khai CCCD, địa chỉ nhà, mật khẩu, mã OTP.
4. **Quy tắc Trách nhiệm:** Chịu trách nhiệm về mọi nội dung đăng tải, bình luận, chia sẻ; không phát tán thông tin sai sự thật.

## 4. Khái niệm và thuật ngữ cần nhớ
- **Bắt nạt trực tuyến (Cyberbullying):** Hành vi công kích, miệt thị, bôi nhọ hoặc cô lập người khác trên môi trường số.
- **Lừa đảo giả mạo (Phishing):** Gửi đường dẫn/tin nhắn giả danh ngân hàng, nhà trường, người quen để đánh cắp mật khẩu hoặc mã OTP.
- **Dấu chân số (Digital Footprint):** Toàn bộ dữ liệu lưu vết (bài đăng, bình luận, ảnh) tồn tại lâu dài trên Internet.

## 5. Ví dụ minh họa
- **Ứng xử nhân văn khi thảo luận nhóm học tập online:** Góp ý trực tiếp vào nội dung bài làm (*"Đoạn code SQL ở dòng 4 thiếu điều kiện WHERE"*), tránh công kích cá nhân; không viết toàn bộ câu bằng CHỮ IN HOA (gây cảm giác quát mắng).
- **Xử lí khi thấy bạn bị chế ảnh bêu riếu trên mạng:** Không bấm thích, không chia sẻ tiếp; chụp lại bằng chứng và báo ngay cho giáo viên chủ nhiệm hoặc gia đình.

## 6. Hình ảnh và sơ đồ trực quan
![Infographic Công dân số văn minh: Bảo vệ quyền riêng tư, Kiểm chứng thông tin, Ứng xử nhân văn và Tuân thủ pháp luật](/infographics/infographic-digital-ethics.jpg)

## 7. Tình huống thực tế
Một tài khoản có ảnh đại diện giống hệt lớp trưởng nhắn tin nhờ em chuyển gấp 500.000 đồng hoặc gửi mã OTP vừa nhắn về điện thoại. Đây là dấu hiệu điển hình của **mạo danh lừa đảo (account takeover / phishing)**: tuyệt đối không cung cấp OTP và phải gọi điện thoại thoại trực tiếp để xác minh.

## 8. Lỗi học sinh thường gặp
- **Nghĩ chia sẻ lại tin chưa kiểm chứng không phải chịu trách nhiệm:** Thực tế hành vi phát tán tin giả gây hoang mang vẫn có thể bị xử phạt theo quy định pháp luật.
- **Tạo tài khoản ẩn danh để bình luận xúc phạm người khác:** Mọi truy cập mạng đều lưu dấu vết kĩ thuật và đều chịu trách nhiệm trước pháp luật.

## 9. Nội dung cần ghi nhớ
1. Giao tiếp mạng nhanh và tiện nhưng thiếu tín hiệu phi ngôn ngữ — luôn viết rõ ràng, lịch sự và đồng cảm.
2. **Không bao giờ** chia sẻ mật khẩu, mã OTP, ảnh CCCD công khai trên mạng.
3. Luôn kiểm chứng nguồn chính thống trước khi chia sẻ thông tin nóng; nói không với bắt nạt mạng.

## 10. Hướng dẫn tự kiểm tra
Hoàn thành 3 câu hỏi tự kiểm tra bên dưới để ghi nhận hoàn thành Chủ đề D.$MD$,
    20, 30, 1, true, true
  )
  ON CONFLICT (slug) DO UPDATE SET
    title = EXCLUDED.title,
    summary = EXCLUDED.summary,
    content_md = EXCLUDED.content_md,
    is_key_lesson = EXCLUDED.is_key_lesson,
    is_published = EXCLUDED.is_published
  RETURNING id INTO v_lesson_id;

  IF NOT EXISTS (SELECT 1 FROM public.questions WHERE lesson_id = v_lesson_id AND is_lesson_check = true) THEN
    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_topic_d, v_lesson_id, 'mcq', 'biet', 'common',
      'Hạn chế đặc trưng nào của giao tiếp qua văn bản trong thế giới ảo dễ khiến người đọc hiểu nhầm thái độ của người gửi?',
      '[{"key":"A","text":"Thiếu các tín hiệu phi ngôn ngữ như nét mặt, ánh mắt, giọng điệu."},{"key":"B","text":"Không thể gửi được cho người ở tỉnh thành khác."},{"key":"C","text":"Không thể lưu lại lịch sử cuộc trò chuyện."},{"key":"D","text":"Chỉ giao tiếp được giữa hai người tại một thời điểm."}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"A"}'::jsonb, 'Giao tiếp qua văn bản trực tuyến thiếu nét mặt, cử chỉ, ngữ điệu nên dễ phát sinh hiểu nhầm cảm xúc.');

    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_topic_d, v_lesson_id, 'mcq', 'hieu', 'common',
      'Hành động nào sau đây thể hiện **ứng xử nhân văn và có trách nhiệm** khi thấy một bài đăng bôi nhọ bạn học trên mạng xã hội?',
      '[{"key":"A","text":"Không chia sẻ hay bình luận hùa theo; báo cáo bài đăng vi phạm và thông báo cho thầy cô/gia đình hỗ trợ bạn."},{"key":"B","text":"Chia sẻ về trang cá nhân kèm lời bình luận tò mò để nhiều người cùng xem."},{"key":"C","text":"Lập tài khoản ẩn danh vào công kích lại người đăng bài."},{"key":"D","text":"Tải ảnh bôi nhọ gửi vào nhóm chat lớp để bàn tán."}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"A"}'::jsonb, 'Ứng xử nhân văn là không tiếp tay phát tán nội dung bạo lực mạng, chủ động báo cáo vi phạm và hỗ trợ nạn nhân kịp thời.');

    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_topic_d, v_lesson_id, 'true_false_group', 'hieu', 'common',
      'Xét các nhận định về an toàn thông tin và Bộ Quy tắc ứng xử trên mạng xã hội:',
      '[{"key":"a","text":"Không nên đăng tải công khai số CCCD, địa chỉ nhà riêng hoặc ảnh thẻ chứa mã số cá nhân lên mạng xã hội."},{"key":"b","text":"Sử dụng tài khoản ẩn danh bình luận xúc phạm danh dự người khác thì không phải chịu trách nhiệm pháp lí."},{"key":"c","text":"Khi nhận được tin nhắn mượn tiền qua mạng xã hội từ tài khoản người quen, cần gọi điện xác minh trực tiếp trước khi chuyển khoản."},{"key":"d","text":"Trích dẫn nguồn rõ ràng khi sử dụng bài viết, hình ảnh của tác giả khác là biểu hiện tôn trọng bản quyền số."}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"a":true,"b":false,"c":true,"d":true}'::jsonb, E'- **a, c, d) Đúng.**\n- **b) Sai:** Mọi hành vi xúc phạm danh dự, vu khống trên mạng đều chịu trách nhiệm trước pháp luật kể cả khi dùng tài khoản ẩn danh.');
  END IF;

  -- 2D. Chủ đề F - Bài 2 (MỚI): Đa phương tiện (audio, video, iframe) & Thẻ ngữ nghĩa HTML5
  INSERT INTO public.lessons (topic_id, title, slug, summary, content_md, estimated_minutes, xp_reward, order_index, is_published, is_key_lesson)
  VALUES (
    v_topic_f,
    'Bài 2. Chèn đa phương tiện (audio, video, iframe) và bố cục ngữ nghĩa HTML5',
    'bai-2-da-phuong-tien-va-bo-cuc-html5',
    'Nắm vững cách chèn âm thanh (<audio>), video (<video>), khung nhúng (<iframe>) cùng các thẻ ngữ nghĩa HTML5 (<header>, <nav>, <main>, <article>, <footer>).',
    $MD$## 1. Mục tiêu bài học
- Sử dụng đúng các thẻ nhúng đa phương tiện chuẩn HTML5: `<audio>`, `<video>`, `<source>` và khung nhúng `<iframe>`.
- Giải thích được vai trò của các thuộc tính `controls`, `autoplay`, `loop`, `muted`, `poster`, `width`, `height`.
- Biết sử dụng các thẻ ngữ nghĩa HTML5 (`<header>`, `<nav>`, `<main>`, `<section>`, `<article>`, `<footer>`) để tổ chức bố cục trang web rõ ràng.

## 2. Kiến thức trọng tâm
> Trong HTML5, muốn người dùng có **nút phát/tạm dừng/âm lượng** cho `<audio>` và `<video>`, bắt buộc phải khai báo thuộc tính **`controls`**. Để nhúng một trang web khác, bản đồ hoặc video YouTube vào trang hiện tại, ta dùng thẻ **`<iframe>`**.

## 3. Nội dung lý thuyết chi tiết
### 3.1. Các thẻ đa phương tiện & khung nhúng
| Thẻ HTML5 | Chức năng | Thuộc tính quan trọng |
| :--- | :--- | :--- |
| **`<audio>`** | Chèn tệp âm thanh (`.mp3`, `.wav`, `.ogg`) | `src`, `controls`, `loop`, `muted` |
| **`<video>`** | Chèn tệp video (`.mp4`, `.webm`) | `src`, `controls`, `width`, `height`, `poster` (ảnh đại diện trước khi phát) |
| **`<source>`** | Cung cấp nhiều định dạng dự phòng bên trong `<audio>`/`<video>` | `src`, `type` (vd: `video/mp4`, `audio/mpeg`) |
| **`<iframe>`** | Tạo khung nội tuyến nhúng trang web/tài liệu khác vào trang hiện tại | `src`, `width`, `height`, `title` |

### 3.2. Các thẻ bố cục ngữ nghĩa (Semantic HTML5)
- `<header>`: Phần đầu trang (logo, tiêu đề chính).
- `<nav>`: Thanh điều hướng chứa các siêu liên kết (`<a>`).
- `<main>`: Nội dung chính duy nhất của trang.
- `<section>` / `<article>`: Phân chia các khối chủ đề hoặc bài viết độc lập.
- `<footer>`: Chân trang (thông tin bản quyền, địa chỉ liên hệ).

## 4. Khái niệm và thuật ngữ cần nhớ
- **Thuộc tính Boolean trong HTML:** Như `controls`, `loop`, `muted`, `required` — chỉ cần viết tên thuộc tính trong thẻ mở là bật giá trị `true`.
- **Semantic HTML (HTML ngữ nghĩa):** Dùng tên thẻ phản ánh đúng vai trò nội dung thay vì lạm dụng `<div>` ở mọi nơi, giúp trình duyệt, công cụ tìm kiếm và trình đọc màn hình hiểu rõ cấu trúc trang.

## 5. Ví dụ minh họa (kèm mã nguồn HTML5 & giải thích chi tiết)
```html
<!DOCTYPE html>
<html lang="vi">
<head>
  <meta charset="UTF-8">
  <title>Thư viện Đa phương tiện — THPT Trần Phú</title>
</head>
<body>
  <header>
    <h1>Bài giảng Tin học 12</h1>
    <nav>
      <a href="#video">Video bài giảng</a> |
      <a href="#audio">Audio tóm tắt</a> |
      <a href="#bando">Bản đồ trường</a>
    </nav>
  </header>

  <main>
    <section id="video">
      <h2>1. Video minh họa</h2>
      <video width="640" height="360" controls poster="anh-bia.jpg">
        <source src="bai-giang-html.mp4" type="video/mp4">
        Trình duyệt của bạn không hỗ trợ phát video HTML5.
      </video>
    </section>

    <section id="audio">
      <h2>2. Tệp âm thanh ôn tập</h2>
      <audio controls loop>
        <source src="tom-tat-chu-de-a.mp3" type="audio/mpeg">
      </audio>
    </section>

    <section id="bando">
      <h2>3. Khung nhúng trang thông tin</h2>
      <iframe src="thong-bao.html" width="640" height="240" title="Thông báo nhà trường"></iframe>
    </section>
  </main>

  <footer>
    <p>© Tổ Tin học — Trường THPT Trần Phú</p>
  </footer>
</body>
</html>
```
**Giải thích chi tiết:**
- Thẻ `<video>` có `controls` để hiện thanh điều khiển và `poster="anh-bia.jpg"` để hiển thị ảnh bìa trước khi học sinh bấm nút phát.
- Thẻ `<audio controls loop>` phát lặp lại liên tục tệp âm thanh `.mp3`.
- Thẻ `<iframe src="thong-bao.html">` hiển thị nội dung tệp `thong-bao.html` ngay bên trong một khung hình chữ nhật trên trang chính.

## 6. Hình ảnh và sơ đồ trực quan
![Infographic Cấu trúc cây DOM HTML5 và bố cục các thẻ ngữ nghĩa header, nav, main, footer](/infographics/infographic-html-dom.jpg)

## 7. Tình huống thực tế
Khi nhúng video bài giảng lên cổng học tập nhà trường, nếu quên thuộc tính `controls`, người học mở trang lên chỉ thấy một khung ảnh tĩnh và không có nút bấm để phát video.

## 8. Lỗi học sinh thường gặp
- **Quên thuộc tính `controls`** trong `<video>` / `<audio>` khiến thanh điều khiển không hiện ra.
- **Đặt `autoplay` không kèm `muted`:** Phần lớn trình duyệt hiện đại tự chặn video tự động phát nếu có âm thanh.
- **Nhầm `<iframe>` với `<a>`:** `<a>` chuyển hướng sang trang khác khi nhấp chuột; `<iframe>` hiển thị trực tiếp trang khác **ngay trong** khung của trang hiện tại.

## 9. Nội dung cần ghi nhớ
1. `<audio>` và `<video>` cần `controls` để hiển thị bộ điều khiển.
2. `<iframe>` dùng thuộc tính `src` để nhúng trang web/nội dung khác vào trong trang hiện tại.
3. Thẻ ngữ nghĩa `<header>`, `<nav>`, `<main>`, `<section>`, `<footer>` giúp cấu trúc trang rõ ràng, chuẩn HTML5.

## 10. Hướng dẫn tự kiểm tra
Hoàn thành 3 câu hỏi tự kiểm tra bên dưới trước khi sang Bài 3 (CSS).$MD$,
    20, 30, 2, true, false
  )
  ON CONFLICT (slug) DO UPDATE SET
    title = EXCLUDED.title,
    summary = EXCLUDED.summary,
    content_md = EXCLUDED.content_md,
    order_index = EXCLUDED.order_index,
    is_published = EXCLUDED.is_published
  RETURNING id INTO v_lesson_id;

  IF NOT EXISTS (SELECT 1 FROM public.questions WHERE lesson_id = v_lesson_id AND is_lesson_check = true) THEN
    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_topic_f, v_lesson_id, 'mcq', 'biet', 'common',
      'Thuộc tính nào của thẻ `<video>` giúp hiển thị thanh điều khiển (nút phát, tạm dừng, âm lượng) cho người xem?',
      '[{"key":"A","text":"controls"},{"key":"B","text":"poster"},{"key":"C","text":"loop"},{"key":"D","text":"alt"}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"A"}'::jsonb, 'Thuộc tính `controls` yêu cầu trình duyệt hiển thị thanh điều khiển phát video/âm thanh.');

    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_topic_f, v_lesson_id, 'mcq', 'biet', 'common',
      'Thẻ HTML nào dùng để tạo một khung nội tuyến nhúng trực tiếp một trang web khác vào bên trong trang hiện tại?',
      '[{"key":"A","text":"<iframe>"},{"key":"B","text":"<audio>"},{"key":"C","text":"<link>"},{"key":"D","text":"<meta>"}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"A"}'::jsonb, 'Thẻ `<iframe>` (inline frame) cho phép nhúng một tài liệu HTML hoặc trang web khác vào trong trang web hiện tại thông qua thuộc tính `src`.');

    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_topic_f, v_lesson_id, 'true_false_group', 'hieu', 'common',
      E'Xét đoạn mã HTML5 sau:\n```html\n<video width="600" controls poster="bia.png">\n  <source src="intro.mp4" type="video/mp4">\n</video>\n```',
      '[{"key":"a","text":"Video hiển thị với chiều rộng 600 pixel và có đầy đủ nút phát/tạm dừng."},{"key":"b","text":"Trước khi người dùng bấm phát, ảnh bia.png sẽ hiển thị làm ảnh đại diện cho khung video."},{"key":"c","text":"Nếu bỏ thuộc tính controls thì trình duyệt vẫn tự hiện nút tăng giảm âm lượng."},{"key":"d","text":"Thẻ <source> cho phép khai báo tệp nguồn và kiểu định dạng video/mp4."}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"a":true,"b":true,"c":false,"d":true}'::jsonb, E'- **a, b, d) Đúng.**\n- **c) Sai:** Thiếu `controls` thì thanh điều khiển (phát, âm lượng, tua) sẽ không hiển thị.');
  END IF;

  -- 2E. Chủ đề CSDL - Bài 2 (MỚI): Hệ QTCSDL (DDL/DML/DCL), Kiến trúc tập trung vs phân tán & Bảo mật CSDL
  INSERT INTO public.lessons (topic_id, title, slug, summary, content_md, estimated_minutes, xp_reward, order_index, is_published, is_key_lesson)
  VALUES (
    v_topic_csdl,
    'Bài 2. Hệ Quản trị CSDL (DDL/DML/DCL), Kiến trúc tập trung – phân tán và Bảo mật CSDL',
    'bai-2-he-qtcsdl-kien-truc-va-bao-mat-csdl',
    'Phân biệt 3 nhóm lệnh SQL (DDL, DML, DCL), so sánh kiến trúc hệ CSDL tập trung với hệ CSDL phân tán và các biện pháp bảo mật, sao lưu an toàn dữ liệu.',
    $MD$## 1. Mục tiêu bài học
- Phân biệt được 3 nhóm ngôn ngữ trong SQL: **DDL** (Định nghĩa dữ liệu), **DML** (Thao tác dữ liệu) và **DCL** (Kiểm soát truy cập).
- So sánh được **hệ CSDL tập trung** và **hệ CSDL phân tán** (ưu điểm, nhược điểm, tình huống áp dụng).
- Trình bày được tầm quan trọng và các biện pháp **bảo mật, an toàn hệ CSDL**.

## 2. Kiến thức trọng tâm
> SQL gồm 3 nhóm chức năng chính: **DDL (`CREATE`, `ALTER`, `DROP`)** tạo/sửa cấu trúc bảng; **DML (`SELECT`, `INSERT`, `UPDATE`, `DELETE`)** truy xuất/cập nhật dữ liệu; **DCL (`GRANT`, `REVOKE`)** phân quyền bảo mật.

## 3. Nội dung lý thuyết chi tiết
### 3.1. Phân loại 3 nhóm lệnh của Hệ QTCSDL (DBMS)
| Nhóm lệnh | Tên tiếng Anh | Chức năng | Lệnh tiêu biểu |
| :--- | :--- | :--- | :--- |
| **DDL** | Data Definition Language | Khai báo, chỉnh sửa hoặc xóa **cấu trúc bảng**, khóa, ràng buộc. | `CREATE TABLE`, `ALTER TABLE`, `DROP TABLE` |
| **DML** | Data Manipulation Language | Thêm, sửa, xóa và truy vấn **dữ liệu (bản ghi)** trong bảng. | `INSERT`, `UPDATE`, `DELETE`, `SELECT` |
| **DCL** | Data Control Language | Cấp hoặc thu hồi **quyền truy cập** của người dùng/vai trò. | `GRANT`, `REVOKE` |

### 3.2. So sánh Hệ CSDL Tập trung và Hệ CSDL Phân tán
| Tiêu chí | Hệ CSDL Tập trung | Hệ CSDL Phân tán |
| :--- | :--- | :--- |
| **Nơi lưu trữ** | Toàn bộ dữ liệu lưu tại **một máy chủ duy nhất** (hoặc cụm tại 1 địa điểm). | Dữ liệu được phân mảnh/nhân bản và lưu trên **nhiều máy trạm/máy chủ kết nối mạng**. |
| **Ưu điểm** | Dễ quản lí, đảm bảo tính nhất quán dữ liệu cao, chi phí triển khai thấp hơn. | Tốc độ truy cập tại chỗ nhanh, chịu lỗi tốt hơn (một nút hỏng hệ thống vẫn chạy), dễ mở rộng theo quy mô địa lí. |
| **Hạn chế** | Nếu máy chủ trung tâm gặp sự cố hoặc quá tải, toàn hệ thống bị gián đoạn. | Thiết kế và đồng bộ nhất quán dữ liệu phức tạp, chi phí bảo trì và bảo mật cao hơn. |
| **Ví dụ** | CSDL quản lí thư viện của một trường THPT. | Hệ thống CSDL ngân hàng có chi nhánh toàn quốc hoặc mạng xã hội toàn cầu. |

### 3.3. Các biện pháp bảo mật và an toàn hệ CSDL
1. **Chính sách & ý thức người dùng:** Quy định rõ trách nhiệm bảo vệ mật khẩu và dữ liệu học sinh.
2. **Phân quyền truy cập theo vai trò (RBAC / DCL):** Học sinh chỉ xem điểm của mình, không có quyền sửa bảng điểm; giáo viên được nhập điểm môn mình dạy.
3. **Mã hóa dữ liệu nhạy cảm & đường truyền (HTTPS/TLS):** Chống đọc trộm dữ liệu khi bị đánh cắp tệp hoặc nghe lén mạng.
4. **Sao lưu định kì (Backup) & phục hồi:** Lưu bản sao dự phòng ở vị trí an toàn để khôi phục nhanh khi hỏng ổ cứng hoặc bị mã độc tấn công.
5. **Lưu nhật kí truy cập (Audit Log):** Ghi lại ai đã sửa/xóa dữ liệu vào thời điểm nào để truy vết sự cố.

## 4. Khái niệm và thuật ngữ cần nhớ
- **DBMS (Database Management System):** Hệ quản trị cơ sở dữ liệu (MySQL, PostgreSQL, SQL Server, Access...).
- **CSDL tập trung vs CSDL phân tán:** Khác nhau ở vị trí lưu trữ dữ liệu (1 nút trung tâm hay nhiều nút liên kết mạng).
- **Sao lưu (Backup):** Tạo bản sao dự phòng dữ liệu định kì để phòng ngừa mất mát.

## 5. Ví dụ minh họa (kèm mã nguồn SQL phân quyền DCL & giải thích)
```sql
-- DDL: Tạo cấu trúc bảng thông báo
CREATE TABLE thong_bao (
  id       INT PRIMARY KEY,
  tieu_de  VARCHAR(200) NOT NULL
);

-- DML: Thêm một dòng dữ liệu
INSERT INTO thong_bao (id, tieu_de)
VALUES (1, 'Lịch thi thử tốt nghiệp đợt 1');

-- DCL: Chỉ cấp quyền ĐỌC cho vai trò học sinh, thu hồi quyền XÓA
GRANT SELECT ON thong_bao TO student_role;
REVOKE DELETE ON thong_bao FROM student_role;
```
**Giải thích chi tiết:** Ba câu lệnh trên minh họa rõ sự khác biệt giữa **DDL** (tạo vỏ bảng), **DML** (nạp nội dung vào bảng) và **DCL** (kiểm soát ai được đọc/xóa bảng).

## 6. Hình ảnh và sơ đồ trực quan
![Infographic Hệ cơ sở dữ liệu quan hệ và luồng thao tác truy vấn SQL](/infographics/infographic-sql-erd.jpg)

## 7. Tình huống thực tế
Chính trang web ôn thi Tin học 12 Trường THPT Trần Phú này đang áp dụng đồng thời cả **phân quyền vai trò (học sinh không thể đọc bảng đáp án `question_keys`)**, **mã hóa kết nối HTTPS**, **sao lưu hằng ngày** và **nhật kí kiểm toán `audit_logs`**.

## 8. Lỗi học sinh thường gặp
- **Nhầm `CREATE TABLE` thuộc DML:** Sai — tạo/sửa/xóa cấu trúc bảng là **DDL**; thêm/sửa/xóa dòng dữ liệu mới là **DML**.
- **Nhầm `DELETE` với `DROP TABLE`:** `DELETE` xóa **dữ liệu bên trong bảng** (bảng vẫn còn); `DROP TABLE` xóa luôn **cấu trúc bảng**.

## 9. Nội dung cần ghi nhớ
1. **DDL** = định nghĩa cấu trúc (`CREATE`, `ALTER`, `DROP`); **DML** = thao tác dữ liệu (`INSERT`, `UPDATE`, `DELETE`, `SELECT`); **DCL** = phân quyền (`GRANT`, `REVOKE`).
2. Hệ **tập trung** dễ quản lí nhất quán; hệ **phân tán** chịu lỗi tốt và phục vụ đa khu vực địa lí.
3. Bảo mật CSDL gồm: phân quyền, mã hóa, sao lưu định kì và ghi nhật kí hệ thống.

## 10. Hướng dẫn tự kiểm tra
Hoàn thành 3 câu hỏi tự kiểm tra bên dưới để ghi nhận hoàn thành Chủ đề CSDL.$MD$,
    20, 30, 2, true, false
  )
  ON CONFLICT (slug) DO UPDATE SET
    title = EXCLUDED.title,
    summary = EXCLUDED.summary,
    content_md = EXCLUDED.content_md,
    order_index = EXCLUDED.order_index,
    is_published = EXCLUDED.is_published
  RETURNING id INTO v_lesson_id;

  IF NOT EXISTS (SELECT 1 FROM public.questions WHERE lesson_id = v_lesson_id AND is_lesson_check = true) THEN
    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_topic_csdl, v_lesson_id, 'mcq', 'biet', 'common',
      'Nhóm câu lệnh SQL nào dùng để **định nghĩa và thay đổi cấu trúc bảng** (`CREATE TABLE`, `ALTER TABLE`, `DROP TABLE`)?',
      '[{"key":"A","text":"DDL (Data Definition Language)"},{"key":"B","text":"DML (Data Manipulation Language)"},{"key":"C","text":"DCL (Data Control Language)"},{"key":"D","text":"HTML"}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"A"}'::jsonb, 'DDL là ngôn ngữ định nghĩa dữ liệu dùng để khai báo, sửa đổi và xóa cấu trúc các đối tượng CSDL.');

    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_topic_csdl, v_lesson_id, 'mcq', 'hieu', 'common',
      'Ưu điểm nổi bật của **hệ CSDL phân tán** so với hệ CSDL tập trung là gì?',
      '[{"key":"A","text":"Khả năng chịu lỗi cao hơn, dễ mở rộng và tăng tốc độ truy cập tại các chi nhánh địa lí khác nhau."},{"key":"B","text":"Không cần kết nối mạng giữa các máy chủ."},{"key":"C","text":"Thiết kế và đồng bộ dữ liệu đơn giản hơn nhiều so với hệ tập trung."},{"key":"D","text":"Không cần phân quyền người dùng."}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"A"}'::jsonb, 'Hệ CSDL phân tán cho phép lưu trữ gần người dùng ở nhiều địa điểm, giảm nghẽn cổ chai và tăng độ sẵn sàng khi một nút gặp sự cố.');

    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_topic_csdl, v_lesson_id, 'true_false_group', 'hieu', 'common',
      'Xét các biện pháp bảo mật và quản trị hệ CSDL quản lí điểm học sinh:',
      '[{"key":"a","text":"Phân quyền theo vai trò giúp học sinh chỉ xem được điểm của chính mình và không thể chỉnh sửa bảng điểm."},{"key":"b","text":"Sao lưu (backup) CSDL định kì giúp phục hồi dữ liệu nhanh chóng khi ổ cứng máy chủ gặp sự cố."},{"key":"c","text":"Lệnh GRANT và REVOKE thuộc nhóm ngôn ngữ kiểm soát truy cập DCL."},{"key":"d","text":"Để tiết kiệm công sức quản trị, nên cấp quyền xóa bảng cho tất cả tài khoản người dùng."}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"a":true,"b":true,"c":true,"d":false}'::jsonb, E'- **a, b, c) Đúng.**\n- **d) Sai:** Vi phạm nguyên tắc đặc quyền tối thiểu trong bảo mật CSDL.');
  END IF;

  -- 2F. Chủ đề G - Bài 1 (HOÀN THIỆN CHUYÊN SÂU + Infographic + 3 câu kiểm tra)
  INSERT INTO public.lessons (topic_id, title, slug, summary, content_md, estimated_minutes, xp_reward, order_index, is_published, is_key_lesson)
  VALUES (
    v_topic_g,
    'Bài 1. Nhóm nghề dịch vụ và nhóm nghề quản trị trong ngành Công nghệ thông tin',
    'bai-1-nhom-nghe-dich-vu-va-quan-tri-cntt',
    'Phân tích đầy đủ 4 yếu tố hướng nghiệp (công việc chính, kiến thức – kĩ năng, ngành đào tạo, nhu cầu nhân lực) cho nhóm nghề dịch vụ và nhóm nghề quản trị CNTT.',
    $MD$## 1. Mục tiêu bài học
- Trình bày được thông tin hướng nghiệp của **nhóm nghề dịch vụ** (Sửa chữa và bảo trì máy tính) và **nhóm nghề quản trị** (Quản trị mạng, Bảo mật hệ thống thông tin, Quản trị và bảo trì hệ thống).
- Phân biệt rõ công việc chính, yêu cầu kiến thức – kĩ năng, ngành học liên quan ở bậc cao đẳng/đại học và xu hướng nhu cầu nhân lực của hai nhóm nghề.

## 2. Kiến thức trọng tâm
> Bên cạnh nghề phát triển phần mềm, hạ tầng số của mọi trường học, bệnh viện, ngân hàng và doanh nghiệp đều dựa vào hai trụ cột: **Nhóm nghề Dịch vụ** (bảo trì, sửa chữa, cài đặt thiết bị đầu cuối) và **Nhóm nghề Quản trị** (quản trị mạng, an toàn thông tin, quản trị hệ thống & máy chủ).

## 3. Nội dung lý thuyết chi tiết
### 3.1. Bảng so sánh 4 yếu tố hướng nghiệp cốt lõi
| Yếu tố | Nhóm nghề Dịch vụ (Sửa chữa & bảo trì máy tính) | Nhóm nghề Quản trị (Quản trị mạng, Bảo mật HTTT, Quản trị hệ thống) |
| :--- | :--- | :--- |
| **Công việc chính** | Kiểm tra, chẩn đoán lỗi phần cứng/phần mềm; lắp ráp, thay thế linh kiện; cài đặt hệ điều hành, trình điều khiển, phần mềm diệt virus; hỗ trợ kĩ thuật trực tiếp cho người dùng. | Thiết kế, cấu hình và giám sát hệ thống mạng/máy chủ; phân quyền tài khoản, sao lưu phục hồi dữ liệu; đánh giá lỗ hổng, ngăn chặn tấn công mạng và mã độc. |
| **Kiến thức & Kĩ năng** | Am hiểu kiến trúc phần cứng máy tính, hệ điều hành, thao tác cẩn thận, kĩ năng giao tiếp và giải quyết sự cố nhanh cho khách hàng. | Kiến thức chuyên sâu về mạng máy tính, giao thức TCP/IP, hệ điều hành máy chủ, mật mã & an toàn thông tin, tư duy phân tích và tuân thủ nghiêm ngặt quy trình bảo mật. |
| **Ngành học liên quan** | Kĩ thuật sửa chữa lắp ráp máy tính, Công nghệ kĩ thuật máy tính, Tin học ứng dụng (Trung cấp, Cao đẳng, Đại học). | Mạng máy tính và truyền thông dữ liệu, An toàn thông tin, Hệ thống thông tin, Công nghệ thông tin (Đại học, Cao đẳng). |
| **Nhu cầu nhân lực** | Ổn định và phổ biến rộng khắp tại trường học, cơ quan, trung tâm bảo hành, cửa hàng máy tính. | **Tăng trưởng rất mạnh** trong bối cảnh chuyển đổi số, điện toán đám mây và gia tăng nguy cơ tấn công mạng. |

## 4. Khái niệm và thuật ngữ cần nhớ
- **Kĩ thuật viên sửa chữa, bảo trì máy tính:** Thực hiện bảo dưỡng, nâng cấp phần cứng và khắc phục sự cố phần mềm trên máy tính cá nhân/thiết bị văn phòng.
- **Quản trị mạng (Network Administrator):** Vận hành, tối ưu hiệu năng và xử lí sự cố hệ thống mạng tổ chức.
- **Chuyên gia bảo mật hệ thống thông tin:** Đảm bảo tính bí mật, toàn vẹn và sẵn sàng của dữ liệu và hạ tầng CNTT.

## 5. Ví dụ minh họa
- **Tình huống phân biệt nghề:**
  - Máy tính phòng kế toán không lên màn hình hoặc cần thay ổ SSD, cài lại Windows → công việc của **Kĩ thuật viên sửa chữa và bảo trì máy tính (Nhóm dịch vụ)**.
  - Thiết lập tường lửa (Firewall), phân chia VLAN mạng nội bộ, kiểm tra lỗ hổng bảo mật cho máy chủ cơ sở dữ liệu toàn công ty → công việc của **Quản trị mạng & Bảo mật hệ thống thông tin (Nhóm quản trị)**.

## 6. Hình ảnh và sơ đồ trực quan
![Infographic Hai trụ cột nghề nghiệp CNTT: Nhóm nghề Dịch vụ và Nhóm nghề Quản trị](/infographics/infographic-it-careers.jpg)

## 7. Tình huống thực tế
Khi một học sinh lớp 12 yêu thích thực hành phần cứng, lắp ráp PC và hỗ trợ bạn bè cài đặt phần mềm, em có thể tìm hiểu nhóm nghề dịch vụ/kĩ thuật máy tính. Ngược lại, nếu em thích tìm hiểu giao thức mạng, Linux, phòng chống tấn công mạng thì ngành **An toàn thông tin** hoặc **Mạng máy tính và truyền thông dữ liệu** là lựa chọn rất phù hợp.

## 8. Lỗi học sinh thường gặp
- **Nhầm nhóm nghề quản trị chỉ làm công việc hành chính giấy tờ:** Sai — đây là nhóm nghề **kĩ thuật chuyên sâu** về hạ tầng mạng, máy chủ và an ninh mạng.
- **Cho rằng học ngành CNTT bắt buộc chỉ có làm lập trình viên viết app:** Thực tế hệ sinh thái CNTT rất rộng (dịch vụ kĩ thuật, quản trị mạng, bảo mật, khoa học dữ liệu, thiết kế đồ họa/web...).

## 9. Nội dung cần ghi nhớ
1. Nhóm **dịch vụ**: gắn với phần cứng, cài đặt phần mềm, sửa chữa và hỗ trợ người dùng.
2. Nhóm **quản trị**: gắn với hạ tầng mạng, máy chủ, hệ thống thông tin và an toàn bảo mật dữ liệu.
3. Chủ động tra cứu thông tin tuyển sinh, chương trình đào tạo và nhu cầu tuyển dụng từ các nguồn chính thống.

## 10. Hướng dẫn tự kiểm tra
Hoàn thành 3 câu hỏi tự kiểm tra bên dưới để ghi nhận hoàn thành Chủ đề G.$MD$,
    20, 30, 1, true, true
  )
  ON CONFLICT (slug) DO UPDATE SET
    title = EXCLUDED.title,
    summary = EXCLUDED.summary,
    content_md = EXCLUDED.content_md,
    is_key_lesson = EXCLUDED.is_key_lesson,
    is_published = EXCLUDED.is_published
  RETURNING id INTO v_lesson_id;

  IF NOT EXISTS (SELECT 1 FROM public.questions WHERE lesson_id = v_lesson_id AND is_lesson_check = true) THEN
    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_topic_g, v_lesson_id, 'mcq', 'biet', 'common',
      'Công việc nào sau đây thuộc **nhóm nghề dịch vụ** (sửa chữa và bảo trì máy tính)?',
      '[{"key":"A","text":"Kiểm tra lỗi phần cứng, nâng cấp RAM/SSD và cài đặt hệ điều hành cho máy tính người dùng."},{"key":"B","text":"Thiết kế thuật toán học sâu nhận diện tế bào ung thư."},{"key":"C","text":"Xây dựng tường lửa và đánh giá lỗ hổng bảo mật cho trung tâm dữ liệu quốc gia."},{"key":"D","text":"Lập trình hệ điều hành di động mới."}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"A"}'::jsonb, 'Sửa chữa, nâng cấp phần cứng, cài đặt hệ điều hành và hỗ trợ thiết bị đầu cuối là nhiệm vụ đặc trưng của nhóm nghề dịch vụ.');

    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_topic_g, v_lesson_id, 'mcq', 'hieu', 'common',
      'Ngành đào tạo đại học nào phù hợp nhất cho học sinh định hướng làm chuyên viên **Bảo mật hệ thống thông tin**?',
      '[{"key":"A","text":"An toàn thông tin / Mạng máy tính và truyền thông dữ liệu"},{"key":"B","text":"Thiết kế thời trang"},{"key":"C","text":"Kĩ thuật xây dựng dân dụng"},{"key":"D","text":"Quản trị khách sạn"}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"A"}'::jsonb, 'Ngành An toàn thông tin và Mạng máy tính – truyền thông dữ liệu trang bị kiến thức chuyên sâu về bảo vệ hệ thống thông tin.');

    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_topic_g, v_lesson_id, 'true_false_group', 'hieu', 'common',
      'Xét các nhận định về hướng nghiệp nhóm nghề Dịch vụ và Quản trị trong ngành CNTT:',
      '[{"key":"a","text":"Quản trị mạng chịu trách nhiệm duy trì hạ tầng mạng hoạt động ổn định, phân quyền và khắc phục sự cố kết nối."},{"key":"b","text":"Chuyển đổi số làm gia tăng mạnh nhu cầu nhân lực về bảo mật và quản trị hệ thống thông tin."},{"key":"c","text":"Kĩ thuật viên sửa chữa máy tính chỉ cần hiểu phần cứng, không cần biết gì về hệ điều hành hay giao tiếp khách hàng."},{"key":"d","text":"Học sinh có thể tra cứu chương trình đào tạo và tin tuyển dụng uy tín để tìm hiểu yêu cầu thực tế của nghề."}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"a":true,"b":true,"c":false,"d":true}'::jsonb, E'- **a, b, d) Đúng.**\n- **c) Sai:** Kĩ thuật viên bảo trì cần hiểu cả phần cứng, hệ điều hành/phần mềm và kĩ năng giao tiếp hỗ trợ người dùng.');
  END IF;

  -- 2G. Chủ đề ICT-2 - Bài 1 (HOÀN THIỆN CHUYÊN SÂU + Infographic + 3 câu kiểm tra)
  INSERT INTO public.lessons (topic_id, title, slug, summary, content_md, estimated_minutes, xp_reward, order_index, is_published, is_key_lesson)
  VALUES (
    v_topic_ict2,
    'Bài 1 (ICT). Thực hành xây dựng trang web bằng phần mềm tạo web và sản phẩm số',
    'bai-1-ict-phan-mem-tao-trang-web',
    'Nội dung chuyên sâu định hướng ICT: quy trình tạo website tĩnh đa trang (Menu, Content, Form, Footer), xuất bản trang web và nguyên tắc biên tập ảnh/video minh họa.',
    $MD$## 1. Mục tiêu bài học *(Định hướng Tin học ứng dụng – ICT)*
- Nắm vững quy trình thiết kế và xuất bản một trang web tĩnh hoàn chỉnh bằng phần mềm tạo trang web (như **Mobirise**, **Google Sites**).
- Tổ chức hợp lí các thành phần cốt lõi của trang web: **Phần đầu trang (Header)**, **Thanh điều hướng (Menu)**, **Nội dung chính (Content)**, **Biểu mẫu (Form)** và **Chân trang (Footer)**.
- Vận dụng nguyên tắc biên tập hình ảnh, video (cắt, chỉnh kích thước, ghép phụ đề, hiệu ứng chuyển cảnh) để đưa sản phẩm số chất lượng lên trang web.

## 2. Kiến thức trọng tâm
> Phần mềm tạo trang web cho phép xây dựng website chuyên nghiệp bằng thao tác **chọn mẫu (template) và kéo-thả các khối nội dung (block)** mà không cần viết toàn bộ mã HTML/CSS thủ công, nhưng vẫn đòi hỏi thiết kế **cây cấu trúc trang (sitemap)** và **liên kết điều hướng** mạch lạc.

## 3. Nội dung lý thuyết chi tiết
### 3.1. Quy trình 5 bước tạo trang web bằng phần mềm tạo web
1. **Bước 1 — Định hình ý tưởng & cấu trúc:** Xác định mục tiêu, đối tượng người xem, lập sơ đồ các trang con (*Trang chủ*, *Giới thiệu*, *Bài viết/Hoạt động*, *Liên hệ*).
2. **Bước 2 — Chuẩn bị tư liệu số:** Biên soạn văn bản, tối ưu kích thước ảnh (JPG/PNG/WebP), biên tập video ngắn có phụ đề rõ ràng.
3. **Bước 3 — Thiết kế bố cục & thanh điều hướng:** Tạo **Header** chứa logo, thanh **Menu** liên kết chính xác tới từng trang con hoặc từng mục trên trang.
4. **Bước 4 — Đưa nội dung & biểu mẫu:** Thêm khối bài viết, thư viện ảnh, nhúng video và tạo **Form** liên hệ/góp ý (họ tên, email/lớp, nội dung).
5. **Bước 5 — Xem trước & Xuất bản (Publish):** Kiểm thử hiển thị trên cả **màn hình máy tính và điện thoại (responsive)** rồi xuất bản thành tệp tĩnh (`index.html` + thư mục `assets`) hoặc đăng trực tuyến.

### 3.2. Phân biệt vai trò các khối thành phần trên trang web
| Thành phần | Vị trí | Nội dung chuẩn |
| :--- | :--- | :--- |
| **Header & Menu** | Trên cùng (cố định hoặc đầu trang) | Logo trường/CLB, các nút chuyển trang (`Trang chủ`, `Tin tức`, `Liên hệ`). |
| **Hero / Banner** | Ngay dưới Header | Ảnh chủ đạo nổi bật, tiêu đề lớn và nút kêu gọi hành động (CTA). |
| **Content** | Phần giữa trang | Khối bài viết, thẻ ảnh đại diện, video giới thiệu, biểu mẫu đăng kí. |
| **Footer** | Dưới cùng mọi trang | Bản quyền, địa chỉ trường, liên kết nhanh và thông tin liên hệ. |

## 4. Khái niệm và thuật ngữ cần nhớ
- **Trang web tĩnh (Static Website):** Website có nội dung cố định được xuất ra dưới dạng HTML/CSS/ảnh, tải rất nhanh và dễ xuất bản.
- **Thanh điều hướng (Navigation Bar / Menu):** Tập hợp siêu liên kết giúp người dùng di chuyển giữa các trang mà không bị lạc hướng.
- **Responsive Design:** Khả năng tự co giãn bố cục đẹp mắt trên cả màn hình máy tính, máy tính bảng và điện thoại.

## 5. Ví dụ minh họa
**Dự án lớp 12:** Tạo website *Kỉ yếu Lớp 12A1 — Trường THPT Trần Phú* bằng phần mềm tạo web:
- **Trang `index.html` (Trang chủ):** Banner ảnh tập thể lớp + Menu nối tới 3 trang con (`thanh-vien.html`, `hoat-dong.html`, `luu-but.html`).
- **Trang `hoat-dong.html`:** Chèn thư viện ảnh đã cắt tỉ lệ đồng đều (16:9) và đoạn phim kỉ niệm có phụ đề tiếng Việt.
- **Trang `luu-but.html`:** Chèn khối **Form** gồm ô nhập Tên, Lớp và Lời chúc.

## 6. Hình ảnh và sơ đồ trực quan
![Infographic Bố cục trang web chuẩn gồm Header, Nav, Main Content và Footer](/infographics/infographic-html-dom.jpg)

## 7. Tình huống thực tế
Khi xuất bản website tạo bằng Mobirise ra thư mục máy tính rồi chỉ gửi riêng tệp `index.html` cho giáo viên chấm bài (quên gửi thư mục `assets` đi kèm), trang web mở lên sẽ **mất toàn bộ hình ảnh và định dạng CSS**. Cách đúng là nén toàn bộ thư mục dự án xuất bản hoặc đưa lên nền tảng lưu trữ tĩnh.

## 8. Lỗi học sinh thường gặp
- **Liên kết chết (Broken link):** Đổi tên trang con nhưng không cập nhật lại liên kết trên thanh Menu.
- **Chèn ảnh gốc dung lượng quá lớn (5–10MB/ảnh):** Làm trang web mở trên điện thoại tải rất chậm.
- **Quên đặt tên trang chủ là `index.html`:** Làm máy chủ web không tự nhận diện được trang mở đầu.

## 9. Nội dung cần ghi nhớ
1. Bố cục website chuẩn gồm: **Header/Menu → Banner → Content (Bài viết, Ảnh, Form) → Footer**.
2. Luôn kiểm tra hiển thị trên cả **Desktop và Mobile** trước khi xuất bản.
3. Khi chia sẻ gói web tĩnh đã xuất bản, phải giữ đầy đủ tệp `index.html` và thư mục tài nguyên (`assets`).

## 10. Hướng dẫn tự kiểm tra
Hoàn thành 3 câu hỏi tự kiểm tra bên dưới để hoàn thành bài học nhánh ICT.$MD$,
    20, 30, 1, true, true
  )
  ON CONFLICT (slug) DO UPDATE SET
    title = EXCLUDED.title,
    summary = EXCLUDED.summary,
    content_md = EXCLUDED.content_md,
    is_key_lesson = EXCLUDED.is_key_lesson,
    is_published = EXCLUDED.is_published
  RETURNING id INTO v_lesson_id;

  IF NOT EXISTS (SELECT 1 FROM public.questions WHERE lesson_id = v_lesson_id AND is_lesson_check = true) THEN
    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_topic_ict2, v_lesson_id, 'mcq', 'biet', 'ict',
      'Thành phần nào của trang web chứa các liên kết chính giúp người dùng chuyển qua lại giữa các trang con?',
      '[{"key":"A","text":"Thanh điều hướng (Menu / Navigation)"},{"key":"B","text":"Chân trang (Footer) chỉ chứa bản quyền"},{"key":"C","text":"Biểu mẫu nhập phản hồi (Form)"},{"key":"D","text":"Ảnh đại diện bài viết"}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"A"}'::jsonb, 'Thanh điều hướng (Menu/Navigation) thường đặt ở phần đầu trang giúp người truy cập di chuyển nhanh tới các trang con.');

    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_topic_ict2, v_lesson_id, 'mcq', 'hieu', 'ict',
      'Sau khi xuất bản một website tĩnh ra thư mục máy tính, học sinh chỉ gửi duy nhất tệp `index.html` (không gửi thư mục `assets`) cho giáo viên. Điều gì sẽ xảy ra khi mở tệp đó?',
      '[{"key":"A","text":"Trang web bị mất hình ảnh và mất định dạng giao diện CSS."},{"key":"B","text":"Trang web tự động tải lại ảnh từ máy học sinh qua Bluetooth."},{"key":"C","text":"Trang web hiển thị đầy đủ hình ảnh như bình thường."},{"key":"D","text":"Tệp index.html sẽ tự chuyển thành tệp video."}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"A"}'::jsonb, 'Tệp `index.html` tham chiếu tương đối tới hình ảnh và CSS nằm trong thư mục `assets`; thiếu thư mục này trang sẽ mất ảnh và định dạng.');

    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_topic_ict2, v_lesson_id, 'true_false_group', 'hieu', 'ict',
      'Xét quy trình thiết kế website CLB Tin học bằng phần mềm tạo trang web (như Mobirise / Google Sites):',
      '[{"key":"a","text":"Nên xây dựng sơ đồ các trang con và chuẩn bị trước ảnh, văn bản trước khi kéo-thả thiết kế."},{"key":"b","text":"Cần kiểm tra chế độ xem trước trên cả màn hình máy tính và điện thoại trước khi xuất bản."},{"key":"c","text":"Phần mềm tạo trang web bắt buộc người dùng phải tự viết toàn bộ mã nguồn CSS bằng tay mới tạo được giao diện."},{"key":"d","text":"Có thể chèn khối biểu mẫu (Form) để thu thập đăng kí tham gia câu lạc bộ từ học sinh."}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"a":true,"b":true,"c":false,"d":true}'::jsonb, E'- **a, b, d) Đúng.**\n- **c) Sai:** Điểm mạnh của phần mềm tạo trang web là cung cấp sẵn các khối mẫu kéo-thả, không yêu cầu tự viết toàn bộ CSS thủ công.');
  END IF;

  -- 2H. Chủ đề CS-1 - Bài 1 (HOÀN THIỆN CHUYÊN SÂU + Infographic ML/DS + 3 câu kiểm tra)
  INSERT INTO public.lessons (topic_id, title, slug, summary, content_md, estimated_minutes, xp_reward, order_index, is_published, is_key_lesson)
  VALUES (
    v_topic_cs1,
    'Bài 1 (CS). Học máy (Machine Learning), Khoa học dữ liệu và Kĩ thuật mô phỏng',
    'bai-1-cs-hoc-may-va-khoa-hoc-du-lieu',
    'Nội dung chuyên sâu định hướng CS: quan hệ AI – ML – DL, quy trình 4 bước huấn luyện mô hình học máy, học có giám sát vs không giám sát, Khoa học dữ liệu và phần mềm mô phỏng.',
    $MD$## 1. Mục tiêu bài học *(Định hướng Khoa học máy tính – CS)*
- Giải thích được khái niệm **Học máy (Machine Learning)** và mối quan hệ bao hàm giữa **Trí tuệ nhân tạo (AI) ⊃ Học máy (ML) ⊃ Học sâu (DL)**.
- Phân biệt rõ **Học có giám sát (Supervised Learning)** và **Học không giám sát (Unsupervised Learning)** qua các bài toán điển hình.
- Trình bày được mục tiêu, vai trò của máy tính trong **Khoa học dữ liệu (Data Science)** và lợi ích của **phần mềm mô phỏng**.

## 2. Kiến thức trọng tâm
> **Học máy** là nhánh cốt lõi của AI cho phép máy tính tự học quy luật từ dữ liệu mà không cần lập trình cứng từng luật. **Học có giám sát** học từ dữ liệu **đã gán nhãn** (phân loại, hồi quy); **Học không giám sát** khám phá cấu trúc ẩn từ dữ liệu **chưa gán nhãn** (phân cụm).

## 3. Nội dung lý thuyết chi tiết
### 3.1. Quy trình 4 bước "học" của mô hình Học máy
1. **Thu thập & chuẩn bị dữ liệu:** Tập hợp mẫu dữ liệu đầy đủ, làm sạch nhiễu và chia thành tập huấn luyện (training) + tập kiểm thử (testing).
2. **Trích xuất đặc trưng (Feature Extraction):** Lựa chọn các thuộc tính đại diện quan trọng làm đầu vào cho mô hình (ví dụ: từ khóa, người gửi, liên kết trong bài toán lọc thư rác).
3. **Huấn luyện mô hình:** Dùng thuật toán để mô hình học quy luật từ dữ liệu đầu vào phục vụ dự báo, phân loại hoặc phân cụm.
4. **Triển khai & đánh giá điều chỉnh:** Kiểm thử độ chính xác trên dữ liệu mới; tinh chỉnh tham số hoặc bổ sung dữ liệu nếu mô hình còn sai lệch.

### 3.2. So sánh Học có giám sát và Học không giám sát
| Tiêu chí | Học có giám sát (Supervised Learning) | Học không giám sát (Unsupervised Learning) |
| :--- | :--- | :--- |
| **Dữ liệu đầu vào** | Dữ liệu **đã được gán nhãn** (có đáp án mẫu). | Dữ liệu **chưa gán nhãn** (chưa biết trước nhóm/đáp án). |
| **Mục tiêu** | Dự đoán giá trị hoặc gán nhãn cho dữ liệu mới. | Khám phá cấu trúc ẩn, nhóm các đối tượng tương đồng. |
| **Bài toán tiêu biểu** | Lọc thư rác (Spam/Không Spam), chẩn đoán bệnh từ ảnh X-quang, dự báo doanh số/giá nhà. | Phân cụm khách hàng theo hành vi mua sắm, phát hiện giao dịch bất thường. |

### 3.3. Khoa học dữ liệu & Phần mềm mô phỏng
- **Khoa học dữ liệu (Data Science):** Kết hợp **Toán – Thống kê**, **Tin học (thuật toán, xử lí dữ liệu lớn)** và **tri thức chuyên ngành** để rút trích thông tin, tri thức hữu ích hỗ trợ ra quyết định. Máy tính và thuật toán hiệu quả giúp xử lí hàng triệu bản ghi trong thời gian ngắn — điều con người không thể tính thủ công.
- **Kĩ thuật & phần mềm mô phỏng:** Mô hình hóa hiện tượng tự nhiên/kĩ thuật trên máy tính (vd: PhET mô phỏng thí nghiệm Vật lí/Hóa học, mô phỏng giao thông, khí hậu, bay huấn luyện phi công) giúp **giảm chi phí, tránh nguy hiểm và lặp lại thí nghiệm linh hoạt**.

## 4. Khái niệm và thuật ngữ cần nhớ
- **Học máy (ML):** Tập con của AI, tập trung vào thuật toán học từ dữ liệu.
- **Học sâu (DL):** Tập con của ML, sử dụng mạng nơ-ron nhiều tầng để xử lí ảnh, giọng nói, ngôn ngữ phức tạp.
- **Phân loại (Classification) & Hồi quy (Regression):** Hai dạng chính của Học có giám sát.
- **Phân cụm (Clustering):** Dạng tiêu biểu của Học không giám sát.

## 5. Ví dụ minh họa
- **Lọc thư rác (Email Spam Filtering):** Hệ thống được huấn luyện trên hàng trăm nghìn email đã gắn nhãn `Spam` hoặc `Bình thường` (Học có giám sát). Dựa trên tần suất từ khóa và thông tin người gửi, mô hình tự động phân loại email mới đến.
- **Mô phỏng thí nghiệm mạch điện (PhET):** Học sinh thay đổi điện trở, hiệu điện thế và quan sát cường độ dòng điện tức thì mà không lo chập cháy thiết bị thật.

## 6. Hình ảnh và sơ đồ trực quan
![Infographic Mối quan hệ AI – Học máy – Học sâu, phân biệt Học có giám sát / Không giám sát và quy trình Khoa học dữ liệu](/infographics/infographic-ml-datascience.jpg)

## 7. Tình huống thực tế
Một chuỗi siêu thị phân tích hàng triệu hóa đơn bán hàng bằng Khoa học dữ liệu để phát hiện các mặt hàng thường được mua cùng nhau, từ đó sắp xếp kệ hàng hợp lí và tối ưu lượng hàng tồn kho.

## 8. Lỗi học sinh thường gặp
- **Nhầm Học máy bao trùm Trí tuệ nhân tạo:** Thực tế **AI rộng hơn ML**, và **ML rộng hơn DL** (`AI ⊃ ML ⊃ DL`).
- **Nhầm Phân loại với Phân cụm:** Phân loại biết trước nhãn (có giám sát); Phân cụm chưa có nhãn (không giám sát).

## 9. Nội dung cần ghi nhớ
1. Quan hệ bao hàm: **Trí tuệ nhân tạo (AI) ⊃ Học máy (ML) ⊃ Học sâu (DL)**.
2. **Có giám sát** = dữ liệu có nhãn (phân loại, hồi quy); **Không giám sát** = dữ liệu không nhãn (phân cụm).
3. **Phần mềm mô phỏng** giúp thử nghiệm an toàn, tiết kiệm chi phí và trực quan hóa hiện tượng khó quan sát trực tiếp.

## 10. Hướng dẫn tự kiểm tra
Hoàn thành 3 câu hỏi tự kiểm tra bên dưới để hoàn thành bài học nhánh CS.$MD$,
    25, 35, 1, true, true
  )
  ON CONFLICT (slug) DO UPDATE SET
    title = EXCLUDED.title,
    summary = EXCLUDED.summary,
    content_md = EXCLUDED.content_md,
    is_key_lesson = EXCLUDED.is_key_lesson,
    is_published = EXCLUDED.is_published
  RETURNING id INTO v_lesson_id;

  IF NOT EXISTS (SELECT 1 FROM public.questions WHERE lesson_id = v_lesson_id AND is_lesson_check = true) THEN
    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_topic_cs1, v_lesson_id, 'mcq', 'biet', 'cs',
      'Mối quan hệ bao hàm nào sau đây là **chính xác** giữa Trí tuệ nhân tạo (AI), Học máy (ML) và Học sâu (DL)?',
      '[{"key":"A","text":"Học sâu (DL) là một nhánh của Học máy (ML), và Học máy là một lĩnh vực thuộc Trí tuệ nhân tạo (AI)."},{"key":"B","text":"Trí tuệ nhân tạo (AI) là một nhánh nhỏ nằm bên trong Học sâu (DL)."},{"key":"C","text":"Học máy và Trí tuệ nhân tạo là hai lĩnh vực hoàn toàn tách biệt, không giao nhau."},{"key":"D","text":"Học sâu (DL) bao trùm cả Học máy và Khoa học dữ liệu."}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"A"}'::jsonb, 'Ta có quan hệ bao hàm chuẩn: `AI ⊃ Machine Learning (ML) ⊃ Deep Learning (DL)`.');

    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_topic_cs1, v_lesson_id, 'mcq', 'hieu', 'cs',
      'Bài toán nhóm 10.000 khách hàng thành các nhóm có hành vi mua sắm tương đồng **mà chưa có nhãn nhóm định sẵn** thuộc phương pháp nào?',
      '[{"key":"A","text":"Học không giám sát (Unsupervised Learning)"},{"key":"B","text":"Học có giám sát (Supervised Learning)"},{"key":"C","text":"Tìm kiếm nhị phân"},{"key":"D","text":"Lập trình tuyến tính tĩnh"}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"A"}'::jsonb, 'Dữ liệu chưa có nhãn đầu ra và mục tiêu là tìm các cụm tương đồng (clustering) thuộc Học không giám sát.');

    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_topic_cs1, v_lesson_id, 'true_false_group', 'hieu', 'cs',
      'Xét các phát biểu về Học máy, Khoa học dữ liệu và Kĩ thuật mô phỏng:',
      '[{"key":"a","text":"Hệ thống lọc thư rác huấn luyện trên tập email đã đánh dấu Spam/Không Spam là ứng dụng của Học có giám sát."},{"key":"b","text":"Khoa học dữ liệu kết hợp kiến thức Toán – Thống kê, Tin học và tri thức lĩnh vực chuyên ngành để khai phá tri thức từ dữ liệu."},{"key":"c","text":"Phần mềm mô phỏng giúp thực hiện các thí nghiệm nguy hiểm hoặc tốn kém một cách an toàn và lặp lại nhiều lần."},{"key":"d","text":"Trong Học không giám sát, toàn bộ dữ liệu huấn luyện bắt buộc phải được con người gán nhãn đáp án trước."}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"a":true,"b":true,"c":true,"d":false}'::jsonb, E'- **a, b, c) Đúng.**\n- **d) Sai:** Học không giám sát làm việc trên dữ liệu **không có nhãn**.');
  END IF;

  -- 2I. Chủ đề CS-2 - Bài 2 (MỚI): Thiết kế mô-đun, Làm mịn dần, Mảng 2 chiều, Danh sách liên kết & Kiểm thử
  INSERT INTO public.lessons (topic_id, title, slug, summary, content_md, estimated_minutes, xp_reward, order_index, is_published, is_key_lesson)
  VALUES (
    v_topic_cs2,
    'Bài 2 (CS). Thiết kế mô-đun, Mảng 2 chiều, Danh sách liên kết và Kiểm thử',
    'bai-2-cs-thiet-ke-mo-dun-mang-2-chieu-kiem-thu',
    'Nội dung chuyên sâu nhánh CS: phương pháp làm mịn dần, thiết kế mô-đun tái sử dụng thư viện, mảng 1–2 chiều, khái niệm danh sách liên kết và bản chất của kiểm thử chương trình.',
    $MD$## 1. Mục tiêu bài học *(Định hướng Khoa học máy tính – CS)*
- Giải thích và vận dụng được phương pháp **làm mịn dần (Stepwise Refinement)** và **thiết kế mô-đun (Modular Design)** trong lập trình.
- Biết biểu diễn và thao tác dữ liệu với **mảng một chiều, mảng hai chiều (ma trận)** và hiểu nguyên lí tổ chức của **danh sách liên kết (Linked List)**.
- Hiểu rõ vai trò và giới hạn của **kiểm thử chương trình (Testing)**: giúp phát hiện lỗi, tăng độ tin cậy nhưng **không chứng minh được tuyệt đối** tính đúng của chương trình.

## 2. Kiến thức trọng tâm
> **Thiết kế mô-đun** chia bài toán lớn thành các hàm/thư viện nhỏ độc lập giúp: **nhiều người lập trình đồng thời, dễ bảo trì, dễ kiểm thử và tái sử dụng mã nguồn**. **Kiểm thử** chỉ có thể chỉ ra sự tồn tại của lỗi, **không chứng minh được chương trình hoàn toàn không còn lỗi**.

## 3. Nội dung lý thuyết chi tiết
### 3.1. So sánh Mảng và Danh sách liên kết
| Tiêu chí | Mảng (Array / List 1–2 chiều) | Danh sách liên kết (Linked List) |
| :--- | :--- | :--- |
| **Cách lưu trữ** | Các phần tử lưu liên tiếp nhau theo chỉ số. | Gồm các nút (**Node**), mỗi nút chứa **dữ liệu** và **liên kết (con trỏ)** tới nút kế tiếp. |
| **Truy cập phần tử thứ `i`** | Rất nhanh `O(1)` qua chỉ số `a[i]` (hoặc `a[i][j]` với mảng 2 chiều). | Phải duyệt tuần tự từ nút đầu (`Head`) → `O(n)`. |
| **Chèn / Xóa ở đầu hoặc giữa** | Phải dịch chuyển các phần tử phía sau → `O(n)`. | Chỉ cần đổi lại liên kết (con trỏ) khi đã có vị trí nút → `O(1)`. |

### 3.2. Phương pháp làm mịn dần & Thiết kế mô-đun
- **Làm mịn dần (từ trên xuống – Top-down):** Bắt đầu từ mô tả tổng quát bài toán lớn → tách dần thành các bài toán con nhỏ hơn → chi tiết hóa từng bước cho đến khi viết được thành các lệnh cụ thể.
- **Tạo thư viện (Module) trong Python:** Lưu các hàm dùng chung trong tệp `tien_ich.py`, sau đó các chương trình khác chỉ cần gọi `import tien_ich`.

## 4. Khái niệm và thuật ngữ cần nhớ
- **Mảng hai chiều (2D Array):** Cấu trúc dạng bảng gồm hàng `i` và cột `j`, truy cập qua `a[i][j]`.
- **Nút (Node):** Phần tử cơ bản của danh sách liên kết gồm 2 phần: `data` (giá trị) và `next` (tham chiếu nút tiếp theo).
- **Ca kiểm thử (Test case):** Bộ dữ liệu đầu vào kèm kết quả đầu ra mong đợi dùng để kiểm tra chương trình (gồm trường hợp thường và trường hợp biên).

## 5. Ví dụ minh họa (kèm mã nguồn Python mảng 2 chiều & thiết kế mô-đun)
```python
# Thiết kế mô-đun: Tách hàm tính điểm trung bình từng học sinh trên mảng 2 chiều
def tinh_diem_tb_hang(bang_diem, hang):
    tong = 0
    so_mon = len(bang_diem[hang])
    for j in range(so_mon):
        tong += bang_diem[hang][j]
    return round(tong / so_mon, 2)

def tim_diem_cao_nhat(bang_diem):
    lon_nhat = bang_diem[0][0]
    for hang in bang_diem:
        for diem in hang:
            if diem > lon_nhat:
                lon_nhat = diem
    return lon_nhat

# Mảng 2 chiều: 3 học sinh x 3 môn (Toán, Văn, Tin)
diem_lop = [
    [8.0, 7.5, 9.5],
    [9.0, 8.5, 10.0],
    [7.0, 8.0, 8.5]
]

print("Điểm TB học sinh 0:", tinh_diem_tb_hang(diem_lop, 0))   # 8.33
print("Điểm cao nhất bảng:", tim_diem_cao_nhat(diem_lop))     # 10.0
```
**Giải thích chi tiết:**
- `diem_lop[1][2]` truy cập hàng chỉ số `1` (học sinh thứ hai), cột chỉ số `2` (môn Tin) → giá trị **`10.0`**.
- Việc tách thành 2 hàm độc lập `tinh_diem_tb_hang` và `tim_diem_cao_nhat` giúp kiểm thử từng hàm riêng biệt và dễ mở rộng thêm thống kê mới.

## 6. Hình ảnh và sơ đồ trực quan
![Infographic Cấu trúc dữ liệu, vòng lặp và thiết kế hàm mô-đun trong Python](/infographics/infographic-python-basics.jpg)

## 7. Tình huống thực tế
Khi kiểm thử hàm tìm giá trị lớn nhất của một dãy số, nếu chỉ thử dãy số dương `[1, 5, 3]` mà quên thử **trường hợp biên** (dãy toàn số âm `[-5, -2, -9]`), lỗi khởi tạo sai `max_val = 0` sẽ bị lọt qua! Vì vậy cần thiết kế test case phủ cả dữ liệu biên.

## 8. Lỗi học sinh thường gặp
- **Nhầm hàng và cột trong mảng 2 chiều:** `a[i][j]` luôn là **hàng `i`, cột `j`**.
- **Tin rằng vượt qua vài test case nghĩa là chương trình 100% đúng:** Kiểm thử chỉ giúp phát hiện lỗi và nâng cao độ tin cậy, không thay thế chứng minh toán học tính đúng của thuật toán.

## 9. Nội dung cần ghi nhớ
1. Thiết kế mô-đun & làm mịn dần giúp làm việc nhóm song song, dễ bảo trì và tái sử dụng thư viện.
2. Mảng truy cập chỉ số `O(1)`; danh sách liên kết linh hoạt khi chèn/xóa nút nhờ con trỏ `next`.
3. Kiểm thử phát hiện lỗi và tăng độ tin cậy, nhưng **chưa chứng minh được tính đúng tuyệt đối** của chương trình.

## 10. Hướng dẫn tự kiểm tra
Hoàn thành 2 câu hỏi tự kiểm tra bên dưới để hoàn thành bài học nhánh CS.$MD$,
    25, 35, 2, true, false
  )
  ON CONFLICT (slug) DO UPDATE SET
    title = EXCLUDED.title,
    summary = EXCLUDED.summary,
    content_md = EXCLUDED.content_md,
    order_index = EXCLUDED.order_index,
    is_published = EXCLUDED.is_published
  RETURNING id INTO v_lesson_id;

  IF NOT EXISTS (SELECT 1 FROM public.questions WHERE lesson_id = v_lesson_id AND is_lesson_check = true) THEN
    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_topic_cs2, v_lesson_id, 'mcq', 'biet', 'cs',
      'Phát biểu nào sau đây **đúng** về vai trò của **kiểm thử chương trình (Testing)**?',
      '[{"key":"A","text":"Giúp phát hiện lỗi và làm tăng độ tin cậy của chương trình nhưng chưa chứng minh được tính đúng tuyệt đối của chương trình."},{"key":"B","text":"Chứng minh tuyệt đối chương trình không bao giờ xảy ra lỗi với mọi bộ dữ liệu."},{"key":"C","text":"Chỉ cần chạy thử đúng 1 bộ dữ liệu duy nhất là đủ."},{"key":"D","text":"Thay thế hoàn toàn bước thiết kế thuật toán."}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"A"}'::jsonb, 'Theo Chương trình GDPT 2018 (11F CS), kiểm thử giúp phát hiện lỗi và tăng độ tin cậy nhưng không chứng minh được tính đúng hoàn toàn của chương trình.');

    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_topic_cs2, v_lesson_id, 'true_false_group', 'hieu', 'cs',
      E'Cho mảng hai chiều Python:\n```python\na = [\n    [1, 4, 7],\n    [2, 5, 8]\n]\n```\nXét các phát biểu sau:',
      '[{"key":"a","text":"Mảng a có 2 hàng và 3 cột."},{"key":"b","text":"Giá trị của a[1][2] là 8."},{"key":"c","text":"Chia chương trình thành các mô-đun độc lập giúp nhiều lập trình viên làm việc đồng thời và dễ bảo trì."},{"key":"d","text":"Trong danh sách liên kết, ta có thể truy cập trực tiếp phần tử ở vị trí bất kì trong O(1) mà không cần duyệt từ đầu."}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"a":true,"b":true,"c":true,"d":false}'::jsonb, E'- **a, b, c) Đúng:** `a[1]` là hàng thứ hai `[2, 5, 8]`, phần tử chỉ số `2` là `8`.\n- **d) Sai:** Danh sách liên kết phải duyệt tuần tự từ nút đầu `O(n)` để đến phần tử vị trí `i`.');
  END IF;
END $$;

-- ============================================================================
-- 0012_visual_31_lessons_curriculum.sql
-- Tổ chức trọn bộ 31 bài học lý thuyết trực quan (2–6 bài/chủ đề trên đủ 11 chủ đề
-- phân theo lớp 12 / 11 / 10): trình bày dạng sơ đồ, bảng đối chiếu, khối kiến thức
-- ngắn gọn dễ học, mã nguồn mẫu, bẫy đề thi và 10 Infographic + câu hỏi tự kiểm tra.
-- Chạy lại nhiều lần hoàn toàn an toàn (idempotent).
-- ============================================================================

DO $$
DECLARE
  v_12a      uuid;
  v_12b      uuid;
  v_12d      uuid;
  v_12f      uuid;
  v_12g      uuid;
  v_12f_ict  uuid;
  v_12f_cs   uuid;
  v_11f      uuid;
  v_11f_ict  uuid;
  v_11f_cs   uuid;
  v_10f      uuid;
  v_lesson_id uuid;
  v_q_id      uuid;
BEGIN
  SELECT id INTO v_12a      FROM public.topics WHERE code IN ('12-A', 'A') LIMIT 1;
  SELECT id INTO v_12b      FROM public.topics WHERE code IN ('12-B', 'B') LIMIT 1;
  SELECT id INTO v_12d      FROM public.topics WHERE code IN ('12-D', 'D') LIMIT 1;
  SELECT id INTO v_12f      FROM public.topics WHERE code IN ('12-F', 'F') LIMIT 1;
  SELECT id INTO v_12g      FROM public.topics WHERE code IN ('12-G', 'G') LIMIT 1;
  SELECT id INTO v_12f_ict  FROM public.topics WHERE code IN ('12-F-ICT', 'ICT-2') LIMIT 1;
  SELECT id INTO v_12f_cs   FROM public.topics WHERE code IN ('12-F-CS', 'CS-1') LIMIT 1;
  SELECT id INTO v_11f      FROM public.topics WHERE code IN ('11-F', 'CSDL') LIMIT 1;
  SELECT id INTO v_11f_ict  FROM public.topics WHERE code IN ('11-F-ICT', 'ICT-1') LIMIT 1;
  SELECT id INTO v_11f_cs   FROM public.topics WHERE code IN ('11-F-CS', 'CS-2') LIMIT 1;
  SELECT id INTO v_10f      FROM public.topics WHERE code IN ('10-F', 'LT') LIMIT 1;

  -- [12-A] Bài 1. Khái niệm, 5 đặc trưng cốt lõi và phân loại Trí tuệ nhân tạo (AI)
  INSERT INTO public.lessons (topic_id, title, slug, summary, content_md, estimated_minutes, xp_reward, order_index, is_published, is_key_lesson)
  VALUES (
    v_12a,
    'Bài 1. Khái niệm, 5 đặc trưng cốt lõi và phân loại Trí tuệ nhân tạo (AI)',
    'bai-1-gioi-thieu-tri-tue-nhan-tao-ai',
    'Sơ đồ 5 năng lực cốt lõi của AI, mốc lịch sử Turing 1950 – Dartmouth 1956 và bảng so sánh AI hẹp (ANI) với AI tổng quát (AGI).',
    $MD$## 🎯 Mục tiêu bài học
- Nắm gọn khái niệm **Trí tuệ nhân tạo (AI)** và 2 mốc lịch sử: **Turing (1950)** – **Dartmouth (1956)**.
- Thuộc lòng **5 đặc trưng cốt lõi** của một hệ thống AI.
- Phân biệt rõ **AI hẹp (ANI)** và **AI tổng quát (AGI)**.

## 🗺️ Sơ đồ tổng quan AI
![Infographic Trí tuệ nhân tạo: 5 đặc trưng cốt lõi và so sánh AI hẹp với AI tổng quát](/infographics/infographic-ai.jpg)

```text
            ┌────────────────────────────────────────┐
            │        TRÍ TUỆ NHÂN TẠO (AI)           │
            │  Máy tính thực hiện tác vụ trí tuệ     │
            └───────────────────┬────────────────────┘
                                │
        ┌───────────────────────┼───────────────────────┐
        ▼                       ▼                       ▼
  [5 ĐẶC TRƯNG]          [PHÂN LOẠI AI]          [MỐC LỊCH SỬ]
  1. Học (Learn)         • AI hẹp (ANI):         • 1950: Phép thử
  2. Suy luận              1 nhiệm vụ cụ thể       Alan Turing
  3. Nhận thức             (hiện nay đang dùng)  • 1956: Hội thảo
  4. Hiểu ngôn ngữ       • AI tổng quát (AGI):     Dartmouth (John
  5. Giải quyết vấn đề     đa nhiệm như người      McCarthy đặt tên)
                           (mục tiêu tương lai)
```

## 📊 Bảng so sánh: AI hẹp (ANI) vs AI tổng quát (AGI)
| Tiêu chí | AI hẹp / AI yếu (ANI) | AI tổng quát / AI mạnh (AGI) |
| :--- | :--- | :--- |
| **Phạm vi** | Giỏi **1 nhiệm vụ cụ thể** (nhận mặt, dịch thuật, chơi cờ) | Tự học, giải quyết **mọi vấn đề đa lĩnh vực** như con người |
| **Hiện trạng** | **Đang phổ biến** trong mọi ứng dụng hiện nay | **Chưa xuất hiện** ngoài thực tế (đang nghiên cứu) |
| **Ví dụ** | MYCIN (y tế), AlphaGo, Siri, Google Translate, ChatGPT | Chưa có hệ thống đạt chuẩn AGI hoàn chỉnh |

## 💡 Ví dụ minh họa
- **Ví dụ phân biệt AI vs Thiết bị tự động thường:**
  - *Có phải AI:* **Camera nhận dạng khuôn mặt mở khóa điện thoại** (học đặc trưng khuôn mặt từ dữ liệu, nhận diện được ngay cả khi đổi góc chụp/ánh sáng) → **AI hẹp (ANI)**.
  - *Không phải AI:* **Máy điều hòa tự ngắt khi đạt 26°C** → chỉ so sánh ngưỡng cảm biến cố định, không có khả năng học hay suy luận.

## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Nhầm ChatGPT / xe tự hành là AI tổng quát (AGI):** Sai! Mọi hệ thống AI hiện nay (kể cả ChatGPT) vẫn thuộc **AI hẹp (ANI)**.
- **⚠️ Nhầm máy giặt / nồi cơm hẹn giờ là AI:** Các thiết bị chỉ chạy theo luật cố định cài sẵn, **không có khả năng học từ dữ liệu**, không phải AI.

## ⚡ Ghi nhớ trong 30 giây
1. **5 năng lực AI:** Học – Suy luận – Nhận thức – Hiểu ngôn ngữ – Giải quyết vấn đề.
2. **Mọi AI hiện nay = AI hẹp (ANI)**; **AGI** vẫn là mục tiêu tương lai.
3. **1950:** Phép thử Turing · **1956:** Hội thảo Dartmouth chính thức khai sinh thuật ngữ AI.$MD$,
    12, 25, 1, true, true
  )
  ON CONFLICT (slug) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    title = EXCLUDED.title,
    summary = EXCLUDED.summary,
    content_md = EXCLUDED.content_md,
    estimated_minutes = EXCLUDED.estimated_minutes,
    xp_reward = EXCLUDED.xp_reward,
    order_index = EXCLUDED.order_index,
    is_published = EXCLUDED.is_published,
    is_key_lesson = EXCLUDED.is_key_lesson
  RETURNING id INTO v_lesson_id;

  -- [12-A] Bài 2. Ứng dụng điển hình và 5 cảnh báo rủi ro của AI
  INSERT INTO public.lessons (topic_id, title, slug, summary, content_md, estimated_minutes, xp_reward, order_index, is_published, is_key_lesson)
  VALUES (
    v_12a,
    'Bài 2. Ứng dụng điển hình và 5 cảnh báo rủi ro của AI',
    'bai-2-ung-dung-va-canh-bao-rui-ro-ai',
    'Khối tổng hợp các nhánh ứng dụng AI (Thị giác máy tính, NLP, y tế, giao thông, nông nghiệp) và 5 nhóm rủi ro đạo đức – pháp lí cần cảnh giác.',
    $MD$## 🎯 Mục tiêu bài học
- Nhận diện nhanh ứng dụng AI thuộc **Thị giác máy tính (CV)**, **Xử lí ngôn ngữ tự nhiên (NLP)** và **Điều khiển tự động**.
- Nắm chắc **5 nhóm cảnh báo rủi ro** khi phát triển và sử dụng AI.

## 📊 Khối 1: Bản đồ ứng dụng điển hình của AI
| Nhánh kĩ thuật AI | Ứng dụng thực tế dễ gặp trong đề thi |
| :--- | :--- |
| **Thị giác máy tính (Computer Vision)** | Nhận dạng khuôn mặt mở khóa điện thoại, đọc chữ viết tay (OCR), đọc phim X-quang/MRI, nhận diện biển báo |
| **Xử lí ngôn ngữ tự nhiên (NLP)** | Dịch tự động, chuyển giọng nói ↔ văn bản, trợ lí ảo (Siri, Google Assistant), Chatbot |
| **Điều khiển tự động & Robotics** | Xe tự hành, UAV tránh vật cản, robot phân loại kho hàng, hệ chuyên gia **MYCIN** (y tế) |
| **Nông nghiệp & Tài chính** | Tưới tiêu thông minh theo cảm biến, phát hiện gian lận thẻ tín dụng, chấm điểm tín dụng |

## 🗺️ Khối 2: 5 cảnh báo rủi ro của AI
```text
                 ⚠️ 5 RỦI RO CỐT LÕI CỦA AI
  ┌──────────────────────────────────────────────────────┐
  │ 1. QUYỀN RIÊNG TƯ  → Thu thập dữ liệu khuôn mặt/hành vi│
  │ 2. DEEPFAKE & TIN GIẢ → Giả giọng nói, ghép mặt lừa đảo│
  │ 3. THIÊN LỆCH (BIAS) → Dữ liệu lệch → quyết định bất công│
  │ 4. VIỆC LÀM & LỆ THUỘC → Tự động hóa công việc lặp lại │
  │ 5. AN TOÀN & PHÁP LÍ → AI không tự chịu trách nhiệm    │
  └──────────────────────────────────────────────────────┘
```

## 💡 Ví dụ minh họa
- **Tình huống thực tế (Y tế & An toàn):** Bác sĩ dùng hệ thống AI đọc ảnh chụp phổi phát hiện nốt mờ nghi ngờ, nhưng **bác sĩ vẫn là người kiểm chứng, chẩn đoán cuối cùng và chịu trách nhiệm pháp lí**.
- **Tình huống phòng tránh Deepfake:** Nhận cuộc gọi video từ "người thân" vay tiền gấp có biểu cảm hơi cứng → **tắt máy và gọi trực tiếp số điện thoại đã lưu** để xác minh trước khi chuyển khoản.

## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Cho rằng AI có thể tự chịu trách nhiệm pháp lí:** Sai! AI **không có tư cách pháp nhân**; trách nhiệm luôn thuộc về con người/tổ chức vận hành.
- **⚠️ Tin tuyệt đối vào Chatbot AI:** AI tạo sinh vẫn có thể sinh thông tin sai (*ảo giác AI*), luôn phải kiểm chứng nguồn tin cậy.

## ⚡ Ghi nhớ trong 30 giây
1. **Ảnh/Video/Khuôn mặt/Chữ viết tay** → Thị giác máy tính; **Giọng nói/Dịch/Chatbot** → NLP.
2. **MYCIN** = hệ chuyên gia nổi tiếng trong lĩnh vực **Y tế**.
3. AI là **công cụ hỗ trợ**, không có cảm xúc thật và không thay thế trách nhiệm của con người.$MD$,
    12, 25, 2, true, false
  )
  ON CONFLICT (slug) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    title = EXCLUDED.title,
    summary = EXCLUDED.summary,
    content_md = EXCLUDED.content_md,
    estimated_minutes = EXCLUDED.estimated_minutes,
    xp_reward = EXCLUDED.xp_reward,
    order_index = EXCLUDED.order_index,
    is_published = EXCLUDED.is_published,
    is_key_lesson = EXCLUDED.is_key_lesson
  RETURNING id INTO v_lesson_id;

  -- [12-B] Bài 1. Thiết bị mạng thông dụng (Modem, Router, Switch, Hub, WAP)
  INSERT INTO public.lessons (topic_id, title, slug, summary, content_md, estimated_minutes, xp_reward, order_index, is_published, is_key_lesson)
  VALUES (
    v_12b,
    'Bài 1. Thiết bị mạng thông dụng (Modem, Router, Switch, Hub, WAP)',
    'bai-1-thiet-bi-mang-va-giao-thuc-tcp-ip',
    'Sơ đồ kết nối thực tế từ Internet vào mạng LAN/WLAN và bảng phân biệt nhanh chức năng từng thiết bị mạng.',
    $MD$## 🎯 Mục tiêu bài học
- Phân biệt chính xác chức năng của **Modem, Router, Switch, Hub, Access Point (WAP)** và **cáp mạng**.
- Đọc hiểu sơ đồ kết nối thiết bị từ nhà mạng (ISP) đến máy tính, máy in, điện thoại.

## 🗺️ Sơ đồ kết nối mạng chuẩn
![Infographic Thiết bị mạng thông dụng và kiến trúc mạng TCP/IP](/infographics/infographic-network.jpg)

```text
[ Internet (ISP) ] ──Cáp quang──► [ MODEM ] ──► [ ROUTER ]
                                                    │
                        ┌───────────────────────────┴───────────────────────────┐
                        ▼                                                       ▼
               [ SWITCH (Mạng LAN) ]                                  [ ACCESS POINT (WLAN) ]
               (Chuyển theo địa chỉ MAC)                              (Phát sóng Wi-Fi)
                 ├── Máy tính 1 (RJ45)                                  ├── Laptop
                 ├── Máy tính 2 (RJ45)                                  └── Điện thoại
                 └── Máy in mạng
```

## 📊 Bảng đối chiếu nhanh 5 thiết bị mạng
| Thiết bị | Chức năng cốt lõi (từ khóa ra đề) | Phân biệt nhanh |
| :--- | :--- | :--- |
| **Modem** | **Biến đổi tín hiệu** (điều chế / giải điều chế) giữa đường truyền ISP và mạng cục bộ | Cổng nối ra Internet từ ISP |
| **Router** | **Định tuyến** gói tin giữa các mạng khác nhau dựa trên **địa chỉ IP** | Nối mạng LAN với Internet/LAN khác |
| **Switch** | Kết nối các máy trong **mạng LAN hình sao**, chuyển gói tin **đích danh** theo **địa chỉ MAC** | Thông minh hơn Hub, giảm xung đột |
| **Hub** | Kết nối các máy trong LAN nhưng **phát quảng bá (broadcast)** tới mọi cổng | Dễ xung đột, kém bảo mật hơn Switch |
| **Access Point (WAP)** | **Điểm truy cập không dây** phát sóng Wi-Fi tạo mạng **WLAN** | Mở rộng vùng phủ sóng không dây |

## 💡 Ví dụ minh họa
- **Bài toán phòng Tin học 40 máy bàn + 1 máy in:**
  - Kết nối 40 máy tính và máy in thành mạng **LAN** bằng **cáp xoắn đôi (RJ45)** cắm vào **Switch** (hoạt động theo địa chỉ MAC).
  - Để cả phòng ra được Internet, nối Switch với **Router** và **Modem** của nhà mạng (ISP); muốn thêm Wi-Fi cho laptop/điện thoại thì gắn thêm **Access Point (WAP)**.

## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Nhầm Switch với Router:** Trong cùng 1 phòng máy **LAN** dùng **Switch** (theo MAC); nối **khác mạng / ra Internet** dùng **Router** (theo IP).
- **⚠️ Nhầm Switch với Hub:** Switch gửi đúng tới máy đích (giảm xung đột); Hub phát tràn tới tất cả các cổng.

## ⚡ Ghi nhớ trong 30 giây
1. **Modem** = Biến đổi tín hiệu · **Router** = Định tuyến (IP) · **Switch** = Chuyển mạch LAN (MAC) · **WAP** = Phát Wi-Fi.
2. Phòng máy tính kết nối có dây chuẩn dùng **cáp xoắn đôi + đầu nối RJ45** cắm vào **Switch**.
3. Mất Internet thì các máy nối chung **Switch** vẫn giao tiếp được với nhau trong **mạng LAN**.$MD$,
    12, 25, 1, true, true
  )
  ON CONFLICT (slug) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    title = EXCLUDED.title,
    summary = EXCLUDED.summary,
    content_md = EXCLUDED.content_md,
    estimated_minutes = EXCLUDED.estimated_minutes,
    xp_reward = EXCLUDED.xp_reward,
    order_index = EXCLUDED.order_index,
    is_published = EXCLUDED.is_published,
    is_key_lesson = EXCLUDED.is_key_lesson
  RETURNING id INTO v_lesson_id;

  -- [12-B] Bài 2. Giao thức mạng TCP/IP, Địa chỉ IP và Địa chỉ MAC
  INSERT INTO public.lessons (topic_id, title, slug, summary, content_md, estimated_minutes, xp_reward, order_index, is_published, is_key_lesson)
  VALUES (
    v_12b,
    'Bài 2. Giao thức mạng TCP/IP, Địa chỉ IP và Địa chỉ MAC',
    'bai-2-giao-thuc-mang-tcp-ip-va-dia-chi-ip',
    'Sơ đồ vai trò giao thức TCP vs IP, quy trình gửi – nhận gói tin và bảng so sánh nhanh IPv4, IPv6 và địa chỉ MAC.',
    $MD$## 🎯 Mục tiêu bài học
- Hiểu rõ vai trò của **giao thức mạng** nói chung và bộ giao thức **TCP/IP** nói riêng.
- Phân biệt chính xác nhiệm vụ của **TCP** với **IP**, và phân biệt **địa chỉ IP (IPv4/IPv6)** với **địa chỉ MAC**.

## 🗺️ Sơ đồ quy trình truyền dữ liệu TCP/IP
```text
  [MÁY GỬI]                                                  [MÁY NHẬN]
  1. TCP: Chia dữ liệu thành gói nhỏ, đánh số thứ tự         5. TCP: Kiểm tra lỗi, sắp xếp lại đúng thứ tự
  2. IP:  Gắn địa chỉ IP nguồn & IP đích                     4. IP:  Kiểm tra địa chỉ IP đích khớp máy nhận
  3. LAN: Xác định địa chỉ MAC → Truyền qua đường truyền ──► 3. LAN: Nhận khung dữ liệu qua địa chỉ MAC
```

## 📊 Khối kiến thức so sánh: TCP vs IP và IP vs MAC
| Thành phần | Chức năng chính | Đặc điểm dễ nhớ |
| :--- | :--- | :--- |
| **Giao thức TCP** | Đảm bảo truyền tin **tin cậy**: chia gói, đánh số, kiểm tra lỗi, yêu cầu gửi lại nếu mất gói | Giống dịch vụ gửi hàng có mã vận đơn & kiểm đếm |
| **Giao thức IP** | **Định danh thiết bị** (địa chỉ IP) và **định tuyến** gói tin đi tới đích qua nhiều mạng | Giống địa chỉ nhà ghi trên phong bì thư |
| **HTTP / HTTPS** | Truyền tải trang web (HTTPS có mã hóa bảo mật SSL/TLS) | Dùng khi duyệt web |
| **DNS** | Phân giải **tên miền** (vd `tranphu.edu.vn`) thành **địa chỉ IP** | Giống danh bạ điện thoại của Internet |

| Tiêu chí | Địa chỉ IPv4 | Địa chỉ IPv6 | Địa chỉ MAC |
| :--- | :--- | :--- | :--- |
| **Độ dài** | **32 bit** (4 nhóm thập phân `0–255`) | **128 bit** (8 nhóm hệ 16) | **48 bit** (6 cặp hệ 16) |
| **Ví dụ** | `192.168.1.10` | `2001:0db8::1` | `00:1A:2B:3C:4D:5E` |
| **Tính chất** | Có thể thay đổi khi đổi mạng | Không gian cực lớn | Gắn cứng vào card mạng (NIC) |

## 💡 Ví dụ minh họa
- **Ví dụ kiểm tra nhanh IPv4 hợp lệ:**
  - `192.168.1.105` → **Hợp lệ** (đủ 4 nhóm số nguyên trong đoạn `0–255`).
  - `192.168.260.1` → **Không hợp lệ** (vì `260 > 255`).
- **Ví dụ gửi tệp báo cáo 10 MB qua mạng:** **TCP** cắt tệp thành nhiều gói nhỏ đánh số `1, 2, 3...` và kiểm tra đủ gói khi nhận; **IP** gắn địa chỉ IP máy gửi/máy nhận để các Router dẫn đường tới đúng đích.

## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Địa chỉ IPv4 không hợp lệ:** Mỗi số trong 4 nhóm của IPv4 chỉ nằm từ **`0` đến `255`** (ví dụ `192.168.300.1` là **SAI** vì `300 > 255`).
- **⚠️ Nhầm vai trò TCP và IP:** **IP** lo địa chỉ & dẫn đường; **TCP** lo chia gói, kiểm soát lỗi và ghép lại đúng thứ tự.

## ⚡ Ghi nhớ trong 30 giây
1. **IPv4 = 32 bit** (4 số `0..255`), **IPv6 = 128 bit**, **MAC = 48 bit** (gắn trên card mạng).
2. **TCP** = Đáng tin cậy (chia/ghép/kiểm lỗi) · **IP** = Địa chỉ & định tuyến · **DNS** = Tên miền → IP.
3. **HTTPS** bảo mật hơn HTTP nhờ mã hóa dữ liệu truyền đi.$MD$,
    12, 25, 2, true, true
  )
  ON CONFLICT (slug) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    title = EXCLUDED.title,
    summary = EXCLUDED.summary,
    content_md = EXCLUDED.content_md,
    estimated_minutes = EXCLUDED.estimated_minutes,
    xp_reward = EXCLUDED.xp_reward,
    order_index = EXCLUDED.order_index,
    is_published = EXCLUDED.is_published,
    is_key_lesson = EXCLUDED.is_key_lesson
  RETURNING id INTO v_lesson_id;

  IF NOT EXISTS (SELECT 1 FROM public.questions WHERE lesson_id = v_lesson_id AND is_lesson_check = true) THEN
    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_12b, v_lesson_id, 'mcq', 'biet', 'common',
      $QMD$Trong bộ giao thức TCP/IP, giao thức **IP** đảm nhiệm chức năng chính nào sau đây?$QMD$,
      '[{"key":"A","text":"Gán địa chỉ định danh cho thiết bị và định tuyến gói tin tới đích."},{"key":"B","text":"Định dạng màu sắc văn bản trên trang web HTML."},{"key":"C","text":"Biến đổi tín hiệu số thành tín hiệu quang trên đường dây ISP."},{"key":"D","text":"Nén hình ảnh thành định dạng JPEG."}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"A"}'::jsonb, $EXP$IP (Internet Protocol) quản lí địa chỉ thiết bị và dẫn đường (định tuyến) cho các gói tin qua mạng.$EXP$);

    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_12b, v_lesson_id, 'mcq', 'hieu', 'common',
      $QMD$Địa chỉ nào sau đây là một **địa chỉ IPv4 hợp lệ**?$QMD$,
      '[{"key":"A","text":"192.168.1.25"},{"key":"B","text":"192.168.300.1"},{"key":"C","text":"10.0.256.5"},{"key":"D","text":"172.16.1"}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"A"}'::jsonb, $EXP$IPv4 gồm 4 số nguyên từ 0 đến 255 ngăn cách bởi dấu chấm. 300 và 256 vượt quá 255; 172.16.1 thiếu 1 nhóm.$EXP$);

    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_12b, v_lesson_id, 'true_false_group', 'hieu', 'common',
      $QMD$Xét các phát biểu về bộ giao thức TCP/IP và địa chỉ mạng:$QMD$,
      '[{"key":"a","text":"Giao thức TCP đảm bảo dữ liệu đến đích đầy đủ và đúng thứ tự nhờ cơ chế đánh số và kiểm tra lỗi."},{"key":"b","text":"Địa chỉ IPv6 có độ dài 128 bit, giúp khắc phục tình trạng cạn kiệt địa chỉ IPv4 (32 bit)."},{"key":"c","text":"Địa chỉ MAC dùng để phân giải tên miền trang web thành địa chỉ IP."},{"key":"d","text":"Hệ thống DNS giúp chuyển đổi tên miền dễ nhớ sang địa chỉ IP tương ứng."}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"a":true,"b":true,"c":false,"d":true}'::jsonb, $EXP$- **a, b, d) Đúng.**
- **c) Sai:** Phân giải tên miền thành IP là nhiệm vụ của **DNS**, không phải địa chỉ MAC.$EXP$);

  END IF;

  -- [12-B] Bài 3. Chia sẻ tài nguyên mạng LAN và Kết nối thiết bị di động
  INSERT INTO public.lessons (topic_id, title, slug, summary, content_md, estimated_minutes, xp_reward, order_index, is_published, is_key_lesson)
  VALUES (
    v_12b,
    'Bài 3. Chia sẻ tài nguyên mạng LAN và Kết nối thiết bị di động',
    'bai-2-chia-se-tai-nguyen-mang-va-thiet-bi-di-dong',
    'Quy trình 3 bước chia sẻ thư mục/máy in trên Windows, bảng phân biệt 3 mức quyền Read – Change – Full Control và cách kết nối mạng cho điện thoại.',
    $MD$## 🎯 Mục tiêu bài học
- Thực hiện đúng quy trình chia sẻ **thư mục** và **máy in** trong mạng LAN bằng hệ điều hành.
- Chọn đúng 3 mức phân quyền: **`Read`**, **`Change`**, **`Full Control`**.
- Biết các phương thức kết nối mạng cho **điện thoại / máy tính bảng**.

## 🗺️ Sơ đồ 3 bước chia sẻ thư mục & máy in trong LAN
```text
  [Bước 1: Bật chia sẻ]       [Bước 2: Chọn đối tượng]      [Bước 3: Phân quyền]
  Network & Sharing Center ─► Chuột phải Thư mục/Máy in  ─► Chọn Permissions:
  • Turn on network discovery • Properties → Sharing        • Read (chỉ xem/chép)
  • Turn on file & printer    • Share this folder/printer   • Change (xem/sửa/xóa)
    sharing                                                 • Full Control (toàn quyền)
```

## 📊 Bảng đối chiếu 3 mức quyền chia sẻ & Kết nối di động
| Mức phân quyền | Xem & Sao chép | Sửa & Xóa tệp | Đổi quyền chia sẻ | Khi nào dùng? |
| :--- | :---: | :---: | :---: | :--- |
| **`Read`** | ✅ | ❌ | ❌ | Giáo viên phát tài liệu cho học sinh xem, tránh xóa nhầm |
| **`Change`** | ✅ | ✅ | ❌ | Nhóm học sinh cùng nộp/chỉnh sửa bài tập |
| **`Full Control`** | ✅ | ✅ | ✅ | Chỉ dành cho quản trị viên / chủ sở hữu |

**Kết nối thiết bị di động vào mạng:**
- **Wi-Fi:** Cài đặt → Wi-Fi → chọn tên mạng (SSID) → nhập mật khẩu.
- **Dữ liệu di động (4G/5G):** Qua SIM nhà mạng; có thể bật **Mobile Hotspot** phát Wi-Fi cho máy tính.
- **Mạng LAN có dây:** Qua cáp chuyển đổi **USB-C sang RJ45**.

## 💡 Ví dụ minh họa
- **Tình huống lớp học:** Thầy giáo chia sẻ thư mục `DeOnThi12` trên máy chủ cho 40 máy học sinh tải về làm bài nhưng **không cho học sinh sửa hoặc xóa đề gốc** → Chọn **Properties → Sharing → Permissions → tích `Read`** (bỏ tích `Change` và `Full Control`).

## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Máy in nối USB vào máy giáo viên:** Khi máy giáo viên **tắt nguồn**, các máy trạm khác trong LAN **không in được** (khác với máy in mạng nối trực tiếp vào Switch).
- **⚠️ Tín hiệu Wi-Fi:** Bị suy giảm khi xa Access Point hoặc có nhiều tường bê tông/vật cản kim loại.

## ⚡ Ghi nhớ trong 30 giây
1. Chỉ cho học sinh **xem và tải tài liệu, không được sửa/xóa** → chọn quyền **`Read`**.
2. Muốn chia sẻ tệp/máy in trong LAN phải bật **File and printer sharing**.
3. Điện thoại kết nối mạng qua **Wi-Fi**, **4G/5G** hoặc cáp chuyển **USB-C → RJ45**.$MD$,
    10, 25, 3, true, false
  )
  ON CONFLICT (slug) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    title = EXCLUDED.title,
    summary = EXCLUDED.summary,
    content_md = EXCLUDED.content_md,
    estimated_minutes = EXCLUDED.estimated_minutes,
    xp_reward = EXCLUDED.xp_reward,
    order_index = EXCLUDED.order_index,
    is_published = EXCLUDED.is_published,
    is_key_lesson = EXCLUDED.is_key_lesson
  RETURNING id INTO v_lesson_id;

  -- [12-D] Bài 1. Giao tiếp trong thế giới ảo và Giữ gìn tính nhân văn
  INSERT INTO public.lessons (topic_id, title, slug, summary, content_md, estimated_minutes, xp_reward, order_index, is_published, is_key_lesson)
  VALUES (
    v_12d,
    'Bài 1. Giao tiếp trong thế giới ảo và Giữ gìn tính nhân văn',
    'bai-1-giu-gin-tinh-nhan-van-the-gioi-ao',
    'Bảng so sánh ưu – nhược điểm giao tiếp trực tuyến và 4 nguyên tắc ứng xử nhân văn trong không gian mạng.',
    $MD$## 🎯 Mục tiêu bài học
- Phân tích được **ưu điểm** và **nhược điểm** của giao tiếp qua không gian mạng.
- Vận dụng **4 nguyên tắc ứng xử nhân văn** vào tình huống thực tế trên mạng xã hội.

## 🗺️ Sơ đồ Công dân số văn minh
![Infographic Công dân số văn minh: Bảo vệ quyền riêng tư, Kiểm chứng thông tin, Ứng xử nhân văn và Tuân thủ pháp luật](/infographics/infographic-digital-ethics.jpg)

## 📊 Khối 1: Ưu điểm vs Nhược điểm của giao tiếp trong thế giới ảo
| ✅ Ưu điểm nổi bật | ⚠️ Nhược điểm & Thách thức |
| :--- | :--- |
| **Không giới hạn khoảng cách & thời gian** (mọi lúc, mọi nơi) | **Thiếu tín hiệu phi ngôn ngữ** (ánh mắt, nét mặt, giọng điệu → dễ hiểu lầm) |
| **Tiết kiệm chi phí**, hỗ trợ đa phương tiện (văn bản, ảnh, video) | **Dễ mất tập trung**, **thiếu liên tục** khi mạng chập chờn |
| **Kết nối số đông cùng lúc** (học trực tuyến, hội thảo) | **Nguy cơ ẩn danh**, mạo danh, thiếu tin cậy và bắt nạt mạng |
| Hỗ trợ người rụt rè hoặc khiếm khuyết dễ hòa nhập | **Nghiện Internet / mạng xã hội**, giảm giao tiếp trực tiếp |

## 💡 Khối 2: 4 nguyên tắc ứng xử nhân văn (Nhớ nhanh: TÔN – ĐỒNG – KIỂM – HỖ)
1. **Tôn trọng:** Lịch sự, không công kích cá nhân, không phân biệt đối xử, phản biện văn minh trên tinh thần xây dựng.
2. **Đồng cảm:** Đặt mình vào vị trí người khác trước khi bình luận; không hùa theo đám đông chế giễu (*bắt nạt mạng*).
3. **Kiểm chứng:** Không chia sẻ tin đồn thất thiệt, tin giật gân chưa xác thực.
4. **Hỗ trợ tích cực:** Lan tỏa thông tin hữu ích, lên tiếng bảo vệ hoặc báo cáo hành vi xấu độc.

## 💡 Ví dụ minh họa
- **So sánh 2 cách ứng xử khi thấy bạn đăng quan điểm chưa đúng trong nhóm lớp:**
  - ❌ *Thiếu nhân văn:* Bình luận công khai chế giễu, miệt thị hoặc chia sẻ sang nhóm khác để đám đông công kích.
  - ✅ *Nhân văn:* Nhắn tin riêng góp ý lịch sự kèm nguồn tài liệu chính xác, tôn trọng danh dự của bạn.

## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Nhầm lẫn "Phê bình gay gắt công khai bạn cùng lớp trên Facebook là thẳng thắn":** Đây là hành vi **thiếu nhân văn**; góp ý nên trao đổi riêng nhẹ nhàng, tôn trọng danh dự người khác.

## ⚡ Ghi nhớ trong 30 giây
1. Giao tiếp mạng nhanh, rộng, rẻ nhưng **thiếu tín hiệu phi ngôn ngữ** và tiềm ẩn **rủi ro ẩn danh**.
2. Ứng xử nhân văn = **Chân thành – Đồng cảm – Tôn trọng – Phản biện xây dựng**.$MD$,
    10, 25, 1, true, true
  )
  ON CONFLICT (slug) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    title = EXCLUDED.title,
    summary = EXCLUDED.summary,
    content_md = EXCLUDED.content_md,
    estimated_minutes = EXCLUDED.estimated_minutes,
    xp_reward = EXCLUDED.xp_reward,
    order_index = EXCLUDED.order_index,
    is_published = EXCLUDED.is_published,
    is_key_lesson = EXCLUDED.is_key_lesson
  RETURNING id INTO v_lesson_id;

  -- [12-D] Bài 2. Bảo vệ dữ liệu cá nhân, Bản quyền số và Pháp luật mạng
  INSERT INTO public.lessons (topic_id, title, slug, summary, content_md, estimated_minutes, xp_reward, order_index, is_published, is_key_lesson)
  VALUES (
    v_12d,
    'Bài 2. Bảo vệ dữ liệu cá nhân, Bản quyền số và Pháp luật mạng',
    'bai-2-bao-ve-du-lieu-va-phap-luat-so',
    'Khối quy tắc bảo vệ quyền riêng tư, nhận diện lừa đảo trực tuyến và trách nhiệm pháp lí theo Luật An ninh mạng.',
    $MD$## 🎯 Mục tiêu bài học
- Nhận biết các hành vi xâm phạm **quyền riêng tư**, **bản quyền số** và **Luật An ninh mạng**.
- Thực hành quy tắc **phòng chống lừa đảo trực tuyến** và bảo vệ dữ liệu cá nhân.

## 🗺️ Sơ đồ 4 trụ cột An toàn & Pháp luật số
```text
                  ┌────────────────────────────────────┐
                  │   AN TOÀN & PHÁP LUẬT MÔI TRƯỜNG SỐ │
                  └─────────────────┬──────────────────┘
       ┌────────────────────────────┼────────────────────────────┐
       ▼                            ▼                            ▼
[1. QUYỀN RIÊNG TƯ]        [2. BẢN QUYỀN SỐ]            [3. CHỐNG LỪA ĐẢO]
• Không đăng công khai     • Trích dẫn rõ nguồn         • Không bấm link lạ,
  CCCD, SĐT, địa chỉ         khi dùng bài/ảnh             không cung cấp OTP
• Không chia sẻ ảnh/tin    • Không dùng phần mềm        • Gọi điện xác minh khi
  người khác khi chưa        bẻ khóa (crack)              người quen mượn tiền
  được đồng ý              • Tôn trọng quyền tác giả    • Bật xác thực 2 lớp 2FA
```

## 📊 Bảng tình huống Pháp luật hay ra trong đề thi
| Hành vi trên không gian mạng | Đánh giá pháp lí & đạo đức |
| :--- | :--- |
| Đăng ảnh CCCD, SĐT, địa chỉ của người khác lên mạng khi chưa xin phép | **Vi phạm quyền riêng tư & bảo vệ dữ liệu cá nhân** |
| Dùng tài khoản ảo (ẩn danh) tung tin giả, vu khống, xúc phạm danh dự | **Vi phạm Luật An ninh mạng** — vẫn bị truy cứu trách nhiệm pháp lí |
| Sao chép bài viết/ảnh của tác giả khác làm của mình, không ghi nguồn | **Vi phạm quyền sở hữu trí tuệ / bản quyền số** |
| Trích dẫn nguồn rõ ràng, dùng tài nguyên có giấy phép mở (Creative Commons) | **Đúng pháp luật & văn hóa số** |

## 💡 Ví dụ minh họa
- **Tình huống làm bài thuyết trình Tin học:** Bạn An lấy 2 biểu đồ từ báo điện tử uy tín và ảnh chụp của tác giả khác đưa vào slide.
  - ✅ *Đúng bản quyền:* Ghi rõ **`Nguồn: Tên tác giả / Tên báo, năm xuất bản`** ngay dưới biểu đồ và ưu tiên ảnh giấy phép mở (Creative Commons).

## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Nghĩ dùng tài khoản ẩn danh thì không bị pháp luật xử lí:** **SAI!** Cơ quan chức năng hoàn toàn truy vết được danh tính thật để xử phạt hành chính hoặc truy cứu hình sự.

## ⚡ Ghi nhớ trong 30 giây
1. **3 Không:** Không lộ CCCD/OTP · Không bấm link lạ · Không chuyển tiền trước khi gọi xác minh trực tiếp.
2. **Tôn trọng bản quyền:** Ghi rõ nguồn tác giả, không phát tán nội dung lậu.
3. **Không gian mạng không vô danh:** Mọi hành vi vu khống, chia sẻ tin giả đều chịu trách nhiệm trước pháp luật.$MD$,
    10, 25, 2, true, false
  )
  ON CONFLICT (slug) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    title = EXCLUDED.title,
    summary = EXCLUDED.summary,
    content_md = EXCLUDED.content_md,
    estimated_minutes = EXCLUDED.estimated_minutes,
    xp_reward = EXCLUDED.xp_reward,
    order_index = EXCLUDED.order_index,
    is_published = EXCLUDED.is_published,
    is_key_lesson = EXCLUDED.is_key_lesson
  RETURNING id INTO v_lesson_id;

  IF NOT EXISTS (SELECT 1 FROM public.questions WHERE lesson_id = v_lesson_id AND is_lesson_check = true) THEN
    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_12d, v_lesson_id, 'mcq', 'biet', 'common',
      $QMD$Hành vi đăng tải công khai số CCCD, địa chỉ nhà riêng của bạn học lên mạng xã hội khi chưa có sự đồng ý là vi phạm quyền nào?$QMD$,
      '[{"key":"A","text":"Quyền riêng tư và bảo vệ dữ liệu cá nhân"},{"key":"B","text":"Quyền tự do kinh doanh"},{"key":"C","text":"Quyền sở hữu công nghiệp"},{"key":"D","text":"Quyền tự do sáng tạo nghệ thuật"}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"A"}'::jsonb, $EXP$Dữ liệu cá nhân như CCCD, số điện thoại, địa chỉ thuộc quyền riêng tư được pháp luật bảo vệ.$EXP$);

    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_12d, v_lesson_id, 'mcq', 'hieu', 'common',
      $QMD$Khi nhận được tin nhắn Facebook từ tài khoản người thân nhờ chuyển tiền gấp vào một số tài khoản ngân hàng lạ, cách xử lí an toàn nhất là gì?$QMD$,
      '[{"key":"A","text":"Gọi điện thoại trực tiếp qua số di động đã lưu để xác minh trước khi thực hiện giao dịch."},{"key":"B","text":"Chuyển tiền ngay lập tức để giúp đỡ kịp thời."},{"key":"C","text":"Gửi mã OTP ngân hàng cho tài khoản đó tự rút."},{"key":"D","text":"Chia sẻ tin nhắn lên nhóm lớp để mọi người cùng chuyển."}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"A"}'::jsonb, $EXP$Tài khoản mạng xã hội có thể bị chiếm đoạt hoặc giả mạo (kể cả gọi video Deepfake); luôn xác minh trực tiếp qua số điện thoại đáng tin cậy.$EXP$);

    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_12d, v_lesson_id, 'true_false_group', 'hieu', 'common',
      $QMD$Xét các phát biểu về pháp luật và bản quyền trong môi trường số:$QMD$,
      '[{"key":"a","text":"Sử dụng tài khoản ẩn danh tung tin giả, vu khống người khác vẫn phải chịu trách nhiệm trước pháp luật."},{"key":"b","text":"Trích dẫn rõ tên tác giả và nguồn bài viết khi tham khảo tài liệu là biểu hiện tôn trọng bản quyền số."},{"key":"c","text":"Mọi hình ảnh tìm thấy trên công cụ tìm kiếm đều được phép dùng tự do cho mục đích thương mại không cần xin phép."},{"key":"d","text":"Bật xác thực hai yếu tố (2FA) giúp giảm đáng kể nguy cơ bị chiếm đoạt tài khoản trực tuyến."}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"a":true,"b":true,"c":false,"d":true}'::jsonb, $EXP$- **a, b, d) Đúng.**
- **c) Sai:** Hình ảnh trên Internet vẫn thuộc quyền sở hữu của tác giả trừ khi có giấy phép mở cho phép sử dụng thương mại.$EXP$);

  END IF;

  -- [12-F] Bài 1. Cấu trúc văn bản HTML và Định dạng văn bản cơ bản
  INSERT INTO public.lessons (topic_id, title, slug, summary, content_md, estimated_minutes, xp_reward, order_index, is_published, is_key_lesson)
  VALUES (
    v_12f,
    'Bài 1. Cấu trúc văn bản HTML và Định dạng văn bản cơ bản',
    'bai-1-cau-truc-html-lien-ket-bang-bieu-mau',
    'Cây DOM HTML5, bộ khung chuẩn một trang HTML và bảng tổng hợp nhanh các thẻ tiêu đề, đoạn văn, định dạng chữ đậm/nghiêng/chỉ số.',
    $MD$## 🎯 Mục tiêu bài học
- Hiểu cấu trúc cây **DOM** của một tài liệu HTML5 chuẩn (`<!DOCTYPE html>`, `<html>`, `<head>`, `<body>`).
- Sử dụng đúng các thẻ tiêu đề (`h1..h6`), đoạn văn (`p`), xuống dòng (`br`) và nhấn mạnh văn bản.

## 🗺️ Sơ đồ Cây DOM & Cấu trúc trang HTML5
![Infographic Cấu trúc cây DOM HTML5 và bố cục ngữ nghĩa trang web](/infographics/infographic-html-dom.jpg)

```html
<!DOCTYPE html>                 <!-- Khai báo chuẩn HTML5 -->
<html lang="vi">                <!-- Phần tử gốc (root) -->
  <head>                        <!-- Thông tin đầu trang (không hiện trong khung nội dung) -->
    <meta charset="UTF-8">      <!-- Hỗ trợ gõ tiếng Việt không lỗi font -->
    <title>Ôn thi Tin 12</title><!-- Tiêu đề trên thanh tab trình duyệt -->
  </head>
  <body>                        <!-- Toàn bộ nội dung hiển thị trên trang web -->
    <h1>Tiêu đề lớn nhất</h1>
    <p>Đoạn văn có <strong>chữ đậm</strong>, <em>chữ nghiêng</em> và H<sub>2</sub>O, x<sup>2</sup>.</p>
  </body>
</html>
```

## 📊 Bảng thẻ định dạng văn bản hay gặp nhất trong đề thi
| Nhóm thẻ | Cú pháp HTML | Tác dụng hiển thị |
| :--- | :--- | :--- |
| **Tiêu đề** | `<h1>` → `<h6>` | Cỡ chữ giảm dần từ `h1` (lớn nhất) đến `h6` (nhỏ nhất) |
| **Đoạn & Ngắt** | `<p>`, `<br>`, `<hr>` | `<p>`: đoạn văn · `<br>`: xuống dòng (thẻ đơn) · `<hr>`: đường kẻ ngang |
| **Đậm / Nghiêng** | `<b>` / `<strong>`, `<i>` / `<em>` | In đậm (`strong` nhấn mạnh ngữ nghĩa) · In nghiêng (`em` nhấn mạnh) |
| **Chỉ số** | `<sub>`, `<sup>` | `H<sub>2</sub>O` → H₂O (chỉ số dưới) · `x<sup>2</sup>` → x² (chỉ số trên) |
| **Gạch chân / Đánh dấu** | `<u>`, `<mark>` | Gạch chân văn bản · Tô sáng (highlight) |

## 💡 Ví dụ minh họa
- **Hiển thị công thức Hóa học & Toán học trong HTML:**
  - Đoạn mã `<p>Nước là <strong>H<sub>2</sub>O</strong>, diện tích là <em>100 m<sup>2</sup></em>.</p>`
  - Kết quả trên trình duyệt: Nước là **H₂O**, diện tích là *100 m²*.

## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Nhầm `<title>` nằm trong `<body>`:** Sai! `<title>` và `<meta>` đặt bên trong **`<head>`**; tiêu đề bài viết hiển thị trong trang dùng **`<h1>`..`<h6>`**.
- **⚠️ Nhầm `<sub>` và `<sup>`:** **`sub`** (subscript) = chỉ số **dưới** (H₂O); **`sup`** (superscript) = chỉ số **trên** (m²).

## ⚡ Ghi nhớ trong 30 giây
1. Khung chuẩn: `<!DOCTYPE html>` → `<html>` → `<head>` (chứa `meta`, `title`, `style`, `link`) + `<body>` (nội dung).
2. `<br>`, `<hr>`, `<img>`, `<meta>`, `<input>` là **thẻ đơn** (không cần thẻ đóng).
3. `<h1>` lớn nhất, `<h6>` nhỏ nhất; `sub` ở dưới, `sup` ở trên.$MD$,
    12, 25, 1, true, true
  )
  ON CONFLICT (slug) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    title = EXCLUDED.title,
    summary = EXCLUDED.summary,
    content_md = EXCLUDED.content_md,
    estimated_minutes = EXCLUDED.estimated_minutes,
    xp_reward = EXCLUDED.xp_reward,
    order_index = EXCLUDED.order_index,
    is_published = EXCLUDED.is_published,
    is_key_lesson = EXCLUDED.is_key_lesson
  RETURNING id INTO v_lesson_id;

  -- [12-F] Bài 2. Tạo Danh sách, Bảng và Siêu liên kết trong HTML
  INSERT INTO public.lessons (topic_id, title, slug, summary, content_md, estimated_minutes, xp_reward, order_index, is_published, is_key_lesson)
  VALUES (
    v_12f,
    'Bài 2. Tạo Danh sách, Bảng và Siêu liên kết trong HTML',
    'bai-2-danh-sach-bang-va-lien-ket-html',
    'Khối cú pháp chuẩn tạo danh sách có/không thứ tự (ol/ul), bảng gộp ô (colspan/rowspan) và siêu liên kết (a href/target).',
    $MD$## 🎯 Mục tiêu bài học
- Phân biệt danh sách có thứ tự (`<ol>`), không thứ tự (`<ul>`) và danh sách mô tả (`<dl>`).
- Viết đúng cấu trúc bảng (`<table>`, `<tr>`, `<th>`, `<td>`) cùng thuộc tính gộp ô **`colspan`**, **`rowspan`**.
- Tạo siêu liên kết (`<a href="...">`) mở trang ngoài, liên kết nội bộ và mở tab mới (`target="_blank"`).

## 📊 Khối 1: Danh sách & Siêu liên kết
| Loại | Thẻ chính | Thuộc tính quan trọng |
| :--- | :--- | :--- |
| **Danh sách không thứ tự** | `<ul>` + `<li>` | CSS `list-style-type`: `disc`, `circle`, `square`, `none` |
| **Danh sách có thứ tự** | `<ol>` + `<li>` | `type="1 | A | a | I | i"`, `start="5"` |
| **Siêu liên kết** | `<a href="URL">...</a>` | `href` (địa chỉ đích), `target="_blank"` (mở thẻ mới), `#id` (nhảy trong trang) |

## 💻 Khối 2: Mã nguồn Bảng gộp ô & Liên kết
```html
<!-- Siêu liên kết mở ở tab mới -->
<a href="https://tranphu.edu.vn" target="_blank">Website Trường THPT Trần Phú</a>

<!-- Bảng có gộp 2 cột (colspan) và gộp 2 hàng (rowspan) -->
<table border="1">
  <caption>Bảng điểm Tin học 12</caption>
  <tr>
    <th rowspan="2">Họ và tên</th>     <!-- Gộp 2 hàng dọc -->
    <th colspan="2">Điểm thành phần</th> <!-- Gộp 2 cột ngang -->
  </tr>
  <tr>
    <th>Thường xuyên</th>
    <th>Giữa kì</th>
  </tr>
  <tr>
    <td>Nguyễn Minh An</td>
    <td>9.0</td>
    <td>9.5</td>
  </tr>
</table>
```

## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Nhầm `<a href>` với `<link href>`:** Tạo siêu liên kết bấm được trên trang dùng **`<a href="...">`**; còn `<link rel="stylesheet" href="...">` dùng để nhúng tệp CSS ngoài trong `<head>`.
- **⚠️ Nhầm `colspan` và `rowspan`:** **`col`** (column) = gộp **cột** (theo chiều ngang); **`row`** = gộp **hàng** (theo chiều dọc).
- **⚠️ Nhầm `<th>` và `<td>`:** `<th>` là ô tiêu đề (mặc định **in đậm, căn giữa**); `<td>` là ô dữ liệu thường.

## ⚡ Ghi nhớ trong 30 giây
1. **`<ul>`** (chấm tròn) · **`<ol>`** (đánh số) · mỗi mục đều bọc trong **`<li>`**.
2. **`<tr>`** = dòng · **`<th>`** = ô tiêu đề · **`<td>`** = ô dữ liệu · **`colspan`** gộp cột · **`rowspan`** gộp hàng.
3. Siêu liên kết bắt buộc dùng thẻ **`<a>`** với thuộc tính **`href`** (không phải `src`).$MD$,
    15, 25, 2, true, true
  )
  ON CONFLICT (slug) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    title = EXCLUDED.title,
    summary = EXCLUDED.summary,
    content_md = EXCLUDED.content_md,
    estimated_minutes = EXCLUDED.estimated_minutes,
    xp_reward = EXCLUDED.xp_reward,
    order_index = EXCLUDED.order_index,
    is_published = EXCLUDED.is_published,
    is_key_lesson = EXCLUDED.is_key_lesson
  RETURNING id INTO v_lesson_id;

  IF NOT EXISTS (SELECT 1 FROM public.questions WHERE lesson_id = v_lesson_id AND is_lesson_check = true) THEN
    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_12f, v_lesson_id, 'mcq', 'biet', 'common',
      $QMD$Thẻ và thuộc tính HTML nào sau đây tạo siêu liên kết mở trang web ở **một thẻ (tab) trình duyệt mới**?$QMD$,
      '[{"key":"A","text":"<a href=\"https://example.com\" target=\"_blank\">Xem ngay</a>"},{"key":"B","text":"<link src=\"https://example.com\" target=\"_new\">Xem ngay</link>"},{"key":"C","text":"<a src=\"https://example.com\" open=\"new\">Xem ngay</a>"},{"key":"D","text":"<href url=\"https://example.com\">Xem ngay</href>"}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"A"}'::jsonb, $EXP$Thẻ `<a>` dùng thuộc tính `href` chỉ định đường dẫn và `target="_blank"` để mở liên kết trong tab mới.$EXP$);

    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_12f, v_lesson_id, 'mcq', 'hieu', 'common',
      $QMD$Trong bảng HTML, để gộp **3 ô liên tiếp trên cùng một hàng** (gộp 3 cột thành 1 ô), ta dùng thuộc tính nào trong thẻ `<td>` hoặc `<th>`?$QMD$,
      '[{"key":"A","text":"colspan=\"3\""},{"key":"B","text":"rowspan=\"3\""},{"key":"C","text":"merge=\"3\""},{"key":"D","text":"width=\"3\""}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"A"}'::jsonb, $EXP$`colspan="3"` gộp 3 cột trên cùng một hàng; `rowspan="3"` gộp 3 hàng theo chiều dọc.$EXP$);

    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_12f, v_lesson_id, 'true_false_group', 'hieu', 'common',
      $QMD$Xét các phát biểu về danh sách và bảng trong HTML:$QMD$,
      '[{"key":"a","text":"Thẻ <ol> dùng để tạo danh sách có thứ tự, còn thẻ <ul> tạo danh sách không có thứ tự."},{"key":"b","text":"Nội dung trong ô tiêu đề <th> mặc định được trình duyệt hiển thị in đậm và căn giữa."},{"key":"c","text":"Trong một bảng HTML, thẻ <td> dùng để tạo một hàng mới còn thẻ <tr> tạo một ô dữ liệu."},{"key":"d","text":"Thuộc tính start=\"5\" trong thẻ <ol> giúp danh sách đánh số bắt đầu từ 5."}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"a":true,"b":true,"c":false,"d":true}'::jsonb, $EXP$- **a, b, d) Đúng.**
- **c) Sai:** Ngược lại — `<tr>` (table row) tạo hàng, `<td>` (table data) tạo ô dữ liệu.$EXP$);

  END IF;

  -- [12-F] Bài 3. Chèn Đa phương tiện (img, audio, video, iframe) & Ngữ nghĩa HTML5
  INSERT INTO public.lessons (topic_id, title, slug, summary, content_md, estimated_minutes, xp_reward, order_index, is_published, is_key_lesson)
  VALUES (
    v_12f,
    'Bài 3. Chèn Đa phương tiện (img, audio, video, iframe) & Ngữ nghĩa HTML5',
    'bai-2-da-phuong-tien-va-bo-cuc-html5',
    'Cú pháp ngắn gọn chèn ảnh, âm thanh, video, khung nhúng iframe và sơ đồ bố cục ngữ nghĩa header – nav – main – footer.',
    $MD$## 🎯 Mục tiêu bài học
- Viết đúng cú pháp chèn ảnh (`<img>`), âm thanh (`<audio>`), video (`<video>`) và khung nhúng (`<iframe>`).
- Hiểu rõ vai trò các thẻ bố cục ngữ nghĩa HTML5 (`<header>`, `<nav>`, `<main>`, `<section>`, `<article>`, `<footer>`).

## 📊 Bảng tổng hợp 4 thẻ Đa phương tiện & Nhúng
| Thẻ | Cú pháp chuẩn cần nhớ | Thuộc tính then chốt |
| :--- | :--- | :--- |
| **Ảnh** | `<img src="anh.jpg" alt="Mô tả" width="400">` | `src` (đường dẫn ảnh), `alt` (chữ thay thế khi lỗi ảnh / hỗ trợ người khiếm thị) |
| **Âm thanh** | `<audio src="nhac.mp3" controls></audio>` | `controls` (hiện thanh phát/âm lượng), `autoplay`, `loop`, `muted` |
| **Video** | `<video width="600" controls poster="bia.jpg"><source src="clip.mp4" type="video/mp4"></video>` | `controls`, `poster` (ảnh bìa trước khi bấm phát), `width`/`height` |
| **Khung nhúng** | `<iframe src="https://..." width="600" height="400"></iframe>` | Nhúng trực tiếp trang web khác, bản đồ Google Maps hoặc video YouTube |

## 🗺️ Sơ đồ bố cục thẻ ngữ nghĩa HTML5
```text
┌────────────────────────────────────────────────────────┐
│  <header>  Logo, tên trang web, banner đầu trang       │
├────────────────────────────────────────────────────────┤
│  <nav>     Thanh điều hướng (Menu các liên kết chính)  │
├──────────────────────────────────┬─────────────────────┤
│  <main>  Nội dung chính          │ <aside>             │
│   ├── <section> Khu vực chủ đề   │ Thanh bên, mục lục  │
│   └── <article> Bài viết độc lập │                     │
├──────────────────────────────────┴─────────────────────┤
│  <footer>  Bản quyền, địa chỉ liên hệ cuối trang       │
└────────────────────────────────────────────────────────┘
```

## 💡 Ví dụ minh họa
```html
<!-- Chèn ảnh + video có ảnh bìa và nút điều khiển + nhúng bản đồ -->
<img src="truong-tran-phu.jpg" alt="Cổng trường THPT Trần Phú" width="480">
<video width="560" controls poster="bia-video.jpg">
  <source src="gioi-thieu-clb.mp4" type="video/mp4">
</video>
<iframe src="https://tranphu.edu.vn" width="600" height="350"></iframe>
```

## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Nhầm `src` với `href`:** `<img>`, `<audio>`, `<video>`, `<iframe>`, `<source>` đều dùng **`src`** (không dùng `href`).
- **⚠️ Quên thuộc tính `controls`:** Thiếu `controls` trong `<audio>` / `<video>` sẽ **không hiện nút phát và thanh âm lượng**.

## ⚡ Ghi nhớ trong 30 giây
1. `<img>` là thẻ đơn, luôn nên có **`src`** và **`alt`**.
2. `<audio>` & `<video>` cần **`controls`** để người dùng điều khiển phát/dừng.
3. `<iframe>` nhúng trang web khác vào bên trong trang hiện tại.$MD$,
    12, 25, 3, true, false
  )
  ON CONFLICT (slug) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    title = EXCLUDED.title,
    summary = EXCLUDED.summary,
    content_md = EXCLUDED.content_md,
    estimated_minutes = EXCLUDED.estimated_minutes,
    xp_reward = EXCLUDED.xp_reward,
    order_index = EXCLUDED.order_index,
    is_published = EXCLUDED.is_published,
    is_key_lesson = EXCLUDED.is_key_lesson
  RETURNING id INTO v_lesson_id;

  -- [12-F] Bài 4. Tạo Biểu mẫu (Form) và Các phần tử nhập liệu HTML
  INSERT INTO public.lessons (topic_id, title, slug, summary, content_md, estimated_minutes, xp_reward, order_index, is_published, is_key_lesson)
  VALUES (
    v_12f,
    'Bài 4. Tạo Biểu mẫu (Form) và Các phần tử nhập liệu HTML',
    'bai-4-bieu-mau-html-form',
    'Sơ đồ các loại thẻ input (text, password, radio, checkbox, submit), thẻ label liên kết for/id và select/textarea.',
    $MD$## 🎯 Mục tiêu bài học
- Biết tạo biểu mẫu thu thập dữ liệu người dùng bằng thẻ `<form>`.
- Phân biệt rõ **`radio`** (chọn 1) với **`checkbox`** (chọn nhiều) và cách liên kết `<label for="...">` với `id`.

## 📊 Khối kiến thức: Các loại điều khiển nhập liệu trong `<form>`
| Phần tử / Thuộc tính | Vai trò & Hành vi trên trình duyệt |
| :--- | :--- |
| `<input type="text">` | Ô nhập văn bản một dòng (họ tên, tên đăng nhập) |
| `<input type="password">` | Ô nhập mật khẩu (ẩn kí tự thành dấu chấm tròn `••••`) |
| `<input type="radio" name="g">` | **Chọn duy nhất 1** phương án trong cùng nhóm có **cùng `name`** |
| `<input type="checkbox">` | **Chọn nhiều** phương án độc lập cùng lúc |
| `<input type="submit">` | Nút gửi dữ liệu biểu mẫu lên máy chủ |
| `<textarea rows="4">` | Vùng nhập văn bản **nhiều dòng** (góp ý, mô tả) |
| `<select>` + `<option>` | Danh sách chọn thả xuống (Dropdown) |
| `<label for="x">` | Nhãn gắn với ô có `id="x"` → bấm vào chữ nhãn cũng kích hoạt ô nhập |

## 💻 Mã nguồn Biểu mẫu đăng kí chuẩn thi THPT
```html
<form action="/dang-ki" method="POST">
  <label for="hoten">Họ và tên:</label>
  <input type="text" id="hoten" name="hoten" required><br>

  <!-- Radio cùng name="nhanh" → chỉ chọn được 1 -->
  <p>Chọn định hướng thi:</p>
  <input type="radio" id="cs" name="nhanh" value="CS">
  <label for="cs">Khoa học máy tính (CS)</label>
  <input type="radio" id="ict" name="nhanh" value="ICT">
  <label for="ict">Tin học ứng dụng (ICT)</label><br>

  <!-- Checkbox → chọn nhiều CLB -->
  <input type="checkbox" id="clb1" name="clb" value="coding">
  <label for="clb1">CLB Lập trình</label>

  <input type="submit" value="Gửi đăng kí">
</form>
```

## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Radio khác `name`:** Nếu 2 nút `type="radio"` đặt `name` **khác nhau**, trình duyệt cho chọn cả 2 (mất tác dụng chọn 1!).
- **⚠️ Nhầm `for` gắn với `name`:** Thuộc tính `for` của `<label>` phải trùng khít với **`id`** của `<input>` (không phải `name`).

## ⚡ Ghi nhớ trong 30 giây
1. **`radio`** (trùng `name`) = chọn 1 · **`checkbox`** = chọn nhiều · **`password`** = ẩn kí tự.
2. **`<label for="A">`** luôn khớp với **`id="A"`**.
3. Nhập văn bản nhiều dòng dùng **`<textarea>`**; danh sách thả xuống dùng **`<select>` + `<option>`**.$MD$,
    12, 25, 4, true, true
  )
  ON CONFLICT (slug) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    title = EXCLUDED.title,
    summary = EXCLUDED.summary,
    content_md = EXCLUDED.content_md,
    estimated_minutes = EXCLUDED.estimated_minutes,
    xp_reward = EXCLUDED.xp_reward,
    order_index = EXCLUDED.order_index,
    is_published = EXCLUDED.is_published,
    is_key_lesson = EXCLUDED.is_key_lesson
  RETURNING id INTO v_lesson_id;

  IF NOT EXISTS (SELECT 1 FROM public.questions WHERE lesson_id = v_lesson_id AND is_lesson_check = true) THEN
    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_12f, v_lesson_id, 'mcq', 'biet', 'common',
      $QMD$Để tạo nhóm nút chọn **chỉ cho phép người dùng chọn duy nhất một** phương án (ví dụ giới tính Nam/Nữ), ta dùng loại `<input>` nào?$QMD$,
      '[{"key":"A","text":"type=\"radio\" và đặt cùng giá trị thuộc tính name"},{"key":"B","text":"type=\"checkbox\" và đặt khác giá trị thuộc tính name"},{"key":"C","text":"type=\"text\" và đặt cùng giá trị id"},{"key":"D","text":"type=\"submit\" và đặt cùng value"}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"A"}'::jsonb, $EXP$Các nút `type="radio"` có cùng thuộc tính `name` tạo thành một nhóm loại trừ lẫn nhau, chỉ chọn được 1 phương án.$EXP$);

    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_12f, v_lesson_id, 'mcq', 'biet', 'common',
      $QMD$Thẻ HTML nào dùng để tạo **vùng nhập văn bản nhiều dòng** (như ô nhập nhận xét, ghi chú) trong biểu mẫu?$QMD$,
      '[{"key":"A","text":"<textarea>"},{"key":"B","text":"<select>"},{"key":"C","text":"<label>"},{"key":"D","text":"<input type=\"password\">"}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"A"}'::jsonb, $EXP$`<textarea>` tạo khung nhập văn bản nhiều dòng; `<input type="text">` chỉ nhập 1 dòng.$EXP$);

    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_12f, v_lesson_id, 'true_false_group', 'hieu', 'common',
      $QMD$Xét đoạn mã HTML biểu mẫu:
```html
<input type="checkbox" id="tin" name="mon">
<label for="tin">Tin học</label>
```$QMD$,
      '[{"key":"a","text":"Khi bấm vào chữ \"Tin học\", ô kiểm phía trước cũng được đánh dấu chọn."},{"key":"b","text":"Người dùng có thể chọn đồng thời nhiều ô có kiểu type=\"checkbox\"."},{"key":"c","text":"Thuộc tính for của <label> phải khớp với thuộc tính name của <input> chứ không phải id."},{"key":"d","text":"Thẻ <input type=\"password\"> sẽ che dấu kí tự người dùng gõ vào."}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"a":true,"b":true,"c":false,"d":true}'::jsonb, $EXP$- **a, b, d) Đúng.**
- **c) Sai:** Thuộc tính `for` của `<label>` liên kết qua **`id`** của `<input>`.$EXP$);

  END IF;

  -- [12-F] Bài 5. Giới thiệu CSS, 3 cách nhúng CSS và Định dạng Văn bản – Màu sắc
  INSERT INTO public.lessons (topic_id, title, slug, summary, content_md, estimated_minutes, xp_reward, order_index, is_published, is_key_lesson)
  VALUES (
    v_12f,
    'Bài 5. Giới thiệu CSS, 3 cách nhúng CSS và Định dạng Văn bản – Màu sắc',
    'bai-5-gioi-thieu-css-va-dinh-dang-van-ban',
    'Bảng phân biệt Inline / Internal / External CSS và bộ thuộc tính định dạng phông chữ, màu sắc, căn lề hay ra nhất trong đề thi.',
    $MD$## 🎯 Mục tiêu bài học
- Phân biệt rõ **3 cách áp dụng CSS** vào HTML (**Inline, Internal, External**).
- Viết chuẩn cú pháp CSS và thuộc các thuộc tính định dạng **màu chữ, màu nền, phông chữ, căn lề**.

## 📊 Khối 1: So sánh 3 cách gắn CSS vào trang web
| Cách nhúng CSS | Vị trí viết | Cú pháp mẫu | Khi nào dùng? |
| :--- | :--- | :--- | :--- |
| **1. Inline CSS** | Thuộc tính `style` ngay trong thẻ mở | `<p style="color: red;">Chào</p>` | Định dạng nhanh **1 phần tử duy nhất** (độ ưu tiên cao nhất) |
| **2. Internal CSS** | Trong cặp thẻ `<style>...</style>` đặt ở `<head>` | `<style> p { color: blue; } </style>` | Định dạng riêng cho **1 trang HTML** |
| **3. External CSS** | Tệp `.css` riêng, liên kết bằng `<link>` ở `<head>` | `<link rel="stylesheet" href="style.css">` | **Khuyên dùng** cho nhiều trang web dùng chung 1 giao diện |

## 💻 Khối 2: Cú pháp & Thuộc tính văn bản – màu sắc chuẩn
```css
/* Cú pháp: bộ_chọn { thuộc_tính: giá_trị; } */
h1 {
  color: #1e3a8a;              /* Màu chữ (tên màu / mã HEX / rgb) */
  background-color: #fef3c7;   /* Màu nền */
  font-family: Arial, sans-serif; /* Phông chữ */
  font-size: 24px;             /* Cỡ chữ */
  font-weight: bold;           /* Độ đậm: normal | bold */
  font-style: italic;          /* Kiểu nghiêng: normal | italic */
  text-align: center;          /* Căn lề: left | center | right | justify */
  text-decoration: none;       /* Gạch chân: underline | none */
}
```

## 💡 Ví dụ minh họa
```html
<head>
  <style>
    h2 { color: #1d4ed8; text-align: center; }   /* Tiêu đề màu xanh dương, căn giữa */
    p  { font-size: 16px; font-style: italic; }  /* Chữ cỡ 16px, in nghiêng */
  </style>
</head>
<body>
  <h2>Ôn thi Tốt nghiệp Tin học 12</h2>
  <p style="color: red;">Đoạn này chữ màu đỏ vì Inline CSS ưu tiên cao hơn Internal CSS!</p>
</body>
```

## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Nhầm `color` với `font-color` / `text-color`:** CSS **CHỈ** dùng **`color`** để chỉnh màu chữ (không có `font-color`).
- **⚠️ Nhầm cách liên kết External CSS:** Dùng **`<link rel="stylesheet" href="style.css">`** trong `<head>` (không dùng `src=` và không dùng thẻ `<a>`).
- **⚠️ Nhầm `font-style: italic` với `font-weight: bold`:** `style` = nghiêng; `weight` = đậm.

## ⚡ Ghi nhớ trong 30 giây
1. **3 cách nhúng:** Inline (`style="..."`) · Internal (`<style>`) · External (`<link rel="stylesheet" href="...">`).
2. **Màu chữ = `color`** · **Màu nền = `background-color`** · **Đậm = `font-weight: bold`** · **Nghiêng = `font-style: italic`**.
3. Cuối mỗi khai báo thuộc tính CSS ngăn cách bằng dấu chấm phẩy **`;`**.$MD$,
    12, 25, 5, true, true
  )
  ON CONFLICT (slug) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    title = EXCLUDED.title,
    summary = EXCLUDED.summary,
    content_md = EXCLUDED.content_md,
    estimated_minutes = EXCLUDED.estimated_minutes,
    xp_reward = EXCLUDED.xp_reward,
    order_index = EXCLUDED.order_index,
    is_published = EXCLUDED.is_published,
    is_key_lesson = EXCLUDED.is_key_lesson
  RETURNING id INTO v_lesson_id;

  IF NOT EXISTS (SELECT 1 FROM public.questions WHERE lesson_id = v_lesson_id AND is_lesson_check = true) THEN
    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_12f, v_lesson_id, 'mcq', 'biet', 'common',
      $QMD$Câu lệnh HTML nào dùng để liên kết một tệp **External CSS** có tên `main.css` vào bên trong thẻ `<head>`?$QMD$,
      '[{"key":"A","text":"<link rel=\"stylesheet\" href=\"main.css\">"},{"key":"B","text":"<style src=\"main.css\"></style>"},{"key":"C","text":"<a href=\"main.css\">CSS</a>"},{"key":"D","text":"<css link=\"main.css\">"}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"A"}'::jsonb, $EXP$External CSS được liên kết bằng thẻ `<link rel="stylesheet" href="tên_tệp.css">` đặt trong `<head>`.$EXP$);

    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_12f, v_lesson_id, 'mcq', 'biet', 'common',
      $QMD$Trong CSS, khai báo nào đặt **chữ in đậm** và **căn giữa** cho đoạn văn bản?$QMD$,
      '[{"key":"A","text":"font-weight: bold; text-align: center;"},{"key":"B","text":"font-style: bold; align: center;"},{"key":"C","text":"text-bold: true; center: true;"},{"key":"D","text":"weight: bold; font-align: middle;"}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"A"}'::jsonb, $EXP$`font-weight: bold` đặt chữ đậm; `text-align: center` căn giữa văn bản.$EXP$);

    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_12f, v_lesson_id, 'true_false_group', 'hieu', 'common',
      $QMD$Xét khai báo CSS: `p, h1 { color: blue; font-style: italic; }`$QMD$,
      '[{"key":"a","text":"Quy tắc áp dụng đồng thời cho tất cả các thẻ <p> và thẻ <h1>."},{"key":"b","text":"Chữ của các phần tử này sẽ hiển thị màu xanh dương và in nghiêng."},{"key":"c","text":"Khai báo trên sẽ đổi màu nền của trang web thành màu xanh dương."},{"key":"d","text":"External CSS giúp áp dụng thống nhất một bộ định dạng cho nhiều trang HTML khác nhau."}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"a":true,"b":true,"c":false,"d":true}'::jsonb, $EXP$- **a, b, d) Đúng.**
- **c) Sai:** `color` đổi **màu chữ**, muốn đổi màu nền phải dùng `background-color`.$EXP$);

  END IF;

  -- [12-F] Bài 6. Bộ chọn CSS, Độ ưu tiên, Lớp giả và Mô hình hộp (Box Model)
  INSERT INTO public.lessons (topic_id, title, slug, summary, content_md, estimated_minutes, xp_reward, order_index, is_published, is_key_lesson)
  VALUES (
    v_12f,
    'Bài 6. Bộ chọn CSS, Độ ưu tiên, Lớp giả và Mô hình hộp (Box Model)',
    'bai-2-dinh-dang-css-bo-chon-box-model',
    'Infographic Mô hình hộp Box Model + Tháp độ ưu tiên bộ chọn (!important > Inline > #id > .class > thẻ) và lớp giả :hover/:focus.',
    $MD$## 🎯 Mục tiêu bài học
- Sử dụng thành thạo các bộ chọn: **thẻ**, **`.class`**, **`#id`**, **tổ hợp (`p, h1` vs `div p`)** và **lớp giả (`:hover`, `:focus`, `:active`)**.
- Nắm chắc **Tháp độ ưu tiên CSS** và cấu tạo 4 lớp của **Mô hình hộp (Box Model)**.

## 🗺️ Infographic Mô hình hộp & Tháp độ ưu tiên CSS
![Infographic Mô hình hộp CSS Box Model và Tháp độ ưu tiên bộ chọn CSS](/infographics/infographic-css-box-model.jpg)

## 📊 Khối 1: Bảng tra nhanh Bộ chọn & Lớp giả CSS
| Bộ chọn | Kí hiệu | Ý nghĩa | Độ ưu tiên |
| :--- | :--- | :--- | :---: |
| **Inline style** | `style="..."` | Gắn trực tiếp trên thẻ HTML | Cao nhất (sau `!important`) |
| **ID** | `#tieu-de` | Chọn phần tử có `id="tieu-de"` (duy nhất 1 phần tử) | Rất cao (100) |
| **Class** | `.noi-bat` | Chọn mọi phần tử có `class="noi-bat"` (1 thẻ có thể mang nhiều class) | Trung bình (10) |
| **Lớp giả** | `a:hover`, `input:focus` | Trạng thái khi di chuột vào (`:hover`), đang chọn ô nhập (`:focus`), đang nhấn (`:active`) | Trung bình (10) |
| **Phần tử (Tag)** | `p`, `h1` | Chọn tất cả thẻ cùng tên | Thấp (1) |
| **Nhóm vs Con cháu** | `p, h1` vs `div p` | `p, h1`: cả `p` và `h1` · `div p`: thẻ `p` nằm bên trong `div` | Tính theo từng thành phần |

## 💻 Khối 2: Mô hình hộp (Box Model) từ trong ra ngoài
```css
.card {
  width: 300px;               /* 1. Content: Vùng chứa nội dung */
  padding: 16px;              /* 2. Padding: Khoảng đệm TRONG viền */
  border: 2px solid #2563eb;  /* 3. Border:  Đường viền hộp */
  margin: 20px;               /* 4. Margin:  Lề NGOÀI tách các hộp với nhau */
}
.card:hover {
  background-color: #eff6ff;  /* Đổi nền khi di chuột vào */
}
```

## 💡 Ví dụ minh họa
- **Bài toán tính độ ưu tiên CSS (rất hay gặp trong đề thi):**
```html
<style>
  p { color: black; }          /* Độ ưu tiên: 1 (Thẻ) */
  .chu-xanh { color: blue; }   /* Độ ưu tiên: 10 (Class) */
  #dac-biet { color: green; }  /* Độ ưu tiên: 100 (ID) → THẮNG! */
</style>
<p id="dac-biet" class="chu-xanh">Dòng chữ này có màu gì?</p>
```
→ Kết quả hiển thị màu **xanh lá (`green`)** vì bộ chọn ID `#dac-biet` ưu tiên cao hơn `.class` và thẻ `p`.

## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Nhầm `padding` và `margin`:** **`padding`** nằm **bên trong** đường viền (đẩy chữ khỏi viền); **`margin`** nằm **bên ngoài** đường viền (tạo khoảng cách giữa hai phần tử).
- **⚠️ Nhầm `.` (class) và `#` (id):** **Dấu chấm `.`** = `class` (dùng lại nhiều lần); **Dấu thăng `#`** = `id` (duy nhất).
- **⚠️ Trạng thái `display: none` vs `visibility: hidden`:** `display: none` xóa khỏi bố cục (không chiếm chỗ); `visibility: hidden` làm tàng hình nhưng **vẫn chiếm chỗ**.

## ⚡ Ghi nhớ trong 30 giây
1. **Box Model từ trong ra ngoài:** `Content` → `Padding` → `Border` → `Margin`.
2. **Tháp ưu tiên:** `!important` > Inline > `#id` > `.class` / `:hover` > thẻ (`p`, `h1`); cùng mức ưu tiên thì **quy tắc viết sau thắng**.
3. Một phần tử HTML có thể gắn **nhiều `class`** (cách nhau bằng dấu cách), nhưng chỉ nên có **1 `id` duy nhất**.$MD$,
    15, 30, 6, true, true
  )
  ON CONFLICT (slug) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    title = EXCLUDED.title,
    summary = EXCLUDED.summary,
    content_md = EXCLUDED.content_md,
    estimated_minutes = EXCLUDED.estimated_minutes,
    xp_reward = EXCLUDED.xp_reward,
    order_index = EXCLUDED.order_index,
    is_published = EXCLUDED.is_published,
    is_key_lesson = EXCLUDED.is_key_lesson
  RETURNING id INTO v_lesson_id;

  -- [12-G] Bài 1. Nhóm nghề Dịch vụ trong ngành CNTT (Sửa chữa & Bảo trì máy tính)
  INSERT INTO public.lessons (topic_id, title, slug, summary, content_md, estimated_minutes, xp_reward, order_index, is_published, is_key_lesson)
  VALUES (
    v_12g,
    'Bài 1. Nhóm nghề Dịch vụ trong ngành CNTT (Sửa chữa & Bảo trì máy tính)',
    'bai-1-nhom-nghe-dich-vu-va-quan-tri-cntt',
    'Infographic 2 trụ cột nghề CNTT, khối mô tả công việc, yêu cầu kiến thức – kĩ năng và cơ hội việc làm của Kĩ thuật viên sửa chữa, bảo trì máy tính.',
    $MD$## 🎯 Mục tiêu bài học
- Nêu rõ công việc chính của nghề **Sửa chữa và bảo trì máy tính** (nhóm nghề Dịch vụ).
- Xác định yêu cầu kiến thức, kĩ năng mềm, ngành đào tạo liên quan và nhu cầu nhân lực.

## 🗺️ Infographic 2 nhóm nghề cốt lõi trong Tin học 12
![Infographic Hai trụ cột nghề nghiệp CNTT: Nhóm nghề Dịch vụ và Nhóm nghề Quản trị](/infographics/infographic-it-careers.jpg)

## 📊 Khối kiến thức: Nghề Sửa chữa & Bảo trì máy tính (Nhóm Dịch vụ)
| Yếu tố hướng nghiệp | Nội dung trọng tâm |
| :--- | :--- |
| **Công việc chính** | • **Phần cứng:** Lắp đặt, thay thế linh kiện (RAM, SSD, nguồn...), vệ sinh, chẩn đoán lỗi thiết bị.<br>• **Phần mềm:** Cài đặt/cập nhật hệ điều hành, trình điều khiển (driver), diệt virus, sao lưu dữ liệu.<br>• **Hỗ trợ người dùng (Helpdesk):** Tư vấn cấu hình, hướng dẫn sử dụng, khắc phục sự cố máy trạm. |
| **Kiến thức & Kĩ năng** | Hiểu cấu trúc máy tính, hệ điều hành, mạng cơ bản; **kĩ năng giao tiếp**, lắng nghe, chẩn đoán sự cố và tự cập nhật công nghệ mới. |
| **Ngành học liên quan** | Kĩ thuật sửa chữa lắp ráp máy tính (Cao đẳng/Trung cấp nghề), Công nghệ kĩ thuật máy tính, Công nghệ thông tin. |
| **Nhu cầu nhân lực** | Ổn định và cao tại doanh nghiệp, trường học, bệnh viện, trung tâm bảo hành nhờ số lượng thiết bị số ngày càng lớn. |

## 💡 Ví dụ minh họa
- **Tình huống thực tế của Kĩ thuật viên bảo trì máy tính:** Máy tính phòng kế toán khởi động chậm và báo lỗi thiếu bộ nhớ. Kĩ thuật viên kiểm tra phần cứng → nâng cấp ổ cứng HDD lên **SSD**, nâng cấp **RAM**, cài lại hệ điều hành, sao lưu dữ liệu và hướng dẫn nhân viên cách sử dụng an toàn.

## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Nhầm việc của Kĩ thuật viên sửa chữa với Kĩ sư quản trị mạng:** Kĩ thuật viên sửa chữa tập trung vào **máy tính cá nhân, linh kiện, cài phần mềm & hỗ trợ người dùng**; còn thiết kế hạ tầng mạng, tường lửa, bảo mật hệ thống lớn thuộc **Nhóm nghề Quản trị**.

## ⚡ Ghi nhớ trong 30 giây
1. **Nhóm Dịch vụ** = Sửa chữa, bảo trì phần cứng + cài đặt phần mềm + hỗ trợ khách hàng.
2. Không chỉ cần giỏi kĩ thuật mà còn cần **kĩ năng giao tiếp và tư vấn khách hàng**.$MD$,
    10, 25, 1, true, true
  )
  ON CONFLICT (slug) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    title = EXCLUDED.title,
    summary = EXCLUDED.summary,
    content_md = EXCLUDED.content_md,
    estimated_minutes = EXCLUDED.estimated_minutes,
    xp_reward = EXCLUDED.xp_reward,
    order_index = EXCLUDED.order_index,
    is_published = EXCLUDED.is_published,
    is_key_lesson = EXCLUDED.is_key_lesson
  RETURNING id INTO v_lesson_id;

  -- [12-G] Bài 2. Nhóm nghề Quản trị trong ngành CNTT (Mạng, Hệ thống & An toàn thông tin)
  INSERT INTO public.lessons (topic_id, title, slug, summary, content_md, estimated_minutes, xp_reward, order_index, is_published, is_key_lesson)
  VALUES (
    v_12g,
    'Bài 2. Nhóm nghề Quản trị trong ngành CNTT (Mạng, Hệ thống & An toàn thông tin)',
    'bai-2-nhom-nghe-quan-tri-cntt',
    'Bảng phân biệt 3 nghề Quản trị trọng điểm: Quản trị mạng, Bảo mật hệ thống thông tin và Quản trị – bảo trì hệ thống, cùng cách tra cứu thông tin hướng nghiệp.',
    $MD$## 🎯 Mục tiêu bài học
- Phân biệt rõ công việc của **Quản trị mạng**, **Bảo mật hệ thống thông tin** và **Quản trị & bảo trì hệ thống**.
- Biết cách tự tìm kiếm, đánh giá thông tin hướng nghiệp và chứng chỉ CNTT uy tín.

## 📊 Bảng đối chiếu 3 vị trí thuộc Nhóm nghề Quản trị
| Vị trí nghề nghiệp | Công việc cốt lõi | Ngành đào tạo liên quan |
| :--- | :--- | :--- |
| **Quản trị mạng** | Thiết kế, cấu hình thiết bị mạng (Router, Switch), phân quyền truy cập, giám sát hiệu năng và xử lí sự cố đường truyền | Mạng máy tính và Truyền thông dữ liệu |
| **Bảo mật hệ thống thông tin** | Thiết lập tường lửa, mã hóa, kiểm tra lỗ hổng, phát hiện và ứng phó tấn công mạng, tuân thủ luật an ninh mạng | An toàn thông tin (An ninh mạng) |
| **Quản trị & Bảo trì hệ thống** | Vận hành máy chủ (Server), hệ CSDL, sao lưu phục hồi dữ liệu, đảm bảo hệ thống thông tin hoạt động 24/7 | Hệ thống thông tin, Công nghệ thông tin |

## 💡 Kĩ năng tra cứu hướng nghiệp thông minh
- Tra cứu **chương trình đào tạo** (chuẩn đầu ra, tổ hợp xét tuyển) trên cổng thông tin các trường ĐH/CĐ uy tín.
- Đọc **tin tuyển dụng thực tế** để biết yêu cầu chứng chỉ (CCNA, CompTIA, AWS...) và kĩ năng ngoại ngữ.
- Giao lưu trao đổi qua các kênh truyền thông số đáng tin cậy với thầy cô, cựu học sinh, chuyên gia.

## 💡 Ví dụ minh họa
- **Phân vai xử lí sự cố tại doanh nghiệp:**
  - *Đứt kết nối mạng giữa 2 tầng lầu, cần cấu hình lại Router/Switch* → **Kĩ sư Quản trị mạng**.
  - *Phát hiện dấu hiệu truy cập trái phép, tấn công mã độc đòi tiền chuộc* → **Chuyên viên Bảo mật hệ thống thông tin**.
  - *Máy chủ CSDL quá tải, cần sao lưu và phục hồi dữ liệu* → **Quản trị & Bảo trì hệ thống**.

## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Nhầm "Quản trị mạng phải tự lập trình ứng dụng di động / thiết kế web thương mại":** Sai! Quản trị mạng tập trung **vận hành, phân quyền, bảo vệ và khắc phục sự cố hạ tầng mạng**.

## ⚡ Ghi nhớ trong 30 giây
1. **Nhóm Quản trị gồm 3 nhánh lớn:** Quản trị mạng · Bảo mật HTTT · Quản trị & bảo trì hệ thống.
2. Chuyển đổi số làm **nhu cầu nhân lực Quản trị và An toàn thông tin tăng rất mạnh**.
3. Khi chọn chứng chỉ CNTT, quan trọng nhất là **mức độ công nhận của nhà tuyển dụng**, lộ trình học và chi phí.$MD$,
    10, 25, 2, true, false
  )
  ON CONFLICT (slug) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    title = EXCLUDED.title,
    summary = EXCLUDED.summary,
    content_md = EXCLUDED.content_md,
    estimated_minutes = EXCLUDED.estimated_minutes,
    xp_reward = EXCLUDED.xp_reward,
    order_index = EXCLUDED.order_index,
    is_published = EXCLUDED.is_published,
    is_key_lesson = EXCLUDED.is_key_lesson
  RETURNING id INTO v_lesson_id;

  IF NOT EXISTS (SELECT 1 FROM public.questions WHERE lesson_id = v_lesson_id AND is_lesson_check = true) THEN
    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_12g, v_lesson_id, 'mcq', 'biet', 'common',
      $QMD$Công việc nào sau đây **KHÔNG** thuộc nhiệm vụ chính của kĩ sư quản trị mạng?$QMD$,
      '[{"key":"A","text":"Quản lí thiết bị mạng và vận hành hạ tầng mạng ổn định."},{"key":"B","text":"Lập trình viết trò chơi giải trí trên điện thoại di động."},{"key":"C","text":"Bảo vệ mạng trước các nguy cơ tấn công và truy cập trái phép."},{"key":"D","text":"Phân quyền truy cập và khắc phục sự cố kết nối mạng."}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"B"}'::jsonb, $EXP$Lập trình trò chơi di động thuộc nhóm nghề phát triển phần mềm, không phải nhiệm vụ của kĩ sư quản trị mạng.$EXP$);

    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_12g, v_lesson_id, 'mcq', 'biet', 'common',
      $QMD$Ngành học đại học nào gắn trực tiếp nhất với công việc **phát hiện lỗ hổng, phòng chống tấn công mạng và bảo vệ dữ liệu tổ chức**?$QMD$,
      '[{"key":"A","text":"An toàn thông tin"},{"key":"B","text":"Thiết kế đồ họa"},{"key":"C","text":"Sư phạm Mĩ thuật"},{"key":"D","text":"Kế toán doanh nghiệp"}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"A"}'::jsonb, $EXP$Ngành An toàn thông tin đào tạo chuyên sâu về bảo mật mạng, mã hóa, kiểm thử xâm nhập và ứng phó sự cố an ninh mạng.$EXP$);

    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_12g, v_lesson_id, 'true_false_group', 'hieu', 'common',
      $QMD$Xét các nhận định về nhóm nghề Quản trị trong ngành CNTT:$QMD$,
      '[{"key":"a","text":"Quản trị và bảo trì hệ thống chịu trách nhiệm vận hành máy chủ, sao lưu và đảm bảo hệ thống thông tin hoạt động liên tục."},{"key":"b","text":"Người làm bảo mật hệ thống thông tin cần hiểu biết về mạng máy tính, pháp luật an ninh mạng và quản lí rủi ro."},{"key":"c","text":"Kĩ sư quản trị mạng chỉ cần học xong đại học một lần và không bao giờ cần cập nhật công nghệ mới."},{"key":"d","text":"Đọc mô tả công việc trên các trang tuyển dụng uy tín giúp học sinh hiểu yêu cầu thực tế của nghề."}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"a":true,"b":true,"c":false,"d":true}'::jsonb, $EXP$- **a, b, d) Đúng.**
- **c) Sai:** Công nghệ mạng và an ninh mạng thay đổi liên tục nên người làm nghề phải học tập suốt đời.$EXP$);

  END IF;

  -- [12-F-ICT] Bài 1 (ICT). Bố cục Website, Thanh điều hướng và Tạo trang con bằng phần mềm
  INSERT INTO public.lessons (topic_id, title, slug, summary, content_md, estimated_minutes, xp_reward, order_index, is_published, is_key_lesson)
  VALUES (
    v_12f_ict,
    'Bài 1 (ICT). Bố cục Website, Thanh điều hướng và Tạo trang con bằng phần mềm',
    'bai-1-ict-phan-mem-tao-trang-web',
    'Quy trình thiết kế website bằng Mobirise / Google Sites, cấu trúc 4 vùng Header – Nav – Main – Footer và quản lí trang con.',
    $MD$## 🎯 Mục tiêu bài học
- Nắm quy trình chuẩn thiết kế website bằng phần mềm kéo – thả (**Mobirise, Google Sites**).
- Tổ chức hợp lí cấu trúc **Header – Thanh điều hướng (Menu) – Nội dung chính – Chân trang (Footer)** và hệ thống **trang con**.

## 🗺️ Sơ đồ bố cục chuẩn & Quy trình 4 bước tạo Website
![Infographic Bố cục trang web chuẩn HTML5 gồm Header, Nav, Main Content và Footer](/infographics/infographic-html-dom.jpg)

```text
  [1. Lập kế hoạch]   ──► [2. Dựng khung]     ──► [3. Thêm nội dung]   ──► [4. Kiểm tra & Xuất bản]
  • Mục tiêu trang        • Chọn Theme đồng bộ    • Khối văn bản, ảnh      • Xem trước PC & Mobile
  • Sơ đồ trang con       • Header + Logo         • Bộ sưu tập, video      • Kiểm tra mọi liên kết
  • Chuẩn bị ảnh/bài      • Menu + Footer chung   • Biểu mẫu liên hệ       • Publish lên Internet
```

## 📊 So sánh nhanh 2 công cụ phổ biến
| Tiêu chí | Mobirise (Ngoại tuyến) | Google Sites (Trực tuyến) |
| :--- | :--- | :--- |
| **Cách vận hành** | Cài trên máy tính, kéo thả các khối (Block) | Chạy ngay trên trình duyệt web, lưu trên Google Drive |
| **Xuất bản** | Xuất ra thư mục tĩnh (`index.html` + `assets/`) rồi tải lên hosting | Bấm **Publish** là có đường link công khai ngay |
| **Điểm chung** | Không cần tự gõ toàn bộ HTML/CSS, tự động tối ưu giao diện điện thoại (Responsive) | |

## 💡 Ví dụ minh họa
- **Sơ đồ website Câu lạc bộ Tin học (4 trang con):**
  - **Trang chủ (`index.html`):** Banner giới thiệu + 3 bài viết nổi bật.
  - **Giới thiệu:** Mục tiêu CLB, danh sách thành viên.
  - **Hoạt động:** Bộ sưu tập ảnh cuộc thi lập trình.
  - **Liên hệ:** Biểu mẫu đăng kí + bản đồ trường.
  - Thanh điều hướng đặt cố định ở **Header** của cả 4 trang để chuyển qua lại bằng 1 cú nhấp.

## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Chỉ đặt Thanh điều hướng (Menu) ở Trang chủ:** Sai! Menu cần hiển thị **nhất quán ở tất cả các trang con** để người xem chuyển trang dễ dàng.
- **⚠️ Nghĩ phần mềm tạo web bắt buộc phải viết toàn bộ code CSS bằng tay:** Sai! Phần mềm cung cấp sẵn **Theme** và **khối mẫu (Block)** kéo thả.

## ⚡ Ghi nhớ trong 30 giây
1. **4 vùng chuẩn:** Header (Logo/Banner) · Nav (Menu chuyển trang) · Main (Nội dung) · Footer (Bản quyền/Liên hệ).
2. Luôn lập **sơ đồ trang con (Sitemap)** và chuẩn bị tư liệu trước khi kéo thả giao diện.$MD$,
    12, 25, 1, true, true
  )
  ON CONFLICT (slug) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    title = EXCLUDED.title,
    summary = EXCLUDED.summary,
    content_md = EXCLUDED.content_md,
    estimated_minutes = EXCLUDED.estimated_minutes,
    xp_reward = EXCLUDED.xp_reward,
    order_index = EXCLUDED.order_index,
    is_published = EXCLUDED.is_published,
    is_key_lesson = EXCLUDED.is_key_lesson
  RETURNING id INTO v_lesson_id;

  -- [12-F-ICT] Bài 2 (ICT). Chèn Đa phương tiện, Biểu mẫu và Xuất bản Website
  INSERT INTO public.lessons (topic_id, title, slug, summary, content_md, estimated_minutes, xp_reward, order_index, is_published, is_key_lesson)
  VALUES (
    v_12f_ict,
    'Bài 2 (ICT). Chèn Đa phương tiện, Biểu mẫu và Xuất bản Website',
    'bai-2-ict-da-phuong-tien-bieu-mau-xuat-ban-web',
    'Khối hướng dẫn chèn bộ sưu tập ảnh, nhúng video YouTube/Google Maps, biểu mẫu đăng kí và kiểm tra Responsive trước khi xuất bản.',
    $MD$## 🎯 Mục tiêu bài học
- Chọn đúng thành phần chèn **ảnh, bộ sưu tập (Gallery/Carousel), video, bản đồ và biểu mẫu (Form)**.
- Thực hiện kiểm tra đa thiết bị (**Preview**) và **xuất bản (Publish)** trang web đúng quy trình, tuân thủ bản quyền.

## 📊 Khối kiến thức: Chọn đúng thành phần cho từng nhu cầu thực tế
| Nhu cầu trên trang web | Thành phần nên dùng trong phần mềm tạo web | Lưu ý quan trọng |
| :--- | :--- | :--- |
| Trưng bày nhiều ảnh hoạt động đẹp mắt | **Bộ sưu tập ảnh (Gallery / Image Carousel)** | Tối ưu dung lượng ảnh, tôn trọng bản quyền/ghi nguồn |
| Chèn video giới thiệu trường/CLB | **Nhúng liên kết YouTube (URL / Embed)** | Giúp web nhẹ, tải nhanh hơn so với tải tệp video nặng lên web |
| Thu thập đăng kí CLB / Góp ý | **Biểu mẫu (Form / Google Forms)** | Đặt ở trang Liên hệ hoặc khu vực nội dung chính (không nhét chật vào chân trang) |
| Chỉ đường tới trường / cửa hàng | **Nhúng Bản đồ (Google Maps)** | Cho phép phóng to, thu nhỏ, xem chỉ đường trực tiếp |
| Kiểm tra trước khi công khai | **Xem trước (Preview)** trên PC, Tablet, Mobile | Soát lỗi chính tả, vỡ khung, liên kết hỏng |

## 💡 Ví dụ minh họa
- **Tình huống tối ưu trang web du lịch địa phương:**
  - Có 15 ảnh danh lam thắng cảnh → dùng **Băng chuyền ảnh (Image Carousel / Gallery)** thay vì xếp 15 ảnh khổng lồ dọc trang.
  - Có video giới thiệu 5 phút trên YouTube → **dán đường link YouTube (Embed)** giúp trang web tải dưới 2 giây.
  - Bấm **Preview (Mobile & Desktop)** kiểm tra không vỡ khung → bấm **Publish** lấy đường dẫn chia sẻ.

## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Nhầm cách chia sẻ website duy nhất là gửi tệp `.html` qua email:** Sai! Cần **xuất bản (Publish)** lên máy chủ lưu trữ (Google Sites, GitHub Pages, Vercel...) để mọi người truy cập qua đường dẫn URL.
- **⚠️ Cho rằng mọi ảnh trên web đều phải tự chụp 100%:** Sai! Có thể dùng ảnh có giấy phép mở (Creative Commons) hoặc có xin phép và ghi nguồn đầy đủ.

## ⚡ Ghi nhớ trong 30 giây
1. Video nên **nhúng qua URL YouTube** thay vì tải tệp nặng; đăng kí/liên hệ dùng **Biểu mẫu (Form)**.
2. Trước khi **Publish**, bắt buộc **Preview** trên cả màn hình máy tính và điện thoại.
3. Khi xuất bản ra máy cục bộ (Mobirise), tệp trang chủ mặc định tên là **`index.html`**.$MD$,
    12, 25, 2, true, false
  )
  ON CONFLICT (slug) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    title = EXCLUDED.title,
    summary = EXCLUDED.summary,
    content_md = EXCLUDED.content_md,
    estimated_minutes = EXCLUDED.estimated_minutes,
    xp_reward = EXCLUDED.xp_reward,
    order_index = EXCLUDED.order_index,
    is_published = EXCLUDED.is_published,
    is_key_lesson = EXCLUDED.is_key_lesson
  RETURNING id INTO v_lesson_id;

  IF NOT EXISTS (SELECT 1 FROM public.questions WHERE lesson_id = v_lesson_id AND is_lesson_check = true) THEN
    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_12f_ict, v_lesson_id, 'mcq', 'biet', 'ict',
      $QMD$Trong phần mềm tạo trang web, để thu thập thông tin học sinh đăng kí tham gia Câu lạc bộ Tin học, ta nên chèn thành phần nào vào trang Liên hệ?$QMD$,
      '[{"key":"A","text":"Biểu mẫu (Form)"},{"key":"B","text":"Đường kẻ phân cách (Divider)"},{"key":"C","text":"Logo chân trang"},{"key":"D","text":"Chú thích bản quyền"}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"A"}'::jsonb, $EXP$Biểu mẫu (Form / Google Forms) cho phép người truy cập nhập thông tin và gửi dữ liệu về cho người quản trị website.$EXP$);

    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_12f_ict, v_lesson_id, 'mcq', 'hieu', 'ict',
      $QMD$Vì sao nên nhúng video giới thiệu từ YouTube bằng liên kết thay vì tải trực tiếp tệp video dung lượng 500 MB lên thư mục trang web?$QMD$,
      '[{"key":"A","text":"Giúp trang web nhẹ hơn, tải nhanh hơn và tiết kiệm dung lượng lưu trữ."},{"key":"B","text":"Giúp video phát được ngay cả khi ngắt kết nối Internet."},{"key":"C","text":"Vì trang web không thể hiển thị hình ảnh."},{"key":"D","text":"Để bỏ qua mọi quy định về bản quyền."}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"A"}'::jsonb, $EXP$Nhúng video từ YouTube tận dụng hạ tầng truyền phát của YouTube, giảm tải băng thông và dung lượng cho website.$EXP$);

    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_12f_ict, v_lesson_id, 'true_false_group', 'hieu', 'ict',
      $QMD$Xét quy trình hoàn thiện và xuất bản website giới thiệu câu lạc bộ bằng phần mềm tạo web:$QMD$,
      '[{"key":"a","text":"Nên dùng chế độ Xem trước (Preview) trên cả máy tính và điện thoại trước khi xuất bản."},{"key":"b","text":"Khi xuất bản trang web tĩnh ra máy tính bằng Mobirise, tệp trang chủ mặc định là index.html."},{"key":"c","text":"Cách duy nhất để chia sẻ website cho mọi người xem là nén thư mục thành tệp ZIP gửi qua email."},{"key":"d","text":"Sử dụng hình ảnh của tác giả khác cần tuân thủ bản quyền và ghi nguồn rõ ràng."}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"a":true,"b":true,"c":false,"d":true}'::jsonb, $EXP$- **a, b, d) Đúng.**
- **c) Sai:** Website được xuất bản lên máy chủ lưu trữ (hosting/Google Sites) để mọi người truy cập qua địa chỉ URL.$EXP$);

  END IF;

  -- [12-F-CS] Bài 1 (CS). Học máy (Machine Learning): Có giám sát & Không giám sát
  INSERT INTO public.lessons (topic_id, title, slug, summary, content_md, estimated_minutes, xp_reward, order_index, is_published, is_key_lesson)
  VALUES (
    v_12f_cs,
    'Bài 1 (CS). Học máy (Machine Learning): Có giám sát & Không giám sát',
    'bai-1-cs-hoc-may-va-khoa-hoc-du-lieu',
    'Infographic quan hệ AI – ML – DL, quy trình 4 bước huấn luyện mô hình học máy và bảng so sánh Học có giám sát vs Học không giám sát.',
    $MD$## 🎯 Mục tiêu bài học
- Phân biệt rõ quan hệ bao hàm **AI ⊃ Học máy (ML) ⊃ Học sâu (DL)**.
- Nắm quy trình **4 bước huấn luyện mô hình Học máy**.
- Phân biệt chính xác **Học có giám sát (Supervised)** và **Học không giám sát (Unsupervised)** qua ví dụ thực tế.

## 🗺️ Infographic AI – Học máy – Học sâu & 2 Phương pháp học
![Infographic Mối quan hệ AI – Học máy – Học sâu và phân biệt Học có giám sát với Không giám sát](/infographics/infographic-ml-datascience.jpg)

```text
  QUY TRÌNH 4 BƯỚC HỌC MÁY:
  [1. Thu thập & Chuẩn bị dữ liệu] ─► [2. Huấn luyện mô hình] ─► [3. Đánh giá (Test)] ─► [4. Triển khai]
```

## 📊 Bảng đối chiếu: Học có giám sát vs Học không giám sát
| Tiêu chí | Học có giám sát (Supervised Learning) | Học không giám sát (Unsupervised Learning) |
| :--- | :--- | :--- |
| **Dữ liệu huấn luyện** | **Có nhãn (đáp án sẵn)** do con người/hệ thống gắn | **Không có nhãn** |
| **2 bài toán tiêu biểu** | • **Phân loại (Classification):** Lọc thư rác (Spam/Thường), chẩn đoán bệnh<br>• **Hồi quy (Regression):** Dự đoán giá nhà, nhiệt độ | • **Phân cụm (Clustering):** Gom nhóm khách hàng theo hành vi mua sắm<br>• Phát hiện bất thường |

## 💡 Ví dụ minh họa
- **Phân loại nhanh 2 bài toán thực tế:**
  - *Bài toán 1 (Học có giám sát):* Huấn luyện trên 10 000 email đã đánh nhãn `Spam` / `Bình thường` để lọc thư rác tự động.
  - *Bài toán 2 (Học không giám sát):* Gom 50 000 khách hàng chưa gắn nhãn thành 4 nhóm theo mức chi tiêu và khung giờ mua sắm (Phân cụm).

## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Cho rằng lọc thư rác là học không giám sát:** Sai! Tập email huấn luyện đã được gắn nhãn *Thư rác / Thư thường* → **Học có giám sát**.
- **⚠️ Cho rằng mô hình học máy dự đoán chính xác tuyệt đối 100%:** Sai! Mô hình học máy hoạt động theo xác suất và phụ thuộc chất lượng dữ liệu, luôn có sai số nhất định.

## ⚡ Ghi nhớ trong 30 giây
1. **Có nhãn** → Học có giám sát (Phân loại / Hồi quy); **Không nhãn** → Học không giám sát (Phân cụm).
2. **Bước 1** của mọi dự án Học máy luôn là **Thu thập và chuẩn bị dữ liệu**.$MD$,
    12, 25, 1, true, true
  )
  ON CONFLICT (slug) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    title = EXCLUDED.title,
    summary = EXCLUDED.summary,
    content_md = EXCLUDED.content_md,
    estimated_minutes = EXCLUDED.estimated_minutes,
    xp_reward = EXCLUDED.xp_reward,
    order_index = EXCLUDED.order_index,
    is_published = EXCLUDED.is_published,
    is_key_lesson = EXCLUDED.is_key_lesson
  RETURNING id INTO v_lesson_id;

  -- [12-F-CS] Bài 2 (CS). Khoa học dữ liệu, Big Data 5V và Vai trò của máy tính
  INSERT INTO public.lessons (topic_id, title, slug, summary, content_md, estimated_minutes, xp_reward, order_index, is_published, is_key_lesson)
  VALUES (
    v_12f_cs,
    'Bài 2 (CS). Khoa học dữ liệu, Big Data 5V và Vai trò của máy tính',
    'bai-2-cs-khoa-hoc-du-lieu',
    'Sơ đồ 3 trụ cột Khoa học dữ liệu, 5 đặc trưng 5V của Dữ liệu lớn và vai trò của GPU/TPU, Điện toán đám mây.',
    $MD$## 🎯 Mục tiêu bài học
- Hiểu mục tiêu, **3 nền tảng liên ngành** và quy trình của **Khoa học dữ liệu (Data Science)**.
- Thuộc **5 đặc trưng 5V của Dữ liệu lớn (Big Data)** và vai trò của **máy tính, GPU/TPU, Điện toán đám mây**.

## 🗺️ Sơ đồ Khoa học dữ liệu & 5V của Big Data
```text
        [Toán & Thống kê]  +  [Khoa học máy tính]  +  [Tri thức lĩnh vực]
                                       │
                                       ▼
                     ┌───────────────────────────────────┐
                     │    KHOA HỌC DỮ LIỆU (DATA SCIENCE) │
                     │  Biến dữ liệu thô → Tri thức hữu ích│
                     └───────────────────────────────────┘
```

| 5V của Dữ liệu lớn (Big Data) | Ý nghĩa ngắn gọn |
| :--- | :--- |
| **1. Volume (Khối lượng)** | Lượng dữ liệu khổng lồ (Terabyte, Petabyte...) |
| **2. Velocity (Tốc độ)** | Dữ liệu sinh ra và cần xử lí cực nhanh theo thời gian thực |
| **3. Variety (Đa dạng)** | Đủ định dạng: bảng (có cấu trúc), JSON (bán cấu trúc), ảnh/video/văn bản (phi cấu trúc) |
| **4. Veracity (Độ xác thực)** | Mức độ tin cậy, chính xác, không nhiễu của dữ liệu |
| **5. Value (Giá trị)** | Tri thức và lợi ích thực tế khai thác được từ dữ liệu |

## 💡 Vai trò đột phá của Máy tính trong Khoa học dữ liệu
- **GPU / TPU:** Xử lí **song song** hàng nghìn phép toán ma trận cùng lúc → rút ngắn thời gian phân tích & huấn luyện mô hình.
- **Điện toán đám mây (Cloud):** Lưu trữ và tính toán phân tán linh hoạt trên nhiều máy chủ.
- **Công cụ tiêu biểu:** Python (Pandas, Scikit-learn), Excel (**PivotTable**), SAS, SPSS, Power BI.

## 💡 Ví dụ minh họa
- **Ví dụ thực tế ứng dụng Khoa học dữ liệu:** Sàn thương mại điện tử thu thập hàng triệu lượt xem và giỏ hàng mỗi giờ (**Volume + Velocity**), gồm cả bảng đơn hàng, ảnh sản phẩm và bình luận văn bản (**Variety**), chạy phân tích trên **điện toán đám mây + GPU** để tự động gợi ý đúng món hàng khách đang tìm (**Value**).

## ⚡ Ghi nhớ trong 30 giây
1. **Khoa học dữ liệu** = Toán/Thống kê + Khoa học máy tính + Tri thức chuyên ngành → **Hỗ trợ con người ra quyết định** (không thay thế con người).
2. **Trực quan hóa dữ liệu** = biểu diễn dữ liệu bằng biểu đồ, đồ thị để thấy ngay quy luật.
3. **5V:** Volume – Velocity – Variety – Veracity – Value.$MD$,
    12, 25, 2, true, false
  )
  ON CONFLICT (slug) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    title = EXCLUDED.title,
    summary = EXCLUDED.summary,
    content_md = EXCLUDED.content_md,
    estimated_minutes = EXCLUDED.estimated_minutes,
    xp_reward = EXCLUDED.xp_reward,
    order_index = EXCLUDED.order_index,
    is_published = EXCLUDED.is_published,
    is_key_lesson = EXCLUDED.is_key_lesson
  RETURNING id INTO v_lesson_id;

  IF NOT EXISTS (SELECT 1 FROM public.questions WHERE lesson_id = v_lesson_id AND is_lesson_check = true) THEN
    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_12f_cs, v_lesson_id, 'mcq', 'biet', 'cs',
      $QMD$Trong 5 đặc trưng (5V) của Dữ liệu lớn (Big Data), thuật ngữ **Variety** biểu thị đặc điểm nào?$QMD$,
      '[{"key":"A","text":"Sự đa dạng về định dạng và nguồn dữ liệu (bảng, văn bản, ảnh, âm thanh, video)."},{"key":"B","text":"Tốc độ phát sinh dữ liệu rất nhanh."},{"key":"C","text":"Khối lượng dữ liệu cực lớn."},{"key":"D","text":"Giá trị kinh tế của dữ liệu."}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"A"}'::jsonb, $EXP$Variety = Đa dạng (có cấu trúc, bán cấu trúc, phi cấu trúc); Volume = Khối lượng; Velocity = Tốc độ; Value = Giá trị.$EXP$);

    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_12f_cs, v_lesson_id, 'mcq', 'hieu', 'cs',
      $QMD$Mục tiêu cốt lõi của **Khoa học dữ liệu** là gì?$QMD$,
      '[{"key":"A","text":"Khám phá tri thức và trích rút thông tin hữu ích từ dữ liệu để hỗ trợ ra quyết định."},{"key":"B","text":"Thay thế hoàn toàn vai trò ra quyết định của con người."},{"key":"C","text":"Chỉ phục vụ thiết kế giao diện đồ họa tĩnh."},{"key":"D","text":"Thu thập và công khai dữ liệu riêng tư cá nhân."}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"A"}'::jsonb, $EXP$Khoa học dữ liệu khai phá quy luật, trực quan hóa và hỗ trợ con người đưa ra quyết định tối ưu hơn.$EXP$);

    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_12f_cs, v_lesson_id, 'true_false_group', 'hieu', 'cs',
      $QMD$Xét các phát biểu về Khoa học dữ liệu và vai trò của máy tính:$QMD$,
      '[{"key":"a","text":"Khoa học dữ liệu kết hợp Toán – Thống kê, Khoa học máy tính và tri thức lĩnh vực chuyên ngành."},{"key":"b","text":"Bộ xử lí GPU/TPU và thuật toán song song giúp giảm mạnh thời gian xử lí dữ liệu lớn."},{"key":"c","text":"Công cụ PivotTable trong Excel dùng để tổng hợp và phân tích bảng dữ liệu nhanh chóng."},{"key":"d","text":"Trực quan hóa dữ liệu là quá trình mã hóa mật khẩu người dùng thành dãy nhị phân."}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"a":true,"b":true,"c":true,"d":false}'::jsonb, $EXP$- **a, b, c) Đúng.**
- **d) Sai:** Trực quan hóa dữ liệu là biểu diễn dữ liệu qua biểu đồ, đồ thị, hình ảnh để dễ quan sát quy luật.$EXP$);

  END IF;

  -- [12-F-CS] Bài 3 (CS). Kĩ thuật mô phỏng và Phần mềm mô phỏng
  INSERT INTO public.lessons (topic_id, title, slug, summary, content_md, estimated_minutes, xp_reward, order_index, is_published, is_key_lesson)
  VALUES (
    v_12f_cs,
    'Bài 3 (CS). Kĩ thuật mô phỏng và Phần mềm mô phỏng',
    'bai-3-cs-ki-thuat-mo-phong',
    'Khối kiến thức về lợi ích kĩ thuật mô phỏng trong đời sống và bảng tổng hợp các phần mềm mô phỏng điển hình (PhET, Cisco Packet Tracer, Flight Simulator).',
    $MD$## 🎯 Mục tiêu bài học
- Giải thích được **kĩ thuật mô phỏng** và 4 lợi ích cốt lõi khi giải quyết vấn đề thực tế.
- Nêu đúng tên và lĩnh vực ứng dụng của các **phần mềm mô phỏng** quen thuộc.

## 🗺️ Khối 1: Khi nào cần dùng Kĩ thuật mô phỏng?
```text
  Vấn đề thực tế:  Nguy hiểm (phẫu thuật, bay) │ Tốn kém (thử va chạm xe) │ Quá chậm/nhanh (thiên văn, phản ứng)
                                               ▼
  MÔ PHỎNG SỐ:     ✅ An toàn tuyệt đối  ·  ✅ Tiết kiệm chi phí  ·  ✅ Lặp lại vô hạn  ·  ✅ Tùy chỉnh tham số ngay
```

## 📊 Khối 2: Bảng phần mềm mô phỏng tiêu biểu
| Phần mềm / Hệ thống mô phỏng | Lĩnh vực ứng dụng | Lợi ích cụ thể |
| :--- | :--- | :--- |
| **PhET Interactive Simulations** | Giáo dục (Vật lí, Hóa, Sinh, Toán) | Thí nghiệm mạch điện, phản ứng hóa học, quang học an toàn ngay trên trình duyệt |
| **Cisco Packet Tracer** | Mạng máy tính | Thiết kế, cấu hình Router/Switch, quan sát đường đi gói tin không cần mua thiết bị thật |
| **Flight Simulator** | Hàng không | Đào tạo phi công xử lí thời tiết xấu, sự cố động cơ an toàn |
| **Mô phỏng va chạm / Y khoa / Thời tiết** | Công nghiệp, Y tế, Khí tượng | Kiểm tra độ an toàn ô tô, tập phẫu thuật, dự báo đường đi bão |

## 💡 Ví dụ minh họa
- **Ví dụ trong học tập THPT:**
  - Học Vật lí về mạch điện xoay chiều mà sợ chập cháy dụng cụ → Mở **PhET**, lắp bóng đèn, điện trở, pin ảo và tăng giảm hiệu điện thế ngay trên màn hình.
  - Học Tin học về mạng LAN 10 máy + 1 Router → Mở **Cisco Packet Tracer**, kéo thả thiết bị, gán IP `192.168.1.x` và gửi gói tin `ping` kiểm tra thông mạng.

## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Cho rằng mô phỏng luôn thay thế hoàn toàn thực nghiệm thật 100%:** Mô phỏng dựa trên mô hình toán học gần đúng — giúp tối ưu và giảm rủi ro trước khi kiểm chứng ngoài thực tế.

## ⚡ Ghi nhớ trong 30 giây
1. **4 lợi ích vàng của mô phỏng:** An toàn – Tiết kiệm – Lặp lại dễ dàng – Quan sát hiện tượng không thể thấy bằng mắt thường.
2. **PhET** = Thí nghiệm khoa học · **Cisco Packet Tracer** = Mạng máy tính.$MD$,
    10, 25, 3, true, false
  )
  ON CONFLICT (slug) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    title = EXCLUDED.title,
    summary = EXCLUDED.summary,
    content_md = EXCLUDED.content_md,
    estimated_minutes = EXCLUDED.estimated_minutes,
    xp_reward = EXCLUDED.xp_reward,
    order_index = EXCLUDED.order_index,
    is_published = EXCLUDED.is_published,
    is_key_lesson = EXCLUDED.is_key_lesson
  RETURNING id INTO v_lesson_id;

  IF NOT EXISTS (SELECT 1 FROM public.questions WHERE lesson_id = v_lesson_id AND is_lesson_check = true) THEN
    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_12f_cs, v_lesson_id, 'mcq', 'biet', 'cs',
      $QMD$Phần mềm mô phỏng **PhET Interactive Simulations** được sử dụng phổ biến trong lĩnh vực nào?$QMD$,
      '[{"key":"A","text":"Mô phỏng thí nghiệm giáo dục các môn Vật lí, Hóa học, Sinh học, Toán học."},{"key":"B","text":"Mô phỏng cấu hình bộ định tuyến Cisco."},{"key":"C","text":"Quản lí kế toán kho hàng."},{"key":"D","text":"Chỉnh sửa ảnh nghệ thuật."}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"A"}'::jsonb, $EXP$PhET chuyên cung cấp các mô phỏng thí nghiệm tương tác cho học sinh và giáo viên môn khoa học tự nhiên.$EXP$);

    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_12f_cs, v_lesson_id, 'mcq', 'biet', 'cs',
      $QMD$Phần mềm **Cisco Packet Tracer** hỗ trợ học sinh mô phỏng hoạt động của hệ thống nào?$QMD$,
      '[{"key":"A","text":"Hệ thống mạng máy tính (Router, Switch, PC, gói tin)."},{"key":"B","text":"Hệ mặt trời và chuyển động hành tinh."},{"key":"C","text":"Cấu trúc phân tử DNA."},{"key":"D","text":"Buồng lái máy bay thương mại."}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"A"}'::jsonb, $EXP$Cisco Packet Tracer là công cụ mô phỏng thiết kế và kiểm thử mạng máy tính rất phổ biến.$EXP$);

    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_12f_cs, v_lesson_id, 'true_false_group', 'hieu', 'cs',
      $QMD$Xét các phát biểu về lợi ích của kĩ thuật mô phỏng:$QMD$,
      '[{"key":"a","text":"Mô phỏng giúp thực hiện các thí nghiệm nguy hiểm hoặc tốn kém một cách an toàn và ít chi phí."},{"key":"b","text":"Người dùng có thể thay đổi các tham số đầu vào và lặp lại thí nghiệm mô phỏng nhiều lần."},{"key":"c","text":"Kĩ thuật mô phỏng chỉ dùng cho giải trí, không áp dụng được trong y tế hay hàng không."},{"key":"d","text":"Mô phỏng thời tiết giúp dự báo đường đi của bão để chủ động phòng tránh thiên tai."}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"a":true,"b":true,"c":false,"d":true}'::jsonb, $EXP$- **a, b, d) Đúng.**
- **c) Sai:** Mô phỏng được ứng dụng sâu rộng trong y tế (mô phỏng phẫu thuật), hàng không (mô phỏng bay), kỹ thuật và giáo dục.$EXP$);

  END IF;

  -- [11-F] Bài 1. CSDL quan hệ, Khóa chính, Khóa ngoài và Toàn vẹn tham chiếu
  INSERT INTO public.lessons (topic_id, title, slug, summary, content_md, estimated_minutes, xp_reward, order_index, is_published, is_key_lesson)
  VALUES (
    v_11f,
    'Bài 1. CSDL quan hệ, Khóa chính, Khóa ngoài và Toàn vẹn tham chiếu',
    'bai-1-csdl-quan-he-khoa-va-sql-co-ban',
    'Infographic sơ đồ ERD 1–N, bảng khái niệm cốt lõi (Bảng, Bản ghi, Trường, Khóa chính, Khóa ngoài) và nguyên tắc toàn vẹn dữ liệu.',
    $MD$## 🎯 Mục tiêu bài học
- Phân biệt rõ **Bảng (Quan hệ)**, **Hàng (Bản ghi / Bộ)**, **Cột (Trường / Thuộc tính)**.
- Xác định đúng **Khóa chính (Primary Key)**, **Khóa ngoài (Foreign Key)** và **Toàn vẹn tham chiếu**.

## 🗺️ Infographic Sơ đồ quan hệ ERD (1 : N) & Luồng xử lí SQL
![Infographic Sơ đồ quan hệ khóa chính – khóa ngoài và thứ tự thực thi câu lệnh SQL](/infographics/infographic-sql-erd.jpg)

## 📊 Bảng thuật ngữ CSDL quan hệ hay hỏi trong đề thi
| Thuật ngữ | Tên gọi khác | Đặc điểm cốt lõi |
| :--- | :--- | :--- |
| **Bảng (Table)** | Quan hệ (Relation) | Lưu dữ liệu về 1 loại đối tượng (vd: `HOCSINH`, `DIEM`) |
| **Hàng (Row)** | **Bản ghi (Record) / Bộ** | Thông tin đầy đủ của **1 cá thể** (1 học sinh) |
| **Cột (Column)** | **Trường (Field) / Thuộc tính** | Lưu 1 đặc trưng cùng kiểu dữ liệu (vd: `HoTen`, `NgaySinh`) |
| **Khóa chính (PK)** | Primary Key | **Duy nhất** (không trùng) và **khác rỗng (`NOT NULL`)** — nhận diện duy nhất mỗi bản ghi |
| **Khóa ngoài (FK)** | Foreign Key | Cột ở bảng con **tham chiếu tới Khóa chính** của bảng cha để tạo liên kết |

## 💡 Ví dụ minh họa
- **CSDL quản lí điểm gồm 2 bảng:**
  - `HOCSINH(MaHS [PK], HoTen, Lop)` — 1 học sinh có mã `HS01` duy nhất.
  - `DIEM(Id [PK], MaHS [FK], MonHoc, DiemSo)` — cột `MaHS` là khóa ngoài tham chiếu `HOCSINH.MaHS`.
  - **Toàn vẹn tham chiếu:** Nếu bảng `HOCSINH` chưa có mã `HS99`, hệ QTCSDL sẽ **từ chối** thêm điểm cho `HS99` vào bảng `DIEM`.

## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Nhầm Hàng là Thuộc tính:** Sai! **Hàng = Bản ghi (Bộ)**; **Cột = Trường (Thuộc tính)**.
- **⚠️ Chọn `HoTen` làm khóa chính:** Sai! Hai học sinh có thể trùng tên → phải chọn mã định danh duy nhất như `MaHS` hoặc `CCCD`.
- **⚠️ Toàn vẹn tham chiếu:** Không được nhập giá trị khóa ngoài ở bảng con nếu giá trị đó **chưa tồn tại** ở khóa chính bảng cha.

## ⚡ Ghi nhớ trong 30 giây
1. **Hàng = Bản ghi** · **Cột = Trường/Thuộc tính**.
2. **Khóa chính (PK)** = Không trùng + Không `NULL` · **Khóa ngoài (FK)** = Cầu nối liên kết giữa 2 bảng.
3. Mỗi bảng có **tối đa 1 khóa chính** (có thể gồm 1 hoặc nhiều cột ghép lại — khóa ghép), nhưng có thể có **nhiều khóa ngoài**.$MD$,
    12, 25, 1, true, true
  )
  ON CONFLICT (slug) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    title = EXCLUDED.title,
    summary = EXCLUDED.summary,
    content_md = EXCLUDED.content_md,
    estimated_minutes = EXCLUDED.estimated_minutes,
    xp_reward = EXCLUDED.xp_reward,
    order_index = EXCLUDED.order_index,
    is_published = EXCLUDED.is_published,
    is_key_lesson = EXCLUDED.is_key_lesson
  RETURNING id INTO v_lesson_id;

  -- [11-F] Bài 2. Ngôn ngữ truy vấn SQL: SELECT, WHERE, JOIN và ORDER BY
  INSERT INTO public.lessons (topic_id, title, slug, summary, content_md, estimated_minutes, xp_reward, order_index, is_published, is_key_lesson)
  VALUES (
    v_11f,
    'Bài 2. Ngôn ngữ truy vấn SQL: SELECT, WHERE, JOIN và ORDER BY',
    'bai-2-ngon-ngu-truy-van-sql-co-ban',
    'Sơ đồ thứ tự thực thi 6 bước của SQL, cú pháp mẫu JOIN nhiều bảng và bảng toán tử điều kiện WHERE thường gặp trong đề thi.',
    $MD$## 🎯 Mục tiêu bài học
- Viết và đọc hiểu câu lệnh `SELECT ... FROM ... INNER JOIN ... WHERE ... ORDER BY`.
- Nắm đúng **thứ tự thực thi logic** của truy vấn SQL và điều kiện kết nối bảng qua khóa.

## 🗺️ Sơ đồ thứ tự thực thi SQL
```text
  CÚ PHÁP VIẾT:     SELECT  ──►  FROM / JOIN  ──►  WHERE  ──►  ORDER BY
  THỨ TỰ MÁY CHẠY:  [1] FROM & JOIN (ghép bảng) → [2] WHERE (lọc dòng) → [3] SELECT (chọn cột) → [4] ORDER BY (sắp xếp)
```

## 💻 Mã nguồn SQL chuẩn hay xuất hiện trong đề THPT
```sql
-- Lấy Họ tên, Lớp và Điểm Tin >= 8.0, sắp xếp điểm giảm dần
SELECT hs.HoTen, hs.Lop, d.Diem
FROM HOCSINH AS hs
INNER JOIN DIEM AS d ON hs.MaHS = d.MaHS   -- Nối bảng qua Khóa chính = Khóa ngoài
WHERE d.Diem >= 8.0 AND hs.Lop = '12A1'    -- Lọc điều kiện (chuỗi đặt trong nháy đơn '...')
ORDER BY d.Diem DESC;                      -- ASC: tăng dần (mặc định) | DESC: giảm dần
```

## 📊 Bảng tra nhanh các từ khóa SQL cốt lõi
| Từ khóa | Tác dụng | Lưu ý hay bị gài bẫy |
| :--- | :--- | :--- |
| `SELECT DISTINCT` | Loại bỏ các dòng kết quả trùng lặp | `SELECT *` lấy tất cả các cột |
| `INNER JOIN ... ON` | Ghép 2 bảng dựa trên cặp khóa khớp nhau | **Bắt buộc có `ON`** (thiếu `ON` là sai cú pháp/tích Đề-các) |
| `WHERE` | Lọc từng bản ghi thỏa điều kiện | Dùng `=`, `<>`, `AND`, `OR`, `BETWEEN`, `LIKE 'Ng%'` |
| `ORDER BY` | Sắp xếp kết quả trả về | `ASC` = tăng dần (mặc định) · `DESC` = giảm dần |

## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ `INNER JOIN` thiếu điều kiện `ON`:** Rất hay gặp trong câu Đúng/Sai! Ví dụ `FROM hocsinh INNER JOIN diem WHERE ...` thiếu `ON hocsinh.MaHS = diem.MaHS` là **SAI**.
- **⚠️ Muốn lấy dữ liệu từ 3 bảng liên kết dây chuyền** (vd `HOCSINH` → `LOP` → `GIAOVIEN`) thì phải **`JOIN` qua bảng trung gian `LOP`** chứ không nối thẳng `HOCSINH` với `GIAOVIEN` khi không có khóa chung.

## ⚡ Ghi nhớ trong 30 giây
1. Ghép bảng luôn viết: `FROM BangA INNER JOIN BangB ON BangA.Khoa = BangB.Khoa`.
2. Chuỗi văn bản trong SQL đặt trong **nháy đơn `'12A1'`**; kí tự đại diện `%` dùng với **`LIKE`**.
3. **`ASC`** = Tăng dần · **`DESC`** = Giảm dần.$MD$,
    15, 30, 2, true, true
  )
  ON CONFLICT (slug) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    title = EXCLUDED.title,
    summary = EXCLUDED.summary,
    content_md = EXCLUDED.content_md,
    estimated_minutes = EXCLUDED.estimated_minutes,
    xp_reward = EXCLUDED.xp_reward,
    order_index = EXCLUDED.order_index,
    is_published = EXCLUDED.is_published,
    is_key_lesson = EXCLUDED.is_key_lesson
  RETURNING id INTO v_lesson_id;

  IF NOT EXISTS (SELECT 1 FROM public.questions WHERE lesson_id = v_lesson_id AND is_lesson_check = true) THEN
    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_11f, v_lesson_id, 'mcq', 'biet', 'common',
      $QMD$Trong câu lệnh `SELECT` của SQL, mệnh đề nào dùng để **sắp xếp** kết quả truy vấn theo thứ tự tăng dần hoặc giảm dần?$QMD$,
      '[{"key":"A","text":"ORDER BY"},{"key":"B","text":"WHERE"},{"key":"C","text":"INNER JOIN"},{"key":"D","text":"FROM"}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"A"}'::jsonb, $EXP$`ORDER BY cot ASC` sắp xếp tăng dần; `ORDER BY cot DESC` sắp xếp giảm dần.$EXP$);

    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_11f, v_lesson_id, 'mcq', 'hieu', 'common',
      $QMD$Câu lệnh SQL nào dưới đây lấy danh sách `HoTen`, `Diem` của các học sinh có `Diem >= 8` từ 2 bảng `HOCSINH(MaHS, HoTen)` và `DIEM(MaHS, Diem)` một cách **đúng cú pháp**?$QMD$,
      '[{"key":"A","text":"SELECT HOCSINH.HoTen, DIEM.Diem FROM HOCSINH INNER JOIN DIEM ON HOCSINH.MaHS = DIEM.MaHS WHERE DIEM.Diem >= 8;"},{"key":"B","text":"SELECT HoTen, Diem FROM HOCSINH INNER JOIN DIEM WHERE Diem >= 8;"},{"key":"C","text":"SELECT HoTen, Diem WHERE Diem >= 8 FROM HOCSINH, DIEM;"},{"key":"D","text":"FROM HOCSINH SELECT HoTen WHERE Diem >= 8;"}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"A"}'::jsonb, $EXP$`INNER JOIN` bắt buộc có mệnh đề `ON` để chỉ rõ trường khóa kết nối giữa 2 bảng (`HOCSINH.MaHS = DIEM.MaHS`).$EXP$);

    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_11f, v_lesson_id, 'true_false_group', 'hieu', 'common',
      $QMD$Cho câu lệnh SQL:
```sql
SELECT HoTen, Diem FROM HOCSINH WHERE Lop = '12A1' ORDER BY Diem DESC;
```$QMD$,
      '[{"key":"a","text":"Kết quả chỉ hiển thị 2 cột là HoTen và Diem."},{"key":"b","text":"Chỉ những học sinh thuộc lớp 12A1 mới xuất hiện trong kết quả."},{"key":"c","text":"Danh sách kết quả được sắp xếp theo điểm tăng dần từ thấp đến cao."},{"key":"d","text":"Nếu muốn lấy tất cả các cột của bảng HOCSINH, có thể thay HoTen, Diem bằng dấu *."}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"a":true,"b":true,"c":false,"d":true}'::jsonb, $EXP$- **a, b, d) Đúng.**
- **c) Sai:** `DESC` là sắp xếp **giảm dần** (cao xuống thấp); tăng dần là `ASC`.$EXP$);

  END IF;

  -- [11-F] Bài 3. Hệ QTCSDL (DDL/DML/DCL), Kiến trúc tập trung – phân tán & Bảo mật
  INSERT INTO public.lessons (topic_id, title, slug, summary, content_md, estimated_minutes, xp_reward, order_index, is_published, is_key_lesson)
  VALUES (
    v_11f,
    'Bài 3. Hệ QTCSDL (DDL/DML/DCL), Kiến trúc tập trung – phân tán & Bảo mật',
    'bai-2-he-qtcsdl-kien-truc-va-bao-mat-csdl',
    'Bảng phân loại 3 nhóm lệnh SQL (DDL – DML – DCL), so sánh CSDL tập trung vs phân tán và 4 biện pháp bảo mật CSDL.',
    $MD$## 🎯 Mục tiêu bài học
- Phân loại đúng 3 nhóm ngôn ngữ của SQL: **DDL, DML, DCL**.
- Phân biệt rõ kiến trúc **CSDL tập trung** và **CSDL phân tán**.
- Nêu được các biện pháp cốt lõi **bảo mật và sao lưu** hệ CSDL.

## 📊 Khối 1: 3 nhóm lệnh của ngôn ngữ SQL
| Nhóm lệnh | Tên đầy đủ | Lệnh tiêu biểu | Tác dụng |
| :--- | :--- | :--- | :--- |
| **DDL** *(Định nghĩa)* | Data Definition Language | `CREATE`, `ALTER`, `DROP` | Tạo mới, sửa cấu trúc, xóa **bảng / CSDL** |
| **DML** *(Thao tác)* | Data Manipulation Language | `SELECT`, `INSERT`, `UPDATE`, `DELETE` | Truy vấn, thêm, sửa, xóa **dữ liệu (bản ghi)** |
| **DCL** *(Kiểm soát)* | Data Control Language | `GRANT`, `REVOKE` | Cấp quyền và thu hồi quyền truy cập |

## 📊 Khối 2: Kiến trúc Tập trung vs Phân tán
| Tiêu chí | CSDL Tập trung (Centralized) | CSDL Phân tán (Distributed) |
| :--- | :--- | :--- |
| **Nơi lưu trữ** | Toàn bộ dữ liệu nằm trên **1 máy tính / 1 máy chủ** duy nhất | Dữ liệu chia nhỏ/nhân bản trên **nhiều trạm** nối mạng |
| **Ưu điểm** | Dễ quản trị, dễ đảm bảo nhất quán | Tốc độ truy cập địa phương nhanh, **chịu lỗi cao**, dễ mở rộng |
| **Ví dụ** | CSDL quản lí điểm tại 1 trường THPT | Hệ thống ngân hàng đa chi nhánh, thương mại điện tử toàn quốc |

## 🔒 Khối 3: 4 biện pháp bảo mật CSDL bắt buộc nhớ
1. **Xác thực người dùng:** Tên đăng nhập, mật khẩu mạnh, xác thực đa yếu tố.
2. **Phân quyền theo vai trò (Đặc quyền tối thiểu):** Học sinh chỉ xem điểm của mình; chỉ giáo viên/quản trị mới được nhập/sửa.
3. **Mã hóa dữ liệu & Ghi nhật kí (Log):** Bảo vệ mật khẩu, lưu vết truy cập để kiểm tra khi có sự cố.
4. **Sao lưu định kì (Backup):** Phục hồi dữ liệu khi hỏng ổ cứng hoặc bị mã độc tấn công.

## 💡 Ví dụ minh họa
- **Nhận diện nhanh 3 nhóm lệnh SQL:**
  - `CREATE TABLE LOP (...)` → **DDL** (tạo cấu trúc bảng).
  - `INSERT INTO LOP VALUES ('12A1', 42)` → **DML** (thêm dữ liệu).
  - `GRANT SELECT ON DIEM TO hs_role` → **DCL** (phân quyền chỉ xem cho học sinh).

## ⚡ Ghi nhớ trong 30 giây
1. **DDL** (`CREATE/ALTER/DROP`) = Cấu trúc · **DML** (`SELECT/INSERT/UPDATE/DELETE`) = Dữ liệu · **DCL** (`GRANT/REVOKE`) = Phân quyền.
2. Lưu trên 1 máy = **Tập trung** · Lưu trên nhiều máy nối mạng = **Phân tán**.$MD$,
    12, 25, 3, true, false
  )
  ON CONFLICT (slug) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    title = EXCLUDED.title,
    summary = EXCLUDED.summary,
    content_md = EXCLUDED.content_md,
    estimated_minutes = EXCLUDED.estimated_minutes,
    xp_reward = EXCLUDED.xp_reward,
    order_index = EXCLUDED.order_index,
    is_published = EXCLUDED.is_published,
    is_key_lesson = EXCLUDED.is_key_lesson
  RETURNING id INTO v_lesson_id;

  -- [11-F-ICT] Bài 1 (ICT). Thực hành tạo bảng, thiết lập Khóa, Liên kết và Cập nhật CSDL
  INSERT INTO public.lessons (topic_id, title, slug, summary, content_md, estimated_minutes, xp_reward, order_index, is_published, is_key_lesson)
  VALUES (
    v_11f_ict,
    'Bài 1 (ICT). Thực hành tạo bảng, thiết lập Khóa, Liên kết và Cập nhật CSDL',
    'bai-1-ict-thiet-ke-va-khai-thac-csdl-quan-li',
    'Quy trình thực hành tạo lập CSDL quản lí trên HeidiSQL/MySQL, chọn kiểu dữ liệu, thiết lập khóa chính/ngoài và thêm–sửa–xóa dữ liệu an toàn.',
    $MD$## 🎯 Mục tiêu bài học
- Tạo được bảng, chọn đúng **kiểu dữ liệu**, chỉ định **khóa chính (`PRIMARY KEY`)** và **khóa ngoài (`FOREIGN KEY`)**.
- Thực hiện chính xác thao tác **thêm (`INSERT`), sửa (`UPDATE`), xóa (`DELETE`)** và đảm bảo toàn vẹn tham chiếu.

## 🗺️ Sơ đồ quy trình tạo lập CSDL quản lí thực tế
```text
  [1. Tạo CSDL] ─► [2. Tạo bảng cha trước] ─► [3. Tạo bảng con + FK] ─► [4. Nhập/Cập nhật dữ liệu]
  CREATE DATABASE  SACH(MaSach PK, ...)       MUONSACH(MaPhieu PK,      INSERT bảng cha trước,
                   BANDOC(MaBD PK, ...)         MaSach FK, MaBD FK)     rồi mới INSERT bảng con!
```

## 💻 Mã nguồn SQL tạo bảng & cập nhật mẫu
```sql
CREATE TABLE SACH (
  MaSach  VARCHAR(10) PRIMARY KEY,
  TenSach VARCHAR(150) NOT NULL,
  DonGia  INT CHECK (DonGia >= 0)
);

CREATE TABLE MUONSACH (
  MaPhieu  INT AUTO_INCREMENT PRIMARY KEY,
  MaSach   VARCHAR(10) NOT NULL,
  NgayMuon DATE NOT NULL,
  FOREIGN KEY (MaSach) REFERENCES SACH(MaSach)
);

-- Cập nhật giá sách có mã 'S01' (LUÔN PHẢI CÓ WHERE!)
UPDATE SACH SET DonGia = 45000 WHERE MaSach = 'S01';
```

## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Quên `WHERE` trong `UPDATE` / `DELETE`:** Sẽ sửa hoặc xóa **toàn bộ các dòng** trong bảng!
- **⚠️ Nhập sai kiểu dữ liệu:** Cột giá tiền, điểm số, số lượng phải dùng **kiểu số** (`INT`, `DECIMAL`) để tính tổng/so sánh; cột tên, số điện thoại (có số 0 đầu) dùng **kiểu xâu kí tự** (`VARCHAR`).

## ⚡ Ghi nhớ trong 30 giây
1. Luôn tạo và nhập dữ liệu **bảng cha (chứa PK)** trước, **bảng con (chứa FK)** sau.
2. `AUTO_INCREMENT` tự động tăng cho khóa chính số nguyên.
3. Không dùng kiểu số cho SĐT/CCCD vì dễ mất số `0` ở đầu.$MD$,
    12, 25, 1, true, true
  )
  ON CONFLICT (slug) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    title = EXCLUDED.title,
    summary = EXCLUDED.summary,
    content_md = EXCLUDED.content_md,
    estimated_minutes = EXCLUDED.estimated_minutes,
    xp_reward = EXCLUDED.xp_reward,
    order_index = EXCLUDED.order_index,
    is_published = EXCLUDED.is_published,
    is_key_lesson = EXCLUDED.is_key_lesson
  RETURNING id INTO v_lesson_id;

  -- [11-F-ICT] Bài 2 (ICT). Truy vấn thống kê (GROUP BY, HAVING) và Khai thác CSDL
  INSERT INTO public.lessons (topic_id, title, slug, summary, content_md, estimated_minutes, xp_reward, order_index, is_published, is_key_lesson)
  VALUES (
    v_11f_ict,
    'Bài 2 (ICT). Truy vấn thống kê (GROUP BY, HAVING) và Khai thác CSDL',
    'bai-2-ict-truy-van-thong-ke-khai-thac-csdl',
    'Infographic đường ống SQL 6 bước, bảng hàm tổng hợp (COUNT, SUM, AVG, MAX, MIN) và phân biệt rõ WHERE vs HAVING.',
    $MD$## 🎯 Mục tiêu bài học
- Sử dụng thành thạo các hàm tổng hợp **`COUNT`, `SUM`, `AVG`, `MAX`, `MIN`** kết hợp **`GROUP BY`** và **`HAVING`**.
- Kết nối nhiều bảng (`INNER JOIN`) để kết xuất báo cáo thống kê thực tế.

## 🗺️ Infographic Thứ tự thực thi 6 bước của truy vấn tổng hợp
![Infographic Sơ đồ ERD và Thứ tự thực thi 6 bước của câu lệnh SQL](/infographics/infographic-sql-erd.jpg)

## 💻 Mã nguồn Truy vấn thống kê chuẩn
```sql
-- Thống kê số lượng sách đã mượn theo từng bạn đọc, chỉ lấy bạn mượn >= 3 quyển
SELECT bd.HoTen, COUNT(ms.MaPhieu) AS SoLuotMuon
FROM BANDOC AS bd
INNER JOIN MUONSACH AS ms ON bd.MaBD = ms.MaBD
WHERE ms.NgayMuon >= '2025-01-01'         -- Lọc từng phiếu mượn TRƯỚC khi gom nhóm
GROUP BY bd.MaBD, bd.HoTen                -- Gom nhóm theo từng bạn đọc
HAVING COUNT(ms.MaPhieu) >= 3             -- Lọc kết quả NHÓM SAU khi đếm
ORDER BY SoLuotMuon DESC;                 -- Sắp xếp giảm dần
```

## 📊 Bảng so sánh kinh điển: `WHERE` vs `HAVING`
| Tiêu chí | `WHERE` | `HAVING` |
| :--- | :--- | :--- |
| **Thời điểm chạy** | **Trước** `GROUP BY` | **Sau** `GROUP BY` |
| **Đối tượng lọc** | Lọc **từng bản ghi (dòng)** đơn lẻ | Lọc **từng nhóm** đã gom |
| **Dùng được `COUNT/SUM/AVG`?** | ❌ **KHÔNG** | ✅ **CÓ** |

## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Viết `WHERE SUM(ThanhTien) > 5000000`:** **SAI!** Mọi điều kiện chứa hàm tổng hợp (`COUNT`, `SUM`, `AVG`, `MAX`, `MIN`) bắt buộc phải đặt ở **`HAVING`**.

## ⚡ Ghi nhớ trong 30 giây
1. **5 hàm tổng hợp:** `COUNT` (đếm) · `SUM` (tổng) · `AVG` (trung bình) · `MAX` (lớn nhất) · `MIN` (nhỏ nhất).
2. **Thứ tự 6 bước:** `FROM/JOIN` → `WHERE` → `GROUP BY` → `HAVING` → `SELECT` → `ORDER BY`.$MD$,
    15, 30, 2, true, true
  )
  ON CONFLICT (slug) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    title = EXCLUDED.title,
    summary = EXCLUDED.summary,
    content_md = EXCLUDED.content_md,
    estimated_minutes = EXCLUDED.estimated_minutes,
    xp_reward = EXCLUDED.xp_reward,
    order_index = EXCLUDED.order_index,
    is_published = EXCLUDED.is_published,
    is_key_lesson = EXCLUDED.is_key_lesson
  RETURNING id INTO v_lesson_id;

  IF NOT EXISTS (SELECT 1 FROM public.questions WHERE lesson_id = v_lesson_id AND is_lesson_check = true) THEN
    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_11f_ict, v_lesson_id, 'mcq', 'biet', 'ict',
      $QMD$Trong SQL, hàm tổng hợp nào dùng để tính **giá trị trung bình** của một cột số?$QMD$,
      '[{"key":"A","text":"AVG()"},{"key":"B","text":"SUM()"},{"key":"C","text":"COUNT()"},{"key":"D","text":"MAX()"}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"A"}'::jsonb, $EXP$`AVG()` tính trung bình cộng; `SUM()` tính tổng; `COUNT()` đếm số bản ghi; `MAX()` tìm giá trị lớn nhất.$EXP$);

    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_11f_ict, v_lesson_id, 'mcq', 'hieu', 'ict',
      $QMD$Câu lệnh nào lọc ra các lớp có **sĩ số lớn hơn 40 học sinh** từ bảng `HOCSINH(MaHS, HoTen, Lop)`?$QMD$,
      '[{"key":"A","text":"SELECT Lop, COUNT(*) FROM HOCSINH GROUP BY Lop HAVING COUNT(*) > 40;"},{"key":"B","text":"SELECT Lop, COUNT(*) FROM HOCSINH WHERE COUNT(*) > 40 GROUP BY Lop;"},{"key":"C","text":"SELECT Lop, SUM(*) FROM HOCSINH GROUP BY Lop HAVING SUM(*) > 40;"},{"key":"D","text":"SELECT Lop FROM HOCSINH ORDER BY COUNT(*) > 40;"}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"A"}'::jsonb, $EXP$Gom nhóm theo `Lop` bằng `GROUP BY Lop` và lọc điều kiện trên hàm đếm `COUNT(*)` bằng mệnh đề `HAVING`.$EXP$);

    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_11f_ict, v_lesson_id, 'true_false_group', 'hieu', 'ict',
      $QMD$Xét các mệnh đề trong truy vấn thống kê SQL:$QMD$,
      '[{"key":"a","text":"Mệnh đề WHERE lọc từng bản ghi trước khi thực hiện gom nhóm GROUP BY."},{"key":"b","text":"Mệnh đề HAVING dùng để lọc điều kiện trên kết quả của các hàm tổng hợp như COUNT, SUM, AVG."},{"key":"c","text":"Có thể dùng hàm SUM(SoLuong) trực tiếp bên trong mệnh đề WHERE."},{"key":"d","text":"Thứ tự thực thi logic của SELECT diễn ra sau FROM, WHERE, GROUP BY và HAVING."}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"a":true,"b":true,"c":false,"d":true}'::jsonb, $EXP$- **a, b, d) Đúng.**
- **c) Sai:** Không dùng hàm tổng hợp trong `WHERE`, phải dùng `HAVING`.$EXP$);

  END IF;

  -- [11-F-CS] Bài 1 (CS). Tìm kiếm tuần tự, Tìm kiếm nhị phân & Độ phức tạp Big-O
  INSERT INTO public.lessons (topic_id, title, slug, summary, content_md, estimated_minutes, xp_reward, order_index, is_published, is_key_lesson)
  VALUES (
    v_11f_cs,
    'Bài 1 (CS). Tìm kiếm tuần tự, Tìm kiếm nhị phân & Độ phức tạp Big-O',
    'bai-1-cs-tim-kiem-nhi-phan-sap-xep-do-phuc-tap',
    'Infographic cơ chế chia đôi Tìm kiếm nhị phân O(log n) + Đồ thị tăng trưởng Big-O, mã nguồn Python chuẩn và quy tắc đánh giá độ phức tạp.',
    $MD$## 🎯 Mục tiêu bài học
- Phân biệt điều kiện và cơ chế hoạt động của **Tìm kiếm tuần tự** và **Tìm kiếm nhị phân**.
- Xác định nhanh **độ phức tạp thời gian Big-O** của các thuật toán và đoạn chương trình cơ bản.

## 🗺️ Infographic Tìm kiếm nhị phân & Đồ thị Big-O
![Infographic Cơ chế chia đôi Tìm kiếm nhị phân O(log n) và Đồ thị tăng trưởng độ phức tạp Big-O](/infographics/infographic-algorithms-bigo.jpg)

## 💻 Mã nguồn Tìm kiếm nhị phân (Python)
```python
def binary_search(a, x):
    left, right = 0, len(a) - 1
    while left <= right:
        mid = (left + right) // 2      # Chọn phần tử chính giữa
        if a[mid] == x:
            return mid                 # Tìm thấy tại chỉ số mid
        elif a[mid] < x:
            left = mid + 1             # Loại bỏ nửa bên trái
        else:
            right = mid - 1            # Loại bỏ nửa bên phải
    return -1                          # Không tìm thấy
```

## 📊 Bảng so sánh & Quy tắc tính nhanh Big-O
| Thuật toán / Cấu trúc | Điều kiện đầu vào | Độ phức tạp xấu nhất |
| :--- | :--- | :---: |
| **Tìm kiếm tuần tự** | Mảng bất kì (không cần sắp xếp) | `O(n)` |
| **Tìm kiếm nhị phân** | **Bắt buộc mảng đã sắp xếp** | `O(log n)` |
| 1 vòng lặp chạy `n` lần | — | `O(n)` |
| 2 vòng lặp lồng nhau chạy `n` lần | — | `O(n²)` |

**Thứ tự tăng trưởng (nhanh → chậm):** `O(1) < O(log n) < O(n) < O(n log n) < O(n²) < O(2ⁿ)`.

## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Quên điều kiện mảng đã sắp xếp:** Tìm kiếm nhị phân cho kết quả **sai** nếu mảng đầu vào chưa có thứ tự.
- **⚠️ Nhầm quy tắc cộng và nhân Big-O:** Hai vòng lặp **nối tiếp** nhau → `O(n) + O(n) = O(n)`; hai vòng lặp **lồng** nhau → `O(n) × O(n) = O(n²)`.

## ⚡ Ghi nhớ trong 30 giây
1. Tìm kiếm nhị phân: **Mảng đã sắp xếp** + chia đôi liên tục → **`O(log n)`**.
2. Nối tiếp lấy **max**, lồng nhau lấy **tích**, bỏ **hằng số nhân**.$MD$,
    15, 30, 1, true, true
  )
  ON CONFLICT (slug) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    title = EXCLUDED.title,
    summary = EXCLUDED.summary,
    content_md = EXCLUDED.content_md,
    estimated_minutes = EXCLUDED.estimated_minutes,
    xp_reward = EXCLUDED.xp_reward,
    order_index = EXCLUDED.order_index,
    is_published = EXCLUDED.is_published,
    is_key_lesson = EXCLUDED.is_key_lesson
  RETURNING id INTO v_lesson_id;

  -- [11-F-CS] Bài 2 (CS). Các thuật toán Sắp xếp (Chọn, Chèn, Nổi bọt) & Đệ quy
  INSERT INTO public.lessons (topic_id, title, slug, summary, content_md, estimated_minutes, xp_reward, order_index, is_published, is_key_lesson)
  VALUES (
    v_11f_cs,
    'Bài 2 (CS). Các thuật toán Sắp xếp (Chọn, Chèn, Nổi bọt) & Đệ quy',
    'bai-2-cs-cac-thuat-toan-sap-xep-va-de-quy',
    'Bảng so sánh ý tưởng, từng bước chạy và độ phức tạp của 3 thuật toán sắp xếp kinh điển cùng cấu trúc 2 phần của hàm đệ quy.',
    $MD$## 🎯 Mục tiêu bài học
- Mô phỏng được từng bước chạy của **Sắp xếp chọn (Selection)**, **Sắp xếp chèn (Insertion)** và **Sắp xếp nổi bọt (Bubble)**.
- Viết và lần vết được một **hàm đệ quy** có điều kiện dừng.

## 📊 Bảng so sánh 3 thuật toán Sắp xếp cơ bản
| Thuật toán | Ý tưởng cốt lõi (1 dòng dễ nhớ) | Tốt nhất | Xấu nhất |
| :--- | :--- | :---: | :---: |
| **Sắp xếp Chọn (Selection)** | Mỗi bước tìm phần tử **nhỏ nhất** đoạn chưa xếp, đổi chỗ lên đầu | `O(n²)` | `O(n²)` |
| **Sắp xếp Chèn (Insertion)** | Lấy `a[i]` **chèn vào đúng vị trí** trong dãy con `a[0..i-1]` đã xếp | **`O(n)`** *(đã tăng dần)* | `O(n²)` *(giảm dần)* |
| **Sắp xếp Nổi bọt (Bubble)** | So sánh **cặp kề nhau** `a[j]` và `a[j+1]`, sai thứ tự thì hoán đổi để số lớn "nổi" về cuối | `O(n)` *(có cờ dừng)* | `O(n²)` |

## 💻 Mã nguồn mẫu: Sắp xếp Chèn & Đệ quy
```python
# 1. Sắp xếp Chèn (Insertion Sort) tăng dần
def insertion_sort(a):
    for i in range(1, len(a)):
        x = a[i]
        j = i - 1
        while j >= 0 and a[j] > x:     # Dịch các phần tử > x sang phải
            a[j + 1] = a[j]
            j -= 1
        a[j + 1] = x                   # Chèn x vào đúng vị trí

# 2. Hàm Đệ quy tính giai thừa n!
def giaithua(n):
    if n <= 1:                         # (1) Điều kiện dừng (Base case) — BẮT BUỘC
        return 1
    return n * giaithua(n - 1)         # (2) Lời gọi đệ quy thu nhỏ bài toán
```

## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Hàm đệ quy thiếu điều kiện dừng:** Gây lặp vô hạn dẫn tới lỗi tràn ngăn xếp (`RecursionError`).
- **⚠️ Nhầm kết quả sau `k` bước:**
  - **Selection Sort** sau `k` bước → `k` phần tử **nhỏ nhất toàn mảng** ở đầu mảng.
  - **Bubble Sort** sau `k` bước → `k` phần tử **lớn nhất toàn mảng** ở cuối mảng.
  - **Insertion Sort** sau `k` bước → đoạn đầu `a[0..k]` được sắp xếp tương đối với nhau.

## ⚡ Ghi nhớ trong 30 giây
1. **Chọn** = tìm min đưa lên đầu · **Chèn** = chèn vào dãy đã xếp · **Nổi bọt** = đổi chỗ cặp kề nhau.
2. **Insertion Sort** chạy nhanh nhất `O(n)` khi mảng **đã tăng dần** và chậm nhất `O(n²)` khi mảng **giảm dần**.
3. Đệ quy luôn gồm 2 phần: **Điều kiện dừng** + **Bước gọi lại chính nó tiến về điểm dừng**.$MD$,
    15, 30, 2, true, true
  )
  ON CONFLICT (slug) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    title = EXCLUDED.title,
    summary = EXCLUDED.summary,
    content_md = EXCLUDED.content_md,
    estimated_minutes = EXCLUDED.estimated_minutes,
    xp_reward = EXCLUDED.xp_reward,
    order_index = EXCLUDED.order_index,
    is_published = EXCLUDED.is_published,
    is_key_lesson = EXCLUDED.is_key_lesson
  RETURNING id INTO v_lesson_id;

  IF NOT EXISTS (SELECT 1 FROM public.questions WHERE lesson_id = v_lesson_id AND is_lesson_check = true) THEN
    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_11f_cs, v_lesson_id, 'mcq', 'biet', 'cs',
      $QMD$Thuật toán **Sắp xếp chèn (Insertion Sort)** đạt độ phức tạp tốt nhất `O(n)` trong trường hợp nào?$QMD$,
      '[{"key":"A","text":"Mảng đầu vào đã được sắp xếp tăng dần sẵn."},{"key":"B","text":"Mảng đầu vào đang sắp xếp giảm dần."},{"key":"C","text":"Mảng đầu vào ngẫu nhiên hoàn toàn."},{"key":"D","text":"Mảng chỉ gồm các số âm."}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"A"}'::jsonb, $EXP$Khi mảng đã tăng dần sẵn, vòng lặp `while` dừng ngay sau 1 phép so sánh ở mỗi bước → tổng `O(n)`.$EXP$);

    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_11f_cs, v_lesson_id, 'mcq', 'hieu', 'cs',
      $QMD$Cho mảng `a = [5, 2, 8, 1, 4]`. Sau **2 bước lặp đầu tiên** của thuật toán **Sắp xếp chọn (Selection Sort)** tăng dần, 2 phần tử đầu mảng là:$QMD$,
      '[{"key":"A","text":"1, 2"},{"key":"B","text":"2, 5"},{"key":"C","text":"1, 4"},{"key":"D","text":"4, 8"}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"A"}'::jsonb, $EXP$Bước 1 đưa phần tử nhỏ nhất (1) lên đầu → `[1, 2, 8, 5, 4]`. Bước 2 chọn min đoạn còn lại (2) giữ nguyên vị trí 1 → 2 phần tử đầu là `1, 2`.$EXP$);

    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_11f_cs, v_lesson_id, 'true_false_group', 'hieu', 'cs',
      $QMD$Xét các phát biểu về thuật toán sắp xếp và đệ quy:$QMD$,
      '[{"key":"a","text":"Thuật toán Sắp xếp nổi bọt so sánh từng cặp phần tử kề nhau và hoán đổi nếu sai thứ tự."},{"key":"b","text":"Độ phức tạp thời gian trường hợp xấu nhất của Sắp xếp chọn, Sắp xếp chèn và Sắp xếp nổi bọt đều là O(n²)."},{"key":"c","text":"Một hàm đệ quy không cần điều kiện dừng vẫn luôn tự kết thúc sau 10 bước."},{"key":"d","text":"Sau bước lặp thứ nhất của Sắp xếp nổi bọt tăng dần, phần tử lớn nhất toàn mảng nằm ở vị trí cuối cùng."}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"a":true,"b":true,"c":false,"d":true}'::jsonb, $EXP$- **a, b, d) Đúng.**
- **c) Sai:** Thiếu điều kiện dừng sẽ gây đệ quy vô hạn (tràn ngăn xếp).$EXP$);

  END IF;

  -- [11-F-CS] Bài 3 (CS). Thiết kế mô-đun, Mảng 2 chiều, Danh sách liên kết & Kiểm thử
  INSERT INTO public.lessons (topic_id, title, slug, summary, content_md, estimated_minutes, xp_reward, order_index, is_published, is_key_lesson)
  VALUES (
    v_11f_cs,
    'Bài 3 (CS). Thiết kế mô-đun, Mảng 2 chiều, Danh sách liên kết & Kiểm thử',
    'bai-2-cs-thiet-ke-mo-dun-mang-2-chieu-kiem-thu',
    'Khối kiến thức về làm mịn dần, thiết kế mô-đun, cấu trúc dữ liệu (Mảng 2D, Linked List, Stack, Queue) và nguyên tắc kiểm thử chương trình.',
    $MD$## 🎯 Mục tiêu bài học
- Nắm kĩ thuật **Thiết kế từ trên xuống (Làm mịn dần)** và lợi ích của **Thiết kế mô-đun / Thư viện chương trình**.
- Phân biệt **Mảng 2 chiều**, **Danh sách liên kết**, **Ngăn xếp (Stack – LIFO)** và **Hàng đợi (Queue – FIFO)**.
- Biết vai trò và cách thiết kế **bộ dữ liệu kiểm thử (Test-suite)**.

## 📊 Khối 1: Bảng so sánh 4 Cấu trúc dữ liệu cốt lõi
| Cấu trúc dữ liệu | Nguyên tắc / Cách tổ chức | Truy cập `i` | Thêm / Xóa |
| :--- | :--- | :---: | :---: |
| **Mảng 1 chiều & 2 chiều** | Các ô nhớ liên tiếp, truy cập trực tiếp `a[i]` hoặc `a[hang][cot]` | **`O(1)`** | Chậm `O(n)` ở giữa |
| **Danh sách liên kết** | Mỗi nút chứa `(dữ liệu + con trỏ trỏ nút kế tiếp)` | Chậm `O(n)` | **Nhanh `O(1)`** tại con trỏ |
| **Ngăn xếp (Stack)** | **LIFO** — Vào sau, ra trước (giống chồng đĩa / nút Undo) | Đỉnh `O(1)` | Đỉnh `O(1)` |
| **Hàng đợi (Queue)** | **FIFO** — Vào trước, ra trước (giống hàng đợi in ấn) | Đầu `O(1)` | Đầu/Cuối `O(1)` |

## 💻 Khối 2: Mảng 2 chiều Python & Nguyên tắc Kiểm thử
```python
# Mảng 2 chiều (2 hàng × 3 cột)
a = [
    [1, 4, 7],   # hàng 0
    [2, 5, 8],   # hàng 1
]
print(a[1][2])   # In ra 8 (hàng 1, cột 2)
```

- **Làm mịn dần (Top-down):** Phân rã bài toán lớn thành các mô-đun con độc lập → nhiều người làm song song, dễ bảo trì & tái sử dụng.
- **Kiểm thử (Testing):** Giúp **phát hiện lỗi và tăng độ tin cậy**, nhưng **KHÔNG chứng minh tuyệt đối** chương trình đúng với mọi dữ liệu. Bộ test tốt phải phủ **trường hợp biên** (mảng rỗng `[]`, đầu mảng, cuối mảng, không tìm thấy).

## 💡 Ví dụ minh họa
- **Ví dụ thiết kế bộ test (Test-suite) cho hàm tìm `x` trong mảng tăng dần `a`:**
  - `TC1: a = [], x = 5` *(mảng rỗng — biên dưới)* → trả về `-1`.
  - `TC2: a = [2, 5, 9], x = 2` *(ở đầu mảng)* → trả về `0`.
  - `TC3: a = [2, 5, 9], x = 9` *(ở cuối mảng)* → trả về `2`.
  - `TC4: a = [2, 5, 9], x = 7` *(không tồn tại)* → trả về `-1`.

## ⚡ Ghi nhớ trong 30 giây
1. **Stack = LIFO** (Vào sau ra trước) · **Queue = FIFO** (Vào trước ra trước).
2. **Mảng** truy cập `O(1)`; **Danh sách liên kết** truy cập `O(n)` nhưng chèn/xóa linh hoạt.
3. **Kiểm thử** chỉ phát hiện lỗi — **không chứng minh tính đúng tuyệt đối**.$MD$,
    15, 30, 3, true, false
  )
  ON CONFLICT (slug) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    title = EXCLUDED.title,
    summary = EXCLUDED.summary,
    content_md = EXCLUDED.content_md,
    estimated_minutes = EXCLUDED.estimated_minutes,
    xp_reward = EXCLUDED.xp_reward,
    order_index = EXCLUDED.order_index,
    is_published = EXCLUDED.is_published,
    is_key_lesson = EXCLUDED.is_key_lesson
  RETURNING id INTO v_lesson_id;

  -- [10-F] Bài 1. Biến, Kiểu dữ liệu, Toán tử và Cấu trúc rẽ nhánh trong Python
  INSERT INTO public.lessons (topic_id, title, slug, summary, content_md, estimated_minutes, xp_reward, order_index, is_published, is_key_lesson)
  VALUES (
    v_10f,
    'Bài 1. Biến, Kiểu dữ liệu, Toán tử và Cấu trúc rẽ nhánh trong Python',
    'bai-1-cau-truc-dieu-khien-list-ham-python',
    'Infographic nền tảng Python, bảng kiểu dữ liệu (int, float, str, bool), toán tử chia nguyên/chia dư và cấu trúc if – elif – else.',
    $MD$## 🎯 Mục tiêu bài học
- Nhận biết 4 kiểu dữ liệu cơ bản (**`int`, `float`, `str`, `bool`**) và chuyển đổi kiểu (`int()`, `float()`, `str()`).
- Phân biệt chuẩn các toán tử **`/`, `//`, `%`, `**`** và câu lệnh rẽ nhánh **`if – elif – else`**.

## 🗺️ Infographic Tổng hợp Lập trình Python cơ bản
![Infographic Tổng hợp cấu trúc điều khiển, vòng lặp range, chỉ số danh sách và hàm trong Python](/infographics/infographic-python-basics.jpg)

## 📊 Khối 1: Kiểu dữ liệu & Toán tử hay bị hỏi nhất
| Nhóm | Kí hiệu / Hàm | Ví dụ | Kết quả |
| :--- | :--- | :--- | :--- |
| **Kiểu dữ liệu** | `int`, `float`, `str`, `bool` | `type(5)`, `type(5.0)`, `type("5")` | `int`, `float`, `str` |
| **Chia thực** | `/` | `7 / 2` | `3.5` *(luôn trả về `float`)* |
| **Chia lấy nguyên** | `//` | `7 // 2` | `3` |
| **Chia lấy dư** | `%` | `7 % 2` | `1` *(kiểm tra chẵn: `n % 2 == 0`)* |
| **Lũy thừa** | `**` | `2 ** 3` | `8` |
| **Nhập / Xuất** | `input()`, `print()` | `x = int(input())` | `input()` **luôn trả về kiểu `str`** |

## 💻 Khối 2: Cấu trúc rẽ nhánh `if – elif – else`
```python
diem = float(input("Nhập điểm: "))
if diem >= 8.0:
    print("Giỏi")          # Khối lệnh thụt lề 4 dấu cách
elif diem >= 6.5:
    print("Khá")
else:
    print("Đạt / Cần cố gắng")
```

## 💡 Ví dụ minh họa
```python
a = 17
b = 5
print(a // b)   # 3  (phần nguyên)
print(a % b)    # 2  (phần dư)
print(a / b)    # 3.4 (chia thực → luôn kiểu float)
```

## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Quên ép kiểu sau `input()`:** `"12" + "34"` cho ra **`"1234"`** (nối xâu), muốn cộng số phải ép `int(input())`.
- **⚠️ Nhầm `=` (gán) với `==` (so sánh bằng):** Trong điều kiện `if` bắt buộc dùng `==`.

## ⚡ Ghi nhớ trong 30 giây
1. `input()` luôn trả về **`str`** · `/` luôn trả về **`float`**.
2. **`//`** = chia nguyên · **`%`** = chia dư · **`**`** = lũy thừa.
3. Python phân tách khối lệnh bằng **thụt lề (indentation)** sau dấu hai chấm **`:`**.$MD$,
    12, 25, 1, true, true
  )
  ON CONFLICT (slug) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    title = EXCLUDED.title,
    summary = EXCLUDED.summary,
    content_md = EXCLUDED.content_md,
    estimated_minutes = EXCLUDED.estimated_minutes,
    xp_reward = EXCLUDED.xp_reward,
    order_index = EXCLUDED.order_index,
    is_published = EXCLUDED.is_published,
    is_key_lesson = EXCLUDED.is_key_lesson
  RETURNING id INTO v_lesson_id;

  -- [10-F] Bài 2. Vòng lặp (for / while), Xâu kí tự và Danh sách (list) trong Python
  INSERT INTO public.lessons (topic_id, title, slug, summary, content_md, estimated_minutes, xp_reward, order_index, is_published, is_key_lesson)
  VALUES (
    v_10f,
    'Bài 2. Vòng lặp (for / while), Xâu kí tự và Danh sách (list) trong Python',
    'bai-2-vong-lap-xau-va-danh-sach-python',
    'Khối quy tắc range(start, stop, step), chỉ số dương/âm của list & str, phép cắt lát slicing và các phương thức hay gặp.',
    $MD$## 🎯 Mục tiêu bài học
- Lần vết chính xác vòng lặp **`for i in range(...)`** và **`while`**.
- Thao tác thành thạo trên **Danh sách (`list`)** và **Xâu kí tự (`str`)**: chỉ số, `len()`, `append()`, `split()`, cắt lát `[:]`.

## 📊 Khối 1: Bảng tra nhanh `range()`, `list` và `str`
| Cú pháp | Ý nghĩa & Kết quả |
| :--- | :--- |
| `range(5)` | `0, 1, 2, 3, 4` *(5 số, **không gồm số 5**)* |
| `range(2, 10, 3)` | `2, 5, 8` *(từ `start=2`, bước `+3`, dừng trước `10`)* |
| `a = [10, 20, 30, 40]` | `a[0] = 10` (đầu) · `a[-1] = 40` (cuối) · `len(a) = 4` |
| `a[1:3]` *(cắt lát)* | `[20, 30]` *(từ chỉ số `1` đến `3-1 = 2`)* |
| `a.append(50)` | Thêm `50` vào **cuối** danh sách `a` |
| `s.split()` | Tách xâu thành danh sách các từ theo dấu cách |

## 💻 Khối 2: Mẫu vòng lặp & duyệt danh sách hay thi
```python
ds = [5, 8, 7, 10, 6]
dem = 0
for x in ds:               # Duyệt trực tiếp từng phần tử
    if x >= 8:
        dem += 1
print("Số điểm giỏi:", dem)  # Kết quả: 2 (gồm 8 và 10)

# Tách từng chữ số bằng while
n, tong = 1234, 0
while n > 0:
    tong += n % 10         # Lấy chữ số cuối
    n //= 10               # Bỏ chữ số cuối
print(tong)                # Kết quả: 10
```

## 💡 Ví dụ minh họa
```python
s = "TinHoc12"
print(len(s))     # 8
print(s[0:3])     # "Tin" (chỉ số 0, 1, 2)
a = [2, 4, 6, 8]
a.append(10)
print(a[-1])      # 10 (phần tử cuối cùng)
```

## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Nhầm `range(1, 5)` chạy tới 5:** Sai! `range(a, b)` dừng ở **`b - 1`** (chỉ gồm `1, 2, 3, 4`).
- **⚠️ Xâu `str` là bất biến (immutable):** Không thể gán `s[0] = 'A'` (báo lỗi `TypeError`), trong khi `list` thì sửa được `a[0] = 9`.
- **⚠️ Gán `b = a` với danh sách:** `a` và `b` trỏ chung 1 vùng nhớ; muốn sao chép độc lập dùng `b = a[:]`.

## ⚡ Ghi nhớ trong 30 giây
1. Chỉ số Python bắt đầu từ **`0`**; chỉ số cuối là **`-1`** hoặc **`len(a) - 1`**.
2. `range(a, b)` và cắt lát `a[i:j]` đều **không lấy cận phải**.
3. Biết trước số lần lặp dùng **`for`**; chưa biết trước dùng **`while`**.$MD$,
    15, 30, 2, true, true
  )
  ON CONFLICT (slug) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    title = EXCLUDED.title,
    summary = EXCLUDED.summary,
    content_md = EXCLUDED.content_md,
    estimated_minutes = EXCLUDED.estimated_minutes,
    xp_reward = EXCLUDED.xp_reward,
    order_index = EXCLUDED.order_index,
    is_published = EXCLUDED.is_published,
    is_key_lesson = EXCLUDED.is_key_lesson
  RETURNING id INTO v_lesson_id;

  IF NOT EXISTS (SELECT 1 FROM public.questions WHERE lesson_id = v_lesson_id AND is_lesson_check = true) THEN
    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_10f, v_lesson_id, 'mcq', 'biet', 'common',
      $QMD$Vòng lặp `for i in range(1, 6, 2):` sẽ cho biến `i` lần lượt nhận các giá trị nào?$QMD$,
      '[{"key":"A","text":"1, 3, 5"},{"key":"B","text":"1, 2, 3, 4, 5"},{"key":"C","text":"1, 3, 5, 6"},{"key":"D","text":"2, 4, 6"}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"A"}'::jsonb, $EXP$Bắt đầu từ `1`, bước nhảy `+2`, dừng trước `6` → nhận các giá trị `1, 3, 5`.$EXP$);

    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_10f, v_lesson_id, 'mcq', 'hieu', 'common',
      $QMD$Cho danh sách `a = [10, 20, 30, 40, 50]`. Kết quả của biểu thức `a[1:4]` là:$QMD$,
      '[{"key":"A","text":"[20, 30, 40]"},{"key":"B","text":"[10, 20, 30, 40]"},{"key":"C","text":"[20, 30, 40, 50]"},{"key":"D","text":"[10, 40]"}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"A"}'::jsonb, $EXP$Cắt lát `a[1:4]` lấy các phần tử ở chỉ số `1, 2, 3` (không lấy chỉ số `4`), tức `[20, 30, 40]`.$EXP$);

    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_10f, v_lesson_id, 'true_false_group', 'hieu', 'common',
      $QMD$Cho danh sách `a = [3, 6, 9]` và xâu `s = "THPT"` trong Python:$QMD$,
      '[{"key":"a","text":"Giá trị của a[-1] là 9 và len(s) là 4."},{"key":"b","text":"Sau lệnh a.append(12), danh sách a trở thành [3, 6, 9, 12]."},{"key":"c","text":"Lệnh s[0] = \"A\" sẽ đổi xâu s thành \"AHPT\" mà không báo lỗi."},{"key":"d","text":"Để sao chép danh sách a sang b độc lập nhau, có thể viết b = a[:]."}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"a":true,"b":true,"c":false,"d":true}'::jsonb, $EXP$- **a, b, d) Đúng.**
- **c) Sai:** Xâu kí tự (`str`) trong Python là bất biến (immutable), không thể gán trực tiếp phần tử `s[0]`.$EXP$);

  END IF;

  -- [10-F] Bài 3. Hàm (def), Tham số, Giá trị trả về và Phạm vi biến trong Python
  INSERT INTO public.lessons (topic_id, title, slug, summary, content_md, estimated_minutes, xp_reward, order_index, is_published, is_key_lesson)
  VALUES (
    v_10f,
    'Bài 3. Hàm (def), Tham số, Giá trị trả về và Phạm vi biến trong Python',
    'bai-3-ham-def-va-pham-vi-bien-python',
    'Cấu trúc hàm def, phân biệt tham số hình thức – đối số thực, return vs print và biến cục bộ vs biến toàn cục (global).',
    $MD$## 🎯 Mục tiêu bài học
- Khai báo và gọi đúng hàm bằng từ khóa **`def`**, phân biệt **tham số** với **đối số**.
- Phân biệt rõ hàm có **`return`** với lệnh **`print()`**, và **biến cục bộ** với **biến toàn cục**.

## 💻 Khối 1: Cấu trúc Hàm & Phạm vi biến trong Python
```python
x = 10                          # Biến TOÀN CỤC (global) — dùng được trong cả chương trình

def tinh_tong(a, b=5):          # a, b là tham số (b có giá trị mặc định là 5)
    kq = a + b                  # kq là biến CỤC BỘ (local) — chỉ tồn tại bên trong hàm
    return kq                   # Trả kết quả về nơi gọi và KẾT THÚC HÀM NGAY

print(tinh_tong(3, 4))          # Truyền đủ 2 đối số → 7
print(tinh_tong(3))             # Dùng b mặc định = 5 → 8
```

## 📊 Khối 2: Bảng đối chiếu hay ra đề
| Cặp khái niệm | Điểm khác biệt cốt lõi |
| :--- | :--- |
| **`return` vs `print()`** | `return` trả giá trị để gán vào biến/tính tiếp và **dừng hàm**; `print()` chỉ in ra màn hình (hàm không có `return` trả về `None`) |
| **Biến cục bộ vs Toàn cục** | Biến tạo **bên trong hàm** chỉ dùng được trong hàm; muốn **sửa** biến toàn cục bên trong hàm phải khai báo **`global ten_bien`** |
| **Tham số vs Đối số** | **Tham số** khai báo trong `def f(a, b)`; **Đối số** là giá trị truyền vào khi gọi `f(3, 4)` |

## 💡 Ví dụ minh họa
```python
def tinh_tb(a, b):
    return (a + b) / 2

tb = tinh_tb(8, 9)   # tb = 8.5 (nhận được giá trị nhờ return)
print("Điểm TB:", tb)
```

## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Gọi `kq = ham_chi_co_print()`:** Hàm chỉ có `print()` mà không có `return` sẽ trả về **`None`**.
- **⚠️ Gán `x = 20` trong hàm mà không khai báo `global x`:** Python tạo một **biến cục bộ mới** tên `x`, biến toàn cục `x` bên ngoài **không thay đổi**.

## ⚡ Ghi nhớ trong 30 giây
1. Khai báo hàm bằng **`def ten_ham(tham_so):`**, trả giá trị bằng **`return`**.
2. Hàm không có `return` trả về **`None`**.
3. Muốn thay đổi biến toàn cục bên trong hàm cần khai báo **`global`**.$MD$,
    12, 25, 3, true, false
  )
  ON CONFLICT (slug) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    title = EXCLUDED.title,
    summary = EXCLUDED.summary,
    content_md = EXCLUDED.content_md,
    estimated_minutes = EXCLUDED.estimated_minutes,
    xp_reward = EXCLUDED.xp_reward,
    order_index = EXCLUDED.order_index,
    is_published = EXCLUDED.is_published,
    is_key_lesson = EXCLUDED.is_key_lesson
  RETURNING id INTO v_lesson_id;

  IF NOT EXISTS (SELECT 1 FROM public.questions WHERE lesson_id = v_lesson_id AND is_lesson_check = true) THEN
    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_10f, v_lesson_id, 'mcq', 'biet', 'common',
      $QMD$Trong Python, từ khóa nào dùng để khai báo một **hàm tự định nghĩa**?$QMD$,
      '[{"key":"A","text":"def"},{"key":"B","text":"func"},{"key":"C","text":"function"},{"key":"D","text":"define"}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"A"}'::jsonb, $EXP$Python sử dụng từ khóa `def` (viết tắt của define) để định nghĩa hàm.$EXP$);

    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_10f, v_lesson_id, 'mcq', 'hieu', 'common',
      $QMD$Cho đoạn chương trình Python:
```python
x = 5
def doi():
    x = 20
doi()
print(x)
```
Kết quả in ra màn hình là:$QMD$,
      '[{"key":"A","text":"5"},{"key":"B","text":"20"},{"key":"C","text":"25"},{"key":"D","text":"None"}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"A"}'::jsonb, $EXP$Bên trong `doi()` không khai báo `global x`, nên `x = 20` là biến cục bộ riêng; biến toàn cục `x` bên ngoài vẫn giữ nguyên giá trị `5`.$EXP$);

    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_10f, v_lesson_id, 'true_false_group', 'hieu', 'common',
      $QMD$Xét các phát biểu về hàm trong Python:$QMD$,
      '[{"key":"a","text":"Lệnh return vừa trả giá trị về nơi gọi vừa kết thúc việc thực thi hàm ngay lập tức."},{"key":"b","text":"Một hàm không có câu lệnh return sẽ mặc định trả về giá trị None."},{"key":"c","text":"Biến cục bộ khai báo bên trong hàm có thể truy cập trực tiếp ở ngoài thân hàm."},{"key":"d","text":"Muốn thay đổi giá trị biến toàn cục bên trong thân hàm, ta cần dùng từ khóa global."}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"a":true,"b":true,"c":false,"d":true}'::jsonb, $EXP$- **a, b, d) Đúng.**
- **c) Sai:** Biến cục bộ chỉ có phạm vi hoạt động bên trong thân hàm chứa nó.$EXP$);

  END IF;

END $$;

-- ============================================================================
-- 0013_provincial_exam_question_bank.sql
-- Ngân hàng 305 câu hỏi trắc nghiệm & Đúng/Sai thực tế trích từ đề thi thử
-- các Sở GD&ĐT (Hà Nội, Hà Tĩnh, Đà Nẵng, Bắc Ninh, Bắc Giang, Ninh Bình,
-- Nghệ An, An Giang, Vũng Tàu, Chuyên Hạ Long, Khánh Hòa, Bình Thuận, Quảng Nam,
-- Phú Yên, Huế, Hậu Giang, Nam Định, Lâm Đồng, Bến Tre, Vĩnh Long...) và tài liệu
-- hướng dẫn ôn thi TN THPT môn Tin học (GDPT 2018), phân loại đủ >= 25 câu cho
-- TẤT CẢ 11 chủ đề. Dùng UUID xác định (idempotent — chạy lại nhiều lần an toàn).
-- ============================================================================

DO $$
DECLARE
  v_12a      uuid;
  v_12b      uuid;
  v_12d      uuid;
  v_12f      uuid;
  v_12g      uuid;
  v_12f_ict  uuid;
  v_12f_cs   uuid;
  v_11f      uuid;
  v_11f_ict  uuid;
  v_11f_cs   uuid;
  v_10f      uuid;
BEGIN
  SELECT id INTO v_12a      FROM public.topics WHERE code IN ('12-A', 'A') LIMIT 1;
  SELECT id INTO v_12b      FROM public.topics WHERE code IN ('12-B', 'B') LIMIT 1;
  SELECT id INTO v_12d      FROM public.topics WHERE code IN ('12-D', 'D') LIMIT 1;
  SELECT id INTO v_12f      FROM public.topics WHERE code IN ('12-F', 'F') LIMIT 1;
  SELECT id INTO v_12g      FROM public.topics WHERE code IN ('12-G', 'G') LIMIT 1;
  SELECT id INTO v_12f_ict  FROM public.topics WHERE code IN ('12-F-ICT', 'ICT-2') LIMIT 1;
  SELECT id INTO v_12f_cs   FROM public.topics WHERE code IN ('12-F-CS', 'CS-1') LIMIT 1;
  SELECT id INTO v_11f      FROM public.topics WHERE code IN ('11-F', 'CSDL') LIMIT 1;
  SELECT id INTO v_11f_ict  FROM public.topics WHERE code IN ('11-F-ICT', 'ICT-1') LIMIT 1;
  SELECT id INTO v_11f_cs   FROM public.topics WHERE code IN ('11-F-CS', 'CS-2') LIMIT 1;
  SELECT id INTO v_10f      FROM public.topics WHERE code IN ('10-F', 'LT') LIMIT 1;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '4b490981-0868-46b0-af4e-bdf6c3bd11dd'::uuid, v_12a, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – THPT Chuyên Hạ Long

MYCIN là hệ chuyên gia trong lĩnh vực nào?$QMD$,
    '[{"key":"A","text":"Y tế."},{"key":"B","text":"Giáo dục."},{"key":"C","text":"Kinh doanh."},{"key":"D","text":"Nghiên cứu khoa học."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('4b490981-0868-46b0-af4e-bdf6c3bd11dd'::uuid, '{"answer":"A"}'::jsonb, $EXP$Đáp án đúng là **A**: Y tế. *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – THPT Chuyên Hạ Long)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '2cc3afe1-ec4b-492b-af3c-879c60ab3fc7'::uuid, v_12a, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Hậu Giang

Mô tả sau đây nêu đúng về trí tuệ nhân tạo là?$QMD$,
    '[{"key":"A","text":"Khả năng của máy tính có thể làm những công việc mang tính trí tuệ con người."},{"key":"B","text":"Khả năng tư duy, suy luận logic, phân tích giải quyết vấn đề."},{"key":"C","text":"Khả năng của máy tính biết học hỏi và rút kinh nghiêm."},{"key":"D","text":"Khả năng biết kiểm soát và điều chỉnh cảm xúc của bản thân."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('2cc3afe1-ec4b-492b-af3c-879c60ab3fc7'::uuid, '{"answer":"A"}'::jsonb, $EXP$Đáp án đúng là **A**: Khả năng của máy tính có thể làm những công việc mang tính trí tuệ con người. *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Hậu Giang)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '86507e63-015c-4160-af3c-d072d620a358'::uuid, v_12a, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Bắc Giang

Phương án nào sau đây không là ứng dụng của AI?$QMD$,
    '[{"key":"A","text":"Bixby của Samsung."},{"key":"B","text":"Google Assistant của Google."},{"key":"C","text":"Onedrive của Microsoft."},{"key":"D","text":"Siri của Apple."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('86507e63-015c-4160-af3c-d072d620a358'::uuid, '{"answer":"C"}'::jsonb, $EXP$Đáp án đúng là **C**: Onedrive của Microsoft. *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Bắc Giang)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'ad39c33e-8f33-487a-a9d9-d37aff840f21'::uuid, v_12a, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Quảng Bình

Điều gì mô tả đúng nhất về trí tuệ nhân tạo (AI)?$QMD$,
    '[{"key":"A","text":"Thiết bị điều khiển từ xa."},{"key":"B","text":"Một chương trình duyệt web tự động."},{"key":"C","text":"Hệ thống giúp máy móc xử lý thông tin như con người."},{"key":"D","text":"Mạng máy tính tốc độ cao."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('ad39c33e-8f33-487a-a9d9-d37aff840f21'::uuid, '{"answer":"C"}'::jsonb, $EXP$Đáp án đúng là **C**: Hệ thống giúp máy móc xử lý thông tin như con người. *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Quảng Bình)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '03c70bbd-d82c-4e9e-a31c-44fa75a5c57c'::uuid, v_12a, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Lào Cai

Nguồn dữ liệu học nào sau đây nên được sử dụng cho AI?$QMD$,
    '[{"key":"A","text":"Mọi nguồn dữ liệu được xác thực tính đúng."},{"key":"B","text":"Mọi nguồn dữ liệu có sẵn trên mạng máy tính."},{"key":"C","text":"Mọi nguồn dữ liệu do người dùng cung cấp."},{"key":"D","text":"Mọi nguồn dữ liệu được những AI khác sử dụng."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('03c70bbd-d82c-4e9e-a31c-44fa75a5c57c'::uuid, '{"answer":"A"}'::jsonb, $EXP$Đáp án đúng là **A**: Mọi nguồn dữ liệu được xác thực tính đúng. *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Lào Cai)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'a4a6900d-dfdd-4cc1-a345-df366e59b01d'::uuid, v_12a, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT An Giang

Khả năng nào sau đây là đặc trưng của trí tuệ nhân tạo?$QMD$,
    '[{"key":"A","text":"Diễn đạt cảm xúc."},{"key":"B","text":"Cảm thụ văn học."},{"key":"C","text":"Được con người đào tạo."},{"key":"D","text":"Sáng tạo như con người."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('a4a6900d-dfdd-4cc1-a345-df366e59b01d'::uuid, '{"answer":"C"}'::jsonb, $EXP$Đáp án đúng là **C**: Được con người đào tạo. *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT An Giang)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'c07f7aaf-6af3-4796-a84c-41195de22ee8'::uuid, v_12a, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Đà Nẵng

Hệ thống AI nào sau đây thuộc lĩnh vực thị giác máy tính?$QMD$,
    '[{"key":"A","text":"Hệ thống nhận diện giọng nói và chuyển thành văn bản."},{"key":"B","text":"Hệ thống nhận diện khuôn mặt để mở khóa điện thoại."},{"key":"C","text":"Hệ thống nhận diện vân tay để mở khóa thiết bị thông minh."},{"key":"D","text":"Hệ thống nhận diện mô tả văn bản để tạo hình ảnh."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('c07f7aaf-6af3-4796-a84c-41195de22ee8'::uuid, '{"answer":"B"}'::jsonb, $EXP$Đáp án đúng là **B**: Hệ thống nhận diện khuôn mặt để mở khóa điện thoại. *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Đà Nẵng)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '64cf4690-e363-4b51-a3f8-ce7dcce461eb'::uuid, v_12a, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Bình Phước

Hành động nào dưới đây thể hiện khả năng suy luận của AI?$QMD$,
    '[{"key":"A","text":"Dự đoán kết quả các sự kiện trong tương lai."},{"key":"B","text":"Nhận diện các đối tượng trong không gian."},{"key":"C","text":"Áp dụng logic và tri thức để đưa ra quyết định."},{"key":"D","text":"Tạo ra các hình ảnh và video sinh động."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('64cf4690-e363-4b51-a3f8-ce7dcce461eb'::uuid, '{"answer":"C"}'::jsonb, $EXP$Đáp án đúng là **C**: Áp dụng logic và tri thức để đưa ra quyết định. *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Bình Phước)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '875db222-5436-4fd4-a441-0fdaba419d84'::uuid, v_12a, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Lâm Đồng

Phương án nào sau đây là hạn chế của Trí tuệ nhân tạo hẹp?$QMD$,
    '[{"key":"A","text":"Cảm nhận cảm xúc."},{"key":"B","text":"Học và tích luỹ tri thức."},{"key":"C","text":"Giải quyết vấn đề."},{"key":"D","text":"Hiểu ngôn ngữ tự nhiên."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('875db222-5436-4fd4-a441-0fdaba419d84'::uuid, '{"answer":"A"}'::jsonb, $EXP$Đáp án đúng là **A**: Cảm nhận cảm xúc. *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Lâm Đồng)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '95a9a37b-e948-496f-ae0a-c8319d986beb'::uuid, v_12a, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Bắc Ninh

Trí tuệ nhân tạo hỗ trợ chẩn đoán bệnh bằng cách nào sau đây?$QMD$,
    '[{"key":"A","text":"Nhận diện giọng nói của bác sĩ trưởng khoa."},{"key":"B","text":"Nhận diện các bệnh lý qua hình ảnh y khoa."},{"key":"C","text":"Phân tích giọng nói của bệnh nhân."},{"key":"D","text":"Quản lý hoạt động thể dục của bệnh nhân."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('95a9a37b-e948-496f-ae0a-c8319d986beb'::uuid, '{"answer":"B"}'::jsonb, $EXP$Đáp án đúng là **B**: Nhận diện các bệnh lý qua hình ảnh y khoa. *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Bắc Ninh)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '06e25c88-d92d-4c8b-afa8-6a8f11dab5c3'::uuid, v_12a, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Trà Vinh

Phương án nào sau đây phát biểu đúng về kĩ sư trí tuệ nhân tạo?$QMD$,
    '[{"key":"A","text":"Kỹ sư trí tuệ nhân tạo là người chỉ phụ trách việc triển khai sản phẩm AI mà không tham gia vào việc xây dựng mô hình."},{"key":"B","text":"Kỹ sư trí tuệ nhân tạo là người đảm nhận vai trò kiểm thử chức năng phần mềm như một kỹ sư kiểm thử độc lập."},{"key":"C","text":"Kĩ sư trí tuệ nhân tạo là người xây dựng mô hình AI, giúp người quản lí sản phẩm hiểu được kết quả; quản lí quy trình phát triển AI."},{"key":"D","text":"Kỹ sư trí tuệ nhân tạo là người chủ yếu viết mã chương trình đơn giản cho phần mềm máy tính thông thường."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('06e25c88-d92d-4c8b-afa8-6a8f11dab5c3'::uuid, '{"answer":"C"}'::jsonb, $EXP$Đáp án đúng là **C**: Kĩ sư trí tuệ nhân tạo là người xây dựng mô hình AI, giúp người quản lí sản phẩm hiểu được kết quả; quản lí quy trình phát triển AI. *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Trà Vinh)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '92977a34-5733-4336-a994-a2e0417d5664'::uuid, v_12a, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Khánh Hòa

ChatGPT là một trong những ứng dụng thể hiện khả năng nào của AI?$QMD$,
    '[{"key":"A","text":"Nhận thức được môi trường xung quanh."},{"key":"B","text":"Có tri thức và suy luận logic."},{"key":"C","text":"Nhận dạng khuôn mặt và giọng nói của người dùng."},{"key":"D","text":"Có thể tự hành động một cách hợp lý."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('92977a34-5733-4336-a994-a2e0417d5664'::uuid, '{"answer":"B"}'::jsonb, $EXP$Đáp án đúng là **B**: Có tri thức và suy luận logic. *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Khánh Hòa)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '9ec497eb-a476-4825-a008-ece016368072'::uuid, v_12a, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Nghệ An

Ứng dụng nào sau đây nói về ứng dụng của AI trong chăm sóc sức khỏe?$QMD$,
    '[{"key":"A","text":"Tạo ra thuốc mới."},{"key":"B","text":"Phân tích dữ liệu bệnh nhân để dự đoán bệnh."},{"key":"C","text":"Thay thế bác sĩ."},{"key":"D","text":"Lập phác đồ điều trị."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('9ec497eb-a476-4825-a008-ece016368072'::uuid, '{"answer":"B"}'::jsonb, $EXP$Đáp án đúng là **B**: Phân tích dữ liệu bệnh nhân để dự đoán bệnh. *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Nghệ An)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '44b22611-1980-4559-ae08-7a53a30e7308'::uuid, v_12a, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Nam Định

Khả năng nào sau đây KHÔNG phải là đặc trưng của trí tuệ nhân tạo (AI)?$QMD$,
    '[{"key":"A","text":"Khả năng bay."},{"key":"B","text":"Khả năng hiểu ngôn ngữ"},{"key":"C","text":"Khả năng nhận thức."},{"key":"D","text":"Khả năng học."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('44b22611-1980-4559-ae08-7a53a30e7308'::uuid, '{"answer":"A"}'::jsonb, $EXP$Đáp án đúng là **A**: Khả năng bay. *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Nam Định)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '85785296-0067-455e-aad4-e2a2d3ffa5c8'::uuid, v_12a, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Quảng Ninh

AI có thể được sử dụng để giải quyết vấn đề nào sau đây trong nông nghiệp?$QMD$,
    '[{"key":"A","text":"Tối ưu hóa lượng nước và phân bón."},{"key":"B","text":"Loại bỏ vai trò nông dân."},{"key":"C","text":"Dự đoán 100% sản lượng cây trồng."},{"key":"D","text":"Không hỗ trợ cho nông nghiệp."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('85785296-0067-455e-aad4-e2a2d3ffa5c8'::uuid, '{"answer":"A"}'::jsonb, $EXP$Đáp án đúng là **A**: Tối ưu hóa lượng nước và phân bón. *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Quảng Ninh)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'eebafffd-c604-42dc-aa11-215aa69f8e1c'::uuid, v_12a, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Phú Yên

Phương án nào sau đây là ứng dụng của AI trong lĩnh vực giao thông vận tải?$QMD$,
    '[{"key":"A","text":"Phân tích dữ liệu khoa học."},{"key":"B","text":"Tối ưu hoá quá trình sản xuất."},{"key":"C","text":"Điều khiển xe ô tô tự lái."},{"key":"D","text":"Chẩn đoán bệnh."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('eebafffd-c604-42dc-aa11-215aa69f8e1c'::uuid, '{"answer":"C"}'::jsonb, $EXP$Đáp án đúng là **C**: Điều khiển xe ô tô tự lái. *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Phú Yên)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '3ec6fbe6-9237-46a1-a33e-16243165e26e'::uuid, v_12a, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Thừa Thiên Huế

Xe tự lái là ứng dụng của Trí tuệ nhân tạo (AI) trong lĩnh vực nào sau đây?$QMD$,
    '[{"key":"A","text":"Trò chơi và giải trí."},{"key":"B","text":"Quản lý thông tin."},{"key":"C","text":"Robot tự động."},{"key":"D","text":"Thị giác máy tính và học máy."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('3ec6fbe6-9237-46a1-a33e-16243165e26e'::uuid, '{"answer":"D"}'::jsonb, $EXP$Đáp án đúng là **D**: Thị giác máy tính và học máy. *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Thừa Thiên Huế)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '15e4e36e-052c-47aa-a969-7f9b53a9addf'::uuid, v_12a, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Sơn La

Hệ thống AI nào sau đây được ứng dụng để chẩn đoán bệnh, lập phác đồ điều trị?$QMD$,
    '[{"key":"A","text":"OCR."},{"key":"B","text":"Infervision."},{"key":"C","text":"BlenderBot."},{"key":"D","text":"DeepMind."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('15e4e36e-052c-47aa-a969-7f9b53a9addf'::uuid, '{"answer":"D"}'::jsonb, $EXP$Đáp án đúng là **D**: DeepMind. *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Sơn La)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '401fc79a-f88c-413f-a3af-233c41114af3'::uuid, v_12a, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Quảng Nam

Phương án nào dưới đây được tích hợp trí tuệ nhân tạo trong lĩnh vực giao thông?$QMD$,
    '[{"key":"A","text":"Chuông báo cháy."},{"key":"B","text":"Điều khiển xe tự hành."},{"key":"C","text":"Máy quét mã vạch."},{"key":"D","text":"Điện thoại cảm ứng."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('401fc79a-f88c-413f-a3af-233c41114af3'::uuid, '{"answer":"B"}'::jsonb, $EXP$Đáp án đúng là **B**: Điều khiển xe tự hành. *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Quảng Nam)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'e03a4118-54d6-4fc7-a46c-b767059a06f2'::uuid, v_12a, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Bình Thuận

(12A, Chung, D1, NLc, Biết) Phương án nào sau đây thể hiện ứng dụng của AI trong lĩnh vực giao thông vận tải?$QMD$,
    '[{"key":"A","text":"Xe ô tô tự lái."},{"key":"B","text":"Xe ô tô điện."},{"key":"C","text":"Xe lăn chạy điện."},{"key":"D","text":"Xe máy siêu tiết kiệm xăng."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('e03a4118-54d6-4fc7-a46c-b767059a06f2'::uuid, '{"answer":"A"}'::jsonb, $EXP$Đáp án đúng là **A**: Xe ô tô tự lái. *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Bình Thuận)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'd75deebe-294e-4ad1-af03-193f1c47f43a'::uuid, v_12a, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Bến Tre

Trong số các lĩnh vực dưới đây, lĩnh vực nào ít chịu ảnh hưởng mạnh mẽ từ sự phát triển của trí tuệ nhân tạo (AI)?$QMD$,
    '[{"key":"A","text":"Xây dựng nhà, đường, cầu."},{"key":"B","text":"Điều khiển tự động."},{"key":"C","text":"Tài chính ngân hàng."},{"key":"D","text":"Sản xuất thiết bị tiện ích thông minh."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('d75deebe-294e-4ad1-af03-193f1c47f43a'::uuid, '{"answer":"A"}'::jsonb, $EXP$Đáp án đúng là **A**: Xây dựng nhà, đường, cầu. *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Bến Tre)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'c6d4abd5-69ae-4298-aca1-35dca49be6c5'::uuid, v_12a, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Hà Nội

Phương án nào sau đây mô tả đúng sự thay đổi của lĩnh vực giao thông vận tải dựa trên thành tựu của AI ở Việt Nam hiện nay?$QMD$,
    '[{"key":"A","text":"AI giúp con người lái xe an toàn hơn bằng cách cung cấp thông tin giao thông theo thời gian thực."},{"key":"B","text":"AI thay thế hoàn toàn con người trong việc lái xe, loại bỏ mọi tai nạn giao thông."},{"key":"C","text":"AI chỉ được sử dụng trong các hệ thống giao thông công cộng, không ảnh hưởng đến phương tiện cá nhân."},{"key":"D","text":"AI không có vai trò quan trọng trong giao thông vì con người vẫn là yếu tố quyết định chính. Câu 17. Phát biểu nào sau đây nêu đúng về Trí tuệ nhân tạo (AI)?"}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('c6d4abd5-69ae-4298-aca1-35dca49be6c5'::uuid, '{"answer":"A"}'::jsonb, $EXP$Đáp án đúng là **A**: AI giúp con người lái xe an toàn hơn bằng cách cung cấp thông tin giao thông theo thời gian thực. *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Hà Nội)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '1251c56e-a0ae-4633-a868-97073f174977'::uuid, v_12a, NULL, 'mcq', 'hieu', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề tham khảo TN THPT 2025 (Mã 0529)

Cách ứng xử nào sau đây phù hợp đối với kết quả được tạo ra bởi Trí tuệ nhân tạo?$QMD$,
    '[{"key":"A","text":"Chia sẻ ra cộng đồng mà không cần kiểm chứng."},{"key":"B","text":"Tin tưởng hoàn toàn vào tính chính xác và khách quan."},{"key":"C","text":"Xem xét một cách thận trọng và có trách nhiệm."},{"key":"D","text":"Giữ nguyên để làm sản phẩm học tập và nghiên cứu."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('1251c56e-a0ae-4633-a868-97073f174977'::uuid, '{"answer":"C"}'::jsonb, $EXP$Đáp án đúng là **C**: Xem xét một cách thận trọng và có trách nhiệm. *(theo đáp án gốc từ Đề tham khảo TN THPT 2025 (Mã 0529))*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'bacb46e4-fa65-4069-a056-4a5e0ff99531'::uuid, v_12a, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Tuyển tập các Sở (Đề 10)

Khả năng nào của trí tuệ nhân tạo (AI) cho phép máy tính tự điều chỉnh hành vi dựa trên dữ liệu mới?$QMD$,
    '[{"key":"A","text":"Khả năng suy luận."},{"key":"B","text":"Khả năng học."},{"key":"C","text":"Khả năng nhận thức."},{"key":"D","text":"Khả năng giải quyết vấn đề."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('bacb46e4-fa65-4069-a056-4a5e0ff99531'::uuid, '{"answer":"D"}'::jsonb, $EXP$Đáp án đúng là **D**: Khả năng giải quyết vấn đề. *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Tuyển tập các Sở (Đề 10))*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'c91c80f1-41e4-4063-a6ac-0ef2cef8f44f'::uuid, v_12a, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – THPT Chuyên Hạ Long

Trường hợp nào sau đây không phải là ứng dụng của AI trong y tế?$QMD$,
    '[{"key":"A","text":"Theo dõi sức khỏe bệnh nhân qua thiết bị đeo thông minh."},{"key":"B","text":"Chẩn đoán bệnh dựa trên ảnh y khoa."},{"key":"C","text":"Hỗ trợ bác sĩ trong phẫu thuật bằng robot."},{"key":"D","text":"Lưu trữ hồ sơ bệnh án trên đám mây."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('c91c80f1-41e4-4063-a6ac-0ef2cef8f44f'::uuid, '{"answer":"D"}'::jsonb, $EXP$Đáp án đúng là **D**: Lưu trữ hồ sơ bệnh án trên đám mây. *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – THPT Chuyên Hạ Long)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'ed842a8a-91fd-4db3-a877-7eee63713ebd'::uuid, v_12a, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Bắc Giang

Phương án nào sau đây mô tả đúng về mục tiêu phát triển ứng dụng AI?$QMD$,
    '[{"key":"A","text":"Giúp máy tính có được các đặc trưng trí tuệ như học, suy luận, nhận thức."},{"key":"B","text":"Tăng tốc độ xử lý của máy tính."},{"key":"C","text":"Hạn chế sự can thiệp của con người vào máy tính."},{"key":"D","text":"Làm máy tính có khả năng kết nối mạng tốt hơn."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('ed842a8a-91fd-4db3-a877-7eee63713ebd'::uuid, '{"answer":"A"}'::jsonb, $EXP$Đáp án đúng là **A**: Giúp máy tính có được các đặc trưng trí tuệ như học, suy luận, nhận thức. *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Bắc Giang)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '9df6e6d5-beda-4ba2-a28a-d57c7ff63064'::uuid, v_12b, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Hậu Giang

Phát biểu nào dưới đây đúng?$QMD$,
    '[{"key":"A","text":"Cáp quang dữ liệu được truyền bằng dòng điện."},{"key":"B","text":"Cáp xoắn tín hiệu được truyền bằng ánh sáng."},{"key":"C","text":"Cáp xoắn được dùng trong mạng LAN, Cáp quang tín được truyền bằng ánh sáng."},{"key":"D","text":"Cáp xoắn có lõi bằng sợi thủy tinh, Cáp quang có lõi bằng kim loại."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('9df6e6d5-beda-4ba2-a28a-d57c7ff63064'::uuid, '{"answer":"C"}'::jsonb, $EXP$Đáp án đúng là **C**: Cáp xoắn được dùng trong mạng LAN, Cáp quang tín được truyền bằng ánh sáng. *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Hậu Giang)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '9639151c-1a32-4bf7-acd6-fcd5f90d7f61'::uuid, v_12b, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – THPT Chuyên Hạ Long

WLAN là loại mạng nào sau đây?$QMD$,
    '[{"key":"A","text":"Mạng không dây trong một phạm vi hẹp như tòa nhà."},{"key":"B","text":"Mạng cáp đồng không dây."},{"key":"C","text":"Mạng cục bộ sử dụng sóng Bluetooth trong một phạm vi nhỏ như tòa nhà."},{"key":"D","text":"Mạng diện rộng có dây trong một phạm vi nhỏ như tòa nhà."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('9639151c-1a32-4bf7-acd6-fcd5f90d7f61'::uuid, '{"answer":"A"}'::jsonb, $EXP$Đáp án đúng là **A**: Mạng không dây trong một phạm vi hẹp như tòa nhà. *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – THPT Chuyên Hạ Long)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'e1dee731-17a3-45d2-ad03-0013b62e4dae'::uuid, v_12b, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Lào Cai

Chức năng chính của modem là gì?$QMD$,
    '[{"key":"A","text":"Kết nối các thiết bị trong mạng LAN"},{"key":"B","text":"Chuyển đổi tín hiệu analog từ đường dây điện thoại sang tín hiệu kỹ thuật số để truy cập internet"},{"key":"C","text":"Cung cấp bảo mật mạng"},{"key":"D","text":"Định tuyến lưu lượng truy cập giữa các mạng khác nhau"}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('e1dee731-17a3-45d2-ad03-0013b62e4dae'::uuid, '{"answer":"B"}'::jsonb, $EXP$Đáp án đúng là **B**: Chuyển đổi tín hiệu analog từ đường dây điện thoại sang tín hiệu kỹ thuật số để truy cập internet *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Lào Cai)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '1c86dcdf-ee5c-4b77-a710-4b4ca35e685b'::uuid, v_12b, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Bắc Giang

Chức năng của giao thức IP là gì?$QMD$,
    '[{"key":"A","text":"Đảm bảo truyền tải dữ liệu đúng thứ tự trong mạng."},{"key":"B","text":"Định danh và định tuyến các gói dữ liệu trong mạng."},{"key":"C","text":"Quản lý truyền dữ liệu theo từng ứng dụng trong mạng."},{"key":"D","text":"Truyền tải và trao đổi thông tin giữa máy chủ web và trình duyệt web."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('1c86dcdf-ee5c-4b77-a710-4b4ca35e685b'::uuid, '{"answer":"B"}'::jsonb, $EXP$Đáp án đúng là **B**: Định danh và định tuyến các gói dữ liệu trong mạng. *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Bắc Giang)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '5f99e610-cb87-4af1-aaa5-3363ecc9289d'::uuid, v_12b, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Quảng Ninh

Địa chỉ MAC nào sau đây không hợp lệ?$QMD$,
    '[{"key":"A","text":"AA:BB:CC:DD:EE :FF"},{"key":"B","text":"00:1G:2H:3I:4J:5K"},{"key":"C","text":"00:1A:2B:3C:4D:5E"},{"key":"D","text":"01:23:45:67:89:AB PHẢN II. Thí sinh trả lời 4 câu hỏi. Trong mỗi ý a), b), c), d) ở mỗi câu, thí sinh chọn đúng hoặc sai."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('5f99e610-cb87-4af1-aaa5-3363ecc9289d'::uuid, '{"answer":"B"}'::jsonb, $EXP$Đáp án đúng là **B**: 00:1G:2H:3I:4J:5K *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Quảng Ninh)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '91f3b73d-cd54-4d00-a961-cae1081e9d07'::uuid, v_12b, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Sơn La

Trong mạng máy tính, địa chỉ IP là một$QMD$,
    '[{"key":"A","text":"thiết bị mạng."},{"key":"B","text":"số duy nhất gán cho mỗi thiết bị trong mạng."},{"key":"C","text":"loại giao thức truyền tải dữ liệu."},{"key":"D","text":"phần mềm quản lý mạng."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('91f3b73d-cd54-4d00-a961-cae1081e9d07'::uuid, '{"answer":"B"}'::jsonb, $EXP$Đáp án đúng là **B**: số duy nhất gán cho mỗi thiết bị trong mạng. *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Sơn La)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'ee2852ea-3256-4fba-a5ad-f790f24a9ba5'::uuid, v_12b, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Quảng Nam

Trong mạng máy tính, Router có chức năng gì?$QMD$,
    '[{"key":"A","text":"Phân phối địa chỉ IP tĩnh."},{"key":"B","text":"Định tuyến dữ liệu giữa các mạng."},{"key":"C","text":"Phát sóng Wi-Fi."},{"key":"D","text":"Kết nối các thiết bị ngoại vi."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('ee2852ea-3256-4fba-a5ad-f790f24a9ba5'::uuid, '{"answer":"B"}'::jsonb, $EXP$Đáp án đúng là **B**: Định tuyến dữ liệu giữa các mạng. *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Quảng Nam)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'bdb0da18-2fc7-4d14-aaa6-58a318e19496'::uuid, v_12b, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Thừa Thiên Huế

Phát biểu nào sau đây mô tả đúng về mạng WAN?$QMD$,
    '[{"key":"A","text":"Tên viết tắt của Wide Area Network, nghĩa là mạng diện rộng."},{"key":"B","text":"Tên viết đầy đủ là Wireless Area Network, nghĩa là mạng diện rộng."},{"key":"C","text":"Là mạng kết nối trong phạm vi một trường học hoặc chung cư."},{"key":"D","text":"Mạng kết nối các máy tính gần nhau, còn gọi là mạng cục bộ."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('bdb0da18-2fc7-4d14-aaa6-58a318e19496'::uuid, '{"answer":"A"}'::jsonb, $EXP$Đáp án đúng là **A**: Tên viết tắt của Wide Area Network, nghĩa là mạng diện rộng. *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Thừa Thiên Huế)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'ecadad21-983d-4382-a8da-ec8579cbf000'::uuid, v_12b, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Khánh Hòa

Hai phiên bản chính của địa chỉ IP hiện nay là gì?$QMD$,
    '[{"key":"A","text":"IPv4 và IPv5."},{"key":"B","text":"IPv3 và IPv5."},{"key":"C","text":"IPv4 và IPv6."},{"key":"D","text":"IPv2 và IPv4."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('ecadad21-983d-4382-a8da-ec8579cbf000'::uuid, '{"answer":"C"}'::jsonb, $EXP$Đáp án đúng là **C**: IPv4 và IPv6. *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Khánh Hòa)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '6e91b196-899b-46ee-aa25-33756e8b2153'::uuid, v_12b, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Lâm Đồng

Phương án nào sau đây mô tả đúng về giao thức mạng?$QMD$,
    '[{"key":"A","text":"Loại dây cáp được sử dụng để kết nối các thiết bị trong hệ thống mạng."},{"key":"B","text":"Phần mềm hỗ trợ máy tính kết nối và truy cập mạng Internet."},{"key":"C","text":"Tập hợp quy tắc qui định cách các thiết bị truyền và nhận dữ liệu trong mạng."},{"key":"D","text":"Thiết bị chuyên dùng để kết nối và truyền dữ liệu giữa các thiết bị mạng."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('6e91b196-899b-46ee-aa25-33756e8b2153'::uuid, '{"answer":"C"}'::jsonb, $EXP$Đáp án đúng là **C**: Tập hợp quy tắc qui định cách các thiết bị truyền và nhận dữ liệu trong mạng. *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Lâm Đồng)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '94d86e7b-8d7b-40cc-a723-b426abc0847a'::uuid, v_12b, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Quảng Bình

Giao thức TCP trong giao thức TCP/IP có vai trò gì?$QMD$,
    '[{"key":"A","text":"Phân giải tên miền thành địa chỉ IP."},{"key":"B","text":"Cung cấp giao diện giữa người dùng và mạng."},{"key":"C","text":"Đảm bảo dữ liệu được truyền tải đúng thứ tự và không bị lỗi."},{"key":"D","text":"Cung cấp địa chỉ IP cho các thiết bị trong mạng."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('94d86e7b-8d7b-40cc-a723-b426abc0847a'::uuid, '{"answer":"C"}'::jsonb, $EXP$Đáp án đúng là **C**: Đảm bảo dữ liệu được truyền tải đúng thứ tự và không bị lỗi. *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Quảng Bình)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '2107e91d-2523-42d2-ab76-550689cd34ad'::uuid, v_12b, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Đà Nẵng

Phát biểu nào sau đây nêu đúng về thiết bị mạng Switch?$QMD$,
    '[{"key":"A","text":"Có chức năng kết nối mạng LAN với mạng Internet cũng như kết nối các mạng LAN với nhau."},{"key":"B","text":"Đóng vai trò là thiết bị lưu trữ và chia sẻ dịch vụ cho các thiết bị trong một mạng máy tính."},{"key":"C","text":"Hoạt động như một thiết bị trung gian kết nối và quản lí việc truyền dữ liệu giữa các thiết bị trong mạng LAN."},{"key":"D","text":"Là một trong những thiết b ị có thể kết nối với modem thông qua dây cáp để nhận các gói dữ liệu Internet."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('2107e91d-2523-42d2-ab76-550689cd34ad'::uuid, '{"answer":"C"}'::jsonb, $EXP$Đáp án đúng là **C**: Hoạt động như một thiết bị trung gian kết nối và quản lí việc truyền dữ liệu giữa các thiết bị trong mạng LAN. *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Đà Nẵng)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '0a4f0768-28d0-48f5-a0a0-e9adc101e481'::uuid, v_12b, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Nam Định

Phương án nào sau đây nêu đúng chức năng chính của Modem?$QMD$,
    '[{"key":"A","text":"Chuyển tiếp dữ liệu giữa các thiết bị trong cùng một mạng LAN."},{"key":"B","text":"Chuyến đổi tín hiệu hai chiều giữa các thiết bị truy cập Internet và ISP."},{"key":"C","text":"Kết nối có dây hoặc không dây các thiết bị trong mạng diện rộng."},{"key":"D","text":"Truy cập vào tài nguyên mạng mà không cần sử dụng dây cáp."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('0a4f0768-28d0-48f5-a0a0-e9adc101e481'::uuid, '{"answer":"B"}'::jsonb, $EXP$Đáp án đúng là **B**: Chuyến đổi tín hiệu hai chiều giữa các thiết bị truy cập Internet và ISP. *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Nam Định)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'c4b02674-eb0a-47d8-a13a-74a29f12e933'::uuid, v_12b, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Phú Yên

Công việc nào dưới đây thuộc lĩnh vực phát triển phần mềm?$QMD$,
    '[{"key":"A","text":"Sửa chữa lỗi phần cứng của máy tính."},{"key":"B","text":"Quản trị hệ thống mạng máy tính."},{"key":"C","text":"Viết mã để phát triển các ứng dụng."},{"key":"D","text":"Cài đặt hệ điều hành cho máy tính."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('c4b02674-eb0a-47d8-a13a-74a29f12e933'::uuid, '{"answer":"C"}'::jsonb, $EXP$Đáp án đúng là **C**: Viết mã để phát triển các ứng dụng. *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Phú Yên)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '3a89dfaa-67a5-495b-a6e3-59d7e34eba52'::uuid, v_12b, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Hà Nội

Mô tả nào sau đây là đúng về chức năng của thiết bị Router?$QMD$,
    '[{"key":"A","text":"Kết nối các thiết bị trong cùng một LAN nhưng không thể kết nối với mạng Internet."},{"key":"B","text":"Mã hóa dữ liệu để bảo mật thông tin khi truyền trên mạng."},{"key":"C","text":"Chuyển tiếp dữ liệu giữa các mạng LAN khác nhau và định tuyến gói tin đến đúng đích."},{"key":"D","text":"Lưu trữ dữ liệu tạm thời và cung cấp quyền truy cập từ xa vào mạng nội bộ."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('3a89dfaa-67a5-495b-a6e3-59d7e34eba52'::uuid, '{"answer":"C"}'::jsonb, $EXP$Đáp án đúng là **C**: Chuyển tiếp dữ liệu giữa các mạng LAN khác nhau và định tuyến gói tin đến đúng đích. *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Hà Nội)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'e55a6f1f-b5a5-4413-a568-afeb1a9ba6a9'::uuid, v_12b, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Bắc Ninh

Phát biểu nào sau đây là đúng về địa chỉ IP phiên bản 4 (IPv4)?$QMD$,
    '[{"key":"A","text":"Là dãy gồm 4 số thập phân từ 0 đến 255, ngăn cách bởi dấu chấm."},{"key":"B","text":"Là dãy 8 số nhị phân phân cách bằng dấu phẩy."},{"key":"C","text":"Bao gồm chữ cái và số, phân cách bởi dấu hai chấm."},{"key":"D","text":"Có 6 nhóm số thập phân, mỗi nhóm cách nhau bởi dấu phẩy."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('e55a6f1f-b5a5-4413-a568-afeb1a9ba6a9'::uuid, '{"answer":"A"}'::jsonb, $EXP$Đáp án đúng là **A**: Là dãy gồm 4 số thập phân từ 0 đến 255, ngăn cách bởi dấu chấm. *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Bắc Ninh)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'c7e8d50c-4f35-47f3-af7f-f5578fb5909b'::uuid, v_12b, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Nghệ An

Phát biểu nào sau đây, giải thích đúng về các loại mạng máy tính?$QMD$,
    '[{"key":"A","text":"LAN là loại mạng kết nối các thiết bị khác nhau có phạm vi địa lý rộng lớn, như một thành phố, một quốc gia."},{"key":"B","text":"WLAN là mạng cục bộ sử dụng công nghệ không dây, cho phép kết nối các thiết bị mà không cần sử dụng dây cáp."},{"key":"C","text":"WAN là mạng kết nối những máy tính và các thiết bị số trong một phạm vi nhỏ như phòng thực hành."},{"key":"D","text":"Internet là mạng máy tính chỉ cho phép các máy tính và thiết bị khác kết nối trong phạm vi một quốc gia."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('c7e8d50c-4f35-47f3-af7f-f5578fb5909b'::uuid, '{"answer":"B"}'::jsonb, $EXP$Đáp án đúng là **B**: WLAN là mạng cục bộ sử dụng công nghệ không dây, cho phép kết nối các thiết bị mà không cần sử dụng dây cáp. *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Nghệ An)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'b98265ce-4539-4425-a0ad-d93c194cd952'::uuid, v_12b, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT An Giang

Thiết bị Router có hỗ trợ VLAN thì có ưu điểm nổi bật nào sau đây?$QMD$,
    '[{"key":"A","text":"Cho phép chia sẻ mạng dễ dàng."},{"key":"B","text":"Hỗ trợ định tuyến dữ liệu."},{"key":"C","text":"Cấu hình mật khẩu truy cập thiết bị."},{"key":"D","text":"Cho phép cấu hình nhiều mạng logic."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('b98265ce-4539-4425-a0ad-d93c194cd952'::uuid, '{"answer":"D"}'::jsonb, $EXP$Đáp án đúng là **D**: Cho phép cấu hình nhiều mạng logic. *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT An Giang)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '587479ac-b896-4e65-a064-d1a73b4c73cc'::uuid, v_12b, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Trà Vinh

Thiết bị nào sau đây được sử dụng để kết nối các mạng LAN với nhau?$QMD$,
    '[{"key":"A","text":"Access point."},{"key":"B","text":"Switch."},{"key":"C","text":"Firewall."},{"key":"D","text":"Router."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('587479ac-b896-4e65-a064-d1a73b4c73cc'::uuid, '{"answer":"B"}'::jsonb, $EXP$Đáp án đúng là **B**: Switch. *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Trà Vinh)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'ed47663a-8f81-465c-a717-c7518a3400b0'::uuid, v_12b, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Bến Tre

Trong mạng máy tính, giao thức IP thực hiện chức năng quan trọng nào dưới đây?$QMD$,
    '[{"key":"A","text":"Kiểm soát tốc độ truyền dữ liệu trong mạng nội bộ."},{"key":"B","text":"Định tuyến và truyền dữ liệu giữa các thiết bị trong mạng."},{"key":"C","text":"Cung cấp kết nối vật lý giữa các thiết bị."},{"key":"D","text":"Mã hóa dữ liệu để bảo mật thông tin."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('ed47663a-8f81-465c-a717-c7518a3400b0'::uuid, '{"answer":"B"}'::jsonb, $EXP$Đáp án đúng là **B**: Định tuyến và truyền dữ liệu giữa các thiết bị trong mạng. *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Bến Tre)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '8f00a064-039e-40dc-a16a-cd6957b30618'::uuid, v_12b, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Bình Thuận

(12B, Chung, D1, NLa, Biết) Phương án nào sau đây, KHÔNG phải là giao thức mạng?$QMD$,
    '[{"key":"A","text":"LAN"},{"key":"B","text":"HTTP"},{"key":"C","text":"TCP/IP"},{"key":"D","text":"DNS"}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('8f00a064-039e-40dc-a16a-cd6957b30618'::uuid, '{"answer":"A"}'::jsonb, $EXP$Đáp án đúng là **A**: LAN *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Bình Thuận)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '617d8ac2-d0f6-431b-adb2-7899e98a1e11'::uuid, v_12b, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Bình Phước

Thiết bị nào dưới đây có chức năng chuyển đổi các tín hiệu số thành tín hiệu tương tự và ngược lại?$QMD$,
    '[{"key":"A","text":"Modem."},{"key":"B","text":"Switch."},{"key":"C","text":"Router."},{"key":"D","text":"Access Point."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('617d8ac2-d0f6-431b-adb2-7899e98a1e11'::uuid, '{"answer":"A"}'::jsonb, $EXP$Đáp án đúng là **A**: Modem. *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Bình Phước)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '30bfe0a9-df40-4d28-af12-8cb4e93807ae'::uuid, v_12b, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề tham khảo TN THPT 2025 (Mã 0529)

Router có chức năng chính nào sau đây?$QMD$,
    '[{"key":"A","text":"Kết nối các thiết bị bằng sóng vô tuyến trong mạng cục bộ."},{"key":"B","text":"Phát tín hiệu đến tất cả các cổng kết nối trong mạng LAN."},{"key":"C","text":"Chuyển đổi giữa tín hiệu tương tự và tín hiệu số qua mạng."},{"key":"D","text":"Tìm đường đi tối ưu để truyền các gói dữ liệu giữa các mạng."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('30bfe0a9-df40-4d28-af12-8cb4e93807ae'::uuid, '{"answer":"D"}'::jsonb, $EXP$Đáp án đúng là **D**: Tìm đường đi tối ưu để truyền các gói dữ liệu giữa các mạng. *(theo đáp án gốc từ Đề tham khảo TN THPT 2025 (Mã 0529))*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '81e0085f-6b3c-4838-a134-6e679acd8f89'::uuid, v_12b, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Hậu Giang

Phát biểu nào dưới đây là đúng?$QMD$,
    '[{"key":"A","text":"Mạng LAN là mạng mà các máy tính được kết nối trực tiếp với nhau qua cáp truyền tín hiệu."},{"key":"B","text":"Mạng LAN là mạng kết nối các máy tính trong một quy mô địa lí nhỏ."},{"key":"C","text":"Các máy tính trong mạng LAN cần được đặt trong một phòng."},{"key":"D","text":"Mạng LAN là mạng mà các máy tính được kết nối qua cùng một bộ thu phát wifi."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('81e0085f-6b3c-4838-a134-6e679acd8f89'::uuid, '{"answer":"B"}'::jsonb, $EXP$Đáp án đúng là **B**: Mạng LAN là mạng kết nối các máy tính trong một quy mô địa lí nhỏ. *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Hậu Giang)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '4d8d0efe-7be9-4d16-a654-f7cbad1ecf3f'::uuid, v_12b, NULL, 'true_false_group', 'van_dung', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Quảng Bình

Sau khi tìm hiểu về giao thức TCP/IP, các bạn học sinh đã đưa ra các nhận xét:$QMD$,
    '[{"key":"a","text":"Có hai loại địa chỉ IP là IPv4 và IPv6."},{"key":"b","text":"Giao thức IP đảm bảo dữ liệu được truyền đến ứng dụng cụ thể trên máy."},{"key":"c","text":"Địa chỉ IP: 192.168.1.5 có mã nhị phân là: 11000000.10101000.00000001.00000001."},{"key":"d","text":"Địa chỉ IP và địa chỉ MAC là giống nhau."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('4d8d0efe-7be9-4d16-a654-f7cbad1ecf3f'::uuid, '{"a":true,"b":false,"c":false,"d":false}'::jsonb, $EXP$Đáp án chuẩn *(theo Đề thi thử TN THPT 2025 – Sở GD&ĐT Quảng Bình)*:
- Ý **a)**: **Đúng**
- Ý **b)**: **Sai**
- Ý **c)**: **Sai**
- Ý **d)**: **Sai**$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'ace8d950-2aae-4267-a15d-716164e126f7'::uuid, v_12b, NULL, 'true_false_group', 'van_dung', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Hà Nội

Phòng Tin học của một trường THPT có 40 máy tính, 1 máy in được kết nối bằng các thiết bị mạng và cáp truyền thông thành một mạng LAN chưa có mạng Internet. Một số học sinh đưa ra các nhận xét sau:$QMD$,
    '[{"key":"a","text":"Cần sử dụng thiết bị Hub hoặc thiết bị Switch để kết nối."},{"key":"b","text":"Địa chỉ MAC của mỗi máy tính không thể thay đổi được."},{"key":"c","text":"Không chia sẻ được các tập tin giữa các máy vì không kết nối Internet."},{"key":"d","text":"Muốn kết nối Internet, chỉ cần trong mạng có thiết bị có chức năng chuyển đổi tín hiệu số sang tương tự và ngược lại."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('ace8d950-2aae-4267-a15d-716164e126f7'::uuid, '{"a":true,"b":true,"c":false,"d":false}'::jsonb, $EXP$Đáp án chuẩn *(theo Đề thi thử TN THPT 2025 – Sở GD&ĐT Hà Nội)*:
- Ý **a)**: **Đúng**
- Ý **b)**: **Đúng**
- Ý **c)**: **Sai**
- Ý **d)**: **Sai**$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'cf8ed772-8d2e-4205-a033-7ef223e24d77'::uuid, v_12b, NULL, 'true_false_group', 'van_dung', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Lâm Đồng

Một trường học có 3 phòng máy tính, mỗi phòng đều được lắp đặt một mạng LAN riêng biệt. Nhà trường đã đăng ký sử dụng dịch vụ Internet từ một nhà cung cấp dịch vụ Internet (ISP) thông qua thiết bị Modem và Router.
Một số học sinh đưa ra các ý kiến ý sau:$QMD$,
    '[{"key":"a","text":"Mạng LAN trong trường học có thể hoạt động mà không cần kết nối Internet."},{"key":"b","text":"Router cấp phát địa chỉ IP động (DHCP) cho các thiết bị trong mạng."},{"key":"c","text":"Modem có chức năng chuyển đổi tín hiệu số thành tín hiệu quang để truyền qua mạng LAN."},{"key":"d","text":"Khi mạng LAN bị mất kết nối Internet các máy tính trong mạng LAN vẫn chia sẻ dữ liệu với nhau và chia sẻ dữ liệu với các máy tính bên ngoài mạng."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('cf8ed772-8d2e-4205-a033-7ef223e24d77'::uuid, '{"a":true,"b":true,"c":false,"d":false}'::jsonb, $EXP$Đáp án chuẩn *(theo Đề thi thử TN THPT 2025 – Sở GD&ĐT Lâm Đồng)*:
- Ý **a)**: **Đúng**
- Ý **b)**: **Đúng**
- Ý **c)**: **Sai**
- Ý **d)**: **Sai**$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '506dc999-d888-4a5b-a7b5-ab26bd7a71a3'::uuid, v_12b, NULL, 'true_false_group', 'van_dung', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – THPT Chuyên Hạ Long

Giao thức mạng (Network Protocol) là các quy tắc điều khiển việc nối và truyền thông giữa các thiết bị mạng. Hai thiết bị mạng muốn kết nối với nhau thì phải tuân thao những quy tắc điều khiển được ấn định bởi cùng một giao thức mạng. Em hãy cho biết mỗi phát biểu sau đây là đúng hay sai khi nói về giao thức mạng?$QMD$,
    '[{"key":"a","text":"Hai máy tính muốn trao đổi dữ liệu với nhau thì phải dùng chung một giao thức mạng."},{"key":"b","text":"Có nhiều loại giao thức mạng với những chức năng khác nhau."},{"key":"c","text":"Giao thức TCP có chức năng định dạng và định danh các gói tin thông qua địa chỉ IP."},{"key":"d","text":"Khi các gói tin chuyển đến máy nhận, giao thức IP giúp kiểm tra và khôi phục lại dữ liệu về trạng thái ban đầu."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('506dc999-d888-4a5b-a7b5-ab26bd7a71a3'::uuid, '{"a":true,"b":true,"c":false,"d":false}'::jsonb, $EXP$Đáp án chuẩn *(theo Đề thi thử TN THPT 2025 – THPT Chuyên Hạ Long)*:
- Ý **a)**: **Đúng**
- Ý **b)**: **Đúng**
- Ý **c)**: **Sai**
- Ý **d)**: **Sai**$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '66b7f277-997a-4d70-a2e6-b26916b106af'::uuid, v_12d, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Hậu Giang

Đâu là hành vi bị cấm khi sử dụng mạng xã hội?$QMD$,
    '[{"key":"A","text":"Tuyên truyền, xuyên tạc những thông tin không đúng về nhà nước và cá nhân."},{"key":"B","text":"Đảm bảo những bí mật nhà nước không được lộ ra bên ngoài."},{"key":"C","text":"Đưa thông tin xúc phạm uy tín của tổ chức, danh dự và nhân phẩm của cá nhân là hành vi vi phạm pháp luật."},{"key":"D","text":"Quảng bá, tuyên truyền thành tích đạt được của tổ chức và cá nhân."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('66b7f277-997a-4d70-a2e6-b26916b106af'::uuid, '{"answer":"A"}'::jsonb, $EXP$Đáp án đúng là **A**: Tuyên truyền, xuyên tạc những thông tin không đúng về nhà nước và cá nhân. *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Hậu Giang)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '442b950a-25df-4839-aad1-291599bb2c46'::uuid, v_12d, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Trà Vinh

Giao tiếp trong không gian mạng KHÔNG có ưu điểm nào sau đây?$QMD$,
    '[{"key":"A","text":"Khó xảy ra hiểu lầm."},{"key":"B","text":"Tiết kiệm thời gian và chi phí."},{"key":"C","text":"Mở rộng kết nối xã hội."},{"key":"D","text":"Công cụ giao tiếp đa dạng."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('442b950a-25df-4839-aad1-291599bb2c46'::uuid, '{"answer":"A"}'::jsonb, $EXP$Đáp án đúng là **A**: Khó xảy ra hiểu lầm. *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Trà Vinh)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'ea83260c-5e32-4533-a7c5-4e05ed45744d'::uuid, v_12d, NULL, 'mcq', 'hieu', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Bình Phước

Tình huống nào dưới đây có thể giao tiếp qua không gian mạng?$QMD$,
    '[{"key":"A","text":"A. Hỏi thăm người thân quen đang bệnh nằm trong viện."},{"key":"B","text":"Tham gia hiến máu nhân đạo của hội chữ thập đỏ."},{"key":"C","text":"Tham gia vào buổi dọn vệ sinh khu phố đang ở."},{"key":"D","text":"Chăm sóc người thân đang bệnh trong bệnh viện."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('ea83260c-5e32-4533-a7c5-4e05ed45744d'::uuid, '{"answer":"A"}'::jsonb, $EXP$Đáp án đúng là **A**: A. Hỏi thăm người thân quen đang bệnh nằm trong viện. *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Bình Phước)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'c4b9fd37-e50a-424d-a60a-c4ff45751959'::uuid, v_12d, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Phú Yên

Hành động nào dưới đây vi phạm bản quyền trên không gian mạng?$QMD$,
    '[{"key":"A","text":"Tạo ra nội dung mới không dựa trên ý tưởng của người khác."},{"key":"B","text":"Chia sẻ nội dung mà không có sự cho phép của tác giả."},{"key":"C","text":"Sử dụng nội dung có bản quyền cho mục đích giáo dục với sự cho phép."},{"key":"D","text":"Đăng tải nội dung gốc có sự cho phép và ghi rõ nguồn."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('c4b9fd37-e50a-424d-a60a-c4ff45751959'::uuid, '{"answer":"B"}'::jsonb, $EXP$Đáp án đúng là **B**: Chia sẻ nội dung mà không có sự cho phép của tác giả. *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Phú Yên)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'c06d9948-2b50-4c67-aaed-6894945abcf7'::uuid, v_12d, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – THPT Chuyên Hạ Long

Hành vi nào sau đây không vi phạm pháp luật trên không gian mạng?$QMD$,
    '[{"key":"A","text":"Sử dụng tài khoản mạng xã hội của người khác mà không có sự đồng ý."},{"key":"B","text":"Xâm nhập trái phép vào hệ thống thông tin của một tổ chức."},{"key":"C","text":"Tải phần mềm nguồn mở từ trang web đáng tin cậy để sử dụng."},{"key":"D","text":"Đăng tải video hài hước mà không có sự cho phép của người trong video."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('c06d9948-2b50-4c67-aaed-6894945abcf7'::uuid, '{"answer":"C"}'::jsonb, $EXP$Đáp án đúng là **C**: Tải phần mềm nguồn mở từ trang web đáng tin cậy để sử dụng. *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – THPT Chuyên Hạ Long)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '540e5dbf-7955-4caf-a07a-c304cebdeac4'::uuid, v_12d, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Quảng Ninh

Hành vi nào dưới đây thể hiện ứng xử văn minh trên môi trường số?$QMD$,
    '[{"key":"A","text":"Chế giễu, công kích người khác khi không đồng ý với quan điểm của họ."},{"key":"B","text":"Đăng tải thông tin cá nhân của người khác mà không có sự cho phép."},{"key":"C","text":"Sử dụng lời lẽ lịch sự, tôn trọng khi bình luận trên mạng xã hội."},{"key":"D","text":"Chia sẻ mọi thông tin nhận được mà không cần kiểm chứng."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('540e5dbf-7955-4caf-a07a-c304cebdeac4'::uuid, '{"answer":"C"}'::jsonb, $EXP$Đáp án đúng là **C**: Sử dụng lời lẽ lịch sự, tôn trọng khi bình luận trên mạng xã hội. *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Quảng Ninh)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '234d873d-1c6a-4707-a682-b8d557a57342'::uuid, v_12d, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Sơn La

Khi tham gia thế giới ảo, hành vi nào sau đây được coi là nhân văn?$QMD$,
    '[{"key":"A","text":"Gây mất trật tự và quấy rối trên mạng."},{"key":"B","text":"Tấn công và đe doạ người khác."},{"key":"C","text":"Đồng cảm và hỗ trợ người khác."},{"key":"D","text":"Khinh bỉ và chế nhạo người khác."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('234d873d-1c6a-4707-a682-b8d557a57342'::uuid, '{"answer":"C"}'::jsonb, $EXP$Đáp án đúng là **C**: Đồng cảm và hỗ trợ người khác. *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Sơn La)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'be8c7dfe-1f39-417e-a21a-35611cafa4ec'::uuid, v_12d, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Nam Định

Yếu tố nào sau đây nêu đúng ưu điểm khi giao tiếp trong thế giới ảo?$QMD$,
    '[{"key":"A","text":"Người dùng dễ ẩn danh để xúc phạm, lừa đảo người khác."},{"key":"B","text":"Trao đổi nhanh, không bị giới hạn khoảng cách."},{"key":"C","text":"Thông tin sai lệch dễ lan truyền gây hậu quả tiêu cực."},{"key":"D","text":"Dễ hiểu sai do thiếu ngôn ngữ hình thể khi trò chuyện."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('be8c7dfe-1f39-417e-a21a-35611cafa4ec'::uuid, '{"answer":"B"}'::jsonb, $EXP$Đáp án đúng là **B**: Trao đổi nhanh, không bị giới hạn khoảng cách. *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Nam Định)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '7ba8da31-fc47-4edc-a5e2-291e71ca7bcd'::uuid, v_12d, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Đà Nẵng

Phương án nào sau đây nêu ưu điểm của giao tiếp trong không gian mạng?$QMD$,
    '[{"key":"A","text":"Tạo cơ hội cho mọi người thể hiện ý kiến mà không lo sợ phán xét."},{"key":"B","text":"Giúp kết nối nhanh chóng không hạn chế khoảng cách địa lí."},{"key":"C","text":"Dễ dàng thể hiện được đầy đủ cảm xúc trong quá trình giao tiếp."},{"key":"D","text":"Tăng khả năng ngôn ngữ và cải thiện kĩ năng viết."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('7ba8da31-fc47-4edc-a5e2-291e71ca7bcd'::uuid, '{"answer":"B"}'::jsonb, $EXP$Đáp án đúng là **B**: Giúp kết nối nhanh chóng không hạn chế khoảng cách địa lí. *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Đà Nẵng)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'c485e4f4-651f-428d-ae0b-1e644b1d26ce'::uuid, v_12d, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Bắc Ninh

Phương án nào thể hiện hành vi xúc phạm, công kích người khác trên mạng?$QMD$,
    '[{"key":"A","text":"Tự do ngôn luận trên mạng."},{"key":"B","text":"Ứng xử đúng mực."},{"key":"C","text":"Bắt nạt, bôi nhọ người khác trên không gian mạng."},{"key":"D","text":"Đối thoại học thuật bình thường."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('c485e4f4-651f-428d-ae0b-1e644b1d26ce'::uuid, '{"answer":"C"}'::jsonb, $EXP$Đáp án đúng là **C**: Bắt nạt, bôi nhọ người khác trên không gian mạng. *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Bắc Ninh)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '3d463997-7319-4752-ac43-3fc505b302c9'::uuid, v_12d, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Thừa Thiên Huế

Hành vi nào sau đây thể hiện tính trách nhiệm khi đăng bài trên mạng xã hội?$QMD$,
    '[{"key":"A","text":"Đăng ngay lập tức khi biết được thông tin mới để có nhiều lượt thích."},{"key":"B","text":"Trao đổi với bạn bè thân thiết rồi mới đăng lên mạng xã hội."},{"key":"C","text":"Kiểm tra để đảm bảo nguồn thông tin chính thống trước khi chia sẻ."},{"key":"D","text":"Chia sẻ ngay bài viết khi mình nhận được để mọi người cùng biết."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('3d463997-7319-4752-ac43-3fc505b302c9'::uuid, '{"answer":"C"}'::jsonb, $EXP$Đáp án đúng là **C**: Kiểm tra để đảm bảo nguồn thông tin chính thống trước khi chia sẻ. *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Thừa Thiên Huế)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '4d232f4e-2ab1-4aa2-a801-b8fe32268f99'::uuid, v_12d, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Nghệ An

Trường hợp nào sau đây thể hiện hành vi có tính nhân văn trong không gian mạng?$QMD$,
    '[{"key":"A","text":"Chia sẻ thông tin cá nhân của người khác khi chưa được phép."},{"key":"B","text":"Ngăn chặn việc phát tán các video có nội dung không phù hợp."},{"key":"C","text":"Sử dụng ngôn từ thô tục hoặc khiêu khích."},{"key":"D","text":"Chia sẽ các bài đăng ảnh hưởng danh dự của người khác mà chưa kiểm tra tính chính xác."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('4d232f4e-2ab1-4aa2-a801-b8fe32268f99'::uuid, '{"answer":"B"}'::jsonb, $EXP$Đáp án đúng là **B**: Ngăn chặn việc phát tán các video có nội dung không phù hợp. *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Nghệ An)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '424d24d1-a057-4943-a667-2f9a85d91e93'::uuid, v_12d, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Quảng Nam

Trong việc tham gia mạng xã hội, ưu điểm chính nào sau đây có thể được nhấn mạnh?$QMD$,
    '[{"key":"A","text":"Kết nối với người dùng từ nhiều quốc gia và vùng lãnh thổ khác nhau."},{"key":"B","text":"Giảm bớt thời gian mà người dùng phải dành đế tương tác với người khác."},{"key":"C","text":"Giúp người dùng tránh xa khỏi các tin tức giả mạo và thông tin không chính xác."},{"key":"D","text":"Tạo ra một môi trường an toàn cho việc chia sẻ thông tin cá nhân."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('424d24d1-a057-4943-a667-2f9a85d91e93'::uuid, '{"answer":"A"}'::jsonb, $EXP$Đáp án đúng là **A**: Kết nối với người dùng từ nhiều quốc gia và vùng lãnh thổ khác nhau. *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Quảng Nam)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '14544bb1-8c59-4c61-ac20-d7e0d4ce033c'::uuid, v_12d, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Bắc Giang

Phương án nào dưới đây đúng khi nói về ưu điểm của giao tiếp trong không gian mạng?$QMD$,
    '[{"key":"A","text":"Không bị giới hạn về thời gian và địa điểm."},{"key":"B","text":"Có độ tin cậy cao."},{"key":"C","text":"Không bị ảnh hưởng bởi các sự cố kĩ thuật đường truyền."},{"key":"D","text":"Dễ dàng kiểm soát nguồn thông tin."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('14544bb1-8c59-4c61-ac20-d7e0d4ce033c'::uuid, '{"answer":"A"}'::jsonb, $EXP$Đáp án đúng là **A**: Không bị giới hạn về thời gian và địa điểm. *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Bắc Giang)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '287ea07e-05e0-40f0-ac31-3df6f84e71f7'::uuid, v_12d, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Khánh Hòa

Phương án nào sau đây không được xem là ưu điểm của giao tiếp trong không gian mạng?$QMD$,
    '[{"key":"A","text":"Có thể tương tác với nhau mọi lúc, mọi nơi."},{"key":"B","text":"Giúp con người nâng cao kĩ năng giao tiếp."},{"key":"C","text":"Tiết kiệm nhiều thời gian, công sức hoặc chi phí."},{"key":"D","text":"Mở rộng kết nối xã hội và khả năng tương tác."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('287ea07e-05e0-40f0-ac31-3df6f84e71f7'::uuid, '{"answer":"B"}'::jsonb, $EXP$Đáp án đúng là **B**: Giúp con người nâng cao kĩ năng giao tiếp. *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Khánh Hòa)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '0bc3efef-9325-458f-acf0-a4ad2fd2b00f'::uuid, v_12d, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Hà Nội

Khi tham gia giao tiếp trên không gian mạng, em nên tránh những hành vi nào sau đây?$QMD$,
    '[{"key":"A","text":"Lan tỏa những hình ảnh đẹp về quê hương, đất nước."},{"key":"B","text":"Thảo luận về các vấn đề trong xã hội một cách có văn hóa."},{"key":"C","text":"Tôn trọng sự khác biệt trong quan điểm của mỗi người."},{"key":"D","text":"Chia sẻ những tin đồn chưa có kiểm chứng."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('0bc3efef-9325-458f-acf0-a4ad2fd2b00f'::uuid, '{"answer":"D"}'::jsonb, $EXP$Đáp án đúng là **D**: Chia sẻ những tin đồn chưa có kiểm chứng. *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Hà Nội)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '4301e4ae-8d34-4167-a959-5032a68e20bd'::uuid, v_12d, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Lâm Đồng

Phương án nào dưới đây đúng khi nói về nhược điểm của giao tiếp trong không gian mạng?$QMD$,
    '[{"key":"A","text":"Mở rộng khả năng tương tác, tạo cơ hội kết nối nhiều người."},{"key":"B","text":"Không bị giới hạn về thời gian và địa điểm."},{"key":"C","text":"Tiết kiệm chi phí và thời gian."},{"key":"D","text":"Không chắc chắn xác định đối tượng giao tiếp một cách rõ ràng, chính xác."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('4301e4ae-8d34-4167-a959-5032a68e20bd'::uuid, '{"answer":"D"}'::jsonb, $EXP$Đáp án đúng là **D**: Không chắc chắn xác định đối tượng giao tiếp một cách rõ ràng, chính xác. *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Lâm Đồng)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'a4b77d49-d22b-4732-a96b-1f1abce512f1'::uuid, v_12d, NULL, 'mcq', 'hieu', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Bến Tre

Cách nào sau đây có thể giúp bạn xử lý tình huống khó xử trong không gian mạng một cách hiệu quả?$QMD$,
    '[{"key":"A","text":"Tránh mọi tình huống khó xử."},{"key":"B","text":"Bỏ qua vấn đề và không giải quyết."},{"key":"C","text":"Học cách xử lý chúng một cách đúng mực."},{"key":"D","text":"Gửi tin nhắn tức giận mỗi khi gặp khó khăn."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('a4b77d49-d22b-4732-a96b-1f1abce512f1'::uuid, '{"answer":"C"}'::jsonb, $EXP$Đáp án đúng là **C**: Học cách xử lý chúng một cách đúng mực. *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Bến Tre)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '1dcd8595-ad0a-4c8f-a30e-c9857e419620'::uuid, v_12d, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT An Giang

Trong các hành động sau, hành động nào thường khó thực hiện một cách đúng mực nhất khi ứng xử trên môi trường mạng?$QMD$,
    '[{"key":"A","text":"Duy trì thái độ giao tiếp lịch sự."},{"key":"B","text":"Thể hiện sự đồng cảm với người khác."},{"key":"C","text":"Chia sẻ và lan tỏa các hành vi tích cực."},{"key":"D","text":"Phản biện đối với hành vi không phù hợp."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('1dcd8595-ad0a-4c8f-a30e-c9857e419620'::uuid, '{"answer":"D"}'::jsonb, $EXP$Đáp án đúng là **D**: Phản biện đối với hành vi không phù hợp. *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT An Giang)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '7dd6107d-ae6a-4559-a760-6db7d9132448'::uuid, v_12d, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề tham khảo TN THPT 2025 (Mã 0529)

Hành vi nào sau đây không phù hợp với đạo đức trong môi trường số?$QMD$,
    '[{"key":"A","text":"Phát tán tin đồn chưa được kiểm chứng về người khác."},{"key":"B","text":"Chia sẻ kiến thức có ích kèm theo nguồn trích dẫn."},{"key":"C","text":"Cổ vũ cho những việc làm tốt để lan tỏa đến mọi người."},{"key":"D","text":"Trao đổi ý kiến thẳng thắn nhưng mang tính xây dựng."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('7dd6107d-ae6a-4559-a760-6db7d9132448'::uuid, '{"answer":"A"}'::jsonb, $EXP$Đáp án đúng là **A**: Phát tán tin đồn chưa được kiểm chứng về người khác. *(theo đáp án gốc từ Đề tham khảo TN THPT 2025 (Mã 0529))*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '731ac49c-6cd5-4854-a5a6-aa233c9952d7'::uuid, v_12d, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Trà Vinh

Khi đọc được một bài viết hoặc thông tin có thể là tin đồn hoặc tin giả trên mạng xã hội, hành nào thể hiện tính nhân văn?$QMD$,
    '[{"key":"A","text":"Phản bác và chỉ trích tác giả của bài viết."},{"key":"B","text":"Kiểm tra và xác minh thông tin trước khi chia sẻ."},{"key":"C","text":"Phản ứng mạnh mẽ và kêu gọi mọi người cùng phản bác."},{"key":"D","text":"Lan truyền thông tin mà không cần xác nhận tính chính xác."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('731ac49c-6cd5-4854-a5a6-aa233c9952d7'::uuid, '{"answer":"B"}'::jsonb, $EXP$Đáp án đúng là **B**: Kiểm tra và xác minh thông tin trước khi chia sẻ. *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Trà Vinh)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '4ddc18b6-5544-418e-a687-f7611a6f9404'::uuid, v_12d, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Bình Phước

Phương án nào dưới đây là ưu điểm của giao tiếp qua không gian mạng?$QMD$,
    '[{"key":"A","text":"Có thể diễn đạt tốt ý nghĩa cần giao tiếp."},{"key":"B","text":"Đảm bảo tính ổn định mạng khi giao tiếp."},{"key":"C","text":"Không phụ thuộc vào thời gian, địa điểm."},{"key":"D","text":"Hạn chế giao tiếp trực tiếp với nhau."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('4ddc18b6-5544-418e-a687-f7611a6f9404'::uuid, '{"answer":"C"}'::jsonb, $EXP$Đáp án đúng là **C**: Không phụ thuộc vào thời gian, địa điểm. *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Bình Phước)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'daedb34e-af6d-4a3d-a510-745930e0c3ee'::uuid, v_12d, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Phú Yên

Phát biểu nào dưới đây là ưu điểm của giao tiếp trong không gian mạng?$QMD$,
    '[{"key":"A","text":"Khó đánh giá tính chân thật thông tin."},{"key":"B","text":"Nguy cơ bảo mật và quyền riêng tư."},{"key":"C","text":"Thiếu tín hiệu phi ngôn ngữ."},{"key":"D","text":"Mở rộng kết nối xã hội."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('daedb34e-af6d-4a3d-a510-745930e0c3ee'::uuid, '{"answer":"D"}'::jsonb, $EXP$Đáp án đúng là **D**: Mở rộng kết nối xã hội. *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Phú Yên)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '2dc4ead8-dd63-401f-ad64-0940f388852c'::uuid, v_12d, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – THPT Chuyên Hạ Long

Hành vi nào sau đây thể hiện tính nhân văn khi giao tiếp trên không gian mạng?$QMD$,
    '[{"key":"A","text":"Ứng xử thiếu nhiệt tình."},{"key":"B","text":"Không quan tâm đến công bằng và lẽ phải."},{"key":"C","text":"Chân thành, đồng cảm và thấu hiểu."},{"key":"D","text":"Bày tỏ sự không đồng tình với người khác."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('2dc4ead8-dd63-401f-ad64-0940f388852c'::uuid, '{"answer":"C"}'::jsonb, $EXP$Đáp án đúng là **C**: Chân thành, đồng cảm và thấu hiểu. *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – THPT Chuyên Hạ Long)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'c67ae270-a93c-4da9-a7e0-4c329e634ebf'::uuid, v_12d, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Quảng Ninh

Hành vi giả mạo tài khoản của người khác trên mạng xã hội vi phạm vấn đề nào dưới đây?$QMD$,
    '[{"key":"A","text":"Quyền sở hữu trí tuệ."},{"key":"B","text":"Quyền tự do thông tin."},{"key":"C","text":"Quyền bảo vệ danh tính cá nhân."},{"key":"D","text":"Quyền bình đẳng giới."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('c67ae270-a93c-4da9-a7e0-4c329e634ebf'::uuid, '{"answer":"C"}'::jsonb, $EXP$Đáp án đúng là **C**: Quyền bảo vệ danh tính cá nhân. *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Quảng Ninh)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'ae442f43-10b5-4831-a750-4fe01a004ae5'::uuid, v_12d, NULL, 'true_false_group', 'van_dung', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Bình Thuận

Nam đi xem lễ hội Đua thuyền tổ chức ở Phan Thiết và có quay video lại đăng lên trang cá nhân để khoe với bạn bè. Minh xem video của Nam và tải về đăng trên trang cá nhân của mình mà không dẫn nguồn, đồng thời có những lời bình luận ác ý về video của Nam.
Một số bạn đã đưa ra các ý kiến sau đây:$QMD$,
    '[{"key":"a","text":"Hành vi đăng video của Nam là vi phạm văn hóa ứng xử trên không gian mạng."},{"key":"b","text":"Hành vi bình luận của Minh là không vi phạm văn hóa ứng xử trên không gian mạng."},{"key":"c","text":"Hành vi Minh tải video của Nam và đăng lên trang cá nhân là vi phạm văn hóa ứng xử trên không gian mạng."},{"key":"d","text":"Minh chỉ cần dẫn nguồn các video đã đăng thì không vi phạm pháp luật về quyền bản quyền và quyền sở hữu tác phẩm của Nam."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('ae442f43-10b5-4831-a750-4fe01a004ae5'::uuid, '{"c":true,"a":false,"b":false,"d":false}'::jsonb, $EXP$Đáp án chuẩn *(theo Đề thi thử TN THPT 2025 – Sở GD&ĐT Bình Thuận)*:
- Ý **a)**: **Sai**
- Ý **b)**: **Sai**
- Ý **c)**: **Đúng**
- Ý **d)**: **Sai**$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '35684855-1218-4183-aed5-e5b1874fe288'::uuid, v_12f, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Lào Cai

Mục đích chính của thẻ meta trong HTML là gì?$QMD$,
    '[{"key":"A","text":"Cung cấp thông tin mô tả về trang web cho các công cụ tìm kiếm."},{"key":"B","text":"Nâng cao giao diện trực quan của trang web cho người truy cập."},{"key":"C","text":"Tạo liên kết giữa các trang web khác nhau trên một trang web."},{"key":"D","text":"Kiểm soát bố cục và cấu trúc nội dung trong trang web."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('35684855-1218-4183-aed5-e5b1874fe288'::uuid, '{"answer":"A"}'::jsonb, $EXP$Đáp án đúng là **A**: Cung cấp thông tin mô tả về trang web cho các công cụ tìm kiếm. *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Lào Cai)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '55932f15-c37b-43ce-a34c-6393baa982f2'::uuid, v_12f, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – THPT Chuyên Hạ Long

Phát biểu nào dưới đây là đúng khi nói về CSS?$QMD$,
    '[{"key":"A","text":"Khi dùng external CSS, các quy tắc định dạng được viết trong cặp thẻ <style></style> và thường được đặt trong nội dung của phần tử head."},{"key":"B","text":"Các quy tắc định dạng internal CSS được ghi lưu dưới dạng tệp có phần mở rộng *.css."},{"key":"C","text":"Để áp dụng external CSS, thêm khai báo <link rel=\"stylesheet\" href=\"Tên_tệp.css\"> vào nội dung phần head của văn bản HTML."},{"key":"D","text":"Internal CSS thường được sử dụng khi cần áp dụng chung bảng định dạng CSS cho nhiều văn bản HTML."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('55932f15-c37b-43ce-a34c-6393baa982f2'::uuid, '{"answer":"C"}'::jsonb, $EXP$Đáp án đúng là **C**: Để áp dụng external CSS, thêm khai báo <link rel="stylesheet" href="Tên_tệp.css"> vào nội dung phần head của văn bản HTML. *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – THPT Chuyên Hạ Long)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'd6f1016a-78bc-4dd3-a41a-bd7b3fc97312'::uuid, v_12f, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Sơn La

Thẻ HTML nào sau đây được sử dụng để tạo bảng?$QMD$,
    '[{"key":"A","text":"<td>"},{"key":"B","text":"<trow>"},{"key":"C","text":"<table>"},{"key":"D","text":"<tbl>"}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('d6f1016a-78bc-4dd3-a41a-bd7b3fc97312'::uuid, '{"answer":"C"}'::jsonb, $EXP$Đáp án đúng là **C**: <table> *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Sơn La)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '71a99def-a04d-4c87-ac54-d0d968d530f3'::uuid, v_12f, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Hậu Giang

Phần tử HTML nào dùng để in đậm nội dung văn bản?$QMD$,
    '[{"key":"A","text":"<strong> HTML </strong>"},{"key":"B","text":"<em> HTML</em>"},{"key":"C","text":"<mark> HTML </mark>"},{"key":"D","text":"<table> HTMT </table>"}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('71a99def-a04d-4c87-ac54-d0d968d530f3'::uuid, '{"answer":"A"}'::jsonb, $EXP$Đáp án đúng là **A**: <strong> HTML </strong> *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Hậu Giang)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '6b058df0-149b-4507-a03c-9a994847ea67'::uuid, v_12f, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Trà Vinh

Phương án nào sau đây là cụm từ viết tắt của HTML?$QMD$,
    '[{"key":"A","text":"Home Tool Markup Language."},{"key":"B","text":"Hyper Text Markup Language."},{"key":"C","text":"Hyperlink Markup Language."},{"key":"D","text":"Hyperlink and Text Markup Language."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('6b058df0-149b-4507-a03c-9a994847ea67'::uuid, '{"answer":"B"}'::jsonb, $EXP$Đáp án đúng là **B**: Hyper Text Markup Language. *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Trà Vinh)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '8ad99881-c1fb-4b7d-ac3d-6959d3cc021a'::uuid, v_12f, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Nghệ An

Phát biểu nào sau đây là SAI về bảng định dạng CSS?$QMD$,
    '[{"key":"A","text":"Là ngôn ngữ được sử dụng để khai báo kiểu trình bày các phần tử HTML trong trang web."},{"key":"B","text":"external CSS (CSS ngoài) thường được sử dụng khi cần áp dụng chung bảng định dạng cho nhiều văn bản HTML."},{"key":"C","text":"Có 2 cách khai báo để áp dụng CSS trong văn bản HTML được sử dụng phổ biến là external CSS và internal CSS."},{"key":"D","text":"internal CSS (CSS trong) được viết trong cặp thẻ <style> </style> và được đặt trong cặp thẻ <body> </body>."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('8ad99881-c1fb-4b7d-ac3d-6959d3cc021a'::uuid, '{"answer":"D"}'::jsonb, $EXP$Đáp án đúng là **D**: internal CSS (CSS trong) được viết trong cặp thẻ <style> </style> và được đặt trong cặp thẻ <body> </body>. *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Nghệ An)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'c599cb37-cd64-4f5c-adbc-69397c0d2b95'::uuid, v_12f, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Quảng Nam

Trong CSS, thuộc tính background-color có tác dụng gì?$QMD$,
    '[{"key":"A","text":"Thay đổi màu đường viền của phần tử."},{"key":"B","text":"Thay đổi màu nền của phần tử."},{"key":"C","text":"Thay đổi màu chữ trong phần tử."},{"key":"D","text":"Thay đổi màu của toàn bộ trang web."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('c599cb37-cd64-4f5c-adbc-69397c0d2b95'::uuid, '{"answer":"B"}'::jsonb, $EXP$Đáp án đúng là **B**: Thay đổi màu nền của phần tử. *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Quảng Nam)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '7262a8a7-565e-441a-af75-d8fdc0c70b00'::uuid, v_12f, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Đà Nẵng

Phát biểu nào sau đây không đúng về thẻ <a> trong HTML?$QMD$,
    '[{"key":"A","text":"Thẻ <a> dùng để tạo liên kết trong trang web."},{"key":"B","text":"Thuộc tính href bắt buộc khi dùng thẻ <a>."},{"key":"C","text":"Thẻ <a> có thể chứa hình ảnh hoặc văn bản."},{"key":"D","text":"Thuộc tính target trong thẻ <a> giúp mở liên kết mới."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('7262a8a7-565e-441a-af75-d8fdc0c70b00'::uuid, '{"answer":"B"}'::jsonb, $EXP$Đáp án đúng là **B**: Thuộc tính href bắt buộc khi dùng thẻ <a>. *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Đà Nẵng)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'd7b0b6a7-f3c4-49e2-a9fa-26ba39bccc85'::uuid, v_12f, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Phú Yên

Trong HTML, để in đậm văn bản ta chọn thẻ nào dưới đây?$QMD$,
    '[{"key":"A","text":"<strong></strong>"},{"key":"B","text":"<b></b>"},{"key":"C","text":"<strong>"},{"key":"D","text":"<em></em>"}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('d7b0b6a7-f3c4-49e2-a9fa-26ba39bccc85'::uuid, '{"answer":"A"}'::jsonb, $EXP$Đáp án đúng là **A**: <strong></strong> *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Phú Yên)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '422945fc-79fc-4c4e-aba0-912728893b2a'::uuid, v_12f, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Bắc Giang

Trong HTML, thẻ nào dùng để tạo một danh sách có thứ tự?$QMD$,
    '[{"key":"A","text":"<dl>"},{"key":"B","text":"<ol>"},{"key":"C","text":"<ul>"},{"key":"D","text":"<li>"}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('422945fc-79fc-4c4e-aba0-912728893b2a'::uuid, '{"answer":"B"}'::jsonb, $EXP$Đáp án đúng là **B**: <ol> *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Bắc Giang)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'fca4263e-5aeb-47c8-ada5-939c67dfe30c'::uuid, v_12f, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Thừa Thiên Huế

Trong HTML, điều khiển nhập xâu kí tự nào sau đây là ĐÚNG?$QMD$,
    '[{"key":"A","text":"<input type = \"lable\" name = \"Tên_điều_khiển\" value = \"Giá trị\">"},{"key":"B","text":"<input type = \"checkbox\" name = \"Tên_điều_khiển\" value = \"Giá trị\">"},{"key":"C","text":"<input type = \"audio\" name = \"Tên_điều_khiển\" value = \"Giá trị\">"},{"key":"D","text":"<input type = \"text\" name = \"Tên_điều_khiển\" value = \"Giá trị\">"}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('fca4263e-5aeb-47c8-ada5-939c67dfe30c'::uuid, '{"answer":"D"}'::jsonb, $EXP$Đáp án đúng là **D**: <input type = "text" name = "Tên_điều_khiển" value = "Giá trị"> *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Thừa Thiên Huế)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '3886c72e-209d-4f19-a3a7-a14e64de20ca'::uuid, v_12f, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Bến Tre

Trong HTML, để tạo chú thích, sử dụng phần tử nào sau đây?$QMD$,
    '[{"key":"A","text":"!– chú thích!"},{"key":"B","text":"{…chú thích…}"},{"key":"C","text":"// chú thích"},{"key":"D","text":"<!-- chú thích -->"}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('3886c72e-209d-4f19-a3a7-a14e64de20ca'::uuid, '{"answer":"D"}'::jsonb, $EXP$Đáp án đúng là **D**: <!-- chú thích --> *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Bến Tre)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '46d24e50-9499-4881-afcc-c306678a7b5b'::uuid, v_12f, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Hà Nội

Trong CSS, thuộc tính nào sau đây để thiết lập màu sắc chữ?$QMD$,
    '[{"key":"A","text":"font"},{"key":"B","text":"color"},{"key":"C","text":"font-color"},{"key":"D","text":"background-color"}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('46d24e50-9499-4881-afcc-c306678a7b5b'::uuid, '{"answer":"B"}'::jsonb, $EXP$Đáp án đúng là **B**: color *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Hà Nội)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'fe6ce054-2507-4dde-a364-9ef171562bf1'::uuid, v_12f, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Bình Phước

Để chèn liên kết vào trang web ta sử dụng thẻ nào dưới đây?$QMD$,
    '[{"key":"A","text":"<link>"},{"key":"B","text":"<a>"},{"key":"C","text":"<p>"},{"key":"D","text":"<href>"}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('fe6ce054-2507-4dde-a364-9ef171562bf1'::uuid, '{"answer":"B"}'::jsonb, $EXP$Đáp án đúng là **B**: <a> *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Bình Phước)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '357a2117-5ae6-467b-a883-fbcf2a699a41'::uuid, v_12f, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Quảng Ninh

Trong HTML, thẻ nào sau đây dùng để xác định một bảng (table)?$QMD$,
    '[{"key":"A","text":"<th>"},{"key":"B","text":"<table>"},{"key":"C","text":"<tr>"},{"key":"D","text":"<td>"}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('357a2117-5ae6-467b-a883-fbcf2a699a41'::uuid, '{"answer":"B"}'::jsonb, $EXP$Đáp án đúng là **B**: <table> *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Quảng Ninh)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '237d995e-4c6d-4b16-ac68-1ed043e04f61'::uuid, v_12f, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT An Giang

Lệnh chèn ảnh <image src="images/logo.png"> bị lỗi nào sau đây?$QMD$,
    '[{"key":"A","text":"Định dạng ảnh không hỗ trợ."},{"key":"B","text":"Sai tên thẻ image, HTML chưa hỗ trợ."},{"key":"C","text":"Đường dẫn thiếu dấu \"/\" ở đầu."},{"key":"D","text":"Sai thuộc tính src, nên sửa thành href."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('237d995e-4c6d-4b16-ac68-1ed043e04f61'::uuid, '{"answer":"B"}'::jsonb, $EXP$Đáp án đúng là **B**: Sai tên thẻ image, HTML chưa hỗ trợ. *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT An Giang)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '9676522e-d303-45be-a5b4-a0f26337b39e'::uuid, v_12f, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Lâm Đồng

Mã lệnh nào sau đây định dạng <h1>, <h2>, và <h3> cùng một lúc?$QMD$,
    '[{"key":"A","text":"h1;h2;h3 {color: red;}"},{"key":"B","text":"h1 h2 h3 {color: red;}"},{"key":"C","text":"{h1 h2 h3 color: red;}"},{"key":"D","text":"h1, h2, h3 {color: red;}"}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('9676522e-d303-45be-a5b4-a0f26337b39e'::uuid, '{"answer":"D"}'::jsonb, $EXP$Đáp án đúng là **D**: h1, h2, h3 {color: red;} *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Lâm Đồng)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '1465545c-c0d1-4a7c-a3ef-ec7832b92d01'::uuid, v_12f, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Khánh Hòa

Khai báo nào sau đây dùng để nhập dữ liệu dưới dạng một lựa chọn?$QMD$,
    '[{"key":"A","text":"<input type=”text” name=”txt”>."},{"key":"B","text":"<input type=”textfield” name=”txt”>."},{"key":"C","text":"<input type=”radio” name=”Otptime” value=”S”> Sáng."},{"key":"D","text":"<input type=”checkbox” name=”Otptime” value=”S”> Sáng."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('1465545c-c0d1-4a7c-a3ef-ec7832b92d01'::uuid, '{"answer":"C"}'::jsonb, $EXP$Đáp án đúng là **C**: <input type=”radio” name=”Otptime” value=”S”> Sáng. *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Khánh Hòa)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '6b28d62a-e11d-40dd-a64b-0a8d0bc5ad7c'::uuid, v_12f, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Bắc Ninh

Trong HTML, thẻ nào dưới đây KHÔNG phải là thẻ định dạng văn bản?$QMD$,
    '[{"key":"A","text":"<strong>"},{"key":"B","text":"<frame>"},{"key":"C","text":"<b>"},{"key":"D","text":"<i>"}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('6b28d62a-e11d-40dd-a64b-0a8d0bc5ad7c'::uuid, '{"answer":"B"}'::jsonb, $EXP$Đáp án đúng là **B**: <frame> *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Bắc Ninh)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '0f037455-8de0-4ea5-a0da-db7380c28b98'::uuid, v_12f, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Nam Định

Thẻ nào sau đây là định dạng tiêu đề lớn nhất trong một trang HTML?$QMD$,
    '[{"key":"A","text":"h6"},{"key":"B","text":"header"},{"key":"C","text":"hl"},{"key":"D","text":"title"}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('0f037455-8de0-4ea5-a0da-db7380c28b98'::uuid, '{"answer":"C"}'::jsonb, $EXP$Đáp án đúng là **C**: hl *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Nam Định)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '00d9be81-fbc0-4081-a5a3-e766eaaba9c9'::uuid, v_12f, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Quảng Bình

Để tạo trường nhập dữ liệu dạng email với nhãn "Email", ta sẽ viết mã nào sau đây?$QMD$,
    '[{"key":"A","text":"<input type=\"email\" label=\"Email\">."},{"key":"B","text":"<label>Email</label><input type=\"email\">."},{"key":"C","text":"<label id=\"email\">Email</label><input type=\"email\">."},{"key":"D","text":"<label for=\"email\">Email</label><input type=\"email\" id=\"email\" name=\"email\">."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('00d9be81-fbc0-4081-a5a3-e766eaaba9c9'::uuid, '{"answer":"D"}'::jsonb, $EXP$Đáp án đúng là **D**: <label for="email">Email</label><input type="email" id="email" name="email">. *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Quảng Bình)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '29b64712-bfbc-4d86-a3c0-c2b5fe52fdc4'::uuid, v_12f, NULL, 'mcq', 'hieu', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Bình Thuận

(12F, Chung, D1, NLc, vận dụng) Phương án nào sau đây thể hiện đúng định dạng CSS, để khi hiển thị trên màn hình trình duyệt web có tiêu đề h1 có chữ màu đỏ, cỡ chữ 24pixel. Đoạn văn có màu nền vàng, cỡ chữ 20 pixel, bao viền đôi.$QMD$,
    '[{"key":"A","text":"h1{color:red; font-size: 24px;} p{ background-color:yellow; font-size: 20px; border-style:double;}"},{"key":"B","text":"h1{color:red; font-size: 24px;} p{ background-color:yellow; font-size: 20px; border-style:dotted;}"},{"key":"C","text":"h {color:yellow; font-size: 24px;} p{ background-color:red; font-size: 14px; border-style:double;}"},{"key":"D","text":"h1{color:red; font-size: 24px;} p{ background-color:yellow; font-size: 14px; border: double;}"}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('29b64712-bfbc-4d86-a3c0-c2b5fe52fdc4'::uuid, '{"answer":"A"}'::jsonb, $EXP$Đáp án đúng là **A**: h1{color:red; font-size: 24px;} p{ background-color:yellow; font-size: 20px; border-style:double;} *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Bình Thuận)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '39580289-2b04-4112-a46e-4a0816a30cef'::uuid, v_12f, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề tham khảo TN THPT 2025 (Mã 0529)

Thuộc tính CSS nào sau đây thiết lập cỡ chữ cho văn bản?$QMD$,
    '[{"key":"A","text":"text-align"},{"key":"B","text":"font-size"},{"key":"C","text":"text-indent"},{"key":"D","text":"font-family"}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('39580289-2b04-4112-a46e-4a0816a30cef'::uuid, '{"answer":"B"}'::jsonb, $EXP$Đáp án đúng là **B**: font-size *(theo đáp án gốc từ Đề tham khảo TN THPT 2025 (Mã 0529))*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '75298d80-fed2-488e-a215-1e72dfc10ae5'::uuid, v_12f, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Lào Cai

Cú pháp chính xác để khai báo quy tắc CSS là gì?$QMD$,
    '[{"key":"A","text":"selector { property: value; }"},{"key":"B","text":"{ selector: property; value }"},{"key":"C","text":"selector = property: value;"},{"key":"D","text":"property value selector;"}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('75298d80-fed2-488e-a215-1e72dfc10ae5'::uuid, '{"answer":"A"}'::jsonb, $EXP$Đáp án đúng là **A**: selector { property: value; } *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Lào Cai)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '1a4b8531-e5bd-4a10-a947-80ccd6825f0f'::uuid, v_12f, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – THPT Chuyên Hạ Long

Thẻ HTML nào dưới đây tạo ra một ô nhập dữ liệu văn bản (ô text)?$QMD$,
    '[{"key":"A","text":"<input type=\"text\">"},{"key":"B","text":"<input type=\"textbox\">"},{"key":"C","text":"<input type=\"textarea\">"},{"key":"D","text":"<input type=\"textfield\">"}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('1a4b8531-e5bd-4a10-a947-80ccd6825f0f'::uuid, '{"answer":"A"}'::jsonb, $EXP$Đáp án đúng là **A**: <input type="text"> *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – THPT Chuyên Hạ Long)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'b4a5a3ff-bf2c-40bb-a9ec-bba05a4e8579'::uuid, v_12f, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Sơn La

Làm thế nào để liên kết một tệp CSS ngoài vào tệp HTML?$QMD$,
    '[{"key":"A","text":"<link rel=\"stylesheet\" href=\"tên_tệp.css\">"},{"key":"B","text":"<stylesheet href=\"tên_tệp.css\"></stylesheet>"},{"key":"C","text":"<script src=\"tên_tệp.css\"></script>"},{"key":"D","text":"<style src=\"tên_tệp.css\"></style>"}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('b4a5a3ff-bf2c-40bb-a9ec-bba05a4e8579'::uuid, '{"answer":"A"}'::jsonb, $EXP$Đáp án đúng là **A**: <link rel="stylesheet" href="tên_tệp.css"> *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Sơn La)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '9b3988cd-7c93-479c-a957-2d572b39bdab'::uuid, v_12f, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Hậu Giang

Phần tử HTML nào dùng để khai báo hàng trong table?$QMD$,
    '[{"key":"A","text":"<table> </ table >"},{"key":"B","text":"<td> </td>"},{"key":"C","text":"<tr> </tr>"},{"key":"D","text":"<body> </body>"}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('9b3988cd-7c93-479c-a957-2d572b39bdab'::uuid, '{"answer":"C"}'::jsonb, $EXP$Đáp án đúng là **C**: <tr> </tr> *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Hậu Giang)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '03833e2f-a86d-46ff-aa4a-2d823d8fda06'::uuid, v_12f, NULL, 'mcq', 'hieu', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Trà Vinh

Đoạn mã HTML nào sau đây dùng để hiển thị công thức H2SO4?$QMD$,
    '[{"key":"A","text":"<p>H<sub>2</sub>SO<sub>4</sub></p>"},{"key":"B","text":"<p>H<down>2</down>SO<down>4</down></p>"},{"key":"C","text":"<p>H<small>2</small >SO<small>4</small></p>"},{"key":"D","text":"<p>H<sup>2</sup>SO<sup>4</sup></p>"}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('03833e2f-a86d-46ff-aa4a-2d823d8fda06'::uuid, '{"answer":"A"}'::jsonb, $EXP$Đáp án đúng là **A**: <p>H<sub>2</sub>SO<sub>4</sub></p> *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Trà Vinh)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '8f36568d-3c36-4341-a705-377d6226307b'::uuid, v_12f, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Nghệ An

Phát biểu nào sau đây nêu đúng mục đích sử dụng css?$QMD$,
    '[{"key":"A","text":"Khai báo kiểu trình bày các phần tử HTML."},{"key":"B","text":"Thêm hiệu ứng động và tương tác vào trang web."},{"key":"C","text":"Xác định cấu trúc và nội dung của trang web,"},{"key":"D","text":"Kiểm soát dữ liệu đầu vào trên trang web."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('8f36568d-3c36-4341-a705-377d6226307b'::uuid, '{"answer":"A"}'::jsonb, $EXP$Đáp án đúng là **A**: Khai báo kiểu trình bày các phần tử HTML. *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Nghệ An)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'eb159826-721a-4fab-a12f-893aa245cead'::uuid, v_12f, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Quảng Nam

Trong CSS, thuộc tính nào được dùng để đặt độ dày của đường viền cho một phần tử?$QMD$,
    '[{"key":"A","text":"border-color."},{"key":"B","text":"border-style."},{"key":"C","text":"border-width."},{"key":"D","text":"border."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('eb159826-721a-4fab-a12f-893aa245cead'::uuid, '{"answer":"C"}'::jsonb, $EXP$Đáp án đúng là **C**: border-width. *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Quảng Nam)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'eb504009-b512-41b2-a148-64b9ea2c6de6'::uuid, v_12f, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Đà Nẵng

Trong HTML, thuộc tính nào dùng để chỉ định nguồn cho thẻ <img>?$QMD$,
    '[{"key":"A","text":"href"},{"key":"B","text":"src"},{"key":"C","text":"alt"},{"key":"D","text":"link"}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('eb504009-b512-41b2-a148-64b9ea2c6de6'::uuid, '{"answer":"B"}'::jsonb, $EXP$Đáp án đúng là **B**: src *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Đà Nẵng)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '3501671a-f0ad-40e8-a73b-f232a2e3ac4c'::uuid, v_12f, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Phú Yên

Trong cấu trúc văn bản HTML, phần đầu được đặt trong cặp thẻ nào sau đây?$QMD$,
    '[{"key":"A","text":"<head></head>"},{"key":"B","text":"<div></div>"},{"key":"C","text":"<body></body>"},{"key":"D","text":"<title></title>"}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('3501671a-f0ad-40e8-a73b-f232a2e3ac4c'::uuid, '{"answer":"A"}'::jsonb, $EXP$Đáp án đúng là **A**: <head></head> *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Phú Yên)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'b52fa437-f780-45eb-aeb0-771acaaaa702'::uuid, v_12f, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Bắc Giang

TrongHTML, khi thiết lập bảng, thẻ nào sau đây khai báo hàng?$QMD$,
    '[{"key":"A","text":"<table> </table>"},{"key":"B","text":"<tr> </tr>"},{"key":"C","text":"<th> </th>"},{"key":"D","text":"<td> </td>"}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('b52fa437-f780-45eb-aeb0-771acaaaa702'::uuid, '{"answer":"B"}'::jsonb, $EXP$Đáp án đúng là **B**: <tr> </tr> *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Bắc Giang)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '44e8c588-5e36-4d04-a367-0bc7bf93085b'::uuid, v_12f, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Thừa Thiên Huế

Thẻ nào sau đây được sử dụng để định nghĩa bảng trong HTML?$QMD$,
    '[{"key":"A","text":"<table>"},{"key":"B","text":"<ul>"},{"key":"C","text":"<tr>"},{"key":"D","text":"<ol>"}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('44e8c588-5e36-4d04-a367-0bc7bf93085b'::uuid, '{"answer":"A"}'::jsonb, $EXP$Đáp án đúng là **A**: <table> *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Thừa Thiên Huế)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '939721e1-6042-40bf-a790-1905db791e50'::uuid, v_12f, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Bến Tre

Trong HTML, thẻ nào dưới đây được sử dụng để tạo tiêu đề nhỏ nhất?$QMD$,
    '[{"key":"A","text":"<h6>"},{"key":"B","text":"<p>"},{"key":"C","text":"<h4>"},{"key":"D","text":"<h1>"}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('939721e1-6042-40bf-a790-1905db791e50'::uuid, '{"answer":"A"}'::jsonb, $EXP$Đáp án đúng là **A**: <h6> *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Bến Tre)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '437be224-358d-464b-a052-12f9fb7c857a'::uuid, v_12f, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Hà Nội

Trong HTML, những thẻ nào sau đây dùng để định dạng văn bản in đậm?$QMD$,
    '[{"key":"A","text":"<strong> và <em>"},{"key":"B","text":"<b> và <u>"},{"key":"C","text":"<b> và <strong>"},{"key":"D","text":"<i> và <u>"}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('437be224-358d-464b-a052-12f9fb7c857a'::uuid, '{"answer":"C"}'::jsonb, $EXP$Đáp án đúng là **C**: <b> và <strong> *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Hà Nội)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '9eef9759-b16d-4d3d-a1ee-f5472fdeb775'::uuid, v_12f, NULL, 'mcq', 'hieu', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Bình Phước

Đoạn mã CSS nào sau đây sẽ định dạng font chữ của toàn bộ văn bản là màu đỏ?$QMD$,
    '[{"key":"A","text":"<body {color: red;}>"},{"key":"B","text":"body {color: red;}"},{"key":"C","text":"body {font-color: red;}"},{"key":"D","text":"<body font-color=“red”>"}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('9eef9759-b16d-4d3d-a1ee-f5472fdeb775'::uuid, '{"answer":"B"}'::jsonb, $EXP$Đáp án đúng là **B**: body {color: red;} *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Bình Phước)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '6f41efbd-728c-4102-ae6e-18d255fb8a91'::uuid, v_12f, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Quảng Ninh

Thuộc tính nào sau đây không được sử dụng để thay đổi màu sắc trong CSS?$QMD$,
    '[{"key":"A","text":"font-style"},{"key":"B","text":"background-color"},{"key":"C","text":"color"},{"key":"D","text":"border-color"}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('6f41efbd-728c-4102-ae6e-18d255fb8a91'::uuid, '{"answer":"A"}'::jsonb, $EXP$Đáp án đúng là **A**: font-style *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Quảng Ninh)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'adcae104-075c-49a3-a73e-1c5538853f25'::uuid, v_12f, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT An Giang

Khi sử dụng thẻ <a> trong HTML để tạo liên kết, thuộc tính href có vai trò gì?$QMD$,
    '[{"key":"A","text":"Chỉ định văn bản sẽ hiển thị."},{"key":"B","text":"Xác định kích thước liên kết."},{"key":"C","text":"Định nghĩa địa chỉ đích của liên kết."},{"key":"D","text":"Gắn liên kết vào hình ảnh hiển thị."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('adcae104-075c-49a3-a73e-1c5538853f25'::uuid, '{"answer":"C"}'::jsonb, $EXP$Đáp án đúng là **C**: Định nghĩa địa chỉ đích của liên kết. *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT An Giang)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '3b8e8563-9762-43f8-a96f-24a69347c5bf'::uuid, v_12f, NULL, 'true_false_group', 'van_dung', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Phú Yên

Một học sinh thực hiện tạo website cho cửa hàng trực tuyến gồm 3 trang web sau: Trang chủ, Sản phẩm, Liên hệ. Bạn đó có một số nhận xét sau đây:$QMD$,
    '[{"key":"a","text":"Tạo 3 trang web trên từ các mẫu có sẵn của phần mềm tạo trang web."},{"key":"b","text":"Khi cần lấy video giới thiệu sản phẩm trên YouTube, cách làm là tải video đó về máy tính sau đó chèn vào trang web bằng chức năng thêm video của phần mềm."},{"key":"c","text":"Cửa hàng chia sẻ website bằng cách duy nhất là gửi các tệp *.html của trang web qua email."},{"key":"d","text":"Trong trang Sản phẩm, để hiển thị danh sách sản phẩm sử dụng chức năng Bảng (Table) của phần mềm tạo trang web."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('3b8e8563-9762-43f8-a96f-24a69347c5bf'::uuid, '{"a":true,"b":true,"c":false,"d":false}'::jsonb, $EXP$Đáp án chuẩn *(theo Đề thi thử TN THPT 2025 – Sở GD&ĐT Phú Yên)*:
- Ý **a)**: **Đúng**
- Ý **b)**: **Đúng**
- Ý **c)**: **Sai**
- Ý **d)**: **Sai**$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'b9a80612-016a-424f-a82f-d55aafa80082'::uuid, v_12f, NULL, 'true_false_group', 'van_dung', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Lâm Đồng

Một bạn học sinh viết đoạn chương trình HTML như sau:
<ul style="list-style-type: square;">
<li>Môn Toán</li>
<li>Môn Văn</li>
<li>Môn Tin</li>
<li>Môn Tiếng Anh</li>
</ul>
Các bạn trong lớp có một số ý kiến như sau:$QMD$,
    '[{"key":"a","text":"Danh sách có 4 mục."},{"key":"b","text":"Kí tự hiển thị đầu mỗi dòng là dấu"},{"key":"c","text":"Nếu thay <ul> bằng <ol> dòng lệnh 1 và 6 sẽ tạo ra danh sách theo số thứ tự."},{"key":"d","text":"Dùng list-style-type: decimal với thẻ <ul> sẽ hiển thị danh sách theo số thứ tự."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('b9a80612-016a-424f-a82f-d55aafa80082'::uuid, '{"a":true,"b":true,"c":true,"d":false}'::jsonb, $EXP$Đáp án chuẩn *(theo Đề thi thử TN THPT 2025 – Sở GD&ĐT Lâm Đồng)*:
- Ý **a)**: **Đúng**
- Ý **b)**: **Đúng**
- Ý **c)**: **Đúng**
- Ý **d)**: **Sai**$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'fffe4d87-8b79-45b9-a841-1684f5e25885'::uuid, v_12f, NULL, 'true_false_group', 'van_dung', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT An Giang

Nam đã viết một đoạn mã CSS để định dạng văn bản cho trang web của lớp như sau:
<style> .doan1 {color:red; font-size: 20px;}
#doan2 {color:green; font-size:150%;} </style>
Một số bạn trong lớp, sau khi xem đoạn mã của Nam đã đưa ra các phát biểu sau:$QMD$,
    '[{"key":"a","text":"Thuộc tính color trong phần định nghĩa CSS để định dạng màu chữ."},{"key":"b","text":"Cỡ chữ được định nghĩa trong lớp doan1 nhỏ hơn cỡ chữ mặc định của trình duyệt web."},{"key":"c","text":"Nếu phần tử cha gọi lớp doan1 và phần tử con gọi id doan2 thì cỡ chữ của phần tử con là 20px."},{"key":"d","text":"Nếu phần tử cha gọi id doan2 và phần tử con gọi lớp doan1 thì cỡ chữ văn bản thuộc phần tử con nhỏ hơn cỡ chữ văn bản thuộc phần tử cha."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('fffe4d87-8b79-45b9-a841-1684f5e25885'::uuid, '{"a":true,"d":true,"b":false,"c":false}'::jsonb, $EXP$Đáp án chuẩn *(theo Đề thi thử TN THPT 2025 – Sở GD&ĐT An Giang)*:
- Ý **a)**: **Đúng**
- Ý **b)**: **Sai**
- Ý **c)**: **Sai**
- Ý **d)**: **Đúng**$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '6bf0dbe6-317b-4c6f-a602-5f4f8f438cd8'::uuid, v_12f, NULL, 'true_false_group', 'van_dung', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Quảng Nam

Sau tiết học thực hành tạo trang web, một nhóm học sinh muốn làm dự án tạo một trang web giới thiệu về các câu lạc bộ trong trường THPT A với toàn thể học sinh trong và ngoài trường. Trang web bao gồm Trang chủ, Các câu lạc bộ, Liên hệ. Các bạn học sinh muốn tạo phần nội dung để cung cấp thông tin cụ thể cho người xem. Các bạn đã cùng nhau tahor luận và đưa ra ý kiến như sau:$QMD$,
    '[{"key":"a","text":"Các đối tượng đồ họa như hình ảnh, video riêng lẻ chỉ được sắp xếp dưới dạng lưới và dạng danh sách."},{"key":"b","text":"Khi thêm ảnh hoặc video vào nội dung trang web, không thể điều chỉnh khoảng cách với các nội dung phía trên hoặc phía dưới của hình ảnh hoặc video."},{"key":"c","text":"Có thể tạo bài viết trên trang web bằng cách kết hợp nhiều khối mẫu được cung cấp sẵn."},{"key":"d","text":"Để làm cho tiêu đề chính của trang web trở nên nổi bật hơn, nên sử dụng thẻ HTML <h1>."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('6bf0dbe6-317b-4c6f-a602-5f4f8f438cd8'::uuid, '{"c":true,"d":true,"a":false,"b":false}'::jsonb, $EXP$Đáp án chuẩn *(theo Đề thi thử TN THPT 2025 – Sở GD&ĐT Quảng Nam)*:
- Ý **a)**: **Sai**
- Ý **b)**: **Sai**
- Ý **c)**: **Đúng**
- Ý **d)**: **Đúng**$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '52b22c58-1527-4abf-ab91-5288d7affa68'::uuid, v_12f, NULL, 'true_false_group', 'van_dung', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Bình Phước

Giáo viên dạy Tin học lớp 12A đưa ra một đoạn mã HTML như bên dưới và yêu cầu học sinh dự đoán kết quả hiển thị của đoạn chương trình trên trình duyệt.
<body>
<table border="1" width=100%>
<tr>
<td align="center">Họ và tên</td>
<td align="center">Môn lựa chọn</td>
</tr>
<tr>
<td>Nguyễn Văn A</td>
<td><ol><li>Lý</li><li>Tin</li></ol></td>
</tr>
<tr>
<td>Nguyễn Thị B</td>
<td><ol><li>Anh</li><li>Sử</li></ol></td>
</tr>
</table>
</body>
Các học sinh lớp 12A đã nêu các ý kiến sau:$QMD$,
    '[{"key":"a","text":"Hàng có nội dung “Họ và tên” và “Môn lựa chọn” có nội dung được căn giữa."},{"key":"b","text":"Nếu thay thế thẻ <ol> bằng <ul>, danh sách các môn lựa chọn sẽ được hiển thị dưới dạng danh sách có đánh số thứ tự."},{"key":"c","text":"Bảng có 2 hàng, 3 cột."},{"key":"d","text":"Nếu muốn thêm một học sinh mới vào bảng, ta cần thêm một cặp thẻ <tr>...</tr> chứa thông tin học sinh đó."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('52b22c58-1527-4abf-ab91-5288d7affa68'::uuid, '{"a":true,"d":true,"b":false,"c":false}'::jsonb, $EXP$Đáp án chuẩn *(theo Đề thi thử TN THPT 2025 – Sở GD&ĐT Bình Phước)*:
- Ý **a)**: **Đúng**
- Ý **b)**: **Sai**
- Ý **c)**: **Sai**
- Ý **d)**: **Đúng**$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'ddc93705-46b9-466f-aee3-4f996e1e9e4f'::uuid, v_12g, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Thừa Thiên Huế

Nghề sửa chữa và bảo trì máy tính yêu cầu kiến thức nào sau đây?$QMD$,
    '[{"key":"A","text":"Kiến thức về bảo mật thông tin."},{"key":"B","text":"Kiến thức về luật pháp và tuân thủ quy định."},{"key":"C","text":"Kiến thức về quản lí hệ thống."},{"key":"D","text":"Kiến thức về phần cứng."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('ddc93705-46b9-466f-aee3-4f996e1e9e4f'::uuid, '{"answer":"D"}'::jsonb, $EXP$Đáp án đúng là **D**: Kiến thức về phần cứng. *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Thừa Thiên Huế)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '988635a3-5656-4808-a40b-24f104738c96'::uuid, v_12g, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Nam Định

Việc nào sau đây KHÔNG phải là nhiệm vụ của kỹ sư quản trị mạng?$QMD$,
    '[{"key":"A","text":"Lập trình phần mềm ứng dụng quản lý doanh nghiệp."},{"key":"B","text":"Quản lý thiết bị mạng và giám sát hoạt động mạng."},{"key":"C","text":"Bảo vệ mạng khỏi các nguy cơ tấn công, rò rỉ dữ liệu."},{"key":"D","text":"Bảo trì, xử lý và khắc phục sự cố mạng khi xảy ra."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('988635a3-5656-4808-a40b-24f104738c96'::uuid, '{"answer":"A"}'::jsonb, $EXP$Đáp án đúng là **A**: Lập trình phần mềm ứng dụng quản lý doanh nghiệp. *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Nam Định)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '40034920-7d6a-435f-a961-aa9b7c7ef2ff'::uuid, v_12g, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Đà Nẵng

Nhà quản trị cơ sở dữ liệu cần có kĩ năng quan trọng nào sau đây?$QMD$,
    '[{"key":"A","text":"Nhập liệu và sao lưu dữ liệu."},{"key":"B","text":"Nghiên cứu và phân tích dữ liệu."},{"key":"C","text":"Lập kế hoạch phát triển dữ liệu."},{"key":"D","text":"Tổng hợp dữ liệu và báo cáo."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('40034920-7d6a-435f-a961-aa9b7c7ef2ff'::uuid, '{"answer":"B"}'::jsonb, $EXP$Đáp án đúng là **B**: Nghiên cứu và phân tích dữ liệu. *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Đà Nẵng)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'a98156fb-01e6-4278-ae21-70c292f76685'::uuid, v_12g, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Nghệ An

Việc nào sau đây không phải là công việc của kĩ sư quản trị mạng phải làm?$QMD$,
    '[{"key":"A","text":"Quản lí thiết bị mạng, vận hành mạng."},{"key":"B","text":"Cài đặt các phần mềm lập trình mạng."},{"key":"C","text":"Bảo vệ mạng trước các nguy cơ bị tấn công."},{"key":"D","text":"Khắc phục sự cố mạng."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('a98156fb-01e6-4278-ae21-70c292f76685'::uuid, '{"answer":"B"}'::jsonb, $EXP$Đáp án đúng là **B**: Cài đặt các phần mềm lập trình mạng. *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Nghệ An)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'b7ab1628-344e-4c16-a3d0-7688648b73e0'::uuid, v_12g, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Quảng Nam

Một trong những nguyên nhân chính cần thực hiện bảo trì máy tính định kỳ là:$QMD$,
    '[{"key":"A","text":"Để tránh hư hỏng phần cứng."},{"key":"B","text":"Để tiết kiệm chi phí."},{"key":"C","text":"Để cải thiện tốc độ mạng."},{"key":"D","text":"Để bảo mật thông tin."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('b7ab1628-344e-4c16-a3d0-7688648b73e0'::uuid, '{"answer":"A"}'::jsonb, $EXP$Đáp án đúng là **A**: Để tránh hư hỏng phần cứng. *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Quảng Nam)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '4213aa60-e202-4f5f-ac0e-6600b6b53c4a'::uuid, v_12g, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Phú Yên

Công việc nào dưới đây không phải của nhóm nghề sửa chữa và bảo trì máy tính?$QMD$,
    '[{"key":"A","text":"Sửa chữa và thay thế phần cứng."},{"key":"B","text":"Lập trình phần mềm."},{"key":"C","text":"Bảo trì máy tính."},{"key":"D","text":"Cập nhật phần mềm."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('4213aa60-e202-4f5f-ac0e-6600b6b53c4a'::uuid, '{"answer":"B"}'::jsonb, $EXP$Đáp án đúng là **B**: Lập trình phần mềm. *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Phú Yên)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '0ef96a75-0fff-4396-a6fc-e5a887e475cd'::uuid, v_12g, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – THPT Chuyên Hạ Long

Công việc nào dưới đây không là công việc chính của nhà quản trị cơ sở dữ liệu?$QMD$,
    '[{"key":"A","text":"Thiết kế và lập trình cho các ứng dụng trực tuyến."},{"key":"B","text":"Đảm bảo an toàn dữ liệu và xác thực quyền truy cập."},{"key":"C","text":"Lập kế hoạch phát triển cơ sở dữ liệu."},{"key":"D","text":"Giám sát hiệu suất và điều chỉnh cơ sở dữ liệu."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('0ef96a75-0fff-4396-a6fc-e5a887e475cd'::uuid, '{"answer":"A"}'::jsonb, $EXP$Đáp án đúng là **A**: Thiết kế và lập trình cho các ứng dụng trực tuyến. *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – THPT Chuyên Hạ Long)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'dc3a0e4d-d13a-4add-a974-c8029393116d'::uuid, v_12g, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Khánh Hòa

Kĩ năng nào sau đây không cần thiết phải có với người làm nghề "Quản trị mạng"?$QMD$,
    '[{"key":"A","text":"Sử dụng tốt các phần mềm liên quan về bảo mật dữ liệu."},{"key":"B","text":"Kiến thức về hệ thống mạng, hạ tầng kĩ thuật phần cứng."},{"key":"C","text":"Thiết kế và lập trình điều khiển các thiết bị robot tự động."},{"key":"D","text":"Vận hành và ứng dụng tốt kiến thức về các hệ điều hành."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('dc3a0e4d-d13a-4add-a974-c8029393116d'::uuid, '{"answer":"C"}'::jsonb, $EXP$Đáp án đúng là **C**: Thiết kế và lập trình điều khiển các thiết bị robot tự động. *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Khánh Hòa)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '16972b2c-e1fe-4387-a029-33ef99e91b5e'::uuid, v_12g, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Sơn La

Công việc nào không thuộc trách nhiệm của người làm quản trị và bảo trì hệ thống?$QMD$,
    '[{"key":"A","text":"Phân tích và xác định nhu cầu hệ thống thông tin của tổ chức."},{"key":"B","text":"Giải quyết vấn đề phát sinh từ người dùng hoặc hệ thống giám sát cảnh báo."},{"key":"C","text":"Lập kế hoạch và chiến lược để đảm bảo an toàn thông tin."},{"key":"D","text":"Đào tạo nhân viên về tài chính và kế toán."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('16972b2c-e1fe-4387-a029-33ef99e91b5e'::uuid, '{"answer":"D"}'::jsonb, $EXP$Đáp án đúng là **D**: Đào tạo nhân viên về tài chính và kế toán. *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Sơn La)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '8c6c1ea7-a4b8-482e-a52b-a03a7bb4581d'::uuid, v_12g, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Lâm Đồng

Kiến thức cơ bản nào sau đây cần thiết cho người làm trong nhóm nghề dịch vụ CNTT?$QMD$,
    '[{"key":"A","text":"Hiểu biết về phần cứng, phần mềm."},{"key":"B","text":"Kỹ năng làm việc nhóm và giao tiếp."},{"key":"C","text":"Biên tập nội dung truyền thông."},{"key":"D","text":"Thiết kế đồ họa 3D."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('8c6c1ea7-a4b8-482e-a52b-a03a7bb4581d'::uuid, '{"answer":"A"}'::jsonb, $EXP$Đáp án đúng là **A**: Hiểu biết về phần cứng, phần mềm. *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Lâm Đồng)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'e214f111-fbdf-4da1-ad71-8ef1f1386d7b'::uuid, v_12g, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Bình Phước

Người làm nghề dịch vụ sửa chữa và bảo trì máy tính cần thực hiện công việc nào sau đây?$QMD$,
    '[{"key":"A","text":"Sản xuất linh kiện."},{"key":"B","text":"Thiết kế dữ liệu."},{"key":"C","text":"Viết chương trình."},{"key":"D","text":"Cài đặt phần mềm."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('e214f111-fbdf-4da1-ad71-8ef1f1386d7b'::uuid, '{"answer":"D"}'::jsonb, $EXP$Đáp án đúng là **D**: Cài đặt phần mềm. *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Bình Phước)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '86207e3c-2ee0-4f24-a47e-5000829f3319'::uuid, v_12g, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Lào Cai

Nghề “sửa chữa và bảo trì máy tính” không yêu cầu bắt buộc phải có khả năng nào dưới đây?$QMD$,
    '[{"key":"A","text":"Phân tích tính huống và giải quyết vấn đề"},{"key":"B","text":"Tìm đọc tài liệu hướng dẫn trên mạng"},{"key":"C","text":"Sử dụng thành thạo tiếng Anh để hướng dẫn người dùng là người nước ngoài"},{"key":"D","text":"Xác định, khác phục được các lỗi thường gặp với phần máy tính."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('86207e3c-2ee0-4f24-a47e-5000829f3319'::uuid, '{"answer":"C"}'::jsonb, $EXP$Đáp án đúng là **C**: Sử dụng thành thạo tiếng Anh để hướng dẫn người dùng là người nước ngoài *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Lào Cai)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'b654d4b2-e26e-4d4d-a820-947d1b9c48c8'::uuid, v_12g, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT An Giang

Phương án nào sau đây mô tả đúng một trong những công việc chính của nghề Bảo trì hệ thống?$QMD$,
    '[{"key":"A","text":"Quản lý nội dung truyền thông."},{"key":"B","text":"Thiết kế và kiểm thử vi mạch điện tử."},{"key":"C","text":"Thiết kế giao diện người dùng."},{"key":"D","text":"Đảm bảo hệ thống hoạt động ổn định."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('b654d4b2-e26e-4d4d-a820-947d1b9c48c8'::uuid, '{"answer":"D"}'::jsonb, $EXP$Đáp án đúng là **D**: Đảm bảo hệ thống hoạt động ổn định. *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT An Giang)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '2406a7ec-5423-4d9d-adba-87a00d9beac0'::uuid, v_12g, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Hà Nội

Người làm việc trong nhóm nghề quản trị trong ngành công nghệ thông tin cần phải có những kiến thức nào?$QMD$,
    '[{"key":"A","text":"Kiến thức về thiết kế đồ họa, sáng tạo nội dung số."},{"key":"B","text":"Kiến thức về lập trình ứng dụng và lập trình cơ sở dữ liệu."},{"key":"C","text":"Kiến thức về ngôn ngữ lập trình, quản trị nhân lực."},{"key":"D","text":"Kiến thức về mạng máy tính, bảo mật thông tin, quản lí hệ thống, kiến thức về pháp luật."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('2406a7ec-5423-4d9d-adba-87a00d9beac0'::uuid, '{"answer":"D"}'::jsonb, $EXP$Đáp án đúng là **D**: Kiến thức về mạng máy tính, bảo mật thông tin, quản lí hệ thống, kiến thức về pháp luật. *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Hà Nội)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '49ef7320-2d80-4719-a103-85b7208d07e0'::uuid, v_12g, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Bình Thuận

(12G, Chung, D1, NLb, Hiểu) Tổ chức nào sau đây KHÔNG cần nhân lực về quản trị mạng, quản trị và bảo trì hệ thống?$QMD$,
    '[{"key":"A","text":"Cửa hàng bán lẻ, nhỏ."},{"key":"B","text":"Cơ sở giáo dục."},{"key":"C","text":"Ngân hàng."},{"key":"D","text":"Tổ chức y tế."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('49ef7320-2d80-4719-a103-85b7208d07e0'::uuid, '{"answer":"A"}'::jsonb, $EXP$Đáp án đúng là **A**: Cửa hàng bán lẻ, nhỏ. *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Bình Thuận)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'f787f004-ac2c-40ae-a709-ac22935bfd3d'::uuid, v_12g, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Bắc Giang

Nếu muốn trở thành kĩ thuật viên công nghệ thông tin để làm nghề sửa chữa và bảo trì máy tính, em nên lựa chọn ngành học nào sau đây ở bậc học tiếp theo?$QMD$,
    '[{"key":"A","text":"Thiết kế đồ họa."},{"key":"B","text":"Kĩ thuật máy tính."},{"key":"C","text":"Bảo mật hệ thống thông tin."},{"key":"D","text":"Công nghệ phần mềm."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('f787f004-ac2c-40ae-a709-ac22935bfd3d'::uuid, '{"answer":"B"}'::jsonb, $EXP$Đáp án đúng là **B**: Kĩ thuật máy tính. *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Bắc Giang)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'd515565b-957b-4e86-aa0f-34fba22a757d'::uuid, v_12g, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Bắc Ninh

Trong nhóm nghề dịch vụ và quản trị CNTT, nghề nào trong các phương án sau phối hợp với nhiều bộ phận khác để xây dựng hệ thống thông tin phù hợp với nhu cầu doanh nghiệp?$QMD$,
    '[{"key":"A","text":"Lập trình viên."},{"key":"B","text":"Phân tích hệ thống."},{"key":"C","text":"Quản trị cơ sở dữ liệu."},{"key":"D","text":"Kỹ thuật viên sửa máy."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('d515565b-957b-4e86-aa0f-34fba22a757d'::uuid, '{"answer":"B"}'::jsonb, $EXP$Đáp án đúng là **B**: Phân tích hệ thống. *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Bắc Ninh)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '44b0bef5-bfb2-481a-a3c5-3c92ce6e0ac0'::uuid, v_12g, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Bến Tre

Trong trường hợp máy tính không thể kết nối với internet, phương án nào dưới đây KHÔNG phải là một bước xử lý thông thường mà một kỹ thuật viên Công nghệ Thông tin nên thực hiện?$QMD$,
    '[{"key":"A","text":"Kiểm tra kết nối mạng."},{"key":"B","text":"Kiểm tra cài đặt IP."},{"key":"C","text":"Cài đặt lại hệ điều hành."},{"key":"D","text":"Liên hệ với nhà cung cấp dịch vụ mạng."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('44b0bef5-bfb2-481a-a3c5-3c92ce6e0ac0'::uuid, '{"answer":"C"}'::jsonb, $EXP$Đáp án đúng là **C**: Cài đặt lại hệ điều hành. *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Bến Tre)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '88292bad-4944-44cb-a20b-3d7fddce185f'::uuid, v_12g, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Trà Vinh

Một kỹ thuật viên giới thiệu quy trình thực hiện công việc liên quan đến lắp đặt mạng bao gồm các bước sau đây:
• Bước 1: Chuẩn bị cáp mạng và cổng Ethernet trên máy tính;
• Bước 2: Kết nối cáp mạng vào cổng Ethernet trên máy tính, đầu còn lại cắm vào cổng trên bộ định tuyến hoặc bộ chuyển mạch;
• Bước 3: Đảm bảo cáp mạng được cắm chặt vào cả hai thiết bị và đèn LED trên cổng Ethernet của máy tính sáng lên;
• Bước 4: Trên máy tính, thực hiện kiểm tra kết nối.
Kỹ thuật viên thực hiện quy trình trên nhằm mục đích gì sau đây?$QMD$,
    '[{"key":"A","text":"Cài đặt một trình duyệt web."},{"key":"B","text":"Thiết lập một máy chủ web."},{"key":"C","text":"Kết nối máy tính với mạng qua cáp Ethernet."},{"key":"D","text":"Chia sẻ máy in giữa các máy tính qua mạng LAN."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('88292bad-4944-44cb-a20b-3d7fddce185f'::uuid, '{"answer":"C"}'::jsonb, $EXP$Đáp án đúng là **C**: Kết nối máy tính với mạng qua cáp Ethernet. *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Trà Vinh)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '1ea5967e-cbc4-4eb7-a11c-35eac6e3f39d'::uuid, v_12g, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề tham khảo TN THPT 2025 (Mã 0529)

Người làm nghề sửa chữa và bảo trì máy tính phải có kiến thức về lĩnh vực nào sau đây?$QMD$,
    '[{"key":"A","text":"Cơ sở dữ liệu."},{"key":"B","text":"Phần cứng máy tính."},{"key":"C","text":"Lập trình nhúng."},{"key":"D","text":"An toàn thông tin."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('1ea5967e-cbc4-4eb7-a11c-35eac6e3f39d'::uuid, '{"answer":"B"}'::jsonb, $EXP$Đáp án đúng là **B**: Phần cứng máy tính. *(theo đáp án gốc từ Đề tham khảo TN THPT 2025 (Mã 0529))*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '8eabcc5a-f60c-4a7d-a786-71b1aa34b101'::uuid, v_12g, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Nam Định

Phương án nào sau đây nêu đúng chức năng nghề bảo mật hệ thống thông tin?$QMD$,
    '[{"key":"A","text":"Ngăn chặn truy cập trái phép, bảo vệ dữ liệu hệ thống."},{"key":"B","text":"Tổ chức sự kiện và quảng bá sản phẩm công nghệ."},{"key":"C","text":"Thiết kế giao diện và lập trình phần mềm ứng dụng."},{"key":"D","text":"Lập trình các trò chơi và phần mềm giải trí di động."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('8eabcc5a-f60c-4a7d-a786-71b1aa34b101'::uuid, '{"answer":"A"}'::jsonb, $EXP$Đáp án đúng là **A**: Ngăn chặn truy cập trái phép, bảo vệ dữ liệu hệ thống. *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Nam Định)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'e20d52ab-05eb-4647-af54-9568bc73a48e'::uuid, v_12g, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Đà Nẵng

Học sinh lớp 12 của trường THPT A đang tham gia buổi hội thảo hướng nghiệp để chuẩn bị định hướng chọn nghề ngành Công nghệ Thông tin (CNTT) trong tương lai. Mục tiêu nào cần được chú trọng hàng đầu trong buổi hội thảo hướng nghiệp này?$QMD$,
    '[{"key":"A","text":"Tham gia các buổi trò chuyện giải trí và giao lưu với sinh viên ngành CNTT."},{"key":"B","text":"Tạo mối quan hệ với các nhà tuyển dụng và nộp hồ sơ xin việc ngay tại hội thảo."},{"key":"C","text":"Tìm hiểu các kĩ năng cần thiết để tiếp cận và thành công trong ngành CNTT."},{"key":"D","text":"Thu thập các tài liệu quảng cáo từ các công ty CNTT tham gia hướng nghiệp."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('e20d52ab-05eb-4647-af54-9568bc73a48e'::uuid, '{"answer":"C"}'::jsonb, $EXP$Đáp án đúng là **C**: Tìm hiểu các kĩ năng cần thiết để tiếp cận và thành công trong ngành CNTT. *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Đà Nẵng)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'aa87f28f-66fc-4c37-a555-aa6a9ae1628f'::uuid, v_12g, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Quảng Nam

Ngành Công nghệ thông tin ở các trường đại học thường bao gồm những chuyên ngành nào sau đây?$QMD$,
    '[{"key":"A","text":"Nông nghiệp, Môi trường, Lâm nghiệp."},{"key":"B","text":"Kế toán, Tài chính, Marketing."},{"key":"C","text":"Quản trị kinh doanh, Du lịch, Khách sạn."},{"key":"D","text":"Lập trình, An toàn thông tin, Trí tuệ nhân tạo."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('aa87f28f-66fc-4c37-a555-aa6a9ae1628f'::uuid, '{"answer":"D"}'::jsonb, $EXP$Đáp án đúng là **D**: Lập trình, An toàn thông tin, Trí tuệ nhân tạo. *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Quảng Nam)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '60d7d095-04bb-41aa-a44f-11e93a7352e9'::uuid, v_12g, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Phú Yên

Nguyên nhân nào sau đây là lý do chính làm tăng nhu cầu tuyển dụng ngành bảo mật hệ thống thông tin?$QMD$,
    '[{"key":"A","text":"Sự phát triển của các thiết bị thông minh gia đình."},{"key":"B","text":"Tăng cường ứng dụng kỹ thuật số trong trường học."},{"key":"C","text":"Gia tăng các cuộc tấn công mạng quy mô toàn cầu."},{"key":"D","text":"Các công ty đầu tư nhiều hơn vào lĩnh vực phát triển AI."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('60d7d095-04bb-41aa-a44f-11e93a7352e9'::uuid, '{"answer":"C"}'::jsonb, $EXP$Đáp án đúng là **C**: Gia tăng các cuộc tấn công mạng quy mô toàn cầu. *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Phú Yên)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '547232b5-a7b7-47f6-a2d3-94b96b11eeb8'::uuid, v_12g, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Khánh Hòa

Kiến thức nào sau đây không được ngành "Quản trị và bảo trì hệ thống" cung cấp cho người học nhiều như những kiến thức còn lại?$QMD$,
    '[{"key":"A","text":"Xây dựng các ứng dụng thông qua mạng máy tính."},{"key":"B","text":"Phần mềm giám sát, phân tích trạng thái của mạng."},{"key":"C","text":"Cơ chế hoạt động của các giao thức mạng."},{"key":"D","text":"Nguyên lí và các thành phần của hệ điều hành."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('547232b5-a7b7-47f6-a2d3-94b96b11eeb8'::uuid, '{"answer":"A"}'::jsonb, $EXP$Đáp án đúng là **A**: Xây dựng các ứng dụng thông qua mạng máy tính. *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Khánh Hòa)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '49d9a1c9-81d5-4952-a2b7-ae811c981dc0'::uuid, v_12f_ict, NULL, 'true_false_group', 'van_dung', 'ict',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Lâm Đồng

Nhóm học sinh chủ nhiệm Câu lạc bộ (CLB) Tin học cần thiết kế website giới thiệu gồm ba trang: Giới thiệu, Hoạt động nổi bật, Thông báo sự kiện.
Trong lúc thảo luận, các học sinh đưa ra một số ý kiến sau:$QMD$,
    '[{"key":"a","text":"Trang Thông báo sự kiện chỉ hiển thị văn bản, không thể chèn hình ảnh hoặc video."},{"key":"b","text":"Có thể tạo ba trang này từ các mẫu (theme) có sẵn của phần mềm tạo trang web."},{"key":"c","text":"Trang Hoạt động nổi bật có thể hiển thị ảnh theo dạng trình chiếu (Slideshow) để người xem dễ theo dõi."},{"key":"d","text":"Để thu thập thông tin đăng ký tham gia sự kiện của các bạn học sinh trong trường, chỉ có thể sử dụng biểu mẫu (Forms) trên trang Thông báo sự kiện. Mã đề: 1504"}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('49d9a1c9-81d5-4952-a2b7-ae811c981dc0'::uuid, '{"b":true,"c":true,"a":false,"d":false}'::jsonb, $EXP$Đáp án chuẩn *(theo Đề thi thử TN THPT 2025 – Sở GD&ĐT Lâm Đồng)*:
- Ý **a)**: **Sai**
- Ý **b)**: **Đúng**
- Ý **c)**: **Đúng**
- Ý **d)**: **Sai**$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '54c123b4-20e9-46cf-ad52-826fe5880bd6'::uuid, v_12f_ict, NULL, 'true_false_group', 'van_dung', 'ict',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Bắc Ninh

Nhóm của Mai được giao nhiệm vụ xây dựng một trang web hướng dẫn học trực tuyến các môn Toán, Văn và Tiếng Anh. Trang web có video, tài liệu đính kèm và các nút điều hướng giữa các môn học. Nhóm đã tập trung họp và thảo luận, có một số ý kiến cho rằng:$QMD$,
    '[{"key":"a","text":"Trong một trang web, phần đầu trang thường được dùng để hiển thị phần điều hướng, logo, tiêu đề trang."},{"key":"b","text":"Định dạng font chữ trong trang web ảnh hưởng chủ yếu đến tốc độ xuất bản nội dung."},{"key":"c","text":"Lí do cần phân chia rõ các phần như tiêu đề, nội dung chính, chân trang trong một website là để bố cục rõ ràng, người dùng dễ tìm kiếm thông tin."},{"key":"d","text":"Muốn người dùng dễ truy cập từng môn học, nhóm của Mai nên chèn video hướng dẫn trong tất cả các trang mà không cần tạo mục lục liên kết trên Trang chủ hoặc menu điều hướng."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('54c123b4-20e9-46cf-ad52-826fe5880bd6'::uuid, '{"a":true,"c":true,"b":false,"d":false}'::jsonb, $EXP$Đáp án chuẩn *(theo Đề thi thử TN THPT 2025 – Sở GD&ĐT Bắc Ninh)*:
- Ý **a)**: **Đúng**
- Ý **b)**: **Sai**
- Ý **c)**: **Đúng**
- Ý **d)**: **Sai**$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'df649d80-662e-4730-a696-cefe4afbaa28'::uuid, v_12f_ict, NULL, 'true_false_group', 'van_dung', 'ict',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Thừa Thiên Huế

Một nhóm bạn học sinh muốn sử dụng phần mềm tạo trang web để tạo website giới thiệu về các địa điểm du lịch làng nghề nổi tiếng của thành phố Huế gồm 3 trang: Trang chủ, Giới thiệu, Liên hệ. Nhóm bạn muốn tạo phần đầu trang có biểu ngữ, logo và thanh điều hướng để liên kết các trang web trong website với nhau. Một bạn trong nhóm có một vài nhận xét sau:$QMD$,
    '[{"key":"a","text":"Sau khi hoàn thành, có thể xuất bản website ra một địa chỉ trên Internet để mọi người có thể xem được."},{"key":"b","text":"Có thể tự thiết kế phần đầu trang hoặc sử dụng các theme (mẫu) có sẵn."},{"key":"c","text":"Thanh điều hướng chỉ chứa trong trang chủ mà không có trong trang khác của một website."},{"key":"d","text":"Khi cần đăng một bức ảnh về địa điểm du lịch làng nghề nổi tiếng của thành phố Huế lên trang web, bạn chỉ được sử dụng ảnh có định dạng jpg, ngoài ra không được sử dụng các định dạng ảnh khác."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('df649d80-662e-4730-a696-cefe4afbaa28'::uuid, '{"a":true,"b":true,"c":false,"d":false}'::jsonb, $EXP$Đáp án chuẩn *(theo Đề thi thử TN THPT 2025 – Sở GD&ĐT Thừa Thiên Huế)*:
- Ý **a)**: **Đúng**
- Ý **b)**: **Đúng**
- Ý **c)**: **Sai**
- Ý **d)**: **Sai**$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '8ac1311a-01cb-459e-ae12-eb2d9cb75240'::uuid, v_12f_ict, NULL, 'true_false_group', 'van_dung', 'ict',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Bắc Giang

Trong một buổi học Tin học, cô giáo giao cho nhóm của Lan nhiệm vụ tạo một website giới thiệu về trường học của mình. Nhóm bạn Lan đã tìm hiểu và sử dụng một phần mềm tạo website trực tuyến với nhiều mẫu thiết kế có sẵn. Trong quá trình làm việc, các bạn đã thảo luận với nhau về một số đặc điểm và chức năng của phần mềm như dưới đây. Theo em các ý kiến này là đúng hay sai?$QMD$,
    '[{"key":"a","text":"Tất cả các phần mềm tạo website đều yêu cầu trả phí mới sử dụng được."},{"key":"b","text":"Muốn tăng tính trực quan, có thể sử dụng thanh trượt để hiển thị các tùy chọn như hình ảnh, video,."},{"key":"c","text":"Mỗi trang web chỉ có một phần chân trang giống nhau trong toàn bộ website."},{"key":"d","text":"Khi tạo bài viết, có thể sử dụng các khối mẫu có sẵn để kết hợp và trình bày nội dung."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('8ac1311a-01cb-459e-ae12-eb2d9cb75240'::uuid, '{"b":true,"d":true,"a":false,"c":false}'::jsonb, $EXP$Đáp án chuẩn *(theo Đề thi thử TN THPT 2025 – Sở GD&ĐT Bắc Giang)*:
- Ý **a)**: **Sai**
- Ý **b)**: **Đúng**
- Ý **c)**: **Sai**
- Ý **d)**: **Đúng**$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'a515699c-647e-4cb3-a8ee-93456e4927f5'::uuid, v_12f_ict, NULL, 'true_false_group', 'van_dung', 'ict',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Bến Tre

Trong một khóa học về công nghệ thông tin, các sinh viên được hướng dẫn thực hành sử dụng phần mềm tạo trang web để thiết kế một trang web cá nhân. Mỗi sinh viên sẽ tạo cho mình một trang web đơn giản giới thiệu về sở thích, kỹ năng và các dự án của mình. Trong buổi thực hành, các sinh viên đã thảo luận, chia sẻ ý kiến về quy trình thiết kế và những thách thức mà họ gặp phải.$QMD$,
    '[{"key":"a","text":"Phần mềm tạo trang web cung cấp các mẫu và giao diện người dùng thân thiện, giúp sinh viên dễ dàng tạo ra trang web mà không cần kiến thức lập trình."},{"key":"b","text":"Sinh viên không cần phải quan tâm đến kích thước hình ảnh khi tải lên trang web, vì phần mềm sẽ tự động điều chỉnh kích thước cho phù hợp."},{"key":"c","text":"Các sinh viên không cần phải kiểm tra tính tương thích của trang web với các trình duyệt khác nhau vì phần mềm tự động đảm bảo điều này."},{"key":"d","text":"Để tạo trải nghiệm người dùng tốt hơn, sinh viên nên chú ý đến cách bố trí nội dung và dễ dàng điều hướng của trang web."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('a515699c-647e-4cb3-a8ee-93456e4927f5'::uuid, '{"a":true,"d":true,"b":false,"c":false}'::jsonb, $EXP$Đáp án chuẩn *(theo Đề thi thử TN THPT 2025 – Sở GD&ĐT Bến Tre)*:
- Ý **a)**: **Đúng**
- Ý **b)**: **Sai**
- Ý **c)**: **Sai**
- Ý **d)**: **Đúng**$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '48d2aa16-89c8-4550-a152-62ed13a124cb'::uuid, v_12f_ict, NULL, 'true_false_group', 'van_dung', 'ict',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Quảng Bình

Lớp tổ chức cuộc thi "Rác thải tái chế". Cô giáo muốn xây dựng một website có màu chủ đạo là
màu xanh lá cây. Trang chủ sẽ có một poster phát động cuộc thi và một liên kết đến tệp văn bản dạng .pdf
về thể lệ cuộc thi. Thanh điều hướng sẽ có các mục tương ứng với ba hình thức bài dự thi "Tranh vẽ",
"Video", "Bài viết". Khi nháy chuột vào các mục sẽ chuyển đến trang web đăng bài dự thi tương ứng.
Ngoài ra, có một mục "Ý kiến" để cô giáo nhận góp ý kiến về thể lệ cuộc thi. Nội dung góp ý có thể gồm
nhiều ý kiến đề xuất.
Một số ý kiến về thiết kế website khi họp với cả lớp được nêu ra như sau:$QMD$,
    '[{"key":"a","text":"Một số phần mềm thiết kế website miễn phí cũng có sẵn màu web có màu xanh lá cây."},{"key":"b","text":"Thanh điều hướng có thể thiết kế các mục \"Giới thiệu\", \"Tranh vẽ\", \"Video\", \"Bài viết\", \"Ý kiến\"."},{"key":"c","text":"Tại trang chủ, nếu đã dùng tính năng chèn ảnh để đưa poster phát động cuộc thi, khi đó không thể chèn thêm liên kết để mở tệp văn bản .pdf. Do đó, thể lệ cuộc thi cần chèn vào một trang web khác trang chủ."},{"key":"d","text":"Để nhận ý kiến đóng góp, cần tạo một trang web và chèn vào một biểu mẫu. Ô văn bản nhập tên, ngày sinh của bạn góp ý kiến kiểu ô văn bản ngắn chỉ nhập được một dòng. Ô văn bản nhập nội dung góp ý phải ô văn bản cho phép nhập nhiều dòng."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('48d2aa16-89c8-4550-a152-62ed13a124cb'::uuid, '{"a":true,"b":true,"d":true,"c":false}'::jsonb, $EXP$Đáp án chuẩn *(theo Đề thi thử TN THPT 2025 – Sở GD&ĐT Quảng Bình)*:
- Ý **a)**: **Đúng**
- Ý **b)**: **Đúng**
- Ý **c)**: **Sai**
- Ý **d)**: **Đúng**$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '538cfb2e-1b30-4c31-a380-749cac5d2142'::uuid, v_12f_ict, NULL, 'mcq', 'biet', 'ict',
    $QMD$> 🏛️ **Nguồn:** Hướng dẫn ôn thi TN THPT môn Tin học – NXBGDVN

Phần mềm nào sau đây là công cụ phổ biến hỗ trợ tạo trang web nhanh theo cách kéo – thả khối mẫu (không cần viết toàn bộ mã HTML/CSS thủ công)?$QMD$,
    '[{"key":"A","text":"Mobirise và Google Sites"},{"key":"B","text":"Microsoft Excel và Calculator"},{"key":"C","text":"Audacity và VLC Media Player"},{"key":"D","text":"HeidiSQL và MySQL Server"}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('538cfb2e-1b30-4c31-a380-749cac5d2142'::uuid, '{"answer":"A"}'::jsonb, $EXP$Mobirise (phần mềm cài trên máy) và Google Sites (nền tảng trực tuyến) đều là các công cụ tạo trang web kéo – thả phổ biến trong Tin học 12 ICT.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '5d052ea6-305d-474b-ac60-5dd1709c12bf'::uuid, v_12f_ict, NULL, 'mcq', 'biet', 'ict',
    $QMD$> 🏛️ **Nguồn:** Hướng dẫn ôn thi TN THPT môn Tin học – NXBGDVN

Trong cấu trúc một trang web chuẩn, **Thanh điều hướng (Navigation Bar / Menu)** có chức năng chính là gì?$QMD$,
    '[{"key":"A","text":"Chứa toàn bộ văn bản chi tiết của các bài viết."},{"key":"B","text":"Giúp người dùng di chuyển nhanh giữa các trang con của website."},{"key":"C","text":"Lưu trữ cơ sở dữ liệu mật khẩu của máy chủ."},{"key":"D","text":"Thay thế hoàn toàn phần chân trang (Footer)."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('5d052ea6-305d-474b-ac60-5dd1709c12bf'::uuid, '{"answer":"B"}'::jsonb, $EXP$Thanh điều hướng (Menu) chứa các liên kết chính tới Trang chủ và các trang con, giúp người xem dễ dàng chuyển trang.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '1a6de1ce-340c-4a6c-ae1b-cf5a168e2386'::uuid, v_12f_ict, NULL, 'mcq', 'biet', 'ict',
    $QMD$> 🏛️ **Nguồn:** Hướng dẫn ôn thi TN THPT môn Tin học – NXBGDVN

Phần **Chân trang (Footer)** của một website thường chứa thông tin nào sau đây?$QMD$,
    '[{"key":"A","text":"Thông tin bản quyền, địa chỉ liên hệ, email và liên kết nhanh."},{"key":"B","text":"Tiêu đề lớn nhất của từng bài viết mới đăng."},{"key":"C","text":"Mã nguồn biên dịch của trình duyệt web."},{"key":"D","text":"Danh sách mật khẩu đăng nhập của quản trị viên."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('1a6de1ce-340c-4a6c-ae1b-cf5a168e2386'::uuid, '{"answer":"A"}'::jsonb, $EXP$Footer đặt ở cuối trang, thường trình bày bản quyền, địa chỉ, số điện thoại liên hệ, bản đồ hoặc các liên kết mạng xã hội.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '2c0aabf9-9f48-4c2f-a568-b9ce19823d78'::uuid, v_12f_ict, NULL, 'mcq', 'hieu', 'ict',
    $QMD$> 🏛️ **Nguồn:** Hướng dẫn ôn thi TN THPT môn Tin học – NXBGDVN

Trong phần mềm tạo trang web, bước nào nên thực hiện **đầu tiên** trước khi kéo – thả các khối giao diện?$QMD$,
    '[{"key":"A","text":"Xuất bản ngay trang trắng lên Internet."},{"key":"B","text":"Xác định mục tiêu, lập sơ đồ cấu trúc trang (sitemap) và chuẩn bị tư liệu ảnh/văn bản."},{"key":"C","text":"Mua tên miền quốc tế đắt nhất trước khi có nội dung."},{"key":"D","text":"Xóa toàn bộ phần đầu trang và chân trang mặc định."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('2c0aabf9-9f48-4c2f-a568-b9ce19823d78'::uuid, '{"answer":"B"}'::jsonb, $EXP$Lập dàn ý cấu trúc trang (Trang chủ, Giới thiệu, Hoạt động, Liên hệ) và chuẩn bị sẵn tư liệu giúp thiết kế đồng bộ, tiết kiệm thời gian.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '16d25025-6b2e-4219-a61e-0226d0abb0b4'::uuid, v_12f_ict, NULL, 'mcq', 'biet', 'ict',
    $QMD$> 🏛️ **Nguồn:** Hướng dẫn ôn thi TN THPT môn Tin học – NXBGDVN

Khi tạo trang **Liên hệ / Đăng kí tham gia CLB** trên Google Sites hoặc Mobirise, thành phần nào phù hợp nhất để thu thập thông tin học sinh?$QMD$,
    '[{"key":"A","text":"Khối Biểu mẫu (Form / Google Forms)"},{"key":"B","text":"Khối Trình chiếu ảnh (Slider)"},{"key":"C","text":"Khối Đường kẻ phân cách (Divider)"},{"key":"D","text":"Khối Chân trang (Footer)"}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('16d25025-6b2e-4219-a61e-0226d0abb0b4'::uuid, '{"answer":"A"}'::jsonb, $EXP$Biểu mẫu (Form) cho phép người truy cập nhập họ tên, lớp, email, góp ý và gửi trực tiếp về cho quản trị viên.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '3a0a0551-31c4-440b-a7bc-3e8096918d53'::uuid, v_12f_ict, NULL, 'mcq', 'hieu', 'ict',
    $QMD$> 🏛️ **Nguồn:** Hướng dẫn ôn thi TN THPT môn Tin học – NXBGDVN

Ưu điểm chính của việc nhúng video YouTube bằng **liên kết (URL / iframe)** vào trang web so với tải trực tiếp tệp video dung lượng lớn lên máy chủ web là gì?$QMD$,
    '[{"key":"A","text":"Giúp trang web nhẹ hơn, tải nhanh hơn và không tốn dung lượng lưu trữ của website."},{"key":"B","text":"Video sẽ tự động phát được ngay cả khi máy tính ngắt kết nối Internet."},{"key":"C","text":"Không cần tôn trọng bản quyền của tác giả video."},{"key":"D","text":"Giúp tự động dịch video sang mọi ngôn ngữ."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('3a0a0551-31c4-440b-a7bc-3e8096918d53'::uuid, '{"answer":"A"}'::jsonb, $EXP$Nhúng qua URL/iframe giúp tiết kiệm dung lượng lưu trữ, tận dụng máy chủ phát video tốc độ cao của YouTube và tối ưu tốc độ tải trang.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '033ca3f9-2057-4f08-a04a-dff9003326f2'::uuid, v_12f_ict, NULL, 'mcq', 'hieu', 'ict',
    $QMD$> 🏛️ **Nguồn:** Hướng dẫn ôn thi TN THPT môn Tin học – NXBGDVN

Trước khi bấm nút **Xuất bản (Publish)** một website lên Internet, việc sử dụng chế độ **Xem trước (Preview)** trên máy tính và điện thoại có tác dụng gì?$QMD$,
    '[{"key":"A","text":"Kiểm tra bố cục hiển thị đáp ứng (responsive), cỡ chữ và các liên kết hoạt động đúng trên nhiều kích thước màn hình."},{"key":"B","text":"Tự động tăng thứ hạng trang web lên top 1 Google."},{"key":"C","text":"Nén toàn bộ website thành tệp hình ảnh PNG."},{"key":"D","text":"Tự động dịch trang web sang tiếng Anh."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('033ca3f9-2057-4f08-a04a-dff9003326f2'::uuid, '{"answer":"A"}'::jsonb, $EXP$Xem trước trên các khung hình Desktop / Tablet / Mobile giúp phát hiện lỗi tràn chữ, vỡ bố cục hoặc liên kết hỏng trước khi công khai.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '995e53cc-194d-4c3c-aef8-e323f2d4ad96'::uuid, v_12f_ict, NULL, 'mcq', 'biet', 'ict',
    $QMD$> 🏛️ **Nguồn:** Hướng dẫn ôn thi TN THPT môn Tin học – NXBGDVN

Trong Mobirise, để thêm một khối nội dung mới (như thư viện ảnh, danh sách bài viết, biểu mẫu) vào trang web, thao tác đúng là:$QMD$,
    '[{"key":"A","text":"Nhấn nút dấu cộng (+) \"Add Block to Page\" và kéo khối mẫu thả vào vị trí mong muốn."},{"key":"B","text":"Nhấn phím Delete để mở thư viện khối."},{"key":"C","text":"Đóng phần mềm và mở tệp ảnh bằng Paint."},{"key":"D","text":"Chạy câu lệnh SQL CREATE TABLE."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('995e53cc-194d-4c3c-aef8-e323f2d4ad96'::uuid, '{"answer":"A"}'::jsonb, $EXP$Mobirise xây dựng trang theo từng khối (Block): bấm nút `+` để chọn khối từ danh mục rồi kéo thả vào trang.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '0ca127d9-7f7f-43f0-a0af-1df563f6853f'::uuid, v_12f_ict, NULL, 'mcq', 'biet', 'ict',
    $QMD$> 🏛️ **Nguồn:** Hướng dẫn ôn thi TN THPT môn Tin học – NXBGDVN

Trong phần mềm tạo trang web, **Theme (Chủ đề / Mẫu giao diện)** quy định những yếu tố nào sau đây?$QMD$,
    '[{"key":"A","text":"Bảng màu chủ đạo, kiểu phông chữ và phong cách trình bày thống nhất cho toàn website."},{"key":"B","text":"Tốc độ đường truyền cáp quang của người xem."},{"key":"C","text":"Dung lượng ổ cứng máy tính cá nhân."},{"key":"D","text":"Quyền sở hữu bản quyền toàn bộ hình ảnh trên Internet."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('0ca127d9-7f7f-43f0-a0af-1df563f6853f'::uuid, '{"answer":"A"}'::jsonb, $EXP$Theme giúp đồng bộ hóa màu sắc, phông chữ và kiểu nút bấm trên tất cả các trang con, tạo tính thẩm mỹ chuyên nghiệp.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '6eb54091-c141-4e4d-aa9a-e61f420cb5e5'::uuid, v_12f_ict, NULL, 'mcq', 'hieu', 'ict',
    $QMD$> 🏛️ **Nguồn:** Hướng dẫn ôn thi TN THPT môn Tin học – NXBGDVN

Khi tạo website giới thiệu danh lam thắng cảnh địa phương bằng Google Sites, thao tác nào giúp người dùng xem danh sách ảnh gọn đẹp theo dạng trượt ngang?$QMD$,
    '[{"key":"A","text":"Chèn thành phần Băng chuyền hình ảnh (Image Carousel)."},{"key":"B","text":"Chèn hộp văn bản trống rồi gõ tên tệp ảnh."},{"key":"C","text":"Dán đường dẫn ổ đĩa C:\\Users\\... vào trang web."},{"key":"D","text":"Chèn đường kẻ ngang liên tiếp."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('6eb54091-c141-4e4d-aa9a-e61f420cb5e5'::uuid, '{"answer":"A"}'::jsonb, $EXP$Image Carousel (Băng chuyền hình ảnh) cho phép hiển thị nhiều bức ảnh đẹp trong một khung trượt gọn gàng.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'c0c587d5-9dbf-4ac1-a8b2-3c67b9966968'::uuid, v_12f_ict, NULL, 'mcq', 'hieu', 'ict',
    $QMD$> 🏛️ **Nguồn:** Hướng dẫn ôn thi TN THPT môn Tin học – NXBGDVN

Phát biểu nào sau đây **SAI** khi thiết kế và sử dụng hình ảnh trên website?$QMD$,
    '[{"key":"A","text":"Nên tối ưu kích thước ảnh vừa phải để trang web tải nhanh."},{"key":"B","text":"Có thể sử dụng hình ảnh tự chụp hoặc ảnh có giấy phép sử dụng miễn phí/ghi nguồn rõ ràng."},{"key":"C","text":"Mọi hình ảnh tìm thấy trên Google đều có thể sao chép đăng lên website thương mại mà không cần quan tâm bản quyền."},{"key":"D","text":"Nên thêm chú thích rõ ràng cho hình ảnh minh họa nội dung."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('c0c587d5-9dbf-4ac1-a8b2-3c67b9966968'::uuid, '{"answer":"C"}'::jsonb, $EXP$Hình ảnh trên Internet vẫn được bảo hộ bản quyền; cần dùng ảnh tự chụp, ảnh có giấy phép mở (Creative Commons) hoặc xin phép/ghi nguồn.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'd6c95c27-0012-4097-aa91-c09f6ea88164'::uuid, v_12f_ict, NULL, 'mcq', 'biet', 'ict',
    $QMD$> 🏛️ **Nguồn:** Hướng dẫn ôn thi TN THPT môn Tin học – NXBGDVN

Trong Google Sites, để đưa website vừa thiết kế lên Internet cho mọi người cùng xem qua một đường link công khai, ta chọn chức năng nào?$QMD$,
    '[{"key":"A","text":"Publish (Công bố / Xuất bản)"},{"key":"B","text":"Undo (Hoàn tác)"},{"key":"C","text":"Duplicate Page (Nhân bản trang)"},{"key":"D","text":"Hide from Navigation (Ẩn khỏi thanh điều hướng)"}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('d6c95c27-0012-4097-aa91-c09f6ea88164'::uuid, '{"answer":"A"}'::jsonb, $EXP$Chức năng `Publish` (Xuất bản) công khai trang web lên địa chỉ URL để người khác có thể truy cập qua trình duyệt.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'a5e3eaae-4286-4222-a657-01b14c690f27'::uuid, v_12f_ict, NULL, 'mcq', 'hieu', 'ict',
    $QMD$> 🏛️ **Nguồn:** Hướng dẫn ôn thi TN THPT môn Tin học – NXBGDVN

Trong Mobirise, khi chọn xuất bản (Publish) vào một thư mục trên máy tính cá nhân (**Local drive folder**), tệp nào là trang chủ mặc định được tạo ra?$QMD$,
    '[{"key":"A","text":"index.html"},{"key":"B","text":"main.docx"},{"key":"C","text":"setup.exe"},{"key":"D","text":"database.sql"}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('a5e3eaae-4286-4222-a657-01b14c690f27'::uuid, '{"answer":"A"}'::jsonb, $EXP$Khi xuất bản trang web tĩnh ra thư mục máy tính, tệp trang chủ chuẩn luôn có tên là `index.html` kèm thư mục `assets/` chứa CSS, ảnh và JS.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '07b90bb2-4cb3-45bb-a573-9ddb3e31fe80'::uuid, v_12f_ict, NULL, 'mcq', 'biet', 'ict',
    $QMD$> 🏛️ **Nguồn:** Hướng dẫn ôn thi TN THPT môn Tin học – NXBGDVN

Thành phần nào trên đầu trang web (Header) giúp người dùng nhận diện nhanh thương hiệu của nhà trường hoặc câu lạc bộ?$QMD$,
    '[{"key":"A","text":"Logo và tên trang web (Banner/Brand)"},{"key":"B","text":"Bản đồ địa chỉ ở cuối trang"},{"key":"C","text":"Ô nhập mật khẩu quản trị"},{"key":"D","text":"Dòng thông báo lỗi 404"}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('07b90bb2-4cb3-45bb-a573-9ddb3e31fe80'::uuid, '{"answer":"A"}'::jsonb, $EXP$Phần Header đặt ở đầu trang luôn nổi bật với Logo, tên đơn vị và khẩu hiệu nhận diện.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'c74541c5-5952-4791-a75e-fc6b613414fd'::uuid, v_12f_ict, NULL, 'mcq', 'hieu', 'ict',
    $QMD$> 🏛️ **Nguồn:** Hướng dẫn ôn thi TN THPT môn Tin học – NXBGDVN

Điểm khác biệt chính giữa trang web được tạo từ **phần mềm tạo web ngoại tuyến** (như Mobirise) và **nền tảng trực tuyến** (như Google Sites) là gì?$QMD$,
    '[{"key":"A","text":"Mobirise xuất ra bộ mã HTML/CSS tĩnh lưu trên máy tính rồi tải lên máy chủ lưu trữ; Google Sites chỉnh sửa và lưu trữ trực tiếp trên đám mây Google."},{"key":"B","text":"Google Sites không thể chèn được hình ảnh và video."},{"key":"C","text":"Mobirise chỉ chạy được trên điện thoại di động."},{"key":"D","text":"Cả hai đều không thể tạo được trang con."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('c74541c5-5952-4791-a75e-fc6b613414fd'::uuid, '{"answer":"A"}'::jsonb, $EXP$Mobirise tạo dự án cục bộ trên máy tính và xuất bộ tệp HTML/CSS tĩnh; Google Sites hoạt động hoàn toàn trên trình duyệt và lưu trữ trực tiếp trên Google Drive/Cloud.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '722c4d87-209b-4347-ae53-8fab2e088ec5'::uuid, v_12f_ict, NULL, 'mcq', 'van_dung', 'ict',
    $QMD$> 🏛️ **Nguồn:** Hướng dẫn ôn thi TN THPT môn Tin học – NXBGDVN

Nhóm học sinh thiết kế website gồm 4 trang: *Trang chủ, Giới thiệu, Hoạt động, Liên hệ*. Để người dùng đang đọc trang *Hoạt động* có thể quay lại *Trang chủ* chỉ bằng 1 cú nhấp chuột, cách thiết kế hợp lí nhất là:$QMD$,
    '[{"key":"A","text":"Đặt thanh điều hướng (Menu) cố định ở phần đầu tất cả các trang con kèm liên kết trên Logo về Trang chủ."},{"key":"B","text":"Chỉ đặt thanh điều hướng ở riêng Trang chủ, các trang con để trống."},{"key":"C","text":"Yêu cầu người dùng gõ lại địa chỉ trang chủ vào trình duyệt mỗi lần muốn quay lại."},{"key":"D","text":"Xóa bỏ 3 trang con và dồn toàn bộ nội dung vào một trang duy nhất dài vô hạn."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('722c4d87-209b-4347-ae53-8fab2e088ec5'::uuid, '{"answer":"A"}'::jsonb, $EXP$Thanh điều hướng nhất quán ở mọi trang con và Logo liên kết về Trang chủ là nguyên tắc thiết kế trải nghiệm người dùng (UX) cơ bản.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '2a880781-a4c5-4c1b-ad24-63a78fcc50b8'::uuid, v_12f_ict, NULL, 'mcq', 'biet', 'ict',
    $QMD$> 🏛️ **Nguồn:** Hướng dẫn ôn thi TN THPT môn Tin học – NXBGDVN

Trong thiết kế trang web, việc sử dụng **nút kêu gọi hành động (Call-to-Action Button)** như *"Đăng kí ngay"*, *"Xem chi tiết"* có mục đích gì?$QMD$,
    '[{"key":"A","text":"Hướng dẫn và thu hút người dùng nhấp vào hành động quan trọng mà trang web mong muốn."},{"key":"B","text":"Làm chậm tốc độ tải trang để người dùng ở lại lâu hơn."},{"key":"C","text":"Ẩn toàn bộ nội dung văn bản trên trang."},{"key":"D","text":"Thay thế tên miền của website."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('2a880781-a4c5-4c1b-ad24-63a78fcc50b8'::uuid, '{"answer":"A"}'::jsonb, $EXP$Nút CTA nổi bật giúp dẫn dắt người xem đi tới liên kết đăng kí, tải tài liệu hoặc xem chi tiết dễ dàng hơn.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '5c791938-c732-4540-ae19-92669dd401a7'::uuid, v_12f_ict, NULL, 'mcq', 'hieu', 'ict',
    $QMD$> 🏛️ **Nguồn:** Hướng dẫn ôn thi TN THPT môn Tin học – NXBGDVN

Để trang web giới thiệu Trường THPT Trần Phú hiển thị được vị trí bản đồ thực tế giúp phụ huynh dễ tìm đường, ta nên dùng tính năng nào của phần mềm tạo web?$QMD$,
    '[{"key":"A","text":"Chèn khối Bản đồ (Google Maps Embed)."},{"key":"B","text":"Chèn khối Âm thanh (Audio)."},{"key":"C","text":"Chèn khối Bảng giá (Pricing Table)."},{"key":"D","text":"Chèn khối Đếm ngược (Countdown)."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('5c791938-c732-4540-ae19-92669dd401a7'::uuid, '{"answer":"A"}'::jsonb, $EXP$Khối nhúng Google Maps hiển thị bản đồ tương tác (phóng to, thu nhỏ, chỉ đường) ngay trên trang Liên hệ.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'fa0c9986-0339-46ea-a8db-63af10cba2af'::uuid, v_12f_cs, NULL, 'mcq', 'biet', 'cs',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Bình Phước

Mục tiêu của AI giúp máy tính có khả năng nào dưới đây?$QMD$,
    '[{"key":"A","text":"Tốc độ tính toán nhanh."},{"key":"B","text":"Trí tuệ như con người."},{"key":"C","text":"Khả năng lưu dữ liệu lớn."},{"key":"D","text":"Xử lý dữ liệu chính xác."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('fa0c9986-0339-46ea-a8db-63af10cba2af'::uuid, '{"answer":"B"}'::jsonb, $EXP$Đáp án đúng là **B**: Trí tuệ như con người. *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Bình Phước)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '41b6f20b-4573-45d9-ad86-88311c2acf42'::uuid, v_12f_cs, NULL, 'mcq', 'biet', 'cs',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Phú Yên

Điều nào sau đây không phải là đặc trưng của hệ thống AI hiện tại?$QMD$,
    '[{"key":"A","text":"Phát triển cảm xúc như con người."},{"key":"B","text":"Học từ dữ liệu lớn."},{"key":"C","text":"Tự động hóa quy trình công việc."},{"key":"D","text":"Thực hiện phân tích và suy luận logic."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('41b6f20b-4573-45d9-ad86-88311c2acf42'::uuid, '{"answer":"A"}'::jsonb, $EXP$Đáp án đúng là **A**: Phát triển cảm xúc như con người. *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Phú Yên)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '8acb8dd9-af82-4cad-adb1-4a2d898e3761'::uuid, v_12f_cs, NULL, 'mcq', 'biet', 'cs',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Nghệ An

Lĩnh vực nào sau đây không thuộc lĩnh vực nghiên cứu phát phiển AI?$QMD$,
    '[{"key":"A","text":"Xử lý ngôn ngữ tự nhiên."},{"key":"B","text":"Thị giác máy tính."},{"key":"C","text":"Hệ thống nhúng."},{"key":"D","text":"Học máy."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('8acb8dd9-af82-4cad-adb1-4a2d898e3761'::uuid, '{"answer":"C"}'::jsonb, $EXP$Đáp án đúng là **C**: Hệ thống nhúng. *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Nghệ An)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '238fc97f-35ff-4392-a8a4-5e84d5f2af78'::uuid, v_12f_cs, NULL, 'mcq', 'biet', 'cs',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Quảng Nam

Lĩnh vực nào dưới đây nghiên cứu cách máy tính và con người giao tiếp với nhau?$QMD$,
    '[{"key":"A","text":"Thị giác máy tính."},{"key":"B","text":"Học máy."},{"key":"C","text":"AI tạo sinh."},{"key":"D","text":"Xử lý ngôn ngữ tự nhiên."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('238fc97f-35ff-4392-a8a4-5e84d5f2af78'::uuid, '{"answer":"D"}'::jsonb, $EXP$Đáp án đúng là **D**: Xử lý ngôn ngữ tự nhiên. *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Quảng Nam)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'e0790e95-8937-4246-aae7-78edc146dea5'::uuid, v_12f_cs, NULL, 'mcq', 'biet', 'cs',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Thừa Thiên Huế

Chọn phương án ĐÚNG để mô tả về công việc cho người làm trong ngành trí tuệ nhân tạo và học máy?$QMD$,
    '[{"key":"A","text":"Nhân viên kinh doanh."},{"key":"B","text":"Nhà nghiên cứu AI/ML (Machine Learning)."},{"key":"C","text":"Chuyên viên kiểm thử phần mềm."},{"key":"D","text":"Kỹ sư phần cứng."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('e0790e95-8937-4246-aae7-78edc146dea5'::uuid, '{"answer":"B"}'::jsonb, $EXP$Đáp án đúng là **B**: Nhà nghiên cứu AI/ML (Machine Learning). *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Thừa Thiên Huế)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'bc8c8f11-dedd-4f34-a380-265adc643e3b'::uuid, v_12f_cs, NULL, 'true_false_group', 'van_dung', 'cs',
    $QMD$> 🏛️ **Nguồn:** Đề tham khảo TN THPT 2025 (Mã 0529)

Một quỹ đầu tư (sau đây gọi tắt là Quỹ) muốn xây dựng mô hình học máy để tự động hóa việc ra quyết định mua hoặc bán cổ phiếu. Quỹ tiến hành tổng hợp các tin tức trên báo chí và bài đăng trên mạng xã hội liên quan đến các công ty có niêm yết cổ phiếu. Sau đó, mỗi mẫu dữ liệu (tin tức, bài đăng) sẽ được gán nhãn là “tích cực” hoặc “tiêu cực”. Dữ liệu sau gán nhãn được tổng hợp để huấn luyện mô hình. Cuối cùng, kết quả dự đoán của mô hình sẽ được sử dụng để hỗ trợ Quỹ nhanh chóng ra quyết định mua hoặc bán cổ phiếu. Sau khi tìm hiểu về mô hình trên, một số nhân sự của Quỹ đưa ra các nhận định sau:$QMD$,
    '[{"key":"a","text":"Mô hình học máy trong tình huống này thể hiện khả năng hiểu ngôn ngữ của Trí tuệ nhân tạo."},{"key":"b","text":"Phải sử dụng phương pháp Học không giám sát để huấn luyện mô hình học máy nói trên."},{"key":"c","text":"Cần phải sử dụng toàn bộ các tin tức và bài đăng đã thu thập để làm tập dữ liệu huấn luyện cho mô hình."},{"key":"d","text":"Sau khi triển khai, mô hình có thể được đánh giá chất lượng bằng lợi nhuận giao dịch thực tế của Quỹ."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('bc8c8f11-dedd-4f34-a380-265adc643e3b'::uuid, '{"a":true,"d":true,"b":false,"c":false}'::jsonb, $EXP$Đáp án chuẩn *(theo Đề tham khảo TN THPT 2025 (Mã 0529))*:
- Ý **a)**: **Đúng**
- Ý **b)**: **Sai**
- Ý **c)**: **Sai**
- Ý **d)**: **Đúng**$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '773e61a6-65eb-4cd3-a712-13709b3615f8'::uuid, v_12f_cs, NULL, 'mcq', 'biet', 'cs',
    $QMD$> 🏛️ **Nguồn:** Hướng dẫn ôn thi TN THPT môn Tin học – NXBGDVN

**Học máy (Machine Learning)** là lĩnh vực nghiên cứu và phát triển các:$QMD$,
    '[{"key":"A","text":"thuật toán và mô hình cho phép máy tính học từ dữ liệu để giải quyết vấn đề."},{"key":"B","text":"thiết bị phần cứng thay thế hoàn toàn bộ vi xử lí CPU."},{"key":"C","text":"ngôn ngữ đánh dấu trang web thay thế HTML và CSS."},{"key":"D","text":"giao thức định tuyến gói tin trong mạng máy tính."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('773e61a6-65eb-4cd3-a712-13709b3615f8'::uuid, '{"answer":"A"}'::jsonb, $EXP$Học máy (nhánh cốt lõi của AI) phát triển các thuật toán và mô hình giúp máy tính tự rút ra quy luật từ dữ liệu mà không cần lập trình cứng từng luật.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'f2acd547-669c-4a2f-aa5d-6ae14c86bb4d'::uuid, v_12f_cs, NULL, 'mcq', 'biet', 'cs',
    $QMD$> 🏛️ **Nguồn:** Hướng dẫn ôn thi TN THPT môn Tin học – NXBGDVN

Phương án nào sau đây **KHÔNG** phải là một nhiệm vụ của Học máy?$QMD$,
    '[{"key":"A","text":"Dự đoán kết quả dựa trên dữ liệu hiện tại."},{"key":"B","text":"Phân loại đối tượng vào các lớp khác nhau."},{"key":"C","text":"Phân tích xu hướng tiêu dùng, diễn biến thị trường."},{"key":"D","text":"Mở rộng vùng phủ sóng kết nối không dây Wi-Fi."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('f2acd547-669c-4a2f-aa5d-6ae14c86bb4d'::uuid, '{"answer":"D"}'::jsonb, $EXP$Mở rộng kết nối không dây là chức năng của thiết bị mạng (Access Point/Repeater), không phải nhiệm vụ của Học máy.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '6cca7f30-60ae-4b38-a217-873433311aa3'::uuid, v_12f_cs, NULL, 'mcq', 'biet', 'cs',
    $QMD$> 🏛️ **Nguồn:** Hướng dẫn ôn thi TN THPT môn Tin học – NXBGDVN

Trong các bước dưới đây, đâu là **bước đầu tiên** của quá trình xây dựng và huấn luyện một mô hình học máy?$QMD$,
    '[{"key":"A","text":"Triển khai mô hình vào ứng dụng thực tế."},{"key":"B","text":"Thu thập và chuẩn bị dữ liệu chứa các mẫu cần thiết cho bài toán."},{"key":"C","text":"Đánh giá độ chính xác mô hình trên tập kiểm thử."},{"key":"D","text":"Dự đoán nhãn cho dữ liệu mới."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('6cca7f30-60ae-4b38-a217-873433311aa3'::uuid, '{"answer":"B"}'::jsonb, $EXP$Quy trình 4 bước của Học máy luôn bắt đầu bằng: 1) Thu thập & chuẩn bị dữ liệu → 2) Huấn luyện mô hình → 3) Đánh giá → 4) Triển khai.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'b1736279-8e62-4a6d-a9c4-36bec4b8ce5d'::uuid, v_12f_cs, NULL, 'mcq', 'biet', 'cs',
    $QMD$> 🏛️ **Nguồn:** Hướng dẫn ôn thi TN THPT môn Tin học – NXBGDVN

Trong bài toán **lọc thư rác (Spam Filter)** bằng học có giám sát, mô hình học máy sử dụng loại dữ liệu huấn luyện nào?$QMD$,
    '[{"key":"A","text":"Dữ liệu có nhãn (mỗi email đã được đánh dấu là thư rác hoặc thư thường)."},{"key":"B","text":"Dữ liệu hoàn toàn không có nhãn."},{"key":"C","text":"Chỉ dữ liệu hình ảnh độ phân giải cao."},{"key":"D","text":"Chỉ địa chỉ MAC của máy gửi."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('b1736279-8e62-4a6d-a9c4-36bec4b8ce5d'::uuid, '{"answer":"A"}'::jsonb, $EXP$Học có giám sát (Supervised Learning) dùng dữ liệu đã gán nhãn (ví dụ Spam / Không Spam) để huấn luyện mô hình phân loại.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'eaf48241-e1a6-439a-a837-dde637cabfa7'::uuid, v_12f_cs, NULL, 'mcq', 'hieu', 'cs',
    $QMD$> 🏛️ **Nguồn:** Hướng dẫn ôn thi TN THPT môn Tin học – NXBGDVN

Phương pháp học máy nào làm việc trên **dữ liệu không có nhãn** để tự phát hiện cấu trúc ẩn hoặc gom nhóm (phân cụm) đối tượng tương đồng?$QMD$,
    '[{"key":"A","text":"Học có giám sát (Supervised Learning)"},{"key":"B","text":"Học không giám sát (Unsupervised Learning)"},{"key":"C","text":"Lập trình tuyến tính tĩnh"},{"key":"D","text":"Truy vấn cơ sở dữ liệu quan hệ"}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('eaf48241-e1a6-439a-a837-dde637cabfa7'::uuid, '{"answer":"B"}'::jsonb, $EXP$Học không giám sát (Unsupervised Learning) không có nhãn đáp án sẵn, tiêu biểu là bài toán phân cụm (Clustering) khách hàng.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '831b14aa-bc03-4b6b-abc0-3b5597871d03'::uuid, v_12f_cs, NULL, 'mcq', 'biet', 'cs',
    $QMD$> 🏛️ **Nguồn:** Hướng dẫn ôn thi TN THPT môn Tin học – NXBGDVN

**Khoa học dữ liệu (Data Science)** kết hợp các kĩ thuật chủ yếu từ những lĩnh vực nền tảng nào sau đây?$QMD$,
    '[{"key":"A","text":"Toán học, Thống kê, Khoa học máy tính và tri thức lĩnh vực chuyên ngành."},{"key":"B","text":"Vật lí, Hóa học và Sinh học."},{"key":"C","text":"Ngữ văn, Lịch sử và Địa lí."},{"key":"D","text":"Mĩ thuật, Âm nhạc và Thể chất."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('831b14aa-bc03-4b6b-abc0-3b5597871d03'::uuid, '{"answer":"A"}'::jsonb, $EXP$Khoa học dữ liệu là lĩnh vực liên ngành kết hợp Toán – Thống kê, Khoa học máy tính (lập trình, AI/ML) và kiến thức chuyên môn lĩnh vực.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '4e345742-0d53-419a-a1af-9510f7c4c778'::uuid, v_12f_cs, NULL, 'mcq', 'biet', 'cs',
    $QMD$> 🏛️ **Nguồn:** Hướng dẫn ôn thi TN THPT môn Tin học – NXBGDVN

Mục tiêu chính của **Khoa học dữ liệu** là gì?$QMD$,
    '[{"key":"A","text":"Thay thế hoàn toàn con người trong mọi quyết định xã hội."},{"key":"B","text":"Khám phá tri thức, phát hiện quy luật ẩn và trích xuất thông tin hữu ích từ dữ liệu để hỗ trợ ra quyết định."},{"key":"C","text":"Chỉ thiết kế giao diện đồ họa cho trang web."},{"key":"D","text":"Chỉ sản xuất bộ nhớ lưu trữ SSD dung lượng lớn."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('4e345742-0d53-419a-a1af-9510f7c4c778'::uuid, '{"answer":"B"}'::jsonb, $EXP$Mục tiêu cốt lõi của Khoa học dữ liệu là biến dữ liệu thô thành tri thức và thông tin hữu ích giúp con người ra quyết định chính xác hơn.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '75e5bd2a-4eeb-4f89-a573-64ade4b19a7c'::uuid, v_12f_cs, NULL, 'mcq', 'biet', 'cs',
    $QMD$> 🏛️ **Nguồn:** Hướng dẫn ôn thi TN THPT môn Tin học – NXBGDVN

Phương án nào sau đây **KHÔNG** phải là phần mềm thường dùng để phân tích và khai phá dữ liệu?$QMD$,
    '[{"key":"A","text":"SAS"},{"key":"B","text":"SPSS Modeler"},{"key":"C","text":"Microsoft Excel"},{"key":"D","text":"Microsoft Paint"}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('75e5bd2a-4eeb-4f89-a573-64ade4b19a7c'::uuid, '{"answer":"D"}'::jsonb, $EXP$Microsoft Paint là phần mềm vẽ tranh đơn giản, không dùng cho phân tích/khai phá dữ liệu như SAS, SPSS hay Excel.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '9e9cd4ac-26ae-4306-a72a-50d3ef963e46'::uuid, v_12f_cs, NULL, 'mcq', 'biet', 'cs',
    $QMD$> 🏛️ **Nguồn:** Hướng dẫn ôn thi TN THPT môn Tin học – NXBGDVN

Trong Khoa học dữ liệu, quá trình **trực quan hóa dữ liệu (Data Visualization)** là gì?$QMD$,
    '[{"key":"A","text":"Biểu diễn dữ liệu thông qua biểu đồ, đồ thị, bản đồ và hình ảnh để dễ quan sát quy luật."},{"key":"B","text":"Mã hóa dữ liệu thành dãy nhị phân để gửi qua mạng."},{"key":"C","text":"Xóa toàn bộ các bản ghi bị trùng lặp trong bảng."},{"key":"D","text":"Nén tệp dữ liệu thành định dạng ZIP."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('9e9cd4ac-26ae-4306-a72a-50d3ef963e46'::uuid, '{"answer":"A"}'::jsonb, $EXP$Trực quan hóa dữ liệu chuyển các con số khô khan thành biểu đồ cột, đường, tròn, bản đồ nhiệt giúp nhận diện xu hướng tức thì.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'b8ef5fe6-3c97-4fc2-a95f-435ce3c2c86a'::uuid, v_12f_cs, NULL, 'mcq', 'biet', 'cs',
    $QMD$> 🏛️ **Nguồn:** Hướng dẫn ôn thi TN THPT môn Tin học – NXBGDVN

Thuật ngữ **Velocity** trong các đặc trưng **5V của Dữ liệu lớn (Big Data)** đề cập đến yếu tố nào?$QMD$,
    '[{"key":"A","text":"Tốc độ phát sinh và cần xử lí dữ liệu rất nhanh."},{"key":"B","text":"Khối lượng dữ liệu khổng lồ (Volume)."},{"key":"C","text":"Đa dạng kiểu dữ liệu (Variety)."},{"key":"D","text":"Giá trị mà dữ liệu mang lại (Value)."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('b8ef5fe6-3c97-4fc2-a95f-435ce3c2c86a'::uuid, '{"answer":"A"}'::jsonb, $EXP$5V của Big Data gồm: Volume (Khối lượng), Velocity (Tốc độ), Variety (Đa dạng), Veracity (Độ xác thực), Value (Giá trị).$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'd1faf925-5598-47f6-a6e5-c4d24fa2813a'::uuid, v_12f_cs, NULL, 'mcq', 'hieu', 'cs',
    $QMD$> 🏛️ **Nguồn:** Hướng dẫn ôn thi TN THPT môn Tin học – NXBGDVN

Vai trò nổi bật của bộ xử lí đồ họa **GPU** và **TPU** đối với sự phát triển của Học máy và Khoa học dữ liệu là gì?$QMD$,
    '[{"key":"A","text":"Tăng tốc vượt bậc khả năng tính toán song song khi phân tích dữ liệu lớn và huấn luyện mô hình học sâu."},{"key":"B","text":"Tăng tốc độ đường truyền cáp quang Internet."},{"key":"C","text":"Thay thế hoàn toàn ổ cứng lưu trữ dữ liệu."},{"key":"D","text":"Chỉ dùng để vẽ hình trên màn hình máy tính."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('d1faf925-5598-47f6-a6e5-c4d24fa2813a'::uuid, '{"answer":"A"}'::jsonb, $EXP$GPU và TPU có hàng nghìn lõi xử lí song song, giúp rút ngắn thời gian huấn luyện mô hình học máy/học sâu từ hàng tháng xuống còn vài giờ.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'd9aea55b-ff50-4595-af31-d3501fdc5b61'::uuid, v_12f_cs, NULL, 'mcq', 'hieu', 'cs',
    $QMD$> 🏛️ **Nguồn:** Hướng dẫn ôn thi TN THPT môn Tin học – NXBGDVN

Công nghệ nào sau đây hỗ trợ tính toán phân tán và triển khai phân tích dữ liệu lớn đồng thời trên nhiều máy chủ linh hoạt theo nhu cầu?$QMD$,
    '[{"key":"A","text":"Điện toán đám mây (Cloud Computing)"},{"key":"B","text":"USB Flash Drive"},{"key":"C","text":"Cáp VGA"},{"key":"D","text":"Máy in kim"}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('d9aea55b-ff50-4595-af31-d3501fdc5b61'::uuid, '{"answer":"A"}'::jsonb, $EXP$Điện toán đám mây cung cấp hạ tầng lưu trữ và tính toán phân tán quy mô lớn, giúp doanh nghiệp xử lí Big Data hiệu quả.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '14738904-4b08-4277-ac5d-f36dd379533f'::uuid, v_12f_cs, NULL, 'mcq', 'biet', 'cs',
    $QMD$> 🏛️ **Nguồn:** Hướng dẫn ôn thi TN THPT môn Tin học – NXBGDVN

Ví dụ nào sau đây thể hiện ứng dụng **cá nhân hóa dịch vụ** nhờ Khoa học dữ liệu và Học máy?$QMD$,
    '[{"key":"A","text":"Netflix, YouTube đề xuất phim/video phù hợp dựa trên lịch sử xem của từng người dùng."},{"key":"B","text":"Mọi khách hàng khi mở trang web đều chỉ thấy đúng một bài viết tĩnh không đổi."},{"key":"C","text":"Bật tắt đèn phòng bằng công tắc cơ học."},{"key":"D","text":"In hàng loạt tờ rơi giấy giống hệt nhau."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('14738904-4b08-4277-ac5d-f36dd379533f'::uuid, '{"answer":"A"}'::jsonb, $EXP$Hệ thống gợi ý (Recommendation Systems) phân tích hành vi và lịch sử tương tác để cá nhân hóa nội dung cho từng người dùng.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '5dd36761-47e9-4275-a207-e31192c1f2a6'::uuid, v_12f_cs, NULL, 'mcq', 'biet', 'cs',
    $QMD$> 🏛️ **Nguồn:** Hướng dẫn ôn thi TN THPT môn Tin học – NXBGDVN

Mô hình học máy hiện đại có thể triển khai khai thác trên loại dữ liệu nào sau đây?$QMD$,
    '[{"key":"A","text":"Chỉ dữ liệu có cấu trúc dạng bảng."},{"key":"B","text":"Chỉ dữ liệu văn bản ngắn."},{"key":"C","text":"Cả dữ liệu có cấu trúc, bán cấu trúc và phi cấu trúc (ảnh, âm thanh, video, văn bản)."},{"key":"D","text":"Chỉ dữ liệu số nguyên nhỏ hơn 1000."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('5dd36761-47e9-4275-a207-e31192c1f2a6'::uuid, '{"answer":"C"}'::jsonb, $EXP$Học máy và học sâu xử lí được cả dữ liệu bảng (có cấu trúc), JSON/XML (bán cấu trúc) và ảnh/video/giọng nói/văn bản (phi cấu trúc).$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'c6075f53-a37a-48de-a648-f072b94e3e08'::uuid, v_12f_cs, NULL, 'mcq', 'biet', 'cs',
    $QMD$> 🏛️ **Nguồn:** Hướng dẫn ôn thi TN THPT môn Tin học – NXBGDVN

Phát biểu nào sau đây **đúng** về **kĩ thuật mô phỏng (Simulation)** bằng máy tính?$QMD$,
    '[{"key":"A","text":"Tái tạo hoạt động của hệ thống, hiện tượng thực tế trong môi trường số để thử nghiệm, dự đoán và tối ưu an toàn."},{"key":"B","text":"Chỉ dùng để thiết kế trò chơi giải trí, không áp dụng trong khoa học."},{"key":"C","text":"Đòi hỏi phải luôn phá hủy mẫu vật thật mới thu được kết quả."},{"key":"D","text":"Chỉ chạy được khi không có máy tính."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('c6075f53-a37a-48de-a648-f072b94e3e08'::uuid, '{"answer":"A"}'::jsonb, $EXP$Kĩ thuật mô phỏng xây dựng mô hình số của hệ thống thực để kiểm nghiệm tình huống khó, tốn kém hoặc nguy hiểm một cách an toàn và lặp lại.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'ab0e0996-b888-46fc-a76d-37954531debe'::uuid, v_12f_cs, NULL, 'mcq', 'biet', 'cs',
    $QMD$> 🏛️ **Nguồn:** Hướng dẫn ôn thi TN THPT môn Tin học – NXBGDVN

Phần mềm mô phỏng **PhET Interactive Simulations** được ứng dụng chủ yếu trong lĩnh vực nào sau đây?$QMD$,
    '[{"key":"A","text":"Giáo dục — mô phỏng thí nghiệm trực quan các môn Vật lí, Hóa học, Sinh học, Toán học."},{"key":"B","text":"Kế toán ngân hàng và giao dịch chứng khoán."},{"key":"C","text":"Thiết kế hệ thống mạng định tuyến doanh nghiệp."},{"key":"D","text":"Biên tập phim điện ảnh chuyên nghiệp."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('ab0e0996-b888-46fc-a76d-37954531debe'::uuid, '{"answer":"A"}'::jsonb, $EXP$PhET (ĐH Colorado Boulder) là nền tảng mô phỏng thí nghiệm khoa học tự nhiên miễn phí, rất quen thuộc trong dạy học phổ thông.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '3c7148fd-f358-4699-a258-88c1c869df74'::uuid, v_12f_cs, NULL, 'mcq', 'biet', 'cs',
    $QMD$> 🏛️ **Nguồn:** Hướng dẫn ôn thi TN THPT môn Tin học – NXBGDVN

Phần mềm **Cisco Packet Tracer** dùng để mô phỏng lĩnh vực nào?$QMD$,
    '[{"key":"A","text":"Thiết kế, cấu hình và mô phỏng hoạt động của hệ thống mạng máy tính."},{"key":"B","text":"Mô phỏng phẫu thuật y khoa 3D."},{"key":"C","text":"Mô phỏng phản ứng hóa học vô cơ."},{"key":"D","text":"Mô phỏng dự báo động đất địa chất."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('3c7148fd-f358-4699-a258-88c1c869df74'::uuid, '{"answer":"A"}'::jsonb, $EXP$Cisco Packet Tracer là phần mềm mô phỏng thiết bị mạng (Router, Switch, PC, giao thức TCP/IP) phục vụ học tập và thiết kế mạng.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '74cfeb96-f6c8-4362-a48d-588b278a1ec4'::uuid, v_12f_cs, NULL, 'mcq', 'hieu', 'cs',
    $QMD$> 🏛️ **Nguồn:** Hướng dẫn ôn thi TN THPT môn Tin học – NXBGDVN

Lợi ích lớn nhất của việc sử dụng **phần mềm mô phỏng bay (Flight Simulator)** trong đào tạo phi công là gì?$QMD$,
    '[{"key":"A","text":"Thực hành xử lí các tình huống thời tiết xấu, sự cố động cơ nguy hiểm một cách tuyệt đối an toàn và tiết kiệm chi phí."},{"key":"B","text":"Giúp phi công không cần học bất kì kiến thức hàng không nào."},{"key":"C","text":"Thay thế hoàn toàn máy bay thật khi chở hành khách."},{"key":"D","text":"Giúp máy bay thật bay nhanh gấp đôi tốc độ âm thanh."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('74cfeb96-f6c8-4362-a48d-588b278a1ec4'::uuid, '{"answer":"A"}'::jsonb, $EXP$Mô phỏng cho phép luyện tập lặp đi lặp lại các tình huống khẩn cấp có độ rủi ro cao mà không gây thiệt hại về người và tài sản.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '57c7b750-5189-48ea-abf2-25920b4f8eef'::uuid, v_12f_cs, NULL, 'mcq', 'hieu', 'cs',
    $QMD$> 🏛️ **Nguồn:** Hướng dẫn ôn thi TN THPT môn Tin học – NXBGDVN

Trong Microsoft Excel, công cụ nào giúp tổng hợp, thống kê và phân tích dữ liệu đa chiều từ bảng dữ liệu lớn một cách nhanh chóng?$QMD$,
    '[{"key":"A","text":"PivotTable"},{"key":"B","text":"WordArt"},{"key":"C","text":"Page Break"},{"key":"D","text":"Spelling Check"}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('57c7b750-5189-48ea-abf2-25920b4f8eef'::uuid, '{"answer":"A"}'::jsonb, $EXP$PivotTable là công cụ tổng hợp và phân tích dữ liệu mạnh mẽ trong Excel, hỗ trợ gom nhóm, tính tổng, trung bình và lập biểu đồ.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '62bcb267-911a-4e72-a8c2-f4a6bb4141b1'::uuid, v_12f_cs, NULL, 'mcq', 'van_dung', 'cs',
    $QMD$> 🏛️ **Nguồn:** Hướng dẫn ôn thi TN THPT môn Tin học – NXBGDVN

Một siêu thị muốn chia 100 000 khách hàng thành các nhóm có thói quen mua sắm tương đồng nhau nhưng **chưa có nhãn phân nhóm trước**. Bài toán này thuộc loại nào?$QMD$,
    '[{"key":"A","text":"Phân cụm (Clustering) thuộc Học không giám sát."},{"key":"B","text":"Phân loại có nhãn thuộc Học có giám sát."},{"key":"C","text":"Sắp xếp nổi bọt."},{"key":"D","text":"Tìm kiếm nhị phân."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('62bcb267-911a-4e72-a8c2-f4a6bb4141b1'::uuid, '{"answer":"A"}'::jsonb, $EXP$Gom nhóm dữ liệu không có nhãn sẵn dựa trên độ tương đồng chính là bài toán Phân cụm (Clustering) trong Học không giám sát.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'fc012d2c-2528-4582-ae03-566c2db16a79'::uuid, v_11f, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Hậu Giang

Phát biểu nào sau đây nói về CSDL tập trung là?$QMD$,
    '[{"key":"A","text":"CSDL lưu trữ trên một máy tính"},{"key":"B","text":"CSDL được phân tán trên các máy tính khác nhau của một mạng máy tính"},{"key":"C","text":"CDL được lưu trữ tại một hay nhiều máy tính có kết nối mạng với nhau"},{"key":"D","text":"CSDL của các đơn vị có quy mô lớn"}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('fc012d2c-2528-4582-ae03-566c2db16a79'::uuid, '{"answer":"A"}'::jsonb, $EXP$Đáp án đúng là **A**: CSDL lưu trữ trên một máy tính *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Hậu Giang)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'f1bcb672-753f-4ae0-a691-d9d7e0b149be'::uuid, v_11f, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Bắc Ninh

Công việc nào dưới đây thuộc nghề bảo mật mạng?$QMD$,
    '[{"key":"A","text":"Quản lý và vận hành máy chủ web."},{"key":"B","text":"Thiết kế và triển khai cơ sở dữ liệu."},{"key":"C","text":"Cài đặt và cập nhật phần mềm diệt virus."},{"key":"D","text":"Phát triển các ứng dụng di động."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('f1bcb672-753f-4ae0-a691-d9d7e0b149be'::uuid, '{"answer":"C"}'::jsonb, $EXP$Đáp án đúng là **C**: Cài đặt và cập nhật phần mềm diệt virus. *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Bắc Ninh)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'ef85ff9c-5059-42fa-af86-50a726dbf229'::uuid, v_11f, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Khánh Hòa

Phát biểu nào sau đây nêu đúng khái niệm kĩ sư an toàn thông tin?$QMD$,
    '[{"key":"A","text":"Xây dựng và duy trì các giải pháp an toàn dữ liệu, bảo mật thông tin và khôi phục hệ thống khi sự cố an toàn xảy ra."},{"key":"B","text":"Quản lí cả phần cứng và phần mềm liên quan đến việc vận hành hệ thống mạng máy tính và truyền thông dữ liệu của tổ chức."},{"key":"C","text":"Thực hiện những công việc cần đến kiến thức và kĩ năng về công nghệ thông tin trong các tổ chức, doanh nghiệp."},{"key":"D","text":"Duy trì và quản lí cơ sở dữ liệu của tổ chức, đảm bảo hệ thống mạng máy tính luôn thông suốt và hoạt động an toàn."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('ef85ff9c-5059-42fa-af86-50a726dbf229'::uuid, '{"answer":"A"}'::jsonb, $EXP$Đáp án đúng là **A**: Xây dựng và duy trì các giải pháp an toàn dữ liệu, bảo mật thông tin và khôi phục hệ thống khi sự cố an toàn xảy ra. *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Khánh Hòa)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '29450e79-e5e3-4991-a4ec-4b26a493ddc5'::uuid, v_11f, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Lâm Đồng

Công việc nào sau đây là nhiệm vụ chính của nghề Bảo mật thông tin?$QMD$,
    '[{"key":"A","text":"Đảm bảo an toàn cho hệ thống và dữ liệu."},{"key":"B","text":"Phát triển ứng dụng di động."},{"key":"C","text":"Thiết kế cơ sở dữ liệu."},{"key":"D","text":"Duy trì hoạt động ổn định của hệ thống mạng."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('29450e79-e5e3-4991-a4ec-4b26a493ddc5'::uuid, '{"answer":"A"}'::jsonb, $EXP$Đáp án đúng là **A**: Đảm bảo an toàn cho hệ thống và dữ liệu. *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Lâm Đồng)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '0f45903b-4daf-462e-af01-d83be7dc7556'::uuid, v_11f, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Quảng Bình

Phương án nào sau đây giúp giảm sự phụ thuộc giữa phần mềm và dữ liệu?$QMD$,
    '[{"key":"A","text":"Sử dụng cơ sở dữ liệu tách biệt với chương trình xử lý."},{"key":"B","text":"Gắn dữ liệu trực tiếp trong mã nguồn phần mềm."},{"key":"C","text":"Mã hóa dữ liệu bằng ngôn ngữ lập trình riêng biệt."},{"key":"D","text":"Lưu dữ liệu vào tệp văn bản đi kèm phần mềm."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('0f45903b-4daf-462e-af01-d83be7dc7556'::uuid, '{"answer":"A"}'::jsonb, $EXP$Đáp án đúng là **A**: Sử dụng cơ sở dữ liệu tách biệt với chương trình xử lý. *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Quảng Bình)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '78314038-cf6e-47c6-afcf-fdaead6eeadf'::uuid, v_11f, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Bắc Giang

Công việc nào sau đây thể hiện rõ tính chất dịch vụ trong lĩnh vực tin học?$QMD$,
    '[{"key":"A","text":"Phát triển ứng dụng di động."},{"key":"B","text":"Cung cấp dịch vụ thiết kế website cho doanh nghiệp."},{"key":"C","text":"Cung cấp dịch vụ quản trị cơ sở dữ liệu."},{"key":"D","text":"Cung cấp dịch vụ kiểm thử phần mềm."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('78314038-cf6e-47c6-afcf-fdaead6eeadf'::uuid, '{"answer":"B"}'::jsonb, $EXP$Đáp án đúng là **B**: Cung cấp dịch vụ thiết kế website cho doanh nghiệp. *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Bắc Giang)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '8f6bb1c9-7e58-4446-a69a-62d23214a1ca'::uuid, v_11f, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Hà Nội

Một trường đại học muốn nâng cao hiệu quả của hệ thống quản lí dữ liệu sinh viên. Họ nên thuê chuyên viên nào để tối ưu hoá hệ thống dữ liệu?$QMD$,
    '[{"key":"A","text":"Nhân viên hỗ trợ kĩ thuật sửa chữa máy tính."},{"key":"B","text":"Chuyên gia an ninh mạng tập trung vào bảo vệ hệ thống khỏi hacker."},{"key":"C","text":"Chuyên viên quản trị cơ sở dữ liệu."},{"key":"D","text":"Lập trình đồ hoạ máy tính."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('8f6bb1c9-7e58-4446-a69a-62d23214a1ca'::uuid, '{"answer":"C"}'::jsonb, $EXP$Đáp án đúng là **C**: Chuyên viên quản trị cơ sở dữ liệu. *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Hà Nội)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '293f2fe7-1e66-40f6-a745-71063a265bda'::uuid, v_11f, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Trà Vinh

Cho các bảng sau:
• DANH_MUC_SACH (MaSach, TenSach, MaLoai) có khóa chính là MaSach, lưu thông tin Mã sách, Tên sách, Mã loại.
• LOAI_SACH (MaLoai, LoaiSach) có khóa chính là MaLoai, lưu thông tin Mã loại, Loại Sách.
• HOA_DON (MaSach, SoLuong, DonGia) lưu thông tin Mã sách, Số lượng, Đơn giá.
Để biết chính xác tên một quyển sách có giá bao nhiêu thì cần những bảng nào dưới đây?$QMD$,
    '[{"key":"A","text":"DANH_MUC_SACH, LOAI_SACH."},{"key":"B","text":"HOA_DON, LOAI_SACH."},{"key":"C","text":"HOA_DON."},{"key":"D","text":"DANH_MUC_SACH, HOA_DON."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('293f2fe7-1e66-40f6-a745-71063a265bda'::uuid, '{"answer":"D"}'::jsonb, $EXP$Đáp án đúng là **D**: DANH_MUC_SACH, HOA_DON. *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Trà Vinh)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'bc4a0b26-ad9f-4b38-a756-63885c4de76a'::uuid, v_11f, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 (OnthitotnghiepTHPT2025 - CHU DE 11F_Ngôn ngữ truy vấn SQL)

Lệnh CREATE DATABASE dùng để làm gì?$QMD$,
    '[{"key":"A","text":"Tạo ra một Cơ sở dữ liệu mới."},{"key":"B","text":"Tạo ra một bảng mới trong CSDL."},{"key":"C","text":"Tạo ra một bản ghi mới."},{"key":"D","text":"Tạo ra một khóa ngoại mới."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('bc4a0b26-ad9f-4b38-a756-63885c4de76a'::uuid, '{"answer":"A"}'::jsonb, $EXP$Đáp án đúng là **A**: Tạo ra một Cơ sở dữ liệu mới. *(theo đáp án gốc từ Đề thi thử TN THPT 2025 (OnthitotnghiepTHPT2025 - CHU DE 11F_Ngôn ngữ truy vấn SQL))*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '344a8c68-b2ef-4946-a890-aa0d2f6c99ef'::uuid, v_11f, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Hậu Giang

Phát biểu nào sau đây đúng khi nói về “Hệ quản trị CSDL”?$QMD$,
    '[{"key":"A","text":"CSDL được quản lí bằng một chương trình"},{"key":"B","text":"CSDL quản lí một hệ thống nào đó"},{"key":"C","text":"Phần mềm sử dụng dữ liệu trong CSDL"},{"key":"D","text":"Phần mềm cung cấp môi trường để tạo lập, lưu trữ, cập nhật, khai thác CSDL."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('344a8c68-b2ef-4946-a890-aa0d2f6c99ef'::uuid, '{"answer":"D"}'::jsonb, $EXP$Đáp án đúng là **D**: Phần mềm cung cấp môi trường để tạo lập, lưu trữ, cập nhật, khai thác CSDL. *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Hậu Giang)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '034c2f1b-23b9-43df-a058-189601e77412'::uuid, v_11f, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Khánh Hòa

Việc ứng dụng quản trị cơ sở dữ liệu một cách khoa học trên máy tính không đem lại lợi ích nào sau đây?$QMD$,
    '[{"key":"A","text":"Đảm bảo tính nhất quán của dữ liệu trong cơ sở dữ liệu."},{"key":"B","text":"Hạn chế tối đa dư thừa dữ liệu trong cở sở dữ liệu."},{"key":"C","text":"Đảm bảo an ninh và an toàn dữ liệu cho cở sở dữ liệu."},{"key":"D","text":"Thực hiện tất cả những gì người dùng yêu cầu đối với cở sở dữ liệu."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('034c2f1b-23b9-43df-a058-189601e77412'::uuid, '{"answer":"D"}'::jsonb, $EXP$Đáp án đúng là **D**: Thực hiện tất cả những gì người dùng yêu cầu đối với cở sở dữ liệu. *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Khánh Hòa)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '21032ed8-feaa-4062-a2ea-00eb4fc386ea'::uuid, v_11f, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Quảng Bình

Ý kiến nào sau đây thể hiện sự hiểu biết về tính nhất quán trong cơ sở dữ liệu?$QMD$,
    '[{"key":"A","text":"Mỗi bản ghi được cập nhật thủ công khi cần."},{"key":"B","text":"Thay đổi một bản ghi không ảnh hưởng đến bản ghi khác."},{"key":"C","text":"Các bảng không có liên kết với nhau để tránh sai lệch."},{"key":"D","text":"Dữ liệu ở nhiều bảng liên quan luôn đồng bộ khi thay đổi."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('21032ed8-feaa-4062-a2ea-00eb4fc386ea'::uuid, '{"answer":"D"}'::jsonb, $EXP$Đáp án đúng là **D**: Dữ liệu ở nhiều bảng liên quan luôn đồng bộ khi thay đổi. *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Quảng Bình)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'aad73edf-811f-423c-a207-3cf154f92990'::uuid, v_11f, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 (OnthitotnghiepTHPT2025 - CHU DE 11F_Ngôn ngữ truy vấn SQL)

SQL là viết tắt của cụm từ nào sau đây?$QMD$,
    '[{"key":"A","text":"Sequential Query Language."},{"key":"B","text":"Simple Query Logic."},{"key":"C","text":"Structured Query Language."},{"key":"D","text":"Standard Query Library."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('aad73edf-811f-423c-a207-3cf154f92990'::uuid, '{"answer":"C"}'::jsonb, $EXP$Đáp án đúng là **C**: Structured Query Language. *(theo đáp án gốc từ Đề thi thử TN THPT 2025 (OnthitotnghiepTHPT2025 - CHU DE 11F_Ngôn ngữ truy vấn SQL))*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '0e173e3d-014c-4813-ac31-bd3aa34b9f72'::uuid, v_11f, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Hậu Giang

Trong mẫu câu truy vấn của SQL, em hãy cho biết mệnh đề SELECT dùng để làm gì?$QMD$,
    '[{"key":"A","text":"Xác định điều kiện lọc dữ liệu"},{"key":"B","text":"Thêm dữ liệu vào bảng"},{"key":"C","text":"Xác định dữ liệu được lấy từ đâu"},{"key":"D","text":"Xác định thông tin ta muốn hiển thị"}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('0e173e3d-014c-4813-ac31-bd3aa34b9f72'::uuid, '{"answer":"D"}'::jsonb, $EXP$Đáp án đúng là **D**: Xác định thông tin ta muốn hiển thị *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Hậu Giang)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '74fac6f1-62b3-44e9-a278-55057faa783f'::uuid, v_11f, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Quảng Bình

Phương án nào sau đây minh họa tốt nhất về tính bảo mật dữ liệu trong cơ sở dữ liệu?$QMD$,
    '[{"key":"A","text":"Phân quyền truy cập theo vai trò người dùng."},{"key":"B","text":"Lưu trữ toàn bộ dữ liệu dưới dạng không mã hóa."},{"key":"C","text":"Không yêu cầu đăng nhập khi truy cập cơ sở dữ liệu."},{"key":"D","text":"Cho phép mọi người dùng đều có quyền xóa dữ liệu"}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('74fac6f1-62b3-44e9-a278-55057faa783f'::uuid, '{"answer":"A"}'::jsonb, $EXP$Đáp án đúng là **A**: Phân quyền truy cập theo vai trò người dùng. *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Quảng Bình)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '70aad8bf-41e1-4504-a9c2-262d63834830'::uuid, v_11f, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 (OnthitotnghiepTHPT2025 - CHU DE 11F_Ngôn ngữ truy vấn SQL)

Cú pháp cơ bản của câu lệnh SELECT là gì?$QMD$,
    '[{"key":"A","text":"SELECT * FROM TenBang."},{"key":"B","text":"FROM TenBang SELECT *."},{"key":"C","text":"TenBang SELECT FROM *."},{"key":"D","text":"EXECUTE SELECT *."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('70aad8bf-41e1-4504-a9c2-262d63834830'::uuid, '{"answer":"A"}'::jsonb, $EXP$Đáp án đúng là **A**: SELECT * FROM TenBang. *(theo đáp án gốc từ Đề thi thử TN THPT 2025 (OnthitotnghiepTHPT2025 - CHU DE 11F_Ngôn ngữ truy vấn SQL))*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '143f594f-d599-417c-ab26-f0b3f2926401'::uuid, v_11f, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 (OnthitotnghiepTHPT2025 - CHU DE 11F_Ngôn ngữ truy vấn SQL)

Ngôn ngữ SQL được sử dụng chủ yếu để làm gì?$QMD$,
    '[{"key":"A","text":"Lập trình giao diện người dùng."},{"key":"B","text":"Tương tác, truy vấn, và quản lí dữ liệu trong Cơ sở dữ liệu quan hệ."},{"key":"C","text":"Thiết kế mạch điện tử."},{"key":"D","text":"Xử lí các tệp tin âm thanh, hình ảnh."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('143f594f-d599-417c-ab26-f0b3f2926401'::uuid, '{"answer":"B"}'::jsonb, $EXP$Đáp án đúng là **B**: Tương tác, truy vấn, và quản lí dữ liệu trong Cơ sở dữ liệu quan hệ. *(theo đáp án gốc từ Đề thi thử TN THPT 2025 (OnthitotnghiepTHPT2025 - CHU DE 11F_Ngôn ngữ truy vấn SQL))*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '81c62c85-e79b-42bc-a3bf-3d3e3e7cee57'::uuid, v_11f, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 (OnthitotnghiepTHPT2025 - CHU DE 11F_Ngôn ngữ truy vấn SQL)

Khái niệm "Tập con dữ liệu" trong CSDL là gì?$QMD$,
    '[{"key":"A","text":"Một CSDL hoàn toàn độc lập."},{"key":"B","text":"Một tập hợp các bản ghi được chọn lọc từ CSDL gốc thông qua câu lệnh truy vấn."},{"key":"C","text":"Cấu trúc CSDL đã được định nghĩa."},{"key":"D","text":"Bất kỳ bảng nào trong CSDL."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('81c62c85-e79b-42bc-a3bf-3d3e3e7cee57'::uuid, '{"answer":"B"}'::jsonb, $EXP$Đáp án đúng là **B**: Một tập hợp các bản ghi được chọn lọc từ CSDL gốc thông qua câu lệnh truy vấn. *(theo đáp án gốc từ Đề thi thử TN THPT 2025 (OnthitotnghiepTHPT2025 - CHU DE 11F_Ngôn ngữ truy vấn SQL))*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'bfbb3556-f27b-448f-a752-e7c9f60a3a2c'::uuid, v_11f, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 (OnthitotnghiepTHPT2025 - CHU DE 11F_Ngôn ngữ truy vấn SQL)

Câu lệnh SQL nào sau đây là không hợp lệ (sai cú pháp)?$QMD$,
    '[{"key":"A","text":"SELECT HoTen, NgaySinh FROM HocSinh."},{"key":"B","text":"SELECT HoTen AND NgaySinh FROM HocSinh."},{"key":"C","text":"SELECT HoTen, NgaySinh, MaLop FROM HocSinh."},{"key":"D","text":"SELECT HoTen FROM HocSinh WHERE MaLop = ''11A1''."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('bfbb3556-f27b-448f-a752-e7c9f60a3a2c'::uuid, '{"answer":"B"}'::jsonb, $EXP$Đáp án đúng là **B**: SELECT HoTen AND NgaySinh FROM HocSinh. *(theo đáp án gốc từ Đề thi thử TN THPT 2025 (OnthitotnghiepTHPT2025 - CHU DE 11F_Ngôn ngữ truy vấn SQL))*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '3786e1b9-76e8-4085-a53d-3d5c3bfa0125'::uuid, v_11f, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 (OnthitotnghiepTHPT2025 - CHU DE 11F_Ngôn ngữ truy vấn SQL)

Sự khác biệt cơ bản giữa DELETE FROM và DROP TABLE là gì?$QMD$,
    '[{"key":"A","text":"DROP chỉ dùng cho dữ liệu, DELETE dùng cho cấu trúc."},{"key":"B","text":"DELETE xóa hàng trong bảng nhưng giữ lại cấu trúc bảng, DROP xóa cả cấu trúc và dữ liệu."},{"key":"C","text":"DELETE không cần mệnh đề WHERE."},{"key":"D","text":"DROP chỉ có thể xóa một bản ghi tại một thời điểm."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('3786e1b9-76e8-4085-a53d-3d5c3bfa0125'::uuid, '{"answer":"B"}'::jsonb, $EXP$Đáp án đúng là **B**: DELETE xóa hàng trong bảng nhưng giữ lại cấu trúc bảng, DROP xóa cả cấu trúc và dữ liệu. *(theo đáp án gốc từ Đề thi thử TN THPT 2025 (OnthitotnghiepTHPT2025 - CHU DE 11F_Ngôn ngữ truy vấn SQL))*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '2b843bef-8670-4871-a42b-1057674ae21a'::uuid, v_11f, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 (OnthitotnghiepTHPT2025 - CHU DE 11F_Ngôn ngữ truy vấn SQL)

Để thêm một bản ghi mới vào bảng SANPHAM, ta sử dụng câu lệnh nào?$QMD$,
    '[{"key":"A","text":"ADD."},{"key":"B","text":"INSERT INTO."},{"key":"C","text":"UPDATE."},{"key":"D","text":"CREATE RECORD."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('2b843bef-8670-4871-a42b-1057674ae21a'::uuid, '{"answer":"B"}'::jsonb, $EXP$Đáp án đúng là **B**: INSERT INTO. *(theo đáp án gốc từ Đề thi thử TN THPT 2025 (OnthitotnghiepTHPT2025 - CHU DE 11F_Ngôn ngữ truy vấn SQL))*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'f9ea9f33-f048-4429-a110-1246eeea528f'::uuid, v_11f, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 (OnthitotnghiepTHPT2025 - CHU DE 11F_Ngôn ngữ truy vấn SQL)

Lệnh SQL nào sau đây cho phép thêm một cột mới (NgaySinh) vào bảng NHANVIEN?$QMD$,
    '[{"key":"A","text":"INSERT COLUMN NgaySinh INTO NHANVIEN."},{"key":"B","text":"ALTER TABLE NHANVIEN ADD COLUMN NgaySinh DATE."},{"key":"C","text":"CREATE COLUMN NgaySinh ON NHANVIEN."},{"key":"D","text":"UPDATE TABLE NHANVIEN SET NgaySinh."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('f9ea9f33-f048-4429-a110-1246eeea528f'::uuid, '{"answer":"B"}'::jsonb, $EXP$Đáp án đúng là **B**: ALTER TABLE NHANVIEN ADD COLUMN NgaySinh DATE. *(theo đáp án gốc từ Đề thi thử TN THPT 2025 (OnthitotnghiepTHPT2025 - CHU DE 11F_Ngôn ngữ truy vấn SQL))*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'd545ee6e-2a73-481f-afe0-4aad6d8dfa00'::uuid, v_11f, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 (OnthitotnghiepTHPT2025 - CHU DE 11F_Ngôn ngữ truy vấn SQL)

Khi sử dụng JOIN, tại sao nên sử dụng tiền tố tên bảng (ví dụ: HOCSINH.MaHS)?$QMD$,
    '[{"key":"A","text":"Để làm cho câu lệnh SQL dài hơn."},{"key":"B","text":"Để DBMS hiểu được khóa chính của bảng."},{"key":"C","text":"Để tránh sự mơ hồ khi hai bảng có cùng tên cột."},{"key":"D","text":"Chỉ cần thiết khi sử dụng ORDER BY."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('d545ee6e-2a73-481f-afe0-4aad6d8dfa00'::uuid, '{"answer":"C"}'::jsonb, $EXP$Đáp án đúng là **C**: Để tránh sự mơ hồ khi hai bảng có cùng tên cột. *(theo đáp án gốc từ Đề thi thử TN THPT 2025 (OnthitotnghiepTHPT2025 - CHU DE 11F_Ngôn ngữ truy vấn SQL))*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '028e1196-8d53-49c8-a3aa-d8fd9c92f387'::uuid, v_11f, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 (OnthitotnghiepTHPT2025 - CHU DE 11F_Ngôn ngữ truy vấn SQL)

Trong một câu lệnh SELECT, thứ tự ưu tiên thực hiện các mệnh đề là gì (từ cao xuống thấp)?$QMD$,
    '[{"key":"A","text":"SELECT -> WHERE -> FROM."},{"key":"B","text":"FROM -> WHERE -> SELECT."},{"key":"C","text":"WHERE -> SELECT -> FROM."},{"key":"D","text":"SELECT -> FROM -> WHERE."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('028e1196-8d53-49c8-a3aa-d8fd9c92f387'::uuid, '{"answer":"B"}'::jsonb, $EXP$Đáp án đúng là **B**: FROM -> WHERE -> SELECT. *(theo đáp án gốc từ Đề thi thử TN THPT 2025 (OnthitotnghiepTHPT2025 - CHU DE 11F_Ngôn ngữ truy vấn SQL))*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'e8d0c27a-f7bb-42c5-a82c-80dacdbded45'::uuid, v_11f, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 (OnthitotnghiepTHPT2025 - CHU DE 11F_Ngôn ngữ truy vấn SQL)

Để loại bỏ hoàn toàn một bảng (cấu trúc và dữ liệu) khỏi Cơ sở dữ liệu, ta dùng câu lệnh nào?$QMD$,
    '[{"key":"A","text":"DELETE."},{"key":"B","text":"DROP TABLE."},{"key":"C","text":"REMOVE."},{"key":"D","text":"ERASE."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('e8d0c27a-f7bb-42c5-a82c-80dacdbded45'::uuid, '{"answer":"B"}'::jsonb, $EXP$Đáp án đúng là **B**: DROP TABLE. *(theo đáp án gốc từ Đề thi thử TN THPT 2025 (OnthitotnghiepTHPT2025 - CHU DE 11F_Ngôn ngữ truy vấn SQL))*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '4d36179f-a8a5-4a2d-ad5b-50af3f49b869'::uuid, v_11f, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 (OnthitotnghiepTHPT2025 - CHU DE 11F_Ngôn ngữ truy vấn SQL)

Hãy chọn câu lệnh SQL đúng để xóa tất cả các bản ghi có MaNV bằng 'NV001' khỏi bảng NHANVIEN.$QMD$,
    '[{"key":"A","text":"DELETE FROM NHANVIEN WHERE MaNV = ''NV001''."},{"key":"B","text":"REMOVE FROM NHANVIEN WHERE MaNV = ''NV001''."},{"key":"C","text":"DELETE NHANVIEN SET MaNV = ''NV001''."},{"key":"D","text":"DROP NHANVIEN WHERE MaNV = ''NV001''."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('4d36179f-a8a5-4a2d-ad5b-50af3f49b869'::uuid, '{"answer":"A"}'::jsonb, $EXP$Đáp án đúng là **A**: DELETE FROM NHANVIEN WHERE MaNV = 'NV001'. *(theo đáp án gốc từ Đề thi thử TN THPT 2025 (OnthitotnghiepTHPT2025 - CHU DE 11F_Ngôn ngữ truy vấn SQL))*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '18af7c1f-0928-4eda-adbd-0c2ca00a94be'::uuid, v_11f, NULL, 'true_false_group', 'van_dung', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Lâm Đồng

Cơ sở dữ liệu quản lý thư viện tại một trường THPT gồm 3 bảng:
SACH (MaSach, TenSach, TenTacgia, NhaXuatban)
DOCGIA (MaDocgia, TenDocgia, GioiTinh, Ngay Sinh)
MUONSACH (MaPhieu, MaDocgia, MaSach, NgayMuon, Ngay Tra)
Có một số ý kiến như sau:$QMD$,
    '[{"key":"a","text":"Bảng MUONSACH gồm 5 trường."},{"key":"b","text":"Trường MaSach có thể chọn làm khóa chính của bảng SACH."},{"key":"c","text":"Bảng SACH và bảng DOCGIA được liên kết thông qua trường MaSach."},{"key":"d","text":"Câu lệnh SELECT * FROM SACH WHERE TenDocGia = \"Nguyễn Tường Vi\" liệt kê tất cả độc giả có tên \"Nguyễn Tường Vi\"."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('18af7c1f-0928-4eda-adbd-0c2ca00a94be'::uuid, '{"a":true,"b":true,"c":false,"d":false}'::jsonb, $EXP$Đáp án chuẩn *(theo Đề thi thử TN THPT 2025 – Sở GD&ĐT Lâm Đồng)*:
- Ý **a)**: **Đúng**
- Ý **b)**: **Đúng**
- Ý **c)**: **Sai**
- Ý **d)**: **Sai**$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '89abc59f-fd22-44b3-acb8-dff870b4f958'::uuid, v_11f, NULL, 'true_false_group', 'van_dung', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Lào Cai

Một trường THPT tổ chức tuyển chọn đội tuyển HSG và cần tạo trang web cho phép học sinh đăng kí tham gia với các thông tin gồm: Họ tên, lớp, môn thi, email cá nhân, số điện thoại. Các bạn học sinh đã xây dựng trang đăng ký, trong đó có biểu mẫu để lấy các thông tin như trên.
Có một bạn nhận xét về hệ thống trên như sau:$QMD$,
    '[{"key":"a","text":"Khi học sinh đăng ký dự thi HSG, thông tin của họ sẽ được lưu trữ trực tiếp trên trang web mà không cần sử dụng cơ sở dữ liệu."},{"key":"b","text":"Trường thông tin Họ tên phải sử dụng ô văn bản (text box)"},{"key":"c","text":"Biểu mẫu luôn phải tạo từ đầu, không có các mẫu sẵn để chỉnh sửa"},{"key":"d","text":"Hệ thống nên: Cung cấp giao diện người dùng thân thiện và dễ sử dụng; Hiển thị thông tin hướng dẫn rõ ràng và đầy đủ; Đảm bảo tính bảo mật và bảo vệ dữ liệu học sinh; Cho phép quản trị viên dễ dàng truy cập và quản lý thông tin đăng ký."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('89abc59f-fd22-44b3-acb8-dff870b4f958'::uuid, '{"b":true,"d":true,"a":false,"c":false}'::jsonb, $EXP$Đáp án chuẩn *(theo Đề thi thử TN THPT 2025 – Sở GD&ĐT Lào Cai)*:
- Ý **a)**: **Sai**
- Ý **b)**: **Đúng**
- Ý **c)**: **Sai**
- Ý **d)**: **Đúng**$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '1deb91c9-7e1a-47d9-abbb-eb99cefd2bfb'::uuid, v_11f, NULL, 'true_false_group', 'van_dung', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Bình Phước

Trong tiết thực hành, giáo viên yêu cầu học sinh thiết kế một cơ sở dữ liệu đơn giản Quản lý điểm thi với các bảng có cấu trúc như sau:
HOCSINH (MaHS, HoTen, GioiTinh, NgaySinh) lưu thông tin: Mã học sinh, họ và tên, giới tính, ngày sinh.
MONHOC (MaMH, TenMH) lưu thông tin: Mã môn học, tên môn học.
DIEM (MaHS, MaMH, Diem) lưu thông tin: Mã học sinh, mã môn học, điểm. Một số học sinh đã đưa ra nhận xét như sau:$QMD$,
    '[{"key":"a","text":"Với cơ sở dữ liệu Quản lý điểm thi giúp giáo viên dễ dàng tra cứu thông tin điểm của học sinh mà không cần xem điểm trên bài kiểm tra giấy."},{"key":"b","text":"Nếu toàn bộ dữ liệu của cơ sở dữ liệu Quản lý điểm thi chỉ được lưu trên một máy chủ tại trường học, đó là một hệ cơ sở dữ liệu tập trung."},{"key":"c","text":"Không thể dùng một câu lệnh truy vấn SQL để lấy ra thông tin số học sinh có điểm từ 8 trở lên."},{"key":"d","text":"Trường MaHS là khoá chính của bảng DIEM."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('1deb91c9-7e1a-47d9-abbb-eb99cefd2bfb'::uuid, '{"a":true,"b":true,"c":false,"d":false}'::jsonb, $EXP$Đáp án chuẩn *(theo Đề thi thử TN THPT 2025 – Sở GD&ĐT Bình Phước)*:
- Ý **a)**: **Đúng**
- Ý **b)**: **Đúng**
- Ý **c)**: **Sai**
- Ý **d)**: **Sai**$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '6c974e59-6d28-4a5d-aa1b-58569c3b578b'::uuid, v_11f, NULL, 'true_false_group', 'van_dung', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Phú Yên

Cho một cơ sở dữ liệu có tên THUVIEN dùng để quản lí việc mượn – trả sách của một trường trung học phổ thông, gồm 3 bảng như sau:
BANDOC (SotheTV, hoten, lop) lưu thông tin: số thẻ thư viện, họ tên, lớp.
SACH (idSach, tensach, namxb) lưu thông tin: id sách, tên sách, năm xuất bản.
MUONTRA (SotheTV, idSach, ngaymuon, ngaytra) lưu thông tin: số thẻ thư viện, id sách, ngày mượn, ngày trả.
Một số học sinh đưa ra các ý kiến như sau:$QMD$,
    '[{"key":"a","text":"Khoá chính của bảng BANDOC là SotheTV."},{"key":"b","text":"Để xuất ra danh sách tên sách khi bạn đọc có SotheTV bằng \"TV04\" chưa trả cho thư viện, ta chỉ cần truy xuất dữ liệu từ bảng MUONTRA."},{"key":"c","text":"Nhà trường yêu cầu bổ sung sách mới vào thư viện thì thông tin này lưu vào bảng BANDOC và bảng MUONTRA."},{"key":"d","text":"Một bạn đọc chưa lưu thông tin trong cơ sở dữ liệu đến thư viện mượn sách \"Tin học 12\". Phải nhập thông tin của bạn đọc đó vào bảng BANDOC trước sau đó mới nhập thông tin mượn sách vào bảng MUONTRA."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('6c974e59-6d28-4a5d-aa1b-58569c3b578b'::uuid, '{"a":true,"d":true,"b":false,"c":false}'::jsonb, $EXP$Đáp án chuẩn *(theo Đề thi thử TN THPT 2025 – Sở GD&ĐT Phú Yên)*:
- Ý **a)**: **Đúng**
- Ý **b)**: **Sai**
- Ý **c)**: **Sai**
- Ý **d)**: **Đúng**$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '5892d504-62a4-4741-aeb5-c7d1a6fa6fbd'::uuid, v_11f_ict, NULL, 'mcq', 'biet', 'ict',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Lào Cai

Mục đích chính của việc tạo liên kết dữ liệu trong CSDL là gì?$QMD$,
    '[{"key":"A","text":"Cho phép truy xuất dữ liệu từ nhiều bảng khác nhau một cách hiệu quả."},{"key":"B","text":"Giúp người dùng dễ dàng hiển thị dữ liệu theo ý muốn."},{"key":"C","text":"Hỗ trợ việc tạo báo cáo và phân tích dữ liệu."},{"key":"D","text":"Tạo điều kiện cập nhật dữ liệu nhanh chóng cho nhiều bảng liên quan."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('5892d504-62a4-4741-aeb5-c7d1a6fa6fbd'::uuid, '{"answer":"A"}'::jsonb, $EXP$Đáp án đúng là **A**: Cho phép truy xuất dữ liệu từ nhiều bảng khác nhau một cách hiệu quả. *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Lào Cai)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '4d6db5ea-44f1-480b-ac3d-8870ace321f1'::uuid, v_11f_ict, NULL, 'mcq', 'biet', 'ict',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 (OnthitotnghiepTHPT2025 - CHU DE 11F_Ngôn ngữ truy vấn SQL)

Trong truy vấn, hàm tập hợp SUM(SoLuong) dùng để làm gì?$QMD$,
    '[{"key":"A","text":"Đếm số lượng bản ghi."},{"key":"B","text":"Tính trung bình các giá trị trong cột SoLuong."},{"key":"C","text":"Tính tổng các giá trị trong cột SoLuong."},{"key":"D","text":"Tìm giá trị nhỏ nhất trong cột SoLuong."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('4d6db5ea-44f1-480b-ac3d-8870ace321f1'::uuid, '{"answer":"C"}'::jsonb, $EXP$Đáp án đúng là **C**: Tính tổng các giá trị trong cột SoLuong. *(theo đáp án gốc từ Đề thi thử TN THPT 2025 (OnthitotnghiepTHPT2025 - CHU DE 11F_Ngôn ngữ truy vấn SQL))*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'dd2f154f-c4b8-48dd-a0fd-7d0ae7e5acea'::uuid, v_11f_ict, NULL, 'mcq', 'hieu', 'ict',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 (OnthitotnghiepTHPT2025 - CHU DE 11F_Ngôn ngữ truy vấn SQL)

Câu lệnh nào sau đây dùng để đếm tổng số bản ghi (hàng) trong bảng KHACHHANG?$QMD$,
    '[{"key":"A","text":"COUNT KHACHHANG."},{"key":"B","text":"SELECT COUNT(KHACHHANG)."},{"key":"C","text":"SELECT COUNT(*) FROM KHACHHANG."},{"key":"D","text":"CALCULATE ROWS FROM KHACHHANG."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('dd2f154f-c4b8-48dd-a0fd-7d0ae7e5acea'::uuid, '{"answer":"C"}'::jsonb, $EXP$Đáp án đúng là **C**: SELECT COUNT(*) FROM KHACHHANG. *(theo đáp án gốc từ Đề thi thử TN THPT 2025 (OnthitotnghiepTHPT2025 - CHU DE 11F_Ngôn ngữ truy vấn SQL))*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '2bba8c67-c783-4be1-a813-4192abcac76b'::uuid, v_11f_ict, NULL, 'mcq', 'biet', 'ict',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 (OnthitotnghiepTHPT2025 - CHU DE 11F_Ngôn ngữ truy vấn SQL)

Mệnh đề nào được sử dụng trong câu lệnh SELECT để chỉ định điều kiện lọc bản ghi?$QMD$,
    '[{"key":"A","text":"GROUP BY."},{"key":"B","text":"ORDER BY."},{"key":"C","text":"WHERE."},{"key":"D","text":"HAVING."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('2bba8c67-c783-4be1-a813-4192abcac76b'::uuid, '{"answer":"C"}'::jsonb, $EXP$Đáp án đúng là **C**: WHERE. *(theo đáp án gốc từ Đề thi thử TN THPT 2025 (OnthitotnghiepTHPT2025 - CHU DE 11F_Ngôn ngữ truy vấn SQL))*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'fce0549c-b933-4aa8-a0e7-e1df1a229ef3'::uuid, v_11f_ict, NULL, 'mcq', 'hieu', 'ict',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 (OnthitotnghiepTHPT2025 - CHU DE 11F_Ngôn ngữ truy vấn SQL)

Giả sử bạn cần tính tổng tiền của tất cả các hóa đơn. Lệnh SQL nào sau đây là đúng?$QMD$,
    '[{"key":"A","text":"SELECT TONGTIEN FROM HOADON."},{"key":"B","text":"SELECT SUM(TongTien) FROM HOADON."},{"key":"C","text":"SELECT COUNT(TongTien) FROM HOADON."},{"key":"D","text":"SELECT TONG(TongTien) FROM HOADON."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('fce0549c-b933-4aa8-a0e7-e1df1a229ef3'::uuid, '{"answer":"B"}'::jsonb, $EXP$Đáp án đúng là **B**: SELECT SUM(TongTien) FROM HOADON. *(theo đáp án gốc từ Đề thi thử TN THPT 2025 (OnthitotnghiepTHPT2025 - CHU DE 11F_Ngôn ngữ truy vấn SQL))*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '817e946a-5532-4eaa-af16-a193770d6a0d'::uuid, v_11f_ict, NULL, 'mcq', 'biet', 'ict',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 (OnthitotnghiepTHPT2025 - CHU DE 11F_Ngôn ngữ truy vấn SQL)

Lệnh SQL nào sẽ trả về Tên sản phẩm, sắp xếp theo tên sản phẩm theo thứ tự tăng dần?$QMD$,
    '[{"key":"A","text":"SELECT TenSP FROM SanPham ORDER BY TenSP ASC."},{"key":"B","text":"SELECT TenSP FROM SanPham SORT BY TenSP."},{"key":"C","text":"SELECT TenSP FROM SanPham ORDER BY TenSP DESC."},{"key":"D","text":"SELECT TenSP FROM SanPham GROUP BY TenSP."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('817e946a-5532-4eaa-af16-a193770d6a0d'::uuid, '{"answer":"A"}'::jsonb, $EXP$Đáp án đúng là **A**: SELECT TenSP FROM SanPham ORDER BY TenSP ASC. *(theo đáp án gốc từ Đề thi thử TN THPT 2025 (OnthitotnghiepTHPT2025 - CHU DE 11F_Ngôn ngữ truy vấn SQL))*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'e92995b3-9f51-44c1-abc7-df7d33c9f3dc'::uuid, v_11f_ict, NULL, 'mcq', 'biet', 'ict',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 (OnthitotnghiepTHPT2025 - CHU DE 11F_Ngôn ngữ truy vấn SQL)

Mệnh đề nào được sử dụng để gom nhóm các bản ghi có cùng giá trị trong một hoặc nhiều cột?$QMD$,
    '[{"key":"A","text":"ORDER BY."},{"key":"B","text":"GROUP BY."},{"key":"C","text":"SORT BY."},{"key":"D","text":"CLUSTER BY."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('e92995b3-9f51-44c1-abc7-df7d33c9f3dc'::uuid, '{"answer":"B"}'::jsonb, $EXP$Đáp án đúng là **B**: GROUP BY. *(theo đáp án gốc từ Đề thi thử TN THPT 2025 (OnthitotnghiepTHPT2025 - CHU DE 11F_Ngôn ngữ truy vấn SQL))*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '13ffa3dc-f947-45b6-a991-68eef5ce5a92'::uuid, v_11f_ict, NULL, 'mcq', 'hieu', 'ict',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 (OnthitotnghiepTHPT2025 - CHU DE 11F_Ngôn ngữ truy vấn SQL)

Để sắp xếp kết quả truy vấn theo cột DiemTB (Điểm trung bình) giảm dần, ta dùng mệnh đề nào?$QMD$,
    '[{"key":"A","text":"SORT BY DiemTB DESCENDING."},{"key":"B","text":"ORDER BY DiemTB DESC."},{"key":"C","text":"GROUP BY DiemTB DESC."},{"key":"D","text":"ARRANGE BY DiemTB."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('13ffa3dc-f947-45b6-a991-68eef5ce5a92'::uuid, '{"answer":"B"}'::jsonb, $EXP$Đáp án đúng là **B**: ORDER BY DiemTB DESC. *(theo đáp án gốc từ Đề thi thử TN THPT 2025 (OnthitotnghiepTHPT2025 - CHU DE 11F_Ngôn ngữ truy vấn SQL))*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '84157d0b-a986-4a9e-a1ed-b7c6b2745bc0'::uuid, v_11f_ict, NULL, 'mcq', 'biet', 'ict',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 (OnthitotnghiepTHPT2025 - CHU DE 11F_Ngôn ngữ truy vấn SQL)

Khi cần kết nối dữ liệu từ hai bảng (HOCSINH và DIEM) dựa trên trường MaHS chung, mệnh đề nào là bắt buộc phải có trong điều kiện JOIN?$QMD$,
    '[{"key":"A","text":"ON HOCSINH.MaHS = DIEM.MaHS."},{"key":"B","text":"WHERE HOCSINH.MaHS > DI001."},{"key":"C","text":"GROUP BY MaHS."},{"key":"D","text":"HAVING HOCSINH.MaHS = DIEM.MaHS."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('84157d0b-a986-4a9e-a1ed-b7c6b2745bc0'::uuid, '{"answer":"A"}'::jsonb, $EXP$Đáp án đúng là **A**: ON HOCSINH.MaHS = DIEM.MaHS. *(theo đáp án gốc từ Đề thi thử TN THPT 2025 (OnthitotnghiepTHPT2025 - CHU DE 11F_Ngôn ngữ truy vấn SQL))*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'c3d2fa72-b0b7-4ff8-afb8-79a6e1f56b60'::uuid, v_11f_ict, NULL, 'true_false_group', 'van_dung', 'ict',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Phú Yên

Để xây dựng hệ thống quản lý cho cửa hàng kinh doanh đồ điện tử, cần tạo cơ sở dữ liệu gồm các bảng:
SANPHAM(MaSP, TenSP, NgaySX, Dongia) lưu thông tin: mã sản phẩm, tên sản phẩm, ngày sản xuất và giá tiền sản phẩm.
KHACHHANG(MaKH, TenKH, Dienthoai) lưu thông tin: mã khách hàng, tên khách hàng và số điện thoại.
DONHANG(MaDH, MaKH, MaSP, SoLuong) lưu thông tin: mã hóa đơn, mã khách hàng, mã sản phẩm, số lượng, đơn giá.
Trong quá trình thảo luận có những ý kiến sau:$QMD$,
    '[{"key":"a","text":"Để tính thành tiền cho một hóa đơn của một khách hàng khi biết số lượng và đơn giá cần truy xuất các bảng DONHANG và bảng KHACHHANG."},{"key":"b","text":"Trường MaKH và MaSP trong bảng DONHANG là khóa ngoại."},{"key":"c","text":"Để xem số lượng sản phẩm \"Tivi LG\" đã bán được bao nhiêu ta thực hiện câu lệnh sau: SELECT SANPHAM.TenSP, SUM(DONHANG.SoLuong) AS TongSoLuong FROM DONHANG INNER JOIN SANPHAM ON SANPHAM.MaSP = DONHANG.MaKH WHERE SANPHAM.TenSP = \"Tivi LG\""},{"key":"d","text":"Bảng KHACHHANG và bảng DONHANG liên kết nhau thông qua trường khóa MaKH."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('c3d2fa72-b0b7-4ff8-afb8-79a6e1f56b60'::uuid, '{"b":true,"d":true,"a":false,"c":false}'::jsonb, $EXP$Đáp án chuẩn *(theo Đề thi thử TN THPT 2025 – Sở GD&ĐT Phú Yên)*:
- Ý **a)**: **Sai**
- Ý **b)**: **Đúng**
- Ý **c)**: **Sai**
- Ý **d)**: **Đúng**$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '55a821d5-fab1-426e-ae9e-fd39627a2356'::uuid, v_11f_ict, NULL, 'true_false_group', 'van_dung', 'ict',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – THPT Chuyên Hạ Long

Trường THPT chuyên Hạ Long tổ chức cho học khối 12 làm một bài đánh giá năng lực. Trong CSDL quản lý bài đánh giá này có 3 bảng với cấu trúc như sau:
Bảng HOCSINH (SBD, HoTen, NgaySinh, Lop) lưu thông tin Số báo danh, Họ và tên, Ngày sinh và Lớp.
Bảng DANHPHACH (SBD, Phach) lưu thông tin Số báo danh và Số phách.
Bảng DIEM (Phach, Diem) lưu thông tin Số phách và Điểm đánh giá năng lực.
Một số học sinh có ý kiến về việc sử dụng các phần mềm khai thác cơ sở dữ liệu trên như sau:$QMD$,
    '[{"key":"a","text":"Thuộc tính SBD là khóa ngoài của bảng DANHPHACH."},{"key":"b","text":"Bảng DIEM liên kết với bảng DANHPHACH thông qua thuộc tính Phach."},{"key":"c","text":"Để đưa ra được danh sách gồm Họ và tên, Ngày sinh, Lớp, Điểm đánh giá năng lực thì cần phải thực hiện thao tác truy vấn có liên kết cả 3 bảng trên thông qua các trường khóa."},{"key":"d","text":"Trong phần mềm quản trị cơ sở dữ liệu, để đưa ra số lượng học sinh có điểm đánh giá năng lực dưới 5 thì chỉ cần dựa trên bảng DIEM."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('55a821d5-fab1-426e-ae9e-fd39627a2356'::uuid, '{"a":true,"b":true,"c":true,"d":true}'::jsonb, $EXP$Đáp án chuẩn *(theo Đề thi thử TN THPT 2025 – THPT Chuyên Hạ Long)*:
- Ý **a)**: **Đúng**
- Ý **b)**: **Đúng**
- Ý **c)**: **Đúng**
- Ý **d)**: **Đúng**$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'd7f0aa69-8a12-4fcb-a2b5-fadc79779bb7'::uuid, v_11f_ict, NULL, 'true_false_group', 'van_dung', 'ict',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Bắc Ninh

Cho cơ sở dữ liệu về quản lý đăng ký môn học của một trường đại học có cấu trúc gồm ba bảng sau:
SINHVIEN (MaSV, TenSV, Lop): lưu thông tin sinh viên tương ứng mã sinh viên, tên sinh viên, lớp học.
MONHOC (MaMH, TenMH, SoTinChi): lưu thông tin môn học tương ứng mã môn học, tên môn học, số tín chỉ.
DANGKY (MaSV, MaMH, HocKy): lưu thông tin về việc sinh viên đăng ký môn học theo từng học kỳ tương ứng mã sinh viên, mã môn học, học kỳ.
Một số học sinh đã đưa ra các ý kiến về việc sử dụng các phần mềm cập nhật và khai thác cơ sở dữ liệu ở trên như sau:$QMD$,
    '[{"key":"a","text":"Phần mềm MySQL cho phép lọc được các bản ghi đã đăng ký ở “Học kỳ 1”."},{"key":"b","text":"MySQL tự động đảm bảo tính toàn vẹn dữ liệu giữa các bảng dữ liệu (SINHVIEN, MONHOC, DANGKY), tức là: bạn xóa một sinh viên ở bảng SINHVIEN, thì các bản ghi liên quan ở bảng DANGKY cũng bị xóa và có cảnh báo."},{"key":"c","text":"Để tìm danh sách các môn học mà một sinh viên đã đăng ký trong phần mềm quản trị cơ sở dữ liệu, cần thiết kế một truy vấn (Query) kết nối bảng DANGKY với bảng MONHOC."},{"key":"d","text":"Phần mềm quản trị cơ sở dữ liệu có thể tính tổng số tín chỉ của một học sinh đã đăng ký trong một kỳ dựa trên chỉ một bảng DANGKY."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('d7f0aa69-8a12-4fcb-a2b5-fadc79779bb7'::uuid, '{"a":true,"c":true,"b":false,"d":false}'::jsonb, $EXP$Đáp án chuẩn *(theo Đề thi thử TN THPT 2025 – Sở GD&ĐT Bắc Ninh)*:
- Ý **a)**: **Đúng**
- Ý **b)**: **Sai**
- Ý **c)**: **Đúng**
- Ý **d)**: **Sai**$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '2048eadd-9ae7-4580-a41b-dcbc71dd59e7'::uuid, v_11f_ict, NULL, 'true_false_group', 'van_dung', 'ict',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Đà Nẵng

Lan được giao nhiệm vụ thiết kế một cơ sở dữ liệu quản lí thư viện trường học. Hệ thống cần lưu trữ thông tin về sách, bạn đọc và việc mượn sách. Cụ thể:
Bảng SACH (idSach, TuaSach, TacGia, NhaXuatBan, NamXuatBan) dùng để lưu mã sách, tựa đề, tác giả, nhà xuất bản và năm xuất bản.
Bảng BANDOC (idBD, HoTen, Lop, NgaySinh, SDT) để lưu mã bạn đọc, họ tên, lớp, ngày sinh, và số điện thoại.
Bảng MUONSACH (idPhieu, idBD, idSach, NgayMuon, NgayTra) để lưu mã phiếu mượn, mã bạn đọc, mã sách, ngày mượn và ngày trả.
Sau khi xem sơ đồ CSDL, một người bạn của Lan đã đưa ra các nhận xét sau:$QMD$,
    '[{"key":"a","text":"Mỗi phiếu mượn sách chỉ tương ứng với một sách và một bạn đọc, vì vậy mối quan hệ giữa bảng MUONSACH và bảng SACH là 1-n."},{"key":"b","text":"Nên sử dụng biểu mẫu nhập liệu để giúp nhân viên thư viện nhập thông tin bạn đọc nhanh chóng và hạn chế sai sót."},{"key":"c","text":"Một bạn đọc có thể mượn nhiều sách cùng lúc và được mượn cùng một cuốn sách hai lần trong cùng một ngày."},{"key":"d","text":"Lệnh truy vấn sau sẽ hiển thị họ tên, lớp, số điện thoại của các bạn đọc đã mượn cuốn sách có idSach là ''S01'': SeLeCT BANDOC.HoTen, BANDOC.Lop, BANDOC.SDT FROM BANDOC WHERE MUONSACH.idSach = ''S01'';"}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('2048eadd-9ae7-4580-a41b-dcbc71dd59e7'::uuid, '{"a":true,"b":true,"c":false,"d":false}'::jsonb, $EXP$Đáp án chuẩn *(theo Đề thi thử TN THPT 2025 – Sở GD&ĐT Đà Nẵng)*:
- Ý **a)**: **Đúng**
- Ý **b)**: **Đúng**
- Ý **c)**: **Sai**
- Ý **d)**: **Sai**$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '1964e525-a4db-49bf-ae09-3fe48a38fc78'::uuid, v_11f_ict, NULL, 'true_false_group', 'van_dung', 'ict',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Bến Tre

Trong một khóa học về cơ sở dữ liệu, các sinh viên được giao nhiệm vụ thực hành tạo và khai thác một cơ sở dữ liệu dùng để quản lý thông tin sinh viên và điểm số của họ. Các sinh viên sử dụng hệ quản trị cơ sở dữ liệu phổ biến như MySQL hoặc PostgreSQL để thiết kế bảng, nhập dữ liệu và thực hiện truy vấn nhằm rút ra thông tin cần thiết.
Cơ sở dữ liệu bao gồm hai bảng chính:
SINHVIEN (MaSV, TenSV, Lop)
DIEM (MaSV, MonHoc, Diem)
Sinh viên cần thực hiện các thao tác như tạo bảng, thêm dữ liệu, và viết các truy vấn SQL để lấy thông tin về điểm số sinh viên theo từng môn học.Các nhận xét từ sinh viên:$QMD$,
    '[{"key":"a","text":"Cơ sở dữ liệu giúp lưu trữ và quản lý thông tin một cách hiệu quả hơn so với việc lưu trữ trong file văn bản."},{"key":"b","text":"Trong bảng SINHVIEN, MaSV là một trường không bắt buộc và có thể để trống."},{"key":"c","text":"Việc viết truy vấn JOIN có thể giúp kết hợp dữ liệu từ bảng SINHVIEN và bảng DIEM để lấy thông tin điểm số của sinh viên theo lớp học."},{"key":"d","text":"Sinh viên có thể viết truy vấn để tính trung bình điểm của từng sinh viên trong bảng DIEM và kết hợp kết quả với thông tin cá nhân từ bảng SINHVIEN để tạo ra báo cáo tổng hợp. -----------------------------------------------"}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('1964e525-a4db-49bf-ae09-3fe48a38fc78'::uuid, '{"a":true,"c":true,"d":true,"b":false}'::jsonb, $EXP$Đáp án chuẩn *(theo Đề thi thử TN THPT 2025 – Sở GD&ĐT Bến Tre)*:
- Ý **a)**: **Đúng**
- Ý **b)**: **Sai**
- Ý **c)**: **Đúng**
- Ý **d)**: **Đúng**$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'da5e2f7b-2e0b-42dd-a06a-ab956c7457a9'::uuid, v_11f_ict, NULL, 'true_false_group', 'van_dung', 'ict',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Bắc Ninh

Ngày nay, với thời đại công nghệ số phát triển như vũ bão các kênh giải trí trở nên đa dạng và khó kiểm soát. Phim ảnh là một lĩnh vực được quan tâm. Để hỗ trợ việc quản lý cơ sở dữ liệu ở lĩnh vực này người ta xây dựng một phần mềm với cơ sở dữ liệu quan hệ gồm 3 bảng có cấu trúc như sau:
PHIM (MaPhim, TenPhim, NamPH): lưu các thông tin về phim tương ứng mã phim, tên phim, năm phát hành.
DIENVIEN ( MaDv, TenDv, NgaySinh, DiaChi): lưu các thông tin về diễn viên tương ứng mã diễn viên, tên diễn viên, ngày sinh, địa chỉ.
VAIDIEN (  MaPhim, MaDv, TenVaiDien) lưu các thông tin về các vai diễn tương ứng mã phim, mã diễn viên, tên vai diễn.
Sau khi tìm hiểu dữ liệu của phần mềm, các bạn học sinh đã đưa ra các nhận xét sau đây:$QMD$,
    '[{"key":"a","text":"Để thực hiện việc cập nhật dữ liệu, người ta thực hiện các thao tác thêm, sửa, xóa, sắp xếp trên dữ liệu trong các bảng."},{"key":"b","text":"Bảng VAIDIEN thể hiện mối quan hệ 1: 1 giữa phim và diễn viên."},{"key":"c","text":"Nếu muốn tìm tất cả các bộ phim mà diễn viên “Lý Hùng” đã tham gia, cần kết nối 3 bảng: PHIM, DIENVIEN và VAIDIEN."},{"key":"d","text":"Nếu xóa một dòng trong bảng PHIM, để tránh lỗi ràng buộc toàn vẹn, cần đảm bảo các dòng liên quan trong bảng VAIDIEN đã được xóa trước."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('da5e2f7b-2e0b-42dd-a06a-ab956c7457a9'::uuid, '{"c":true,"d":true,"a":false,"b":false}'::jsonb, $EXP$Đáp án chuẩn *(theo Đề thi thử TN THPT 2025 – Sở GD&ĐT Bắc Ninh)*:
- Ý **a)**: **Sai**
- Ý **b)**: **Sai**
- Ý **c)**: **Đúng**
- Ý **d)**: **Đúng**$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'e6f4c66a-866c-4312-ab82-888ad54e756e'::uuid, v_11f_ict, NULL, 'true_false_group', 'van_dung', 'ict',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 (OnthitotnghiepTHPT2025 - CHU DE 11F_Ngôn ngữ truy vấn SQL)

Giả sử bạn có bảng NHANVIEN (MaNV, HoTen, Luong, MaPB). Bạn muốn lấy ra MaPB và LuongTrungBinh của phòng ban có LuongTrungBinh > 5.000.000. Bạn hãy đánh giá tính đúng - sai của các mệnh đề trong truy vấn sau:$QMD$,
    '[{"key":"a","text":"SELECT MaPB, AVG(Luong) AS LuongTrungBinh."},{"key":"b","text":"FROM NHANVIEN."},{"key":"c","text":"WHERE LuongTrungBinh > 5000000."},{"key":"d","text":"GROUP BY MaPB."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('e6f4c66a-866c-4312-ab82-888ad54e756e'::uuid, '{"a":true,"b":true,"d":true,"c":false}'::jsonb, $EXP$Đáp án chuẩn *(theo Đề thi thử TN THPT 2025 (OnthitotnghiepTHPT2025 - CHU DE 11F_Ngôn ngữ truy vấn SQL))*:
- Ý **a)**: **Đúng**
- Ý **b)**: **Đúng**
- Ý **c)**: **Sai**
- Ý **d)**: **Đúng**$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '4c3ff214-4c3a-4af0-aa4e-cc1653d193c1'::uuid, v_11f_ict, NULL, 'true_false_group', 'van_dung', 'ict',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 (TIN HOC - Tin_0533)

Thầy E thiết kế cơ sở dữ liệu Quản lý giáo viên gồm 3 bảng như sau:
● GV (MaGV, TenGV, SDT): khóa chính MaGV, lưu thông tin mã giáo viên, tên giáo viên, số điện thoại.
● MH (MaMH, TenMH): khóa chính MaMH, lưu thông tin mã môn học, tên môn học.
● PC (MaGV, MaMH): khóa chính MaGV và MaMH, lưu thông tin mã giáo viên, mã môn học mà giáo viên được phân công dạy.
Thầy E có một số chia sẻ về thiết kế trên như sau:$QMD$,
    '[{"key":"a","text":"Lệnh SELECT GV.TenGV FROM GV JOIN PC ON GV.MaGV = PC.MaGV JOIN MH ON PC.MaMH = MH.MaMH WHERE MH.TenMH = ''Tin học''; dùng để hiển thị tên giáo viên được phân công dạy môn Tin học"},{"key":"b","text":"Một giáo viên có thể dạy nhiều môn, một môn có thể có nhiều giáo viên dạy"},{"key":"c","text":"Để hiển thị tên giáo viên có số điện thoại 0123456789 trong bảng GV thì câu lệnh SQL là SELECT TenGV FORM GV WHERE SDT = ''0123456789''"},{"key":"d","text":"Lệnh SELECT * FROM PC cho kết quả gồm tất cả thông tin của giáo viên và môn học"}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('4c3ff214-4c3a-4af0-aa4e-cc1653d193c1'::uuid, '{"a":true,"b":true,"c":false,"d":false}'::jsonb, $EXP$Đáp án chuẩn *(theo Đề thi thử TN THPT 2025 (TIN HOC - Tin_0533))*:
- Ý **a)**: **Đúng**
- Ý **b)**: **Đúng**
- Ý **c)**: **Sai**
- Ý **d)**: **Sai**$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'ef35029f-acd1-47a5-a795-05d4e898cc08'::uuid, v_11f_ict, NULL, 'mcq', 'biet', 'ict',
    $QMD$> 🏛️ **Nguồn:** Hướng dẫn ôn thi TN THPT môn Tin học – NXBGDVN

Trong SQL, mệnh đề nào sau đây được dùng để lọc các **nhóm dữ liệu** sau khi đã thực hiện `GROUP BY`?$QMD$,
    '[{"key":"A","text":"WHERE"},{"key":"B","text":"HAVING"},{"key":"C","text":"ORDER BY"},{"key":"D","text":"DISTINCT"}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('ef35029f-acd1-47a5-a795-05d4e898cc08'::uuid, '{"answer":"B"}'::jsonb, $EXP$`WHERE` lọc từng bản ghi trước khi gom nhóm; `HAVING` lọc điều kiện trên kết quả các hàm tổng hợp (`COUNT`, `SUM`, `AVG`) sau `GROUP BY`.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '50ac43c2-a95a-4766-a136-5e49cd77d039'::uuid, v_11f_ict, NULL, 'mcq', 'biet', 'ict',
    $QMD$> 🏛️ **Nguồn:** Hướng dẫn ôn thi TN THPT môn Tin học – NXBGDVN

Trong quá trình thiết kế bảng CSDL bằng HeidiSQL/MySQL, thuộc tính `AUTO_INCREMENT` thường dùng cho cột nào?$QMD$,
    '[{"key":"A","text":"Cột lưu họ tên khách hàng"},{"key":"B","text":"Cột khóa chính số nguyên tự động tăng"},{"key":"C","text":"Cột lưu ngày tháng năm sinh"},{"key":"D","text":"Cột lưu địa chỉ email"}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('50ac43c2-a95a-4766-a136-5e49cd77d039'::uuid, '{"answer":"B"}'::jsonb, $EXP$`AUTO_INCREMENT` tự động sinh số nguyên tăng dần duy nhất cho cột khóa chính mỗi khi thêm bản ghi mới.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '783c1638-5470-4ece-a68c-471e218ea9cb'::uuid, v_11f_ict, NULL, 'mcq', 'hieu', 'ict',
    $QMD$> 🏛️ **Nguồn:** Hướng dẫn ôn thi TN THPT môn Tin học – NXBGDVN

Khi thiết lập ràng buộc khóa ngoài (`FOREIGN KEY`) giữa bảng `MUONSACH` và bảng `SACH`, hành động nào sau đây sẽ bị hệ QTCSDL từ chối để đảm bảo toàn vẹn tham chiếu?$QMD$,
    '[{"key":"A","text":"Thêm một cuốn sách mới vào bảng SACH."},{"key":"B","text":"Thêm một phiếu mượn vào bảng MUONSACH với mã sách chưa tồn tại trong bảng SACH."},{"key":"C","text":"Truy vấn danh sách tất cả các phiếu mượn trong tháng."},{"key":"D","text":"Sắp xếp danh sách sách theo tên tăng dần."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('783c1638-5470-4ece-a68c-471e218ea9cb'::uuid, '{"answer":"B"}'::jsonb, $EXP$Ràng buộc toàn vẹn tham chiếu yêu cầu mọi giá trị khóa ngoài ở bảng con phải khớp với một giá trị khóa chính đã tồn tại ở bảng cha.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '9136faa6-5b09-4e0e-a007-21c5ce25c7b5'::uuid, v_11f_ict, NULL, 'mcq', 'hieu', 'ict',
    $QMD$> 🏛️ **Nguồn:** Hướng dẫn ôn thi TN THPT môn Tin học – NXBGDVN

Câu lệnh SQL nào dưới đây đếm số học sinh theo từng lớp từ bảng `HOCSINH(MaHS, HoTen, Lop)`?$QMD$,
    '[{"key":"A","text":"SELECT Lop, COUNT(*) FROM HOCSINH GROUP BY Lop;"},{"key":"B","text":"SELECT Lop, SUM(*) FROM HOCSINH GROUP BY Lop;"},{"key":"C","text":"SELECT Lop, COUNT(*) FROM HOCSINH ORDER BY Lop;"},{"key":"D","text":"SELECT Lop, AVG(*) FROM HOCSINH WHERE Lop;"}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('9136faa6-5b09-4e0e-a007-21c5ce25c7b5'::uuid, '{"answer":"A"}'::jsonb, $EXP$Để thống kê số lượng bản ghi theo từng nhóm lớp, kết hợp hàm đếm `COUNT(*)` với mệnh đề `GROUP BY Lop`.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '7bd52723-035e-4351-a739-61d383b7e368'::uuid, v_11f_ict, NULL, 'mcq', 'biet', 'ict',
    $QMD$> 🏛️ **Nguồn:** Hướng dẫn ôn thi TN THPT môn Tin học – NXBGDVN

Khi thực hành cập nhật dữ liệu bằng câu lệnh `UPDATE`, nếu quên mệnh đề `WHERE` thì điều gì sẽ xảy ra?$QMD$,
    '[{"key":"A","text":"Hệ thống tự động chỉ cập nhật bản ghi đầu tiên."},{"key":"B","text":"Không có bản ghi nào bị thay đổi."},{"key":"C","text":"Toàn bộ các bản ghi trong bảng đều bị cập nhật theo giá trị mới."},{"key":"D","text":"Bảng dữ liệu sẽ bị xóa khỏi CSDL."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('7bd52723-035e-4351-a739-61d383b7e368'::uuid, '{"answer":"C"}'::jsonb, $EXP$Thiếu `WHERE` trong `UPDATE` (hoặc `DELETE`) sẽ áp dụng thao tác lên tất cả các dòng trong bảng — lỗi rất nguy hiểm khi thao tác CSDL.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '55e71d30-3df6-4669-a4fa-c60c8165daeb'::uuid, v_11f_ict, NULL, 'mcq', 'van_dung', 'ict',
    $QMD$> 🏛️ **Nguồn:** Hướng dẫn ôn thi TN THPT môn Tin học – NXBGDVN

Cho bảng `HOADON(MaHD, MaKH, ThanhTien)`. Câu lệnh nào tìm những khách hàng có **tổng tiền mua hàng lớn hơn 5 000 000**?$QMD$,
    '[{"key":"A","text":"SELECT MaKH, SUM(ThanhTien) FROM HOADON WHERE SUM(ThanhTien) > 5000000 GROUP BY MaKH;"},{"key":"B","text":"SELECT MaKH, SUM(ThanhTien) FROM HOADON GROUP BY MaKH HAVING SUM(ThanhTien) > 5000000;"},{"key":"C","text":"SELECT MaKH, COUNT(ThanhTien) FROM HOADON GROUP BY MaKH HAVING COUNT(ThanhTien) > 5000000;"},{"key":"D","text":"SELECT MaKH FROM HOADON ORDER BY ThanhTien > 5000000;"}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('55e71d30-3df6-4669-a4fa-c60c8165daeb'::uuid, '{"answer":"B"}'::jsonb, $EXP$Điều kiện lọc trên hàm tổng hợp `SUM(ThanhTien)` bắt buộc phải đặt trong mệnh đề `HAVING` sau `GROUP BY MaKH`.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '50a779ec-f67a-4217-ada8-542755243444'::uuid, v_11f_ict, NULL, 'mcq', 'biet', 'ict',
    $QMD$> 🏛️ **Nguồn:** Hướng dẫn ôn thi TN THPT môn Tin học – NXBGDVN

Trong CSDL quản lí âm nhạc gồm bảng `BANTHUAM(idBanthuam, idBannhac, idCasi)` và `CASI(idCasi, tenCasi)`, cột `idCasi` trong bảng `BANTHUAM` đóng vai trò gì?$QMD$,
    '[{"key":"A","text":"Khóa chính duy nhất của bảng BANTHUAM"},{"key":"B","text":"Khóa ngoài tham chiếu tới khóa chính idCasi của bảng CASI"},{"key":"C","text":"Chỉ mục toàn văn bản"},{"key":"D","text":"Thuộc tính tính toán tự động"}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('50a779ec-f67a-4217-ada8-542755243444'::uuid, '{"answer":"B"}'::jsonb, $EXP$`idCasi` trong `BANTHUAM` là khóa ngoài (Foreign Key) liên kết tới khóa chính `idCasi` của bảng `CASI`.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '6076e7bf-a72f-445d-a1cf-40043dafe8e2'::uuid, v_11f_ict, NULL, 'mcq', 'hieu', 'ict',
    $QMD$> 🏛️ **Nguồn:** Hướng dẫn ôn thi TN THPT môn Tin học – NXBGDVN

Tại sao nên tách thông tin quản lí thư viện thành các bảng riêng (`SACH`, `BANDOC`, `MUONSACH`) thay vì gộp tất cả vào một bảng tính duy nhất?$QMD$,
    '[{"key":"A","text":"Để tăng dung lượng tệp lưu trữ trên ổ đĩa."},{"key":"B","text":"Để giảm dư thừa dữ liệu, tránh mâu thuẫn khi cập nhật và dễ dàng truy vấn thống kê."},{"key":"C","text":"Vì hệ QTCSDL không cho phép tạo bảng có quá 5 cột."},{"key":"D","text":"Để không cần dùng khóa chính khi truy vấn."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('6076e7bf-a72f-445d-a1cf-40043dafe8e2'::uuid, '{"answer":"B"}'::jsonb, $EXP$Tách bảng theo mô hình quan hệ giúp loại bỏ lặp dữ liệu thừa, đảm bảo tính nhất quán khi sửa đổi và tăng hiệu quả khai thác.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'd26d5487-bac2-4839-aefd-0447ed222f8b'::uuid, v_11f_cs, NULL, 'mcq', 'biet', 'cs',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 (OnthitotnghiepTHPT2025 - CHU DE 11F_Ngôn ngữ truy vấn SQL)

Trong SQL, câu lệnh nào được sử dụng để định nghĩa cấu trúc dữ liệu, ví dụ như tạo bảng mới?$QMD$,
    '[{"key":"A","text":"SELECT."},{"key":"B","text":"UPDATE."},{"key":"C","text":"CREATE."},{"key":"D","text":"INSERT."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('d26d5487-bac2-4839-aefd-0447ed222f8b'::uuid, '{"answer":"C"}'::jsonb, $EXP$Đáp án đúng là **C**: CREATE. *(theo đáp án gốc từ Đề thi thử TN THPT 2025 (OnthitotnghiepTHPT2025 - CHU DE 11F_Ngôn ngữ truy vấn SQL))*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '04cb5c5a-10a6-43bc-ad62-4234ff7f973a'::uuid, v_11f_cs, NULL, 'true_false_group', 'van_dung', 'cs',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – THPT Chuyên Hạ Long

Chọn một trong hai ngôn ngữ Python hoặc C++ để tìm hiểu một hàm dưới đây:

```python
def Ham(A):
n = len(A)
m = A[0]
for i in range(1, n):
if A[i] > m:
m = A[i]
return m
```

Một học sinh nhận xét về hàm trên như sau:$QMD$,
    '[{"key":"a","text":"Hàm trả lại giá trị lớn nhất trong mảng A."},{"key":"b","text":"Hàm thể hiện ý tưởng của thuật toán là duyệt qua tất cả các phần tử của mảng."},{"key":"c","text":"Độ phức tạp thời gian tính của hàm trên là O(n)."},{"key":"d","text":"Với giá trị trong mảng A=[3, 7, 2, 9], hàm trả về giá trị là 3."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('04cb5c5a-10a6-43bc-ad62-4234ff7f973a'::uuid, '{"a":true,"b":true,"c":true,"d":false}'::jsonb, $EXP$Đáp án chuẩn *(theo Đề thi thử TN THPT 2025 – THPT Chuyên Hạ Long)*:
- Ý **a)**: **Đúng**
- Ý **b)**: **Đúng**
- Ý **c)**: **Đúng**
- Ý **d)**: **Sai**$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'f1f70c38-7ae0-435e-a829-e5d28d441954'::uuid, v_11f_cs, NULL, 'true_false_group', 'van_dung', 'cs',
    $QMD$> 🏛️ **Nguồn:** Đề tham khảo TN THPT 2025 (Mã 0529)

Cho hàm sau đây được viết bằng ngôn ngữ lập trình Python và C++:

```python
def F(A, n):
for i in range(1, n):
x = A[i]
j = i - 1
while j >= 0 and A[j] > x:
A[j + 1] = A[j]
j = j - 1
A[j + 1] = x
return (A[0] + An // 2]) / 2
```

Sau khi chọn một trong hai ngôn ngữ Python hoặc C++ để tìm hiểu hàm trên, một số bạn học sinh đã nêu các ý kiến sau:$QMD$,
    '[{"key":"a","text":"Mảng A biểu diễn cấu trúc dữ liệu hàng đợi (Queue)."},{"key":"b","text":"Nếu dữ liệu đầu vào là mảng A gồm n phần tử đã được sắp xếp theo chiều không giảm thì các câu lệnh tại Dòng 6 và Dòng 7 không được thực hiện lần nào."},{"key":"c","text":"Nếu dữ liệu đầu vào là n = 6 và mảng A là (9, 7, 5, 2, 4, 6) thì sau khi câu lệnh for tại Dòng 2 thực hiện lần lặp thứ 2, giá trị của mảng A là (2, 5, 7, 9, 4, 6)."},{"key":"d","text":"Nếu dữ liệu đầu vào là n = 7 và mảng A là (8, 6, 4, 2, 3, 5, 7) thì hàm trả về giá trị 3.5."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('f1f70c38-7ae0-435e-a829-e5d28d441954'::uuid, '{"b":true,"d":true,"a":false,"c":false}'::jsonb, $EXP$Đáp án chuẩn *(theo Đề tham khảo TN THPT 2025 (Mã 0529))*:
- Ý **a)**: **Sai**
- Ý **b)**: **Đúng**
- Ý **c)**: **Sai**
- Ý **d)**: **Đúng**$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '6bcd0d7a-b457-4fa0-a3e9-d0ad07ae9765'::uuid, v_11f_cs, NULL, 'mcq', 'biet', 'cs',
    $QMD$> 🏛️ **Nguồn:** Hướng dẫn ôn thi TN THPT môn Tin học – NXBGDVN

Phát biểu nào sau đây về **mảng một chiều** là đúng?$QMD$,
    '[{"key":"A","text":"Cấu trúc dữ liệu tuyến tính bao gồm các phần tử có cùng kiểu dữ liệu, truy cập trực tiếp qua chỉ số."},{"key":"B","text":"Cấu trúc dữ liệu cây phân cấp không có chỉ số."},{"key":"C","text":"Chỉ lưu được duy nhất 1 phần tử."},{"key":"D","text":"Không thể duyệt các phần tử bằng vòng lặp."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('6bcd0d7a-b457-4fa0-a3e9-d0ad07ae9765'::uuid, '{"answer":"A"}'::jsonb, $EXP$Mảng một chiều là cấu trúc dữ liệu tuyến tính lưu các phần tử cùng kiểu, cho phép truy cập trực tiếp `a[i]` với độ phức tạp `O(1)`.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '41cd7c75-4e99-45f2-ac52-32f7c6aeaa50'::uuid, v_11f_cs, NULL, 'mcq', 'biet', 'cs',
    $QMD$> 🏛️ **Nguồn:** Hướng dẫn ôn thi TN THPT môn Tin học – NXBGDVN

Trong Python, cách truy cập phần tử ở **hàng có chỉ số 1, cột có chỉ số 2** của mảng hai chiều `a` là:$QMD$,
    '[{"key":"A","text":"a[1, 2]"},{"key":"B","text":"a[1][2]"},{"key":"C","text":"a(1)(2)"},{"key":"D","text":"a[2][1]"}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('41cd7c75-4e99-45f2-ac52-32f7c6aeaa50'::uuid, '{"answer":"B"}'::jsonb, $EXP$Với danh sách lồng nhau biểu diễn mảng 2 chiều trong Python, `a[i][j]` truy cập hàng `i`, cột `j`.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '7c6bcee7-13df-4ffc-ad39-e5d277bd13ff'::uuid, v_11f_cs, NULL, 'mcq', 'biet', 'cs',
    $QMD$> 🏛️ **Nguồn:** Hướng dẫn ôn thi TN THPT môn Tin học – NXBGDVN

Điều kiện bắt buộc để áp dụng thuật toán **Tìm kiếm nhị phân (Binary Search)** trên mảng `a` là gì?$QMD$,
    '[{"key":"A","text":"Mảng phải có số phần tử là số chẵn."},{"key":"B","text":"Mảng phải đã được sắp xếp theo thứ tự (tăng dần hoặc giảm dần)."},{"key":"C","text":"Mảng chỉ chứa các số nguyên dương."},{"key":"D","text":"Mảng không được vượt quá 100 phần tử."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('7c6bcee7-13df-4ffc-ad39-e5d277bd13ff'::uuid, '{"answer":"B"}'::jsonb, $EXP$Tìm kiếm nhị phân dựa trên việc so sánh với phần tử giữa để loại bỏ một nửa mảng, nên mảng bắt buộc phải đã sắp xếp.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '5f3e6458-d89e-4d2d-a50e-eafea9728a68'::uuid, v_11f_cs, NULL, 'mcq', 'hieu', 'cs',
    $QMD$> 🏛️ **Nguồn:** Hướng dẫn ôn thi TN THPT môn Tin học – NXBGDVN

Cho mảng đã sắp xếp `a = [1, 3, 4, 5, 6, 7, 9]`. Thuật toán **Tìm kiếm nhị phân** (với `mid = (left + right) // 2`) cần bao nhiêu bước so sánh để tìm thấy `k = 3`?$QMD$,
    '[{"key":"A","text":"1 bước"},{"key":"B","text":"2 bước"},{"key":"C","text":"3 bước"},{"key":"D","text":"4 bước"}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('5f3e6458-d89e-4d2d-a50e-eafea9728a68'::uuid, '{"answer":"B"}'::jsonb, $EXP$Bước 1: `left=0, right=6` → `mid=3`, `a[3]=5 > 3` nên `right=2`. Bước 2: `left=0, right=2` → `mid=1`, `a[1]=3 == 3` → Tìm thấy sau 2 bước.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '69c0d507-5101-4ccc-aa5f-ac4de91ff990'::uuid, v_11f_cs, NULL, 'mcq', 'hieu', 'cs',
    $QMD$> 🏛️ **Nguồn:** Hướng dẫn ôn thi TN THPT môn Tin học – NXBGDVN

Cho mảng đã sắp xếp `a = [1, 3, 4, 5, 6, 7, 9]`. Thuật toán Tìm kiếm nhị phân sẽ lần lượt so sánh `k = 20` với các giá trị nào trước khi kết luận không tìm thấy?$QMD$,
    '[{"key":"A","text":"5, 7, 9"},{"key":"B","text":"5, 6, 7, 9"},{"key":"C","text":"1, 3, 5, 9"},{"key":"D","text":"6, 7, 9"}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('69c0d507-5101-4ccc-aa5f-ac4de91ff990'::uuid, '{"answer":"A"}'::jsonb, $EXP$`mid=3` (`a[3]=5 < 20`) → `mid=5` (`a[5]=7 < 20`) → `mid=6` (`a[6]=9 < 20`) → `left > right`, dừng và kết luận không tìm thấy.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'f4d2bb8e-9668-446e-a0aa-adbace343318'::uuid, v_11f_cs, NULL, 'mcq', 'biet', 'cs',
    $QMD$> 🏛️ **Nguồn:** Hướng dẫn ôn thi TN THPT môn Tin học – NXBGDVN

Độ phức tạp thời gian của thuật toán **Tìm kiếm nhị phân** trên mảng có $n$ phần tử là:$QMD$,
    '[{"key":"A","text":"O(1)"},{"key":"B","text":"O(log n)"},{"key":"C","text":"O(n)"},{"key":"D","text":"O(n²)"}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('f4d2bb8e-9668-446e-a0aa-adbace343318'::uuid, '{"answer":"B"}'::jsonb, $EXP$Sau mỗi bước vùng tìm kiếm giảm một nửa nên số bước tối đa tỉ lệ với log₂(n), tức độ phức tạp `O(log n)`.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '4425e434-0fa6-4cd6-a2a3-ac1bf33a56cb'::uuid, v_11f_cs, NULL, 'mcq', 'biet', 'cs',
    $QMD$> 🏛️ **Nguồn:** Hướng dẫn ôn thi TN THPT môn Tin học – NXBGDVN

Độ phức tạp thời gian trong trường hợp xấu nhất của thuật toán **Tìm kiếm tuần tự** trên mảng có $n$ phần tử là:$QMD$,
    '[{"key":"A","text":"O(n)"},{"key":"B","text":"O(n²)"},{"key":"C","text":"O(log n)"},{"key":"D","text":"O(1)"}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('4425e434-0fa6-4cd6-a2a3-ac1bf33a56cb'::uuid, '{"answer":"A"}'::jsonb, $EXP$Tìm kiếm tuần tự duyệt tối đa toàn bộ `n` phần tử khi phần tử cần tìm ở cuối mảng hoặc không tồn tại → `O(n)`.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'fca79309-7b7c-4962-a1cc-9e8379ae48e4'::uuid, v_11f_cs, NULL, 'mcq', 'biet', 'cs',
    $QMD$> 🏛️ **Nguồn:** Hướng dẫn ôn thi TN THPT môn Tin học – NXBGDVN

Độ phức tạp thời gian của thuật toán **Sắp xếp chọn (Selection Sort)** trên mảng có $n$ phần tử là:$QMD$,
    '[{"key":"A","text":"O(n²)"},{"key":"B","text":"O(n)"},{"key":"C","text":"O(log n)"},{"key":"D","text":"O(n log n)"}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('fca79309-7b7c-4962-a1cc-9e8379ae48e4'::uuid, '{"answer":"A"}'::jsonb, $EXP$Selection Sort dùng 2 vòng lặp lồng nhau thực hiện `n(n-1)/2` phép so sánh nên độ phức tạp là `O(n²)`.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '70a9e4d3-49de-46d7-a562-fbf8c3515ca0'::uuid, v_11f_cs, NULL, 'mcq', 'biet', 'cs',
    $QMD$> 🏛️ **Nguồn:** Hướng dẫn ôn thi TN THPT môn Tin học – NXBGDVN

Trong trường hợp **tốt nhất** (mảng đầu vào đã sắp xếp tăng dần), độ phức tạp thời gian của thuật toán **Sắp xếp chèn (Insertion Sort)** là:$QMD$,
    '[{"key":"A","text":"O(n)"},{"key":"B","text":"O(n²)"},{"key":"C","text":"O(n³)"},{"key":"D","text":"O(2ⁿ)"}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('70a9e4d3-49de-46d7-a562-fbf8c3515ca0'::uuid, '{"answer":"A"}'::jsonb, $EXP$Khi mảng đã tăng dần sẵn, ở mỗi bước `i` vòng lặp `while` dừng ngay sau 1 phép so sánh nên tổng thời gian là `O(n)`.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'cef69885-1796-4f0c-a0d9-863356315415'::uuid, v_11f_cs, NULL, 'mcq', 'hieu', 'cs',
    $QMD$> 🏛️ **Nguồn:** Hướng dẫn ôn thi TN THPT môn Tin học – NXBGDVN

Trường hợp **xấu nhất** (chậm nhất) của thuật toán **Sắp xếp chèn (Insertion Sort)** để sắp xếp mảng tăng dần xảy ra khi mảng đầu vào có đặc điểm nào?$QMD$,
    '[{"key":"A","text":"Mảng đã có thứ tự tăng dần sẵn."},{"key":"B","text":"Mảng đang có thứ tự giảm dần hoàn toàn."},{"key":"C","text":"Mảng chỉ có 1 phần tử."},{"key":"D","text":"Mảng có tất cả các phần tử bằng nhau."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('cef69885-1796-4f0c-a0d9-863356315415'::uuid, '{"answer":"B"}'::jsonb, $EXP$Khi mảng giảm dần, mỗi phần tử mới `a[i]` đều nhỏ hơn toàn bộ phần tử đứng trước nên phải dịch chuyển tối đa `i` lần → `O(n²)`.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'f01c1539-c3fd-4259-add5-5caa6893964d'::uuid, v_11f_cs, NULL, 'mcq', 'van_dung', 'cs',
    $QMD$> 🏛️ **Nguồn:** Hướng dẫn ôn thi TN THPT môn Tin học – NXBGDVN

Cho mảng `a = [4, 1, 6, 3, 2, 9, 7, 5]`. Theo thuật toán **Sắp xếp chèn (Insertion Sort)** tăng dần, sau 3 bước lặp đầu tiên (`i = 1, 2, 3`), mảng `a` trở thành:$QMD$,
    '[{"key":"A","text":"[1, 4, 6, 3, 2, 9, 7, 5]"},{"key":"B","text":"[1, 3, 4, 6, 2, 9, 7, 5]"},{"key":"C","text":"[1, 2, 3, 4, 6, 9, 7, 5]"},{"key":"D","text":"[1, 2, 3, 4, 5, 6, 7, 9]"}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('f01c1539-c3fd-4259-add5-5caa6893964d'::uuid, '{"answer":"B"}'::jsonb, $EXP$Bước 1 (chèn 1): `[1, 4, 6, 3, ...]`. Bước 2 (chèn 6): `[1, 4, 6, 3, ...]`. Bước 3 (chèn 3): `[1, 3, 4, 6, 2, 9, 7, 5]`.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'c1c57a53-14b5-409a-af8d-4924f3ddbc51'::uuid, v_11f_cs, NULL, 'mcq', 'van_dung', 'cs',
    $QMD$> 🏛️ **Nguồn:** Hướng dẫn ôn thi TN THPT môn Tin học – NXBGDVN

Cho mảng `a = [4, 1, 6, 3, 2, 9, 7, 5]`. Theo thuật toán **Sắp xếp chọn (Selection Sort)** tăng dần, sau 3 bước lặp đầu tiên (chọn 3 phần tử nhỏ nhất đưa lên đầu), 3 phần tử đầu tiên của mảng là:$QMD$,
    '[{"key":"A","text":"1, 4, 6"},{"key":"B","text":"1, 2, 3"},{"key":"C","text":"1, 3, 4"},{"key":"D","text":"2, 3, 4"}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('c1c57a53-14b5-409a-af8d-4924f3ddbc51'::uuid, '{"answer":"B"}'::jsonb, $EXP$Sau `k` bước của Selection Sort, `k` phần tử nhỏ nhất toàn mảng luôn nằm đúng vị trí ở đầu mảng → 3 phần tử đầu là `1, 2, 3`.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '2395f6a9-4d01-42b3-ace9-c535622aa817'::uuid, v_11f_cs, NULL, 'mcq', 'hieu', 'cs',
    $QMD$> 🏛️ **Nguồn:** Hướng dẫn ôn thi TN THPT môn Tin học – NXBGDVN

Trong thuật toán **Sắp xếp nổi bọt (Bubble Sort)** để sắp xếp dãy tăng dần, khi xét hai phần tử kề nhau `a[j]` và `a[j+1]`, đoạn mã hoán đổi nào là đúng?$QMD$,
    '[{"key":"A","text":"if a[j] > a[j+1]: a[j], a[j+1] = a[j+1], a[j]"},{"key":"B","text":"if a[j] < a[j+1]: a[j], a[j+1] = a[j+1], a[j]"},{"key":"C","text":"if a[j] == a[j+1]: a[j] = a[j+1]"},{"key":"D","text":"if a[j] > a[j+1]: a[j] = a[j+1]"}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('2395f6a9-4d01-42b3-ace9-c535622aa817'::uuid, '{"answer":"A"}'::jsonb, $EXP$Sắp xếp tăng dần cần phần tử đứng trước nhỏ hơn hoặc bằng phần tử đứng sau; nếu `a[j] > a[j+1]` thì hoán đổi hai phần tử.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'a1b4c18b-8cbe-4a0a-af02-7fefc7e4aee3'::uuid, v_11f_cs, NULL, 'mcq', 'biet', 'cs',
    $QMD$> 🏛️ **Nguồn:** Hướng dẫn ôn thi TN THPT môn Tin học – NXBGDVN

Phương pháp **Làm mịn dần từng bước (Stepwise Refinement)** thuộc kĩ thuật thiết kế chương trình nào?$QMD$,
    '[{"key":"A","text":"Thiết kế từ trên xuống (Top-down design), chi tiết hóa dần các bước giải quyết."},{"key":"B","text":"Duyệt vét cạn toàn bộ không gian trạng thái."},{"key":"C","text":"Mã hóa dữ liệu đối xứng."},{"key":"D","text":"Tìm kiếm tuần tự trong mảng."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('a1b4c18b-8cbe-4a0a-af02-7fefc7e4aee3'::uuid, '{"answer":"A"}'::jsonb, $EXP$Làm mịn dần phân rã bài toán lớn thành các bước nhỏ hơn theo hướng từ trên xuống (Top-down) cho đến khi có thể viết thành câu lệnh cụ thể.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'fced19d6-95fd-4b00-a527-d51b4df1e496'::uuid, v_11f_cs, NULL, 'mcq', 'biet', 'cs',
    $QMD$> 🏛️ **Nguồn:** Hướng dẫn ôn thi TN THPT môn Tin học – NXBGDVN

Lợi ích **KHÔNG** đúng khi thiết kế chương trình theo các **mô-đun độc lập** là gì?$QMD$,
    '[{"key":"A","text":"Hỗ trợ nhiều lập trình viên làm việc đồng thời trên các mô-đun khác nhau."},{"key":"B","text":"Dễ dàng kiểm thử, sửa lỗi, bảo trì và tái sử dụng mã nguồn."},{"key":"C","text":"Giúp chương trình tự động chạy với độ phức tạp O(1) cho mọi bài toán."},{"key":"D","text":"Giúp cấu trúc chương trình rõ ràng, dễ đọc hiểu."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('fced19d6-95fd-4b00-a527-d51b4df1e496'::uuid, '{"answer":"C"}'::jsonb, $EXP$Thiết kế mô-đun nâng cao khả năng bảo trì, tái sử dụng và làm việc nhóm, nhưng không làm thay đổi bản chất độ phức tạp thuật toán thành O(1).$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '4a5be9e5-51b2-460f-a4a0-ea58167d4b65'::uuid, v_11f_cs, NULL, 'mcq', 'biet', 'cs',
    $QMD$> 🏛️ **Nguồn:** Hướng dẫn ôn thi TN THPT môn Tin học – NXBGDVN

**Thư viện chương trình (Program Library)** là gì?$QMD$,
    '[{"key":"A","text":"Tập hợp các hàm, lớp, mô-đun được viết sẵn để tái sử dụng cho nhiều chương trình khác nhau."},{"key":"B","text":"Phần mềm quản lí sách trong thư viện trường học."},{"key":"C","text":"Nơi lưu trữ các tệp hình ảnh của hệ điều hành."},{"key":"D","text":"Bộ định tuyến chia sẻ mạng trong phòng tin học."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('4a5be9e5-51b2-460f-a4a0-ea58167d4b65'::uuid, '{"answer":"A"}'::jsonb, $EXP$Thư viện chương trình cung cấp sẵn các hàm/mô-đun chuẩn đã kiểm chứng (như `math`, `random` trong Python) giúp tăng năng suất lập trình.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'ba1f3c65-de51-4253-ae67-9ef588d24c00'::uuid, v_11f_cs, NULL, 'mcq', 'hieu', 'cs',
    $QMD$> 🏛️ **Nguồn:** Hướng dẫn ôn thi TN THPT môn Tin học – NXBGDVN

Phát biểu nào sau đây **đúng** về đặc điểm của **Danh sách liên kết (Linked List)** so với mảng tĩnh?$QMD$,
    '[{"key":"A","text":"Chèn hoặc xóa phần tử tại vị trí đã biết con trỏ rất linh hoạt không cần dịch chuyển cả mảng, nhưng truy cập theo chỉ số cần duyệt tuần tự O(n)."},{"key":"B","text":"Cho phép truy cập trực tiếp phần tử bất kì a[i] trong O(1)."},{"key":"C","text":"Các nút bắt buộc phải nằm trên các ô nhớ vật lí liền kề nhau."},{"key":"D","text":"Kích thước cố định tuyệt đối, không thể thêm phần tử mới."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('ba1f3c65-de51-4253-ae67-9ef588d24c00'::uuid, '{"answer":"A"}'::jsonb, $EXP$Danh sách liên kết lưu các nút nối với nhau qua con trỏ/tham chiếu nên thêm/xóa linh hoạt, nhưng muốn đến nút thứ `i` phải duyệt từ nút đầu (`O(n)`).$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '454ed98e-ce2b-4ce0-aa37-9d449ea492c6'::uuid, v_11f_cs, NULL, 'mcq', 'biet', 'cs',
    $QMD$> 🏛️ **Nguồn:** Hướng dẫn ôn thi TN THPT môn Tin học – NXBGDVN

Cấu trúc dữ liệu **Ngăn xếp (Stack)** hoạt động theo nguyên tắc nào?$QMD$,
    '[{"key":"A","text":"LIFO (Last In, First Out — Vào sau, ra trước)"},{"key":"B","text":"FIFO (First In, First Out — Vào trước, ra trước)"},{"key":"C","text":"Truy cập ngẫu nhiên bất kì"},{"key":"D","text":"Luôn lấy phần tử nhỏ nhất trước"}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('454ed98e-ce2b-4ce0-aa37-9d449ea492c6'::uuid, '{"answer":"A"}'::jsonb, $EXP$Stack (Ngăn xếp) vào sau ra trước (LIFO), còn Queue (Hàng đợi) vào trước ra trước (FIFO).$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '609abe2a-e000-4cd1-a216-c3d15c28703c'::uuid, v_11f_cs, NULL, 'mcq', 'biet', 'cs',
    $QMD$> 🏛️ **Nguồn:** Hướng dẫn ôn thi TN THPT môn Tin học – NXBGDVN

Cấu trúc dữ liệu **Hàng đợi (Queue)** hoạt động theo nguyên tắc nào?$QMD$,
    '[{"key":"A","text":"FIFO (First In, First Out — Vào trước, ra trước)"},{"key":"B","text":"LIFO (Last In, First Out — Vào sau, ra trước)"},{"key":"C","text":"Sắp xếp tự động tăng dần"},{"key":"D","text":"Chỉ cho phép chèn và lấy ở cùng một đầu"}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('609abe2a-e000-4cd1-a216-c3d15c28703c'::uuid, '{"answer":"A"}'::jsonb, $EXP$Queue (Hàng đợi) giống hàng người xếp hàng: phần tử vào trước sẽ được lấy ra xử lí trước (FIFO).$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'a060ba08-f5f8-4f36-ad93-28e0883bc516'::uuid, v_11f_cs, NULL, 'mcq', 'hieu', 'cs',
    $QMD$> 🏛️ **Nguồn:** Hướng dẫn ôn thi TN THPT môn Tin học – NXBGDVN

Để kiểm thử chương trình tìm kiếm nhị phân giá trị `k` trong mảng tăng dần `a` (có thể rỗng), bộ dữ liệu kiểm thử (test-suite) nào sau đây bao phủ nhiều trường hợp biên nhất?$QMD$,
    '[{"key":"A","text":"TC1: a = [], k = 1; TC2: a = [1, 2, 3], k = 1; TC3: a = [1, 2, 3], k = 3; TC4: a = [1, 2, 3], k = 4."},{"key":"B","text":"TC1: a = [1, 2, 3], k = 2; TC2: a = [2, 3, 4], k = 3."},{"key":"C","text":"Chỉ cần 1 trường hợp: a = [1, 2, 3], k = 2."},{"key":"D","text":"TC1: a = [5, 2, 1], k = 2 (mảng chưa sắp xếp)."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('a060ba08-f5f8-4f36-ad93-28e0883bc516'::uuid, '{"answer":"A"}'::jsonb, $EXP$Bộ kiểm thử tốt cần phủ các trường hợp biên: mảng rỗng, tìm thấy ở đầu mảng, ở cuối mảng và trường hợp không tìm thấy.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '93b23a26-a4ea-47b6-a8ae-552a99244635'::uuid, v_11f_cs, NULL, 'mcq', 'hieu', 'cs',
    $QMD$> 🏛️ **Nguồn:** Hướng dẫn ôn thi TN THPT môn Tin học – NXBGDVN

Một hàm **đệ quy (Recursion)** đúng bắt buộc phải có thành phần nào để không bị lặp vô hạn (tràn ngăn xếp)?$QMD$,
    '[{"key":"A","text":"Điều kiện dừng (trường hợp cơ sở — Base case)."},{"key":"B","text":"Ít nhất hai vòng lặp while lồng nhau."},{"key":"C","text":"Một biến toàn cục kiểu chuỗi."},{"key":"D","text":"Câu lệnh import math."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('93b23a26-a4ea-47b6-a8ae-552a99244635'::uuid, '{"answer":"A"}'::jsonb, $EXP$Mọi hàm đệ quy phải gồm 2 phần: trường hợp cơ sở (điều kiện dừng) và bước gọi đệ quy tiến dần về điều kiện dừng.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '4a109685-7bd2-4ab2-aac9-e0b46963fc4a'::uuid, v_11f_cs, NULL, 'mcq', 'van_dung', 'cs',
    $QMD$> 🏛️ **Nguồn:** Hướng dẫn ôn thi TN THPT môn Tin học – NXBGDVN

Cho hàm đệ quy Python:
```python
def f(n):
    if n <= 1:
        return 1
    return n * f(n - 1)
```
Giá trị của `f(4)` bằng bao nhiêu?$QMD$,
    '[{"key":"A","text":"10"},{"key":"B","text":"16"},{"key":"C","text":"24"},{"key":"D","text":"120"}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('4a109685-7bd2-4ab2-aac9-e0b46963fc4a'::uuid, '{"answer":"C"}'::jsonb, $EXP$Hàm tính giai thừa `n!`: `f(4) = 4 * 3 * 2 * 1 = 24`.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'a987470f-0627-4444-a1a3-9c074233fbe9'::uuid, v_10f, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Hậu Giang

Điều kiện nào sau đây để tạo mối liên kết giữa hai bảng là?$QMD$,
    '[{"key":"A","text":"Trường liên kết của hai bảng phải cùng kiểu dữ liệu"},{"key":"B","text":"Trường liên kết của hai bảng phải là chữ hoa"},{"key":"C","text":"Trường liên kết của hai bảng phải là kiểu dữ liệu số"},{"key":"D","text":"Trường liên kết của hai bảng phải khác nhau về kiểu dữ liệu"}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('a987470f-0627-4444-a1a3-9c074233fbe9'::uuid, '{"answer":"A"}'::jsonb, $EXP$Đáp án đúng là **A**: Trường liên kết của hai bảng phải cùng kiểu dữ liệu *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Hậu Giang)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '6feb66d6-af0c-4bb8-ab55-30c2d79555cb'::uuid, v_10f, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Hà Nội

Biến a trong câu lệnh sau có kiểu dữ liệu gì?

```python
a = int(8.6)
```$QMD$,
    '[{"key":"A","text":"Kiểu số thực"},{"key":"B","text":"Kiểu số nguyên"},{"key":"C","text":"Kiểu logic"},{"key":"D","text":"Kiểu kí tự"}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('6feb66d6-af0c-4bb8-ab55-30c2d79555cb'::uuid, '{"answer":"B"}'::jsonb, $EXP$Đáp án đúng là **B**: Kiểu số nguyên *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Hà Nội)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '24972a0a-9f97-499c-aa6d-488cf93376ee'::uuid, v_10f, NULL, 'mcq', 'hieu', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT An Giang

Em muốn viết chương trình tính trung bình cộng của một danh sách các số. Đoạn mã nào sau đây là đúng?$QMD$,
    '[{"key":"A","text":"lst=[5,10,15]; print(lst/3);"},{"key":"B","text":"lst=[5,10,15]; print(sum(lst)/len(lst));"},{"key":"C","text":"lst=[5,10,15]; print(len(lst)/sum(lst));"},{"key":"D","text":"lst=[5,10,15]; print(sum(lst)*len(lst));"}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('24972a0a-9f97-499c-aa6d-488cf93376ee'::uuid, '{"answer":"B"}'::jsonb, $EXP$Đáp án đúng là **B**: lst=[5,10,15]; print(sum(lst)/len(lst)); *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT An Giang)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'fa61110d-dee2-43dd-a178-733cdd508e64'::uuid, v_10f, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Bình Phước

Để truy cập đến phần tử đầu tiên của danh sách (mảng) A trong ngôn ngữ lập trình Python (hoặc C++) ta sử dụng lệnh nào dưới đây?$QMD$,
    '[{"key":"A","text":"A[-2]"},{"key":"B","text":"A[-1]"},{"key":"C","text":"A[1]"},{"key":"D","text":"A[0]"}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('fa61110d-dee2-43dd-a178-733cdd508e64'::uuid, '{"answer":"D"}'::jsonb, $EXP$Đáp án đúng là **D**: A[0] *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Bình Phước)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '664567ed-d73d-45e2-ab5d-1b8634b1bedb'::uuid, v_10f, NULL, 'mcq', 'hieu', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Đà Nẵng

Cho đoạn chương trình sau:
s = "T1804in2025Hoc12"
kq = ''
for i in s:
if "0"<=i<="9" and int(i)%2==0: kq = kq+i
print(kq)
Kết quả nào sau đây được in ra màn hình?$QMD$,
    '[{"key":"A","text":"''TinHoc''"},{"key":"B","text":"''8042022''"},{"key":"C","text":"''1804202512''"},{"key":"D","text":"''25''"}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('664567ed-d73d-45e2-ab5d-1b8634b1bedb'::uuid, '{"answer":"B"}'::jsonb, $EXP$Đáp án đúng là **B**: '8042022' *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Đà Nẵng)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'f66424c3-8ea1-4271-ab94-ba90df21dece'::uuid, v_10f, NULL, 'mcq', 'hieu', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Lào Cai

Trong ngôn ngữ lập trình Python cho đoạn chương trình sau:
a=int(input('a='))
b=int(input('b='))
print (a**2+b)
Khi em nhập a=1 và b=2 thì kết quả in ra màn hình là gì?$QMD$,
    '[{"key":"A","text":"Chương trình báo lỗi."},{"key":"B","text":"Kết quả là 1."},{"key":"C","text":"Kết quả là 2."},{"key":"D","text":"Kết quả là 3."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('f66424c3-8ea1-4271-ab94-ba90df21dece'::uuid, '{"answer":"D"}'::jsonb, $EXP$Đáp án đúng là **D**: Kết quả là 3. *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Lào Cai)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '22f8e674-bedb-4f2c-a36e-96d04eb8ee81'::uuid, v_10f, NULL, 'mcq', 'hieu', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Phú Yên

Cho đoạn chương trình thể hiện hai ngôn ngữ Python và C++ sau:

```python
S = 1for i in range(1,5):    S *=iPrint(S)
```

Sau khi thực hiện đoạn chương trình trên, S nhận giá trị nào dưới đây?$QMD$,
    '[{"key":"A","text":"120"},{"key":"B","text":"10"},{"key":"C","text":"24"},{"key":"D","text":"15"}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('22f8e674-bedb-4f2c-a36e-96d04eb8ee81'::uuid, '{"answer":"C"}'::jsonb, $EXP$Đáp án đúng là **C**: 24 *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Phú Yên)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'f461c53c-3153-416e-a6ee-00d4c7690e36'::uuid, v_10f, NULL, 'mcq', 'hieu', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – THPT Chuyên Hạ Long

Chọn một trong hai ngôn ngữ Python hoặc C++ để xem xét đoạn chương trình sau:

```python
Tinh = 0for i in range(1, 10):    Tinh += iprint(Tinh)
```

Phương án nào dưới đây đúng giá trị của Tinh sau khi thực hiện đoạn chương trình trên?$QMD$,
    '[{"key":"A","text":"11"},{"key":"B","text":"10"},{"key":"C","text":"55"},{"key":"D","text":"45"}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('f461c53c-3153-416e-a6ee-00d4c7690e36'::uuid, '{"answer":"D"}'::jsonb, $EXP$Đáp án đúng là **D**: 45 *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – THPT Chuyên Hạ Long)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '6dbf50b2-22de-45d1-a441-e75d14838477'::uuid, v_10f, NULL, 'mcq', 'hieu', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Bắc Giang

Chọn một trong hai ngôn ngữ Python hoặc C++ để tìm hiểu chương trình dưới đây:

| Chương trình viết bằng ngôn ngữ Python | Chương trình viết bằng ngôn ngữ C++ |
| --- | --- |
|  |  |

Hãy cho biết kết quả đưa ra sau khi chạy đoạn chương trình trên?$QMD$,
    '[{"key":"A","text":"So le"},{"key":"B","text":"Thông báo lỗi"},{"key":"C","text":"So chan"},{"key":"D","text":"Không in ra gì cả"}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('6dbf50b2-22de-45d1-a441-e75d14838477'::uuid, '{"answer":"C"}'::jsonb, $EXP$Đáp án đúng là **C**: So chan *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Bắc Giang)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'd7030c75-0402-45c6-ad37-5e3ec10cc10f'::uuid, v_10f, NULL, 'mcq', 'hieu', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Lâm Đồng

Chọn một trong hai ngôn ngữ Python hoặc C++ để tìm hiểu chương trình sau:

```python
def f(n):     s=0     while n>0:          s=s+ n % 10          n=n//10      return sprint(f(1239))
```

Phương án nào sau đây nêu đúng kết quả của chương trình cho ở trên?$QMD$,
    '[{"key":"A","text":"6"},{"key":"B","text":"1239"},{"key":"C","text":"15"},{"key":"D","text":"9321"}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('d7030c75-0402-45c6-ad37-5e3ec10cc10f'::uuid, '{"answer":"C"}'::jsonb, $EXP$Đáp án đúng là **C**: 15 *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Lâm Đồng)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '71b643ad-0e93-49bf-a61d-f70001197f66'::uuid, v_10f, NULL, 'mcq', 'hieu', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Bến Tre

Chọn một trong hai ngôn ngữ Python hoặc C++ để xem xét đoạn chương trình sau:

```python
S = 0for i in range(1, 100):    if (i % 4 == 0) and (i % 7 == 0):        S += iprint(S)
```

Phương án nào sau đây nêu đúng giá trị của biến S sau khi thực hiện đoạn chương trình trên?$QMD$,
    '[{"key":"A","text":"164."},{"key":"B","text":"166."},{"key":"C","text":"168."},{"key":"D","text":"170."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('71b643ad-0e93-49bf-a61d-f70001197f66'::uuid, '{"answer":"C"}'::jsonb, $EXP$Đáp án đúng là **C**: 168. *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Bến Tre)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '2b7f749b-8450-4c13-ab9f-7d5574c8c0f2'::uuid, v_10f, NULL, 'mcq', 'hieu', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Bắc Ninh

Một học sinh viết chương trình Python để đếm số lượng ký tự in hoa trong một chuỗi do người dùng nhập. Dưới đây là đoạn mã đã viết:
chuoi = input("Nhập vào một chuỗi: ")
dem = 0
for ky_tu in chuoi:
if # Chỗ trống cần điền
dem += 1
print("Số chữ in hoa là:", dem)
Điều kiện nào sau đây cần điền vào chỗ trống để chương trình hoạt động đúng?$QMD$,
    '[{"key":"A","text":"ky_tu = ky_tu.upper()"},{"key":"B","text":"ky_tu.isupper()"},{"key":"C","text":"chuoi.upper()"},{"key":"D","text":"ky_tu.upper()"}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('2b7f749b-8450-4c13-ab9f-7d5574c8c0f2'::uuid, '{"answer":"B"}'::jsonb, $EXP$Đáp án đúng là **B**: ky_tu.isupper() *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Bắc Ninh)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '4e6f7f22-2a78-4097-acf8-638db836a60c'::uuid, v_10f, NULL, 'mcq', 'hieu', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề tham khảo TN THPT 2025 (Mã 0529)

Lựa chọn ngôn ngữ Python hoặc C++ để tìm hiểu đoạn chương trình sau:

```python
n, i, S = 9, 5, 0
while i < n:
S = S + i
i=i+2
print(S)
```

Phương án nào sau đây chỉ ra đúng số lần lặp của câu lệnh while ở Dòng 2?$QMD$,
    '[{"key":"A","text":"3."},{"key":"B","text":"2."},{"key":"C","text":"0."},{"key":"D","text":"1."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('4e6f7f22-2a78-4097-acf8-638db836a60c'::uuid, '{"answer":"B"}'::jsonb, $EXP$Đáp án đúng là **B**: 2. *(theo đáp án gốc từ Đề tham khảo TN THPT 2025 (Mã 0529))*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '347995f2-4886-4fbe-aa33-ea612097396f'::uuid, v_10f, NULL, 'mcq', 'hieu', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Hà Nội

Câu lệnh sau có kết quả hiển thị trên màn hình là gì?

```python
for i in range(10):if i%2 == 0: print(i,end = “ ”)
```$QMD$,
    '[{"key":"A","text":"0 2 4 6 8"},{"key":"B","text":"1 3 5 7 9"},{"key":"C","text":"0 2 4 6 8 10"},{"key":"D","text":"0 1 2 3 4 5 6 7 8 9 10"}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('347995f2-4886-4fbe-aa33-ea612097396f'::uuid, '{"answer":"A"}'::jsonb, $EXP$Đáp án đúng là **A**: 0 2 4 6 8 *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Hà Nội)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '70adbe46-cac0-4edb-a891-5562c5fa6b34'::uuid, v_10f, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Bình Phước

Biểu thức nào sau đây có thể được sử dụng làm biểu thức điều kiện trong cấu trúc câu lệnh rẽ nhánh của ngôn ngữ lập trình Python (hoặc C++)?$QMD$,
    '[{"key":"A","text":"n == 2 % 0"},{"key":"B","text":"n % 2 = 0"},{"key":"C","text":"n % 2 => 0"},{"key":"D","text":"n % 2 == 0"}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('70adbe46-cac0-4edb-a891-5562c5fa6b34'::uuid, '{"answer":"D"}'::jsonb, $EXP$Đáp án đúng là **D**: n % 2 == 0 *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Bình Phước)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '421766c9-45b1-4246-a644-63474ac4a059'::uuid, v_10f, NULL, 'mcq', 'hieu', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề tham khảo TN THPT 2025 (Mã 0529)

Lựa chọn ngôn ngữ Python hoặc C++ để tìm hiểu đoạn chương trình sau:

```python
"TRI_TUE_NHAN_TAO"
for i in range (8, 10):
if i % 2 == 0:
else:
print(s[x])
```

Sau khi thực hiện đoạn chương trình trên, kí tự nào sau đây được hiển thị trên màn hình?$QMD$,
    '[{"key":"A","text":"E"},{"key":"B","text":"U"},{"key":"C","text":"R"},{"key":"D","text":"T"}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('421766c9-45b1-4246-a644-63474ac4a059'::uuid, '{"answer":"A"}'::jsonb, $EXP$Đáp án đúng là **A**: E *(theo đáp án gốc từ Đề tham khảo TN THPT 2025 (Mã 0529))*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '7ad9d248-25bb-43a9-ab4f-3522d8296960'::uuid, v_10f, NULL, 'mcq', 'hieu', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Hà Nội

Cho đoạn chương trình sau:

```python
def f(a,b):return a**bT = f(2,4) + f(5,3) print(T)
```

Phương án nào dưới đây là giá trị của biến T?$QMD$,
    '[{"key":"A","text":"251"},{"key":"B","text":"259"},{"key":"C","text":"141"},{"key":"D","text":"23"}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('7ad9d248-25bb-43a9-ab4f-3522d8296960'::uuid, '{"answer":"C"}'::jsonb, $EXP$Đáp án đúng là **C**: 141 *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Hà Nội)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '161372d1-e6b1-4193-af86-86a964c4d76b'::uuid, v_10f, NULL, 'mcq', 'hieu', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Bình Phước

Chọn một trong hai đoạn chương trình viết bằng ngôn ngữ lập trình Python hoặc C++ dưới đây:

```python
c = 0 for i in range(20):     if i%3 == 0 and i%5 == 0:         c = c + 1
```

Giá trị nào dưới đây là kết quả của biến c sau khi thực hiện đoạn chương trình trên?$QMD$,
    '[{"key":"A","text":"2."},{"key":"B","text":"4."},{"key":"C","text":"1."},{"key":"D","text":"3."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('161372d1-e6b1-4193-af86-86a964c4d76b'::uuid, '{"answer":"A"}'::jsonb, $EXP$Đáp án đúng là **A**: 2. *(theo đáp án gốc từ Đề thi thử TN THPT 2025 – Sở GD&ĐT Bình Phước)*.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'f0da1f6b-6864-4b60-a2d2-8d5ebe1e2b53'::uuid, v_10f, NULL, 'true_false_group', 'van_dung', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT An Giang

Một nhóm học sinh đang sử dụng phần mềm thiết kế biểu mẫu đăng ký tham gia "Ngày hội Công nghệ" trên trang web của trường. Biểu mẫu cần thu thập các thông tin: Họ tên, Ngày sinh, Lớp, Các hoạt động muốn tham gia, Số điện thoại liên hệ. Giả sử các loại thành phần để nhập liệu như textbox, checkbox, date... phần mềm sử dụng đều có hỗ trợ. Nhóm học sinh đã đưa ra các phát biểu sau:$QMD$,
    '[{"key":"a","text":"Trường Họ tên nên sử dụng ô văn bản (textbox'')."},{"key":"b","text":"Trường Các hoạt động muốn tham gia có thể dùng hộp kiểm (checkbox) để học sinh được chọn nhiều hoạt động trong ngày hội."},{"key":"c","text":"Trường Số điện thoại liên hệ nếu sử dụng ô văn bản (textbox'') mà không sử dụng các tùy chọn kiểm tra kiểu dữ liệu nhập vào thì khi người dùng nhập chữ cái sẽ bị báo lỗi."},{"key":"d","text":"Trường Ngày sinh có thể sử dụng loại nhập dữ liệu là Ngày (date) để người dùng chọn từ lịch có sẵn; hoặc có thể dùng ô văn bản (textbox'') nếu không cần các truy vấn hoặc lọc dữ liệu từ ngày sinh khi đã có kết quả."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('f0da1f6b-6864-4b60-a2d2-8d5ebe1e2b53'::uuid, '{"a":true,"b":true,"d":true,"c":false}'::jsonb, $EXP$Đáp án chuẩn *(theo Đề thi thử TN THPT 2025 – Sở GD&ĐT An Giang)*:
- Ý **a)**: **Đúng**
- Ý **b)**: **Đúng**
- Ý **c)**: **Sai**
- Ý **d)**: **Đúng**$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '93d10d1d-f764-4ce4-a5cc-fe7473e65ac1'::uuid, v_10f, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Hướng dẫn ôn thi TN THPT môn Tin học – NXBGDVN

Trong Python, toán tử nào sau đây dùng để lấy **phần dư** của phép chia hai số nguyên?$QMD$,
    '[{"key":"A","text":"//"},{"key":"B","text":"%"},{"key":"C","text":"/"},{"key":"D","text":"**"}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('93d10d1d-f764-4ce4-a5cc-fe7473e65ac1'::uuid, '{"answer":"B"}'::jsonb, $EXP$Trong Python: `%` chia lấy phần dư, `//` chia lấy phần nguyên, `/` chia thực, `**` phép lũy thừa.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'aafbae54-d4c9-454c-a8b5-08b8388ba644'::uuid, v_10f, NULL, 'mcq', 'hieu', 'common',
    $QMD$> 🏛️ **Nguồn:** Hướng dẫn ôn thi TN THPT môn Tin học – NXBGDVN

Cho đoạn chương trình Python sau:
```python
s = 0
for i in range(1, 6):
    if i % 2 == 1:
        s = s + i
print(s)
```
Kết quả in ra màn hình là bao nhiêu?$QMD$,
    '[{"key":"A","text":"6"},{"key":"B","text":"9"},{"key":"C","text":"15"},{"key":"D","text":"10"}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('aafbae54-d4c9-454c-a8b5-08b8388ba644'::uuid, '{"answer":"B"}'::jsonb, $EXP$`range(1, 6)` sinh ra `1, 2, 3, 4, 5`. Các số lẻ là `1, 3, 5` nên `s = 1 + 3 + 5 = 9`.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '78c2ab16-b6e9-4fee-a59a-61f5740a4698'::uuid, v_10f, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Hướng dẫn ôn thi TN THPT môn Tin học – NXBGDVN

Cho danh sách `a = [10, 20, 30, 40, 50]`. Giá trị của biểu thức `a[-1]` là:$QMD$,
    '[{"key":"A","text":"10"},{"key":"B","text":"40"},{"key":"C","text":"50"},{"key":"D","text":"Báo lỗi IndexError"}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('78c2ab16-b6e9-4fee-a59a-61f5740a4698'::uuid, '{"answer":"C"}'::jsonb, $EXP$Trong Python, chỉ số âm `-1` truy cập phần tử cuối cùng của danh sách, tức `50`.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '6472fdc7-a6e3-4754-a4d2-82dd776fde6d'::uuid, v_10f, NULL, 'mcq', 'hieu', 'common',
    $QMD$> 🏛️ **Nguồn:** Hướng dẫn ôn thi TN THPT môn Tin học – NXBGDVN

Cho xâu `s = "TinHoc12"`. Biểu thức `len(s)` trả về giá trị nào sau đây?$QMD$,
    '[{"key":"A","text":"6"},{"key":"B","text":"7"},{"key":"C","text":"8"},{"key":"D","text":"9"}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('6472fdc7-a6e3-4754-a4d2-82dd776fde6d'::uuid, '{"answer":"C"}'::jsonb, $EXP$Xâu `"TinHoc12"` gồm 8 kí tự (`T, i, n, H, o, c, 1, 2`) nên `len(s) = 8`.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'ede55de1-71cc-4d37-a93a-15410394a33f'::uuid, v_10f, NULL, 'mcq', 'hieu', 'common',
    $QMD$> 🏛️ **Nguồn:** Hướng dẫn ôn thi TN THPT môn Tin học – NXBGDVN

Cho đoạn chương trình Python:
```python
def f(x, y=2):
    return x * y + 1
print(f(4))
```
Kết quả in ra màn hình là:$QMD$,
    '[{"key":"A","text":"7"},{"key":"B","text":"8"},{"key":"C","text":"9"},{"key":"D","text":"Báo lỗi thiếu tham số"}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('ede55de1-71cc-4d37-a93a-15410394a33f'::uuid, '{"answer":"C"}'::jsonb, $EXP$Tham số `y` có giá trị mặc định là `2`. Khi gọi `f(4)`, ta có `x = 4, y = 2` → `4 * 2 + 1 = 9`.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '70e53231-54e7-47fb-aa52-58d26b7fdba6'::uuid, v_10f, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Hướng dẫn ôn thi TN THPT môn Tin học – NXBGDVN

Trong Python, phương thức nào dùng để thêm một phần tử mới vào **cuối** danh sách `ds`?$QMD$,
    '[{"key":"A","text":"ds.add(x)"},{"key":"B","text":"ds.append(x)"},{"key":"C","text":"ds.push(x)"},{"key":"D","text":"ds.insert(x)"}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('70e53231-54e7-47fb-aa52-58d26b7fdba6'::uuid, '{"answer":"B"}'::jsonb, $EXP$Phương thức `list.append(x)` bổ sung phần tử `x` vào vị trí cuối cùng của danh sách.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '1cb9efaf-19b6-493b-a4be-50e3b4b5894d'::uuid, v_10f, NULL, 'mcq', 'van_dung', 'common',
    $QMD$> 🏛️ **Nguồn:** Hướng dẫn ôn thi TN THPT môn Tin học – NXBGDVN

Cho đoạn chương trình Python:
```python
a = [1, 2, 3]
b = a
a[0] = 5
print(b)
```
Kết quả in ra màn hình là:$QMD$,
    '[{"key":"A","text":"[1, 2, 3]"},{"key":"B","text":"[5, 2, 3]"},{"key":"C","text":"[5, 1, 2, 3]"},{"key":"D","text":"[2, 3]"}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('1cb9efaf-19b6-493b-a4be-50e3b4b5894d'::uuid, '{"answer":"B"}'::jsonb, $EXP$Phép gán `b = a` làm `a` và `b` cùng trỏ tới một danh sách trong bộ nhớ; sửa `a[0] = 5` cũng làm `b[0]` thành `5`.$EXP$)
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

END $$;

-- ============================================================================
-- 0014_vietnamese_infographics_and_practical_examples.sql
-- 1) Chuyển toàn bộ 10 sơ đồ Infographic sang phiên bản Tiếng Việt chuẩn
--    (chỉ giữ nguyên các thuật ngữ chuyên ngành Tin học).
-- 2) Bổ sung 2–3 bộ ví dụ thực hành nhiều dạng (đầy đủ CSDL mẫu + các dạng
--    câu lệnh SQL, mã nguồn HTML/CSS, dự án tạo web ICT, bài chạy tay Python
--    & Thuật toán CS, tình huống chia sẻ mạng LAN) cho toàn bộ chủ đề thực hành.
-- Chạy lại nhiều lần hoàn toàn an toàn (idempotent).
-- ============================================================================

DO $$
BEGIN
  UPDATE public.lessons
  SET content_md = $MD$## 🎯 Mục tiêu bài học
- Nắm gọn khái niệm **Trí tuệ nhân tạo (AI)** và 2 mốc lịch sử: **Turing (1950)** – **Dartmouth (1956)**.
- Thuộc lòng **5 đặc trưng cốt lõi** của một hệ thống AI.
- Phân biệt rõ **AI hẹp (ANI)** và **AI tổng quát (AGI)**.

## 🗺️ Sơ đồ tổng quan AI
![Infographic Trí tuệ nhân tạo: 5 đặc trưng cốt lõi và so sánh AI hẹp với AI tổng quát](/infographics/infographic-ai-vi.svg)

```text
            ┌────────────────────────────────────────┐
            │        TRÍ TUỆ NHÂN TẠO (AI)           │
            │  Máy tính thực hiện tác vụ trí tuệ     │
            └───────────────────┬────────────────────┘
                                │
        ┌───────────────────────┼───────────────────────┐
        ▼                       ▼                       ▼
  [5 ĐẶC TRƯNG]          [PHÂN LOẠI AI]          [MỐC LỊCH SỬ]
  1. Học (Learn)         • AI hẹp (ANI):         • 1950: Phép thử
  2. Suy luận              1 nhiệm vụ cụ thể       Alan Turing
  3. Nhận thức             (hiện nay đang dùng)  • 1956: Hội thảo
  4. Hiểu ngôn ngữ       • AI tổng quát (AGI):     Dartmouth (John
  5. Giải quyết vấn đề     đa nhiệm như người      McCarthy đặt tên)
                           (mục tiêu tương lai)
```

## 📊 Bảng so sánh: AI hẹp (ANI) vs AI tổng quát (AGI)
| Tiêu chí | AI hẹp / AI yếu (ANI) | AI tổng quát / AI mạnh (AGI) |
| :--- | :--- | :--- |
| **Phạm vi** | Giỏi **1 nhiệm vụ cụ thể** (nhận mặt, dịch thuật, chơi cờ) | Tự học, giải quyết **mọi vấn đề đa lĩnh vực** như con người |
| **Hiện trạng** | **Đang phổ biến** trong mọi ứng dụng hiện nay | **Chưa xuất hiện** ngoài thực tế (đang nghiên cứu) |
| **Ví dụ** | MYCIN (y tế), AlphaGo, Siri, Google Translate, ChatGPT | Chưa có hệ thống đạt chuẩn AGI hoàn chỉnh |

## 💡 Ví dụ minh họa
- **Ví dụ phân biệt AI vs Thiết bị tự động thường:**
  - *Có phải AI:* **Camera nhận dạng khuôn mặt mở khóa điện thoại** (học đặc trưng khuôn mặt từ dữ liệu, nhận diện được ngay cả khi đổi góc chụp/ánh sáng) → **AI hẹp (ANI)**.
  - *Không phải AI:* **Máy điều hòa tự ngắt khi đạt 26°C** → chỉ so sánh ngưỡng cảm biến cố định, không có khả năng học hay suy luận.

## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Nhầm ChatGPT / xe tự hành là AI tổng quát (AGI):** Sai! Mọi hệ thống AI hiện nay (kể cả ChatGPT) vẫn thuộc **AI hẹp (ANI)**.
- **⚠️ Nhầm máy giặt / nồi cơm hẹn giờ là AI:** Các thiết bị chỉ chạy theo luật cố định cài sẵn, **không có khả năng học từ dữ liệu**, không phải AI.

## ⚡ Ghi nhớ trong 30 giây
1. **5 năng lực AI:** Học – Suy luận – Nhận thức – Hiểu ngôn ngữ – Giải quyết vấn đề.
2. **Mọi AI hiện nay = AI hẹp (ANI)**; **AGI** vẫn là mục tiêu tương lai.
3. **1950:** Phép thử Turing · **1956:** Hội thảo Dartmouth chính thức khai sinh thuật ngữ AI.$MD$
  WHERE slug = 'bai-1-gioi-thieu-tri-tue-nhan-tao-ai';

  UPDATE public.lessons
  SET content_md = $MD$## 🎯 Mục tiêu bài học
- Nhận diện nhanh ứng dụng AI thuộc **Thị giác máy tính (CV)**, **Xử lí ngôn ngữ tự nhiên (NLP)** và **Điều khiển tự động**.
- Nắm chắc **5 nhóm cảnh báo rủi ro** khi phát triển và sử dụng AI.

## 📊 Khối 1: Bản đồ ứng dụng điển hình của AI
| Nhánh kĩ thuật AI | Ứng dụng thực tế dễ gặp trong đề thi |
| :--- | :--- |
| **Thị giác máy tính (Computer Vision)** | Nhận dạng khuôn mặt mở khóa điện thoại, đọc chữ viết tay (OCR), đọc phim X-quang/MRI, nhận diện biển báo |
| **Xử lí ngôn ngữ tự nhiên (NLP)** | Dịch tự động, chuyển giọng nói ↔ văn bản, trợ lí ảo (Siri, Google Assistant), Chatbot |
| **Điều khiển tự động & Robotics** | Xe tự hành, UAV tránh vật cản, robot phân loại kho hàng, hệ chuyên gia **MYCIN** (y tế) |
| **Nông nghiệp & Tài chính** | Tưới tiêu thông minh theo cảm biến, phát hiện gian lận thẻ tín dụng, chấm điểm tín dụng |

## 🗺️ Khối 2: 5 cảnh báo rủi ro của AI
```text
                 ⚠️ 5 RỦI RO CỐT LÕI CỦA AI
  ┌──────────────────────────────────────────────────────┐
  │ 1. QUYỀN RIÊNG TƯ  → Thu thập dữ liệu khuôn mặt/hành vi│
  │ 2. DEEPFAKE & TIN GIẢ → Giả giọng nói, ghép mặt lừa đảo│
  │ 3. THIÊN LỆCH (BIAS) → Dữ liệu lệch → quyết định bất công│
  │ 4. VIỆC LÀM & LỆ THUỘC → Tự động hóa công việc lặp lại │
  │ 5. AN TOÀN & PHÁP LÍ → AI không tự chịu trách nhiệm    │
  └──────────────────────────────────────────────────────┘
```

## 💡 Ví dụ minh họa
- **Tình huống thực tế (Y tế & An toàn):** Bác sĩ dùng hệ thống AI đọc ảnh chụp phổi phát hiện nốt mờ nghi ngờ, nhưng **bác sĩ vẫn là người kiểm chứng, chẩn đoán cuối cùng và chịu trách nhiệm pháp lí**.
- **Tình huống phòng tránh Deepfake:** Nhận cuộc gọi video từ "người thân" vay tiền gấp có biểu cảm hơi cứng → **tắt máy và gọi trực tiếp số điện thoại đã lưu** để xác minh trước khi chuyển khoản.

## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Cho rằng AI có thể tự chịu trách nhiệm pháp lí:** Sai! AI **không có tư cách pháp nhân**; trách nhiệm luôn thuộc về con người/tổ chức vận hành.
- **⚠️ Tin tuyệt đối vào Chatbot AI:** AI tạo sinh vẫn có thể sinh thông tin sai (*ảo giác AI*), luôn phải kiểm chứng nguồn tin cậy.

## ⚡ Ghi nhớ trong 30 giây
1. **Ảnh/Video/Khuôn mặt/Chữ viết tay** → Thị giác máy tính; **Giọng nói/Dịch/Chatbot** → NLP.
2. **MYCIN** = hệ chuyên gia nổi tiếng trong lĩnh vực **Y tế**.
3. AI là **công cụ hỗ trợ**, không có cảm xúc thật và không thay thế trách nhiệm của con người.$MD$
  WHERE slug = 'bai-2-ung-dung-va-canh-bao-rui-ro-ai';

  UPDATE public.lessons
  SET content_md = $MD$## 🎯 Mục tiêu bài học
- Phân biệt chính xác chức năng của **Modem, Router, Switch, Hub, Access Point (WAP)** và **cáp mạng**.
- Đọc hiểu sơ đồ kết nối thiết bị từ nhà mạng (ISP) đến máy tính, máy in, điện thoại.

## 🗺️ Sơ đồ kết nối mạng chuẩn
![Infographic Thiết bị mạng thông dụng và kiến trúc mạng TCP/IP](/infographics/infographic-network-vi.jpg)

```text
[ Internet (ISP) ] ──Cáp quang──► [ MODEM ] ──► [ ROUTER ]
                                                    │
                        ┌───────────────────────────┴───────────────────────────┐
                        ▼                                                       ▼
               [ SWITCH (Mạng LAN) ]                                  [ ACCESS POINT (WLAN) ]
               (Chuyển theo địa chỉ MAC)                              (Phát sóng Wi-Fi)
                 ├── Máy tính 1 (RJ45)                                  ├── Laptop
                 ├── Máy tính 2 (RJ45)                                  └── Điện thoại
                 └── Máy in mạng
```

## 📊 Bảng đối chiếu nhanh 5 thiết bị mạng
| Thiết bị | Chức năng cốt lõi (từ khóa ra đề) | Phân biệt nhanh |
| :--- | :--- | :--- |
| **Modem** | **Biến đổi tín hiệu** (điều chế / giải điều chế) giữa đường truyền ISP và mạng cục bộ | Cổng nối ra Internet từ ISP |
| **Router** | **Định tuyến** gói tin giữa các mạng khác nhau dựa trên **địa chỉ IP** | Nối mạng LAN với Internet/LAN khác |
| **Switch** | Kết nối các máy trong **mạng LAN hình sao**, chuyển gói tin **đích danh** theo **địa chỉ MAC** | Thông minh hơn Hub, giảm xung đột |
| **Hub** | Kết nối các máy trong LAN nhưng **phát quảng bá (broadcast)** tới mọi cổng | Dễ xung đột, kém bảo mật hơn Switch |
| **Access Point (WAP)** | **Điểm truy cập không dây** phát sóng Wi-Fi tạo mạng **WLAN** | Mở rộng vùng phủ sóng không dây |

## 💡 Ví dụ minh họa
- **Bài toán phòng Tin học 40 máy bàn + 1 máy in:**
  - Kết nối 40 máy tính và máy in thành mạng **LAN** bằng **cáp xoắn đôi (RJ45)** cắm vào **Switch** (hoạt động theo địa chỉ MAC).
  - Để cả phòng ra được Internet, nối Switch với **Router** và **Modem** của nhà mạng (ISP); muốn thêm Wi-Fi cho laptop/điện thoại thì gắn thêm **Access Point (WAP)**.

## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Nhầm Switch với Router:** Trong cùng 1 phòng máy **LAN** dùng **Switch** (theo MAC); nối **khác mạng / ra Internet** dùng **Router** (theo IP).
- **⚠️ Nhầm Switch với Hub:** Switch gửi đúng tới máy đích (giảm xung đột); Hub phát tràn tới tất cả các cổng.

## ⚡ Ghi nhớ trong 30 giây
1. **Modem** = Biến đổi tín hiệu · **Router** = Định tuyến (IP) · **Switch** = Chuyển mạch LAN (MAC) · **WAP** = Phát Wi-Fi.
2. Phòng máy tính kết nối có dây chuẩn dùng **cáp xoắn đôi + đầu nối RJ45** cắm vào **Switch**.
3. Mất Internet thì các máy nối chung **Switch** vẫn giao tiếp được với nhau trong **mạng LAN**.$MD$
  WHERE slug = 'bai-1-thiet-bi-mang-va-giao-thuc-tcp-ip';

  UPDATE public.lessons
  SET content_md = $MD$## 🎯 Mục tiêu bài học
- Hiểu rõ vai trò của **giao thức mạng** nói chung và bộ giao thức **TCP/IP** nói riêng.
- Phân biệt chính xác nhiệm vụ của **TCP** với **IP**, và phân biệt **địa chỉ IP (IPv4/IPv6)** với **địa chỉ MAC**.

## 🗺️ Sơ đồ quy trình truyền dữ liệu TCP/IP
```text
  [MÁY GỬI]                                                  [MÁY NHẬN]
  1. TCP: Chia dữ liệu thành gói nhỏ, đánh số thứ tự         5. TCP: Kiểm tra lỗi, sắp xếp lại đúng thứ tự
  2. IP:  Gắn địa chỉ IP nguồn & IP đích                     4. IP:  Kiểm tra địa chỉ IP đích khớp máy nhận
  3. LAN: Xác định địa chỉ MAC → Truyền qua đường truyền ──► 3. LAN: Nhận khung dữ liệu qua địa chỉ MAC
```

## 📊 Khối kiến thức so sánh: TCP vs IP và IP vs MAC
| Thành phần | Chức năng chính | Đặc điểm dễ nhớ |
| :--- | :--- | :--- |
| **Giao thức TCP** | Đảm bảo truyền tin **tin cậy**: chia gói, đánh số, kiểm tra lỗi, yêu cầu gửi lại nếu mất gói | Giống dịch vụ gửi hàng có mã vận đơn & kiểm đếm |
| **Giao thức IP** | **Định danh thiết bị** (địa chỉ IP) và **định tuyến** gói tin đi tới đích qua nhiều mạng | Giống địa chỉ nhà ghi trên phong bì thư |
| **HTTP / HTTPS** | Truyền tải trang web (HTTPS có mã hóa bảo mật SSL/TLS) | Dùng khi duyệt web |
| **DNS** | Phân giải **tên miền** (vd `tranphu.edu.vn`) thành **địa chỉ IP** | Giống danh bạ điện thoại của Internet |

| Tiêu chí | Địa chỉ IPv4 | Địa chỉ IPv6 | Địa chỉ MAC |
| :--- | :--- | :--- | :--- |
| **Độ dài** | **32 bit** (4 nhóm thập phân `0–255`) | **128 bit** (8 nhóm hệ 16) | **48 bit** (6 cặp hệ 16) |
| **Ví dụ** | `192.168.1.10` | `2001:0db8::1` | `00:1A:2B:3C:4D:5E` |
| **Tính chất** | Có thể thay đổi khi đổi mạng | Không gian cực lớn | Gắn cứng vào card mạng (NIC) |

## 💡 Ví dụ minh họa
- **Ví dụ kiểm tra nhanh IPv4 hợp lệ:**
  - `192.168.1.105` → **Hợp lệ** (đủ 4 nhóm số nguyên trong đoạn `0–255`).
  - `192.168.260.1` → **Không hợp lệ** (vì `260 > 255`).
- **Ví dụ gửi tệp báo cáo 10 MB qua mạng:** **TCP** cắt tệp thành nhiều gói nhỏ đánh số `1, 2, 3...` và kiểm tra đủ gói khi nhận; **IP** gắn địa chỉ IP máy gửi/máy nhận để các Router dẫn đường tới đúng đích.

## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Địa chỉ IPv4 không hợp lệ:** Mỗi số trong 4 nhóm của IPv4 chỉ nằm từ **`0` đến `255`** (ví dụ `192.168.300.1` là **SAI** vì `300 > 255`).
- **⚠️ Nhầm vai trò TCP và IP:** **IP** lo địa chỉ & dẫn đường; **TCP** lo chia gói, kiểm soát lỗi và ghép lại đúng thứ tự.

## ⚡ Ghi nhớ trong 30 giây
1. **IPv4 = 32 bit** (4 số `0..255`), **IPv6 = 128 bit**, **MAC = 48 bit** (gắn trên card mạng).
2. **TCP** = Đáng tin cậy (chia/ghép/kiểm lỗi) · **IP** = Địa chỉ & định tuyến · **DNS** = Tên miền → IP.
3. **HTTPS** bảo mật hơn HTTP nhờ mã hóa dữ liệu truyền đi.$MD$
  WHERE slug = 'bai-2-giao-thuc-mang-tcp-ip-va-dia-chi-ip';

  UPDATE public.lessons
  SET content_md = $MD$## 🎯 Mục tiêu bài học
- Thực hiện đúng quy trình chia sẻ **thư mục** và **máy in** trong mạng LAN bằng hệ điều hành.
- Chọn đúng 3 mức phân quyền: **`Read`**, **`Change`**, **`Full Control`**.
- Biết các phương thức kết nối mạng cho **điện thoại / máy tính bảng**.

## 🗺️ Sơ đồ 3 bước chia sẻ thư mục & máy in trong LAN
```text
  [Bước 1: Bật chia sẻ]       [Bước 2: Chọn đối tượng]      [Bước 3: Phân quyền]
  Network & Sharing Center ─► Chuột phải Thư mục/Máy in  ─► Chọn Permissions:
  • Turn on network discovery • Properties → Sharing        • Read (chỉ xem/chép)
  • Turn on file & printer    • Share this folder/printer   • Change (xem/sửa/xóa)
    sharing                                                 • Full Control (toàn quyền)
```

## 📊 Bảng đối chiếu 3 mức quyền chia sẻ & Kết nối di động
| Mức phân quyền | Xem & Sao chép | Sửa & Xóa tệp | Đổi quyền chia sẻ | Khi nào dùng? |
| :--- | :---: | :---: | :---: | :--- |
| **`Read`** | ✅ | ❌ | ❌ | Giáo viên phát tài liệu cho học sinh xem, tránh xóa nhầm |
| **`Change`** | ✅ | ✅ | ❌ | Nhóm học sinh cùng nộp/chỉnh sửa bài tập |
| **`Full Control`** | ✅ | ✅ | ✅ | Chỉ dành cho quản trị viên / chủ sở hữu |

**Kết nối thiết bị di động vào mạng:**
- **Wi-Fi:** Cài đặt → Wi-Fi → chọn tên mạng (SSID) → nhập mật khẩu.
- **Dữ liệu di động (4G/5G):** Qua SIM nhà mạng; có thể bật **Mobile Hotspot** phát Wi-Fi cho máy tính.
- **Mạng LAN có dây:** Qua cáp chuyển đổi **USB-C sang RJ45**.


## 🛠️ Thực hành 3 tình huống mạng LAN & Thiết bị di động

### 📘 Tình huống 1: Chia sẻ thư mục đề ôn tập chỉ đọc (`Read`)
- **Yêu cầu:** Máy giáo viên chia sẻ thư mục `OnThiTin12` cho 40 máy học sinh tải bài nhưng **cấm sửa/xóa tệp gốc**.
- **Thao tác:** Bật *Turn on file and printer sharing* → Chuột phải `OnThiTin12` → *Properties → Sharing → Advanced Sharing → Share this folder → Permissions* → chọn `Everyone` → chỉ tích **`Read`**.

### 📗 Tình huống 2: Chia sẻ máy in trong phòng thực hành 40 máy
- **Cách 1 (Máy in nối USB vào máy giáo viên):** Chia sẻ qua *Printers & scanners → Share this printer*. **Lưu ý:** máy giáo viên phải luôn bật nguồn thì máy học sinh mới in được.
- **Cách 2 (Máy in mạng cắm trực tiếp vào Switch):** Mọi máy trong LAN gửi lệnh in độc lập, lệnh in xử lí theo hàng đợi (FIFO).

### 📙 Tình huống 3: Kết nối Internet cho điện thoại & máy tính bảng
- **Qua Wi-Fi:** Bật Wi-Fi → chọn đúng tên mạng (SSID) của Access Point → nhập mật khẩu.
- **Qua mạng có dây LAN:** Cắm cáp mạng RJ45 thông qua **bộ chuyển đổi USB-C sang LAN (RJ45)**.
- **Phát mạng từ điện thoại cho laptop:** Bật **Điểm truy cập di động (Mobile Hotspot)** dùng dữ liệu 4G/5G.
## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Máy in nối USB vào máy giáo viên:** Khi máy giáo viên **tắt nguồn**, các máy trạm khác trong LAN **không in được** (khác với máy in mạng nối trực tiếp vào Switch).
- **⚠️ Tín hiệu Wi-Fi:** Bị suy giảm khi xa Access Point hoặc có nhiều tường bê tông/vật cản kim loại.

## ⚡ Ghi nhớ trong 30 giây
1. Chỉ cho học sinh **xem và tải tài liệu, không được sửa/xóa** → chọn quyền **`Read`**.
2. Muốn chia sẻ tệp/máy in trong LAN phải bật **File and printer sharing**.
3. Điện thoại kết nối mạng qua **Wi-Fi**, **4G/5G** hoặc cáp chuyển **USB-C → RJ45**.$MD$
  WHERE slug = 'bai-2-chia-se-tai-nguyen-mang-va-thiet-bi-di-dong';

  UPDATE public.lessons
  SET content_md = $MD$## 🎯 Mục tiêu bài học
- Phân tích được **ưu điểm** và **nhược điểm** của giao tiếp qua không gian mạng.
- Vận dụng **4 nguyên tắc ứng xử nhân văn** vào tình huống thực tế trên mạng xã hội.

## 🗺️ Sơ đồ Công dân số văn minh
![Infographic Công dân số văn minh: Bảo vệ quyền riêng tư, Kiểm chứng thông tin, Ứng xử nhân văn và Tuân thủ pháp luật](/infographics/infographic-digital-ethics-vi.jpg)

## 📊 Khối 1: Ưu điểm vs Nhược điểm của giao tiếp trong thế giới ảo
| ✅ Ưu điểm nổi bật | ⚠️ Nhược điểm & Thách thức |
| :--- | :--- |
| **Không giới hạn khoảng cách & thời gian** (mọi lúc, mọi nơi) | **Thiếu tín hiệu phi ngôn ngữ** (ánh mắt, nét mặt, giọng điệu → dễ hiểu lầm) |
| **Tiết kiệm chi phí**, hỗ trợ đa phương tiện (văn bản, ảnh, video) | **Dễ mất tập trung**, **thiếu liên tục** khi mạng chập chờn |
| **Kết nối số đông cùng lúc** (học trực tuyến, hội thảo) | **Nguy cơ ẩn danh**, mạo danh, thiếu tin cậy và bắt nạt mạng |
| Hỗ trợ người rụt rè hoặc khiếm khuyết dễ hòa nhập | **Nghiện Internet / mạng xã hội**, giảm giao tiếp trực tiếp |

## 💡 Khối 2: 4 nguyên tắc ứng xử nhân văn (Nhớ nhanh: TÔN – ĐỒNG – KIỂM – HỖ)
1. **Tôn trọng:** Lịch sự, không công kích cá nhân, không phân biệt đối xử, phản biện văn minh trên tinh thần xây dựng.
2. **Đồng cảm:** Đặt mình vào vị trí người khác trước khi bình luận; không hùa theo đám đông chế giễu (*bắt nạt mạng*).
3. **Kiểm chứng:** Không chia sẻ tin đồn thất thiệt, tin giật gân chưa xác thực.
4. **Hỗ trợ tích cực:** Lan tỏa thông tin hữu ích, lên tiếng bảo vệ hoặc báo cáo hành vi xấu độc.

## 💡 Ví dụ minh họa
- **So sánh 2 cách ứng xử khi thấy bạn đăng quan điểm chưa đúng trong nhóm lớp:**
  - ❌ *Thiếu nhân văn:* Bình luận công khai chế giễu, miệt thị hoặc chia sẻ sang nhóm khác để đám đông công kích.
  - ✅ *Nhân văn:* Nhắn tin riêng góp ý lịch sự kèm nguồn tài liệu chính xác, tôn trọng danh dự của bạn.

## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Nhầm lẫn "Phê bình gay gắt công khai bạn cùng lớp trên Facebook là thẳng thắn":** Đây là hành vi **thiếu nhân văn**; góp ý nên trao đổi riêng nhẹ nhàng, tôn trọng danh dự người khác.

## ⚡ Ghi nhớ trong 30 giây
1. Giao tiếp mạng nhanh, rộng, rẻ nhưng **thiếu tín hiệu phi ngôn ngữ** và tiềm ẩn **rủi ro ẩn danh**.
2. Ứng xử nhân văn = **Chân thành – Đồng cảm – Tôn trọng – Phản biện xây dựng**.$MD$
  WHERE slug = 'bai-1-giu-gin-tinh-nhan-van-the-gioi-ao';

  UPDATE public.lessons
  SET content_md = $MD$## 🎯 Mục tiêu bài học
- Nhận biết các hành vi xâm phạm **quyền riêng tư**, **bản quyền số** và **Luật An ninh mạng**.
- Thực hành quy tắc **phòng chống lừa đảo trực tuyến** và bảo vệ dữ liệu cá nhân.

## 🗺️ Sơ đồ 4 trụ cột An toàn & Pháp luật số
```text
                  ┌────────────────────────────────────┐
                  │   AN TOÀN & PHÁP LUẬT MÔI TRƯỜNG SỐ │
                  └─────────────────┬──────────────────┘
       ┌────────────────────────────┼────────────────────────────┐
       ▼                            ▼                            ▼
[1. QUYỀN RIÊNG TƯ]        [2. BẢN QUYỀN SỐ]            [3. CHỐNG LỪA ĐẢO]
• Không đăng công khai     • Trích dẫn rõ nguồn         • Không bấm link lạ,
  CCCD, SĐT, địa chỉ         khi dùng bài/ảnh             không cung cấp OTP
• Không chia sẻ ảnh/tin    • Không dùng phần mềm        • Gọi điện xác minh khi
  người khác khi chưa        bẻ khóa (crack)              người quen mượn tiền
  được đồng ý              • Tôn trọng quyền tác giả    • Bật xác thực 2 lớp 2FA
```

## 📊 Bảng tình huống Pháp luật hay ra trong đề thi
| Hành vi trên không gian mạng | Đánh giá pháp lí & đạo đức |
| :--- | :--- |
| Đăng ảnh CCCD, SĐT, địa chỉ của người khác lên mạng khi chưa xin phép | **Vi phạm quyền riêng tư & bảo vệ dữ liệu cá nhân** |
| Dùng tài khoản ảo (ẩn danh) tung tin giả, vu khống, xúc phạm danh dự | **Vi phạm Luật An ninh mạng** — vẫn bị truy cứu trách nhiệm pháp lí |
| Sao chép bài viết/ảnh của tác giả khác làm của mình, không ghi nguồn | **Vi phạm quyền sở hữu trí tuệ / bản quyền số** |
| Trích dẫn nguồn rõ ràng, dùng tài nguyên có giấy phép mở (Creative Commons) | **Đúng pháp luật & văn hóa số** |

## 💡 Ví dụ minh họa
- **Tình huống làm bài thuyết trình Tin học:** Bạn An lấy 2 biểu đồ từ báo điện tử uy tín và ảnh chụp của tác giả khác đưa vào slide.
  - ✅ *Đúng bản quyền:* Ghi rõ **`Nguồn: Tên tác giả / Tên báo, năm xuất bản`** ngay dưới biểu đồ và ưu tiên ảnh giấy phép mở (Creative Commons).

## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Nghĩ dùng tài khoản ẩn danh thì không bị pháp luật xử lí:** **SAI!** Cơ quan chức năng hoàn toàn truy vết được danh tính thật để xử phạt hành chính hoặc truy cứu hình sự.

## ⚡ Ghi nhớ trong 30 giây
1. **3 Không:** Không lộ CCCD/OTP · Không bấm link lạ · Không chuyển tiền trước khi gọi xác minh trực tiếp.
2. **Tôn trọng bản quyền:** Ghi rõ nguồn tác giả, không phát tán nội dung lậu.
3. **Không gian mạng không vô danh:** Mọi hành vi vu khống, chia sẻ tin giả đều chịu trách nhiệm trước pháp luật.$MD$
  WHERE slug = 'bai-2-bao-ve-du-lieu-va-phap-luat-so';

  UPDATE public.lessons
  SET content_md = $MD$## 🎯 Mục tiêu bài học
- Hiểu cấu trúc cây **DOM** của một tài liệu HTML5 chuẩn (`<!DOCTYPE html>`, `<html>`, `<head>`, `<body>`).
- Sử dụng đúng các thẻ tiêu đề (`h1..h6`), đoạn văn (`p`), xuống dòng (`br`) và nhấn mạnh văn bản.

## 🗺️ Sơ đồ Cây DOM & Cấu trúc trang HTML5
![Infographic Cấu trúc cây DOM HTML5 và bố cục ngữ nghĩa trang web](/infographics/infographic-html-dom-vi.jpg)

```html
<!DOCTYPE html>                 <!-- Khai báo chuẩn HTML5 -->
<html lang="vi">                <!-- Phần tử gốc (root) -->
  <head>                        <!-- Thông tin đầu trang (không hiện trong khung nội dung) -->
    <meta charset="UTF-8">      <!-- Hỗ trợ gõ tiếng Việt không lỗi font -->
    <title>Ôn thi Tin 12</title><!-- Tiêu đề trên thanh tab trình duyệt -->
  </head>
  <body>                        <!-- Toàn bộ nội dung hiển thị trên trang web -->
    <h1>Tiêu đề lớn nhất</h1>
    <p>Đoạn văn có <strong>chữ đậm</strong>, <em>chữ nghiêng</em> và H<sub>2</sub>O, x<sup>2</sup>.</p>
  </body>
</html>
```

## 📊 Bảng thẻ định dạng văn bản hay gặp nhất trong đề thi
| Nhóm thẻ | Cú pháp HTML | Tác dụng hiển thị |
| :--- | :--- | :--- |
| **Tiêu đề** | `<h1>` → `<h6>` | Cỡ chữ giảm dần từ `h1` (lớn nhất) đến `h6` (nhỏ nhất) |
| **Đoạn & Ngắt** | `<p>`, `<br>`, `<hr>` | `<p>`: đoạn văn · `<br>`: xuống dòng (thẻ đơn) · `<hr>`: đường kẻ ngang |
| **Đậm / Nghiêng** | `<b>` / `<strong>`, `<i>` / `<em>` | In đậm (`strong` nhấn mạnh ngữ nghĩa) · In nghiêng (`em` nhấn mạnh) |
| **Chỉ số** | `<sub>`, `<sup>` | `H<sub>2</sub>O` → H₂O (chỉ số dưới) · `x<sup>2</sup>` → x² (chỉ số trên) |
| **Gạch chân / Đánh dấu** | `<u>`, `<mark>` | Gạch chân văn bản · Tô sáng (highlight) |


## 🛠️ Thực hành 2 bài mẫu HTML văn bản trước khi làm trắc nghiệm

### 📘 Ví dụ thực hành 1: Trang giới thiệu lớp học với đủ cấp tiêu đề & nhấn mạnh
```html
<!DOCTYPE html>
<html lang="vi">
<head>
  <meta charset="UTF-8">
  <title>Lớp 12A1 - THPT Trần Phú</title>
</head>
<body>
  <h1>CHÀO MỪNG ĐẾN VỚI LỚP 12A1</h1>
  <h2>Mục tiêu ôn thi Tốt nghiệp THPT</h2>
  <p>Môn <strong>Tin học 12</strong> theo chương trình <em>GDPT 2018</em> rất trực quan.<br>
     Kí hiệu cần nhớ: <mark>HTML5 + CSS3</mark>.</p>
  <hr>
</body>
</html>
```

### 📗 Ví dụ thực hành 2: Trình bày công thức Hóa học & Toán học (`sub` vs `sup`)
```html
<p>Phản ứng hóa học: 2H<sub>2</sub> + O<sub>2</sub> &rarr; 2H<sub>2</sub>O</p>
<p>Định lí Py-ta-go: a<sup>2</sup> + b<sup>2</sup> = c<sup>2</sup> (diện tích 100 m<sup>2</sup>)</p>
```
→ **Kết quả hiển thị:** 2H₂ + O₂ → 2H₂O và a² + b² = c² (diện tích 100 m²).
## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Nhầm `<title>` nằm trong `<body>`:** Sai! `<title>` và `<meta>` đặt bên trong **`<head>`**; tiêu đề bài viết hiển thị trong trang dùng **`<h1>`..`<h6>`**.
- **⚠️ Nhầm `<sub>` và `<sup>`:** **`sub`** (subscript) = chỉ số **dưới** (H₂O); **`sup`** (superscript) = chỉ số **trên** (m²).

## ⚡ Ghi nhớ trong 30 giây
1. Khung chuẩn: `<!DOCTYPE html>` → `<html>` → `<head>` (chứa `meta`, `title`, `style`, `link`) + `<body>` (nội dung).
2. `<br>`, `<hr>`, `<img>`, `<meta>`, `<input>` là **thẻ đơn** (không cần thẻ đóng).
3. `<h1>` lớn nhất, `<h6>` nhỏ nhất; `sub` ở dưới, `sup` ở trên.$MD$
  WHERE slug = 'bai-1-cau-truc-html-lien-ket-bang-bieu-mau';

  UPDATE public.lessons
  SET content_md = $MD$## 🎯 Mục tiêu bài học
- Phân biệt danh sách có thứ tự (`<ol>`), không thứ tự (`<ul>`) và danh sách mô tả (`<dl>`).
- Viết đúng cấu trúc bảng (`<table>`, `<tr>`, `<th>`, `<td>`) cùng thuộc tính gộp ô **`colspan`**, **`rowspan`**.
- Tạo siêu liên kết (`<a href="...">`) mở trang ngoài, liên kết nội bộ và mở tab mới (`target="_blank"`).

## 📊 Khối 1: Danh sách & Siêu liên kết
| Loại | Thẻ chính | Thuộc tính quan trọng |
| :--- | :--- | :--- |
| **Danh sách không thứ tự** | `<ul>` + `<li>` | CSS `list-style-type`: `disc`, `circle`, `square`, `none` |
| **Danh sách có thứ tự** | `<ol>` + `<li>` | `type="1 | A | a | I | i"`, `start="5"` |
| **Siêu liên kết** | `<a href="URL">...</a>` | `href` (địa chỉ đích), `target="_blank"` (mở thẻ mới), `#id` (nhảy trong trang) |

## 💻 Khối 2: Mã nguồn Bảng gộp ô & Liên kết
```html
<!-- Siêu liên kết mở ở tab mới -->
<a href="https://tranphu.edu.vn" target="_blank">Website Trường THPT Trần Phú</a>

<!-- Bảng có gộp 2 cột (colspan) và gộp 2 hàng (rowspan) -->
<table border="1">
  <caption>Bảng điểm Tin học 12</caption>
  <tr>
    <th rowspan="2">Họ và tên</th>     <!-- Gộp 2 hàng dọc -->
    <th colspan="2">Điểm thành phần</th> <!-- Gộp 2 cột ngang -->
  </tr>
  <tr>
    <th>Thường xuyên</th>
    <th>Giữa kì</th>
  </tr>
  <tr>
    <td>Nguyễn Minh An</td>
    <td>9.0</td>
    <td>9.5</td>
  </tr>
</table>
```


## 🛠️ Thực hành 3 dạng bài HTML: Danh sách – Bảng gộp ô – Liên kết

### 📘 Ví dụ 1: Danh sách có thứ tự bắt đầu từ số 5 & danh sách lồng nhau
```html
<ol type="A" start="5">
  <li>Chủ đề E (bắt đầu từ chữ E)</li>
  <li>Chủ đề F:
    <ul>
      <li>HTML5 cơ bản</li>
      <li>CSS định dạng</li>
    </ul>
  </li>
</ol>
```

### 📗 Ví dụ 2: Bảng Thời khóa biểu gộp cột (`colspan`) & gộp hàng (`rowspan`)
```html
<table border="1">
  <tr>
    <th rowspan="2">Buổi</th>
    <th colspan="2">Lịch ôn thi Tin học</th>
  </tr>
  <tr>
    <th>Thứ 3</th>
    <th>Thứ 5</th>
  </tr>
  <tr>
    <td>Chiều</td>
    <td>HTML &amp; CSS</td>
    <td>SQL &amp; Python</td>
  </tr>
</table>
```

### 📙 Ví dụ 3: 3 loại siêu liên kết hay thi (Ngoài, Tab mới, Nhảy trong trang)
```html
<a href="https://tranphu.edu.vn" target="_blank">Mở cổng thông tin trường ở tab mới</a><br>
<a href="bai-tap.html">Chuyển sang trang nội bộ cùng thư mục</a><br>
<a href="#phan-cuoi">Nhảy xuống mục có id="phan-cuoi" trong cùng trang</a>
```
## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Nhầm `<a href>` với `<link href>`:** Tạo siêu liên kết bấm được trên trang dùng **`<a href="...">`**; còn `<link rel="stylesheet" href="...">` dùng để nhúng tệp CSS ngoài trong `<head>`.
- **⚠️ Nhầm `colspan` và `rowspan`:** **`col`** (column) = gộp **cột** (theo chiều ngang); **`row`** = gộp **hàng** (theo chiều dọc).
- **⚠️ Nhầm `<th>` và `<td>`:** `<th>` là ô tiêu đề (mặc định **in đậm, căn giữa**); `<td>` là ô dữ liệu thường.

## ⚡ Ghi nhớ trong 30 giây
1. **`<ul>`** (chấm tròn) · **`<ol>`** (đánh số) · mỗi mục đều bọc trong **`<li>`**.
2. **`<tr>`** = dòng · **`<th>`** = ô tiêu đề · **`<td>`** = ô dữ liệu · **`colspan`** gộp cột · **`rowspan`** gộp hàng.
3. Siêu liên kết bắt buộc dùng thẻ **`<a>`** với thuộc tính **`href`** (không phải `src`).$MD$
  WHERE slug = 'bai-2-danh-sach-bang-va-lien-ket-html';

  UPDATE public.lessons
  SET content_md = $MD$## 🎯 Mục tiêu bài học
- Viết đúng cú pháp chèn ảnh (`<img>`), âm thanh (`<audio>`), video (`<video>`) và khung nhúng (`<iframe>`).
- Hiểu rõ vai trò các thẻ bố cục ngữ nghĩa HTML5 (`<header>`, `<nav>`, `<main>`, `<section>`, `<article>`, `<footer>`).

## 📊 Bảng tổng hợp 4 thẻ Đa phương tiện & Nhúng
| Thẻ | Cú pháp chuẩn cần nhớ | Thuộc tính then chốt |
| :--- | :--- | :--- |
| **Ảnh** | `<img src="anh.jpg" alt="Mô tả" width="400">` | `src` (đường dẫn ảnh), `alt` (chữ thay thế khi lỗi ảnh / hỗ trợ người khiếm thị) |
| **Âm thanh** | `<audio src="nhac.mp3" controls></audio>` | `controls` (hiện thanh phát/âm lượng), `autoplay`, `loop`, `muted` |
| **Video** | `<video width="600" controls poster="bia.jpg"><source src="clip.mp4" type="video/mp4"></video>` | `controls`, `poster` (ảnh bìa trước khi bấm phát), `width`/`height` |
| **Khung nhúng** | `<iframe src="https://..." width="600" height="400"></iframe>` | Nhúng trực tiếp trang web khác, bản đồ Google Maps hoặc video YouTube |

## 🗺️ Sơ đồ bố cục thẻ ngữ nghĩa HTML5
```text
┌────────────────────────────────────────────────────────┐
│  <header>  Logo, tên trang web, banner đầu trang       │
├────────────────────────────────────────────────────────┤
│  <nav>     Thanh điều hướng (Menu các liên kết chính)  │
├──────────────────────────────────┬─────────────────────┤
│  <main>  Nội dung chính          │ <aside>             │
│   ├── <section> Khu vực chủ đề   │ Thanh bên, mục lục  │
│   └── <article> Bài viết độc lập │                     │
├──────────────────────────────────┴─────────────────────┤
│  <footer>  Bản quyền, địa chỉ liên hệ cuối trang       │
└────────────────────────────────────────────────────────┘
```


## 🛠️ Thực hành 2 bài mẫu Đa phương tiện & Khung ngữ nghĩa HTML5

### 📘 Ví dụ 1: Chèn đủ Ảnh, Âm thanh, Video có ảnh bìa & Khung nhúng `iframe`
```html
<!-- Ảnh có thuộc tính thay thế alt -->
<img src="anh-truong.jpg" alt="Sân trường THPT Trần Phú" width="480">

<!-- Âm thanh có thanh điều khiển và lặp lại -->
<audio controls loop>
  <source src="nhac-nen.mp3" type="audio/mpeg">
</audio>

<!-- Video có ảnh bìa poster và nút phát -->
<video width="600" controls poster="bia-clip.jpg">
  <source src="gioi-thieu-clb.mp4" type="video/mp4">
</video>

<!-- Nhúng trực tiếp một trang web khác -->
<iframe src="https://tranphu.edu.vn" width="600" height="350"></iframe>
```

### 📗 Ví dụ 2: Bố cục chuẩn trang báo tường điện tử bằng thẻ ngữ nghĩa HTML5
```html
<header><h1>Báo tường 20/11 — Lớp 12A1</h1></header>
<nav>
  <a href="#trang-chu">Trang chủ</a> | <a href="#bai-viet">Bài viết</a>
</nav>
<main>
  <section>
    <article>
      <h2>Kỉ niệm mái trường Trần Phú</h2>
      <p>Nội dung bài viết độc lập đặt trong thẻ &lt;article&gt;.</p>
    </article>
  </section>
</main>
<footer><p>&copy; 2025 THPT Trần Phú</p></footer>
```
## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Nhầm `src` với `href`:** `<img>`, `<audio>`, `<video>`, `<iframe>`, `<source>` đều dùng **`src`** (không dùng `href`).
- **⚠️ Quên thuộc tính `controls`:** Thiếu `controls` trong `<audio>` / `<video>` sẽ **không hiện nút phát và thanh âm lượng**.

## ⚡ Ghi nhớ trong 30 giây
1. `<img>` là thẻ đơn, luôn nên có **`src`** và **`alt`**.
2. `<audio>` & `<video>` cần **`controls`** để người dùng điều khiển phát/dừng.
3. `<iframe>` nhúng trang web khác vào bên trong trang hiện tại.$MD$
  WHERE slug = 'bai-2-da-phuong-tien-va-bo-cuc-html5';

  UPDATE public.lessons
  SET content_md = $MD$## 🎯 Mục tiêu bài học
- Biết tạo biểu mẫu thu thập dữ liệu người dùng bằng thẻ `<form>`.
- Phân biệt rõ **`radio`** (chọn 1) với **`checkbox`** (chọn nhiều) và cách liên kết `<label for="...">` với `id`.

## 📊 Khối kiến thức: Các loại điều khiển nhập liệu trong `<form>`
| Phần tử / Thuộc tính | Vai trò & Hành vi trên trình duyệt |
| :--- | :--- |
| `<input type="text">` | Ô nhập văn bản một dòng (họ tên, tên đăng nhập) |
| `<input type="password">` | Ô nhập mật khẩu (ẩn kí tự thành dấu chấm tròn `••••`) |
| `<input type="radio" name="g">` | **Chọn duy nhất 1** phương án trong cùng nhóm có **cùng `name`** |
| `<input type="checkbox">` | **Chọn nhiều** phương án độc lập cùng lúc |
| `<input type="submit">` | Nút gửi dữ liệu biểu mẫu lên máy chủ |
| `<textarea rows="4">` | Vùng nhập văn bản **nhiều dòng** (góp ý, mô tả) |
| `<select>` + `<option>` | Danh sách chọn thả xuống (Dropdown) |
| `<label for="x">` | Nhãn gắn với ô có `id="x"` → bấm vào chữ nhãn cũng kích hoạt ô nhập |

## 💻 Mã nguồn Biểu mẫu đăng kí chuẩn thi THPT
```html
<form action="/dang-ki" method="POST">
  <label for="hoten">Họ và tên:</label>
  <input type="text" id="hoten" name="hoten" required><br>

  <!-- Radio cùng name="nhanh" → chỉ chọn được 1 -->
  <p>Chọn định hướng thi:</p>
  <input type="radio" id="cs" name="nhanh" value="CS">
  <label for="cs">Khoa học máy tính (CS)</label>
  <input type="radio" id="ict" name="nhanh" value="ICT">
  <label for="ict">Tin học ứng dụng (ICT)</label><br>

  <!-- Checkbox → chọn nhiều CLB -->
  <input type="checkbox" id="clb1" name="clb" value="coding">
  <label for="clb1">CLB Lập trình</label>

  <input type="submit" value="Gửi đăng kí">
</form>
```


## 🛠️ Thực hành 3 mẫu Biểu mẫu (Form) chuẩn đề thi THPT

### 📘 Mẫu 1: Biểu mẫu Đăng nhập (`text`, `password`, `submit`)
```html
<form action="/login" method="POST">
  <label for="user">Tên đăng nhập:</label>
  <input type="text" id="user" name="username" required><br>
  <label for="pass">Mật khẩu:</label>
  <input type="password" id="pass" name="password" required><br>
  <input type="submit" value="Đăng nhập">
</form>
```

### 📗 Mẫu 2: Biểu mẫu chọn 1 (`radio`) kết hợp chọn nhiều (`checkbox`)
```html
<form>
  <!-- Chọn 1 định hướng (bắt buộc CÙNG name="huong") -->
  <input type="radio" id="r1" name="huong" value="ICT"><label for="r1">ICT</label>
  <input type="radio" id="r2" name="huong" value="CS"><label for="r2">CS</label><br>

  <!-- Chọn nhiều CLB cùng lúc -->
  <input type="checkbox" id="c1" name="clb" value="tin"><label for="c1">CLB Tin học</label>
  <input type="checkbox" id="c2" name="clb" value="anh"><label for="c2">CLB Tiếng Anh</label>
</form>
```

### 📙 Mẫu 3: Danh sách thả xuống (`select`) & Vùng góp ý nhiều dòng (`textarea`)
```html
<label for="lop">Chọn lớp:</label>
<select id="lop" name="lop">
  <option value="12A1">12A1</option>
  <option value="12A2">12A2</option>
</select><br>
<label for="gopy">Ý kiến đóng góp:</label><br>
<textarea id="gopy" name="gopy" rows="4" cols="40" placeholder="Nhập góp ý..."></textarea>
```
## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Radio khác `name`:** Nếu 2 nút `type="radio"` đặt `name` **khác nhau**, trình duyệt cho chọn cả 2 (mất tác dụng chọn 1!).
- **⚠️ Nhầm `for` gắn với `name`:** Thuộc tính `for` của `<label>` phải trùng khít với **`id`** của `<input>` (không phải `name`).

## ⚡ Ghi nhớ trong 30 giây
1. **`radio`** (trùng `name`) = chọn 1 · **`checkbox`** = chọn nhiều · **`password`** = ẩn kí tự.
2. **`<label for="A">`** luôn khớp với **`id="A"`**.
3. Nhập văn bản nhiều dòng dùng **`<textarea>`**; danh sách thả xuống dùng **`<select>` + `<option>`**.$MD$
  WHERE slug = 'bai-4-bieu-mau-html-form';

  UPDATE public.lessons
  SET content_md = $MD$## 🎯 Mục tiêu bài học
- Phân biệt rõ **3 cách áp dụng CSS** vào HTML (**Inline, Internal, External**).
- Viết chuẩn cú pháp CSS và thuộc các thuộc tính định dạng **màu chữ, màu nền, phông chữ, căn lề**.

## 📊 Khối 1: So sánh 3 cách gắn CSS vào trang web
| Cách nhúng CSS | Vị trí viết | Cú pháp mẫu | Khi nào dùng? |
| :--- | :--- | :--- | :--- |
| **1. Inline CSS** | Thuộc tính `style` ngay trong thẻ mở | `<p style="color: red;">Chào</p>` | Định dạng nhanh **1 phần tử duy nhất** (độ ưu tiên cao nhất) |
| **2. Internal CSS** | Trong cặp thẻ `<style>...</style>` đặt ở `<head>` | `<style> p { color: blue; } </style>` | Định dạng riêng cho **1 trang HTML** |
| **3. External CSS** | Tệp `.css` riêng, liên kết bằng `<link>` ở `<head>` | `<link rel="stylesheet" href="style.css">` | **Khuyên dùng** cho nhiều trang web dùng chung 1 giao diện |

## 💻 Khối 2: Cú pháp & Thuộc tính văn bản – màu sắc chuẩn
```css
/* Cú pháp: bộ_chọn { thuộc_tính: giá_trị; } */
h1 {
  color: #1e3a8a;              /* Màu chữ (tên màu / mã HEX / rgb) */
  background-color: #fef3c7;   /* Màu nền */
  font-family: Arial, sans-serif; /* Phông chữ */
  font-size: 24px;             /* Cỡ chữ */
  font-weight: bold;           /* Độ đậm: normal | bold */
  font-style: italic;          /* Kiểu nghiêng: normal | italic */
  text-align: center;          /* Căn lề: left | center | right | justify */
  text-decoration: none;       /* Gạch chân: underline | none */
}
```


## 🛠️ Thực hành 3 cách nhúng CSS & Định dạng văn bản

### 📘 Ví dụ 1: External CSS (tệp `style.css` dùng chung cho cả website)
```html
<!-- Trong thẻ <head> của tệp index.html -->
<link rel="stylesheet" href="style.css">
```
```css
/* Nội dung tệp style.css */
body { font-family: Arial, sans-serif; background-color: #f8fafc; }
h1   { color: #1e3a8a; text-align: center; font-size: 28px; }
a    { color: #2563eb; text-decoration: none; font-weight: bold; }
```

### 📗 Ví dụ 2: Internal CSS vs Inline CSS (Kiểm tra quy tắc nào thắng)
```html
<head>
  <style>
    p { color: blue; font-style: italic; }   /* Internal CSS */
  </style>
</head>
<body>
  <p>Đoạn 1: Chữ màu xanh dương, in nghiêng.</p>
  <p style="color: crimson;">Đoạn 2: Chữ màu đỏ đậm (Inline thắng Internal), vẫn in nghiêng.</p>
</body>
```
## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Nhầm `color` với `font-color` / `text-color`:** CSS **CHỈ** dùng **`color`** để chỉnh màu chữ (không có `font-color`).
- **⚠️ Nhầm cách liên kết External CSS:** Dùng **`<link rel="stylesheet" href="style.css">`** trong `<head>` (không dùng `src=` và không dùng thẻ `<a>`).
- **⚠️ Nhầm `font-style: italic` với `font-weight: bold`:** `style` = nghiêng; `weight` = đậm.

## ⚡ Ghi nhớ trong 30 giây
1. **3 cách nhúng:** Inline (`style="..."`) · Internal (`<style>`) · External (`<link rel="stylesheet" href="...">`).
2. **Màu chữ = `color`** · **Màu nền = `background-color`** · **Đậm = `font-weight: bold`** · **Nghiêng = `font-style: italic`**.
3. Cuối mỗi khai báo thuộc tính CSS ngăn cách bằng dấu chấm phẩy **`;`**.$MD$
  WHERE slug = 'bai-5-gioi-thieu-css-va-dinh-dang-van-ban';

  UPDATE public.lessons
  SET content_md = $MD$## 🎯 Mục tiêu bài học
- Sử dụng thành thạo các bộ chọn: **thẻ**, **`.class`**, **`#id`**, **tổ hợp (`p, h1` vs `div p`)** và **lớp giả (`:hover`, `:focus`, `:active`)**.
- Nắm chắc **Tháp độ ưu tiên CSS** và cấu tạo 4 lớp của **Mô hình hộp (Box Model)**.

## 🗺️ Infographic Mô hình hộp & Tháp độ ưu tiên CSS
![Infographic Mô hình hộp CSS Box Model và Tháp độ ưu tiên bộ chọn CSS](/infographics/infographic-css-box-model-vi.jpg)

## 📊 Khối 1: Bảng tra nhanh Bộ chọn & Lớp giả CSS
| Bộ chọn | Kí hiệu | Ý nghĩa | Độ ưu tiên |
| :--- | :--- | :--- | :---: |
| **Inline style** | `style="..."` | Gắn trực tiếp trên thẻ HTML | Cao nhất (sau `!important`) |
| **ID** | `#tieu-de` | Chọn phần tử có `id="tieu-de"` (duy nhất 1 phần tử) | Rất cao (100) |
| **Class** | `.noi-bat` | Chọn mọi phần tử có `class="noi-bat"` (1 thẻ có thể mang nhiều class) | Trung bình (10) |
| **Lớp giả** | `a:hover`, `input:focus` | Trạng thái khi di chuột vào (`:hover`), đang chọn ô nhập (`:focus`), đang nhấn (`:active`) | Trung bình (10) |
| **Phần tử (Tag)** | `p`, `h1` | Chọn tất cả thẻ cùng tên | Thấp (1) |
| **Nhóm vs Con cháu** | `p, h1` vs `div p` | `p, h1`: cả `p` và `h1` · `div p`: thẻ `p` nằm bên trong `div` | Tính theo từng thành phần |

## 💻 Khối 2: Mô hình hộp (Box Model) từ trong ra ngoài
```css
.card {
  width: 300px;               /* 1. Content: Vùng chứa nội dung */
  padding: 16px;              /* 2. Padding: Khoảng đệm TRONG viền */
  border: 2px solid #2563eb;  /* 3. Border:  Đường viền hộp */
  margin: 20px;               /* 4. Margin:  Lề NGOÀI tách các hộp với nhau */
}
.card:hover {
  background-color: #eff6ff;  /* Đổi nền khi di chuột vào */
}
```


## 🛠️ Thực hành 3 dạng bài tập CSS hay ra trong đề thi

### 📘 Bài tập 1: Xác định màu chữ theo Tháp độ ưu tiên bộ chọn
```html
<style>
  p { color: black; }             /* Ưu tiên: 1 (Thẻ) */
  .noi-bat { color: blue; }       /* Ưu tiên: 10 (Class) */
  #tieu-diem { color: green; }    /* Ưu tiên: 100 (ID) → THẮNG! */
</style>
<p id="tieu-diem" class="noi-bat">Đoạn văn này hiển thị màu xanh lá (green)!</p>
```

### 📗 Bài tập 2: Tính tổng chiều rộng hộp (CSS Box Model mặc định)
```css
.hop {
  width: 200px;            /* Nội dung: 200px */
  padding: 15px;           /* Đệm trái 15px + phải 15px = 30px */
  border: 2px solid blue;  /* Viền trái 2px + phải 2px = 4px */
  margin: 10px;            /* Lề ngoài tách hộp khác */
}
/* Tổng chiều rộng hộp (tính cả viền) = 200 + 15*2 + 2*2 = 234px */
```

### 📙 Bài tập 3: Hiệu ứng tương tác bảng & ô nhập với `:hover` và `:focus`
```css
table { width: 100%; border-collapse: collapse; }
th, td { border: 1px solid #cbd5e1; padding: 8px; }
tr:hover { background-color: #eff6ff; }                  /* Đổi màu nền dòng khi rê chuột */
input[type="text"]:focus { border: 2px solid #2563eb; }  /* Viền xanh khi bấm chọn ô nhập */
```
## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Nhầm `padding` và `margin`:** **`padding`** nằm **bên trong** đường viền (đẩy chữ khỏi viền); **`margin`** nằm **bên ngoài** đường viền (tạo khoảng cách giữa hai phần tử).
- **⚠️ Nhầm `.` (class) và `#` (id):** **Dấu chấm `.`** = `class` (dùng lại nhiều lần); **Dấu thăng `#`** = `id` (duy nhất).
- **⚠️ Trạng thái `display: none` vs `visibility: hidden`:** `display: none` xóa khỏi bố cục (không chiếm chỗ); `visibility: hidden` làm tàng hình nhưng **vẫn chiếm chỗ**.

## ⚡ Ghi nhớ trong 30 giây
1. **Box Model từ trong ra ngoài:** `Content` → `Padding` → `Border` → `Margin`.
2. **Tháp ưu tiên:** `!important` > Inline > `#id` > `.class` / `:hover` > thẻ (`p`, `h1`); cùng mức ưu tiên thì **quy tắc viết sau thắng**.
3. Một phần tử HTML có thể gắn **nhiều `class`** (cách nhau bằng dấu cách), nhưng chỉ nên có **1 `id` duy nhất**.$MD$
  WHERE slug = 'bai-2-dinh-dang-css-bo-chon-box-model';

  UPDATE public.lessons
  SET content_md = $MD$## 🎯 Mục tiêu bài học
- Nêu rõ công việc chính của nghề **Sửa chữa và bảo trì máy tính** (nhóm nghề Dịch vụ).
- Xác định yêu cầu kiến thức, kĩ năng mềm, ngành đào tạo liên quan và nhu cầu nhân lực.

## 🗺️ Infographic 2 nhóm nghề cốt lõi trong Tin học 12
![Infographic Hai trụ cột nghề nghiệp CNTT: Nhóm nghề Dịch vụ và Nhóm nghề Quản trị](/infographics/infographic-it-careers-vi.svg)

## 📊 Khối kiến thức: Nghề Sửa chữa & Bảo trì máy tính (Nhóm Dịch vụ)
| Yếu tố hướng nghiệp | Nội dung trọng tâm |
| :--- | :--- |
| **Công việc chính** | • **Phần cứng:** Lắp đặt, thay thế linh kiện (RAM, SSD, nguồn...), vệ sinh, chẩn đoán lỗi thiết bị.<br>• **Phần mềm:** Cài đặt/cập nhật hệ điều hành, trình điều khiển (driver), diệt virus, sao lưu dữ liệu.<br>• **Hỗ trợ người dùng (Helpdesk):** Tư vấn cấu hình, hướng dẫn sử dụng, khắc phục sự cố máy trạm. |
| **Kiến thức & Kĩ năng** | Hiểu cấu trúc máy tính, hệ điều hành, mạng cơ bản; **kĩ năng giao tiếp**, lắng nghe, chẩn đoán sự cố và tự cập nhật công nghệ mới. |
| **Ngành học liên quan** | Kĩ thuật sửa chữa lắp ráp máy tính (Cao đẳng/Trung cấp nghề), Công nghệ kĩ thuật máy tính, Công nghệ thông tin. |
| **Nhu cầu nhân lực** | Ổn định và cao tại doanh nghiệp, trường học, bệnh viện, trung tâm bảo hành nhờ số lượng thiết bị số ngày càng lớn. |

## 💡 Ví dụ minh họa
- **Tình huống thực tế của Kĩ thuật viên bảo trì máy tính:** Máy tính phòng kế toán khởi động chậm và báo lỗi thiếu bộ nhớ. Kĩ thuật viên kiểm tra phần cứng → nâng cấp ổ cứng HDD lên **SSD**, nâng cấp **RAM**, cài lại hệ điều hành, sao lưu dữ liệu và hướng dẫn nhân viên cách sử dụng an toàn.

## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Nhầm việc của Kĩ thuật viên sửa chữa với Kĩ sư quản trị mạng:** Kĩ thuật viên sửa chữa tập trung vào **máy tính cá nhân, linh kiện, cài phần mềm & hỗ trợ người dùng**; còn thiết kế hạ tầng mạng, tường lửa, bảo mật hệ thống lớn thuộc **Nhóm nghề Quản trị**.

## ⚡ Ghi nhớ trong 30 giây
1. **Nhóm Dịch vụ** = Sửa chữa, bảo trì phần cứng + cài đặt phần mềm + hỗ trợ khách hàng.
2. Không chỉ cần giỏi kĩ thuật mà còn cần **kĩ năng giao tiếp và tư vấn khách hàng**.$MD$
  WHERE slug = 'bai-1-nhom-nghe-dich-vu-va-quan-tri-cntt';

  UPDATE public.lessons
  SET content_md = $MD$## 🎯 Mục tiêu bài học
- Phân biệt rõ công việc của **Quản trị mạng**, **Bảo mật hệ thống thông tin** và **Quản trị & bảo trì hệ thống**.
- Biết cách tự tìm kiếm, đánh giá thông tin hướng nghiệp và chứng chỉ CNTT uy tín.

## 📊 Bảng đối chiếu 3 vị trí thuộc Nhóm nghề Quản trị
| Vị trí nghề nghiệp | Công việc cốt lõi | Ngành đào tạo liên quan |
| :--- | :--- | :--- |
| **Quản trị mạng** | Thiết kế, cấu hình thiết bị mạng (Router, Switch), phân quyền truy cập, giám sát hiệu năng và xử lí sự cố đường truyền | Mạng máy tính và Truyền thông dữ liệu |
| **Bảo mật hệ thống thông tin** | Thiết lập tường lửa, mã hóa, kiểm tra lỗ hổng, phát hiện và ứng phó tấn công mạng, tuân thủ luật an ninh mạng | An toàn thông tin (An ninh mạng) |
| **Quản trị & Bảo trì hệ thống** | Vận hành máy chủ (Server), hệ CSDL, sao lưu phục hồi dữ liệu, đảm bảo hệ thống thông tin hoạt động 24/7 | Hệ thống thông tin, Công nghệ thông tin |

## 💡 Kĩ năng tra cứu hướng nghiệp thông minh
- Tra cứu **chương trình đào tạo** (chuẩn đầu ra, tổ hợp xét tuyển) trên cổng thông tin các trường ĐH/CĐ uy tín.
- Đọc **tin tuyển dụng thực tế** để biết yêu cầu chứng chỉ (CCNA, CompTIA, AWS...) và kĩ năng ngoại ngữ.
- Giao lưu trao đổi qua các kênh truyền thông số đáng tin cậy với thầy cô, cựu học sinh, chuyên gia.

## 💡 Ví dụ minh họa
- **Phân vai xử lí sự cố tại doanh nghiệp:**
  - *Đứt kết nối mạng giữa 2 tầng lầu, cần cấu hình lại Router/Switch* → **Kĩ sư Quản trị mạng**.
  - *Phát hiện dấu hiệu truy cập trái phép, tấn công mã độc đòi tiền chuộc* → **Chuyên viên Bảo mật hệ thống thông tin**.
  - *Máy chủ CSDL quá tải, cần sao lưu và phục hồi dữ liệu* → **Quản trị & Bảo trì hệ thống**.

## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Nhầm "Quản trị mạng phải tự lập trình ứng dụng di động / thiết kế web thương mại":** Sai! Quản trị mạng tập trung **vận hành, phân quyền, bảo vệ và khắc phục sự cố hạ tầng mạng**.

## ⚡ Ghi nhớ trong 30 giây
1. **Nhóm Quản trị gồm 3 nhánh lớn:** Quản trị mạng · Bảo mật HTTT · Quản trị & bảo trì hệ thống.
2. Chuyển đổi số làm **nhu cầu nhân lực Quản trị và An toàn thông tin tăng rất mạnh**.
3. Khi chọn chứng chỉ CNTT, quan trọng nhất là **mức độ công nhận của nhà tuyển dụng**, lộ trình học và chi phí.$MD$
  WHERE slug = 'bai-2-nhom-nghe-quan-tri-cntt';

  UPDATE public.lessons
  SET content_md = $MD$## 🎯 Mục tiêu bài học
- Nắm quy trình chuẩn thiết kế website bằng phần mềm kéo – thả (**Mobirise, Google Sites**).
- Tổ chức hợp lí cấu trúc **Header – Thanh điều hướng (Menu) – Nội dung chính – Chân trang (Footer)** và hệ thống **trang con**.

## 🗺️ Sơ đồ bố cục chuẩn & Quy trình 4 bước tạo Website
![Infographic Bố cục trang web chuẩn HTML5 gồm Header, Nav, Main Content và Footer](/infographics/infographic-html-dom-vi.jpg)

```text
  [1. Lập kế hoạch]   ──► [2. Dựng khung]     ──► [3. Thêm nội dung]   ──► [4. Kiểm tra & Xuất bản]
  • Mục tiêu trang        • Chọn Theme đồng bộ    • Khối văn bản, ảnh      • Xem trước PC & Mobile
  • Sơ đồ trang con       • Header + Logo         • Bộ sưu tập, video      • Kiểm tra mọi liên kết
  • Chuẩn bị ảnh/bài      • Menu + Footer chung   • Biểu mẫu liên hệ       • Publish lên Internet
```

## 📊 So sánh nhanh 2 công cụ phổ biến
| Tiêu chí | Mobirise (Ngoại tuyến) | Google Sites (Trực tuyến) |
| :--- | :--- | :--- |
| **Cách vận hành** | Cài trên máy tính, kéo thả các khối (Block) | Chạy ngay trên trình duyệt web, lưu trên Google Drive |
| **Xuất bản** | Xuất ra thư mục tĩnh (`index.html` + `assets/`) rồi tải lên hosting | Bấm **Publish** là có đường link công khai ngay |
| **Điểm chung** | Không cần tự gõ toàn bộ HTML/CSS, tự động tối ưu giao diện điện thoại (Responsive) | |


## 🛠️ Thực hành 2 dự án lập cấu trúc Website (Mobirise / Google Sites)

### 📘 Dự án mẫu 1: Website Câu lạc bộ Tin học THPT Trần Phú
- **Sơ đồ 4 trang con:** `Trang chủ (index.html)` · `Giới thiệu` · `Hoạt động` · `Liên hệ`.
- **Thiết kế Header & Menu:** Đặt Logo CLB góc trái (nhấp vào quay về Trang chủ), thanh Menu ngang hiển thị đồng nhất trên cả 4 trang.
- **Thiết kế Footer:** Ghi tên trường, email CLB, liên kết nhóm học tập và năm bản quyền.

### 📗 Dự án mẫu 2: Website Giới thiệu Du lịch & Làng nghề địa phương
- **Chọn Theme đồng bộ:** Tông màu xanh – vàng, chọn 1 cặp phông chữ dễ đọc trên toàn site.
- **Trang chủ:** Khối Banner toàn màn hình kèm nút CTA *"Khám phá ngay"* dẫn tới trang *Địa điểm nổi bật*.
- **Trang con Địa điểm:** Chia bố cục lưới 3 cột gồm ảnh đại diện + tên địa điểm + tóm tắt 2 dòng.
## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Chỉ đặt Thanh điều hướng (Menu) ở Trang chủ:** Sai! Menu cần hiển thị **nhất quán ở tất cả các trang con** để người xem chuyển trang dễ dàng.
- **⚠️ Nghĩ phần mềm tạo web bắt buộc phải viết toàn bộ code CSS bằng tay:** Sai! Phần mềm cung cấp sẵn **Theme** và **khối mẫu (Block)** kéo thả.

## ⚡ Ghi nhớ trong 30 giây
1. **4 vùng chuẩn:** Header (Logo/Banner) · Nav (Menu chuyển trang) · Main (Nội dung) · Footer (Bản quyền/Liên hệ).
2. Luôn lập **sơ đồ trang con (Sitemap)** và chuẩn bị tư liệu trước khi kéo thả giao diện.$MD$
  WHERE slug = 'bai-1-ict-phan-mem-tao-trang-web';

  UPDATE public.lessons
  SET content_md = $MD$## 🎯 Mục tiêu bài học
- Chọn đúng thành phần chèn **ảnh, bộ sưu tập (Gallery/Carousel), video, bản đồ và biểu mẫu (Form)**.
- Thực hiện kiểm tra đa thiết bị (**Preview**) và **xuất bản (Publish)** trang web đúng quy trình, tuân thủ bản quyền.

## 📊 Khối kiến thức: Chọn đúng thành phần cho từng nhu cầu thực tế
| Nhu cầu trên trang web | Thành phần nên dùng trong phần mềm tạo web | Lưu ý quan trọng |
| :--- | :--- | :--- |
| Trưng bày nhiều ảnh hoạt động đẹp mắt | **Bộ sưu tập ảnh (Gallery / Image Carousel)** | Tối ưu dung lượng ảnh, tôn trọng bản quyền/ghi nguồn |
| Chèn video giới thiệu trường/CLB | **Nhúng liên kết YouTube (URL / Embed)** | Giúp web nhẹ, tải nhanh hơn so với tải tệp video nặng lên web |
| Thu thập đăng kí CLB / Góp ý | **Biểu mẫu (Form / Google Forms)** | Đặt ở trang Liên hệ hoặc khu vực nội dung chính (không nhét chật vào chân trang) |
| Chỉ đường tới trường / cửa hàng | **Nhúng Bản đồ (Google Maps)** | Cho phép phóng to, thu nhỏ, xem chỉ đường trực tiếp |
| Kiểm tra trước khi công khai | **Xem trước (Preview)** trên PC, Tablet, Mobile | Soát lỗi chính tả, vỡ khung, liên kết hỏng |


## 🛠️ Thực hành 2 kịch bản hoàn thiện & xuất bản Website

### 📘 Kịch bản 1: Tối ưu trang Đa phương tiện & Đăng kí CLB (Google Sites)
1. Trang *Hoạt động*: Chèn **Băng chuyền hình ảnh (Image Carousel)** cho 12 ảnh sự kiện + nhúng **video YouTube bằng URL** (giúp trang tải nhanh, không nặng dung lượng).
2. Trang *Liên hệ*: Chèn **Google Forms** thu thập Họ tên, Lớp, Định hướng (ICT/CS) + nhúng **Google Maps** chỉ đường tới trường.
3. Kiểm tra **Xem trước (Preview)** trên đủ 3 khung hình (**Máy tính · Máy tính bảng · Điện thoại**) → bấm **Publish** lấy đường link công khai.

### 📗 Kịch bản 2: Xuất bản Website tĩnh bằng Mobirise
1. Bấm **Publish → Local drive folder** chọn thư mục `Website_CLB`.
2. Kiểm tra thư mục kết quả luôn gồm tệp trang chủ **`index.html`**, các trang con (`gioithieu.html`, `lienhe.html`) và thư mục **`assets/`** (chứa ảnh, CSS, JS).
3. Đưa toàn bộ thư mục lên máy chủ lưu trữ (GitHub Pages / Vercel / Hosting) để mọi người truy cập qua URL (không gửi rời từng tệp `.html` qua email).
## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Nhầm cách chia sẻ website duy nhất là gửi tệp `.html` qua email:** Sai! Cần **xuất bản (Publish)** lên máy chủ lưu trữ (Google Sites, GitHub Pages, Vercel...) để mọi người truy cập qua đường dẫn URL.
- **⚠️ Cho rằng mọi ảnh trên web đều phải tự chụp 100%:** Sai! Có thể dùng ảnh có giấy phép mở (Creative Commons) hoặc có xin phép và ghi nguồn đầy đủ.

## ⚡ Ghi nhớ trong 30 giây
1. Video nên **nhúng qua URL YouTube** thay vì tải tệp nặng; đăng kí/liên hệ dùng **Biểu mẫu (Form)**.
2. Trước khi **Publish**, bắt buộc **Preview** trên cả màn hình máy tính và điện thoại.
3. Khi xuất bản ra máy cục bộ (Mobirise), tệp trang chủ mặc định tên là **`index.html`**.$MD$
  WHERE slug = 'bai-2-ict-da-phuong-tien-bieu-mau-xuat-ban-web';

  UPDATE public.lessons
  SET content_md = $MD$## 🎯 Mục tiêu bài học
- Phân biệt rõ quan hệ bao hàm **AI ⊃ Học máy (ML) ⊃ Học sâu (DL)**.
- Nắm quy trình **4 bước huấn luyện mô hình Học máy**.
- Phân biệt chính xác **Học có giám sát (Supervised)** và **Học không giám sát (Unsupervised)** qua ví dụ thực tế.

## 🗺️ Infographic AI – Học máy – Học sâu & 2 Phương pháp học
![Infographic Mối quan hệ AI – Học máy – Học sâu và phân biệt Học có giám sát với Không giám sát](/infographics/infographic-ml-datascience-vi.svg)

```text
  QUY TRÌNH 4 BƯỚC HỌC MÁY:
  [1. Thu thập & Chuẩn bị dữ liệu] ─► [2. Huấn luyện mô hình] ─► [3. Đánh giá (Test)] ─► [4. Triển khai]
```

## 📊 Bảng đối chiếu: Học có giám sát vs Học không giám sát
| Tiêu chí | Học có giám sát (Supervised Learning) | Học không giám sát (Unsupervised Learning) |
| :--- | :--- | :--- |
| **Dữ liệu huấn luyện** | **Có nhãn (đáp án sẵn)** do con người/hệ thống gắn | **Không có nhãn** |
| **2 bài toán tiêu biểu** | • **Phân loại (Classification):** Lọc thư rác (Spam/Thường), chẩn đoán bệnh<br>• **Hồi quy (Regression):** Dự đoán giá nhà, nhiệt độ | • **Phân cụm (Clustering):** Gom nhóm khách hàng theo hành vi mua sắm<br>• Phát hiện bất thường |

## 💡 Ví dụ minh họa
- **Phân loại nhanh 2 bài toán thực tế:**
  - *Bài toán 1 (Học có giám sát):* Huấn luyện trên 10 000 email đã đánh nhãn `Spam` / `Bình thường` để lọc thư rác tự động.
  - *Bài toán 2 (Học không giám sát):* Gom 50 000 khách hàng chưa gắn nhãn thành 4 nhóm theo mức chi tiêu và khung giờ mua sắm (Phân cụm).

## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Cho rằng lọc thư rác là học không giám sát:** Sai! Tập email huấn luyện đã được gắn nhãn *Thư rác / Thư thường* → **Học có giám sát**.
- **⚠️ Cho rằng mô hình học máy dự đoán chính xác tuyệt đối 100%:** Sai! Mô hình học máy hoạt động theo xác suất và phụ thuộc chất lượng dữ liệu, luôn có sai số nhất định.

## ⚡ Ghi nhớ trong 30 giây
1. **Có nhãn** → Học có giám sát (Phân loại / Hồi quy); **Không nhãn** → Học không giám sát (Phân cụm).
2. **Bước 1** của mọi dự án Học máy luôn là **Thu thập và chuẩn bị dữ liệu**.$MD$
  WHERE slug = 'bai-1-cs-hoc-may-va-khoa-hoc-du-lieu';

  UPDATE public.lessons
  SET content_md = $MD$## 🎯 Mục tiêu bài học
- Hiểu mục tiêu, **3 nền tảng liên ngành** và quy trình của **Khoa học dữ liệu (Data Science)**.
- Thuộc **5 đặc trưng 5V của Dữ liệu lớn (Big Data)** và vai trò của **máy tính, GPU/TPU, Điện toán đám mây**.

## 🗺️ Sơ đồ Khoa học dữ liệu & 5V của Big Data
```text
        [Toán & Thống kê]  +  [Khoa học máy tính]  +  [Tri thức lĩnh vực]
                                       │
                                       ▼
                     ┌───────────────────────────────────┐
                     │    KHOA HỌC DỮ LIỆU (DATA SCIENCE) │
                     │  Biến dữ liệu thô → Tri thức hữu ích│
                     └───────────────────────────────────┘
```

| 5V của Dữ liệu lớn (Big Data) | Ý nghĩa ngắn gọn |
| :--- | :--- |
| **1. Volume (Khối lượng)** | Lượng dữ liệu khổng lồ (Terabyte, Petabyte...) |
| **2. Velocity (Tốc độ)** | Dữ liệu sinh ra và cần xử lí cực nhanh theo thời gian thực |
| **3. Variety (Đa dạng)** | Đủ định dạng: bảng (có cấu trúc), JSON (bán cấu trúc), ảnh/video/văn bản (phi cấu trúc) |
| **4. Veracity (Độ xác thực)** | Mức độ tin cậy, chính xác, không nhiễu của dữ liệu |
| **5. Value (Giá trị)** | Tri thức và lợi ích thực tế khai thác được từ dữ liệu |

## 💡 Vai trò đột phá của Máy tính trong Khoa học dữ liệu
- **GPU / TPU:** Xử lí **song song** hàng nghìn phép toán ma trận cùng lúc → rút ngắn thời gian phân tích & huấn luyện mô hình.
- **Điện toán đám mây (Cloud):** Lưu trữ và tính toán phân tán linh hoạt trên nhiều máy chủ.
- **Công cụ tiêu biểu:** Python (Pandas, Scikit-learn), Excel (**PivotTable**), SAS, SPSS, Power BI.

## 💡 Ví dụ minh họa
- **Ví dụ thực tế ứng dụng Khoa học dữ liệu:** Sàn thương mại điện tử thu thập hàng triệu lượt xem và giỏ hàng mỗi giờ (**Volume + Velocity**), gồm cả bảng đơn hàng, ảnh sản phẩm và bình luận văn bản (**Variety**), chạy phân tích trên **điện toán đám mây + GPU** để tự động gợi ý đúng món hàng khách đang tìm (**Value**).

## ⚡ Ghi nhớ trong 30 giây
1. **Khoa học dữ liệu** = Toán/Thống kê + Khoa học máy tính + Tri thức chuyên ngành → **Hỗ trợ con người ra quyết định** (không thay thế con người).
2. **Trực quan hóa dữ liệu** = biểu diễn dữ liệu bằng biểu đồ, đồ thị để thấy ngay quy luật.
3. **5V:** Volume – Velocity – Variety – Veracity – Value.$MD$
  WHERE slug = 'bai-2-cs-khoa-hoc-du-lieu';

  UPDATE public.lessons
  SET content_md = $MD$## 🎯 Mục tiêu bài học
- Giải thích được **kĩ thuật mô phỏng** và 4 lợi ích cốt lõi khi giải quyết vấn đề thực tế.
- Nêu đúng tên và lĩnh vực ứng dụng của các **phần mềm mô phỏng** quen thuộc.

## 🗺️ Khối 1: Khi nào cần dùng Kĩ thuật mô phỏng?
```text
  Vấn đề thực tế:  Nguy hiểm (phẫu thuật, bay) │ Tốn kém (thử va chạm xe) │ Quá chậm/nhanh (thiên văn, phản ứng)
                                               ▼
  MÔ PHỎNG SỐ:     ✅ An toàn tuyệt đối  ·  ✅ Tiết kiệm chi phí  ·  ✅ Lặp lại vô hạn  ·  ✅ Tùy chỉnh tham số ngay
```

## 📊 Khối 2: Bảng phần mềm mô phỏng tiêu biểu
| Phần mềm / Hệ thống mô phỏng | Lĩnh vực ứng dụng | Lợi ích cụ thể |
| :--- | :--- | :--- |
| **PhET Interactive Simulations** | Giáo dục (Vật lí, Hóa, Sinh, Toán) | Thí nghiệm mạch điện, phản ứng hóa học, quang học an toàn ngay trên trình duyệt |
| **Cisco Packet Tracer** | Mạng máy tính | Thiết kế, cấu hình Router/Switch, quan sát đường đi gói tin không cần mua thiết bị thật |
| **Flight Simulator** | Hàng không | Đào tạo phi công xử lí thời tiết xấu, sự cố động cơ an toàn |
| **Mô phỏng va chạm / Y khoa / Thời tiết** | Công nghiệp, Y tế, Khí tượng | Kiểm tra độ an toàn ô tô, tập phẫu thuật, dự báo đường đi bão |

## 💡 Ví dụ minh họa
- **Ví dụ trong học tập THPT:**
  - Học Vật lí về mạch điện xoay chiều mà sợ chập cháy dụng cụ → Mở **PhET**, lắp bóng đèn, điện trở, pin ảo và tăng giảm hiệu điện thế ngay trên màn hình.
  - Học Tin học về mạng LAN 10 máy + 1 Router → Mở **Cisco Packet Tracer**, kéo thả thiết bị, gán IP `192.168.1.x` và gửi gói tin `ping` kiểm tra thông mạng.

## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Cho rằng mô phỏng luôn thay thế hoàn toàn thực nghiệm thật 100%:** Mô phỏng dựa trên mô hình toán học gần đúng — giúp tối ưu và giảm rủi ro trước khi kiểm chứng ngoài thực tế.

## ⚡ Ghi nhớ trong 30 giây
1. **4 lợi ích vàng của mô phỏng:** An toàn – Tiết kiệm – Lặp lại dễ dàng – Quan sát hiện tượng không thể thấy bằng mắt thường.
2. **PhET** = Thí nghiệm khoa học · **Cisco Packet Tracer** = Mạng máy tính.$MD$
  WHERE slug = 'bai-3-cs-ki-thuat-mo-phong';

  UPDATE public.lessons
  SET content_md = $MD$## 🎯 Mục tiêu bài học
- Phân biệt rõ **Bảng (Quan hệ)**, **Hàng (Bản ghi / Bộ)**, **Cột (Trường / Thuộc tính)**.
- Xác định đúng **Khóa chính (Primary Key)**, **Khóa ngoài (Foreign Key)** và **Toàn vẹn tham chiếu**.

## 🗺️ Infographic Sơ đồ quan hệ ERD (1 : N) & Luồng xử lí SQL
![Infographic Sơ đồ quan hệ khóa chính – khóa ngoài và thứ tự thực thi câu lệnh SQL](/infographics/infographic-sql-erd-vi.svg)

## 📊 Bảng thuật ngữ CSDL quan hệ hay hỏi trong đề thi
| Thuật ngữ | Tên gọi khác | Đặc điểm cốt lõi |
| :--- | :--- | :--- |
| **Bảng (Table)** | Quan hệ (Relation) | Lưu dữ liệu về 1 loại đối tượng (vd: `HOCSINH`, `DIEM`) |
| **Hàng (Row)** | **Bản ghi (Record) / Bộ** | Thông tin đầy đủ của **1 cá thể** (1 học sinh) |
| **Cột (Column)** | **Trường (Field) / Thuộc tính** | Lưu 1 đặc trưng cùng kiểu dữ liệu (vd: `HoTen`, `NgaySinh`) |
| **Khóa chính (PK)** | Primary Key | **Duy nhất** (không trùng) và **khác rỗng (`NOT NULL`)** — nhận diện duy nhất mỗi bản ghi |
| **Khóa ngoài (FK)** | Foreign Key | Cột ở bảng con **tham chiếu tới Khóa chính** của bảng cha để tạo liên kết |


## 🛠️ Thực hành 3 bộ CSDL mẫu trước khi làm trắc nghiệm

### 📘 Ví dụ CSDL 1: Quản lí Thư viện trường học
Gồm 3 bảng liên kết theo quan hệ **1 : N**:
- `SACH(MaSach [PK], TenSach, TheLoai, DonGia)`
- `BANDOC(MaBD [PK], HoTen, Lop)`
- `MUONSACH(MaPhieu [PK], MaBD [FK], MaSach [FK], NgayMuon, DaTra)`

| MaSach (PK) | TenSach | TheLoai | DonGia |
| :--- | :--- | :--- | :---: |
| `S01` | Tin học 12 – KNTT | Giáo khoa | 28000 |
| `S02` | Lập trình Python cơ bản | Tham khảo | 65000 |
| `S03` | Cơ sở dữ liệu SQL | Tham khảo | 72000 |

- **Nhận diện khóa & toàn vẹn tham chiếu:**
  - `SACH.MaSach`, `BANDOC.MaBD`, `MUONSACH.MaPhieu` là **Khóa chính (PK)** — duy nhất, không `NULL`.
  - `MUONSACH.MaBD` và `MUONSACH.MaSach` là **Khóa ngoài (FK)** — chỉ được nhập mã đã tồn tại ở 2 bảng cha (nhập `MaSach = 'S99'` sẽ bị hệ QTCSDL **từ chối**).

### 📗 Ví dụ CSDL 2: Quản lí Điểm thi Tin học THPT
- `LOP(MaLop [PK], TenLop, GVCN)`
- `HOCSINH(MaHS [PK], HoTen, NgaySinh, MaLop [FK])`
- `DIEM(MaHS [PK, FK], MaMon [PK], DiemTX, DiemGK, DiemCK)`
- **Điểm cần chú ý (Khóa chính ghép):** Một học sinh có nhiều môn học nên bảng `DIEM` dùng **khóa chính ghép `(MaHS, MaMon)`** — cặp giá trị này không được trùng nhau!

### 📙 Ví dụ CSDL 3: Quản lí Cửa hàng bán lẻ trực tuyến
- `KHACHHANG(MaKH [PK], TenKH, SDT, DiaChi)`
- `SANPHAM(MaSP [PK], TenSP, GiaBan, TonKho)`
- `HOADON(MaHD [PK], MaKH [FK], NgayLap)`
- `CHITIET_HD(MaHD [PK, FK], MaSP [PK, FK], SoLuong)`
- **Giải thích thiết kế:** Vì 1 hóa đơn mua được nhiều sản phẩm và 1 sản phẩm xuất hiện trong nhiều hóa đơn (**quan hệ N : N**), ta tách thành bảng trung gian `CHITIET_HD` chứa 2 khóa ngoài `MaHD` và `MaSP`.
## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Nhầm Hàng là Thuộc tính:** Sai! **Hàng = Bản ghi (Bộ)**; **Cột = Trường (Thuộc tính)**.
- **⚠️ Chọn `HoTen` làm khóa chính:** Sai! Hai học sinh có thể trùng tên → phải chọn mã định danh duy nhất như `MaHS` hoặc `CCCD`.
- **⚠️ Toàn vẹn tham chiếu:** Không được nhập giá trị khóa ngoài ở bảng con nếu giá trị đó **chưa tồn tại** ở khóa chính bảng cha.

## ⚡ Ghi nhớ trong 30 giây
1. **Hàng = Bản ghi** · **Cột = Trường/Thuộc tính**.
2. **Khóa chính (PK)** = Không trùng + Không `NULL` · **Khóa ngoài (FK)** = Cầu nối liên kết giữa 2 bảng.
3. Mỗi bảng có **tối đa 1 khóa chính** (có thể gồm 1 hoặc nhiều cột ghép lại — khóa ghép), nhưng có thể có **nhiều khóa ngoài**.$MD$
  WHERE slug = 'bai-1-csdl-quan-he-khoa-va-sql-co-ban';

  UPDATE public.lessons
  SET content_md = $MD$## 🎯 Mục tiêu bài học
- Viết và đọc hiểu câu lệnh `SELECT ... FROM ... INNER JOIN ... WHERE ... ORDER BY`.
- Nắm đúng **thứ tự thực thi logic** của truy vấn SQL và điều kiện kết nối bảng qua khóa.

## 🗺️ Sơ đồ thứ tự thực thi SQL
```text
  CÚ PHÁP VIẾT:     SELECT  ──►  FROM / JOIN  ──►  WHERE  ──►  ORDER BY
  THỨ TỰ MÁY CHẠY:  [1] FROM & JOIN (ghép bảng) → [2] WHERE (lọc dòng) → [3] SELECT (chọn cột) → [4] ORDER BY (sắp xếp)
```

## 💻 Mã nguồn SQL chuẩn hay xuất hiện trong đề THPT
```sql
-- Lấy Họ tên, Lớp và Điểm Tin >= 8.0, sắp xếp điểm giảm dần
SELECT hs.HoTen, hs.Lop, d.Diem
FROM HOCSINH AS hs
INNER JOIN DIEM AS d ON hs.MaHS = d.MaHS   -- Nối bảng qua Khóa chính = Khóa ngoài
WHERE d.Diem >= 8.0 AND hs.Lop = '12A1'    -- Lọc điều kiện (chuỗi đặt trong nháy đơn '...')
ORDER BY d.Diem DESC;                      -- ASC: tăng dần (mặc định) | DESC: giảm dần
```

## 📊 Bảng tra nhanh các từ khóa SQL cốt lõi
| Từ khóa | Tác dụng | Lưu ý hay bị gài bẫy |
| :--- | :--- | :--- |
| `SELECT DISTINCT` | Loại bỏ các dòng kết quả trùng lặp | `SELECT *` lấy tất cả các cột |
| `INNER JOIN ... ON` | Ghép 2 bảng dựa trên cặp khóa khớp nhau | **Bắt buộc có `ON`** (thiếu `ON` là sai cú pháp/tích Đề-các) |
| `WHERE` | Lọc từng bản ghi thỏa điều kiện | Dùng `=`, `<>`, `AND`, `OR`, `BETWEEN`, `LIKE 'Ng%'` |
| `ORDER BY` | Sắp xếp kết quả trả về | `ASC` = tăng dần (mặc định) · `DESC` = giảm dần |


## 🛠️ Thực hành 3 bộ CSDL với đầy đủ các dạng câu lệnh SQL

### 📘 Bộ thực hành 1: CSDL Thư viện (`SACH`, `BANDOC`, `MUONSACH`)
```sql
-- Dạng 1: Chọn cột + Lọc điều kiện kết hợp (WHERE ... AND ... BETWEEN)
SELECT TenSach, DonGia
FROM SACH
WHERE TheLoai = 'Tham khảo' AND DonGia BETWEEN 50000 AND 100000
ORDER BY DonGia DESC;

-- Dạng 2: Tìm kiếm gần đúng với LIKE ('%' đại diện chuỗi bất kì)
SELECT MaBD, HoTen, Lop
FROM BANDOC
WHERE HoTen LIKE 'Nguyễn%' AND Lop = '12A1';

-- Dạng 3: Loại bỏ giá trị trùng lặp (DISTINCT)
SELECT DISTINCT TheLoai FROM SACH;

-- Dạng 4: Ghép 3 bảng (INNER JOIN) lấy tên bạn đọc, tên sách chưa trả
SELECT bd.HoTen, s.TenSach, ms.NgayMuon
FROM MUONSACH AS ms
INNER JOIN BANDOC AS bd ON ms.MaBD = bd.MaBD
INNER JOIN SACH   AS s  ON ms.MaSach = s.MaSach
WHERE ms.DaTra = FALSE
ORDER BY ms.NgayMuon ASC;
```

### 📗 Bộ thực hành 2: CSDL Điểm thi (`LOP`, `HOCSINH`, `DIEM`)
```sql
-- Dạng 5: Lọc điểm giỏi >= 8.0 và nối bảng HOCSINH – LOP – DIEM
SELECT hs.HoTen, l.TenLop, l.GVCN, d.DiemCK
FROM HOCSINH AS hs
INNER JOIN LOP  AS l ON hs.MaLop = l.MaLop
INNER JOIN DIEM AS d ON hs.MaHS = d.MaHS
WHERE d.MaMon = 'TIN12' AND d.DiemCK >= 8.0
ORDER BY d.DiemCK DESC, hs.HoTen ASC;

-- Dạng 6: Lọc theo tập hợp (IN) và phủ định (<> / NOT)
SELECT HoTen, MaLop
FROM HOCSINH
WHERE MaLop IN ('12A1', '12A2', '12A3');
```
**Kết quả mẫu truy vấn Dạng 5:**
| HoTen | TenLop | GVCN | DiemCK |
| :--- | :--- | :--- | :---: |
| Trần Gia Huy | 12A1 | Cô Nguyễn Lan | 9.5 |
| Lê Minh An | 12A2 | Thầy Phạm Hùng | 8.75 |

### 📙 Bộ thực hành 3: CSDL Bán hàng (`KHACHHANG`, `SANPHAM`, `HOADON`, `CHITIET_HD`)
```sql
-- Dạng 7: Tính cột thành tiền ngay trong SELECT từ 3 bảng
SELECT hd.MaHD, kh.TenKH, sp.TenSP, ct.SoLuong, (ct.SoLuong * sp.GiaBan) AS ThanhTien
FROM HOADON AS hd
INNER JOIN KHACHHANG  AS kh ON hd.MaKH = kh.MaKH
INNER JOIN CHITIET_HD AS ct ON hd.MaHD = ct.MaHD
INNER JOIN SANPHAM    AS sp ON ct.MaSP = sp.MaSP
WHERE hd.NgayLap >= '2025-05-01'
ORDER BY ThanhTien DESC;
```
## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ `INNER JOIN` thiếu điều kiện `ON`:** Rất hay gặp trong câu Đúng/Sai! Ví dụ `FROM hocsinh INNER JOIN diem WHERE ...` thiếu `ON hocsinh.MaHS = diem.MaHS` là **SAI**.
- **⚠️ Muốn lấy dữ liệu từ 3 bảng liên kết dây chuyền** (vd `HOCSINH` → `LOP` → `GIAOVIEN`) thì phải **`JOIN` qua bảng trung gian `LOP`** chứ không nối thẳng `HOCSINH` với `GIAOVIEN` khi không có khóa chung.

## ⚡ Ghi nhớ trong 30 giây
1. Ghép bảng luôn viết: `FROM BangA INNER JOIN BangB ON BangA.Khoa = BangB.Khoa`.
2. Chuỗi văn bản trong SQL đặt trong **nháy đơn `'12A1'`**; kí tự đại diện `%` dùng với **`LIKE`**.
3. **`ASC`** = Tăng dần · **`DESC`** = Giảm dần.$MD$
  WHERE slug = 'bai-2-ngon-ngu-truy-van-sql-co-ban';

  UPDATE public.lessons
  SET content_md = $MD$## 🎯 Mục tiêu bài học
- Phân loại đúng 3 nhóm ngôn ngữ của SQL: **DDL, DML, DCL**.
- Phân biệt rõ kiến trúc **CSDL tập trung** và **CSDL phân tán**.
- Nêu được các biện pháp cốt lõi **bảo mật và sao lưu** hệ CSDL.

## 📊 Khối 1: 3 nhóm lệnh của ngôn ngữ SQL
| Nhóm lệnh | Tên đầy đủ | Lệnh tiêu biểu | Tác dụng |
| :--- | :--- | :--- | :--- |
| **DDL** *(Định nghĩa)* | Data Definition Language | `CREATE`, `ALTER`, `DROP` | Tạo mới, sửa cấu trúc, xóa **bảng / CSDL** |
| **DML** *(Thao tác)* | Data Manipulation Language | `SELECT`, `INSERT`, `UPDATE`, `DELETE` | Truy vấn, thêm, sửa, xóa **dữ liệu (bản ghi)** |
| **DCL** *(Kiểm soát)* | Data Control Language | `GRANT`, `REVOKE` | Cấp quyền và thu hồi quyền truy cập |

## 📊 Khối 2: Kiến trúc Tập trung vs Phân tán
| Tiêu chí | CSDL Tập trung (Centralized) | CSDL Phân tán (Distributed) |
| :--- | :--- | :--- |
| **Nơi lưu trữ** | Toàn bộ dữ liệu nằm trên **1 máy tính / 1 máy chủ** duy nhất | Dữ liệu chia nhỏ/nhân bản trên **nhiều trạm** nối mạng |
| **Ưu điểm** | Dễ quản trị, dễ đảm bảo nhất quán | Tốc độ truy cập địa phương nhanh, **chịu lỗi cao**, dễ mở rộng |
| **Ví dụ** | CSDL quản lí điểm tại 1 trường THPT | Hệ thống ngân hàng đa chi nhánh, thương mại điện tử toàn quốc |

## 🔒 Khối 3: 4 biện pháp bảo mật CSDL bắt buộc nhớ
1. **Xác thực người dùng:** Tên đăng nhập, mật khẩu mạnh, xác thực đa yếu tố.
2. **Phân quyền theo vai trò (Đặc quyền tối thiểu):** Học sinh chỉ xem điểm của mình; chỉ giáo viên/quản trị mới được nhập/sửa.
3. **Mã hóa dữ liệu & Ghi nhật kí (Log):** Bảo vệ mật khẩu, lưu vết truy cập để kiểm tra khi có sự cố.
4. **Sao lưu định kì (Backup):** Phục hồi dữ liệu khi hỏng ổ cứng hoặc bị mã độc tấn công.


## 🛠️ Thực hành phân loại & viết đủ 3 nhóm lệnh DDL – DML – DCL

### 📘 Ví dụ 1 (DDL — Tạo & sửa cấu trúc bảng CSDL Trường học)
```sql
-- Tạo bảng LOP có ràng buộc khóa chính & kiểm tra sĩ số
CREATE TABLE LOP (
  MaLop  VARCHAR(10) PRIMARY KEY,
  TenLop VARCHAR(30) NOT NULL,
  SiSo   INT CHECK (SiSo > 0)
);
-- Bổ sung thêm cột Phòng học vào bảng đã có
ALTER TABLE LOP ADD COLUMN PhongHoc VARCHAR(15);
```

### 📗 Ví dụ 2 (DML — Thêm, cập nhật, xóa dữ liệu có điều kiện)
```sql
-- Thêm mới 2 bản ghi
INSERT INTO LOP (MaLop, TenLop, SiSo) VALUES ('12A1', 'Lớp 12A1', 42), ('12A2', 'Lớp 12A2', 40);
-- Cập nhật sĩ số lớp 12A1 (LUÔN CÓ WHERE!)
UPDATE LOP SET SiSo = 43 WHERE MaLop = '12A1';
-- Xóa lớp không còn tồn tại
DELETE FROM LOP WHERE MaLop = '12A9';
```

### 📙 Ví dụ 3 (DCL — Phân quyền bảo mật theo vai trò)
```sql
-- Chỉ cho học sinh xem bảng điểm, KHÔNG cho sửa hay xóa
GRANT SELECT ON DIEM TO role_hocsinh;
-- Cho giáo viên xem, thêm và sửa điểm
GRANT SELECT, INSERT, UPDATE ON DIEM TO role_giaovien;
-- Thu hồi quyền xóa nếu cấp nhầm
REVOKE DELETE ON DIEM FROM role_giaovien;
```
## ⚡ Ghi nhớ trong 30 giây
1. **DDL** (`CREATE/ALTER/DROP`) = Cấu trúc · **DML** (`SELECT/INSERT/UPDATE/DELETE`) = Dữ liệu · **DCL** (`GRANT/REVOKE`) = Phân quyền.
2. Lưu trên 1 máy = **Tập trung** · Lưu trên nhiều máy nối mạng = **Phân tán**.$MD$
  WHERE slug = 'bai-2-he-qtcsdl-kien-truc-va-bao-mat-csdl';

  UPDATE public.lessons
  SET content_md = $MD$## 🎯 Mục tiêu bài học
- Tạo được bảng, chọn đúng **kiểu dữ liệu**, chỉ định **khóa chính (`PRIMARY KEY`)** và **khóa ngoài (`FOREIGN KEY`)**.
- Thực hiện chính xác thao tác **thêm (`INSERT`), sửa (`UPDATE`), xóa (`DELETE`)** và đảm bảo toàn vẹn tham chiếu.

## 🗺️ Sơ đồ quy trình tạo lập CSDL quản lí thực tế
```text
  [1. Tạo CSDL] ─► [2. Tạo bảng cha trước] ─► [3. Tạo bảng con + FK] ─► [4. Nhập/Cập nhật dữ liệu]
  CREATE DATABASE  SACH(MaSach PK, ...)       MUONSACH(MaPhieu PK,      INSERT bảng cha trước,
                   BANDOC(MaBD PK, ...)         MaSach FK, MaBD FK)     rồi mới INSERT bảng con!
```

## 💻 Mã nguồn SQL tạo bảng & cập nhật mẫu
```sql
CREATE TABLE SACH (
  MaSach  VARCHAR(10) PRIMARY KEY,
  TenSach VARCHAR(150) NOT NULL,
  DonGia  INT CHECK (DonGia >= 0)
);

CREATE TABLE MUONSACH (
  MaPhieu  INT AUTO_INCREMENT PRIMARY KEY,
  MaSach   VARCHAR(10) NOT NULL,
  NgayMuon DATE NOT NULL,
  FOREIGN KEY (MaSach) REFERENCES SACH(MaSach)
);

-- Cập nhật giá sách có mã 'S01' (LUÔN PHẢI CÓ WHERE!)
UPDATE SACH SET DonGia = 45000 WHERE MaSach = 'S01';
```


## 🛠️ Thực hành 3 kịch bản tạo lập & cập nhật CSDL (HeidiSQL / MySQL)

### 📘 Thực hành 1: Tạo CSDL Quản lí Thư viện (Tạo bảng cha trước, bảng con sau)
```sql
CREATE TABLE BANDOC (
  MaBD   VARCHAR(10) PRIMARY KEY,
  HoTen  VARCHAR(100) NOT NULL,
  SDT    VARCHAR(15)                 -- Dùng VARCHAR để KHÔNG mất số 0 ở đầu
);

CREATE TABLE SACH (
  MaSach  VARCHAR(10) PRIMARY KEY,
  TenSach VARCHAR(150) NOT NULL,
  DonGia  INT CHECK (DonGia >= 0)
);

CREATE TABLE MUONSACH (
  MaPhieu  INT AUTO_INCREMENT PRIMARY KEY,
  MaBD     VARCHAR(10) NOT NULL,
  MaSach   VARCHAR(10) NOT NULL,
  NgayMuon DATE NOT NULL,
  FOREIGN KEY (MaBD)   REFERENCES BANDOC(MaBD),
  FOREIGN KEY (MaSach) REFERENCES SACH(MaSach)
);
```

### 📗 Thực hành 2: Thêm dữ liệu đúng thứ tự & sửa lỗi ràng buộc khóa
```sql
-- Bước 1: Nhập bảng cha trước
INSERT INTO BANDOC VALUES ('BD01', 'Nguyễn Minh An', '0912345678');
INSERT INTO SACH   VALUES ('S01', 'Tin học 12', 28000);
-- Bước 2: Sau đó mới nhập bảng con MUONSACH
INSERT INTO MUONSACH (MaBD, MaSach, NgayMuon) VALUES ('BD01', 'S01', '2025-04-15');
-- ❌ Lệnh sau sẽ BÁO LỖI toàn vẹn tham chiếu vì 'S99' chưa có trong bảng SACH:
-- INSERT INTO MUONSACH (MaBD, MaSach, NgayMuon) VALUES ('BD01', 'S99', '2025-04-15');
```

### 📙 Thực hành 3: Cập nhật giá bán & xóa đơn hàng an toàn
```sql
-- Tăng giá 10% cho tất cả sách có giá dưới 50 000đ
UPDATE SACH SET DonGia = DonGia * 1.1 WHERE DonGia < 50000;
-- Xóa duy nhất phiếu mượn mã 15 (tuyệt đối không bỏ quên WHERE!)
DELETE FROM MUONSACH WHERE MaPhieu = 15;
```
## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Quên `WHERE` trong `UPDATE` / `DELETE`:** Sẽ sửa hoặc xóa **toàn bộ các dòng** trong bảng!
- **⚠️ Nhập sai kiểu dữ liệu:** Cột giá tiền, điểm số, số lượng phải dùng **kiểu số** (`INT`, `DECIMAL`) để tính tổng/so sánh; cột tên, số điện thoại (có số 0 đầu) dùng **kiểu xâu kí tự** (`VARCHAR`).

## ⚡ Ghi nhớ trong 30 giây
1. Luôn tạo và nhập dữ liệu **bảng cha (chứa PK)** trước, **bảng con (chứa FK)** sau.
2. `AUTO_INCREMENT` tự động tăng cho khóa chính số nguyên.
3. Không dùng kiểu số cho SĐT/CCCD vì dễ mất số `0` ở đầu.$MD$
  WHERE slug = 'bai-1-ict-thiet-ke-va-khai-thac-csdl-quan-li';

  UPDATE public.lessons
  SET content_md = $MD$## 🎯 Mục tiêu bài học
- Sử dụng thành thạo các hàm tổng hợp **`COUNT`, `SUM`, `AVG`, `MAX`, `MIN`** kết hợp **`GROUP BY`** và **`HAVING`**.
- Kết nối nhiều bảng (`INNER JOIN`) để kết xuất báo cáo thống kê thực tế.

## 🗺️ Infographic Thứ tự thực thi 6 bước của truy vấn tổng hợp
![Infographic Sơ đồ ERD và Thứ tự thực thi 6 bước của câu lệnh SQL](/infographics/infographic-sql-erd-vi.svg)

## 💻 Mã nguồn Truy vấn thống kê chuẩn
```sql
-- Thống kê số lượng sách đã mượn theo từng bạn đọc, chỉ lấy bạn mượn >= 3 quyển
SELECT bd.HoTen, COUNT(ms.MaPhieu) AS SoLuotMuon
FROM BANDOC AS bd
INNER JOIN MUONSACH AS ms ON bd.MaBD = ms.MaBD
WHERE ms.NgayMuon >= '2025-01-01'         -- Lọc từng phiếu mượn TRƯỚC khi gom nhóm
GROUP BY bd.MaBD, bd.HoTen                -- Gom nhóm theo từng bạn đọc
HAVING COUNT(ms.MaPhieu) >= 3             -- Lọc kết quả NHÓM SAU khi đếm
ORDER BY SoLuotMuon DESC;                 -- Sắp xếp giảm dần
```

## 📊 Bảng so sánh kinh điển: `WHERE` vs `HAVING`
| Tiêu chí | `WHERE` | `HAVING` |
| :--- | :--- | :--- |
| **Thời điểm chạy** | **Trước** `GROUP BY` | **Sau** `GROUP BY` |
| **Đối tượng lọc** | Lọc **từng bản ghi (dòng)** đơn lẻ | Lọc **từng nhóm** đã gom |
| **Dùng được `COUNT/SUM/AVG`?** | ❌ **KHÔNG** | ✅ **CÓ** |


## 🛠️ Thực hành 3 bài toán truy vấn thống kê SQL đầy đủ dạng

### 📘 Bài thực hành 1: Thống kê thư viện (`COUNT`, `GROUP BY`, `HAVING`)
```sql
-- Đếm số lượt mượn sách theo từng bạn đọc trong năm 2025, chỉ lấy bạn mượn >= 3 lượt
SELECT bd.MaBD, bd.HoTen, COUNT(ms.MaPhieu) AS SoLuotMuon
FROM BANDOC AS bd
INNER JOIN MUONSACH AS ms ON bd.MaBD = ms.MaBD
WHERE ms.NgayMuon >= '2025-01-01'
GROUP BY bd.MaBD, bd.HoTen
HAVING COUNT(ms.MaPhieu) >= 3
ORDER BY SoLuotMuon DESC;
```

### 📗 Bài thực hành 2: Thống kê điểm thi theo lớp (`AVG`, `MAX`, `MIN`)
```sql
-- Tính sĩ số, điểm TB, điểm cao nhất và thấp nhất môn Tin học của từng lớp
SELECT hs.Lop,
       COUNT(d.MaHS) AS SiSo,
       ROUND(AVG(d.DiemTin), 2) AS DiemTB,
       MAX(d.DiemTin) AS CaoNhat,
       MIN(d.DiemTin) AS ThapNhat
FROM HOCSINH AS hs
INNER JOIN DIEM AS d ON hs.MaHS = d.MaHS
GROUP BY hs.Lop
HAVING AVG(d.DiemTin) >= 7.5
ORDER BY DiemTB DESC;
```
**Kết quả mẫu:**
| Lop | SiSo | DiemTB | CaoNhat | ThapNhat |
| :--- | :---: | :---: | :---: | :---: |
| 12A1 | 42 | 8.65 | 10.0 | 6.75 |
| 12A2 | 40 | 8.10 | 9.5 | 6.25 |

### 📙 Bài thực hành 3: Thống kê doanh thu khách hàng (`SUM` trên tích 2 cột)
```sql
-- Tìm khách hàng có tổng tiền mua hàng > 5 000 000đ
SELECT kh.MaKH, kh.TenKH, SUM(ct.SoLuong * sp.GiaBan) AS TongChiTieu
FROM KHACHHANG AS kh
INNER JOIN HOADON     AS hd ON kh.MaKH = hd.MaKH
INNER JOIN CHITIET_HD AS ct ON hd.MaHD = ct.MaHD
INNER JOIN SANPHAM    AS sp ON ct.MaSP = sp.MaSP
GROUP BY kh.MaKH, kh.TenKH
HAVING SUM(ct.SoLuong * sp.GiaBan) > 5000000
ORDER BY TongChiTieu DESC;
```
## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Viết `WHERE SUM(ThanhTien) > 5000000`:** **SAI!** Mọi điều kiện chứa hàm tổng hợp (`COUNT`, `SUM`, `AVG`, `MAX`, `MIN`) bắt buộc phải đặt ở **`HAVING`**.

## ⚡ Ghi nhớ trong 30 giây
1. **5 hàm tổng hợp:** `COUNT` (đếm) · `SUM` (tổng) · `AVG` (trung bình) · `MAX` (lớn nhất) · `MIN` (nhỏ nhất).
2. **Thứ tự 6 bước:** `FROM/JOIN` → `WHERE` → `GROUP BY` → `HAVING` → `SELECT` → `ORDER BY`.$MD$
  WHERE slug = 'bai-2-ict-truy-van-thong-ke-khai-thac-csdl';

  UPDATE public.lessons
  SET content_md = $MD$## 🎯 Mục tiêu bài học
- Phân biệt điều kiện và cơ chế hoạt động của **Tìm kiếm tuần tự** và **Tìm kiếm nhị phân**.
- Xác định nhanh **độ phức tạp thời gian Big-O** của các thuật toán và đoạn chương trình cơ bản.

## 🗺️ Infographic Tìm kiếm nhị phân & Đồ thị Big-O
![Infographic Cơ chế chia đôi Tìm kiếm nhị phân O(log n) và Đồ thị tăng trưởng độ phức tạp Big-O](/infographics/infographic-algorithms-bigo-vi.svg)

## 💻 Mã nguồn Tìm kiếm nhị phân (Python)
```python
def binary_search(a, x):
    left, right = 0, len(a) - 1
    while left <= right:
        mid = (left + right) // 2      # Chọn phần tử chính giữa
        if a[mid] == x:
            return mid                 # Tìm thấy tại chỉ số mid
        elif a[mid] < x:
            left = mid + 1             # Loại bỏ nửa bên trái
        else:
            right = mid - 1            # Loại bỏ nửa bên phải
    return -1                          # Không tìm thấy
```

## 📊 Bảng so sánh & Quy tắc tính nhanh Big-O
| Thuật toán / Cấu trúc | Điều kiện đầu vào | Độ phức tạp xấu nhất |
| :--- | :--- | :---: |
| **Tìm kiếm tuần tự** | Mảng bất kì (không cần sắp xếp) | `O(n)` |
| **Tìm kiếm nhị phân** | **Bắt buộc mảng đã sắp xếp** | `O(log n)` |
| 1 vòng lặp chạy `n` lần | — | `O(n)` |
| 2 vòng lặp lồng nhau chạy `n` lần | — | `O(n²)` |

**Thứ tự tăng trưởng (nhanh → chậm):** `O(1) < O(log n) < O(n) < O(n log n) < O(n²) < O(2ⁿ)`.


## 🛠️ Thực hành chạy tay Tìm kiếm nhị phân & Đánh giá Big-O

### 📘 Bài thực hành 1: Chạy tay Tìm kiếm nhị phân trên `a = [2, 5, 8, 12, 16, 23, 38]`
| Trường hợp | Bước | `left` | `right` | `mid` | `a[mid]` | Kết luận bước |
| :--- | :---: | :---: | :---: | :---: | :---: | :--- |
| **Tìm `x = 23`** | 1 | 0 | 6 | 3 | 12 | `12 < 23` → dời `left = 4` |
| | 2 | 4 | 6 | 5 | **23** | **Tìm thấy tại chỉ số `5`** (2 bước) |
| **Tìm `x = 10`** | 1 | 0 | 6 | 3 | 12 | `12 > 10` → dời `right = 2` |
| | 2 | 0 | 2 | 1 | 5 | `5 < 10` → dời `left = 2` |
| | 3 | 2 | 2 | 2 | 8 | `8 < 10` → `left = 3 > right` → **Không thấy (-1)** |

### 📗 Bài thực hành 2: Xác định nhanh độ phức tạp Big-O của 3 đoạn mã
```python
# Đoạn 1: 2 vòng lặp NỐI TIẾP → O(n) + O(n) = O(n)
for i in range(n): print(i)
for j in range(n): print(j)

# Đoạn 2: 2 vòng lặp LỒNG NHAU → O(n) * O(n) = O(n²)
for i in range(n):
    for j in range(n):
        tong += 1

# Đoạn 3: Chia đôi biến k sau mỗi bước → O(log n)
k = n
while k > 1:
    k //= 2
```
## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Quên điều kiện mảng đã sắp xếp:** Tìm kiếm nhị phân cho kết quả **sai** nếu mảng đầu vào chưa có thứ tự.
- **⚠️ Nhầm quy tắc cộng và nhân Big-O:** Hai vòng lặp **nối tiếp** nhau → `O(n) + O(n) = O(n)`; hai vòng lặp **lồng** nhau → `O(n) × O(n) = O(n²)`.

## ⚡ Ghi nhớ trong 30 giây
1. Tìm kiếm nhị phân: **Mảng đã sắp xếp** + chia đôi liên tục → **`O(log n)`**.
2. Nối tiếp lấy **max**, lồng nhau lấy **tích**, bỏ **hằng số nhân**.$MD$
  WHERE slug = 'bai-1-cs-tim-kiem-nhi-phan-sap-xep-do-phuc-tap';

  UPDATE public.lessons
  SET content_md = $MD$## 🎯 Mục tiêu bài học
- Mô phỏng được từng bước chạy của **Sắp xếp chọn (Selection)**, **Sắp xếp chèn (Insertion)** và **Sắp xếp nổi bọt (Bubble)**.
- Viết và lần vết được một **hàm đệ quy** có điều kiện dừng.

## 📊 Bảng so sánh 3 thuật toán Sắp xếp cơ bản
| Thuật toán | Ý tưởng cốt lõi (1 dòng dễ nhớ) | Tốt nhất | Xấu nhất |
| :--- | :--- | :---: | :---: |
| **Sắp xếp Chọn (Selection)** | Mỗi bước tìm phần tử **nhỏ nhất** đoạn chưa xếp, đổi chỗ lên đầu | `O(n²)` | `O(n²)` |
| **Sắp xếp Chèn (Insertion)** | Lấy `a[i]` **chèn vào đúng vị trí** trong dãy con `a[0..i-1]` đã xếp | **`O(n)`** *(đã tăng dần)* | `O(n²)` *(giảm dần)* |
| **Sắp xếp Nổi bọt (Bubble)** | So sánh **cặp kề nhau** `a[j]` và `a[j+1]`, sai thứ tự thì hoán đổi để số lớn "nổi" về cuối | `O(n)` *(có cờ dừng)* | `O(n²)` |

## 💻 Mã nguồn mẫu: Sắp xếp Chèn & Đệ quy
```python
# 1. Sắp xếp Chèn (Insertion Sort) tăng dần
def insertion_sort(a):
    for i in range(1, len(a)):
        x = a[i]
        j = i - 1
        while j >= 0 and a[j] > x:     # Dịch các phần tử > x sang phải
            a[j + 1] = a[j]
            j -= 1
        a[j + 1] = x                   # Chèn x vào đúng vị trí

# 2. Hàm Đệ quy tính giai thừa n!
def giaithua(n):
    if n <= 1:                         # (1) Điều kiện dừng (Base case) — BẮT BUỘC
        return 1
    return n * giaithua(n - 1)         # (2) Lời gọi đệ quy thu nhỏ bài toán
```


## 🛠️ Thực hành chạy tay 3 thuật toán Sắp xếp & 2 hàm Đệ quy

### 📘 Bài thực hành 1: So sánh trạng thái mảng `a = [5, 2, 8, 1, 4]` sau từng bước tăng dần
| Thuật toán | Sau bước 1 | Sau bước 2 | Nhận xét nhanh để khoanh trắc nghiệm |
| :--- | :--- | :--- | :--- |
| **Selection Sort (Chọn)** | `[1, 2, 8, 5, 4]` | `[1, 2, 8, 5, 4]` | 2 phần tử nhỏ nhất (`1, 2`) cố định ở **đầu mảng** |
| **Insertion Sort (Chèn)** | `[2, 5, 8, 1, 4]` | `[2, 5, 8, 1, 4]` | Đoạn đầu `a[0..2]` tăng dần tương đối với nhau |
| **Bubble Sort (Nổi bọt)** | `[2, 5, 1, 4, 8]` | `[2, 1, 4, 5, 8]` | 2 phần tử lớn nhất (`5, 8`) nổi về **cuối mảng** |

### 📗 Bài thực hành 2: Lần vết 2 hàm Đệ quy kinh điển
```python
# 1. Tính tổng S(n) = 1 + 2 + ... + n
def tong(n):
    if n == 1: return 1          # Điều kiện dừng
    return n + tong(n - 1)
# tong(4) = 4 + tong(3) = 4 + 3 + 2 + 1 = 10

# 2. Số Fibonacci: F(0)=0, F(1)=1, F(n)=F(n-1)+F(n-2)
def fib(n):
    if n <= 1: return n
    return fib(n - 1) + fib(n - 2)
# fib(5) = 5 (dãy: 0, 1, 1, 2, 3, 5)
```
## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Hàm đệ quy thiếu điều kiện dừng:** Gây lặp vô hạn dẫn tới lỗi tràn ngăn xếp (`RecursionError`).
- **⚠️ Nhầm kết quả sau `k` bước:**
  - **Selection Sort** sau `k` bước → `k` phần tử **nhỏ nhất toàn mảng** ở đầu mảng.
  - **Bubble Sort** sau `k` bước → `k` phần tử **lớn nhất toàn mảng** ở cuối mảng.
  - **Insertion Sort** sau `k` bước → đoạn đầu `a[0..k]` được sắp xếp tương đối với nhau.

## ⚡ Ghi nhớ trong 30 giây
1. **Chọn** = tìm min đưa lên đầu · **Chèn** = chèn vào dãy đã xếp · **Nổi bọt** = đổi chỗ cặp kề nhau.
2. **Insertion Sort** chạy nhanh nhất `O(n)` khi mảng **đã tăng dần** và chậm nhất `O(n²)` khi mảng **giảm dần**.
3. Đệ quy luôn gồm 2 phần: **Điều kiện dừng** + **Bước gọi lại chính nó tiến về điểm dừng**.$MD$
  WHERE slug = 'bai-2-cs-cac-thuat-toan-sap-xep-va-de-quy';

  UPDATE public.lessons
  SET content_md = $MD$## 🎯 Mục tiêu bài học
- Nắm kĩ thuật **Thiết kế từ trên xuống (Làm mịn dần)** và lợi ích của **Thiết kế mô-đun / Thư viện chương trình**.
- Phân biệt **Mảng 2 chiều**, **Danh sách liên kết**, **Ngăn xếp (Stack – LIFO)** và **Hàng đợi (Queue – FIFO)**.
- Biết vai trò và cách thiết kế **bộ dữ liệu kiểm thử (Test-suite)**.

## 📊 Khối 1: Bảng so sánh 4 Cấu trúc dữ liệu cốt lõi
| Cấu trúc dữ liệu | Nguyên tắc / Cách tổ chức | Truy cập `i` | Thêm / Xóa |
| :--- | :--- | :---: | :---: |
| **Mảng 1 chiều & 2 chiều** | Các ô nhớ liên tiếp, truy cập trực tiếp `a[i]` hoặc `a[hang][cot]` | **`O(1)`** | Chậm `O(n)` ở giữa |
| **Danh sách liên kết** | Mỗi nút chứa `(dữ liệu + con trỏ trỏ nút kế tiếp)` | Chậm `O(n)` | **Nhanh `O(1)`** tại con trỏ |
| **Ngăn xếp (Stack)** | **LIFO** — Vào sau, ra trước (giống chồng đĩa / nút Undo) | Đỉnh `O(1)` | Đỉnh `O(1)` |
| **Hàng đợi (Queue)** | **FIFO** — Vào trước, ra trước (giống hàng đợi in ấn) | Đầu `O(1)` | Đầu/Cuối `O(1)` |

## 💻 Khối 2: Mảng 2 chiều Python & Nguyên tắc Kiểm thử
```python
# Mảng 2 chiều (2 hàng × 3 cột)
a = [
    [1, 4, 7],   # hàng 0
    [2, 5, 8],   # hàng 1
]
print(a[1][2])   # In ra 8 (hàng 1, cột 2)
```

- **Làm mịn dần (Top-down):** Phân rã bài toán lớn thành các mô-đun con độc lập → nhiều người làm song song, dễ bảo trì & tái sử dụng.
- **Kiểm thử (Testing):** Giúp **phát hiện lỗi và tăng độ tin cậy**, nhưng **KHÔNG chứng minh tuyệt đối** chương trình đúng với mọi dữ liệu. Bộ test tốt phải phủ **trường hợp biên** (mảng rỗng `[]`, đầu mảng, cuối mảng, không tìm thấy).


## 🛠️ Thực hành Mảng 2 chiều, Stack/Queue và Thiết kế Test-case

### 📘 Bài thực hành 1: Duyệt Mảng 2 chiều tính tổng từng hàng & đường chéo chính
```python
a = [
    [1, 4, 7],
    [2, 5, 8],
    [3, 6, 9],
]
tong_cheo = sum(a[i][i] for i in range(len(a)))   # 1 + 5 + 9 = 15
tong_hang_1 = sum(a[1])                           # 2 + 5 + 8 = 15
print("Đường chéo:", tong_cheo, "| Hàng 1:", tong_hang_1)
```

### 📗 Bài thực hành 2: Mô phỏng Ngăn xếp (Stack – LIFO) vs Hàng đợi (Queue – FIFO)
```python
# Ngăn xếp (LIFO — vào sau ra trước)
stack = []
stack.append(10); stack.append(20); stack.append(30)
print(stack.pop())     # Lấy ra 30 (phần tử vào sau cùng)

# Hàng đợi (FIFO — vào trước ra trước)
queue = []
queue.append(10); queue.append(20); queue.append(30)
print(queue.pop(0))    # Lấy ra 10 (phần tử vào đầu tiên)
```

### 📙 Bài thực hành 3: Thiết kế bộ Test-case phủ biên cho hàm `binary_search(a, x)`
- `TC1: a = [], x = 5` *(mảng rỗng)* → `-1`
- `TC2: a = [2, 5, 9], x = 2` *(đầu mảng)* → `0`
- `TC3: a = [2, 5, 9], x = 9` *(cuối mảng)* → `2`
- `TC4: a = [2, 5, 9], x = 7` *(không có trong mảng)* → `-1`
## ⚡ Ghi nhớ trong 30 giây
1. **Stack = LIFO** (Vào sau ra trước) · **Queue = FIFO** (Vào trước ra trước).
2. **Mảng** truy cập `O(1)`; **Danh sách liên kết** truy cập `O(n)` nhưng chèn/xóa linh hoạt.
3. **Kiểm thử** chỉ phát hiện lỗi — **không chứng minh tính đúng tuyệt đối**.$MD$
  WHERE slug = 'bai-2-cs-thiet-ke-mo-dun-mang-2-chieu-kiem-thu';

  UPDATE public.lessons
  SET content_md = $MD$## 🎯 Mục tiêu bài học
- Nhận biết 4 kiểu dữ liệu cơ bản (**`int`, `float`, `str`, `bool`**) và chuyển đổi kiểu (`int()`, `float()`, `str()`).
- Phân biệt chuẩn các toán tử **`/`, `//`, `%`, `**`** và câu lệnh rẽ nhánh **`if – elif – else`**.

## 🗺️ Infographic Tổng hợp Lập trình Python cơ bản
![Infographic Tổng hợp cấu trúc điều khiển, vòng lặp range, chỉ số danh sách và hàm trong Python](/infographics/infographic-python-basics-vi.svg)

## 📊 Khối 1: Kiểu dữ liệu & Toán tử hay bị hỏi nhất
| Nhóm | Kí hiệu / Hàm | Ví dụ | Kết quả |
| :--- | :--- | :--- | :--- |
| **Kiểu dữ liệu** | `int`, `float`, `str`, `bool` | `type(5)`, `type(5.0)`, `type("5")` | `int`, `float`, `str` |
| **Chia thực** | `/` | `7 / 2` | `3.5` *(luôn trả về `float`)* |
| **Chia lấy nguyên** | `//` | `7 // 2` | `3` |
| **Chia lấy dư** | `%` | `7 % 2` | `1` *(kiểm tra chẵn: `n % 2 == 0`)* |
| **Lũy thừa** | `**` | `2 ** 3` | `8` |
| **Nhập / Xuất** | `input()`, `print()` | `x = int(input())` | `input()` **luôn trả về kiểu `str`** |

## 💻 Khối 2: Cấu trúc rẽ nhánh `if – elif – else`
```python
diem = float(input("Nhập điểm: "))
if diem >= 8.0:
    print("Giỏi")          # Khối lệnh thụt lề 4 dấu cách
elif diem >= 6.5:
    print("Khá")
else:
    print("Đạt / Cần cố gắng")
```


## 🛠️ Thực hành 3 bài mẫu Python cơ bản & chạy tay kiểm tra

### 📘 Bài thực hành 1: Phân biệt phép chia `/`, `//`, `%` và ép kiểu `input()`
```python
a, b = 17, 5
print(a / b)        # 3.4  (chia thực → kiểu float)
print(a // b)       # 3    (chia lấy phần nguyên → kiểu int)
print(a % b)        # 2    (chia lấy phần dư → kiểu int)
print("12" + "34")  # 1234 (nối 2 xâu vì chưa ép kiểu int!)
```

### 📗 Bài thực hành 2: Xếp loại học lực bằng `if – elif – else`
```python
diem = 7.8
if diem >= 8.0:
    kq = "Giỏi"
elif diem >= 6.5:
    kq = "Khá"      # Điều kiện 7.8 >= 6.5 ĐÚNG → chọn nhánh này và dừng!
else:
    kq = "Đạt"
print(kq)           # In ra: Khá
```

### 📙 Bài thực hành 3: Kiểm tra số chẵn chia hết cho 3
```python
n = 18
if n % 2 == 0 and n % 3 == 0:
    print("Chia hết cho 6")
else:
    print("Không thỏa mãn")
# Với n = 18: 18 % 2 == 0 (True) và 18 % 3 == 0 (True) → In ra: Chia hết cho 6
```
## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Quên ép kiểu sau `input()`:** `"12" + "34"` cho ra **`"1234"`** (nối xâu), muốn cộng số phải ép `int(input())`.
- **⚠️ Nhầm `=` (gán) với `==` (so sánh bằng):** Trong điều kiện `if` bắt buộc dùng `==`.

## ⚡ Ghi nhớ trong 30 giây
1. `input()` luôn trả về **`str`** · `/` luôn trả về **`float`**.
2. **`//`** = chia nguyên · **`%`** = chia dư · **`**`** = lũy thừa.
3. Python phân tách khối lệnh bằng **thụt lề (indentation)** sau dấu hai chấm **`:`**.$MD$
  WHERE slug = 'bai-1-cau-truc-dieu-khien-list-ham-python';

  UPDATE public.lessons
  SET content_md = $MD$## 🎯 Mục tiêu bài học
- Lần vết chính xác vòng lặp **`for i in range(...)`** và **`while`**.
- Thao tác thành thạo trên **Danh sách (`list`)** và **Xâu kí tự (`str`)**: chỉ số, `len()`, `append()`, `split()`, cắt lát `[:]`.

## 📊 Khối 1: Bảng tra nhanh `range()`, `list` và `str`
| Cú pháp | Ý nghĩa & Kết quả |
| :--- | :--- |
| `range(5)` | `0, 1, 2, 3, 4` *(5 số, **không gồm số 5**)* |
| `range(2, 10, 3)` | `2, 5, 8` *(từ `start=2`, bước `+3`, dừng trước `10`)* |
| `a = [10, 20, 30, 40]` | `a[0] = 10` (đầu) · `a[-1] = 40` (cuối) · `len(a) = 4` |
| `a[1:3]` *(cắt lát)* | `[20, 30]` *(từ chỉ số `1` đến `3-1 = 2`)* |
| `a.append(50)` | Thêm `50` vào **cuối** danh sách `a` |
| `s.split()` | Tách xâu thành danh sách các từ theo dấu cách |

## 💻 Khối 2: Mẫu vòng lặp & duyệt danh sách hay thi
```python
ds = [5, 8, 7, 10, 6]
dem = 0
for x in ds:               # Duyệt trực tiếp từng phần tử
    if x >= 8:
        dem += 1
print("Số điểm giỏi:", dem)  # Kết quả: 2 (gồm 8 và 10)

# Tách từng chữ số bằng while
n, tong = 1234, 0
while n > 0:
    tong += n % 10         # Lấy chữ số cuối
    n //= 10               # Bỏ chữ số cuối
print(tong)                # Kết quả: 10
```


## 🛠️ Thực hành 3 bài mẫu Vòng lặp – Xâu – Danh sách có bảng chạy tay

### 📘 Bài thực hành 1: Tính tổng số lẻ với `for ... range()`
```python
s = 0
for i in range(1, 8, 2):   # i lần lượt là: 1, 3, 5, 7 (dừng trước 8)
    s += i
print(s)                   # 1 + 3 + 5 + 7 = 16
```

### 📗 Bài thực hành 2: Đếm số chữ số & tính tổng chữ số bằng `while`
```python
n, tong = 259, 0
while n > 0:
    tong += n % 10         # Vòng 1: +9 (n=25) | Vòng 2: +5 (n=2) | Vòng 3: +2 (n=0)
    n //= 10
print(tong)                # Kết quả: 16
```

### 📙 Bài thực hành 3: Thao tác Danh sách `list` & Xâu `str`
```python
ds = [6, 9, 7, 10]
ds.append(8)               # ds = [6, 9, 7, 10, 8]
print(ds[1:4])             # [9, 7, 10] (từ chỉ số 1 đến 3)
print(ds[-1], len(ds))     # 8 5

cau = "THPT Tran Phu"
tu = cau.split()           # ['THPT', 'Tran', 'Phu']
print(len(tu))             # 3 từ
```
## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Nhầm `range(1, 5)` chạy tới 5:** Sai! `range(a, b)` dừng ở **`b - 1`** (chỉ gồm `1, 2, 3, 4`).
- **⚠️ Xâu `str` là bất biến (immutable):** Không thể gán `s[0] = 'A'` (báo lỗi `TypeError`), trong khi `list` thì sửa được `a[0] = 9`.
- **⚠️ Gán `b = a` với danh sách:** `a` và `b` trỏ chung 1 vùng nhớ; muốn sao chép độc lập dùng `b = a[:]`.

## ⚡ Ghi nhớ trong 30 giây
1. Chỉ số Python bắt đầu từ **`0`**; chỉ số cuối là **`-1`** hoặc **`len(a) - 1`**.
2. `range(a, b)` và cắt lát `a[i:j]` đều **không lấy cận phải**.
3. Biết trước số lần lặp dùng **`for`**; chưa biết trước dùng **`while`**.$MD$
  WHERE slug = 'bai-2-vong-lap-xau-va-danh-sach-python';

  UPDATE public.lessons
  SET content_md = $MD$## 🎯 Mục tiêu bài học
- Khai báo và gọi đúng hàm bằng từ khóa **`def`**, phân biệt **tham số** với **đối số**.
- Phân biệt rõ hàm có **`return`** với lệnh **`print()`**, và **biến cục bộ** với **biến toàn cục**.

## 💻 Khối 1: Cấu trúc Hàm & Phạm vi biến trong Python
```python
x = 10                          # Biến TOÀN CỤC (global) — dùng được trong cả chương trình

def tinh_tong(a, b=5):          # a, b là tham số (b có giá trị mặc định là 5)
    kq = a + b                  # kq là biến CỤC BỘ (local) — chỉ tồn tại bên trong hàm
    return kq                   # Trả kết quả về nơi gọi và KẾT THÚC HÀM NGAY

print(tinh_tong(3, 4))          # Truyền đủ 2 đối số → 7
print(tinh_tong(3))             # Dùng b mặc định = 5 → 8
```

## 📊 Khối 2: Bảng đối chiếu hay ra đề
| Cặp khái niệm | Điểm khác biệt cốt lõi |
| :--- | :--- |
| **`return` vs `print()`** | `return` trả giá trị để gán vào biến/tính tiếp và **dừng hàm**; `print()` chỉ in ra màn hình (hàm không có `return` trả về `None`) |
| **Biến cục bộ vs Toàn cục** | Biến tạo **bên trong hàm** chỉ dùng được trong hàm; muốn **sửa** biến toàn cục bên trong hàm phải khai báo **`global ten_bien`** |
| **Tham số vs Đối số** | **Tham số** khai báo trong `def f(a, b)`; **Đối số** là giá trị truyền vào khi gọi `f(3, 4)` |


## 🛠️ Thực hành 3 bài mẫu Hàm & Phạm vi biến hay gặp trong đề thi

### 📘 Bài thực hành 1: Hàm có tham số mặc định & `return`
```python
def tinh_tien(so_luong, don_gia=20000):
    return so_luong * don_gia

print(tinh_tien(3))          # Dùng don_gia mặc định 20000 → 60000
print(tinh_tien(3, 15000))   # Truyền đủ 2 đối số → 45000
```

### 📗 Bài thực hành 2: Hàm kiểm tra số nguyên tố
```python
def la_nguyen_to(n):
    if n < 2:
        return False
    for i in range(2, int(n ** 0.5) + 1):
        if n % i == 0:
            return False
    return True

print(la_nguyen_to(11), la_nguyen_to(12))   # True False
```

### 📙 Bài thực hành 3: Phân biệt Biến cục bộ vs `global` (Bẫy kinh điển!)
```python
x = 10
def khong_doi():
    x = 99           # Tạo biến CỤC BỘ mới, KHÔNG ảnh hưởng x bên ngoài
def co_doi():
    global x
    x = 50           # Khai báo global → sửa trực tiếp biến x bên ngoài

khong_doi()
print(x)             # Vẫn in ra: 10
co_doi()
print(x)             # Bây giờ in ra: 50
```
## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Gọi `kq = ham_chi_co_print()`:** Hàm chỉ có `print()` mà không có `return` sẽ trả về **`None`**.
- **⚠️ Gán `x = 20` trong hàm mà không khai báo `global x`:** Python tạo một **biến cục bộ mới** tên `x`, biến toàn cục `x` bên ngoài **không thay đổi**.

## ⚡ Ghi nhớ trong 30 giây
1. Khai báo hàm bằng **`def ten_ham(tham_so):`**, trả giá trị bằng **`return`**.
2. Hàm không có `return` trả về **`None`**.
3. Muốn thay đổi biến toàn cục bên trong hàm cần khai báo **`global`**.$MD$
  WHERE slug = 'bai-3-ham-def-va-pham-vi-bien-python';

END $$;