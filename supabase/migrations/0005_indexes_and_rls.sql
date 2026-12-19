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
