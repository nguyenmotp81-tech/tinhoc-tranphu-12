import {
  ArrowDown,
  ArrowUp,
  BookOpen,
  Eye,
  EyeOff,
  HelpCircle,
  Pencil,
  Plus,
  Star,
  Trash2,
} from 'lucide-react';
import { useState, type FormEvent } from 'react';
import { EmptyState } from '@/components/common/EmptyState';
import { ErrorState } from '@/components/common/ErrorState';
import { Badge } from '@/components/ui/Badge';
import { Button } from '@/components/ui/Button';
import { Card, CardContent, CardHeader } from '@/components/ui/Card';
import { Input } from '@/components/ui/Input';
import { Modal } from '@/components/ui/Modal';
import { Select } from '@/components/ui/Select';
import { Skeleton } from '@/components/ui/Skeleton';
import { useToast } from '@/components/ui/useToast';
import { useAuth } from '@/features/auth/hooks/useAuth';
import { GRADE_LEVEL_LABELS, GRADE_LEVELS, TOPIC_TRACK_LABELS, toGradeLevel } from '@/lib/constants';
import { getErrorMessage } from '@/lib/utils';
import type { GradeLevel, LessonRow, TopicRow, TopicTrack } from '@/types/domain';
import { LessonChecksManagerModal } from '../components/LessonChecksManagerModal';
import { LessonEditorModal } from '../components/LessonEditorModal';
import {
  useCmsTopicsWithLessons,
  useCreateTopic,
  useDeleteLesson,
  useDeleteTopic,
  useSwapLessonOrders,
  useUpdateLesson,
  useUpdateTopic,
} from '../hooks/useCms';

