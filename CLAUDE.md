# CLAUDE.md
## Hướng dẫn làm việc dành cho Claude Code

> **Dự án:** TRƯỜNG THPT TRẦN PHÚ - CHINH PHỤC KỲ THI TỐT NGHIỆP THPT MÔN TIN HỌC  
> **Đồng bộ hóa:** Tệp này thống nhất 100% với [`AGENTS.md`](./AGENTS.md), [`PROJECT_SPEC.md`](./PROJECT_SPEC.md), [`DATABASE_SCHEMA.md`](./DATABASE_SCHEMA.md) và [`IMPLEMENTATION_PLAN.md`](./IMPLEMENTATION_PLAN.md). Khi cộng tác song song giữa **Antigravity** và **Claude Code**, mọi quy ước trong 4 tệp trên là nguồn chân lý duy nhất.

---

## 1. Bối cảnh nhanh

Nền tảng EdTech ôn thi tốt nghiệp THPT môn Tin học lớp 12 (CT GDPT 2018) cho giáo viên và học sinh Trường THPT Trần Phú:
- **Stack:** Vite 6 + React 19 + TypeScript 5 (`strict`) + Tailwind CSS v4 + React Router v7 + TanStack Query v5 + React Hook Form + Zod + Supabase (PostgreSQL, Auth, RLS, RPC, Storage) + Vercel.
- **Đặc thù nghiệp vụ Tin học 12 GDPT 2018:**
  - Phân nhóm nội dung: Phần chung (`common`), Khoa học máy tính (`cs`), Tin học ứng dụng (`ict`).
  - Chủ đề gắn lớp `topics.grade_level` (10/11/12), mã dạng `<lớp>-<chủ đề>[-<nhánh>]` (vd `12-F`, `11-F-ICT`, `10-F`); thư viện nhóm theo lớp 12 → 11 → 10. Danh mục chủ đề do migration quản lý, không nạp trong `seed.sql`.
  - Mức độ nhận thức (`cognitive_level`): `biet`, `hieu`, `van_dung`.
  - Định dạng câu hỏi (`question_type`): `mcq` (4 phương án A–D, 0.25đ) và `true_false_group` (4 ý a–d, thang điểm Bộ GD&ĐT: đúng 1 ý `0.10`, 2 ý `0.25`, 3 ý `0.50`, 4 ý `1.00`).
  - Thời gian đề thi chuẩn: 50 phút, có tự động lưu nháp (`exam_attempt_answers`) và chọn nhánh Phần II (`cs` hoặc `ict`).

---

## 2. Quy trình bắt buộc cho Claude Code trước khi viết mã

1. **Đọc đúng tài liệu trước khi sửa:**
   - Tính năng, route, cấu trúc thư mục, phân quyền -> đọc `PROJECT_SPEC.md`.
   - Tên bảng, cột, ENUM, JSONB, RLS, RPC -> đọc `DATABASE_SCHEMA.md`.
   - Thứ tự triển khai & tiêu chí nghiệm thu -> đọc `IMPLEMENTATION_PLAN.md`.
   - Quy tắc chung cho mọi agent -> đọc `AGENTS.md`.
2. **Tôn trọng cấu trúc thư mục đã định:**
   - Mã nghiệp vụ đặt trong `src/features/<domain>/{components,hooks,pages,services}`.
   - UI dùng chung đặt trong `src/components/{ui,layout,common}`.
   - Helper thuần & cấu hình đặt trong `src/lib/`.
   - Kiểu dữ liệu đặt trong `src/types/database.types.ts` và `src/types/domain.ts`.
   - SQL migrations đánh số tuần tự trong `supabase/migrations/`.
3. **Không tự ý đổi kiến trúc:** Không thêm custom backend server (Node/Express) — ngoại lệ duy nhất là 3 Supabase Edge Functions quản lý tài khoản trong `supabase/functions/`, không đổi ORM, không đổi cấu trúc bảng hoặc tên cột khác với `DATABASE_SCHEMA.md` khi người dùng chưa xác nhận.

---

## 3. Các ràng buộc bảo mật không thể thỏa hiệp

