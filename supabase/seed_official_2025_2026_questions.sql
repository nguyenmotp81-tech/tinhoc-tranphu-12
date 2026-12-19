-- ============================================================================
-- 0015_official_thpt_2025_2026_questions.sql
-- Toàn bộ 146 câu hỏi phân biệt trích từ Đề thi chính thức Kỳ thi Tốt nghiệp
-- THPT môn Tin học (CT GDPT 2018) của Bộ GD&ĐT:
--   * Năm 2025 (Mã 0505 & 0504): 60 câu (48 TN + 12 Đúng/Sai)
--   * Năm 2026 - Lần 1 (Mã 0505 & 0504): 56 câu (44 TN khác biệt + 12 Đúng/Sai)
--   * Năm 2026 - Lần 2 (Mã 0501): 30 câu (24 TN + 6 Đúng/Sai)
-- Đối chiếu 100% theo bảng đáp án chính thức Bộ GD&ĐT + giải thích chi tiết.
-- Dùng UUID xác định (idempotent — chạy lại nhiều lần an toàn).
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

  -- [2025-0505-q01] 12-B (mcq)
  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '5a01773f-1e25-4571-abaa-e57d53645ca7'::uuid, v_12b, NULL, 'mcq', 'hieu', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi chính thức TN THPT 2025 – Bộ GD&ĐT (Mã 0505, Câu 1)

Một công ty có hai chi nhánh ở cách nhau khoảng 10 km. Các máy tính ở mỗi chi nhánh đã được kết nối thành một mạng LAN riêng. Thiết bị nào sau đây là phù hợp nhất để kết nối hai mạng riêng này thành một mạng chung?$QMD$,
    '[{"key":"A","text":"Modem."},{"key":"B","text":"Router."},{"key":"C","text":"Access Point."},{"key":"D","text":"Switch."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES (
    '5a01773f-1e25-4571-abaa-e57d53645ca7'::uuid,
    '{"answer":"B"}'::jsonb,
    $EXP$**Router** (bộ định tuyến) có chức năng kết nối các mạng LAN riêng biệt với nhau và định tuyến gói tin giữa các mạng khác nhau. Switch và Access Point chỉ dùng trong nội bộ một mạng LAN.$EXP$
  )
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  -- [2025-0505-q02] 12-A (mcq)
  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '3c3a814e-c8c6-4750-a997-a16cf0dac6a0'::uuid, v_12a, NULL, 'mcq', 'hieu', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi chính thức TN THPT 2025 – Bộ GD&ĐT (Mã 0505, Câu 2)

Cách ứng xử nào sau đây phù hợp đối với kết quả được tạo ra bởi Trí tuệ nhân tạo?$QMD$,
    '[{"key":"A","text":"Tin tưởng hoàn toàn vào tính chính xác và khách quan."},{"key":"B","text":"Xem xét một cách thận trọng và có trách nhiệm."},{"key":"C","text":"Giữ nguyên để làm sản phẩm học tập và nghiên cứu."},{"key":"D","text":"Chia sẻ ra cộng đồng mà không cần kiểm chứng."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES (
    '3c3a814e-c8c6-4750-a997-a16cf0dac6a0'::uuid,
    '{"answer":"B"}'::jsonb,
    $EXP$Kết quả do AI tạo ra có thể chứa sai lệch hoặc thiên kiến dữ liệu, do đó người dùng cần **xem xét một cách thận trọng, kiểm chứng và sử dụng có trách nhiệm**.$EXP$
  )
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  -- [2025-0505-q03] 12-G (mcq)
  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '1a5625c4-c8b1-4f98-ab39-f9ff0e3442a4'::uuid, v_12g, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi chính thức TN THPT 2025 – Bộ GD&ĐT (Mã 0505, Câu 3)

Người quản trị mạng thực hiện công việc chính nào sau đây?$QMD$,
    '[{"key":"A","text":"Thiết lập và cấu hình hệ thống mạng."},{"key":"B","text":"Nghiên cứu và phát triển các phần mềm."},{"key":"C","text":"Xây dựng các ứng dụng trên mạng."},{"key":"D","text":"Tư vấn nâng cấp các thiết bị phần cứng."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES (
    '1a5625c4-c8b1-4f98-ab39-f9ff0e3442a4'::uuid,
    '{"answer":"A"}'::jsonb,
    $EXP$Công việc chính của **người quản trị mạng** là thiết lập, cấu hình, vận hành, giám sát hiệu năng và duy trì hoạt động ổn định của hệ thống mạng.$EXP$
  )
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  -- [2025-0505-q04] 12-G (mcq)
  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '7eb55e79-9c05-442d-a87d-ae8d51c1c316'::uuid, v_12g, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi chính thức TN THPT 2025 – Bộ GD&ĐT (Mã 0505, Câu 4)

Người làm nghề sửa chữa và bảo trì máy tính phải có kiến thức về lĩnh vực nào sau đây?$QMD$,
    '[{"key":"A","text":"Cơ sở dữ liệu."},{"key":"B","text":"Phần cứng máy tính."},{"key":"C","text":"An toàn thông tin."},{"key":"D","text":"Lập trình nhúng."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES (
    '7eb55e79-9c05-442d-a87d-ae8d51c1c316'::uuid,
    '{"answer":"B"}'::jsonb,
    $EXP$Nghề **sửa chữa và bảo trì máy tính** yêu cầu nắm vững kiến thức về **phần cứng máy tính** (lắp ráp, kiểm tra, thay thế linh kiện) cùng kiến thức phần mềm hệ thống cơ bản.$EXP$
  )
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  -- [2025-0505-q05] 12-G (mcq)
  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'ece0b876-6d94-42fa-af9a-8b1d46119102'::uuid, v_12g, NULL, 'mcq', 'hieu', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi chính thức TN THPT 2025 – Bộ GD&ĐT (Mã 0505, Câu 5)

Phương án nào sau đây chỉ ra lý do chủ yếu dẫn tới nhu cầu gia tăng về số lượng chuyên gia bảo mật hệ thống thông tin?$QMD$,
    '[{"key":"A","text":"Sự phổ biến của các ứng dụng soạn thảo văn bản."},{"key":"B","text":"Dung lượng của các thiết bị lưu trữ ngày càng tăng nhanh."},{"key":"C","text":"Tốc độ xử lý của CPU ngày càng tăng nhanh."},{"key":"D","text":"Tính phức tạp ngày càng tăng của các cuộc tấn công mạng."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES (
    'ece0b876-6d94-42fa-af9a-8b1d46119102'::uuid,
    '{"answer":"D"}'::jsonb,
    $EXP$Các cuộc tấn công mạng ngày càng tinh vi, phức tạp và gây thiệt hại lớn khiến nhu cầu tuyển dụng **chuyên gia bảo mật hệ thống thông tin** tăng mạnh.$EXP$
  )
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  -- [2025-0505-q06] 12-F (mcq)
  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'c10e8948-2741-4eb3-a0db-25fbcef28bf7'::uuid, v_12f, NULL, 'mcq', 'hieu', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi chính thức TN THPT 2025 – Bộ GD&ĐT (Mã 0505, Câu 6)

Khi thực hiện đoạn mã HTML sau, dòng chữ “Chúc các em thi tốt!” sẽ được hiển thị trên trình duyệt theo định dạng nào dưới đây?

```html
<html><head><style>
  .mau {color: green; font-weight: bold;}
  #mau {color: yellow; font-style: italic;}
</style></head>
<body><p id="mau">Chúc các em thi tốt!</p></body></html>
```$QMD$,
    '[{"key":"A","text":"Màu vàng, in đậm."},{"key":"B","text":"Màu xanh lá cây, in đậm."},{"key":"C","text":"Màu vàng, in nghiêng."},{"key":"D","text":"Màu xanh lá cây, in nghiêng."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES (
    'c10e8948-2741-4eb3-a0db-25fbcef28bf7'::uuid,
    '{"answer":"C"}'::jsonb,
    $EXP$Thẻ `<p id="mau">` chỉ có thuộc tính `id="mau"` (không có `class="mau"`), nên chỉ áp dụng bộ chọn ID `#mau` → **màu vàng (`yellow`), in nghiêng (`italic`)**.$EXP$
  )
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  -- [2025-0505-q07] 12-F (mcq)
  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '3ff022fc-fd28-42af-a989-f7601615c7ca'::uuid, v_12f, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi chính thức TN THPT 2025 – Bộ GD&ĐT (Mã 0505, Câu 7)

Thẻ HTML nào sau đây được dùng để tạo danh sách có thứ tự?$QMD$,
    '[{"key":"A","text":"<ul>"},{"key":"B","text":"<li>"},{"key":"C","text":"<table>"},{"key":"D","text":"<ol>"}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES (
    '3ff022fc-fd28-42af-a989-f7601615c7ca'::uuid,
    '{"answer":"D"}'::jsonb,
    $EXP$Thẻ `<ol>` (Ordered List) dùng để tạo **danh sách có thứ tự**; `<ul>` tạo danh sách không có thứ tự; `<li>` tạo từng mục của danh sách.$EXP$
  )
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  -- [2025-0505-q08] 12-F (mcq)
  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'a7e712b8-f106-4e97-a0b2-be96a63450c0'::uuid, v_12f, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi chính thức TN THPT 2025 – Bộ GD&ĐT (Mã 0505, Câu 8)

Thuộc tính CSS nào sau đây thiết lập cỡ chữ cho văn bản?$QMD$,
    '[{"key":"A","text":"text-align"},{"key":"B","text":"font-size"},{"key":"C","text":"font-family"},{"key":"D","text":"text-indent"}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES (
    'a7e712b8-f106-4e97-a0b2-be96a63450c0'::uuid,
    '{"answer":"B"}'::jsonb,
    $EXP$`font-size` thiết lập **cỡ chữ**; `font-family` chọn phông chữ; `text-align` căn lề văn bản; `text-indent` thụt lề dòng đầu tiên.$EXP$
  )
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  -- [2025-0505-q09] 12-A (mcq)
  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '5b364b5b-3c1c-4b94-a4b4-e47cfcc00922'::uuid, v_12a, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi chính thức TN THPT 2025 – Bộ GD&ĐT (Mã 0505, Câu 9)

Trong lĩnh vực y tế, Trí tuệ nhân tạo được ứng dụng phổ biến trong hệ thống nào sau đây?$QMD$,
    '[{"key":"A","text":"In phiếu thứ tự khám bệnh cho bệnh nhân tại các phòng khám."},{"key":"B","text":"Tự động hóa hoàn toàn việc kê đơn thuốc cho bệnh nhân."},{"key":"C","text":"Hỗ trợ bác sĩ chẩn đoán bệnh dựa trên hình ảnh X-quang."},{"key":"D","text":"Tự động hóa hoàn toàn việc thẩm định các loại thuốc mới."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES (
    '5b364b5b-3c1c-4b94-a4b4-e47cfcc00922'::uuid,
    '{"answer":"C"}'::jsonb,
    $EXP$AI (đặc biệt là Thị giác máy tính) được ứng dụng rộng rãi để **hỗ trợ bác sĩ phân tích hình ảnh y khoa (X-quang, CT, MRI)**; AI không tự động hóa hoàn toàn việc kê đơn hay thẩm định thuốc.$EXP$
  )
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  -- [2025-0505-q10] 12-B (mcq)
  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '71b0808b-98f4-4cc0-a5fc-a79446604fb2'::uuid, v_12b, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi chính thức TN THPT 2025 – Bộ GD&ĐT (Mã 0505, Câu 10)

Thiết bị nào sau đây có chức năng chính là thiết lập kênh kết nối giữa các thiết bị trong mạng LAN (có dây) để truyền dữ liệu?$QMD$,
    '[{"key":"A","text":"Router."},{"key":"B","text":"Access Point."},{"key":"C","text":"Switch."},{"key":"D","text":"Modem."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES (
    '71b0808b-98f4-4cc0-a5fc-a79446604fb2'::uuid,
    '{"answer":"C"}'::jsonb,
    $EXP$**Switch** (bộ chuyển mạch) thiết lập kênh kết nối trực tiếp theo địa chỉ MAC giữa hai thiết bị giao tiếp trong mạng LAN có dây.$EXP$
  )
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  -- [2025-0505-q11] 12-A (mcq)
  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'd2628943-da89-497c-af41-8d06a1711a4a'::uuid, v_12a, NULL, 'mcq', 'hieu', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi chính thức TN THPT 2025 – Bộ GD&ĐT (Mã 0505, Câu 11)

Khả năng hiểu ngôn ngữ của Trí tuệ nhân tạo **không** thể hiện trong hệ thống nào sau đây?$QMD$,
    '[{"key":"A","text":"Trợ lý ảo trên xe ô tô."},{"key":"B","text":"Tổng đài tự động hỏi đáp."},{"key":"C","text":"Trợ giúp soạn thảo văn bản."},{"key":"D","text":"Nhận diện khuôn mặt."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES (
    'd2628943-da89-497c-af41-8d06a1711a4a'::uuid,
    '{"answer":"D"}'::jsonb,
    $EXP$**Nhận diện khuôn mặt** thuộc khả năng nhận thức/xử lí hình ảnh (Thị giác máy tính), không thuộc khả năng hiểu ngôn ngữ tự nhiên (NLP).$EXP$
  )
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  -- [2025-0505-q12] 12-F (mcq)
  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '32a8f264-4f89-4dad-af89-00e08e7033a6'::uuid, v_12f, NULL, 'mcq', 'hieu', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi chính thức TN THPT 2025 – Bộ GD&ĐT (Mã 0505, Câu 12)

Cho đoạn mã HTML sau:

```html
<table border="1" width="50%" height="10%">
  <tr> <th> </th> <th> </th> <th> </th> </tr>
  <tr> <td> </td> <td> </td> <td> </td> </tr>
</table>
```

Phương án nào sau đây nêu đúng số lượng hàng và cột của bảng được tạo bởi đoạn mã trên?$QMD$,
    '[{"key":"A","text":"3 hàng, 2 cột."},{"key":"B","text":"2 hàng, 2 cột."},{"key":"C","text":"3 hàng, 3 cột."},{"key":"D","text":"2 hàng, 3 cột."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES (
    '32a8f264-4f89-4dad-af89-00e08e7033a6'::uuid,
    '{"answer":"D"}'::jsonb,
    $EXP$Đoạn mã có 2 cặp thẻ `<tr>...</tr>` (2 hàng); mỗi hàng chứa 3 cặp thẻ ô (`<th> </th>` hoặc `<td> </td>`) nên bảng gồm **2 hàng, 3 cột**.$EXP$
  )
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  -- [2025-0505-q13] 12-B (mcq)
  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '27771d06-3188-497b-ade6-152e15d43255'::uuid, v_12b, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi chính thức TN THPT 2025 – Bộ GD&ĐT (Mã 0505, Câu 13)

Router có chức năng chính nào sau đây?$QMD$,
    '[{"key":"A","text":"Tìm đường đi tối ưu để truyền các gói dữ liệu giữa các mạng."},{"key":"B","text":"Phát tín hiệu đến tất cả các cổng kết nối trong mạng LAN."},{"key":"C","text":"Kết nối các thiết bị bằng sóng vô tuyến trong mạng cục bộ."},{"key":"D","text":"Chuyển đổi giữa tín hiệu tương tự và tín hiệu số qua mạng."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES (
    '27771d06-3188-497b-ade6-152e15d43255'::uuid,
    '{"answer":"A"}'::jsonb,
    $EXP$**Router** thực hiện chức năng định tuyến: tìm đường đi tối ưu để chuyển tiếp các gói dữ liệu giữa các mạng. (B là Hub, C là Access Point, D là Modem).$EXP$
  )
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  -- [2025-0505-q14] 10-F (mcq)
  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'ba28c14f-cae4-4ffa-ae4a-314ba4015e90'::uuid, v_10f, NULL, 'mcq', 'hieu', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi chính thức TN THPT 2025 – Bộ GD&ĐT (Mã 0505, Câu 14)

Tìm hiểu đoạn chương trình viết bằng Python sau:

```python
1  n, i, S = 9, 5, 0
2  while i < n:
3      S = S + i
4      i = i + 2
5  print(S)
```

Phương án nào sau đây chỉ ra đúng số lần lặp của câu lệnh `while` ở Dòng 2?$QMD$,
    '[{"key":"A","text":"2."},{"key":"B","text":"1."},{"key":"C","text":"3."},{"key":"D","text":"0."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES (
    'ba28c14f-cae4-4ffa-ae4a-314ba4015e90'::uuid,
    '{"answer":"A"}'::jsonb,
    $EXP$Ban đầu `i = 5, n = 9`:
- Lần 1: `5 < 9` (Đúng) → `S = 5`, `i = 7`.
- Lần 2: `7 < 9` (Đúng) → `S = 12`, `i = 9`.
- Kiểm tra tiếp: `9 < 9` (Sai) → dừng. Vậy vòng `while` lặp đúng **2 lần**.$EXP$
  )
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  -- [2025-0505-q15] 12-A (mcq)
  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'a18fb158-9d6b-42b8-a613-703669518e36'::uuid, v_12a, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi chính thức TN THPT 2025 – Bộ GD&ĐT (Mã 0505, Câu 15)

Lĩnh vực tin học nào sau đây tập trung vào việc nghiên cứu và phát triển các phần mềm làm cho máy tính ngày càng thông minh như con người?$QMD$,
    '[{"key":"A","text":"Internet vạn vật."},{"key":"B","text":"An toàn thông tin."},{"key":"C","text":"Mạng máy tính."},{"key":"D","text":"Trí tuệ nhân tạo."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES (
    'a18fb158-9d6b-42b8-a613-703669518e36'::uuid,
    '{"answer":"D"}'::jsonb,
    $EXP$**Trí tuệ nhân tạo (AI)** là lĩnh vực nghiên cứu và phát triển các hệ thống/phần mềm có khả năng mô phỏng trí tuệ con người (học, suy luận, nhận thức, hiểu ngôn ngữ, giải quyết vấn đề).$EXP$
  )
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  -- [2025-0505-q16] 12-F (mcq)
  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '646beb72-1d3f-4763-a2fa-c8156823466b'::uuid, v_12f, NULL, 'mcq', 'hieu', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi chính thức TN THPT 2025 – Bộ GD&ĐT (Mã 0505, Câu 16)

Đoạn mã HTML nào sau đây định dạng dòng chữ “TN THPT 2025” thành in đậm, riêng số 2025 còn được in nghiêng?$QMD$,
    '[{"key":"A","text":"<p><em><strong>TN THPT 2025</strong></em></p>"},{"key":"B","text":"<p><em>TN THPT <strong>2025</strong></em></p>"},{"key":"C","text":"<p><strong>TN THPT <em>2025</em></strong></p>"},{"key":"D","text":"<p><em>TN THPT </em><strong>2025</strong></p>"}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES (
    '646beb72-1d3f-4763-a2fa-c8156823466b'::uuid,
    '{"answer":"C"}'::jsonb,
    $EXP$Thẻ `<strong>` bao trọn cả cụm `TN THPT <em>2025</em>` giúp toàn bộ cụm chữ in đậm, còn thẻ `<em>` chỉ bọc riêng số `2025` để in nghiêng phần số này.$EXP$
  )
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  -- [2025-0505-q17] 12-F (mcq)
  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '492bb6cf-c4f2-4fec-a2d0-b5d6a186eefb'::uuid, v_12f, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi chính thức TN THPT 2025 – Bộ GD&ĐT (Mã 0505, Câu 17)

Đoạn mã CSS nào sau đây thiết lập hình ảnh và văn bản được hiển thị theo khối?$QMD$,
    '[{"key":"A","text":"img, p {display: flex;}"},{"key":"B","text":"img, p {display: inline;}"},{"key":"C","text":"img, p {display: block;}"},{"key":"D","text":"img, p {display: none;}"}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES (
    '492bb6cf-c4f2-4fec-a2d0-b5d6a186eefb'::uuid,
    '{"answer":"C"}'::jsonb,
    $EXP$Thuộc tính `display: block;` quy định các phần tử `img` và `p` hiển thị **theo khối** (mỗi phần tử chiếm một khối riêng trên hàng mới).$EXP$
  )
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  -- [2025-0505-q18] 10-F (mcq)
  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '7721745b-275f-4d62-adcf-b4f067a6682d'::uuid, v_10f, NULL, 'mcq', 'van_dung', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi chính thức TN THPT 2025 – Bộ GD&ĐT (Mã 0505, Câu 18)

Tìm hiểu đoạn chương trình viết bằng Python sau:

```python
1  s = "TRI_TUE_NHAN_TAO"
2  x = 9
3  for i in range(8, 10):
4      if i % 2 == 0: x = x * 2
5      else: x = x // 3
6  print(s[x])
```

Sau khi thực hiện đoạn chương trình trên, kí tự nào sau đây được hiển thị trên màn hình?$QMD$,
    '[{"key":"A","text":"T"},{"key":"B","text":"E"},{"key":"C","text":"R"},{"key":"D","text":"U"}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES (
    '7721745b-275f-4d62-adcf-b4f067a6682d'::uuid,
    '{"answer":"B"}'::jsonb,
    $EXP$`range(8, 10)` chạy qua `i = 8` và `i = 9`:
- `i = 8` (chẵn): `x = 9 * 2 = 18`.
- `i = 9` (lẻ): `x = 18 // 3 = 6`.
- Chỉ số chuỗi `s = "TRI_TUE_NHAN_TAO"`: `0:T, 1:R, 2:I, 3:_, 4:T, 5:U, 6:E` → `s[6]` là **E**.$EXP$
  )
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  -- [2025-0505-q19] 12-B (mcq)
  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '32742cf5-a242-4ec4-ad10-045ac022e5a8'::uuid, v_12b, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi chính thức TN THPT 2025 – Bộ GD&ĐT (Mã 0505, Câu 19)

Trong bộ giao thức TCP/IP, giao thức IP đảm nhận vai trò nào sau đây?$QMD$,
    '[{"key":"A","text":"Định tuyến các gói dữ liệu đến đúng địa chỉ mạng."},{"key":"B","text":"Truyền tải an toàn dữ liệu giữa các thiết bị."},{"key":"C","text":"Cấp phát địa chỉ IP cho các thiết bị trong mạng."},{"key":"D","text":"Thiết lập bộ quy tắc gửi và nhận thư điện tử qua mạng."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES (
    '32742cf5-a242-4ec4-ad10-045ac022e5a8'::uuid,
    '{"answer":"A"}'::jsonb,
    $EXP$Trong bộ TCP/IP, giao thức **IP** quy định cách đánh địa chỉ và **định tuyến các gói dữ liệu** từ nguồn đến đúng địa chỉ đích. (C là DHCP, D là SMTP/POP3/IMAP).$EXP$
  )
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  -- [2025-0505-q20] 12-F (mcq)
  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '87750e0d-3ed6-4ee5-ae67-7e1e668ff63e'::uuid, v_12f, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi chính thức TN THPT 2025 – Bộ GD&ĐT (Mã 0505, Câu 20)

Tiêu đề của trang web được khai báo trong phần tử HTML nào sau đây?$QMD$,
    '[{"key":"A","text":"html"},{"key":"B","text":"title"},{"key":"C","text":"p"},{"key":"D","text":"body"}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES (
    '87750e0d-3ed6-4ee5-ae67-7e1e668ff63e'::uuid,
    '{"answer":"B"}'::jsonb,
    $EXP$Phần tử `<title>` (đặt trong `<head>`) khai báo **tiêu đề của trang web** hiển thị trên thanh tiêu đề / tab của trình duyệt.$EXP$
  )
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  -- [2025-0505-q21] 12-D (mcq)
  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '94ce7487-ffe0-4fb3-a868-4a843642298a'::uuid, v_12d, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi chính thức TN THPT 2025 – Bộ GD&ĐT (Mã 0505, Câu 21)

Hành vi nào sau đây **không** phù hợp với đạo đức trong môi trường số?$QMD$,
    '[{"key":"A","text":"Trao đổi ý kiến thẳng thắn nhưng mang tính xây dựng."},{"key":"B","text":"Phát tán tin đồn chưa được kiểm chứng về người khác."},{"key":"C","text":"Cổ vũ cho những việc làm tốt để lan tỏa đến mọi người."},{"key":"D","text":"Chia sẻ kiến thức có ích kèm theo nguồn trích dẫn."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES (
    '94ce7487-ffe0-4fb3-a868-4a843642298a'::uuid,
    '{"answer":"B"}'::jsonb,
    $EXP$**Phát tán tin đồn chưa kiểm chứng** gây tổn hại danh dự, uy tín người khác và vi phạm đạo đức, pháp luật trong môi trường số.$EXP$
  )
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  -- [2025-0505-q22] 12-F (mcq)
  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '24e50f66-ac23-4d65-a4d6-1c137695b0ac'::uuid, v_12f, NULL, 'mcq', 'hieu', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi chính thức TN THPT 2025 – Bộ GD&ĐT (Mã 0505, Câu 22)

Đoạn mã CSS nào sau đây thiết lập đường viền có độ dày 3 pixel, kiểu nét đứt bao quanh các đối tượng nội dung khi hiển thị trên trình duyệt?$QMD$,
    '[{"key":"A","text":"p.border {border-width: 3px; border-style: double;}"},{"key":"B","text":"p {border-width: 3px; border-style: dashed;}"},{"key":"C","text":"p {border-width: 3px; border-style: double;}"},{"key":"D","text":"p.border {border-width: 3px; border-style: groove;}"}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES (
    '24e50f66-ac23-4d65-a4d6-1c137695b0ac'::uuid,
    '{"answer":"B"}'::jsonb,
    $EXP$Kiểu đường viền nét đứt trong CSS là `border-style: dashed;`, độ dày `border-width: 3px;`, áp dụng cho bộ chọn thẻ `p`. (`double` là nét đôi, `groove` là nét rãnh 3D).$EXP$
  )
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  -- [2025-0505-q23] 12-D (mcq)
  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '87907019-c9cc-4951-ac0b-eee66279aea5'::uuid, v_12d, NULL, 'mcq', 'hieu', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi chính thức TN THPT 2025 – Bộ GD&ĐT (Mã 0505, Câu 23)

Khi đọc được thông tin về một khu vực vừa bị thiên tai trên một trang báo điện tử uy tín, hành động nào sau đây **không** thể hiện tính nhân văn trên không gian mạng?$QMD$,
    '[{"key":"A","text":"Tham gia các nhóm từ thiện trực tuyến để tìm hiểu và hỗ trợ thiết thực."},{"key":"B","text":"Đăng tải lại hình ảnh thiên tai trên trang cá nhân để tăng lượt tương tác."},{"key":"C","text":"Gửi lời chia buồn và động viên những người bị ảnh hưởng từ thiên tai."},{"key":"D","text":"Kêu gọi giúp đỡ từ cộng đồng nếu xác minh được thông tin là chính xác."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES (
    '87907019-c9cc-4951-ac0b-eee66279aea5'::uuid,
    '{"answer":"B"}'::jsonb,
    $EXP$Lợi dụng nỗi đau, mất mát do thiên tai để **câu lượt tương tác (câu view/like)** là hành vi thiếu đồng cảm và không thể hiện tính nhân văn.$EXP$
  )
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  -- [2025-0505-q24] 12-D (mcq)
  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '810aa410-168e-44f5-a158-77c327bd20a8'::uuid, v_12d, NULL, 'mcq', 'hieu', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi chính thức TN THPT 2025 – Bộ GD&ĐT (Mã 0505, Câu 24)

Một người lạ bắt chuyện qua mạng xã hội và giới thiệu cơ hội “việc nhẹ lương cao” cho một học sinh. Tuy nhiên, để nhận công việc này phải nộp trước một số tiền đặt cọc giữ chỗ. Trong tình huống này, ứng xử nào sau đây của bạn học sinh **không** an toàn trên không gian mạng?$QMD$,
    '[{"key":"A","text":"Bỏ qua tin nhắn và cảnh báo cho bạn bè."},{"key":"B","text":"Xác minh thông tin một cách cẩn trọng."},{"key":"C","text":"Nộp tiền đặt cọc ngay theo yêu cầu."},{"key":"D","text":"Trình báo cho công an về dấu hiệu lừa đảo."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES (
    '810aa410-168e-44f5-a158-77c327bd20a8'::uuid,
    '{"answer":"C"}'::jsonb,
    $EXP$Chiêu trò “việc nhẹ lương cao” yêu cầu chuyển tiền đặt cọc trước là dấu hiệu lừa đảo trực tuyến điển hình; **nộp tiền đặt cọc ngay** là hành vi không an toàn.$EXP$
  )
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  -- [2025-0504-q01] 12-G (mcq)
  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '182beed4-9969-4ff4-ae6c-5946ba5fb972'::uuid, v_12g, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi chính thức TN THPT 2025 – Bộ GD&ĐT (Mã 0504, Câu 1)

