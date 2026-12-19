# AGENTS.md
## Hướng dẫn tiêu chuẩn cho mọi AI Coding Agents (Antigravity, Claude Code, ...)

> **Dự án:** TRƯỜNG THPT TRẦN PHÚ - CHINH PHỤC KỲ THI TỐT NGHIỆP THPT MÔN TIN HỌC  
> **Vai trò của tệp này:** Quy tắc vận hành chung (Single Source of Truth) cho tất cả AI agents làm việc trên kho mã nguồn này. `CLAUDE.md` đồng bộ trực tiếp với tệp này.

---

## 1. Nguồn chân lý tài liệu (Bắt buộc đọc trước khi lập trình)

Trước khi chỉnh sửa hoặc tạo tính năng mới, agent **phải** đối chiếu các tài liệu sau và không được tự ý thay đổi kiến trúc khi chưa có sự đồng ý của chủ dự án:
1. [`PROJECT_SPEC.md`](./PROJECT_SPEC.md): Phân tích yêu cầu, 8 chức năng chính, ngăn xếp công nghệ, cấu trúc thư mục, định tuyến, phân quyền & bảo mật dữ liệu học sinh.
2. [`DATABASE_SCHEMA.md`](./DATABASE_SCHEMA.md): 13 ENUMs, sơ đồ ERD, 21 bảng dữ liệu (theo từng học sinh, `profiles.class_name`; gồm `lesson_notes` riêng tư; chủ đề gắn lớp `topics.grade_level` 10/11/12, mã dạng `<lớp>-<chủ đề>[-<nhánh>]` như `12-F`, `11-F-ICT`, `10-F`; danh mục chủ đề do migration quản lý, không nạp trong `seed.sql`), chuẩn JSONB, chỉ mục, chính sách RLS, Storage buckets và các hàm RPC `SECURITY DEFINER`.
3. [`IMPLEMENTATION_PLAN.md`](./IMPLEMENTATION_PLAN.md): Lộ trình 8 giai đoạn (Phase 0 -> Phase 7) và tiêu chí nghiệm thu của từng giai đoạn.

---

## 2. Ngăn xếp công nghệ & Kiến trúc cố định

- **Frontend:** Vite 6, React 19, TypeScript 5 (`strict: true`), Tailwind CSS v4, `lucide-react`.
- **Routing & State:** React Router v7 (SPA), TanStack Query v5 (server state), React Hook Form + Zod (forms & validation).
- **Nội dung & Biểu đồ:** `react-markdown`, `remark-gfm`, `rehype-highlight`, `recharts`.
- **Backend / Database:** Supabase (PostgreSQL 15+, Supabase Auth, Row Level Security, PostgreSQL RPC, Supabase Storage). **Không** tạo thêm backend Express/NestJS/Fastify trừ khi có quyết định kiến trúc mới.
- **Ngoại lệ đã duyệt — Supabase Edge Functions:** chỉ 3 hàm `provision-accounts`, `manage-account`, `change-password` trong `supabase/functions/` cho thao tác cần Auth Admin API (`DATABASE_SCHEMA.md` mục 9). Không thêm Edge Function mới khi chưa được chủ dự án đồng ý; nghiệp vụ còn lại vẫn dùng RPC.
- **Triển khai:** GitHub + GitHub Actions + Vercel.

---

## 3. Quy ước cấu trúc thư mục & Mã nguồn

- Tổ chức mã nguồn theo miền tính năng trong `src/features/<domain>/` (`auth`, `library`, `practice`, `exams`, `gamification`, `student-dashboard`, `teacher`).
- Cấu trúc mỗi feature nên nhất quán: `components/`, `hooks/`, `pages/`, `services/`.
- Thành phần UI tái sử dụng đặt trong `src/components/ui/`, layout trong `src/components/layout/`, thành phần nghiệp vụ dùng chung trong `src/components/common/`.
- Tách bạch rõ tầng gọi Supabase trong `services/` và quản lý cache bằng TanStack Query trong `hooks/`. **Không** gọi trực tiếp `supabase.from(...)` tràn lan trong UI components.

