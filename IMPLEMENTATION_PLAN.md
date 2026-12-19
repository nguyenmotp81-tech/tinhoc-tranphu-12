# IMPLEMENTATION PLAN
## TRƯỜNG THPT TRẦN PHÚ - CHINH PHỤC KỲ THI TỐT NGHIỆP THPT MÔN TIN HỌC

> **Phiên bản:** 1.6.0 (chủ đề phân loại theo lớp — migration `0010`; thư viện lý thuyết chuyên sâu — migration `0008`–`0009`, 21 bảng; học sinh chung, lọc theo `profiles.class_name`; tài khoản giáo viên dùng chung)  
> **Nguyên tắc triển khai:** Chia theo từng giai đoạn (Phase) độc lập, có tiêu chí nghiệm thu rõ ràng sau mỗi phase. Không nhảy cóc sang phase sau khi phase trước chưa vượt qua kiểm tra `typecheck`, `lint`, `build` và kiểm thử RLS.  
> **Tài liệu tham chiếu:** `PROJECT_SPEC.md`, `DATABASE_SCHEMA.md`, `AGENTS.md`, `CLAUDE.md`

---

## Tổng quan lộ trình 8 giai đoạn (Phase 0 – Phase 7)

| Giai đoạn | Trọng tâm chính | Thời lượng dự kiến |
| :--- | :--- | :---: |
| **Phase 0** | Khởi tạo dự án, cấu hình công cụ, CI/CD & Thiết kế hệ thống giao diện | 2–3 ngày |
| **Phase 1** | Cơ sở dữ liệu Supabase, Migrations, RLS, RPC cốt lõi & Seed data | 3–4 ngày |
| **Phase 2** | Xác thực, Cấp tài khoản hàng loạt (Edge Functions), Đổi mật khẩu bắt buộc, Phân quyền (RoleGuard), Hồ sơ & Khung ứng dụng | 5–6 ngày |
| **Phase 3** | Thư viện lý thuyết Tin học 12, Trình đọc bài học Markdown & Kiểm tra nhanh | 4–5 ngày |
| **Phase 4** | Luyện tập theo chủ đề & mức độ nhận thức (MCQ + Đúng/Sai) | 4–5 ngày |
| **Phase 5** | Đề thi tốt nghiệp THPT, Phòng thi đếm ngược 50p, Chấm điểm & Xem lại bài | 5–6 ngày |
| **Phase 6** | Gamification (XP, Cấp độ, Streak, Nhiệm vụ hằng ngày, Huy hiệu, BXH) & Student Dashboard | 4–5 ngày |
| **Phase 7** | Dashboard Giáo viên, Quản lý học sinh/Giao bài, CMS nội dung & Kiểm thử Production | 6–8 ngày |

---

## Phase 0: Khởi tạo dự án & Hạ tầng phát triển

### Mục tiêu
Thiết lập nền móng mã nguồn sạch, thống nhất giữa local development, GitHub Actions và Vercel.

### Công việc chi tiết
1. Khởi tạo dự án **Vite + React 19 + TypeScript (`strict: true`)**.
2. Cài đặt và cấu hình **Tailwind CSS v4**, `lucide-react`, `react-router-dom` (v7), `@tanstack/react-query`, `react-hook-form`, `zod`, `@supabase/supabase-js`, `papaparse`, `read-excel-file`.
3. Thiết lập ESLint + Prettier + scripts chuẩn trong `package.json`:
   - `dev`, `build`, `preview`, `typecheck`, `lint`, `db:types`
4. Tạo cấu trúc thư mục theo `PROJECT_SPEC.md` mục 4 (`src/app`, `src/components`, `src/features`, `src/lib`, `src/types`, `src/styles`).
5. Xây dựng bộ **UI Primitives** cơ bản (`Button`, `Card`, `Input`, `Select`, `Badge`, `Modal`, `Tabs`, `Skeleton`, `Toast`) với tông màu học thuật trang trọng của Trường THPT Trần Phú.
6. Tạo `.env.example`, `.gitignore`, `vercel.json` (SPA fallback rewrite + HTTP security headers) và `.github/workflows/ci.yml`.