Nghề nào sau đây thuộc nhóm nghề quản trị trong ngành Công nghệ thông tin?$QMD$,
    '[{"key":"A","text":"Sửa chữa, bảo trì máy tính."},{"key":"B","text":"Thiết kế đồ họa."},{"key":"C","text":"Bảo mật hệ thống thông tin."},{"key":"D","text":"Kiểm thử phần mềm."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES (
    '182beed4-9969-4ff4-ae6c-5946ba5fb972'::uuid,
    '{"answer":"C"}'::jsonb,
    $EXP$Nhóm nghề **quản trị** trong ngành CNTT gồm: quản trị mạng, bảo mật hệ thống thông tin, quản trị và bảo trì hệ thống. (Sửa chữa bảo trì máy tính thuộc nhóm nghề dịch vụ).$EXP$
  )
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  -- [2025-0504-q02] 12-D (mcq)
  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '47bf597b-56ea-41cc-aa8c-c6c100b255db'::uuid, v_12d, NULL, 'mcq', 'hieu', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi chính thức TN THPT 2025 – Bộ GD&ĐT (Mã 0504, Câu 2)

Một bạn học sinh đăng bài lên mạng xã hội kèm theo hình ảnh mình đang trồng cây tại vườn nhà với thông điệp “Hãy bảo vệ môi trường”. Hành động nào sau đây của một số bạn trong lớp thể hiện ứng xử có văn hóa?$QMD$,
    '[{"key":"A","text":"Bình luận rằng việc làm của bạn đó chỉ nhằm mục đích phô trương bản thân."},{"key":"B","text":"Chia sẻ bài đăng của bạn đó lên trang cá nhân để lan tỏa thông điệp đến bạn bè."},{"key":"C","text":"Đăng ảnh cây của những người khác trồng để so bì với cây của bạn đó."},{"key":"D","text":"Nhận xét rằng việc trồng một vài cây không có tác dụng gì đến môi trường."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES (
    '47bf597b-56ea-41cc-aa8c-c6c100b255db'::uuid,
    '{"answer":"B"}'::jsonb,
    $EXP$**Chia sẻ bài đăng để lan tỏa thông điệp tích cực** thể hiện sự ủng hộ, tôn trọng và ứng xử có văn hóa trên không gian mạng.$EXP$
  )
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  -- [2025-0504-q03] 12-F (mcq)
  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '081c0de7-dd8b-41e6-ae7b-d62511eda859'::uuid, v_12f, NULL, 'mcq', 'hieu', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi chính thức TN THPT 2025 – Bộ GD&ĐT (Mã 0504, Câu 3)

Khi thực hiện đoạn mã HTML sau, dòng chữ “Chúc các em thi tốt!” sẽ được hiển thị trên trình duyệt theo định dạng nào dưới đây?

```html
<html><head><style>
  #mau {color: red; font-weight: bold;}
  .mau {color: green; font-style: italic;}
</style></head>
<body><p class="mau">Chúc các em thi tốt!</p></body></html>
```$QMD$,
    '[{"key":"A","text":"Màu đỏ, in đậm."},{"key":"B","text":"Màu đỏ, in nghiêng."},{"key":"C","text":"Màu xanh lá cây, in đậm."},{"key":"D","text":"Màu xanh lá cây, in nghiêng."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES (
    '081c0de7-dd8b-41e6-ae7b-d62511eda859'::uuid,
    '{"answer":"D"}'::jsonb,
    $EXP$Thẻ `<p class="mau">` dùng thuộc tính `class="mau"`, nên chỉ áp dụng bộ chọn lớp `.mau` → **màu xanh lá cây (`green`), in nghiêng (`italic`)**.$EXP$
  )
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  -- [2025-0504-q04] 12-G (mcq)
  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'f62f1e7e-d74e-47d1-a469-c04410bdf2dc'::uuid, v_12g, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi chính thức TN THPT 2025 – Bộ GD&ĐT (Mã 0504, Câu 4)

Công việc nào sau đây **không** phải là trách nhiệm chính của người làm nghề sửa chữa và bảo trì máy tính?$QMD$,
    '[{"key":"A","text":"Duy trì sự ổn định của hệ thống máy tính."},{"key":"B","text":"Tư vấn việc nâng cấp phần cứng và phần mềm."},{"key":"C","text":"Xây dựng các phần mềm nghiệp vụ."},{"key":"D","text":"Hướng dẫn sử dụng phần cứng và phần mềm."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES (
    'f62f1e7e-d74e-47d1-a469-c04410bdf2dc'::uuid,
    '{"answer":"C"}'::jsonb,
    $EXP$**Xây dựng các phần mềm nghiệp vụ** là công việc của lập trình viên / kĩ sư phát triển phần mềm, không phải trách nhiệm chính của nghề sửa chữa và bảo trì máy tính.$EXP$
  )
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  -- [2025-0504-q05] 12-B (mcq)
  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '2e7ea6d8-abc8-438c-aec1-7bf13bfe5e7f'::uuid, v_12b, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi chính thức TN THPT 2025 – Bộ GD&ĐT (Mã 0504, Câu 5)

Switch có chức năng chính nào sau đây?$QMD$,
    '[{"key":"A","text":"Chuyển từ tín hiệu số sang tín hiệu tương tự và ngược lại."},{"key":"B","text":"Thiết lập kết nối không dây giữa các thiết bị trong mạng."},{"key":"C","text":"Thiết lập các kết nối để truyền dữ liệu trong mạng LAN."},{"key":"D","text":"Định tuyến cho gói dữ liệu khi truyền đi giữa các mạng."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES (
    '2e7ea6d8-abc8-438c-aec1-7bf13bfe5e7f'::uuid,
    '{"answer":"C"}'::jsonb,
    $EXP$**Switch** thiết lập các kết nối giữa các thiết bị để truyền dữ liệu trong mạng LAN. (A là Modem, B là Access Point, D là Router).$EXP$
  )
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  -- [2025-0504-q06] 12-B (mcq)
  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '83178ff2-cc2c-47f9-a34a-c939d3d47495'::uuid, v_12b, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi chính thức TN THPT 2025 – Bộ GD&ĐT (Mã 0504, Câu 6)

Thiết bị nào sau đây là điểm truy cập không dây trong mạng LAN?$QMD$,
    '[{"key":"A","text":"Hub."},{"key":"B","text":"Switch."},{"key":"C","text":"Router."},{"key":"D","text":"Access Point."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES (
    '83178ff2-cc2c-47f9-a34a-c939d3d47495'::uuid,
    '{"answer":"D"}'::jsonb,
    $EXP$**Access Point (WAP)** là điểm truy cập không dây giúp các thiết bị kết nối vào mạng LAN qua sóng Wi-Fi.$EXP$
  )
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  -- [2025-0504-q07] 12-A (mcq)
  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'f58b0cc7-8285-4268-a838-6be14e7bf0da'::uuid, v_12a, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi chính thức TN THPT 2025 – Bộ GD&ĐT (Mã 0504, Câu 7)

Trí tuệ nhân tạo hẹp **không** có khả năng nào sau đây?$QMD$,
    '[{"key":"A","text":"Học và giải quyết được tất cả các vấn đề trong tự nhiên và xã hội."},{"key":"B","text":"Thực hiện được những nhiệm vụ nhất định trong một số lĩnh vực."},{"key":"C","text":"Đưa ra được các gợi ý hỗ trợ con người giải quyết vấn đề."},{"key":"D","text":"Giải quyết được một số vấn đề cụ thể nhờ học từ dữ liệu huấn luyện."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES (
    'f58b0cc7-8285-4268-a838-6be14e7bf0da'::uuid,
    '{"answer":"A"}'::jsonb,
    $EXP$**AI hẹp (AI yếu)** chỉ thực hiện các nhiệm vụ chuyên biệt trong một phạm vi hẹp; khả năng tự học và giải quyết mọi vấn đề như con người là mục tiêu của **AI tổng quát (AI mạnh)**.$EXP$
  )
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  -- [2025-0504-q08] 12-A (mcq)
  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'f1591726-4c0d-4160-afd2-f851295d8311'::uuid, v_12a, NULL, 'mcq', 'hieu', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi chính thức TN THPT 2025 – Bộ GD&ĐT (Mã 0504, Câu 8)

Khả năng hiểu ngôn ngữ của Trí tuệ nhân tạo được thể hiện trong hệ thống nào sau đây?$QMD$,
    '[{"key":"A","text":"Dự báo thời tiết dựa trên ảnh vệ tinh."},{"key":"B","text":"Nhận dạng khuôn mặt."},{"key":"C","text":"Dự báo cháy rừng qua ảnh vệ tinh."},{"key":"D","text":"Tóm tắt nội dung văn bản."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES (
    'f1591726-4c0d-4160-afd2-f851295d8311'::uuid,
    '{"answer":"D"}'::jsonb,
    $EXP$**Tóm tắt nội dung văn bản** yêu cầu AI phân tích ngữ nghĩa và xử lí ngôn ngữ tự nhiên (NLP). Các phương án A, B, C chủ yếu dùng Thị giác máy tính / phân tích ảnh.$EXP$
  )
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  -- [2025-0504-q09] 12-F (mcq)
  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '50d24475-b636-4c54-a3a0-208029f231d2'::uuid, v_12f, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi chính thức TN THPT 2025 – Bộ GD&ĐT (Mã 0504, Câu 9)

Tên phông chữ của văn bản được thiết lập bởi thuộc tính CSS nào sau đây?$QMD$,
    '[{"key":"A","text":"font-weight"},{"key":"B","text":"font-family"},{"key":"C","text":"font-size"},{"key":"D","text":"font-style"}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES (
    '50d24475-b636-4c54-a3a0-208029f231d2'::uuid,
    '{"answer":"B"}'::jsonb,
    $EXP$`font-family` quy định tên phông chữ; `font-weight` độ đậm; `font-size` cỡ chữ; `font-style` kiểu chữ (nghiêng/thường).$EXP$
  )
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  -- [2025-0504-q10] 12-B (mcq)
  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '98b627f9-9543-4942-a812-6b6d05b2f233'::uuid, v_12b, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi chính thức TN THPT 2025 – Bộ GD&ĐT (Mã 0504, Câu 10)

Trong bộ giao thức TCP/IP, giao thức TCP có vai trò nào sau đây?$QMD$,
    '[{"key":"A","text":"Cấp phát địa chỉ IP cho các thiết bị trong mạng."},{"key":"B","text":"Loại bỏ các kết nối có nguy cơ chứa mã độc."},{"key":"C","text":"Đảm bảo truyền dữ liệu tin cậy và đúng thứ tự."},{"key":"D","text":"Đảm bảo gửi thư điện tử đến đúng địa chỉ nhận."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES (
    '98b627f9-9543-4942-a812-6b6d05b2f233'::uuid,
    '{"answer":"C"}'::jsonb,
    $EXP$Giao thức **TCP** chia dữ liệu thành các gói tin, đánh số thứ tự, kiểm tra lỗi và truyền lại khi mất gói nhằm **đảm bảo truyền dữ liệu tin cậy và đúng thứ tự**.$EXP$
  )
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  -- [2025-0504-q11] 12-G (mcq)
  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '2bdb644e-145c-4ca0-a587-cce68d30fa4c'::uuid, v_12g, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi chính thức TN THPT 2025 – Bộ GD&ĐT (Mã 0504, Câu 11)

Người sửa chữa và bảo trì máy tính thực hiện công việc nào sau đây liên quan đến phần mềm?$QMD$,
    '[{"key":"A","text":"Tư vấn nâng cấp phần cứng."},{"key":"B","text":"Cập nhật hệ điều hành."},{"key":"C","text":"Lắp đặt thiết bị mạng."},{"key":"D","text":"Thay thế linh kiện hỏng."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES (
    '2bdb644e-145c-4ca0-a587-cce68d30fa4c'::uuid,
    '{"answer":"B"}'::jsonb,
    $EXP$**Cập nhật hệ điều hành** (cài đặt, vá lỗi, diệt virus, cài driver) là công việc liên quan trực tiếp đến phần mềm; A, C, D thuộc phần cứng/thiết bị.$EXP$
  )
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  -- [2025-0504-q12] 12-A (mcq)
  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '4ea2da4b-bf39-4cac-ae6a-db28a6e25462'::uuid, v_12a, NULL, 'mcq', 'hieu', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi chính thức TN THPT 2025 – Bộ GD&ĐT (Mã 0504, Câu 12)

Trí tuệ nhân tạo chưa thực hiện được công việc nào sau đây?$QMD$,
    '[{"key":"A","text":"Chẩn đoán bệnh với độ chính xác tuyệt đối."},{"key":"B","text":"Giao tiếp với con người bằng ngôn ngữ tự nhiên."},{"key":"C","text":"Nhận dạng được chữ viết tay tiếng Việt."},{"key":"D","text":"Gợi ý sản phẩm cho người mua hàng trực tuyến."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES (
    '4ea2da4b-bf39-4cac-ae6a-db28a6e25462'::uuid,
    '{"answer":"A"}'::jsonb,
    $EXP$AI chỉ hỗ trợ bác sĩ phân tích và gợi ý chẩn đoán dựa trên xác suất dữ liệu; AI **không thể chẩn đoán bệnh với độ chính xác tuyệt đối (100%)**.$EXP$
  )
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  -- [2025-0504-q13] 12-D (mcq)
  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '6a873eb7-ccea-4e23-a44a-15d20ea80d0f'::uuid, v_12d, NULL, 'mcq', 'hieu', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi chính thức TN THPT 2025 – Bộ GD&ĐT (Mã 0504, Câu 13)

Nếu nhận được một sản phẩm mua trên mạng không đúng như đã mô tả khi đặt hàng, cách ứng xử nào sau đây thể hiện tính nhân văn?$QMD$,
    '[{"key":"A","text":"Phản ánh với bộ phận chăm sóc khách hàng."},{"key":"B","text":"Kêu gọi cộng đồng mạng tẩy chay."},{"key":"C","text":"Tố cáo và khởi kiện bên bán hàng."},{"key":"D","text":"Đổ lỗi cho đơn vị vận chuyển."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES (
    '6a873eb7-ccea-4e23-a44a-15d20ea80d0f'::uuid,
    '{"answer":"A"}'::jsonb,
    $EXP$Liên hệ và **phản ánh lịch sự với bộ phận chăm sóc khách hàng** để xác minh, đổi trả là cách giải quyết văn minh, nhân văn và hiệu quả.$EXP$
  )
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  -- [2025-0504-q14] 12-F (mcq)
  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '4afc94a2-4b4d-4847-ac58-a1b4ae66fd31'::uuid, v_12f, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi chính thức TN THPT 2025 – Bộ GD&ĐT (Mã 0504, Câu 14)

Đoạn mã CSS nào sau đây quy định tiêu đề cấp một và nội dung văn bản được hiển thị theo khối?$QMD$,
    '[{"key":"A","text":"h1, p {display: none;}"},{"key":"B","text":"h1, p {display: inline;}"},{"key":"C","text":"h1, p {display: flex;}"},{"key":"D","text":"h1, p {display: block;}"}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES (
    '4afc94a2-4b4d-4847-ac58-a1b4ae66fd31'::uuid,
    '{"answer":"D"}'::jsonb,
    $EXP$Tiêu đề cấp một là `h1`, đoạn văn bản là `p`, hiển thị theo khối là `display: block;` → `h1, p {display: block;}`.$EXP$
  )
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  -- [2025-0504-q15] 12-D (mcq)
  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'edab33ee-e813-444d-abab-d7b0d2a4e8f6'::uuid, v_12d, NULL, 'mcq', 'hieu', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi chính thức TN THPT 2025 – Bộ GD&ĐT (Mã 0504, Câu 15)

Một người nhận được Email thông báo trúng thưởng từ một công ty với yêu cầu truy cập vào một đường liên kết (link) để làm thủ tục nhận thưởng. Trong tình huống này, cách ứng xử nào sau đây đảm bảo sự an toàn trong giao tiếp trên không gian mạng?$QMD$,
    '[{"key":"A","text":"Truy cập ngay vào đường link và làm theo chỉ dẫn."},{"key":"B","text":"Mượn máy tính của người khác để truy cập vào đường link."},{"key":"C","text":"Thận trọng xác minh thông tin trước khi đưa ra quyết định."},{"key":"D","text":"Chuyển tiếp Email cho bạn bè để cùng biết thông tin."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES (
    'edab33ee-e813-444d-abab-d7b0d2a4e8f6'::uuid,
    '{"answer":"C"}'::jsonb,
    $EXP$Email trúng thưởng kèm link lạ rất có thể là tấn công lừa đảo (phishing); cần **thận trọng xác minh nguồn tin** qua kênh chính thức trước khi hành động.$EXP$
  )
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  -- [2025-0504-q16] 12-F (mcq)
  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '299dd712-d823-4317-a99c-0c4fe051aa80'::uuid, v_12f, NULL, 'mcq', 'hieu', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi chính thức TN THPT 2025 – Bộ GD&ĐT (Mã 0504, Câu 16)

Đoạn mã CSS nào sau đây thiết lập đường viền có độ dày 5 pixel và kiểu nét liền đậm bao quanh các đối tượng nội dung khi hiển thị trên trình duyệt?$QMD$,
    '[{"key":"A","text":"p.border {border-width: 5px; border-style: dashed;}"},{"key":"B","text":"p {border-width: 5px; border-style: double;}"},{"key":"C","text":"p {border-width: 5px; border-style: solid;}"},{"key":"D","text":"p.border {border-width: 5px; border-style: groove;}"}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES (
    '299dd712-d823-4317-a99c-0c4fe051aa80'::uuid,
    '{"answer":"C"}'::jsonb,
    $EXP$Đường viền nét liền trong CSS là `border-style: solid;`, độ dày `border-width: 5px;`, áp dụng cho bộ chọn thẻ `p`.$EXP$
  )
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  -- [2025-0504-q17] 10-F (mcq)
  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'c1abbe39-fac0-4041-a8fc-1a9811bc347d'::uuid, v_10f, NULL, 'mcq', 'van_dung', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi chính thức TN THPT 2025 – Bộ GD&ĐT (Mã 0504, Câu 17)

Tìm hiểu đoạn chương trình viết bằng Python sau:

```python
1  s = "DOI_MOI_SANG_TAO"
2  x = 6
3  for i in range(5, 8):
4      if i % 2 == 0: x = x * 3
5      else: x = x // 2
6  print(s[x])
```

Sau khi thực hiện đoạn chương trình trên, kí tự nào sau đây được hiển thị trên màn hình?$QMD$,
    '[{"key":"A","text":"T"},{"key":"B","text":"M"},{"key":"C","text":"S"},{"key":"D","text":"N"}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES (
    'c1abbe39-fac0-4041-a8fc-1a9811bc347d'::uuid,
    '{"answer":"B"}'::jsonb,
    $EXP$`range(5, 8)` chạy qua `i = 5, 6, 7`:
- `i = 5` (lẻ): `x = 6 // 2 = 3`.
- `i = 6` (chẵn): `x = 3 * 3 = 9`.
- `i = 7` (lẻ): `x = 9 // 2 = 4`.
- Chuỗi `s = "DOI_MOI_SANG_TAO"`: `0:D, 1:O, 2:I, 3:_, 4:M` → `s[4]` là **M**.$EXP$
  )
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  -- [2025-0504-q18] 12-F (mcq)
  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '70b502c9-b9ca-4b25-ac6d-e7a14e019e41'::uuid, v_12f, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi chính thức TN THPT 2025 – Bộ GD&ĐT (Mã 0504, Câu 18)

Thẻ HTML nào sau đây được dùng để chèn tệp ảnh vào trang web?$QMD$,
    '[{"key":"A","text":"<img>"},{"key":"B","text":"<p>"},{"key":"C","text":"<ol>"},{"key":"D","text":"<i>"}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES (
    '70b502c9-b9ca-4b25-ac6d-e7a14e019e41'::uuid,
    '{"answer":"A"}'::jsonb,
    $EXP$Thẻ rỗng `<img>` (cùng thuộc tính `src`, `alt`) dùng để chèn tệp ảnh vào trang web.$EXP$
  )
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  -- [2025-0504-q19] 10-F (mcq)
  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '1736c0a4-65a4-4877-ad03-f45ca7928a29'::uuid, v_10f, NULL, 'mcq', 'hieu', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi chính thức TN THPT 2025 – Bộ GD&ĐT (Mã 0504, Câu 19)

Tìm hiểu đoạn chương trình viết bằng Python sau:

```python
1  n, i, S = 11, 7, 0
2  while i < n:
3      S = S + i
4      i = i + 2
5  print(S)
```

Phương án nào sau đây chỉ ra đúng số lần lặp của câu lệnh `while` ở Dòng 2?$QMD$,
    '[{"key":"A","text":"2."},{"key":"B","text":"0."},{"key":"C","text":"1."},{"key":"D","text":"3."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES (
    '1736c0a4-65a4-4877-ad03-f45ca7928a29'::uuid,
    '{"answer":"A"}'::jsonb,
    $EXP$Ban đầu `i = 7, n = 11`:
- Lần 1: `7 < 11` (Đúng) → `S = 7, i = 9`.
- Lần 2: `9 < 11` (Đúng) → `S = 16, i = 11`.
- Tiếp theo `11 < 11` (Sai) → dừng. Tổng cộng lặp **2 lần**.$EXP$
  )
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  -- [2025-0504-q20] 12-F (mcq)
  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '7859e24b-80df-4334-aa4c-29a3f3b0ac4b'::uuid, v_12f, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi chính thức TN THPT 2025 – Bộ GD&ĐT (Mã 0504, Câu 20)

Trong các phần tử HTML sau, phần tử nào chứa các phần tử còn lại?$QMD$,
    '[{"key":"A","text":"style"},{"key":"B","text":"body"},{"key":"C","text":"html"},{"key":"D","text":"head"}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES (
    '7859e24b-80df-4334-aa4c-29a3f3b0ac4b'::uuid,
    '{"answer":"C"}'::jsonb,
    $EXP$Phần tử gốc `<html>` bao ngoài toàn bộ tài liệu HTML, chứa cả `<head>` (bên trong có `<style>`) và `<body>`.$EXP$
  )
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  -- [2025-0504-q21] 12-F (mcq)
  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '0e5950c1-d85b-4aff-a3be-016f17641b8b'::uuid, v_12f, NULL, 'mcq', 'hieu', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi chính thức TN THPT 2025 – Bộ GD&ĐT (Mã 0504, Câu 21)

Cho đoạn mã HTML sau:

```html
<table border="1" width="50%" height="30%">
  <tr> <th> </th> <th> </th> <th> </th> </tr>
  <tr> <td> </td> <td> </td> <td> </td> </tr>
  <tr> <td> </td> <td> </td> <td> </td> </tr>
</table>
```

Phương án nào sau đây nêu đúng số lượng hàng và cột của một bảng được tạo bởi đoạn mã trên?$QMD$,
    '[{"key":"A","text":"2 hàng, 3 cột."},{"key":"B","text":"3 hàng, 3 cột."},{"key":"C","text":"3 hàng, 1 cột."},{"key":"D","text":"3 hàng, 2 cột."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES (
    '0e5950c1-d85b-4aff-a3be-016f17641b8b'::uuid,
    '{"answer":"B"}'::jsonb,
    $EXP$Có 3 cặp `<tr>...</tr>` (3 hàng) và mỗi hàng có 3 ô (`<th>` hoặc `<td>`), do đó bảng có **3 hàng, 3 cột**.$EXP$
  )
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  -- [2025-0504-q22] 12-B (mcq)
  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '38b4cedb-ae33-459a-ab94-1545fad2a7b2'::uuid, v_12b, NULL, 'mcq', 'hieu', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi chính thức TN THPT 2025 – Bộ GD&ĐT (Mã 0504, Câu 22)

Trong một mạng LAN có máy tính X được kết nối trực tiếp với máy in qua dây cáp. Để tất cả các máy tính trong mạng sử dụng được máy in này, công việc nào sau đây **không** nhất thiết phải thực hiện?$QMD$,
    '[{"key":"A","text":"Chia sẻ quyền truy cập máy in qua mạng trên máy tính X."},{"key":"B","text":"Cài đặt trình điều khiển máy in cho máy tính X."},{"key":"C","text":"Chia sẻ thư mục chứa trình điều khiển máy in trên máy tính X."},{"key":"D","text":"Cài đặt máy in (đã được máy tính X chia sẻ) cho các máy tính còn lại."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES (
    '38b4cedb-ae33-459a-ab94-1545fad2a7b2'::uuid,
    '{"answer":"C"}'::jsonb,
    $EXP$Để chia sẻ máy in trong LAN, chỉ cần cài driver & bật chia sẻ máy in trên máy X, rồi kết nối/cài máy in mạng đó ở các máy còn lại — **không nhất thiết phải chia sẻ thư mục chứa driver**.$EXP$
  )
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  -- [2025-0504-q23] 12-F (mcq)
  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '21616ecf-d92e-4402-a102-dd70035cbc2c'::uuid, v_12f, NULL, 'mcq', 'hieu', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi chính thức TN THPT 2025 – Bộ GD&ĐT (Mã 0504, Câu 23)

Đoạn mã HTML nào sau đây được dùng để tạo một danh sách có thứ tự là chữ số La Mã bắt đầu từ II?$QMD$,
    '[{"key":"A","text":"<ol type=\"1\" start=\"II\"> <li> Mục A </li> <li> Mục B </li> </ol>"},{"key":"B","text":"<ol type=\"I\" start=\"2\"> <li> Mục A </li> <li> Mục B </li> </ol>"},{"key":"C","text":"<ol type=\"I\" start=\"II\"> <li> Mục A </li> <li> Mục B </li> </ol>"},{"key":"D","text":"<ol style=\"I\" begin=\"2\"> <li> Mục A </li> <li> Mục B </li> </ol>"}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES (
    '21616ecf-d92e-4402-a102-dd70035cbc2c'::uuid,
    '{"answer":"B"}'::jsonb,
    $EXP$Thuộc tính `type="I"` quy định số La Mã in hoa, còn thuộc tính `start` **luôn nhận giá trị số nguyên** (`start="2"` tương ứng bắt đầu từ II).$EXP$
  )
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  -- [2025-0504-q24] 12-A (mcq)
  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '12369c11-5c4a-4695-a1b6-af18a0e5cd2e'::uuid, v_12a, NULL, 'mcq', 'hieu', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi chính thức TN THPT 2025 – Bộ GD&ĐT (Mã 0504, Câu 24)

Trí tuệ nhân tạo có thể gây ra khó khăn đối với công việc nào sau đây của giáo viên?$QMD$,
    '[{"key":"A","text":"Tìm hướng tiếp cận hiệu quả và thú vị cho việc tổ chức dạy học trên lớp."},{"key":"B","text":"Chuẩn bị hình ảnh và video minh họa cho các bài giảng trên lớp."},{"key":"C","text":"Đánh giá mức độ đóng góp của học sinh thông qua sản phẩm học tập."},{"key":"D","text":"Mở rộng và đào sâu kiến thức trong quá trình nâng cao chuyên môn."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES (
    '12369c11-5c4a-4695-a1b6-af18a0e5cd2e'::uuid,
    '{"answer":"C"}'::jsonb,
    $EXP$Khi học sinh có thể dùng AI tạo bài luận, mã nguồn hoặc sản phẩm học tập, giáo viên gặp khó khăn trong việc **đánh giá chính xác mức độ tự lực và đóng góp thực sự của học sinh**.$EXP$
  )
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  -- [2025-0505-tf01] 12-B (true_false)
  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'e8db3849-0bf9-4c96-aaab-9d737878d77a'::uuid, v_12b, NULL, 'true_false_group', 'van_dung', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi chính thức TN THPT 2025 – Bộ GD&ĐT (Mã 0505, Phần II - Câu 1)

