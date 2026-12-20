import { Archive, ArrowLeft, CheckCircle2, EyeOff, FilePlus2, Library, Pencil, Sparkles, Trash2, Upload } from 'lucide-react';
import { useQueryClient } from '@tanstack/react-query';
import { useState } from 'react';
import { Link, useParams } from 'react-router-dom';
import { ErrorState } from '@/components/common/ErrorState';
import { MarkdownRenderer } from '@/components/common/MarkdownRenderer';
import { OptionText } from '@/components/common/OptionText';
import { Badge } from '@/components/ui/Badge';
import { Button } from '@/components/ui/Button';
import { Card, CardContent } from '@/components/ui/Card';
import { Skeleton } from '@/components/ui/Skeleton';
import { useToast } from '@/components/ui/useToast';
import { EXAM_SECTION_LABELS, EXAM_TYPE_LABELS, formatScore } from '@/features/exams/examLabels';
import type { ExamSection } from '@/features/exams/services/examService';
import { useCmsTopicsWithLessons } from '@/features/teacher/cms/hooks/useCms';
import { QuestionEditorModal } from '@/features/teacher/question-bank/components/QuestionEditorModal';
import type { BankQuestion } from '@/features/teacher/question-bank/services/questionBankService';
import { getErrorMessage } from '@/lib/utils';
import type { McqAnswer, TrueFalseAnswer } from '@/types/domain';
import { AiExamImportModal } from '../components/AiExamImportModal';
import { BankPickerModal } from '../components/BankPickerModal';
import { ExamAssignTab } from '../components/ExamAssignTab';
import { ExamFormModal } from '../components/ExamFormModal';
import { ExamImportModal } from '../components/ExamImportModal';
import { ExamResultsTab } from '../components/ExamResultsTab';
import {
  useAddExamQuestions,
  useExamItems,
  usePublishExam,
  useRemoveExamQuestion,
  useSetExamArchived,
  useTeacherExams,
  useUnpublishExam,
} from '../hooks/useTeacherExams';
import type { PublishResult } from '../services/teacherExamService';

const SECTIONS: ExamSection[] = ['part1_mcq', 'part2_common', 'part2_cs', 'part2_ict'];
const STANDARD: Record<ExamSection, number> = { part1_mcq: 24, part2_common: 2, part2_cs: 2, part2_ict: 2 };

type Tab = 'questions' | 'assign' | 'results';

function answerText(type: string, answer: unknown): string {
  if (!answer) return 'Chưa có đáp án';
  if (type === 'mcq') return `Đáp án: ${(answer as McqAnswer).answer}`;
  const tf = answer as TrueFalseAnswer;
  return `Đáp án: ${(['a', 'b', 'c', 'd'] as const).map((k) => `${k}) ${tf[k] ? 'Đ' : 'S'}`).join('  ')}`;
}

