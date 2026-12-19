# DATABASE SCHEMA (SUPABASE POSTGRESQL)
## TRƯỜNG THPT TRẦN PHÚ - CHINH PHỤC KỲ THI TỐT NGHIỆP THPT MÔN TIN HỌC

> **Phiên bản:** 1.4.0  
> **Hệ quản trị:** Supabase PostgreSQL 15+  
> **Nguyên tắc cốt lõi:** 100% bảng trong schema `public` bật Row Level Security (RLS); tách riêng đáp án (`question_keys`); chấm điểm & tính XP/cấp độ/huy hiệu bằng PostgreSQL RPC (`SECURITY DEFINER`); hàm nội bộ đặt trong schema `private` không công khai qua API.
>
> **Thay đổi 1.4.0 (quản lý trực tiếp theo từng học sinh — đơn giản hóa lớp học):** bỏ 2 bảng `classes` và `class_members` (còn 20 bảng); thêm cột `profiles.class_name text NULL` để học sinh tự khai báo tên lớp học (vd `12A1`, cho phép tự sửa qua `GRANT UPDATE`); `assignments` dùng `target_class_name text NULL` (`NULL` = giao toàn khối 12); giáo viên quản lý và theo dõi trực tiếp từng học sinh (lọc tùy chọn theo `class_name`) qua nhóm RPC `get_students_overview`, `get_students_progress`, `get_students_topic_stats`, `get_students_exam_stats`; bỏ `class_id` trong `provision-accounts` và thêm trường `class_name` (tùy chọn).
>
> **Thay đổi 1.5.0 (Giai đoạn 2 — Thư viện lý thuyết chuyên sâu, migration `0008`–`0009`):** thêm `lessons.is_key_lesson` (đánh dấu trọng tâm), `lessons.attachments` (tệp tài liệu PDF/DOCX), `lesson_progress.study_seconds` + RPC `record_lesson_study_time` (đếm thời gian học), bảng riêng tư `lesson_notes` (ghi chú cá nhân từng học sinh, bật RLS chỉ chủ sở hữu), mở rộng bucket `lesson-media` lên 15MB hỗ trợ ảnh + PDF/DOCX; chuẩn hóa 11 chủ đề CT GDPT 2018 (7 Phần chung, 2 ICT, 2 CS).
>
> **Thay đổi 1.1.0 (bản vá bảo mật thiết kế):** (1) tách hàm nội bộ sang schema `private` + thu hồi quyền `EXECUTE` mặc định; (2) chặn cột nhạy cảm của `profiles` bằng quyền theo cột + trigger `current_user`; (3) học sinh không ghi trực tiếp `exam_attempt_answers`, lưu nháp qua RPC `save_exam_answer`; (4) `submit_practice_answer` từ chối câu thuộc đề đang thi; (5) `complete_lesson` tự tính điểm kiểm tra nhanh tại máy chủ; (6) XP & huy hiệu điểm thi chỉ tính lượt làm đầu (`exam_attempts.attempt_number`); (7) lưu trữ (`is_archived`) thay vì xóa câu hỏi/đề thi, FK chuyển `RESTRICT`, trigger ghi `audit_logs` khi xóa nội dung. Quyết định nghiệp vụ: ngưỡng vượt qua kiểm tra nhanh ≥ 80%; câu hỏi đề thi vẫn dùng cho luyện tập ngoài thời gian thi.
>
> **Thay đổi 1.2.0 (bổ sung RPC còn thiếu):** `mark_lesson_viewed`, `get_practice_questions`, `get_exam_attempt_questions`, `publish_exam` (+ quy tắc kiểm tra cấu trúc đề, mục 5.4), `admin_search_users`, `get_my_topic_mastery`, nhóm RPC thống kê giáo viên (`get_class_overview`, `get_class_student_progress`, `get_class_topic_stats`, `get_class_exam_stats`, mục 5.3); trigger `guard_exam_publish`, `guard_exam_questions`; ràng buộc `UNIQUE (exam_id, section, order_index)` trên `exam_questions`. Đã xác nhận: Phần I chỉ gồm nội dung chung.
>
> **Thay đổi 1.3.0 (tài khoản do giáo viên cấp):** bỏ tự đăng ký và mã tham gia lớp (`classes.join_code`, RPC `join_class_by_code`); đăng nhập bằng **tên đăng nhập + mật khẩu** (`profiles.username`), không dùng email thật; cấp tài khoản hàng loạt từ tệp với mật khẩu ban đầu dùng chung + bắt buộc đổi ở lần đăng nhập đầu (`profiles.must_change_password`); 3 Supabase Edge Functions `provision-accounts`, `manage-account`, `change-password` (mục 9); hàm `private.assert_can_use()` chặn tài khoản bị khóa/chưa đổi mật khẩu gọi RPC.

---

## 1. Kiểu dữ liệu ENUM chuẩn

Tất cả ENUM được định nghĩa trong migration đầu tiên (`supabase/migrations/0001_init_enums_and_core.sql`):

| Tên ENUM | Giá trị hợp lệ | Ý nghĩa |
| :--- | :--- | :--- |
| `user_role` | `'student'`, `'teacher'`, `'admin'` | Vai trò người dùng |
| `study_track` | `'cs'`, `'ict'` | Định hướng dự thi Phần II (Khoa học máy tính / Tin học ứng dụng) |
| `topic_track` | `'common'`, `'cs'`, `'ict'` | Phân nhóm nội dung chương trình Tin học 12 GDPT 2018 |
| `progress_status` | `'not_started'`, `'in_progress'`, `'completed'` | Trạng thái học bài lý thuyết |
| `question_type` | `'mcq'`, `'true_false_group'` | Trắc nghiệm 4 lựa chọn / Trắc nghiệm Đúng-Sai 4 ý |
| `cognitive_level` | `'biet'`, `'hieu'`, `'van_dung'` | Mức độ nhận thức (Nhận biết, Thông hiểu, Vận dụng) |
| `exam_type` | `'official'`, `'sample'`, `'mock'`, `'topic_test'` | Đề chính thức các năm / Đề minh họa / Đề thi thử / Kiểm tra chủ đề |
| `exam_section` | `'part1_mcq'`, `'part2_common'`, `'part2_cs'`, `'part2_ict'` | Cấu trúc phần thi chuẩn từ năm 2025 |
| `attempt_status` | `'in_progress'`, `'submitted'`, `'expired'` | Trạng thái lượt làm đề thi |
| `xp_source` | `'lesson'`, `'practice'`, `'exam'`, `'mission'`, `'streak'`, `'badge'` | Nguồn cộng XP |
| `mission_action` | `'complete_lesson'`, `'answer_practice_correct'`, `'submit_exam'`, `'earn_xp'` | Hành vi tính tiến độ nhiệm vụ hằng ngày |
| `assignment_type` | `'lesson'`, `'practice_topic'`, `'exam'` | Loại nhiệm vụ giáo viên giao cho lớp |
| `submission_status` | `'pending'`, `'in_progress'`, `'completed'`, `'late'` | Trạng thái hoàn thành nhiệm vụ được giao |

---

## 2. Sơ đồ quan hệ dữ liệu (ERD)

```mermaid
erDiagram
    PROFILES ||--o{ CLASSES : manages
    CLASSES ||--o{ CLASS_MEMBERS : has
    PROFILES ||--o{ CLASS_MEMBERS : joins

    TOPICS ||--o{ LESSONS : contains
    PROFILES ||--o{ LESSON_PROGRESS : tracks
    LESSONS ||--o{ LESSON_PROGRESS : measured_by

    TOPICS ||--o{ QUESTIONS : classifies
    LESSONS ||--o{ QUESTIONS : checks
    QUESTIONS ||--|| QUESTION_KEYS : secures_answer
    PROFILES ||--o{ PRACTICE_ATTEMPTS : practices
    QUESTIONS ||--o{ PRACTICE_ATTEMPTS : answered_in

    EXAMS ||--o{ EXAM_QUESTIONS : includes
    QUESTIONS ||--o{ EXAM_QUESTIONS : placed_in
    EXAMS ||--o{ EXAM_ATTEMPTS : taken_as
    PROFILES ||--o{ EXAM_ATTEMPTS : attempts
    EXAM_ATTEMPTS ||--o{ EXAM_ATTEMPT_ANSWERS : stores
    QUESTIONS ||--o{ EXAM_ATTEMPT_ANSWERS : answered_for

    PROFILES ||--o{ XP_LOGS : earns
    LEVELS ||--o{ PROFILES : ranks
    DAILY_MISSION_TEMPLATES ||--o{ USER_DAILY_MISSIONS : instantiates
    PROFILES ||--o{ USER_DAILY_MISSIONS : completes
    BADGES ||--o{ USER_BADGES : awarded_as
    PROFILES ||--o{ USER_BADGES : unlocks

    CLASSES ||--o{ ASSIGNMENTS : receives
    PROFILES ||--o{ ASSIGNMENTS : assigns
    ASSIGNMENTS ||--o{ ASSIGNMENT_SUBMISSIONS : tracks
    PROFILES ||--o{ ASSIGNMENT_SUBMISSIONS : submits
    PROFILES ||--o{ AUDIT_LOGS : performs
```

---

## 3. Chi tiết thiết kế 22 bảng dữ liệu

### Nhóm 1: Người dùng & Lớp học

