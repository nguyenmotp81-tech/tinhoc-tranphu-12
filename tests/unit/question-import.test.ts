// Đọc tệp nhập câu hỏi / nhập đề (CSV) phía giao diện.
import { describe, expect, test } from 'vitest';
import { validateRawRow, type RawRow } from '@/features/teacher/question-bank/services/questionImport';
import { parseExamFile } from '@/features/teacher/exams/services/examImport';

function raw(extra: Partial<RawRow> = {}): RawRow {
  return {
    ma_chu_de: '10-f',
    slug_bai_hoc: '',
    loai_cau: 'TN',
    muc_do: 'Nhận biết',
    noi_dung: 'Nội dung câu hỏi kiểm thử',
    phuong_an_1: 'A. Một',
    phuong_an_2: 'B) Hai',
    phuong_an_3: 'Ba',
    phuong_an_4: 'Bốn',
    dap_an: 'b',
    giai_thich: '',
    ...extra,
  };
}

describe('Dòng câu hỏi ngân hàng', () => {
  test('trắc nghiệm hợp lệ: chuẩn hóa mã chủ đề, bỏ tiền tố "A."/"B)", đáp án viết thường', () => {
    const r = validateRawRow(raw(), 2);
    expect(r.errors).toEqual([]);
    expect(r.payload?.topic_code).toBe('10-F');
    expect(r.payload?.options.map((o) => o.text)).toEqual(['Một', 'Hai', 'Ba', 'Bốn']);
    expect(r.payload?.correct_answer).toEqual({ answer: 'B' });
    expect(r.payload?.cognitive_level).toBe('biet');
  });

  test.each([
    ['Đ,S,Đ,S', { a: true, b: false, c: true, d: false }],
    ['ĐSĐS', { a: true, b: false, c: true, d: false }],
    ['Đúng, Sai, Sai, Đúng', { a: true, b: false, c: false, d: true }],
    ['true,false,true,true', { a: true, b: false, c: true, d: true }],
    ['1 0 0 1', { a: true, b: false, c: false, d: true }],
    ['T F T F', { a: true, b: false, c: true, d: false }],
  ])('đáp án Đúng/Sai "%s"', (dap_an, expected) => {
    const r = validateRawRow(raw({ loai_cau: 'DS', muc_do: 'VD', dap_an }), 3);
    expect(r.errors).toEqual([]);
    expect(r.payload?.correct_answer).toEqual(expected);
    expect(r.payload?.options.map((o) => o.key)).toEqual(['a', 'b', 'c', 'd']);
  });

  test.each([
    [{ dap_an: 'E' }, /A, B, C hoặc D/],
    [{ loai_cau: 'DS', dap_an: 'Đ,S,Đ' }, /4 giá trị/],
    [{ loai_cau: 'tự luận' }, /Loại câu/],
    [{ muc_do: 'khó' }, /Mức độ/],
    [{ phuong_an_4: '' }, /phương án\/ý 4/],
    [{ noi_dung: 'abc' }, /quá ngắn/],
  ])('báo lỗi dòng sai %j', (extra, msg) => {
    const r = validateRawRow(raw(extra), 4);
    expect(r.payload).toBeNull();
    expect(r.errors.join(' ')).toMatch(msg);
  });

  test('[Lỗi tiềm ẩn] Excel lưu "0110" thành số 110 → mất số 0 đầu, đáp án Đ/S bị từ chối', () => {
    // read-excel-file trả ô số dạng number; String(110) = "110" chỉ còn 3 ký tự
    const r = validateRawRow(raw({ loai_cau: 'DS', dap_an: String(Number('0110')) }), 5);
    expect(r.payload).toBeNull();
  });
});

describe('Tệp nhập đề (CSV)', () => {
  const header =
    'phan_thi,so_thu_tu,diem,ma_chu_de,slug_bai_hoc,loai_cau,muc_do,noi_dung,phuong_an_1,phuong_an_2,phuong_an_3,phuong_an_4,dap_an,giai_thich';

  test('đọc đủ phần thi, điểm có dấu phẩy, suy ra loại câu từ phần thi', async () => {
    const csv = [
      header,
      'P1,1,"0,25",10-F,,,Biết,Câu một trắc nghiệm,A,B,C,D,C,',
      'KHMT,2,,11-F-CS,,,Hiểu,Câu đúng sai nhánh KHMT,a,b,c,d,ĐSSĐ,Lời giải',
      'THUD,2,,11-F-ICT,,,Vận dụng,Câu đúng sai nhánh THƯD,a,b,c,d,"S,S,Đ,Đ",',
      'P9,1,,10-F,,,Biết,Câu sai phần thi,A,B,C,D,A,',
    ].join('\n');
    const rows = await parseExamFile(new File(['\uFEFF' + csv], 'de.csv'));
    expect(rows.map((r) => r.section)).toEqual(['part1_mcq', 'part2_cs', 'part2_ict', null]);
    expect(rows[0].payload?.points).toBe(0.25);
    expect(rows[0].payload?.correct_answer).toEqual({ answer: 'C' });
    expect(rows[1].payload?.correct_answer).toEqual({ a: true, b: false, c: false, d: true });
    expect(rows[1].payload?.points).toBeNull();
    expect(rows[3].errors.join(' ')).toMatch(/Phần thi/);
  });

  test('thiếu cột bắt buộc báo lỗi rõ ràng', async () => {
    const csv = 'phan_thi,noi_dung\nP1,abc';
    await expect(parseExamFile(new File([csv], 'de.csv'))).rejects.toThrow(/thiếu cột/i);
  });

  test('quá 60 câu bị từ chối', async () => {
    const line = 'P1,1,,10-F,,,Biết,Câu trắc nghiệm,A,B,C,D,A,';
    const csv = [header, ...Array.from({ length: 61 }, () => line)].join('\n');
    await expect(parseExamFile(new File([csv], 'de.csv'))).rejects.toThrow(/tối đa 60/);
  });
});