export function TeacherExamDetailPage() {
  const { examId = '' } = useParams<{ examId: string }>();
  const { toast } = useToast();
  const exams = useTeacherExams();
  const items = useExamItems(examId);
  const topics = useCmsTopicsWithLessons();
  const publishMutation = usePublishExam();
  const unpublishMutation = useUnpublishExam();
  const archiveMutation = useSetExamArchived();
  const removeMutation = useRemoveExamQuestion();
  const addMutation = useAddExamQuestions();

  const [tab, setTab] = useState<Tab>('questions');
  const [editing, setEditing] = useState(false);
  const [pickerSection, setPickerSection] = useState<ExamSection | null>(null);
  const [newSection, setNewSection] = useState<ExamSection | null>(null);
  const [editQuestion, setEditQuestion] = useState<BankQuestion | null>(null);
  const queryClient = useQueryClient();
  const [importing, setImporting] = useState(false);
  const [aiImporting, setAiImporting] = useState(false);
  const [publishErrors, setPublishErrors] = useState<PublishResult['errors']>([]);

  const exam = exams.data?.find((e) => e.id === examId);
  const list = items.data ?? [];

  if (exams.isLoading) return <Skeleton className="h-96" />;
  if (exams.error) return <ErrorState message={getErrorMessage(exams.error)} onRetry={() => void exams.refetch()} />;
  if (!exam) return <ErrorState message="Không tìm thấy đề thi." />;

  const locked = exam.is_published;

  const handlePublish = async () => {
    try {
      const r = await publishMutation.mutateAsync(exam.id);
      if (r.ok) {
        setPublishErrors([]);
        toast({ variant: 'success', title: 'Đã xuất bản đề', description: 'Học sinh đã thấy đề trong mục Chinh phục đề thi.' });
      } else {
        setPublishErrors(r.errors ?? []);
        toast({ variant: 'error', title: 'Đề chưa đạt yêu cầu để xuất bản', description: 'Xem danh sách lỗi bên dưới.' });
      }
    } catch (err) {
      toast({ variant: 'error', title: 'Không xuất bản được', description: getErrorMessage(err) });
    }
  };

  const handleNewQuestionSaved = (questionId: string) => {
    if (!newSection) return;
    const next = Math.max(0, ...list.filter((i) => i.section === newSection).map((i) => i.order_index)) + 1;
    addMutation.mutate(
      {
        examId: exam.id,
        items: [{ question_id: questionId, section: newSection, order_index: next, points: newSection === 'part1_mcq' ? 0.25 : 1 }],
      },
      {
        onError: (err) =>
          toast({ variant: 'error', title: 'Đã lưu câu vào ngân hàng nhưng chưa thêm được vào đề', description: getErrorMessage(err) }),
      },
    );
  };

  return (
    <div className="space-y-5">
      <Link to="/teacher/exams" className="inline-flex items-center gap-1 text-sm font-semibold text-indigo-600 hover:underline">
        <ArrowLeft className="h-4 w-4" /> Danh sách đề
      </Link>

      <Card>
        <CardContent className="flex flex-wrap items-start justify-between gap-3 p-4">
          <div className="min-w-0">
            <div className="flex flex-wrap gap-1.5">
              <Badge tone={exam.exam_type === 'official' ? 'rose' : exam.exam_type === 'sample' ? 'indigo' : 'gold'}>
                {EXAM_TYPE_LABELS[exam.exam_type]}
              </Badge>
              {exam.is_archived ? (
                <Badge tone="slate">Lưu trữ</Badge>
              ) : exam.is_published ? (
                <Badge tone="green">Đã xuất bản</Badge>
              ) : (
                <Badge tone="gold">Bản nháp</Badge>
              )}
            </div>
            <h1 className="mt-1 text-xl font-extrabold text-slate-900">{exam.title}</h1>
            <p className="text-xs text-slate-500">
              Nguồn: {exam.source}
              {exam.exam_year ? ` · ${exam.exam_year}` : ''} · {exam.duration_minutes} phút · thang {formatScore(exam.total_score)}
            </p>
          </div>
          <div className="flex flex-wrap gap-2">
            {!locked && (
              <Button size="sm" variant="outline" leftIcon={<Pencil className="h-4 w-4" />} onClick={() => setEditing(true)}>
                Sửa thông tin
              </Button>
            )}
            {exam.is_published ? (
              <Button
                size="sm"
                variant="outline"
                leftIcon={<EyeOff className="h-4 w-4" />}
                isLoading={unpublishMutation.isPending}
                onClick={() => unpublishMutation.mutate(exam.id)}
              >
                Gỡ xuất bản
              </Button>
            ) : (
              !exam.is_archived && (
                <Button size="sm" leftIcon={<CheckCircle2 className="h-4 w-4" />} isLoading={publishMutation.isPending} onClick={() => void handlePublish()}>
                  Kiểm tra & xuất bản
                </Button>
              )
            )}
            <Button
              size="sm"
              variant="ghost"
              leftIcon={<Archive className="h-4 w-4" />}
              onClick={() => archiveMutation.mutate({ examId: exam.id, archived: !exam.is_archived })}
            >
              {exam.is_archived ? 'Bỏ lưu trữ' : 'Lưu trữ'}
            </Button>
          </div>
        </CardContent>
      </Card>

      {publishErrors && publishErrors.length > 0 && (
        <Card className="border-rose-300">
          <CardContent className="space-y-1 p-3 text-sm text-rose-800">
            <p className="font-bold">Cần sửa trước khi xuất bản:</p>
            <ul className="list-disc pl-5">
              {publishErrors.map((e, i) => (
                <li key={`${e.code}-${i}`}>
                  {e.message}
                  {e.section ? ` (${EXAM_SECTION_LABELS[e.section as ExamSection] ?? e.section})` : ''}
                </li>
              ))}
            </ul>
          </CardContent>
        </Card>
      )}

      <div className="flex gap-1.5">
        {(
          [
            ['questions', `Câu hỏi & đáp án (${list.length})`],
            ['assign', 'Giao đề'],
            ['results', 'Theo dõi kết quả'],
          ] as [Tab, string][]
        ).map(([k, label]) => (
          <button
            key={k}
            type="button"
            onClick={() => setTab(k)}
            className={`cursor-pointer rounded-xl px-3 py-2 text-xs font-semibold ${
              tab === k ? 'bg-indigo-600 text-white' : 'bg-white text-slate-600 ring-1 ring-slate-200'
            }`}
          >
            {label}
          </button>
        ))}
      </div>

      {tab === 'questions' && (
        <div className="space-y-4">
          {locked ? (
            <p className="rounded-xl bg-amber-50 p-3 text-xs text-amber-800">
              Đề đang xuất bản nên không sửa được danh sách câu. Gỡ xuất bản để chỉnh (đề đã có học sinh làm thì không sửa được
              nữa, hãy tạo đề mới).
            </p>
          ) : (
            <div className="flex flex-wrap gap-2">
              <Button size="sm" variant="outline" leftIcon={<Upload className="h-4 w-4" />} onClick={() => setImporting(true)}>
                Tải đề từ Excel/CSV
              </Button>
              <Button size="sm" leftIcon={<Sparkles className="h-4 w-4" />} onClick={() => setAiImporting(true)}>
                Tải đề Word/PDF
              </Button>
              <p className="self-center text-xs text-slate-500">
                Cấu trúc chuẩn Bộ: 24 câu Phần I (0,25đ) + 2 câu Phần II chung + 2 câu KHMT + 2 câu THƯD (1đ/câu).
              </p>
            </div>
          )}
          {items.isLoading ? (
            <Skeleton className="h-64" />
          ) : (
            SECTIONS.map((sec) => {
              const secItems = list.filter((i) => i.section === sec);
              return (
                <Card key={sec}>
                  <CardContent className="space-y-2 p-4">
                    <div className="flex flex-wrap items-center justify-between gap-2">
                      <p className="font-bold text-slate-900">
                        {EXAM_SECTION_LABELS[sec]}{' '}
                        <span className={secItems.length === STANDARD[sec] ? 'text-emerald-600' : 'text-amber-600'}>
                          ({secItems.length}/{STANDARD[sec]} câu ·{' '}
                          {formatScore(secItems.reduce((s, i) => s + i.points, 0))} điểm)
                        </span>
                      </p>
                      {!locked && (
                        <div className="flex gap-1.5">
                          <Button size="sm" variant="outline" leftIcon={<Library className="h-4 w-4" />} onClick={() => setPickerSection(sec)}>
                            Chọn từ ngân hàng
                          </Button>
                          <Button size="sm" variant="outline" leftIcon={<FilePlus2 className="h-4 w-4" />} onClick={() => setNewSection(sec)}>
                            Soạn câu mới
                          </Button>
                        </div>
                      )}
                    </div>
                    {secItems.map((i) => (
                      <details key={i.question_id} className="rounded-lg border border-slate-200 p-2 text-sm">
                        <summary className="flex cursor-pointer items-center gap-2">
                          <span className="font-bold text-indigo-700">Câu {i.order_index}</span>
                          <span className="line-clamp-1 flex-1 text-slate-700">
                            {i.question.content_md.replace(/[#>*`]/g, '').slice(0, 140)}
                          </span>
                          <span className="text-xs text-slate-500">{formatScore(i.points)}đ</span>
                          {!i.key && <Badge tone="rose">Thiếu đáp án</Badge>}
                          {!locked && (
                            <button
                              type="button"
                              title="Sửa nội dung, chủ đề, mức độ, đáp án"
                              onClick={(e) => {
                                e.preventDefault();
                                setEditQuestion({ ...i.question, question_keys: i.key });
                              }}
                              className="cursor-pointer rounded p-1 text-slate-400 hover:bg-indigo-50 hover:text-indigo-600"
                            >
                              <Pencil className="h-4 w-4" />
                            </button>
                          )}
                          {!locked && (
                            <button
                              type="button"
                              title="Bỏ câu khỏi đề"
                              onClick={(e) => {
                                e.preventDefault();
                                removeMutation.mutate(
                                  { examId: exam.id, questionId: i.question_id },
                                  { onError: (err) => toast({ variant: 'error', title: 'Không bỏ được câu', description: getErrorMessage(err) }) },
                                );
                              }}
                              className="cursor-pointer rounded p-1 text-slate-400 hover:bg-rose-50 hover:text-rose-600"
                            >
                              <Trash2 className="h-4 w-4" />
                            </button>
                          )}
                        </summary>
                        <div className="mt-2 space-y-2 border-t border-slate-100 pt-2">
                          <MarkdownRenderer preserveLineBreaks content={i.question.content_md} className="text-sm" />
                          <ul className="text-xs text-slate-700">
                            {(i.question.options as unknown as { key: string; text: string }[]).map((o) => (
                              <li key={o.key}>
                                <b>{o.key}.</b> <OptionText text={o.text} />
                              </li>
                            ))}
                          </ul>
                          <p className="text-xs font-semibold text-emerald-700">
                            {answerText(i.question.question_type, i.key?.correct_answer)}
                          </p>
                        </div>
                      </details>
                    ))}
                  </CardContent>
                </Card>
              );
            })
          )}
        </div>
      )}

      {tab === 'assign' && <ExamAssignTab exam={exam} />}
      {tab === 'results' && <ExamResultsTab exam={exam} />}

      <ExamFormModal open={editing} exam={exam} onClose={() => setEditing(false)} />
      {pickerSection && (
        <BankPickerModal
          open
          examId={exam.id}
          section={pickerSection}
          items={list}
          topics={topics.data ?? []}
          onClose={() => setPickerSection(null)}
        />
      )}
      <QuestionEditorModal
        open={Boolean(newSection)}
        question={null}
        topics={topics.data ?? []}
        defaultTopicId={null}
        onClose={() => setNewSection(null)}
        onSaved={handleNewQuestionSaved}
      />
      {editQuestion && (
        <QuestionEditorModal
          open
          question={editQuestion}
          topics={topics.data ?? []}
          defaultTopicId={null}
          onClose={() => setEditQuestion(null)}
          onSaved={() => void queryClient.invalidateQueries({ queryKey: ['teacher-exam-items', exam.id] })}
        />
      )}
      <ExamImportModal open={importing} examId={exam.id} onClose={() => setImporting(false)} />
      {aiImporting && (
        <AiExamImportModal open examId={exam.id} topics={topics.data ?? []} onClose={() => setAiImporting(false)} />
      )}
    </div>
  );
}
