import Papa from 'papaparse';
import readXlsxFile from 'read-excel-file';
import { z } from 'zod';
import type { McqOption, QuestionAnswer, TrueFalseOption } from '@/types/domain';
import type { ImportRowPayload } from './questionBankService';

/** Cột của tệp mẫu /templates/mau-nhap-cau-hoi.csv */
export const IMPORT_COLUMNS = [
  'ma_chu_de',
  'slug_bai_hoc',
  'loai_cau',
  'muc_do',
  'noi_dung',
  'phuong_an_1',
  'phuong_an_2',
  'phuong_an_3',
  'phuong_an_4',
  'dap_an',
  'giai_thich',
] as const;

type ImportColumn = (typeof IMPORT_COLUMNS)[number];
export type RawRow = Record<ImportColumn, string>;

export interface ParsedImportRow {
  row: number;
  payload: ImportRowPayload | null;
  errors: string[];
  preview: string;
}

export const MAX_IMPORT_ROWS = 500;

export function normalizeToken(value: string): string {
  return value
    .normalize('NFD')
    .replace(/[\u0300-\u036f]/g, '')
    .replace(/đ/g, 'd')
    .replace(/Đ/g, 'D')
    .trim()
    .toLowerCase()
    .replace(/[\s-]+/g, '_');
}

function parseQuestionType(value: string): ImportRowPayload['question_type'] | null {
  const v = normalizeToken(value);
  if (['mcq', 'tn', 'trac_nghiem', 'trac_nghiem_4_lua_chon', 'phan_1'].includes(v)) return 'mcq';
  if (['ds', 'dung_sai', 'true_false', 'true_false_group', 'phan_2'].includes(v))
    return 'true_false_group';
  return null;
}

function parseLevel(value: string): ImportRowPayload['cognitive_level'] | null {
  const v = normalizeToken(value);
  if (['biet', 'nb', 'nhan_biet'].includes(v)) return 'biet';
  if (['hieu', 'th', 'thong_hieu'].includes(v)) return 'hieu';
  if (['van_dung', 'vd', 'vandung'].includes(v)) return 'van_dung';
  return null;
}

/** Đáp án Đúng/Sai: "Đ,S,Đ,S" · "DSDS" · "true,false,true,false" · "1 0 1 0". */
function parseTrueFalseAnswer(value: string): QuestionAnswer | null {
  const raw = normalizeToken(value).replace(/_/g, ',');
  const parts = raw.includes(',')
    ? raw.split(',').filter(Boolean)
    : raw.split('').filter((c) => c.trim() !== '');
  if (parts.length !== 4) return null;
  const result: boolean[] = [];
  for (const p of parts) {
    if (['d', 't', 'true', '1', 'dung'].includes(p)) result.push(true);
    else if (['s', 'f', 'false', '0', 'sai'].includes(p)) result.push(false);
    else return null;
  }
  return { a: result[0], b: result[1], c: result[2], d: result[3] };
}

const rowSchema = z.object({
  ma_chu_de: z.string().trim().min(1, 'Thiếu mã chủ đề'),
  slug_bai_hoc: z.string().trim(),
  loai_cau: z.string().trim().min(1, 'Thiếu loại câu'),
  muc_do: z.string().trim().min(1, 'Thiếu mức độ'),
  noi_dung: z.string().trim().min(5, 'Nội dung câu hỏi quá ngắn'),
  phuong_an_1: z.string().trim().min(1, 'Thiếu phương án/ý 1'),
  phuong_an_2: z.string().trim().min(1, 'Thiếu phương án/ý 2'),
  phuong_an_3: z.string().trim().min(1, 'Thiếu phương án/ý 3'),
  phuong_an_4: z.string().trim().min(1, 'Thiếu phương án/ý 4'),
  dap_an: z.string().trim().min(1, 'Thiếu đáp án'),
  giai_thich: z.string().trim(),
});

function stripOptionPrefix(text: string): string {
  // Bỏ tiền tố "A." / "a)" nếu giáo viên gõ kèm
  return text.replace(/^\s*[A-Da-d]\s*[.)]\s+/, '').trim();
}

