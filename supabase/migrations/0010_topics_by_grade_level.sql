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