Tòa nhà của một công ty có một số phòng làm việc. Mỗi phòng có không quá 10 máy tính, được kết nối với nhau thông qua Switch tạo thành một mạng LAN. Công ty cần kết nối các mạng LAN này với nhau để tạo thành một mạng cục bộ duy nhất. Sau khi thảo luận, một số nhân viên của công ty đưa ra các nhận định sau:$QMD$,
    '[{"key":"a","text":"Mạng cục bộ của công ty là mạng WAN."},{"key":"b","text":"Có thể sử dụng Switch loại 16 cổng để kết nối các máy tính trong mỗi phòng làm việc."},{"key":"c","text":"Để máy tính trong các phòng làm việc truy cập được Internet thì chỉ cần lắp đặt thêm một Modem mà không cần phải đăng ký với nhà cung cấp dịch vụ Internet."},{"key":"d","text":"Để các nhân viên có thể sử dụng điện thoại thông minh kết nối được vào mạng cục bộ của công ty qua Wi-Fi, có thể lắp đặt cho mỗi phòng một Access Point và kết nối thiết bị này với Switch ở phòng đó."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES (
    'e8db3849-0bf9-4c96-aaab-9d737878d77a'::uuid,
    '{"a":false,"b":true,"c":false,"d":true}'::jsonb,
    $EXP$- **a) Sai:** Mạng cục bộ trong phạm vi một tòa nhà là mạng **LAN**, không phải WAN.
- **b) Đúng:** Mỗi phòng có tối đa 10 máy tính, Switch 16 cổng đủ đáp ứng (còn dư cổng để nối liên kết lên Switch trung tâm/AP).
- **c) Sai:** Muốn truy cập Internet bắt buộc phải đăng ký dịch vụ với nhà cung cấp dịch vụ Internet (ISP).
- **d) Đúng:** Lắp Access Point nối vào Switch sẽ phát sóng Wi-Fi cho điện thoại truy cập vào mạng LAN của công ty.$EXP$
  )
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  -- [2025-0505-tf02] 11-F (true_false)
  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '4ab9e0df-000d-4b91-aa6a-a120e01c2ed3'::uuid, v_11f, NULL, 'true_false_group', 'van_dung', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi chính thức TN THPT 2025 – Bộ GD&ĐT (Mã 0505, Phần II - Câu 2)

Dữ liệu về dân số nước ta từ năm 2019 đến năm 2023 có trong niên giám số liệu thống kê của Tổng cục thống kê. Để lưu trữ và khai thác dữ liệu về dân số hằng năm theo từng khu vực, có thể tạo cơ sở dữ liệu với các bảng sau:
- **KHUVUC**(`maKV`, `tenKV`): lưu thông tin mã khu vực và tên khu vực; mỗi khu vực có một mã khu vực duy nhất.
- **TINH**(`maTinh`, `maKV`, `tenTinh`): lưu thông tin mã tỉnh, mã khu vực và tên tỉnh; mỗi tỉnh chỉ thuộc về một khu vực và mỗi khu vực có thể có nhiều tỉnh.
- **DANSO**(`maTinh`, `nam`, `danSoTB`): lưu thông tin mã tỉnh, năm và dân số trung bình của năm.

Sau khi tìm hiểu cơ sở dữ liệu trên, một số học sinh đưa ra các ý kiến sau:$QMD$,
    '[{"key":"a","text":"Trường maKV là khóa ngoài của bảng KHUVUC."},{"key":"b","text":"Nhóm hai trường maTinh và nam là khóa chính của bảng DANSO."},{"key":"c","text":"Chỉ cần liên kết hai bảng TINH và DANSO theo khóa maTinh là có thể kết xuất được thông tin đầy đủ gồm: tên tỉnh, tên khu vực, năm và dân số trung bình của năm."},{"key":"d","text":"Để đưa ra được thông tin gồm tên tỉnh, năm và dân số trung bình của năm 2020, có thể thực hiện câu truy vấn với các thành phần: Các bảng và trường được chọn: TINH.tenTinh, DANSO.nam, DANSO.danSoTB; Các bảng liên kết: TINH liên kết DANSO qua khóa maTinh; Điều kiện: DANSO.nam = 2020."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES (
    '4ab9e0df-000d-4b91-aa6a-a120e01c2ed3'::uuid,
    '{"a":false,"b":true,"c":false,"d":true}'::jsonb,
    $EXP$- **a) Sai:** `maKV` là **khóa chính** của bảng `KHUVUC` (chỉ là khóa ngoài ở bảng `TINH`).
- **b) Đúng:** Mỗi tỉnh có số liệu dân số theo từng năm nên cặp `(maTinh, nam)` xác định duy nhất mỗi bản ghi trong `DANSO`.
- **c) Sai:** Muốn lấy `tenKV` (tên khu vực) phải liên kết thêm bảng `KHUVUC` qua `maKV`.
- **d) Đúng:** Đầy đủ trường chọn, liên kết `TINH`–`DANSO` qua `maTinh` và điều kiện lọc `DANSO.nam = 2020`.$EXP$
  )
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  -- [2025-0505-tf03] 12-F-CS (true_false)
  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '9a111307-0437-4605-aa71-c27a0a1112cb'::uuid, v_12f_cs, NULL, 'true_false_group', 'van_dung', 'cs',
    $QMD$> 🏛️ **Nguồn:** Đề thi chính thức TN THPT 2025 – Bộ GD&ĐT (Mã 0505, Phần II - Câu 3, Định hướng KHMT)

Hội chứng FOMO (Fear of Missing Out) là cảm giác lo âu, tiếc nuối khi nghĩ mình đang bỏ qua một điều gì đó thú vị. Một công ty lên kế hoạch xây dựng hệ thống trí tuệ nhân tạo để dự đoán khả năng mắc Hội chứng bằng cách tạo bảng câu hỏi và thu thập dữ liệu khảo sát từ hơn 10 000 người làm dữ liệu huấn luyện (tỉ lệ mắc Hội chứng là 35% và chưa mắc là 65%). Khi thảo luận, một số nhân viên đưa ra các nhận định sau:$QMD$,
    '[{"key":"a","text":"Thông tin mắc và chưa mắc Hội chứng của mỗi người có thể được sử dụng làm nhãn của dữ liệu huấn luyện mô hình."},{"key":"b","text":"Không cần sử dụng các phương pháp tiền xử lý để làm sạch tập dữ liệu đã thu thập nói trên trước khi đưa vào huấn luyện mô hình."},{"key":"c","text":"Mô hình học máy phù hợp nhất được sử dụng để xây dựng hệ thống dự đoán trong tình huống này là mô hình Học có giám sát."},{"key":"d","text":"Khi xuất hiện biểu hiện lo âu, tiếc nuối, người ta chỉ cần sử dụng hệ thống dự đoán của công ty nói trên để biết được chính xác mình có mắc Hội chứng hay không."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES (
    '9a111307-0437-4605-aa71-c27a0a1112cb'::uuid,
    '{"a":true,"b":false,"c":true,"d":false}'::jsonb,
    $EXP$- **a) Đúng:** Trạng thái "mắc" / "chưa mắc" chính là nhãn phân lớp nhị phân của dữ liệu huấn luyện.
- **b) Sai:** Dữ liệu khảo sát thực tế luôn có nhiễu, thiếu giá trị, bất thường nên bắt buộc phải tiền xử lý, làm sạch trước khi huấn luyện.
- **c) Đúng:** Dữ liệu đã được gán nhãn đầu ra nên bài toán thuộc **Học có giám sát (Supervised Learning)**.
- **d) Sai:** Mô hình AI chỉ mang tính dự đoán tham khảo theo xác suất, không khẳng định chính xác tuyệt đối thay chuyên gia tâm lí/y tế.$EXP$
  )
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  -- [2025-0505-tf04] 11-F-CS (true_false)
  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'f7492cd4-7b49-4150-af08-7ade403cc64b'::uuid, v_11f_cs, NULL, 'true_false_group', 'van_dung', 'cs',
    $QMD$> 🏛️ **Nguồn:** Đề thi chính thức TN THPT 2025 – Bộ GD&ĐT (Mã 0505, Phần II - Câu 4, Định hướng KHMT)

Cho hàm sau viết bằng ngôn ngữ lập trình Python (với `A` là mảng gồm `n` số):

```python
1  def F(A, n):
2      for i in range(1, n):
3          x = A[i]
4          j = i - 1
5          while j >= 0 and A[j] > x:
6              A[j + 1] = A[j]
7              j = j - 1
8          A[j + 1] = x
9      return (A[n // 2] + A[n - 1]) / 2
```

Sau khi tìm hiểu hàm trên, một số bạn học sinh nêu các ý kiến sau:$QMD$,
    '[{"key":"a","text":"Mảng A biểu diễn cấu trúc dữ liệu ngăn xếp (Stack)."},{"key":"b","text":"Nếu dữ liệu đầu vào là mảng A gồm n phần tử đã được sắp xếp theo chiều không giảm thì các câu lệnh tại Dòng 6 và Dòng 7 được thực hiện n lần."},{"key":"c","text":"Nếu dữ liệu đầu vào là n = 6 và mảng A là (6, 4, 2, 1, 3, 5) thì sau khi câu lệnh for tại Dòng 2 thực hiện lần lặp thứ 2, giá trị của mảng A là (2, 4, 6, 1, 3, 5)."},{"key":"d","text":"Nếu dữ liệu đầu vào là n = 7 và mảng A là (8, 6, 4, 2, 3, 5, 7) thì hàm trả về giá trị 6.5."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES (
    'f7492cd4-7b49-4150-af08-7ade403cc64b'::uuid,
    '{"a":false,"b":false,"c":true,"d":true}'::jsonb,
    $EXP$Hàm `F(A, n)` cài đặt thuật toán **Sắp xếp chèn (Insertion Sort)** tăng dần rồi trả về `(A[n // 2] + A[n - 1]) / 2`:
- **a) Sai:** `A` là mảng/danh sách thông thường truy cập theo chỉ số, không phải ngăn xếp (LIFO).
- **b) Sai:** Khi mảng đã sắp xếp không giảm, điều kiện `A[j] > x` luôn sai nên Dòng 6 và Dòng 7 chạy **0 lần**.
- **c) Đúng:** Lần lặp 1 (`i = 1`, chèn 4) → `(4, 6, 2, 1, 3, 5)`; lần lặp 2 (`i = 2`, chèn 2) → `(2, 4, 6, 1, 3, 5)`.
- **d) Đúng:** Sau sắp xếp `A = (2, 3, 4, 5, 6, 7, 8)`. Với `n = 7`: `A[7 // 2] = A[3] = 5`, `A[6] = 8` → `(5 + 8) / 2 = 6.5`.$EXP$
  )
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  -- [2025-0505-tf05] 12-F-ICT (true_false)
  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '933b09b8-cf56-49d5-ad69-6726bd5f5f21'::uuid, v_12f_ict, NULL, 'true_false_group', 'van_dung', 'ict',
    $QMD$> 🏛️ **Nguồn:** Đề thi chính thức TN THPT 2025 – Bộ GD&ĐT (Mã 0505, Phần II - Câu 5, Định hướng THƯD)

Một trường phổ thông muốn sử dụng một phần mềm để xây dựng một website đưa thông tin về hoạt động của các câu lạc bộ (CLB) trong nhà trường. Website có cấu trúc: Phần đầu trang chứa hình ảnh logo của trường; thanh banner chứa hình ảnh về hoạt động của các CLB; thanh điều hướng gồm ba mục chính Giới thiệu, Hoạt động và Các sự kiện. Ứng với mỗi mục chính sẽ có các mục con có nhãn là tên các CLB và chứa liên kết đến trang web của CLB tương ứng. Một số bạn học sinh đưa ra ý kiến như sau:$QMD$,
    '[{"key":"a","text":"Phần mềm tạo trang web có sẵn mẫu bố cục trang web để thiết kế các phần cho website của trường."},{"key":"b","text":"Phần mềm tạo trang web cho phép thay thế ảnh có sẵn của mẫu bằng ảnh về hoạt động của các CLB."},{"key":"c","text":"Các mục con có nhãn là tên các CLB bắt buộc phải hiển thị trên thanh điều hướng của trang chủ."},{"key":"d","text":"Để có thể xem được video về hoạt động của các CLB trên website, phải đồng thời thực hiện hai việc: tải video lên máy chủ chứa trang web và nhúng liên kết tới video đó trên YouTube."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES (
    '933b09b8-cf56-49d5-ad69-6726bd5f5f21'::uuid,
    '{"a":true,"b":true,"c":false,"d":false}'::jsonb,
    $EXP$- **a) Đúng:** Các phần mềm tạo trang web đều cung cấp thư viện mẫu bố cục (template) dựng sẵn.
- **b) Đúng:** Người dùng dễ dàng thay ảnh mẫu bằng ảnh thực tế của các CLB.
- **c) Sai:** Các mục con thường ẩn trong menu thả xuống (dropdown) hoặc trang con, không bắt buộc lúc nào cũng hiện trực tiếp trên thanh điều hướng.
- **d) Sai:** Chỉ cần tải video lên YouTube rồi nhúng liên kết (embed), không cần tải đồng thời lên máy chủ web.$EXP$
  )
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  -- [2025-0505-tf06] 11-F-ICT (true_false)
  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '901a1258-1d68-470f-a29d-ce10a5ff8751'::uuid, v_11f_ict, NULL, 'true_false_group', 'van_dung', 'ict',
    $QMD$> 🏛️ **Nguồn:** Đề thi chính thức TN THPT 2025 – Bộ GD&ĐT (Mã 0505, Phần II - Câu 6, Định hướng THƯD)

Trong niên giám số liệu thống kê có dữ liệu từ năm 2019 đến năm 2023 về tổng vốn đăng kí đầu tư trực tiếp nước ngoài (FDI) theo địa phương. Cần tạo cơ sở dữ liệu với các bảng sau:
- **KHUVUC**(`maKV`, `tenKV`): lưu mã khu vực và tên khu vực; mỗi khu vực có một mã duy nhất.
- **DIAPHUONG**(`maDP`, `tenDP`, `maKV`): lưu mã địa phương, tên địa phương và mã khu vực; mỗi địa phương chỉ thuộc một khu vực.
- **DAUTU**(`maDP`, `nam`, `tongVon`): lưu mã địa phương, năm và tổng vốn đăng kí đầu tư theo địa phương trong năm.

Một số bạn học sinh đưa ra các nhận xét sau:$QMD$,
    '[{"key":"a","text":"Phần mềm bảng tính có thể lưu trữ cơ sở dữ liệu đã nêu trong một trang tính duy nhất gồm các cột: maKV, tenKV, maDP, tenDP, nam, tongVon."},{"key":"b","text":"Khi tạo bảng DAUTU trong phần mềm quản trị cơ sở dữ liệu, chọn trường maDP rồi thiết lập trường này làm khóa chính của bảng."},{"key":"c","text":"Trong phần mềm quản trị cơ sở dữ liệu, mối quan hệ của 3 bảng đã cho được thiết lập dựa trên việc liên kết từ bảng KHUVUC đến bảng DIAPHUONG và liên kết từ bảng KHUVUC đến bảng DAUTU."},{"key":"d","text":"Để đưa ra thông tin gồm tên khu vực, tên địa phương, năm và tổng vốn đăng kí đầu tư theo địa phương trong năm, có thể thực hiện truy vấn SQL: SELECT KHUVUC.tenKV, DIAPHUONG.tenDP, DAUTU.nam, DAUTU.tongVon FROM KHUVUC INNER JOIN (DIAPHUONG INNER JOIN DAUTU ON DIAPHUONG.maDP = DAUTU.maDP) ON KHUVUC.maKV = DIAPHUONG.maKV"}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES (
    '901a1258-1d68-470f-a29d-ce10a5ff8751'::uuid,
    '{"a":true,"b":false,"c":false,"d":true}'::jsonb,
    $EXP$- **a) Đúng:** Bảng tính (như Excel) vẫn có thể lưu phẳng toàn bộ 6 cột trên một trang tính duy nhất (dù sẽ dư thừa dữ liệu).
- **b) Sai:** Trong `DAUTU`, một địa phương có số liệu của nhiều năm (2019–2023), nên khóa chính phải là khóa kết hợp `(maDP, nam)`.
- **c) Sai:** Mối quan hệ đúng là `KHUVUC` → `DIAPHUONG` (qua `maKV`) và `DIAPHUONG` → `DAUTU` (qua `maDP`), không có liên kết trực tiếp giữa `KHUVUC` và `DAUTU`.
- **d) Đúng:** Câu lệnh SQL kết nối đúng 3 bảng qua `maDP` và `maKV`, chọn đúng 4 cột yêu cầu.$EXP$
  )
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  -- [2025-0504-tf01] 12-B (true_false)
  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'e9af7a61-910c-4c71-ab27-aa4d8cdcff86'::uuid, v_12b, NULL, 'true_false_group', 'van_dung', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi chính thức TN THPT 2025 – Bộ GD&ĐT (Mã 0504, Phần II - Câu 1)

Một gia đình chuyển đến căn nhà mới có bốn tầng. Họ được nhà cung cấp dịch vụ viễn thông lắp đặt một Modem để sử dụng Internet trong nhà. Các thành viên trong gia đình thường sử dụng điện thoại thông minh để truy cập Internet, tuy nhiên, tín hiệu Internet không ổn định tại một số phòng. Hơn nữa, gia đình còn có nhu cầu sử dụng Internet trên các máy tính để bàn không có chức năng kết nối mạng không dây. Các thành viên đưa ra các ý kiến sau:$QMD$,
    '[{"key":"a","text":"Việc truy cập Internet bằng điện thoại thông minh mà không dùng dữ liệu mạng di động chứng tỏ Modem của gia đình đã được tích hợp chức năng phát Wi-Fi."},{"key":"b","text":"Để tránh tình trạng tín hiệu Internet không ổn định trong một số phòng, có thể dùng thêm Access Point để kết nối với Modem và đặt Access Point này ở vị trí gần các phòng đó."},{"key":"c","text":"Nếu gia đình muốn sử dụng Internet bằng máy tính để bàn thì cách đơn giản nhất là dùng cáp mạng để kết nối giữa máy tính đó với Modem."},{"key":"d","text":"Để tất cả các máy tính để bàn truy cập được Internet, gia đình cần kết nối các máy tính đó với nhau thông qua một Switch nhưng không kết nối Switch với Modem."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES (
    'e9af7a61-910c-4c71-ab27-aa4d8cdcff86'::uuid,
    '{"a":true,"b":true,"c":true,"d":false}'::jsonb,
    $EXP$- **a) Đúng:** Điện thoại truy cập Internet tại nhà mà không dùng 4G/5G chứng tỏ Modem nhà mạng đã tích hợp bộ phát Wi-Fi (Modem-Router Wi-Fi).
- **b) Đúng:** Nối thêm Access Point vào Modem và đặt gần khu vực sóng yếu giúp mở rộng vùng phủ Wi-Fi ổn định.
- **c) Đúng:** Máy tính để bàn không có Wi-Fi kết nối trực tiếp vào cổng LAN của Modem bằng cáp mạng là cách đơn giản nhất.
- **d) Sai:** Nếu Switch không nối với Modem thì các máy tính để bàn chỉ liên lạc nội bộ với nhau, không thể ra Internet.$EXP$
  )
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  -- [2025-0504-tf02] 11-F (true_false)
  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '487206df-d87b-4577-a095-f66e729cd507'::uuid, v_11f, NULL, 'true_false_group', 'van_dung', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi chính thức TN THPT 2025 – Bộ GD&ĐT (Mã 0504, Phần II - Câu 2)

Dữ liệu về thời tiết ở nước ta từ năm 2019 đến năm 2023 được thu thập từ các trạm quan trắc đặt tại nhiều địa điểm khác nhau. Để lưu trữ và khai thác, có thể tạo cơ sở dữ liệu với các bảng sau:
- **TRAM**(`maTram`, `tenTram`): lưu mã trạm quan trắc và tên trạm quan trắc; mỗi trạm có một mã duy nhất.
- **MUA**(`maTram`, `nam`, `thang`, `luongMua`): lưu mã trạm quan trắc, năm, tháng và lượng mưa của tháng trong năm.
- **NHIETDO**(`maTram`, `nam`, `nhietDoTB`): lưu mã trạm quan trắc, năm và nhiệt độ trung bình của năm.

Một số bạn học sinh đưa ra các nhận xét sau:$QMD$,
    '[{"key":"a","text":"Trường maTram là khóa chính của bảng TRAM."},{"key":"b","text":"Nhóm hai trường maTram và nam là khóa chính của bảng MUA."},{"key":"c","text":"Chỉ cần liên kết hai bảng TRAM và MUA theo khóa maTram là có thể kết xuất được thông tin gồm: tên trạm quan trắc, năm, tháng và lượng mưa của tháng trong năm."},{"key":"d","text":"Để đưa ra được thông tin gồm tên trạm quan trắc, năm và nhiệt độ trung bình của năm 2020, cần thực hiện câu truy vấn với: Các bảng và trường chọn: TRAM.tenTram, NHIETDO.nam, NHIETDO.nhietDoTB; Các bảng liên kết: TRAM liên kết MUA qua khóa maTram; Điều kiện: NHIETDO.nam = 2020."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES (
    '487206df-d87b-4577-a095-f66e729cd507'::uuid,
    '{"a":true,"b":false,"c":true,"d":false}'::jsonb,
    $EXP$- **a) Đúng:** Mỗi trạm quan trắc có một `maTram` duy nhất nên `maTram` là khóa chính của `TRAM`.
- **b) Sai:** Bảng `MUA` lưu theo từng **tháng** trong năm, nên khóa chính phải là bộ ba `(maTram, nam, thang)`.
- **c) Đúng:** Hai bảng `TRAM` và `MUA` đã chứa đủ 4 trường `tenTram`, `nam`, `thang`, `luongMua` và liên kết qua `maTram`.
- **d) Sai:** Phần liên kết ghi nhầm là `TRAM liên kết MUA` — muốn lấy dữ liệu nhiệt độ phải liên kết `TRAM` với `NHIETDO` qua `maTram`.$EXP$
  )
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  -- [2025-0504-tf03] 12-F-CS (true_false)
  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '051086d1-3b60-443c-adf8-caf047295675'::uuid, v_12f_cs, NULL, 'true_false_group', 'van_dung', 'cs',
    $QMD$> 🏛️ **Nguồn:** Đề thi chính thức TN THPT 2025 – Bộ GD&ĐT (Mã 0504, Phần II - Câu 3, Định hướng KHMT)

Một quỹ đầu tư (Quỹ) muốn xây dựng mô hình học máy để tự động hóa việc ra quyết định mua hoặc bán cổ phiếu. Quỹ tổng hợp các tin tức báo chí và bài đăng mạng xã hội liên quan đến các công ty niêm yết. Mỗi mẫu dữ liệu được gán nhãn là “tích cực” hoặc “tiêu cực”, sau đó tổng hợp để huấn luyện mô hình hỗ trợ quyết định mua/bán. Một số nhân sự của Quỹ đưa ra các nhận định sau:$QMD$,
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
  VALUES (
    '051086d1-3b60-443c-adf8-caf047295675'::uuid,
    '{"a":true,"b":false,"c":false,"d":true}'::jsonb,
    $EXP$- **a) Đúng:** Phân tích cảm xúc (tích cực/tiêu cực) của tin tức, bài đăng thuộc khả năng hiểu ngôn ngữ tự nhiên (NLP).
- **b) Sai:** Dữ liệu đã được gán nhãn “tích cực” / “tiêu cực” nên phải dùng **Học có giám sát (Supervised Learning)**.
- **c) Sai:** Phải tách dữ liệu thành tập huấn luyện (train) và tập kiểm thử/đánh giá (test), không dùng 100% dữ liệu để huấn luyện.
- **d) Đúng:** Hiệu quả ứng dụng thực tế của mô hình đầu tư có thể được đánh giá qua lợi nhuận giao dịch thực tế.$EXP$
  )
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  -- [2025-0504-tf04] 11-F-CS (true_false)
  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '1484f930-99c7-4786-a8dd-760b166588f2'::uuid, v_11f_cs, NULL, 'true_false_group', 'van_dung', 'cs',
    $QMD$> 🏛️ **Nguồn:** Đề thi chính thức TN THPT 2025 – Bộ GD&ĐT (Mã 0504, Phần II - Câu 4, Định hướng KHMT)

Cho hàm sau viết bằng ngôn ngữ lập trình Python (với `A` là mảng gồm `n` số):

```python
1  def F(A, n):
2      for i in range(1, n):
3          x = A[i]
4          j = i - 1
5          while j >= 0 and A[j] > x:
6              A[j + 1] = A[j]
7              j = j - 1
8          A[j + 1] = x
9      return (A[0] + A[n // 2]) / 2
```

Một số bạn học sinh đã nêu các ý kiến sau:$QMD$,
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
  VALUES (
    '1484f930-99c7-4786-a8dd-760b166588f2'::uuid,
    '{"a":false,"b":true,"c":false,"d":true}'::jsonb,
    $EXP$Hàm cài đặt **Sắp xếp chèn (Insertion Sort)** tăng dần rồi trả về `(A[0] + A[n // 2]) / 2`:
- **a) Sai:** `A` là mảng/danh sách truy cập ngẫu nhiên theo chỉ số, không phải hàng đợi (FIFO).
- **b) Đúng:** Mảng đã sắp xếp không giảm thì `A[j] > x` luôn sai → Dòng 6 và Dòng 7 chạy 0 lần.
- **c) Sai:** Lần lặp 1 (`i = 1`, chèn 7) → `(7, 9, 5, 2, 4, 6)`; lần lặp 2 (`i = 2`, chèn 5) → `(5, 7, 9, 2, 4, 6)` (còn `(2, 5, 7, 9, 4, 6)` là kết quả sau lần lặp thứ 3).
- **d) Đúng:** Mảng sau sắp xếp là `(2, 3, 4, 5, 6, 7, 8)`. Với `n = 7`: `A[0] = 2`, `A[3] = 5` → `(2 + 5) / 2 = 3.5`.$EXP$
  )
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  -- [2025-0504-tf05] 12-F-ICT (true_false)
  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'c7b575d6-270a-4886-a0b5-27ed17dc1820'::uuid, v_12f_ict, NULL, 'true_false_group', 'van_dung', 'ict',
    $QMD$> 🏛️ **Nguồn:** Đề thi chính thức TN THPT 2025 – Bộ GD&ĐT (Mã 0504, Phần II - Câu 5, Định hướng THƯD)

Câu lạc bộ (CLB) Tin học của một trường học cần tạo một trang web để quảng bá CLB trên Internet với các thông tin về lịch sinh hoạt, hình ảnh, video hoạt động và biểu mẫu đăng ký tham gia CLB. Ngoài ra, giao diện và bố cục của trang web phải được hiển thị hợp lý trên máy tính và điện thoại thông minh. Một số bạn học sinh đưa ra ý kiến:$QMD$,
    '[{"key":"a","text":"Phần mềm tạo trang web không hỗ trợ chức năng chèn biểu mẫu đăng ký tham gia CLB vào trang web."},{"key":"b","text":"Nếu muốn chèn ảnh banner của CLB vào trang web bằng phần mềm tạo trang web thì tệp ảnh đó phải có định dạng PNG."},{"key":"c","text":"Để đạt được yêu cầu đặt ra, nên chọn phần mềm tạo trang web có tính năng tùy biến giao diện và bố cục của trang web một cách hợp lý trên các máy tính và điện thoại thông minh."},{"key":"d","text":"Để hiển thị video trên trang web, có thể thực hiện theo hai bước sau: (1) Tải video lên YouTube, (2) Sao chép và nhúng đường liên kết đến video đã tải vào trang web."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES (
    'c7b575d6-270a-4886-a0b5-27ed17dc1820'::uuid,
    '{"a":false,"b":false,"c":true,"d":true}'::jsonb,
    $EXP$- **a) Sai:** Phần mềm tạo trang web có sẵn khối/công cụ chèn biểu mẫu hoặc nhúng Google Forms.
