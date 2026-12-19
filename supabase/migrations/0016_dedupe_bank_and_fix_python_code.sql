-- ============================================================================
-- 0016_dedupe_bank_and_fix_python_code.sql
-- 1) Lưu trữ (is_archived = true, KHÔNG xóa) 9 câu trong ngân hàng đề thi thử
--    (nguồn "Đề tham khảo TN THPT 2025 – Mã 0529") trùng với câu trong Đề thi
--    chính thức TN THPT 2025 (migration 0015). Giữ bản chính thức.
-- 2) Khôi phục xuống dòng & thụt lề cho 11 câu Python/thuật toán bị dồn thành
--    một dòng (migration 0013).
-- 3) Đổi chuỗi "\n" hiển thị nguyên văn (câu kiểm tra nhanh nạp từ 0009) thành
--    xuống dòng thật trong nội dung câu hỏi và lời giải.
-- Chạy lại nhiều lần an toàn (idempotent).
-- ============================================================================

-- 1) Lưu trữ câu trùng ---------------------------------------------------------
UPDATE public.questions q
SET is_archived = true
FROM (VALUES
  -- bản 0013 (Mã 0529)                                     -- trùng với bản chính thức 0015
  ('1251c56e-a0ae-4633-a868-97073f174977'::uuid), -- Cách ứng xử với kết quả AI    ↔ 2025 Mã 0505 Câu 2
  ('30bfe0a9-df40-4d28-af12-8cb4e93807ae'::uuid), -- Router có chức năng chính     ↔ 2025 Mã 0505 Câu 13
  ('7dd6107d-ae6a-4559-a760-6db7d9132448'::uuid), -- Hành vi không phù hợp đạo đức ↔ 2025 Mã 0505 Câu 21
  ('39580289-2b04-4112-a46e-4a0816a30cef'::uuid), -- Thuộc tính CSS cỡ chữ         ↔ 2025 Mã 0505 Câu 8
  ('1ea5967e-cbc4-4eb7-a11c-35eac6e3f39d'::uuid), -- Nghề sửa chữa, bảo trì máy    ↔ 2025 Mã 0505 Câu 4
  ('bc8c8f11-dedd-4f34-a380-265adc643e3b'::uuid), -- Quỹ đầu tư - học máy (Đ/S)    ↔ 2025 Mã 0504 Phần II Câu 3
  ('f1f70c38-7ae0-435e-a829-e5d28d441954'::uuid), -- Hàm F(A, n) sắp xếp chèn (Đ/S)↔ 2025 Mã 0504 Phần II Câu 4
  ('4e6f7f22-2a78-4097-acf8-638db836a60c'::uuid), -- while i < n, số lần lặp       ↔ 2025 Mã 0505 Câu 14
  ('421766c9-45b1-4246-a644-63474ac4a059'::uuid)  -- "TRI_TUE_NHAN_TAO", s[x]      ↔ 2025 Mã 0505 Câu 18
) AS d(id)
WHERE q.id = d.id
  AND q.content_md LIKE '%Mã 0529%';

-- 2) Khôi phục định dạng code ------------------------------------------------
UPDATE public.questions SET content_md = $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – THPT Chuyên Hạ Long

Chọn một trong hai ngôn ngữ Python hoặc C++ để tìm hiểu một hàm dưới đây:

```python
def Ham(A):
    n = len(A)
    m = A[0]
    for i in range(1, n):
        if A[i] > m:
            m = A[i]
    return m
```

Một học sinh nhận xét về hàm trên như sau:$QMD$
WHERE id = '04cb5c5a-10a6-43bc-ad62-4234ff7f973a'::uuid;

UPDATE public.questions SET content_md = $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Đà Nẵng

Cho đoạn chương trình sau:

```python
s = "T1804in2025Hoc12"
kq = ''
for i in s:
    if "0" <= i <= "9" and int(i) % 2 == 0: kq = kq + i
print(kq)
```

Kết quả nào sau đây được in ra màn hình?$QMD$
WHERE id = '664567ed-d73d-45e2-ab5d-1b8634b1bedb'::uuid;

UPDATE public.questions SET content_md = $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Lào Cai

Trong ngôn ngữ lập trình Python cho đoạn chương trình sau:

```python
a = int(input('a='))
b = int(input('b='))
print(a**2 + b)
```

Khi em nhập a=1 và b=2 thì kết quả in ra màn hình là gì?$QMD$
WHERE id = 'f66424c3-8ea1-4271-ab94-ba90df21dece'::uuid;

