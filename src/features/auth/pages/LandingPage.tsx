import {
  ArrowRight,
  Award,
  BookOpen,
  CheckCircle2,
  ClipboardCheck,
  GraduationCap,
  ShieldCheck,
  Sparkles,
  Target,
} from 'lucide-react';
import { Link } from 'react-router-dom';
import { SupabaseConfigBanner } from '@/components/common/SupabaseConfigBanner';
import { Button } from '@/components/ui/Button';
import { getHomePathForRole } from '../authPaths';
import { useAuth } from '../hooks/useAuth';

export function LandingPage() {
  const { profile } = useAuth();
  const ctaPath = profile
    ? profile.must_change_password
      ? '/change-password'
      : getHomePathForRole(profile.role)
    : '/login';

  return (
    <div className="min-h-screen bg-slate-50">
      <SupabaseConfigBanner />

      {/* Header */}
      <header className="sticky top-0 z-30 border-b border-slate-200/80 bg-white/90 backdrop-blur-md">
        <div className="mx-auto flex max-w-6xl items-center justify-between px-4 py-3.5 sm:px-6">
          <div className="flex items-center gap-3">
            <div className="flex h-10 w-10 items-center justify-center rounded-xl bg-gradient-to-br from-blue-600 to-indigo-600 text-amber-300 shadow-md shadow-indigo-200">
              <GraduationCap className="h-6 w-6" />
            </div>
            <div>
              <p className="text-xs font-bold tracking-wider text-indigo-600 uppercase">
                Trường THPT Trần Phú
              </p>
              <p className="text-sm font-bold text-slate-900">
                Ôn thi Tốt nghiệp THPT môn Tin học
              </p>
            </div>
          </div>

          <Link to={ctaPath}>
            <Button variant="primary" size="sm" rightIcon={<ArrowRight className="h-4 w-4" />}>
              {profile ? 'Vào không gian học tập' : 'Đăng nhập'}
            </Button>
          </Link>
        </div>
      </header>

      {/* Hero Section */}
      <section className="relative overflow-hidden bg-gradient-to-br from-blue-700 via-indigo-700 to-indigo-900 text-white">
        <div className="pointer-events-none absolute -top-24 -right-24 h-80 w-80 rounded-full bg-amber-400/20 blur-3xl" />
        <div className="pointer-events-none absolute -bottom-24 -left-24 h-80 w-80 rounded-full bg-blue-400/20 blur-3xl" />

        <div className="relative mx-auto max-w-6xl px-4 py-16 sm:px-6 lg:py-24">
          <div className="grid items-center gap-10 lg:grid-cols-12">
            <div className="lg:col-span-7">
              <div className="inline-flex items-center gap-2 rounded-full bg-white/10 px-3.5 py-1.5 text-xs font-semibold text-amber-300 ring-1 ring-white/20">
                <Sparkles className="h-3.5 w-3.5" />
                Chương trình GDPT 2018 • Định hướng CS &amp; ICT
              </div>

              <h1 className="mt-5 text-3xl leading-tight font-extrabold tracking-tight sm:text-4xl lg:text-5xl">
                Chinh phục Kỳ thi Tốt nghiệp THPT{' '}
                <span className="text-amber-300">môn Tin học 12</span>
              </h1>

              <p className="mt-4 max-w-2xl text-base leading-relaxed text-blue-100 sm:text-lg">
                Nền tảng học tập chính thức dành cho học sinh và giáo viên Trường THPT Trần Phú:
                hệ thống hóa lý thuyết, luyện tập theo mức độ nhận thức và làm đề thi thử chuẩn cấu
                trúc Bộ GD&amp;ĐT.
              </p>

              <div className="mt-8 flex flex-wrap items-center gap-3">
                <Link to={ctaPath}>
                  <Button variant="gold" size="lg" rightIcon={<ArrowRight className="h-5 w-5" />}>
                    {profile ? 'Tiếp tục ngay' : 'Đăng nhập ngay'}
                  </Button>
                </Link>
              </div>

              <div className="mt-8 grid max-w-lg grid-cols-3 gap-4 border-t border-white/15 pt-6 text-sm">
                <div>
                  <p className="text-xl font-extrabold text-amber-300">50 phút</p>
                  <p className="text-xs text-blue-100">Cấu trúc đề chuẩn Bộ GD</p>
                </div>
                <div>
                  <p className="text-xl font-extrabold text-amber-300">CS &amp; ICT</p>
                  <p className="text-xs text-blue-100">Đủ 2 định hướng lớp 12</p>
                </div>
                <div>
                  <p className="text-xl font-extrabold text-amber-300">100%</p>
                  <p className="text-xs text-blue-100">Theo dõi tiến trình thật</p>
                </div>
              </div>
            </div>

            <div className="lg:col-span-5">
              <div className="rounded-3xl bg-white/10 p-6 ring-1 ring-white/20 backdrop-blur-md">
                <h2 className="text-base font-bold text-amber-300">
                  Lộ trình ôn thi chuẩn lớp 12
                </h2>
                <ul className="mt-4 space-y-3.5 text-sm text-blue-50">
                  <li className="flex items-start gap-3">
                    <CheckCircle2 className="mt-0.5 h-5 w-5 shrink-0 text-amber-300" />
                    <span>Thư viện lý thuyết chi tiết theo chủ đề A, B, D, F, G và nhánh CS/ICT.</span>
                  </li>
                  <li className="flex items-start gap-3">
                    <CheckCircle2 className="mt-0.5 h-5 w-5 shrink-0 text-amber-300" />
                    <span>Luyện tập phân hóa Biết – Hiểu – Vận dụng với câu trắc nghiệm và Đúng/Sai 4 ý.</span>
                  </li>
                  <li className="flex items-start gap-3">
                    <CheckCircle2 className="mt-0.5 h-5 w-5 shrink-0 text-amber-300" />
                    <span>Phòng thi thử đếm ngược, tự động lưu bài và chấm điểm theo thang chuẩn Bộ GD&amp;ĐT.</span>
                  </li>
                  <li className="flex items-start gap-3">
                    <CheckCircle2 className="mt-0.5 h-5 w-5 shrink-0 text-amber-300" />
                    <span>Tích lũy XP, chuỗi ngày học, huy hiệu và đồng hành trực tiếp cùng giáo viên bộ môn.</span>
                  </li>
                </ul>
              </div>
            </div>
          </div>
        </div>
      </section>

      {/* Feature highlights */}
      <section className="mx-auto max-w-6xl px-4 py-14 sm:px-6">
        <div className="grid gap-5 sm:grid-cols-2 lg:grid-cols-4">
          {[
            {
              icon: BookOpen,
              title: 'Lý thuyết trực quan',
              desc: 'Bài học ngắn gọn, có ví dụ mã nguồn HTML/CSS và kiểm tra nhanh cuối bài.',
              color: 'bg-blue-50 text-blue-600',
            },
            {
              icon: Target,
              title: 'Luyện tập thông minh',
              desc: 'Lọc theo chủ đề, mức độ nhận thức và ôn lại những câu từng làm sai.',
              color: 'bg-indigo-50 text-indigo-600',
            },
            {
              icon: ClipboardCheck,
              title: 'Đề thi chuẩn 2025+',
              desc: 'Phần I trắc nghiệm 24 câu và Phần II Đúng/Sai phân nhánh CS / ICT.',
              color: 'bg-amber-50 text-amber-600',
            },
            {
              icon: Award,
              title: 'Động lực mỗi ngày',
              desc: 'Nhiệm vụ hằng ngày, cấp độ, huy hiệu và thống kê tiến độ lớp học.',
              color: 'bg-emerald-50 text-emerald-600',
            },
          ].map((item) => (
            <div
              key={item.title}
              className="rounded-2xl border border-slate-200/80 bg-white p-5 shadow-sm"
            >
              <div className={`inline-flex h-11 w-11 items-center justify-center rounded-xl ${item.color}`}>
                <item.icon className="h-5 w-5" />
              </div>
              <h3 className="mt-4 text-base font-bold text-slate-900">{item.title}</h3>
              <p className="mt-1.5 text-sm leading-relaxed text-slate-600">{item.desc}</p>
            </div>
          ))}
        </div>

        <div className="mt-10 flex flex-col items-center justify-between gap-4 rounded-2xl border border-indigo-100 bg-indigo-50/70 px-6 py-5 sm:flex-row">
          <div className="flex items-start gap-3">
            <ShieldCheck className="mt-0.5 h-5 w-5 shrink-0 text-indigo-600" />
            <p className="text-sm text-slate-700">
              <strong className="font-semibold text-slate-900">Tài khoản nội bộ bảo mật:</strong>{' '}
              Tài khoản học sinh do giáo viên bộ môn Tin học cấp trực tiếp theo lớp, không yêu cầu
              khai báo email cá nhân hay số điện thoại.
            </p>
          </div>
          <Link to={ctaPath} className="shrink-0">
            <Button variant="primary" size="sm">
              {profile ? 'Vào trang chính' : 'Đăng nhập ngay'}
            </Button>
          </Link>
        </div>
      </section>

      <footer className="border-t border-slate-200 bg-white py-6 text-center text-xs text-slate-500">
        © {new Date().getFullYear()} Tổ Tin học — Trường THPT Trần Phú. Hệ thống ôn thi Tốt nghiệp THPT môn Tin học.
      </footer>
    </div>
  );
}
