-- ============================================================================
-- 0024_dedupe_question_bank.sql
-- Lọc bỏ (lưu trữ mềm is_archived = true, KHÔNG xóa cứng để giữ nguyên lịch sử
-- làm bài và ràng buộc FK RESTRICT) 42 câu hỏi bị trùng lặp nội dung / trùng với
-- Đề thi chính thức Bộ GD&ĐT 2025–2026 (hoặc lỗi thiếu hình/sai đáp án) trong
-- ngân hàng luyện tập 11 chủ đề:
--   * Luôn giữ lại câu thuộc Đề thi chính thức Bộ GD&ĐT (0015) và mọi câu đang
--     được gắn trong đề thi (public.exam_questions).
--   * Giữ bản có câu chữ chuẩn xác, đầy đủ giải thích nhất trong mỗi nhóm trùng.
--   * Thêm bước chuẩn hóa tự động ẩn các bản trùng văn bản tuyệt đối (nếu có).
-- Chạy lại nhiều lần an toàn (idempotent).
-- ============================================================================

-- 1) Ẩn 42 câu trùng lặp / lỗi đã thẩm định thủ công theo từng chủ đề ---------
UPDATE public.questions q
SET is_archived = true
FROM (VALUES
  -- 10-F (1 câu lỗi bảng code trống do ảnh gốc đề thi thử bị thiếu)
  ('6dbf50b2-22de-45d1-a441-e75d14838477'::uuid), -- Bắc Giang: bảng Python/C++ bị trống

  -- 11-F (1 câu trùng nhiệm vụ chính nghề Bảo mật HTTT ở 12-G đề chính thức 2026 L2)
  ('29450e79-e5e3-4991-a4ec-4b26a493ddc5'::uuid), -- Trùng nhiệm vụ nghề Bảo mật HTTT (5d0a3ed2)

  -- 12-A (6 câu trùng định nghĩa AI, AI giao thông, y tế X-quang, Chatbot AI, AI tạo sinh)
  ('ad39c33e-8f33-487a-a9d9-d37aff840f21'::uuid), -- Trùng mô tả đúng nhất về AI (2cc3afe1 / a18fb158)
  ('401fc79a-f88c-413f-a3af-233c41114af3'::uuid), -- Trùng ứng dụng AI trong giao thông - xe tự hành (eebafffd)
  ('e03a4118-54d6-4fc7-a46c-b767059a06f2'::uuid), -- Trùng AI giao thông vận tải + dính mã ma trận (eebafffd)
  ('95a9a37b-e948-496f-ae0a-c8319d986beb'::uuid), -- Trùng AI chẩn đoán bệnh qua hình ảnh y khoa (2025: 5b364b5b)
  ('fd7f3a16-b48e-4a5b-ad02-bf975cd500a1'::uuid), -- Trùng nguyên văn câu Chatbot AI (2026 0505: e9dda557)
  ('60475716-8685-4dd1-a9e8-d58c35e1ad62'::uuid), -- Trùng đặc trưng AI tạo sinh (2026 0505: efce5c3d)

  -- 12-B (10 câu trùng Modem, Router, Switch, IP, TCP, WLAN, bài đọc ĐH A dha.edu.vn)
  ('0a4f0768-28d0-48f5-a0a0-e9adc101e481'::uuid), -- Trùng chức năng Modem (e1dee731) + lỗi chính tả "Chuyến đổi"
  ('ee2852ea-3256-4fba-a5ad-f790f24a9ba5'::uuid), -- Trùng chức năng Router (2025: 27771d06)
  ('3a89dfaa-67a5-495b-a6e3-59d7e34eba52'::uuid), -- Trùng chức năng Router (2025: 27771d06)
  ('587479ac-b896-4e65-a064-d1a73b4c73cc'::uuid), -- Trùng kết nối các mạng LAN + đáp án đề tỉnh sai là Switch (2025: 5a01773f)
  ('2107e91d-2523-42d2-ab76-550689cd34ad'::uuid), -- Trùng chức năng Switch (2025: 2e7ea6d8 / 2026: 5428db86)
  ('1c86dcdf-ee5c-4b77-a710-4b4ca35e685b'::uuid), -- Trùng chức năng giao thức IP (2025: 32742cf5)
  ('ed47663a-8f81-465c-a717-c7518a3400b0'::uuid), -- Trùng chức năng giao thức IP (2025: 32742cf5)
  ('94d86e7b-8d7b-40cc-a723-b426abc0847a'::uuid), -- Trùng vai trò giao thức TCP (2025: 98b627f9)
  ('c7e8d50c-4f35-47f3-af7f-f5578fb5909b'::uuid), -- Trùng khái niệm WLAN (9639151c)
  ('aa9beb09-cc84-4d51-a8b5-99626313c270'::uuid), -- Trùng 3/4 ý & ngữ cảnh dha.edu.vn (2026 0505: b709df00)

  -- 12-D (9 câu trùng ưu điểm giao tiếp không gian mạng, ứng xử nhân văn, tin đồn chưa kiểm chứng)
  ('be8c7dfe-1f39-417e-a21a-35611cafa4ec'::uuid), -- Trùng ưu điểm giao tiếp không gian mạng (2026: fb20507e, e8fce9a8)
  ('7ba8da31-fc47-4edc-a5e2-291e71ca7bcd'::uuid), -- Trùng ưu điểm giao tiếp không gian mạng (2026: fb20507e, e8fce9a8)
  ('14544bb1-8c59-4c61-ac20-d7e0d4ce033c'::uuid), -- Trùng ưu điểm giao tiếp không gian mạng (2026: fb20507e, e8fce9a8)
  ('4ddc18b6-5544-418e-a687-f7611a6f9404'::uuid), -- Trùng ưu điểm giao tiếp không gian mạng (2026: fb20507e, e8fce9a8)
  ('daedb34e-af6d-4a3d-a510-745930e0c3ee'::uuid), -- Trùng ưu điểm giao tiếp không gian mạng (2026: fb20507e, e8fce9a8)
  ('287ea07e-05e0-40f0-ac31-3df6f84e71f7'::uuid), -- Trùng "không phải ưu điểm giao tiếp không gian mạng" (442b950a)
  ('234d873d-1c6a-4707-a682-b8d557a57342'::uuid), -- Trùng hành vi nhân văn đồng cảm/hỗ trợ (2dc4ead8)
  ('0bc3efef-9325-458f-acf0-a4ad2fd2b00f'::uuid), -- Trùng tránh chia sẻ tin đồn chưa kiểm chứng (2025: 94ce7487)
  ('731ac49c-6cd5-4854-a5a6-aa233c9952d7'::uuid), -- Trùng kiểm tra xác minh thông tin (3d463997) + thiếu chữ "động"

  -- 12-F (7 câu trùng thẻ <table>, <tr>, in đậm <b>/<strong>, <ol>, <input type="text">)
  ('357a2117-5ae6-467b-a883-fbcf2a699a41'::uuid), -- Trùng thẻ tạo bảng <table> (d6f1016a)
  ('44e8c588-5e36-4d04-a367-0bc7bf93085b'::uuid), -- Trùng thẻ tạo bảng <table> (d6f1016a)
  ('b52fa437-f780-45eb-aeb0-771acaaaa702'::uuid), -- Trùng thẻ hàng <tr> (9b3988cd) + dính chữ "TrongHTML"
  ('71a99def-a04d-4c87-ac54-d0d968d530f3'::uuid), -- Trùng thẻ in đậm HTML (437be224)
  ('d7b0b6a7-f3c4-49e2-a9fa-26ba39bccc85'::uuid), -- Trùng thẻ in đậm HTML (437be224) + cả A và B đều đúng
  ('422945fc-79fc-4c4e-aba0-912728893b2a'::uuid), -- Trùng thẻ danh sách có thứ tự <ol> (2025: 3ff022fc)
  ('fca4263e-5aeb-47c8-ada5-939c67dfe30c'::uuid), -- Trùng ô nhập văn bản <input type="text"> (1a4b8531)

  -- 12-F-CS (3 câu lý thuyết AI cơ bản trùng với chủ đề 12-A)
  ('fa0c9986-0339-46ea-a8db-63af10cba2af'::uuid), -- Trùng mục tiêu AI ở 12-A (ed842a8a / a18fb158)
  ('41b6f20b-4573-45d9-ad86-88311c2acf42'::uuid), -- Trùng AI chưa có cảm xúc ở 12-A (875db222)
  ('238fc97f-35ff-4392-a8a4-5e84d5f2af78'::uuid), -- Trùng Xử lí ngôn ngữ tự nhiên ở 12-A (2026: 3a88c04e)

  -- 12-G (5 câu trùng kiến thức/nhiệm vụ sửa chữa bảo trì, quản trị mạng, bảo mật HTTT)
  ('ddc93705-46b9-466f-aee3-4f996e1e9e4f'::uuid), -- Trùng kiến thức phần cứng nghề sửa chữa bảo trì (2025: 7eb55e79)
  ('a98156fb-01e6-4278-ae21-70c292f76685'::uuid), -- Trùng việc không phải của quản trị mạng (988635a3)
  ('4213aa60-e202-4f5f-ac0e-6600b6b53c4a'::uuid), -- Trùng việc không phải của sửa chữa bảo trì (2025: f62f1e7e)
  ('8eabcc5a-f60c-4a7d-a786-71b1aa34b101'::uuid), -- Trùng chức năng nghề Bảo mật HTTT (2026 L2: 5d0a3ed2)
  ('60d7d095-04bb-41aa-a44f-11e93a7352e9'::uuid)  -- Trùng nguyên nhân tăng nhu cầu bảo mật HTTT (2025: ece0b876)
) AS d(id)
WHERE q.id = d.id
  AND q.is_lesson_check = false
  AND q.is_archived = false
  AND NOT EXISTS (
    SELECT 1 FROM public.exam_questions eq WHERE eq.question_id = q.id
  );

