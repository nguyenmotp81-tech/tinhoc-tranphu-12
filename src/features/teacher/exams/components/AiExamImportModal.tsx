import { AlertTriangle, Download, FileText, Sparkles, Trash2, Upload } from 'lucide-react';
import { useState } from 'react';
import { MarkdownRenderer } from '@/components/common/MarkdownRenderer';
import { Badge } from '@/components/ui/Badge';
import { Button } from '@/components/ui/Button';
import { Modal } from '@/components/ui/Modal';
import { useToast } from '@/components/ui/useToast';
import { EXAM_SECTION_SHORT } from '@/features/exams/examLabels';
import type { ExamSection } from '@/features/exams/services/examService';
import type { CmsTopicWithLessons } from '@/features/teacher/cms/services/cmsService';
import { COGNITIVE_LEVEL_LABELS } from '@/lib/constants';
import { getErrorMessage } from '@/lib/utils';
import type { CognitiveLevel, McqOption, TrueFalseOption } from '@/types/domain';
import { useImportExamQuestions } from '../hooks/useTeacherExams';
import { classifyWithAi, parseExamWithAi, type AiParsedQuestion, type AiParseResult } from '../services/aiExamParse';
import { parseWordExamFile } from '../services/wordExamParse';
import type { ExamImportRow } from '../services/teacherExamService';

interface AiExamImportModalProps {
  open: boolean;
  examId: string;
  topics: CmsTopicWithLessons[];
  onClose: () => void;
}

type Draft = AiParsedQuestion & { key: number; removed: boolean };

const SECTIONS: ExamSection[] = ['part1_mcq', 'part2_common', 'part2_cs', 'part2_ict'];
const MCQ_KEYS = ['A', 'B', 'C', 'D'] as const;
const TF_KEYS = ['a', 'b', 'c', 'd'] as const;
const CLASSIFY_BATCH = 8;
const CLASSIFY_PARALLEL = 3;
const field = 'w-full rounded-lg border border-slate-300 px-2 py-1.5 text-xs';

function problems(q: Draft): string[] {
  const list: string[] = [];
  if (q.content_md.trim().length < 5) list.push('Thiếu nội dung câu hỏi');
  if (q.options.length !== 4 || q.options.some((o) => !o.trim())) list.push('Cần đủ 4 phương án/ý');
  if (q.section === 'part1_mcq') {
    if (!q.mcq_answer) list.push('Chưa có đáp án');
  } else if (q.tf_answers.length !== 4 || q.tf_answers.some((v) => v === null)) {
    list.push('Chưa đủ đáp án Đúng/Sai cho 4 ý');
  }
  if (!Number.isInteger(q.order_index) || q.order_index < 1) list.push('Số thứ tự không hợp lệ');
  return list;
}

const TF_LABEL = (v: boolean | null) => (v === null ? '?' : v ? 'Đ' : 'S');

/** Đáp án AI tự giải khác đáp án đang chọn (chỉ so khi AI có kết quả đầy đủ). */
function aiDisagrees(q: Draft): string | null {
  if (q.section === 'part1_mcq') {
    if (!q.ai_mcq_answer || !q.mcq_answer || q.ai_mcq_answer === q.mcq_answer) return null;
    return q.ai_mcq_answer;
  }
  const ai = q.ai_tf_answers ?? [];
  if (ai.length !== 4 || ai.some((v) => v === null)) return null;
  if (q.tf_answers.length === 4 && q.tf_answers.every((v, i) => v === ai[i])) return null;
  if (q.tf_answers.some((v) => v === null)) return null;
  return ai.map(TF_LABEL).join(' ');
}

function needsReview(q: Draft): boolean {
  return problems(q).length > 0 || q.answer_source !== 'document' || aiDisagrees(q) !== null;
}

