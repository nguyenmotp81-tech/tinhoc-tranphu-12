-- ============================================================================
-- 0041_companion_wardrobe.sql
-- Tủ đồ cho nhân vật đồng hành (giải trí, động viên học tập):
--   * Thêm 4 nhân vật mới: kỳ lân, kỳ giông hồng, cáo nhỏ, chim cánh cụt
--   * Danh mục món đồ public.companion_items (mũ, kính, đồ đeo cổ, màu lông, phông nền),
--     mỗi món mở khóa theo cấp độ (cấp chỉ tăng nhờ XP từ hoạt động học thật)
--   * profiles.companion_outfit: bộ đồ đang mặc; chỉ ghi qua RPC set_my_companion_outfit
--     (máy chủ kiểm tra món tồn tại, đúng ô và đã mở khóa ở cấp hiện tại)
-- Không cộng/trừ XP. Chạy lại nhiều lần an toàn.
-- ============================================================================

ALTER TABLE public.profiles DROP CONSTRAINT IF EXISTS profiles_companion_check;
ALTER TABLE public.profiles
  ADD CONSTRAINT profiles_companion_check
  CHECK (companion IN ('bit', 'byte', 'pixel', 'code', 'panda', 'capy', 'duck', 'bunny', 'unicorn', 'axolotl', 'fox', 'penguin'));

CREATE OR REPLACE FUNCTION public.set_my_companion(p_companion text)
RETURNS text
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
  PERFORM private.assert_can_use();
  IF p_companion IS NULL
     OR p_companion NOT IN ('bit', 'byte', 'pixel', 'code', 'panda', 'capy', 'duck', 'bunny', 'unicorn', 'axolotl', 'fox', 'penguin') THEN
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

-- Danh mục món đồ ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.companion_items (
  id text PRIMARY KEY,
  slot text NOT NULL CHECK (slot IN ('hat', 'glasses', 'neck', 'color', 'bg')),
  name text NOT NULL,
  unlock_level smallint NOT NULL CHECK (unlock_level BETWEEN 1 AND 6),
  created_at timestamptz NOT NULL DEFAULT now()
);

ALTER TABLE public.companion_items ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS companion_items_select_all ON public.companion_items;
CREATE POLICY companion_items_select_all ON public.companion_items
  FOR SELECT TO authenticated USING (true);

-- Danh mục do migration quản lý: client chỉ đọc, không có quyền ghi.
REVOKE ALL ON public.companion_items FROM anon, authenticated;
GRANT SELECT ON public.companion_items TO authenticated;

INSERT INTO public.companion_items (id, slot, name, unlock_level) VALUES
  ('hat_flower', 'hat', 'Vòng hoa xuân', 1),
  ('hat_cap', 'hat', 'Mũ lưỡi trai', 1),
  ('hat_bow', 'hat', 'Nơ cài tóc', 1),
  ('hat_beanie', 'hat', 'Mũ len quả bông', 2),
  ('hat_party', 'hat', 'Mũ sinh nhật', 2),
  ('hat_grad', 'hat', 'Mũ tốt nghiệp', 3),
  ('hat_witch', 'hat', 'Mũ phù thủy', 4),
  ('hat_tiara', 'hat', 'Vương miện trái tim', 5),
  ('glasses_round', 'glasses', 'Kính tròn mọt sách', 1),
  ('glasses_heart', 'glasses', 'Kính trái tim', 2),
  ('glasses_star', 'glasses', 'Kính ngôi sao', 3),
  ('glasses_cool', 'glasses', 'Kính râm siêu ngầu', 4),
  ('glasses_pixel', 'glasses', 'Kính pixel', 5),
  ('neck_bow', 'neck', 'Nơ hồng', 1),
  ('neck_bell', 'neck', 'Chuông vàng', 1),
  ('neck_scarf', 'neck', 'Khăn len kẻ sọc', 2),
  ('neck_tie', 'neck', 'Cà vạt học sinh', 3),
  ('neck_medal', 'neck', 'Huy chương vàng', 5),
  ('color_pink', 'color', 'Hồng kẹo bông', 1),
  ('color_mint', 'color', 'Xanh bạc hà', 1),
  ('color_lavender', 'color', 'Tím oải hương', 2),
  ('color_peach', 'color', 'Cam đào', 2),
  ('color_sky', 'color', 'Xanh da trời', 3),
  ('color_lemon', 'color', 'Vàng chanh', 3),
  ('color_galaxy', 'color', 'Ngân hà', 5),
  ('color_rainbow', 'color', 'Cầu vồng', 6),
  ('bg_hearts', 'bg', 'Trái tim', 1),
  ('bg_bubbles', 'bg', 'Bong bóng', 1),
  ('bg_clouds', 'bg', 'Mây trắng', 2),
  ('bg_stars', 'bg', 'Sao lấp lánh', 2),
  ('bg_rainbow', 'bg', 'Cầu vồng', 3),
  ('bg_confetti', 'bg', 'Pháo giấy', 4),
  ('bg_galaxy', 'bg', 'Dải ngân hà', 5)