### Tiêu chí nghiệm thu
- `npm run typecheck`, `npm run lint`, `npm run build` chạy thành công với 0 lỗi.
- Triển khai thử nhánh `main` lên Vercel thành công, load được trang giới thiệu cơ bản.

---

## Phase 1: Cơ sở dữ liệu Supabase, RLS, RPC & Seed Data

### Mục tiêu
Hoàn thiện toàn bộ cấu trúc 21 bảng (20 bảng ở `0001`–`0007` + `lesson_notes` ở `0008`), chỉ mục, chính sách RLS, Storage buckets và các hàm RPC chấm điểm/gamification ngay tại tầng PostgreSQL.

### Công việc chi tiết
1. Khởi tạo thư mục `supabase/` và viết chuỗi migrations đánh số tuần tự:
   - `0001_init_enums_and_core.sql`: tạo schema `private` + thu hồi quyền (`REVOKE ALL ON SCHEMA private ...`, `ALTER DEFAULT PRIVILEGES ... REVOKE EXECUTE ON FUNCTIONS FROM PUBLIC`), 13 ENUMs, bảng `levels`, `profiles` (có `class_name`), `audit_logs`, trigger `private.handle_new_user()` (đọc `app_metadata`), `private.guard_profile_sensitive_columns()`, `private.set_updated_at()`, hàm `private.assert_can_use()`. Bảng `profiles` có `username`, `must_change_password`, `class_name` (nhãn lớp, không dùng để phân quyền); không có bảng lớp học.
   - `0002_curriculum_and_questions.sql`: `topics`, `lessons`, `lesson_progress`, `questions`, `question_keys`, `practice_attempts`.
   - `0003_exams_and_attempts.sql`: `exams`, `exam_questions`, `exam_attempts`, `exam_attempt_answers`.
   - `0004_gamification_and_assignments.sql`: `xp_logs`, `daily_mission_templates`, `user_daily_missions`, `badges`, `user_badges`, `assignments`, `assignment_submissions`.
   - `0005_indexes_and_rls.sql`: Toàn bộ indexes, helper functions (`is_teacher_or_admin`, `is_admin`), bật RLS và tạo policy cho 20 bảng ban đầu + 2 Storage buckets (`avatars`, `lesson-media`); quyền mức `GRANT` theo `DATABASE_SCHEMA.md` mục 6.1 (quyền theo cột trên `profiles`, thu hồi quyền ghi của client trên các bảng kết quả học tập); trigger `private.log_content_deletion()`, `private.guard_exam_publish()`, `private.guard_exam_questions()`.
   - `0006_rpc_functions.sql`: Cài đặt hàm nội bộ `private.*` (cộng XP/cấp độ, streak, nhiệm vụ, huy hiệu, đồng bộ `assignment_submissions`) và các RPC công khai `SECURITY DEFINER` (`ensure_daily_missions`, `complete_lesson`, `submit_practice_answer`, `start_exam_attempt`, `save_exam_answer`, `submit_exam_attempt`, `get_exam_attempt_review`, `get_leaderboard`, `claim_daily_mission`, `admin_set_user_role`).
   - `0007_read_rpcs_and_analytics.sql`: RPC đọc dữ liệu & quản trị (`mark_lesson_viewed`, `get_practice_questions`, `get_exam_attempt_questions`, `publish_exam`, `admin_search_users`, `get_my_topic_mastery`) và nhóm thống kê giáo viên (`get_students_overview`, `get_students_progress`, `get_students_topic_stats`, `get_students_exam_stats`, lọc lớp tùy chọn). Có thể viết dần theo phase sử dụng, nhưng giữ đúng số thứ tự migration.
   - `0008_theory_library_enhancements.sql` *(Giai đoạn 2, cùng Phase 3)*: `lessons.is_key_lesson`, `lessons.attachments`, `lesson_progress.study_seconds`, bảng `lesson_notes` (RLS chỉ chủ sở hữu), RPC `record_lesson_study_time`, mở rộng bucket `lesson-media` lên 15MB (ảnh + PDF/DOCX).
   - `0009_seed_gdpt2018_theory_library.sql` *(Giai đoạn 2)*: nạp 11 chủ đề CT GDPT 2018 (7 chung, 2 ICT, 2 CS) kèm bài học mẫu và câu kiểm tra nhanh.
   - `0010_topics_by_grade_level.sql`: thêm `topics.grade_level` (10/11/12) + chỉ mục; đổi mã 11 chủ đề sang dạng `<lớp>-<chủ đề>[-<nhánh>]`, bỏ phần "Kết nối thiết bị số" khỏi chủ đề ICT lớp 11; chạy lại an toàn.
   - Áp dụng cho mọi RPC ở `0006`, `0007` và `0008`: mỗi RPC có `REVOKE ... FROM PUBLIC, anon` + `GRANT EXECUTE ... TO authenticated`, và gọi `private.assert_can_use()` ở đầu thân hàm.
   - `supabase/config.toml`: `enable_signup = false`, độ dài mật khẩu tối thiểu 8.
