import {
  ArrowRight,
  BookOpen,
  CheckCircle2,
  ClipboardList,
  Clock,
  Search,
  Sparkles,
  Star,
  Zap,
} from 'lucide-react';
import { useState } from 'react';
import { Link } from 'react-router-dom';
import { EmptyState } from '@/components/common/EmptyState';
import { ErrorState } from '@/components/common/ErrorState';
import { Badge } from '@/components/ui/Badge';
import { Card, CardContent } from '@/components/ui/Card';
import { Input } from '@/components/ui/Input';
import { Skeleton } from '@/components/ui/Skeleton';
import { useAuth } from '@/features/auth/hooks/useAuth';
import {
  GRADE_LEVEL_DESCRIPTIONS,
  GRADE_LEVEL_LABELS,
  GRADE_LEVELS,
  STUDY_TRACK_LABELS,
  TOPIC_TRACK_LABELS,
  toGradeLevel,
} from '@/lib/constants';
import { formatStudyDuration } from '@/lib/markdown';
import { getErrorMessage } from '@/lib/utils';
import type { GradeLevel, TopicTrack } from '@/types/domain';
import { useTopicQuestionCounts } from '@/features/practice/hooks/usePractice';
import { usePublishedLibrary, useSearchLessons } from '../hooks/useLibrary';

type TrackFilter = 'my_track' | 'all' | TopicTrack;
type GradeFilter = 'all' | GradeLevel;

