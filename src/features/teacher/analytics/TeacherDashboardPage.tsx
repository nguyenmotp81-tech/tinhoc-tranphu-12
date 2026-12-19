import {
  ArrowRight,
  Award,
  BookCheck,
  BookOpen,
  Download,
  FileSpreadsheet,
  Send,
  UserCheck,
  Users,
  UserX,
} from 'lucide-react';
import { useState } from 'react';
import { Link } from 'react-router-dom';
import { EmptyState } from '@/components/common/EmptyState';
import { ErrorState } from '@/components/common/ErrorState';
import { Badge } from '@/components/ui/Badge';
import { Button } from '@/components/ui/Button';
import { Card, CardContent, CardHeader } from '@/components/ui/Card';
import { Select } from '@/components/ui/Select';
import { Skeleton } from '@/components/ui/Skeleton';
import { useToast } from '@/components/ui/useToast';
import { TOPIC_TRACK_LABELS } from '@/lib/constants';
import { getErrorMessage } from '@/lib/utils';
import { CreateAssignmentModal } from '../assignments/components/CreateAssignmentModal';
import { StudentDetailDrawer } from '../classes/StudentDetailDrawer';
import { useStudentsTopicStats } from '../hooks/useTeacher';
import { useTeacherAnalytics } from '../hooks/useTeacherAnalytics';
import {
  exportStudentsReportCsv,
  exportStudentsReportExcel,
} from '../services/teacherExport';
import { fetchStudentsProgress } from '../services/teacherService';
import {
  SupportSuggestionsPanel,
  type AssignmentPreset,
} from './components/SupportSuggestionsPanel';
import { TeacherAnalyticsCharts } from './components/TeacherAnalyticsCharts';

