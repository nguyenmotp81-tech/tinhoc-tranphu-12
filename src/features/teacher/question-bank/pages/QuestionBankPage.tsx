import { Archive, ArchiveRestore, Database, Pencil, Plus, Upload } from 'lucide-react';
import { useMemo, useState } from 'react';
import { EmptyState } from '@/components/common/EmptyState';
import { ErrorState } from '@/components/common/ErrorState';
import { MarkdownRenderer } from '@/components/common/MarkdownRenderer';
import { OptionText } from '@/components/common/OptionText';
import { Badge } from '@/components/ui/Badge';
import { Button } from '@/components/ui/Button';
import { Card, CardContent } from '@/components/ui/Card';
import { Skeleton } from '@/components/ui/Skeleton';
import { useToast } from '@/components/ui/useToast';
import { useCmsTopicsWithLessons } from '@/features/teacher/cms/hooks/useCms';
import { COGNITIVE_LEVEL_LABELS } from '@/lib/constants';
import { getErrorMessage } from '@/lib/utils';
import type {
  CognitiveLevel,
  McqAnswer,
  QuestionType,
  TrueFalseAnswer,
} from '@/types/domain';
import { QuestionEditorModal } from '../components/QuestionEditorModal';
import { QuestionImportModal } from '../components/QuestionImportModal';
import { useBankQuestions, useSetQuestionArchived } from '../hooks/useQuestionBank';
import type { BankFilters, BankQuestion } from '../services/questionBankService';

const PAGE_SIZE = 20;

function answerLabel(q: BankQuestion): string {
  const key = q.question_keys?.correct_answer;
  if (!key) return 'Chưa có đáp án';
  if (q.question_type === 'mcq') return `Đáp án ${(key as unknown as McqAnswer).answer}`;
  const tf = key as unknown as TrueFalseAnswer;
  return (['a', 'b', 'c', 'd'] as const).map((k) => `${k}:${tf[k] ? 'Đ' : 'S'}`).join(' ');
}

