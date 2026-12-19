-- ============================================================================
-- BƯỚC 1/2: CẬP NHẬT 11 CHỦ ĐỀ THEO LỚP + 31 BÀI LÝ THUYẾT TRỰC QUAN (SƠ ĐỒ, VÍ DỤ & INFOGRAPHIC)
-- Dán toàn bộ tệp này vào Supabase SQL Editor và bấm Run (chạy lại an toàn).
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


-- ============================================================================
-- 0012_visual_31_lessons_curriculum.sql
-- Tổ chức trọn bộ 31 bài học lý thuyết trực quan (2–6 bài/chủ đề trên đủ 11 chủ đề
-- phân theo lớp 12 / 11 / 10): trình bày dạng sơ đồ, bảng đối chiếu, khối kiến thức
-- ngắn gọn dễ học, mã nguồn mẫu, bẫy đề thi và 10 Infographic + câu hỏi tự kiểm tra.
-- Chạy lại nhiều lần hoàn toàn an toàn (idempotent).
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
  v_lesson_id uuid;
  v_q_id      uuid;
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

  -- [12-A] Bài 1. Khái niệm, 5 đặc trưng cốt lõi và phân loại Trí tuệ nhân tạo (AI)
  INSERT INTO public.lessons (topic_id, title, slug, summary, content_md, estimated_minutes, xp_reward, order_index, is_published, is_key_lesson)
  VALUES (
    v_12a,
    'Bài 1. Khái niệm, 5 đặc trưng cốt lõi và phân loại Trí tuệ nhân tạo (AI)',
    'bai-1-gioi-thieu-tri-tue-nhan-tao-ai',
    'Sơ đồ 5 năng lực cốt lõi của AI, mốc lịch sử Turing 1950 – Dartmouth 1956 và bảng so sánh AI hẹp (ANI) với AI tổng quát (AGI).',
    $MD$## 🎯 Mục tiêu bài học
- Nắm gọn khái niệm **Trí tuệ nhân tạo (AI)** và 2 mốc lịch sử: **Turing (1950)** – **Dartmouth (1956)**.
- Thuộc lòng **5 đặc trưng cốt lõi** của một hệ thống AI.
- Phân biệt rõ **AI hẹp (ANI)** và **AI tổng quát (AGI)**.

## 🗺️ Sơ đồ tổng quan AI
![Infographic Trí tuệ nhân tạo: 5 đặc trưng cốt lõi và so sánh AI hẹp với AI tổng quát](/infographics/infographic-ai.jpg)

```text
            ┌────────────────────────────────────────┐
            │        TRÍ TUỆ NHÂN TẠO (AI)           │
            │  Máy tính thực hiện tác vụ trí tuệ     │
            └───────────────────┬────────────────────┘
                                │
        ┌───────────────────────┼───────────────────────┐
        ▼                       ▼                       ▼
  [5 ĐẶC TRƯNG]          [PHÂN LOẠI AI]          [MỐC LỊCH SỬ]
  1. Học (Learn)         • AI hẹp (ANI):         • 1950: Phép thử
  2. Suy luận              1 nhiệm vụ cụ thể       Alan Turing
  3. Nhận thức             (hiện nay đang dùng)  • 1956: Hội thảo
  4. Hiểu ngôn ngữ       • AI tổng quát (AGI):     Dartmouth (John
  5. Giải quyết vấn đề     đa nhiệm như người      McCarthy đặt tên)
                           (mục tiêu tương lai)
```

## 📊 Bảng so sánh: AI hẹp (ANI) vs AI tổng quát (AGI)
| Tiêu chí | AI hẹp / AI yếu (ANI) | AI tổng quát / AI mạnh (AGI) |
| :--- | :--- | :--- |
| **Phạm vi** | Giỏi **1 nhiệm vụ cụ thể** (nhận mặt, dịch thuật, chơi cờ) | Tự học, giải quyết **mọi vấn đề đa lĩnh vực** như con người |
| **Hiện trạng** | **Đang phổ biến** trong mọi ứng dụng hiện nay | **Chưa xuất hiện** ngoài thực tế (đang nghiên cứu) |
| **Ví dụ** | MYCIN (y tế), AlphaGo, Siri, Google Translate, ChatGPT | Chưa có hệ thống đạt chuẩn AGI hoàn chỉnh |

## 💡 Ví dụ minh họa
- **Ví dụ phân biệt AI vs Thiết bị tự động thường:**
  - *Có phải AI:* **Camera nhận dạng khuôn mặt mở khóa điện thoại** (học đặc trưng khuôn mặt từ dữ liệu, nhận diện được ngay cả khi đổi góc chụp/ánh sáng) → **AI hẹp (ANI)**.
  - *Không phải AI:* **Máy điều hòa tự ngắt khi đạt 26°C** → chỉ so sánh ngưỡng cảm biến cố định, không có khả năng học hay suy luận.

## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Nhầm ChatGPT / xe tự hành là AI tổng quát (AGI):** Sai! Mọi hệ thống AI hiện nay (kể cả ChatGPT) vẫn thuộc **AI hẹp (ANI)**.
- **⚠️ Nhầm máy giặt / nồi cơm hẹn giờ là AI:** Các thiết bị chỉ chạy theo luật cố định cài sẵn, **không có khả năng học từ dữ liệu**, không phải AI.

## ⚡ Ghi nhớ trong 30 giây
1. **5 năng lực AI:** Học – Suy luận – Nhận thức – Hiểu ngôn ngữ – Giải quyết vấn đề.
2. **Mọi AI hiện nay = AI hẹp (ANI)**; **AGI** vẫn là mục tiêu tương lai.
3. **1950:** Phép thử Turing · **1956:** Hội thảo Dartmouth chính thức khai sinh thuật ngữ AI.$MD$,
    12, 25, 1, true, true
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

  -- [12-A] Bài 2. Ứng dụng điển hình và 5 cảnh báo rủi ro của AI
  INSERT INTO public.lessons (topic_id, title, slug, summary, content_md, estimated_minutes, xp_reward, order_index, is_published, is_key_lesson)
  VALUES (
    v_12a,
    'Bài 2. Ứng dụng điển hình và 5 cảnh báo rủi ro của AI',
    'bai-2-ung-dung-va-canh-bao-rui-ro-ai',
    'Khối tổng hợp các nhánh ứng dụng AI (Thị giác máy tính, NLP, y tế, giao thông, nông nghiệp) và 5 nhóm rủi ro đạo đức – pháp lí cần cảnh giác.',
    $MD$## 🎯 Mục tiêu bài học
- Nhận diện nhanh ứng dụng AI thuộc **Thị giác máy tính (CV)**, **Xử lí ngôn ngữ tự nhiên (NLP)** và **Điều khiển tự động**.
- Nắm chắc **5 nhóm cảnh báo rủi ro** khi phát triển và sử dụng AI.

## 📊 Khối 1: Bản đồ ứng dụng điển hình của AI
| Nhánh kĩ thuật AI | Ứng dụng thực tế dễ gặp trong đề thi |
| :--- | :--- |
| **Thị giác máy tính (Computer Vision)** | Nhận dạng khuôn mặt mở khóa điện thoại, đọc chữ viết tay (OCR), đọc phim X-quang/MRI, nhận diện biển báo |
| **Xử lí ngôn ngữ tự nhiên (NLP)** | Dịch tự động, chuyển giọng nói ↔ văn bản, trợ lí ảo (Siri, Google Assistant), Chatbot |
| **Điều khiển tự động & Robotics** | Xe tự hành, UAV tránh vật cản, robot phân loại kho hàng, hệ chuyên gia **MYCIN** (y tế) |
| **Nông nghiệp & Tài chính** | Tưới tiêu thông minh theo cảm biến, phát hiện gian lận thẻ tín dụng, chấm điểm tín dụng |

## 🗺️ Khối 2: 5 cảnh báo rủi ro của AI
```text
                 ⚠️ 5 RỦI RO CỐT LÕI CỦA AI
  ┌──────────────────────────────────────────────────────┐
  │ 1. QUYỀN RIÊNG TƯ  → Thu thập dữ liệu khuôn mặt/hành vi│
  │ 2. DEEPFAKE & TIN GIẢ → Giả giọng nói, ghép mặt lừa đảo│
  │ 3. THIÊN LỆCH (BIAS) → Dữ liệu lệch → quyết định bất công│
  │ 4. VIỆC LÀM & LỆ THUỘC → Tự động hóa công việc lặp lại │
  │ 5. AN TOÀN & PHÁP LÍ → AI không tự chịu trách nhiệm    │
  └──────────────────────────────────────────────────────┘
```

## 💡 Ví dụ minh họa
- **Tình huống thực tế (Y tế & An toàn):** Bác sĩ dùng hệ thống AI đọc ảnh chụp phổi phát hiện nốt mờ nghi ngờ, nhưng **bác sĩ vẫn là người kiểm chứng, chẩn đoán cuối cùng và chịu trách nhiệm pháp lí**.
- **Tình huống phòng tránh Deepfake:** Nhận cuộc gọi video từ "người thân" vay tiền gấp có biểu cảm hơi cứng → **tắt máy và gọi trực tiếp số điện thoại đã lưu** để xác minh trước khi chuyển khoản.

## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Cho rằng AI có thể tự chịu trách nhiệm pháp lí:** Sai! AI **không có tư cách pháp nhân**; trách nhiệm luôn thuộc về con người/tổ chức vận hành.
- **⚠️ Tin tuyệt đối vào Chatbot AI:** AI tạo sinh vẫn có thể sinh thông tin sai (*ảo giác AI*), luôn phải kiểm chứng nguồn tin cậy.

## ⚡ Ghi nhớ trong 30 giây
1. **Ảnh/Video/Khuôn mặt/Chữ viết tay** → Thị giác máy tính; **Giọng nói/Dịch/Chatbot** → NLP.
2. **MYCIN** = hệ chuyên gia nổi tiếng trong lĩnh vực **Y tế**.
3. AI là **công cụ hỗ trợ**, không có cảm xúc thật và không thay thế trách nhiệm của con người.$MD$,
    12, 25, 2, true, false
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

  -- [12-B] Bài 1. Thiết bị mạng thông dụng (Modem, Router, Switch, Hub, WAP)
  INSERT INTO public.lessons (topic_id, title, slug, summary, content_md, estimated_minutes, xp_reward, order_index, is_published, is_key_lesson)
  VALUES (
    v_12b,
    'Bài 1. Thiết bị mạng thông dụng (Modem, Router, Switch, Hub, WAP)',
    'bai-1-thiet-bi-mang-va-giao-thuc-tcp-ip',
    'Sơ đồ kết nối thực tế từ Internet vào mạng LAN/WLAN và bảng phân biệt nhanh chức năng từng thiết bị mạng.',
    $MD$## 🎯 Mục tiêu bài học
- Phân biệt chính xác chức năng của **Modem, Router, Switch, Hub, Access Point (WAP)** và **cáp mạng**.
- Đọc hiểu sơ đồ kết nối thiết bị từ nhà mạng (ISP) đến máy tính, máy in, điện thoại.

## 🗺️ Sơ đồ kết nối mạng chuẩn
![Infographic Thiết bị mạng thông dụng và kiến trúc mạng TCP/IP](/infographics/infographic-network.jpg)

```text
[ Internet (ISP) ] ──Cáp quang──► [ MODEM ] ──► [ ROUTER ]
                                                    │
                        ┌───────────────────────────┴───────────────────────────┐
                        ▼                                                       ▼
               [ SWITCH (Mạng LAN) ]                                  [ ACCESS POINT (WLAN) ]
               (Chuyển theo địa chỉ MAC)                              (Phát sóng Wi-Fi)
                 ├── Máy tính 1 (RJ45)                                  ├── Laptop
                 ├── Máy tính 2 (RJ45)                                  └── Điện thoại
                 └── Máy in mạng
```

## 📊 Bảng đối chiếu nhanh 5 thiết bị mạng
| Thiết bị | Chức năng cốt lõi (từ khóa ra đề) | Phân biệt nhanh |
| :--- | :--- | :--- |
| **Modem** | **Biến đổi tín hiệu** (điều chế / giải điều chế) giữa đường truyền ISP và mạng cục bộ | Cổng nối ra Internet từ ISP |
| **Router** | **Định tuyến** gói tin giữa các mạng khác nhau dựa trên **địa chỉ IP** | Nối mạng LAN với Internet/LAN khác |
| **Switch** | Kết nối các máy trong **mạng LAN hình sao**, chuyển gói tin **đích danh** theo **địa chỉ MAC** | Thông minh hơn Hub, giảm xung đột |
| **Hub** | Kết nối các máy trong LAN nhưng **phát quảng bá (broadcast)** tới mọi cổng | Dễ xung đột, kém bảo mật hơn Switch |
| **Access Point (WAP)** | **Điểm truy cập không dây** phát sóng Wi-Fi tạo mạng **WLAN** | Mở rộng vùng phủ sóng không dây |

## 💡 Ví dụ minh họa
- **Bài toán phòng Tin học 40 máy bàn + 1 máy in:**
  - Kết nối 40 máy tính và máy in thành mạng **LAN** bằng **cáp xoắn đôi (RJ45)** cắm vào **Switch** (hoạt động theo địa chỉ MAC).
  - Để cả phòng ra được Internet, nối Switch với **Router** và **Modem** của nhà mạng (ISP); muốn thêm Wi-Fi cho laptop/điện thoại thì gắn thêm **Access Point (WAP)**.

## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Nhầm Switch với Router:** Trong cùng 1 phòng máy **LAN** dùng **Switch** (theo MAC); nối **khác mạng / ra Internet** dùng **Router** (theo IP).
- **⚠️ Nhầm Switch với Hub:** Switch gửi đúng tới máy đích (giảm xung đột); Hub phát tràn tới tất cả các cổng.

## ⚡ Ghi nhớ trong 30 giây
1. **Modem** = Biến đổi tín hiệu · **Router** = Định tuyến (IP) · **Switch** = Chuyển mạch LAN (MAC) · **WAP** = Phát Wi-Fi.
2. Phòng máy tính kết nối có dây chuẩn dùng **cáp xoắn đôi + đầu nối RJ45** cắm vào **Switch**.
3. Mất Internet thì các máy nối chung **Switch** vẫn giao tiếp được với nhau trong **mạng LAN**.$MD$,
    12, 25, 1, true, true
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

  -- [12-B] Bài 2. Giao thức mạng TCP/IP, Địa chỉ IP và Địa chỉ MAC
  INSERT INTO public.lessons (topic_id, title, slug, summary, content_md, estimated_minutes, xp_reward, order_index, is_published, is_key_lesson)
  VALUES (
    v_12b,
    'Bài 2. Giao thức mạng TCP/IP, Địa chỉ IP và Địa chỉ MAC',
    'bai-2-giao-thuc-mang-tcp-ip-va-dia-chi-ip',
    'Sơ đồ vai trò giao thức TCP vs IP, quy trình gửi – nhận gói tin và bảng so sánh nhanh IPv4, IPv6 và địa chỉ MAC.',
    $MD$## 🎯 Mục tiêu bài học
- Hiểu rõ vai trò của **giao thức mạng** nói chung và bộ giao thức **TCP/IP** nói riêng.
- Phân biệt chính xác nhiệm vụ của **TCP** với **IP**, và phân biệt **địa chỉ IP (IPv4/IPv6)** với **địa chỉ MAC**.

## 🗺️ Sơ đồ quy trình truyền dữ liệu TCP/IP
```text
  [MÁY GỬI]                                                  [MÁY NHẬN]
  1. TCP: Chia dữ liệu thành gói nhỏ, đánh số thứ tự         5. TCP: Kiểm tra lỗi, sắp xếp lại đúng thứ tự
  2. IP:  Gắn địa chỉ IP nguồn & IP đích                     4. IP:  Kiểm tra địa chỉ IP đích khớp máy nhận
  3. LAN: Xác định địa chỉ MAC → Truyền qua đường truyền ──► 3. LAN: Nhận khung dữ liệu qua địa chỉ MAC
```

## 📊 Khối kiến thức so sánh: TCP vs IP và IP vs MAC
| Thành phần | Chức năng chính | Đặc điểm dễ nhớ |
| :--- | :--- | :--- |
| **Giao thức TCP** | Đảm bảo truyền tin **tin cậy**: chia gói, đánh số, kiểm tra lỗi, yêu cầu gửi lại nếu mất gói | Giống dịch vụ gửi hàng có mã vận đơn & kiểm đếm |
| **Giao thức IP** | **Định danh thiết bị** (địa chỉ IP) và **định tuyến** gói tin đi tới đích qua nhiều mạng | Giống địa chỉ nhà ghi trên phong bì thư |
| **HTTP / HTTPS** | Truyền tải trang web (HTTPS có mã hóa bảo mật SSL/TLS) | Dùng khi duyệt web |
| **DNS** | Phân giải **tên miền** (vd `tranphu.edu.vn`) thành **địa chỉ IP** | Giống danh bạ điện thoại của Internet |

| Tiêu chí | Địa chỉ IPv4 | Địa chỉ IPv6 | Địa chỉ MAC |
| :--- | :--- | :--- | :--- |
| **Độ dài** | **32 bit** (4 nhóm thập phân `0–255`) | **128 bit** (8 nhóm hệ 16) | **48 bit** (6 cặp hệ 16) |
| **Ví dụ** | `192.168.1.10` | `2001:0db8::1` | `00:1A:2B:3C:4D:5E` |
| **Tính chất** | Có thể thay đổi khi đổi mạng | Không gian cực lớn | Gắn cứng vào card mạng (NIC) |

## 💡 Ví dụ minh họa
- **Ví dụ kiểm tra nhanh IPv4 hợp lệ:**
  - `192.168.1.105` → **Hợp lệ** (đủ 4 nhóm số nguyên trong đoạn `0–255`).
  - `192.168.260.1` → **Không hợp lệ** (vì `260 > 255`).
- **Ví dụ gửi tệp báo cáo 10 MB qua mạng:** **TCP** cắt tệp thành nhiều gói nhỏ đánh số `1, 2, 3...` và kiểm tra đủ gói khi nhận; **IP** gắn địa chỉ IP máy gửi/máy nhận để các Router dẫn đường tới đúng đích.

## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Địa chỉ IPv4 không hợp lệ:** Mỗi số trong 4 nhóm của IPv4 chỉ nằm từ **`0` đến `255`** (ví dụ `192.168.300.1` là **SAI** vì `300 > 255`).
- **⚠️ Nhầm vai trò TCP và IP:** **IP** lo địa chỉ & dẫn đường; **TCP** lo chia gói, kiểm soát lỗi và ghép lại đúng thứ tự.

## ⚡ Ghi nhớ trong 30 giây
1. **IPv4 = 32 bit** (4 số `0..255`), **IPv6 = 128 bit**, **MAC = 48 bit** (gắn trên card mạng).
2. **TCP** = Đáng tin cậy (chia/ghép/kiểm lỗi) · **IP** = Địa chỉ & định tuyến · **DNS** = Tên miền → IP.
3. **HTTPS** bảo mật hơn HTTP nhờ mã hóa dữ liệu truyền đi.$MD$,
    12, 25, 2, true, true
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
      v_12b, v_lesson_id, 'mcq', 'biet', 'common',
      $QMD$Trong bộ giao thức TCP/IP, giao thức **IP** đảm nhiệm chức năng chính nào sau đây?$QMD$,
      '[{"key":"A","text":"Gán địa chỉ định danh cho thiết bị và định tuyến gói tin tới đích."},{"key":"B","text":"Định dạng màu sắc văn bản trên trang web HTML."},{"key":"C","text":"Biến đổi tín hiệu số thành tín hiệu quang trên đường dây ISP."},{"key":"D","text":"Nén hình ảnh thành định dạng JPEG."}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"A"}'::jsonb, $EXP$IP (Internet Protocol) quản lí địa chỉ thiết bị và dẫn đường (định tuyến) cho các gói tin qua mạng.$EXP$);

    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_12b, v_lesson_id, 'mcq', 'hieu', 'common',
      $QMD$Địa chỉ nào sau đây là một **địa chỉ IPv4 hợp lệ**?$QMD$,
      '[{"key":"A","text":"192.168.1.25"},{"key":"B","text":"192.168.300.1"},{"key":"C","text":"10.0.256.5"},{"key":"D","text":"172.16.1"}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"A"}'::jsonb, $EXP$IPv4 gồm 4 số nguyên từ 0 đến 255 ngăn cách bởi dấu chấm. 300 và 256 vượt quá 255; 172.16.1 thiếu 1 nhóm.$EXP$);

    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_12b, v_lesson_id, 'true_false_group', 'hieu', 'common',
      $QMD$Xét các phát biểu về bộ giao thức TCP/IP và địa chỉ mạng:$QMD$,
      '[{"key":"a","text":"Giao thức TCP đảm bảo dữ liệu đến đích đầy đủ và đúng thứ tự nhờ cơ chế đánh số và kiểm tra lỗi."},{"key":"b","text":"Địa chỉ IPv6 có độ dài 128 bit, giúp khắc phục tình trạng cạn kiệt địa chỉ IPv4 (32 bit)."},{"key":"c","text":"Địa chỉ MAC dùng để phân giải tên miền trang web thành địa chỉ IP."},{"key":"d","text":"Hệ thống DNS giúp chuyển đổi tên miền dễ nhớ sang địa chỉ IP tương ứng."}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"a":true,"b":true,"c":false,"d":true}'::jsonb, $EXP$- **a, b, d) Đúng.**
- **c) Sai:** Phân giải tên miền thành IP là nhiệm vụ của **DNS**, không phải địa chỉ MAC.$EXP$);

  END IF;

  -- [12-B] Bài 3. Chia sẻ tài nguyên mạng LAN và Kết nối thiết bị di động
  INSERT INTO public.lessons (topic_id, title, slug, summary, content_md, estimated_minutes, xp_reward, order_index, is_published, is_key_lesson)
  VALUES (
    v_12b,
    'Bài 3. Chia sẻ tài nguyên mạng LAN và Kết nối thiết bị di động',
    'bai-2-chia-se-tai-nguyen-mang-va-thiet-bi-di-dong',
    'Quy trình 3 bước chia sẻ thư mục/máy in trên Windows, bảng phân biệt 3 mức quyền Read – Change – Full Control và cách kết nối mạng cho điện thoại.',
    $MD$## 🎯 Mục tiêu bài học
- Thực hiện đúng quy trình chia sẻ **thư mục** và **máy in** trong mạng LAN bằng hệ điều hành.
- Chọn đúng 3 mức phân quyền: **`Read`**, **`Change`**, **`Full Control`**.
- Biết các phương thức kết nối mạng cho **điện thoại / máy tính bảng**.

## 🗺️ Sơ đồ 3 bước chia sẻ thư mục & máy in trong LAN
```text
  [Bước 1: Bật chia sẻ]       [Bước 2: Chọn đối tượng]      [Bước 3: Phân quyền]
  Network & Sharing Center ─► Chuột phải Thư mục/Máy in  ─► Chọn Permissions:
  • Turn on network discovery • Properties → Sharing        • Read (chỉ xem/chép)
  • Turn on file & printer    • Share this folder/printer   • Change (xem/sửa/xóa)
    sharing                                                 • Full Control (toàn quyền)
```

## 📊 Bảng đối chiếu 3 mức quyền chia sẻ & Kết nối di động
| Mức phân quyền | Xem & Sao chép | Sửa & Xóa tệp | Đổi quyền chia sẻ | Khi nào dùng? |
| :--- | :---: | :---: | :---: | :--- |
| **`Read`** | ✅ | ❌ | ❌ | Giáo viên phát tài liệu cho học sinh xem, tránh xóa nhầm |
| **`Change`** | ✅ | ✅ | ❌ | Nhóm học sinh cùng nộp/chỉnh sửa bài tập |
| **`Full Control`** | ✅ | ✅ | ✅ | Chỉ dành cho quản trị viên / chủ sở hữu |

**Kết nối thiết bị di động vào mạng:**
- **Wi-Fi:** Cài đặt → Wi-Fi → chọn tên mạng (SSID) → nhập mật khẩu.
- **Dữ liệu di động (4G/5G):** Qua SIM nhà mạng; có thể bật **Mobile Hotspot** phát Wi-Fi cho máy tính.
- **Mạng LAN có dây:** Qua cáp chuyển đổi **USB-C sang RJ45**.

## 💡 Ví dụ minh họa
- **Tình huống lớp học:** Thầy giáo chia sẻ thư mục `DeOnThi12` trên máy chủ cho 40 máy học sinh tải về làm bài nhưng **không cho học sinh sửa hoặc xóa đề gốc** → Chọn **Properties → Sharing → Permissions → tích `Read`** (bỏ tích `Change` và `Full Control`).

## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Máy in nối USB vào máy giáo viên:** Khi máy giáo viên **tắt nguồn**, các máy trạm khác trong LAN **không in được** (khác với máy in mạng nối trực tiếp vào Switch).
- **⚠️ Tín hiệu Wi-Fi:** Bị suy giảm khi xa Access Point hoặc có nhiều tường bê tông/vật cản kim loại.

## ⚡ Ghi nhớ trong 30 giây
1. Chỉ cho học sinh **xem và tải tài liệu, không được sửa/xóa** → chọn quyền **`Read`**.
2. Muốn chia sẻ tệp/máy in trong LAN phải bật **File and printer sharing**.
3. Điện thoại kết nối mạng qua **Wi-Fi**, **4G/5G** hoặc cáp chuyển **USB-C → RJ45**.$MD$,
    10, 25, 3, true, false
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

  -- [12-D] Bài 1. Giao tiếp trong thế giới ảo và Giữ gìn tính nhân văn
  INSERT INTO public.lessons (topic_id, title, slug, summary, content_md, estimated_minutes, xp_reward, order_index, is_published, is_key_lesson)
  VALUES (
    v_12d,
    'Bài 1. Giao tiếp trong thế giới ảo và Giữ gìn tính nhân văn',
    'bai-1-giu-gin-tinh-nhan-van-the-gioi-ao',
    'Bảng so sánh ưu – nhược điểm giao tiếp trực tuyến và 4 nguyên tắc ứng xử nhân văn trong không gian mạng.',
    $MD$## 🎯 Mục tiêu bài học
- Phân tích được **ưu điểm** và **nhược điểm** của giao tiếp qua không gian mạng.
- Vận dụng **4 nguyên tắc ứng xử nhân văn** vào tình huống thực tế trên mạng xã hội.

## 🗺️ Sơ đồ Công dân số văn minh
![Infographic Công dân số văn minh: Bảo vệ quyền riêng tư, Kiểm chứng thông tin, Ứng xử nhân văn và Tuân thủ pháp luật](/infographics/infographic-digital-ethics.jpg)

## 📊 Khối 1: Ưu điểm vs Nhược điểm của giao tiếp trong thế giới ảo
| ✅ Ưu điểm nổi bật | ⚠️ Nhược điểm & Thách thức |
| :--- | :--- |
| **Không giới hạn khoảng cách & thời gian** (mọi lúc, mọi nơi) | **Thiếu tín hiệu phi ngôn ngữ** (ánh mắt, nét mặt, giọng điệu → dễ hiểu lầm) |
| **Tiết kiệm chi phí**, hỗ trợ đa phương tiện (văn bản, ảnh, video) | **Dễ mất tập trung**, **thiếu liên tục** khi mạng chập chờn |
| **Kết nối số đông cùng lúc** (học trực tuyến, hội thảo) | **Nguy cơ ẩn danh**, mạo danh, thiếu tin cậy và bắt nạt mạng |
| Hỗ trợ người rụt rè hoặc khiếm khuyết dễ hòa nhập | **Nghiện Internet / mạng xã hội**, giảm giao tiếp trực tiếp |

## 💡 Khối 2: 4 nguyên tắc ứng xử nhân văn (Nhớ nhanh: TÔN – ĐỒNG – KIỂM – HỖ)
1. **Tôn trọng:** Lịch sự, không công kích cá nhân, không phân biệt đối xử, phản biện văn minh trên tinh thần xây dựng.
2. **Đồng cảm:** Đặt mình vào vị trí người khác trước khi bình luận; không hùa theo đám đông chế giễu (*bắt nạt mạng*).
3. **Kiểm chứng:** Không chia sẻ tin đồn thất thiệt, tin giật gân chưa xác thực.
4. **Hỗ trợ tích cực:** Lan tỏa thông tin hữu ích, lên tiếng bảo vệ hoặc báo cáo hành vi xấu độc.

## 💡 Ví dụ minh họa
- **So sánh 2 cách ứng xử khi thấy bạn đăng quan điểm chưa đúng trong nhóm lớp:**
  - ❌ *Thiếu nhân văn:* Bình luận công khai chế giễu, miệt thị hoặc chia sẻ sang nhóm khác để đám đông công kích.
  - ✅ *Nhân văn:* Nhắn tin riêng góp ý lịch sự kèm nguồn tài liệu chính xác, tôn trọng danh dự của bạn.

## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Nhầm lẫn "Phê bình gay gắt công khai bạn cùng lớp trên Facebook là thẳng thắn":** Đây là hành vi **thiếu nhân văn**; góp ý nên trao đổi riêng nhẹ nhàng, tôn trọng danh dự người khác.

## ⚡ Ghi nhớ trong 30 giây
1. Giao tiếp mạng nhanh, rộng, rẻ nhưng **thiếu tín hiệu phi ngôn ngữ** và tiềm ẩn **rủi ro ẩn danh**.
2. Ứng xử nhân văn = **Chân thành – Đồng cảm – Tôn trọng – Phản biện xây dựng**.$MD$,
    10, 25, 1, true, true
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

  -- [12-D] Bài 2. Bảo vệ dữ liệu cá nhân, Bản quyền số và Pháp luật mạng
  INSERT INTO public.lessons (topic_id, title, slug, summary, content_md, estimated_minutes, xp_reward, order_index, is_published, is_key_lesson)
  VALUES (
    v_12d,
    'Bài 2. Bảo vệ dữ liệu cá nhân, Bản quyền số và Pháp luật mạng',
    'bai-2-bao-ve-du-lieu-va-phap-luat-so',
    'Khối quy tắc bảo vệ quyền riêng tư, nhận diện lừa đảo trực tuyến và trách nhiệm pháp lí theo Luật An ninh mạng.',
    $MD$## 🎯 Mục tiêu bài học
- Nhận biết các hành vi xâm phạm **quyền riêng tư**, **bản quyền số** và **Luật An ninh mạng**.
- Thực hành quy tắc **phòng chống lừa đảo trực tuyến** và bảo vệ dữ liệu cá nhân.

## 🗺️ Sơ đồ 4 trụ cột An toàn & Pháp luật số
```text
                  ┌────────────────────────────────────┐
                  │   AN TOÀN & PHÁP LUẬT MÔI TRƯỜNG SỐ │
                  └─────────────────┬──────────────────┘
       ┌────────────────────────────┼────────────────────────────┐
       ▼                            ▼                            ▼
[1. QUYỀN RIÊNG TƯ]        [2. BẢN QUYỀN SỐ]            [3. CHỐNG LỪA ĐẢO]
• Không đăng công khai     • Trích dẫn rõ nguồn         • Không bấm link lạ,
  CCCD, SĐT, địa chỉ         khi dùng bài/ảnh             không cung cấp OTP
• Không chia sẻ ảnh/tin    • Không dùng phần mềm        • Gọi điện xác minh khi
  người khác khi chưa        bẻ khóa (crack)              người quen mượn tiền
  được đồng ý              • Tôn trọng quyền tác giả    • Bật xác thực 2 lớp 2FA
```

## 📊 Bảng tình huống Pháp luật hay ra trong đề thi
| Hành vi trên không gian mạng | Đánh giá pháp lí & đạo đức |
| :--- | :--- |
| Đăng ảnh CCCD, SĐT, địa chỉ của người khác lên mạng khi chưa xin phép | **Vi phạm quyền riêng tư & bảo vệ dữ liệu cá nhân** |
| Dùng tài khoản ảo (ẩn danh) tung tin giả, vu khống, xúc phạm danh dự | **Vi phạm Luật An ninh mạng** — vẫn bị truy cứu trách nhiệm pháp lí |
| Sao chép bài viết/ảnh của tác giả khác làm của mình, không ghi nguồn | **Vi phạm quyền sở hữu trí tuệ / bản quyền số** |
| Trích dẫn nguồn rõ ràng, dùng tài nguyên có giấy phép mở (Creative Commons) | **Đúng pháp luật & văn hóa số** |

## 💡 Ví dụ minh họa
- **Tình huống làm bài thuyết trình Tin học:** Bạn An lấy 2 biểu đồ từ báo điện tử uy tín và ảnh chụp của tác giả khác đưa vào slide.
  - ✅ *Đúng bản quyền:* Ghi rõ **`Nguồn: Tên tác giả / Tên báo, năm xuất bản`** ngay dưới biểu đồ và ưu tiên ảnh giấy phép mở (Creative Commons).

## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Nghĩ dùng tài khoản ẩn danh thì không bị pháp luật xử lí:** **SAI!** Cơ quan chức năng hoàn toàn truy vết được danh tính thật để xử phạt hành chính hoặc truy cứu hình sự.

## ⚡ Ghi nhớ trong 30 giây
1. **3 Không:** Không lộ CCCD/OTP · Không bấm link lạ · Không chuyển tiền trước khi gọi xác minh trực tiếp.
2. **Tôn trọng bản quyền:** Ghi rõ nguồn tác giả, không phát tán nội dung lậu.
3. **Không gian mạng không vô danh:** Mọi hành vi vu khống, chia sẻ tin giả đều chịu trách nhiệm trước pháp luật.$MD$,
    10, 25, 2, true, false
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
      v_12d, v_lesson_id, 'mcq', 'biet', 'common',
      $QMD$Hành vi đăng tải công khai số CCCD, địa chỉ nhà riêng của bạn học lên mạng xã hội khi chưa có sự đồng ý là vi phạm quyền nào?$QMD$,
      '[{"key":"A","text":"Quyền riêng tư và bảo vệ dữ liệu cá nhân"},{"key":"B","text":"Quyền tự do kinh doanh"},{"key":"C","text":"Quyền sở hữu công nghiệp"},{"key":"D","text":"Quyền tự do sáng tạo nghệ thuật"}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"A"}'::jsonb, $EXP$Dữ liệu cá nhân như CCCD, số điện thoại, địa chỉ thuộc quyền riêng tư được pháp luật bảo vệ.$EXP$);

    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_12d, v_lesson_id, 'mcq', 'hieu', 'common',
      $QMD$Khi nhận được tin nhắn Facebook từ tài khoản người thân nhờ chuyển tiền gấp vào một số tài khoản ngân hàng lạ, cách xử lí an toàn nhất là gì?$QMD$,
      '[{"key":"A","text":"Gọi điện thoại trực tiếp qua số di động đã lưu để xác minh trước khi thực hiện giao dịch."},{"key":"B","text":"Chuyển tiền ngay lập tức để giúp đỡ kịp thời."},{"key":"C","text":"Gửi mã OTP ngân hàng cho tài khoản đó tự rút."},{"key":"D","text":"Chia sẻ tin nhắn lên nhóm lớp để mọi người cùng chuyển."}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"A"}'::jsonb, $EXP$Tài khoản mạng xã hội có thể bị chiếm đoạt hoặc giả mạo (kể cả gọi video Deepfake); luôn xác minh trực tiếp qua số điện thoại đáng tin cậy.$EXP$);

    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_12d, v_lesson_id, 'true_false_group', 'hieu', 'common',
      $QMD$Xét các phát biểu về pháp luật và bản quyền trong môi trường số:$QMD$,
      '[{"key":"a","text":"Sử dụng tài khoản ẩn danh tung tin giả, vu khống người khác vẫn phải chịu trách nhiệm trước pháp luật."},{"key":"b","text":"Trích dẫn rõ tên tác giả và nguồn bài viết khi tham khảo tài liệu là biểu hiện tôn trọng bản quyền số."},{"key":"c","text":"Mọi hình ảnh tìm thấy trên công cụ tìm kiếm đều được phép dùng tự do cho mục đích thương mại không cần xin phép."},{"key":"d","text":"Bật xác thực hai yếu tố (2FA) giúp giảm đáng kể nguy cơ bị chiếm đoạt tài khoản trực tuyến."}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"a":true,"b":true,"c":false,"d":true}'::jsonb, $EXP$- **a, b, d) Đúng.**