#### 1. `profiles`
Mở rộng 1-1 từ `auth.users`.
| Cột | Kiểu dữ liệu | Ràng buộc | Mô tả |
| :--- | :--- | :--- | :--- |
| `id` | `uuid` | `PK, FK -> auth.users(id) ON DELETE CASCADE` | ID người dùng |
| `full_name` | `text` | `NOT NULL` | Họ và tên đầy đủ |
| `display_name` | `text` | `NOT NULL` | Tên hiển thị trên giao diện & bảng xếp hạng |
| `class_name` | `text` | `NULL CHECK (class_name IS NULL OR length(trim(class_name)) <= 32)` | Tên lớp học sinh tự khai báo (vd: `12A1`, `12A2`), dùng để lọc báo cáo & xếp hạng cùng lớp |
| `username` | `text` | `UNIQUE NOT NULL CHECK (username ~ '^[a-z0-9._]{3,32}$')` | Tên đăng nhập (chữ thường, số, `.`, `_`), do giáo viên/admin cấp; không tự đổi được |
| `must_change_password` | `boolean` | `NOT NULL DEFAULT true` | Bắt buộc đổi mật khẩu ở lần đăng nhập tiếp theo (bật khi cấp mới hoặc khi giáo viên đặt lại mật khẩu; chỉ Edge Function `change-password` tắt) |
| `avatar_url` | `text` | `NULL` | Đường dẫn ảnh đại diện trong Storage |
| `role` | `user_role` | `NOT NULL DEFAULT 'student'` | Vai trò hệ thống (chặn tự sửa từ client) |
| `track` | `study_track` | `NOT NULL DEFAULT 'ict'` | Định hướng dự thi mặc định (`cs` hoặc `ict`) |
| `xp` | `integer` | `NOT NULL DEFAULT 0 CHECK (xp >= 0)` | Tổng XP tích lũy (chỉ RPC cập nhật) |
| `level` | `integer` | `NOT NULL DEFAULT 1 FK -> levels(level)` | Cấp độ hiện tại (chỉ RPC cập nhật) |
| `streak_days` | `integer` | `NOT NULL DEFAULT 0` | Chuỗi ngày học liên tiếp |
| `longest_streak` | `integer` | `NOT NULL DEFAULT 0` | Kỷ lục chuỗi ngày học |
| `last_active_date` | `date` | `NULL` | Ngày hoạt động gần nhất theo giờ Việt Nam |
| `is_active` | `boolean` | `NOT NULL DEFAULT true` | Trạng thái hoạt động tài khoản |
| `created_at` | `timestamptz` | `NOT NULL DEFAULT now()` | Thời điểm tạo |
| `updated_at` | `timestamptz` | `NOT NULL DEFAULT now()` | Thời điểm cập nhật |

#### 2. `classes`
| Cột | Kiểu dữ liệu | Ràng buộc | Mô tả |
| :--- | :--- | :--- | :--- |
| `id` | `uuid` | `PK DEFAULT gen_random_uuid()` | ID lớp học |
| `name` | `text` | `NOT NULL` | Tên lớp (vd: `12A1`, `12A2`) |
| `school_year` | `text` | `NOT NULL` | Năm học (vd: `2026-2027`) |
| `teacher_id` | `uuid` | `NOT NULL FK -> profiles(id)` | Giáo viên phụ trách lớp |
| `is_archived` | `boolean` | `NOT NULL DEFAULT false` | Lưu trữ khi kết thúc năm học |
| `created_at` | `timestamptz` | `NOT NULL DEFAULT now()` | Thời điểm tạo |
| `updated_at` | `timestamptz` | `NOT NULL DEFAULT now()` | Thời điểm cập nhật |

#### 3. `class_members`
| Cột | Kiểu dữ liệu | Ràng buộc | Mô tả |
| :--- | :--- | :--- | :--- |
| `id` | `uuid` | `PK DEFAULT gen_random_uuid()` | ID thành viên |
| `class_id` | `uuid` | `NOT NULL FK -> classes(id) ON DELETE CASCADE` | ID lớp |
| `student_id` | `uuid` | `NOT NULL FK -> profiles(id) ON DELETE CASCADE` | ID học sinh |
| `joined_at` | `timestamptz` | `NOT NULL DEFAULT now()` | Thời điểm vào lớp |
| *Ràng buộc* | | `UNIQUE (class_id, student_id)` | Không trùng học sinh trong cùng lớp |

---

### Nhóm 2: Thư viện Lý thuyết GDPT 2018

#### 4. `topics`
| Cột | Kiểu dữ liệu | Ràng buộc | Mô tả |
| :--- | :--- | :--- | :--- |
| `id` | `uuid` | `PK DEFAULT gen_random_uuid()` | ID chủ đề |
| `code` | `text` | `UNIQUE NOT NULL` | Mã chủ đề (vd: `A`, `B`, `D`, `F`, `G`, `CS-1`, `ICT-1`) |
| `title` | `text` | `NOT NULL` | Tên chủ đề |
| `slug` | `text` | `UNIQUE NOT NULL` | Slug URL |
| `description` | `text` | `NOT NULL DEFAULT ''` | Mô tả ngắn |
| `track` | `topic_track` | `NOT NULL DEFAULT 'common'` | Nhóm nội dung (`common` / `cs` / `ict`) |
| `icon` | `text` | `NULL` | Tên icon `lucide-react` |
| `order_index` | `integer` | `NOT NULL DEFAULT 0` | Thứ tự hiển thị |
| `is_published` | `boolean` | `NOT NULL DEFAULT false` | Trạng thái xuất bản |
| `created_by` | `uuid` | `FK -> profiles(id) ON DELETE SET NULL` | Người tạo |
| `created_at` | `timestamptz` | `NOT NULL DEFAULT now()` | Thời điểm tạo |
| `updated_at` | `timestamptz` | `NOT NULL DEFAULT now()` | Thời điểm cập nhật |

#### 5. `lessons`
| Cột | Kiểu dữ liệu | Ràng buộc | Mô tả |
| :--- | :--- | :--- | :--- |
| `id` | `uuid` | `PK DEFAULT gen_random_uuid()` | ID bài học |
| `topic_id` | `uuid` | `NOT NULL FK -> topics(id) ON DELETE CASCADE` | Chủ đề chứa bài học |
| `title` | `text` | `NOT NULL` | Tiêu đề bài học |
| `slug` | `text` | `UNIQUE NOT NULL` | Slug URL |
| `summary` | `text` | `NOT NULL DEFAULT ''` | Tóm tắt mục tiêu bài học |
| `content_md` | `text` | `NOT NULL` | Nội dung lý thuyết, ví dụ, code block (Markdown) |
| `estimated_minutes` | `integer` | `NOT NULL DEFAULT 15 CHECK (estimated_minutes > 0)` | Thời lượng học ước tính |
| `xp_reward` | `integer` | `NOT NULL DEFAULT 30 CHECK (xp_reward >= 0)` | XP thưởng khi hoàn thành lần đầu |
| `order_index` | `integer` | `NOT NULL DEFAULT 0` | Thứ tự trong chủ đề |
| `is_published` | `boolean` | `NOT NULL DEFAULT false` | Trạng thái xuất bản |
| `created_by` | `uuid` | `FK -> profiles(id) ON DELETE SET NULL` | Người soạn |
| `created_at` | `timestamptz` | `NOT NULL DEFAULT now()` | Thời điểm tạo |
| `updated_at` | `timestamptz` | `NOT NULL DEFAULT now()` | Thời điểm cập nhật |

#### 6. `lesson_progress`
| Cột | Kiểu dữ liệu | Ràng buộc | Mô tả |
| :--- | :--- | :--- | :--- |
| `id` | `uuid` | `PK DEFAULT gen_random_uuid()` | ID bản ghi tiến độ |
| `user_id` | `uuid` | `NOT NULL FK -> profiles(id) ON DELETE CASCADE` | ID học sinh |
| `lesson_id` | `uuid` | `NOT NULL FK -> lessons(id) ON DELETE CASCADE` | ID bài học |
| `status` | `progress_status` | `NOT NULL DEFAULT 'in_progress'` | Trạng thái học |
| `check_score` | `numeric(5,2)` | `NULL` | Điểm kiểm tra nhanh cuối bài (0–100%) — do RPC `complete_lesson` tự tính từ `practice_attempts`, **không nhận từ client** |
| `completed_at` | `timestamptz` | `NULL` | Thời điểm hoàn thành lần đầu |
| `last_viewed_at` | `timestamptz` | `NOT NULL DEFAULT now()` | Lần xem gần nhất |
| *Ràng buộc* | | `UNIQUE (user_id, lesson_id)` | Mỗi học sinh 1 bản ghi/bài học |

---

### Nhóm 3: Ngân hàng Câu hỏi & Luyện tập

#### 7. `questions` *(Công khai đề bài khi `is_published = true`, KHÔNG chứa đáp án)*
| Cột | Kiểu dữ liệu | Ràng buộc | Mô tả |
| :--- | :--- | :--- | :--- |
| `id` | `uuid` | `PK DEFAULT gen_random_uuid()` | ID câu hỏi |
| `topic_id` | `uuid` | `NOT NULL FK -> topics(id) ON DELETE RESTRICT` | Chủ đề |
| `lesson_id` | `uuid` | `NULL FK -> lessons(id) ON DELETE SET NULL` | Gắn bài học nếu là câu kiểm tra cuối bài |
| `question_type` | `question_type` | `NOT NULL` | `'mcq'` hoặc `'true_false_group'` |
| `cognitive_level` | `cognitive_level` | `NOT NULL` | `'biet'`, `'hieu'`, `'van_dung'` |
| `track` | `topic_track` | `NOT NULL DEFAULT 'common'` | `'common'`, `'cs'`, `'ict'` |
| `content_md` | `text` | `NOT NULL` | Đề bài/ngữ cảnh (Markdown + code + ảnh) |
| `options` | `jsonb` | `NOT NULL` | Danh sách phương án/phát biểu (xem định dạng bên dưới) |
| `is_lesson_check` | `boolean` | `NOT NULL DEFAULT false` | Dùng cho kiểm tra nhanh cuối bài |
| `is_published` | `boolean` | `NOT NULL DEFAULT false` | Trạng thái xuất bản |
| `is_archived` | `boolean` | `NOT NULL DEFAULT false` | Đã lưu trữ (thay cho xóa cứng khi câu hỏi đã có lượt làm); học sinh không thấy và không luyện được |
| `created_by` | `uuid` | `FK -> profiles(id) ON DELETE SET NULL` | Người tạo |
| `created_at` | `timestamptz` | `NOT NULL DEFAULT now()` | Thời điểm tạo |
| `updated_at` | `timestamptz` | `NOT NULL DEFAULT now()` | Thời điểm cập nhật |