2. Viết `supabase/seed.sql`: nạp danh mục 20 `levels`, 8+ `badges`, 4 `daily_mission_templates` và bộ dữ liệu mẫu để kiểm thử (danh mục 11 chủ đề GDPT 2018 nạp ở migration `0009`).
3. Sinh tệp kiểu dữ liệu tự động `src/types/database.types.ts` và định nghĩa kiểu nghiệp vụ `src/types/domain.ts`.

### Tiêu chí nghiệm thu
- Migration chạy sạch từ đầu trên Supabase (`db reset` / `db push` không lỗi).
- Kiểm thử bảo mật SQL: tài khoản `student` **không thể** `SELECT` bảng `question_keys`, **không thể** tự `UPDATE profiles SET role = 'teacher'` hoặc `xp = 99999`.
- Kiểm thử quyền hàm: gọi `/rest/v1/rpc/award_xp` (hoặc bất kỳ hàm `private.*`) bằng token học sinh trả về lỗi không tìm thấy/không có quyền; truy vấn `information_schema.routine_privileges` xác nhận không RPC nào trong `public` cấp `EXECUTE` cho `PUBLIC`/`anon`.
- Kiểm thử ghi trực tiếp: học sinh `INSERT`/`UPDATE` trực tiếp `exam_attempt_answers` (kể cả cột `is_correct`, `score_awarded`) và `lesson_progress` đều bị từ chối.
- Kiểm thử xóa: xóa cứng câu hỏi/đề thi đã có lượt làm bị chặn bởi FK; thao tác xóa nội dung hợp lệ sinh bản ghi `audit_logs`.
- Kiểm thử chấm điểm trong RPC `submit_exam_attempt`: xác minh đúng thang điểm 0.25 (Phần I) và 0.1 / 0.25 / 0.5 / 1.0 (Phần II).
- Gọi API đăng ký (`/auth/v1/signup`) bị từ chối; tạo user có `user_metadata.role = 'admin'` vẫn nhận `role = 'student'`.
- Tài khoản có `must_change_password = true` hoặc `is_active = false` gọi bất kỳ RPC nào đều bị từ chối.

---

## Phase 2: Xác thực, Cấp tài khoản, Phân quyền & Khung ứng dụng

### Mục tiêu
Admin cấp được tài khoản giáo viên; giáo viên cấp được tài khoản học sinh hàng loạt từ tệp; người dùng đăng nhập bằng tên đăng nhập + mật khẩu, bắt buộc đổi mật khẩu lần đầu, quản lý hồ sơ cá nhân và được điều hướng đúng vai trò.

