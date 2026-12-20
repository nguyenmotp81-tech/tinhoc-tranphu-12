-- 0040: Cấp quyền bảng cho service_role (dùng bởi Edge Functions quản lý tài khoản).
-- Dự án Supabase không tự cấp quyền bảng mặc định cho service_role, khiến
-- provision-accounts / manage-account / change-password nhận lỗi 42501 khi đọc
-- public.profiles ("Không tìm thấy hồ sơ người dùng"). service_role chỉ tồn tại
-- trên máy chủ (khóa bí mật trong môi trường Edge Functions), không lộ ra client.

GRANT USAGE ON SCHEMA public TO service_role;
GRANT ALL ON ALL TABLES IN SCHEMA public TO service_role;
GRANT ALL ON ALL SEQUENCES IN SCHEMA public TO service_role;

ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT ALL ON TABLES TO service_role;
ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT ALL ON SEQUENCES TO service_role;
