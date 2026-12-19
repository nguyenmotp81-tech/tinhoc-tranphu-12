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
-- supabase/seed.sql
-- Dữ liệu khởi tạo chuẩn (levels, badges, daily_mission_templates)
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

-- 4. Danh mục chủ đề (topics) KHÔNG nạp ở đây: 11 chủ đề GDPT 2018 do migration
--    0009_seed_gdpt2018_theory_library.sql tạo và 0010_topics_by_grade_level.sql
--    phân loại theo lớp 10/11/12. (Supabase chạy seed.sql SAU các migration, nếu nạp
--    chủ đề ở đây sẽ ghi đè/trùng với dữ liệu của migration.)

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
