import {
  AlertTriangle,
  ArrowRight,
  Award,
  BarChart3,
  BookOpen,
  UserCheck,
  Users,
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
import { ATTENTION_REASON_LABELS, TOPIC_TRACK_LABELS } from '@/lib/constants';
import { getErrorMessage } from '@/lib/utils';
import {
  useStudentsOverview,
  useStudentsProgress,
  useStudentsTopicStats,
} from '../hooks/useTeacher';

export function TeacherDashboardPage() {
  const [classFilter, setClassFilter] = useState<string>('');

  const {
    data: overview,
    isLoading: loadingOverview,
    error: overviewError,
    refetch: refetchOverview,
  } = useStudentsOverview(classFilter);
  const { data: students, isLoading: loadingStudents } = useStudentsProgress(classFilter);
  const { data: topicStats, isLoading: loadingTopics } = useStudentsTopicStats(classFilter);

  const attentionStudents = (students ?? []).filter(
    (s) => s.needs_attention || s.must_change_password,
  );

  if (overviewError) {
    return (
      <ErrorState
        message={getErrorMessage(overviewError)}
        onRetry={() => void refetchOverview()}
      />
    );
  }

  return (
    <div className="space-y-6">
      {/* Header + lọc nhanh theo lớp học sinh tự khai báo */}
      <div className="flex flex-col justify-between gap-4 sm:flex-row sm:items-end">
        <div>
          <p className="text-xs font-bold tracking-wider text-indigo-600 uppercase">
            Dashboard Giáo viên
          </p>
          <h1 className="mt-1 text-2xl font-extrabold text-slate-900">
            Tổng quan tiến trình học sinh
          </h1>
          <p className="text-sm text-slate-500">
            Theo dõi trực tiếp từng học sinh • Có thể lọc theo tên lớp học sinh tự khai báo
          </p>
        </div>

        <div className="flex flex-wrap items-end gap-3">
          <div className="w-52">
            <Select
              label="Lọc theo lớp khai báo"
              value={classFilter}
              onChange={(e) => setClassFilter(e.target.value)}
            >
              <option value="">Tất cả học sinh</option>
              {(overview?.available_classes ?? []).map((clsName) => (
                <option key={clsName} value={clsName}>
                  Lớp {clsName}
                </option>
              ))}
              <option value="__UNSET__">Chưa khai báo lớp</option>
            </Select>
          </div>
          <Link to="/teacher/students">
            <Button variant="primary" rightIcon={<ArrowRight className="h-4 w-4" />}>
              Quản lý học sinh
            </Button>
          </Link>
        </div>
      </div>

      {/* 4 thẻ KPI chính */}
      <div className="grid gap-4 sm:grid-cols-2 lg:grid-cols-4">
        {loadingOverview ? (
          <>
            <Skeleton className="h-28 w-full" />
            <Skeleton className="h-28 w-full" />
            <Skeleton className="h-28 w-full" />
            <Skeleton className="h-28 w-full" />
          </>
        ) : (
          <>
            <Card>
              <CardContent className="flex items-center justify-between">
                <div>
                  <p className="text-xs font-semibold text-slate-500">Tổng học sinh</p>
                  <p className="mt-1 text-3xl font-extrabold text-slate-900">
                    {overview?.student_count ?? 0}
                  </p>
                  <p className="mt-1 text-xs text-slate-500">
                    {classFilter === '__UNSET__'
                      ? 'Chưa khai báo lớp'
                      : classFilter
                        ? `Lớp ${classFilter}`
                        : 'Toàn hệ thống'}
                  </p>
                </div>
                <div className="flex h-12 w-12 items-center justify-center rounded-2xl bg-blue-50 text-blue-600">
                  <Users className="h-6 w-6" />
                </div>
              </CardContent>
            </Card>

            <Card>
              <CardContent className="flex items-center justify-between">
                <div>
                  <p className="text-xs font-semibold text-slate-500">Hoạt động tuần này</p>
                  <p className="mt-1 text-3xl font-extrabold text-indigo-700">
                    {overview?.active_this_week ?? 0}
                  </p>
                  <p className="mt-1 text-xs text-slate-500">
                    / {overview?.student_count ?? 0} học sinh
                  </p>
                </div>
                <div className="flex h-12 w-12 items-center justify-center rounded-2xl bg-indigo-50 text-indigo-600">
                  <UserCheck className="h-6 w-6" />
                </div>
              </CardContent>
            </Card>

            <Card>
              <CardContent className="flex items-center justify-between">
                <div>
                  <p className="text-xs font-semibold text-slate-500">Điểm thi thử TB</p>
                  <p className="mt-1 text-3xl font-extrabold text-amber-600">
                    {overview?.avg_exam_score !== null && overview?.avg_exam_score !== undefined
                      ? overview.avg_exam_score.toFixed(2)
                      : '—'}
                  </p>
                  <p className="mt-1 text-xs text-slate-500">Tính theo lượt làm đầu</p>
                </div>
                <div className="flex h-12 w-12 items-center justify-center rounded-2xl bg-amber-50 text-amber-600">
                  <Award className="h-6 w-6" />
                </div>
              </CardContent>
            </Card>

            <Card>
              <CardContent className="flex items-center justify-between">
                <div>
                  <p className="text-xs font-semibold text-slate-500">Cần quan tâm</p>
                  <p className="mt-1 text-3xl font-extrabold text-rose-600">
                    {overview?.needs_attention_count ?? 0}
                  </p>
                  <p className="mt-1 text-xs text-slate-500">Ít hoạt động / điểm thấp</p>
                </div>
                <div className="flex h-12 w-12 items-center justify-center rounded-2xl bg-rose-50 text-rose-600">
                  <AlertTriangle className="h-6 w-6" />
                </div>
              </CardContent>
            </Card>
          </>
        )}
      </div>

      {/* 2 bảng phân tích gọn gàng */}
      <div className="grid gap-6 lg:grid-cols-12">
        <Card className="lg:col-span-7">
          <CardHeader>
            <div>
              <h2 className="text-base font-bold text-slate-900">Học sinh cần quan tâm</h2>
              <p className="text-xs text-slate-500">
                Gồm học sinh chưa đổi mật khẩu ban đầu, ít hoạt động hoặc điểm thấp
              </p>
            </div>
            <AlertTriangle className="h-5 w-5 text-amber-500" />
          </CardHeader>
          <CardContent>
            {loadingStudents ? (
              <div className="space-y-3">
                <Skeleton className="h-14 w-full" />
                <Skeleton className="h-14 w-full" />
              </div>
            ) : attentionStudents.length === 0 ? (
              <EmptyState
                icon={<UserCheck className="h-6 w-6" />}
                title="Chưa có học sinh cần nhắc nhở"
                description="Các học sinh đang học tập đều đặn hoặc chưa có tài khoản học sinh nào được cấp."
              />
            ) : (
              <div className="divide-y divide-slate-100">
                {attentionStudents.slice(0, 6).map((st) => (
                  <div
                    key={st.student_id}
                    className="flex flex-col justify-between gap-2 py-3 sm:flex-row sm:items-center"
                  >
                    <div>
                      <div className="flex items-center gap-2">
                        <p className="text-sm font-semibold text-slate-900">{st.full_name}</p>
                        {st.class_name && <Badge tone="blue">{st.class_name}</Badge>}
                      </div>
                      <p className="text-xs text-slate-500">@{st.username}</p>
                    </div>
                    <div className="flex flex-wrap gap-1.5">
                      {st.must_change_password && <Badge tone="gold">Chưa đổi MK đầu</Badge>}
                      {st.attention_reasons.map((reason) => (
                        <Badge key={reason} tone="rose">
                          {ATTENTION_REASON_LABELS[reason] ?? reason}
                        </Badge>
                      ))}
                    </div>
                  </div>
                ))}
              </div>
            )}
          </CardContent>
        </Card>

        <Card className="lg:col-span-5">
          <CardHeader>
            <div>
              <h2 className="text-base font-bold text-slate-900">Tình hình theo chủ đề</h2>
              <p className="text-xs text-slate-500">Ưu tiên chủ đề học sinh còn yếu</p>
            </div>
            <BarChart3 className="h-5 w-5 text-indigo-600" />
          </CardHeader>
          <CardContent>
            {loadingTopics ? (
              <div className="space-y-3">
                <Skeleton className="h-12 w-full" />
                <Skeleton className="h-12 w-full" />
              </div>
            ) : !topicStats || topicStats.length === 0 ? (
              <EmptyState
                icon={<BookOpen className="h-6 w-6" />}
                title="Chưa có dữ liệu chủ đề"
                description="Thống kê theo chủ đề sẽ tự cập nhật khi học sinh bắt đầu học và luyện tập."
              />
            ) : (
              <div className="space-y-3">
                {topicStats.slice(0, 6).map((topic) => (
                  <div
                    key={topic.topic_id}
                    className="rounded-xl border border-slate-100 bg-slate-50/70 p-3"
                  >
                    <div className="flex items-center justify-between gap-2">
                      <span className="text-xs font-bold text-indigo-700">
                        Chủ đề {topic.code} • {TOPIC_TRACK_LABELS[topic.track]}
                      </span>
                      <span className="text-xs font-semibold text-slate-700">
                        {topic.practice_accuracy !== null
                          ? `${topic.practice_accuracy}% chính xác`
                          : 'Chưa có lượt làm'}
                      </span>
                    </div>
                    <p className="mt-1 line-clamp-1 text-sm font-medium text-slate-900">
                      {topic.title}
                    </p>
                  </div>
                ))}
              </div>
            )}
          </CardContent>
        </Card>
      </div>
    </div>
  );
}
