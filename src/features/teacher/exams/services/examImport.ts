import {
  IMPORT_COLUMNS,
  normalizeToken,
  readSheetRows,
  toRawRow,
  validateRawRow,
} from '@/features/teacher/question-bank/services/questionImport';
import type { ExamSection } from '@/features/exams/services/examService';
import type { ExamImportRow } from './teacherExamService';

/**
 * Tệp mẫu /templates/mau-tai-de-thi.csv = các cột của mẫu ngân hàng câu hỏi
 * + phan_thi (P1 | P2 | KHMT | THUD), so_thu_tu, diem (tùy chọn).
 * Loại câu suy ra từ phần thi nên cột loai_cau có thể để trống.
 */
export const EXAM_IMPORT_EXTRA_COLUMNS = ['phan_thi', 'so_thu_tu', 'diem'] as const;
export const MAX_EXAM_IMPORT_ROWS = 60;

export interface ParsedExamRow {
  row: number;
  payload: ExamImportRow | null;
  errors: string[];
  preview: string;
  section: ExamSection | null;
}

function parseSection(value: string): ExamSection | null {
  const v = normalizeToken(value);
  if (['p1', 'phan_1', 'phan_i', 'i', '1', 'tn', 'trac_nghiem', 'part1_mcq'].includes(v)) return 'part1_mcq';
  if (['p2', 'phan_2', 'phan_ii', 'ii', '2', 'chung', 'p2_chung', 'phan_chung', 'part2_common'].includes(v))
    return 'part2_common';
  if (['khmt', 'cs', 'p2_khmt', 'khoa_hoc_may_tinh', 'part2_cs'].includes(v)) return 'part2_cs';
  if (['thud', 'ict', 'p2_thud', 'tin_hoc_ung_dung', 'part2_ict'].includes(v)) return 'part2_ict';
  return null;
}

export async function parseExamFile(file: File): Promise<ParsedExamRow[]> {
  const required = [
    'phan_thi',
    'so_thu_tu',
    ...IMPORT_COLUMNS.filter((c) => !['slug_bai_hoc', 'giai_thich', 'loai_cau'].includes(c)),
  ];
  const rows = await readSheetRows(file, required, MAX_EXAM_IMPORT_ROWS);

  return rows.map((row, i) => {
    const rowNumber = i + 2;
    const errors: string[] = [];
    const section = parseSection(row.phan_thi ?? '');
    if (!section) errors.push(`Phần thi "${row.phan_thi ?? ''}" không hợp lệ (P1, P2, KHMT, THUD)`);

    const order = Number.parseInt((row.so_thu_tu ?? '').trim(), 10);
    if (!Number.isInteger(order) || order < 1) errors.push('Số thứ tự câu phải là số nguyên từ 1');

    const pointsRaw = (row.diem ?? '').trim().replace(',', '.');
    const points = pointsRaw === '' ? null : Number(pointsRaw);
    if (points !== null && (!Number.isFinite(points) || points <= 0 || points > 10))
      errors.push('Điểm của câu không hợp lệ');

    const raw = toRawRow(row);
    if (section) raw.loai_cau = section === 'part1_mcq' ? 'TN' : 'DS';
    const base = validateRawRow(raw, rowNumber);
    errors.push(...base.errors);

    if (errors.length > 0 || !base.payload || !section) {
      return { row: rowNumber, payload: null, errors, preview: base.preview, section };
    }
    const p = base.payload;
    return {
      row: rowNumber,
      errors: [],
      preview: base.preview,
      section,
      payload: {
        row: rowNumber,
        section,
        order_index: order,
        points,
        topic_code: p.topic_code,
        lesson_slug: p.lesson_slug,
        cognitive_level: p.cognitive_level,
        content_md: p.content_md,
        options: p.options,
        correct_answer: p.correct_answer,
        explanation_md: p.explanation_md,
      },
    };
  });
}
