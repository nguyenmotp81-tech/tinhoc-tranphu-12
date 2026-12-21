import { CheckCircle2, Download, FileSpreadsheet, Upload, UserPlus, XCircle } from 'lucide-react';
import { useState, type ChangeEvent, type FormEvent } from 'react';
import { Badge } from '@/components/ui/Badge';
import { Button } from '@/components/ui/Button';
import { Input } from '@/components/ui/Input';
import { Modal } from '@/components/ui/Modal';
import { Select } from '@/components/ui/Select';
import { useToast } from '@/components/ui/useToast';
import { STUDY_TRACK_LABELS, USERNAME_REGEX } from '@/lib/constants';
import { getErrorMessage, normalizeUsername } from '@/lib/utils';
import type { ProvisionAccountsResponse, ProvisionRowInput, StudyTrack } from '@/types/domain';
import { useProvisionAccounts } from '../hooks/useTeacher';
import {
  parseAccountUploadFile,
  type PreviewAccountRow,
} from '../services/accountImport';
import { exportProvisionResultsExcel } from '../services/teacherExport';

interface ProvisionAccountsModalProps {
  open: boolean;
  onClose: () => void;
  role: 'student' | 'teacher';
}

export function ProvisionAccountsModal({
  open,
  onClose,
  role,
}: ProvisionAccountsModalProps) {
  const { toast } = useToast();
  const provisionMutation = useProvisionAccounts();

  const [mode, setMode] = useState<'single' | 'bulk'>('single');
  const [initialPassword, setInitialPassword] = useState('');
  const [singleUsername, setSingleUsername] = useState('');
  const [singleFullName, setSingleFullName] = useState('');
  const [singleClassName, setSingleClassName] = useState('');
  const [singleTrack, setSingleTrack] = useState<StudyTrack>('ict');
  const [previewRows, setPreviewRows] = useState<PreviewAccountRow[]>([]);
  const [uploadedFileName, setUploadedFileName] = useState<string | null>(null);
  const [fileError, setFileError] = useState<string | null>(null);
  const [result, setResult] = useState<ProvisionAccountsResponse | null>(null);

  const resetAndClose = () => {
    setResult(null);
    setPreviewRows([]);
    setUploadedFileName(null);
    setFileError(null);
    setSingleUsername('');
    setSingleFullName('');
    setSingleClassName('');
    setInitialPassword('');
    onClose();
  };

  const handleFileUpload = async (e: ChangeEvent<HTMLInputElement>) => {
    const file = e.target.files?.[0];
    setFileError(null);
    setResult(null);
    if (!file) return;

    try {
      const parsedRows = await parseAccountUploadFile(file, role);
      setPreviewRows(parsedRows);
      setUploadedFileName(file.name);
    } catch (err) {
      setPreviewRows([]);
      setUploadedFileName(null);
      setFileError(getErrorMessage(err, 'Không thể đọc tệp Excel danh sách.'));
    } finally {
      e.target.value = '';
    }
  };

  const validBulkRows = previewRows.filter((r) => !r.error);

  const handleSubmit = async (e: FormEvent) => {
    e.preventDefault();
    if (initialPassword.length < 8) {
      toast({
        variant: 'error',
        title: 'Mật khẩu ban đầu chưa đạt chuẩn',
        description: 'Mật khẩu ban đầu phải có tối thiểu 8 ký tự.',
      });
      return;
    }

    let rowsToSend: ProvisionRowInput[] = [];

    if (mode === 'single') {
      const normalized = normalizeUsername(singleUsername);
      if (!USERNAME_REGEX.test(normalized)) {
        toast({
          variant: 'error',
          title: 'Tên đăng nhập không hợp lệ',
          description: 'Chỉ dùng chữ thường, số, dấu chấm hoặc gạch dưới (3–32 ký tự).',
        });
        return;
      }
      if (singleFullName.trim().length < 2) {
        toast({
          variant: 'error',
          title: 'Thiếu họ và tên',
          description: 'Vui lòng nhập họ và tên đầy đủ (tối thiểu 2 ký tự).',
        });
        return;
      }
      rowsToSend = [
        {
          username: normalized,
          full_name: singleFullName.trim(),
          class_name: role === 'student' ? singleClassName.trim() || undefined : undefined,
          track: singleTrack,
        },
      ];
    } else {
      if (validBulkRows.length === 0) {
        toast({
          variant: 'error',
          title: 'Chưa có dòng hợp lệ',
          description: 'Hãy tải tệp Excel danh sách hợp lệ trước khi cấp tài khoản.',
        });
        return;
      }
      rowsToSend = validBulkRows.map(({ username, full_name, class_name, track }) => ({
        username,
        full_name,
        class_name,
        track,
      }));
    }

    try {
      const res = await provisionMutation.mutateAsync({
        role,
        initial_password: initialPassword,
        rows: rowsToSend,
      });
      setResult(res);
      toast({
        variant: res.created > 0 ? 'success' : 'info',
        title: `Đã tạo ${res.created}/${rowsToSend.length} tài khoản`,
        description:
          res.duplicate + res.invalid + res.failed > 0
            ? 'Một số dòng bị bỏ qua hoặc lỗi, xem chi tiết trong bảng kết quả.'
            : 'Người dùng sẽ được yêu cầu đổi mật khẩu ở lần đăng nhập đầu tiên.',
      });
    } catch (err) {
      toast({
        variant: 'error',
        title: 'Cấp tài khoản thất bại',
        description: getErrorMessage(err),
      });
    }
  };

  const handleExportResult = () => {
    if (!result) return;
    exportProvisionResultsExcel(role, result.results);
  };

  return (
    <Modal
      open={open}
      onClose={resetAndClose}
      title={role === 'student' ? 'Cấp tài khoản học sinh' : 'Cấp tài khoản giáo viên'}
      description="Mật khẩu ban đầu dùng chung cho đợt cấp này; người dùng bắt buộc đổi mật khẩu khi đăng nhập lần đầu. Học sinh có thể tự khai báo hoặc sửa tên lớp sau."
      maxWidthClass="max-w-2xl"
    >
      <div className="mb-5 flex gap-2 rounded-xl bg-slate-100 p-1">
        <button
          type="button"
          onClick={() => {
            setMode('single');
            setResult(null);
          }}
          className={`flex flex-1 items-center justify-center gap-2 rounded-lg py-2 text-sm font-semibold transition cursor-pointer ${
            mode === 'single' ? 'bg-white text-indigo-700 shadow-xs' : 'text-slate-600'
          }`}
        >
          <UserPlus className="h-4 w-4" />
          Tạo lẻ 1 tài khoản
        </button>
        <button
          type="button"
          onClick={() => {
            setMode('bulk');
            setResult(null);
          }}
          className={`flex flex-1 items-center justify-center gap-2 rounded-lg py-2 text-sm font-semibold transition cursor-pointer ${
            mode === 'bulk' ? 'bg-white text-indigo-700 shadow-xs' : 'text-slate-600'
          }`}
        >
          <FileSpreadsheet className="h-4 w-4" />
          Nhập từ tệp Excel
        </button>
      </div>

      <form onSubmit={(e) => void handleSubmit(e)} className="space-y-4">
        <Input
          label="Mật khẩu ban đầu (tối thiểu 8 ký tự)"
          type="text"
          placeholder="Ví dụ: TranPhu@2026"
          helperText="Mật khẩu này không được lưu vào nhật ký; hãy thông báo trực tiếp cho học sinh."
          value={initialPassword}
          onChange={(e) => setInitialPassword(e.target.value)}
        />

        {mode === 'single' ? (
          <div className="grid gap-4 sm:grid-cols-2">
            <Input
              label="Tên đăng nhập"
              placeholder={role === 'student' ? '12a1.nguyenvanan' : 'gv.nguyenvana'}
              value={singleUsername}
              onChange={(e) => setSingleUsername(e.target.value)}
            />
            <Input
              label="Họ và tên"
              placeholder="Nguyễn Văn An"
              value={singleFullName}
              onChange={(e) => setSingleFullName(e.target.value)}
            />
            {role === 'student' && (
              <>
                <Input
                  label="Lớp học (không bắt buộc)"
                  placeholder="Ví dụ: 12A1 (hoặc để HS tự khai báo)"
                  value={singleClassName}
                  onChange={(e) => setSingleClassName(e.target.value)}
                />
                <Select
                  label="Định hướng học tập"
                  value={singleTrack}
                  onChange={(e) => setSingleTrack(e.target.value as StudyTrack)}
                >
                  <option value="ict">{STUDY_TRACK_LABELS.ict}</option>
                  <option value="cs">{STUDY_TRACK_LABELS.cs}</option>
                </Select>
              </>
            )}
          </div>
        ) : (
          <div className="space-y-4">
            <div className="rounded-2xl border border-dashed border-emerald-300 bg-emerald-50/40 p-4">
              <div className="flex flex-col justify-between gap-3 sm:flex-row sm:items-center">
                <div className="text-xs text-slate-600">
                  <p className="font-semibold text-slate-900">
                    Tải lên danh sách bằng tệp Excel (.xlsx, tối đa 200 dòng)
                  </p>
                  <p className="mt-0.5">
                    Cột: <strong>Họ và tên</strong>
                    {role === 'student' ? (
                      <>
                        , <strong>Lớp</strong>, <strong>Tên đăng nhập</strong>{' '}
                        <span className="text-slate-500">(để trống sẽ tự tạo)</span>,{' '}
                        <strong>Định hướng</strong>{' '}
                        <span className="text-slate-500">(ICT/CS, mặc định ICT)</span>
                      </>
                    ) : (
                      <>
                        , <strong>Tên đăng nhập</strong>{' '}
                        <span className="text-slate-500">(để trống sẽ tự tạo)</span>
                      </>
                    )}
                  </p>
                  {uploadedFileName && (
                    <p className="mt-1 font-medium text-emerald-700">
                      Đã nạp tệp: {uploadedFileName}
                    </p>
                  )}
                </div>
                <div className="flex flex-wrap gap-2">
                  <a
                    href="/templates/mau-cap-tai-khoan.xlsx"
                    download="mau-cap-tai-khoan.xlsx"
                    className="inline-flex items-center gap-1.5 rounded-lg border border-emerald-300 bg-white px-3 py-1.5 text-xs font-semibold text-emerald-800 hover:bg-emerald-50"
                  >
                    <Download className="h-3.5 w-3.5" />
                    Tệp mẫu Excel
                  </a>
                  <label className="inline-flex cursor-pointer items-center gap-1.5 rounded-lg bg-indigo-600 px-3 py-1.5 text-xs font-semibold text-white hover:bg-indigo-700">
                    <Upload className="h-3.5 w-3.5" />
                    Chọn tệp Excel
                    <input
                      type="file"
                      accept=".xlsx,.csv"
                      className="hidden"
                      onChange={(e) => void handleFileUpload(e)}
                    />
                  </label>
                </div>
              </div>
              {fileError && <p className="mt-2 text-xs font-semibold text-rose-600">{fileError}</p>}
            </div>

            {previewRows.length > 0 && (
              <div className="space-y-2">
                <div className="flex items-center justify-between text-xs">
                  <span className="font-semibold text-slate-700">
                    Xem trước: {validBulkRows.length}/{previewRows.length} dòng hợp lệ
                  </span>
                  {previewRows.length - validBulkRows.length > 0 && (
                    <Badge tone="rose">
                      {previewRows.length - validBulkRows.length} dòng lỗi (sẽ bỏ qua)
                    </Badge>
                  )}
                </div>
                <div className="max-h-52 overflow-auto rounded-xl border border-slate-200">
                  <table className="w-full text-left text-xs">
                    <thead className="sticky top-0 bg-slate-50 text-slate-600">
                      <tr>
                        <th className="px-3 py-2">#</th>
                        <th className="px-3 py-2">Tên đăng nhập</th>
                        <th className="px-3 py-2">Họ và tên</th>
                        {role === 'student' && <th className="px-3 py-2">Lớp</th>}
                        {role === 'student' && <th className="px-3 py-2">Nhánh</th>}
                        <th className="px-3 py-2">Kiểm tra</th>
                      </tr>
                    </thead>
                    <tbody className="divide-y divide-slate-100">
                      {previewRows.map((row) => (
                        <tr key={row.rowNum} className={row.error ? 'bg-rose-50/50' : ''}>
                          <td className="px-3 py-2 text-slate-500">{row.rowNum}</td>
                          <td className="px-3 py-2 font-mono">
                            <span>{row.username || '—'}</span>
                            {row.autoGeneratedUsername && !row.error && (
                              <span className="ml-1.5 rounded bg-indigo-50 px-1.5 py-0.5 font-sans text-[10px] font-semibold text-indigo-700">
                                Tự tạo
                              </span>
                            )}
                          </td>
                          <td className="px-3 py-2">{row.full_name}</td>
                          {role === 'student' && (
                            <td className="px-3 py-2">{row.class_name ?? '—'}</td>
                          )}
                          {role === 'student' && (
                            <td className="px-3 py-2 uppercase">{row.track}</td>
                          )}
                          <td className="px-3 py-2">
                            {row.error ? (
                              <span className="text-rose-600">{row.error}</span>
                            ) : (
                              <span className="font-medium text-emerald-600">Hợp lệ</span>
                            )}
                          </td>
                        </tr>
                      ))}
                    </tbody>
                  </table>
                </div>
              </div>
            )}
          </div>
        )}

        {result && (
          <div className="space-y-3 rounded-2xl border border-slate-200 bg-slate-50 p-4">
            <div className="flex flex-wrap items-center justify-between gap-2">
              <div className="flex flex-wrap gap-2">
                <Badge tone="green">Tạo thành công: {result.created}</Badge>
                {result.duplicate > 0 && <Badge tone="gold">Trùng: {result.duplicate}</Badge>}
                {result.invalid + result.failed > 0 && (
                  <Badge tone="rose">Lỗi: {result.invalid + result.failed}</Badge>
                )}
              </div>
              <Button
                type="button"
                variant="outline"
                size="sm"
                leftIcon={<FileSpreadsheet className="h-3.5 w-3.5 text-emerald-600" />}
                onClick={handleExportResult}
              >
                Tải báo cáo Excel
              </Button>
            </div>
            <div className="max-h-44 overflow-auto rounded-xl border border-slate-200 bg-white">
              <table className="w-full text-left text-xs">
                <tbody className="divide-y divide-slate-100">
                  {result.results.map((item) => (
                    <tr key={`${item.row}-${item.username}`}>
                      <td className="px-3 py-2 font-mono">{item.username}</td>
                      <td className="px-3 py-2">{item.full_name}</td>
                      <td className="px-3 py-2">
                        {item.status === 'created' ? (
                          <span className="inline-flex items-center gap-1 font-medium text-emerald-700">
                            <CheckCircle2 className="h-3.5 w-3.5" />
                            {item.message}
                          </span>
                        ) : (
                          <span className="inline-flex items-center gap-1 font-medium text-rose-600">
                            <XCircle className="h-3.5 w-3.5" />
                            {item.message}
                          </span>
                        )}
                      </td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
          </div>
        )}

        <div className="flex justify-end gap-2 border-t border-slate-100 pt-4">
          <Button type="button" variant="outline" onClick={resetAndClose}>
            Đóng
          </Button>
          <Button type="submit" variant="primary" isLoading={provisionMutation.isPending}>
            {mode === 'single'
              ? 'Cấp tài khoản'
              : `Cấp ${validBulkRows.length} tài khoản hợp lệ`}
          </Button>
        </div>
      </form>
    </Modal>
  );
}