#### 8. `question_keys` *(Tách riêng 1-1 để chống gian lận đáp án qua RLS)*
| Cột | Kiểu dữ liệu | Ràng buộc | Mô tả |
| :--- | :--- | :--- | :--- |
| `question_id` | `uuid` | `PK, FK -> questions(id) ON DELETE CASCADE` | Liên kết 1-1 với câu hỏi |
| `correct_answer` | `jsonb` | `NOT NULL` | Đáp án đúng (xem định dạng bên dưới) |
| `explanation_md` | `text` | `NOT NULL DEFAULT ''` | Lời giải chi tiết Markdown |
| `updated_at` | `timestamptz` | `NOT NULL DEFAULT now()` | Thời điểm cập nhật |

**Chuẩn JSONB cho `options`, `correct_answer` và `selected_answer`:**
```json
// 1. Với question_type = 'mcq':
// questions.options:
[
  { "key": "A", "text": "Thẻ <a> dùng để tạo siêu liên kết." },
  { "key": "B", "text": "Thẻ <p> dùng để chèn ảnh." },
  { "key": "C", "text": "Thẻ <ul> dùng để tạo bảng." },
  { "key": "D", "text": "Thẻ <tr> dùng để tạo tiêu đề." }
]
// question_keys.correct_answer & selected_answer:
{ "answer": "A" }

// 2. Với question_type = 'true_false_group':
// questions.options:
[
  { "key": "a", "text": "Địa chỉ IPv4 có độ dài 32 bit." },
  { "key": "b", "text": "Router chỉ hoạt động trong cùng một mạng LAN." },
  { "key": "c", "text": "Giao thức TCP đảm bảo truyền dữ liệu tin cậy." },
  { "key": "d", "text": "Switch làm việc chủ yếu ở tầng ứng dụng." }
]
// question_keys.correct_answer & selected_answer:
{ "a": true, "b": false, "c": true, "d": false }
```

#### 9. `practice_attempts`
| Cột | Kiểu dữ liệu | Ràng buộc | Mô tả |
| :--- | :--- | :--- | :--- |
| `id` | `uuid` | `PK DEFAULT gen_random_uuid()` | ID lượt trả lời |
| `user_id` | `uuid` | `NOT NULL FK -> profiles(id) ON DELETE CASCADE` | ID học sinh |
| `question_id` | `uuid` | `NOT NULL FK -> questions(id) ON DELETE RESTRICT` | ID câu hỏi (không cho xóa cứng câu hỏi đã có lượt làm → dùng `is_archived`) |
| `topic_id` | `uuid` | `NOT NULL FK -> topics(id)` | Denormalized để thống kê nhanh theo chủ đề |
| `selected_answer` | `jsonb` | `NOT NULL` | Câu trả lời học sinh chọn |
| `is_correct` | `boolean` | `NOT NULL` | `true` nếu đúng tuyệt đối (MCQ đúng hoặc Đúng/Sai 4/4) |
| `score_ratio` | `numeric(4,2)` | `NOT NULL CHECK (score_ratio BETWEEN 0 AND 1)` | Tỷ lệ điểm đạt được (`0`, `0.1`, `0.25`, `0.5`, `1`) |
| `xp_earned` | `integer` | `NOT NULL DEFAULT 0` | XP cộng cho lượt này |
| `time_spent_sec` | `integer` | `NOT NULL DEFAULT 0` | Thời gian làm câu hỏi (giây) |
| `created_at` | `timestamptz` | `NOT NULL DEFAULT now()` | Thời điểm làm |

---

### Nhóm 4: Đề thi Tốt nghiệp THPT & Đề thi thử

#### 10. `exams`
| Cột | Kiểu dữ liệu | Ràng buộc | Mô tả |
| :--- | :--- | :--- | :--- |
| `id` | `uuid` | `PK DEFAULT gen_random_uuid()` | ID đề thi |
| `title` | `text` | `NOT NULL` | Tên đề thi |
| `slug` | `text` | `UNIQUE NOT NULL` | Slug URL |
| `description` | `text` | `NOT NULL DEFAULT ''` | Mô tả đề thi |
| `exam_type` | `exam_type` | `NOT NULL` | Loại đề (`official`, `sample`, `mock`, `topic_test`) |
| `exam_year` | `smallint` | `NULL` | Năm thi (vd: `2025`, `2026`) |
| `source` | `text` | `NOT NULL DEFAULT 'Trường THPT Trần Phú'` | Nguồn đề |
| `duration_minutes` | `integer` | `NOT NULL DEFAULT 50 CHECK (duration_minutes > 0)` | Thời gian làm bài (phút) |
| `total_score` | `numeric(4,2)` | `NOT NULL DEFAULT 10.00` | Điểm tối đa |
| `is_published` | `boolean` | `NOT NULL DEFAULT false` | Trạng thái xuất bản |
| `is_archived` | `boolean` | `NOT NULL DEFAULT false` | Đã lưu trữ (thay cho xóa cứng khi đề đã có lượt làm); ẩn với học sinh, giữ nguyên lịch sử điểm |
| `created_by` | `uuid` | `FK -> profiles(id) ON DELETE SET NULL` | Người tạo |
| `created_at` | `timestamptz` | `NOT NULL DEFAULT now()` | Thời điểm tạo |
| `updated_at` | `timestamptz` | `NOT NULL DEFAULT now()` | Thời điểm cập nhật |

#### 11. `exam_questions`
| Cột | Kiểu dữ liệu | Ràng buộc | Mô tả |
| :--- | :--- | :--- | :--- |
| `id` | `uuid` | `PK DEFAULT gen_random_uuid()` | ID liên kết |
| `exam_id` | `uuid` | `NOT NULL FK -> exams(id) ON DELETE CASCADE` | ID đề thi |
| `question_id` | `uuid` | `NOT NULL FK -> questions(id) ON DELETE RESTRICT` | ID câu hỏi |
| `section` | `exam_section` | `NOT NULL` | `part1_mcq` / `part2_common` / `part2_cs` / `part2_ict` |
| `order_index` | `integer` | `NOT NULL` | Thứ tự câu trong phần |
| `points` | `numeric(4,2)` | `NOT NULL CHECK (points > 0)` | Trọng số điểm (`0.25` cho Phần I, `1.00` cho Phần II) |
| *Ràng buộc* | | `UNIQUE (exam_id, question_id)` | Không trùng câu hỏi trong cùng 1 đề |
| *Ràng buộc* | | `UNIQUE (exam_id, section, order_index)` | Không trùng số thứ tự câu trong cùng 1 phần |

#### 12. `exam_attempts`
| Cột | Kiểu dữ liệu | Ràng buộc | Mô tả |
| :--- | :--- | :--- | :--- |
| `id` | `uuid` | `PK DEFAULT gen_random_uuid()` | ID lượt thi |
| `exam_id` | `uuid` | `NOT NULL FK -> exams(id) ON DELETE RESTRICT` | ID đề thi (không cho xóa cứng đề đã có lượt làm → dùng `is_archived`) |
| `user_id` | `uuid` | `NOT NULL FK -> profiles(id) ON DELETE CASCADE` | ID học sinh |
| `attempt_number` | `integer` | `NOT NULL CHECK (attempt_number >= 1)` | Số thứ tự lượt làm của học sinh với đề này (do `start_exam_attempt` gán); lượt `1` là lượt tính XP, huy hiệu điểm số và thống kê "điểm lần đầu" |
| `chosen_track` | `study_track` | `NOT NULL DEFAULT 'ict'` | Định hướng Phần II học sinh chọn thi |
| `status` | `attempt_status` | `NOT NULL DEFAULT 'in_progress'` | Trạng thái lượt thi |
| `started_at` | `timestamptz` | `NOT NULL DEFAULT now()` | Thời điểm bắt đầu (tính giờ phía server) |
| `submitted_at` | `timestamptz` | `NULL` | Thời điểm nộp bài |
| `time_spent_sec` | `integer` | `NOT NULL DEFAULT 0` | Tổng thời gian làm bài (giây) |
| `score` | `numeric(4,2)` | `NULL` | Điểm tổng (0.00 – 10.00) |
| `correct_count` | `integer` | `NOT NULL DEFAULT 0` | Số câu đúng hoàn toàn |
| `xp_earned` | `integer` | `NOT NULL DEFAULT 0` | XP thưởng nhận được (luôn `0` với lượt làm lại `attempt_number > 1`) |
| *Ràng buộc* | | `UNIQUE (user_id, exam_id, attempt_number)` | Không trùng số thứ tự lượt làm |

#### 13. `exam_attempt_answers`
| Cột | Kiểu dữ liệu | Ràng buộc | Mô tả |
| :--- | :--- | :--- | :--- |
| `id` | `uuid` | `PK DEFAULT gen_random_uuid()` | ID câu trả lời |
| `attempt_id` | `uuid` | `NOT NULL FK -> exam_attempts(id) ON DELETE CASCADE` | ID lượt thi |
| `question_id` | `uuid` | `NOT NULL FK -> questions(id) ON DELETE RESTRICT` | ID câu hỏi |
| `selected_answer` | `jsonb` | `NULL` | Đáp án chọn (lưu nháp **chỉ qua RPC `save_exam_answer`** khi `in_progress`) |
| `is_correct` | `boolean` | `NULL` | Kết quả đúng hoàn toàn (chỉ `submit_exam_attempt` ghi khi nộp bài) |
| `score_awarded` | `numeric(4,2)` | `NOT NULL DEFAULT 0` | Điểm chấm được cho câu này (chỉ `submit_exam_attempt` ghi) |
| `updated_at` | `timestamptz` | `NOT NULL DEFAULT now()` | Lần lưu nháp cuối |
| *Ràng buộc* | | `UNIQUE (attempt_id, question_id)` | Mỗi câu 1 đáp án trong 1 lượt thi |

