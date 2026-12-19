-- ============================================================================
-- supabase/seed.sql
-- Dữ liệu khởi tạo chuẩn (levels, badges, daily_mission_templates, topics GDPT 2018)
-- KHÔNG seed tài khoản người dùng ở đây (xem DATABASE_SCHEMA.md mục 9.5)
-- ============================================================================

-- 1. 20 mốc cấp độ (levels)
INSERT INTO public.levels (level, title, min_xp, badge_icon) VALUES
  (1,  'Khởi động Bit',         0,     'sparkles'),
  (2,  'Tân binh Byte',         100,   'zap'),
  (3,  'Người mở khóa Logic',   250,   'cpu'),
  (4,  'Khám phá Internet',     450,   'globe'),
  (5,  'Chiến binh HTML',       700,   'code'),
  (6,  'Nghệ nhân CSS',         1000,  'palette'),
  (7,  'Kỹ sư Mạng tập sự',     1400,  'network'),
  (8,  'Người gác cổng Số',     1900,  'shield'),
  (9,  'Nhà phân tích Dữ liệu', 2500,  'database'),
  (10, 'Chuyên gia Thuật toán', 3200,  'binary'),
  (11, 'Kỹ sư Trí tuệ nhân tạo',4000,  'brain'),
  (12, 'Bậc thầy Đúng/Sai',     5000,  'check-circle'),
  (13, 'Cao thủ Luyện đề',      6200,  'file-check'),
  (14, 'Ngọn lửa Kiên trì',     7600,  'flame'),
  (15, 'Chinh phục 8+',         9200,  'award'),
  (16, 'Chinh phục 9+',         11200, 'medal'),
  (17, 'Ngôi sao Tin học 12',   13500, 'star'),
  (18, 'Kiện tướng Trần Phú',   16500, 'trophy'),
  (19, 'Á khoa Kỳ thi',         20500, 'crown'),
  (20, 'Thủ khoa Trần Phú',     25000, 'crown')
ON CONFLICT (level) DO UPDATE SET
  title = EXCLUDED.title,
  min_xp = EXCLUDED.min_xp,
  badge_icon = EXCLUDED.badge_icon;

-- 2. Danh mục huy hiệu (badges)
INSERT INTO public.badges (code, name, description, icon, rule_type, rule_threshold, xp_bonus) VALUES
  ('FIRST_LESSON',     'Bước chân đầu tiên',  'Hoàn thành bài học lý thuyết đầu tiên.',          'book-open',   'lessons_completed', 1,   30),
  ('FIVE_LESSONS',     'Học giả Tin học',     'Hoàn thành 5 bài học lý thuyết.',                 'graduation-cap','lessons_completed', 5, 60),
  ('STREAK_7',         'Ngọn lửa 7 ngày',     'Duy trì chuỗi học tập liên tiếp 7 ngày.',         'flame',       'streak_days',       7,   80),
  ('STREAK_30',        'Bền bỉ 30 ngày',      'Duy trì chuỗi học tập liên tiếp 30 ngày.',        'flame',       'streak_days',       30,  200),
  ('PRACTICE_20',      'Khởi động Luyện tập', 'Trả lời đúng 20 câu hỏi luyện tập.',              'target',      'practice_correct',  20,  50),
  ('PRACTICE_100',     'Chiến binh Luyện tập','Trả lời đúng 100 câu hỏi luyện tập.',             'swords',      'practice_correct',  100, 150),
  ('FIRST_EXAM',       'Chạm ngõ Phòng thi',  'Hoàn thành đề thi thử đầu tiên.',                 'clipboard-check','exams_submitted', 1,   60),
  ('EXAM_SCORE_9',     'Chinh phục 9+',       'Đạt từ 9.0 điểm trở lên ở lượt làm đầu tiên.',    'trophy',      'exam_score_9',      9,   200)
ON CONFLICT (code) DO UPDATE SET
  name = EXCLUDED.name,
  description = EXCLUDED.description,
  icon = EXCLUDED.icon,
  rule_type = EXCLUDED.rule_type,
  rule_threshold = EXCLUDED.rule_threshold,
  xp_bonus = EXCLUDED.xp_bonus;

