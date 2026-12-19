import { BookOpen, Shuffle, Sparkles, Target } from 'lucide-react';
import { useEffect, useState } from 'react';
import { Link, useSearchParams } from 'react-router-dom';
import { ErrorState } from '@/components/common/ErrorState';
import { Badge } from '@/components/ui/Badge';
import { Card, CardContent } from '@/components/ui/Card';
import { Skeleton } from '@/components/ui/Skeleton';
import { useAuth } from '@/features/auth/hooks/useAuth';
import {
  GRADE_LEVEL_LABELS,
  GRADE_LEVELS,
  STUDY_TRACK_LABELS,
  TOPIC_TRACK_LABELS,
  toGradeLevel,
} from '@/lib/constants';
import { getErrorMessage } from '@/lib/utils';
import type { GradeLevel } from '@/types/domain';
import { PracticeHistoryPanel } from '../components/PracticeHistoryPanel';
import { TopicPracticeArena } from '../components/TopicPracticeArena';
import { usePracticeTopics, useTopicQuestionCounts } from '../hooks/usePractice';

export function PracticePage() {
  const { profile } = useAuth();
  const [searchParams, setSearchParams] = useSearchParams();
  const [gradeFilter, setGradeFilter] = useState<'all' | GradeLevel>('all');

  const { data: topics, isLoading, error, refetch } = usePracticeTopics();
  const { data: counts } = useTopicQuestionCounts();

  const selectedTopicId = searchParams.get('topic');
  const userTrack = profile?.track ?? 'ict';

  const visibleTopics = (topics ?? []).filter((t) => {
    if (gradeFilter !== 'all' && toGradeLevel(t.grade_level) !== gradeFilter) return false;
    return true;
  });

  // Mặc định chọn chủ đề đầu tiên nếu chưa chọn trên URL
  useEffect(() => {
    if (!selectedTopicId && visibleTopics.length > 0) {
      setSearchParams({ topic: visibleTopics[0].id }, { replace: true });
    }
  }, [selectedTopicId, visibleTopics, setSearchParams]);

  const isAllTopics = selectedTopicId === 'all';
  const activeTopic = isAllTopics
    ? null
    : ((topics ?? []).find((t) => t.id === selectedTopicId) ?? visibleTopics[0] ?? null);

  const totalBankQuestions = Object.values(counts ?? {}).reduce((a, b) => a + b, 0);

  return (
    <div className="space-y-6">
      <section className="rounded-3xl bg-gradient-to-br from-indigo-700 via-blue-700 to-blue-900 p-6 text-white shadow-md shadow-indigo-200/70">
        <div className="flex flex-col justify-between gap-4 md:flex-row md:items-center">
          <div>
            <span className="inline-flex items-center gap-1.5 rounded-full bg-white/15 px-3 py-1 text-xs font-semibold text-amber-300">
              <Sparkles className="h-3.5 w-3.5" />
              Ngân hàng câu hỏi đề thi các tỉnh • {STUDY_TRACK_LABELS[userTrack]}
            </span>
            <h1 className="mt-3 text-2xl font-extrabold sm:text-3xl">
              Luyện tập theo Chủ đề &amp; Mức độ
            </h1>
            <p className="mt-1 max-w-2xl text-sm text-blue-100">
              Tổng hợp câu hỏi trắc nghiệm và Đúng/Sai từ đề thi thử các Sở GD&amp;ĐT trên cả nước,
              phân loại chi tiết theo từng chủ đề lớp 12, 11 và 10.
            </p>
          </div>
          <div className="rounded-2xl bg-white/12 px-5 py-3.5 text-center ring-1 ring-white/20">
            <p className="text-2xl font-extrabold text-amber-300">{totalBankQuestions}</p>
            <p className="text-xs text-blue-100">Câu hỏi đã phân loại</p>
          </div>
        </div>
      </section>

      {isLoading ? (
        <div className="grid gap-6 lg:grid-cols-12">
          <Skeleton className="h-96 lg:col-span-4" />
          <Skeleton className="h-96 lg:col-span-8" />
        </div>
      ) : error ? (
        <ErrorState message={getErrorMessage(error)} onRetry={() => void refetch()} />
      ) : (
        <div className="grid items-start gap-6 lg:grid-cols-12">
          {/* Cột trái: Danh sách 11 chủ đề phân theo lớp */}
          <aside className="space-y-3 lg:col-span-4">
            <Card>
              <CardContent className="space-y-3 p-4">
                <div className="flex items-center justify-between">
                  <h2 className="flex items-center gap-2 text-sm font-extrabold text-slate-900">
                    <Target className="h-4 w-4 text-indigo-600" />
                    Chọn chủ đề luyện tập
                  </h2>
                  <Link
                    to="/library"
                    className="inline-flex items-center gap-1 text-xs font-semibold text-blue-600 hover:underline"
                  >
                    <BookOpen className="h-3.5 w-3.5" />
                    Xem lý thuyết
                  </Link>
                </div>

                <div className="flex flex-wrap gap-1">
                  {(['all', ...GRADE_LEVELS] as const).map((g) => (
                    <button
                      key={g}
                      type="button"
                      onClick={() => setGradeFilter(g)}
                      className={`rounded-lg px-2.5 py-1 text-xs font-semibold transition cursor-pointer ${
                        gradeFilter === g
                          ? 'bg-blue-700 text-white'
                          : 'bg-slate-100 text-slate-600 hover:bg-blue-50'
                      }`}
                    >
                      {g === 'all' ? 'Tất cả' : GRADE_LEVEL_LABELS[g]}
                    </button>
                  ))}
                </div>

                <div className="space-y-1.5">
                  <button
                    type="button"
                    onClick={() => setSearchParams({ topic: 'all' })}
                    className={`flex w-full cursor-pointer items-center justify-between gap-2 rounded-xl border p-3 text-left transition ${
                      isAllTopics
                        ? 'border-indigo-500 bg-indigo-50/90 ring-1 ring-indigo-300'
                        : 'border-dashed border-indigo-300 bg-white hover:bg-indigo-50/60'
                    }`}
                  >
                    <span className="flex items-center gap-2 text-xs font-bold text-indigo-800">
                      <Shuffle className="h-4 w-4" />
                      Luyện ngẫu nhiên tất cả chủ đề
                    </span>
                    <span className="shrink-0 rounded-full bg-amber-100 px-2 py-0.5 text-[11px] font-bold text-amber-900">
                      {totalBankQuestions} câu
                    </span>
                  </button>
                  {visibleTopics.map((topic) => {
                    const isSelected = activeTopic?.id === topic.id;
                    const qCount = counts?.[topic.id] ?? 0;

                    return (
                      <button
                        key={topic.id}
                        type="button"
                        onClick={() => setSearchParams({ topic: topic.id })}
                        className={`w-full rounded-xl border p-3 text-left transition cursor-pointer ${
                          isSelected
                            ? 'border-indigo-500 bg-indigo-50/90 ring-1 ring-indigo-300'
                            : 'border-slate-200/80 bg-white hover:border-indigo-300 hover:bg-slate-50'
                        }`}
                      >
                        <div className="flex items-center justify-between gap-2">
                          <div className="flex flex-wrap items-center gap-1.5">
                            <Badge
                              tone={
                                topic.track === 'common'
                                  ? 'blue'
                                  : topic.track === 'cs'
                                    ? 'indigo'
                                    : 'gold'
                              }
                            >
                              {topic.code}
                            </Badge>
                            <span className="text-[11px] font-medium text-slate-500">
                              {TOPIC_TRACK_LABELS[topic.track]}
                            </span>
                          </div>
                          <span className="shrink-0 rounded-full bg-amber-100 px-2 py-0.5 text-[11px] font-bold text-amber-900">
                            {qCount} câu
                          </span>
                        </div>
                        <p className="mt-1.5 line-clamp-2 text-xs font-bold text-slate-900">
                          {topic.title}
                        </p>
                      </button>
                    );
                  })}
                </div>
              </CardContent>
            </Card>
            <PracticeHistoryPanel topics={topics ?? []} />
          </aside>

          {/* Cột phải: Khu vực làm câu hỏi */}
          <main className="lg:col-span-8">
            {isAllTopics && <TopicPracticeArena topicId={null} />}
            {activeTopic && (
              <TopicPracticeArena
                topicId={activeTopic.id}
                topicCode={activeTopic.code}
                topicTitle={activeTopic.title}
              />
            )}
          </main>
        </div>
      )}
    </div>
  );
}