function toImportRow(q: Draft, row: number): ExamImportRow {
  const isMcq = q.section === 'part1_mcq';
  return {
    row,
    section: q.section,
    order_index: q.order_index,
    points: null,
    topic_code: q.topic_code,
    lesson_slug: null,
    cognitive_level: q.cognitive_level,
    content_md: q.content_md.trim(),
    options: isMcq
      ? MCQ_KEYS.map<McqOption>((key, i) => ({ key, text: q.options[i].trim() }))
      : TF_KEYS.map<TrueFalseOption>((key, i) => ({ key, text: q.options[i].trim() })),
    correct_answer: isMcq
      ? { answer: q.mcq_answer as McqOption['key'] }
      : { a: q.tf_answers[0]!, b: q.tf_answers[1]!, c: q.tf_answers[2]!, d: q.tf_answers[3]! },
    explanation_md: q.explanation_md.trim(),
  };
}

export function AiExamImportModal({ open, examId, topics, onClose }: AiExamImportModalProps) {
  const { toast } = useToast();
  const importMutation = useImportExamQuestions();
  const [fileName, setFileName] = useState('');
  const [parsing, setParsing] = useState(false);
  const [meta, setMeta] = useState<AiParseResult['exam'] | null>(null);
  const [warnings, setWarnings] = useState<string[]>([]);
  const [drafts, setDrafts] = useState<Draft[]>([]);
  const [editing, setEditing] = useState<number | null>(null);
  const [mode, setMode] = useState<'word' | 'ai'>('word');
  const [defaultTopic, setDefaultTopic] = useState(topics[0]?.code ?? '');

  const active = drafts.filter((d) => !d.removed);
  const blocked = active.filter((d) => problems(d).length > 0);
  const aiAnswers = active.filter((d) => d.answer_source === 'ai_inferred').length;
  const disagreeCount = active.filter((d) => aiDisagrees(d) !== null).length;
  const reviewCount = active.filter(needsReview).length;
  const [onlyReview, setOnlyReview] = useState(false);
  const [classifying, setClassifying] = useState(false);
  const [classifyProgress, setClassifyProgress] = useState<{ done: number; total: number } | null>(null);
  const visible = onlyReview ? drafts.filter((d) => !d.removed && needsReview(d)) : drafts;

  const handleClassify = async () => {
    setClassifying(true);
    const items = active.map((d) => ({ index: d.key, section: d.section, content_md: d.content_md, options: d.options }));
    // Chia nhỏ để mỗi lần gọi AI xong nhanh (Edge Function giới hạn ~150 giây/lần).
    const batches: (typeof items)[] = [];
    for (let i = 0; i < items.length; i += CLASSIFY_BATCH) batches.push(items.slice(i, i + CLASSIFY_BATCH));
    setClassifyProgress({ done: 0, total: items.length });
    try {
      const results: Awaited<ReturnType<typeof classifyWithAi>> = [];
      const failures: string[] = [];
      let next = 0;
      const worker = async () => {
        while (next < batches.length) {
          const batch = batches[next++];
          try {
            results.push(...(await classifyWithAi(batch)));
          } catch (err) {
            failures.push(getErrorMessage(err));
          }
          setClassifyProgress((p) => (p ? { ...p, done: p.done + batch.length } : p));
        }
      };
      await Promise.all(Array.from({ length: Math.min(CLASSIFY_PARALLEL, batches.length) }, worker));
      if (results.length === 0) throw new Error(failures[0] ?? 'AI không trả về kết quả.');
      const byKey = new Map(results.map((r) => [r.index, r]));
      let filled = 0;
      setDrafts((list) =>
        list.map((d) => {
          const r = byKey.get(d.key);
          if (!r) return d;
          const isMcq = d.section === 'part1_mcq';
          const aiTf = [0, 1, 2, 3].map((k) => r.tf_answers[k] ?? null);
          const next: Draft = {
            ...d,
            topic_code: r.topic_code || d.topic_code,
            cognitive_level: r.cognitive_level || d.cognitive_level,
            ai_mcq_answer: isMcq ? r.mcq_answer : '',
            ai_tf_answers: isMcq ? [] : aiTf,
            explanation_md: d.explanation_md.trim() ? d.explanation_md : r.explanation_md,
          };
          const hasAnswer = isMcq ? !!d.mcq_answer : d.tf_answers.length === 4 && d.tf_answers.every((v) => v !== null);
          const aiComplete = isMcq ? !!r.mcq_answer : aiTf.every((v) => v !== null);
          if (!hasAnswer && aiComplete) {
            filled++;
            if (isMcq) next.mcq_answer = r.mcq_answer;
            else next.tf_answers = aiTf;
            next.answer_source = 'ai_inferred';
          }
          return next;
        }),
      );
      toast({
        variant: failures.length ? 'error' : 'success',
        title: `AI đã phân loại ${results.length}/${items.length} câu`,
        description: failures.length
          ? `Một số câu chưa xử lý được (${failures[0]}). Bấm lại nút để AI làm tiếp các câu còn thiếu.`
          : `Điền đáp án cho ${filled} câu còn thiếu. Bấm "Chỉ xem câu cần kiểm tra" để rà lại.`,
      });
    } catch (err) {
      toast({ variant: 'error', title: 'AI phân loại thất bại', description: getErrorMessage(err) });
    } finally {
      setClassifying(false);
      setClassifyProgress(null);
    }
  };

  const update = (key: number, patch: Partial<Draft>) =>
    setDrafts((list) => list.map((d) => (d.key === key ? { ...d, ...patch } : d)));

  const handleFile = async (file: File | undefined) => {
    if (!file) return;
    setFileName(file.name);
    setParsing(true);
    setDrafts([]);
    try {
      const result = mode === 'word' ? await parseWordExamFile(file, defaultTopic) : await parseExamWithAi(file);
      setMeta(result.exam);
      setWarnings(result.warnings);
      setDrafts(
        result.questions.map((q, i) => ({
          ...q,
          options: [0, 1, 2, 3].map((k) => q.options[k] ?? ''),
          tf_answers: q.section === 'part1_mcq' ? [] : [0, 1, 2, 3].map((k) => q.tf_answers[k] ?? null),
          key: i,
          removed: false,
        })),
      );
      toast({
        variant: result.questions.length ? 'success' : 'error',
        title: `${mode === 'word' ? 'Đã tách' : 'AI đã nhận dạng'} ${result.questions.length} câu`,
        description: result.questions.length
          ? 'Bấm "AI phân loại chủ đề, mức độ & giải đáp án" để AI giải các câu chưa có đáp án, rồi kiểm tra trước khi lưu.'
          : result.warnings[0],
      });
    } catch (err) {
      toast({ variant: 'error', title: 'Nhận dạng thất bại', description: getErrorMessage(err) });
    } finally {
      setParsing(false);
    }
  };

  const handleSave = async () => {
    try {
      const rows = active.map((d, i) => toImportRow(d, i + 1));
      const results = await importMutation.mutateAsync({ examId, rows });
      const failed = results.filter((r) => !r.ok);
      if (failed.length === 0) {
        toast({ variant: 'success', title: `Đã lưu ${results.length} câu vào đề` });
        setDrafts([]);
        onClose();
        return;
      }
      // Giữ lại các câu lỗi để sửa tiếp
      const failedRows = new Set(failed.map((f) => f.row));
      setDrafts(active.filter((_d, i) => failedRows.has(i + 1)));
      toast({
        variant: 'info',
        title: `Đã lưu ${results.length - failed.length}/${results.length} câu`,
        description: failed.map((f) => `Câu ${f.row}: ${f.message ?? 'lỗi'}`).join(' · '),
      });
    } catch (err) {
      toast({ variant: 'error', title: 'Không lưu được', description: getErrorMessage(err) });
    }
  };

  return (
    <Modal open={open} onClose={onClose} title="Tải đề Word/PDF – tự nhận dạng câu hỏi" maxWidthClass="max-w-4xl">
      <div className="space-y-3 text-sm">
        <div className="grid grid-cols-2 gap-2">
          {(
            [
              ['word', FileText, 'Word theo mẫu', 'Miễn phí, không dùng AI'],
              ['ai', Sparkles, 'AI nhận dạng (Gemini)', 'PDF, đề scan, đề không theo mẫu'],
            ] as const
          ).map(([key, Icon, label, hint]) => (
            <button
              key={key}
              type="button"
              disabled={parsing}
              onClick={() => setMode(key)}
              className={`cursor-pointer rounded-xl border p-3 text-left ${mode === key ? 'border-indigo-500 bg-indigo-50' : 'border-slate-200 hover:border-indigo-300'}`}
            >
              <span className="flex items-center gap-1.5 font-semibold text-slate-800">
                <Icon className="h-4 w-4 text-indigo-600" /> {label}
              </span>
              <span className="text-xs text-slate-500">{hint}</span>
            </button>
          ))}
        </div>

        {mode === 'word' ? (
          <div className="space-y-2 rounded-xl bg-emerald-50 p-3 text-xs text-emerald-900">
            <p>
              Soạn đề trong Word (.docx) theo mẫu: mỗi câu bắt đầu bằng <b>“Câu 1.”</b>, phương án <b>A. B. C. D.</b> (Phần I) hoặc{' '}
              <b>a) b) c) d)</b> (Phần II), dòng tiêu đề <b>PHẦN I / PHẦN II</b>, nhánh <b>“Khoa học máy tính” / “Tin học ứng dụng”</b>. Đáp án
              ghi ở bảng <b>ĐÁP ÁN</b> cuối đề, dòng <b>“Đáp án: B”</b> trong câu, hoặc dấu <b>*</b> trước phương án đúng. Hình ảnh không được đọc.
            </p>
            <div className="flex flex-wrap items-center gap-2">
              <a
                href="/templates/mau-de-thi-word.docx"
                download
                className="inline-flex items-center gap-1 rounded-lg bg-white px-2 py-1 font-semibold text-emerald-700 ring-1 ring-emerald-200 hover:bg-emerald-100"
              >
                <Download className="h-3.5 w-3.5" /> Tải tệp Word mẫu
              </a>
              <label className="flex items-center gap-1">
                Chủ đề mặc định:
                <select
                  className="rounded-lg border border-emerald-200 bg-white px-2 py-1 text-xs"
                  value={defaultTopic}
                  onChange={(e) => setDefaultTopic(e.target.value)}
                >
                  {topics.map((t) => (
                    <option key={t.id} value={t.code}>{t.code} – {t.title}</option>
                  ))}
                </select>
              </label>
            </div>
          </div>
        ) : (
          <div className="rounded-xl bg-indigo-50 p-3 text-xs text-indigo-900">
            <p>
              Chọn tệp đề <b>.pdf</b> hoặc <b>.docx</b>. AI (Google Gemini, gói miễn phí) sẽ tách câu hỏi, phương án, đáp án và gợi ý chủ đề.
              Câu đề không ghi đáp án sẽ được AI tự giải và đánh dấu <b>“AI tự giải”</b> — thầy cô cần kiểm tra lại. Gói miễn phí giới hạn số lượt
              mỗi ngày; nội dung đề có thể được Google dùng để cải thiện AI.
            </p>
          </div>
        )}

        <label className="flex cursor-pointer items-center justify-center gap-2 rounded-xl border-2 border-dashed border-slate-300 p-4 text-slate-600 hover:border-indigo-400">
          {parsing ? <Sparkles className="h-4 w-4 animate-pulse text-indigo-600" /> : <Upload className="h-4 w-4" />}
          {parsing
            ? mode === 'ai'
              ? `AI đang đọc ${fileName}… (có thể mất 1–3 phút)`
              : `Đang tách câu trong ${fileName}…`
            : fileName || (mode === 'ai' ? 'Chọn tệp .pdf hoặc .docx' : 'Chọn tệp Word .docx')}
          <input
            type="file"
            accept={mode === 'ai' ? '.docx,.pdf' : '.docx'}
            className="hidden"
            disabled={parsing}
            onChange={(e) => {
              void handleFile(e.target.files?.[0]);
              e.target.value = '';
            }}
          />
        </label>

        {meta && drafts.length > 0 && (
          <div className="space-y-1 text-xs text-slate-600">
            <p>
              Đề đọc được: <b>{meta.title || '(không có tên)'}</b>
              {meta.year ? ` · ${meta.year}` : ''}
              {meta.source ? ` · ${meta.source}` : ''}
            </p>
            <p>
              <Badge tone="green">{active.length} câu</Badge>{' '}
              {aiAnswers > 0 && <Badge tone="gold">{aiAnswers} câu AI tự giải</Badge>}{' '}
              {disagreeCount > 0 && <Badge tone="rose">{disagreeCount} câu AI giải khác đề</Badge>}{' '}
              {blocked.length > 0 && <Badge tone="rose">{blocked.length} câu cần sửa</Badge>}
            </p>
            <div className="flex flex-wrap items-center gap-2">
              <Button
                size="sm"
                leftIcon={<Sparkles className="h-4 w-4" />}
                isLoading={classifying}
                disabled={parsing || active.length === 0}
                onClick={() => void handleClassify()}
              >
                {classifyProgress
                  ? `AI đang giải ${classifyProgress.done}/${classifyProgress.total} câu…`
                  : 'AI phân loại chủ đề, mức độ & giải đáp án'}
              </Button>
              <label className="flex cursor-pointer items-center gap-1">
                <input type="checkbox" checked={onlyReview} onChange={(e) => setOnlyReview(e.target.checked)} />
                Chỉ xem câu cần kiểm tra ({reviewCount})
              </label>
            </div>
            <p className="text-[11px] text-slate-500">
              AI sẽ tự chọn chủ đề, mức độ, giải từng câu và điền đáp án cho câu còn thiếu. Câu đã có đáp án trong đề được giữ nguyên;
              nếu AI giải ra khác, câu đó được đánh dấu để thầy cô xem và chọn. Mọi đáp án đều sửa được ở nút <b>Sửa</b>.
            </p>
            <label className="flex items-center gap-1">
              Gán chủ đề cho tất cả câu:
              <select
                className="rounded-lg border border-slate-300 px-2 py-1 text-xs"
                value=""
                onChange={(e) => {
                  const code = e.target.value;
                  if (code) setDrafts((list) => list.map((d) => ({ ...d, topic_code: code })));
                }}
              >
                <option value="">— chọn —</option>
                {topics.map((t) => (
                  <option key={t.id} value={t.code}>{t.code} – {t.title}</option>
                ))}
              </select>
            </label>
            {warnings.map((w) => (
              <p key={w} className="flex items-center gap-1 text-amber-700">
                <AlertTriangle className="h-3.5 w-3.5" /> {w}
              </p>
            ))}
          </div>
        )}

        {drafts.length > 0 && (
          <div className="max-h-[55vh] space-y-2 overflow-y-auto pr-1">
            {onlyReview && visible.length === 0 && (
              <p className="rounded-xl bg-emerald-50 p-3 text-center text-xs text-emerald-800">Không còn câu nào cần kiểm tra.</p>
            )}
            {visible.map((d) => {
              const errs = problems(d);
              const disagree = aiDisagrees(d);
              const isMcq = d.section === 'part1_mcq';
              return (
                <div
                  key={d.key}
                  className={`rounded-xl border p-3 ${d.removed ? 'opacity-40' : errs.length ? 'border-rose-300' : 'border-slate-200'}`}
                >
                  <div className="flex flex-wrap items-center gap-1.5">
                    <Badge tone="indigo">{EXAM_SECTION_SHORT[d.section]} · Câu {d.order_index}</Badge>
                    <Badge tone="slate">{d.topic_code}</Badge>
                    {d.answer_source === 'ai_inferred' && (
                      <span className="inline-flex items-center gap-1">
                        <Badge tone="gold">AI tự giải – cần kiểm tra</Badge>
                        <button
                          type="button"
                          className="cursor-pointer text-[11px] font-semibold text-emerald-700 underline"
                          onClick={() => update(d.key, { answer_source: 'document' })}
                        >
                          Đã kiểm tra, đúng
                        </button>
                      </span>
                    )}
                    {d.answer_source === 'missing' && <Badge tone="rose">Chưa có đáp án</Badge>}
                    {disagree && (
                      <span className="inline-flex items-center gap-1">
                        <Badge tone="rose">AI giải: {disagree} (khác đáp án đang chọn)</Badge>
                        <button
                          type="button"
                          className="cursor-pointer text-[11px] font-semibold text-indigo-600 underline"
                          onClick={() =>
                            update(
                              d.key,
                              isMcq
                                ? { mcq_answer: d.ai_mcq_answer ?? '', answer_source: 'ai_inferred' }
                                : { tf_answers: [...(d.ai_tf_answers ?? [])], answer_source: 'ai_inferred' },
                            )
                          }
                        >
                          Dùng đáp án AI
                        </button>
                        <button
                          type="button"
                          className="cursor-pointer text-[11px] text-slate-500 underline"
                          onClick={() => update(d.key, { ai_mcq_answer: '', ai_tf_answers: [] })}
                        >
                          Giữ đáp án đề
                        </button>
                      </span>
                    )}
                    <Badge tone="slate">{COGNITIVE_LEVEL_LABELS[d.cognitive_level]}</Badge>
                    {errs.map((e) => (
                      <Badge key={e} tone="rose">{e}</Badge>
                    ))}
                    <div className="ml-auto flex gap-1">
                      <Button size="sm" variant="ghost" onClick={() => setEditing(editing === d.key ? null : d.key)}>
                        {editing === d.key ? 'Đóng' : 'Sửa'}
                      </Button>
                      <button
                        type="button"
                        title={d.removed ? 'Giữ lại câu này' : 'Bỏ câu này'}
                        onClick={() => update(d.key, { removed: !d.removed })}
                        className="cursor-pointer rounded p-1 text-slate-400 hover:bg-rose-50 hover:text-rose-600"
                      >
                        <Trash2 className="h-4 w-4" />
                      </button>
                    </div>
                  </div>
                  {d.note && <p className="mt-1 text-[11px] text-amber-700">Ghi chú AI: {d.note}</p>}

                  {editing === d.key ? (
                    <div className="mt-2 grid gap-2">
                      <div className="grid grid-cols-2 gap-2 sm:grid-cols-4">
                        <select
                          aria-label="Phần thi"
                          className={field}
                          value={d.section}
                          onChange={(e) => {
                            const section = e.target.value as ExamSection;
                            update(d.key, {
                              section,
                              tf_answers: section === 'part1_mcq' ? [] : d.tf_answers.length === 4 ? d.tf_answers : [null, null, null, null],
                              mcq_answer: section === 'part1_mcq' ? d.mcq_answer : '',
                            });
                          }}
                        >
                          {SECTIONS.map((s) => (
                            <option key={s} value={s}>{EXAM_SECTION_SHORT[s]}</option>
                          ))}
                        </select>
                        <input
                          aria-label="Số thứ tự"
                          className={field}
                          inputMode="numeric"
                          value={d.order_index}
                          onChange={(e) => update(d.key, { order_index: Number.parseInt(e.target.value, 10) || 0 })}
                        />
                        <select
                          aria-label="Chủ đề"
                          className={field}
                          value={d.topic_code}
                          onChange={(e) => update(d.key, { topic_code: e.target.value })}
                        >
                          {topics.map((t) => (
                            <option key={t.id} value={t.code}>{t.code} – {t.title}</option>
                          ))}
                        </select>
                        <select
                          aria-label="Mức độ"
                          className={field}
                          value={d.cognitive_level}
                          onChange={(e) => update(d.key, { cognitive_level: e.target.value as CognitiveLevel })}
                        >
                          {(Object.keys(COGNITIVE_LEVEL_LABELS) as CognitiveLevel[]).map((l) => (
                            <option key={l} value={l}>{COGNITIVE_LEVEL_LABELS[l]}</option>
                          ))}
                        </select>
                      </div>
                      <textarea
                        aria-label="Nội dung câu hỏi"
                        rows={5}
                        className={`${field} font-mono`}
                        value={d.content_md}
                        onChange={(e) => update(d.key, { content_md: e.target.value })}
                      />
                      {[0, 1, 2, 3].map((i) => (
                        <div key={i} className="flex items-center gap-2">
                          <span className="w-5 text-xs font-bold">{isMcq ? MCQ_KEYS[i] : TF_KEYS[i]}</span>
                          <input
                            aria-label={`Phương án ${i + 1}`}
                            className={field}
                            value={d.options[i]}
                            onChange={(e) => {
                              const options = [...d.options];
                              options[i] = e.target.value;
                              update(d.key, { options });
                            }}
                          />
                          {isMcq ? (
                            <input
                              type="radio"
                              name={`ans-${d.key}`}
                              aria-label={`Đáp án ${MCQ_KEYS[i]}`}
                              checked={d.mcq_answer === MCQ_KEYS[i]}
                              onChange={() => update(d.key, { mcq_answer: MCQ_KEYS[i], answer_source: 'document', ai_mcq_answer: '' })}
                            />
                          ) : (
                            <select
                              aria-label={`Đáp án ý ${TF_KEYS[i]}`}
                              className="rounded-lg border border-slate-300 px-1 py-1 text-xs"
                              value={d.tf_answers[i] === null ? '' : d.tf_answers[i] ? 'true' : 'false'}
                              onChange={(e) => {
                                const tf = [...d.tf_answers];
                                tf[i] = e.target.value === '' ? null : e.target.value === 'true';
                                update(d.key, { tf_answers: tf, answer_source: 'document', ai_tf_answers: [] });
                              }}
                            >
                              <option value="">?</option>
                              <option value="true">Đúng</option>
                              <option value="false">Sai</option>
                            </select>
                          )}
                        </div>
                      ))}
                      <textarea
                        aria-label="Lời giải"
                        rows={2}
                        placeholder="Lời giải"
                        className={field}
                        value={d.explanation_md}
                        onChange={(e) => update(d.key, { explanation_md: e.target.value })}
                      />
                    </div>
                  ) : (
                    <div className="mt-2 space-y-1">
                      <MarkdownRenderer content={d.content_md} className="text-sm" />
                      <ul className="text-xs text-slate-700">
                        {d.options.map((o, i) => {
                          const correct = isMcq ? d.mcq_answer === MCQ_KEYS[i] : null;
                          return (
                            <li key={i} className={correct ? 'font-bold text-emerald-700' : ''}>
                              <b>{isMcq ? MCQ_KEYS[i] : TF_KEYS[i]}.</b> {o}
                              {!isMcq && (
                                <span className="ml-1 font-semibold">
                                  → {d.tf_answers[i] === null ? '?' : d.tf_answers[i] ? 'Đúng' : 'Sai'}
                                </span>
                              )}
                            </li>
                          );
                        })}
                      </ul>
                    </div>
                  )}
                </div>
              );
            })}
          </div>
        )}

        <div className="flex flex-wrap items-center justify-end gap-2 border-t border-slate-100 pt-3">
          {blocked.length > 0 && <span className="text-xs text-rose-600">Sửa hoặc bỏ {blocked.length} câu lỗi để lưu.</span>}
          <Button variant="outline" onClick={onClose}>Đóng</Button>
          <Button
            disabled={active.length === 0 || blocked.length > 0 || parsing}
            isLoading={importMutation.isPending}
            onClick={() => void handleSave()}
          >
            Lưu {active.length} câu vào đề
          </Button>
        </div>
      </div>
    </Modal>
  );
}
