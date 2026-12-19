# PROJECT SPECIFICATION
## TRƯỜNG THPT TRẦN PHÚ - CHINH PHỤC KỲ THI TỐT NGHIỆP THPT MÔN TIN HỌC

> **Phiên bản:** 1.6.0 (chủ đề phân loại theo lớp 10/11/12; thư viện lý thuyết chuyên sâu: 11 chủ đề, bài trọng tâm, tài liệu đính kèm, thời gian học, ghi chú cá nhân; học sinh chung + tài khoản giáo viên dùng chung; xem ghi chú thay đổi ở đầu `DATABASE_SCHEMA.md`)  
> **Trạng thái:** Chờ xác nhận kiến trúc trước khi triển khai mã nguồn  
> **Tài liệu liên quan:** `DATABASE_SCHEMA.md`, `IMPLEMENTATION_PLAN.md`, `AGENTS.md`, `CLAUDE.md`

---

## 1. Tổng quan & Mục tiêu dự án

### 1.1. Tầm nhìn sản phẩm
Xây dựng nền tảng học tập trực tuyến (EdTech) dành riêng cho giáo viên và học sinh lớp 12 **Trường THPT Trần Phú** nhằm hỗ trợ ôn luyện **Kỳ thi Tốt nghiệp THPT môn Tin học** theo **Chương trình Giáo dục Phổ thông 2018 (GDPT 2018)**.

### 1.2. Mục tiêu cốt lõi
- **Đối với học sinh lớp 12:**
  - Tự học lý thuyết Tin học lớp 12 có hệ thống theo chủ đề (Phần chung và 2 định hướng: Khoa học máy tính `CS`, Tin học ứng dụng `ICT`).
  - Củng cố kiến thức qua câu hỏi kiểm tra nhanh cuối bài học và luyện tập phân hóa theo chủ đề + mức độ nhận thức (`Biết`, `Hiểu`, `Vận dụng`).
  - Rèn kỹ năng làm bài thi thực tế với đề thi tốt nghiệp THPT các năm, đề minh họa và đề thi thử theo đúng cấu trúc đề từ năm 2025 của Bộ GD&ĐT (50 phút, Phần I trắc nghiệm nhiều lựa chọn, Phần II trắc nghiệm Đúng/Sai 4 ý có phân nhánh tự chọn CS/ICT).
  - Duy trì động lực học tập hằng ngày thông qua cơ chế Gamification (XP, chuỗi ngày học, nhiệm vụ hằng ngày, cấp độ, huy hiệu, bảng xếp hạng).
- **Đối với giáo viên bộ môn Tin học:**
  - Quản trị tập trung kho chủ đề, bài học (Markdown + mã nguồn + hình ảnh), ngân hàng câu hỏi và đề thi.
  - Cấp tài khoản, theo dõi **toàn bộ học sinh** (học sinh là học sinh chung của tổ, lọc theo nhãn lớp 12A1, 12A2... khi cần), giao nhiệm vụ học tập có thời hạn.
  - Theo dõi tiến độ học tập, điểm mạnh/điểm yếu theo từng chủ đề của học sinh và xuất báo cáo phục vụ ôn tập.

### 1.3. Nguyên tắc kiến trúc
1. **Đơn giản & Ổn định:** Không dựng backend Node.js trung gian khi chưa cần thiết; tận dụng tối đa sức mạnh của **Supabase PostgreSQL + RLS + RPC (`SECURITY DEFINER`) + Auth + Storage**. Ngoại lệ duy nhất: **3 Supabase Edge Functions** (`provision-accounts`, `manage-account`, `change-password`) cho các thao tác quản lý tài khoản bắt buộc dùng Auth Admin API (`DATABASE_SCHEMA.md` mục 9).
2. **Bảo mật từ gốc (Security by Design):** Tách biệt đáp án câu hỏi khỏi dữ liệu hiển thị cho học sinh; mọi thao tác chấm điểm, cộng XP, nâng cấp độ, mở huy hiệu chạy trong hàm PostgreSQL phía máy chủ.
3. **Chuẩn hóa nghiệp vụ GDPT 2018:** Hỗ trợ đầy đủ cả 2 định hướng (`CS` và `ICT`), 3 mức độ nhận thức (`biet`, `hieu`, `van_dung`) và thang chấm điểm chuẩn Bộ GD&ĐT cho câu hỏi Đúng/Sai.
4. **Dễ bảo trì & Mở rộng:** Kiến trúc Frontend chia theo miền tính năng (`features/`), TypeScript `strict`, sinh kiểu tự động từ Supabase schema.

---

## 2. Phân tích yêu cầu chức năng

### 2.1. Nhóm đối tượng người dùng
| Vai trò (`user_role`) | Mô tả | Phạm vi truy cập |
| :--- | :--- | :--- |
| **`student`** (Học sinh) | Học sinh lớp 12 trường THPT Trần Phú | Tự học lý thuyết, luyện tập, làm đề thi, xem XP/huy hiệu/bảng xếp hạng, làm nhiệm vụ giáo viên giao, xem lịch sử cá nhân. |
| **`teacher`** (Giáo viên) | Giáo viên bộ môn Tin học — **các thầy cô dùng chung 1 tài khoản** | Cấp/đặt lại mật khẩu/khóa tài khoản **mọi** học sinh, giao nhiệm vụ, theo dõi dashboard tiến độ của toàn bộ học sinh (lọc theo lớp), quản trị nội dung (chủ đề, bài học, câu hỏi, đề thi). |
| **`admin`** (Quản trị viên) | Tổ trưởng chuyên môn / Quản trị hệ thống — 1 tài khoản riêng | Toàn quyền của `teacher` + cấp và đặt lại mật khẩu tài khoản giáo viên dùng chung, đổi vai trò, xem nhật ký kiểm tra (`audit_logs`). |

### 2.2. Chi tiết 8 chức năng chính

