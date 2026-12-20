-- ============================================================================
-- 0038_practice_group_reward_enums.sql
-- Giá trị ENUM mới cho phần thưởng "Luyện đề các tỉnh" theo nhóm (migration
-- 0039 dùng). Tách riêng vì giá trị ENUM mới chỉ dùng được sau khi giao dịch
-- thêm nó đã commit.
-- ============================================================================
ALTER TYPE public.xp_source ADD VALUE IF NOT EXISTS 'practice_group';
ALTER TYPE public.mission_action ADD VALUE IF NOT EXISTS 'complete_practice_group';
