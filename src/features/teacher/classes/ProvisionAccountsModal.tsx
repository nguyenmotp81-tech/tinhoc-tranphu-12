import { CheckCircle2, Download, FileSpreadsheet, Upload, UserPlus, XCircle } from 'lucide-react';
import Papa from 'papaparse';
import readXlsxFile from 'read-excel-file';
import { useState, type ChangeEvent, type FormEvent } from 'react';
import { Badge } from '@/components/ui/Badge';
import { Button } from '@/components/ui/Button';
import { Input } from '@/components/ui/Input';
import { Modal } from '@/components/ui/Modal';
import { Select } from '@/components/ui/Select';
import { useToast } from '@/components/ui/useToast';
import { STUDY_TRACK_LABELS, USERNAME_REGEX } from '@/lib/constants';
import { exportToCsv, getErrorMessage, normalizeUsername } from '@/lib/utils';
import type { ProvisionAccountsResponse, ProvisionRowInput, StudyTrack } from '@/types/domain';
import { useProvisionAccounts } from '../hooks/useTeacher';

interface ProvisionAccountsModalProps {
  open: boolean;
  onClose: () => void;
  role: 'student' | 'teacher';
}

interface PreviewRow extends ProvisionRowInput {
  rowNum: number;
  error?: string;
}

function parseTrack(raw: string | undefined): StudyTrack | undefined {
  const value = (raw ?? '').trim().toLowerCase();
  if (value === 'cs') return 'cs';
  if (value === 'ict') return 'ict';
  return undefined;
}

