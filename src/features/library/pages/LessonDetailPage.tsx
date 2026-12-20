import {
  ArrowLeft,
  ArrowRight,
  BookOpen,
  CheckCircle2,
  ClipboardList,
  Clock,
  Download,
  FileText,
  HelpCircle,
  ListTree,
  Star,
  Zap,
} from 'lucide-react';
import { useEffect, useMemo, useRef, useState, type MouseEvent } from 'react';
import { Link, useParams } from 'react-router-dom';
import { ErrorState } from '@/components/common/ErrorState';
import { MarkdownRenderer } from '@/components/common/MarkdownRenderer';
import { Badge } from '@/components/ui/Badge';
import { Button } from '@/components/ui/Button';
import { Card, CardContent, CardHeader } from '@/components/ui/Card';
import { Skeleton } from '@/components/ui/Skeleton';
import { TOPIC_TRACK_LABELS } from '@/lib/constants';
import { extractMarkdownToc, formatStudyDuration } from '@/lib/markdown';
import { getErrorMessage } from '@/lib/utils';
import { TopicPracticeArena } from '@/features/practice/components/TopicPracticeArena';
import { useTopicQuestionCounts } from '@/features/practice/hooks/usePractice';
import { LessonCheckQuiz } from '../components/LessonCheckQuiz';
import { LessonNotesPanel } from '../components/LessonNotesPanel';
import { useLessonDetail } from '../hooks/useLibrary';
import { markLessonViewed, recordLessonStudyTime } from '../services/libraryService';

/** Khoảng chừa cho thanh tiêu đề dính (khớp scroll-mt-24 = 96px của tiêu đề mục). */
const SECTION_OFFSET_PX = 96;

/**
 * Cuộn tới mục khi bấm Mục lục bài học. Ảnh phía trên tải xong giữa chừng có thể
 * đẩy nội dung xuống, nên khi cuộn xong kiểm tra lại một lần và chỉnh cho khớp.
 */
function scrollToSection(event: MouseEvent<HTMLAnchorElement>, id: string) {
  const target = document.getElementById(id);
  if (!target) return;
  event.preventDefault();
  window.history.replaceState(window.history.state, '', `#${id}`);
  const drift = () => target.getBoundingClientRect().top - SECTION_OFFSET_PX;
  if (Math.abs(drift()) < 2) return;
  let done = false;
  const correct = () => {
    if (done) return;
    done = true;
    window.removeEventListener('scrollend', correct);
    if (Math.abs(drift()) > 12) target.scrollIntoView({ behavior: 'instant', block: 'start' });
  };
  window.addEventListener('scrollend', correct);
  window.setTimeout(correct, 2500);
  target.scrollIntoView({ behavior: 'smooth', block: 'start' });
}

