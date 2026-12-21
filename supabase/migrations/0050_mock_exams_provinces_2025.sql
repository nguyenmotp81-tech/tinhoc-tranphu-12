-- ============================================================================
-- 0050_mock_exams_provinces_2025.sql
-- Khu vực "Chinh phục đề thi": nạp 8 đề thi thử TN THPT 2025 của các Sở GD&ĐT
-- (Khánh Hòa, An Giang, Lâm Đồng, Sơn La, Bắc Ninh, Trà Vinh, Bến Tre, Quảng Ninh),
-- lấy từ thư mục Tailieuonthi/Đề thi thử, đáp án đối chiếu với hướng dẫn chấm gốc.
--   - Câu đã có trong ngân hàng (chưa lưu trữ, đúng track, đáp án khớp) được dùng lại.
--   - Câu mới chỉ dùng trong đề: is_published = false để không đổi nhóm
--     "Luyện đề các tỉnh"/luyện tập (RPC phòng thi không lọc is_published).
--   - Đề exam_type = 'mock', chỉ xuất bản khi đủ 30 câu.
-- Không thay đổi bảng/cột. Chạy lại nhiều lần an toàn.
-- ============================================================================

INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
SELECT v.id, t.id, NULL, v.question_type, v.cognitive_level, v.track, v.content_md, v.options, false, false, false
FROM (VALUES
  ('fad22abd-3cf1-5eb1-a697-78e9970ba330'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Khánh Hòa (Mã đề 0525)

Câu lệnh CSS nào sau đây sẽ thay đổi màu nền của một trang web thành màu xanh da trời?', '[{"key":"A","text":"`body { color: blue; }`"},{"key":"B","text":"`html { border: blue; }`"},{"key":"C","text":"`body { background: blue; }`"},{"key":"D","text":"`div { background-color: blue; }`"}]'::jsonb),
  ('5e7a9a22-cbfe-5e0e-99df-4a2a92d296ce'::uuid, '10-F', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Khánh Hòa (Mã đề 0525)

Sử dụng ngôn ngữ lập trình Python hoặc C++ để tìm hiểu đoạn chương trình sau:

**Python**
```python
s = 2
for i in range(1, 7):
    if i % 2 == 0 or i % 3 == 0:
        s = s + i
    else:
        s = s - 1
print(s)
```

**C++**
```cpp
int s = 2;
for (int i = 1; i < 7; i++) {
    if (i % 2 == 0 || i % 3 == 0)
        s = s + i;
    else
        s = s - 1;
}
cout << s << endl;
```

Phương án nào sau đây nêu đúng kết quả của s sau khi thực hiện đoạn chương trình trên?', '[{"key":"A","text":"11"},{"key":"B","text":"13"},{"key":"C","text":"9"},{"key":"D","text":"15"}]'::jsonb),
  ('ce3d245c-ee10-5f4a-923a-9335dd8fbf91'::uuid, '10-F', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Khánh Hòa (Mã đề 0525)

Sử dụng ngôn ngữ lập trình Python hoặc C++ để tìm hiểu đoạn chương trình sau:

**Python**
```python
def ham(A, B, C):
    if A < B and C % 2 == 1:
        return A * B + C
    else:
        return A + B * C

print(ham(2, 3, 4))
```

**C++**
```cpp
int ham(int A, int B, int C) {
    if (A < B && C % 2 == 1)
        return A * B + C;
    else
        return A + B * C;
}
int main() {
    cout << ham(2, 3, 4) << endl;
    return 0;
}
```

Phương án nào sau đây nêu đúng kết quả hiển thị lên màn hình sau khi thực hiện đoạn chương trình trên?', '[{"key":"A","text":"14"},{"key":"B","text":"16"},{"key":"C","text":"18"},{"key":"D","text":"12"}]'::jsonb),
  ('d7c11091-460c-5973-8311-33c82e52f7be'::uuid, '12-D', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Khánh Hòa (Mã đề 0525)

Phương án nào sau đây **không** được xem là ưu điểm của giao tiếp trong không gian mạng?', '[{"key":"A","text":"Giúp con người nâng cao kĩ năng giao tiếp."},{"key":"B","text":"Tiết kiệm nhiều thời gian, công sức và chi phí."},{"key":"C","text":"Có thể tương tác với nhau mọi lúc, mọi nơi."},{"key":"D","text":"Mở rộng kết nối xã hội và khả năng tương tác."}]'::jsonb),
  ('5997d463-1c01-5143-8a87-c37a3987d4fd'::uuid, '12-F-CS', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'cs'::public.topic_track, '> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Khánh Hòa (Mã đề 0525)

Trong giờ học Tin học, giáo viên phát hiện 10 máy tính trong phòng máy thực hành VT1 kết nối mạng rất chậm, trong khi phòng máy thực hành VT2 (cùng tầng) vẫn hoạt động bình thường. Nhân viên kỹ thuật nghi ngờ do thiết bị kết nối hoặc thiết kế mạng LAN có vấn đề.

Một số bạn học sinh trong lớp đã có những nhận xét sau đây:', '[{"key":"a","text":"Nếu tất cả các máy tính trong phòng thực hành VT1 đều kết nối vào một Switch 5 cổng, việc truyền dữ liệu có thể bị nghẽn khi nhiều máy cùng hoạt động."},{"key":"b","text":"Access Point hỗ trợ chuyển tiếp tín hiệu Wi-Fi, nhưng tín hiệu có thể bị suy yếu do tường hoặc thiết bị điện tử gần đó."},{"key":"c","text":"Khi thiết kế mạng LAN, modem nên được đặt ở giữa các tầng để đảm bảo chia đều băng thông cho mọi phòng."},{"key":"d","text":"Trong thiết kế mạng hiện đại, càng nhiều thiết bị kết nối vào một Access Point thì tốc độ truy cập của từng thiết bị càng được tối ưu nhờ cơ chế chia sẻ tải."}]'::jsonb),
  ('c365be8b-3ce2-5daf-bd32-79c5887a2df1'::uuid, '11-F-ICT', 'true_false_group'::public.question_type, 'van_dung'::public.cognitive_level, 'ict'::public.topic_track, '> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Khánh Hòa (Mã đề 0525)

Trong hệ thống quản lý học sinh của trường, giáo viên tạo ra một cơ sở dữ liệu để lưu trữ điểm thi của các học sinh qua các môn học. Hệ thống này có 3 bảng chính: HOCSINH, MONHOC và BANGDIEM.

**Bảng HOCSINH** (khóa chính: MaHS)

| MaHS | HoTen | Lop | NamSinh |
|---|---|---|---|
| HS01 | Nguyễn Văn A | 11A1 | 2008 |
| HS02 | Trần Thị B | 11A1 | 2008 |
| HS03 | Lê Minh C | 11A2 | 2007 |

**Bảng MONHOC** (khóa chính: MaMH)

| MaMH | TenMon | HeSo |
|---|---|---|
| MH01 | Toán | 2 |
| MH02 | Văn | 1 |
| MH03 | Lý | 2 |

**Bảng BANGDIEM** (khóa chính: MaBD; khóa ngoài: MaHS, MaMH)

| MaBD | MaHS | MaMH | DiemTX | DiemThi | DiemTB |
|---|---|---|---|---|---|
| BD01 | HS01 | MH01 | 9.0 | 8.0 | 8.5 |
| BD02 | HS01 | MH02 | 7.5 | 7.0 | 7.2 |
| BD03 | HS02 | MH01 | 9.5 | 9.0 | 9.2 |

Biết HOCSINH.MaHS được tham chiếu ở BANGDIEM.MaHS; MONHOC.MaMH được tham chiếu ở BANGDIEM.MaMH.

Một số học sinh đã đưa ra một số ý kiến sau đây:', '[{"key":"a","text":"Trong bảng BANGDIEM, cột MaHS là khóa chính duy nhất, vì mỗi học sinh chỉ có một điểm cho tất cả các môn học."},{"key":"b","text":"Bạn không cần phải tính toán điểm trung bình (DiemTB) trong cơ sở dữ liệu, mà có thể nhập thủ công để tiết kiệm thời gian."},{"key":"c","text":"Để thống kê tất cả học sinh lớp 11A1 có điểm trung bình trên 8 môn \"Toán\", ta có thể sử dụng câu truy vấn SQL sau: `SELECT HOCSINH.HoTen, BANGDIEM.DiemTB FROM HOCSINH JOIN BANGDIEM ON HOCSINH.MaHS = BANGDIEM.MaHS JOIN MONHOC ON BANGDIEM.MaMH = MONHOC.MaMH WHERE HOCSINH.Lop = \"11A1\" AND MONHOC.TenMon = \"Toán\" AND BANGDIEM.DiemTB > 8;`"},{"key":"d","text":"Việc phân chia dữ liệu thành các bảng riêng biệt giúp quản lý điểm thi một cách hiệu quả hơn, tránh nhập trùng thông tin như tên học sinh hoặc tên môn học."}]'::jsonb),
  ('4eaf328b-53c7-5060-8ead-50c53117dfc6'::uuid, '12-A', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT An Giang (Mã đề 0801)

Phương án nào sau đây là thách thức lớn nhất khi phát triển trí tuệ nhân tạo?', '[{"key":"A","text":"Đảm bảo tính bảo mật dữ liệu."},{"key":"B","text":"Tăng dung lượng lưu trữ."},{"key":"C","text":"Tối ưu hóa tốc độ xử lí."},{"key":"D","text":"Chi phí điều hành ngày càng cao."}]'::jsonb),
  ('f1851f32-9db3-5bea-8e3f-53c70e32d672'::uuid, '12-D', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT An Giang (Mã đề 0801)

Trong các hành động sau, hành động nào thường khó thực hiện một cách đúng mực nhất khi ứng xử trên môi trường mạng?', '[{"key":"A","text":"Duy trì thái độ giao tiếp lịch sự."},{"key":"B","text":"Thể hiện sự đồng cảm với người khác."},{"key":"C","text":"Chia sẻ và lan tỏa các hành vi tích cực."},{"key":"D","text":"Phản biện đối với hành vi không phù hợp."}]'::jsonb),
  ('81d026c1-4bee-5b93-b837-fa6e35ab95bf'::uuid, '12-F', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT An Giang (Mã đề 0801)

Một bạn muốn thêm biểu tượng Facebook (có tên là fb.png) vào góc trên trang web, khi nhấn vào biểu tượng sẽ chuyển đến trang chủ Facebook. Phương án nào sau đây là đúng?', '[{"key":"A","text":"`<img href=\"fb.png\"> <a src=\"https://facebook.com\"> </img>`"},{"key":"B","text":"`<a src=\"https://facebook.com\"> <img href=\"fb.png\"> </a>`"},{"key":"C","text":"`<a href=\"https://facebook.com\"> <img src=\"fb.png\"> </a>`"},{"key":"D","text":"`<img src=\"fb.png\"> <a href=\"https://facebook.com\"> </a>`"}]'::jsonb),
  ('01a0afc2-248f-5bee-8a5b-93960dcb958e'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT An Giang (Mã đề 0801)

Phương án nào sau đây đúng khi áp dụng CSS để tạo viền 1px màu đen cho phần tử?', '[{"key":"A","text":"`border: black 1px;`"},{"key":"B","text":"`border: 1px solid black;`"},{"key":"C","text":"`border: solid black;`"},{"key":"D","text":"`border-color: black;`"}]'::jsonb),
  ('0bee7c2f-09dd-5a42-a13a-e4003c0c3345'::uuid, '12-F', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT An Giang (Mã đề 0801)

Cho đoạn mã CSS:

```html
<style>
  .lop1 {color: red;}
  .lop1 .lop2 {color: green;}
</style>
```

và đoạn mã HTML:

```html
<ol class="lop1">
  <li class="lop2">Khoa học tự nhiên</li>
  <li>Khoa học xã hội</li>
</ol>
```

Giả sử 2 đoạn mã trên được viết thành một tệp HTML đúng cấu trúc. Phát biểu nào sau đây là đúng về các cụm từ khi sử dụng trình duyệt web mở đoạn mã trên?', '[{"key":"A","text":"“Khoa học tự nhiên” màu xanh lá."},{"key":"B","text":"“Khoa học tự nhiên” màu đỏ."},{"key":"C","text":"“Khoa học xã hội” màu xanh lá."},{"key":"D","text":"Toàn bộ văn bản màu đen."}]'::jsonb),
  ('fa1d7045-7349-5441-870c-dcd501b0d5eb'::uuid, '12-G', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT An Giang (Mã đề 0801)

Phương án nào sau đây mô tả đúng một trong những công việc chính của nghề Bảo trì hệ thống?', '[{"key":"A","text":"Quản lý nội dung truyền thông."},{"key":"B","text":"Thiết kế và kiểm thử vi mạch điện tử."},{"key":"C","text":"Thiết kế giao diện người dùng."},{"key":"D","text":"Đảm bảo hệ thống hoạt động ổn định."}]'::jsonb),
  ('ff84bf66-945c-5191-bfb1-4f0900d08312'::uuid, '12-F-CS', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'cs'::public.topic_track, '> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT An Giang (Mã đề 0801)

Để theo dõi sự tiến bộ về hạnh kiểm của học sinh, nhà trường xây dựng hệ thống phân loại học sinh theo bốn mức (Tốt, Khá, Đạt, Chưa đạt) dựa trên hồ sơ hạnh kiểm đã lưu. Trong quá trình chuẩn bị dữ liệu cho hệ thống, có hai quan điểm:

- **Ý kiến 1:** Ban giám hiệu đề xuất giáo viên chủ nhiệm lớp 12A1 gán nhãn trước cho học sinh (Tốt, Khá, Đạt, Chưa đạt), sau đó hệ thống sẽ học từ tập dữ liệu có nhãn để phân loại học sinh toàn trường.
- **Ý kiến 2:** Giáo viên chủ nhiệm đề xuất để máy tính tự động phân cụm dữ liệu thành 4 nhóm, rồi giáo viên sẽ gán nhãn cho từng nhóm sau.

Sau khi nghe kết quả thảo luận, chuyên viên tin học có nhận định như sau:', '[{"key":"a","text":"Phương pháp của ban giám hiệu là mô hình học máy có giám sát."},{"key":"b","text":"Phương pháp của giáo viên chủ nhiệm là mô hình học máy không giám sát."},{"key":"c","text":"Phương pháp phân loại học sinh của giáo viên chủ nhiệm tốt hơn ban giám hiệu."},{"key":"d","text":"Dữ liệu về đánh giá học sinh càng ít sẽ giúp hệ thống phân loại học sinh tốt hơn."}]'::jsonb),
  ('918e103b-3629-5db8-b047-96489755b575'::uuid, '11-F-ICT', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'ict'::public.topic_track, '> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT An Giang (Mã đề 0801)

Cho cơ sở dữ liệu quản lí thư viện gồm 03 bảng có cấu trúc như sau:

- **SACH** (idSach, tensach, tacgia, namxb, tentheloai) lưu thông tin về sách gồm: mã sách, tên sách, tác giả, năm xuất bản, tên thể loại.
- **DOCGIA** (idDocgia, hoten, lop, ngaydangky) lưu thông tin về độc giả gồm: mã độc giả, họ tên, lớp và ngày đăng ký thẻ thư viện.
- **MUONTRA** (id, idDocgia, idSach, ngaymuon, ngaytra) lưu thông tin mượn trả sách gồm: mã số mượn trả sách, mã độc giả, mã sách, ngày mượn, ngày trả của từng độc giả.

Một số bạn học sinh đưa ra các ý kiến về cơ sở dữ liệu trên như sau:', '[{"key":"a","text":"Khóa chính của bảng muontra đúng nhất là các trường (idDocgia, idSach)."},{"key":"b","text":"Để liệt kê tên độc giả và tên sách mà họ đã mượn, cần kết nối ít nhất 2 bảng: muontra và sach."},{"key":"c","text":"Câu lệnh SQL để lấy danh sách tất cả các sách của tác giả “Nguyễn Nhật Ánh” và năm xuất bản 2020 là: `SELECT * FROM sach WHERE tacgia = ''Nguyễn Nhật Ánh'' and namxb=2020;`"},{"key":"d","text":"Câu lệnh SQL để lấy danh sách các sách chưa được trả (nghĩa là ngaytra còn trống) là: `SELECT * FROM muontra WHERE ngaytra IS NULL;`"}]'::jsonb),
  ('a9d26b9c-6229-504a-8d85-d74158ecaa3b'::uuid, '10-F', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Lâm Đồng (Mã đề 1504)

Chọn một trong hai ngôn ngữ Python hoặc C++ để tìm hiểu chương trình sau:

**Python**
```python
def f(n):
    s = 0
    while n > 0:
        s = s + n % 10
        n = n // 10
    return s

print(f(1239))
```

**C++**
```cpp
#include <bits/stdc++.h>
using namespace std;
int f(int n){
    int s = 0;
    while (n > 0){
        s = s + n % 10;
        n = n / 10;
    }
    return s;
}
int main(){
    cout << f(1239);
    return 0;
}
```

Phương án nào sau đây nêu đúng kết quả của chương trình cho ở trên?', '[{"key":"A","text":"6"},{"key":"B","text":"1239"},{"key":"C","text":"15"},{"key":"D","text":"9321"}]'::jsonb),
  ('d336843c-e61c-5734-aa82-b88cf8b04b90'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Lâm Đồng (Mã đề 1504)

Để tạo ra một thành phần cho phép chọn một ngày trong năm, đoạn mã lệnh HTML nào sau đây là đúng?', '[{"key":"A","text":"`<input type=\"date\">`"},{"key":"B","text":"`<input type=\"year\">`"},{"key":"C","text":"`<input type=\"month\">`"},{"key":"D","text":"`<input type=\"calendar\">`"}]'::jsonb),
  ('15d68e7a-713c-56b1-b9f8-2dbb32fb99e2'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Lâm Đồng (Mã đề 1504)

Trong HTML, thẻ nào sau đây được sử dụng để chèn một tệp âm thanh vào trang web?', '[{"key":"A","text":"`<audio>`"},{"key":"B","text":"`<music>`"},{"key":"C","text":"`<voice>`"},{"key":"D","text":"`<sound>`"}]'::jsonb),
  ('46b51de4-3926-5ea5-967d-9fd57f6b720e'::uuid, '12-G', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Lâm Đồng (Mã đề 1504)

Công việc nào sau đây là nhiệm vụ chính của nghề Bảo mật thông tin?', '[{"key":"A","text":"Đảm bảo an toàn cho hệ thống và dữ liệu."},{"key":"B","text":"Phát triển ứng dụng di động."},{"key":"C","text":"Thiết kế cơ sở dữ liệu."},{"key":"D","text":"Duy trì hoạt động ổn định của hệ thống mạng."}]'::jsonb),
  ('2f59898f-c4cb-5cfd-a864-2a1f18f59a50'::uuid, '12-A', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Lâm Đồng (Mã đề 1504)

Phương án nào sau đây là hạn chế của Trí tuệ nhân tạo hẹp?', '[{"key":"A","text":"Cảm nhận cảm xúc."},{"key":"B","text":"Học và tích luỹ tri thức."},{"key":"C","text":"Giải quyết vấn đề."},{"key":"D","text":"Hiểu ngôn ngữ tự nhiên."}]'::jsonb),
  ('4495a89b-541c-53ab-90d9-61023f8343b2'::uuid, '12-D', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Lâm Đồng (Mã đề 1504)

Phương án nào dưới đây đúng khi nói về nhược điểm của giao tiếp trong không gian mạng?', '[{"key":"A","text":"Mở rộng khả năng tương tác, tạo cơ hội kết nối nhiều người."},{"key":"B","text":"Không bị giới hạn về thời gian và địa điểm."},{"key":"C","text":"Tiết kiệm chi phí và thời gian."},{"key":"D","text":"Không chắc chắn xác định đối tượng giao tiếp một cách rõ ràng, chính xác."}]'::jsonb),
  ('fd89c23a-3049-5a78-811f-868d3f9394b8'::uuid, '11-F-CS', 'true_false_group'::public.question_type, 'van_dung'::public.cognitive_level, 'cs'::public.topic_track, '> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Lâm Đồng (Mã đề 1504)

Chọn một trong hai ngôn ngữ Python hoặc C++ để tìm hiểu đoạn chương trình sau:

**Python**
```python
def BS(A, K):
    left = 0
    right = len(A) - 1
    while left <= right:
        mid = (left + right) // 2
        if A[mid] == K:
            return mid
        elif A[mid] < K:
            left = mid + 1
        else:
            right = mid - 1
    return -1
```

**C++**
```cpp
int BS(int A[], int n, int K) {
    int left = 0;
    int right = n - 1;
    while (left <= right) {
        int mid = (left + right) / 2;
        if (A[mid] == K) { return mid; }
        else if (A[mid] < K) { left = mid + 1; }
        else { right = mid - 1; }
    }
    return -1;
}
```

Một số bạn học sinh có một số ý kiến như sau:', '[{"key":"a","text":"Đoạn chương trình trên có sử dụng thuật toán tìm kiếm nhị phân."},{"key":"b","text":"Thuật toán thực hiện đúng khi A được sắp xếp tăng dần."},{"key":"c","text":"Thuật toán tìm kiếm nhị phân có độ phức tạp là O(n²)."},{"key":"d","text":"Nếu dữ liệu nhập vào là A = [0, 3, 6, 7, 9] và K = 9 thì hàm trả về giá trị 9."}]'::jsonb),
  ('aeff85f1-b1fc-540a-8a70-8cfd0b8ee9d8'::uuid, '12-F-CS', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'cs'::public.topic_track, '> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Lâm Đồng (Mã đề 1504)

Một ứng dụng học máy dự đoán bệnh dựa trên triệu chứng của Bệnh viện đa khoa A, được huấn luyện dựa trên một bảng dữ liệu của 2000 bệnh nhân đã được khám bệnh. Mỗi dòng của bảng ứng với các thông tin của một bệnh nhân ví dụ như: họ tên, tuổi, giới tính, triệu chứng (sốt, ho, đau đầu,...).

Có một số ý kiến như sau:', '[{"key":"a","text":"Sử dụng dữ liệu của 2000 bệnh nhân đã được huấn luyện để kiểm thử nhằm đảm bảo tuyệt đối tính chính xác của ứng dụng dự đoán bệnh."},{"key":"b","text":"Nhãn của dữ liệu là triệu chứng bệnh của bệnh nhân."},{"key":"c","text":"Phương pháp học máy của hệ thống này là học có giám sát."},{"key":"d","text":"Ứng dụng học máy trên có thể áp dụng dự đoán bệnh ở cơ sở khác."}]'::jsonb),
  ('f5eb0d6b-6535-5e67-982a-32fbac3c4e90'::uuid, '11-F-ICT', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'ict'::public.topic_track, '> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Lâm Đồng (Mã đề 1504)

Cơ sở dữ liệu quản lý thư viện tại một trường THPT gồm 3 bảng:

- SACH (MaSach, TenSach, TenTacgia, NhaXuatban)
- DOCGIA (MaDocgia, TenDocgia, GioiTinh, NgaySinh)
- MUONSACH (MaPhieu, MaDocgia, MaSach, NgayMuon, NgayTra)

Có một số ý kiến như sau:', '[{"key":"a","text":"Bảng MUONSACH gồm 5 trường."},{"key":"b","text":"Trường MaSach có thể chọn làm khóa chính của bảng SACH."},{"key":"c","text":"Bảng SACH và bảng DOCGIA được liên kết thông qua trường MaSach."},{"key":"d","text":"Câu lệnh `SELECT * FROM SACH WHERE TenDocGia = \"Nguyễn Tường Vi\"` liệt kê tất cả độc giả có tên \"Nguyễn Tường Vi\"."}]'::jsonb),
  ('1f1d74f4-aa33-5a0b-873b-4fedaade3f45'::uuid, '12-F-ICT', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'ict'::public.topic_track, '> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Lâm Đồng (Mã đề 1504)

Nhóm học sinh chủ nhiệm Câu lạc bộ (CLB) Tin học cần thiết kế website giới thiệu gồm ba trang: Giới thiệu, Hoạt động nổi bật, Thông báo sự kiện.

Trong lúc thảo luận, các học sinh đưa ra một số ý kiến sau:', '[{"key":"a","text":"Trang Thông báo sự kiện chỉ hiển thị văn bản, không thể chèn hình ảnh hoặc video."},{"key":"b","text":"Có thể tạo ba trang này từ các mẫu (theme) có sẵn của phần mềm tạo trang web."},{"key":"c","text":"Trang Hoạt động nổi bật có thể hiển thị ảnh theo dạng trình chiếu (Slideshow) để người xem dễ theo dõi."},{"key":"d","text":"Để thu thập thông tin đăng ký tham gia sự kiện của các bạn học sinh trong trường, chỉ có thể sử dụng biểu mẫu (Forms) trên trang Thông báo sự kiện."}]'::jsonb),
  ('5ad069d0-ffc7-556e-9587-4bdb12e94208'::uuid, '12-D', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Đề thi thử TN THPT lần 1 (2024–2025) – Sở GD&ĐT Sơn La (Mã đề 1601)

Trong một cuộc họp trực tuyến, bạn Sơn nhận ra rằng một số người tham gia đang bị gián đoạn bởi tiếng ồn từ môi trường xung quanh. Phương án nào sau đây là hành động phù hợp để gìn giữ tính nhân văn và tôn trọng người khác?', '[{"key":"A","text":"Gửi một email sau cuộc họp nhắc nhở về vấn đề này."},{"key":"B","text":"Gửi tin nhắn riêng đề nghị họ tắt mic trong lúc không phát biểu."},{"key":"C","text":"Phản ứng bằng cách nâng giọng lên để yêu cầu mọi người lắng nghe."},{"key":"D","text":"Gửi tin nhắn công khai nhắc nhở tất cả mọi người về vấn đề này."}]'::jsonb),
  ('2bab57dc-ed5f-59a5-80f0-4cf5d8ed4f87'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Đề thi thử TN THPT lần 1 (2024–2025) – Sở GD&ĐT Sơn La (Mã đề 1601)

Thẻ HTML nào sau đây được sử dụng để liệt kê các danh mục trong một danh sách?', '[{"key":"A","text":"`<li>`"},{"key":"B","text":"`<il>`"},{"key":"C","text":"`<ul>`"},{"key":"D","text":"`<ol>`"}]'::jsonb),
  ('ee06326a-d807-572d-9e97-d9b5fa06f293'::uuid, '12-B', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Đề thi thử TN THPT lần 1 (2024–2025) – Sở GD&ĐT Sơn La (Mã đề 1601)

Một bạn học sinh cần thiết lập máy tính của mình thành máy cung cấp dịch vụ in cho các máy tính của các bạn khác trong phòng máy. Thao tác bạn thực hiện bao gồm các bước sau:

Kết nối máy in với máy tính → Cấu hình chia sẻ máy in → …… → In thử từ máy tính khác trong mạng.

Phương án nào sau đây là phù hợp nhất để điền vào bước 3?', '[{"key":"A","text":"Chia sẻ thư mục."},{"key":"B","text":"Kết nối với mạng."},{"key":"C","text":"Cài đặt phần mềm diệt virus."},{"key":"D","text":"Kết nối với Bluetooth."}]'::jsonb),
  ('2e9236c9-f1d1-5c80-a990-aee0b8f5ccdc'::uuid, '12-F', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Đề thi thử TN THPT lần 1 (2024–2025) – Sở GD&ĐT Sơn La (Mã đề 1601)

Trong HTML, để tạo ra một bảng có 2 dòng, mỗi dòng 1 ô, sử dụng cú pháp nào sau đây?', '[{"key":"A","text":"`<tbl><tr><th></th></tr><tr><td></td></tr></tbl>`"},{"key":"B","text":"`<tbl><tr><td></td><td></td></tr></tbl>`"},{"key":"C","text":"`<table><tr><td></td><td></td></tr></table>`"},{"key":"D","text":"`<table><tr><th></th></tr><tr><td></td></tr></table>`"}]'::jsonb),
  ('dd49be2e-0877-5bd8-aad3-5809ce931b43'::uuid, '12-A', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Đề thi thử TN THPT lần 1 (2024–2025) – Sở GD&ĐT Sơn La (Mã đề 1601)

Hành vi nào sau đây là dấu hiệu của lạm dụng AI trong xuất bản tác phẩm?', '[{"key":"A","text":"Tác giả sử dụng AI làm công cụ tìm kiếm các tài liệu phục vụ viết nội dung cho sách, sử dụng nội dung của các tài liệu và dẫn nguồn vào trong sách."},{"key":"B","text":"Yêu cầu AI viết các văn bản cho chủ đề dựa trên các tài liệu được cung cấp, tự viết lại văn bản theo diễn giải của tác giả, trích dẫn tài liệu vào trong sách."},{"key":"C","text":"Tóm tắt nội dung của một quyển sách, tài liệu do tác giả cung cấp, sử dụng kết quả thu được làm tài liệu tham khảo để viết nội dung cho tác phẩm của tác giả."},{"key":"D","text":"Yêu cầu AI viết các gợi ý nội dung dựa theo chủ đề được cung cấp bởi tác giả, sử dụng kết quả thu được là đề cương tham khảo nội dung trong sách."}]'::jsonb),
  ('67511a47-0786-58d6-98d9-b8961df210a3'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Đề thi thử TN THPT lần 1 (2024–2025) – Sở GD&ĐT Sơn La (Mã đề 1601)

Trong các khai báo cấu trúc văn bản HTML sau, khai báo nào đúng cú pháp?', '[{"key":"A","text":"`<html> <head> <title> </title> </head> <body> </body> </html>`"},{"key":"B","text":"`<html> <head> </head> <body> <title> </title> </body> </html>`"},{"key":"C","text":"`<html> <body> <title> <head> </head> </title> </body> </html>`"},{"key":"D","text":"`<html> <head> <title> </title <body> </head> </body> </html>`"}]'::jsonb),
  ('2bbc6a43-2f41-5655-9495-ff676d8c0b0c'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Đề thi thử TN THPT lần 1 (2024–2025) – Sở GD&ĐT Sơn La (Mã đề 1601)

Thuật ngữ AI được chính thức đề cập lần đầu tiên ở đâu?', '[{"key":"A","text":"Trong truyền thuyết cổ đại Hy Lạp."},{"key":"B","text":"Trong một công trình của nhà toán học nổi tiếng Alan Turing."},{"key":"C","text":"Trong một công trình nghiên cứu được công bố năm 1997."},{"key":"D","text":"Tại hội thảo Dartmouth (Mỹ) năm 1956."}]'::jsonb),
  ('3f0789f7-893b-508b-ace9-f9b92dc9a422'::uuid, '12-F', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Đề thi thử TN THPT lần 1 (2024–2025) – Sở GD&ĐT Sơn La (Mã đề 1601)

Trên trang web hiển thị một phiếu thăm dò như sau:

> Cầu thủ bạn ưa thích là:
> ○ Ronaldo ○ Messi ○ Mbappe

Đoạn mã HTML nào sau đây thực hiện công việc trên?', '[{"key":"A","text":"```html\nCầu thủ bạn ưa thích là:\n<input type=\"radio\">Ronaldo\n<input type=\"radio\">Messi\n<input type=\"radio\">Mbappe\n```"},{"key":"B","text":"```html\n<p>Cầu thủ bạn ưa thích là:</p>\n<input type=\"checkbox\">Ronaldo\n<input type=\"checkbox\">Messi\n<input type=\"checkbox\">Mbappe\n```"},{"key":"C","text":"```html\nCầu thủ bạn ưa thích là:\n<input type=\"checkbox\">Ronaldo\n<input type=\"checkbox\">Messi\n<input type=\"checkbox\">Mbappe\n```"},{"key":"D","text":"```html\n<p>Cầu thủ bạn ưa thích là:</p>\n<input type=\"radio\">Ronaldo\n<input type=\"radio\">Messi\n<input type=\"radio\">Mbappe\n```"}]'::jsonb),
  ('cbdba7da-5537-5fc2-a6fe-52dbc58eba0b'::uuid, '11-F', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Đề thi thử TN THPT lần 1 (2024–2025) – Sở GD&ĐT Sơn La (Mã đề 1601)

Để quản lý việc mượn sách của học sinh, thư viện một trường THPT đã xây dựng một phần mềm với cơ sở dữ liệu quan hệ gồm ba bảng có cấu trúc như sau:

- Bảng SACH (*MaSach, TenSach, TenTacGia, SoLuong*) gồm các thông tin: mã sách, tên sách, tên tác giả, số lượng.
- Bảng HOCSINH (*MaHS, TenHS, Lop*) gồm các thông tin: mã học sinh, tên học sinh, lớp.
- Bảng QLMUON (*MaHS, MaSach, NgayMuon, NgayTra*) gồm các thông tin quản lý mượn trả như: mã học sinh, mã sách, ngày mượn, ngày trả.

Sau khi tìm hiểu dữ liệu của phần mềm, một nhóm học sinh đã đưa ra các nhận xét sau:', '[{"key":"a","text":"MaSach là khóa chính của bảng SACH."},{"key":"b","text":"Trong CSDL quan hệ trên, các trường MaSach, TenSach, TenTacGia, SoLuong, MaHS, TenHS, Lop, NgayMuon, NgayTra được gọi là thuộc tính của bảng."},{"key":"c","text":"Khi nhà trường được bổ sung những đầu sách còn thiếu, cần thực hiện thao tác thêm dữ liệu vào bảng HOCSINH."},{"key":"d","text":"Để thống kê số lần mượn sách trong tháng 3/2024 của học sinh có MaHS là “HS_015” sử dụng bảng HOCSINH và bảng QLMUON."}]'::jsonb),
  ('2521b5a8-1fc9-5823-ba0a-badbd1755c66'::uuid, '12-F-CS', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'cs'::public.topic_track, '> 🏛️ **Nguồn:** Đề thi thử TN THPT lần 1 (2024–2025) – Sở GD&ĐT Sơn La (Mã đề 1601)

Một ứng dụng học máy dự đoán giá nhà khu vực Hà Nội được huấn luyện trên một bảng dữ liệu của 1000 căn nhà đã được mua bán trong thời gian gần đây. Mỗi dòng của bảng ứng với một căn nhà và gồm các đặc trưng của căn nhà đó; ví dụ như: địa chỉ, diện tích, khoảng cách tới trung tâm, giá giao dịch.

Một số bạn học sinh đưa ra các phát biểu sau:', '[{"key":"a","text":"Phương pháp (thuật toán) học máy là học có giám sát."},{"key":"b","text":"Nhãn của dữ liệu là địa chỉ căn nhà."},{"key":"c","text":"Có thể sử dụng dữ liệu của 1000 căn nhà trên vừa để huấn luyện và vừa để kiểm thử ứng dụng dự đoán giá nhà."},{"key":"d","text":"Ứng dụng học máy trên có thể áp dụng dự đoán giá nhà ở TP Hồ Chí Minh mà không cần thay đổi bất cứ dòng lệnh nào, chỉ cần thay đổi bảng dữ liệu huấn luyện và dữ liệu kiểm thử."}]'::jsonb),
  ('d361b4df-1b80-5f81-85fb-661949a28f4c'::uuid, '11-F-CS', 'true_false_group'::public.question_type, 'van_dung'::public.cognitive_level, 'cs'::public.topic_track, '> 🏛️ **Nguồn:** Đề thi thử TN THPT lần 1 (2024–2025) – Sở GD&ĐT Sơn La (Mã đề 1601)

Cho đoạn mã giả sau:

```text
1  def TimKiem(A, K)
2      Xuất phát phạm vi tìm kiếm là dãy ban đầu
3      Lặp khi vẫn còn phạm vi tìm kiếm
4          Xác định phần tử A[m] ở giữa phạm vi tìm kiếm
5          if K = A[m]: Thông báo tìm thấy K ở vị trí m và kết thúc
6          elif K < A[m]: Phạm vi tìm kiếm nằm ở nửa trái của dãy
7          else: Phạm vi tìm kiếm nằm ở nửa phải của dãy
```

Sau khi đọc đoạn mã giả trên, một số bạn học sinh đã có các nhận xét sau:', '[{"key":"a","text":"Đoạn mã giả trên thực hiện ý tưởng thuật toán đệ quy."},{"key":"b","text":"Đoạn mã giả trên thực hiện ý tưởng thuật toán tìm kiếm nhị phân."},{"key":"c","text":"Với bộ dữ liệu A = [2, 3, 5, 7, 9, 11], K = 9, thuật toán kết thúc sau 2 vòng lặp."},{"key":"d","text":"Để có được chương trình trên ngôn ngữ lập trình Python, cần chuyển các dòng lệnh 2, 3, 4, 5 và 7 sang ngôn ngữ Python."}]'::jsonb),
  ('3fa3d174-2abb-5daf-97d3-cb377e681c85'::uuid, '12-F-ICT', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'ict'::public.topic_track, '> 🏛️ **Nguồn:** Đề thi thử TN THPT lần 1 (2024–2025) – Sở GD&ĐT Sơn La (Mã đề 1601)

Một bạn học sinh muốn làm website chia sẻ sở thích nấu ăn của mình. Website có một trang Công thức để liệt kê các công thức nấu ăn bạn yêu thích, trong đó các món ăn được phân chia theo các danh mục như món chính, món tráng miệng, đồ uống,... Với mỗi món ăn, bạn đó muốn trình bày công thức, cách chọn nguyên liệu và video hướng dẫn chi tiết. Video này thường được bạn đăng trên YouTube trước đó. Sau đây là một số nhận xét của bạn đó về quá trình tạo website:', '[{"key":"a","text":"Trong mục (nội dung) có tên Công thức trên thanh điều hướng, có thể tạo nhiều mục con tương ứng với các danh mục món ăn đã cho."},{"key":"b","text":"Khi cần đăng video về một món ăn, bạn HS cần phải tải video đã đăng trên YouTube về máy tính cá nhân, sau đó thêm video này vào nội dung của trang web bằng cách thêm đối tượng hình ảnh/video."},{"key":"c","text":"Các nội dung về một món ăn phải được sắp xếp lần lượt từ trên xuống dưới, không thể sắp xếp để phần văn bản và hình ảnh trên cùng một dòng."},{"key":"d","text":"Các phần mềm tạo trang web chỉ hỗ trợ tệp ảnh có định dạng .jpeg, ngoài ra không hỗ trợ các định dạng ảnh khác."}]'::jsonb),
  ('d9cfbf95-4ea6-5f6e-9bee-349fb66d6321'::uuid, '11-F-ICT', 'true_false_group'::public.question_type, 'van_dung'::public.cognitive_level, 'ict'::public.topic_track, '> 🏛️ **Nguồn:** Đề thi thử TN THPT lần 1 (2024–2025) – Sở GD&ĐT Sơn La (Mã đề 1601)

Một trường THPT vừa triển khai hệ thống quản lý điểm thi cho học sinh. Hệ thống này bao gồm ba bảng dữ liệu chính:

- Bảng HOC_SINH (SBD, HoTen, NgaySinh, GioiTinh, Lop) lưu các thông tin về học sinh gồm: số báo danh, họ tên, ngày sinh, giới tính và lớp.
- Bảng DIEM_THI (MaPhach, D_TOAN, D_ANH, D_TIN) lưu các thông tin về điểm thi của học sinh gồm: mã phách, điểm toán, điểm anh và điểm tin.
- Bảng PHACH (MaPhach, SBD) lưu các thông tin về phách gồm: mã phách và số báo danh của học sinh.

Một số học sinh đưa ra các ý kiến về việc sử dụng các phần mềm khai thác cơ sở dữ liệu trên như sau:', '[{"key":"a","text":"Nếu bảng DIEM_THI được lưu trên một bảng tính Excel thì sử dụng hàm Average để tính được điểm trung bình 3 môn của các học sinh."},{"key":"b","text":"Nên chọn trường HoTen làm khóa chính cho bảng HOC_SINH."},{"key":"c","text":"Bảng HOC_SINH và bảng PHACH không có quan hệ với nhau."},{"key":"d","text":"Trong phần mềm quản trị cơ sở dữ liệu, để trích xuất ra bảng điểm của học sinh gồm các thông tin (SBD, HoTen, D_TOAN, D_ANH, D_TIN) có số báo danh là “HS_10”, sử dụng câu lệnh SQL:\n```sql\nSELECT HOC_SINH.SBD, HOC_SINH.HoTen, DIEM_THI.D_TOAN, DIEM_THI.D_ANH, DIEM_THI.D_TIN\nFROM HOC_SINH INNER JOIN (DIEM_THI INNER JOIN PHACH ON DIEM_THI.MaPhach = PHACH.MaPhach)\n  ON HOC_SINH.SBD = PHACH.SBD\nWHERE (((HOC_SINH.SBD)=\"HS_10\"));\n```"}]'::jsonb),
  ('db72098c-8376-555f-bfcb-05b9c21b6340'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Bắc Ninh (Mã đề 0801)

Với các thiết bị dưới đây, thiết bị nào cho phép máy tính kết nối Internet trong mạng không dây?', '[{"key":"A","text":"Router"},{"key":"B","text":"Máy chiếu"},{"key":"C","text":"USB"},{"key":"D","text":"Webcam"}]'::jsonb),
  ('bcec5122-4d09-5c17-9d6a-8f7110d52441'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Bắc Ninh (Mã đề 0801)

Thuộc tính nào của thẻ `<img>` dùng để chỉ đường dẫn tệp hình ảnh trong các phương án sau đây?', '[{"key":"A","text":"href"},{"key":"B","text":"src"},{"key":"C","text":"link"},{"key":"D","text":"imgsrc"}]'::jsonb),
  ('300758a2-b210-56df-b32c-d7de88b226be'::uuid, '12-F', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Bắc Ninh (Mã đề 0801)

Bạn muốn khi người dùng nhấn nút "Gửi", dữ liệu được gửi đến file save.php và không hiển thị trên URL. Cấu trúc form nào đúng?', '[{"key":"A","text":"`<form action=\"save.php\" method=\"get\">`"},{"key":"B","text":"`<form action=\"save.php\" method=\"post\">`"},{"key":"C","text":"`<form href=\"save.php\" method=\"post\">`"},{"key":"D","text":"`<form action=\"save.php\" method=\"send\">`"}]'::jsonb),
  ('40e6be4c-dc98-579b-8424-e05d338d03c4'::uuid, '12-D', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Bắc Ninh (Mã đề 0801)

Chọn phương án phù hợp nhất thể hiện việc giữ thái độ ôn hòa khi tranh luận trong giao tiếp trên không gian mạng?', '[{"key":"A","text":"Tránh gây nhàm chán cho cuộc trò chuyện."},{"key":"B","text":"Giúp tranh luận trở nên vui vẻ hơn."},{"key":"C","text":"Thể hiện sự tôn trọng và tinh thần cầu thị khi trao đổi ý kiến."},{"key":"D","text":"Giúp người khác không bắt lỗi mình."}]'::jsonb),
  ('a88f7bb7-b4e5-5813-89a9-bc02edcace92'::uuid, '12-F', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Bắc Ninh (Mã đề 0801)

Nếu một thuộc tính CSS được khai báo ở nhiều nơi khác nhau, khẳng định nào trong các phương án dưới đây là đúng để thể hiện thứ tự ưu tiên khi áp dụng thuộc tính CSS?', '[{"key":"A","text":"Thuộc tính được khai báo trong tệp CSS bên ngoài sẽ có ưu tiên cao nhất."},{"key":"B","text":"Thuộc tính được khai báo trong thẻ `<style>` trong trang HTML sẽ có ưu tiên cao nhất."},{"key":"C","text":"Thuộc tính được khai báo trực tiếp trong thẻ HTML (inline CSS) sẽ có ưu tiên cao nhất."},{"key":"D","text":"Tất cả các nơi khai báo đều có ưu tiên như nhau."}]'::jsonb),
  ('62ad9108-5c56-5ea8-afa7-e2ae1ffe78f5'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Bắc Ninh (Mã đề 0801)

Trí tuệ nhân tạo hỗ trợ chẩn đoán bệnh bằng cách nào sau đây?', '[{"key":"A","text":"Nhận diện giọng nói của bác sĩ trưởng khoa."},{"key":"B","text":"Nhận diện các bệnh lý qua hình ảnh y khoa."},{"key":"C","text":"Phân tích giọng nói của bệnh nhân."},{"key":"D","text":"Quản lý hoạt động thể dục của bệnh nhân."}]'::jsonb),
  ('ef5082bf-1ec0-5466-9f11-32f9122684da'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Bắc Ninh (Mã đề 0801)

Trí tuệ nhân tạo hỗ trợ trong giao thông thông minh bằng cách nào?', '[{"key":"A","text":"Tạo ra bản đồ đường phố."},{"key":"B","text":"Giám sát hoạt động của các phương tiện cá nhân."},{"key":"C","text":"Phân tích dữ liệu giao thông để điều phối đèn tín hiệu tự động."},{"key":"D","text":"Hỗ trợ tài xế giao tiếp với hành khách."}]'::jsonb),
  ('a65d2104-ea0e-5d1d-bf9f-f17974bb2dab'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Bắc Ninh (Mã đề 0801)

Thuộc tính nào trong CSS dùng để căn giữa văn bản trong một phần tử?', '[{"key":"A","text":"`align-text: center;`"},{"key":"B","text":"`text-align: center;`"},{"key":"C","text":"`vertical-align: center;`"},{"key":"D","text":"`font-align: center;`"}]'::jsonb),
  ('4e3c418f-ad6d-5291-94bc-7f988b89ce95'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Bắc Ninh (Mã đề 0801)

Cần dùng giá trị nào trong các phương án sau cho thuộc tính type trong thẻ `<input>` để nút có chức năng gửi trong biểu mẫu?', '[{"key":"A","text":"text"},{"key":"B","text":"submit"},{"key":"C","text":"button"},{"key":"D","text":"send"}]'::jsonb),
  ('0fc894ad-6973-5587-ad48-b4c925c0819e'::uuid, '12-F', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Bắc Ninh (Mã đề 0801)

Bạn muốn tạo một đoạn văn bản có màu nền xanh và chữ màu trắng, mã CSS nào trong các phương án dưới đây sẽ thực hiện điều này?', '[{"key":"A","text":"`p { background-color: white; color: blue; }`"},{"key":"B","text":"`p { color: green; background-color: yellow; }`"},{"key":"C","text":"`p { background-color: blue; color: white; }`"},{"key":"D","text":"`p { font-color: white; background: green; }`"}]'::jsonb),
  ('001fe873-4e23-56a4-a5fc-005913b66b7e'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Bắc Ninh (Mã đề 0801)

Phương án nào dưới đây là một trong những vai trò chính của AI?', '[{"key":"A","text":"Thiết kế giao diện người dùng."},{"key":"B","text":"Cài đặt hệ điều hành."},{"key":"C","text":"Hỗ trợ ra quyết định dựa trên dữ liệu."},{"key":"D","text":"Bảo trì phần cứng."}]'::jsonb),
  ('6234bd50-ae58-5597-a620-e5fa71f5040f'::uuid, '11-F', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Bắc Ninh (Mã đề 0801)

Ngày nay, với thời đại công nghệ số phát triển như vũ bão, các kênh giải trí trở nên đa dạng và khó kiểm soát. Phim ảnh là một lĩnh vực được quan tâm. Để hỗ trợ việc quản lý cơ sở dữ liệu ở lĩnh vực này, người ta xây dựng một phần mềm với cơ sở dữ liệu quan hệ gồm 3 bảng có cấu trúc như sau:

- PHIM (MaPhim, TenPhim, NamPH): lưu các thông tin về phim tương ứng mã phim, tên phim, năm phát hành.
- DIENVIEN (MaDv, TenDv, NgaySinh, DiaChi): lưu các thông tin về diễn viên tương ứng mã diễn viên, tên diễn viên, ngày sinh, địa chỉ.
- VAIDIEN (MaPhim, MaDv, TenVaiDien): lưu các thông tin về các vai diễn tương ứng mã phim, mã diễn viên, tên vai diễn.

Sau khi tìm hiểu dữ liệu của phần mềm, các bạn học sinh đã đưa ra các nhận xét sau đây:', '[{"key":"a","text":"Để thực hiện việc cập nhật dữ liệu, người ta thực hiện các thao tác thêm, sửa, xóa, sắp xếp trên dữ liệu trong các bảng."},{"key":"b","text":"Bảng VAIDIEN thể hiện mối quan hệ 1:1 giữa phim và diễn viên."},{"key":"c","text":"Nếu muốn tìm tất cả các bộ phim mà diễn viên “Lý Hùng” đã tham gia, cần kết nối 3 bảng: PHIM, DIENVIEN và VAIDIEN."},{"key":"d","text":"Nếu xóa một dòng trong bảng PHIM, để tránh lỗi ràng buộc toàn vẹn, cần đảm bảo các dòng liên quan trong bảng VAIDIEN đã được xóa trước."}]'::jsonb),
  ('ed3c1cad-eafa-58a1-bcbd-f1eed4eef400'::uuid, '11-F-CS', 'true_false_group'::public.question_type, 'van_dung'::public.cognitive_level, 'cs'::public.topic_track, '> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Bắc Ninh (Mã đề 0801)

Hàm sau đây thể hiện thuật toán sàng số nguyên tố (viết bằng ngôn ngữ Python hoặc C++):

**Python**
```python
def sangSNT(n):
    isPrime = [True] * (n + 1)
    isPrime[0] = isPrime[1] = False

    for i in range(2, int(n**0.5) + 1):
        if isPrime[i]:
            for j in range(i*i, n + 1, i):
                isPrime[j] = False

    # In ra các số nguyên tố
    for i in range(2, n + 1):
        if isPrime[i]:
            print(i, end='' '')
```

**C++**
```cpp
void sangSNT(int n) {
    vector<bool> isPrime(n + 1, true);
    isPrime[0] = isPrime[1] = false;

    for (int i = 2; i <= sqrt(n); ++i) {
        if (isPrime[i]) {
            for (int j = i * i; j <= n; j += i)
                isPrime[j] = false;
        }
    }
    // In ra các số nguyên tố
    for (int i = 2; i <= n; ++i) {
        if (isPrime[i])
            cout << i << " ";
    }
}
```

Sau khi tìm hiểu về hàm trên, một nhóm học sinh đưa ra nhận xét dưới đây:', '[{"key":"a","text":"Trong thuật toán sàng số nguyên tố, ta thường dùng mảng kiểu boolean để đánh dấu số nào là nguyên tố."},{"key":"b","text":"Thuật toán sàng bắt đầu từ số nguyên tố đầu tiên là 2."},{"key":"c","text":"Độ phức tạp không gian của thuật toán là O(n)."},{"key":"d","text":"Thuật toán trên in ra các số nguyên tố nhỏ hơn n."}]'::jsonb),
  ('8a20a927-c2a9-531b-92bb-cc0732ddd6be'::uuid, '11-F-ICT', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'ict'::public.topic_track, '> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Bắc Ninh (Mã đề 0801)

Cho cơ sở dữ liệu về quản lý đăng ký môn học của một trường đại học có cấu trúc gồm ba bảng sau:

- SINHVIEN (MaSV, TenSV, Lop): lưu thông tin sinh viên tương ứng mã sinh viên, tên sinh viên, lớp học.
- MONHOC (MaMH, TenMH, SoTinChi): lưu thông tin môn học tương ứng mã môn học, tên môn học, số tín chỉ.
- DANGKY (MaSV, MaMH, HocKy): lưu thông tin về việc sinh viên đăng ký môn học theo từng học kỳ tương ứng mã sinh viên, mã môn học, học kỳ.

Một số học sinh đã đưa ra các ý kiến về việc sử dụng các phần mềm cập nhật và khai thác cơ sở dữ liệu ở trên như sau:', '[{"key":"a","text":"Phần mềm Excel cho phép lọc được các bản ghi đã đăng ký ở “Học kỳ 1”."},{"key":"b","text":"Nếu các bảng dữ liệu (SINHVIEN, MONHOC, DANGKY) có thể lưu trong các trang tính riêng biệt thì Excel tự động đảm bảo tính toàn vẹn dữ liệu giữa các bảng, tức là: bạn xóa một sinh viên ở bảng SINHVIEN, thì các bản ghi liên quan ở bảng DANGKY cũng bị xóa và Excel có cảnh báo."},{"key":"c","text":"Để tìm danh sách các môn học mà một sinh viên đã đăng ký trong phần mềm quản trị cơ sở dữ liệu, cần thiết kế một truy vấn (Query) kết nối bảng DANGKY với bảng MONHOC."},{"key":"d","text":"Phần mềm quản trị cơ sở dữ liệu có thể tính tổng số tín chỉ của một học sinh đã đăng ký trong một kỳ dựa trên chỉ một bảng DANGKY."}]'::jsonb),
  ('00603820-5674-5d86-8b76-dfff3183c9c9'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Trà Vinh (Mã đề 0701)

Trong các khai báo cấu trúc văn bản HTML sau, khai báo nào dưới đây đúng cú pháp?', '[{"key":"A","text":"`<html><body><head><title></title></head></body></html>`"},{"key":"B","text":"`<html><head><title></title></head><body></body></html>`"},{"key":"C","text":"`<html><head><title<body></body>></title></head></html>`"},{"key":"D","text":"`<html><head</head><body>><title></title></body></html>`"}]'::jsonb),
  ('2b7dfdae-3ec6-5567-998c-7c32fa013289'::uuid, '12-F', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Trà Vinh (Mã đề 0701)

Phát biểu nào sau đây là đúng về đoạn mã HTML tạo siêu liên kết sau?

```html
<a href = ""> Trang web </a>
```', '[{"key":"A","text":"Đúng cú pháp, tuy nhiên khi nhấp chuột không chuyển đến vị trí khác."},{"key":"B","text":"Thừa thẻ đóng a."},{"key":"C","text":"Thiếu giá trị cho thuộc tính href trong thẻ a."},{"key":"D","text":"URL không đúng."}]'::jsonb),
  ('33ef8669-9480-5b4a-8630-4d5736527e51'::uuid, '12-A', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Trà Vinh (Mã đề 0701)

Khi học sinh gặp khó khăn trong việc hiểu bài học, phương pháp nào dưới đây là cách sử dụng AI hiệu quả để hỗ trợ việc học?', '[{"key":"A","text":"Nhờ AI làm toàn bộ bài tập mà không cần tự làm."},{"key":"B","text":"Sử dụng AI để sao chép bài giải và nộp mà không học."},{"key":"C","text":"Dùng AI để giải thích và cung cấp các ví dụ bổ sung về vấn đề học tập."},{"key":"D","text":"Sử dụng AI để thay thế hoàn toàn việc học từ thầy cô và bạn bè."}]'::jsonb),
  ('c9478736-234f-5971-a80a-fa9978b35819'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Trà Vinh (Mã đề 0701)

Thiết bị nào sau đây được sử dụng để kết nối các mạng LAN với nhau?', '[{"key":"A","text":"Access point."},{"key":"B","text":"Switch."},{"key":"C","text":"Firewall."},{"key":"D","text":"Router."}]'::jsonb),
  ('3eb32ebe-683d-5351-9508-e150908a6501'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Trà Vinh (Mã đề 0701)

Mạng LAN viết tắt của từ Local Area Network. Phương án nào sau đây là đúng khi nói về mạng LAN?', '[{"key":"A","text":"Là mạng diện rộng được dùng trong khu vực rộng lớn, tốc độ truyền tải cao."},{"key":"B","text":"Là mạng toàn cầu được dùng trong kết nối toàn thế giới, tốc độ truyền tải cao."},{"key":"C","text":"Là mạng cục bộ được dùng trong khu vực giới hạn nhất định, tốc độ truyền tải trung bình – thấp."},{"key":"D","text":"Là mạng cục bộ được dùng trong khu vực giới hạn nhất định, tốc độ truyền tải cao."}]'::jsonb),
  ('7671fbac-60c7-52d6-9082-d894a9aa10c0'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Trà Vinh (Mã đề 0701)

Phương án nào sau đây **KHÔNG** phải là đặc trưng cơ bản của Trí tuệ nhân tạo (AI)?', '[{"key":"A","text":"Khả năng học."},{"key":"B","text":"Khả năng lựa chọn tình huống."},{"key":"C","text":"Khả năng suy luận."},{"key":"D","text":"Khả năng hiểu ngôn ngữ."}]'::jsonb),
  ('44a23608-dc35-5ca2-8496-be8cc15d0478'::uuid, '12-D', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Trà Vinh (Mã đề 0701)

Giao tiếp trong không gian mạng **KHÔNG** có ưu điểm nào sau đây?', '[{"key":"A","text":"Khó xảy ra hiểu lầm."},{"key":"B","text":"Tiết kiệm thời gian và chi phí."},{"key":"C","text":"Mở rộng kết nối xã hội."},{"key":"D","text":"Công cụ giao tiếp đa dạng."}]'::jsonb),
  ('e7cd8902-9648-5371-aea1-12237f70844d'::uuid, '12-F', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Trà Vinh (Mã đề 0701)

Cho câu lệnh HTML:

```html
<p> <u> This is a <em> paragraph. </em> </u> </p>
```

Phương án nào dưới đây mô tả đúng kết quả hiển thị trên trình duyệt?', '[{"key":"A","text":"Toàn bộ dòng chữ in đậm và gạch chân, riêng chữ “paragraph.” in nghiêng."},{"key":"B","text":"Chữ “This is a” in đậm, chữ “paragraph.” bình thường, không gạch chân."},{"key":"C","text":"Toàn bộ dòng chữ gạch chân, riêng chữ “paragraph.” in đậm và in nghiêng."},{"key":"D","text":"Toàn bộ dòng chữ gạch chân, riêng chữ “paragraph.” in nghiêng."}]'::jsonb),
  ('1939fe08-203f-5fb4-9306-5828ef28985c'::uuid, '12-D', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Trà Vinh (Mã đề 0701)

Khi đọc được một bài viết hoặc thông tin có thể là tin đồn hoặc tin giả trên mạng xã hội, hành động nào sau đây nên thực hiện để phản ánh tính nhân văn?', '[{"key":"A","text":"Phản bác và chỉ trích tác giả của bài viết."},{"key":"B","text":"Kiểm tra và xác minh thông tin trước khi chia sẻ."},{"key":"C","text":"Phản ứng mạnh mẽ và kêu gọi mọi người cùng phản bác."},{"key":"D","text":"Lan truyền thông tin mà không cần xác nhận tính chính xác."}]'::jsonb),
  ('c75df679-988d-5e91-b8a3-6566c7616208'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Trà Vinh (Mã đề 0701)

Giao thức nào sau đây dùng để truyền tải tệp giữa máy tính và máy chủ?', '[{"key":"A","text":"FPT."},{"key":"B","text":"TCP/IP."},{"key":"C","text":"HTTP."},{"key":"D","text":"FTP."}]'::jsonb),
  ('92fc1848-5ee2-5697-a56e-8d4f9dc83606'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Trà Vinh (Mã đề 0701)

Đoạn mã HTML nào sau đây phù hợp để chèn tệp ảnh mon_ngon.jpg vào một trang web?', '[{"key":"A","text":"`<img url=\"mon_ngon.jpg\" alt=\"Mô tả ảnh\">`"},{"key":"B","text":"`<image src=\"mon_ngon.jpg\" alt=\"Mô tả ảnh\">`"},{"key":"C","text":"`<image link=\"mon_ngon.jpg\" alt=\"Món ngon nhất\">`"},{"key":"D","text":"`<img src=\"mon_ngon.jpg\" alt=\"Món ngon nhất\">`"}]'::jsonb),
  ('fcca11b7-0ad7-58b7-818a-facce4d28a5b'::uuid, '12-A', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Trà Vinh (Mã đề 0701)

Với sự phát triển của AI, trong tương lai việc làm nào sau đây có thể **KHÔNG** cần con người thực hiện?', '[{"key":"A","text":"Bác sĩ tâm lí."},{"key":"B","text":"Vận động viên."},{"key":"C","text":"Giáo viên."},{"key":"D","text":"Nhân viên tư vấn."}]'::jsonb),
  ('6f972e4a-3a02-51f8-9bcf-546fa7c74a7b'::uuid, '11-F-ICT', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'ict'::public.topic_track, '> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Trà Vinh (Mã đề 0701)

Cho cơ sở dữ liệu của một cửa hàng vật liệu xây dựng với 3 bảng, có cấu trúc như sau:

- MAT_HANG (ma_mh, ten_mh, don_gia) lưu thông tin: mã mặt hàng, tên mặt hàng, đơn giá.
- KHACH_HANG (ma_kh, ten_kh, dia_chi, so_dt) lưu thông tin: mã khách hàng, tên khách hàng, địa chỉ, số điện thoại.
- BAN_HANG (stt, ma_mh, ma_kh, ngay_ban, so_luong) lưu thông tin: số thứ tự, mã mặt hàng, mã khách hàng, ngày bán, số lượng.

Một nhân viên đã đưa ra các nhận định sau đây:', '[{"key":"a","text":"Trường ten_mh là một trường tương ứng với một cột của bảng MAT_HANG."},{"key":"b","text":"Cơ sở dữ liệu trên là một cơ sở dữ liệu tập trung vì cửa hàng này không có các đại lí khác."},{"key":"c","text":"Câu lệnh SQL sau đây liệt kê mã mặt hàng, tên mặt hàng của những mặt hàng có đơn giá lớn hơn 10000:\n```sql\nSELECT ma_mh, ten_mh, don_gia\nFROM MAT_HANG\nWHERE don_gia > 10000\n```"},{"key":"d","text":"Trường stt là khóa chính của bảng BAN_HANG."}]'::jsonb),
  ('dba30e9b-f22b-5ed5-b764-63685107c746'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Bến Tre (Mã đề 0501)

Để thiết lập tiêu đề hiển thị trên thanh tiêu đề của trình duyệt khi thiết kế một trang web, cần sử dụng thẻ HTML nào và đặt nó ở đâu?', '[{"key":"A","text":"`<title> Tiêu đề trang web </title>` đặt trong thẻ `<head>`"},{"key":"B","text":"`<h1> Tiêu đề trang web </h1>` đặt trong thẻ `<body>`"},{"key":"C","text":"`<header> Tiêu đề trang web </header>` đặt trong thẻ `<head>`"},{"key":"D","text":"`<meta title=\"Tiêu đề trang web\">` đặt trong thẻ `<head>`"}]'::jsonb),
  ('9d215849-8b9a-5513-b314-b5f7d9e3c2dd'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Bến Tre (Mã đề 0501)

Yếu tố nào sau đây là cần thiết để đảm bảo việc giao tiếp hiệu quả và chính xác giữa các máy tính và thiết bị trong một mạng?', '[{"key":"A","text":"Giao dịch mạng (Network transactions)."},{"key":"B","text":"Giao thức mạng (Network protocol)."},{"key":"C","text":"Giao thông mạng (Network traffic)."},{"key":"D","text":"Giao tiếp mạng (Network communication)."}]'::jsonb),
  ('42c01e90-8d7b-54a0-b974-fd90b49a296b'::uuid, '12-A', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Bến Tre (Mã đề 0501)

Trí tuệ nhân tạo (AI) khi thu thập và xử lý thông tin cá nhân có thể gây ảnh hưởng đến quyền riêng tư của người dùng theo cách nào dưới đây?', '[{"key":"A","text":"Gây ra tình trạng thu thập và lạm dụng dữ liệu cá nhân."},{"key":"B","text":"Tối ưu hóa quy trình sản xuất."},{"key":"C","text":"Tăng cường bảo mật dữ liệu."},{"key":"D","text":"Cải thiện giao tiếp giữa các thiết bị."}]'::jsonb),
  ('47eebbd4-f6e4-5294-a062-5f35cd8fd732'::uuid, '12-D', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Bến Tre (Mã đề 0501)

Để bảo vệ và gìn giữ tính nhân văn trong không gian mạng, hành động nào sau đây là cần thiết nhất đối với người dùng?', '[{"key":"A","text":"Nhận thức và tôn trọng sự đa dạng trong quan điểm của người khác."},{"key":"B","text":"Tham gia vào các cuộc tranh luận mà không cân nhắc đến ý kiến của đối phương."},{"key":"C","text":"Chỉ chia sẻ những thông tin mà bản thân cho là đúng mà không kiểm tra tính xác thực."},{"key":"D","text":"Tránh giao tiếp với những người có quan điểm trái ngược."}]'::jsonb),
  ('404a9a7e-f69d-5197-997f-7d20b517761e'::uuid, '12-G', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Bến Tre (Mã đề 0501)

Trong trường hợp máy tính không thể kết nối với internet, phương án nào dưới đây **KHÔNG** phải là một bước xử lý thông thường mà một kỹ thuật viên Công nghệ Thông tin nên thực hiện?', '[{"key":"A","text":"Kiểm tra kết nối mạng."},{"key":"B","text":"Kiểm tra cài đặt IP."},{"key":"C","text":"Cài đặt lại hệ điều hành."},{"key":"D","text":"Liên hệ với nhà cung cấp dịch vụ mạng."}]'::jsonb),
  ('b205afdf-7803-57c5-af27-fe142ae374df'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Bến Tre (Mã đề 0501)

Thẻ `<head>` trong cấu trúc trang HTML có vai trò quan trọng nào sau đây trong việc tổ chức thông tin trang web?', '[{"key":"A","text":"Chứa nội dung chính mà người dùng thấy trên trang."},{"key":"B","text":"Cung cấp thông tin meta, tiêu đề và liên kết đến các tài nguyên bên ngoài."},{"key":"C","text":"Quản lý định dạng của văn bản và hình ảnh trong trang."},{"key":"D","text":"Tạo ra các phần tử tương tác như biểu mẫu và nút bấm."}]'::jsonb),
  ('72a69b7f-6a2e-57e6-ba80-4684cd1f1759'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Bến Tre (Mã đề 0501)

Trong các chức năng sau đây, đâu là mô tả chính xác về vai trò của một Access Point trong mạng?', '[{"key":"A","text":"Kết nối thiết bị không dây vào mạng có dây qua Wi-Fi."},{"key":"B","text":"Phân phối địa chỉ IP cho các thiết bị kết nối trong mạng."},{"key":"C","text":"Định tuyến dữ liệu giữa các mạng khác nhau."},{"key":"D","text":"Bảo mật dữ liệu khi truyền qua mạng Internet."}]'::jsonb),
  ('0751d100-f173-50b9-a531-6213906a6c55'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Bến Tre (Mã đề 0501)

Trong thiết kế trang web, CSS đóng vai trò quan trọng trong việc nào sau đây?', '[{"key":"A","text":"Tinh chỉnh giao diện và kiểu dáng cho trang web."},{"key":"B","text":"Định nghĩa cấu trúc HTML cho trang web."},{"key":"C","text":"Cải thiện hiệu suất tải trang web."},{"key":"D","text":"Lưu trữ và quản lý dữ liệu người dùng."}]'::jsonb),
  ('af181b7d-dd3a-51e6-a183-1dc3f626b1fd'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Bến Tre (Mã đề 0501)

Trong mạng máy tính, giao thức IP thực hiện chức năng quan trọng nào dưới đây?', '[{"key":"A","text":"Kiểm soát tốc độ truyền dữ liệu trong mạng nội bộ."},{"key":"B","text":"Định tuyến và truyền dữ liệu giữa các thiết bị trong mạng."},{"key":"C","text":"Cung cấp kết nối vật lý giữa các thiết bị."},{"key":"D","text":"Mã hóa dữ liệu để bảo mật thông tin."}]'::jsonb),
  ('d70edd09-fbf0-5d04-ae7f-c1e54df25298'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Bến Tre (Mã đề 0501)

Trong CSS, cú pháp nào dưới đây được sử dụng để khai báo một phần tử hiển thị theo dạng khối?', '[{"key":"A","text":"`display: inline;`"},{"key":"B","text":"`display: block;`"},{"key":"C","text":"`display: list-item;`"},{"key":"D","text":"`display: none;`"}]'::jsonb),
  ('877cc816-65a0-5d4a-a712-63f7f49e0fa4'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Bến Tre (Mã đề 0501)

Cấu trúc cơ bản của một trang web HTML bao gồm các phần tử nào sau đây?', '[{"key":"A","text":"`<title>`, `<link>`, `<meta>`"},{"key":"B","text":"`<div>`, `<span>`, `<table>`"},{"key":"C","text":"`<header>`, `<footer>`, `<article>`"},{"key":"D","text":"`<html>`, `<head>`, `<body>`"}]'::jsonb),
  ('2ca20d1b-caea-534e-afce-cbf6ecab3b83'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Bến Tre (Mã đề 0501)

Lĩnh vực nào của trí tuệ nhân tạo (AI) chuyên xử lý các tác vụ liên quan đến việc thu nhận, phân tích và nhận dạng hình ảnh từ thế giới thực?', '[{"key":"A","text":"Thị giác máy tính."},{"key":"B","text":"Học máy."},{"key":"C","text":"AI tạo sinh."},{"key":"D","text":"Xử lý ngôn ngữ tự nhiên."}]'::jsonb),
  ('81c6bfcc-8362-50e8-bf30-db9acb938903'::uuid, '12-A', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Bến Tre (Mã đề 0501)

Trong các khả năng sau đây, đâu là đặc điểm nổi bật giúp trí tuệ nhân tạo (AI) vượt trội hơn con người trong một số lĩnh vực ứng dụng?', '[{"key":"A","text":"Hiểu và đồng cảm."},{"key":"B","text":"Làm việc liên tục không nghỉ."},{"key":"C","text":"Phân tích thông tin nhanh."},{"key":"D","text":"Sáng tạo và đổi mới."}]'::jsonb),
  ('6e327ff1-a237-5bc4-9e58-2b30d55010a8'::uuid, '12-B', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Bến Tre (Mã đề 0501)

Trong các thiết bị mạng sau đây, thiết bị nào có chức năng xác định cổng kết nối và thiết lập kênh truyền tạm thời để truyền dữ liệu giữa hai thiết bị trong mạng cục bộ (LAN)?', '[{"key":"A","text":"Hub."},{"key":"B","text":"Modem."},{"key":"C","text":"Switch."},{"key":"D","text":"Router."}]'::jsonb),
  ('57165d52-c1cb-56bc-b2bd-c64dc04d6852'::uuid, '12-F', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Bến Tre (Mã đề 0501)

Khi muốn gộp hai ô tiêu đề "Sản phẩm" và "Loại hàng" thành một ô duy nhất ở hàng tiêu đề trên cùng của bảng, sử dụng đoạn mã HTML nào sau đây?', '[{"key":"A","text":"`<th colspan=\"2\">Sản phẩm - Loại hàng</th>`"},{"key":"B","text":"`<th rowspan=\"2\">Sản phẩm - Loại hàng</th>`"},{"key":"C","text":"`<td merge=\"2\">Sản phẩm - Loại hàng</td>`"},{"key":"D","text":"`<tr colspan=\"2\"><th>Sản phẩm - Loại hàng</th></tr>`"}]'::jsonb),
  ('b8268c89-a38a-5576-a676-08e1e1786303'::uuid, '12-D', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Bến Tre (Mã đề 0501)

Khi gặp phải ý kiến trái chiều trong không gian mạng, hành động nào sau đây thể hiện ứng xử văn minh và tôn trọng nhất?', '[{"key":"A","text":"Lắng nghe và tôn trọng ý kiến của người khác."},{"key":"B","text":"Tự tin bác bỏ tất cả ý kiến khác với quan điểm của mình."},{"key":"C","text":"Để lại những bình luận thô lỗ trên mạng xã hội."},{"key":"D","text":"Phản đối quyết liệt mà không lắng nghe lý do của người khác."}]'::jsonb),
  ('990ea3ca-ae24-5b41-8f72-bdf23b9b9a51'::uuid, '12-G', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Bến Tre (Mã đề 0501)

Trong quy trình phát triển phần mềm, mỗi thành viên đều đảm nhận một vai trò cụ thể để đảm bảo sản phẩm đạt chất lượng cao nhất. Công việc chính của người kiểm thử phần mềm (người chịu trách nhiệm kiểm tra và phát hiện lỗi của phần mềm trước khi đưa vào sử dụng) là gì?', '[{"key":"A","text":"Viết mã nguồn cho phần mềm."},{"key":"B","text":"Quản lý dự án phát triển phần mềm."},{"key":"C","text":"Chạy thử phần mềm để tìm lỗi."},{"key":"D","text":"Thiết kế giao diện người dùng."}]'::jsonb),
  ('9bb3fd2a-1ad4-5d50-9798-fee61b6f1bb5'::uuid, '11-F-CS', 'true_false_group'::public.question_type, 'van_dung'::public.cognitive_level, 'cs'::public.topic_track, '> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Bến Tre (Mã đề 0501)

Hà đang thực hiện một bài tập lập trình trong một khóa học. Cô viết một hàm để tính tổng các số chẵn trong một danh sách các số nguyên. Dưới đây là mã nguồn của hàm:

**Python**
```python
def sum_even(numbers):
    total = 0
    for num in numbers:
        if num % 2 == 0:
            total += num
    return total
```

**C++**
```cpp
int sum_even(vector<int>& numbers) {
    int total = 0;
    for (int num : numbers)
        if (num % 2 == 0)
            total += num;
    return total;
}
```

Một số bạn học sinh đưa ra các nhận xét sau:', '[{"key":"a","text":"Hàm trên thể hiện một thuật toán tính tổng các số chẵn trong danh sách các số nguyên."},{"key":"b","text":"Hàm tính tổng các số chẵn trong danh sách có độ phức tạp thời gian là O(n)."},{"key":"c","text":"Hàm trên chỉ tính tổng các số âm trong danh sách."},{"key":"d","text":"Nếu mảng numbers = [1, 2, 3, 4, 5] thì hàm sẽ trả về 10."}]'::jsonb),
  ('8e445167-3acb-5224-8bb6-817efcc9d9f2'::uuid, '12-D', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Quảng Ninh (Mã đề 0801)

Ý kiến nào sau đây là **không** phù hợp khi nói về kỹ năng giao tiếp trong không gian mạng?', '[{"key":"A","text":"Có thể cải thiện kỹ năng nói và viết vì được tự do thể hiện bản thân."},{"key":"B","text":"Có thể làm giảm kỹ năng viết, sai chính tả, sai ngữ pháp, viết tắt tùy tiện."},{"key":"C","text":"Có thể thiếu tập trung, bị phân tán, giảm hiệu quả tương tác."},{"key":"D","text":"Có thể giảm nhẹ các rào cản như tính nhút nhát, e dè ở bước đầu giao tiếp."}]'::jsonb),
  ('c94482dc-50ad-521c-87b5-d90ad4b3121f'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Quảng Ninh (Mã đề 0801)

Trong các thẻ HTML sau đây, thẻ nào được sử dụng để chèn một hình ảnh vào trang web?', '[{"key":"A","text":"`<img>`"},{"key":"B","text":"`<src>`"},{"key":"C","text":"`<image>`"},{"key":"D","text":"`<picture>`"}]'::jsonb),
  ('f83d7249-62d8-50e4-9f97-13488343eb25'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Quảng Ninh (Mã đề 0801)

Giao thức nào sau đây sử dụng để truyền tải dữ liệu các trang web?', '[{"key":"A","text":"HTTP."},{"key":"B","text":"IP."},{"key":"C","text":"FTP."},{"key":"D","text":"SMTP."}]'::jsonb),
  ('79ad733d-28ab-53ef-9c51-3eb79b05d09e'::uuid, '12-B', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Quảng Ninh (Mã đề 0801)

Phương án nào sau đây là tối ưu nhất để truyền dữ liệu từ máy tính A sang máy tính B trong mạng LAN khi không sử dụng thiết bị USB?', '[{"key":"A","text":"Gửi dữ liệu qua email rồi tải xuống trên máy tính B."},{"key":"B","text":"Sao chép dữ liệu ra ổ đĩa D rồi truy cập từ máy tính B."},{"key":"C","text":"Chia sẻ thư mục (File Sharing) trên hệ điều hành để máy tính B có thể truy cập dữ liệu từ máy tính A."},{"key":"D","text":"Đặt lại địa chỉ IP của cả hai máy để chúng có thể kết nối nhanh hơn."}]'::jsonb),
  ('4b70f5f9-4eb5-5595-b843-90e543fb1f10'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Quảng Ninh (Mã đề 0801)

Lĩnh vực nào sau đây **không** phải là lĩnh vực nghiên cứu phát triển Trí tuệ nhân tạo?', '[{"key":"A","text":"Phần cứng máy tính."},{"key":"B","text":"Thị giác máy tính."},{"key":"C","text":"Học máy."},{"key":"D","text":"AI tạo sinh."}]'::jsonb),
  ('031e78b8-bdec-501a-baac-68209eebe155'::uuid, '10-F', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Quảng Ninh (Mã đề 0801)

Chọn một trong hai ngôn ngữ Python hoặc C++ để xem xét đoạn chương trình sau:

**Python**
```python
x = 8
y = x // 3
z = y - x % y
print(x * z)
```

**C++**
```cpp
int x = 8;
int y = x / 3;
int z = y - x % y;
cout << x * z;
```

Phương án nào dưới đây là kết quả hiển thị trên màn hình sau khi thực hiện đoạn chương trình trên?', '[{"key":"A","text":"-1"},{"key":"B","text":"16"},{"key":"C","text":"0"},{"key":"D","text":"-16"}]'::jsonb),
  ('ccfb07c6-a66f-547f-b416-6e3789590537'::uuid, '12-D', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Quảng Ninh (Mã đề 0801)

Phát biểu nào dưới đây **sai** khi nói về mã hoá dữ liệu?', '[{"key":"A","text":"Các thông tin sẽ được an toàn tuyệt đối sau khi đã được mã hoá."},{"key":"B","text":"Mã hóa dữ liệu để bảo vệ tính bí mật của dữ liệu."},{"key":"C","text":"Mã hóa dữ liệu là quá trình chuyển đổi dữ liệu sang một định dạng khác."},{"key":"D","text":"Mã hoá dữ liệu để giảm khả năng rò rỉ thông tin."}]'::jsonb),
  ('4e3405de-e965-5938-936b-a38ae1ca972d'::uuid, '12-D', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Quảng Ninh (Mã đề 0801)

Hành vi giả mạo tài khoản của người khác trên mạng xã hội vi phạm vấn đề nào dưới đây?', '[{"key":"A","text":"Quyền sở hữu trí tuệ."},{"key":"B","text":"Quyền tự do thông tin."},{"key":"C","text":"Quyền bảo vệ danh tính cá nhân."},{"key":"D","text":"Quyền bình đẳng giới."}]'::jsonb),
  ('9cd0b6af-f2d1-590b-a011-85d8c1cc2025'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Quảng Ninh (Mã đề 0801)

Trong HTML, thẻ nào sau đây dùng để xác định một bảng (table)?', '[{"key":"A","text":"`<th>`"},{"key":"B","text":"`<table>`"},{"key":"C","text":"`<tr>`"},{"key":"D","text":"`<td>`"}]'::jsonb),
  ('c7c451eb-7def-5842-bd78-8b2de47d54e6'::uuid, '12-F', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Quảng Ninh (Mã đề 0801)

Phương án nào sau đây được sử dụng để tất cả các phần tử `<p>` thuộc class “highlight” có chữ in đậm và màu xanh dương?', '[{"key":"A","text":"`p.highlight {font-weight: bold; color: blue;}`"},{"key":"B","text":"`.highlight-p {font-weight: bold; color: blue;}`"},{"key":"C","text":"`p.#highlight {font-weight: bold; color: blue;}`"},{"key":"D","text":"`.highlight p {font-weight: bold; color: blue;}`"}]'::jsonb),
  ('09648fbc-bdbd-58af-bdfb-2a67a65b2f89'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Quảng Ninh (Mã đề 0801)

Phần chứa nội dung hiển thị chính của trang web nằm ở trong cặp thẻ HTML nào dưới đây?', '[{"key":"A","text":"`<title> … </title>`"},{"key":"B","text":"`<body> … </body>`"},{"key":"C","text":"`<head> … </head>`"},{"key":"D","text":"`<meta> … </meta>`"}]'::jsonb),
  ('39e72b92-41b4-500e-a34b-c27be1ae5edd'::uuid, '12-D', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Quảng Ninh (Mã đề 0801)

Hành vi nào dưới đây thể hiện ứng xử văn minh trên môi trường số?', '[{"key":"A","text":"Chế giễu, công kích người khác khi không đồng ý với quan điểm của họ."},{"key":"B","text":"Đăng tải thông tin cá nhân của người khác mà không có sự cho phép."},{"key":"C","text":"Sử dụng lời lẽ lịch sự, tôn trọng khi bình luận trên mạng xã hội."},{"key":"D","text":"Chia sẻ mọi thông tin nhận được mà không cần kiểm chứng."}]'::jsonb),
  ('0721fe48-e6ca-52c6-9d8a-6e3da84d4ccb'::uuid, '12-B', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Quảng Ninh (Mã đề 0801)

Một văn phòng có 20 máy tính kết nối vào mạng nội bộ (LAN) qua Switch 24 cổng. Nay văn phòng cần mở rộng mạng để kết nối thêm 10 máy tính phục vụ công việc.

Dưới đây là một số nhận định về cách mở rộng mạng:', '[{"key":"a","text":"Có thể sử dụng Access Point để kết nối 10 máy tính mới vào mạng LAN qua Wi-Fi, nếu các máy có hỗ trợ kết nối không dây."},{"key":"b","text":"Sử dụng Hub thay vì Switch để tốc độ và hiệu suất mạng nhanh hơn do Hub giúp truyền dữ liệu nhanh hơn."},{"key":"c","text":"Có thể sử dụng một Switch 16 cổng để mở rộng mạng, sau đó kết nối Switch mới với Switch cũ bằng cáp mạng."},{"key":"d","text":"Có thể mở rộng mạng bằng cách kết nối nhiều Switch lại với nhau để tăng số lượng cổng mạng cần dùng."}]'::jsonb),
  ('025174c2-3d61-580f-97f4-1a6a8fa6c0c3'::uuid, '11-F', 'true_false_group'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Quảng Ninh (Mã đề 0801)

Trong một buổi thực hành cơ sở dữ liệu, giáo viên yêu cầu học sinh thiết kế và thực hiện một hệ thống quản lý thư viện đơn giản. Hệ thống này sử dụng ba bảng dữ liệu như sau:

- SACH (MaSach, TenSach, TacGia, NamXuatBan) – lưu thông tin mã sách, tên sách, tác giả, năm xuất bản.
- DOCGIA (MaDG, HoTen, DiaChi) – lưu thông tin mã độc giả, họ tên, địa chỉ.
- MUONSACH (MaDG, MaSach, NgayMuon, NgayTra) – lưu thông tin mã độc giả, mã sách, ngày mượn, ngày trả sách.

Một nhóm học sinh được giao nhiệm vụ phân tích hệ thống và đưa ra các nhận định sau:', '[{"key":"a","text":"TenSach là một trường (cột) trong bảng SACH."},{"key":"b","text":"MaSach là khóa chính của bảng SACH đồng thời là khóa ngoài của bảng MUONSACH."},{"key":"c","text":"Để hiển thị thông tin các cuốn sách gồm MaSach, TenSach, NamXuatBan của tác giả “Nguyễn Nhật Ánh”, học sinh sử dụng câu lệnh SQL dưới đây:\n```sql\nSELECT MaSach, TenSach, NamXuatBan\nFROM SACH\nWHERE TacGia = \"Nguyễn Nhật Ánh\";\n```"},{"key":"d","text":"Để hiển thị danh sách gồm Họ tên độc giả, Địa chỉ của các độc giả mượn sách vào ngày 09/4/2025, học sinh sử dụng câu lệnh SQL dưới đây:\n```sql\nSELECT DOCGIA.HoTen, DOCGIA.DiaChi\nFROM DOCGIA INNER JOIN MUONSACH ON DOCGIA.MaDG = MUONSACH.MaDG\nWHERE MUONSACH.NgayMuon >= #09/4/2025#;\n```"}]'::jsonb),
  ('c0e61abb-ed0d-56f6-b817-151a6e9fe69d'::uuid, '12-F-CS', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'cs'::public.topic_track, '> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Quảng Ninh (Mã đề 0801)

Một ứng dụng nhận dạng chữ viết nhờ học máy, đầu vào là tệp ảnh văn bản, đầu ra là tệp văn bản, các kí tự xuất hiện trong tệp ảnh đầu vào sẽ được ứng dụng chuyển thành mã Unicode. Theo hướng dẫn, ứng dụng sử dụng mô hình học máy nhận diện ảnh kí tự và có thể được huấn luyện lại mô hình trên tập dữ liệu mới được gán nhãn do người dùng đưa vào.

Một số bạn học sinh đưa ra các ý kiến sau:', '[{"key":"a","text":"Ứng dụng không cần tập dữ liệu kiểm thử mà vẫn hoạt động được bình thường."},{"key":"b","text":"Nhận dạng chữ viết là một trong những ứng dụng phổ biến của học máy."},{"key":"c","text":"Phương pháp học máy mà ứng dụng trên sử dụng là học máy không giám sát."},{"key":"d","text":"Ứng dụng trên sử dụng nhận dạng chữ viết ở chế độ “tĩnh”."}]'::jsonb),
  ('3d85b5aa-2e6e-575c-88d3-f05868d242f4'::uuid, '11-F-CS', 'true_false_group'::public.question_type, 'van_dung'::public.cognitive_level, 'cs'::public.topic_track, '> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Quảng Ninh (Mã đề 0801)

Chọn một trong hai ngôn ngữ Python hoặc C++ để tìm hiểu một hàm dưới đây:

**Python**
```python
def exam(a, n):
    for i in range(n // 2):
        a[i], a[n-i-1] = a[n-i-1], a[i]
```

**C++**
```cpp
void exam(int a[], int n) {
    for (int i = 0; i < n / 2; i++) {
        int temp = a[i];
        a[i] = a[n - i - 1];
        a[n - i - 1] = temp;
    }
}
```

Một số bạn học sinh nhận xét về hàm trên như sau:', '[{"key":"a","text":"Hàm trên không làm thay đổi thứ tự ban đầu các phần tử của danh sách a."},{"key":"b","text":"Hàm thể hiện một thuật toán đệ quy."},{"key":"c","text":"Hàm trên có độ phức tạp thuật toán là O(n²)."},{"key":"d","text":"Nếu danh sách a ban đầu là [1, 2, 3, 4, 5] thì danh sách a sau khi gọi hàm sẽ là [5, 4, 3, 2, 1]."}]'::jsonb),
  ('6e1f7551-9e24-54d6-aaad-77bedadbb0e7'::uuid, '12-F-ICT', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'ict'::public.topic_track, '> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Quảng Ninh (Mã đề 0801)

Một nhóm phát triển của công ty thương mại điện tử đang xây dựng một trang web hiển thị danh sách 100 sản phẩm. Mỗi sản phẩm có 3 thông tin: tên sản phẩm, giá bán và mô tả ngắn gọn. Lập trình viên trong nhóm sử dụng thẻ `<table>` trong HTML để hiển thị danh sách này. Sau khi xem xét, nhóm phát triển đã đưa ra một số nhận định sau:', '[{"key":"a","text":"Bảng HTML không thể căn chỉnh cột theo ý muốn, mà chỉ có thể hiển thị mặc định của trình duyệt."},{"key":"b","text":"Sử dụng thẻ `<th>` cho hàng đầu tiên giúp hiển thị tiêu đề cột rõ ràng và dễ đọc hơn."},{"key":"c","text":"Để bảng hiển thị đẹp hơn, nên sử dụng CSS thay vì thêm thuộc tính border trực tiếp trong thẻ `<table>`."},{"key":"d","text":"Nếu thêm một sản phẩm mới, cần bổ sung một hàng (`<tr>`) chứa ba cột (`<td>`) tương ứng."}]'::jsonb),
  ('0e06ae40-18b5-5082-9f97-b5910db498b5'::uuid, '11-F-ICT', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'ict'::public.topic_track, '> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Quảng Ninh (Mã đề 0801)

Một cửa hàng triển khai hệ thống quản lý việc kinh doanh. Trong cơ sở dữ liệu quản lý này có 3 bảng với cấu trúc như sau:

- KHACHHANG (MaKH, Hoten, Ngaysinh, Gioitinh, Diachi, SoDT) lưu thông tin mã khách hàng, họ và tên, ngày sinh, giới tính, địa chỉ và số điện thoại.
- MATHANG (Mahang, Tenhang, Dongia) lưu thông tin mã mặt hàng, tên mặt hàng và đơn giá.
- HOADON (Sodon, MaKH, Mahang, Soluong, Ngaygiao) lưu thông tin số hóa đơn, mã khách hàng, mã mặt hàng, số lượng và ngày giao hàng.

Một số nhân viên của cửa hàng thảo luận về việc sử dụng hệ thống này như sau:', '[{"key":"a","text":"Hệ quản trị cơ sở dữ liệu cho phép lưu trữ, quản lý và truy vấn dữ liệu một cách có hệ thống thông qua các bảng liên kết với nhau."},{"key":"b","text":"Mỗi bảng trong cơ sở dữ liệu phải được lưu trữ trong một tệp riêng biệt, không thể gộp chung vào một tệp duy nhất."},{"key":"c","text":"Hệ quản trị cơ sở dữ liệu chỉ có thể truy xuất dữ liệu từ một bảng duy nhất trong mỗi truy vấn, không thể lấy dữ liệu từ nhiều bảng cùng lúc."},{"key":"d","text":"Trong phần mềm hệ quản trị cơ sở dữ liệu, để trích xuất được thông tin gồm họ và tên khách hàng, tên mặt hàng, số lượng, ngày giao hàng cần thực hiện truy vấn có liên kết cả 3 bảng trên thông qua các thuộc tính khóa."}]'::jsonb)
) AS v(id, topic_code, question_type, cognitive_level, track, content_md, options)
JOIN public.topics t ON t.code = v.topic_code AND t.track = v.track
ON CONFLICT (id) DO NOTHING;

INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
SELECT v.question_id, v.correct_answer, v.explanation_md
FROM (VALUES
  ('fad22abd-3cf1-5eb1-a697-78e9970ba330'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: `body { background: blue; }`'),
  ('5e7a9a22-cbfe-5e0e-99df-4a2a92d296ce'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: 15'),
  ('ce3d245c-ee10-5f4a-923a-9335dd8fbf91'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: 14'),
  ('d7c11091-460c-5973-8311-33c82e52f7be'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Giúp con người nâng cao kĩ năng giao tiếp.'),
  ('5997d463-1c01-5143-8a87-c37a3987d4fd'::uuid, '{"a":true,"b":true,"c":false,"d":false}'::jsonb, 'a) Đúng. b) Đúng. c) Sai. d) Sai.'),
  ('c365be8b-3ce2-5daf-bd32-79c5887a2df1'::uuid, '{"a":false,"b":false,"c":true,"d":true}'::jsonb, 'a) Sai. b) Sai. c) Đúng. d) Đúng.'),
  ('4eaf328b-53c7-5060-8ead-50c53117dfc6'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Đảm bảo tính bảo mật dữ liệu.'),
  ('f1851f32-9db3-5bea-8e3f-53c70e32d672'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Phản biện đối với hành vi không phù hợp.'),
  ('81d026c1-4bee-5b93-b837-fa6e35ab95bf'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: `<a href="https://facebook.com"> <img src="fb.png"> </a>`'),
  ('01a0afc2-248f-5bee-8a5b-93960dcb958e'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: `border: 1px solid black;`'),
  ('0bee7c2f-09dd-5a42-a13a-e4003c0c3345'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: “Khoa học tự nhiên” màu xanh lá.'),
  ('fa1d7045-7349-5441-870c-dcd501b0d5eb'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Đảm bảo hệ thống hoạt động ổn định.'),
  ('ff84bf66-945c-5191-bfb1-4f0900d08312'::uuid, '{"a":true,"b":true,"c":false,"d":false}'::jsonb, 'a) Đúng. b) Đúng. c) Sai. d) Sai.'),
  ('918e103b-3629-5db8-b047-96489755b575'::uuid, '{"a":false,"b":false,"c":true,"d":true}'::jsonb, 'a) Sai. b) Sai. c) Đúng. d) Đúng.'),
  ('a9d26b9c-6229-504a-8d85-d74158ecaa3b'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: 15'),
  ('d336843c-e61c-5734-aa82-b88cf8b04b90'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: `<input type="date">`'),
  ('15d68e7a-713c-56b1-b9f8-2dbb32fb99e2'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: `<audio>`'),
  ('46b51de4-3926-5ea5-967d-9fd57f6b720e'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Đảm bảo an toàn cho hệ thống và dữ liệu.'),
  ('2f59898f-c4cb-5cfd-a864-2a1f18f59a50'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Cảm nhận cảm xúc.'),
  ('4495a89b-541c-53ab-90d9-61023f8343b2'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Không chắc chắn xác định đối tượng giao tiếp một cách rõ ràng, chính xác.'),
  ('fd89c23a-3049-5a78-811f-868d3f9394b8'::uuid, '{"a":true,"b":true,"c":false,"d":false}'::jsonb, 'a) Đúng. b) Đúng. c) Sai. d) Sai.'),
  ('aeff85f1-b1fc-540a-8a70-8cfd0b8ee9d8'::uuid, '{"a":false,"b":false,"c":true,"d":true}'::jsonb, 'a) Sai. b) Sai. c) Đúng. d) Đúng.'),
  ('f5eb0d6b-6535-5e67-982a-32fbac3c4e90'::uuid, '{"a":true,"b":true,"c":false,"d":false}'::jsonb, 'a) Đúng. b) Đúng. c) Sai. d) Sai.'),
  ('1f1d74f4-aa33-5a0b-873b-4fedaade3f45'::uuid, '{"a":false,"b":true,"c":true,"d":false}'::jsonb, 'a) Sai. b) Đúng. c) Đúng. d) Sai.'),
  ('5ad069d0-ffc7-556e-9587-4bdb12e94208'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Gửi tin nhắn riêng đề nghị họ tắt mic trong lúc không phát biểu.'),
  ('2bab57dc-ed5f-59a5-80f0-4cf5d8ed4f87'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: `<li>`'),
  ('ee06326a-d807-572d-9e97-d9b5fa06f293'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Kết nối với mạng.'),
  ('2e9236c9-f1d1-5c80-a990-aee0b8f5ccdc'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: `<table><tr><th></th></tr><tr><td></td></tr></table>`'),
  ('dd49be2e-0877-5bd8-aad3-5809ce931b43'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Yêu cầu AI viết các văn bản cho chủ đề dựa trên các tài liệu được cung cấp, tự viết lại văn bản theo diễn giải của tác giả, trích dẫn tài liệu vào trong sách.'),
  ('67511a47-0786-58d6-98d9-b8961df210a3'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: `<html> <head> <title> </title> </head> <body> </body> </html>`'),
  ('2bbc6a43-2f41-5655-9495-ff676d8c0b0c'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Tại hội thảo Dartmouth (Mỹ) năm 1956.'),
  ('3f0789f7-893b-508b-ace9-f9b92dc9a422'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: ```html
<p>Cầu thủ bạn ưa thích là:</p>
<input type="radio">Ronaldo
<input type="radio">Messi
<input type="radio">Mbappe
```'),
  ('cbdba7da-5537-5fc2-a6fe-52dbc58eba0b'::uuid, '{"a":true,"b":true,"c":false,"d":true}'::jsonb, 'a) Đúng. b) Đúng. c) Sai. d) Đúng.'),
  ('2521b5a8-1fc9-5823-ba0a-badbd1755c66'::uuid, '{"a":true,"b":false,"c":false,"d":false}'::jsonb, 'a) Đúng. b) Sai. c) Sai. d) Sai.'),
  ('d361b4df-1b80-5f81-85fb-661949a28f4c'::uuid, '{"a":false,"b":true,"c":true,"d":false}'::jsonb, 'a) Sai. b) Đúng. c) Đúng. d) Sai.'),
  ('3fa3d174-2abb-5daf-97d3-cb377e681c85'::uuid, '{"a":true,"b":false,"c":false,"d":false}'::jsonb, 'a) Đúng. b) Sai. c) Sai. d) Sai.'),
  ('d9cfbf95-4ea6-5f6e-9bee-349fb66d6321'::uuid, '{"a":false,"b":false,"c":true,"d":true}'::jsonb, 'a) Sai. b) Sai. c) Đúng. d) Đúng.'),
  ('db72098c-8376-555f-bfcb-05b9c21b6340'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Router'),
  ('bcec5122-4d09-5c17-9d6a-8f7110d52441'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: src'),
  ('300758a2-b210-56df-b32c-d7de88b226be'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: `<form action="save.php" method="post">`'),
  ('40e6be4c-dc98-579b-8424-e05d338d03c4'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Thể hiện sự tôn trọng và tinh thần cầu thị khi trao đổi ý kiến.'),
  ('a88f7bb7-b4e5-5813-89a9-bc02edcace92'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Thuộc tính được khai báo trực tiếp trong thẻ HTML (inline CSS) sẽ có ưu tiên cao nhất.'),
  ('62ad9108-5c56-5ea8-afa7-e2ae1ffe78f5'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Nhận diện các bệnh lý qua hình ảnh y khoa.'),
  ('ef5082bf-1ec0-5466-9f11-32f9122684da'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Phân tích dữ liệu giao thông để điều phối đèn tín hiệu tự động.'),
  ('a65d2104-ea0e-5d1d-bf9f-f17974bb2dab'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: `text-align: center;`'),
  ('4e3c418f-ad6d-5291-94bc-7f988b89ce95'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: submit'),
  ('0fc894ad-6973-5587-ad48-b4c925c0819e'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: `p { background-color: blue; color: white; }`'),
  ('001fe873-4e23-56a4-a5fc-005913b66b7e'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Hỗ trợ ra quyết định dựa trên dữ liệu.'),
  ('6234bd50-ae58-5597-a620-e5fa71f5040f'::uuid, '{"a":false,"b":false,"c":true,"d":true}'::jsonb, 'a) Sai. b) Sai. c) Đúng. d) Đúng.'),
  ('ed3c1cad-eafa-58a1-bcbd-f1eed4eef400'::uuid, '{"a":true,"b":true,"c":true,"d":false}'::jsonb, 'a) Đúng. b) Đúng. c) Đúng. d) Sai.'),
  ('8a20a927-c2a9-531b-92bb-cc0732ddd6be'::uuid, '{"a":true,"b":false,"c":true,"d":false}'::jsonb, 'a) Đúng. b) Sai. c) Đúng. d) Sai.'),
  ('00603820-5674-5d86-8b76-dfff3183c9c9'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: `<html><head><title></title></head><body></body></html>`'),
  ('2b7dfdae-3ec6-5567-998c-7c32fa013289'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Đúng cú pháp, tuy nhiên khi nhấp chuột không chuyển đến vị trí khác.'),
  ('33ef8669-9480-5b4a-8630-4d5736527e51'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Dùng AI để giải thích và cung cấp các ví dụ bổ sung về vấn đề học tập.'),
  ('c9478736-234f-5971-a80a-fa9978b35819'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Router.'),
  ('3eb32ebe-683d-5351-9508-e150908a6501'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Là mạng cục bộ được dùng trong khu vực giới hạn nhất định, tốc độ truyền tải cao.'),
  ('7671fbac-60c7-52d6-9082-d894a9aa10c0'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Khả năng lựa chọn tình huống.'),
  ('44a23608-dc35-5ca2-8496-be8cc15d0478'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Khó xảy ra hiểu lầm.'),
  ('e7cd8902-9648-5371-aea1-12237f70844d'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Toàn bộ dòng chữ gạch chân, riêng chữ “paragraph.” in nghiêng.'),
  ('1939fe08-203f-5fb4-9306-5828ef28985c'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Kiểm tra và xác minh thông tin trước khi chia sẻ.'),
  ('c75df679-988d-5e91-b8a3-6566c7616208'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: FTP.'),
  ('92fc1848-5ee2-5697-a56e-8d4f9dc83606'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: `<img src="mon_ngon.jpg" alt="Món ngon nhất">`'),
  ('fcca11b7-0ad7-58b7-818a-facce4d28a5b'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Nhân viên tư vấn.'),
  ('6f972e4a-3a02-51f8-9bcf-546fa7c74a7b'::uuid, '{"a":true,"b":true,"c":false,"d":true}'::jsonb, 'a) Đúng. b) Đúng. c) Sai. d) Đúng.'),
  ('dba30e9b-f22b-5ed5-b764-63685107c746'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: `<title> Tiêu đề trang web </title>` đặt trong thẻ `<head>`'),
  ('9d215849-8b9a-5513-b314-b5f7d9e3c2dd'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Giao thức mạng (Network protocol).'),
  ('42c01e90-8d7b-54a0-b974-fd90b49a296b'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Gây ra tình trạng thu thập và lạm dụng dữ liệu cá nhân.'),
  ('47eebbd4-f6e4-5294-a062-5f35cd8fd732'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Nhận thức và tôn trọng sự đa dạng trong quan điểm của người khác.'),
  ('404a9a7e-f69d-5197-997f-7d20b517761e'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Cài đặt lại hệ điều hành.'),
  ('b205afdf-7803-57c5-af27-fe142ae374df'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Cung cấp thông tin meta, tiêu đề và liên kết đến các tài nguyên bên ngoài.'),
  ('72a69b7f-6a2e-57e6-ba80-4684cd1f1759'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Kết nối thiết bị không dây vào mạng có dây qua Wi-Fi.'),
  ('0751d100-f173-50b9-a531-6213906a6c55'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Tinh chỉnh giao diện và kiểu dáng cho trang web.'),
  ('af181b7d-dd3a-51e6-a183-1dc3f626b1fd'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Định tuyến và truyền dữ liệu giữa các thiết bị trong mạng.'),
  ('d70edd09-fbf0-5d04-ae7f-c1e54df25298'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: `display: block;`'),
  ('877cc816-65a0-5d4a-a712-63f7f49e0fa4'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: `<html>`, `<head>`, `<body>`'),
  ('2ca20d1b-caea-534e-afce-cbf6ecab3b83'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Thị giác máy tính.'),
  ('81c6bfcc-8362-50e8-bf30-db9acb938903'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Làm việc liên tục không nghỉ.'),
  ('6e327ff1-a237-5bc4-9e58-2b30d55010a8'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Switch.'),
  ('57165d52-c1cb-56bc-b2bd-c64dc04d6852'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: `<th colspan="2">Sản phẩm - Loại hàng</th>`'),
  ('b8268c89-a38a-5576-a676-08e1e1786303'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Lắng nghe và tôn trọng ý kiến của người khác.'),
  ('990ea3ca-ae24-5b41-8f72-bdf23b9b9a51'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Chạy thử phần mềm để tìm lỗi.'),
  ('9bb3fd2a-1ad4-5d50-9798-fee61b6f1bb5'::uuid, '{"a":true,"b":true,"c":false,"d":false}'::jsonb, 'a) Đúng. b) Đúng. c) Sai. d) Sai.'),
  ('8e445167-3acb-5224-8bb6-817efcc9d9f2'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Có thể cải thiện kỹ năng nói và viết vì được tự do thể hiện bản thân.'),
  ('c94482dc-50ad-521c-87b5-d90ad4b3121f'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: `<img>`'),
  ('f83d7249-62d8-50e4-9f97-13488343eb25'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: HTTP.'),
  ('79ad733d-28ab-53ef-9c51-3eb79b05d09e'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Chia sẻ thư mục (File Sharing) trên hệ điều hành để máy tính B có thể truy cập dữ liệu từ máy tính A.'),
  ('4b70f5f9-4eb5-5595-b843-90e543fb1f10'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Phần cứng máy tính.'),
  ('031e78b8-bdec-501a-baac-68209eebe155'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: 16'),
  ('ccfb07c6-a66f-547f-b416-6e3789590537'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Các thông tin sẽ được an toàn tuyệt đối sau khi đã được mã hoá.'),
  ('4e3405de-e965-5938-936b-a38ae1ca972d'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Quyền bảo vệ danh tính cá nhân.'),
  ('9cd0b6af-f2d1-590b-a011-85d8c1cc2025'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: `<table>`'),
  ('c7c451eb-7def-5842-bd78-8b2de47d54e6'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: `p.highlight {font-weight: bold; color: blue;}`'),
  ('09648fbc-bdbd-58af-bdfb-2a67a65b2f89'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: `<body> … </body>`'),
  ('39e72b92-41b4-500e-a34b-c27be1ae5edd'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Sử dụng lời lẽ lịch sự, tôn trọng khi bình luận trên mạng xã hội.'),
  ('0721fe48-e6ca-52c6-9d8a-6e3da84d4ccb'::uuid, '{"a":true,"b":false,"c":true,"d":true}'::jsonb, 'a) Đúng. b) Sai. c) Đúng. d) Đúng.'),
  ('025174c2-3d61-580f-97f4-1a6a8fa6c0c3'::uuid, '{"a":true,"b":true,"c":true,"d":false}'::jsonb, 'a) Đúng. b) Đúng. c) Đúng. d) Sai.'),
  ('c0e61abb-ed0d-56f6-b817-151a6e9fe69d'::uuid, '{"a":false,"b":true,"c":false,"d":true}'::jsonb, 'a) Sai. b) Đúng. c) Sai. d) Đúng.'),
  ('3d85b5aa-2e6e-575c-88d3-f05868d242f4'::uuid, '{"a":false,"b":false,"c":false,"d":true}'::jsonb, 'a) Sai. b) Sai. c) Sai. d) Đúng.'),
  ('6e1f7551-9e24-54d6-aaad-77bedadbb0e7'::uuid, '{"a":false,"b":true,"c":true,"d":true}'::jsonb, 'a) Sai. b) Đúng. c) Đúng. d) Đúng.'),
  ('0e06ae40-18b5-5082-9f97-b5910db498b5'::uuid, '{"a":true,"b":false,"c":false,"d":true}'::jsonb, 'a) Đúng. b) Sai. c) Sai. d) Đúng.')
) AS v(question_id, correct_answer, explanation_md)
JOIN public.questions q ON q.id = v.question_id
ON CONFLICT (question_id) DO NOTHING;

DO $do$
DECLARE
  v_count integer;
BEGIN


  -- Đề thi thử TN THPT 2025 – Sở GD&ĐT Khánh Hòa (Mã đề 0525)
  INSERT INTO public.exams (id, title, slug, description, exam_type, exam_year, source, duration_minutes, total_score, is_published, is_archived)
  VALUES ('497ec2af-f3fa-5848-bd83-96a2f07fbebd', 'Đề thi thử TN THPT 2025 – Sở GD&ĐT Khánh Hòa (Mã đề 0525)', 'de-thi-thu-tn-thpt-2025-so-khanh-hoa-ma-0525', 'Đề thi thử TN THPT 2025 – Sở GD&ĐT Khánh Hòa (Mã đề 0525). Gồm Phần I (24 câu trắc nghiệm, 6 điểm), Phần II phần chung (2 câu Đúng/Sai, 2 điểm) và Phần II tự chọn Khoa học máy tính hoặc Tin học ứng dụng (2 câu, 2 điểm). Thời gian 50 phút.', 'mock', 2025, 'Sở GD&ĐT Khánh Hòa', 50, 10.00, false, false)
  ON CONFLICT (slug) DO NOTHING;

  IF NOT EXISTS (SELECT 1 FROM public.exam_questions WHERE exam_id = '497ec2af-f3fa-5848-bd83-96a2f07fbebd') THEN
    INSERT INTO public.exam_questions (exam_id, question_id, section, order_index, points)
    SELECT '497ec2af-f3fa-5848-bd83-96a2f07fbebd', v.qid, v.sec, v.ord, v.pts
    FROM (VALUES
      ('fad22abd-3cf1-5eb1-a697-78e9970ba330'::uuid, 'part1_mcq'::public.exam_section, 1, 0.25),
      ('bd98a4df-10ec-5f63-a9ee-35fef910c091'::uuid, 'part1_mcq'::public.exam_section, 2, 0.25),
      ('8920bf81-fe6a-5b37-b6c1-d8c720c0325f'::uuid, 'part1_mcq'::public.exam_section, 3, 0.25),
      ('5e7a9a22-cbfe-5e0e-99df-4a2a92d296ce'::uuid, 'part1_mcq'::public.exam_section, 4, 0.25),
      ('96916398-7858-5cd6-8d8a-8abdd85b10ff'::uuid, 'part1_mcq'::public.exam_section, 5, 0.25),
      ('4fd1614a-28df-5dae-b9ea-ac65aa285c57'::uuid, 'part1_mcq'::public.exam_section, 6, 0.25),
      ('6d98984d-ffcd-5f3a-8e07-48b59d8cf6fc'::uuid, 'part1_mcq'::public.exam_section, 7, 0.25),
      ('9120f723-3d1f-5df5-901a-ae0338297ef5'::uuid, 'part1_mcq'::public.exam_section, 8, 0.25),
      ('5d8ec799-2264-5066-bd24-85b061af61e2'::uuid, 'part1_mcq'::public.exam_section, 9, 0.25),
      ('30fdf16e-4359-59be-a20e-d11dfa43042d'::uuid, 'part1_mcq'::public.exam_section, 10, 0.25),
      ('a7062d05-af33-5756-9065-df8941a8dec1'::uuid, 'part1_mcq'::public.exam_section, 11, 0.25),
      ('ba49e3d0-54f3-5094-9ba1-a8075c718a87'::uuid, 'part1_mcq'::public.exam_section, 12, 0.25),
      ('c3ad9f9e-855b-583b-be46-53aa43d87c83'::uuid, 'part1_mcq'::public.exam_section, 13, 0.25),
      ('91baa6fc-b9d8-5260-b1b3-be2bb9647179'::uuid, 'part1_mcq'::public.exam_section, 14, 0.25),
      ('a8f4c5e6-1d04-53dd-8567-addbae5755a7'::uuid, 'part1_mcq'::public.exam_section, 15, 0.25),
      ('ce3d245c-ee10-5f4a-923a-9335dd8fbf91'::uuid, 'part1_mcq'::public.exam_section, 16, 0.25),
      ('d7c11091-460c-5973-8311-33c82e52f7be'::uuid, 'part1_mcq'::public.exam_section, 17, 0.25),
      ('0d2c2ba2-6494-5eef-803e-92135cd7907c'::uuid, 'part1_mcq'::public.exam_section, 18, 0.25),
      ('8a55f8e0-505e-5e04-8127-5d04c20fa612'::uuid, 'part1_mcq'::public.exam_section, 19, 0.25),
      ('99edab31-d16a-5c15-865d-aaf79aaaeed3'::uuid, 'part1_mcq'::public.exam_section, 20, 0.25),
      ('f0657bc5-954c-591e-926d-cd1938403eeb'::uuid, 'part1_mcq'::public.exam_section, 21, 0.25),
      ('4b1358fd-192a-5677-9155-64c422a48e4a'::uuid, 'part1_mcq'::public.exam_section, 22, 0.25),
      ('275afe98-95b0-57e8-855d-a44a6c28c460'::uuid, 'part1_mcq'::public.exam_section, 23, 0.25),
      ('f5f093ff-54fc-5476-93bd-1e2ca23eb7aa'::uuid, 'part1_mcq'::public.exam_section, 24, 0.25),
      ('23bdb9de-6727-5a1b-b35e-44f7e9c50e7f'::uuid, 'part2_common'::public.exam_section, 1, 1.00),
      ('116ae4c1-9453-56f7-a412-0c88d7cebbcc'::uuid, 'part2_common'::public.exam_section, 2, 1.00),
      ('5997d463-1c01-5143-8a87-c37a3987d4fd'::uuid, 'part2_cs'::public.exam_section, 3, 1.00),
      ('f49c6c1b-49bd-5546-a853-74e3640fa568'::uuid, 'part2_cs'::public.exam_section, 4, 1.00),
      ('3b7045b4-5bf1-5cd9-b4b0-7fe219b9dcf6'::uuid, 'part2_ict'::public.exam_section, 5, 1.00),
      ('c365be8b-3ce2-5daf-bd32-79c5887a2df1'::uuid, 'part2_ict'::public.exam_section, 6, 1.00)
    ) AS v(qid, sec, ord, pts)
    JOIN public.questions q ON q.id = v.qid AND q.is_archived = false;
  END IF;

  SELECT count(*) INTO v_count FROM public.exam_questions WHERE exam_id = '497ec2af-f3fa-5848-bd83-96a2f07fbebd';
  IF v_count = 30 THEN
    UPDATE public.exams SET is_published = true WHERE id = '497ec2af-f3fa-5848-bd83-96a2f07fbebd' AND is_published = false;
  ELSE
    RAISE NOTICE 'Đề % chỉ có % câu, chưa xuất bản.', 'de-thi-thu-tn-thpt-2025-so-khanh-hoa-ma-0525', v_count;
  END IF;


  -- Đề thi thử TN THPT 2025 – Sở GD&ĐT An Giang (Mã đề 0801)
  INSERT INTO public.exams (id, title, slug, description, exam_type, exam_year, source, duration_minutes, total_score, is_published, is_archived)
  VALUES ('41363466-9e0f-5c18-8a2e-996cce2045a9', 'Đề thi thử TN THPT 2025 – Sở GD&ĐT An Giang (Mã đề 0801)', 'de-thi-thu-tn-thpt-2025-so-an-giang-ma-0801', 'Đề thi thử TN THPT 2025 – Sở GD&ĐT An Giang (Mã đề 0801). Gồm Phần I (24 câu trắc nghiệm, 6 điểm), Phần II phần chung (2 câu Đúng/Sai, 2 điểm) và Phần II tự chọn Khoa học máy tính hoặc Tin học ứng dụng (2 câu, 2 điểm). Thời gian 50 phút.', 'mock', 2025, 'Sở GD&ĐT An Giang', 50, 10.00, false, false)
  ON CONFLICT (slug) DO NOTHING;

  IF NOT EXISTS (SELECT 1 FROM public.exam_questions WHERE exam_id = '41363466-9e0f-5c18-8a2e-996cce2045a9') THEN
    INSERT INTO public.exam_questions (exam_id, question_id, section, order_index, points)
    SELECT '41363466-9e0f-5c18-8a2e-996cce2045a9', v.qid, v.sec, v.ord, v.pts
    FROM (VALUES
      ('a4a6900d-dfdd-4cc1-a345-df366e59b01d'::uuid, 'part1_mcq'::public.exam_section, 1, 0.25),
      ('4eaf328b-53c7-5060-8ead-50c53117dfc6'::uuid, 'part1_mcq'::public.exam_section, 2, 0.25),
      ('47ff0d30-3e1b-4e79-aee3-b2dcbdbcf57b'::uuid, 'part1_mcq'::public.exam_section, 3, 0.25),
      ('12c7e59a-0f4e-51cf-ba59-62ef95284ee3'::uuid, 'part1_mcq'::public.exam_section, 4, 0.25),
      ('e8ed0914-f095-519f-a59b-ac607db2361b'::uuid, 'part1_mcq'::public.exam_section, 5, 0.25),
      ('e985c96f-496b-5bae-adf4-f8244cfd6c3b'::uuid, 'part1_mcq'::public.exam_section, 6, 0.25),
      ('b98265ce-4539-4425-a0ad-d93c194cd952'::uuid, 'part1_mcq'::public.exam_section, 7, 0.25),
      ('00bd2228-8910-54b2-87f2-95dc6ff44442'::uuid, 'part1_mcq'::public.exam_section, 8, 0.25),
      ('2f42075f-f8fb-520e-ab2e-8e39eef207aa'::uuid, 'part1_mcq'::public.exam_section, 9, 0.25),
      ('f1851f32-9db3-5bea-8e3f-53c70e32d672'::uuid, 'part1_mcq'::public.exam_section, 10, 0.25),
      ('33e35823-9a32-594d-afab-a0f58561123a'::uuid, 'part1_mcq'::public.exam_section, 11, 0.25),
      ('ca1bddcf-f778-5e51-952e-087dfbe78e5c'::uuid, 'part1_mcq'::public.exam_section, 12, 0.25),
      ('aabc76d7-dbb0-585e-91ff-bcacbb67c4b0'::uuid, 'part1_mcq'::public.exam_section, 13, 0.25),
      ('adcae104-075c-49a3-a73e-1c5538853f25'::uuid, 'part1_mcq'::public.exam_section, 14, 0.25),
      ('237d995e-4c6d-4b16-ac68-1ed043e04f61'::uuid, 'part1_mcq'::public.exam_section, 15, 0.25),
      ('81d026c1-4bee-5b93-b837-fa6e35ab95bf'::uuid, 'part1_mcq'::public.exam_section, 16, 0.25),
      ('d7446280-b542-5d91-b62c-105e1147436a'::uuid, 'part1_mcq'::public.exam_section, 17, 0.25),
      ('01a0afc2-248f-5bee-8a5b-93960dcb958e'::uuid, 'part1_mcq'::public.exam_section, 18, 0.25),
      ('425c4751-b512-520f-8b96-a2249bfcc983'::uuid, 'part1_mcq'::public.exam_section, 19, 0.25),
      ('0bee7c2f-09dd-5a42-a13a-e4003c0c3345'::uuid, 'part1_mcq'::public.exam_section, 20, 0.25),
      ('24972a0a-9f97-499c-aa6d-488cf93376ee'::uuid, 'part1_mcq'::public.exam_section, 21, 0.25),
      ('fa1d7045-7349-5441-870c-dcd501b0d5eb'::uuid, 'part1_mcq'::public.exam_section, 22, 0.25),
      ('1438d5ba-3a6e-43c9-aca7-01cb7b58eb65'::uuid, 'part1_mcq'::public.exam_section, 23, 0.25),
      ('3d66f6b1-9595-5e9f-a0e6-4d8a665173fc'::uuid, 'part1_mcq'::public.exam_section, 24, 0.25),
      ('fffe4d87-8b79-45b9-a841-1684f5e25885'::uuid, 'part2_common'::public.exam_section, 1, 1.00),
      ('5eb0a203-63d8-4ab8-aa1c-b848c5f29439'::uuid, 'part2_common'::public.exam_section, 2, 1.00),
      ('ff84bf66-945c-5191-bfb1-4f0900d08312'::uuid, 'part2_cs'::public.exam_section, 3, 1.00),
      ('04cb5c5a-10a6-43bc-ad62-4234ff7f973a'::uuid, 'part2_cs'::public.exam_section, 4, 1.00),
      ('f0da1f6b-6864-4b60-a2d2-8d5ebe1e2b53'::uuid, 'part2_ict'::public.exam_section, 5, 1.00),
      ('918e103b-3629-5db8-b047-96489755b575'::uuid, 'part2_ict'::public.exam_section, 6, 1.00)
    ) AS v(qid, sec, ord, pts)
    JOIN public.questions q ON q.id = v.qid AND q.is_archived = false;
  END IF;

  SELECT count(*) INTO v_count FROM public.exam_questions WHERE exam_id = '41363466-9e0f-5c18-8a2e-996cce2045a9';
  IF v_count = 30 THEN
    UPDATE public.exams SET is_published = true WHERE id = '41363466-9e0f-5c18-8a2e-996cce2045a9' AND is_published = false;
  ELSE
    RAISE NOTICE 'Đề % chỉ có % câu, chưa xuất bản.', 'de-thi-thu-tn-thpt-2025-so-an-giang-ma-0801', v_count;
  END IF;


  -- Đề thi thử TN THPT 2025 – Sở GD&ĐT Lâm Đồng (Mã đề 1504)
  INSERT INTO public.exams (id, title, slug, description, exam_type, exam_year, source, duration_minutes, total_score, is_published, is_archived)
  VALUES ('fc2e00e2-f866-517c-8f62-1c3b593298cb', 'Đề thi thử TN THPT 2025 – Sở GD&ĐT Lâm Đồng (Mã đề 1504)', 'de-thi-thu-tn-thpt-2025-so-lam-dong-ma-1504', 'Đề thi thử TN THPT 2025 – Sở GD&ĐT Lâm Đồng (Mã đề 1504). Gồm Phần I (24 câu trắc nghiệm, 6 điểm), Phần II phần chung (2 câu Đúng/Sai, 2 điểm) và Phần II tự chọn Khoa học máy tính hoặc Tin học ứng dụng (2 câu, 2 điểm). Thời gian 50 phút.', 'mock', 2025, 'Sở GD&ĐT Lâm Đồng', 50, 10.00, false, false)
  ON CONFLICT (slug) DO NOTHING;

  IF NOT EXISTS (SELECT 1 FROM public.exam_questions WHERE exam_id = 'fc2e00e2-f866-517c-8f62-1c3b593298cb') THEN
    INSERT INTO public.exam_questions (exam_id, question_id, section, order_index, points)
    SELECT 'fc2e00e2-f866-517c-8f62-1c3b593298cb', v.qid, v.sec, v.ord, v.pts
    FROM (VALUES
      ('577d00db-60d0-5d72-bbab-abd6607dfa13'::uuid, 'part1_mcq'::public.exam_section, 1, 0.25),
      ('9676522e-d303-45be-a5b4-a0f26337b39e'::uuid, 'part1_mcq'::public.exam_section, 2, 0.25),
      ('26002cd9-07d7-4ea7-abab-6d2625c77cba'::uuid, 'part1_mcq'::public.exam_section, 3, 0.25),
      ('a9d26b9c-6229-504a-8d85-d74158ecaa3b'::uuid, 'part1_mcq'::public.exam_section, 4, 0.25),
      ('6e91b196-899b-46ee-aa25-33756e8b2153'::uuid, 'part1_mcq'::public.exam_section, 5, 0.25),
      ('c1bd089f-4431-56f9-be85-ab74e67fbeb3'::uuid, 'part1_mcq'::public.exam_section, 6, 0.25),
      ('f29ee07f-c6ae-5cb7-9611-dbdb5ac8e914'::uuid, 'part1_mcq'::public.exam_section, 7, 0.25),
      ('77efa8d5-b919-5771-975c-829bc6db3c85'::uuid, 'part1_mcq'::public.exam_section, 8, 0.25),
      ('2687e913-ba50-4d56-a3e9-9e8ee6991575'::uuid, 'part1_mcq'::public.exam_section, 9, 0.25),
      ('91488e8a-1efd-44ec-a7d8-b4178664a80e'::uuid, 'part1_mcq'::public.exam_section, 10, 0.25),
      ('d336843c-e61c-5734-aa82-b88cf8b04b90'::uuid, 'part1_mcq'::public.exam_section, 11, 0.25),
      ('c94493ff-0ee6-5c71-b3f8-96735f822531'::uuid, 'part1_mcq'::public.exam_section, 12, 0.25),
      ('8c6c1ea7-a4b8-482e-a52b-a03a7bb4581d'::uuid, 'part1_mcq'::public.exam_section, 13, 0.25),
      ('0f053ef2-824d-4c57-ad47-d77061cd935b'::uuid, 'part1_mcq'::public.exam_section, 14, 0.25),
      ('819a74f5-991b-4125-af54-ec3bae3015c3'::uuid, 'part1_mcq'::public.exam_section, 15, 0.25),
      ('15d68e7a-713c-56b1-b9f8-2dbb32fb99e2'::uuid, 'part1_mcq'::public.exam_section, 16, 0.25),
      ('6ee10df3-ee41-5ee8-acd7-e08f79a73a41'::uuid, 'part1_mcq'::public.exam_section, 17, 0.25),
      ('9f232875-a930-560b-b485-349a8c47eeb7'::uuid, 'part1_mcq'::public.exam_section, 18, 0.25),
      ('46b51de4-3926-5ea5-967d-9fd57f6b720e'::uuid, 'part1_mcq'::public.exam_section, 19, 0.25),
      ('8d8055f5-cecd-47ee-a5d8-bf976ca85d50'::uuid, 'part1_mcq'::public.exam_section, 20, 0.25),
      ('c0d15bbd-d2e8-59e4-8cd1-a7bf070d4cd6'::uuid, 'part1_mcq'::public.exam_section, 21, 0.25),
      ('2f59898f-c4cb-5cfd-a864-2a1f18f59a50'::uuid, 'part1_mcq'::public.exam_section, 22, 0.25),
      ('29999156-85bd-45a4-a21a-678de1f2edab'::uuid, 'part1_mcq'::public.exam_section, 23, 0.25),
      ('4495a89b-541c-53ab-90d9-61023f8343b2'::uuid, 'part1_mcq'::public.exam_section, 24, 0.25),
      ('b9a80612-016a-424f-a82f-d55aafa80082'::uuid, 'part2_common'::public.exam_section, 1, 1.00),
      ('cf8ed772-8d2e-4205-a033-7ef223e24d77'::uuid, 'part2_common'::public.exam_section, 2, 1.00),
      ('fd89c23a-3049-5a78-811f-868d3f9394b8'::uuid, 'part2_cs'::public.exam_section, 3, 1.00),
      ('aeff85f1-b1fc-540a-8a70-8cfd0b8ee9d8'::uuid, 'part2_cs'::public.exam_section, 4, 1.00),
      ('f5eb0d6b-6535-5e67-982a-32fbac3c4e90'::uuid, 'part2_ict'::public.exam_section, 5, 1.00),
      ('1f1d74f4-aa33-5a0b-873b-4fedaade3f45'::uuid, 'part2_ict'::public.exam_section, 6, 1.00)
    ) AS v(qid, sec, ord, pts)
    JOIN public.questions q ON q.id = v.qid AND q.is_archived = false;
  END IF;

  SELECT count(*) INTO v_count FROM public.exam_questions WHERE exam_id = 'fc2e00e2-f866-517c-8f62-1c3b593298cb';
  IF v_count = 30 THEN
    UPDATE public.exams SET is_published = true WHERE id = 'fc2e00e2-f866-517c-8f62-1c3b593298cb' AND is_published = false;
  ELSE
    RAISE NOTICE 'Đề % chỉ có % câu, chưa xuất bản.', 'de-thi-thu-tn-thpt-2025-so-lam-dong-ma-1504', v_count;
  END IF;


  -- Đề thi thử TN THPT lần 1 (2024–2025) – Sở GD&ĐT Sơn La (Mã đề 1601)
  INSERT INTO public.exams (id, title, slug, description, exam_type, exam_year, source, duration_minutes, total_score, is_published, is_archived)
  VALUES ('864c889c-65e1-5f2c-9fe7-480893c7f18a', 'Đề thi thử TN THPT lần 1 (2024–2025) – Sở GD&ĐT Sơn La (Mã đề 1601)', 'de-thi-thu-tn-thpt-2025-so-son-la-lan-1-ma-1601', 'Đề thi thử TN THPT lần 1 (2024–2025) – Sở GD&ĐT Sơn La (Mã đề 1601). Gồm Phần I (24 câu trắc nghiệm, 6 điểm), Phần II phần chung (2 câu Đúng/Sai, 2 điểm) và Phần II tự chọn Khoa học máy tính hoặc Tin học ứng dụng (2 câu, 2 điểm). Thời gian 50 phút.', 'mock', 2025, 'Sở GD&ĐT Sơn La', 50, 10.00, false, false)
  ON CONFLICT (slug) DO NOTHING;

  IF NOT EXISTS (SELECT 1 FROM public.exam_questions WHERE exam_id = '864c889c-65e1-5f2c-9fe7-480893c7f18a') THEN
    INSERT INTO public.exam_questions (exam_id, question_id, section, order_index, points)
    SELECT '864c889c-65e1-5f2c-9fe7-480893c7f18a', v.qid, v.sec, v.ord, v.pts
    FROM (VALUES
      ('c13bff11-eec2-5941-ad0f-898d4a015343'::uuid, 'part1_mcq'::public.exam_section, 1, 0.25),
      ('5ad069d0-ffc7-556e-9587-4bdb12e94208'::uuid, 'part1_mcq'::public.exam_section, 2, 0.25),
      ('5aef6a15-90f5-5cb2-b441-dd9f16d223eb'::uuid, 'part1_mcq'::public.exam_section, 3, 0.25),
      ('80db40dc-f602-5309-aac9-a9bfd14e2b1a'::uuid, 'part1_mcq'::public.exam_section, 4, 0.25),
      ('fb5f9453-8209-55ca-8e3e-793e107c9174'::uuid, 'part1_mcq'::public.exam_section, 5, 0.25),
      ('485eb6bc-6287-5f03-b560-7a3ee2c594d5'::uuid, 'part1_mcq'::public.exam_section, 6, 0.25),
      ('2bab57dc-ed5f-59a5-80f0-4cf5d8ed4f87'::uuid, 'part1_mcq'::public.exam_section, 7, 0.25),
      ('3ac5e388-5344-5b89-b5c2-516f55f1f4c6'::uuid, 'part1_mcq'::public.exam_section, 8, 0.25),
      ('ee06326a-d807-572d-9e97-d9b5fa06f293'::uuid, 'part1_mcq'::public.exam_section, 9, 0.25),
      ('1ed38d06-c301-51ae-8406-5b1f5a79151a'::uuid, 'part1_mcq'::public.exam_section, 10, 0.25),
      ('84bd853c-9781-53af-82ef-f7051b2e3d0b'::uuid, 'part1_mcq'::public.exam_section, 11, 0.25),
      ('26fd289f-96ac-54e5-a216-be74c2c20693'::uuid, 'part1_mcq'::public.exam_section, 12, 0.25),
      ('a5e064c6-17c4-5067-97fb-e7e4c8487610'::uuid, 'part1_mcq'::public.exam_section, 13, 0.25),
      ('2e9236c9-f1d1-5c80-a990-aee0b8f5ccdc'::uuid, 'part1_mcq'::public.exam_section, 14, 0.25),
      ('b71e4f80-f0a0-5218-b2b8-f83f598add8e'::uuid, 'part1_mcq'::public.exam_section, 15, 0.25),
      ('b418bb02-efdf-542e-9e3f-9fe96d683076'::uuid, 'part1_mcq'::public.exam_section, 16, 0.25),
      ('cb1b353b-3654-5036-b675-01754ac2c1e2'::uuid, 'part1_mcq'::public.exam_section, 17, 0.25),
      ('c965c5bc-a0f5-544c-937e-eb4becbdb686'::uuid, 'part1_mcq'::public.exam_section, 18, 0.25),
      ('4ca4d866-92bc-5ba0-9e34-551a9b4db793'::uuid, 'part1_mcq'::public.exam_section, 19, 0.25),
      ('dd49be2e-0877-5bd8-aad3-5809ce931b43'::uuid, 'part1_mcq'::public.exam_section, 20, 0.25),
      ('67511a47-0786-58d6-98d9-b8961df210a3'::uuid, 'part1_mcq'::public.exam_section, 21, 0.25),
      ('2bbc6a43-2f41-5655-9495-ff676d8c0b0c'::uuid, 'part1_mcq'::public.exam_section, 22, 0.25),
      ('3f0789f7-893b-508b-ace9-f9b92dc9a422'::uuid, 'part1_mcq'::public.exam_section, 23, 0.25),
      ('f37ec229-6441-5a4e-b7bd-8a7c8041242c'::uuid, 'part1_mcq'::public.exam_section, 24, 0.25),
      ('a76db582-8407-5428-8ecd-fd057a11cfb2'::uuid, 'part2_common'::public.exam_section, 1, 1.00),
      ('cbdba7da-5537-5fc2-a6fe-52dbc58eba0b'::uuid, 'part2_common'::public.exam_section, 2, 1.00),
      ('2521b5a8-1fc9-5823-ba0a-badbd1755c66'::uuid, 'part2_cs'::public.exam_section, 3, 1.00),
      ('d361b4df-1b80-5f81-85fb-661949a28f4c'::uuid, 'part2_cs'::public.exam_section, 4, 1.00),
      ('3fa3d174-2abb-5daf-97d3-cb377e681c85'::uuid, 'part2_ict'::public.exam_section, 5, 1.00),
      ('d9cfbf95-4ea6-5f6e-9bee-349fb66d6321'::uuid, 'part2_ict'::public.exam_section, 6, 1.00)
    ) AS v(qid, sec, ord, pts)
    JOIN public.questions q ON q.id = v.qid AND q.is_archived = false;
  END IF;

  SELECT count(*) INTO v_count FROM public.exam_questions WHERE exam_id = '864c889c-65e1-5f2c-9fe7-480893c7f18a';
  IF v_count = 30 THEN
    UPDATE public.exams SET is_published = true WHERE id = '864c889c-65e1-5f2c-9fe7-480893c7f18a' AND is_published = false;
  ELSE
    RAISE NOTICE 'Đề % chỉ có % câu, chưa xuất bản.', 'de-thi-thu-tn-thpt-2025-so-son-la-lan-1-ma-1601', v_count;
  END IF;


  -- Đề thi thử TN THPT 2025 – Sở GD&ĐT Bắc Ninh (Mã đề 0801)
  INSERT INTO public.exams (id, title, slug, description, exam_type, exam_year, source, duration_minutes, total_score, is_published, is_archived)
  VALUES ('e5896c28-e9c1-53df-806f-ce0001b64419', 'Đề thi thử TN THPT 2025 – Sở GD&ĐT Bắc Ninh (Mã đề 0801)', 'de-thi-thu-tn-thpt-2025-so-bac-ninh-ma-0801', 'Đề thi thử TN THPT 2025 – Sở GD&ĐT Bắc Ninh (Mã đề 0801). Gồm Phần I (24 câu trắc nghiệm, 6 điểm), Phần II phần chung (2 câu Đúng/Sai, 2 điểm) và Phần II tự chọn Khoa học máy tính hoặc Tin học ứng dụng (2 câu, 2 điểm). Thời gian 50 phút.', 'mock', 2025, 'Sở GD&ĐT Bắc Ninh', 50, 10.00, false, false)
  ON CONFLICT (slug) DO NOTHING;

  IF NOT EXISTS (SELECT 1 FROM public.exam_questions WHERE exam_id = 'e5896c28-e9c1-53df-806f-ce0001b64419') THEN
    INSERT INTO public.exam_questions (exam_id, question_id, section, order_index, points)
    SELECT 'e5896c28-e9c1-53df-806f-ce0001b64419', v.qid, v.sec, v.ord, v.pts
    FROM (VALUES
      ('76de2437-6c04-5f7f-8b72-26981fc2e0b6'::uuid, 'part1_mcq'::public.exam_section, 1, 0.25),
      ('db72098c-8376-555f-bfcb-05b9c21b6340'::uuid, 'part1_mcq'::public.exam_section, 2, 0.25),
      ('bcec5122-4d09-5c17-9d6a-8f7110d52441'::uuid, 'part1_mcq'::public.exam_section, 3, 0.25),
      ('d02b3630-e257-50b0-9774-3bbff35b6be8'::uuid, 'part1_mcq'::public.exam_section, 4, 0.25),
      ('eb41066d-85a3-5795-a3d1-b8e94e44e67c'::uuid, 'part1_mcq'::public.exam_section, 5, 0.25),
      ('300758a2-b210-56df-b32c-d7de88b226be'::uuid, 'part1_mcq'::public.exam_section, 6, 0.25),
      ('09f2a8e5-958a-4353-a641-6b867ae64042'::uuid, 'part1_mcq'::public.exam_section, 7, 0.25),
      ('40e6be4c-dc98-579b-8424-e05d338d03c4'::uuid, 'part1_mcq'::public.exam_section, 8, 0.25),
      ('f54185d7-8efd-4b9a-ae4b-9ebe55b026eb'::uuid, 'part1_mcq'::public.exam_section, 9, 0.25),
      ('a88f7bb7-b4e5-5813-89a9-bc02edcace92'::uuid, 'part1_mcq'::public.exam_section, 10, 0.25),
      ('62ad9108-5c56-5ea8-afa7-e2ae1ffe78f5'::uuid, 'part1_mcq'::public.exam_section, 11, 0.25),
      ('ef5082bf-1ec0-5466-9f11-32f9122684da'::uuid, 'part1_mcq'::public.exam_section, 12, 0.25),
      ('a65d2104-ea0e-5d1d-bf9f-f17974bb2dab'::uuid, 'part1_mcq'::public.exam_section, 13, 0.25),
      ('5714b5c8-38d4-5304-9134-62e6701f8612'::uuid, 'part1_mcq'::public.exam_section, 14, 0.25),
      ('7593432e-a5c8-57c6-bd98-86c288a41f86'::uuid, 'part1_mcq'::public.exam_section, 15, 0.25),
      ('4e3c418f-ad6d-5291-94bc-7f988b89ce95'::uuid, 'part1_mcq'::public.exam_section, 16, 0.25),
      ('0fc894ad-6973-5587-ad48-b4c925c0819e'::uuid, 'part1_mcq'::public.exam_section, 17, 0.25),
      ('2909bc8d-1bcd-5509-b051-6e59b6d666e5'::uuid, 'part1_mcq'::public.exam_section, 18, 0.25),
      ('afea911e-8976-5d6a-b825-023a2514b8bf'::uuid, 'part1_mcq'::public.exam_section, 19, 0.25),
      ('d515565b-957b-4e86-aa0f-34fba22a757d'::uuid, 'part1_mcq'::public.exam_section, 20, 0.25),
      ('001fe873-4e23-56a4-a5fc-005913b66b7e'::uuid, 'part1_mcq'::public.exam_section, 21, 0.25),
      ('ff30a7e5-9880-536a-a7e3-727ca76102b0'::uuid, 'part1_mcq'::public.exam_section, 22, 0.25),
      ('7aa629b6-6668-4cbc-aeed-b04ea66edcdc'::uuid, 'part1_mcq'::public.exam_section, 23, 0.25),
      ('c485e4f4-651f-428d-ae0b-1e644b1d26ce'::uuid, 'part1_mcq'::public.exam_section, 24, 0.25),
      ('e2b15e60-6b1a-587e-9c76-f73f0fb3f7bf'::uuid, 'part2_common'::public.exam_section, 1, 1.00),
      ('6234bd50-ae58-5597-a620-e5fa71f5040f'::uuid, 'part2_common'::public.exam_section, 2, 1.00),
      ('193d8ef2-4a4a-5435-b48c-97cfcf850040'::uuid, 'part2_cs'::public.exam_section, 3, 1.00),
      ('ed3c1cad-eafa-58a1-bcbd-f1eed4eef400'::uuid, 'part2_cs'::public.exam_section, 4, 1.00),
      ('54c123b4-20e9-46cf-ad52-826fe5880bd6'::uuid, 'part2_ict'::public.exam_section, 5, 1.00),
      ('8a20a927-c2a9-531b-92bb-cc0732ddd6be'::uuid, 'part2_ict'::public.exam_section, 6, 1.00)
    ) AS v(qid, sec, ord, pts)
    JOIN public.questions q ON q.id = v.qid AND q.is_archived = false;
  END IF;

  SELECT count(*) INTO v_count FROM public.exam_questions WHERE exam_id = 'e5896c28-e9c1-53df-806f-ce0001b64419';
  IF v_count = 30 THEN
    UPDATE public.exams SET is_published = true WHERE id = 'e5896c28-e9c1-53df-806f-ce0001b64419' AND is_published = false;
  ELSE
    RAISE NOTICE 'Đề % chỉ có % câu, chưa xuất bản.', 'de-thi-thu-tn-thpt-2025-so-bac-ninh-ma-0801', v_count;
  END IF;


  -- Đề thi thử TN THPT 2025 – Sở GD&ĐT Trà Vinh (Mã đề 0701)
  INSERT INTO public.exams (id, title, slug, description, exam_type, exam_year, source, duration_minutes, total_score, is_published, is_archived)
  VALUES ('6655010d-630b-5218-8253-504ad6b8f23c', 'Đề thi thử TN THPT 2025 – Sở GD&ĐT Trà Vinh (Mã đề 0701)', 'de-thi-thu-tn-thpt-2025-so-tra-vinh-ma-0701', 'Đề thi thử TN THPT 2025 – Sở GD&ĐT Trà Vinh (Mã đề 0701). Gồm Phần I (24 câu trắc nghiệm, 6 điểm), Phần II phần chung (2 câu Đúng/Sai, 2 điểm) và Phần II tự chọn Khoa học máy tính hoặc Tin học ứng dụng (2 câu, 2 điểm). Thời gian 50 phút.', 'mock', 2025, 'Sở GD&ĐT Trà Vinh', 50, 10.00, false, false)
  ON CONFLICT (slug) DO NOTHING;

  IF NOT EXISTS (SELECT 1 FROM public.exam_questions WHERE exam_id = '6655010d-630b-5218-8253-504ad6b8f23c') THEN
    INSERT INTO public.exam_questions (exam_id, question_id, section, order_index, points)
    SELECT '6655010d-630b-5218-8253-504ad6b8f23c', v.qid, v.sec, v.ord, v.pts
    FROM (VALUES
      ('00603820-5674-5d86-8b76-dfff3183c9c9'::uuid, 'part1_mcq'::public.exam_section, 1, 0.25),
      ('2b7dfdae-3ec6-5567-998c-7c32fa013289'::uuid, 'part1_mcq'::public.exam_section, 2, 0.25),
      ('33ef8669-9480-5b4a-8630-4d5736527e51'::uuid, 'part1_mcq'::public.exam_section, 3, 0.25),
      ('c9478736-234f-5971-a80a-fa9978b35819'::uuid, 'part1_mcq'::public.exam_section, 4, 0.25),
      ('6b058df0-149b-4507-a03c-9a994847ea67'::uuid, 'part1_mcq'::public.exam_section, 5, 0.25),
      ('9d9f8972-b314-4308-ab58-8f066e8bcd93'::uuid, 'part1_mcq'::public.exam_section, 6, 0.25),
      ('37feb18e-720c-45ca-a2ae-4f87f1961270'::uuid, 'part1_mcq'::public.exam_section, 7, 0.25),
      ('3eb32ebe-683d-5351-9508-e150908a6501'::uuid, 'part1_mcq'::public.exam_section, 8, 0.25),
      ('070363fa-df96-5124-ac35-1b1bd0ae2a62'::uuid, 'part1_mcq'::public.exam_section, 9, 0.25),
      ('7671fbac-60c7-52d6-9082-d894a9aa10c0'::uuid, 'part1_mcq'::public.exam_section, 10, 0.25),
      ('44a23608-dc35-5ca2-8496-be8cc15d0478'::uuid, 'part1_mcq'::public.exam_section, 11, 0.25),
      ('e7cd8902-9648-5371-aea1-12237f70844d'::uuid, 'part1_mcq'::public.exam_section, 12, 0.25),
      ('1939fe08-203f-5fb4-9306-5828ef28985c'::uuid, 'part1_mcq'::public.exam_section, 13, 0.25),
      ('1ddf84ee-b669-55f7-91db-8dbfda7732d3'::uuid, 'part1_mcq'::public.exam_section, 14, 0.25),
      ('c75df679-988d-5e91-b8a3-6566c7616208'::uuid, 'part1_mcq'::public.exam_section, 15, 0.25),
      ('459ef2c1-67ee-4b46-8ca7-ee4f79070e62'::uuid, 'part1_mcq'::public.exam_section, 16, 0.25),
      ('7fd95c7a-2cfd-50ec-a2fd-96dd6c88d5ed'::uuid, 'part1_mcq'::public.exam_section, 17, 0.25),
      ('06e25c88-d92d-4c8b-afa8-6a8f11dab5c3'::uuid, 'part1_mcq'::public.exam_section, 18, 0.25),
      ('92fc1848-5ee2-5697-a56e-8d4f9dc83606'::uuid, 'part1_mcq'::public.exam_section, 19, 0.25),
      ('98c91669-a99a-5980-95a9-62ed87974d2e'::uuid, 'part1_mcq'::public.exam_section, 20, 0.25),
      ('fcca11b7-0ad7-58b7-818a-facce4d28a5b'::uuid, 'part1_mcq'::public.exam_section, 21, 0.25),
      ('293f2fe7-1e66-40f6-a745-71063a265bda'::uuid, 'part1_mcq'::public.exam_section, 22, 0.25),
      ('88292bad-4944-44cb-a20b-3d7fddce185f'::uuid, 'part1_mcq'::public.exam_section, 23, 0.25),
      ('5127f7b7-2556-5026-b1de-52b3daa927c1'::uuid, 'part1_mcq'::public.exam_section, 24, 0.25),
      ('95f54ebb-990d-4540-a624-266880f7dbbf'::uuid, 'part2_common'::public.exam_section, 1, 1.00),
      ('76cc742e-fc71-5996-bcdf-022fb88966bf'::uuid, 'part2_common'::public.exam_section, 2, 1.00),
      ('a069cf1b-c2d0-5684-80ae-6a095baad65f'::uuid, 'part2_cs'::public.exam_section, 3, 1.00),
      ('d3779ba5-52f3-5762-ab7a-f0345c4127a0'::uuid, 'part2_cs'::public.exam_section, 4, 1.00),
      ('6f972e4a-3a02-51f8-9bcf-546fa7c74a7b'::uuid, 'part2_ict'::public.exam_section, 5, 1.00),
      ('1b16b1c7-8597-4ff9-aee6-c5c394485cc8'::uuid, 'part2_ict'::public.exam_section, 6, 1.00)
    ) AS v(qid, sec, ord, pts)
    JOIN public.questions q ON q.id = v.qid AND q.is_archived = false;
  END IF;

  SELECT count(*) INTO v_count FROM public.exam_questions WHERE exam_id = '6655010d-630b-5218-8253-504ad6b8f23c';
  IF v_count = 30 THEN
    UPDATE public.exams SET is_published = true WHERE id = '6655010d-630b-5218-8253-504ad6b8f23c' AND is_published = false;
  ELSE
    RAISE NOTICE 'Đề % chỉ có % câu, chưa xuất bản.', 'de-thi-thu-tn-thpt-2025-so-tra-vinh-ma-0701', v_count;
  END IF;


  -- Đề thi thử TN THPT 2025 – Sở GD&ĐT Bến Tre (Mã đề 0501)
  INSERT INTO public.exams (id, title, slug, description, exam_type, exam_year, source, duration_minutes, total_score, is_published, is_archived)
  VALUES ('cb1bc0d2-6825-502f-86a5-9edebf2deb5c', 'Đề thi thử TN THPT 2025 – Sở GD&ĐT Bến Tre (Mã đề 0501)', 'de-thi-thu-tn-thpt-2025-so-ben-tre-ma-0501', 'Đề thi thử TN THPT 2025 – Sở GD&ĐT Bến Tre (Mã đề 0501). Gồm Phần I (24 câu trắc nghiệm, 6 điểm), Phần II phần chung (2 câu Đúng/Sai, 2 điểm) và Phần II tự chọn Khoa học máy tính hoặc Tin học ứng dụng (2 câu, 2 điểm). Thời gian 50 phút.', 'mock', 2025, 'Sở GD&ĐT Bến Tre', 50, 10.00, false, false)
  ON CONFLICT (slug) DO NOTHING;

  IF NOT EXISTS (SELECT 1 FROM public.exam_questions WHERE exam_id = 'cb1bc0d2-6825-502f-86a5-9edebf2deb5c') THEN
    INSERT INTO public.exam_questions (exam_id, question_id, section, order_index, points)
    SELECT 'cb1bc0d2-6825-502f-86a5-9edebf2deb5c', v.qid, v.sec, v.ord, v.pts
    FROM (VALUES
      ('dba30e9b-f22b-5ed5-b764-63685107c746'::uuid, 'part1_mcq'::public.exam_section, 1, 0.25),
      ('d75deebe-294e-4ad1-af03-193f1c47f43a'::uuid, 'part1_mcq'::public.exam_section, 2, 0.25),
      ('9d215849-8b9a-5513-b314-b5f7d9e3c2dd'::uuid, 'part1_mcq'::public.exam_section, 3, 0.25),
      ('42c01e90-8d7b-54a0-b974-fd90b49a296b'::uuid, 'part1_mcq'::public.exam_section, 4, 0.25),
      ('47eebbd4-f6e4-5294-a062-5f35cd8fd732'::uuid, 'part1_mcq'::public.exam_section, 5, 0.25),
      ('404a9a7e-f69d-5197-997f-7d20b517761e'::uuid, 'part1_mcq'::public.exam_section, 6, 0.25),
      ('81fa9ed6-1d91-5759-b89f-fc4c06374c9b'::uuid, 'part1_mcq'::public.exam_section, 7, 0.25),
      ('b205afdf-7803-57c5-af27-fe142ae374df'::uuid, 'part1_mcq'::public.exam_section, 8, 0.25),
      ('72a69b7f-6a2e-57e6-ba80-4684cd1f1759'::uuid, 'part1_mcq'::public.exam_section, 9, 0.25),
      ('0751d100-f173-50b9-a531-6213906a6c55'::uuid, 'part1_mcq'::public.exam_section, 10, 0.25),
      ('af181b7d-dd3a-51e6-a183-1dc3f626b1fd'::uuid, 'part1_mcq'::public.exam_section, 11, 0.25),
      ('939721e1-6042-40bf-a790-1905db791e50'::uuid, 'part1_mcq'::public.exam_section, 12, 0.25),
      ('d70edd09-fbf0-5d04-ae7f-c1e54df25298'::uuid, 'part1_mcq'::public.exam_section, 13, 0.25),
      ('877cc816-65a0-5d4a-a712-63f7f49e0fa4'::uuid, 'part1_mcq'::public.exam_section, 14, 0.25),
      ('2ca20d1b-caea-534e-afce-cbf6ecab3b83'::uuid, 'part1_mcq'::public.exam_section, 15, 0.25),
      ('81c6bfcc-8362-50e8-bf30-db9acb938903'::uuid, 'part1_mcq'::public.exam_section, 16, 0.25),
      ('6e327ff1-a237-5bc4-9e58-2b30d55010a8'::uuid, 'part1_mcq'::public.exam_section, 17, 0.25),
      ('a4b77d49-d22b-4732-a96b-1f1abce512f1'::uuid, 'part1_mcq'::public.exam_section, 18, 0.25),
      ('57165d52-c1cb-56bc-b2bd-c64dc04d6852'::uuid, 'part1_mcq'::public.exam_section, 19, 0.25),
      ('3886c72e-209d-4f19-a3a7-a14e64de20ca'::uuid, 'part1_mcq'::public.exam_section, 20, 0.25),
      ('b8268c89-a38a-5576-a676-08e1e1786303'::uuid, 'part1_mcq'::public.exam_section, 21, 0.25),
      ('990ea3ca-ae24-5b41-8f72-bdf23b9b9a51'::uuid, 'part1_mcq'::public.exam_section, 22, 0.25),
      ('2e0cca4d-4b47-5583-8903-bd9428c9c77f'::uuid, 'part1_mcq'::public.exam_section, 23, 0.25),
      ('71b643ad-0e93-49bf-a61d-f70001197f66'::uuid, 'part1_mcq'::public.exam_section, 24, 0.25),
      ('6ea5562c-925e-4298-a624-55f25137cacc'::uuid, 'part2_common'::public.exam_section, 1, 1.00),
      ('c76225fa-f89a-4f4c-a6b6-5a3e082497c2'::uuid, 'part2_common'::public.exam_section, 2, 1.00),
      ('9bb3fd2a-1ad4-5d50-9798-fee61b6f1bb5'::uuid, 'part2_cs'::public.exam_section, 3, 1.00),
      ('773db058-d88a-5a41-ab3b-701de72bc3ca'::uuid, 'part2_cs'::public.exam_section, 4, 1.00),
      ('a515699c-647e-4cb3-a8ee-93456e4927f5'::uuid, 'part2_ict'::public.exam_section, 5, 1.00),
      ('1964e525-a4db-49bf-ae09-3fe48a38fc78'::uuid, 'part2_ict'::public.exam_section, 6, 1.00)
    ) AS v(qid, sec, ord, pts)
    JOIN public.questions q ON q.id = v.qid AND q.is_archived = false;
  END IF;

  SELECT count(*) INTO v_count FROM public.exam_questions WHERE exam_id = 'cb1bc0d2-6825-502f-86a5-9edebf2deb5c';
  IF v_count = 30 THEN
    UPDATE public.exams SET is_published = true WHERE id = 'cb1bc0d2-6825-502f-86a5-9edebf2deb5c' AND is_published = false;
  ELSE
    RAISE NOTICE 'Đề % chỉ có % câu, chưa xuất bản.', 'de-thi-thu-tn-thpt-2025-so-ben-tre-ma-0501', v_count;
  END IF;


  -- Đề thi thử TN THPT 2025 – Sở GD&ĐT Quảng Ninh (Mã đề 0801)
  INSERT INTO public.exams (id, title, slug, description, exam_type, exam_year, source, duration_minutes, total_score, is_published, is_archived)
  VALUES ('6ae886a8-7eaf-5e54-8bc1-b978e7822584', 'Đề thi thử TN THPT 2025 – Sở GD&ĐT Quảng Ninh (Mã đề 0801)', 'de-thi-thu-tn-thpt-2025-so-quang-ninh-ma-0801', 'Đề thi thử TN THPT 2025 – Sở GD&ĐT Quảng Ninh (Mã đề 0801). Gồm Phần I (24 câu trắc nghiệm, 6 điểm), Phần II phần chung (2 câu Đúng/Sai, 2 điểm) và Phần II tự chọn Khoa học máy tính hoặc Tin học ứng dụng (2 câu, 2 điểm). Thời gian 50 phút.', 'mock', 2025, 'Sở GD&ĐT Quảng Ninh', 50, 10.00, false, false)
  ON CONFLICT (slug) DO NOTHING;

  IF NOT EXISTS (SELECT 1 FROM public.exam_questions WHERE exam_id = '6ae886a8-7eaf-5e54-8bc1-b978e7822584') THEN
    INSERT INTO public.exam_questions (exam_id, question_id, section, order_index, points)
    SELECT '6ae886a8-7eaf-5e54-8bc1-b978e7822584', v.qid, v.sec, v.ord, v.pts
    FROM (VALUES
      ('8e445167-3acb-5224-8bb6-817efcc9d9f2'::uuid, 'part1_mcq'::public.exam_section, 1, 0.25),
      ('c94482dc-50ad-521c-87b5-d90ad4b3121f'::uuid, 'part1_mcq'::public.exam_section, 2, 0.25),
      ('e93116a8-1315-4b0c-aa3a-d18d301e0113'::uuid, 'part1_mcq'::public.exam_section, 3, 0.25),
      ('e4b63d83-6346-4561-abd6-85d7ad680b23'::uuid, 'part1_mcq'::public.exam_section, 4, 0.25),
      ('f83d7249-62d8-50e4-9f97-13488343eb25'::uuid, 'part1_mcq'::public.exam_section, 5, 0.25),
      ('6dfcbd94-a405-487f-ade9-8cef24ef9fd5'::uuid, 'part1_mcq'::public.exam_section, 6, 0.25),
      ('79ad733d-28ab-53ef-9c51-3eb79b05d09e'::uuid, 'part1_mcq'::public.exam_section, 7, 0.25),
      ('95f310ea-caf3-404c-a881-1bd047dd7a3a'::uuid, 'part1_mcq'::public.exam_section, 8, 0.25),
      ('4b70f5f9-4eb5-5595-b843-90e543fb1f10'::uuid, 'part1_mcq'::public.exam_section, 9, 0.25),
      ('85785296-0067-455e-aad4-e2a2d3ffa5c8'::uuid, 'part1_mcq'::public.exam_section, 10, 0.25),
      ('031e78b8-bdec-501a-baac-68209eebe155'::uuid, 'part1_mcq'::public.exam_section, 11, 0.25),
      ('ccfb07c6-a66f-547f-b416-6e3789590537'::uuid, 'part1_mcq'::public.exam_section, 12, 0.25),
      ('4e3405de-e965-5938-936b-a38ae1ca972d'::uuid, 'part1_mcq'::public.exam_section, 13, 0.25),
      ('683ef2fa-4d13-48aa-a9d5-78d6ad8d7c8a'::uuid, 'part1_mcq'::public.exam_section, 14, 0.25),
      ('9cd0b6af-f2d1-590b-a011-85d8c1cc2025'::uuid, 'part1_mcq'::public.exam_section, 15, 0.25),
      ('b685e1cb-4cce-4458-a236-2109d59a4cb5'::uuid, 'part1_mcq'::public.exam_section, 16, 0.25),
      ('601be002-8ba8-4318-aa64-87993f8d9ebe'::uuid, 'part1_mcq'::public.exam_section, 17, 0.25),
      ('6edb0ba3-68dd-4e36-a035-2f71193c1aac'::uuid, 'part1_mcq'::public.exam_section, 18, 0.25),
      ('c7c451eb-7def-5842-bd78-8b2de47d54e6'::uuid, 'part1_mcq'::public.exam_section, 19, 0.25),
      ('09648fbc-bdbd-58af-bdfb-2a67a65b2f89'::uuid, 'part1_mcq'::public.exam_section, 20, 0.25),
      ('39e72b92-41b4-500e-a34b-c27be1ae5edd'::uuid, 'part1_mcq'::public.exam_section, 21, 0.25),
      ('2fd430ef-2ae0-45c1-a0ec-c5b38027d79f'::uuid, 'part1_mcq'::public.exam_section, 22, 0.25),
      ('6f41efbd-728c-4102-ae6e-18d255fb8a91'::uuid, 'part1_mcq'::public.exam_section, 23, 0.25),
      ('5f99e610-cb87-4af1-aaa5-3363ecc9289d'::uuid, 'part1_mcq'::public.exam_section, 24, 0.25),
      ('0721fe48-e6ca-52c6-9d8a-6e3da84d4ccb'::uuid, 'part2_common'::public.exam_section, 1, 1.00),
      ('025174c2-3d61-580f-97f4-1a6a8fa6c0c3'::uuid, 'part2_common'::public.exam_section, 2, 1.00),
      ('c0e61abb-ed0d-56f6-b817-151a6e9fe69d'::uuid, 'part2_cs'::public.exam_section, 3, 1.00),
      ('3d85b5aa-2e6e-575c-88d3-f05868d242f4'::uuid, 'part2_cs'::public.exam_section, 4, 1.00),
      ('6e1f7551-9e24-54d6-aaad-77bedadbb0e7'::uuid, 'part2_ict'::public.exam_section, 5, 1.00),
      ('0e06ae40-18b5-5082-9f97-b5910db498b5'::uuid, 'part2_ict'::public.exam_section, 6, 1.00)
    ) AS v(qid, sec, ord, pts)
    JOIN public.questions q ON q.id = v.qid AND q.is_archived = false;
  END IF;

  SELECT count(*) INTO v_count FROM public.exam_questions WHERE exam_id = '6ae886a8-7eaf-5e54-8bc1-b978e7822584';
  IF v_count = 30 THEN
    UPDATE public.exams SET is_published = true WHERE id = '6ae886a8-7eaf-5e54-8bc1-b978e7822584' AND is_published = false;
  ELSE
    RAISE NOTICE 'Đề % chỉ có % câu, chưa xuất bản.', 'de-thi-thu-tn-thpt-2025-so-quang-ninh-ma-0801', v_count;
  END IF;

END
$do$;
