-- ============================================================================
-- 0051_mock_exams_2627.sql
-- Khu vực "Chinh phục đề thi": nạp đề thi thử TN THPT năm 2027 (lần 2) của
-- Trường THPT Nghi Lộc 4 (Nghệ An), mã đề 203, lấy từ thư mục
-- Tailieuonthi/OnthitotnghiepTHPT2025/Đề thi thử 2627; đáp án theo bản ĐÁP ÁN gốc.
--   - Hai đề khảo sát đội tuyển HSG 12 Đà Nẵng (30 câu trắc nghiệm + 4 câu Đúng/Sai,
--     90 phút, không chia nhánh CS/ICT) không đúng cấu trúc TN THPT nên không nạp.
--   - 30 câu đều là câu mới, chỉ dùng trong đề: is_published = false để không đổi
--     nhóm luyện tập (RPC phòng thi không lọc is_published).
--   - Đề exam_type = 'mock', chỉ xuất bản khi đủ 30 câu.
-- Không thay đổi bảng/cột. Chạy lại nhiều lần an toàn.
-- ============================================================================

INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
SELECT v.id, t.id, NULL, v.question_type, v.cognitive_level, v.track, v.content_md, v.options, false, false, false
FROM (VALUES
  ('690e949d-9fb0-5dc2-856a-22c985d1f4aa'::uuid, '12-F', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Đề thi thử TN THPT lần 2 (2026–2027) – THPT Nghi Lộc 4, Nghệ An (Mã đề 203)

Cho đoạn mã HTML sau:

```html
<ol type="i" start="4">
  <li>Mạng LAN</li>
  <li>Mạng WAN</li>
  <li>Mạng Internet</li>
</ol>
```

Khi hiển thị trên trình duyệt, nhãn đứng trước mục “Mạng Internet” là', '[{"key":"A","text":"iii."},{"key":"B","text":"f."},{"key":"C","text":"vi."},{"key":"D","text":"6."}]'::jsonb),
  ('f3b25a86-b904-5d64-84eb-cac40f49cdfa'::uuid, '12-F', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Đề thi thử TN THPT lần 2 (2026–2027) – THPT Nghi Lộc 4, Nghệ An (Mã đề 203)

Cần định dạng các đoạn văn `<p>` với: đường viền chỉ ở cạnh dưới, nét đứt (dashed), màu đỏ, dày 3px; khoảng cách từ nội dung đến đường viền là 12px; khoảng cách từ đường viền ra các phần tử bên ngoài là 24px. Khai báo CSS nào sau đây đúng?', '[{"key":"A","text":"`p {border-bottom: 3px dashed red; padding: 24px; margin: 12px;}`"},{"key":"B","text":"`p {border-bottom: 3px dotted red; padding: 12px; margin: 24px;}`"},{"key":"C","text":"`p {border: 3px dashed red; padding: 12px; margin: 24px;}`"},{"key":"D","text":"`p {border-bottom: 3px dashed red; padding: 12px; margin: 24px;}`"}]'::jsonb),
  ('4badc6aa-5002-5786-af41-76ca7e36a0e7'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Đề thi thử TN THPT lần 2 (2026–2027) – THPT Nghi Lộc 4, Nghệ An (Mã đề 203)

Đoạn mã HTML nào sau đây tạo ô nhập văn bản mà người dùng bắt buộc phải nhập, không được để trống khi gửi biểu mẫu?', '[{"key":"A","text":"`<input type=\"required\" name=\"hoten\">`"},{"key":"B","text":"`<input type=\"text\" name=\"hoten\" must>`"},{"key":"C","text":"`<input type=\"text\" name=\"hoten\" required>`"},{"key":"D","text":"`<input type=\"text\" name=\"hoten\" value=\"required\">`"}]'::jsonb),
  ('95a9e236-adaa-512c-862b-dd79030aef5d'::uuid, '12-B', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Đề thi thử TN THPT lần 2 (2026–2027) – THPT Nghi Lộc 4, Nghệ An (Mã đề 203)

Một tệp 5 MB được chia thành nhiều gói tin để gửi qua Internet. Một số gói tin đến máy nhận sai thứ tự và có một gói bị mất. Giao thức nào sau đây chịu trách nhiệm sắp xếp lại các gói tin theo đúng thứ tự và yêu cầu gửi lại gói tin bị mất?', '[{"key":"A","text":"DNS."},{"key":"B","text":"IP."},{"key":"C","text":"HTTP."},{"key":"D","text":"TCP."}]'::jsonb),
  ('165ec928-050e-56d3-82a2-0640fb4fc657'::uuid, '12-B', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Đề thi thử TN THPT lần 2 (2026–2027) – THPT Nghi Lộc 4, Nghệ An (Mã đề 203)

Địa chỉ IPv4 nào sau đây có dạng nhị phân là `11000000.10101000.00001010.01100101`?', '[{"key":"A","text":"192.168.10.100"},{"key":"B","text":"192.168.12.101"},{"key":"C","text":"172.168.10.101"},{"key":"D","text":"192.168.10.101"}]'::jsonb),
  ('7943a6d6-3c80-5a2d-bc29-b0d1d3070850'::uuid, '12-F', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Đề thi thử TN THPT lần 2 (2026–2027) – THPT Nghi Lộc 4, Nghệ An (Mã đề 203)

Cho đoạn mã HTML sau:

```html
<table border="1">
  <tr><th rowspan="2">Lớp</th><th colspan="2">Điểm</th></tr>
  <tr><td>Toán</td><td>Tin</td></tr>
  <tr><td>12A</td><td>8</td><td>9</td></tr>
</table>
```

Phát biểu nào sau đây đúng về bảng được hiển thị?', '[{"key":"A","text":"Bảng có 4 hàng, 3 cột; ô “Lớp” và ô “Điểm” đều chiếm 2 hàng."},{"key":"B","text":"Bảng có 3 hàng, 3 cột; ô “Lớp” chiếm 2 hàng, ô “Điểm” chiếm 2 cột."},{"key":"C","text":"Bảng có 3 hàng, 4 cột; ô “Lớp” chiếm 2 cột, ô “Điểm” chiếm 2 hàng."},{"key":"D","text":"Bảng có 3 hàng, 2 cột; ô “Lớp” chiếm 2 hàng, ô “Điểm” chiếm 2 cột."}]'::jsonb),
  ('0f9a02ce-0e05-57ca-ac37-f52b405e384b'::uuid, '11-F', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Đề thi thử TN THPT lần 2 (2026–2027) – THPT Nghi Lộc 4, Nghệ An (Mã đề 203)

Mỗi giáo viên có thể dạy nhiều lớp và mỗi lớp có nhiều giáo viên dạy. Cơ sở dữ liệu có hai bảng GIAOVIEN(MaGV, HoTen, Mon) và LOP(MaLop, TenLop). Để lưu thông tin “giáo viên nào dạy lớp nào” theo mô hình quan hệ, cách thiết kế nào sau đây phù hợp nhất?', '[{"key":"A","text":"Thêm trường MaLop vào bảng GIAOVIEN."},{"key":"B","text":"Gộp bảng GIAOVIEN và bảng LOP thành một bảng duy nhất."},{"key":"C","text":"Tạo thêm bảng DAY(MaGV, MaLop), trong đó MaGV và MaLop là khóa ngoài và cùng làm khóa chính."},{"key":"D","text":"Thêm trường MaGV vào bảng LOP."}]'::jsonb),
  ('f593cdb6-cef8-52c7-87d0-5ed8d79a9f78'::uuid, '12-F', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Đề thi thử TN THPT lần 2 (2026–2027) – THPT Nghi Lộc 4, Nghệ An (Mã đề 203)

Cho đoạn mã CSS và HTML sau:

**CSS**
```css
.khung {
  width: 500px;
  padding: 15px;
  border: 5px solid black;
  box-sizing: border-box;
}
.khung p {
  width: 100%;
  margin: 0;
  padding: 0;
}
```

**HTML**
```html
<div class="khung">
  <p>Nội dung</p>
</div>
```

Độ rộng vùng nội dung (content) của phần tử `<p>` là', '[{"key":"A","text":"500px."},{"key":"B","text":"460px."},{"key":"C","text":"430px."},{"key":"D","text":"470px."}]'::jsonb),
  ('4e85c5d8-bc7f-5035-b393-d3cef8d5d36d'::uuid, '12-F', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Đề thi thử TN THPT lần 2 (2026–2027) – THPT Nghi Lộc 4, Nghệ An (Mã đề 203)

Cho đoạn mã CSS và HTML sau:

**CSS**
```css
div p {color: green;}
.note {color: blue;}
section > p.note {color: orange;}
#main p {color: purple;}
```

**HTML**
```html
<div id="box">
  <section>
    <p class="note">Tin học</p>
  </section>
</div>
```

Khi hiển thị trên trình duyệt, dòng chữ “Tin học” có màu gì?', '[{"key":"A","text":"Màu xanh lá."},{"key":"B","text":"Màu xanh dương."},{"key":"C","text":"Màu tím."},{"key":"D","text":"Màu cam."}]'::jsonb),
  ('9baaf662-6420-535e-a0e9-369ae48b3f07'::uuid, '12-F', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Đề thi thử TN THPT lần 2 (2026–2027) – THPT Nghi Lộc 4, Nghệ An (Mã đề 203)

Cho biểu mẫu HTML sau (đặt trong trang web chạy trên máy chủ):

```html
<form action="gui.php" method="get">
  <input type="text" name="ten" value="An">
  <input type="number" id="tuoi" value="17">
  <input type="submit" value="Gửi">
</form>
```

Khi người dùng nhấn nút “Gửi”, phần dữ liệu được gắn vào địa chỉ URL của trang nhận (sau dấu `?`) là', '[{"key":"A","text":"`ten=An`"},{"key":"B","text":"`ten=An&tuoi=17`"},{"key":"C","text":"`ten=An&tuoi=17&submit=Gửi`"},{"key":"D","text":"`tuoi=17`"}]'::jsonb),
  ('6017017d-e1f9-5713-b9bd-f447eafd4f30'::uuid, '12-B', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Đề thi thử TN THPT lần 2 (2026–2027) – THPT Nghi Lộc 4, Nghệ An (Mã đề 203)

Một ngôi nhà 3 tầng có modem – router đặt ở tầng 1. Sóng Wi-Fi ở tầng 3 rất yếu, trong khi đã có sẵn một đường cáp mạng đi từ tầng 1 lên tầng 3. Giải pháp nào sau đây hiệu quả nhất để có Wi-Fi mạnh và ổn định ở tầng 3?', '[{"key":"A","text":"Lắp thêm một Modem thứ hai ở tầng 3 để tạo mạng Internet riêng cho tầng này."},{"key":"B","text":"Lắp thêm một Access Point ở tầng 3 và nối vào mạng LAN bằng đường cáp mạng có sẵn."},{"key":"C","text":"Lắp thêm một Switch ở tầng 3 và nối vào đường cáp mạng có sẵn."},{"key":"D","text":"Nâng cấp gói cước Internet lên tốc độ cao hơn."}]'::jsonb),
  ('04e36685-afaf-5be2-a3fc-142e49ee867d'::uuid, '12-F', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Đề thi thử TN THPT lần 2 (2026–2027) – THPT Nghi Lộc 4, Nghệ An (Mã đề 203)

Một website có cấu trúc thư mục như sau:

```text
website/
├── index.html
├── css/
│   └── style.css
├── images/
│   └── logo.png
└── pages/
    └── gioithieu.html
```

Trong tệp `pages/gioithieu.html` cần liên kết tới tệp định dạng `style.css` và chèn ảnh `logo.png`. Cặp khai báo nào sau đây đúng?', '[{"key":"A","text":"`<link rel=\"stylesheet\" href=\"../css/style.css\">` và `<img src=\"../images/logo.png\">`"},{"key":"B","text":"`<link rel=\"stylesheet\" href=\"../css/style.css\">` và `<img src=\"../logo.png\">`"},{"key":"C","text":"`<link rel=\"stylesheet\" href=\"./css/style.css\">` và `<img src=\"./images/logo.png\">`"},{"key":"D","text":"`<link rel=\"stylesheet\" href=\"css/style.css\">` và `<img src=\"images/logo.png\">`"}]'::jsonb),
  ('1a9e1720-1f9f-5869-b430-1bd5e402a477'::uuid, '12-B', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Đề thi thử TN THPT lần 2 (2026–2027) – THPT Nghi Lộc 4, Nghệ An (Mã đề 203)

Một tệp có dung lượng 900 MB được tải về qua đường truyền ổn định với tốc độ 72 Mbps (mê-ga-bit trên giây). Coi 1 MB = 8 Mb và bỏ qua mọi chi phí khác, thời gian tải tệp xấp xỉ là', '[{"key":"A","text":"800 giây."},{"key":"B","text":"50 giây."},{"key":"C","text":"100 giây."},{"key":"D","text":"12,5 giây."}]'::jsonb),
  ('2b11cbd9-55e4-51ba-9b14-8306339557dd'::uuid, '12-B', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Đề thi thử TN THPT lần 2 (2026–2027) – THPT Nghi Lộc 4, Nghệ An (Mã đề 203)

Phòng máy cần kết nối 45 thiết bị (gồm máy tính, máy in và Router) vào mạng LAN. Nhà trường dùng các switch 16 cổng, nối với nhau theo kiểu chuỗi; mỗi đường cáp nối hai switch chiếm 1 cổng ở mỗi switch. Số switch ít nhất cần dùng là', '[{"key":"A","text":"4."},{"key":"B","text":"2."},{"key":"C","text":"3."},{"key":"D","text":"5."}]'::jsonb),
  ('13e7874f-d0a9-52c5-b336-61d0ace059a4'::uuid, '12-B', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Đề thi thử TN THPT lần 2 (2026–2027) – THPT Nghi Lộc 4, Nghệ An (Mã đề 203)

Một học sinh gõ địa chỉ https://www.nghiloc4.edu.vn vào trình duyệt thì nhận được thông báo “Không tìm thấy máy chủ”. Em đó thử ping trực tiếp tới địa chỉ IP 203.0.113.10 của máy chủ web này thì nhận được phản hồi bình thường. Nguyên nhân nhiều khả năng nhất của sự cố là', '[{"key":"A","text":"cáp mạng nối máy tính với switch bị đứt."},{"key":"B","text":"máy chủ web đã bị tắt nguồn."},{"key":"C","text":"máy chủ DNS mà máy tính đang dùng cấu hình sai hoặc không phản hồi."},{"key":"D","text":"máy tính chưa được cài giao thức TCP/IP."}]'::jsonb),
  ('1e6cdb1e-5f95-5f5d-8f7a-fba5734fcf60'::uuid, '11-F', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Đề thi thử TN THPT lần 2 (2026–2027) – THPT Nghi Lộc 4, Nghệ An (Mã đề 203)

Cho dữ liệu của hai bảng HOCSINH và DIEM như sau:

**HOCSINH**

| MaHS | HoTen | Lop |
|---|---|---|
| HS01 | An | 12A |
| HS02 | Bình | 12A |
| HS03 | Chi | 12B |
| HS04 | Dũng | 12B |

**DIEM**

| MaHS | MaMon | Diem |
|---|---|---|
| HS01 | TIN | 9 |
| HS01 | TOAN | 8 |
| HS02 | TIN | 6 |
| HS03 | TIN | 8 |
| HS03 | TOAN | 10 |
| HS03 | LY | 7 |
| HS04 | TOAN | 5 |

Câu truy vấn:

```sql
SELECT HoTen, MaMon
FROM HOCSINH INNER JOIN DIEM ON HOCSINH.MaHS = DIEM.MaHS
WHERE Diem >= 8 OR Lop = ''12B'';
```

Kết quả của câu truy vấn có bao nhiêu hàng dữ liệu?', '[{"key":"A","text":"4."},{"key":"B","text":"5."},{"key":"C","text":"7."},{"key":"D","text":"6."}]'::jsonb),
  ('bb18e781-7d6c-5624-bb4c-80d6b5418891'::uuid, '12-F', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Đề thi thử TN THPT lần 2 (2026–2027) – THPT Nghi Lộc 4, Nghệ An (Mã đề 203)

Cho đoạn mã CSS và HTML sau:

**CSS**
```css
section > p {color: red;}
h2 + p {font-weight: bold;}
```

**HTML**
```html
<section>
  <h2>Tin tức</h2>
  <p>P1</p>
  <div><p>P2</p></div>
  <p>P3</p>
</section>
<p>P4</p>
```

Những đoạn văn nào hiển thị đồng thời chữ màu đỏ và chữ đậm?', '[{"key":"A","text":"Đoạn P1 và P4."},{"key":"B","text":"Chỉ đoạn P1."},{"key":"C","text":"Đoạn P1, P2 và P3."},{"key":"D","text":"Đoạn P1 và P3."}]'::jsonb),
  ('3d883622-18fa-5da6-8d79-dd49965a25b4'::uuid, '11-F', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Đề thi thử TN THPT lần 2 (2026–2027) – THPT Nghi Lộc 4, Nghệ An (Mã đề 203)

Cơ sở dữ liệu có hai bảng HOCSINH(MaHS, HoTen) và DIEM(MaHS, MaMon, Diem); trường MaHS trong bảng DIEM là khóa ngoài tham chiếu đến bảng HOCSINH và hệ quản trị đã thiết lập ràng buộc toàn vẹn tham chiếu. Học sinh HS03 hiện có 3 bản ghi trong bảng DIEM. Để xóa HS03 khỏi cơ sở dữ liệu mà không vi phạm ràng buộc, cần thực hiện thao tác nào sau đây?', '[{"key":"A","text":"Xóa các bản ghi của HS03 trong bảng DIEM trước, sau đó xóa bản ghi của HS03 trong bảng HOCSINH."},{"key":"B","text":"Xóa trường MaHS khỏi bảng DIEM, sau đó xóa bản ghi của HS03 trong bảng HOCSINH."},{"key":"C","text":"Chỉ xóa bản ghi của HS03 trong bảng HOCSINH, hệ quản trị sẽ tự động xóa các bản ghi liên quan."},{"key":"D","text":"Xóa bản ghi của HS03 trong bảng HOCSINH trước, sau đó xóa các bản ghi của HS03 trong bảng DIEM."}]'::jsonb),
  ('a57aef93-2d06-58d3-a90f-513439ac5b66'::uuid, '10-F', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Đề thi thử TN THPT lần 2 (2026–2027) – THPT Nghi Lộc 4, Nghệ An (Mã đề 203)

Chọn một trong hai ngôn ngữ lập trình Python hoặc C++ để tìm hiểu đoạn chương trình sau:

**Python**
```python
s = "BANGTHONGKE"
kq = ""
for i in range(len(s)):
    if i % 3 == 0:
        kq = s[i] + kq
print(kq)
```

**C++**
```cpp
string s = "BANGTHONGKE";
string kq = "";
for (int i = 0; i < s.length(); i++)
    if (i % 3 == 0)
        kq = s[i] + kq;
cout << kq;
```

Xâu nào sau đây được hiển thị trên màn hình sau khi thực hiện đoạn chương trình trên?', '[{"key":"A","text":"EKOG"},{"key":"B","text":"BGOK"},{"key":"C","text":"KOGB"},{"key":"D","text":"BGOE"}]'::jsonb),
  ('06cdb151-7871-5b8f-a4c4-e53a630b471e'::uuid, '10-F', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Đề thi thử TN THPT lần 2 (2026–2027) – THPT Nghi Lộc 4, Nghệ An (Mã đề 203)

Chọn một trong hai ngôn ngữ lập trình Python hoặc C++ để tìm hiểu đoạn chương trình sau:

**Python**
```python
n = 2468135
t = 0
while n > 0:
    c = n % 10
    if c % 2 == 1:
        t = t * 10 + c
    else:
        t = t + c
    n = n // 10
print(t)
```

**C++**
```cpp
int n = 2468135, t = 0;
while (n > 0) {
    int c = n % 10;
    if (c % 2 == 1)
        t = t * 10 + c;
    else
        t = t + c;
    n = n / 10;
}
cout << t;
```

Giá trị nào sau đây được hiển thị trên màn hình sau khi thực hiện đoạn chương trình trên?', '[{"key":"A","text":"551."},{"key":"B","text":"531."},{"key":"C","text":"549."},{"key":"D","text":"135."}]'::jsonb),
  ('a0e5b061-36c6-5e28-afb5-539252deb0c4'::uuid, '10-F', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Đề thi thử TN THPT lần 2 (2026–2027) – THPT Nghi Lộc 4, Nghệ An (Mã đề 203)

Chọn một trong hai ngôn ngữ lập trình Python hoặc C++ để tìm hiểu đoạn chương trình sau:

**Python**
```python
A = [4, 9, 7, 9, 2]
max1 = 0
max2 = 0
for x in A:
    if x > max1:
        max2 = max1
        max1 = x
    elif x > max2 and ......:
        max2 = x
print(max2)
```

**C++**
```cpp
int A[] = {4, 9, 7, 9, 2};
int max1 = 0, max2 = 0;
for (int i = 0; i < 5; i++) {
    int x = A[i];
    if (x > max1) {
        max2 = max1;
        max1 = x;
    }
    else if (x > max2 && ......)
        max2 = x;
}
cout << max2;
```

Biểu thức nào sau đây điền vào vị trí `......` để chương trình in ra giá trị lớn thứ hai (khác giá trị lớn nhất) của dãy A?', '[{"key":"A","text":"`max2 != max1`"},{"key":"B","text":"`x != max1`"},{"key":"C","text":"`x == max1`"},{"key":"D","text":"`x < max2`"}]'::jsonb),
  ('b97b6787-317c-50fb-bb46-0ba54148894c'::uuid, '10-F', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Đề thi thử TN THPT lần 2 (2026–2027) – THPT Nghi Lộc 4, Nghệ An (Mã đề 203)

Chọn một trong hai ngôn ngữ lập trình Python hoặc C++ để tìm hiểu đoạn chương trình sau:

**Python**
```python
def f(a, b):
    d = 0
    while b != 0:
        r = a % b
        a = b
        b = r
        d = d + 1
    return a * 10 + d

print(f(252, 105))
```

**C++**
```cpp
int f(int a, int b) {
    int d = 0;
    while (b != 0) {
        int r = a % b;
        a = b;
        b = r;
        d = d + 1;
    }
    return a * 10 + d;
}
cout << f(252, 105);
```

Giá trị nào sau đây được hiển thị trên màn hình sau khi thực hiện đoạn chương trình trên?', '[{"key":"A","text":"212."},{"key":"B","text":"213."},{"key":"C","text":"214."},{"key":"D","text":"422."}]'::jsonb),
  ('e03cc11f-967e-5faa-8e5a-829354a193e1'::uuid, '10-F', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Đề thi thử TN THPT lần 2 (2026–2027) – THPT Nghi Lộc 4, Nghệ An (Mã đề 203)

Chọn một trong hai ngôn ngữ lập trình Python hoặc C++ để tìm hiểu đoạn chương trình sau:

**Python**
```python
A = [7, 3, 9, 2, 8, 5]
n = len(A)
for k in range(2):
    for i in range(n - 1 - k):
        if A[i] > A[i + 1]:
            A[i], A[i + 1] = A[i + 1], A[i]
print(A[1] + A[3])
```

**C++**
```cpp
int A[] = {7, 3, 9, 2, 8, 5};
int n = 6;
for (int k = 0; k < 2; k++)
    for (int i = 0; i < n - 1 - k; i++)
        if (A[i] > A[i + 1]) {
            int x = A[i];
            A[i] = A[i + 1];
            A[i + 1] = x;
        }
cout << A[1] + A[3];
```

Giá trị nào sau đây được hiển thị trên màn hình sau khi thực hiện đoạn chương trình trên?', '[{"key":"A","text":"7."},{"key":"B","text":"9."},{"key":"C","text":"5."},{"key":"D","text":"11."}]'::jsonb),
  ('5430a8c1-cd01-5d44-82cc-9bf2fe3d2213'::uuid, '10-F', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Đề thi thử TN THPT lần 2 (2026–2027) – THPT Nghi Lộc 4, Nghệ An (Mã đề 203)

Chọn một trong hai ngôn ngữ lập trình Python hoặc C++ để tìm hiểu đoạn chương trình sau:

**Python**
```python
dem = 0
for i in range(1, 7):
    for j in range(i + 1, 7):
        if (i * j) % 4 == 0:
            dem = dem + 1
print(dem)
```

**C++**
```cpp
int dem = 0;
for (int i = 1; i < 7; i++)
    for (int j = i + 1; j < 7; j++)
        if ((i * j) % 4 == 0)
            dem = dem + 1;
cout << dem;
```

Giá trị nào sau đây được hiển thị trên màn hình sau khi thực hiện đoạn chương trình trên?', '[{"key":"A","text":"5."},{"key":"B","text":"8."},{"key":"C","text":"7."},{"key":"D","text":"6."}]'::jsonb),
  ('a2fbabc8-a722-5af2-82e8-dbf049b4286a'::uuid, '12-B', 'true_false_group'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Đề thi thử TN THPT lần 2 (2026–2027) – THPT Nghi Lộc 4, Nghệ An (Mã đề 203)

Một công ty có 2 tầng. Tầng 1 đặt modem – router (địa chỉ 192.168.1.1), một switch 24 cổng nối với 12 máy tính, 1 máy in mạng và 1 thiết bị lưu trữ NAS. Tầng 2 đặt một switch 16 cổng nối với 10 máy tính và 2 Access Point; switch tầng 2 được nối với switch tầng 1 bằng đúng một đường cáp mạng. Router cấp địa chỉ IP tự động cho mọi thiết bị (máy tính, máy in, NAS, Access Point, điện thoại) trong dải 192.168.1.2 đến 192.168.1.50, mỗi thiết bị cần một địa chỉ riêng. Biết rằng các thiết bị cùng mạng LAN khi ba nhóm số đầu của địa chỉ IP giống nhau (192.168.1.x). Có một số nhận định sau:', '[{"key":"a","text":"Khi có thêm 30 điện thoại cùng kết nối Wi-Fi, dải địa chỉ IP trên vẫn đủ để cấp cho tất cả các thiết bị trong công ty."},{"key":"b","text":"Nếu đường cáp nối giữa hai switch bị đứt thì các máy tính ở tầng 2 không truy cập được máy in và NAS ở tầng 1."},{"key":"c","text":"Có thể đặt thủ công địa chỉ IP 192.168.1.200 (không trùng thiết bị nào khác) cho máy in mạng mà máy in vẫn hoạt động trong mạng LAN của công ty."},{"key":"d","text":"Nếu Router hỏng (các switch vẫn hoạt động, thiết bị đã có địa chỉ IP) thì các máy tính ở tầng 2 không in được trên máy in ở tầng 1 vì dữ liệu in bắt buộc phải đi qua Router."}]'::jsonb),
  ('b9a0a9c7-f62c-5b55-adab-6e3a42d3c33e'::uuid, '11-F', 'true_false_group'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Đề thi thử TN THPT lần 2 (2026–2027) – THPT Nghi Lộc 4, Nghệ An (Mã đề 203)

Công ty vận tải quản lí các chuyến đi bằng cơ sở dữ liệu gồm ba bảng:

- XE(MaXe, BienSo, LoaiXe): mã xe, biển số, loại xe; mỗi xe có một mã duy nhất.
- TAIXE(MaTX, HoTen, SDT): mã tài xế, họ tên, số điện thoại; mỗi tài xế có một mã duy nhất.
- CHUYEN(MaChuyen, MaXe, MaTX, NgayDi, DiemDen, SoKm): mã chuyến, mã xe, mã tài xế, ngày đi, điểm đến, số km; mỗi chuyến có một mã duy nhất.

Dữ liệu của bảng CHUYEN (các mã tài xế TX01, TX02, TX03 đều có trong bảng TAIXE):

| MaChuyen | MaXe | MaTX | NgayDi | DiemDen | SoKm |
|---|---|---|---|---|---|
| C1 | X1 | TX01 | 02/11/2026 | Hà Nội | 300 |
| C2 | X2 | TX02 | 05/11/2026 | Đà Nẵng | 480 |
| C3 | X1 | TX01 | 09/11/2026 | Thanh Hóa | 140 |
| C4 | X3 | TX03 | 15/11/2026 | Hà Nội | 300 |
| C5 | X2 | TX02 | 20/11/2026 | Hà Nội | 300 |
| C6 | X1 | TX03 | 28/11/2026 | Hà Tĩnh | 50 |

Một số học sinh đưa ra nhận xét sau:', '[{"key":"a","text":"Hai trường MaXe và MaTX của bảng CHUYEN là khóa ngoài, lần lượt tham chiếu đến khóa chính của bảng XE và bảng TAIXE."},{"key":"b","text":"Khi đã thiết lập ràng buộc toàn vẹn tham chiếu, có thể xóa tài xế TX02 khỏi bảng TAIXE ngay cả khi bảng CHUYEN vẫn còn các chuyến do TX02 thực hiện."},{"key":"c","text":"Câu truy vấn `SELECT TAIXE.HoTen, CHUYEN.DiemDen FROM TAIXE INNER JOIN CHUYEN ON TAIXE.MaTX = CHUYEN.MaTX WHERE SoKm > 100 AND DiemDen = ''Hà Nội'';` cho kết quả gồm 2 hàng dữ liệu."},{"key":"d","text":"Để đưa ra biển số xe và họ tên tài xế của từng chuyến đi, chỉ cần kết nối hai bảng CHUYEN và XE."}]'::jsonb),
  ('6c22621c-3467-5d8a-a0cf-55391f5ffbfc'::uuid, '11-F-CS', 'true_false_group'::public.question_type, 'van_dung'::public.cognitive_level, 'cs'::public.topic_track, '> 🏛️ **Nguồn:** Đề thi thử TN THPT lần 2 (2026–2027) – THPT Nghi Lộc 4, Nghệ An (Mã đề 203)

Cho hàm F được viết bằng ngôn ngữ lập trình Python và C++, trong đó A là mảng gồm n số nguyên (số thứ tự dòng ghi ở chú thích cuối dòng):

**Python**
```python
def F(A, n, K):                  # 1
    dem = 0                      # 2
    for i in range(n):           # 3
        s = 0                    # 4
        for j in range(i, n):    # 5
            s = s + A[j]         # 6
            if s == K:           # 7
                dem = dem + 1    # 8
            elif s > K:          # 9
                break            # 10
    return dem                   # 11
```

**C++**
```cpp
int F(int A[], int n, int K) {       // 1
    int dem = 0;                     // 2
    for (int i = 0; i < n; i++) {    // 3
        int s = 0;                   // 4
        for (int j = i; j < n; j++) {// 5
            s = s + A[j];            // 6
            if (s == K)              // 7
                dem = dem + 1;       // 8
            else if (s > K)          // 9
                break;               // 10
        }                            // 11
    }                                // 12
    return dem;                      // 13
}                                    // 14
```

Sau khi chọn một trong hai ngôn ngữ Python hoặc C++ để tìm hiểu hàm trên, có một số ý kiến sau:', '[{"key":"a","text":"Với A = (2, 3, 1, 2, 4, 3), n = 6 và K = 6, hàm F trả về giá trị 4."},{"key":"b","text":"Nếu mảng A có thể chứa số âm thì lệnh `break` ở dòng 10 vẫn không làm hàm F bỏ sót đoạn con nào có tổng bằng K."},{"key":"c","text":"Với A gồm các số nguyên dương, hàm F trả về số đoạn con gồm các phần tử liên tiếp của A có tổng đúng bằng K."},{"key":"d","text":"Nếu bỏ nhánh ở dòng 9 và dòng 10 thì với mọi mảng A gồm các số nguyên dương, giá trị hàm F trả về không đổi, nhưng số phép cộng phải thực hiện có thể tăng lên."}]'::jsonb),
  ('eb1639cf-5083-5cfa-84f1-5d49e4a1ded7'::uuid, '12-F-CS', 'true_false_group'::public.question_type, 'van_dung'::public.cognitive_level, 'cs'::public.topic_track, '> 🏛️ **Nguồn:** Đề thi thử TN THPT lần 2 (2026–2027) – THPT Nghi Lộc 4, Nghệ An (Mã đề 203)

Nhóm học sinh huấn luyện một mô hình học máy (học có giám sát) để phân loại tin nhắn SMS thành “lừa đảo” hoặc “bình thường”. Sau khi huấn luyện, nhóm đánh giá mô hình trên tập kiểm thử gồm 500 tin nhắn chưa từng dùng để huấn luyện, kết quả như bảng sau. Độ chính xác của mô hình bằng số tin dự đoán đúng chia cho tổng số tin.

| | Dự đoán: lừa đảo | Dự đoán: bình thường |
|---|---|---|
| Thực tế: lừa đảo (50 tin) | 35 | 15 |
| Thực tế: bình thường (450 tin) | 18 | 432 |

Một số học sinh đưa ra nhận xét sau:', '[{"key":"a","text":"Mô hình đã bỏ sót 30% số tin lừa đảo có trong tập kiểm thử."},{"key":"b","text":"Nếu nhóm dùng chính 500 tin của tập kiểm thử để huấn luyện thêm rồi đánh giá lại trên cùng tập đó thì kết quả mới vẫn phản ánh đúng khả năng của mô hình với tin nhắn mới."},{"key":"c","text":"Một “mô hình” luôn dự đoán mọi tin là “bình thường” cũng đạt độ chính xác 90% trên tập này, do đó chỉ dựa vào độ chính xác thì chưa đủ để đánh giá khả năng phát hiện tin lừa đảo."},{"key":"d","text":"Độ chính xác của mô hình trên tập kiểm thử là 93,4%."}]'::jsonb),
  ('e352cd6f-03bb-55e4-8195-6070b2ecbb81'::uuid, '11-F-ICT', 'true_false_group'::public.question_type, 'van_dung'::public.cognitive_level, 'ict'::public.topic_track, '> 🏛️ **Nguồn:** Đề thi thử TN THPT lần 2 (2026–2027) – THPT Nghi Lộc 4, Nghệ An (Mã đề 203)

Cửa hàng điện máy quản lí bán hàng bằng phần mềm quản trị cơ sở dữ liệu với ba bảng: LOAI(MaLoai, TenLoai); SANPHAM(MaSP, TenSP, MaLoai, DonGia); DONHANG(MaDH, MaSP, SoLuong, NgayBan). Dữ liệu của hai bảng SANPHAM và DONHANG như sau:

**SANPHAM**

| MaSP | TenSP | MaLoai | DonGia |
|---|---|---|---|
| SP1 | Laptop A | L1 | 15000000 |
| SP2 | Điện thoại B | L2 | 8000000 |
| SP3 | Tai nghe C | L3 | 1200000 |
| SP4 | Laptop D | L1 | 22000000 |

**DONHANG**

| MaDH | MaSP | SoLuong | NgayBan |
|---|---|---|---|
| DH1 | SP1 | 2 | 03/11/2026 |
| DH2 | SP2 | 5 | 10/11/2026 |
| DH3 | SP3 | 10 | 12/11/2026 |
| DH4 | SP4 | 1 | 01/12/2026 |
| DH5 | SP2 | 3 | 02/12/2026 |

Một số học sinh đưa ra nhận xét sau:', '[{"key":"a","text":"Trường NgayBan của bảng DONHANG nên chọn kiểu dữ liệu văn bản (Short Text) để thuận tiện cho việc sắp xếp theo thời gian."},{"key":"b","text":"Câu truy vấn `SELECT MaDH FROM DONHANG INNER JOIN SANPHAM ON DONHANG.MaSP = SANPHAM.MaSP WHERE SoLuong >= 3 OR DonGia > 20000000 AND NgayBan >= #2026-12-01#;` trả về 2 mã đơn hàng."},{"key":"c","text":"Trong cửa sổ thiết kế truy vấn (Query Design), các điều kiện đặt trên cùng một dòng Criteria của các trường khác nhau được kết hợp với nhau bằng phép AND."},{"key":"d","text":"Để thiết lập quan hệ một–nhiều giữa LOAI và SANPHAM, MaLoai là khóa chính của bảng LOAI và là khóa ngoài của bảng SANPHAM."}]'::jsonb),
  ('10ba36e0-2854-5403-a352-c489897ac400'::uuid, '12-F-ICT', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'ict'::public.topic_track, '> 🏛️ **Nguồn:** Đề thi thử TN THPT lần 2 (2026–2027) – THPT Nghi Lộc 4, Nghệ An (Mã đề 203)

Nhóm học sinh dùng một phần mềm tạo trang web trực tuyến để xây dựng website Câu lạc bộ Tin học gồm các trang: Trang chủ, Hoạt động, Liên hệ. Trang Hoạt động nhúng video bằng đoạn mã sau:

```html
<iframe src="https://www.youtube.com/embed/abc123" width="100%" height="315"></iframe>
```

Một số học sinh đưa ra nhận xét sau:', '[{"key":"a","text":"Sau khi website đã được xuất bản, mọi chỉnh sửa tiếp theo trong trình soạn thảo đều hiển thị ngay cho người xem mà không cần xuất bản lại."},{"key":"b","text":"Với đoạn mã nhúng trên, khi người xem thu nhỏ cửa sổ trình duyệt thì chiều rộng khung video co theo phần tử chứa nó, còn chiều cao vẫn là 315 px."},{"key":"c","text":"Thanh điều hướng được thiết lập một lần cho cả website; khi thêm trang mới và chọn hiển thị trong điều hướng thì liên kết đến trang đó xuất hiện trên thanh điều hướng."},{"key":"d","text":"Chức năng nhúng (embed) của phần mềm tạo trang web cho phép chèn nội dung từ nguồn ngoài như video, bản đồ bằng địa chỉ URL hoặc đoạn mã HTML."}]'::jsonb)
) AS v(id, topic_code, question_type, cognitive_level, track, content_md, options)
JOIN public.topics t ON t.code = v.topic_code AND t.track = v.track
ON CONFLICT (id) DO NOTHING;

INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
SELECT v.question_id, v.correct_answer, v.explanation_md
FROM (VALUES
  ('690e949d-9fb0-5dc2-856a-22c985d1f4aa'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: vi.'),
  ('f3b25a86-b904-5d64-84eb-cac40f49cdfa'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: `p {border-bottom: 3px dashed red; padding: 12px; margin: 24px;}`'),
  ('4badc6aa-5002-5786-af41-76ca7e36a0e7'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: `<input type="text" name="hoten" required>`'),
  ('95a9e236-adaa-512c-862b-dd79030aef5d'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: TCP.'),
  ('165ec928-050e-56d3-82a2-0640fb4fc657'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: 192.168.10.101'),
  ('7943a6d6-3c80-5a2d-bc29-b0d1d3070850'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Bảng có 3 hàng, 3 cột; ô “Lớp” chiếm 2 hàng, ô “Điểm” chiếm 2 cột.'),
  ('0f9a02ce-0e05-57ca-ac37-f52b405e384b'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Tạo thêm bảng DAY(MaGV, MaLop), trong đó MaGV và MaLop là khóa ngoài và cùng làm khóa chính.'),
  ('f593cdb6-cef8-52c7-87d0-5ed8d79a9f78'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: 460px.'),
  ('4e85c5d8-bc7f-5035-b393-d3cef8d5d36d'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Màu cam.'),
  ('9baaf662-6420-535e-a0e9-369ae48b3f07'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: `ten=An`'),
  ('6017017d-e1f9-5713-b9bd-f447eafd4f30'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Lắp thêm một Access Point ở tầng 3 và nối vào mạng LAN bằng đường cáp mạng có sẵn.'),
  ('04e36685-afaf-5be2-a3fc-142e49ee867d'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: `<link rel="stylesheet" href="../css/style.css">` và `<img src="../images/logo.png">`'),
  ('1a9e1720-1f9f-5869-b430-1bd5e402a477'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: 100 giây.'),
  ('2b11cbd9-55e4-51ba-9b14-8306339557dd'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: 4.'),
  ('13e7874f-d0a9-52c5-b336-61d0ace059a4'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: máy chủ DNS mà máy tính đang dùng cấu hình sai hoặc không phản hồi.'),
  ('1e6cdb1e-5f95-5f5d-8f7a-fba5734fcf60'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: 6.'),
  ('bb18e781-7d6c-5624-bb4c-80d6b5418891'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Chỉ đoạn P1.'),
  ('3d883622-18fa-5da6-8d79-dd49965a25b4'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Xóa các bản ghi của HS03 trong bảng DIEM trước, sau đó xóa bản ghi của HS03 trong bảng HOCSINH.'),
  ('a57aef93-2d06-58d3-a90f-513439ac5b66'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: KOGB'),
  ('06cdb151-7871-5b8f-a4c4-e53a630b471e'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: 551.'),
  ('a0e5b061-36c6-5e28-afb5-539252deb0c4'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: `x != max1`'),
  ('b97b6787-317c-50fb-bb46-0ba54148894c'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: 213.'),
  ('e03cc11f-967e-5faa-8e5a-829354a193e1'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: 7.'),
  ('5430a8c1-cd01-5d44-82cc-9bf2fe3d2213'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: 6.'),
  ('a2fbabc8-a722-5af2-82e8-dbf049b4286a'::uuid, '{"a":false,"b":true,"c":true,"d":false}'::jsonb, 'a) Sai. b) Đúng. c) Đúng. d) Sai.'),
  ('b9a0a9c7-f62c-5b55-adab-6e3a42d3c33e'::uuid, '{"a":true,"b":false,"c":false,"d":false}'::jsonb, 'a) Đúng. b) Sai. c) Sai. d) Sai.'),
  ('6c22621c-3467-5d8a-a0cf-55391f5ffbfc'::uuid, '{"a":false,"b":false,"c":true,"d":true}'::jsonb, 'a) Sai. b) Sai. c) Đúng. d) Đúng.'),
  ('eb1639cf-5083-5cfa-84f1-5d49e4a1ded7'::uuid, '{"a":true,"b":false,"c":true,"d":true}'::jsonb, 'a) Đúng. b) Sai. c) Đúng. d) Đúng.'),
  ('e352cd6f-03bb-55e4-8195-6070b2ecbb81'::uuid, '{"a":false,"b":false,"c":true,"d":true}'::jsonb, 'a) Sai. b) Sai. c) Đúng. d) Đúng.'),
  ('10ba36e0-2854-5403-a352-c489897ac400'::uuid, '{"a":false,"b":true,"c":true,"d":true}'::jsonb, 'a) Sai. b) Đúng. c) Đúng. d) Đúng.')
) AS v(question_id, correct_answer, explanation_md)
JOIN public.questions q ON q.id = v.question_id
ON CONFLICT (question_id) DO NOTHING;

DO $do$
DECLARE
  v_count integer;
BEGIN

  -- Đề thi thử TN THPT lần 2 (2026–2027) – THPT Nghi Lộc 4, Nghệ An (Mã đề 203)
  INSERT INTO public.exams (id, title, slug, description, exam_type, exam_year, source, duration_minutes, total_score, is_published, is_archived)
  VALUES ('1811633f-9c54-5993-862b-f66d98158a72', 'Đề thi thử TN THPT lần 2 (2026–2027) – THPT Nghi Lộc 4, Nghệ An (Mã đề 203)', 'de-thi-thu-tn-thpt-2027-thpt-nghi-loc-4-lan-2-ma-203', 'Đề thi thử TN THPT lần 2 (2026–2027) – THPT Nghi Lộc 4, Nghệ An (Mã đề 203). Gồm Phần I (24 câu trắc nghiệm, 6 điểm), Phần II phần chung (2 câu Đúng/Sai, 2 điểm) và Phần II tự chọn Khoa học máy tính hoặc Tin học ứng dụng (2 câu, 2 điểm). Thời gian 50 phút.', 'mock', 2027, 'Trường THPT Nghi Lộc 4 (Nghệ An)', 50, 10.00, false, false)
  ON CONFLICT (slug) DO NOTHING;

  IF NOT EXISTS (SELECT 1 FROM public.exam_questions WHERE exam_id = '1811633f-9c54-5993-862b-f66d98158a72') THEN
    INSERT INTO public.exam_questions (exam_id, question_id, section, order_index, points)
    SELECT '1811633f-9c54-5993-862b-f66d98158a72', v.qid, v.sec, v.ord, v.pts
    FROM (VALUES
      ('690e949d-9fb0-5dc2-856a-22c985d1f4aa'::uuid, 'part1_mcq'::public.exam_section, 1, 0.25),
      ('f3b25a86-b904-5d64-84eb-cac40f49cdfa'::uuid, 'part1_mcq'::public.exam_section, 2, 0.25),
      ('4badc6aa-5002-5786-af41-76ca7e36a0e7'::uuid, 'part1_mcq'::public.exam_section, 3, 0.25),
      ('95a9e236-adaa-512c-862b-dd79030aef5d'::uuid, 'part1_mcq'::public.exam_section, 4, 0.25),
      ('165ec928-050e-56d3-82a2-0640fb4fc657'::uuid, 'part1_mcq'::public.exam_section, 5, 0.25),
      ('7943a6d6-3c80-5a2d-bc29-b0d1d3070850'::uuid, 'part1_mcq'::public.exam_section, 6, 0.25),
      ('0f9a02ce-0e05-57ca-ac37-f52b405e384b'::uuid, 'part1_mcq'::public.exam_section, 7, 0.25),
      ('f593cdb6-cef8-52c7-87d0-5ed8d79a9f78'::uuid, 'part1_mcq'::public.exam_section, 8, 0.25),
      ('4e85c5d8-bc7f-5035-b393-d3cef8d5d36d'::uuid, 'part1_mcq'::public.exam_section, 9, 0.25),
      ('9baaf662-6420-535e-a0e9-369ae48b3f07'::uuid, 'part1_mcq'::public.exam_section, 10, 0.25),
      ('6017017d-e1f9-5713-b9bd-f447eafd4f30'::uuid, 'part1_mcq'::public.exam_section, 11, 0.25),
      ('04e36685-afaf-5be2-a3fc-142e49ee867d'::uuid, 'part1_mcq'::public.exam_section, 12, 0.25),
      ('1a9e1720-1f9f-5869-b430-1bd5e402a477'::uuid, 'part1_mcq'::public.exam_section, 13, 0.25),
      ('2b11cbd9-55e4-51ba-9b14-8306339557dd'::uuid, 'part1_mcq'::public.exam_section, 14, 0.25),
      ('13e7874f-d0a9-52c5-b336-61d0ace059a4'::uuid, 'part1_mcq'::public.exam_section, 15, 0.25),
      ('1e6cdb1e-5f95-5f5d-8f7a-fba5734fcf60'::uuid, 'part1_mcq'::public.exam_section, 16, 0.25),
      ('bb18e781-7d6c-5624-bb4c-80d6b5418891'::uuid, 'part1_mcq'::public.exam_section, 17, 0.25),
      ('3d883622-18fa-5da6-8d79-dd49965a25b4'::uuid, 'part1_mcq'::public.exam_section, 18, 0.25),
      ('a57aef93-2d06-58d3-a90f-513439ac5b66'::uuid, 'part1_mcq'::public.exam_section, 19, 0.25),
      ('06cdb151-7871-5b8f-a4c4-e53a630b471e'::uuid, 'part1_mcq'::public.exam_section, 20, 0.25),
      ('a0e5b061-36c6-5e28-afb5-539252deb0c4'::uuid, 'part1_mcq'::public.exam_section, 21, 0.25),
      ('b97b6787-317c-50fb-bb46-0ba54148894c'::uuid, 'part1_mcq'::public.exam_section, 22, 0.25),
      ('e03cc11f-967e-5faa-8e5a-829354a193e1'::uuid, 'part1_mcq'::public.exam_section, 23, 0.25),
      ('5430a8c1-cd01-5d44-82cc-9bf2fe3d2213'::uuid, 'part1_mcq'::public.exam_section, 24, 0.25),
      ('a2fbabc8-a722-5af2-82e8-dbf049b4286a'::uuid, 'part2_common'::public.exam_section, 1, 1.00),
      ('b9a0a9c7-f62c-5b55-adab-6e3a42d3c33e'::uuid, 'part2_common'::public.exam_section, 2, 1.00),
      ('6c22621c-3467-5d8a-a0cf-55391f5ffbfc'::uuid, 'part2_cs'::public.exam_section, 3, 1.00),
      ('eb1639cf-5083-5cfa-84f1-5d49e4a1ded7'::uuid, 'part2_cs'::public.exam_section, 4, 1.00),
      ('e352cd6f-03bb-55e4-8195-6070b2ecbb81'::uuid, 'part2_ict'::public.exam_section, 5, 1.00),
      ('10ba36e0-2854-5403-a352-c489897ac400'::uuid, 'part2_ict'::public.exam_section, 6, 1.00)
    ) AS v(qid, sec, ord, pts)
    JOIN public.questions q ON q.id = v.qid AND q.is_archived = false;
  END IF;

  SELECT count(*) INTO v_count FROM public.exam_questions WHERE exam_id = '1811633f-9c54-5993-862b-f66d98158a72';
  IF v_count = 30 THEN
    UPDATE public.exams SET is_published = true WHERE id = '1811633f-9c54-5993-862b-f66d98158a72' AND is_published = false;
  ELSE
    RAISE NOTICE 'Đề % chỉ có % câu, chưa xuất bản.', 'de-thi-thu-tn-thpt-2027-thpt-nghi-loc-4-lan-2-ma-203', v_count;
  END IF;

END
$do$;
