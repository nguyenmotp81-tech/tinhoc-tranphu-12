-- ============================================================================
-- BƯỚC 2/2: NẠP 305 CÂU HỎI ĐỀ THI CÁC TỈNH & TÀI LIỆU ÔN THI (ĐỦ >= 24 CÂU/CHỦ ĐỀ)
-- Dán toàn bộ tệp này vào Supabase SQL Editor và bấm Run (idempotent, không trùng lặp).
-- ============================================================================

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
