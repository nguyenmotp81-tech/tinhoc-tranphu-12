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
