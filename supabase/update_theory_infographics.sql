-- ============================================================================
-- SCRIPT CẬP NHẬT LÝ THUYẾT CHUYÊN SÂU + INFOGRAPHIC (GDPT 2018)
-- Dán toàn bộ nội dung tệp này vào Supabase SQL Editor và bấm Run.
-- An toàn để chạy lại nhiều lần (idempotent):
--   1) Cập nhật phân loại 11 chủ đề theo lớp 12 / 11 / 10 (migration 0010)
--   2) Cập nhật 8 bài lý thuyết đã có (gắn Infographic) + nạp 9 bài mới/hoàn thiện
--      đầy đủ 10 mục & câu hỏi tự kiểm tra cho toàn bộ 11 chủ đề (migration 0011)
-- ============================================================================

-- ============================================================================
-- 0010_topics_by_grade_level.sql
-- Phân loại chủ đề theo lớp (10 / 11 / 12) để học sinh dễ học theo mạch kiến thức:
--   * Thêm cột topics.grade_level
--   * Đổi mã chủ đề sang dạng <lớp>-<chủ đề>[-<nhánh>] (vd 12-F, 11-F-ICT, 10-F)
--   * Tách chủ đề ICT-1 cũ: chỉ giữ phần "Thực hành tạo & khai thác CSDL" (lớp 11),
--     bỏ phần "Kết nối thiết bị số" theo quyết định của chủ dự án
--   * order_index đánh liên tục: lớp 12 → 11 → 10 (các truy vấn ORDER BY order_index
--     sẵn có vẫn hiển thị đúng thứ tự)
-- Chạy lại nhiều lần an toàn (idempotent): mỗi dòng khớp theo mã cũ HOẶC mã mới.
-- ============================================================================

-- 1. Cột lớp của chủ đề
ALTER TABLE public.topics
  ADD COLUMN IF NOT EXISTS grade_level smallint NOT NULL DEFAULT 12;

DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM pg_constraint
    WHERE conname = 'topics_grade_level_check' AND conrelid = 'public.topics'::regclass
  ) THEN
    ALTER TABLE public.topics
      ADD CONSTRAINT topics_grade_level_check CHECK (grade_level IN (10, 11, 12));
  END IF;
END;
$$;

CREATE INDEX IF NOT EXISTS idx_topics_grade_order
  ON public.topics(grade_level, order_index) WHERE is_published = true;

-- 2. Đổi mã, tên, slug, lớp, thứ tự của 11 chủ đề GDPT 2018
WITH mapping (old_code, new_code, grade_level, track, title, slug, description, icon, order_index) AS (
  VALUES
    -- Lớp 12
    ('A',     '12-A',     12, 'common'::public.topic_track,
     'Máy tính và xã hội tri thức: Trí tuệ nhân tạo (AI)',
     'lop-12-a-tri-tue-nhan-tao',
     'Khái niệm AI, đặc trưng, phân loại AI hẹp/AI tổng quát, ứng dụng điển hình và cảnh báo rủi ro (Tin học 12 - Chủ đề A).',
     'brain', 1),
    ('B',     '12-B',     12, 'common'::public.topic_track,
     'Mạng máy tính và Internet: Thiết bị & Giao thức mạng',
     'lop-12-b-mang-may-tinh-internet',
     'Thiết bị mạng (Hub, Switch, Router, Modem, WAP), giao thức TCP/IP, địa chỉ IP và chia sẻ tài nguyên mạng (Tin học 12 - Chủ đề B).',
     'network', 2),
    ('D',     '12-D',     12, 'common'::public.topic_track,
     'Đạo đức, pháp luật và văn hóa trong môi trường số',
     'lop-12-d-dao-duc-moi-truong-so',
     'Giao tiếp nhân văn trong không gian mạng, bảo vệ dữ liệu cá nhân, bản quyền số và phòng tránh rủi ro trực tuyến (Tin học 12 - Chủ đề D).',
     'shield', 3),
    ('F',     '12-F',     12, 'common'::public.topic_track,
     'Tạo trang web với HTML và CSS',
     'lop-12-f-html-css',
     'Cấu trúc văn bản HTML, liên kết, danh sách, bảng, biểu mẫu và định dạng giao diện, bố cục bằng CSS (Tin học 12 - Chủ đề F).',
     'code', 4),
    ('G',     '12-G',     12, 'common'::public.topic_track,
     'Hướng nghiệp với Tin học',
     'lop-12-g-huong-nghiep-tin-hoc',
     'Nhóm nghề dịch vụ (sửa chữa, bảo trì máy tính) và nhóm nghề quản trị trong ngành CNTT, yêu cầu năng lực và đào tạo (Tin học 12 - Chủ đề G).',
     'briefcase', 5),
    ('ICT-2', '12-F-ICT', 12, 'ict'::public.topic_track,
     'Thực hành tạo trang web bằng phần mềm',
     'lop-12-f-ict-phan-mem-tao-trang-web',
     'Định hướng Tin học ứng dụng: xây dựng trang web bằng phần mềm tạo web, bố cục, chèn nội dung đa phương tiện và xuất bản (Tin học 12 - Chủ đề F, ICT).',
     'layout', 6),
    ('CS-1',  '12-F-CS',  12, 'cs'::public.topic_track,
     'Học máy, Khoa học dữ liệu & Mô phỏng',
     'lop-12-f-cs-hoc-may-khdl-mo-phong',
     'Định hướng Khoa học máy tính: giới thiệu Học máy (có giám sát/không giám sát), Khoa học dữ liệu và phần mềm mô phỏng (Tin học 12 - Chủ đề F, CS).',
     'cpu', 7),
    -- Lớp 11
    ('CSDL',  '11-F',     11, 'common'::public.topic_track,
     'Cơ sở dữ liệu quan hệ và ngôn ngữ SQL',
     'lop-11-f-csdl-quan-he-sql',
     'Mô hình CSDL quan hệ, khóa chính, khóa ngoài, toàn vẹn tham chiếu và các câu lệnh truy vấn SQL cơ bản (Tin học 11 - Chủ đề F).',
     'database', 8),
    ('ICT-1', '11-F-ICT', 11, 'ict'::public.topic_track,
     'Thực hành tạo và khai thác CSDL',
     'lop-11-f-ict-thuc-hanh-csdl',
     'Định hướng Tin học ứng dụng: thực hành tạo bảng, thiết lập khóa và liên kết, cập nhật và truy vấn thống kê trên CSDL quản lí (Tin học 11 - Chủ đề F, ICT).',
     'monitor', 9),
    ('CS-2',  '11-F-CS',  11, 'cs'::public.topic_track,
     'Kĩ thuật lập trình, Cấu trúc dữ liệu & Thuật toán',
     'lop-11-f-cs-ky-thuat-lap-trinh-thuat-toan',
     'Định hướng Khoa học máy tính: thiết kế mô-đun, cấu trúc dữ liệu (mảng, danh sách liên kết, ngăn xếp, hàng đợi), tìm kiếm, sắp xếp, đệ quy và độ phức tạp (Tin học 11 - Chủ đề F, CS).',
     'binary', 10),
    -- Lớp 10
    ('LT',    '10-F',     10, 'common'::public.topic_track,
     'Lập trình cơ bản với Python',
     'lop-10-f-lap-trinh-python',
     'Biến, kiểu dữ liệu, cấu trúc rẽ nhánh, vòng lặp, danh sách, xâu kí tự và hàm trong Python (Tin học 10 - Chủ đề F).',
     'terminal', 11)
)
UPDATE public.topics AS t
SET
  code        = m.new_code,
  grade_level = m.grade_level,
  track       = m.track,
  title       = m.title,
  slug        = m.slug,
  description = m.description,
  icon        = m.icon,
  order_index = m.order_index
FROM mapping AS m
WHERE t.code IN (m.old_code, m.new_code);


