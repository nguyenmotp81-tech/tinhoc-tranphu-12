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