#### F1. Đăng nhập, cấp tài khoản và phân quyền
- **Không có tự đăng ký.** Học sinh chỉ vào học được khi được giáo viên cấp tài khoản. Các giáo viên **dùng chung 1 tài khoản `teacher`** do admin cấp (`DATABASE_SCHEMA.md` mục 9.7); vẫn giữ 1 tài khoản `admin` riêng để đặt lại mật khẩu tài khoản chung khi cần.
- **Học sinh là học sinh chung của mọi giáo viên:** không phân quyền theo lớp. "Lớp" (`profiles.class_name`, vd `12A1`) chỉ là nhãn để lọc báo cáo, giao nhiệm vụ và xếp hạng cùng lớp.
- Đăng nhập bằng **Tên đăng nhập + Mật khẩu** qua **Supabase Auth**. Không dùng và không thu thập email của học sinh/giáo viên (hệ thống tự dùng một định danh nội bộ ẩn — `DATABASE_SCHEMA.md` mục 9.2).
- **Cấp tài khoản hàng loạt từ tệp:** giáo viên tải **tệp mẫu** (`.xlsx` / `.csv`) về, điền `ten_dang_nhap`, `ho_ten`, `lop` (tùy chọn), `dinh_huong` (CS/ICT), tải lên và nhập **một mật khẩu ban đầu dùng chung** cho cả danh sách. Hệ thống hiển thị xem trước + lỗi từng dòng, tạo tài khoản và báo kết quả từng dòng (đã tạo / trùng tên đăng nhập / dữ liệu sai).
- **Bắt buộc đổi mật khẩu ở lần đăng nhập đầu** (vì mật khẩu ban đầu dùng chung): cho tới khi đổi, mọi trang và mọi RPC đều bị chặn.
- **Quên mật khẩu:** học sinh liên hệ giáo viên; giáo viên đặt lại mật khẩu tạm thời cho học sinh (học sinh lại phải đổi ở lần đăng nhập kế tiếp). Giáo viên/admin có thể khóa và mở khóa tài khoản.
- Vai trò do máy chủ gán khi cấp tài khoản (tuyệt đối không nhận `role` từ client). Định hướng dự thi và lớp lấy từ tệp; học sinh có thể tự sửa trong `/profile`.
- Quản trị viên (`admin`) tìm kiếm tài khoản theo tên đăng nhập/họ tên (RPC `admin_search_users`) và đổi vai trò qua RPC `admin_set_user_role`.
- Bảo vệ tuyến đường (Route Guard) ở Frontend kết hợp Row Level Security (RLS) ở Database.

#### F2. Thư viện lý thuyết Tin học lớp 12 theo chủ đề
- Danh mục 11 chủ đề chuẩn GDPT 2018, **phân theo lớp** (`topics.grade_level`) rồi theo định hướng, để học sinh học theo đúng mạch kiến thức:
  - **Lớp 12 (trọng tâm):** Phần chung `12-A` (Trí tuệ nhân tạo), `12-B` (Mạng máy tính & Internet), `12-D` (Đạo đức, pháp luật & văn hóa trong môi trường số), `12-F` (HTML & CSS), `12-G` (Hướng nghiệp); ICT `12-F-ICT` (Thực hành tạo trang web bằng phần mềm); CS `12-F-CS` (Học máy, Khoa học dữ liệu & Mô phỏng).
  - **Lớp 11 (kiến thức nền):** Phần chung `11-F` (CSDL quan hệ & SQL); ICT `11-F-ICT` (Thực hành tạo và khai thác CSDL); CS `11-F-CS` (Kĩ thuật lập trình, CTDL & Thuật toán).
  - **Lớp 10 (kiến thức nền):** Phần chung `10-F` (Lập trình cơ bản với Python).
  - Danh mục chi tiết: `DATABASE_SCHEMA.md` mục 8 (migration `0009` + `0010`).
- Thư viện **nhóm chủ đề theo Lớp 12 → 11 → 10**; bộ lọc theo lớp (Tất cả / Lớp 12 / 11 / 10) kết hợp bộ lọc định hướng (Lộ trình của em / Phần chung / ICT / CS / Tất cả). Tìm kiếm theo từ khóa, hiển thị thanh tiến độ hoàn thành từng chủ đề (`số bài đã học / tổng số bài`), nhãn **Trọng tâm** cho bài `is_key_lesson = true` và tổng thời gian đã học mỗi bài.

#### F3. Chi tiết bài học & Câu hỏi kiểm tra nhanh
- Nội dung bài học trình bày bằng **Markdown** hỗ trợ:
  - Bảng biểu (GFM), callout ghi nhớ kiến thức trọng tâm.
  - Tô màu cú pháp mã nguồn (`HTML`, `CSS`, `Python`, `SQL`).
  - Hình ảnh minh họa lưu trên **Supabase Storage** (`lesson-media`).
- **Tài liệu đính kèm** (PDF/DOCX/ảnh, tối đa 15MB/tệp) do giáo viên tải lên `lesson-media`, lưu danh sách trong `lessons.attachments`; học sinh tải về từ trang bài học.
- **Đếm thời gian học:** khi tab bài học đang hiển thị, frontend định kỳ gọi RPC `record_lesson_study_time` (máy chủ giới hạn tối đa 300 giây mỗi lần) để cộng vào `lesson_progress.study_seconds`; không cộng XP.
- **Ghi chú cá nhân** (`lesson_notes`): mỗi học sinh 1 ghi chú/bài (tối đa 10.000 ký tự), **chỉ chính học sinh** đọc/sửa được — giáo viên và admin cũng không xem.
- Khối **Ví dụ minh họa** và **Bài tập kiểm tra nhanh cuối bài** (`is_lesson_check = true`).
- Khi mở trang bài học, hệ thống gọi RPC `mark_lesson_viewed` để ghi nhận trạng thái *Đang học* và thời điểm xem gần nhất (không cộng XP).
- Khi học sinh hoàn thành đọc bài và vượt qua câu hỏi kiểm tra nhanh, hệ thống gọi RPC `complete_lesson` đánh dấu `lesson_progress.status = 'completed'`, cộng XP và cập nhật nhiệm vụ hằng ngày. Kết quả kiểm tra nhanh do **máy chủ tự tính** từ các lượt trả lời trong `practice_attempts`, không nhận điểm do trình duyệt gửi lên. **Ngưỡng vượt qua: ≥ 80% số câu kiểm tra nhanh trả lời đúng** (tính theo lần trả lời gần nhất của mỗi câu); học sinh chưa đạt có thể làm lại các câu kiểm tra nhanh.