---

### Nhóm 5: Gamification (XP, Cấp độ, Nhiệm vụ hằng ngày, Huy hiệu)

#### 14. `levels`
| Cột | Kiểu dữ liệu | Ràng buộc | Mô tả |
| :--- | :--- | :--- | :--- |
| `level` | `integer` | `PK CHECK (level >= 1)` | Số cấp độ (1..20) |
| `title` | `text` | `NOT NULL` | Danh hiệu cấp độ (vd: `Khởi động Bit`, `Thủ khoa Trần Phú`) |
| `min_xp` | `integer` | `UNIQUE NOT NULL CHECK (min_xp >= 0)` | Mốc XP tối thiểu để đạt cấp |
| `badge_icon` | `text` | `NULL` | Biểu tượng cấp độ |

#### 15. `xp_logs`
| Cột | Kiểu dữ liệu | Ràng buộc | Mô tả |
| :--- | :--- | :--- | :--- |
| `id` | `uuid` | `PK DEFAULT gen_random_uuid()` | ID giao dịch XP |
| `user_id` | `uuid` | `NOT NULL FK -> profiles(id) ON DELETE CASCADE` | ID học sinh |
| `source_type` | `xp_source` | `NOT NULL` | Nguồn XP |
| `source_id` | `uuid` | `NULL` | ID thực thể nguồn (bài học, câu hỏi, lượt thi, nhiệm vụ...) |
| `amount` | `integer` | `NOT NULL CHECK (amount > 0)` | Số XP cộng thêm |
| `created_at` | `timestamptz` | `NOT NULL DEFAULT now()` | Thời điểm cộng (dùng tính BXH tuần) |

#### 16. `daily_mission_templates`
| Cột | Kiểu dữ liệu | Ràng buộc | Mô tả |
| :--- | :--- | :--- | :--- |
| `id` | `uuid` | `PK DEFAULT gen_random_uuid()` | ID mẫu nhiệm vụ |
| `code` | `text` | `UNIQUE NOT NULL` | Mã định danh (vd: `READ_1_LESSON`) |
| `title` | `text` | `NOT NULL` | Tiêu đề nhiệm vụ |
| `description` | `text` | `NOT NULL DEFAULT ''` | Mô tả chi tiết |
| `action_type` | `mission_action` | `NOT NULL` | Loại hành vi được đếm |
| `target_count` | `integer` | `NOT NULL CHECK (target_count > 0)` | Mục tiêu cần đạt |
| `xp_reward` | `integer` | `NOT NULL CHECK (xp_reward > 0)` | XP thưởng khi hoàn thành |
| `is_active` | `boolean` | `NOT NULL DEFAULT true` | Có phát hằng ngày không |

#### 17. `user_daily_missions`
| Cột | Kiểu dữ liệu | Ràng buộc | Mô tả |
| :--- | :--- | :--- | :--- |
| `id` | `uuid` | `PK DEFAULT gen_random_uuid()` | ID nhiệm vụ trong ngày |
| `user_id` | `uuid` | `NOT NULL FK -> profiles(id) ON DELETE CASCADE` | ID học sinh |
| `template_id` | `uuid` | `NOT NULL FK -> daily_mission_templates(id) ON DELETE CASCADE` | Mẫu nhiệm vụ |
| `mission_date` | `date` | `NOT NULL` | Ngày áp dụng (`Asia/Ho_Chi_Minh`) |
| `current_count` | `integer` | `NOT NULL DEFAULT 0` | Tiến độ hiện tại |
| `target_count` | `integer` | `NOT NULL` | Mục tiêu snapshot tại thời điểm tạo |
| `is_completed` | `boolean` | `NOT NULL DEFAULT false` | Đã đạt mục tiêu |
| `is_claimed` | `boolean` | `NOT NULL DEFAULT false` | Đã nhận thưởng XP |
| `completed_at` | `timestamptz` | `NULL` | Thời điểm hoàn thành |
| *Ràng buộc* | | `UNIQUE (user_id, template_id, mission_date)` | Mỗi ngày mỗi mẫu 1 lần |

#### 18. `badges`
| Cột | Kiểu dữ liệu | Ràng buộc | Mô tả |
| :--- | :--- | :--- | :--- |
| `id` | `uuid` | `PK DEFAULT gen_random_uuid()` | ID huy hiệu |
| `code` | `text` | `UNIQUE NOT NULL` | Mã huy hiệu (vd: `STREAK_7`, `EXAM_SCORE_9`) |
| `name` | `text` | `NOT NULL` | Tên huy hiệu |
| `description` | `text` | `NOT NULL` | Điều kiện đạt huy hiệu |
| `icon` | `text` | `NOT NULL` | Tên icon / emoji / đường dẫn ảnh |
| `rule_type` | `text` | `NOT NULL` | Loại quy tắc kiểm tra (`streak_days`, `lessons_completed`, `practice_correct`, `exam_score_9`, `exams_submitted`) |
| `rule_threshold` | `integer` | `NOT NULL` | Ngưỡng mở khóa |
| `xp_bonus` | `integer` | `NOT NULL DEFAULT 50` | XP thưởng khi mở khóa |

#### 19. `user_badges`
| Cột | Kiểu dữ liệu | Ràng buộc | Mô tả |
| :--- | :--- | :--- | :--- |
| `id` | `uuid` | `PK DEFAULT gen_random_uuid()` | ID nhận huy hiệu |
| `user_id` | `uuid` | `NOT NULL FK -> profiles(id) ON DELETE CASCADE` | ID học sinh |
| `badge_id` | `uuid` | `NOT NULL FK -> badges(id) ON DELETE CASCADE` | ID huy hiệu |
| `earned_at` | `timestamptz` | `NOT NULL DEFAULT now()` | Thời điểm mở khóa |
| *Ràng buộc* | | `UNIQUE (user_id, badge_id)` | Mỗi huy hiệu mở khóa 1 lần |

---

### Nhóm 6: Giao nhiệm vụ từ Giáo viên & Kiểm toán (Audit)

#### 20. `assignments`
| Cột | Kiểu dữ liệu | Ràng buộc | Mô tả |
| :--- | :--- | :--- | :--- |
| `id` | `uuid` | `PK DEFAULT gen_random_uuid()` | ID nhiệm vụ lớp |
| `class_id` | `uuid` | `NOT NULL FK -> classes(id) ON DELETE CASCADE` | Lớp được giao |
| `teacher_id` | `uuid` | `NOT NULL FK -> profiles(id)` | Giáo viên giao |
| `title` | `text` | `NOT NULL` | Tiêu đề nhiệm vụ |
| `description` | `text` | `NOT NULL DEFAULT ''` | Ghi chú/dặn dò |
| `assignment_type` | `assignment_type` | `NOT NULL` | `'lesson'` / `'practice_topic'` / `'exam'` |
| `target_id` | `uuid` | `NOT NULL` | ID của bài học, chủ đề hoặc đề thi |
| `target_count` | `integer` | `NOT NULL DEFAULT 1` | Số lượng mục tiêu (vd: làm >= 10 câu luyện tập) |
| `due_at` | `timestamptz` | `NULL` | Hạn nộp |
| `is_published` | `boolean` | `NOT NULL DEFAULT true` | Hiển thị cho học sinh |
| `created_at` | `timestamptz` | `NOT NULL DEFAULT now()` | Thời điểm tạo |
| `updated_at` | `timestamptz` | `NOT NULL DEFAULT now()` | Thời điểm cập nhật |

#### 21. `assignment_submissions`
| Cột | Kiểu dữ liệu | Ràng buộc | Mô tả |
| :--- | :--- | :--- | :--- |
| `id` | `uuid` | `PK DEFAULT gen_random_uuid()` | ID bài nộp |
| `assignment_id` | `uuid` | `NOT NULL FK -> assignments(id) ON DELETE CASCADE` | ID nhiệm vụ |
| `student_id` | `uuid` | `NOT NULL FK -> profiles(id) ON DELETE CASCADE` | ID học sinh |
| `status` | `submission_status` | `NOT NULL DEFAULT 'pending'` | `'pending'`, `'in_progress'`, `'completed'`, `'late'` |
| `score` | `numeric(5,2)` | `NULL` | Điểm đạt được (nếu có) |
| `completed_at` | `timestamptz` | `NULL` | Thời điểm hoàn thành |
| `updated_at` | `timestamptz` | `NOT NULL DEFAULT now()` | Thời điểm cập nhật |
| *Ràng buộc* | | `UNIQUE (assignment_id, student_id)` | Mỗi học sinh 1 tiến độ/nhiệm vụ |

#### 22. `audit_logs`
| Cột | Kiểu dữ liệu | Ràng buộc | Mô tả |
| :--- | :--- | :--- | :--- |
| `id` | `uuid` | `PK DEFAULT gen_random_uuid()` | ID nhật ký |
| `actor_id` | `uuid` | `NULL FK -> profiles(id) ON DELETE SET NULL` | Người thực hiện |
| `action` | `text` | `NOT NULL` | Tên hành động (`role_changed`, `exam_deleted`, `report_exported`...) |
| `entity_type` | `text` | `NOT NULL` | Tên đối tượng (`profiles`, `exams`, `classes`...) |
| `entity_id` | `uuid` | `NULL` | ID đối tượng bị tác động |
| `metadata` | `jsonb` | `NOT NULL DEFAULT '{}'::jsonb` | Chi tiết bổ sung (không chứa mật khẩu/token) |
| `created_at` | `timestamptz` | `NOT NULL DEFAULT now()` | Thời điểm thực hiện |