### Công việc chi tiết
1. **Thử nghiệm trước tiên:** xác nhận Supabase Auth chấp nhận định danh `<username>@<LOGIN_ID_DOMAIN>` với Admin API (`email_confirm: true`) và đăng nhập được bằng `signInWithPassword`. Chốt giá trị `LOGIN_ID_DOMAIN`.
2. Tạo admin đầu tiên theo `DATABASE_SCHEMA.md` mục 9.5 (ghi hướng dẫn vào README).
3. Viết 3 Edge Functions trong `supabase/functions/` (`provision-accounts`, `manage-account`, `change-password`) + thư mục `_shared/` (CORS, xác định người gọi, Zod schemas) theo `DATABASE_SCHEMA.md` mục 9.3; cấu hình secret `LOGIN_ID_DOMAIN`.
4. Xây dựng `AuthContext`, `useAuth`, `authService.ts` kết nối Supabase Auth (ghép định danh nội bộ từ tên đăng nhập).
5. Tạo các trang:
   - Trang giới thiệu `/` (Landing Page mang bản sắc Trường THPT Trần Phú).
   - `/login` (Tên đăng nhập + Mật khẩu; dòng nhắc "Quên mật khẩu? Liên hệ giáo viên bộ môn").
   - `/change-password` (bắt buộc khi `must_change_password = true`).
   - `/profile` (sửa họ tên, tên hiển thị, tên lớp, chọn định hướng `CS`/`ICT`, đổi ảnh đại diện lên `avatars/{uid}/*`, đổi mật khẩu).
   - `/teacher/students` (tối thiểu: danh sách toàn bộ học sinh, lọc theo lớp) và `/teacher/students/accounts` (tải tệp mẫu, tải tệp `.xlsx`/`.csv` lên, xem trước + lỗi từng dòng, nhập mật khẩu ban đầu, xem/tải kết quả từng dòng).
   - Thao tác đặt lại mật khẩu, khóa/mở khóa trên danh sách học sinh.
   - `/admin/users` (tối thiểu: cấp và đặt lại mật khẩu **tài khoản giáo viên dùng chung**, tùy chọn không bắt buộc đổi mật khẩu — `DATABASE_SCHEMA.md` mục 9.7).
6. Tạo tệp mẫu `public/templates/mau-cap-tai-khoan.xlsx` và `.csv` (UTF-8 BOM).
7. Xây dựng `RoleGuard` cho route bảo vệ (`student`, `teacher`, `admin`), chuyển mọi route về `/change-password` khi `must_change_password = true`.
8. Xây dựng `StudentLayout` (Navbar + Sidebar responsive cho mobile/desktop) và `TeacherLayout` (khu vực quản trị riêng biệt cho giáo viên).

### Tiêu chí nghiệm thu
- Không có trang/đường đăng ký; API đăng ký công khai bị tắt.
- Giáo viên tải tệp mẫu 40 học sinh lên: tạo đủ tài khoản, `class_name` đúng theo cột `lop` (chuẩn hóa chữ hoa), `role = 'student'`; dòng trùng tên đăng nhập hoặc sai định dạng được báo riêng và không làm dừng cả lô.
- Tài khoản giáo viên cấp, đặt lại mật khẩu, khóa được mọi học sinh, nhưng không cấp được tài khoản `teacher` và không thao tác được tài khoản `teacher`/`admin`.
- Admin tạo tài khoản giáo viên dùng chung với `require_password_change = false`: nhiều giáo viên đăng nhập cùng lúc được, không ai bị buộc đổi mật khẩu.
- Học sinh đăng nhập bằng tên đăng nhập + mật khẩu ban đầu bị chuyển tới `/change-password`; sau khi đổi mới dùng được hệ thống; mật khẩu mới trùng mật khẩu cũ bị từ chối.
- Không có mật khẩu nào xuất hiện trong `audit_logs`, log Edge Function hay tệp kết quả.
- Tài khoản bị khóa không đăng nhập được.
- Học sinh truy cập `/teacher` hoặc `/admin/users` bị chặn và điều hướng an toàn.

