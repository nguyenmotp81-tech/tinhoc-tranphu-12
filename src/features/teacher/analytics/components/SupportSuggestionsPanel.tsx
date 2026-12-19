import {
  AlertTriangle,
  BookOpen,
  Clock,
  Send,
  Sparkles,
  TrendingUp,
  UserX,
} from 'lucide-react';
import { useState } from 'react';
import { EmptyState } from '@/components/common/EmptyState';
import { Badge } from '@/components/ui/Badge';
import { Button } from '@/components/ui/Button';
import { Card, CardContent, CardHeader } from '@/components/ui/Card';
import { cn } from '@/lib/utils';
import type { AssignmentType } from '@/types/domain';
import type { TeacherAnalytics } from '../../services/teacherAnalyticsService';

export interface AssignmentPreset {
  assignmentType?: AssignmentType;
  targetId?: string;
  title?: string;
  description?: string;
  studentIds?: string[];
  className?: string;
}

interface SupportSuggestionsPanelProps {
  groups: TeacherAnalytics['support_groups'] | undefined;
  onSelectStudent: (studentId: string) => void;
  onQuickAssign: (preset: AssignmentPreset) => void;
}

type SupportTab = 'not_started' | 'slow_progress' | 'weak_topics' | 'improving';

export function SupportSuggestionsPanel({
  groups,
  onSelectStudent,
  onQuickAssign,
}: SupportSuggestionsPanelProps) {
  const [tab, setTab] = useState<SupportTab>('not_started');

  const notStarted = groups?.not_started ?? [];
  const slowProgress = groups?.slow_progress ?? [];
  const weakTopics = groups?.weak_topics ?? [];
  const improving = groups?.improving ?? [];

  const tabs: Array<{
    id: SupportTab;
    label: string;
    count: number;
    icon: typeof UserX;
    tone: string;
  }> = [
    { id: 'not_started', label: 'Chưa học', count: notStarted.length, icon: UserX, tone: 'text-rose-600' },
    { id: 'slow_progress', label: 'Chậm tiến độ', count: slowProgress.length, icon: Clock, tone: 'text-amber-600' },
    { id: 'weak_topics', label: 'Yếu chủ đề', count: weakTopics.length, icon: AlertTriangle, tone: 'text-indigo-600' },
    { id: 'improving', label: 'Có tiến bộ', count: improving.length, icon: TrendingUp, tone: 'text-emerald-600' },
  ];

  return (
    <Card>
      <CardHeader className="flex-col items-stretch gap-3 sm:flex-row sm:items-center sm:justify-between">
        <div>
          <div className="flex items-center gap-2">
            <Sparkles className="h-5 w-5 text-amber-500" />
            <h2 className="text-base font-bold text-slate-900">Gợi ý hỗ trợ học sinh</h2>
          </div>
          <p className="mt-0.5 text-xs text-slate-500">
            Tự động phân nhóm từ dữ liệu học tập thật và gợi ý giao bài tập phù hợp từng đối tượng
          </p>
        </div>

        <div className="flex flex-wrap gap-1.5">
          {tabs.map((t) => {
            const Icon = t.icon;
            const active = tab === t.id;
            return (
              <button
                key={t.id}
                type="button"
                onClick={() => setTab(t.id)}
                className={cn(
                  'inline-flex cursor-pointer items-center gap-1.5 rounded-xl border px-3 py-1.5 text-xs font-semibold transition',
                  active
                    ? 'border-indigo-600 bg-indigo-600 text-white shadow-xs'
                    : 'border-slate-200 bg-white text-slate-700 hover:border-indigo-300',
                )}
              >
                <Icon className={cn('h-3.5 w-3.5', active ? 'text-amber-300' : t.tone)} />
                <span>{t.label}</span>
                <span
                  className={cn(
                    'rounded-full px-1.5 py-0.5 text-[10px] font-bold',
                    active ? 'bg-white/20 text-white' : 'bg-slate-100 text-slate-600',
                  )}
                >
                  {t.count}
                </span>
              </button>
            );
          })}
        </div>
      </CardHeader>

      <CardContent className="space-y-4">
        {/* 1. Chưa học */}
        {tab === 'not_started' && (
          <>
            {notStarted.length === 0 ? (
              <EmptyState
                icon={<BookOpen className="h-6 w-6" />}
                title="Tất cả học sinh đều đã tham gia học!"
                description="Không có học sinh nào chưa có hoạt động học tập trong phạm vi lọc hiện tại."
              />
            ) : (
              <>
                <div className="flex flex-col justify-between gap-2 rounded-2xl bg-rose-50/70 p-3.5 ring-1 ring-rose-200/70 sm:flex-row sm:items-center">
                  <p className="text-xs text-rose-900">
                    <strong>Gợi ý:</strong> Có <strong>{notStarted.length}</strong> học sinh chưa bắt đầu học. Nên nhắc các em đổi mật khẩu (nếu cần) và giao một bài lý thuyết ngắn để khởi động.
                  </p>
                  <Button
                    size="sm"
                    variant="primary"
                    leftIcon={<Send className="h-3.5 w-3.5" />}
                    onClick={() =>
                      onQuickAssign({
                        assignmentType: 'lesson',
                        title: 'Bài lý thuyết khởi động ôn thi Tin học 12',
                        description: 'Các em mở bài lý thuyết và hoàn thành câu kiểm tra nhanh cuối bài nhé.',
                        studentIds: notStarted.map((s) => s.student_id),
                      })
                    }
                  >
                    Giao bài cho nhóm này ({notStarted.length})
                  </Button>
                </div>

                <div className="divide-y divide-slate-100">
                  {notStarted.slice(0, 10).map((s) => (
                    <div
                      key={s.student_id}
                      className="flex flex-col justify-between gap-2 py-2.5 sm:flex-row sm:items-center"
                    >
                      <button
                        type="button"
                        onClick={() => onSelectStudent(s.student_id)}
                        className="cursor-pointer text-left hover:text-indigo-700"
                      >
                        <div className="flex flex-wrap items-center gap-2">
                          <span className="text-sm font-bold text-slate-900 underline-offset-2 hover:underline">
                            {s.full_name}
                          </span>
                          {s.class_name && <Badge tone="blue">{s.class_name}</Badge>}
                          {s.must_change_password && <Badge tone="gold">Chưa đổi MK đầu</Badge>}
                        </div>
                        <p className="text-xs text-slate-500">
                          @{s.username} • Chưa có bài học / luyện tập nào ({s.days_since_created} ngày từ lúc cấp tài khoản)
                        </p>
                      </button>
                      <Button
                        size="sm"
                        variant="outline"
                        leftIcon={<Send className="h-3.5 w-3.5" />}
                        onClick={() =>
                          onQuickAssign({
                            assignmentType: 'lesson',
                            title: `Nhiệm vụ khởi động — ${s.full_name}`,
                            studentIds: [s.student_id],
                          })
                        }
                      >
                        Giao bài riêng
                      </Button>
                    </div>
                  ))}
                </div>
              </>
            )}
          </>
        )}

        {/* 2. Chậm tiến độ */}
        {tab === 'slow_progress' && (
          <>
            {slowProgress.length === 0 ? (
              <EmptyState
                icon={<Clock className="h-6 w-6" />}
                title="Chưa có học sinh chậm tiến độ"
                description="Các học sinh đang tham gia học tập đều đặn và hoàn thành nhiệm vụ đúng hạn."
              />
            ) : (
              <>
                <div className="flex flex-col justify-between gap-2 rounded-2xl bg-amber-50/70 p-3.5 ring-1 ring-amber-200/70 sm:flex-row sm:items-center">
                  <p className="text-xs text-amber-900">
                    <strong>Gợi ý:</strong> Có <strong>{slowProgress.length}</strong> học sinh đang chậm tiến độ hoặc ngừng học gần đây. Giao bộ luyện tập ngắn 10 câu mức Biết–Hiểu giúp các em lấy lại nhịp học.
                  </p>
                  <Button
                    size="sm"
                    variant="primary"
                    leftIcon={<Send className="h-3.5 w-3.5" />}
                    onClick={() =>
                      onQuickAssign({
                        assignmentType: 'practice_topic',
                        title: 'Ôn tập củng cố kiến thức cơ bản',
                        description: 'Hoàn thành 10 câu luyện tập để củng cố kiến thức nền.',
                        studentIds: slowProgress.map((s) => s.student_id),
                      })
                    }
                  >
                    Giao ôn tập cho nhóm ({slowProgress.length})
                  </Button>
                </div>

                <div className="divide-y divide-slate-100">
                  {slowProgress.slice(0, 10).map((s) => (
                    <div
                      key={s.student_id}
                      className="flex flex-col justify-between gap-2 py-2.5 sm:flex-row sm:items-center"
                    >
                      <button
                        type="button"
                        onClick={() => onSelectStudent(s.student_id)}
                        className="cursor-pointer text-left"
                      >
                        <div className="flex flex-wrap items-center gap-2">
                          <span className="text-sm font-bold text-slate-900 hover:text-indigo-700 hover:underline">
                            {s.full_name}
                          </span>
                          {s.class_name && <Badge tone="blue">{s.class_name}</Badge>}
                          <span className="text-xs text-slate-500">
                            {s.lessons_completed} bài • {s.practice_answered} câu
                          </span>
                        </div>
                        <div className="mt-1 flex flex-wrap gap-1.5">
                          {s.reasons.map((reason) => (
                            <Badge key={reason} tone="rose">
                              {reason}
                            </Badge>
                          ))}
                        </div>
                      </button>
                      <Button
                        size="sm"
                        variant="outline"
                        leftIcon={<Send className="h-3.5 w-3.5" />}
                        onClick={() =>
                          onQuickAssign({
                            assignmentType: 'practice_topic',
                            title: `Ôn tập củng cố — ${s.full_name}`,
                            studentIds: [s.student_id],
                          })
                        }
                      >
                        Giao bài
                      </Button>
                    </div>
                  ))}
                </div>
              </>
            )}
          </>
        )}

        {/* 3. Yếu ở một số chủ đề */}
        {tab === 'weak_topics' && (
          <>
            {weakTopics.length === 0 ? (
              <EmptyState
                icon={<AlertTriangle className="h-6 w-6" />}
                title="Chưa phát hiện lỗ hổng chủ đề"
                description="Hệ thống tự động cảnh báo khi học sinh làm từ 3 câu trở lên trong một chủ đề với tỷ lệ đúng dưới 60%."
              />
            ) : (
              <div className="divide-y divide-slate-100">
                {weakTopics.map((w) => (
                  <div
                    key={`${w.student_id}-${w.topic_id}`}
                    className="flex flex-col justify-between gap-2 py-2.5 sm:flex-row sm:items-center"
                  >
                    <button
                      type="button"
                      onClick={() => onSelectStudent(w.student_id)}
                      className="cursor-pointer text-left"
                    >
                      <div className="flex flex-wrap items-center gap-2">
                        <span className="text-sm font-bold text-slate-900 hover:text-indigo-700 hover:underline">
                          {w.full_name}
                        </span>
                        {w.class_name && <Badge tone="blue">{w.class_name}</Badge>}
                        <Badge tone="rose">
                          {w.topic_code}: {w.accuracy}% đúng ({w.attempts} câu)
                        </Badge>
                      </div>
                      <p className="mt-0.5 text-xs text-slate-500">
                        Chủ đề cần củng cố: {w.topic_title}
                      </p>
                    </button>
                    <Button
                      size="sm"
                      variant="primary"
                      leftIcon={<Send className="h-3.5 w-3.5" />}
                      onClick={() =>
                        onQuickAssign({
                          assignmentType: 'practice_topic',
                          targetId: w.topic_id,
                          title: `Luyện củng cố Chủ đề ${w.topic_code} — ${w.full_name}`,
                          description: `Ôn lại lý thuyết và hoàn thành 10 câu hỏi Chủ đề ${w.topic_code} (${w.topic_title}).`,
                          studentIds: [w.student_id],
                        })
                      }
                    >
                      Giao luyện chủ đề này
                    </Button>
                  </div>
                ))}
              </div>
            )}
          </>
        )}

        {/* 4. Học sinh có kết quả tiến bộ */}
        {tab === 'improving' && (
          <>
            {improving.length === 0 ? (
              <EmptyState
                icon={<TrendingUp className="h-6 w-6" />}
                title="Chưa ghi nhận mốc bứt phá tuần này"
                description="Học sinh có XP tuần tăng từ +30 XP so với tuần trước hoặc điểm thi đề sau tăng từ +0,5 điểm sẽ hiện ở đây."
              />
            ) : (
              <>
                <div className="flex flex-col justify-between gap-2 rounded-2xl bg-emerald-50/70 p-3.5 ring-1 ring-emerald-200/70 sm:flex-row sm:items-center">
                  <p className="text-xs text-emerald-900">
                    <strong>Gợi ý:</strong> Có <strong>{improving.length}</strong> học sinh đang tiến bộ rõ rệt! Nên khen ngợi trên lớp và giao thêm đề thi thử để các em rèn kỹ năng đạt 8–9+.
                  </p>
                  <Button
                    size="sm"
                    variant="primary"
                    leftIcon={<Send className="h-3.5 w-3.5" />}
                    onClick={() =>
                      onQuickAssign({
                        assignmentType: 'exam',
                        title: 'Thử thách đề thi nâng cao cho nhóm tiến bộ',
                        description: 'Chúc mừng các em đã tiến bộ rất tốt! Hãy thử sức với đề thi thử này nhé.',
                        studentIds: improving.map((s) => s.student_id),
                      })
                    }
                  >
                    Giao đề thử thách ({improving.length})
                  </Button>
                </div>

                <div className="divide-y divide-slate-100">
                  {improving.map((s) => (
                    <div
                      key={s.student_id}
                      className="flex flex-col justify-between gap-2 py-2.5 sm:flex-row sm:items-center"
                    >
                      <button
                        type="button"
                        onClick={() => onSelectStudent(s.student_id)}
                        className="cursor-pointer text-left"
                      >
                        <div className="flex flex-wrap items-center gap-2">
                          <span className="text-sm font-bold text-slate-900 hover:text-indigo-700 hover:underline">
                            {s.full_name}
                          </span>
                          {s.class_name && <Badge tone="blue">{s.class_name}</Badge>}
                          {s.xp_delta > 0 && <Badge tone="green">+{s.xp_delta} XP so với tuần trước</Badge>}
                          {s.score_delta !== null && s.score_delta >= 0.5 && (
                            <Badge tone="gold">Điểm thi +{s.score_delta}đ</Badge>
                          )}
                        </div>
                        <p className="text-xs text-slate-500">
                          @{s.username} • Cấp {s.level} • Tổng {s.xp.toLocaleString('vi-VN')} XP
                        </p>
                      </button>
                      <Button
                        size="sm"
                        variant="outline"
                        leftIcon={<Send className="h-3.5 w-3.5" />}
                        onClick={() =>
                          onQuickAssign({
                            assignmentType: 'exam',
                            title: `Đề luyện nâng cao — ${s.full_name}`,
                            studentIds: [s.student_id],
                          })
                        }
                      >
                        Giao đề
                      </Button>
                    </div>
                  ))}
                </div>
              </>
            )}
          </>
        )}
      </CardContent>
    </Card>
  );
}