#### F4. Luyện tập theo chủ đề và mức độ nhận thức
- Bộ lọc linh hoạt: Chủ đề, Định hướng (`common`/`cs`/`ict`), Mức độ nhận thức (`biet`, `hieu`, `van_dung`), Loại câu hỏi (`mcq`, `true_false_group`), hoặc chế độ "Ôn lại câu làm sai" / "Câu chưa làm". Bộ câu hỏi được tải qua RPC `get_practice_questions` (ngẫu nhiên, tối đa 50 câu/phiên, không kèm đáp án).
- Hỗ trợ 2 định dạng câu hỏi chuẩn kỳ thi tốt nghiệp THPT từ 2025:
  1. **Trắc nghiệm nhiều lựa chọn (`mcq`):** 4 phương án A, B, C, D — chọn 1 đáp án đúng.
  2. **Trắc nghiệm Đúng/Sai (`true_false_group`):** 1 ngữ cảnh/đoạn mã kèm 4 phát biểu a, b, c, d — học sinh chọn Đúng hoặc Sai cho từng ý.
- **Chế độ phản hồi tức thì:** Ngay sau khi nộp từng câu (qua RPC `submit_practice_answer`), hệ thống trả về đúng/sai, đáp án chuẩn, lời giải chi tiết và XP đạt được.
- Theo dõi độ thành thạo (`mastery`) theo từng chủ đề và mức độ nhận thức qua RPC `get_my_topic_mastery` (độ thành thạo = tỷ lệ điểm trung bình của tối đa 20 lượt luyện tập gần nhất trong chủ đề).

#### F5. Đề thi tốt nghiệp THPT các năm & Đề thi thử
- Phân loại đề:
  - `official`: Đề thi tốt nghiệp THPT chính thức các năm (2025, 2026...).
  - `sample`: Đề tham khảo / minh họa của Bộ GD&ĐT.
  - `mock`: Đề thi thử Trường THPT Trần Phú và các Sở GD&ĐT.
  - `topic_test`: Đề kiểm tra tổng hợp theo chủ đề.
- **Trải nghiệm phòng thi chuẩn:**
  - Chọn định hướng Phần II (`CS` hoặc `ICT`) trước khi bắt đầu làm bài.
  - Đồng hồ đếm ngược mặc định **50 phút** (lấy từ `exams.duration_minutes`), tự động nộp bài khi hết giờ. Đề thi, đáp án nháp, hạn nộp (`deadline_at`) và giờ máy chủ (`server_now`) được tải qua RPC `get_exam_attempt_questions`, giúp tải lại trang không mất bài và đồng hồ không phụ thuộc giờ máy tính học sinh.
  - Bảng điều hướng câu hỏi (đã làm / chưa làm / đánh dấu xem lại).
  - **Tự động lưu nháp (`autosave`)** mỗi khi học sinh chọn đáp án vào `exam_attempt_answers` để tránh mất bài khi rớt mạng hoặc tải lại trang. Việc lưu nháp **chỉ đi qua RPC `save_exam_answer`** (máy chủ kiểm tra chủ sở hữu, hạn giờ và câu hỏi có thuộc đề/nhánh đã chọn); học sinh không ghi trực tiếp vào bảng.
- **Chấm điểm chuẩn Bộ GD&ĐT (tính tại máy chủ PostgreSQL):**
  - **Phần I (24 câu MCQ):** 0.25 điểm/câu (tối đa 6.0 điểm).
  - **Phần II (4 câu Đúng/Sai: 2 câu chung + 2 câu theo định hướng đã chọn):** tối đa 1.0 điểm/câu (tối đa 4.0 điểm):
    - Đúng 1/4 ý: **0.10 điểm**
    - Đúng 2/4 ý: **0.25 điểm**
    - Đúng 3/4 ý: **0.50 điểm**
    - Đúng 4/4 ý: **1.00 điểm**
- Sau khi nộp bài: xem điểm tổng, phân tích điểm theo Phần I / Phần II, phân tích theo chủ đề, xem lại toàn bộ đáp án đúng & lời giải chi tiết. Cho phép làm lại nhiều lần và lưu lịch sử so sánh tiến bộ. Mỗi lượt có số thứ tự (`attempt_number`); **XP đề thi và huy hiệu dựa trên điểm số chỉ tính cho lượt làm đầu tiên** (vì sau lượt đầu học sinh đã xem được đáp án), lượt làm lại vẫn được chấm và lưu điểm để theo dõi tiến bộ.

#### F6. Gamification: XP, Nhiệm vụ hằng ngày, Cấp độ, Huy hiệu & Bảng xếp hạng
- **XP (Điểm kinh nghiệm):**
  - Hoàn thành bài học lần đầu: `+30 XP` (theo `lessons.xp_reward`).
  - Trả lời đúng câu luyện tập: `+5 XP` (`biet`), `+8 XP` (`hieu`), `+12 XP` (`van_dung`) — có giới hạn chống spam lặp lại cùng 1 câu trong ngày.
  - Hoàn thành đề thi **(chỉ lượt làm đầu tiên của mỗi đề)**: `+40 XP` cơ bản + thưởng theo điểm số (ví dụ `+20 XP` nếu đạt >= 8.0, `+40 XP` nếu đạt >= 9.0). Lượt làm lại không cộng XP.
  - Hoàn thành nhiệm vụ hằng ngày: `+25 XP` đến `+50 XP`.
- **Chuỗi ngày học (`streak_days`):** Tính theo múi giờ Việt Nam (`Asia/Ho_Chi_Minh`); tự động tăng khi học sinh hoàn thành ít nhất 1 hoạt động học tập mỗi ngày.
- **Nhiệm vụ hằng ngày (`user_daily_missions`):** Mỗi ngày cấp 3 nhiệm vụ (ví dụ: hoàn thành 1 bài học, trả lời đúng 10 câu luyện tập, hoàn thành 1 đề thi/bài kiểm tra).
- **Cấp độ (`levels`):** 15–20 cấp độ quy đổi từ tổng XP với danh hiệu chủ đề Tin học (từ *Khởi động Bit* đến *Thủ khoa Trần Phú*).
- **Huy hiệu (`badges`):** Mở khóa tự động khi đạt mốc (Chuỗi 7 ngày, Chuỗi 30 ngày, Hoàn thành toàn bộ Chủ đề F, Đạt >= 9.0 đề thi thử, Chinh phục 100 câu Vận dụng...).
- **Bảng xếp hạng (`leaderboard`):**
  - Xếp hạng theo **Tuần này** (tổng `xp_logs` từ thứ Hai 00:00 giờ VN) và **Toàn thời gian** (tổng `profiles.xp`).
  - Bộ lọc: **Trong lớp của em** (cùng `class_name`) hoặc **Toàn trường**.

