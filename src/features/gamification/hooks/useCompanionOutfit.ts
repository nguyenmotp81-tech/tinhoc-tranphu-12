import { useAuth } from '@/features/auth/hooks/useAuth';
import { sanitizeOutfit, type CompanionOutfit } from '../wardrobe';

/** Bộ đồ đang mặc của chính học sinh, chỉ giữ món đã mở khóa ở cấp hiện tại. */
export function useMyCompanionOutfit(level?: number): CompanionOutfit {
  const { profile } = useAuth();
  return sanitizeOutfit(profile?.companion_outfit, level ?? profile?.level ?? 1);
}
