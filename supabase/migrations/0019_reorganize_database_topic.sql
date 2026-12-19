-- ============================================================================
-- 0019_reorganize_database_topic.sql
-- Sắp xếp lại chủ đề 11-F (CSDL) thành 6 bài theo trình tự:
--   1) CSDL, Hệ QTCSDL, Hệ CSDL  2) Mô hình quan hệ & các loại khóa
--   3) SQL: tạo CSDL, tạo bảng có khóa chính – khóa ngoài, thay đổi cấu trúc bảng
--   4) SQL: thêm, sửa, xóa dữ liệu  5) SQL: truy xuất dữ liệu  6) Phân quyền & bảo mật
-- Giữ nguyên slug các bài cũ (không mất tiến độ học, liên kết), thêm 2 bài mới,
-- bổ sung câu hỏi kiểm tra nhanh và gắn lại bài học liên quan cho câu hỏi của chủ đề.
-- Không thay đổi cấu trúc bảng. Chạy lại nhiều lần an toàn.
-- ============================================================================
DO $do$
DECLARE
  v_11f uuid;
  v_l uuid[] := ARRAY[]::uuid[];
  v_id uuid;
BEGIN
  SELECT id INTO v_11f FROM public.topics WHERE code IN ('11-F', 'CSDL') ORDER BY (code = '11-F') DESC LIMIT 1;
  IF v_11f IS NULL THEN RAISE EXCEPTION 'Không tìm thấy chủ đề 11-F (CSDL)'; END IF;

  INSERT INTO public.lessons (topic_id, title, slug, summary, content_md, estimated_minutes, xp_reward, order_index, is_published, is_key_lesson)
  VALUES (
    v_11f,
    'Bài 1. Cơ sở dữ liệu, Hệ quản trị CSDL và Hệ cơ sở dữ liệu',
    'bai-4-khai-niem-nen-tang-csdl-khoa-truy-van-loc',
    'Khái niệm CSDL và vì sao cần CSDL; hệ quản trị CSDL và 3 nhóm chức năng; hệ CSDL gồm những thành phần nào; 5 yêu cầu của hệ CSDL; hệ CSDL tập trung và phân tán.',
    $MD$## 🎯 Mục tiêu bài học
- Hiểu **cơ sở dữ liệu (CSDL)** là gì và vì sao các bài toán quản lí cần CSDL.
- Nêu được **hệ quản trị CSDL** là phần mềm gì, có những **chức năng** nào.
- Phân biệt rõ **CSDL – Hệ QTCSDL – Hệ CSDL**; nêu 5 yêu cầu của hệ CSDL.
- So sánh **hệ CSDL tập trung** và **hệ CSDL phân tán**.

## 📘 1. Cơ sở dữ liệu (CSDL)
> **CSDL** là một tập hợp các dữ liệu **có liên quan với nhau**, được **tổ chức và lưu trữ** trên thiết bị nhớ của máy tính để **nhiều người dùng** khai thác thông tin theo những mục đích khác nhau.

**Ví dụ:** CSDL quản lí học tập của trường gồm các bảng `HOCSINH`, `LOP`, `MONHOC`, `DIEM`. Giáo viên nhập điểm, học sinh tra cứu điểm, ban giám hiệu thống kê kết quả – tất cả cùng dùng **một** CSDL.

**Vì sao cần CSDL thay cho nhiều tệp Excel rời rạc?**
| Lưu bằng nhiều tệp rời | Lưu bằng CSDL |
| :--- | :--- |
| Một dữ liệu bị chép lặp ở nhiều tệp → **dư thừa**, dễ **mâu thuẫn** | Mỗi dữ liệu lưu một nơi, các bảng **liên kết** với nhau |
| Khó tìm kiếm, thống kê khi dữ liệu lớn | Truy vấn nhanh bằng ngôn ngữ **SQL** |
| Khó phân quyền: ai mở tệp cũng sửa được | Phân quyền chi tiết từng người, từng bảng |

## 🛠️ 2. Hệ quản trị cơ sở dữ liệu (Hệ QTCSDL)
> **Hệ QTCSDL** là **phần mềm** cung cấp môi trường để **tạo lập, cập nhật, lưu trữ, khai thác** CSDL và **kiểm soát truy cập** vào CSDL.

**Ví dụ phần mềm:** MySQL, Microsoft SQL Server, Oracle, PostgreSQL, SQLite, Microsoft Access.

| Nhóm chức năng | Hệ QTCSDL cho phép | Lệnh SQL tương ứng |
| :--- | :--- | :--- |
| **Định nghĩa dữ liệu** | Tạo CSDL, tạo bảng, khai báo kiểu dữ liệu, khóa, ràng buộc; sửa cấu trúc bảng | `CREATE`, `ALTER`, `DROP` *(nhóm DDL)* |
| **Cập nhật & truy xuất dữ liệu** | Thêm, sửa, xóa bản ghi; tìm kiếm, sắp xếp, thống kê | `INSERT`, `UPDATE`, `DELETE`, `SELECT` *(nhóm DML)* |
| **Kiểm soát, bảo vệ dữ liệu** | Phân quyền, bảo mật, đảm bảo toàn vẹn, khôi phục khi có sự cố | `GRANT`, `REVOKE` *(nhóm DCL)* |

## 🗺️ 3. Hệ cơ sở dữ liệu (Hệ CSDL)
```text
   NGƯỜI DÙNG ──► PHẦN MỀM ỨNG DỤNG ──► HỆ QUẢN TRỊ CSDL ──► CƠ SỞ DỮ LIỆU
   (HS, GV, BGH)  (trang web tra điểm)   (MySQL)              (các bảng dữ liệu)
   └─────────────────────────── HỆ CƠ SỞ DỮ LIỆU ───────────────────────────┘
```
> **Hệ CSDL** gồm **CSDL** + **hệ QTCSDL** quản trị và khai thác CSDL đó (+ các **phần mềm ứng dụng** giúp người dùng khai thác thuận tiện).

| Khái niệm | Bản chất | Ví dụ ở trường học |
| :--- | :--- | :--- |
| **CSDL** | **Dữ liệu** | Các bảng điểm, danh sách học sinh |
| **Hệ QTCSDL** | **Phần mềm** quản trị dữ liệu | MySQL |
| **Phần mềm ứng dụng** | Phần mềm phục vụ một công việc cụ thể | Trang web tra cứu điểm của trường |
| **Hệ CSDL** | **Cả hệ thống** gồm các thành phần trên | Hệ thống quản lí học tập của trường |

## 📊 4. Năm yêu cầu cơ bản của hệ CSDL
| Yêu cầu | Ý nghĩa | Ví dụ |
| :--- | :--- | :--- |
| **Tính nhất quán** | Một dữ liệu ở mọi nơi đều như nhau, không mâu thuẫn | Đổi lớp cho HS thì mọi báo cáo đều thấy lớp mới |
| **Tính toàn vẹn** | Dữ liệu luôn thỏa các ràng buộc | Điểm chỉ từ 0 đến 10; mã HS không trùng |
| **Tính độc lập** | Thay đổi cách lưu trữ không phải viết lại phần mềm ứng dụng | Chuyển sang ổ cứng mới, trang web vẫn chạy |
| **Không dư thừa** | Hạn chế lưu lặp một dữ liệu ở nhiều nơi | Tên lớp chỉ lưu ở bảng `LOP` |
| **An toàn, bảo mật** | Chỉ người có quyền mới xem/sửa; có sao lưu phục hồi | HS chỉ xem, không sửa được điểm |

## 🌐 5. Hệ CSDL tập trung và hệ CSDL phân tán
| Tiêu chí | Hệ CSDL tập trung | Hệ CSDL phân tán |
| :--- | :--- | :--- |
| **Nơi lưu dữ liệu** | Toàn bộ trên **một** máy chủ (một nơi) | Chia nhỏ/nhân bản trên **nhiều máy** ở nhiều nơi, nối mạng |
| **Ưu điểm** | Dễ quản trị, dễ bảo đảm nhất quán, chi phí thấp | Truy cập tại chỗ nhanh, **một trạm hỏng hệ thống vẫn chạy**, dễ mở rộng |
| **Nhược điểm** | Máy chủ hỏng thì cả hệ thống dừng | Thiết kế, quản trị phức tạp; khó đảm bảo nhất quán |
| **Ví dụ** | CSDL quản lí điểm của một trường THPT | Ngân hàng nhiều chi nhánh, sàn thương mại điện tử toàn quốc |

## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️** *"MySQL là một cơ sở dữ liệu"* → **Sai.** MySQL là **hệ QTCSDL** (phần mềm); CSDL là **dữ liệu**.
- **⚠️** *"Hệ CSDL chỉ gồm các bảng dữ liệu"* → **Sai.** Hệ CSDL gồm CSDL **và** hệ QTCSDL (cùng phần mềm ứng dụng).
- **⚠️** Phần mềm tra cứu điểm của trường là **phần mềm ứng dụng**, không phải hệ QTCSDL.
- **⚠️** Hệ CSDL phân tán **không** có nghĩa là mỗi máy lưu một CSDL riêng không liên quan – các phần vẫn thuộc **một CSDL thống nhất**.

## ⚡ Ghi nhớ trong 30 giây
1. **CSDL** = dữ liệu · **Hệ QTCSDL** = phần mềm · **Hệ CSDL** = CSDL + Hệ QTCSDL (+ ứng dụng).
2. Hệ QTCSDL có 3 nhóm chức năng: **Định nghĩa (DDL) – Cập nhật, truy xuất (DML) – Kiểm soát (DCL)**.
3. 5 yêu cầu: **Nhất quán – Toàn vẹn – Độc lập – Không dư thừa – Bảo mật**.
4. Một máy chủ = **tập trung**; nhiều máy nối mạng = **phân tán**.$MD$,
    12, 25, 1, true, true
  )
  ON CONFLICT (slug) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    title = EXCLUDED.title,
    summary = EXCLUDED.summary,
    content_md = EXCLUDED.content_md,
    estimated_minutes = EXCLUDED.estimated_minutes,
    xp_reward = EXCLUDED.xp_reward,
    order_index = EXCLUDED.order_index,
    is_published = true,
    is_key_lesson = true
  RETURNING id INTO v_id;
  v_l := v_l || v_id;

  INSERT INTO public.lessons (topic_id, title, slug, summary, content_md, estimated_minutes, xp_reward, order_index, is_published, is_key_lesson)
  VALUES (
    v_11f,
    'Bài 2. Mô hình CSDL quan hệ: Bảng, Khóa chính, Khóa ngoài và Toàn vẹn dữ liệu',
    'bai-1-csdl-quan-he-khoa-va-sql-co-ban',
    'Bảng (quan hệ), bản ghi, trường và kiểu dữ liệu; khóa, khóa chính, khóa ghép, khóa ngoài; liên kết 1–N, N–N; ràng buộc toàn vẹn và toàn vẹn tham chiếu.',
    $MD$## 🎯 Mục tiêu bài học
- Phân biệt **Bảng (quan hệ)**, **Bản ghi (hàng, bộ)**, **Trường (cột, thuộc tính)**.
- Xác định đúng **khóa, khóa chính, khóa ghép, khóa ngoài** của một bảng.
- Giải thích **ràng buộc toàn vẹn** và **toàn vẹn tham chiếu** giữa hai bảng.

## 🗺️ Sơ đồ liên kết khóa chính – khóa ngoài (1 : N)
![Sơ đồ quan hệ khóa chính – khóa ngoài](/infographics/infographic-sql-erd-vi.svg)

## 📊 1. Các thành phần của CSDL quan hệ
| Thuật ngữ | Tên gọi khác | Đặc điểm |
| :--- | :--- | :--- |
| **Bảng (Table)** | Quan hệ (Relation) | Lưu dữ liệu về **một loại đối tượng** (vd `HOCSINH`) |
| **Hàng (Row)** | **Bản ghi (Record), Bộ** | Thông tin của **một** đối tượng cụ thể (một học sinh) |
| **Cột (Column)** | **Trường (Field), Thuộc tính** | Một đặc điểm của đối tượng, có **kiểu dữ liệu** xác định |

**Ví dụ bảng `HOCSINH`:**
| MaHS | HoTen | NgaySinh | MaLop |
| :--- | :--- | :--- | :--- |
| `HS01` | Nguyễn Văn An | 2008-03-15 | `12A1` |
| `HS02` | Trần Thị Bình | 2008-11-02 | `12A1` |
| `HS03` | Lê Minh Châu | 2008-07-21 | `12A2` |

→ Bảng có **3 bản ghi** và **4 trường**.

## 🔑 2. Các loại khóa
| Khóa | Đặc điểm | Ví dụ `HOCSINH(MaHS, SoCCCD, HoTen, MaLop)` |
| :--- | :--- | :--- |
| **Khóa (khóa dự tuyển)** | Một hay nhiều trường xác định **duy nhất** mỗi bản ghi | `MaHS`, `SoCCCD` |
| **Khóa chính (Primary Key)** | Một khóa được **chọn**; giá trị **không trùng** và **không rỗng (NULL)**; mỗi bảng **chỉ có một** khóa chính | `MaHS` |
| **Khóa ghép** | Khóa chính gồm **nhiều trường** | `DIEM(MaHS, MaMon, Diem)` có khóa chính `(MaHS, MaMon)` |
| **Khóa ngoài (Foreign Key)** | Trường của bảng này **tham chiếu tới khóa chính** của bảng khác để liên kết; **được phép lặp lại** | `HOCSINH.MaLop` tham chiếu `LOP.MaLop` |

**Cách chọn khóa chính tốt:** giá trị ổn định, ngắn gọn, không bao giờ trùng (mã số), **không** chọn `HoTen` hay `NgaySinh`.

## 🔗 3. Liên kết giữa các bảng
| Kiểu liên kết | Ý nghĩa | Cách thể hiện |
| :--- | :--- | :--- |
| **1 – N** (một – nhiều) | Một lớp có nhiều học sinh | Đặt khóa ngoài `MaLop` ở bảng phía "nhiều" (`HOCSINH`) |
| **N – N** (nhiều – nhiều) | Một HS học nhiều môn, một môn có nhiều HS | Tách bảng trung gian `DIEM(MaHS, MaMon, ...)` chứa **2 khóa ngoài** |

## 🛡️ 4. Ràng buộc toàn vẹn
- **Ràng buộc miền giá trị:** dữ liệu đúng kiểu và đúng phạm vi (Điểm từ 0 đến 10).
- **Ràng buộc khóa chính:** không trùng, không rỗng.
- **Toàn vẹn tham chiếu:** giá trị khóa ngoài ở bảng con **phải có** ở khóa chính của bảng cha.
  - Thêm học sinh vào lớp `12A9` khi bảng `LOP` chưa có `12A9` → hệ QTCSDL **từ chối**.
  - Xóa lớp `12A1` khi vẫn còn học sinh thuộc lớp này → hệ QTCSDL **từ chối** (hoặc xóa dây chuyền nếu được thiết lập).

## 🛠️ Thực hành: nhận diện khóa trong CSDL Thư viện
- `SACH(MaSach, TenSach, TheLoai, DonGia)` → khóa chính `MaSach`.
- `BANDOC(MaBD, HoTen, Lop)` → khóa chính `MaBD`.
- `MUONSACH(MaPhieu, MaBD, MaSach, NgayMuon, DaTra)` → khóa chính `MaPhieu`; **2 khóa ngoài** `MaBD` → `BANDOC`, `MaSach` → `SACH`.
- Nhập phiếu mượn với `MaSach = 'S99'` trong khi bảng `SACH` không có `S99` → **vi phạm toàn vẹn tham chiếu**.

## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️** *"Hàng là thuộc tính"* → **Sai.** Hàng = bản ghi; **cột** = thuộc tính.
- **⚠️** *"Một bảng có thể có nhiều khóa chính"* → **Sai.** Chỉ **một** khóa chính (có thể gồm nhiều trường – khóa ghép); nhưng có thể có **nhiều khóa ngoài**.
- **⚠️** *"Giá trị khóa ngoài không được trùng nhau"* → **Sai.** Nhiều học sinh cùng `MaLop = '12A1'` là bình thường.
- **⚠️** Khóa ngoài và khóa chính được tham chiếu phải **cùng kiểu dữ liệu**.

## ⚡ Ghi nhớ trong 30 giây
1. **Hàng = Bản ghi · Cột = Trường (thuộc tính)**.
2. **Khóa chính:** không trùng, không NULL, mỗi bảng một khóa chính.
3. **Khóa ngoài:** tham chiếu khóa chính bảng khác, được lặp lại → tạo liên kết.
4. **Toàn vẹn tham chiếu:** con chỉ nhận giá trị mà cha đã có.$MD$,
    12, 25, 2, true, true
  )
  ON CONFLICT (slug) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    title = EXCLUDED.title,
    summary = EXCLUDED.summary,
    content_md = EXCLUDED.content_md,
    estimated_minutes = EXCLUDED.estimated_minutes,
    xp_reward = EXCLUDED.xp_reward,
    order_index = EXCLUDED.order_index,
    is_published = true,
    is_key_lesson = true
  RETURNING id INTO v_id;
  v_l := v_l || v_id;

  INSERT INTO public.lessons (topic_id, title, slug, summary, content_md, estimated_minutes, xp_reward, order_index, is_published, is_key_lesson)
  VALUES (
    v_11f,
    'Bài 3. SQL định nghĩa dữ liệu: Tạo CSDL, Tạo bảng có Khóa chính – Khóa ngoài, Thay đổi cấu trúc bảng',
    'bai-3-sql-tao-csdl-tao-bang-khoa-chinh-khoa-ngoai-sua-cau-truc',
    'Ngôn ngữ SQL và 3 nhóm lệnh DDL, DML, DCL; kiểu dữ liệu thường dùng; CREATE DATABASE, CREATE TABLE với PRIMARY KEY, FOREIGN KEY, NOT NULL, UNIQUE, CHECK, DEFAULT; ALTER TABLE thêm, sửa, xóa cột và khóa; DROP TABLE.',
    $MD$## 🎯 Mục tiêu bài học
- Biết **SQL** gồm 3 nhóm lệnh **DDL – DML – DCL**.
- Viết được lệnh **tạo CSDL** và **tạo bảng** có **khóa chính**, **khóa ngoài** và các ràng buộc.
- Viết được lệnh **thay đổi cấu trúc bảng** (`ALTER TABLE`) và xóa bảng (`DROP TABLE`).

> Các ví dụ dùng cú pháp **MySQL** (dùng với HeidiSQL như trong sách giáo khoa).

## 📊 1. Ngôn ngữ SQL và 3 nhóm lệnh
**SQL** (Structured Query Language) là ngôn ngữ chuẩn để làm việc với CSDL quan hệ.
| Nhóm | Tên đầy đủ | Lệnh | Tác động lên |
| :--- | :--- | :--- | :--- |
| **DDL** | Ngôn ngữ định nghĩa dữ liệu | `CREATE`, `ALTER`, `DROP` | **Cấu trúc**: CSDL, bảng, cột, khóa |
| **DML** | Ngôn ngữ thao tác dữ liệu | `INSERT`, `UPDATE`, `DELETE`, `SELECT` | **Dữ liệu**: các bản ghi |
| **DCL** | Ngôn ngữ kiểm soát dữ liệu | `GRANT`, `REVOKE` | **Quyền** truy cập |

## 🧱 2. Kiểu dữ liệu thường dùng
| Kiểu | Ý nghĩa | Ví dụ |
| :--- | :--- | :--- |
| `INT` | Số nguyên | Sĩ số, số lượng |
| `FLOAT`, `DECIMAL(4,2)` | Số thực (`DECIMAL(4,2)`: tối đa 4 chữ số, 2 chữ số thập phân) | Điểm `8.75` |
| `CHAR(n)` | Xâu **độ dài cố định** n kí tự | Mã lớp `CHAR(4)` |
| `VARCHAR(n)` | Xâu **độ dài thay đổi**, tối đa n kí tự | Họ tên `VARCHAR(50)` |
| `DATE` | Ngày, dạng `'YYYY-MM-DD'` | `'2008-03-15'` |
| `BOOLEAN` | Đúng/Sai (`TRUE`/`FALSE`) | Đã trả sách |

## 🗄️ 3. Tạo cơ sở dữ liệu
```sql
CREATE DATABASE QuanLiHocTap;   -- tạo CSDL mới
USE QuanLiHocTap;               -- chọn CSDL để làm việc
DROP DATABASE QuanLiHocTap;     -- xóa cả CSDL (mất toàn bộ bảng và dữ liệu!)
```

## 🔑 4. Tạo bảng có khóa chính
**Cú pháp:**
```sql
CREATE TABLE TenBang (
  TenCot1 KieuDuLieu [Ràng buộc],
  TenCot2 KieuDuLieu [Ràng buộc],
  ...
  PRIMARY KEY (CotKhoa)
);
```
| Ràng buộc | Ý nghĩa |
| :--- | :--- |
| `PRIMARY KEY` | Khóa chính: không trùng, không NULL |
| `NOT NULL` | Không được bỏ trống |
| `UNIQUE` | Không được trùng (nhưng không phải khóa chính) |
| `DEFAULT giá_trị` | Giá trị mặc định khi không nhập |
| `CHECK (điều kiện)` | Giá trị phải thỏa điều kiện |
| `AUTO_INCREMENT` | Số nguyên tự tăng (MySQL) |

```sql
-- Cách 1: khai báo khóa chính ngay sau cột
CREATE TABLE LOP (
  MaLop  CHAR(4)     PRIMARY KEY,
  TenLop VARCHAR(20) NOT NULL,
  SiSo   INT         DEFAULT 0 CHECK (SiSo >= 0)
);

-- Cách 2: khai báo khóa chính ở cuối (bắt buộc dùng cách này với khóa ghép)
CREATE TABLE MONHOC (
  MaMon  VARCHAR(6),
  TenMon VARCHAR(30) NOT NULL UNIQUE,
  PRIMARY KEY (MaMon)
);
```

## 🔗 5. Tạo bảng có khóa ngoài
**Cú pháp:** `FOREIGN KEY (CotKhoaNgoai) REFERENCES BangCha(CotKhoaChinh)`
```sql
CREATE TABLE HOCSINH (
  MaHS     CHAR(5)     PRIMARY KEY,
  HoTen    VARCHAR(50) NOT NULL,
  NgaySinh DATE,
  MaLop    CHAR(4),
  FOREIGN KEY (MaLop) REFERENCES LOP(MaLop)
);

-- Khóa chính ghép (MaHS, MaMon) và 2 khóa ngoài
CREATE TABLE DIEM (
  MaHS  CHAR(5),
  MaMon VARCHAR(6),
  Diem  DECIMAL(4,2) CHECK (Diem BETWEEN 0 AND 10),
  PRIMARY KEY (MaHS, MaMon),
  FOREIGN KEY (MaHS)  REFERENCES HOCSINH(MaHS),
  FOREIGN KEY (MaMon) REFERENCES MONHOC(MaMon)
);
```
**Thứ tự tạo bảng:** tạo **bảng cha trước** (`LOP`, `MONHOC`), rồi mới tạo **bảng con** (`HOCSINH`, rồi `DIEM`). Tạo `HOCSINH` khi chưa có `LOP` sẽ báo lỗi vì khóa ngoài tham chiếu tới bảng chưa tồn tại.

## 🔧 6. Thay đổi cấu trúc bảng: `ALTER TABLE`
| Mục đích | Câu lệnh (MySQL) |
| :--- | :--- |
| Thêm cột | `ALTER TABLE HOCSINH ADD SoDT VARCHAR(11);` |
| Sửa kiểu dữ liệu của cột | `ALTER TABLE HOCSINH MODIFY HoTen VARCHAR(80) NOT NULL;` |
| Đổi tên cột | `ALTER TABLE HOCSINH RENAME COLUMN SoDT TO DienThoai;` |
| Xóa cột | `ALTER TABLE HOCSINH DROP COLUMN DienThoai;` |
| Thêm khóa chính | `ALTER TABLE MONHOC ADD PRIMARY KEY (MaMon);` |
| Thêm khóa ngoài | `ALTER TABLE HOCSINH ADD CONSTRAINT fk_hs_lop FOREIGN KEY (MaLop) REFERENCES LOP(MaLop);` |
| Xóa khóa ngoài | `ALTER TABLE HOCSINH DROP FOREIGN KEY fk_hs_lop;` |
| Đổi tên bảng | `ALTER TABLE HOCSINH RENAME TO HOC_SINH;` |

**Xóa bảng:** `DROP TABLE DIEM;` → xóa **cả cấu trúc lẫn dữ liệu**. Muốn xóa bảng cha thì phải xóa bảng con (hoặc khóa ngoài) trước.

## 🛠️ Thực hành: đọc hiểu đoạn lệnh tạo CSDL Thư viện
```sql
CREATE DATABASE ThuVien;
USE ThuVien;
CREATE TABLE SACH (
  MaSach  CHAR(4) PRIMARY KEY,
  TenSach VARCHAR(100) NOT NULL,
  DonGia  INT CHECK (DonGia > 0)
);
CREATE TABLE BANDOC (
  MaBD  CHAR(5) PRIMARY KEY,
  HoTen VARCHAR(50) NOT NULL,
  Lop   CHAR(4)
);
CREATE TABLE MUONSACH (
  MaPhieu  INT AUTO_INCREMENT PRIMARY KEY,
  MaBD     CHAR(5) NOT NULL,
  MaSach   CHAR(4) NOT NULL,
  NgayMuon DATE,
  DaTra    BOOLEAN DEFAULT FALSE,
  FOREIGN KEY (MaBD)   REFERENCES BANDOC(MaBD),
  FOREIGN KEY (MaSach) REFERENCES SACH(MaSach)
);
ALTER TABLE SACH ADD TacGia VARCHAR(50);
```
- CSDL có **3 bảng**; `MUONSACH` có **2 khóa ngoài**; `MaPhieu` tự tăng.
- Câu lệnh cuối **thêm cột** `TacGia` vào bảng `SACH` – dữ liệu cũ vẫn giữ nguyên, cột mới nhận giá trị `NULL`.

## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️** `ALTER TABLE` thay đổi **cấu trúc**, không dùng để sửa **dữ liệu** (sửa dữ liệu dùng `UPDATE`).
- **⚠️** `DROP TABLE` xóa **cả bảng**; `DELETE FROM` chỉ xóa **bản ghi**, bảng vẫn còn.
- **⚠️** Khóa chính ghép phải viết `PRIMARY KEY (MaHS, MaMon)`; viết `PRIMARY KEY` sau từng cột là **sai** (tạo 2 khóa chính).
- **⚠️** Kiểu của khóa ngoài phải **khớp** kiểu khóa chính được tham chiếu (`CHAR(4)` với `CHAR(4)`).
- **⚠️** `VARCHAR(50)` là **tối đa** 50 kí tự, không phải luôn chiếm 50 kí tự (đó là `CHAR(50)`).

## ⚡ Ghi nhớ trong 30 giây
1. **DDL** = `CREATE / ALTER / DROP` → cấu trúc.
2. Khóa chính: `PRIMARY KEY`; khóa ngoài: `FOREIGN KEY (...) REFERENCES Cha(...)`.
3. Tạo **cha trước, con sau**; xóa **con trước, cha sau**.
4. `ALTER TABLE ... ADD / MODIFY / DROP COLUMN / ADD CONSTRAINT`.$MD$,
    18, 35, 3, true, true
  )
  ON CONFLICT (slug) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    title = EXCLUDED.title,
    summary = EXCLUDED.summary,
    content_md = EXCLUDED.content_md,
    estimated_minutes = EXCLUDED.estimated_minutes,
    xp_reward = EXCLUDED.xp_reward,
    order_index = EXCLUDED.order_index,
    is_published = true,
    is_key_lesson = true
  RETURNING id INTO v_id;
  v_l := v_l || v_id;

  INSERT INTO public.lessons (topic_id, title, slug, summary, content_md, estimated_minutes, xp_reward, order_index, is_published, is_key_lesson)
  VALUES (
    v_11f,
    'Bài 4. SQL cập nhật dữ liệu: Thêm, Sửa, Xóa bản ghi (INSERT, UPDATE, DELETE)',
    'bai-4-sql-cap-nhat-du-lieu-insert-update-delete',
    'Thêm bản ghi bằng INSERT INTO ... VALUES; sửa dữ liệu bằng UPDATE ... SET ... WHERE; xóa bản ghi bằng DELETE FROM ... WHERE; ảnh hưởng của khóa chính, khóa ngoài và ràng buộc khi cập nhật.',
    $MD$## 🎯 Mục tiêu bài học
- Viết đúng lệnh **thêm** (`INSERT`), **sửa** (`UPDATE`), **xóa** (`DELETE`) bản ghi.
- Dự đoán được khi nào hệ QTCSDL **từ chối** lệnh vì vi phạm khóa chính, khóa ngoài, ràng buộc.

## ➕ 1. Thêm bản ghi: `INSERT INTO`
```sql
-- Liệt kê tên cột (khuyên dùng): giá trị khớp đúng thứ tự cột đã liệt kê
INSERT INTO LOP (MaLop, TenLop, SiSo) VALUES ('12A1', 'Lớp 12A1', 42);

-- Không liệt kê cột: phải nhập đủ giá trị cho MỌI cột, đúng thứ tự khi tạo bảng
INSERT INTO LOP VALUES ('12A2', 'Lớp 12A2', 40);

-- Thêm nhiều bản ghi cùng lúc
INSERT INTO HOCSINH (MaHS, HoTen, NgaySinh, MaLop) VALUES
  ('HS001', 'Nguyễn Văn An', '2008-03-15', '12A1'),
  ('HS002', 'Trần Thị Bình', '2008-11-02', '12A2');
```
- Xâu và ngày đặt trong **nháy đơn** `'...'`; số **không** đặt trong nháy.
- Cột không được nhập sẽ nhận giá trị `DEFAULT` (nếu có) hoặc `NULL`.

## ✏️ 2. Sửa dữ liệu: `UPDATE ... SET ... WHERE`
```sql
-- Chuyển học sinh HS002 sang lớp 12A1
UPDATE HOCSINH SET MaLop = '12A1' WHERE MaHS = 'HS002';

-- Sửa nhiều cột cùng lúc
UPDATE LOP SET TenLop = 'Lớp 12A1 (chuyên Tin)', SiSo = 43 WHERE MaLop = '12A1';

-- Cộng 0.5 điểm cho mọi bài môn Tin dưới 5 điểm
UPDATE DIEM SET Diem = Diem + 0.5 WHERE MaMon = 'TIN' AND Diem < 5;
```

## 🗑️ 3. Xóa bản ghi: `DELETE FROM ... WHERE`
```sql
-- Xóa điểm môn Tin của học sinh HS001
DELETE FROM DIEM WHERE MaHS = 'HS001' AND MaMon = 'TIN';

-- Xóa tất cả học sinh lớp 12A9 (bảng HOCSINH vẫn còn)
DELETE FROM HOCSINH WHERE MaLop = '12A9';
```
> ❗ **Thiếu `WHERE`** thì `UPDATE` sửa **toàn bộ** bản ghi và `DELETE` xóa **toàn bộ** bản ghi của bảng!

## 🛡️ 4. Khi nào hệ QTCSDL từ chối lệnh cập nhật?
| Tình huống | Kết quả | Lí do |
| :--- | :--- | :--- |
| `INSERT` học sinh có `MaHS = 'HS001'` đã tồn tại | **Từ chối** | Trùng **khóa chính** |
| `INSERT` học sinh với `MaLop = '12A9'` mà bảng `LOP` chưa có `12A9` | **Từ chối** | Vi phạm **toàn vẹn tham chiếu** |
| `DELETE` lớp `12A1` khi còn học sinh thuộc lớp đó | **Từ chối** (mặc định) | Bản ghi cha đang được bảng con tham chiếu |
| `INSERT` điểm `11` khi có `CHECK (Diem BETWEEN 0 AND 10)` | **Từ chối** | Vi phạm **ràng buộc miền giá trị** |
| `INSERT` thiếu `HoTen` khi cột này `NOT NULL` | **Từ chối** | Cột bắt buộc nhập |

**Thứ tự đúng:** thêm dữ liệu **bảng cha trước** (`LOP`) rồi đến **bảng con** (`HOCSINH`); xóa thì **con trước, cha sau**.

## 🛠️ Thực hành: dự đoán bảng sau khi chạy lệnh
Bảng `SACH` ban đầu:
| MaSach | TenSach | DonGia |
| :--- | :--- | :---: |
| `S01` | Tin học 11 | 25000 |
| `S02` | Python cơ bản | 60000 |
| `S03` | SQL nhập môn | 70000 |

```sql
UPDATE SACH SET DonGia = DonGia * 0.9 WHERE DonGia > 50000;
DELETE FROM SACH WHERE MaSach = 'S01';
INSERT INTO SACH (MaSach, TenSach, DonGia) VALUES ('S04', 'Mạng máy tính', 45000);
```
Kết quả:
| MaSach | TenSach | DonGia |
| :--- | :--- | :---: |
| `S02` | Python cơ bản | 54000 |
| `S03` | SQL nhập môn | 63000 |
| `S04` | Mạng máy tính | 45000 |

## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️** `UPDATE` / `DELETE` **không có `WHERE`** → tác động lên **mọi** bản ghi.
- **⚠️** `DELETE FROM SACH` (xóa hết bản ghi, **bảng còn**) khác `DROP TABLE SACH` (xóa **cả bảng**).
- **⚠️** Viết `UPDATE SACH DonGia = 0` (thiếu `SET`) hay `DELETE SACH WHERE ...` (thiếu `FROM`) là **sai cú pháp** chuẩn.
- **⚠️** `INSERT` không liệt kê cột thì số giá trị phải **bằng đúng** số cột của bảng.

## ⚡ Ghi nhớ trong 30 giây
1. `INSERT INTO Bang (cot, ...) VALUES (...);`
2. `UPDATE Bang SET cot = giá_trị WHERE điều_kiện;`
3. `DELETE FROM Bang WHERE điều_kiện;`
4. Cha trước khi thêm · Con trước khi xóa · Luôn kiểm tra `WHERE`.$MD$,
    12, 25, 4, true, true
  )
  ON CONFLICT (slug) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    title = EXCLUDED.title,
    summary = EXCLUDED.summary,
    content_md = EXCLUDED.content_md,
    estimated_minutes = EXCLUDED.estimated_minutes,
    xp_reward = EXCLUDED.xp_reward,
    order_index = EXCLUDED.order_index,
    is_published = true,
    is_key_lesson = true
  RETURNING id INTO v_id;
  v_l := v_l || v_id;

  INSERT INTO public.lessons (topic_id, title, slug, summary, content_md, estimated_minutes, xp_reward, order_index, is_published, is_key_lesson)
  VALUES (
    v_11f,
    'Bài 5. SQL truy xuất dữ liệu: SELECT, WHERE, ORDER BY, JOIN và thống kê GROUP BY',
    'bai-2-ngon-ngu-truy-van-sql-co-ban',
    'Câu lệnh SELECT: chọn cột, lọc bằng WHERE (so sánh, AND/OR/NOT, BETWEEN, IN, LIKE, IS NULL), DISTINCT, ORDER BY, kết nối bảng bằng INNER JOIN ... ON, hàm thống kê COUNT, SUM, AVG, MAX, MIN với GROUP BY và HAVING.',
    $MD$## 🎯 Mục tiêu bài học
- Viết và đọc hiểu câu lệnh `SELECT ... FROM ... WHERE ... ORDER BY`.
- Kết nối nhiều bảng bằng `INNER JOIN ... ON` qua cặp khóa chính – khóa ngoài.
- Thống kê dữ liệu với `COUNT`, `SUM`, `AVG`, `MAX`, `MIN`, `GROUP BY`, `HAVING`.

## 🗺️ 1. Cấu trúc câu lệnh SELECT
```sql
SELECT [DISTINCT] cột1, cột2, ...      -- lấy những cột nào
FROM Bang1 [INNER JOIN Bang2 ON ...]   -- từ bảng nào
WHERE điều_kiện_lọc_bản_ghi            -- lọc từng bản ghi
GROUP BY cột_nhóm                      -- gom nhóm để thống kê
HAVING điều_kiện_lọc_nhóm              -- lọc các nhóm
ORDER BY cột [ASC | DESC];             -- sắp xếp kết quả
```
```text
Thứ tự máy thực hiện: FROM/JOIN → WHERE → GROUP BY → HAVING → SELECT → ORDER BY
```

## 🔎 2. Lọc dữ liệu với WHERE
| Phép | Ví dụ | Ý nghĩa |
| :--- | :--- | :--- |
| `=`, `<>`, `>`, `>=`, `<`, `<=` | `Diem >= 8` | So sánh (`<>` là khác) |
| `AND`, `OR`, `NOT` | `MaLop = '12A1' AND Diem >= 8` | Kết hợp điều kiện |
| `BETWEEN a AND b` | `Diem BETWEEN 5 AND 8` | Từ a đến b, **gồm cả a và b** |
| `IN (...)` | `MaLop IN ('12A1', '12A2')` | Thuộc danh sách |
| `LIKE` | `HoTen LIKE 'Nguyễn%'` | `%` thay **nhiều** kí tự, `_` thay **đúng 1** kí tự |
| `IS NULL` / `IS NOT NULL` | `SoDT IS NULL` | Kiểm tra rỗng (**không** viết `= NULL`) |

```sql
SELECT * FROM HOCSINH;                                     -- lấy mọi cột, mọi bản ghi
SELECT HoTen, NgaySinh FROM HOCSINH WHERE MaLop = '12A1';  -- chọn cột + lọc
SELECT DISTINCT MaLop FROM HOCSINH;                        -- danh sách lớp, không lặp
SELECT HoTen FROM HOCSINH WHERE HoTen LIKE '_ê%';          -- kí tự thứ 2 là "ê"
SELECT MaHS, Diem FROM DIEM WHERE MaMon = 'TIN' ORDER BY Diem DESC, MaHS ASC;
```

## 🔗 3. Kết nối nhiều bảng: INNER JOIN ... ON
```sql
-- Họ tên, tên lớp và điểm Tin từ 8 trở lên, điểm giảm dần
SELECT hs.HoTen, l.TenLop, d.Diem
FROM HOCSINH AS hs
INNER JOIN LOP  AS l ON hs.MaLop = l.MaLop     -- khóa ngoài = khóa chính
INNER JOIN DIEM AS d ON hs.MaHS  = d.MaHS
WHERE d.MaMon = 'TIN' AND d.Diem >= 8
ORDER BY d.Diem DESC;
```
- `INNER JOIN` chỉ giữ những cặp bản ghi **khớp** điều kiện `ON`.
- Cột trùng tên ở 2 bảng phải ghi rõ **tên bảng (hoặc bí danh)** phía trước: `hs.MaHS`.

## 📊 4. Thống kê: hàm gộp, GROUP BY, HAVING
| Hàm | Ý nghĩa |
| :--- | :--- |
| `COUNT(*)` | Đếm số bản ghi |
| `SUM(cot)` | Tổng |
| `AVG(cot)` | Trung bình |
| `MAX(cot)`, `MIN(cot)` | Lớn nhất, nhỏ nhất |

```sql
-- Sĩ số thực tế của từng lớp
SELECT MaLop, COUNT(*) AS SoHS FROM HOCSINH GROUP BY MaLop;

-- Điểm trung bình môn Tin của từng lớp, chỉ lấy lớp có điểm TB từ 7 trở lên
SELECT hs.MaLop, AVG(d.Diem) AS DiemTB
FROM HOCSINH AS hs
INNER JOIN DIEM AS d ON hs.MaHS = d.MaHS
WHERE d.MaMon = 'TIN'
GROUP BY hs.MaLop
HAVING AVG(d.Diem) >= 7
ORDER BY DiemTB DESC;
```
- `WHERE` lọc **bản ghi trước khi** gom nhóm; `HAVING` lọc **nhóm sau khi** gom.

## 🛠️ Thực hành: dự đoán kết quả truy vấn
Bảng `DIEM`:
| MaHS | MaMon | Diem |
| :--- | :--- | :---: |
| HS01 | TIN | 9.0 |
| HS02 | TIN | 6.5 |
| HS03 | TIN | 8.0 |
| HS01 | TOAN | 7.5 |

| Truy vấn | Kết quả |
| :--- | :--- |
| `SELECT COUNT(*) FROM DIEM WHERE MaMon = 'TIN';` | `3` |
| `SELECT MAX(Diem) FROM DIEM WHERE MaMon = 'TIN';` | `9.0` |
| `SELECT MaHS FROM DIEM WHERE Diem BETWEEN 6.5 AND 8 ORDER BY Diem;` | `HS02`, `HS01`, `HS03` |
| `SELECT MaMon, COUNT(*) FROM DIEM GROUP BY MaMon HAVING COUNT(*) > 1;` | `TIN | 3` |

## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️** `INNER JOIN` **thiếu `ON`** → sai (hoặc ghép mọi cặp bản ghi).
- **⚠️** `ORDER BY` mặc định là **`ASC` (tăng dần)**; `DESC` mới là giảm dần.
- **⚠️** `= NULL` sai, phải dùng `IS NULL`.
- **⚠️** Điều kiện trên hàm gộp (`AVG(Diem) >= 7`) phải đặt ở **`HAVING`**, không đặt ở `WHERE`.
- **⚠️** `BETWEEN 6.5 AND 8` **gồm cả** 6.5 và 8.

## ⚡ Ghi nhớ trong 30 giây
1. `SELECT` cột `FROM` bảng `WHERE` lọc `ORDER BY` sắp xếp.
2. Nối bảng: `FROM A INNER JOIN B ON A.khoa = B.khoa`.
3. Thống kê: `COUNT/SUM/AVG/MAX/MIN` + `GROUP BY`; lọc nhóm bằng `HAVING`.
4. `LIKE`: `%` nhiều kí tự, `_` một kí tự; rỗng dùng `IS NULL`.$MD$,
    18, 35, 5, true, true
  )
  ON CONFLICT (slug) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    title = EXCLUDED.title,
    summary = EXCLUDED.summary,
    content_md = EXCLUDED.content_md,
    estimated_minutes = EXCLUDED.estimated_minutes,
    xp_reward = EXCLUDED.xp_reward,
    order_index = EXCLUDED.order_index,
    is_published = true,
    is_key_lesson = true
  RETURNING id INTO v_id;
  v_l := v_l || v_id;

  INSERT INTO public.lessons (topic_id, title, slug, summary, content_md, estimated_minutes, xp_reward, order_index, is_published, is_key_lesson)
  VALUES (
    v_11f,
    'Bài 6. Phân quyền và Bảo mật dữ liệu: Tài khoản, GRANT, REVOKE và Sao lưu',
    'bai-2-he-qtcsdl-kien-truc-va-bao-mat-csdl',
    'Tài khoản người dùng trong hệ QTCSDL; các quyền SELECT, INSERT, UPDATE, DELETE, ALL PRIVILEGES; cấp quyền GRANT, thu hồi quyền REVOKE; nguyên tắc đặc quyền tối thiểu; các biện pháp bảo mật khác: xác thực, mã hóa, nhật kí, sao lưu và phục hồi.',
    $MD$## 🎯 Mục tiêu bài học
- Hiểu vì sao phải **phân quyền** người dùng trong CSDL.
- Viết và đọc hiểu lệnh **cấp quyền `GRANT`** và **thu hồi quyền `REVOKE`** (nhóm lệnh **DCL**).
- Nêu được các biện pháp **bảo mật, an toàn** dữ liệu khác.

## 👥 1. Tài khoản và quyền trong hệ QTCSDL
- Mỗi người dùng đăng nhập hệ QTCSDL bằng một **tài khoản** (tên + mật khẩu).
- Mỗi tài khoản chỉ được làm những việc **được cấp quyền**.

```sql
-- Tạo tài khoản (MySQL): tên 'gv_tin', chỉ đăng nhập từ máy chủ
CREATE USER 'gv_tin'@'localhost' IDENTIFIED BY 'MatKhauManh#2025';
CREATE USER 'hs_tracuu'@'localhost' IDENTIFIED BY 'TraCuu#2025';
```

| Quyền | Cho phép |
| :--- | :--- |
| `SELECT` | Xem (truy xuất) dữ liệu |
| `INSERT` | Thêm bản ghi |
| `UPDATE` | Sửa dữ liệu |
| `DELETE` | Xóa bản ghi |
| `ALL PRIVILEGES` | Mọi quyền trên đối tượng |

## ✅ 2. Cấp quyền: GRANT
**Cú pháp:** `GRANT danh_sách_quyền ON đối_tượng TO người_dùng;`
```sql
-- Học sinh chỉ được XEM bảng điểm
GRANT SELECT ON QuanLiHocTap.DIEM TO 'hs_tracuu'@'localhost';

-- Giáo viên được xem, thêm, sửa điểm
GRANT SELECT, INSERT, UPDATE ON QuanLiHocTap.DIEM TO 'gv_tin'@'localhost';

-- Quản trị viên có mọi quyền trên cả CSDL (dấu * = mọi bảng)
GRANT ALL PRIVILEGES ON QuanLiHocTap.* TO 'admin_csdl'@'localhost';
```
- Thêm `WITH GRANT OPTION` để người được cấp có thể **cấp tiếp** quyền đó cho người khác.

## ⛔ 3. Thu hồi quyền: REVOKE
**Cú pháp:** `REVOKE danh_sách_quyền ON đối_tượng FROM người_dùng;`
```sql
-- Thu hồi quyền sửa điểm của giáo viên (vẫn còn SELECT, INSERT)
REVOKE UPDATE ON QuanLiHocTap.DIEM FROM 'gv_tin'@'localhost';

-- Xem các quyền hiện có của một tài khoản
SHOW GRANTS FOR 'gv_tin'@'localhost';
```
> Ghi nhớ: **GRANT ... TO** (cấp **cho**) · **REVOKE ... FROM** (thu hồi **từ**).

## 🧭 4. Nguyên tắc phân quyền
- **Đặc quyền tối thiểu:** chỉ cấp **vừa đủ** quyền cần cho công việc.
- Phân quyền **theo vai trò**: học sinh (xem), giáo viên (xem, nhập, sửa điểm môn mình), quản trị (toàn quyền).
- Có thể gom quyền vào **vai trò (role)** rồi gán vai trò cho nhiều người (MySQL 8):
```sql
CREATE ROLE 'giao_vien';
GRANT SELECT, INSERT, UPDATE ON QuanLiHocTap.DIEM TO 'giao_vien';
GRANT 'giao_vien' TO 'gv_tin'@'localhost';
```

## 🔒 5. Các biện pháp bảo mật, an toàn khác
| Biện pháp | Mục đích |
| :--- | :--- |
| **Xác thực** (mật khẩu mạnh, xác thực 2 lớp) | Chỉ đúng người mới đăng nhập được |
| **Mã hóa dữ liệu** | Dữ liệu bị đánh cắp cũng không đọc được |
| **Ghi nhật kí (log)** | Lưu vết ai đã làm gì, khi nào → phát hiện truy cập trái phép |
| **Sao lưu định kì (backup) & phục hồi (restore)** | Khôi phục dữ liệu khi hỏng thiết bị, bị mã độc, xóa nhầm |
| **Chính sách & ý thức người dùng** | Không chia sẻ tài khoản, đăng xuất sau khi dùng |

## 🛠️ Thực hành: tình huống phân quyền
Trường có bảng `DIEM`. Yêu cầu: tài khoản `hs_tracuu` chỉ được xem; tài khoản `gv_tin` được xem và nhập điểm nhưng không được xóa.
```sql
GRANT SELECT ON QuanLiHocTap.DIEM TO 'hs_tracuu'@'localhost';
GRANT SELECT, INSERT, UPDATE ON QuanLiHocTap.DIEM TO 'gv_tin'@'localhost';
```
- Nếu `hs_tracuu` chạy `UPDATE DIEM SET Diem = 10 ...` → hệ QTCSDL **từ chối** vì không có quyền `UPDATE`.
- Lỡ cấp nhầm quyền `DELETE` cho `gv_tin` → sửa bằng `REVOKE DELETE ON QuanLiHocTap.DIEM FROM 'gv_tin'@'localhost';`

## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️** `GRANT`, `REVOKE` thuộc nhóm **DCL**, không phải DDL hay DML.
- **⚠️** Viết `REVOKE ... TO` là **sai**; đúng là `REVOKE ... FROM`.
- **⚠️** Có quyền `SELECT` **không** có nghĩa là được sửa dữ liệu.
- **⚠️** Sao lưu dữ liệu **cùng một ổ đĩa** với dữ liệu gốc không an toàn; nên lưu **nơi khác** (ổ khác, đám mây).

## ⚡ Ghi nhớ trong 30 giây
1. **GRANT quyền ON bảng TO người_dùng** · **REVOKE quyền ON bảng FROM người_dùng**.
2. Quyền: `SELECT – INSERT – UPDATE – DELETE – ALL PRIVILEGES`.
3. Nguyên tắc **đặc quyền tối thiểu**, phân quyền theo vai trò.
4. Bảo mật: **Xác thực – Phân quyền – Mã hóa – Nhật kí – Sao lưu**.$MD$,
    14, 30, 6, true, true
  )
  ON CONFLICT (slug) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    title = EXCLUDED.title,
    summary = EXCLUDED.summary,
    content_md = EXCLUDED.content_md,
    estimated_minutes = EXCLUDED.estimated_minutes,
    xp_reward = EXCLUDED.xp_reward,
    order_index = EXCLUDED.order_index,
    is_published = true,
    is_key_lesson = true
  RETURNING id INTO v_id;
  v_l := v_l || v_id;

  -- Bài khác (nếu giáo viên đã tự thêm) xếp sau 6 bài chuẩn, giữ thứ tự cũ
  UPDATE public.lessons
  SET order_index = 10 + order_index
  WHERE topic_id = v_11f AND slug NOT IN ('bai-4-khai-niem-nen-tang-csdl-khoa-truy-van-loc','bai-1-csdl-quan-he-khoa-va-sql-co-ban','bai-3-sql-tao-csdl-tao-bang-khoa-chinh-khoa-ngoai-sua-cau-truc','bai-4-sql-cap-nhat-du-lieu-insert-update-delete','bai-2-ngon-ngu-truy-van-sql-co-ban','bai-2-he-qtcsdl-kien-truc-va-bao-mat-csdl') AND order_index < 10;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
  VALUES ('6f0a1c3e-1a11-4b6e-9c01-0019a0000301', v_11f, v_l[3], 'mcq', 'biet', 'common', $QMD$Trong SQL, câu lệnh nào dùng để **thay đổi cấu trúc** của một bảng đã có (thêm cột, sửa kiểu dữ liệu, thêm khóa)?$QMD$, '[{"key": "A", "text": "UPDATE"}, {"key": "B", "text": "ALTER TABLE"}, {"key": "C", "text": "INSERT INTO"}, {"key": "D", "text": "CREATE DATABASE"}]'::jsonb, true, true)
  ON CONFLICT (id) DO NOTHING;
  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('6f0a1c3e-1a11-4b6e-9c01-0019a0000301', '{"answer": "B"}'::jsonb, $EXP$`ALTER TABLE` (nhóm DDL) thay đổi **cấu trúc** bảng; `UPDATE` chỉ sửa **dữ liệu** trong bảng.$EXP$)
  ON CONFLICT (question_id) DO NOTHING;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
  VALUES ('6f0a1c3e-1a11-4b6e-9c01-0019a0000302', v_11f, v_l[3], 'true_false_group', 'hieu', 'common', $QMD$Cho đoạn lệnh SQL:
```sql
CREATE TABLE DIEM (
  MaHS  CHAR(5),
  MaMon VARCHAR(6),
  Diem  DECIMAL(4,2),
  PRIMARY KEY (MaHS, MaMon),
  FOREIGN KEY (MaHS) REFERENCES HOCSINH(MaHS)
);
```$QMD$, '[{"key": "a", "text": "Bảng DIEM có khóa chính ghép gồm hai trường MaHS và MaMon."}, {"key": "b", "text": "Trường MaHS vừa thuộc khóa chính vừa là khóa ngoài tham chiếu bảng HOCSINH."}, {"key": "c", "text": "Có thể tạo bảng DIEM trước khi tạo bảng HOCSINH mà không gặp lỗi."}, {"key": "d", "text": "Hai bản ghi có cùng MaHS nhưng khác MaMon vẫn được lưu trong bảng DIEM."}]'::jsonb, true, true)
  ON CONFLICT (id) DO NOTHING;
  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('6f0a1c3e-1a11-4b6e-9c01-0019a0000302', '{"a": true, "b": true, "c": false, "d": true}'::jsonb, $EXP$- **a, b, d) Đúng.** Khóa chính ghép `(MaHS, MaMon)` chỉ cấm trùng **cả cặp** giá trị.
