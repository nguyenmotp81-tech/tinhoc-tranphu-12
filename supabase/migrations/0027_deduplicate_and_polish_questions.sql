-- ============================================================================
-- 0027_deduplicate_and_polish_questions.sql
-- 1) Lưu trữ (is_archived = true) 14 câu hỏi bị trùng / song sinh / lặp ý
--    trong ngân hàng luyện tập theo chủ đề (chỉ áp dụng với câu không thuộc
--    đề thi nào để bảo toàn toàn vẹn 100% các đề đã xuất bản).
-- 2) Khắc phục 5 lỗi phát hiện thêm khi rà soát toàn bộ 536 câu hỏi:
--    - Sửa đáp án câu bacb46e4 (12-A: "tự điều chỉnh hành vi dựa trên dữ liệu
--      mới" -> B. Khả năng học).
--    - Chuyển câu 06e25c88 ("kĩ sư trí tuệ nhân tạo") từ 12-A sang 12-G.
--    - Gỡ 3 tiền tố mã ma trận bị lọt vào đề bài và sửa lỗi chính tả "tuân thao".
-- Chạy lại nhiều lần an toàn (idempotent).
-- ============================================================================

-- 1) Lưu trữ 14 câu trùng lặp / song sinh / lặp ý ----------------------------
UPDATE public.questions q
SET is_archived = true
WHERE q.id IN (
  -- 10-F: song sinh cùng kỳ thi Bộ GD&ĐT 2026 (Mã 0504 vs Mã 0505 ex=1)
  'c0c39fe8-d512-428b-af5a-62251a345115'::uuid, -- song sinh với 9a45b499
  'ac521d5f-a866-4959-aae4-6aaedaa4a0a9'::uuid, -- song sinh với 4e380efc
  -- 10-F: trùng dạng lọc chữ số chẵn từ xâu với 664567ed
  '3d3b655b-cc73-46ad-b841-87c1ebbb3804'::uuid,
  -- 11-F: trùng ý lệnh DDL CREATE với 9528b670 (giữ câu bao quát đủ DDL)
  'd26d5487-bac2-4839-aefd-0447ed222f8b'::uuid,
  -- 11-F-CS: trùng câu kiểm tra nhanh bài học (2 vòng for lồng nhau & kiểm thử)
  '1a9247bd-4b23-4791-9631-cf7fb93a93c1'::uuid,
  '95cc81bc-eccd-4f8d-8bf3-390d28e269f6'::uuid,
  -- 12-A: song sinh đơn vị dung lượng bộ nhớ 2026 Mã 0504 vs 635d9b4f (Mã 0505 ex=1)
  '8649dfce-3e87-42f4-a37a-097b8693b7e4'::uuid,
  -- 12-A: trùng câu kiểm tra nhanh bài học (Deepfake)
  '1565880b-1f8d-475f-9504-250c451a99b9'::uuid,
  -- 12-B: trùng ý chức năng Modem với 617d8ac2 (giữ câu chính xác 2 chiều)
  'e1dee731-17a3-45d2-ad03-0013b62e4dae'::uuid,
  -- 12-B: Đúng/Sai lặp ý TCP/IP/HTTPS với 0687bdae, 506dc999, 4d8d0efe
  '1c2455c3-75b1-4485-adec-4c986892cc9b'::uuid,
  -- 12-F-ICT: trùng trực tiếp Google Forms trên Google Sites với 16d25025
  'c37fa1f6-4511-41f8-b59c-28d43cd5bb4b'::uuid,
  -- 12-F-ICT: Đúng/Sai Google Forms lặp ý với 2cccf7c6, f2718d85, 08dabffc
  '49adfa55-1be7-464e-a2e5-ce1b478590cf'::uuid,
  -- 12-F-CS: trùng câu kiểm tra nhanh bài học (5V Variety & tập train/test)
  'd48fb782-df51-426b-8b30-2410f09069e8'::uuid,
  '3588f1c0-3551-483d-9fcb-04bbb889ebd8'::uuid
)
AND NOT EXISTS (
  SELECT 1 FROM public.exam_questions eq WHERE eq.question_id = q.id
);

-- 2) Sửa 5 lỗi phát hiện thêm khi rà soát ------------------------------------
-- Sửa đáp án câu "tự điều chỉnh hành vi dựa trên dữ liệu mới" -> B (Khả năng học)
UPDATE public.question_keys
SET
  correct_answer = '{"answer":"B"}'::jsonb,
  explanation_md = 'Khả năng học (Learning) cho phép hệ thống AI tiếp nhận dữ liệu mới, rút ra tri thức/mẫu và tự điều chỉnh hành vi để cải thiện kết quả mà không cần lập trình lại từng bước.'
WHERE question_id = 'bacb46e4-fa65-4069-a056-4a5e0ff99531'::uuid;

-- Chuyển câu nghề "kĩ sư trí tuệ nhân tạo" từ 12-A sang 12-G (Hướng nghiệp)
UPDATE public.questions
SET
  topic_id = (SELECT id FROM public.topics WHERE code = '12-G'),
  track = 'common'::public.topic_track,
  lesson_id = NULL
WHERE id = '06e25c88-d92d-4c8b-afa8-6a8f11dab5c3'::uuid;

-- Gỡ 3 tiền tố mã ma trận lọt vào nội dung câu hỏi
UPDATE public.questions
SET content_md = regexp_replace(content_md, '\(12[BFG],\s*Chung,[^)]+\)\s*', '', 'g')
WHERE id IN (
  '8f00a064-039e-40dc-a16a-cd6957b30618'::uuid,
  '29b64712-bfbc-4d86-a3c0-c2b5fe52fdc4'::uuid,
  '49ef7320-2d80-4719-a103-85b7208d07e0'::uuid
);

-- Sửa lỗi chính tả "tuân thao" -> "tuân theo"
UPDATE public.questions
SET content_md = replace(content_md, 'tuân thao', 'tuân theo')
WHERE id = '506dc999-d888-4a5b-a7b5-ab26bd7a71a3'::uuid;