ON CONFLICT (id) DO UPDATE
  SET slot = EXCLUDED.slot, name = EXCLUDED.name, unlock_level = EXCLUDED.unlock_level;

-- Bộ đồ đang mặc -------------------------------------------------------------
ALTER TABLE public.profiles
  ADD COLUMN IF NOT EXISTS companion_outfit jsonb NOT NULL DEFAULT '{}'::jsonb;

ALTER TABLE public.profiles DROP CONSTRAINT IF EXISTS profiles_companion_outfit_check;
ALTER TABLE public.profiles
  ADD CONSTRAINT profiles_companion_outfit_check
  CHECK (jsonb_typeof(companion_outfit) = 'object');

-- Lưu bộ đồ: nhận object {ô: id món | null}, bỏ qua ô trống; từ chối món không
-- tồn tại, sai ô hoặc chưa mở khóa. Trả về bộ đồ đã lưu.
CREATE OR REPLACE FUNCTION public.set_my_companion_outfit(p_outfit jsonb)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_level integer;
  v_clean jsonb := '{}'::jsonb;
  v_key text;
  v_val jsonb;
  v_item public.companion_items%ROWTYPE;
BEGIN
  PERFORM private.assert_can_use();
  IF p_outfit IS NULL OR jsonb_typeof(p_outfit) <> 'object' THEN
    RAISE EXCEPTION 'Bộ đồ không hợp lệ.' USING ERRCODE = '22023';
  END IF;

  SELECT level INTO v_level FROM public.profiles WHERE id = auth.uid();
  IF v_level IS NULL THEN
    RAISE EXCEPTION 'Không tìm thấy hồ sơ.' USING ERRCODE = '42501';
  END IF;

  FOR v_key, v_val IN SELECT key, value FROM jsonb_each(p_outfit) LOOP
    IF v_key NOT IN ('hat', 'glasses', 'neck', 'color', 'bg') THEN
      RAISE EXCEPTION 'Ô đồ không hợp lệ: %', v_key USING ERRCODE = '22023';
    END IF;
    CONTINUE WHEN jsonb_typeof(v_val) = 'null';
    IF jsonb_typeof(v_val) <> 'string' THEN
      RAISE EXCEPTION 'Món đồ không hợp lệ.' USING ERRCODE = '22023';
    END IF;
    SELECT * INTO v_item FROM public.companion_items WHERE id = v_val #>> '{}';
    IF NOT FOUND OR v_item.slot <> v_key THEN
      RAISE EXCEPTION 'Món đồ không hợp lệ.' USING ERRCODE = '22023';
    END IF;
    IF v_item.unlock_level > v_level THEN
      RAISE EXCEPTION 'Món "%" mở khóa ở cấp %.', v_item.name, v_item.unlock_level
        USING ERRCODE = '42501';
    END IF;
    v_clean := v_clean || jsonb_build_object(v_key, v_item.id);
  END LOOP;

  UPDATE public.profiles SET companion_outfit = v_clean WHERE id = auth.uid();
  RETURN v_clean;
END;
$$;
REVOKE EXECUTE ON FUNCTION public.set_my_companion_outfit(jsonb) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.set_my_companion_outfit(jsonb) TO authenticated;