- **c) Sai:** Hình ảnh trên Internet vẫn thuộc quyền sở hữu của tác giả trừ khi có giấy phép mở cho phép sử dụng thương mại.$EXP$);

  END IF;

  -- [12-F] Bài 1. Cấu trúc văn bản HTML và Định dạng văn bản cơ bản
  INSERT INTO public.lessons (topic_id, title, slug, summary, content_md, estimated_minutes, xp_reward, order_index, is_published, is_key_lesson)
  VALUES (
    v_12f,
    'Bài 1. Cấu trúc văn bản HTML và Định dạng văn bản cơ bản',
    'bai-1-cau-truc-html-lien-ket-bang-bieu-mau',
    'Cây DOM HTML5, bộ khung chuẩn một trang HTML và bảng tổng hợp nhanh các thẻ tiêu đề, đoạn văn, định dạng chữ đậm/nghiêng/chỉ số.',
    $MD$## 🎯 Mục tiêu bài học
- Hiểu cấu trúc cây **DOM** của một tài liệu HTML5 chuẩn (`<!DOCTYPE html>`, `<html>`, `<head>`, `<body>`).
- Sử dụng đúng các thẻ tiêu đề (`h1..h6`), đoạn văn (`p`), xuống dòng (`br`) và nhấn mạnh văn bản.

## 🗺️ Sơ đồ Cây DOM & Cấu trúc trang HTML5
![Infographic Cấu trúc cây DOM HTML5 và bố cục ngữ nghĩa trang web](/infographics/infographic-html-dom.jpg)

```html
<!DOCTYPE html>                 <!-- Khai báo chuẩn HTML5 -->
<html lang="vi">                <!-- Phần tử gốc (root) -->
  <head>                        <!-- Thông tin đầu trang (không hiện trong khung nội dung) -->
    <meta charset="UTF-8">      <!-- Hỗ trợ gõ tiếng Việt không lỗi font -->
    <title>Ôn thi Tin 12</title><!-- Tiêu đề trên thanh tab trình duyệt -->
  </head>
  <body>                        <!-- Toàn bộ nội dung hiển thị trên trang web -->
    <h1>Tiêu đề lớn nhất</h1>
    <p>Đoạn văn có <strong>chữ đậm</strong>, <em>chữ nghiêng</em> và H<sub>2</sub>O, x<sup>2</sup>.</p>
  </body>
</html>
```

## 📊 Bảng thẻ định dạng văn bản hay gặp nhất trong đề thi
| Nhóm thẻ | Cú pháp HTML | Tác dụng hiển thị |
| :--- | :--- | :--- |
| **Tiêu đề** | `<h1>` → `<h6>` | Cỡ chữ giảm dần từ `h1` (lớn nhất) đến `h6` (nhỏ nhất) |
| **Đoạn & Ngắt** | `<p>`, `<br>`, `<hr>` | `<p>`: đoạn văn · `<br>`: xuống dòng (thẻ đơn) · `<hr>`: đường kẻ ngang |
| **Đậm / Nghiêng** | `<b>` / `<strong>`, `<i>` / `<em>` | In đậm (`strong` nhấn mạnh ngữ nghĩa) · In nghiêng (`em` nhấn mạnh) |
| **Chỉ số** | `<sub>`, `<sup>` | `H<sub>2</sub>O` → H₂O (chỉ số dưới) · `x<sup>2</sup>` → x² (chỉ số trên) |
| **Gạch chân / Đánh dấu** | `<u>`, `<mark>` | Gạch chân văn bản · Tô sáng (highlight) |

## 💡 Ví dụ minh họa
- **Hiển thị công thức Hóa học & Toán học trong HTML:**
  - Đoạn mã `<p>Nước là <strong>H<sub>2</sub>O</strong>, diện tích là <em>100 m<sup>2</sup></em>.</p>`
  - Kết quả trên trình duyệt: Nước là **H₂O**, diện tích là *100 m²*.

## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Nhầm `<title>` nằm trong `<body>`:** Sai! `<title>` và `<meta>` đặt bên trong **`<head>`**; tiêu đề bài viết hiển thị trong trang dùng **`<h1>`..`<h6>`**.
- **⚠️ Nhầm `<sub>` và `<sup>`:** **`sub`** (subscript) = chỉ số **dưới** (H₂O); **`sup`** (superscript) = chỉ số **trên** (m²).

## ⚡ Ghi nhớ trong 30 giây
1. Khung chuẩn: `<!DOCTYPE html>` → `<html>` → `<head>` (chứa `meta`, `title`, `style`, `link`) + `<body>` (nội dung).
2. `<br>`, `<hr>`, `<img>`, `<meta>`, `<input>` là **thẻ đơn** (không cần thẻ đóng).
3. `<h1>` lớn nhất, `<h6>` nhỏ nhất; `sub` ở dưới, `sup` ở trên.$MD$,
    12, 25, 1, true, true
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

  -- [12-F] Bài 2. Tạo Danh sách, Bảng và Siêu liên kết trong HTML
  INSERT INTO public.lessons (topic_id, title, slug, summary, content_md, estimated_minutes, xp_reward, order_index, is_published, is_key_lesson)
  VALUES (
    v_12f,
    'Bài 2. Tạo Danh sách, Bảng và Siêu liên kết trong HTML',
    'bai-2-danh-sach-bang-va-lien-ket-html',
    'Khối cú pháp chuẩn tạo danh sách có/không thứ tự (ol/ul), bảng gộp ô (colspan/rowspan) và siêu liên kết (a href/target).',
    $MD$## 🎯 Mục tiêu bài học
- Phân biệt danh sách có thứ tự (`<ol>`), không thứ tự (`<ul>`) và danh sách mô tả (`<dl>`).
- Viết đúng cấu trúc bảng (`<table>`, `<tr>`, `<th>`, `<td>`) cùng thuộc tính gộp ô **`colspan`**, **`rowspan`**.
- Tạo siêu liên kết (`<a href="...">`) mở trang ngoài, liên kết nội bộ và mở tab mới (`target="_blank"`).

## 📊 Khối 1: Danh sách & Siêu liên kết
| Loại | Thẻ chính | Thuộc tính quan trọng |
| :--- | :--- | :--- |
| **Danh sách không thứ tự** | `<ul>` + `<li>` | CSS `list-style-type`: `disc`, `circle`, `square`, `none` |
| **Danh sách có thứ tự** | `<ol>` + `<li>` | `type="1 | A | a | I | i"`, `start="5"` |
| **Siêu liên kết** | `<a href="URL">...</a>` | `href` (địa chỉ đích), `target="_blank"` (mở thẻ mới), `#id` (nhảy trong trang) |

## 💻 Khối 2: Mã nguồn Bảng gộp ô & Liên kết
```html
<!-- Siêu liên kết mở ở tab mới -->
<a href="https://tranphu.edu.vn" target="_blank">Website Trường THPT Trần Phú</a>

<!-- Bảng có gộp 2 cột (colspan) và gộp 2 hàng (rowspan) -->
<table border="1">
  <caption>Bảng điểm Tin học 12</caption>
  <tr>
    <th rowspan="2">Họ và tên</th>     <!-- Gộp 2 hàng dọc -->
    <th colspan="2">Điểm thành phần</th> <!-- Gộp 2 cột ngang -->
  </tr>
  <tr>
    <th>Thường xuyên</th>
    <th>Giữa kì</th>
  </tr>
  <tr>
    <td>Nguyễn Minh An</td>
    <td>9.0</td>
    <td>9.5</td>
  </tr>
</table>
```

## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Nhầm `<a href>` với `<link href>`:** Tạo siêu liên kết bấm được trên trang dùng **`<a href="...">`**; còn `<link rel="stylesheet" href="...">` dùng để nhúng tệp CSS ngoài trong `<head>`.
- **⚠️ Nhầm `colspan` và `rowspan`:** **`col`** (column) = gộp **cột** (theo chiều ngang); **`row`** = gộp **hàng** (theo chiều dọc).
- **⚠️ Nhầm `<th>` và `<td>`:** `<th>` là ô tiêu đề (mặc định **in đậm, căn giữa**); `<td>` là ô dữ liệu thường.

## ⚡ Ghi nhớ trong 30 giây
1. **`<ul>`** (chấm tròn) · **`<ol>`** (đánh số) · mỗi mục đều bọc trong **`<li>`**.
2. **`<tr>`** = dòng · **`<th>`** = ô tiêu đề · **`<td>`** = ô dữ liệu · **`colspan`** gộp cột · **`rowspan`** gộp hàng.
3. Siêu liên kết bắt buộc dùng thẻ **`<a>`** với thuộc tính **`href`** (không phải `src`).$MD$,
    15, 25, 2, true, true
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
      v_12f, v_lesson_id, 'mcq', 'biet', 'common',
      $QMD$Thẻ và thuộc tính HTML nào sau đây tạo siêu liên kết mở trang web ở **một thẻ (tab) trình duyệt mới**?$QMD$,
      '[{"key":"A","text":"<a href=\"https://example.com\" target=\"_blank\">Xem ngay</a>"},{"key":"B","text":"<link src=\"https://example.com\" target=\"_new\">Xem ngay</link>"},{"key":"C","text":"<a src=\"https://example.com\" open=\"new\">Xem ngay</a>"},{"key":"D","text":"<href url=\"https://example.com\">Xem ngay</href>"}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"A"}'::jsonb, $EXP$Thẻ `<a>` dùng thuộc tính `href` chỉ định đường dẫn và `target="_blank"` để mở liên kết trong tab mới.$EXP$);

    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_12f, v_lesson_id, 'mcq', 'hieu', 'common',
      $QMD$Trong bảng HTML, để gộp **3 ô liên tiếp trên cùng một hàng** (gộp 3 cột thành 1 ô), ta dùng thuộc tính nào trong thẻ `<td>` hoặc `<th>`?$QMD$,
      '[{"key":"A","text":"colspan=\"3\""},{"key":"B","text":"rowspan=\"3\""},{"key":"C","text":"merge=\"3\""},{"key":"D","text":"width=\"3\""}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"A"}'::jsonb, $EXP$`colspan="3"` gộp 3 cột trên cùng một hàng; `rowspan="3"` gộp 3 hàng theo chiều dọc.$EXP$);

    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_12f, v_lesson_id, 'true_false_group', 'hieu', 'common',
      $QMD$Xét các phát biểu về danh sách và bảng trong HTML:$QMD$,
      '[{"key":"a","text":"Thẻ <ol> dùng để tạo danh sách có thứ tự, còn thẻ <ul> tạo danh sách không có thứ tự."},{"key":"b","text":"Nội dung trong ô tiêu đề <th> mặc định được trình duyệt hiển thị in đậm và căn giữa."},{"key":"c","text":"Trong một bảng HTML, thẻ <td> dùng để tạo một hàng mới còn thẻ <tr> tạo một ô dữ liệu."},{"key":"d","text":"Thuộc tính start=\"5\" trong thẻ <ol> giúp danh sách đánh số bắt đầu từ 5."}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"a":true,"b":true,"c":false,"d":true}'::jsonb, $EXP$- **a, b, d) Đúng.**
- **c) Sai:** Ngược lại — `<tr>` (table row) tạo hàng, `<td>` (table data) tạo ô dữ liệu.$EXP$);

  END IF;

  -- [12-F] Bài 3. Chèn Đa phương tiện (img, audio, video, iframe) & Ngữ nghĩa HTML5
  INSERT INTO public.lessons (topic_id, title, slug, summary, content_md, estimated_minutes, xp_reward, order_index, is_published, is_key_lesson)
  VALUES (
    v_12f,
    'Bài 3. Chèn Đa phương tiện (img, audio, video, iframe) & Ngữ nghĩa HTML5',
    'bai-2-da-phuong-tien-va-bo-cuc-html5',
    'Cú pháp ngắn gọn chèn ảnh, âm thanh, video, khung nhúng iframe và sơ đồ bố cục ngữ nghĩa header – nav – main – footer.',
    $MD$## 🎯 Mục tiêu bài học
- Viết đúng cú pháp chèn ảnh (`<img>`), âm thanh (`<audio>`), video (`<video>`) và khung nhúng (`<iframe>`).
- Hiểu rõ vai trò các thẻ bố cục ngữ nghĩa HTML5 (`<header>`, `<nav>`, `<main>`, `<section>`, `<article>`, `<footer>`).

## 📊 Bảng tổng hợp 4 thẻ Đa phương tiện & Nhúng
| Thẻ | Cú pháp chuẩn cần nhớ | Thuộc tính then chốt |
| :--- | :--- | :--- |
| **Ảnh** | `<img src="anh.jpg" alt="Mô tả" width="400">` | `src` (đường dẫn ảnh), `alt` (chữ thay thế khi lỗi ảnh / hỗ trợ người khiếm thị) |
| **Âm thanh** | `<audio src="nhac.mp3" controls></audio>` | `controls` (hiện thanh phát/âm lượng), `autoplay`, `loop`, `muted` |
| **Video** | `<video width="600" controls poster="bia.jpg"><source src="clip.mp4" type="video/mp4"></video>` | `controls`, `poster` (ảnh bìa trước khi bấm phát), `width`/`height` |
| **Khung nhúng** | `<iframe src="https://..." width="600" height="400"></iframe>` | Nhúng trực tiếp trang web khác, bản đồ Google Maps hoặc video YouTube |

## 🗺️ Sơ đồ bố cục thẻ ngữ nghĩa HTML5
```text
┌────────────────────────────────────────────────────────┐
│  <header>  Logo, tên trang web, banner đầu trang       │
├────────────────────────────────────────────────────────┤
│  <nav>     Thanh điều hướng (Menu các liên kết chính)  │
├──────────────────────────────────┬─────────────────────┤
│  <main>  Nội dung chính          │ <aside>             │
│   ├── <section> Khu vực chủ đề   │ Thanh bên, mục lục  │
│   └── <article> Bài viết độc lập │                     │
├──────────────────────────────────┴─────────────────────┤
│  <footer>  Bản quyền, địa chỉ liên hệ cuối trang       │
└────────────────────────────────────────────────────────┘
```

## 💡 Ví dụ minh họa
```html
<!-- Chèn ảnh + video có ảnh bìa và nút điều khiển + nhúng bản đồ -->
<img src="truong-tran-phu.jpg" alt="Cổng trường THPT Trần Phú" width="480">
<video width="560" controls poster="bia-video.jpg">
  <source src="gioi-thieu-clb.mp4" type="video/mp4">
</video>
<iframe src="https://tranphu.edu.vn" width="600" height="350"></iframe>
```

## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Nhầm `src` với `href`:** `<img>`, `<audio>`, `<video>`, `<iframe>`, `<source>` đều dùng **`src`** (không dùng `href`).
- **⚠️ Quên thuộc tính `controls`:** Thiếu `controls` trong `<audio>` / `<video>` sẽ **không hiện nút phát và thanh âm lượng**.

## ⚡ Ghi nhớ trong 30 giây
1. `<img>` là thẻ đơn, luôn nên có **`src`** và **`alt`**.
2. `<audio>` & `<video>` cần **`controls`** để người dùng điều khiển phát/dừng.
3. `<iframe>` nhúng trang web khác vào bên trong trang hiện tại.$MD$,
    12, 25, 3, true, false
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

  -- [12-F] Bài 4. Tạo Biểu mẫu (Form) và Các phần tử nhập liệu HTML
  INSERT INTO public.lessons (topic_id, title, slug, summary, content_md, estimated_minutes, xp_reward, order_index, is_published, is_key_lesson)
  VALUES (
    v_12f,
    'Bài 4. Tạo Biểu mẫu (Form) và Các phần tử nhập liệu HTML',
    'bai-4-bieu-mau-html-form',
    'Sơ đồ các loại thẻ input (text, password, radio, checkbox, submit), thẻ label liên kết for/id và select/textarea.',
    $MD$## 🎯 Mục tiêu bài học
- Biết tạo biểu mẫu thu thập dữ liệu người dùng bằng thẻ `<form>`.
- Phân biệt rõ **`radio`** (chọn 1) với **`checkbox`** (chọn nhiều) và cách liên kết `<label for="...">` với `id`.

## 📊 Khối kiến thức: Các loại điều khiển nhập liệu trong `<form>`
| Phần tử / Thuộc tính | Vai trò & Hành vi trên trình duyệt |
| :--- | :--- |
| `<input type="text">` | Ô nhập văn bản một dòng (họ tên, tên đăng nhập) |
| `<input type="password">` | Ô nhập mật khẩu (ẩn kí tự thành dấu chấm tròn `••••`) |
| `<input type="radio" name="g">` | **Chọn duy nhất 1** phương án trong cùng nhóm có **cùng `name`** |
| `<input type="checkbox">` | **Chọn nhiều** phương án độc lập cùng lúc |
| `<input type="submit">` | Nút gửi dữ liệu biểu mẫu lên máy chủ |
| `<textarea rows="4">` | Vùng nhập văn bản **nhiều dòng** (góp ý, mô tả) |
| `<select>` + `<option>` | Danh sách chọn thả xuống (Dropdown) |
| `<label for="x">` | Nhãn gắn với ô có `id="x"` → bấm vào chữ nhãn cũng kích hoạt ô nhập |

## 💻 Mã nguồn Biểu mẫu đăng kí chuẩn thi THPT
```html
<form action="/dang-ki" method="POST">
  <label for="hoten">Họ và tên:</label>
  <input type="text" id="hoten" name="hoten" required><br>

  <!-- Radio cùng name="nhanh" → chỉ chọn được 1 -->
  <p>Chọn định hướng thi:</p>
  <input type="radio" id="cs" name="nhanh" value="CS">
  <label for="cs">Khoa học máy tính (CS)</label>
  <input type="radio" id="ict" name="nhanh" value="ICT">
  <label for="ict">Tin học ứng dụng (ICT)</label><br>

  <!-- Checkbox → chọn nhiều CLB -->
  <input type="checkbox" id="clb1" name="clb" value="coding">
  <label for="clb1">CLB Lập trình</label>

  <input type="submit" value="Gửi đăng kí">
</form>
```

## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Radio khác `name`:** Nếu 2 nút `type="radio"` đặt `name` **khác nhau**, trình duyệt cho chọn cả 2 (mất tác dụng chọn 1!).
- **⚠️ Nhầm `for` gắn với `name`:** Thuộc tính `for` của `<label>` phải trùng khít với **`id`** của `<input>` (không phải `name`).

## ⚡ Ghi nhớ trong 30 giây
1. **`radio`** (trùng `name`) = chọn 1 · **`checkbox`** = chọn nhiều · **`password`** = ẩn kí tự.
2. **`<label for="A">`** luôn khớp với **`id="A"`**.
3. Nhập văn bản nhiều dòng dùng **`<textarea>`**; danh sách thả xuống dùng **`<select>` + `<option>`**.$MD$,
    12, 25, 4, true, true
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
      v_12f, v_lesson_id, 'mcq', 'biet', 'common',
      $QMD$Để tạo nhóm nút chọn **chỉ cho phép người dùng chọn duy nhất một** phương án (ví dụ giới tính Nam/Nữ), ta dùng loại `<input>` nào?$QMD$,
      '[{"key":"A","text":"type=\"radio\" và đặt cùng giá trị thuộc tính name"},{"key":"B","text":"type=\"checkbox\" và đặt khác giá trị thuộc tính name"},{"key":"C","text":"type=\"text\" và đặt cùng giá trị id"},{"key":"D","text":"type=\"submit\" và đặt cùng value"}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"A"}'::jsonb, $EXP$Các nút `type="radio"` có cùng thuộc tính `name` tạo thành một nhóm loại trừ lẫn nhau, chỉ chọn được 1 phương án.$EXP$);

    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_12f, v_lesson_id, 'mcq', 'biet', 'common',
      $QMD$Thẻ HTML nào dùng để tạo **vùng nhập văn bản nhiều dòng** (như ô nhập nhận xét, ghi chú) trong biểu mẫu?$QMD$,
      '[{"key":"A","text":"<textarea>"},{"key":"B","text":"<select>"},{"key":"C","text":"<label>"},{"key":"D","text":"<input type=\"password\">"}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"A"}'::jsonb, $EXP$`<textarea>` tạo khung nhập văn bản nhiều dòng; `<input type="text">` chỉ nhập 1 dòng.$EXP$);

    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_12f, v_lesson_id, 'true_false_group', 'hieu', 'common',
      $QMD$Xét đoạn mã HTML biểu mẫu:
```html
<input type="checkbox" id="tin" name="mon">
<label for="tin">Tin học</label>
```$QMD$,
      '[{"key":"a","text":"Khi bấm vào chữ \"Tin học\", ô kiểm phía trước cũng được đánh dấu chọn."},{"key":"b","text":"Người dùng có thể chọn đồng thời nhiều ô có kiểu type=\"checkbox\"."},{"key":"c","text":"Thuộc tính for của <label> phải khớp với thuộc tính name của <input> chứ không phải id."},{"key":"d","text":"Thẻ <input type=\"password\"> sẽ che dấu kí tự người dùng gõ vào."}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"a":true,"b":true,"c":false,"d":true}'::jsonb, $EXP$- **a, b, d) Đúng.**
- **c) Sai:** Thuộc tính `for` của `<label>` liên kết qua **`id`** của `<input>`.$EXP$);

  END IF;

  -- [12-F] Bài 5. Giới thiệu CSS, 3 cách nhúng CSS và Định dạng Văn bản – Màu sắc
  INSERT INTO public.lessons (topic_id, title, slug, summary, content_md, estimated_minutes, xp_reward, order_index, is_published, is_key_lesson)
  VALUES (
    v_12f,
    'Bài 5. Giới thiệu CSS, 3 cách nhúng CSS và Định dạng Văn bản – Màu sắc',
    'bai-5-gioi-thieu-css-va-dinh-dang-van-ban',
    'Bảng phân biệt Inline / Internal / External CSS và bộ thuộc tính định dạng phông chữ, màu sắc, căn lề hay ra nhất trong đề thi.',
    $MD$## 🎯 Mục tiêu bài học
- Phân biệt rõ **3 cách áp dụng CSS** vào HTML (**Inline, Internal, External**).
- Viết chuẩn cú pháp CSS và thuộc các thuộc tính định dạng **màu chữ, màu nền, phông chữ, căn lề**.

## 📊 Khối 1: So sánh 3 cách gắn CSS vào trang web
| Cách nhúng CSS | Vị trí viết | Cú pháp mẫu | Khi nào dùng? |
| :--- | :--- | :--- | :--- |
| **1. Inline CSS** | Thuộc tính `style` ngay trong thẻ mở | `<p style="color: red;">Chào</p>` | Định dạng nhanh **1 phần tử duy nhất** (độ ưu tiên cao nhất) |
| **2. Internal CSS** | Trong cặp thẻ `<style>...</style>` đặt ở `<head>` | `<style> p { color: blue; } </style>` | Định dạng riêng cho **1 trang HTML** |
| **3. External CSS** | Tệp `.css` riêng, liên kết bằng `<link>` ở `<head>` | `<link rel="stylesheet" href="style.css">` | **Khuyên dùng** cho nhiều trang web dùng chung 1 giao diện |

## 💻 Khối 2: Cú pháp & Thuộc tính văn bản – màu sắc chuẩn
```css
/* Cú pháp: bộ_chọn { thuộc_tính: giá_trị; } */
h1 {
  color: #1e3a8a;              /* Màu chữ (tên màu / mã HEX / rgb) */
  background-color: #fef3c7;   /* Màu nền */
  font-family: Arial, sans-serif; /* Phông chữ */
  font-size: 24px;             /* Cỡ chữ */
  font-weight: bold;           /* Độ đậm: normal | bold */
  font-style: italic;          /* Kiểu nghiêng: normal | italic */
  text-align: center;          /* Căn lề: left | center | right | justify */
  text-decoration: none;       /* Gạch chân: underline | none */
}
```

## 💡 Ví dụ minh họa
```html
<head>
  <style>
    h2 { color: #1d4ed8; text-align: center; }   /* Tiêu đề màu xanh dương, căn giữa */
    p  { font-size: 16px; font-style: italic; }  /* Chữ cỡ 16px, in nghiêng */
  </style>
</head>
<body>
  <h2>Ôn thi Tốt nghiệp Tin học 12</h2>
  <p style="color: red;">Đoạn này chữ màu đỏ vì Inline CSS ưu tiên cao hơn Internal CSS!</p>
</body>
```

## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Nhầm `color` với `font-color` / `text-color`:** CSS **CHỈ** dùng **`color`** để chỉnh màu chữ (không có `font-color`).
- **⚠️ Nhầm cách liên kết External CSS:** Dùng **`<link rel="stylesheet" href="style.css">`** trong `<head>` (không dùng `src=` và không dùng thẻ `<a>`).
- **⚠️ Nhầm `font-style: italic` với `font-weight: bold`:** `style` = nghiêng; `weight` = đậm.

## ⚡ Ghi nhớ trong 30 giây
1. **3 cách nhúng:** Inline (`style="..."`) · Internal (`<style>`) · External (`<link rel="stylesheet" href="...">`).
2. **Màu chữ = `color`** · **Màu nền = `background-color`** · **Đậm = `font-weight: bold`** · **Nghiêng = `font-style: italic`**.
3. Cuối mỗi khai báo thuộc tính CSS ngăn cách bằng dấu chấm phẩy **`;`**.$MD$,
    12, 25, 5, true, true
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
      v_12f, v_lesson_id, 'mcq', 'biet', 'common',
      $QMD$Câu lệnh HTML nào dùng để liên kết một tệp **External CSS** có tên `main.css` vào bên trong thẻ `<head>`?$QMD$,
      '[{"key":"A","text":"<link rel=\"stylesheet\" href=\"main.css\">"},{"key":"B","text":"<style src=\"main.css\"></style>"},{"key":"C","text":"<a href=\"main.css\">CSS</a>"},{"key":"D","text":"<css link=\"main.css\">"}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"A"}'::jsonb, $EXP$External CSS được liên kết bằng thẻ `<link rel="stylesheet" href="tên_tệp.css">` đặt trong `<head>`.$EXP$);

    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_12f, v_lesson_id, 'mcq', 'biet', 'common',
      $QMD$Trong CSS, khai báo nào đặt **chữ in đậm** và **căn giữa** cho đoạn văn bản?$QMD$,
      '[{"key":"A","text":"font-weight: bold; text-align: center;"},{"key":"B","text":"font-style: bold; align: center;"},{"key":"C","text":"text-bold: true; center: true;"},{"key":"D","text":"weight: bold; font-align: middle;"}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"A"}'::jsonb, $EXP$`font-weight: bold` đặt chữ đậm; `text-align: center` căn giữa văn bản.$EXP$);

    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_12f, v_lesson_id, 'true_false_group', 'hieu', 'common',
      $QMD$Xét khai báo CSS: `p, h1 { color: blue; font-style: italic; }`$QMD$,
      '[{"key":"a","text":"Quy tắc áp dụng đồng thời cho tất cả các thẻ <p> và thẻ <h1>."},{"key":"b","text":"Chữ của các phần tử này sẽ hiển thị màu xanh dương và in nghiêng."},{"key":"c","text":"Khai báo trên sẽ đổi màu nền của trang web thành màu xanh dương."},{"key":"d","text":"External CSS giúp áp dụng thống nhất một bộ định dạng cho nhiều trang HTML khác nhau."}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"a":true,"b":true,"c":false,"d":true}'::jsonb, $EXP$- **a, b, d) Đúng.**
- **c) Sai:** `color` đổi **màu chữ**, muốn đổi màu nền phải dùng `background-color`.$EXP$);

  END IF;

  -- [12-F] Bài 6. Bộ chọn CSS, Độ ưu tiên, Lớp giả và Mô hình hộp (Box Model)
  INSERT INTO public.lessons (topic_id, title, slug, summary, content_md, estimated_minutes, xp_reward, order_index, is_published, is_key_lesson)
  VALUES (
    v_12f,
    'Bài 6. Bộ chọn CSS, Độ ưu tiên, Lớp giả và Mô hình hộp (Box Model)',
    'bai-2-dinh-dang-css-bo-chon-box-model',
    'Infographic Mô hình hộp Box Model + Tháp độ ưu tiên bộ chọn (!important > Inline > #id > .class > thẻ) và lớp giả :hover/:focus.',
    $MD$## 🎯 Mục tiêu bài học
- Sử dụng thành thạo các bộ chọn: **thẻ**, **`.class`**, **`#id`**, **tổ hợp (`p, h1` vs `div p`)** và **lớp giả (`:hover`, `:focus`, `:active`)**.
- Nắm chắc **Tháp độ ưu tiên CSS** và cấu tạo 4 lớp của **Mô hình hộp (Box Model)**.

## 🗺️ Infographic Mô hình hộp & Tháp độ ưu tiên CSS
![Infographic Mô hình hộp CSS Box Model và Tháp độ ưu tiên bộ chọn CSS](/infographics/infographic-css-box-model.jpg)

## 📊 Khối 1: Bảng tra nhanh Bộ chọn & Lớp giả CSS
| Bộ chọn | Kí hiệu | Ý nghĩa | Độ ưu tiên |
| :--- | :--- | :--- | :---: |
| **Inline style** | `style="..."` | Gắn trực tiếp trên thẻ HTML | Cao nhất (sau `!important`) |
| **ID** | `#tieu-de` | Chọn phần tử có `id="tieu-de"` (duy nhất 1 phần tử) | Rất cao (100) |
| **Class** | `.noi-bat` | Chọn mọi phần tử có `class="noi-bat"` (1 thẻ có thể mang nhiều class) | Trung bình (10) |
| **Lớp giả** | `a:hover`, `input:focus` | Trạng thái khi di chuột vào (`:hover`), đang chọn ô nhập (`:focus`), đang nhấn (`:active`) | Trung bình (10) |
| **Phần tử (Tag)** | `p`, `h1` | Chọn tất cả thẻ cùng tên | Thấp (1) |
| **Nhóm vs Con cháu** | `p, h1` vs `div p` | `p, h1`: cả `p` và `h1` · `div p`: thẻ `p` nằm bên trong `div` | Tính theo từng thành phần |

## 💻 Khối 2: Mô hình hộp (Box Model) từ trong ra ngoài
```css
.card {
  width: 300px;               /* 1. Content: Vùng chứa nội dung */
  padding: 16px;              /* 2. Padding: Khoảng đệm TRONG viền */
  border: 2px solid #2563eb;  /* 3. Border:  Đường viền hộp */
  margin: 20px;               /* 4. Margin:  Lề NGOÀI tách các hộp với nhau */
}
.card:hover {
  background-color: #eff6ff;  /* Đổi nền khi di chuột vào */
}
```

## 💡 Ví dụ minh họa
- **Bài toán tính độ ưu tiên CSS (rất hay gặp trong đề thi):**
```html
<style>
  p { color: black; }          /* Độ ưu tiên: 1 (Thẻ) */
  .chu-xanh { color: blue; }   /* Độ ưu tiên: 10 (Class) */
  #dac-biet { color: green; }  /* Độ ưu tiên: 100 (ID) → THẮNG! */
</style>
<p id="dac-biet" class="chu-xanh">Dòng chữ này có màu gì?</p>
```
→ Kết quả hiển thị màu **xanh lá (`green`)** vì bộ chọn ID `#dac-biet` ưu tiên cao hơn `.class` và thẻ `p`.

## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Nhầm `padding` và `margin`:** **`padding`** nằm **bên trong** đường viền (đẩy chữ khỏi viền); **`margin`** nằm **bên ngoài** đường viền (tạo khoảng cách giữa hai phần tử).
- **⚠️ Nhầm `.` (class) và `#` (id):** **Dấu chấm `.`** = `class` (dùng lại nhiều lần); **Dấu thăng `#`** = `id` (duy nhất).
- **⚠️ Trạng thái `display: none` vs `visibility: hidden`:** `display: none` xóa khỏi bố cục (không chiếm chỗ); `visibility: hidden` làm tàng hình nhưng **vẫn chiếm chỗ**.

## ⚡ Ghi nhớ trong 30 giây
1. **Box Model từ trong ra ngoài:** `Content` → `Padding` → `Border` → `Margin`.
2. **Tháp ưu tiên:** `!important` > Inline > `#id` > `.class` / `:hover` > thẻ (`p`, `h1`); cùng mức ưu tiên thì **quy tắc viết sau thắng**.
3. Một phần tử HTML có thể gắn **nhiều `class`** (cách nhau bằng dấu cách), nhưng chỉ nên có **1 `id` duy nhất**.$MD$,
    15, 30, 6, true, true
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

  -- [12-G] Bài 1. Nhóm nghề Dịch vụ trong ngành CNTT (Sửa chữa & Bảo trì máy tính)
  INSERT INTO public.lessons (topic_id, title, slug, summary, content_md, estimated_minutes, xp_reward, order_index, is_published, is_key_lesson)
  VALUES (
    v_12g,
    'Bài 1. Nhóm nghề Dịch vụ trong ngành CNTT (Sửa chữa & Bảo trì máy tính)',
    'bai-1-nhom-nghe-dich-vu-va-quan-tri-cntt',
    'Infographic 2 trụ cột nghề CNTT, khối mô tả công việc, yêu cầu kiến thức – kĩ năng và cơ hội việc làm của Kĩ thuật viên sửa chữa, bảo trì máy tính.',
    $MD$## 🎯 Mục tiêu bài học
- Nêu rõ công việc chính của nghề **Sửa chữa và bảo trì máy tính** (nhóm nghề Dịch vụ).
- Xác định yêu cầu kiến thức, kĩ năng mềm, ngành đào tạo liên quan và nhu cầu nhân lực.

## 🗺️ Infographic 2 nhóm nghề cốt lõi trong Tin học 12
![Infographic Hai trụ cột nghề nghiệp CNTT: Nhóm nghề Dịch vụ và Nhóm nghề Quản trị](/infographics/infographic-it-careers.jpg)

## 📊 Khối kiến thức: Nghề Sửa chữa & Bảo trì máy tính (Nhóm Dịch vụ)
| Yếu tố hướng nghiệp | Nội dung trọng tâm |
| :--- | :--- |
| **Công việc chính** | • **Phần cứng:** Lắp đặt, thay thế linh kiện (RAM, SSD, nguồn...), vệ sinh, chẩn đoán lỗi thiết bị.<br>• **Phần mềm:** Cài đặt/cập nhật hệ điều hành, trình điều khiển (driver), diệt virus, sao lưu dữ liệu.<br>• **Hỗ trợ người dùng (Helpdesk):** Tư vấn cấu hình, hướng dẫn sử dụng, khắc phục sự cố máy trạm. |
| **Kiến thức & Kĩ năng** | Hiểu cấu trúc máy tính, hệ điều hành, mạng cơ bản; **kĩ năng giao tiếp**, lắng nghe, chẩn đoán sự cố và tự cập nhật công nghệ mới. |
| **Ngành học liên quan** | Kĩ thuật sửa chữa lắp ráp máy tính (Cao đẳng/Trung cấp nghề), Công nghệ kĩ thuật máy tính, Công nghệ thông tin. |
| **Nhu cầu nhân lực** | Ổn định và cao tại doanh nghiệp, trường học, bệnh viện, trung tâm bảo hành nhờ số lượng thiết bị số ngày càng lớn. |

## 💡 Ví dụ minh họa
- **Tình huống thực tế của Kĩ thuật viên bảo trì máy tính:** Máy tính phòng kế toán khởi động chậm và báo lỗi thiếu bộ nhớ. Kĩ thuật viên kiểm tra phần cứng → nâng cấp ổ cứng HDD lên **SSD**, nâng cấp **RAM**, cài lại hệ điều hành, sao lưu dữ liệu và hướng dẫn nhân viên cách sử dụng an toàn.

## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Nhầm việc của Kĩ thuật viên sửa chữa với Kĩ sư quản trị mạng:** Kĩ thuật viên sửa chữa tập trung vào **máy tính cá nhân, linh kiện, cài phần mềm & hỗ trợ người dùng**; còn thiết kế hạ tầng mạng, tường lửa, bảo mật hệ thống lớn thuộc **Nhóm nghề Quản trị**.

## ⚡ Ghi nhớ trong 30 giây
1. **Nhóm Dịch vụ** = Sửa chữa, bảo trì phần cứng + cài đặt phần mềm + hỗ trợ khách hàng.
2. Không chỉ cần giỏi kĩ thuật mà còn cần **kĩ năng giao tiếp và tư vấn khách hàng**.$MD$,
    10, 25, 1, true, true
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

  -- [12-G] Bài 2. Nhóm nghề Quản trị trong ngành CNTT (Mạng, Hệ thống & An toàn thông tin)
  INSERT INTO public.lessons (topic_id, title, slug, summary, content_md, estimated_minutes, xp_reward, order_index, is_published, is_key_lesson)
  VALUES (
    v_12g,
    'Bài 2. Nhóm nghề Quản trị trong ngành CNTT (Mạng, Hệ thống & An toàn thông tin)',
    'bai-2-nhom-nghe-quan-tri-cntt',
    'Bảng phân biệt 3 nghề Quản trị trọng điểm: Quản trị mạng, Bảo mật hệ thống thông tin và Quản trị – bảo trì hệ thống, cùng cách tra cứu thông tin hướng nghiệp.',
    $MD$## 🎯 Mục tiêu bài học
- Phân biệt rõ công việc của **Quản trị mạng**, **Bảo mật hệ thống thông tin** và **Quản trị & bảo trì hệ thống**.
- Biết cách tự tìm kiếm, đánh giá thông tin hướng nghiệp và chứng chỉ CNTT uy tín.

## 📊 Bảng đối chiếu 3 vị trí thuộc Nhóm nghề Quản trị
| Vị trí nghề nghiệp | Công việc cốt lõi | Ngành đào tạo liên quan |
| :--- | :--- | :--- |
| **Quản trị mạng** | Thiết kế, cấu hình thiết bị mạng (Router, Switch), phân quyền truy cập, giám sát hiệu năng và xử lí sự cố đường truyền | Mạng máy tính và Truyền thông dữ liệu |
| **Bảo mật hệ thống thông tin** | Thiết lập tường lửa, mã hóa, kiểm tra lỗ hổng, phát hiện và ứng phó tấn công mạng, tuân thủ luật an ninh mạng | An toàn thông tin (An ninh mạng) |
| **Quản trị & Bảo trì hệ thống** | Vận hành máy chủ (Server), hệ CSDL, sao lưu phục hồi dữ liệu, đảm bảo hệ thống thông tin hoạt động 24/7 | Hệ thống thông tin, Công nghệ thông tin |

## 💡 Kĩ năng tra cứu hướng nghiệp thông minh
- Tra cứu **chương trình đào tạo** (chuẩn đầu ra, tổ hợp xét tuyển) trên cổng thông tin các trường ĐH/CĐ uy tín.
- Đọc **tin tuyển dụng thực tế** để biết yêu cầu chứng chỉ (CCNA, CompTIA, AWS...) và kĩ năng ngoại ngữ.
- Giao lưu trao đổi qua các kênh truyền thông số đáng tin cậy với thầy cô, cựu học sinh, chuyên gia.

## 💡 Ví dụ minh họa
- **Phân vai xử lí sự cố tại doanh nghiệp:**
  - *Đứt kết nối mạng giữa 2 tầng lầu, cần cấu hình lại Router/Switch* → **Kĩ sư Quản trị mạng**.
  - *Phát hiện dấu hiệu truy cập trái phép, tấn công mã độc đòi tiền chuộc* → **Chuyên viên Bảo mật hệ thống thông tin**.
  - *Máy chủ CSDL quá tải, cần sao lưu và phục hồi dữ liệu* → **Quản trị & Bảo trì hệ thống**.

## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Nhầm "Quản trị mạng phải tự lập trình ứng dụng di động / thiết kế web thương mại":** Sai! Quản trị mạng tập trung **vận hành, phân quyền, bảo vệ và khắc phục sự cố hạ tầng mạng**.

## ⚡ Ghi nhớ trong 30 giây
1. **Nhóm Quản trị gồm 3 nhánh lớn:** Quản trị mạng · Bảo mật HTTT · Quản trị & bảo trì hệ thống.
2. Chuyển đổi số làm **nhu cầu nhân lực Quản trị và An toàn thông tin tăng rất mạnh**.
3. Khi chọn chứng chỉ CNTT, quan trọng nhất là **mức độ công nhận của nhà tuyển dụng**, lộ trình học và chi phí.$MD$,
    10, 25, 2, true, false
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
      v_12g, v_lesson_id, 'mcq', 'biet', 'common',
      $QMD$Công việc nào sau đây **KHÔNG** thuộc nhiệm vụ chính của kĩ sư quản trị mạng?$QMD$,
      '[{"key":"A","text":"Quản lí thiết bị mạng và vận hành hạ tầng mạng ổn định."},{"key":"B","text":"Lập trình viết trò chơi giải trí trên điện thoại di động."},{"key":"C","text":"Bảo vệ mạng trước các nguy cơ tấn công và truy cập trái phép."},{"key":"D","text":"Phân quyền truy cập và khắc phục sự cố kết nối mạng."}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"B"}'::jsonb, $EXP$Lập trình trò chơi di động thuộc nhóm nghề phát triển phần mềm, không phải nhiệm vụ của kĩ sư quản trị mạng.$EXP$);

    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_12g, v_lesson_id, 'mcq', 'biet', 'common',
      $QMD$Ngành học đại học nào gắn trực tiếp nhất với công việc **phát hiện lỗ hổng, phòng chống tấn công mạng và bảo vệ dữ liệu tổ chức**?$QMD$,
      '[{"key":"A","text":"An toàn thông tin"},{"key":"B","text":"Thiết kế đồ họa"},{"key":"C","text":"Sư phạm Mĩ thuật"},{"key":"D","text":"Kế toán doanh nghiệp"}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"A"}'::jsonb, $EXP$Ngành An toàn thông tin đào tạo chuyên sâu về bảo mật mạng, mã hóa, kiểm thử xâm nhập và ứng phó sự cố an ninh mạng.$EXP$);

    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_12g, v_lesson_id, 'true_false_group', 'hieu', 'common',
      $QMD$Xét các nhận định về nhóm nghề Quản trị trong ngành CNTT:$QMD$,
      '[{"key":"a","text":"Quản trị và bảo trì hệ thống chịu trách nhiệm vận hành máy chủ, sao lưu và đảm bảo hệ thống thông tin hoạt động liên tục."},{"key":"b","text":"Người làm bảo mật hệ thống thông tin cần hiểu biết về mạng máy tính, pháp luật an ninh mạng và quản lí rủi ro."},{"key":"c","text":"Kĩ sư quản trị mạng chỉ cần học xong đại học một lần và không bao giờ cần cập nhật công nghệ mới."},{"key":"d","text":"Đọc mô tả công việc trên các trang tuyển dụng uy tín giúp học sinh hiểu yêu cầu thực tế của nghề."}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"a":true,"b":true,"c":false,"d":true}'::jsonb, $EXP$- **a, b, d) Đúng.**
