import { describe, expect, test } from 'vitest';
import { buildSpreadsheetXml } from '@/features/teacher/services/teacherExport';

describe('buildSpreadsheetXml (Xuất báo cáo Excel an toàn)', () => {
  test('tạo đủ trang tính, giữ tiếng Việt UTF-8 và thoát ký tự XML', () => {
    const xml = buildSpreadsheetXml([
      {
        name: 'Tien do hoc sinh',
        headers: ['Họ & tên', 'Tổng XP'],
        rows: [['Nguyễn Văn An', 420]],
      },
      {
        name: 'Ket qua theo chu de',
        headers: ['Mã', 'Tên'],
        rows: [['12-F', 'HTML <tag> & CSS']],
      },
    ]);

    expect(xml).toContain('ss:Name="Tien do hoc sinh"');
    expect(xml).toContain('ss:Name="Ket qua theo chu de"');
    expect(xml).toContain('Nguyễn Văn An');
    expect(xml).toContain('<Data ss:Type="Number">420</Data>');
    expect(xml).toContain('HTML &lt;tag&gt; &amp; CSS');
  });

  test('chống chèn công thức Excel (= + - @)', () => {
    const xml = buildSpreadsheetXml([
      {
        name: 'Test',
        headers: ['Họ tên'],
        rows: [['=CMD()'], ['+1+1'], ['@SUM(A1:A2)'], ['-2+3']],
      },
    ]);

    expect(xml).toContain('&apos;=CMD()');
    expect(xml).toContain('&apos;+1+1');
    expect(xml).toContain('&apos;@SUM(A1:A2)');
    expect(xml).toContain('&apos;-2+3');
  });
});
