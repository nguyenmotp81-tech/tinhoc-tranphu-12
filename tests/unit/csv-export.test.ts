import { describe, expect, test } from 'vitest';
import { escapeCsvCell } from '@/lib/utils';

describe('Xuất CSV an toàn', () => {
  test('ô chữ bắt đầu bằng ký tự công thức được thêm dấu nháy đơn', () => {
    expect(escapeCsvCell('=HYPERLINK("http://x","bấm")')).toBe(`"'=HYPERLINK(""http://x"",""bấm"")"`);
    expect(escapeCsvCell('+1+1')).toBe("'+1+1");
    expect(escapeCsvCell('-2+3')).toBe("'-2+3");
    expect(escapeCsvCell('@SUM(A1)')).toBe("'@SUM(A1)");
    expect(escapeCsvCell('\t=1')).toBe("'\t=1");
  });

  test('số âm và chữ thường giữ nguyên', () => {
    expect(escapeCsvCell(-1.5)).toBe('-1.5');
    expect(escapeCsvCell(7.25)).toBe('7.25');
    expect(escapeCsvCell('Nguyễn Văn A')).toBe('Nguyễn Văn A');
    expect(escapeCsvCell('12A1')).toBe('12A1');
    expect(escapeCsvCell(null)).toBe('');
    expect(escapeCsvCell(true)).toBe('true');
  });

  test('dấu phẩy, ngoặc kép, xuống dòng được bọc đúng', () => {
    expect(escapeCsvCell('a,b')).toBe('"a,b"');
    expect(escapeCsvCell('nói "chào"')).toBe('"nói ""chào"""');
    expect(escapeCsvCell('dòng 1\r\ndòng 2')).toBe('"dòng 1\r\ndòng 2"');
  });
});
