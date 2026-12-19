import type { CompanionKind } from './services/gamificationService';

export const COMPANIONS: Record<CompanionKind, { name: string; species: string; blurb: string }> = {
  bit: { name: 'Bít', species: 'Rô-bốt', blurb: 'Rô-bốt tí hon mê thuật toán.' },
  byte: { name: 'Byte', species: 'Cú mèo', blurb: 'Cú mèo thông thái, thức khuya ôn bài.' },
  pixel: { name: 'Pixel', species: 'Rồng con', blurb: 'Rồng con phun lửa… bằng mã HTML.' },
  code: { name: 'Code', species: 'Mèo lập trình', blurb: 'Mèo lập trình nhanh nhẹn, giỏi Python.' },
};

/** Tên giai đoạn tiến hoá của nhân vật theo cấp độ (1–6). */
export const COMPANION_STAGES = [
  'Trứng tri thức',
  'Nhóc tò mò',
  'Chiến binh nhỏ',
  'Cao thủ',
  'Bậc thầy',
  'Huyền thoại',
];