- **c) Sai:** Công nghệ mạng và an ninh mạng thay đổi liên tục nên người làm nghề phải học tập suốt đời.$EXP$);

  END IF;

  -- [12-F-ICT] Bài 1 (ICT). Bố cục Website, Thanh điều hướng và Tạo trang con bằng phần mềm
  INSERT INTO public.lessons (topic_id, title, slug, summary, content_md, estimated_minutes, xp_reward, order_index, is_published, is_key_lesson)
  VALUES (
    v_12f_ict,
    'Bài 1 (ICT). Bố cục Website, Thanh điều hướng và Tạo trang con bằng phần mềm',
    'bai-1-ict-phan-mem-tao-trang-web',
    'Quy trình thiết kế website bằng Mobirise / Google Sites, cấu trúc 4 vùng Header – Nav – Main – Footer và quản lí trang con.',
    $MD$## 🎯 Mục tiêu bài học
- Nắm quy trình chuẩn thiết kế website bằng phần mềm kéo – thả (**Mobirise, Google Sites**).
- Tổ chức hợp lí cấu trúc **Header – Thanh điều hướng (Menu) – Nội dung chính – Chân trang (Footer)** và hệ thống **trang con**.

## 🗺️ Sơ đồ bố cục chuẩn & Quy trình 4 bước tạo Website
![Infographic Bố cục trang web chuẩn HTML5 gồm Header, Nav, Main Content và Footer](/infographics/infographic-html-dom.jpg)

```text
  [1. Lập kế hoạch]   ──► [2. Dựng khung]     ──► [3. Thêm nội dung]   ──► [4. Kiểm tra & Xuất bản]
  • Mục tiêu trang        • Chọn Theme đồng bộ    • Khối văn bản, ảnh      • Xem trước PC & Mobile
  • Sơ đồ trang con       • Header + Logo         • Bộ sưu tập, video      • Kiểm tra mọi liên kết
  • Chuẩn bị ảnh/bài      • Menu + Footer chung   • Biểu mẫu liên hệ       • Publish lên Internet
```

## 📊 So sánh nhanh 2 công cụ phổ biến
| Tiêu chí | Mobirise (Ngoại tuyến) | Google Sites (Trực tuyến) |
| :--- | :--- | :--- |
| **Cách vận hành** | Cài trên máy tính, kéo thả các khối (Block) | Chạy ngay trên trình duyệt web, lưu trên Google Drive |
| **Xuất bản** | Xuất ra thư mục tĩnh (`index.html` + `assets/`) rồi tải lên hosting | Bấm **Publish** là có đường link công khai ngay |
| **Điểm chung** | Không cần tự gõ toàn bộ HTML/CSS, tự động tối ưu giao diện điện thoại (Responsive) | |

## 💡 Ví dụ minh họa
- **Sơ đồ website Câu lạc bộ Tin học (4 trang con):**
  - **Trang chủ (`index.html`):** Banner giới thiệu + 3 bài viết nổi bật.
  - **Giới thiệu:** Mục tiêu CLB, danh sách thành viên.
  - **Hoạt động:** Bộ sưu tập ảnh cuộc thi lập trình.
  - **Liên hệ:** Biểu mẫu đăng kí + bản đồ trường.
  - Thanh điều hướng đặt cố định ở **Header** của cả 4 trang để chuyển qua lại bằng 1 cú nhấp.

## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Chỉ đặt Thanh điều hướng (Menu) ở Trang chủ:** Sai! Menu cần hiển thị **nhất quán ở tất cả các trang con** để người xem chuyển trang dễ dàng.
- **⚠️ Nghĩ phần mềm tạo web bắt buộc phải viết toàn bộ code CSS bằng tay:** Sai! Phần mềm cung cấp sẵn **Theme** và **khối mẫu (Block)** kéo thả.

## ⚡ Ghi nhớ trong 30 giây
1. **4 vùng chuẩn:** Header (Logo/Banner) · Nav (Menu chuyển trang) · Main (Nội dung) · Footer (Bản quyền/Liên hệ).
2. Luôn lập **sơ đồ trang con (Sitemap)** và chuẩn bị tư liệu trước khi kéo thả giao diện.$MD$,
    12, 25, 1, true, true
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

  -- [12-F-ICT] Bài 2 (ICT). Chèn Đa phương tiện, Biểu mẫu và Xuất bản Website
  INSERT INTO public.lessons (topic_id, title, slug, summary, content_md, estimated_minutes, xp_reward, order_index, is_published, is_key_lesson)
  VALUES (
    v_12f_ict,
    'Bài 2 (ICT). Chèn Đa phương tiện, Biểu mẫu và Xuất bản Website',
    'bai-2-ict-da-phuong-tien-bieu-mau-xuat-ban-web',
    'Khối hướng dẫn chèn bộ sưu tập ảnh, nhúng video YouTube/Google Maps, biểu mẫu đăng kí và kiểm tra Responsive trước khi xuất bản.',
    $MD$## 🎯 Mục tiêu bài học
- Chọn đúng thành phần chèn **ảnh, bộ sưu tập (Gallery/Carousel), video, bản đồ và biểu mẫu (Form)**.
- Thực hiện kiểm tra đa thiết bị (**Preview**) và **xuất bản (Publish)** trang web đúng quy trình, tuân thủ bản quyền.

## 📊 Khối kiến thức: Chọn đúng thành phần cho từng nhu cầu thực tế
| Nhu cầu trên trang web | Thành phần nên dùng trong phần mềm tạo web | Lưu ý quan trọng |
| :--- | :--- | :--- |
| Trưng bày nhiều ảnh hoạt động đẹp mắt | **Bộ sưu tập ảnh (Gallery / Image Carousel)** | Tối ưu dung lượng ảnh, tôn trọng bản quyền/ghi nguồn |
| Chèn video giới thiệu trường/CLB | **Nhúng liên kết YouTube (URL / Embed)** | Giúp web nhẹ, tải nhanh hơn so với tải tệp video nặng lên web |
| Thu thập đăng kí CLB / Góp ý | **Biểu mẫu (Form / Google Forms)** | Đặt ở trang Liên hệ hoặc khu vực nội dung chính (không nhét chật vào chân trang) |
| Chỉ đường tới trường / cửa hàng | **Nhúng Bản đồ (Google Maps)** | Cho phép phóng to, thu nhỏ, xem chỉ đường trực tiếp |
| Kiểm tra trước khi công khai | **Xem trước (Preview)** trên PC, Tablet, Mobile | Soát lỗi chính tả, vỡ khung, liên kết hỏng |

## 💡 Ví dụ minh họa
- **Tình huống tối ưu trang web du lịch địa phương:**
  - Có 15 ảnh danh lam thắng cảnh → dùng **Băng chuyền ảnh (Image Carousel / Gallery)** thay vì xếp 15 ảnh khổng lồ dọc trang.
  - Có video giới thiệu 5 phút trên YouTube → **dán đường link YouTube (Embed)** giúp trang web tải dưới 2 giây.
  - Bấm **Preview (Mobile & Desktop)** kiểm tra không vỡ khung → bấm **Publish** lấy đường dẫn chia sẻ.

## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Nhầm cách chia sẻ website duy nhất là gửi tệp `.html` qua email:** Sai! Cần **xuất bản (Publish)** lên máy chủ lưu trữ (Google Sites, GitHub Pages, Vercel...) để mọi người truy cập qua đường dẫn URL.
- **⚠️ Cho rằng mọi ảnh trên web đều phải tự chụp 100%:** Sai! Có thể dùng ảnh có giấy phép mở (Creative Commons) hoặc có xin phép và ghi nguồn đầy đủ.

## ⚡ Ghi nhớ trong 30 giây
1. Video nên **nhúng qua URL YouTube** thay vì tải tệp nặng; đăng kí/liên hệ dùng **Biểu mẫu (Form)**.
2. Trước khi **Publish**, bắt buộc **Preview** trên cả màn hình máy tính và điện thoại.
3. Khi xuất bản ra máy cục bộ (Mobirise), tệp trang chủ mặc định tên là **`index.html`**.$MD$,
    12, 25, 2, true, false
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
      v_12f_ict, v_lesson_id, 'mcq', 'biet', 'ict',
      $QMD$Trong phần mềm tạo trang web, để thu thập thông tin học sinh đăng kí tham gia Câu lạc bộ Tin học, ta nên chèn thành phần nào vào trang Liên hệ?$QMD$,
      '[{"key":"A","text":"Biểu mẫu (Form)"},{"key":"B","text":"Đường kẻ phân cách (Divider)"},{"key":"C","text":"Logo chân trang"},{"key":"D","text":"Chú thích bản quyền"}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"A"}'::jsonb, $EXP$Biểu mẫu (Form / Google Forms) cho phép người truy cập nhập thông tin và gửi dữ liệu về cho người quản trị website.$EXP$);

    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_12f_ict, v_lesson_id, 'mcq', 'hieu', 'ict',
      $QMD$Vì sao nên nhúng video giới thiệu từ YouTube bằng liên kết thay vì tải trực tiếp tệp video dung lượng 500 MB lên thư mục trang web?$QMD$,
      '[{"key":"A","text":"Giúp trang web nhẹ hơn, tải nhanh hơn và tiết kiệm dung lượng lưu trữ."},{"key":"B","text":"Giúp video phát được ngay cả khi ngắt kết nối Internet."},{"key":"C","text":"Vì trang web không thể hiển thị hình ảnh."},{"key":"D","text":"Để bỏ qua mọi quy định về bản quyền."}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"A"}'::jsonb, $EXP$Nhúng video từ YouTube tận dụng hạ tầng truyền phát của YouTube, giảm tải băng thông và dung lượng cho website.$EXP$);

    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_12f_ict, v_lesson_id, 'true_false_group', 'hieu', 'ict',
      $QMD$Xét quy trình hoàn thiện và xuất bản website giới thiệu câu lạc bộ bằng phần mềm tạo web:$QMD$,
      '[{"key":"a","text":"Nên dùng chế độ Xem trước (Preview) trên cả máy tính và điện thoại trước khi xuất bản."},{"key":"b","text":"Khi xuất bản trang web tĩnh ra máy tính bằng Mobirise, tệp trang chủ mặc định là index.html."},{"key":"c","text":"Cách duy nhất để chia sẻ website cho mọi người xem là nén thư mục thành tệp ZIP gửi qua email."},{"key":"d","text":"Sử dụng hình ảnh của tác giả khác cần tuân thủ bản quyền và ghi nguồn rõ ràng."}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"a":true,"b":true,"c":false,"d":true}'::jsonb, $EXP$- **a, b, d) Đúng.**
- **c) Sai:** Website được xuất bản lên máy chủ lưu trữ (hosting/Google Sites) để mọi người truy cập qua địa chỉ URL.$EXP$);

  END IF;

  -- [12-F-CS] Bài 1 (CS). Học máy (Machine Learning): Có giám sát & Không giám sát
  INSERT INTO public.lessons (topic_id, title, slug, summary, content_md, estimated_minutes, xp_reward, order_index, is_published, is_key_lesson)
  VALUES (
    v_12f_cs,
    'Bài 1 (CS). Học máy (Machine Learning): Có giám sát & Không giám sát',
    'bai-1-cs-hoc-may-va-khoa-hoc-du-lieu',
    'Infographic quan hệ AI – ML – DL, quy trình 4 bước huấn luyện mô hình học máy và bảng so sánh Học có giám sát vs Học không giám sát.',
    $MD$## 🎯 Mục tiêu bài học
- Phân biệt rõ quan hệ bao hàm **AI ⊃ Học máy (ML) ⊃ Học sâu (DL)**.
- Nắm quy trình **4 bước huấn luyện mô hình Học máy**.
- Phân biệt chính xác **Học có giám sát (Supervised)** và **Học không giám sát (Unsupervised)** qua ví dụ thực tế.

## 🗺️ Infographic AI – Học máy – Học sâu & 2 Phương pháp học
![Infographic Mối quan hệ AI – Học máy – Học sâu và phân biệt Học có giám sát với Không giám sát](/infographics/infographic-ml-datascience.jpg)

```text
  QUY TRÌNH 4 BƯỚC HỌC MÁY:
  [1. Thu thập & Chuẩn bị dữ liệu] ─► [2. Huấn luyện mô hình] ─► [3. Đánh giá (Test)] ─► [4. Triển khai]
```

## 📊 Bảng đối chiếu: Học có giám sát vs Học không giám sát
| Tiêu chí | Học có giám sát (Supervised Learning) | Học không giám sát (Unsupervised Learning) |
| :--- | :--- | :--- |
| **Dữ liệu huấn luyện** | **Có nhãn (đáp án sẵn)** do con người/hệ thống gắn | **Không có nhãn** |
| **2 bài toán tiêu biểu** | • **Phân loại (Classification):** Lọc thư rác (Spam/Thường), chẩn đoán bệnh<br>• **Hồi quy (Regression):** Dự đoán giá nhà, nhiệt độ | • **Phân cụm (Clustering):** Gom nhóm khách hàng theo hành vi mua sắm<br>• Phát hiện bất thường |

## 💡 Ví dụ minh họa
- **Phân loại nhanh 2 bài toán thực tế:**
  - *Bài toán 1 (Học có giám sát):* Huấn luyện trên 10 000 email đã đánh nhãn `Spam` / `Bình thường` để lọc thư rác tự động.
  - *Bài toán 2 (Học không giám sát):* Gom 50 000 khách hàng chưa gắn nhãn thành 4 nhóm theo mức chi tiêu và khung giờ mua sắm (Phân cụm).

## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Cho rằng lọc thư rác là học không giám sát:** Sai! Tập email huấn luyện đã được gắn nhãn *Thư rác / Thư thường* → **Học có giám sát**.
- **⚠️ Cho rằng mô hình học máy dự đoán chính xác tuyệt đối 100%:** Sai! Mô hình học máy hoạt động theo xác suất và phụ thuộc chất lượng dữ liệu, luôn có sai số nhất định.

## ⚡ Ghi nhớ trong 30 giây
1. **Có nhãn** → Học có giám sát (Phân loại / Hồi quy); **Không nhãn** → Học không giám sát (Phân cụm).
2. **Bước 1** của mọi dự án Học máy luôn là **Thu thập và chuẩn bị dữ liệu**.$MD$,
    12, 25, 1, true, true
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

  -- [12-F-CS] Bài 2 (CS). Khoa học dữ liệu, Big Data 5V và Vai trò của máy tính
  INSERT INTO public.lessons (topic_id, title, slug, summary, content_md, estimated_minutes, xp_reward, order_index, is_published, is_key_lesson)
  VALUES (
    v_12f_cs,
    'Bài 2 (CS). Khoa học dữ liệu, Big Data 5V và Vai trò của máy tính',
    'bai-2-cs-khoa-hoc-du-lieu',
    'Sơ đồ 3 trụ cột Khoa học dữ liệu, 5 đặc trưng 5V của Dữ liệu lớn và vai trò của GPU/TPU, Điện toán đám mây.',
    $MD$## 🎯 Mục tiêu bài học
- Hiểu mục tiêu, **3 nền tảng liên ngành** và quy trình của **Khoa học dữ liệu (Data Science)**.
- Thuộc **5 đặc trưng 5V của Dữ liệu lớn (Big Data)** và vai trò của **máy tính, GPU/TPU, Điện toán đám mây**.

## 🗺️ Sơ đồ Khoa học dữ liệu & 5V của Big Data
```text
        [Toán & Thống kê]  +  [Khoa học máy tính]  +  [Tri thức lĩnh vực]
                                       │
                                       ▼
                     ┌───────────────────────────────────┐
                     │    KHOA HỌC DỮ LIỆU (DATA SCIENCE) │
                     │  Biến dữ liệu thô → Tri thức hữu ích│
                     └───────────────────────────────────┘
```

| 5V của Dữ liệu lớn (Big Data) | Ý nghĩa ngắn gọn |
| :--- | :--- |
| **1. Volume (Khối lượng)** | Lượng dữ liệu khổng lồ (Terabyte, Petabyte...) |
| **2. Velocity (Tốc độ)** | Dữ liệu sinh ra và cần xử lí cực nhanh theo thời gian thực |
| **3. Variety (Đa dạng)** | Đủ định dạng: bảng (có cấu trúc), JSON (bán cấu trúc), ảnh/video/văn bản (phi cấu trúc) |
| **4. Veracity (Độ xác thực)** | Mức độ tin cậy, chính xác, không nhiễu của dữ liệu |
| **5. Value (Giá trị)** | Tri thức và lợi ích thực tế khai thác được từ dữ liệu |

## 💡 Vai trò đột phá của Máy tính trong Khoa học dữ liệu
- **GPU / TPU:** Xử lí **song song** hàng nghìn phép toán ma trận cùng lúc → rút ngắn thời gian phân tích & huấn luyện mô hình.
- **Điện toán đám mây (Cloud):** Lưu trữ và tính toán phân tán linh hoạt trên nhiều máy chủ.
- **Công cụ tiêu biểu:** Python (Pandas, Scikit-learn), Excel (**PivotTable**), SAS, SPSS, Power BI.

## 💡 Ví dụ minh họa
- **Ví dụ thực tế ứng dụng Khoa học dữ liệu:** Sàn thương mại điện tử thu thập hàng triệu lượt xem và giỏ hàng mỗi giờ (**Volume + Velocity**), gồm cả bảng đơn hàng, ảnh sản phẩm và bình luận văn bản (**Variety**), chạy phân tích trên **điện toán đám mây + GPU** để tự động gợi ý đúng món hàng khách đang tìm (**Value**).

## ⚡ Ghi nhớ trong 30 giây
1. **Khoa học dữ liệu** = Toán/Thống kê + Khoa học máy tính + Tri thức chuyên ngành → **Hỗ trợ con người ra quyết định** (không thay thế con người).
2. **Trực quan hóa dữ liệu** = biểu diễn dữ liệu bằng biểu đồ, đồ thị để thấy ngay quy luật.
3. **5V:** Volume – Velocity – Variety – Veracity – Value.$MD$,
    12, 25, 2, true, false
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
      v_12f_cs, v_lesson_id, 'mcq', 'biet', 'cs',
      $QMD$Trong 5 đặc trưng (5V) của Dữ liệu lớn (Big Data), thuật ngữ **Variety** biểu thị đặc điểm nào?$QMD$,
      '[{"key":"A","text":"Sự đa dạng về định dạng và nguồn dữ liệu (bảng, văn bản, ảnh, âm thanh, video)."},{"key":"B","text":"Tốc độ phát sinh dữ liệu rất nhanh."},{"key":"C","text":"Khối lượng dữ liệu cực lớn."},{"key":"D","text":"Giá trị kinh tế của dữ liệu."}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"A"}'::jsonb, $EXP$Variety = Đa dạng (có cấu trúc, bán cấu trúc, phi cấu trúc); Volume = Khối lượng; Velocity = Tốc độ; Value = Giá trị.$EXP$);

    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_12f_cs, v_lesson_id, 'mcq', 'hieu', 'cs',
      $QMD$Mục tiêu cốt lõi của **Khoa học dữ liệu** là gì?$QMD$,
      '[{"key":"A","text":"Khám phá tri thức và trích rút thông tin hữu ích từ dữ liệu để hỗ trợ ra quyết định."},{"key":"B","text":"Thay thế hoàn toàn vai trò ra quyết định của con người."},{"key":"C","text":"Chỉ phục vụ thiết kế giao diện đồ họa tĩnh."},{"key":"D","text":"Thu thập và công khai dữ liệu riêng tư cá nhân."}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"A"}'::jsonb, $EXP$Khoa học dữ liệu khai phá quy luật, trực quan hóa và hỗ trợ con người đưa ra quyết định tối ưu hơn.$EXP$);

    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_12f_cs, v_lesson_id, 'true_false_group', 'hieu', 'cs',
      $QMD$Xét các phát biểu về Khoa học dữ liệu và vai trò của máy tính:$QMD$,
      '[{"key":"a","text":"Khoa học dữ liệu kết hợp Toán – Thống kê, Khoa học máy tính và tri thức lĩnh vực chuyên ngành."},{"key":"b","text":"Bộ xử lí GPU/TPU và thuật toán song song giúp giảm mạnh thời gian xử lí dữ liệu lớn."},{"key":"c","text":"Công cụ PivotTable trong Excel dùng để tổng hợp và phân tích bảng dữ liệu nhanh chóng."},{"key":"d","text":"Trực quan hóa dữ liệu là quá trình mã hóa mật khẩu người dùng thành dãy nhị phân."}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"a":true,"b":true,"c":true,"d":false}'::jsonb, $EXP$- **a, b, c) Đúng.**
- **d) Sai:** Trực quan hóa dữ liệu là biểu diễn dữ liệu qua biểu đồ, đồ thị, hình ảnh để dễ quan sát quy luật.$EXP$);

  END IF;

  -- [12-F-CS] Bài 3 (CS). Kĩ thuật mô phỏng và Phần mềm mô phỏng
  INSERT INTO public.lessons (topic_id, title, slug, summary, content_md, estimated_minutes, xp_reward, order_index, is_published, is_key_lesson)
  VALUES (
    v_12f_cs,
    'Bài 3 (CS). Kĩ thuật mô phỏng và Phần mềm mô phỏng',
    'bai-3-cs-ki-thuat-mo-phong',
    'Khối kiến thức về lợi ích kĩ thuật mô phỏng trong đời sống và bảng tổng hợp các phần mềm mô phỏng điển hình (PhET, Cisco Packet Tracer, Flight Simulator).',
    $MD$## 🎯 Mục tiêu bài học
- Giải thích được **kĩ thuật mô phỏng** và 4 lợi ích cốt lõi khi giải quyết vấn đề thực tế.
- Nêu đúng tên và lĩnh vực ứng dụng của các **phần mềm mô phỏng** quen thuộc.

## 🗺️ Khối 1: Khi nào cần dùng Kĩ thuật mô phỏng?
```text
  Vấn đề thực tế:  Nguy hiểm (phẫu thuật, bay) │ Tốn kém (thử va chạm xe) │ Quá chậm/nhanh (thiên văn, phản ứng)
                                               ▼
  MÔ PHỎNG SỐ:     ✅ An toàn tuyệt đối  ·  ✅ Tiết kiệm chi phí  ·  ✅ Lặp lại vô hạn  ·  ✅ Tùy chỉnh tham số ngay
```

## 📊 Khối 2: Bảng phần mềm mô phỏng tiêu biểu
| Phần mềm / Hệ thống mô phỏng | Lĩnh vực ứng dụng | Lợi ích cụ thể |
| :--- | :--- | :--- |
| **PhET Interactive Simulations** | Giáo dục (Vật lí, Hóa, Sinh, Toán) | Thí nghiệm mạch điện, phản ứng hóa học, quang học an toàn ngay trên trình duyệt |
| **Cisco Packet Tracer** | Mạng máy tính | Thiết kế, cấu hình Router/Switch, quan sát đường đi gói tin không cần mua thiết bị thật |
| **Flight Simulator** | Hàng không | Đào tạo phi công xử lí thời tiết xấu, sự cố động cơ an toàn |
| **Mô phỏng va chạm / Y khoa / Thời tiết** | Công nghiệp, Y tế, Khí tượng | Kiểm tra độ an toàn ô tô, tập phẫu thuật, dự báo đường đi bão |

## 💡 Ví dụ minh họa
- **Ví dụ trong học tập THPT:**
  - Học Vật lí về mạch điện xoay chiều mà sợ chập cháy dụng cụ → Mở **PhET**, lắp bóng đèn, điện trở, pin ảo và tăng giảm hiệu điện thế ngay trên màn hình.
  - Học Tin học về mạng LAN 10 máy + 1 Router → Mở **Cisco Packet Tracer**, kéo thả thiết bị, gán IP `192.168.1.x` và gửi gói tin `ping` kiểm tra thông mạng.

## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Cho rằng mô phỏng luôn thay thế hoàn toàn thực nghiệm thật 100%:** Mô phỏng dựa trên mô hình toán học gần đúng — giúp tối ưu và giảm rủi ro trước khi kiểm chứng ngoài thực tế.

## ⚡ Ghi nhớ trong 30 giây
1. **4 lợi ích vàng của mô phỏng:** An toàn – Tiết kiệm – Lặp lại dễ dàng – Quan sát hiện tượng không thể thấy bằng mắt thường.
2. **PhET** = Thí nghiệm khoa học · **Cisco Packet Tracer** = Mạng máy tính.$MD$,
    10, 25, 3, true, false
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
      v_12f_cs, v_lesson_id, 'mcq', 'biet', 'cs',
      $QMD$Phần mềm mô phỏng **PhET Interactive Simulations** được sử dụng phổ biến trong lĩnh vực nào?$QMD$,
      '[{"key":"A","text":"Mô phỏng thí nghiệm giáo dục các môn Vật lí, Hóa học, Sinh học, Toán học."},{"key":"B","text":"Mô phỏng cấu hình bộ định tuyến Cisco."},{"key":"C","text":"Quản lí kế toán kho hàng."},{"key":"D","text":"Chỉnh sửa ảnh nghệ thuật."}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"A"}'::jsonb, $EXP$PhET chuyên cung cấp các mô phỏng thí nghiệm tương tác cho học sinh và giáo viên môn khoa học tự nhiên.$EXP$);

    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_12f_cs, v_lesson_id, 'mcq', 'biet', 'cs',
      $QMD$Phần mềm **Cisco Packet Tracer** hỗ trợ học sinh mô phỏng hoạt động của hệ thống nào?$QMD$,
      '[{"key":"A","text":"Hệ thống mạng máy tính (Router, Switch, PC, gói tin)."},{"key":"B","text":"Hệ mặt trời và chuyển động hành tinh."},{"key":"C","text":"Cấu trúc phân tử DNA."},{"key":"D","text":"Buồng lái máy bay thương mại."}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"A"}'::jsonb, $EXP$Cisco Packet Tracer là công cụ mô phỏng thiết kế và kiểm thử mạng máy tính rất phổ biến.$EXP$);

    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_12f_cs, v_lesson_id, 'true_false_group', 'hieu', 'cs',
      $QMD$Xét các phát biểu về lợi ích của kĩ thuật mô phỏng:$QMD$,
      '[{"key":"a","text":"Mô phỏng giúp thực hiện các thí nghiệm nguy hiểm hoặc tốn kém một cách an toàn và ít chi phí."},{"key":"b","text":"Người dùng có thể thay đổi các tham số đầu vào và lặp lại thí nghiệm mô phỏng nhiều lần."},{"key":"c","text":"Kĩ thuật mô phỏng chỉ dùng cho giải trí, không áp dụng được trong y tế hay hàng không."},{"key":"d","text":"Mô phỏng thời tiết giúp dự báo đường đi của bão để chủ động phòng tránh thiên tai."}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"a":true,"b":true,"c":false,"d":true}'::jsonb, $EXP$- **a, b, d) Đúng.**