export function LibraryPage() {
  const { profile } = useAuth();
  const [trackFilter, setTrackFilter] = useState<TrackFilter>('my_track');
  const [gradeFilter, setGradeFilter] = useState<GradeFilter>('all');
  const [keyword, setKeyword] = useState('');

  const { data: topics, isLoading, error, refetch } = usePublishedLibrary();
  const { data: searchResults, isFetching: searching } = useSearchLessons(keyword);
  const { data: topicQuestionCounts } = useTopicQuestionCounts();

  const userTrack = profile?.track ?? 'ict';

  const visibleTopics = (topics ?? []).filter((topic) => {
    if (gradeFilter !== 'all' && toGradeLevel(topic.grade_level) !== gradeFilter) return false;
    if (trackFilter === 'all') return true;
    if (trackFilter === 'my_track') {
      return topic.track === 'common' || topic.track === userTrack;
    }
    return topic.track === trackFilter;
  });

  // Nhóm chủ đề theo lớp (12 → 11 → 10), giữ thứ tự order_index trong từng lớp
  const gradeGroups = GRADE_LEVELS.map((grade) => ({
    grade,
    topics: visibleTopics.filter((topic) => toGradeLevel(topic.grade_level) === grade),
  })).filter((group) => group.topics.length > 0);

  // Tính tiến độ tổng theo phạm vi định hướng của học sinh
  const myTopics = (topics ?? []).filter(
    (t) => t.track === 'common' || t.track === userTrack,
  );
  const totalMyLessons = myTopics.reduce((acc, t) => acc + t.lessons.length, 0);
  const completedMyLessons = myTopics.reduce(
    (acc, t) => acc + t.lessons.filter((l) => l.progress?.status === 'completed').length,
    0,
  );
  const overallPct =
    totalMyLessons > 0 ? Math.round((completedMyLessons / totalMyLessons) * 100) : 0;

  return (
    <div className="space-y-6">
      {/* Header + Thanh tiến trình tổng */}
      <section className="rounded-3xl bg-gradient-to-br from-blue-600 via-indigo-600 to-indigo-800 p-6 text-white shadow-md shadow-indigo-200/70">
        <div className="flex flex-col justify-between gap-5 lg:flex-row lg:items-center">
          <div>
            <span className="inline-flex items-center gap-1.5 rounded-full bg-white/15 px-3 py-1 text-xs font-semibold text-amber-300">
              <Sparkles className="h-3.5 w-3.5" />
              Chương trình GDPT 2018 • {STUDY_TRACK_LABELS[userTrack]}
            </span>
            <h1 className="mt-3 text-2xl font-extrabold sm:text-3xl">
              Thư viện Lý thuyết Tin học
            </h1>
            <p className="mt-1 max-w-2xl text-sm text-blue-100">
              Chủ đề được xếp theo lớp: Tin học 12 trọng tâm và kiến thức nền lớp 11, lớp 10 cần ôn
              cho kỳ thi; mỗi lớp tách rõ Phần chung và 2 định hướng (ICT / CS). Đọc lý thuyết, xem
              mã nguồn và hoàn thành câu hỏi kiểm tra nhanh cuối bài.
            </p>
          </div>

          <div className="w-full rounded-2xl bg-white/12 p-4 ring-1 ring-white/20 lg:w-72">
            <div className="flex items-center justify-between text-xs font-semibold">
              <span>Tiến độ lộ trình của em</span>
              <span className="text-amber-300">{overallPct}%</span>
            </div>
            <div className="mt-2 h-2.5 overflow-hidden rounded-full bg-white/20">
              <div
                className="h-full rounded-full bg-gradient-to-r from-amber-300 to-yellow-400 transition-all"
                style={{ width: `${overallPct}%` }}
              />
            </div>
            <p className="mt-2 text-[11px] text-blue-100">
              Đã hoàn thành {completedMyLessons}/{totalMyLessons} bài học (Phần chung + nhánh{' '}
              {userTrack.toUpperCase()})
            </p>
          </div>
        </div>
      </section>

      {/* Thanh tìm kiếm & Bộ lọc lớp / định hướng */}
      <div className="flex flex-col gap-3 md:flex-row md:items-start md:justify-between">
        <div className="space-y-2">
          <div className="flex flex-wrap gap-1.5" role="group" aria-label="Lọc theo lớp">
            {(
              [
                { key: 'all', label: 'Tất cả các lớp' },
                ...GRADE_LEVELS.map((grade) => ({ key: grade, label: GRADE_LEVEL_LABELS[grade] })),
              ] as const satisfies readonly { key: GradeFilter; label: string }[]
            ).map((tab) => (
              <button
                key={tab.key}
                type="button"
                aria-pressed={gradeFilter === tab.key}
                onClick={() => setGradeFilter(tab.key)}
                className={`rounded-xl px-3.5 py-2 text-xs font-semibold transition cursor-pointer ${
                  gradeFilter === tab.key
                    ? 'bg-blue-700 text-white shadow-xs'
                    : 'bg-white text-slate-600 ring-1 ring-slate-200 hover:bg-blue-50/70 hover:text-blue-700'
                }`}
              >
                {tab.label}
              </button>
            ))}
          </div>
          <div className="flex flex-wrap gap-1.5" role="group" aria-label="Lọc theo định hướng">
            {(
              [
                { key: 'my_track', label: `Lộ trình của em (Chung + ${userTrack.toUpperCase()})` },
                { key: 'common', label: 'Phần chung' },
                { key: 'ict', label: 'Định hướng ICT' },
                { key: 'cs', label: 'Định hướng CS' },
                { key: 'all', label: 'Tất cả chủ đề' },
              ] as const
            ).map((tab) => (
              <button
                key={tab.key}
                type="button"
                onClick={() => setTrackFilter(tab.key)}
                className={`rounded-xl px-3.5 py-2 text-xs font-semibold transition cursor-pointer ${
                  trackFilter === tab.key
                    ? 'bg-indigo-600 text-white shadow-xs'
                    : 'bg-white text-slate-600 ring-1 ring-slate-200 hover:bg-indigo-50/70 hover:text-indigo-700'
                }`}
              >
                {tab.label}
              </button>
            ))}
          </div>
        </div>

        <div className="relative w-full md:w-72">
          <Input
            placeholder="Tìm bài học, thuật ngữ, thẻ HTML, SQL..."
            className="pl-9"
            value={keyword}
            onChange={(e) => setKeyword(e.target.value)}
          />
          <Search className="pointer-events-none absolute top-3 left-3 h-4 w-4 text-slate-400" />
        </div>
      </div>

      {/* Kết quả tìm kiếm trực tiếp */}
      {keyword.trim().length >= 2 && (
        <Card className="border-indigo-200 bg-indigo-50/40">
          <CardContent className="space-y-3">
            <p className="text-xs font-bold text-indigo-800 uppercase">
              Kết quả tìm kiếm cho &ldquo;{keyword.trim()}&rdquo;{' '}
              {searching ? '(đang tìm...)' : `(${searchResults?.length ?? 0} bài)`}
            </p>
            {!searching && (!searchResults || searchResults.length === 0) ? (
              <p className="text-sm text-slate-600">
                Không tìm thấy bài học phù hợp. Em thử từ khóa ngắn hơn (vd: AI, HTML, CSS, router, SQL...).
              </p>
            ) : (
              <div className="grid gap-2.5 sm:grid-cols-2">
                {(searchResults ?? []).map((item) => (
                  <Link
                    key={item.id}
                    to={`/library/${item.topic_slug}/${item.slug}`}
                    className="flex items-start justify-between gap-3 rounded-xl border border-white bg-white p-3.5 shadow-xs transition hover:border-indigo-300"
                  >
                    <div className="min-w-0">
                      <div className="flex flex-wrap items-center gap-1.5">
                        <Badge tone={item.topic_track === 'common' ? 'blue' : 'gold'}>
                          Chủ đề {item.topic_code}
                        </Badge>
                        {item.is_key_lesson && <Badge tone="rose">Trọng tâm</Badge>}
                      </div>
                      <p className="mt-1 font-bold text-slate-900">{item.title}</p>
                      <p className="mt-0.5 line-clamp-2 text-xs text-slate-500">{item.summary}</p>
                    </div>
                    <ArrowRight className="mt-1 h-4 w-4 shrink-0 text-indigo-500" />
                  </Link>
                ))}
              </div>
            )}
          </CardContent>
        </Card>
      )}

      {/* Danh sách Chủ đề & Bài học */}
      {isLoading ? (
        <div className="space-y-4">
          <Skeleton className="h-44 w-full" />
          <Skeleton className="h-44 w-full" />
        </div>
      ) : error ? (
        <ErrorState message={getErrorMessage(error)} onRetry={() => void refetch()} />
      ) : visibleTopics.length === 0 ? (
        <EmptyState
          icon={<BookOpen className="h-6 w-6" />}
          title="Chưa có chủ đề trong bộ lọc này"
          description="Thử chuyển bộ lọc sang Tất cả các lớp / Tất cả chủ đề hoặc chờ giáo viên xuất bản thêm bài học."
        />
      ) : (
        <div className="space-y-8">
          {gradeGroups.map((group) => (
            <section key={group.grade} className="space-y-4" aria-labelledby={`grade-${group.grade}`}>
              <div className="flex flex-wrap items-baseline gap-x-3 gap-y-1 border-b border-slate-200 pb-2">
                <h2 id={`grade-${group.grade}`} className="text-xl font-extrabold text-slate-900">
                  {GRADE_LEVEL_LABELS[group.grade]}
                </h2>
                <p className="text-xs text-slate-500">
                  {GRADE_LEVEL_DESCRIPTIONS[group.grade]} • {group.topics.length} chủ đề
                </p>
              </div>
              <div className="space-y-5">
                {group.topics.map((topic) => {
                  const doneCount = topic.lessons.filter(
                    (l) => l.progress?.status === 'completed',
                  ).length;
                  const totalCount = topic.lessons.length;
                  const topicPct = totalCount > 0 ? Math.round((doneCount / totalCount) * 100) : 0;

                  return (
                    <Card key={topic.id} className="overflow-hidden">
                      <div className="flex flex-col justify-between gap-3 border-b border-slate-100 bg-slate-50/70 px-5 py-4 sm:flex-row sm:items-center">
                        <div className="space-y-1">
                          <div className="flex flex-wrap items-center gap-2">
                            <Badge
                              tone={
                                topic.track === 'common'
                                  ? 'blue'
                                  : topic.track === 'cs'
                                    ? 'indigo'
                                    : 'gold'
                              }
                            >
                              Chủ đề {topic.code}
                            </Badge>
                            <Badge tone="slate">{TOPIC_TRACK_LABELS[topic.track]}</Badge>
                            {(topicQuestionCounts?.[topic.id] ?? 0) > 0 && (
                              <Link
                                to={`/practice?topic=${topic.id}`}
                                className="inline-flex items-center gap-1 rounded-full bg-amber-100 px-2.5 py-0.5 text-[11px] font-bold text-amber-900 transition hover:bg-amber-200"
                              >
                                <ClipboardList className="h-3 w-3" />
                                Luyện {topicQuestionCounts?.[topic.id]} câu đề thi →
                              </Link>
                            )}
                          </div>
                          <h3 className="text-lg font-extrabold text-slate-900">{topic.title}</h3>
                          {topic.description && (
                            <p className="text-xs text-slate-600">{topic.description}</p>
                          )}
                        </div>

                        <div className="w-full shrink-0 sm:w-44">
                          <div className="flex items-center justify-between text-xs font-semibold text-slate-600">
                            <span>Hoàn thành</span>
                            <span className="text-indigo-700">
                              {doneCount}/{totalCount} bài
                            </span>
                          </div>
                          <div className="mt-1.5 h-2 overflow-hidden rounded-full bg-slate-200">
                            <div
                              className="h-full rounded-full bg-gradient-to-r from-blue-600 to-indigo-600"
                              style={{ width: `${topicPct}%` }}
                            />
                          </div>
                        </div>
                      </div>

                      <CardContent className="p-0">
                        {topic.lessons.length === 0 ? (
                          <div className="px-5 py-6 text-sm text-slate-500">
                            Chủ đề này đang được giáo viên bổ sung bài học chi tiết.
                          </div>
                        ) : (
                          <div className="divide-y divide-slate-100">
                            {topic.lessons.map((lesson, idx) => {
                              const completed = lesson.progress?.status === 'completed';
                              const inProgress = lesson.progress?.status === 'in_progress';
                              const studySec = lesson.progress?.study_seconds ?? 0;

                              return (
                                <Link
                                  key={lesson.id}
                                  to={`/library/${topic.slug}/${lesson.slug}`}
                                  className="group flex flex-col justify-between gap-3 px-5 py-4 transition hover:bg-indigo-50/40 sm:flex-row sm:items-center"
                                >
                                  <div className="flex items-start gap-3.5">
                                    <div
                                      className={`mt-0.5 flex h-8 w-8 shrink-0 items-center justify-center rounded-xl text-xs font-bold ${
                                        completed
                                          ? 'bg-emerald-100 text-emerald-700'
                                          : inProgress
                                            ? 'bg-amber-100 text-amber-800'
                                            : 'bg-indigo-50 text-indigo-700'
                                      }`}
                                    >
                                      {completed ? (
                                        <CheckCircle2 className="h-4 w-4" />
                                      ) : (
                                        idx + 1
                                      )}
                                    </div>
                                    <div>
                                      <div className="flex flex-wrap items-center gap-2">
                                        <h4 className="font-bold text-slate-900 group-hover:text-indigo-700">
                                          {lesson.title}
                                        </h4>
                                        {lesson.is_key_lesson && (
                                          <Badge tone="gold">
                                            <Star className="h-3 w-3" />
                                            Trọng tâm
                                          </Badge>
                                        )}
                                      </div>
                                      {lesson.summary && (
                                        <p className="mt-0.5 line-clamp-2 text-xs text-slate-500">
                                          {lesson.summary}
                                        </p>
                                      )}
                                      <div className="mt-2 flex flex-wrap items-center gap-3 text-[11px] font-medium text-slate-500">
                                        <span className="inline-flex items-center gap-1">
                                          <Clock className="h-3.5 w-3.5" />~{lesson.estimated_minutes} phút
                                        </span>
                                        <span className="inline-flex items-center gap-1 text-indigo-600">
                                          <Zap className="h-3.5 w-3.5" />+{lesson.xp_reward} XP
                                        </span>
                                        {studySec > 0 && (
                                          <span>Đã học: {formatStudyDuration(studySec)}</span>
                                        )}
                                      </div>
                                    </div>
                                  </div>

                                  <div className="flex shrink-0 items-center gap-2 self-end sm:self-center">
                                    {completed ? (
                                      <Badge tone="green">Đã hoàn thành</Badge>
                                    ) : inProgress ? (
                                      <Badge tone="gold">Đang học</Badge>
                                    ) : (
                                      <Badge tone="slate">Bắt đầu</Badge>
                                    )}
                                    <ArrowRight className="h-4 w-4 text-slate-400 transition group-hover:translate-x-0.5 group-hover:text-indigo-600" />
                                  </div>
                                </Link>
                              );
                            })}
                          </div>
                        )}
                      </CardContent>
                    </Card>
                  );
                })}
              </div>
            </section>
          ))}
        </div>
      )}
    </div>
  );
}
