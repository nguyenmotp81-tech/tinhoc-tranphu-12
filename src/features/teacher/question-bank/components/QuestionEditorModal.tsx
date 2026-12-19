import { useEffect, useState, type FormEvent } from 'react';
import { MarkdownRenderer } from '@/components/common/MarkdownRenderer';
import { Button } from '@/components/ui/Button';
import { Modal } from '@/components/ui/Modal';
import { Select } from '@/components/ui/Select';
import { useToast } from '@/components/ui/useToast';
import { COGNITIVE_LEVEL_LABELS } from '@/lib/constants';
import { getErrorMessage } from '@/lib/utils';
import type {
  CognitiveLevel,
  McqAnswer,
  McqOption,
  QuestionType,
  TrueFalseAnswer,
  TrueFalseOption,
} from '@/types/domain';
import type { CmsTopicWithLessons } from '@/features/teacher/cms/services/cmsService';
import { useUpsertBankQuestion } from '../hooks/useQuestionBank';
import type { BankQuestion } from '../services/questionBankService';

interface QuestionEditorModalProps {
  open: boolean;
  question: BankQuestion | null;
  topics: CmsTopicWithLessons[];
  defaultTopicId: string | null;
  onClose: () => void;
  /** Gọi sau khi lưu thành công (vd: thêm ngay câu mới vào đề thi). */
  onSaved?: (questionId: string) => void;
}

const MCQ_KEYS = ['A', 'B', 'C', 'D'] as const;
const TF_KEYS = ['a', 'b', 'c', 'd'] as const;

const textareaClass =
  'w-full rounded-xl border border-slate-300 bg-white px-3.5 py-2.5 text-sm text-slate-900 focus:border-indigo-500 focus:outline-none focus:ring-2 focus:ring-indigo-100';