#### F7. Dashboard giáo viên theo dõi tiến trình học tập
- **Cấp tài khoản học sinh hàng loạt từ tệp**, xem danh sách **toàn bộ học sinh** (lọc theo lớp, tìm theo tên; kèm trạng thái *chưa đổi mật khẩu*), đặt lại mật khẩu, khóa/mở khóa tài khoản học sinh.
- Giao nhiệm vụ (`assignments`) cho **một lớp** (`target_class_name`) hoặc **toàn bộ học sinh**: gắn với 1 bài học cụ thể, 1 chủ đề luyện tập (kèm số câu mục tiêu), hoặc 1 đề thi thử + hạn nộp (`due_at`).
- Biểu đồ & Chỉ số theo dõi (toàn bộ học sinh hoặc lọc theo lớp):
  - Tỷ lệ hoàn thành lý thuyết theo từng chủ đề.
  - Phổ điểm đề thi thử & điểm trung bình qua các đợt thi.
  - Ma trận chủ đề yếu (chủ đề có tỷ lệ trả lời sai cao nhất) để giáo viên điều chỉnh bài giảng.
  - Cảnh báo học sinh cần hỗ trợ (không hoạt động >= 7 ngày, chưa nộp nhiệm vụ quá hạn, điểm thi < 5.0).
- Xuất báo cáo tiến độ học sinh (toàn bộ hoặc theo lớp) ra file **CSV** (UTF-8 BOM để mở chuẩn tiếng Việt trong Excel); mỗi lần xuất được ghi vào `audit_logs`.
- Toàn bộ số liệu dashboard lấy qua các RPC thống kê (`get_students_overview`, `get_students_progress`, `get_students_topic_stats`, `get_students_exam_stats`, đều có tham số lọc lớp tùy chọn — `DATABASE_SCHEMA.md` mục 5.3). Điểm đề thi trong thống kê dùng **lượt làm đầu tiên** của học sinh để phản ánh đúng năng lực.

#### F8. Quản lý nội dung (Teacher CMS)
- Quản lý **Chủ đề** (`topics`): thêm/sửa/xóa, chọn **lớp** (10/11/12) và nhóm định hướng, sắp xếp thứ tự, bật/tắt xuất bản (`is_published`).
- Quản lý **Bài học** (`lessons`): trình soạn thảo Markdown 2 cột (nhập liệu + xem trước trực tiếp), tải hình ảnh lên Supabase Storage, gắn câu hỏi kiểm tra nhanh.
- Quản lý **Ngân hàng câu hỏi** (`questions` + `question_keys`): form riêng cho `mcq` và `true_false_group`, gắn chủ đề, mức độ nhận thức, lời giải chi tiết; hỗ trợ **nhập hàng loạt từ file JSON/CSV** theo mẫu chuẩn.
- Quản lý **Đề thi** (`exams` + `exam_questions`): tạo đề, chọn câu hỏi từ ngân hàng phân theo từng phần (`part1_mcq`, `part2_common`, `part2_cs`, `part2_ict`), kiểm tra đủ chuẩn cấu trúc 10 điểm trước khi xuất bản. Việc xuất bản đề **chỉ** thực hiện qua RPC `publish_exam`: máy chủ kiểm tra cấu trúc (24 câu MCQ × 0.25, 2 câu Đúng/Sai chung + 2 câu mỗi nhánh × 1.0 với đề `official`/`sample`/`mock`; đúng loại câu và định hướng theo từng phần; đủ đáp án; tổng điểm mỗi nhánh = 10) và trả danh sách lỗi cụ thể để giáo viên sửa. Đề đang xuất bản hoặc đã có học sinh làm thì bị khóa danh sách câu hỏi.
- **Lưu trữ thay vì xóa:** Câu hỏi và đề thi đã có học sinh làm **không thể xóa cứng** (để bảo toàn lịch sử điểm); giáo viên dùng thao tác *Lưu trữ* (`is_archived = true`) để ẩn khỏi học sinh. Mọi thao tác xóa nội dung (chủ đề, bài học, câu hỏi, đề thi) được tự động ghi vào `audit_logs`.

---

## 3. Kiến trúc hệ thống tổng thể

### 3.1. Sơ đồ kiến trúc
```mermaid
flowchart TB
    subgraph Client["Trình duyệt (Học sinh / Giáo viên / Admin)"]
        UI["React 19 + TypeScript + Tailwind CSS"]
        RQ["TanStack Query (Cache & Server State)"]
        Router["React Router v7 + RoleGuard"]
        UI --> Router
        UI --> RQ
    end

    subgraph Edge["Vercel Hosting & CDN"]
        SPA["Static SPA Bundle (Vite Build)"]
        Headers["Security Headers & SPA Rewrites"]
    end

    subgraph Supabase["Supabase Platform (BaaS)"]
        Auth["Supabase Auth (JWT + Email/Password)"]
        API["PostgREST API (HTTPS)"]
        RPC["PostgreSQL Functions (RPC SECURITY DEFINER)"]
        RLS["Row Level Security Policies"]
        DB[("PostgreSQL 15+ Database")]
        Storage["Supabase Storage (avatars, lesson-media)"]
        EF["Edge Functions (provision-accounts, manage-account, change-password)"]
        EF --> Auth
        EF --> DB

        API --> RLS --> DB
        RPC --> DB
        Auth -.-> RLS
    end

    subgraph DevOps["CI/CD"]
        GH["GitHub Repository"]
        GHA["GitHub Actions (Typecheck, Lint, Build)"]
        GH --> GHA
        GH --> Edge
    end

    Client -->|Tải ứng dụng| Edge
    RQ -->|Đọc dữ liệu công khai & cá nhân| API
    RQ -->|Chấm bài, cộng XP, nộp đề, quản trị| RPC
    UI -->|Đăng nhập / Phiên| Auth
    RQ -->|Cấp tài khoản, đặt lại / đổi mật khẩu| EF
    UI -->|Tải / Hiển thị ảnh| Storage
```

