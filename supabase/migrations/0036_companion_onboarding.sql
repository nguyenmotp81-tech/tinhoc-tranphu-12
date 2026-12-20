-- ============================================================================
-- 0036_companion_onboarding.sql
-- Chọn nhân vật đồng hành ngay khi bắt đầu học:
--   * Thêm 4 nhân vật mới dễ thương, vui tính (gấu trúc, capybara, vịt, thỏ)
--   * profiles.companion_chosen_at: NULL = học sinh chưa chọn → app hiện màn
--     chào mừng chọn nhân vật ở lần đăng nhập đầu
--   * set_my_companion ghi nhận thời điểm chọn
-- Không đổi XP/cấp độ. Chạy lại nhiều lần an toàn.
-- ============================================================================

ALTER TABLE public.profiles
  ADD COLUMN IF NOT EXISTS companion_chosen_at timestamptz NULL;

ALTER TABLE public.profiles DROP CONSTRAINT IF EXISTS profiles_companion_check;
ALTER TABLE public.profiles
  ADD CONSTRAINT profiles_companion_check
  CHECK (companion IN ('bit', 'byte', 'pixel', 'code', 'panda', 'capy', 'duck', 'bunny'));

CREATE OR REPLACE FUNCTION public.set_my_companion(p_companion text)
RETURNS text
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
  PERFORM private.assert_can_use();
  IF p_companion IS NULL
     OR p_companion NOT IN ('bit', 'byte', 'pixel', 'code', 'panda', 'capy', 'duck', 'bunny') THEN
    RAISE EXCEPTION 'Nhân vật không hợp lệ.' USING ERRCODE = '22023';
  END IF;
  UPDATE public.profiles
  SET companion = p_companion,
      companion_chosen_at = COALESCE(companion_chosen_at, now())
  WHERE id = auth.uid();
  RETURN p_companion;
END;
$$;
REVOKE EXECUTE ON FUNCTION public.set_my_companion(text) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.set_my_companion(text) TO authenticated;