export function LessonDetailPage() {
  const { topicSlug, lessonSlug } = useParams<{ topicSlug: string; lessonSlug: string }>();
  const { data, isLoading, error, refetch } = useLessonDetail(topicSlug, lessonSlug);

  const [liveStudySec, setLiveStudySec] = useState(0);
  const [practiceTab, setPracticeTab] = useState<'check' | 'provincial'>('check');
  const { data: topicQuestionCounts } = useTopicQuestionCounts();
  const viewedLessonIdRef = useRef<string | null>(null);
  const pendingDeltaRef = useRef(0);

  const lessonId = data?.lesson.id;

  // Đồng bộ tổng thời gian học đã lưu từ DB
  useEffect(() => {
    setLiveStudySec(data?.progress?.study_seconds ?? 0);
  }, [lessonId, data?.progress?.study_seconds]);

  // Gọi mark_lesson_viewed đúng 1 lần khi mở bài học
  useEffect(() => {
    if (!lessonId || viewedLessonIdRef.current === lessonId) return;
    viewedLessonIdRef.current = lessonId;
    void markLessonViewed(lessonId).catch(() => {
      // Không chặn trải nghiệm đọc nếu mạng chập chờn
    });
  }, [lessonId]);

  // Đếm thời gian học khi tab đang hiển thị & đồng bộ về Supabase mỗi 30 giây
  useEffect(() => {
    if (!lessonId) return;
    pendingDeltaRef.current = 0;

    const tick = window.setInterval(() => {
      if (document.visibilityState !== 'visible') return;
      pendingDeltaRef.current += 1;
      setLiveStudySec((prev) => prev + 1);

      if (pendingDeltaRef.current >= 30) {
        const delta = pendingDeltaRef.current;
        pendingDeltaRef.current = 0;
        void recordLessonStudyTime(lessonId, delta).catch(() => {
          pendingDeltaRef.current += delta;
        });
      }
    }, 1000);

    return () => {
      window.clearInterval(tick);
      if (pendingDeltaRef.current >= 5) {
        const delta = pendingDeltaRef.current;
        pendingDeltaRef.current = 0;
        void recordLessonStudyTime(lessonId, delta).catch(() => {});
      }
    };
  }, [lessonId]);

  const tocItems = useMemo(
    // Chỉ hiện các mục chính (tiêu đề ##) cho mục lục gọn
    () => extractMarkdownToc(data?.lesson.content_md ?? '').filter((item) => item.level === 2),
    [data?.lesson.content_md],
  );

  if (isLoading) {
    return (
      <div className="space-y-4">
        <Skeleton className="h-10 w-64" />
        <Skeleton className="h-80 w-full" />
      </div>
    );
  }

  if (error || !data) {
    return (
      <ErrorState
        message={getErrorMessage(error, 'Không thể tải nội dung bài học.')}
        onRetry={() => void refetch()}
      />
    );
  }

  const { topic, lesson, attachments, siblingLessons, progress, note, checkQuestions } = data;
  const currentIdx = siblingLessons.findIndex((item) => item.id === lesson.id);
  const prevLesson = currentIdx > 0 ? siblingLessons[currentIdx - 1] : null;
  const nextLesson =
    currentIdx >= 0 && currentIdx < siblingLessons.length - 1
      ? siblingLessons[currentIdx + 1]
      : null;

  const isCompleted = progress?.status === 'completed';

  return (
    <div className="space-y-6">
      {/* Breadcrumb & Thanh tiến trình bài trong chủ đề */}
      <div className="flex flex-wrap items-center justify-between gap-3">
        <Link
          to="/library"
          className="inline-flex items-center gap-1.5 text-sm font-semibold text-indigo-600 hover:text-indigo-800"
        >
          <ArrowLeft className="h-4 w-4" />
          Quay lại Thư viện lý thuyết
        </Link>

        <div className="flex flex-wrap items-center gap-2 text-xs font-medium text-slate-600">
          <span className="inline-flex items-center gap-1 rounded-full bg-white px-3 py-1 ring-1 ring-slate-200">
            <Clock className="h-3.5 w-3.5 text-indigo-600" />
            Thời gian học: {formatStudyDuration(liveStudySec)}
          </span>
          {isCompleted ? (
            <Badge tone="green">
              <CheckCircle2 className="h-3.5 w-3.5" />
              Đã hoàn thành
            </Badge>
          ) : (
            <Badge tone="gold">Đang học</Badge>
          )}
        </div>
      </div>

      {/* Bố cục 2 cột: Bài học bên trái, Mục lục + Ghi chú + Danh sách bài bên phải */}
      <div className="grid items-start gap-6 xl:grid-cols-12">
        {/* Khu vực đọc lý thuyết */}
        <article className="space-y-6 xl:col-span-8">
          <Card className="overflow-hidden">
            <div className="border-b border-indigo-100 bg-gradient-to-r from-blue-50 via-indigo-50/70 to-amber-50/60 px-6 py-5">
              <div className="flex flex-wrap items-center gap-2">
                <Badge tone={topic.track === 'common' ? 'blue' : 'gold'}>
                  Chủ đề {topic.code} • {TOPIC_TRACK_LABELS[topic.track]}
                </Badge>
                {lesson.is_key_lesson && (
                  <Badge tone="rose">
                    <Star className="h-3 w-3" />
                    Kiến thức trọng tâm
                  </Badge>
                )}
                <Badge tone="indigo">
                  <Zap className="h-3 w-3" />+{lesson.xp_reward} XP
                </Badge>
              </div>
              <h1 className="mt-3 text-2xl font-extrabold tracking-tight text-slate-900 sm:text-3xl">
                {lesson.title}
              </h1>
              {lesson.summary && (
                <p className="mt-2 text-sm leading-relaxed text-slate-600">{lesson.summary}</p>
              )}
            </div>

            <CardContent className="px-6 py-7">
              <MarkdownRenderer content={lesson.content_md} />

              {/* Tài liệu đính kèm nếu giáo viên tải lên */}
              {attachments.length > 0 && (
                <div className="mt-8 rounded-2xl border border-blue-100 bg-blue-50/50 p-4">
                  <h3 className="flex items-center gap-2 text-sm font-bold text-slate-900">
                    <FileText className="h-4 w-4 text-blue-600" />
                    Tài liệu đính kèm của bài học
                  </h3>
                  <div className="mt-3 space-y-2">
                    {attachments.map((file) => (
                      <a
                        key={file.url}
                        href={file.url}
                        target="_blank"
                        rel="noopener noreferrer"
                        className="flex items-center justify-between gap-3 rounded-xl border border-white bg-white px-3.5 py-2.5 text-sm font-medium text-slate-800 shadow-2xs transition hover:border-blue-300 hover:text-blue-700"
                      >
                        <span className="truncate">{file.name}</span>
                        <Download className="h-4 w-4 shrink-0 text-blue-600" />
                      </a>
                    ))}
                  </div>
                </div>
              )}
            </CardContent>
          </Card>

          {/* Khu vực Kiểm tra nhanh cuối bài & Luyện 20+ câu hỏi đề thi các tỉnh */}
          <div id="tu-kiem-tra" className="scroll-mt-24 space-y-3">
            <div className="flex flex-wrap gap-2 rounded-2xl border border-indigo-100 bg-white p-1.5 shadow-2xs">
              <button
                type="button"
                onClick={() => setPracticeTab('check')}
                className={`flex flex-1 items-center justify-center gap-2 rounded-xl px-4 py-2.5 text-xs font-bold transition cursor-pointer sm:text-sm ${
                  practiceTab === 'check'
                    ? 'bg-indigo-600 text-white shadow-xs'
                    : 'text-slate-600 hover:bg-indigo-50 hover:text-indigo-700'
                }`}
              >
                <HelpCircle className="h-4 w-4" />
                Kiểm tra nhanh cuối bài ({checkQuestions.length} câu)
              </button>
              <button
                type="button"
                onClick={() => setPracticeTab('provincial')}
                className={`flex flex-1 items-center justify-center gap-2 rounded-xl px-4 py-2.5 text-xs font-bold transition cursor-pointer sm:text-sm ${
                  practiceTab === 'provincial'
                    ? 'bg-gradient-to-r from-blue-600 to-indigo-600 text-white shadow-xs'
                    : 'text-slate-600 hover:bg-blue-50 hover:text-blue-700'
                }`}
              >
                <ClipboardList className="h-4 w-4" />
                Luyện đề các tỉnh Chủ đề {topic.code} (
                {topicQuestionCounts?.[topic.id] ?? checkQuestions.length} câu)
              </button>
            </div>

            {practiceTab === 'check' ? (
              <LessonCheckQuiz
                lessonId={lesson.id}
                topicSlug={topic.slug}
                lessonSlug={lesson.slug}
                xpReward={lesson.xp_reward}
                isCompleted={isCompleted}
                questions={checkQuestions}
              />
            ) : (
              <TopicPracticeArena
                topicId={topic.id}
                topicCode={topic.code}
                topicTitle={topic.title}
                compactHeader
              />
            )}
          </div>

          {/* Điều hướng Bài trước / Bài tiếp theo */}
          <div className="flex flex-col justify-between gap-3 sm:flex-row">
            {prevLesson ? (
              <Link to={`/library/${topic.slug}/${prevLesson.slug}`}>
                <Button variant="outline" leftIcon={<ArrowLeft className="h-4 w-4" />}>
                  Bài trước: {prevLesson.title}
                </Button>
              </Link>
            ) : (
              <div />
            )}

            {nextLesson && (
              <Link to={`/library/${topic.slug}/${nextLesson.slug}`}>
                <Button variant="primary" rightIcon={<ArrowRight className="h-4 w-4" />}>
                  Bài tiếp theo: {nextLesson.title}
                </Button>
              </Link>
            )}
          </div>
        </article>

        {/* Thanh phải: Mục lục bài học, Ghi chú cá nhân, Danh sách bài trong chủ đề */}
        <aside className="space-y-5 xl:sticky xl:top-22 xl:col-span-4">
          {tocItems.length > 0 && (
            <Card>
              <CardHeader className="py-3.5">
                <div className="flex items-center gap-2">
                  <ListTree className="h-4 w-4 text-indigo-600" />
                  <h3 className="text-sm font-bold text-slate-900">Mục lục bài học</h3>
                </div>
              </CardHeader>
              <CardContent className="pt-3">
                <ul className="space-y-1.5 text-xs">
                  {tocItems.map((item) => (
                    <li key={item.id}>
                      <a
                        href={`#${item.id}`}
                        onClick={(event) => scrollToSection(event, item.id)}
                        className="block rounded-lg px-2 py-1 text-slate-600 transition hover:bg-indigo-50 hover:text-indigo-700"
                      >
                        {item.text}
                      </a>
                    </li>
                  ))}
                  <li>
                    <a
                      href="#tu-kiem-tra"
                      onClick={(event) => scrollToSection(event, 'tu-kiem-tra')}
                      className="block rounded-lg px-2 py-1 font-semibold text-amber-700 transition hover:bg-amber-50"
                    >
                      → Câu hỏi tự kiểm tra cuối bài
                    </a>
                  </li>
                </ul>
              </CardContent>
            </Card>
          )}

          <LessonNotesPanel
            lessonId={lesson.id}
            initialContent={note?.content ?? ''}
            updatedAt={note?.updated_at ?? null}
          />

          <Card>
            <CardHeader className="py-3.5">
              <div className="flex items-center gap-2">
                <BookOpen className="h-4 w-4 text-blue-600" />
                <h3 className="text-sm font-bold text-slate-900">
                  Bài học trong Chủ đề {topic.code}
                </h3>
              </div>
            </CardHeader>
            <CardContent className="space-y-1.5 pt-3">
              {siblingLessons.map((item, idx) => {
                const active = item.id === lesson.id;
                return (
                  <Link
                    key={item.id}
                    to={`/library/${topic.slug}/${item.slug}`}
                    className={`flex items-center justify-between gap-2 rounded-xl px-3 py-2 text-xs font-medium transition ${
                      active
                        ? 'bg-indigo-600 text-white'
                        : 'text-slate-700 hover:bg-slate-100'
                    }`}
                  >
                    <span className="line-clamp-1">
                      {idx + 1}. {item.title}
                    </span>
                    {item.is_completed && (
                      <CheckCircle2
                        className={`h-3.5 w-3.5 shrink-0 ${active ? 'text-amber-300' : 'text-emerald-600'}`}
                      />
                    )}
                  </Link>
                );
              })}
            </CardContent>
          </Card>
        </aside>
      </div>
    </div>
  );
}
