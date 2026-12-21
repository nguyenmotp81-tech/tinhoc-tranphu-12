import { STUDY_TRACK_SHORT, TOPIC_TRACK_LABELS } from '@/lib/constants';
import { exportToCsv } from '@/lib/utils';
import type {
  ProvisionAccountsResponse,
  StudentProgressRow,
  StudentTopicStatRow,
} from '@/types/domain';

type SheetCell = string | number | boolean | null | undefined;

export interface ExcelSheet {
  name: string;
  headers: string[];
  rows: SheetCell[][];
}

function escapeXml(value: string): string {
  return value
    .replace(/&/g, '&amp;')
    .replace(/</g, '&lt;')
    .replace(/>/g, '&gt;')
    .replace(/"/g, '&quot;')
    .replace(/'/g, '&apos;');
}

function sanitizeExcelText(val: string): string {
  // Chống chèn công thức Excel (= + - @ tab CR)
  return /^[=+\-@\t\r]/.test(val) ? `'${val}` : val;
}

/**
 * Tạo nội dung SpreadsheetML 2003 (.xls) hỗ trợ nhiều trang tính và UTF-8 tiếng Việt
 * để mở trực tiếp trên Microsoft Excel / LibreOffice Calc mà không cần phụ thuộc nặng.
 */
export function buildSpreadsheetXml(sheets: ExcelSheet[]): string {
  const xmlSheets = sheets
    .map((sheet) => {
      const safeName = escapeXml(sheet.name.slice(0, 31));
      const headerRow = `<Row>${sheet.headers
        .map(
          (h) =>
            `<Cell ss:StyleID="Header"><Data ss:Type="String">${escapeXml(sanitizeExcelText(h))}</Data></Cell>`,
        )
        .join('')}</Row>`;

      const dataRows = sheet.rows
        .map((row) => {
          const cells = row
            .map((cell) => {
              if (cell === null || cell === undefined || cell === '') {
                return '<Cell><Data ss:Type="String"></Data></Cell>';
              }
              if (typeof cell === 'number' && Number.isFinite(cell)) {
                return `<Cell><Data ss:Type="Number">${cell}</Data></Cell>`;
              }
              const text = sanitizeExcelText(String(cell));
              return `<Cell><Data ss:Type="String">${escapeXml(text)}</Data></Cell>`;
            })
            .join('');
          return `<Row>${cells}</Row>`;
        })
        .join('');

      return `<Worksheet ss:Name="${safeName}"><Table>${headerRow}${dataRows}</Table></Worksheet>`;
    })
    .join('');

  return (
    '<?xml version="1.0" encoding="UTF-8"?>' +
    '<?mso-application progid="Excel.Sheet"?>' +
    '<Workbook xmlns="urn:schemas-microsoft-com:office:spreadsheet" ' +
    'xmlns:ss="urn:schemas-microsoft-com:office:spreadsheet">' +
    '<Styles>' +
    '<Style ss:ID="Header"><Font ss:Bold="1" ss:Color="#FFFFFF"/>' +
    '<Interior ss:Color="#1E3A8A" ss:Pattern="Solid"/></Style>' +
    '</Styles>' +
    xmlSheets +
    '</Workbook>'
  );
}

function studentRows(rows: StudentProgressRow[], totalPublishedLessons: number): SheetCell[][] {
  return rows.map((r) => {
    const progressPct =
      totalPublishedLessons > 0
        ? Math.min(100, Math.round((r.lessons_completed / totalPublishedLessons) * 100))
        : 0;
    return [
      r.username,
      r.full_name,
      r.class_name ?? 'Chưa khai báo',
      STUDY_TRACK_SHORT[r.track],
      r.level,
      r.xp,
      r.streak_days,
      r.lessons_completed,
      `${progressPct}%`,
      r.practice_answered,
      r.practice_accuracy !== null ? `${r.practice_accuracy}%` : '',
      r.exams_submitted,
      r.avg_exam_score ?? '',
      `${r.assignments_completed}/${r.assignments_total}`,
      r.must_change_password ? 'Chưa đổi MK đầu' : 'Đã đổi',
      r.is_active ? 'Đang hoạt động' : 'Đã khóa',
    ];
  });
}

const STUDENT_HEADERS = [
  'Tên đăng nhập',
  'Họ và tên',
  'Lớp',
  'Định hướng',
  'Cấp độ',
  'Tổng XP',
  'Chuỗi ngày',
  'Bài lý thuyết đã học',
  'Tiến độ lý thuyết',
  'Số câu luyện tập',
  'Tỷ lệ đúng luyện tập',
  'Số đề đã thi',
  'Điểm TB (lượt đầu)',
  'Nhiệm vụ hoàn thành',
  'Mật khẩu đầu',
  'Trạng thái tài khoản',
];

export function exportStudentsReportCsv(
  classFilter: string,
  rows: StudentProgressRow[],
  totalPublishedLessons: number,
): void {
  const suffix = classFilter && classFilter !== '__UNSET__' ? `-${classFilter}` : '-toan-khoi';
  exportToCsv(
    `bao-cao-hoc-tap${suffix}.csv`,
    STUDENT_HEADERS,
    studentRows(rows, totalPublishedLessons),
  );
}

export function exportStudentsReportExcel(
  classFilter: string,
  rows: StudentProgressRow[],
  totalPublishedLessons: number,
  topicStats: StudentTopicStatRow[] = [],
): void {
  const suffix = classFilter && classFilter !== '__UNSET__' ? `-${classFilter}` : '-toan-khoi';
  const sheets: ExcelSheet[] = [
    {
      name: 'Tien do hoc sinh',
      headers: STUDENT_HEADERS,
      rows: studentRows(rows, totalPublishedLessons),
    },
  ];

  if (topicStats.length > 0) {
    sheets.push({
      name: 'Ket qua theo chu de',
      headers: [
        'Mã chủ đề',
        'Tên chủ đề',
        'Định hướng',
        'Tỷ lệ hoàn thành lý thuyết (%)',
        'Lượt luyện tập',
        'Tỷ lệ đúng luyện tập (%)',
        'Lượt trả lời trong đề thi',
        'Tỷ lệ đúng đề thi (%)',
      ],
      rows: topicStats.map((t) => [
        t.code,
        t.title,
        TOPIC_TRACK_LABELS[t.track],
        t.lesson_completion_rate ?? '',
        t.practice_attempts,
        t.practice_accuracy ?? '',
        t.exam_answers,
        t.exam_accuracy ?? '',
      ]),
    });
  }

  const xml = buildSpreadsheetXml(sheets);
  const blob = new Blob([xml], { type: 'application/vnd.ms-excel;charset=utf-8;' });
  const url = URL.createObjectURL(blob);
  const link = document.createElement('a');
  link.href = url;
  link.setAttribute('download', `bao-cao-hoc-tap${suffix}.xls`);
  document.body.appendChild(link);
  link.click();
  document.body.removeChild(link);
  URL.revokeObjectURL(url);
}

type ProvisionResultItem = ProvisionAccountsResponse['results'][number];

const PROVISION_STATUS_LABELS: Record<ProvisionResultItem['status'], string> = {
  created: 'Tạo thành công',
  duplicate: 'Trùng tên đăng nhập',
  invalid: 'Dữ liệu không hợp lệ',
  error: 'Lỗi hệ thống',
};

/**
 * Xuất kết quả cấp tài khoản ra tệp Excel (.xls). Không bao giờ ghi mật khẩu vào tệp.
 */
export function exportProvisionResultsExcel(
  role: 'student' | 'teacher',
  results: ProvisionResultItem[],
): void {
  const xml = buildSpreadsheetXml([
    {
      name: 'Ket qua cap tai khoan',
      headers: ['STT', 'Tên đăng nhập', 'Họ và tên', 'Trạng thái', 'Ghi chú'],
      rows: results.map((r) => [
        r.row,
        r.username,
        r.full_name,
        PROVISION_STATUS_LABELS[r.status] ?? r.status,
        r.message,
      ]),
    },
  ]);

  const blob = new Blob([xml], { type: 'application/vnd.ms-excel;charset=utf-8;' });
  const url = URL.createObjectURL(blob);
  const link = document.createElement('a');
  link.href = url;
  link.setAttribute('download', `ket-qua-cap-tai-khoan-${role}.xls`);
  document.body.appendChild(link);
  link.click();
  document.body.removeChild(link);
  URL.revokeObjectURL(url);
}
