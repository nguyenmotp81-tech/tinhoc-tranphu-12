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