---

## Phase 3: Thư viện Lý thuyết & Chi tiết Bài học

### Mục tiêu
Học sinh tra cứu, đọc bài học lý thuyết Tin học 12 theo chủ đề và làm câu hỏi kiểm tra nhanh cuối bài.

### Công việc chi tiết
1. Cài đặt `react-markdown`, `remark-gfm`, `rehype-highlight` và xây dựng `MarkdownRenderer` an toàn chống XSS, hỗ trợ tô màu cú pháp HTML/CSS/Python/SQL và phóng to ảnh minh họa.
2. Xây dựng trang `/library`:
   - Nhóm chủ đề theo **Lớp 12 → 11 → 10**; bộ lọc theo lớp và theo định hướng (`Lộ trình của em`, `Phần chung`, `ICT`, `CS`, `Tất cả`), ô tìm kiếm từ khóa.
   - Hiển thị danh sách chủ đề kèm thanh tiến độ hoàn thành (`đã học / tổng bài`), nhãn **Trọng tâm** (`is_key_lesson`) và thời gian đã học mỗi bài.
3. Xây dựng trang `/library/:topicSlug/:lessonSlug`:
   - Gọi RPC `mark_lesson_viewed` một lần khi mở trang (ghi trạng thái *Đang học*).
   - Mục lục bài học cùng chủ đề (chuyển bài Trước / Sau).
   - Nội dung bài học chi tiết + ví dụ + hình ảnh + danh sách **tài liệu đính kèm** (`lessons.attachments`) để tải về.
   - Đếm thời gian học: khi tab đang hiển thị, gọi định kỳ RPC `record_lesson_study_time` (mỗi lần ≤ 300 giây), dừng khi tab ẩn.
   - Ô **ghi chú cá nhân** (`lesson_notes`, tự lưu, tối đa 10.000 ký tự).
   - Khu vực **Kiểm tra nhanh cuối bài** (`LessonCheckQuiz` chấm qua RPC `submit_practice_answer`).
   - Nút hoàn thành bài học gọi RPC `complete_lesson`, hiển thị thông báo nhận XP & tiến độ nhiệm vụ.

### Tiêu chí nghiệm thu
- Nội dung Markdown hiển thị chuẩn bảng, code block, ảnh từ Storage trên cả máy tính và điện thoại.
- Hoàn thành bài học lần đầu cộng XP đúng 1 lần; bấm lại lần sau không bị cộng trùng XP.
- Thư viện hiển thị đúng 3 nhóm Lớp 12 (7 chủ đề), Lớp 11 (3), Lớp 10 (1); chọn "Lớp 11" chỉ còn chủ đề lớp 11; `UPDATE topics SET grade_level = 9` bị ràng buộc `CHECK` từ chối.
- `record_lesson_study_time` với `p_delta_seconds = 100000` chỉ cộng tối đa 300 giây; học sinh không `UPDATE` trực tiếp được `study_seconds`.
- Học sinh A không đọc/sửa được `lesson_notes` của học sinh B; tài khoản giáo viên cũng không đọc được ghi chú học sinh.
- `complete_lesson` không nhận tham số điểm; gọi khi tỷ lệ đúng câu kiểm tra nhanh < 80% bị máy chủ từ chối (ví dụ bài có 5 câu: đúng 3 câu bị từ chối, đúng 4 câu được hoàn thành).

---

## Phase 4: Luyện tập theo Chủ đề & Mức độ nhận thức

### Mục tiêu
Học sinh luyện tập linh hoạt theo chủ đề, mức độ nhận thức và định dạng câu hỏi mới, nhận giải thích tức thì sau mỗi câu.

### Công việc chi tiết
1. Xây dựng `QuestionCard` tái sử dụng cho cả 2 định dạng:
   - `mcq`: 4 lựa chọn A, B, C, D.
   - `true_false_group`: 1 đề dẫn + 4 ý a, b, c, d với nút chọn Đúng / Sai độc lập.