---

## 4. Chỉ mục hiệu năng (Indexes)

```sql
-- Truy vấn thư viện & câu hỏi theo bộ lọc
CREATE INDEX idx_lessons_topic_order ON lessons(topic_id, order_index) WHERE is_published = true;
CREATE INDEX idx_questions_filter ON questions(topic_id, cognitive_level, question_type, track) WHERE is_published = true AND is_archived = false;
CREATE INDEX idx_questions_lesson_check ON questions(lesson_id) WHERE is_lesson_check = true AND is_published = true AND is_archived = false;
CREATE INDEX idx_exam_questions_question ON exam_questions(question_id);            -- submit_practice_answer: kiểm tra câu có thuộc đề đang thi
CREATE INDEX idx_exam_attempts_user_in_progress ON exam_attempts(user_id) WHERE status = 'in_progress';

-- Truy vấn luyện tập, đề thi & báo cáo giáo viên
CREATE INDEX idx_practice_user_topic ON practice_attempts(user_id, topic_id, created_at DESC);
CREATE INDEX idx_practice_user_question_day ON practice_attempts(user_id, question_id, created_at DESC);
CREATE INDEX idx_exam_questions_exam_section ON exam_questions(exam_id, section, order_index);
CREATE INDEX idx_exam_attempts_user_exam ON exam_attempts(user_id, exam_id, started_at DESC);
CREATE INDEX idx_exam_attempt_answers_attempt ON exam_attempt_answers(attempt_id);

-- Gamification & Bảng xếp hạng tuần
CREATE INDEX idx_xp_logs_created_user ON xp_logs(created_at DESC, user_id);
CREATE INDEX idx_user_daily_missions_user_date ON user_daily_missions(user_id, mission_date);
CREATE INDEX idx_profiles_xp_desc ON profiles(xp DESC) WHERE role = 'student' AND is_active = true;

-- Lớp học & Nhiệm vụ giáo viên
CREATE INDEX idx_class_members_student ON class_members(student_id);
CREATE INDEX idx_class_members_class ON class_members(class_id);
CREATE INDEX idx_assignments_class_due ON assignments(class_id, due_at);
```

---

## 5. Hàm máy chủ (PostgreSQL RPC & Triggers)

Mọi nghiệp vụ nhạy cảm đều cài đặt dưới dạng **PostgreSQL Function (`SECURITY DEFINER`, `SET search_path = public`)** và kiểm tra rõ `auth.uid()`.

### 5.1. Phân tách hàm công khai (RPC) và hàm nội bộ — BẮT BUỘC

PostgREST công khai **mọi** hàm trong schema `public` thành endpoint `/rest/v1/rpc/<tên_hàm>`, và PostgreSQL mặc định cấp `EXECUTE` cho `PUBLIC`. Nếu một hàm nội bộ như "cộng XP" nằm trong `public` với `SECURITY DEFINER`, học sinh có thể gọi trực tiếp để tự cộng XP. Do đó:

- **RPC công khai** (client được phép gọi — liệt kê ở bảng 5.2): đặt trong `public`, `SECURITY DEFINER`, `SET search_path = public`. Dòng đầu tiên của thân hàm phải kiểm tra `auth.uid() IS NOT NULL`, gọi `private.assert_can_use()` (tài khoản không bị khóa, đã đổi mật khẩu ban đầu), rồi kiểm tra vai trò/quyền sở hữu. Cấp quyền tường minh:
  ```sql
  REVOKE EXECUTE ON FUNCTION public.<rpc>(...) FROM PUBLIC, anon;
  GRANT  EXECUTE ON FUNCTION public.<rpc>(...) TO authenticated;
  ```
- **Hàm nội bộ** (cộng XP & cập nhật cấp độ, streak, tiến độ nhiệm vụ, xét huy hiệu, đồng bộ `assignment_submissions`, các trigger function): đặt trong schema **`private`** — schema này **không** nằm trong danh sách *Exposed schemas* của API nên không thể gọi qua PostgREST. Chỉ được gọi từ bên trong RPC công khai hoặc trigger.
  ```sql
  CREATE SCHEMA IF NOT EXISTS private;
  REVOKE ALL ON SCHEMA private FROM PUBLIC, anon, authenticated;
  ```
  Ví dụ hàm nội bộ: `private.award_xp(p_user_id, p_source xp_source, p_source_id, p_amount)` (ghi `xp_logs`, cộng `profiles.xp`, tính lại `level`), `private.touch_streak(p_user_id)`, `private.bump_mission(p_user_id, p_action mission_action, p_delta)`, `private.check_badges(p_user_id)`, `private.sync_assignment_submission(...)`.
- **Ngăn hàm mới tự động mở quyền** (đặt ngay trong migration `0001`):
  ```sql
  ALTER DEFAULT PRIVILEGES IN SCHEMA public  REVOKE EXECUTE ON FUNCTIONS FROM PUBLIC;
  ALTER DEFAULT PRIVILEGES IN SCHEMA private REVOKE EXECUTE ON FUNCTIONS FROM PUBLIC;
  ```
- **Helper RLS** (`is_admin()`, `is_teacher_or_admin()`, `is_teacher_of_student()`) được phép ở `public` vì RLS chạy với quyền của người gọi nên `authenticated` cần `EXECUTE`; các hàm này chỉ đọc và chỉ trả lời câu hỏi về chính người gọi, không ghi dữ liệu.

### 5.2. Danh sách hàm & trigger

| Hàm / Trigger | Loại | Chức năng chính |
| :--- | :--- | :--- |
| `private.handle_new_user()` | Trigger (`AFTER INSERT ON auth.users`) | Tự tạo bản ghi `profiles` khi Edge Function `provision-accounts` tạo tài khoản. Đọc `role`, `username`, `full_name`, `track` **chỉ từ `raw_app_meta_data`** (chỉ khóa `service_role` ghi được); **không bao giờ** đọc vai trò từ `raw_user_meta_data`. Mặc định `role = 'student'`, `must_change_password = true`, `display_name = full_name`. |
| `private.assert_can_use()` | Hàm nội bộ | Gọi ở **dòng đầu mọi RPC công khai** (sau kiểm tra `auth.uid()`): từ chối nếu `profiles.is_active = false` (tài khoản bị khóa) hoặc `must_change_password = true` (chưa đổi mật khẩu ban đầu dùng chung). |
| `private.guard_profile_sensitive_columns()` | Trigger (`BEFORE UPDATE ON profiles`) | **Lớp bảo vệ thứ hai** (lớp chính là quyền theo cột ở mục 6.1). Nếu `current_user IN ('authenticated', 'anon')` — tức câu lệnh đến trực tiếp từ client, không đi qua hàm `SECURITY DEFINER` (bên trong hàm đó `current_user` là chủ sở hữu hàm) — và có thay đổi ở `role`, `username`, `must_change_password`, `xp`, `level`, `streak_days`, `longest_streak`, `last_active_date`, `is_active` thì `RAISE EXCEPTION`. **Không** dựa vào JWT claim vì claim vẫn tồn tại khi đang chạy trong RPC hợp lệ. |
| `private.set_updated_at()` | Trigger dùng chung | Tự động cập nhật cột `updated_at = now()`. |
| `private.log_content_deletion()` | Trigger (`AFTER DELETE ON topics, lessons, questions, exams`) | `SECURITY DEFINER`; ghi `audit_logs` (`action = '<bảng>_deleted'`, `actor_id = auth.uid()`, `metadata` gồm tiêu đề/mã của bản ghi bị xóa). |
| `is_teacher_or_admin()` / `is_admin()` | Helper SQL (`STABLE`) | Trả về boolean kiểm tra vai trò người dùng hiện tại phục vụ RLS. |
| `is_teacher_of_student(p_student_id uuid)` | Helper SQL (`STABLE`) | Kiểm tra `auth.uid()` có phải giáo viên phụ trách ít nhất 1 lớp chứa `p_student_id`. |
| `ensure_daily_missions()` | RPC | Tự sinh bộ nhiệm vụ ngày hôm nay (giờ `Asia/Ho_Chi_Minh`) từ `daily_mission_templates` cho học sinh. |
| `complete_lesson(p_lesson_id uuid)` | RPC | **Không nhận điểm từ client.** Máy chủ tự tính `check_score` = tỷ lệ câu kiểm tra nhanh của bài (`is_lesson_check = true`, đã xuất bản, chưa lưu trữ) mà lượt trả lời **gần nhất** của học sinh trong `practice_attempts` là đúng. Từ chối nếu `check_score < 80` (ngưỡng vượt qua: **≥ 80% số câu kiểm tra nhanh đúng**; bài không có câu kiểm tra nhanh thì được hoàn thành ngay). Khi đạt: đánh dấu `completed`, cộng XP lần đầu, cập nhật streak, nhiệm vụ hằng ngày, huy hiệu và `assignment_submissions` (qua các hàm `private.*`). |
| `submit_practice_answer(p_question_id uuid, p_selected_answer jsonb, p_time_spent_sec integer)` | RPC | Từ chối câu chưa xuất bản hoặc đã lưu trữ. **Từ chối nếu câu hỏi thuộc một đề (`exam_questions`) mà người gọi đang có lượt thi `status = 'in_progress'`** — chặn việc lấy đáp án trong lúc thi. Ngoài thời gian thi, câu hỏi của đề thi (kể cả đề thi thử) **vẫn được dùng để luyện tập** (quyết định của chủ dự án, phục vụ mục đích ôn tập). Chấm câu hỏi dựa trên `question_keys`, ghi `practice_attempts`, cộng XP (có giới hạn chống spam/ngày), cập nhật nhiệm vụ & huy hiệu, trả về đáp án chuẩn + lời giải chi tiết. |
| `start_exam_attempt(p_exam_id uuid, p_chosen_track study_track)` | RPC | Chỉ với đề đã xuất bản và chưa lưu trữ. Tạo lượt thi `in_progress` mới với `attempt_number = (số lượt trước đó của học sinh với đề này) + 1` (khóa hàng để tránh trùng số khi mở 2 tab), hoặc trả lại lượt đang dở nếu còn thời gian. Khởi tạo danh sách câu theo `chosen_track`. |
| `save_exam_answer(p_attempt_id uuid, p_question_id uuid, p_selected_answer jsonb)` | RPC | **Cách duy nhất để lưu nháp đáp án thi.** Kiểm tra: lượt thi thuộc `auth.uid()`; `status = 'in_progress'`; `now() <= started_at + duration_minutes + 30 giây`; câu hỏi thuộc đề ở phần `part1_mcq`, `part2_common` hoặc `part2_<chosen_track>`; `p_selected_answer` đúng định dạng theo `question_type`. Chỉ ghi `selected_answer` và `updated_at` (UPSERT theo `(attempt_id, question_id)`); không bao giờ ghi `is_correct`, `score_awarded`. |
| `submit_exam_attempt(p_attempt_id uuid)` | RPC | Khóa lượt thi (`SELECT ... FOR UPDATE`) và kiểm tra `status = 'in_progress'` để chống nộp trùng. Kiểm tra chủ sở hữu và thời gian làm bài. Chỉ chấm các câu thuộc đề và thuộc nhánh `chosen_track`; **luôn tính lại** `is_correct`, `score_awarded` từ `question_keys`. Chấm Phần I (`0.25`/câu) và Phần II (`0.1/0.25/0.5/1.0`), cập nhật `score`. **XP đề thi (cơ bản + thưởng theo điểm) và huy hiệu dựa trên điểm số (`exam_score_9`) chỉ áp dụng cho lượt `attempt_number = 1`**; lượt làm lại vẫn được chấm, lưu điểm và tính tiến độ nhiệm vụ hằng ngày, nhưng `xp_earned = 0`. Huy hiệu `exams_submitted` đếm số **đề khác nhau** đã nộp. Cập nhật `assignment_submissions`. |
| `get_exam_attempt_review(p_attempt_id uuid)` | RPC | Chỉ cho phép chủ sở hữu (hoặc giáo viên của học sinh đó / admin) xem đáp án + lời giải chi tiết của lượt thi khi `status IN ('submitted', 'expired')`. |
| `get_leaderboard(p_scope text, p_period text, p_class_id uuid, p_limit integer)` | RPC | Trả về bảng xếp hạng (`all_school` hoặc `class`, `weekly` hoặc `all_time`) chỉ gồm `rank`, `display_name`, `avatar_url`, `class_name`, `level`, `xp`, `period_xp`. |
| `claim_daily_mission(p_user_mission_id uuid)` | RPC | Nhận thưởng XP cho nhiệm vụ hằng ngày đã hoàn thành (`is_completed = true AND is_claimed = false`). |
| `admin_set_user_role(p_target_user_id uuid, p_new_role user_role)` | RPC | Chỉ `admin` được gọi; cập nhật vai trò và bắt buộc ghi `audit_logs`. |