### 3.2. Ngăn xếp công nghệ chuẩn (Tech Stack)
| Thành phần | Công nghệ lựa chọn | Lý do lựa chọn |
| :--- | :--- | :--- |
| **Build Tool** | Vite 6 | Khởi động tức thì, build tối ưu cho SPA trên Vercel. |
| **Framework UI** | React 19 + TypeScript 5 (`strict: true`) | Hệ sinh thái mạnh, an toàn kiểu dữ liệu cao. |
| **Styling** | Tailwind CSS v4 + `lucide-react` | Thiết kế nhanh, đồng nhất, nhẹ bundle. |
| **Routing** | React Router v7 | SPA routing gọn nhẹ, dễ kiểm soát phân quyền theo route. |
| **Data Fetching** | TanStack Query v5 | Cache thông minh, đồng bộ trạng thái server, hạn chế query thừa. |
| **Form & Validation** | React Hook Form + Zod | Validate chặt chẽ form CMS giáo viên và dữ liệu nhập. |
| **Markdown & Code** | `react-markdown`, `remark-gfm`, `rehype-highlight` | Hiển thị bài học Tin học (HTML/CSS/Python/SQL) an toàn chống XSS. |
| **Biểu đồ** | Recharts | Biểu đồ phổ điểm, năng lực chủ đề cho Dashboard giáo viên & học sinh. |
| **Backend & DB** | Supabase (PostgreSQL, Auth, Storage, RLS, RPC) | Không cần duy trì server riêng, bảo mật ở tầng dữ liệu. |
| **Quản lý tài khoản** | Supabase Edge Functions (Deno + TypeScript) | Chỉ dùng cho thao tác cần Auth Admin API (cấp tài khoản, đặt lại/đổi mật khẩu, khóa tài khoản); khóa `service_role` nằm trong môi trường Edge Function. |
| **Đọc tệp nhập liệu** | `papaparse` (CSV), `read-excel-file` (XLSX) | Đọc tệp cấp tài khoản và nhập câu hỏi hàng loạt ngay trên trình duyệt, kiểm tra bằng Zod trước khi gửi. |
| **Hosting & CI/CD** | GitHub + GitHub Actions + Vercel | Triển khai tự động, có Preview URL cho mỗi Pull Request. |

### 3.3. Kiến trúc tuyến đường (Routing Map)
| Đường dẫn | Vai trò cho phép | Mô tả |
| :--- | :--- | :--- |
| `/` | Công khai | Trang giới thiệu nền tảng Trường THPT Trần Phú & nút đăng nhập/bắt đầu |
| `/login` | Khách chưa đăng nhập | Đăng nhập bằng tên đăng nhập + mật khẩu (không có trang đăng ký, không có khôi phục qua email) |
| `/change-password` | Đã đăng nhập | Đổi mật khẩu; **bắt buộc** khi `must_change_password = true` (mọi route khác chuyển hướng về đây) |
| `/dashboard` | `student`, `teacher`, `admin` | Trang tổng quan học sinh (nhiệm vụ, streak, tiến độ, đề thi gợi ý) |
| `/library` | Đã đăng nhập | Thư viện lý thuyết nhóm theo lớp 12/11/10 (lọc theo lớp và Common/CS/ICT) |
| `/library/:topicSlug/:lessonSlug` | Đã đăng nhập | Trang học chi tiết bài học + câu hỏi kiểm tra nhanh |
| `/practice` | Đã đăng nhập | Chọn bộ luyện tập theo chủ đề & mức độ nhận thức |
| `/practice/session` | Đã đăng nhập | Giao diện làm câu hỏi luyện tập & xem giải thích tức thì |
| `/exams` | Đã đăng nhập | Thư viện đề thi tốt nghiệp THPT các năm & đề thi thử |
| `/exams/:examSlug/take/:attemptId` | Đã đăng nhập | Phòng thi đếm ngược 50 phút + tự động lưu nháp |
| `/exams/attempts/:attemptId/review` | Đã đăng nhập | Xem điểm, phân tích & lời giải chi tiết bài đã nộp |
| `/leaderboard` | Đã đăng nhập | Bảng xếp hạng tuần / toàn thời gian (theo lớp hoặc toàn trường) |
| `/profile` | Đã đăng nhập | Hồ sơ cá nhân, chọn định hướng CS/ICT, sửa tên lớp, huy hiệu, lịch sử học tập |
| `/teacher` | `teacher`, `admin` | Dashboard tổng quan giáo viên & thống kê (toàn bộ học sinh, lọc theo lớp) |
| `/teacher/students` | `teacher`, `admin` | Danh sách toàn bộ học sinh (lọc theo lớp, tìm theo tên), tiến độ từng học sinh, đặt lại mật khẩu/khóa tài khoản & xuất báo cáo CSV |
| `/teacher/students/accounts` | `teacher`, `admin` | Cấp tài khoản hàng loạt: tải tệp mẫu, tải tệp lên, xem trước, nhập mật khẩu ban đầu, xem kết quả từng dòng |
| `/teacher/assignments` | `teacher`, `admin` | Giao nhiệm vụ cho một lớp hoặc toàn bộ học sinh, theo dõi tình trạng hoàn thành |
| `/teacher/cms/topics` | `teacher`, `admin` | Quản lý chủ đề |
| `/teacher/cms/lessons` | `teacher`, `admin` | Quản lý bài học & soạn thảo Markdown |
| `/teacher/cms/questions` | `teacher`, `admin` | Quản lý ngân hàng câu hỏi & nhập hàng loạt JSON/CSV |
| `/teacher/cms/exams` | `teacher`, `admin` | Quản lý đề thi & lắp ghép ma trận câu hỏi |
| `/admin/users` | `admin` | Cấp / đặt lại mật khẩu tài khoản giáo viên dùng chung, tìm kiếm tài khoản, quản lý vai trò & xem audit logs |

---

## 4. Cấu trúc thư mục dự án

Thiết kế theo mô hình **Feature-based Architecture** (gom code theo nghiệp vụ, tách bạch phần dùng chung), giúp cả lập trình viên và AI coding agents (Antigravity, Claude Code) dễ định vị và tránh phình to thư mục phẳng:

