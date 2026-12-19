import { Download, FileSpreadsheet } from 'lucide-react';
import { useState, type ChangeEvent } from 'react';
import { Badge } from '@/components/ui/Badge';
import { Button } from '@/components/ui/Button';
import { Modal } from '@/components/ui/Modal';
import { useToast } from '@/components/ui/useToast';
import { getErrorMessage } from '@/lib/utils';
import { useImportBankQuestions } from '../hooks/useQuestionBank';
import type { ImportRowResult } from '../services/questionBankService';
import { parseQuestionFile, type ParsedImportRow } from '../services/questionImport';

interface QuestionImportModalProps {
  open: boolean;
  onClose: () => void;
}

export function QuestionImportModal({ open, onClose }: QuestionImportModalProps) {
  const { toast } = useToast();
  const importMutation = useImportBankQuestions();
  const [fileName, setFileName] = useState('');
  const [rows, setRows] = useState<ParsedImportRow[]>([]);
  const [fileError, setFileError] = useState<string | null>(null);
  const [results, setResults] = useState<ImportRowResult[] | null>(null);

  const validRows = rows.filter((r) => r.payload);
  const invalidRows = rows.filter((r) => !r.payload);

  const handleClose = () => {
    setFileName('');
    setRows([]);
    setFileError(null);
    setResults(null);
    onClose();
  };

  const handleFile = async (e: ChangeEvent<HTMLInputElement>) => {
    const file = e.target.files?.[0];
    e.target.value = '';
    setRows([]);
    setResults(null);
    setFileError(null);
    if (!file) return;
    setFileName(file.name);
    try {
      setRows(await parseQuestionFile(file));
    } catch (err) {
      setFileError(getErrorMessage(err));
    }
  };

  const handleImport = async () => {
    const payloads = validRows.flatMap((r) => (r.payload ? [r.payload] : []));
    if (payloads.length === 0) return;
    try {
      const res = await importMutation.mutateAsync(payloads);
      setResults(res);
      const ok = res.filter((r) => r.ok).length;
      toast({
        variant: ok > 0 ? 'success' : 'error',
        title: `Đã nhập ${ok}/${payloads.length} câu hỏi`,
      });
    } catch (err) {
      toast({ variant: 'error', title: 'Nhập câu hỏi thất bại', description: getErrorMessage(err) });
    }
  };

  const failedResults = (results ?? []).filter((r) => !r.ok);

  return (
    <Modal
      open={open}
      onClose={handleClose}
      title="Nhập câu hỏi hàng loạt từ Excel/CSV"
      description="Tải tệp mẫu, điền câu hỏi rồi chọn tệp .xlsx hoặc .csv (UTF-8). Tối đa 500 câu mỗi lần."
      maxWidthClass="max-w-4xl"
    >
      <div className="space-y-4">
        <div className="rounded-xl border border-indigo-100 bg-indigo-50/60 p-3 text-xs text-slate-700">
          <p className="font-semibold text-slate-900">Quy ước các cột trong tệp mẫu</p>
          <ul className="mt-1 list-disc space-y-0.5 pl-5">
            <li>
              <b>ma_chu_de</b>: mã chủ đề, ví dụ 10-F, 11-F, 12-F-ICT. <b>slug_bai_hoc</b> (không
              bắt buộc): slug bài học liên quan để gợi ý lý thuyết.
            </li>
            <li>
              <b>loai_cau</b>: TN (trắc nghiệm 4 lựa chọn) hoặc DS (Đúng/Sai 4 ý).{' '}
              <b>muc_do</b>: Biết, Hiểu hoặc Vận dụng.
            </li>
            <li>
              <b>phuong_an_1..4</b>: 4 phương án A–D hoặc 4 ý a–d. <b>dap_an</b>: một chữ A/B/C/D,
              hoặc 4 giá trị Đ/S như <code>Đ,S,Đ,S</code>.
            </li>
            <li>
              <b>noi_dung</b>, <b>giai_thich</b>: hỗ trợ Markdown. Muốn xuống dòng trong ô Excel
              dùng Alt+Enter; đoạn mã đặt giữa <code>```python</code> và <code>```</code>.
            </li>
          </ul>
        </div>

        <div className="flex flex-wrap items-center gap-2">
          <a
            href="/templates/mau-nhap-cau-hoi.csv"
            download
            className="inline-flex items-center gap-1.5 rounded-xl border border-slate-300 bg-white px-3 py-2 text-sm font-semibold text-slate-700 hover:bg-slate-50"
          >
            <Download className="h-4 w-4" />
            Tải tệp mẫu (.csv)
          </a>
          <label className="inline-flex cursor-pointer items-center gap-1.5 rounded-xl bg-indigo-600 px-3 py-2 text-sm font-semibold text-white hover:bg-indigo-700">
            <FileSpreadsheet className="h-4 w-4" />
            Chọn tệp câu hỏi
            <input
              type="file"
              accept=".csv,.xlsx"
              className="hidden"
              onChange={(e) => void handleFile(e)}
            />
          </label>
          {fileName && <span className="text-xs text-slate-500">{fileName}</span>}
        </div>

        {fileError && (
          <p className="rounded-xl bg-rose-50 p-3 text-sm text-rose-700">{fileError}</p>
        )}

        {rows.length > 0 && !results && (
          <div className="space-y-2">
            <div className="flex flex-wrap items-center gap-2">
              <Badge tone="green">{validRows.length} dòng hợp lệ</Badge>
              {invalidRows.length > 0 && <Badge tone="rose">{invalidRows.length} dòng lỗi</Badge>}
            </div>
            <div className="max-h-72 overflow-auto rounded-xl border border-slate-200">
              <table className="w-full text-left text-xs">
                <thead className="sticky top-0 bg-slate-100 text-slate-600">
                  <tr>
                    <th className="px-2 py-1.5">Dòng</th>
                    <th className="px-2 py-1.5">Chủ đề</th>
                    <th className="px-2 py-1.5">Loại</th>
                    <th className="px-2 py-1.5">Nội dung</th>
                    <th className="px-2 py-1.5">Kiểm tra</th>
                  </tr>
                </thead>
                <tbody>
                  {rows.map((r) => (
                    <tr key={r.row} className="border-t border-slate-100 align-top">
                      <td className="px-2 py-1.5 font-semibold">{r.row}</td>
                      <td className="px-2 py-1.5">{r.payload?.topic_code ?? '—'}</td>
                      <td className="px-2 py-1.5">
                        {r.payload ? (r.payload.question_type === 'mcq' ? 'TN' : 'DS') : '—'}
                      </td>
                      <td className="px-2 py-1.5 text-slate-700">{r.preview}</td>
                      <td className="px-2 py-1.5">
                        {r.payload ? (
                          <span className="font-semibold text-emerald-700">Hợp lệ</span>
                        ) : (
                          <span className="text-rose-700">{r.errors.join('; ')}</span>
                        )}
                      </td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
            <p className="text-[11px] text-slate-500">
              Máy chủ kiểm tra lại mã chủ đề, bài học, đáp án và câu trùng nội dung; dòng lỗi được bỏ
              qua, các dòng khác vẫn được nhập.
            </p>
          </div>
        )}

        {results && (
          <div className="space-y-2">
            <div className="flex flex-wrap gap-2">
              <Badge tone="green">Đã nhập {results.filter((r) => r.ok).length} câu</Badge>
              {failedResults.length > 0 && (
                <Badge tone="rose">{failedResults.length} câu bị từ chối</Badge>
              )}
              {invalidRows.length > 0 && (
                <Badge tone="slate">{invalidRows.length} dòng lỗi không gửi lên</Badge>
              )}
            </div>
            {failedResults.length > 0 && (
              <ul className="max-h-48 space-y-1 overflow-auto rounded-xl bg-rose-50 p-3 text-xs text-rose-800">
                {failedResults.map((r) => (
                  <li key={r.row}>
                    Dòng {r.row}: {r.message}
                  </li>
                ))}
              </ul>
            )}
          </div>
        )}

        <div className="flex justify-end gap-2 border-t border-slate-100 pt-3">
          <Button variant="outline" onClick={handleClose}>
            {results ? 'Đóng' : 'Hủy'}
          </Button>
          {!results && (
            <Button
              disabled={validRows.length === 0}
              isLoading={importMutation.isPending}
              onClick={() => void handleImport()}
            >
              Nhập {validRows.length} câu hợp lệ
            </Button>
          )}
        </div>
      </div>
    </Modal>
  );
}
