import { Download, Upload } from 'lucide-react';
import { useState } from 'react';
import { Badge } from '@/components/ui/Badge';
import { Button } from '@/components/ui/Button';
import { Modal } from '@/components/ui/Modal';
import { useToast } from '@/components/ui/useToast';
import { EXAM_SECTION_SHORT } from '@/features/exams/examLabels';
import { getErrorMessage } from '@/lib/utils';
import { useImportExamQuestions } from '../hooks/useTeacherExams';
import { parseExamFile, type ParsedExamRow } from '../services/examImport';

interface ExamImportModalProps {
  open: boolean;
  examId: string;
  onClose: () => void;
}

export function ExamImportModal({ open, examId, onClose }: ExamImportModalProps) {
  const { toast } = useToast();
  const importMutation = useImportExamQuestions();
  const [rows, setRows] = useState<ParsedExamRow[]>([]);
  const [fileName, setFileName] = useState('');
  const [serverResults, setServerResults] = useState<Map<number, string | true>>(new Map());

  const valid = rows.filter((r) => r.payload);
  const invalid = rows.filter((r) => !r.payload);

  const handleFile = async (file: File | undefined) => {
    if (!file) return;
    setServerResults(new Map());
    try {
      setRows(await parseExamFile(file));
      setFileName(file.name);
    } catch (err) {
      setRows([]);
      toast({ variant: 'error', title: 'Không đọc được tệp', description: getErrorMessage(err) });
    }
  };

  const handleImport = async () => {
    try {
      const results = await importMutation.mutateAsync({
        examId,
        rows: valid.map((r) => r.payload!),
      });
      const map = new Map<number, string | true>();
      for (const r of results) map.set(r.row, r.ok ? true : (r.message ?? 'Lỗi'));
      setServerResults(map);
      const ok = results.filter((r) => r.ok).length;
      toast({
        variant: ok === results.length ? 'success' : 'info',
        title: `Đã tải ${ok}/${results.length} câu vào đề`,
      });
      if (ok === results.length) {
        setRows([]);
        onClose();
      }
    } catch (err) {
      toast({ variant: 'error', title: 'Tải đề thất bại', description: getErrorMessage(err) });
    }
  };

  return (
    <Modal open={open} onClose={onClose} title="Tải đề lên từ tệp Excel/CSV" maxWidthClass="max-w-3xl">
      <div className="space-y-3 text-sm">
        <div className="rounded-xl bg-slate-50 p-3 text-xs text-slate-600">
          <p>
            Mỗi dòng là một câu, gồm câu hỏi và đáp án. Cột <b>phan_thi</b>: P1 (trắc nghiệm), P2 (Đúng/Sai
            phần chung), KHMT, THUD. Cột <b>so_thu_tu</b>: số câu trong phần. Cột <b>diem</b> có thể để trống
            (mặc định 0,25 với P1 và 1 với P2). Đáp án P1 ghi A–D; P2 ghi dạng Đ,S,Đ,S.
          </p>
          <a
            href="/templates/mau-tai-de-thi.csv"
            download
            className="mt-2 inline-flex items-center gap-1 font-semibold text-indigo-600 hover:underline"
          >
            <Download className="h-3.5 w-3.5" /> Tải tệp mẫu
          </a>
        </div>

        <label className="flex cursor-pointer items-center justify-center gap-2 rounded-xl border-2 border-dashed border-slate-300 p-4 text-slate-600 hover:border-indigo-400">
          <Upload className="h-4 w-4" />
          {fileName || 'Chọn tệp .xlsx hoặc .csv'}
          <input
            type="file"
            accept=".csv,.xlsx"
            className="hidden"
            onChange={(e) => {
              void handleFile(e.target.files?.[0]);
              e.target.value = '';
            }}
          />
        </label>

        {rows.length > 0 && (
          <>
            <p>
              <Badge tone="green">{valid.length} dòng hợp lệ</Badge>{' '}
              {invalid.length > 0 && <Badge tone="rose">{invalid.length} dòng lỗi</Badge>}
            </p>
            <div className="max-h-72 overflow-y-auto rounded-lg border border-slate-200">
              <table className="w-full text-xs">
                <tbody>
                  {rows.map((r) => {
                    const server = serverResults.get(r.row);
                    return (
                      <tr key={r.row} className="border-t border-slate-100 align-top">
                        <td className="px-2 py-1.5 text-slate-400">#{r.row}</td>
                        <td className="px-2 py-1.5">{r.section ? EXAM_SECTION_SHORT[r.section] : '—'}</td>
                        <td className="px-2 py-1.5">{r.payload?.order_index ?? ''}</td>
                        <td className="px-2 py-1.5">
                          <p className="line-clamp-1">{r.preview}</p>
                          {r.errors.map((e) => (
                            <p key={e} className="text-rose-600">{e}</p>
                          ))}
                          {typeof server === 'string' && <p className="text-rose-600">Máy chủ: {server}</p>}
                          {server === true && <p className="text-emerald-600">Đã thêm</p>}
                        </td>
                      </tr>
                    );
                  })}
                </tbody>
              </table>
            </div>
          </>
        )}

        <div className="flex justify-end gap-2">
          <Button variant="outline" onClick={onClose}>
            Đóng
          </Button>
          <Button disabled={valid.length === 0} isLoading={importMutation.isPending} onClick={() => void handleImport()}>
            Tải {valid.length} câu vào đề
          </Button>
        </div>
      </div>
    </Modal>
  );
}