```text
TINHOC_TOTNGHIEP/
├── .github/
│   └── workflows/
│       └── ci.yml                       # Chạy typecheck, lint, build trên PR/main
├── public/
│   ├── favicon.svg                      # Biểu trưng Trường THPT Trần Phú
│   ├── templates/                       # mau-cap-tai-khoan.xlsx, mau-cap-tai-khoan.csv
│   └── robots.txt
├── src/
│   ├── app/                             # Tầng khởi tạo ứng dụng
│   │   ├── App.tsx
│   │   ├── providers.tsx                # QueryClientProvider, AuthProvider, Toaster
│   │   └── router.tsx                   # Khai báo routes & RoleGuard
│   ├── components/                      # Thành phần UI tái sử dụng toàn ứng dụng
│   │   ├── ui/                          # Button, Card, Input, Select, Modal, Badge, Tabs, Table, Skeleton
│   │   ├── layout/                      # StudentLayout, TeacherLayout, Navbar, Sidebar
│   │   └── common/                      # MarkdownRenderer, QuestionCard, Timer, EmptyState, ErrorBoundary
│   ├── features/                        # Mã nguồn chia theo miền nghiệp vụ
│   │   ├── auth/
│   │   │   ├── components/              # LoginForm, ChangePasswordForm, RoleGuard
│   │   │   ├── context/                 # AuthContext.tsx
│   │   │   ├── hooks/                   # useAuth.ts
│   │   │   ├── pages/                   # LoginPage, ChangePasswordPage
│   │   │   └── services/                # authService.ts
│   │   ├── library/                     # Thư viện lý thuyết & chi tiết bài học
│   │   │   ├── components/              # TopicCard, LessonList, LessonCheckQuiz
│   │   │   ├── hooks/                   # useTopics.ts, useLesson.ts
│   │   │   ├── pages/                   # LibraryPage, LessonDetailPage
│   │   │   └── services/                # libraryService.ts
│   │   ├── practice/                    # Luyện tập theo chủ đề & mức độ nhận thức
│   │   │   ├── components/              # PracticeFilter, PracticeQuestionRunner, ExplanationBox
│   │   │   ├── hooks/                   # usePracticeSession.ts
│   │   │   ├── pages/                   # PracticeSetupPage, PracticeSessionPage
│   │   │   └── services/                # practiceService.ts
│   │   ├── exams/                       # Đề thi tốt nghiệp & phòng thi thử
│   │   │   ├── components/              # ExamCard, ExamTimer, QuestionNavigator, ExamScoreBreakdown
│   │   │   ├── hooks/                   # useExamAttempt.ts, useAutoSaveAnswer.ts
│   │   │   ├── pages/                   # ExamListPage, ExamTakingPage, ExamReviewPage
│   │   │   └── services/                # examService.ts
│   │   ├── gamification/                # XP, Cấp độ, Nhiệm vụ hằng ngày, Huy hiệu, Xếp hạng
│   │   │   ├── components/              # XpProgressBar, StreakBadge, DailyMissionsCard, BadgeGrid, LeaderboardTable
│   │   │   ├── hooks/                   # useGamification.ts, useLeaderboard.ts
│   │   │   ├── pages/                   # LeaderboardPage, ProfilePage
│   │   │   └── services/                # gamificationService.ts
│   │   ├── student-dashboard/           # Tổng quan học tập học sinh
│   │   │   ├── components/              # AssignedTasksCard, TopicMasteryChart, RecentAttemptsCard
│   │   │   ├── pages/                   # StudentDashboardPage
│   │   │   └── services/                # studentDashboardService.ts
│   │   └── teacher/                     # Dashboard giáo viên, quản lý học sinh & CMS nội dung
│   │       ├── analytics/               # TeacherDashboardPage, StudentsProgressPage, ClassNameFilter, ExportCsvButton
│   │       ├── students/                # StudentListPage, StudentListTable, AccountProvisionPage, ResetPasswordModal, AssignmentsPage, AssignmentModal
│   │       ├── cms/                     # TopicManager, LessonEditor, QuestionBankManager, ExamBuilder
│   │       ├── admin/                   # UserRoleManagerPage, AuditLogViewer
│   │       └── services/                # teacherService.ts, cmsService.ts
│   ├── lib/                             # Khởi tạo thư viện & tiện ích thuần
│   │   ├── supabase.ts                  # Supabase browser client (typed)
│   │   ├── queryClient.ts               # Cấu hình TanStack Query
│   │   ├── scoring.ts                   # Hằng số & helper hiển thị thang điểm Bộ GD&ĐT
│   │   ├── constants.ts                 # Nhãn hiển thị tiếng Việt cho enum (track, cognitive_level...)
│   │   └── utils.ts                     # cn(), formatDateVN(), formatDuration(), exportToCsv()
│   ├── types/
│   │   ├── database.types.ts            # Tự sinh bởi Supabase CLI (`supabase gen types`)
│   │   └── domain.ts                    # Kiểu dữ liệu ứng dụng (JSONB options, answers, RPC responses)
│   ├── styles/
│   │   └── index.css                    # Tailwind CSS v4 + biến màu chủ đạo nhà trường
│   └── main.tsx
├── supabase/
│   ├── config.toml                      # Cấu hình Supabase local development (enable_signup = false)
│   ├── functions/                       # Edge Functions (Deno + TypeScript)
│   │   ├── _shared/                     # cors.ts, auth.ts (xác định người gọi & vai trò), schemas.ts (Zod)
│   │   ├── provision-accounts/index.ts
│   │   ├── manage-account/index.ts
│   │   └── change-password/index.ts
│   ├── migrations/                      # SQL migrations đánh số tuần tự 0001–0010 (0009 nạp 11 chủ đề GDPT 2018 + bài học mẫu, 0010 phân loại theo lớp)
│   └── seed.sql                         # Dữ liệu khởi tạo (levels, badges, missions, dữ liệu mẫu kiểm thử)
├── .env.example
├── .gitignore
├── index.html
├── package.json
├── tsconfig.json
├── vite.config.ts
├── vercel.json                          # SPA rewrite & HTTP security headers
├── PROJECT_SPEC.md
├── DATABASE_SCHEMA.md
├── IMPLEMENTATION_PLAN.md
├── AGENTS.md
└── CLAUDE.md
```

---

## 5. Thiết kế hệ thống phân quyền (RBAC + RLS)

Phân quyền được thực thi **2 lớp** (Defense in Depth):
1. **Lớp UI (Frontend Route Guard):** Ẩn/chuyển hướng các trang không thuộc quyền để tối ưu trải nghiệm.
2. **Lớp Dữ liệu (Supabase PostgreSQL RLS & RPC):** Lớp bảo vệ bắt buộc — ngay cả khi người dùng gọi API trực tiếp bằng token, PostgreSQL vẫn chặn tuyệt đối các truy cập trái phép.