- **b) Sai:** Có thể chèn nhiều định dạng ảnh phổ biến (JPG/JPEG, PNG, WebP...), không bắt buộc PNG.
- **c) Đúng:** Tính năng thiết kế đáp ứng (responsive) đảm bảo hiển thị tốt trên cả máy tính lẫn điện thoại.
- **d) Đúng:** Tải video lên YouTube rồi nhúng liên kết vào trang web là cách chuẩn và tiết kiệm băng thông.$EXP$
  )
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  -- [2025-0504-tf06] 11-F-ICT (true_false)
  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'aea48e5f-f7f1-4121-ad20-2d89ab47f79e'::uuid, v_11f_ict, NULL, 'true_false_group', 'van_dung', 'ict',
    $QMD$> 🏛️ **Nguồn:** Đề thi chính thức TN THPT 2025 – Bộ GD&ĐT (Mã 0504, Phần II - Câu 6, Định hướng THƯD)

Trong niên giám số liệu thống kê của Tổng cục thống kê có dữ liệu từ năm 2019 đến năm 2023 về tổng số lao động của các doanh nghiệp đang hoạt động theo loại hình doanh nghiệp. Cần tạo cơ sở dữ liệu gồm các bảng sau:
- **NHOM**(`maNhom`, `tenNhom`): lưu mã nhóm và tên nhóm doanh nghiệp; mỗi nhóm có một mã duy nhất.
- **LOAI**(`maLoai`, `tenLoai`, `maNhom`): lưu mã loại hình, tên loại hình và mã nhóm; mỗi loại hình thuộc một nhóm.
- **LAODONG**(`maLoai`, `nam`, `soLaoDong`): lưu mã loại hình, năm, số lượng lao động trong năm.

Một số bạn học sinh đưa ra các nhận xét sau:$QMD$,
    '[{"key":"a","text":"Phần mềm bảng tính có thể lưu trữ cơ sở dữ liệu đã nêu trong một trang tính duy nhất gồm các cột: maNhom, tenNhom, maLoai, tenLoai, nam, soLaoDong."},{"key":"b","text":"Khi tạo bảng LAODONG trong phần mềm quản trị cơ sở dữ liệu, chọn maLoai và nam rồi thiết lập hai trường này làm khóa chính của bảng."},{"key":"c","text":"Trong phần mềm quản trị cơ sở dữ liệu, mối quan hệ của 3 bảng đã cho được thiết lập dựa trên việc liên kết từ bảng NHOM đến bảng LOAI và liên kết từ bảng NHOM đến bảng LAODONG."},{"key":"d","text":"Để đưa ra thông tin gồm tên nhóm doanh nghiệp, tên loại hình doanh nghiệp, năm và số lượng lao động năm 2022, thực hiện truy vấn sau: SELECT NHOM.tenNhom, LOAI.tenLoai, LAODONG.nam, LAODONG.soLaoDong FROM NHOM INNER JOIN LOAI ON NHOM.maNhom = LOAI.maNhom WHERE LAODONG.nam = 2022"}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES (
    'aea48e5f-f7f1-4121-ad20-2d89ab47f79e'::uuid,
    '{"a":true,"b":true,"c":false,"d":false}'::jsonb,
    $EXP$- **a) Đúng:** Bảng tính có thể lưu tất cả 6 cột trên một trang tính duy nhất.
- **b) Đúng:** Mỗi loại hình có số liệu theo từng năm nên khóa chính của `LAODONG` là khóa kết hợp `(maLoai, nam)`.
- **c) Sai:** Liên kết đúng là `NHOM` → `LOAI` (qua `maNhom`) và `LOAI` → `LAODONG` (qua `maLoai`), không có liên kết trực tiếp giữa `NHOM` và `LAODONG`.
- **d) Sai:** Mệnh đề `FROM` chỉ `INNER JOIN` bảng `NHOM` với `LOAI`, **thiếu liên kết với bảng `LAODONG`** trong khi `SELECT` và `WHERE` lại dùng cột của `LAODONG`.$EXP$
  )
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  -- [2026-l1-0505-q01] 11-F (mcq)
  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '648f752c-7869-455c-a3bb-4f9fa76de16d'::uuid, v_11f, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi chính thức TN THPT 2026 – Bộ GD&ĐT (Mã 0505, Câu 1)

Thành phần nào sau đây thuộc hệ cơ sở dữ liệu?$QMD$,
    '[{"key":"A","text":"Hệ quản trị cơ sở dữ liệu."},{"key":"B","text":"Tập hợp các trang tính."},{"key":"C","text":"Máy chủ dữ liệu của tổ chức."},{"key":"D","text":"Không gian lưu trữ đám mây."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES (
    '648f752c-7869-455c-a3bb-4f9fa76de16d'::uuid,
    '{"answer":"A"}'::jsonb,
    $EXP$Một **Hệ cơ sở dữ liệu** gồm 3 thành phần chính: Cơ sở dữ liệu (CSDL), **Hệ quản trị cơ sở dữ liệu (HQTCSDL)** và các phần mềm ứng dụng CSDL.$EXP$
  )
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  -- [2026-l1-0505-q02] 10-F (mcq)
  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '9a45b499-08fa-4187-a4ec-7feef98d1e65'::uuid, v_10f, NULL, 'mcq', 'van_dung', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi chính thức TN THPT 2026 – Bộ GD&ĐT (Mã 0505, Câu 2)

Tìm hiểu đoạn chương trình viết bằng Python sau:

```python
1  L = [2, 5, 4]
2  k, n, T = 1, 3, 0
3  for i in range(0, n):
4      for j in range(0, i + 1):
5          T = T + k * L[j]
6      k = -1 * k
```

Sau khi thực hiện đoạn chương trình trên, biến `T` có giá trị nào sau đây?$QMD$,
    '[{"key":"A","text":"-11."},{"key":"B","text":"-5."},{"key":"C","text":"6."},{"key":"D","text":"2."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES (
    '9a45b499-08fa-4187-a4ec-7feef98d1e65'::uuid,
    '{"answer":"C"}'::jsonb,
    $EXP$Theo từng vòng lặp `i`:
- `i = 0`, `k = 1`: cộng `L[0] = 2` → `T = 2`, sau đó `k = -1`.
- `i = 1`, `k = -1`: cộng `-(L[0] + L[1]) = -(2 + 5) = -7` → `T = 2 - 7 = -5`, sau đó `k = 1`.
- `i = 2`, `k = 1`: cộng `+(L[0] + L[1] + L[2]) = +(2 + 5 + 4) = +11` → `T = -5 + 11 = 6`.$EXP$
  )
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  -- [2026-l1-0505-q03] 12-A (mcq)
  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '9d37b605-a12b-4c22-a263-3ec18385099a'::uuid, v_12a, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi chính thức TN THPT 2026 – Bộ GD&ĐT (Mã 0505, Câu 3)

Hệ thống camera thông minh của một bãi gửi xe được trang bị khả năng nhận dạng biển số xe. Chức năng xử lí dữ liệu hình ảnh của camera này thuộc lĩnh vực nào sau đây của Trí tuệ nhân tạo?$QMD$,
    '[{"key":"A","text":"Điều khiển rô-bốt."},{"key":"B","text":"Xử lí ngôn ngữ tự nhiên."},{"key":"C","text":"Thị giác máy tính."},{"key":"D","text":"Xử lí tiếng nói."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES (
    '9d37b605-a12b-4c22-a263-3ec18385099a'::uuid,
    '{"answer":"C"}'::jsonb,
    $EXP$Nhận dạng biển số xe từ dữ liệu hình ảnh camera thuộc lĩnh vực **Thị giác máy tính (Computer Vision)**.$EXP$
  )
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  -- [2026-l1-0505-q04] 12-F (mcq)
  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '9657fc4a-cc1a-47cd-a4c3-6bd24f47420c'::uuid, v_12f, NULL, 'mcq', 'hieu', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi chính thức TN THPT 2026 – Bộ GD&ĐT (Mã 0505, Câu 4)

Cho đoạn mã HTML và CSS sau:

```html
<style> p {font-size: 25px; padding: 30px; margin: 20px;} </style>
<body> <p>Chúc em thi tốt!</p> </body>
```

Đoạn mã trên định dạng dòng chữ “Chúc em thi tốt!” với các thuộc tính **cỡ chữ, vùng lề, vùng đệm** tương ứng với các giá trị nào sau đây?$QMD$,
    '[{"key":"A","text":"20px, 30px, 25px."},{"key":"B","text":"25px, 20px, 30px."},{"key":"C","text":"30px, 20px, 25px."},{"key":"D","text":"25px, 30px, 20px."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES (
    '9657fc4a-cc1a-47cd-a4c3-6bd24f47420c'::uuid,
    '{"answer":"B"}'::jsonb,
    $EXP$Chú ý đúng thứ tự câu hỏi:
- **Cỡ chữ** (`font-size`) = `25px`
- **Vùng lề** (`margin`) = `20px`
- **Vùng đệm** (`padding`) = `30px`
→ Tương ứng là **25px, 20px, 30px**.$EXP$
  )
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  -- [2026-l1-0505-q05] 12-F (mcq)
  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '3f9ff7a8-8a4a-4a81-aebe-1df4dd2ae510'::uuid, v_12f, NULL, 'mcq', 'hieu', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi chính thức TN THPT 2026 – Bộ GD&ĐT (Mã 0505, Câu 5)

Đoạn mã CSS nào sau đây được áp dụng để định dạng đoạn văn bản theo cỡ chữ 20 pixel với đường viền bao quanh là các dấu chấm liền nhau màu đen?$QMD$,
    '[{"key":"A","text":"p{font-size: 20pt; border-style: solid;}"},{"key":"B","text":"p{font-size: 20px; border-style: solid;}"},{"key":"C","text":"p{font-size: 20pt; border-style: dotted;}"},{"key":"D","text":"p{font-size: 20px; border-style: dotted;}"}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES (
    '3f9ff7a8-8a4a-4a81-aebe-1df4dd2ae510'::uuid,
    '{"answer":"D"}'::jsonb,
    $EXP$Cỡ chữ 20 pixel viết là `font-size: 20px;` (không phải `pt`), đường viền dạng dấu chấm là `border-style: dotted;` (mặc định màu viền theo màu chữ là đen).$EXP$
  )
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  -- [2026-l1-0505-q06] 12-A (mcq)
  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'e9dda557-6b6f-485c-a593-44b86cd1d5af'::uuid, v_12a, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi chính thức TN THPT 2026 – Bộ GD&ĐT (Mã 0505, Câu 6)

Ứng dụng nào sau đây là một Chatbot có sử dụng Trí tuệ nhân tạo?$QMD$,
    '[{"key":"A","text":"Copilot."},{"key":"B","text":"Geogebra."},{"key":"C","text":"WinRAR."},{"key":"D","text":"Notepad."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES (
    'e9dda557-6b6f-485c-a593-44b86cd1d5af'::uuid,
    '{"answer":"A"}'::jsonb,
    $EXP$**Copilot** (của Microsoft) là trợ lí/chatbot ứng dụng AI tạo sinh. Geogebra là phần mềm toán học, WinRAR nén tệp, Notepad soạn văn bản thuần.$EXP$
  )
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  -- [2026-l1-0505-q07] 12-D (mcq)
  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '275619ce-a93b-4303-a97d-16992830a3de'::uuid, v_12d, NULL, 'mcq', 'hieu', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi chính thức TN THPT 2026 – Bộ GD&ĐT (Mã 0505, Câu 7)

Trong một buổi học trực tuyến, một bạn liên tục ngắt lời cô giáo để đặt câu hỏi. Bạn lớp trưởng nên xử lí tình huống này theo cách nào sau đây để đảm bảo mọi người trong lớp đều được tôn trọng?$QMD$,
    '[{"key":"A","text":"Nhắn tin riêng giải thích và khuyên bạn không nên ngắt lời cô giáo."},{"key":"B","text":"Bật micro và phê bình bạn đó vì đã liên tục ngắt lời cô giáo."},{"key":"C","text":"Khuyến khích bạn đó tiếp tục phát biểu để thể hiện tư duy phản biện."},{"key":"D","text":"Nhắn tin kêu gọi các thành viên khác phê phán hành động đó."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES (
    '275619ce-a93b-4303-a97d-16992830a3de'::uuid,
    '{"answer":"A"}'::jsonb,
    $EXP$**Nhắn tin riêng giải thích và góp ý nhẹ nhàng** vừa giúp giữ trật tự lớp học, tôn trọng giáo viên, vừa giữ thể diện cho bạn học sinh đó.$EXP$
  )
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  -- [2026-l1-0505-q08] 12-F (mcq)
  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '2e2b743f-b5b5-4b85-aaf9-bebcf8d89dd8'::uuid, v_12f, NULL, 'mcq', 'hieu', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi chính thức TN THPT 2026 – Bộ GD&ĐT (Mã 0505, Câu 8)

Một học sinh đã tạo siêu liên kết sau trong một trang web:

```html
<a href="#binhluan">Bình luận</a>
```

Cần thực hiện đoạn mã HTML nào sau đây để khi nhấn vào liên kết này người dùng được điều hướng đến vùng nhập dữ liệu có **10 dòng 8 cột** trong cùng trang web trên?$QMD$,
    '[{"key":"A","text":"<textarea id=\"binhluan\" rows=\"8\" cols=\"10\"></textarea>"},{"key":"B","text":"<textarea id=\"binhluan\" rows=\"10\" cols=\"8\"></textarea>"},{"key":"C","text":"<textarea name=\"binhluan\" rows=\"8\" cols=\"10\"></textarea>"},{"key":"D","text":"<textarea name=\"binhluan\" rows=\"10\" cols=\"8\"></textarea>"}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES (
    '2e2b743f-b5b5-4b85-aaf9-bebcf8d89dd8'::uuid,
    '{"answer":"B"}'::jsonb,
    $EXP$Liên kết nội bộ `#binhluan` trỏ đến phần tử có thuộc tính **`id="binhluan"`** (không phải `name`). Vùng nhập 10 dòng 8 cột khai báo bằng `rows="10" cols="8"`.$EXP$
  )
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  -- [2026-l1-0505-q09] 11-F (mcq)
  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '1b89779b-8523-4093-a53c-316d79ee37a8'::uuid, v_11f, NULL, 'mcq', 'hieu', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi chính thức TN THPT 2026 – Bộ GD&ĐT (Mã 0505, Câu 9)

Bảng dữ liệu các bộ phim được công chiếu tại một rạp chiếu phim có các cột sau: *Mã phim, Tên phim, Loại phim, Thời lượng, Ngày khởi chiếu, Giá vé*. Cần thực hiện **khai thác dữ liệu** từ bảng này trong trường hợp nào sau đây?$QMD$,
    '[{"key":"A","text":"Bổ sung thêm các bộ phim được phát hành mới nhất."},{"key":"B","text":"Điều chỉnh lại giá vé của các bộ phim khoa học viễn tưởng."},{"key":"C","text":"Xóa khỏi bảng các bộ phim có thời lượng ít hơn 60 phút."},{"key":"D","text":"Đưa ra tên các bộ phim được chiếu từ ngày 20/11/2025."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES (
    '1b89779b-8523-4093-a53c-316d79ee37a8'::uuid,
    '{"answer":"D"}'::jsonb,
    $EXP$**Khai thác dữ liệu** là tìm kiếm, lọc, sắp xếp, thống kê để đưa ra thông tin (phương án D). Còn thêm (A), sửa (B), xóa (C) là các thao tác **cập nhật dữ liệu**.$EXP$
  )
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  -- [2026-l1-0505-q10] 12-D (mcq)
  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'e79be08c-3a68-439c-af97-0a564549e610'::uuid, v_12d, NULL, 'mcq', 'hieu', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi chính thức TN THPT 2026 – Bộ GD&ĐT (Mã 0505, Câu 10)

Cách ứng xử nào sau đây thể hiện tính nhân văn khi thấy một người bạn thường xuyên chia sẻ các thông tin chưa được kiểm chứng lên mạng xã hội?$QMD$,
    '[{"key":"A","text":"Công khai phê phán về hành động của bạn."},{"key":"B","text":"Nhắn tin riêng phân tích và khuyên nhủ bạn."},{"key":"C","text":"Hủy kết nối với bạn đó trên mạng xã hội."},{"key":"D","text":"Lập nhóm riêng với các bạn khác để bàn luận."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES (
    'e79be08c-3a68-439c-af97-0a564549e610'::uuid,
    '{"answer":"B"}'::jsonb,
    $EXP$**Nhắn tin riêng phân tích, khuyên nhủ** thể hiện sự thiện chí, tôn trọng và giúp bạn nhận ra tác hại của tin chưa kiểm chứng một cách nhân văn.$EXP$
  )
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  -- [2026-l1-0505-q11] 12-A (mcq)
  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '635d9b4f-d39b-44a9-a967-0b9e7ea8618f'::uuid, v_12a, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi chính thức TN THPT 2026 – Bộ GD&ĐT (Mã 0505, Câu 11)

Phương án nào sau đây liệt kê đơn vị đo dung lượng bộ nhớ theo thứ tự **giảm dần**?$QMD$,
    '[{"key":"A","text":"Megabyte, Kilobyte, Terabyte."},{"key":"B","text":"Terabyte, Kilobyte, Megabyte."},{"key":"C","text":"Megabyte, Terabyte, Kilobyte."},{"key":"D","text":"Terabyte, Megabyte, Kilobyte."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES (
    '635d9b4f-d39b-44a9-a967-0b9e7ea8618f'::uuid,
    '{"answer":"D"}'::jsonb,
    $EXP$Thứ tự kích thước đơn vị đo lưu trữ: `1 TB = 1024 GB`, `1 GB = 1024 MB`, `1 MB = 1024 KB`. Do đó giảm dần là **Terabyte > Megabyte > Kilobyte**.$EXP$
  )
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  -- [2026-l1-0505-q12] 12-B (mcq)
  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '5428db86-194c-455f-a613-70ede7eb695e'::uuid, v_12b, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi chính thức TN THPT 2026 – Bộ GD&ĐT (Mã 0505, Câu 12)

Phát biểu nào sau đây nêu đúng chức năng chính của Switch?$QMD$,
    '[{"key":"A","text":"Định tuyến cho gói dữ liệu khi truyền đi giữa các mạng."},{"key":"B","text":"Định danh các máy tính có trong mạng thông qua địa chỉ IPv4."},{"key":"C","text":"Phân giải tên miền thành địa chỉ IP dưới dạng nhị phân."},{"key":"D","text":"Chuyển dữ liệu đến đúng thiết bị nhận thông qua địa chỉ MAC."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES (
    '5428db86-194c-455f-a613-70ede7eb695e'::uuid,
    '{"answer":"D"}'::jsonb,
    $EXP$**Switch** hoạt động dựa trên bảng địa chỉ **MAC** để chuyển khung dữ liệu đến đúng cổng của thiết bị đích trong mạng LAN.$EXP$
  )
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  -- [2026-l1-0505-q13] 10-F (mcq)
  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '6a7b52ef-8770-44bd-a228-3c3ae71b1e7b'::uuid, v_10f, NULL, 'mcq', 'van_dung', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi chính thức TN THPT 2026 – Bộ GD&ĐT (Mã 0505, Câu 13)

Tìm hiểu đoạn chương trình viết bằng Python sau:

```python
1  n = 1
2  while n % a != 0 and n % b != 0:
3      n = n + 1
```

Giả sử `a` và `b` là hai số nguyên dương khác nhau, sau khi thực hiện đoạn chương trình trên, `n` là số nguyên dương thỏa mãn tính chất nào sau đây?$QMD$,
    '[{"key":"A","text":"Nhỏ nhất và chia hết cho a hoặc b."},{"key":"B","text":"Lớn nhất và là ước số của cả a và b."},{"key":"C","text":"Lớn nhất và là ước số của a hoặc b."},{"key":"D","text":"Nhỏ nhất và chia hết cho cả a và b."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES (
    '6a7b52ef-8770-44bd-a228-3c3ae71b1e7b'::uuid,
    '{"answer":"A"}'::jsonb,
    $EXP$Vòng lặp tiếp tục khi `n` **vừa không chia hết cho `a` vừa không chia hết cho `b`** (`and`), nên sẽ dừng ngay khi gặp số nguyên dương đầu tiên (nhỏ nhất) **chia hết cho `a` hoặc chia hết cho `b`** (phủ định của `A and B` là `not A or not B`).$EXP$
  )
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  -- [2026-l1-0505-q14] 12-D (mcq)
  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'fb20507e-bd1f-4caa-a22e-c0c2f89de1c1'::uuid, v_12d, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi chính thức TN THPT 2026 – Bộ GD&ĐT (Mã 0505, Câu 14)

Phương án nào sau đây chỉ ra ưu điểm của giao tiếp trên không gian mạng?$QMD$,
    '[{"key":"A","text":"Không phụ thuộc vào thiết bị công nghệ."},{"key":"B","text":"Tạo cơ hội mở rộng các mối quan hệ xã hội."},{"key":"C","text":"Luôn quan sát được thái độ của người nói."},{"key":"D","text":"Đảm bảo tin cậy và bảo mật thông tin tuyệt đối."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES (
    'fb20507e-bd1f-4caa-a22e-c0c2f89de1c1'::uuid,
    '{"answer":"B"}'::jsonb,
    $EXP$Giao tiếp trên không gian mạng giúp kết nối vượt khoảng cách địa lí, **tạo cơ hội mở rộng mối quan hệ xã hội**, học tập và hợp tác.$EXP$
  )
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  -- [2026-l1-0505-q15] 12-F (mcq)
  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '9818c6cb-667f-49fd-a526-b0524eb54487'::uuid, v_12f, NULL, 'mcq', 'van_dung', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi chính thức TN THPT 2026 – Bộ GD&ĐT (Mã 0505, Câu 15)

Cho đoạn mã HTML và CSS sau:

```html
<html><head><style>
  .tieude {color: yellow; font-weight: bold;}
  #tieude {color: red; font-style: italic;}
</style></head>
<body><h2 id="tieude" class="tieude">Tin học</h2></body></html>
```

Khi thực hiện đoạn mã trên, dòng chữ “Tin học” sẽ được hiển thị trên trình duyệt theo định dạng nào dưới đây?$QMD$,
    '[{"key":"A","text":"Màu vàng, in đậm và nghiêng."},{"key":"B","text":"Màu đỏ, in nghiêng và không đậm."},{"key":"C","text":"Màu đỏ, in đậm và nghiêng."},{"key":"D","text":"Màu vàng, in đậm và không nghiêng."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES (
    '9818c6cb-667f-49fd-a526-b0524eb54487'::uuid,
    '{"answer":"C"}'::jsonb,
    $EXP$Thẻ `<h2>` khớp **cả hai bộ chọn** `.tieude` và `#tieude`:
- Thuộc tính `color` bị trùng nên bộ chọn ID `#tieude` ưu tiên cao hơn → **màu đỏ (`red`)**.
- Thuộc tính `font-weight: bold` từ `.tieude` và `font-style: italic` từ `#tieude` không xung đột nên cùng áp dụng → **in đậm và nghiêng**.$EXP$
  )
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  -- [2026-l1-0505-q16] 12-A (mcq)
  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'efce5c3d-a0dd-4022-aced-e766c8ff247c'::uuid, v_12a, NULL, 'mcq', 'hieu', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi chính thức TN THPT 2026 – Bộ GD&ĐT (Mã 0505, Câu 16)

Nhiệm vụ nào sau đây thể hiện đặc trưng tạo nội dung mới của Trí tuệ nhân tạo tạo sinh?$QMD$,
    '[{"key":"A","text":"Nhận diện và đếm số lượng phương tiện giao thông trong một bức ảnh."},{"key":"B","text":"Dự báo lượng mưa dựa trên dữ liệu khí tượng của mười năm trước đó."},{"key":"C","text":"Chẩn đoán bệnh dựa trên việc phân loại hình ảnh chụp X-quang."},{"key":"D","text":"Tạo ra đoạn mã chương trình từ mô tả yêu cầu bằng ngôn ngữ tự nhiên."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES (
    'efce5c3d-a0dd-4022-aced-e766c8ff247c'::uuid,
    '{"answer":"D"}'::jsonb,
    $EXP$**AI tạo sinh (Generative AI)** có đặc trưng sinh ra nội dung mới (văn bản, hình ảnh, âm thanh, **mã nguồn chương trình**) từ yêu cầu đầu vào; A, B, C là các bài toán nhận dạng/phân loại/dự báo.$EXP$
  )
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  -- [2026-l1-0505-q17] 12-A (mcq)
  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'cfc4acf6-f31c-48f6-aeea-4fe78d99dceb'::uuid, v_12a, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi chính thức TN THPT 2026 – Bộ GD&ĐT (Mã 0505, Câu 17)

Nhận định nào sau đây phản ánh đúng một rủi ro về an toàn thông tin do ảnh hưởng của Trí tuệ nhân tạo?$QMD$,
    '[{"key":"A","text":"Trí tuệ nhân tạo khiến cho tốc độ truyền dữ liệu qua Internet bị chậm lại."},{"key":"B","text":"Dung lượng bộ nhớ trên các thiết bị lưu trữ của người dùng giảm đáng kể."},{"key":"C","text":"Chi phí đầu tư hạ tầng mạng Internet tăng cao do yêu cầu xử lí dữ liệu lớn."},{"key":"D","text":"Trí tuệ nhân tạo có thể bị lợi dụng để tạo ra các nội dung giả mạo."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES (
    'cfc4acf6-f31c-48f6-aeea-4fe78d99dceb'::uuid,
    '{"answer":"D"}'::jsonb,
    $EXP$Một rủi ro an toàn thông tin nghiêm trọng của AI là bị kẻ xấu lợi dụng để tạo **tin giả, giọng nói/video giả mạo (Deepfake)** phục vụ lừa đảo.$EXP$
  )
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  -- [2026-l1-0505-q18] 10-F (mcq)
  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '4e380efc-47a9-4b64-ab73-9730da8270df'::uuid, v_10f, NULL, 'mcq', 'van_dung', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi chính thức TN THPT 2026 – Bộ GD&ĐT (Mã 0505, Câu 18)

Tìm hiểu đoạn chương trình viết bằng Python sau:

```python
1  x, a, b = 1, 4, 8
2  while (a < b):
3      if (x < a): x = x * a
4      else: x = x // a
5      a = a + 1
6  print(x)
```

Sau khi thực hiện đoạn chương trình trên, giá trị nào sau đây được hiển thị trên màn hình?$QMD$,
    '[{"key":"A","text":"4."},{"key":"B","text":"20."},{"key":"C","text":"21."},{"key":"D","text":"3."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES (
    '4e380efc-47a9-4b64-ab73-9730da8270df'::uuid,
    '{"answer":"C"}'::jsonb,
    $EXP$Lần vết từng bước (`b = 8`):
- `a = 4`: `x = 1 < 4` → `x = 1 * 4 = 4`, `a = 5`.
- `a = 5`: `x = 4 < 5` → `x = 4 * 5 = 20`, `a = 6`.
- `a = 6`: `x = 20 >= 6` → `x = 20 // 6 = 3`, `a = 7`.
- `a = 7`: `x = 3 < 7` → `x = 3 * 7 = 21`, `a = 8` (dừng). In ra **21**.$EXP$
  )
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  -- [2026-l1-0505-q19] 12-B (mcq)
  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'ad18e892-957c-4b56-ae52-bc387489076c'::uuid, v_12b, NULL, 'mcq', 'hieu', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi chính thức TN THPT 2026 – Bộ GD&ĐT (Mã 0505, Câu 19)

Việc chia sẻ một thư mục trên máy tính với quyền sửa cho một hoặc một nhóm người dùng trên các máy tính khác trong cùng mạng LAN có các thao tác sau:
(1) Tìm và chọn thư mục cần chia sẻ trên máy tính.
(2) Thiết lập quyền sửa cho người dùng.
(3) Chọn tên một hoặc nhóm người dùng cần được chia sẻ.
(4) Mở ứng dụng quản lí tệp.