- **c) Sai:** Mô phỏng được ứng dụng sâu rộng trong y tế (mô phỏng phẫu thuật), hàng không (mô phỏng bay), kỹ thuật và giáo dục.$EXP$);

  END IF;

  -- [11-F] Bài 1. CSDL quan hệ, Khóa chính, Khóa ngoài và Toàn vẹn tham chiếu
  INSERT INTO public.lessons (topic_id, title, slug, summary, content_md, estimated_minutes, xp_reward, order_index, is_published, is_key_lesson)
  VALUES (
    v_11f,
    'Bài 1. CSDL quan hệ, Khóa chính, Khóa ngoài và Toàn vẹn tham chiếu',
    'bai-1-csdl-quan-he-khoa-va-sql-co-ban',
    'Infographic sơ đồ ERD 1–N, bảng khái niệm cốt lõi (Bảng, Bản ghi, Trường, Khóa chính, Khóa ngoài) và nguyên tắc toàn vẹn dữ liệu.',
    $MD$## 🎯 Mục tiêu bài học
- Phân biệt rõ **Bảng (Quan hệ)**, **Hàng (Bản ghi / Bộ)**, **Cột (Trường / Thuộc tính)**.
- Xác định đúng **Khóa chính (Primary Key)**, **Khóa ngoài (Foreign Key)** và **Toàn vẹn tham chiếu**.

## 🗺️ Infographic Sơ đồ quan hệ ERD (1 : N) & Luồng xử lí SQL
![Infographic Sơ đồ quan hệ khóa chính – khóa ngoài và thứ tự thực thi câu lệnh SQL](/infographics/infographic-sql-erd.jpg)

## 📊 Bảng thuật ngữ CSDL quan hệ hay hỏi trong đề thi
| Thuật ngữ | Tên gọi khác | Đặc điểm cốt lõi |
| :--- | :--- | :--- |
| **Bảng (Table)** | Quan hệ (Relation) | Lưu dữ liệu về 1 loại đối tượng (vd: `HOCSINH`, `DIEM`) |
| **Hàng (Row)** | **Bản ghi (Record) / Bộ** | Thông tin đầy đủ của **1 cá thể** (1 học sinh) |
| **Cột (Column)** | **Trường (Field) / Thuộc tính** | Lưu 1 đặc trưng cùng kiểu dữ liệu (vd: `HoTen`, `NgaySinh`) |
| **Khóa chính (PK)** | Primary Key | **Duy nhất** (không trùng) và **khác rỗng (`NOT NULL`)** — nhận diện duy nhất mỗi bản ghi |
| **Khóa ngoài (FK)** | Foreign Key | Cột ở bảng con **tham chiếu tới Khóa chính** của bảng cha để tạo liên kết |

## 💡 Ví dụ minh họa
- **CSDL quản lí điểm gồm 2 bảng:**
  - `HOCSINH(MaHS [PK], HoTen, Lop)` — 1 học sinh có mã `HS01` duy nhất.
  - `DIEM(Id [PK], MaHS [FK], MonHoc, DiemSo)` — cột `MaHS` là khóa ngoài tham chiếu `HOCSINH.MaHS`.
  - **Toàn vẹn tham chiếu:** Nếu bảng `HOCSINH` chưa có mã `HS99`, hệ QTCSDL sẽ **từ chối** thêm điểm cho `HS99` vào bảng `DIEM`.

## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Nhầm Hàng là Thuộc tính:** Sai! **Hàng = Bản ghi (Bộ)**; **Cột = Trường (Thuộc tính)**.
- **⚠️ Chọn `HoTen` làm khóa chính:** Sai! Hai học sinh có thể trùng tên → phải chọn mã định danh duy nhất như `MaHS` hoặc `CCCD`.
- **⚠️ Toàn vẹn tham chiếu:** Không được nhập giá trị khóa ngoài ở bảng con nếu giá trị đó **chưa tồn tại** ở khóa chính bảng cha.

## ⚡ Ghi nhớ trong 30 giây
1. **Hàng = Bản ghi** · **Cột = Trường/Thuộc tính**.
2. **Khóa chính (PK)** = Không trùng + Không `NULL` · **Khóa ngoài (FK)** = Cầu nối liên kết giữa 2 bảng.
3. Mỗi bảng có **tối đa 1 khóa chính** (có thể gồm 1 hoặc nhiều cột ghép lại — khóa ghép), nhưng có thể có **nhiều khóa ngoài**.$MD$,
    12, 25, 1, true, true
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

  -- [11-F] Bài 2. Ngôn ngữ truy vấn SQL: SELECT, WHERE, JOIN và ORDER BY
  INSERT INTO public.lessons (topic_id, title, slug, summary, content_md, estimated_minutes, xp_reward, order_index, is_published, is_key_lesson)
  VALUES (
    v_11f,
    'Bài 2. Ngôn ngữ truy vấn SQL: SELECT, WHERE, JOIN và ORDER BY',
    'bai-2-ngon-ngu-truy-van-sql-co-ban',
    'Sơ đồ thứ tự thực thi 6 bước của SQL, cú pháp mẫu JOIN nhiều bảng và bảng toán tử điều kiện WHERE thường gặp trong đề thi.',
    $MD$## 🎯 Mục tiêu bài học
- Viết và đọc hiểu câu lệnh `SELECT ... FROM ... INNER JOIN ... WHERE ... ORDER BY`.
- Nắm đúng **thứ tự thực thi logic** của truy vấn SQL và điều kiện kết nối bảng qua khóa.

## 🗺️ Sơ đồ thứ tự thực thi SQL
```text
  CÚ PHÁP VIẾT:     SELECT  ──►  FROM / JOIN  ──►  WHERE  ──►  ORDER BY
  THỨ TỰ MÁY CHẠY:  [1] FROM & JOIN (ghép bảng) → [2] WHERE (lọc dòng) → [3] SELECT (chọn cột) → [4] ORDER BY (sắp xếp)
```

## 💻 Mã nguồn SQL chuẩn hay xuất hiện trong đề THPT
```sql
-- Lấy Họ tên, Lớp và Điểm Tin >= 8.0, sắp xếp điểm giảm dần
SELECT hs.HoTen, hs.Lop, d.Diem
FROM HOCSINH AS hs
INNER JOIN DIEM AS d ON hs.MaHS = d.MaHS   -- Nối bảng qua Khóa chính = Khóa ngoài
WHERE d.Diem >= 8.0 AND hs.Lop = '12A1'    -- Lọc điều kiện (chuỗi đặt trong nháy đơn '...')
ORDER BY d.Diem DESC;                      -- ASC: tăng dần (mặc định) | DESC: giảm dần
```

## 📊 Bảng tra nhanh các từ khóa SQL cốt lõi
| Từ khóa | Tác dụng | Lưu ý hay bị gài bẫy |
| :--- | :--- | :--- |
| `SELECT DISTINCT` | Loại bỏ các dòng kết quả trùng lặp | `SELECT *` lấy tất cả các cột |
| `INNER JOIN ... ON` | Ghép 2 bảng dựa trên cặp khóa khớp nhau | **Bắt buộc có `ON`** (thiếu `ON` là sai cú pháp/tích Đề-các) |
| `WHERE` | Lọc từng bản ghi thỏa điều kiện | Dùng `=`, `<>`, `AND`, `OR`, `BETWEEN`, `LIKE 'Ng%'` |
| `ORDER BY` | Sắp xếp kết quả trả về | `ASC` = tăng dần (mặc định) · `DESC` = giảm dần |

## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ `INNER JOIN` thiếu điều kiện `ON`:** Rất hay gặp trong câu Đúng/Sai! Ví dụ `FROM hocsinh INNER JOIN diem WHERE ...` thiếu `ON hocsinh.MaHS = diem.MaHS` là **SAI**.
- **⚠️ Muốn lấy dữ liệu từ 3 bảng liên kết dây chuyền** (vd `HOCSINH` → `LOP` → `GIAOVIEN`) thì phải **`JOIN` qua bảng trung gian `LOP`** chứ không nối thẳng `HOCSINH` với `GIAOVIEN` khi không có khóa chung.

## ⚡ Ghi nhớ trong 30 giây
1. Ghép bảng luôn viết: `FROM BangA INNER JOIN BangB ON BangA.Khoa = BangB.Khoa`.
2. Chuỗi văn bản trong SQL đặt trong **nháy đơn `'12A1'`**; kí tự đại diện `%` dùng với **`LIKE`**.
3. **`ASC`** = Tăng dần · **`DESC`** = Giảm dần.$MD$,
    15, 30, 2, true, true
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
      v_11f, v_lesson_id, 'mcq', 'biet', 'common',
      $QMD$Trong câu lệnh `SELECT` của SQL, mệnh đề nào dùng để **sắp xếp** kết quả truy vấn theo thứ tự tăng dần hoặc giảm dần?$QMD$,
      '[{"key":"A","text":"ORDER BY"},{"key":"B","text":"WHERE"},{"key":"C","text":"INNER JOIN"},{"key":"D","text":"FROM"}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"A"}'::jsonb, $EXP$`ORDER BY cot ASC` sắp xếp tăng dần; `ORDER BY cot DESC` sắp xếp giảm dần.$EXP$);

    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_11f, v_lesson_id, 'mcq', 'hieu', 'common',
      $QMD$Câu lệnh SQL nào dưới đây lấy danh sách `HoTen`, `Diem` của các học sinh có `Diem >= 8` từ 2 bảng `HOCSINH(MaHS, HoTen)` và `DIEM(MaHS, Diem)` một cách **đúng cú pháp**?$QMD$,
      '[{"key":"A","text":"SELECT HOCSINH.HoTen, DIEM.Diem FROM HOCSINH INNER JOIN DIEM ON HOCSINH.MaHS = DIEM.MaHS WHERE DIEM.Diem >= 8;"},{"key":"B","text":"SELECT HoTen, Diem FROM HOCSINH INNER JOIN DIEM WHERE Diem >= 8;"},{"key":"C","text":"SELECT HoTen, Diem WHERE Diem >= 8 FROM HOCSINH, DIEM;"},{"key":"D","text":"FROM HOCSINH SELECT HoTen WHERE Diem >= 8;"}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"A"}'::jsonb, $EXP$`INNER JOIN` bắt buộc có mệnh đề `ON` để chỉ rõ trường khóa kết nối giữa 2 bảng (`HOCSINH.MaHS = DIEM.MaHS`).$EXP$);

    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_11f, v_lesson_id, 'true_false_group', 'hieu', 'common',
      $QMD$Cho câu lệnh SQL:
```sql
SELECT HoTen, Diem FROM HOCSINH WHERE Lop = '12A1' ORDER BY Diem DESC;
```$QMD$,
      '[{"key":"a","text":"Kết quả chỉ hiển thị 2 cột là HoTen và Diem."},{"key":"b","text":"Chỉ những học sinh thuộc lớp 12A1 mới xuất hiện trong kết quả."},{"key":"c","text":"Danh sách kết quả được sắp xếp theo điểm tăng dần từ thấp đến cao."},{"key":"d","text":"Nếu muốn lấy tất cả các cột của bảng HOCSINH, có thể thay HoTen, Diem bằng dấu *."}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"a":true,"b":true,"c":false,"d":true}'::jsonb, $EXP$- **a, b, d) Đúng.**
- **c) Sai:** `DESC` là sắp xếp **giảm dần** (cao xuống thấp); tăng dần là `ASC`.$EXP$);

  END IF;

  -- [11-F] Bài 3. Hệ QTCSDL (DDL/DML/DCL), Kiến trúc tập trung – phân tán & Bảo mật
  INSERT INTO public.lessons (topic_id, title, slug, summary, content_md, estimated_minutes, xp_reward, order_index, is_published, is_key_lesson)
  VALUES (
    v_11f,
    'Bài 3. Hệ QTCSDL (DDL/DML/DCL), Kiến trúc tập trung – phân tán & Bảo mật',
    'bai-2-he-qtcsdl-kien-truc-va-bao-mat-csdl',
    'Bảng phân loại 3 nhóm lệnh SQL (DDL – DML – DCL), so sánh CSDL tập trung vs phân tán và 4 biện pháp bảo mật CSDL.',
    $MD$## 🎯 Mục tiêu bài học
- Phân loại đúng 3 nhóm ngôn ngữ của SQL: **DDL, DML, DCL**.
- Phân biệt rõ kiến trúc **CSDL tập trung** và **CSDL phân tán**.
- Nêu được các biện pháp cốt lõi **bảo mật và sao lưu** hệ CSDL.

## 📊 Khối 1: 3 nhóm lệnh của ngôn ngữ SQL
| Nhóm lệnh | Tên đầy đủ | Lệnh tiêu biểu | Tác dụng |
| :--- | :--- | :--- | :--- |
| **DDL** *(Định nghĩa)* | Data Definition Language | `CREATE`, `ALTER`, `DROP` | Tạo mới, sửa cấu trúc, xóa **bảng / CSDL** |
| **DML** *(Thao tác)* | Data Manipulation Language | `SELECT`, `INSERT`, `UPDATE`, `DELETE` | Truy vấn, thêm, sửa, xóa **dữ liệu (bản ghi)** |
| **DCL** *(Kiểm soát)* | Data Control Language | `GRANT`, `REVOKE` | Cấp quyền và thu hồi quyền truy cập |

## 📊 Khối 2: Kiến trúc Tập trung vs Phân tán
| Tiêu chí | CSDL Tập trung (Centralized) | CSDL Phân tán (Distributed) |
| :--- | :--- | :--- |
| **Nơi lưu trữ** | Toàn bộ dữ liệu nằm trên **1 máy tính / 1 máy chủ** duy nhất | Dữ liệu chia nhỏ/nhân bản trên **nhiều trạm** nối mạng |
| **Ưu điểm** | Dễ quản trị, dễ đảm bảo nhất quán | Tốc độ truy cập địa phương nhanh, **chịu lỗi cao**, dễ mở rộng |
| **Ví dụ** | CSDL quản lí điểm tại 1 trường THPT | Hệ thống ngân hàng đa chi nhánh, thương mại điện tử toàn quốc |

## 🔒 Khối 3: 4 biện pháp bảo mật CSDL bắt buộc nhớ
1. **Xác thực người dùng:** Tên đăng nhập, mật khẩu mạnh, xác thực đa yếu tố.
2. **Phân quyền theo vai trò (Đặc quyền tối thiểu):** Học sinh chỉ xem điểm của mình; chỉ giáo viên/quản trị mới được nhập/sửa.
3. **Mã hóa dữ liệu & Ghi nhật kí (Log):** Bảo vệ mật khẩu, lưu vết truy cập để kiểm tra khi có sự cố.
4. **Sao lưu định kì (Backup):** Phục hồi dữ liệu khi hỏng ổ cứng hoặc bị mã độc tấn công.

## 💡 Ví dụ minh họa
- **Nhận diện nhanh 3 nhóm lệnh SQL:**
  - `CREATE TABLE LOP (...)` → **DDL** (tạo cấu trúc bảng).
  - `INSERT INTO LOP VALUES ('12A1', 42)` → **DML** (thêm dữ liệu).
  - `GRANT SELECT ON DIEM TO hs_role` → **DCL** (phân quyền chỉ xem cho học sinh).

## ⚡ Ghi nhớ trong 30 giây
1. **DDL** (`CREATE/ALTER/DROP`) = Cấu trúc · **DML** (`SELECT/INSERT/UPDATE/DELETE`) = Dữ liệu · **DCL** (`GRANT/REVOKE`) = Phân quyền.
2. Lưu trên 1 máy = **Tập trung** · Lưu trên nhiều máy nối mạng = **Phân tán**.$MD$,
    12, 25, 3, true, false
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

  -- [11-F-ICT] Bài 1 (ICT). Thực hành tạo bảng, thiết lập Khóa, Liên kết và Cập nhật CSDL
  INSERT INTO public.lessons (topic_id, title, slug, summary, content_md, estimated_minutes, xp_reward, order_index, is_published, is_key_lesson)
  VALUES (
    v_11f_ict,
    'Bài 1 (ICT). Thực hành tạo bảng, thiết lập Khóa, Liên kết và Cập nhật CSDL',
    'bai-1-ict-thiet-ke-va-khai-thac-csdl-quan-li',
    'Quy trình thực hành tạo lập CSDL quản lí trên HeidiSQL/MySQL, chọn kiểu dữ liệu, thiết lập khóa chính/ngoài và thêm–sửa–xóa dữ liệu an toàn.',
    $MD$## 🎯 Mục tiêu bài học
- Tạo được bảng, chọn đúng **kiểu dữ liệu**, chỉ định **khóa chính (`PRIMARY KEY`)** và **khóa ngoài (`FOREIGN KEY`)**.
- Thực hiện chính xác thao tác **thêm (`INSERT`), sửa (`UPDATE`), xóa (`DELETE`)** và đảm bảo toàn vẹn tham chiếu.

## 🗺️ Sơ đồ quy trình tạo lập CSDL quản lí thực tế
```text
  [1. Tạo CSDL] ─► [2. Tạo bảng cha trước] ─► [3. Tạo bảng con + FK] ─► [4. Nhập/Cập nhật dữ liệu]
  CREATE DATABASE  SACH(MaSach PK, ...)       MUONSACH(MaPhieu PK,      INSERT bảng cha trước,
                   BANDOC(MaBD PK, ...)         MaSach FK, MaBD FK)     rồi mới INSERT bảng con!
```

## 💻 Mã nguồn SQL tạo bảng & cập nhật mẫu
```sql
CREATE TABLE SACH (
  MaSach  VARCHAR(10) PRIMARY KEY,
  TenSach VARCHAR(150) NOT NULL,
  DonGia  INT CHECK (DonGia >= 0)
);

CREATE TABLE MUONSACH (
  MaPhieu  INT AUTO_INCREMENT PRIMARY KEY,
  MaSach   VARCHAR(10) NOT NULL,
  NgayMuon DATE NOT NULL,
  FOREIGN KEY (MaSach) REFERENCES SACH(MaSach)
);

-- Cập nhật giá sách có mã 'S01' (LUÔN PHẢI CÓ WHERE!)
UPDATE SACH SET DonGia = 45000 WHERE MaSach = 'S01';
```

## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Quên `WHERE` trong `UPDATE` / `DELETE`:** Sẽ sửa hoặc xóa **toàn bộ các dòng** trong bảng!
- **⚠️ Nhập sai kiểu dữ liệu:** Cột giá tiền, điểm số, số lượng phải dùng **kiểu số** (`INT`, `DECIMAL`) để tính tổng/so sánh; cột tên, số điện thoại (có số 0 đầu) dùng **kiểu xâu kí tự** (`VARCHAR`).

## ⚡ Ghi nhớ trong 30 giây
1. Luôn tạo và nhập dữ liệu **bảng cha (chứa PK)** trước, **bảng con (chứa FK)** sau.
2. `AUTO_INCREMENT` tự động tăng cho khóa chính số nguyên.
3. Không dùng kiểu số cho SĐT/CCCD vì dễ mất số `0` ở đầu.$MD$,
    12, 25, 1, true, true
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

  -- [11-F-ICT] Bài 2 (ICT). Truy vấn thống kê (GROUP BY, HAVING) và Khai thác CSDL
  INSERT INTO public.lessons (topic_id, title, slug, summary, content_md, estimated_minutes, xp_reward, order_index, is_published, is_key_lesson)
  VALUES (
    v_11f_ict,
    'Bài 2 (ICT). Truy vấn thống kê (GROUP BY, HAVING) và Khai thác CSDL',
    'bai-2-ict-truy-van-thong-ke-khai-thac-csdl',
    'Infographic đường ống SQL 6 bước, bảng hàm tổng hợp (COUNT, SUM, AVG, MAX, MIN) và phân biệt rõ WHERE vs HAVING.',
    $MD$## 🎯 Mục tiêu bài học
- Sử dụng thành thạo các hàm tổng hợp **`COUNT`, `SUM`, `AVG`, `MAX`, `MIN`** kết hợp **`GROUP BY`** và **`HAVING`**.
- Kết nối nhiều bảng (`INNER JOIN`) để kết xuất báo cáo thống kê thực tế.

## 🗺️ Infographic Thứ tự thực thi 6 bước của truy vấn tổng hợp
![Infographic Sơ đồ ERD và Thứ tự thực thi 6 bước của câu lệnh SQL](/infographics/infographic-sql-erd.jpg)

## 💻 Mã nguồn Truy vấn thống kê chuẩn
```sql
-- Thống kê số lượng sách đã mượn theo từng bạn đọc, chỉ lấy bạn mượn >= 3 quyển
SELECT bd.HoTen, COUNT(ms.MaPhieu) AS SoLuotMuon
FROM BANDOC AS bd
INNER JOIN MUONSACH AS ms ON bd.MaBD = ms.MaBD
WHERE ms.NgayMuon >= '2025-01-01'         -- Lọc từng phiếu mượn TRƯỚC khi gom nhóm
GROUP BY bd.MaBD, bd.HoTen                -- Gom nhóm theo từng bạn đọc
HAVING COUNT(ms.MaPhieu) >= 3             -- Lọc kết quả NHÓM SAU khi đếm
ORDER BY SoLuotMuon DESC;                 -- Sắp xếp giảm dần
```

## 📊 Bảng so sánh kinh điển: `WHERE` vs `HAVING`
| Tiêu chí | `WHERE` | `HAVING` |
| :--- | :--- | :--- |
| **Thời điểm chạy** | **Trước** `GROUP BY` | **Sau** `GROUP BY` |
| **Đối tượng lọc** | Lọc **từng bản ghi (dòng)** đơn lẻ | Lọc **từng nhóm** đã gom |
| **Dùng được `COUNT/SUM/AVG`?** | ❌ **KHÔNG** | ✅ **CÓ** |

## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Viết `WHERE SUM(ThanhTien) > 5000000`:** **SAI!** Mọi điều kiện chứa hàm tổng hợp (`COUNT`, `SUM`, `AVG`, `MAX`, `MIN`) bắt buộc phải đặt ở **`HAVING`**.

## ⚡ Ghi nhớ trong 30 giây
1. **5 hàm tổng hợp:** `COUNT` (đếm) · `SUM` (tổng) · `AVG` (trung bình) · `MAX` (lớn nhất) · `MIN` (nhỏ nhất).
2. **Thứ tự 6 bước:** `FROM/JOIN` → `WHERE` → `GROUP BY` → `HAVING` → `SELECT` → `ORDER BY`.$MD$,
    15, 30, 2, true, true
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
      v_11f_ict, v_lesson_id, 'mcq', 'biet', 'ict',
      $QMD$Trong SQL, hàm tổng hợp nào dùng để tính **giá trị trung bình** của một cột số?$QMD$,
      '[{"key":"A","text":"AVG()"},{"key":"B","text":"SUM()"},{"key":"C","text":"COUNT()"},{"key":"D","text":"MAX()"}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"A"}'::jsonb, $EXP$`AVG()` tính trung bình cộng; `SUM()` tính tổng; `COUNT()` đếm số bản ghi; `MAX()` tìm giá trị lớn nhất.$EXP$);

    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_11f_ict, v_lesson_id, 'mcq', 'hieu', 'ict',
      $QMD$Câu lệnh nào lọc ra các lớp có **sĩ số lớn hơn 40 học sinh** từ bảng `HOCSINH(MaHS, HoTen, Lop)`?$QMD$,
      '[{"key":"A","text":"SELECT Lop, COUNT(*) FROM HOCSINH GROUP BY Lop HAVING COUNT(*) > 40;"},{"key":"B","text":"SELECT Lop, COUNT(*) FROM HOCSINH WHERE COUNT(*) > 40 GROUP BY Lop;"},{"key":"C","text":"SELECT Lop, SUM(*) FROM HOCSINH GROUP BY Lop HAVING SUM(*) > 40;"},{"key":"D","text":"SELECT Lop FROM HOCSINH ORDER BY COUNT(*) > 40;"}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"A"}'::jsonb, $EXP$Gom nhóm theo `Lop` bằng `GROUP BY Lop` và lọc điều kiện trên hàm đếm `COUNT(*)` bằng mệnh đề `HAVING`.$EXP$);

    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_11f_ict, v_lesson_id, 'true_false_group', 'hieu', 'ict',
      $QMD$Xét các mệnh đề trong truy vấn thống kê SQL:$QMD$,
      '[{"key":"a","text":"Mệnh đề WHERE lọc từng bản ghi trước khi thực hiện gom nhóm GROUP BY."},{"key":"b","text":"Mệnh đề HAVING dùng để lọc điều kiện trên kết quả của các hàm tổng hợp như COUNT, SUM, AVG."},{"key":"c","text":"Có thể dùng hàm SUM(SoLuong) trực tiếp bên trong mệnh đề WHERE."},{"key":"d","text":"Thứ tự thực thi logic của SELECT diễn ra sau FROM, WHERE, GROUP BY và HAVING."}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"a":true,"b":true,"c":false,"d":true}'::jsonb, $EXP$- **a, b, d) Đúng.**
- **c) Sai:** Không dùng hàm tổng hợp trong `WHERE`, phải dùng `HAVING`.$EXP$);

  END IF;

  -- [11-F-CS] Bài 1 (CS). Tìm kiếm tuần tự, Tìm kiếm nhị phân & Độ phức tạp Big-O
  INSERT INTO public.lessons (topic_id, title, slug, summary, content_md, estimated_minutes, xp_reward, order_index, is_published, is_key_lesson)
  VALUES (
    v_11f_cs,
    'Bài 1 (CS). Tìm kiếm tuần tự, Tìm kiếm nhị phân & Độ phức tạp Big-O',
    'bai-1-cs-tim-kiem-nhi-phan-sap-xep-do-phuc-tap',
    'Infographic cơ chế chia đôi Tìm kiếm nhị phân O(log n) + Đồ thị tăng trưởng Big-O, mã nguồn Python chuẩn và quy tắc đánh giá độ phức tạp.',
    $MD$## 🎯 Mục tiêu bài học
- Phân biệt điều kiện và cơ chế hoạt động của **Tìm kiếm tuần tự** và **Tìm kiếm nhị phân**.
- Xác định nhanh **độ phức tạp thời gian Big-O** của các thuật toán và đoạn chương trình cơ bản.

## 🗺️ Infographic Tìm kiếm nhị phân & Đồ thị Big-O
![Infographic Cơ chế chia đôi Tìm kiếm nhị phân O(log n) và Đồ thị tăng trưởng độ phức tạp Big-O](/infographics/infographic-algorithms-bigo.jpg)

## 💻 Mã nguồn Tìm kiếm nhị phân (Python)
```python
def binary_search(a, x):
    left, right = 0, len(a) - 1
    while left <= right:
        mid = (left + right) // 2      # Chọn phần tử chính giữa
        if a[mid] == x:
            return mid                 # Tìm thấy tại chỉ số mid
        elif a[mid] < x:
            left = mid + 1             # Loại bỏ nửa bên trái
        else:
            right = mid - 1            # Loại bỏ nửa bên phải
    return -1                          # Không tìm thấy
```

## 📊 Bảng so sánh & Quy tắc tính nhanh Big-O
| Thuật toán / Cấu trúc | Điều kiện đầu vào | Độ phức tạp xấu nhất |
| :--- | :--- | :---: |
| **Tìm kiếm tuần tự** | Mảng bất kì (không cần sắp xếp) | `O(n)` |
| **Tìm kiếm nhị phân** | **Bắt buộc mảng đã sắp xếp** | `O(log n)` |
| 1 vòng lặp chạy `n` lần | — | `O(n)` |
| 2 vòng lặp lồng nhau chạy `n` lần | — | `O(n²)` |

**Thứ tự tăng trưởng (nhanh → chậm):** `O(1) < O(log n) < O(n) < O(n log n) < O(n²) < O(2ⁿ)`.

## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Quên điều kiện mảng đã sắp xếp:** Tìm kiếm nhị phân cho kết quả **sai** nếu mảng đầu vào chưa có thứ tự.
- **⚠️ Nhầm quy tắc cộng và nhân Big-O:** Hai vòng lặp **nối tiếp** nhau → `O(n) + O(n) = O(n)`; hai vòng lặp **lồng** nhau → `O(n) × O(n) = O(n²)`.

## ⚡ Ghi nhớ trong 30 giây
1. Tìm kiếm nhị phân: **Mảng đã sắp xếp** + chia đôi liên tục → **`O(log n)`**.
2. Nối tiếp lấy **max**, lồng nhau lấy **tích**, bỏ **hằng số nhân**.$MD$,
    15, 30, 1, true, true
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

  -- [11-F-CS] Bài 2 (CS). Các thuật toán Sắp xếp (Chọn, Chèn, Nổi bọt) & Đệ quy
  INSERT INTO public.lessons (topic_id, title, slug, summary, content_md, estimated_minutes, xp_reward, order_index, is_published, is_key_lesson)
  VALUES (
    v_11f_cs,
    'Bài 2 (CS). Các thuật toán Sắp xếp (Chọn, Chèn, Nổi bọt) & Đệ quy',
    'bai-2-cs-cac-thuat-toan-sap-xep-va-de-quy',
    'Bảng so sánh ý tưởng, từng bước chạy và độ phức tạp của 3 thuật toán sắp xếp kinh điển cùng cấu trúc 2 phần của hàm đệ quy.',
    $MD$## 🎯 Mục tiêu bài học
- Mô phỏng được từng bước chạy của **Sắp xếp chọn (Selection)**, **Sắp xếp chèn (Insertion)** và **Sắp xếp nổi bọt (Bubble)**.
- Viết và lần vết được một **hàm đệ quy** có điều kiện dừng.

## 📊 Bảng so sánh 3 thuật toán Sắp xếp cơ bản
| Thuật toán | Ý tưởng cốt lõi (1 dòng dễ nhớ) | Tốt nhất | Xấu nhất |
| :--- | :--- | :---: | :---: |
| **Sắp xếp Chọn (Selection)** | Mỗi bước tìm phần tử **nhỏ nhất** đoạn chưa xếp, đổi chỗ lên đầu | `O(n²)` | `O(n²)` |
| **Sắp xếp Chèn (Insertion)** | Lấy `a[i]` **chèn vào đúng vị trí** trong dãy con `a[0..i-1]` đã xếp | **`O(n)`** *(đã tăng dần)* | `O(n²)` *(giảm dần)* |
| **Sắp xếp Nổi bọt (Bubble)** | So sánh **cặp kề nhau** `a[j]` và `a[j+1]`, sai thứ tự thì hoán đổi để số lớn "nổi" về cuối | `O(n)` *(có cờ dừng)* | `O(n²)` |

## 💻 Mã nguồn mẫu: Sắp xếp Chèn & Đệ quy
```python
# 1. Sắp xếp Chèn (Insertion Sort) tăng dần
def insertion_sort(a):
    for i in range(1, len(a)):
        x = a[i]
        j = i - 1
        while j >= 0 and a[j] > x:     # Dịch các phần tử > x sang phải
            a[j + 1] = a[j]
            j -= 1
        a[j + 1] = x                   # Chèn x vào đúng vị trí

# 2. Hàm Đệ quy tính giai thừa n!
def giaithua(n):
    if n <= 1:                         # (1) Điều kiện dừng (Base case) — BẮT BUỘC
        return 1
    return n * giaithua(n - 1)         # (2) Lời gọi đệ quy thu nhỏ bài toán
```

## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Hàm đệ quy thiếu điều kiện dừng:** Gây lặp vô hạn dẫn tới lỗi tràn ngăn xếp (`RecursionError`).
- **⚠️ Nhầm kết quả sau `k` bước:**
  - **Selection Sort** sau `k` bước → `k` phần tử **nhỏ nhất toàn mảng** ở đầu mảng.
  - **Bubble Sort** sau `k` bước → `k` phần tử **lớn nhất toàn mảng** ở cuối mảng.
  - **Insertion Sort** sau `k` bước → đoạn đầu `a[0..k]` được sắp xếp tương đối với nhau.

## ⚡ Ghi nhớ trong 30 giây
1. **Chọn** = tìm min đưa lên đầu · **Chèn** = chèn vào dãy đã xếp · **Nổi bọt** = đổi chỗ cặp kề nhau.
2. **Insertion Sort** chạy nhanh nhất `O(n)` khi mảng **đã tăng dần** và chậm nhất `O(n²)` khi mảng **giảm dần**.
3. Đệ quy luôn gồm 2 phần: **Điều kiện dừng** + **Bước gọi lại chính nó tiến về điểm dừng**.$MD$,
    15, 30, 2, true, true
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
      v_11f_cs, v_lesson_id, 'mcq', 'biet', 'cs',
      $QMD$Thuật toán **Sắp xếp chèn (Insertion Sort)** đạt độ phức tạp tốt nhất `O(n)` trong trường hợp nào?$QMD$,
      '[{"key":"A","text":"Mảng đầu vào đã được sắp xếp tăng dần sẵn."},{"key":"B","text":"Mảng đầu vào đang sắp xếp giảm dần."},{"key":"C","text":"Mảng đầu vào ngẫu nhiên hoàn toàn."},{"key":"D","text":"Mảng chỉ gồm các số âm."}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"A"}'::jsonb, $EXP$Khi mảng đã tăng dần sẵn, vòng lặp `while` dừng ngay sau 1 phép so sánh ở mỗi bước → tổng `O(n)`.$EXP$);

    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_11f_cs, v_lesson_id, 'mcq', 'hieu', 'cs',
      $QMD$Cho mảng `a = [5, 2, 8, 1, 4]`. Sau **2 bước lặp đầu tiên** của thuật toán **Sắp xếp chọn (Selection Sort)** tăng dần, 2 phần tử đầu mảng là:$QMD$,
      '[{"key":"A","text":"1, 2"},{"key":"B","text":"2, 5"},{"key":"C","text":"1, 4"},{"key":"D","text":"4, 8"}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"A"}'::jsonb, $EXP$Bước 1 đưa phần tử nhỏ nhất (1) lên đầu → `[1, 2, 8, 5, 4]`. Bước 2 chọn min đoạn còn lại (2) giữ nguyên vị trí 1 → 2 phần tử đầu là `1, 2`.$EXP$);

    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_11f_cs, v_lesson_id, 'true_false_group', 'hieu', 'cs',
      $QMD$Xét các phát biểu về thuật toán sắp xếp và đệ quy:$QMD$,
      '[{"key":"a","text":"Thuật toán Sắp xếp nổi bọt so sánh từng cặp phần tử kề nhau và hoán đổi nếu sai thứ tự."},{"key":"b","text":"Độ phức tạp thời gian trường hợp xấu nhất của Sắp xếp chọn, Sắp xếp chèn và Sắp xếp nổi bọt đều là O(n²)."},{"key":"c","text":"Một hàm đệ quy không cần điều kiện dừng vẫn luôn tự kết thúc sau 10 bước."},{"key":"d","text":"Sau bước lặp thứ nhất của Sắp xếp nổi bọt tăng dần, phần tử lớn nhất toàn mảng nằm ở vị trí cuối cùng."}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"a":true,"b":true,"c":false,"d":true}'::jsonb, $EXP$- **a, b, d) Đúng.**