export function validateRawRow(raw: RawRow, rowNumber: number): ParsedImportRow {
  const errors: string[] = [];
  const parsed = rowSchema.safeParse(raw);
  const preview = (raw.noi_dung ?? '').replace(/\s+/g, ' ').slice(0, 90);

  if (!parsed.success) {
    return {
      row: rowNumber,
      payload: null,
      errors: parsed.error.issues.map((i) => i.message),
      preview,
    };
  }

  const r = parsed.data;
  const questionType = parseQuestionType(r.loai_cau);
  if (!questionType) errors.push(`Loại câu "${r.loai_cau}" không hợp lệ (dùng TN hoặc DS)`);
  const level = parseLevel(r.muc_do);
  if (!level) errors.push(`Mức độ "${r.muc_do}" không hợp lệ (Biết/Hiểu/Vận dụng)`);

  const texts = [r.phuong_an_1, r.phuong_an_2, r.phuong_an_3, r.phuong_an_4].map(stripOptionPrefix);

  let answer: QuestionAnswer | null = null;
  if (questionType === 'mcq') {
    const a = r.dap_an.trim().toUpperCase();
    if (['A', 'B', 'C', 'D'].includes(a)) answer = { answer: a as McqOption['key'] };
    else errors.push('Đáp án trắc nghiệm phải là A, B, C hoặc D');
  } else if (questionType === 'true_false_group') {
    answer = parseTrueFalseAnswer(r.dap_an);
    if (!answer) errors.push('Đáp án Đúng/Sai cần 4 giá trị, ví dụ: Đ,S,Đ,S');
  }

  if (errors.length > 0 || !questionType || !level || !answer) {
    return { row: rowNumber, payload: null, errors, preview };
  }

  const options =
    questionType === 'mcq'
      ? (['A', 'B', 'C', 'D'] as const).map<McqOption>((key, i) => ({ key, text: texts[i] }))
      : (['a', 'b', 'c', 'd'] as const).map<TrueFalseOption>((key, i) => ({ key, text: texts[i] }));

  return {
    row: rowNumber,
    errors: [],
    preview,
    payload: {
      row: rowNumber,
      topic_code: r.ma_chu_de.toUpperCase(),
      lesson_slug: r.slug_bai_hoc || null,
      question_type: questionType,
      cognitive_level: level,
      content_md: r.noi_dung,
      options,
      correct_answer: answer,
      explanation_md: r.giai_thich,
    },
  };
}

/**
 * Đọc tệp .csv (UTF-8) hoặc .xlsx thành các dòng {tên cột chuẩn hóa: giá trị}.
 * `required` là các cột bắt buộc phải có trong dòng tiêu đề.
 */
export async function readSheetRows(
  file: File,
  required: readonly string[],
  maxRows: number,
): Promise<Record<string, string>[]> {
  const name = file.name.toLowerCase();
  let headers: string[] = [];
  let rows: Record<string, string>[] = [];
  const clean = (v: unknown) =>
    v === null || v === undefined ? '' : String(v).replace(/\r\n/g, '\n');

  if (name.endsWith('.csv')) {
    const text = (await file.text()).replace(/^\uFEFF/, '');
    const parsed = Papa.parse<Record<string, string>>(text, {
      header: true,
      skipEmptyLines: 'greedy',
      transformHeader: (h) => normalizeToken(h),
    });
    headers = parsed.meta.fields ?? [];
    rows = parsed.data.map((row) => {
      const out: Record<string, string> = {};
      for (const h of headers) out[h] = clean(row[h]);
      return out;
    });
  } else if (name.endsWith('.xlsx')) {
    const sheet = await readXlsxFile(file);
    if (sheet.length < 2) throw new Error('Tệp Excel cần dòng tiêu đề và ít nhất 1 dòng dữ liệu.');
    headers = sheet[0].map((cell) => normalizeToken(String(cell ?? '')));
    rows = sheet
      .slice(1)
      .filter((r) => r.some((cell) => String(cell ?? '').trim() !== ''))
      .map((r) => {
        const out: Record<string, string> = {};
        headers.forEach((h, i) => {
          out[h] = clean(r[i]);
        });
        return out;
      });
  } else {
    throw new Error('Chỉ hỗ trợ tệp .csv hoặc .xlsx.');
  }

  const missing = required.filter((c) => !headers.includes(c));
  if (missing.length > 0) throw new Error(`Tệp thiếu cột: ${missing.join(', ')}`);
  if (rows.length === 0) throw new Error('Tệp không có dòng dữ liệu nào.');
  if (rows.length > maxRows)
    throw new Error(`Mỗi lần chỉ nhập tối đa ${maxRows} câu. Hãy chia nhỏ tệp.`);
  return rows;
}

export function toRawRow(row: Record<string, string>): RawRow {
  const out = {} as RawRow;
  for (const col of IMPORT_COLUMNS) out[col] = row[col] ?? '';
  return out;
}

/** Đọc tệp .csv (UTF-8) hoặc .xlsx theo mẫu, trả về các dòng đã kiểm tra. */
export async function parseQuestionFile(file: File): Promise<ParsedImportRow[]> {
  const required = IMPORT_COLUMNS.filter((c) => c !== 'slug_bai_hoc' && c !== 'giai_thich');
  const rows = await readSheetRows(file, required, MAX_IMPORT_ROWS);
  // Dòng 1 là tiêu đề nên dữ liệu bắt đầu từ dòng 2 (giống số dòng trong Excel)
  return rows.map((row, i) => validateRawRow(toRawRow(row), i + 2));
}
