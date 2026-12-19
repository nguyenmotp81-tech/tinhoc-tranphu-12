import { useMemo, useState } from 'react';
import { Badge } from '@/components/ui/Badge';
import { Button } from '@/components/ui/Button';
import { Modal } from '@/components/ui/Modal';
import { Select } from '@/components/ui/Select';
import { Skeleton } from '@/components/ui/Skeleton';
import { useToast } from '@/components/ui/useToast';
import { EXAM_SECTION_LABELS } from '@/features/exams/examLabels';
import type { ExamSection } from '@/features/exams/services/examService';
import type { CmsTopicWithLessons } from '@/features/teacher/cms/services/cmsService';
import { useBankQuestions } from '@/features/teacher/question-bank/hooks/useQuestionBank';
import { COGNITIVE_LEVEL_LABELS, TOPIC_TRACK_LABELS } from '@/lib/constants';
import { getErrorMessage } from '@/lib/utils';
import { useAddExamQuestions } from '../hooks/useTeacherExams';
import type { ExamItem } from '../services/teacherExamService';

interface BankPickerModalProps {
  open: boolean;
  examId: string;
  section: ExamSection;
  items: ExamItem[];
  topics: CmsTopicWithLessons[];
  onClose: () => void;
}

const PAGE_SIZE = 20;

export function BankPickerModal({ open, examId, section, items, topics, onClose }: BankPickerModalProps) {
  const { toast } = useToast();
  const addMutation = useAddExamQuestions();
  const [topicId, setTopicId] = useState('');
  const [search, setSearch] = useState('');
  const [page, setPage] = useState(0);
  const [picked, setPicked] = useState<string[]>([]);

  const questionType = section === 'part1_mcq' ? 'mcq' : 'true_false_group';
  const wantedTrack = section === 'part2_cs' ? 'cs' : section === 'part2_ict' ? 'ict' : 'common';

  const { data, isLoading } = useBankQuestions({
    topicId: topicId || null,
    lessonId: null,
    cognitiveLevel: null,
    questionType,
    status: 'active',
    search,
    page,
    pageSize: PAGE_SIZE,
  });

  const inExam = useMemo(() => new Set(items.map((i) => i.question_id)), [items]);
  const nextOrder = Math.max(0, ...items.filter((i) => i.section === section).map((i) => i.order_index)) + 1;
  const topicMap = useMemo(() => new Map(topics.map((t) => [t.id, t])), [topics]);

  const toggle = (id: string) =>
    setPicked((p) => (p.includes(id) ? p.filter((x) => x !== id) : [...p, id]));

  const handleAdd = async () => {
    try {
      await addMutation.mutateAsync({
        examId,
        items: picked.map((qid, i) => ({
          question_id: qid,
          section,
          order_index: nextOrder + i,
          points: section === 'part1_mcq' ? 0.25 : 1,
        })),
      });
      toast({ variant: 'success', title: `Đã thêm ${picked.length} câu vào ${EXAM_SECTION_LABELS[section]}` });
      setPicked([]);
      onClose();
    } catch (err) {
      toast({ variant: 'error', title: 'Không thêm được câu hỏi', description: getErrorMessage(err) });
    }
  };

  const total = data?.total ?? 0;

  return (
    <Modal
      open={open}
      onClose={onClose}
      title={`Chọn câu từ ngân hàng – ${EXAM_SECTION_LABELS[section]}`}
      description={`Câu mới được đánh số tiếp từ câu ${nextOrder}. Nên chọn câu thuộc ${TOPIC_TRACK_LABELS[wantedTrack]}.`}
      maxWidthClass="max-w-3xl"
    >
      <div className="space-y-3">
        <div className="grid gap-2 sm:grid-cols-2">
          <Select
            value={topicId}
            onChange={(e) => {
              setTopicId(e.target.value);
              setPage(0);
            }}
            aria-label="Chủ đề"
          >
            <option value="">Mọi chủ đề</option>
            {topics.map((t) => (
              <option key={t.id} value={t.id}>
                {t.code} – {t.title}
              </option>
            ))}
          </Select>
          <input
            value={search}
            onChange={(e) => {
              setSearch(e.target.value);
              setPage(0);
            }}
            placeholder="Tìm theo nội dung…"
            className="rounded-xl border border-slate-300 px-3.5 py-2.5 text-sm"
          />
        </div>

        <div className="max-h-[50vh] space-y-1.5 overflow-y-auto">
          {isLoading ? (
            <Skeleton className="h-40" />
          ) : (
            (data?.rows ?? []).map((q) => {
              const used = inExam.has(q.id);
              const topic = topicMap.get(q.topic_id);
              const mismatch = q.track !== wantedTrack;
              return (
                <label
                  key={q.id}
                  className={`flex cursor-pointer items-start gap-2 rounded-lg border p-2 text-sm ${
                    used ? 'opacity-50' : picked.includes(q.id) ? 'border-indigo-500 bg-indigo-50' : 'border-slate-200'
                  }`}
                >
                  <input
                    type="checkbox"
                    disabled={used}
                    checked={picked.includes(q.id)}
                    onChange={() => toggle(q.id)}
                    className="mt-1"
                  />
                  <div className="min-w-0 flex-1">
                    <p className="line-clamp-2 text-slate-800">{q.content_md.replace(/[#>*`]/g, '').slice(0, 220)}</p>
                    <div className="mt-1 flex flex-wrap gap-1">
                      {topic && <Badge tone="slate">{topic.code}</Badge>}
                      <Badge tone="blue">{COGNITIVE_LEVEL_LABELS[q.cognitive_level]}</Badge>
                      <Badge tone={mismatch ? 'rose' : 'green'}>{TOPIC_TRACK_LABELS[q.track]}</Badge>
                      {used && <Badge tone="gold">Đã có trong đề</Badge>}
                    </div>
                  </div>
                </label>
              );
            })
          )}
        </div>

        <div className="flex flex-wrap items-center justify-between gap-2 border-t border-slate-100 pt-3 text-xs text-slate-500">
          <div className="flex items-center gap-2">
            <Button size="sm" variant="outline" disabled={page === 0} onClick={() => setPage((p) => p - 1)}>
              Trước
            </Button>
            <span>
              Trang {page + 1}/{Math.max(1, Math.ceil(total / PAGE_SIZE))} · {total} câu
            </span>
            <Button
              size="sm"
              variant="outline"
              disabled={(page + 1) * PAGE_SIZE >= total}
              onClick={() => setPage((p) => p + 1)}
            >
              Sau
            </Button>
          </div>
          <Button disabled={picked.length === 0} isLoading={addMutation.isPending} onClick={() => void handleAdd()}>
            Thêm {picked.length} câu đã chọn
          </Button>
        </div>
      </div>
    </Modal>
  );
}