Phương án nào sau đây nêu đúng thứ tự thực hiện các thao tác trên?$QMD$,
    '[{"key":"A","text":"(4), (3), (1), (2)."},{"key":"B","text":"(1), (4), (2), (3)."},{"key":"C","text":"(1), (3), (2), (4)."},{"key":"D","text":"(4), (1), (3), (2)."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES (
    'ad18e892-957c-4b56-ae52-bc387489076c'::uuid,
    '{"answer":"D"}'::jsonb,
    $EXP$Trình tự chuẩn để chia sẻ thư mục trong mạng LAN:
**(4)** Mở ứng dụng quản lí tệp → **(1)** Tìm và chọn thư mục cần chia sẻ → **(3)** Chọn người dùng/nhóm người dùng được chia sẻ → **(2)** Thiết lập quyền sửa (Read/Write).$EXP$
  )
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  -- [2026-l1-0505-q20] 12-F (mcq)
  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'f4f59daa-1450-4318-a4e6-ec5ef062eb65'::uuid, v_12f, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi chính thức TN THPT 2026 – Bộ GD&ĐT (Mã 0505, Câu 20)

Cặp thẻ HTML nào sau đây được dùng để tạo các mục của danh sách?$QMD$,
    '[{"key":"A","text":"<ul> </ul>"},{"key":"B","text":"<li> </li>"},{"key":"C","text":"<ol> </ol>"},{"key":"D","text":"<td> </td>"}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES (
    'f4f59daa-1450-4318-a4e6-ec5ef062eb65'::uuid,
    '{"answer":"B"}'::jsonb,
    $EXP$Cặp thẻ `<li> </li>` (List Item) dùng để định nghĩa từng mục bên trong danh sách `<ul>` hoặc `<ol>`.$EXP$
  )
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  -- [2026-l1-0505-q21] 12-G (mcq)
  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'bb86bfba-6248-402d-a3b8-1c0d9436a9da'::uuid, v_12g, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi chính thức TN THPT 2026 – Bộ GD&ĐT (Mã 0505, Câu 21)

Người quản trị cơ sở dữ liệu cần thực hiện được công việc nào sau đây?$QMD$,
    '[{"key":"A","text":"Cài đặt, cập nhật hệ quản trị cơ sở dữ liệu."},{"key":"B","text":"Đảm bảo an toàn và bảo mật mạng máy tính."},{"key":"C","text":"Kiểm thử và đảm bảo chất lượng phần mềm."},{"key":"D","text":"Phát triển phần mềm ứng dụng cơ sở dữ liệu."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES (
    'bb86bfba-6248-402d-a3b8-1c0d9436a9da'::uuid,
    '{"answer":"A"}'::jsonb,
    $EXP$Người **quản trị CSDL (DBA)** chịu trách nhiệm cài đặt, cấu hình, cập nhật HQTCSDL, phân quyền truy cập, sao lưu và tối ưu hiệu năng CSDL.$EXP$
  )
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  -- [2026-l1-0505-q22] 12-G (mcq)
  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'e867d060-1362-41d8-a5a4-0a645f6a4dc6'::uuid, v_12g, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi chính thức TN THPT 2026 – Bộ GD&ĐT (Mã 0505, Câu 22)

Kiến thức về chủ đề nào sau đây **không** nằm trong yêu cầu đối với người làm nghề lập trình?$QMD$,
    '[{"key":"A","text":"Cấu trúc dữ liệu và giải thuật."},{"key":"B","text":"Phần mềm thiết kế đồ họa."},{"key":"C","text":"Ngôn ngữ lập trình bậc cao."},{"key":"D","text":"Ngôn ngữ truy vấn SQL."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES (
    'e867d060-1362-41d8-a5a4-0a645f6a4dc6'::uuid,
    '{"answer":"B"}'::jsonb,
    $EXP$Người làm nghề lập trình cần nắm vững ngôn ngữ lập trình bậc cao, cấu trúc dữ liệu & giải thuật, CSDL/SQL; **phần mềm thiết kế đồ họa** thuộc yêu cầu của nghề thiết kế đồ họa.$EXP$
  )
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  -- [2026-l1-0505-q23] 12-G (mcq)
  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '5b0673c0-690e-4114-ae7f-e6bc2dc64a08'::uuid, v_12g, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi chính thức TN THPT 2026 – Bộ GD&ĐT (Mã 0505, Câu 23)

Phương án nào sau đây nêu đúng một công việc chính của người làm nghề quản trị mạng máy tính?$QMD$,
    '[{"key":"A","text":"Khắc phục lỗi và sửa chữa máy tính."},{"key":"B","text":"Kiểm tra và tháo lắp linh kiện phần cứng."},{"key":"C","text":"Cài đặt và điều chỉnh hiệu năng mạng."},{"key":"D","text":"Quản lí và duy trì hệ thống thông tin."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES (
    '5b0673c0-690e-4114-ae7f-e6bc2dc64a08'::uuid,
    '{"answer":"C"}'::jsonb,
    $EXP$**Cài đặt, cấu hình, giám sát và điều chỉnh hiệu năng mạng** là công việc cốt lõi của người quản trị mạng máy tính.$EXP$
  )
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  -- [2026-l1-0505-q24] 12-G (mcq)
  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '3db3df37-30bf-4ee8-ae22-ffc6bbf77b97'::uuid, v_12g, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi chính thức TN THPT 2026 – Bộ GD&ĐT (Mã 0505, Câu 24)

Nghề nào sau đây thuộc nhóm nghề dịch vụ trong ngành Công nghệ thông tin?$QMD$,
    '[{"key":"A","text":"Quản trị mạng máy tính."},{"key":"B","text":"Quản trị và bảo trì hệ thống."},{"key":"C","text":"Bảo mật hệ thống thông tin."},{"key":"D","text":"Sửa chữa và bảo trì máy tính."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES (
    '3db3df37-30bf-4ee8-ae22-ffc6bbf77b97'::uuid,
    '{"answer":"D"}'::jsonb,
    $EXP$**Sửa chữa và bảo trì máy tính** thuộc nhóm nghề **dịch vụ**; ba phương án còn lại thuộc nhóm nghề **quản trị** trong ngành CNTT.$EXP$
  )
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  -- [2026-l1-0504-q01] 12-D (mcq)
  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'd82de526-4802-46fc-a026-21191a54235c'::uuid, v_12d, NULL, 'mcq', 'hieu', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi chính thức TN THPT 2026 – Bộ GD&ĐT (Mã 0504, Câu 1)

Chị B nhận được cuộc điện thoại từ một người tự xưng là nhân viên hải quan. Người này thông báo có một món quà giá trị cao được gửi cho chị từ nước ngoài, đồng thời yêu cầu chị nộp thuế bằng cách chuyển ngay cho hải quan theo số tài khoản được cung cấp để nhận món quà đó. Để ứng xử an toàn trong tình huống này, chị B **không nên** thực hiện hành động nào sau đây?$QMD$,
    '[{"key":"A","text":"Chất vấn người gọi một cách thận trọng về món quà tặng."},{"key":"B","text":"Chia sẻ thông tin về cuộc gọi và xin tư vấn từ người thân."},{"key":"C","text":"Liên lạc trực tiếp với cơ quan hải quan để xác minh thông tin."},{"key":"D","text":"Thanh toán thuế theo yêu cầu mà không xác minh thông tin."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES (
    'd82de526-4802-46fc-a026-21191a54235c'::uuid,
    '{"answer":"D"}'::jsonb,
    $EXP$Giả danh hải quan/cơ quan chức năng yêu cầu chuyển tiền gấp vào tài khoản cá nhân là kịch bản lừa đảo phổ biến; tuyệt đối **không chuyển tiền khi chưa xác minh**.$EXP$
  )
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  -- [2026-l1-0504-q02] 12-F (mcq)
  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'c666fefe-69b6-4b80-a8e4-a30c74782712'::uuid, v_12f, NULL, 'mcq', 'hieu', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi chính thức TN THPT 2026 – Bộ GD&ĐT (Mã 0504, Câu 2)

Cho các bộ chọn CSS sau:

```css
.dong {font-size: 30px; color: green; border-style: dotted;}
#doan {font-size: 30px; color: green; border-style: solid;}
```

Đoạn mã HTML nào sau đây áp dụng một bộ chọn CSS trên để định dạng dòng chữ “Chúc em thi tốt!” với cỡ chữ 30 pixel, màu xanh lá cây và **đường viền nét liền** bao quanh?$QMD$,
    '[{"key":"A","text":"<p class=\"doan\">Chúc em thi tốt!</p>"},{"key":"B","text":"<p id=\"doan\">Chúc em thi tốt!</p>"},{"key":"C","text":"<p class=\"dong\">Chúc em thi tốt!</p>"},{"key":"D","text":"<p id=\"dong\">Chúc em thi tốt!</p>"}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES (
    'c666fefe-69b6-4b80-a8e4-a30c74782712'::uuid,
    '{"answer":"B"}'::jsonb,
    $EXP$Đường viền nét liền (`border-style: solid`) nằm trong bộ chọn ID `#doan`, do đó phần tử HTML phải khai báo thuộc tính **`id="doan"`**.$EXP$
  )
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  -- [2026-l1-0504-q03] 12-A (mcq)
  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '0b6c619b-d603-42e8-a57c-2c4b2f91c6bf'::uuid, v_12a, NULL, 'mcq', 'hieu', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi chính thức TN THPT 2026 – Bộ GD&ĐT (Mã 0504, Câu 3)

Nhận định nào sau đây đúng khi nói về tác động của Trí tuệ nhân tạo (AI) đối với thị trường lao động?$QMD$,
    '[{"key":"A","text":"AI quyết định độ tuổi lao động của con người."},{"key":"B","text":"Các công việc đòi hỏi sự thấu hiểu cảm xúc bị AI thay thế."},{"key":"C","text":"AI thúc đẩy tự động hóa các công việc có tính lặp lại."},{"key":"D","text":"Lao động phổ thông bị AI thay thế hoàn toàn."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES (
    '0b6c619b-d603-42e8-a57c-2c4b2f91c6bf'::uuid,
    '{"answer":"C"}'::jsonb,
    $EXP$AI có thế mạnh xử lí theo quy tắc và dữ liệu lớn, nên **thúc đẩy tự động hóa các công việc có tính lặp lại** (không thay thế hoàn toàn lao động phổ thông hay các nghề đòi hỏi cảm xúc/sáng tạo sâu).$EXP$
  )
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  -- [2026-l1-0504-q05] 12-B (mcq)
  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '422b8b4a-6df6-4976-a2df-8662e006be53'::uuid, v_12b, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi chính thức TN THPT 2026 – Bộ GD&ĐT (Mã 0504, Câu 5)

Giao thức TCP **không** có vai trò nào sau đây?$QMD$,
    '[{"key":"A","text":"Qui định cách thức định tuyến cho gói tin khi truyền."},{"key":"B","text":"Qui định việc phân chia và đánh số thứ tự các gói tin."},{"key":"C","text":"Cung cấp cơ chế phát hiện và xử lí sai sót khi truyền dữ liệu."},{"key":"D","text":"Đảm bảo dữ liệu được truyền tải tin cậy và chính xác."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES (
    '422b8b4a-6df6-4976-a2df-8662e006be53'::uuid,
    '{"answer":"A"}'::jsonb,
    $EXP$**Định tuyến gói tin** là vai trò của giao thức **IP**, không phải của TCP. Các phương án B, C, D đều là vai trò của TCP.$EXP$
  )
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  -- [2026-l1-0504-q08] 10-F (mcq)
  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '81fe8206-c29d-4f11-a807-b9b4f45f3827'::uuid, v_10f, NULL, 'mcq', 'van_dung', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi chính thức TN THPT 2026 – Bộ GD&ĐT (Mã 0504, Câu 8)

Tìm hiểu đoạn chương trình viết bằng Python sau:

```python
1  n = 1
2  while n % a != 0 or n % b != 0:
3      n = n + 1
```

Giả sử `a` và `b` là hai số nguyên dương khác nhau, sau khi thực hiện đoạn chương trình trên, `n` là số nguyên dương thỏa mãn tính chất nào sau đây?$QMD$,
    '[{"key":"A","text":"Nhỏ nhất và chia hết cho cả a và b."},{"key":"B","text":"Lớn nhất và là ước số của a hoặc b."},{"key":"C","text":"Lớn nhất và là ước số của cả a và b."},{"key":"D","text":"Nhỏ nhất và chia hết cho a hoặc b."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES (
    '81fe8206-c29d-4f11-a807-b9b4f45f3827'::uuid,
    '{"answer":"A"}'::jsonb,
    $EXP$Vòng `while` chỉ dừng khi điều kiện `n % a != 0 or n % b != 0` **sai**, tức là đồng thời `n % a == 0` **và** `n % b == 0`. Vì `n` tăng dần từ 1, kết quả là bội chung nhỏ nhất — số nguyên dương **nhỏ nhất chia hết cho cả `a` và `b`**.$EXP$
  )
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  -- [2026-l1-0504-q09] 12-A (mcq)
  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '60475716-8685-4dd1-a9e8-d58c35e1ad62'::uuid, v_12a, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi chính thức TN THPT 2026 – Bộ GD&ĐT (Mã 0504, Câu 9)

Phương án nào sau đây mô tả đặc trưng của Trí tuệ nhân tạo tạo sinh?$QMD$,
    '[{"key":"A","text":"Tạo ra các nội dung mới như văn bản, hình ảnh, mã nguồn."},{"key":"B","text":"Xác thực danh tính người dùng thông qua sinh trắc học."},{"key":"C","text":"Phân tích dữ liệu để đưa ra dự đoán hoặc phân loại đối tượng."},{"key":"D","text":"Tìm kiếm và trả về thông tin có sẵn từ cơ sở dữ liệu lớn."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES (
    '60475716-8685-4dd1-a9e8-d58c35e1ad62'::uuid,
    '{"answer":"A"}'::jsonb,
    $EXP$**AI tạo sinh (Generative AI)** có đặc trưng sinh ra nội dung mới (văn bản, hình ảnh, âm thanh, video, mã nguồn) thay vì chỉ phân loại hoặc tra cứu dữ liệu sẵn có.$EXP$
  )
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  -- [2026-l1-0504-q10] 10-F (mcq)
  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'c0c39fe8-d512-428b-af5a-62251a345115'::uuid, v_10f, NULL, 'mcq', 'van_dung', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi chính thức TN THPT 2026 – Bộ GD&ĐT (Mã 0504, Câu 10)

Tìm hiểu đoạn chương trình viết bằng Python sau:

```python
1  L = [4, 6, 2]
2  n, T = 3, 0
3  for i in range(0, n):
4      k = 1
5      for j in range(0, i + 1):
6          T = T + k * L[j]
7          k = -1 * k
```

Sau khi thực hiện đoạn chương trình trên, biến `T` có giá trị nào sau đây?$QMD$,
    '[{"key":"A","text":"-2."},{"key":"B","text":"2."},{"key":"C","text":"-4."},{"key":"D","text":"4."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES (
    'c0c39fe8-d512-428b-af5a-62251a345115'::uuid,
    '{"answer":"B"}'::jsonb,
    $EXP$Chú ý `k = 1` đặt lại ở mỗi vòng `i` và đổi dấu sau mỗi vòng `j`:
- `i = 0`: `T += 4` → `T = 4`.
- `i = 1`: `T += 4 - 6 = -2` → `T = 2`.
- `i = 2`: `T += 4 - 6 + 2 = 0` → `T = 2`.$EXP$
  )
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  -- [2026-l1-0504-q11] 12-A (mcq)
  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '8649dfce-3e87-42f4-a37a-097b8693b7e4'::uuid, v_12a, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi chính thức TN THPT 2026 – Bộ GD&ĐT (Mã 0504, Câu 11)

Phương án nào sau đây liệt kê đơn vị đo dung lượng bộ nhớ theo thứ tự **tăng dần**?$QMD$,
    '[{"key":"A","text":"Terabyte, Megabyte, Gigabyte."},{"key":"B","text":"Megabyte, Terabyte, Gigabyte."},{"key":"C","text":"Megabyte, Gigabyte, Terabyte."},{"key":"D","text":"Gigabyte, Megabyte, Terabyte."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES (
    '8649dfce-3e87-42f4-a37a-097b8693b7e4'::uuid,
    '{"answer":"C"}'::jsonb,
    $EXP$Theo thứ tự tăng dần: **Megabyte (MB) < Gigabyte (GB) < Terabyte (TB)** (`1 GB = 1024 MB`, `1 TB = 1024 GB`).$EXP$
  )
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  -- [2026-l1-0504-q12] 12-D (mcq)
  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'e39a79c2-1c73-48ed-ad27-f0a813d3e8d3'::uuid, v_12d, NULL, 'mcq', 'hieu', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi chính thức TN THPT 2026 – Bộ GD&ĐT (Mã 0504, Câu 12)

Nếu thấy bài đăng trên mạng xã hội kêu gọi cộng đồng quyên góp để ủng hộ một hoàn cảnh khó khăn, hành động nào sau đây vừa đảm bảo an toàn vừa có tính nhân văn?$QMD$,
    '[{"key":"A","text":"Xem qua và không quan tâm bài đăng."},{"key":"B","text":"Bình luận không ủng hộ người đăng tin."},{"key":"C","text":"Lập tức chia sẻ bài đăng lên trang cá nhân."},{"key":"D","text":"Tìm hiểu kĩ nguồn tin trước khi quyên góp."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES (
    'e39a79c2-1c73-48ed-ad27-f0a813d3e8d3'::uuid,
    '{"answer":"D"}'::jsonb,
    $EXP$**Tìm hiểu kĩ, xác minh nguồn tin trước khi quyên góp** giúp lòng tốt được trao đúng nơi, tránh tiếp tay cho các đối tượng lợi dụng từ thiện để lừa đảo.$EXP$
  )
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  -- [2026-l1-0504-q13] 11-F (mcq)
  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '889f3fb7-c4df-4a0f-aba1-9719f3dec570'::uuid, v_11f, NULL, 'mcq', 'hieu', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi chính thức TN THPT 2026 – Bộ GD&ĐT (Mã 0504, Câu 13)

Bảng dữ liệu lưu trữ thông tin nhập hàng của một cửa hàng có các cột sau: *Mã hóa đơn, Mã hàng, Ngày nhập, Số lượng, Giá nhập*. Cần **cập nhật dữ liệu** cho bảng này trong trường hợp nào sau đây?$QMD$,
    '[{"key":"A","text":"Thống kê số lượng mã hàng được nhập trước ngày 20/11/2025."},{"key":"B","text":"Tính và đưa ra giá nhập trung bình của các mặt hàng."},{"key":"C","text":"Bổ sung các mặt hàng được nhập vào ngày 20/11/2025."},{"key":"D","text":"Tìm các mã hàng có giá nhập bằng một giá trị cho trước."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES (
    '889f3fb7-c4df-4a0f-aba1-9719f3dec570'::uuid,
    '{"answer":"C"}'::jsonb,
    $EXP$**Cập nhật dữ liệu** gồm các thao tác thêm (bổ sung), sửa, xóa bản ghi (phương án C). Thống kê, tính trung bình, tìm kiếm (A, B, D) thuộc nhóm khai thác dữ liệu.$EXP$
  )
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  -- [2026-l1-0504-q14] 12-A (mcq)
  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '3a88c04e-35c2-436c-a005-2e454ec2babf'::uuid, v_12a, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi chính thức TN THPT 2026 – Bộ GD&ĐT (Mã 0504, Câu 14)

Lĩnh vực nào sau đây có nhiệm vụ giúp máy tính hiểu và xử lí được ngôn ngữ tự nhiên của con người?$QMD$,
    '[{"key":"A","text":"Thị giác máy tính."},{"key":"B","text":"Điều khiển rô-bốt."},{"key":"C","text":"Xử lí ngôn ngữ tự nhiên."},{"key":"D","text":"Học máy."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES (
    '3a88c04e-35c2-436c-a005-2e454ec2babf'::uuid,
    '{"answer":"C"}'::jsonb,
    $EXP$**Xử lí ngôn ngữ tự nhiên (NLP)** là nhánh của AI giúp máy tính hiểu, phân tích và tạo ra ngôn ngữ tự nhiên của con người.$EXP$
  )
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  -- [2026-l1-0504-q15] 10-F (mcq)
  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'ac521d5f-a866-4959-aae4-6aaedaa4a0a9'::uuid, v_10f, NULL, 'mcq', 'van_dung', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi chính thức TN THPT 2026 – Bộ GD&ĐT (Mã 0504, Câu 15)

Tìm hiểu đoạn chương trình viết bằng Python sau:

```python
1  x, a, b = 1, 2, 6
2  for i in range(a, b):
3      if (x < i): x = x * i
4      else: x = x // i
5  print(x)
```

Sau khi thực hiện đoạn chương trình trên, giá trị nào sau đây được hiển thị trên màn hình?$QMD$,
    '[{"key":"A","text":"1."},{"key":"B","text":"2."},{"key":"C","text":"6."},{"key":"D","text":"5."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES (
    'ac521d5f-a866-4959-aae4-6aaedaa4a0a9'::uuid,
    '{"answer":"D"}'::jsonb,
    $EXP$`range(2, 6)` chạy `i = 2, 3, 4, 5`:
- `i = 2`: `1 < 2` → `x = 1 * 2 = 2`.
- `i = 3`: `2 < 3` → `x = 2 * 3 = 6`.
- `i = 4`: `6 >= 4` → `x = 6 // 4 = 1`.
- `i = 5`: `1 < 5` → `x = 1 * 5 = 5`. In ra **5**.$EXP$
  )
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  -- [2026-l1-0504-q16] 12-F (mcq)
  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'b5183433-5c81-4249-a1dc-7399e03cd185'::uuid, v_12f, NULL, 'mcq', 'hieu', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi chính thức TN THPT 2026 – Bộ GD&ĐT (Mã 0504, Câu 16)

Cho đoạn mã HTML sau:

```html
<ol start="5"><li> Khoa học máy tính </li><li> Tin học ứng dụng </li></ol>
```

Phương án nào sau đây mô tả đúng cách đánh thứ tự của danh sách được tạo bởi đoạn mã trên?$QMD$,
    '[{"key":"A","text":"Kiểu số La Mã in hoa, bắt đầu từ V."},{"key":"B","text":"Kiểu chữ cái in hoa, bắt đầu từ E."},{"key":"C","text":"Kiểu số La Mã in thường, bắt đầu từ v."},{"key":"D","text":"Kiểu số nguyên, bắt đầu từ 5."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES (
    'b5183433-5c81-4249-a1dc-7399e03cd185'::uuid,
    '{"answer":"D"}'::jsonb,
    $EXP$Thẻ `<ol>` không khai báo thuộc tính `type` sẽ mặc định dùng **kiểu số nguyên (1, 2, 3...)**; thuộc tính `start="5"` khiến danh sách **bắt đầu từ 5**.$EXP$
  )
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  -- [2026-l1-0504-q17] 12-F (mcq)
  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '2ccd86ad-063f-4cdb-ac17-792ce456a79a'::uuid, v_12f, NULL, 'mcq', 'hieu', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi chính thức TN THPT 2026 – Bộ GD&ĐT (Mã 0504, Câu 17)

Cho đoạn mã HTML và CSS sau:

```html
<head> <style> table {border: 1px solid red;} </style> </head>
<body><table>
  <tr> <td> Sản phẩm </td> <td> Đơn giá (VNĐ) </td> </tr>
  <tr> <td> Máy tính xách tay </td> <td> 7 000 000 </td> </tr>
</table></body>
```

Bảng được tạo bởi đoạn mã trên có đặc điểm nào sau đây?$QMD$,
    '[{"key":"A","text":"Viền của bảng có màu đỏ."},{"key":"B","text":"Viền của các ô có màu đỏ."},{"key":"C","text":"Viền của dòng tiêu đề có màu đỏ."},{"key":"D","text":"Viền của bảng và ô đều có màu đỏ."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES (
    '2ccd86ad-063f-4cdb-ac17-792ce456a79a'::uuid,
    '{"answer":"A"}'::jsonb,
    $EXP$Thuộc tính `border` trong CSS **không có tính kế thừa** từ `table` xuống `td`/`tr`. Bộ chọn `table {border: 1px solid red;}` chỉ tạo **viền bao ngoài của bảng có màu đỏ**.$EXP$
  )
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  -- [2026-l1-0504-q18] 12-F (mcq)
  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '107a4f77-d7a9-45a9-a650-495fa9531e2a'::uuid, v_12f, NULL, 'mcq', 'hieu', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi chính thức TN THPT 2026 – Bộ GD&ĐT (Mã 0504, Câu 18)

Phương án nào sau đây nêu đúng đoạn mã HTML dùng để chèn ảnh từ tệp *anhtotnghiep.jpg* với chiều rộng và chiều cao tương ứng là 800 và 300 pixel vào một trang web, biết rằng tệp ảnh nằm trong cùng thư mục với tệp HTML?$QMD$,
    '[{"key":"A","text":"<img href=\"anhtotnghiep.jpg\" width=\"800px\" height=\"300px\">"},{"key":"B","text":"<img src=\"anhtotnghiep.jpg\" width=\"800\" height=\"300\">"},{"key":"C","text":"<img href=\"anhtotnghiep.jpg\" width=\"800\" height=\"300\">"},{"key":"D","text":"<img src=\"anhtotnghiep.jpg\" width=\"800px\" height=\"300px\">"}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES (
    '107a4f77-d7a9-45a9-a650-495fa9531e2a'::uuid,
    '{"answer":"B"}'::jsonb,
    $EXP$Thẻ `<img>` dùng thuộc tính **`src`** (không phải `href`) để chỉ đường dẫn ảnh; theo chuẩn HTML5, các thuộc tính `width` và `height` nhận giá trị số nguyên tính bằng pixel **không ghi đơn vị `px`**.$EXP$
  )
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  -- [2026-l1-0504-q19] 11-F (mcq)
  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'd5241772-b320-4022-a7a3-e03924eb59f8'::uuid, v_11f, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi chính thức TN THPT 2026 – Bộ GD&ĐT (Mã 0504, Câu 19)

Phương án nào sau đây chỉ ra một thao tác **khai thác cơ sở dữ liệu**?$QMD$,
    '[{"key":"A","text":"Xóa bỏ."},{"key":"B","text":"Tìm kiếm."},{"key":"C","text":"Chỉnh sửa."},{"key":"D","text":"Thêm mới."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES (
    'd5241772-b320-4022-a7a3-e03924eb59f8'::uuid,
    '{"answer":"B"}'::jsonb,
    $EXP$**Tìm kiếm** (cùng với sắp xếp, lọc, kết xuất báo cáo) thuộc nhóm thao tác khai thác CSDL; Thêm mới, Chỉnh sửa, Xóa bỏ thuộc nhóm cập nhật CSDL.$EXP$
  )
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  -- [2026-l1-0504-q20] 12-A (mcq)
  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'fd7f3a16-b48e-4a5b-ad02-bf975cd500a1'::uuid, v_12a, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi chính thức TN THPT 2026 – Bộ GD&ĐT (Mã 0504, Câu 20)

Ứng dụng nào sau đây là một Chatbot có sử dụng Trí tuệ nhân tạo?$QMD$,
    '[{"key":"A","text":"Notepad."},{"key":"B","text":"Unikey."},{"key":"C","text":"Gemini."},{"key":"D","text":"Calculator."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES (
    'fd7f3a16-b48e-4a5b-ad02-bf975cd500a1'::uuid,
    '{"answer":"C"}'::jsonb,
    $EXP$**Gemini** (của Google) là Chatbot sử dụng mô hình Trí tuệ nhân tạo tạo sinh.$EXP$
  )
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  -- [2026-l1-0504-q21] 12-G (mcq)
  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '99411268-3121-4073-ae33-00491e73e258'::uuid, v_12g, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi chính thức TN THPT 2026 – Bộ GD&ĐT (Mã 0504, Câu 21)