2. Xây dựng trang `/practice` (chọn chủ đề, mức độ `Biết` / `Hiểu` / `Vận dụng`, loại câu hỏi, chế độ ôn câu từng làm sai, số lượng câu mỗi phiên).
3. Xây dựng trang `/practice/session`:
   - Tải câu hỏi qua RPC `get_practice_questions` theo bộ lọc và chế độ (`random` / `unanswered` / `wrong_only`), không có đáp án.
   - Nộp từng câu qua RPC `submit_practice_answer`, hiển thị phản hồi Đúng/Sai, đáp án chuẩn, lời giải chi tiết Markdown (`ExplanationBox`) và XP đạt được.
   - Màn hình tổng kết phiên luyện tập (tỷ lệ đúng, XP kiếm được, nút luyện tiếp).

### Tiêu chí nghiệm thu
- Kiểm tra DevTools Network: request tải danh sách câu hỏi không hề chứa `correct_answer` hay `explanation_md`.
- Chấm đúng/sai cho cả `mcq` và `true_false_group` khớp 100% logic DB.
- Chế độ `wrong_only` chỉ trả câu có lượt trả lời gần nhất là sai; `get_practice_questions` không trả câu chưa xuất bản/đã lưu trữ và không trả câu thuộc đề học sinh đang thi dở.

---

## Phase 5: Đề thi Tốt nghiệp THPT & Phòng thi thử

### Mục tiêu
Mô phỏng chân thực kỳ thi tốt nghiệp THPT môn Tin học (50 phút, tự chọn Phần II CS/ICT, tự động lưu nháp, chấm điểm chuẩn Bộ GD&ĐT).

### Công việc chi tiết
1. Xây dựng trang `/exams`: lọc theo loại đề (`Đề chính thức`, `Đề minh họa Bộ GD`, `Đề thi thử Trần Phú`), năm thi, hiển thị lịch sử điểm cao nhất và số lần đã làm.
2. Hộp thoại trước khi vào thi: chọn định hướng Phần II (`CS` hoặc `ICT`), hiển thị cấu trúc đề và thời gian làm bài -> gọi RPC `start_exam_attempt`.
3. Xây dựng trang phòng thi `/exams/:examSlug/take/:attemptId`:
   - Tải đề và đáp án nháp qua RPC `get_exam_attempt_questions`; `ExamTimer` đếm ngược tới `deadline_at`, bù lệch giờ máy bằng `server_now` (tải lại trang không bị reset đồng hồ).
   - `QuestionNavigator` chia rõ Phần I (24 câu), Phần II - Chung (2 câu), Phần II - Tự chọn CS/ICT (2 câu); đánh dấu câu đã làm / cắm cờ xem lại.
   - **Autosave** đáp án qua RPC `save_exam_answer` (debounce nhẹ + báo trạng thái "Đã lưu"); không ghi trực tiếp vào bảng `exam_attempt_answers`.
   - Tự động nộp bài khi hết giờ hoặc khi học sinh bấm "Nộp bài" (có hộp thoại xác nhận) -> gọi RPC `submit_exam_attempt`.
4. Xây dựng trang xem lại bài `/exams/attempts/:attemptId/review`:
   - Gọi RPC `get_exam_attempt_review`.
   - Hiển thị tổng điểm (thang 10), điểm tách riêng Phần I / Phần II, phân tích tỷ lệ đúng theo từng chủ đề, và danh sách toàn bộ câu hỏi kèm đáp án chọn, đáp án đúng & lời giải chi tiết.

