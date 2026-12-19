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