Người làm nghề lập trình nhất thiết phải có khả năng nào sau đây?$QMD$,
    '[{"key":"A","text":"Phân tích số liệu thống kê."},{"key":"B","text":"Thiết kế và cài đặt thuật toán."},{"key":"C","text":"Bảo trì cơ sở dữ liệu."},{"key":"D","text":"Bảo trì mạng máy tính."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES (
    '99411268-3121-4073-ae33-00491e73e258'::uuid,
    '{"answer":"B"}'::jsonb,
    $EXP$Năng lực cốt lõi của người làm nghề lập trình là **thiết kế và cài đặt thuật toán** bằng ngôn ngữ lập trình để xây dựng phần mềm.$EXP$
  )
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  -- [2026-l1-0504-q22] 12-G (mcq)
  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'd77f600e-c784-4a7e-ab53-55df796d2c23'::uuid, v_12g, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi chính thức TN THPT 2026 – Bộ GD&ĐT (Mã 0504, Câu 22)

Người quản trị cơ sở dữ liệu cần làm công việc nào sau đây để xác định quyền truy cập đối với từng nhóm người dùng khác nhau?$QMD$,
    '[{"key":"A","text":"Sao lưu dự phòng dữ liệu."},{"key":"B","text":"Tìm kiếm dữ liệu theo yêu cầu."},{"key":"C","text":"Điều chỉnh cấu trúc cơ sở dữ liệu."},{"key":"D","text":"Phân quyền truy cập dữ liệu."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES (
    'd77f600e-c784-4a7e-ab53-55df796d2c23'::uuid,
    '{"answer":"D"}'::jsonb,
    $EXP$**Phân quyền truy cập dữ liệu** (như quyền đọc, thêm, sửa, xóa trên từng bảng) đảm bảo mỗi nhóm người dùng chỉ được thao tác đúng phạm vi được cấp.$EXP$
  )
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  -- [2026-l1-0504-q24] 12-G (mcq)
  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '45e48218-f43b-41c8-a7c4-0adabb33ee01'::uuid, v_12g, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi chính thức TN THPT 2026 – Bộ GD&ĐT (Mã 0504, Câu 24)

Phương án nào sau đây nêu đúng công việc chính của người làm nghề sửa chữa và bảo trì máy tính?$QMD$,
    '[{"key":"A","text":"Lắp đặt, sửa chữa phần cứng máy tính."},{"key":"B","text":"Quản lí và duy trì một hệ thống thông tin."},{"key":"C","text":"Cải thiện hiệu suất hoạt động hệ thống mạng."},{"key":"D","text":"Xây dựng, phát triển hệ thống mạng máy tính."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES (
    '45e48218-f43b-41c8-a7c4-0adabb33ee01'::uuid,
    '{"answer":"A"}'::jsonb,
    $EXP$**Lắp đặt, kiểm tra, sửa chữa và thay thế phần cứng máy tính** là công việc chính của người làm nghề sửa chữa và bảo trì máy tính.$EXP$
  )
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  -- [2026-l1-0505-tf01] 12-B (true_false)
  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'b709df00-cf5a-402d-ae4d-52d111fa9afa'::uuid, v_12b, NULL, 'true_false_group', 'van_dung', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi chính thức TN THPT 2026 – Bộ GD&ĐT (Mã 0505, Phần II - Câu 1)

Một nhóm sinh viên của trường đại học A được cử đến một xã miền núi để thực hiện các hoạt động thiện nguyện. Xã này đã được trang bị đầy đủ hệ thống cáp quang và hạ tầng kết nối Internet. Ban giám hiệu giao hai nhiệm vụ: (1) gửi báo cáo vào cuối mỗi ngày đến địa chỉ email `baocao@dha.edu.vn`; (2) ba ngày một lần, đăng các bài viết vào mục được phân công trên website của trường tại địa chỉ `https://dha.edu.vn`. Khi tìm hiểu tình huống trên, có những nhận định sau:$QMD$,
    '[{"key":"a","text":"https trong địa chỉ website https://dha.edu.vn là giao thức gửi thư điện tử."},{"key":"b","text":"Tên miền website của trường đại học A đóng vai trò là một địa chỉ thay thế cho địa chỉ IP của máy chủ web."},{"key":"c","text":"Trong trường hợp máy chủ web của trường đại học A thay đổi địa chỉ IP, trưởng nhóm vẫn có thể đăng bài viết thành công lên website của trường."},{"key":"d","text":"Trong trường hợp nơi cư trú của nhóm chỉ được trang bị hạ tầng kết nối Internet có dây, nếu trưởng nhóm muốn sử dụng máy tính xách tay để gửi báo cáo và đăng bài lên website thông qua mạng Wi-Fi thì cần lắp đặt thêm Access Point."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES (
    'b709df00-cf5a-402d-ae4d-52d111fa9afa'::uuid,
    '{"a":false,"b":true,"c":true,"d":true}'::jsonb,
    $EXP$- **a) Sai:** `https` là giao thức truyền tải siêu văn bản bảo mật cho trang web (không phải giao thức gửi thư điện tử như SMTP).
- **b) Đúng:** Tên miền (`dha.edu.vn`) dễ nhớ, đóng vai trò thay thế cho địa chỉ IP của máy chủ web nhờ hệ thống phân giải DNS.
- **c) Đúng:** Khi máy chủ đổi IP, quản trị viên chỉ cần cập nhật bản ghi DNS trỏ tên miền sang IP mới nên người dùng vẫn truy cập bình thường bằng tên miền.
- **d) Đúng:** Nối thêm Access Point vào hạ tầng mạng có dây sẽ phát sóng Wi-Fi cho máy tính xách tay.$EXP$
  )
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  -- [2026-l1-0505-tf02] 12-F (true_false)
  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'e795358f-3d7c-4d33-ae73-962e3f66f673'::uuid, v_12f, NULL, 'true_false_group', 'van_dung', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi chính thức TN THPT 2026 – Bộ GD&ĐT (Mã 0505, Phần II - Câu 2)

Câu lạc bộ Thiết kế đồ họa của một trường THPT xây dựng trang web quảng bá hoạt động, trong đó có biểu mẫu đăng kí tham gia được tạo bởi đoạn mã HTML sau:

```html
<form action="dangki.php">
  <h3> Đăng kí thành viên Câu lạc bộ Thiết kế đồ họa </h3>
  Họ tên: <input type="text" name="ten"> <br>
  Ban muốn đăng kí:
  <input type="radio" name="optban" value="thietke"> Ban thiết kế
  <input type="radio" name="optban" value="truyenthong"> Ban truyền thông <br>
  <input type="submit" name="gui" value="Gửi">
</form>
```

Có một số ý kiến về đoạn mã HTML trên như sau:$QMD$,
    '[{"key":"a","text":"Biểu mẫu trên có sử dụng một ô nhập văn bản chỉ cho phép nhập một dòng."},{"key":"b","text":"Nhãn của nút lệnh được tạo bởi đoạn mã HTML trên là gui."},{"key":"c","text":"Trong các mục chọn của biểu mẫu trên, chỉ được lựa chọn một mục để đăng kí tham gia vào một ban của câu lạc bộ."},{"key":"d","text":"Để dòng chữ trong thẻ <h3> hiển thị trên trình duyệt web có chữ màu vàng và nền màu đỏ thì phần đầu của đoạn mã HTML đã cho cần khai báo bộ chọn CSS: <style> h3.header{color: yellow; background-color: red;} </style>"}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES (
    'e795358f-3d7c-4d33-ae73-962e3f66f673'::uuid,
    '{"a":true,"b":false,"c":true,"d":false}'::jsonb,
    $EXP$- **a) Đúng:** `<input type="text">` tạo ô nhập văn bản một dòng.
- **b) Sai:** Nhãn hiển thị trên nút submit do thuộc tính **`value="Gửi"`** quy định (còn `gui` là tên biến `name`).
- **c) Đúng:** Hai nút `type="radio"` có cùng `name="optban"` nên thuộc cùng một nhóm, chỉ chọn được duy nhất một ban.
- **d) Sai:** Thẻ `<h3>` trong đoạn mã **không có** `class="header"`, nên bộ chọn `h3.header` không khớp và sẽ không đổi màu thẻ `<h3>`.$EXP$
  )
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  -- [2026-l1-0505-tf03] 11-F-CS (true_false)
  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '9a35cc3a-249d-4827-a55d-9080e0b689a5'::uuid, v_11f_cs, NULL, 'true_false_group', 'van_dung', 'cs',
    $QMD$> 🏛️ **Nguồn:** Đề thi chính thức TN THPT 2026 – Bộ GD&ĐT (Mã 0505, Phần II - Câu 3, Định hướng KHMT)

Cho hàm sau viết bằng ngôn ngữ lập trình Python, trong đó `A` là một mảng gồm `n` số nguyên dương:

```python
1   def F(A, n):
2       j = 0
3       for i in range(n):
4           if A[i] % 2 == 0:
5               if A[j] % 2 != 0:
6                   t = A[i]
7                   A[i] = A[j]
8                   A[j] = t
9               j = j + 1
10      return A[0] + A[n - 1]
```

Sau khi tìm hiểu hàm trên, có các ý kiến sau:$QMD$,
    '[{"key":"a","text":"Hàm F có đúng một tham số."},{"key":"b","text":"Sau khi thực hiện hàm F, mảng A không tồn tại phần tử có giá trị chẵn nào có chỉ số lớn hơn chỉ số của phần tử có giá trị lẻ."},{"key":"c","text":"Nếu nhận vào hai đối số, mảng A là (5, 6, 7, 4, 2, 3, 1) và n = 7, thì hàm F trả về giá trị 7."},{"key":"d","text":"Với mảng A bất kì, giả sử mảng B được tạo ra bằng cách sao chép mảng A rồi hoán đổi vị trí của một số phần tử thì kết quả trả về của hai lần gọi hàm F(A, n) và F(B, n) là bằng nhau."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES (
    '9a35cc3a-249d-4827-a55d-9080e0b689a5'::uuid,
    '{"a":false,"b":true,"c":true,"d":false}'::jsonb,
    $EXP$Hàm `F(A, n)` duyệt mảng và dồn toàn bộ các **phần tử chẵn lên đầu mảng**, các phần tử lẻ ra cuối mảng:
- **a) Sai:** Hàm có **2 tham số** là `A` và `n`.
- **b) Đúng:** Mọi số chẵn đều nằm trước chỉ số `j`, mọi số lẻ nằm từ chỉ số `j` trở đi, nên không có số chẵn nào đứng sau số lẻ.
- **c) Đúng:** Lần vết `(5,6,7,4,2,3,1)` → swap(6,5) `(6,5,7,4,2,3,1)` → swap(4,5) `(6,4,7,5,2,3,1)` → swap(2,7) `(6,4,2,5,7,3,1)`. Trả về `A[0] + A[6] = 6 + 1 = 7`.
- **d) Sai:** Hoán đổi thứ tự phần tử có thể làm thay đổi phần tử chẵn đầu tiên `A[0]` hoặc phần tử lẻ cuối cùng `A[n - 1]`, ví dụ `A = [2, 6, 1, 3]` trả `2 + 3 = 5` còn `B = [6, 2, 1, 3]` trả `6 + 3 = 9`.$EXP$
  )
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  -- [2026-l1-0505-tf04] 12-F-CS (true_false)
  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '66d7f6cd-b409-499a-a222-0ccc58938065'::uuid, v_12f_cs, NULL, 'true_false_group', 'van_dung', 'cs',
    $QMD$> 🏛️ **Nguồn:** Đề thi chính thức TN THPT 2026 – Bộ GD&ĐT (Mã 0505, Phần II - Câu 4, Định hướng KHMT)

Khoa Tim mạch của một bệnh viện đa khoa lưu trữ hồ sơ của 20 000 người đến khám bệnh trong 5 năm gần nhất. Mỗi hồ sơ gồm mã hồ sơ, tuổi, giới tính, triệu chứng lâm sàng, chỉ số xét nghiệm máu, điện tâm đồ và kết luận chẩn đoán *có bệnh tim* hoặc *không có bệnh tim* của bác sĩ. Lãnh đạo bệnh viện muốn dùng mô hình học máy để xây dựng hệ thống tự động sàng lọc người đến khám bệnh tim trong tương lai. Có một số nhận định sau:$QMD$,
    '[{"key":"a","text":"Bệnh viện nên sử dụng mô hình học máy có giám sát để xây dựng hệ thống này."},{"key":"b","text":"Kết luận chẩn đoán của bác sĩ đối với mỗi hồ sơ khám bệnh nêu trên là nhãn của dữ liệu."},{"key":"c","text":"Sử dụng toàn bộ 20 000 hồ sơ nói trên để tạo tập dữ liệu huấn luyện mô hình học máy, sau đó sử dụng một phần tập dữ liệu này để đánh giá mô hình."},{"key":"d","text":"Trong trường hợp hệ thống dự đoán một người đến khám là có bệnh tim, bác sĩ có thể tiếp tục sử dụng hệ thống để xác định loại bệnh tim (bệnh van tim, bệnh cơ tim,...) của người đó."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES (
    '66d7f6cd-b409-499a-a222-0ccc58938065'::uuid,
    '{"a":true,"b":true,"c":false,"d":false}'::jsonb,
    $EXP$- **a) Đúng:** Dữ liệu đã có kết luận chẩn đoán sẵn nên dùng **Học máy có giám sát (Supervised Learning)**.
- **b) Đúng:** Kết luận *có bệnh tim* / *không có bệnh tim* là nhãn đầu ra của bài toán phân loại nhị phân.
- **c) Sai:** Không được đánh giá mô hình bằng dữ liệu đã nằm trong tập huấn luyện (gây rò rỉ dữ liệu / quá khớp); phải tách riêng tập huấn luyện và tập kiểm thử.
- **d) Sai:** Mô hình chỉ được huấn luyện với 2 nhãn *có* / *không có bệnh tim*, không thể phân loại chi tiết từng loại bệnh tim.$EXP$
  )
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  -- [2026-l1-0505-tf05] 11-F-ICT (true_false)
  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '670c6602-6b3d-4001-a2a0-a2c7d40100ea'::uuid, v_11f_ict, NULL, 'true_false_group', 'van_dung', 'ict',
    $QMD$> 🏛️ **Nguồn:** Đề thi chính thức TN THPT 2026 – Bộ GD&ĐT (Mã 0505, Phần II - Câu 5, Định hướng THƯD)

Một công ty vận tải đường bộ quản lí dữ liệu vận chuyển hành khách với cơ sở dữ liệu gồm các bảng sau:
- **HANH_KHACH**(`maHK`, `tenHK`): lưu mã hành khách, tên hành khách; mỗi mã xác định duy nhất một hành khách.
- **XE**(`maXe`, `bienSo`, `soLuongGhe`): lưu mã xe, biển số xe, số lượng ghế; mỗi xe có một mã duy nhất và một biển số duy nhất.
- **VE_XE**(`maVe`, `maHK`, `maXe`, `soGhe`, `ngayDi`, `gioDi`, `diemDon`, `diemTra`): lưu mã vé, mã hành khách, mã xe, số ghế, ngày đi, giờ đi, điểm đón, điểm trả khách.

Có một số nhận xét về việc sử dụng phần mềm để tạo và khai thác cơ sở dữ liệu trên:$QMD$,
    '[{"key":"a","text":"Để tạo cấu trúc bảng HANH_KHACH, có các thao tác sau cần thực hiện: Tạo bảng mới; Đặt tên bảng; Tạo và xác định kiểu dữ liệu cho các trường; Thiết lập khóa chính."},{"key":"b","text":"Để đảm bảo tính nhất quán của dữ liệu, trước khi nhập dữ liệu cho bảng VE_XE, cần nhập dữ liệu cho bảng HANH_KHACH và XE."},{"key":"c","text":"Trong bảng XE, không thể thiết lập bienSo làm khóa chính và tự động tăng."},{"key":"d","text":"Để đưa ra thông tin gồm tên và số ghế của hành khách đi xe có biển số “10A-123.45” và có điểm trả là “Hà Nội”, cần thực hiện truy vấn với: Các trường chọn: HANH_KHACH.tenHK, VE_XE.soGhe; Liên kết bảng: HANH_KHACH và VE_XE qua maHK; HANH_KHACH và XE qua maXe; Điều kiện: XE.bienSo = “10A-123.45” và VE_XE.diemTra = “Hà Nội”."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES (
    '670c6602-6b3d-4001-a2a0-a2c7d40100ea'::uuid,
    '{"a":true,"b":true,"c":true,"d":false}'::jsonb,
    $EXP$- **a) Đúng:** Quy trình đầy đủ khi tạo cấu trúc bảng trong HQTCSDL.
- **b) Đúng:** Do toàn vẹn tham chiếu khóa ngoài (`maHK`, `maXe`), phải có dữ liệu bảng cha `HANH_KHACH` và `XE` trước khi nhập bảng con `VE_XE`.
- **c) Đúng:** `bienSo` có dạng chuỗi kí tự (`"10A-123.45"`), không phải kiểu số nguyên nên không thể thiết lập tính năng tự động tăng (`AUTO_INCREMENT`).
- **d) Sai:** Bảng `HANH_KHACH` không có cột `maXe`; liên kết đúng phải là **`VE_XE` và `XE` qua `maXe`**.$EXP$
  )
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  -- [2026-l1-0505-tf06] 12-F-ICT (true_false)
  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'a44c40ef-ad94-4b98-ac2d-c29257bacd5b'::uuid, v_12f_ict, NULL, 'true_false_group', 'van_dung', 'ict',
    $QMD$> 🏛️ **Nguồn:** Đề thi chính thức TN THPT 2026 – Bộ GD&ĐT (Mã 0505, Phần II - Câu 6, Định hướng THƯD)

Khoa Mắt của một bệnh viện muốn xây dựng một trang web giới thiệu các gói phẫu thuật tật khúc xạ mắt. Trang web cần có thư viện đa phương tiện gồm ảnh trang thiết bị phẫu thuật, video phỏng vấn bệnh nhân và một biểu mẫu đặt lịch khám trực tuyến (nhập họ tên, số điện thoại, ngày giờ muốn khám). Phòng CNTT dự định dùng một phần mềm tạo trang web. Có một số nhận xét sau:$QMD$,
    '[{"key":"a","text":"Để chèn hình ảnh các trang thiết bị y tế vào trang web, tệp ảnh đó bắt buộc phải được chuyển đổi sang tệp có phần mở rộng là .html."},{"key":"b","text":"Các phần mềm tạo trang web cung cấp công cụ để thiết kế được biểu mẫu đặt lịch khám với các thông tin đã nêu."},{"key":"c","text":"Sau khi xuất bản, nếu bổ sung thêm các video mới mà không xuất bản lại thì nội dung của trang web vẫn không thay đổi."},{"key":"d","text":"Để trang web tải nhanh ảnh khi xem bằng điện thoại di động, nên sử dụng phần mềm xử lí ảnh chuyên dụng để giảm độ phân giải của ảnh trước khi tải lên thư viện đa phương tiện của trang web."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES (
    'a44c40ef-ad94-4b98-ac2d-c29257bacd5b'::uuid,
    '{"a":false,"b":true,"c":true,"d":true}'::jsonb,
    $EXP$- **a) Sai:** Tệp ảnh dùng các định dạng ảnh như `.jpg`, `.png`, `.webp` — không chuyển thành `.html`.
- **b) Đúng:** Phần mềm tạo web hỗ trợ trực tiếp khối biểu mẫu hoặc nhúng biểu mẫu trực tuyến.
- **c) Đúng:** Các chỉnh sửa sau khi xuất bản chỉ có hiệu lực trên bản công khai khi nhấn **xuất bản lại (re-publish)**.
- **d) Đúng:** Tối ưu kích thước/độ phân giải ảnh trước khi tải lên giúp giảm dung lượng tải, tăng tốc độ mở trang trên điện thoại.$EXP$
  )
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  -- [2026-l1-0504-tf01] 12-F (true_false)
  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '18835644-81bb-4da6-a6c4-442e1f97e001'::uuid, v_12f, NULL, 'true_false_group', 'van_dung', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi chính thức TN THPT 2026 – Bộ GD&ĐT (Mã 0504, Phần II - Câu 1)

Người quản trị trang web Đoàn thanh niên của một trường THPT đã tạo biểu mẫu bằng đoạn mã HTML sau để học sinh đăng kí tham gia các hoạt động văn nghệ, thể thao:

```html
<form action="dangki.php">
  Họ tên: <input type="text" name="hoten" value="">
  Email: <input type="email" name="email" value="">
  <input type="submit" value="Đăng kí">
</form>
```

Có một số nhận xét sau về đoạn mã trên:$QMD$,
    '[{"key":"a","text":"Biểu mẫu này có hai ô nhập dữ liệu và một nút gửi dữ liệu."},{"key":"b","text":"Giá trị của thuộc tính value của hai ô nhập dữ liệu không được để trống."},{"key":"c","text":"Nếu nhập dữ liệu vào biểu mẫu và nhấn nút Đăng kí thì dữ liệu được gửi đến trang dangki.php."},{"key":"d","text":"Để học sinh chỉ được lựa chọn một trong hai loại hoạt động Văn nghệ hoặc Thể thao khi đăng kí tham gia, cần chèn thêm hai dòng sau vào đoạn mã tạo biểu mẫu trên: <input type=\"radio\" name=\"optvannghe\">Văn nghệ và <input type=\"radio\" name=\"optthethao\">Thể thao"}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES (
    '18835644-81bb-4da6-a6c4-442e1f97e001'::uuid,
    '{"a":true,"b":false,"c":true,"d":false}'::jsonb,
    $EXP$- **a) Đúng:** Gồm 2 ô nhập (`type="text"`, `type="email"`) và 1 nút gửi (`type="submit"`).
- **b) Sai:** `value=""` hoàn toàn hợp lệ và thường để trống để người dùng nhập liệu.
- **c) Đúng:** Thuộc tính `action="dangki.php"` chỉ định địa chỉ xử lí dữ liệu khi nhấn nút submit.
- **d) Sai:** Muốn chỉ chọn **một trong hai** nút radio, hai thẻ `<input type="radio">` **bắt buộc phải có cùng giá trị thuộc tính `name`** (ở đây đặt khác nhau `optvannghe` và `optthethao` nên chọn được cả hai).$EXP$
  )
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  -- [2026-l1-0504-tf02] 12-B (true_false)
  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'aa9beb09-cc84-4d51-a8b5-99626313c270'::uuid, v_12b, NULL, 'true_false_group', 'van_dung', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi chính thức TN THPT 2026 – Bộ GD&ĐT (Mã 0504, Phần II - Câu 2)

Một nhóm giảng viên của trường đại học A được cử đi tập huấn năng lực số cho cán bộ tại một số xã vùng cao. Địa điểm tập huấn đã được trang bị đầy đủ hệ thống cáp quang và hạ tầng kết nối Internet. Lãnh đạo nhà trường giao hai nhiệm vụ: (1) gửi báo cáo cuối mỗi ngày đến email `baocao@dha.edu.vn`; (2) ba ngày một lần đăng bài viết lên website `https://dha.edu.vn`. Khi tìm hiểu tình huống trên, có các nhận định sau:$QMD$,
    '[{"key":"a","text":"https trong địa chỉ website https://dha.edu.vn là giao thức truyền tải thư điện tử."},{"key":"b","text":"Tên miền website của trường đại học A đóng vai trò là một địa chỉ thay thế cho địa chỉ IP của máy chủ web."},{"key":"c","text":"Trong trường hợp máy chủ thư điện tử của trường đại học A thay đổi địa chỉ IP, trưởng nhóm vẫn có thể gửi báo cáo thành công đến địa chỉ email đã được cung cấp."},{"key":"d","text":"Học viên cần sử dụng điện thoại thông minh kết nối trực tiếp vào bộ chuyển mạch (Switch) để xem tài liệu học tập được cung cấp trên website của trường đại học A."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES (
    'aa9beb09-cc84-4d51-a8b5-99626313c270'::uuid,
    '{"a":false,"b":true,"c":true,"d":false}'::jsonb,
    $EXP$- **a) Sai:** `https` là giao thức truyền tải siêu văn bản bảo mật cho web, không phải giao thức thư điện tử.
- **b) Đúng:** Tên miền giúp thay thế địa chỉ IP số khó nhớ thông qua hệ thống DNS.
- **c) Đúng:** Khi máy chủ email đổi IP, hệ thống DNS cập nhật địa chỉ IP mới ứng với tên miền `dha.edu.vn`, nên gửi tới `baocao@dha.edu.vn` vẫn thành công.
- **d) Sai:** Điện thoại thông minh kết nối Internet qua **Wi-Fi (Access Point)** hoặc mạng di động, không cắm trực tiếp cáp mạng vào Switch.$EXP$
  )
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  -- [2026-l1-0504-tf03] 11-F-CS (true_false)
  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '8e9733d6-f1ad-4177-a38c-0ed61572eb42'::uuid, v_11f_cs, NULL, 'true_false_group', 'van_dung', 'cs',
    $QMD$> 🏛️ **Nguồn:** Đề thi chính thức TN THPT 2026 – Bộ GD&ĐT (Mã 0504, Phần II - Câu 3, Định hướng KHMT)

Cho hàm sau viết bằng ngôn ngữ lập trình Python, trong đó `A` là một mảng gồm `n` số nguyên dương:

```python
1   def F(A, n):
2       j = 0
3       for i in range(n):
4           if A[i] % 2 != 0:
5               if A[j] % 2 == 0:
6                   t = A[i]
7                   A[i] = A[j]
8                   A[j] = t
9               j = j + 1
10      return A[0] + A[n - 1]
```

Sau khi tìm hiểu hàm trên, có các ý kiến sau:$QMD$,
    '[{"key":"a","text":"Hàm F có hai tham số."},{"key":"b","text":"Sau khi thực hiện hàm F, mảng A không tồn tại phần tử có giá trị chẵn nào có chỉ số lớn hơn chỉ số của phần tử có giá trị lẻ."},{"key":"c","text":"Nếu nhận vào hai đối số, mảng A là (2, 7, 6, 1, 4, 3, 5) và n = 7, thì hàm F trả về giá trị 9."},{"key":"d","text":"Với mảng A bất kì, giả sử mảng B được tạo ra bằng cách sao chép mảng A rồi hoán đổi vị trí của một số phần tử thì kết quả trả về của hai lần gọi hàm F(A, n) và F(B, n) là bằng nhau."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES (
    '8e9733d6-f1ad-4177-a38c-0ed61572eb42'::uuid,
    '{"a":true,"b":false,"c":true,"d":false}'::jsonb,
    $EXP$Hàm `F(A, n)` dồn toàn bộ các **phần tử lẻ lên đầu mảng**, các phần tử chẵn về cuối mảng:
- **a) Đúng:** Có 2 tham số là `A` và `n`.
- **b) Sai:** Do số lẻ đứng đầu và số chẵn đứng sau, mọi phần tử chẵn đều có chỉ số **lớn hơn** các phần tử lẻ.
- **c) Đúng:** Lần vết `(2,7,6,1,4,3,5)` → `(7,2,6,1,4,3,5)` → `(7,1,6,2,4,3,5)` → `(7,1,3,2,4,6,5)` → `(7,1,3,5,4,6,2)`. Trả về `A[0] + A[6] = 7 + 2 = 9`.
- **d) Sai:** Hoán đổi vị trí phần tử có thể thay đổi `A[0]` hoặc `A[n - 1]`, dẫn đến tổng `A[0] + A[n - 1]` thay đổi.$EXP$
  )
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  -- [2026-l1-0504-tf04] 12-F-CS (true_false)
  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '94a5c7ed-59fc-40c4-ae80-1d3117378f46'::uuid, v_12f_cs, NULL, 'true_false_group', 'van_dung', 'cs',
    $QMD$> 🏛️ **Nguồn:** Đề thi chính thức TN THPT 2026 – Bộ GD&ĐT (Mã 0504, Phần II - Câu 4, Định hướng KHMT)

