-- ============================================================================
-- supabase/seed.sql
-- Dữ liệu khởi tạo chuẩn (levels, badges, daily_mission_templates)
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

-- 4. Danh mục chủ đề (topics) KHÔNG nạp ở đây: 11 chủ đề GDPT 2018 do migration
--    0009_seed_gdpt2018_theory_library.sql tạo và 0010_topics_by_grade_level.sql
--    phân loại theo lớp 10/11/12. (Supabase chạy seed.sql SAU các migration, nếu nạp
--    chủ đề ở đây sẽ ghi đè/trùng với dữ liệu của migration.)
