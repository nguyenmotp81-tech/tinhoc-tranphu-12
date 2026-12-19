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