UPDATE public.questions SET content_md = $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Phú Yên

Cho đoạn chương trình viết bằng Python sau:

```python
S = 1
for i in range(1, 5):
    S *= i
print(S)
```

Sau khi thực hiện đoạn chương trình trên, S nhận giá trị nào dưới đây?$QMD$
WHERE id = '22f8e674-bedb-4f2c-a36e-96d04eb8ee81'::uuid;

UPDATE public.questions SET content_md = $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – THPT Chuyên Hạ Long

Xem xét đoạn chương trình viết bằng Python sau:

```python
Tinh = 0
for i in range(1, 10):
    Tinh += i
print(Tinh)
```

Phương án nào dưới đây đúng giá trị của Tinh sau khi thực hiện đoạn chương trình trên?$QMD$
WHERE id = 'f461c53c-3153-416e-a6ee-00d4c7690e36'::uuid;

UPDATE public.questions SET content_md = $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Lâm Đồng

Tìm hiểu chương trình viết bằng Python sau:

```python
def f(n):
    s = 0
    while n > 0:
        s = s + n % 10
        n = n // 10
    return s

print(f(1239))
```

Phương án nào sau đây nêu đúng kết quả của chương trình cho ở trên?$QMD$
WHERE id = 'd7030c75-0402-45c6-ad37-5e3ec10cc10f'::uuid;

UPDATE public.questions SET content_md = $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Bến Tre

Xem xét đoạn chương trình viết bằng Python sau:

```python
S = 0
for i in range(1, 100):
    if (i % 4 == 0) and (i % 7 == 0):
        S += i
print(S)
```

Phương án nào sau đây nêu đúng giá trị của biến S sau khi thực hiện đoạn chương trình trên?$QMD$
WHERE id = '71b643ad-0e93-49bf-a61d-f70001197f66'::uuid;

UPDATE public.questions SET content_md = $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Bắc Ninh

Một học sinh viết chương trình Python để đếm số lượng ký tự in hoa trong một chuỗi do người dùng nhập. Dưới đây là đoạn mã đã viết:

```python
chuoi = input("Nhập vào một chuỗi: ")
dem = 0
for ky_tu in chuoi:
    if ............:    # Chỗ trống cần điền
        dem += 1
print("Số chữ in hoa là:", dem)
```

Điều kiện nào sau đây cần điền vào chỗ trống để chương trình hoạt động đúng?$QMD$
WHERE id = '2b7f749b-8450-4c13-ab9f-7d5574c8c0f2'::uuid;

UPDATE public.questions SET content_md = $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Hà Nội

Câu lệnh sau có kết quả hiển thị trên màn hình là gì?

```python
for i in range(10):
    if i % 2 == 0: print(i, end=" ")
```$QMD$
WHERE id = '347995f2-4886-4fbe-aa33-ea612097396f'::uuid;

UPDATE public.questions SET content_md = $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Hà Nội

Cho đoạn chương trình sau:

```python
def f(a, b):
    return a**b

T = f(2, 4) + f(5, 3)
print(T)
```

Phương án nào dưới đây là giá trị của biến T?$QMD$
WHERE id = '7ad9d248-25bb-43a9-ab4f-3522d8296960'::uuid;

UPDATE public.questions SET content_md = $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Bình Phước

Cho đoạn chương trình viết bằng ngôn ngữ lập trình Python dưới đây:

```python
c = 0
for i in range(20):
    if i % 3 == 0 and i % 5 == 0:
        c = c + 1
```

Giá trị nào dưới đây là kết quả của biến c sau khi thực hiện đoạn chương trình trên?$QMD$
WHERE id = '161372d1-e6b1-4193-af86-86a964c4d76b'::uuid;

-- 3) Đổi chuỗi "\n" nguyên văn thành xuống dòng thật --------------------------
-- Chỉ áp dụng cho văn bản KHÔNG có dấu xuống dòng thật nào (đặc trưng của dữ
-- liệu nạp nhầm), để không đụng vào code có chuỗi thoát "\n" hợp lệ.
UPDATE public.questions
SET content_md = replace(content_md, '\n', E'\n')
WHERE strpos(content_md, '\n') > 0
  AND strpos(content_md, E'\n') = 0;

UPDATE public.question_keys
SET explanation_md = replace(explanation_md, '\n', E'\n')
WHERE strpos(explanation_md, '\n') > 0
  AND strpos(explanation_md, E'\n') = 0;
