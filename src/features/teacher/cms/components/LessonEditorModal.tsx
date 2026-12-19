import {
  Eye,
  FilePlus2,
  ImagePlus,
  Paperclip,
  Save,
  Sparkles,
  Trash2,
} from 'lucide-react';
import { useEffect, useState, type ChangeEvent, type FormEvent } from 'react';
import { MarkdownRenderer } from '@/components/common/MarkdownRenderer';
import { Button } from '@/components/ui/Button';
import { Input } from '@/components/ui/Input';
import { Modal } from '@/components/ui/Modal';
import { useToast } from '@/components/ui/useToast';
import { useAuth } from '@/features/auth/hooks/useAuth';
import { parseLessonAttachments } from '@/features/library/services/libraryService';
import { LESSON_STRUCTURE_TEMPLATE } from '@/lib/markdown';
import { getErrorMessage } from '@/lib/utils';
import type { LessonAttachment, LessonRow } from '@/types/domain';
import { useCreateLesson, useUpdateLesson } from '../hooks/useCms';
import { uploadLessonMedia } from '../services/cmsService';

interface LessonEditorModalProps {
  open: boolean;
  onClose: () => void;
  topicId: string;
  topicTitle: string;
  nextOrderIndex: number;
  editingLesson: LessonRow | null;
}