### Quy ước đặt tên & Ngôn ngữ
- **Mã nguồn, bảng CSDL, cột, ENUM, tên biến, tên hàm, tên file:** Tiếng Anh chuẩn, rõ nghĩa (`snake_case` cho SQL/DB, `camelCase` cho biến/hàm TS, `PascalCase` cho React component & types).
- **Giao diện người dùng (UI copy), thông báo lỗi, nội dung giáo dục, nhãn hiển thị:** 100% tiếng Việt chuẩn sư phạm môn Tin học lớp 12 (CT GDPT 2018).
- **TypeScript:**
  - Tuyệt đối không dùng `any` (trừ trường hợp bất khả kháng phải giải thích rõ; ưu tiên `unknown` + Zod parse hoặc kiểu sinh từ `src/types/database.types.ts`).
  - Mọi kiểu dữ liệu JSONB (`options`, `correct_answer`, `selected_answer`) phải khai báo tập trung trong `src/types/domain.ts`.

---

## 4. Quy tắc bất biến về Bảo mật & Nghiệp vụ (KHÔNG ĐƯỢC VI PHẠM)

1. **Chống lộ đáp án câu hỏi:**
   - Đáp án đúng (`correct_answer`) và lời giải (`explanation_md`) **chỉ** nằm trong bảng `question_keys`.
   - Không bao giờ mở quyền `SELECT` bảng `question_keys` cho vai trò `student`.
   - Học sinh chỉ nhận đáp án và lời giải thông qua RPC sau khi đã nộp câu luyện tập (`submit_practice_answer`) hoặc nộp xong đề thi (`get_exam_attempt_review`).
2. **Chấm điểm & Gamification tại máy chủ (Server-side only):**
   - Thang điểm chuẩn Bộ GD&ĐT (Phần I: `0.25`/câu; Phần II Đúng/Sai: 1 ý `0.10`, 2 ý `0.25`, 3 ý `0.50`, 4 ý `1.00`) phải được tính trong PostgreSQL RPC (`submit_exam_attempt`, `submit_practice_answer`), không tin điểm số gửi từ trình duyệt.
   - Không bao giờ cập nhật trực tiếp `profiles.xp`, `profiles.level`, `profiles.streak_days`, `profiles.role` từ frontend client.
   - Không RPC nào nhận điểm số/kết quả từ client (ví dụ `complete_lesson` tự tính điểm kiểm tra nhanh). Đáp án nháp bài thi chỉ lưu qua RPC `save_exam_answer`; client không ghi trực tiếp `exam_attempt_answers`.
   - `submit_practice_answer` phải từ chối câu hỏi thuộc đề mà người gọi đang có lượt thi `in_progress`. XP và huy hiệu điểm đề thi chỉ tính cho lượt `attempt_number = 1`.
   - Đề thi chỉ được xuất bản qua RPC `publish_exam` (kiểm tra cấu trúc tại máy chủ); câu hỏi của lượt thi đang làm chỉ tải qua `get_exam_attempt_questions`; câu luyện tập tải qua `get_practice_questions`; số liệu dashboard giáo viên lấy qua nhóm RPC `get_students_*` (`DATABASE_SCHEMA.md` mục 5.3, lọc tùy chọn theo `class_name` do học sinh khai báo). Không RPC nào trả định danh nội bộ dạng email; admin tìm tài khoản bằng `admin_search_users` (theo tên đăng nhập/họ tên).
3. **Bảo vệ dữ liệu học sinh & RLS:**
   - Mọi bảng mới trong schema `public` **bắt buộc** phải có `ENABLE ROW LEVEL SECURITY` và policy rõ ràng trong cùng file migration.
   - Bảng xếp hạng (`get_leaderboard`) chỉ trả về dữ liệu tối thiểu (`display_name`, `avatar_url`, `class_name`, `level`, `xp`, `period_xp`) — **cấm** trả về `email` hoặc dữ liệu riêng tư.
   - Giáo viên truy cập dữ liệu học tập chi tiết của học sinh (`role = 'student'`) trong toàn trường, có thể lọc theo `profiles.class_name` do học sinh khai báo; hệ thống không chia bảng lớp học cố định (`classes` / `class_members`).
   - Ghi chú cá nhân `lesson_notes` chỉ chủ sở hữu đọc/ghi (RLS `user_id = auth.uid()`); không tạo policy hay RPC cho `teacher`/`admin` đọc ghi chú học sinh.
4. **Chống XSS & Bảo mật tệp:**
   - Không dùng `dangerouslySetInnerHTML`. Khi dùng `react-markdown`, không kích hoạt HTML thô chưa làm sạch.
   - Không bao giờ đưa `SUPABASE_SERVICE_ROLE_KEY` vào mã nguồn, file `.env` frontend (`VITE_*`), hoặc lịch sử Git. Khóa này chỉ được đọc từ biến môi trường bên trong Edge Functions.