-- 3. Mẫu nhiệm vụ hằng ngày (daily_mission_templates)
INSERT INTO public.daily_mission_templates (code, title, description, action_type, target_count, xp_reward, is_active) VALUES
  ('READ_1_LESSON',     'Hoàn thành 1 bài lý thuyết',     'Đọc xong và vượt qua kiểm tra nhanh 1 bài học hôm nay.', 'complete_lesson',         1,   30, true),
  ('SOLVE_10_PRACTICE', 'Trả lời đúng 10 câu luyện tập',  'Rèn luyện kỹ năng với 10 câu đúng theo chủ đề.',         'answer_practice_correct', 10,  40, true),
  ('FINISH_1_EXAM',     'Hoàn thành 1 đề thi thử',        'Nộp hoàn chỉnh 1 đề thi thử hoặc đề kiểm tra.',          'submit_exam',             1,   50, true),
  ('EARN_100_XP',       'Tích lũy 100 XP trong ngày',     'Đạt tổng cộng 100 điểm kinh nghiệm hôm nay.',            'earn_xp',                 100, 30, true)
ON CONFLICT (code) DO UPDATE SET
  title = EXCLUDED.title,
  description = EXCLUDED.description,
  action_type = EXCLUDED.action_type,
  target_count = EXCLUDED.target_count,
  xp_reward = EXCLUDED.xp_reward,
  is_active = EXCLUDED.is_active;

-- 4. Danh mục chủ đề chuẩn Tin học 12 GDPT 2018 (topics)
INSERT INTO public.topics (code, title, slug, description, track, icon, order_index, is_published) VALUES
  ('A',     'Máy tính và xã hội tri thức (Trí tuệ nhân tạo)',           'chu-de-a-tri-tue-nhan-tao',         'Giới thiệu Trí tuệ nhân tạo (AI), ứng dụng và cảnh báo an toàn trong xã hội tri thức.', 'common', 'brain',      1, true),
  ('B',     'Mạng máy tính và Internet',                                 'chu-de-b-mang-may-tinh-internet',   'Thiết bị mạng, giao thức mạng, thực hành kết nối và chia sẻ tài nguyên mạng.',          'common', 'network',    2, true),
  ('D',     'Đạo đức, pháp luật và văn hóa trong môi trường số',        'chu-de-d-dao-duc-moi-truong-so',    'Giữ gìn tính nhân văn, giao tiếp lịch sự và tuân thủ pháp luật trên không gian mạng.',  'common', 'shield',     3, true),
  ('F',     'Giải quyết vấn đề với sự trợ giúp của máy tính (HTML & CSS)','chu-de-f-html-css',                 'Tạo trang web bằng HTML, định dạng bố cục và giao diện bằng CSS chuẩn GDPT 2018.',       'common', 'code',       4, true),
  ('G',     'Hướng nghiệp với Tin học',                                  'chu-de-g-huong-nghiep-tin-hoc',     'Nhóm nghề dịch vụ và quản trị trong ngành Công nghệ thông tin.',                         'common', 'briefcase',  5, true),
  ('CS-1',  'Định hướng Khoa học máy tính (Mạng nâng cao, Mô phỏng & AI)','chu-de-cs-khoa-hoc-may-tinh',       'Cấu trúc dữ liệu, mạng nâng cao, mô phỏng và học máy/khoa học dữ liệu cơ bản.',         'cs',     'cpu',        6, true),
  ('ICT-1', 'Định hướng Tin học ứng dụng (Thiết bị số & Web nâng cao)', 'chu-de-ict-tin-hoc-ung-dung',       'Thực hành kết nối thiết bị số, bảo trì máy tính và tạo trang web bằng phần mềm.',       'ict',    'monitor',    7, true)
ON CONFLICT (code) DO UPDATE SET
  title = EXCLUDED.title,
  description = EXCLUDED.description,
  track = EXCLUDED.track,
  icon = EXCLUDED.icon,
  order_index = EXCLUDED.order_index,
  is_published = EXCLUDED.is_published;