### Tiêu chí nghiệm thu
- Tải lại trình duyệt (F5) giữa giờ thi: đáp án đã chọn và thời gian đếm ngược còn lại được khôi phục nguyên vẹn.
- Thử gọi `get_exam_attempt_review` khi bài thi đang `in_progress` bị server từ chối.
- Thang điểm Phần II chấm chính xác tuyệt đối: 1 ý = 0.1, 2 ý = 0.25, 3 ý = 0.5, 4 ý = 1.0.
- Trong lúc có lượt thi `in_progress`, gọi `submit_practice_answer` với câu hỏi thuộc đề đó bị server từ chối.
- `save_exam_answer` bị từ chối khi đã quá giờ (`started_at + duration_minutes + 30s`), khi câu hỏi không thuộc đề hoặc thuộc nhánh Phần II không chọn.
- Nộp đề 2 lần liên tiếp (2 tab) chỉ chấm và cộng XP 1 lần; lượt làm lại (`attempt_number > 1`) có điểm nhưng `xp_earned = 0` và không mở huy hiệu điểm số.

---

## Phase 6: Gamification & Dashboard Học sinh

### Mục tiêu
Tăng động lực học tập hằng ngày với hệ thống XP, Cấp độ, Chuỗi ngày học, Nhiệm vụ hằng ngày, Huy hiệu và Bảng xếp hạng.

### Công việc chi tiết
1. Xây dựng trang tổng quan học sinh `/dashboard`:
   - Thẻ chào mừng: Cấp độ hiện tại, thanh XP lên cấp tiếp theo, `StreakBadge`.
   - Khối **Nhiệm vụ từ giáo viên** (`assignments` giao cho lớp mình hoặc cho toàn bộ học sinh, sắp đến hạn / chưa làm).
   - Khối **Nhiệm vụ hằng ngày** (`ensure_daily_missions`, thanh tiến độ và nút "Nhận thưởng" gọi `claim_daily_mission`).
   - Biểu đồ độ thành thạo theo từng chủ đề (Recharts, dữ liệu từ RPC `get_my_topic_mastery`) & nút "Luyện ngay chủ đề yếu nhất".
   - Lịch sử đề thi thử gần đây.
2. Xây dựng trang `/leaderboard`:
   - Chuyển đổi **Tuần này** / **Toàn thời gian**.
   - Chuyển đổi **Lớp của em** / **Toàn trường** (gọi RPC `get_leaderboard`).
   - Nổi bật vị trí hiện tại của học sinh, không để lộ email hay điểm thi riêng tư.
3. Bổ sung khu vực **Bộ sưu tập Huy hiệu** & **Lịch sử XP** trong `/profile`.

### Tiêu chí nghiệm thu
- Toàn bộ hoạt động học bài, luyện tập, nộp đề tự động cập nhật đúng tiến độ nhiệm vụ hằng ngày, streak (theo giờ VN UTC+7), cấp độ và mở khóa huy hiệu.
- Bảng xếp hạng không trả về thông tin nhạy cảm (`email`, `user_id` riêng tư).

---

## Phase 7: Dashboard Giáo viên, CMS Nội dung & Triển khai Production

### Mục tiêu
Cung cấp công cụ đầy đủ cho giáo viên quản trị nội dung, quản lý học sinh, giao bài, theo dõi học sinh và đưa sản phẩm ra vận hành thực tế.

### Công việc chi tiết
1. **Quản lý học sinh & Giao nhiệm vụ (`/teacher/students`, `/teacher/assignments`):**
   - Hoàn thiện danh sách học sinh (lọc theo lớp, tìm theo tên, khóa tài khoản học sinh đã ra trường cuối năm học). (Cấp tài khoản đã làm ở Phase 2.)
   - Tạo nhiệm vụ (`assignments`) cho một lớp (`target_class_name`) hoặc toàn bộ học sinh, gắn bài học / chủ đề luyện tập / đề thi kèm hạn nộp.
   - Bảng tiến độ chi tiết từng học sinh (RPC `get_students_progress`, lọc lớp tùy chọn) + xuất báo cáo **CSV UTF-8 BOM** (gọi với `p_for_export = true` để ghi `audit_logs`).