export function TeacherDashboardPage() {
  const { toast } = useToast();
  const [classFilter, setClassFilter] = useState<string>('');
  const [selectedStudentId, setSelectedStudentId] = useState<string | null>(null);
  const [assignPreset, setAssignPreset] = useState<AssignmentPreset | null>(null);
  const [assignOpen, setAssignOpen] = useState(false);
  const [exporting, setExporting] = useState<'csv' | 'excel' | null>(null);

  const {
    data: analytics,
    isLoading: loadingAnalytics,
    error: analyticsError,
    refetch: refetchAnalytics,
  } = useTeacherAnalytics(classFilter);
  const { data: topicStats, isLoading: loadingTopics } = useStudentsTopicStats(classFilter);

  const summary = analytics?.summary;

  const openAssign = (preset?: AssignmentPreset) => {
    setAssignPreset(preset ?? null);
    setAssignOpen(true);
  };

  const handleExport = async (kind: 'csv' | 'excel') => {
    setExporting(kind);
    try {
      const rows = await fetchStudentsProgress(classFilter, true);
      const totalLessons = summary?.total_published_lessons ?? 0;
      if (kind === 'excel') {
        exportStudentsReportExcel(classFilter, rows, totalLessons, topicStats ?? []);
        toast({
          variant: 'success',
          title: 'Đã xuất báo cáo Excel (.xls)',
          description: 'Gồm trang tính Tiến độ học sinh và Kết quả theo chủ đề.',
        });
      } else {
        exportStudentsReportCsv(classFilter, rows, totalLessons);
        toast({
          variant: 'success',
          title: 'Đã xuất báo cáo CSV',
          description: 'Tệp UTF-8 BOM mở chuẩn tiếng Việt trong Excel.',
        });
      }
    } catch (err) {
      toast({
        variant: 'error',
        title: 'Xuất báo cáo thất bại',
        description: getErrorMessage(err),
      });
    } finally {
      setExporting(null);
    }
  };

  if (analyticsError) {
    return (
      <ErrorState
        message={getErrorMessage(analyticsError)}
        onRetry={() => void refetchAnalytics()}
      />
    );
  }

  return (
    <div className="space-y-6">
      {assignOpen && (
        <CreateAssignmentModal
          open
          preset={assignPreset}
          onClose={() => {
            setAssignOpen(false);
            setAssignPreset(null);
          }}
        />
      )}

      <StudentDetailDrawer
        studentId={selectedStudentId}
        onClose={() => setSelectedStudentId(null)}
        onAssignStudent={(preset) => {
          setSelectedStudentId(null);
          openAssign(preset);
        }}
      />

      {/* Header + lọc theo lớp + xuất báo cáo + giao bài nhanh */}
      <div className="flex flex-col justify-between gap-4 lg:flex-row lg:items-end">
        <div>
          <p className="text-xs font-bold tracking-wider text-indigo-600 uppercase">
            Dashboard Giáo viên — Dữ liệu thực tế
          </p>
          <h1 className="mt-1 text-2xl font-extrabold text-slate-900">
            Tổng quan &amp; Phân tích ôn tập học sinh
          </h1>
          <p className="text-sm text-slate-500">
            Theo dõi sát từng học sinh, phát hiện lỗ hổng kiến thức và giao nhiệm vụ ôn tập mục tiêu
          </p>
        </div>

        <div className="flex flex-wrap items-end gap-2">
          <div className="w-48">
            <Select
              label="Lọc theo lớp"
              value={classFilter}
              onChange={(e) => setClassFilter(e.target.value)}
            >
              <option value="">Tất cả học sinh</option>
              {(summary?.available_classes ?? []).map((clsName) => (
                <option key={clsName} value={clsName}>
                  Lớp {clsName}
                </option>
              ))}
              <option value="__UNSET__">Chưa khai báo lớp</option>
            </Select>
          </div>
          <Button
            variant="outline"
            size="sm"
            isLoading={exporting === 'excel'}
            leftIcon={<FileSpreadsheet className="h-4 w-4 text-emerald-600" />}
            onClick={() => void handleExport('excel')}
          >
            Xuất Excel
          </Button>
          <Button
            variant="outline"
            size="sm"
            isLoading={exporting === 'csv'}
            leftIcon={<Download className="h-4 w-4" />}
            onClick={() => void handleExport('csv')}
          >
            Xuất CSV
          </Button>
          <Button
            variant="primary"
            size="sm"
            leftIcon={<Send className="h-4 w-4" />}
            onClick={() => openAssign(classFilter && classFilter !== '__UNSET__' ? { className: classFilter } : undefined)}
          >
            Giao nhiệm vụ
          </Button>
        </div>
      </div>

      {/* 1. TỔNG QUAN — 5 thẻ KPI chính */}
      <div className="grid gap-4 sm:grid-cols-2 lg:grid-cols-5">
        {loadingAnalytics ? (
          <>
            <Skeleton className="h-28 w-full" />
            <Skeleton className="h-28 w-full" />
            <Skeleton className="h-28 w-full" />
            <Skeleton className="h-28 w-full" />
            <Skeleton className="h-28 w-full" />
          </>
        ) : (
          <>
            <Card>
              <CardContent className="flex items-center justify-between gap-2">
                <div>
                  <p className="text-xs font-semibold text-slate-500">Tổng số học sinh</p>
                  <p className="mt-1 text-2xl font-extrabold text-slate-900">
                    {summary?.student_count ?? 0}
                  </p>
                  <p className="mt-0.5 text-[11px] text-slate-500">
                    {classFilter === '__UNSET__'
                      ? 'Chưa khai báo lớp'
                      : classFilter
                        ? `Lớp ${classFilter}`
                        : 'Toàn hệ thống'}
                  </p>
                </div>
                <div className="flex h-10 w-10 shrink-0 items-center justify-center rounded-xl bg-blue-50 text-blue-600">
                  <Users className="h-5 w-5" />
                </div>
              </CardContent>
            </Card>

            <Card>
              <CardContent className="flex items-center justify-between gap-2">
                <div>
                  <p className="text-xs font-semibold text-slate-500">Đã tham gia học</p>
                  <p className="mt-1 text-2xl font-extrabold text-emerald-600">
                    {summary?.active_students_count ?? 0}
                  </p>
                  <p className="mt-0.5 text-[11px] text-slate-500">
                    Tuần này: {summary?.active_this_week ?? 0} HS
                  </p>
                </div>
                <div className="flex h-10 w-10 shrink-0 items-center justify-center rounded-xl bg-emerald-50 text-emerald-600">
                  <UserCheck className="h-5 w-5" />
                </div>
              </CardContent>
            </Card>

            <Card>
              <CardContent className="flex items-center justify-between gap-2">
                <div>
                  <p className="text-xs font-semibold text-slate-500">Học sinh chưa học</p>
                  <p className="mt-1 text-2xl font-extrabold text-rose-600">
                    {summary?.inactive_students_count ?? 0}
                  </p>
                  <p className="mt-0.5 text-[11px] text-slate-500">Cần nhắc bắt đầu</p>
                </div>
                <div className="flex h-10 w-10 shrink-0 items-center justify-center rounded-xl bg-rose-50 text-rose-600">
                  <UserX className="h-5 w-5" />
                </div>
              </CardContent>
            </Card>

            <Card>
              <CardContent className="flex items-center justify-between gap-2">
                <div>
                  <p className="text-xs font-semibold text-slate-500">Bài học hoàn thành</p>
                  <p className="mt-1 text-2xl font-extrabold text-indigo-700">
                    {(summary?.total_lessons_completed ?? 0).toLocaleString('vi-VN')}
                  </p>
                  <p className="mt-0.5 text-[11px] text-slate-500">
                    Trên {summary?.total_published_lessons ?? 0} bài lý thuyết
                  </p>
                </div>
                <div className="flex h-10 w-10 shrink-0 items-center justify-center rounded-xl bg-indigo-50 text-indigo-600">
                  <BookCheck className="h-5 w-5" />
                </div>
              </CardContent>
            </Card>

            <Card>
              <CardContent className="flex items-center justify-between gap-2">
                <div>
                  <p className="text-xs font-semibold text-slate-500">Điểm trung bình</p>
                  <p className="mt-1 text-2xl font-extrabold text-amber-600">
                    {summary?.avg_exam_score !== null && summary?.avg_exam_score !== undefined
                      ? summary.avg_exam_score.toFixed(2)
                      : '—'}
                  </p>
                  <p className="mt-0.5 text-[11px] text-slate-500">
                    Thang 10 (lượt đầu)
                  </p>
                </div>
                <div className="flex h-10 w-10 shrink-0 items-center justify-center rounded-xl bg-amber-50 text-amber-600">
                  <Award className="h-5 w-5" />
                </div>
              </CardContent>
            </Card>
          </>
        )}
      </div>

      {/* Tỷ lệ hoàn thành từng chủ đề */}
      <Card>
        <CardHeader className="flex-col items-stretch gap-3 sm:flex-row sm:items-center sm:justify-between">
          <div>
            <h2 className="text-base font-bold text-slate-900">Tỷ lệ hoàn thành từng chủ đề</h2>
            <p className="text-xs text-slate-500">
              Hiển thị tỷ lệ hoàn thành lý thuyết, độ chính xác luyện tập và độ chính xác trong đề thi của từng chủ đề
            </p>
          </div>
          <div className="flex items-center gap-2">
            <Link to="/teacher/students">
              <Button variant="outline" size="sm" rightIcon={<ArrowRight className="h-4 w-4" />}>
                Theo dõi từng học sinh
              </Button>
            </Link>
            <Link to="/teacher/assignments">
              <Button variant="outline" size="sm">
                Quản lý nhiệm vụ
              </Button>
            </Link>
          </div>
        </CardHeader>
        <CardContent>
          {loadingTopics ? (
            <div className="grid gap-3 sm:grid-cols-2 lg:grid-cols-3">
              <Skeleton className="h-24 w-full" />
              <Skeleton className="h-24 w-full" />
              <Skeleton className="h-24 w-full" />
            </div>
          ) : !topicStats || topicStats.length === 0 ? (
            <EmptyState
              icon={<BookOpen className="h-6 w-6" />}
              title="Chưa có dữ liệu chủ đề"
              description="Thống kê từng chủ đề sẽ tự cập nhật khi học sinh bắt đầu học và luyện tập."
            />
          ) : (
            <div className="grid gap-3 sm:grid-cols-2 lg:grid-cols-3">
              {topicStats.map((topic) => {
                const lessonRate = topic.lesson_completion_rate ?? 0;
                return (
                  <div
                    key={topic.topic_id}
                    className="rounded-2xl border border-slate-200/80 bg-slate-50/60 p-3.5"
                  >
                    <div className="flex items-center justify-between gap-2">
                      <Badge tone={topic.track === 'common' ? 'blue' : 'gold'}>
                        {topic.code} • {TOPIC_TRACK_LABELS[topic.track]}
                      </Badge>
                      <span className="text-xs font-extrabold text-indigo-700">
                        {topic.lesson_completion_rate !== null ? `${topic.lesson_completion_rate}%` : '0%'}
                      </span>
                    </div>
                    <p className="mt-1.5 line-clamp-1 text-sm font-bold text-slate-900">
                      {topic.title}
                    </p>
                    <div className="mt-2 h-2 overflow-hidden rounded-full bg-slate-200">
                      <div
                        className="h-full rounded-full bg-gradient-to-r from-blue-600 to-indigo-600"
                        style={{ width: `${Math.min(100, lessonRate)}%` }}
                      />
                    </div>
                    <div className="mt-2 flex items-center justify-between text-[11px] text-slate-500">
                      <span>
                        Luyện tập:{' '}
                        <strong className="text-slate-700">
                          {topic.practice_accuracy !== null
                            ? `${topic.practice_accuracy}% (${topic.practice_attempts})`
                            : 'Chưa làm'}
                        </strong>
                      </span>
                      <span>
                        Thi:{' '}
                        <strong className="text-slate-700">
                          {topic.exam_accuracy !== null ? `${topic.exam_accuracy}%` : '—'}
                        </strong>
                      </span>
                    </div>
                  </div>
                );
              })}
            </div>
          )}
        </CardContent>
      </Card>

      {/* 3. PHÂN TÍCH KẾT QUẢ (4 biểu đồ Recharts thực tế) */}
      <TeacherAnalyticsCharts
        analytics={analytics}
        topicStats={topicStats}
        classFilter={classFilter}
        isLoading={loadingAnalytics || loadingTopics}
      />

      {/* 4. GỢI Ý HỖ TRỢ TỰ ĐỘNG */}
      <SupportSuggestionsPanel
        groups={analytics?.support_groups}
        onSelectStudent={(id) => setSelectedStudentId(id)}
        onQuickAssign={(preset) => openAssign(preset)}
      />
    </div>
  );
}