export function QuestionEditorModal({
  open,
  question,
  topics,
  defaultTopicId,
  onClose,
  onSaved,
}: QuestionEditorModalProps) {
  const { toast } = useToast();
  const upsert = useUpsertBankQuestion();

  const [topicId, setTopicId] = useState('');
  const [lessonId, setLessonId] = useState('');
  const [questionType, setQuestionType] = useState<QuestionType>('mcq');
  const [level, setLevel] = useState<CognitiveLevel>('biet');
  const [contentMd, setContentMd] = useState('');
  const [optionTexts, setOptionTexts] = useState<string[]>(['', '', '', '']);
  const [mcqCorrect, setMcqCorrect] = useState<McqOption['key']>('A');
  const [tfCorrect, setTfCorrect] = useState<boolean[]>([true, false, true, false]);
  const [explanationMd, setExplanationMd] = useState('');
  const [isPublished, setIsPublished] = useState(true);
  const [showPreview, setShowPreview] = useState(false);

  // Nạp dữ liệu khi mở modal
  useEffect(() => {
    if (!open) return;
    if (question) {
      setTopicId(question.topic_id);
      setLessonId(question.lesson_id ?? '');
      setQuestionType(question.question_type);
      setLevel(question.cognitive_level);
      setContentMd(question.content_md);
      const opts = (question.options as unknown as Array<{ text: string }>) ?? [];
      setOptionTexts([0, 1, 2, 3].map((i) => opts[i]?.text ?? ''));
      const key = question.question_keys?.correct_answer;
      if (question.question_type === 'mcq') {
        setMcqCorrect(((key as unknown as McqAnswer | null)?.answer ?? 'A') as McqOption['key']);
      } else {
        const tf = (key as unknown as TrueFalseAnswer | null) ?? {};
        setTfCorrect(TF_KEYS.map((k) => tf[k] === true));
      }
      setExplanationMd(question.question_keys?.explanation_md ?? '');
      setIsPublished(question.is_published);
    } else {
      setTopicId(defaultTopicId ?? topics[0]?.id ?? '');
      setLessonId('');
      setQuestionType('mcq');
      setLevel('biet');
      setContentMd('');
      setOptionTexts(['', '', '', '']);
      setMcqCorrect('A');
      setTfCorrect([true, false, true, false]);
      setExplanationMd('');
      setIsPublished(true);
    }
    setShowPreview(false);
  }, [open, question, defaultTopicId, topics]);

  const lessons = topics.find((t) => t.id === topicId)?.lessons ?? [];

  const handleSubmit = async (e: FormEvent) => {
    e.preventDefault();
    if (!topicId) {
      toast({ variant: 'error', title: 'Hãy chọn chủ đề.' });
      return;
    }
    if (contentMd.trim().length < 5) {
      toast({ variant: 'error', title: 'Nội dung câu hỏi quá ngắn.' });
      return;
    }
    if (optionTexts.some((t) => !t.trim())) {
      toast({ variant: 'error', title: 'Cần nhập đủ 4 phương án/ý.' });
      return;
    }
    if (explanationMd.trim().length < 5) {
      toast({ variant: 'error', title: 'Hãy nhập lời giải thích chi tiết để học sinh tự học.' });
      return;
    }

    const options =
      questionType === 'mcq'
        ? MCQ_KEYS.map<McqOption>((key, i) => ({ key, text: optionTexts[i].trim() }))
        : TF_KEYS.map<TrueFalseOption>((key, i) => ({ key, text: optionTexts[i].trim() }));
    const correctAnswer: McqAnswer | TrueFalseAnswer =
      questionType === 'mcq'
        ? { answer: mcqCorrect }
        : { a: tfCorrect[0], b: tfCorrect[1], c: tfCorrect[2], d: tfCorrect[3] };

    try {
      const savedId = await upsert.mutateAsync({
        id: question?.id ?? null,
        topicId,
        lessonId: lessonId || null,
        questionType,
        cognitiveLevel: level,
        contentMd,
        options,
        correctAnswer,
        explanationMd,
        isPublished,
      });
      toast({ variant: 'success', title: question ? 'Đã cập nhật câu hỏi' : 'Đã thêm câu hỏi mới' });
      onSaved?.(savedId);
      onClose();
    } catch (err) {
      toast({ variant: 'error', title: 'Không thể lưu câu hỏi', description: getErrorMessage(err) });
    }
  };

  return (
    <Modal
      open={open}
      onClose={onClose}
      title={question ? 'Sửa câu hỏi' : 'Thêm câu hỏi vào ngân hàng'}
      description="Đáp án và lời giải được lưu riêng, học sinh chỉ thấy sau khi nộp câu trả lời."
      maxWidthClass="max-w-3xl"
    >
      <form onSubmit={(e) => void handleSubmit(e)} className="space-y-4">
        <div className="grid gap-3 sm:grid-cols-2">
          <Select
            label="Chủ đề"
            value={topicId}
            onChange={(e) => {
              setTopicId(e.target.value);
              setLessonId('');
            }}
          >
            {topics.map((t) => (
              <option key={t.id} value={t.id}>
                {t.code} — {t.title}
              </option>
            ))}
          </Select>
          <Select label="Bài học liên quan" value={lessonId} onChange={(e) => setLessonId(e.target.value)}>
            <option value="">(Chưa gắn bài học)</option>
            {lessons.map((l) => (
              <option key={l.id} value={l.id}>
                {l.title}
              </option>
            ))}
          </Select>
          <Select
            label="Dạng câu hỏi"
            value={questionType}
            onChange={(e) => setQuestionType(e.target.value as QuestionType)}
          >
            <option value="mcq">Trắc nghiệm 4 lựa chọn (Phần I)</option>
            <option value="true_false_group">Đúng/Sai 4 ý (Phần II)</option>
          </Select>
          <Select
            label="Mức độ nhận thức"
            value={level}
            onChange={(e) => setLevel(e.target.value as CognitiveLevel)}
          >
            {(Object.keys(COGNITIVE_LEVEL_LABELS) as CognitiveLevel[]).map((k) => (
              <option key={k} value={k}>
                {COGNITIVE_LEVEL_LABELS[k]}
              </option>
            ))}
          </Select>
        </div>

        <div className="space-y-1.5">
          <div className="flex items-center justify-between">
            <label htmlFor="qb-content" className="text-sm font-medium text-slate-700">
              Nội dung câu hỏi (Markdown)
            </label>
            <button
              type="button"
              className="cursor-pointer text-xs font-semibold text-indigo-600 hover:underline"
              onClick={() => setShowPreview((v) => !v)}
            >
              {showPreview ? 'Ẩn xem trước' : 'Xem trước'}
            </button>
          </div>
          <textarea
            id="qb-content"
            rows={6}
            value={contentMd}
            onChange={(e) => setContentMd(e.target.value)}
            className={`${textareaClass} font-mono`}
            placeholder={'Cho đoạn chương trình:\n```python\nfor i in range(3):\n    print(i)\n```\nKết quả in ra là gì?'}
          />
          <p className="text-[11px] text-slate-500">
            Đoạn mã đặt giữa ```python … ``` (hoặc html, css, sql) để hiển thị khung mã có thanh trượt
            và được lọc vào nhóm "câu đọc hiểu mã".
          </p>
          {showPreview && (
            <div className="rounded-xl border border-slate-200 bg-slate-50 p-3">
              <MarkdownRenderer content={contentMd || '_Chưa có nội dung_'} className="text-sm" />
            </div>
          )}
        </div>

        <div className="space-y-2">
          <p className="text-sm font-medium text-slate-700">
            {questionType === 'mcq' ? 'Phương án và đáp án đúng' : 'Các ý a–d và đáp án Đúng/Sai'}
          </p>
          {[0, 1, 2, 3].map((i) => (
            <div key={i} className="flex items-center gap-2">
              <span className="w-6 text-center text-sm font-bold text-indigo-700">
                {questionType === 'mcq' ? MCQ_KEYS[i] : `${TF_KEYS[i]})`}
              </span>
              <input
                value={optionTexts[i]}
                onChange={(e) =>
                  setOptionTexts((prev) => prev.map((t, idx) => (idx === i ? e.target.value : t)))
                }
                className="flex-1 rounded-xl border border-slate-300 px-3 py-2 text-sm focus:border-indigo-500 focus:outline-none"
                aria-label={`Phương án ${i + 1}`}
              />
              {questionType === 'mcq' ? (
                <label className="flex items-center gap-1 text-xs font-semibold text-slate-700">
                  <input
                    type="radio"
                    name="mcq-correct"
                    checked={mcqCorrect === MCQ_KEYS[i]}
                    onChange={() => setMcqCorrect(MCQ_KEYS[i])}
                  />
                  Đúng
                </label>
              ) : (
                <select
                  aria-label={`Đáp án ý ${TF_KEYS[i]}`}
                  value={tfCorrect[i] ? 'true' : 'false'}
                  onChange={(e) =>
                    setTfCorrect((prev) =>
                      prev.map((v, idx) => (idx === i ? e.target.value === 'true' : v)),
                    )
                  }
                  className="rounded-lg border border-slate-300 px-2 py-1.5 text-xs font-semibold"
                >
                  <option value="true">Đúng</option>
                  <option value="false">Sai</option>
                </select>
              )}
            </div>
          ))}
        </div>

        <div className="space-y-1.5">
          <label htmlFor="qb-explain" className="text-sm font-medium text-slate-700">
            Lời giải chi tiết (Markdown)
          </label>
          <textarea
            id="qb-explain"
            rows={4}
            value={explanationMd}
            onChange={(e) => setExplanationMd(e.target.value)}
            className={textareaClass}
          />
        </div>

        <label className="flex items-center gap-2 text-sm text-slate-700">
          <input
            type="checkbox"
            checked={isPublished}
            onChange={(e) => setIsPublished(e.target.checked)}
          />
          Xuất bản cho học sinh luyện tập (bỏ chọn để lưu nháp)
        </label>

        <div className="flex justify-end gap-2 border-t border-slate-100 pt-3">
          <Button type="button" variant="outline" onClick={onClose}>
            Hủy
          </Button>
          <Button type="submit" isLoading={upsert.isPending}>
            {question ? 'Lưu thay đổi' : 'Thêm câu hỏi'}
          </Button>
        </div>
      </form>
    </Modal>
  );
}