-- 2) An toàn bổ sung: ẩn bản sao nếu có 2 câu luyện tập trùng nguyên văn nội dung
--    trong cùng chủ đề (ưu tiên giữ câu gắn đề thi > câu đề chính thức > câu cũ hơn)
WITH normalized AS (
  SELECT
    q.id,
    q.topic_id,
    q.question_type,
    md5(
      lower(
        regexp_replace(
          regexp_replace(q.content_md, '^>[^\n]*\n+', '', 'n'),
          '[^[:alnum:]]+',
          '',
          'g'
        )
      )
    ) AS norm_hash,
    EXISTS (SELECT 1 FROM public.exam_questions eq WHERE eq.question_id = q.id) AS in_exam,
    (q.content_md LIKE '%Đề thi chính thức%') AS is_official,
    q.created_at
  FROM public.questions q
  WHERE q.is_lesson_check = false
    AND q.is_archived = false
),
ranked AS (
  SELECT
    id,
    in_exam,
    row_number() OVER (
      PARTITION BY topic_id, question_type, norm_hash
      ORDER BY in_exam DESC, is_official DESC, created_at ASC, id ASC
    ) AS rn
  FROM normalized
)
UPDATE public.questions q
SET is_archived = true
FROM ranked r
WHERE q.id = r.id
  AND r.rn > 1
  AND r.in_exam = false;