Một hợp tác xã ứng dụng công nghệ IoT thu thập tự động dữ liệu gồm: loại đất, độ ẩm đất, nhiệt độ không khí, cường độ ánh sáng, giống cây trồng từ 2 000 lô đất trồng cây trong 5 vụ mùa. Cuối mỗi vụ, kĩ sư nông nghiệp kết luận tình trạng cây trồng là *khỏe mạnh* hoặc *bị sâu bệnh*. Hợp tác xã muốn dùng mô hình học máy xây dựng hệ thống dự đoán tình trạng cây trồng cho lô đất mới. Có các nhận định sau:$QMD$,
    '[{"key":"a","text":"Bài toán dự đoán tình trạng cây trồng thuộc loại bài toán học máy có giám sát."},{"key":"b","text":"Tình trạng khỏe mạnh hoặc bị sâu bệnh là các nhãn cần dự đoán."},{"key":"c","text":"Để dự đoán về tình trạng cây trồng cho một lô đất mới, hệ thống có thể đưa ra kết quả mà không cần dữ liệu về thời tiết hay loại đất của lô đất đó."},{"key":"d","text":"Hệ thống có thể thay thế hoàn toàn kĩ sư nông nghiệp trong việc ra quyết định phun thuốc bảo vệ thực vật."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES (
    '94a5c7ed-59fc-40c4-ae80-1d3117378f46'::uuid,
    '{"a":true,"b":true,"c":false,"d":false}'::jsonb,
    $EXP$- **a) Đúng:** Dữ liệu huấn luyện đã được kĩ sư gán nhãn nên thuộc **Học máy có giám sát**.
- **b) Đúng:** Hai trạng thái *khỏe mạnh* / *bị sâu bệnh* là nhãn mục tiêu cần dự đoán.
- **c) Sai:** Thời tiết (nhiệt độ, ánh sáng) và loại đất là các đặc trưng đầu vào quan trọng; thiếu chúng mô hình không thể dự đoán chính xác.
- **d) Sai:** Hệ thống chỉ hỗ trợ cảnh báo/tham khảo, không thể thay thế hoàn toàn quyết định chuyên môn của kĩ sư nông nghiệp.$EXP$
  )
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  -- [2026-l1-0504-tf05] 11-F-ICT (true_false)
  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'a6fcb756-c045-43b9-a367-4dbb7ad00454'::uuid, v_11f_ict, NULL, 'true_false_group', 'van_dung', 'ict',
    $QMD$> 🏛️ **Nguồn:** Đề thi chính thức TN THPT 2026 – Bộ GD&ĐT (Mã 0504, Phần II - Câu 5, Định hướng THƯD)

Một chủ nông trại dùng phần mềm để quản lí dữ liệu về các vườn cây với cơ sở dữ liệu gồm các bảng sau:
- **VUON_CAY**(`maVC`, `tenVC`, `diaDiem`, `dienTich`): lưu mã vườn, tên vườn, địa điểm, diện tích; mỗi mã xác định duy nhất một vườn.
- **LOAI_CAY**(`maLC`, `tenLC`): lưu mã loại cây, tên loại cây; mỗi mã xác định duy nhất một loại cây.
- **THONG_KE**(`maVC`, `maLC`, `namTK`, `soLuong`, `sanLuong`): lưu mã vườn, mã loại cây, năm thống kê, số lượng và sản lượng (kg) từng năm.

Có một số nhận xét sau:$QMD$,
    '[{"key":"a","text":"Để tạo cấu trúc bảng LOAI_CAY, có các thao tác sau cần thực hiện: Tạo bảng mới; Đặt tên bảng; Tạo và xác định kiểu dữ liệu cho các trường; Thiết lập khóa chính."},{"key":"b","text":"Trong bảng LOAI_CAY, không thể thiết lập trường maLC có kiểu số nguyên và tự động tăng."},{"key":"c","text":"Để đảm bảo tính nhất quán của dữ liệu, khi nhập dữ liệu cho trường maVC của bảng THONG_KE, cần nhập giá trị là một trong các giá trị đã có của trường maVC của bảng VUON_CAY."},{"key":"d","text":"Để đưa ra thông tin gồm tên loại cây, tên vườn và sản lượng của các loại cây trong các vườn có sản lượng năm 2025 lớn hơn 3 000 kg, cần thực hiện truy vấn với: Trường chọn: LOAI_CAY.tenLC, VUON_CAY.tenVC, THONG_KE.sanLuong; Liên kết: VUON_CAY và THONG_KE qua maVC; VUON_CAY và LOAI_CAY qua maLC; Điều kiện: THONG_KE.namTK = 2025 và THONG_KE.sanLuong > 3000."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES (
    'a6fcb756-c045-43b9-a367-4dbb7ad00454'::uuid,
    '{"a":true,"b":false,"c":true,"d":false}'::jsonb,
    $EXP$- **a) Đúng:** Quy trình chuẩn tạo bảng trong HQTCSDL.
- **b) Sai:** Trường khóa chính `maLC` hoàn toàn **có thể** thiết lập kiểu số nguyên và tự động tăng (`INT AUTO_INCREMENT`).
- **c) Đúng:** Đảm bảo ràng buộc toàn vẹn tham chiếu khóa ngoài `THONG_KE.maVC` tham chiếu `VUON_CAY.maVC`.
- **d) Sai:** Bảng `VUON_CAY` không có trường `maLC`; liên kết đúng phải là **`THONG_KE` và `LOAI_CAY` qua `maLC`**.$EXP$
  )
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  -- [2026-l1-0504-tf06] 12-F-ICT (true_false)
  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'bd5131e7-a2eb-446b-a693-2d8c375758af'::uuid, v_12f_ict, NULL, 'true_false_group', 'van_dung', 'ict',
    $QMD$> 🏛️ **Nguồn:** Đề thi chính thức TN THPT 2026 – Bộ GD&ĐT (Mã 0504, Phần II - Câu 6, Định hướng THƯD)

Một trường đại học phát động cuộc thi thiết kế website bằng phần mềm tạo trang web, gồm các trang: *Trang chủ* (tin tức nổi bật), *Giới thiệu* (tóm tắt thông tin các khoa và liên kết đến trang chi tiết của từng khoa), *Tuyển dụng* (thông báo tuyển dụng và biểu mẫu đăng kí dự tuyển). Một số nhận xét như sau:$QMD$,
    '[{"key":"a","text":"Nếu đưa logo của từng khoa vào trang Giới thiệu thì có thể thiết lập liên kết từ từng logo này đến trang chi tiết của khoa tương ứng."},{"key":"b","text":"Thanh điều hướng chỉ có ở Trang chủ để người dùng dễ dàng di chuyển giữa các trang trong website."},{"key":"c","text":"Có thể thiết kế biểu mẫu đã nêu bằng một công cụ trực tuyến phù hợp, sau đó chèn liên kết của biểu mẫu này vào trang Tuyển dụng."},{"key":"d","text":"Để xem được nội dung của website sau khi xuất bản, máy tính của người dùng cần sử dụng phần mềm tạo trang web."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES (
    'bd5131e7-a2eb-446b-a693-2d8c375758af'::uuid,
    '{"a":true,"b":false,"c":true,"d":false}'::jsonb,
    $EXP$- **a) Đúng:** Hình ảnh/logo trên trang web hoàn toàn có thể gắn siêu liên kết tới trang chi tiết tương ứng.
- **b) Sai:** Thanh điều hướng nên xuất hiện nhất quán ở **mọi trang** trong website để người dùng chuyển trang thuận tiện từ bất kì đâu.
- **c) Đúng:** Có thể tạo biểu mẫu bằng Google Forms/Microsoft Forms rồi nhúng hoặc gắn liên kết vào trang Tuyển dụng.
- **d) Sai:** Sau khi xuất bản, người dùng chỉ cần **trình duyệt web** (Chrome, Edge, Safari...) để xem, không cần phần mềm tạo trang web.$EXP$
  )
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  -- [2026-l2-0501-q01] 12-D (mcq)
  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '89c88411-e29d-441a-ad81-c1874fd6860c'::uuid, v_12d, NULL, 'mcq', 'hieu', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi chính thức TN THPT 2026 (Lần 2) – Bộ GD&ĐT (Mã 0501, Câu 1)

Khi thấy bài đăng trên một diễn đàn trực tuyến có nội dung xúc phạm một người bạn của mình, em cần thực hiện hành động nào sau đây để thể hiện việc ứng xử nhân văn trong không gian mạng?$QMD$,
    '[{"key":"A","text":"Phản ánh bài đăng với người quản trị diễn đàn trực tuyến đó."},{"key":"B","text":"Đăng bài công kích người viết để bảo vệ bạn của mình."},{"key":"C","text":"Chia sẻ bài đăng đó để nhiều người lên án người viết."},{"key":"D","text":"Bỏ qua bài đăng vì thấy không liên quan đến mình."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES (
    '89c88411-e29d-441a-ad81-c1874fd6860c'::uuid,
    '{"answer":"A"}'::jsonb,
    $EXP$**Báo cáo/phản ánh bài đăng vi phạm với quản trị viên** giúp gỡ bỏ nội dung xúc phạm đúng quy định, tránh làm lan rộng xung đột hay bạo lực mạng.$EXP$
  )
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  -- [2026-l2-0501-q02] 12-F (mcq)
  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'efed7399-d1fa-4b3b-a74b-f26970a557a8'::uuid, v_12f, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi chính thức TN THPT 2026 (Lần 2) – Bộ GD&ĐT (Mã 0501, Câu 2)

Trong HTML, để định dạng văn bản trong phần tử `div`, sử dụng thuộc tính nào sau đây?$QMD$,
    '[{"key":"A","text":"alt"},{"key":"B","text":"style"},{"key":"C","text":"hidden"},{"key":"D","text":"name"}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES (
    'efed7399-d1fa-4b3b-a74b-f26970a557a8'::uuid,
    '{"answer":"B"}'::jsonb,
    $EXP$Thuộc tính **`style`** dùng để khai báo CSS nội tuyến (inline CSS) định dạng trực tiếp cho phần tử HTML như `<div>`.$EXP$
  )
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  -- [2026-l2-0501-q03] 10-F (mcq)
  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '45cb20ff-8c3c-40a1-a943-92dc19a1eb6a'::uuid, v_10f, NULL, 'mcq', 'van_dung', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi chính thức TN THPT 2026 (Lần 2) – Bộ GD&ĐT (Mã 0501, Câu 3)

Tìm hiểu đoạn chương trình viết bằng Python sau:

```python
1  s = "ABDDCA"
2  k = 0
3  for i in range(6):
4      if s[i] == s[5 - i]: k = k + 1
5      else: k = k * 2
6  print(k)
```

Sau khi thực hiện đoạn chương trình trên, giá trị nào sau đây được hiển thị trên màn hình?$QMD$,
    '[{"key":"A","text":"9."},{"key":"B","text":"8."},{"key":"C","text":"18."},{"key":"D","text":"16."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES (
    '45cb20ff-8c3c-40a1-a943-92dc19a1eb6a'::uuid,
    '{"answer":"A"}'::jsonb,
    $EXP$Lần vết với `s = "ABDDCA"` (chỉ số 0..5):
- `i = 0`: `s[0]="A" == s[5]="A"` → `k = 0 + 1 = 1`.
- `i = 1`: `s[1]="B" != s[4]="C"` → `k = 1 * 2 = 2`.
- `i = 2`: `s[2]="D" == s[3]="D"` → `k = 2 + 1 = 3`.
- `i = 3`: `s[3]="D" == s[2]="D"` → `k = 3 + 1 = 4`.
- `i = 4`: `s[4]="C" != s[1]="B"` → `k = 4 * 2 = 8`.
- `i = 5`: `s[5]="A" == s[0]="A"` → `k = 8 + 1 = 9`. In ra **9**.$EXP$
  )
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  -- [2026-l2-0501-q04] 12-A (mcq)
  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'c2049178-1887-4340-a07a-0a3742824643'::uuid, v_12a, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi chính thức TN THPT 2026 (Lần 2) – Bộ GD&ĐT (Mã 0501, Câu 4)

Phương án nào sau đây chỉ ra một quy đổi đúng của đơn vị lưu trữ dữ liệu?$QMD$,
    '[{"key":"A","text":"1 GB = 1024 MB."},{"key":"B","text":"1 GB = 8 MB."},{"key":"C","text":"1 MB = 8 GB."},{"key":"D","text":"1 MB = 1024 GB."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES (
    'c2049178-1887-4340-a07a-0a3742824643'::uuid,
    '{"answer":"A"}'::jsonb,
    $EXP$Trong hệ nhị phân lưu trữ dữ liệu: `1 Byte = 8 bit`, `1 KB = 1024 B`, `1 MB = 1024 KB`, **`1 GB = 1024 MB`**, `1 TB = 1024 GB`.$EXP$
  )
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  -- [2026-l2-0501-q05] 12-F (mcq)
  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '922fea36-9de9-4c07-a72b-fa718b06c6fd'::uuid, v_12f, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi chính thức TN THPT 2026 (Lần 2) – Bộ GD&ĐT (Mã 0501, Câu 5)

Phần tử HTML nào sau đây thường được dùng để khai báo thông tin bản quyền của một website?$QMD$,
    '[{"key":"A","text":"footer"},{"key":"B","text":"header"},{"key":"C","text":"label"},{"key":"D","text":"nav"}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES (
    '922fea36-9de9-4c07-a72b-fa718b06c6fd'::uuid,
    '{"answer":"A"}'::jsonb,
    $EXP$Phần tử ngữ nghĩa **`<footer>`** dùng cho phần chân trang web, thường chứa thông tin bản quyền, liên hệ và liên kết phụ.$EXP$
  )
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  -- [2026-l2-0501-q06] 12-A (mcq)
  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '53a64f83-c880-485a-ab42-98144359d4d4'::uuid, v_12a, NULL, 'mcq', 'hieu', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi chính thức TN THPT 2026 (Lần 2) – Bộ GD&ĐT (Mã 0501, Câu 6)

Nhận định nào sau đây là đúng khi nói về chất lượng nội dung do Trí tuệ nhân tạo tạo sinh đưa ra?$QMD$,
    '[{"key":"A","text":"Luôn luôn logic và cô đọng."},{"key":"B","text":"Luôn luôn chính xác về mặt khoa học."},{"key":"C","text":"Có thể chứa thông tin sai lệch."},{"key":"D","text":"Không thể có dạng ảnh với độ phân giải cao."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES (
    '53a64f83-c880-485a-ab42-98144359d4d4'::uuid,
    '{"answer":"C"}'::jsonb,
    $EXP$AI tạo sinh có thể gặp hiện tượng “ảo giác” (hallucination) và **tạo ra thông tin sai lệch**, nên người dùng luôn phải kiểm chứng lại.$EXP$
  )
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  -- [2026-l2-0501-q07] 11-F (mcq)
  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '2e8a0c6b-6a7c-4663-a3e0-0b6f8b6de913'::uuid, v_11f, NULL, 'mcq', 'hieu', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi chính thức TN THPT 2026 (Lần 2) – Bộ GD&ĐT (Mã 0501, Câu 7)

Bảng **DAT_DAI**(`maDP`, `nam`, `dtNN`, `dtLN`, `dtO`) lưu thông tin mã địa phương, năm, diện tích các loại đất nông nghiệp, lâm nghiệp và đất ở được phân cho các địa phương từ năm 2023 đến năm 2025. Câu truy vấn SQL nào sau đây đưa ra **diện tích đất nông nghiệp** của các địa phương trong **năm 2024**?$QMD$,
    '[{"key":"A","text":"select dtLN from DAT_DAI where nam < 2025;"},{"key":"B","text":"select dtLN from DAT_DAI where nam = 2024;"},{"key":"C","text":"select dtNN from DAT_DAI where nam = 2024;"},{"key":"D","text":"select dtNN from DAT_DAI where nam < 2025;"}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES (
    '2e8a0c6b-6a7c-4663-a3e0-0b6f8b6de913'::uuid,
    '{"answer":"C"}'::jsonb,
    $EXP$Cột diện tích đất nông nghiệp là `dtNN` (`dtLN` là đất lâm nghiệp) và điều kiện chỉ lấy năm 2024 là `where nam = 2024;` → `select dtNN from DAT_DAI where nam = 2024;`.$EXP$
  )
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  -- [2026-l2-0501-q08] 12-D (mcq)
  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'e8fce9a8-35c8-4bbc-a82e-031172349e51'::uuid, v_12d, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi chính thức TN THPT 2026 (Lần 2) – Bộ GD&ĐT (Mã 0501, Câu 8)

Giao tiếp trong không gian mạng có đặc điểm nào sau đây?$QMD$,
    '[{"key":"A","text":"Không phụ thuộc không gian và thời gian."},{"key":"B","text":"Tránh được nguy cơ bị lộ thông tin cá nhân."},{"key":"C","text":"Luôn luôn truyền tải thông tin kịp thời."},{"key":"D","text":"Không thể giao tiếp bằng đa phương tiện."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES (
    'e8fce9a8-35c8-4bbc-a82e-031172349e51'::uuid,
    '{"answer":"A"}'::jsonb,
    $EXP$Ưu điểm nổi bật của giao tiếp trên không gian mạng là **không phụ thuộc vào khoảng cách địa lí (không gian) và thời gian**.$EXP$
  )
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  -- [2026-l2-0501-q09] 10-F (mcq)
  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'b9a7ad01-123d-4eff-a881-34ab7a72fac7'::uuid, v_10f, NULL, 'mcq', 'van_dung', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi chính thức TN THPT 2026 (Lần 2) – Bộ GD&ĐT (Mã 0501, Câu 9)

Tìm hiểu đoạn chương trình viết bằng Python sau, trong đó `A` là một dãy gồm `n` số nguyên dương:

```python
1  d = A[1] - A[0]
2  t = True
3  for i in range(1, n):
4      t = t and (A[i] - A[i - 1] == d)
```

Dãy `A` cần có tính chất nào sau đây để sau khi thực hiện đoạn chương trình trên, biến `t` luôn có giá trị logic là `True`?$QMD$,
    '[{"key":"A","text":"Là một dãy giảm dần."},{"key":"B","text":"Là một cấp số cộng."},{"key":"C","text":"Là một dãy tăng dần."},{"key":"D","text":"Là một cấp số nhân."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES (
    'b9a7ad01-123d-4eff-a881-34ab7a72fac7'::uuid,
    '{"answer":"B"}'::jsonb,
    $EXP$Vòng lặp kiểm tra với mọi `i` từ `1` đến `n - 1` xem hiệu `A[i] - A[i - 1]` có luôn bằng hằng số `d = A[1] - A[0]` hay không. Đó chính là định nghĩa của **cấp số cộng**.$EXP$
  )
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  -- [2026-l2-0501-q10] 12-F (mcq)
  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'c44a9c17-46d5-4b80-a3a7-34d77e2aaa10'::uuid, v_12f, NULL, 'mcq', 'van_dung', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi chính thức TN THPT 2026 (Lần 2) – Bộ GD&ĐT (Mã 0501, Câu 10)

Một trang web có một khối với chiều rộng **540 pixel** được dùng để hiển thị ảnh. Phương án nào sau đây nêu đúng số lượng ảnh tối đa có thể được xếp trên một hàng trong khối này? Biết rằng mỗi thẻ `<img>` được áp dụng bộ chọn CSS sau:

```css
img {width: 100px; padding: 3px; border: 2px solid gray; margin: 3px;}
```$QMD$,
    '[{"key":"A","text":"3."},{"key":"B","text":"2."},{"key":"C","text":"5."},{"key":"D","text":"4."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES (
    'c44a9c17-46d5-4b80-a3a7-34d77e2aaa10'::uuid,
    '{"answer":"D"}'::jsonb,
    $EXP$Theo mô hình hộp CSS (Box Model), tổng chiều rộng mỗi ảnh chiếm trên một hàng gồm cả lề trái và lề phải:
`W = width + 2 × (padding + border + margin) = 100 + 2 × (3 + 2 + 3) = 116 px`.
Số ảnh tối đa trong khối `540 px`: `540 // 116 = 4` ảnh (`4 × 116 = 464 px ≤ 540 px`, còn `5 × 116 = 580 px > 540 px`).$EXP$
  )
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  -- [2026-l2-0501-q11] 12-B (mcq)
  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '937c5ce0-650c-4c6a-a158-6ebbbe184ef7'::uuid, v_12b, NULL, 'mcq', 'hieu', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi chính thức TN THPT 2026 (Lần 2) – Bộ GD&ĐT (Mã 0501, Câu 11)

Một mạng LAN có kết nối với Internet được lắp đặt từ các thiết bị: Cáp mạng, Switch và Modem-Router (Modem tích hợp Router). Nguyên nhân nào sau đây dẫn đến hiện tượng **một máy tính chia sẻ được tài liệu với các máy tính khác trong cùng mạng nhưng không truy cập được Internet**?$QMD$,
    '[{"key":"A","text":"Cáp mạng kết nối giữa máy tính đó và Switch bị lỗi."},{"key":"B","text":"Thiết bị Switch trong mạng không hoạt động."},{"key":"C","text":"Bộ giao tiếp mạng (NIC) của máy tính đó bị hỏng."},{"key":"D","text":"Modem-Router hoặc đường truyền Internet gặp sự cố."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES (
    '937c5ce0-650c-4c6a-a158-6ebbbe184ef7'::uuid,
    '{"answer":"D"}'::jsonb,
    $EXP$Máy tính vẫn chia sẻ được tệp trong mạng LAN chứng tỏ NIC, cáp mạng và Switch hoạt động bình thường. Nguyên nhân không ra được Internet là do **Modem-Router hoặc đường truyền Internet từ nhà mạng gặp sự cố**.$EXP$
  )
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  -- [2026-l2-0501-q12] 12-B (mcq)
  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '348b76c2-926a-4aad-a2ac-e5eead4dd775'::uuid, v_12b, NULL, 'mcq', 'hieu', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi chính thức TN THPT 2026 (Lần 2) – Bộ GD&ĐT (Mã 0501, Câu 12)

Một văn phòng có 30 máy tính đã được kết nối bằng cáp mạng với một Switch để tạo thành mạng LAN. Trong văn phòng còn có một Modem-Router (Modem tích hợp Router) đã được kết nối với Internet. Để các máy tính trong văn phòng truy cập được Internet, cần thực hiện theo cách nào sau đây?$QMD$,
    '[{"key":"A","text":"Thay Switch bằng Modem-Router."},{"key":"B","text":"Thay Switch bằng Access Point."},{"key":"C","text":"Kết nối Switch vào cổng WAN của Modem-Router."},{"key":"D","text":"Kết nối Switch vào cổng LAN của Modem-Router."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES (
    '348b76c2-926a-4aad-a2ac-e5eead4dd775'::uuid,
    '{"answer":"D"}'::jsonb,
    $EXP$Cổng WAN của Modem-Router đã dùng để nối đường truyền Internet từ nhà cung cấp; muốn cấp Internet cho mạng nội bộ qua Switch phải **kết nối Switch vào cổng LAN của Modem-Router**.$EXP$
  )
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  -- [2026-l2-0501-q13] 12-D (mcq)
  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'f54dd8ef-0e3d-4b2d-ae37-bacf8f32dd84'::uuid, v_12d, NULL, 'mcq', 'hieu', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi chính thức TN THPT 2026 (Lần 2) – Bộ GD&ĐT (Mã 0501, Câu 13)

Bạn A nhận được tin nhắn riêng từ một thành viên trong cùng nhóm “Cộng đồng học tập AI” trên Zalo. Nội dung tin nhắn mời bạn A nhập thông tin cá nhân qua một đường liên kết (link) đính kèm để nhận quà là khóa học Trí tuệ nhân tạo miễn phí với số lượng có hạn. Để ứng xử an toàn và có văn hóa, bạn A cần thực hiện hành động nào sau đây?$QMD$,
    '[{"key":"A","text":"Chuyển tiếp tin nhắn đó sang các nhóm khác để mọi người cùng biết."},{"key":"B","text":"Xác thực thông tin về người gửi và khóa học trước khi ra quyết định."},{"key":"C","text":"Truy cập và điền thông tin cá nhân vào link đính kèm ngay lập tức."},{"key":"D","text":"Chuyển tiếp ngay tin nhắn vào nhóm cộng đồng và cảnh báo đó là lừa đảo."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES (
    'f54dd8ef-0e3d-4b2d-ae37-bacf8f32dd84'::uuid,
    '{"answer":"B"}'::jsonb,
    $EXP$Trước mọi liên kết lạ mời nhập thông tin cá nhân, ứng xử an toàn và văn minh nhất là **xác thực kỹ người gửi và chương trình trước khi quyết định** (không vội điền thông tin và cũng không vội quy chụp khi chưa kiểm chứng).$EXP$
  )
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  -- [2026-l2-0501-q14] 12-A (mcq)
  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '0e0f76de-7595-41cd-ad30-a11d1d990406'::uuid, v_12a, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi chính thức TN THPT 2026 (Lần 2) – Bộ GD&ĐT (Mã 0501, Câu 14)

Lĩnh vực nào sau đây nghiên cứu giải pháp giúp Trí tuệ nhân tạo có khả năng “nhìn” và xử lí ảnh từ camera?$QMD$,
    '[{"key":"A","text":"Mạng máy tính."},{"key":"B","text":"Thị giác máy tính."},{"key":"C","text":"Xử lí ngôn ngữ tự nhiên."},{"key":"D","text":"Điện toán đám mây."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES (
    '0e0f76de-7595-41cd-ad30-a11d1d990406'::uuid,
    '{"answer":"B"}'::jsonb,
    $EXP$**Thị giác máy tính (Computer Vision)** giúp máy tính thu nhận, phân tích và hiểu thông tin từ hình ảnh và video camera.$EXP$
  )
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  -- [2026-l2-0501-q15] 12-F (mcq)
  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '630fbce3-9c72-4603-a5ae-1feb29203247'::uuid, v_12f, NULL, 'mcq', 'van_dung', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi chính thức TN THPT 2026 (Lần 2) – Bộ GD&ĐT (Mã 0501, Câu 15)

Cho cây thư mục của một website như sau:

```text
website
├── home
│   └── index.html
└── images
    └── anh.jpg
```

Biết rằng trang chủ của website được hiển thị từ tệp `index.html`, đoạn mã HTML nào sau đây cần được bổ sung vào tệp `index.html` để chèn ảnh từ tệp `anh.jpg` vào trang web?$QMD$,
    '[{"key":"A","text":"<img src=\"images/anh.jpg\">"},{"key":"B","text":"<img src=\"anh.jpg\">"},{"key":"C","text":"<img src=\"/images/anh.jpg\">"},{"key":"D","text":"<img src=\"../images/anh.jpg\">"}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES (
    '630fbce3-9c72-4603-a5ae-1feb29203247'::uuid,
    '{"answer":"D"}'::jsonb,
    $EXP$Từ tệp `index.html` nằm trong thư mục `home/`, muốn sang thư mục anh em `images/` phải dùng `../` để đi lên thư mục cha `website/`, sau đó vào `images/anh.jpg` → **`<img src="../images/anh.jpg">`**.$EXP$
  )
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  -- [2026-l2-0501-q16] 12-A (mcq)
  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '9404ebbe-cd44-49bc-a763-ec6c104003ae'::uuid, v_12a, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi chính thức TN THPT 2026 (Lần 2) – Bộ GD&ĐT (Mã 0501, Câu 16)

Yếu tố nào sau đây ảnh hưởng đến chất lượng câu trả lời của một Chatbot trí tuệ nhân tạo?$QMD$,
    '[{"key":"A","text":"Băng thông Internet."},{"key":"B","text":"Dữ liệu huấn luyện."},{"key":"C","text":"Không gian lưu trữ."},{"key":"D","text":"Giao diện người dùng."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES (
    '9404ebbe-cd44-49bc-a763-ec6c104003ae'::uuid,
    '{"answer":"B"}'::jsonb,
    $EXP$Chất lượng, độ chính xác và độ khách quan của câu trả lời từ Chatbot AI phụ thuộc trực tiếp vào **chất lượng, độ đầy đủ và tính đa dạng của dữ liệu huấn luyện**.$EXP$
  )
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  -- [2026-l2-0501-q17] 12-F (mcq)
  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '1655b03e-8e22-4918-abdb-b2f93b61ef61'::uuid, v_12f, NULL, 'mcq', 'van_dung', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi chính thức TN THPT 2026 (Lần 2) – Bộ GD&ĐT (Mã 0501, Câu 17)

Cho đoạn mã HTML và CSS sau:

```html
<head><style>
  div {font-size: 60px;}
  .danhsach {color: red; text-decoration: underline;}
  #hocsinh {color: gray; font-size: 40px;}
</style></head>
<body>
  <div id="hocsinh">
    <div class="danhsach">Danh sách học sinh</div>
  </div>
</body>
```