- **c) Sai:** Thiếu điều kiện dừng sẽ gây đệ quy vô hạn (tràn ngăn xếp).$EXP$);

  END IF;

  -- [11-F-CS] Bài 3 (CS). Thiết kế mô-đun, Mảng 2 chiều, Danh sách liên kết & Kiểm thử
  INSERT INTO public.lessons (topic_id, title, slug, summary, content_md, estimated_minutes, xp_reward, order_index, is_published, is_key_lesson)
  VALUES (
    v_11f_cs,
    'Bài 3 (CS). Thiết kế mô-đun, Mảng 2 chiều, Danh sách liên kết & Kiểm thử',
    'bai-2-cs-thiet-ke-mo-dun-mang-2-chieu-kiem-thu',
    'Khối kiến thức về làm mịn dần, thiết kế mô-đun, cấu trúc dữ liệu (Mảng 2D, Linked List, Stack, Queue) và nguyên tắc kiểm thử chương trình.',
    $MD$## 🎯 Mục tiêu bài học
- Nắm kĩ thuật **Thiết kế từ trên xuống (Làm mịn dần)** và lợi ích của **Thiết kế mô-đun / Thư viện chương trình**.
- Phân biệt **Mảng 2 chiều**, **Danh sách liên kết**, **Ngăn xếp (Stack – LIFO)** và **Hàng đợi (Queue – FIFO)**.
- Biết vai trò và cách thiết kế **bộ dữ liệu kiểm thử (Test-suite)**.

## 📊 Khối 1: Bảng so sánh 4 Cấu trúc dữ liệu cốt lõi
| Cấu trúc dữ liệu | Nguyên tắc / Cách tổ chức | Truy cập `i` | Thêm / Xóa |
| :--- | :--- | :---: | :---: |
| **Mảng 1 chiều & 2 chiều** | Các ô nhớ liên tiếp, truy cập trực tiếp `a[i]` hoặc `a[hang][cot]` | **`O(1)`** | Chậm `O(n)` ở giữa |
| **Danh sách liên kết** | Mỗi nút chứa `(dữ liệu + con trỏ trỏ nút kế tiếp)` | Chậm `O(n)` | **Nhanh `O(1)`** tại con trỏ |
| **Ngăn xếp (Stack)** | **LIFO** — Vào sau, ra trước (giống chồng đĩa / nút Undo) | Đỉnh `O(1)` | Đỉnh `O(1)` |
| **Hàng đợi (Queue)** | **FIFO** — Vào trước, ra trước (giống hàng đợi in ấn) | Đầu `O(1)` | Đầu/Cuối `O(1)` |

## 💻 Khối 2: Mảng 2 chiều Python & Nguyên tắc Kiểm thử
```python
# Mảng 2 chiều (2 hàng × 3 cột)
a = [
    [1, 4, 7],   # hàng 0
    [2, 5, 8],   # hàng 1
]
print(a[1][2])   # In ra 8 (hàng 1, cột 2)
```

- **Làm mịn dần (Top-down):** Phân rã bài toán lớn thành các mô-đun con độc lập → nhiều người làm song song, dễ bảo trì & tái sử dụng.
- **Kiểm thử (Testing):** Giúp **phát hiện lỗi và tăng độ tin cậy**, nhưng **KHÔNG chứng minh tuyệt đối** chương trình đúng với mọi dữ liệu. Bộ test tốt phải phủ **trường hợp biên** (mảng rỗng `[]`, đầu mảng, cuối mảng, không tìm thấy).

## 💡 Ví dụ minh họa
- **Ví dụ thiết kế bộ test (Test-suite) cho hàm tìm `x` trong mảng tăng dần `a`:**
  - `TC1: a = [], x = 5` *(mảng rỗng — biên dưới)* → trả về `-1`.
  - `TC2: a = [2, 5, 9], x = 2` *(ở đầu mảng)* → trả về `0`.
  - `TC3: a = [2, 5, 9], x = 9` *(ở cuối mảng)* → trả về `2`.
  - `TC4: a = [2, 5, 9], x = 7` *(không tồn tại)* → trả về `-1`.

## ⚡ Ghi nhớ trong 30 giây
1. **Stack = LIFO** (Vào sau ra trước) · **Queue = FIFO** (Vào trước ra trước).
2. **Mảng** truy cập `O(1)`; **Danh sách liên kết** truy cập `O(n)` nhưng chèn/xóa linh hoạt.
3. **Kiểm thử** chỉ phát hiện lỗi — **không chứng minh tính đúng tuyệt đối**.$MD$,
    15, 30, 3, true, false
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

  -- [10-F] Bài 1. Biến, Kiểu dữ liệu, Toán tử và Cấu trúc rẽ nhánh trong Python
  INSERT INTO public.lessons (topic_id, title, slug, summary, content_md, estimated_minutes, xp_reward, order_index, is_published, is_key_lesson)
  VALUES (
    v_10f,
    'Bài 1. Biến, Kiểu dữ liệu, Toán tử và Cấu trúc rẽ nhánh trong Python',
    'bai-1-cau-truc-dieu-khien-list-ham-python',
    'Infographic nền tảng Python, bảng kiểu dữ liệu (int, float, str, bool), toán tử chia nguyên/chia dư và cấu trúc if – elif – else.',
    $MD$## 🎯 Mục tiêu bài học
- Nhận biết 4 kiểu dữ liệu cơ bản (**`int`, `float`, `str`, `bool`**) và chuyển đổi kiểu (`int()`, `float()`, `str()`).
- Phân biệt chuẩn các toán tử **`/`, `//`, `%`, `**`** và câu lệnh rẽ nhánh **`if – elif – else`**.

## 🗺️ Infographic Tổng hợp Lập trình Python cơ bản
![Infographic Tổng hợp cấu trúc điều khiển, vòng lặp range, chỉ số danh sách và hàm trong Python](/infographics/infographic-python-basics.jpg)

## 📊 Khối 1: Kiểu dữ liệu & Toán tử hay bị hỏi nhất
| Nhóm | Kí hiệu / Hàm | Ví dụ | Kết quả |
| :--- | :--- | :--- | :--- |
| **Kiểu dữ liệu** | `int`, `float`, `str`, `bool` | `type(5)`, `type(5.0)`, `type("5")` | `int`, `float`, `str` |
| **Chia thực** | `/` | `7 / 2` | `3.5` *(luôn trả về `float`)* |
| **Chia lấy nguyên** | `//` | `7 // 2` | `3` |
| **Chia lấy dư** | `%` | `7 % 2` | `1` *(kiểm tra chẵn: `n % 2 == 0`)* |
| **Lũy thừa** | `**` | `2 ** 3` | `8` |
| **Nhập / Xuất** | `input()`, `print()` | `x = int(input())` | `input()` **luôn trả về kiểu `str`** |

## 💻 Khối 2: Cấu trúc rẽ nhánh `if – elif – else`
```python
diem = float(input("Nhập điểm: "))
if diem >= 8.0:
    print("Giỏi")          # Khối lệnh thụt lề 4 dấu cách
elif diem >= 6.5:
    print("Khá")
else:
    print("Đạt / Cần cố gắng")
```

## 💡 Ví dụ minh họa
```python
a = 17
b = 5
print(a // b)   # 3  (phần nguyên)
print(a % b)    # 2  (phần dư)
print(a / b)    # 3.4 (chia thực → luôn kiểu float)
```

## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Quên ép kiểu sau `input()`:** `"12" + "34"` cho ra **`"1234"`** (nối xâu), muốn cộng số phải ép `int(input())`.
- **⚠️ Nhầm `=` (gán) với `==` (so sánh bằng):** Trong điều kiện `if` bắt buộc dùng `==`.

## ⚡ Ghi nhớ trong 30 giây
1. `input()` luôn trả về **`str`** · `/` luôn trả về **`float`**.
2. **`//`** = chia nguyên · **`%`** = chia dư · **`**`** = lũy thừa.
3. Python phân tách khối lệnh bằng **thụt lề (indentation)** sau dấu hai chấm **`:`**.$MD$,
    12, 25, 1, true, true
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

  -- [10-F] Bài 2. Vòng lặp (for / while), Xâu kí tự và Danh sách (list) trong Python
  INSERT INTO public.lessons (topic_id, title, slug, summary, content_md, estimated_minutes, xp_reward, order_index, is_published, is_key_lesson)
  VALUES (
    v_10f,
    'Bài 2. Vòng lặp (for / while), Xâu kí tự và Danh sách (list) trong Python',
    'bai-2-vong-lap-xau-va-danh-sach-python',
    'Khối quy tắc range(start, stop, step), chỉ số dương/âm của list & str, phép cắt lát slicing và các phương thức hay gặp.',
    $MD$## 🎯 Mục tiêu bài học
- Lần vết chính xác vòng lặp **`for i in range(...)`** và **`while`**.
- Thao tác thành thạo trên **Danh sách (`list`)** và **Xâu kí tự (`str`)**: chỉ số, `len()`, `append()`, `split()`, cắt lát `[:]`.

## 📊 Khối 1: Bảng tra nhanh `range()`, `list` và `str`
| Cú pháp | Ý nghĩa & Kết quả |
| :--- | :--- |
| `range(5)` | `0, 1, 2, 3, 4` *(5 số, **không gồm số 5**)* |
| `range(2, 10, 3)` | `2, 5, 8` *(từ `start=2`, bước `+3`, dừng trước `10`)* |
| `a = [10, 20, 30, 40]` | `a[0] = 10` (đầu) · `a[-1] = 40` (cuối) · `len(a) = 4` |
| `a[1:3]` *(cắt lát)* | `[20, 30]` *(từ chỉ số `1` đến `3-1 = 2`)* |
| `a.append(50)` | Thêm `50` vào **cuối** danh sách `a` |
| `s.split()` | Tách xâu thành danh sách các từ theo dấu cách |

## 💻 Khối 2: Mẫu vòng lặp & duyệt danh sách hay thi
```python
ds = [5, 8, 7, 10, 6]
dem = 0
for x in ds:               # Duyệt trực tiếp từng phần tử
    if x >= 8:
        dem += 1
print("Số điểm giỏi:", dem)  # Kết quả: 2 (gồm 8 và 10)

# Tách từng chữ số bằng while
n, tong = 1234, 0
while n > 0:
    tong += n % 10         # Lấy chữ số cuối
    n //= 10               # Bỏ chữ số cuối
print(tong)                # Kết quả: 10
```

## 💡 Ví dụ minh họa
```python
s = "TinHoc12"
print(len(s))     # 8
print(s[0:3])     # "Tin" (chỉ số 0, 1, 2)
a = [2, 4, 6, 8]
a.append(10)
print(a[-1])      # 10 (phần tử cuối cùng)
```

## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Nhầm `range(1, 5)` chạy tới 5:** Sai! `range(a, b)` dừng ở **`b - 1`** (chỉ gồm `1, 2, 3, 4`).
- **⚠️ Xâu `str` là bất biến (immutable):** Không thể gán `s[0] = 'A'` (báo lỗi `TypeError`), trong khi `list` thì sửa được `a[0] = 9`.
- **⚠️ Gán `b = a` với danh sách:** `a` và `b` trỏ chung 1 vùng nhớ; muốn sao chép độc lập dùng `b = a[:]`.

## ⚡ Ghi nhớ trong 30 giây
1. Chỉ số Python bắt đầu từ **`0`**; chỉ số cuối là **`-1`** hoặc **`len(a) - 1`**.
2. `range(a, b)` và cắt lát `a[i:j]` đều **không lấy cận phải**.
3. Biết trước số lần lặp dùng **`for`**; chưa biết trước dùng **`while`**.$MD$,
    15, 30, 2, true, true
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
      v_10f, v_lesson_id, 'mcq', 'biet', 'common',
      $QMD$Vòng lặp `for i in range(1, 6, 2):` sẽ cho biến `i` lần lượt nhận các giá trị nào?$QMD$,
      '[{"key":"A","text":"1, 3, 5"},{"key":"B","text":"1, 2, 3, 4, 5"},{"key":"C","text":"1, 3, 5, 6"},{"key":"D","text":"2, 4, 6"}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"A"}'::jsonb, $EXP$Bắt đầu từ `1`, bước nhảy `+2`, dừng trước `6` → nhận các giá trị `1, 3, 5`.$EXP$);

    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_10f, v_lesson_id, 'mcq', 'hieu', 'common',
      $QMD$Cho danh sách `a = [10, 20, 30, 40, 50]`. Kết quả của biểu thức `a[1:4]` là:$QMD$,
      '[{"key":"A","text":"[20, 30, 40]"},{"key":"B","text":"[10, 20, 30, 40]"},{"key":"C","text":"[20, 30, 40, 50]"},{"key":"D","text":"[10, 40]"}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"A"}'::jsonb, $EXP$Cắt lát `a[1:4]` lấy các phần tử ở chỉ số `1, 2, 3` (không lấy chỉ số `4`), tức `[20, 30, 40]`.$EXP$);

    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_10f, v_lesson_id, 'true_false_group', 'hieu', 'common',
      $QMD$Cho danh sách `a = [3, 6, 9]` và xâu `s = "THPT"` trong Python:$QMD$,
      '[{"key":"a","text":"Giá trị của a[-1] là 9 và len(s) là 4."},{"key":"b","text":"Sau lệnh a.append(12), danh sách a trở thành [3, 6, 9, 12]."},{"key":"c","text":"Lệnh s[0] = \"A\" sẽ đổi xâu s thành \"AHPT\" mà không báo lỗi."},{"key":"d","text":"Để sao chép danh sách a sang b độc lập nhau, có thể viết b = a[:]."}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"a":true,"b":true,"c":false,"d":true}'::jsonb, $EXP$- **a, b, d) Đúng.**
- **c) Sai:** Xâu kí tự (`str`) trong Python là bất biến (immutable), không thể gán trực tiếp phần tử `s[0]`.$EXP$);

  END IF;

  -- [10-F] Bài 3. Hàm (def), Tham số, Giá trị trả về và Phạm vi biến trong Python
  INSERT INTO public.lessons (topic_id, title, slug, summary, content_md, estimated_minutes, xp_reward, order_index, is_published, is_key_lesson)
  VALUES (
    v_10f,
    'Bài 3. Hàm (def), Tham số, Giá trị trả về và Phạm vi biến trong Python',
    'bai-3-ham-def-va-pham-vi-bien-python',
    'Cấu trúc hàm def, phân biệt tham số hình thức – đối số thực, return vs print và biến cục bộ vs biến toàn cục (global).',
    $MD$## 🎯 Mục tiêu bài học
- Khai báo và gọi đúng hàm bằng từ khóa **`def`**, phân biệt **tham số** với **đối số**.
- Phân biệt rõ hàm có **`return`** với lệnh **`print()`**, và **biến cục bộ** với **biến toàn cục**.

## 💻 Khối 1: Cấu trúc Hàm & Phạm vi biến trong Python
```python
x = 10                          # Biến TOÀN CỤC (global) — dùng được trong cả chương trình

def tinh_tong(a, b=5):          # a, b là tham số (b có giá trị mặc định là 5)
    kq = a + b                  # kq là biến CỤC BỘ (local) — chỉ tồn tại bên trong hàm
    return kq                   # Trả kết quả về nơi gọi và KẾT THÚC HÀM NGAY

print(tinh_tong(3, 4))          # Truyền đủ 2 đối số → 7
print(tinh_tong(3))             # Dùng b mặc định = 5 → 8
```

## 📊 Khối 2: Bảng đối chiếu hay ra đề
| Cặp khái niệm | Điểm khác biệt cốt lõi |
| :--- | :--- |
| **`return` vs `print()`** | `return` trả giá trị để gán vào biến/tính tiếp và **dừng hàm**; `print()` chỉ in ra màn hình (hàm không có `return` trả về `None`) |
| **Biến cục bộ vs Toàn cục** | Biến tạo **bên trong hàm** chỉ dùng được trong hàm; muốn **sửa** biến toàn cục bên trong hàm phải khai báo **`global ten_bien`** |
| **Tham số vs Đối số** | **Tham số** khai báo trong `def f(a, b)`; **Đối số** là giá trị truyền vào khi gọi `f(3, 4)` |

## 💡 Ví dụ minh họa
```python
def tinh_tb(a, b):
    return (a + b) / 2

tb = tinh_tb(8, 9)   # tb = 8.5 (nhận được giá trị nhờ return)
print("Điểm TB:", tb)
```

## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Gọi `kq = ham_chi_co_print()`:** Hàm chỉ có `print()` mà không có `return` sẽ trả về **`None`**.
- **⚠️ Gán `x = 20` trong hàm mà không khai báo `global x`:** Python tạo một **biến cục bộ mới** tên `x`, biến toàn cục `x` bên ngoài **không thay đổi**.

## ⚡ Ghi nhớ trong 30 giây
1. Khai báo hàm bằng **`def ten_ham(tham_so):`**, trả giá trị bằng **`return`**.
2. Hàm không có `return` trả về **`None`**.
3. Muốn thay đổi biến toàn cục bên trong hàm cần khai báo **`global`**.$MD$,
    12, 25, 3, true, false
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
      v_10f, v_lesson_id, 'mcq', 'biet', 'common',
      $QMD$Trong Python, từ khóa nào dùng để khai báo một **hàm tự định nghĩa**?$QMD$,
      '[{"key":"A","text":"def"},{"key":"B","text":"func"},{"key":"C","text":"function"},{"key":"D","text":"define"}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"A"}'::jsonb, $EXP$Python sử dụng từ khóa `def` (viết tắt của define) để định nghĩa hàm.$EXP$);

    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_10f, v_lesson_id, 'mcq', 'hieu', 'common',
      $QMD$Cho đoạn chương trình Python:
```python
x = 5
def doi():
    x = 20
doi()
print(x)
```
Kết quả in ra màn hình là:$QMD$,
      '[{"key":"A","text":"5"},{"key":"B","text":"20"},{"key":"C","text":"25"},{"key":"D","text":"None"}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"A"}'::jsonb, $EXP$Bên trong `doi()` không khai báo `global x`, nên `x = 20` là biến cục bộ riêng; biến toàn cục `x` bên ngoài vẫn giữ nguyên giá trị `5`.$EXP$);

    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_10f, v_lesson_id, 'true_false_group', 'hieu', 'common',
      $QMD$Xét các phát biểu về hàm trong Python:$QMD$,
      '[{"key":"a","text":"Lệnh return vừa trả giá trị về nơi gọi vừa kết thúc việc thực thi hàm ngay lập tức."},{"key":"b","text":"Một hàm không có câu lệnh return sẽ mặc định trả về giá trị None."},{"key":"c","text":"Biến cục bộ khai báo bên trong hàm có thể truy cập trực tiếp ở ngoài thân hàm."},{"key":"d","text":"Muốn thay đổi giá trị biến toàn cục bên trong thân hàm, ta cần dùng từ khóa global."}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"a":true,"b":true,"c":false,"d":true}'::jsonb, $EXP$- **a, b, d) Đúng.**
- **c) Sai:** Biến cục bộ chỉ có phạm vi hoạt động bên trong thân hàm chứa nó.$EXP$);

  END IF;

END $$;

-- ============================================================================
-- 0014_vietnamese_infographics_and_practical_examples.sql
-- 1) Chuyển toàn bộ 10 sơ đồ Infographic sang phiên bản Tiếng Việt chuẩn
--    (chỉ giữ nguyên các thuật ngữ chuyên ngành Tin học).
-- 2) Bổ sung 2–3 bộ ví dụ thực hành nhiều dạng (đầy đủ CSDL mẫu + các dạng
--    câu lệnh SQL, mã nguồn HTML/CSS, dự án tạo web ICT, bài chạy tay Python
--    & Thuật toán CS, tình huống chia sẻ mạng LAN) cho toàn bộ chủ đề thực hành.
-- Chạy lại nhiều lần hoàn toàn an toàn (idempotent).
-- ============================================================================

DO $$
BEGIN
  UPDATE public.lessons
  SET content_md = $MD$## 🎯 Mục tiêu bài học
- Nắm gọn khái niệm **Trí tuệ nhân tạo (AI)** và 2 mốc lịch sử: **Turing (1950)** – **Dartmouth (1956)**.
- Thuộc lòng **5 đặc trưng cốt lõi** của một hệ thống AI.
- Phân biệt rõ **AI hẹp (ANI)** và **AI tổng quát (AGI)**.

## 🗺️ Sơ đồ tổng quan AI
![Infographic Trí tuệ nhân tạo: 5 đặc trưng cốt lõi và so sánh AI hẹp với AI tổng quát](/infographics/infographic-ai-vi.svg)

```text
            ┌────────────────────────────────────────┐
            │        TRÍ TUỆ NHÂN TẠO (AI)           │
            │  Máy tính thực hiện tác vụ trí tuệ     │
            └───────────────────┬────────────────────┘
                                │
        ┌───────────────────────┼───────────────────────┐
        ▼                       ▼                       ▼
  [5 ĐẶC TRƯNG]          [PHÂN LOẠI AI]          [MỐC LỊCH SỬ]
  1. Học (Learn)         • AI hẹp (ANI):         • 1950: Phép thử
  2. Suy luận              1 nhiệm vụ cụ thể       Alan Turing
  3. Nhận thức             (hiện nay đang dùng)  • 1956: Hội thảo
  4. Hiểu ngôn ngữ       • AI tổng quát (AGI):     Dartmouth (John
  5. Giải quyết vấn đề     đa nhiệm như người      McCarthy đặt tên)
                           (mục tiêu tương lai)
```

## 📊 Bảng so sánh: AI hẹp (ANI) vs AI tổng quát (AGI)
| Tiêu chí | AI hẹp / AI yếu (ANI) | AI tổng quát / AI mạnh (AGI) |
| :--- | :--- | :--- |
| **Phạm vi** | Giỏi **1 nhiệm vụ cụ thể** (nhận mặt, dịch thuật, chơi cờ) | Tự học, giải quyết **mọi vấn đề đa lĩnh vực** như con người |
| **Hiện trạng** | **Đang phổ biến** trong mọi ứng dụng hiện nay | **Chưa xuất hiện** ngoài thực tế (đang nghiên cứu) |
| **Ví dụ** | MYCIN (y tế), AlphaGo, Siri, Google Translate, ChatGPT | Chưa có hệ thống đạt chuẩn AGI hoàn chỉnh |

## 💡 Ví dụ minh họa
- **Ví dụ phân biệt AI vs Thiết bị tự động thường:**
  - *Có phải AI:* **Camera nhận dạng khuôn mặt mở khóa điện thoại** (học đặc trưng khuôn mặt từ dữ liệu, nhận diện được ngay cả khi đổi góc chụp/ánh sáng) → **AI hẹp (ANI)**.
  - *Không phải AI:* **Máy điều hòa tự ngắt khi đạt 26°C** → chỉ so sánh ngưỡng cảm biến cố định, không có khả năng học hay suy luận.

## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Nhầm ChatGPT / xe tự hành là AI tổng quát (AGI):** Sai! Mọi hệ thống AI hiện nay (kể cả ChatGPT) vẫn thuộc **AI hẹp (ANI)**.
- **⚠️ Nhầm máy giặt / nồi cơm hẹn giờ là AI:** Các thiết bị chỉ chạy theo luật cố định cài sẵn, **không có khả năng học từ dữ liệu**, không phải AI.

## ⚡ Ghi nhớ trong 30 giây
1. **5 năng lực AI:** Học – Suy luận – Nhận thức – Hiểu ngôn ngữ – Giải quyết vấn đề.
2. **Mọi AI hiện nay = AI hẹp (ANI)**; **AGI** vẫn là mục tiêu tương lai.
3. **1950:** Phép thử Turing · **1956:** Hội thảo Dartmouth chính thức khai sinh thuật ngữ AI.$MD$
  WHERE slug = 'bai-1-gioi-thieu-tri-tue-nhan-tao-ai';

  UPDATE public.lessons
  SET content_md = $MD$## 🎯 Mục tiêu bài học
- Nhận diện nhanh ứng dụng AI thuộc **Thị giác máy tính (CV)**, **Xử lí ngôn ngữ tự nhiên (NLP)** và **Điều khiển tự động**.
- Nắm chắc **5 nhóm cảnh báo rủi ro** khi phát triển và sử dụng AI.

## 📊 Khối 1: Bản đồ ứng dụng điển hình của AI
| Nhánh kĩ thuật AI | Ứng dụng thực tế dễ gặp trong đề thi |
| :--- | :--- |
| **Thị giác máy tính (Computer Vision)** | Nhận dạng khuôn mặt mở khóa điện thoại, đọc chữ viết tay (OCR), đọc phim X-quang/MRI, nhận diện biển báo |
| **Xử lí ngôn ngữ tự nhiên (NLP)** | Dịch tự động, chuyển giọng nói ↔ văn bản, trợ lí ảo (Siri, Google Assistant), Chatbot |
| **Điều khiển tự động & Robotics** | Xe tự hành, UAV tránh vật cản, robot phân loại kho hàng, hệ chuyên gia **MYCIN** (y tế) |
| **Nông nghiệp & Tài chính** | Tưới tiêu thông minh theo cảm biến, phát hiện gian lận thẻ tín dụng, chấm điểm tín dụng |

## 🗺️ Khối 2: 5 cảnh báo rủi ro của AI
```text
                 ⚠️ 5 RỦI RO CỐT LÕI CỦA AI
  ┌──────────────────────────────────────────────────────┐
  │ 1. QUYỀN RIÊNG TƯ  → Thu thập dữ liệu khuôn mặt/hành vi│
  │ 2. DEEPFAKE & TIN GIẢ → Giả giọng nói, ghép mặt lừa đảo│
  │ 3. THIÊN LỆCH (BIAS) → Dữ liệu lệch → quyết định bất công│
  │ 4. VIỆC LÀM & LỆ THUỘC → Tự động hóa công việc lặp lại │
  │ 5. AN TOÀN & PHÁP LÍ → AI không tự chịu trách nhiệm    │
  └──────────────────────────────────────────────────────┘
```

## 💡 Ví dụ minh họa
- **Tình huống thực tế (Y tế & An toàn):** Bác sĩ dùng hệ thống AI đọc ảnh chụp phổi phát hiện nốt mờ nghi ngờ, nhưng **bác sĩ vẫn là người kiểm chứng, chẩn đoán cuối cùng và chịu trách nhiệm pháp lí**.
- **Tình huống phòng tránh Deepfake:** Nhận cuộc gọi video từ "người thân" vay tiền gấp có biểu cảm hơi cứng → **tắt máy và gọi trực tiếp số điện thoại đã lưu** để xác minh trước khi chuyển khoản.

## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Cho rằng AI có thể tự chịu trách nhiệm pháp lí:** Sai! AI **không có tư cách pháp nhân**; trách nhiệm luôn thuộc về con người/tổ chức vận hành.
- **⚠️ Tin tuyệt đối vào Chatbot AI:** AI tạo sinh vẫn có thể sinh thông tin sai (*ảo giác AI*), luôn phải kiểm chứng nguồn tin cậy.

## ⚡ Ghi nhớ trong 30 giây
1. **Ảnh/Video/Khuôn mặt/Chữ viết tay** → Thị giác máy tính; **Giọng nói/Dịch/Chatbot** → NLP.
2. **MYCIN** = hệ chuyên gia nổi tiếng trong lĩnh vực **Y tế**.
3. AI là **công cụ hỗ trợ**, không có cảm xúc thật và không thay thế trách nhiệm của con người.$MD$
  WHERE slug = 'bai-2-ung-dung-va-canh-bao-rui-ro-ai';

  UPDATE public.lessons
  SET content_md = $MD$## 🎯 Mục tiêu bài học
- Phân biệt chính xác chức năng của **Modem, Router, Switch, Hub, Access Point (WAP)** và **cáp mạng**.
- Đọc hiểu sơ đồ kết nối thiết bị từ nhà mạng (ISP) đến máy tính, máy in, điện thoại.

## 🗺️ Sơ đồ kết nối mạng chuẩn
![Infographic Thiết bị mạng thông dụng và kiến trúc mạng TCP/IP](/infographics/infographic-network-vi.jpg)

```text
[ Internet (ISP) ] ──Cáp quang──► [ MODEM ] ──► [ ROUTER ]
                                                    │
                        ┌───────────────────────────┴───────────────────────────┐
                        ▼                                                       ▼
               [ SWITCH (Mạng LAN) ]                                  [ ACCESS POINT (WLAN) ]
               (Chuyển theo địa chỉ MAC)                              (Phát sóng Wi-Fi)
                 ├── Máy tính 1 (RJ45)                                  ├── Laptop
                 ├── Máy tính 2 (RJ45)                                  └── Điện thoại
                 └── Máy in mạng
```

## 📊 Bảng đối chiếu nhanh 5 thiết bị mạng
| Thiết bị | Chức năng cốt lõi (từ khóa ra đề) | Phân biệt nhanh |
| :--- | :--- | :--- |
| **Modem** | **Biến đổi tín hiệu** (điều chế / giải điều chế) giữa đường truyền ISP và mạng cục bộ | Cổng nối ra Internet từ ISP |
| **Router** | **Định tuyến** gói tin giữa các mạng khác nhau dựa trên **địa chỉ IP** | Nối mạng LAN với Internet/LAN khác |
| **Switch** | Kết nối các máy trong **mạng LAN hình sao**, chuyển gói tin **đích danh** theo **địa chỉ MAC** | Thông minh hơn Hub, giảm xung đột |
| **Hub** | Kết nối các máy trong LAN nhưng **phát quảng bá (broadcast)** tới mọi cổng | Dễ xung đột, kém bảo mật hơn Switch |
| **Access Point (WAP)** | **Điểm truy cập không dây** phát sóng Wi-Fi tạo mạng **WLAN** | Mở rộng vùng phủ sóng không dây |

## 💡 Ví dụ minh họa
- **Bài toán phòng Tin học 40 máy bàn + 1 máy in:**
  - Kết nối 40 máy tính và máy in thành mạng **LAN** bằng **cáp xoắn đôi (RJ45)** cắm vào **Switch** (hoạt động theo địa chỉ MAC).
  - Để cả phòng ra được Internet, nối Switch với **Router** và **Modem** của nhà mạng (ISP); muốn thêm Wi-Fi cho laptop/điện thoại thì gắn thêm **Access Point (WAP)**.

## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Nhầm Switch với Router:** Trong cùng 1 phòng máy **LAN** dùng **Switch** (theo MAC); nối **khác mạng / ra Internet** dùng **Router** (theo IP).
- **⚠️ Nhầm Switch với Hub:** Switch gửi đúng tới máy đích (giảm xung đột); Hub phát tràn tới tất cả các cổng.

## ⚡ Ghi nhớ trong 30 giây
1. **Modem** = Biến đổi tín hiệu · **Router** = Định tuyến (IP) · **Switch** = Chuyển mạch LAN (MAC) · **WAP** = Phát Wi-Fi.
2. Phòng máy tính kết nối có dây chuẩn dùng **cáp xoắn đôi + đầu nối RJ45** cắm vào **Switch**.
3. Mất Internet thì các máy nối chung **Switch** vẫn giao tiếp được với nhau trong **mạng LAN**.$MD$
  WHERE slug = 'bai-1-thiet-bi-mang-va-giao-thuc-tcp-ip';

  UPDATE public.lessons
  SET content_md = $MD$## 🎯 Mục tiêu bài học
- Hiểu rõ vai trò của **giao thức mạng** nói chung và bộ giao thức **TCP/IP** nói riêng.
- Phân biệt chính xác nhiệm vụ của **TCP** với **IP**, và phân biệt **địa chỉ IP (IPv4/IPv6)** với **địa chỉ MAC**.

## 🗺️ Sơ đồ quy trình truyền dữ liệu TCP/IP
```text
  [MÁY GỬI]                                                  [MÁY NHẬN]
  1. TCP: Chia dữ liệu thành gói nhỏ, đánh số thứ tự         5. TCP: Kiểm tra lỗi, sắp xếp lại đúng thứ tự
  2. IP:  Gắn địa chỉ IP nguồn & IP đích                     4. IP:  Kiểm tra địa chỉ IP đích khớp máy nhận
  3. LAN: Xác định địa chỉ MAC → Truyền qua đường truyền ──► 3. LAN: Nhận khung dữ liệu qua địa chỉ MAC
```

## 📊 Khối kiến thức so sánh: TCP vs IP và IP vs MAC
| Thành phần | Chức năng chính | Đặc điểm dễ nhớ |
| :--- | :--- | :--- |
| **Giao thức TCP** | Đảm bảo truyền tin **tin cậy**: chia gói, đánh số, kiểm tra lỗi, yêu cầu gửi lại nếu mất gói | Giống dịch vụ gửi hàng có mã vận đơn & kiểm đếm |
| **Giao thức IP** | **Định danh thiết bị** (địa chỉ IP) và **định tuyến** gói tin đi tới đích qua nhiều mạng | Giống địa chỉ nhà ghi trên phong bì thư |
| **HTTP / HTTPS** | Truyền tải trang web (HTTPS có mã hóa bảo mật SSL/TLS) | Dùng khi duyệt web |
| **DNS** | Phân giải **tên miền** (vd `tranphu.edu.vn`) thành **địa chỉ IP** | Giống danh bạ điện thoại của Internet |

| Tiêu chí | Địa chỉ IPv4 | Địa chỉ IPv6 | Địa chỉ MAC |
| :--- | :--- | :--- | :--- |
| **Độ dài** | **32 bit** (4 nhóm thập phân `0–255`) | **128 bit** (8 nhóm hệ 16) | **48 bit** (6 cặp hệ 16) |
| **Ví dụ** | `192.168.1.10` | `2001:0db8::1` | `00:1A:2B:3C:4D:5E` |
| **Tính chất** | Có thể thay đổi khi đổi mạng | Không gian cực lớn | Gắn cứng vào card mạng (NIC) |

## 💡 Ví dụ minh họa
- **Ví dụ kiểm tra nhanh IPv4 hợp lệ:**
  - `192.168.1.105` → **Hợp lệ** (đủ 4 nhóm số nguyên trong đoạn `0–255`).
  - `192.168.260.1` → **Không hợp lệ** (vì `260 > 255`).
- **Ví dụ gửi tệp báo cáo 10 MB qua mạng:** **TCP** cắt tệp thành nhiều gói nhỏ đánh số `1, 2, 3...` và kiểm tra đủ gói khi nhận; **IP** gắn địa chỉ IP máy gửi/máy nhận để các Router dẫn đường tới đúng đích.

## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Địa chỉ IPv4 không hợp lệ:** Mỗi số trong 4 nhóm của IPv4 chỉ nằm từ **`0` đến `255`** (ví dụ `192.168.300.1` là **SAI** vì `300 > 255`).
- **⚠️ Nhầm vai trò TCP và IP:** **IP** lo địa chỉ & dẫn đường; **TCP** lo chia gói, kiểm soát lỗi và ghép lại đúng thứ tự.

## ⚡ Ghi nhớ trong 30 giây
1. **IPv4 = 32 bit** (4 số `0..255`), **IPv6 = 128 bit**, **MAC = 48 bit** (gắn trên card mạng).
2. **TCP** = Đáng tin cậy (chia/ghép/kiểm lỗi) · **IP** = Địa chỉ & định tuyến · **DNS** = Tên miền → IP.
3. **HTTPS** bảo mật hơn HTTP nhờ mã hóa dữ liệu truyền đi.$MD$
  WHERE slug = 'bai-2-giao-thuc-mang-tcp-ip-va-dia-chi-ip';

  UPDATE public.lessons
  SET content_md = $MD$## 🎯 Mục tiêu bài học
- Thực hiện đúng quy trình chia sẻ **thư mục** và **máy in** trong mạng LAN bằng hệ điều hành.
- Chọn đúng 3 mức phân quyền: **`Read`**, **`Change`**, **`Full Control`**.
- Biết các phương thức kết nối mạng cho **điện thoại / máy tính bảng**.

## 🗺️ Sơ đồ 3 bước chia sẻ thư mục & máy in trong LAN
```text
  [Bước 1: Bật chia sẻ]       [Bước 2: Chọn đối tượng]      [Bước 3: Phân quyền]
  Network & Sharing Center ─► Chuột phải Thư mục/Máy in  ─► Chọn Permissions:
  • Turn on network discovery • Properties → Sharing        • Read (chỉ xem/chép)
  • Turn on file & printer    • Share this folder/printer   • Change (xem/sửa/xóa)
    sharing                                                 • Full Control (toàn quyền)
```

## 📊 Bảng đối chiếu 3 mức quyền chia sẻ & Kết nối di động
| Mức phân quyền | Xem & Sao chép | Sửa & Xóa tệp | Đổi quyền chia sẻ | Khi nào dùng? |
| :--- | :---: | :---: | :---: | :--- |
| **`Read`** | ✅ | ❌ | ❌ | Giáo viên phát tài liệu cho học sinh xem, tránh xóa nhầm |
| **`Change`** | ✅ | ✅ | ❌ | Nhóm học sinh cùng nộp/chỉnh sửa bài tập |
| **`Full Control`** | ✅ | ✅ | ✅ | Chỉ dành cho quản trị viên / chủ sở hữu |

**Kết nối thiết bị di động vào mạng:**
- **Wi-Fi:** Cài đặt → Wi-Fi → chọn tên mạng (SSID) → nhập mật khẩu.
- **Dữ liệu di động (4G/5G):** Qua SIM nhà mạng; có thể bật **Mobile Hotspot** phát Wi-Fi cho máy tính.
- **Mạng LAN có dây:** Qua cáp chuyển đổi **USB-C sang RJ45**.


## 🛠️ Thực hành 3 tình huống mạng LAN & Thiết bị di động

### 📘 Tình huống 1: Chia sẻ thư mục đề ôn tập chỉ đọc (`Read`)
- **Yêu cầu:** Máy giáo viên chia sẻ thư mục `OnThiTin12` cho 40 máy học sinh tải bài nhưng **cấm sửa/xóa tệp gốc**.
- **Thao tác:** Bật *Turn on file and printer sharing* → Chuột phải `OnThiTin12` → *Properties → Sharing → Advanced Sharing → Share this folder → Permissions* → chọn `Everyone` → chỉ tích **`Read`**.

### 📗 Tình huống 2: Chia sẻ máy in trong phòng thực hành 40 máy
- **Cách 1 (Máy in nối USB vào máy giáo viên):** Chia sẻ qua *Printers & scanners → Share this printer*. **Lưu ý:** máy giáo viên phải luôn bật nguồn thì máy học sinh mới in được.
- **Cách 2 (Máy in mạng cắm trực tiếp vào Switch):** Mọi máy trong LAN gửi lệnh in độc lập, lệnh in xử lí theo hàng đợi (FIFO).

### 📙 Tình huống 3: Kết nối Internet cho điện thoại & máy tính bảng
- **Qua Wi-Fi:** Bật Wi-Fi → chọn đúng tên mạng (SSID) của Access Point → nhập mật khẩu.
- **Qua mạng có dây LAN:** Cắm cáp mạng RJ45 thông qua **bộ chuyển đổi USB-C sang LAN (RJ45)**.
- **Phát mạng từ điện thoại cho laptop:** Bật **Điểm truy cập di động (Mobile Hotspot)** dùng dữ liệu 4G/5G.
## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Máy in nối USB vào máy giáo viên:** Khi máy giáo viên **tắt nguồn**, các máy trạm khác trong LAN **không in được** (khác với máy in mạng nối trực tiếp vào Switch).
- **⚠️ Tín hiệu Wi-Fi:** Bị suy giảm khi xa Access Point hoặc có nhiều tường bê tông/vật cản kim loại.

## ⚡ Ghi nhớ trong 30 giây
1. Chỉ cho học sinh **xem và tải tài liệu, không được sửa/xóa** → chọn quyền **`Read`**.
2. Muốn chia sẻ tệp/máy in trong LAN phải bật **File and printer sharing**.
3. Điện thoại kết nối mạng qua **Wi-Fi**, **4G/5G** hoặc cáp chuyển **USB-C → RJ45**.$MD$
  WHERE slug = 'bai-2-chia-se-tai-nguyen-mang-va-thiet-bi-di-dong';

  UPDATE public.lessons
  SET content_md = $MD$## 🎯 Mục tiêu bài học
- Phân tích được **ưu điểm** và **nhược điểm** của giao tiếp qua không gian mạng.
- Vận dụng **4 nguyên tắc ứng xử nhân văn** vào tình huống thực tế trên mạng xã hội.

## 🗺️ Sơ đồ Công dân số văn minh
![Infographic Công dân số văn minh: Bảo vệ quyền riêng tư, Kiểm chứng thông tin, Ứng xử nhân văn và Tuân thủ pháp luật](/infographics/infographic-digital-ethics-vi.jpg)

## 📊 Khối 1: Ưu điểm vs Nhược điểm của giao tiếp trong thế giới ảo
| ✅ Ưu điểm nổi bật | ⚠️ Nhược điểm & Thách thức |
| :--- | :--- |
| **Không giới hạn khoảng cách & thời gian** (mọi lúc, mọi nơi) | **Thiếu tín hiệu phi ngôn ngữ** (ánh mắt, nét mặt, giọng điệu → dễ hiểu lầm) |
| **Tiết kiệm chi phí**, hỗ trợ đa phương tiện (văn bản, ảnh, video) | **Dễ mất tập trung**, **thiếu liên tục** khi mạng chập chờn |
| **Kết nối số đông cùng lúc** (học trực tuyến, hội thảo) | **Nguy cơ ẩn danh**, mạo danh, thiếu tin cậy và bắt nạt mạng |
| Hỗ trợ người rụt rè hoặc khiếm khuyết dễ hòa nhập | **Nghiện Internet / mạng xã hội**, giảm giao tiếp trực tiếp |

## 💡 Khối 2: 4 nguyên tắc ứng xử nhân văn (Nhớ nhanh: TÔN – ĐỒNG – KIỂM – HỖ)
1. **Tôn trọng:** Lịch sự, không công kích cá nhân, không phân biệt đối xử, phản biện văn minh trên tinh thần xây dựng.
2. **Đồng cảm:** Đặt mình vào vị trí người khác trước khi bình luận; không hùa theo đám đông chế giễu (*bắt nạt mạng*).
3. **Kiểm chứng:** Không chia sẻ tin đồn thất thiệt, tin giật gân chưa xác thực.
4. **Hỗ trợ tích cực:** Lan tỏa thông tin hữu ích, lên tiếng bảo vệ hoặc báo cáo hành vi xấu độc.

## 💡 Ví dụ minh họa
- **So sánh 2 cách ứng xử khi thấy bạn đăng quan điểm chưa đúng trong nhóm lớp:**
  - ❌ *Thiếu nhân văn:* Bình luận công khai chế giễu, miệt thị hoặc chia sẻ sang nhóm khác để đám đông công kích.
  - ✅ *Nhân văn:* Nhắn tin riêng góp ý lịch sự kèm nguồn tài liệu chính xác, tôn trọng danh dự của bạn.

## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Nhầm lẫn "Phê bình gay gắt công khai bạn cùng lớp trên Facebook là thẳng thắn":** Đây là hành vi **thiếu nhân văn**; góp ý nên trao đổi riêng nhẹ nhàng, tôn trọng danh dự người khác.

