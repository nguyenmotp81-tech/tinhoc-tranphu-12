export interface TocItem {
  id: string;
  text: string;
  level: 2 | 3;
}

export function slugifyVietnamese(input: string): string {
  return input
    .normalize('NFD')
    .replace(/[\u0300-\u036f]/g, '')
    .replace(/đ/g, 'd')
    .replace(/Đ/g, 'd')
    .toLowerCase()
    .replace(/[^a-z0-9\s-]/g, '')
    .trim()
    .replace(/\s+/g, '-')
    .replace(/-+/g, '-');
}

/** Tạo id tiêu đề không trùng trong một bài: "muc", "muc-1", "muc-2"... */
export function createHeadingIdAssigner(): (text: string) => string {
  const counts = new Map<string, number>();
  return (text: string) => {
    const baseId = slugifyVietnamese(text) || 'muc';
    const seen = counts.get(baseId) ?? 0;
    counts.set(baseId, seen + 1);
    return seen === 0 ? baseId : `${baseId}-${seen}`;
  };
}

export function extractMarkdownToc(markdown: string): TocItem[] {
  const lines = markdown.split(/\r?\n/);
  const items: TocItem[] = [];
  const nextId = createHeadingIdAssigner();
  let inCodeBlock = false;

  for (const rawLine of lines) {
    const line = rawLine.trim();
    if (line.startsWith('```')) {
      inCodeBlock = !inCodeBlock;
      continue;
    }
    if (inCodeBlock) continue;

    const match = /^(#{2,3})\s+(.+)$/.exec(line);
    if (!match) continue;

    const level = match[1].length as 2 | 3;
    const text = match[2]
      .replace(/[*_`~]/g, '')
      .replace(/\[([^\]]+)\]\([^)]+\)/g, '$1')
      .trim();

    if (!text) continue;

    items.push({ id: nextId(text), text, level });
  }

  return items;
}

export function formatStudyDuration(seconds: number): string {
  if (seconds < 60) return `${seconds} giây`;
  const mins = Math.floor(seconds / 60);
  const secs = seconds % 60;
  if (mins < 60) return secs > 0 ? `${mins} phút ${secs} giây` : `${mins} phút`;
  const hours = Math.floor(mins / 60);
  const remMins = mins % 60;
  return remMins > 0 ? `${hours} giờ ${remMins} phút` : `${hours} giờ`;
}

export const LESSON_STRUCTURE_TEMPLATE = `## 1. Mục tiêu bài học
- Nêu rõ yêu cầu cần đạt theo Chương trình GDPT 2018 môn Tin học lớp 12.
- Biết vận dụng kiến thức để giải quyết câu hỏi trắc nghiệm nhiều lựa chọn và Đúng/Sai.

## 2. Kiến thức trọng tâm
> Ghi tóm tắt các ý cốt lõi học sinh cần nắm chắc sau bài học.

## 3. Nội dung lý thuyết chi tiết
### 3.1. Nội dung phần thứ nhất
Trình bày giải thích rõ ràng, mạch lạc theo từng ý.

### 3.2. Nội dung phần thứ hai
Phân tích cơ chế hoạt động, so sánh bảng biểu nếu cần:

| Tiêu chí | Khái niệm A | Khái niệm B |
| :--- | :--- | :--- |
| Đặc điểm | ... | ... |
| Ứng dụng | ... | ... |

## 4. Khái niệm và thuật ngữ cần nhớ
- **Thuật ngữ 1:** Định nghĩa ngắn gọn, chính xác theo SGK.
- **Thuật ngữ 2:** Định nghĩa ngắn gọn, chính xác theo SGK.

## 5. Ví dụ minh họa (kèm mã nguồn & giải thích)
\`\`\`html
<!-- Thay bằng ví dụ HTML / CSS / Python / SQL phù hợp bài học -->
<p>Ví dụ minh họa trực quan</p>
\`\`\`
**Giải thích chi tiết:** Phân tích từng dòng lệnh và kết quả hiển thị.

## 6. Hình ảnh và sơ đồ trực quan
\`\`\`text
[Đầu vào] ---> [Xử lý] ---> [Đầu ra]
\`\`\`
*(Giáo viên có thể chèn thêm ảnh minh họa từ nút "Tải ảnh & chèn vào bài".)*

## 7. Tình huống thực tế
Mô tả 1 tình huống thực tế gắn với đời sống học sinh hoặc doanh nghiệp công nghệ.

## 8. Lỗi học sinh thường gặp
- **Nhầm lẫn 1:** Giải thích vì sao sai và cách sửa đúng.
- **Nhầm lẫn 2:** Giải thích vì sao sai và cách sửa đúng.

## 9. Nội dung cần ghi nhớ
1. Ý chốt 1.
2. Ý chốt 2.
3. Ý chốt 3.

## 10. Hướng dẫn tự kiểm tra
Hoàn thành bộ **Câu hỏi kiểm tra nhanh** ở cuối trang (đạt tối thiểu **80%**) để được ghi nhận hoàn thành bài học và nhận XP.
`;