6. **Tài khoản do giáo viên cấp:**
   - Không có tự đăng ký (`enable_signup = false`); không tạo trang/luồng đăng ký hay khôi phục mật khẩu qua email.
   - Đăng nhập bằng tên đăng nhập + mật khẩu; không thu thập email người dùng. Định danh nội bộ `<username>@<LOGIN_ID_DOMAIN>` không bao giờ hiển thị trên giao diện.
   - Vai trò chỉ đọc từ `app_metadata` (trigger `handle_new_user`); không bao giờ từ `user_metadata` hay dữ liệu client gửi.
   - Không ghi mật khẩu (kể cả mật khẩu ban đầu dùng chung) vào bảng, log, `audit_logs` hay tệp kết quả.
   - Mọi RPC công khai gọi `private.assert_can_use()` (chặn tài khoản bị khóa / chưa đổi mật khẩu ban đầu).
   - Học sinh là học sinh chung của mọi giáo viên: không phân quyền theo lớp, `class_name` chỉ để lọc. Giáo viên dùng chung 1 tài khoản `teacher` do admin cấp (có thể không bắt buộc đổi mật khẩu); giữ 1 tài khoản `admin` riêng (`DATABASE_SCHEMA.md` mục 9.7).
5. **Múi giờ chuẩn:**
   - Mọi tính toán nhiệm vụ hằng ngày, streak và bảng xếp hạng tuần sử dụng nhất quán múi giờ `Asia/Ho_Chi_Minh`.

---

## 5. Quy trình làm việc với Database & Migrations

- Không sửa trực tiếp schema bằng tay trên Dashboard mà không lưu migration.
- Mọi thay đổi CSDL phải viết thành file migration đánh số tuần tự trong `supabase/migrations/` (ví dụ: `0001_...sql`, `0002_...sql`).
- Sau khi thêm hoặc sửa schema/RPC, phải cập nhật đồng bộ:
  1. `DATABASE_SCHEMA.md` (nếu có thay đổi cấu trúc đã được duyệt).
  2. `src/types/database.types.ts` (qua `npm run db:types` / Supabase CLI).
  3. `src/types/domain.ts` (nếu thay đổi cấu trúc JSONB hoặc dữ liệu trả về của RPC).
- Mọi hàm `SECURITY DEFINER` trong PostgreSQL **phải** khai báo `SET search_path = public` và kiểm tra quyền truy cập (`auth.uid()`, vai trò) ở ngay đầu hàm.
- **Hàm nội bộ** (cộng XP, cấp độ, streak, nhiệm vụ, huy hiệu, trigger function) đặt trong schema `private`, không bao giờ ở `public`. Mỗi RPC công khai phải có `REVOKE EXECUTE ... FROM PUBLIC, anon` và `GRANT EXECUTE ... TO authenticated`.
- RLS không giới hạn cột: bảng nào client chỉ được sửa một số cột (như `profiles`) phải dùng `GRANT UPDATE (cột...)`; bảng chỉ ghi qua RPC phải `REVOKE INSERT, UPDATE, DELETE ... FROM anon, authenticated` (xem `DATABASE_SCHEMA.md` mục 6.1).
- Không xóa cứng câu hỏi/đề thi đã có lượt làm (FK `RESTRICT`); dùng `is_archived`. Không đặt `ON DELETE CASCADE` từ nội dung sang dữ liệu kết quả học tập của học sinh.

---

## 6. Lệnh kiểm tra chuẩn & Tiêu chuẩn hoàn thành (Definition of Done)

Trước khi báo cáo hoàn thành bất kỳ tác vụ lập trình nào, agent phải chạy và đảm bảo tất cả các lệnh sau vượt qua (0 lỗi):

```bash
npm run typecheck    # tsc --noEmit
npm run lint         # eslint
npm run build        # vite build
```

Khi có thay đổi database/migration (nếu môi trường có Supabase CLI):
```bash
supabase db reset    # Kiểm tra migration + seed.sql chạy sạch từ đầu
npm run db:types     # Sinh lại src/types/database.types.ts
```

### Checklist trước khi kết thúc mỗi đầu việc
- [ ] Đúng phạm vi phase hiện tại trong `IMPLEMENTATION_PLAN.md`, không tự ý mở rộng ngoài yêu cầu.
- [ ] Không vi phạm bất kỳ quy tắc nào ở mục 4 (RLS, `question_keys`, server-side scoring, không lộ khóa bí mật).
- [ ] Giao diện tiếng Việt tự nhiên, responsive trên cả desktop và mobile, có trạng thái loading/empty/error đầy đủ.
- [ ] `typecheck`, `lint`, `build` đều xanh.