## ⚡ Ghi nhớ trong 30 giây
1. Giao tiếp mạng nhanh, rộng, rẻ nhưng **thiếu tín hiệu phi ngôn ngữ** và tiềm ẩn **rủi ro ẩn danh**.
2. Ứng xử nhân văn = **Chân thành – Đồng cảm – Tôn trọng – Phản biện xây dựng**.$MD$
  WHERE slug = 'bai-1-giu-gin-tinh-nhan-van-the-gioi-ao';

  UPDATE public.lessons
  SET content_md = $MD$## 🎯 Mục tiêu bài học
- Nhận biết các hành vi xâm phạm **quyền riêng tư**, **bản quyền số** và **Luật An ninh mạng**.
- Thực hành quy tắc **phòng chống lừa đảo trực tuyến** và bảo vệ dữ liệu cá nhân.

## 🗺️ Sơ đồ 4 trụ cột An toàn & Pháp luật số
```text
                  ┌────────────────────────────────────┐
                  │   AN TOÀN & PHÁP LUẬT MÔI TRƯỜNG SỐ │
                  └─────────────────┬──────────────────┘
       ┌────────────────────────────┼────────────────────────────┐
       ▼                            ▼                            ▼
[1. QUYỀN RIÊNG TƯ]        [2. BẢN QUYỀN SỐ]            [3. CHỐNG LỪA ĐẢO]
• Không đăng công khai     • Trích dẫn rõ nguồn         • Không bấm link lạ,
  CCCD, SĐT, địa chỉ         khi dùng bài/ảnh             không cung cấp OTP
• Không chia sẻ ảnh/tin    • Không dùng phần mềm        • Gọi điện xác minh khi
  người khác khi chưa        bẻ khóa (crack)              người quen mượn tiền
  được đồng ý              • Tôn trọng quyền tác giả    • Bật xác thực 2 lớp 2FA
```

## 📊 Bảng tình huống Pháp luật hay ra trong đề thi
| Hành vi trên không gian mạng | Đánh giá pháp lí & đạo đức |
| :--- | :--- |
| Đăng ảnh CCCD, SĐT, địa chỉ của người khác lên mạng khi chưa xin phép | **Vi phạm quyền riêng tư & bảo vệ dữ liệu cá nhân** |
| Dùng tài khoản ảo (ẩn danh) tung tin giả, vu khống, xúc phạm danh dự | **Vi phạm Luật An ninh mạng** — vẫn bị truy cứu trách nhiệm pháp lí |
| Sao chép bài viết/ảnh của tác giả khác làm của mình, không ghi nguồn | **Vi phạm quyền sở hữu trí tuệ / bản quyền số** |
| Trích dẫn nguồn rõ ràng, dùng tài nguyên có giấy phép mở (Creative Commons) | **Đúng pháp luật & văn hóa số** |

## 💡 Ví dụ minh họa
- **Tình huống làm bài thuyết trình Tin học:** Bạn An lấy 2 biểu đồ từ báo điện tử uy tín và ảnh chụp của tác giả khác đưa vào slide.
  - ✅ *Đúng bản quyền:* Ghi rõ **`Nguồn: Tên tác giả / Tên báo, năm xuất bản`** ngay dưới biểu đồ và ưu tiên ảnh giấy phép mở (Creative Commons).

## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Nghĩ dùng tài khoản ẩn danh thì không bị pháp luật xử lí:** **SAI!** Cơ quan chức năng hoàn toàn truy vết được danh tính thật để xử phạt hành chính hoặc truy cứu hình sự.

## ⚡ Ghi nhớ trong 30 giây
1. **3 Không:** Không lộ CCCD/OTP · Không bấm link lạ · Không chuyển tiền trước khi gọi xác minh trực tiếp.
2. **Tôn trọng bản quyền:** Ghi rõ nguồn tác giả, không phát tán nội dung lậu.
3. **Không gian mạng không vô danh:** Mọi hành vi vu khống, chia sẻ tin giả đều chịu trách nhiệm trước pháp luật.$MD$
  WHERE slug = 'bai-2-bao-ve-du-lieu-va-phap-luat-so';

  UPDATE public.lessons
  SET content_md = $MD$## 🎯 Mục tiêu bài học
- Hiểu cấu trúc cây **DOM** của một tài liệu HTML5 chuẩn (`<!DOCTYPE html>`, `<html>`, `<head>`, `<body>`).
- Sử dụng đúng các thẻ tiêu đề (`h1..h6`), đoạn văn (`p`), xuống dòng (`br`) và nhấn mạnh văn bản.

## 🗺️ Sơ đồ Cây DOM & Cấu trúc trang HTML5
![Infographic Cấu trúc cây DOM HTML5 và bố cục ngữ nghĩa trang web](/infographics/infographic-html-dom-vi.jpg)

```html
<!DOCTYPE html>                 <!-- Khai báo chuẩn HTML5 -->
<html lang="vi">                <!-- Phần tử gốc (root) -->
  <head>                        <!-- Thông tin đầu trang (không hiện trong khung nội dung) -->
    <meta charset="UTF-8">      <!-- Hỗ trợ gõ tiếng Việt không lỗi font -->
    <title>Ôn thi Tin 12</title><!-- Tiêu đề trên thanh tab trình duyệt -->
  </head>
  <body>                        <!-- Toàn bộ nội dung hiển thị trên trang web -->
    <h1>Tiêu đề lớn nhất</h1>
    <p>Đoạn văn có <strong>chữ đậm</strong>, <em>chữ nghiêng</em> và H<sub>2</sub>O, x<sup>2</sup>.</p>
  </body>
</html>
```

## 📊 Bảng thẻ định dạng văn bản hay gặp nhất trong đề thi
| Nhóm thẻ | Cú pháp HTML | Tác dụng hiển thị |
| :--- | :--- | :--- |
| **Tiêu đề** | `<h1>` → `<h6>` | Cỡ chữ giảm dần từ `h1` (lớn nhất) đến `h6` (nhỏ nhất) |
| **Đoạn & Ngắt** | `<p>`, `<br>`, `<hr>` | `<p>`: đoạn văn · `<br>`: xuống dòng (thẻ đơn) · `<hr>`: đường kẻ ngang |
| **Đậm / Nghiêng** | `<b>` / `<strong>`, `<i>` / `<em>` | In đậm (`strong` nhấn mạnh ngữ nghĩa) · In nghiêng (`em` nhấn mạnh) |
| **Chỉ số** | `<sub>`, `<sup>` | `H<sub>2</sub>O` → H₂O (chỉ số dưới) · `x<sup>2</sup>` → x² (chỉ số trên) |
| **Gạch chân / Đánh dấu** | `<u>`, `<mark>` | Gạch chân văn bản · Tô sáng (highlight) |


## 🛠️ Thực hành 2 bài mẫu HTML văn bản trước khi làm trắc nghiệm

### 📘 Ví dụ thực hành 1: Trang giới thiệu lớp học với đủ cấp tiêu đề & nhấn mạnh
```html
<!DOCTYPE html>
<html lang="vi">
<head>
  <meta charset="UTF-8">
  <title>Lớp 12A1 - THPT Trần Phú</title>
</head>
<body>
  <h1>CHÀO MỪNG ĐẾN VỚI LỚP 12A1</h1>
  <h2>Mục tiêu ôn thi Tốt nghiệp THPT</h2>
  <p>Môn <strong>Tin học 12</strong> theo chương trình <em>GDPT 2018</em> rất trực quan.<br>
     Kí hiệu cần nhớ: <mark>HTML5 + CSS3</mark>.</p>
  <hr>
</body>
</html>
```

### 📗 Ví dụ thực hành 2: Trình bày công thức Hóa học & Toán học (`sub` vs `sup`)
```html
<p>Phản ứng hóa học: 2H<sub>2</sub> + O<sub>2</sub> &rarr; 2H<sub>2</sub>O</p>
<p>Định lí Py-ta-go: a<sup>2</sup> + b<sup>2</sup> = c<sup>2</sup> (diện tích 100 m<sup>2</sup>)</p>
```
→ **Kết quả hiển thị:** 2H₂ + O₂ → 2H₂O và a² + b² = c² (diện tích 100 m²).
## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Nhầm `<title>` nằm trong `<body>`:** Sai! `<title>` và `<meta>` đặt bên trong **`<head>`**; tiêu đề bài viết hiển thị trong trang dùng **`<h1>`..`<h6>`**.
- **⚠️ Nhầm `<sub>` và `<sup>`:** **`sub`** (subscript) = chỉ số **dưới** (H₂O); **`sup`** (superscript) = chỉ số **trên** (m²).

## ⚡ Ghi nhớ trong 30 giây
1. Khung chuẩn: `<!DOCTYPE html>` → `<html>` → `<head>` (chứa `meta`, `title`, `style`, `link`) + `<body>` (nội dung).
2. `<br>`, `<hr>`, `<img>`, `<meta>`, `<input>` là **thẻ đơn** (không cần thẻ đóng).
3. `<h1>` lớn nhất, `<h6>` nhỏ nhất; `sub` ở dưới, `sup` ở trên.$MD$
  WHERE slug = 'bai-1-cau-truc-html-lien-ket-bang-bieu-mau';

  UPDATE public.lessons
  SET content_md = $MD$## 🎯 Mục tiêu bài học
- Phân biệt danh sách có thứ tự (`<ol>`), không thứ tự (`<ul>`) và danh sách mô tả (`<dl>`).
- Viết đúng cấu trúc bảng (`<table>`, `<tr>`, `<th>`, `<td>`) cùng thuộc tính gộp ô **`colspan`**, **`rowspan`**.
- Tạo siêu liên kết (`<a href="...">`) mở trang ngoài, liên kết nội bộ và mở tab mới (`target="_blank"`).

## 📊 Khối 1: Danh sách & Siêu liên kết
| Loại | Thẻ chính | Thuộc tính quan trọng |
| :--- | :--- | :--- |
| **Danh sách không thứ tự** | `<ul>` + `<li>` | CSS `list-style-type`: `disc`, `circle`, `square`, `none` |
| **Danh sách có thứ tự** | `<ol>` + `<li>` | `type="1 | A | a | I | i"`, `start="5"` |
| **Siêu liên kết** | `<a href="URL">...</a>` | `href` (địa chỉ đích), `target="_blank"` (mở thẻ mới), `#id` (nhảy trong trang) |

## 💻 Khối 2: Mã nguồn Bảng gộp ô & Liên kết
```html
<!-- Siêu liên kết mở ở tab mới -->
<a href="https://tranphu.edu.vn" target="_blank">Website Trường THPT Trần Phú</a>

<!-- Bảng có gộp 2 cột (colspan) và gộp 2 hàng (rowspan) -->
<table border="1">
  <caption>Bảng điểm Tin học 12</caption>
  <tr>
    <th rowspan="2">Họ và tên</th>     <!-- Gộp 2 hàng dọc -->
    <th colspan="2">Điểm thành phần</th> <!-- Gộp 2 cột ngang -->
  </tr>
  <tr>
    <th>Thường xuyên</th>
    <th>Giữa kì</th>
  </tr>
  <tr>
    <td>Nguyễn Minh An</td>
    <td>9.0</td>
    <td>9.5</td>
  </tr>
</table>
```


## 🛠️ Thực hành 3 dạng bài HTML: Danh sách – Bảng gộp ô – Liên kết

### 📘 Ví dụ 1: Danh sách có thứ tự bắt đầu từ số 5 & danh sách lồng nhau
```html
<ol type="A" start="5">
  <li>Chủ đề E (bắt đầu từ chữ E)</li>
  <li>Chủ đề F:
    <ul>
      <li>HTML5 cơ bản</li>
      <li>CSS định dạng</li>
    </ul>
  </li>
</ol>
```

### 📗 Ví dụ 2: Bảng Thời khóa biểu gộp cột (`colspan`) & gộp hàng (`rowspan`)
```html
<table border="1">
  <tr>
    <th rowspan="2">Buổi</th>
    <th colspan="2">Lịch ôn thi Tin học</th>
  </tr>
  <tr>
    <th>Thứ 3</th>
    <th>Thứ 5</th>
  </tr>
  <tr>
    <td>Chiều</td>
    <td>HTML &amp; CSS</td>
    <td>SQL &amp; Python</td>
  </tr>
</table>
```

### 📙 Ví dụ 3: 3 loại siêu liên kết hay thi (Ngoài, Tab mới, Nhảy trong trang)
```html
<a href="https://tranphu.edu.vn" target="_blank">Mở cổng thông tin trường ở tab mới</a><br>
<a href="bai-tap.html">Chuyển sang trang nội bộ cùng thư mục</a><br>
<a href="#phan-cuoi">Nhảy xuống mục có id="phan-cuoi" trong cùng trang</a>
```
## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Nhầm `<a href>` với `<link href>`:** Tạo siêu liên kết bấm được trên trang dùng **`<a href="...">`**; còn `<link rel="stylesheet" href="...">` dùng để nhúng tệp CSS ngoài trong `<head>`.
- **⚠️ Nhầm `colspan` và `rowspan`:** **`col`** (column) = gộp **cột** (theo chiều ngang); **`row`** = gộp **hàng** (theo chiều dọc).
- **⚠️ Nhầm `<th>` và `<td>`:** `<th>` là ô tiêu đề (mặc định **in đậm, căn giữa**); `<td>` là ô dữ liệu thường.

## ⚡ Ghi nhớ trong 30 giây
1. **`<ul>`** (chấm tròn) · **`<ol>`** (đánh số) · mỗi mục đều bọc trong **`<li>`**.
2. **`<tr>`** = dòng · **`<th>`** = ô tiêu đề · **`<td>`** = ô dữ liệu · **`colspan`** gộp cột · **`rowspan`** gộp hàng.
3. Siêu liên kết bắt buộc dùng thẻ **`<a>`** với thuộc tính **`href`** (không phải `src`).$MD$
  WHERE slug = 'bai-2-danh-sach-bang-va-lien-ket-html';

  UPDATE public.lessons
  SET content_md = $MD$## 🎯 Mục tiêu bài học
- Viết đúng cú pháp chèn ảnh (`<img>`), âm thanh (`<audio>`), video (`<video>`) và khung nhúng (`<iframe>`).
- Hiểu rõ vai trò các thẻ bố cục ngữ nghĩa HTML5 (`<header>`, `<nav>`, `<main>`, `<section>`, `<article>`, `<footer>`).

## 📊 Bảng tổng hợp 4 thẻ Đa phương tiện & Nhúng
| Thẻ | Cú pháp chuẩn cần nhớ | Thuộc tính then chốt |
| :--- | :--- | :--- |
| **Ảnh** | `<img src="anh.jpg" alt="Mô tả" width="400">` | `src` (đường dẫn ảnh), `alt` (chữ thay thế khi lỗi ảnh / hỗ trợ người khiếm thị) |
| **Âm thanh** | `<audio src="nhac.mp3" controls></audio>` | `controls` (hiện thanh phát/âm lượng), `autoplay`, `loop`, `muted` |
| **Video** | `<video width="600" controls poster="bia.jpg"><source src="clip.mp4" type="video/mp4"></video>` | `controls`, `poster` (ảnh bìa trước khi bấm phát), `width`/`height` |
| **Khung nhúng** | `<iframe src="https://..." width="600" height="400"></iframe>` | Nhúng trực tiếp trang web khác, bản đồ Google Maps hoặc video YouTube |

## 🗺️ Sơ đồ bố cục thẻ ngữ nghĩa HTML5
```text
┌────────────────────────────────────────────────────────┐
│  <header>  Logo, tên trang web, banner đầu trang       │
├────────────────────────────────────────────────────────┤
│  <nav>     Thanh điều hướng (Menu các liên kết chính)  │
├──────────────────────────────────┬─────────────────────┤
│  <main>  Nội dung chính          │ <aside>             │
│   ├── <section> Khu vực chủ đề   │ Thanh bên, mục lục  │
│   └── <article> Bài viết độc lập │                     │
├──────────────────────────────────┴─────────────────────┤
│  <footer>  Bản quyền, địa chỉ liên hệ cuối trang       │
└────────────────────────────────────────────────────────┘
```


## 🛠️ Thực hành 2 bài mẫu Đa phương tiện & Khung ngữ nghĩa HTML5

### 📘 Ví dụ 1: Chèn đủ Ảnh, Âm thanh, Video có ảnh bìa & Khung nhúng `iframe`
```html
<!-- Ảnh có thuộc tính thay thế alt -->
<img src="anh-truong.jpg" alt="Sân trường THPT Trần Phú" width="480">

<!-- Âm thanh có thanh điều khiển và lặp lại -->
<audio controls loop>
  <source src="nhac-nen.mp3" type="audio/mpeg">
</audio>

<!-- Video có ảnh bìa poster và nút phát -->
<video width="600" controls poster="bia-clip.jpg">
  <source src="gioi-thieu-clb.mp4" type="video/mp4">
</video>

<!-- Nhúng trực tiếp một trang web khác -->
<iframe src="https://tranphu.edu.vn" width="600" height="350"></iframe>
```

### 📗 Ví dụ 2: Bố cục chuẩn trang báo tường điện tử bằng thẻ ngữ nghĩa HTML5
```html
<header><h1>Báo tường 20/11 — Lớp 12A1</h1></header>
<nav>
  <a href="#trang-chu">Trang chủ</a> | <a href="#bai-viet">Bài viết</a>
</nav>
<main>
  <section>
    <article>
      <h2>Kỉ niệm mái trường Trần Phú</h2>
      <p>Nội dung bài viết độc lập đặt trong thẻ &lt;article&gt;.</p>
    </article>
  </section>
</main>
<footer><p>&copy; 2025 THPT Trần Phú</p></footer>
```
## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Nhầm `src` với `href`:** `<img>`, `<audio>`, `<video>`, `<iframe>`, `<source>` đều dùng **`src`** (không dùng `href`).
- **⚠️ Quên thuộc tính `controls`:** Thiếu `controls` trong `<audio>` / `<video>` sẽ **không hiện nút phát và thanh âm lượng**.

## ⚡ Ghi nhớ trong 30 giây
1. `<img>` là thẻ đơn, luôn nên có **`src`** và **`alt`**.
2. `<audio>` & `<video>` cần **`controls`** để người dùng điều khiển phát/dừng.
3. `<iframe>` nhúng trang web khác vào bên trong trang hiện tại.$MD$
  WHERE slug = 'bai-2-da-phuong-tien-va-bo-cuc-html5';

  UPDATE public.lessons
  SET content_md = $MD$## 🎯 Mục tiêu bài học
- Biết tạo biểu mẫu thu thập dữ liệu người dùng bằng thẻ `<form>`.
- Phân biệt rõ **`radio`** (chọn 1) với **`checkbox`** (chọn nhiều) và cách liên kết `<label for="...">` với `id`.

## 📊 Khối kiến thức: Các loại điều khiển nhập liệu trong `<form>`
| Phần tử / Thuộc tính | Vai trò & Hành vi trên trình duyệt |
| :--- | :--- |
| `<input type="text">` | Ô nhập văn bản một dòng (họ tên, tên đăng nhập) |
| `<input type="password">` | Ô nhập mật khẩu (ẩn kí tự thành dấu chấm tròn `••••`) |
| `<input type="radio" name="g">` | **Chọn duy nhất 1** phương án trong cùng nhóm có **cùng `name`** |
| `<input type="checkbox">` | **Chọn nhiều** phương án độc lập cùng lúc |
| `<input type="submit">` | Nút gửi dữ liệu biểu mẫu lên máy chủ |
| `<textarea rows="4">` | Vùng nhập văn bản **nhiều dòng** (góp ý, mô tả) |
| `<select>` + `<option>` | Danh sách chọn thả xuống (Dropdown) |
| `<label for="x">` | Nhãn gắn với ô có `id="x"` → bấm vào chữ nhãn cũng kích hoạt ô nhập |

## 💻 Mã nguồn Biểu mẫu đăng kí chuẩn thi THPT
```html
<form action="/dang-ki" method="POST">
  <label for="hoten">Họ và tên:</label>
  <input type="text" id="hoten" name="hoten" required><br>

  <!-- Radio cùng name="nhanh" → chỉ chọn được 1 -->
  <p>Chọn định hướng thi:</p>
  <input type="radio" id="cs" name="nhanh" value="CS">
  <label for="cs">Khoa học máy tính (CS)</label>
  <input type="radio" id="ict" name="nhanh" value="ICT">
  <label for="ict">Tin học ứng dụng (ICT)</label><br>

  <!-- Checkbox → chọn nhiều CLB -->
  <input type="checkbox" id="clb1" name="clb" value="coding">
  <label for="clb1">CLB Lập trình</label>

  <input type="submit" value="Gửi đăng kí">
</form>
```


## 🛠️ Thực hành 3 mẫu Biểu mẫu (Form) chuẩn đề thi THPT

### 📘 Mẫu 1: Biểu mẫu Đăng nhập (`text`, `password`, `submit`)
```html
<form action="/login" method="POST">
  <label for="user">Tên đăng nhập:</label>
  <input type="text" id="user" name="username" required><br>
  <label for="pass">Mật khẩu:</label>
  <input type="password" id="pass" name="password" required><br>
  <input type="submit" value="Đăng nhập">
</form>
```

### 📗 Mẫu 2: Biểu mẫu chọn 1 (`radio`) kết hợp chọn nhiều (`checkbox`)
```html
<form>
  <!-- Chọn 1 định hướng (bắt buộc CÙNG name="huong") -->
  <input type="radio" id="r1" name="huong" value="ICT"><label for="r1">ICT</label>
  <input type="radio" id="r2" name="huong" value="CS"><label for="r2">CS</label><br>

  <!-- Chọn nhiều CLB cùng lúc -->
  <input type="checkbox" id="c1" name="clb" value="tin"><label for="c1">CLB Tin học</label>
  <input type="checkbox" id="c2" name="clb" value="anh"><label for="c2">CLB Tiếng Anh</label>
</form>
```

### 📙 Mẫu 3: Danh sách thả xuống (`select`) & Vùng góp ý nhiều dòng (`textarea`)
```html
<label for="lop">Chọn lớp:</label>
<select id="lop" name="lop">
  <option value="12A1">12A1</option>
  <option value="12A2">12A2</option>
</select><br>
<label for="gopy">Ý kiến đóng góp:</label><br>
<textarea id="gopy" name="gopy" rows="4" cols="40" placeholder="Nhập góp ý..."></textarea>
```
## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Radio khác `name`:** Nếu 2 nút `type="radio"` đặt `name` **khác nhau**, trình duyệt cho chọn cả 2 (mất tác dụng chọn 1!).
- **⚠️ Nhầm `for` gắn với `name`:** Thuộc tính `for` của `<label>` phải trùng khít với **`id`** của `<input>` (không phải `name`).

## ⚡ Ghi nhớ trong 30 giây
1. **`radio`** (trùng `name`) = chọn 1 · **`checkbox`** = chọn nhiều · **`password`** = ẩn kí tự.
2. **`<label for="A">`** luôn khớp với **`id="A"`**.
3. Nhập văn bản nhiều dòng dùng **`<textarea>`**; danh sách thả xuống dùng **`<select>` + `<option>`**.$MD$
  WHERE slug = 'bai-4-bieu-mau-html-form';

  UPDATE public.lessons
  SET content_md = $MD$## 🎯 Mục tiêu bài học
- Phân biệt rõ **3 cách áp dụng CSS** vào HTML (**Inline, Internal, External**).
- Viết chuẩn cú pháp CSS và thuộc các thuộc tính định dạng **màu chữ, màu nền, phông chữ, căn lề**.

## 📊 Khối 1: So sánh 3 cách gắn CSS vào trang web
| Cách nhúng CSS | Vị trí viết | Cú pháp mẫu | Khi nào dùng? |
| :--- | :--- | :--- | :--- |
| **1. Inline CSS** | Thuộc tính `style` ngay trong thẻ mở | `<p style="color: red;">Chào</p>` | Định dạng nhanh **1 phần tử duy nhất** (độ ưu tiên cao nhất) |
| **2. Internal CSS** | Trong cặp thẻ `<style>...</style>` đặt ở `<head>` | `<style> p { color: blue; } </style>` | Định dạng riêng cho **1 trang HTML** |
| **3. External CSS** | Tệp `.css` riêng, liên kết bằng `<link>` ở `<head>` | `<link rel="stylesheet" href="style.css">` | **Khuyên dùng** cho nhiều trang web dùng chung 1 giao diện |

## 💻 Khối 2: Cú pháp & Thuộc tính văn bản – màu sắc chuẩn
```css
/* Cú pháp: bộ_chọn { thuộc_tính: giá_trị; } */
h1 {
  color: #1e3a8a;              /* Màu chữ (tên màu / mã HEX / rgb) */
  background-color: #fef3c7;   /* Màu nền */
  font-family: Arial, sans-serif; /* Phông chữ */
  font-size: 24px;             /* Cỡ chữ */
  font-weight: bold;           /* Độ đậm: normal | bold */
  font-style: italic;          /* Kiểu nghiêng: normal | italic */
  text-align: center;          /* Căn lề: left | center | right | justify */
  text-decoration: none;       /* Gạch chân: underline | none */
}
```


## 🛠️ Thực hành 3 cách nhúng CSS & Định dạng văn bản

### 📘 Ví dụ 1: External CSS (tệp `style.css` dùng chung cho cả website)
```html
<!-- Trong thẻ <head> của tệp index.html -->
<link rel="stylesheet" href="style.css">
```
```css
/* Nội dung tệp style.css */
body { font-family: Arial, sans-serif; background-color: #f8fafc; }
h1   { color: #1e3a8a; text-align: center; font-size: 28px; }
a    { color: #2563eb; text-decoration: none; font-weight: bold; }
```

### 📗 Ví dụ 2: Internal CSS vs Inline CSS (Kiểm tra quy tắc nào thắng)
```html
<head>
  <style>
    p { color: blue; font-style: italic; }   /* Internal CSS */
  </style>
</head>
<body>
  <p>Đoạn 1: Chữ màu xanh dương, in nghiêng.</p>
  <p style="color: crimson;">Đoạn 2: Chữ màu đỏ đậm (Inline thắng Internal), vẫn in nghiêng.</p>
</body>
```
## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Nhầm `color` với `font-color` / `text-color`:** CSS **CHỈ** dùng **`color`** để chỉnh màu chữ (không có `font-color`).
- **⚠️ Nhầm cách liên kết External CSS:** Dùng **`<link rel="stylesheet" href="style.css">`** trong `<head>` (không dùng `src=` và không dùng thẻ `<a>`).
- **⚠️ Nhầm `font-style: italic` với `font-weight: bold`:** `style` = nghiêng; `weight` = đậm.

## ⚡ Ghi nhớ trong 30 giây
1. **3 cách nhúng:** Inline (`style="..."`) · Internal (`<style>`) · External (`<link rel="stylesheet" href="...">`).
2. **Màu chữ = `color`** · **Màu nền = `background-color`** · **Đậm = `font-weight: bold`** · **Nghiêng = `font-style: italic`**.
3. Cuối mỗi khai báo thuộc tính CSS ngăn cách bằng dấu chấm phẩy **`;`**.$MD$
  WHERE slug = 'bai-5-gioi-thieu-css-va-dinh-dang-van-ban';

  UPDATE public.lessons
  SET content_md = $MD$## 🎯 Mục tiêu bài học
- Sử dụng thành thạo các bộ chọn: **thẻ**, **`.class`**, **`#id`**, **tổ hợp (`p, h1` vs `div p`)** và **lớp giả (`:hover`, `:focus`, `:active`)**.
- Nắm chắc **Tháp độ ưu tiên CSS** và cấu tạo 4 lớp của **Mô hình hộp (Box Model)**.

## 🗺️ Infographic Mô hình hộp & Tháp độ ưu tiên CSS
![Infographic Mô hình hộp CSS Box Model và Tháp độ ưu tiên bộ chọn CSS](/infographics/infographic-css-box-model-vi.jpg)

## 📊 Khối 1: Bảng tra nhanh Bộ chọn & Lớp giả CSS
| Bộ chọn | Kí hiệu | Ý nghĩa | Độ ưu tiên |
| :--- | :--- | :--- | :---: |
| **Inline style** | `style="..."` | Gắn trực tiếp trên thẻ HTML | Cao nhất (sau `!important`) |
| **ID** | `#tieu-de` | Chọn phần tử có `id="tieu-de"` (duy nhất 1 phần tử) | Rất cao (100) |
| **Class** | `.noi-bat` | Chọn mọi phần tử có `class="noi-bat"` (1 thẻ có thể mang nhiều class) | Trung bình (10) |
| **Lớp giả** | `a:hover`, `input:focus` | Trạng thái khi di chuột vào (`:hover`), đang chọn ô nhập (`:focus`), đang nhấn (`:active`) | Trung bình (10) |
| **Phần tử (Tag)** | `p`, `h1` | Chọn tất cả thẻ cùng tên | Thấp (1) |
| **Nhóm vs Con cháu** | `p, h1` vs `div p` | `p, h1`: cả `p` và `h1` · `div p`: thẻ `p` nằm bên trong `div` | Tính theo từng thành phần |

## 💻 Khối 2: Mô hình hộp (Box Model) từ trong ra ngoài
```css
.card {
  width: 300px;               /* 1. Content: Vùng chứa nội dung */
  padding: 16px;              /* 2. Padding: Khoảng đệm TRONG viền */
  border: 2px solid #2563eb;  /* 3. Border:  Đường viền hộp */
  margin: 20px;               /* 4. Margin:  Lề NGOÀI tách các hộp với nhau */
}
.card:hover {
  background-color: #eff6ff;  /* Đổi nền khi di chuột vào */
}
```


## 🛠️ Thực hành 3 dạng bài tập CSS hay ra trong đề thi

### 📘 Bài tập 1: Xác định màu chữ theo Tháp độ ưu tiên bộ chọn
```html
<style>
  p { color: black; }             /* Ưu tiên: 1 (Thẻ) */
  .noi-bat { color: blue; }       /* Ưu tiên: 10 (Class) */
  #tieu-diem { color: green; }    /* Ưu tiên: 100 (ID) → THẮNG! */
</style>
<p id="tieu-diem" class="noi-bat">Đoạn văn này hiển thị màu xanh lá (green)!</p>
```

### 📗 Bài tập 2: Tính tổng chiều rộng hộp (CSS Box Model mặc định)
```css
.hop {
  width: 200px;            /* Nội dung: 200px */
  padding: 15px;           /* Đệm trái 15px + phải 15px = 30px */
  border: 2px solid blue;  /* Viền trái 2px + phải 2px = 4px */
  margin: 10px;            /* Lề ngoài tách hộp khác */
}
/* Tổng chiều rộng hộp (tính cả viền) = 200 + 15*2 + 2*2 = 234px */
```

### 📙 Bài tập 3: Hiệu ứng tương tác bảng & ô nhập với `:hover` và `:focus`
```css
table { width: 100%; border-collapse: collapse; }
th, td { border: 1px solid #cbd5e1; padding: 8px; }
tr:hover { background-color: #eff6ff; }                  /* Đổi màu nền dòng khi rê chuột */
input[type="text"]:focus { border: 2px solid #2563eb; }  /* Viền xanh khi bấm chọn ô nhập */
```
## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Nhầm `padding` và `margin`:** **`padding`** nằm **bên trong** đường viền (đẩy chữ khỏi viền); **`margin`** nằm **bên ngoài** đường viền (tạo khoảng cách giữa hai phần tử).
- **⚠️ Nhầm `.` (class) và `#` (id):** **Dấu chấm `.`** = `class` (dùng lại nhiều lần); **Dấu thăng `#`** = `id` (duy nhất).
- **⚠️ Trạng thái `display: none` vs `visibility: hidden`:** `display: none` xóa khỏi bố cục (không chiếm chỗ); `visibility: hidden` làm tàng hình nhưng **vẫn chiếm chỗ**.

## ⚡ Ghi nhớ trong 30 giây
1. **Box Model từ trong ra ngoài:** `Content` → `Padding` → `Border` → `Margin`.
2. **Tháp ưu tiên:** `!important` > Inline > `#id` > `.class` / `:hover` > thẻ (`p`, `h1`); cùng mức ưu tiên thì **quy tắc viết sau thắng**.
3. Một phần tử HTML có thể gắn **nhiều `class`** (cách nhau bằng dấu cách), nhưng chỉ nên có **1 `id` duy nhất**.$MD$
  WHERE slug = 'bai-2-dinh-dang-css-bo-chon-box-model';

  UPDATE public.lessons
  SET content_md = $MD$## 🎯 Mục tiêu bài học
- Nêu rõ công việc chính của nghề **Sửa chữa và bảo trì máy tính** (nhóm nghề Dịch vụ).
- Xác định yêu cầu kiến thức, kĩ năng mềm, ngành đào tạo liên quan và nhu cầu nhân lực.

## 🗺️ Infographic 2 nhóm nghề cốt lõi trong Tin học 12
![Infographic Hai trụ cột nghề nghiệp CNTT: Nhóm nghề Dịch vụ và Nhóm nghề Quản trị](/infographics/infographic-it-careers-vi.svg)

## 📊 Khối kiến thức: Nghề Sửa chữa & Bảo trì máy tính (Nhóm Dịch vụ)
| Yếu tố hướng nghiệp | Nội dung trọng tâm |
| :--- | :--- |
| **Công việc chính** | • **Phần cứng:** Lắp đặt, thay thế linh kiện (RAM, SSD, nguồn...), vệ sinh, chẩn đoán lỗi thiết bị.<br>• **Phần mềm:** Cài đặt/cập nhật hệ điều hành, trình điều khiển (driver), diệt virus, sao lưu dữ liệu.<br>• **Hỗ trợ người dùng (Helpdesk):** Tư vấn cấu hình, hướng dẫn sử dụng, khắc phục sự cố máy trạm. |
| **Kiến thức & Kĩ năng** | Hiểu cấu trúc máy tính, hệ điều hành, mạng cơ bản; **kĩ năng giao tiếp**, lắng nghe, chẩn đoán sự cố và tự cập nhật công nghệ mới. |
| **Ngành học liên quan** | Kĩ thuật sửa chữa lắp ráp máy tính (Cao đẳng/Trung cấp nghề), Công nghệ kĩ thuật máy tính, Công nghệ thông tin. |
| **Nhu cầu nhân lực** | Ổn định và cao tại doanh nghiệp, trường học, bệnh viện, trung tâm bảo hành nhờ số lượng thiết bị số ngày càng lớn. |

## 💡 Ví dụ minh họa
- **Tình huống thực tế của Kĩ thuật viên bảo trì máy tính:** Máy tính phòng kế toán khởi động chậm và báo lỗi thiếu bộ nhớ. Kĩ thuật viên kiểm tra phần cứng → nâng cấp ổ cứng HDD lên **SSD**, nâng cấp **RAM**, cài lại hệ điều hành, sao lưu dữ liệu và hướng dẫn nhân viên cách sử dụng an toàn.

## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Nhầm việc của Kĩ thuật viên sửa chữa với Kĩ sư quản trị mạng:** Kĩ thuật viên sửa chữa tập trung vào **máy tính cá nhân, linh kiện, cài phần mềm & hỗ trợ người dùng**; còn thiết kế hạ tầng mạng, tường lửa, bảo mật hệ thống lớn thuộc **Nhóm nghề Quản trị**.

## ⚡ Ghi nhớ trong 30 giây
1. **Nhóm Dịch vụ** = Sửa chữa, bảo trì phần cứng + cài đặt phần mềm + hỗ trợ khách hàng.
2. Không chỉ cần giỏi kĩ thuật mà còn cần **kĩ năng giao tiếp và tư vấn khách hàng**.$MD$
  WHERE slug = 'bai-1-nhom-nghe-dich-vu-va-quan-tri-cntt';

  UPDATE public.lessons
  SET content_md = $MD$## 🎯 Mục tiêu bài học
- Phân biệt rõ công việc của **Quản trị mạng**, **Bảo mật hệ thống thông tin** và **Quản trị & bảo trì hệ thống**.
- Biết cách tự tìm kiếm, đánh giá thông tin hướng nghiệp và chứng chỉ CNTT uy tín.

## 📊 Bảng đối chiếu 3 vị trí thuộc Nhóm nghề Quản trị
| Vị trí nghề nghiệp | Công việc cốt lõi | Ngành đào tạo liên quan |
| :--- | :--- | :--- |
| **Quản trị mạng** | Thiết kế, cấu hình thiết bị mạng (Router, Switch), phân quyền truy cập, giám sát hiệu năng và xử lí sự cố đường truyền | Mạng máy tính và Truyền thông dữ liệu |
| **Bảo mật hệ thống thông tin** | Thiết lập tường lửa, mã hóa, kiểm tra lỗ hổng, phát hiện và ứng phó tấn công mạng, tuân thủ luật an ninh mạng | An toàn thông tin (An ninh mạng) |
| **Quản trị & Bảo trì hệ thống** | Vận hành máy chủ (Server), hệ CSDL, sao lưu phục hồi dữ liệu, đảm bảo hệ thống thông tin hoạt động 24/7 | Hệ thống thông tin, Công nghệ thông tin |

