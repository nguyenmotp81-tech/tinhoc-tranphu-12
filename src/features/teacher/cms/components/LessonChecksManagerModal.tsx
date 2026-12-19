import { Plus, Trash2 } from 'lucide-react';
import { useState, type FormEvent } from 'react';
import { Badge } from '@/components/ui/Badge';
import { Button } from '@/components/ui/Button';
import { Input } from '@/components/ui/Input';
import { Modal } from '@/components/ui/Modal';
import { Select } from '@/components/ui/Select';
import { Skeleton } from '@/components/ui/Skeleton';
import { useToast } from '@/components/ui/useToast';
import { useAuth } from '@/features/auth/hooks/useAuth';
import { COGNITIVE_LEVEL_LABELS } from '@/lib/constants';
import { getErrorMessage } from '@/lib/utils';
import type {
  CognitiveLevel,
  LessonRow,
  McqAnswer,
  McqOption,
  QuestionType,
  TopicTrack,
  TrueFalseAnswer,
  TrueFalseOption,
} from '@/types/domain';
import {
  useCmsLessonChecks,
  useCreateLessonCheckQuestion,
  useRemoveCheckQuestion,
} from '../hooks/useCms';

interface LessonChecksManagerModalProps {
  lesson: LessonRow | null;
  topicTrack: TopicTrack;
  onClose: () => void;
}