- **c) Sai:** bảng con có khóa ngoài phải tạo **sau** bảng cha `HOCSINH`.$EXP$)
  ON CONFLICT (question_id) DO NOTHING;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
  VALUES ('6f0a1c3e-1a11-4b6e-9c01-0019a0000401', v_11f, v_l[4], 'mcq', 'biet', 'common', $QMD$Câu lệnh nào **sửa** giá trị cột `SiSo` thành 43 cho lớp có `MaLop = '12A1'`?$QMD$, '[{"key": "A", "text": "UPDATE LOP SET SiSo = 43 WHERE MaLop = ''12A1'';"}, {"key": "B", "text": "ALTER TABLE LOP SiSo = 43 WHERE MaLop = ''12A1'';"}, {"key": "C", "text": "INSERT INTO LOP (SiSo) VALUES (43);"}, {"key": "D", "text": "UPDATE LOP SET SiSo = 43;"}]'::jsonb, true, true)
  ON CONFLICT (id) DO NOTHING;
  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('6f0a1c3e-1a11-4b6e-9c01-0019a0000401', '{"answer": "A"}'::jsonb, $EXP$`UPDATE ... SET ... WHERE` sửa dữ liệu của bản ghi thỏa điều kiện. Phương án D thiếu `WHERE` nên sửa sĩ số của **mọi** lớp.$EXP$)
  ON CONFLICT (question_id) DO NOTHING;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
  VALUES ('6f0a1c3e-1a11-4b6e-9c01-0019a0000402', v_11f, v_l[4], 'mcq', 'hieu', 'common', $QMD$Bảng `HOCSINH` có khóa ngoài `MaLop` tham chiếu `LOP(MaLop)`; bảng `LOP` chỉ có `12A1`, `12A2`. Lệnh nào bị hệ QTCSDL **từ chối**?$QMD$, '[{"key": "A", "text": "INSERT INTO HOCSINH (MaHS, HoTen, MaLop) VALUES (''HS09'', ''Lê Na'', ''12A2'');"}, {"key": "B", "text": "INSERT INTO HOCSINH (MaHS, HoTen, MaLop) VALUES (''HS10'', ''Mai Anh'', ''12A9'');"}, {"key": "C", "text": "UPDATE HOCSINH SET HoTen = ''Lê Thu Na'' WHERE MaHS = ''HS09'';"}, {"key": "D", "text": "DELETE FROM HOCSINH WHERE MaHS = ''HS09'';"}]'::jsonb, true, true)
  ON CONFLICT (id) DO NOTHING;
  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('6f0a1c3e-1a11-4b6e-9c01-0019a0000402', '{"answer": "B"}'::jsonb, $EXP$Lớp `12A9` không có trong bảng `LOP` nên lệnh B vi phạm **toàn vẹn tham chiếu** và bị từ chối.$EXP$)
  ON CONFLICT (question_id) DO NOTHING;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
  VALUES ('6f0a1c3e-1a11-4b6e-9c01-0019a0000601', v_11f, v_l[6], 'mcq', 'biet', 'common', $QMD$Câu lệnh nào **thu hồi** quyền xóa bản ghi trên bảng `DIEM` của tài khoản `gv_tin`?$QMD$, '[{"key": "A", "text": "GRANT DELETE ON DIEM TO ''gv_tin'';"}, {"key": "B", "text": "REVOKE DELETE ON DIEM TO ''gv_tin'';"}, {"key": "C", "text": "REVOKE DELETE ON DIEM FROM ''gv_tin'';"}, {"key": "D", "text": "DELETE FROM DIEM WHERE user = ''gv_tin'';"}]'::jsonb, true, true)
  ON CONFLICT (id) DO NOTHING;
  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('6f0a1c3e-1a11-4b6e-9c01-0019a0000601', '{"answer": "C"}'::jsonb, $EXP$Thu hồi quyền dùng `REVOKE quyền ON đối_tượng FROM người_dùng`. `GRANT ... TO` là **cấp** quyền.$EXP$)
  ON CONFLICT (question_id) DO NOTHING;

  INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
  VALUES ('6f0a1c3e-1a11-4b6e-9c01-0019a0000602', v_11f, v_l[6], 'mcq', 'hieu', 'common', $QMD$Tài khoản `hs_tracuu` chỉ được cấp `GRANT SELECT ON DIEM TO 'hs_tracuu';`. Tài khoản này **thực hiện được** lệnh nào?$QMD$, '[{"key": "A", "text": "SELECT * FROM DIEM;"}, {"key": "B", "text": "UPDATE DIEM SET Diem = 10 WHERE MaHS = ''HS01'';"}, {"key": "C", "text": "DELETE FROM DIEM WHERE MaHS = ''HS01'';"}, {"key": "D", "text": "INSERT INTO DIEM VALUES (''HS01'', ''TIN'', 9);"}]'::jsonb, true, true)
  ON CONFLICT (id) DO NOTHING;
  INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
  VALUES ('6f0a1c3e-1a11-4b6e-9c01-0019a0000602', '{"answer": "A"}'::jsonb, $EXP$Quyền `SELECT` chỉ cho phép **xem** dữ liệu; các lệnh thêm, sửa, xóa đều bị từ chối.$EXP$)
  ON CONFLICT (question_id) DO NOTHING;

  -- Gắn lại bài học liên quan cho mọi câu hỏi của chủ đề (ngân hàng & kiểm tra nhanh)
  -- theo từ khóa trong nội dung + phương án. Ưu tiên từ trên xuống.
  UPDATE public.questions q
  SET lesson_id = v_l[
    CASE
      WHEN t.txt ~* '(GRANT|REVOKE|phân quyền|cấp quyền|thu hồi quyền)' AND t.txt !~* '(DDL|DML)' THEN 6
      WHEN t.txt ~* '(DDL|DML|DCL|CREATE\s+(DATABASE|TABLE)|ALTER\s+TABLE|DROP\s+(TABLE|DATABASE)|PRIMARY\s+KEY|FOREIGN\s+KEY|REFERENCES|AUTO_INCREMENT|VARCHAR|kiểu dữ liệu)' THEN 3
      WHEN t.txt ~* '(INSERT\s+INTO|DELETE\s+FROM|UPDATE\s+\w+\s+SET)' THEN 4
      WHEN t.txt ~* '(SELECT|WHERE|JOIN|ORDER\s+BY|GROUP\s+BY|HAVING|DISTINCT|LIKE|BETWEEN|IS\s+NULL|COUNT\s*\(|AVG\s*\(|SUM\s*\(|truy vấn|truy xuất)' THEN 5
      WHEN t.txt ~* '(phân tán|tập trung|hệ quản trị|hệ QTCSDL)' THEN 1
      WHEN t.txt ~* '(bảo mật|sao lưu|mã hóa|mã hoá|xác thực|nhật kí|nhật ký)' THEN 6
      WHEN t.txt ~* '(khóa|khoá|bản ghi|thuộc tính|toàn vẹn|quan hệ|liên kết)' THEN 2
      ELSE 1
    END]
  FROM (
    SELECT q2.id, q2.content_md || ' ' || q2.options::text AS txt
    FROM public.questions q2
    WHERE q2.topic_id = v_11f AND q2.is_archived = false
  ) AS t
  WHERE q.id = t.id;
END
$do$;
