// Tách câu hỏi từ tệp Word theo mẫu (không dùng AI).
import { describe, expect, test } from 'vitest';
import { parseWordExamText } from '@/features/teacher/exams/services/wordExamParse';

const SAMPLE = `PHẦN I. Câu trắc nghiệm nhiều phương án lựa chọn
Câu 1. Thiết bị nào là thiết bị vào?
A. Màn hình
*B. Bàn phím
C. Loa
D. Máy in
Câu 2. Kết quả của 7 // 2 trong Python là?
A. 3.5   B. 3   C. 4   D. 1
PHẦN II. Câu trắc nghiệm đúng sai
Câu 1. Về mạng máy tính:
a) Internet là mạng toàn cầu.
b) Router dùng để soạn thảo văn bản.
c) Wi-Fi là mạng không dây.
d) LAN là mạng diện rộng.
Đáp án: Đ S Đ S
Khoa học máy tính
Câu 2. Đoạn chương trình sau:
for i in range(3):
    print(i)
a) In ra 3 dòng.
b) In ra số 3.
c) Dòng đầu là 0.
d) Có lỗi cú pháp.
ĐÁP ÁN
PHẦN I
2-B
PHẦN II
Khoa học máy tính
Câu 2: Đ S Đ S`;

describe('Tách đề Word theo mẫu', () => {
  const r = parseWordExamText(SAMPLE, '10-F');

  test('đủ 4 câu, đúng phần thi và nhánh', () => {
    expect(r.questions.map((q) => q.section)).toEqual(['part1_mcq', 'part1_mcq', 'part2_common', 'part2_cs']);
  });

  test('đáp án từ dấu *, dòng "Đáp án:" và bảng đáp án cuối đề', () => {
    expect(r.questions[0].mcq_answer).toBe('B');
    expect(r.questions[1].mcq_answer).toBe('B');
    expect(r.questions[2].tf_answers).toEqual([true, false, true, false]);
    expect(r.questions[3].tf_answers).toEqual([true, false, true, false]);
    expect(r.questions.every((q) => q.answer_source === 'document')).toBe(true);
  });

  test('phương án cùng 1 dòng được tách đủ 4', () => {
    expect(r.questions[1].options).toEqual(['3.5', '3', '4', '1']);
  });

  test('đoạn mã được bọc khối ```python', () => {
    expect(r.questions[3].content_md).toContain('```python');
  });

  test('[Hạn chế] bảng đáp án thiếu dòng "PHẦN II" thì đáp án Đúng/Sai không được nhận', () => {
    const text = 'PHẦN II\nCâu 1. Nội dung câu đúng sai\na) Một\nb) Hai\nc) Ba\nd) Bốn\nĐÁP ÁN\nCâu 1: Đ S Đ S';
    const r3 = parseWordExamText(text, '10-F');
    // Hành vi hiện tại: câu bị đánh dấu thiếu đáp án (giáo viên vẫn thấy cảnh báo để sửa tay).
    expect(r3.questions[0].answer_source).toBe('missing');
  });

  test('câu thiếu đáp án được đánh dấu "missing", không tự điền', () => {
    const r2 = parseWordExamText('PHẦN I\nCâu 1. Câu không có đáp án?\nA. Một\nB. Hai\nC. Ba\nD. Bốn', '10-F');
    expect(r2.questions[0].mcq_answer).toBe('');
    expect(r2.questions[0].answer_source).toBe('missing');
  });
});