**Bổ sung 1.2.0 — trigger bảo vệ đề thi & RPC đọc dữ liệu:**

| Hàm / Trigger | Loại | Chức năng chính |
| :--- | :--- | :--- |
| `private.guard_exam_publish()` | Trigger (`BEFORE INSERT OR UPDATE ON exams`) | Nếu `current_user IN ('authenticated', 'anon')` và bản ghi chuyển sang `is_published = true` (`INSERT` với `true`, hoặc `UPDATE` từ `false` sang `true`) thì `RAISE EXCEPTION` — đề **chỉ** được xuất bản qua RPC `publish_exam`. Gỡ xuất bản (`true` → `false`) được phép cập nhật trực tiếp. |
| `private.guard_exam_questions()` | Trigger (`BEFORE INSERT OR UPDATE OR DELETE ON exam_questions`) | Từ chối thay đổi danh sách câu khi đề đang `is_published = true` (phải gỡ xuất bản trước) hoặc đề đã có bất kỳ lượt làm nào trong `exam_attempts` (để điểm và trang xem lại của các lượt cũ không bị sai lệch — muốn sửa thì tạo đề mới). Bỏ qua khi bản ghi `exams` cha không còn tồn tại (đang xóa cả đề chưa có lượt làm). |
| `mark_lesson_viewed(p_lesson_id uuid)` | RPC | Chỉ với bài học và chủ đề cha đều đã xuất bản. Nếu chưa có `lesson_progress` thì tạo với `status = 'in_progress'`; nếu đã có thì chỉ cập nhật `last_viewed_at = now()` (**không bao giờ** hạ `completed` xuống). Không cộng XP, không tính streak/nhiệm vụ. Frontend gọi 1 lần khi mở trang bài học. |
| `get_practice_questions(p_topic_id uuid DEFAULT NULL, p_track topic_track DEFAULT NULL, p_cognitive_level cognitive_level DEFAULT NULL, p_question_type question_type DEFAULT NULL, p_mode text DEFAULT 'random', p_limit integer DEFAULT 10)` | RPC | Trả danh sách câu luyện tập **không kèm đáp án**: `id`, `topic_id`, `question_type`, `cognitive_level`, `track`, `content_md`, `options`. Chỉ câu `is_published = true AND is_archived = false`; loại các câu thuộc đề người gọi đang thi dở. `p_mode`: `'random'` (ngẫu nhiên), `'unanswered'` (chưa từng làm), `'wrong_only'` (lượt trả lời gần nhất là sai — chế độ "Ôn lại câu làm sai"); giá trị khác → lỗi. `p_limit` bị kẹp trong khoảng 1–50. |
| `get_exam_attempt_questions(p_attempt_id uuid)` | RPC (trả `jsonb`) | Chỉ chủ sở hữu lượt thi, chỉ khi `status = 'in_progress'` (bài đã nộp dùng `get_exam_attempt_review`). Trả `{ attempt: { id, exam_id, exam_title, chosen_track, attempt_number, started_at, deadline_at, server_now }, questions: [ { question_id, section, order_index, points, question_type, content_md, options, selected_answer } ] }`. Chỉ gồm phần `part1_mcq`, `part2_common`, `part2_<chosen_track>`, sắp theo phần rồi `order_index`. **Không có** `correct_answer`, `explanation_md`, `is_correct`, `score_awarded`. `deadline_at = started_at + duration_minutes`; `server_now` để client bù lệch giờ máy khi đếm ngược. Câu hỏi hiển thị theo đề, không phụ thuộc `questions.is_published`. Dùng để khôi phục bài khi tải lại trang (F5). |
| `publish_exam(p_exam_id uuid)` | RPC (trả `jsonb`) | Chỉ `teacher`/`admin`. Kiểm tra đề theo các quy tắc ở mục 5.4. Có lỗi → trả `{ ok: false, errors: [ { code, message, section?, question_id? } ] }` và **không** xuất bản. Hợp lệ → đặt `is_published = true`, trả `{ ok: true }`. Là cách duy nhất để xuất bản đề. |
| `admin_search_users(p_query text DEFAULT NULL, p_role user_role DEFAULT NULL, p_limit integer DEFAULT 50, p_offset integer DEFAULT 0)` | RPC | Chỉ `admin`. Đọc `auth.users` kết hợp `profiles`; tìm không phân biệt hoa thường theo tên đăng nhập, họ tên, tên hiển thị. Trả `id`, `username`, `full_name`, `display_name`, `role`, `is_active`, `must_change_password`, `created_at`, `last_sign_in_at`, `class_names text[]`, `total_count`. `p_limit` kẹp 1–100. Không trả định danh nội bộ dạng email. |
| `get_my_topic_mastery()` | RPC | Cho học sinh đang đăng nhập. Mỗi chủ đề đã xuất bản thuộc `common` hoặc `profiles.track` 1 dòng: `topic_id`, `code`, `title`, `track`, `lessons_completed`, `lessons_total`, `practice_accuracy_biet`, `practice_accuracy_hieu`, `practice_accuracy_van_dung`, `mastery` (0–100 = trung bình `score_ratio` của tối đa 20 lượt luyện tập gần nhất trong chủ đề × 100; `NULL` nếu chưa luyện). Dùng cho biểu đồ thành thạo và nút "Luyện ngay chủ đề yếu nhất". |

### 5.3. RPC thống kê cho giáo viên

Quy tắc chung cho cả nhóm:
- Chỉ `is_admin()` hoặc giáo viên phụ trách lớp (`classes.teacher_id = auth.uid()`); trường hợp khác → lỗi.
- Chỉ tính học sinh **hiện là** thành viên lớp (`class_members`).
- Điểm đề thi luôn dùng **lượt làm đầu tiên** (`attempt_number = 1`, `status IN ('submitted', 'expired')`) để phản ánh năng lực thật.
- Mốc thời gian theo `Asia/Ho_Chi_Minh`; "tuần này" tính từ thứ Hai 00:00.
- Nhiệm vụ **quá hạn** = `due_at < now()` và học sinh chưa có `assignment_submissions` ở trạng thái `completed` hoặc `late`.
- Không trả `email`.