- **Tách đáp án (`question_keys`):** Tuyệt đối không cho `student` đọc trực tiếp `question_keys`, không trả `correct_answer` hay `explanation_md` trong query tải câu hỏi đang làm.
- **Chấm bài & Gamification ở PostgreSQL RPC:** Mọi thao tác cộng XP, cập nhật `level`, `streak_days`, `user_daily_missions`, `user_badges`, chấm luyện tập và chấm đề thi phải gọi RPC `SECURITY DEFINER` (`SET search_path = public`). Không RPC nào nhận điểm từ client (`complete_lesson` tự tính điểm kiểm tra nhanh); đáp án nháp bài thi chỉ lưu qua `save_exam_answer`.
- **Hàm nội bộ trong schema `private`:** Hàm cộng XP/cấp độ/streak/nhiệm vụ/huy hiệu và trigger function không bao giờ đặt ở `public` (PostgREST công khai mọi hàm `public`). Mỗi RPC công khai: `REVOKE EXECUTE ... FROM PUBLIC, anon` + `GRANT EXECUTE ... TO authenticated`.
- **Quyền theo cột & bảng chỉ ghi qua RPC:** `profiles` chỉ `GRANT UPDATE (full_name, display_name, class_name, avatar_url, track)`; các bảng kết quả học tập (`lesson_progress`, `practice_attempts`, `exam_attempts`, `exam_attempt_answers`, `xp_logs`, `user_daily_missions`, `user_badges`, `audit_logs`) thu hồi quyền ghi của client (`DATABASE_SCHEMA.md` mục 6.1).
- **Chống gian lận đề thi:** `submit_practice_answer` từ chối câu thuộc đề đang thi `in_progress`; XP & huy hiệu điểm đề thi chỉ tính lượt `attempt_number = 1`.
- **Luồng dữ liệu qua RPC:** Đề thi chỉ xuất bản qua `publish_exam`; câu hỏi lượt thi đang làm tải qua `get_exam_attempt_questions`; câu luyện tập qua `get_practice_questions`; dashboard giáo viên qua nhóm `get_students_*` (`DATABASE_SCHEMA.md` mục 5.3, lọc tùy chọn theo `class_name` do học sinh khai báo). Không RPC nào trả định danh nội bộ dạng email; admin tìm tài khoản bằng `admin_search_users` (theo tên đăng nhập/họ tên).
- **Lưu trữ thay vì xóa:** Câu hỏi/đề thi đã có lượt làm dùng `is_archived`, FK `RESTRICT`; không `CASCADE` từ nội dung sang kết quả học tập.
- **RLS 100%:** Mọi bảng mới trong `public` phải bật `ROW LEVEL SECURITY` và có policy tương ứng với 3 vai trò (`student`, `teacher`, `admin`).
- **Quyền riêng tư học sinh:** Không trả `email` trên bảng xếp hạng (`get_leaderboard`); học sinh chỉ xem dữ liệu học tập của chính mình; giáo viên theo dõi từng học sinh (có thể lọc theo `profiles.class_name` do học sinh tự khai báo, không cần bảng `classes`/`class_members`). Ghi chú cá nhân `lesson_notes` chỉ chủ sở hữu đọc/ghi; không tạo policy hay RPC cho `teacher`/`admin` đọc ghi chú học sinh.
- **Chống XSS & rò rỉ khóa:** Không dùng `dangerouslySetInnerHTML`, không bật HTML thô trên `react-markdown`, không bao giờ đặt `SUPABASE_SERVICE_ROLE_KEY` vào mã frontend hay Git (chỉ đọc từ môi trường Edge Functions).
- **Tài khoản do giáo viên cấp:** Không có tự đăng ký (`enable_signup = false`), không khôi phục mật khẩu qua email. Đăng nhập bằng tên đăng nhập + mật khẩu; không thu thập email; định danh nội bộ `<username>@<LOGIN_ID_DOMAIN>` không hiển thị. Vai trò chỉ đọc từ `app_metadata`. Không ghi mật khẩu vào bảng/log/`audit_logs`/tệp kết quả. Mọi RPC công khai gọi `private.assert_can_use()`.
- **Học sinh chung & tài khoản giáo viên dùng chung:** Không phân quyền theo lớp (`class_name` chỉ để lọc). Giáo viên dùng chung 1 tài khoản `teacher` do admin cấp (có thể không bắt buộc đổi mật khẩu); giữ 1 tài khoản `admin` riêng (`DATABASE_SCHEMA.md` mục 9.7).
- **Edge Functions (ngoại lệ đã duyệt):** Chỉ `provision-accounts`, `manage-account`, `change-password` (`DATABASE_SCHEMA.md` mục 9); không thêm Edge Function mới khi chưa được chủ dự án đồng ý.
- **Múi giờ chuẩn:** Dùng `Asia/Ho_Chi_Minh` cho mọi tính toán ngày (streak, nhiệm vụ hằng ngày, bảng xếp hạng tuần).

---

## 4. Quy ước viết code & Kiểm chứng

- **Ngôn ngữ:** Code/DB/identifiers bằng tiếng Anh rõ nghĩa; toàn bộ UI, thông báo, nhãn hiển thị bằng tiếng Việt chuẩn giáo dục.
- **TypeScript strict:** Tránh `any`; validate dữ liệu form & nhập JSON/CSV bằng Zod; sử dụng TanStack Query cho mọi thao tác đọc/ghi dữ liệu từ Supabase thông qua `services/`.
- **Giữ thay đổi gọn & tập trung:** Triển khai đúng theo phase hoặc yêu cầu cụ thể, không viết code giả lập/hardcode dữ liệu bỏ qua Supabase khi phase database đã sẵn sàng.

### Lệnh kiểm chứng bắt buộc trước khi kết thúc tác vụ
```bash
npm run typecheck
npm run lint
npm run build
```

Nếu tác vụ có chỉnh sửa `supabase/migrations/`:
- Xác minh toàn bộ bảng mới có `ENABLE ROW LEVEL SECURITY` và policy đầy đủ.
- Cập nhật lại `src/types/database.types.ts` (qua `npm run db:types`) và đồng bộ `DATABASE_SCHEMA.md` nếu cấu trúc thay đổi.
- Kiểm tra tính nhất quán giữa `AGENTS.md` và `CLAUDE.md` nếu có cập nhật quy ước dự án.
