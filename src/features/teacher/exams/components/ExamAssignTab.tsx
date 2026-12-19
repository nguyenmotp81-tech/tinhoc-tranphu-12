import { useQuery } from '@tanstack/react-query';
import { useMemo, useState, type FormEvent } from 'react';
import { Badge } from '@/components/ui/Badge';
import { Button } from '@/components/ui/Button';
import { Card, CardContent } from '@/components/ui/Card';
import { Input } from '@/components/ui/Input';
import { useToast } from '@/components/ui/useToast';
import { formatDateTime } from '@/features/exams/examLabels';
import { fetchStudentsProgress } from '@/features/teacher/services/teacherService';
import { getErrorMessage } from '@/lib/utils';
import { useAssignExam, useExamAssignments, useSetAssignmentPublished } from '../hooks/useTeacherExams';
import type { TeacherExam } from '../services/teacherExamService';

type Target = 'all' | 'class' | 'students';

export function ExamAssignTab({ exam }: { exam: TeacherExam }) {
  const { toast } = useToast();
  const assignMutation = useAssignExam();
  const toggleMutation = useSetAssignmentPublished(exam.id);
  const assignments = useExamAssignments(exam.id);
  const students = useQuery({
    queryKey: ['teacher-students-progress', 'all'],
    queryFn: () => fetchStudentsProgress(),
    staleTime: 1000 * 60,
  });

  const [title, setTitle] = useState(`Làm đề: ${exam.title}`);
  const [description, setDescription] = useState('');
  const [due, setDue] = useState('');
  const [target, setTarget] = useState<Target>('class');
  const [className, setClassName] = useState('');
  const [studentFilter, setStudentFilter] = useState('');
  const [picked, setPicked] = useState<string[]>([]);

  const classes = useMemo(
    () =>
      [...new Set((students.data ?? []).map((s) => s.class_name?.trim()).filter((c): c is string => Boolean(c)))].sort(),
    [students.data],
  );
  const studentList = (students.data ?? []).filter(
    (s) =>
      s.is_active &&
      (!studentFilter ||
        `${s.full_name} ${s.username} ${s.class_name ?? ''}`.toLowerCase().includes(studentFilter.toLowerCase())),
  );

  const handleSubmit = async (e: FormEvent) => {
    e.preventDefault();
    if (!exam.is_published) {
      toast({ variant: 'error', title: 'Hãy xuất bản đề trước khi giao' });
      return;
    }
    if (target === 'class' && !className) {
      toast({ variant: 'error', title: 'Hãy chọn lớp' });
      return;
    }
    if (target === 'students' && picked.length === 0) {
      toast({ variant: 'error', title: 'Hãy chọn ít nhất một học sinh' });
      return;
    }
    try {
      await assignMutation.mutateAsync({
        examId: exam.id,
        title,
        description,
        dueAt: due ? new Date(due).toISOString() : null,
        className: target === 'class' ? className : null,
        studentIds: target === 'students' ? picked : null,
      });
      toast({ variant: 'success', title: 'Đã giao đề' });
      setPicked([]);
    } catch (err) {
      toast({ variant: 'error', title: 'Không giao được đề', description: getErrorMessage(err) });
    }
  };

  return (
    <div className="grid gap-4 lg:grid-cols-2">
      <Card>
        <CardContent className="p-4">
          <form className="space-y-3" onSubmit={(e) => void handleSubmit(e)}>
            <h3 className="font-bold text-slate-900">Giao đề mới</h3>
            {!exam.is_published && (
              <p className="rounded-lg bg-amber-50 p-2 text-xs text-amber-800">Đề đang là bản nháp. Xuất bản đề trước khi giao.</p>
            )}
            <Input label="Tên nhiệm vụ" value={title} onChange={(e) => setTitle(e.target.value)} />
            <Input label="Lời dặn (tùy chọn)" value={description} onChange={(e) => setDescription(e.target.value)} />
            <Input label="Hạn hoàn thành (tùy chọn)" type="datetime-local" value={due} onChange={(e) => setDue(e.target.value)} />
            <div className="flex flex-wrap gap-1.5">
              {(
                [
                  ['class', 'Một lớp'],
                  ['students', 'Từng học sinh'],
                  ['all', 'Toàn trường'],
                ] as [Target, string][]
              ).map(([k, label]) => (
                <button
                  key={k}
                  type="button"
                  onClick={() => setTarget(k)}
                  className={`cursor-pointer rounded-lg px-3 py-1.5 text-xs font-semibold ${
                    target === k ? 'bg-indigo-600 text-white' : 'bg-slate-100 text-slate-600'
                  }`}
                >
                  {label}
                </button>
              ))}
            </div>
            {target === 'class' && (
              <select
                aria-label="Lớp"
                value={className}
                onChange={(e) => setClassName(e.target.value)}
                className="w-full rounded-xl border border-slate-300 bg-white px-3.5 py-2.5 text-sm"
              >
                <option value="">— Chọn lớp —</option>
                {classes.map((c) => (
                  <option key={c} value={c}>
                    {c}
                  </option>
                ))}
              </select>
            )}
            {target === 'students' && (
              <div className="space-y-2">
                <input
                  value={studentFilter}
                  onChange={(e) => setStudentFilter(e.target.value)}
                  placeholder="Lọc theo tên, tên đăng nhập, lớp…"
                  className="w-full rounded-xl border border-slate-300 px-3.5 py-2 text-sm"
                />
                <div className="max-h-56 space-y-1 overflow-y-auto rounded-lg border border-slate-200 p-2">
                  {studentList.map((s) => (
                    <label key={s.student_id} className="flex items-center gap-2 text-xs">
                      <input
                        type="checkbox"
                        checked={picked.includes(s.student_id)}
                        onChange={() =>
                          setPicked((p) =>
                            p.includes(s.student_id) ? p.filter((x) => x !== s.student_id) : [...p, s.student_id],
                          )
                        }
                      />
                      {s.full_name} <span className="text-slate-400">({s.username} · {s.class_name ?? 'chưa ghi lớp'})</span>
                    </label>
                  ))}
                </div>
                <p className="text-xs text-slate-500">Đã chọn {picked.length} học sinh</p>
              </div>
            )}
            <Button type="submit" isLoading={assignMutation.isPending} disabled={!exam.is_published}>
              Giao đề
            </Button>
          </form>
        </CardContent>
      </Card>

      <Card>
        <CardContent className="space-y-2 p-4">
          <h3 className="font-bold text-slate-900">Các lần đã giao</h3>
          {(assignments.data ?? []).length === 0 && <p className="text-sm text-slate-500">Chưa giao đề này.</p>}
          {(assignments.data ?? []).map((a) => (
            <div key={a.id} className="rounded-lg border border-slate-200 p-2 text-sm">
              <div className="flex items-center justify-between gap-2">
                <p className="font-semibold text-slate-900">{a.title}</p>
                <button
                  type="button"
                  className="text-xs font-semibold text-indigo-600 hover:underline"
                  onClick={() => toggleMutation.mutate({ id: a.id, published: !a.is_published })}
                >
                  {a.is_published ? 'Tạm ẩn' : 'Hiện lại'}
                </button>
              </div>
              <p className="text-xs text-slate-500">
                {a.target_class_name === '__CA_NHAN__'
                  ? 'Từng học sinh'
                  : a.target_class_name
                    ? `Lớp ${a.target_class_name}`
                    : 'Toàn trường'}{' '}
                · giao {formatDateTime(a.created_at)}
                {a.due_at ? ` · hạn ${formatDateTime(a.due_at)}` : ''}
              </p>
              <p className="mt-1 text-xs">
                <Badge tone="green">{a.completed}/{a.submissions} đã làm</Badge>{' '}
                {!a.is_published && <Badge tone="slate">Đang ẩn</Badge>}
              </p>
            </div>
          ))}
        </CardContent>
      </Card>
    </div>
  );
}
