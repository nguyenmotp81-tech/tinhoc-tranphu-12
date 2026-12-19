import { BookOpen, ClipboardCheck, Send, Target, Users } from 'lucide-react';
import { useMemo, useState, type FormEvent } from 'react';
import { Button } from '@/components/ui/Button';
import { Input } from '@/components/ui/Input';
import { Modal } from '@/components/ui/Modal';
import { Select } from '@/components/ui/Select';
import { useToast } from '@/components/ui/useToast';
import { cn, getErrorMessage } from '@/lib/utils';
import type { AssignmentType } from '@/types/domain';
import type { AssignmentPreset } from '../../analytics/components/SupportSuggestionsPanel';
import { useStudentsProgress } from '../../hooks/useTeacher';
import {
  useAssignableCatalog,
  useCreateTeacherAssignment,
} from '../../hooks/useTeacherAnalytics';

type TargetScope = 'class' | 'group' | 'single' | 'all';

interface CreateAssignmentModalProps {
  open: boolean;
  preset?: AssignmentPreset | null;
  onClose: () => void;
}

export function CreateAssignmentModal({ open, preset, onClose }: CreateAssignmentModalProps) {
  const { toast } = useToast();
  const { data: catalog, isLoading: loadingCatalog } = useAssignableCatalog();
  const { data: students } = useStudentsProgress('');
  const createMutation = useCreateTeacherAssignment();

  const initialScope: TargetScope =
    preset?.studentIds && preset.studentIds.length === 1
      ? 'single'
      : preset?.studentIds && preset.studentIds.length > 1
        ? 'group'
        : preset?.className
          ? 'class'
          : 'class';

  const [assignmentType, setAssignmentType] = useState<AssignmentType>(
    preset?.assignmentType ?? 'practice_topic',
  );
  const [targetId, setTargetId] = useState<string>(preset?.targetId ?? '');
  const [title, setTitle] = useState<string>(preset?.title ?? '');
  const [description, setDescription] = useState<string>(preset?.description ?? '');
  const [targetCount, setTargetCount] = useState<number>(10);
  const [dueAt, setDueAt] = useState<string>('');
  const [scope, setScope] = useState<TargetScope>(initialScope);
  const [className, setClassName] = useState<string>(preset?.className ?? '');
  const [selectedIds, setSelectedIds] = useState<string[]>(preset?.studentIds ?? []);
  const [studentSearch, setStudentSearch] = useState<string>('');

  const classes = useMemo(
    () =>
      [
        ...new Set(
          (students ?? [])
            .map((s) => s.class_name?.trim())
            .filter((c): c is string => Boolean(c)),
        ),
      ].sort(),
    [students],
  );

  const activeStudents = useMemo(
    () => (students ?? []).filter((s) => s.is_active),
    [students],
  );

  const filteredStudents = useMemo(() => {
    const q = studentSearch.trim().toLowerCase();
    if (!q) return activeStudents;
    return activeStudents.filter((s) =>
      `${s.full_name} ${s.username} ${s.class_name ?? ''}`.toLowerCase().includes(q),
    );
  }, [activeStudents, studentSearch]);

  const effectiveTargetId = useMemo(() => {
    if (!catalog) return targetId;
    if (assignmentType === 'lesson') {
      if (catalog.lessons.some((l) => l.id === targetId)) return targetId;
      return catalog.lessons[0]?.id ?? '';
    }
    if (assignmentType === 'practice_topic') {
      if (catalog.topics.some((t) => t.id === targetId)) return targetId;
      return catalog.topics[0]?.id ?? '';
    }
    if (catalog.exams.some((e) => e.id === targetId)) return targetId;
    return catalog.exams[0]?.id ?? '';
  }, [catalog, assignmentType, targetId]);

  const toggleStudent = (id: string) => {
    if (scope === 'single') {
      setSelectedIds([id]);
      return;
    }
    setSelectedIds((prev) =>
      prev.includes(id) ? prev.filter((item) => item !== id) : [...prev, id],
    );
  };

  const handleSubmit = async (e: FormEvent) => {
    e.preventDefault();
    if (!effectiveTargetId) {
      toast({ variant: 'error', title: 'Chưa chọn nội dung giao bài' });
      return;
    }
    const cleanTitle = title.trim();
    if (!cleanTitle) {
      toast({ variant: 'error', title: 'Hãy nhập tiêu đề nhiệm vụ' });
      return;
    }
    if (scope === 'class' && !className) {
      toast({ variant: 'error', title: 'Hãy chọn lớp cần giao' });
      return;
    }
    if ((scope === 'group' || scope === 'single') && selectedIds.length === 0) {
      toast({ variant: 'error', title: 'Hãy chọn ít nhất 1 học sinh' });
      return;
    }

    try {
      await createMutation.mutateAsync({
        assignmentType,
        targetId: effectiveTargetId,
        title: cleanTitle,
        description: description.trim(),
        targetCount: assignmentType === 'practice_topic' ? Math.max(1, targetCount) : 1,
        dueAt: dueAt ? new Date(dueAt).toISOString() : null,
        className: scope === 'class' ? className : null,
        studentIds:
          scope === 'group'
            ? selectedIds
            : scope === 'single'
              ? selectedIds.slice(0, 1)
              : null,
      });
      toast({
        variant: 'success',
        title: 'Đã giao nhiệm vụ thành công!',
        description: 'Nhiệm vụ đã hiển thị trên Trang chủ của các học sinh được giao.',
      });
      onClose();
    } catch (err) {
      toast({
        variant: 'error',
        title: 'Không thể giao nhiệm vụ',
        description: getErrorMessage(err),
      });
    }
  };

  return (
    <Modal
      open={open}
      onClose={onClose}
      title="Giao nhiệm vụ học tập"
      description="Giao bài lý thuyết, luyện tập theo chủ đề hoặc đề thi cho cả lớp, nhóm học sinh, hoặc từng học sinh."
      maxWidthClass="max-w-2xl"
    >
      <form className="space-y-4" onSubmit={(e) => void handleSubmit(e)}>
        {/* 1. Loại nhiệm vụ */}
        <div>
          <label className="mb-1.5 block text-xs font-semibold text-slate-700">
            Loại nhiệm vụ
          </label>
          <div className="grid grid-cols-3 gap-2">
            {(
              [
                ['lesson', 'Bài lý thuyết', BookOpen],
                ['practice_topic', 'Bài luyện tập', Target],
                ['exam', 'Đề thi', ClipboardCheck],
              ] as const
            ).map(([type, label, Icon]) => (
              <button
                key={type}
                type="button"
                onClick={() => {
                  setAssignmentType(type);
                  setTargetId('');
                }}
                className={cn(
                  'flex cursor-pointer items-center justify-center gap-2 rounded-xl border px-3 py-2.5 text-xs font-bold transition',
                  assignmentType === type
                    ? 'border-indigo-600 bg-indigo-50 text-indigo-700 ring-1 ring-indigo-200'
                    : 'border-slate-200 bg-white text-slate-600 hover:border-indigo-300',
                )}
              >
                <Icon className="h-4 w-4" />
                <span>{label}</span>
              </button>
            ))}
          </div>
        </div>

        {/* 2. Chọn nội dung cụ thể */}
        <div className="grid gap-3 sm:grid-cols-12">
          <div className={assignmentType === 'practice_topic' ? 'sm:col-span-8' : 'sm:col-span-12'}>
            <Select
              label={
                assignmentType === 'lesson'
                  ? 'Chọn bài lý thuyết đã xuất bản'
                  : assignmentType === 'practice_topic'
                    ? 'Chọn chủ đề luyện tập'
                    : 'Chọn đề thi đã xuất bản'
              }
              disabled={loadingCatalog}
              value={effectiveTargetId}
              onChange={(e) => {
                setTargetId(e.target.value);
                if (!title.trim() && catalog) {
                  if (assignmentType === 'lesson') {
                    const l = catalog.lessons.find((x) => x.id === e.target.value);
                    if (l) setTitle(`Học bài: ${l.title}`);
                  } else if (assignmentType === 'practice_topic') {
                    const t = catalog.topics.find((x) => x.id === e.target.value);
                    if (t) setTitle(`Luyện tập Chủ đề ${t.code}: ${t.title}`);
                  } else {
                    const ex = catalog.exams.find((x) => x.id === e.target.value);
                    if (ex) setTitle(`Làm đề: ${ex.title}`);
                  }
                }
              }}
            >
              {assignmentType === 'lesson' &&
                (catalog?.lessons ?? []).map((l) => (
                  <option key={l.id} value={l.id}>
                    [{l.topic_code}] {l.title}
                  </option>
                ))}
              {assignmentType === 'practice_topic' &&
                (catalog?.topics ?? []).map((t) => (
                  <option key={t.id} value={t.id}>
                    Chủ đề {t.code} — {t.title}
                  </option>
                ))}
              {assignmentType === 'exam' &&
                (catalog?.exams ?? []).map((ex) => (
                  <option key={ex.id} value={ex.id}>
                    {ex.title}
                  </option>
                ))}
            </Select>
          </div>

          {assignmentType === 'practice_topic' && (
            <div className="sm:col-span-4">
              <Input
                label="Số câu mục tiêu"
                type="number"
                min={1}
                max={100}
                value={targetCount}
                onChange={(e) => setTargetCount(Number(e.target.value) || 10)}
              />
            </div>
          )}
        </div>

        {/* 3. Tiêu đề, lời dặn, hạn nộp */}
        <Input
          label="Tên nhiệm vụ"
          placeholder="Ví dụ: Ôn tập Chủ đề 12-F (HTML & CSS) tuần này"
          value={title}
          onChange={(e) => setTitle(e.target.value)}
        />

        <div className="grid gap-3 sm:grid-cols-2">
          <Input
            label="Lời dặn giáo viên (tùy chọn)"
            placeholder="Chú ý xem kỹ phần ví dụ và lời giải..."
            value={description}
            onChange={(e) => setDescription(e.target.value)}
          />
          <Input
            label="Hạn hoàn thành (tùy chọn)"
            type="datetime-local"
            value={dueAt}
            onChange={(e) => setDueAt(e.target.value)}
          />
        </div>

        {/* 4. Phạm vi giao bài */}
        <div className="space-y-3 rounded-2xl border border-slate-200 bg-slate-50/70 p-3.5">
          <div className="flex flex-wrap items-center justify-between gap-2">
            <span className="inline-flex items-center gap-1.5 text-xs font-bold text-slate-700">
              <Users className="h-4 w-4 text-indigo-600" />
              Đối tượng nhận nhiệm vụ
            </span>
            <div className="flex flex-wrap gap-1.5">
              {(
                [
                  ['class', 'Cả lớp'],
                  ['group', 'Nhóm học sinh'],
                  ['single', 'Từng học sinh'],
                  ['all', 'Toàn trường'],
                ] as const
              ).map(([s, label]) => (
                <button
                  key={s}
                  type="button"
                  onClick={() => {
                    setScope(s);
                    if (s === 'single' && selectedIds.length > 1) {
                      setSelectedIds(selectedIds.slice(0, 1));
                    }
                  }}
                  className={cn(
                    'cursor-pointer rounded-lg border px-2.5 py-1 text-xs font-semibold transition',
                    scope === s
                      ? 'border-indigo-600 bg-indigo-600 text-white'
                      : 'border-slate-200 bg-white text-slate-600 hover:border-indigo-300',
                  )}
                >
                  {label}
                </button>
              ))}
            </div>
          </div>

          {scope === 'class' && (
            <Select
              label="Chọn lớp"
              value={className}
              onChange={(e) => setClassName(e.target.value)}
            >
              <option value="">-- Chọn lớp --</option>
              {classes.map((c) => (
                <option key={c} value={c}>
                  Lớp {c}
                </option>
              ))}
            </Select>
          )}

          {(scope === 'group' || scope === 'single') && (
            <div className="space-y-2">
              <div className="flex items-center justify-between gap-2">
                <Input
                  placeholder="Tìm nhanh theo họ tên, username hoặc lớp..."
                  value={studentSearch}
                  onChange={(e) => setStudentSearch(e.target.value)}
                />
                <span className="shrink-0 text-xs font-bold text-indigo-700">
                  Đã chọn: {selectedIds.length}
                </span>
              </div>

              <div className="max-h-44 divide-y divide-slate-100 overflow-y-auto rounded-xl border border-slate-200 bg-white">
                {filteredStudents.length === 0 ? (
                  <p className="p-3 text-center text-xs text-slate-400">
                    Không tìm thấy học sinh phù hợp.
                  </p>
                ) : (
                  filteredStudents.map((st) => {
                    const checked = selectedIds.includes(st.student_id);
                    return (
                      <label
                        key={st.student_id}
                        className="flex cursor-pointer items-center justify-between gap-2 px-3 py-2 text-xs hover:bg-indigo-50/40"
                      >
                        <span className="flex items-center gap-2.5">
                          <input
                            type={scope === 'single' ? 'radio' : 'checkbox'}
                            name="assign-student"
                            checked={checked}
                            onChange={() => toggleStudent(st.student_id)}
                            className="h-3.5 w-3.5 accent-indigo-600"
                          />
                          <span className="font-semibold text-slate-800">{st.full_name}</span>
                          <span className="text-slate-400">@{st.username}</span>
                        </span>
                        <span className="rounded bg-slate-100 px-1.5 py-0.5 text-[11px] font-semibold text-slate-600">
                          {st.class_name ?? 'Chưa rõ lớp'}
                        </span>
                      </label>
                    );
                  })
                )}
              </div>
            </div>
          )}

          {scope === 'all' && (
            <p className="text-xs text-slate-600">
              Nhiệm vụ sẽ được giao cho toàn bộ học sinh đang hoạt động ({activeStudents.length} em).
            </p>
          )}
        </div>

        <div className="flex justify-end gap-2 pt-2">
          <Button type="button" variant="outline" onClick={onClose}>
            Hủy
          </Button>
          <Button
            type="submit"
            variant="primary"
            isLoading={createMutation.isPending}
            leftIcon={<Send className="h-4 w-4" />}
          >
            Giao nhiệm vụ ngay
          </Button>
        </div>
      </form>
    </Modal>
  );
}
