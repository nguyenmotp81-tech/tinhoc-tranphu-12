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