-- ============================================================================
-- 0011_full_gdpt2018_theory_with_infographics.sql
-- Bổ sung trọn bộ lý thuyết chuyên sâu từ tài liệu ôn thi GDPT 2018 (16 bài học
-- đầy đủ 10 mục cho toàn bộ 11 chủ đề phân theo lớp 12 / 11 / 10: 7 Phần chung,
-- 2 ICT, 2 CS) kèm bộ hình ảnh Infographic trực quan & câu hỏi tự kiểm tra
-- (MCQ + Đúng/Sai 4 ý). Chạy lại nhiều lần an toàn (idempotent).
-- ============================================================================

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
  -- Tương thích cả mã mới theo lớp (0010_topics_by_grade_level.sql) và mã cũ (0009)
  SELECT id INTO v_topic_a    FROM public.topics WHERE code IN ('12-A', 'A') LIMIT 1;
  SELECT id INTO v_topic_b    FROM public.topics WHERE code IN ('12-B', 'B') LIMIT 1;
  SELECT id INTO v_topic_d    FROM public.topics WHERE code IN ('12-D', 'D') LIMIT 1;
  SELECT id INTO v_topic_f    FROM public.topics WHERE code IN ('12-F', 'F') LIMIT 1;
  SELECT id INTO v_topic_g    FROM public.topics WHERE code IN ('12-G', 'G') LIMIT 1;
  SELECT id INTO v_topic_ict2 FROM public.topics WHERE code IN ('12-F-ICT', 'ICT-2') LIMIT 1;
  SELECT id INTO v_topic_cs1  FROM public.topics WHERE code IN ('12-F-CS', 'CS-1') LIMIT 1;
  SELECT id INTO v_topic_csdl FROM public.topics WHERE code IN ('11-F', 'CSDL') LIMIT 1;
  SELECT id INTO v_topic_ict1 FROM public.topics WHERE code IN ('11-F-ICT', 'ICT-1') LIMIT 1;
  SELECT id INTO v_topic_cs2  FROM public.topics WHERE code IN ('11-F-CS', 'CS-2') LIMIT 1;
  SELECT id INTO v_topic_lt   FROM public.topics WHERE code IN ('10-F', 'LT') LIMIT 1;

  -- ==========================================================================
  -- 1. CẬP NHẬT INFOGRAPHIC & BỔ SUNG KIẾN THỨC TÀI LIỆU CHO 8 BÀI ĐÃ CÓ
  -- ==========================================================================

  -- 1A. Chủ đề 12-A - Bài 1 (Bổ sung lịch sử Dartmouth 1956, Phép thử Turing 1950 + Infographic AI)
  UPDATE public.lessons
  SET content_md = regexp_replace(
    content_md,
    E'## 6\\. Hình ảnh và sơ đồ trực quan\\r?\\n```text',
    E'## 6. Hình ảnh và sơ đồ trực quan\n![Infographic Trí tuệ nhân tạo: 5 đặc trưng cốt lõi và so sánh AI hẹp (ANI) với AI tổng quát (AGI)](/infographics/infographic-ai.jpg)\n\n*Ghi chú lịch sử cần nhớ (theo tài liệu ôn thi):* Thuật ngữ **Trí tuệ nhân tạo (AI)** chính thức được đề xuất tại **Hội thảo khoa học Dartmouth năm 1956** (John McCarthy). Trước đó, năm **1950**, Alan Turing đề xuất **Phép thử Turing (Turing Test)** nhằm đánh giá khả năng thể hiện hành vi thông minh như con người của máy tính.\n\n```text'
  )
  WHERE slug = 'bai-1-gioi-thieu-tri-tue-nhan-tao-ai'
    AND content_md NOT LIKE '%infographic-ai.jpg%';

  -- 1B. Chủ đề 12-B - Bài 1 (Gắn Infographic Mạng & TCP/IP + Quy trình gửi/nhận gói tin)
  UPDATE public.lessons
  SET content_md = regexp_replace(
    content_md,
    E'## 6\\. Hình ảnh và sơ đồ trực quan\\r?\\n```text',
    E'## 6. Hình ảnh và sơ đồ trực quan\n![Infographic Thiết bị mạng thông dụng (Modem, Router, Switch, Access Point) và bộ giao thức TCP/IP](/infographics/infographic-network.jpg)\n\n*Quy trình hoạt động của giao thức mạng (theo tài liệu ôn tập):*\n- **Trên thiết bị gửi:** Đóng gói dữ liệu → Xác định địa chỉ IP đích → Xác định địa chỉ MAC → Truyền gói dữ liệu qua đường truyền.\n- **Trên thiết bị nhận:** Tiếp nhận gói dữ liệu → Kiểm tra địa chỉ MAC → Kiểm tra địa chỉ IP → Kiểm tra lỗi/sắp xếp lại (TCP) → Giải nén dữ liệu.\n\n```text'
  )
  WHERE slug = 'bai-1-thiet-bi-mang-va-giao-thuc-tcp-ip'
    AND content_md NOT LIKE '%infographic-network.jpg%';

  -- 1C. Chủ đề 12-F - Bài 1 (Gắn Infographic Cây DOM & Cấu trúc HTML5)
  UPDATE public.lessons
  SET content_md = regexp_replace(
    content_md,
    E'## 6\\. Hình ảnh và sơ đồ trực quan\\r?\\n```text',
    E'## 6. Hình ảnh và sơ đồ trực quan\n![Infographic Cấu trúc cây DOM HTML5 và bố cục ngữ nghĩa trang web](/infographics/infographic-html-dom.jpg)\n\n```text'
  )
  WHERE slug = 'bai-1-cau-truc-html-lien-ket-bang-bieu-mau'
    AND content_md NOT LIKE '%infographic-html-dom.jpg%';

  -- 1D. Chủ đề 12-F - Bài 2 -> đẩy order_index = 3 (vì bổ sung Bài 2 đa phương tiện & khung ngữ nghĩa) + gắn Infographic CSS Box Model
  UPDATE public.lessons
  SET
    title = 'Bài 3. Định dạng trang web với CSS: Bộ chọn, Mô hình hộp và Độ ưu tiên',
    order_index = 3,
    content_md = regexp_replace(
      content_md,
      E'## 6\\. Hình ảnh và sơ đồ trực quan\\r?\\n```text',
      E'## 6. Hình ảnh và sơ đồ trực quan\n![Infographic Mô hình hộp CSS Box Model và Tháp độ ưu tiên bộ chọn CSS](/infographics/infographic-css-box-model.jpg)\n\n```text'
    )
  WHERE slug = 'bai-2-dinh-dang-css-bo-chon-box-model'
    AND content_md NOT LIKE '%infographic-css-box-model.jpg%';

  -- 1E. Chủ đề 11-F - Bài 1 (Gắn Infographic ERD & SQL Pipeline)
  UPDATE public.lessons
  SET content_md = regexp_replace(
    content_md,
    E'## 6\\. Hình ảnh và sơ đồ trực quan\\r?\\n```text',
    E'## 6. Hình ảnh và sơ đồ trực quan\n![Infographic Sơ đồ quan hệ khóa chính – khóa ngoài và thứ tự thực thi câu lệnh SQL](/infographics/infographic-sql-erd.jpg)\n\n```text'
  )
  WHERE slug = 'bai-1-csdl-quan-he-khoa-va-sql-co-ban'
    AND content_md NOT LIKE '%infographic-sql-erd.jpg%';

  -- 1F. Chủ đề 10-F - Bài 1 (Gắn Infographic Python cơ bản)
  UPDATE public.lessons
  SET content_md = regexp_replace(
    content_md,
    E'## 6\\. Hình ảnh và sơ đồ trực quan\\r?\\n```text',
    E'## 6. Hình ảnh và sơ đồ trực quan\n![Infographic Tổng hợp cấu trúc điều khiển, vòng lặp range, chỉ số danh sách và hàm trong Python](/infographics/infographic-python-basics.jpg)\n\n```text'
  )
  WHERE slug = 'bai-1-cau-truc-dieu-khien-list-ham-python'
    AND content_md NOT LIKE '%infographic-python-basics.jpg%';

  -- 1G. Chủ đề 11-F-ICT - Bài 1 (Gắn Infographic SQL & ERD)
  UPDATE public.lessons
  SET content_md = regexp_replace(
    content_md,
    E'## 6\\. Hình ảnh và sơ đồ trực quan\\r?\\n```text',
    E'## 6. Hình ảnh và sơ đồ trực quan\n![Infographic Quy trình xử lí truy vấn tổng hợp GROUP BY và HAVING trong SQL](/infographics/infographic-sql-erd.jpg)\n\n```text'
  )
  WHERE slug = 'bai-1-ict-thiet-ke-va-khai-thac-csdl-quan-li'
    AND content_md NOT LIKE '%infographic-sql-erd.jpg%';

  -- 1H. Chủ đề 11-F-CS - Bài 1 (Gắn Infographic Tìm kiếm nhị phân & Big-O)
  UPDATE public.lessons
  SET content_md = regexp_replace(
    content_md,
    E'## 6\\. Hình ảnh và sơ đồ trực quan\\r?\\n```text',
    E'## 6. Hình ảnh và sơ đồ trực quan\n![Infographic Cơ chế chia đôi Tìm kiếm nhị phân O(log n) và Đồ thị tăng trưởng độ phức tạp Big-O](/infographics/infographic-algorithms-bigo.jpg)\n\n```text'
  )
  WHERE slug = 'bai-1-cs-tim-kiem-nhi-phan-sap-xep-do-phuc-tap'
    AND content_md NOT LIKE '%infographic-algorithms-bigo.jpg%';

  -- ==========================================================================
  -- 2. BỔ SUNG CÁC BÀI HỌC CHUYÊN SÂU MỚI TỪ TÀI LIỆU ÔN THI GDPT 2018
  -- ==========================================================================

  -- 2A. Chủ đề 12-A - Bài 2: Ứng dụng điển hình của AI và Cảnh báo rủi ro trong xã hội số
  INSERT INTO public.lessons (topic_id, title, slug, summary, content_md, estimated_minutes, xp_reward, order_index, is_published, is_key_lesson)
  VALUES (
    v_topic_a,
    'Bài 2. Ứng dụng điển hình của AI và Cảnh báo rủi ro trong xã hội số',
    'bai-2-ung-dung-va-canh-bao-rui-ro-ai',
    'Hệ thống hóa các lĩnh vực ứng dụng AI nổi bật (Thị giác máy tính, NLP, y tế, giáo dục, nông nghiệp thông minh) và phân tích các cảnh báo rủi ro (vi phạm quyền riêng tư, thiên lệch dữ liệu, Deepfake, mất việc làm, an toàn).',
    $MD$## 1. Mục tiêu bài học
- Nêu được các lĩnh vực đời sống và khoa học công nghệ đang phát triển mạnh mẽ nhờ thành tựu của **Trí tuệ nhân tạo (AI)**.
- Nhận biết được các nhánh ứng dụng phổ biến: **Thị giác máy tính (Computer Vision)**, **Xử lí ngôn ngữ tự nhiên (NLP)**, **Điều khiển tự động & Robotics**.
- Phân tích được các **cảnh báo rủi ro và thách thức đạo đức** khi ứng dụng AI trong đời sống (quyền riêng tư, Deepfake, thiên lệch thuật toán, lệ thuộc công nghệ, dịch chuyển việc làm).

## 2. Kiến thức trọng tâm
> AI mang lại bước đột phá lớn trong **y tế, giáo dục, tài chính, giao thông, nông nghiệp thông minh và an ninh**, nhưng đồng thời đặt ra nhiều **cảnh báo rủi ro** đòi hỏi con người phải kiểm soát chặt chẽ về **an toàn, minh bạch, quyền riêng tư và trách nhiệm pháp lí**.

## 3. Nội dung lý thuyết chi tiết
### 3.1. Các lĩnh vực ứng dụng điển hình của AI
| Lĩnh vực | Ứng dụng cụ thể | Nhánh kĩ thuật AI chủ đạo |
| :--- | :--- | :--- |
| **An ninh & Xác thực** | Nhận dạng khuôn mặt mở khóa điện thoại, xác minh danh tính tại sân bay, phát hiện giao dịch gian lận. | Thị giác máy tính (Computer Vision) & Học máy |
| **Y tế** | Hỗ trợ đọc ảnh X-quang/MRI phát hiện sớm khối u, dự đoán nguy cơ bệnh, hỗ trợ nghiên cứu dược phẩm. | Học sâu (Deep Learning) & Thị giác máy tính |
| **Giáo dục & Giao tiếp** | Dịch tự động đa ngôn ngữ, chuyển giọng nói thành văn bản, trợ lí học tập cá nhân hóa. | Xử lí ngôn ngữ tự nhiên (NLP) & AI tạo sinh |
| **Giao thông & Công nghiệp** | Xe tự hành nhận diện biển báo/vật cản, robot phân loại sản phẩm, tối ưu tuyến đường vận tải. | Điều khiển tự động & Học tăng cường |
| **Nông nghiệp thông minh** | Hệ thống tưới tiêu tự động theo cảm biến độ ẩm, máy bay không người lái phân tích sâu bệnh trên cây trồng. | Cảm biến IoT & Thị giác máy tính |

### 3.2. Các cảnh báo rủi ro của AI cần nắm vững
1. **Rủi ro về quyền riêng tư và bảo mật dữ liệu:** Các hệ thống AI thu thập lượng dữ liệu cá nhân khổng lồ (giọng nói, khuôn mặt, hành vi tiêu dùng); nếu lộ lọt hoặc bị khai thác trái phép sẽ xâm phạm nghiêm trọng quyền riêng tư.
2. **Thông tin sai lệch, ảo giác AI và Deepfake:** AI tạo sinh có thể tạo văn bản sai sự thật nghe rất thuyết phục (*hallucination*), hoặc giả mạo khuôn mặt, giọng nói (**Deepfake**) để lừa đảo chiếm đoạt tài sản, bôi nhọ danh dự.
3. **Thiên lệch thuật toán (AI Bias) và thiếu minh bạch:** Nếu tập dữ liệu huấn luyện mang định kiến hoặc mất cân bằng, AI có thể đưa ra quyết định thiếu công bằng trong tuyển dụng, tín dụng hay xét duyệt hồ sơ.
4. **Tác động tới việc làm và sự lệ thuộc công nghệ:** Các công việc lặp đi lặp lại dễ bị tự động hóa thay thế; nếu học sinh lạm dụng AI làm bài hộ sẽ suy giảm năng lực tư duy phản biện và sáng tạo.
5. **Rủi ro an toàn và trách nhiệm pháp lí:** Khi xe tự hành hoặc hệ thống hỗ trợ y tế gặp lỗi, bản thân AI **không có tư cách pháp nhân** nên không thể tự chịu trách nhiệm pháp lí; trách nhiệm luôn thuộc về tổ chức, nhà phát triển và người vận hành.

## 4. Khái niệm và thuật ngữ cần nhớ
- **Thị giác máy tính (Computer Vision):** Lĩnh vực giúp máy tính phân tích, nhận diện nội dung từ hình ảnh và video.
- **Xử lí ngôn ngữ tự nhiên (NLP):** Lĩnh vực giúp máy tính hiểu, dịch thuật, chuyển đổi giọng nói ↔ văn bản và đối thoại tự nhiên.
- **Deepfake:** Công nghệ học sâu tạo ra hình ảnh, âm thanh hoặc video giả mạo chân dung/giọng nói của một người như thật.
- **Thiên lệch dữ liệu (Data Bias):** Hiện tượng dữ liệu huấn luyện không đại diện đầy đủ hoặc chứa định kiến, làm kết quả dự đoán của AI bị sai lệch.

## 5. Ví dụ minh họa
- **Tình huống sử dụng AI có trách nhiệm trong học tập:**
  - *Cách dùng đúng:* Nhờ công cụ AI giải thích một khái niệm khó trong SQL, tạo thêm câu hỏi luyện tập, rồi tự đối chiếu lại với sách giáo khoa Tin học 12.
  - *Cách dùng sai:* Sao chép nguyên văn câu trả lời do AI sinh ra mà không kiểm chứng thông tin, nguồn trích dẫn và đạo văn trong bài tập nộp cho giáo viên.

## 6. Hình ảnh và sơ đồ trực quan
![Infographic Tổng quan Trí tuệ nhân tạo và các nhánh ứng dụng tiêu biểu](/infographics/infographic-ai.jpg)

## 7. Tình huống thực tế
Một kẻ lừa đảo dùng công nghệ **Deepfake** cắt ghép khuôn mặt và giả giọng nói của người thân để gọi video vay tiền khẩn cấp qua mạng xã hội. Để phòng tránh, học sinh cần nhận diện dấu hiệu bất thường (hình ảnh hơi giật ở vùng miệng/mắt, âm thanh thiếu tự nhiên) và **gọi điện thoại trực tiếp qua số di động đã lưu** để xác minh trước khi chuyển tiền.

## 8. Lỗi học sinh thường gặp
- **Tin tuyệt đối vào câu trả lời của chatbot AI:** AI tạo sinh dự đoán từ ngữ theo xác suất nên vẫn có thể tạo ra thông tin, số liệu hoặc đoạn mã sai (*ảo giác AI*).
- **Cho rằng AI có thể tự chịu trách nhiệm pháp lí hoặc thay thế hoàn toàn bác sĩ/giáo viên:** AI là công cụ hỗ trợ ra quyết định; phán quyết cuối cùng và trách nhiệm đạo đức, pháp lí luôn thuộc về con người.

## 9. Nội dung cần ghi nhớ
1. Thị giác máy tính xử lí ảnh/video; NLP xử lí văn bản/giọng nói; Robotics/Điều khiển tự động vận hành máy móc thông minh.
2. 5 nhóm rủi ro lớn của AI: quyền riêng tư dữ liệu, tin giả/Deepfake, thiên lệch thuật toán, dịch chuyển việc làm/lệ thuộc công nghệ, an toàn & trách nhiệm pháp lí.
3. Sử dụng AI có trách nhiệm: luôn kiểm chứng thông tin, bảo vệ dữ liệu cá nhân và tôn trọng bản quyền.

## 10. Hướng dẫn tự kiểm tra
Hoàn thành 3 câu hỏi tự kiểm tra bên dưới để ghi nhận hoàn thành bài học.$MD$,
    20, 30, 2, true, false
  )
  ON CONFLICT (slug) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    title = EXCLUDED.title,
    summary = EXCLUDED.summary,
    content_md = EXCLUDED.content_md,
    estimated_minutes = EXCLUDED.estimated_minutes,
    xp_reward = EXCLUDED.xp_reward,
    order_index = EXCLUDED.order_index,
    is_published = EXCLUDED.is_published,
    is_key_lesson = EXCLUDED.is_key_lesson
  RETURNING id INTO v_lesson_id;

  IF NOT EXISTS (SELECT 1 FROM public.questions WHERE lesson_id = v_lesson_id AND is_lesson_check = true) THEN
    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_topic_a, v_lesson_id, 'mcq', 'biet', 'common',
      'Kĩ thuật AI tạo ra video hoặc giọng nói giả mạo giống như thật nhằm mạo danh người khác thường được gọi là gì?',
      '[{"key":"A","text":"Deepfake"},{"key":"B","text":"Firewall"},{"key":"C","text":"Router"},{"key":"D","text":"Compiler"}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"A"}'::jsonb, 'Deepfake kết hợp học sâu (Deep Learning) để tổng hợp khuôn mặt, biểu cảm hoặc giọng nói giả mạo, là một trong những rủi ro phổ biến cần cảnh giác.');

    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_topic_a, v_lesson_id, 'mcq', 'biet', 'common',
      'Lĩnh vực nghiên cứu nào của AI giúp máy tính chuyển đổi giọng nói thành văn bản và dịch thuật tự động?',
      '[{"key":"A","text":"Xử lí ngôn ngữ tự nhiên (NLP)"},{"key":"B","text":"Thị giác máy tính (Computer Vision)"},{"key":"C","text":"Quản trị cơ sở dữ liệu"},{"key":"D","text":"Thiết kế mạch phần cứng"}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"A"}'::jsonb, 'Xử lí ngôn ngữ tự nhiên (NLP) chuyên giải quyết các bài toán hiểu văn bản, dịch máy và nhận dạng/tổng hợp tiếng nói.');

    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_topic_a, v_lesson_id, 'true_false_group', 'hieu', 'common',
      'Xét các phát biểu về ứng dụng và cảnh báo rủi ro của Trí tuệ nhân tạo (AI):',
      '[{"key":"a","text":"Nhận dạng chữ viết tay và nhận dạng khuôn mặt là các ứng dụng điển hình của Thị giác máy tính."},{"key":"b","text":"Nếu dữ liệu huấn luyện bị mất cân bằng hoặc chứa định kiến, mô hình AI có thể đưa ra dự đoán thiên lệch."},{"key":"c","text":"Mọi thông tin do chatbot AI tạo ra đều chính xác tuyệt đối nên học sinh không cần kiểm chứng lại."},{"key":"d","text":"AI có thể tự chịu trách nhiệm pháp lí hoàn toàn thay con người khi xảy ra sự cố y khoa."}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"a":true,"b":true,"c":false,"d":false}'::jsonb, E'- **a, b) Đúng.**\n- **c) Sai:** Chatbot AI tạo sinh vẫn có thể mắc lỗi "ảo giác AI", cần luôn kiểm chứng bằng nguồn tin cậy.\n- **d) Sai:** AI không có tư cách pháp nhân nên không thể tự chịu trách nhiệm pháp lí.');
  END IF;

  -- 2B. Chủ đề B - Bài 2: Chức năng mạng của HĐH & Thiết bị di động
  INSERT INTO public.lessons (topic_id, title, slug, summary, content_md, estimated_minutes, xp_reward, order_index, is_published, is_key_lesson)
  VALUES (
    v_topic_b,
    'Bài 2. Chia sẻ tài nguyên mạng trong Hệ điều hành và Kết nối thiết bị di động',
    'bai-2-chia-se-tai-nguyen-mang-va-thiet-bi-di-dong',
    'Thực hành chức năng mạng của hệ điều hành Windows (chia sẻ thư mục, phân quyền Read/Change/Full Control, chia sẻ máy in LAN) và kết nối mạng cho điện thoại/tablet.',
    $MD$## 1. Mục tiêu bài học
- Biết sử dụng các chức năng mạng của hệ điều hành để **chia sẻ tệp, thư mục và máy in** trong mạng cục bộ (LAN).
- Phân biệt rõ 3 mức phân quyền chia sẻ thư mục: **Read**, **Change**, **Full Control**.
- Biết cách kết nối thiết bị di động vào mạng máy tính qua **Wi-Fi**, **cáp chuyển đổi USB-C sang LAN (RJ45)** và phát điểm truy cập di động (**Mobile Hotspot**).

## 2. Kiến thức trọng tâm
> Để chia sẻ an toàn một thư mục dữ liệu trong mạng LAN của lớp học mà chỉ cho các máy khác **xem và sao chép, không được sửa hay xóa**, giáo viên cần chọn mức phân quyền **`Read`**.

## 3. Nội dung lý thuyết chi tiết
### 3.1. Các bước chia sẻ thư mục và máy in trong mạng LAN (Windows)
1. **Bật tính năng khám phá mạng & chia sẻ:** Mở *Network and Sharing Center* → *Change advanced sharing settings* → bật **Turn on network discovery** và **Turn on file and printer sharing**.
2. **Chia sẻ thư mục:** Nháy chuột phải vào thư mục → *Properties* → thẻ *Sharing* → *Advanced Sharing* → tích **Share this folder** → bấm **Permissions** để phân quyền.
3. **Chia sẻ máy in mạng:** Mở *Settings* → *Printers & scanners* → chọn máy in → *Printer properties* → thẻ *Sharing* → tích **Share this printer**.

### 3.2. Phân biệt 3 mức phân quyền chia sẻ (Share Permissions)
| Mức quyền | Xem & Sao chép tệp | Sửa & Tạo tệp mới | Xóa tệp | Đổi quyền truy cập |
| :--- | :---: | :---: | :---: | :---: |
| **Read** | Có | Không | Không | Không |
| **Change** | Có | Có | Có | Không |
| **Full Control** | Có | Có | Có | Có |

### 3.3. Kết nối mạng cho thiết bị thông minh
- **Qua Wi-Fi:** Mở *Settings → Wi-Fi*, chọn đúng tên mạng (SSID) của Access Point và nhập mật khẩu bảo mật (WPA2/WPA3).
- **Qua cáp chuyển đổi USB-C sang LAN (RJ45):** Dùng khi khu vực không có Wi-Fi hoặc cần đường truyền có dây ổn định tốc độ cao cho máy tính bảng/điện thoại có cổng USB-C.
- **Điểm truy cập di động (Mobile Hotspot):** Biến điện thoại đang có kết nối 4G/5G thành điểm phát Wi-Fi tạm thời cho laptop.

## 4. Khái niệm và thuật ngữ cần nhớ
- **Network Discovery:** Chức năng cho phép máy tính nhìn thấy và được nhìn thấy bởi các máy khác trong cùng mạng LAN.
- **Permissions (Phân quyền):** Cơ chế kiểm soát người dùng mạng được làm gì (đọc, sửa, xóa) trên tài nguyên được chia sẻ.
- **Mobile Hotspot:** Tính năng chia sẻ kết nối Internet di động từ điện thoại sang thiết bị khác qua Wi-Fi.

## 5. Ví dụ minh họa
**Tình huống phòng thực hành:** Giáo viên muốn chia sẻ thư mục `De_On_Thi_Tin12` từ máy chủ cho 30 máy học sinh tải đề về làm nhưng **ngăn học sinh lỡ tay xóa mất đề gốc**.
- **Cách thiết lập chuẩn:** Trong *Advanced Sharing → Permissions*, chọn nhóm `Everyone` và **chỉ đánh dấu chọn `Read`** (bỏ chọn `Change` và `Full Control`).

## 6. Hình ảnh và sơ đồ trực quan
![Infographic Kết nối mạng LAN, chia sẻ máy in và truy cập không dây Access Point](/infographics/infographic-network.jpg)

## 7. Tình huống thực tế
Khi học sinh chia sẻ máy in từ máy tính A sang máy tính B trong cùng mạng LAN nhưng máy B không in được khi máy A đã tắt nguồn. Nguyên nhân: máy in đang cắm trực tiếp vào máy A qua USB nên **máy A phải bật và kết nối mạng** thì các máy khác mới in qua chia sẻ được (trừ trường hợp máy in có cổng mạng riêng cắm thẳng vào Switch/Wi-Fi).

## 8. Lỗi học sinh thường gặp
- **Cấp nhầm `Full Control` cho `Everyone`:** Khiến bất kì ai trong mạng LAN cũng có thể xóa toàn bộ dữ liệu chia sẻ.
- **Quên bật `File and printer sharing` trong Advanced sharing settings:** Làm máy khác không nhìn thấy thư mục dù đã bấm Share.

## 9. Nội dung cần ghi nhớ
1. Phân quyền tối thiểu để chỉ cho đọc/sao chép là **`Read`**.
2. Thiết bị di động cổng USB-C có thể nối mạng LAN có dây nhờ cáp chuyển **USB-C sang LAN (RJ45)**.
3. Chia sẻ máy in trực tiếp qua một máy trạm yêu cầu máy trạm đó phải đang bật.

## 10. Hướng dẫn tự kiểm tra
Hoàn thành 3 câu hỏi tự kiểm tra bên dưới để hoàn thành bài học.$MD$,
    20, 30, 2, true, false
  )
  ON CONFLICT (slug) DO UPDATE SET
    title = EXCLUDED.title,
    summary = EXCLUDED.summary,
    content_md = EXCLUDED.content_md,
    order_index = EXCLUDED.order_index,
    is_published = EXCLUDED.is_published
  RETURNING id INTO v_lesson_id;

  IF NOT EXISTS (SELECT 1 FROM public.questions WHERE lesson_id = v_lesson_id AND is_lesson_check = true) THEN
    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_topic_b, v_lesson_id, 'mcq', 'hieu', 'common',
      'Khi chia sẻ thư mục tài liệu ôn tập trong mạng LAN, giáo viên muốn học sinh **chỉ xem và sao chép được tệp, không thể sửa hay xóa tệp gốc** thì cần cấp quyền nào cho nhóm `Everyone`?',
      '[{"key":"A","text":"Read"},{"key":"B","text":"Change"},{"key":"C","text":"Full Control"},{"key":"D","text":"Write Only"}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"A"}'::jsonb, 'Quyền `Read` cho phép đọc và sao chép tệp về máy, nhưng không cho chỉnh sửa hay xóa tệp gốc trên máy chia sẻ.');

    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_topic_b, v_lesson_id, 'mcq', 'biet', 'common',
      'Tính năng **Mobile Hotspot** trên điện thoại thông minh dùng để làm gì?',
      '[{"key":"A","text":"Chia sẻ kết nối mạng di động (4G/5G) thành điểm phát Wi-Fi cho thiết bị khác truy cập."},{"key":"B","text":"Tăng dung lượng bộ nhớ RAM của điện thoại."},{"key":"C","text":"Tự động sao lưu ổ đĩa cứng máy tính lên Switch."},{"key":"D","text":"Khóa toàn bộ kết nối Bluetooth của điện thoại."}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"A"}'::jsonb, 'Mobile Hotspot biến điện thoại đang có kết nối dữ liệu di động thành điểm phát Wi-Fi cho laptop hoặc máy tính bảng.');

    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_topic_b, v_lesson_id, 'true_false_group', 'hieu', 'common',
      'Xét tình huống chia sẻ máy in và tệp trong phòng thực hành Tin học nối chung mạng LAN:',
      '[{"key":"a","text":"Cần bật tính năng File and printer sharing trong cài đặt mạng của hệ điều hành trước khi chia sẻ."},{"key":"b","text":"Nếu cấp quyền Full Control cho Everyone thì học sinh có thể xóa nhầm tệp gốc trong thư mục chia sẻ."},{"key":"c","text":"Máy tính bảng có cổng USB-C không thể kết nối vào mạng LAN có dây dù có cáp chuyển đổi USB-C sang LAN."},{"key":"d","text":"Nếu máy in nối trực tiếp bằng cáp USB vào máy chủ giáo viên, các máy khác sẽ không in được khi máy giáo viên tắt nguồn."}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"a":true,"b":true,"c":false,"d":true}'::jsonb, E'- **a, b, d) Đúng.**\n- **c) Sai:** Thiết bị có cổng USB-C hoàn toàn nối được mạng LAN có dây thông qua cáp chuyển đổi USB-C sang cổng RJ45.');
  END IF;

  -- 2C. Chủ đề D - Bài 1 (HOÀN THIỆN CHUYÊN SÂU + Infographic + 3 câu kiểm tra)
  INSERT INTO public.lessons (topic_id, title, slug, summary, content_md, estimated_minutes, xp_reward, order_index, is_published, is_key_lesson)
  VALUES (
    v_topic_d,
    'Bài 1. Giao tiếp trong thế giới ảo, ứng xử nhân văn và pháp luật môi trường số',
    'bai-1-giu-gin-tinh-nhan-van-the-gioi-ao',
    'Phân tích sâu ưu/nhược điểm của giao tiếp trong không gian mạng, 4 quy tắc ứng xử nhân văn, Luật An ninh mạng, Bộ Quy tắc ứng xử trên MXH và bảo vệ dữ liệu cá nhân.',
    $MD$## 1. Mục tiêu bài học
- Phân tích được **ưu điểm** và **nhược điểm** của giao tiếp trong không gian mạng qua các ví dụ cụ thể.
- Vận dụng được nguyên tắc **ứng xử nhân văn** trong các tình huống thực tế trên mạng xã hội, diễn đàn, lớp học trực tuyến.
- Nhận biết được các quy định cốt lõi của **Luật An ninh mạng** và **Bộ Quy tắc ứng xử trên mạng xã hội** tại Việt Nam.

## 2. Kiến thức trọng tâm
> Không gian mạng giúp kết nối không giới hạn khoảng cách nhưng dễ thiếu tín hiệu cảm xúc trực tiếp và tiềm ẩn nguy cơ ẩn danh, lừa đảo. Học sinh cần giữ vững 4 chuẩn mực: **Tôn trọng – Lịch sự – Kiểm chứng thông tin – Bảo vệ dữ liệu cá nhân**.

## 3. Nội dung lý thuyết chi tiết
### 3.1. So sánh ưu điểm và hạn chế của giao tiếp trong thế giới ảo
| Ưu điểm nổi bật | Hạn chế & Nguy cơ cần cảnh giác |
| :--- | :--- |
| Không phụ thuộc khoảng cách địa lí và múi giờ; trao đổi tức thì. | **Thiếu tín hiệu phi ngôn ngữ** (nét mặt, ánh mắt, ngữ điệu) nên dễ hiểu nhầm cảm xúc. |
| Cho phép giao tiếp đồng thời với nhiều người (nhóm học tập, lớp trực tuyến). | Nguy cơ **bắt nạt trực tuyến (cyberbullying)**, bình luận tiêu cực núp bóng tài khoản ẩn danh. |
| Lưu trữ được lịch sử trao đổi, dễ chia sẻ học liệu đa phương tiện. | Dễ bị **mạo danh, lừa đảo trực tuyến (phishing)**, lộ thông tin cá nhân hoặc nghiện mạng xã hội. |
| Giúp người rụt rè dễ dàng bày tỏ ý kiến học thuật hơn. | Lan truyền nhanh tin giả (**fake news**) nếu người dùng chia sẻ thiếu kiểm chứng. |

### 3.2. Bộ Quy tắc ứng xử trên mạng xã hội (4 quy tắc cốt lõi)
1. **Quy tắc Tôn trọng, tuân thủ pháp luật:** Tuân thủ pháp luật Việt Nam (Luật An ninh mạng, Luật Sở hữu trí tuệ), tôn trọng quyền và lợi ích hợp pháp của tổ chức, cá nhân.
2. **Quy tắc Lành mạnh:** Hành vi ứng xử phù hợp giá trị đạo đức, văn hóa truyền thống tốt đẹp của dân tộc.
3. **Quy tắc An toàn, bảo mật thông tin:** Tự bảo vệ tài khoản bằng mật khẩu mạnh/xác thực 2 bước; không chia sẻ công khai CCCD, địa chỉ nhà, mật khẩu, mã OTP.
4. **Quy tắc Trách nhiệm:** Chịu trách nhiệm về mọi nội dung đăng tải, bình luận, chia sẻ; không phát tán thông tin sai sự thật.

## 4. Khái niệm và thuật ngữ cần nhớ
- **Bắt nạt trực tuyến (Cyberbullying):** Hành vi công kích, miệt thị, bôi nhọ hoặc cô lập người khác trên môi trường số.
- **Lừa đảo giả mạo (Phishing):** Gửi đường dẫn/tin nhắn giả danh ngân hàng, nhà trường, người quen để đánh cắp mật khẩu hoặc mã OTP.
- **Dấu chân số (Digital Footprint):** Toàn bộ dữ liệu lưu vết (bài đăng, bình luận, ảnh) tồn tại lâu dài trên Internet.

## 5. Ví dụ minh họa
- **Ứng xử nhân văn khi thảo luận nhóm học tập online:** Góp ý trực tiếp vào nội dung bài làm (*"Đoạn code SQL ở dòng 4 thiếu điều kiện WHERE"*), tránh công kích cá nhân; không viết toàn bộ câu bằng CHỮ IN HOA (gây cảm giác quát mắng).
- **Xử lí khi thấy bạn bị chế ảnh bêu riếu trên mạng:** Không bấm thích, không chia sẻ tiếp; chụp lại bằng chứng và báo ngay cho giáo viên chủ nhiệm hoặc gia đình.

## 6. Hình ảnh và sơ đồ trực quan
![Infographic Công dân số văn minh: Bảo vệ quyền riêng tư, Kiểm chứng thông tin, Ứng xử nhân văn và Tuân thủ pháp luật](/infographics/infographic-digital-ethics.jpg)

## 7. Tình huống thực tế
Một tài khoản có ảnh đại diện giống hệt lớp trưởng nhắn tin nhờ em chuyển gấp 500.000 đồng hoặc gửi mã OTP vừa nhắn về điện thoại. Đây là dấu hiệu điển hình của **mạo danh lừa đảo (account takeover / phishing)**: tuyệt đối không cung cấp OTP và phải gọi điện thoại thoại trực tiếp để xác minh.

## 8. Lỗi học sinh thường gặp
- **Nghĩ chia sẻ lại tin chưa kiểm chứng không phải chịu trách nhiệm:** Thực tế hành vi phát tán tin giả gây hoang mang vẫn có thể bị xử phạt theo quy định pháp luật.
- **Tạo tài khoản ẩn danh để bình luận xúc phạm người khác:** Mọi truy cập mạng đều lưu dấu vết kĩ thuật và đều chịu trách nhiệm trước pháp luật.

## 9. Nội dung cần ghi nhớ
1. Giao tiếp mạng nhanh và tiện nhưng thiếu tín hiệu phi ngôn ngữ — luôn viết rõ ràng, lịch sự và đồng cảm.
2. **Không bao giờ** chia sẻ mật khẩu, mã OTP, ảnh CCCD công khai trên mạng.
3. Luôn kiểm chứng nguồn chính thống trước khi chia sẻ thông tin nóng; nói không với bắt nạt mạng.

## 10. Hướng dẫn tự kiểm tra
Hoàn thành 3 câu hỏi tự kiểm tra bên dưới để ghi nhận hoàn thành Chủ đề D.$MD$,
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
      v_topic_d, v_lesson_id, 'mcq', 'biet', 'common',
      'Hạn chế đặc trưng nào của giao tiếp qua văn bản trong thế giới ảo dễ khiến người đọc hiểu nhầm thái độ của người gửi?',
      '[{"key":"A","text":"Thiếu các tín hiệu phi ngôn ngữ như nét mặt, ánh mắt, giọng điệu."},{"key":"B","text":"Không thể gửi được cho người ở tỉnh thành khác."},{"key":"C","text":"Không thể lưu lại lịch sử cuộc trò chuyện."},{"key":"D","text":"Chỉ giao tiếp được giữa hai người tại một thời điểm."}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"A"}'::jsonb, 'Giao tiếp qua văn bản trực tuyến thiếu nét mặt, cử chỉ, ngữ điệu nên dễ phát sinh hiểu nhầm cảm xúc.');

    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_topic_d, v_lesson_id, 'mcq', 'hieu', 'common',
      'Hành động nào sau đây thể hiện **ứng xử nhân văn và có trách nhiệm** khi thấy một bài đăng bôi nhọ bạn học trên mạng xã hội?',
      '[{"key":"A","text":"Không chia sẻ hay bình luận hùa theo; báo cáo bài đăng vi phạm và thông báo cho thầy cô/gia đình hỗ trợ bạn."},{"key":"B","text":"Chia sẻ về trang cá nhân kèm lời bình luận tò mò để nhiều người cùng xem."},{"key":"C","text":"Lập tài khoản ẩn danh vào công kích lại người đăng bài."},{"key":"D","text":"Tải ảnh bôi nhọ gửi vào nhóm chat lớp để bàn tán."}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"A"}'::jsonb, 'Ứng xử nhân văn là không tiếp tay phát tán nội dung bạo lực mạng, chủ động báo cáo vi phạm và hỗ trợ nạn nhân kịp thời.');

    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_topic_d, v_lesson_id, 'true_false_group', 'hieu', 'common',
      'Xét các nhận định về an toàn thông tin và Bộ Quy tắc ứng xử trên mạng xã hội:',
      '[{"key":"a","text":"Không nên đăng tải công khai số CCCD, địa chỉ nhà riêng hoặc ảnh thẻ chứa mã số cá nhân lên mạng xã hội."},{"key":"b","text":"Sử dụng tài khoản ẩn danh bình luận xúc phạm danh dự người khác thì không phải chịu trách nhiệm pháp lí."},{"key":"c","text":"Khi nhận được tin nhắn mượn tiền qua mạng xã hội từ tài khoản người quen, cần gọi điện xác minh trực tiếp trước khi chuyển khoản."},{"key":"d","text":"Trích dẫn nguồn rõ ràng khi sử dụng bài viết, hình ảnh của tác giả khác là biểu hiện tôn trọng bản quyền số."}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"a":true,"b":false,"c":true,"d":true}'::jsonb, E'- **a, c, d) Đúng.**\n- **b) Sai:** Mọi hành vi xúc phạm danh dự, vu khống trên mạng đều chịu trách nhiệm trước pháp luật kể cả khi dùng tài khoản ẩn danh.');
  END IF;

  -- 2D. Chủ đề F - Bài 2 (MỚI): Đa phương tiện (audio, video, iframe) & Thẻ ngữ nghĩa HTML5
  INSERT INTO public.lessons (topic_id, title, slug, summary, content_md, estimated_minutes, xp_reward, order_index, is_published, is_key_lesson)
  VALUES (
    v_topic_f,
    'Bài 2. Chèn đa phương tiện (audio, video, iframe) và bố cục ngữ nghĩa HTML5',
    'bai-2-da-phuong-tien-va-bo-cuc-html5',
    'Nắm vững cách chèn âm thanh (<audio>), video (<video>), khung nhúng (<iframe>) cùng các thẻ ngữ nghĩa HTML5 (<header>, <nav>, <main>, <article>, <footer>).',
    $MD$## 1. Mục tiêu bài học
- Sử dụng đúng các thẻ nhúng đa phương tiện chuẩn HTML5: `<audio>`, `<video>`, `<source>` và khung nhúng `<iframe>`.
- Giải thích được vai trò của các thuộc tính `controls`, `autoplay`, `loop`, `muted`, `poster`, `width`, `height`.
- Biết sử dụng các thẻ ngữ nghĩa HTML5 (`<header>`, `<nav>`, `<main>`, `<section>`, `<article>`, `<footer>`) để tổ chức bố cục trang web rõ ràng.

## 2. Kiến thức trọng tâm
> Trong HTML5, muốn người dùng có **nút phát/tạm dừng/âm lượng** cho `<audio>` và `<video>`, bắt buộc phải khai báo thuộc tính **`controls`**. Để nhúng một trang web khác, bản đồ hoặc video YouTube vào trang hiện tại, ta dùng thẻ **`<iframe>`**.

## 3. Nội dung lý thuyết chi tiết
### 3.1. Các thẻ đa phương tiện & khung nhúng
| Thẻ HTML5 | Chức năng | Thuộc tính quan trọng |
| :--- | :--- | :--- |
| **`<audio>`** | Chèn tệp âm thanh (`.mp3`, `.wav`, `.ogg`) | `src`, `controls`, `loop`, `muted` |
| **`<video>`** | Chèn tệp video (`.mp4`, `.webm`) | `src`, `controls`, `width`, `height`, `poster` (ảnh đại diện trước khi phát) |
| **`<source>`** | Cung cấp nhiều định dạng dự phòng bên trong `<audio>`/`<video>` | `src`, `type` (vd: `video/mp4`, `audio/mpeg`) |
| **`<iframe>`** | Tạo khung nội tuyến nhúng trang web/tài liệu khác vào trang hiện tại | `src`, `width`, `height`, `title` |

### 3.2. Các thẻ bố cục ngữ nghĩa (Semantic HTML5)
- `<header>`: Phần đầu trang (logo, tiêu đề chính).
- `<nav>`: Thanh điều hướng chứa các siêu liên kết (`<a>`).
- `<main>`: Nội dung chính duy nhất của trang.
- `<section>` / `<article>`: Phân chia các khối chủ đề hoặc bài viết độc lập.
- `<footer>`: Chân trang (thông tin bản quyền, địa chỉ liên hệ).

## 4. Khái niệm và thuật ngữ cần nhớ
- **Thuộc tính Boolean trong HTML:** Như `controls`, `loop`, `muted`, `required` — chỉ cần viết tên thuộc tính trong thẻ mở là bật giá trị `true`.
- **Semantic HTML (HTML ngữ nghĩa):** Dùng tên thẻ phản ánh đúng vai trò nội dung thay vì lạm dụng `<div>` ở mọi nơi, giúp trình duyệt, công cụ tìm kiếm và trình đọc màn hình hiểu rõ cấu trúc trang.

## 5. Ví dụ minh họa (kèm mã nguồn HTML5 & giải thích chi tiết)
```html
<!DOCTYPE html>
<html lang="vi">
<head>
  <meta charset="UTF-8">
  <title>Thư viện Đa phương tiện — THPT Trần Phú</title>
</head>
<body>
  <header>
    <h1>Bài giảng Tin học 12</h1>
    <nav>
      <a href="#video">Video bài giảng</a> |
      <a href="#audio">Audio tóm tắt</a> |
      <a href="#bando">Bản đồ trường</a>
    </nav>
  </header>

  <main>
    <section id="video">
      <h2>1. Video minh họa</h2>
      <video width="640" height="360" controls poster="anh-bia.jpg">
        <source src="bai-giang-html.mp4" type="video/mp4">
        Trình duyệt của bạn không hỗ trợ phát video HTML5.
      </video>
    </section>

    <section id="audio">
      <h2>2. Tệp âm thanh ôn tập</h2>
      <audio controls loop>
        <source src="tom-tat-chu-de-a.mp3" type="audio/mpeg">
      </audio>
    </section>

    <section id="bando">
      <h2>3. Khung nhúng trang thông tin</h2>
      <iframe src="thong-bao.html" width="640" height="240" title="Thông báo nhà trường"></iframe>
    </section>
  </main>

  <footer>
    <p>© Tổ Tin học — Trường THPT Trần Phú</p>
  </footer>
</body>
</html>
```
**Giải thích chi tiết:**
- Thẻ `<video>` có `controls` để hiện thanh điều khiển và `poster="anh-bia.jpg"` để hiển thị ảnh bìa trước khi học sinh bấm nút phát.
- Thẻ `<audio controls loop>` phát lặp lại liên tục tệp âm thanh `.mp3`.
- Thẻ `<iframe src="thong-bao.html">` hiển thị nội dung tệp `thong-bao.html` ngay bên trong một khung hình chữ nhật trên trang chính.

## 6. Hình ảnh và sơ đồ trực quan
![Infographic Cấu trúc cây DOM HTML5 và bố cục các thẻ ngữ nghĩa header, nav, main, footer](/infographics/infographic-html-dom.jpg)

## 7. Tình huống thực tế
Khi nhúng video bài giảng lên cổng học tập nhà trường, nếu quên thuộc tính `controls`, người học mở trang lên chỉ thấy một khung ảnh tĩnh và không có nút bấm để phát video.

## 8. Lỗi học sinh thường gặp
- **Quên thuộc tính `controls`** trong `<video>` / `<audio>` khiến thanh điều khiển không hiện ra.
- **Đặt `autoplay` không kèm `muted`:** Phần lớn trình duyệt hiện đại tự chặn video tự động phát nếu có âm thanh.
- **Nhầm `<iframe>` với `<a>`:** `<a>` chuyển hướng sang trang khác khi nhấp chuột; `<iframe>` hiển thị trực tiếp trang khác **ngay trong** khung của trang hiện tại.

## 9. Nội dung cần ghi nhớ
1. `<audio>` và `<video>` cần `controls` để hiển thị bộ điều khiển.
2. `<iframe>` dùng thuộc tính `src` để nhúng trang web/nội dung khác vào trong trang hiện tại.
3. Thẻ ngữ nghĩa `<header>`, `<nav>`, `<main>`, `<section>`, `<footer>` giúp cấu trúc trang rõ ràng, chuẩn HTML5.

## 10. Hướng dẫn tự kiểm tra
Hoàn thành 3 câu hỏi tự kiểm tra bên dưới trước khi sang Bài 3 (CSS).$MD$,
    20, 30, 2, true, false
  )
  ON CONFLICT (slug) DO UPDATE SET
    title = EXCLUDED.title,
    summary = EXCLUDED.summary,
    content_md = EXCLUDED.content_md,
    order_index = EXCLUDED.order_index,
    is_published = EXCLUDED.is_published
  RETURNING id INTO v_lesson_id;

  IF NOT EXISTS (SELECT 1 FROM public.questions WHERE lesson_id = v_lesson_id AND is_lesson_check = true) THEN
    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_topic_f, v_lesson_id, 'mcq', 'biet', 'common',
      'Thuộc tính nào của thẻ `<video>` giúp hiển thị thanh điều khiển (nút phát, tạm dừng, âm lượng) cho người xem?',
      '[{"key":"A","text":"controls"},{"key":"B","text":"poster"},{"key":"C","text":"loop"},{"key":"D","text":"alt"}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"A"}'::jsonb, 'Thuộc tính `controls` yêu cầu trình duyệt hiển thị thanh điều khiển phát video/âm thanh.');

    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_topic_f, v_lesson_id, 'mcq', 'biet', 'common',
      'Thẻ HTML nào dùng để tạo một khung nội tuyến nhúng trực tiếp một trang web khác vào bên trong trang hiện tại?',
      '[{"key":"A","text":"<iframe>"},{"key":"B","text":"<audio>"},{"key":"C","text":"<link>"},{"key":"D","text":"<meta>"}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"A"}'::jsonb, 'Thẻ `<iframe>` (inline frame) cho phép nhúng một tài liệu HTML hoặc trang web khác vào trong trang web hiện tại thông qua thuộc tính `src`.');

    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_topic_f, v_lesson_id, 'true_false_group', 'hieu', 'common',
      E'Xét đoạn mã HTML5 sau:\n```html\n<video width="600" controls poster="bia.png">\n  <source src="intro.mp4" type="video/mp4">\n</video>\n```',
      '[{"key":"a","text":"Video hiển thị với chiều rộng 600 pixel và có đầy đủ nút phát/tạm dừng."},{"key":"b","text":"Trước khi người dùng bấm phát, ảnh bia.png sẽ hiển thị làm ảnh đại diện cho khung video."},{"key":"c","text":"Nếu bỏ thuộc tính controls thì trình duyệt vẫn tự hiện nút tăng giảm âm lượng."},{"key":"d","text":"Thẻ <source> cho phép khai báo tệp nguồn và kiểu định dạng video/mp4."}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"a":true,"b":true,"c":false,"d":true}'::jsonb, E'- **a, b, d) Đúng.**\n- **c) Sai:** Thiếu `controls` thì thanh điều khiển (phát, âm lượng, tua) sẽ không hiển thị.');
  END IF;

  -- 2E. Chủ đề CSDL - Bài 2 (MỚI): Hệ QTCSDL (DDL/DML/DCL), Kiến trúc tập trung vs phân tán & Bảo mật CSDL
  INSERT INTO public.lessons (topic_id, title, slug, summary, content_md, estimated_minutes, xp_reward, order_index, is_published, is_key_lesson)
  VALUES (
    v_topic_csdl,
    'Bài 2. Hệ Quản trị CSDL (DDL/DML/DCL), Kiến trúc tập trung – phân tán và Bảo mật CSDL',
    'bai-2-he-qtcsdl-kien-truc-va-bao-mat-csdl',
    'Phân biệt 3 nhóm lệnh SQL (DDL, DML, DCL), so sánh kiến trúc hệ CSDL tập trung với hệ CSDL phân tán và các biện pháp bảo mật, sao lưu an toàn dữ liệu.',
    $MD$## 1. Mục tiêu bài học
- Phân biệt được 3 nhóm ngôn ngữ trong SQL: **DDL** (Định nghĩa dữ liệu), **DML** (Thao tác dữ liệu) và **DCL** (Kiểm soát truy cập).
- So sánh được **hệ CSDL tập trung** và **hệ CSDL phân tán** (ưu điểm, nhược điểm, tình huống áp dụng).
- Trình bày được tầm quan trọng và các biện pháp **bảo mật, an toàn hệ CSDL**.

## 2. Kiến thức trọng tâm
> SQL gồm 3 nhóm chức năng chính: **DDL (`CREATE`, `ALTER`, `DROP`)** tạo/sửa cấu trúc bảng; **DML (`SELECT`, `INSERT`, `UPDATE`, `DELETE`)** truy xuất/cập nhật dữ liệu; **DCL (`GRANT`, `REVOKE`)** phân quyền bảo mật.

## 3. Nội dung lý thuyết chi tiết
### 3.1. Phân loại 3 nhóm lệnh của Hệ QTCSDL (DBMS)
| Nhóm lệnh | Tên tiếng Anh | Chức năng | Lệnh tiêu biểu |
| :--- | :--- | :--- | :--- |
| **DDL** | Data Definition Language | Khai báo, chỉnh sửa hoặc xóa **cấu trúc bảng**, khóa, ràng buộc. | `CREATE TABLE`, `ALTER TABLE`, `DROP TABLE` |
| **DML** | Data Manipulation Language | Thêm, sửa, xóa và truy vấn **dữ liệu (bản ghi)** trong bảng. | `INSERT`, `UPDATE`, `DELETE`, `SELECT` |
| **DCL** | Data Control Language | Cấp hoặc thu hồi **quyền truy cập** của người dùng/vai trò. | `GRANT`, `REVOKE` |

### 3.2. So sánh Hệ CSDL Tập trung và Hệ CSDL Phân tán
| Tiêu chí | Hệ CSDL Tập trung | Hệ CSDL Phân tán |
| :--- | :--- | :--- |
| **Nơi lưu trữ** | Toàn bộ dữ liệu lưu tại **một máy chủ duy nhất** (hoặc cụm tại 1 địa điểm). | Dữ liệu được phân mảnh/nhân bản và lưu trên **nhiều máy trạm/máy chủ kết nối mạng**. |
| **Ưu điểm** | Dễ quản lí, đảm bảo tính nhất quán dữ liệu cao, chi phí triển khai thấp hơn. | Tốc độ truy cập tại chỗ nhanh, chịu lỗi tốt hơn (một nút hỏng hệ thống vẫn chạy), dễ mở rộng theo quy mô địa lí. |
| **Hạn chế** | Nếu máy chủ trung tâm gặp sự cố hoặc quá tải, toàn hệ thống bị gián đoạn. | Thiết kế và đồng bộ nhất quán dữ liệu phức tạp, chi phí bảo trì và bảo mật cao hơn. |
| **Ví dụ** | CSDL quản lí thư viện của một trường THPT. | Hệ thống CSDL ngân hàng có chi nhánh toàn quốc hoặc mạng xã hội toàn cầu. |

### 3.3. Các biện pháp bảo mật và an toàn hệ CSDL
1. **Chính sách & ý thức người dùng:** Quy định rõ trách nhiệm bảo vệ mật khẩu và dữ liệu học sinh.
2. **Phân quyền truy cập theo vai trò (RBAC / DCL):** Học sinh chỉ xem điểm của mình, không có quyền sửa bảng điểm; giáo viên được nhập điểm môn mình dạy.
3. **Mã hóa dữ liệu nhạy cảm & đường truyền (HTTPS/TLS):** Chống đọc trộm dữ liệu khi bị đánh cắp tệp hoặc nghe lén mạng.
4. **Sao lưu định kì (Backup) & phục hồi:** Lưu bản sao dự phòng ở vị trí an toàn để khôi phục nhanh khi hỏng ổ cứng hoặc bị mã độc tấn công.
5. **Lưu nhật kí truy cập (Audit Log):** Ghi lại ai đã sửa/xóa dữ liệu vào thời điểm nào để truy vết sự cố.

## 4. Khái niệm và thuật ngữ cần nhớ
- **DBMS (Database Management System):** Hệ quản trị cơ sở dữ liệu (MySQL, PostgreSQL, SQL Server, Access...).
- **CSDL tập trung vs CSDL phân tán:** Khác nhau ở vị trí lưu trữ dữ liệu (1 nút trung tâm hay nhiều nút liên kết mạng).
- **Sao lưu (Backup):** Tạo bản sao dự phòng dữ liệu định kì để phòng ngừa mất mát.

## 5. Ví dụ minh họa (kèm mã nguồn SQL phân quyền DCL & giải thích)
```sql
-- DDL: Tạo cấu trúc bảng thông báo
CREATE TABLE thong_bao (
  id       INT PRIMARY KEY,
  tieu_de  VARCHAR(200) NOT NULL
);

-- DML: Thêm một dòng dữ liệu
INSERT INTO thong_bao (id, tieu_de)
VALUES (1, 'Lịch thi thử tốt nghiệp đợt 1');

-- DCL: Chỉ cấp quyền ĐỌC cho vai trò học sinh, thu hồi quyền XÓA
GRANT SELECT ON thong_bao TO student_role;
REVOKE DELETE ON thong_bao FROM student_role;
```
**Giải thích chi tiết:** Ba câu lệnh trên minh họa rõ sự khác biệt giữa **DDL** (tạo vỏ bảng), **DML** (nạp nội dung vào bảng) và **DCL** (kiểm soát ai được đọc/xóa bảng).

## 6. Hình ảnh và sơ đồ trực quan
![Infographic Hệ cơ sở dữ liệu quan hệ và luồng thao tác truy vấn SQL](/infographics/infographic-sql-erd.jpg)

## 7. Tình huống thực tế
Chính trang web ôn thi Tin học 12 Trường THPT Trần Phú này đang áp dụng đồng thời cả **phân quyền vai trò (học sinh không thể đọc bảng đáp án `question_keys`)**, **mã hóa kết nối HTTPS**, **sao lưu hằng ngày** và **nhật kí kiểm toán `audit_logs`**.

## 8. Lỗi học sinh thường gặp
- **Nhầm `CREATE TABLE` thuộc DML:** Sai — tạo/sửa/xóa cấu trúc bảng là **DDL**; thêm/sửa/xóa dòng dữ liệu mới là **DML**.
- **Nhầm `DELETE` với `DROP TABLE`:** `DELETE` xóa **dữ liệu bên trong bảng** (bảng vẫn còn); `DROP TABLE` xóa luôn **cấu trúc bảng**.

## 9. Nội dung cần ghi nhớ
1. **DDL** = định nghĩa cấu trúc (`CREATE`, `ALTER`, `DROP`); **DML** = thao tác dữ liệu (`INSERT`, `UPDATE`, `DELETE`, `SELECT`); **DCL** = phân quyền (`GRANT`, `REVOKE`).
2. Hệ **tập trung** dễ quản lí nhất quán; hệ **phân tán** chịu lỗi tốt và phục vụ đa khu vực địa lí.
3. Bảo mật CSDL gồm: phân quyền, mã hóa, sao lưu định kì và ghi nhật kí hệ thống.

## 10. Hướng dẫn tự kiểm tra
Hoàn thành 3 câu hỏi tự kiểm tra bên dưới để ghi nhận hoàn thành Chủ đề CSDL.$MD$,
    20, 30, 2, true, false
  )
  ON CONFLICT (slug) DO UPDATE SET
    title = EXCLUDED.title,
    summary = EXCLUDED.summary,
    content_md = EXCLUDED.content_md,
    order_index = EXCLUDED.order_index,
    is_published = EXCLUDED.is_published
  RETURNING id INTO v_lesson_id;

  IF NOT EXISTS (SELECT 1 FROM public.questions WHERE lesson_id = v_lesson_id AND is_lesson_check = true) THEN
    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_topic_csdl, v_lesson_id, 'mcq', 'biet', 'common',
      'Nhóm câu lệnh SQL nào dùng để **định nghĩa và thay đổi cấu trúc bảng** (`CREATE TABLE`, `ALTER TABLE`, `DROP TABLE`)?',
      '[{"key":"A","text":"DDL (Data Definition Language)"},{"key":"B","text":"DML (Data Manipulation Language)"},{"key":"C","text":"DCL (Data Control Language)"},{"key":"D","text":"HTML"}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"A"}'::jsonb, 'DDL là ngôn ngữ định nghĩa dữ liệu dùng để khai báo, sửa đổi và xóa cấu trúc các đối tượng CSDL.');

    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_topic_csdl, v_lesson_id, 'mcq', 'hieu', 'common',
      'Ưu điểm nổi bật của **hệ CSDL phân tán** so với hệ CSDL tập trung là gì?',
      '[{"key":"A","text":"Khả năng chịu lỗi cao hơn, dễ mở rộng và tăng tốc độ truy cập tại các chi nhánh địa lí khác nhau."},{"key":"B","text":"Không cần kết nối mạng giữa các máy chủ."},{"key":"C","text":"Thiết kế và đồng bộ dữ liệu đơn giản hơn nhiều so với hệ tập trung."},{"key":"D","text":"Không cần phân quyền người dùng."}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"A"}'::jsonb, 'Hệ CSDL phân tán cho phép lưu trữ gần người dùng ở nhiều địa điểm, giảm nghẽn cổ chai và tăng độ sẵn sàng khi một nút gặp sự cố.');

    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_topic_csdl, v_lesson_id, 'true_false_group', 'hieu', 'common',
      'Xét các biện pháp bảo mật và quản trị hệ CSDL quản lí điểm học sinh:',
      '[{"key":"a","text":"Phân quyền theo vai trò giúp học sinh chỉ xem được điểm của chính mình và không thể chỉnh sửa bảng điểm."},{"key":"b","text":"Sao lưu (backup) CSDL định kì giúp phục hồi dữ liệu nhanh chóng khi ổ cứng máy chủ gặp sự cố."},{"key":"c","text":"Lệnh GRANT và REVOKE thuộc nhóm ngôn ngữ kiểm soát truy cập DCL."},{"key":"d","text":"Để tiết kiệm công sức quản trị, nên cấp quyền xóa bảng cho tất cả tài khoản người dùng."}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"a":true,"b":true,"c":true,"d":false}'::jsonb, E'- **a, b, c) Đúng.**\n- **d) Sai:** Vi phạm nguyên tắc đặc quyền tối thiểu trong bảo mật CSDL.');
  END IF;

  -- 2F. Chủ đề G - Bài 1 (HOÀN THIỆN CHUYÊN SÂU + Infographic + 3 câu kiểm tra)
  INSERT INTO public.lessons (topic_id, title, slug, summary, content_md, estimated_minutes, xp_reward, order_index, is_published, is_key_lesson)
  VALUES (
    v_topic_g,
    'Bài 1. Nhóm nghề dịch vụ và nhóm nghề quản trị trong ngành Công nghệ thông tin',
    'bai-1-nhom-nghe-dich-vu-va-quan-tri-cntt',
    'Phân tích đầy đủ 4 yếu tố hướng nghiệp (công việc chính, kiến thức – kĩ năng, ngành đào tạo, nhu cầu nhân lực) cho nhóm nghề dịch vụ và nhóm nghề quản trị CNTT.',
    $MD$## 1. Mục tiêu bài học
- Trình bày được thông tin hướng nghiệp của **nhóm nghề dịch vụ** (Sửa chữa và bảo trì máy tính) và **nhóm nghề quản trị** (Quản trị mạng, Bảo mật hệ thống thông tin, Quản trị và bảo trì hệ thống).
- Phân biệt rõ công việc chính, yêu cầu kiến thức – kĩ năng, ngành học liên quan ở bậc cao đẳng/đại học và xu hướng nhu cầu nhân lực của hai nhóm nghề.

## 2. Kiến thức trọng tâm
> Bên cạnh nghề phát triển phần mềm, hạ tầng số của mọi trường học, bệnh viện, ngân hàng và doanh nghiệp đều dựa vào hai trụ cột: **Nhóm nghề Dịch vụ** (bảo trì, sửa chữa, cài đặt thiết bị đầu cuối) và **Nhóm nghề Quản trị** (quản trị mạng, an toàn thông tin, quản trị hệ thống & máy chủ).

## 3. Nội dung lý thuyết chi tiết
### 3.1. Bảng so sánh 4 yếu tố hướng nghiệp cốt lõi
| Yếu tố | Nhóm nghề Dịch vụ (Sửa chữa & bảo trì máy tính) | Nhóm nghề Quản trị (Quản trị mạng, Bảo mật HTTT, Quản trị hệ thống) |
| :--- | :--- | :--- |
| **Công việc chính** | Kiểm tra, chẩn đoán lỗi phần cứng/phần mềm; lắp ráp, thay thế linh kiện; cài đặt hệ điều hành, trình điều khiển, phần mềm diệt virus; hỗ trợ kĩ thuật trực tiếp cho người dùng. | Thiết kế, cấu hình và giám sát hệ thống mạng/máy chủ; phân quyền tài khoản, sao lưu phục hồi dữ liệu; đánh giá lỗ hổng, ngăn chặn tấn công mạng và mã độc. |
| **Kiến thức & Kĩ năng** | Am hiểu kiến trúc phần cứng máy tính, hệ điều hành, thao tác cẩn thận, kĩ năng giao tiếp và giải quyết sự cố nhanh cho khách hàng. | Kiến thức chuyên sâu về mạng máy tính, giao thức TCP/IP, hệ điều hành máy chủ, mật mã & an toàn thông tin, tư duy phân tích và tuân thủ nghiêm ngặt quy trình bảo mật. |
| **Ngành học liên quan** | Kĩ thuật sửa chữa lắp ráp máy tính, Công nghệ kĩ thuật máy tính, Tin học ứng dụng (Trung cấp, Cao đẳng, Đại học). | Mạng máy tính và truyền thông dữ liệu, An toàn thông tin, Hệ thống thông tin, Công nghệ thông tin (Đại học, Cao đẳng). |
| **Nhu cầu nhân lực** | Ổn định và phổ biến rộng khắp tại trường học, cơ quan, trung tâm bảo hành, cửa hàng máy tính. | **Tăng trưởng rất mạnh** trong bối cảnh chuyển đổi số, điện toán đám mây và gia tăng nguy cơ tấn công mạng. |

## 4. Khái niệm và thuật ngữ cần nhớ
- **Kĩ thuật viên sửa chữa, bảo trì máy tính:** Thực hiện bảo dưỡng, nâng cấp phần cứng và khắc phục sự cố phần mềm trên máy tính cá nhân/thiết bị văn phòng.
- **Quản trị mạng (Network Administrator):** Vận hành, tối ưu hiệu năng và xử lí sự cố hệ thống mạng tổ chức.
- **Chuyên gia bảo mật hệ thống thông tin:** Đảm bảo tính bí mật, toàn vẹn và sẵn sàng của dữ liệu và hạ tầng CNTT.

## 5. Ví dụ minh họa
- **Tình huống phân biệt nghề:**
  - Máy tính phòng kế toán không lên màn hình hoặc cần thay ổ SSD, cài lại Windows → công việc của **Kĩ thuật viên sửa chữa và bảo trì máy tính (Nhóm dịch vụ)**.
  - Thiết lập tường lửa (Firewall), phân chia VLAN mạng nội bộ, kiểm tra lỗ hổng bảo mật cho máy chủ cơ sở dữ liệu toàn công ty → công việc của **Quản trị mạng & Bảo mật hệ thống thông tin (Nhóm quản trị)**.

## 6. Hình ảnh và sơ đồ trực quan
![Infographic Hai trụ cột nghề nghiệp CNTT: Nhóm nghề Dịch vụ và Nhóm nghề Quản trị](/infographics/infographic-it-careers.jpg)

## 7. Tình huống thực tế
Khi một học sinh lớp 12 yêu thích thực hành phần cứng, lắp ráp PC và hỗ trợ bạn bè cài đặt phần mềm, em có thể tìm hiểu nhóm nghề dịch vụ/kĩ thuật máy tính. Ngược lại, nếu em thích tìm hiểu giao thức mạng, Linux, phòng chống tấn công mạng thì ngành **An toàn thông tin** hoặc **Mạng máy tính và truyền thông dữ liệu** là lựa chọn rất phù hợp.

## 8. Lỗi học sinh thường gặp
- **Nhầm nhóm nghề quản trị chỉ làm công việc hành chính giấy tờ:** Sai — đây là nhóm nghề **kĩ thuật chuyên sâu** về hạ tầng mạng, máy chủ và an ninh mạng.
- **Cho rằng học ngành CNTT bắt buộc chỉ có làm lập trình viên viết app:** Thực tế hệ sinh thái CNTT rất rộng (dịch vụ kĩ thuật, quản trị mạng, bảo mật, khoa học dữ liệu, thiết kế đồ họa/web...).

## 9. Nội dung cần ghi nhớ
1. Nhóm **dịch vụ**: gắn với phần cứng, cài đặt phần mềm, sửa chữa và hỗ trợ người dùng.
2. Nhóm **quản trị**: gắn với hạ tầng mạng, máy chủ, hệ thống thông tin và an toàn bảo mật dữ liệu.
3. Chủ động tra cứu thông tin tuyển sinh, chương trình đào tạo và nhu cầu tuyển dụng từ các nguồn chính thống.

## 10. Hướng dẫn tự kiểm tra
Hoàn thành 3 câu hỏi tự kiểm tra bên dưới để ghi nhận hoàn thành Chủ đề G.$MD$,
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
      v_topic_g, v_lesson_id, 'mcq', 'biet', 'common',
      'Công việc nào sau đây thuộc **nhóm nghề dịch vụ** (sửa chữa và bảo trì máy tính)?',
      '[{"key":"A","text":"Kiểm tra lỗi phần cứng, nâng cấp RAM/SSD và cài đặt hệ điều hành cho máy tính người dùng."},{"key":"B","text":"Thiết kế thuật toán học sâu nhận diện tế bào ung thư."},{"key":"C","text":"Xây dựng tường lửa và đánh giá lỗ hổng bảo mật cho trung tâm dữ liệu quốc gia."},{"key":"D","text":"Lập trình hệ điều hành di động mới."}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"A"}'::jsonb, 'Sửa chữa, nâng cấp phần cứng, cài đặt hệ điều hành và hỗ trợ thiết bị đầu cuối là nhiệm vụ đặc trưng của nhóm nghề dịch vụ.');

    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_topic_g, v_lesson_id, 'mcq', 'hieu', 'common',
      'Ngành đào tạo đại học nào phù hợp nhất cho học sinh định hướng làm chuyên viên **Bảo mật hệ thống thông tin**?',
      '[{"key":"A","text":"An toàn thông tin / Mạng máy tính và truyền thông dữ liệu"},{"key":"B","text":"Thiết kế thời trang"},{"key":"C","text":"Kĩ thuật xây dựng dân dụng"},{"key":"D","text":"Quản trị khách sạn"}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"A"}'::jsonb, 'Ngành An toàn thông tin và Mạng máy tính – truyền thông dữ liệu trang bị kiến thức chuyên sâu về bảo vệ hệ thống thông tin.');

    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_topic_g, v_lesson_id, 'true_false_group', 'hieu', 'common',
      'Xét các nhận định về hướng nghiệp nhóm nghề Dịch vụ và Quản trị trong ngành CNTT:',
      '[{"key":"a","text":"Quản trị mạng chịu trách nhiệm duy trì hạ tầng mạng hoạt động ổn định, phân quyền và khắc phục sự cố kết nối."},{"key":"b","text":"Chuyển đổi số làm gia tăng mạnh nhu cầu nhân lực về bảo mật và quản trị hệ thống thông tin."},{"key":"c","text":"Kĩ thuật viên sửa chữa máy tính chỉ cần hiểu phần cứng, không cần biết gì về hệ điều hành hay giao tiếp khách hàng."},{"key":"d","text":"Học sinh có thể tra cứu chương trình đào tạo và tin tuyển dụng uy tín để tìm hiểu yêu cầu thực tế của nghề."}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"a":true,"b":true,"c":false,"d":true}'::jsonb, E'- **a, b, d) Đúng.**\n- **c) Sai:** Kĩ thuật viên bảo trì cần hiểu cả phần cứng, hệ điều hành/phần mềm và kĩ năng giao tiếp hỗ trợ người dùng.');
  END IF;

  -- 2G. Chủ đề ICT-2 - Bài 1 (HOÀN THIỆN CHUYÊN SÂU + Infographic + 3 câu kiểm tra)
  INSERT INTO public.lessons (topic_id, title, slug, summary, content_md, estimated_minutes, xp_reward, order_index, is_published, is_key_lesson)
  VALUES (
    v_topic_ict2,
    'Bài 1 (ICT). Thực hành xây dựng trang web bằng phần mềm tạo web và sản phẩm số',
    'bai-1-ict-phan-mem-tao-trang-web',
    'Nội dung chuyên sâu định hướng ICT: quy trình tạo website tĩnh đa trang (Menu, Content, Form, Footer), xuất bản trang web và nguyên tắc biên tập ảnh/video minh họa.',
    $MD$## 1. Mục tiêu bài học *(Định hướng Tin học ứng dụng – ICT)*
- Nắm vững quy trình thiết kế và xuất bản một trang web tĩnh hoàn chỉnh bằng phần mềm tạo trang web (như **Mobirise**, **Google Sites**).
- Tổ chức hợp lí các thành phần cốt lõi của trang web: **Phần đầu trang (Header)**, **Thanh điều hướng (Menu)**, **Nội dung chính (Content)**, **Biểu mẫu (Form)** và **Chân trang (Footer)**.
- Vận dụng nguyên tắc biên tập hình ảnh, video (cắt, chỉnh kích thước, ghép phụ đề, hiệu ứng chuyển cảnh) để đưa sản phẩm số chất lượng lên trang web.

## 2. Kiến thức trọng tâm
> Phần mềm tạo trang web cho phép xây dựng website chuyên nghiệp bằng thao tác **chọn mẫu (template) và kéo-thả các khối nội dung (block)** mà không cần viết toàn bộ mã HTML/CSS thủ công, nhưng vẫn đòi hỏi thiết kế **cây cấu trúc trang (sitemap)** và **liên kết điều hướng** mạch lạc.

## 3. Nội dung lý thuyết chi tiết
### 3.1. Quy trình 5 bước tạo trang web bằng phần mềm tạo web
1. **Bước 1 — Định hình ý tưởng & cấu trúc:** Xác định mục tiêu, đối tượng người xem, lập sơ đồ các trang con (*Trang chủ*, *Giới thiệu*, *Bài viết/Hoạt động*, *Liên hệ*).
2. **Bước 2 — Chuẩn bị tư liệu số:** Biên soạn văn bản, tối ưu kích thước ảnh (JPG/PNG/WebP), biên tập video ngắn có phụ đề rõ ràng.
3. **Bước 3 — Thiết kế bố cục & thanh điều hướng:** Tạo **Header** chứa logo, thanh **Menu** liên kết chính xác tới từng trang con hoặc từng mục trên trang.
4. **Bước 4 — Đưa nội dung & biểu mẫu:** Thêm khối bài viết, thư viện ảnh, nhúng video và tạo **Form** liên hệ/góp ý (họ tên, email/lớp, nội dung).
5. **Bước 5 — Xem trước & Xuất bản (Publish):** Kiểm thử hiển thị trên cả **màn hình máy tính và điện thoại (responsive)** rồi xuất bản thành tệp tĩnh (`index.html` + thư mục `assets`) hoặc đăng trực tuyến.

### 3.2. Phân biệt vai trò các khối thành phần trên trang web
| Thành phần | Vị trí | Nội dung chuẩn |
| :--- | :--- | :--- |
| **Header & Menu** | Trên cùng (cố định hoặc đầu trang) | Logo trường/CLB, các nút chuyển trang (`Trang chủ`, `Tin tức`, `Liên hệ`). |
| **Hero / Banner** | Ngay dưới Header | Ảnh chủ đạo nổi bật, tiêu đề lớn và nút kêu gọi hành động (CTA). |
| **Content** | Phần giữa trang | Khối bài viết, thẻ ảnh đại diện, video giới thiệu, biểu mẫu đăng kí. |
| **Footer** | Dưới cùng mọi trang | Bản quyền, địa chỉ trường, liên kết nhanh và thông tin liên hệ. |

## 4. Khái niệm và thuật ngữ cần nhớ
- **Trang web tĩnh (Static Website):** Website có nội dung cố định được xuất ra dưới dạng HTML/CSS/ảnh, tải rất nhanh và dễ xuất bản.
- **Thanh điều hướng (Navigation Bar / Menu):** Tập hợp siêu liên kết giúp người dùng di chuyển giữa các trang mà không bị lạc hướng.
- **Responsive Design:** Khả năng tự co giãn bố cục đẹp mắt trên cả màn hình máy tính, máy tính bảng và điện thoại.

## 5. Ví dụ minh họa
**Dự án lớp 12:** Tạo website *Kỉ yếu Lớp 12A1 — Trường THPT Trần Phú* bằng phần mềm tạo web:
- **Trang `index.html` (Trang chủ):** Banner ảnh tập thể lớp + Menu nối tới 3 trang con (`thanh-vien.html`, `hoat-dong.html`, `luu-but.html`).
- **Trang `hoat-dong.html`:** Chèn thư viện ảnh đã cắt tỉ lệ đồng đều (16:9) và đoạn phim kỉ niệm có phụ đề tiếng Việt.
- **Trang `luu-but.html`:** Chèn khối **Form** gồm ô nhập Tên, Lớp và Lời chúc.

## 6. Hình ảnh và sơ đồ trực quan
![Infographic Bố cục trang web chuẩn gồm Header, Nav, Main Content và Footer](/infographics/infographic-html-dom.jpg)

## 7. Tình huống thực tế
Khi xuất bản website tạo bằng Mobirise ra thư mục máy tính rồi chỉ gửi riêng tệp `index.html` cho giáo viên chấm bài (quên gửi thư mục `assets` đi kèm), trang web mở lên sẽ **mất toàn bộ hình ảnh và định dạng CSS**. Cách đúng là nén toàn bộ thư mục dự án xuất bản hoặc đưa lên nền tảng lưu trữ tĩnh.

## 8. Lỗi học sinh thường gặp
- **Liên kết chết (Broken link):** Đổi tên trang con nhưng không cập nhật lại liên kết trên thanh Menu.
- **Chèn ảnh gốc dung lượng quá lớn (5–10MB/ảnh):** Làm trang web mở trên điện thoại tải rất chậm.
- **Quên đặt tên trang chủ là `index.html`:** Làm máy chủ web không tự nhận diện được trang mở đầu.

## 9. Nội dung cần ghi nhớ
1. Bố cục website chuẩn gồm: **Header/Menu → Banner → Content (Bài viết, Ảnh, Form) → Footer**.
2. Luôn kiểm tra hiển thị trên cả **Desktop và Mobile** trước khi xuất bản.
3. Khi chia sẻ gói web tĩnh đã xuất bản, phải giữ đầy đủ tệp `index.html` và thư mục tài nguyên (`assets`).

## 10. Hướng dẫn tự kiểm tra
Hoàn thành 3 câu hỏi tự kiểm tra bên dưới để hoàn thành bài học nhánh ICT.$MD$,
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
      v_topic_ict2, v_lesson_id, 'mcq', 'biet', 'ict',
      'Thành phần nào của trang web chứa các liên kết chính giúp người dùng chuyển qua lại giữa các trang con?',
      '[{"key":"A","text":"Thanh điều hướng (Menu / Navigation)"},{"key":"B","text":"Chân trang (Footer) chỉ chứa bản quyền"},{"key":"C","text":"Biểu mẫu nhập phản hồi (Form)"},{"key":"D","text":"Ảnh đại diện bài viết"}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"A"}'::jsonb, 'Thanh điều hướng (Menu/Navigation) thường đặt ở phần đầu trang giúp người truy cập di chuyển nhanh tới các trang con.');

    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_topic_ict2, v_lesson_id, 'mcq', 'hieu', 'ict',
      'Sau khi xuất bản một website tĩnh ra thư mục máy tính, học sinh chỉ gửi duy nhất tệp `index.html` (không gửi thư mục `assets`) cho giáo viên. Điều gì sẽ xảy ra khi mở tệp đó?',
      '[{"key":"A","text":"Trang web bị mất hình ảnh và mất định dạng giao diện CSS."},{"key":"B","text":"Trang web tự động tải lại ảnh từ máy học sinh qua Bluetooth."},{"key":"C","text":"Trang web hiển thị đầy đủ hình ảnh như bình thường."},{"key":"D","text":"Tệp index.html sẽ tự chuyển thành tệp video."}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"A"}'::jsonb, 'Tệp `index.html` tham chiếu tương đối tới hình ảnh và CSS nằm trong thư mục `assets`; thiếu thư mục này trang sẽ mất ảnh và định dạng.');

    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_topic_ict2, v_lesson_id, 'true_false_group', 'hieu', 'ict',
      'Xét quy trình thiết kế website CLB Tin học bằng phần mềm tạo trang web (như Mobirise / Google Sites):',
      '[{"key":"a","text":"Nên xây dựng sơ đồ các trang con và chuẩn bị trước ảnh, văn bản trước khi kéo-thả thiết kế."},{"key":"b","text":"Cần kiểm tra chế độ xem trước trên cả màn hình máy tính và điện thoại trước khi xuất bản."},{"key":"c","text":"Phần mềm tạo trang web bắt buộc người dùng phải tự viết toàn bộ mã nguồn CSS bằng tay mới tạo được giao diện."},{"key":"d","text":"Có thể chèn khối biểu mẫu (Form) để thu thập đăng kí tham gia câu lạc bộ từ học sinh."}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"a":true,"b":true,"c":false,"d":true}'::jsonb, E'- **a, b, d) Đúng.**\n- **c) Sai:** Điểm mạnh của phần mềm tạo trang web là cung cấp sẵn các khối mẫu kéo-thả, không yêu cầu tự viết toàn bộ CSS thủ công.');
  END IF;

  -- 2H. Chủ đề CS-1 - Bài 1 (HOÀN THIỆN CHUYÊN SÂU + Infographic ML/DS + 3 câu kiểm tra)
  INSERT INTO public.lessons (topic_id, title, slug, summary, content_md, estimated_minutes, xp_reward, order_index, is_published, is_key_lesson)
  VALUES (
    v_topic_cs1,
    'Bài 1 (CS). Học máy (Machine Learning), Khoa học dữ liệu và Kĩ thuật mô phỏng',
    'bai-1-cs-hoc-may-va-khoa-hoc-du-lieu',
    'Nội dung chuyên sâu định hướng CS: quan hệ AI – ML – DL, quy trình 4 bước huấn luyện mô hình học máy, học có giám sát vs không giám sát, Khoa học dữ liệu và phần mềm mô phỏng.',
    $MD$## 1. Mục tiêu bài học *(Định hướng Khoa học máy tính – CS)*
- Giải thích được khái niệm **Học máy (Machine Learning)** và mối quan hệ bao hàm giữa **Trí tuệ nhân tạo (AI) ⊃ Học máy (ML) ⊃ Học sâu (DL)**.
- Phân biệt rõ **Học có giám sát (Supervised Learning)** và **Học không giám sát (Unsupervised Learning)** qua các bài toán điển hình.
- Trình bày được mục tiêu, vai trò của máy tính trong **Khoa học dữ liệu (Data Science)** và lợi ích của **phần mềm mô phỏng**.

## 2. Kiến thức trọng tâm
> **Học máy** là nhánh cốt lõi của AI cho phép máy tính tự học quy luật từ dữ liệu mà không cần lập trình cứng từng luật. **Học có giám sát** học từ dữ liệu **đã gán nhãn** (phân loại, hồi quy); **Học không giám sát** khám phá cấu trúc ẩn từ dữ liệu **chưa gán nhãn** (phân cụm).

## 3. Nội dung lý thuyết chi tiết
### 3.1. Quy trình 4 bước "học" của mô hình Học máy
1. **Thu thập & chuẩn bị dữ liệu:** Tập hợp mẫu dữ liệu đầy đủ, làm sạch nhiễu và chia thành tập huấn luyện (training) + tập kiểm thử (testing).
2. **Trích xuất đặc trưng (Feature Extraction):** Lựa chọn các thuộc tính đại diện quan trọng làm đầu vào cho mô hình (ví dụ: từ khóa, người gửi, liên kết trong bài toán lọc thư rác).
3. **Huấn luyện mô hình:** Dùng thuật toán để mô hình học quy luật từ dữ liệu đầu vào phục vụ dự báo, phân loại hoặc phân cụm.
4. **Triển khai & đánh giá điều chỉnh:** Kiểm thử độ chính xác trên dữ liệu mới; tinh chỉnh tham số hoặc bổ sung dữ liệu nếu mô hình còn sai lệch.

### 3.2. So sánh Học có giám sát và Học không giám sát
| Tiêu chí | Học có giám sát (Supervised Learning) | Học không giám sát (Unsupervised Learning) |
| :--- | :--- | :--- |
| **Dữ liệu đầu vào** | Dữ liệu **đã được gán nhãn** (có đáp án mẫu). | Dữ liệu **chưa gán nhãn** (chưa biết trước nhóm/đáp án). |
| **Mục tiêu** | Dự đoán giá trị hoặc gán nhãn cho dữ liệu mới. | Khám phá cấu trúc ẩn, nhóm các đối tượng tương đồng. |
| **Bài toán tiêu biểu** | Lọc thư rác (Spam/Không Spam), chẩn đoán bệnh từ ảnh X-quang, dự báo doanh số/giá nhà. | Phân cụm khách hàng theo hành vi mua sắm, phát hiện giao dịch bất thường. |

### 3.3. Khoa học dữ liệu & Phần mềm mô phỏng
- **Khoa học dữ liệu (Data Science):** Kết hợp **Toán – Thống kê**, **Tin học (thuật toán, xử lí dữ liệu lớn)** và **tri thức chuyên ngành** để rút trích thông tin, tri thức hữu ích hỗ trợ ra quyết định. Máy tính và thuật toán hiệu quả giúp xử lí hàng triệu bản ghi trong thời gian ngắn — điều con người không thể tính thủ công.
- **Kĩ thuật & phần mềm mô phỏng:** Mô hình hóa hiện tượng tự nhiên/kĩ thuật trên máy tính (vd: PhET mô phỏng thí nghiệm Vật lí/Hóa học, mô phỏng giao thông, khí hậu, bay huấn luyện phi công) giúp **giảm chi phí, tránh nguy hiểm và lặp lại thí nghiệm linh hoạt**.

## 4. Khái niệm và thuật ngữ cần nhớ
- **Học máy (ML):** Tập con của AI, tập trung vào thuật toán học từ dữ liệu.
- **Học sâu (DL):** Tập con của ML, sử dụng mạng nơ-ron nhiều tầng để xử lí ảnh, giọng nói, ngôn ngữ phức tạp.
- **Phân loại (Classification) & Hồi quy (Regression):** Hai dạng chính của Học có giám sát.
- **Phân cụm (Clustering):** Dạng tiêu biểu của Học không giám sát.

## 5. Ví dụ minh họa
- **Lọc thư rác (Email Spam Filtering):** Hệ thống được huấn luyện trên hàng trăm nghìn email đã gắn nhãn `Spam` hoặc `Bình thường` (Học có giám sát). Dựa trên tần suất từ khóa và thông tin người gửi, mô hình tự động phân loại email mới đến.
- **Mô phỏng thí nghiệm mạch điện (PhET):** Học sinh thay đổi điện trở, hiệu điện thế và quan sát cường độ dòng điện tức thì mà không lo chập cháy thiết bị thật.

## 6. Hình ảnh và sơ đồ trực quan
![Infographic Mối quan hệ AI – Học máy – Học sâu, phân biệt Học có giám sát / Không giám sát và quy trình Khoa học dữ liệu](/infographics/infographic-ml-datascience.jpg)

## 7. Tình huống thực tế
Một chuỗi siêu thị phân tích hàng triệu hóa đơn bán hàng bằng Khoa học dữ liệu để phát hiện các mặt hàng thường được mua cùng nhau, từ đó sắp xếp kệ hàng hợp lí và tối ưu lượng hàng tồn kho.

## 8. Lỗi học sinh thường gặp
- **Nhầm Học máy bao trùm Trí tuệ nhân tạo:** Thực tế **AI rộng hơn ML**, và **ML rộng hơn DL** (`AI ⊃ ML ⊃ DL`).
- **Nhầm Phân loại với Phân cụm:** Phân loại biết trước nhãn (có giám sát); Phân cụm chưa có nhãn (không giám sát).

## 9. Nội dung cần ghi nhớ
1. Quan hệ bao hàm: **Trí tuệ nhân tạo (AI) ⊃ Học máy (ML) ⊃ Học sâu (DL)**.
2. **Có giám sát** = dữ liệu có nhãn (phân loại, hồi quy); **Không giám sát** = dữ liệu không nhãn (phân cụm).
3. **Phần mềm mô phỏng** giúp thử nghiệm an toàn, tiết kiệm chi phí và trực quan hóa hiện tượng khó quan sát trực tiếp.

## 10. Hướng dẫn tự kiểm tra
Hoàn thành 3 câu hỏi tự kiểm tra bên dưới để hoàn thành bài học nhánh CS.$MD$,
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
      v_topic_cs1, v_lesson_id, 'mcq', 'biet', 'cs',
      'Mối quan hệ bao hàm nào sau đây là **chính xác** giữa Trí tuệ nhân tạo (AI), Học máy (ML) và Học sâu (DL)?',
      '[{"key":"A","text":"Học sâu (DL) là một nhánh của Học máy (ML), và Học máy là một lĩnh vực thuộc Trí tuệ nhân tạo (AI)."},{"key":"B","text":"Trí tuệ nhân tạo (AI) là một nhánh nhỏ nằm bên trong Học sâu (DL)."},{"key":"C","text":"Học máy và Trí tuệ nhân tạo là hai lĩnh vực hoàn toàn tách biệt, không giao nhau."},{"key":"D","text":"Học sâu (DL) bao trùm cả Học máy và Khoa học dữ liệu."}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"A"}'::jsonb, 'Ta có quan hệ bao hàm chuẩn: `AI ⊃ Machine Learning (ML) ⊃ Deep Learning (DL)`.');

    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_topic_cs1, v_lesson_id, 'mcq', 'hieu', 'cs',
      'Bài toán nhóm 10.000 khách hàng thành các nhóm có hành vi mua sắm tương đồng **mà chưa có nhãn nhóm định sẵn** thuộc phương pháp nào?',
      '[{"key":"A","text":"Học không giám sát (Unsupervised Learning)"},{"key":"B","text":"Học có giám sát (Supervised Learning)"},{"key":"C","text":"Tìm kiếm nhị phân"},{"key":"D","text":"Lập trình tuyến tính tĩnh"}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"A"}'::jsonb, 'Dữ liệu chưa có nhãn đầu ra và mục tiêu là tìm các cụm tương đồng (clustering) thuộc Học không giám sát.');

    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_topic_cs1, v_lesson_id, 'true_false_group', 'hieu', 'cs',
      'Xét các phát biểu về Học máy, Khoa học dữ liệu và Kĩ thuật mô phỏng:',
      '[{"key":"a","text":"Hệ thống lọc thư rác huấn luyện trên tập email đã đánh dấu Spam/Không Spam là ứng dụng của Học có giám sát."},{"key":"b","text":"Khoa học dữ liệu kết hợp kiến thức Toán – Thống kê, Tin học và tri thức lĩnh vực chuyên ngành để khai phá tri thức từ dữ liệu."},{"key":"c","text":"Phần mềm mô phỏng giúp thực hiện các thí nghiệm nguy hiểm hoặc tốn kém một cách an toàn và lặp lại nhiều lần."},{"key":"d","text":"Trong Học không giám sát, toàn bộ dữ liệu huấn luyện bắt buộc phải được con người gán nhãn đáp án trước."}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"a":true,"b":true,"c":true,"d":false}'::jsonb, E'- **a, b, c) Đúng.**\n- **d) Sai:** Học không giám sát làm việc trên dữ liệu **không có nhãn**.');
  END IF;

  -- 2I. Chủ đề CS-2 - Bài 2 (MỚI): Thiết kế mô-đun, Làm mịn dần, Mảng 2 chiều, Danh sách liên kết & Kiểm thử
  INSERT INTO public.lessons (topic_id, title, slug, summary, content_md, estimated_minutes, xp_reward, order_index, is_published, is_key_lesson)
  VALUES (
    v_topic_cs2,
    'Bài 2 (CS). Thiết kế mô-đun, Mảng 2 chiều, Danh sách liên kết và Kiểm thử',
    'bai-2-cs-thiet-ke-mo-dun-mang-2-chieu-kiem-thu',
    'Nội dung chuyên sâu nhánh CS: phương pháp làm mịn dần, thiết kế mô-đun tái sử dụng thư viện, mảng 1–2 chiều, khái niệm danh sách liên kết và bản chất của kiểm thử chương trình.',
    $MD$## 1. Mục tiêu bài học *(Định hướng Khoa học máy tính – CS)*
- Giải thích và vận dụng được phương pháp **làm mịn dần (Stepwise Refinement)** và **thiết kế mô-đun (Modular Design)** trong lập trình.
- Biết biểu diễn và thao tác dữ liệu với **mảng một chiều, mảng hai chiều (ma trận)** và hiểu nguyên lí tổ chức của **danh sách liên kết (Linked List)**.
- Hiểu rõ vai trò và giới hạn của **kiểm thử chương trình (Testing)**: giúp phát hiện lỗi, tăng độ tin cậy nhưng **không chứng minh được tuyệt đối** tính đúng của chương trình.

## 2. Kiến thức trọng tâm
> **Thiết kế mô-đun** chia bài toán lớn thành các hàm/thư viện nhỏ độc lập giúp: **nhiều người lập trình đồng thời, dễ bảo trì, dễ kiểm thử và tái sử dụng mã nguồn**. **Kiểm thử** chỉ có thể chỉ ra sự tồn tại của lỗi, **không chứng minh được chương trình hoàn toàn không còn lỗi**.

## 3. Nội dung lý thuyết chi tiết
### 3.1. So sánh Mảng và Danh sách liên kết
| Tiêu chí | Mảng (Array / List 1–2 chiều) | Danh sách liên kết (Linked List) |
| :--- | :--- | :--- |
| **Cách lưu trữ** | Các phần tử lưu liên tiếp nhau theo chỉ số. | Gồm các nút (**Node**), mỗi nút chứa **dữ liệu** và **liên kết (con trỏ)** tới nút kế tiếp. |
| **Truy cập phần tử thứ `i`** | Rất nhanh `O(1)` qua chỉ số `a[i]` (hoặc `a[i][j]` với mảng 2 chiều). | Phải duyệt tuần tự từ nút đầu (`Head`) → `O(n)`. |
| **Chèn / Xóa ở đầu hoặc giữa** | Phải dịch chuyển các phần tử phía sau → `O(n)`. | Chỉ cần đổi lại liên kết (con trỏ) khi đã có vị trí nút → `O(1)`. |

### 3.2. Phương pháp làm mịn dần & Thiết kế mô-đun
- **Làm mịn dần (từ trên xuống – Top-down):** Bắt đầu từ mô tả tổng quát bài toán lớn → tách dần thành các bài toán con nhỏ hơn → chi tiết hóa từng bước cho đến khi viết được thành các lệnh cụ thể.
- **Tạo thư viện (Module) trong Python:** Lưu các hàm dùng chung trong tệp `tien_ich.py`, sau đó các chương trình khác chỉ cần gọi `import tien_ich`.

## 4. Khái niệm và thuật ngữ cần nhớ
- **Mảng hai chiều (2D Array):** Cấu trúc dạng bảng gồm hàng `i` và cột `j`, truy cập qua `a[i][j]`.
- **Nút (Node):** Phần tử cơ bản của danh sách liên kết gồm 2 phần: `data` (giá trị) và `next` (tham chiếu nút tiếp theo).
- **Ca kiểm thử (Test case):** Bộ dữ liệu đầu vào kèm kết quả đầu ra mong đợi dùng để kiểm tra chương trình (gồm trường hợp thường và trường hợp biên).

## 5. Ví dụ minh họa (kèm mã nguồn Python mảng 2 chiều & thiết kế mô-đun)
```python
# Thiết kế mô-đun: Tách hàm tính điểm trung bình từng học sinh trên mảng 2 chiều
def tinh_diem_tb_hang(bang_diem, hang):
    tong = 0
    so_mon = len(bang_diem[hang])
    for j in range(so_mon):
        tong += bang_diem[hang][j]
    return round(tong / so_mon, 2)

def tim_diem_cao_nhat(bang_diem):
    lon_nhat = bang_diem[0][0]
    for hang in bang_diem:
        for diem in hang:
            if diem > lon_nhat:
                lon_nhat = diem
    return lon_nhat

# Mảng 2 chiều: 3 học sinh x 3 môn (Toán, Văn, Tin)
diem_lop = [
    [8.0, 7.5, 9.5],
    [9.0, 8.5, 10.0],
    [7.0, 8.0, 8.5]
]

print("Điểm TB học sinh 0:", tinh_diem_tb_hang(diem_lop, 0))   # 8.33
print("Điểm cao nhất bảng:", tim_diem_cao_nhat(diem_lop))     # 10.0
```
**Giải thích chi tiết:**
- `diem_lop[1][2]` truy cập hàng chỉ số `1` (học sinh thứ hai), cột chỉ số `2` (môn Tin) → giá trị **`10.0`**.
- Việc tách thành 2 hàm độc lập `tinh_diem_tb_hang` và `tim_diem_cao_nhat` giúp kiểm thử từng hàm riêng biệt và dễ mở rộng thêm thống kê mới.

## 6. Hình ảnh và sơ đồ trực quan
![Infographic Cấu trúc dữ liệu, vòng lặp và thiết kế hàm mô-đun trong Python](/infographics/infographic-python-basics.jpg)

## 7. Tình huống thực tế
Khi kiểm thử hàm tìm giá trị lớn nhất của một dãy số, nếu chỉ thử dãy số dương `[1, 5, 3]` mà quên thử **trường hợp biên** (dãy toàn số âm `[-5, -2, -9]`), lỗi khởi tạo sai `max_val = 0` sẽ bị lọt qua! Vì vậy cần thiết kế test case phủ cả dữ liệu biên.

## 8. Lỗi học sinh thường gặp
- **Nhầm hàng và cột trong mảng 2 chiều:** `a[i][j]` luôn là **hàng `i`, cột `j`**.
- **Tin rằng vượt qua vài test case nghĩa là chương trình 100% đúng:** Kiểm thử chỉ giúp phát hiện lỗi và nâng cao độ tin cậy, không thay thế chứng minh toán học tính đúng của thuật toán.

## 9. Nội dung cần ghi nhớ
1. Thiết kế mô-đun & làm mịn dần giúp làm việc nhóm song song, dễ bảo trì và tái sử dụng thư viện.
2. Mảng truy cập chỉ số `O(1)`; danh sách liên kết linh hoạt khi chèn/xóa nút nhờ con trỏ `next`.
3. Kiểm thử phát hiện lỗi và tăng độ tin cậy, nhưng **chưa chứng minh được tính đúng tuyệt đối** của chương trình.

## 10. Hướng dẫn tự kiểm tra
Hoàn thành 2 câu hỏi tự kiểm tra bên dưới để hoàn thành bài học nhánh CS.$MD$,
    25, 35, 2, true, false
  )
  ON CONFLICT (slug) DO UPDATE SET
    title = EXCLUDED.title,
    summary = EXCLUDED.summary,
    content_md = EXCLUDED.content_md,
    order_index = EXCLUDED.order_index,
    is_published = EXCLUDED.is_published
  RETURNING id INTO v_lesson_id;

  IF NOT EXISTS (SELECT 1 FROM public.questions WHERE lesson_id = v_lesson_id AND is_lesson_check = true) THEN
    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_topic_cs2, v_lesson_id, 'mcq', 'biet', 'cs',
      'Phát biểu nào sau đây **đúng** về vai trò của **kiểm thử chương trình (Testing)**?',
      '[{"key":"A","text":"Giúp phát hiện lỗi và làm tăng độ tin cậy của chương trình nhưng chưa chứng minh được tính đúng tuyệt đối của chương trình."},{"key":"B","text":"Chứng minh tuyệt đối chương trình không bao giờ xảy ra lỗi với mọi bộ dữ liệu."},{"key":"C","text":"Chỉ cần chạy thử đúng 1 bộ dữ liệu duy nhất là đủ."},{"key":"D","text":"Thay thế hoàn toàn bước thiết kế thuật toán."}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"A"}'::jsonb, 'Theo Chương trình GDPT 2018 (11F CS), kiểm thử giúp phát hiện lỗi và tăng độ tin cậy nhưng không chứng minh được tính đúng hoàn toàn của chương trình.');

    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_topic_cs2, v_lesson_id, 'true_false_group', 'hieu', 'cs',
      E'Cho mảng hai chiều Python:\n```python\na = [\n    [1, 4, 7],\n    [2, 5, 8]\n]\n```\nXét các phát biểu sau:',
      '[{"key":"a","text":"Mảng a có 2 hàng và 3 cột."},{"key":"b","text":"Giá trị của a[1][2] là 8."},{"key":"c","text":"Chia chương trình thành các mô-đun độc lập giúp nhiều lập trình viên làm việc đồng thời và dễ bảo trì."},{"key":"d","text":"Trong danh sách liên kết, ta có thể truy cập trực tiếp phần tử ở vị trí bất kì trong O(1) mà không cần duyệt từ đầu."}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"a":true,"b":true,"c":true,"d":false}'::jsonb, E'- **a, b, c) Đúng:** `a[1]` là hàng thứ hai `[2, 5, 8]`, phần tử chỉ số `2` là `8`.\n- **d) Sai:** Danh sách liên kết phải duyệt tuần tự từ nút đầu `O(n)` để đến phần tử vị trí `i`.');
  END IF;
END $$;
