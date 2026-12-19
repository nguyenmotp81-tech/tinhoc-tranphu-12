-- ============================================================================
-- 0022_gamification_enums.sql
-- Giai đoạn 5 (game hoá): thêm giá trị ENUM. Tách riêng vì PostgreSQL không cho
-- dùng giá trị ENUM mới trong cùng giao dịch đã thêm nó (xem 0023).
-- ============================================================================

-- Nguồn XP mới: tiến bộ điểm đề thi, hoàn thành nhiệm vụ giáo viên giao
ALTER TYPE public.xp_source ADD VALUE IF NOT EXISTS 'progress';
ALTER TYPE public.xp_source ADD VALUE IF NOT EXISTS 'assignment';

-- Hành động nhiệm vụ hằng ngày mới
ALTER TYPE public.mission_action ADD VALUE IF NOT EXISTS 'answer_practice';
ALTER TYPE public.mission_action ADD VALUE IF NOT EXISTS 'review_wrong';
ALTER TYPE public.mission_action ADD VALUE IF NOT EXISTS 'complete_practice_set';