export function LessonChecksManagerModal({
  lesson,
  topicTrack,
  onClose,
}: LessonChecksManagerModalProps) {
  const { user } = useAuth();
  const { toast } = useToast();
  const { data: questions, isLoading } = useCmsLessonChecks(lesson?.id ?? null);
  const createMutation = useCreateLessonCheckQuestion();
  const removeMutation = useRemoveCheckQuestion(lesson?.id ?? null);

  const [questionType, setQuestionType] = useState<QuestionType>('mcq');
  const [cognitiveLevel, setCognitiveLevel] = useState<CognitiveLevel>('biet');
  const [contentMd, setContentMd] = useState('');
  const [explanationMd, setExplanationMd] = useState('');

  // MCQ state
  const [optA, setOptA] = useState('');
  const [optB, setOptB] = useState('');
  const [optC, setOptC] = useState('');
  const [optD, setOptD] = useState('');
  const [mcqCorrect, setMcqCorrect] = useState<McqOption['key']>('A');

  // True/False state
  const [tfA, setTfA] = useState('');
  const [tfB, setTfB] = useState('');
  const [tfC, setTfC] = useState('');
  const [tfD, setTfD] = useState('');
  const [tfCorrect, setTfCorrect] = useState<Record<'a' | 'b' | 'c' | 'd', boolean>>({
    a: true,
    b: false,
    c: true,
    d: false,
  });

  const resetForm = () => {
    setContentMd('');
    setExplanationMd('');
    setOptA('');
    setOptB('');
    setOptC('');
    setOptD('');
    setTfA('');
    setTfB('');
    setTfC('');
    setTfD('');
  };

  const handleCreate = async (e: FormEvent) => {
    e.preventDefault();
    if (!lesson || !user) return;
    if (contentMd.trim().length < 5) {
      toast({ variant: 'error', title: 'Vui lòng nhập nội dung câu hỏi.' });
      return;
    }

    try {
      if (questionType === 'mcq') {
        if (!optA.trim() || !optB.trim() || !optC.trim() || !optD.trim()) {
          toast({ variant: 'error', title: 'Cần nhập đầy đủ 4 phương án A, B, C, D.' });
          return;
        }
        const options: McqOption[] = [
          { key: 'A', text: optA.trim() },
          { key: 'B', text: optB.trim() },
          { key: 'C', text: optC.trim() },
          { key: 'D', text: optD.trim() },
        ];
        const correctAnswer: McqAnswer = { answer: mcqCorrect };
        await createMutation.mutateAsync({
          topic_id: lesson.topic_id,
          lesson_id: lesson.id,
          track: topicTrack,
          question_type: 'mcq',
          cognitive_level: cognitiveLevel,
          content_md: contentMd,
          options,
          correct_answer: correctAnswer,
          explanation_md: explanationMd,
          created_by: user.id,
        });
      } else {
        if (!tfA.trim() || !tfB.trim() || !tfC.trim() || !tfD.trim()) {
          toast({ variant: 'error', title: 'Cần nhập đầy đủ 4 phát biểu a, b, c, d.' });
          return;
        }
        const options: TrueFalseOption[] = [
          { key: 'a', text: tfA.trim() },
          { key: 'b', text: tfB.trim() },
          { key: 'c', text: tfC.trim() },
          { key: 'd', text: tfD.trim() },
        ];
        const correctAnswer: TrueFalseAnswer = { ...tfCorrect };
        await createMutation.mutateAsync({
          topic_id: lesson.topic_id,
          lesson_id: lesson.id,
          track: topicTrack,
          question_type: 'true_false_group',
          cognitive_level: cognitiveLevel,
          content_md: contentMd,
          options,
          correct_answer: correctAnswer,
          explanation_md: explanationMd,
          created_by: user.id,
        });
      }

      toast({ variant: 'success', title: 'Đã thêm câu hỏi kiểm tra nhanh' });
      resetForm();
    } catch (err) {
      toast({
        variant: 'error',
        title: 'Không thể tạo câu hỏi',
        description: getErrorMessage(err),
      });
    }
  };

  const handleRemove = async (questionId: string) => {
    try {
      const outcome = await removeMutation.mutateAsync(questionId);
      toast({
        variant: 'info',
        title:
          outcome === 'archived'
            ? 'Đã lưu trữ câu hỏi (do đã có học sinh làm bài)'
            : 'Đã xóa câu hỏi kiểm tra',
      });
    } catch (err) {
      toast({
        variant: 'error',
        title: 'Không thể xóa câu hỏi',
        description: getErrorMessage(err),
      });
    }
  };

  return (
    <Modal
      open={Boolean(lesson)}
      onClose={onClose}
      title="Quản lý câu hỏi tự kiểm tra cuối bài"
      description={lesson ? `Bài học: ${lesson.title}` : undefined}
      maxWidthClass="max-w-3xl"
    >
      <div className="space-y-6">
        {/* Danh sách câu hỏi hiện có */}
        <div className="space-y-2.5">
          <h3 className="text-sm font-bold text-slate-900">
            Câu hỏi hiện có ({questions?.length ?? 0})
          </h3>
          {isLoading ? (
            <Skeleton className="h-20 w-full" />
          ) : !questions || questions.length === 0 ? (
            <p className="rounded-xl border border-dashed border-slate-300 p-4 text-xs text-slate-500">
              Bài học này chưa có câu hỏi kiểm tra nhanh. Hãy thêm 2–5 câu để học sinh tự đánh giá sau khi đọc bài.
            </p>
          ) : (
            <div className="space-y-2">
              {questions.map((q, idx) => (
                <div
                  key={q.id}
                  className="flex items-start justify-between gap-3 rounded-xl border border-slate-200 bg-slate-50/70 p-3 text-xs"
                >
                  <div className="min-w-0 space-y-1">
                    <div className="flex flex-wrap items-center gap-1.5">
                      <Badge tone="indigo">Câu {idx + 1}</Badge>
                      <Badge tone="blue">{COGNITIVE_LEVEL_LABELS[q.cognitive_level]}</Badge>
                      <Badge tone="slate">
                        {q.question_type === 'mcq' ? 'Trắc nghiệm 4 chọn' : 'Đúng/Sai 4 ý'}
                      </Badge>
                    </div>
                    <p className="line-clamp-2 font-medium text-slate-800">{q.content_md}</p>
                  </div>
                  <button
                    type="button"
                    onClick={() => void handleRemove(q.id)}
                    className="rounded-lg p-1.5 text-slate-400 hover:bg-rose-50 hover:text-rose-600 cursor-pointer"
                    title="Xóa hoặc lưu trữ câu hỏi"
                  >
                    <Trash2 className="h-4 w-4" />
                  </button>
                </div>
              ))}
            </div>
          )}
        </div>

        {/* Form thêm câu hỏi mới */}
        <form
          onSubmit={(e) => void handleCreate(e)}
          className="space-y-4 rounded-2xl border border-indigo-100 bg-indigo-50/30 p-4"
        >
          <h3 className="text-sm font-bold text-indigo-950">Thêm câu hỏi mới</h3>

          <div className="grid gap-3 sm:grid-cols-2">
            <Select
              label="Định dạng câu hỏi"
              value={questionType}
              onChange={(e) => setQuestionType(e.target.value as QuestionType)}
            >
              <option value="mcq">Trắc nghiệm nhiều lựa chọn (A, B, C, D)</option>
              <option value="true_false_group">Trắc nghiệm Đúng / Sai (4 ý a, b, c, d)</option>
            </Select>

            <Select
              label="Mức độ nhận thức"
              value={cognitiveLevel}
              onChange={(e) => setCognitiveLevel(e.target.value as CognitiveLevel)}
            >
              <option value="biet">Nhận biết</option>
              <option value="hieu">Thông hiểu</option>
              <option value="van_dung">Vận dụng</option>
            </Select>
          </div>

          <div>
            <label className="mb-1 block text-sm font-medium text-slate-700">
              Nội dung câu hỏi (hỗ trợ Markdown &amp; đoạn mã)
            </label>
            <textarea
              rows={3}
              value={contentMd}
              onChange={(e) => setContentMd(e.target.value)}
              placeholder="Nhập đề câu hỏi..."
              className="w-full rounded-xl border border-slate-300 bg-white p-3 text-sm focus:border-indigo-500 focus:outline-none"
            />
          </div>

          {questionType === 'mcq' ? (
            <div className="space-y-2.5">
              <div className="grid gap-2.5 sm:grid-cols-2">
                <Input label="Phương án A" value={optA} onChange={(e) => setOptA(e.target.value)} />
                <Input label="Phương án B" value={optB} onChange={(e) => setOptB(e.target.value)} />
                <Input label="Phương án C" value={optC} onChange={(e) => setOptC(e.target.value)} />
                <Input label="Phương án D" value={optD} onChange={(e) => setOptD(e.target.value)} />
              </div>
              <Select
                label="Đáp án đúng"
                value={mcqCorrect}
                onChange={(e) => setMcqCorrect(e.target.value as McqOption['key'])}
              >
                <option value="A">Đáp án A</option>
                <option value="B">Đáp án B</option>
                <option value="C">Đáp án C</option>
                <option value="D">Đáp án D</option>
              </Select>
            </div>
          ) : (
            <div className="space-y-2.5">
              {(
                [
                  ['a', tfA, setTfA],
                  ['b', tfB, setTfB],
                  ['c', tfC, setTfC],
                  ['d', tfD, setTfD],
                ] as const
              ).map(([key, val, setter]) => (
                <div key={key} className="grid items-end gap-2 sm:grid-cols-12">
                  <div className="sm:col-span-9">
                    <Input
                      label={`Phát biểu ${key})`}
                      value={val}
                      onChange={(e) => setter(e.target.value)}
                    />
                  </div>
                  <div className="sm:col-span-3">
                    <Select
                      label="Đáp án"
                      value={tfCorrect[key] ? 'true' : 'false'}
                      onChange={(e) =>
                        setTfCorrect((prev) => ({
                          ...prev,
                          [key]: e.target.value === 'true',
                        }))
                      }
                    >
                      <option value="true">Đúng</option>
                      <option value="false">Sai</option>
                    </Select>
                  </div>
                </div>
              ))}
            </div>
          )}

          <div>
            <label className="mb-1 block text-sm font-medium text-slate-700">
              Lời giải chi tiết (hiển thị sau khi học sinh kiểm tra)
            </label>
            <textarea
              rows={2}
              value={explanationMd}
              onChange={(e) => setExplanationMd(e.target.value)}
              placeholder="Giải thích rõ vì sao đáp án đúng..."
              className="w-full rounded-xl border border-slate-300 bg-white p-3 text-sm focus:border-indigo-500 focus:outline-none"
            />
          </div>

          <div className="flex justify-end">
            <Button
              type="submit"
              variant="primary"
              size="sm"
              isLoading={createMutation.isPending}
              leftIcon={<Plus className="h-4 w-4" />}
            >
              Lưu câu hỏi kiểm tra
            </Button>
          </div>
        </form>
      </div>
    </Modal>
  );
}