### 5.1. Ma trận phân quyền theo tài nguyên
| Tài nguyên / Hành động | `student` | `teacher` | `admin` |
| :--- | :---: | :---: | :---: |
| Xem `topics`, `lessons`, `exams` đã `is_published = true` | Đọc | Đọc/Ghi | Toàn quyền |
| Xem `topics`, `lessons`, `exams` bản nháp (`is_published = false`) | Không | Đọc/Ghi | Toàn quyền |
| Xem nội dung câu hỏi (`questions` đã xuất bản) | Đọc | Đọc/Ghi | Toàn quyền |
| Xem trực tiếp đáp án (`question_keys`) | **Không** (chỉ qua RPC sau khi nộp) | Đọc/Ghi | Toàn quyền |
| Ghi `lesson_progress`, `practice_attempts`, `exam_attempts` | Chỉ của chính mình (qua RPC chấm điểm) | Xem của mọi học sinh | Toàn quyền |
| Cập nhật `profiles.xp`, `level`, `streak_days`, `role` | **Cấm tuyệt đối** (chỉ DB RPC cập nhật) | **Cấm** sửa `role` | Đổi `role` qua RPC + ghi `audit_logs` |
| Quản lý `assignments` | Chỉ xem nhiệm vụ giao cho lớp mình (`class_name`) hoặc cho toàn bộ học sinh | CRUD mọi nhiệm vụ | Toàn quyền |
| Xem tiến độ chi tiết học sinh khác | **Không** | Mọi học sinh (lọc theo lớp tùy chọn) | Toàn quyền |
| Xem bảng xếp hạng (`get_leaderboard`) | Xem thông tin tối thiểu (tên hiển thị, lớp, XP, cấp độ) | Xem theo lớp / toàn trường | Toàn quyền |
| Upload ảnh & tài liệu `lesson-media` (Storage) | Không | Có | Có |
| Ghi chú cá nhân `lesson_notes` | Chỉ của chính mình | **Không xem** | **Không xem** |
| Cấp tài khoản (Edge Function `provision-accounts`) | Không | Chỉ tài khoản học sinh | Học sinh + giáo viên |
| Đặt lại mật khẩu, khóa/mở khóa (`manage-account`) | Không | Mọi tài khoản học sinh | Mọi tài khoản |
| Đổi mật khẩu của chính mình (`change-password`) | Có | Có | Có |
| Upload ảnh đại diện `avatars/{uid}/*` | Chỉ thư mục của chính mình | Chỉ thư mục của chính mình | Toàn quyền |

### 5.2. Cơ chế chống leo thang đặc quyền (Privilege Escalation)
- Không có tự đăng ký (`enable_signup = false`); tài khoản chỉ được tạo bởi Edge Function `provision-accounts` sau khi kiểm tra người gọi là giáo viên (chỉ tạo được học sinh) hoặc admin. Trigger `handle_new_user()` đọc vai trò **chỉ từ `app_metadata`** (client không ghi được), mặc định `student`.
- Tài khoản bị khóa hoặc chưa đổi mật khẩu ban đầu bị `private.assert_can_use()` chặn ở mọi RPC.
- **Quyền theo cột:** vai trò `authenticated` chỉ được `GRANT UPDATE (full_name, display_name, class_name, avatar_url, track)` trên `profiles` — các cột `role`, `username`, `must_change_password`, `xp`, `level`, `streak_days`, `longest_streak`, `last_active_date`, `is_active` bị PostgreSQL từ chối ngay ở mức quyền. Trigger `guard_profile_sensitive_columns()` là lớp bảo vệ thứ hai, nhận diện phiên client bằng `current_user` (không dựa vào JWT claim).
- **Bảng kết quả học tập chỉ ghi qua RPC:** `lesson_progress`, `practice_attempts`, `exam_attempts`, `exam_attempt_answers`, `xp_logs`, `user_daily_missions`, `user_badges`, `audit_logs` bị thu hồi quyền `INSERT/UPDATE/DELETE` với client.
- **Hàm nội bộ không gọi được từ API:** các hàm cộng XP, cập nhật cấp độ/streak/nhiệm vụ/huy hiệu đặt trong schema `private` (không công khai qua PostgREST); quyền `EXECUTE` mặc định cho `PUBLIC` bị thu hồi, mỗi RPC công khai được cấp quyền tường minh cho `authenticated`.
- Việc nâng quyền giáo viên thực hiện duy nhất qua RPC `admin_set_user_role(target_user_id, new_role)` kiểm tra nghiêm ngặt `is_admin()` và ghi lại vào `audit_logs`.

---

## 6. Phương án bảo mật dữ liệu học sinh

Dữ liệu học sinh phổ thông thuộc nhóm dữ liệu nhạy cảm cần tuân thủ nguyên tắc bảo vệ dữ liệu cá nhân (tham chiếu **Nghị định 13/2023/NĐ-CP** của Việt Nam) và chuẩn an toàn ứng dụng web (OWASP Top 10):

### 6.1. Tối thiểu hóa dữ liệu thu thập (Data Minimization)
- **Chỉ thu thập dữ liệu cần thiết cho việc học:** Họ tên, tên hiển thị, tên đăng nhập, lớp học, định hướng (`CS`/`ICT`) và dữ liệu tiến độ học tập.
- **Không thu thập:** Email, số CCCD/CMND, số điện thoại cá nhân, địa chỉ nhà, thông tin gia đình hay ảnh chân dung bắt buộc.
- **Mật khẩu:** Không lưu mật khẩu ban đầu ở bất kỳ đâu (không trong bảng, log, `audit_logs` hay tệp kết quả cấp tài khoản); giáo viên tự quản lý việc phát mật khẩu ban đầu cho lớp.

