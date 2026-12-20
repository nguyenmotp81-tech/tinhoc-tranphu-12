-- ============================================================================
-- 0033_bo_de_2526_questions.sql
-- Nạp 607 câu hỏi mới (478 trắc nghiệm, 129 đúng/sai) từ
-- "Bộ đề ôn thi tốt nghiệp 2526" (30 đề thi thử các Sở/Trường).
-- Đã khử trùng lặp với toàn bộ ngân hàng hiện có; đáp án lấy từ file đáp án
-- giáo viên đã tô, phần còn lại do giáo viên duyệt. Chạy lại an toàn (idempotent).
-- ============================================================================

-- Batch 1 (80 câu)
INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
SELECT v.id, t.id, NULL, v.question_type, v.cognitive_level, v.track, v.content_md, v.options, false, true, false
FROM (VALUES
  ('f4a2b212-c31d-511e-8bd6-803675136f2c'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát HS lớp 12 năm 2025 – Sở GD&ĐT Bình Thuận

Cho định dạng CSS như sau:

```css
#tieude {color: steelblue; font-size: 22px;}
```

Đoạn mã HTML nào sau đây dùng để áp dụng định dạng CSS trên cho phần tử h2?', '[{"key":"A","text":"<h2 class=\"tieude\">Giới thiệu lớp 12A</h2>"},{"key":"B","text":"<h2 id=\"tieude\">Giới thiệu lớp 12A</h2>"},{"key":"C","text":"<h2 style=\"tieude\">Giới thiệu lớp 12A</h2>"},{"key":"D","text":"<h2 #tieude>Giới thiệu lớp 12A</h2>"}]'::jsonb),
  ('46ff1ac5-c315-5b76-8912-4eb84602a61c'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát HS lớp 12 năm 2025 – Sở GD&ĐT Bình Thuận

Phương án nào sau đây là KHÔNG đúng khi nói về khả năng của AI?', '[{"key":"A","text":"Có khả năng thể hiện cảm xúc giống hệt như con người."},{"key":"B","text":"Có thể chơi cờ giỏi hơn con người."},{"key":"C","text":"Có thể học từ dữ liệu."},{"key":"D","text":"Có thể chẩn đoán bệnh dựa trên hình ảnh."}]'::jsonb),
  ('bda09ac5-b10c-5c5d-a163-0480b231c8a9'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát HS lớp 12 năm 2025 – Sở GD&ĐT Bình Thuận

Xe tự lái là thành tựu nổi bật của lĩnh vực nào sau đây?', '[{"key":"A","text":"Quản lý nhân sự."},{"key":"B","text":"Trí tuệ nhân tạo và học máy."},{"key":"C","text":"Phân tích văn bản."},{"key":"D","text":"Xử lý ảnh y tế."}]'::jsonb),
  ('17cebc31-d6e5-5556-8d60-87fedc73505c'::uuid, '12-G', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát HS lớp 12 năm 2025 – Sở GD&ĐT Bình Thuận

Người làm nghề sửa chữa và bảo trì máy tính cần thực hiện công việc nào sau đây?', '[{"key":"A","text":"Chỉ cài đặt phần mềm ứng dụng cho máy tính."},{"key":"B","text":"Cập nhật hệ điều hành định kì hàng tháng."},{"key":"C","text":"Cài đặt phần mềm bảo mật cho máy tính."},{"key":"D","text":"Kiểm soát và duy trì hoạt động của máy tính."}]'::jsonb),
  ('54aa1dc1-3361-5cb9-a473-7af8174f61db'::uuid, '12-D', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát HS lớp 12 năm 2025 – Sở GD&ĐT Bình Thuận

Phương án nào dưới đây là đúng khi nói về ưu điểm của giao tiếp trong không gian mạng?', '[{"key":"A","text":"Có độ tin cậy, bảo mật cao."},{"key":"B","text":"Kiểm soát nguồn thông tin dễ dàng."},{"key":"C","text":"Mở rộng kết nối xã hội."},{"key":"D","text":"Không bị ảnh hưởng bởi sự cố kỹ thuật."}]'::jsonb),
  ('e9fa54f5-e158-5a01-bb85-3a74ee6b9e84'::uuid, '12-D', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát HS lớp 12 năm 2025 – Sở GD&ĐT Bình Thuận

Trên một diễn đàn trực tuyến về thể thao, một bạn học sinh nhận được bình luận phê phán về bài đăng của mình từ một thành viên khác. Phương án nào sau đây là hành động phù hợp và tôn trọng người khác?', '[{"key":"A","text":"Trả lời bình luận một cách lịch sự, rõ ràng."},{"key":"B","text":"Xóa bình luận phê phán và chặn người viết."},{"key":"C","text":"Sao chép và gửi lại bình luận để châm biếm."},{"key":"D","text":"Yêu cầu người bình luận phê phán phải xóa ngay."}]'::jsonb),
  ('2b5029e8-b7e0-59f4-86c0-73ac264fc2e0'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát HS lớp 12 năm 2025 – Sở GD&ĐT Bình Thuận

Trong HTML, khai báo nào sau đây giúp chèn ảnh “image.jpg” vào trang web?', '[{"key":"A","text":"<img src=\"image.jpg\" alt=\"ảnh sông Cà Ty\">"},{"key":"B","text":"<img href=\"image.jpg\" alt=\"ảnh sông Cà Ty\">"},{"key":"C","text":"<image link=\"image.jpg\" alt=\"ảnh sông Cà Ty\">"},{"key":"D","text":"<image href=\"image.jpg\" alt=\"ảnh sông Cà Ty\">"}]'::jsonb),
  ('3104dd31-b6da-5cf2-9aa2-85b748ceffba'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát HS lớp 12 năm 2025 – Sở GD&ĐT Bình Thuận

Thẻ HTML nào sau đây được dùng để khai báo tiêu đề của trang web?', '[{"key":"A","text":"<head>"},{"key":"B","text":"<meta>"},{"key":"C","text":"<title>"},{"key":"D","text":"<body>"}]'::jsonb),
  ('f494956a-75bc-513d-83a3-7a269b79260c'::uuid, '12-F', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát HS lớp 12 năm 2025 – Sở GD&ĐT Bình Thuận

Cho đoạn mã HTML sau:

```html
<input type="radio" name="optGioitinh" value="1"> Nam
<input type="radio" name="optGioitinh" value="0"> Nữ
```

Phương án nào sau đây nêu đúng ý nghĩa của đoạn lệnh trên?', '[{"key":"A","text":"Tạo hộp kiểm có nhãn “Nam” và hộp kiểm có nhãn “Nữ” trên biểu mẫu và chỉ cho phép người dùng chọn được một mục chọn."},{"key":"B","text":"Tạo nút chọn có nhãn “Nam” và nút chọn có nhãn “Nữ” trên biểu mẫu và chỉ cho phép người dùng chọn được một mục chọn."},{"key":"C","text":"Tạo hộp kiểm có nhãn “Nam” và hộp kiểm có nhãn “Nữ” trên biểu mẫu và cho phép người dùng chọn được cả hai mục chọn."},{"key":"D","text":"Tạo nút chọn có nhãn “Nam” và nút chọn có nhãn “Nữ” trên biểu mẫu và cho phép người dùng chọn được cả hai mục chọn."}]'::jsonb),
  ('f5ccb7fe-d1df-5718-8551-b16fd3220256'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát HS lớp 12 năm 2025 – Sở GD&ĐT Bình Thuận

Địa chỉ IP khác với địa chỉ MAC ở điểm nào sau đây?', '[{"key":"A","text":"IP là địa chỉ của các thiết bị trong mạng Internet, MAC là địa chỉ của các thiết bị trong mạng WAN."},{"key":"B","text":"IP là địa chỉ tạm thời của các thiết bị trong mạng LAN, MAC là địa chỉ cố định trong mạng Internet."},{"key":"C","text":"IP là địa chỉ phần cứng của các thiết bị trong mạng LAN, MAC là địa chỉ logic trong mạng Internet."},{"key":"D","text":"IP là địa chỉ của các thiết bị trong mạng Internet, MAC là địa chỉ của các thiết bị trong mạng LAN."}]'::jsonb),
  ('d4f81e8b-46ad-5d58-bf01-5fa5cd1a3463'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát HS lớp 12 năm 2025 – Sở GD&ĐT Bình Thuận

Thẻ HTML nào sau đây được dùng để tạo một danh sách không xác định thứ tự?', '[{"key":"A","text":"<ul>"},{"key":"B","text":"<ol>"},{"key":"C","text":"<block>"},{"key":"D","text":"<list>"}]'::jsonb),
  ('ddaca8ba-ac37-59f4-b889-616d83a783ce'::uuid, '12-F', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát HS lớp 12 năm 2025 – Sở GD&ĐT Bình Thuận

Đoạn mã HTML nào dưới đây cho kết quả hiển thị như hình sau?', '[{"key":"A","text":"<table border=\"1\" style=\"text-align: center;\"> <caption><b>THỜI GIAN THI</b></caption> <tr> <td><i>Môn Thi</i></td> <td><i>Thời Gian</i></td> </tr> <tr> <td>Tin học</td> <td>50 phút</td> </tr> </table>"},{"key":"B","text":"<table> <caption><b>THỜI GIAN THI</b></caption> <tr> <td><i>Môn Thi</i></td> <td><i>Thời Gian</i></td> </tr> <tr> <td>Tin học</td> <td>50 phút</td> </tr> </table>"},{"key":"C","text":"<table border=\"1\" style=\"text-align: center;\"> <tr> <td><i>Môn Thi</i></td> <td><i>Thời Gian</i></td> </tr> <tr> <td>Tin học</td> <td>50 phút</td> </tr> </table>"},{"key":"D","text":"<table border=\"1\"> <caption></b>THỜI GIAN THI<b></caption> <tr> <td><i>Môn Thi</i></td> <td><i>Thời Gian</i></td> </tr> <tr> <td>Tin học<td> <td>50 phút<td> </tr> </table>"}]'::jsonb),
  ('664eef70-5792-511f-8834-6935c9c4f1d1'::uuid, '12-F', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát HS lớp 12 năm 2025 – Sở GD&ĐT Bình Thuận

Cho định dạng CSS như sau:

```css
p {border-style: solid; font-weight: bold; text-align: right; background-color: lightpink;}
```

Phương án nào sau đây cho biết định dạng phần tử p khi hiển thị trên màn hình trình duyệt web?', '[{"key":"A","text":"Có viền nét đứt, chữ in đậm, nền xanh đậm và căn lề trái."},{"key":"B","text":"Không có viền, chữ in đậm, căn lề giữa và nền xanh nhạt."},{"key":"C","text":"Có chữ in đậm, nền màu hồng nhạt, viền nét liền và căn lề phải."},{"key":"D","text":"Có viền nét liền, chữ nghiêng, nền xám nhạt và căn lề phải."}]'::jsonb),
  ('f94feffc-180c-5d9f-b5e8-6cdf2443e385'::uuid, '12-A', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát HS lớp 12 năm 2025 – Sở GD&ĐT Bình Thuận

Điện thoại thông minh được tích hợp trợ lý ảo sẽ KHÔNG mang đến một số chức năng nào sau đây?', '[{"key":"A","text":"Đọc tin nhắn hoặc thực hiện cuộc gọi khi người dùng đưa ra yêu cầu."},{"key":"B","text":"Điều khiển bật tắt thiết bị bằng giọng nói khi người dùng đưa ra yêu cầu."},{"key":"C","text":"Tìm kiếm và truy xuất thông tin một cách nhanh chóng, hiệu quả."},{"key":"D","text":"Trả lời bất cứ vấn đề nào mà người dùng hỏi với độ chính xác tuyệt đối."}]'::jsonb),
  ('3f9d53d5-f83f-5a67-a242-d433cabfd643'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát HS lớp 12 năm 2025 – Sở GD&ĐT Bình Thuận

Thiết bị nào sau đây dùng để chuyển đổi từ tín hiệu số sang tín hiệu tương tự và ngược lại khi kết nối mạng LAN với Internet?', '[{"key":"A","text":"Router."},{"key":"B","text":"Switch."},{"key":"C","text":"Modem."},{"key":"D","text":"Hub."}]'::jsonb),
  ('15aa4dfe-727f-5ccb-9500-a6a50b1ba35b'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát HS lớp 12 năm 2025 – Sở GD&ĐT Bình Thuận

Một trường học muốn kết nối nhiều máy tính để chia sẻ dữ liệu học tập và máy in trong cùng một tầng của tòa nhà. Mô hình mạng nào sau đây là hợp lý và tiết kiệm chi phí nhất?', '[{"key":"A","text":"Kết nối máy tính qua mạng WAN."},{"key":"B","text":"Dùng mạng di động 4G cho từng máy."},{"key":"C","text":"Kết nối mỗi máy tính trực tiếp ra Internet."},{"key":"D","text":"Thiết lập mạng LAN sử dụng Switch."}]'::jsonb),
  ('7c1d5796-788f-59b2-bc17-f1cf9575e703'::uuid, '12-G', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát HS lớp 12 năm 2025 – Sở GD&ĐT Bình Thuận

Nguyên nhân nào sau đây là lý do khiến nhu cầu về chuyên gia bảo mật thông tin ngày càng tăng?', '[{"key":"A","text":"Do nhu cầu giải trí ngày càng đa dạng."},{"key":"B","text":"Do nguy cơ tấn công mạng ngày càng phức tạp."},{"key":"C","text":"Do sự phát triển của thể thao điện tử."},{"key":"D","text":"Do nhu cầu về game trực tuyến ngày càng tăng."}]'::jsonb),
  ('015188da-0fff-5d51-aa01-779951f8cd6d'::uuid, '10-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát HS lớp 12 năm 2025 – Sở GD&ĐT Bình Thuận

Phương án nào sau đây là ĐÚNG khi nói về đặc điểm của vòng lặp while?', '[{"key":"A","text":"Số lần lặp của các câu lệnh trong while luôn được xác định rõ."},{"key":"B","text":"Các câu lệnh trong vòng lặp while luôn được thực hiện ít nhất một lần."},{"key":"C","text":"Điều kiện được kiểm tra trước khi thực hiện các câu lệnh trong vòng lặp."},{"key":"D","text":"Không cần điều kiện để dừng vòng lặp khi thực hiện chương trình."}]'::jsonb),
  ('33b1bac2-efcf-5abb-a1e6-eda375be8420'::uuid, '12-F', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát HS lớp 12 năm 2025 – Sở GD&ĐT Bình Thuận

Cho đoạn mã HTML tạo bảng sau:

```html
<table>
    <tr> <td>STT</td> <td>Môn học</td> <td>Điểm</td> </tr>
    <tr> <td>1</td> <td>Toán học</td> <td>8.5</td> </tr>
</table>
```

Phát biểu nào sau đây là đúng về số hàng, số ô dữ liệu của bảng ?', '[{"key":"A","text":"2 hàng, mỗi hàng 2 ô dữ liệu."},{"key":"B","text":"3 hàng, mỗi hàng 3 ô dữ liệu."},{"key":"C","text":"3 hàng, mỗi hàng 2 ô dữ liệu."},{"key":"D","text":"2 hàng, mỗi hàng 3 ô dữ liệu."}]'::jsonb),
  ('2545b8dc-836a-5093-a25b-016ad79e922c'::uuid, '10-F', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát HS lớp 12 năm 2025 – Sở GD&ĐT Bình Thuận

Chọn một trong hai ngôn ngữ Python hoặc C++ để xem xét đoạn chương trình sau:

**Python:**
```python
a = [1, 12, 3, 24, 5]
i = 0
counts = 0
while i < len(a):
    if a[i] % 2 == 1: counts += 1
    i += 1
print(counts)
```

**C++:**
```cpp
int a[] = {1, 12, 3, 24, 5};
counts = 0, i = 0;
while (i < 5) {
    if (a[i] % 2 == 1) counts++;
    i++;
}
cout << counts;
```

Hãy chọn phương án đúng trong các phương án sau khi thực hiện đoạn chương trình trên:', '[{"key":"A","text":"1."},{"key":"B","text":"3."},{"key":"C","text":"4."},{"key":"D","text":"2."}]'::jsonb),
  ('aaf90d20-571e-51bc-8e5f-15e316e58438'::uuid, '12-D', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát HS lớp 12 năm 2025 – Sở GD&ĐT Bình Thuận

Biết bạn M sắp nghỉ học vì hoàn cảnh khó khăn, bạn P đã xin phép gia đình M để đăng hình ngôi nhà lên mạng kêu gọi giúp đỡ. Tuy nhiên, để gây sự chú ý và tạo sự thương cảm, P đã dùng phần mềm chỉnh sửa hình ngôi nhà của M tồi tàn hơn so với thực tế và đăng lên mạng. Bạn P vi phạm khía cạnh nào sau đây khi giao tiếp trên không gian mạng?', '[{"key":"A","text":"Đưa thông tin riêng tư mà chưa có sự cho phép."},{"key":"B","text":"Đưa thông tin sai sự thật."},{"key":"C","text":"Chưa thấu hiểu được những khó khăn của bạn M."},{"key":"D","text":"Chưa sẵn lòng giúp đỡ, hỗ trợ người khác."}]'::jsonb),
  ('fd254f6c-19d2-5abb-bcea-7b9a2ced0eec'::uuid, '12-F', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát HS lớp 12 năm 2025 – Sở GD&ĐT Bình Thuận

Khai báo CSS nào sau đây sẽ thiết lập siêu liên kết có chữ màu cam, cỡ chữ 20 pixel?', '[{"key":"A","text":"a{color - orange; font-size -20px;}"},{"key":"B","text":"a{color: orange font-size: 20px}"},{"key":"C","text":"a{color: orange; font-size: 20px;}"},{"key":"D","text":"a{color orange; font-size 20px;}"}]'::jsonb),
  ('3a355f8d-ab4e-5ea3-9158-f17a30d4cb62'::uuid, '10-F', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát HS lớp 12 năm 2025 – Sở GD&ĐT Bình Thuận

Chọn một trong hai ngôn ngữ Python hoặc C++ để xem xét đoạn chương trình sau:

**Python:**
```python
S = 0
for i in range(1,6):
    if i%2==1: S = S+i
print(S)
```

**C++:**
```cpp
int S = 0;
for (int i=1;i<=5;i++)
    if(i%2==1) S += i;
cout << S;
```

Phương án nào dưới đây nêu đúng giá trị của S sau khi thực hiện đoạn chương trình trên?', '[{"key":"A","text":"10."},{"key":"B","text":"21."},{"key":"C","text":"20."},{"key":"D","text":"9."}]'::jsonb),
  ('3f7c0376-e7fc-5f5a-80b3-944e00e6d96b'::uuid, '11-F-ICT', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'ict'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát HS lớp 12 năm 2025 – Sở GD&ĐT Bình Thuận

Một cửa hàng kinh doanh hải sản xây dựng cơ sở dữ liệu gồm với các bảng sau (các trường in nghiêng là khóa chính của các bảng):

• SANPHAM (MaSP, TenSP, LoaiSP, DonGia) lưu thông tin: mã sản phẩm, tên sản phẩm (Tôm, Cá, Mực...), loại sản phẩm (1, 2,…), đơn giá.

• KHACHHANG (MaKH, TenKH, SDT) lưu thông tin: mã khách hàng, tên khách hàng, số điện thoại.

• HOADON (MaHD, MaKH, NgayLap) lưu thông tin: mã hóa đơn, mã khách hàng, ngày lập.

• CTHOADON (MaHD, MaSP, SoLuong) lưu thông tin: mã hóa đơn, mã sản phẩm, số lượng. Sau khi tìm hiểu về cơ sở dữ liệu trên, một số bạn học sinh đã đưa ra các nhận xét sau đây:', '[{"key":"a","text":"Mỗi dòng trong bảng KHACHHANG là một bản ghi, chứa thông tin về một khách hàng cụ thể."},{"key":"b","text":"Trường MaKH trong bảng HOADON là khóa ngoại liên kết đến bảng KHACHHANG."},{"key":"c","text":"Liên kết bảng HOADON với CTHOADON qua MaKH để đảm bảo ràng buộc khóa chính."},{"key":"d","text":"Câu lệnh SQL sau sẽ liệt kê mã hóa đơn, mã sản phẩm và tên sản phẩm của các hóa đơn có sản phẩm được mua với số lượng lớn hơn 5kg:\n\n```sql\nSELECT CTHOADON.MaHD, CTHOADON.MaSP, SANPHAM.TenSP\nFROM CTHOADON INNER JOIN SANPHAM ON CTHOADON.MaHD = SANPHAM.MaSP\nWHERE CTHOADON.SoLuong > 5\n```"}]'::jsonb),
  ('38544a31-13d7-5439-8bed-82562b223b47'::uuid, '12-F-CS', 'true_false_group'::public.question_type, 'van_dung'::public.cognitive_level, 'cs'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát HS lớp 12 năm 2025 – Sở GD&ĐT Bình Thuận

Tiktok là nền tảng video, âm thanh và mạng xã hội với lượng người dùng lớn và nội dung đa dạng. Khi đăng ký, người dùng chọn sở thích, từ đó Tiktok đề xuất video phù hợp. Sau đó, hệ thống thu thập hành vi người dùng (xem, like, bỏ qua,v.v…) để cá nhân hóa nội dung đề xuất. Một số bạn học sinh có ý kiến như sau:', '[{"key":"a","text":"Tiktok có thể gợi ý video cho người dùng."},{"key":"b","text":"Tiktok không thể phân biệt sở thích người dùng."},{"key":"c","text":"Phân nhóm người dùng dựa trên hành vi là học máy có giám sát."},{"key":"d","text":"Mỗi nhóm người dùng sẽ được đề xuất video hoàn toàn giống nhau."}]'::jsonb),
  ('bd035ee2-ac71-5641-9ee7-24d5f60ac529'::uuid, '11-F-CS', 'true_false_group'::public.question_type, 'van_dung'::public.cognitive_level, 'cs'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát HS lớp 12 năm 2025 – Sở GD&ĐT Bình Thuận

Chọn một trong hai ngôn ngữ Python hoặc C++ để tìm hiểu hàm cho dưới đây:

**Python:**
```python
def sums(n):
    if n < 1: return 0
    if n % 3 == 0 or n % 5 == 0:
        return n + sums(n - 1)
    return sums(n-1)
```

**C++:**
```cpp
long long sums(int n){
    if (n < 1)  return 0;
    if (n % 3 == 0 || n % 5 == 0)
        return n + sums(n - 1);
    return sums(n - 1); }
```

Một số bạn học sinh nhận xét về hàm trên như sau:', '[{"key":"a","text":"Hàm trên sử dụng giải thuật đệ quy."},{"key":"b","text":"Hàm có độ phức tạp thuật toán là O(n)."},{"key":"c","text":"Hàm trên tính tổng các số trong phạm vi từ 1 đến n là bội của 3 và 5."},{"key":"d","text":"Với n = 50 thì kết quả thu được là 593."}]'::jsonb),
  ('a31c805f-9024-5fcb-9c98-4728ffaca308'::uuid, '12-F-ICT', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'ict'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát HS lớp 12 năm 2025 – Sở GD&ĐT Bình Thuận

Một nhóm học sinh được giáo viên giao nhiệm vụ tạo một website quảng bá du lịch cho tỉnh Bình Thuận. Nội dung cần giới thiệu gồm danh lam thắng cảnh, văn hóa truyền thống, ẩm thực, tin tức thời sự của tỉnh. Website có một hình ảnh logo, hình ảnh này xuất hiện trong tất cả trang web của website. Nhóm học sinh đưa ra các ý kiến như sau:', '[{"key":"a","text":"Có thể sử dụng phần mềm trực tuyến để tạo website."},{"key":"b","text":"Tất cả phần mềm hỗ trợ tạo website trực tuyến đều miễn phí."},{"key":"c","text":"Nội dung bài viết cần hiển thị chi tiết về danh lam thắng cảnh, ẩm thực và tin tức thời sự tại trang chủ của website."},{"key":"d","text":"Phải viết chương trình (code) hỗ trợ thì logo mới xuất hiện ở tất cả các trang web trong cùng một website."}]'::jsonb),
  ('f42c2c7e-a92b-5083-a7bb-c9dde25b329e'::uuid, '11-F-ICT', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'ict'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát HS lớp 12 năm 2025 – Sở GD&ĐT Bình Thuận

Một cửa hàng mua bán nội thất có cơ sở dữ liệu gồm các bảng sau (các trường in nghiêng là khóa chính của các bảng):

• MATHANG (MaMH, TenMH, GiaMua, GiaBan) lưu thông tin: mã mặt hàng, tên mặt hàng, giá mua, giá bán.

• KHACHHANG (MaKH, HoTen, SoDT, DiaChi) lưu thông tin: mã khách hàng, họ tên khách hàng, số điện thoại, địa chỉ của khách hàng.

• GIAODICH (MaGD, MaKH, MaMH, SoLuong, NgayGD) lưu thông tin: mã giao dịch, mã khách hàng, mã mặt hàng, số lượng bán ra từng mặt hàng, ngày giao dịch. Một số bạn học sinh đưa ra ý kiến về việc khai thác cơ sở dữ liệu trên như sau:', '[{"key":"a","text":"Khi nhập một mặt hàng mới (chưa có trong cơ sở dữ liệu) thì mặt hàng này được lưu vào bảng KhachHang."},{"key":"b","text":"Bảng GiaoDich và bảng MatHang liên kết với nhau qua trường MaGD."},{"key":"c","text":"Khi có một khách hàng mới lần đầu thực hiện giao dịch thành công thì cả ba bảng trong cơ sở dữ liệu cần được cập nhật."},{"key":"d","text":"Để trích xuất các trường: MaGD, MaKH, TenMH, SoLuong được mua bởi khách hàng có MaKH bằng 1 thì cần kết nối ít nhất hai bảng dữ liệu: MatHang, GiaoDich."}]'::jsonb),
  ('2bc13ca2-ec33-532f-8b24-5c9f6d6a8380'::uuid, '12-B', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Đồng Nai

Trong một văn phòng, trưởng phòng muốn chia sẻ một thư mục cho các thành viên trong văn phòng để lấy tài liệu thực hiện nhiệm vụ. Trưởng phòng cần làm một số công việc sau:

1. Thiết lập một mạng kết nối các máy tính trong văn phòng để đảm bảo các máy tính có thể giao tiếp với nhau.

2. Chia sẻ thư mục cần chia sẻ trên máy của trưởng phòng.

3. Cấp quyền truy cập thư mục chia sẻ cho mọi người ở máy trưởng phòng. Phương án nào sau đây chỉ ra đúng thứ tự thực hiện các công việc trên?', '[{"key":"A","text":"3-1-2"},{"key":"B","text":"1-3-2."},{"key":"C","text":"3-2-1."},{"key":"D","text":"1-2-3"}]'::jsonb),
  ('2cd0512d-7ff5-550b-9449-65c4921959c7'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Đồng Nai

Mỗi thiết bị khi tham gia Internet đều cần có một địa chỉ IP. Địa chỉ IPvť bao gồm 4 số, mỗi số từ 0 đến 255. Phương án nào sau đây chỉ ra đúng số lượng tối đa địa chỉ IPv4 khác nhau có thể có?', '[{"key":"A","text":"2³²."},{"key":"B","text":"10⁴."},{"key":"C","text":"255⁴."},{"key":"D","text":"256."}]'::jsonb),
  ('43589c16-2955-561f-95fb-752d9f2b2bb4'::uuid, '12-A', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Đồng Nai

Phương án nào sau đây chỉ ra đúng mục tiêu chính của AI?', '[{"key":"A","text":"Tối ưu hóa phần cứng máy tính"},{"key":"B","text":"Tăng tốc độ xử lý phần mềm."},{"key":"C","text":"Tạo ra các trang web một cách tự động."},{"key":"D","text":"Mô phỏng trí thông minh của con người."}]'::jsonb),
  ('ec747d82-6062-5da1-adff-419712bf6f5e'::uuid, '12-G', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Đồng Nai

Phát biểu nào sau đây không phải là nguyên nhân trực tiếp dẫn tới sự gia tăng nhu cầu nhân lực ngành Quản trị mạng?', '[{"key":"A","text":"Ngày càng nhiều doanh nghiệp chuyển đổi số và xây dựng hạ tầng mạng riêng."},{"key":"B","text":"Nhiều trường học mở thêm chuyên ngành quản trị mạng ở bậc đại học và cao đẳng."},{"key":"C","text":"Sự phát triển của các dịch vụ điện toán đám mây và kết nối thiết bị từ xa,"},{"key":"D","text":"Hệ thống mạng cần được quản lý, bảo trì và nâng cấp thường xuyên để ổn định"}]'::jsonb),
  ('b2430f13-aa2e-5808-824e-cce52a17efbe'::uuid, '12-F-CS', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'cs'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Đồng Nai

Trong lĩnh vực Trí tuệ nhân tạo (AI), "Machine Learning" được hiểu là phương án nào sau đây?', '[{"key":"A","text":"Quá trình máy tính tự động sửa lỗi chương trình."},{"key":"B","text":"Học máy – một nhánh của Al giúp máy tự học từ dữ liệu đầu vào."},{"key":"C","text":"Thiết bị phần cứng chuyên dụng hỗ trợ các thuật toán Al."},{"key":"D","text":"Việc học lập trình thông qua công cụ tự động hóa của máy."}]'::jsonb),
  ('64762d3c-a728-525f-9145-794b71a8a086'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Đồng Nai

Thiết bị nào sau đây có chức năng chính là để kết nối các mạng LAN với nhau?', '[{"key":"A","text":"Router."},{"key":"B","text":"Modem."},{"key":"C","text":"Hub."},{"key":"D","text":"Switch."}]'::jsonb),
  ('d40ae301-3e23-522c-b6ee-4b69ecf10bbe'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Đồng Nai

Giả sử bạn có đoạn mã sau trong HTML: <div class="khung"> Nội dung chính </div>. Cách viết CSS nào sau đây thay đổi nền của dòng “Nội dung chính” thành màu vàng?', '[{"key":"A","text":"#khung {background-color: yellow;}"},{"key":"B","text":".khung {background-color: yellow;}"},{"key":"C","text":"div-khung {background-color: yellow;}"},{"key":"D","text":"khung.div {background-color: yellow;}"}]'::jsonb),
  ('235f6575-29f4-5c15-8fce-dad1a5e4463c'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Đồng Nai

Thẻ HTML nào sau đây dùng để chèn hình ảnh vào trang web?', '[{"key":"A","text":"<img>"},{"key":"B","text":"<src>"},{"key":"C","text":"<image>"},{"key":"D","text":"<pic>"}]'::jsonb),
  ('239b46cd-db8d-5415-84f3-a836305412c9'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Đồng Nai

Thuộc tính CSS nào sau đây dùng để thay đổi kích thước chữ?', '[{"key":"A","text":"size-font"},{"key":"B","text":"letter-size"},{"key":"C","text":"text-size"},{"key":"D","text":"font-size"}]'::jsonb),
  ('cbf419c8-59a3-5544-b654-8b1bcfc96e26'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Đồng Nai

Phần từ nào sau đây tạo một ô nhập văn bản trong biểu mẫu viết bằng ngôn ngữ HTML', '[{"key":"A","text":"<textinput name=\"text\">"},{"key":"B","text":"<input type=\"textbox\" name=\"text\">"},{"key":"C","text":"<textbox name=\"text\">"},{"key":"D","text":"<input type=\"text\" name=\"text\">"}]'::jsonb),
  ('17c3e809-2988-5e66-82b8-7e79d418aabe'::uuid, '12-F', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Đồng Nai

Đoạn mã HTML nào sau đây làm cho dòng chữ "Chúc mừng" có màu xanh lục và in nghiêng?', '[{"key":"A","text":"<p style=\"color:green; font-style: italic;\">Chúc mừng</p>"},{"key":"B","text":"<p style=\"color:green; italic:true;\">Chúc mừng</p>"},{"key":"C","text":"<p style=\"color:green; font- Font-italic:true;\">Chúc-mừng</p>"},{"key":"D","text":"<p color=\"green\" font-style-\"italic\">Chúc ming</p>"}]'::jsonb),
  ('c559204a-b677-5ffe-8f43-010600f3cf08'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Đồng Nai

Trong các công việc sau, công việc nào At hiện chưa được sử dụng phổ biến hoặc không phù hợp trong lĩnh vực y tế?', '[{"key":"A","text":"Thực hiện vai trò trợ lý ảo hoặc chatbot chăm sóc sức khỏe"},{"key":"B","text":"Phân tích và chẩn đoán hình ảnh y khoa từ dữ liệu."},{"key":"C","text":"Kê đơn thuốc và trực tiếp bán thuốc cho bệnh nhân."},{"key":"D","text":"Hỗ trợ chẩn đoán bệnh và đưa ra quyết định điều trị."}]'::jsonb),
  ('e9095a52-aa4a-529c-a17b-cebc09435062'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Đồng Nai

Đoạn mã CSS nào sau đây chọn phần tử có id là header?', '[{"key":"A","text":"#header {color: blue;)"},{"key":"B","text":"*header {color: blue;}"},{"key":"C","text":".header {color: blue;}"},{"key":"D","text":"header {color: blue;}"}]'::jsonb),
  ('e4bdbbbf-1656-5535-9004-f53affaa5f3a'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Đồng Nai

Bạn cần tạo một phần nội dung gồm: Tiêu đề lớn "Tin tức mới", một liên kết dẫn đến trang chỉ tiết tin tức. Phương án nào sau đây là đoạn mã HTML tổ chức hợp lý nhất cho yêu cầu trên?', '[{"key":"A","text":"<h1>Tin tức mới</h1> <a>chitiet.html</a>"},{"key":"B","text":"<p>Tin tức mới</p> <a>chitiet.html</a>"},{"key":"C","text":"<h1>Tin tức mới</h1> <a href=\"chitiet.html\">Xem chi tiết</a>"},{"key":"D","text":"<div>Tin tức mới</div> <a href=\"chitiet.html\">Xem chi tiết</a>"}]'::jsonb),
  ('336ab1af-c1a6-5bff-bb59-f78b161856d1'::uuid, '10-F', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Đồng Nai

**Python:**
```python
S = 0
for i in range(2, 11):
         if i % 2 == 0:
           S += i
print(S)
```

**C++:**
```cpp
int S = 0;
for (int i = 2; i <= 10; i++) {
        if (1% 2 == 0)
S += i;}
cout << S;
```

Phương án nào sau đây chỉ ra đúng kết quả xuất ra màn hình của hai đoạn chương trình trên?', '[{"key":"A","text":"20"},{"key":"B","text":"30"},{"key":"C","text":"40"},{"key":"D","text":"50"}]'::jsonb),
  ('f97d72ef-9efa-5344-bc72-2c7987dbf356'::uuid, '12-D', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Đồng Nai

Bạn thấy một bài đăng xin trợ giúp khẩn cấp nhưng không rõ nguồn gốc trên mạng xã hội. Hành động nào sau đây là phù hợp nhất?', '[{"key":"A","text":"Lập tức quyên góp tiên ủng hộ."},{"key":"B","text":"Báo cáo bài đăng với mạng xã hội để xóa."},{"key":"C","text":"Kiểm tra độ tin cậy trước khi quyết định hành động."},{"key":"D","text":"Chia sẻ ngay để giúp đỡ nhanh chóng."}]'::jsonb),
  ('ecb2659d-6f4f-57bd-9148-2f1b9d1a49ad'::uuid, '12-G', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Đồng Nai

Nghề Sửa chữa và bảo trì máy tính luôn có nhu cầu tuyển dụng cao vì lý do nào sau đây?', '[{"key":"A","text":"Máy tính ngày cang được sử dụng rộng rãi trong đời sống và công việc."},{"key":"B","text":"Học nghề sửa chữa dễ dàng và không cần đầu tư nhiều thời gian."},{"key":"C","text":"Nhiều người dùng thích tự sửa máy nên cần hướng dẫn kỹ thuật."},{"key":"D","text":"Các trung tâm sửa chữa thường tuyển dụng theo mùa vụ ngắn hạn."}]'::jsonb),
  ('30234d18-c6a4-5fb5-a2e2-51fa4f7538e9'::uuid, '12-D', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Đồng Nai

Khi giao tiếp công việc qua email, việc sử dụng từ ngữ ngắn gọn nhưng thiếu lời chào hỏi có thể gây ra hệ quả nào sau đây?', '[{"key":"A","text":"Giúp tiết kiệm thời gian cho cả người gửi và người nhận."},{"key":"B","text":"Không có ảnh hưởng gì vì nội dung mới là quan trọng.."},{"key":"C","text":"Khiến người nhận cảm thấy người gửi thiếu tôn trọng mình."},{"key":"D","text":"Làm giảm kích thước email và người nhận dễ đọc hơn."}]'::jsonb),
  ('184691cb-cff2-5de8-8a1a-bff9d535bda4'::uuid, '12-G', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Đồng Nai

Để thành công với nghề Bảo mật hệ thống thông tin, kiến thức hoặc kỹ năng nào dưới đây là quan trọng nhất?', '[{"key":"A","text":"Hiểu biết về tấn công mạng, mã hóa dữ liệu, kiểm thử và bảo vệ hệ thống."},{"key":"B","text":"Kỹ năng phát triển website, lập trình frontend và tối ưu trải nghiệm người dùng."},{"key":"C","text":"Kiến thức về đồ họa máy tính, thiết kế hình ảnh và dựng video quảng bá."},{"key":"D","text":"Kỹ năng làm việc nhóm, thuyết trình và tổ chức sự kiện công nghệ thông tin."}]'::jsonb),
  ('0535b2e0-e181-54ff-834e-68a0d5818d8e'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Đồng Nai

Trong cấu trúc của một trang web viết bằng ngôn ngữ HTML, thẻ <body> chứa thông tin nào sau đây?', '[{"key":"A","text":"Chứa thông tin định nghĩa tiêu để trang."},{"key":"B","text":"Chứa nội dung chính được hiển thị lên trình duyệt."},{"key":"C","text":"Chứa liên kết tới file Javascript."},{"key":"D","text":"Chưa khai bảo kiểu tải Hệu và metadata..."}]'::jsonb),
  ('bc237bad-f613-5b50-9068-2c61510e3dfe'::uuid, '12-D', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Đồng Nai

Trong một buổi họp trực tuyến, khi bạn không đồng tính với ý kiến của người khác, bạn nên làm gì để thể hiện sự tôn trọng trong thảo luận', '[{"key":"A","text":"Lắng nghe đầy đủ rồi trình bày quan điểm một cách nhẹ nhàng."},{"key":"B","text":"Giữ im lặng và không phát biểu để tránh gây mâu thuẫn."},{"key":"C","text":"Tranh luận căng thẳng để bảo vệ ý kiến cá nhân đến cùng."},{"key":"D","text":"Ngắt lời ngay lập tức để phản bác ý kiến chưa hợp lý."}]'::jsonb),
  ('d1719e14-4367-5906-9f17-967995c9c732'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Đồng Nai

Mạng LAN là loạt mạng dùng để kết nối các máy tính và thiết bị trong phạm vi nào sau đây?', '[{"key":"A","text":"Thành phố."},{"key":"B","text":"Châu lục"},{"key":"C","text":"Quốc gia."},{"key":"D","text":"Văn phòng."}]'::jsonb),
  ('48f6ea0f-18d5-5d92-a071-9ae1fc67cb91'::uuid, '12-F', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Đồng Nai

Một phần tử HTML được khai báo như sau: <p id="chuthich" class="note">Ghi

```html
chủ</p>. Và kèm theo mã CSS sau:
    p { color: blue; }
    note { color: green; }
    #chuthich { color: red; }
```

Màu chữ thực tế của dòng chữ "Ghi chú" sẽ là màu nào sau đây?', '[{"key":"A","text":"Màu xanh dương (blue)."},{"key":"B","text":"Màu đen theo mặc định."},{"key":"C","text":"Màu đỏ (red)."},{"key":"D","text":"Màu xanh lá (green)."}]'::jsonb),
  ('ea258ca1-ae3c-5691-8029-e594ac58d545'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Đồng Nai

Trong các công việc sau, công việc nào Al hiện chưa được sử dụng phổ biến hoặc không phù hợp trong lĩnh vực ngân hàng?', '[{"key":"A","text":"Phát hiện các hành vi gian lận tài chính tự động bằng dữ liệu lớn."},{"key":"B","text":"Đảm bảo an ninh trật tự hàng ngày tại trụ sở ngân hàng."},{"key":"C","text":"Phân tích dữ liệu để dự báo xu hướng tài chính tương lai."},{"key":"D","text":"Hỗ trợ tư vấn tài chính cá nhân qua hệ thống thông minh."}]'::jsonb),
  ('71ad91ec-2c47-5bbf-b245-3f6b25e89c3b'::uuid, '12-B', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Đồng Nai

Một doanh nghiệp đang xây dụng mạng LAN nội bộ để phục vụ công việc. Một số nhân viên kỹ thuật đưa ra các ý kiến sau:', '[{"key":"a","text":"Sử dụng dây cáp xoắn đôi (UTP) để kết nối các máy tính trong cùng tầng."},{"key":"b","text":"Cài đặt phần mềm diệt virus lên bộ chuyển mạch (switch) để tăng tính bảo mật mạng LAN."},{"key":"c","text":"Gán địa chỉ IP tĩnh cho máy chủ để đảm bảo truy cập ổn định từ các thiết bị khác."},{"key":"d","text":"Cấu hình bộ định tuyến (router) chuyển tiếp cổng 80 đến máy chủ web nội bộ để truy cập từ xa."}]'::jsonb),
  ('5c875b5c-7657-5094-9a3d-11581fbbdfe9'::uuid, '11-F', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Đồng Nai

Một trường đại học sử dụng cơ sở dữ liệu quan hệ để quản lý thông tin sinh viên và kết quả học tập gồm 3 bảng sau:

• SINHVIEN (MaSV, HoTen, NgaySinh, Lop): lưu mã sinh viên, họ tên, ngày sinh, lớp.

• MONHOC (MaMH, TenMH, SoTinChi): lưu mã môn học, tên môn học, số tín chỉ.

• KETQUA (MaSV, MaMH, DiemThi): lưu mã sinh viên, mã môn học, điểm thi. Một số bạn sinh viên đưa ra các nhận xét sau:', '[{"key":"a","text":"Một sinh viên có thể đăng ký nhiều môn học."},{"key":"b","text":"Bộ (MaSV, MaMH) là khóa chính của bảng KETQUA."},{"key":"c","text":"Một môn học chỉ có thể được đăng ký bởi đúng 1 sinh viên."},{"key":"d","text":"Để biết điểm thi của sinh viên có họ tên \"Nguyễn Văn A\" cần sử dụng cả ba bảng SINHVIEN, MONHOC và KETQUA."}]'::jsonb),
  ('1f49d94c-7cbf-55f2-bf7f-3d1cecb4c3e8'::uuid, '12-F-CS', 'true_false_group'::public.question_type, 'van_dung'::public.cognitive_level, 'cs'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Đồng Nai

Một công ty đã phát triển phần mềm giúp chẩn đoán một số bệnh cơ bản. Họ đã thu thập dữ liệu liên quan đến các bệnh đó, sau đó sử dụng các thuật toán để máy tính phân tích, học và rút ra đặc điểm chung nhằm nhận diện bệnh. Một số chuyên gia có những nhận xét sau về phần mềm này:', '[{"key":"a","text":"Máy tính học được các căn bệnh thông qua việc phân tích dữ liệu đã có trước."},{"key":"b","text":"Máy tính chỉ cần học một lần là có thể chẩn đoán đúng mà không cần cập nhật dữ liệu."},{"key":"c","text":"Phần mềm có thể chẩn đoán chính xác các bệnh chưa có trong dữ liệu huấn luyện ban đầu."},{"key":"d","text":"Dù bệnh nhân mắc bệnh ngoài danh sách đã học, máy tính vẫn có thể tự chẩn đoán chính xác được."}]'::jsonb),
  ('c653a5b1-ad5a-5eab-8af7-6a3c7b500898'::uuid, '11-F-CS', 'true_false_group'::public.question_type, 'van_dung'::public.cognitive_level, 'cs'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Đồng Nai

Dùng ngôn ngữ Python/C++ để tìm hiểu hàm dưới đây:

**Python:**
```python
def fx(n):
     if n==1:
         return 1
     else:
         if n==2:
              return 2
         else:
              return fx(n-1)+fx(n-2)
```

**C++:**
```cpp
int fx(int n) {
   if n==1:
       return 1
   else
       if n==2
            return 2
       else
            return fx(n-1)+fx(n-2);}
```

Một số học sinh nhận xét về hàm trên như sau:', '[{"key":"a","text":"Hàm thể hiện một thuật toán đệ quy."},{"key":"b","text":"Khi sử dụng hàm rất tốn bộ nhớ."},{"key":"c","text":"Độ phức tập của thuật toán là O(nⁿ)."},{"key":"d","text":"Cho n=6, giá trị ta nhận được sau lời gọi hàm là 16."}]'::jsonb),
  ('9b04f563-c3d3-5cc8-9e71-8f922705611a'::uuid, '12-F-ICT', 'true_false_group'::public.question_type, 'van_dung'::public.cognitive_level, 'ict'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Đồng Nai

Một nhóm học sinh lớp 12 đang thực hiện dự án thiết kế website tuyên truyền phòng chống bạo lực học đường với các trang: Thông điệp, Hành động của nhà trường, và Góp ý từ học sinh. Nhóm học sinh đưa ra một số nhận xét về quy trình thiết kế website bằng phần mềm tạo trang web như sau:', '[{"key":"a","text":"Các trang của website nên được liên kết thông qua một thanh điều hướng chính (menu)."},{"key":"b","text":"Trang \"Hành động của nhà trường\" chỉ nên chứa văn bản, không nên có hình ảnh hoặc video đề tránh làm trang tải chậm."},{"key":"c","text":"Giao diện trang web nên nhất quán ở tất cả các trang để tạo phong cách chuyên nghiệp."},{"key":"d","text":"Khi xuất bản trang web lên mạng Internet, học sinh nhất thiết phải thêm vào các mã CSS."}]'::jsonb),
  ('3723d846-9a26-5d2f-95e3-b617977c99db'::uuid, '11-F-ICT', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'ict'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Đồng Nai

Cho cơ sở dữ liệu Quản lý bán điện thoại gồm ba bảng có cấu trúc sau:

• DIENTHOAI (MaDT, TenDT, HangSX, CauHinh): Lưu thông tin về mã điện thoại, tên điện thoại, hãng sản xuất, cấu hình.

• HOADON (MaHD, NgayBan): Lưu thông tin về mã hóa đơn và ngày bán.

• CTHD (MaHD, MaDT, SoLuong, DonGia): Lưu thông tin chi tiết hóa đơn, bao gồm mã hóa đơn, mã điện thoại, số lượng và đơn giá. Một số bạn học sinh có ý kiến về việc sử dụng các phần mềm khai thác cơ sở dữ liệu trên như sau:', '[{"key":"a","text":"Trường MaDT trong bảng DIENTHOAI phải là duy nhất để phân biệt từng chiếc điện thoại."},{"key":"b","text":"Trong bảng CTHD, trường MaDT không cần có trong bảng DIENTHOAI vẫn được chấp nhận"},{"key":"c","text":"Khi muốn hiển thị cấu hình của các điện thoại đã được bán, cần kết nối bảng DIENTHOAI với bảng CTHD qua trường MaDT."},{"key":"d","text":"Để hiển thị danh sách các điện thoại được bán trong hóa đơn có mã hóa đơn \"HD005\", sử dụng câu lệnh:\n\n```sql\nSELECT DIENTHOAI. TenDT, HOADON.MaHD, CTHD.SoLuong\nFROM DIENTHOAI, HOADON, CTHD\nWHERE MaHD=\"HD005\";\n```"}]'::jsonb),
  ('9bdadb9c-8c2c-5813-a397-fe0c0b05474e'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát HS lớp 12 năm 2025 – THPT Chuyên Nguyễn Quang Diệu (Đồng Tháp)

Ví dụ nào sau đây KHÔNG được coi là một ứng dụng của AI?', '[{"key":"A","text":"Hệ thống khuyến nghị trên YouTube."},{"key":"B","text":"Hệ thống chẩn đoán y tế dựa trên AI."},{"key":"C","text":"Máy tính cá nhân thông thường."},{"key":"D","text":"Máy tính điều khiển tự lái."}]'::jsonb),
  ('b89f92d2-72cc-551b-9307-4016b03b0e52'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát HS lớp 12 năm 2025 – THPT Chuyên Nguyễn Quang Diệu (Đồng Tháp)

AI hẹp và AI rộng được phân loại dựa trên điều gì?', '[{"key":"A","text":"Số lượng dữ liệu mà hệ thống AI có thể xử lí."},{"key":"B","text":"Khả năng của hệ thống AI trong việc tự học từ dữ liệu mới."},{"key":"C","text":"Khả năng thực hiện nhiều loại công việc trong nhiều ngữ cảnh khác nhau của hệ thống AI."},{"key":"D","text":"Sự phát triển của công nghệ phần cứng máy tính."}]'::jsonb),
  ('af0354af-9989-535a-81f6-93d608484d37'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát HS lớp 12 năm 2025 – THPT Chuyên Nguyễn Quang Diệu (Đồng Tháp)

Thiết bị nào sau đây có chức năng biến đổi tín hiệu thể hiện dữ liệu từ dạng số sang tín hiệu ở dạng tương tự và ngược lại để truyền đi qua mạng?', '[{"key":"A","text":"Laptop."},{"key":"B","text":"Modem."},{"key":"C","text":"Switch."},{"key":"D","text":"Access Point."}]'::jsonb),
  ('fc135430-5c93-532d-b749-db541b743431'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát HS lớp 12 năm 2025 – THPT Chuyên Nguyễn Quang Diệu (Đồng Tháp)

Thiết bị Access Point trong mạng WLAN có chức năng gì?', '[{"key":"A","text":"Kết nối không dây và định tuyến."},{"key":"B","text":"Truyền dữ liệu giữa các thiết bị trong mạng LAN."},{"key":"C","text":"Chuyển đổi tín hiệu số thành tín hiệu tương tự."},{"key":"D","text":"Kết nối các mạng LAN khác nhau."}]'::jsonb),
  ('f9981448-65eb-53b6-afbc-714676571403'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát HS lớp 12 năm 2025 – THPT Chuyên Nguyễn Quang Diệu (Đồng Tháp)

Quy trình kết nối máy tính với mạng qua cáp Ethernet được thực hiện như sau:

Bước 1: Chuẩn bị cáp mạng và cổng Ethermet trên máy tính. Bước 2:.... Bước 3: Đảm bảo cáp mạng được cắm chặt vào cả hai thiết bị và đèn LED trên cổng Ethernet của máy tính sáng lên. Bước 4: Trên máy tính, thực hiện kiểm tra kết nối. Phương án nào sau đây là phù hợp nhất để điền vào Bước 2?', '[{"key":"A","text":"Chọn một địa chỉ IP mới cho máy tính và cấu hình địa chỉ IP cho phù hợp."},{"key":"B","text":"Cài đặt một trình duyệt web mới."},{"key":"C","text":"Kết nối cáp mạng vào cổng Ethermet trên máy tính, đầu còn lại cắm vào cổng trên bộ định tuyến hoặc bộ chuyển mạch."},{"key":"D","text":"Trên máy tính, thực hiện tạo một tài khoản người dùng mới và thực hiện truy cập Internet."}]'::jsonb),
  ('25496f68-c718-5d56-8b12-03ad3bf6dde6'::uuid, '12-F', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát HS lớp 12 năm 2025 – THPT Chuyên Nguyễn Quang Diệu (Đồng Tháp)

Để tạo một bảng có 4 hàng, 3 cột ta cần sử dụng bao nhiêu thẻ?', '[{"key":"A","text":"4 thẻ tr và 12 thẻ td."},{"key":"B","text":"3 thẻ tr và 12 thẻ td."},{"key":"C","text":"4 thẻ tr, 3 thẻ th và 12 thẻ td."},{"key":"D","text":"3 thẻ tr, 4 thẻ th và 12 thẻ td."}]'::jsonb),
  ('d95e0271-07f5-59d8-b5e9-2eaadcb72d36'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát HS lớp 12 năm 2025 – THPT Chuyên Nguyễn Quang Diệu (Đồng Tháp)

Tệp “trangchu.html” có nội dung như sau:

```html
<html>
    <head> <title> </title> </head>
    <body> <p> Trang chủ </p> </body>
</html>
```

Nội dung nào sau đây được hiển thị trên thanh tiêu đề của cửa sổ trình duyệt web khi mở tệp bằng trình duyệt web Google Chrome?', '[{"key":"A","text":"Hiển thị khoảng trắng trên thanh tiêu đề."},{"key":"B","text":"Hiển thị “Trang chủ” trên thanh tiêu đề."},{"key":"C","text":"Hiển thị “trangchu.html” trên thanh tiêu đề."},{"key":"D","text":"Hiển thị “trangchu” trên thanh tiêu đề."}]'::jsonb),
  ('29938af9-e1cd-577a-a380-97d1d9dc9994'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát HS lớp 12 năm 2025 – THPT Chuyên Nguyễn Quang Diệu (Đồng Tháp)

Phát biểu nào sau đây là KHÔNG đúng với một thẻ liên kết HTML?', '[{"key":"A","text":"Một thẻ liên kết có thể liên kết với một hoặc nhiều trang web khác."},{"key":"B","text":"Một thẻ liên kết có thể liên kết tới một vị trí cụ thể trong cùng một trang web."},{"key":"C","text":"Một thẻ liên kết có thể liên kết tới một hình ảnh."},{"key":"D","text":"Một thẻ liên kết có thể liên kết tới một tệp văn bản."}]'::jsonb),
  ('8b73a7d6-b3d8-5316-8652-cc4e0bbcd0ed'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát HS lớp 12 năm 2025 – THPT Chuyên Nguyễn Quang Diệu (Đồng Tháp)

Phương án nào sau đây khai báo tạo đoạn văn trong HTML?', '[{"key":"A","text":"<paragraph> Đoạn văn bản </paragraph>"},{"key":"B","text":"<p> Đoạn văn bản </p>"},{"key":"C","text":"<para> Đoạn văn bản </para>"},{"key":"D","text":"<part> Đoạn văn bản </part>"}]'::jsonb),
  ('c1b1414f-5684-52b8-b4d0-c936b0877854'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát HS lớp 12 năm 2025 – THPT Chuyên Nguyễn Quang Diệu (Đồng Tháp)

Khai báo nào sau đây chèn video “monguockyniemxua.mp4” vào trang web là đúng cú pháp?', '[{"key":"A","text":"<video src = “monguockyniemxua.mp4” controls> </video>"},{"key":"B","text":"<video source = monguockyniemxua.mp4 control> </video>"},{"key":"C","text":"<video src = monguockyniemxua.mp4 control> </video>"},{"key":"D","text":"<video source = “monguockyniemxua.mp4” controls> </video>"}]'::jsonb),
  ('e279750b-6ffb-56fc-80ab-54ed6ae89f66'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát HS lớp 12 năm 2025 – THPT Chuyên Nguyễn Quang Diệu (Đồng Tháp)

Khai báo nào sau đây được dùng để thiết lập khoảng cách giữa vùng nội dung và vùng đường viền của phần tử h1 là 25 pixel?', '[{"key":"A","text":"h1 {border:25px;}"},{"key":"B","text":"h1 {margin: 25px;}"},{"key":"C","text":"h1 {height: 25px;}"},{"key":"D","text":"h1 {padding: 25px;}"}]'::jsonb),
  ('a17e9cfc-9750-5873-a441-7675c57d82f0'::uuid, '10-F', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát HS lớp 12 năm 2025 – THPT Chuyên Nguyễn Quang Diệu (Đồng Tháp)

Cho đoạn chương trình viết bằng ngôn ngữ Python sau:

```python
S = 1
for i in range (1,6):
    S = S * i
print(S)
```

Phương án nào dưới đây nêu đúng giá trị của S sau khi thực hiện đoạn chương trình trên?', '[{"key":"A","text":"120"},{"key":"B","text":"6"},{"key":"C","text":"24"},{"key":"D","text":"3"}]'::jsonb),
  ('dce0acc6-22ff-5908-bc5b-b67231b95865'::uuid, '12-D', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát HS lớp 12 năm 2025 – THPT Chuyên Nguyễn Quang Diệu (Đồng Tháp)

Khi ứng xử trong không gian mạng, người tham gia KHÔNG nên thực hiện hành vi nào sau đây?', '[{"key":"A","text":"Tôn trọng pháp luật, tôn trọng người đối diện."},{"key":"B","text":"Thoải mái chia sẻ và sử dụng các ngôn từ lai căng, thô tục phù hợp xu hướng giới trẻ."},{"key":"C","text":"Chia sẻ, lan tỏa những hình ảnh tốt đẹp về các hoạt động tình nguyện vì cộng đồng."},{"key":"D","text":"Kêu gọi mọi người chỉ đăng, phát tán các thông tin rõ nguồn gốc, thông tin đã được kiểm chứng, không vi phạm pháp luật."}]'::jsonb),
  ('8d5c6717-a687-5de2-b2e1-bd5ca6176199'::uuid, '12-D', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát HS lớp 12 năm 2025 – THPT Chuyên Nguyễn Quang Diệu (Đồng Tháp)

Làm thế nào để thể hiện tính nhân văn khi tham gia giao tiếp trong không gian mạng?', '[{"key":"A","text":"Sử dụng ngôn từ xúc phạm."},{"key":"B","text":"Chia sẻ thông tin sai lệch."},{"key":"C","text":"Thể hiện sự đồng cảm và tôn trọng."},{"key":"D","text":"Lan truyền tin đồn thất thiệt."}]'::jsonb),
  ('ed56e905-fa39-5a48-b3cd-da5349fb58df'::uuid, '12-G', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát HS lớp 12 năm 2025 – THPT Chuyên Nguyễn Quang Diệu (Đồng Tháp)

Công việc nào dưới đây thuộc nhóm nghề sửa chữa và bảo trì máy tính?', '[{"key":"A","text":"Thiết kế và xây dựng hệ điều hành."},{"key":"B","text":"Cài đặt hoặc gỡ bỏ hệ điều hành."},{"key":"C","text":"Phát triển phần mềm di động."},{"key":"D","text":"Xây dựng các ứng dụng mạng."}]'::jsonb),
  ('35ea094f-205e-52e2-a36b-f5f3c59abf64'::uuid, '12-B', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát HS lớp 12 năm 2025 – THPT Chuyên Nguyễn Quang Diệu (Đồng Tháp)

Trong một lần đi công tác, một nhân viên B cần gửi gấp tài liệu trên máy tính về cơ quan nhưng lại đang ở nơi hẻo lánh không có cáp mạng và wifi. Tuy nhiên nhân viên có mang theo laptop và điện thoại thông minh có sử dụng 4G. Xem xét các phương án sau để giúp nhân viên gửi được tệp tài liệu trên laptop qua email về cơ quan.', '[{"key":"a","text":"Dùng điện thoại làm điểm phát sóng di động."},{"key":"b","text":"Dùng Bluetooth để gửi tài liệu trực tiếp từ laptop về cơ quan."},{"key":"c","text":"Sử dụng tin nhắn SMS để gửi tệp."},{"key":"d","text":"Chuyển tệp từ laptop sang điện thoại bằng cáp USB hoặc bằng Bluetooth và gửi qua email trên điện thoại."}]'::jsonb),
  ('da43584b-89f8-567a-ade8-426ed8337926'::uuid, '11-F', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát HS lớp 12 năm 2025 – THPT Chuyên Nguyễn Quang Diệu (Đồng Tháp)

Để hỗ trợ việc quản lí công việc của nhân viên tại một công ty, một cơ sở dữ liệu quan hệ được xây dựng với 3 bảng có cấu trúc như sau:

NHANVIEN (idNhanvien, Hoten, Chucvu, Phongban): lưu thông tin nhân viên, gồm mã nhân viên, họ tên, chức vụ và phòng ban. DUAN (idDuan, Tenduan, thoigianbatdau, thoigianketthuc): lưu thông tin về dự án gồm: mã dự án, tên dự án, thời gian bắt đầu và thời gian kết thúc. THAMGIA (idNhanvien, idDuan, ngaythamgia, chucvu): lưu thông tin nhân viên tham gia vào các dự án, gồm: mã nhân viên, mã dự án, ngày tham gia dự án và chức vụ của nhân viên trong dự án đó. Một số bạn học sinh đưa ra các ý kiến về việc khai thác CSDL trên như sau:', '[{"key":"a","text":"Sử dụng câu lệnh SQL: SELECT *FROM THAMGIA WHERE idNhanvien = 10 để lọc ra các dự án mà nhân viên có mã nhân viên bằng 10 đã tham gia."},{"key":"b","text":"Để thêm thông tin về việc một nhân viên tham gia vào dự án mới, nếu dữ liệu về dự án đã có trong bảng DUAN và dữ liệu về nhân viên đó chưa có trong bảng NHANVIEN, thì thứ tự nhập như sau: - Bước 1: Nhập dữ liệu vào bảng THAMGIA về việc nhân viên đó tham gia dự án. - Bước 2: Nhập thông tin về nhân viên đó vào bảng NHANVIEN."},{"key":"c","text":"Cần phải thêm một trường vào bảng NHANVIEN để lưu số dự án mà mỗi nhân viên đã tham gia."},{"key":"d","text":"Để trích xuất danh sách các nhân viên đã tham gia vào các dự án, câu lệnh cần dùng SQL là:\n\n```sql\nSELECT  NHANVIEN.idNhanvien, NHANVIEN.Hoten, NHANVIEN.Chucvu, DUAN.Tenduan\nFROM THAMGIA\nINNER JOIN DUAN ON THAMGIA.idDuan = DUAN.idDuan\nINNER JOIN NHANVIEN ON THAMGIA.idNhanvien = NHANVIEN.idNhanvien\n```"}]'::jsonb),
  ('66f70751-3214-5413-92dc-510a2653b6aa'::uuid, '12-F-CS', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'cs'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát HS lớp 12 năm 2025 – THPT Chuyên Nguyễn Quang Diệu (Đồng Tháp)

Một công ty bảo hiểm muốn phân loại khách hàng thành các nhóm: an toàn, trung bình và nguy cơ cao theo lịch sử bồi thường để điều chỉnh phí bảo hiểm phù hợp. Có hai bạn học sinh đề xuất phương pháp như sau: Học sinh A:

Mời các chuyên gia bảo hiểm gán nhãn "an toàn", "trung bình" và "nguy cơ cao" cho từng khách hàng trong một tập khách hàng được chọn. Máy tính học cách phân loại từ tập dữ liệu đã gán nhãn này để phân loại cho các khách hàng khác. Học sinh B: Máy tính tự động phân cụm toàn bộ tập dữ liệu khách hàng thành 3 cụm. Sau đó các chuyên gia được mời để gán nhãn cho các cụm này là "an toàn", "trung bình" và "nguy cơ cao". Một số bạn học sinh có ý kiến như sau:', '[{"key":"a","text":"Phương pháp của bạn học sinh A là theo mô hình học máy có giám sát."},{"key":"b","text":"Phương pháp của bạn học sinh B là theo mô hình học máy không giám sát."},{"key":"c","text":"Phương pháp phân loại khách hàng của học sinh B tốt hơn của học sinh A."},{"key":"d","text":"Phương pháp phân tích hành vi tiêu dùng có thể giúp công ty giải quyết bài toán phân loại khách hàng thành các nhóm đã nêu."}]'::jsonb),
  ('855f6260-e913-51bb-925e-ac1bb2b9737a'::uuid, '10-F', 'true_false_group'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát HS lớp 12 năm 2025 – THPT Chuyên Nguyễn Quang Diệu (Đồng Tháp)

Giáo viên yêu cầu học sinh viết chương trình in ra màn hình số lớn nhất chia hết cho 3 nhưng không chia hết cho 9 trong khoảng từ a đến b. Học sinh đã viết chương trình theo yêu cầu như sau:

**Python:**
```python
a = int(input())
b = int(input())
for i in range (b, a – 1, -1):
      if (i % 3 == 0) and (i % 9 != 0):
           print(i)
           break
```

Các ý kiến nhận xét về yêu cầu và chương trình như sau:', '[{"key":"a","text":"Biến b có kiểu nguyên."},{"key":"b","text":"% là phép chia lấy phần nguyên."},{"key":"c","text":"Bài toán trên là một bài toán tìm kiếm."},{"key":"d","text":"Chương trình thực hiện duyệt tuần tự từ số a đến số b để tìm kiếm theo yêu cầu."}]'::jsonb),
  ('ab51de69-8c59-541e-9041-6b189ef7ab94'::uuid, '12-F-ICT', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'ict'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát HS lớp 12 năm 2025 – THPT Chuyên Nguyễn Quang Diệu (Đồng Tháp)

Một công ti du lịch nội địa muốn xây dựng một trang web để quảng cáo các sản phẩm du lịch của họ cũng như quảng bá văn hóa vùng miền Việt Nam. Khi người xem có thông tin chi tiết về các sản phẩm, danh lam thắng cảnh và văn hóa trên các vùng miền của Việt Nam thì sẽ quan tâm đến sản phẩm du lịch của họ.', '[{"key":"a","text":"Công ti cần xác định rõ đối tượng, mục tiêu của trang web trước khi bắt đầu thiết kế."},{"key":"b","text":"Nội dung trên các trang web không cần phải cấu trúc rõ ràng và hợp lí."},{"key":"c","text":"Việc nhúng các video về văn hóa, danh lam thắng cảnh,... có thể giúp tăng sự quan tâm người dùng."},{"key":"d","text":"Các liên kết đến mạng xã hội, trang địa phương không cần thêm vào trang web."}]'::jsonb),
  ('9e02f251-b691-5592-8b1d-84f8c954a9df'::uuid, '11-F', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát HS lớp 12 năm 2025 – THPT Chuyên Nguyễn Quang Diệu (Đồng Tháp)

Cho cơ sở dữ liệu của một thư viện trường học với 3 bảng có cấu trúc như sau:

- NGUOIDOC (MATHE, HOVATEN, LOP) lưu thông tin: mã thẻ, họ và tên, lớp

- SACH (MASACH, TENSACH, SOTRANG, TACGIA) lưu thông tin: mã sách, tên sách, số trang, tác giả

- MUONTRA (MATHE, MASACH, NGAYMUON, NGAYTRA) lưu thông tin: mã thẻ, mã sách, ngày mượn, ngày trả', '[{"key":"a","text":"TENSACH là một bản ghi tương ứng với một hàng của bảng SACH."},{"key":"b","text":"Trường MATHE là khóa chính của bảng NGUOIDOC."},{"key":"c","text":"Cơ sở dữ liệu trên là một cơ sở dữ dữ liệu tập trung vì thư viện này chỉ trong một trường học."},{"key":"d","text":"Câu lệnh SQL sau đây liệt kê họ và tên, lớp của những người đọc sách có mã 001:\n\n```sql\nSELECT [NGUOIDOC].[HOVATEN], [NGUOIDOC].[LOP]\nFROM [NGUOIDOC] INNER JOIN [MUONTRA] ON [NGUOIDOC].[MATHE]= [MUONTRA]. [MATHE]\nWHERE [MASACH] = “001”\n```"}]'::jsonb),
  ('6604326e-ab23-5a15-a9d3-c697ba8c7b62'::uuid, '10-F', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát chất lượng lớp 12 (2024–2025) – Sở GD&ĐT Hà Nội

Phương án nào sau đây là kết quả của phép toán 17 % 2?', '[{"key":"A","text":"1"},{"key":"B","text":"8"},{"key":"C","text":"15"},{"key":"D","text":"8.5"}]'::jsonb)
) AS v(id, topic_code, question_type, cognitive_level, track, content_md, options)
JOIN public.topics t ON t.code = v.topic_code
ON CONFLICT (id) DO NOTHING;

INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
SELECT v.question_id, v.correct_answer, v.explanation_md
FROM (VALUES
  ('f4a2b212-c31d-511e-8bd6-803675136f2c'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: <h2 id="tieude">Giới thiệu lớp 12A</h2>'),
  ('46ff1ac5-c315-5b76-8912-4eb84602a61c'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Có khả năng thể hiện cảm xúc giống hệt như con người.'),
  ('bda09ac5-b10c-5c5d-a163-0480b231c8a9'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Trí tuệ nhân tạo và học máy.'),
  ('17cebc31-d6e5-5556-8d60-87fedc73505c'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Kiểm soát và duy trì hoạt động của máy tính.'),
  ('54aa1dc1-3361-5cb9-a473-7af8174f61db'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Mở rộng kết nối xã hội.'),
  ('e9fa54f5-e158-5a01-bb85-3a74ee6b9e84'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Trả lời bình luận một cách lịch sự, rõ ràng.'),
  ('2b5029e8-b7e0-59f4-86c0-73ac264fc2e0'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: <img src="image.jpg" alt="ảnh sông Cà Ty">'),
  ('3104dd31-b6da-5cf2-9aa2-85b748ceffba'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: <title>'),
  ('f494956a-75bc-513d-83a3-7a269b79260c'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Tạo nút chọn có nhãn “Nam” và nút chọn có nhãn “Nữ” trên biểu mẫu và chỉ cho phép người dùng chọn được một mục chọn.'),
  ('f5ccb7fe-d1df-5718-8551-b16fd3220256'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: IP là địa chỉ của các thiết bị trong mạng Internet, MAC là địa chỉ của các thiết bị trong mạng LAN.'),
  ('d4f81e8b-46ad-5d58-bf01-5fa5cd1a3463'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: <ul>'),
  ('ddaca8ba-ac37-59f4-b889-616d83a783ce'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: <table border="1" style="text-align: center;"> <caption><b>THỜI GIAN THI</b></caption> <tr> <td><i>Môn Thi</i></td> <td><i>Thời Gian</i></td> </tr> <tr> <td>Tin học</td> <td>50 phút</td> </tr> </table>'),
  ('664eef70-5792-511f-8834-6935c9c4f1d1'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Có chữ in đậm, nền màu hồng nhạt, viền nét liền và căn lề phải.'),
  ('f94feffc-180c-5d9f-b5e8-6cdf2443e385'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Trả lời bất cứ vấn đề nào mà người dùng hỏi với độ chính xác tuyệt đối.'),
  ('3f9d53d5-f83f-5a67-a242-d433cabfd643'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Modem.'),
  ('15aa4dfe-727f-5ccb-9500-a6a50b1ba35b'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Thiết lập mạng LAN sử dụng Switch.'),
  ('7c1d5796-788f-59b2-bc17-f1cf9575e703'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Do nguy cơ tấn công mạng ngày càng phức tạp.'),
  ('015188da-0fff-5d51-aa01-779951f8cd6d'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Điều kiện được kiểm tra trước khi thực hiện các câu lệnh trong vòng lặp.'),
  ('33b1bac2-efcf-5abb-a1e6-eda375be8420'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: 2 hàng, mỗi hàng 3 ô dữ liệu.'),
  ('2545b8dc-836a-5093-a25b-016ad79e922c'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: 3.'),
  ('aaf90d20-571e-51bc-8e5f-15e316e58438'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Đưa thông tin sai sự thật.'),
  ('fd254f6c-19d2-5abb-bcea-7b9a2ced0eec'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: a{color: orange; font-size: 20px;}'),
  ('3a355f8d-ab4e-5ea3-9158-f17a30d4cb62'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: 9.'),
  ('3f7c0376-e7fc-5f5a-80b3-944e00e6d96b'::uuid, '{"a":true,"b":true,"c":false,"d":false}'::jsonb, 'a) Đúng. b) Đúng. c) Sai. d) Sai.'),
  ('38544a31-13d7-5439-8bed-82562b223b47'::uuid, '{"a":true,"b":false,"c":false,"d":false}'::jsonb, 'a) Đúng. b) Sai. c) Sai. d) Sai.'),
  ('bd035ee2-ac71-5641-9ee7-24d5f60ac529'::uuid, '{"a":true,"b":true,"c":false,"d":true}'::jsonb, 'a) Đúng. b) Đúng. c) Sai. d) Đúng.'),
  ('a31c805f-9024-5fcb-9c98-4728ffaca308'::uuid, '{"a":true,"b":false,"c":false,"d":false}'::jsonb, 'a) Đúng. b) Sai. c) Sai. d) Sai.'),
  ('f42c2c7e-a92b-5083-a7bb-c9dde25b329e'::uuid, '{"a":false,"b":false,"c":true,"d":true}'::jsonb, 'a) Sai. b) Sai. c) Đúng. d) Đúng.'),
  ('2bc13ca2-ec33-532f-8b24-5c9f6d6a8380'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: 1-2-3'),
  ('2cd0512d-7ff5-550b-9449-65c4921959c7'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: 2³².'),
  ('43589c16-2955-561f-95fb-752d9f2b2bb4'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Mô phỏng trí thông minh của con người.'),
  ('ec747d82-6062-5da1-adff-419712bf6f5e'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Nhiều trường học mở thêm chuyên ngành quản trị mạng ở bậc đại học và cao đẳng.'),
  ('b2430f13-aa2e-5808-824e-cce52a17efbe'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Học máy – một nhánh của Al giúp máy tự học từ dữ liệu đầu vào.'),
  ('64762d3c-a728-525f-9145-794b71a8a086'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Router.'),
  ('d40ae301-3e23-522c-b6ee-4b69ecf10bbe'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: .khung {background-color: yellow;}'),
  ('235f6575-29f4-5c15-8fce-dad1a5e4463c'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: <img>'),
  ('239b46cd-db8d-5415-84f3-a836305412c9'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: font-size'),
  ('cbf419c8-59a3-5544-b654-8b1bcfc96e26'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: <input type="text" name="text">'),
  ('17c3e809-2988-5e66-82b8-7e79d418aabe'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: <p style="color:green; font-style: italic;">Chúc mừng</p>'),
  ('c559204a-b677-5ffe-8f43-010600f3cf08'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Kê đơn thuốc và trực tiếp bán thuốc cho bệnh nhân.'),
  ('e9095a52-aa4a-529c-a17b-cebc09435062'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: #header {color: blue;)'),
  ('e4bdbbbf-1656-5535-9004-f53affaa5f3a'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: <h1>Tin tức mới</h1> <a href="chitiet.html">Xem chi tiết</a>'),
  ('336ab1af-c1a6-5bff-bb59-f78b161856d1'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: 30'),
  ('f97d72ef-9efa-5344-bc72-2c7987dbf356'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Kiểm tra độ tin cậy trước khi quyết định hành động.'),
  ('ecb2659d-6f4f-57bd-9148-2f1b9d1a49ad'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Máy tính ngày cang được sử dụng rộng rãi trong đời sống và công việc.'),
  ('30234d18-c6a4-5fb5-a2e2-51fa4f7538e9'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Khiến người nhận cảm thấy người gửi thiếu tôn trọng mình.'),
  ('184691cb-cff2-5de8-8a1a-bff9d535bda4'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Hiểu biết về tấn công mạng, mã hóa dữ liệu, kiểm thử và bảo vệ hệ thống.'),
  ('0535b2e0-e181-54ff-834e-68a0d5818d8e'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Chứa nội dung chính được hiển thị lên trình duyệt.'),
  ('bc237bad-f613-5b50-9068-2c61510e3dfe'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Lắng nghe đầy đủ rồi trình bày quan điểm một cách nhẹ nhàng.'),
  ('d1719e14-4367-5906-9f17-967995c9c732'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Văn phòng.'),
  ('48f6ea0f-18d5-5d92-a071-9ae1fc67cb91'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Màu đỏ (red).'),
  ('ea258ca1-ae3c-5691-8029-e594ac58d545'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Đảm bảo an ninh trật tự hàng ngày tại trụ sở ngân hàng.'),
  ('71ad91ec-2c47-5bbf-b245-3f6b25e89c3b'::uuid, '{"a":true,"b":false,"c":true,"d":true}'::jsonb, 'a) Đúng. b) Sai. c) Đúng. d) Đúng.'),
  ('5c875b5c-7657-5094-9a3d-11581fbbdfe9'::uuid, '{"a":true,"b":true,"c":false,"d":true}'::jsonb, 'a) Đúng. b) Đúng. c) Sai. d) Đúng.'),
  ('1f49d94c-7cbf-55f2-bf7f-3d1cecb4c3e8'::uuid, '{"a":true,"b":false,"c":false,"d":false}'::jsonb, 'a) Đúng. b) Sai. c) Sai. d) Sai.'),
  ('c653a5b1-ad5a-5eab-8af7-6a3c7b500898'::uuid, '{"a":true,"b":true,"c":false,"d":false}'::jsonb, 'a) Đúng. b) Đúng. c) Sai. d) Sai.'),
  ('9b04f563-c3d3-5cc8-9e71-8f922705611a'::uuid, '{"a":true,"b":false,"c":true,"d":false}'::jsonb, 'a) Đúng. b) Sai. c) Đúng. d) Sai.'),
  ('3723d846-9a26-5d2f-95e3-b617977c99db'::uuid, '{"a":true,"b":false,"c":true,"d":false}'::jsonb, 'a) Đúng. b) Sai. c) Đúng. d) Sai.'),
  ('9bdadb9c-8c2c-5813-a397-fe0c0b05474e'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Máy tính cá nhân thông thường.'),
  ('b89f92d2-72cc-551b-9307-4016b03b0e52'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Khả năng thực hiện nhiều loại công việc trong nhiều ngữ cảnh khác nhau của hệ thống AI.'),
  ('af0354af-9989-535a-81f6-93d608484d37'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Modem.'),
  ('fc135430-5c93-532d-b749-db541b743431'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Kết nối không dây và định tuyến.'),
  ('f9981448-65eb-53b6-afbc-714676571403'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Kết nối cáp mạng vào cổng Ethermet trên máy tính, đầu còn lại cắm vào cổng trên bộ định tuyến hoặc bộ chuyển mạch.'),
  ('25496f68-c718-5d56-8b12-03ad3bf6dde6'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: 4 thẻ tr và 12 thẻ td.'),
  ('d95e0271-07f5-59d8-b5e9-2eaadcb72d36'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Hiển thị “trangchu.html” trên thanh tiêu đề.'),
  ('29938af9-e1cd-577a-a380-97d1d9dc9994'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Một thẻ liên kết có thể liên kết với một hoặc nhiều trang web khác.'),
  ('8b73a7d6-b3d8-5316-8652-cc4e0bbcd0ed'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: <p> Đoạn văn bản </p>'),
  ('c1b1414f-5684-52b8-b4d0-c936b0877854'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: <video src = “monguockyniemxua.mp4” controls> </video>'),
  ('e279750b-6ffb-56fc-80ab-54ed6ae89f66'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: h1 {padding: 25px;}'),
  ('a17e9cfc-9750-5873-a441-7675c57d82f0'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: 120'),
  ('dce0acc6-22ff-5908-bc5b-b67231b95865'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Thoải mái chia sẻ và sử dụng các ngôn từ lai căng, thô tục phù hợp xu hướng giới trẻ.'),
  ('8d5c6717-a687-5de2-b2e1-bd5ca6176199'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Thể hiện sự đồng cảm và tôn trọng.'),
  ('ed56e905-fa39-5a48-b3cd-da5349fb58df'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Cài đặt hoặc gỡ bỏ hệ điều hành.'),
  ('35ea094f-205e-52e2-a36b-f5f3c59abf64'::uuid, '{"a":true,"b":false,"c":false,"d":true}'::jsonb, 'a) Đúng. b) Sai. c) Sai. d) Đúng.'),
  ('da43584b-89f8-567a-ade8-426ed8337926'::uuid, '{"a":true,"b":false,"c":false,"d":true}'::jsonb, 'a) Đúng. b) Sai. c) Sai. d) Đúng.'),
  ('66f70751-3214-5413-92dc-510a2653b6aa'::uuid, '{"a":true,"b":true,"c":false,"d":false}'::jsonb, 'a) Đúng. b) Đúng. c) Sai. d) Sai.'),
  ('855f6260-e913-51bb-925e-ac1bb2b9737a'::uuid, '{"a":true,"b":false,"c":true,"d":false}'::jsonb, 'a) Đúng. b) Sai. c) Đúng. d) Sai.'),
  ('ab51de69-8c59-541e-9041-6b189ef7ab94'::uuid, '{"a":true,"b":false,"c":true,"d":false}'::jsonb, 'a) Đúng. b) Sai. c) Đúng. d) Sai.'),
  ('9e02f251-b691-5592-8b1d-84f8c954a9df'::uuid, '{"a":false,"b":true,"c":true,"d":true}'::jsonb, 'a) Sai. b) Đúng. c) Đúng. d) Đúng.'),
  ('6604326e-ab23-5a15-a9d3-c697ba8c7b62'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: 1')
) AS v(question_id, correct_answer, explanation_md)
JOIN public.questions q ON q.id = v.question_id
ON CONFLICT (question_id) DO NOTHING;

-- Batch 2 (80 câu)
INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
SELECT v.id, t.id, NULL, v.question_type, v.cognitive_level, v.track, v.content_md, v.options, false, true, false
FROM (VALUES
  ('150094ec-4df3-5110-ab7c-1c2b4b63afbd'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát chất lượng lớp 12 (2024–2025) – Sở GD&ĐT Hà Nội

Trong một lớp học cần cung cấp dịch vụ Internet không dây (WLAN) cho học sinh và giáo viên sử dụng. Để đảm bảo mạng hoạt động được, thiết bị mạng nào sau đây là cần thiết nhất?', '[{"key":"A","text":"Máy tính, cáp truyền thông và webcam."},{"key":"B","text":"Bộ chia tín hiệu (Hub), máy chủ và cáp truyền thông."},{"key":"C","text":"Bộ lặp tín hiệu (Repeater), máy in và bộ lưu điện (UPS)."},{"key":"D","text":"Bộ định tuyến (Router), điểm truy cập không dây (Access Point) và cáp truyền thông."}]'::jsonb),
  ('b60d805e-5666-5b88-a512-ab9d3320c733'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát chất lượng lớp 12 (2024–2025) – Sở GD&ĐT Hà Nội

Đoạn mã HTML nào dưới đây cho kết quả hiển thị như hình ảnh?', '[{"key":"A","text":"<form action=\"login\"> <label for=\"password\">Mật khẩu:</label> <input type=\"text\"> </form>"},{"key":"B","text":"<form action=\"login\"> <label for=\"password\" Mật khẩu:> <input type=\"pasword\"> </form>"},{"key":"C","text":"<form action=\"login\"> <label for=\"password\"> Mật khẩu:</label> <input type=\"password\"> </form>"},{"key":"D","text":"<form> <label for=\"password\" Mật khẩu:> <input type=\"text\"> </form>"}]'::jsonb),
  ('6632ce95-2b99-5b06-96f3-97d9a295c8bb'::uuid, '12-F', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát chất lượng lớp 12 (2024–2025) – Sở GD&ĐT Hà Nội

Để tạo đường viền màu xanh, nét liền, dày 1px và cỡ chữ 13px cho toàn bộ nội dung văn bản, cách khai báo mẫu định dạng CSS nào sau đây là chính xác?', '[{"key":"A","text":"body {border = 1px solid blue; font-size:13px}"},{"key":"B","text":"body {border solid, blue, 1px; font-weight: 13px}"},{"key":"C","text":"body {border: 1px dashed blue; font-size:13px}"},{"key":"D","text":"body {border: 1px solid blue; font-size: 13px}"}]'::jsonb),
  ('5ca8c7ca-1dd5-5e5b-98bb-c4cf04aa8b65'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát chất lượng lớp 12 (2024–2025) – Sở GD&ĐT Hà Nội

Phát biểu nào sau đây nêu đúng về Trí tuệ nhân tạo (AI)?', '[{"key":"A","text":"Khả năng của máy tính có thể làm những công việc mang tính trí tuệ của con người."},{"key":"B","text":"Một loại máy tính thông minh có thể thực hiện các nhiệm vụ giống như con người."},{"key":"C","text":"Một loại thuật toán thông minh cho phép máy tính tư duy như con người."},{"key":"D","text":"Một loại phần mềm giúp máy tính có thể thực hiện các hành vi thông minh."}]'::jsonb),
  ('60409364-9525-5589-bd0b-07faeaac60e1'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát chất lượng lớp 12 (2024–2025) – Sở GD&ĐT Hà Nội

Thẻ nào sau đây được sử dụng để tạo danh sách không có thứ tự trong HTML?', '[{"key":"A","text":"<ul>"},{"key":"B","text":"<ol>"},{"key":"C","text":"<dl>"},{"key":"D","text":"<li>"}]'::jsonb),
  ('024a7534-1b00-5856-8661-f2aa05a11b85'::uuid, '12-F', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát chất lượng lớp 12 (2024–2025) – Sở GD&ĐT Hà Nội

Nhóm học sinh có kế hoạch xây dựng Website giới thiệu Câu lạc bộ Coding - Robotic, gồm:

• Trang index.html (Trang chủ): Giới thiệu chung về câu lạc bộ và chứa liên kết tới các trang còn lại.

• Trang coding.html (Trang Coding): Chia sẻ về lập trình với Python, C++, …

• Trang robotic.html (Trang Robotic): Thông tin về các dự án robot của câu lạc bộ.

• Tệp styles.css: chứa các mẫu định dạng chung cho các trang web. Nhóm học sinh đề xuất một số ý kiến sau:', '[{"key":"a","text":"Sử dụng thẻ <link href= “URL”> để tạo liên kết từ trang index.hml tới hai trang coding.html và robotic.html (với URL là địa chỉ trang web cần liên kết)."},{"key":"b","text":"Sử dụng thẻ <ul> để tạo danh sách CHỦ ĐỀ CODING."},{"key":"c","text":"Để áp dụng các mẫu định dạng trong tệp styles.css vào trang coding.html cần sử dụng câu lệnh @import\n\n“styles.css”; đặt trong phần tử <style>."},{"key":"d","text":"Bổ sung câu lệnh ul{font:italic} vào tệp CSS thì các nội dung trong danh sách CHỦ ĐỀ CODING sẽ in nghiêng."}]'::jsonb),
  ('a5c4718a-2ebc-5e5d-a67a-b544292abb2d'::uuid, '11-F-CS', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'cs'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát chất lượng lớp 12 (2024–2025) – Sở GD&ĐT Hà Nội

Hàm sau đây thể hiện một thuật toán tìm kiếm:

**Python:**
```python
def timx(x,A):
    left = 0
    right = len(A)-1
    while left <= right:
        mid = (left + right)//2
        if A[mid] == x:
            return mid
        elif A[mid] < x:
            left = mid + 1
        else:
            right = mid – 1
    return -1
```

**C++:**
```cpp
bool timx(int x, const std::vector<int>& A){
    int left = 0, right = A.size()-1;
    while (left <= right){
        int mid = (left + right)/2;
        if (A[mid] == x)
            return mid;
        else if (A[mid] < x)
            left = mid + 1;
        else
            right = mid -1; }
    return -1;
}
```

Sau khi tìm hiểu về hàm trên, một nhóm học sinh đã đưa ra các nhận xét như sau:', '[{"key":"a","text":"Hàm có hai tham số là x và A."},{"key":"b","text":"Khi x không có trong dãy A, hàm sẽ trả về giá trị là – 1."},{"key":"c","text":"Để tìm kiếm giá trị 25 trong danh sách B = [25, 25, 35, 49, 60], ta viết lời gọi hàm timx(25, B)."},{"key":"d","text":"Với bộ dữ liệu B = [25, 25, 35, 49, 60], khi ta viết lời gọi timx(25,B) đặt đúng vị trí, kết quả của hàm sẽ trả về giá trị 1."}]'::jsonb),
  ('cb5520e6-ae5d-5cb2-9ad8-4cb2279fb8e2'::uuid, '12-B', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát chất lượng lớp 12 (2024–2025) – Sở GD&ĐT Hà Nội

Để thiết kế hệ thống mạng Internet cho một ngôi nhà 3 tầng gồm các thiết bị:

Tầng 1: 01 tivi thông minh và 01 camera an ninh. Tầng 2: 01 máy laptop, 01 tivi thông minh. Tầng 3: 01 máy tính bàn. Và 05 điện thoại di động và máy tính bảng. Một nhóm học sinh đã đưa ra các ý kiến sau:', '[{"key":"a","text":"Các thiết bị kết nối có thể kết nối với mạng Internet theo phương thức có dây hoặc không dây."},{"key":"b","text":"Dịch vụ Internet thường được cung cấp thông qua đường dây cáp quang tới ngôi nhà."},{"key":"c","text":"Dùng một thiết bị có chức năng như một điểm truy cập không dây (WAP) có 4 cổng mạng LAN là phù hợp với số lượng thiết bị của gia đình để truy cập Internet."},{"key":"d","text":"Để các thiết bị đều kết nối ổn định nhất, cần đặt WAP ở vị trí cao nhất trong nhà."}]'::jsonb),
  ('6f0a8735-2aaa-584a-a4fa-6595fa399365'::uuid, '12-F-ICT', 'true_false_group'::public.question_type, 'van_dung'::public.cognitive_level, 'ict'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát chất lượng lớp 12 (2024–2025) – Sở GD&ĐT Hà Nội

Một nhóm học sinh muốn tạo một trang web giới thiệu một cuộc thi, trong đó cho phép học sinh đăng kí tham gia. Sau khi thảo luận, các thành viên của nhóm đã đưa ra một số nhận định sau:', '[{"key":"a","text":"Các phần mềm hỗ trợ tạo trang web đều cho phép chèn ảnh, video làm sinh động nội dung."},{"key":"b","text":"Phần thông tin liên hệ có thể được đặt ở cuối trang hoặc đầu trang web."},{"key":"c","text":"Trang web trên cần có biểu mẫu để thu thập thông tin học sinh đăng kí tham gia."},{"key":"d","text":"Không thể sửa chữa cấu trúc trang web sau khi xuất bản (publish)."}]'::jsonb),
  ('b2c571bd-012c-584e-857d-afe3f0ca8bcc'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát chất lượng lớp 12 (2025–2026) – Sở GD&ĐT Hà Nội

Phát biểu nào sau đây đúng nhất về trí tuệ nhân tạo (AI)?', '[{"key":"A","text":"Máy tính có tốc độ xử lí rất cao, luôn đưa ra kết quả đúng trong mọi tình huống thực tế."},{"key":"B","text":"Phần mềm văn phòng dùng để soạn thảo, tính toán và lưu trữ dữ liệu phục vụ học tập, công việc."},{"key":"C","text":"Khả năng của máy tính thực hiện một số công việc trí tuệ như con người."},{"key":"D","text":"Hệ thống tự động hoạt động theo quy tắc cố định, chỉ cần cảm biến và bộ điều khiển là đủ."}]'::jsonb),
  ('fdf7b6e7-e016-5484-aef7-6b19d5a2959c'::uuid, '12-F', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát chất lượng lớp 12 (2025–2026) – Sở GD&ĐT Hà Nội

Áp dụng mẫu định dạng CSS:

```css
p {font-weight: bold; color: red;}
p {font-weight: normal; color: blue;}
```

cho đoạn mã HTML biểu diễn đoạn văn bản sau:

```html
<p>Kỷ cương - Sáng tạo - Đột phá - Phát triển</p>
```

Phương án nào dưới đây mô tả đúng kết quả hiển thị của đoạn văn bản trên trình duyệt web?', '[{"key":"A","text":"Kiểu chữ bình thường, màu đỏ."},{"key":"B","text":"Kiểu chữ đậm, màu đỏ."},{"key":"C","text":"Kiểu chữ bình thường, màu xanh dương."},{"key":"D","text":"Kiểu chữ đậm, màu xanh dương."}]'::jsonb),
  ('7be66052-e27a-526a-b046-854526e277dc'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát chất lượng lớp 12 (2025–2026) – Sở GD&ĐT Hà Nội

Trong HTML, những thẻ nào sau đây dùng để định dạng chữ in đậm cho nội dung văn bản?', '[{"key":"A","text":"<b> và <strong>"},{"key":"B","text":"<em> và <strong>"},{"key":"C","text":"<b> và <sup>"},{"key":"D","text":"<b> và <em>"}]'::jsonb),
  ('efee1bdf-7dc4-5cc1-a075-9f94d51179cd'::uuid, '12-F', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát chất lượng lớp 12 (2025–2026) – Sở GD&ĐT Hà Nội

Đoạn CSS nào sau đây dùng để thiết lập tiêu đề h1 có nền màu xanh dương?', '[{"key":"A","text":"h1 {bgcolor: blue;}"},{"key":"B","text":"h1 {background-color: blue;}"},{"key":"C","text":"h1.* {background-color: blue;}"},{"key":"D","text":"h1 {color: blue;}"}]'::jsonb),
  ('cdf0c40d-625b-501a-af25-d1a2837a7722'::uuid, '12-G', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát chất lượng lớp 12 (2025–2026) – Sở GD&ĐT Hà Nội

Công việc nào sau đây không phải là trách nhiệm chính của người làm nghề sửa chữa và bảo trì máy tính?', '[{"key":"A","text":"Quét mã độc và cấu hình phần mềm phòng chống virus."},{"key":"B","text":"Đánh giá và đề xuất cải tiến hoạt động của hệ thống mạng."},{"key":"C","text":"Xác định và khắc phục lỗi phần cứng và phần mềm khi có sự cố xảy ra."},{"key":"D","text":"Cài đặt và cấu hình các phần mềm thông dụng trên máy tính."}]'::jsonb),
  ('9e65095b-3ba6-54ca-918f-6bc8c26dfe68'::uuid, '10-F', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát chất lượng lớp 12 (2025–2026) – Sở GD&ĐT Hà Nội

Cho mảng a là (4, 2, 5, 1, 0, 7). Phương án nào sau đây nêu đúng kết quả của biểu thức a[2] % 2 + a[3]?', '[{"key":"A","text":"5"},{"key":"B","text":"6"},{"key":"C","text":"3"},{"key":"D","text":"2"}]'::jsonb),
  ('6ad60f01-85df-5e02-86f9-dcfbd81cd573'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát chất lượng lớp 12 (2025–2026) – Sở GD&ĐT Hà Nội

Đoạn mã HTML nào dưới đây cho kết quả hiển thị trên trình duyệt web như hình ảnh sau?', '[{"key":"A","text":"<b>Món ăn bạn yêu thích là:</b> <input type=\"checkbox\"> Cá <input type=\"checkbox\"> Trứng"},{"key":"B","text":"<p>Món ăn bạn yêu thích là:</p> <input type=\"checkbox\" checked> Cá <input type=\"checkbox\" checked> Trứng"},{"key":"C","text":"<i>Món ăn bạn yêu thích là:</i> <input type=\"option\"> Cá <input type=\"option\"> Trứng"},{"key":"D","text":"<p>Món ăn bạn yêu thích là:</p> <input type=\"checkbox\"> Cá <input type=\"checkbox\"> Trứng"}]'::jsonb),
  ('587b86b4-cdb9-52aa-970c-7fdcc1940fa1'::uuid, '10-F', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát chất lượng lớp 12 (2025–2026) – Sở GD&ĐT Hà Nội

Với x nằm trong đoạn [1, 10], giá trị của biểu thức nào sau đây là đúng?', '[{"key":"A","text":"1 <= x and x <= 10"},{"key":"B","text":"x > 1 and x < 10"},{"key":"C","text":"x >= 1 or x <= 10"},{"key":"D","text":"x <= 10 and x >= 1"}]'::jsonb),
  ('265fedb7-312b-5b35-b392-7ffd716c51ee'::uuid, '12-B', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát chất lượng lớp 12 (2025–2026) – Sở GD&ĐT Hà Nội

Phương án nào dưới đây là đúng về các quyền khi chia sẻ tệp/thư mục trên ổ đĩa trực tuyến?', '[{"key":"A","text":"Chỉ đọc, chỉ ghi, toàn quyền."},{"key":"B","text":"Khách, thành viên, quản trị."},{"key":"C","text":"Công khai, riêng tư, ẩn danh."},{"key":"D","text":"Xem, nhận xét, chỉnh sửa."}]'::jsonb),
  ('79d8f919-4784-58d1-b0db-f97e0bbb762c'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát chất lượng lớp 12 (2025–2026) – Sở GD&ĐT Hà Nội

Ví dụ nào sau đây thể hiện rõ nhất khả năng học từ dữ liệu của hệ thống AI?', '[{"key":"A","text":"Camera an ninh hiển thị hình ảnh theo thuật toán cố định."},{"key":"B","text":"Youtube đề xuất video ngày càng phù hợp sau khi phân tích lịch sử xem."},{"key":"C","text":"Đèn hành lang tự bật khi có chuyển động."},{"key":"D","text":"Máy tính xử lí theo chương trình cố định."}]'::jsonb),
  ('a372e927-641b-5a42-9254-717dc1efb8d7'::uuid, '12-G', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát chất lượng lớp 12 (2025–2026) – Sở GD&ĐT Hà Nội

Nghề nào sau đây không thuộc nhóm nghề quản trị trong ngành công nghệ thông tin?', '[{"key":"A","text":"Bảo mật hệ thống thông tin."},{"key":"B","text":"Quản trị và bảo trì hệ thống thông tin."},{"key":"C","text":"Phân tích và phát triển phần mềm."},{"key":"D","text":"Quản trị hệ thống mạng."}]'::jsonb),
  ('3dd5be98-1b0d-53cf-ade0-8fa818c58b94'::uuid, '12-D', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát chất lượng lớp 12 (2025–2026) – Sở GD&ĐT Hà Nội

Phương án nào sau đây không phải là nhược điểm của giao tiếp trên không gian mạng?', '[{"key":"A","text":"Nghiện mạng xã hội làm tốn nhiều thời gian."},{"key":"B","text":"Khó mở rộng kết nối xã hội với nhiều người."},{"key":"C","text":"Có thể gặp rủi ro về bảo mật và quyền riêng tư."},{"key":"D","text":"Dễ bị ảnh hưởng bởi các yếu tố kĩ thuật."}]'::jsonb),
  ('54211b9e-06e6-560e-b423-2079119d3fc2'::uuid, '12-D', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát chất lượng lớp 12 (2025–2026) – Sở GD&ĐT Hà Nội

Phát biểu nào sau đây là ưu điểm của họp trực tuyến (Video conferencing)?', '[{"key":"A","text":"Kết hợp hình ảnh và âm thanh giúp giao tiếp gần giống khi gặp trực tiếp."},{"key":"B","text":"Luôn đảm bảo cuộc họp không bị gián đoạn và không gặp bất kỳ lỗi kỹ thuật nào."},{"key":"C","text":"Cho phép tổ chức cuộc họp mà không cần kết nối Internet trong suốt quá trình."},{"key":"D","text":"Cho phép tự động ghi hình và lưu trữ cuộc họp trong mọi trường hợp mà không cần thiết lập trước."}]'::jsonb),
  ('4f0c25a8-194a-5357-bef5-e89be192c94b'::uuid, '11-F-CS', 'true_false_group'::public.question_type, 'van_dung'::public.cognitive_level, 'cs'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát chất lượng lớp 12 (2025–2026) – Sở GD&ĐT Hà Nội

Cho hàm sau đây được viết bằng ngôn ngữ lập trình Python và C++:

**Python:**
```python
def find(a):
    m = a[0]
    for i in range(1, len(a)):
        if a[i] > m:
            m = a[i]
    return m
```

**C++:**
```cpp
int find(int a[], int n) {
    int m = a[0];
    for (int i = 1; i < n; i++) {
        if (a[i] > m)
            m = a[i]; }
    return m; }
```

Sau khi tìm hiểu về hàm trên, một số học sinh đã nêu các ý kiến', '[{"key":"a","text":"Giá trị khởi tạo của biến m là phần tử đầu tiên trong mảng a."},{"key":"b","text":"Hàm find(a) sử dụng thuật toán đệ qui."},{"key":"c","text":"Nếu mảng a rỗng thì hàm chạy đúng và trả về giá trị là 0."},{"key":"d","text":"Nếu dữ liệu đầu vào là mảng a là (-2, 20, 20, 44, 5) thì hàm trả về giá trị 44."}]'::jsonb),
  ('1ce77cc8-23da-51d4-9558-6c6acc6fea82'::uuid, '12-D', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 lần 2 – Sở GD&ĐT Thái Nguyên (đề 1)

Bạn Lan phát hiện nhóm lớp sử dụng hình ảnh của bạn để làm biểu tượng nhóm với mục đích trêu chọc. Hành động nào sau đây là phù hợp nhất?', '[{"key":"A","text":"Làm ngơ để tránh xung đột."},{"key":"B","text":"Góp ý với quản trị viên nhóm và đề nghị thay đổi hình ảnh."},{"key":"C","text":"Rời nhóm và tạo nhóm mới."},{"key":"D","text":"Viết bài đăng công khai để chỉ trích nhóm."}]'::jsonb),
  ('14db18c4-6560-5062-b286-8f59044814ea'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 lần 2 – Sở GD&ĐT Thái Nguyên (đề 1)

Trang web của Huy cần một khung nhập liệu để người dùng nhập địa chỉ email. Khung này phải kiểm tra đúng định dạng email khi người dùng nhập. Thẻ HTML nào là phù hợp?', '[{"key":"A","text":"<input type=\"textarea\" name=\"email\">"},{"key":"B","text":"<input type=\"text\" name=\"email\">"},{"key":"C","text":"<input type=\"mail\" name=\"email\">"},{"key":"D","text":"<input type=\"email\" name=\"email\">"}]'::jsonb),
  ('73295b70-2c7f-5c39-a642-f5bf01fd2f0c'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 lần 2 – Sở GD&ĐT Thái Nguyên (đề 1)

Hệ thống nào sau đây là một ví dụ điển hình cho ứng dụng của AI trong giao thông?', '[{"key":"A","text":"Hệ thống điều khiển giao thông thông minh tự điều chỉnh tín hiệu theo lưu lượng xe."},{"key":"B","text":"Đèn tín hiệu giao thông bật tắt theo thời gian cố định."},{"key":"C","text":"Bảng chỉ dẫn đường bộ truyền thống."},{"key":"D","text":"Hệ thống định vị GPS cơ bản."}]'::jsonb),
  ('1fab102f-f623-5197-8635-bdf4b8a57b4c'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 lần 2 – Sở GD&ĐT Thái Nguyên (đề 1)

Tính năng nào sau đây trên điện thoại thông minh sử dụng AI để tăng trải nghiệm người dùng?', '[{"key":"A","text":"Tăng độ sáng màn hình thủ công."},{"key":"B","text":"Tự động chỉnh sửa ảnh dựa trên nội dung ảnh."},{"key":"C","text":"Lưu danh bạ vào SIM."},{"key":"D","text":"Lịch tự động nhắc nhở sinh nhật."}]'::jsonb),
  ('bf059742-88b6-55bb-a2ed-1901a2454aeb'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 lần 2 – Sở GD&ĐT Thái Nguyên (đề 1)

Thẻ nào sau đây được sử dụng để tạo một tiêu đề cấp 1 trong HTML?', '[{"key":"A","text":"<h1>"},{"key":"B","text":"<header>"},{"key":"C","text":"<h2>"},{"key":"D","text":"<title>"}]'::jsonb),
  ('fb91d20e-316f-5e1e-8fc1-7a43d942848d'::uuid, '12-G', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 lần 2 – Sở GD&ĐT Thái Nguyên (đề 1)

Nghề nào sau đây liên quan đến thiết kế và linh kiện máy tính?', '[{"key":"A","text":"Quản trị cơ sở dữ liệu."},{"key":"B","text":"Chuyên viên phân tích dữ liệu."},{"key":"C","text":"Kỹ sư phần cứng."},{"key":"D","text":"Nhà phát triển web."}]'::jsonb),
  ('2a30e50a-c5ad-5c21-8569-15a7bee94ea6'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 lần 2 – Sở GD&ĐT Thái Nguyên (đề 1)

Điều gì sẽ xảy ra nếu hệ thống AI chỉ dựa vào dữ liệu quá khứ mà không thể thích nghi với tình huống mới?', '[{"key":"A","text":"Hệ thống vẫn sẽ đưa ra kết quả đúng vì dữ liệu cũ đủ dùng."},{"key":"B","text":"Không có ảnh hưởng gì đến hiệu suất hoạt động."},{"key":"C","text":"Hệ thống sẽ hoạt động hiệu quả hơn vì không bị phân tâm."},{"key":"D","text":"Hệ thống có thể mắc lỗi vì không phản ứng kịp với thay đổi."}]'::jsonb),
  ('84a65339-0d70-50c5-b7df-2815af629bef'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 lần 2 – Sở GD&ĐT Thái Nguyên (đề 1)

Cách làm nào sau đây là đúng khi muốn chia sẻ một thư mục cho người dùng khác trong cùng mạng để chỉnh sửa và xóa dữ liệu?', '[{"key":"A","text":"Nháy phải chuột thư mục cần chia sẻ/Properties/Advanced Sharing, chọn nhóm hoặc tên người dùng cần chia sẻ, chọn mức phân quyền Change."},{"key":"B","text":"Nháy phải chuột thư mục cần chia sẻ/Properties/Advanced Sharing, chọn nhóm hoặc tên người dùng cần chia sẻ, chọn mức phân quyền Read."},{"key":"C","text":"Nháy phải chuột thư mục cần chia sẻ/Properties/Advanced Sharing, chọn nhóm hoặc tên người dùng cần chia sẻ, chọn mức phân quyền Full control."},{"key":"D","text":"Nháy phải chuột thư mục cần chia sẻ/Properties/Advanced Sharing, chọn nhóm hoặc tên người dùng cần chia sẻ, chọn cả ba mức phân quyền (Full control, Change, Read)."}]'::jsonb),
  ('7a81596f-0fd4-56a9-8e13-93900f39481d'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 lần 2 – Sở GD&ĐT Thái Nguyên (đề 1)

Giao thức nào sau đây không mã hóa dữ liệu khi truyền tải?', '[{"key":"A","text":"SFTP (SSH File Transfer Protocol)."},{"key":"B","text":"FTPS (FTP over SSL)."},{"key":"C","text":"HTTP."},{"key":"D","text":"HTTPS."}]'::jsonb),
  ('fe92a381-6fce-5ed2-8f1b-9a4161d5ea3c'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 lần 2 – Sở GD&ĐT Thái Nguyên (đề 1)

Quân muốn nhúng một trang web từ một nguồn bên ngoài vào trang HTML bằng <iframe>, nhưng nội dung không hiển thị. Nguyên nhân nào sau đây có thể gây ra lỗi?', '[{"key":"A","text":"Quân cần sử dụng <embed> thay vì <iframe>."},{"key":"B","text":"Trình duyệt không hỗ trợ iframe."},{"key":"C","text":"Trang web bên ngoài đã chặn việc nhúng vào iframe bằng chính sách bảo mật."},{"key":"D","text":"<iframe> chỉ hiển thị được video, không hiển thị trang web."}]'::jsonb),
  ('fcaaf3f4-b356-585e-95ac-5acff6087d0c'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 lần 2 – Sở GD&ĐT Thái Nguyên (đề 1)

Thẻ <em> có ý nghĩa nào sau đây?', '[{"key":"A","text":"Định dạng văn bản in nghiêng."},{"key":"B","text":"Định dạng văn bản gạch chân. 2"},{"key":"C","text":"Định dạng văn bản có bóng đổ."},{"key":"D","text":"Định dạng văn bản in đậm."}]'::jsonb),
  ('7457dd9e-f662-5346-b13f-0856eb974ab5'::uuid, '12-A', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 lần 2 – Sở GD&ĐT Thái Nguyên (đề 1)

Chatbot sử dụng AI có thể thực hiện nhiệm vụ nào sau đây?', '[{"key":"A","text":"Tăng tốc độ tải file trên Internet."},{"key":"B","text":"Giải đáp thắc mắc của khách hàng tự động."},{"key":"C","text":"Chỉnh sửa mã nguồn chương trình."},{"key":"D","text":"Giám sát phần cứng máy tính."}]'::jsonb),
  ('612f8ce0-bac8-531c-ac50-9d552472697c'::uuid, '12-B', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 lần 2 – Sở GD&ĐT Thái Nguyên (đề 1)

Khi sử dụng Wi-Fi công cộng, biện pháp nào sau đây giúp bảo vệ thông tin cá nhân của bạn tốt nhất?', '[{"key":"A","text":"Đăng nhập vào tất cả tài khoản ngay sau khi kết nối Wi-Fi."},{"key":"B","text":"Truy cập các trang web có giao thức HTTPS."},{"key":"C","text":"Tắt phần mềm diệt virus để kết nối nhanh hơn."},{"key":"D","text":"Dùng thông tin cá nhân để đăng ký dịch vụ miễn phí."}]'::jsonb),
  ('7a876ec5-f23c-5ea0-8c25-7b5b90ae9b0f'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 lần 2 – Sở GD&ĐT Thái Nguyên (đề 1)

```html
Lâm sử dụng đoạn CSS sau để tạo viền cho khối <div>:  div { border:3; }
```

Nhưng khi hiển thị, không thấy viền nào. Nguyên nhân là gì?', '[{"key":"A","text":"border cần được khai báo đầy đủ gồm kích thước, kiểu và màu sắc."},{"key":"B","text":"border chỉ dùng cho hình ảnh."},{"key":"C","text":"Thẻ <div> không hỗ trợ thuộc tính border."},{"key":"D","text":"Phải viết CSS trong file ngoài."}]'::jsonb),
  ('16f1e423-bc93-569a-9a3b-63e19ecdae1d'::uuid, '12-D', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 lần 2 – Sở GD&ĐT Thái Nguyên (đề 1)

Trường hợp nào sau đây là vi phạm quyền tác giả?', '[{"key":"A","text":"Mua ảnh từ kho ảnh bản quyền và dùng trong thiết kế cá nhân."},{"key":"B","text":"Dùng hình ảnh có sẵn từ Google mà không xin phép hay ghi nguồn."},{"key":"C","text":"Gắn thẻ tác giả trong bài đăng sử dụng ảnh của họ."},{"key":"D","text":"Chia sẻ lại bài viết có trích nguồn rõ ràng."}]'::jsonb),
  ('198b3b90-c3d7-5c3a-b726-c87d9656d426'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 lần 2 – Sở GD&ĐT Thái Nguyên (đề 1)

Để áp dụng màu nền vàng cho tất cả các phần tử <p> nằm trong phần tử có id="main", cách viết CSS nào là đúng?', '[{"key":"A","text":"#main > p { background-color: yellow;}"},{"key":"B","text":"#main p { background-color: yellow;}"},{"key":"C","text":".main p { background-color: yellow;}"},{"key":"D","text":"p #main { background-color: yellow;}"}]'::jsonb),
  ('e30de3e5-36ee-5c56-ab9f-4aa80a28445c'::uuid, '12-G', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 lần 2 – Sở GD&ĐT Thái Nguyên (đề 1)

Tại sao các tổ chức cần đến chuyên gia quản trị mạng?', '[{"key":"A","text":"Vì chuyên gia mạng có thể sửa chữa mọi lỗi phần cứng."},{"key":"B","text":"Để đảm bảo mạng luôn hoạt động ổn định và bảo mật."},{"key":"C","text":"Để giúp người dùng cài đặt phần mềm văn phòng."},{"key":"D","text":"Vì hệ thống mạng không thể gặp sự cố."}]'::jsonb),
  ('4a404999-0ab1-5949-8a05-f6b5ebcf7944'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 lần 2 – Sở GD&ĐT Thái Nguyên (đề 1)

Phương án nào sau đây là nhược điểm của giao tiếp trực tuyến?', '[{"key":"A","text":"Hỗ trợ chia sẻ ý tưởng nhanh chóng qua email."},{"key":"B","text":"Phụ thuộc vào thiết bị và kết nối Internet."},{"key":"C","text":"Tăng cường khả năng kết nối với các mạng xã hội."},{"key":"D","text":"Cho phép tiếp thu kiến thức từ nhiều lĩnh vực."}]'::jsonb),
  ('a2b4d867-7d5b-55fc-a54a-0a46f6c19a62'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 lần 2 – Sở GD&ĐT Thái Nguyên (đề 1)

Cách nào sau đây là đúng để áp dụng CSS ngoại tuyến (external CSS) vào một trang HTML?', '[{"key":"A","text":"Viết mã CSS bên trong thẻ <style> trong phần <head>."},{"key":"B","text":"Sử dụng thuộc tính style trực tiếp trong các thẻ HTML."},{"key":"C","text":"Đặt mã CSS trong một tệp .css riêng biệt và liên kết tệp đó bằng thẻ <link> trong phần <head>."},{"key":"D","text":"Nhúng CSS vào thẻ <script>."}]'::jsonb),
  ('ed2d9790-f9e8-5fd3-b3ca-6160b6198570'::uuid, '12-D', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 lần 2 – Sở GD&ĐT Thái Nguyên (đề 1)

Phương án nào sau đây là lợi ích chính của việc chọn hình ảnh chuẩn khi đăng bài trên mạng xã hội?', '[{"key":"A","text":"Xây dựng uy tín cá nhân và nhận được sự tôn trọng từ cộng đồng."},{"key":"B","text":"Trở thành người nổi tiếng trên mạng xã hội."},{"key":"C","text":"Thu hút sự chú ý bằng mọi giá, kể cả với nội dung tiêu cực."},{"key":"D","text":"Làm cho người xem bỏ qua nội dung văn bản của bài đăng."}]'::jsonb),
  ('17fb6dc9-567e-58d9-9a3f-f4b6565d2637'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 lần 2 – Sở GD&ĐT Thái Nguyên (đề 1)

Thẻ nào sau đây được sử dụng để tạo một đoạn văn bản in đậm trong HTML?', '[{"key":"A","text":"<u>"},{"key":"B","text":"<em>"},{"key":"C","text":"<b>"},{"key":"D","text":"<i>"}]'::jsonb),
  ('66cfd6e7-185d-52ac-b6d2-4b7b5f634343'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 lần 2 – Sở GD&ĐT Thái Nguyên (đề 1)

Khi một máy tính cần gửi dữ liệu đến một trang web, giao thức DNS được sử dụng để làm gì?', '[{"key":"A","text":"Chuyển đổi địa chỉ IP sang tên miền."},{"key":"B","text":"Tăng tốc độ truyền dữ liệu."},{"key":"C","text":"Mã hóa dữ liệu trước khi truyền."},{"key":"D","text":"Chuyển đổi tên miền sang địa chỉ IP."}]'::jsonb),
  ('b4c65527-6cc8-53cb-b805-d9e7147bd682'::uuid, '10-F', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 lần 2 – Sở GD&ĐT Thái Nguyên (đề 1)

Chọn một trong hai ngôn ngữ Python hoặc C++ để tìm hiểu chương trình dưới đây:

**Python:**
```python
n = 5
tong = 0
for i in range(1, 51):
 if i%n==0:
  tong +=i
print(tong)
```

**C++:**
```cpp
#include <iostream>
using namespace std;
int main(){
int n = 5, tong = 0
for (int i=1; i<=50; i++)
   if (i%n==0)
tong+=i;
cout<<tong;
return 0;}
```

Sau khi chạy chương trình thì sẽ in ra kết quả nào ?', '[{"key":"A","text":"250"},{"key":"B","text":"100"},{"key":"C","text":"255"},{"key":"D","text":"275"}]'::jsonb),
  ('e0ca79b0-480a-56d4-b563-ddb9bcb2a70d'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 lần 2 – Sở GD&ĐT Thái Nguyên (đề 1)

Để làm nổi bật tiêu đề chính của trang bằng màu đỏ, chữ in hoa, và căn giữa, đoạn mã CSS nào sau đây là phù hợp nhất?', '[{"key":"A","text":"h1 { color: red; text-transform: uppercase; text-align: center; }"},{"key":"B","text":"h1 { font-color: red; text-transform: lowercase; text-align: center; }"},{"key":"C","text":"h1 { color: red; font-weight: uppercase; align: center; }"},{"key":"D","text":"h1 { background: red; font-style: bold; text-align: right; }"}]'::jsonb),
  ('2a2421a2-a90f-54f1-b298-e3951b4d031e'::uuid, '12-B', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 lần 2 – Sở GD&ĐT Thái Nguyên (đề 1)

Khi tìm hiểu về thiết bị kết nối mạng, Nam đã tìm hiểu được chức năng của Modem, Router và Access Point. Nam đã đưa ra các ý kiến nhận xét sau đây:', '[{"key":"a","text":"Nếu Modem bị hỏng, học sinh có thể cấu hình lại Router để trực tiếp truy cập Internet."},{"key":"b","text":"Router chỉ có vai trò cấp địa chỉ IP cho các thiết bị trong mạng."},{"key":"c","text":"Một thiết bị tích hợp cả Modem, Router và Access Point có thể giúp các thiết bị trong nhà kết nối Internet không dây."},{"key":"d","text":"Modem là thiết bị dùng để kết nối mạng của gia đình với nhà cung cấp dịch vụ Internet."}]'::jsonb),
  ('349890db-192a-5ddb-aaf8-bea6826883cf'::uuid, '11-F', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 lần 2 – Sở GD&ĐT Thái Nguyên (đề 1)

Để hỗ trợ việc quản lí giải đấu eSports, một cơ sở dữ liệu quan hệ được xây dựng với ba bảng có cấu trúc như sau:

• TUYEN_THU (Ma_TT, Ten_TT, Nickname): Lưu thông tin mã tuyển thủ, tên tuyển thủ và biệt danh trong game.

• DOI (Ma_Doi, Ten_Doi): Lưu thông tin mã đội và tên đội.

• TRAN_DAU (Ma_TD, Ma_Doi, Ma_TT, Ngày_thi): Lưu thông tin mã trận đấu, mã đội, mã tuyển thủ và ngày thi đấu. Khi tìm hiểu về cơ sở dữ liệu trên, một nhóm học sinh đưa ra các nhận xét sau:', '[{"key":"a","text":"Bảng TRAN_DAU liên kết với DOI qua Ma_Doi và với TUYEN_THU qua Ten_TT."},{"key":"b","text":"Khóa chính của bảng TRAN_DAU là {Ma_TD}."},{"key":"c","text":"Ban tổ chức muốn tìm danh sách tuyển thủ chưa tham gia trận đấu nào. Cần truy vấn:\n\n```sql\nSELECT * FROM TUYEN_THU\nWHERE Ma_TT NOT IN TRAN_DAU\n```"},{"key":"d","text":"Câu lệnh UPDATE có thể thay đổi Ten_TT trong bảng TUYEN_THU mà không ảnh hưởng đến bảng TRAN_DAU."}]'::jsonb),
  ('4fe605cb-b500-5aa2-8ed9-86806c5bf20e'::uuid, '12-F-CS', 'true_false_group'::public.question_type, 'van_dung'::public.cognitive_level, 'cs'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 lần 2 – Sở GD&ĐT Thái Nguyên (đề 1)

Youtube là một nền tảng chia sẻ video trực tuyến lớn trên toàn cầu. Người dùng có thể đăng nhập để xem video, theo dõi kênh yêu thích và tương tác bằng cách like, bình luận, chia sẻ. Khi người dùng bắt đầu sử dụng, Youtube sử dụng các dữ liệu như lịch sử tìm kiếm, video đã xem, thời gian xem và hành vi tương tác để đưa ra các đề xuất video phù hợp với sở thích cá nhân. Một số học sinh đã đưa ra các ý kiến sau về cơ chế hoạt động của Youtube:', '[{"key":"a","text":"Youtube có thể gợi ý video cho người dùng mới sử dụng."},{"key":"b","text":"Youtube có thể học và phân tích sâu hành vi của từng người dùng để gợi ý chính xác video phù hợp nhất."},{"key":"c","text":"Mọi người dùng khi tìm từ khóa giống nhau sẽ thấy danh sách video y hệt."},{"key":"d","text":"Youtube ghi nhận lịch sử tìm kiếm và hành vi xem video để cá nhân hóa đề xuất."}]'::jsonb),
  ('4797f250-8e8f-5bbf-9762-9e838e3eecf6'::uuid, '11-F-CS', 'true_false_group'::public.question_type, 'van_dung'::public.cognitive_level, 'cs'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 lần 2 – Sở GD&ĐT Thái Nguyên (đề 1)

Thuật toán sau đây trong Python hoặc C++ thể hiện thuật toán tìm kiếm:

**Python:**
```python
def Find(A, k):
    L=0; R=len(A)-1
    while L <= R:
        M =(L + R)//2
        if A[M] == k:
            return M
        elif A[M] < k:
            L = M+1
        else:
            R = M-1
    return -1
```

**C++:**
```cpp
int Find(vector<int> A, int k){
int L=0;int R=A.size()-1;
   while (L <= R) {
int M = (L + R)/2;
if (A[M]==k)
return M;
        else if (A[M]<k)
L=M+1;
        else
R = M-1;}
    return -1;}
```

Một số bạn học sinh đưa nhận xét về thuật toán trên như sau:', '[{"key":"a","text":"Thuật toán này cần một mảng đã được sắp xếp để hoạt động đúng."},{"key":"b","text":"Thuật toán sử dụng phương pháp duyệt tuyến tính từng phần tử một."},{"key":"c","text":"Với A = [2, 4, 6, 8, 10, 12], k = 6, thuật toán sẽ trả về chỉ số 2."},{"key":"d","text":"Khi tìm kiếm trên danh sách tên học sinh A=[\"An\", \"Bình\", \"Hằng\", \"Huy\", \"Khánh\", \"Nam\"], tìm \"Khánh\" sẽ không thể cho kết quả đúng. (Trường hợp này, với ngôn ngữ C++, kiểu dữ liệu của vector A và biến k sẽ đổi thành string)"}]'::jsonb),
  ('b4dcd9f6-c827-5faa-811b-e3c80498ec6b'::uuid, '12-F-ICT', 'true_false_group'::public.question_type, 'van_dung'::public.cognitive_level, 'ict'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 lần 2 – Sở GD&ĐT Thái Nguyên (đề 1)

An và nhóm bạn được giao nhiệm vụ thiết kế website giới thiệu về câu lạc bộ bóng đá của trường. Website gồm 3 trang chính: Trang chủ (giới thiệu chung), Trang thành tích (hiển thị các giải thưởng, huy chương), và Trang liên hệ (thông tin cách tham gia, địa chỉ luyện tập). Nhóm muốn tạo một thanh điều hướng chuyên nghiệp để liên kết các trang, đồng thời tích hợp hình ảnh, video và bảo mật thông tin. Các bạn đưa ra các nhận định sau:', '[{"key":"a","text":"Màu sắc của website phải tuân thủ đúng màu áo của đội bóng (ví dụ: xanh dương và trắng), không được thay đổi vì đây là màu truyền thống."},{"key":"b","text":"Thanh điều hướng chỉ cần thiết kế trên trang chủ, các trang còn lại không cần vì người dùng có thể sử dụng nút \"Quay lại\" của trình duyệt."},{"key":"c","text":"Để đảm bảo an toàn dữ liệu thành viên, nhóm nên mã hóa thông tin đăng nhập bằng giao thức HTTPS và yêu cầu xác thực 2 bước khi đăng ký tham gia câu lạc bộ."},{"key":"d","text":"Trang thành tích nên có bố cục chia thành 2 cột: một cột liệt kê giải thưởng theo năm, cột còn lại hiển thị hình ảnh minh họa để tăng tính trực quan."}]'::jsonb),
  ('a556278d-4a99-5130-91e2-161df7dd28d8'::uuid, '11-F-ICT', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'ict'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 lần 2 – Sở GD&ĐT Thái Nguyên (đề 1)

Cho cơ sở dữ liệu của một trang trại nuôi trồng thuỷ sản với ba bảng có cấu trúc sau đây:

• NONGDAN (MaND, TenND, DiaChi): mã nông dân, tên nông dân, địa chỉ.

• DONHANG (MaDH, MaND, NgayGiao): mã đơn hàng, mã nông dân, ngày giao.

• SANPHAM (MaDH, TenSP, LoạiSP, SoLượng, GiaBan): mã đơn hàng, tên sản phẩm, loại sản phẩm, số lượng, giá bán. Một số bạn học sinh có ý kiến về việc sử dụng các phần mềm khai thác cơ sở dữ liệu trên như sau:', '[{"key":"a","text":"Nếu bảng SANPHAM được lưu trên Excel, thì trang trại có thể sử dụng hàm SUM để tính tổng doanh thu theo từng ngày."},{"key":"b","text":"Trong phần mềm quản trị cơ sở dữ liệu, để trích xuất được các sản phẩm mà nông dân có MaND xác định chỉ cần thực hiện truy vấn ở 1 trong 3 bảng trên."},{"key":"c","text":"Phần mềm bảng tính Excel có thể giúp trang trại biểu thị số lượng từng loại sản phẩm đã bán dưới dạng biểu đồ một cách dễ hiểu."},{"key":"d","text":"Phần mềm quản trị cơ sở dữ liệu có thể tính được tổng số lượng sản phẩm giao dịch theo từng ngày chỉ dựa trên bảng DONHANG và SANPHAM."}]'::jsonb),
  ('dcf411c9-872c-5b7e-8e0e-1a886cf97c4d'::uuid, '12-G', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 lần 2 – Sở GD&ĐT Thái Nguyên (đề 2)

Dịch vụ sửa chữa và bảo trì máy tính có vai trò gì sau đây?', '[{"key":"A","text":"Chỉ sửa chữa phần cứng máy tính khi bị hỏng."},{"key":"B","text":"Đảm bảo sự ổn định và hiệu quả của máy tính cũng như thiết bị liên quan."},{"key":"C","text":"Chỉ tập trung vào cài đặt phần mềm mới."},{"key":"D","text":"Chỉ hỗ trợ người dùng về cách sử dụng máy tính."}]'::jsonb),
  ('c4056fa7-a331-582a-aed7-ff044479c2ee'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 lần 2 – Sở GD&ĐT Thái Nguyên (đề 2)

Công nghệ nào sau đây không phải AI?', '[{"key":"A","text":"Phần mềm dịch thuật Google Translate."},{"key":"B","text":"Hệ thống gợi ý phim trên Netflix dựa trên sở thích người dùng."},{"key":"C","text":"Máy ATM rút tiền khi nhập đúng mã PIN."},{"key":"D","text":"Robot hút bụi tự động lập bản đồ phòng."}]'::jsonb),
  ('ab9d6b3c-53d4-51d1-85f7-7178d348689e'::uuid, '12-D', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 lần 2 – Sở GD&ĐT Thái Nguyên (đề 2)

Phương án nào sau đây không phải là lợi ích của giao tiếp trực tuyến?', '[{"key":"A","text":"Giảm áp lực khi giao tiếp trực tiếp."},{"key":"B","text":"Loại bỏ hoàn toàn rủi ro về quyền riêng tư."},{"key":"C","text":"Hỗ trợ công việc từ xa một cách hiệu quả."},{"key":"D","text":"Tạo cơ hội học hỏi từ cộng đồng mạng."}]'::jsonb),
  ('9218f8b1-b69d-5493-9ff5-0e4e2599769d'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 lần 2 – Sở GD&ĐT Thái Nguyên (đề 2)

Cách làm nào sau đây là đúng khi muốn chia sẻ một máy in cho người dùng khác trong cùng mạng để in tài liệu?', '[{"key":"A","text":"Nháy phải chuột máy in cần chia sẻ/Properties/Sharing, chọn nhóm hoặc tên người dùng cần chia sẻ, chọn mức phân quyền Change."},{"key":"B","text":"Nháy phải chuột máy in cần chia sẻ/Properties/Sharing, chọn nhóm hoặc tên người dùng cần chia sẻ, chọn mức phân quyền Read."},{"key":"C","text":"Nháy phải chuột máy in cần chia sẻ/Properties/Sharing, chọn nhóm hoặc tên người dùng cần chia sẻ, chọn mức phân quyền Full control."},{"key":"D","text":"Nháy phải chuột máy in cần chia sẻ/Properties/Sharing, chọn nhóm hoặc tên người dùng cần chia sẻ, chọn mức phân quyền Print."}]'::jsonb),
  ('e8a5b314-12e1-5f13-8f3c-a2b69153fb94'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 lần 2 – Sở GD&ĐT Thái Nguyên (đề 2)

Giao thức TCP được sử dụng trong truyền dữ liệu vì lý do nào sau đây?', '[{"key":"A","text":"Mã hóa toàn bộ nội dung gói tin."},{"key":"B","text":"Tăng tốc độ truyền dữ liệu vượt băng thông."},{"key":"C","text":"Phân giải địa chỉ IP nhanh hơn."},{"key":"D","text":"Đảm bảo dữ liệu đến đúng thứ tự và không bị mất."}]'::jsonb),
  ('5b757e2f-792a-5b35-a134-9eb219bb647c'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 lần 2 – Sở GD&ĐT Thái Nguyên (đề 2)

Một robot sử dụng AI được lập trình để tránh vật cản. Tính năng nào của AI giúp robot thực hiện điều này?', '[{"key":"A","text":"Soạn thảo văn bản."},{"key":"B","text":"Kết nối Internet."},{"key":"C","text":"Quản lý tệp tin."},{"key":"D","text":"Xử lý ảnh và cảm biến."}]'::jsonb),
  ('dc51c53a-bb1f-5dd1-a7ee-07878195021f'::uuid, '10-F', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 lần 2 – Sở GD&ĐT Thái Nguyên (đề 2)

Chọn một trong hai ngôn ngữ Python hoặc C++ để tìm hiểu chương trình dưới đây:

**Python:**
```python
n = 5
tong = 0
for i in range(1, 21):
 if i%3==0:
  tong +=i
print(tong)
```

**C++:**
```cpp
#include <iostream>
using namespace std;
int main(){
int tong = 0
for (int i=1; i<=20; i++)
   if (i%3==0)
tong+=i;
cout<<tong;
return 0;}
```

Sau khi chạy chương trình thì sẽ in ra kết quả nào ?', '[{"key":"A","text":"60"},{"key":"B","text":"66"},{"key":"C","text":"57"},{"key":"D","text":"63"}]'::jsonb),
  ('d999340c-8cd6-5445-b9d5-dd7a811fccd1'::uuid, '12-F', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 lần 2 – Sở GD&ĐT Thái Nguyên (đề 2)

Duy muốn làm khối nội dung có khoảng cách bên trong bằng CSS. Cậu ấy viết:

```css
div {spacing: 0px;}
```

Nhưng không có tác dụng. Lý do đúng là gì?', '[{"key":"A","text":"Trình duyệt không hỗ trợ khoảng cách bên trong."},{"key":"B","text":"Phải đặt thuộc tính trong HTML mới hiệu quả."},{"key":"C","text":"spacing chỉ áp dụng cho hình ảnh."},{"key":"D","text":"spacing không phải là thuộc tính hợp lệ trong CSS. 2"}]'::jsonb),
  ('88909ca4-14eb-52e9-9f07-383f6790359a'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 lần 2 – Sở GD&ĐT Thái Nguyên (đề 2)

Thẻ <u> có ý nghĩa nào sau đây?', '[{"key":"A","text":"Định dạng văn bản in nghiêng."},{"key":"B","text":"Định dạng văn bản gạch chân."},{"key":"C","text":"Định dạng văn bản in đậm."},{"key":"D","text":"Định dạng văn bản có bóng đổ."}]'::jsonb),
  ('b566cb8c-6bef-5b63-a6a4-fe5f3589eb54'::uuid, '12-F', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 lần 2 – Sở GD&ĐT Thái Nguyên (đề 2)

Cho đoạn HTML: <div class="box" id="highlight">Nội dung</div> Để chữ bên trong có màu xanh lá cây, kiểu CSS nào sau đây là chính xác và có độ ưu tiên cao nhất?', '[{"key":"A","text":"#highlight { color: green; }"},{"key":"B","text":"* { color: green; }"},{"key":"C","text":"div { color: green; }"},{"key":"D","text":".box { color: green; }"}]'::jsonb),
  ('9ea4570a-01a2-5838-b747-e002e0a0bc4b'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 lần 2 – Sở GD&ĐT Thái Nguyên (đề 2)

Một lập trình viên muốn định dạng tiêu đề cấp 2 <h2> với chữ màu trắng, nền đen và căn giữa. Đoạn CSS nào là đúng?', '[{"key":"A","text":"h2 {font-color: white; bg-color: black; text-align: middle;}"},{"key":"B","text":"h2 {color: white; background: black; align: center;}"},{"key":"C","text":"h2 {color: white; background-color: black; text-align: center;}"},{"key":"D","text":"h2 {text-color: white; background: black; align: center;}"}]'::jsonb),
  ('d91583df-aacf-592f-8fee-c94c46ef7a04'::uuid, '12-D', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 lần 2 – Sở GD&ĐT Thái Nguyên (đề 2)

Hành động nào sau đây là sử dụng hình ảnh vi phạm bản quyền?', '[{"key":"A","text":"Tải tranh của họa sĩ nổi tiếng và dùng làm bìa sách cá nhân mà không xin phép."},{"key":"B","text":"Sử dụng ảnh mình tự chụp trong triển lãm."},{"key":"C","text":"Chụp lại màn hình phim trên tivi và đăng lên blog phân tích nội dung phim."},{"key":"D","text":"Thiết kế lại ảnh meme từ cộng đồng sáng tạo mở, có ghi nguồn."}]'::jsonb),
  ('feae34ae-df5c-540a-976c-563e2a4fb722'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 lần 2 – Sở GD&ĐT Thái Nguyên (đề 2)

Trí tuệ nhân tạo được ứng dụng rộng rãi trong lĩnh vực nào sau đây?', '[{"key":"A","text":"Sao lưu dữ liệu trên USB."},{"key":"B","text":"Điều khiển máy bay không người lái."},{"key":"C","text":"Định dạng ổ cứng máy tính."},{"key":"D","text":"Chỉnh sửa văn bản trong Notepad."}]'::jsonb),
  ('9adc3909-c0ae-57c5-9184-ad268b473e81'::uuid, '12-F', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 lần 2 – Sở GD&ĐT Thái Nguyên (đề 2)

Bạn muốn tạo đường viền đứt nét màu cam cho tất cả các khung ảnh (<img>). Câu lệnh CSS nào là chính xác?', '[{"key":"A","text":"img { border: 2px dashed orange; }"},{"key":"B","text":"img { outline: dashed 2px orange; }"},{"key":"C","text":"img { border: dashed orange; }"},{"key":"D","text":"img { border-style: dotted; border-color: orange; }"}]'::jsonb),
  ('ab9656ce-7079-5c02-a43c-0e6a5ecbc6bb'::uuid, '12-G', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 lần 2 – Sở GD&ĐT Thái Nguyên (đề 2)

Quản trị mạng quan trọng vì lý do chính nào sau đây?', '[{"key":"A","text":"Giúp doanh nghiệp giảm số lượng nhân viên văn phòng."},{"key":"B","text":"Tạo ra nội dung quảng cáo hấp dẫn hơn."},{"key":"C","text":"Bảo vệ dữ liệu nội bộ khỏi tấn công mạng và rò rỉ thông tin."},{"key":"D","text":"Tự động hóa quy trình tuyển dụng nhân sự."}]'::jsonb),
  ('8ed85662-c6b8-5f3e-ae0d-a1195538653e'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 lần 2 – Sở GD&ĐT Thái Nguyên (đề 2)

Cách nào sau đây là đúng để áp dụng CSS nội tuyến (inline CSS) vào một phần tử HTML?', '[{"key":"A","text":"Nhúng CSS vào thẻ <script>."},{"key":"B","text":"Sử dụng thuộc tính style trực tiếp trong các thẻ HTML."},{"key":"C","text":"Đặt mã CSS trong một tệp .css riêng biệt."},{"key":"D","text":"Viết mã CSS bên trong thẻ <style> trong phần <head>."}]'::jsonb),
  ('47002744-2d87-581c-9d6a-d4d114fb677b'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 lần 2 – Sở GD&ĐT Thái Nguyên (đề 2)

Giao thức nào không thuộc nhóm giao thức bảo mật?', '[{"key":"A","text":"Telnet."},{"key":"B","text":"WPA2."},{"key":"C","text":"IPSec."},{"key":"D","text":"SSH."}]'::jsonb),
  ('00a37e04-637c-55fa-9aa9-5e0a4db5f1b2'::uuid, '12-D', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 lần 2 – Sở GD&ĐT Thái Nguyên (đề 2)

Tại sao việc sử dụng mật khẩu mạnh và khác nhau cho mỗi tài khoản lại quan trọng?', '[{"key":"A","text":"Giảm nguy cơ bị tấn công nếu một mật khẩu bị lộ."},{"key":"B","text":"Giúp tiết kiệm thời gian khi đăng nhập."},{"key":"C","text":"Để dễ nhớ mật khẩu hơn."},{"key":"D","text":"Giúp người khác dễ đoán và hỗ trợ bạn khi cần."}]'::jsonb),
  ('97a39b86-0a35-5d55-b37d-9090ce9541b7'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 lần 2 – Sở GD&ĐT Thái Nguyên (đề 2)

Lan muốn nhúng một bản đồ từ Google Maps vào trang HTML bằng <embed>, nhưng bản đồ không hiển thị. Nguyên nhân nào sau đây có thể gây ra lỗi?', '[{"key":"A","text":"Trang web bên ngoài không cho phép hiển thị nội dung qua iframe do cấu hình bảo mật máy chủ."},{"key":"B","text":"<embed> chỉ hiển thị được video, không hiển thị bản đồ."},{"key":"C","text":"Google Maps đã chặn việc nhúng vào embed bằng chính sách bảo mật."},{"key":"D","text":"Trình duyệt không hỗ trợ embed."}]'::jsonb),
  ('756a365f-1222-54b5-b72f-402355c5cb59'::uuid, '12-D', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 lần 2 – Sở GD&ĐT Thái Nguyên (đề 2)

Bạn Mai phát hiện một người lạ sử dụng hình ảnh cá nhân của mình làm hình đại diện trên mạng xã hội mà không xin phép. Hành động nào sau đây là phù hợp nhất?', '[{"key":"A","text":"Thay đổi toàn bộ bộ ảnh đại diện của mình để tránh bị sử dụng nhiều lần nữa."},{"key":"B","text":"Im lặng và không làm gì."},{"key":"C","text":"Đăng công khai thông tin cá nhân của họ lên mạng để cảnh cáo và gây áp lực."},{"key":"D","text":"Nhắn tin yêu cầu họ gỡ bỏ ảnh và đồng thời báo cáo vi phạm với nền tảng. 3"}]'::jsonb),
  ('666322be-007e-5230-befd-e1d6e4883e4b'::uuid, '12-D', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 lần 2 – Sở GD&ĐT Thái Nguyên (đề 2)

Tại sao cần cân nhắc ngôn ngữ khi bình luận trên mạng?', '[{"key":"A","text":"Thể hiện sự thông minh vượt trội so với những người khác."},{"key":"B","text":"Để giảm nguy cơ bị report hoặc block do phát ngôn thiếu tế nhị."},{"key":"C","text":"Đảm bảo mọi người không bao giờ phản đối ý kiến của bạn."},{"key":"D","text":"Tiết kiệm thời gian khi tham gia tranh luận trực tuyến."}]'::jsonb),
  ('7dd8e26d-05a0-5707-8953-5aff50e68bb8'::uuid, '12-A', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 lần 2 – Sở GD&ĐT Thái Nguyên (đề 2)

Trong trợ lý ảo như Siri hay Google Assistant, chức năng nào sau đây cho thấy có ứng dụng của trí tuệ nhân tạo?', '[{"key":"A","text":"Đọc file văn bản .txt."},{"key":"B","text":"Phát nhạc từ danh sách có sẵn."},{"key":"C","text":"Hiển thị thời gian hiện tại."},{"key":"D","text":"Nhận lệnh bằng giọng nói và trả lời tự động."}]'::jsonb),
  ('041d19a6-2112-5a59-8435-e8cc20bb9d2a'::uuid, '12-B', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 lần 2 – Sở GD&ĐT Thái Nguyên (đề 2)

Lan đang sử dụng Wi-Fi trong gia đình để kết nối nhiều thiết bị. Sau khi học bài về mạng không dây, Lan đưa ra một số ý kiến:', '[{"key":"a","text":"Khi truy cập Wi-Fi ở nơi công cộng, người dùng cần xác thực thông qua mật khẩu hoặc trang đăng nhập."},{"key":"b","text":"Wi-Fi là một loại kết nối mạng không dây phổ biến hiện nay."},{"key":"c","text":"Để bảo mật cao hơn, Lan có thể cấu hình router dùng địa chỉ IP tĩnh cho từng thiết bị và ẩn SSID."},{"key":"d","text":"Các thiết bị sử dụng Wi-Fi không cần địa chỉ IP để truy cập Internet."}]'::jsonb),
  ('08c7e6b1-ec99-5e7f-a70f-50c7e0800594'::uuid, '11-F', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 lần 2 – Sở GD&ĐT Thái Nguyên (đề 2)

Để hỗ trợ việc quản lí vận tải, một cơ sở dữ liệu quan hệ được xây dựng với ba bảng có cấu trúc như sau:

• TAI_XE (Ma_TX, Ho_ten, SDT): Lưu mã tài xế, họ tên và số điện thoại.

• XE (Ma_Xe, Bien_so): Lưu mã xe và biển số.

• CHUYEN_XE (Ma_CX, Ma_TX, Ma_Xe, Ngày_khoi_hanh): Lưu mã chuyến xe, mã tài xế, mã xe và ngày khởi hành. Khi tìm hiểu về cơ sở dữ liệu trên, một nhóm học sinh đưa ra các nhận xét sau:', '[{"key":"a","text":"Công ty muốn tìm danh sách xe chưa từng chạy chuyến nào. Cần truy vấn:\n\n```sql\nSELECT * FROM XE\nWHERE Ma_Xe IN (SELECT Ma_Xe FROM CHUYEN_XE)\n```"},{"key":"b","text":"Bảng CHUYEN_XE liên kết với TAI_XE qua Ma_TX và với XE qua Ma_Xe."},{"key":"c","text":"Câu lệnh UPDATE có thể thay đổi SDT trong bảng TAI_XE và ảnh hưởng đến bảng CHUYEN_XE."},{"key":"d","text":"Khóa chính của bảng CHUYEN_XE là {Ma_CX}."}]'::jsonb),
  ('88439848-9439-569f-bd5d-8b137d6691c3'::uuid, '12-F-CS', 'true_false_group'::public.question_type, 'van_dung'::public.cognitive_level, 'cs'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 lần 2 – Sở GD&ĐT Thái Nguyên (đề 2)

Facebook là mạng xã hội phổ biến với hàng tỷ người dùng, cho phép chia sẻ bài viết, hình ảnh, video và tương tác với bạn bè. Khi người dùng hoạt động trên nền tảng này, Facebook sẽ ghi nhận hành vi tương tác như like, bình luận, chia sẻ để sắp xếp các bài đăng xuất hiện trên Bảng tin của từng người dùng. Nội dung được hiển thị không hoàn toàn giống nhau giữa các người dùng, kể cả khi họ có cùng số lượng bạn bè. Một số học sinh đã đưa ra các nhận định như sau:', '[{"key":"a","text":"Hệ thống ghi nhớ các bài viết người dùng hay tương tác để ưu tiên hiển thị."},{"key":"b","text":"Sau thời gian dài sử dụng, Facebook có thể phân loại người dùng và điều chỉnh nội dung theo nhóm tương đồng."},{"key":"c","text":"Facebook cho phép người dùng đăng ảnh và chia sẻ video."},{"key":"d","text":"Tất cả người dùng đều nhìn thấy các bài đăng y hệt nhau từ bạn bè."}]'::jsonb),
  ('f3fb193b-207c-5b01-977a-20f48ab81189'::uuid, '11-F-CS', 'true_false_group'::public.question_type, 'van_dung'::public.cognitive_level, 'cs'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 lần 2 – Sở GD&ĐT Thái Nguyên (đề 2)

Thuật toán sau đây trong Python hoặc C++ thể hiện thuật toán tìm kiếm:

**Python:**
```python
def Find(A, k):
    L=0; R=len(A)-1
    while L <= R:
        M =(L + R)//2
        if A[M] == k:
            return M
        elif A[M] < k:
            L = M+1
        else:
            R = M-1
    return -1
```

**C++:**
```cpp
int Find(vector<int> A, int k){
    int L=0; int R=A.size()-1;
    while (L <= R) {
        int M = (L + R)/2;
        if (A[M]==k)
            return M;
        else if (A[M]<k)
            L=M+1;
        else
            R = M-1;}
    return -1;}
```

Một số bạn học sinh đưa nhận xét về thuật toán trên như sau:', '[{"key":"a","text":"Thuật toán luôn cần duyệt toàn bộ mảng để tìm kết quả."},{"key":"b","text":"Với A là danh sách [\"Anh\", \"Bình\", \"Châu\", \"Duy\"], tìm \"Hoàng\" sẽ trả về chỉ số chính xác. (Trường hợp này, với ngôn ngữ C++, kiểu dữ liệu của vector A và biến k sẽ đổi thành string)"},{"key":"c","text":"Thuật toán trả về -1 nếu không tìm thấy phần tử."},{"key":"d","text":"Với A = [1, 3, 5, 7, 9], k = 4, thuật toán trả về -1."}]'::jsonb),
  ('4472fc8d-faf9-5069-bdb0-197e9f831012'::uuid, '12-F-ICT', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'ict'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 lần 2 – Sở GD&ĐT Thái Nguyên (đề 2)

Nhóm học sinh lớp 10A thiết kế website bán hàng thời trang online với 3 trang chính: Trang chủ (giới thiệu cửa hàng), Trang sản phẩm (hiển thị quần áo, phụ kiện), và Trang giỏ hàng (quản lý đơn đặt hàng). Nhóm muốn website có giao diện bắt mắt, dễ sử dụng và hỗ trợ thanh toán trực tuyến. Các bạn thảo luận các ý kiến sau:', '[{"key":"a","text":"Để tối ưu trải nghiệm người dùng, nhóm nên tích hợp AI đề xuất sản phẩm tương tự dựa trên lịch sử xem hàng của khách."},{"key":"b","text":"Logo cửa hàng chỉ cần xuất hiện ở góc trái màn hình, không cần lặp lại trên các trang con để tránh rối mắt."},{"key":"c","text":"Các sản phẩm nên được sắp xếp theo bộ lọc như \"Giá từ thấp đến cao\", \"Màu sắc\", \"Kích cỡ\" để khách hàng dễ tìm kiếm."},{"key":"d","text":"Trang giỏ hàng cần tự động tính tổng tiền dựa trên số lượng sản phẩm, đồng thời hiển thị phí vận chuyển tùy theo địa chỉ nhận hàng."}]'::jsonb)
) AS v(id, topic_code, question_type, cognitive_level, track, content_md, options)
JOIN public.topics t ON t.code = v.topic_code
ON CONFLICT (id) DO NOTHING;

INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
SELECT v.question_id, v.correct_answer, v.explanation_md
FROM (VALUES
  ('150094ec-4df3-5110-ab7c-1c2b4b63afbd'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Bộ định tuyến (Router), điểm truy cập không dây (Access Point) và cáp truyền thông.'),
  ('b60d805e-5666-5b88-a512-ab9d3320c733'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: <form action="login"> <label for="password"> Mật khẩu:</label> <input type="password"> </form>'),
  ('6632ce95-2b99-5b06-96f3-97d9a295c8bb'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: body {border: 1px solid blue; font-size: 13px}'),
  ('5ca8c7ca-1dd5-5e5b-98bb-c4cf04aa8b65'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Khả năng của máy tính có thể làm những công việc mang tính trí tuệ của con người.'),
  ('60409364-9525-5589-bd0b-07faeaac60e1'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: <ul>'),
  ('024a7534-1b00-5856-8661-f2aa05a11b85'::uuid, '{"a":false,"b":true,"c":true,"d":false}'::jsonb, 'a) Sai. b) Đúng. c) Đúng. d) Sai.'),
  ('a5c4718a-2ebc-5e5d-a67a-b544292abb2d'::uuid, '{"a":true,"b":true,"c":true,"d":false}'::jsonb, 'a) Đúng. b) Đúng. c) Đúng. d) Sai.'),
  ('cb5520e6-ae5d-5cb2-9ad8-4cb2279fb8e2'::uuid, '{"a":true,"b":true,"c":false,"d":false}'::jsonb, 'a) Đúng. b) Đúng. c) Sai. d) Sai.'),
  ('6f0a8735-2aaa-584a-a4fa-6595fa399365'::uuid, '{"a":true,"b":true,"c":true,"d":false}'::jsonb, 'a) Đúng. b) Đúng. c) Đúng. d) Sai.'),
  ('b2c571bd-012c-584e-857d-afe3f0ca8bcc'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Khả năng của máy tính thực hiện một số công việc trí tuệ như con người.'),
  ('fdf7b6e7-e016-5484-aef7-6b19d5a2959c'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Kiểu chữ bình thường, màu xanh dương.'),
  ('7be66052-e27a-526a-b046-854526e277dc'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: <b> và <strong>'),
  ('efee1bdf-7dc4-5cc1-a075-9f94d51179cd'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: h1 {background-color: blue;}'),
  ('cdf0c40d-625b-501a-af25-d1a2837a7722'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Đánh giá và đề xuất cải tiến hoạt động của hệ thống mạng.'),
  ('9e65095b-3ba6-54ca-918f-6bc8c26dfe68'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: 2'),
  ('6ad60f01-85df-5e02-86f9-dcfbd81cd573'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: <p>Món ăn bạn yêu thích là:</p> <input type="checkbox"> Cá <input type="checkbox"> Trứng'),
  ('587b86b4-cdb9-52aa-970c-7fdcc1940fa1'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: 1 <= x and x <= 10'),
  ('265fedb7-312b-5b35-b392-7ffd716c51ee'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Xem, nhận xét, chỉnh sửa.'),
  ('79d8f919-4784-58d1-b0db-f97e0bbb762c'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Youtube đề xuất video ngày càng phù hợp sau khi phân tích lịch sử xem.'),
  ('a372e927-641b-5a42-9254-717dc1efb8d7'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Phân tích và phát triển phần mềm.'),
  ('3dd5be98-1b0d-53cf-ade0-8fa818c58b94'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Khó mở rộng kết nối xã hội với nhiều người.'),
  ('54211b9e-06e6-560e-b423-2079119d3fc2'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Kết hợp hình ảnh và âm thanh giúp giao tiếp gần giống khi gặp trực tiếp.'),
  ('4f0c25a8-194a-5357-bef5-e89be192c94b'::uuid, '{"a":true,"b":false,"c":false,"d":true}'::jsonb, 'a) Đúng. b) Sai. c) Sai. d) Đúng.'),
  ('1ce77cc8-23da-51d4-9558-6c6acc6fea82'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Góp ý với quản trị viên nhóm và đề nghị thay đổi hình ảnh.'),
  ('14db18c4-6560-5062-b286-8f59044814ea'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: <input type="email" name="email">'),
  ('73295b70-2c7f-5c39-a642-f5bf01fd2f0c'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Hệ thống điều khiển giao thông thông minh tự điều chỉnh tín hiệu theo lưu lượng xe.'),
  ('1fab102f-f623-5197-8635-bdf4b8a57b4c'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Tự động chỉnh sửa ảnh dựa trên nội dung ảnh.'),
  ('bf059742-88b6-55bb-a2ed-1901a2454aeb'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: <h1>'),
  ('fb91d20e-316f-5e1e-8fc1-7a43d942848d'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Kỹ sư phần cứng.'),
  ('2a30e50a-c5ad-5c21-8569-15a7bee94ea6'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Hệ thống có thể mắc lỗi vì không phản ứng kịp với thay đổi.'),
  ('84a65339-0d70-50c5-b7df-2815af629bef'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Nháy phải chuột thư mục cần chia sẻ/Properties/Advanced Sharing, chọn nhóm hoặc tên người dùng cần chia sẻ, chọn mức phân quyền Change.'),
  ('7a81596f-0fd4-56a9-8e13-93900f39481d'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: HTTP.'),
  ('fe92a381-6fce-5ed2-8f1b-9a4161d5ea3c'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Trang web bên ngoài đã chặn việc nhúng vào iframe bằng chính sách bảo mật.'),
  ('fcaaf3f4-b356-585e-95ac-5acff6087d0c'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Định dạng văn bản gạch chân. 2'),
  ('7457dd9e-f662-5346-b13f-0856eb974ab5'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Giải đáp thắc mắc của khách hàng tự động.'),
  ('612f8ce0-bac8-531c-ac50-9d552472697c'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Truy cập các trang web có giao thức HTTPS.'),
  ('7a876ec5-f23c-5ea0-8c25-7b5b90ae9b0f'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: border cần được khai báo đầy đủ gồm kích thước, kiểu và màu sắc.'),
  ('16f1e423-bc93-569a-9a3b-63e19ecdae1d'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Dùng hình ảnh có sẵn từ Google mà không xin phép hay ghi nguồn.'),
  ('198b3b90-c3d7-5c3a-b726-c87d9656d426'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: #main p { background-color: yellow;}'),
  ('e30de3e5-36ee-5c56-ab9f-4aa80a28445c'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Để đảm bảo mạng luôn hoạt động ổn định và bảo mật.'),
  ('4a404999-0ab1-5949-8a05-f6b5ebcf7944'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Phụ thuộc vào thiết bị và kết nối Internet.'),
  ('a2b4d867-7d5b-55fc-a54a-0a46f6c19a62'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Đặt mã CSS trong một tệp .css riêng biệt và liên kết tệp đó bằng thẻ <link> trong phần <head>.'),
  ('ed2d9790-f9e8-5fd3-b3ca-6160b6198570'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Xây dựng uy tín cá nhân và nhận được sự tôn trọng từ cộng đồng.'),
  ('17fb6dc9-567e-58d9-9a3f-f4b6565d2637'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: <b>'),
  ('66cfd6e7-185d-52ac-b6d2-4b7b5f634343'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Chuyển đổi địa chỉ IP sang tên miền.'),
  ('b4c65527-6cc8-53cb-b805-d9e7147bd682'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: 275'),
  ('e0ca79b0-480a-56d4-b563-ddb9bcb2a70d'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: h1 { color: red; text-transform: uppercase; text-align: center; }'),
  ('2a2421a2-a90f-54f1-b298-e3951b4d031e'::uuid, '{"a":false,"b":false,"c":true,"d":true}'::jsonb, 'a) Sai. b) Sai. c) Đúng. d) Đúng.'),
  ('349890db-192a-5ddb-aaf8-bea6826883cf'::uuid, '{"a":false,"b":true,"c":false,"d":true}'::jsonb, 'a) Sai. b) Đúng. c) Sai. d) Đúng.'),
  ('4fe605cb-b500-5aa2-8ed9-86806c5bf20e'::uuid, '{"a":true,"b":false,"c":false,"d":true}'::jsonb, 'a) Đúng. b) Sai. c) Sai. d) Đúng.'),
  ('4797f250-8e8f-5bbf-9762-9e838e3eecf6'::uuid, '{"a":true,"b":false,"c":true,"d":false}'::jsonb, 'a) Đúng. b) Sai. c) Đúng. d) Sai.'),
  ('b4dcd9f6-c827-5faa-811b-e3c80498ec6b'::uuid, '{"a":false,"b":false,"c":true,"d":true}'::jsonb, 'a) Sai. b) Sai. c) Đúng. d) Đúng.'),
  ('a556278d-4a99-5130-91e2-161df7dd28d8'::uuid, '{"a":false,"b":false,"c":true,"d":true}'::jsonb, 'a) Sai. b) Sai. c) Đúng. d) Đúng.'),
  ('dcf411c9-872c-5b7e-8e0e-1a886cf97c4d'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Đảm bảo sự ổn định và hiệu quả của máy tính cũng như thiết bị liên quan.'),
  ('c4056fa7-a331-582a-aed7-ff044479c2ee'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Máy ATM rút tiền khi nhập đúng mã PIN.'),
  ('ab9d6b3c-53d4-51d1-85f7-7178d348689e'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Loại bỏ hoàn toàn rủi ro về quyền riêng tư.'),
  ('9218f8b1-b69d-5493-9ff5-0e4e2599769d'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Nháy phải chuột máy in cần chia sẻ/Properties/Sharing, chọn nhóm hoặc tên người dùng cần chia sẻ, chọn mức phân quyền Print.'),
  ('e8a5b314-12e1-5f13-8f3c-a2b69153fb94'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Đảm bảo dữ liệu đến đúng thứ tự và không bị mất.'),
  ('5b757e2f-792a-5b35-a134-9eb219bb647c'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Xử lý ảnh và cảm biến.'),
  ('dc51c53a-bb1f-5dd1-a7ee-07878195021f'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: 63'),
  ('d999340c-8cd6-5445-b9d5-dd7a811fccd1'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: spacing không phải là thuộc tính hợp lệ trong CSS. 2'),
  ('88909ca4-14eb-52e9-9f07-383f6790359a'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Định dạng văn bản gạch chân.'),
  ('b566cb8c-6bef-5b63-a6a4-fe5f3589eb54'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: #highlight { color: green; }'),
  ('9ea4570a-01a2-5838-b747-e002e0a0bc4b'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: h2 {color: white; background-color: black; text-align: center;}'),
  ('d91583df-aacf-592f-8fee-c94c46ef7a04'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Tải tranh của họa sĩ nổi tiếng và dùng làm bìa sách cá nhân mà không xin phép.'),
  ('feae34ae-df5c-540a-976c-563e2a4fb722'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Điều khiển máy bay không người lái.'),
  ('9adc3909-c0ae-57c5-9184-ad268b473e81'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: img { border: 2px dashed orange; }'),
  ('ab9656ce-7079-5c02-a43c-0e6a5ecbc6bb'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Bảo vệ dữ liệu nội bộ khỏi tấn công mạng và rò rỉ thông tin.'),
  ('8ed85662-c6b8-5f3e-ae0d-a1195538653e'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Sử dụng thuộc tính style trực tiếp trong các thẻ HTML.'),
  ('47002744-2d87-581c-9d6a-d4d114fb677b'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Telnet.'),
  ('00a37e04-637c-55fa-9aa9-5e0a4db5f1b2'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Giảm nguy cơ bị tấn công nếu một mật khẩu bị lộ.'),
  ('97a39b86-0a35-5d55-b37d-9090ce9541b7'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Trang web bên ngoài không cho phép hiển thị nội dung qua iframe do cấu hình bảo mật máy chủ.'),
  ('756a365f-1222-54b5-b72f-402355c5cb59'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Nhắn tin yêu cầu họ gỡ bỏ ảnh và đồng thời báo cáo vi phạm với nền tảng. 3'),
  ('666322be-007e-5230-befd-e1d6e4883e4b'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Để giảm nguy cơ bị report hoặc block do phát ngôn thiếu tế nhị.'),
  ('7dd8e26d-05a0-5707-8953-5aff50e68bb8'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Nhận lệnh bằng giọng nói và trả lời tự động.'),
  ('041d19a6-2112-5a59-8435-e8cc20bb9d2a'::uuid, '{"a":false,"b":true,"c":true,"d":false}'::jsonb, 'a) Sai. b) Đúng. c) Đúng. d) Sai.'),
  ('08c7e6b1-ec99-5e7f-a70f-50c7e0800594'::uuid, '{"a":false,"b":true,"c":false,"d":true}'::jsonb, 'a) Sai. b) Đúng. c) Sai. d) Đúng.'),
  ('88439848-9439-569f-bd5d-8b137d6691c3'::uuid, '{"a":true,"b":true,"c":true,"d":false}'::jsonb, 'a) Đúng. b) Đúng. c) Đúng. d) Sai.'),
  ('f3fb193b-207c-5b01-977a-20f48ab81189'::uuid, '{"a":false,"b":false,"c":true,"d":true}'::jsonb, 'a) Sai. b) Sai. c) Đúng. d) Đúng.'),
  ('4472fc8d-faf9-5069-bdb0-197e9f831012'::uuid, '{"a":true,"b":false,"c":true,"d":true}'::jsonb, 'a) Đúng. b) Sai. c) Đúng. d) Đúng.')
) AS v(question_id, correct_answer, explanation_md)
JOIN public.questions q ON q.id = v.question_id
ON CONFLICT (question_id) DO NOTHING;

-- Batch 3 (80 câu)
INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
SELECT v.id, t.id, NULL, v.question_type, v.cognitive_level, v.track, v.content_md, v.options, false, true, false
FROM (VALUES
  ('69e5b340-632a-5d5b-9809-586f906801fd'::uuid, '11-F-ICT', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'ict'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 lần 2 – Sở GD&ĐT Thái Nguyên (đề 2)

Cho cơ sở dữ liệu của một bảo tàng nghệ thuật với ba bảng có cấu trúc sau đây:

• KHACHTHAMQUAN (MaKTQ, TenKTQ, NgaySinh): mã khách tham quan, tên khách tham quan, ngày sinh.

• VE (MaVe, MaKTQ, NgayThamQuan): mã vé, mã khách tham quan, ngày tham quan.

• TACPHAM (MaVe, TenTacPham, TheLoai, GiaVe): mã vé, tên tác sản phẩm, thể loại, giá vé. Một số bạn học sinh có ý kiến về việc sử dụng các phần mềm khai thác cơ sở dữ liệu trên như sau:', '[{"key":"a","text":"Phần mềm quản trị cơ sở dữ liệu có thể tính được tổng số tiền bán hàng theo ngày dựa trên bảng VE."},{"key":"b","text":"Phần mềm bảng tính Excel không thể giúp bảo tàng hiển thị số lượng khách tham quan theo từng ngày dưới dạng biểu đồ một cách trực quan."},{"key":"c","text":"Trong phần mềm quản lý cơ sở dữ liệu, để trích xuất danh sách các tác phẩm mà khách tham quan có MaKTQ xác định đã xem, cần thực hiện truy vấn liên kết cả 3 bảng thông tin qua các trường khóa."},{"key":"d","text":"Nếu bảng TACPHAM được lưu trên Excel thì có thể sử dụng hàm SUM để biết được tổng số tiền vé thu được từ tất cả khách tham quan."}]'::jsonb),
  ('6f0ade02-19f6-544f-a375-4cb833a2858b'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Vĩnh Long

Cách khai báo nào sau đây để đặt padding cho một phần tử?', '[{"key":"A","text":"padding: 10px, 20px, 30px, 40px;"},{"key":"B","text":"10px 20px 30px 40px; padding;"},{"key":"C","text":"padding= 18px 20px 30px 40px;"},{"key":"D","text":"padding: 10px 20px 30px 40px;"}]'::jsonb),
  ('8ed2d8c6-53bf-5d7b-875e-4ca4c7c7eb34'::uuid, '12-G', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Vĩnh Long

Chuyên ngành nào sau đây trong ngành công nghệ thông tin có liên quan đến việc quản trị đảm bảo kết nối, truyền thông tin giữa các hệ thống máy tính?', '[{"key":"A","text":"Khoa học máy tính."},{"key":"B","text":"Kỹ thuật đồ họa máy tính."},{"key":"C","text":"Công nghệ phần mềm."},{"key":"D","text":"Kĩ thuật mạng máy tính."}]'::jsonb),
  ('7d9bc437-67e6-51f6-a145-1996b73b2e68'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Vĩnh Long

Bạn Hùng muốn định dạng một khối nội dung đặc biệt trên trang web. Khối này có id="chu-y" và cần hiển thị như sau: màu nền vàng, chữ màu đỏ, nội dung được căn giữa. Khai báo CSS nào sau đây là đúng?', '[{"key":"A","text":"#chu-y {background: yellow; font-color: red; text-align: center;}"},{"key":"B","text":"#chu-y {background-color: yellow; color: red; text-align: center;}"},{"key":"C","text":"chu-y {background-color: yellow; text-align: center;}"},{"key":"D","text":".chby {background-color: yellow; color : red; align: center;}"}]'::jsonb),
  ('833c62e2-f75b-5745-bd95-ffbb9a33e045'::uuid, '12-F', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Vĩnh Long

Trong buổi thực hành thiết kế giao diện web, giáo viên yêu cầu học sinh tạo một khung viền bao quanh đoạn văn bản để làm nổi bật nội dung. Bạn Mai sử dụng đoạn mã CSS sau:

```css
p {border: solid red;}
```

Phương án nào sau đây là kết quả hiển thị của đoạn mã trên?', '[{"key":"A","text":"Viền màu đỏ, kiểu nét liền."},{"key":"B","text":"Không có viền, chỉ có màu chữ đỏ."},{"key":"C","text":"Viền được bo góc và tô màu nền đỏ."},{"key":"D","text":"Viền màu đỏ, kiểu nét đứt."}]'::jsonb),
  ('a42656ad-3722-5672-bb29-0e5328ad563a'::uuid, '12-G', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Vĩnh Long

Trong quá trình tìm hiểu về một ngành nghề trong lĩnh vực công nghệ thông tin, thông tin nào được coi là ưu tiên hàng đầu?', '[{"key":"A","text":"Thống kê số lượng doanh nghiệp đang hoạt động trọng lĩnh vực."},{"key":"B","text":"Danh sách một số chuyên gia nổi bật trong ngành."},{"key":"C","text":"Yêu cầu công việc, kỹ năng cần có và triển vọng nghề nghiệp."},{"key":"D","text":"Mức lương phổ biến của người làm trong ngành."}]'::jsonb),
  ('f66e8172-4612-5e96-aca1-bb3b569ce267'::uuid, '12-G', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Vĩnh Long

Một tổ chức phát hiện hệ thống máy chủ có dấu hiệu bị truy cập trái phép. Trong tình huống này, nhân viên bảo mật cần thực hiện hành động nào sau đây để vừa đảm bảo an toàn thông tin mà vẫn duy trì hoạt động hệ thống?', '[{"key":"A","text":"Tắt toàn bộ hệ thống mạng của tổ chức để tránh thiệt hại thêm."},{"key":"B","text":"Truy tìm người chịu trách nhiệm cấu hình hệ thống gần nhất để quy trách nhiệm."},{"key":"C","text":"Kiểm tra log hệ thống và cô lập các điểm truy cập nghi ngờ để ngăn chặn sự lây lan."},{"key":"D","text":"Gửi email thông báo cho toàn bộ nhân viên về sự cố để họ tránh sử dụng thiết bị."}]'::jsonb),
  ('bc5bea55-9a90-52bb-87e9-7c59e898ea4f'::uuid, '12-G', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Vĩnh Long

Phương án nào sau đây nêu đúng nhiệm vụ chính của kĩ thuật viên công nghệ thông tin?', '[{"key":"A","text":"Thiết kế phần mềm."},{"key":"B","text":"Cài đặt, bảo trì phần cứng."},{"key":"C","text":"Xử lí hình ảnh."},{"key":"D","text":"Phân tích dữ liệu tài chính."}]'::jsonb),
  ('37e88f96-9ac4-551e-9e9f-e5aa250299a4'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Vĩnh Long

Muốn hiển thị nội dung văn bản của thẻ <p> với phông chữ Times New Roman, chữ đậm, và kích thước 18px. Khai báo CSS nào sau đây là phù hợp?', '[{"key":"A","text":"p {font: Times New Roman; font-size: 18px; font-weight: bold;}"},{"key":"B","text":"p {font-type: Times New Roman; font-size: 18px; bold;}"},{"key":"C","text":"p {text-font: Times New Roman; font-size: 18px; font-weight: bold;}"},{"key":"D","text":"p {font-family: Times New Roman; font-size: 18px; font-weight: bold;}"}]'::jsonb),
  ('aa135a7b-23a9-5fab-a198-41de96656e25'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Vĩnh Long

Thuộc tính CSS nào sau đây được sử dụng để thiết lập khoảng cách giữa nội dung và đường viền trong khung?', '[{"key":"A","text":"padding"},{"key":"B","text":"border"},{"key":"C","text":"width"},{"key":"D","text":"margin"}]'::jsonb),
  ('0499b72a-4cdc-5987-85af-78ce19430158'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Vĩnh Long

Thuộc tính CSS nào sau đây dùng để định dạng chữ nghiêng cho đoạn văn bản?', '[{"key":"A","text":"font-size"},{"key":"B","text":"font-weight"},{"key":"C","text":"text-align"},{"key":"D","text":"font-style"}]'::jsonb),
  ('dd4e4b7a-7848-5251-8bb6-dbaac262ab15'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Vĩnh Long

Phương án nào sau đây mô tả không chính xác về ứng dụng của công nghệ thông tin trong các lĩnh vực khác nhau của đời sống?', '[{"key":"A","text":"Trong lĩnh vực y tế, các hệ thống thông tin y tế điện tử có thể lưu trữ và chia sẻ thông tin bệnh án của bệnh nhân giữa các cơ sở y tế khác nhau."},{"key":"B","text":"Trong lĩnh vực giáo dục, việc sử dụng phần mềm quản lí lớp học giúp giáo viên theo dõi kết quả học tập của học sinh một cách hiệu quả."},{"key":"C","text":"Trong lĩnh vực tài chính, việc sử dụng tiền mặt để thanh toán hoàn toàn không được ghi nhận trên các hệ thống kế toán điện tử."},{"key":"D","text":"Trong lĩnh vực sản xuất, các hệ thống tự động hoá bằng các cảm biến giúp tối ưu hoá quy trình sản xuất và giảm thiểu lỗi do con người."}]'::jsonb),
  ('0adb78f4-0121-57a8-82bc-38505f52f88e'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Vĩnh Long

Trong CSS, thuộc tính nào dưới đây dùng để thay đổi phông chữ của một phần tử?', '[{"key":"A","text":"font-color"},{"key":"B","text":"font-size"},{"key":"C","text":"text-font"},{"key":"D","text":"font-family"}]'::jsonb),
  ('f4c8fb45-05d6-5016-b868-a7e18f3657be'::uuid, '12-G', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Vĩnh Long

Tại một trường học, nhiều máy tính trong phòng thực hành thường xuyên gặp sự cố như không khởi động được, lỗi phần mềm, hoặc cần nâng cấp linh kiện. Ban giám hiệu muốn đảm bảo các thiết bị luôn sẵn sáng phục vụ giảng dạy. Nhôm nghề nào sau đây phù hợp nhất với nhu cầu tuyển dụng để xử lý các tình huống trên?', '[{"key":"A","text":"Quản trị mạng."},{"key":"B","text":"Sửa chữa và bảo trì máy tính."},{"key":"C","text":"Bảo mật hệ thống thông tin."},{"key":"D","text":"Phát triển phần mềm."}]'::jsonb),
  ('ab23a1d0-6bae-560b-9857-7845c18cd2b6'::uuid, '12-G', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Vĩnh Long

Công việc nào sau đây thuộc trách nhiệm của người làm nghề sửa chữa và bảo trì máy tính?', '[{"key":"A","text":"Lập trình để phát triển phần mềm quản lí nhân sự cho tổ chức."},{"key":"B","text":"Xác định nguyên nhân gây ra lỗi do một linh kiện trong máy tính bị hỏng."},{"key":"C","text":"Thiết lập hệ thống bảo mật cho tổ chức."},{"key":"D","text":"Theo dõi và giám sát các thao tác truy cập trái phép vào dữ liệu của tổ chức."}]'::jsonb),
  ('988d6f19-0c5d-5eab-97c1-d35a9d5f9367'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Vĩnh Long

Phát biểu nào sau đây mô tả đúng về thứ tự ưu tiên khi nhiều quy tắc CSS cùng áp dụng cho một phần tử?', '[{"key":"A","text":"Bộ chọn id có mức ưu tiên thấp hơn bộ chọn thẻ."},{"key":"B","text":"Bộ chọn class có mức ưu tiên cao hơn inline style."},{"key":"C","text":"Inline style được ưu tiên hơn cả id và class."},{"key":"D","text":"Mọi quy tắc CSS đều có mức ưu tiên như nhau."}]'::jsonb),
  ('0a4200fe-3145-5688-b008-e1d5ba517428'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Vĩnh Long

Để hiển thị đoạn văn trong thẻ <p> có màu chữ trắng, màu nền đỏ và văn bản được căn giữa, cách khai báo CSS nào sau đây là đúng?', '[{"key":"A","text":"p { text-align: center; font-color: white; background-color: red; }"},{"key":"B","text":"p { background-color: red; font-color: white; align: center; }"},{"key":"C","text":"p { background: red; color: white; text-align: center; }"},{"key":"D","text":"p { background-color: red; color: white; text-align: center; }"}]'::jsonb),
  ('6cdd7d1b-583e-5d04-9b88-b9870a57dc7e'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Vĩnh Long

Vùng chọn nào sau đây dùng để định kiểu cho một phần tử duy nhất trong trang web?', '[{"key":"A","text":"element"},{"key":"B","text":"tag"},{"key":"C","text":"it"},{"key":"D","text":"class"}]'::jsonb),
  ('b6af8e83-f978-5153-8cd6-75437b950588'::uuid, '12-G', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Vĩnh Long

Phát biểu nào sau đây đúng ứng với nhiệm vụ bảo mật hệ thống thông tin?', '[{"key":"A","text":"Phát hiện và ngăn chặn các cuộc tấn công mạng."},{"key":"B","text":"Xử lí khắc phục lỗi hệ điều hành."},{"key":"C","text":"Chủ yếu là xử lý văn bản và lập bảng tính."},{"key":"D","text":"Không liên quan đến việc phát hiện lỗ hổng bảo mật."}]'::jsonb),
  ('8e6fd631-8cef-5d64-a820-45310a7dd2c4'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Vĩnh Long

Phát biểu nào sau đây mô tả đúng vai trò của thuộc tính font-size trong CSS?', '[{"key":"A","text":"Điều chỉnh khoảng cách giữa các ký tự."},{"key":"B","text":"Tạo hiệu ứng đổ bóng cho văn bản."},{"key":"C","text":"Thiết lập kích thước phông chữ hiển thị."},{"key":"D","text":"Thay đổi độ đậm của văn bản."}]'::jsonb),
  ('1f7dedb0-10dd-5371-aad7-d9fe93cfcda4'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Vĩnh Long

Trong CSS, thuộc tỉnh nào sau đây được sử dụng để thay đổi màu chữ?', '[{"key":"A","text":"text-color"},{"key":"B","text":"font-color"},{"key":"C","text":"color"},{"key":"D","text":"background-color"}]'::jsonb),
  ('7a66cad4-43d7-58ed-b14a-eebd2989470f'::uuid, '12-G', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Vĩnh Long

Yếu tố nào sau đây góp phần làm tăng nhu cầu nhân lực trong lĩnh vực Phân tích dữ liệu?', '[{"key":"A","text":"Khối lượng dữ liệu phát sinh ngày càng nhiều từ các nguồn khác nhau."},{"key":"B","text":"Công việc phân tích dữ liệu không đòi hỏi chuyên môn sâu."},{"key":"C","text":"Việc sử dụng bảng tính và biểu đồ đang dẫn giảm trong doanh nghiệp."},{"key":"D","text":"Các công cụ văn phòng thông thường đã đủ thay thế cho công việc phân tích dữ liệu."}]'::jsonb),
  ('6000ad2e-d33c-5d8f-8d26-3990e6894a05'::uuid, '12-G', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Vĩnh Long

Phát biểu nào sau đây đúng với vai trò của công nghệ thông tin trong đời sống hiện đại?', '[{"key":"A","text":"Có thể được ứng dụng trong y tế, giáo dục, sản xuất và tài chính."},{"key":"B","text":"Chỉ được sử dụng trong lĩnh vực phần mềm máy tính."},{"key":"C","text":"Chủ yếu phục vụ cho giải trí cá nhân."},{"key":"D","text":"Không liên quan đến các ngành nghề ngoài lĩnh vực công nghệ."}]'::jsonb),
  ('b1f394df-a7f7-5827-8900-8ed5a889fcea'::uuid, '12-G', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Vĩnh Long

Nghề sửa chữa và bảo trì máy tính thường yêu cầu người lao động có kiến thức hoặc kĩ năng nào sau đây?', '[{"key":"A","text":"Thực hiện bảo trì định kì và thay thế linh kiện phần cứng."},{"key":"B","text":"Phân tích dữ liệu lớn và tối ưu hóa mạng doanh nghiệp."},{"key":"C","text":"Thiết kế giao diện người dùng cho phần mềm."},{"key":"D","text":"Lập trình ứng dụng và phát triển phần mềm mới."}]'::jsonb),
  ('12a9a9be-509d-53a4-88a8-327f7b91bc61'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Vĩnh Long

Bạn Minh muốn định dạng tất cả đoạn văn thuộc nhóm thông báo có nền vàng và chữ màu đỏ. Các đoạn văn này có gán class là "thong-bao". Khai báo CSS nào sau đây đúng?', '[{"key":"A","text":"#thong-bao {background-color: yellow; color: red;}"},{"key":"B","text":"thong-bao {background: yellow; color: red;}"},{"key":"C","text":"p.thong-bao {background: yellow; text-color: red;}"},{"key":"D","text":".thong-bao {background-color: yellow; color: red;}"}]'::jsonb),
  ('87037ab1-03cd-5227-b8ec-6a358e2f22f8'::uuid, '12-G', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Vĩnh Long

Trong một buổi sinh hoạt hướng nghiệp tại lớp 12A2, hai bạn Minh và Hưng đang trao đổi với nhau về các lựa chọn nghề nghiệp sau tốt nghiệp THPT. Minh chia sẻ rằng bạn rất quan tâm đến nghề sửa chữa và bảo trì máy tính, vì thấy công việc này phù hợp với sở thích kỹ thuật, thực hành nhiều và dễ học thông qua các khóa đào tạo ngắn hạn. Hưng đồng tình rằng đây là một nghề thiết thực, nhưng cũng đặt ra một số ý kiến sau đây:', '[{"key":"a","text":"Nghề sửa chữa và bảo trì máy tính chỉ tuyển dụng người đã tốt nghiệp đại học ngành công nghệ thông tin."},{"key":"b","text":"Người làm nghề sửa chữa máy tính chỉ cần biết tháo lắp phần cứng, không cần biết về phần mềm."},{"key":"c","text":"Việc tuân thủ an toàn điện và trách nhiệm bảo mật dữ liệu người dùng là yêu cầu quan trọng của nghề sửa chữa máy tính."},{"key":"d","text":"Người sửa chữa và bảo trì cần ghi lại lịch sử sửa chữa để tiện theo dõi trong quá trình bảo trì sau này."}]'::jsonb),
  ('bea2fea0-36e8-5bf9-b889-adf3e23d821c'::uuid, '12-F', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Vĩnh Long

Trong giờ thực hành tạo giao diện bằng CSS nội tuyến, giáo viên đưa ra đoạn mã sau để minh họa cách thay đổi định dạng hiển thị của đoạn văn bản:

```html
<p style=" color: red; background-color: yellow; padding: 10px; font-size:
    18px; font-weight: bold; text-align: center;"> Học đi đôi với hành. </p>
```

Dưới đây là một số nhận định của học sinh.', '[{"key":"a","text":"Giá trị text-align: center; giúp nội dung trong thẻ <p> được căn giữa theo chiều ngang."},{"key":"b","text":"Nếu muốn đổi đoạn văn bản sang màu xanh dương và nền trắng, học sinh có thể thay color: red; thành color: blue; và background-color: yellow; thành background-color: white;"},{"key":"c","text":"Thuộc tính background-color trong đoạn mã trên sẽ làm nền của trang web chuyển sang màu vàng."},{"key":"d","text":"Thuộc tính color được dùng để thiết lập màu chữ."}]'::jsonb),
  ('a9a6d844-7146-5b65-8414-b16b5dbfa8ef'::uuid, '12-F', 'true_false_group'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Vĩnh Long

Bạn An đang thiết kế một trang web và muốn tạo một khung hình chữ nhật bao quanh một tiêu đề. An sử dụng đoạn mã CSS sau để định dạng cho thẻ tiêu đề <h1>:

```css
h1 {border: 5px solid blue; padding: 20px; margin: 20px;}
```

Dựa vào đoạn mã trên, một số bạn học sinh đưa ra các nhận định sau:', '[{"key":"a","text":"Nếu muốn loại bỏ khoảng cách giữa thẻ <h1> và các phần tử khác ở phía trên và dưới có thể sử dụng\n\n```css\nmargin-top: 0px; margin-bottom: 0px;\n```"},{"key":"b","text":"Khoảng cách từ đường viền ngoài của khung đến các phần tử xung quanh là 20px."},{"key":"c","text":"Đường viền màu xanh dày 2px sẽ bao quanh nội dung trong thẻ <h1>."},{"key":"d","text":"Nếu muốn tăng khoảng cách giữa nội dung bên trong và đường viền từ 20px lên 40px, chỉ cần thay đổi giá trị margin thành 40px."}]'::jsonb),
  ('abc2107a-a579-5187-ae9d-b7b1e2718557'::uuid, '12-F-ICT', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'ict'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Vĩnh Long

Câu lạc bộ Nghệ thuật trường em thiết kế website để quảng bá thông tin về các hoạt động của câu lạc bộ. Website có các nội dung như giới thiệu về mục tiêu hoạt động, ban điều hành và các thành viên, các sự kiện tổ chức theo từng năm học và các hoạt động khác. Phần tiêu đề có ảnh nền, logo và tiêu đề lớn là tên câu lạc bộ và slogan. Ở trang chủ, tại nút lệnh "Các sự kiện" có chứa các - liên kết đến các mục con tương ứng với các năm học, biết số mục con nhiều hơn 5. Sau đây là một số nhận xét về website trên:', '[{"key":"a","text":"Tại trang web giới thiệu ban điều hành không liên kết đến trang Facebook cá nhân được vì phần mềm không có tính năng chèn liên kết đến Facebook."},{"key":"b","text":"Để tạo liên kết từ trang chủ đến các trang nội dung tương ứng với các năm học, trước hết cần tạo các trang nội dung này sau đó mới tạo liên kết."},{"key":"c","text":"Từ website của trường có thể đặt được liên kết đến trang chủ website của câu lạc bộ."},{"key":"d","text":"Phần tiêu đề có thể được tạo bởi công cụ có sẵn của các phần mềm tạo website miễn phí."}]'::jsonb),
  ('0c349abb-c63a-5df6-ba31-8001d3501008'::uuid, '12-F-CS', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'cs'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Vĩnh Long

Trong tiết học về trí tuệ nhân tạo, giáo viên giới thiệu về học máy và minh họa bằng ví dụ thực tế về lọc thư rác, vẫ nhận dạng hình ảnh. Biết rằng học máy là cách để máy tính học từ dữ liệu và tự đưa ra dự đoán thay vì cần lập trình từng bước cụ thể. Sau buổi học, nhóm bạn trong lớp có một số nhận định như sau:', '[{"key":"a","text":"Quá trình huấn luyện mô hình học có giám sát, dữ liệu không cần thiết phải gán nhãn."},{"key":"b","text":"Khi sử dụng học không giám sát, mô hình có thể phân nhóm các dữ liệu mà không cần biết trước các nhãn."},{"key":"c","text":"Việc đánh giá mô hình học máy là không cần thiết nếu mô hình đã học tốt trên dữ liệu huấn luyện."},{"key":"d","text":"Học máy giúp máy tính nhận dạng hình ảnh hoặc phân loại thư điện tử mà không cần lập trình rõ ràng từng đặc điểm."}]'::jsonb),
  ('e8ed0914-f095-519f-a59b-ac607db2361b'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT An Giang

Thiết bị nào sau đây có chức năng chuyển đổi tín hiệu tương tự thành tín hiệu số và ngược lại?', '[{"key":"A","text":"Access Point."},{"key":"B","text":"Switch."},{"key":"C","text":"Modem."},{"key":"D","text":"Laptop."}]'::jsonb),
  ('2f42075f-f8fb-520e-ab2e-8e39eef207aa'::uuid, '12-B', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT An Giang

Máy tính đã kết nối vào máy in được chia sẻ qua mạng nội bộ nhưng không thực hiện in được. Hãy chọn nguyên nhân phổ biến nhất?', '[{"key":"A","text":"Máy in không được kết nối Internet."},{"key":"B","text":"Máy tính chưa kết nối Internet."},{"key":"C","text":"Máy tính đặt xa máy in."},{"key":"D","text":"Chưa cài đặt trình điều khiển máy in."}]'::jsonb),
  ('aabc76d7-dbb0-585e-91ff-bcacbb67c4b0'::uuid, '12-D', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT An Giang

Nếu chứng kiến một đoạn video “cắt ghép” làm sai lệch phát ngôn của một người nổi tiếng, hành động nào sau đây là phù hợp nhất?', '[{"key":"A","text":"Chia sẻ để cảnh báo mọi người."},{"key":"B","text":"Báo cáo vi phạm và không lan truyền thêm."},{"key":"C","text":"Đưa ra bình luận châm biếm."},{"key":"D","text":"Tải về để lưu giữ và sử dụng khi cần."}]'::jsonb),
  ('d7446280-b542-5d91-b62c-105e1147436a'::uuid, '12-F', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT An Giang

Trong thiết kế giao diện web, tại sao nên sử dụng thuộc tính id làm điểm liên kết nội trang thay vì class?', '[{"key":"A","text":"Vì class không được hỗ trợ trong href."},{"key":"B","text":"Vì id là duy nhất trong trang."},{"key":"C","text":"Vì id luôn nằm ở cuối trang."},{"key":"D","text":"Vì class gây lỗi khi mở trên di động."}]'::jsonb),
  ('48ad6897-0266-56b0-bc84-f0c26c8a2957'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT An Giang

Phương án nào sau đây là hướng tiếp cận để phát triển trí tuệ nhân tạo?', '[{"key":"A","text":"Đảm bảo tính bảo mật dữ liệu."},{"key":"B","text":"Tối ưu hóa độ trễ xử lý."},{"key":"C","text":"Tập hợp dữ liệu huấn luyện."},{"key":"D","text":"Chi phí thiết bị phần cứng cao."}]'::jsonb),
  ('12c7e59a-0f4e-51cf-ba59-62ef95284ee3'::uuid, '12-A', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT An Giang

Phương án nào sau đây KHÔNG phải là chức năng của trợ lý ảo?', '[{"key":"A","text":"Đặt báo thức."},{"key":"B","text":"Điều khiển thiết bị bằng giọng nói."},{"key":"C","text":"Soạn thảo văn bản bằng giọng nói."},{"key":"D","text":"Xác thực hai bước khi đăng nhập."}]'::jsonb),
  ('e985c96f-496b-5bae-adf4-f8244cfd6c3b'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT An Giang

Thiết bị router trong mạng máy tính có chức năng chính nào sau đây?', '[{"key":"A","text":"Mở rộng vùng phủ sóng Wi-Fi."},{"key":"B","text":"Chuyển tín hiệu số sang tín hiệu tương tự."},{"key":"C","text":"Ngăn chặn virus và phần mềm độc hại."},{"key":"D","text":"Cấp phát địa chỉ IP và định tuyến mạng."}]'::jsonb),
  ('00bd2228-8910-54b2-87f2-95dc6ff44442'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT An Giang

Khẳng định nào sau đây đúng về chức năng mạng của hệ điều hành?', '[{"key":"A","text":"Trao đổi dữ liệu qua mạng."},{"key":"B","text":"Kiểm soát việc thực thi ứng dụng."},{"key":"C","text":"Quản lý bộ nhớ máy tính."},{"key":"D","text":"Kiểm soát hiệu suất hệ thống."}]'::jsonb),
  ('33e35823-9a32-594d-afab-a0f58561123a'::uuid, '12-D', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT An Giang

Người tham gia môi trường mạng phải thực hiện những quy định nào sau đây?', '[{"key":"A","text":"Phải thường xuyên chia sẻ thông tin."},{"key":"B","text":"Phải thường xuyên cập nhật hệ thống."},{"key":"C","text":"Phải tuân thủ pháp luật."},{"key":"D","text":"Phải đảm bảo quyền lợi cá nhân."}]'::jsonb),
  ('ca1bddcf-f778-5e51-952e-087dfbe78e5c'::uuid, '12-D', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT An Giang

Khi giao tiếp trên môi trường mạng, việc gây hiểu nhầm thường xuất phát từ yếu tố nào sau đây?', '[{"key":"A","text":"Thiếu ngữ cảnh giao tiếp."},{"key":"B","text":"Không nghe được giọng nói."},{"key":"C","text":"Biểu tượng cảm xúc chưa đầy đủ."},{"key":"D","text":"Hình ảnh không chân thật."}]'::jsonb),
  ('425c4751-b512-520f-8b96-a2249bfcc983'::uuid, '12-F', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT An Giang

Đâu là cách dùng đúng mẫu định dạng CSS cho một thẻ p có id="tieude", cú pháp khai báo nào sau đây là đúng?', '[{"key":"A","text":"#tieude p {}"},{"key":"B","text":".tieude p {}"},{"key":"C","text":"tieude p {}"},{"key":"D","text":"id.tieude {}"}]'::jsonb),
  ('3d66f6b1-9595-5e9f-a0e6-4d8a665173fc'::uuid, '12-G', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT An Giang

Phương án nào sau đây mô tả đúng vai trò của chuyên viên tin học trong doanh nghiệp?', '[{"key":"A","text":"Vận hành thiết bị sản xuất."},{"key":"B","text":"Quản lý các thiết bị kiểm soát nội bộ."},{"key":"C","text":"Xử lý dữ liệu và thông tin."},{"key":"D","text":"Thi công, lắp đặt thiết bị."}]'::jsonb),
  ('60629398-0c24-5ab1-a507-df20e558fd3b'::uuid, '12-F', 'true_false_group'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT An Giang

Nam đã viết một đoạn mã CSS để định dạng văn bản cho trang web của lớp như sau:

```html
<style>
  .doan1 {color:red; font-size: 20px;}
  #doan2 {color:green; font-size:150%;} </style>
```

Một số bạn trong lớp, sau khi xem đoạn mã của Nam đã đưa ra các phát biểu sau:', '[{"key":"a","text":"Thuộc tính color trong định nghĩa CSS để định dạng màu chữ."},{"key":"b","text":"Có chữ được định nghĩa trong lớp doan1 là màu nâu có chữ mặc định của trình duyệt web."},{"key":"c","text":"Nếu phần tử cha gọi lớp doan1 và phần tử con gọi id doan2 thì cỡ chữ phần tử con là 20px."},{"key":"d","text":"Nếu phần tử cha gọi id doan2 và phần tử con gọi lớp doan1 thì cỡ chữ văn bản thuộc phần tử con không đổi so với phần tử cha ban đầu."}]'::jsonb),
  ('051e5d6b-8002-5b59-a7fe-3762135e370d'::uuid, '12-F-ICT', 'true_false_group'::public.question_type, 'van_dung'::public.cognitive_level, 'ict'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT An Giang

Một nhóm học sinh đang sử dụng phần mềm thiết kế biểu mẫu đăng ký tham gia “Ngày hội Công nghệ” trên trang web của trường. Biểu mẫu cần thu thập các thông tin: Họ tên, Ngày sinh, Lớp, Các hoạt động muốn tham gia, Số điện thoại liên hệ. Giả sử các loại thành phần để nhập liệu như textbox, checkbox, date… phần mềm sử dụng đều có hỗ trợ. Nhóm học sinh đã đưa ra các phát biểu sau:', '[{"key":"a","text":"Trường Họ tên nên sử dụng ô văn bản (textbox)."},{"key":"b","text":"Trường Các hoạt động muốn tham gia có thể dùng hộp kiểm (checkbox) để học sinh được chọn nhiều hoạt động trong một biểu mẫu."},{"key":"c","text":"Trường Số điện thoại liên hệ nếu sử dụng ô văn bản (textbox) mà không sử dụng các công thức kiểm tra kiểu dữ liệu nhập vào khi người dùng nhập chữ cái sẽ bị báo lỗi."},{"key":"d","text":"Trường Ngày sinh có thể sử dụng điều khiển kiểu date để người dùng chọn từ lịch có sẵn; hoặc có thể dùng textbox để nhập trực tiếp chuỗi ngày và nhờ cách lọc dữ liệu hợp lệ từ hệ thống xử lý dữ liệu kết quả."}]'::jsonb),
  ('9d3708f4-4983-59ea-b90a-7bc4de8fa1c9'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 lần 2 – Sở GD&ĐT Bắc Giang

Thiết bị nào sau đây có chức năng chính là kết nối các máy tính trong mạng cục bộ (LAN)thông qua cáp mạng?', '[{"key":"A","text":"Access Point."},{"key":"B","text":"Loa Bluetooth."},{"key":"C","text":"Switch."},{"key":"D","text":"Modem."}]'::jsonb),
  ('80712319-5ab0-5bde-b3d1-1ca00ad05f4d'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 lần 2 – Sở GD&ĐT Bắc Giang

Cho đoạn mã HTML sau:

```html
<input type="radio" name="GT" value="nam"> Nam
<input type="radio" name="GT" value="nu"> Nữ
```

Phát biểu nào sau đây mô tả đúng về cách hoạt động của đoạn mã trên?', '[{"key":"A","text":"Tạo ra ô chọn cho phép chọn đồng thời cả hai giá trị \"Nam\" và \"Nữ\"."},{"key":"B","text":"Tạo ra ô chọn nhưng không hoạt động vì thiếu thuộc tính id."},{"key":"C","text":"Tạo ra ô chọn khi chọn \"Nam\", \"Nữ\" sẽ tự động được chọn theo."},{"key":"D","text":"Tạo ra ô chọn chỉ cho phép chọn một trong hai giá trị \"Nam\" hoặc \"Nữ\"."}]'::jsonb),
  ('64d8e62f-c095-59cf-a3f7-b674ab0a1f7e'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 lần 2 – Sở GD&ĐT Bắc Giang

Cho bộ chọn được khai báo trong phần <style> của một trang web như sau:

```css
# main { background-color: lightgray; padding: 10px; }
```

Phương án nào sau đây nêu đúng phạm vi áp dụng của bộ chọn trên đối với các phần tử trong trang web?', '[{"key":"A","text":"Áp dụng cho tất cả các phần tử trong trang web."},{"key":"B","text":"Tất cả các phần tử có id là \"main\"."},{"key":"C","text":"Tất cả các phần tử có class là \"main\"."},{"key":"D","text":"Chỉ áp dụng cho thẻ <div> có id là \"main\"."}]'::jsonb),
  ('97f4be8b-bd9e-51c2-a4e1-86cadcc97874'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 lần 2 – Sở GD&ĐT Bắc Giang

Để chèn một bức ảnh có tên MauSon.jpg trong cùng thư mục vào trang web của lớp 12A, đoạn mã html nào sau đây là đúng?', '[{"key":"A","text":"<scr img=\"MauSon.jpg\" alt=\"Hình ảnh Mẫu Sơn\">"},{"key":"B","text":"<img src= MauSon.jpg alt= Hình ảnh Mẫu Sơn>"},{"key":"C","text":"<img src=\"MauSon.jpg\" alt=\"Hình ảnh Mẫu Sơn\">"},{"key":"D","text":"<scr MauSon.jpg alt=\"Hình ảnh Mẫu Sơn\">"}]'::jsonb),
  ('ed0c2a74-d6a1-50a3-bbab-b0345d417c15'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 lần 2 – Sở GD&ĐT Bắc Giang

Cần định dạng cho tất cả thẻ đoạn văn bản <p> trong một trang web có các đặc điểm sau:

- Màu nền của khung bao quanh đoạn văn bản là màu đỏ

- Khoảng cách giữa hộp bao quanh đoạn văn bản và các phần tử xung quanh là 40px. Đoạn mã CSS nào sau đây phù hợp nhất để thực hiện công việc trên?', '[{"key":"A","text":"p {background-color: green; margin: 40px;}"},{"key":"B","text":"p {background-color green; padding: 40px;}"},{"key":"C","text":"p {background-color: red; padding: 40px;}"},{"key":"D","text":"p {background-color: red; margin: 40px;}"}]'::jsonb),
  ('0f9acef1-7d1c-5605-981b-dfc166ebd7c0'::uuid, '12-F', 'true_false_group'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 lần 2 – Sở GD&ĐT Bắc Giang

Bạn H muốn tạo một biểu mẫu đăng ký trên trang web chia sẻ tài liệu của mình. Bạn đã nhập một khai báo CSS và một đoạn code HTML như sau:

```html
<style>
  label {color: blue;}
  input {background-color: beige;
         font-size: 16px; }
  button {background-color: yellow;
          border-radius: 5px;}
</style>
<form>
  <label for="ht"> Họ và tên:</label>
  <input type="text" id="ht"
    placeholder="Nhập họ và tên"> <br>
  <label for="email"> Email:</label>
  <input type="email" id="email"
    placeholder="Nhập địa chỉ email"><br>
  <button type="submit">Gửi thông tin</button>
</form>
```

Dưới dây là một số nhận định về cách trình duyệt web sẽ hiển thị đoạn code HTML trên. Theo em nhận định nào đúng, nhận định nào sai?', '[{"key":"a","text":"Ô nhập liệu có nền màu beige và chữ kích thước 16px."},{"key":"b","text":"Văn bản trong nhãn \"Họ và tên:\" có màu xanh."},{"key":"c","text":"Nếu thêm khai báo form {background-color: lightgray;} thì nền của toàn bộ biểu mẫu và các đối tượng sẽ chuyển sang màu xám nhạt."},{"key":"d","text":"Nút \"Gửi thông tin\" có nền màu vàng và viền không bo tròn."}]'::jsonb),
  ('5007778c-6a51-542f-9e43-dc08a9a903f6'::uuid, '12-B', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 lần 2 – Sở GD&ĐT Bắc Giang

Mạng LAN (Local Area Network) thường có từ hai đến vài trăm máy trạm, hoạt động trong phạm vi một tòa nhà, một gia đình hoặc một cơ quan cỡ nhỏ. Mạng này còn được gọi là mạng cục bộ hoặc mạng nội bộ. Mạng MAN (Metropolitan Area Network) là loại mạng có số lượng máy trạm và phạm vi hoạt động lớn hơn so với mạng LAN. Ban đầu, mạng LAN sử dụng cáp mạng, nhưng hiện nay công nghệ mạng Wi-Fi cho phép các máy trạm kết nối không dây, giúp việc trao đổi dữ liệu trở nên thuận tiện và dễ dàng hơn. Sau khi đọc thông tin trên, một số bạn học sinh đưa ra các nhận định sau đây. Theo em, nhận định nào là đúng và nhận định nào là sai?', '[{"key":"a","text":"Mạng Wi-Fi ra đời sau, trước khi có Wi-Fi, các máy trạm phải kết nối với nhau bằng cáp mạng."},{"key":"b","text":"Mạng MAN là loại mạng có số lượng máy trạm nhỏ hơn mạng LAN."},{"key":"c","text":"Mạng LAN còn được gọi là mạng cục bộ hoặc mạng nội bộ."},{"key":"d","text":"Một trường THPT có khoảng 50 máy cá nhân kết nối mạng với nhau để học sinh thực hành và giáo viên truy cập Internet. Mạng nội bộ của trường đó thuộc loại mạng MAN."}]'::jsonb),
  ('87c82f77-2289-5382-acdc-e23b5df0e2a0'::uuid, '11-F-CS', 'true_false_group'::public.question_type, 'van_dung'::public.cognitive_level, 'cs'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 lần 2 – Sở GD&ĐT Bắc Giang

Cho dãy số 1, 3, 4, 6, 7, 11, 15, 18, 20, 25 và một khoá k là một số nguyên nhập từ bàn phím. Gọi vị trí đầu của dãy là “Đầu”, vị trí cuối của dãy là “Cuối”, theo thuật toán “tìm kiếm nhị phân”. Theo em, các phát biểu dưới đây là đúng hay sai?', '[{"key":"a","text":"Thuật toán bắt đầu bằng cách chia dãy thành hai phần bằng nhau, sau đó tìm kiếm trong mỗi phần một cách tuần tự."},{"key":"b","text":"Thuật toán tìm kiếm nhị phân chỉ áp dụng với dãy số đã được sắp xếp."},{"key":"c","text":"Với k = 3, thuật toán sẽ tìm thấy sau 2 bước lặp."},{"key":"d","text":"Đầu bằng 1, Cuối bằng 15."}]'::jsonb),
  ('4603f453-efdf-5459-961e-e04ba0247021'::uuid, '12-F-CS', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'cs'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 lần 2 – Sở GD&ĐT Bắc Giang

Dữ liệu lớn là tập hợp dữ liệu khổng lồ, đa dạng và phức tạp mà các công cụ xử lí dữ liệu truyền thống không thể quản lý. Việc phân tích và khai thác dữ liệu lớn mang lại giá trị to lớn cho doanh nghiệp và xã hội, giúp giải quyết các vấn đề phức tạp. Dưới đây là một số phát biểu liên quan đến dữ liệu lớn. Theo em, các phát biểu dưới đây là đúng hay sai?', '[{"key":"a","text":"Dữ liệu lớn không thể áp dụng trong lĩnh vực giáo dục vì các dữ liệu liên quan đến học sinh và sinh viên không có giá trị phân tích."},{"key":"b","text":"Dữ liệu lớn có thể được sử dụng để phân tích các cuộc trò chuyện trên mạng xã hội và dự đoán các xu hướng xã hội hoặc phản ứng của công chúng đối với các sự kiện quan trọng."},{"key":"c","text":"Một trong những thách thức lớn nhất của việc xử lý dữ liệu lớn là đảm bảo tính bảo mật và quyền riêng tư của dữ liệu."},{"key":"d","text":"Dữ liệu lớn chỉ bao gồm dữ liệu có cấu trúc, như các bảng dữ liệu trong cơ sở dữ liệu quan hệ."}]'::jsonb),
  ('3140734c-b9d5-5619-8e65-486351dd725c'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát chất lượng lớp 12 lần 1 (2025–2026) – Sở GD&ĐT Bắc Ninh

Cho quy trình thực hiện chia sẻ thư mục trong mạng LAN như sau:

Bước 1: Bật tính năng chia sẻ thư mục trên máy tính muốn chia sẻ. Bước 2: Chọn thư mục muốn chia sẻ. Bước 3:

Bước 4: Chia sẻ thư mục. Đáp án nào sau đây phù hợp để điền vào bước 3?', '[{"key":"A","text":"Kết nối máy tính với Access Point."},{"key":"B","text":"Mở File Explorer trên máy tính."},{"key":"C","text":"Thiết lập quyền truy cập cho người dùng."},{"key":"D","text":"Cài đặt driver máy in trên máy tính."}]'::jsonb),
  ('8e198435-36c3-52d2-8626-dabed43a53c9'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát chất lượng lớp 12 lần 1 (2025–2026) – Sở GD&ĐT Bắc Ninh

Để tạo ra một hộp nhập liệu như hình dưới dây, đoạn mã lệnh HTML nào là đúng?', '[{"key":"A","text":"Họ và tên: <input value =\"text\" value =Nguyễn Văn A>"},{"key":"B","text":"Họ và tên: <input type =\"text\" value =\"Nguyễn Văn A\">"},{"key":"C","text":"Họ và tên: <type=\"text\" value = \"Nguyễn Văn A\">"},{"key":"D","text":"Họ và tên: <input type = \"text\" value \"Nguyễn Văn A\">"}]'::jsonb),
  ('22cd7daf-c5ff-5788-9bec-5030723cbb9c'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát chất lượng lớp 12 lần 1 (2025–2026) – Sở GD&ĐT Bắc Ninh

Cho đoạn mã HTML sau:

```html
<ul>
    <li class="h-blue">Tin hoc</li>
    <li>Ngoai ngu</li>
</ul>
```

Lệnh CSS nào sau đây được áp dụng cho mục Tin học trong danh sách tạo ra ở trên?', '[{"key":"A","text":"li>h-blue {color: blue}"},{"key":"B","text":".h-blue {color: blue}"},{"key":"C","text":"#h-blue {color: blue}"},{"key":"D","text":"ul>li>h-blue {color: blue}"}]'::jsonb),
  ('5965e52f-2269-5a34-8f07-5aef59e05d23'::uuid, '12-F', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát chất lượng lớp 12 lần 1 (2025–2026) – Sở GD&ĐT Bắc Ninh

Cú pháp CSS nào sau đây là đúng để tất cả màu nền các thẻ tiêu đề đều có màu xanh lá?', '[{"key":"A","text":"all. h1 { background-color: green;}"},{"key":"B","text":"h1 { background-color: \"green\";}"},{"key":"C","text":"h1 {background-color: green;}"},{"key":"D","text":"h1.* { background-color: \"green\";}"}]'::jsonb),
  ('0588bdb6-3397-5568-ba3e-6e0acaf2e183'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát chất lượng lớp 12 lần 1 (2025–2026) – Sở GD&ĐT Bắc Ninh

Phương án nào sau đây nêu đúng chức năng của modem trong hệ thống mạng?', '[{"key":"A","text":"Kết nối mạng thông minh, truyền dữ liệu đến thiết bị đích."},{"key":"B","text":"Định tuyến, chuyển tiếp dữ liệu giữa các mạng khác nhau."},{"key":"C","text":"Chuyển đổi tín hiệu số thành tín hiệu tương tự và ngược lại."},{"key":"D","text":"Kết nối mạng LAN với mạng Internet."}]'::jsonb),
  ('757e4129-ee50-58bd-8549-350ad2c0c68c'::uuid, '12-D', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát chất lượng lớp 12 lần 1 (2025–2026) – Sở GD&ĐT Bắc Ninh

Hành vi nào sau đây phù hợp với nguyên tắc ứng xử văn minh trên mạng xã hội?', '[{"key":"A","text":"Không tìm hiểu thông tin trước khi đưa ra nhận xét."},{"key":"B","text":"Sử dụng ngôn ngữ xúc phạm và khiếm nhã."},{"key":"C","text":"Bình luận thiếu tính xây dựng và mang tính công kích."},{"key":"D","text":"Luôn thể hiện sự tôn trọng đối với ý kiến của người khác."}]'::jsonb),
  ('b80c892a-d611-5777-812c-14cfeaa0b499'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát chất lượng lớp 12 lần 1 (2025–2026) – Sở GD&ĐT Bắc Ninh

Phương án nào dưới đây liệt kê các đặc trưng cơ bản của AI?', '[{"key":"A","text":"Khả năng học dịch ngôn ngữ, suy luận, nhận thức, giải quyết vấn đề."},{"key":"B","text":"Khả năng học, hiểu ngôn ngữ, suy luận, nhận thức, giải quyết vấn đề."},{"key":"C","text":"Khả năng học, hiểu ngôn ngữ, suy luận, lưu dữ liệu, giải quyết vấn đề."},{"key":"D","text":"Khả năng học, hiểu ngôn ngữ, suy luận, nhận thức, phản ứng nhanh."}]'::jsonb),
  ('5ece0b19-3428-527a-b8db-b378c3d76cd1'::uuid, '12-F', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát chất lượng lớp 12 lần 1 (2025–2026) – Sở GD&ĐT Bắc Ninh

Cho đoạn mã CSS sau:

```css
.p-yellow {color: red; font-weight: bold;}
#p-green {color: green; font-style: italic;}
```

Đoạn mã nào sau đây sẽ áp dụng định dạng khai báo?', '[{"key":"A","text":"<span class = \"p-green\"> Tin học 12</span>"},{"key":"B","text":"<div id = \"p-green\"> Tin học 12</div>"},{"key":"C","text":"<p id = \"p-yellow\"> Tin học 12</p>"},{"key":"D","text":"<h1 style = \"p-yellow\"> Tin học 12</h1>"}]'::jsonb),
  ('37b6f9f7-0f7e-5347-ac22-5e229d3b2fed'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát chất lượng lớp 12 lần 1 (2025–2026) – Sở GD&ĐT Bắc Ninh

Cổng nào sau đây thường thường được sử dụng để kết nối một máy tính với mạng LAN?', '[{"key":"A","text":"Cổng USB."},{"key":"B","text":"Cổng HDMI."},{"key":"C","text":"Cổng VGA."},{"key":"D","text":"Cổng Ethernet."}]'::jsonb),
  ('c1de84ed-0637-5b71-b237-a75bb19d7f6f'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát chất lượng lớp 12 lần 1 (2025–2026) – Sở GD&ĐT Bắc Ninh

Phát biểu nào sau đây đúng khi nói về AI hẹp hay AI yếu?', '[{"key":"A","text":"Là hệ thống có khả năng thích nghi với tình huống mới."},{"key":"B","text":"Là hệ thống có khả năng giải quyết được nhiều nhiệm vụ phức tạp."},{"key":"C","text":"Là hệ thống có khả năng giải quyết được một nhiệm vụ cụ thể."},{"key":"D","text":"Là hệ thống có khả năng tự học mà không cần sự can thiệp của con người."}]'::jsonb),
  ('7321bb5e-78c5-53b1-98a5-23c9a29929bc'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát chất lượng lớp 12 lần 1 (2025–2026) – Sở GD&ĐT Bắc Ninh

Phương án nào dưới đây chỉ ra vai trò của AI trong chẩn đoán bệnh?', '[{"key":"A","text":"Giúp phân tích dữ liệu y khoa và hỗ trợ bác sĩ đưa ra chẩn đoán chính xác hơn trong quá trình điều trị bệnh."},{"key":"B","text":"Chỉ có thể phân tích được các hình ảnh y khoa, không có khả năng chẩn đoán bệnh."},{"key":"C","text":"Giúp theo dõi quá trình điều trị của bệnh nhân nhưng không hỗ trợ việc chẩn đoán bệnh ban đầu."},{"key":"D","text":"Có thể thay thế hoàn toàn bác sĩ trong việc chẩn đoán và điều trị bệnh cho bệnh nhân."}]'::jsonb),
  ('082a17e6-e645-5cee-805e-91d5f825eec8'::uuid, '12-D', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát chất lượng lớp 12 lần 1 (2025–2026) – Sở GD&ĐT Bắc Ninh

Trong fanpage của một nhóm yêu thích du lịch, Hương nhận thấy một số thành viên trong nhóm đang chia sẻ thông tin sai lệch về một địa điểm du lịch. Phương án nào sau đây là hành động phù hợp mà Hương cần làm để đảm bảo tính nhân văn và thông tin đúng đắn?', '[{"key":"A","text":"Không làm gì vì đó là quyền tự do của họ."},{"key":"B","text":"Tạo một cuộc tranh luận về địa điểm đó."},{"key":"C","text":"Góp ý lịch sự và nhắc nhở các thành viên về trách nhiệm kiểm chứng thông tin trước khi chia sẻ."},{"key":"D","text":"Rời khỏi nhóm."}]'::jsonb),
  ('65a1475a-dcba-5966-83ad-ed3c765cca9a'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát chất lượng lớp 12 lần 1 (2025–2026) – Sở GD&ĐT Bắc Ninh

Kí hiệu nào dưới đây được sử dụng để chú thích trong HTML?', '[{"key":"A","text":"(* Nội dung chú thích*)"},{"key":"B","text":"/* Nội dung chú thích*/"},{"key":"C","text":"//Nội dung chú thích"},{"key":"D","text":"<!-- Nội dung chú thích -->"}]'::jsonb),
  ('3e9b190a-db99-55b7-92cd-9c205e523045'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát chất lượng lớp 12 lần 1 (2025–2026) – Sở GD&ĐT Bắc Ninh

Khi xây dựng trang web giới thiệu về câu lạc bộ Dance của trường, tệp HTML và video có tên Intro.mp4 được lưu trong cùng một thư mục. Đâu là đoạn mã HTML phù hợp để chèn video vào trang web?', '[{"key":"A","text":"<media src = \"Dance/Intro.mp4 \" >"},{"key":"B","text":"<audio src-\"Dance/Intro.mp4 \" alt=\"Câu lạc bộ Dance\">"},{"key":"C","text":"<img src = \"Dance/Intro.mp4 \" alt=\"Câu lạc bộ Dance\">"},{"key":"D","text":"<video src = \"Dance/Intro.mp4 \" >"}]'::jsonb),
  ('11230370-0f84-52b9-91a6-89c8b9230289'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát chất lượng lớp 12 lần 1 (2025–2026) – Sở GD&ĐT Bắc Ninh

Thuộc tính nào sau đây của thẻ <table> được dùng để gộp hàng của một bảng HTML?', '[{"key":"A","text":"rowspan."},{"key":"B","text":"margin."},{"key":"C","text":"merge."},{"key":"D","text":"colspan."}]'::jsonb),
  ('e2754856-2615-5677-8f0c-589339953416'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát chất lượng lớp 12 lần 1 (2025–2026) – Sở GD&ĐT Bắc Ninh

Trong HTML, thẻ từ <h1> đến <h6> có chức năng nào sau đây?', '[{"key":"A","text":"Tạo danh sách có thứ tự."},{"key":"B","text":"Tạo danh sách không có thứ tự."},{"key":"C","text":"Định dạng đoạn văn bản."},{"key":"D","text":"Định dạng tiêu đề."}]'::jsonb),
  ('76c3e4c8-fea7-57c1-ad3c-f06074626bb0'::uuid, '10-F', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát chất lượng lớp 12 lần 1 (2025–2026) – Sở GD&ĐT Bắc Ninh

Chọn một trong hai ngôn ngữ Python hoặc C++ để xem xét đoạn chương trình sau:

**Python:**
```python
s=0
for i in range(1,8):
    if i%2==0 and i%3==0:
        s=s+i*2+i*3
    elif i%5==0:
        s=s+i*i
    else:
        s=s+i
print(s)
```

**C++:**
```cpp
int main() {
    long long s=0;
    for (int i=1; i<8; i++)
        if (i%2==0 && i%3==0)
            s+=i*2+i*3;
        else
            if (i%5==0)
                s+=i*i;
            else s+=i;
    cout<<s;
    return 0; }
```

Giá trị của S sau khi chạy chương trình trên là bao nhiêu?', '[{"key":"A","text":"72."},{"key":"B","text":"68."},{"key":"C","text":"70."},{"key":"D","text":"62."}]'::jsonb),
  ('0a516e44-b27b-5a84-9593-9c98ebb8b471'::uuid, '12-D', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát chất lượng lớp 12 lần 1 (2025–2026) – Sở GD&ĐT Bắc Ninh

Khi đang xem nội dung trên Facebook, Đạt thấy một video hấp dẫn và muốn chia sẻ với bạn bè. Ưu điểm chính của việc chia sẻ video này qua mạng xã hội là gì?', '[{"key":"A","text":"Tăng sự kết nối và tương tác với bạn bè."},{"key":"B","text":"Bảo vệ dữ liệu cá nhân."},{"key":"C","text":"Tiết kiệm thời gian so với việc gửi qua thư điện tử."},{"key":"D","text":"Nguy cơ gặp phải vi phạm bản quyền."}]'::jsonb),
  ('6f1d9506-70a5-5751-bf31-38da1ad4729a'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát chất lượng lớp 12 lần 1 (2025–2026) – Sở GD&ĐT Bắc Ninh

Phương án nào dưới đây không phải là tên của một trình duyệt web?', '[{"key":"A","text":"Microsoft Edge."},{"key":"B","text":"Firefox."},{"key":"C","text":"Google Chrome."},{"key":"D","text":"Microsoft Ofice."}]'::jsonb),
  ('89adb15d-49ba-5abe-b118-895e67c0c289'::uuid, '12-B', 'true_false_group'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát chất lượng lớp 12 lần 1 (2025–2026) – Sở GD&ĐT Bắc Ninh

IP là giao thức định tuyến trên mạng, giúp tìm ra tuyến đường tốt nhất để truyền gói tin tới đích. Địa chỉ IP giúp định danh các máy trạm, nhờ đó các gói tin có thể được vận chuyển tới đúng trạm nhận. Trong mạng LAN, mỗi máy trạm hay router đều được gán một địa chỉ IP riêng và duy nhất. Trước khi gửi đi một gói tin qua mạng, trạm gửi bắt buộc phải ghi rõ địa chỉ IP của trạm gửi và trạm nhận. Dựa vào địa chỉ này router sẽ tìm ra tuyến đường để chuyển gói tin tới đích. Sau khi tìm hiểu nội dung, một số bạn học sinh đưa ra các ý kiến sau:', '[{"key":"a","text":"192.168.11.1 là địa chỉ IP dưới dạng thập phân, có địa chỉ tương ứng dưới dạng nhị phân là 11000000.10100010.00001011.00000001"},{"key":"b","text":"IP là tên viết tắt của Internet Protocol."},{"key":"c","text":"Khi liên lạc với nhau, hai máy trạm trong mạng LAN có thể dùng chung một địa chỉ IP."},{"key":"d","text":"Dựa vào địa chỉ IP của trạm nhận, trạm gửi có nhiệm vụ tìm ra tuyến đường để chuyển gói tin tới đích."}]'::jsonb),
  ('eab64264-47a9-5b0a-82d7-1ff8ad2d7c4a'::uuid, '12-B', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát chất lượng lớp 12 lần 1 (2025–2026) – Sở GD&ĐT Bắc Ninh

Trường học có 2 phòng máy tính, mỗi phòng có 20 máy tính để bàn được kết nối với một hub. Các phòng được kết nối với nhau thông qua một switch. Một số nhận xét về mạng máy tính trên như sau:', '[{"key":"a","text":"Mạng máy tính có cấu trúc hình sao với switch là thiết bị trung tâm."},{"key":"b","text":"Nếu hub trong một phòng bị hỏng thì tất cả các máy tính trong phòng đó vẫn có thể kết nối với mạng."},{"key":"c","text":"Việc sử dụng một hub để kết nối các máy tính trong mỗi phòng giúp tiết kiệm chi phí hơn so với việc sử dụng switch trong mỗi phòng."},{"key":"d","text":"Các máy tính trong mạng không thể chia sẻ dữ liệu với nhau qua mạng nội bộ."}]'::jsonb),
  ('dbb700d2-b9af-520e-a7f1-ec3849735513'::uuid, '11-F-CS', 'true_false_group'::public.question_type, 'van_dung'::public.cognitive_level, 'cs'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát chất lượng lớp 12 lần 1 (2025–2026) – Sở GD&ĐT Bắc Ninh

Trong giờ học lập trình, thầy giáo giới thiệu tới học sinh nội dung về hàm và độ phức tạp của hàm, để giúp học sinh có thể dễ dàng tiếp cận nội dung kiến thức, thầy giáo đưa ra một ví dụ về hàm như sau:

**Python:**
```python
def Search(n):
    for i in range (2,n):
        ok=True
        for j in range (2, i//2+1):
            if i%j==0:
                ok=False
                break
        if (ok):
            print(i, end=" ")
```

**C++:**
```cpp
void Search(int n) {
    bool ok;
    for (int i=2; i<n; i++)  {
        ok = true;
        for (int j=2; j<=i/2; j++)  {
            if (i%j==0)    {
                ok = false;
                break;     }  }
        if (ok) cout<<i<<" ";    } }
```

Thầy giáo yêu cầu các em học sinh cùng thảo luận về ý nghĩa và độ phức tạp của hàm ví dụ. Một số ý kiến đưa ra như sau:', '[{"key":"a","text":"Hàm Search(n) để đưa ra các số nguyên tố nhỏ hơn n."},{"key":"b","text":"Trong vòng lặp j (for j), nếu i chia hết j thì sẽ gán giá trị cho biến ok và tiếp tục vòng lặp j."},{"key":"c","text":"Hàm có độ phức tạp là O(n)."},{"key":"d","text":"Khi thực hiện gọi hàm Search (11) sẽ nhận được kết quả là: 2 3 5 7."}]'::jsonb),
  ('a575e77c-f967-52e8-a197-7a03fe9721bd'::uuid, '11-F', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát chất lượng lớp 12 lần 1 (2025–2026) – Sở GD&ĐT Bắc Ninh

Một trường học sử dụng phần mềm quản lí học sinh với cơ sở dữ liệu quan hệ gồm 3 bảng có cấu trúc như sau:

HOCSINH (Mahs, Hoten, NgaySinh, GioiTinh, MaLop): Lưu thông tin học sinh bao gồm mã học sinh, họ tên, ngày sinh, giới tính, mã lớp của học sinh. LOP (MaLop, TenLop): Lưu thông tin lớp học gồm mã lớp, tên lớp của học sinh. KETQUA (Mahs, MonHoc, DiemThi): Lưu thông tin kết quả học tập của học sinh bao gồm mã học sinh, môn học và điểm thi của môn học đó. Một số bạn học sinh đưa ra nhận xét về khai thác CSDL trên như sau:', '[{"key":"a","text":"Mahs là trường khóa chính của bảng HOCSINH."},{"key":"b","text":"Trong mô hình quan hệ, mỗi hàng trong bảng HOCSINH thể hiện thông tin của một học sinh."},{"key":"c","text":"Để biết tên học sinh và tên lớp học sinh đang theo học, chỉ cần sử dụng bảng LOP và bảng KETQUA."},{"key":"d","text":"Sử dụng câu lệnh SQL là: SELECT * FROM KETQUA WHERE Mahs=10 để đưa ra thông tin học sinh và kết quả học tập của học sinh có Mahs=10."}]'::jsonb),
  ('e4dad7df-fb10-56b2-9ad2-374195745d6b'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2026 – Sở GD&ĐT Bắc Ninh

Trí tuệ nhân tạo (AI) hiện nay KHÔNG thể thực hiện được khả năng nào sau đây?', '[{"key":"A","text":"Tự động hóa một số quy trình sản xuất."},{"key":"B","text":"Phân tích dữ liệu để dự đoán xu hướng."},{"key":"C","text":"Cảm nhận và thấu hiểu cảm xúc như con người."},{"key":"D","text":"Học từ dữ liệu để cải thiện kết quả."}]'::jsonb),
  ('afe1dc75-3913-5e72-bd99-ff6173a6b562'::uuid, '12-D', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2026 – Sở GD&ĐT Bắc Ninh

Một người bạn trên Facebook liên tục đăng bài cầu cứu sự giúp đỡ tài chính nhưng bạn nghi ngờ đó là một trò lừa đảo. Bạn nên xử lý thế nào để vừa giữ tình bạn vừa đảm bảo an toàn thông tin?', '[{"key":"A","text":"Gửi tiền giúp đỡ ngay lập tức vì đó là bạn bè."},{"key":"B","text":"Hỏi thêm thông tin chi tiết và xác minh trước khi quyết định."},{"key":"C","text":"Cảnh báo bạn bè khác về nguy cơ lừa đảo."},{"key":"D","text":"Phớt lờ và không quan tâm."}]'::jsonb),
  ('de0bdb4e-81cd-565f-98e1-cdb416d46a7d'::uuid, '10-F', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2026 – Sở GD&ĐT Bắc Ninh

Chọn một trong hai ngôn ngữ Python hoặc C++ để xem xét đoạn chương trình sau:

**Python:**
```python
n = 4
y = 1
for i in range(1, n+1):
    y *= i
print(y)
```

**C++:**
```cpp
int n = 4, y = 1;
for (int i = 1; i <= n; ++i) {
    y *= i;
}
std::cout << y;
```

Kết quả in ra là:', '[{"key":"A","text":"16"},{"key":"B","text":"24"},{"key":"C","text":"4"},{"key":"D","text":"12"}]'::jsonb),
  ('f7834321-045d-50ad-b8a9-c5cc6102affd'::uuid, '12-D', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2026 – Sở GD&ĐT Bắc Ninh

Khi nhận được một thông tin chưa xác thực trên mạng, hành vi nào là nhân văn và phù hợp?', '[{"key":"A","text":"Chia sẻ ngay thông tin mà không kiểm chứng để mọi người biết."},{"key":"B","text":"Thêm nội dung bịa đặt vào thông tin để tăng độ hấp dẫn."},{"key":"C","text":"Gửi tin nhắn thông tin đó cho nhiều người để cảnh báo."},{"key":"D","text":"Kiểm tra nguồn tin và xác minh trước khi chia sẻ hoặc bình luận."}]'::jsonb)
) AS v(id, topic_code, question_type, cognitive_level, track, content_md, options)
JOIN public.topics t ON t.code = v.topic_code
ON CONFLICT (id) DO NOTHING;

INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
SELECT v.question_id, v.correct_answer, v.explanation_md
FROM (VALUES
  ('69e5b340-632a-5d5b-9809-586f906801fd'::uuid, '{"a":false,"b":false,"c":true,"d":false}'::jsonb, 'a) Sai. b) Sai. c) Đúng. d) Sai.'),
  ('6f0ade02-19f6-544f-a375-4cb833a2858b'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: padding: 10px 20px 30px 40px;'),
  ('8ed2d8c6-53bf-5d7b-875e-4ca4c7c7eb34'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Kĩ thuật mạng máy tính.'),
  ('7d9bc437-67e6-51f6-a145-1996b73b2e68'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: #chu-y {background-color: yellow; color: red; text-align: center;}'),
  ('833c62e2-f75b-5745-bd95-ffbb9a33e045'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Viền màu đỏ, kiểu nét liền.'),
  ('a42656ad-3722-5672-bb29-0e5328ad563a'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Yêu cầu công việc, kỹ năng cần có và triển vọng nghề nghiệp.'),
  ('f66e8172-4612-5e96-aca1-bb3b569ce267'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Kiểm tra log hệ thống và cô lập các điểm truy cập nghi ngờ để ngăn chặn sự lây lan.'),
  ('bc5bea55-9a90-52bb-87e9-7c59e898ea4f'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Cài đặt, bảo trì phần cứng.'),
  ('37e88f96-9ac4-551e-9e9f-e5aa250299a4'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: p {font-family: Times New Roman; font-size: 18px; font-weight: bold;}'),
  ('aa135a7b-23a9-5fab-a198-41de96656e25'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: padding'),
  ('0499b72a-4cdc-5987-85af-78ce19430158'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: font-style'),
  ('dd4e4b7a-7848-5251-8bb6-dbaac262ab15'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Trong lĩnh vực tài chính, việc sử dụng tiền mặt để thanh toán hoàn toàn không được ghi nhận trên các hệ thống kế toán điện tử.'),
  ('0adb78f4-0121-57a8-82bc-38505f52f88e'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: font-family'),
  ('f4c8fb45-05d6-5016-b868-a7e18f3657be'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Sửa chữa và bảo trì máy tính.'),
  ('ab23a1d0-6bae-560b-9857-7845c18cd2b6'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Xác định nguyên nhân gây ra lỗi do một linh kiện trong máy tính bị hỏng.'),
  ('988d6f19-0c5d-5eab-97c1-d35a9d5f9367'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Inline style được ưu tiên hơn cả id và class.'),
  ('0a4200fe-3145-5688-b008-e1d5ba517428'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: p { background-color: red; color: white; text-align: center; }'),
  ('6cdd7d1b-583e-5d04-9b88-b9870a57dc7e'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: class'),
  ('b6af8e83-f978-5153-8cd6-75437b950588'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Phát hiện và ngăn chặn các cuộc tấn công mạng.'),
  ('8e6fd631-8cef-5d64-a820-45310a7dd2c4'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Thiết lập kích thước phông chữ hiển thị.'),
  ('1f7dedb0-10dd-5371-aad7-d9fe93cfcda4'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: color'),
  ('7a66cad4-43d7-58ed-b14a-eebd2989470f'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Khối lượng dữ liệu phát sinh ngày càng nhiều từ các nguồn khác nhau.'),
  ('6000ad2e-d33c-5d8f-8d26-3990e6894a05'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Có thể được ứng dụng trong y tế, giáo dục, sản xuất và tài chính.'),
  ('b1f394df-a7f7-5827-8900-8ed5a889fcea'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Thực hiện bảo trì định kì và thay thế linh kiện phần cứng.'),
  ('12a9a9be-509d-53a4-88a8-327f7b91bc61'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: .thong-bao {background-color: yellow; color: red;}'),
  ('87037ab1-03cd-5227-b8ec-6a358e2f22f8'::uuid, '{"a":false,"b":false,"c":true,"d":true}'::jsonb, 'a) Sai. b) Sai. c) Đúng. d) Đúng.'),
  ('bea2fea0-36e8-5bf9-b889-adf3e23d821c'::uuid, '{"a":true,"b":true,"c":false,"d":true}'::jsonb, 'a) Đúng. b) Đúng. c) Sai. d) Đúng.'),
  ('a9a6d844-7146-5b65-8414-b16b5dbfa8ef'::uuid, '{"a":true,"b":true,"c":false,"d":false}'::jsonb, 'a) Đúng. b) Đúng. c) Sai. d) Sai.'),
  ('abc2107a-a579-5187-ae9d-b7b1e2718557'::uuid, '{"a":false,"b":true,"c":true,"d":true}'::jsonb, 'a) Sai. b) Đúng. c) Đúng. d) Đúng.'),
  ('0c349abb-c63a-5df6-ba31-8001d3501008'::uuid, '{"a":false,"b":true,"c":false,"d":true}'::jsonb, 'a) Sai. b) Đúng. c) Sai. d) Đúng.'),
  ('e8ed0914-f095-519f-a59b-ac607db2361b'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Modem.'),
  ('2f42075f-f8fb-520e-ab2e-8e39eef207aa'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Chưa cài đặt trình điều khiển máy in.'),
  ('aabc76d7-dbb0-585e-91ff-bcacbb67c4b0'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Báo cáo vi phạm và không lan truyền thêm.'),
  ('d7446280-b542-5d91-b62c-105e1147436a'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Vì id là duy nhất trong trang.'),
  ('48ad6897-0266-56b0-bc84-f0c26c8a2957'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Tập hợp dữ liệu huấn luyện.'),
  ('12c7e59a-0f4e-51cf-ba59-62ef95284ee3'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Xác thực hai bước khi đăng nhập.'),
  ('e985c96f-496b-5bae-adf4-f8244cfd6c3b'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Cấp phát địa chỉ IP và định tuyến mạng.'),
  ('00bd2228-8910-54b2-87f2-95dc6ff44442'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Trao đổi dữ liệu qua mạng.'),
  ('33e35823-9a32-594d-afab-a0f58561123a'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Phải tuân thủ pháp luật.'),
  ('ca1bddcf-f778-5e51-952e-087dfbe78e5c'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Thiếu ngữ cảnh giao tiếp.'),
  ('425c4751-b512-520f-8b96-a2249bfcc983'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: #tieude p {}'),
  ('3d66f6b1-9595-5e9f-a0e6-4d8a665173fc'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Xử lý dữ liệu và thông tin.'),
  ('60629398-0c24-5ab1-a507-df20e558fd3b'::uuid, '{"a":true,"b":false,"c":false,"d":true}'::jsonb, 'a) Đúng. b) Sai. c) Sai. d) Đúng.'),
  ('051e5d6b-8002-5b59-a7fe-3762135e370d'::uuid, '{"a":true,"b":true,"c":false,"d":true}'::jsonb, 'a) Đúng. b) Đúng. c) Sai. d) Đúng.'),
  ('9d3708f4-4983-59ea-b90a-7bc4de8fa1c9'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Switch.'),
  ('80712319-5ab0-5bde-b3d1-1ca00ad05f4d'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Tạo ra ô chọn chỉ cho phép chọn một trong hai giá trị "Nam" hoặc "Nữ".'),
  ('64d8e62f-c095-59cf-a3f7-b674ab0a1f7e'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Tất cả các phần tử có id là "main".'),
  ('97f4be8b-bd9e-51c2-a4e1-86cadcc97874'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: <img src="MauSon.jpg" alt="Hình ảnh Mẫu Sơn">'),
  ('ed0c2a74-d6a1-50a3-bbab-b0345d417c15'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: p {background-color: red; margin: 40px;}'),
  ('0f9acef1-7d1c-5605-981b-dfc166ebd7c0'::uuid, '{"a":true,"b":true,"c":false,"d":false}'::jsonb, 'a) Đúng. b) Đúng. c) Sai. d) Sai.'),
  ('5007778c-6a51-542f-9e43-dc08a9a903f6'::uuid, '{"a":true,"b":false,"c":true,"d":false}'::jsonb, 'a) Đúng. b) Sai. c) Đúng. d) Sai.'),
  ('87c82f77-2289-5382-acdc-e23b5df0e2a0'::uuid, '{"a":false,"b":true,"c":true,"d":false}'::jsonb, 'a) Sai. b) Đúng. c) Đúng. d) Sai.'),
  ('4603f453-efdf-5459-961e-e04ba0247021'::uuid, '{"a":false,"b":true,"c":true,"d":false}'::jsonb, 'a) Sai. b) Đúng. c) Đúng. d) Sai.'),
  ('3140734c-b9d5-5619-8e65-486351dd725c'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Thiết lập quyền truy cập cho người dùng.'),
  ('8e198435-36c3-52d2-8626-dabed43a53c9'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Họ và tên: <input type ="text" value ="Nguyễn Văn A">'),
  ('22cd7daf-c5ff-5788-9bec-5030723cbb9c'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: .h-blue {color: blue}'),
  ('5965e52f-2269-5a34-8f07-5aef59e05d23'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: h1 {background-color: green;}'),
  ('0588bdb6-3397-5568-ba3e-6e0acaf2e183'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Chuyển đổi tín hiệu số thành tín hiệu tương tự và ngược lại.'),
  ('757e4129-ee50-58bd-8549-350ad2c0c68c'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Luôn thể hiện sự tôn trọng đối với ý kiến của người khác.'),
  ('b80c892a-d611-5777-812c-14cfeaa0b499'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Khả năng học, hiểu ngôn ngữ, suy luận, nhận thức, giải quyết vấn đề.'),
  ('5ece0b19-3428-527a-b8db-b378c3d76cd1'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: <div id = "p-green"> Tin học 12</div>'),
  ('37b6f9f7-0f7e-5347-ac22-5e229d3b2fed'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Cổng Ethernet.'),
  ('c1de84ed-0637-5b71-b237-a75bb19d7f6f'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Là hệ thống có khả năng giải quyết được một nhiệm vụ cụ thể.'),
  ('7321bb5e-78c5-53b1-98a5-23c9a29929bc'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Giúp phân tích dữ liệu y khoa và hỗ trợ bác sĩ đưa ra chẩn đoán chính xác hơn trong quá trình điều trị bệnh.'),
  ('082a17e6-e645-5cee-805e-91d5f825eec8'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Góp ý lịch sự và nhắc nhở các thành viên về trách nhiệm kiểm chứng thông tin trước khi chia sẻ.'),
  ('65a1475a-dcba-5966-83ad-ed3c765cca9a'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: <!-- Nội dung chú thích -->'),
  ('3e9b190a-db99-55b7-92cd-9c205e523045'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: <video src = "Dance/Intro.mp4 " >'),
  ('11230370-0f84-52b9-91a6-89c8b9230289'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: rowspan.'),
  ('e2754856-2615-5677-8f0c-589339953416'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Định dạng tiêu đề.'),
  ('76c3e4c8-fea7-57c1-ad3c-f06074626bb0'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: 72.'),
  ('0a516e44-b27b-5a84-9593-9c98ebb8b471'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Tăng sự kết nối và tương tác với bạn bè.'),
  ('6f1d9506-70a5-5751-bf31-38da1ad4729a'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Microsoft Ofice.'),
  ('89adb15d-49ba-5abe-b118-895e67c0c289'::uuid, '{"a":false,"b":true,"c":false,"d":false}'::jsonb, 'a) Sai. b) Đúng. c) Sai. d) Sai.'),
  ('eab64264-47a9-5b0a-82d7-1ff8ad2d7c4a'::uuid, '{"a":true,"b":false,"c":true,"d":false}'::jsonb, 'a) Đúng. b) Sai. c) Đúng. d) Sai.'),
  ('dbb700d2-b9af-520e-a7f1-ec3849735513'::uuid, '{"a":true,"b":false,"c":false,"d":true}'::jsonb, 'a) Đúng. b) Sai. c) Sai. d) Đúng.'),
  ('a575e77c-f967-52e8-a197-7a03fe9721bd'::uuid, '{"a":true,"b":true,"c":false,"d":false}'::jsonb, 'a) Đúng. b) Đúng. c) Sai. d) Sai.'),
  ('e4dad7df-fb10-56b2-9ad2-374195745d6b'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Cảm nhận và thấu hiểu cảm xúc như con người.'),
  ('afe1dc75-3913-5e72-bd99-ff6173a6b562'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Hỏi thêm thông tin chi tiết và xác minh trước khi quyết định.'),
  ('de0bdb4e-81cd-565f-98e1-cdb416d46a7d'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: 24'),
  ('f7834321-045d-50ad-b8a9-c5cc6102affd'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Kiểm tra nguồn tin và xác minh trước khi chia sẻ hoặc bình luận.')
) AS v(question_id, correct_answer, explanation_md)
JOIN public.questions q ON q.id = v.question_id
ON CONFLICT (question_id) DO NOTHING;

-- Batch 4 (80 câu)
INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
SELECT v.id, t.id, NULL, v.question_type, v.cognitive_level, v.track, v.content_md, v.options, false, true, false
FROM (VALUES
  ('28a9c28a-f63e-5632-bfc0-339149e3974a'::uuid, '12-F', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2026 – Sở GD&ĐT Bắc Ninh

Cho đoạn CSS sau:

```css
p {color: blue; font-weight: bold; margin: 10px;}
```

Phương án nào mô tả đúng hiệu ứng áp dụng lên các thẻ <p>?', '[{"key":"A","text":"Văn bản màu xanh, in nghiêng, không có khoảng cách ngoài."},{"key":"B","text":"Văn bản màu xanh, cỡ chữ 10px, in nghiêng."},{"key":"C","text":"Văn bản màu đen, in đậm, không khoảng cách ngoài."},{"key":"D","text":"Văn bản màu xanh, in đậm, khoảng cách ngoài 10px."}]'::jsonb),
  ('f9c34cfc-3852-5157-a0fa-788fcbb1d6c2'::uuid, '12-F', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2026 – Sở GD&ĐT Bắc Ninh

Cho đoạn mã HTML sau:

```html
<table>
    <tr><td>1</td><td>2</td><td>3</td></tr>
    <tr><td>4</td><td>5</td><td>6</td></tr>
</table>
```

Phương án nào nêu đúng số lượng hàng và cột của bảng được tạo bởi đoạn mã trên?', '[{"key":"A","text":"Tạo 2 hàng và 2 cột."},{"key":"B","text":"Tạo 3 hàng và 2 cột."},{"key":"C","text":"Tạo 2 hàng và 3 cột."},{"key":"D","text":"Tạo 1 hàng và 6 cột."}]'::jsonb),
  ('f6353f62-afc2-58e7-b5c5-0508c777a312'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2026 – Sở GD&ĐT Bắc Ninh

Cảnh báo nào sau đây liên quan đến những rủi ro tiềm tàng của trí tuệ nhân tạo (AI) trong tương lai?', '[{"key":"A","text":"Khả năng máy móc tự động đưa ra quyết định không cần sự giám sát của con người."},{"key":"B","text":"Sự hỗ trợ mạnh mẽ cho công tác nghiên cứu khoa học và giáo dục hiện đại."},{"key":"C","text":"Cơ hội phát triển hệ thống phân tích dữ liệu lớn nhanh chóng và hiệu quả."},{"key":"D","text":"Tiềm năng mở rộng thị trường công nghệ và tự động hóa sản xuất toàn cầu."}]'::jsonb),
  ('90da9966-0078-5aef-8b73-b7a656cc4e07'::uuid, '12-F', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2026 – Sở GD&ĐT Bắc Ninh

Bộ chọn CSS nào sau đây làm văn bản có màu xanh lá cây, cỡ chữ 20px và căn giữa?', '[{"key":"A","text":"p {color:green; font-size:20px; text-align:center;}"},{"key":"B","text":"h1 {color:blue; font-style:italic;}"},{"key":"C","text":"span {background-color:yellow; font-size:25px;}"},{"key":"D","text":"div{color:red; font-weight:bold; margin:10px;}"}]'::jsonb),
  ('1911c658-4683-5aa1-a6db-6195a68c3880'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2026 – Sở GD&ĐT Bắc Ninh

Phương án nào sau đây nêu đúng nội dung của Quá trình truyền dữ liệu trong giao thức TCP?', '[{"key":"A","text":"Chia nhỏ gói tin và gán các thông tin cho mỗi gói."},{"key":"B","text":"Chia nhỏ gói tin và chọn tuyến đường cho mỗi gói."},{"key":"C","text":"Chia địa chỉ IP ban đầu cho các gói tin được gửi đi."},{"key":"D","text":"Chia đoạn đường gửi gói tin thành các chặng nhỏ."}]'::jsonb),
  ('e3ab74ef-7068-5b37-a772-bb3b4b004ff6'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2026 – Sở GD&ĐT Bắc Ninh

Bạn muốn hiển thị một liên kết dẫn đến trang “https://example.com” và khi nhấn vào sẽ mở trong tab mới. Thẻ nào là đúng?', '[{"key":"A","text":"<a src=\"https://example.com\">Link</a>"},{"key":"B","text":"<a href=\"https://example.com\">Link</a>"},{"key":"C","text":"<link href=\"https://example.com\">Link</link>"},{"key":"D","text":"<a href=\"https://example.com\" target=\"_blank\">Link</a>"}]'::jsonb),
  ('ff6c6dc7-f2d4-512e-8e2f-e8c7f396cfef'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2026 – Sở GD&ĐT Bắc Ninh

Phát biểu nào mô tả đúng khả năng học của một hệ thống trí tuệ nhân tạo (AI)?', '[{"key":"A","text":"Hệ thống AI chỉ thực thi các bước xử lý đã được viết cố định từ trước."},{"key":"B","text":"Hệ thống AI tự điều chỉnh mô hình dựa trên những thông tin đã quan sát."},{"key":"C","text":"Hệ thống AI tạo kết quả bằng cách lặp lại các thao tác có sẵn trong chương trình."},{"key":"D","text":"Hệ thống AI lưu lại dữ liệu nhưng không thay đổi cách hoạt động của mình."}]'::jsonb),
  ('a0cd8011-00fc-5db9-b9d6-9e6d5d346d06'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2026 – Sở GD&ĐT Bắc Ninh

Trong mạng máy tính, Switch có vai trò nào sau đây?', '[{"key":"A","text":"Chuyển đổi tín hiệu số sang tín hiệu tương tự."},{"key":"B","text":"Kết nối và truyền dữ liệu giữa các thiết bị trong cùng mạng LAN."},{"key":"C","text":"Kết nối các thiết bị không dây với Internet."},{"key":"D","text":"Mã hóa dữ liệu trước khi truyền đi trên mạng."}]'::jsonb),
  ('89f5ba8d-d761-563a-ae9d-7092941f79c2'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2026 – Sở GD&ĐT Bắc Ninh

Phương án nào sau đây là ứng dụng của trí tuệ nhân tạo (AI) trong lĩnh vực Y tế?', '[{"key":"A","text":"Tối ưu hóa quá trình sản xuất."},{"key":"B","text":"Chuẩn đoán bệnh."},{"key":"C","text":"Taxi tự lái."},{"key":"D","text":"Phân tích dữ liệu khoa học."}]'::jsonb),
  ('b74a101e-a5fb-5af9-9791-e54bfd63b4c2'::uuid, '12-D', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2026 – Sở GD&ĐT Bắc Ninh

Tại sao việc kiểm chứng nguồn tin trước khi chia sẻ lại quan trọng trong môi trường số?', '[{"key":"A","text":"Giúp bạn nổi tiếng trên mạng."},{"key":"B","text":"Làm bạn bè tin tưởng bạn mà không cần kiểm tra."},{"key":"C","text":"Giúp bài viết có nhiều lượt like."},{"key":"D","text":"Tránh lan truyền thông tin sai lệch và gây hại."}]'::jsonb),
  ('3866eb03-d5e6-5934-b246-5016c1367061'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2026 – Sở GD&ĐT Bắc Ninh

Câu lệnh HTML nào dưới đây dùng để chèn một hình ảnh có tên bacninh.jpg (giả sử tệp ảnh nằm cùng thư mục với tệp HTML)?', '[{"key":"A","text":"<img src=\"bacninh.jpg\">"},{"key":"B","text":"<picture=\"bacninh.jpg\"></picture>"},{"key":"C","text":"<image link=\"bacninh.jpg\">"},{"key":"D","text":"<src image=\"bacninh.jpg\"></src>"}]'::jsonb),
  ('9d732c05-bdee-5720-ac3a-284f1d18077e'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2026 – Sở GD&ĐT Bắc Ninh

Phương án nào sau đây là cách viết bộ chọn (vùng chọn) đúng?', '[{"key":"A","text":"div {color: red;}"},{"key":"B","text":"div {color-red;}"},{"key":"C","text":"div(color: red;)"},{"key":"D","text":"div{text: red;}"}]'::jsonb),
  ('65ed17e1-788d-5912-98d4-e42ccd78a0e1'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2026 – Sở GD&ĐT Bắc Ninh

Phương án nào sau đây nêu đúng tên thẻ HTML dùng để tạo kiểu in đậm cho nội dung của văn bản?', '[{"key":"A","text":"head"},{"key":"B","text":"strong"},{"key":"C","text":"span"},{"key":"D","text":"mark"}]'::jsonb),
  ('a365f823-ab0a-56fb-a825-50cbbbea4bfc'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2026 – Sở GD&ĐT Bắc Ninh

Bạn muốn người dùng nhập tên và địa chỉ email vào một biểu mẫu HTML. Bạn muốn trường email bắt buộc nhập đúng định dạng email. Bộ thẻ nào và thuộc tính nào là phù hợp?', '[{"key":"A","text":"<input type=\"password\" name=\"email\">"},{"key":"B","text":"<textarea name=\"email\">"},{"key":"C","text":"<input type=\"text\" name=\"email\" required>"},{"key":"D","text":"<input type=\"email\" name=\"email\" required>"}]'::jsonb),
  ('55380105-59e4-5191-b7d1-f6285a9deae9'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2026 – Sở GD&ĐT Bắc Ninh

Trong một mạng LAN có kết nối Internet, thiết bị nào sau đây thường đảm nhiệm việc cấp phát địa chỉ IP cho các thiết bị trong mạng và định tuyến dữ liệu giữa mạng LAN và Internet?', '[{"key":"A","text":"Router."},{"key":"B","text":"Modem."},{"key":"C","text":"Cáp mạng."},{"key":"D","text":"Bộ phát sóng Wi-Fi."}]'::jsonb),
  ('fed2e51b-702e-508d-a08e-4382c7b5e89b'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2026 – Sở GD&ĐT Bắc Ninh

Nhận xét nào sau đây về trí tuệ nhân tạo (AI) hiện nay là KHÔNG đúng?', '[{"key":"A","text":"AI được sử dụng trong nhiều lĩnh vực như y tế, giao thông, giáo dục."},{"key":"B","text":"AI luôn đưa ra các quyết định hoàn toàn chính xác."},{"key":"C","text":"AI có thể hỗ trợ con người trong nhiều công việc."},{"key":"D","text":"AI có khả năng xử lý dữ liệu nhanh hơn con người."}]'::jsonb),
  ('f640021e-fcd3-5d8e-afe1-f8eacf933e47'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2026 – Sở GD&ĐT Bắc Ninh

Phương án nào sau đây là bộ chọn (vùng chọn) chứa thuộc tính thiết lập màu chữ cho đối tượng HTML?', '[{"key":"A","text":"span {font-size: 35px; background-color: gray;}"},{"key":"B","text":"div {padding-bottom: 4px; color: #778899;}"},{"key":"C","text":"p {font-color: red; background-color: yellow;}"},{"key":"D","text":"p {margin: 10px; border: 2px dotted black;}"}]'::jsonb),
  ('f9b0a21e-c515-5c8f-b8a5-486df9c35d4a'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2026 – Sở GD&ĐT Bắc Ninh

Điểm hạn chế của trí tuệ nhân tạo (AI) khi áp dụng trong thực tế là gì?', '[{"key":"A","text":"Chi phí phát triển và triển khai hệ thống AI thường khá cao so với phần mềm thông thường."},{"key":"B","text":"Hệ thống AI thường cần lượng dữ liệu huấn luyện rất lớn để có thể hoạt động hiệu quả."},{"key":"C","text":"AI có thể nhận diện và dự đoán chính xác nhưng dễ bị sai lệch khi dữ liệu không chuẩn."},{"key":"D","text":"Các mô hình AI có thể xử lý thông tin phức tạp nhưng khó giải thích cách đưa ra kết quả."}]'::jsonb),
  ('9994978f-1d71-5521-964c-843851a4d0b9'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2026 – Sở GD&ĐT Bắc Ninh

Giao thức nào trong các giao thức sau đây được dùng để truyền trang web từ server đến trình duyệt?', '[{"key":"A","text":"FTP"},{"key":"B","text":"HTTP"},{"key":"C","text":"SMTP"},{"key":"D","text":"DHCP"}]'::jsonb),
  ('fee8122a-2bef-5c41-8fa9-c24989561337'::uuid, '12-D', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2026 – Sở GD&ĐT Bắc Ninh

Bạn thấy một người bạn chia sẻ thông tin sai lệch về một sự kiện. Hành vi nào thể hiện ứng xử nhân văn?', '[{"key":"A","text":"Bỏ qua và chia sẻ bài viết của bạn ấy để cảnh báo mọi người."},{"key":"B","text":"Gửi bình luận chỉ trích bạn ấy trên mạng để mọi người nhận ra lỗi."},{"key":"C","text":"Thêm bình luận chế nhạo để người khác thấy và rút kinh nghiệm."},{"key":"D","text":"Gửi tin nhắn riêng giải thích thông tin đúng và khuyên kiểm chứng."}]'::jsonb),
  ('2e297d92-7372-5da3-9a5b-9a0672f68e72'::uuid, '12-B', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2026 – Sở GD&ĐT Bắc Ninh

Một công ty có nhu cầu lắp mạng cho văn phòng làm việc tại một ngôi nhà 3 tầng. Công ty đã đăng ký sử dụng Internet với nhà mạng và đưa ra một số yêu cầu cho bên thiết kế như sau:

• Mỗi tầng, các máy tính có thể kết nối Internet bằng cả dây và không dây.

• Toàn bộ văn phòng dùng chung một máy in mạng.

• Có mạng Wi-Fi riêng cho nhân viên và một mạng Wi-Fi riêng cho khách hàng sử dụng. Một số bạn học sinh đưa ra các nhận định sau:', '[{"key":"a","text":"Để thiết kế mạng này cần các thiết bị tối thiểu như: Modem, Router, Switch, và Access Point (AP)."},{"key":"b","text":"Chỉ cần một thiết bị Modem Wi-Fi (loại nhà mạng cung cấp) là đủ để đáp ứng tất cả các yêu cầu trên cho cả 3 tầng."},{"key":"c","text":"Máy in mạng có thể kết nối vào bất kỳ cổng nào của Switch, không nhất thiết phải cắm trực tiếp vào Router."},{"key":"d","text":"Nên đặt mật khẩu khác nhau và áp dụng các chính sách bảo mật riêng biệt cho mạng Wi-Fi của nhân viên và của khách."}]'::jsonb),
  ('82bf312f-e030-5edc-81df-11b7e5fd9f96'::uuid, '12-F', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2026 – Sở GD&ĐT Bắc Ninh

Trong giờ thực hành Tin học giáo viên muốn biết mức độ hiểu bài của học sinh đến đâu nên đã đưa ra tình huống:

Cho đoạn mã CSS và HTML như trong hình và yêu cầu các học sinh đưa ra nhận xét. CSS

```html
    .title { color: red; font-family: Arial; }
    .mark { background-color: yellow; color: green; }
HTML <h1 style="color: blue" class="title">This is a Heading</h1>
    <p class="mark">This is a paragraph.</p>
```

Các học sinh đưa ra nhận xét về đoạn mã trên như sau:', '[{"key":"a","text":"Bộ chọn .title được áp dụng cho thẻ <p>."},{"key":"b","text":"Tệp CSS chứa các bộ chọn (vùng chọn) lớp."},{"key":"c","text":"Nếu giá trị class của thẻ <p> là \"mark title\", định dạng áp dụng cho đoạn văn bản là: “Màu nền vàng, phông chữ Arial, màu chữ đỏ”."},{"key":"d","text":"Thẻ <h1> có định dạng là: “Màu chữ đỏ, phông chữ Arial”."}]'::jsonb),
  ('c253dfb9-4c9a-594a-9ecd-c9733f5ced25'::uuid, '11-F-CS', 'true_false_group'::public.question_type, 'van_dung'::public.cognitive_level, 'cs'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2026 – Sở GD&ĐT Bắc Ninh

Chọn một trong hai ngôn ngữ Python hoặc C++ để xem xét đoạn chương trình sau:

**Python:**
```python
def CountInc(A, n):
    d = 1
    m = 1
    for i in range(1, n):
        if A[i] > A[i-1]:
            d = d + 1
        else:  d = 1
        if d > m: m = d
    return m
```

**C++:**
```cpp
int CountInc(int A[], int n){
    int d = 1, m = 1;
    for(int i = 1; i < n; i++){
        if (A[i] > A[i-1])
            d = d + 1;
        else
            d = 1;
        if (d > m)
            m = d;    }
    return m; }
```

Hàm trên trả về độ dài lớn nhất của một đoạn tăng liên tiếp trong mảng A. Dưới đây là một số ý kiến của học sinh:', '[{"key":"a","text":"Với A = {2, 3, 5, 4, 6, 7, 8, 1}, kết quả trả về của hàm là 4."},{"key":"b","text":"Biến d được dùng để đếm độ dài dãy tăng hiện tại mỗi khi gặp phần tử thỏa mãn điều kiện."},{"key":"c","text":"Độ phức tạp thời gian thuật toán cho hàm trên là O(1)."},{"key":"d","text":"Cần bắt đầu vòng lặp từ i = 1 để phép so sánh A[i] > A[i − 1] hợp lệ."}]'::jsonb),
  ('3ae7560c-9810-5486-9109-27bd89dff6e3'::uuid, '11-F-ICT', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'ict'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2026 – Sở GD&ĐT Bắc Ninh

Một bệnh viện xây dựng cơ sở dữ liệu để quản lý bệnh nhân và lịch khám. CSDL gồm 3 bảng:

• BENH_NHAN: MaBN, HoTen, NgaySinh, GioiTinh

• BAC_SI: MaBS, HoTen, ChuyenKhoa

• LICH_KHAM: MaBN, MaBS, NgayKham, Khoa, KetQua Các nhận định về việc khai thác CSDL:', '[{"key":"a","text":"Trường MaBN trong bảng LICH_KHAM là khóa chính của bảng này."},{"key":"b","text":"Nếu một bệnh nhân mới chưa có thông tin trong CSDL đến khám, phải nhập dữ liệu bệnh nhân vào bảng BENH_NHAN trước, sau đó mới nhập thông tin khám vào bảng LICH_KHAM."},{"key":"c","text":"Hai bảng LICH_KHAM và BAC_SI tham gia truy vấn thông tin bác sĩ được liên kết bằng biểu thức: LICH_KHAM.MaBS = BAC_SI.MaBS"},{"key":"d","text":"Để trích xuất danh sách tên bác sĩ và ngày khám của bệnh nhân MaBN = “BN-05”, cần truy xuất dữ liệu từ cả 3 bảng."}]'::jsonb),
  ('ff6ae826-5830-55c0-be25-73b2f3087e17'::uuid, '12-F', 'true_false_group'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2026 – Sở GD&ĐT Bắc Ninh

Nhóm của Lan phải làm một bài thu hoạch thiết kế chức năng đăng ký khóa học trực tuyến, Lan được giao tạo biểu mẫu đăng ký, bạn đã tạo tệp "dangky_khoahoc.html" với biểu mẫu gồm các thành phần:

• Ô text để nhập họ tên (name="hoten")

• Ô email để nhập địa chỉ email (name="email")

• Ô <textarea> để nhập ghi chú thêm

• Nút "Đăng ký" để gửi biểu mẫu bằng phương thức POST Một số bạn đưa ra nhận xét về biểu mẫu này:', '[{"key":"a","text":"Ô text email có thuộc tính type = \"email\", trình duyệt sẽ kiểm tra cú pháp email khi gửi dữ liệu."},{"key":"b","text":"Người dùng có thể nhập nhiều dòng, xuống dòng trong <textarea>, nhưng <input type=\"text\"> chỉ nhận 1 dòng."},{"key":"c","text":"Nếu muốn ô <textarea> có nội dung mặc định khi mở biểu mẫu, phải dùng thuộc tính value."},{"key":"d","text":"Khi mở tệp \"dangky_khoahoc.html\" bằng trình duyệt, ô text hoten hiển thị dòng chữ \"Nhập họ tên\" nhờ thuộc tính placeholder."}]'::jsonb),
  ('76de2437-6c04-5f7f-8b72-26981fc2e0b6'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Bắc Ninh

Giao thức truyền thông nào thường được sử dụng để truy cập website trong các giao thức sau?', '[{"key":"A","text":"FTP"},{"key":"B","text":"SNMP"},{"key":"C","text":"SMTP"},{"key":"D","text":"HTTP"}]'::jsonb),
  ('d02b3630-e257-50b0-9774-3bbff35b6be8'::uuid, '12-B', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Bắc Ninh

Bạn có một mạng LAN, các máy tính không thể "nhìn thấy" nhau trong Mạng (Network) trên Windows. Để xử lý tình huống này, hành động nào được ưu tiên trước tiên trong những phương án dưới đây?', '[{"key":"A","text":"Đổi toàn bộ địa chỉ IP."},{"key":"B","text":"Khởi động lại tất cả các máy."},{"key":"C","text":"Kiểm tra xem các máy có bật tính năng chia sẻ mạng nội bộ hay chưa."},{"key":"D","text":"Cài đặt lại hệ điều hành."}]'::jsonb),
  ('eb41066d-85a3-5795-a3d1-b8e94e44e67c'::uuid, '12-A', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Bắc Ninh

Phương án nào dưới đây là một ví dụ về trợ lý ảo phổ biến hiện nay?', '[{"key":"A","text":"Photoshop."},{"key":"B","text":"Google Assistant."},{"key":"C","text":"Excel."},{"key":"D","text":"Chrome."}]'::jsonb),
  ('5714b5c8-38d4-5304-9134-62e6701f8612'::uuid, '10-F', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Bắc Ninh

Chọn một trong hai ngôn ngữ Python hoặc C++ để xem xét đoạn chương trình sau:

**Python:**
```python
n = int(input())
sum = 0
while n > 0:
    sum += n % 10
    n = n // 10
print(sum)
```

**C++:**
```cpp
int n, sum = 0;
cin >> n;
while (n > 0) {
    sum += n % 10;
    n = n / 10;}
cout << sum;
```

Phương án nào dưới đây là kết quả hiển thị trên màn hình sau khi thực hiện đoạn chương trình trên với n=1234?', '[{"key":"A","text":"10"},{"key":"B","text":"7"},{"key":"C","text":"6"},{"key":"D","text":"15"}]'::jsonb),
  ('7593432e-a5c8-57c6-bd98-86c288a41f86'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Bắc Ninh

Thẻ nào trong những phương án dưới đây được dùng để tạo danh sách không có thứ tự?', '[{"key":"A","text":"<li>"},{"key":"B","text":"<ol>"},{"key":"C","text":"<ul>"},{"key":"D","text":"<td>"}]'::jsonb),
  ('2909bc8d-1bcd-5509-b051-6e59b6d666e5'::uuid, '12-D', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Bắc Ninh

Một bài đăng quảng cáo về sữa giả đang thu hút sự chú ý trên mạng xã hội Facebook. Bạn nhận thấy sản phẩm này không có nguồn gốc rõ ràng. Cách làm nào trong những cách dưới đây là phù hợp nhất?', '[{"key":"A","text":"Không làm gì vì đó là quyền tự do của người bán."},{"key":"B","text":"Đưa ra thông tin về nguy cơ của sản phẩm giả và khuyến cáo mọi người thận trọng trước khi mua."},{"key":"C","text":"Tiếp tục chia sẻ bài đăng đó để tăng độ phổ biến cho sản phẩm."},{"key":"D","text":"Lên tiếng chỉ trích và gây căng thẳng với người bán."}]'::jsonb),
  ('afea911e-8976-5d6a-b825-023a2514b8bf'::uuid, '12-G', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Bắc Ninh

Phương án hành động nào phù hợp nhất mà một nhân viên hỗ trợ kỹ thuật phải làm khi người dùng gặp vấn đề với máy tính?', '[{"key":"A","text":"Đưa ra hướng dẫn sử dụng phần mềm."},{"key":"B","text":"Giải quyết các sự cố phần cứng và phần mềm của máy tính."},{"key":"C","text":"Phân tích hệ thống và lập kế hoạch nâng cấp."},{"key":"D","text":"Phát triển phần mềm giúp cải thiện hiệu suất máy tính."}]'::jsonb),
  ('689bc7f1-4377-5900-bcba-54e837b3fce6'::uuid, '12-G', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Bắc Ninh

Phương án nào dưới đây là một trong những vai trò chính của AI?', '[{"key":"A","text":"Thiết kế giao diện người dùng."},{"key":"B","text":"Cài đặt hệ điều hành."},{"key":"C","text":"Hỗ trợ ra quyết định dựa trên dữ liệu."},{"key":"D","text":"Bảo trì phần cứng."}]'::jsonb),
  ('ff30a7e5-9880-536a-a7e3-727ca76102b0'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Bắc Ninh

Cần thêm thẻ nào vào phần <head> để trình duyệt hiển thị tiêu đề trang web?', '[{"key":"A","text":"<body>"},{"key":"B","text":"<meta>"},{"key":"C","text":"<title>"},{"key":"D","text":"<h1>"}]'::jsonb),
  ('e2b15e60-6b1a-587e-9c76-f73f0fb3f7bf'::uuid, '12-B', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Bắc Ninh

Một trường học có 03 phòng máy, mỗi phòng máy có 25 máy tính để bàn được thiết kế mạng dây theo sơ đồ sau:

Ghi chú:

PM: Phòng máy; MT: Máy tính Sau đây là một số nhận xét về phương án thiết kế mạng trên:', '[{"key":"a","text":"Máy tính ở các phòng máy có thể truy cập vào Internet."},{"key":"b","text":"Các máy tính ở cùng một phòng được kết nối thành một mạng LAN."},{"key":"c","text":"Máy tính ở các phòng khác nhau không thể chia sẻ tệp với nhau khi ngắt kết nối Internet với Router."},{"key":"d","text":"Việc gán địa chỉ IP tĩnh cho từng máy tính trong mạng LAN của các phòng máy giúp quản lý thiết bị dễ dàng hơn và tránh xung đột địa chỉ IP so với sử dụng IP tự động."}]'::jsonb),
  ('193d8ef2-4a4a-5435-b48c-97cfcf850040'::uuid, '12-F-CS', 'true_false_group'::public.question_type, 'van_dung'::public.cognitive_level, 'cs'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Bắc Ninh

Lan là một học sinh thường xuyên xem video học tập trên YouTube. Mỗi khi xem xong một video, YouTube lại tự động gợi ý các video khác có nội dung liên quan, thậm chí còn có phụ đề tự động ngay cả khi video không có sẵn phụ đề do người đăng tải. Lan thắc mắc không biết vì sao YouTube có thể làm được điều đó. Trong một tiết học Tin học Lan có chia sẻ tình huống này với các bạn trong lớp để tham khảo thêm nhiều nhận định giải đáp cho những thắc mắc về khả năng đó của YouTube. Một số khẳng định cho rằng:', '[{"key":"a","text":"YouTube sử dụng học máy có giám sát để dự đoán sở thích người dùng dựa trên các hành vi như lượt xem và lượt thích."},{"key":"b","text":"Ngoài học có giám sát, YouTube còn áp dụng học không giám sát để phân nhóm video."},{"key":"c","text":"Trong học máy có giám sát, các hành động của người dùng như bấm vào video không thể được xem là \"nhãn\" để huấn luyện mô hình."},{"key":"d","text":"Hành vi người dùng như thời gian xem video, chủ đề quan tâm và hành động Thích/Không thích chính là dữ liệu đầu vào cho mô hình học có giám sát trên YouTube."}]'::jsonb),
  ('81fa9ed6-1d91-5759-b89f-fc4c06374c9b'::uuid, '12-G', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Bến Tre

Trong các dự án phát triển phần mềm giáo dục, chuyên viên Công nghệ Thông tin cần thực hiện công việc nào sau đây để giúp phần mềm không ngừng hoàn thiện và mang lại hiệu quả sử dụng cao?', '[{"key":"A","text":"Phát triển phần mềm mà không cần phản hồi từ người dùng."},{"key":"B","text":"Phát triển theo chỉ đạo từ đơn vị quản lý giáo dục."},{"key":"C","text":"Dựa vào kinh nghiệm cá nhân để phát triển."},{"key":"D","text":"Dựa vào phản hồi của người dùng và cập nhật liên tục."}]'::jsonb),
  ('2e0cca4d-4b47-5583-8903-bd9428c9c77f'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Bến Tre

Để tạo một tiêu đề chính (heading cấp 1) trong HTML, cú pháp nào sau đây là chính xác?', '[{"key":"A","text":"<h1> Tiêu đề </h1>"},{"key":"B","text":"{h1} Tiêu đề {/h1}"},{"key":"C","text":"<h1> Tiêu đề <h1>"},{"key":"D","text":"[h1] Tiêu đề [/h1]"}]'::jsonb),
  ('b18bed00-2bd2-5505-85fb-9c30d4de4c24'::uuid, '11-F-CS', 'true_false_group'::public.question_type, 'van_dung'::public.cognitive_level, 'cs'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Bến Tre

Hà đang thực hiện một bài tập lập trình trong một khóa học. Cô viết một hàm để tính tổng các số chẵn trong một danh sách các số nguyên. Dưới đây là mã nguồn của hàm:

**Python:**
```python
def sum_even(numbers):
    total = 0
    for num in numbers:
        if num % 2 == 0:
            total += num
    return total
```

**C++:**
```cpp
int sum_even(vector<int>& numbers) {
    int total = 0;
    for (int num : numbers)
        if (num % 2 == 0)
            total += num;
    return total; }
```

Một số bạn học sinh đưa ra các nhận xét sau:', '[{"key":"a","text":"Hàm trên thể hiện một thuật toán tính tổng các số chẵn trong danh sách các số nguyên."},{"key":"b","text":"Hàm tính tổng các số chẵn trong danh sách có độ phức tạp thời gian là O(n)"},{"key":"c","text":"Hàm trên chỉ tính tổng các số âm trong danh sách."},{"key":"d","text":"Nếu mảng numbers = [1, 2, 3, 4, 5] thì hàm sẽ trả về 10."}]'::jsonb),
  ('773db058-d88a-5a41-ab3b-701de72bc3ca'::uuid, '12-F-CS', 'true_false_group'::public.question_type, 'van_dung'::public.cognitive_level, 'cs'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Bến Tre

Trong một cuộc thảo luận về việc ứng dụng học máy trong lĩnh vực y tế, cụ thể là hỗ trợ bác sĩ chẩn đoán bệnh thông qua hình ảnh y tế như MRI, CT scan và X-quang. Các chuyên gia trong lĩnh vực công nghệ và y khoa tham gia đã đưa ra những nhận xét đa chiều về khả năng và những thách thức liên quan đến việc sử dụng học máy trong việc chẩn đoán bệnh. Một số người có nhận xét như sau:', '[{"key":"a","text":"Học máy có khả năng phân tích hình ảnh y tế để giúp bác sĩ phát hiện các dấu hiệu bệnh."},{"key":"b","text":"Học máy chỉ làm việc với dữ liệu hình ảnh và không thể sử dụng dữ liệu từ các nguồn khác như báo cáo y tế hoặc thông tin văn bản."},{"key":"c","text":"Học máy có thể cải thiện độ chính xác trong chẩn đoán bệnh bằng cách học từ dữ liệu hình ảnh và bệnh án lịch sử."},{"key":"d","text":"Việc ứng dụng học máy trong chẩn đoán bệnh thông qua hình ảnh y tế có thể giúp bác sĩ đưa ra quyết định nhanh chóng, nhưng không phải lúc nào cũng đảm bảo chính xác 100%."}]'::jsonb),
  ('9487146a-4b4c-5aaf-9fa8-c416beb21544'::uuid, '12-G', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – THPT Chuyên Lê Quý Đôn (Ninh Thuận)

Một phần mềm ứng dụng trên một máy tính không khởi động được với thông báo lỗi hiện lên màn hình. Khắc phục sự cố này là trách nhiệm của người làm nghề nào dưới đây?', '[{"key":"A","text":"Quản trị mạng."},{"key":"B","text":"Bảo mật hệ thống thông tin."},{"key":"C","text":"Sửa chữa và bảo trì máy tính."},{"key":"D","text":"Quản trị hệ thống."}]'::jsonb),
  ('6bc50cd0-67a1-5b3b-80db-91a14abdf04e'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – THPT Chuyên Lê Quý Đôn (Ninh Thuận)

Phát biểu nào dưới đây là đúng khi nói về thuật ngữ “Deepfake” trong ứng dụng trí tuệ nhân tạo?', '[{"key":"A","text":"Deepfake là ứng dụng trí tuệ nhân tạo trong lĩnh vực giáo dục."},{"key":"B","text":"Deepfake là phần mềm dạy học trực tuyến sử dụng AI."},{"key":"C","text":"Deepfake là nội dung giả mạo (hình ảnh, âm thanh, video, ...) mà con người rất khó nhận biết là giả."},{"key":"D","text":"Deepfake là một loại vi rút máy tính nguy hiểm."}]'::jsonb),
  ('398b2d1e-d47a-5090-954c-cf7356972db9'::uuid, '12-G', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – THPT Chuyên Lê Quý Đôn (Ninh Thuận)

Để trở thành chuyên viên quản trị mạng, học viên cần trang bị kiến thức nào dưới đây?', '[{"key":"A","text":"Phân tích dữ liệu và marketing."},{"key":"B","text":"Kĩ thuật phần mềm và thiết kế đồ họa."},{"key":"C","text":"Hệ điều hành mạng, thiết bị mạng, giao thức mạng."},{"key":"D","text":"Lập trình ứng dụng di động."}]'::jsonb),
  ('d50f137b-fe4a-54af-b872-0a8956ce0d1a'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – THPT Chuyên Lê Quý Đôn (Ninh Thuận)

Đoạn mã HTML nào sau đây phù hợp để tạo nút chọn có nhãn “Nam” và nút chọn có nhãn “Nữ” trên biểu mẫu, và chỉ cho phép người dùng chọn được một mục chọn?', '[{"key":"A","text":"<input type=”option” name=”Gender” value=”1”>Nam <input type=”option” name=”Gender” value=”0”>Nữ"},{"key":"B","text":"<input type=”radio” name=”Male” value=”1”>Nam <input type=”radio” name=”Female” value=”0”>Nữ"},{"key":"C","text":"<input type=”radio” name=”Gender” value=”1”>Nam <input type=”radio” name=”Gender” value=”0”>Nữ"},{"key":"D","text":"<input type=”option” name=”Male” value=”1”>Nam <input type=”option” name=”Female” value=”0”>Nữ"}]'::jsonb),
  ('f3461386-db16-57af-a6f6-ea2707b060ce'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – THPT Chuyên Lê Quý Đôn (Ninh Thuận)

Phát biểu nào dưới đây là đúng khi nói về chức năng của Bộ chuyển mạch (Switch)?', '[{"key":"A","text":"Cung cấp kết nối không dây cho các thiết bị trong mạng LAN thông qua sóng radio."},{"key":"B","text":"Chuyển tiếp dữ liệu giữa các thiết bị trong cùng một mạng LAN dựa trên địa chỉ MAC của các thiết bị."},{"key":"C","text":"Chuyển tiếp dữ liệu giữa các thiết bị trong cùng một mạng LAN dựa trên địa chỉ IP của các thiết bị."},{"key":"D","text":"Kết nối các mạng LAN khác nhau và chuyển tiếp dữ liệu giữa chúng."}]'::jsonb),
  ('1657abda-495a-5969-94ac-c428bfdced85'::uuid, '12-F', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – THPT Chuyên Lê Quý Đôn (Ninh Thuận)

Khai báo nào sau đây được dùng để tạo “Tin học 12” in nghiêng khi hiển thị trên cửa sổ màn hình trình duyệt web?', '[{"key":"A","text":"<emphasis>Tin học 12</emphasis>"},{"key":"B","text":"<em>Tin học 12</em>"},{"key":"C","text":"<style = “i”>Tin học 12</style>"},{"key":"D","text":"<italic>Tin học 12</italic>"}]'::jsonb),
  ('c30bb97c-4d97-543f-8ebd-e31a49213cfb'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – THPT Chuyên Lê Quý Đôn (Ninh Thuận)

Cho câu lệnh HTML sau đặt trong trangchu.html

```html
<a href=”gioithieu.html”><img src=”images/hinhanh.png”></a>
```

Biết rằng, tệp trangchu.hmtl, tệp gioithieu.html, và thư mục images được đặt trong cùng một thư mục. Phương án nào sau đây nêu đúng ý nghĩa câu lệnh trên?', '[{"key":"A","text":"Câu lệnh chèn ảnh hinhanh.png từ tệp gioithieu.html vào trang trangchu.html"},{"key":"B","text":"Câu lệnh hiển thị ảnh hinhanh.png và tự động chuyển hướng sang trang gioithieu.html khi tải trang."},{"key":"C","text":"Câu lệnh tạo liên kết từ ảnh hinhanh.png đến trang gioithieu.html."},{"key":"D","text":"Câu lệnh chỉ hiển thị ảnh hinhanh.png mà không tạo liên kết đến trang khác."}]'::jsonb),
  ('733fb58f-d33e-5b39-bf0d-6ec5c56225a3'::uuid, '12-D', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – THPT Chuyên Lê Quý Đôn (Ninh Thuận)

Phát biểu nào dưới đây là đúng khi nói về ưu điểm của giao tiếp qua không gian mạng?', '[{"key":"A","text":"Các cuộc trò chuyện trực tuyến đều tự động được mã hóa mà không cần thêm biện pháp bảo mật."},{"key":"B","text":"Giao tiếp trên mạng luôn đảm bảo sự riêng tư tuyệt đối."},{"key":"C","text":"Mọi thông tin chia sẻ trên mạng đều đã được kiểm chứng."},{"key":"D","text":"Có thể dễ dàng kết nối và trao đổi thông tin với nhiều người bất cứ đâu, vào bất kỳ thời điểm nào."}]'::jsonb),
  ('8724711a-4ddc-52e3-867c-7048df76c58e'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – THPT Chuyên Lê Quý Đôn (Ninh Thuận)

Phát biểu nào sau đây KHÔNG phải là chức năng của giao thức mạng?', '[{"key":"A","text":"Cung cấp phần cứng để kết nối các thiết bị mạng."},{"key":"B","text":"Định tuyến và chuyển tiếp gói tin trong mạng."},{"key":"C","text":"Bảo vệ dữ liệu và đảm bảo độ tin cậy khi truyền dữ liệu."},{"key":"D","text":"Quy định cách đóng gói và trao đổi dữ liệu giữa các thiết bị trong mạng."}]'::jsonb),
  ('8593c09d-6b3a-5d75-9910-33751e802d4b'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – THPT Chuyên Lê Quý Đôn (Ninh Thuận)

Trong HTML, cặp thẻ nào sau đây lồng nhau đúng cách?', '[{"key":"A","text":"<span><a></span></a>"},{"key":"B","text":"<ol><li></li></ol>"},{"key":"C","text":"<tr><table></table></tr>"},{"key":"D","text":"<ul><li></ul></li>"}]'::jsonb),
  ('bd60ac5f-6514-542d-a706-de5dd88db38f'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – THPT Chuyên Lê Quý Đôn (Ninh Thuận)

Thuộc tính nào sau đây là bắt buộc phải có trong thẻ <audio>?', '[{"key":"A","text":"autoplay"},{"key":"B","text":"src"},{"key":"C","text":"<p>"},{"key":"D","text":"controls"}]'::jsonb),
  ('8c8b93a9-0edc-5a68-b8ed-583adea61158'::uuid, '10-F', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – THPT Chuyên Lê Quý Đôn (Ninh Thuận)

Chọn một trong hai ngôn ngữ Python hoặc C++ để xem xét đoạn chương trình sau:

**Python:**
```python
def xuli(A,n):
    res = 0
    for ai in A:
        res += ai
    return res
```

**C++:**
```cpp
int xuli(int A[], int n){
    int res = 0;
    for(int i=0;i<n;++i)
        res += A[i];
    return res;}
```

Cho mảng A = {10, -3, 25, 0, 7}. Kết quả nào dưới đây là giá trị trả về khi lời gọi hàm xuli(A,5) đặt đúng vị trí?', '[{"key":"A","text":"29"},{"key":"B","text":"45"},{"key":"C","text":"10"},{"key":"D","text":"39"}]'::jsonb),
  ('d422fd33-e9cc-54c0-9118-bc98fa4aa0cc'::uuid, '12-D', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – THPT Chuyên Lê Quý Đôn (Ninh Thuận)

Phát biểu nào dưới đây là đúng khi nói về rủi ro tiềm ẩn của giao tiếp qua không gian mạng?', '[{"key":"A","text":"Có thể lưu thông tin trò chuyện để xem lại khi cần."},{"key":"B","text":"Có thể tham gia thảo luận với nhiều người từ khắp nơi trên thế giới."},{"key":"C","text":"Dễ bị hiểu làm do thiếu ngôn ngữ cơ thể và sắc thái giọng nói."},{"key":"D","text":"Giao tiếp linh hoạt, không bị giới hạn bởi thời gian hay địa điểm."}]'::jsonb),
  ('a8ed26ec-7e09-50f7-8f73-b40a854bc1fd'::uuid, '12-D', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – THPT Chuyên Lê Quý Đôn (Ninh Thuận)

Hành vi nào sau đây KHÔNG thể hiện tính nhân văn khi giao tiếp qua không gian mạng?', '[{"key":"A","text":"Chia sẻ bài viết để động viên người đang gặp khó khăn bằng lời lẽ chân thành."},{"key":"B","text":"Dùng biểu tượng cảm xúc phù hợp để thể hiện sự đồng cảm."},{"key":"C","text":"Cố ý nói xấu, vu khống người khác qua bình luận."},{"key":"D","text":"Tôn trọng ý kiến khác biệt và từ chối một cách lịch sự khi không đồng tình."}]'::jsonb),
  ('77ff5c48-88a8-5502-a56b-3460c4cb42ff'::uuid, '12-F', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – THPT Chuyên Lê Quý Đôn (Ninh Thuận)

Đoạn mã HTML nào dưới đây là đúng để thiết lập màu chữ cho cụm từ “Tin học 12” thành xanh dương?', '[{"key":"A","text":"<p style=”color:blue”>Tin học 12</p>"},{"key":"B","text":"<p color=”blue”>Tin học 12</p>"},{"key":"C","text":"<p style=”font-color:blue”>Tin học 12</p>"},{"key":"D","text":"<p style=”color=blue”>Tin học 12</p>"}]'::jsonb),
  ('ca72f2e7-c1c1-5fa4-b189-60171bded1d1'::uuid, '12-B', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – THPT Chuyên Lê Quý Đôn (Ninh Thuận)

Một phòng máy tính của nhà trường được kết nối mạng LAN giữa 01 máy giáo viên (GV) và các máy học sinh (HS). GV chia sẻ ổ đĩa D trên máy tính của mình, là nơi lưu tất cả bài tập và tài liệu tham khảo cần gửi đến HS. Tuy nhiên, một học sinh vô tình xóa một tệp trong ổ đĩa D của máy GV, điều này gây ảnh hưởng đến việc sử dụng tài liệu của các học sinh khác. Phương án nào sau đây giúp GV thiết lập quyền truy cập ổ đĩa D trên máy tính của mình để đảm bảo HS chỉ có thể đọc tài liệu mà không thực hiện được thao tác chỉnh sửa hoặc xóa dữ liệu?', '[{"key":"A","text":"Change"},{"key":"B","text":"Read"},{"key":"C","text":"Full Control"},{"key":"D","text":"Write"}]'::jsonb),
  ('aede436e-191d-550f-a063-90fb40a46178'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – THPT Chuyên Lê Quý Đôn (Ninh Thuận)

Phát biểu nào dưới đây là đúng khi nói về vai trò của Bộ giao tiếp mạng (NIC) trong mạng máy tính?', '[{"key":"A","text":"NIC được dùng để kết nối các thiết bị đầu cuối trong mạng máy tính."},{"key":"B","text":"NIC là phần mềm điều khiển và quản lí các thiết bị mạng trong hệ thống."},{"key":"C","text":"NIC có chức năng kết nối thiết bị đầu cuối với mạng Internet qua cổng mạng."},{"key":"D","text":"NIC là thiết bị phần cứng có chức năng truyền và nhận dữ liệu qua cáp mạng hoặc sóng vô tuyến."}]'::jsonb),
  ('1f6f7e5b-741b-5741-b0d3-0c3399671011'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – THPT Chuyên Lê Quý Đôn (Ninh Thuận)

Phát biểu nào dưới đây là đúng khi nói về Trí tuệ nhân tạo mạnh (AI mạnh hay AI rộng)?', '[{"key":"A","text":"Có tri thức toàn diện và khả năng hành động có ý thức như con người."},{"key":"B","text":"Đã được ứng dụng rộng rãi trong đời sống hiện nay."},{"key":"C","text":"Có khả năng tự học nhưng chỉ giới hạn trong một số lĩnh vực."},{"key":"D","text":"Luôn cần sự hỗ trợ của con người trong mọi tác vụ."}]'::jsonb),
  ('e09a59ad-4e75-5bbf-a88c-1b39792c46c1'::uuid, '12-F', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – THPT Chuyên Lê Quý Đôn (Ninh Thuận)

Phát biểu nào dưới đây mô tả đúng về màu chữ của văn bản được hiển thị khi thực hiện đoạn mã HTML sau?

```html
<head><style>
p.yellow{background-color: yellow; color: red;}
p.blue{background-color:blue;color:white;}
p{background-color: grey; color: green;}
</style></head>
<body>
<p class=”yellow”>Tin học 12</p>
   </body>
```', '[{"key":"A","text":"Chữ màu đỏ."},{"key":"B","text":"Chữ màu vàng."},{"key":"C","text":"Chữ màu xanh dương."},{"key":"D","text":"Chữ màu xám."}]'::jsonb),
  ('4287169d-a97e-53a6-9731-c86363205d11'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – THPT Chuyên Lê Quý Đôn (Ninh Thuận)

Phát biểu nào dưới đây là đúng khi nói về ứng dụng trí tuệ nhân tạo (AI) trong việc nâng cao hiệu quả vận hành của hệ thống xe tự hành trong lĩnh vực vận tải?', '[{"key":"A","text":"AI tự động lập kế hoạch bảo dưỡng và kiểm tra xe."},{"key":"B","text":"AI có thể phân tích và dự đoán điều kiện giao thông để tối ưu hóa lộ trình di chuyển."},{"key":"C","text":"AI giúp tăng cường khả năng nhận diện khuôn mặt của người lái xe."},{"key":"D","text":"AI có thể tự động phát hiện và sửa chữa các lỗi phần mềm trong hệ thống xe tự hành."}]'::jsonb),
  ('d65e8989-b397-55a0-ae92-713e47ba5579'::uuid, '12-G', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – THPT Chuyên Lê Quý Đôn (Ninh Thuận)

Ngành nào trong lĩnh vực Công nghệ thông tin phù hợp nhất với người có kĩ năng phân tích dữ liệu và thích làm việc với số liệu?', '[{"key":"A","text":"Thiết kế đồ họa"},{"key":"B","text":"Khoa học dữ liệu"},{"key":"C","text":"Quản trị mạng."},{"key":"D","text":"Phát triển phần mềm."}]'::jsonb),
  ('e7b5bc20-6abb-5c86-a1f1-2d0d96a967c5'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – THPT Chuyên Lê Quý Đôn (Ninh Thuận)

Ứng dụng nào dưới đây là của trí tuệ nhân tạo trong điều khiển tự động?', '[{"key":"A","text":"Phát triển các phần mềm xử lý âm thanh."},{"key":"B","text":"Giám sát sản phẩm lỗi trong dây chuyền sản xuất."},{"key":"C","text":"Phát triển nhân vật điện tử có nhân vật AI."},{"key":"D","text":"Cải thiện khả năng làm việc của hệ thống máy tính."}]'::jsonb),
  ('5bc52894-3335-59ea-a483-d0652ef6948f'::uuid, '11-F', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – THPT Chuyên Lê Quý Đôn (Ninh Thuận)

Để hỗ trợ quản lý thông tin về hoạt động mượn trả sách tại thư viện của một trường trung học phổ thông, một cơ sở dữ liệu quan hệ được xây dựng với 3 bảng có cấu trúc như sau:

• SACH (MaSach, TenSach, TacGia, TheLoai) lưu thông tin: mã sách, tên sách, tác giả, thể loại sách.

• DOCGIA (MaDG, HoTen, DiaChi) lưu thông tin: mã độc giả, họ tên, địa chỉ.

• MUONSACH (MaSach, MaDG, NgayMuon, NgayTra) lưu thông tin: mã sách, mã độc giả, ngày mượn, ngày trả. Một độc giả có thể mượn nhiều cuốn sách, và một cuốn sách có thể được mượn nhiều lần bởi cùng một độc giả vào những thời điểm khác nhau. Khi tìm hiểu về cơ sở dữ liệu trên, một số bạn học sinh đã đưa ra các nhận xét sau:', '[{"key":"a","text":"MaSach là khóa ngoại của bảng MUONSACH."},{"key":"b","text":"Bộ ba thuộc tính MaSach, MaDG, và NgayMuon tạo thành khóa chính của bảng MUONSACH, vì một cuốn sách có thể được mượn nhiều lần bởi cùng một độc giả vào những thời điểm khác nhau."},{"key":"c","text":"Để liệt kê tên sách và ngày mượn của độc giả có MaDG là “D01”, ta có thể sử dụng câu lệnh SQL sau:\n\n```sql\nSELECT TenSach,NgayMuon\nFROM MUONSACH, SACH\nWHERE MaDG = “D01”\n```"},{"key":"d","text":"Mỗi cột trong bảng DOCGIA là một bản ghi lưu thông tin về một độc giả."}]'::jsonb),
  ('e9a992a0-bf9e-5b5a-8ac7-e7066613b7cc'::uuid, '12-B', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – THPT Chuyên Lê Quý Đôn (Ninh Thuận)

Một trường Trung học phổ thông vừa được đầu tư thêm một phòng máy thực hành Tin học gồm 41 máy tính và 01 máy in, trong đó có 01 máy tính cho giáo viên và 40 máy tính cho học sinh. Các máy tính được kết nối với nhau bằng dây cáp mạng; máy in được kết nối với máy tính của giáo viên. Toàn bộ các máy tính đều chưa thể truy cập Internet. Để việc thực hành của học sinh được thuận lợi, giáo viên đã chia sẻ thư mục “Bài thực hành” trên máy tính của mình và cấp quyền truy cập “Read” cho thư mục này. Sau đây là ý kiến của một số học sinh:', '[{"key":"a","text":"Học sinh có thể in bài tập từ máy tính của mình nếu máy in trên máy giáo viên được chia sẻ trong mạng LAN và được cấp quyền truy cập."},{"key":"b","text":"Thư mục “Bài thực hành” được cấp quyền truy cập “Read”, do đó, học sinh có thể xem, xóa, và chỉnh sửa các tệp có trong thư mục này."},{"key":"c","text":"Các máy tính trong phòng thực hành được kết nối với nhau thông qua Switch, tạo thành một mạng LAN."},{"key":"d","text":"Để học sinh có thể chỉnh sửa các tệp trong thư mục “Bài thực hành”, giáo viên cần cấp quyền truy cập “Read” cho thư mục này."}]'::jsonb),
  ('b4002d91-507e-5399-8c29-cc5dbaeab7e8'::uuid, '12-F-CS', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'cs'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – THPT Chuyên Lê Quý Đôn (Ninh Thuận)

Một nền tảng thương mại điện tử thu thập dữ liệu hành vi người dùng khi truy cập ứng dụng, bao gồm: các sản phẩm đã xem, từ khóa tìm kiếm, thời gian xem từng mặt hàng, tần suất mua hàng và đánh giá sản phẩm. Khi người dùng mới đăng kí tài khoản, nền tảng có thể gợi ý một số sản phẩm phổ biến hoặc để người dùng chọn danh mục quan tâm. Sau đó, hệ thống sẽ sử dụng hành vi mua sắm để cá nhân hóa đề xuất sản phẩm cho từng người dùng. Một số bạn học sinh có ý kiến như sau:', '[{"key":"a","text":"Hệ thống có thể đưa ra đề xuất sản phẩm cho người dùng mới ngay cả khi chưa có dữ liệu hành vi mua hàng."},{"key":"b","text":"Giao diện trang chủ của nền tảng trên được thiết kế giống nhau cho mọi người dùng, không thay đổi theo hành vi cá nhân."},{"key":"c","text":"Việc nhóm người dùng theo hành vi mua sắm để cá nhân hóa các đề xuất là một ứng dụng của mô hình học máy không giám sát."},{"key":"d","text":"Tất cả người dùng nam trong độ tuổi từ 18 – 25 đều nhận cùng một danh sách đề xuất sản phẩm."}]'::jsonb),
  ('7bdd9ddb-c014-5553-ba1f-1f5d799199db'::uuid, '11-F-CS', 'true_false_group'::public.question_type, 'van_dung'::public.cognitive_level, 'cs'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – THPT Chuyên Lê Quý Đôn (Ninh Thuận)

Chọn một trong hai ngôn ngữ Python hoặc C++ để tìm hiểu một hàm cho dưới đây:

**Python:**
```python
def Cal(A, n, k):
    res = 0
    for ai in A:
        if ai < k:
            res +=1
    return res
```

**C++:**
```cpp
int Cal(int A[], int n, int k){
    int res = 0;
    for(int i=0;i<n;++i)
        if(A[i]<k)
            res += 1;
    return res;}
```

Một số bạn học sinh nhận xét về chương trình trên như sau:', '[{"key":"a","text":"Hàm trên có 3 tham số là A, n và k."},{"key":"b","text":"Với bộ dữ liệu A = {3, 7, 1, 9, 4, 2}, khi ta viết lời gọi hàm Cal(A, 6, 5) đặt đúng vị trí, kết quả của hàm sẽ trả về 0."},{"key":"c","text":"Hàm có độ phức tạp thuật toán là O(nlogn)."},{"key":"d","text":"Chương trình đếm số phần tử trong dãy A có giá trị nhỏ hơn k."}]'::jsonb),
  ('4d086e78-469d-5cf8-b97f-e49edb161b94'::uuid, '12-F-ICT', 'true_false_group'::public.question_type, 'van_dung'::public.cognitive_level, 'ict'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – THPT Chuyên Lê Quý Đôn (Ninh Thuận)

Tổ Truyền thông của Đoàn thanh niên trường được giao nhiệm vụ tạo một trang web giới thiệu các dự án tình nguyện mà nhà trường đã thực hiện. Nội dung bao gồm hình ảnh và mô tả chi tiết (dạng văn bản) của từng dự án. Sau khi thảo luận, các thành viên trong tổ đưa ra một số ý kiến như sau:', '[{"key":"a","text":"Một trang web không cho phép đưa nhiều hình ảnh."},{"key":"b","text":"Một số dự án tình nguyện có video được đăng trên Youtube. Để tiết kiệm dung lượng và đảm bảo chất lượng hiển thị, tổ Truyền thông cho rằng nên nhúng trực tiếp video từ Youtube vào trang web giới thiệu dự án thay vì tải video về và lưu trữ trên máy chủ của trang web."},{"key":"c","text":"Nội dung trong trang web giới thiệu các dự án tình nguyện bao gồm hình ảnh và mô tả chi tiết từng dự án (ở dạng văn bản). Tổ Truyền thông cho rằng việc sử dụng chức năng Bộ sưu tập (thanh trượt/bằng truyền hình ảnh) là đủ để trình bày các nội dung này trên trang web."},{"key":"d","text":"Trang web giới thiệu về dự án tình nguyện cần được thiết kế như một trang con, có bài viết tóm tắt trong trang chủ và liên kết dẫn tới trang con chứa nội dung chi tiết."}]'::jsonb),
  ('592109d9-1887-5c90-8d06-94a17331dc2a'::uuid, '11-F-ICT', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'ict'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – THPT Chuyên Lê Quý Đôn (Ninh Thuận)

Cho cơ sở dữ liệu quản lý đăng kí môn học tại một trường đại học với 3 bảng có cấu trúc sau đây:

• SINHVIEN (MaSV, HoTen, Lop) lưu thông tin: mã sinh viên, họ tên và lớp.

• MONHOC (MaMH, TenMH, SoTinChi) lưu thông tin: mã môn học, tên môn học và số tín chỉ.

• DANGKY (MaSV, MaMH, HocKy) lưu thông tin: mã sinh viên, mã môn học và học kì đăng kí. Một số bạn học sinh có nhận xét về việc sử dụng các phần mềm khai thác cơ sở dữ liệu trên như sau:', '[{"key":"a","text":"Học viên Trần Văn Nâu (đã có trong cơ sở dữ liệu với MaSV là SV01) đăng kí học môn Tin học văn phòng (đã có trong cơ sở dữ liệu với MaMH là VP01), vậy, bộ dữ liệu cần nhập vào bảng DANGKY là (“SV01”, “VP01”)."},{"key":"b","text":"Phần mềm bảng tính Excel có tính năng lọc dữ liệu, cho phép hiển thị danh sách sinh viên thuộc một lớp cụ thể."},{"key":"c","text":"Trong phần mềm quản trị cơ sở dữ liệu, để lấy danh sách tên những môn học mà sinh viên có MaSV “SV01” đã đăng kí, cần thực hiện truy vấn có liên kết hai bảng MONHOC và DANGKY thông qua trường khóa."},{"key":"d","text":"Nếu bảng DANGKY được lưu trên một bảng tính Excel, có thể sử dụng hàm COUNT để đếm số lượng sinh viên đã đăng kí học môn “Tin học văn phòng”."}]'::jsonb),
  ('df0761b5-c522-526c-bfde-26b34bb4de49'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát chất lượng lần 1 (2024–2025) – THPT Phan Chu Trinh (Ninh Thuận)

Bạn muốn nhúng một video vào trang web. Mã HTML nào đúng?', '[{"key":"A","text":"<video link=\"video.mp4\" play></video>"},{"key":"B","text":"<mp4 src=\"video.mp4\" controls></mp4>"},{"key":"C","text":"<media src=\"video.mp4\" controls></media>"},{"key":"D","text":"<video src=\"video.mp4\" controls></video>"}]'::jsonb),
  ('89a57073-0ddd-5039-8dd4-2ce675475e11'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát chất lượng lần 1 (2024–2025) – THPT Phan Chu Trinh (Ninh Thuận)

Trí tuệ nhân tạo có thể hoạt động hiệu quả nhất khi nào?', '[{"key":"A","text":"Khi không cần cập nhật mới."},{"key":"B","text":"Khi được lập trình theo một quy trình cố định."},{"key":"C","text":"Khi có dữ liệu đầy đủ để huấn luyện mô hình."},{"key":"D","text":"Khi không có dữ liệu đầu vào."}]'::jsonb),
  ('71773250-e26f-512e-812f-1e0c3e4ac3bf'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát chất lượng lần 1 (2024–2025) – THPT Phan Chu Trinh (Ninh Thuận)

AI được sử dụng trong lĩnh vực y tế để làm gì?', '[{"key":"A","text":"Giảm số lượng bác sĩ tại bệnh viện."},{"key":"B","text":"Loại bỏ hoàn toàn sai sót trong y học."},{"key":"C","text":"Chẩn đoán bệnh và đề xuất phương pháp điều trị."},{"key":"D","text":"Tự động phẫu thuật mà không cần con người."}]'::jsonb),
  ('b8212799-bed5-5965-86fe-1f06e6a40b8d'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát chất lượng lần 1 (2024–2025) – THPT Phan Chu Trinh (Ninh Thuận)

Thuộc tính border-radius trong CSS dùng để làm gì?', '[{"key":"A","text":"Tăng khoảng cách giữa các chữ cái."},{"key":"B","text":"Tạo hiệu ứng bóng cho phần tử."},{"key":"C","text":"Làm bo tròn các góc của phần tử."},{"key":"D","text":"Tạo đường viền gạch ngang."}]'::jsonb),
  ('815d7ce9-553c-5f60-8a36-002548c66c4f'::uuid, '12-A', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát chất lượng lần 1 (2024–2025) – THPT Phan Chu Trinh (Ninh Thuận)

Sự phát triển mạnh mẽ của trí tuệ nhân tạo (AI) có thể dẫn đến nguy cơ nào trong tương lai?', '[{"key":"A","text":"Gia tăng năng suất lao động."},{"key":"B","text":"Tăng cường bảo mật thông tin."},{"key":"C","text":"Cải thiện chất lượng dịch vụ y tế."},{"key":"D","text":"Mất kiểm soát đối với AI."}]'::jsonb),
  ('6bd2311a-b69e-5f21-b227-82c187b6aa08'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát chất lượng lần 1 (2024–2025) – THPT Phan Chu Trinh (Ninh Thuận)

Khi sử dụng thẻ <img>, tại sao nên có thuộc tính alt?', '[{"key":"A","text":"Để làm ảnh động."},{"key":"B","text":"Để đặt liên kết cho hình ảnh."},{"key":"C","text":"Không có tác dụng gì đặc biệt."},{"key":"D","text":"Để hiển thị mô tả hình ảnh khi ảnh không tải được."}]'::jsonb),
  ('6f8d207b-9120-52be-afc6-7ae894c1f01c'::uuid, '12-D', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát chất lượng lần 1 (2024–2025) – THPT Phan Chu Trinh (Ninh Thuận)

Tình huống nào dưới đây thể hiện sự ứng xử có nhân văn khi giao tiếp trên mạng?', '[{"key":"A","text":"Chia sẻ tin tức giật gân mà không cần kiểm chứng."},{"key":"B","text":"Đưa thông tin cá nhân của người khác lên mạng khi chưa có sự đồng ý."},{"key":"C","text":"Sử dụng lời lẽ xúc phạm khi tranh luận."},{"key":"D","text":"Giúp đỡ người khác tìm kiếm thông tin chính xác."}]'::jsonb),
  ('de68ccc4-5382-53da-91ae-d4b420a00c09'::uuid, '12-D', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát chất lượng lần 1 (2024–2025) – THPT Phan Chu Trinh (Ninh Thuận)

Việc nặc danh khi giao tiếp trên mạng có thể dẫn đến hậu quả gì?', '[{"key":"A","text":"Dễ gây ra các hành vi tiêu cực như bắt nạt trực tuyến."},{"key":"B","text":"Không có tác động gì đến chất lượng giao tiếp."},{"key":"C","text":"Tăng tính bảo mật cho người dùng."},{"key":"D","text":"Giúp tăng tính minh bạch khi thảo luận."}]'::jsonb),
  ('c6cef007-83ba-59d6-9faf-c9c21b724a75'::uuid, '12-F', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát chất lượng lần 1 (2024–2025) – THPT Phan Chu Trinh (Ninh Thuận)

Giả sử bạn có đoạn HTML:

```html
<p class="intro">Chào mừng bạn!</p>
```

Cách nào đúng để làm chữ in đậm cho đoạn văn trên?', '[{"key":"A","text":"p.intro { font-weight: bold; }"},{"key":"B","text":"#intro { font-weight: bold; }"},{"key":"C","text":"p { font-weight: bold; }"},{"key":"D","text":".intro { font-weight: bold; }"}]'::jsonb),
  ('2dca68ef-938e-50d0-bd8c-ab0a2d69a73c'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát chất lượng lần 1 (2024–2025) – THPT Phan Chu Trinh (Ninh Thuận)

Thẻ <form> trong HTML được sử dụng để làm gì?', '[{"key":"A","text":"Hiển thị hình ảnh."},{"key":"B","text":"Tạo mẫu biểu nhập dữ liệu."},{"key":"C","text":"Tạo danh sách."},{"key":"D","text":"Định dạng văn bản."}]'::jsonb),
  ('e8773844-73d5-5c11-b07c-48f9b2ce671b'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát chất lượng lần 1 (2024–2025) – THPT Phan Chu Trinh (Ninh Thuận)

Giao thức TCP/IP giúp gì cho việc truyền dữ liệu trên mạng?', '[{"key":"A","text":"Chặn các phần mềm độc hại trên mạng."},{"key":"B","text":"Đảm bảo dữ liệu được gửi đi đúng địa chỉ và không bị lỗi."},{"key":"C","text":"Kiểm soát tốc độ kết nối Internet."},{"key":"D","text":"Giúp kết nối các thiết bị với máy in."}]'::jsonb),
  ('b6241bd5-4121-5c41-99eb-7937d84f8fc9'::uuid, '12-B', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát chất lượng lần 1 (2024–2025) – THPT Phan Chu Trinh (Ninh Thuận)

Thiết bị nào sau đây có chức năng chuyển đổi tín hiệu từ nhà cung cấp dịch vụ Internet để kết nối với mạng nội bộ?', '[{"key":"A","text":"Modem."},{"key":"B","text":"Router.."},{"key":"C","text":"Access Point."},{"key":"D","text":"Switch."}]'::jsonb)
) AS v(id, topic_code, question_type, cognitive_level, track, content_md, options)
JOIN public.topics t ON t.code = v.topic_code
ON CONFLICT (id) DO NOTHING;

INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
SELECT v.question_id, v.correct_answer, v.explanation_md
FROM (VALUES
  ('28a9c28a-f63e-5632-bfc0-339149e3974a'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Văn bản màu xanh, in đậm, khoảng cách ngoài 10px.'),
  ('f9c34cfc-3852-5157-a0fa-788fcbb1d6c2'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Tạo 2 hàng và 3 cột.'),
  ('f6353f62-afc2-58e7-b5c5-0508c777a312'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Khả năng máy móc tự động đưa ra quyết định không cần sự giám sát của con người.'),
  ('90da9966-0078-5aef-8b73-b7a656cc4e07'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: p {color:green; font-size:20px; text-align:center;}'),
  ('1911c658-4683-5aa1-a6db-6195a68c3880'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Chia nhỏ gói tin và gán các thông tin cho mỗi gói.'),
  ('e3ab74ef-7068-5b37-a772-bb3b4b004ff6'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: <a href="https://example.com" target="_blank">Link</a>'),
  ('ff6c6dc7-f2d4-512e-8e2f-e8c7f396cfef'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Hệ thống AI tự điều chỉnh mô hình dựa trên những thông tin đã quan sát.'),
  ('a0cd8011-00fc-5db9-b9d6-9e6d5d346d06'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Kết nối và truyền dữ liệu giữa các thiết bị trong cùng mạng LAN.'),
  ('89f5ba8d-d761-563a-ae9d-7092941f79c2'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Chuẩn đoán bệnh.'),
  ('b74a101e-a5fb-5af9-9791-e54bfd63b4c2'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Tránh lan truyền thông tin sai lệch và gây hại.'),
  ('3866eb03-d5e6-5934-b246-5016c1367061'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: <img src="bacninh.jpg">'),
  ('9d732c05-bdee-5720-ac3a-284f1d18077e'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: div {color: red;}'),
  ('65ed17e1-788d-5912-98d4-e42ccd78a0e1'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: strong'),
  ('a365f823-ab0a-56fb-a825-50cbbbea4bfc'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: <input type="email" name="email" required>'),
  ('55380105-59e4-5191-b7d1-f6285a9deae9'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Router.'),
  ('fed2e51b-702e-508d-a08e-4382c7b5e89b'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: AI luôn đưa ra các quyết định hoàn toàn chính xác.'),
  ('f640021e-fcd3-5d8e-afe1-f8eacf933e47'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: div {padding-bottom: 4px; color: #778899;}'),
  ('f9b0a21e-c515-5c8f-b8a5-486df9c35d4a'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Các mô hình AI có thể xử lý thông tin phức tạp nhưng khó giải thích cách đưa ra kết quả.'),
  ('9994978f-1d71-5521-964c-843851a4d0b9'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: HTTP'),
  ('fee8122a-2bef-5c41-8fa9-c24989561337'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Gửi tin nhắn riêng giải thích thông tin đúng và khuyên kiểm chứng.'),
  ('2e297d92-7372-5da3-9a5b-9a0672f68e72'::uuid, '{"a":true,"b":false,"c":true,"d":true}'::jsonb, 'a) Đúng. b) Sai. c) Đúng. d) Đúng.'),
  ('82bf312f-e030-5edc-81df-11b7e5fd9f96'::uuid, '{"a":false,"b":true,"c":false,"d":false}'::jsonb, 'a) Sai. b) Đúng. c) Sai. d) Sai.'),
  ('c253dfb9-4c9a-594a-9ecd-c9733f5ced25'::uuid, '{"a":true,"b":true,"c":false,"d":true}'::jsonb, 'a) Đúng. b) Đúng. c) Sai. d) Đúng.'),
  ('3ae7560c-9810-5486-9109-27bd89dff6e3'::uuid, '{"a":false,"b":true,"c":true,"d":false}'::jsonb, 'a) Sai. b) Đúng. c) Đúng. d) Sai.'),
  ('ff6ae826-5830-55c0-be25-73b2f3087e17'::uuid, '{"a":true,"b":true,"c":false,"d":true}'::jsonb, 'a) Đúng. b) Đúng. c) Sai. d) Đúng.'),
  ('76de2437-6c04-5f7f-8b72-26981fc2e0b6'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: HTTP'),
  ('d02b3630-e257-50b0-9774-3bbff35b6be8'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Kiểm tra xem các máy có bật tính năng chia sẻ mạng nội bộ hay chưa.'),
  ('eb41066d-85a3-5795-a3d1-b8e94e44e67c'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Google Assistant.'),
  ('5714b5c8-38d4-5304-9134-62e6701f8612'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: 10'),
  ('7593432e-a5c8-57c6-bd98-86c288a41f86'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: <ul>'),
  ('2909bc8d-1bcd-5509-b051-6e59b6d666e5'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Đưa ra thông tin về nguy cơ của sản phẩm giả và khuyến cáo mọi người thận trọng trước khi mua.'),
  ('afea911e-8976-5d6a-b825-023a2514b8bf'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Giải quyết các sự cố phần cứng và phần mềm của máy tính.'),
  ('689bc7f1-4377-5900-bcba-54e837b3fce6'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Hỗ trợ ra quyết định dựa trên dữ liệu.'),
  ('ff30a7e5-9880-536a-a7e3-727ca76102b0'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: <title>'),
  ('e2b15e60-6b1a-587e-9c76-f73f0fb3f7bf'::uuid, '{"a":true,"b":true,"c":false,"d":true}'::jsonb, 'a) Đúng. b) Đúng. c) Sai. d) Đúng.'),
  ('193d8ef2-4a4a-5435-b48c-97cfcf850040'::uuid, '{"a":true,"b":true,"c":false,"d":true}'::jsonb, 'a) Đúng. b) Đúng. c) Sai. d) Đúng.'),
  ('81fa9ed6-1d91-5759-b89f-fc4c06374c9b'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Dựa vào phản hồi của người dùng và cập nhật liên tục.'),
  ('2e0cca4d-4b47-5583-8903-bd9428c9c77f'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: <h1> Tiêu đề </h1>'),
  ('b18bed00-2bd2-5505-85fb-9c30d4de4c24'::uuid, '{"a":true,"b":true,"c":false,"d":false}'::jsonb, 'a) Đúng. b) Đúng. c) Sai. d) Sai.'),
  ('773db058-d88a-5a41-ab3b-701de72bc3ca'::uuid, '{"a":true,"b":false,"c":true,"d":true}'::jsonb, 'a) Đúng. b) Sai. c) Đúng. d) Đúng.'),
  ('9487146a-4b4c-5aaf-9fa8-c416beb21544'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Sửa chữa và bảo trì máy tính.'),
  ('6bc50cd0-67a1-5b3b-80db-91a14abdf04e'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Deepfake là nội dung giả mạo (hình ảnh, âm thanh, video, ...) mà con người rất khó nhận biết là giả.'),
  ('398b2d1e-d47a-5090-954c-cf7356972db9'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Hệ điều hành mạng, thiết bị mạng, giao thức mạng.'),
  ('d50f137b-fe4a-54af-b872-0a8956ce0d1a'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: <input type=”radio” name=”Gender” value=”1”>Nam <input type=”radio” name=”Gender” value=”0”>Nữ'),
  ('f3461386-db16-57af-a6f6-ea2707b060ce'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Chuyển tiếp dữ liệu giữa các thiết bị trong cùng một mạng LAN dựa trên địa chỉ MAC của các thiết bị.'),
  ('1657abda-495a-5969-94ac-c428bfdced85'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: <em>Tin học 12</em>'),
  ('c30bb97c-4d97-543f-8ebd-e31a49213cfb'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Câu lệnh tạo liên kết từ ảnh hinhanh.png đến trang gioithieu.html.'),
  ('733fb58f-d33e-5b39-bf0d-6ec5c56225a3'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Có thể dễ dàng kết nối và trao đổi thông tin với nhiều người bất cứ đâu, vào bất kỳ thời điểm nào.'),
  ('8724711a-4ddc-52e3-867c-7048df76c58e'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Cung cấp phần cứng để kết nối các thiết bị mạng.'),
  ('8593c09d-6b3a-5d75-9910-33751e802d4b'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: <ol><li></li></ol>'),
  ('bd60ac5f-6514-542d-a706-de5dd88db38f'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: src'),
  ('8c8b93a9-0edc-5a68-b8ed-583adea61158'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: 39'),
  ('d422fd33-e9cc-54c0-9118-bc98fa4aa0cc'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Dễ bị hiểu làm do thiếu ngôn ngữ cơ thể và sắc thái giọng nói.'),
  ('a8ed26ec-7e09-50f7-8f73-b40a854bc1fd'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Cố ý nói xấu, vu khống người khác qua bình luận.'),
  ('77ff5c48-88a8-5502-a56b-3460c4cb42ff'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: <p style=”color:blue”>Tin học 12</p>'),
  ('ca72f2e7-c1c1-5fa4-b189-60171bded1d1'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Read'),
  ('aede436e-191d-550f-a063-90fb40a46178'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: NIC là thiết bị phần cứng có chức năng truyền và nhận dữ liệu qua cáp mạng hoặc sóng vô tuyến.'),
  ('1f6f7e5b-741b-5741-b0d3-0c3399671011'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Có tri thức toàn diện và khả năng hành động có ý thức như con người.'),
  ('e09a59ad-4e75-5bbf-a88c-1b39792c46c1'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Chữ màu đỏ.'),
  ('4287169d-a97e-53a6-9731-c86363205d11'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: AI có thể phân tích và dự đoán điều kiện giao thông để tối ưu hóa lộ trình di chuyển.'),
  ('d65e8989-b397-55a0-ae92-713e47ba5579'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Khoa học dữ liệu'),
  ('e7b5bc20-6abb-5c86-a1f1-2d0d96a967c5'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Giám sát sản phẩm lỗi trong dây chuyền sản xuất.'),
  ('5bc52894-3335-59ea-a483-d0652ef6948f'::uuid, '{"a":true,"b":true,"c":false,"d":false}'::jsonb, 'a) Đúng. b) Đúng. c) Sai. d) Sai.'),
  ('e9a992a0-bf9e-5b5a-8ac7-e7066613b7cc'::uuid, '{"a":true,"b":false,"c":true,"d":false}'::jsonb, 'a) Đúng. b) Sai. c) Đúng. d) Sai.'),
  ('b4002d91-507e-5399-8c29-cc5dbaeab7e8'::uuid, '{"a":true,"b":false,"c":true,"d":false}'::jsonb, 'a) Đúng. b) Sai. c) Đúng. d) Sai.'),
  ('7bdd9ddb-c014-5553-ba1f-1f5d799199db'::uuid, '{"a":true,"b":false,"c":false,"d":true}'::jsonb, 'a) Đúng. b) Sai. c) Sai. d) Đúng.'),
  ('4d086e78-469d-5cf8-b97f-e49edb161b94'::uuid, '{"a":false,"b":true,"c":false,"d":true}'::jsonb, 'a) Sai. b) Đúng. c) Sai. d) Đúng.'),
  ('592109d9-1887-5c90-8d06-94a17331dc2a'::uuid, '{"a":false,"b":true,"c":true,"d":false}'::jsonb, 'a) Sai. b) Đúng. c) Đúng. d) Sai.'),
  ('df0761b5-c522-526c-bfde-26b34bb4de49'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: <video src="video.mp4" controls></video>'),
  ('89a57073-0ddd-5039-8dd4-2ce675475e11'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Khi có dữ liệu đầy đủ để huấn luyện mô hình.'),
  ('71773250-e26f-512e-812f-1e0c3e4ac3bf'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Chẩn đoán bệnh và đề xuất phương pháp điều trị.'),
  ('b8212799-bed5-5965-86fe-1f06e6a40b8d'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Làm bo tròn các góc của phần tử.'),
  ('815d7ce9-553c-5f60-8a36-002548c66c4f'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Mất kiểm soát đối với AI.'),
  ('6bd2311a-b69e-5f21-b227-82c187b6aa08'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Để hiển thị mô tả hình ảnh khi ảnh không tải được.'),
  ('6f8d207b-9120-52be-afc6-7ae894c1f01c'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Giúp đỡ người khác tìm kiếm thông tin chính xác.'),
  ('de68ccc4-5382-53da-91ae-d4b420a00c09'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Dễ gây ra các hành vi tiêu cực như bắt nạt trực tuyến.'),
  ('c6cef007-83ba-59d6-9faf-c9c21b724a75'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: .intro { font-weight: bold; }'),
  ('2dca68ef-938e-50d0-bd8c-ab0a2d69a73c'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Tạo mẫu biểu nhập dữ liệu.'),
  ('e8773844-73d5-5c11-b07c-48f9b2ce671b'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Đảm bảo dữ liệu được gửi đi đúng địa chỉ và không bị lỗi.'),
  ('b6241bd5-4121-5c41-99eb-7937d84f8fc9'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Modem.')
) AS v(question_id, correct_answer, explanation_md)
JOIN public.questions q ON q.id = v.question_id
ON CONFLICT (question_id) DO NOTHING;

-- Batch 5 (80 câu)
INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
SELECT v.id, t.id, NULL, v.question_type, v.cognitive_level, v.track, v.content_md, v.options, false, true, false
FROM (VALUES
  ('9f1b2489-9f1b-5279-be5d-e3342de74b04'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát chất lượng lần 1 (2024–2025) – THPT Phan Chu Trinh (Ninh Thuận)

Thẻ <frame> trong HTML dùng để làm gì?', '[{"key":"A","text":"Chia trang web thành nhiều khung."},{"key":"B","text":"Tạo danh sách."},{"key":"C","text":"Chia bố cục trang."},{"key":"D","text":"Định dạng văn bản."}]'::jsonb),
  ('4511638d-e234-5318-aa56-56158e865414'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát chất lượng lần 1 (2024–2025) – THPT Phan Chu Trinh (Ninh Thuận)

Giao thức mạng là gì?', '[{"key":"A","text":"Một loại phần cứng giúp mở rộng mạng không dây."},{"key":"B","text":"Một bộ quy tắc xác định cách các thiết bị giao tiếp với nhau trong mạng."},{"key":"C","text":"Một thiết bị giúp kết nối Internet nhanh hơn."},{"key":"D","text":"Một phần mềm giúp quét virus trong mạng."}]'::jsonb),
  ('887f7765-4152-5190-82c7-ddff43d1793c'::uuid, '10-F', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát chất lượng lần 1 (2024–2025) – THPT Phan Chu Trinh (Ninh Thuận)

Kết quả của đoạn mã sau là gì?

```python
a = [1, 2, 3, 4, 5]
print(a[2] * a[0])
```', '[{"key":"A","text":"5"},{"key":"B","text":"2"},{"key":"C","text":"3"},{"key":"D","text":"4"}]'::jsonb),
  ('5546529b-bf8b-5a43-911d-67408b1afb3d'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát chất lượng lần 1 (2024–2025) – THPT Phan Chu Trinh (Ninh Thuận)

Bạn muốn chia sẻ kết nối mạng từ laptop sang điện thoại qua Wi-Fi. Cách nào sau đây có thể thực hiện được?', '[{"key":"A","text":"Bật chế độ \"Điểm truy cập di động\" trên laptop."},{"key":"B","text":"Cắm cáp USB từ laptop vào điện thoại."},{"key":"C","text":"Kết nối Bluetooth giữa điện thoại và laptop."},{"key":"D","text":"Cài đặt phần mềm giả lập Android trên laptop."}]'::jsonb),
  ('b25576d8-687d-5a77-aabe-ec24d22f090c'::uuid, '12-A', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát chất lượng lần 1 (2024–2025) – THPT Phan Chu Trinh (Ninh Thuận)

AI trong thương mại điện tử có thể giúp ích gì?', '[{"key":"A","text":"Ngăn chặn hoàn toàn gian lận trong thanh toán."},{"key":"B","text":"Tự động nhập hàng vào kho mà không cần quản lý."},{"key":"C","text":"Chỉ hỗ trợ xử lý đơn hàng, không phân tích dữ liệu khách hàng."},{"key":"D","text":"Đề xuất sản phẩm dựa trên sở thích người dùng."}]'::jsonb),
  ('813644be-9b3a-5bb0-aca9-e6d1b172df64'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát chất lượng lần 1 (2024–2025) – THPT Phan Chu Trinh (Ninh Thuận)

Để đặt chữ nghiêng trong CSS, ta sử dụng thuộc tính nào?', '[{"key":"A","text":"text-style"},{"key":"B","text":"text-italic"},{"key":"C","text":"font-style"},{"key":"D","text":"font-italic"}]'::jsonb),
  ('37a31d24-8b9b-56c6-9d83-0337e0706f16'::uuid, '12-F', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát chất lượng lần 1 (2024–2025) – THPT Phan Chu Trinh (Ninh Thuận)

Giá trị nào dưới đây KHÔNG phải là đơn vị đo kích thước trong CSS?', '[{"key":"A","text":"em."},{"key":"B","text":"mg."},{"key":"C","text":"cm."},{"key":"D","text":"px."}]'::jsonb),
  ('6e5df946-3cf7-5dd2-b34f-1c7ead2904a2'::uuid, '12-D', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát chất lượng lần 1 (2024–2025) – THPT Phan Chu Trinh (Ninh Thuận)

Tại sao cần kiểm chứng thông tin trước khi chia sẻ trên mạng?', '[{"key":"A","text":"Để tránh lan truyền tin giả và gây hoang mang cho người khác."},{"key":"B","text":"Vì chia sẻ tin tức mà không kiểm chứng không gây hại gì."},{"key":"C","text":"Vì chỉ có nhà báo mới cần kiểm chứng thông tin."},{"key":"D","text":"Vì nếu tin đó sai thì sẽ bị xóa ngay lập tức."}]'::jsonb),
  ('66f07586-b82a-583b-b266-9efa1b82d95a'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát chất lượng lần 1 (2024–2025) – THPT Phan Chu Trinh (Ninh Thuận)

Bạn muốn hiển thị một danh sách không thứ tự có các mục là “HTML”, “CSS”, “JavaScript”. Mã HTML nào đúng?', '[{"key":"A","text":"<ol> <li>HTML</li> <li>CSS</li> <li>JavaScript</li> </ol>"},{"key":"B","text":"<ul> <li>HTML</li> <li>CSS</li> <li>JavaScript</li> </ul>"},{"key":"C","text":"<li>HTML</li> <li>CSS</li> <li>JavaScript</li>"},{"key":"D","text":"<ul> <ol>HTML</ol> <ol>CSS</ol> <ol>JavaScript</ol> </ul>"}]'::jsonb),
  ('99b53742-4955-5ba9-8bff-d3781fc30a54'::uuid, '12-F', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát chất lượng lần 1 (2024–2025) – THPT Phan Chu Trinh (Ninh Thuận)

Giả sử bạn có đoạn HTML sau:

```html
<p id="title">Chào mừng bạn!</p>
```

Để thay đổi màu chữ của đoạn văn trên thành đỏ, bạn dùng CSS nào?', '[{"key":"A","text":"title { color: red; }"},{"key":"B","text":"p { color: red; }"},{"key":"C","text":"#title { color: red; }"},{"key":"D","text":".title { color: red; }"}]'::jsonb),
  ('6cce77cc-9627-55c8-9ac5-795fc9d7fc90'::uuid, '12-F', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát chất lượng lần 1 (2024–2025) – THPT Phan Chu Trinh (Ninh Thuận)

Cách nào đúng để chọn tất cả phần tử có class là "box"?', '[{"key":"A","text":"box"},{"key":"B","text":"#box"},{"key":"C","text":".box"},{"key":"D","text":"*box"}]'::jsonb),
  ('8dc573e9-21f9-56db-ae53-213eaa05f9b5'::uuid, '11-F-ICT', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'ict'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát chất lượng lần 1 (2024–2025) – THPT Phan Chu Trinh (Ninh Thuận)

Một trường học sử dụng CSDL để quản lý học sinh gồm 2 bảng sau:

• HOCSINH (MaHS, HoTen, NgaySinh, MaLop) lưu thông tin mã học sinh, họ tên, ngày sinh, mã lớp.

• LOPHOC (MaLop, TenLop, GVCN) lưu thông tin mã lớp, tên lớp, giáo viên chủ nhiệm. Nghiên cứu CSDL trên, có một số nhận xét sau:', '[{"key":"a","text":"MaHS là khóa chính của bảng HOCSINH."},{"key":"b","text":"Một học sinh có thể học nhiều lớp cùng lúc."},{"key":"c","text":"Để đếm số học sinh trong mỗi lớp, có thể dùng:\n\n```sql\nSELECT MaLop, COUNT(*)\nFROM HOCSINH GROUP BY MaLop.\n```"},{"key":"d","text":"Nếu một lớp có nhiều GVCN, không cần thay đổi thiết kế CSDL."}]'::jsonb),
  ('7873b72c-f0d8-5a94-9b38-b495115bad54'::uuid, '12-B', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát chất lượng lần 1 (2024–2025) – THPT Phan Chu Trinh (Ninh Thuận)

Một doanh nghiệp cần xây dựng hệ thống mạng nội bộ bảo mật cao, với kết nối cả có dây và không dây. Nhóm kỹ thuật đề xuất:', '[{"key":"a","text":"Router có thể giúp kết nối mạng nội bộ với Internet."},{"key":"b","text":"Switch có thể giúp mở rộng số lượng cổng mạng có dây trong văn phòng."},{"key":"c","text":"Không cần đặt mật khẩu cho mạng Wi-Fi nếu chỉ sử dụng trong phạm vi văn phòng."},{"key":"d","text":"Access Point chỉ hoạt động khi có Modem kết nối trực tiếp với nó."}]'::jsonb),
  ('2ffd8790-b13c-539f-994b-a1122466ce55'::uuid, '12-F-CS', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'cs'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát chất lượng lần 1 (2024–2025) – THPT Phan Chu Trinh (Ninh Thuận)

Một cửa hàng thời trang trực tuyến muốn đề xuất sản phẩm phù hợp với từng khách hàng dựa trên hành vi duyệt web. Hai nhóm học sinh đưa ra các phương án:

Nhóm A: Sử dụng dữ liệu về sản phẩm khách đã xem, đã mua để huấn luyện máy tính đưa ra gợi ý cá nhân hóa. Nhóm B: Sử dụng thuật toán phân cụm để nhóm khách hàng theo sở thích, sau đó đề xuất sản phẩm phù hợp với từng nhóm. Một số học sinh nêu ý kiến như sau:', '[{"key":"a","text":"Phương pháp của nhóm B là ứng dụng học máy không giám sát."},{"key":"b","text":"Phương pháp của nhóm A là ứng dụng học máy có giám sát."},{"key":"c","text":"Phương pháp học máy chỉ được dùng trong lĩnh vực tài chính, không phù hợp với bán hàng."},{"key":"d","text":"Hệ thống gợi ý này không cần dùng đến máy tính vì con người có thể phân nhóm khách hàng."}]'::jsonb),
  ('c417bfb3-321b-5e40-8689-c1ee76fffd9c'::uuid, '11-F-CS', 'true_false_group'::public.question_type, 'van_dung'::public.cognitive_level, 'cs'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát chất lượng lần 1 (2024–2025) – THPT Phan Chu Trinh (Ninh Thuận)

Chọn một trong hai ngôn ngữ Python hoặc C++ để tìm hiểu một hàm cho dưới đây:

**Python:**
```python
def find(x, a, n):
    for i in range(n):
        if a[i] == x:
            return True
    return False
```

**C++:**
```cpp
bool find(int x, int a[], int n) {
 for (int i = 0; i < n; i++) {
  if (a[i] == x)
   return true; }
 return false;}
```

Một số học sinh nhận xét như sau:', '[{"key":"a","text":"Hàm này sử dụng thuật toán tìm kiếm nhị phân."},{"key":"b","text":"Độ phức tạp của thuật toán này là O(log n)."},{"key":"c","text":"Hàm sẽ trả về False nếu phần tử không tồn tại trong mảng."},{"key":"d","text":"Với mảng gồm 100 phần tử và phần tử cần tìm nằm cuối mảng, hàm sẽ duyệt hết cả 100 phần tử."}]'::jsonb),
  ('6a912596-b33d-5786-9f00-68e629d14d29'::uuid, '12-F-ICT', 'true_false_group'::public.question_type, 'van_dung'::public.cognitive_level, 'ict'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát chất lượng lần 1 (2024–2025) – THPT Phan Chu Trinh (Ninh Thuận)

Bạn An đang sử dụng phần mềm tạo trang web để thiết kế một website bán hàng. Bạn ấy muốn thêm một thanh menu để khách hàng có thể chọn danh mục sản phẩm. Một số bạn đưa ra ý kiến sau:', '[{"key":"a","text":"Menu chỉ hoạt động sau khi xuất bản trang web lên Internet."},{"key":"b","text":"An có thể sử dụng tính năng \"Thêm Menu\" hoặc \"Tạo thanh điều hướng\" của phần mềm."},{"key":"c","text":"Thanh menu chỉ có thể được tạo bằng mã lập trình."},{"key":"d","text":"Menu có thể được liên kết với các trang khác trong cùng website."}]'::jsonb),
  ('a78cb1a9-f716-5b9c-b4cd-be8e8bb94b1a'::uuid, '11-F-ICT', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'ict'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát chất lượng lần 1 (2024–2025) – THPT Phan Chu Trinh (Ninh Thuận)

Bạn Mai muốn tính tổng doanh thu của cửa hàng trong năm 2024. Một số bạn đưa ra ý kiến sau:', '[{"key":"a","text":"SQL không hỗ trợ tính toán trên dữ liệu."},{"key":"b","text":"Hàm SUM() giúp tính tổng giá trị của một cột trong CSDL."},{"key":"c","text":"Để tính tổng doanh thu, phải xuất dữ liệu ra Excel và tính bằng tay."},{"key":"d","text":"Có thể dùng truy vấn SELECT SUM(TongTien) FROM DonHang WHERE Nam = 2024."}]'::jsonb),
  ('66a302ef-28de-55e7-83c2-8b126b9eeef0'::uuid, '12-F', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Bà Rịa – Vũng Tàu

Để tạo danh sách có các mục được đánh số bằng chữ số La Mã trong thẻ <ol>, thuộc tính nào cần sử dụng?', '[{"key":"A","text":"type=\"1\"."},{"key":"B","text":"type=\"A\"."},{"key":"C","text":"type=\"i\"."},{"key":"D","text":"type=\"a\"."}]'::jsonb),
  ('55cd649e-ddb8-540d-8717-15c3a22b3c7e'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Bà Rịa – Vũng Tàu

Khai báo CSS nội tuyến trong HTML được đặt ở đâu?', '[{"key":"A","text":"Trong thuộc tính style của thẻ HTML"},{"key":"B","text":"Trong thẻ <script>"},{"key":"C","text":"Trong thẻ <style>"},{"key":"D","text":"Trong thẻ <link>"}]'::jsonb),
  ('6a7aad58-1078-576b-8bdf-8f77d681f6ca'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Bà Rịa – Vũng Tàu

Thẻ nào dùng để tạo tiêu đề nhỏ nhất trong HTML?', '[{"key":"A","text":"<h6>"},{"key":"B","text":"<h1>"},{"key":"C","text":"<h5>"},{"key":"D","text":"<h2>"}]'::jsonb),
  ('828ca0c1-eb08-54a2-89c9-761d4e5fa5d1'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Bà Rịa – Vũng Tàu

Phương án nào dưới đây nêu đúng kết quả lệnh tạo danh sách không có thứ tự nhưng không khai báo thuộc tính style?', '[{"key":"A","text":"Tạo danh sách không có thứ tự, bắt đầu từ mục 1"},{"key":"B","text":"Tạo danh sách không có thứ tự, bắt đầu bằng dấu •"},{"key":"C","text":"Tạo danh sách không có thứ tự, bắt đầu bằng dấu -"},{"key":"D","text":"Tạo danh sách không có thứ tự, bắt đầu bằng dấu *"}]'::jsonb),
  ('daf89b68-c28f-530a-90d0-96993a9bd2f4'::uuid, '12-B', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Bà Rịa – Vũng Tàu

Thiết bị nào sau đây không phải là thiết bị mạng?', '[{"key":"A","text":"Router."},{"key":"B","text":"Switch."},{"key":"C","text":"Modem."},{"key":"D","text":"Ram."}]'::jsonb),
  ('27f4fb17-9024-5dce-bc87-a45c9b3cfc87'::uuid, '11-F-CS', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'cs'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Bà Rịa – Vũng Tàu

Cho mảng a=[4, 1, 6, 3, 5]. Theo thuật toán “Sắp xếp Nổi bọt”, sau ba bước lặp của vòng lặp ngoài thì mảng a là:', '[{"key":"A","text":"a=[3, 1, 4, 5, 6]"},{"key":"B","text":"a=[1, 4, 3, 5, 6]"},{"key":"C","text":"a=[1, 3, 4, 5, 6]"},{"key":"D","text":"a=[1, 4, 6, 3, 5]"}]'::jsonb),
  ('8c94df29-baca-57c3-90ca-f203980b51b3'::uuid, '12-G', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Bà Rịa – Vũng Tàu

Công việc chính của một chuyên gia quản trị hệ thống mạng là gì?', '[{"key":"A","text":"Viết mã lệnh cho các ứng dụng web."},{"key":"B","text":"Thiết lập, cấu hình và bảo trì cơ sở hạ tầng mạng của một tổ chức."},{"key":"C","text":"Phân tích xu hướng thị trường dựa trên dữ liệu lớn."},{"key":"D","text":"Cung cấp hướng dẫn và giải quyết các vấn đề kỹ thuật cho người dùng cuối."}]'::jsonb),
  ('51c0bd12-35c2-58e7-ac0b-269b554dd65f'::uuid, '12-D', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Bà Rịa – Vũng Tàu

Hành vi nào sau đây thể hiện sự thiếu tôn trọng văn hóa giao tiếp trong môi trường mạng?', '[{"key":"A","text":"Sử dụng ngôn ngữ lịch sự và tôn trọng đối với người khác."},{"key":"B","text":"Trích dẫn nguồn đầy đủ khi chia sẻ thông tin của người khác."},{"key":"C","text":"Bình luận mang tính công kích, xúc phạm hoặc gây hấn với người khác."},{"key":"D","text":"Báo cáo các nội dung độc hại hoặc vi phạm quy tắc cộng đồng."}]'::jsonb),
  ('3b040a27-9527-50d2-8401-082dd627babd'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Bà Rịa – Vũng Tàu

Mạng có dây sử dụng phương tiện truyền dẫn nào?', '[{"key":"A","text":"Sóng vô tuyến."},{"key":"B","text":"Bluetooth."},{"key":"C","text":"Cáp mạng."},{"key":"D","text":"Tia hồng ngoại."}]'::jsonb),
  ('c3a24ae8-7611-55c6-8752-c98972d81ad0'::uuid, '12-F-CS', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'cs'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Bà Rịa – Vũng Tàu

Tại một thành phố có hệ thống sử dụng học máy để phát hiện các phương tiện vi phạm luật giao thông thông qua hình ảnh từ camera giám sát. Hệ thống này được học dựa trên hàng chục nghìn hình ảnh phương tiện đã được con người phân loại theo các tình huống như: vượt đèn đỏ, đi sai làn, dừng đúng vạch,…. Sau khi hệ thống này được học từ tập dữ liệu trên hệ thống sẽ có khả năng phát hiện các phương tiện vi phạm luật giao thông. Khi bàn về hệ thống này, học sinh đã đưa ra một số nhận định sau:', '[{"key":"a","text":"Học máy là phương pháp cho phép máy tính tự động học các quy tắc từ dữ liệu thay vì lập trình từng dòng lệnh."},{"key":"b","text":"Mỗi hình ảnh trong tập dữ liệu huấn luyện đều phải được làm mờ để tránh vi phạm quyền riêng tư, nhằm tăng độ chính xác của mô hình."},{"key":"c","text":"Khi hệ thống phát hiện vi phạm trên hình ảnh mới, đó vẫn là một phần trong quá trình huấn luyện mô hình."},{"key":"d","text":"Để hệ thống phát hiện vi phạm chính xác, dữ liệu huấn luyện cần đa dạng về điều kiện ánh sáng, góc chụp và tình huống giao thông."}]'::jsonb),
  ('6b7a5e2a-eeae-53fa-a972-ac4761077469'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Cà Mau

Quy tắc CSS nào sau đây áp dụng màu nền đỏ cho các mục <li> nằm bên trong <ol>?', '[{"key":"A","text":"ol + li { background-color: red; }"},{"key":"B","text":"ol li { background-color: red; }"},{"key":"C","text":"li ol { background-color: red; }"},{"key":"D","text":"li > ol { background-color: red; }"}]'::jsonb),
  ('0ced769d-24fe-5fad-b2b8-f270ed415a3d'::uuid, '12-F', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Cà Mau

Phương án nào sau đây giải thích đúng nhất ý nghĩa của tính kế thừa trong CSS?', '[{"key":"A","text":"Thẻ con tự động áp dụng một số kiểu từ thẻ cha."},{"key":"B","text":"Kiểu CSS của thẻ con luôn ghi đè hoàn toàn kiểu từ thẻ cha."},{"key":"C","text":"Mọi thuộc tính CSS đều có thể được kế thừa từ thẻ cha sang thẻ con."},{"key":"D","text":"Kiểu CSS chỉ ảnh hưởng đến chính thẻ đó và các thẻ anh em cùng cấp."}]'::jsonb),
  ('923099f6-3423-5d8f-8014-de6dd2fdc05a'::uuid, '12-D', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Cà Mau

Phương án nào sau đây giải thích tại sao giao tiếp qua tin nhắn hoặc email dễ gây hiểu lầm?', '[{"key":"A","text":"Thiếu các tín hiệu phi ngôn ngữ quan trọng."},{"key":"B","text":"Sự đa dạng của các công cụ giao tiếp trực tuyến."},{"key":"C","text":"Tốc độ đường truyền Internet chậm."},{"key":"D","text":"Dễ che giấu danh tính thật hoặc giả mạo thông tin."}]'::jsonb),
  ('f3e5cd3d-e786-5bcc-9f2d-29181ed97897'::uuid, '12-A', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Cà Mau

Phương án nào thể hiện rõ nhất khả năng học của AI trong hệ thống khuyến nghị video YouTube?', '[{"key":"A","text":"Tự động dịch phụ đề video."},{"key":"B","text":"Phát video với chất lượng tối ưu."},{"key":"C","text":"Điều chỉnh đề xuất video theo lịch sử, sở thích."},{"key":"D","text":"Lưu trữ lịch sử xem video của người dùng."}]'::jsonb),
  ('6658a6de-14e2-5a50-8ed3-9f5c917f3700'::uuid, '11-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Cà Mau

Phương án nào sau đây dùng để chỉ một hàng (row) trong bảng của cơ sở dữ liệu quan hệ?', '[{"key":"A","text":"Trường (Field)."},{"key":"B","text":"Bản ghi (Record)."},{"key":"C","text":"Kiểu dữ liệu (Data Type)."},{"key":"D","text":"Khóa chính (Primary Key)."}]'::jsonb),
  ('2aa2cef9-9a80-50c0-adfc-184d7d38221a'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Cà Mau

Thẻ HTML nào sau đây được sử dụng để định nghĩa phần nội dung chính của một trang web?', '[{"key":"A","text":"<body>"},{"key":"B","text":"<html>"},{"key":"C","text":"<title>"},{"key":"D","text":"<head>"}]'::jsonb),
  ('554e168d-081a-5a1f-af63-796c1ade4835'::uuid, '12-D', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Cà Mau

Hành vi nào sau đây thể hiện sự tôn trọng khi ứng xử nhân văn trong không gian mạng?', '[{"key":"A","text":"Sử dụng từ lóng không phổ biến khiến người khác khó hiểu nội dung."},{"key":"B","text":"Luôn tìm cách đồng ý với mọi ý kiến để tránh xung đột không cần thiết."},{"key":"C","text":"Châm chọc hoặc làm tổn thương người khác vì họ có quan điểm khác với mình."},{"key":"D","text":"Không phát tán thông tin riêng tư của người khác khi chưa được phép."}]'::jsonb),
  ('0a6a656b-920a-5823-9f1e-f75f7e577f78'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Cà Mau

Phương án nào sau đây chỉ thiết bị có chức năng chính là chuyển đổi tín hiệu số sang tương tự và ngược lại?', '[{"key":"A","text":"Bộ chuyển mạch (Switch)."},{"key":"B","text":"Bộ điều giải (Modem)."},{"key":"C","text":"Bộ định tuyến (Router)."},{"key":"D","text":"Điểm truy cập không dây (WAP)."}]'::jsonb),
  ('1284e64e-b9ee-5ba7-9043-1ea08bcc4730'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Cà Mau

Phương án nào sau đây mô tả đúng nhất các khả năng đặc trưng của Trí tuệ nhân tạo (AI)?', '[{"key":"A","text":"Xử lý song song, tính toán phức tạp, lưu trữ lớn."},{"key":"B","text":"Hoạt động ổn định, sao lưu, phục hồi hệ thống."},{"key":"C","text":"Truy cập, truyền/nhận thông tin qua mạng tốc độ cao."},{"key":"D","text":"Học hỏi, suy luận, nhận biết, hiểu ngôn ngữ, giải quyết vấn đề."}]'::jsonb),
  ('fba997c5-20ae-5196-8998-67acd40c7acb'::uuid, '12-G', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Cà Mau

Công việc nào sau đây thuộc nhóm công việc liên quan đến phần mềm của người làm nghề sửa chữa, bảo trì máy tính?', '[{"key":"A","text":"Thay thế màn hình bị hỏng."},{"key":"B","text":"Nâng cấp ổ cứng hoặc RAM."},{"key":"C","text":"Cài đặt, cập nhật driver thiết bị ngoại vi."},{"key":"D","text":"Hướng dẫn người dùng sử dụng máy tính."}]'::jsonb),
  ('2a71b928-c16c-5f8b-881c-abb5c8e1aa69'::uuid, '12-G', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Cà Mau

Phương án nào sau đây là một kiến thức cần có của nhóm nghề quản trị công nghệ thông tin?', '[{"key":"A","text":"Thành thạo thiết kế trang web đẹp."},{"key":"B","text":"Nắm vững sửa chữa phần cứng thông thường."},{"key":"C","text":"Am hiểu nguyên tắc cốt lõi bảo mật thông tin."},{"key":"D","text":"Nắm được quy trình quản lý nhân sự."}]'::jsonb),
  ('cae2ae5a-32a0-5b70-a40a-5594ed548f19'::uuid, '12-D', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Cà Mau

Khi gặp thông tin tiêu cực, nghi ngờ sai lệch trên mạng xã hội, hành động nào sau đây là ứng xử nhân văn, có trách nhiệm nhất?', '[{"key":"A","text":"Viết bình luận chỉ trích gay gắt người đăng tin đó."},{"key":"B","text":"Phớt lờ thông tin đó vì không liên quan đến mình."},{"key":"C","text":"Chia sẻ ngay thông tin đó để cảnh báo bạn bè."},{"key":"D","text":"Kiểm tra thông tin từ nhiều nguồn trước khi tương tác."}]'::jsonb),
  ('b3ca191e-1ce6-549b-a87a-8737d995364e'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Cà Mau

Phương án nào dưới đây thể hiện mục đích chính của phần tử <head> trong HTML?', '[{"key":"A","text":"Tạo ra phần header có thể nhìn thấy ở ngay đầu trang web."},{"key":"B","text":"Định nghĩa phần tiêu đề chính sẽ xuất hiện trong nội dung trang."},{"key":"C","text":"Chứa tất cả nội dung có thể nhìn thấy của trang web hiện hành."},{"key":"D","text":"Chứa thông tin meta, tiêu đề tab, liên kết đến CSS/scripts."}]'::jsonb),
  ('50cb5b38-aeb5-5f18-8c72-89db3db29ce5'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Cà Mau

Quy tắc CSS nào sau đây dùng để thụt dòng đầu tiên của mọi đoạn văn <p> vào 15px?', '[{"key":"A","text":"p { first-line-indent: 15px; }"},{"key":"B","text":"p { margin-left: 15px; }"},{"key":"C","text":"p { text-indent: 15px; }"},{"key":"D","text":"p { padding-left: 15px; }"}]'::jsonb),
  ('ead58282-84b5-5660-aee2-3797364c5198'::uuid, '12-F', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Cà Mau

Cho đoạn mã CSS:

```css
p { color: blue; }
p { color: green; }
```

Phương án nào dưới đây màu được áp dụng lên thẻ <p>?', '[{"key":"A","text":"Một màu ngẫu nhiên."},{"key":"B","text":"Màu xanh lá cây (green)."},{"key":"C","text":"Màu xanh dương (blue)."},{"key":"D","text":"Không có màu nào."}]'::jsonb),
  ('957d53e8-0474-573f-b1e5-67ae2530fe64'::uuid, '12-B', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Cà Mau

Khi chia sẻ thư mục báo cáo qua LAN chỉ cho phép đồng nghiệp đọc, không sửa hoặc xóa, cần cấp quyền nào sau đây?', '[{"key":"A","text":"Read."},{"key":"B","text":"Full Control."},{"key":"C","text":"Change."},{"key":"D","text":"Read/Write."}]'::jsonb),
  ('8a14e49d-60f1-516a-81a4-329dbd6e7043'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Cà Mau

Phương án nào sau đây nêu điểm khác biệt cơ bản giữa AI và hệ thống tự động hóa thông thường?', '[{"key":"A","text":"Được lập trình bằng ngôn ngữ phức tạp."},{"key":"B","text":"Luôn cần kết nối Internet."},{"key":"C","text":"Sử dụng điện năng hiệu quả hơn."},{"key":"D","text":"Có khả năng học hỏi, suy luận, nhận thức."}]'::jsonb),
  ('0b965e66-9370-58a2-95d7-bb5f4b0001a0'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Cà Mau

Phương án nào sau đây nêu đúng sự kiện đánh dấu sự ra đời của thuật ngữ “Trí tuệ nhân tạo” (AI)?', '[{"key":"A","text":"Máy tính Deep Blue (IBM) thắng vô địch cờ vua."},{"key":"B","text":"Hệ chuyên gia MYCIN chứng minh khả năng chẩn đoán."},{"key":"C","text":"Hội thảo Dartmouth năm 1956."},{"key":"D","text":"Công bố phép thử Turing."}]'::jsonb),
  ('1d92a8f1-64f1-5eaa-b7fd-12a57793231e'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Cà Mau

Giao thức nào sau đây trong bộ TCP/IP chịu trách nhiệm chính về địa chỉ logic và định tuyến gói dữ liệu?', '[{"key":"A","text":"DNS."},{"key":"B","text":"IP."},{"key":"C","text":"HTTP."},{"key":"D","text":"TCP."}]'::jsonb),
  ('57689acb-7136-5c4d-aa1f-46a334ce371a'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Cà Mau

Phương án nào dưới đây thể hiện sự khác biệt chính giữa HTML và CSS?', '[{"key":"A","text":"HTML xử lý văn bản thuần túy, CSS xử lý hình ảnh và video."},{"key":"B","text":"HTML định dạng trang web, CSS xác định cấu trúc các phần tử."},{"key":"C","text":"HTML là ngôn ngữ lập trình web, CSS là ngôn ngữ kịch bản client."},{"key":"D","text":"HTML xác định cấu trúc nội dung, CSS quy định cách hiển thị."}]'::jsonb),
  ('a9481052-3fd1-5d73-b913-ffe11206042e'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Cà Mau

Phương án nào sau đây giải thích vì sao Switch giảm xung đột tín hiệu hiệu quả hơn Hub?', '[{"key":"A","text":"Chi phí đầu tư thấp hơn Hub."},{"key":"B","text":"Xử lý dữ liệu tốc độ cao hơn Hub."},{"key":"C","text":"Tạo kênh truyền riêng giữa hai cổng."},{"key":"D","text":"Có nhiều cổng kết nối hơn Hub."}]'::jsonb),
  ('e448d872-273f-5d22-8d83-4ac4b4ce4ba8'::uuid, '12-G', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Cà Mau

Phương án nào sau đây thể hiện lý do chính làm tăng nhu cầu chuyên gia bảo mật hệ thống thông tin?', '[{"key":"A","text":"Các trường đại học mở thêm ngành đào tạo bảo mật."},{"key":"B","text":"Giá thành phần cứng, thiết bị bảo mật nói chung giảm."},{"key":"C","text":"Số lượng người dùng thiết bị di động, máy tính tăng."},{"key":"D","text":"Mối đe dọa, tấn công mạng phức tạp gia tăng."}]'::jsonb),
  ('a91b2a88-f9ed-55d7-88a2-a0b6f1956784'::uuid, '10-F', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Cà Mau

Chọn một trong hai ngôn ngữ Python hoặc C++ để tìm hiểu một đoạn chương trình dưới đây:

**Python:**
```python
t=0
for i in range(0,10):
    if i%2==1:
        t=t+i
```

**C++:**
```cpp
int t=0;
for (int i=0;i<10;i++){
    if (i%2==1)
        t=t+i; }
```

Phương án nào sau đây là giá trị của biến t khi thực hiện đoạn chương trình trên?', '[{"key":"A","text":"25"},{"key":"B","text":"20"},{"key":"C","text":"30"},{"key":"D","text":"10"}]'::jsonb),
  ('acee4c2e-040a-5ef5-960c-ebeee82e5655'::uuid, '11-F-ICT', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'ict'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Cà Mau

Một cơ sở dữ liệu quan hệ quản lý điểm học sinh được xây dựng với 2 bảng có cấu trúc như sau:

• HOCSINH (MaHS, HoTen, NgaySinh, Lop) lưu thông tin: mã học sinh, họ tên học sinh, ngày sinh, lớp.

• DIEMMONHOC (MaDiem, MaHS, MaMonHoc, HocKy, Diemthi) lưu thông tin: mã điểm, mã học sinh, mã môn học, học kỳ, điểm thi. Khi tìm hiểu cơ sở dữ liệu trên, một số bạn học sinh đưa ra các nhận xét sau:', '[{"key":"a","text":"Câu lệnh SELECT HoTen FROM HOCSINH WHERE Lop = ''11A''; sẽ trả về họ tên và lớp của tất cả học sinh lớp 11A."},{"key":"b","text":"Trường MaHS trong bảng DIEMMONHOC dùng để liên kết, truy xuất thông tin học sinh."},{"key":"c","text":"Việc lưu thêm cột điểm trung bình môn được tính từ Diemthi vào bảng DIEMMONHOC sẽ gây dư thừa thông tin."},{"key":"d","text":"DiemThi là một phần của khóa chính của bảng DIEMMONHOC."}]'::jsonb),
  ('22a5adec-62a4-50df-a887-467729e7a787'::uuid, '12-B', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Cà Mau

Một phòng thực hành Tin học có 30 máy học sinh và 1 máy giáo viên, kết nối vào Switch 48 cổng bằng cáp UTP. Máy giáo viên chia sẻ thư mục bài học với quyền chỉ đọc cho máy học sinh. Mạng dùng giao thức TCP/IP và Switch nối ra Internet qua Router của trường. Một số bạn học sinh đưa ra các ý kiến sau:', '[{"key":"a","text":"Quyền chỉ đọc (Read) nghĩa là học sinh xem được, không sửa/xóa được."},{"key":"b","text":"Switch dùng để kết nối các máy tính trong phòng thành mạng LAN."},{"key":"c","text":"Giao thức TCP trong bộ TCP/IP chịu trách nhiệm định tuyến gói tin."},{"key":"d","text":"Nếu cáp nối Switch-Router lỗi, các máy vẫn vào được Internet."}]'::jsonb),
  ('5b07d5b3-1281-5edd-ac35-dc19d9fb6bf0'::uuid, '11-F-CS', 'true_false_group'::public.question_type, 'van_dung'::public.cognitive_level, 'cs'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Cà Mau

Nhóm học sinh đang học về các thuật toán sắp xếp. Cô giáo cung cấp đoạn mã Python (Hình 1) và C++ (Hình 2) và yêu cầu nhóm học sinh dựa vào hình 1 hoặc hình 2 để phân tích.

**Python:**
```python
def Sort (A):
    n=len(A)
    for i in range(n-1):
        T=i
        for j in range(i+1,n):
            if A[j]<A[T]:
                T=j
        A[i],A[T]=A[T],A[i]
```

**C++:**
```cpp
void Sort(vector<int>&A) {
   int n = A.size();
   for (int i = 0; i < n - 1; ++i) {
      int T = i;
      for (int j = i + 1; j < n; ++j) {
          if (A[j] < A[T]) {
              T = j;  } }
      swap(A[i], A[T]);    }}
```

Sau khi tìm hiểu, học sinh đưa ra các nhận xét sau đây:', '[{"key":"a","text":"Sau mỗi bước thứ i thì các phần tử A[0],A[1],…,A[i] đã được sắp xếp đúng."},{"key":"b","text":"Xét dãy A=[5, 3, 9, 7, 2] sau khi thực hiện thuật toán kết quả dãy A=[9, 7, 5, 3, 2]."},{"key":"c","text":"Dòng lệnh thứ 3, thực hiện vòng lặp với chỉ số i chạy từ 0 đến n-2."},{"key":"d","text":"Đoạn mã được mô tả bằng hàm Sort trên là thuật toán sắp xếp nổi bọt."}]'::jsonb),
  ('e3f4f45f-3c4c-5321-924e-4e6751abde65'::uuid, '12-F-CS', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'cs'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Cà Mau

Một bệnh viện triển khai dự án AI dùng Học máy để phát hiện sớm dấu hiệu bất thường từ hình ảnh y khoa, dựa trên kho dữ liệu ảnh lớn đã được chẩn đoán. Nhóm dự án gồm bác sĩ và kỹ sư IT thảo luận và đưa ra các nhận xét sau:', '[{"key":"a","text":"Mô hình Học máy không thể học dấu hiệu bệnh phức tạp từ ảnh."},{"key":"b","text":"Phân loại ảnh y khoa đã được chẩn đoán có bệnh hoặc không bệnh nên dùng học có giám sát."},{"key":"c","text":"Học máy có thể dùng để hỗ trợ chẩn đoán bệnh."},{"key":"d","text":"Dữ liệu ảnh y khoa không cần gán nhãn trước khi huấn luyện."}]'::jsonb),
  ('5e35aa38-b02b-5070-82f1-04ce62bb6b5e'::uuid, '12-F-ICT', 'true_false_group'::public.question_type, 'van_dung'::public.cognitive_level, 'ict'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Cà Mau

Một học sinh thực hiện website cho câu lạc bộ (CLB) tin học của trường gồm 3 trang web sau: Giới thiệu về câu lạc bộ, sản phẩm hoạt động và liên hệ. Bạn học sinh đó có một số nhận xét sau đây:', '[{"key":"a","text":"Khi cần thiết đăng lại một video về hoạt động câu lạc bộ trên YouTube, cách làm tốt nhất là tải video đó về máy tính, sau đó chèn video vào trang web bằng chức năng Thêm hình ảnh/video của phần mềm."},{"key":"b","text":"Thiết kế website CLB Tin học cần đảm bảo tính nhất quán về giao diện như: màu sắc, phông chữ giữa các trang để tạo sự chuyên nghiệp và dễ nhận diện."},{"key":"c","text":"Các trang web trong cùng một website thường được liên kết qua thanh điều hướng hoặc liên kết nội dung."},{"key":"d","text":"Website tạo bằng Google Sites/Mobirise chỉ xem được trên máy tính, không xem được trên điện thoại."}]'::jsonb),
  ('c8c44a24-8721-5be8-8c43-6709247f6595'::uuid, '11-F', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Cà Mau

Cho cơ sở dữ liệu của thư viện trường với 2 bảng có cấu trúc sau đây:

• SACH (MaSach, TenSach, TacGia, NamXB) lưu thông tin: mã sách, tên sách, tên tác giả và năm xuất bản.

• MUONTRA (MaMT, MaSach, MaHS, NgayMuon, NgayTra) lưu thông tin: mã mượn trả, mã sách, mã học sinh, ngày mượn, ngày trả. Một số bạn học sinh có các ý kiến về việc sử dụng câu lệnh SQL như sau:', '[{"key":"a","text":"Muốn xem danh sách các lần mượn trả cùng với Tên sách tương ứng, thì chỉ cần truy vấn trên bảng MUONTRA là đủ."},{"key":"b","text":"Từ khóa ORDER BY trong câu lệnh SELECT dùng để lọc các bản ghi theo một điều kiện cụ thể."},{"key":"c","text":"Để tìm các lần mượn sách có mã sách là ''SGK001'', có thể dùng lệnh:\n\n```sql\nSELECT * FROM MUONTRA WHERE MaSach = ''SGK001''\n```"},{"key":"d","text":"Lệnh SELECT * FROM SACH; dùng để xem tất cả thông tin trong bảng SACH."}]'::jsonb),
  ('070363fa-df96-5124-ac35-1b1bd0ae2a62'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Trà Vinh

Trong phòng thực hành Tin học có các máy tính (sử dụng hệ điều hành Windows) đã được kết nối với nhau thành một mạng LAN. Bạn học sinh A đã chia sẻ thư mục để làm việc nhóm cùng bạn học sinh B. Các bước nào sau đây là phù hợp để bạn học sinh B truy cập đến thư mục đã được chia sẻ của bạn học sinh A trong mạng LAN?', '[{"key":"A","text":"Bật Bluetooth trên máy tính → Tìm kiếm các thiết bị gần → Đăng nhập với tên người dùng và mật khẩu (nếu có) → Nháy chọn vào tên thư mục được chia sẻ."},{"key":"B","text":"Mở File Explorer trên máy tính → Nháy chọn vào Network → Nháy chọn vào tên máy tính chứa thư mục chia sẻ → Nháy chọn vào tên thư mục được chia sẻ."},{"key":"C","text":"Gửi email đến người quản trị mạng yêu cầu quyền truy cập → Đợi phản hồi từ người quản trị mạng → Nhận thông tin đăng nhập → Nháy chọn vào tên thư mục được chia sẻ."},{"key":"D","text":"Sử dụng ứng dụng di động để quét mã QR trên máy chủ chứa thư mục nào nhập vào ứng dụng → Nháy chọn vào tên thư mục được chia sẻ."}]'::jsonb),
  ('1ddf84ee-b669-55f7-91db-8dbfda7732d3'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Trà Vinh

Lĩnh vực nào sau đây Trí tuệ nhân tạo (AI) KHÔNG được ứng dụng mạnh bằng các lĩnh vực còn lại?', '[{"key":"A","text":"Xây dựng nhà, đường, cầu."},{"key":"B","text":"Sản xuất thiết bị tiện ích thông minh."},{"key":"C","text":"Điều khiển tự động."},{"key":"D","text":"Tài chính ngân hàng."}]'::jsonb),
  ('7fd95c7a-2cfd-50ec-a2fd-96dd6c88d5ed'::uuid, '11-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Trà Vinh

Cho bảng NGUOI_DOC trong CSDL thư viện của một trường học có các trường và dữ liệu minh họa như hình sau:

ma_hs ho_ten ngay_sinh Lop HS_001 Trần Văn An 06/05/2007 12A2 HS_002 Lê Thanh Nghị 16/01/2007 12A1 HS_003 Lý Hoàng Huyên 09/12/2007 12A1 … … … … Bảng. NGUOI_DOC Câu lệnh truy vấn SQL nào sau đây biểu diễn đúng cho yêu cầu: “Đưa ra họ tên, lớp của người đọc có số thẻ thư viện là HS-010”?', '[{"key":"A","text":"SELECT NGUOI_DOC FROM * WHERE ma_hs = ''HS-010''"},{"key":"B","text":"SELECT * FROM NGUOI_DOC"},{"key":"C","text":"SELECT ho_ten, lop FROM NGUOI_DOC WHERE ma_hs = ''HS-010''"},{"key":"D","text":"SELECT ho_ten, lop FROM NGUOI_DOC WHERE ho_ten = ''HS-010''"}]'::jsonb),
  ('98c91669-a99a-5980-95a9-62ed87974d2e'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Trà Vinh

Nội dung phần body của văn bản HTML có khai báo sau: <mark> Nội dung cần chú ý </mark> Kết quả nào sau đây được hiển thị trên màn hình cửa sổ trình duyệt web khi mở văn bản HTML trên?', '[{"key":"A","text":"“Nội dung cần chú ý ” được tô nền màu vàng."},{"key":"B","text":"“Nội dung cần chú ý” được tô màu xanh."},{"key":"C","text":"“Nội dung cần chú ý” được tô màu vàng."},{"key":"D","text":"“Nội dung cần chú ý” được tô nền màu xanh."}]'::jsonb),
  ('5127f7b7-2556-5026-b1de-52b3daa927c1'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Trà Vinh

Trong HTML, để tạo liên kết nội bộ đến một phần tử có id là "footer", cú pháp nào sau đây là đúng?', '[{"key":"A","text":"<a href=\"#footer\">Go to Footer</a>"},{"key":"B","text":"<a id=\"footer\">Go to Footer</a>"},{"key":"C","text":"<a href=\"footer\">Go to Footer</a>"},{"key":"D","text":"<a link=\"footer\">Go to Footer</a>"}]'::jsonb),
  ('76cc742e-fc71-5996-bcdf-022fb88966bf'::uuid, '11-F', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Trà Vinh

Để quản lý việc mượn sách của học sinh, thư viện xây dựng một phần mềm với cơ sở dữ liệu quan hệ gồm ba bảng có cấu trúc như sau (các trường làm khóa chính được gạch chân):

• SACH (MaSach, TenSach, TenTacGia, SoLuong) gồm các thông tin: mã sách, tên sách, tên tác giả, số lượng.

• HOC_SINH (MaHS, TenHS, Lop) gồm các thông tin: mã học sinh, tên học sinh, lớp.

• QLMUON (MaHS, MaSach, NgayMuon, NgayTra) gồm các thông tin quản lý mượn trả như: mã học sinh, mã sách, ngày mượn, ngày trả. Sau khi tìm hiểu dữ liệu của phần mềm, một số bạn học sinh có các ý kiến như sau:', '[{"key":"a","text":"Một học sinh vừa mới chuyển trường sang, nhân viên thư viện tiến hành thêm một học sinh mới. Thao tác đó gọi là sửa dữ liệu."},{"key":"b","text":"Để thống kê số lần mượn sách trong tháng 3/2024 của học sinh có MaHS là “180172” và kèm thêm tên họ và tên của học sinh đó chỉ cần sử dụng bảng HOC_SINH và bảng QLMUON."},{"key":"c","text":"Cần tạo thêm bảng Tác giả để hạn chế việc dư thừa dữ liệu."},{"key":"d","text":"Trong hệ CSDL quan hệ, các đối tượng như MaSach, TenSach, Lop… được gọi là “thuộc tính”."}]'::jsonb),
  ('a069cf1b-c2d0-5684-80ae-6a095baad65f'::uuid, '11-F-CS', 'true_false_group'::public.question_type, 'van_dung'::public.cognitive_level, 'cs'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Trà Vinh

Cho trước A là một tập hợp các số nguyên dương có số phần tử N (N>0), K là một số tự nhiên khác 0 và một đoạn chương trình được viết bằng ngôn ngữ Python hoặc ngôn ngữ C++ như sau:

**Python:**
```python
def DuyetTuanTu(A,N,K):
    d=0
    for i in range(N):
        if K%A[i]==0:
            d=d+1
    return d
```

**C++:**
```cpp
int DuyetTuanTu(int A[], int N, int K) {
    int d = 0;
    for (int i = 0; i < N; i++)  {
        if (K % A[i] == 0) {
            d++; } }
    return d; }
```

Một số học sinh đưa ra các nhận định về đoạn chương trình trên như sau:', '[{"key":"a","text":"Với bộ dữ liệu A={ 2, 4, 5, 7, 2, 1}, N=6 và K=100, thuật toán trả lại kết quả là 4."},{"key":"b","text":"Đoạn chương trình tìm \"số lượng phần tử là ước của K\" có trong tập hợp các số nguyên dương A."},{"key":"c","text":"Việc sắp xếp tập hợp các số nguyên dương A theo thứ tự tăng dần trước khi thực hiện đoạn chương trình trên có thể làm thay đổi kết quả trả về."},{"key":"d","text":"Nếu tất cả các phần tử trong tập hợp các số nguyên dương A đều là ước của K thì giá trị trả về sẽ bằng với giá trị N."}]'::jsonb),
  ('d3779ba5-52f3-5762-ab7a-f0345c4127a0'::uuid, '12-F-CS', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'cs'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Trà Vinh

Một công ty khởi nghiệp trong lĩnh vực thương mại điện tử nhận thấy rằng nhiều email do khách hàng gửi đến bị hệ thống thư điện tử của công ty lọc vào thư mục "Spam" (thư rác). Điều này làm giảm khả năng công ty tiếp nhận và phản hồi kịp thời các email quan trọng, ảnh hưởng đến dịch vụ khách hàng và hoạt động kinh doanh. Nhóm kỹ thuật viên của công ty được giao nhiệm vụ tìm hiểu lý do tại sao email bị đánh dấu là thư rác và đề xuất giải pháp để cải thiện tỷ lệ email được gửi vào hộp thư đến. Nhóm kỹ thuật viên đưa ra các nhận định như sau:', '[{"key":"a","text":"Thư rác mà khách hàng hoặc người lạ gửi đến có thể gây hại cho công ty."},{"key":"b","text":"Việc lọc thư rác hoàn toàn chính xác và không bao giờ đánh dấu nhầm email hợp lệ là thư rác."},{"key":"c","text":"Tất cả các thư rác của công ty khởi nghiệp trên đều đến từ người lạ."},{"key":"d","text":"Các từ khóa như \"giảm giá sốc\", \"mua ngay\",… có thể làm tăng nguy cơ email bị lọc vào thư rác."}]'::jsonb),
  ('c13bff11-eec2-5941-ad0f-898d4a015343'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT lần 1 – Sở GD&ĐT Sơn La

Lĩnh vực nào sau đây không phải là lĩnh vực nghiên cứu phát triển của AI?', '[{"key":"A","text":"Xử lý ngôn ngữ tự nghiên."},{"key":"B","text":"AI tạo sinh."},{"key":"C","text":"Học máy."},{"key":"D","text":"Khoa học lịch sử."}]'::jsonb),
  ('5aef6a15-90f5-5cb2-b441-dd9f16d223eb'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT lần 1 – Sở GD&ĐT Sơn La

Một trong những tố chất cá nhân quan trọng đối với kĩ sư an toàn thông tin là gì?', '[{"key":"A","text":"Khả năng hội họa."},{"key":"B","text":"Kĩ năng nấu ăn."},{"key":"C","text":"Cẩn thận và khả năng chịu áp lực cao."},{"key":"D","text":"Khả năng nói trước công chúng."}]'::jsonb),
  ('80db40dc-f602-5309-aac9-a9bfd14e2b1a'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT lần 1 – Sở GD&ĐT Sơn La

Thẻ nào trong phần đầu của tài liệu HTML dùng để khai báo tiêu đề của trang web?', '[{"key":"A","text":"<header>"},{"key":"B","text":"<title>"},{"key":"C","text":"<footer>"},{"key":"D","text":"<meta>"}]'::jsonb),
  ('fb5f9453-8209-55ca-8e3e-793e107c9174'::uuid, '12-A', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT lần 1 – Sở GD&ĐT Sơn La

AI có thể vi phạm quyền riêng tư bằng cách nào?', '[{"key":"A","text":"Cải thiện giao tiếp giữa các thiết bị."},{"key":"B","text":"Thu thập và lạm dụng dữ liệu cá nhân."},{"key":"C","text":"Tối ưu hóa quy trình sản xuất."},{"key":"D","text":"Tăng cường bảo mật dữ liệu."}]'::jsonb),
  ('485eb6bc-6287-5f03-b560-7a3ee2c594d5'::uuid, '12-G', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT lần 1 – Sở GD&ĐT Sơn La

Công việc chính của kĩ sư quản trị mạng không bao gồm?', '[{"key":"A","text":"Điều chỉnh hiệu năng mạng."},{"key":"B","text":"Khắc phục sự cố mạng."},{"key":"C","text":"Quản lí thiết bị mạng."},{"key":"D","text":"Cài đặt phần mềm đồ họa."}]'::jsonb),
  ('3ac5e388-5344-5b89-b5c2-516f55f1f4c6'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT lần 1 – Sở GD&ĐT Sơn La

Đoạn mã lệnh HTML nào sau đây là đúng để liên kết tới trang web Facebook.com?', '[{"key":"A","text":"<a herf=\"Facebook.com\"> Facebook </a>"},{"key":"B","text":"<a href=\"Facebook.com\"> Facebook </a>"},{"key":"C","text":"<a href=\"Facebook.com\"> Facebook <a>"},{"key":"D","text":"<a href=Facebook.com> Facebook </a>"}]'::jsonb),
  ('1ed38d06-c301-51ae-8406-5b1f5a79151a'::uuid, '10-F', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT lần 1 – Sở GD&ĐT Sơn La

Chọn một trong hai ngôn ngữ Python hoặc C++ để xem xét đoạn chương trình sau:

**Python:**
```python
s = "Python"
for i in s:
    print(i)
```

**C++:**
```cpp
string s = "Python";
for (int i = 0; i < s.length(); i++) {
cout << s[i] << endl; }
```

Phương án nào dưới đây nêu đúng kết quả của đoạn chương trình trên?', '[{"key":"A","text":"In ra các kí tự của xâu \"Python\", có dấu cách giữa hai kí tự."},{"key":"B","text":"In ra từng kí tự của xâu \"Python\", mỗi kí tự trên một dòng."},{"key":"C","text":"In ra xâu \"Python\"."},{"key":"D","text":"In ra số kí tự của xâu \"Python\"."}]'::jsonb),
  ('84bd853c-9781-53af-82ef-f7051b2e3d0b'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT lần 1 – Sở GD&ĐT Sơn La

Cáp xoắn truyền tín hiệu điện, vậy lõi của nó làm bằng chất liệu gì?', '[{"key":"A","text":"Nhựa tổng hợp."},{"key":"B","text":"Chất trong suốt."},{"key":"C","text":"Sợi thuỷ tinh."},{"key":"D","text":"Kim loại."}]'::jsonb),
  ('26fd289f-96ac-54e5-a216-be74c2c20693'::uuid, '12-D', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT lần 1 – Sở GD&ĐT Sơn La

Ưu điểm nào sau đây không phải của giao tiếp qua không gian mạng?', '[{"key":"A","text":"Dễ dàng lưu trữ thông tin trao đổi."},{"key":"B","text":"Có thể đồng thời tham gia nhiều người."},{"key":"C","text":"Hiểu rõ hơn về ngôn ngữ cơ thể của người khác."},{"key":"D","text":"Linh hoạt về thời gian và địa điểm."}]'::jsonb),
  ('a5e064c6-17c4-5067-97fb-e7e4c8487610'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT lần 1 – Sở GD&ĐT Sơn La

Phần tử nào dưới đây không sử dụng thẻ đóng trong HTML?', '[{"key":"A","text":"<header>"},{"key":"B","text":"<body>"},{"key":"C","text":"<em>"},{"key":"D","text":"<img>"}]'::jsonb),
  ('b71e4f80-f0a0-5218-b2b8-f83f598add8e'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT lần 1 – Sở GD&ĐT Sơn La

Khai báo nào sau đây được dùng để liên kết với một tệp CSS bên ngoài?', '[{"key":"A","text":"<a href=\"fit.css\" style=\"stylesheet\">"},{"key":"B","text":"<script src=\"fit.css\" value=\"stylesheet\">"},{"key":"C","text":"<Source href=\"fit.css\" style=\"stylesheet\">"},{"key":"D","text":"<link href=\"fit.css\" style=\"stylesheet\">"}]'::jsonb),
  ('b418bb02-efdf-542e-9e3f-9fe96d683076'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT lần 1 – Sở GD&ĐT Sơn La

Địa chỉ IP dùng để làm gì trong mạng máy tính?', '[{"key":"A","text":"Quản lý phần mềm."},{"key":"B","text":"Xác định thiết bị trong mạng."},{"key":"C","text":"Chạy các ứng dụng."},{"key":"D","text":"Lưu trữ dữ liệu."}]'::jsonb),
  ('cb1b353b-3654-5036-b675-01754ac2c1e2'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT lần 1 – Sở GD&ĐT Sơn La

Thiết bị nào dưới đây được sử dụng để kết nối các máy tính trong mạng LAN?', '[{"key":"A","text":"Máy in."},{"key":"B","text":"Switch."},{"key":"C","text":"Máy chiếu."},{"key":"D","text":"Loa."}]'::jsonb),
  ('c965c5bc-a0f5-544c-937e-eb4becbdb686'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT lần 1 – Sở GD&ĐT Sơn La

Mã lệnh CSS nào sau đây cho phép tạo ra một khoảng cách giữa các phần tử hiện tại và các phần tử lân cận là 20 px?', '[{"key":"A","text":"border: 20px."},{"key":"B","text":"margin: 20px."},{"key":"C","text":"padding: 20px."},{"key":"D","text":"margin-all: 20px."}]'::jsonb),
  ('4ca4d866-92bc-5ba0-9e34-551a9b4db793'::uuid, '12-G', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT lần 1 – Sở GD&ĐT Sơn La

Yếu tố nào sau đây không liên quan đến an ninh mạng?', '[{"key":"A","text":"Nguy cơ tấn công hệ thống thông tin ngày càng phức tạp với những phương thức tấn công đa dạng."},{"key":"B","text":"Các đơn vị, tổ chức, các cơ quan chính phủ cũng ngày càng chú trọng đến việc tuân thủ các quy định an ninh thông tin và bảo vệ dữ liệu cá nhân."},{"key":"C","text":"Sự gia tăng số lượng và chủng loại các thiết bị công nghệ thông tin, từ máy tính cá nhân đến thiết bị IoT."},{"key":"D","text":"Sự gia tăng nhanh chóng của dữ liệu, dẫn đến nhu cầu chuyển đổi sang sử dụng dịch vụ đám mây an toàn của các đơn vị, tổ chức."}]'::jsonb),
  ('cda46eb5-440f-5bf4-8002-ff9bcfb21ca0'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT lần 1 – Sở GD&ĐT Sơn La

Hành vi nào sau đây là dấu hiệu của lạm dụng AI trong xuất bản tác phẩm?', '[{"key":"A","text":"Tác giả sử dụng AI làm công cụ tìm kiếm tài liệu và trích dẫn nguồn."},{"key":"B","text":"Yêu cầu AI viết rồi tự diễn giải lại và trích dẫn."},{"key":"C","text":"Tóm tắt tài liệu để tham khảo."},{"key":"D","text":"Dùng AI viết gợi ý nội dung làm đề cương."}]'::jsonb)
) AS v(id, topic_code, question_type, cognitive_level, track, content_md, options)
JOIN public.topics t ON t.code = v.topic_code
ON CONFLICT (id) DO NOTHING;

INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
SELECT v.question_id, v.correct_answer, v.explanation_md
FROM (VALUES
  ('9f1b2489-9f1b-5279-be5d-e3342de74b04'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Chia trang web thành nhiều khung.'),
  ('4511638d-e234-5318-aa56-56158e865414'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Một bộ quy tắc xác định cách các thiết bị giao tiếp với nhau trong mạng.'),
  ('887f7765-4152-5190-82c7-ddff43d1793c'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: 3'),
  ('5546529b-bf8b-5a43-911d-67408b1afb3d'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Bật chế độ "Điểm truy cập di động" trên laptop.'),
  ('b25576d8-687d-5a77-aabe-ec24d22f090c'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Đề xuất sản phẩm dựa trên sở thích người dùng.'),
  ('813644be-9b3a-5bb0-aca9-e6d1b172df64'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: font-style'),
  ('37a31d24-8b9b-56c6-9d83-0337e0706f16'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: mg.'),
  ('6e5df946-3cf7-5dd2-b34f-1c7ead2904a2'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Để tránh lan truyền tin giả và gây hoang mang cho người khác.'),
  ('66f07586-b82a-583b-b266-9efa1b82d95a'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: <ul> <li>HTML</li> <li>CSS</li> <li>JavaScript</li> </ul>'),
  ('99b53742-4955-5ba9-8bff-d3781fc30a54'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: #title { color: red; }'),
  ('6cce77cc-9627-55c8-9ac5-795fc9d7fc90'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: .box'),
  ('8dc573e9-21f9-56db-ae53-213eaa05f9b5'::uuid, '{"a":true,"b":false,"c":true,"d":false}'::jsonb, 'a) Đúng. b) Sai. c) Đúng. d) Sai.'),
  ('7873b72c-f0d8-5a94-9b38-b495115bad54'::uuid, '{"a":true,"b":true,"c":false,"d":false}'::jsonb, 'a) Đúng. b) Đúng. c) Sai. d) Sai.'),
  ('2ffd8790-b13c-539f-994b-a1122466ce55'::uuid, '{"a":true,"b":true,"c":false,"d":false}'::jsonb, 'a) Đúng. b) Đúng. c) Sai. d) Sai.'),
  ('c417bfb3-321b-5e40-8689-c1ee76fffd9c'::uuid, '{"a":false,"b":false,"c":true,"d":true}'::jsonb, 'a) Sai. b) Sai. c) Đúng. d) Đúng.'),
  ('6a912596-b33d-5786-9f00-68e629d14d29'::uuid, '{"a":false,"b":true,"c":false,"d":true}'::jsonb, 'a) Sai. b) Đúng. c) Sai. d) Đúng.'),
  ('a78cb1a9-f716-5b9c-b4cd-be8e8bb94b1a'::uuid, '{"a":false,"b":true,"c":false,"d":true}'::jsonb, 'a) Sai. b) Đúng. c) Sai. d) Đúng.'),
  ('66a302ef-28de-55e7-83c2-8b126b9eeef0'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: type="i".'),
  ('55cd649e-ddb8-540d-8717-15c3a22b3c7e'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Trong thuộc tính style của thẻ HTML'),
  ('6a7aad58-1078-576b-8bdf-8f77d681f6ca'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: <h6>'),
  ('828ca0c1-eb08-54a2-89c9-761d4e5fa5d1'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Tạo danh sách không có thứ tự, bắt đầu từ mục 1'),
  ('daf89b68-c28f-530a-90d0-96993a9bd2f4'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Ram.'),
  ('27f4fb17-9024-5dce-bc87-a45c9b3cfc87'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: a=[1, 3, 4, 5, 6]'),
  ('8c94df29-baca-57c3-90ca-f203980b51b3'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Thiết lập, cấu hình và bảo trì cơ sở hạ tầng mạng của một tổ chức.'),
  ('51c0bd12-35c2-58e7-ac0b-269b554dd65f'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Bình luận mang tính công kích, xúc phạm hoặc gây hấn với người khác.'),
  ('3b040a27-9527-50d2-8401-082dd627babd'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Cáp mạng.'),
  ('c3a24ae8-7611-55c6-8752-c98972d81ad0'::uuid, '{"a":true,"b":false,"c":false,"d":true}'::jsonb, 'a) Đúng. b) Sai. c) Sai. d) Đúng.'),
  ('6b7a5e2a-eeae-53fa-a972-ac4761077469'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: ol li { background-color: red; }'),
  ('0ced769d-24fe-5fad-b2b8-f270ed415a3d'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Thẻ con tự động áp dụng một số kiểu từ thẻ cha.'),
  ('923099f6-3423-5d8f-8014-de6dd2fdc05a'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Thiếu các tín hiệu phi ngôn ngữ quan trọng.'),
  ('f3e5cd3d-e786-5bcc-9f2d-29181ed97897'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Điều chỉnh đề xuất video theo lịch sử, sở thích.'),
  ('6658a6de-14e2-5a50-8ed3-9f5c917f3700'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Bản ghi (Record).'),
  ('2aa2cef9-9a80-50c0-adfc-184d7d38221a'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: <body>'),
  ('554e168d-081a-5a1f-af63-796c1ade4835'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Không phát tán thông tin riêng tư của người khác khi chưa được phép.'),
  ('0a6a656b-920a-5823-9f1e-f75f7e577f78'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Bộ điều giải (Modem).'),
  ('1284e64e-b9ee-5ba7-9043-1ea08bcc4730'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Học hỏi, suy luận, nhận biết, hiểu ngôn ngữ, giải quyết vấn đề.'),
  ('fba997c5-20ae-5196-8998-67acd40c7acb'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Cài đặt, cập nhật driver thiết bị ngoại vi.'),
  ('2a71b928-c16c-5f8b-881c-abb5c8e1aa69'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Am hiểu nguyên tắc cốt lõi bảo mật thông tin.'),
  ('cae2ae5a-32a0-5b70-a40a-5594ed548f19'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Kiểm tra thông tin từ nhiều nguồn trước khi tương tác.'),
  ('b3ca191e-1ce6-549b-a87a-8737d995364e'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Chứa thông tin meta, tiêu đề tab, liên kết đến CSS/scripts.'),
  ('50cb5b38-aeb5-5f18-8c72-89db3db29ce5'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: p { text-indent: 15px; }'),
  ('ead58282-84b5-5660-aee2-3797364c5198'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Màu xanh lá cây (green).'),
  ('957d53e8-0474-573f-b1e5-67ae2530fe64'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Read.'),
  ('8a14e49d-60f1-516a-81a4-329dbd6e7043'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Có khả năng học hỏi, suy luận, nhận thức.'),
  ('0b965e66-9370-58a2-95d7-bb5f4b0001a0'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Hội thảo Dartmouth năm 1956.'),
  ('1d92a8f1-64f1-5eaa-b7fd-12a57793231e'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: IP.'),
  ('57689acb-7136-5c4d-aa1f-46a334ce371a'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: HTML xác định cấu trúc nội dung, CSS quy định cách hiển thị.'),
  ('a9481052-3fd1-5d73-b913-ffe11206042e'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Tạo kênh truyền riêng giữa hai cổng.'),
  ('e448d872-273f-5d22-8d83-4ac4b4ce4ba8'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Mối đe dọa, tấn công mạng phức tạp gia tăng.'),
  ('a91b2a88-f9ed-55d7-88a2-a0b6f1956784'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: 25'),
  ('acee4c2e-040a-5ef5-960c-ebeee82e5655'::uuid, '{"a":false,"b":true,"c":true,"d":false}'::jsonb, 'a) Sai. b) Đúng. c) Đúng. d) Sai.'),
  ('22a5adec-62a4-50df-a887-467729e7a787'::uuid, '{"a":true,"b":true,"c":false,"d":false}'::jsonb, 'a) Đúng. b) Đúng. c) Sai. d) Sai.'),
  ('5b07d5b3-1281-5edd-ac35-dc19d9fb6bf0'::uuid, '{"a":true,"b":false,"c":true,"d":false}'::jsonb, 'a) Đúng. b) Sai. c) Đúng. d) Sai.'),
  ('e3f4f45f-3c4c-5321-924e-4e6751abde65'::uuid, '{"a":false,"b":true,"c":true,"d":false}'::jsonb, 'a) Sai. b) Đúng. c) Đúng. d) Sai.'),
  ('5e35aa38-b02b-5070-82f1-04ce62bb6b5e'::uuid, '{"a":false,"b":true,"c":true,"d":false}'::jsonb, 'a) Sai. b) Đúng. c) Đúng. d) Sai.'),
  ('c8c44a24-8721-5be8-8c43-6709247f6595'::uuid, '{"a":false,"b":false,"c":true,"d":true}'::jsonb, 'a) Sai. b) Sai. c) Đúng. d) Đúng.'),
  ('070363fa-df96-5124-ac35-1b1bd0ae2a62'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Mở File Explorer trên máy tính → Nháy chọn vào Network → Nháy chọn vào tên máy tính chứa thư mục chia sẻ → Nháy chọn vào tên thư mục được chia sẻ.'),
  ('1ddf84ee-b669-55f7-91db-8dbfda7732d3'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Xây dựng nhà, đường, cầu.'),
  ('7fd95c7a-2cfd-50ec-a2fd-96dd6c88d5ed'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: SELECT ho_ten, lop FROM NGUOI_DOC WHERE ma_hs = ''HS-010'''),
  ('98c91669-a99a-5980-95a9-62ed87974d2e'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: “Nội dung cần chú ý ” được tô nền màu vàng.'),
  ('5127f7b7-2556-5026-b1de-52b3daa927c1'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: <a href="#footer">Go to Footer</a>'),
  ('76cc742e-fc71-5996-bcdf-022fb88966bf'::uuid, '{"a":false,"b":true,"c":true,"d":true}'::jsonb, 'a) Sai. b) Đúng. c) Đúng. d) Đúng.'),
  ('a069cf1b-c2d0-5684-80ae-6a095baad65f'::uuid, '{"a":false,"b":true,"c":false,"d":true}'::jsonb, 'a) Sai. b) Đúng. c) Sai. d) Đúng.'),
  ('d3779ba5-52f3-5762-ab7a-f0345c4127a0'::uuid, '{"a":true,"b":false,"c":false,"d":true}'::jsonb, 'a) Đúng. b) Sai. c) Sai. d) Đúng.'),
  ('c13bff11-eec2-5941-ad0f-898d4a015343'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Khoa học lịch sử.'),
  ('5aef6a15-90f5-5cb2-b441-dd9f16d223eb'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Cẩn thận và khả năng chịu áp lực cao.'),
  ('80db40dc-f602-5309-aac9-a9bfd14e2b1a'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: <title>'),
  ('fb5f9453-8209-55ca-8e3e-793e107c9174'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Thu thập và lạm dụng dữ liệu cá nhân.'),
  ('485eb6bc-6287-5f03-b560-7a3ee2c594d5'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Cài đặt phần mềm đồ họa.'),
  ('3ac5e388-5344-5b89-b5c2-516f55f1f4c6'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: <a href="Facebook.com"> Facebook </a>'),
  ('1ed38d06-c301-51ae-8406-5b1f5a79151a'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: In ra từng kí tự của xâu "Python", mỗi kí tự trên một dòng.'),
  ('84bd853c-9781-53af-82ef-f7051b2e3d0b'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Kim loại.'),
  ('26fd289f-96ac-54e5-a216-be74c2c20693'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Hiểu rõ hơn về ngôn ngữ cơ thể của người khác.'),
  ('a5e064c6-17c4-5067-97fb-e7e4c8487610'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: <img>'),
  ('b71e4f80-f0a0-5218-b2b8-f83f598add8e'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: <link href="fit.css" style="stylesheet">'),
  ('b418bb02-efdf-542e-9e3f-9fe96d683076'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Xác định thiết bị trong mạng.'),
  ('cb1b353b-3654-5036-b675-01754ac2c1e2'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Switch.'),
  ('c965c5bc-a0f5-544c-937e-eb4becbdb686'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: margin: 20px.'),
  ('4ca4d866-92bc-5ba0-9e34-551a9b4db793'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Sự gia tăng nhanh chóng của dữ liệu, dẫn đến nhu cầu chuyển đổi sang sử dụng dịch vụ đám mây an toàn của các đơn vị, tổ chức.'),
  ('cda46eb5-440f-5bf4-8002-ff9bcfb21ca0'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Yêu cầu AI viết rồi tự diễn giải lại và trích dẫn.')
) AS v(question_id, correct_answer, explanation_md)
JOIN public.questions q ON q.id = v.question_id
ON CONFLICT (question_id) DO NOTHING;

-- Batch 6 (80 câu)
INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
SELECT v.id, t.id, NULL, v.question_type, v.cognitive_level, v.track, v.content_md, v.options, false, true, false
FROM (VALUES
  ('827eebeb-3375-53e0-9d04-c92187b169b8'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT lần 1 – Sở GD&ĐT Sơn La

Thuật ngữ AI được chính thức đề cập lần đầu tiên ở đâu?', '[{"key":"A","text":"Trong truyền thuyết cổ đại Hy Lạp."},{"key":"B","text":"Trong một công trình của Alan Turing."},{"key":"C","text":"Trong công trình năm 1997."},{"key":"D","text":"Tại hội thảo Dartmouth (Mỹ) năm 1956."}]'::jsonb),
  ('f37ec229-6441-5a4e-b7bd-8a7c8041242c'::uuid, '12-D', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT lần 1 – Sở GD&ĐT Sơn La

Ứng xử nhân văn trên không gian mạng có thể góp phần tạo ra điều gì?', '[{"key":"A","text":"Sự gia tăng của hành vi bắt nạt trực tuyến."},{"key":"B","text":"Tăng nguy cơ lừa đảo trực tuyến."},{"key":"C","text":"Một xã hội mạng tích cực."},{"key":"D","text":"Một môi trường mạng tiêu cực."}]'::jsonb),
  ('a76db582-8407-5428-8ecd-fd057a11cfb2'::uuid, '12-B', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT lần 1 – Sở GD&ĐT Sơn La

Trong một công ty, nhân viên sử dụng hệ thống mạng để truy cập các tài nguyên như máy in, máy chủ, tệp và các ứng dụng web. Các máy tính trong công ty được cấu hình để sử dụng giao thức TCP/IP, với các giao thức con như HTTP, FTP, DHCP, và DNS. Một ngày, nhân viên A không thể truy cập được vào một trang web công ty mặc dù các ứng dụng khác như FTP và máy in vẫn hoạt động bình thường. Nhân viên A kiểm tra và nhận thấy rằng các cài đặt của máy tính không có vấn đề gì, nhưng vẫn không thể kết nối với trang web công ty. Người quản trị hệ thống đã kiểm tra và phát hiện rằng dịch vụ DNS của công ty không hoạt động, dẫn đến việc nhân viên A không thể phân giải tên miền của trang web công ty. Sau khi đọc nhận xét trên, một số bạn học sinh đưa các ý kiến sau:', '[{"key":"a","text":"Giao thức DNS chịu trách nhiệm phân giải tên miền thành địa chỉ IP. Việc không thể truy cập vào trang web có thể là do dịch vụ DNS không hoạt động."},{"key":"b","text":"FTP (File Transfer Protocol) là giao thức dùng để gửi email và nhận thông báo từ máy chủ."},{"key":"c","text":"Giao thức HTTP (Hypertext Transfer Protocol) là giao thức mạng được sử dụng chủ yếu để tải các tệp tin từ các máy chủ web và duyệt web."},{"key":"d","text":"Khi DHCP không hoạt động, người dùng sẽ không thể nhận địa chỉ IP từ máy chủ và sẽ không thể kết nối với mạng."}]'::jsonb),
  ('8eb3cc08-b754-5b91-8803-25c88f7393db'::uuid, '11-F', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT lần 1 – Sở GD&ĐT Sơn La

Để quản lý việc mượn sách của học sinh, thư viện một trường THPT đã xây dựng một phần mềm với cơ sở dữ liệu quan hệ gồm ba bảng có cấu trúc như sau:

• Bảng SACH (MaSach, TenSach, TenTacGia, SoLuong)

• Bảng HOCSINH (MaHS, TenHS, Lop)

• Bảng QLMUON (MaHS, MaSach, NgayMuon, NgayTra) Sau khi tìm hiểu dữ liệu của phần mềm, một nhóm học sinh đã đưa ra các nhận xét sau:', '[{"key":"a","text":"MaSach là khóa chính của bảng SACH."},{"key":"b","text":"Trong CSDL quan hệ trên, các trường MaSach, TenSach, TenTacGia, SoLuong, MaHS, TenHS, Lop, NgayMuon, NgayTra được gọi là thuộc tính của bảng."},{"key":"c","text":"Khi nhà trường được bổ sung những đầu sách còn thiếu, cần thực hiện thao tác thêm dữ liệu vào bảng HOCSINH."},{"key":"d","text":"Để thống kê số lần mượn sách trong tháng 3/2024 của học sinh có MAHS là “HS_015” sử dụng bảng HOCSINH và bảng QLMUON."}]'::jsonb),
  ('89f6ddfa-db82-5d29-bd32-f4e8d7243d4b'::uuid, '12-F-CS', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'cs'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT lần 1 – Sở GD&ĐT Sơn La

Một ứng dụng học máy dự đoán giá nhà khu vực Hà Nội được huấn luyện trên một bảng dữ liệu của 1000 căn nhà đã được mua bán trong thời gian gần đây. Mỗi dòng của bảng ứng với một căn nhà và gồm các đặc trưng của căn nhà đó; ví dụ như: địa chỉ, diện tích, khoảng cách tới trung tâm, giá giao dịch. Một số bạn học sinh đưa ra các phát biểu sau:', '[{"key":"a","text":"Phương pháp (thuật toán) học máy là học có giám sát."},{"key":"b","text":"Nhãn của dữ liệu là địa chỉ căn nhà."},{"key":"c","text":"Có thể sử dụng dữ liệu của 1000 căn nhà trên vừa để huấn luyện và vừa để kiểm thử ứng dụng dự đoán giá nhà."},{"key":"d","text":"Ứng dụng học máy trên có thể áp dụng dự đoán giá nhà ở TP Hồ Chí Minh mà không cần thay đổi bất cứ dòng lệnh nào, chỉ cần thay đổi bảng dữ liệu huấn luyện và dữ liệu kiểm thử."}]'::jsonb),
  ('8fc5acac-4196-5a14-9433-19aada3832c4'::uuid, '11-F-CS', 'true_false_group'::public.question_type, 'van_dung'::public.cognitive_level, 'cs'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT lần 1 – Sở GD&ĐT Sơn La

Câu 4: Cho đoạn mã giả sau:

1. def TimKiem(A, K)

2. Xác định phạm vi tìm kiếm là dãy ban đầu

3. Lặp khi vẫn còn phạm vi tìm kiếm

4. Xác định phần tử A[m] ở giữa phạm vi tìm kiếm

5. if K = A[m]: Thông báo tìm thấy K ở vị trí m và kết thúc

6. else if K < A[m]: Phạm vi tìm kiếm nằm ở nửa trái của dãy

7. else: Phạm vi tìm kiếm nằm ở nửa phải của dãy Sau khi đọc đoạn mã giả trên, một số bạn học sinh đã có các nhận xét sau:', '[{"key":"a","text":"Đoạn mã giả trên thực hiện ý tưởng thuật toán đệ quy."},{"key":"b","text":"Đoạn mã giả trên thực hiện ý tưởng thuật toán tìm kiếm nhị phân."},{"key":"c","text":"Với bộ dữ liệu A = [2, 3, 5, 7, 9, 11], K = 9, thuật toán kết thúc sau 2 vòng lặp."},{"key":"d","text":"Để có được chương trình trên ngôn ngữ lập trình Python, cần chuyển các dòng lệnh 2, 3, 4, 5 và 7 sang ngôn ngữ Python."}]'::jsonb),
  ('f3667e6f-c290-5949-a56a-a03cb2a29144'::uuid, '12-F-ICT', 'true_false_group'::public.question_type, 'van_dung'::public.cognitive_level, 'ict'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT lần 1 – Sở GD&ĐT Sơn La

Một bạn học sinh muốn làm website chia sẻ sở thích nấu ăn của mình. Website có một trang Công thức để liệt kê các công thức nấu ăn bạn yêu thích, trong đó các món ăn được phân chia theo các danh mục như món chính, món tráng miệng, đồ uống,... Với mỗi món ăn, bạn đó muốn trình bày công thức, cách chọn nguyên liệu và video hướng dẫn chi tiết. Video này thường được bạn đăng trên YouTube trước đó. Sau đây là một số nhận xét:', '[{"key":"a","text":"Trong mục “Công thức” trên thanh điều hướng, có thể tạo nhiều mục con tương ứng với các danh mục món ăn."},{"key":"b","text":"Khi đăng video, cần tải video từ YouTube về máy rồi mới chèn vào web."},{"key":"c","text":"Nội dung món ăn phải sắp xếp từ trên xuống dưới, không thể đặt ảnh và chữ cùng hàng."},{"key":"d","text":"Phần mềm tạo web chỉ hỗ trợ ảnh .jpeg."}]'::jsonb),
  ('6575626a-2e9e-5a21-8d14-146d1a0a4cbe'::uuid, '11-F-ICT', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'ict'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT lần 1 – Sở GD&ĐT Sơn La

Một trường THPT triển khai hệ thống quản lý điểm thi với 3 bảng:

• HOC_SINH (SBD, HoTen, NgaySinh, GioiTinh, Lop)

• DIEM_THI (MaPhach, D_TOAN, D_ANH, D_TIN)

• PHACH (MaPhach, SBD) Một số ý kiến:', '[{"key":"a","text":"Nếu bảng DIEM_THI trong Excel → dùng hàm AVERAGE để tính điểm trung bình."},{"key":"b","text":"Nên chọn HoTen làm khóa chính bảng HOC_SINH."},{"key":"c","text":"Bảng HOC_SINH và PHACH không có quan hệ."},{"key":"d","text":"Truy vấn SQL:\n\n```sql\nSELECT HOC_SINH.SBD, HOC_SINH.HoTen, DIEM_THI.D_TOAN, DIEM_THI.D_ANH, DIEM_THI.D_TIN\nFROM HOC_SINH\nINNER JOIN (DIEM_THI INNER JOIN PHACH ON DIEM_THI.MaPhach = PHACH.MaPhach) ON HOC_SINH.SBD = PHACH.SBD\nWHERE (((HOC_SINH.SBD)=\"HS_10\"));\n```"}]'::jsonb),
  ('f11d50ab-2220-5183-b795-5f22fbeaf9cd'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT lần 1 (2025–2026) – Sở GD&ĐT Sơn La

Để thay đổi màu chữ của thẻ <h1> sang màu đỏ bằng CSS, ta dùng lệnh nào sau đây?', '[{"key":"A","text":"h1 {background: red;}"},{"key":"B","text":"h1 {text-color: red;}"},{"key":"C","text":"h1 {color: red;}"},{"key":"D","text":"h1 {font: red;}"}]'::jsonb),
  ('66a67dbb-f3fa-5b5f-9946-c414b8393b04'::uuid, '12-F', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT lần 1 (2025–2026) – Sở GD&ĐT Sơn La

Trong bảng HTML, thẻ nào dùng để định nghĩa một hàng (row)?', '[{"key":"A","text":"<td>."},{"key":"B","text":"<th>."},{"key":"C","text":"<table>."},{"key":"D","text":"<tr>."}]'::jsonb),
  ('12567573-fd94-561b-9a58-410408b7aad6'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT lần 1 (2025–2026) – Sở GD&ĐT Sơn La

Sự kiện năm 1997, trí tuệ nhân tạo (AI) đánh bại siêu kỳ thủ cờ vua thế giới Garry Kasparov thuộc về hệ thống nào?', '[{"key":"A","text":"Siri."},{"key":"B","text":"ChatGPT."},{"key":"C","text":"Deep Blue."},{"key":"D","text":"AlphaGo."}]'::jsonb),
  ('2565a09a-3395-55ba-a724-49fbcc1bbca9'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT lần 1 (2025–2026) – Sở GD&ĐT Sơn La

Thẻ <a> trong HTML được dùng để thực hiện công việc gì?', '[{"key":"A","text":"Tạo liên kết (hyperlink)."},{"key":"B","text":"Tạo tiêu đề."},{"key":"C","text":"Định dạng chữ đậm."},{"key":"D","text":"Chèn ảnh."}]'::jsonb),
  ('5d0d2ed3-641b-5d7f-a7b8-00a83e0a5ffe'::uuid, '12-G', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT lần 1 (2025–2026) – Sở GD&ĐT Sơn La

Một kỹ sư cầu nối (BrSE) cần giỏi cả kỹ năng chuyên môn và kỹ năng', '[{"key":"A","text":"giao tiếp và ngoại ngữ."},{"key":"B","text":"nấu ăn."},{"key":"C","text":"sửa điện."},{"key":"D","text":"hội họa."}]'::jsonb),
  ('e014fc30-221f-5cfd-a92f-19d18372d08f'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT lần 1 (2025–2026) – Sở GD&ĐT Sơn La

Một ứng dụng dịch thuật tự động (như Google Translate) sử dụng công nghệ AI trong lĩnh vực nào?', '[{"key":"A","text":"Nhận dạng chữ viết."},{"key":"B","text":"Điều khiển Robot."},{"key":"C","text":"Phân tích dữ liệu lớn."},{"key":"D","text":"Xử lý ngôn ngữ tự nhiên."}]'::jsonb),
  ('93387859-539b-58f8-928c-46bffd56d1ca'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT lần 1 (2025–2026) – Sở GD&ĐT Sơn La

Địa chỉ IPv4 bao gồm bao nhiêu bit?', '[{"key":"A","text":"16 bit."},{"key":"B","text":"64 bit."},{"key":"C","text":"32 bit."},{"key":"D","text":"128 bit."}]'::jsonb),
  ('aedda00a-dcb2-5c8a-a9a3-db9eeb7395bd'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT lần 1 (2025–2026) – Sở GD&ĐT Sơn La

Cho biết kết quả của đoạn mã lệnh HTML sau đây?

```html
<ul>
      <li> Menu
           <ul>
                  <li>Sữa</li>
           </ul>
       </li>
</ul>
```

Tạo ra:', '[{"key":"A","text":"Bảng."},{"key":"B","text":"Danh sách đa cấp."},{"key":"C","text":"Menu ngang."},{"key":"D","text":"Đoạn văn."}]'::jsonb),
  ('c13d50f6-0cd6-5b20-a4ce-02fcf4511c8d'::uuid, '12-G', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT lần 1 (2025–2026) – Sở GD&ĐT Sơn La

Ngành nghề nào đòi hỏi kỹ năng tư duy thuật toán và lập trình sâu nhất?', '[{"key":"A","text":"Nhân viên nhập liệu."},{"key":"B","text":"Nhà phát triển phần mềm (Developer)."},{"key":"C","text":"Kỹ thuật viên bảo trì."},{"key":"D","text":"Telesale."}]'::jsonb),
  ('11356c1e-934c-58ad-95a6-97059f47b0dd'::uuid, '12-D', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT lần 1 (2025–2026) – Sở GD&ĐT Sơn La

Việc gửi email và nhận phản hồi sau một vài giờ là ví dụ của giao tiếp', '[{"key":"A","text":"trực tiếp."},{"key":"B","text":"không đồng bộ."},{"key":"C","text":"ngoại tuyến."},{"key":"D","text":"đồng bộ."}]'::jsonb),
  ('27dc3179-aa1c-5c6d-b306-aef0317e0725'::uuid, '12-G', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT lần 1 (2025–2026) – Sở GD&ĐT Sơn La

Chuyên gia quản trị CSDL có nhiệm vụ chính là gì?', '[{"key":"A","text":"Lập trình web."},{"key":"B","text":"Sửa phần cứng."},{"key":"C","text":"Bán hàng."},{"key":"D","text":"Thiết kế, bảo mật và duy trì hoạt động của hệ thống CSDL."}]'::jsonb),
  ('84024a39-13cf-575c-b367-1072f1e47c09'::uuid, '12-D', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT lần 1 (2025–2026) – Sở GD&ĐT Sơn La

Hành động nào bị coi là vi phạm đạo đức trên không gian mạng?', '[{"key":"A","text":"Giúp đỡ bạn bè."},{"key":"B","text":"Bảo mật mật khẩu."},{"key":"C","text":"Lan truyền tin đồn thất thiệt về người khác."},{"key":"D","text":"Gửi lời cảm ơn."}]'::jsonb),
  ('446edbb8-29cc-5361-873b-d1a3cbb9e0ac'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT lần 1 (2025–2026) – Sở GD&ĐT Sơn La

Để tạo khoảng cách 20px giữa một phần tử HTML và các phần tử xung quanh, ta sử dụng mã lệnh CSS nào sau đây?', '[{"key":"A","text":"margin-all: 20px;"},{"key":"B","text":"margin: 20px;"},{"key":"C","text":"padding: 20px;"},{"key":"D","text":"border: 20px;"}]'::jsonb),
  ('dfdc9c80-4134-5931-a632-0af479a2caf8'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT lần 1 (2025–2026) – Sở GD&ĐT Sơn La

AI tích hợp trong các thiết bị thông minh để nhận dạng khuôn mặt mở khóa điện thoại là ứng dụng của ?', '[{"key":"A","text":"Nhận dạng hình ảnh (computer vision)."},{"key":"B","text":"Hệ chuyên gia."},{"key":"C","text":"Xử lý ngôn ngữ."},{"key":"D","text":"Robot."}]'::jsonb),
  ('4584050f-e7f0-5b88-90b4-e8519e70e51e'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT lần 1 (2025–2026) – Sở GD&ĐT Sơn La

Để chia sẻ một thư mục từ máy tính X cho máy tính Y trong mạng LAN, bước đầu tiên quan trọng nhất là?', '[{"key":"A","text":"Bật tính năng \"File and printer sharing\" trên máy X."},{"key":"B","text":"Tắt Wi-Fi."},{"key":"C","text":"Cắm thêm ổ cứng."},{"key":"D","text":"Cài lại Windows."}]'::jsonb),
  ('7b4eaa67-e17a-5a17-a0f0-b5b116b3b60d'::uuid, '12-F', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT lần 1 (2025–2026) – Sở GD&ĐT Sơn La

Định dạng thẻ <div> có độ dày viền 1px, màu đen, kiểu nét liền là lựa chọn nào sau đây đúng?', '[{"key":"A","text":"div {border: 1px black dashed;}"},{"key":"B","text":"div {outline: 1px black;}"},{"key":"C","text":"div {border: 1px solid black; }"},{"key":"D","text":"div {border: 1px double dashed black;}"}]'::jsonb),
  ('0d8f6851-b368-588c-a31a-68b560f4166b'::uuid, '12-D', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT lần 1 (2025–2026) – Sở GD&ĐT Sơn La

Khi thấy bạn mình bị bắt nạt qua mạng xã hội, hành động nhân văn là :', '[{"key":"A","text":"tham gia bắt nạt cùng."},{"key":"B","text":"bỏ qua."},{"key":"C","text":"chia sẻ nội dung đó."},{"key":"D","text":"động viên bạn và báo cáo (report) nội dung xấu."}]'::jsonb),
  ('ef192c2b-e762-5b56-86ce-b0a701bb3899'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT lần 1 (2025–2026) – Sở GD&ĐT Sơn La

Thuộc tính CSS nào dùng để thay đổi cỡ chữ?', '[{"key":"A","text":"text-size."},{"key":"B","text":"font-weight."},{"key":"C","text":"font-size."},{"key":"D","text":"font-style."}]'::jsonb),
  ('e6c4bdf3-9de7-53be-8183-feb18dfe51c3'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT lần 1 (2025–2026) – Sở GD&ĐT Sơn La

Thiết bị nào có nhiệm vụ chuyển đổi tín hiệu giữa số và tương tự?', '[{"key":"A","text":"Switch."},{"key":"B","text":"Router."},{"key":"C","text":"Repeater."},{"key":"D","text":"Modem."}]'::jsonb),
  ('7dadb24c-c183-5c7a-9dcf-0bc9191154fe'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT lần 1 (2025–2026) – Sở GD&ĐT Sơn La

Để chèn ảnh "logo.png" vào trang web, sử dụng đoạn mã lệnh HTML nào sau đây ?', '[{"key":"A","text":"<img src=\"logo.png\">"},{"key":"B","text":"<img href=\"logo.png\">"},{"key":"C","text":"<img link=\"logo.png\">"},{"key":"D","text":"<image src=\"logo.png\">"}]'::jsonb),
  ('b9ef6f0b-bbe9-5d5a-b04f-ce04698dc10c'::uuid, '10-F', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT lần 1 (2025–2026) – Sở GD&ĐT Sơn La

Chọn một trong hai ngôn ngữ Python hoặc C++ để xem xét đoạn chương trình sau :

**Python:**
```python
s=0
i=10
while  i>= 1:
       s = s + 2*i
       i = i - 2
print(s)
```

**C++:**
```cpp
{int s = 0;
 int i = 10;
    while (i >= 1) {
s = s + 2 * i;
i = i - 2;}
cout << s << endl;
return 0; }
```

Kết quả in ra màn hình sau khi chạy chương trình trên là?', '[{"key":"A","text":"40."},{"key":"B","text":"60."},{"key":"C","text":"50."},{"key":"D","text":"70."}]'::jsonb),
  ('e5480d9c-1557-51d8-869d-5c2c9ad510c9'::uuid, '12-B', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT lần 1 (2025–2026) – Sở GD&ĐT Sơn La

Công ty X thiết lập một hệ thống mạng cho văn phòng mới gồm 50 máy tính và các thiết bị di động. Để hệ thống vận hành ổn định và bảo mật, kỹ thuật viên thực hiện các công việc sau:

- Sử dụng một thiết bị để kết nối các máy tính trong cùng một tầng lại với nhau.

- Cài đặt một thiết bị làm "cửa ngõ" để kết nối mạng của công ty với nhà cung cấp dịch vụ Internet (ISP).

- Thiết lập cơ chế bảo mật để ngăn chặn các truy cập trái phép từ bên ngoài vào mạng nội bộ.

- Sử dụng giao thức để truyền tải các trang web khi nhân viên truy cập trình duyệt. Trong quá trình vận hành, các nhân viên đưa ra các nhận định sau:', '[{"key":"a","text":"Switch là thiết bị dùng để kết nối các máy tính trong cùng một mạng LAN và chuyển tiếp dữ liệu dựa trên địa chỉ MAC."},{"key":"b","text":"Giao thức HTTP/HTTPS được sử dụng để truyền tải dữ liệu giữa trình duyệt web và máy chủ web."},{"key":"c","text":"Modem có chức năng chính là chuyển đổi tín hiệu số sang tín hiệu tương tự (và ngược lại) để truyền dữ liệu qua đường dây điện thoại hoặc cáp quang."},{"key":"d","text":"Tường lửa (Firewall) chỉ có tác dụng ngăn virus lây lan giữa các máy tính trong cùng mạng nội bộ."}]'::jsonb),
  ('7247da1c-a76e-5a9e-b5a1-cb3133710786'::uuid, '11-F-ICT', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'ict'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT lần 1 (2025–2026) – Sở GD&ĐT Sơn La

Trường THPT B xây dựng một hệ thống quản lý thư viện để lưu trữ thông tin:

- Học sinh mượn sách

- Danh mục sách

- Lịch sử mượn – trả Khi phân tích hệ thống, nhóm học sinh lớp 11 đề xuất:

- Mỗi học sinh có một mã số riêng để phân biệt với học sinh khác.

- Mỗi cuốn sách có mã sách riêng.

- Một học sinh có thể mượn nhiều sách, và một cuốn sách có thể được nhiều học sinh mượn (ở các thời điểm khác nhau).

- Giáo viên hướng dẫn sử dụng SQL để tạo bảng và truy vấn dữ liệu. Trong buổi thảo luận, các bạn đưa ra các nhận định sau:', '[{"key":"a","text":"Khóa chính giúp xác định duy nhất một bản ghi trong bảng."},{"key":"b","text":"Khóa chính của một bảng không được phép để trống (giá trị NULL)."},{"key":"c","text":"Khóa ngoài (Foreign Key) dùng để thiết lập mối liên kết giữa dữ liệu của hai bảng với nhau."},{"key":"d","text":"Trường \"Họ và tên\" nên được chọn làm khóa chính vì mỗi học sinh đều có tên riêng."}]'::jsonb),
  ('97bef5b7-3eeb-594a-9043-4c024dbedddd'::uuid, '12-F-CS', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'cs'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT lần 1 (2025–2026) – Sở GD&ĐT Sơn La

TikTok là nền tảng mạng xã hội miễn phí đối với người dùng, nhưng thu phí các doanh nghiệp khi họ muốn chạy quảng cáo để tiếp cận khách hàng tiềm năng. Khi một cửa hàng thời trang mới bắt đầu chạy quảng cáo trên TikTok, trong những ngày đầu số lượt mua hàng còn thấp. Sau một thời gian, hệ thống quảng cáo bắt đầu hiển thị đúng đối tượng quan tâm đến sản phẩm (ví dụ: người hay xem nội dung về thời trang), nên số đơn hàng tăng lên đáng kể. Với vấn đề nêu trên, một số bạn học sinh đưa ra các ý kiến sau:', '[{"key":"a","text":"Thuật toán gợi ý quảng cáo của TikTok thuộc dạng học có giám sát vì nó dựa vào dữ liệu phản hồi như lượt nhấp, lượt mua hàng."},{"key":"b","text":"Hiệu quả quảng cáo tăng dần vì hệ thống liên tục thu thập thêm dữ liệu người dùng trong quá trình chạy quảng cáo để cải thiện mô hình."},{"key":"c","text":"Trong suốt chiến dịch, mô hình học máy hoàn toàn không thay đổi mà chỉ giữ nguyên như ban đầu."},{"key":"d","text":"Nhờ có học máy, mọi chiến dịch quảng cáo trên TikTok đều chắc chắn thành công và có lãi."}]'::jsonb),
  ('ddc13e53-9f80-5e51-a5c7-862c8f966e92'::uuid, '11-F-CS', 'true_false_group'::public.question_type, 'van_dung'::public.cognitive_level, 'cs'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT lần 1 (2025–2026) – Sở GD&ĐT Sơn La

Hàm sau đây trong Python thực hiện một thuật toán tìm kiếm:

```python
def CountGreater(A, K):
    count = 0
    n = len(A)
    for i in range(n):
        if A[i] > K:
            count = count + 1
    return count
```

Một số bạn học sinh đưa ra các nhận xét về thuật toán trên như sau:', '[{"key":"a","text":"Thuật toán đếm số phần tử trong mảng A có giá trị lớn hơn K."},{"key":"b","text":"Với A = [3, 7, 1, 9, 5] và K = 4 thì hàm trả về kết quả là 3."},{"key":"c","text":"Thuật toán trên có độ phức tạp là O(n)."},{"key":"d","text":"Thuật toán trên có độ phức tạp là O(n²)."}]'::jsonb),
  ('1d7bd941-8480-520d-931c-5bf05d1c08f9'::uuid, '12-F-ICT', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'ict'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT lần 1 (2025–2026) – Sở GD&ĐT Sơn La

Chị gái em vừa thành lập một trung tâm dạy kỹ năng mềm cho học sinh THPT. Để quảng bá hình ảnh và thu hút học viên, chị muốn xây dựng một website giới thiệu các khóa học, lịch khai giảng và cho phép đăng ký học trực tuyến. Biết em đang học công nghệ thông tin, chị nhờ em tư vấn và hỗ trợ phối hợp với đơn vị thiết kế website. Trong quá trình trao đổi, em đưa ra một số nhận định sau:', '[{"key":"a","text":"Website cần cung cấp đầy đủ thông tin về khóa học, học phí và cách thức đăng ký để người học dễ dàng tìm hiểu."},{"key":"b","text":"Vì trung tâm mới thành lập nên không cần chú ý đến bảo mật thông tin người dùng khi họ đăng ký trực tuyến."},{"key":"c","text":"Giao diện website nên được thiết kế phù hợp với đối tượng học sinh THPT, có màu sắc và hình ảnh trẻ trung, dễ tiếp cận."},{"key":"d","text":"Website chỉ cần hoạt động tốt trên máy tính, không cần quan tâm đến việc hiển thị trên điện thoại vì học sinh chủ yếu học ở trường."}]'::jsonb),
  ('0f73df8e-f796-5635-974a-b2c4f82fd2fb'::uuid, '11-F-ICT', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'ict'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT lần 1 (2025–2026) – Sở GD&ĐT Sơn La

Siêu thị Minh Anh xây dựng hệ thống cơ sở dữ liệu để quản lí bán hàng, gồm các bảng:

- KHACHHANG (MaKH, TenKH, DienThoai) – lưu thông tin khách hàng: mã khách hàng, tên khách hàng, điện thoại.

- SANPHAM (MaSP, TenSP, GiaBan, SoLuongTon) – lưu thông tin sản phẩm: mã sản phẩm, tên sản phẩm, giá bán, số lượng tồn.

- HOADON (MaHD, MaKH, NgayLap) – lưu thông tin hóa đơn: mã hóa đơn, mã khách hàng, ngày lập.

- CTHD (MaHD, MaSP, SoLuong, DonGia) – lưu chi tiết từng sản phẩm trong hóa đơn: mã hóa đơn, mã sản phẩm, số lượng, đơn giá. Biết rằng:

MaKH trong HOADON là khóa ngoại. MaHD và MaSP trong CTHD tạo thành khóa chính của bảng CTHD. Bạn An đưa ra các nhận định sau:', '[{"key":"a","text":"Để tính tổng tiền của từng hóa đơn, sử dụng câu lệnh:\n\n```sql\nSELECT MaHD, SUM(SoLuong * DonGia) AS TongTien\nFROM CTHD\nGROUP BY MaHD;\n```"},{"key":"b","text":"Muốn đếm số lượng hóa đơn của mỗi khách hàng, sử dụng:\n\n```sql\nSELECT MaKH, COUNT(MaHD)\nFROM HOADON;\n```"},{"key":"c","text":"Nếu bảng SANPHAM được lưu trên một bảng tính Excel thì sử dụng hàm MAX để biết được sản phẩm nào có giá bán cao nhất."},{"key":"d","text":"Câu lệnh sau dùng để hiển thị tên khách hàng và ngày lập hóa đơn:\n\n```sql\nSELECT TenKH, NgayLap\nFROM KHACHHANG, HOADON;\n-\n```"}]'::jsonb),
  ('b2827d54-dcad-560d-8043-a9e69448079c'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Đề TN THPT 2026 (Đợt 1) – Sở GD&ĐT Tuyên Quang

Phương án nào sau đây thể hiện sự khác biệt giữa Trí tuệ nhân tạo hẹp (AI hẹp) và Trí tuệ nhân tạo tổng quát (AI tổng quát)?', '[{"key":"A","text":"AI tổng quát chỉ có khả năng xử lý ngôn ngữ tự nhiên, trong khi AI hẹp có thể làm mọi nhiệm vụ."},{"key":"B","text":"AI hẹp chỉ hoạt động trong lĩnh vực tài chính, còn AI tổng quát hoạt động trong lĩnh vực công nghệ thông tin."},{"key":"C","text":"AI hẹp chỉ thực hiện được một nhiệm vụ cụ thể, trong khi AI tổng quát có khả năng tự học và thích nghi như con người."},{"key":"D","text":"AI hẹp có thể tự ra quyết định mà không cần dữ liệu, còn AI tổng quát thì không."}]'::jsonb),
  ('6725bbb6-afc7-57c5-baa8-a40df3bae380'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Đề TN THPT 2026 (Đợt 1) – Sở GD&ĐT Tuyên Quang

Cấu trúc của văn bản HTML được viết bằng cặp thẻ nào sau đây?', '[{"key":"A","text":"<body> ... </body>"},{"key":"B","text":"<head> ... </head>"},{"key":"C","text":"<p> ... </p>"},{"key":"D","text":"<html> ... </html>"}]'::jsonb),
  ('6b5bc7d9-6faa-570b-9ef7-e5039e180062'::uuid, '10-F', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Đề TN THPT 2026 (Đợt 1) – Sở GD&ĐT Tuyên Quang

Chọn một trong hai ngôn ngữ Python hoặc C++ để xem xét đoạn chương trình sau:

**Python:**
```python
s = 0
for i in range(6):
    s += i * i
print(s)
```

**C++:**
```cpp
#include <bits/stdc++.h>
using namespace std;
int main() {
    int s = 0;
    for (int i = 0; i < 6; i++) {
        s += i * i;     }
    cout << s; }
```

Phương án nào sau đây chỉ ra đúng giá trị của biến s trong chương trình trên?', '[{"key":"A","text":"55"},{"key":"B","text":"45"},{"key":"C","text":"36"},{"key":"D","text":"64"}]'::jsonb),
  ('a73489cc-fae7-515c-a0fa-d50b12f30488'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Đề TN THPT 2026 (Đợt 1) – Sở GD&ĐT Tuyên Quang

Bạn An muốn nhúng một video từ YouTube vào trang web cá nhân của mình. Trong thẻ <iframe> bạn An cần sử dụng thuộc tính nào sau đây?', '[{"key":"A","text":"link"},{"key":"B","text":"src"},{"key":"C","text":"href"},{"key":"D","text":"embed"}]'::jsonb),
  ('c7fe4515-426e-5cb5-9e4b-a5b00a97c5af'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Đề TN THPT 2026 (Đợt 1) – Sở GD&ĐT Tuyên Quang

Hệ thống nào sau đây là hệ thống có khả năng suy luận của AI?', '[{"key":"A","text":"Công cụ tìm kiếm Google."},{"key":"B","text":"Hệ thống khuyến nghị YouTube."},{"key":"C","text":"Máy tính điều khiển xe tự lái."},{"key":"D","text":"Hệ thống chẩn đoán y tế."}]'::jsonb),
  ('fd7e2b89-e996-546b-825a-f0cb837f225a'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Đề TN THPT 2026 (Đợt 1) – Sở GD&ĐT Tuyên Quang

Vì sao các máy tính trong mạng Internet có thể hoạt động và trao đổi thông tin với nhau?', '[{"key":"A","text":"Vì chúng cùng sử dụng một ngôn ngữ lập trình."},{"key":"B","text":"Vì chúng cùng sử dụng bộ giao thức truyền thông TCP/IP."},{"key":"C","text":"Vì chúng đều được đánh địa chỉ IP."},{"key":"D","text":"Vì chúng có cùng hệ điều hành Windows."}]'::jsonb),
  ('3e2db2d0-bb33-5f5d-a61a-5d304b8c4adc'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Đề TN THPT 2026 (Đợt 1) – Sở GD&ĐT Tuyên Quang

Cú pháp nào sau đây là đúng cho thẻ Doctype?', '[{"key":"A","text":"<!DOCTYPE html>"},{"key":"B","text":"<DOCTYPE/html>"},{"key":"C","text":"<IDOCTYPE html>"},{"key":"D","text":"<!DOCTYPE-html>"}]'::jsonb),
  ('33eb74ff-b766-52d3-acf4-0f749664f0c9'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Đề TN THPT 2026 (Đợt 1) – Sở GD&ĐT Tuyên Quang

Phương án nào sau đây chỉ ra đúng cụm từ viết tắt của từ HTML?', '[{"key":"A","text":"Hyper Text Makeup Language."},{"key":"B","text":"Hyperlinks Text Markup Language."},{"key":"C","text":"Home Tool Markup Language."},{"key":"D","text":"Hyper Text Markup Language."}]'::jsonb),
  ('d0522448-b7f9-5c69-be11-a2f6f1d26b25'::uuid, '12-D', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Đề TN THPT 2026 (Đợt 1) – Sở GD&ĐT Tuyên Quang

Hành vi nào sau đây không phù hợp với tính nhân văn khi giao tiếp trong không gian mạng?', '[{"key":"A","text":"Tôn trọng ý kiến và quan điểm của người khác."},{"key":"B","text":"Kiểm tra tính chính xác của thông tin trước khi đăng bài hoặc chia sẻ."},{"key":"C","text":"Chủ động tìm hiểu thêm thông tin trước khi đưa ra ý kiến của mình."},{"key":"D","text":"Đưa ra những bình luận không liên quan hoặc gây rối cuộc trò chuyện."}]'::jsonb),
  ('e2059fd4-7adb-5c91-8a46-48cbc294eddc'::uuid, '12-G', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Đề TN THPT 2026 (Đợt 1) – Sở GD&ĐT Tuyên Quang

Để cải thiện hiệu suất hoạt động của máy tính, phương án nào sau đây không nên thực hiện?', '[{"key":"A","text":"Kiểm tra và loại bỏ các phần mềm ứng dụng độc hại."},{"key":"B","text":"Tăng thêm dung lượng bộ nhớ RAM."},{"key":"C","text":"Cập nhật hệ điều hành và các phần mềm ứng dụng."},{"key":"D","text":"Cài đặt thêm các phần mềm ứng dụng."}]'::jsonb),
  ('fd0276cd-5a3c-5fc9-9892-1ed97e83c0b0'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Đề TN THPT 2026 (Đợt 1) – Sở GD&ĐT Tuyên Quang

Trong HTML, thẻ nào sau đây là thẻ đơn?', '[{"key":"A","text":"<img>"},{"key":"B","text":"<p></p>"},{"key":"C","text":"<div></div>"},{"key":"D","text":"<h1></h1>"}]'::jsonb),
  ('1233c628-f0a3-5601-8544-ce859680aa87'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Đề TN THPT 2026 (Đợt 1) – Sở GD&ĐT Tuyên Quang

Bạn đang xây dựng một biểu mẫu đăng ký thông tin dự thi tốt nghiệp và cần tạo một trường chọn dân tộc (Kinh, Tày, Dao, ..., Khác). Bạn sẽ sử dụng thẻ nào trong các phương án sau đây?', '[{"key":"A","text":"<textarea>"},{"key":"B","text":"<select> (kết hợp với <option>)"},{"key":"C","text":"<input type=\"checkbox\">"},{"key":"D","text":"<input type=\"text\""}]'::jsonb),
  ('2d8dd908-6f0e-5ff6-ab9e-c4d6246f7c8d'::uuid, '12-G', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Đề TN THPT 2026 (Đợt 1) – Sở GD&ĐT Tuyên Quang

Bạn Lan vừa tốt nghiệp ngành công nghệ thông tin và rất giỏi về lập trình, theo em bạn Lan phù hợp với vị trí việc làm nào dưới đây?', '[{"key":"A","text":"Kỹ sư phát triển web."},{"key":"B","text":"Chuyên viên triển khai phần mềm."},{"key":"C","text":"Chuyên viên hỗ trợ kỹ thuật."},{"key":"D","text":"Quản trị hệ thống."}]'::jsonb),
  ('8d3d6b24-c578-5d69-bb8f-c48032e6d7d9'::uuid, '12-B', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Đề TN THPT 2026 (Đợt 1) – Sở GD&ĐT Tuyên Quang

Trong phòng thực hành Tin học có nhiều máy tính, giáo viên dùng thiết bị nào sau đây để kết nối các máy tính đó thành mạng LAN?', '[{"key":"A","text":"Switch."},{"key":"B","text":"Modem."},{"key":"C","text":"WAP."},{"key":"D","text":"Router."}]'::jsonb),
  ('ee55aaa1-a92a-5a40-9821-633f54dc8a6f'::uuid, '12-D', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Đề TN THPT 2026 (Đợt 1) – Sở GD&ĐT Tuyên Quang

Khi bạn nhận được email yêu cầu cung cấp thông tin cá nhân để nhận thưởng, bạn chọn phương án nào sau đây?', '[{"key":"A","text":"Xóa email ngay lập tức vì đó có thể là hành vi lừa đảo."},{"key":"B","text":"Mở các liên kết trong email để kiểm tra thông tin."},{"key":"C","text":"Cung cấp thông tin cá nhân để nhận thưởng."},{"key":"D","text":"Trả lời email và yêu cầu thêm thông tin để hiểu rõ hơn."}]'::jsonb),
  ('02eb9c20-cdd8-5aa2-96df-17a6e9610e16'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Đề TN THPT 2026 (Đợt 1) – Sở GD&ĐT Tuyên Quang

Thẻ HTML nào sau đây dùng để tạo danh sách không có thứ tự?', '[{"key":"A","text":"<ul></ul>"},{"key":"B","text":"<dl></dl>"},{"key":"C","text":"<ol></ol>"},{"key":"D","text":"<li></li>"}]'::jsonb),
  ('18f275dc-bffd-5b3d-bcbd-3c826430ea0b'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Đề TN THPT 2026 (Đợt 1) – Sở GD&ĐT Tuyên Quang

Mã HTML nào sau đây được sử dụng để tạo hộp nhập mật khẩu cho phép ẩn kí tự khi nhập?', '[{"key":"A","text":"<input type=\"password\" visibility=\"hidden\">"},{"key":"B","text":"<input type=\"password\">"},{"key":"C","text":"<input type=\"text\">"},{"key":"D","text":"<input type=\"password\" display=\"none\">"}]'::jsonb),
  ('9bca913e-74c5-52ad-bdd8-45c002a8657c'::uuid, '12-G', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Đề TN THPT 2026 (Đợt 1) – Sở GD&ĐT Tuyên Quang

Kỹ năng nào sau đây là quan trọng nhất đối với một chuyên viên an ninh mạng?', '[{"key":"A","text":"Thiết kế đồ họa."},{"key":"B","text":"Phân tích và phát hiện lỗ hổng bảo mật."},{"key":"C","text":"Quản lý dự án."},{"key":"D","text":"Lập trình."}]'::jsonb),
  ('db7fd5c2-a0c9-5b2c-b11a-f74f03103faf'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Đề TN THPT 2026 (Đợt 1) – Sở GD&ĐT Tuyên Quang

Phương án nào sau đây là chức năng chính của Modem?', '[{"key":"A","text":"Bảo mật mạng Internet cho thiết bị đầu cuối."},{"key":"B","text":"Chia sẻ kết nối Internet cho nhiều thiết bị khác nhau trong mạng."},{"key":"C","text":"Chuyển đổi tín hiệu số thành tín hiệu tương tự và ngược lại."},{"key":"D","text":"Lưu trữ dữ liệu nhận được của các thiết bị trong mạng."}]'::jsonb),
  ('91d05760-e911-5002-8fbe-a7a62d2a356a'::uuid, '12-D', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Đề TN THPT 2026 (Đợt 1) – Sở GD&ĐT Tuyên Quang

Nếu phát hiện hành vi lừa đảo hoặc thông tin sai lệch trên Internet, cách hành động nào sau đây là đúng đắn nhất?', '[{"key":"A","text":"Lan truyền thông tin đó để mọi người đều biết, dù chưa kiểm chứng."},{"key":"B","text":"Kiểm tra tính xác thực của thông tin, sau đó báo cáo cho nền tảng hoặc cơ quan chức năng."},{"key":"C","text":"Phớt lờ và không can thiệp vì cho rằng đó không phải việc của mình."},{"key":"D","text":"Chia sẻ thông tin đó ngay lập tức để cảnh báo bạn bè và người thân."}]'::jsonb),
  ('f2e0e782-9241-58e6-9ab2-889f3936939a'::uuid, '11-F', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Đề TN THPT 2026 (Đợt 1) – Sở GD&ĐT Tuyên Quang

Trường THPT ABC sử dụng một cơ sở dữ liệu để quản lý thông tin học sinh, bao gồm họ tên, lớp, ngày sinh, điểm học tập và hạnh kiểm. Một phụ huynh đã đưa ra một số nhận xét như sau:', '[{"key":"a","text":"Cơ sở dữ liệu giúp lưu trữ và quản lý thông tin học sinh một cách có hệ thống."},{"key":"b","text":"Mỗi học sinh trong cơ sở dữ liệu đều có một mã định danh riêng để phân biệt với học sinh khác."},{"key":"c","text":"Cơ sở dữ liệu chỉ có thể lưu trữ dữ liệu dạng văn bản, không lưu được số hay ngày tháng."},{"key":"d","text":"Việc sử dụng cơ sở dữ liệu giúp nhà trường tìm kiếm, cập nhật và thống kê thông tin học sinh nhanh chóng hơn."}]'::jsonb),
  ('d8a62718-5944-56b0-8711-29cd692f8a92'::uuid, '12-B', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Đề TN THPT 2026 (Đợt 1) – Sở GD&ĐT Tuyên Quang

Trường THPT XYZ có một hệ thống mạng máy tính gồm một phòng tin học với nhiều máy tính phục vụ học tập, giảng dạy và một số thiết bị dùng chung như máy in. Sau đây là một số nhận xét của bạn Lan:', '[{"key":"a","text":"Máy in được kết nối vào mạng có thể dùng chung cho giáo viên và học sinh."},{"key":"b","text":"Các máy tính trong phòng tin học không thể chia sẻ dữ liệu với nhau thông qua mạng."},{"key":"c","text":"Hệ thống mạng của trường THPT XYZ là mạng cục bộ (LAN)."},{"key":"d","text":"Mạng máy tính của trường THPT XYZ chỉ hoạt động trong phạm vi nhà trường."}]'::jsonb),
  ('979e85ed-e6d7-511c-9174-bb9e11b76c6c'::uuid, '11-F-CS', 'true_false_group'::public.question_type, 'van_dung'::public.cognitive_level, 'cs'::public.topic_track, '> 🏛️ **Nguồn:** Đề TN THPT 2026 (Đợt 1) – Sở GD&ĐT Tuyên Quang

Trong một tiết học thực hành lập trình, cô giáo ra đề bài và các học sinh thực hiện trong thời gian cho phép. Hết thời gian thực hành, cô giáo yêu cầu cả lớp dừng lại theo dõi và nhận xét bài của một bạn mà cô đang trình chiếu trên màn hình:

**Python:**
```python
def Tinh(A):
    s = 0
    dem = 0
    for i in range(len(A)):
        for j in range(len(A[i])):
            s += A[i][j]
            dem += 1
    return s/dem
A = [[2, 4, 1], [3, 5, 2]]
res = Tinh(A)
print(res)
```

**C++:**
```cpp
#include <bits/stdc++.h>
using namespace std;
double Tinh(int A[][3], int r, int c)
{
    int s=0, dem=0;
    for (int i=0; i<r; i++) {
        for (int j=0; j<c; j++) {
            s += A[i][j];
            dem++;  } }
    return (double)s/dem; }
int main() {
    int A[2][3] = {{2,4,1}, {3,5,2}};
    double res = Tinh(A, 2, 3);
    cout << res << endl;
    return 0; }
```

Sau khi cô đưa ra yêu cầu trên, bạn Minh đã xung phong trả lời và đưa ra các nhận xét sau:', '[{"key":"a","text":"Trong thân hàm Tinh(A) thì A là kiểu dữ liệu hàng đợi."},{"key":"b","text":"Chương trình trên có sử dụng kỹ thuật duyệt."},{"key":"c","text":"Chương trình trên thực hiện tính trung bình cộng của các phần tử và trả ra kết quả là một số thực."},{"key":"d","text":"Nếu ma trận có các hàng không đều về số cột như [1, 2], [4, 6, 7] chương trình sẽ gây lỗi khi chạy."}]'::jsonb),
  ('24bf3a2b-5667-5ab4-b502-9d658438306d'::uuid, '12-F-CS', 'true_false_group'::public.question_type, 'van_dung'::public.cognitive_level, 'cs'::public.topic_track, '> 🏛️ **Nguồn:** Đề TN THPT 2026 (Đợt 1) – Sở GD&ĐT Tuyên Quang

Một bệnh viện muốn triển khai trí tuệ nhân tạo để hỗ trợ bác sĩ chẩn đoán bệnh dựa trên hình ảnh X- quang.', '[{"key":"a","text":"Để đảm bảo mô hình AI hoạt động tốt, bệnh viện cần cập nhật dữ liệu mới và đánh giá mô hình định kỳ."},{"key":"b","text":"Học máy có thể phân tích hình ảnh X-quang để phát hiện dấu hiệu bất thường."},{"key":"c","text":"Nếu dữ liệu huấn luyện có sai sót hoặc thiên lệch, mô hình có thể đưa ra kết quả không chính xác."},{"key":"d","text":"Một mô hình học máy chỉ cần được huấn luyện một lần và không cần cập nhật sau đó."}]'::jsonb),
  ('ec2a1919-d5c3-54de-8abf-0988c821f997'::uuid, '12-F-ICT', 'true_false_group'::public.question_type, 'van_dung'::public.cognitive_level, 'ict'::public.topic_track, '> 🏛️ **Nguồn:** Đề TN THPT 2026 (Đợt 1) – Sở GD&ĐT Tuyên Quang

Bạn Minh muốn thực hiện tạo website cho câu lạc bộ thể thao của trường gồm ba trang web sau: Giới thiệu câu lạc bộ, Lịch thi đấu, Hình ảnh hoạt động. Bạn Diệp đã đưa ra một số gợi ý sau cho Minh:', '[{"key":"a","text":"Tên miền của 3 trang web trên là có thể giống nhau."},{"key":"b","text":"Khi chèn video về các hoạt động thể thao thì Minh nên tải video đó lên YouTube trước, sau đó nhúng vào trang web để tối ưu hiển thị và tốc độ."},{"key":"c","text":"Có thể sử dụng các công cụ trực tuyến như Google Sites hoặc Wix để tạo website thay vì viết mã HTML từ đầu."},{"key":"d","text":"Hình ảnh trên website được sắp xếp theo bố cục khác nhau để hiển thị trực quan hơn."}]'::jsonb),
  ('4e6240a3-09f0-5654-88a3-871bbfe4ff5f'::uuid, '11-F-ICT', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'ict'::public.topic_track, '> 🏛️ **Nguồn:** Đề TN THPT 2026 (Đợt 1) – Sở GD&ĐT Tuyên Quang

Cho cơ sở dữ liệu của một cửa hàng tạp hóa gồm ba bảng có cấu trúc như sau:

• KHACHHANG (MaKH, TenKH, DiaChi, SoDT) lưu thông tin: mã khách hàng, tên khách hàng, địa chỉ và số điện thoại của khách hàng.

• SANPHAM (MaSP, TenSP, GiaBan, SoLuong) lưu thông tin: mã sản phẩm, tên sản phẩm, giá bán, số lượng sản phẩm hiện có trong cửa hàng.

• HOADON (MaHD, MaSP, MaKH, NgayBan, SoLuong, TongTien) lưu thông tin: mã hóa đơn, mã sản phẩm, mã khách hàng, ngày bán, số lượng và tổng tiền khách hàng cần thanh toán. Một nhóm học sinh thảo luận về việc sử dụng các phần mềm khai thác cơ sở dữ liệu trên như sau:', '[{"key":"a","text":"Trong phần mềm quản trị cơ sở dữ liệu, MaSP và MaKH là khóa chính của bảng HOADON."},{"key":"b","text":"Sử dụng phần mềm bảng tính Excel có thể dùng hàm Max để biết được sản phẩm nào có giá bán cao nhất."},{"key":"c","text":"Trong phần mềm quản trị cơ sở dữ liệu, câu lệnh SQL sau hiển thị danh sách các khách hàng đã mua sản phẩm có mã sản phẩm là “BG”.\n\n```sql\nSELECT KHACHHANG.TenKH\nFROM KHACHHANG INNER JOIN HOADON ON KHACHHANG.MaKH = HOADON.MaKH\nWHERE HOADON.MaSP = ''BG'';\n```"},{"key":"d","text":"Không lọc được các khách hàng có tên khách hàng là “Mai” trong phần mềm bảng tính Excel."}]'::jsonb),
  ('d7405d8c-211b-537d-94c5-16eb762887ca'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Khánh Hoà

Câu lệnh CSS nào sau đây sẽ thay đổi màu nền của một trang web thành màu xanh da trời?', '[{"key":"A","text":"body { color: blue; }"},{"key":"B","text":"html { border: blue; }"},{"key":"C","text":"body { background: blue; }"},{"key":"D","text":"div { background-color: blue; }"}]'::jsonb),
  ('bd98a4df-10ec-5f63-a9ee-35fef910c091'::uuid, '10-F', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Khánh Hoà

Phương án nào sau đây không phải là tên một ngôn ngữ lập trình bậc cao?', '[{"key":"A","text":"TypeScript."},{"key":"B","text":"C++."},{"key":"C","text":"Machine Code."},{"key":"D","text":"Java."}]'::jsonb),
  ('8920bf81-fe6a-5b37-b6c1-d8c720c0325f'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Khánh Hoà

Phương án nào sau đây không có ứng dụng AI trong giáo dục hiện nay?', '[{"key":"A","text":"Gởi báo cáo phân tích kết quả học tập cho giáo viên từ dữ liệu lớp học."},{"key":"B","text":"Gợi ý kế hoạch học tập cá nhân dựa trên kết quả đánh giá của học sinh."},{"key":"C","text":"Xây dựng bài giảng thủ công theo mục tiêu và nội dung của môn học."},{"key":"D","text":"Sử dụng phân tích dữ liệu lớn để đánh giá xu hướng học tập của học sinh."}]'::jsonb),
  ('8742f671-d4ed-59d2-9520-6830537d2fd0'::uuid, '10-F', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Khánh Hoà

Sử dụng ngôn ngữ lập trình Python hoặc C++ để tìm hiểu đoạn chương trình sau:

**Python:**
```python
s = 2
for i in range(1, 7):
    if i % 2 == 0 or i % 3 == 0:
        s = s + i
    else:
        s = s - 1
print(s)
```

**C++:**
```cpp
int s = 2;
for (int i = 1; i < 7; i++) {
    if (i % 2 == 0 || i % 3 == 0)
        s = s + i;
    else
        s = s - 1; }
cout << s << endl;
```

Phương án nào sau đây nêu đúng kết quả của s sau khi thực hiện đoạn chương trình trên?', '[{"key":"A","text":"11"},{"key":"B","text":"13"},{"key":"C","text":"9"},{"key":"D","text":"15"}]'::jsonb),
  ('96916398-7858-5cd6-8d8a-8abdd85b10ff'::uuid, '12-F', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Khánh Hoà

Cho đoạn CSS sau: .card p { color: green;} Khi thực hiện đoạn mã CSS trên, kết luận nào dưới đây là đúng?', '[{"key":"A","text":"Các thẻ <p> nằm trong phần tử có class \"card\" sẽ có màu xanh."},{"key":"B","text":"Tất cả các thẻ <p> sẽ có màu chữ xanh lá."},{"key":"C","text":"Các thẻ có class \"card\" và có thẻ <p> liền kề sẽ có màu xanh."},{"key":"D","text":"Thẻ có id \"card\" chứa <p> sẽ có màu nền xanh lá."}]'::jsonb),
  ('4fd1614a-28df-5dae-b9ea-ac65aa285c57'::uuid, '12-G', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Khánh Hoà

Phát biểu nào sau đây nêu đúng trách nhiệm của người quản trị và bảo trì hệ thống?', '[{"key":"A","text":"Thiết lập nội dung truyền thông và kế hoạch quảng bá sản phẩm trên nền tảng kĩ thuật số."},{"key":"B","text":"Giám sát, vận hành hệ thống và xử lí sự cố để đảm bảo hệ thống luôn hoạt động ổn định."},{"key":"C","text":"Thiết kế giao diện ứng dụng giúp nâng cao trải nghiệm người dùng khi thao tác trực tuyến."},{"key":"D","text":"Phát triển ứng dụng hệ thống nhằm hỗ trợ công việc và tích hợp với cơ sở dữ liệu nội bộ."}]'::jsonb),
  ('6d98984d-ffcd-5f3a-8e07-48b59d8cf6fc'::uuid, '12-G', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Khánh Hoà

Bạn A đang tìm hiểu các ngành nghề trong lĩnh vực “Truyền thông đa phương tiện” để chọn ngành học phù hợp với sở thích của mình. Bạn A cảm thấy rất hứng thú với công việc sáng tạo nội dung, thiết kế đồ họa, dựng video vì những hoạt động này giúp bạn A phát huy tối đa khả năng sáng tạo và tư duy thẩm mĩ. Tình huống này, công việc nào sau đây là phù hợp nhất với sở thích của bạn A?', '[{"key":"A","text":"Thiết kế hình ảnh, biên tập video và hoàn thiện sản phẩm cho các kênh truyền thông trực tuyến."},{"key":"B","text":"Lên ý tưởng, triển khai các chiến dịch truyền thông đa kênh trên nền tảng truyền thống và số."},{"key":"C","text":"Phân tích hành vi người dùng và tối ưu hóa hiệu quả quảng bá trên các nền tảng kỹ thuật số."},{"key":"D","text":"Lập trình và vận hành nền tảng công nghệ số hỗ trợ các hoạt động truyền thông đa phương tiện."}]'::jsonb),
  ('9120f723-3d1f-5df5-901a-ae0338297ef5'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Khánh Hoà

Trong HTML, để chia nội dung trang thành các phần logic có thể tái sử dụng hoặc định dạng riêng biệt, thẻ nào sau đây sẽ được dùng?', '[{"key":"A","text":"<body>"},{"key":"B","text":"<head>"},{"key":"C","text":"<a>"},{"key":"D","text":"<div>"}]'::jsonb),
  ('5d8ec799-2264-5066-bd24-85b061af61e2'::uuid, '12-D', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Khánh Hoà

Trong quá trình đăng kí tài khoản trên một nền tảng học trực tuyến, hệ thống yêu cầu cung cấp thông tin (họ tên, ngày sinh, số điện thoại, địa chỉ email). Bạn A cảm thấy lo lắng về quyền riêng tư nhưng vẫn muốn hoàn tất việc đăng kí để sử dụng dịch vụ học tập. Tình huống này, phương án nào sau đây là phù hợp nhất mà bạn A nên lựa chọn?', '[{"key":"A","text":"Cung cấp đầy đủ thông tin cá nhân theo yêu cầu mà không cần kiểm tra điều khoản sử dụng."},{"key":"B","text":"Tìm hiểu kĩ chính sách bảo mật và chỉ cung cấp thông tin cần thiết khi thấy nền tảng đủ tin cậy."},{"key":"C","text":"Sử dụng thông tin của người thân để đăng kí nhanh nhưng không cần điền dữ liệu chính xác."},{"key":"D","text":"Tạo tài khoản phụ với dữ liệu ngẫu nhiên để sử dụng tạm thời mà không cần xác thực thông tin."}]'::jsonb),
  ('30fdf16e-4359-59be-a20e-d11dfa43042d'::uuid, '12-F', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Khánh Hoà

Trong HTML, thẻ nào sau đây được dùng để tạo một hàng mới trong bảng?', '[{"key":"A","text":"<th>"},{"key":"B","text":"<table>"},{"key":"C","text":"<td>"},{"key":"D","text":"<tr>"}]'::jsonb),
  ('a7062d05-af33-5756-9065-df8941a8dec1'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Khánh Hoà

Công ty Chiến Thắng triển khai hệ thống xử lí văn bản tự động để hỗ trợ nhân viên soạn thảo báo cáo nhanh chóng, chính xác và phù hợp ngữ cảnh chuyên môn. Giải pháp nào sau đây ứng dụng AI hiệu quả nhất để nâng cao hiệu suất công việc?', '[{"key":"A","text":"AI gợi ý cách định dạng bố cục, căn chỉnh văn bản và lựa chọn kiểu trình bày phù hợp ngữ cảnh."},{"key":"B","text":"AI hỗ trợ chọn mẫu văn bản có sẵn phù hợp và tự động điền nội dung theo yêu cầu công việc."},{"key":"C","text":"AI phát hiện lỗi chính tả, lỗi ngữ pháp và đề xuất cách diễn đạt phù hợp ngữ cảnh chuyên môn."},{"key":"D","text":"AI tự động lưu trữ văn bản định kì và cảnh báo khi có nội dung thay đổi nhưng chưa lưu trữ."}]'::jsonb),
  ('ba49e3d0-54f3-5094-9ba1-a8075c718a87'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Khánh Hoà

Trong các thẻ HTML sau, thẻ nào dùng để tạo một biểu mẫu (form) thu thập dữ liệu người dùng?', '[{"key":"A","text":"<input>"},{"key":"B","text":"<textarea>"},{"key":"C","text":"<form>"},{"key":"D","text":"<a>"}]'::jsonb),
  ('c3ad9f9e-855b-583b-be46-53aa43d87c83'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Khánh Hoà

Điểm khác biệt nào sau đây là đúng nhất khi so sánh với thẻ <div> với thẻ <a> trong HTML?', '[{"key":"A","text":"Thẻ <div> được dùng để hiển thị hình ảnh, còn thẻ <a> dùng để hiển thị video."},{"key":"B","text":"Thẻ <div> dùng để nhóm và bố cục nội dung, còn thẻ <a> dùng để tạo liên kết đến trang khác."},{"key":"C","text":"Thẻ <div> dùng để định dạng văn bản, còn thẻ <a> dùng để tạo tiêu đề."},{"key":"D","text":"Thẻ <div> hiển thị nội dung như nút bấm, còn thẻ <a> dùng để tạo biểu mẫu."}]'::jsonb),
  ('91baa6fc-b9d8-5260-b1b3-be2bb9647179'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Khánh Hoà

Trong HTML, tác dụng nào sau đây là tác dụng của thuộc tính controls trong thẻ <audio>?', '[{"key":"A","text":"Giới hạn thời gian phát tệp âm thanh trên trang web."},{"key":"B","text":"Ẩn âm thanh khỏi giao diện người dùng hoàn toàn."},{"key":"C","text":"Tự động phát âm thanh ngay khi tải trang web xong."},{"key":"D","text":"Hiển thị các nút điều khiển phát âm thanh cho người dùng."}]'::jsonb),
  ('a8f4c5e6-1d04-53dd-8567-addbae5755a7'::uuid, '10-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Khánh Hoà

Trong Python, tên biến nào sau đây hợp lệ theo quy tắc đặt tên?', '[{"key":"A","text":"1a_dem"},{"key":"B","text":"-tich-a"},{"key":"C","text":"dem_1a"},{"key":"D","text":"tong_@"}]'::jsonb),
  ('58871295-f3b7-5a22-94e3-7ff8fc41cbd8'::uuid, '10-F', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Khánh Hoà

Sử dụng ngôn ngữ lập trình Python hoặc C++ để tìm hiểu đoạn chương trình sau:

**Python:**
```python
def ham(A,B,C):
    if A < B and C % 2 == 1:
        return A * B + C
    else:
        return A + B * C
print(ham(2,3,4))
```

**C++:**
```cpp
int ham(int A,int B,int C) {
    if (A < B && C % 2 == 1)
        return A * B + C;
    else
        return A + B * C; }
int main() {
    cout << ham(2,3,4) << endl;
    return 0; }
```

Phương án nào sau đây nêu đúng kết quả hiển thị lên màn hình sau khi thực hiện đoạn chương trình trên?', '[{"key":"A","text":"14"},{"key":"B","text":"16"},{"key":"C","text":"18"},{"key":"D","text":"12"}]'::jsonb),
  ('0d2c2ba2-6494-5eef-803e-92135cd7907c'::uuid, '12-G', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Khánh Hoà

Phát biểu nào sau đây nêu đúng trách nhiệm của kĩ sư quản trị mạng?', '[{"key":"A","text":"Xây dựng nội dung truyền thông nhằm quảng bá sản phẩm và thương hiệu."},{"key":"B","text":"Phụ trách vận hành và đảm bảo hệ thống mạng hoạt động ổn định, an toàn."},{"key":"C","text":"Thiết kế giao diện trang web để nâng cao trải nghiệm người dùng trực tuyến."},{"key":"D","text":"Lập trình ứng dụng di động nhằm phục vụ công việc và nhu cầu khách hàng."}]'::jsonb),
  ('8a55f8e0-505e-5e04-8127-5d04c20fa612'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Khánh Hoà

Câu lệnh nào dưới đây sẽ gán màu nền vàng cho các phần tử có class là "box"?', '[{"key":"A","text":".box { background: yellow; }"},{"key":"B","text":"#box { color: yellow; }"},{"key":"C","text":"div.box { border: yellow; }"},{"key":"D","text":"class.box { background: yellow; }"}]'::jsonb),
  ('99edab31-d16a-5c15-865d-aaf79aaaeed3'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Khánh Hoà

Đoạn mã nào sau đây tạo một hộp chọn một trong nhiều tùy chọn (radio button)?', '[{"key":"A","text":"<input type=\"checkbox\" name=\"gioitinh\">"},{"key":"B","text":"<input type=\"button\" value=\"gioitinh\">Nam"},{"key":"C","text":"<input type=\"text\" name=\"gioitinh\">"},{"key":"D","text":"<input type=\"radio\" name=\"gioitinh\" value=\"Nam\">Nam"}]'::jsonb)
) AS v(id, topic_code, question_type, cognitive_level, track, content_md, options)
JOIN public.topics t ON t.code = v.topic_code
ON CONFLICT (id) DO NOTHING;

INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
SELECT v.question_id, v.correct_answer, v.explanation_md
FROM (VALUES
  ('827eebeb-3375-53e0-9d04-c92187b169b8'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Tại hội thảo Dartmouth (Mỹ) năm 1956.'),
  ('f37ec229-6441-5a4e-b7bd-8a7c8041242c'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Một xã hội mạng tích cực.'),
  ('a76db582-8407-5428-8ecd-fd057a11cfb2'::uuid, '{"a":true,"b":false,"c":true,"d":true}'::jsonb, 'a) Đúng. b) Sai. c) Đúng. d) Đúng.'),
  ('8eb3cc08-b754-5b91-8803-25c88f7393db'::uuid, '{"a":true,"b":true,"c":false,"d":false}'::jsonb, 'a) Đúng. b) Đúng. c) Sai. d) Sai.'),
  ('89f6ddfa-db82-5d29-bd32-f4e8d7243d4b'::uuid, '{"a":true,"b":false,"c":true,"d":true}'::jsonb, 'a) Đúng. b) Sai. c) Đúng. d) Đúng.'),
  ('8fc5acac-4196-5a14-9433-19aada3832c4'::uuid, '{"a":false,"b":true,"c":true,"d":false}'::jsonb, 'a) Sai. b) Đúng. c) Đúng. d) Sai.'),
  ('f3667e6f-c290-5949-a56a-a03cb2a29144'::uuid, '{"a":true,"b":false,"c":false,"d":false}'::jsonb, 'a) Đúng. b) Sai. c) Sai. d) Sai.'),
  ('6575626a-2e9e-5a21-8d14-146d1a0a4cbe'::uuid, '{"a":true,"b":false,"c":false,"d":true}'::jsonb, 'a) Đúng. b) Sai. c) Sai. d) Đúng.'),
  ('f11d50ab-2220-5183-b795-5f22fbeaf9cd'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: h1 {color: red;}'),
  ('66a67dbb-f3fa-5b5f-9946-c414b8393b04'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: <tr>.'),
  ('12567573-fd94-561b-9a58-410408b7aad6'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Deep Blue.'),
  ('2565a09a-3395-55ba-a724-49fbcc1bbca9'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Tạo liên kết (hyperlink).'),
  ('5d0d2ed3-641b-5d7f-a7b8-00a83e0a5ffe'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: giao tiếp và ngoại ngữ.'),
  ('e014fc30-221f-5cfd-a92f-19d18372d08f'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Xử lý ngôn ngữ tự nhiên.'),
  ('93387859-539b-58f8-928c-46bffd56d1ca'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: 32 bit.'),
  ('aedda00a-dcb2-5c8a-a9a3-db9eeb7395bd'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Danh sách đa cấp.'),
  ('c13d50f6-0cd6-5b20-a4ce-02fcf4511c8d'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Nhà phát triển phần mềm (Developer).'),
  ('11356c1e-934c-58ad-95a6-97059f47b0dd'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: không đồng bộ.'),
  ('27dc3179-aa1c-5c6d-b306-aef0317e0725'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Thiết kế, bảo mật và duy trì hoạt động của hệ thống CSDL.'),
  ('84024a39-13cf-575c-b367-1072f1e47c09'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Lan truyền tin đồn thất thiệt về người khác.'),
  ('446edbb8-29cc-5361-873b-d1a3cbb9e0ac'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: margin: 20px;'),
  ('dfdc9c80-4134-5931-a632-0af479a2caf8'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Nhận dạng hình ảnh (computer vision).'),
  ('4584050f-e7f0-5b88-90b4-e8519e70e51e'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Bật tính năng "File and printer sharing" trên máy X.'),
  ('7b4eaa67-e17a-5a17-a0f0-b5b116b3b60d'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: div {border: 1px solid black; }'),
  ('0d8f6851-b368-588c-a31a-68b560f4166b'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: động viên bạn và báo cáo (report) nội dung xấu.'),
  ('ef192c2b-e762-5b56-86ce-b0a701bb3899'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: font-size.'),
  ('e6c4bdf3-9de7-53be-8183-feb18dfe51c3'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Modem.'),
  ('7dadb24c-c183-5c7a-9dcf-0bc9191154fe'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: <img src="logo.png">'),
  ('b9ef6f0b-bbe9-5d5a-b04f-ce04698dc10c'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: 60.'),
  ('e5480d9c-1557-51d8-869d-5c2c9ad510c9'::uuid, '{"a":true,"b":true,"c":true,"d":false}'::jsonb, 'a) Đúng. b) Đúng. c) Đúng. d) Sai.'),
  ('7247da1c-a76e-5a9e-b5a1-cb3133710786'::uuid, '{"a":true,"b":true,"c":true,"d":false}'::jsonb, 'a) Đúng. b) Đúng. c) Đúng. d) Sai.'),
  ('97bef5b7-3eeb-594a-9043-4c024dbedddd'::uuid, '{"a":true,"b":true,"c":false,"d":false}'::jsonb, 'a) Đúng. b) Đúng. c) Sai. d) Sai.'),
  ('ddc13e53-9f80-5e51-a5c7-862c8f966e92'::uuid, '{"a":true,"b":true,"c":true,"d":false}'::jsonb, 'a) Đúng. b) Đúng. c) Đúng. d) Sai.'),
  ('1d7bd941-8480-520d-931c-5bf05d1c08f9'::uuid, '{"a":true,"b":false,"c":true,"d":false}'::jsonb, 'a) Đúng. b) Sai. c) Đúng. d) Sai.'),
  ('0f73df8e-f796-5635-974a-b2c4f82fd2fb'::uuid, '{"a":true,"b":false,"c":true,"d":false}'::jsonb, 'a) Đúng. b) Sai. c) Đúng. d) Sai.'),
  ('b2827d54-dcad-560d-8043-a9e69448079c'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: AI hẹp chỉ thực hiện được một nhiệm vụ cụ thể, trong khi AI tổng quát có khả năng tự học và thích nghi như con người.'),
  ('6725bbb6-afc7-57c5-baa8-a40df3bae380'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: <html> ... </html>'),
  ('6b5bc7d9-6faa-570b-9ef7-e5039e180062'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: 55'),
  ('a73489cc-fae7-515c-a0fa-d50b12f30488'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: src'),
  ('c7fe4515-426e-5cb5-9e4b-a5b00a97c5af'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Hệ thống khuyến nghị YouTube.'),
  ('fd7e2b89-e996-546b-825a-f0cb837f225a'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Vì chúng cùng sử dụng bộ giao thức truyền thông TCP/IP.'),
  ('3e2db2d0-bb33-5f5d-a61a-5d304b8c4adc'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: <!DOCTYPE html>'),
  ('33eb74ff-b766-52d3-acf4-0f749664f0c9'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Hyper Text Markup Language.'),
  ('d0522448-b7f9-5c69-be11-a2f6f1d26b25'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Đưa ra những bình luận không liên quan hoặc gây rối cuộc trò chuyện.'),
  ('e2059fd4-7adb-5c91-8a46-48cbc294eddc'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Cài đặt thêm các phần mềm ứng dụng.'),
  ('fd0276cd-5a3c-5fc9-9892-1ed97e83c0b0'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: <img>'),
  ('1233c628-f0a3-5601-8544-ce859680aa87'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: <select> (kết hợp với <option>)'),
  ('2d8dd908-6f0e-5ff6-ab9e-c4d6246f7c8d'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Kỹ sư phát triển web.'),
  ('8d3d6b24-c578-5d69-bb8f-c48032e6d7d9'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Switch.'),
  ('ee55aaa1-a92a-5a40-9821-633f54dc8a6f'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Xóa email ngay lập tức vì đó có thể là hành vi lừa đảo.'),
  ('02eb9c20-cdd8-5aa2-96df-17a6e9610e16'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: <ul></ul>'),
  ('18f275dc-bffd-5b3d-bcbd-3c826430ea0b'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: <input type="password">'),
  ('9bca913e-74c5-52ad-bdd8-45c002a8657c'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Phân tích và phát hiện lỗ hổng bảo mật.'),
  ('db7fd5c2-a0c9-5b2c-b11a-f74f03103faf'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Chuyển đổi tín hiệu số thành tín hiệu tương tự và ngược lại.'),
  ('91d05760-e911-5002-8fbe-a7a62d2a356a'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Kiểm tra tính xác thực của thông tin, sau đó báo cáo cho nền tảng hoặc cơ quan chức năng.'),
  ('f2e0e782-9241-58e6-9ab2-889f3936939a'::uuid, '{"a":true,"b":true,"c":false,"d":true}'::jsonb, 'a) Đúng. b) Đúng. c) Sai. d) Đúng.'),
  ('d8a62718-5944-56b0-8711-29cd692f8a92'::uuid, '{"a":true,"b":false,"c":true,"d":true}'::jsonb, 'a) Đúng. b) Sai. c) Đúng. d) Đúng.'),
  ('979e85ed-e6d7-511c-9174-bb9e11b76c6c'::uuid, '{"a":false,"b":true,"c":true,"d":false}'::jsonb, 'a) Sai. b) Đúng. c) Đúng. d) Sai.'),
  ('24bf3a2b-5667-5ab4-b502-9d658438306d'::uuid, '{"a":true,"b":true,"c":true,"d":false}'::jsonb, 'a) Đúng. b) Đúng. c) Đúng. d) Sai.'),
  ('ec2a1919-d5c3-54de-8abf-0988c821f997'::uuid, '{"a":true,"b":true,"c":true,"d":true}'::jsonb, 'a) Đúng. b) Đúng. c) Đúng. d) Đúng.'),
  ('4e6240a3-09f0-5654-88a3-871bbfe4ff5f'::uuid, '{"a":false,"b":true,"c":true,"d":false}'::jsonb, 'a) Sai. b) Đúng. c) Đúng. d) Sai.'),
  ('d7405d8c-211b-537d-94c5-16eb762887ca'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: body { color: blue; }'),
  ('bd98a4df-10ec-5f63-a9ee-35fef910c091'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Machine Code.'),
  ('8920bf81-fe6a-5b37-b6c1-d8c720c0325f'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Xây dựng bài giảng thủ công theo mục tiêu và nội dung của môn học.'),
  ('8742f671-d4ed-59d2-9520-6830537d2fd0'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: 15'),
  ('96916398-7858-5cd6-8d8a-8abdd85b10ff'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Các thẻ <p> nằm trong phần tử có class "card" sẽ có màu xanh.'),
  ('4fd1614a-28df-5dae-b9ea-ac65aa285c57'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Giám sát, vận hành hệ thống và xử lí sự cố để đảm bảo hệ thống luôn hoạt động ổn định.'),
  ('6d98984d-ffcd-5f3a-8e07-48b59d8cf6fc'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Thiết kế hình ảnh, biên tập video và hoàn thiện sản phẩm cho các kênh truyền thông trực tuyến.'),
  ('9120f723-3d1f-5df5-901a-ae0338297ef5'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: <div>'),
  ('5d8ec799-2264-5066-bd24-85b061af61e2'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Tìm hiểu kĩ chính sách bảo mật và chỉ cung cấp thông tin cần thiết khi thấy nền tảng đủ tin cậy.'),
  ('30fdf16e-4359-59be-a20e-d11dfa43042d'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: <tr>'),
  ('a7062d05-af33-5756-9065-df8941a8dec1'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: AI phát hiện lỗi chính tả, lỗi ngữ pháp và đề xuất cách diễn đạt phù hợp ngữ cảnh chuyên môn.'),
  ('ba49e3d0-54f3-5094-9ba1-a8075c718a87'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: <form>'),
  ('c3ad9f9e-855b-583b-be46-53aa43d87c83'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Thẻ <div> dùng để nhóm và bố cục nội dung, còn thẻ <a> dùng để tạo liên kết đến trang khác.'),
  ('91baa6fc-b9d8-5260-b1b3-be2bb9647179'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Hiển thị các nút điều khiển phát âm thanh cho người dùng.'),
  ('a8f4c5e6-1d04-53dd-8567-addbae5755a7'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: dem_1a'),
  ('58871295-f3b7-5a22-94e3-7ff8fc41cbd8'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: 14'),
  ('0d2c2ba2-6494-5eef-803e-92135cd7907c'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Phụ trách vận hành và đảm bảo hệ thống mạng hoạt động ổn định, an toàn.'),
  ('8a55f8e0-505e-5e04-8127-5d04c20fa612'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: .box { background: yellow; }'),
  ('99edab31-d16a-5c15-865d-aaf79aaaeed3'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: <input type="radio" name="gioitinh" value="Nam">Nam')
) AS v(question_id, correct_answer, explanation_md)
JOIN public.questions q ON q.id = v.question_id
ON CONFLICT (question_id) DO NOTHING;

-- Batch 7 (80 câu)
INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
SELECT v.id, t.id, NULL, v.question_type, v.cognitive_level, v.track, v.content_md, v.options, false, true, false
FROM (VALUES
  ('f0657bc5-954c-591e-926d-cd1938403eeb'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Khánh Hoà

Cho đoạn mã HTML:

```html
<form action="xuly.php" method="post">
  <input type="text" name="hoten">
</form>
```

Phương án nào sau đây là công việc mà đoạn mã trên thực hiện được?', '[{"key":"A","text":"Tạo một ô nhập số và gửi thông tin đến file xuly.php bằng GET."},{"key":"B","text":"Tạo một ô nhập văn bản gửi dữ liệu đến file xuly.php bằng POST."},{"key":"C","text":"Tạo một biểu mẫu nhập liệu nhưng không có chức năng gửi dữ liệu."},{"key":"D","text":"Tạo một form nhập tên người dùng và gửi bằng phương thức GET."}]'::jsonb),
  ('4b1358fd-192a-5677-9155-64c422a48e4a'::uuid, '12-G', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Khánh Hoà

Nội dung nào sau đây không phải là trọng tâm đào tạo chính của ngành “Quản trị và bảo trì hệ thống”?', '[{"key":"A","text":"Thiết kế chức năng và lập trình giao diện cho ứng dụng chạy trên nền tảng web hoặc di động."},{"key":"B","text":"Triển khai và sử dụng phần mềm chuyên dụng để giám sát, đánh giá hiệu suất mạng máy tính."},{"key":"C","text":"Phân tích nguyên lí hoạt động và chức năng chính của các giao thức truyền thông trong mạng."},{"key":"D","text":"Trình bày cơ chế xử lí và quản lí tài nguyên của các thành phần trong hệ điều hành thông dụng."}]'::jsonb),
  ('275afe98-95b0-57e8-855d-a44a6c28c460'::uuid, '12-F', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Khánh Hoà

Bạn muốn tất cả các thẻ <h2> trong một phần tử có id="main" có chữ màu xanh dương. Cách viết nào sau đây là đúng?', '[{"key":"A","text":"main h2 { color: blue; }"},{"key":"B","text":"#main h2 { color: blue; }"},{"key":"C","text":".main h2 { color: blue; }"},{"key":"D","text":"h2#main { color: blue; }"}]'::jsonb),
  ('f5f093ff-54fc-5476-93bd-1e2ca23eb7aa'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Khánh Hoà

Khi sử dụng thẻ <a href="mailto:example@gmail.com">Liên hệ</a>, sẽ ra kết quả nào sau đây?', '[{"key":"A","text":"Trình duyệt sẽ truy cập một trang web."},{"key":"B","text":"Trình duyệt sẽ hiển thị form nhập thông tin."},{"key":"C","text":"Trình duyệt sẽ gửi thư trực tiếp ngay lập tức."},{"key":"D","text":"Trình duyệt sẽ mở trình gửi email có sẵn."}]'::jsonb),
  ('23bdb9de-6727-5a1b-b35e-44f7e9c50e7f'::uuid, '12-F', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Khánh Hoà

Bạn A được giáo viên phân công tạo một trang web đơn giản với mục đích thực hành cách tạo tiêu đề, đoạn văn bản và liên kết ngoài. Để thực hiện yêu cầu của giáo viên, bạn A đã viết đoạn code HTML như sau:

<!DOCTYPE html>

```html
<html>
<head>
  <meta charset="utf-8">
  <title>Liên kết đến website</title>
</head>
<body>
  <h1>Trang web yêu thích của tôi</h1>
  <p>Click vào liên kết dưới đây để truy cập vào trang web:</p>
  <a href="https://www.example.com" target="_blank">Truy cập Example</a>
</body>
</html>
```

Từ đoạn code HTML trên, một số bạn học sinh trong lớp đã đưa ra các quan điểm như sau:', '[{"key":"a","text":"Thuộc tính href trong thẻ <a> dùng để định dạng màu chữ cho liên kết."},{"key":"b","text":"Nội dung trong thẻ <p> không hiển thị nếu không có thẻ <br> đi kèm."},{"key":"c","text":"Thuộc tính target=\"_blank\" trong thẻ <a> dùng để mở trang web liên kết trong một tab hoặc cửa sổ mới, giúp người dùng không mất nội dung đang xem."},{"key":"d","text":"Thẻ <meta charset=\"utf-8\"> giúp trang web hỗ trợ hiển thị ký tự Unicode, đảm bảo tính tương thích với các ngôn ngữ đặc biệt."}]'::jsonb),
  ('116ae4c1-9453-56f7-a412-0c88d7cebbcc'::uuid, '12-B', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Khánh Hoà

Máy tính tại tất cả các phòng học của một trường trung học đều kết nối với nhau thông qua cáp mạng để phục vụ việc truy cập tài liệu và giảng dạy. Để phủ sóng Internet không dây toàn trường, các thiết bị Access Point được lắp đặt tại nhiều vị trí và mỗi thiết bị Access Point được gán một địa chỉ IP riêng. Nhà trường còn xây dựng một hệ thống quản lí học tập trực tuyến (LMS) hoạt động trên nền tảng web giúp giáo viên đăng tải bài giảng, học sinh nộp bài và tra cứu điểm. Bên cạnh đó, nhà trường cũng sử dụng hệ thống camera IP kết nối vào mạng LAN để giám sát an ninh khuôn viên trường theo thời gian thực. Từ tình huống trên, một số bạn học sinh đã đưa ra các nhận định như sau:', '[{"key":"a","text":"Hệ thống LMS của trường hoạt động trên nền tảng web, cho phép giáo viên và học sinh truy cập dễ dàng thông qua trình duyệt mà không cần cài đặt phần mềm bổ sung."},{"key":"b","text":"Địa chỉ IP được gán cho mỗi thiết bị Access Point giúp thiết bị Access Point đó có thể định danh và giao tiếp trong hệ thống mạng."},{"key":"c","text":"Khi nhiều thiết bị Access Point hoạt động cùng lúc trong cùng khu vực, nhà trường nên cấu hình tất cả thiết bị Access Point đó cùng một kênh sóng Wi-Fi để dễ dàng quản lí."},{"key":"d","text":"Các camera IP của trường kết nối vào mạng LAN nên chỉ có thể giám sát hình ảnh trong nội bộ trường mà không thể truyền dữ liệu ra Internet."}]'::jsonb),
  ('3bc1db88-d2f7-54ce-8897-4108fca1b14d'::uuid, '12-B', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Khánh Hoà

Trong giờ học Tin học, giáo viên phát hiện 10 máy tính trong phòng máy thực hành VT1 kết nối mạng rất chậm, trong khi phòng máy thực hành VT2 (cùng tầng) vẫn hoạt động bình thường. Nhân viên kỹ thuật nghi ngờ do thiết bị kết nối hoặc thiết kế mạng LAN có vấn đề. Một số bạn học sinh trong lớp đã có những nhận xét sau đây:', '[{"key":"a","text":"Nếu tất cả các máy tính trong phòng thực hành VT1 đều kết nối vào một Switch 5 cổng, việc truyền dữ liệu có thể bị nghẽn khi nhiều máy cùng hoạt động."},{"key":"b","text":"Access Point hỗ trợ chuyển tiếp tín hiệu Wi-Fi, nhưng tín hiệu có thể bị suy yếu do tường hoặc thiết bị điện tử gần đó."},{"key":"c","text":"Khi thiết kế mạng LAN, modem nên được đặt ở giữa các tầng để đảm bảo chia đều băng thông cho mọi phòng."},{"key":"d","text":"Trong thiết kế mạng hiện đại, càng nhiều thiết bị kết nối vào một Access Point thì tốc độ truy cập của từng thiết bị càng được tối ưu nhờ cơ chế chia sẻ tải."}]'::jsonb),
  ('f49c6c1b-49bd-5546-a853-74e3640fa568'::uuid, '11-F-CS', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'cs'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Khánh Hoà

Nhóm start-up của bạn đang phát triển một nền tảng học online. Để nâng hiệu năng, nhóm cần tối ưu thuật toán xử lý dữ liệu học sinh. Em được phân công phân tích độ phức tạp và chọn thuật toán phù hợp nhất. Một vài bạn khác đã có các phát biểu sau:', '[{"key":"a","text":"Phép toán tích cực là loại phép tính được dùng làm cơ sở để xác định độ phức tạp của thuật toán."},{"key":"b","text":"Ký hiệu 𝑂(𝑛) mô tả chính xác thời gian chạy thực tế của một chương trình trên mọi máy tính."},{"key":"c","text":"Trong tìm kiếm nhị phân, mỗi lần kiểm tra sẽ loại bỏ một nửa dữ liệu, nên độ phức tạp là 𝑂(log𝑛)."},{"key":"d","text":"Một thuật toán có độ phức tạp 𝑂(𝑛²) chắc chắn hiệu quả hơn 𝑂(𝑛log𝑛) khi xử lý dữ liệu ít."}]'::jsonb),
  ('3b7045b4-5bf1-5cd9-b4b0-7fe219b9dcf6'::uuid, '12-F-ICT', 'true_false_group'::public.question_type, 'van_dung'::public.cognitive_level, 'ict'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Khánh Hoà

Bạn Linh đang tạo một trang web để giới thiệu Câu lạc bộ Tin học của trường mình bằng một phần mềm thiết kế trang web trực tuyến. Trang web bao gồm:

- Một menu điều hướng đến các trang: “Giới thiệu”, “Thành viên”, “Hoạt động”.

- Một trang chính có tiêu đề, ảnh đại diện CLB, nội dung bài viết, và một biểu mẫu đăng ký tham gia. Có một số bạn trong lớp của Linh đưa ra một số phát biểu sau:', '[{"key":"a","text":"Trang web tạo bằng phần mềm thiết kế web trực tuyến luôn luôn yêu cầu người xem phải đăng nhập tài khoản Google mới có thể truy cập."},{"key":"b","text":"Trong phần mềm thiết kế web trực tuyến, có thể dễ dàng chèn hình ảnh, văn bản, video và biểu mẫu vào phần nội dung trang."},{"key":"c","text":"Khi tạo một website bằng phần mềm thiết kế web trực tuyến, việc chia nội dung thành các trang khác nhau như “Giới thiệu”, “Thành viên” giúp người xem dễ tiếp cận thông tin và tăng tính chuyên nghiệp."},{"key":"d","text":"Để liên kết từ mục “Đăng ký” trên menu đến một biểu mẫu trực tuyến, chỉ cần chèn địa chỉ URL bất kỳ vào menu là mọi người đều có thể truy cập và gửi biểu mẫu."}]'::jsonb),
  ('8e033746-3768-5854-9a3d-8b757246a81d'::uuid, '11-F', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Khánh Hoà

Trong hệ thống quản lý học sinh của trường, giáo viên tạo ra một cơ sở dữ liệu để lưu trữ điểm thi của các học sinh qua các môn học. Hệ thống này có 3 bảng chính: HOCSINH, MONHOC, và BANGDIEM. Mỗi bảng lưu trữ các thông tin như học sinh, môn học và điểm thi của các học sinh qua từng môn học. Mục tiêu là dễ dàng tra cứu và tổng hợp điểm của học sinh. Bảng HOCSINH Bảng MONHOC MaHS (khóa chính) HoTen Lop NamSinh MaMH (khóa chính) TenMon HeSo HS01 Nguyễn Văn A 11A1 2008 MH01 Toán HS02 Trần Thị B 11A1 2008 MH02 Văn HS03 Lê Minh C 11A2 2007 M03 Lý Bảng BANGDIEM (khóa ngoại: MaHS, MaMH) MaBD (khóa chính) MaHS MaMH DiemTX DiemThi DiemTB BD01 HS01 MH01 9.0 8.0 8.5 BD02 HS02 MH02 7.5 7.0 7.2 BD03 HS02 MH01 9.5 9.0 9.2 Biết rằng mối quan hệ giữa các bảng được miêu tả như sau:

HOCSINH.MaHS → được tham chiếu ở MUONSACH.MaHS và BANGDIEM.MaHS SACH.MaSach → được tham chiếu ở MUONSACH.MaSach MONHOC.MaMH → được tham chiếu ở BANGDIEM.MaMH Một số học sinh đã đưa ra một số ý kiến sau đây:', '[{"key":"a","text":"Trong bảng BANGDIEM, cột MaHS là khóa chính duy nhất, vì mỗi học sinh chỉ có một điểm cho tất cả các môn học."},{"key":"b","text":"Bạn không cần phải tính toán điểm trung bình (DiemTB) trong cơ sở dữ liệu, mà có thể nhập thủ công để tiết kiệm thời gian."},{"key":"c","text":"Để thống kê tất cả học sinh lớp 11A1 có điểm trung bình trên 8 môn \"Toán\", ta có thể sử dụng câu truy vấn SQL sau:\n\n```sql\nSELECT HOCSINH.HoTen, BANGDIEM.DiemTB\nFROM HOCSINH\nJOIN BANGDIEM ON HOCSINH.MaHS = BANGDIEM.MaHS\nJOIN MONHOC ON BANGDIEM.MaMH = MONHOC.MaMH\nWHERE HOCSINH.Lop = \"11A1\" AND MONHOC.TenMon = \"Toán\" AND BANGDIEM.DiemTB > 8;\n```"},{"key":"d","text":"Việc phân chia dữ liệu thành các bảng riêng biệt giúp quản lý điểm thi một cách hiệu quả hơn, tránh nhập trùng thông tin như tên học sinh hoặc tên môn học."}]'::jsonb),
  ('18f7a322-d385-5507-aaae-8dfbd13d64d2'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Đề TN THPT 2026 (Đợt 1) – Sở GD&ĐT Bình Phước

Phần mềm máy tính nào của Google đã đánh bại nhà vô địch cờ vây Lee Sedol vào năm 2016?', '[{"key":"A","text":"AlphaZero."},{"key":"B","text":"Stockfish."},{"key":"C","text":"AlphaGo."},{"key":"D","text":"Jamboard."}]'::jsonb),
  ('6533de4c-59e0-52e4-8f0e-df792ba66f21'::uuid, '10-F', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Đề TN THPT 2026 (Đợt 1) – Sở GD&ĐT Bình Phước

Chọn một trong hai ngôn ngữ Python hoặc C++ để xem xét đoạn chương trình sau

**Python:**
```python
d = 0
for i in range(1,12):
    if i % 2 == 0:
        d += 1
print(d)
```

**C++:**
```cpp
int d = 0;
for (int i = 1; i < 12; i++) {
    if (i % 2 == 0) {
        d += 1; } }
printf("%d\n", d);
```

Kết quả in ra màn hình sau khi chạy chương trình trên là?', '[{"key":"A","text":"4."},{"key":"B","text":"5."},{"key":"C","text":"7."},{"key":"D","text":"6"}]'::jsonb),
  ('ccdbe5c0-8113-5872-bb94-7c39b7570c92'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Đề TN THPT 2026 (Đợt 1) – Sở GD&ĐT Bình Phước

Thiết bị nào sau đây chuyển đổi dữ liệu số thành tín hiệu tương tự để truyền qua mạng?', '[{"key":"A","text":"Switch"},{"key":"B","text":"Access Point"},{"key":"C","text":"Hub"},{"key":"D","text":"Modem"}]'::jsonb),
  ('4d93e81a-70da-5e18-9103-b773f77504dd'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Đề TN THPT 2026 (Đợt 1) – Sở GD&ĐT Bình Phước

Gia đình em có 2 máy tính và một máy in. Bố em có tìm trên Internet và đọc được các thông tin hướng dẫn như sau:

“Cài đặt Driver máy in trên máy tính A → Cài đặt chế độ chia sẻ máy in trên máy tính → Cài đặt Driver máy in trên máy tính B → Thêm máy in đã chia sẻ trên máy tính B”. Em hãy làm theo và giải thích cho bố em quy trình trên thực hiện công việc chia sẻ', '[{"key":"A","text":"Máy in được kết nối với máy tính A để máy tính B có thể dùng chung."},{"key":"B","text":"Máy in được kết nối với máy tính B để máy tính A có thể dùng chung."},{"key":"C","text":"Thư mục ở máy tính B để máy tính A có thể dùng chung."},{"key":"D","text":"Thư mục ở máy tính A để máy tính B có thể dùng chung."}]'::jsonb),
  ('ef4e1217-a95e-58b7-9463-bd2b9ee255e1'::uuid, '12-D', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Đề TN THPT 2026 (Đợt 1) – Sở GD&ĐT Bình Phước

Trong quá trình mua sắm trực tuyến, bạn Minh nhận được một sản phẩm không đúng mẫu mã và chất lượng như quảng cáo. Phương án nào sau đây là hành động phù hợp để giải quyết vấn đề trên một cách nhân văn?', '[{"key":"A","text":"Tìm cách tự chỉnh sửa sản phẩm để sử dụng được."},{"key":"B","text":"Đăng bài phản ánh trên mạng xã hội để cảnh báo người tiêu dùng khác."},{"key":"C","text":"Đưa vấn đề ra ban quản trị của sàn thương mại điện tử để đòi quyền lợi."},{"key":"D","text":"Liên hệ trực tiếp với bộ phận chăm sóc khách hàng để yêu cầu hoàn lại hoặc đổi sản phẩm."}]'::jsonb),
  ('5e8ba2a5-9474-5998-92e5-f4e3bf98ee95'::uuid, '12-D', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Đề TN THPT 2026 (Đợt 1) – Sở GD&ĐT Bình Phước

Lan bắt gặp bài đăng trên mạng xã hội của một bạn trong lớp có nội dung sai lệch và mang tính chế giễu người khác. Với vai trò là người sử dụng mạng có trách nhiệm Lan nên làm gì sau đây?', '[{"key":"A","text":"Bỏ qua bài viết vì không liên quan đến mình."},{"key":"B","text":"Chụp màn hình và chia sẻ lại để cảnh báo người khác."},{"key":"C","text":"Gửi tin nhắn riêng góp ý nhẹ nhàng và khuyến khích bạn gỡ bài."},{"key":"D","text":"Bình luận công khai để chỉ trích bạn đó trước mọi người."}]'::jsonb),
  ('7d301bcb-51cc-532f-8b57-ef1c5182e33a'::uuid, '12-G', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Đề TN THPT 2026 (Đợt 1) – Sở GD&ĐT Bình Phước

Doanh nghiệp A cần trang bị máy tính và thiết bị tin học phục vụ công việc. Họ nên liên hệ người thuộc nhóm nghề nào sau đây để được tư vấn về phần cứng và thiết bị ngoại vi phù hợp?', '[{"key":"A","text":"Dịch vụ kĩ thuật Công nghệ thông tin."},{"key":"B","text":"Lập trình ứng dụng."},{"key":"C","text":"Quản trị cơ sở dữ liệu."},{"key":"D","text":"Thiết kế đồ họa."}]'::jsonb),
  ('b79612f7-63e7-5bc2-88ad-75dbcc637a68'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Đề TN THPT 2026 (Đợt 1) – Sở GD&ĐT Bình Phước

Thẻ HTML nào sau đây được sử dụng để tạo một danh sách không xác định thứ tự?', '[{"key":"A","text":"<li>"},{"key":"B","text":"<il>"},{"key":"C","text":"<ol>"},{"key":"D","text":"<ul>"}]'::jsonb),
  ('b72ed898-954b-5b79-a4ca-498ae932d8cd'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Đề TN THPT 2026 (Đợt 1) – Sở GD&ĐT Bình Phước

Nếu muốn tất cả các đoạn văn hiển thị trên trang web được thụt lề 10px và có chữ in nghiêng thì cần viết lệnh CSS như thế nào?', '[{"key":"A","text":"p {text-indent: 10px; font-style:italic;}"},{"key":"B","text":"p {text-left: 10px; font-weight:italic;}"},{"key":"C","text":"p.* {text-left: 10px; font-weight::\"italic\";}"},{"key":"D","text":"p {text-indent: 10px; font-style:\"italic\";}"}]'::jsonb),
  ('0d62171d-4e3a-53ec-a76a-9288dba79f65'::uuid, '12-F-CS', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'cs'::public.topic_track, '> 🏛️ **Nguồn:** Đề TN THPT 2026 (Đợt 1) – Sở GD&ĐT Bình Phước

Facebook là mạng xã hội miễn phí đối với người dùng nhưng thu phí với những đơn vị và cá nhân muốn phân phối nội dung quảng cáo đến người dùng tiềm năng. Thông thường, ở giai đoạn đầu của một chiến dịch quảng cáo, doanh số bán hàng thông qua quảng cáo thấp; sau vài ngày, doanh số tăng dần lên do Facebook có thể tự học để phân phối các mẫu quảng cáo đến đúng đối tượng quan tâm sản phẩm trong mẫu quảng cáo. Với vấn đề nêu trên, một số bạn học sinh đưa ra các ý kiến sau:', '[{"key":"a","text":"Thuật toán học để tối ưu doanh thu cho nhà quảng cáo là học không giám sát."},{"key":"b","text":"Hiệu quả của chiến dịch quảng cáo liên tục được cải thiện do tập dữ liệu huấn luyện cho thuật toán học của Facebook luôn được bổ sung trong quá trình chạy chiến dịch."},{"key":"c","text":"Thuật toán học của Facebook luôn thay đổi trong quá trình chạy một chiến dịch quảng cáo."},{"key":"d","text":"Nhờ có ứng dụng học máy mà mọi chiến dịch quảng cáo trên Facebook đều đem đến hiệu quả cao."}]'::jsonb),
  ('d9032538-0ba1-5195-8ab2-620024093f39'::uuid, '11-F-CS', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'cs'::public.topic_track, '> 🏛️ **Nguồn:** Đề TN THPT 2026 (Đợt 1) – Sở GD&ĐT Bình Phước

Minh viết chương trình sắp xếp danh sách các số nguyên do người dùng nhập vào. Chương trình của Minh được chia thành các hàm riêng biệt:

– Hàm nhập dữ liệu từ người dùng. – Hàm sắp xếp danh sách. – Hàm in kết quả ra màn hình. Sau đây là đoạn lệnh mô tả một trong các hàm trong chương trình của Bình:

Chọn một trong hai ngôn ngữ Python hoặc C++ để tìm hiểu:

**Python:**
```python
def bubble_sort(arr, n):
 for i in range(n):
  for j in range(n-i-1):
   if arr[j] > arr[j+1]:
    arr[j], arr[j+1] = arr[j+1], arr[j]
```

**C++:**
```cpp
void bubble_sort(int arr[], int n) {
 for (int i = 0; i < n-1; i++) {
  for (int j = 0; j < n-i-1; j++) {
   if (arr[j] > arr[j+1]) {
    swap(arr[j], arr[j+1]);   }  } }  }
```

Một số bạn học sinh nhận xét về tình huống trên như sau:', '[{"key":"a","text":"Hàm bubble_sort thực hiện thao tác sắp xếp danh sách số nguyên theo thuật toán sắp xếp trộn."},{"key":"b","text":"Việc chia chương trình thành nhiều hàm riêng biệt là thể hiện của lập trình theo mô đun."},{"key":"c","text":"Hàm bubble_sort sử dụng kỹ thuật duyệt tuần tự để so sánh các phần tử trong danh sách."},{"key":"d","text":"Độ phức tạp thuật toán của hàm sắp xếp trong trường hợp xấu nhất là O(n²)."}]'::jsonb),
  ('121cbfd5-60f6-5621-9541-ff28279581f0'::uuid, '12-F-ICT', 'true_false_group'::public.question_type, 'van_dung'::public.cognitive_level, 'ict'::public.topic_track, '> 🏛️ **Nguồn:** Đề TN THPT 2026 (Đợt 1) – Sở GD&ĐT Bình Phước

Anh trai em là chủ một cửa hàng chuyên kinh doanh các sản phẩm thủ công mỹ nghệ. Gần đây, công việc kinh doanh phát triển tốt và anh quyết định mở rộng kênh bán hàng thông qua một trang web riêng để giới thiệu sản phẩm, chia sẻ câu chuyện thương hiệu và bán hàng trực tuyến. Biết em học công nghệ thông tin, anh tin tưởng giao cho em vai trò hỗ trợ lên ý tưởng và phối hợp triển khai website cùng một nhóm thiết kế thuê ngoài. Trong quá trình chuẩn bị, em đã đưa ra một số nhận định như sau:', '[{"key":"a","text":"Trang web nên có thông tin rõ ràng về sản phẩm để khách hàng dễ dàng tham khảo và đưa ra quyết định mua hàng."},{"key":"b","text":"Chỉ cần thiết kế một trang web đẹp là đủ, không cần chú trọng đến trải nghiệm người dùng."},{"key":"c","text":"Khi hiểu rõ đối tượng khách hàng mục tiêu, bạn sẽ dễ dàng lựa chọn nội dung, hình ảnh và cách trình bày phù hợp với nhu cầu và hành vi của họ."},{"key":"d","text":"Chúng ta có thể bỏ qua việc tối ưu trang web trên điện thoại nếu công ty chủ yếu bán hàng tại cửa hàng."}]'::jsonb),
  ('da543c10-af7e-56a7-912c-81830f4d7cc5'::uuid, '12-D', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Sóc Trăng (mã 8011)

Một học sinh muốn chia sẻ một bài viết trên mạng xã hội về một vụ lừa đảo trực tuyến nhằm cảnh báo bạn bè. Hành động nào sau đây là phù hợp nhất để đảm bảo tính chính xác và tránh lan truyền thông tin sai lệch?', '[{"key":"A","text":"Tìm hiểu nguồn gốc thông tin, xác minh độ tin cậy trước khi chia sẻ."},{"key":"B","text":"Chia sẻ ngay lập tức trên trang cá nhân với bình luận phê phán."},{"key":"C","text":"Sao chép bài viết và đăng lại trên trang cá nhân mà không kiểm chứng."},{"key":"D","text":"Chỉnh sửa nội dung bài viết để làm cho nó hấp dẫn hơn trước khi đăng."}]'::jsonb),
  ('63818ca4-22dc-5c62-af40-67d3b97deeb0'::uuid, '12-F', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Sóc Trăng (mã 8011)

Phương án nào cho bên dưới mô tả đúng định dạng của văn bản được hiển thị khi thực hiện đoạn mã HTML sau?

```html
<head> <style>
    h1 {color: red; font-size: 26px;}
    h1 {color: blue; font-size: 20px;}
</style> </head>
<body> <h1>Xin chào các bạn</h1> </body>
```', '[{"key":"A","text":"Chữ màu đỏ, kích thước 26px."},{"key":"B","text":"Chữ màu xanh, kích thước 20px."},{"key":"C","text":"Chữ màu xanh, kích thước 26px."},{"key":"D","text":"Chữ màu đỏ, kích thước 20px."}]'::jsonb),
  ('9e76df83-2762-5bbe-b09d-5d0384f1c63c'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Sóc Trăng (mã 8011)

Phần tử HTML nào sau đây giúp tạo các đoạn văn bản?', '[{"key":"A","text":"<a>"},{"key":"B","text":"<h1>"},{"key":"C","text":"<br>"},{"key":"D","text":"<p>"}]'::jsonb),
  ('c05b17d1-db8e-5357-af41-cc9a42324cbd'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Sóc Trăng (mã 8011)

Phương án nào sau đây mô tả đúng cách AI được sử dụng để tạo hình ảnh theo phong cách Ghibli từ mô tả văn bản?', '[{"key":"A","text":"Người dùng vẽ tay ảnh Ghibli dựa trên gợi ý từ AI."},{"key":"B","text":"AI dùng bộ lọc để chuyển ảnh thành tranh Ghibli."},{"key":"C","text":"AI kết hợp xử lý ngôn ngữ và thị giác máy để tạo hình ảnh từ mô tả."},{"key":"D","text":"Phần mềm xử lý ảnh chỉnh sửa tranh theo mẫu có sẵn."}]'::jsonb),
  ('33c7ee31-2465-504a-a0cb-30a16c5d0aeb'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Sóc Trăng (mã 8011)

Để xem kết quả của tệp HTML, bạn cần làm gì sau khi lưu tệp?', '[{"key":"A","text":"Có thể mở tệp bằng trình duyệt web."},{"key":"B","text":"Mở tệp bằng trình soạn thảo văn bản."},{"key":"C","text":"Gửi tệp qua email và mở trực tiếp trên mail."},{"key":"D","text":"Phải chạy tệp trên máy chủ."}]'::jsonb),
  ('83e600e7-c607-5a16-8c8a-e3190cb4d320'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Sóc Trăng (mã 8011)

Phương án nào sau đây thể hiện rõ ứng dụng của AI trong lĩnh vực giáo dục?', '[{"key":"A","text":"Sao lưu bài giảng lên dịch vụ lưu trữ trực tuyến."},{"key":"B","text":"Chấm điểm trắc nghiệm bằng máy quét."},{"key":"C","text":"Gợi ý bài học phù hợp với từng học sinh."},{"key":"D","text":"In bài kiểm tra bằng máy in tốc độ cao."}]'::jsonb),
  ('766919c3-3c9a-5646-a6d0-37df0fbb9bd5'::uuid, '10-F', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Sóc Trăng (mã 8011)

Cho đoạn chương trình sau được viết bằng hai ngôn ngữ lập trình:

**Python:**
```python
i = 1
T = 0
while i < 20:
    if i % 2 == 1: T = T + i
    i = i + 1
print(T)
```

**C++:**
```cpp
int i = 1, T = 0;
while (i < 20) {
    if (i % 2 == 1) T = T + i;
    i = i + 1;
}
cout << T;
```

Phương án nào sau đây thể hiện giá trị của biến T sau khi thực hiện đoạn chương trình trên?', '[{"key":"A","text":"90"},{"key":"B","text":"81"},{"key":"C","text":"100"},{"key":"D","text":"120"}]'::jsonb),
  ('f647d792-1300-53d9-b393-795bf508a9f5'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Sóc Trăng (mã 8011)

Một trường học muốn triển khai mạng Wi-Fi cho nhiều phòng học để học sinh có thể truy cập Internet không dây. Thiết bị nào sau đây cần được sử dụng để phủ sóng mạng không dây?', '[{"key":"A","text":"Modem."},{"key":"B","text":"Switch."},{"key":"C","text":"Access Point."},{"key":"D","text":"Hub."}]'::jsonb),
  ('7ef1176d-82d5-5434-9103-06195dbf3db4'::uuid, '12-A', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Sóc Trăng (mã 8011)

Phương án nào sau đây thể hiện điểm khác biệt giữa AI và chương trình máy tính thông thường?', '[{"key":"A","text":"AI không bao giờ bị lỗi trong quá trình xử lý."},{"key":"B","text":"AI luôn cần kết nối Internet mới hoạt động."},{"key":"C","text":"AI có thể tự học từ dữ liệu và đưa ra quyết định."},{"key":"D","text":"AI không cần bất kỳ dữ liệu đầu vào nào để làm việc."}]'::jsonb),
  ('4daf6559-5ddd-582a-8085-18c42e420791'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Sóc Trăng (mã 8011)

Phương án nào sau đây thể hiện cách khai báo CSS nội tuyến trong một trang HTML?', '[{"key":"A","text":"Tạo một file .CSS riêng và liên kết với HTML bằng thẻ <link>."},{"key":"B","text":"Sử dụng thuộc tính style ngay trong thẻ HTML."},{"key":"C","text":"Viết mã CSS trong phần <footer> của tài liệu HTML."},{"key":"D","text":"Viết mã CSS trong thẻ <style> bên trong phần <head>."}]'::jsonb),
  ('4f243e3e-297a-5cda-8cfd-2c5e7e41e6a1'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Sóc Trăng (mã 8011)

Thiết bị nào sau đây có chức năng định tuyến dữ liệu giữa các mạng, xác định đường đi tối ưu để truyền dữ liệu từ thiết bị gửi đến thiết bị nhận?', '[{"key":"A","text":"Modem."},{"key":"B","text":"Switch."},{"key":"C","text":"Router."},{"key":"D","text":"Hub."}]'::jsonb),
  ('340f71fd-617a-5262-986e-9fc50ca7705b'::uuid, '12-G', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Sóc Trăng (mã 8011)

Người làm nghề quản trị hệ thống thông tin cần trang bị kỹ năng nào sau đây để đảm bảo hệ thống hoạt động ổn định và an toàn?', '[{"key":"A","text":"Chỉnh sửa hình ảnh và biên tập video."},{"key":"B","text":"Giám sát và xử lý sự cố mạng máy tính."},{"key":"C","text":"Viết mã lập trình cho phần mềm di động."},{"key":"D","text":"Thiết kế giao diện người dùng cho ứng dụng."}]'::jsonb),
  ('678d3424-8ad6-5375-ac63-ac2605587dbf'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Sóc Trăng (mã 8011)

Phương án nào sau đây mô tả đúng chức năng chính của thiết bị SWITCH trong mạng máy tính?', '[{"key":"A","text":"Kết nối thiết bị trong mạng cục bộ bằng cáp mạng."},{"key":"B","text":"Cấp phát địa chỉ IP cho các thiết bị trong mạng cục bộ."},{"key":"C","text":"Kết nối mạng cục bộ với Internet để truyền và nhận dữ liệu."},{"key":"D","text":"Mã hóa toàn bộ dữ liệu trước khi truyền qua mạng cục bộ."}]'::jsonb),
  ('52eb06b6-ce02-56a8-ada4-24b8cb5374f7'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Sóc Trăng (mã 8011)

Mạng LAN là loại mạng nào sau đây?', '[{"key":"A","text":"Mạng cục bộ."},{"key":"B","text":"Mạng không dây."},{"key":"C","text":"Mạng diện rộng."},{"key":"D","text":"Mạng đô thị."}]'::jsonb),
  ('7180ff89-9080-5d10-b5ab-9adc6a0b32f6'::uuid, '12-A', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Sóc Trăng (mã 8011)

Phương án nào sau đây là ví dụ về ứng dụng của AI trong xử lý ngôn ngữ tự nhiên?', '[{"key":"A","text":"AI tự động phát hiện khuôn mặt trong ảnh chụp."},{"key":"B","text":"Robot dùng cảm biến để né vật cản trên đường."},{"key":"C","text":"Phần mềm diệt virus quét và xóa phần mềm độc hại."},{"key":"D","text":"Trợ lý ảo hiểu và phản hồi câu hỏi của người dùng bằng tiếng Việt."}]'::jsonb),
  ('7a0a158e-f084-56ad-b8f5-edf7756d0426'::uuid, '12-F', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Sóc Trăng (mã 8011)

Phương án nào sau đây thể hiện cách tạo một danh sách không thứ tự trong HTML?', '[{"key":"A","text":"<ol> <li>Học sinh A</li> <li>Học sinh B</li> </ol>"},{"key":"B","text":"<ul type=\"numbered\">Học sinh A, Học sinh B</ul>"},{"key":"C","text":"<ul> <li>Học sinh A</li> <li>Học sinh B</li> </ul>"},{"key":"D","text":"<li>Học sinh A</li> <li>Học sinh B</li>"}]'::jsonb),
  ('58cbdb06-0b40-5a6d-b7a5-86cb936ba2df'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Sóc Trăng (mã 8011)

Đoạn mã HTML nào sau đây phù hợp để tạo một nút gửi thông tin trên biểu mẫu đến máy chủ?', '[{"key":"A","text":"<input type=\"submit\"> value=\"Gửi\" </input>"},{"key":"B","text":"<button type=\"submit\">Gửi</button>"},{"key":"C","text":"<input type=\"submit\">Gửi</input>"},{"key":"D","text":"<button type=\"submit\" Gửi>"}]'::jsonb),
  ('670ff1ce-7f49-599c-9568-4216165eff82'::uuid, '12-G', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Sóc Trăng (mã 8011)

Nhân viên sửa chữa và bảo trì máy tính trong nhóm nghề dịch vụ và quản trị thường thực hiện công việc nào sau đây?', '[{"key":"A","text":"Phân tích, thiết kế hệ thống thông tin."},{"key":"B","text":"Thiết kế giao diện cho các website."},{"key":"C","text":"Kiểm tra, khắc phục sự cố máy tính."},{"key":"D","text":"Lập trình và phát triển phần mềm."}]'::jsonb),
  ('4fc5627d-f58e-55c9-b31a-eda38b3a1382'::uuid, '12-F', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Sóc Trăng (mã 8011)

Phương án nào sau đây nêu đúng ý nghĩa của dòng lệnh HTML bên dưới?

```html
<table> <tr> <td>Môn học</td> <td> Điểm</td> </tr>
        <tr> <td>Tin học</td> <td> 9.0 <td> </tr>
</table>
```', '[{"key":"A","text":"Tạo 1 hàng, mỗi hàng có 4 cột."},{"key":"B","text":"Tạo 1 cột có 4 hàng trong bảng."},{"key":"C","text":"Tạo 2 hàng có 2 cột trong bảng."},{"key":"D","text":"Tạo tiêu đề cho 4 cột của bảng."}]'::jsonb),
  ('5b53272b-7fac-54f9-a513-eb5a3401f7f3'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Sóc Trăng (mã 8011)

Trong CSS, thuộc tính nào sau đây được sử dụng để thiết lập màu chữ cho một phần tử HTML?', '[{"key":"A","text":"text-color"},{"key":"B","text":"color-text"},{"key":"C","text":"text"},{"key":"D","text":"color"}]'::jsonb),
  ('7da28024-25f0-5644-a930-39ee7a54a42d'::uuid, '12-D', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Sóc Trăng (mã 8011)

Khi đọc thông tin trên mạng, một bạn học sinh thấy một thông tin tiêu cực, chưa được kiểm chứng. Hành động nào sau đây thể hiện tính nhân văn khi muốn chia sẻ thông tin trên?', '[{"key":"A","text":"Lập tức chia sẻ thông tin ngay để mọi người cùng biết."},{"key":"B","text":"Bình luận xúc phạm người đăng và yêu cầu gỡ bài."},{"key":"C","text":"Kiểm chứng thông tin từ nhiều nguồn đáng tin cậy."},{"key":"D","text":"Phớt lờ vì thông tin không liên quan đến mình."}]'::jsonb),
  ('2212076f-8bc6-5788-909c-2cc6dfb1e41e'::uuid, '12-G', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Sóc Trăng (mã 8011)

Điều nào sau đây là nguyên nhân chính khiến nhu cầu bảo trì và sửa chữa máy tính ngày càng tăng?', '[{"key":"A","text":"Chi phí sở hữu máy tính cá nhân ngày càng đắt đỏ."},{"key":"B","text":"Số lượng máy tính tăng và thời gian sử dụng máy tính lâu dài."},{"key":"C","text":"Chất lượng máy tính ngày càng giảm so với trước đây."},{"key":"D","text":"Phần mềm cũ không còn tương thích với các hệ điều hành mới."}]'::jsonb),
  ('c2e3f4c0-6821-5074-a0bb-e68aa3dbbac0'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Sóc Trăng (mã 8011)

Cho bộ chọn được khai báo trong thẻ <style> thuộc phần <head> của một trang web như sau:

```css
#tieuDe{color: green; font-size: 24px;}
```

Phương án nào sau đây thể hiện phạm vi áp dụng của bộ chọn trên đối với các phần tử trong trang Web?', '[{"key":"A","text":"Tác động đến tất cả các phần tử có tên thẻ là tieuDe."},{"key":"B","text":"Tác động đến các phần tử nằm trong thẻ <head>."},{"key":"C","text":"Chỉ tác động đến phần tử HTML có thuộc tính id=\"tieuDe\"."},{"key":"D","text":"Tác động đến tất cả các phần tử có thuộc tính class=\"tieuDe\"."}]'::jsonb),
  ('6944158e-368c-59dd-95ad-a6262e9a8c96'::uuid, '12-D', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Sóc Trăng (mã 8011)

Hành vi nào dưới đây thể hiện tính nhân văn khi giao tiếp trên mạng?', '[{"key":"A","text":"Phản bác các bất kì quan điểm không giống mình."},{"key":"B","text":"Chia sẻ bất kì thông tin khi đọc được trên các trang mạng."},{"key":"C","text":"Luôn giữ thái độ lịch sự, tôn trọng người khác."},{"key":"D","text":"Cố tình tạo tranh cãi để tăng lượng tương tác."}]'::jsonb),
  ('614b6e67-2c1b-51cc-beb0-a58f76fe622a'::uuid, '12-B', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Sóc Trăng (mã 8011)

Tại một văn phòng của 1 Công ty viễn thông có 35 máy được kết nối có dây thành một mạng cục bộ (LAN), cho phép các máy tính trao đổi dữ liệu với nhau. Khi thảo luận về hệ thống mạng này, một số bạn học sinh đã đưa ra các nhận định sau:', '[{"key":"a","text":"Các máy tính tại Công ty này được kết nối có dây thông qua thiết bị là Access Point."},{"key":"b","text":"Công ty lắp thêm một mạng LAN khác và kết nối các máy tính tại một phòng làm việc khác, khi 2 mạng LAN kết nối với nhau bằng thiết bị Switch thì gọi là mạng WAN."},{"key":"c","text":"Chỉ cần có một máy in duy nhất được cài đặt và chia sẻ thì các máy khác vẫn có thể in được."},{"key":"d","text":"Để thuận tiện thực hành tra cứu thông tin trên internet, Công ty lắp đặt một Access Point đã kết nối internet, chia sẻ cho mạng LAN của Công ty thì các máy tính ở văn phòng có thể truy cập vào Internet."}]'::jsonb),
  ('4bc803b8-d90e-51a5-9dd8-dadb66eb4ea1'::uuid, '11-F-ICT', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'ict'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Sóc Trăng (mã 8011)

Giáo viên môn Tin học đang tổ chức cho học sinh thực hành tạo cơ sở dữ liệu quản lý hồ sơ bệnh nhân của một bệnh viện. Cơ sở dữ liệu được thiết kế gồm 2 bảng chính:

• BenhNhan(MaBN, HoTen, NamSinh)

• HoSoKham(MaHS, MaBN, NgayKham, ChanDoan)

• Trong đó, cột MaBN là khóa chính của bảng BenhNhan và là khóa ngoại trong bảng HoSoKham, dùng để liên kết giữa hai bảng. Học sinh đã đưa ra những nhận định sau:', '[{"key":"a","text":"Cơ sở dữ liệu trong bệnh viện giúp lưu trữ và truy xuất thông tin nhanh hơn so với cách lưu trữ bằng giấy tờ."},{"key":"b","text":"Nếu bệnh viện muốn kết nối dữ liệu giữa các chi nhánh, họ phải sao chép dữ liệu từ một cơ sở dữ liệu này sang cơ sở dữ liệu khác mà không cần đồng bộ."},{"key":"c","text":"Bệnh viện có thể gộp hai bảng BenhNhan và HoSoKham thành 1 bảng để quản lý thông tin bệnh nhân hiệu quả hơn."},{"key":"d","text":"Mã lệnh SQL bên dưới giúp truy xuất tên bệnh nhân đã đến khám tại bệnh viện\n\n```sql\nSELECT HoTen, NgayKham FROM BenhNhan JOIN HoSoKham ON MaBN = HoSoKham.MaBN;\n```"}]'::jsonb),
  ('8645ac10-7c07-5a40-8a47-e675054a24fd'::uuid, '12-F-CS', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'cs'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Sóc Trăng (mã 8011)

Một siêu thị lớn muốn xây dựng hệ thống phân loại khách hàng để đưa ra các chương trình khuyến mãi phù hợp. Để làm điều này, siêu thị thu thập dữ liệu từ thẻ thành viên, bao gồm: độ tuổi, giới tính, địa điểm mua sắm, số tiền chi tiêu hàng tháng, tần suất mua sắm và loại sản phẩm ưa thích. Họ đã xây dựng hệ thống có chức năng học máy có thể phân tích dữ liệu và chia khách hàng thành các nhóm khác nhau. Dưới đây là một số nhận xét của học sinh về hệ thống trên:', '[{"key":"a","text":"Hệ thống phân tích sử dụng phương pháp học không giám sát."},{"key":"b","text":"Sử dụng toàn bộ thông tin thu thập được để phân nhóm khách hàng."},{"key":"c","text":"Dữ liệu học của hệ thống là các nhóm khách hàng cụ thể."},{"key":"d","text":"Một tiêu chí để phân nhóm khách hàng là số tiền chi tiêu hàng tháng."}]'::jsonb),
  ('26c13e53-3f1c-57c3-ad35-716f33af1c11'::uuid, '11-F-CS', 'true_false_group'::public.question_type, 'van_dung'::public.cognitive_level, 'cs'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Sóc Trăng (mã 8011)

Chọn một trong hai ngôn ngữ Python hoặc C++ để tìm hiểu hàm dưới đây:

**Python:**
```python
def search(a, n, x):
    l, r = 0, n - 1
    while l <= r:
        m = int((l + r) / 2)
        if a[m] == x:
            return m
        elif a[m] < x:
            l = m + 1
        else: r = m - 1
    return -1
```

**C++:**
```cpp
int search(int a[], int n, int x) {
    int l = 0, r = n - 1;
    while (l <= r) {
        int m = (l + r) / 2;
        if (a[m] == x) return m;
        else if (a[m] < x) l = m + 1;
        else r = m - 1;
    }
    return -1;
}
```

Một số bạn học sinh đưa ra các nhận xét sau:', '[{"key":"a","text":"Thuật toán trên thực hiện tìm kiếm nhị phân giá trị x trong mảng a."},{"key":"b","text":"Thuật toán này có thể viết lại dưới dạng Đệ quy với hiệu suất thực hiện không đổi."},{"key":"c","text":"Độ phức tạp thời gian của thuật toán là O(n) vì vẫn phải duyệt qua toàn bộ mảng."},{"key":"d","text":"Nếu mảng a có các giá trị {1, 5, 5, 7, 9} và x = 5, kết quả trả về sẽ là chỉ số 1."}]'::jsonb),
  ('af7027cc-9df0-5c1d-bf33-915a397c4747'::uuid, '12-F-ICT', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'ict'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Sóc Trăng (mã 8011)

Một nhóm học sinh xây dựng website giới thiệu về "Ngày hội Sách và Văn hóa đọc" của trường. Nhóm đã tạo các trang: Trang chủ, Lịch chương trình, Tin tức - Hoạt động, Tài nguyên đọc. Sau quá trình thực hiện, các bạn đưa ra một số nhận xét như sau:', '[{"key":"a","text":"Nhóm cần xây dựng một trang chủ để liên kết đến các trang còn lại như Lịch chương trình, Tin tức - Hoạt động, Tài nguyên đọc."},{"key":"b","text":"Trang \"Tài nguyên đọc\" chỉ nên chứa các tệp PDF và Word, không nên chứa tệp hình ảnh hoặc video."},{"key":"c","text":"Không thể áp dụng cùng một giao diện cho tất cả các trang nếu chỉ sử dụng một phần mềm thiết kế web."},{"key":"d","text":"Để đưa website lên Internet, nhóm cần có tên miền, hosting và tải toàn bộ mã nguồn và tài nguyên lên máy chủ để cả trường có thể truy cập được."}]'::jsonb),
  ('e4be076c-726e-5ed9-ad37-7614dfbe058d'::uuid, '11-F-ICT', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'ict'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Sóc Trăng (mã 8011)

Cho cơ sở dữ liệu của một rạp chiếu phim với 3 bảng có cấu trúc sau đây:

● KHANGIA (MaKG, TenKG, DiaChi, SDT) lưu thông tin: mã khán giả, tên khán giả và địa chỉ của khán giả, số điện thoại. ● PHIM (MaPhim, TenPhim, DaoDien, NamSX) lưu thông tin: mã phim, tên phim, đạo diễn và năm sản xuất. ● HOADON (MaVXP, MaPhim, MaKH, DonGia, ThoiGian, Phong, GiaVe) lưu thông tin: mã vé xem phim, mã phim, mã khách hàng, đơn giá, thời gian diễn ra công chiếu, phòng, giá vé. Một nhân viên sử dụng phần mềm khai thác cơ sở dữ liệu trên đã đưa ra nhận xét như sau:', '[{"key":"a","text":"MaPhim ở bảng HOADON có thể được chọn làm khóa chính."},{"key":"b","text":"Bảng PHIM và HOADON có quan hệ một-nhiều (1-N) vì một bộ phim có thể có nhiều vé bán ra trong HOADON."},{"key":"c","text":"Khi xóa một hóa đơn thì dữ liệu ở bảng PHIM và bảng HOADON bị thay đổi do cả hai bảng đều cùng chứa dữ liệu MaPhim."},{"key":"d","text":"Nên sử dụng Excel để tạo và quản lí cơ sở dữ liệu này với mỗi trang tính là 1 bảng, vì nó đơn giản và hiệu quả hơn các hệ quản trị cơ sở phức tạp khác."}]'::jsonb),
  ('08f24df4-a0d3-5557-af8a-bf56784f298f'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Sóc Trăng (mã 8021)

Thuộc tính nào sau đây bắt buộc phải khai báo khi chèn video vào trang web?', '[{"key":"A","text":"autoplay"},{"key":"B","text":"controls"},{"key":"C","text":"loop"},{"key":"D","text":"src"}]'::jsonb),
  ('114fedf8-3b55-5c39-8714-e6e03a762737'::uuid, '12-F', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Sóc Trăng (mã 8021)

Phương án nào sau đây nêu đúng ý nghĩa của dòng lệnh HTML bên dưới?

```html
<table> <tr> <td>Bút bi</td> <td> 10 <td> </tr>
        <tr> <td>Bút chì</td> <td> 8 <td> </tr>
        <tr> <td>Bút xoá</td> <td> 15 <td> </tr>
</table>
```', '[{"key":"A","text":"2 hàng, 2 cột."},{"key":"B","text":"3 hàng, 3 cột."},{"key":"C","text":"3 hàng, 2 cột."},{"key":"D","text":"2 hàng, 3 cột."}]'::jsonb),
  ('5df8df4c-8b92-56d0-a475-8833fb925329'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Sóc Trăng (mã 8021)

Phần mềm nào dưới đây là trợ lý ảo của công ty Amazon?', '[{"key":"A","text":"Siri."},{"key":"B","text":"Google Assistant."},{"key":"C","text":"Bixby."},{"key":"D","text":"Alexa."}]'::jsonb),
  ('a678780a-f1fe-57d4-917b-d3ebe7f51b18'::uuid, '12-A', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Sóc Trăng (mã 8021)

Phương án nào sau đây không đúng khi nói về tác động của AI đối với việc làm của con người?', '[{"key":"A","text":"AI sẽ thay thế hoàn toàn con người trong mọi ngành nghề."},{"key":"B","text":"AI tạo ra nhu cầu việc làm mới trong lĩnh vực công nghệ và dữ liệu."},{"key":"C","text":"AI có thể thay thế con người trong một số công việc lặp đi lặp lại."},{"key":"D","text":"AI có thể giúp con người nâng cao hiệu quả công việc nhờ tự động hóa."}]'::jsonb),
  ('51307676-5e53-5148-9808-a865676c9f7d'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Sóc Trăng (mã 8021)

Trường hợp nào sau đây không thể hiện rõ ứng dụng của AI trong y tế?', '[{"key":"A","text":"Hỗ trợ quản lý bệnh nhân."},{"key":"B","text":"Thấu hiểu cảm xúc sâu sắc của bệnh nhân."},{"key":"C","text":"Phát triển các hệ thống chẩn đoán bệnh."},{"key":"D","text":"Phân tích hình ảnh y khoa của bệnh nhân."}]'::jsonb),
  ('703fedd9-1643-5040-894f-65da1a1f95f1'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Sóc Trăng (mã 8021)

Sử dụng thẻ nào sau đây để trình bày văn bản căn giữa trong HTML?', '[{"key":"A","text":"<em>"},{"key":"B","text":"<u>"},{"key":"C","text":"<sup>"},{"key":"D","text":"<center>"}]'::jsonb),
  ('e948447f-9af1-5307-9f74-84a2f897fda0'::uuid, '12-B', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Sóc Trăng (mã 8021)

Khi chia sẻ một thư mục, để cho phép người dùng khác chỉ đọc được tệp trong thư mục đó, cần chọn quyền gì sau đây?', '[{"key":"A","text":"Execute."},{"key":"B","text":"Full control."},{"key":"C","text":"Read."},{"key":"D","text":"Change."}]'::jsonb),
  ('dfd2ec99-96b7-5251-aeeb-5fdb892115bf'::uuid, '12-G', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Sóc Trăng (mã 8021)

Công việc nào dưới đây không là công việc chính của kỹ sư an toàn thông tin?', '[{"key":"A","text":"Phân tích rủi ro, đề xuất các biện pháp giảm thiểu."},{"key":"B","text":"Xây dựng các kiến trúc bảo mật cho hệ thống mạng, máy chủ và ứng dụng."},{"key":"C","text":"Tư vấn cho khách hàng mua máy tính hay nâng cấp phần cứng, phần mềm."},{"key":"D","text":"Giám sát các hệ thống để phát hiện các hành vi bất thường hoặc tấn công mạng."}]'::jsonb),
  ('8da298bd-baee-51d6-bb69-f7a3611715b0'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Sóc Trăng (mã 8021)

Phương án nào sau đây là đặc trưng cơ bản của AI?', '[{"key":"A","text":"Khả năng nhận thức."},{"key":"B","text":"Khả năng tự thu gọn."},{"key":"C","text":"Khả năng tự bảo vệ."},{"key":"D","text":"Khả năng chủ động di chuyển."}]'::jsonb),
  ('e790d18a-b97d-57e7-bc38-1d8127b8c279'::uuid, '12-F', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Sóc Trăng (mã 8021)

Khi tạo bảng, thẻ nào sau đây dùng để tạo ô tiêu đề?', '[{"key":"A","text":"<t> </t>"},{"key":"B","text":"<th> </th>"},{"key":"C","text":"<td> </td>"},{"key":"D","text":"<tr> </tr>"}]'::jsonb),
  ('baa51ebc-4e4c-5c68-9fe9-d390b2bda1da'::uuid, '12-F', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Sóc Trăng (mã 8021)

```html
Đoạn HTML <p style="font-size: 50px; color: red; text-align: center;"> HTML </p>. Phương án nào
```

sau đây là giải thích đúng ý nghĩa của đoạn HTML trên?', '[{"key":"A","text":"Định dạng “HTML” có cỡ chữ là 50px, màu đỏ, canh trái."},{"key":"B","text":"Định dạng “HTML” có cỡ chữ là 50pt, màu đỏ, canh phải."},{"key":"C","text":"Định dạng “HTML” có cỡ chữ là 50px, màu đỏ, canh giữa."},{"key":"D","text":"Định dạng “HTML” có cỡ chữ là 50pt, màu đỏ, canh giữa."}]'::jsonb),
  ('f74d4410-8818-5723-8ab2-57738ede0adc'::uuid, '10-F', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Sóc Trăng (mã 8021)

Cho đoạn chương trình sau được viết bằng hai ngôn ngữ lập trình:

**Python:**
```python
i = 1
T = 0
while i <= 10:
    if i % 2 == 0: T = T + i
    i = i + 1
print(T)
```

**C++:**
```cpp
int i = 1, T = 0;
while (i <= 10) {
    if (i % 2 == 0) T = T + i;
    i = i + 1;
}
cout << T;
```

Phương án nào sau đây thể hiện giá trị của biến T sau khi thực hiện đoạn chương trình trên?', '[{"key":"A","text":"80"},{"key":"B","text":"30"},{"key":"C","text":"12"},{"key":"D","text":"20"}]'::jsonb),
  ('0d2cce50-ca89-5887-b550-9352572f6be7'::uuid, '12-D', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Sóc Trăng (mã 8021)

Phương án nào dưới đây đúng khi nói về ưu điểm của giao tiếp trong không gian mạng?', '[{"key":"A","text":"Không cần phải di chuyển đến nơi gặp mặt."},{"key":"B","text":"Không giao tiếp được với người ở quốc gia khác."},{"key":"C","text":"Chỉ thực hiện giao tiếp trong một khoảng thời gian nhất định."},{"key":"D","text":"Chỉ có thể giao tiếp trong một quốc gia."}]'::jsonb),
  ('284775ca-5df9-5366-80aa-12a9cd6553f5'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Sóc Trăng (mã 8021)

Đoạn lệnh HTML nào sau đây tạo ra một đoạn văn bản với chữ màu vàng, đậm, canh phải theo chiều ngang?', '[{"key":"A","text":"<p style=\"color: yellow; align: right;\"> <b>Tốt nghiệp 2025</b></p>"},{"key":"B","text":"<p style=color: yellow; align: right;> <b>Tốt nghiệp 2025</b></p>"},{"key":"C","text":"<p style=color: yellow; text-align: right;> <b>Tốt nghiệp 2025</b></p>"},{"key":"D","text":"<p style=\"color: yellow; text-align: right;\"> <b>Tốt nghiệp 2025</b></p>"}]'::jsonb),
  ('875d60fc-3f78-5d34-b5f0-f3dcc0aa9cb6'::uuid, '12-D', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Sóc Trăng (mã 8021)

Tình huống sau đây thể hiện ưu điểm nào của việc giao tiếp trong không gian mạng? Nam là một du học sinh đang học tập tại nước ngoài. Dù cách xa gia đình nhưng mỗi ngày Nam có thể sử dụng các ứng dụng như Zalo, Messenger hay Zoom để trò chuyện với bố mẹ. Nhờ vậy mà Nam không còn cảm thấy cô đơn và nhớ nhà nữa.', '[{"key":"A","text":"Không phụ thuộc vào thời gian và không gian."},{"key":"B","text":"Phương tiện giao tiếp đa dạng."},{"key":"C","text":"Cải thiện khả năng giao tiếp."},{"key":"D","text":"Xoá bỏ mặc cảm, giảm nhẹ rào cản ở bước đầu giao tiếp."}]'::jsonb),
  ('a8e7c0b3-52c1-5210-8776-2a1cc4cea24b'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Sóc Trăng (mã 8021)

Đoạn HTML nào sau đây dùng để tạo một nút OK?', '[{"key":"A","text":"<input type=\"submit\"> OK </input>"},{"key":"B","text":"<button type=\"submit\">OK</button>"},{"key":"C","text":"<input type=\"submit\" OK>"},{"key":"D","text":"<button type=\"submit\" OK>"}]'::jsonb),
  ('151feafb-3638-5599-ba12-9302bac2640b'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Sóc Trăng (mã 8021)

Phương án nào sau đây thể hiện cách tạo một danh sách có thứ tự trong HTML?', '[{"key":"A","text":"<ol> <li> Giải Nhất </li> <li> Giải Nhì </li> </ul>"},{"key":"B","text":"<ul> <li> Giải Nhất </li> <li> Giải Nhì </li> </ol>"},{"key":"C","text":"<ul> <li> Giải Nhất </li> <li> Giải Nhì </li> </ul>"},{"key":"D","text":"<ol> <li> Giải Nhất </li> <li> Giải Nhì </li> </ol>"}]'::jsonb),
  ('8d1fc467-6c8b-56cb-871a-3068f077e324'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Sóc Trăng (mã 8021)

Thiết bị mạng nào sau đây có chức năng chính là chuyển tiếp dữ liệu giữa các mạng khác nhau?', '[{"key":"A","text":"Modem."},{"key":"B","text":"Router."},{"key":"C","text":"Switch."},{"key":"D","text":"Access Point."}]'::jsonb),
  ('3c927783-955f-5c4c-8b7c-7a82fda9ec05'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Sóc Trăng (mã 8021)

WAN là loại mạng nào sau đây?', '[{"key":"A","text":"Mạng thành phố."},{"key":"B","text":"Mạng cục bộ."},{"key":"C","text":"Mạng toàn cầu."},{"key":"D","text":"Mạng diện rộng."}]'::jsonb),
  ('70c8d4a8-9b40-59f9-89d6-9cf37dc40fc6'::uuid, '12-G', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Sóc Trăng (mã 8021)

Những người có kỹ năng phân tích dữ liệu và thích làm việc với số liệu thì phù hợp nhất với ngành nào trong lĩnh vực công nghệ thông tin?', '[{"key":"A","text":"Kỹ thuật phần mềm."},{"key":"B","text":"Khoa học dữ liệu."},{"key":"C","text":"Thiết kế đồ hoạ."},{"key":"D","text":"An toàn thông tin."}]'::jsonb),
  ('b9f9b28d-ba25-5482-bedd-2435cfed6630'::uuid, '12-D', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Sóc Trăng (mã 8021)

Phương án nào dưới đây không là nhược điểm của giao tiếp trong không gian mạng?', '[{"key":"A","text":"Tiềm ẩn khả năng thiếu sự trung thực và độ tin cậy."},{"key":"B","text":"Hỗ trợ người khuyết tật dễ dàng giao tiếp."},{"key":"C","text":"Thiếu tập trung do xử lý nhiều công việc khác nhau cùng một lúc."},{"key":"D","text":"Quá trình giao tiếp trở nên không tự nhiên do đường truyền không ổn định."}]'::jsonb),
  ('c74a4716-9723-5d9a-8231-d093b573a3a8'::uuid, '12-B', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Sóc Trăng (mã 8021)

Trong hệ điều hành Windows, chức năng của Advanced Sharing là gì?', '[{"key":"A","text":"Xoá các tệp và thư mục."},{"key":"B","text":"Khôi phục các tệp và thư mục bị xoá."},{"key":"C","text":"Chia sẻ tệp và thư mục với các quyền tuỳ chỉnh."},{"key":"D","text":"Sao lưu dữ liệu."}]'::jsonb),
  ('a986ec34-75cb-5ba1-a009-756db93d6b5f'::uuid, '12-G', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Sóc Trăng (mã 8021)

Trong các công việc sau, công việc đúng của kỹ thuật viên công nghệ thông tin là gì?', '[{"key":"A","text":"Bảo vệ mạng trước nguy cơ tấn công."},{"key":"B","text":"Sửa chữa lỗ hổng an toàn thông tin."},{"key":"C","text":"Khắc phục lỗi, sửa chữa máy tính cho khách hàng."},{"key":"D","text":"Tư vấn về an toàn thông tin cho bộ phận phát triển phần cứng, phần mềm."}]'::jsonb),
  ('f2a0c3fd-314d-5ff9-b923-b67f9e46179e'::uuid, '12-B', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Sóc Trăng (mã 8021)

Tại một phòng Tin học của trường THPT, có 25 máy tính được kết nối vào một hệ thống mạng nội bộ để phục vụ cho việc học và giảng dạy. Các máy tính này được nối với một Switch, Switch được kết nối với một Router. Router kết nối đến Modem, từ đó truy cập Internet. Ngoài ra, trong phòng còn có một máy in mạng và một Access Point. Khi thảo luận về mô hình kết nối này, các bạn học sinh đưa ra các nhận định sau:', '[{"key":"a","text":"Switch giúp kết nối các máy tính với nhau trong mạng LAN, còn Router giúp kết nối mạng LAN của phòng học với mạng Internet."},{"key":"b","text":"Máy in mạng được kết nối trực tiếp với một máy tính và chỉ máy đó mới sử dụng được máy in."},{"key":"c","text":"Access Point trong phòng máy này giúp các thiết bị như laptop hoặc điện thoại có thể truy cập mạng không dây."},{"key":"d","text":"Để tạo điều kiện cho mỗi học sinh thực hành trên một máy tính, nhà trường chỉ cần trang bị thêm 20 máy tính và kết nối với Switch bằng cáp mạng là các máy mới có thể kết nối được Internet."}]'::jsonb),
  ('c88009b0-25da-5aac-a918-4f78f95ca492'::uuid, '11-F', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Sóc Trăng (mã 8021)

Một công ty cung cấp dịch vụ Taxi điện tại địa phương đang xây dựng cơ sở dữ liệu để quản lý hoạt động đặt xe. Cơ sở dữ liệu của hệ thống được thiết kế gồm nhiều bảng trong đó 2 bảng có cấu trúc như sau:

• KHACHHANG(MaKH, HoTen, SoDienThoai)

• DATCHUYEN(MaChuyen, MaKH, ThoiGianDat, DiemDon, DiemDen, CuocPhi) Trong đó, MaKH là khóa chính của bảng KHACHHANG và là khóa ngoại trong bảng DATCHUYEN dùng để liên kết giữa hai bảng. Trước khi lập trình và nhập dữ liệu, các nhóm học sinh đã thảo luận và đưa ra các nhận định sau:', '[{"key":"a","text":"Cơ sở dữ liệu này giúp lưu lại lịch sử các chuyến đi của từng khách hàng để tra cứu dễ dàng."},{"key":"b","text":"Nếu khách hàng đặt nhiều chuyến khác nhau, thông tin họ sẽ bị lặp lại trong bảng KHACHHANG."},{"key":"c","text":"Câu lệnh SQL sau giúp lấy tên khách hàng và điểm đến của tất cả chuyến đi:\n\n```sql\nSELECT HoTen, DiemDen\nFROM KHACHHANG JOIN DATCHUYEN ON KHACHHANG.MaKH = DATCHUYEN.MaKH;\n```"},{"key":"d","text":"Cột MaKH trong bảng DATCHUYEN không cần thiết vì đã có mã chuyến MaChuyen để phân biệt các bản ghi."}]'::jsonb),
  ('86161997-21e3-5213-97c5-678a55902b4c'::uuid, '12-F-CS', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'cs'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Sóc Trăng (mã 8021)

Một sàn thương mại điện tử lớn đang triển khai hệ thống phân tích hành vi người dùng nhằm cá nhân hóa trang chủ, gợi ý sản phẩm và tối ưu hoá chương trình khuyến mãi. Dữ liệu thu thập được bao gồm: lịch sử tìm kiếm, sản phẩm đã xem, tần suất mua hàng, vị trí địa lý, loại thiết bị sử dụng và thời điểm truy cập. Do lượng người dùng đông và hành vi phức tạp, hệ thống cần xử lý hàng triệu lượt tương tác mỗi ngày. Trong buổi thảo luận, học sinh đưa ra các nhận định sau:', '[{"key":"a","text":"Hệ thống phân tích dữ liệu của sàn này thuộc lĩnh vực khoa học dữ liệu."},{"key":"b","text":"Dữ liệu lớn có tính đa dạng vì được thu thập từ nhiều nguồn khác nhau như hành vi người dùng, vị trí và thiết bị."},{"key":"c","text":"Hệ thống phân tích có thể sử dụng phương pháp học có giám sát với dữ liệu thu thập được như phần mô tả ở trên."},{"key":"d","text":"Để đưa ra dự đoán chính xác cho toàn bộ người dùng trên nền tảng, hệ thống cần một lượng mẫu dữ liệu rất lớn, chứ không chỉ vài ngàn mẫu."}]'::jsonb),
  ('7bf22846-a124-582e-b2f6-707afccf27d1'::uuid, '11-F-CS', 'true_false_group'::public.question_type, 'van_dung'::public.cognitive_level, 'cs'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Sóc Trăng (mã 8021)

Chọn một trong hai ngôn ngữ Python hoặc C++ để tìm hiểu hàm dưới đây:

**Python:**
```python
def myfunction(a, b):
    result = 1
    while b >0:
        result *= a
        b -= 1
    return result
```

**C++:**
```cpp
int myfunction(int a, int b) {
    int result = 1;
    while (b > 0) {
        result *= a; b--;
    }
    return result;
}
```

Một số bạn học sinh đưa ra các nhận xét sau:', '[{"key":"a","text":"Hàm trong mã lệnh trên thể hiện thuật toán tính aᵇ."},{"key":"b","text":"Thuật toán này có thể viết lại dưới dạng Đệ quy với hiệu suất thực hiện không đổi."},{"key":"c","text":"Độ phức tạp thời gian của thuật toán là hằng số."},{"key":"d","text":"Nếu gọi hàm với mã lệnh myfunction(2,4) thì kết quả trả về là 16."}]'::jsonb),
  ('b13932eb-c03d-59cb-bcb1-133fe6522728'::uuid, '12-F-ICT', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'ict'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Sóc Trăng (mã 8021)

Một nhóm học sinh có năng khiếu thiết kế web tình nguyện tham gia xây dựng website tuyên truyền cho "Hội thao Học sinh của địa phương". Nhóm đã tạo các trang: Trang chủ, Lịch thi đấu, Kết quả trận đấu, Thông tin các đội tham gia. Sau khi hoàn thành, nhóm đã đưa ra một số nhận xét như sau:', '[{"key":"a","text":"Nhóm cần xây dựng một trang chủ để liên kết đến các trang còn lại như Lịch thi đấu, Kết quả trận đấu, Thông tin các đội tham gia."},{"key":"b","text":"Trang \"Kết quả trận đấu\" chỉ có thể chứa thông tin về tỷ số các trận đấu dưới dạng văn bản."},{"key":"c","text":"Không thể áp dụng cùng một giao diện cho tất cả các trang nếu chỉ sử dụng một phần mềm thiết kế web."},{"key":"d","text":"Để đưa website lên Internet, nhóm cần có tên miền, hosting và tải toàn bộ mã nguồn và tài nguyên lên máy chủ để cả trường có thể truy cập được."}]'::jsonb)
) AS v(id, topic_code, question_type, cognitive_level, track, content_md, options)
JOIN public.topics t ON t.code = v.topic_code
ON CONFLICT (id) DO NOTHING;

INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
SELECT v.question_id, v.correct_answer, v.explanation_md
FROM (VALUES
  ('f0657bc5-954c-591e-926d-cd1938403eeb'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Tạo một ô nhập văn bản gửi dữ liệu đến file xuly.php bằng POST.'),
  ('4b1358fd-192a-5677-9155-64c422a48e4a'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Thiết kế chức năng và lập trình giao diện cho ứng dụng chạy trên nền tảng web hoặc di động.'),
  ('275afe98-95b0-57e8-855d-a44a6c28c460'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: #main h2 { color: blue; }'),
  ('f5f093ff-54fc-5476-93bd-1e2ca23eb7aa'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Trình duyệt sẽ mở trình gửi email có sẵn.'),
  ('23bdb9de-6727-5a1b-b35e-44f7e9c50e7f'::uuid, '{"a":false,"b":false,"c":true,"d":true}'::jsonb, 'a) Sai. b) Sai. c) Đúng. d) Đúng.'),
  ('116ae4c1-9453-56f7-a412-0c88d7cebbcc'::uuid, '{"a":true,"b":true,"c":false,"d":false}'::jsonb, 'a) Đúng. b) Đúng. c) Sai. d) Sai.'),
  ('3bc1db88-d2f7-54ce-8897-4108fca1b14d'::uuid, '{"a":true,"b":true,"c":false,"d":false}'::jsonb, 'a) Đúng. b) Đúng. c) Sai. d) Sai.'),
  ('f49c6c1b-49bd-5546-a853-74e3640fa568'::uuid, '{"a":true,"b":false,"c":true,"d":false}'::jsonb, 'a) Đúng. b) Sai. c) Đúng. d) Sai.'),
  ('3b7045b4-5bf1-5cd9-b4b0-7fe219b9dcf6'::uuid, '{"a":false,"b":true,"c":true,"d":false}'::jsonb, 'a) Sai. b) Đúng. c) Đúng. d) Sai.'),
  ('8e033746-3768-5854-9a3d-8b757246a81d'::uuid, '{"a":false,"b":false,"c":true,"d":true}'::jsonb, 'a) Sai. b) Sai. c) Đúng. d) Đúng.'),
  ('18f7a322-d385-5507-aaae-8dfbd13d64d2'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: AlphaGo.'),
  ('6533de4c-59e0-52e4-8f0e-df792ba66f21'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: 5.'),
  ('ccdbe5c0-8113-5872-bb94-7c39b7570c92'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Modem'),
  ('4d93e81a-70da-5e18-9103-b773f77504dd'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Máy in được kết nối với máy tính A để máy tính B có thể dùng chung.'),
  ('ef4e1217-a95e-58b7-9463-bd2b9ee255e1'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Liên hệ trực tiếp với bộ phận chăm sóc khách hàng để yêu cầu hoàn lại hoặc đổi sản phẩm.'),
  ('5e8ba2a5-9474-5998-92e5-f4e3bf98ee95'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Gửi tin nhắn riêng góp ý nhẹ nhàng và khuyến khích bạn gỡ bài.'),
  ('7d301bcb-51cc-532f-8b57-ef1c5182e33a'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Dịch vụ kĩ thuật Công nghệ thông tin.'),
  ('b79612f7-63e7-5bc2-88ad-75dbcc637a68'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: <ul>'),
  ('b72ed898-954b-5b79-a4ca-498ae932d8cd'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: p {text-indent: 10px; font-style:italic;}'),
  ('0d62171d-4e3a-53ec-a76a-9288dba79f65'::uuid, '{"a":false,"b":true,"c":true,"d":false}'::jsonb, 'a) Sai. b) Đúng. c) Đúng. d) Sai.'),
  ('d9032538-0ba1-5195-8ab2-620024093f39'::uuid, '{"a":false,"b":true,"c":true,"d":true}'::jsonb, 'a) Sai. b) Đúng. c) Đúng. d) Đúng.'),
  ('121cbfd5-60f6-5621-9541-ff28279581f0'::uuid, '{"a":true,"b":false,"c":true,"d":false}'::jsonb, 'a) Đúng. b) Sai. c) Đúng. d) Sai.'),
  ('da543c10-af7e-56a7-912c-81830f4d7cc5'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Tìm hiểu nguồn gốc thông tin, xác minh độ tin cậy trước khi chia sẻ.'),
  ('63818ca4-22dc-5c62-af40-67d3b97deeb0'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Chữ màu xanh, kích thước 20px.'),
  ('9e76df83-2762-5bbe-b09d-5d0384f1c63c'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: <p>'),
  ('c05b17d1-db8e-5357-af41-cc9a42324cbd'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: AI kết hợp xử lý ngôn ngữ và thị giác máy để tạo hình ảnh từ mô tả.'),
  ('33c7ee31-2465-504a-a0cb-30a16c5d0aeb'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Có thể mở tệp bằng trình duyệt web.'),
  ('83e600e7-c607-5a16-8c8a-e3190cb4d320'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Gợi ý bài học phù hợp với từng học sinh.'),
  ('766919c3-3c9a-5646-a6d0-37df0fbb9bd5'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: 100'),
  ('f647d792-1300-53d9-b393-795bf508a9f5'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Access Point.'),
  ('7ef1176d-82d5-5434-9103-06195dbf3db4'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: AI có thể tự học từ dữ liệu và đưa ra quyết định.'),
  ('4daf6559-5ddd-582a-8085-18c42e420791'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Sử dụng thuộc tính style ngay trong thẻ HTML.'),
  ('4f243e3e-297a-5cda-8cfd-2c5e7e41e6a1'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Router.'),
  ('340f71fd-617a-5262-986e-9fc50ca7705b'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Giám sát và xử lý sự cố mạng máy tính.'),
  ('678d3424-8ad6-5375-ac63-ac2605587dbf'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Kết nối thiết bị trong mạng cục bộ bằng cáp mạng.'),
  ('52eb06b6-ce02-56a8-ada4-24b8cb5374f7'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Mạng cục bộ.'),
  ('7180ff89-9080-5d10-b5ab-9adc6a0b32f6'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Trợ lý ảo hiểu và phản hồi câu hỏi của người dùng bằng tiếng Việt.'),
  ('7a0a158e-f084-56ad-b8f5-edf7756d0426'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: <ul> <li>Học sinh A</li> <li>Học sinh B</li> </ul>'),
  ('58cbdb06-0b40-5a6d-b7a5-86cb936ba2df'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: <button type="submit">Gửi</button>'),
  ('670ff1ce-7f49-599c-9568-4216165eff82'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Kiểm tra, khắc phục sự cố máy tính.'),
  ('4fc5627d-f58e-55c9-b31a-eda38b3a1382'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Tạo 2 hàng có 2 cột trong bảng.'),
  ('5b53272b-7fac-54f9-a513-eb5a3401f7f3'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: color'),
  ('7da28024-25f0-5644-a930-39ee7a54a42d'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Kiểm chứng thông tin từ nhiều nguồn đáng tin cậy.'),
  ('2212076f-8bc6-5788-909c-2cc6dfb1e41e'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Số lượng máy tính tăng và thời gian sử dụng máy tính lâu dài.'),
  ('c2e3f4c0-6821-5074-a0bb-e68aa3dbbac0'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Chỉ tác động đến phần tử HTML có thuộc tính id="tieuDe".'),
  ('6944158e-368c-59dd-95ad-a6262e9a8c96'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Luôn giữ thái độ lịch sự, tôn trọng người khác.'),
  ('614b6e67-2c1b-51cc-beb0-a58f76fe622a'::uuid, '{"a":false,"b":false,"c":true,"d":true}'::jsonb, 'a) Sai. b) Sai. c) Đúng. d) Đúng.'),
  ('4bc803b8-d90e-51a5-9dd8-dadb66eb4ea1'::uuid, '{"a":true,"b":false,"c":false,"d":false}'::jsonb, 'a) Đúng. b) Sai. c) Sai. d) Sai.'),
  ('8645ac10-7c07-5a40-8a47-e675054a24fd'::uuid, '{"a":true,"b":false,"c":false,"d":true}'::jsonb, 'a) Đúng. b) Sai. c) Sai. d) Đúng.'),
  ('26c13e53-3f1c-57c3-ad35-716f33af1c11'::uuid, '{"a":true,"b":false,"c":false,"d":false}'::jsonb, 'a) Đúng. b) Sai. c) Sai. d) Sai.'),
  ('af7027cc-9df0-5c1d-bf33-915a397c4747'::uuid, '{"a":true,"b":false,"c":false,"d":true}'::jsonb, 'a) Đúng. b) Sai. c) Sai. d) Đúng.'),
  ('e4be076c-726e-5ed9-ad37-7614dfbe058d'::uuid, '{"a":false,"b":true,"c":false,"d":false}'::jsonb, 'a) Sai. b) Đúng. c) Sai. d) Sai.'),
  ('08f24df4-a0d3-5557-af8a-bf56784f298f'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: src'),
  ('114fedf8-3b55-5c39-8714-e6e03a762737'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: 3 hàng, 2 cột.'),
  ('5df8df4c-8b92-56d0-a475-8833fb925329'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Alexa.'),
  ('a678780a-f1fe-57d4-917b-d3ebe7f51b18'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: AI sẽ thay thế hoàn toàn con người trong mọi ngành nghề.'),
  ('51307676-5e53-5148-9808-a865676c9f7d'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Thấu hiểu cảm xúc sâu sắc của bệnh nhân.'),
  ('703fedd9-1643-5040-894f-65da1a1f95f1'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: <center>'),
  ('e948447f-9af1-5307-9f74-84a2f897fda0'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Read.'),
  ('dfd2ec99-96b7-5251-aeeb-5fdb892115bf'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Tư vấn cho khách hàng mua máy tính hay nâng cấp phần cứng, phần mềm.'),
  ('8da298bd-baee-51d6-bb69-f7a3611715b0'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Khả năng nhận thức.'),
  ('e790d18a-b97d-57e7-bc38-1d8127b8c279'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: <th> </th>'),
  ('baa51ebc-4e4c-5c68-9fe9-d390b2bda1da'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Định dạng “HTML” có cỡ chữ là 50px, màu đỏ, canh giữa.'),
  ('f74d4410-8818-5723-8ab2-57738ede0adc'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: 30'),
  ('0d2cce50-ca89-5887-b550-9352572f6be7'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Không cần phải di chuyển đến nơi gặp mặt.'),
  ('284775ca-5df9-5366-80aa-12a9cd6553f5'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: <p style="color: yellow; text-align: right;"> <b>Tốt nghiệp 2025</b></p>'),
  ('875d60fc-3f78-5d34-b5f0-f3dcc0aa9cb6'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Không phụ thuộc vào thời gian và không gian.'),
  ('a8e7c0b3-52c1-5210-8776-2a1cc4cea24b'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: <button type="submit">OK</button>'),
  ('151feafb-3638-5599-ba12-9302bac2640b'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: <ol> <li> Giải Nhất </li> <li> Giải Nhì </li> </ol>'),
  ('8d1fc467-6c8b-56cb-871a-3068f077e324'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Router.'),
  ('3c927783-955f-5c4c-8b7c-7a82fda9ec05'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Mạng diện rộng.'),
  ('70c8d4a8-9b40-59f9-89d6-9cf37dc40fc6'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Khoa học dữ liệu.'),
  ('b9f9b28d-ba25-5482-bedd-2435cfed6630'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Hỗ trợ người khuyết tật dễ dàng giao tiếp.'),
  ('c74a4716-9723-5d9a-8231-d093b573a3a8'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Chia sẻ tệp và thư mục với các quyền tuỳ chỉnh.'),
  ('a986ec34-75cb-5ba1-a009-756db93d6b5f'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Khắc phục lỗi, sửa chữa máy tính cho khách hàng.'),
  ('f2a0c3fd-314d-5ff9-b923-b67f9e46179e'::uuid, '{"a":true,"b":false,"c":true,"d":true}'::jsonb, 'a) Đúng. b) Sai. c) Đúng. d) Đúng.'),
  ('c88009b0-25da-5aac-a918-4f78f95ca492'::uuid, '{"a":true,"b":false,"c":true,"d":false}'::jsonb, 'a) Đúng. b) Sai. c) Đúng. d) Sai.'),
  ('86161997-21e3-5213-97c5-678a55902b4c'::uuid, '{"a":true,"b":true,"c":true,"d":true}'::jsonb, 'a) Đúng. b) Đúng. c) Đúng. d) Đúng.'),
  ('7bf22846-a124-582e-b2f6-707afccf27d1'::uuid, '{"a":true,"b":false,"c":false,"d":true}'::jsonb, 'a) Đúng. b) Sai. c) Sai. d) Đúng.'),
  ('b13932eb-c03d-59cb-bcb1-133fe6522728'::uuid, '{"a":true,"b":false,"c":false,"d":true}'::jsonb, 'a) Đúng. b) Sai. c) Sai. d) Đúng.')
) AS v(question_id, correct_answer, explanation_md)
JOIN public.questions q ON q.id = v.question_id
ON CONFLICT (question_id) DO NOTHING;

-- Batch 8 (47 câu)
INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
SELECT v.id, t.id, NULL, v.question_type, v.cognitive_level, v.track, v.content_md, v.options, false, true, false
FROM (VALUES
  ('5ccb8ccd-f20c-55ec-83be-f860d57016a8'::uuid, '11-F-ICT', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'ict'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Sóc Trăng (mã 8021)

Chính quyền địa phương muốn quản lý số lượng du khách trong nước và quốc tế đến tham quan các danh lam thắng cảnh trong khu vực. Họ xây dựng một cơ sở dữ liệu gồm 3 bảng với cấu trúc như sau:

• DUKHACH (MaDK, TenDK, QuocTich, SDT) lưu thông tin du khách: mã du khách, tên du khách, quốc tịch, số điện thoại.

• DIADIEM (MaDD, TenDD, DiaChi, MoTa) lưu thông tin các danh lam thắng cảnh: mã địa điểm, tên địa điểm, địa chỉ và mô tả.

• PHIEUTHAMQUAN (MaPTQ, MaDD, MaDK, NgayThamQuan, SoTien, HuongDanVien) lưu thông tin về mỗi lượt tham quan: mã phiếu tham quan, mã địa điểm, mã du khách, ngày tham quan, số tiền đã trả, hướng dẫn viên đi kèm. Một cán bộ phụ trách sử dụng phần mềm để khai thác cơ sở dữ liệu trên và đưa ra các nhận xét sau:', '[{"key":"a","text":"MaDD ở bảng PHIEUTHAMQUAN có thể được chọn làm khóa chính."},{"key":"b","text":"Bảng DIADIEM và PHIEUTHAMQUAN có quan hệ một-nhiều (1-N) vì một địa điểm có thể được nhiều du khách đến tham quan."},{"key":"c","text":"Khi xóa một phiếu tham quan thì dữ liệu ở bảng DIADIEM và bảng PHIEUTHAMQUAN bị thay đổi do cả hai bảng đều cùng chứa dữ liệu MaDD."},{"key":"d","text":"Nên sử dụng Excel để tạo và quản lý cơ sở dữ liệu này với mỗi trang tính là 1 bảng, vì nó đơn giản và hiệu quả hơn các hệ quản trị cơ sở dữ liệu phức tạp khác."}]'::jsonb),
  ('77efa8d5-b919-5771-975c-829bc6db3c85'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Lâm Đồng

Đoạn mã html nào sau đây được sử dụng để chèn một bức ảnh có tên Anh.jpg trong cùng thư mục vào trang Web của lớp 12A ?', '[{"key":"A","text":"<scr img=\"Anh.jpg\" alt=\"Hình ảnh 12A\">"},{"key":"B","text":"<img src= Anh.jpg alt= Hình ảnh 12A>"},{"key":"C","text":"<scr Anh.jpg alt=\"Hình ảnh 12A \">"},{"key":"D","text":"<img src=\"Anh.jpg\" alt=\"Hình ảnh 12A\">"}]'::jsonb),
  ('f29ee07f-c6ae-5cb7-9611-dbdb5ac8e914'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Lâm Đồng

Trong CSS, thuộc tính nào sau đây được sử dụng để thiết lập màu nền cho một phần tử HTML?', '[{"key":"A","text":"color-background"},{"key":"B","text":"background"},{"key":"C","text":"background-color"},{"key":"D","text":"background-clr"}]'::jsonb),
  ('577d00db-60d0-5d72-bbab-abd6607dfa13'::uuid, '12-B', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Lâm Đồng

Thiết bị nào sau đây giúp kết nối các thiết bị tạo thành mạng hình sao?', '[{"key":"A","text":"Switch."},{"key":"B","text":"Laptop."},{"key":"C","text":"Máy chủ."},{"key":"D","text":"Modem."}]'::jsonb),
  ('c1bd089f-4431-56f9-be85-ab74e67fbeb3'::uuid, '12-D', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Lâm Đồng

Trong một diễn đàn trực tuyến, bạn thấy một bình luận có nội dung xúc phạm người khác. Phương án nào sau đây là ứng xử phù hợp trong tình huống này?', '[{"key":"A","text":"Phản bác bằng một bình luận xúc phạm để bảo vệ người bị hại."},{"key":"B","text":"Bỏ qua và tiếp tục tham gia diễn đàn như bình thường."},{"key":"C","text":"Chia sẻ bình luận này trên các nền tảng khác để cảnh báo mọi người."},{"key":"D","text":"Báo cáo bình luận đó cho quản trị viên diễn đàn."}]'::jsonb),
  ('0d5c3276-de58-5083-8e7e-f5a82531772b'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Lâm Đồng

Trong HTML, thẻ nào sau đây được sử dụng để chèn một tệp âm thanh vào trang web?', '[{"key":"A","text":"<sound>"},{"key":"B","text":"<music>"},{"key":"C","text":"<audio>"},{"key":"D","text":"<voice>"}]'::jsonb),
  ('9f232875-a930-560b-b485-349a8c47eeb7'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Lâm Đồng

Phương án nào dưới đây liệt kê hai phân loại chính của Trí tuệ nhân tạo?', '[{"key":"A","text":"AI Tổng quát và AI Tự học."},{"key":"B","text":"AI Tổng quát và AI Siêu thông minh."},{"key":"C","text":"AI Hẹp và AI Tổng quát."},{"key":"D","text":"AI Hẹp và AI Siêu thông minh."}]'::jsonb),
  ('c0d15bbd-d2e8-59e4-8cd1-a7bf070d4cd6'::uuid, '12-D', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Lâm Đồng

Trong giao tiếp trực tuyến, phương án nào sau đây là một ưu điểm nổi bật so với giao tiếp trực tiếp?', '[{"key":"A","text":"Luôn đảm bảo thông tin chính xác."},{"key":"B","text":"Kết nối được mọi lúc, mọi nơi."},{"key":"C","text":"Giúp truyền đạt cảm xúc tự nhiên hơn."},{"key":"D","text":"Không cần chú ý cách diễn đạt."}]'::jsonb),
  ('c94493ff-0ee6-5c71-b3f8-96735f822531'::uuid, '12-B', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Lâm Đồng

Trong phòng thực hành Tin học, tất cả học sinh có thể truy cập vào và sao chép các tệp tin từ thư mục dữ liệu chung được đặt trên máy giáo viên. Có thể thực hiện được việc đó là nhờ vào chức năng nào sau đây của hệ điều hành?', '[{"key":"A","text":"Bảo mật dữ liệu."},{"key":"B","text":"Quản lý tệp tin."},{"key":"C","text":"Quản lý người dùng."},{"key":"D","text":"Chia sẻ tệp và thư mục."}]'::jsonb),
  ('6ee10df3-ee41-5ee8-acd7-e08f79a73a41'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Lâm Đồng

Mã lệnh CSS nào sau đây định dạng tất cả các đoạn văn hiển thị trên trang web được thụt lề 10px và in nghiêng?', '[{"key":"A","text":"p {text-left: 10px; font-weight: italic;}"},{"key":"B","text":"p.* {text-left: 10px; font-weight: \"italic\";}"},{"key":"C","text":".p {text-indent: 10px; font-style: \"italic\";}"},{"key":"D","text":"p {text-indent: 10px; font-style: italic;}"}]'::jsonb),
  ('41a9fa1d-45ec-5127-beb1-6eded2559361'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát chất lượng lớp 12 – Sở GD&ĐT Ninh Bình

Thuộc tính CSS nào sau đây được sử dụng để tạo một khoảng cách giữa nội dung và viền của một phần tử?', '[{"key":"A","text":"height"},{"key":"B","text":"border."},{"key":"C","text":"padding."},{"key":"D","text":"margin."}]'::jsonb),
  ('b7ff507f-6521-5935-a4e5-992db52b8b7f'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát chất lượng lớp 12 – Sở GD&ĐT Ninh Bình

Phẩm chất hoặc năng lực nào sau đây là cần thiết nhất đối với người theo đuổi ngành CNTT?', '[{"key":"A","text":"Sự kiên trì và khả năng chịu áp lực khi làm việc độc lập trong thời gian dài."},{"key":"B","text":"Khả năng làm việc nhóm linh hoạt và thích nghi nhanh với môi trường công sở."},{"key":"C","text":"Tư duy logic và khả năng giải quyết vấn đề."},{"key":"D","text":"Kĩ năng trình bày và diễn đạt ý tưởng một cách sáng tạo, thu hút."}]'::jsonb),
  ('4f5293bf-01fb-5a09-9824-c3a623328a09'::uuid, '12-G', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát chất lượng lớp 12 – Sở GD&ĐT Ninh Bình

Trong vai trò của một Quản trị hệ thống, yếu tố nào có mức độ quan trọng thấp hơn so với các yếu tố còn lại?', '[{"key":"A","text":"Kĩ năng lập trình ứng dụng."},{"key":"B","text":"Kĩ năng giao tiếp và hỗ trợ người dùng."},{"key":"C","text":"Hiểu biết về các quy định pháp luật liên quan đến bản quyền và sở hữu trí tuệ."},{"key":"D","text":"Những quy định của pháp luật liên quan đến an toàn thông tin."}]'::jsonb),
  ('f89e43d7-6a45-5f37-b10f-c396538da4b3'::uuid, '11-F', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát chất lượng lớp 12 – Sở GD&ĐT Ninh Bình

Để hỗ trợ việc quản lý kinh doanh khách sạn MÂY hotel, khách sạn đã xây dựng một cơ sở dữ liệu gồm 3 bảng như sau:

Khach_hang (MaKH, Hoten, Gioitinh, Diachi) lưu thông tin: khách hàng. Phong (Maphong, Giaphong) lưu thông tin: phòng. Phong_Dang_Ky (Maphong, MAKH, Ngayden, Ngaydi) lưu thông tin: đăng kí phòng. Một khách hàng có thể thuê nhiều phòng và một phòng có thể có nhiều khách cùng thuê. Khi tìm hiểu về cơ sở dữ liệu trên, một số học sinh đưa ra các ý nhận xét sau:', '[{"key":"a","text":"Lệnh\n\n```sql\nSELECT Khach_hang.Hoten, Khach_hang.Gioitinh, Khach_hang.Diachi\nFROM Khach_hang\nINNER JOIN Phong_Dang_Ky ON Khach_hang.MaKH = Phong_Dang_Ky.MaKH\nWHERE Giaphong = 150000;\n```\n\nliệt kê các thông tin họ tên, giới tính và địa chỉ của những khách hàng thuê phòng có mức giá 150000đ."},{"key":"b","text":"Bộ ba thuộc tính Maphong, MaKH, Ngayden được sử dụng làm ràng buộc khóa chính của bảng Phong_Dang_Ky."},{"key":"c","text":"Khi nhập dữ liệu cho bảng Phong, dữ liệu của trường Maphong có thể giống nhau."},{"key":"d","text":"MaKH, Hoten là khóa chính của bảng Khach_hang."}]'::jsonb),
  ('7f82aea6-93cd-5c0f-837f-1480b9afbcdf'::uuid, '12-F', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát chất lượng lớp 12 – Sở GD&ĐT Ninh Bình

Lớp 12A muốn thiết kế một trang web báo tường điện tử để chào mừng ngày 26/3, với các bài viết, hình ảnh và các bài thơ do học sinh sáng tác về hoạt động Đoàn. Nhóm thiết kế web chia công việc như sau:

• Nam tạo phần khung trang web bằng HTML.

• Linh trang trí bố cục, màu sắc, kiểu chữ bằng CSS.

• An thêm hiệu ứng động khi di chuột vào ảnh hoặc tiêu đề.

• Minh kiểm tra và tối ưu trang web trên cả máy tính và điện thoại. Trong quá trình làm việc, nhóm gặp một số vấn đề cần giải quyết. Hãy cho biết nhận định sau là Đúng hay Sai:', '[{"key":"a","text":"Linh có thể sử dụng Thuộc tính CSS font-color: red; để đổi màu chữ tiêu đề thành màu đỏ."},{"key":"b","text":"Nam sử dụng thẻ <head> trong HTML để tạo phần đầu trang hiển thị tiêu đề báo tường."},{"key":"c","text":"Khi muốn nhúng ảnh lên trang chủ, bạn có thể tải ảnh về máy tính và sử dụng thẻ <img> để chèn vào."},{"key":"d","text":"Khi dùng liên kết tương đối href=\"trang1.html\" cho menu, nếu di chuyển file trang1.html vào thư mục con, liên kết sẽ tự động cập nhật thành href=\"subfolder/trang1.html."}]'::jsonb),
  ('075a7327-3112-5a27-8c7b-6087b1262eef'::uuid, '12-D', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát chất lượng HK II (2024–2025) – Sở GD&ĐT Nam Định

Phương án nào sau đây phản ánh rủi ro khi giao tiếp qua mạng xã hội?', '[{"key":"A","text":"Phát triển khả năng sử dụng các biểu tượng cảm xúc mới."},{"key":"B","text":"Tạo động lực học tập từ những tấm gương nổi bật."},{"key":"C","text":"Gặp nhiều người thân quen và mở rộng thêm mối quan hệ."},{"key":"D","text":"Nhận thông tin sai lệch do thiếu kiểm chứng nội dung."}]'::jsonb),
  ('7a07bbea-aa63-55ad-9e99-d173575aae13'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát chất lượng HK II (2024–2025) – Sở GD&ĐT Nam Định

Khả năng học của trí tuệ nhân tạo (AI) chủ yếu liên quan đến lĩnh vực nào dưới đây?', '[{"key":"A","text":"Thực hiện quy tắc cố định do con người lập trình."},{"key":"B","text":"Trình diễn nghệ thuật theo kịch bản cố định."},{"key":"C","text":"Phân tích dữ liệu để cải thiện nâng cao hiệu quả."},{"key":"D","text":"Điều khiển máy móc thiết bị thủ công bằng tay."}]'::jsonb),
  ('beb5cd95-50ce-574f-9395-ee5b9ff0de5d'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát chất lượng HK II (2024–2025) – Sở GD&ĐT Nam Định

Câu lệnh HTML nào sau đây dùng để tạo mẫu biểu có nút gửi thông tin?', '[{"key":"A","text":"<form><input type=\"submit\" /></form>"},{"key":"B","text":"<submit></submit><form></form>"},{"key":"C","text":"<input type=\"form\"></input><send />"},{"key":"D","text":"<button type=\"input\"></button></form>"}]'::jsonb),
  ('50b91d71-f715-5cf6-a4bc-a7fe1fb30287'::uuid, '12-D', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát chất lượng HK II (2024–2025) – Sở GD&ĐT Nam Định

Tình huống xảy ra trong nhóm zalo của lớp: Khi lớp trưởng nhắc nộp bài kiểm tra trên nhóm lớp, Minh liền bình luận mỉa mai. “Làm như cô giáo trả lương cho cậu vậy á!”. Phương án nào sau đây là cách bạn nên xử lý phù hợp với ứng xử nhân văn trong giao tiếp trên không gian mạng nhất trong tình huống này?', '[{"key":"A","text":"Rời khỏi nhóm lớp để tránh những xung đột không đáng có."},{"key":"B","text":"Góp ý nhẹ nhàng và nhắc Minh nên tôn trọng người khác."},{"key":"C","text":"Bỏ qua vì chuyện nhỏ, không cần quan tâm đến lời Minh nói."},{"key":"D","text":"Đáp trả lại Minh bằng lời lẽ gay gắt để bảo vệ lớp trưởng."}]'::jsonb),
  ('a51fdd0b-75df-51e1-9210-24e5e9e376df'::uuid, '12-A', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát chất lượng HK II (2024–2025) – Sở GD&ĐT Nam Định

Phương án nào sau đây thể hiện những lĩnh vực đang có sự phát triển đột phá nhờ những thành tựu hiện tại và tiềm năng lớn của AI?', '[{"key":"A","text":"Bảo tồn thủ công mỹ nghệ dân gian hóa không có số hóa."},{"key":"B","text":"Sản xuất dệt may truyền thống bằng phương pháp thủ công."},{"key":"C","text":"Duy trì biểu diễn sân khấu không sử dụng công nghệ số."},{"key":"D","text":"Phát triển nông nghiệp công nghệ cao và giao thông đô thị."}]'::jsonb),
  ('4772884d-167e-5ee1-920d-b5e322e6e56f'::uuid, '12-G', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát chất lượng HK II (2024–2025) – Sở GD&ĐT Nam Định

Phương án nào sau đây là một yêu cầu cần có để làm nghề quản trị cơ sở dữ liệu?', '[{"key":"A","text":"Có khả năng thiết kế đồ họa bằng phần mềm 3D chuyên sâu."},{"key":"B","text":"Hiểu biết về cấu trúc dữ liệu và kỹ năng phân tích hệ thống."},{"key":"C","text":"Biết cách viết kịch bản và dựng video cho truyền thông."},{"key":"D","text":"Khả năng nói lưu loát và kỹ năng thuyết trình nổi bật."}]'::jsonb),
  ('e5efa6a6-241c-5d7b-b0f7-394905d7a4b2'::uuid, '12-G', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát chất lượng HK II (2024–2025) – Sở GD&ĐT Nam Định

Phương án nào sau đây giúp bạn học sinh lớp 12 chọn đúng ngành học phù hợp năng lực?', '[{"key":"A","text":"Đánh giá năng lực bản thân, thị trường việc làm, điểm chuẩn."},{"key":"B","text":"Chọn ngành theo bạn bè để dễ học nhóm và cùng thi đại học."},{"key":"C","text":"Xem điểm chuẩn và chọn ngành có điểm thấp để dễ đậu."},{"key":"D","text":"Chọn ngành học theo xu hướng mà không quan tâm sở thích."}]'::jsonb),
  ('85cebdbc-f282-5b75-b837-734e09b9a32e'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát chất lượng HK II (2024–2025) – Sở GD&ĐT Nam Định

Giả sử bạn muốn chèn một video vào trang web của mình. Tệp video có tên là "kyyeu.mp4", nằm trong thư mục "totnghiep".', '[{"key":"A","text":"<video src=\"kyyeu.mp4\" autoplay>< totnghiep/video>"},{"key":"B","text":"<video src=\"totnghiep/kyyeu.mp4\" controls></video>"},{"key":"C","text":"<video src=\"totnghiep/kyyeu.mp4\" muted></video>"},{"key":"D","text":"<video src=\"totnghiep/kyyeu.mp4\" autoplay></video>"}]'::jsonb),
  ('b507a0ec-6d3e-536b-b3da-481d989b4a3d'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát chất lượng HK II (2024–2025) – Sở GD&ĐT Nam Định

Câu lệnh HTML nào dưới đây dùng để tạo một liên kết dẫn đến một trang web khác (giả sử đường dẫn hợp lệ)?', '[{"key":"A","text":"<a src=\"link\">Nhấn vào đây</a>"},{"key":"B","text":"<url src=\"link\">Mở liên kết</url>"},{"key":"C","text":"<a href=\"link\">Nhấn vào đây</a>"},{"key":"D","text":"<link href=\"link\">Liên kết</link>"}]'::jsonb),
  ('8f28ec3a-b286-576c-9d6e-eeb882c61f46'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát chất lượng HK II (2024–2025) – Sở GD&ĐT Nam Định

Đoạn văn bản được đặt trong cặp thẻ HTML nào dưới đây?', '[{"key":"A","text":"<p>…</p>"},{"key":"B","text":"<span>…</span>"},{"key":"C","text":"<div>…</div>"},{"key":"D","text":"<br>…</br>"}]'::jsonb),
  ('d8a96a9a-79e5-556d-a364-8ef89d948dfb'::uuid, '12-G', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát chất lượng HK II (2024–2025) – Sở GD&ĐT Nam Định

Phương án nào sau đây là ngành học phù hợp để theo đuổi nghề quản trị cơ sở dữ liệu?', '[{"key":"A","text":"Công nghệ thông tin với định hướng quản trị hệ thống."},{"key":"B","text":"Khoa học giáo dục với định hướng tâm lý học đường."},{"key":"C","text":"Truyền thông đa phương tiện trong lĩnh vực giải trí số."},{"key":"D","text":"Ngôn ngữ học với định hướng biên phiên dịch ứng dụng."}]'::jsonb),
  ('fbecab6c-3fb4-5645-8d1b-a1db98182e83'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát chất lượng HK II (2024–2025) – Sở GD&ĐT Nam Định

Phần mềm nào dưới đây sử dụng trí tuệ nhân tạo (AI) để học ngôn ngữ và dịch theo ngữ cảnh?', '[{"key":"A","text":"Adobe Photoshop."},{"key":"B","text":"Microsoft Word."},{"key":"C","text":"WinRAR."},{"key":"D","text":"Google Translate."}]'::jsonb),
  ('a888313e-3840-5c8f-8f23-55623a60f7e9'::uuid, '12-D', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát chất lượng HK II (2024–2025) – Sở GD&ĐT Nam Định

Phương án nào sau đây là ưu điểm của giao tiếp trong thế giới ảo?', '[{"key":"A","text":"Bảo mật tuyệt đối mọi thông tin cá nhân được chia sẻ."},{"key":"B","text":"Kết nối nhanh chóng với nhiều người ở mọi nơi."},{"key":"C","text":"Giảm thiểu hoàn toàn các hiểu lầm khi trò chuyện."},{"key":"D","text":"Tạo ra cảm xúc trực tiếp trong mọi cuộc hội thoại."}]'::jsonb),
  ('72ec77d6-d8ab-5b32-a82d-abdabcfb1e34'::uuid, '12-G', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát chất lượng HK II (2024–2025) – Sở GD&ĐT Nam Định

Phương án nào sau đây thể hiện kỹ năng sử dụng truyền thông số trong hướng nghiệp?', '[{"key":"A","text":"Tranh luận tiêu cực với người khác về ngành nghề mình chọn."},{"key":"B","text":"Chia sẻ thông tin nghề nghiệp bổ ích và hỏi ý kiến từ bạn bè."},{"key":"C","text":"Gửi bài viết quảng cáo ngẫu nhiên đến nhiều nhóm chat."},{"key":"D","text":"Sao chép thông tin nghề nghiệp mà không ghi rõ nguồn trích."}]'::jsonb),
  ('bfb48340-5ec7-5044-afa2-768d33647104'::uuid, '12-G', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát chất lượng HK II (2024–2025) – Sở GD&ĐT Nam Định

Phương án nào sau đây mô tả đúng về nhu cầu nhân lực cho nghề quản trị cơ sở dữ liệu hiện nay?', '[{"key":"A","text":"Tăng cao vì dữ liệu đóng vai trò then chốt trong chuyển đổi số."},{"key":"B","text":"Giảm sút do các phần mềm tự động hóa hoàn toàn công việc."},{"key":"C","text":"Ít biến động vì dữ liệu không còn vai trò quan trọng trong kinh tế."},{"key":"D","text":"Ổn định nhưng chỉ tập trung ở lĩnh vực giáo dục và y tế."}]'::jsonb),
  ('bd0d5958-7e9d-5e19-95bc-4982b1b5da00'::uuid, '12-A', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát chất lượng HK II (2024–2025) – Sở GD&ĐT Nam Định

Phương án nào sau đây là một cảnh báo phổ biến về AI trong tương lai?', '[{"key":"A","text":"Mất tín hiệu trong điều kiện thời tiết xấu."},{"key":"B","text":"Dùng nguồn điện mạnh để duy trì hoạt động."},{"key":"C","text":"Làm tăng giá thành sản phẩm tiêu dùng."},{"key":"D","text":"Vượt khỏi tầm kiểm soát của con người."}]'::jsonb),
  ('2951e061-6cd4-5e8a-8a1c-d3ed80b36ddd'::uuid, '12-G', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát chất lượng HK II (2024–2025) – Sở GD&ĐT Nam Định

Phương án nào sau đây thể hiện một công việc chính của nghề quản trị cơ sở dữ liệu.', '[{"key":"A","text":"Quản lý, bảo trì và tối ưu hệ thống dữ liệu của tổ chức."},{"key":"B","text":"Thiết kế poster quảng cáo cho sản phẩm doanh nghiệp."},{"key":"C","text":"Chỉnh sửa ảnh, video theo yêu cầu truyền thông số."},{"key":"D","text":"Tư vấn trực tuyến các phần mềm tin học văn phòng."}]'::jsonb),
  ('c345ab84-29bb-5a5d-b67a-0df85d245fcd'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát chất lượng HK II (2024–2025) – Sở GD&ĐT Nam Định

Phương án nào sau đây là cấu trúc hợp lệ của một trang HTML?', '[{"key":"A","text":"<html> <head>…</head> <body>…</body> </html>"},{"key":"B","text":"<head>…</head> <html> <body>…</body></html>"},{"key":"C","text":"<body> <html>… </body> </html> <head>… </head>"},{"key":"D","text":"<html> <head>…</head> </html> <body>…</body>"}]'::jsonb),
  ('4e84f576-cd81-546b-be41-4e8ec902d17f'::uuid, '12-F', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát chất lượng HK II (2024–2025) – Sở GD&ĐT Nam Định

Cho đoạn mã HTML sau:

```html
<span style="color: red; font-weight: bold;">TỈNH NAM ĐỊNH</span>
```

Phương án nào dưới đây thể hiện đúng ý nghĩa của dòng lệnh trên?', '[{"key":"A","text":"Hiển thị dòng chữ “TỈNH NAM ĐỊNH” với màu chữ đỏ và kiểu chữ in đậm."},{"key":"B","text":"Hiển thị chữ “TỈNH NAM ĐỊNH” màu đỏ và nghiêng trong một tiêu đề lớn."},{"key":"C","text":"Tạo một liên kết đến trang khác với chữ “TỈNH NAM ĐỊNH” màu đỏ."},{"key":"D","text":"Chèn hình ảnh có chú thích là “TỈNH NAM ĐỊNH” với màu nền đỏ."}]'::jsonb),
  ('799b371b-763f-5e4c-b9ac-8d2cd6ef0d9f'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát chất lượng HK II (2024–2025) – Sở GD&ĐT Nam Định

Tiêu đề cấp một được đặt trong cặp thẻ HTML nào dưới đây?', '[{"key":"A","text":"<p>…</p>"},{"key":"B","text":"<head>…</head>"},{"key":"C","text":"<h1>…</h1>"},{"key":"D","text":"<title>…</title>"}]'::jsonb),
  ('aa31006d-c179-501d-996c-b0b9fa8453ce'::uuid, '12-B', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát chất lượng HK II (2024–2025) – Sở GD&ĐT Nam Định

Không chỉ có máy tính PC và máy in mà còn nhiều thiết bị số với những chức năng khác nhau cũng được kết nối mạng. Smartphone giúp chúng ta truy cập mạng Internet mọi lúc mọi nơi. Internet of Things (IoT) trang bị cảm biến (sensor) và năng lực trí tuệ nhân tạo (AI) cho những đồ vật thông thường xung quanh chúng ta, biến chúng thành những thiết bị thông minh có khả năng kết nối với nhau qua mạng Internet để tạo thành một hệ thống thống nhất và tự động. Sau khi đọc nhận xét trên, một số bạn đã đưa ra các phát biểu:', '[{"key":"a","text":"Mạng máy tính chỉ bao gồm các máy tính được kết nối với nhau."},{"key":"b","text":"Mạng máy tính giúp các máy tính có thể trao đổi dữ liệu và dùng chung tài nguyên."},{"key":"c","text":"IoT là hệ thống bao gồm các đồ vật được trang bị sensor và năng lực tự hoạt động, có thể được kết nối với nhau qua mạng hoặc không."},{"key":"d","text":"Trong một buổi học trực tuyến quan trọng tại nhà, một học sinh sử dụng smartphone đã đăng kí sử dụng 4G/5G để tham gia. Nếu mạng Wi-Fi gặp sự cố, smartphone của học sinh này sẽ tự động chuyển sang sử dụng dữ liệu di động (4G/5G) để duy trì kết nối Internet, đảm bảo không bị gián đoạn buổi học."}]'::jsonb),
  ('5d3cddca-c5fc-5000-bf09-fb0790f79b3d'::uuid, '12-F', 'true_false_group'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát chất lượng HK II (2024–2025) – Sở GD&ĐT Nam Định

Các bạn trong câu lạc bộ Tin học của trường đang cùng nhau thực hiện một dự án xây dựng trang web giới thiệu về các hoạt động, thành viên và thông tin liên lạc của câu lạc bộ. Trong quá trình làm việc, các bạn đã thảo luận về các thẻ HTML và cách định dạng trang web bằng CSS. Một số ý kiến đã được đưa ra như sau:', '[{"key":"a","text":"Bạn An nói rằng để tạo ra phần khung sườn cơ bản cho trang web, ví dụ như xác định đâu là phần tiêu đề, đâu là phần nội dung chính và đâu là phần chân trang thì chúng ta sẽ sử dụng ngôn ngữ CSS để thực hiện việc này."},{"key":"b","text":"Bạn Bình thắc mắc về cách tạo một nút hình ảnh trên trang web mà khi nhấp vào hình ảnh đó, người dùng sẽ được dẫn đến trang Facebook của câu lạc bộ. Bạn ấy cho rằng thẻ <img> là thẻ phù hợp để tạo liên kết này."},{"key":"c","text":"Để đảm bảo tất cả các thẻ tiêu đề cấp độ 2 (<h2>) trên toàn bộ website có màu xanh lam một cách dễ dàng quản lý và nhất quán, nên định nghĩa thuộc tính màu sắc cho thẻ h2 trong một tệp CSS riêng biệt và liên kết tệp CSS đó với tất cả các trang HTML của website."},{"key":"d","text":"Bạn Dung muốn tạo một nút \"Tham gia ngay\" trên trang chủ của câu lạc bộ. Khi thành viên mới tiềm năng nhấp vào nút này, họ sẽ được chuyển đến trang \"Đăng ký thành viên\" để điền thông tin. Bạn ấy đã tìm hiểu và cho rằng cần sử dụng thẻ HTML <a> và thuộc tính href để tạo liên kết này."}]'::jsonb),
  ('95eeb58e-300b-5521-bcb7-0f575b080ba0'::uuid, '12-F-CS', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'cs'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát chất lượng HK II (2024–2025) – Sở GD&ĐT Nam Định

Các bạn trong câu lạc bộ Tin học của trường đang cùng nhau thực hiện một dự án xây dựng một ứng dụng học máy để nhận diện chữ viết tiếng Việt, đầu vào là tệp ảnh văn bản, đầu ra là tệp Word, các kí tự xuất hiện trong tệp ảnh đầu vào sẽ được ứng dụng chuyển thành mã Unicode của kí tự đó trong tệp Word. Theo hướng dẫn, ứng dụng sử dụng mô hình học máy nhận diện ảnh kí tự và có thể được huấn luyện lại mô hình trên tập dữ liệu mới do người dùng đưa vào. Với vấn đề nêu trên, một số bạn học sinh trong nhóm đưa ra các ý kiến sau:', '[{"key":"a","text":"Ứng dụng không cần tập dữ liệu huấn luyện mà vẫn có thể học và nhận diện được chữ viết."},{"key":"b","text":"Nếu tập dữ liệu huấn luyện chỉ có chữ cái tiếng Anh, ứng dụng vẫn có thể nhận diện chính xác toàn bộ chữ viết tiếng Việt."},{"key":"c","text":"Ứng dụng có thể nhận diện được hình ảnh văn bản tiếng Việt, tập dữ liệu huấn luyện là tập các ảnh kí tự tiếng Việt có nhãn là mã unicode của kí tự đó."},{"key":"d","text":"Mã Unicode được ứng dụng sử dụng để biểu diễn các kí tự trong tệp Word đầu ra."}]'::jsonb),
  ('2217df71-d559-58c7-8329-a07df101b167'::uuid, '12-B', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát chất lượng HK II (2024–2025) – Sở GD&ĐT Nam Định

Một trường phổ thông đang xây dựng hệ thống mạng LAN để phục vụ cho việc học tập và quản lý. Trong quá trình thiết kế và lắp đặt mạng, các kỹ thuật viên và học sinh đã thảo luận về các thiết bị và công nghệ mạng khác nhau. Xét các phát biểu sau:', '[{"key":"a","text":"Thiết bị Switch sử dụng địa chỉ MAC để chuyển tiếp dữ liệu giữa các thiết bị trong cùng một mạng LAN."},{"key":"b","text":"Cáp quang sử dụng tín hiệu ánh sáng để truyền dữ liệu và có tốc độ truyền tải dữ liệu chậm hơn so với cáp đồng trục."},{"key":"c","text":"Router là thiết bị cần thiết để kết nối các mạng LAN với nhau và kết nối mạng LAN với Internet."},{"key":"d","text":"Trường phổ thông muốn triển khai mạng Wi-Fi để học sinh và giáo viên sử dụng laptop và smartphone. Để kết nối các thiết bị không dây như laptop và smartphone vào mạng LAN của trường học, cần sử dụng thiết bị Access Point (AP)."}]'::jsonb),
  ('c740c55f-e42c-5e1a-b7fe-fb9c695ff58a'::uuid, '12-F-ICT', 'true_false_group'::public.question_type, 'van_dung'::public.cognitive_level, 'ict'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát chất lượng HK II (2024–2025) – Sở GD&ĐT Nam Định

Một giáo viên muốn tạo trang web cung cấp tài liệu cho học sinh tự học môn Tin học. Trang web sẽ bao gồm ba trang chính là Giới thiệu, Tài liệu và Liên hệ. Giáo viên cần tạo phần đầu trang cho tất cả các trang của website có thanh điều hướng (Menu), trong đó mỗi mục liên kết tới một trang web trong website. Với tính huống trên, một số bạn đã đưa ra các phát biểu dưới đây:', '[{"key":"a","text":"Website sẽ bao gồm 3 tệp tin có phần mở rộng là .html"},{"key":"b","text":"Thanh điều hướng có 3 mục có tên Giới thiệu, Tài liệu và Liên hệ."},{"key":"c","text":"Thanh điều hướng luôn cố định ở phía góc trên bên phải của phần đầu trang."},{"key":"d","text":"Khi thay đổi tên trang Liên hệ thành Thông tin, mục Liên hệ trên thanh điều hướng cũng đổi tên thành Thông tin."}]'::jsonb),
  ('b2f2080d-a16c-5b1e-ac63-82edd7be30c3'::uuid, '12-B', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát chất lượng HK II (2024–2025) – Sở GD&ĐT Nam Định

Trong một buổi học thực hành về kết nối các thiết bị số tại trường, các bạn học sinh đang tìm hiểu cách kết nối các thiết bị thông minh trong gia đình với máy tính hoặc điện thoại thông minh, bằng kết nối Wi-Fi Direct (Wi-Fi Direct là một công nghệ cho phép kết nối trực tiếp giữa hai thiết bị với nhau qua Wi- Fi, không cần dùng đến mạng Wi-Fi, modem hay router…). Một bạn có ý kiến như sau:', '[{"key":"a","text":"Để kết nối máy tính sử dụng hệ điều hành Windows với TV thông minh qua Wi-Fi Direct, hai thiết bị có thể kết nối trực tiếp với nhau mà không cần cùng mạng Wi-Fi, miễn là cả hai đều hỗ trợ Wi-Fi Direct."},{"key":"b","text":"Khi truyền tệp tin dung lượng lớn (ví dụ: một bộ phim HD ~2-5 GB) từ máy tính sang TV thông minh, kết nối Bluetooth thường sẽ cho tốc độ truyền nhanh hơn và ổn định hơn so với kết nối Wi-Fi."},{"key":"c","text":"Các ứng dụng quản lý thiết bị không dây trên điện thoại thông minh thường cho phép người dùng xem thông tin về các thiết bị đã kết nối và có thể hỗ trợ việc truyền tải dữ liệu giữa điện thoại và các thiết bị đó."},{"key":"d","text":"Bạn An muốn điều khiển đèn thông minh bằng điện thoại. Để làm được điều này, điện thoại cần cài ứng dụng điều khiển và cả hai thiết bị phải kết nối cùng mạng Wi-Fi hoặc có Internet nếu đèn hỗ trợ điều khiển từ xa."}]'::jsonb),
  ('b55f1377-38b4-5a28-ac92-cedffafac1ef'::uuid, '12-G', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Hà Tĩnh

Ngành nghề nào sau đây chuyên về phát triển phần mềm và ứng dụng?', '[{"key":"A","text":"Kỹ sư bảo mật."},{"key":"B","text":"Kỹ sư phần cứng."},{"key":"C","text":"Lập trình viên."},{"key":"D","text":"Quản trị mạng."}]'::jsonb),
  ('a658ecea-ed14-53e3-898b-d78be9670d43'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Hà Tĩnh

Phương án nào sau đây chỉ ra vai trò của giá trị "banner" khi được gán cho thuộc tính alt trong đoạn

```html
mã HTML sau: <img src ="banner.jpg" alt="banner" width="1920" height ="600">?
```', '[{"key":"A","text":"Chú thích hiển thị phía dưới hình ảnh."},{"key":"B","text":"Vị trí của tệp hình ảnh trên máy chủ."},{"key":"C","text":"Tên của hình ảnh được hiển thị trên trang web."},{"key":"D","text":"Văn bản thay thế sẽ hiển thị nếu hình ảnh không tải được."}]'::jsonb),
  ('f9ee7617-c6a1-50af-95f1-9bc2adc6db90'::uuid, '12-D', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Hà Tĩnh

Khi tham gia một nhóm thảo luận trực tuyến, bạn nhận thấy một thành viên trong nhóm đăng tải những thông tin sai lệch và có xu hướng làm tổn thương người khác. Hãy cho biết hành động nhân văn và phù hợp nhất trong tình huống này?', '[{"key":"A","text":"Lên tiếng trực tiếp và yêu cầu thành viên đó sửa chữa thông tin sai lệch một cách lịch sự."},{"key":"B","text":"Công khai chỉ trích thành viên đó ngay lập tức để tránh ảnh hưởng xấu."},{"key":"C","text":"Lặng lẽ bỏ qua, không có ý kiến và không làm gì cả."},{"key":"D","text":"Tham gia vào cuộc tranh cãi để thể hiện quan điểm của mình."}]'::jsonb),
  ('31f67060-d3b5-51a6-b341-88547f6ad79b'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Hà Tĩnh

Phương án nào sau đây chỉ ra đúng cú pháp để viết một chú thích trong tệp HTML?', '[{"key":"A","text":"{…chú thích…}"},{"key":"B","text":"!-- chú thích --!"},{"key":"C","text":"// chú thích"},{"key":"D","text":"<!-- chú thích -->"}]'::jsonb),
  ('80667722-7dbc-50ae-a856-83d35bff701b'::uuid, '12-F-CS', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'cs'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Hà Tĩnh

Khi tìm hiểu về học máy, một số học sinh đã đưa ra các phát biểu như sau:', '[{"key":"a","text":"Học máy không giám sát không bao giờ được sử dụng trong thực tế vì không có nhãn dữ liệu."},{"key":"b","text":"Trong học máy có giám sát, mục tiêu là dự đoán đầu ra dựa trên đầu vào, trong khi học máy không giám sát tập trung khám phá cấu trúc của dữ liệu."},{"key":"c","text":"Nếu có một tập dữ liệu khách hàng chưa được gán nhãn và bạn muốn phân nhóm họ theo hành vi, thì nên sử dụng học máy không giám sát."},{"key":"d","text":"Bạn nên sử dụng mô hình học không giám sát để có kết quả chính xác hơn, mặc dù bạn đã biết đầu ra mong muốn cho mỗi mẫu trong dữ liệu."}]'::jsonb),
  ('323cedda-3402-59e3-bfd2-87f0ceb1f2c4'::uuid, '11-F-CS', 'true_false_group'::public.question_type, 'van_dung'::public.cognitive_level, 'cs'::public.topic_track, '> 🏛️ **Nguồn:** Thi thử TN THPT 2025 – Sở GD&ĐT Hà Tĩnh

Dãy Fibonacci là một dãy số bắt đầu từ 0 và 1, trong đó mỗi số tiếp theo là tổng của hai số liền trước. Cụ thể: 0, 1, 1, 2, 3, 5, 8, 13, 21, 34, ... Một học sinh đã viết một hàm để kiểm tra xem một số nguyên n có phải là số Fibonacci hay không như sau:

**Python:**
```python
def is_fibonacci(n):
    if n < 0:
        return False
    a, b = 0, 1
    while b < n:
        a, b = b, a + b
    return b == n
```

**C++:**
```cpp
bool is_fibonacci(int n) {
    if (n < 0) return false;
    int a = 0, b = 1;
    while (b < n) {
        int temp = b;
        b = a + b;
        a = temp;    }
    return b == n;
```', '[{"key":"a","text":"Hàm is_fibonacci(n) có thể kiểm tra xem một số có thuộc dãy Fibonacci hay không bằng cách tính dãy Fibonacci từ các số bắt đầu là 0 và 1."},{"key":"b","text":"Trong hàm is_fibonacci(n), biến a và b lần lượt lưu giá trị của hai số Fibonacci liên tiếp."},{"key":"c","text":"Nếu n lớn hơn tất cả các số Fibonacci trong dãy hiện tại, vòng lặp trong hàm is_fibonacci(n) sẽ không bao giờ dừng lại."},{"key":"d","text":"Hàm is_fibonacci(n) sẽ trả về True với n = 33"}]'::jsonb)
) AS v(id, topic_code, question_type, cognitive_level, track, content_md, options)
JOIN public.topics t ON t.code = v.topic_code
ON CONFLICT (id) DO NOTHING;

INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
SELECT v.question_id, v.correct_answer, v.explanation_md
FROM (VALUES
  ('5ccb8ccd-f20c-55ec-83be-f860d57016a8'::uuid, '{"a":false,"b":true,"c":false,"d":false}'::jsonb, 'a) Sai. b) Đúng. c) Sai. d) Sai.'),
  ('77efa8d5-b919-5771-975c-829bc6db3c85'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: <img src="Anh.jpg" alt="Hình ảnh 12A">'),
  ('f29ee07f-c6ae-5cb7-9611-dbdb5ac8e914'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: background-color'),
  ('577d00db-60d0-5d72-bbab-abd6607dfa13'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Switch.'),
  ('c1bd089f-4431-56f9-be85-ab74e67fbeb3'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Báo cáo bình luận đó cho quản trị viên diễn đàn.'),
  ('0d5c3276-de58-5083-8e7e-f5a82531772b'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: <audio>'),
  ('9f232875-a930-560b-b485-349a8c47eeb7'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: AI Hẹp và AI Tổng quát.'),
  ('c0d15bbd-d2e8-59e4-8cd1-a7bf070d4cd6'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Kết nối được mọi lúc, mọi nơi.'),
  ('c94493ff-0ee6-5c71-b3f8-96735f822531'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Chia sẻ tệp và thư mục.'),
  ('6ee10df3-ee41-5ee8-acd7-e08f79a73a41'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: p {text-indent: 10px; font-style: italic;}'),
  ('41a9fa1d-45ec-5127-beb1-6eded2559361'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: padding.'),
  ('b7ff507f-6521-5935-a4e5-992db52b8b7f'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Tư duy logic và khả năng giải quyết vấn đề.'),
  ('4f5293bf-01fb-5a09-9824-c3a623328a09'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Kĩ năng lập trình ứng dụng.'),
  ('f89e43d7-6a45-5f37-b10f-c396538da4b3'::uuid, '{"a":false,"b":true,"c":false,"d":false}'::jsonb, 'a) Sai. b) Đúng. c) Sai. d) Sai.'),
  ('7f82aea6-93cd-5c0f-837f-1480b9afbcdf'::uuid, '{"a":false,"b":false,"c":true,"d":false}'::jsonb, 'a) Sai. b) Sai. c) Đúng. d) Sai.'),
  ('075a7327-3112-5a27-8c7b-6087b1262eef'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Nhận thông tin sai lệch do thiếu kiểm chứng nội dung.'),
  ('7a07bbea-aa63-55ad-9e99-d173575aae13'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Phân tích dữ liệu để cải thiện nâng cao hiệu quả.'),
  ('beb5cd95-50ce-574f-9395-ee5b9ff0de5d'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: <form><input type="submit" /></form>'),
  ('50b91d71-f715-5cf6-a4bc-a7fe1fb30287'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Góp ý nhẹ nhàng và nhắc Minh nên tôn trọng người khác.'),
  ('a51fdd0b-75df-51e1-9210-24e5e9e376df'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Phát triển nông nghiệp công nghệ cao và giao thông đô thị.'),
  ('4772884d-167e-5ee1-920d-b5e322e6e56f'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Hiểu biết về cấu trúc dữ liệu và kỹ năng phân tích hệ thống.'),
  ('e5efa6a6-241c-5d7b-b0f7-394905d7a4b2'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Đánh giá năng lực bản thân, thị trường việc làm, điểm chuẩn.'),
  ('85cebdbc-f282-5b75-b837-734e09b9a32e'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: <video src="totnghiep/kyyeu.mp4" controls></video>'),
  ('b507a0ec-6d3e-536b-b3da-481d989b4a3d'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: <a href="link">Nhấn vào đây</a>'),
  ('8f28ec3a-b286-576c-9d6e-eeb882c61f46'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: <p>…</p>'),
  ('d8a96a9a-79e5-556d-a364-8ef89d948dfb'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Công nghệ thông tin với định hướng quản trị hệ thống.'),
  ('fbecab6c-3fb4-5645-8d1b-a1db98182e83'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Google Translate.'),
  ('a888313e-3840-5c8f-8f23-55623a60f7e9'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Kết nối nhanh chóng với nhiều người ở mọi nơi.'),
  ('72ec77d6-d8ab-5b32-a82d-abdabcfb1e34'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Chia sẻ thông tin nghề nghiệp bổ ích và hỏi ý kiến từ bạn bè.'),
  ('bfb48340-5ec7-5044-afa2-768d33647104'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Tăng cao vì dữ liệu đóng vai trò then chốt trong chuyển đổi số.'),
  ('bd0d5958-7e9d-5e19-95bc-4982b1b5da00'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Vượt khỏi tầm kiểm soát của con người.'),
  ('2951e061-6cd4-5e8a-8a1c-d3ed80b36ddd'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Quản lý, bảo trì và tối ưu hệ thống dữ liệu của tổ chức.'),
  ('c345ab84-29bb-5a5d-b67a-0df85d245fcd'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: <html> <head>…</head> <body>…</body> </html>'),
  ('4e84f576-cd81-546b-be41-4e8ec902d17f'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Hiển thị dòng chữ “TỈNH NAM ĐỊNH” với màu chữ đỏ và kiểu chữ in đậm.'),
  ('799b371b-763f-5e4c-b9ac-8d2cd6ef0d9f'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: <h1>…</h1>'),
  ('aa31006d-c179-501d-996c-b0b9fa8453ce'::uuid, '{"a":false,"b":true,"c":false,"d":false}'::jsonb, 'a) Sai. b) Đúng. c) Sai. d) Sai.'),
  ('5d3cddca-c5fc-5000-bf09-fb0790f79b3d'::uuid, '{"a":false,"b":false,"c":true,"d":true}'::jsonb, 'a) Sai. b) Sai. c) Đúng. d) Đúng.'),
  ('95eeb58e-300b-5521-bcb7-0f575b080ba0'::uuid, '{"a":false,"b":false,"c":true,"d":true}'::jsonb, 'a) Sai. b) Sai. c) Đúng. d) Đúng.'),
  ('2217df71-d559-58c7-8329-a07df101b167'::uuid, '{"a":true,"b":false,"c":true,"d":true}'::jsonb, 'a) Đúng. b) Sai. c) Đúng. d) Đúng.'),
  ('c740c55f-e42c-5e1a-b7fe-fb9c695ff58a'::uuid, '{"a":true,"b":true,"c":false,"d":true}'::jsonb, 'a) Đúng. b) Đúng. c) Sai. d) Đúng.'),
  ('b2f2080d-a16c-5b1e-ac63-82edd7be30c3'::uuid, '{"a":true,"b":false,"c":true,"d":true}'::jsonb, 'a) Đúng. b) Sai. c) Đúng. d) Đúng.'),
  ('b55f1377-38b4-5a28-ac92-cedffafac1ef'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Lập trình viên.'),
  ('a658ecea-ed14-53e3-898b-d78be9670d43'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Văn bản thay thế sẽ hiển thị nếu hình ảnh không tải được.'),
  ('f9ee7617-c6a1-50af-95f1-9bc2adc6db90'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Lên tiếng trực tiếp và yêu cầu thành viên đó sửa chữa thông tin sai lệch một cách lịch sự.'),
  ('31f67060-d3b5-51a6-b341-88547f6ad79b'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: <!-- chú thích -->'),
  ('80667722-7dbc-50ae-a856-83d35bff701b'::uuid, '{"a":false,"b":true,"c":true,"d":false}'::jsonb, 'a) Sai. b) Đúng. c) Đúng. d) Sai.'),
  ('323cedda-3402-59e3-bfd2-87f0ceb1f2c4'::uuid, '{"a":true,"b":true,"c":false,"d":false}'::jsonb, 'a) Đúng. b) Đúng. c) Sai. d) Sai.')
) AS v(question_id, correct_answer, explanation_md)
JOIN public.questions q ON q.id = v.question_id
ON CONFLICT (question_id) DO NOTHING;