## 💡 Kĩ năng tra cứu hướng nghiệp thông minh
- Tra cứu **chương trình đào tạo** (chuẩn đầu ra, tổ hợp xét tuyển) trên cổng thông tin các trường ĐH/CĐ uy tín.
- Đọc **tin tuyển dụng thực tế** để biết yêu cầu chứng chỉ (CCNA, CompTIA, AWS...) và kĩ năng ngoại ngữ.
- Giao lưu trao đổi qua các kênh truyền thông số đáng tin cậy với thầy cô, cựu học sinh, chuyên gia.

## 💡 Ví dụ minh họa
- **Phân vai xử lí sự cố tại doanh nghiệp:**
  - *Đứt kết nối mạng giữa 2 tầng lầu, cần cấu hình lại Router/Switch* → **Kĩ sư Quản trị mạng**.
  - *Phát hiện dấu hiệu truy cập trái phép, tấn công mã độc đòi tiền chuộc* → **Chuyên viên Bảo mật hệ thống thông tin**.
  - *Máy chủ CSDL quá tải, cần sao lưu và phục hồi dữ liệu* → **Quản trị & Bảo trì hệ thống**.

## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Nhầm "Quản trị mạng phải tự lập trình ứng dụng di động / thiết kế web thương mại":** Sai! Quản trị mạng tập trung **vận hành, phân quyền, bảo vệ và khắc phục sự cố hạ tầng mạng**.

## ⚡ Ghi nhớ trong 30 giây
1. **Nhóm Quản trị gồm 3 nhánh lớn:** Quản trị mạng · Bảo mật HTTT · Quản trị & bảo trì hệ thống.
2. Chuyển đổi số làm **nhu cầu nhân lực Quản trị và An toàn thông tin tăng rất mạnh**.
3. Khi chọn chứng chỉ CNTT, quan trọng nhất là **mức độ công nhận của nhà tuyển dụng**, lộ trình học và chi phí.$MD$
  WHERE slug = 'bai-2-nhom-nghe-quan-tri-cntt';

  UPDATE public.lessons
  SET content_md = $MD$## 🎯 Mục tiêu bài học
- Nắm quy trình chuẩn thiết kế website bằng phần mềm kéo – thả (**Mobirise, Google Sites**).
- Tổ chức hợp lí cấu trúc **Header – Thanh điều hướng (Menu) – Nội dung chính – Chân trang (Footer)** và hệ thống **trang con**.

## 🗺️ Sơ đồ bố cục chuẩn & Quy trình 4 bước tạo Website
![Infographic Bố cục trang web chuẩn HTML5 gồm Header, Nav, Main Content và Footer](/infographics/infographic-html-dom-vi.jpg)

```text
  [1. Lập kế hoạch]   ──► [2. Dựng khung]     ──► [3. Thêm nội dung]   ──► [4. Kiểm tra & Xuất bản]
  • Mục tiêu trang        • Chọn Theme đồng bộ    • Khối văn bản, ảnh      • Xem trước PC & Mobile
  • Sơ đồ trang con       • Header + Logo         • Bộ sưu tập, video      • Kiểm tra mọi liên kết
  • Chuẩn bị ảnh/bài      • Menu + Footer chung   • Biểu mẫu liên hệ       • Publish lên Internet
```

## 📊 So sánh nhanh 2 công cụ phổ biến
| Tiêu chí | Mobirise (Ngoại tuyến) | Google Sites (Trực tuyến) |
| :--- | :--- | :--- |
| **Cách vận hành** | Cài trên máy tính, kéo thả các khối (Block) | Chạy ngay trên trình duyệt web, lưu trên Google Drive |
| **Xuất bản** | Xuất ra thư mục tĩnh (`index.html` + `assets/`) rồi tải lên hosting | Bấm **Publish** là có đường link công khai ngay |
| **Điểm chung** | Không cần tự gõ toàn bộ HTML/CSS, tự động tối ưu giao diện điện thoại (Responsive) | |


## 🛠️ Thực hành 2 dự án lập cấu trúc Website (Mobirise / Google Sites)

### 📘 Dự án mẫu 1: Website Câu lạc bộ Tin học THPT Trần Phú
- **Sơ đồ 4 trang con:** `Trang chủ (index.html)` · `Giới thiệu` · `Hoạt động` · `Liên hệ`.
- **Thiết kế Header & Menu:** Đặt Logo CLB góc trái (nhấp vào quay về Trang chủ), thanh Menu ngang hiển thị đồng nhất trên cả 4 trang.
- **Thiết kế Footer:** Ghi tên trường, email CLB, liên kết nhóm học tập và năm bản quyền.

### 📗 Dự án mẫu 2: Website Giới thiệu Du lịch & Làng nghề địa phương
- **Chọn Theme đồng bộ:** Tông màu xanh – vàng, chọn 1 cặp phông chữ dễ đọc trên toàn site.
- **Trang chủ:** Khối Banner toàn màn hình kèm nút CTA *"Khám phá ngay"* dẫn tới trang *Địa điểm nổi bật*.
- **Trang con Địa điểm:** Chia bố cục lưới 3 cột gồm ảnh đại diện + tên địa điểm + tóm tắt 2 dòng.
## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Chỉ đặt Thanh điều hướng (Menu) ở Trang chủ:** Sai! Menu cần hiển thị **nhất quán ở tất cả các trang con** để người xem chuyển trang dễ dàng.
- **⚠️ Nghĩ phần mềm tạo web bắt buộc phải viết toàn bộ code CSS bằng tay:** Sai! Phần mềm cung cấp sẵn **Theme** và **khối mẫu (Block)** kéo thả.

## ⚡ Ghi nhớ trong 30 giây
1. **4 vùng chuẩn:** Header (Logo/Banner) · Nav (Menu chuyển trang) · Main (Nội dung) · Footer (Bản quyền/Liên hệ).
2. Luôn lập **sơ đồ trang con (Sitemap)** và chuẩn bị tư liệu trước khi kéo thả giao diện.$MD$
  WHERE slug = 'bai-1-ict-phan-mem-tao-trang-web';

  UPDATE public.lessons
  SET content_md = $MD$## 🎯 Mục tiêu bài học
- Chọn đúng thành phần chèn **ảnh, bộ sưu tập (Gallery/Carousel), video, bản đồ và biểu mẫu (Form)**.
- Thực hiện kiểm tra đa thiết bị (**Preview**) và **xuất bản (Publish)** trang web đúng quy trình, tuân thủ bản quyền.

## 📊 Khối kiến thức: Chọn đúng thành phần cho từng nhu cầu thực tế
| Nhu cầu trên trang web | Thành phần nên dùng trong phần mềm tạo web | Lưu ý quan trọng |
| :--- | :--- | :--- |
| Trưng bày nhiều ảnh hoạt động đẹp mắt | **Bộ sưu tập ảnh (Gallery / Image Carousel)** | Tối ưu dung lượng ảnh, tôn trọng bản quyền/ghi nguồn |
| Chèn video giới thiệu trường/CLB | **Nhúng liên kết YouTube (URL / Embed)** | Giúp web nhẹ, tải nhanh hơn so với tải tệp video nặng lên web |
| Thu thập đăng kí CLB / Góp ý | **Biểu mẫu (Form / Google Forms)** | Đặt ở trang Liên hệ hoặc khu vực nội dung chính (không nhét chật vào chân trang) |
| Chỉ đường tới trường / cửa hàng | **Nhúng Bản đồ (Google Maps)** | Cho phép phóng to, thu nhỏ, xem chỉ đường trực tiếp |
| Kiểm tra trước khi công khai | **Xem trước (Preview)** trên PC, Tablet, Mobile | Soát lỗi chính tả, vỡ khung, liên kết hỏng |


## 🛠️ Thực hành 2 kịch bản hoàn thiện & xuất bản Website

### 📘 Kịch bản 1: Tối ưu trang Đa phương tiện & Đăng kí CLB (Google Sites)
1. Trang *Hoạt động*: Chèn **Băng chuyền hình ảnh (Image Carousel)** cho 12 ảnh sự kiện + nhúng **video YouTube bằng URL** (giúp trang tải nhanh, không nặng dung lượng).
2. Trang *Liên hệ*: Chèn **Google Forms** thu thập Họ tên, Lớp, Định hướng (ICT/CS) + nhúng **Google Maps** chỉ đường tới trường.
3. Kiểm tra **Xem trước (Preview)** trên đủ 3 khung hình (**Máy tính · Máy tính bảng · Điện thoại**) → bấm **Publish** lấy đường link công khai.

### 📗 Kịch bản 2: Xuất bản Website tĩnh bằng Mobirise
1. Bấm **Publish → Local drive folder** chọn thư mục `Website_CLB`.
2. Kiểm tra thư mục kết quả luôn gồm tệp trang chủ **`index.html`**, các trang con (`gioithieu.html`, `lienhe.html`) và thư mục **`assets/`** (chứa ảnh, CSS, JS).
3. Đưa toàn bộ thư mục lên máy chủ lưu trữ (GitHub Pages / Vercel / Hosting) để mọi người truy cập qua URL (không gửi rời từng tệp `.html` qua email).
## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Nhầm cách chia sẻ website duy nhất là gửi tệp `.html` qua email:** Sai! Cần **xuất bản (Publish)** lên máy chủ lưu trữ (Google Sites, GitHub Pages, Vercel...) để mọi người truy cập qua đường dẫn URL.
- **⚠️ Cho rằng mọi ảnh trên web đều phải tự chụp 100%:** Sai! Có thể dùng ảnh có giấy phép mở (Creative Commons) hoặc có xin phép và ghi nguồn đầy đủ.

## ⚡ Ghi nhớ trong 30 giây
1. Video nên **nhúng qua URL YouTube** thay vì tải tệp nặng; đăng kí/liên hệ dùng **Biểu mẫu (Form)**.
2. Trước khi **Publish**, bắt buộc **Preview** trên cả màn hình máy tính và điện thoại.
3. Khi xuất bản ra máy cục bộ (Mobirise), tệp trang chủ mặc định tên là **`index.html`**.$MD$
  WHERE slug = 'bai-2-ict-da-phuong-tien-bieu-mau-xuat-ban-web';

  UPDATE public.lessons
  SET content_md = $MD$## 🎯 Mục tiêu bài học
- Phân biệt rõ quan hệ bao hàm **AI ⊃ Học máy (ML) ⊃ Học sâu (DL)**.
- Nắm quy trình **4 bước huấn luyện mô hình Học máy**.
- Phân biệt chính xác **Học có giám sát (Supervised)** và **Học không giám sát (Unsupervised)** qua ví dụ thực tế.

## 🗺️ Infographic AI – Học máy – Học sâu & 2 Phương pháp học
![Infographic Mối quan hệ AI – Học máy – Học sâu và phân biệt Học có giám sát với Không giám sát](/infographics/infographic-ml-datascience-vi.svg)

```text
  QUY TRÌNH 4 BƯỚC HỌC MÁY:
  [1. Thu thập & Chuẩn bị dữ liệu] ─► [2. Huấn luyện mô hình] ─► [3. Đánh giá (Test)] ─► [4. Triển khai]
```

## 📊 Bảng đối chiếu: Học có giám sát vs Học không giám sát
| Tiêu chí | Học có giám sát (Supervised Learning) | Học không giám sát (Unsupervised Learning) |
| :--- | :--- | :--- |
| **Dữ liệu huấn luyện** | **Có nhãn (đáp án sẵn)** do con người/hệ thống gắn | **Không có nhãn** |
| **2 bài toán tiêu biểu** | • **Phân loại (Classification):** Lọc thư rác (Spam/Thường), chẩn đoán bệnh<br>• **Hồi quy (Regression):** Dự đoán giá nhà, nhiệt độ | • **Phân cụm (Clustering):** Gom nhóm khách hàng theo hành vi mua sắm<br>• Phát hiện bất thường |

## 💡 Ví dụ minh họa
- **Phân loại nhanh 2 bài toán thực tế:**
  - *Bài toán 1 (Học có giám sát):* Huấn luyện trên 10 000 email đã đánh nhãn `Spam` / `Bình thường` để lọc thư rác tự động.
  - *Bài toán 2 (Học không giám sát):* Gom 50 000 khách hàng chưa gắn nhãn thành 4 nhóm theo mức chi tiêu và khung giờ mua sắm (Phân cụm).

## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Cho rằng lọc thư rác là học không giám sát:** Sai! Tập email huấn luyện đã được gắn nhãn *Thư rác / Thư thường* → **Học có giám sát**.
- **⚠️ Cho rằng mô hình học máy dự đoán chính xác tuyệt đối 100%:** Sai! Mô hình học máy hoạt động theo xác suất và phụ thuộc chất lượng dữ liệu, luôn có sai số nhất định.

## ⚡ Ghi nhớ trong 30 giây
1. **Có nhãn** → Học có giám sát (Phân loại / Hồi quy); **Không nhãn** → Học không giám sát (Phân cụm).
2. **Bước 1** của mọi dự án Học máy luôn là **Thu thập và chuẩn bị dữ liệu**.$MD$
  WHERE slug = 'bai-1-cs-hoc-may-va-khoa-hoc-du-lieu';

  UPDATE public.lessons
  SET content_md = $MD$## 🎯 Mục tiêu bài học
- Hiểu mục tiêu, **3 nền tảng liên ngành** và quy trình của **Khoa học dữ liệu (Data Science)**.
- Thuộc **5 đặc trưng 5V của Dữ liệu lớn (Big Data)** và vai trò của **máy tính, GPU/TPU, Điện toán đám mây**.

## 🗺️ Sơ đồ Khoa học dữ liệu & 5V của Big Data
```text
        [Toán & Thống kê]  +  [Khoa học máy tính]  +  [Tri thức lĩnh vực]
                                       │
                                       ▼
                     ┌───────────────────────────────────┐
                     │    KHOA HỌC DỮ LIỆU (DATA SCIENCE) │
                     │  Biến dữ liệu thô → Tri thức hữu ích│
                     └───────────────────────────────────┘
```

| 5V của Dữ liệu lớn (Big Data) | Ý nghĩa ngắn gọn |
| :--- | :--- |
| **1. Volume (Khối lượng)** | Lượng dữ liệu khổng lồ (Terabyte, Petabyte...) |
| **2. Velocity (Tốc độ)** | Dữ liệu sinh ra và cần xử lí cực nhanh theo thời gian thực |
| **3. Variety (Đa dạng)** | Đủ định dạng: bảng (có cấu trúc), JSON (bán cấu trúc), ảnh/video/văn bản (phi cấu trúc) |
| **4. Veracity (Độ xác thực)** | Mức độ tin cậy, chính xác, không nhiễu của dữ liệu |
| **5. Value (Giá trị)** | Tri thức và lợi ích thực tế khai thác được từ dữ liệu |

## 💡 Vai trò đột phá của Máy tính trong Khoa học dữ liệu
- **GPU / TPU:** Xử lí **song song** hàng nghìn phép toán ma trận cùng lúc → rút ngắn thời gian phân tích & huấn luyện mô hình.
- **Điện toán đám mây (Cloud):** Lưu trữ và tính toán phân tán linh hoạt trên nhiều máy chủ.
- **Công cụ tiêu biểu:** Python (Pandas, Scikit-learn), Excel (**PivotTable**), SAS, SPSS, Power BI.

## 💡 Ví dụ minh họa
- **Ví dụ thực tế ứng dụng Khoa học dữ liệu:** Sàn thương mại điện tử thu thập hàng triệu lượt xem và giỏ hàng mỗi giờ (**Volume + Velocity**), gồm cả bảng đơn hàng, ảnh sản phẩm và bình luận văn bản (**Variety**), chạy phân tích trên **điện toán đám mây + GPU** để tự động gợi ý đúng món hàng khách đang tìm (**Value**).

## ⚡ Ghi nhớ trong 30 giây
1. **Khoa học dữ liệu** = Toán/Thống kê + Khoa học máy tính + Tri thức chuyên ngành → **Hỗ trợ con người ra quyết định** (không thay thế con người).
2. **Trực quan hóa dữ liệu** = biểu diễn dữ liệu bằng biểu đồ, đồ thị để thấy ngay quy luật.
3. **5V:** Volume – Velocity – Variety – Veracity – Value.$MD$
  WHERE slug = 'bai-2-cs-khoa-hoc-du-lieu';

  UPDATE public.lessons
  SET content_md = $MD$## 🎯 Mục tiêu bài học
- Giải thích được **kĩ thuật mô phỏng** và 4 lợi ích cốt lõi khi giải quyết vấn đề thực tế.
- Nêu đúng tên và lĩnh vực ứng dụng của các **phần mềm mô phỏng** quen thuộc.

## 🗺️ Khối 1: Khi nào cần dùng Kĩ thuật mô phỏng?
```text
  Vấn đề thực tế:  Nguy hiểm (phẫu thuật, bay) │ Tốn kém (thử va chạm xe) │ Quá chậm/nhanh (thiên văn, phản ứng)
                                               ▼
  MÔ PHỎNG SỐ:     ✅ An toàn tuyệt đối  ·  ✅ Tiết kiệm chi phí  ·  ✅ Lặp lại vô hạn  ·  ✅ Tùy chỉnh tham số ngay
```

## 📊 Khối 2: Bảng phần mềm mô phỏng tiêu biểu
| Phần mềm / Hệ thống mô phỏng | Lĩnh vực ứng dụng | Lợi ích cụ thể |
| :--- | :--- | :--- |
| **PhET Interactive Simulations** | Giáo dục (Vật lí, Hóa, Sinh, Toán) | Thí nghiệm mạch điện, phản ứng hóa học, quang học an toàn ngay trên trình duyệt |
| **Cisco Packet Tracer** | Mạng máy tính | Thiết kế, cấu hình Router/Switch, quan sát đường đi gói tin không cần mua thiết bị thật |
| **Flight Simulator** | Hàng không | Đào tạo phi công xử lí thời tiết xấu, sự cố động cơ an toàn |
| **Mô phỏng va chạm / Y khoa / Thời tiết** | Công nghiệp, Y tế, Khí tượng | Kiểm tra độ an toàn ô tô, tập phẫu thuật, dự báo đường đi bão |

## 💡 Ví dụ minh họa
- **Ví dụ trong học tập THPT:**
  - Học Vật lí về mạch điện xoay chiều mà sợ chập cháy dụng cụ → Mở **PhET**, lắp bóng đèn, điện trở, pin ảo và tăng giảm hiệu điện thế ngay trên màn hình.
  - Học Tin học về mạng LAN 10 máy + 1 Router → Mở **Cisco Packet Tracer**, kéo thả thiết bị, gán IP `192.168.1.x` và gửi gói tin `ping` kiểm tra thông mạng.

## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Cho rằng mô phỏng luôn thay thế hoàn toàn thực nghiệm thật 100%:** Mô phỏng dựa trên mô hình toán học gần đúng — giúp tối ưu và giảm rủi ro trước khi kiểm chứng ngoài thực tế.

## ⚡ Ghi nhớ trong 30 giây
1. **4 lợi ích vàng của mô phỏng:** An toàn – Tiết kiệm – Lặp lại dễ dàng – Quan sát hiện tượng không thể thấy bằng mắt thường.
2. **PhET** = Thí nghiệm khoa học · **Cisco Packet Tracer** = Mạng máy tính.$MD$
  WHERE slug = 'bai-3-cs-ki-thuat-mo-phong';

  UPDATE public.lessons
  SET content_md = $MD$## 🎯 Mục tiêu bài học
- Phân biệt rõ **Bảng (Quan hệ)**, **Hàng (Bản ghi / Bộ)**, **Cột (Trường / Thuộc tính)**.
- Xác định đúng **Khóa chính (Primary Key)**, **Khóa ngoài (Foreign Key)** và **Toàn vẹn tham chiếu**.

## 🗺️ Infographic Sơ đồ quan hệ ERD (1 : N) & Luồng xử lí SQL
![Infographic Sơ đồ quan hệ khóa chính – khóa ngoài và thứ tự thực thi câu lệnh SQL](/infographics/infographic-sql-erd-vi.svg)

## 📊 Bảng thuật ngữ CSDL quan hệ hay hỏi trong đề thi
| Thuật ngữ | Tên gọi khác | Đặc điểm cốt lõi |
| :--- | :--- | :--- |
| **Bảng (Table)** | Quan hệ (Relation) | Lưu dữ liệu về 1 loại đối tượng (vd: `HOCSINH`, `DIEM`) |
| **Hàng (Row)** | **Bản ghi (Record) / Bộ** | Thông tin đầy đủ của **1 cá thể** (1 học sinh) |
| **Cột (Column)** | **Trường (Field) / Thuộc tính** | Lưu 1 đặc trưng cùng kiểu dữ liệu (vd: `HoTen`, `NgaySinh`) |
| **Khóa chính (PK)** | Primary Key | **Duy nhất** (không trùng) và **khác rỗng (`NOT NULL`)** — nhận diện duy nhất mỗi bản ghi |
| **Khóa ngoài (FK)** | Foreign Key | Cột ở bảng con **tham chiếu tới Khóa chính** của bảng cha để tạo liên kết |


## 🛠️ Thực hành 3 bộ CSDL mẫu trước khi làm trắc nghiệm

### 📘 Ví dụ CSDL 1: Quản lí Thư viện trường học
Gồm 3 bảng liên kết theo quan hệ **1 : N**:
- `SACH(MaSach [PK], TenSach, TheLoai, DonGia)`
- `BANDOC(MaBD [PK], HoTen, Lop)`
- `MUONSACH(MaPhieu [PK], MaBD [FK], MaSach [FK], NgayMuon, DaTra)`

| MaSach (PK) | TenSach | TheLoai | DonGia |
| :--- | :--- | :--- | :---: |
| `S01` | Tin học 12 – KNTT | Giáo khoa | 28000 |
| `S02` | Lập trình Python cơ bản | Tham khảo | 65000 |
| `S03` | Cơ sở dữ liệu SQL | Tham khảo | 72000 |

- **Nhận diện khóa & toàn vẹn tham chiếu:**
  - `SACH.MaSach`, `BANDOC.MaBD`, `MUONSACH.MaPhieu` là **Khóa chính (PK)** — duy nhất, không `NULL`.
  - `MUONSACH.MaBD` và `MUONSACH.MaSach` là **Khóa ngoài (FK)** — chỉ được nhập mã đã tồn tại ở 2 bảng cha (nhập `MaSach = 'S99'` sẽ bị hệ QTCSDL **từ chối**).

### 📗 Ví dụ CSDL 2: Quản lí Điểm thi Tin học THPT
- `LOP(MaLop [PK], TenLop, GVCN)`
- `HOCSINH(MaHS [PK], HoTen, NgaySinh, MaLop [FK])`
- `DIEM(MaHS [PK, FK], MaMon [PK], DiemTX, DiemGK, DiemCK)`
- **Điểm cần chú ý (Khóa chính ghép):** Một học sinh có nhiều môn học nên bảng `DIEM` dùng **khóa chính ghép `(MaHS, MaMon)`** — cặp giá trị này không được trùng nhau!

### 📙 Ví dụ CSDL 3: Quản lí Cửa hàng bán lẻ trực tuyến
- `KHACHHANG(MaKH [PK], TenKH, SDT, DiaChi)`
- `SANPHAM(MaSP [PK], TenSP, GiaBan, TonKho)`
- `HOADON(MaHD [PK], MaKH [FK], NgayLap)`
- `CHITIET_HD(MaHD [PK, FK], MaSP [PK, FK], SoLuong)`
- **Giải thích thiết kế:** Vì 1 hóa đơn mua được nhiều sản phẩm và 1 sản phẩm xuất hiện trong nhiều hóa đơn (**quan hệ N : N**), ta tách thành bảng trung gian `CHITIET_HD` chứa 2 khóa ngoài `MaHD` và `MaSP`.
## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Nhầm Hàng là Thuộc tính:** Sai! **Hàng = Bản ghi (Bộ)**; **Cột = Trường (Thuộc tính)**.
- **⚠️ Chọn `HoTen` làm khóa chính:** Sai! Hai học sinh có thể trùng tên → phải chọn mã định danh duy nhất như `MaHS` hoặc `CCCD`.
- **⚠️ Toàn vẹn tham chiếu:** Không được nhập giá trị khóa ngoài ở bảng con nếu giá trị đó **chưa tồn tại** ở khóa chính bảng cha.

## ⚡ Ghi nhớ trong 30 giây
1. **Hàng = Bản ghi** · **Cột = Trường/Thuộc tính**.
2. **Khóa chính (PK)** = Không trùng + Không `NULL` · **Khóa ngoài (FK)** = Cầu nối liên kết giữa 2 bảng.
3. Mỗi bảng có **tối đa 1 khóa chính** (có thể gồm 1 hoặc nhiều cột ghép lại — khóa ghép), nhưng có thể có **nhiều khóa ngoài**.$MD$
  WHERE slug = 'bai-1-csdl-quan-he-khoa-va-sql-co-ban';

  UPDATE public.lessons
  SET content_md = $MD$## 🎯 Mục tiêu bài học
- Viết và đọc hiểu câu lệnh `SELECT ... FROM ... INNER JOIN ... WHERE ... ORDER BY`.
- Nắm đúng **thứ tự thực thi logic** của truy vấn SQL và điều kiện kết nối bảng qua khóa.

## 🗺️ Sơ đồ thứ tự thực thi SQL
```text
  CÚ PHÁP VIẾT:     SELECT  ──►  FROM / JOIN  ──►  WHERE  ──►  ORDER BY
  THỨ TỰ MÁY CHẠY:  [1] FROM & JOIN (ghép bảng) → [2] WHERE (lọc dòng) → [3] SELECT (chọn cột) → [4] ORDER BY (sắp xếp)
```

## 💻 Mã nguồn SQL chuẩn hay xuất hiện trong đề THPT
```sql
-- Lấy Họ tên, Lớp và Điểm Tin >= 8.0, sắp xếp điểm giảm dần
SELECT hs.HoTen, hs.Lop, d.Diem
FROM HOCSINH AS hs
INNER JOIN DIEM AS d ON hs.MaHS = d.MaHS   -- Nối bảng qua Khóa chính = Khóa ngoài
WHERE d.Diem >= 8.0 AND hs.Lop = '12A1'    -- Lọc điều kiện (chuỗi đặt trong nháy đơn '...')
ORDER BY d.Diem DESC;                      -- ASC: tăng dần (mặc định) | DESC: giảm dần
```

## 📊 Bảng tra nhanh các từ khóa SQL cốt lõi
| Từ khóa | Tác dụng | Lưu ý hay bị gài bẫy |
| :--- | :--- | :--- |
| `SELECT DISTINCT` | Loại bỏ các dòng kết quả trùng lặp | `SELECT *` lấy tất cả các cột |
| `INNER JOIN ... ON` | Ghép 2 bảng dựa trên cặp khóa khớp nhau | **Bắt buộc có `ON`** (thiếu `ON` là sai cú pháp/tích Đề-các) |
| `WHERE` | Lọc từng bản ghi thỏa điều kiện | Dùng `=`, `<>`, `AND`, `OR`, `BETWEEN`, `LIKE 'Ng%'` |
| `ORDER BY` | Sắp xếp kết quả trả về | `ASC` = tăng dần (mặc định) · `DESC` = giảm dần |


## 🛠️ Thực hành 3 bộ CSDL với đầy đủ các dạng câu lệnh SQL

### 📘 Bộ thực hành 1: CSDL Thư viện (`SACH`, `BANDOC`, `MUONSACH`)
```sql
-- Dạng 1: Chọn cột + Lọc điều kiện kết hợp (WHERE ... AND ... BETWEEN)
SELECT TenSach, DonGia
FROM SACH
WHERE TheLoai = 'Tham khảo' AND DonGia BETWEEN 50000 AND 100000
ORDER BY DonGia DESC;

-- Dạng 2: Tìm kiếm gần đúng với LIKE ('%' đại diện chuỗi bất kì)
SELECT MaBD, HoTen, Lop
FROM BANDOC
WHERE HoTen LIKE 'Nguyễn%' AND Lop = '12A1';

-- Dạng 3: Loại bỏ giá trị trùng lặp (DISTINCT)
SELECT DISTINCT TheLoai FROM SACH;

-- Dạng 4: Ghép 3 bảng (INNER JOIN) lấy tên bạn đọc, tên sách chưa trả
SELECT bd.HoTen, s.TenSach, ms.NgayMuon
FROM MUONSACH AS ms
INNER JOIN BANDOC AS bd ON ms.MaBD = bd.MaBD
INNER JOIN SACH   AS s  ON ms.MaSach = s.MaSach
WHERE ms.DaTra = FALSE
ORDER BY ms.NgayMuon ASC;
```

### 📗 Bộ thực hành 2: CSDL Điểm thi (`LOP`, `HOCSINH`, `DIEM`)
```sql
-- Dạng 5: Lọc điểm giỏi >= 8.0 và nối bảng HOCSINH – LOP – DIEM
SELECT hs.HoTen, l.TenLop, l.GVCN, d.DiemCK
FROM HOCSINH AS hs
INNER JOIN LOP  AS l ON hs.MaLop = l.MaLop
INNER JOIN DIEM AS d ON hs.MaHS = d.MaHS
WHERE d.MaMon = 'TIN12' AND d.DiemCK >= 8.0
ORDER BY d.DiemCK DESC, hs.HoTen ASC;

-- Dạng 6: Lọc theo tập hợp (IN) và phủ định (<> / NOT)
SELECT HoTen, MaLop
FROM HOCSINH
WHERE MaLop IN ('12A1', '12A2', '12A3');
```
**Kết quả mẫu truy vấn Dạng 5:**
| HoTen | TenLop | GVCN | DiemCK |
| :--- | :--- | :--- | :---: |
| Trần Gia Huy | 12A1 | Cô Nguyễn Lan | 9.5 |
| Lê Minh An | 12A2 | Thầy Phạm Hùng | 8.75 |

### 📙 Bộ thực hành 3: CSDL Bán hàng (`KHACHHANG`, `SANPHAM`, `HOADON`, `CHITIET_HD`)
```sql
-- Dạng 7: Tính cột thành tiền ngay trong SELECT từ 3 bảng
SELECT hd.MaHD, kh.TenKH, sp.TenSP, ct.SoLuong, (ct.SoLuong * sp.GiaBan) AS ThanhTien
FROM HOADON AS hd
INNER JOIN KHACHHANG  AS kh ON hd.MaKH = kh.MaKH
INNER JOIN CHITIET_HD AS ct ON hd.MaHD = ct.MaHD
INNER JOIN SANPHAM    AS sp ON ct.MaSP = sp.MaSP
WHERE hd.NgayLap >= '2025-05-01'
ORDER BY ThanhTien DESC;
```
## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ `INNER JOIN` thiếu điều kiện `ON`:** Rất hay gặp trong câu Đúng/Sai! Ví dụ `FROM hocsinh INNER JOIN diem WHERE ...` thiếu `ON hocsinh.MaHS = diem.MaHS` là **SAI**.
- **⚠️ Muốn lấy dữ liệu từ 3 bảng liên kết dây chuyền** (vd `HOCSINH` → `LOP` → `GIAOVIEN`) thì phải **`JOIN` qua bảng trung gian `LOP`** chứ không nối thẳng `HOCSINH` với `GIAOVIEN` khi không có khóa chung.

## ⚡ Ghi nhớ trong 30 giây
1. Ghép bảng luôn viết: `FROM BangA INNER JOIN BangB ON BangA.Khoa = BangB.Khoa`.
2. Chuỗi văn bản trong SQL đặt trong **nháy đơn `'12A1'`**; kí tự đại diện `%` dùng với **`LIKE`**.
3. **`ASC`** = Tăng dần · **`DESC`** = Giảm dần.$MD$
  WHERE slug = 'bai-2-ngon-ngu-truy-van-sql-co-ban';

  UPDATE public.lessons
  SET content_md = $MD$## 🎯 Mục tiêu bài học
- Phân loại đúng 3 nhóm ngôn ngữ của SQL: **DDL, DML, DCL**.
- Phân biệt rõ kiến trúc **CSDL tập trung** và **CSDL phân tán**.
- Nêu được các biện pháp cốt lõi **bảo mật và sao lưu** hệ CSDL.

## 📊 Khối 1: 3 nhóm lệnh của ngôn ngữ SQL
| Nhóm lệnh | Tên đầy đủ | Lệnh tiêu biểu | Tác dụng |
| :--- | :--- | :--- | :--- |
| **DDL** *(Định nghĩa)* | Data Definition Language | `CREATE`, `ALTER`, `DROP` | Tạo mới, sửa cấu trúc, xóa **bảng / CSDL** |
| **DML** *(Thao tác)* | Data Manipulation Language | `SELECT`, `INSERT`, `UPDATE`, `DELETE` | Truy vấn, thêm, sửa, xóa **dữ liệu (bản ghi)** |
| **DCL** *(Kiểm soát)* | Data Control Language | `GRANT`, `REVOKE` | Cấp quyền và thu hồi quyền truy cập |

## 📊 Khối 2: Kiến trúc Tập trung vs Phân tán
| Tiêu chí | CSDL Tập trung (Centralized) | CSDL Phân tán (Distributed) |
| :--- | :--- | :--- |
| **Nơi lưu trữ** | Toàn bộ dữ liệu nằm trên **1 máy tính / 1 máy chủ** duy nhất | Dữ liệu chia nhỏ/nhân bản trên **nhiều trạm** nối mạng |
| **Ưu điểm** | Dễ quản trị, dễ đảm bảo nhất quán | Tốc độ truy cập địa phương nhanh, **chịu lỗi cao**, dễ mở rộng |
| **Ví dụ** | CSDL quản lí điểm tại 1 trường THPT | Hệ thống ngân hàng đa chi nhánh, thương mại điện tử toàn quốc |

## 🔒 Khối 3: 4 biện pháp bảo mật CSDL bắt buộc nhớ
1. **Xác thực người dùng:** Tên đăng nhập, mật khẩu mạnh, xác thực đa yếu tố.
2. **Phân quyền theo vai trò (Đặc quyền tối thiểu):** Học sinh chỉ xem điểm của mình; chỉ giáo viên/quản trị mới được nhập/sửa.
3. **Mã hóa dữ liệu & Ghi nhật kí (Log):** Bảo vệ mật khẩu, lưu vết truy cập để kiểm tra khi có sự cố.
4. **Sao lưu định kì (Backup):** Phục hồi dữ liệu khi hỏng ổ cứng hoặc bị mã độc tấn công.


## 🛠️ Thực hành phân loại & viết đủ 3 nhóm lệnh DDL – DML – DCL

### 📘 Ví dụ 1 (DDL — Tạo & sửa cấu trúc bảng CSDL Trường học)
```sql
-- Tạo bảng LOP có ràng buộc khóa chính & kiểm tra sĩ số
CREATE TABLE LOP (
  MaLop  VARCHAR(10) PRIMARY KEY,
  TenLop VARCHAR(30) NOT NULL,
  SiSo   INT CHECK (SiSo > 0)
);
-- Bổ sung thêm cột Phòng học vào bảng đã có
ALTER TABLE LOP ADD COLUMN PhongHoc VARCHAR(15);
```

### 📗 Ví dụ 2 (DML — Thêm, cập nhật, xóa dữ liệu có điều kiện)
```sql
-- Thêm mới 2 bản ghi
INSERT INTO LOP (MaLop, TenLop, SiSo) VALUES ('12A1', 'Lớp 12A1', 42), ('12A2', 'Lớp 12A2', 40);
-- Cập nhật sĩ số lớp 12A1 (LUÔN CÓ WHERE!)
UPDATE LOP SET SiSo = 43 WHERE MaLop = '12A1';
-- Xóa lớp không còn tồn tại
DELETE FROM LOP WHERE MaLop = '12A9';
```

### 📙 Ví dụ 3 (DCL — Phân quyền bảo mật theo vai trò)
```sql
-- Chỉ cho học sinh xem bảng điểm, KHÔNG cho sửa hay xóa
GRANT SELECT ON DIEM TO role_hocsinh;
-- Cho giáo viên xem, thêm và sửa điểm
GRANT SELECT, INSERT, UPDATE ON DIEM TO role_giaovien;
-- Thu hồi quyền xóa nếu cấp nhầm
REVOKE DELETE ON DIEM FROM role_giaovien;
```
## ⚡ Ghi nhớ trong 30 giây
1. **DDL** (`CREATE/ALTER/DROP`) = Cấu trúc · **DML** (`SELECT/INSERT/UPDATE/DELETE`) = Dữ liệu · **DCL** (`GRANT/REVOKE`) = Phân quyền.
2. Lưu trên 1 máy = **Tập trung** · Lưu trên nhiều máy nối mạng = **Phân tán**.$MD$
  WHERE slug = 'bai-2-he-qtcsdl-kien-truc-va-bao-mat-csdl';

  UPDATE public.lessons
  SET content_md = $MD$## 🎯 Mục tiêu bài học