### 6.2. Cách ly dữ liệu & Quyền riêng tư học sinh
- **RLS bật 100% trên mọi bảng `public`:** Không có bảng nào cho phép đọc/ghi ẩn danh ngoài dữ liệu công khai có kiểm soát.
- **Ẩn thông tin cá nhân trên Bảng xếp hạng:** RPC `get_leaderboard` chỉ trả về `display_name`, `avatar_url`, `class_name`, `xp`, `level`, `period_xp`. Không bao giờ trả về `email`, lịch sử điểm thi chi tiết hay trạng thái bài tập của học sinh khác.
- **Phạm vi giáo viên:** Học sinh là học sinh chung của tổ Tin học nên tài khoản giáo viên xem được dữ liệu học tập của **mọi học sinh** (theo quyết định của chủ dự án). Học sinh vẫn chỉ xem được dữ liệu của chính mình.
- **Tài khoản giáo viên dùng chung:** Vì có quyền rộng, tài khoản này cần mật khẩu mạnh, không lưu trên máy dùng chung của phòng máy, đổi mật khẩu đầu mỗi năm học hoặc khi có giáo viên chuyển công tác; admin riêng có thể đặt lại khi lộ. `audit_logs` không phân biệt được thầy/cô nào thao tác trên tài khoản chung (`DATABASE_SCHEMA.md` mục 9.7).

### 6.3. Chống gian lận học thuật (Academic Integrity)
- **Tách bảng `question_keys`:** Học sinh không thể mở DevTools/Network để xem trước đáp án khi đang làm luyện tập hay đang thi.
- **Chấm điểm & kiểm tra thời gian tại máy chủ (Server-side Grading):** RPC `submit_exam_attempt` kiểm tra `now() <= started_at + duration_minutes + grace_seconds (30s)`, tự tính điểm từng câu theo đáp án trong `question_keys`, không tin vào điểm số hay thời gian do trình duyệt gửi lên.
- **Chặn lấy đáp án trong lúc thi:** RPC `submit_practice_answer` từ chối mọi câu hỏi thuộc một đề mà học sinh đang có lượt thi `in_progress`, nên không thể dùng chế độ luyện tập để xem đáp án câu đang thi. Ngoài thời gian thi, câu hỏi của đề thi (kể cả đề thi thử) vẫn xuất hiện trong luyện tập để phục vụ ôn tập — đây là lựa chọn có chủ đích, không phải lỗ hổng.
- **Lưu nháp bài thi có kiểm soát:** Đáp án nháp chỉ lưu qua RPC `save_exam_answer` (đúng chủ sở hữu, còn trong thời gian làm bài, câu thuộc đề và nhánh đã chọn); `submit_exam_attempt` luôn tự tính lại điểm từng câu, khóa lượt thi để chống nộp trùng.
- **Không tin điểm từ client ở mọi luồng:** kể cả kiểm tra nhanh cuối bài — `complete_lesson` tự tính kết quả từ `practice_attempts`.
- **Chống spam cày XP:** RPC kiểm tra chống cộng trùng XP cho cùng 1 bài học đã hoàn thành hoặc cùng 1 câu luyện tập đã trả lời đúng trong ngày. XP và huy hiệu theo điểm đề thi chỉ tính cho lượt làm đầu tiên của mỗi đề.

### 6.4. An toàn kỹ thuật ứng dụng & Hạ tầng
- **Chống XSS cho nội dung bài học Markdown:** Dùng `react-markdown` mặc định (không cho phép chèn HTML thô / `<script>`).
- **Bảo mật file tải lên (Supabase Storage):**
  - Bucket `avatars` (tối đa 2MB, chỉ ảnh `image/jpeg`, `image/png`, `image/webp`).
  - Bucket `lesson-media` (tối đa 15MB): ảnh `jpeg`/`png`/`webp`/`svg+xml` và tài liệu PDF, DOCX. SVG **chỉ hiển thị qua thẻ `<img>`**, không nhúng vào DOM (tránh script ẩn trong SVG).
- **Quản lý khóa bí mật:** Frontend chỉ chứa `VITE_SUPABASE_URL` và `VITE_SUPABASE_ANON_KEY`. Tuyệt đối không đưa `SUPABASE_SERVICE_ROLE_KEY` vào mã nguồn, biến `VITE_*` hoặc kho GitHub; khóa này chỉ tồn tại trong môi trường chạy của Edge Functions. Frontend có thêm `VITE_LOGIN_ID_DOMAIN` (không bí mật).
- **Mật khẩu ban đầu dùng chung:** Rủi ro bạn cùng lớp đăng nhập thay trước khi học sinh đổi mật khẩu được giảm thiểu bằng bắt buộc đổi mật khẩu, chặn RPC khi chưa đổi, và danh sách "chưa đổi mật khẩu" trên trang danh sách học sinh (`DATABASE_SCHEMA.md` mục 9.6).
- **HTTP Security Headers trên Vercel (`vercel.json`):** Thiết lập `X-Content-Type-Options: nosniff`, `X-Frame-Options: DENY`, `Referrer-Policy: strict-origin-when-cross-origin`, và `Content-Security-Policy` giới hạn nguồn kết nối tới chính domain ứng dụng và Supabase project.
- **Sao lưu & Truy vết:** Kích hoạt tự động sao lưu hằng ngày của Supabase; lưu `audit_logs` cho các thao tác phân quyền, xóa dữ liệu nội dung (tự động bằng trigger `log_content_deletion`) và xuất báo cáo danh sách học sinh. Câu hỏi và đề thi đã có lượt làm được bảo vệ bằng khóa ngoại `RESTRICT` và chỉ được lưu trữ (`is_archived`), không xóa cứng.

---

## 7. Yêu cầu phi chức năng & Tiêu chuẩn chất lượng

| Hạng mục | Tiêu chuẩn mục tiêu |
| :--- | :--- |
| **Hiệu năng** | Tải trang ban đầu (LCP) < 2.5s trên mạng 4G phổ thông; thời gian phản hồi chấm câu luyện tập < 300ms. |
| **Khả năng đáp ứng (Responsive)** | Hiển thị tối ưu trên cả máy tính phòng thực hành (1280px+), laptop và điện thoại di động (360px+) cho học sinh tự học. |
| **Ngôn ngữ & Trải nghiệm** | Giao diện 100% tiếng Việt chuẩn sư phạm Tin học GDPT 2018; hỗ trợ trạng thái tải (skeleton), thông báo lỗi rõ ràng, không trắng màn hình. |
| **Chất lượng mã nguồn** | TypeScript `strict: true`, 0 lỗi ESLint/TSC, tách biệt rõ tầng UI / Hooks / Services / DB Types. |
| **Múi giờ chuẩn** | Mọi tính toán nhiệm vụ hằng ngày, streak và bảng xếp hạng tuần sử dụng nhất quán múi giờ `Asia/Ho_Chi_Minh` (UTC+7). |