export function LessonEditorModal({
  open,
  onClose,
  topicId,
  topicTitle,
  nextOrderIndex,
  editingLesson,
}: LessonEditorModalProps) {
  const { user } = useAuth();
  const { toast } = useToast();
  const createMutation = useCreateLesson();
  const updateMutation = useUpdateLesson();

  const [title, setTitle] = useState('');
  const [summary, setSummary] = useState('');
  const [contentMd, setContentMd] = useState('');
  const [estimatedMinutes, setEstimatedMinutes] = useState(20);
  const [xpReward, setXpReward] = useState(30);
  const [isKeyLesson, setIsKeyLesson] = useState(false);
  const [isPublished, setIsPublished] = useState(true);
  const [attachments, setAttachments] = useState<LessonAttachment[]>([]);
  const [showPreview, setShowPreview] = useState(true);
  const [uploading, setUploading] = useState(false);

  useEffect(() => {
    if (!open) return;
    if (editingLesson) {
      setTitle(editingLesson.title);
      setSummary(editingLesson.summary);
      setContentMd(editingLesson.content_md);
      setEstimatedMinutes(editingLesson.estimated_minutes);
      setXpReward(editingLesson.xp_reward);
      setIsKeyLesson(editingLesson.is_key_lesson);
      setIsPublished(editingLesson.is_published);
      setAttachments(parseLessonAttachments(editingLesson.attachments));
    } else {
      setTitle('');
      setSummary('');
      setContentMd(LESSON_STRUCTURE_TEMPLATE);
      setEstimatedMinutes(20);
      setXpReward(30);
      setIsKeyLesson(false);
      setIsPublished(true);
      setAttachments([]);
    }
  }, [open, editingLesson]);

  const handleUploadImage = async (e: ChangeEvent<HTMLInputElement>) => {
    const file = e.target.files?.[0];
    if (!file) return;
    setUploading(true);
    try {
      const uploaded = await uploadLessonMedia(file);
      const caption = file.name.replace(/\.[^.]+$/, '');
      setContentMd((prev) => `${prev}\n\n![${caption}](${uploaded.url})\n`);
      toast({
        variant: 'success',
        title: 'Đã tải ảnh & chèn vào nội dung bài học',
      });
    } catch (err) {
      toast({
        variant: 'error',
        title: 'Tải ảnh thất bại',
        description: getErrorMessage(err),
      });
    } finally {
      setUploading(false);
      e.target.value = '';
    }
  };

  const handleUploadDoc = async (e: ChangeEvent<HTMLInputElement>) => {
    const file = e.target.files?.[0];
    if (!file) return;
    setUploading(true);
    try {
      const uploaded = await uploadLessonMedia(file);
      setAttachments((prev) => [...prev, uploaded]);
      toast({
        variant: 'success',
        title: 'Đã đính kèm tài liệu vào bài học',
      });
    } catch (err) {
      toast({
        variant: 'error',
        title: 'Đính kèm tài liệu thất bại',
        description: getErrorMessage(err),
      });
    } finally {
      setUploading(false);
      e.target.value = '';
    }
  };

  const handleSubmit = async (e: FormEvent) => {
    e.preventDefault();
    if (!user) return;
    if (title.trim().length < 3) {
      toast({ variant: 'error', title: 'Tiêu đề bài học tối thiểu 3 ký tự.' });
      return;
    }
    if (contentMd.trim().length < 20) {
      toast({ variant: 'error', title: 'Nội dung bài học không được quá ngắn.' });
      return;
    }

    try {
      if (editingLesson) {
        await updateMutation.mutateAsync({
          lessonId: editingLesson.id,
          updates: {
            title: title.trim(),
            summary: summary.trim(),
            content_md: contentMd,
            estimated_minutes: Math.max(5, estimatedMinutes),
            xp_reward: Math.max(0, xpReward),
            is_key_lesson: isKeyLesson,
            is_published: isPublished,
            attachments,
          },
        });
        toast({ variant: 'success', title: 'Đã lưu cập nhật bài học' });
      } else {
        await createMutation.mutateAsync({
          topic_id: topicId,
          title: title.trim(),
          summary: summary.trim(),
          content_md: contentMd,
          estimated_minutes: Math.max(5, estimatedMinutes),
          xp_reward: Math.max(0, xpReward),
          order_index: nextOrderIndex,
          is_key_lesson: isKeyLesson,
          is_published: isPublished,
          attachments,
          created_by: user.id,
        });
        toast({ variant: 'success', title: 'Đã tạo bài học mới' });
      }
      onClose();
    } catch (err) {
      toast({
        variant: 'error',
        title: 'Lưu bài học thất bại',
        description: getErrorMessage(err),
      });
    }
  };

  const isSaving = createMutation.isPending || updateMutation.isPending;

  return (
    <Modal
      open={open}
      onClose={onClose}
      title={editingLesson ? 'Chỉnh sửa bài học' : 'Soạn bài học mới'}
      description={`Chủ đề: ${topicTitle}`}
      maxWidthClass="max-w-5xl"
    >
      <form onSubmit={(e) => void handleSubmit(e)} className="space-y-4">
        <div className="grid gap-4 sm:grid-cols-12">
          <div className="sm:col-span-8">
            <Input
              label="Tiêu đề bài học"
              placeholder="Ví dụ: Bài 1. Làm quen với Trí tuệ nhân tạo (AI)"
              value={title}
              onChange={(e) => setTitle(e.target.value)}
            />
          </div>
          <div className="sm:col-span-2">
            <Input
              label="Thời lượng (phút)"
              type="number"
              min={5}
              max={120}
              value={estimatedMinutes}
              onChange={(e) => setEstimatedMinutes(Number(e.target.value) || 15)}
            />
          </div>
          <div className="sm:col-span-2">
            <Input
              label="XP thưởng"
              type="number"
              min={0}
              max={200}
              value={xpReward}
              onChange={(e) => setXpReward(Number(e.target.value) || 0)}
            />
          </div>
        </div>

        <Input
          label="Tóm tắt ngắn gọn (hiện ở danh sách bài học)"
          placeholder="Nêu khái quát kiến thức chính học sinh sẽ đạt được..."
          value={summary}
          onChange={(e) => setSummary(e.target.value)}
        />

        {/* Thanh công cụ soạn thảo Markdown + Upload ảnh/tài liệu */}
        <div className="flex flex-wrap items-center justify-between gap-2 rounded-xl border border-slate-200 bg-slate-50 px-3 py-2">
          <div className="flex flex-wrap items-center gap-2">
            <button
              type="button"
              onClick={() => setContentMd(LESSON_STRUCTURE_TEMPLATE)}
              className="inline-flex items-center gap-1.5 rounded-lg border border-indigo-200 bg-white px-2.5 py-1.5 text-xs font-semibold text-indigo-700 hover:bg-indigo-50 cursor-pointer"
            >
              <Sparkles className="h-3.5 w-3.5" />
              Chèn khung 10 mục chuẩn
            </button>

            <label className="inline-flex cursor-pointer items-center gap-1.5 rounded-lg border border-slate-300 bg-white px-2.5 py-1.5 text-xs font-semibold text-slate-700 hover:bg-slate-100">
              <ImagePlus className="h-3.5 w-3.5 text-blue-600" />
              {uploading ? 'Đang tải...' : 'Tải ảnh & chèn'}
              <input
                type="file"
                accept="image/jpeg,image/png,image/webp,image/svg+xml"
                className="hidden"
                disabled={uploading}
                onChange={(e) => void handleUploadImage(e)}
              />
            </label>

            <label className="inline-flex cursor-pointer items-center gap-1.5 rounded-lg border border-slate-300 bg-white px-2.5 py-1.5 text-xs font-semibold text-slate-700 hover:bg-slate-100">
              <FilePlus2 className="h-3.5 w-3.5 text-amber-600" />
              Đính kèm PDF/DOCX
              <input
                type="file"
                accept=".pdf,.docx,application/pdf,application/vnd.openxmlformats-officedocument.wordprocessingml.document"
                className="hidden"
                disabled={uploading}
                onChange={(e) => void handleUploadDoc(e)}
              />
            </label>
          </div>

          <button
            type="button"
            onClick={() => setShowPreview((p) => !p)}
            className="inline-flex items-center gap-1.5 rounded-lg px-2.5 py-1.5 text-xs font-semibold text-slate-600 hover:bg-slate-200/70 cursor-pointer"
          >
            <Eye className="h-3.5 w-3.5" />
            {showPreview ? 'Ẩn xem trước' : 'Hiện xem trước'}
          </button>
        </div>

        {/* Trình soạn thảo 2 cột */}
        <div className={`grid gap-4 ${showPreview ? 'lg:grid-cols-2' : 'grid-cols-1'}`}>
          <div>
            <label className="mb-1 block text-xs font-semibold text-slate-600">
              Nội dung Markdown (hỗ trợ bảng, ```html, ```css, ```python, ```sql)
            </label>
            <textarea
              rows={16}
              value={contentMd}
              onChange={(e) => setContentMd(e.target.value)}
              className="w-full rounded-xl border border-slate-300 bg-white p-3.5 font-mono text-xs leading-relaxed text-slate-800 focus:border-indigo-500 focus:outline-none focus:ring-2 focus:ring-indigo-100"
            />
          </div>

          {showPreview && (
            <div>
              <p className="mb-1 text-xs font-semibold text-slate-600">Xem trước trực tiếp</p>
              <div className="h-[372px] overflow-y-auto rounded-xl border border-slate-200 bg-white p-4">
                <MarkdownRenderer content={contentMd} className="text-sm" />
              </div>
            </div>
          )}
        </div>

        {/* Tệp tài liệu đính kèm */}
        {attachments.length > 0 && (
          <div className="space-y-1.5 rounded-xl border border-slate-200 bg-slate-50 p-3">
            <p className="flex items-center gap-1.5 text-xs font-bold text-slate-700">
              <Paperclip className="h-3.5 w-3.5" />
              Tài liệu đính kèm ({attachments.length})
            </p>
            {attachments.map((att) => (
              <div
                key={att.url}
                className="flex items-center justify-between gap-2 rounded-lg bg-white px-3 py-1.5 text-xs"
              >
                <span className="truncate font-medium text-slate-700">{att.name}</span>
                <button
                  type="button"
                  onClick={() =>
                    setAttachments((prev) => prev.filter((item) => item.url !== att.url))
                  }
                  className="text-rose-600 hover:text-rose-800 cursor-pointer"
                >
                  <Trash2 className="h-3.5 w-3.5" />
                </button>
              </div>
            ))}
          </div>
        )}

        {/* Cờ trọng tâm & Xuất bản */}
        <div className="flex flex-wrap items-center justify-between gap-4 border-t border-slate-100 pt-4">
          <div className="flex flex-wrap items-center gap-5 text-sm">
            <label className="inline-flex cursor-pointer items-center gap-2 font-medium text-slate-700">
              <input
                type="checkbox"
                checked={isKeyLesson}
                onChange={(e) => setIsKeyLesson(e.target.checked)}
                className="h-4 w-4 rounded border-slate-300 text-amber-500"
              />
              Đánh dấu kiến thức trọng tâm
            </label>
            <label className="inline-flex cursor-pointer items-center gap-2 font-medium text-slate-700">
              <input
                type="checkbox"
                checked={isPublished}
                onChange={(e) => setIsPublished(e.target.checked)}
                className="h-4 w-4 rounded border-slate-300 text-indigo-600"
              />
              Xuất bản cho học sinh
            </label>
          </div>

          <div className="flex gap-2">
            <Button type="button" variant="outline" onClick={onClose}>
              Hủy
            </Button>
            <Button
              type="submit"
              variant="primary"
              isLoading={isSaving}
              leftIcon={<Save className="h-4 w-4" />}
            >
              {editingLesson ? 'Lưu thay đổi' : 'Tạo bài học'}
            </Button>
          </div>
        </div>
      </form>
    </Modal>
  );
}