export function QuestionBankPage() {
  const { toast } = useToast();
  const { data: topics, isLoading: topicsLoading } = useCmsTopicsWithLessons();
  const [filters, setFilters] = useState<BankFilters>({
    topicId: null,
    lessonId: null,
    cognitiveLevel: null,
    questionType: null,
    status: 'active',
    search: '',
    page: 0,
    pageSize: PAGE_SIZE,
  });
  const [searchInput, setSearchInput] = useState('');
  const [editing, setEditing] = useState<BankQuestion | null>(null);
  const [editorOpen, setEditorOpen] = useState(false);
  const [importOpen, setImportOpen] = useState(false);
  const [expandedId, setExpandedId] = useState<string | null>(null);

  const { data, isLoading, isFetching, error, refetch } = useBankQuestions(filters);
  const archiveMutation = useSetQuestionArchived();

  const topicList = useMemo(() => topics ?? [], [topics]);
  const topicById = useMemo(() => new Map(topicList.map((t) => [t.id, t])), [topicList]);
  const lessonById = useMemo(
    () => new Map(topicList.flatMap((t) => t.lessons.map((l) => [l.id, l] as const))),
    [topicList],
  );
  const lessonsOfTopic = filters.topicId ? (topicById.get(filters.topicId)?.lessons ?? []) : [];
  const totalPages = Math.max(1, Math.ceil((data?.total ?? 0) / PAGE_SIZE));

  const update = (patch: Partial<BankFilters>) =>
    setFilters((prev) => ({ ...prev, page: 0, ...patch }));

  const handleArchive = async (q: BankQuestion, archived: boolean) => {
    try {
      await archiveMutation.mutateAsync({ id: q.id, archived });
      toast({
        variant: 'info',
        title: archived ? 'Đã lưu trữ câu hỏi (ẩn khỏi luyện tập)' : 'Đã khôi phục câu hỏi',
      });
    } catch (err) {
      toast({ variant: 'error', title: 'Không thể cập nhật', description: getErrorMessage(err) });
    }
  };

  const selectClass =
    'rounded-lg border border-slate-200 bg-white px-2.5 py-2 text-xs font-semibold text-slate-700';

  return (
    <div className="space-y-6">
      <div className="flex flex-col justify-between gap-3 sm:flex-row sm:items-center">
        <div>
          <h1 className="flex items-center gap-2 text-2xl font-extrabold text-slate-900">
            <Database className="h-6 w-6 text-indigo-600" />
            Ngân hàng câu hỏi
          </h1>
          <p className="mt-1 text-sm text-slate-500">
            Quản lý câu hỏi theo chủ đề, bài học và mức độ. Đáp án lưu riêng ở máy chủ, học sinh chỉ
            thấy sau khi nộp.
          </p>
        </div>
        <div className="flex flex-wrap gap-2">
          <Button
            variant="outline"
            leftIcon={<Upload className="h-4 w-4" />}
            onClick={() => setImportOpen(true)}
          >
            Nhập Excel/CSV
          </Button>
          <Button
            leftIcon={<Plus className="h-4 w-4" />}
            disabled={topicsLoading}
            onClick={() => {
              setEditing(null);
              setEditorOpen(true);
            }}
          >
            Thêm câu hỏi
          </Button>
        </div>
      </div>

      <Card>
        <CardContent className="flex flex-wrap items-center gap-2 p-3">
          <select
            aria-label="Lọc chủ đề"
            className={selectClass}
            value={filters.topicId ?? ''}
            onChange={(e) => update({ topicId: e.target.value || null, lessonId: null })}
          >
            <option value="">Tất cả chủ đề</option>
            {topicList.map((t) => (
              <option key={t.id} value={t.id}>
                {t.code} — {t.title}
              </option>
            ))}
          </select>
          <select
            aria-label="Lọc bài học"
            className={selectClass}
            value={filters.lessonId ?? ''}
            disabled={!filters.topicId}
            onChange={(e) => update({ lessonId: e.target.value || null })}
          >
            <option value="">Mọi bài học</option>
            {lessonsOfTopic.map((l) => (
              <option key={l.id} value={l.id}>
                {l.title}
              </option>
            ))}
          </select>
          <select
            aria-label="Lọc mức độ"
            className={selectClass}
            value={filters.cognitiveLevel ?? ''}
            onChange={(e) =>
              update({ cognitiveLevel: (e.target.value || null) as CognitiveLevel | null })
            }
          >
            <option value="">Mọi mức độ</option>
            <option value="biet">Biết</option>
            <option value="hieu">Hiểu</option>
            <option value="van_dung">Vận dụng</option>
          </select>
          <select
            aria-label="Lọc dạng câu"
            className={selectClass}
            value={filters.questionType ?? ''}
            onChange={(e) => update({ questionType: (e.target.value || null) as QuestionType | null })}
          >
            <option value="">Mọi dạng câu</option>
            <option value="mcq">Trắc nghiệm</option>
            <option value="true_false_group">Đúng/Sai</option>
          </select>
          <select
            aria-label="Lọc trạng thái"
            className={selectClass}
            value={filters.status}
            onChange={(e) => update({ status: e.target.value as BankFilters['status'] })}
          >
            <option value="active">Đang xuất bản</option>
            <option value="draft">Bản nháp</option>
            <option value="archived">Đã lưu trữ</option>
          </select>
          <form
            className="flex flex-1 gap-2"
            onSubmit={(e) => {
              e.preventDefault();
              update({ search: searchInput });
            }}
          >
            <input
              value={searchInput}
              onChange={(e) => setSearchInput(e.target.value)}
              placeholder="Tìm theo nội dung…"
              className="min-w-40 flex-1 rounded-lg border border-slate-200 px-2.5 py-2 text-xs"
            />
            <Button type="submit" size="sm" variant="secondary">
              Tìm
            </Button>
          </form>
        </CardContent>
      </Card>

      {isLoading ? (
        <Skeleton className="h-64 w-full" />
      ) : error ? (
        <ErrorState message={getErrorMessage(error)} onRetry={() => void refetch()} />
      ) : !data || data.rows.length === 0 ? (
        <EmptyState
          icon={<Database className="h-6 w-6" />}
          title="Không có câu hỏi phù hợp"
          description="Hãy đổi bộ lọc hoặc thêm câu hỏi mới."
        />
      ) : (
        <div className="space-y-2.5">
          <p className="text-xs text-slate-500">
            {data.total} câu hỏi {isFetching ? '· đang tải…' : ''}
          </p>
          {data.rows.map((q) => {
            const topic = topicById.get(q.topic_id);
            const lesson = q.lesson_id ? lessonById.get(q.lesson_id) : undefined;
            const expanded = expandedId === q.id;
            return (
              <Card key={q.id}>
                <CardContent className="space-y-2 p-3.5">
                  <div className="flex flex-wrap items-start justify-between gap-2">
                    <div className="flex flex-wrap items-center gap-1.5">
                      <Badge tone="blue">{topic?.code ?? '—'}</Badge>
                      <Badge tone="slate">{COGNITIVE_LEVEL_LABELS[q.cognitive_level]}</Badge>
                      <Badge tone={q.question_type === 'mcq' ? 'indigo' : 'gold'}>
                        {q.question_type === 'mcq' ? 'Trắc nghiệm' : 'Đúng/Sai'}
                      </Badge>
                      <Badge tone={q.question_keys ? 'green' : 'rose'}>{answerLabel(q)}</Badge>
                      {lesson ? (
                        <span className="text-[11px] text-slate-500">Bài: {lesson.title}</span>
                      ) : (
                        <span className="text-[11px] text-amber-700">Chưa gắn bài học</span>
                      )}
                    </div>
                    <div className="flex gap-1.5">
                      <Button
                        size="sm"
                        variant="ghost"
                        leftIcon={<Pencil className="h-3.5 w-3.5" />}
                        onClick={() => {
                          setEditing(q);
                          setEditorOpen(true);
                        }}
                      >
                        Sửa
                      </Button>
                      {q.is_archived ? (
                        <Button
                          size="sm"
                          variant="ghost"
                          leftIcon={<ArchiveRestore className="h-3.5 w-3.5" />}
                          onClick={() => void handleArchive(q, false)}
                        >
                          Khôi phục
                        </Button>
                      ) : (
                        <Button
                          size="sm"
                          variant="ghost"
                          leftIcon={<Archive className="h-3.5 w-3.5" />}
                          onClick={() => void handleArchive(q, true)}
                        >
                          Lưu trữ
                        </Button>
                      )}
                    </div>
                  </div>
                  <button
                    type="button"
                    className="block w-full cursor-pointer text-left"
                    onClick={() => setExpandedId(expanded ? null : q.id)}
                  >
                    {expanded ? (
                      <div className="space-y-2">
                        <MarkdownRenderer preserveLineBreaks content={q.content_md} className="text-sm" />
                        <ul className="space-y-0.5 text-sm text-slate-700">
                          {(q.options as unknown as Array<{ key: string; text: string }>).map(
                            (o) => (
                              <li key={o.key}>
                                <b>{o.key}.</b> <OptionText text={o.text} />
                              </li>
                            ),
                          )}
                        </ul>
                        {q.question_keys?.explanation_md && (
                          <div className="rounded-lg bg-emerald-50 p-2.5">
                            <MarkdownRenderer
                              content={q.question_keys.explanation_md}
                              className="text-sm"
                            />
                          </div>
                        )}
                      </div>
                    ) : (
                      <p className="line-clamp-2 text-sm text-slate-700">
                        {q.content_md.replace(/```[a-z]*\n?/g, '').replace(/\s+/g, ' ')}
                      </p>
                    )}
                  </button>
                </CardContent>
              </Card>
            );
          })}

          <div className="flex items-center justify-center gap-2 pt-2">
            <Button
              size="sm"
              variant="outline"
              disabled={filters.page === 0}
              onClick={() => setFilters((p) => ({ ...p, page: p.page - 1 }))}
            >
              Trang trước
            </Button>
            <span className="text-xs text-slate-600">
              Trang {filters.page + 1}/{totalPages}
            </span>
            <Button
              size="sm"
              variant="outline"
              disabled={filters.page + 1 >= totalPages}
              onClick={() => setFilters((p) => ({ ...p, page: p.page + 1 }))}
            >
              Trang sau
            </Button>
          </div>
        </div>
      )}

      <QuestionEditorModal
        open={editorOpen}
        question={editing}
        topics={topicList}
        defaultTopicId={filters.topicId}
        onClose={() => setEditorOpen(false)}
      />
      <QuestionImportModal open={importOpen} onClose={() => setImportOpen(false)} />
    </div>
  );
}