export function CmsLibraryPage() {
  const { user } = useAuth();
  const { toast } = useToast();

  const { data: topics, isLoading, error, refetch } = useCmsTopicsWithLessons();
  const createTopicMutation = useCreateTopic();
  const updateTopicMutation = useUpdateTopic();
  const deleteTopicMutation = useDeleteTopic();
  const updateLessonMutation = useUpdateLesson();
  const deleteLessonMutation = useDeleteLesson();
  const swapOrderMutation = useSwapLessonOrders();

  const [selectedTopicId, setSelectedTopicId] = useState<string>('');
  const [topicModalOpen, setTopicModalOpen] = useState(false);
  const [editingTopic, setEditingTopic] = useState<TopicRow | null>(null);
  const [topicCode, setTopicCode] = useState('');
  const [topicTitle, setTopicTitle] = useState('');
  const [topicDesc, setTopicDesc] = useState('');
  const [topicTrack, setTopicTrack] = useState<TopicTrack>('common');
  const [topicGrade, setTopicGrade] = useState<GradeLevel>(12);

  const [lessonModalOpen, setLessonModalOpen] = useState(false);
  const [editingLesson, setEditingLesson] = useState<LessonRow | null>(null);
  const [checksTarget, setChecksTarget] = useState<LessonRow | null>(null);

  const activeTopic =
    (topics ?? []).find((t) => t.id === selectedTopicId) ?? topics?.[0] ?? null;

  const openCreateTopic = () => {
    setEditingTopic(null);
    setTopicCode('');
    setTopicTitle('');
    setTopicDesc('');
    setTopicTrack('common');
    setTopicGrade(12);
    setTopicModalOpen(true);
  };

  const openEditTopic = (t: TopicRow) => {
    setEditingTopic(t);
    setTopicCode(t.code);
    setTopicTitle(t.title);
    setTopicDesc(t.description);
    setTopicTrack(t.track);
    setTopicGrade(toGradeLevel(t.grade_level));
    setTopicModalOpen(true);
  };

  const handleSaveTopic = async (e: FormEvent) => {
    e.preventDefault();
    if (!user) return;
    if (!topicCode.trim() || !topicTitle.trim()) {
      toast({ variant: 'error', title: 'Vui lòng nhập mã và tên chủ đề.' });
      return;
    }

    try {
      if (editingTopic) {
        await updateTopicMutation.mutateAsync({
          topicId: editingTopic.id,
          updates: {
            code: topicCode.trim().toUpperCase(),
            title: topicTitle.trim(),
            description: topicDesc.trim(),
            track: topicTrack,
            grade_level: topicGrade,
          },
        });
        toast({ variant: 'success', title: 'Đã cập nhật chủ đề' });
      } else {
        const created = await createTopicMutation.mutateAsync({
          code: topicCode,
          title: topicTitle,
          description: topicDesc,
          track: topicTrack,
          grade_level: topicGrade,
          order_index: (topics?.length ?? 0) + 1,
          is_published: true,
          created_by: user.id,
        });
        setSelectedTopicId(created.id);
        toast({ variant: 'success', title: 'Đã tạo chủ đề mới' });
      }
      setTopicModalOpen(false);
    } catch (err) {
      toast({
        variant: 'error',
        title: 'Lưu chủ đề thất bại',
        description: getErrorMessage(err),
      });
    }
  };

  const handleToggleTopicPublish = async (t: TopicRow) => {
    try {
      await updateTopicMutation.mutateAsync({
        topicId: t.id,
        updates: { is_published: !t.is_published },
      });
      toast({
        variant: 'info',
        title: t.is_published ? 'Đã ẩn chủ đề khỏi học sinh' : 'Đã xuất bản chủ đề',
      });
    } catch (err) {
      toast({ variant: 'error', title: 'Thao tác thất bại', description: getErrorMessage(err) });
    }
  };

  const handleDeleteTopic = async (t: TopicRow) => {
    if (!window.confirm(`Bạn có chắc muốn xóa chủ đề "${t.code} - ${t.title}"?`)) return;
    try {
      await deleteTopicMutation.mutateAsync(t.id);
      toast({ variant: 'info', title: 'Đã xóa chủ đề' });
    } catch (err) {
      toast({ variant: 'error', title: 'Không thể xóa chủ đề', description: getErrorMessage(err) });
    }
  };

  const handleToggleLessonPublish = async (l: LessonRow) => {
    try {
      await updateLessonMutation.mutateAsync({
        lessonId: l.id,
        updates: { is_published: !l.is_published },
      });
      toast({
        variant: 'info',
        title: l.is_published ? 'Đã ẩn bài học' : 'Đã xuất bản bài học',
      });
    } catch (err) {
      toast({ variant: 'error', title: 'Thao tác thất bại', description: getErrorMessage(err) });
    }
  };

  const handleToggleKeyLesson = async (l: LessonRow) => {
    try {
      await updateLessonMutation.mutateAsync({
        lessonId: l.id,
        updates: { is_key_lesson: !l.is_key_lesson },
      });
      toast({
        variant: 'info',
        title: l.is_key_lesson ? 'Đã bỏ đánh dấu trọng tâm' : 'Đã đánh dấu kiến thức trọng tâm',
      });
    } catch (err) {
      toast({ variant: 'error', title: 'Thao tác thất bại', description: getErrorMessage(err) });
    }
  };

  const handleMoveLesson = async (lessons: LessonRow[], idx: number, dir: -1 | 1) => {
    const targetIdx = idx + dir;
    if (targetIdx < 0 || targetIdx >= lessons.length) return;
    const first = lessons[idx];
    const second = lessons[targetIdx];
    const firstOrder = first.order_index === second.order_index ? idx + 1 : first.order_index;
    const secondOrder = first.order_index === second.order_index ? targetIdx + 1 : second.order_index;

    try {
      await swapOrderMutation.mutateAsync({
        first: { id: first.id, order_index: firstOrder },
        second: { id: second.id, order_index: secondOrder },
      });
    } catch (err) {
      toast({ variant: 'error', title: 'Không thể đổi thứ tự', description: getErrorMessage(err) });
    }
  };

  const handleDeleteLesson = async (l: LessonRow) => {
    if (!window.confirm(`Xóa bài học "${l.title}"? Thao tác này sẽ ghi vào nhật ký hệ thống.`)) {
      return;
    }
    try {
      await deleteLessonMutation.mutateAsync(l.id);
      toast({ variant: 'info', title: 'Đã xóa bài học' });
    } catch (err) {
      toast({ variant: 'error', title: 'Không thể xóa bài học', description: getErrorMessage(err) });
    }
  };

  if (isLoading) {
    return (
      <div className="space-y-4">
        <Skeleton className="h-12 w-72" />
        <Skeleton className="h-72 w-full" />
      </div>
    );
  }

  if (error) {
    return <ErrorState message={getErrorMessage(error)} onRetry={() => void refetch()} />;
  }

  return (
    <div className="space-y-6">
      <div className="flex flex-col justify-between gap-4 sm:flex-row sm:items-center">
        <div>
          <p className="text-xs font-bold tracking-wider text-indigo-600 uppercase">
            Quản trị nội dung (CMS)
          </p>
          <h1 className="mt-1 text-2xl font-extrabold text-slate-900">
            Quản lý Thư viện Lý thuyết Tin học 12
          </h1>
          <p className="text-sm text-slate-500">
            Soạn bài học trực tiếp trên web, tải ảnh &amp; tài liệu, gắn câu hỏi kiểm tra — cập nhật ngay cho học sinh
          </p>
        </div>

        <Button variant="primary" leftIcon={<Plus className="h-4 w-4" />} onClick={openCreateTopic}>
          Thêm chủ đề mới
        </Button>
      </div>

      <div className="grid items-start gap-6 lg:grid-cols-12">
        {/* Cột trái: Danh sách chủ đề */}
        <Card className="lg:col-span-4">
          <CardHeader className="py-3.5">
            <h2 className="text-sm font-bold text-slate-900">
              Danh mục chủ đề ({topics?.length ?? 0})
            </h2>
          </CardHeader>
          <CardContent className="space-y-2 p-3">
            {(topics ?? []).map((t) => {
              const selected = activeTopic?.id === t.id;
              return (
                <div
                  key={t.id}
                  onClick={() => setSelectedTopicId(t.id)}
                  className={`cursor-pointer rounded-xl border p-3 transition ${
                    selected
                      ? 'border-indigo-400 bg-indigo-50/70'
                      : 'border-slate-200/80 bg-white hover:border-indigo-200'
                  }`}
                >
                  <div className="flex items-start justify-between gap-2">
                    <div className="min-w-0">
                      <div className="flex flex-wrap items-center gap-1.5">
                        <Badge tone={t.track === 'common' ? 'blue' : t.track === 'cs' ? 'indigo' : 'gold'}>
                          {t.code}
                        </Badge>
                        <span className="text-[11px] font-medium text-slate-500">
                          {GRADE_LEVEL_LABELS[toGradeLevel(t.grade_level)]} • {TOPIC_TRACK_LABELS[t.track]}
                        </span>
                        {!t.is_published && <Badge tone="slate">Đang ẩn</Badge>}
                      </div>
                      <p className="mt-1.5 text-sm font-bold text-slate-900">{t.title}</p>
                      <p className="mt-0.5 text-xs text-slate-500">{t.lessons.length} bài học</p>
                    </div>

                    <div
                      className="flex shrink-0 gap-1"
                      onClick={(e) => e.stopPropagation()}
                    >
                      <button
                        type="button"
                        onClick={() => openEditTopic(t)}
                        title="Sửa chủ đề"
                        className="rounded-lg p-1 text-slate-400 hover:bg-white hover:text-indigo-600 cursor-pointer"
                      >
                        <Pencil className="h-3.5 w-3.5" />
                      </button>
                      <button
                        type="button"
                        onClick={() => void handleToggleTopicPublish(t)}
                        title={t.is_published ? 'Ẩn chủ đề' : 'Xuất bản chủ đề'}
                        className="rounded-lg p-1 text-slate-400 hover:bg-white hover:text-amber-600 cursor-pointer"
                      >
                        {t.is_published ? (
                          <Eye className="h-3.5 w-3.5" />
                        ) : (
                          <EyeOff className="h-3.5 w-3.5" />
                        )}
                      </button>
                      <button
                        type="button"
                        onClick={() => void handleDeleteTopic(t)}
                        title="Xóa chủ đề"
                        className="rounded-lg p-1 text-slate-400 hover:bg-white hover:text-rose-600 cursor-pointer"
                      >
                        <Trash2 className="h-3.5 w-3.5" />
                      </button>
                    </div>
                  </div>
                </div>
              );
            })}
          </CardContent>
        </Card>

        {/* Cột phải: Danh sách bài học trong chủ đề đang chọn */}
        <Card className="lg:col-span-8">
          <CardHeader className="flex-col gap-3 sm:flex-row sm:items-center">
            <div>
              <h2 className="text-base font-bold text-slate-900">
                {activeTopic
                  ? `Chủ đề ${activeTopic.code}: ${activeTopic.title}`
                  : 'Chọn chủ đề để quản lý bài học'}
              </h2>
              {activeTopic && (
                <p className="text-xs text-slate-500">
                  {GRADE_LEVEL_LABELS[toGradeLevel(activeTopic.grade_level)]} •{' '}
                  {TOPIC_TRACK_LABELS[activeTopic.track]} • {activeTopic.lessons.length} bài học
                </p>
              )}
            </div>

            {activeTopic && (
              <Button
                size="sm"
                variant="primary"
                leftIcon={<Plus className="h-4 w-4" />}
                onClick={() => {
                  setEditingLesson(null);
                  setLessonModalOpen(true);
                }}
              >
                Soạn bài học mới
              </Button>
            )}
          </CardHeader>

          <CardContent>
            {!activeTopic ? (
              <EmptyState
                icon={<BookOpen className="h-6 w-6" />}
                title="Chưa có chủ đề nào"
                description="Hãy tạo chủ đề đầu tiên ở nút Thêm chủ đề mới."
              />
            ) : activeTopic.lessons.length === 0 ? (
              <EmptyState
                icon={<BookOpen className="h-6 w-6" />}
                title="Chủ đề này chưa có bài học"
                description="Bấm Soạn bài học mới để mở trình biên tập Markdown có sẵn khung 10 mục chuẩn GDPT 2018."
                action={
                  <Button
                    size="sm"
                    variant="primary"
                    leftIcon={<Plus className="h-4 w-4" />}
                    onClick={() => {
                      setEditingLesson(null);
                      setLessonModalOpen(true);
                    }}
                  >
                    Soạn bài học đầu tiên
                  </Button>
                }
              />
            ) : (
              <div className="divide-y divide-slate-100">
                {activeTopic.lessons.map((lesson, idx) => (
                  <div
                    key={lesson.id}
                    className="flex flex-col justify-between gap-3 py-4 sm:flex-row sm:items-center"
                  >
                    <div className="min-w-0 space-y-1">
                      <div className="flex flex-wrap items-center gap-2">
                        <span className="text-xs font-bold text-indigo-600">#{idx + 1}</span>
                        <h3 className="font-bold text-slate-900">{lesson.title}</h3>
                        {lesson.is_key_lesson && (
                          <Badge tone="gold">
                            <Star className="h-3 w-3" />
                            Trọng tâm
                          </Badge>
                        )}
                        <Badge tone={lesson.is_published ? 'green' : 'slate'}>
                          {lesson.is_published ? 'Đã xuất bản' : 'Bản nháp'}
                        </Badge>
                      </div>
                      {lesson.summary && (
                        <p className="line-clamp-1 text-xs text-slate-500">{lesson.summary}</p>
                      )}
                    </div>

                    <div className="flex shrink-0 flex-wrap items-center gap-1.5">
                      <button
                        type="button"
                        disabled={idx === 0 || swapOrderMutation.isPending}
                        onClick={() => void handleMoveLesson(activeTopic.lessons, idx, -1)}
                        title="Đưa lên trước"
                        className="rounded-lg border border-slate-200 p-1.5 text-slate-500 hover:bg-slate-100 disabled:opacity-35 cursor-pointer"
                      >
                        <ArrowUp className="h-3.5 w-3.5" />
                      </button>
                      <button
                        type="button"
                        disabled={
                          idx === activeTopic.lessons.length - 1 || swapOrderMutation.isPending
                        }
                        onClick={() => void handleMoveLesson(activeTopic.lessons, idx, 1)}
                        title="Đưa xuống sau"
                        className="rounded-lg border border-slate-200 p-1.5 text-slate-500 hover:bg-slate-100 disabled:opacity-35 cursor-pointer"
                      >
                        <ArrowDown className="h-3.5 w-3.5" />
                      </button>
                      <button
                        type="button"
                        onClick={() => void handleToggleKeyLesson(lesson)}
                        title="Đánh dấu/bỏ kiến thức trọng tâm"
                        className={`rounded-lg border p-1.5 cursor-pointer ${
                          lesson.is_key_lesson
                            ? 'border-amber-300 bg-amber-50 text-amber-600'
                            : 'border-slate-200 text-slate-500 hover:bg-amber-50'
                        }`}
                      >
                        <Star className="h-3.5 w-3.5" />
                      </button>
                      <button
                        type="button"
                        onClick={() => void handleToggleLessonPublish(lesson)}
                        title={lesson.is_published ? 'Ẩn bài học' : 'Xuất bản bài học'}
                        className="rounded-lg border border-slate-200 p-1.5 text-slate-600 hover:bg-indigo-50 hover:text-indigo-700 cursor-pointer"
                      >
                        {lesson.is_published ? (
                          <Eye className="h-3.5 w-3.5" />
                        ) : (
                          <EyeOff className="h-3.5 w-3.5" />
                        )}
                      </button>
                      <Button
                        size="sm"
                        variant="outline"
                        leftIcon={<HelpCircle className="h-3.5 w-3.5" />}
                        onClick={() => setChecksTarget(lesson)}
                      >
                        Kiểm tra
                      </Button>
                      <Button
                        size="sm"
                        variant="secondary"
                        leftIcon={<Pencil className="h-3.5 w-3.5" />}
                        onClick={() => {
                          setEditingLesson(lesson);
                          setLessonModalOpen(true);
                        }}
                      >
                        Sửa
                      </Button>
                      <button
                        type="button"
                        onClick={() => void handleDeleteLesson(lesson)}
                        title="Xóa bài học"
                        className="rounded-lg border border-slate-200 p-1.5 text-slate-500 hover:border-rose-300 hover:bg-rose-50 hover:text-rose-600 cursor-pointer"
                      >
                        <Trash2 className="h-3.5 w-3.5" />
                      </button>
                    </div>
                  </div>
                ))}
              </div>
            )}
          </CardContent>
        </Card>
      </div>

      {/* Modal tạo / sửa chủ đề */}
      <Modal
        open={topicModalOpen}
        onClose={() => setTopicModalOpen(false)}
        title={editingTopic ? 'Chỉnh sửa chủ đề' : 'Thêm chủ đề mới'}
      >
        <form onSubmit={(e) => void handleSaveTopic(e)} className="space-y-4">
          <div className="grid gap-4 sm:grid-cols-4">
            <Input
              label="Mã chủ đề"
              placeholder="Vd: 12-F, 11-F-ICT"
              value={topicCode}
              onChange={(e) => setTopicCode(e.target.value)}
            />
            <Select
              label="Lớp"
              value={topicGrade}
              onChange={(e) => setTopicGrade(toGradeLevel(Number(e.target.value)))}
            >
              {GRADE_LEVELS.map((grade) => (
                <option key={grade} value={grade}>
                  {GRADE_LEVEL_LABELS[grade]}
                </option>
              ))}
            </Select>
            <div className="sm:col-span-2">
              <Select
                label="Phân nhóm kiến thức"
                value={topicTrack}
                onChange={(e) => setTopicTrack(e.target.value as TopicTrack)}
              >
                <option value="common">Phần chung (mọi học sinh đều học)</option>
                <option value="ict">Chuyên sâu Tin học ứng dụng (ICT)</option>
                <option value="cs">Chuyên sâu Khoa học máy tính (CS)</option>
              </Select>
            </div>
          </div>
          <Input
            label="Tên chủ đề"
            placeholder="Ví dụ: Giải quyết vấn đề với HTML và CSS"
            value={topicTitle}
            onChange={(e) => setTopicTitle(e.target.value)}
          />
          <div>
            <label className="mb-1 block text-sm font-medium text-slate-700">Mô tả ngắn</label>
            <textarea
              rows={3}
              value={topicDesc}
              onChange={(e) => setTopicDesc(e.target.value)}
              placeholder="Tóm tắt phạm vi kiến thức theo Chương trình GDPT 2018..."
              className="w-full rounded-xl border border-slate-300 p-3 text-sm focus:border-indigo-500 focus:outline-none"
            />
          </div>
          <div className="flex justify-end gap-2">
            <Button type="button" variant="outline" onClick={() => setTopicModalOpen(false)}>
              Hủy
            </Button>
            <Button
              type="submit"
              variant="primary"
              isLoading={createTopicMutation.isPending || updateTopicMutation.isPending}
            >
              Lưu chủ đề
            </Button>
          </div>
        </form>
      </Modal>

      {activeTopic && (
        <LessonEditorModal
          open={lessonModalOpen}
          onClose={() => setLessonModalOpen(false)}
          topicId={activeTopic.id}
          topicTitle={`${activeTopic.code} — ${activeTopic.title}`}
          nextOrderIndex={activeTopic.lessons.length + 1}
          editingLesson={editingLesson}
        />
      )}

      <LessonChecksManagerModal
        lesson={checksTarget}
        topicTrack={activeTopic?.track ?? 'common'}
        onClose={() => setChecksTarget(null)}
      />
    </div>
  );
}
