import { createBrowserRouter, Navigate } from 'react-router-dom';
import { ComingSoonPage } from '@/components/common/ComingSoonPage';
import { StudentLayout } from '@/components/layout/StudentLayout';
import { TeacherLayout } from '@/components/layout/TeacherLayout';
import { RoleGuard } from '@/features/auth/components/RoleGuard';
import { ChangePasswordPage } from '@/features/auth/pages/ChangePasswordPage';
import { LandingPage } from '@/features/auth/pages/LandingPage';
import { LoginPage } from '@/features/auth/pages/LoginPage';
import { ProfilePage } from '@/features/gamification/pages/ProfilePage';
import { LessonDetailPage } from '@/features/library/pages/LessonDetailPage';
import { LibraryPage } from '@/features/library/pages/LibraryPage';
import { PracticePage } from '@/features/practice/pages/PracticePage';
import { StudentDashboardPage } from '@/features/student-dashboard/pages/StudentDashboardPage';
import { UserRoleManagerPage } from '@/features/teacher/admin/UserRoleManagerPage';
import { TeacherDashboardPage } from '@/features/teacher/analytics/TeacherDashboardPage';
import { StudentsManagementPage } from '@/features/teacher/classes/StudentsManagementPage';
import { CmsLibraryPage } from '@/features/teacher/cms/pages/CmsLibraryPage';
import { QuestionBankPage } from '@/features/teacher/question-bank/pages/QuestionBankPage';
import { TeacherExamDetailPage } from '@/features/teacher/exams/pages/TeacherExamDetailPage';
import { TeacherExamsPage } from '@/features/teacher/exams/pages/TeacherExamsPage';
import { ExamCenterPage } from '@/features/exams/pages/ExamCenterPage';
import { ExamResultPage } from '@/features/exams/pages/ExamResultPage';
import { ExamRoomPage } from '@/features/exams/pages/ExamRoomPage';

export const router = createBrowserRouter([
  {
    path: '/',
    element: <LandingPage />,
  },
  {
    path: '/login',
    element: <LoginPage />,
  },
  {
    path: '/change-password',
    element: (
      <RoleGuard allowMustChangePassword>
        <ChangePasswordPage />
      </RoleGuard>
    ),
  },

  // Không gian Học sinh (giáo viên & admin cũng có thể chuyển sang để xem thử)
  {
    element: (
      <RoleGuard allowedRoles={['student', 'teacher', 'admin']}>
        <StudentLayout />
      </RoleGuard>
    ),
    children: [
      { path: '/dashboard', element: <StudentDashboardPage /> },
      { path: '/profile', element: <ProfilePage /> },
      { path: '/library', element: <LibraryPage /> },
      { path: '/library/:topicSlug/:lessonSlug', element: <LessonDetailPage /> },
      { path: '/practice', element: <PracticePage /> },
      { path: '/exams', element: <ExamCenterPage /> },
      { path: '/exams/attempt/:attemptId', element: <ExamRoomPage /> },
      { path: '/exams/result/:attemptId', element: <ExamResultPage /> },
      {
        path: '/leaderboard',
        element: (
          <ComingSoonPage
            title="Bảng xếp hạng học tập"
            description="Bảng xếp hạng tuần và toàn thời gian theo lớp & toàn trường sẽ được kích hoạt cùng hệ thống luyện tập."
            backTo="/dashboard"
          />
        ),
      },
    ],
  },

  // Không gian Giáo viên & Quản trị viên
  {
    element: (
      <RoleGuard allowedRoles={['teacher', 'admin']}>
        <TeacherLayout />
      </RoleGuard>
    ),
    children: [
      { path: '/teacher', element: <TeacherDashboardPage /> },
      { path: '/teacher/students', element: <StudentsManagementPage /> },
      { path: '/teacher/cms', element: <CmsLibraryPage /> },
      { path: '/teacher/questions', element: <QuestionBankPage /> },
      { path: '/teacher/exams', element: <TeacherExamsPage /> },
      { path: '/teacher/exams/:examId', element: <TeacherExamDetailPage /> },
    ],
  },

  // Không gian Quản trị viên hệ thống (Admin only)
  {
    element: (
      <RoleGuard allowedRoles={['admin']}>
        <TeacherLayout />
      </RoleGuard>
    ),
    children: [{ path: '/admin/users', element: <UserRoleManagerPage /> }],
  },

  {
    path: '*',
    element: <Navigate to="/" replace />,
  },
]);