Khi thực hiện đoạn mã trên, dòng chữ “Danh sách học sinh” sẽ được hiển thị trên trình duyệt web theo định dạng nào sau đây?$QMD$,
    '[{"key":"A","text":"Chữ màu đỏ, có gạch dưới và cỡ chữ 60 pixel."},{"key":"B","text":"Chữ màu xám, không gạch dưới và cỡ chữ 40 pixel."},{"key":"C","text":"Chữ màu xám, có gạch dưới và cỡ chữ 60 pixel."},{"key":"D","text":"Chữ màu đỏ, không gạch dưới và cỡ chữ 40 pixel."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES (
    '1655b03e-8e22-4918-abdb-b2f93b61ef61'::uuid,
    '{"answer":"A"}'::jsonb,
    $EXP$Dòng chữ nằm trực tiếp trong `<div class="danhsach">`:
- Bộ chọn `#hocsinh` chỉ áp dụng cho `div` cha; tính kế thừa luôn có độ ưu tiên **thấp hơn** luật áp dụng trực tiếp.
- Trên `div` con, bộ chọn thẻ `div` đặt `font-size: 60px` và bộ chọn lớp `.danhsach` đặt `color: red; text-decoration: underline;` → **Chữ màu đỏ, có gạch dưới và cỡ chữ 60 pixel**.$EXP$
  )
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  -- [2026-l2-0501-q18] 10-F (mcq)
  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'f977a376-2d86-4ad4-a004-f7a7d4201322'::uuid, v_10f, NULL, 'mcq', 'van_dung', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi chính thức TN THPT 2026 (Lần 2) – Bộ GD&ĐT (Mã 0501, Câu 18)

Tìm hiểu đoạn chương trình viết bằng Python sau:

```python
1  A = [3, 5, 6, 1, 4, 2]
2  B = [5, 1, 2]
3  m, n, S, j = 6, 3, 0, 0
4  for i in range(m):
5      if j < n and A[i] == B[j]:
6          S = S + i * j
7          j = j + 1
```

Sau khi thực hiện đoạn chương trình trên, biến `S` có giá trị nào sau đây?$QMD$,
    '[{"key":"A","text":"13."},{"key":"B","text":"10."},{"key":"C","text":"3."},{"key":"D","text":"0."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES (
    'f977a376-2d86-4ad4-a004-f7a7d4201322'::uuid,
    '{"answer":"A"}'::jsonb,
    $EXP$Lần vết với `A = [3,5,6,1,4,2]`, `B = [5,1,2]`:
- `i = 1`: `A[1] = 5 == B[0]` → `S = 0 + 1 × 0 = 0`, `j = 1`.
- `i = 3`: `A[3] = 1 == B[1]` → `S = 0 + 3 × 1 = 3`, `j = 2`.
- `i = 5`: `A[5] = 2 == B[2]` → `S = 3 + 5 × 2 = 13`, `j = 3`.
Vậy `S = 13`.$EXP$
  )
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  -- [2026-l2-0501-q19] 11-F (mcq)
  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '2fbe5094-86c0-409c-aa39-64972e7fb5d9'::uuid, v_11f, NULL, 'mcq', 'hieu', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi chính thức TN THPT 2026 (Lần 2) – Bộ GD&ĐT (Mã 0501, Câu 19)

Phương án nào sau đây **không** nêu đúng một ràng buộc dữ liệu của bảng trong cơ sở dữ liệu quan hệ?$QMD$,
    '[{"key":"A","text":"Bộ giá trị của hai bản ghi bất kì không được trùng nhau hoàn toàn."},{"key":"B","text":"Ô dữ liệu tại trường khóa của một bản ghi bất kì có thể để trống."},{"key":"C","text":"Không có bất kì ô dữ liệu nào của bảng chứa nhiều hơn một giá trị."},{"key":"D","text":"Dữ liệu của một trường phải thỏa mãn một điều kiện xác định."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES (
    '2fbe5094-86c0-409c-aa39-64972e7fb5d9'::uuid,
    '{"answer":"B"}'::jsonb,
    $EXP$Theo ràng buộc toàn vẹn thực thể (Entity Integrity), giá trị tại **trường khóa chính không được để trống (`NOT NULL`)** và không được trùng lặp.$EXP$
  )
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  -- [2026-l2-0501-q20] 12-F (mcq)
  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '046ccdf4-a76d-49a6-ab18-28670d4a4d3b'::uuid, v_12f, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi chính thức TN THPT 2026 (Lần 2) – Bộ GD&ĐT (Mã 0501, Câu 20)

Khi tạo biểu mẫu trong HTML, khai báo nào sau đây được dùng để tạo ra một điều khiển nhập dữ liệu kí tự trên **nhiều dòng**?$QMD$,
    '[{"key":"A","text":"<input type=\"text\">"},{"key":"B","text":"<textarea name=\"text\"></textarea>"},{"key":"C","text":"<label for=\"text\"></label>"},{"key":"D","text":"<select name=\"text\"></select>"}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES (
    '046ccdf4-a76d-49a6-ab18-28670d4a4d3b'::uuid,
    '{"answer":"B"}'::jsonb,
    $EXP$Thẻ **`<textarea>`** tạo vùng nhập văn bản nhiều dòng; `<input type="text">` chỉ nhập trên 1 dòng; `<select>` tạo danh sách thả xuống.$EXP$
  )
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  -- [2026-l2-0501-q21] 12-G (mcq)
  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '96af47ac-bd72-453b-af83-68be5622b44c'::uuid, v_12g, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi chính thức TN THPT 2026 (Lần 2) – Bộ GD&ĐT (Mã 0501, Câu 21)

Nghề nào sau đây thuộc nhóm nghề Quản trị trong ngành Công nghệ thông tin?$QMD$,
    '[{"key":"A","text":"Kĩ sư an toàn thông tin."},{"key":"B","text":"Kĩ thuật viên công nghệ thông tin."},{"key":"C","text":"Sửa chữa và bảo trì máy tính."},{"key":"D","text":"Bảo mật hệ thống thông tin."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES (
    '96af47ac-bd72-453b-af83-68be5622b44c'::uuid,
    '{"answer":"D"}'::jsonb,
    $EXP$Theo chương trình Tin học 12 GDPT 2018, nhóm nghề **Quản trị** gồm 3 nghề tiêu biểu: Quản trị mạng, **Bảo mật hệ thống thông tin**, và Quản trị và bảo trì hệ thống.$EXP$
  )
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  -- [2026-l2-0501-q22] 12-G (mcq)
  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'fae7ea0d-04b0-42a3-a3ba-8538a39cc253'::uuid, v_12g, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi chính thức TN THPT 2026 (Lần 2) – Bộ GD&ĐT (Mã 0501, Câu 22)

Phương án nào sau đây nêu đúng một công việc của nhóm nghề Thiết kế và lập trình?$QMD$,
    '[{"key":"A","text":"Kiểm thử chương trình."},{"key":"B","text":"Lập kế hoạch dự án."},{"key":"C","text":"Lắp đặt mạng máy tính."},{"key":"D","text":"Phân tích số liệu."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES (
    'fae7ea0d-04b0-42a3-a3ba-8538a39cc253'::uuid,
    '{"answer":"A"}'::jsonb,
    $EXP$Nhóm nghề **Thiết kế và lập trình** thực hiện thiết kế kiến trúc/thuật toán, viết mã nguồn và **kiểm thử chương trình**.$EXP$
  )
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  -- [2026-l2-0501-q23] 12-G (mcq)
  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '4f86bc63-cd50-47fb-a6ba-55f7eaca1128'::uuid, v_12g, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi chính thức TN THPT 2026 (Lần 2) – Bộ GD&ĐT (Mã 0501, Câu 23)

Người làm nghề nào sau đây cần phải thực hiện được công việc: *Lắp đặt và cấu hình cho các thiết bị như bộ định tuyến, tường lửa, bộ chuyển mạch*?$QMD$,
    '[{"key":"A","text":"Quản trị cơ sở dữ liệu."},{"key":"B","text":"Quản trị mạng máy tính."},{"key":"C","text":"Thiết kế đồ họa máy tính."},{"key":"D","text":"Thiết kế và lập trình."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES (
    '4f86bc63-cd50-47fb-a6ba-55f7eaca1128'::uuid,
    '{"answer":"B"}'::jsonb,
    $EXP$Lắp đặt, cấu hình và vận hành Router (bộ định tuyến), Firewall (tường lửa), Switch (bộ chuyển mạch) là công việc chuyên môn của nghề **Quản trị mạng máy tính**.$EXP$
  )
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  -- [2026-l2-0501-q24] 12-G (mcq)
  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '5d0a3ed2-c1c7-4777-a1ab-9931f8221208'::uuid, v_12g, NULL, 'mcq', 'biet', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi chính thức TN THPT 2026 (Lần 2) – Bộ GD&ĐT (Mã 0501, Câu 24)

Phương án nào sau đây chỉ ra một công việc của người làm nghề Bảo mật hệ thống thông tin?$QMD$,
    '[{"key":"A","text":"Phát hiện và ngăn chặn truy cập trái phép vào hệ thống."},{"key":"B","text":"Sửa chữa và thay thế các linh kiện bị hỏng của máy tính."},{"key":"C","text":"Thiết kế và lắp đặt hệ thống mạng máy tính."},{"key":"D","text":"Cài đặt và cập nhật hệ quản trị cơ sở dữ liệu."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES (
    '5d0a3ed2-c1c7-4777-a1ab-9931f8221208'::uuid,
    '{"answer":"A"}'::jsonb,
    $EXP$Nhiệm vụ trọng tâm của nghề **Bảo mật hệ thống thông tin** là giám sát an ninh, **phát hiện và ngăn chặn các hành vi truy cập trái phép hoặc tấn công mạng**.$EXP$
  )
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  -- [2026-l2-0501-tf01] 12-F (true_false)
  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'e50e5ad8-5cf5-40bb-a91f-5ad222feb9ba'::uuid, v_12f, NULL, 'true_false_group', 'van_dung', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi chính thức TN THPT 2026 (Lần 2) – Bộ GD&ĐT (Mã 0501, Phần II - Câu 1)

Một học sinh xây dựng một trang web theo dõi hoạt động thể thao của cá nhân. Trang này có đoạn mã HTML và CSS sau:

```html
1  <head> <style>
2      table, th, td {border: 2px solid black;}
3      th {background-color: yellow;}
4      ul {color: green;} </style> </head>
5  <body> <ul> <li>Bóng đá</li>
6              <li>Bóng rổ</li> </ul>
7      <table> <tr><th>Môn tập</th><th>Giờ tập</th></tr>
8              <tr><td>Bóng đá</td><td>17:00</td></tr> </table></body>
```

Có một số nhận xét sau về đoạn mã trên:$QMD$,
    '[{"key":"a","text":"Đoạn mã CSS trên có chứa các định dạng được áp dụng cho phần tử table."},{"key":"b","text":"Danh sách được tạo bởi đoạn mã HTML nêu trên là danh sách có thứ tự."},{"key":"c","text":"Các bộ chọn ở Dòng 2 được áp dụng để định dạng các ô tiêu đề th và ô dữ liệu td có nền màu vàng."},{"key":"d","text":"Nếu chèn bộ chọn li {color: red;} vào ngay trước Dòng 4 thì sau khi thực hiện đoạn mã trên, hai mục “Bóng rổ” và “Bóng đá” được hiển thị trên trình duyệt web với chữ màu xanh lá."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES (
    'e50e5ad8-5cf5-40bb-a91f-5ad222feb9ba'::uuid,
    '{"a":true,"b":false,"c":false,"d":false}'::jsonb,
    $EXP$- **a) Đúng:** Dòng 2 khai báo `table, th, td {border: 2px solid black;}` áp dụng cho phần tử `table`.
- **b) Sai:** Thẻ `<ul>` tạo **danh sách không có thứ tự** (Unordered List).
- **c) Sai:** Dòng 2 chỉ đặt viền đen (`border`); nền màu vàng nằm ở Dòng 3 và chỉ áp dụng cho `th`, không áp dụng cho `td`.
- **d) Sai:** `li {color: red;}` khớp **trực tiếp** lên thẻ `<li>`, còn `ul {color: green;}` chỉ kế thừa từ thẻ cha nên độ ưu tiên thấp hơn → hai mục hiển thị **chữ màu đỏ**.$EXP$
  )
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  -- [2026-l2-0501-tf02] 12-B (true_false)
  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '1d77814e-1823-4f24-afd0-5148632704e2'::uuid, v_12b, NULL, 'true_false_group', 'van_dung', 'common',
    $QMD$> 🏛️ **Nguồn:** Đề thi chính thức TN THPT 2026 (Lần 2) – Bộ GD&ĐT (Mã 0501, Phần II - Câu 2)

Một doanh nghiệp muốn xây dựng một mạng LAN đơn giản để các máy tính trong mạng truy cập được Internet, trong đó các máy tính để bàn chỉ có chức năng kết nối mạng có dây. Kĩ sư quản trị mạng tư vấn sơ đồ mạng như sau:

```text
                        [ Internet ]
                             │
                [ Router ] ──┴── [ Modem ]
                 ╱      ╲
                ╱        ╲
        [ Switch 1 ]    [ Switch 2 ]
         ╱   │   ╲        │   │   ╲
        ╱    │    ╲       │   │    ╲
  [Access  2 Máy  Máy   2 Máy │   Máy
   Point]  bàn    in 1  bàn   │   in 2
   ╱   ╲
  2 Laptop
  (Tầng 1)                  (Tầng 2)
```

*(Router nối trực tiếp với Modem, Switch 1 ở Tầng 1 và Switch 2 ở Tầng 2; Access Point nối với Switch 1 để cấp Wi-Fi cho 2 Laptop).*

Có một số ý kiến về sơ đồ trên như sau:$QMD$,
    '[{"key":"a","text":"Tất cả các máy tính trong mạng kết nối trực tiếp với Access Point."},{"key":"b","text":"Khi có một yêu cầu truy cập từ một máy tính để bàn tại Tầng 2 đến một trang web, các gói tin sẽ đi theo trình tự: Máy tính để bàn, Switch 2, Switch 1, Router, Modem, Internet và ngược lại."},{"key":"c","text":"Các máy tính xách tay có thể sử dụng Máy in 1 hoặc Máy in 2 để in tài liệu."},{"key":"d","text":"Trong phạm vi Tầng 2: Khi tất cả các cổng mạng của Switch 2 đã được sử dụng, để bổ sung 4 máy tính để bàn và bảo đảm tất cả các thiết bị đều được kết nối mạng, cần lắp đặt thêm một Switch có 5 cổng và kết nối với Switch 2."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES (
    '1d77814e-1823-4f24-afd0-5148632704e2'::uuid,
    '{"a":false,"b":false,"c":true,"d":false}'::jsonb,
    $EXP$- **a) Sai:** Các máy tính để bàn ở Tầng 1 và Tầng 2 kết nối có dây trực tiếp tới Switch 1 và Switch 2, chỉ 2 Laptop kết nối Access Point.
- **b) Sai:** Switch 2 nối trực tiếp lên Router (không đi qua Switch 1), nên trình tự đúng là: `Máy tính để bàn → Switch 2 → Router → Modem → Internet`.
- **c) Đúng:** Laptop nối qua Access Point → Switch 1 → Router → Switch 2 đều nằm trong cùng hệ thống mạng nội bộ của doanh nghiệp nên có thể chia sẻ và dùng cả Máy in 1 lẫn Máy in 2.
- **d) Sai:** Switch 2 đã kín hết cổng, nên muốn nối thêm Switch mới phải rút 1 thiết bị cũ từ Switch 2 chuyển sang Switch mới và dùng 1 cổng trên Switch mới để nối với Switch 2 → tổng số cổng tối thiểu cần trên Switch mới là `1 (nối Switch 2) + 1 (thiết bị chuyển sang) + 4 (máy mới) = 6 cổng`. Switch 5 cổng là không đủ.$EXP$
  )
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  -- [2026-l2-0501-tf03] 11-F-CS (true_false)
  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    'bad99164-3cfd-4144-af86-e2076bfb5243'::uuid, v_11f_cs, NULL, 'true_false_group', 'van_dung', 'cs',
    $QMD$> 🏛️ **Nguồn:** Đề thi chính thức TN THPT 2026 (Lần 2) – Bộ GD&ĐT (Mã 0501, Phần II - Câu 3, Định hướng KHMT)

Cho hàm sau viết bằng ngôn ngữ lập trình Python, trong đó `A` là một mảng gồm `n` số nguyên dương:

```python
1   def F(A, n):
2       v = A[0]
3       dem = 1
4       for i in range(1, n):
5           if A[i] == v:
6               dem = dem + 1
7           else:
8               dem = dem - 1
9           if dem < 0:
10              v = A[i]
11              dem = 1
12      return v
```

Sau khi tìm hiểu hàm trên, có các ý kiến sau:$QMD$,
    '[{"key":"a","text":"Hàm F có n+1 tham số."},{"key":"b","text":"Hàm F trả về giá trị xuất hiện nhiều lần nhất trong mảng A."},{"key":"c","text":"Nếu nhận vào mảng A là (4, 5, 5, 4, 5, 6) và n = 6 thì hàm F trả về giá trị 5."},{"key":"d","text":"Nếu tất cả phần tử của mảng A đều có giá trị bằng nhau thì lệnh gán tại Dòng 8 sẽ không được thực hiện lần nào."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES (
    'bad99164-3cfd-4144-af86-e2076bfb5243'::uuid,
    '{"a":false,"b":false,"c":true,"d":true}'::jsonb,
    $EXP$Hàm `F(A, n)` cài đặt thuật toán bầu chọn đa số **Boyer–Moore**:
- **a) Sai:** Hàm `F(A, n)` chỉ có **2 tham số** là `A` và `n`.
- **b) Sai:** Thuật toán chỉ đảm bảo tìm đúng phần tử chiếm đa số (> `n/2` lần); nếu mảng không có phần tử đa số thì kết quả có thể không phải phần tử xuất hiện nhiều nhất (ví dụ `A = [1, 1, 2, 2, 3]` trả về `3`).
- **c) Đúng:** Lần vết `(4, 5, 5, 4, 5, 6)`: `v=4, dem=1` → `i=1 (5): dem=0` → `i=2 (5): dem=-1 → v=5, dem=1` → `i=3 (4): dem=0` → `i=4 (5): dem=1` → `i=5 (6): dem=0` → trả về **`5`**.
- **d) Đúng:** Nếu mọi phần tử bằng nhau thì `A[i] == v` luôn đúng nên nhánh `else` (Dòng 8 `dem = dem - 1`) không chạy lần nào.$EXP$
  )
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  -- [2026-l2-0501-tf04] 12-F-CS (true_false)
  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '936d0b7d-2a50-43c1-aa92-1dbfce993b33'::uuid, v_12f_cs, NULL, 'true_false_group', 'van_dung', 'cs',
    $QMD$> 🏛️ **Nguồn:** Đề thi chính thức TN THPT 2026 (Lần 2) – Bộ GD&ĐT (Mã 0501, Phần II - Câu 4, Định hướng KHMT)

Một ngân hàng thương mại xây dựng mô hình dự báo rủi ro tín dụng nhằm giảm thiểu nợ xấu bằng phương pháp học máy có giám sát. Dữ liệu huấn luyện gồm 20 000 hồ sơ vay trong 5 năm gần đây (thu nhập, tài sản, tỉ lệ nợ và nhãn kết quả thanh toán thực tế là “Trả đủ” hoặc “Nợ xấu”). Mô hình hỗ trợ cán bộ tín dụng ra quyết định phê duyệt. Có một số ý kiến sau:$QMD$,
    '[{"key":"a","text":"Nhãn “Trả đủ” hoặc “Nợ xấu” là yếu tố bắt buộc để áp dụng phương pháp học máy có giám sát trong bài toán này."},{"key":"b","text":"Mô hình sẽ dự báo chính xác tuyệt đối ngay cả khi khách hàng mới có hồ sơ tài chính khác biệt hoàn toàn so với dữ liệu huấn luyện."},{"key":"c","text":"Dữ liệu 20 000 hồ sơ đóng vai trò là tập dữ liệu huấn luyện giúp mô hình học các quy luật rủi ro từ quá khứ."},{"key":"d","text":"Sau khi dự báo một hồ sơ mới là “Nợ xấu”, mô hình có thể tiếp tục đưa ra được lời giải thích về nguyên nhân."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES (
    '936d0b7d-2a50-43c1-aa92-1dbfce993b33'::uuid,
    '{"a":true,"b":false,"c":true,"d":false}'::jsonb,
    $EXP$- **a) Đúng:** Học máy có giám sát bắt buộc phải có nhãn đầu ra (“Trả đủ” / “Nợ xấu”) gắn với từng mẫu dữ liệu.
- **b) Sai:** Không có mô hình học máy nào dự báo chính xác tuyệt đối, đặc biệt với dữ liệu ngoại lai khác biệt hoàn toàn tập huấn luyện.
- **c) Đúng:** 20 000 hồ sơ quá khứ đóng vai trò tập huấn luyện giúp mô hình học quy luật rủi ro tín dụng.
- **d) Sai:** Mô hình phân loại nhị phân chỉ xuất nhãn dự báo (“Trả đủ” / “Nợ xấu”), tự bản thân nó không có khả năng sinh lời giải thích chi tiết nguyên nhân.$EXP$
  )
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  -- [2026-l2-0501-tf05] 11-F-ICT (true_false)
  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '8393ffcc-81ac-452b-ac8f-0f1cbec3bbee'::uuid, v_11f_ict, NULL, 'true_false_group', 'van_dung', 'ict',
    $QMD$> 🏛️ **Nguồn:** Đề thi chính thức TN THPT 2026 (Lần 2) – Bộ GD&ĐT (Mã 0501, Phần II - Câu 5, Định hướng THƯD)

Chủ một trang trại chăn nuôi xây dựng hệ thống theo dõi sức khỏe vật nuôi bằng cảm biến với cơ sở dữ liệu gồm các bảng sau:
- **LOAI_CB**(`maLCB`, `tenLCB`): lưu mã loại cảm biến, tên loại cảm biến (vd: Nhiệt độ, Âm thanh, Chuyển động); mỗi loại có một mã duy nhất.
- **CAM_BIEN**(`maCB`, `tenCB`, `maLCB`, `trangThai`, `maVN`): lưu mã cảm biến (duy nhất), tên, mã loại, trạng thái (1: hoạt động, 0: không hoạt động), mã vật nuôi.
- **VAT_NUOI**(`maVN`, `tenVN`): lưu mã vật nuôi (duy nhất), tên vật nuôi.
- **DU_LIEU**(`maCB`, `thoiDiem`, `giaTri`): lưu mã cảm biến, thời điểm ghi nhận, giá trị.

Có một số nhận xét sau:$QMD$,
    '[{"key":"a","text":"Trong bảng VAT_NUOI, sau khi thiết lập trường maVN làm khóa chính thì có thể bỏ trống trường này khi nhập dữ liệu cho bảng."},{"key":"b","text":"Cần thiết lập hai trường maVN và maCB làm khóa chính của bảng CAM_BIEN."},{"key":"c","text":"Sau khi thiết lập liên kết bảo đảm toàn vẹn dữ liệu giữa bảng CAM_BIEN và DU_LIEU, không thể xóa một bản ghi của bảng CAM_BIEN nếu giá trị của trường maCB của bản ghi này có trong bảng DU_LIEU."},{"key":"d","text":"Để đưa ra thông tin gồm danh sách tên vật nuôi, tên của các cảm biến thuộc loại cảm biến Nhiệt độ và hiện đang không hoạt động, cần thực hiện truy vấn với: Trường chọn: VAT_NUOI.tenVN, CAM_BIEN.tenCB; Liên kết bảng: VAT_NUOI và CAM_BIEN qua maVN; Điều kiện: CAM_BIEN.trangThai = 0 và LOAI_CB.tenLCB = “Nhiệt độ”."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES (
    '8393ffcc-81ac-452b-ac8f-0f1cbec3bbee'::uuid,
    '{"a":false,"b":false,"c":true,"d":false}'::jsonb,
    $EXP$- **a) Sai:** Trường khóa chính (`maVN`) không bao giờ được để trống (`NOT NULL`).
- **b) Sai:** Mỗi cảm biến đã có một `maCB` duy nhất nên chỉ cần chọn **`maCB`** làm khóa chính của bảng `CAM_BIEN`.
- **c) Đúng:** Ràng buộc toàn vẹn tham chiếu ngăn không cho xóa bản ghi cha ở `CAM_BIEN` khi đang có bản ghi con tham chiếu trong `DU_LIEU`.
- **d) Sai:** Điều kiện lọc dùng `LOAI_CB.tenLCB = “Nhiệt độ”` nhưng phần liên kết **thiếu liên kết giữa bảng `CAM_BIEN` và bảng `LOAI_CB` qua `maLCB`**.$EXP$
  )
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;

  -- [2026-l2-0501-tf06] 12-F-ICT (true_false)
  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
  VALUES (
    '033bddd4-ac71-47b6-ae9b-ee817a912bfb'::uuid, v_12f_ict, NULL, 'true_false_group', 'van_dung', 'ict',
    $QMD$> 🏛️ **Nguồn:** Đề thi chính thức TN THPT 2026 (Lần 2) – Bộ GD&ĐT (Mã 0501, Phần II - Câu 6, Định hướng THƯD)

Một học sinh sử dụng phần mềm tạo trang web để xây dựng website chia sẻ quá trình tự học đàn ghi-ta cá nhân. Website gồm ba trang: *Trang chủ*, *Video luyện tập* (nhúng các video YouTube đã tải lên), *Gợi ý* (có biểu mẫu đề xuất bài hát) và thanh điều hướng dẫn đến các trang đó. Học sinh này sử dụng một mẫu có sẵn để tiết kiệm thời gian. Có một số ý kiến sau:$QMD$,
    '[{"key":"a","text":"Sau khi áp dụng mẫu có sẵn thì có thể thay đổi nội dung, màu sắc, phông chữ cho văn bản trên mẫu theo sở thích cá nhân."},{"key":"b","text":"Muốn website hiển thị đầy đủ trên cả máy tính và điện thoại, cần thiết kế hai phiên bản khác nhau của website cho hai loại thiết bị này."},{"key":"c","text":"Việc thay đổi vị trí các mục trên thanh điều hướng đã nêu chỉ làm thay đổi bố cục thanh điều hướng của website mà không làm thay đổi đường dẫn hay nội dung trang web tương ứng."},{"key":"d","text":"Khi được nhúng vào trang Video luyện tập, các video của bạn đó trên YouTube sẽ được tự động tải xuống và lưu trữ trên máy chủ của website để hiển thị trên trang web."}]'::jsonb,
    false, true, false
  )
  ON CONFLICT (id) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    question_type = EXCLUDED.question_type,
    cognitive_level = EXCLUDED.cognitive_level,
    track = EXCLUDED.track,
    content_md = EXCLUDED.content_md,
    options = EXCLUDED.options,
    is_published = true,
    is_archived = false;

  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES (
    '033bddd4-ac71-47b6-ae9b-ee817a912bfb'::uuid,
    '{"a":true,"b":false,"c":true,"d":false}'::jsonb,
    $EXP$- **a) Đúng:** Mẫu dựng sẵn (template) cho phép tùy biến hoàn toàn văn bản, bảng màu và phông chữ.
- **b) Sai:** Phần mềm tạo web hiện đại hỗ trợ thiết kế đáp ứng (responsive) tự co giãn trên cả máy tính và điện thoại, không cần tạo 2 website tách biệt.
- **c) Đúng:** Sắp xếp lại thứ tự mục trên thanh điều hướng chỉ đổi vị trí hiển thị trên menu, giữ nguyên URL và nội dung trang.
- **d) Sai:** Nhúng (embed) video YouTube chỉ chèn liên kết/khung phát trực tiếp từ máy chủ YouTube, không tải tệp video về máy chủ website.$EXP$
  )
  ON CONFLICT (question_id) DO UPDATE SET
    correct_answer = EXCLUDED.correct_answer,
    explanation_md = EXCLUDED.explanation_md;
END $$;
