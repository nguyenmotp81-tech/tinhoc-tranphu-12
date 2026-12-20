import { useEffect, useState } from 'react';
import { onCheer, type CheerEvent } from '../cheer';
import { CelebrationOverlay, type CelebrationPayload } from './CelebrationOverlay';

function pick(lines: string[]): string {
  return lines[Math.floor(Math.random() * lines.length)];
}

/** Đổi sự kiện hoàn thành thành lời chúc. Không so sánh với bạn khác, không chê điểm thấp. */
function toPayload(e: CheerEvent): CelebrationPayload {
  switch (e.kind) {
    case 'lesson':
      return {
        title: 'Hoàn thành bài lý thuyết!',
        subtitle: typeof e.score === 'number' ? `Kết quả kiểm tra nhanh: ${e.score}%.` : undefined,
        xpEarned: e.xp,
        companionLine: pick(['Xong một bài rồi! Kiến thức mới đã vào túi.', 'Bài này em nắm chắc rồi đó!']),
      };
    case 'practice_group': {
      const ratio = e.total > 0 ? e.correct / e.total : 0;
      return {
        title: `Hoàn thành nhóm luyện tập ${e.groupNo}!`,
        subtitle:
          `Em đúng ${e.correct}/${e.total} câu.` +
          (e.stars !== undefined ? ` ${'★'.repeat(e.stars)}${'☆'.repeat(3 - e.stars)}` : '') +
          (e.xp ? ` +${e.xp} XP` : ''),
        highlight: ratio >= 0.8 ? 'Phong độ quá đỉnh!' : 'Các câu sai sẽ có trong mục Ôn tập câu sai để em luyện lại.',
        companionLine:
          ratio >= 0.8
            ? pick(['Đúng gần hết luôn! Em là cao thủ rồi.', 'Wow, nhóm này em xử gọn quá!'])
            : pick([
                'Làm hết cả nhóm là giỏi lắm rồi! Câu sai là bài học quý.',
                'Mình cùng xem lại câu sai một chút nhé, lần sau sẽ đúng thôi.',
              ]),
      };
    }
    case 'exam': {
      const good = e.score >= 8;
      return {
        title: 'Em đã nộp xong đề thi!',
        subtitle: `Điểm của em: ${e.score.toLocaleString('vi-VN', { maximumFractionDigits: 2 })}/10.`,
        xpEarned: e.xp,
        companionLine: good
          ? pick(['Điểm cao quá! Mình phải nhảy múa ăn mừng thôi.', 'Xuất sắc! Kì thi thật chẳng làm khó được em.'])
          : pick([
              'Làm trọn 50 phút là kiên trì lắm đó! Xem lại câu sai để lần sau cao hơn nhé.',
              'Mỗi đề làm xong là một lần em mạnh hơn. Nghỉ chút rồi mình ôn tiếp!',
            ]),
      };
    }
    case 'mission':
      return {
        title: 'Hoàn thành nhiệm vụ!',
        xpEarned: e.xp,
        companionLine: 'Nhiệm vụ hôm nay xong rồi! Em chăm quá đi.',
      };
  }
}

/** Gắn một lần trong khung học sinh: nhân vật đồng hành hiện ra mỗi khi em hoàn thành nội dung. */
export function CompanionCheer() {
  const [payload, setPayload] = useState<CelebrationPayload | null>(null);

  useEffect(() => onCheer((e) => setPayload(toPayload(e))), []);

  return <CelebrationOverlay data={payload} onClose={() => setPayload(null)} />;
}
