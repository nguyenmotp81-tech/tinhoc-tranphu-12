/**
 * Tủ đồ của nhân vật đồng hành: mũ, kính, đồ đeo cổ, màu lông và phông nền.
 * Món đồ mở khóa theo cấp độ học tập (cấp chỉ tăng nhờ XP từ hoạt động thật).
 * Danh mục id + cấp mở khóa phải trùng với public.companion_items (migration 0041);
 * máy chủ kiểm tra lại khi lưu.
 */
export type WardrobeSlot = 'hat' | 'glasses' | 'neck' | 'color' | 'bg';

export interface WardrobeItem {
  id: string;
  slot: WardrobeSlot;
  name: string;
  unlockLevel: number;
}

export type CompanionOutfit = Partial<Record<WardrobeSlot, string>>;

export const WARDROBE_SLOTS: { slot: WardrobeSlot; label: string }[] = [
  { slot: 'hat', label: 'Mũ' },
  { slot: 'glasses', label: 'Kính' },
  { slot: 'neck', label: 'Đồ đeo cổ' },
  { slot: 'color', label: 'Màu lông' },
  { slot: 'bg', label: 'Phông nền' },
];

export const WARDROBE_ITEMS: WardrobeItem[] = [
  { id: 'hat_flower', slot: 'hat', name: 'Vòng hoa xuân', unlockLevel: 1 },
  { id: 'hat_cap', slot: 'hat', name: 'Mũ lưỡi trai', unlockLevel: 1 },
  { id: 'hat_bow', slot: 'hat', name: 'Nơ cài tóc', unlockLevel: 1 },
  { id: 'hat_beanie', slot: 'hat', name: 'Mũ len quả bông', unlockLevel: 2 },
  { id: 'hat_party', slot: 'hat', name: 'Mũ sinh nhật', unlockLevel: 2 },
  { id: 'hat_grad', slot: 'hat', name: 'Mũ tốt nghiệp', unlockLevel: 3 },
  { id: 'hat_witch', slot: 'hat', name: 'Mũ phù thủy', unlockLevel: 4 },
  { id: 'hat_tiara', slot: 'hat', name: 'Vương miện trái tim', unlockLevel: 5 },

  { id: 'glasses_round', slot: 'glasses', name: 'Kính tròn mọt sách', unlockLevel: 1 },
  { id: 'glasses_heart', slot: 'glasses', name: 'Kính trái tim', unlockLevel: 2 },
  { id: 'glasses_star', slot: 'glasses', name: 'Kính ngôi sao', unlockLevel: 3 },
  { id: 'glasses_cool', slot: 'glasses', name: 'Kính râm siêu ngầu', unlockLevel: 4 },
  { id: 'glasses_pixel', slot: 'glasses', name: 'Kính pixel', unlockLevel: 5 },

  { id: 'neck_bow', slot: 'neck', name: 'Nơ hồng', unlockLevel: 1 },
  { id: 'neck_bell', slot: 'neck', name: 'Chuông vàng', unlockLevel: 1 },
  { id: 'neck_scarf', slot: 'neck', name: 'Khăn len kẻ sọc', unlockLevel: 2 },
  { id: 'neck_tie', slot: 'neck', name: 'Cà vạt học sinh', unlockLevel: 3 },
  { id: 'neck_medal', slot: 'neck', name: 'Huy chương vàng', unlockLevel: 5 },

  { id: 'color_pink', slot: 'color', name: 'Hồng kẹo bông', unlockLevel: 1 },
  { id: 'color_mint', slot: 'color', name: 'Xanh bạc hà', unlockLevel: 1 },
  { id: 'color_lavender', slot: 'color', name: 'Tím oải hương', unlockLevel: 2 },
  { id: 'color_peach', slot: 'color', name: 'Cam đào', unlockLevel: 2 },
  { id: 'color_sky', slot: 'color', name: 'Xanh da trời', unlockLevel: 3 },
  { id: 'color_lemon', slot: 'color', name: 'Vàng chanh', unlockLevel: 3 },
  { id: 'color_galaxy', slot: 'color', name: 'Ngân hà', unlockLevel: 5 },
  { id: 'color_rainbow', slot: 'color', name: 'Cầu vồng', unlockLevel: 6 },

  { id: 'bg_hearts', slot: 'bg', name: 'Trái tim', unlockLevel: 1 },
  { id: 'bg_bubbles', slot: 'bg', name: 'Bong bóng', unlockLevel: 1 },
  { id: 'bg_clouds', slot: 'bg', name: 'Mây trắng', unlockLevel: 2 },
  { id: 'bg_stars', slot: 'bg', name: 'Sao lấp lánh', unlockLevel: 2 },
  { id: 'bg_rainbow', slot: 'bg', name: 'Cầu vồng', unlockLevel: 3 },
  { id: 'bg_confetti', slot: 'bg', name: 'Pháo giấy', unlockLevel: 4 },
  { id: 'bg_galaxy', slot: 'bg', name: 'Dải ngân hà', unlockLevel: 5 },
];

const BY_ID = new Map(WARDROBE_ITEMS.map((i) => [i.id, i]));

export function wardrobeItem(id: string | undefined | null): WardrobeItem | undefined {
  return id ? BY_ID.get(id) : undefined;
}

/** Giữ lại các món hợp lệ, đúng ô và đã mở khóa ở cấp hiện tại. */
export function sanitizeOutfit(raw: unknown, level: number): CompanionOutfit {
  const out: CompanionOutfit = {};
  if (!raw || typeof raw !== 'object') return out;
  for (const { slot } of WARDROBE_SLOTS) {
    const id = (raw as Record<string, unknown>)[slot];
    const item = typeof id === 'string' ? BY_ID.get(id) : undefined;
    if (item && item.slot === slot && item.unlockLevel <= level) out[slot] = item.id;
  }
  return out;
}

/** Bảng màu lông thay thế (đầu, thân, bụng, viền). */
export interface Palette {
  head: string;
  body: string;
  belly: string;
  line: string;
}

export const COLOR_PALETTES: Record<string, Palette> = {
  color_pink: { head: '#fbcfe8', body: '#f9a8d4', belly: '#fdf2f8', line: '#9d174d' },
  color_mint: { head: '#a7f3d0', body: '#6ee7b7', belly: '#ecfdf5', line: '#047857' },
  color_lavender: { head: '#ddd6fe', body: '#c4b5fd', belly: '#f5f3ff', line: '#5b21b6' },
  color_peach: { head: '#fed7aa', body: '#fdba74', belly: '#fff7ed', line: '#9a3412' },
  color_sky: { head: '#bae6fd', body: '#7dd3fc', belly: '#f0f9ff', line: '#075985' },
  color_lemon: { head: '#fef08a', body: '#fde047', belly: '#fefce8', line: '#854d0e' },
  color_galaxy: { head: '#a78bfa', body: '#7c3aed', belly: '#ddd6fe', line: '#3b0764' },
  color_rainbow: { head: 'url(#RAINBOW)', body: 'url(#RAINBOW)', belly: '#ffffff', line: '#7c3aed' },
};