2. **Dashboard Giáo viên (`/teacher`):**
   - Thẻ KPI tổng quan (số học sinh hoạt động tuần này, điểm trung bình đề thi thử, tỷ lệ hoàn thành nhiệm vụ) — RPC `get_students_overview`.
   - Biểu đồ phổ điểm đề thi (`get_students_exam_stats`) & biểu đồ tỷ lệ trả lời đúng theo từng chủ đề (`get_students_topic_stats`) để phát hiện lỗ hổng kiến thức (toàn bộ hoặc theo lớp).
   - Danh sách "Học sinh cần quan tâm" (không đăng nhập >= 7 ngày, điểm trung bình < 5.0, trễ hạn nhiệm vụ).
3. **Hệ thống quản trị nội dung CMS (`/teacher/cms/*`):**
   - CRUD **Chủ đề** (`topics`) + sắp xếp thứ tự + bật/tắt xuất bản.
   - CRUD **Bài học** (`lessons`) + trình soạn thảo Markdown 2 cột (nhập & xem trước) + đánh dấu bài trọng tâm + tải ảnh và tài liệu PDF/DOCX (≤ 15MB) lên `lesson-media`, lưu vào `lessons.attachments`.
   - CRUD **Ngân hàng câu hỏi** (`questions` + `question_keys`) cho cả `mcq` và `true_false_group` + chức năng **Nhập hàng loạt từ JSON/CSV** có kiểm tra lỗi bằng Zod.
   - CRUD **Đề thi** (`exams` + `exam_questions`) + bộ chọn câu hỏi theo từng phần (`part1_mcq`, `part2_common`, `part2_cs`, `part2_ict`) + nút **Xuất bản** gọi RPC `publish_exam`, hiển thị danh sách lỗi theo mã (`STRUCTURE_INVALID`, `SECTION_TYPE_MISMATCH`, `TOTAL_SCORE_MISMATCH`, ...) bằng tiếng Việt; khóa chỉnh sửa danh sách câu khi đề đang xuất bản hoặc đã có lượt làm.
   - Thao tác **Lưu trữ / Khôi phục** (`is_archived`) cho câu hỏi và đề thi; nút Xóa chỉ khả dụng với nội dung chưa có lượt làm, hiển thị thông báo thân thiện khi bị FK `RESTRICT` chặn.
4. **Quản trị người dùng (`/admin/users`):**
   - Giao diện cho `admin` tìm kiếm tài khoản (RPC `admin_search_users`, có phân trang) và phân quyền `student` / `teacher` (gọi `admin_set_user_role`) + xem bảng `audit_logs`.
5. **Kiểm thử cuối & Go-Live trên Vercel:**
   - Rà soát RLS security checklist toàn bộ 21 bảng.
   - Kiểm thử Responsive (Desktop 1440px, Laptop 1280px, Mobile 375px).
   - Thiết lập Supabase Production Project, cấu hình biến môi trường Vercel, bật backup tự động và chạy smoke test toàn bộ 8 chức năng chính.

### Tiêu chí nghiệm thu
- Giáo viên soạn mới được 1 bài học (có ảnh), nhập được bộ câu hỏi, lắp thành 1 đề thi 10 điểm, giao cho lớp 12A1; học sinh lớp 12A1 làm bài và nộp; Dashboard giáo viên hiển thị đúng điểm, biểu đồ và xuất được file CSV mở đẹp trên Excel.
- 0 lỗi console, 0 lỗi TypeScript, 0 cảnh báo bảo mật RLS trên Supabase Security Advisor.
- `publish_exam` từ chối đề thiếu câu, sai loại câu theo phần, thiếu đáp án hoặc tổng điểm một nhánh ≠ 10; cập nhật trực tiếp `exams.is_published = true` từ client bị trigger chặn.
- Học sinh gọi các RPC thống kê `get_students_*` hoặc `admin_search_users` bị từ chối; học sinh chỉ thấy nhiệm vụ của lớp mình hoặc giao cho toàn bộ; không RPC thống kê nào trả `email`.
