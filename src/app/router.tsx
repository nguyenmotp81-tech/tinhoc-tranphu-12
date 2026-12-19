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
import { StudentDashboardPage } from '@/features/student-dashboard/pages/StudentDashboardPage';
import { UserRoleManagerPage } from '@/features/teacher/admin/UserRoleManagerPage';
import { TeacherDashboardPage } from '@/features/teacher/analytics/TeacherDashboardPage';
import { StudentsManagementPage } from '@/features/teacher/classes/StudentsManagementPage';
import { CmsLibraryPage } from '@/features/teacher/cms/pages/CmsLibraryPage';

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
      {
        path: '/practice',
        element: (
          <ComingSoonPage
            title="Luyện tập theo chủ đề & mức độ"
            description="Chế độ luyện tập trắc nghiệm nhiều lựa chọn và Đúng/Sai 4 ý kèm giải thích tức thì sẽ được mở ở Giai đoạn tiếp theo."
            backTo="/dashboard"
          />
        ),
      },
      {
        path: '/exams',
        element: (
          <ComingSoonPage
            title="Đề thi Tốt nghiệp THPT & Phòng thi thử"
            description="Phòng thi 50 phút chuẩn cấu trúc Bộ GD&ĐT chọn nhánh CS/ICT và tự động chấm điểm sẽ được triển khai sau khi hoàn thiện ngân hàng câu hỏi."
            backTo="/dashboard"
          />
        ),
      },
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