| Hàm | Trả về | Chức năng chính |
| :--- | :--- | :--- |
| `get_class_overview(p_class_id uuid)` | `jsonb` | Thẻ KPI: `student_count`, `active_this_week` (học sinh có `last_active_date` từ thứ Hai tuần này), `avg_exam_score`, `assignment_completion_rate` (số cặp học sinh × nhiệm vụ đã hoàn thành / tổng số cặp đã giao), `needs_attention_count`. |
| `get_class_student_progress(p_class_id uuid, p_for_export boolean DEFAULT false)` | bảng | Mỗi học sinh 1 dòng: `student_id`, `full_name`, `display_name`, `track`, `xp`, `level`, `streak_days`, `last_active_date`, `lessons_completed`, `practice_answered`, `practice_accuracy`, `exams_submitted`, `avg_exam_score`, `assignments_total`, `assignments_completed`, `assignments_overdue`, `username`, `must_change_password` (học sinh chưa đổi mật khẩu ban đầu), `is_active`, `needs_attention boolean`, `attention_reasons text[]` (`inactive_7d`: không hoạt động ≥ 7 ngày; `low_score`: điểm TB < 5.0; `overdue`: có nhiệm vụ quá hạn). Dùng cho bảng tiến độ, danh sách "Học sinh cần quan tâm" và xuất CSV; khi `p_for_export = true` ghi `audit_logs` (`action = 'report_exported'`, `entity_type = 'classes'`). |
| `get_class_topic_stats(p_class_id uuid)` | bảng | Mỗi chủ đề đã xuất bản 1 dòng: `topic_id`, `code`, `title`, `track`, `lesson_completion_rate` (số bài đã hoàn thành / (số bài × số học sinh)), `practice_attempts`, `practice_accuracy` (TB `score_ratio`), `exam_answers`, `exam_accuracy` (tổng `score_awarded` / tổng `points` trên lượt thi đầu). Sắp theo độ chính xác tăng dần → "Ma trận chủ đề yếu". |
| `get_class_exam_stats(p_class_id uuid, p_exam_id uuid DEFAULT NULL)` | `jsonb` | `p_exam_id IS NULL`: danh sách các đề lớp đã làm gồm `exam_id`, `title`, `submitted_count`, `avg_score`, `max_score`, `min_score`, `first_submitted_at` (biểu đồ điểm TB qua các đợt thi). Có `p_exam_id`: thêm `distribution` gồm 10 khoảng `[0,1)`, `[1,2)`, …, `[9,10]` (phổ điểm) và điểm TB tách riêng Phần I / Phần II. |

### 5.4. Quy tắc kiểm tra khi xuất bản đề thi (`publish_exam`)

| Mã lỗi | Điều kiện báo lỗi | Áp dụng |
| :--- | :--- | :--- |
| `EXAM_ARCHIVED` | Đề đã lưu trữ | Mọi loại đề |
| `EMPTY_EXAM` | Đề chưa có câu nào | Mọi loại đề |
| `MISSING_KEY` | Câu chưa có bản ghi `question_keys` | Mọi loại đề |
| `QUESTION_ARCHIVED` | Câu đã lưu trữ | Mọi loại đề |
| `SECTION_TYPE_MISMATCH` | `part1_mcq` chứa câu khác `mcq`; `part2_*` chứa câu khác `true_false_group` | Mọi loại đề |
| `SECTION_TRACK_MISMATCH` | `part1_mcq`, `part2_common` chứa câu `track` khác `common`; `part2_cs` chứa câu khác `cs`; `part2_ict` chứa câu khác `ict` | Mọi loại đề |
| `BRANCH_MISSING` | Có câu `part2_cs` nhưng không có `part2_ict` hoặc ngược lại (học sinh một nhánh sẽ thiếu điểm) | Mọi loại đề |
| `STRUCTURE_INVALID` | Không đúng cấu trúc chuẩn Bộ GD&ĐT: `part1_mcq` 24 câu × `0.25`; `part2_common` 2 câu × `1.00`; `part2_cs` 2 câu × `1.00`; `part2_ict` 2 câu × `1.00` | `official`, `sample`, `mock` |
| `TOTAL_SCORE_MISMATCH` | Với **mỗi nhánh** `t ∈ {cs, ict}`: tổng `points` của `part1_mcq` + `part2_common` + `part2_t` ≠ `total_score`. Đề không có phần riêng theo nhánh: tổng `points` toàn đề ≠ `total_score` | Mọi loại đề |

> Đã xác nhận với chủ dự án: **Phần I chỉ gồm nội dung chung** (không chia theo định hướng CS/ICT), nên `part1_mcq` chỉ chứa câu có `track = 'common'`.

---

## 6. Chính sách Row Level Security (RLS) cốt lõi

Mọi bảng đều chạy `ALTER TABLE <table_name> ENABLE ROW LEVEL SECURITY;`.

| Bảng | `SELECT` | `INSERT` / `UPDATE` / `DELETE` |
| :--- | :--- | :--- |
| `profiles` | Chủ sở hữu (`id = auth.uid()`), `admin`, hoặc `teacher` với học sinh lớp mình | `UPDATE` chỉ chủ sở hữu và **chỉ các cột** `full_name`, `display_name`, `avatar_url`, `track` (quyền theo cột, mục 6.1) + trigger `guard_profile_sensitive_columns` làm lớp thứ hai. Client không `INSERT`/`DELETE` |
| `classes` | Giáo viên tạo lớp, `admin`, hoặc học sinh là thành viên `class_members` | `teacher` (chỉ lớp mình tạo) & `admin` |
| `class_members` | Học sinh thấy dòng của mình; `teacher` thấy lớp mình; `admin` thấy tất cả | Thêm khi cấp tài khoản (Edge Function `provision-accounts`) hoặc trực tiếp bởi `admin` (chuyển lớp); giáo viên **không** tự thêm học sinh có sẵn vào lớp mình. Xóa bởi `teacher` của lớp hoặc `admin` |
| `topics`, `lessons`, `questions`, `exams`, `exam_questions` | Đã đăng nhập xem bản `is_published = true` (với `questions`, `exams` thêm điều kiện `is_archived = false`); `teacher`/`admin` xem tất cả | Chỉ `teacher` & `admin`. Câu hỏi/đề thi đã có lượt làm **không xóa cứng được** (FK `RESTRICT`) → lưu trữ bằng `is_archived = true`. Mọi thao tác xóa được trigger `log_content_deletion` ghi vào `audit_logs`. `exams.is_published = true` **chỉ** đặt được qua RPC `publish_exam` (trigger `guard_exam_publish`); `exam_questions` bị khóa khi đề đang xuất bản hoặc đã có lượt làm (trigger `guard_exam_questions`) |
| `question_keys` | **CHỈ `teacher` & `admin`** (học sinh bị từ chối trực tiếp 100%) | Chỉ `teacher` & `admin` |
| `lesson_progress`, `practice_attempts`, `exam_attempts`, `exam_attempt_answers` | Chủ sở hữu (với `exam_attempt_answers`: chủ sở hữu lượt thi), `teacher` của học sinh đó, `admin` | **Chỉ qua RPC** — client không có quyền `INSERT`/`UPDATE`/`DELETE` (mục 6.1). Đáp án nháp lưu qua `save_exam_answer`; chấm điểm qua `submit_exam_attempt` |
| `xp_logs`, `user_daily_missions`, `user_badges` | Chủ sở hữu, `teacher` của học sinh đó, `admin` | Không cho client ghi trực tiếp (chỉ RPC `SECURITY DEFINER`) |
| `levels`, `daily_mission_templates`, `badges` | Mọi người dùng đã đăng nhập | Chỉ `admin` |
| `assignments` | Học sinh thuộc `class_id` (`is_published = true`), `teacher` của lớp, `admin` | `teacher` của lớp & `admin` |
| `assignment_submissions` | Học sinh (`student_id = auth.uid()`), `teacher` của lớp, `admin` | Cập nhật tự động qua RPC khi hoàn thành bài/đề; `teacher` có thể điều chỉnh |
| `audit_logs` | Chỉ `admin` | Chỉ RPC/trigger `SECURITY DEFINER` ghi (không cho `UPDATE`/`DELETE`) |

Mọi policy khai báo `TO authenticated`; vai trò `anon` không có policy nào trên các bảng `public`.

### 6.1. Quyền ở mức `GRANT` (lớp bổ sung cho RLS)

RLS chỉ lọc **dòng**, không giới hạn **cột** được ghi. Vì vậy các bảng sau phải thu hồi quyền ghi ở mức `GRANT`, đặt trong cùng migration với policy:

```sql
-- profiles: client chỉ được sửa thông tin cá nhân (gồm tên lớp tự khai báo)
REVOKE INSERT, UPDATE, DELETE ON public.profiles FROM anon, authenticated;
GRANT  UPDATE (full_name, display_name, class_name, avatar_url, track) ON public.profiles TO authenticated;

-- Bảng chỉ được ghi bởi RPC / trigger SECURITY DEFINER
REVOKE INSERT, UPDATE, DELETE ON
  public.lesson_progress, public.practice_attempts,
  public.exam_attempts, public.exam_attempt_answers,
  public.xp_logs, public.user_daily_missions, public.user_badges,
  public.audit_logs
FROM anon, authenticated;

-- Đáp án: học sinh không có policy SELECT; teacher/admin truy cập qua policy
-- (không cần GRANT riêng, nhưng tuyệt đối không tạo policy cho student)
```

---

## 7. Thiết kế Supabase Storage

| Bucket | Công khai (Public) | Dung lượng tối đa | MIME hợp lệ | Quyền tải lên & xóa |
| :--- | :---: | :---: | :--- | :--- |
| `avatars` | Có (đọc ảnh đại diện) | 2 MB | `image/jpeg`, `image/png`, `image/webp` | Người dùng chỉ được ghi/xóa trong thư mục `avatars/{auth.uid()}/*` |
| `lesson-media` | Có (hiển thị ảnh trong bài học & đề thi) | 5 MB | `image/jpeg`, `image/png`, `image/webp` | Chỉ `teacher` và `admin` được tải lên/sửa/xóa |

---

## 8. Dữ liệu khởi tạo chuẩn (`supabase/seed.sql`)

