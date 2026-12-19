-- ============================================================================
-- supabase/seed.sql
-- Dữ liệu khởi tạo chuẩn (KHÔNG seed tài khoản người dùng ở đây — xem
-- DATABASE_SCHEMA.md mục 9.5).
--
-- Lưu ý:
--   * 11 chủ đề GDPT 2018 do migration 0009 & 0010 quản lý.
--   * 6 cấp độ, 8 huy hiệu, 5 nhiệm vụ hằng ngày do migration 0023_gamification_phase5.sql
--     quản lý (chạy idempotent cùng các migration khác).
-- Không nạp lại dữ liệu cũ ở đây để tránh ghi đè danh mục khi chạy `supabase db reset`.
-- ============================================================================

SELECT 1;