function validatePreviewRows(
  rawRows: Array<{ username: string; full_name: string; class_name?: string; track?: string }>,
  role: 'student' | 'teacher',
): PreviewRow[] {
  const seen = new Set<string>();
  return rawRows.map((item, idx) => {
    const username = normalizeUsername(item.username ?? '');
    const full_name = (item.full_name ?? '').trim();
    const class_name = (item.class_name ?? '').trim() || undefined;
    const track = parseTrack(item.track);
    let error: string | undefined;

    if (!USERNAME_REGEX.test(username)) {
      error = 'Tên đăng nhập không hợp lệ (3–32 ký tự: a-z, 0-9, ., _).';
    } else if (full_name.length < 2) {
      error = 'Họ và tên tối thiểu 2 ký tự.';
    } else if (class_name && class_name.length > 32) {
      error = 'Tên lớp tối đa 32 ký tự.';
    } else if (role === 'student' && item.track && !track) {
      error = 'Định hướng phải là CS hoặc ICT.';
    } else if (seen.has(username)) {
      error = 'Trùng tên đăng nhập trong tệp.';
    }

    if (username) seen.add(username);

    return {
      rowNum: idx + 1,
      username,
      full_name,
      class_name,
      track: track ?? 'ict',
      error,
    };
  });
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
  const [previewRows, setPreviewRows] = useState<PreviewRow[]>([]);
  const [fileError, setFileError] = useState<string | null>(null);
  const [result, setResult] = useState<ProvisionAccountsResponse | null>(null);

  const resetAndClose = () => {
    setResult(null);
    setPreviewRows([]);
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
      const lowerName = file.name.toLowerCase();
      let rawRecords: Array<{
        username: string;
        full_name: string;
        class_name?: string;
        track?: string;
      }> = [];

      if (lowerName.endsWith('.csv')) {
        const text = await file.text();
        const parsed = Papa.parse<Record<string, string>>(text, {
          header: true,
          skipEmptyLines: true,
        });
        rawRecords = parsed.data.map((row) => ({
          username: row.ten_dang_nhap ?? row.username ?? '',
          full_name: row.ho_ten ?? row.full_name ?? '',
          class_name: row.lop ?? row.class_name ?? '',
          track: row.dinh_huong ?? row.track ?? '',
        }));
      } else if (lowerName.endsWith('.xlsx')) {
        const rows = await readXlsxFile(file);
        if (rows.length < 2) {
          setFileError('Tệp Excel cần có dòng tiêu đề và ít nhất 1 dòng dữ liệu.');
          return;
        }
        const headers = rows[0].map((cell) => String(cell ?? '').trim().toLowerCase());
        const idxUser = headers.findIndex((h) => h === 'ten_dang_nhap' || h === 'username');
        const idxName = headers.findIndex((h) => h === 'ho_ten' || h === 'full_name');
        const idxClass = headers.findIndex((h) => h === 'lop' || h === 'class_name');
        const idxTrack = headers.findIndex((h) => h === 'dinh_huong' || h === 'track');

        if (idxUser === -1 || idxName === -1) {
          setFileError('Tệp Excel thiếu cột bắt buộc ten_dang_nhap hoặc ho_ten.');
          return;
        }

        rawRecords = rows
          .slice(1)
          .filter((r) => r.some((cell) => String(cell ?? '').trim() !== ''))
          .map((r) => ({
            username: String(r[idxUser] ?? ''),
            full_name: String(r[idxName] ?? ''),
            class_name: idxClass >= 0 ? String(r[idxClass] ?? '') : '',
            track: idxTrack >= 0 ? String(r[idxTrack] ?? '') : '',
          }));
      } else {
        setFileError('Chỉ hỗ trợ tệp định dạng .csv hoặc .xlsx.');
        return;
      }

      if (rawRecords.length === 0) {
        setFileError('Tệp không có dòng dữ liệu nào.');
        return;
      }
      if (rawRecords.length > 200) {
        setFileError('Mỗi lần chỉ cấp tối đa 200 tài khoản. Vui lòng tách tệp nhỏ hơn.');
        return;
      }

      setPreviewRows(validatePreviewRows(rawRecords, role));
    } catch (err) {
      setFileError(getErrorMessage(err, 'Không thể đọc tệp danh sách.'));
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
          description: 'Hãy tải tệp danh sách hợp lệ trước khi cấp tài khoản.',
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
    exportToCsv(
      `ket-qua-cap-tai-khoan-${role}.csv`,
      ['STT', 'Tên đăng nhập', 'Họ và tên', 'Trạng thái', 'Ghi chú'],
      result.results.map((r) => [r.row, r.username, r.full_name, r.status, r.message]),
    );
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
          Nhập hàng loạt (CSV / Excel)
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
            <div className="rounded-2xl border border-dashed border-indigo-200 bg-indigo-50/40 p-4">
              <div className="flex flex-col justify-between gap-3 sm:flex-row sm:items-center">
                <div className="text-xs text-slate-600">
                  <p className="font-semibold text-slate-900">
                    Tải tệp danh sách (.csv hoặc .xlsx, tối đa 200 dòng)
                  </p>
                  <p className="mt-0.5">
                    Cột: <code>ten_dang_nhap</code>, <code>ho_ten</code>
                    {role === 'student' ? (
                      <>
                        , <code>lop</code> (tùy chọn), <code>dinh_huong</code> (CS/ICT, tùy chọn)
                      </>
                    ) : null}
                  </p>
                </div>
                <div className="flex flex-wrap gap-2">
                  <a
                    href="/templates/mau-cap-tai-khoan.csv"
                    download
                    className="inline-flex items-center gap-1.5 rounded-lg border border-slate-300 bg-white px-3 py-1.5 text-xs font-semibold text-slate-700 hover:bg-slate-50"
                  >
                    <Download className="h-3.5 w-3.5" />
                    Tệp mẫu CSV
                  </a>
                  <label className="inline-flex cursor-pointer items-center gap-1.5 rounded-lg bg-indigo-600 px-3 py-1.5 text-xs font-semibold text-white hover:bg-indigo-700">
                    <Upload className="h-3.5 w-3.5" />
                    Chọn tệp
                    <input
                      type="file"
                      accept=".csv,.xlsx"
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
                          <td className="px-3 py-2 font-mono">{row.username}</td>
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
                leftIcon={<Download className="h-3.5 w-3.5" />}
                onClick={handleExportResult}
              >
                Tải báo cáo CSV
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