Để hệ thống hoạt động ngay sau khi khởi tạo database, file `seed.sql` sẽ nạp sẵn:
1. **15–20 mốc `levels`:** Từ Level 1 (`0 XP` – *Khởi động Bit*) đến Level 20 (`25.000 XP` – *Thủ khoa Trần Phú*).
2. **8–10 huy hiệu (`badges`) mẫu:** *Bước chân đầu tiên* (1 bài học), *Ngọn lửa 7 ngày* (streak 7), *Bền bỉ 30 ngày* (streak 30), *Chiến binh Luyện tập* (100 câu đúng), *Chinh phục 9+* (đạt >= 9.0 đề thi), *Bậc thầy HTML/CSS*...
3. **4 mẫu `daily_mission_templates`:**
   - `READ_1_LESSON`: Hoàn thành 1 bài lý thuyết (`+30 XP`)
   - `SOLVE_10_PRACTICE`: Trả lời đúng 10 câu luyện tập (`+40 XP`)
   - `FINISH_1_EXAM`: Hoàn thành 1 đề thi thử hoặc kiểm tra (`+50 XP`)
   - `EARN_100_XP`: Tích lũy 100 XP trong ngày (`+30 XP`)
4. **Danh mục chủ đề chuẩn Tin học 12 GDPT 2018 (`topics`):**
   - `A` (`common`): Trí tuệ nhân tạo và xã hội tri thức
   - `B` (`common`): Mạng máy tính và Internet
   - `D` (`common`): Giữ gìn tính nhân văn trong thế giới ảo
   - `F` (`common`): Giải quyết vấn đề với sự trợ giúp của máy tính (HTML & CSS)
   - `G` (`common`): Hướng nghiệp với Tin học
   - `CS-1` (`cs`): Mạng máy tính nâng cao & Khoa học dữ liệu / Mô phỏng
   - `ICT-1` (`ict`): Thực hành kết nối thiết bị số & Tạo trang web nâng cao
5. **Dữ liệu mẫu thử nghiệm:** 2 bài học mẫu kèm câu kiểm tra nhanh, 10 câu hỏi mẫu (gồm cả `mcq` và `true_false_group`) và 1 đề thi minh họa rút gọn để kiểm thử toàn bộ luồng.
6. **Không** seed tài khoản người dùng trong `seed.sql` cho môi trường production; admin đầu tiên tạo theo mục 9.5.

---

## 9. Tài khoản do giáo viên cấp: Supabase Auth & Edge Functions

### 9.1. Nguyên tắc
- **Không có tự đăng ký.** Supabase Auth cấu hình `enable_signup = false`; mọi tài khoản (học sinh, giáo viên) do giáo viên hoặc admin cấp qua Edge Function.
- **Đăng nhập bằng tên đăng nhập + mật khẩu.** Không thu thập, không tạo, không gửi thư tới email của học sinh hay giáo viên.
- **Mật khẩu ban đầu dùng chung** cho cả danh sách được cấp trong một lần (giáo viên nhập trên form), **bắt buộc đổi ở lần đăng nhập đầu**.
- **Quên mật khẩu:** không khôi phục qua email; giáo viên (hoặc admin) đặt lại mật khẩu tạm thời.

### 9.2. Định danh đăng nhập nội bộ
- Supabase Auth bắt buộc mỗi tài khoản mật khẩu có một định danh dạng email. Hệ thống **tự ghép** `<username>@<LOGIN_ID_DOMAIN>` làm định danh nội bộ: **không phải hộp thư thật**, không gửi thư, không hiển thị ở bất kỳ màn hình nào, giáo viên và học sinh không cần biết đến.
- `LOGIN_ID_DOMAIN` là hằng số cấu hình dùng chung giữa frontend (`VITE_LOGIN_ID_DOMAIN`) và Edge Functions (secret `LOGIN_ID_DOMAIN`), ví dụ `tk.tranphu.local`. **Phải thử nghiệm Supabase Auth chấp nhận tên miền này ngay đầu Phase 2**; không đổi sau khi đã cấp tài khoản.
- Trang đăng nhập: người dùng gõ tên đăng nhập → frontend chuẩn hóa (trim, chữ thường), ghép tên miền rồi gọi `signInWithPassword`.
- Tài khoản tạo bằng Admin API với `email_confirm: true` → không có bước xác nhận email; không cần cấu hình SMTP.
- Mật khẩu tối thiểu 8 ký tự (cấu hình Auth + Zod).

### 9.3. Edge Functions (`supabase/functions/<tên>/index.ts`)
Đây là **ngoại lệ duy nhất** cho nguyên tắc "không backend riêng": các thao tác này bắt buộc dùng Supabase Auth Admin API (cần `service_role`). Quy tắc chung:
- `verify_jwt = true`; hàm xác định người gọi từ JWT, đọc `profiles` bằng service client để kiểm tra vai trò và `is_active`.
- `SUPABASE_SERVICE_ROLE_KEY` chỉ đọc từ biến môi trường của Edge Function (Supabase tự cung cấp) — **không bao giờ** xuất hiện ở frontend, `VITE_*` hay Git.
- CORS chỉ cho phép domain ứng dụng (và `localhost` khi phát triển).
- Validate đầu vào bằng Zod; **không** ghi mật khẩu vào log, `audit_logs` hay phản hồi.
- Mọi thao tác thành công ghi `audit_logs`.

| Function | Người được gọi | Chức năng |
| :--- | :--- | :--- |
| `provision-accounts` | `teacher` (chỉ lớp mình phụ trách, chưa lưu trữ), `admin` | Input: `{ role: 'student' \| 'teacher', class_id?, initial_password, rows: [{ username, full_name, track? }] }`. `teacher` chỉ được tạo `role = 'student'` vào lớp của mình; chỉ `admin` tạo được tài khoản `teacher` (không cần `class_id`) và tạo học sinh cho mọi lớp. Tối đa **200 dòng/lần**. Với từng dòng: chuẩn hóa `username`, kiểm tra định dạng, trùng trong tệp và trùng với `profiles`; gọi `auth.admin.createUser({ email: <username>@<LOGIN_ID_DOMAIN>, password: initial_password, email_confirm: true, app_metadata: { role, username, full_name, track } })` (trigger `handle_new_user` tạo `profiles` với `must_change_password = true`); với học sinh thêm `class_members`. Lỗi một dòng **không** dừng cả lô. Trả `{ created, duplicate, invalid, failed, results: [{ row, username, status: 'created' \| 'duplicate' \| 'invalid' \| 'error', message }] }`. Audit `accounts_provisioned` (lớp, số lượng, danh sách `username` — không có mật khẩu). |
| `manage-account` | `teacher` (chỉ học sinh thuộc lớp mình), `admin` | `action`: `reset_password` (đặt mật khẩu tạm mới do giáo viên nhập, bật `must_change_password = true`), `lock` (cấm đăng nhập trong Auth bằng `ban_duration` + `profiles.is_active = false`), `unlock`. Giáo viên không thao tác được tài khoản `teacher`/`admin`. Audit `password_reset`, `account_locked`, `account_unlocked`. |
| `change-password` | Chính người dùng | Input `{ current_password, new_password }`. Xác minh mật khẩu hiện tại; mật khẩu mới ≥ 8 ký tự và **khác** mật khẩu hiện tại; cập nhật qua Admin API và đặt `profiles.must_change_password = false`. Dùng cho cả lần đổi bắt buộc đầu tiên và đổi mật khẩu thông thường. Đây là **cách duy nhất** tắt `must_change_password`. |

### 9.4. Tệp mẫu cấp tài khoản
- Tệp mẫu tải về tại trang cấp tài khoản: `public/templates/mau-cap-tai-khoan.xlsx` và `public/templates/mau-cap-tai-khoan.csv` (UTF-8 BOM), kèm 1 dòng ví dụ.
- Cột: `ten_dang_nhap` (bắt buộc, `^[a-z0-9._]{3,32}$` sau khi chuyển chữ thường), `ho_ten` (bắt buộc), `dinh_huong` (`CS` hoặc `ICT`, bắt buộc với học sinh). **Không có cột email, không có cột mật khẩu** (mật khẩu ban đầu nhập một lần trên form).
- Frontend đọc tệp (`papaparse` cho CSV, `read-excel-file` cho XLSX), validate bằng Zod, hiển thị **bảng xem trước + lỗi từng dòng** trước khi gửi tới `provision-accounts`; sau khi gửi hiển thị kết quả từng dòng và cho tải về danh sách kết quả (không chứa mật khẩu).

### 9.5. Tạo admin đầu tiên (bootstrap)
Thực hiện một lần, thủ công, bởi người quản trị hệ thống:
1. Supabase Dashboard → Authentication → *Add user*: định danh `admin@<LOGIN_ID_DOMAIN>`, mật khẩu mạnh, đánh dấu đã xác nhận; đặt `app_metadata = { "role": "admin", "username": "admin", "full_name": "..." }`.
2. SQL Editor: `UPDATE profiles SET must_change_password = false WHERE username = 'admin';` (chạy bằng vai trò `postgres` nên trigger bảo vệ cho phép).
3. Sau đó admin dùng `/admin/users` để cấp tài khoản giáo viên.

### 9.6. Rủi ro của mật khẩu ban đầu dùng chung & biện pháp
- Trước khi học sinh đổi mật khẩu, bạn cùng lớp biết mật khẩu chung có thể đăng nhập thay. Biện pháp:
  - `private.assert_can_use()` chặn mọi RPC khi `must_change_password = true`; frontend chuyển thẳng tới `/change-password`.
  - Khuyến nghị giáo viên phát tài khoản và cho học sinh đăng nhập, đổi mật khẩu **ngay trong tiết học**.
  - Bảng tiến độ lớp hiển thị học sinh **chưa đổi mật khẩu** (`must_change_password`) để giáo viên nhắc hoặc đặt lại.
- Mỗi lần cấp nên dùng mật khẩu ban đầu khác nhau giữa các lớp/đợt.