- Tạo được bảng, chọn đúng **kiểu dữ liệu**, chỉ định **khóa chính (`PRIMARY KEY`)** và **khóa ngoài (`FOREIGN KEY`)**.
- Thực hiện chính xác thao tác **thêm (`INSERT`), sửa (`UPDATE`), xóa (`DELETE`)** và đảm bảo toàn vẹn tham chiếu.

## 🗺️ Sơ đồ quy trình tạo lập CSDL quản lí thực tế
```text
  [1. Tạo CSDL] ─► [2. Tạo bảng cha trước] ─► [3. Tạo bảng con + FK] ─► [4. Nhập/Cập nhật dữ liệu]
  CREATE DATABASE  SACH(MaSach PK, ...)       MUONSACH(MaPhieu PK,      INSERT bảng cha trước,
                   BANDOC(MaBD PK, ...)         MaSach FK, MaBD FK)     rồi mới INSERT bảng con!
```

## 💻 Mã nguồn SQL tạo bảng & cập nhật mẫu
```sql
CREATE TABLE SACH (
  MaSach  VARCHAR(10) PRIMARY KEY,
  TenSach VARCHAR(150) NOT NULL,
  DonGia  INT CHECK (DonGia >= 0)
);

CREATE TABLE MUONSACH (
  MaPhieu  INT AUTO_INCREMENT PRIMARY KEY,
  MaSach   VARCHAR(10) NOT NULL,
  NgayMuon DATE NOT NULL,
  FOREIGN KEY (MaSach) REFERENCES SACH(MaSach)
);

-- Cập nhật giá sách có mã 'S01' (LUÔN PHẢI CÓ WHERE!)
UPDATE SACH SET DonGia = 45000 WHERE MaSach = 'S01';
```


## 🛠️ Thực hành 3 kịch bản tạo lập & cập nhật CSDL (HeidiSQL / MySQL)

### 📘 Thực hành 1: Tạo CSDL Quản lí Thư viện (Tạo bảng cha trước, bảng con sau)
```sql
CREATE TABLE BANDOC (
  MaBD   VARCHAR(10) PRIMARY KEY,
  HoTen  VARCHAR(100) NOT NULL,
  SDT    VARCHAR(15)                 -- Dùng VARCHAR để KHÔNG mất số 0 ở đầu
);

CREATE TABLE SACH (
  MaSach  VARCHAR(10) PRIMARY KEY,
  TenSach VARCHAR(150) NOT NULL,
  DonGia  INT CHECK (DonGia >= 0)
);

CREATE TABLE MUONSACH (
  MaPhieu  INT AUTO_INCREMENT PRIMARY KEY,
  MaBD     VARCHAR(10) NOT NULL,
  MaSach   VARCHAR(10) NOT NULL,
  NgayMuon DATE NOT NULL,
  FOREIGN KEY (MaBD)   REFERENCES BANDOC(MaBD),
  FOREIGN KEY (MaSach) REFERENCES SACH(MaSach)
);
```

### 📗 Thực hành 2: Thêm dữ liệu đúng thứ tự & sửa lỗi ràng buộc khóa
```sql
-- Bước 1: Nhập bảng cha trước
INSERT INTO BANDOC VALUES ('BD01', 'Nguyễn Minh An', '0912345678');
INSERT INTO SACH   VALUES ('S01', 'Tin học 12', 28000);
-- Bước 2: Sau đó mới nhập bảng con MUONSACH
INSERT INTO MUONSACH (MaBD, MaSach, NgayMuon) VALUES ('BD01', 'S01', '2025-04-15');
-- ❌ Lệnh sau sẽ BÁO LỖI toàn vẹn tham chiếu vì 'S99' chưa có trong bảng SACH:
-- INSERT INTO MUONSACH (MaBD, MaSach, NgayMuon) VALUES ('BD01', 'S99', '2025-04-15');
```

### 📙 Thực hành 3: Cập nhật giá bán & xóa đơn hàng an toàn
```sql
-- Tăng giá 10% cho tất cả sách có giá dưới 50 000đ
UPDATE SACH SET DonGia = DonGia * 1.1 WHERE DonGia < 50000;
-- Xóa duy nhất phiếu mượn mã 15 (tuyệt đối không bỏ quên WHERE!)
DELETE FROM MUONSACH WHERE MaPhieu = 15;
```
## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Quên `WHERE` trong `UPDATE` / `DELETE`:** Sẽ sửa hoặc xóa **toàn bộ các dòng** trong bảng!
- **⚠️ Nhập sai kiểu dữ liệu:** Cột giá tiền, điểm số, số lượng phải dùng **kiểu số** (`INT`, `DECIMAL`) để tính tổng/so sánh; cột tên, số điện thoại (có số 0 đầu) dùng **kiểu xâu kí tự** (`VARCHAR`).

## ⚡ Ghi nhớ trong 30 giây
1. Luôn tạo và nhập dữ liệu **bảng cha (chứa PK)** trước, **bảng con (chứa FK)** sau.
2. `AUTO_INCREMENT` tự động tăng cho khóa chính số nguyên.
3. Không dùng kiểu số cho SĐT/CCCD vì dễ mất số `0` ở đầu.$MD$
  WHERE slug = 'bai-1-ict-thiet-ke-va-khai-thac-csdl-quan-li';

  UPDATE public.lessons
  SET content_md = $MD$## 🎯 Mục tiêu bài học
- Sử dụng thành thạo các hàm tổng hợp **`COUNT`, `SUM`, `AVG`, `MAX`, `MIN`** kết hợp **`GROUP BY`** và **`HAVING`**.
- Kết nối nhiều bảng (`INNER JOIN`) để kết xuất báo cáo thống kê thực tế.

## 🗺️ Infographic Thứ tự thực thi 6 bước của truy vấn tổng hợp
![Infographic Sơ đồ ERD và Thứ tự thực thi 6 bước của câu lệnh SQL](/infographics/infographic-sql-erd-vi.svg)

## 💻 Mã nguồn Truy vấn thống kê chuẩn
```sql
-- Thống kê số lượng sách đã mượn theo từng bạn đọc, chỉ lấy bạn mượn >= 3 quyển
SELECT bd.HoTen, COUNT(ms.MaPhieu) AS SoLuotMuon
FROM BANDOC AS bd
INNER JOIN MUONSACH AS ms ON bd.MaBD = ms.MaBD
WHERE ms.NgayMuon >= '2025-01-01'         -- Lọc từng phiếu mượn TRƯỚC khi gom nhóm
GROUP BY bd.MaBD, bd.HoTen                -- Gom nhóm theo từng bạn đọc
HAVING COUNT(ms.MaPhieu) >= 3             -- Lọc kết quả NHÓM SAU khi đếm
ORDER BY SoLuotMuon DESC;                 -- Sắp xếp giảm dần
```

## 📊 Bảng so sánh kinh điển: `WHERE` vs `HAVING`
| Tiêu chí | `WHERE` | `HAVING` |
| :--- | :--- | :--- |
| **Thời điểm chạy** | **Trước** `GROUP BY` | **Sau** `GROUP BY` |
| **Đối tượng lọc** | Lọc **từng bản ghi (dòng)** đơn lẻ | Lọc **từng nhóm** đã gom |
| **Dùng được `COUNT/SUM/AVG`?** | ❌ **KHÔNG** | ✅ **CÓ** |


## 🛠️ Thực hành 3 bài toán truy vấn thống kê SQL đầy đủ dạng

### 📘 Bài thực hành 1: Thống kê thư viện (`COUNT`, `GROUP BY`, `HAVING`)
```sql
-- Đếm số lượt mượn sách theo từng bạn đọc trong năm 2025, chỉ lấy bạn mượn >= 3 lượt
SELECT bd.MaBD, bd.HoTen, COUNT(ms.MaPhieu) AS SoLuotMuon
FROM BANDOC AS bd
INNER JOIN MUONSACH AS ms ON bd.MaBD = ms.MaBD
WHERE ms.NgayMuon >= '2025-01-01'
GROUP BY bd.MaBD, bd.HoTen
HAVING COUNT(ms.MaPhieu) >= 3
ORDER BY SoLuotMuon DESC;
```

### 📗 Bài thực hành 2: Thống kê điểm thi theo lớp (`AVG`, `MAX`, `MIN`)
```sql
-- Tính sĩ số, điểm TB, điểm cao nhất và thấp nhất môn Tin học của từng lớp
SELECT hs.Lop,
       COUNT(d.MaHS) AS SiSo,
       ROUND(AVG(d.DiemTin), 2) AS DiemTB,
       MAX(d.DiemTin) AS CaoNhat,
       MIN(d.DiemTin) AS ThapNhat
FROM HOCSINH AS hs
INNER JOIN DIEM AS d ON hs.MaHS = d.MaHS
GROUP BY hs.Lop
HAVING AVG(d.DiemTin) >= 7.5
ORDER BY DiemTB DESC;
```
**Kết quả mẫu:**
| Lop | SiSo | DiemTB | CaoNhat | ThapNhat |
| :--- | :---: | :---: | :---: | :---: |
| 12A1 | 42 | 8.65 | 10.0 | 6.75 |
| 12A2 | 40 | 8.10 | 9.5 | 6.25 |

### 📙 Bài thực hành 3: Thống kê doanh thu khách hàng (`SUM` trên tích 2 cột)
```sql
-- Tìm khách hàng có tổng tiền mua hàng > 5 000 000đ
SELECT kh.MaKH, kh.TenKH, SUM(ct.SoLuong * sp.GiaBan) AS TongChiTieu
FROM KHACHHANG AS kh
INNER JOIN HOADON     AS hd ON kh.MaKH = hd.MaKH
INNER JOIN CHITIET_HD AS ct ON hd.MaHD = ct.MaHD
INNER JOIN SANPHAM    AS sp ON ct.MaSP = sp.MaSP
GROUP BY kh.MaKH, kh.TenKH
HAVING SUM(ct.SoLuong * sp.GiaBan) > 5000000
ORDER BY TongChiTieu DESC;
```
## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Viết `WHERE SUM(ThanhTien) > 5000000`:** **SAI!** Mọi điều kiện chứa hàm tổng hợp (`COUNT`, `SUM`, `AVG`, `MAX`, `MIN`) bắt buộc phải đặt ở **`HAVING`**.

## ⚡ Ghi nhớ trong 30 giây
1. **5 hàm tổng hợp:** `COUNT` (đếm) · `SUM` (tổng) · `AVG` (trung bình) · `MAX` (lớn nhất) · `MIN` (nhỏ nhất).
2. **Thứ tự 6 bước:** `FROM/JOIN` → `WHERE` → `GROUP BY` → `HAVING` → `SELECT` → `ORDER BY`.$MD$
  WHERE slug = 'bai-2-ict-truy-van-thong-ke-khai-thac-csdl';

  UPDATE public.lessons
  SET content_md = $MD$## 🎯 Mục tiêu bài học
- Phân biệt điều kiện và cơ chế hoạt động của **Tìm kiếm tuần tự** và **Tìm kiếm nhị phân**.
- Xác định nhanh **độ phức tạp thời gian Big-O** của các thuật toán và đoạn chương trình cơ bản.

## 🗺️ Infographic Tìm kiếm nhị phân & Đồ thị Big-O
![Infographic Cơ chế chia đôi Tìm kiếm nhị phân O(log n) và Đồ thị tăng trưởng độ phức tạp Big-O](/infographics/infographic-algorithms-bigo-vi.svg)

## 💻 Mã nguồn Tìm kiếm nhị phân (Python)
```python
def binary_search(a, x):
    left, right = 0, len(a) - 1
    while left <= right:
        mid = (left + right) // 2      # Chọn phần tử chính giữa
        if a[mid] == x:
            return mid                 # Tìm thấy tại chỉ số mid
        elif a[mid] < x:
            left = mid + 1             # Loại bỏ nửa bên trái
        else:
            right = mid - 1            # Loại bỏ nửa bên phải
    return -1                          # Không tìm thấy
```

## 📊 Bảng so sánh & Quy tắc tính nhanh Big-O
| Thuật toán / Cấu trúc | Điều kiện đầu vào | Độ phức tạp xấu nhất |
| :--- | :--- | :---: |
| **Tìm kiếm tuần tự** | Mảng bất kì (không cần sắp xếp) | `O(n)` |
| **Tìm kiếm nhị phân** | **Bắt buộc mảng đã sắp xếp** | `O(log n)` |
| 1 vòng lặp chạy `n` lần | — | `O(n)` |
| 2 vòng lặp lồng nhau chạy `n` lần | — | `O(n²)` |

**Thứ tự tăng trưởng (nhanh → chậm):** `O(1) < O(log n) < O(n) < O(n log n) < O(n²) < O(2ⁿ)`.


## 🛠️ Thực hành chạy tay Tìm kiếm nhị phân & Đánh giá Big-O

### 📘 Bài thực hành 1: Chạy tay Tìm kiếm nhị phân trên `a = [2, 5, 8, 12, 16, 23, 38]`
| Trường hợp | Bước | `left` | `right` | `mid` | `a[mid]` | Kết luận bước |
| :--- | :---: | :---: | :---: | :---: | :---: | :--- |
| **Tìm `x = 23`** | 1 | 0 | 6 | 3 | 12 | `12 < 23` → dời `left = 4` |
| | 2 | 4 | 6 | 5 | **23** | **Tìm thấy tại chỉ số `5`** (2 bước) |
| **Tìm `x = 10`** | 1 | 0 | 6 | 3 | 12 | `12 > 10` → dời `right = 2` |
| | 2 | 0 | 2 | 1 | 5 | `5 < 10` → dời `left = 2` |
| | 3 | 2 | 2 | 2 | 8 | `8 < 10` → `left = 3 > right` → **Không thấy (-1)** |

### 📗 Bài thực hành 2: Xác định nhanh độ phức tạp Big-O của 3 đoạn mã
```python
# Đoạn 1: 2 vòng lặp NỐI TIẾP → O(n) + O(n) = O(n)
for i in range(n): print(i)
for j in range(n): print(j)

# Đoạn 2: 2 vòng lặp LỒNG NHAU → O(n) * O(n) = O(n²)
for i in range(n):
    for j in range(n):
        tong += 1

# Đoạn 3: Chia đôi biến k sau mỗi bước → O(log n)
k = n
while k > 1:
    k //= 2
```
## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Quên điều kiện mảng đã sắp xếp:** Tìm kiếm nhị phân cho kết quả **sai** nếu mảng đầu vào chưa có thứ tự.
- **⚠️ Nhầm quy tắc cộng và nhân Big-O:** Hai vòng lặp **nối tiếp** nhau → `O(n) + O(n) = O(n)`; hai vòng lặp **lồng** nhau → `O(n) × O(n) = O(n²)`.

## ⚡ Ghi nhớ trong 30 giây
1. Tìm kiếm nhị phân: **Mảng đã sắp xếp** + chia đôi liên tục → **`O(log n)`**.
2. Nối tiếp lấy **max**, lồng nhau lấy **tích**, bỏ **hằng số nhân**.$MD$
  WHERE slug = 'bai-1-cs-tim-kiem-nhi-phan-sap-xep-do-phuc-tap';

  UPDATE public.lessons
  SET content_md = $MD$## 🎯 Mục tiêu bài học
- Mô phỏng được từng bước chạy của **Sắp xếp chọn (Selection)**, **Sắp xếp chèn (Insertion)** và **Sắp xếp nổi bọt (Bubble)**.
- Viết và lần vết được một **hàm đệ quy** có điều kiện dừng.

## 📊 Bảng so sánh 3 thuật toán Sắp xếp cơ bản
| Thuật toán | Ý tưởng cốt lõi (1 dòng dễ nhớ) | Tốt nhất | Xấu nhất |
| :--- | :--- | :---: | :---: |
| **Sắp xếp Chọn (Selection)** | Mỗi bước tìm phần tử **nhỏ nhất** đoạn chưa xếp, đổi chỗ lên đầu | `O(n²)` | `O(n²)` |
| **Sắp xếp Chèn (Insertion)** | Lấy `a[i]` **chèn vào đúng vị trí** trong dãy con `a[0..i-1]` đã xếp | **`O(n)`** *(đã tăng dần)* | `O(n²)` *(giảm dần)* |
| **Sắp xếp Nổi bọt (Bubble)** | So sánh **cặp kề nhau** `a[j]` và `a[j+1]`, sai thứ tự thì hoán đổi để số lớn "nổi" về cuối | `O(n)` *(có cờ dừng)* | `O(n²)` |

## 💻 Mã nguồn mẫu: Sắp xếp Chèn & Đệ quy
```python
# 1. Sắp xếp Chèn (Insertion Sort) tăng dần
def insertion_sort(a):
    for i in range(1, len(a)):
        x = a[i]
        j = i - 1
        while j >= 0 and a[j] > x:     # Dịch các phần tử > x sang phải
            a[j + 1] = a[j]
            j -= 1
        a[j + 1] = x                   # Chèn x vào đúng vị trí

# 2. Hàm Đệ quy tính giai thừa n!
def giaithua(n):
    if n <= 1:                         # (1) Điều kiện dừng (Base case) — BẮT BUỘC
        return 1
    return n * giaithua(n - 1)         # (2) Lời gọi đệ quy thu nhỏ bài toán
```


## 🛠️ Thực hành chạy tay 3 thuật toán Sắp xếp & 2 hàm Đệ quy

### 📘 Bài thực hành 1: So sánh trạng thái mảng `a = [5, 2, 8, 1, 4]` sau từng bước tăng dần
| Thuật toán | Sau bước 1 | Sau bước 2 | Nhận xét nhanh để khoanh trắc nghiệm |
| :--- | :--- | :--- | :--- |
| **Selection Sort (Chọn)** | `[1, 2, 8, 5, 4]` | `[1, 2, 8, 5, 4]` | 2 phần tử nhỏ nhất (`1, 2`) cố định ở **đầu mảng** |
| **Insertion Sort (Chèn)** | `[2, 5, 8, 1, 4]` | `[2, 5, 8, 1, 4]` | Đoạn đầu `a[0..2]` tăng dần tương đối với nhau |
| **Bubble Sort (Nổi bọt)** | `[2, 5, 1, 4, 8]` | `[2, 1, 4, 5, 8]` | 2 phần tử lớn nhất (`5, 8`) nổi về **cuối mảng** |

### 📗 Bài thực hành 2: Lần vết 2 hàm Đệ quy kinh điển
```python
# 1. Tính tổng S(n) = 1 + 2 + ... + n
def tong(n):
    if n == 1: return 1          # Điều kiện dừng
    return n + tong(n - 1)
# tong(4) = 4 + tong(3) = 4 + 3 + 2 + 1 = 10

# 2. Số Fibonacci: F(0)=0, F(1)=1, F(n)=F(n-1)+F(n-2)
def fib(n):
    if n <= 1: return n
    return fib(n - 1) + fib(n - 2)
# fib(5) = 5 (dãy: 0, 1, 1, 2, 3, 5)
```
## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Hàm đệ quy thiếu điều kiện dừng:** Gây lặp vô hạn dẫn tới lỗi tràn ngăn xếp (`RecursionError`).
- **⚠️ Nhầm kết quả sau `k` bước:**
  - **Selection Sort** sau `k` bước → `k` phần tử **nhỏ nhất toàn mảng** ở đầu mảng.
  - **Bubble Sort** sau `k` bước → `k` phần tử **lớn nhất toàn mảng** ở cuối mảng.
  - **Insertion Sort** sau `k` bước → đoạn đầu `a[0..k]` được sắp xếp tương đối với nhau.

## ⚡ Ghi nhớ trong 30 giây
1. **Chọn** = tìm min đưa lên đầu · **Chèn** = chèn vào dãy đã xếp · **Nổi bọt** = đổi chỗ cặp kề nhau.
2. **Insertion Sort** chạy nhanh nhất `O(n)` khi mảng **đã tăng dần** và chậm nhất `O(n²)` khi mảng **giảm dần**.
3. Đệ quy luôn gồm 2 phần: **Điều kiện dừng** + **Bước gọi lại chính nó tiến về điểm dừng**.$MD$
  WHERE slug = 'bai-2-cs-cac-thuat-toan-sap-xep-va-de-quy';

  UPDATE public.lessons
  SET content_md = $MD$## 🎯 Mục tiêu bài học
- Nắm kĩ thuật **Thiết kế từ trên xuống (Làm mịn dần)** và lợi ích của **Thiết kế mô-đun / Thư viện chương trình**.
- Phân biệt **Mảng 2 chiều**, **Danh sách liên kết**, **Ngăn xếp (Stack – LIFO)** và **Hàng đợi (Queue – FIFO)**.
- Biết vai trò và cách thiết kế **bộ dữ liệu kiểm thử (Test-suite)**.

## 📊 Khối 1: Bảng so sánh 4 Cấu trúc dữ liệu cốt lõi
| Cấu trúc dữ liệu | Nguyên tắc / Cách tổ chức | Truy cập `i` | Thêm / Xóa |
| :--- | :--- | :---: | :---: |
| **Mảng 1 chiều & 2 chiều** | Các ô nhớ liên tiếp, truy cập trực tiếp `a[i]` hoặc `a[hang][cot]` | **`O(1)`** | Chậm `O(n)` ở giữa |
| **Danh sách liên kết** | Mỗi nút chứa `(dữ liệu + con trỏ trỏ nút kế tiếp)` | Chậm `O(n)` | **Nhanh `O(1)`** tại con trỏ |
| **Ngăn xếp (Stack)** | **LIFO** — Vào sau, ra trước (giống chồng đĩa / nút Undo) | Đỉnh `O(1)` | Đỉnh `O(1)` |
| **Hàng đợi (Queue)** | **FIFO** — Vào trước, ra trước (giống hàng đợi in ấn) | Đầu `O(1)` | Đầu/Cuối `O(1)` |

## 💻 Khối 2: Mảng 2 chiều Python & Nguyên tắc Kiểm thử
```python
# Mảng 2 chiều (2 hàng × 3 cột)
a = [
    [1, 4, 7],   # hàng 0
    [2, 5, 8],   # hàng 1
]
print(a[1][2])   # In ra 8 (hàng 1, cột 2)
```

- **Làm mịn dần (Top-down):** Phân rã bài toán lớn thành các mô-đun con độc lập → nhiều người làm song song, dễ bảo trì & tái sử dụng.
- **Kiểm thử (Testing):** Giúp **phát hiện lỗi và tăng độ tin cậy**, nhưng **KHÔNG chứng minh tuyệt đối** chương trình đúng với mọi dữ liệu. Bộ test tốt phải phủ **trường hợp biên** (mảng rỗng `[]`, đầu mảng, cuối mảng, không tìm thấy).


## 🛠️ Thực hành Mảng 2 chiều, Stack/Queue và Thiết kế Test-case

### 📘 Bài thực hành 1: Duyệt Mảng 2 chiều tính tổng từng hàng & đường chéo chính
```python
a = [
    [1, 4, 7],
    [2, 5, 8],
    [3, 6, 9],
]
tong_cheo = sum(a[i][i] for i in range(len(a)))   # 1 + 5 + 9 = 15
tong_hang_1 = sum(a[1])                           # 2 + 5 + 8 = 15
print("Đường chéo:", tong_cheo, "| Hàng 1:", tong_hang_1)
```

### 📗 Bài thực hành 2: Mô phỏng Ngăn xếp (Stack – LIFO) vs Hàng đợi (Queue – FIFO)
```python
# Ngăn xếp (LIFO — vào sau ra trước)
stack = []
stack.append(10); stack.append(20); stack.append(30)
print(stack.pop())     # Lấy ra 30 (phần tử vào sau cùng)

# Hàng đợi (FIFO — vào trước ra trước)
queue = []
queue.append(10); queue.append(20); queue.append(30)
print(queue.pop(0))    # Lấy ra 10 (phần tử vào đầu tiên)
```

### 📙 Bài thực hành 3: Thiết kế bộ Test-case phủ biên cho hàm `binary_search(a, x)`
- `TC1: a = [], x = 5` *(mảng rỗng)* → `-1`
- `TC2: a = [2, 5, 9], x = 2` *(đầu mảng)* → `0`
- `TC3: a = [2, 5, 9], x = 9` *(cuối mảng)* → `2`
- `TC4: a = [2, 5, 9], x = 7` *(không có trong mảng)* → `-1`
## ⚡ Ghi nhớ trong 30 giây
1. **Stack = LIFO** (Vào sau ra trước) · **Queue = FIFO** (Vào trước ra trước).
2. **Mảng** truy cập `O(1)`; **Danh sách liên kết** truy cập `O(n)` nhưng chèn/xóa linh hoạt.
3. **Kiểm thử** chỉ phát hiện lỗi — **không chứng minh tính đúng tuyệt đối**.$MD$
  WHERE slug = 'bai-2-cs-thiet-ke-mo-dun-mang-2-chieu-kiem-thu';

  UPDATE public.lessons
  SET content_md = $MD$## 🎯 Mục tiêu bài học
- Nhận biết 4 kiểu dữ liệu cơ bản (**`int`, `float`, `str`, `bool`**) và chuyển đổi kiểu (`int()`, `float()`, `str()`).
- Phân biệt chuẩn các toán tử **`/`, `//`, `%`, `**`** và câu lệnh rẽ nhánh **`if – elif – else`**.

## 🗺️ Infographic Tổng hợp Lập trình Python cơ bản
![Infographic Tổng hợp cấu trúc điều khiển, vòng lặp range, chỉ số danh sách và hàm trong Python](/infographics/infographic-python-basics-vi.svg)

## 📊 Khối 1: Kiểu dữ liệu & Toán tử hay bị hỏi nhất
| Nhóm | Kí hiệu / Hàm | Ví dụ | Kết quả |
| :--- | :--- | :--- | :--- |
| **Kiểu dữ liệu** | `int`, `float`, `str`, `bool` | `type(5)`, `type(5.0)`, `type("5")` | `int`, `float`, `str` |
| **Chia thực** | `/` | `7 / 2` | `3.5` *(luôn trả về `float`)* |
| **Chia lấy nguyên** | `//` | `7 // 2` | `3` |
| **Chia lấy dư** | `%` | `7 % 2` | `1` *(kiểm tra chẵn: `n % 2 == 0`)* |
| **Lũy thừa** | `**` | `2 ** 3` | `8` |
| **Nhập / Xuất** | `input()`, `print()` | `x = int(input())` | `input()` **luôn trả về kiểu `str`** |

## 💻 Khối 2: Cấu trúc rẽ nhánh `if – elif – else`
```python
diem = float(input("Nhập điểm: "))
if diem >= 8.0:
    print("Giỏi")          # Khối lệnh thụt lề 4 dấu cách
elif diem >= 6.5:
    print("Khá")
else:
    print("Đạt / Cần cố gắng")
```


## 🛠️ Thực hành 3 bài mẫu Python cơ bản & chạy tay kiểm tra

### 📘 Bài thực hành 1: Phân biệt phép chia `/`, `//`, `%` và ép kiểu `input()`
```python
a, b = 17, 5
print(a / b)        # 3.4  (chia thực → kiểu float)
print(a // b)       # 3    (chia lấy phần nguyên → kiểu int)
print(a % b)        # 2    (chia lấy phần dư → kiểu int)
print("12" + "34")  # 1234 (nối 2 xâu vì chưa ép kiểu int!)
```

### 📗 Bài thực hành 2: Xếp loại học lực bằng `if – elif – else`
```python
diem = 7.8
if diem >= 8.0:
    kq = "Giỏi"
elif diem >= 6.5:
    kq = "Khá"      # Điều kiện 7.8 >= 6.5 ĐÚNG → chọn nhánh này và dừng!
else:
    kq = "Đạt"
print(kq)           # In ra: Khá
```

### 📙 Bài thực hành 3: Kiểm tra số chẵn chia hết cho 3
```python
n = 18
if n % 2 == 0 and n % 3 == 0:
    print("Chia hết cho 6")
else:
    print("Không thỏa mãn")
# Với n = 18: 18 % 2 == 0 (True) và 18 % 3 == 0 (True) → In ra: Chia hết cho 6
```
## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Quên ép kiểu sau `input()`:** `"12" + "34"` cho ra **`"1234"`** (nối xâu), muốn cộng số phải ép `int(input())`.
- **⚠️ Nhầm `=` (gán) với `==` (so sánh bằng):** Trong điều kiện `if` bắt buộc dùng `==`.

## ⚡ Ghi nhớ trong 30 giây
1. `input()` luôn trả về **`str`** · `/` luôn trả về **`float`**.
2. **`//`** = chia nguyên · **`%`** = chia dư · **`**`** = lũy thừa.
3. Python phân tách khối lệnh bằng **thụt lề (indentation)** sau dấu hai chấm **`:`**.$MD$
  WHERE slug = 'bai-1-cau-truc-dieu-khien-list-ham-python';

  UPDATE public.lessons
  SET content_md = $MD$## 🎯 Mục tiêu bài học
- Lần vết chính xác vòng lặp **`for i in range(...)`** và **`while`**.
- Thao tác thành thạo trên **Danh sách (`list`)** và **Xâu kí tự (`str`)**: chỉ số, `len()`, `append()`, `split()`, cắt lát `[:]`.

## 📊 Khối 1: Bảng tra nhanh `range()`, `list` và `str`
| Cú pháp | Ý nghĩa & Kết quả |
| :--- | :--- |
| `range(5)` | `0, 1, 2, 3, 4` *(5 số, **không gồm số 5**)* |
| `range(2, 10, 3)` | `2, 5, 8` *(từ `start=2`, bước `+3`, dừng trước `10`)* |
| `a = [10, 20, 30, 40]` | `a[0] = 10` (đầu) · `a[-1] = 40` (cuối) · `len(a) = 4` |
| `a[1:3]` *(cắt lát)* | `[20, 30]` *(từ chỉ số `1` đến `3-1 = 2`)* |
| `a.append(50)` | Thêm `50` vào **cuối** danh sách `a` |
| `s.split()` | Tách xâu thành danh sách các từ theo dấu cách |

## 💻 Khối 2: Mẫu vòng lặp & duyệt danh sách hay thi
```python
ds = [5, 8, 7, 10, 6]
dem = 0
for x in ds:               # Duyệt trực tiếp từng phần tử
    if x >= 8:
        dem += 1
print("Số điểm giỏi:", dem)  # Kết quả: 2 (gồm 8 và 10)

# Tách từng chữ số bằng while
n, tong = 1234, 0
while n > 0:
    tong += n % 10         # Lấy chữ số cuối
    n //= 10               # Bỏ chữ số cuối
print(tong)                # Kết quả: 10
```


## 🛠️ Thực hành 3 bài mẫu Vòng lặp – Xâu – Danh sách có bảng chạy tay

### 📘 Bài thực hành 1: Tính tổng số lẻ với `for ... range()`
```python
s = 0
for i in range(1, 8, 2):   # i lần lượt là: 1, 3, 5, 7 (dừng trước 8)
    s += i
print(s)                   # 1 + 3 + 5 + 7 = 16
```

### 📗 Bài thực hành 2: Đếm số chữ số & tính tổng chữ số bằng `while`
```python
n, tong = 259, 0
while n > 0:
    tong += n % 10         # Vòng 1: +9 (n=25) | Vòng 2: +5 (n=2) | Vòng 3: +2 (n=0)
    n //= 10
print(tong)                # Kết quả: 16
```

### 📙 Bài thực hành 3: Thao tác Danh sách `list` & Xâu `str`
```python
ds = [6, 9, 7, 10]
ds.append(8)               # ds = [6, 9, 7, 10, 8]
print(ds[1:4])             # [9, 7, 10] (từ chỉ số 1 đến 3)
print(ds[-1], len(ds))     # 8 5

cau = "THPT Tran Phu"
tu = cau.split()           # ['THPT', 'Tran', 'Phu']
print(len(tu))             # 3 từ
```
## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Nhầm `range(1, 5)` chạy tới 5:** Sai! `range(a, b)` dừng ở **`b - 1`** (chỉ gồm `1, 2, 3, 4`).
- **⚠️ Xâu `str` là bất biến (immutable):** Không thể gán `s[0] = 'A'` (báo lỗi `TypeError`), trong khi `list` thì sửa được `a[0] = 9`.
- **⚠️ Gán `b = a` với danh sách:** `a` và `b` trỏ chung 1 vùng nhớ; muốn sao chép độc lập dùng `b = a[:]`.

## ⚡ Ghi nhớ trong 30 giây
1. Chỉ số Python bắt đầu từ **`0`**; chỉ số cuối là **`-1`** hoặc **`len(a) - 1`**.
2. `range(a, b)` và cắt lát `a[i:j]` đều **không lấy cận phải**.
3. Biết trước số lần lặp dùng **`for`**; chưa biết trước dùng **`while`**.$MD$
  WHERE slug = 'bai-2-vong-lap-xau-va-danh-sach-python';

  UPDATE public.lessons
  SET content_md = $MD$## 🎯 Mục tiêu bài học
- Khai báo và gọi đúng hàm bằng từ khóa **`def`**, phân biệt **tham số** với **đối số**.
- Phân biệt rõ hàm có **`return`** với lệnh **`print()`**, và **biến cục bộ** với **biến toàn cục**.

## 💻 Khối 1: Cấu trúc Hàm & Phạm vi biến trong Python
```python
x = 10                          # Biến TOÀN CỤC (global) — dùng được trong cả chương trình

def tinh_tong(a, b=5):          # a, b là tham số (b có giá trị mặc định là 5)
    kq = a + b                  # kq là biến CỤC BỘ (local) — chỉ tồn tại bên trong hàm
    return kq                   # Trả kết quả về nơi gọi và KẾT THÚC HÀM NGAY

print(tinh_tong(3, 4))          # Truyền đủ 2 đối số → 7
print(tinh_tong(3))             # Dùng b mặc định = 5 → 8
```

## 📊 Khối 2: Bảng đối chiếu hay ra đề
| Cặp khái niệm | Điểm khác biệt cốt lõi |
| :--- | :--- |
| **`return` vs `print()`** | `return` trả giá trị để gán vào biến/tính tiếp và **dừng hàm**; `print()` chỉ in ra màn hình (hàm không có `return` trả về `None`) |
| **Biến cục bộ vs Toàn cục** | Biến tạo **bên trong hàm** chỉ dùng được trong hàm; muốn **sửa** biến toàn cục bên trong hàm phải khai báo **`global ten_bien`** |
| **Tham số vs Đối số** | **Tham số** khai báo trong `def f(a, b)`; **Đối số** là giá trị truyền vào khi gọi `f(3, 4)` |


## 🛠️ Thực hành 3 bài mẫu Hàm & Phạm vi biến hay gặp trong đề thi

### 📘 Bài thực hành 1: Hàm có tham số mặc định & `return`
```python
def tinh_tien(so_luong, don_gia=20000):
    return so_luong * don_gia

print(tinh_tien(3))          # Dùng don_gia mặc định 20000 → 60000
print(tinh_tien(3, 15000))   # Truyền đủ 2 đối số → 45000
```

### 📗 Bài thực hành 2: Hàm kiểm tra số nguyên tố
```python
def la_nguyen_to(n):
    if n < 2:
        return False
    for i in range(2, int(n ** 0.5) + 1):
        if n % i == 0:
            return False
    return True

print(la_nguyen_to(11), la_nguyen_to(12))   # True False
```

### 📙 Bài thực hành 3: Phân biệt Biến cục bộ vs `global` (Bẫy kinh điển!)
```python
x = 10
def khong_doi():
    x = 99           # Tạo biến CỤC BỘ mới, KHÔNG ảnh hưởng x bên ngoài
def co_doi():
    global x
    x = 50           # Khai báo global → sửa trực tiếp biến x bên ngoài

khong_doi()
print(x)             # Vẫn in ra: 10
co_doi()
print(x)             # Bây giờ in ra: 50
```
## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Gọi `kq = ham_chi_co_print()`:** Hàm chỉ có `print()` mà không có `return` sẽ trả về **`None`**.
- **⚠️ Gán `x = 20` trong hàm mà không khai báo `global x`:** Python tạo một **biến cục bộ mới** tên `x`, biến toàn cục `x` bên ngoài **không thay đổi**.

## ⚡ Ghi nhớ trong 30 giây
1. Khai báo hàm bằng **`def ten_ham(tham_so):`**, trả giá trị bằng **`return`**.
2. Hàm không có `return` trả về **`None`**.
3. Muốn thay đổi biến toàn cục bên trong hàm cần khai báo **`global`**.$MD$
  WHERE slug = 'bai-3-ham-def-va-pham-vi-bien-python';

END $$;
