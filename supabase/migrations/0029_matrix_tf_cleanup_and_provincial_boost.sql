-- ============================================================================
-- 0029_matrix_tf_cleanup_and_provincial_boost.sql
-- 1) Chuẩn hóa dạng câu hỏi Đúng/Sai (true_false_group) theo Ma trận đề thi
--    tốt nghiệp THPT môn Tin học (Bộ GD&ĐT): chỉ giữ câu Đ/S trong ngân hàng
--    luyện tập ở các chủ đề Mạng (12-B), Chủ đề F (10-F, 11-F, 12-F),
--    F-ICT (11-F-ICT, 12-F-ICT) và F-CS (11-F-CS, 12-F-CS).
--    Lưu trữ (is_archived = true) các câu Đ/S luyện tập ở 12-A, 12-D, 12-G
--    (giữ nguyên câu kiểm tra nhanh gắn bài lý thuyết và bảo vệ đề thi).
-- 2) Bổ sung 253 câu hỏi chuẩn hóa (khử trùng lặp tuyệt đối) ưu tiên từ:
--    - Đề tham khảo chính thức Bộ GD&ĐT 2025 (cả Phần I và 6 câu Đ/S Phần II)
--    - Bộ đề thi thử các tỉnh / sở GD&ĐT 2025 & 2025-2026
--    - Chuyên đề bổ sung cho các chủ đề ít câu (11-F-CS, 12-F-CS, 11-F-ICT, 12-F-ICT, 12-F Đ/S)
-- Idempotent: chạy lại nhiều lần an toàn.
-- ============================================================================

-- 1. Lưu trữ câu hỏi Đúng/Sai ngoài ma trận tốt nghiệp ở ngân hàng luyện tập (12-A, 12-D, 12-G)
UPDATE public.questions q
SET is_archived = true
FROM public.topics t
WHERE q.topic_id = t.id
  AND t.code IN ('12-A', '12-D', '12-G')
  AND q.question_type = 'true_false_group'
  AND q.is_lesson_check = false
  AND q.is_archived = false
  AND NOT EXISTS (
    SELECT 1 FROM public.exam_questions eq WHERE eq.question_id = q.id
  );

-- Batch 1 (75 câu)
INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
SELECT v.id, t.id, NULL, v.question_type, v.cognitive_level, v.track, v.content_md, v.options, false, true, false
FROM (VALUES
  ('0429fe1c-bfb4-42c4-a425-c9553f00d4fe'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Đề tham khảo chính thức:** Đề tham khảo Bộ GD&ĐT 2025

Khả năng nào sau đây không là đặc trưng của AI?', '[{"key":"A","text":"Học."},{"key":"B","text":"Hiểu ngôn ngữ."},{"key":"C","text":"Suy luận."},{"key":"D","text":"Luyện thể hình."}]'::jsonb),
  ('b213b00f-e056-41c3-a257-7437814b3076'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Đề tham khảo chính thức:** Đề tham khảo Bộ GD&ĐT 2025

Trường hợp nào sau đây không thể hiện rõ ứng dụng của AI trong giáo dục?', '[{"key":"A","text":"Mô phỏng các thí nghiệm vật lí trên máy tính bằng đa phương tiện."},{"key":"B","text":"Lập kế hoạch học tập cho từng học sinh dựa trên dữ liệu về người học."},{"key":"C","text":"Sao lưu dữ liệu của máy tính cá nhân ra thiết bị nhớ ngoài."},{"key":"D","text":"Sử dụng ChatGPT để tìm kiếm lời giải cho một bài toán."}]'::jsonb),
  ('7a16873f-a21d-4dde-aed2-0b104ca60979'::uuid, '12-A', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Đề tham khảo chính thức:** Đề tham khảo Bộ GD&ĐT 2025

Sự phát triển của AI không dẫn đến nguy cơ nào sau đây?', '[{"key":"A","text":"Tất cả các lập trình viên sẽ bị mất việc do AI có khả năng lập trình."},{"key":"B","text":"Người dùng bị lừa đảo qua mạng do kẻ xấu lợi dụng nội dung giả mạo của AI."},{"key":"C","text":"Quyền riêng tư bị xâm phạm do AI có khả năng thu thập dữ liệu cá nhân."},{"key":"D","text":"Các hệ thống mạng bị đe dọa do AI có khả năng khai thác các lỗ hổng bảo mật."}]'::jsonb),
  ('c1f37921-96b4-4871-a812-4b6c3b71b262'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Đề tham khảo chính thức:** Đề tham khảo Bộ GD&ĐT 2025

LAN là loại mạng nào sau đây?', '[{"key":"A","text":"Mạng cục bộ."},{"key":"B","text":"Mạng diện rộng."},{"key":"C","text":"Mạng toàn cầu."},{"key":"D","text":"Mạng thành phố."}]'::jsonb),
  ('a3c1e051-e044-4e9c-afe5-6ecf5e0892c7'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Đề tham khảo chính thức:** Đề tham khảo Bộ GD&ĐT 2025

Phương án nào sau đây nêu đúng cú pháp khai báo CSS ngoài (ngoại tuyến) trong một đoạn mã HTML?', '[{"key":"A","text":"<link href=\"tentep.css\" rel=\"stylesheet\">"},{"key":"B","text":"<style link=\"tentep.css\" rel=\"stylesheet\">"},{"key":"C","text":"<css link=\"tentep.css\" rel=\"stylesheet\">"},{"key":"D","text":"<link src=\"tentep.css\" rel=\"stylesheet\">"}]'::jsonb),
  ('e8836326-cbf2-480f-ac8b-add1579f7d4d'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Đề tham khảo chính thức:** Đề tham khảo Bộ GD&ĐT 2025

Đoạn mã HTML nào sau đây tạo liên kết đến Cổng thông tin điện tử của Chính phủ có địa chỉ `https://www.chinhphu.vn`?', '[{"key":"A","text":"<a href=\"https://www.chinhphu.vn\">Chính phủ</a>"},{"key":"B","text":"<a name=\"https://www.chinhphu.vn\">Chính phủ</a>"},{"key":"C","text":"<a url=\"https://www.chinhphu.vn\">Chính phủ</a>"},{"key":"D","text":"<a \"https://www.chinhphu.vn\">Chính phủ</a>"}]'::jsonb),
  ('43421c4f-8883-41b7-aea2-f62ed5113a1d'::uuid, '12-F', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Đề tham khảo chính thức:** Đề tham khảo Bộ GD&ĐT 2025

Cho bộ chọn được khai báo trong thẻ `<style>` thuộc phần `<head>` của một trang web như sau:
```css
.mark{color: red; font-weight: bold; font-size: 13px;}
```
Phương án nào sau đây nêu đúng phạm vi áp dụng của bộ chọn trên đối với các phần tử trong trang web?', '[{"key":"A","text":"Tất cả các phần tử trong trang web."},{"key":"B","text":"Các phần tử có giá trị thuộc tính class là \"mark\"."},{"key":"C","text":"Chỉ các phần tử có định danh (id) là \"mark\"."},{"key":"D","text":"Chỉ các phần tử có tên là \"mark\"."}]'::jsonb),
  ('1a24c454-2b68-404b-ad86-66d8c6cc8b59'::uuid, '12-D', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Đề tham khảo chính thức:** Đề tham khảo Bộ GD&ĐT 2025

Hành vi nào sau đây thể hiện tính nhân văn trong giao tiếp trên không gian mạng?', '[{"key":"A","text":"Sử dụng ngôn từ một cách tùy thích khi tham gia bình luận trực tuyến."},{"key":"B","text":"Tôn trọng quyền riêng tư của người khác khi chia sẻ thông tin cá nhân."},{"key":"C","text":"Chia sẻ thông tin chưa được kiểm chứng để nhằm thu hút lượt tương tác."},{"key":"D","text":"Sử dụng không gian mạng để chỉ trích người khác một cách gay gắt."}]'::jsonb),
  ('b3a4d2c1-8bea-4358-a161-b3d33554f09b'::uuid, '12-D', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Đề tham khảo chính thức:** Đề tham khảo Bộ GD&ĐT 2025

Việc tự ý đăng tải hình ảnh của người khác lên mạng xã hội vi phạm quyền về vấn đề nào dưới đây?', '[{"key":"A","text":"Tự do ngôn luận."},{"key":"B","text":"Bảo mật thông tin cá nhân."},{"key":"C","text":"Sử dụng hình ảnh công khai."},{"key":"D","text":"Phản hồi của người tiêu dùng."}]'::jsonb),
  ('db777da5-92cb-4df1-ac51-ad9760be36ce'::uuid, '12-G', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Đề tham khảo chính thức:** Đề tham khảo Bộ GD&ĐT 2025

Công việc nào dưới đây thuộc nghề quản trị mạng?', '[{"key":"A","text":"Bảo đảm hệ thống mạng hoạt động an toàn."},{"key":"B","text":"Thiết kế và xây dựng các ứng dụng di động."},{"key":"C","text":"Thiết kế cơ sở dữ liệu phân tán trên mạng."},{"key":"D","text":"Phát triển phần mềm trò chơi trực tuyến."}]'::jsonb),
  ('c9701169-e330-4a72-ac57-acf3127682df'::uuid, '12-G', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Đề tham khảo chính thức:** Đề tham khảo Bộ GD&ĐT 2025

Lí do nào sau đây là lí do chủ yếu nhất của sự gia tăng nhu cầu tuyển dụng vị trí sửa chữa và bảo trì máy tính?', '[{"key":"A","text":"Máy tính ngày càng được sử dụng rộng rãi trong xã hội hiện đại."},{"key":"B","text":"Nhu cầu trang bị máy tính có cấu hình cao để chạy các ứng dụng AI."},{"key":"C","text":"Nhiều trường đại học đào tạo về lĩnh vực kĩ thuật máy tính và mạng."},{"key":"D","text":"Phần mềm độc hại ngày càng dễ phát tán trên không gian mạng."}]'::jsonb),
  ('0cbed824-fe66-4fe2-ab4a-c9e4c7ef3537'::uuid, '12-B', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Đề tham khảo chính thức:** Đề tham khảo Bộ GD&ĐT 2025

Một trường học có 3 phòng máy tính cần được lắp đặt mạng LAN cho từng phòng. Nhà trường đã đăng kí sử dụng Internet với nhà cung cấp dịch vụ (ISP) và được họ lắp đặt một Modem có tích hợp cả chức năng của Router và Access Point.
Một số bạn học sinh đưa ra các ý kiến sau:', '[{"key":"a","text":"Để thiết lập mạng LAN cho mỗi phòng máy nên sử dụng thiết bị Switch."},{"key":"b","text":"Chức năng Router được tích hợp trong Modem để đảm bảo việc định tuyến tối ưu giữa các mạng LAN của các phòng máy."},{"key":"c","text":"Để chia sẻ một thư mục Bài thực hành trên một máy tính với quyền được sửa cho các máy tính khác trong phòng máy, cần phải cấp duy nhất quyền read."},{"key":"d","text":"Nếu Modem không tích hợp chức năng của Router thì cần bổ sung thiết bị Router và thứ tự kết nối các thiết bị như sau: Máy tính → Switch → Modem → Router."}]'::jsonb),
  ('3522d998-025f-428e-a2c5-5b59a1f007d5'::uuid, '11-F', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Đề tham khảo chính thức:** Đề tham khảo Bộ GD&ĐT 2025

Để hỗ trợ việc quản lí thông tin nhân sự tại một công ty, một cơ sở dữ liệu quan hệ được xây dựng với 3 bảng có cấu trúc như sau:
- NHANVIEN (MaNV, HoTen, GioiTinh, NgaySinh) lưu thông tin: mã nhân viên, họ tên nhân viên, giới tính, ngày sinh.
- DUAN (MaDA, TenDA, BatDau, KetThuc) lưu thông tin: mã dự án, tên dự án, ngày bắt đầu, ngày kết thúc.
- THAMGIA (MaDA, MaNV, ViTri) lưu thông tin: mã dự án, mã nhân viên và vị trí nhân viên đó trong dự án.
Một nhân viên của công ty có thể tham gia nhiều dự án và một dự án có thể có nhiều nhân viên. Khi tìm hiểu về cơ sở dữ liệu trên, một số bạn học sinh đưa ra các nhận xét sau:', '[{"key":"a","text":"HoTen là một trường tương ứng với một cột của bảng NHANVIEN."},{"key":"b","text":"Bộ hai thuộc tính MaDA và MaNV là khóa chính của bảng THAMGIA."},{"key":"c","text":"Công ty sử dụng một máy chủ để lưu dữ liệu, do vậy phải chọn hệ cơ sở dữ liệu phân tán để quản lí cơ sở dữ liệu."},{"key":"d","text":"Câu lệnh SQL sau đây liệt kê họ tên các nhân viên và vị trí của họ trong dự án có mã dự án là 1: SELECT NHANVIEN.HoTen, THAMGIA.ViTri FROM NHANVIEN INNER JOIN THAMGIA ON NHANVIEN.MaNV = THAMGIA.MaNV WHERE MaDA = 1"}]'::jsonb),
  ('3e8f25b6-e2bb-48a8-a0a2-aa615facc6d8'::uuid, '12-F-CS', 'true_false_group'::public.question_type, 'van_dung'::public.cognitive_level, 'cs'::public.topic_track, '> 🏛️ **Đề tham khảo chính thức:** Đề tham khảo Bộ GD&ĐT 2025

Một ngân hàng thương mại cần phân loại khách hàng thành các nhóm: "tốt", "bình thường" và "xấu" theo hồ sơ tín dụng để có chính sách lãi suất cho vay phù hợp. Có 2 bạn học sinh đề xuất phương pháp như sau:
- Học sinh A: Mời các chuyên gia tài chính gán nhãn "tốt", "bình thường" và "xấu" cho từng khách hàng trong một tập khách hàng được chọn. Máy tính học cách phân loại từ tập dữ liệu đã gán nhãn này để phân loại cho các khách hàng khác.
- Học sinh B: Máy tính tự động phân cụm toàn bộ tập dữ liệu khách hàng thành 3 cụm. Sau đó các chuyên gia được mời để gán nhãn cho các cụm này là "tốt", "bình thường" và "xấu".
Một số bạn học sinh có ý kiến như sau:', '[{"key":"a","text":"Phương pháp của bạn học sinh A là theo mô hình học máy có giám sát."},{"key":"b","text":"Phương pháp của bạn học sinh B là theo mô hình học máy không giám sát."},{"key":"c","text":"Phương pháp phân loại khách hàng của học sinh B tốt hơn của học sinh A."},{"key":"d","text":"Phương pháp thu thập dữ liệu sinh trắc học khuôn mặt có thể giúp ngân hàng giải quyết bài toán phân loại khách hàng thành các nhóm đã nêu."}]'::jsonb),
  ('dfb077a0-ba65-4cd1-a165-c1552eb7f741'::uuid, '11-F-CS', 'true_false_group'::public.question_type, 'van_dung'::public.cognitive_level, 'cs'::public.topic_track, '> 🏛️ **Đề tham khảo chính thức:** Đề tham khảo Bộ GD&ĐT 2025

Xét hàm viết bằng ngôn ngữ Python dưới đây:
```python
def find(x, a, n):
    found = False
    i = 0
    while (i < n) and not found:
        if a[i] == x:
            found = True
        i = i + 1
    return found
```
Một số bạn học sinh nhận xét về hàm trên như sau:', '[{"key":"a","text":"Hàm thể hiện một thuật toán đệ quy."},{"key":"b","text":"Các thao tác với mảng a trong hàm không phải là thao tác trên kiểu dữ liệu ngăn xếp."},{"key":"c","text":"Hàm có độ phức tạp thuật toán là O(n²)."},{"key":"d","text":"Nếu mảng a = [2, 6, 3, 8] và x = 9, n = 4 thì hàm trả về giá trị logic sai (False)."}]'::jsonb),
  ('9ffdc4af-c1ff-49fd-af11-fac7bae74680'::uuid, '12-F-ICT', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'ict'::public.topic_track, '> 🏛️ **Đề tham khảo chính thức:** Đề tham khảo Bộ GD&ĐT 2025

Một học sinh thực hiện tạo website cho một tổ chức từ thiện gồm 3 trang web sau: Giới thiệu về tổ chức, Thông tin dự án, Sự kiện. Bạn học sinh đó có một số nhận xét sau đây:', '[{"key":"a","text":"Có thể tạo 3 trang web đã nêu từ các mẫu (theme) có sẵn của phần mềm tạo trang web."},{"key":"b","text":"Tổ chức chia sẻ website bằng cách duy nhất là: gửi các tệp *.html của trang web qua email."},{"key":"c","text":"Trong trang Sự kiện, để hiển thị nhiều hình ảnh trong cùng một khối, có thể sử dụng chức năng Bộ sưu tập (hoặc thanh trượt/băng chuyền hình ảnh) của phần mềm tạo trang web."},{"key":"d","text":"Khi cần đăng lại một video về hoạt động từ thiện trên YouTube, cách làm tốt nhất là tải video đó về máy tính, sau đó chèn video vào trang web bằng chức năng Thêm hình ảnh/video của phần mềm."}]'::jsonb),
  ('f49e3dc6-6fc6-472a-ac8c-f18a235cc192'::uuid, '11-F-ICT', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'ict'::public.topic_track, '> 🏛️ **Đề tham khảo chính thức:** Đề tham khảo Bộ GD&ĐT 2025

Cho cơ sở dữ liệu của một hiệu thuốc với 3 bảng có cấu trúc sau đây:
- BENHNHAN (MaBN, TenBN, DiaChi) lưu thông tin: mã bệnh nhân, tên bệnh nhân và địa chỉ của bệnh nhân.
- HOADON (MaHD, MaBN, NgayBan) lưu thông tin: mã hóa đơn, mã bệnh nhân và ngày bán.
- THUOCBAN (MaHD, TenThuoc, SoLuong, DonGia, ThanhTien) lưu thông tin: mã hóa đơn, tên thuốc, số lượng, đơn giá và thành tiền.
Một số bạn học sinh có ý kiến về việc sử dụng các phần mềm khai thác cơ sở dữ liệu trên như sau:', '[{"key":"a","text":"Phần mềm bảng tính Excel giúp biểu thị được số lượng từng tên thuốc đã bán ở dạng biểu đồ một cách thuận lợi."},{"key":"b","text":"Nếu bảng THUOCBAN được lưu trên một bảng tính Excel thì sử dụng hàm SUM để biết được tổng số tiền đã bán của tất cả các hóa đơn."},{"key":"c","text":"Phần mềm quản trị cơ sở dữ liệu có thể tính được tổng số tiền bán hàng theo từng ngày dựa trên chỉ một bảng THUOCBAN."},{"key":"d","text":"Trong phần mềm quản trị cơ sở dữ liệu, để trích xuất được các tên thuốc mua bởi bệnh nhân có MaBN xác định thì phải thực hiện thao tác truy vấn có liên kết cả 3 bảng trên thông qua các trường khóa."}]'::jsonb),
  ('acf3a2a5-3b88-480f-a6c0-37f4acd20b6f'::uuid, '11-F-CS', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'cs'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chuyên đề 11,12 Fcs

Một học sinh được cô giáo giao nhiệm vụ tạo và lưu trữ bảng điểm kiểm tra của lớp. Em học sinh đã thực hiện lưu bảng điểm bằng mảng hai chiều. Một số bạn học sinh đưa ra các nhận xét sau:', '[{"key":"a","text":"Mảng hai chiều có thể hiểu là mảng một chiều mà mỗi phần tử là một mảng một chiều."},{"key":"b","text":"Khai báo mảng hai chiều trong mọi ngôn ngữ lập trình đều chỉ cần khai báo tên mảng, còn kích thước mảng luôn tự động cập nhật."},{"key":"c","text":"Mảng hai chiều tĩnh được lưu trữ trong bộ nhớ thành một khối các ô nhớ liên tục có độ lớn bằng số hàng × số cột × kích thước kiểu dữ liệu."},{"key":"d","text":"Để truy cập một phần tử của mảng hai chiều cần biết chỉ số hàng và chỉ số cột của phần tử đó."}]'::jsonb),
  ('d8ef801a-89db-4e95-a94d-20b2ab791a80'::uuid, '11-F-CS', 'true_false_group'::public.question_type, 'van_dung'::public.cognitive_level, 'cs'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chuyên đề 11,12 Fcs

Xét hàm kiểm tra số nguyên tố viết bằng ngôn ngữ Python sau đây:
```python
def is_prime(n):
    if n <= 1:
        return False
    if n <= 3:
        return True
    if n % 2 == 0 or n % 3 == 0:
        return False
    i = 5
    while i * i <= n:
        if n % i == 0 or n % (i + 2) == 0:
            return False
        i += 6
    return True
```
Một số bạn học sinh nhận xét về hàm trên như sau:', '[{"key":"a","text":"Kiểu dữ liệu giá trị trả về của hàm là kiểu logic (bool)."},{"key":"b","text":"Hàm có độ phức tạp thời gian là O(n²)."},{"key":"c","text":"Hàm tối ưu hóa bằng cách chỉ kiểm tra các ước có thể tới căn bậc hai của số đầu vào n."},{"key":"d","text":"Nếu bỏ câu lệnh kiểm tra `n <= 1` mà kiểm tra luôn `n <= 3` thì hàm vẫn trả về kết quả đúng cho mọi số nguyên n."}]'::jsonb),
  ('19454931-42fe-43c5-a010-47af0052136e'::uuid, '12-F-CS', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'cs'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Ôn tập AI, ML, DS - 02

Máy tính đóng vai trò chính nào sau đây trong việc phân tích dữ liệu lớn?', '[{"key":"A","text":"Chỉ lưu trữ dữ liệu thụ động."},{"key":"B","text":"Xử lí và phân tích dữ liệu khối lượng lớn với tốc độ cao."},{"key":"C","text":"Chỉ truyền tải dữ liệu qua mạng."},{"key":"D","text":"Chỉ mã hóa mật khẩu người dùng."}]'::jsonb),
  ('42ed2021-2f73-4a04-a1e9-3aed29708c93'::uuid, '12-F-CS', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'cs'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Ôn tập AI, ML, DS - 02

Thuật toán trong Khoa học dữ liệu có vai trò chính là gì?', '[{"key":"A","text":"Giúp lưu trữ dữ liệu trên đĩa quang."},{"key":"B","text":"Tối ưu hóa quá trình phân tích và xử lí dữ liệu."},{"key":"C","text":"Thiết kế giao diện người dùng."},{"key":"D","text":"Lắp đặt hạ tầng mạng máy tính."}]'::jsonb),
  ('5f659a7c-2f1e-42d6-a968-d7c7a5ab3fd5'::uuid, '12-F-CS', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'cs'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Ôn tập AI, ML, DS - 02

Máy tính hỗ trợ gì trong việc trực quan hóa dữ liệu?', '[{"key":"A","text":"Tạo ra các biểu đồ và đồ thị phức tạp giúp dễ quan sát quy luật."},{"key":"B","text":"Nén tệp tin âm thanh."},{"key":"C","text":"Truyền tải dữ liệu qua cáp quang."},{"key":"D","text":"Xóa dữ liệu cũ theo định kì."}]'::jsonb),
  ('c591c432-d1c1-4373-aa1c-17b522e06b5d'::uuid, '12-F-CS', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'cs'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Ôn tập AI, ML, DS - 02

Một ví dụ về việc sử dụng thuật toán hiệu quả để xử lí dữ liệu lớn là gì?', '[{"key":"A","text":"Sử dụng thuật toán học máy để phân loại email rác (spam)."},{"key":"B","text":"Sao chép tệp văn bản sang USB."},{"key":"C","text":"Soạn thảo đơn xin nghỉ phép."},{"key":"D","text":"Đổi hình nền máy tính."}]'::jsonb),
  ('814ce3cb-e54f-4a5e-abcf-05e2ebc691c6'::uuid, '12-F-CS', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'cs'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Ôn tập AI, ML, DS - 02

Ví dụ nào sau đây minh họa cho việc sử dụng máy tính để xử lí dữ liệu lớn?', '[{"key":"A","text":"Dự báo thời tiết từ dữ liệu khí tượng toàn cầu."},{"key":"B","text":"Quản lí danh sách liên lạc cá nhân."},{"key":"C","text":"Soạn thảo một văn bản ngắn."},{"key":"D","text":"Tính tổng điểm của một tổ học sinh."}]'::jsonb),
  ('9212e645-16c2-4858-af7a-4289949b6773'::uuid, '12-F-CS', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'cs'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Ôn tập AI, ML, DS - 02

Ví dụ nào sau đây minh họa cho việc sử dụng thuật toán trong Khoa học dữ liệu?', '[{"key":"A","text":"Sắp xếp danh sách 10 tên theo thứ tự ABC."},{"key":"B","text":"Dự đoán xu hướng mua hàng của khách hàng từ lịch sử giao dịch."},{"key":"C","text":"Thiết kế logo công ty bằng phần mềm đồ họa."},{"key":"D","text":"Ghi chép lịch họp hằng tuần."}]'::jsonb),
  ('f8b8690a-18c1-4e24-a544-cfc2c0a3fac1'::uuid, '12-F-CS', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'cs'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Ôn tập AI, ML, DS - 02

Ngôn ngữ lập trình nào sau đây thường được sử dụng phổ biến nhất để phân tích dữ liệu lớn và Khoa học dữ liệu?', '[{"key":"A","text":"Python và R."},{"key":"B","text":"Microsoft Word."},{"key":"C","text":"Adobe Illustrator."},{"key":"D","text":"AutoCAD."}]'::jsonb),
  ('8d0fa1a9-ba2a-481b-a48e-7e01dc6d6556'::uuid, '12-F-CS', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'cs'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Ôn tập AI, ML, DS - 02

Khoa học dữ liệu giúp ích gì trong lĩnh vực y tế?', '[{"key":"A","text":"Phân tích dữ liệu bệnh nhân và dữ liệu di truyền để dự đoán, hỗ trợ chẩn đoán bệnh."},{"key":"B","text":"Chỉ dùng để xếp lịch trực của bác sĩ."},{"key":"C","text":"Thay thế hoàn toàn vai trò của bác sĩ phẫu thuật."},{"key":"D","text":"Chỉ in hóa đơn viện phí."}]'::jsonb),
  ('3f8e5d41-a7d1-4ba9-ae1a-f7191e761f4e'::uuid, '12-F-CS', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'cs'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Ôn tập AI, ML, DS - 02

Khoa học dữ liệu giúp ích gì trong việc ra quyết định kinh doanh?', '[{"key":"A","text":"Thay đổi phần cứng máy tính nhân viên."},{"key":"B","text":"Cung cấp các dự đoán và thông tin chi tiết dựa trên dữ liệu thực tế."},{"key":"C","text":"Loại bỏ hoàn toàn nhu cầu tiếp thị."},{"key":"D","text":"Giảm dung lượng tệp tin văn bản."}]'::jsonb),
  ('f66d5d3f-52a0-40a6-a68a-a7e6989c10fa'::uuid, '12-F-CS', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'cs'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Ôn tập AI, ML, DS - 02

Khoa học dữ liệu đã giúp ích gì trong lĩnh vực giáo dục?', '[{"key":"A","text":"Phân tích dữ liệu học tập để cá nhân hóa lộ trình giáo dục cho từng người học."},{"key":"B","text":"In ấn sách giáo khoa giấy."},{"key":"C","text":"Lắp đặt bảng chiếu trong lớp học."},{"key":"D","text":"Quản lí trang thiết bị thể dục."}]'::jsonb),
  ('2151eec5-71ff-406d-ac0c-f01e27519e04'::uuid, '12-F-CS', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'cs'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Ôn tập AI, ML, DS - 02

Khoa học dữ liệu đóng vai trò gì trong việc phát triển các hệ thống đề xuất (recommendation systems)?', '[{"key":"A","text":"Tăng tốc độ kết nối Internet."},{"key":"B","text":"Cung cấp các đề xuất cá nhân hóa dựa trên dữ liệu hành vi người dùng."},{"key":"C","text":"Giảm kích thước màn hình hiển thị."},{"key":"D","text":"Thay thế hoàn toàn kho hàng."}]'::jsonb),
  ('94c6d467-62cd-47fc-a35c-bb114437a2a9'::uuid, '12-F-CS', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'cs'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Ôn tập AI, ML, DS - 02

Trong quá trình trích rút thông tin từ dữ liệu bảng bán hàng quy mô vừa, công cụ phổ biến nào sau đây có thể sử dụng để làm sạch và tổng hợp dữ liệu?', '[{"key":"A","text":"Microsoft Word."},{"key":"B","text":"Microsoft Excel."},{"key":"C","text":"Adobe Photoshop."},{"key":"D","text":"Google Slides."}]'::jsonb),
  ('3ca192d9-d848-4d27-ae67-eaff663169e9'::uuid, '12-F-CS', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'cs'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Ôn tập AI, ML, DS - 02

Trong quá trình làm sạch dữ liệu số của khách hàng, cách xử lí hợp lí phổ biến đối với một số giá trị bị thiếu (missing values) là gì?', '[{"key":"A","text":"Xóa toàn bộ bảng dữ liệu."},{"key":"B","text":"Điền bằng giá trị trung bình/trung vị phù hợp hoặc loại bỏ bản ghi lỗi tùy ngữ cảnh."},{"key":"C","text":"Điền các số ngẫu nhiên bất kì."},{"key":"D","text":"Sao chép dữ liệu từ một cột hoàn toàn khác."}]'::jsonb),
  ('0ba56580-282e-4b5b-aa57-0a5cfa21c32f'::uuid, '12-F-CS', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'cs'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Ôn tập AI, ML, DS - 02

Trong quá trình phân tích dữ liệu, cách nào giúp giảm thiểu sự phức tạp của dữ liệu mà vẫn giữ lại thông tin cốt lõi?', '[{"key":"A","text":"Tập trung lựa chọn các thuộc tính (biến số) quan trọng nhất liên quan đến mục tiêu bài toán."},{"key":"B","text":"Gộp tất cả các cột văn bản và số thành một chuỗi duy nhất."},{"key":"C","text":"Xóa ngẫu nhiên một nửa số dòng dữ liệu."},{"key":"D","text":"Sao chép lặp lại toàn bộ dữ liệu nhiều lần."}]'::jsonb),
  ('752ff72e-f513-4ecd-a84f-d1b594fd5167'::uuid, '12-F-CS', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'cs'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Ôn tập AI, ML, DS - 02

Học máy có vai trò gì trong chức năng lọc thư rác (spam)?', '[{"key":"A","text":"Tăng tốc độ gửi email."},{"key":"B","text":"Tự động phân loại email thành thư rác và thư hợp lệ dựa trên dữ liệu đã học."},{"key":"C","text":"Nén tệp đính kèm trong email."},{"key":"D","text":"Tự động xóa toàn bộ hộp thư đến."}]'::jsonb),
  ('289544f1-cbee-464e-aedb-7edb0c422715'::uuid, '12-F-CS', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'cs'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Ôn tập AI, ML, DS - 02

Trong lĩnh vực nhận dạng tiếng nói, Học máy giúp thực hiện công việc chính nào?', '[{"key":"A","text":"Tăng dung lượng ổ cứng lưu âm thanh."},{"key":"B","text":"Chuyển đổi tín hiệu tiếng nói thành văn bản hoặc lệnh điều khiển."},{"key":"C","text":"Thiết kế micro thu âm."},{"key":"D","text":"Nén tệp hình ảnh."}]'::jsonb),
  ('60c16ae8-1f08-439a-a58f-c2b4296f293d'::uuid, '12-F-CS', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'cs'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Ôn tập AI, ML, DS - 02

Trong lĩnh vực dịch tự động, Học máy thực hiện nhiệm vụ nào sau đây?', '[{"key":"A","text":"Lưu trữ bản sao từ điển giấy."},{"key":"B","text":"Dịch văn bản hoặc lời nói từ ngôn ngữ này sang ngôn ngữ khác dựa trên ngữ cảnh."},{"key":"C","text":"Định dạng phông chữ văn bản."},{"key":"D","text":"Kiểm tra kết nối mạng LAN."}]'::jsonb),
  ('b9715390-e675-4145-a13f-0ab9cd8a5c56'::uuid, '12-F-CS', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'cs'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Ôn tập AI, ML, DS - 02

Học máy khác với lập trình truyền thống chủ yếu ở điểm nào?', '[{"key":"A","text":"Học máy chỉ dựa trên các quy tắc điều kiện do con người viết cứng sẵn."},{"key":"B","text":"Học máy tự học quy luật, mô hình từ dữ liệu và cải thiện hiệu năng theo kinh nghiệm."},{"key":"C","text":"Học máy chỉ xử lí được dữ liệu văn bản."},{"key":"D","text":"Học máy không cần dữ liệu đầu vào."}]'::jsonb),
  ('881e660c-dea6-4439-a55a-5f733592ffa1'::uuid, '12-F-CS', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'cs'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Ôn tập AI, ML, DS - 02

Trong Học máy, quá trình "huấn luyện" (training) mô hình có nghĩa là gì?', '[{"key":"A","text":"Sao lưu dữ liệu ra ổ cứng ngoài."},{"key":"B","text":"Sử dụng dữ liệu huấn luyện để thuật toán học và điều chỉnh các tham số của mô hình."},{"key":"C","text":"Xóa toàn bộ tập dữ liệu kiểm thử."},{"key":"D","text":"Cài đặt lại hệ điều hành."}]'::jsonb),
  ('047dc1eb-1ee4-4424-acfc-bc4811d675a2'::uuid, '12-F-CS', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'cs'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Ôn tập AI, ML, DS - 02

Mô hình Học máy thường được đánh giá chất lượng bằng cách nào?', '[{"key":"A","text":"Kiểm tra độ chính xác và các chỉ số đánh giá trên tập dữ liệu kiểm thử (test set) độc lập."},{"key":"B","text":"Đo kích thước tệp mã nguồn chương trình."},{"key":"C","text":"Đếm số lượng máy tính trong phòng máy."},{"key":"D","text":"Kiểm tra dung lượng RAM còn trống."}]'::jsonb),
  ('d5cc3da5-6982-496f-af16-fff0f1467ee5'::uuid, '12-F-CS', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'cs'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Ôn tập AI, ML, DS - 02

Một trong những thách thức lớn nhất khi xây dựng hệ thống Học máy thực tế là gì?', '[{"key":"A","text":"Chọn màu nền cho giao diện phần mềm."},{"key":"B","text":"Thu thập, gán nhãn và làm sạch tập dữ liệu đủ lớn, có chất lượng cao."},{"key":"C","text":"Cài đặt trình duyệt web trên máy cá nhân."},{"key":"D","text":"In báo cáo bằng máy in màu."}]'::jsonb),
  ('ee1817f9-8ff6-4166-a11a-a202614b0d28'::uuid, '12-B', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📝 **Đề thi thử các tỉnh / sở:** Made 0502

Để chuẩn bị cho một kỳ thi trực tuyến quan trọng nhà trường thiết kế hai phòng máy, mỗi phòng gồm 25 máy tính kết nối mạng và sử dụng đường truyền Internet riêng biệt nhằm đảm bảo ổn định băng thông. Dựa trên tình huống này, hãy xác định các phát biểu sau đúng (Đ) hoặc sai (S):', '[{"key":"a","text":"Sử dụng kết nối Wi-Fi cho 25 máy tính trong phòng là lựa chọn tối ưu về tốc độ và độ ổn định."},{"key":"b","text":"Việc tách đường truyền giúp hạn chế tình trạng nghẽn mạng khi tất cả máy tính hoạt động cùng lúc."},{"key":"c","text":"Kết nối mạng có dây với đường truyền riêng giúp tăng độ ổn định và bảo mật trong quá trình thi."},{"key":"d","text":"Việc sử dụng hai đường truyền riêng sẽ gây khó khăn cho việc quản trị."}]'::jsonb),
  ('b24589b1-aace-4599-a3c4-98ff189accb5'::uuid, '11-F', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📝 **Đề thi thử các tỉnh / sở:** Made 0502

Để hỗ trợ việc quản lý kinh doanh khách sạn MÂY hotel, khách sạn đã xây dựng một cơ sở dữ liệu gồm 3 bảng như sau:
Khach_hang (MaKH, Hoten, Gioitinh, Diachi) lưu thông tin: khách hàng.
Phong (Maphong, Giaphong) lưu thông tin: phòng.
Phong_Dang_Ky (Maphong, MAKH, Ngayden, Ngaydi) lưu thông tin: đăng kí phòng.
Một khách hàng có thể thuê nhiều phòng và một phòng có thể có nhiều khách cùng thuê.
Khi tìm hiểu về cơ sở dữ liệu trên, một số học sinh đưa ra các ý nhận xét sau:', '[{"key":"a","text":"MaKH, Hoten là khóa chính của bảng Khach_hang."},{"key":"b","text":"Bộ ba thuộc tính Maphong, MaKH, Ngayden được sử dụng làm ràng buộc khóa chính của bảng Phong_Dang_Ky."},{"key":"c","text":"Khi nhập dữ liệu cho bảng Phong, dữ liệu của trường Maphong có thể giống nhau."},{"key":"d","text":"Lệnh SELECT Khach_hang.Hoten, Khach_hang.Gioitinh, Khach_hang.Diachi"}]'::jsonb),
  ('90983345-f0d9-4bad-a158-06e5f62e67ec'::uuid, '11-F-ICT', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'ict'::public.topic_track, '> 📝 **Đề thi thử các tỉnh / sở:** Made 0502

Phòng khám A&Z xây dựng CSDL quản lý việc khám bệnh của phòng khám gồm 4 bảng sau:
Benhnhan(MaBN, TenBN, NgSinh, DiaChi, DienThoai, GioiTinh) lưu thông tin: Bệnh nhân.
Bacsy(MaBS,TenBS,Ngsinh, Chuyenkhoa, GioiTinh): lưu thông tin: Bác sỹ.
Khambenh(MaKB, MaBN, YeuCauKham, NgayKham, KetLuan, MaBS) lưu thông tin: khám bệnh.
Thuphi(MaTP, MaKB, Vienphi) lưu thông tin: Viện phí
Một nhóm học sinh đã thảo luận về cơ sở dữ liệu này và đưa ra các ý kiến sau:', '[{"key":"a","text":"Mối quan hệ giữa bảng Benhnhan và bảng Khambenh là một – nhiều"},{"key":"b","text":"Lệnh SELECT Benhnhan.MaBN, Benhnhan.TenBN FROM Benhnhan INNER JOIN Khambenh ON Benhnhan.MaBN = Khambenh.MaBN WHERE YEAR(Khambenh.NgayKham) = 2025 GROUP BY Benhnhan.MaBN, Benhnhan.TenBN; cho kết quả gồm thông tin MaBN, TenBN đã khám bệnh trong năm 2025."},{"key":"c","text":"Lệnh SELECT Benhnhan.MaBN, Benhnhan.TenBN FROM Benhnhan JOIN Khambenh ON Benhnhan.MaBN = Khambenh.MaBN JOIN Thuphi ON Khambenh.MaKB = Thuphi.MaKB GROUP BY Benhnhan.MaBN, Benhnhan.TenBN HAVING MIN(Thuphi.Vienphi) > 5000000; cho kết quả là danh sách bệnh nhân có ít nhất một lần khám bệnh với viện phí lớn hơn 5.000.000đ."},{"key":"d","text":"Lệnh SELECT MaBS, TenBS, Ngsinh, Chuyenkhoa"}]'::jsonb),
  ('66449648-209f-4553-ac2e-208c074e9695'::uuid, '12-B', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📝 **Đề thi thử các tỉnh / sở:** HA TINH-Ma de 0901

Một phòng thực hành Tin học gồm 30 máy tính học sinh, 1 máy tính giáo viên và một số thiết bị tin học như máy in (printer), máy quét (scanner), … Tất cả máy tính và thiết bị tin học trong phòng thực hành Tin học đã được kết nối với nhau thành một hệ thống mạng có dây.
Một số bạn học sinh có phát biểu về phòng thực hành Tin học như sau:', '[{"key":"a","text":"Hệ thống mạng trong phòng thực hành thuộc loại mạng LAN."},{"key":"b","text":"Trên máy tính giáo viên có thể xem, sửa, xóa được tất cả các tệp tin trên máy tính của học sinh."},{"key":"c","text":"Trên máy tính học sinh có thể xem được các tệp tin đã được chia sẻ trên máy tính của giáo viên."},{"key":"d","text":"Để sử dụng chung máy in hiệu quả trong mạng cần cài đặt máy in ở tất cả các máy tính trong phòng máy."}]'::jsonb),
  ('5a72fdff-1b85-4d44-a591-df1beb36c07a'::uuid, '11-F', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📝 **Đề thi thử các tỉnh / sở:** HA TINH-Ma de 0901

Cho cơ sở dữ liệu quản lý thi gồm 3 bảng sau:
- THISINH (MaHS, HoTen, Lop, SBD): Lưu thông tin về mã số học sinh, họ và tên, lớp và số báo danh dự thi của học sinh.
- PHACH (SBD, MaPhach): Lưu thông tin về số báo danh và mã phách bài thi của học sinh.
- DIEM (MaPhach, Diem): Lưu thông tin về mã phách và điểm bài thi của học sinh.
Một bạn học sinh đã phát biểu về cơ sở dữ liệu nói trên như sau:', '[{"key":"a","text":"Có thể sử dụng trường MAHS làm khóa chính cho bảng THISINH."},{"key":"b","text":"Khi kết nối bảng THISINH với bảng PHACH thì quan hệ giữa hai bảng này là quan hệ một - nhiều."},{"key":"c","text":"Khi tạo biểu mẫu để nhập điểm thi vào cơ sở dữ liệu cần kết nối bảng PHACH với bảng DIEM (nếu hai bảng này chưa được kết nối)."},{"key":"d","text":"Để biết điểm của một học sinh cần phải kết nối cả 3 bảng: THISINH, PHACH và DIEM."}]'::jsonb),
  ('cf17ab69-3d56-4f29-a517-736aa258dc9d'::uuid, '12-F', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📝 **Đề thi thử các tỉnh / sở:** HA TINH-Ma de 0901

Câu lạc bộ Nghệ thuật của trường THPT X được giao nhiệm vụ tạo một trang web giới thiệu các hoạt động nghệ thuật của trường trong năm học 2024 - 2025. Nội dung bao gồm hình ảnh, video và mô tả chi tiết về từng hoạt động. Sau khi thảo luận, các thành viên trong câu lạc bộ đưa ra một số ý kiến sau để thực hiện nhiệm vụ trên.', '[{"key":"a","text":"Trong trang web không cho phép đưa vào nhiều hình ảnh."},{"key":"b","text":"Nếu thuộc tính src chỉ xác định tên tệp ảnh mà không bao gồm đường dẫn thì phải lưu tệp ảnh trong cùng thư mục với văn bản HTML."},{"key":"c","text":"Cần chú ý dung lượng tệp hình ảnh vì nếu dung lượng lớn sẽ ảnh hưởng đến tốc độ tải và hiển thị trang web."},{"key":"d","text":"Sử dụng cú pháp <img src=\"anhtruong.jpg\" alt=\"Ảnh trường\" width=\"800\" height=\"300\"> để đặt ảnh trường làm ảnh nền cho trang web."}]'::jsonb),
  ('69691dd7-4512-4285-a42f-e9017f95df1c'::uuid, '11-F', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📝 **Đề thi thử các tỉnh / sở:** HA TINH-Ma de 0901

Để quản lý thông tin nhân sự trong một công ty, người ta thiết kế một cơ sở dữ liệu quan hệ gồm 3 bảng như sau:
- NHANVIEN (MaNV, HoTen, GioiTinh, MaPB): lưu thông tin mã nhân viên, họ tên, giới tính và mã phòng ban của nhân viên.
- PHONGBAN (MaPB, TenPB, DiaChi): lưu thông tin mã phòng ban, tên phòng ban và địa chỉ của nhân viên.
- LUONG (MaNV, Thang, Nam, SoTien): lưu thông tin mã nhân viên, tháng, năm và tiền lương của nhân viên.
Mỗi nhân viên thuộc một phòng ban và có thể có nhiều bản ghi lương theo từng tháng.', '[{"key":"a","text":"Trong bảng LUONG, tổ hợp các trường (MaNV, Thang, Nam) có thể dùng làm khóa chính."},{"key":"b","text":"Trường MaPB trong bảng NHANVIEN là khóa ngoại liên kết với trường MaPB của bảng PHONGBAN."},{"key":"c","text":"Để xác định một nhân viên thuộc phòng ban nào cần thông qua 2 trường MaPB và TenPB để liên kết giữa 2 bảng NHANVIEN và PHONGBAN."},{"key":"d","text":"Để lấy danh sách tên nhân viên và số tiền lương họ nhận trong tháng 12 năm 2023 có thể dùng câu lệnh SQl như sau:"}]'::jsonb),
  ('c8d6c598-5c1f-49ae-ad5f-8c33b9932add'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📝 **Đề thi thử các tỉnh / sở:** NGHỆ AN - LẦN 1 - 2024 - 2025

Thẻ HTML nào sau đây thường được dùng để tạo một vùng nhập liệu cho người dùng nhập văn bản nhiều dòng trong một biểu mẫu (form)?', '[{"key":"A","text":"<input type=\"text\">"},{"key":"B","text":"<button>"},{"key":"C","text":"<input type=\"password\">"},{"key":"D","text":"<textarea></textarea>"}]'::jsonb),
  ('f678c26d-e1d5-424d-ab48-56ea48c38203'::uuid, '11-F-ICT', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'ict'::public.topic_track, '> 📝 **Đề thi thử các tỉnh / sở:** NGHỆ AN - LẦN 1 - 2024 - 2025

Để quản lý hoạt động mượn sách thư viện trong trường THPT, một cơ sở dữ liệu quan hệ được xây dựng với 3 bảng như sau:
SACH (Masach, Tensach, Tacgia) lưu thông tin mã sách, Tên sách và tên Tác giả.
NGUOIDOC (Mathe, HotenHS, Lop) lưu thông tin Mã thẻ, họ tên học sinh và lớp của học sinh.
MUONSACH (Mathe, Masach, Ngaymuon, Ngaytra) lưu thông tin việc mượn sách, gồm: Mã thẻ, Mã sách, Ngày mượn và Ngày trả.
Một học sinh có thể mượn nhiều sách và mỗi sách có thể được nhiều học sinh mượn vào những thời điểm khác nhau. Khi tìm hiểu về cơ sở dữ liệu trên, một số bạn học sinh đưa ra các nhận xét sau:
SELECT HotenHS, Lop
FROM NGUOIDOC
WHERE Lop = ''12B2'';
SELECT NGUOIDOC.HotenHS, MUONSACH.Ngaymuon
FROM MUONSACH
INNER JOIN NGUOIDOC ON MUONSACH.Mathe = NGUOIDOC.Mathe
WHERE SACH.Masach = 1;', '[{"key":"a","text":"Câu lệnh SQL sau đây liệt kê họ tên học sinh và ngày mượn sách của những cuốn sách có mã sách là 1:"},{"key":"b","text":"Trường Mathe là khoá ngoài của bảng NGUOIDOC."},{"key":"c","text":"Để liệt kê tên và lớp của các học sinh thuộc lớp 12B2, có thể dùng câu lệnh SQL sau:"},{"key":"d","text":"Lop là một trường tương ứng với một cột của bảng NGUOIDOC."}]'::jsonb),
  ('e215960a-0d11-40de-ac19-ad203687e76a'::uuid, '12-B', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📝 **Đề thi thử các tỉnh / sở:** NGHỆ AN - LẦN 1 - 2024 - 2025

Một công ty nhỏ đã có Internet và đang sử dụng hệ thống mạng LAN với kết nối có dây giữa các máy tính thông qua Switch. Công ty muốn mở rộng mạng không dây kết nối vào Switch đã có cho một phòng họp, cho phép khách trong phòng họp truy cập Internet của công ty thông qua máy tính xách tay hoặc các thiết bị đi động. Người quản trị mạng đã đưa ra một số giải pháp sau:', '[{"key":"a","text":"Tất cả các thiết bị trong mạng, kể cả có dây và không dây, phải kết nối trực tiếp với Modem mới có thể truy cập Internet."},{"key":"b","text":"Việc công ty muốn chia sẻ tài liệu đến khách hàng cần phải sử dụng dịch vụ lưu trữ đám mây từ bên ngoài."},{"key":"c","text":"Thiết lập mạng Wi-Fi cho khách sẽ không ảnh hưởng đến bảo mật của mạng LAN nội bộ."},{"key":"d","text":"Lắp đặt một Access Point và kết nối nó với Switch đã có để cung cấp mạng Wi-Fi riêng cho phòng họp và khách."}]'::jsonb),
  ('359877bb-9dd1-4719-ab12-4e0e6291fa9b'::uuid, '12-F-CS', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'cs'::public.topic_track, '> 📝 **Đề thi thử các tỉnh / sở:** NGHỆ AN - LẦN 1 - 2024 - 2025

Trong đợt ủng hộ các tỉnh thành khu vực phía Bắc bị ảnh hưởng của bão Yagi, Trung ương Mặt trận tổ quốc Việt Nam đã công bố sao kê tiền ủng hộ thông qua tài khoản của các ngân hàng là một hình thức công khai, minh bạch về huy động các nguồn lực của nhân dân. Trong đó công nghệ OCR (Optical Character Recognition -Nhận dạng ký tự quang học) là công nghệ giúp chuyển đổi hình ảnh chứa văn bản (như các tài liệu được quét, hình ảnh chụp từ sách, hóa đơn, sao kê) thành văn bản kỹ thuật số đã được áp dụng để tự động hóa quá trình xử lý sao kê ngân hàng.
Một số bạn học sinh đưa ra các phát biểu sau:', '[{"key":"a","text":"Học máy tích hợp vào OCR có thể được huấn luyện để phát hiện các mẫu giao dịch bất thường trong sao kê ngân hàng, từ đó giúp phát hiện gian lận tài chính."},{"key":"b","text":"OCR là công nghệ giúp nhận dạng và trích xuất thông tin từ sao kê ngân hàng bằng cách quét các tài liệu sao kê giấy hoặc ảnh chụp."},{"key":"c","text":"Hệ thống OCR có thể tự động nhận diện chính xác thông tin từ mọi loại sao kê mà không cần được huấn luyện với dữ liệu mẫu từ các định dạng sao kê khác nhau."},{"key":"d","text":"Học máy chỉ có thể hoạt động trên các sao kê được in rõ ràng và không hoạt động được trên các sao kê có chất lượng hình ảnh thấp."}]'::jsonb),
  ('3ee3bab9-4962-403c-ac66-f6bdcd8d8616'::uuid, '11-F-ICT', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'ict'::public.topic_track, '> 📝 **Đề thi thử các tỉnh / sở:** NGHỆ AN - LẦN 1 - 2024 - 2025

Để hỗ trợ quản lý hoạt động bán hàng online, một cơ sở dữ liệu quan hệ được xây dựng với 4 bảng như sau:
SANPHAM (idSanpham, tenSanpham, Gianhap, Giaban, Soluong) lưu thông tin các sản phẩm được bán trên website: mã sản phẩm, tên sản phẩm, giá nhập, giá bán, và số lượng có trong kho.
KHACHHANG (idKhachhang, Hoten, Diachi) lưu thông tin người mua hàng: mã khách hàng, họ tên, Địa chỉ.
DONHANG (idDonhang, idKhachhang, ngayDathang) lưu thông tin mỗi đơn hàng được đặt: mã đơn hàng, mã khách hàng, ngày đặt hàng.
CHITIETDONHANG (idSanpham, idDonhang, soLuongmua) lưu chi tiết sản phẩm được đặt trong từng đơn hàng: Mã sản phẩm, Mã đơn hàng và số lượng mua.
Một số bạn học sinh đưa ra các ý kiến về việc khai thác cơ sở dữ liệu trên như sau:
SELECT SANPHAM.tenSanpham, CHITIETDONHANG.soLuongmua
FROM CHITIETDONHANG
INNER JOIN SANPHAM ON CHITIETDONHANG.idSanpham = SANPHAM.idSanpham;', '[{"key":"a","text":"Khi một đơn hàng được đặt thành công, ít nhất 3 bảng cần được cập nhật là: DONHANG, CHITIETDONHANG và SANPHAM."},{"key":"b","text":"Có thể có nhiều đơn hàng (DONHANG) khác nhau cùng có một idKhachhang."},{"key":"c","text":"Câu lệnh SQL sau liệt kê tên sản phẩm và số lượng mua trong các đơn hàng."},{"key":"d","text":"Bảng CHITIETDONHANG có thể chứa thông tin về một sản phẩm chưa có trong bảng SANPHAM."}]'::jsonb),
  ('d2fe577c-9dae-493a-a042-f767d2a40e4b'::uuid, '12-B', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📝 **Đề thi thử các tỉnh / sở:** NGHỆ AN - LẦN 1 - 2024 - 2025

Bình đang thực hiện một bài tập nhóm cùng một số học sinh khác trong lớp. Các bạn đã thực hiện họp trao đổi tại nhà của Bình và thực hiện kết nối máy tính xách tay với ti vi thông minh (được trang bị đầy đủ các chuẩn kết nối) để cả nhóm cùng trao đổi dễ dàng hơn.
Sau đây là một số nhận xét về việc kết nối giữa hai thiết bị của các học sinh trong nhóm:', '[{"key":"a","text":"Sau khi kết nối, âm thanh trên máy tính sẽ chỉ có thể phát ra từ ti vi thông minh."},{"key":"b","text":"Có thể thực hiện kết nối với ti vi thông minh mà không cần dùng dây kết nối."},{"key":"c","text":"Có thể thực hiện kết nối thông qua cổng USB trên ti vi thông minh."},{"key":"d","text":"Nếu hai thiết bị được kết nối thông qua Wi-fi từ Access Point, hình ảnh chiếu ở trên màn hình máy tính sẽ có hiện tượng đứng hình nếu tốc độ Wi-fi chậm."}]'::jsonb),
  ('81cec0ff-adea-40a8-acbb-8bd37fe70d9d'::uuid, '12-G', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📝 **Đề thi thử các tỉnh / sở:** Ma de 0901

Trong quy trình phát triển sản phẩm công nghệ, sự khác biệt cơ bản về mục tiêu công việc giữa nhà thiết kế (designer) và lập trình viên (developer) là:', '[{"key":"A","text":"Nhà thiết kế (designer) ưu tiên việc viết tài liệu hướng dẫn sử dụng sản phẩm, trong khi lập trình viên (developer) ưu tiên việc tìm kiếm khách hàng và quảng bá thương hiệu trên các nền tảng mạng xã hội."},{"key":"B","text":"Nhà thiết kế (designer) chịu trách nhiệm chính về việc phát triển các tính năng phần cứng, trong khi lập trình viên (developer) chịu trách nhiệm về việc bảo mật thông tin và quản trị cơ sở dữ liệu số."},{"key":"C","text":"Nhà thiết kế (designer) tập trung vào việc kiểm thử các lỗi bảo mật của ứng dụng, trong khi lập trình viên (developer) tập trung vào việc xây dựng các bộ quy chuẩn về bộ nhận diện thương hiệu doanh nghiệp."},{"key":"D","text":"Nhà thiết kế (designer) tập trung vào việc tối ưu hóa trải nghiệm thị giác và cấu trúc tương tác, trong khi lập trình viên (developer) tập trung vào việc xây dựng logic mã nguồn và tính ổn định của hệ thống."}]'::jsonb),
  ('643b749a-cfd3-40cc-a8f8-6d1f1b9ea6cd'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📝 **Đề thi thử các tỉnh / sở:** Ma de 0901

Bộ chọn CSS nào sau đây áp dụng định dạng phông chữ "Arial" cho tất cả các tiêu để <h1> trong trang web?', '[{"key":"A","text":"header {font-family: Arial;}"},{"key":"B","text":"all h1 {font-family: arial;}"},{"key":"C","text":"h1 {font: Arial;}"},{"key":"D","text":"h1 {font-family: Arial;}"}]'::jsonb),
  ('cfe25e4e-bacb-40df-a3d3-25c4e7ef6f62'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📝 **Đề thi thử các tỉnh / sở:** Ma de 0901

Khai báo CSS nào sau đây tạo đường viền màu đỏ, kiểu "double", dày 2px cho một phần tử?', '[{"key":"A","text":"element {border style: double; border color: red; border width: 2px;}"},{"key":"B","text":"element {border-width: 2px; border-style: solid; border-color: red;}"},{"key":"C","text":"element {border: 2px double red;}"},{"key":"D","text":"element {border: red; double; 2px;}"}]'::jsonb),
  ('e7bfb6b2-8571-481d-a3ba-e83d552933c1'::uuid, '12-B', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 📝 **Đề thi thử các tỉnh / sở:** Ma de 0901

Một trường học muốn lắp đặt hệ thống mạng cho phòng máy tính sao cho các máy tính có thể chia sẻ dữ liệu nội bộ tốc độ cao và dùng chung một đường truyền Internet. Cách kết nối nào sau đây là tối ưu nhất?', '[{"key":"A","text":"Kết nối mỗi máy tính với một Modem riêng biệt nhằm đảm bảo tốc độ truy cập Internet độc lập và ổn định."},{"key":"B","text":"Dùng cáp quang kết nối trực tiếp từng máy tính với nhau thành một vòng tròn khép kín để truyền tin."},{"key":"C","text":"Sử dụng duy nhất một Access Point công suất lớn để tất cả máy tính thu sóng Wi-Fi từ nhà cung cấp."},{"key":"D","text":"Kết nối tất cả máy tính vào một Switch trung tâm, sau đó kết nối Switch đó với Router/Modem mạng."}]'::jsonb),
  ('90da77d4-53d4-4b74-a2b2-2a7739753539'::uuid, '12-A', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📝 **Đề thi thử các tỉnh / sở:** Ma de 0901

Đặc điểm nào sau đây là sự khác biệt bản chất giữa trí tuệ nhân tạo (AI) và phần mềm máy tính truyền thống trong việc xử lý các bài toán không có quy trình cố định?', '[{"key":"A","text":"AI sở hữu khả năng kết nối mạng diện rộng để tìm kiếm sự hỗ trợ trực tiếp từ con người."},{"key":"B","text":"AI sở hữu bộ nhớ lớn giúp lưu trữ và truy xuất khối lượng khổng lồ các đáp án có sẵn."},{"key":"C","text":"AI sở hữu các thuật toán học máy giúp tự rút ra quy luật từ dữ liệu thay vì lập trình cứng."},{"key":"D","text":"AI sở hữu tốc độ tính toán các phép tính số học phức tạp nhanh hơn máy tính thông thường."}]'::jsonb),
  ('67cd6843-0310-4193-aacb-ab239292d406'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📝 **Đề thi thử các tỉnh / sở:** Ma de 0901

Đặc trưng nào sau đây của AI thể hiện khả năng máy tính có thể tự cải thiện hiệu suất dựa trên dữ liệu đã trải qua?', '[{"key":"A","text":"Khả năng hiểu ngôn ngữ tự nhiên."},{"key":"B","text":"Khả năng học."},{"key":"C","text":"Khả năng điều khiển thiết bị ngoại vi."},{"key":"D","text":"Khả năng quan sát và nhận dạng."}]'::jsonb),
  ('f8fc64b1-4f0f-4183-a559-934b4507ef0f'::uuid, '12-F', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 📝 **Đề thi thử các tỉnh / sở:** Ma de 0901

Cho đoạn mã HTML và CSS sau:
<style>
.box {
width: 200px;
height: 100px;
background-color: lightgreen;
border: 2px solid black;
}
</style>
<div class="box">
Nội dung
</div>
Kết quả nào sau đây đúng khi hiển thị trang web?', '[{"key":"A","text":"Một khối hình chữ nhật có nền trắng, viền đen và toàn bộ phần chữ bên trong có màu xanh nhạt."},{"key":"B","text":"Một khối hình chữ nhật màu xanh nhạt có kích thước 200px x 100px nhưng không có viền do thiếu thuộc tính border-style."},{"key":"C","text":"Một dòng chữ \"Nội dung\" có màu xanh nhạt và một đường kẻ đen gạch chân bên dưới với độ dài 200px."},{"key":"D","text":"Một khối hình chữ nhật màu xanh nhạt, viền đen, kích thước 200px x 100px chứa chữ \"Nội dung\"."}]'::jsonb),
  ('cd48983c-4940-43dc-a1fc-2e5bfb554fb0'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📝 **Đề thi thử các tỉnh / sở:** Ma de 0901

Cặp thẻ nào sau đây được dùng để khai báo phần tử gốc (root element) của một tài liệu HTML?', '[{"key":"A","text":"<body> ... </body>"},{"key":"B","text":"<title> ... </title>"},{"key":"C","text":"<head> ... </head>"},{"key":"D","text":"<html> ... </html>"}]'::jsonb),
  ('4a44d543-4110-4b24-a0cf-f6be30e2e099'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📝 **Đề thi thử các tỉnh / sở:** Ma de 0901

Trong CSS, thuộc tính nào dùng để thiết lập đường viền cho phần tử?', '[{"key":"A","text":"margin"},{"key":"B","text":"border"},{"key":"C","text":"padding"},{"key":"D","text":"background"}]'::jsonb),
  ('d70c0973-1fe7-47dc-ae74-11f3aa1e2fbf'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📝 **Đề thi thử các tỉnh / sở:** Ma de 0901

Cho đoạn mã HTML sau:
<form method="POST" enctype="multipart/form-data">
<input type="file" name="myfile">
</form>
Phương án nào sau đây đúng về chức năng của đoạn mã trên?', '[{"key":"A","text":"Tải tệp vào trang web chứa biểu mẫu."},{"key":"B","text":"Gửi văn bản từ biểu mẫu đến máy chủ."},{"key":"C","text":"Tạo hộp nhập văn bản nhiều dòng."},{"key":"D","text":"Chọn tệp và cho phép gửi tệp lên máy chủ."}]'::jsonb),
  ('8774aa7b-570e-4218-ac45-bd6ad77b00e9'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📝 **Đề thi thử các tỉnh / sở:** Ma de 0901

Trong một hệ thống lái xe tự động, việc AI phân tích luồng video để xác định khoảng cách và dự đoán hành vi người đi bộ là sự kết hợp của:', '[{"key":"A","text":"Công nghệ xử lý âm thanh kỹ thuật số, thực tế ảo tăng cường và kỹ thuật in ba chiều."},{"key":"B","text":"Công nghệ xử lý ngôn ngữ tự nhiên, quản trị cơ sở dữ liệu và hệ thống lưu trữ đám mây."},{"key":"C","text":"Công nghệ thị giác máy tính, khả năng suy luận logic và các hệ thống điều khiển tự động."},{"key":"D","text":"Công nghệ thị giác máy tính, phân tích dữ liệu lớn và các hệ thống lưu trữ trực tuyến."}]'::jsonb),
  ('eea87e96-48e9-413a-af11-3882cbf9620e'::uuid, '12-D', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📝 **Đề thi thử các tỉnh / sở:** Ma de 0901

Theo quy định của pháp luật Việt Nam (Luật An ninh mạng), hành vi nào sau đây là hành vi bị nghiêm cấm thực hiện trên không gian mạng?', '[{"key":"A","text":"Sử dụng các công cụ tìm kiếm để tra cứu thông tin phục vụ cho mục đích học tập và nghiên cứu."},{"key":"B","text":"Tham gia vào các hội nhóm trực tuyến có cùng sở thích về thể thao, âm nhạc hoặc nghệ thuật."},{"key":"C","text":"Phát tán thông tin sai sự thật gây hoang mang trong nhân dân, gây thiệt hại cho hoạt động kinh tế - xã hội."},{"key":"D","text":"Đăng tải thông tin cá nhân của bản thân lên các nền tảng mạng xã hội để kết nối bạn bè."}]'::jsonb),
  ('656a1f1e-be69-473c-a092-1bf5cbf7ab99'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📝 **Đề thi thử các tỉnh / sở:** Ma de 0901

Mã HTML nào sau đây thêm video movie.mp4 với kích thước 400x300px vào trang web?', '[{"key":"A","text":"<video src=\"movie.mp4\" size=\"400x300\">"},{"key":"B","text":"<video src=\"movie.mp4\" width=\"400\" height=\"300\" controls></video>"},{"key":"C","text":"<video source=\"movie.mp4\" width=\"400\" height=\"300\"></video>"},{"key":"D","text":"<video \"movie.mp4\" width=\"400px\" height=\"300px\">"}]'::jsonb),
  ('31ad358e-01ed-4833-a153-2a03f012cb81'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📝 **Đề thi thử các tỉnh / sở:** Ma de 0901

Trong các loại môi trường truyền dẫn sau đây, loại nào sử dụng ánh sáng để truyền tải dữ liệu?', '[{"key":"A","text":"Sóng vô tuyến."},{"key":"B","text":"Cáp đồng trục."},{"key":"C","text":"Cáp đồng xoắn đôi."},{"key":"D","text":"Cáp quang."}]'::jsonb),
  ('738fd158-8fda-4b5a-af79-d8270926c6c8'::uuid, '12-B', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📝 **Đề thi thử các tỉnh / sở:** Ma de 0901

Trong mô hình TCP/IP, việc chia tách thành hai giao thức riêng biệt TCP và IP nhằm mục đích phân định chức năng nào sau đây?', '[{"key":"A","text":"TCP chịu trách nhiệm kiểm soát lỗi và tính toàn vẹn, còn IP chịu trách nhiệm đánh địa chỉ và định tuyến."},{"key":"B","text":"TCP chỉ hỗ trợ các loại mạng truyền dẫn có dây, còn IP chỉ hỗ trợ các loại mạng truyền dẫn không dây."},{"key":"C","text":"TCP quản lý các kết nối vật lý như cáp và sóng, còn IP quản lý các chương trình phần mềm ứng dụng."},{"key":"D","text":"IP đảm bảo dữ liệu không bị thất lạc khi truyền, còn TCP chỉ thực hiện nhiệm vụ tăng tốc độ đường truyền."}]'::jsonb),
  ('73af5b81-f293-4164-a5d7-b0867d2e1140'::uuid, '12-D', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📝 **Đề thi thử các tỉnh / sở:** Ma de 0901

Khi một thành viên đăng bài tố cáo doanh nghiệp xả thải gây ô nhiễm kèm hình ảnh chưa rõ nguồn gốc, để đảm bảo đúng trách nhiệm pháp lý và quy tắc cộng đồng quản trị viên nhóm (Admin) nên xử lý?', '[{"key":"A","text":"Chỉnh sửa nội dung bài viết theo ý mình để giảm bớt tính gay gắt của các từ ngữ tố cáo rồi mới cho phép đăng tải công khai trên nhóm."},{"key":"B","text":"Để bài viết tiếp tục hiển thị nhằm tạo sức ép dư luận giúp bảo vệ môi trường, đồng thời kêu gọi mọi người cùng chia sẻ rộng rãi."},{"key":"C","text":"Xóa bài viết ngay lập tức và khóa tài khoản của thành viên đó để tránh mọi rắc rối pháp lý có thể liên quan đến bản thân quản trị viên."},{"key":"D","text":"Tạm ẩn bài viết và yêu cầu người đăng cung cấp bằng chứng xác thực hoặc nguồn tin từ cơ quan chức năng trước khi cho phép hiển thị lại."}]'::jsonb),
  ('a1f88799-a6a5-4821-a2e6-d9e0a1053d22'::uuid, '12-D', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📝 **Đề thi thử các tỉnh / sở:** Ma de 0901

Theo quy định về đạo đức và pháp luật trong môi trường số, hành vi nào sau đây được coi là chuẩn mực khi sử dụng các sản phẩm trí tuệ do AI tạo ra?', '[{"key":"A","text":"Chia sẻ rộng rãi các sản phẩm này lên mạng xã hội mà không cần thực hiện bất kỳ bước kiểm chứng thông tin nào."},{"key":"B","text":"Thực hiện ghi chú rõ ràng về nguồn gốc và sự tham gia của công cụ AI trong quá trình hình thành tác phẩm."},{"key":"C","text":"Sử dụng các sản phẩm này để thay thế hoàn toàn cho các tài liệu tham khảo chính thống trong mọi nghiên cứu."},{"key":"D","text":"Tự ý chỉnh sửa nội dung và công bố dưới danh nghĩa cá nhân để tăng uy tín trong các hoạt động học thuật."}]'::jsonb),
  ('2730597b-42e4-4233-ab5c-9bcd4bb2e2ac'::uuid, '12-B', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📝 **Đề thi thử các tỉnh / sở:** Ma de 0901

Một lập trình viên sở hữu một máy tính để bàn (Desktop) kết nối mạng qua dây cáp (Ethernet) và một máy tính xách tay (Laptop) kết nối qua Wi-Fi. Cả hai thiết bị đều kết nối chung vào một thiết bị Modem Wi-Fi (Gateway). Lập trình viên này muốn thiết lập một mạng cục bộ (LAN) để chia sẻ dữ liệu tốc độ cao giữa hai máy mà không cần dùng ổ cứng ngoài. Một bạn học sinh đã đưa ra các nhận định như sau:', '[{"key":"a","text":"Để kiểm tra xem hai máy đã thông suốt về mặt kết nối hay chưa, lập trình viên có thể sử dụng lệnh ping từ máy này sang địa chỉ IP của máy kia."},{"key":"b","text":"Mặc dù một máy dùng dây cáp và một máy dùng Wi-Fi, chúng vẫn có thể \"thấy\" nhau vì cùng nhận địa chỉ IP từ một lớp mạng do Modem cấp phát."},{"key":"c","text":"Các thiết bị như Desktop và Laptop trong tình huống trên được gọi là các thiết bị đầu cuối (End Devices) trong mạng máy tính."},{"key":"d","text":"Nếu Desktop muốn chia sẻ một thư mục cho Laptop, lập trình viên chỉ cần cắm thêm một sợi dây cáp mạng trực tiếp giữa hai máy là đủ, không cần cấu hình thêm phần mềm."}]'::jsonb),
  ('ab0aeb99-4042-498d-ae3f-94f1fffbca33'::uuid, '11-F', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📝 **Đề thi thử các tỉnh / sở:** Ma de 0901

Thành phố X vận hành hệ thống trạm sạc xe điện tự động. Cơ sở dữ liệu của hệ thống bao gồm ba bảng chính: Tram_Sac (Ma_tram, Dia_chi, Loai_tru), Khach_Hang (Ma_khach, Ho_ten, So_dien_thoai) và Giao_Dich (Ma_GD, Ma_khach, Ma_tram, So_dien_nang, Thanh_tien). Để quản lý vận hành, hệ thống quy định: Khách hàng chỉ được xem lịch sử sạc của mình, trong khi quản trị viên hệ thống có quyền điều chỉnh đơn giá và cấu hình kỹ thuật. Hãy xác định tính Đúng/Sai của các nhận định sau:', '[{"key":"a","text":"Việc thiết lập quyền \"chỉ xem\" cho khách hàng và quyền \"điều chỉnh\" cho quản trị viên là chức năng kiểm soát truy cập của hệ quản trị cơ sở dữ liệu nhằm bảo mật thông tin."},{"key":"b","text":"Khi một trạm sạc được nâng cấp từ \"Sạc thường\" lên \"Sạc siêu nhanh\", nhân viên kỹ thuật cần thực thi câu lệnh SQL bắt đầu bằng từ khóa ALTER TABLE để cập nhật lại giá trị tại cột Loai_tru của trạm đó trong bảng Tram_Sac."},{"key":"c","text":"Trong bảng Giao_Dich, trường Ma_khach được gọi là khóa ngoài vì nó vừa giúp liên kết dữ liệu với bảng Khach_Hang, vừa có vai trò định danh duy nhất cho mỗi bản ghi giao dịch sạc xe."},{"key":"d","text":"Để tìm danh sách họ tên những khách hàng đã từng thực hiện giao dịch sạc xe tại hệ thống, ta có thể sử dụng câu lệnh SQL:"}]'::jsonb),
  ('bdd68c0d-193a-431c-a326-90dd144ec5e2'::uuid, '12-F-CS', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'cs'::public.topic_track, '> 📝 **Đề thi thử các tỉnh / sở:** Ma de 0901

Một nền tảng xem phim trực tuyến muốn xây dựng hệ thống tự động nhận diện thể loại phim (Hành động, Hài hước, Kinh dị) dựa trên tóm tắt nội dung văn bản. Nhóm phát triển đã thu thập 20.000 tóm tắt phim và gán nhãn thể loại tương ứng cho từng bộ phim để huấn luyện mô hình. Sau khi thảo luận, nhóm đưa ra các nhận định sau:', '[{"key":"a","text":"Danh sách các thể loại phim đã gán nhãn đóng vai trò là dữ liệu đầu ra mong muốn (target labels) trong quá trình huấn luyện."},{"key":"b","text":"Việc loại bỏ các từ dừng (stop words) như \"và\", \"là\", \"của\" trong tóm tắt phim là một bước tiền xử lý dữ liệu không cần thiết và làm mất đi độ chính xác của mô hình."},{"key":"c","text":"Phương pháp học máy được áp dụng trong trường hợp này thuộc loại Học không giám sát (Unsupervised Learning) vì mô hình phải tự khám phá các đặc điểm của phim."},{"key":"d","text":"Sau khi mô hình được huấn luyện thành công, nó có thể dự đoán thể loại cho một bộ phim mới chưa từng xuất hiện trong tập dữ liệu ban đầu chỉ dựa trên tóm tắt của phim đó."}]'::jsonb),
  ('8db63f3f-ee85-4b02-a075-4b20647921bc'::uuid, '12-F-ICT', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'ict'::public.topic_track, '> 📝 **Đề thi thử các tỉnh / sở:** Ma de 0901

Một nhóm học sinh dự định dùng phần mềm tạo trang web để xây dựng một "Thư viện số" cho lớp. Website dự kiến có các trang: Sách giáo khoa, Tài liệu tham khảo và Góc sáng tạo. Nhóm muốn tích hợp các công cụ lưu trữ đám mây và tính năng tương tác để các thành viên có thể cùng đóng góp nội dung. Trong quá trình thiết lập cấu trúc và tính năng, các bạn có các nhận định sau:', '[{"key":"a","text":"Việc sử dụng tính năng \"Phân quyền chỉnh sửa\" (Editor permissions) trên phần mềm tạo trang web giúp nhiều người có thể cùng thiết kế nội dung trên một website tại các thời điểm khác nhau."},{"key":"b","text":"Để tối ưu hóa tốc độ tải trang khi trình bày danh mục \"Sách giáo khoa\", thay vì tải lên hàng trăm tệp PDF trực tiếp, người dùng nên lưu trữ tệp trên Google Drive rồi sử dụng tính năng \"Nhúng\" (Embed) hoặc tạo liên kết từ thư mục đó vào trang web."},{"key":"c","text":"Khi đã chọn một chủ đề cho website, phần mềm tạo trang web sẽ khóa toàn bộ các tùy chỉnh về phông chữ và kiểu đường kẻ để đảm bảo tính thống nhất của mẫu."},{"key":"d","text":"Phần mềm tạo trang web cung cấp các thành phần có sẵn như trình phát video, bản đồ, biểu mẫu để người dùng kéo thả vào trang web mà không cần viết mã lệnh."}]'::jsonb),
  ('a5e1d4ac-b960-4683-af88-d4cd3cacca65'::uuid, '11-F-ICT', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'ict'::public.topic_track, '> 📝 **Đề thi thử các tỉnh / sở:** Ma de 0901

Một công ty nông nghiệp số triển khai hệ thống quản lý việc thu mua nông sản từ các trang trại và phân phối đến các cửa hàng. Dữ liệu được tổ chức thành 3 bảng trong CSDL quan hệ như sau:
TRANGTRAI (maTT, tenTT, diaChi, maVung): Mỗi trang trại có một mã duy nhất, thuộc về một vùng sinh thái nhất định.
SANPHAM (maSP, tenSP, donViTinh): Danh mục các loại nông sản (ví dụ: Cam, Bưởi, Gạo...).
PHIEUNHAP (soPhieu, maTT, maSP, ngayNhap, soLuong): Lưu nhật ký mỗi lần thu mua sản phẩm từ các trang trại. Một trang trại có thể cung cấp nhiều loại sản phẩm trong cùng một ngày hoặc nhiều ngày khác nhau.
Sau khi nghiên cứu về việc thiết lập và khai thác CSDL này, các bạn học sinh đưa ra các ý kiến sau:', '[{"key":"a","text":"Để thống kê “Tổng số lượng từng loại sản phẩm đã thu mua từ mỗi vùng sinh thái”, một học sinh viết câu lệnh SQL sau: SELECT maVung, tenSP, SUM(soLuong)FROM TRANGTRAI,SANPHAM, PHIEUNHAP WHERE TRANGTRAI.maTT = PHIEUNHAP.maTT AND SANPHAM.maSP = PHIEUNHAP.maSP GROUP BY maVung, soluong;"},{"key":"b","text":"Trong bảng PHIEUNHAP, ta có thể chọn trường maTT làm khóa chính để đảm bảo không có hai phiếu nhập nào trùng nhau về trang trại."},{"key":"c","text":"Để đảm bảo tính toàn vẹn dữ liệu, khi thiết lập mối quan hệ (Relationship), ta cần liên kết trường maTT của bảng TRANGTRAI với trường maTT của bảng PHIEUNHAP, và trường maSP của bảng SANPHAM với trường maSP của bảng PHIEUNHAP."},{"key":"d","text":"Việc chia dữ liệu thành 3 bảng như trên nhằm mục đích hạn chế dư thừa dữ liệu và đảm bảo tính nhất quán hơn so với việc lưu tất cả vào một bảng duy nhất."}]'::jsonb)
) AS v(id, topic_code, question_type, cognitive_level, track, content_md, options)
JOIN public.topics t ON t.code = v.topic_code
ON CONFLICT (id) DO NOTHING;

INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
SELECT v.question_id, v.correct_answer, v.explanation_md
FROM (VALUES
  ('0429fe1c-bfb4-42c4-a425-c9553f00d4fe'::uuid, '{"answer":"D"}'::jsonb, 'Các khả năng đặc trưng của AI gồm học, hiểu ngôn ngữ, suy luận, nhận thức và giải quyết vấn đề; luyện thể hình không phải là đặc trưng của AI.'),
  ('b213b00f-e056-41c3-a257-7437814b3076'::uuid, '{"answer":"C"}'::jsonb, 'Sao lưu dữ liệu ra thiết bị nhớ ngoài chỉ là thao tác quản lí dữ liệu thông thường, không ứng dụng AI trong giáo dục.'),
  ('7a16873f-a21d-4dde-aed2-0b104ca60979'::uuid, '{"answer":"A"}'::jsonb, 'AI hỗ trợ lập trình nhưng không khiến tất cả lập trình viên mất việc; các phương án B, C, D đều là nguy cơ thực tế của AI.'),
  ('c1f37921-96b4-4871-a812-4b6c3b71b262'::uuid, '{"answer":"A"}'::jsonb, 'LAN (Local Area Network) là mạng cục bộ kết nối các thiết bị trong phạm vi địa lí nhỏ.'),
  ('a3c1e051-e044-4e9c-afe5-6ecf5e0892c7'::uuid, '{"answer":"A"}'::jsonb, 'CSS ngoài được liên kết bằng thẻ `<link href="tentep.css" rel="stylesheet">` đặt trong phần `<head>`.'),
  ('e8836326-cbf2-480f-ac8b-add1579f7d4d'::uuid, '{"answer":"A"}'::jsonb, 'Thẻ `<a>` dùng thuộc tính `href` để chỉ định địa chỉ URL đích của liên kết.'),
  ('43421c4f-8883-41b7-aea2-f62ed5113a1d'::uuid, '{"answer":"B"}'::jsonb, 'Dấu chấm `.mark` là bộ chọn lớp (class selector), áp dụng cho mọi phần tử có thuộc tính `class="mark"`.'),
  ('1a24c454-2b68-404b-ad86-66d8c6cc8b59'::uuid, '{"answer":"B"}'::jsonb, 'Tôn trọng quyền riêng tư của người khác là biểu hiện của giao tiếp văn minh, nhân văn trên không gian mạng.'),
  ('b3a4d2c1-8bea-4358-a161-b3d33554f09b'::uuid, '{"answer":"B"}'::jsonb, 'Hình ảnh cá nhân thuộc quyền riêng tư và thông tin cá nhân; tự ý đăng tải khi chưa được đồng ý là xâm phạm bảo mật thông tin cá nhân.'),
  ('db777da5-92cb-4df1-ac51-ad9760be36ce'::uuid, '{"answer":"A"}'::jsonb, 'Quản trị mạng chịu trách nhiệm cài đặt, giám sát và bảo đảm hệ thống mạng hoạt động ổn định, an toàn.'),
  ('c9701169-e330-4a72-ac57-acf3127682df'::uuid, '{"answer":"A"}'::jsonb, 'Sự phổ biến rộng rãi của máy tính và thiết bị số trong mọi lĩnh vực đời sống làm tăng mạnh nhu cầu sửa chữa, bảo trì.'),
  ('0cbed824-fe66-4fe2-ab4a-c9e4c7ef3537'::uuid, '{"a":true,"b":true,"c":false,"d":false}'::jsonb, 'a) Đúng: Switch kết nối các máy tính tạo mạng LAN mỗi phòng. b) Đúng: Router thực hiện định tuyến giữa các mạng LAN và Internet. c) Sai: quyền `read` chỉ cho phép đọc, muốn sửa phải cấp quyền `change`/`write` hoặc `full control`. d) Sai: thứ tự kết nối đúng phải là Máy tính → Switch → Router → Modem → ISP.'),
  ('3522d998-025f-428e-a2c5-5b59a1f007d5'::uuid, '{"a":true,"b":true,"c":false,"d":true}'::jsonb, 'a) Đúng: mỗi thuộc tính (trường) ứng với một cột của bảng. b) Đúng: quan hệ nhiều–nhiều giữa nhân viên và dự án dùng cặp khóa chính kết hợp `(MaDA, MaNV)`. c) Sai: lưu dữ liệu trên một máy chủ là hệ CSDL tập trung, không phải phân tán. d) Đúng: câu lệnh SQL nối hai bảng qua `MaNV` và lọc `MaDA = 1`.'),
  ('3e8f25b6-e2bb-48a8-a0a2-aa615facc6d8'::uuid, '{"a":true,"b":true,"c":false,"d":false}'::jsonb, 'a) Đúng: dữ liệu huấn luyện đã được chuyên gia gán nhãn sẵn nên là học có giám sát. b) Đúng: tự động phân cụm dữ liệu chưa gán nhãn là học không giám sát. c) Sai: bài toán phân loại tín dụng có tiêu chí rõ ràng, học có giám sát từ dữ liệu gán nhãn chuyên gia chính xác và tin cậy hơn phân cụm tự động. d) Sai: dữ liệu sinh trắc học khuôn mặt không phản ánh năng lực tài chính hay độ tin cậy tín dụng của khách hàng.'),
  ('dfb077a0-ba65-4cd1-a165-c1552eb7f741'::uuid, '{"a":false,"b":true,"c":false,"d":true}'::jsonb, 'a) Sai: hàm dùng vòng lặp `while` (tìm kiếm tuần tự), không gọi lại chính nó nên không phải đệ quy. b) Đúng: hàm truy cập phần tử qua chỉ số `a[i]` (mảng/danh sách), không dùng các phép toán push/pop của ngăn xếp. c) Sai: vòng lặp chạy tối đa `n` lần nên độ phức tạp thời gian là `O(n)`. d) Đúng: giá trị `9` không có trong `[2, 6, 3, 8]` nên hàm trả về `False`.'),
  ('9ffdc4af-c1ff-49fd-af11-fac7bae74680'::uuid, '{"a":true,"b":false,"c":true,"d":false}'::jsonb, 'a) Đúng: phần mềm tạo trang web cung cấp mẫu giao diện (theme) giúp tạo nhanh các trang. b) Sai: website thường được xuất bản lên máy chủ web/tên miền để chia sẻ qua đường dẫn URL, không phải chỉ gửi tệp `.html` qua email. c) Đúng: khối Bộ sưu tập/Băng chuyền hình ảnh dùng để trình bày nhiều ảnh gọn đẹp. d) Sai: cách tốt nhất là nhúng trực tiếp liên kết YouTube để tiết kiệm dung lượng lưu trữ và băng thông.'),
  ('f49e3dc6-6fc6-472a-ac8c-f18a235cc192'::uuid, '{"a":true,"b":true,"c":false,"d":true}'::jsonb, 'a) Đúng: Excel hỗ trợ trực quan hóa dữ liệu bằng biểu đồ rất thuận tiện. b) Đúng: dùng `SUM` trên cột `ThanhTien` tính được tổng tiền tất cả hóa đơn. c) Sai: bảng `THUOCBAN` không có cột `NgayBan`, phải liên kết thêm bảng `HOADON` mới tính được theo từng ngày. d) Đúng: `MaBN` ở `BENHNHAN`, liên kết qua `HOADON` (`MaBN`, `MaHD`) tới `THUOCBAN` (`TenThuoc`).'),
  ('acf3a2a5-3b88-480f-a6c0-37f4acd20b6f'::uuid, '{"a":true,"b":false,"c":true,"d":true}'::jsonb, 'a) Đúng: mảng 2D được tổ chức như mảng các hàng (mỗi hàng là mảng 1D). b) Sai: trong các ngôn ngữ kiểu tĩnh như C/C++, mảng tĩnh cần khai báo rõ kích thước. c) Đúng: mảng 2D tĩnh chiếm vùng nhớ liên tiếp có tổng dung lượng bằng số phần tử nhân kích thước mỗi phần tử. d) Đúng: mỗi phần tử được xác định duy nhất bởi cặp chỉ số (hàng, cột).'),
  ('d8ef801a-89db-4e95-a94d-20b2ab791a80'::uuid, '{"a":true,"b":false,"c":true,"d":false}'::jsonb, 'a) Đúng: hàm chỉ trả về `True` hoặc `False` (kiểu `bool`). b) Sai: vòng lặp chạy đến `i * i <= n` với bước nhảy 6 nên độ phức tạp là `O(√n)`, không phải `O(n²)`. c) Đúng: điều kiện `i * i <= n` tương đương `i <= √n`. d) Sai: nếu bỏ `n <= 1`, với `n = 1` hoặc `n ≤ 0` hàm sẽ trả về `True` (sai vì chúng không phải số nguyên tố).'),
  ('19454931-42fe-43c5-a010-47af0052136e'::uuid, '{"answer":"B"}'::jsonb, 'Trong Khoa học dữ liệu, vai trò cốt lõi của máy tính là xử lí và phân tích nhanh chóng các tập dữ liệu lớn.'),
  ('42ed2021-2f73-4a04-a1e9-3aed29708c93'::uuid, '{"answer":"B"}'::jsonb, 'Thuật toán hiệu quả giúp tối ưu hóa tốc độ và độ chính xác khi xử lí, phân tích các khối dữ liệu lớn.'),
  ('5f659a7c-2f1e-42d6-a968-d7c7a5ab3fd5'::uuid, '{"answer":"A"}'::jsonb, 'Trực quan hóa dữ liệu dùng máy tính tạo biểu đồ, đồ thị trực quan giúp con người dễ nhận ra xu hướng và mẫu dữ liệu.'),
  ('c591c432-d1c1-4373-aa1c-17b522e06b5d'::uuid, '{"answer":"A"}'::jsonb, 'Phân loại thư rác trên hàng tỉ email mỗi ngày là ví dụ điển hình của việc áp dụng thuật toán học máy xử lí dữ liệu lớn.'),
  ('814ce3cb-e54f-4a5e-abcf-05e2ebc691c6'::uuid, '{"answer":"A"}'::jsonb, 'Dự báo thời tiết yêu cầu tổng hợp và xử lí khối lượng dữ liệu khổng lồ từ vệ tinh, cảm biến và trạm khí tượng.'),
  ('9212e645-16c2-4858-af7a-4289949b6773'::uuid, '{"answer":"B"}'::jsonb, 'Dự đoán xu hướng mua hàng từ lịch sử giao dịch áp dụng thuật toán khai phá dữ liệu và học máy trong Khoa học dữ liệu.'),
  ('f8b8690a-18c1-4e24-a544-cfc2c0a3fac1'::uuid, '{"answer":"A"}'::jsonb, 'Python và R có hệ sinh thái thư viện phong phú (pandas, scikit-learn, ggplot...) phục vụ Khoa học dữ liệu.'),
  ('8d0fa1a9-ba2a-481b-a48e-7e01dc6d6556'::uuid, '{"answer":"A"}'::jsonb, 'Khoa học dữ liệu phân tích hồ sơ bệnh án, ảnh y khoa và dữ liệu gen giúp dự đoán nguy cơ bệnh tật và hỗ trợ chẩn đoán.'),
  ('3f8e5d41-a7d1-4ba9-ae1a-f7191e761f4e'::uuid, '{"answer":"B"}'::jsonb, 'Phân tích dữ liệu giúp doanh nghiệp nắm bắt xu hướng thị trường, hành vi khách hàng để ra quyết định dựa trên bằng chứng.'),
  ('f66d5d3f-52a0-40a6-a68a-a7e6989c10fa'::uuid, '{"answer":"A"}'::jsonb, 'Phân tích dữ liệu học tập giúp nhận diện điểm mạnh/yếu của học sinh và đề xuất lộ trình học cá nhân hóa.'),
  ('2151eec5-71ff-406d-ac0c-f01e27519e04'::uuid, '{"answer":"B"}'::jsonb, 'Hệ thống đề xuất phân tích lịch sử xem, mua và đánh giá để gợi ý sản phẩm/nội dung phù hợp với từng người dùng.'),
  ('94c6d467-62cd-47fc-a35c-bb114437a2a9'::uuid, '{"answer":"B"}'::jsonb, 'Microsoft Excel cung cấp các công cụ lọc trùng, chuẩn hóa, hàm thống kê và PivotTable để làm sạch và phân tích dữ liệu bảng.'),
  ('3ca192d9-d848-4d27-ae67-eaff663169e9'::uuid, '{"answer":"B"}'::jsonb, 'Thay thế giá trị thiếu bằng trung bình/trung vị (imputation) hoặc lọc bỏ bản ghi thiếu nghiêm trọng giúp dữ liệu sạch mà không làm sai lệch phân bố.'),
  ('0ba56580-282e-4b5b-aa57-0a5cfa21c32f'::uuid, '{"answer":"A"}'::jsonb, 'Chọn lọc đặc trưng (feature selection) tập trung vào các biến quan trọng giúp giảm chiều dữ liệu, tăng hiệu quả và tránh nhiễu.'),
  ('752ff72e-f513-4ecd-a84f-d1b594fd5167'::uuid, '{"answer":"B"}'::jsonb, 'Mô hình phân loại học máy học các đặc trưng của thư rác và thư thường để tự động gắn nhãn email mới.'),
  ('289544f1-cbee-464e-aedb-7edb0c422715'::uuid, '{"answer":"B"}'::jsonb, 'Học máy giúp hệ thống nhận dạng tiếng nói chuyển âm thanh giọng nói thành văn bản (Speech-to-Text) và hiểu yêu cầu người dùng.'),
  ('60c16ae8-1f08-439a-a58f-c2b4296f293d'::uuid, '{"answer":"B"}'::jsonb, 'Các mô hình học máy (như dịch máy nơ-ron) học từ kho ngữ liệu song ngữ để dịch văn bản tự nhiên giữa nhiều ngôn ngữ.'),
  ('b9715390-e675-4145-a13f-0ab9cd8a5c56'::uuid, '{"answer":"B"}'::jsonb, 'Thay vì lập trình tường minh từng quy tắc, học máy cho phép máy tính tự rút ra mô hình từ dữ liệu huấn luyện.'),
  ('881e660c-dea6-4439-a55a-5f733592ffa1'::uuid, '{"answer":"B"}'::jsonb, 'Huấn luyện mô hình là quá trình thuật toán học từ tập dữ liệu huấn luyện để tìm ra bộ tham số phù hợp nhất.'),
  ('047dc1eb-1ee4-4424-acfc-bc4811d675a2'::uuid, '{"answer":"A"}'::jsonb, 'Tập dữ liệu kiểm thử độc lập giúp đo khả năng tổng quát hóa và độ chính xác thực tế của mô hình học máy.'),
  ('d5cc3da5-6982-496f-af16-fff0f1467ee5'::uuid, '{"answer":"B"}'::jsonb, 'Chất lượng dữ liệu quyết định trực tiếp độ chính xác của mô hình học máy; việc thu thập và làm sạch dữ liệu thường tốn nhiều công sức nhất.'),
  ('ee1817f9-8ff6-4166-a11a-a202614b0d28'::uuid, '{"a":false,"b":true,"c":true,"d":false}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Sai; b) Đúng; c) Đúng; d) Sai.'),
  ('b24589b1-aace-4599-a3c4-98ff189accb5'::uuid, '{"a":false,"b":true,"c":false,"d":false}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Sai; b) Đúng; c) Sai; d) Sai.'),
  ('90983345-f0d9-4bad-a158-06e5f62e67ec'::uuid, '{"a":true,"b":true,"c":false,"d":false}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Đúng; b) Đúng; c) Sai; d) Sai.'),
  ('66449648-209f-4553-ac2e-208c074e9695'::uuid, '{"a":true,"b":false,"c":true,"d":false}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Đúng; b) Sai; c) Đúng; d) Sai.'),
  ('5a72fdff-1b85-4d44-a591-df1beb36c07a'::uuid, '{"a":true,"b":false,"c":true,"d":true}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Đúng; b) Sai; c) Đúng; d) Đúng.'),
  ('cf17ab69-3d56-4f29-a517-736aa258dc9d'::uuid, '{"a":false,"b":true,"c":true,"d":false}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Sai; b) Đúng; c) Đúng; d) Sai.'),
  ('69691dd7-4512-4285-a42f-e9017f95df1c'::uuid, '{"a":true,"b":true,"c":false,"d":false}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Đúng; b) Đúng; c) Sai; d) Sai.'),
  ('c8d6c598-5c1f-49ae-ad5f-8c33b9932add'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: <textarea></textarea>'),
  ('f678c26d-e1d5-424d-ab48-56ea48c38203'::uuid, '{"a":false,"b":false,"c":true,"d":true}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Sai; b) Sai; c) Đúng; d) Đúng.'),
  ('e215960a-0d11-40de-ac19-ad203687e76a'::uuid, '{"a":false,"b":false,"c":false,"d":true}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Sai; b) Sai; c) Sai; d) Đúng.'),
  ('359877bb-9dd1-4719-ab12-4e0e6291fa9b'::uuid, '{"a":true,"b":true,"c":false,"d":false}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Đúng; b) Đúng; c) Sai; d) Sai.'),
  ('3ee3bab9-4962-403c-ac66-f6bdcd8d8616'::uuid, '{"a":true,"b":true,"c":true,"d":false}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Đúng; b) Đúng; c) Đúng; d) Sai.'),
  ('d2fe577c-9dae-493a-a042-f767d2a40e4b'::uuid, '{"a":false,"b":true,"c":false,"d":true}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Sai; b) Đúng; c) Sai; d) Đúng.'),
  ('81cec0ff-adea-40a8-acbb-8bd37fe70d9d'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Nhà thiết kế (designer) tập trung vào việc tối ưu hóa trải nghiệm thị giác và cấu trúc tương tác, trong khi lập trình viên (developer) tập trung vào việc xây dựng logic mã nguồn và tính ổn định của hệ thống.'),
  ('643b749a-cfd3-40cc-a8f8-6d1f1b9ea6cd'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: h1 {font-family: Arial;}'),
  ('cfe25e4e-bacb-40df-a3d3-25c4e7ef6f62'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: element {border: 2px double red;}'),
  ('e7bfb6b2-8571-481d-a3ba-e83d552933c1'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Kết nối tất cả máy tính vào một Switch trung tâm, sau đó kết nối Switch đó với Router/Modem mạng.'),
  ('90da77d4-53d4-4b74-a2b2-2a7739753539'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: AI sở hữu các thuật toán học máy giúp tự rút ra quy luật từ dữ liệu thay vì lập trình cứng.'),
  ('67cd6843-0310-4193-aacb-ab239292d406'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Khả năng học.'),
  ('f8fc64b1-4f0f-4183-a559-934b4507ef0f'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Một khối hình chữ nhật màu xanh nhạt, viền đen, kích thước 200px x 100px chứa chữ "Nội dung".'),
  ('cd48983c-4940-43dc-a1fc-2e5bfb554fb0'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: <html> ... </html>'),
  ('4a44d543-4110-4b24-a0cf-f6be30e2e099'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: border'),
  ('d70c0973-1fe7-47dc-ae74-11f3aa1e2fbf'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Chọn tệp và cho phép gửi tệp lên máy chủ.'),
  ('8774aa7b-570e-4218-ac45-bd6ad77b00e9'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Công nghệ thị giác máy tính, khả năng suy luận logic và các hệ thống điều khiển tự động.'),
  ('eea87e96-48e9-413a-af11-3882cbf9620e'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Phát tán thông tin sai sự thật gây hoang mang trong nhân dân, gây thiệt hại cho hoạt động kinh tế - xã hội.'),
  ('656a1f1e-be69-473c-a092-1bf5cbf7ab99'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: <video src="movie.mp4" width="400" height="300" controls></video>'),
  ('31ad358e-01ed-4833-a153-2a03f012cb81'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Cáp quang.'),
  ('738fd158-8fda-4b5a-af79-d8270926c6c8'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: TCP chịu trách nhiệm kiểm soát lỗi và tính toàn vẹn, còn IP chịu trách nhiệm đánh địa chỉ và định tuyến.'),
  ('73af5b81-f293-4164-a5d7-b0867d2e1140'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Tạm ẩn bài viết và yêu cầu người đăng cung cấp bằng chứng xác thực hoặc nguồn tin từ cơ quan chức năng trước khi cho phép hiển thị lại.'),
  ('a1f88799-a6a5-4821-a2e6-d9e0a1053d22'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Thực hiện ghi chú rõ ràng về nguồn gốc và sự tham gia của công cụ AI trong quá trình hình thành tác phẩm.'),
  ('2730597b-42e4-4233-ab5c-9bcd4bb2e2ac'::uuid, '{"a":true,"b":true,"c":true,"d":false}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Đúng; b) Đúng; c) Đúng; d) Sai.'),
  ('ab0aeb99-4042-498d-ae3f-94f1fffbca33'::uuid, '{"a":true,"b":false,"c":false,"d":true}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Đúng; b) Sai; c) Sai; d) Đúng.'),
  ('bdd68c0d-193a-431c-a326-90dd144ec5e2'::uuid, '{"a":true,"b":false,"c":false,"d":true}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Đúng; b) Sai; c) Sai; d) Đúng.'),
  ('8db63f3f-ee85-4b02-a075-4b20647921bc'::uuid, '{"a":true,"b":true,"c":false,"d":true}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Đúng; b) Đúng; c) Sai; d) Đúng.'),
  ('a5e1d4ac-b960-4683-af88-d4cd3cacca65'::uuid, '{"a":false,"b":false,"c":true,"d":true}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Sai; b) Sai; c) Đúng; d) Đúng.')
) AS v(question_id, correct_answer, explanation_md)
JOIN public.questions q ON q.id = v.question_id
ON CONFLICT (question_id) DO NOTHING;

-- Batch 2 (75 câu)
INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
SELECT v.id, t.id, NULL, v.question_type, v.cognitive_level, v.track, v.content_md, v.options, false, true, false
FROM (VALUES
  ('222e14d5-1e06-491d-a7dd-26b4e75ca8d6'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📝 **Đề thi thử các tỉnh / sở:** Made 0501

Để tạo hệ thống có thể tự động trả lời câu hỏi của người dùng bằng giọng nói hoặc văn bản, công nghệ AI nào sau đây là phù hợp nhất?', '[{"key":"A","text":"Hệ thống thị giác máy tính dùng để nhận diện hình ảnh và đối tượng."},{"key":"B","text":"Hệ thống giám sát an ninh dùng để phát hiện và cảnh báo nguy cơ."},{"key":"C","text":"Hệ thống xử lí ngôn ngữ tự nhiên dùng trong trợ lý ảo."},{"key":"D","text":"Mạng nơ-ron nhân tạo dùng để học hỏi và rút trích tri thức từ dữ liệu."}]'::jsonb),
  ('a78ce892-5eb8-4c8e-acf7-8ca30ec11b1d'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📝 **Đề thi thử các tỉnh / sở:** Made 0501

Là nhà quản lý dự án và muốn dùng AI để tóm tắt biên bản họp dài 50 trang. Nhưng các biên bản này chứa thông tin bảo mật của công ty. Hành động nào an toàn và chuyên nghiệp nhất?', '[{"key":"A","text":"Sao chép toàn bộ nội dung vào AI miễn phí để tóm tắt."},{"key":"B","text":"Không dùng AI vì chắc chắn sẽ lộ dữ liệu."},{"key":"C","text":"Dùng AI dành cho doanh nghiệp có cam kết bảo mật dữ liệu."},{"key":"D","text":"Chia nhỏ tài liệu và nhờ bạn bè dùng tài khoản cá nhân tóm tắt."}]'::jsonb),
  ('291e5eb6-5c23-445b-ad25-91f39d4bef4c'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📝 **Đề thi thử các tỉnh / sở:** Made 0501

Phát biểu nào sau đây là ĐÚNG về địa chỉ IP tĩnh?', '[{"key":"A","text":"Là địa chỉ tự động thay đổi mỗi khi máy tính khởi động lại."},{"key":"B","text":"Là địa chỉ do người dùng hoặc quản trị viên thiết lập cố định cho thiết bị."},{"key":"C","text":"IP tĩnh giúp máy tính truy cập Internet nhanh hơn IP động."},{"key":"D","text":"Mọi máy tính cá nhân đều bắt buộc phải dùng IP tĩnh."}]'::jsonb),
  ('61d5413a-f377-46cc-aa67-94fe7de421ce'::uuid, '12-G', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📝 **Đề thi thử các tỉnh / sở:** Made 0501

Trong kỷ nguyên AI và tự động hóa, vì sao kỹ năng “học tập suốt đời” được xem là yếu tố quan trọng đối với người làm trong lĩnh vực Tin học?', '[{"key":"A","text":"Vì các chứng chỉ bằng cấp chuyên môn sẽ hết hạn giá trị sau mỗi 12 tháng."},{"key":"B","text":"Vì công nghệ thông tin thay đổi rất nhanh, đòi hỏi người lao động phải liên tục cập nhật kiến thức mới."},{"key":"C","text":"Vì các công ty công nghệ chỉ ưu tiên tuyển dụng những người đang đi học."},{"key":"D","text":"Vì việc học thêm nhiều kỹ năng mới sẽ giúp giảm bớt thời gian làm việc thực tế tại cơ quan."}]'::jsonb),
  ('4802125e-8278-4fa2-a191-b17bb115404d'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📝 **Đề thi thử các tỉnh / sở:** Made 0501

Giao thức nào trong bộ giao thức TCP/IP chịu trách nhiệm chia dữ liệu thành các gói tin và đảm bảo việc truyền tải tin cậy giữa hai thiết bị đầu cuối?', '[{"key":"A","text":"IP."},{"key":"B","text":"TCP."},{"key":"C","text":"HTTP."},{"key":"D","text":"FTP."}]'::jsonb),
  ('fc256228-0f69-429b-ae73-a3ac011d8f94'::uuid, '12-G', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 📝 **Đề thi thử các tỉnh / sở:** Made 0501

Một học sinh có năng khiếu về mỹ thuật, khả năng tư duy logic và mong muốn tạo ra các giao diện ứng dụng web thân thiện, dễ sử dụng. Nhóm nghề nghiệp nào sau đây phù hợp nhất?', '[{"key":"A","text":"Kỹ sư bảo trì phần cứng và mạng máy tính."},{"key":"B","text":"Chuyên gia quản trị cơ sở dữ liệu lớn."},{"key":"C","text":"Nhà thiết kế giao diện người dùng (UI/UX Designer)."},{"key":"D","text":"Chuyên viên an ninh mạng và phòng chống tội phạm công nghệ cao."}]'::jsonb),
  ('d862c239-d16a-4f09-a657-0f07ac513828'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📝 **Đề thi thử các tỉnh / sở:** Made 0501

Một mạng LAN nội bộ sử dụng dải địa chỉ 192.168.1.0 với Subnet Mask là 255.255.255.0. Thiết bị Router (Default Gateway) đã chiếm địa chỉ 192.168.1.1. Hỏi mạng này còn tối đa bao nhiêu địa chỉ IP khả dụng để cấp phát cho các máy tính khác?', '[{"key":"A","text":"253 địa chỉ."},{"key":"B","text":"254 địa chỉ."},{"key":"C","text":"255 địa chỉ."},{"key":"D","text":"256 địa chỉ."}]'::jsonb),
  ('af11d8b6-f36f-45ff-af5e-bd24b0468626'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📝 **Đề thi thử các tỉnh / sở:** Made 0501

Xét đoạn mã HTML: <img src="logo.png" alt="Logo của trường">. Thuộc tính src có vai trò gì?', '[{"key":"A","text":"Quy định kích thước hiển thị của hình ảnh."},{"key":"B","text":"Chỉ định tệp hình ảnh sẽ được hiển thị trên trang web."},{"key":"C","text":"Hiển thị văn bản khi người dùng nhấp vào hình ảnh."},{"key":"D","text":"Tạo liên kết từ hình ảnh đến trang web khác."}]'::jsonb),
  ('66a5851b-7afa-40b7-ae40-f8b073a605b1'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📝 **Đề thi thử các tỉnh / sở:** Made 0501

Loại AI nào hiện nay chỉ có thể thực hiện một nhiệm vụ cụ thể?', '[{"key":"A","text":"AI mạnh."},{"key":"B","text":"AI yếu."},{"key":"C","text":"Siêu trí tuệ nhân tạo."},{"key":"D","text":"AI tự nhận thức."}]'::jsonb),
  ('627fde16-6f2a-487b-a0be-250476e792fe'::uuid, '12-F', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 📝 **Đề thi thử các tỉnh / sở:** Made 0501

Muốn đổi màu chữ của đoạn văn thành màu đỏ ngay trong thẻ <p> mà không dùng thẻ <style>. Cách viết nào sau đây đúng?', '[{"key":"A","text":"<style> p { color: red; } </style>"},{"key":"B","text":"<p link=\"color: red;\">"},{"key":"C","text":"<p style=\"color: red;\">"},{"key":"D","text":"<css> p { color: red; } </css>"}]'::jsonb),
  ('b3bf1f56-64e7-4a31-a48f-d7e4db9d186b'::uuid, '12-A', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📝 **Đề thi thử các tỉnh / sở:** Made 0501

Vì sao sự phát triển của Trí tuệ nhân tạo (AI) có thể làm thay đổi cơ cấu việc làm trong xã hội?', '[{"key":"A","text":"Vì AI chỉ được áp dụng trong một số lĩnh vực hạn chế."},{"key":"B","text":"Vì AI có thể tự động hóa một số công việc, đồng thời tạo ra những nghề mới liên quan đến AI."},{"key":"C","text":"Vì AI có thể thay thế hoàn toàn con người trong mọi ngành nghề."},{"key":"D","text":"Vì AI không ảnh hưởng đến nhu cầu lao động của con người."}]'::jsonb),
  ('d1dd754e-70e6-42f4-a321-926a60b17ce4'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📝 **Đề thi thử các tỉnh / sở:** Made 0501

Trong HTML5, khai báo <!DOCTYPE html> dùng để làm gì?', '[{"key":"A","text":"Khai báo loại tài liệu HTML để trình duyệt hiển thị trang web đúng chuẩn."},{"key":"B","text":"Xác định phần nội dung chính hiển thị trên trang web."},{"key":"C","text":"Khai báo tiêu đề của trang web hiển thị trên thanh trình duyệt."},{"key":"D","text":"Thiết lập ngôn ngữ mặc định cho trang web."}]'::jsonb),
  ('db794501-6315-4879-ad63-68c46517eecc'::uuid, '12-D', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📝 **Đề thi thử các tỉnh / sở:** Made 0501

Một trong những hạn chế của việc giao tiếp quá mức trên không gian mạng là gì?', '[{"key":"A","text":"Làm tăng chi phí sử dụng dịch vụ Internet và thiết bị đầu cuối của người dùng."},{"key":"B","text":"Gây khó khăn trong việc lưu trữ nội dung hội thoại để làm bằng chứng sau này."},{"key":"C","text":"Làm suy giảm khả năng thấu cảm và nhận diện cảm xúc thực do thiếu các tín hiệu phi ngôn ngữ."},{"key":"D","text":"Khiến thông tin được lan truyền quá chậm so với việc gặp mặt nói chuyện trực tiếp."}]'::jsonb),
  ('ccad381e-cd76-494b-a7a0-2741c0fef7bd'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📝 **Đề thi thử các tỉnh / sở:** Made 0501

Trong các cách khai báo CSS sau, cách nào có độ ưu tiên cao nhất?', '[{"key":"A","text":"CSS ngoài."},{"key":"B","text":"CSS trong thẻ <style>."},{"key":"C","text":"CSS trực tiếp trong thẻ HTML."},{"key":"D","text":"CSS được áp dụng cho toàn bộ trang web."}]'::jsonb),
  ('bfe7dbfd-60c9-4f73-a7b6-148ae7780dfe'::uuid, '12-F', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📝 **Đề thi thử các tỉnh / sở:** Made 0501

Sự khác biệt chính giữa ID và Class trong CSS là gì?', '[{"key":"A","text":"ID có thể dùng cho nhiều phần tử, Class chỉ dùng cho một phần tử duy nhất."},{"key":"B","text":"ID dùng cho một phần tử duy nhất, Class có thể dùng cho nhiều phần tử."},{"key":"C","text":"ID dùng để chỉnh màu sắc, Class dùng để chỉnh kích thước."},{"key":"D","text":"ID và Class không có sự khác biệt về cách sử dụng."}]'::jsonb),
  ('cfff06fc-9c85-4b61-a312-a41b33064070'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📝 **Đề thi thử các tỉnh / sở:** Made 0501

Trong đoạn mã HTML: <button disabled>Submit</button> thuộc tính disabled có tác dụng gì?', '[{"key":"A","text":"Làm nút hiển thị lớn hơn."},{"key":"B","text":"Vô hiệu hóa nút, người dùng không thể nhấn."},{"key":"C","text":"Tự động gửi biểu mẫu."},{"key":"D","text":"Làm nút đổi màu khi nhấn."}]'::jsonb),
  ('07fb8f52-a5ad-4a00-a753-bdbdacae384d'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📝 **Đề thi thử các tỉnh / sở:** Made 0501

Một lập trình viên tạo ô nhập tên người dùng trong biểu mẫu đăng ký. Yêu cầu:
Người dùng không được nhập quá 10 ký tự.
Ô nhập vẫn hiển thị độ rộng bình thường trên trang.
Đoạn mã HTML nào sau đây đáp ứng đúng yêu cầu trên?', '[{"key":"A","text":"<input type=\"text\" size=\"10\">"},{"key":"B","text":"<input type=\"text\" maxlength=\"10\">"},{"key":"C","text":"<input type=\"text\" length=\"10\" size=\"10\" >"},{"key":"D","text":"<input type=\"text\" size=\"10\" maxlength=\"20\">"}]'::jsonb),
  ('a2fba591-9de7-4307-a091-9c92d3128f86'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📝 **Đề thi thử các tỉnh / sở:** Made 0501

Địa chỉ IPv6 được thiết kế để giải quyết vấn đề gì?', '[{"key":"A","text":"Làm cho Internet chạy nhanh hơn."},{"key":"B","text":"Sự cạn kiệt không gian địa chỉ IP."},{"key":"C","text":"Loại bỏ hoàn toàn nhu cầu sử dụng dây cáp mạng."},{"key":"D","text":"Giúp máy tính không bị nhiễm virus."}]'::jsonb),
  ('75890e53-f465-4eb0-adda-1ceca3a9da44'::uuid, '12-B', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📝 **Đề thi thử các tỉnh / sở:** Made 0501

Tại một trường THPT, hệ thống mạng hiện tại gồm một modem/router kết nối Internet, từ đó kết nối đến một switch để cung cấp mạng cho các máy tính trong phòng thực hành tin học gồm 35 máy tính. Tuy nhiên, số lượng thiết bị truy cập mạng ngày càng tăng như máy tính, điện thoại, máy tính bảng và máy chiếu, khiến nhà trường cần nâng cấp hệ thống mạng để đáp ứng nhu cầu sử dụng của giáo viên và học sinh.
Ban quản lí nhà trường đưa ra các nhận định sau:', '[{"key":"a","text":"Có thể lắp thêm switch để tăng số lượng thiết bị có thể kết nối mạng có dây trong phòng tin học."},{"key":"b","text":"Lắp thêm Access Point sẽ giúp cung cấp kết nối Wi-Fi và mở rộng vùng phủ sóng cho các thiết bị không dây."},{"key":"c","text":"Thay modem hiện tại bằng modem mới sẽ giúp các thiết bị trong mạng nội bộ truyền dữ liệu với nhau nhanh hơn."},{"key":"d","text":"Nếu nhiều thiết bị truy cập Wi-Fi cùng lúc khiến mạng bị chậm, việc lắp thêm các Access Point và kết nối chúng với switch bằng cáp mạng có thể giúp cải thiện chất lượng truy cập mạng."}]'::jsonb),
  ('c76b3afd-35ab-4597-ae7f-9136848d895f'::uuid, '12-F', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📝 **Đề thi thử các tỉnh / sở:** Made 0501

Xét tệp index.html và tệp style.css sau:
index.html
style.css
<!DOCTYPE html>
<html>
<head>
 <meta charset="utf-8">
<title>Trang chủ</title>
<link rel="stylesheet" href="style.css">
</head>
<body>
<h1 class="tieude" id="mainTitle">Website của tôi</h1>
<p class="tieude">Chào mừng bạn đến với trang web.</p>
<a href="gioi_thieu.html">Giới thiệu</a>
</body>
</html>
h1 {
color: blue;
}
.tieude{
 color: green;
border: 2px solid black;
background-color: yellow;
}
#mainTitle {
color: red;
}
a {
color: purple;
}
Khi mở tệp index.html bằng trình duyệt web, Minh đưa ra các nhận định sau:', '[{"key":"a","text":"Khi nhấp vào liên kết “Giới thiệu”, trình duyệt sẽ chuyển sang tệp about.html nếu tệp này tồn tại trong cùng thư mục."},{"key":"b","text":"Đoạn văn “Chào mừng bạn đến với trang web.” có nền màu vàng và khung viền màu đen."},{"key":"c","text":"Dòng chữ “Website của tôi” sẽ hiển thị màu xanh lá theo định dạng của class \"tieude\"."},{"key":"d","text":"Nếu thêm trực tiếp thuộc tính style=\"color: orange;\" vào thẻ <h1>, chữ “Website của tôi” sẽ hiển thị màu cam."}]'::jsonb),
  ('f78aa21d-3204-47b2-a18c-3f5f68a9617a'::uuid, '10-F', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📝 **Đề thi thử các tỉnh / sở:** Tin - Đề 0501

Chọn một trong hai ngôn ngữ Python hoặc C++ để tìm hiểu chương trình sau đây.
Viết bằng ngôn ngữ C++
Viết bằng ngôn ngữ Python
vector<int> arr = {12, 7, 9, 20, 15};
int even_total = 0;
for (int x : arr)
if (x % 2 == 0)
even_total += x;
arr.push_back(even_total);
arr = [12, 7, 9, 20, 15]
even_total = 0
for x in arr:
if x % 2 == 0: even_total += x
arr.append(even_total)
Một số bạn học sinh nhận xét về chương trình trên như sau:', '[{"key":"a","text":"Lệnh arr.append(even_total) trong Python (lệnh arr.push_back(even_total) trong C++) sẽ thêm tổng các số chẵn vào cuối danh sách."},{"key":"b","text":"Sau vòng lặp for, biến even_total sẽ nhận giá trị bằng 32."},{"key":"c","text":"Nếu thay điều kiện if x % 2 == 0 thành if x % 2 != 0, thì giá trị được thêm vào cuối danh sách vẫn là giá trị 32."},{"key":"d","text":"Nếu có một phần tử là chuỗi trong arr, chương trình vẫn chạy bình thường."}]'::jsonb),
  ('87c5a346-a514-46c1-a917-9b1fb54fe3f8'::uuid, '11-F', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📝 **Đề thi thử các tỉnh / sở:** Tin - Đề 0501

Để hỗ trợ việc quản lí thông tin giảng dạy tại một trường THPT, người ta xây dựng một phần mềm quản lí với cơ sở dữ liệu gồm 3 bảng, có cấu trúc như sau:
- Bảng GIAO_VIEN (MaGV, Hoten, Gioitinh, Ngsinh, Daymon, Heso) lưu các thông tin về giáo viên: mã giáo viên, họ tên, giới tính, dạy môn, hệ số lương.
- Bảng MON_HOC (MaMH, TenMH, Sotiet) lưu thông tin về môn học: mã môn học, tên môn học, số tiết trong một tuần.
- Bảng GIANG_DAY (Lop, MaMH, MaGV, Tungay, Denngay) lưu thông tin về việc phân công giảng dạy cho mỗi lớp: lớp học, mã môn học, mã giáo viên giảng dạy, từ ngày nào đến ngày nào.
Sau khi tìm hiểu dữ liệu của phần mềm, các bạn học sinh đã đưa ra các nhận xét sau đây:', '[{"key":"a","text":"Thuật ngữ “thuộc tính” dùng trong hệ CSDL quan hệ là để chỉ đối tượng hàng của bảng."},{"key":"b","text":"MaGV là khóa ngoài của bảng GIANG_DAY."},{"key":"c","text":"Nhà trường chỉ sử dụng một máy tính để quản lí thông tin giảng dạy nên lựa chọn hệ CSDL phân tán."},{"key":"d","text":"Câu lệnh SQL sau đây liệt kê tên giáo viên, tên môn học đã được phân công giảng dạy tại lớp 11A1."}]'::jsonb),
  ('793ad8c1-935a-42b9-a8a6-a31f96a49230'::uuid, '12-B', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📝 **Đề thi thử các tỉnh / sở:** QUANG NAM-Made 1201

Trong tiết học thực hành kết nối mạng, các bạn học sinh thực hiện việc kết nối mạng cho các máy tính trong phòng học bằng cách sử dụng cả đường truyền hữu tuyến và vô tuyến. Các bạn đã sử dụng dây cáp để kết nối các máy tính với nhau trong mạng nội bộ, và Wi-Fi để kết nối các thiết bị di động của học sinh với mạng Internet. Các máy tính và thiết bị di động được cấu hình để sử dụng mạng theo cách tối ưu nhất.
Cuối tiết học, các bạn đã đưa ra nhận xét sau:', '[{"key":"a","text":"Chỉ các thiết bị di động mới có thể kết nối được với Wi-Fi."},{"key":"b","text":"Dây cáp được sử dụng để kết nối các máy tính trong mạng nội bộ."},{"key":"c","text":"Tất cả các thiết bị di động của học sinh đều sử dụng cáp quang để kết nối với mạng."},{"key":"d","text":"Dây cáp mạng là một phương tiện truyền dẫn có tốc độ cao và ổn định, thích hợp để kết nối các máy tính trong mạng nội bộ."}]'::jsonb),
  ('d1c333ae-792b-45c7-ad6b-ecd0ba38a0c8'::uuid, '12-B', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📝 **Đề thi thử các tỉnh / sở:** SON LA-L2 MON TIN HOC

Em đang tổ chức một buổi tiệc nhỏ tại nhà và muốn chia sẻ những bức ảnh "sống ảo" vừa chụp cho tất cả bạn bè đang kết nối vào mạng Wi-Fi nhà em. Chiếc điện thoại của một người bạn của em không thể truy cập được album ảnh mà em vừa tạo trên máy tính cá nhân. Em nghi ngờ có vấn đề với giao thức đang được sử dụng để chia sẻ tệp tin trong mạng nội bộ. Dưới đây là một số khẳng định cho tình huống trên:', '[{"key":"a","text":"Có thể máy tính của bạn chưa bật chế độ chia sẻ tệp tin hoặc chưa cấp quyền truy cập cho mạng khách."},{"key":"b","text":"Điện thoại của bạn bạn có thể đang cố gắng truy cập bằng giao thức SMTP, là giao thức không phù hợp để chia sẻ tệp tin cục bộ."},{"key":"c","text":"Vấn đề có khả năng là do địa chỉ IP của điện thoại của bạn bạn không cùng lớp mạng với máy tính của bạn."},{"key":"d","text":"Giao thức DNS có thể đang gặp sự cố, khiến điện thoại không thể tìm thấy máy tính của bạn trên mạng."}]'::jsonb),
  ('e3427bf8-dd4e-44d1-ab39-869479d64041'::uuid, '11-F', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📝 **Đề thi thử các tỉnh / sở:** SON LA-L2 MON TIN HOC

Để quản lý nhân sự cho một công ty, người ta đã xây dựng một phần mềm với cơ sở dữ liệu quan hệ gồm ba bảng có cấu trúc như sau:
Bảng NHANVIEN (MaNV, HoTen, NgaySinh, GioiTnih, DiaChi, MaPB) lưu thông tin của các nhân viên gồm các trường: Mã nhân viên, họ tên nhân viên, ngày sinh, giới tính, địa chỉ và mã phòng ban.
Bảng PHONGBAN (MaPB, TenPB, DiaDiem) lưu thông tin của các phòng gồm: mã phòng ban, tên phòng ban và địa điểm.
Bảng DUAN (MaNV, MaDA, TenDA, ThoiGianThamGia) lưu thông tin của các dự án bao gồm: mã nhân viên, mã dự án, tên dự án và thời gian tham gia dự án.
Sau khi tìm hiểu dữ liệu của phần mềm, một nhóm học sinh đã đưa ra các nhận xét sau:', '[{"key":"a","text":"MaPB là khóa chính của bảng PHONGBAN."},{"key":"b","text":"Bảng NHANVIEN và bảng DUAN không có quan hệ với nhau."},{"key":"c","text":"Mỗi nhân viên có thể tham gia nhiều dự án, và mỗi dự án có thể có nhiều nhân viên tham gia (quan hệ n-n)."},{"key":"d","text":"Để biết thông tin nhân viên có DiaChi là “Sơn La” và các dự án mà họ tham gia (mã nhân viên, họ tên nhân viên, mã dự án, tên dự án, thời gian tham gia dự án), người ta cần sử dụng cả 3 bảng dữ liệu."}]'::jsonb),
  ('4f8f896a-1be4-4ac5-a042-8b84f255fa64'::uuid, '11-F-ICT', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'ict'::public.topic_track, '> 📝 **Đề thi thử các tỉnh / sở:** SON LA-L2 MON TIN HOC

Nhà Thảo có cửa hàng bán văn phòng phẩm. Để quản lí hoạt động buôn bán cửa hàng Thảo đã sử dụng phần mềm để tạo lập một CSDL, trong CSDL có:
Bảng SANPHAM (MaSP, TenSP, GiaBan, SoLuong, NgayNhap) lưu thông tin về các sản phẩm: mã sản phẩm, tên sản phẩm, giá bán, số lượng sản phẩm hiện có, ngày nhập hàng trong cửa hàng.
Bảng HOADON (MaHD, MaSP, TenKH, NgayBan, SoLuong, DonGia, ThanhTien) lưu thông tin: mã hóa đơn, mã sản phẩm, tên khách hàng, ngày bán, số lượng, đơn giá và thành tiền.
Dưới đây là các ý kiến của Minh về việc sử dụng các phần mềm khai thác cơ sở dữ liệu trên như sau:', '[{"key":"a","text":"Nếu bảng HOADON được lưu trên một bảng tính Excel thì sử dụng hàm SUM để tính được tổng thành tiền cho khách mua hàng."},{"key":"b","text":"Trường MaSP là khóa ngoài của bảng HOADON."},{"key":"c","text":"Các thuộc tính trong bảng SANPHAM đều có kiểu dữ liệu là chuỗi kí tự."},{"key":"d","text":"Câu lệnh SQL hiển thị các sản phẩm có giá bán từ 30000 trở lên là:\nSELECT SANpHAM.MaSP, SANpHAM.TenSP, SANPHAM.GiaBan\nFROM HOADON INNER JOIN SANPHAM ON HOADON.MaSP = SANPHAM.MaSP\nWHERE (((SANPHAM.GiaBan) < 30000));"}]'::jsonb),
  ('95f54ebb-990d-4540-a624-266880f7dbbf'::uuid, '12-B', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📝 **Đề thi thử các tỉnh / sở:** TRA VINH

Thông thường mạng có vài chục hoặc vài trăm máy trạm, hoạt động trong phạm vi một tòa nhà, một gia đình hay cơ quan cỡ nhỏ thì được gọi là mạng LAN, còn gọi là Mạng cục bộ hay Mạng nội bộ. MAN là loại mạng có số lượng máy trạm và phạm vi hoạt động lớn hơn so với LAN. Ở thời kì đầu mạng LAN chỉ sử dụng cáp mạng, hiện nay công nghệ truyền dẫn không dây của mạng Wi-Fi giúp các máy trạm trao đổi dữ liệu thuận tiện và dễ dàng hơn.
Nhân viên quản trị mạng đã đưa ra một số nhận định như sau :', '[{"key":"a","text":"Mạng LAN còn được gọi là Mạng cục bộ hay Mạng nội bộ."},{"key":"b","text":"Mạng Wi-Fi ra đời sau, khi chưa có Wi-Fi các máy trạm phải dùng dây cáp mạng để kết nối với nhau."},{"key":"c","text":"MAN là loại mạng có số lượng máy trạm nhỏ hơn so với mạng LAN."},{"key":"d","text":"Một trường THPT có khoảng 50 máy PC kết nối với nhau để học sinh học thực hành và giáo viên truy cập Internet. Mạng nội bộ của trường đó thuộc loại mạng MAN."}]'::jsonb),
  ('b3dea886-72c4-4b62-a939-f3408e8e3190'::uuid, '11-F', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📝 **Đề thi thử các tỉnh / sở:** TRA VINH

Cho cơ sở dữ liệu của một cửa hàng vật liệu xây dựng với 3 bảng, có cấu trúc như sau:
• MAT_HANG (ma_mh, ten_mh, don_gia) lưu thông tin: mã mặt hàng, tên mặt hàng, đơn giá.
• KHACH_HANG (ma_kh, ten_kh, dia_chi, so_dt) lưu thông tin: mã khách hàng, tên khách hàng, địa chỉ, số điện thoại.
• BAN_HANG (stt, ma_mh, ma_kh, ngay_ban, so_luong) lưu thông tin: số thứ tự, mã mặt hàng, mã khách hàng, ngày bán, số lượng.
Một nhân viên đã đưa ra một các nhận định sau đây:', '[{"key":"a","text":"Trường ten_mh là một trường tương ứng với một cột của bảng MAT_HANG."},{"key":"b","text":"Cơ sở dữ liệu trên là một cơ sở dữ liệu tập trung vì cửa hàng này không có các đại lí khác."},{"key":"c","text":"Câu lệnh SQL sau đây liệt kê mã mặt hàng, tên mặt hàng của những mặt hàng có đơn giá lớn hơn 10000:\nSELECT ma_mh, ten_mh, don_gia\nFROM MAT_HANG\nWHERE don_gia> 10000"},{"key":"d","text":"Trường stt là khóa chính của bảng BAN_HANG."}]'::jsonb),
  ('1b16b1c7-8597-4ff9-aee6-c5c394485cc8'::uuid, '12-F-ICT', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'ict'::public.topic_track, '> 📝 **Đề thi thử các tỉnh / sở:** TRA VINH

Một nhóm học sinh muốn tạo một website quảng bá du lịch cho tỉnh/thành phố quê hương mình. Nội dung cần giới thiệu bao gồm danh lam thắng cảnh, ảm thực, văn hóa truyền thống, tin tức sự kiện. Website cần có một hình ảnh dạng logo đặt tại góc trên bên trái trang chủ và hình ảnh này cần được xuất hiện ở mọi trang web trong toàn bộ website.
Sau đây, nhóm học sinh đưa ra các ý kiến về thiết kế website nói trên:', '[{"key":"a","text":"Một số phần mềm tạo website có thể có hỗ trợ các mẫu trang web (template và themes) phù hợp với chủ đề quảng bá du lịch."},{"key":"b","text":"Có thể tự sử dụng phần mềm trực tuyến hoặc phần mềm ngoại tuyến để tạo website."},{"key":"c","text":"Tại trang chủ của website, nội dung cần trình bày lần lượt và đầy đủ chi tiết về ẩm thực, văn hóa truyền thống và các địa danh nổi tiếng."},{"key":"d","text":"Phần mềm tạo website không có chức năng để tải hình ảnh một lần từ máy tính mà hình ảnh đó lại xuất hiện được ở tất cả các trang, do đó phải tự lập trình."}]'::jsonb),
  ('66c7147e-8852-4899-acc0-ed27ef5515de'::uuid, '11-F', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📝 **Đề thi thử các tỉnh / sở:** thi thử HN 24-25-AZOTA

Để quản lí Tour du lịch, công ty đã triển khai xây dựng một phần mềm hỗ trợ có khai thác cơ sở dữ liệu quan hệ gồm các bảng, có cấu trúc như sau:
DIADANH (ỉdDỉadanh, tenDiadanh, tenTinh, dactrungy. Lưu thông tin tương ứng mã địa danh, tên địa danh, tên địa điểm, đặc trưng của địa điểm.
TOUR (idTour, idDiadanh, tenTour, soNgay, soDem, PT di, PT ve, giatour): Lưu thông tin tương ứng mã Tour, mã địa danh, tên Tour, số ngày ở, số đêm ở, phương tiện đi, phương tiện về, giá tour/1 người.
Sau khi tìm hiểu dữ liệu của phần mềm, một nhân viên đã đưa ra các nhận định sau:', '[{"key":"a","text":"Khi nhập một địa danh vào cơ sở dữ liệu, dữ liệu về địa danh này sẽ được lưu vào bảng DIADANH."},{"key":"b","text":"Trường giatour của bảng TOUR có kiểu dữ liệu là kiểu số."},{"key":"c","text":"Trường idDiadanh của bảng TOUR có thể là khóa chính của bảng TOUR."},{"key":"d","text":"Để lấy danh sách tên các địa danh có giá tour dưới 5 triệu đồng, cần phải liên kết hai bảng trên thông qua trường idDiadanh."}]'::jsonb),
  ('90c89a6b-ebb1-4b89-a7ff-7b3fd4fc8829'::uuid, '11-F', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📝 **Đề thi thử các tỉnh / sở:** NAM DINH-LAN 2-MÃ 1901

Để hỗ trợ việc quản lý thông tin tại một công ty vận tải đường biển, người ta đã phát triển một phần mềm với cơ sở dữ liệu (CSDL) gồm 4 bảng như sau:
LICHTRINH(Malichtrinh, MaTau, MaThuyenVien, MaMatHang, DinhVi, CangXuatPhat, CangDen, GioKhoiHanh, GioCapBen) : Lưu trữ thông tin về các chuyến tàu (mã lịch trình, mã tàu, mã thuyền viên, mã mặt hàng, định vị, cảng xuất phát, cảng đến, giờ khởi hành, giờ cập bến).
TAU (MaTau, TenTau, TrongTaiToiDa): Lưu trữ thông tin về các con tàu (mã tàu, tên thuyền, trọng tải tối đa).
THUYENVIEN (MaThuyenVien, TenThuyenVien, ChucDanh, MucLuong): Lưu trữ thông tin về các thuyền viên trên tàu (mã thuyền viên, tên thuyền viên, chức danh, mức lương).
MATHANG(MaMatHang, TenMatHang, SoLuong, SoGiayPhep): Lưu trữ thông tin về mặt hàng vận chuyển trên tàu (mã mặt hàng, tên mặt hàng, số lượng, số giấy phép).', '[{"key":"a","text":"Trong bảng TAU, MaTau là khóa chính."},{"key":"b","text":"MaTau là khoá ngoài của bảng LICHTRINH."},{"key":"c","text":"Nếu công ty muốn biết chức danh của thuyền viên đi theo từng chuyến tàu thì cần liên kết bảng LICHTRINH với bảng THUYENVIEN thông qua thuộc tính ChucDanh."},{"key":"d","text":"Nếu muốn tra cứu số giấy phép của mặt hàng mà một chuyến tàu đang vận chuyển, ta cần bảng LICHTRINH và bảng MATHANG."}]'::jsonb),
  ('1793a85d-c80a-4b90-a8e0-04e8f48d0dcd'::uuid, '11-F', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📝 **Đề thi thử các tỉnh / sở:** NAM DINH-LAN 2-MÃ 1901

Công ty CP May TOÀN PHÁT là một trong những nhà máy sản xuất hàng may mặc và chăn ga gôi đệm. Để quản lí nhân sự công ty này xây dựng một cơ sở dữ liệu gồm các bảng có cấu trúc như sau:
NHANVIEN (idNhanVien, HoTen, NgaySinh, DiaChi, SoDienThoai, DiaChi, idPhong) lưu mã nhân viên, họ tên, ngày sinh, địa chỉ liên hệ, sô điện thoại, id phòng quản lí nhân viên.
PHONG (idPhong, TenPhong, DiaChiPhong) lưu id phòng, tên phòng, địa chỉ làm việc của phòng. Trong đó, idNhanVien, idPhong có kiểu dữ liệu sô nguyên (int), nhận giá trị ban đầu là 0 và tự động tăng lên 1 khi có một bản ghi mới được thêm vào bảng.
Một sô bạn học sinh đưa ra các ý kiến về việc sử dụng các phần mềm khai thác cơ sở dữ liệu trên như sau:', '[{"key":"a","text":"Trong bảng NHANVIEN, mỗi nhân viên có một giá trị idPhong để xác định phòng làm việc của mình."},{"key":"b","text":"Giá trị cột idPhong của bảng NHANVIEN có thể được tìm và điền tự động từ cột idPhong của bảng PHONG."},{"key":"c","text":"Khi xóa một nhân viên trong bảng NHANVIEN thì cần xóa phòng tương ứng của nhân viên đó trong bảng PHONG."},{"key":"d","text":"Lệnh truy vấn SQL xem họ tên một nhân viên làm ở địa chỉ phòng nào:\nSELECT HoTen, DiaChiPhong FROM NHANVIEN JOIN PHONG USING (idPhong);"}]'::jsonb),
  ('70d2346e-988f-4ce6-a0e6-7a03f9bf9183'::uuid, '11-F', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📝 **Đề thi thử các tỉnh / sở:** Đề thi thử Binh Phuoc 2025

Cho cơ sở dữ liệu của một cửa hàng với 3 bảng có cấu trúc như sau:
HANGHOA (MaHH, TenHH, ĐonVi, GiaNhap, GiaBan) lưu thông tin hàng hoá: Mã hàng hoá, tên hàng hoá, đơn vị, giá nhập, giá bán.
KHACHHANG (MaKH, TenKH, DiaChi, SDT) lưu thông tin khách hàng: Mã khách hàng, tên khách hàng, địa chỉ, số điện thoại.
BANHANG (SoDH, MaKH, MaHH, SoLuong, NgayBan) lưu thông tin bán hàng: Số đơn hàng, mã khách hàng, mã hàng hoá, số lượng bán, ngày bán.
Một số học sinh đã đưa ra nhận xét về cơ sở dữ liệu trên như sau:', '[{"key":"a","text":"Trong bảng HANGHOA có trường MaHH là khoá chính của bảng, lúc nhập dữ liệu cho mặt hàng có thể bỏ trống giá trị trong trường này."},{"key":"b","text":"Bảng KHACHHANG liên kết với bảng BANHANG thông qua trường MaKH."},{"key":"c","text":"Trong bảng BANHANG không thể nhập hai dòng dữ liệu mà có thông tin tại trường MaKH, MaHH trùng nhau được."},{"key":"d","text":"Để tính lợi nhuận sau mỗi ngày bán hàng thì cần kết hợp thông tin từ hai bảng HANGHOA và\nBANHANG."}]'::jsonb),
  ('5eb0a203-63d8-4ab8-aa1c-b848c5f29439'::uuid, '11-F', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📝 **Đề thi thử các tỉnh / sở:** AN GIANG-0801-AZOTA

Để hỗ trợ quản lý thông tin môn học tại một trường đại học, một cơ sở dữ liệu quan hệ được xây dựng với 03 bảng có cấu trúc như sau:
SINHVIEN (MaSV, HoTen, NgaySinh, GioiTinh) lưu thông tin về sinh viên gồm: mã sinh viên, họ tên, ngày sinh, giới tính.
MONHOC (MaMH, TenMH, SoTinChi) lưu thông tin về môn học gồm: mã môn học, tên môn học, số tín chỉ.
DANGKY (MaSV, MaMH, Diem) lưu thông tin đăng ký gồm: mã sinh viên, mã môn học, điểm của sinh viên trong môn học đó.
Một sinh viên có thể đăng ký nhiều môn học và một môn học có thể có nhiều sinh viên đăng ký. Khi tìm hiểu về cơ sở dữ liệu trên, một số học sinh đưa ra các nhận xét sau:', '[{"key":"a","text":"Trường HoTen là khóa chính trong bảng SINHVIEN."},{"key":"b","text":"Có thể lập danh sách gồm các trường Hoten, TenMH, SoTinChi, Diem."},{"key":"c","text":"Không thể lập danh sách thống kê mỗi sinh viên đã đăng ký học bao nhiêu tín chỉ."},{"key":"d","text":"Câu lệnh SQL sau đây liệt kê mã môn học và tên môn học của tất cả môn học có số tín chỉ lớn hơn 3:\nSELECT MONHOC.MaMH, MONHOC.TenMH FROM MONHOC WHERE SoTinChi > 3;"}]'::jsonb),
  ('2cc2fee8-308b-4e75-a54d-a059b3998cba'::uuid, '11-F', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📝 **Đề thi thử các tỉnh / sở:** AN GIANG-0801-AZOTA

Cho cơ sở dữ liệu quản lí thư viện gồm 03 bảng có cấu trúc như sau:
SACH (idSach, tensach, tacgia, namxb, tentheloai) lưu thông tin về sách gồm: mã sách, tên sách, tác giả, năm xuất bản, tên thể loại.
DOCGIA (idDocgia, hoten, lop, ngaydangky) lưu thông tin về độc giả gồm: mã độc giả, họ tên, lớp và ngày đăng ký thẻ thư viện.
MUONTRA (id, idDocgia, idSach, ngaymuon, ngaytra) lưu thông tin mượn trả sách gồm: mã số mượn trả sách, mã độc giả, mã sách, ngày mượn, ngày trả của từng độc giả.
Một số bạn học sinh đưa ra các ý kiến về cơ sở dữ liệu trên như sau:', '[{"key":"a","text":"Khóa chính của bảng muontra đúng nhất là các trường (idDocgia, idSach)."},{"key":"b","text":"Để liệt kê tên độc giả và tên sách mà họ đã mượn, cần kết nối ít nhất 2 bảng: muontra và sach."},{"key":"c","text":"Câu lệnh SQL để lấy danh sách tất cả các sách của tác giả “Nguyễn Nhật Ánh” và năm xuất bản 2020 là: SELECT * FROM sach WHERE tacgia = ''Nguyễn Nhật Anh'' and namxb=2020;"},{"key":"d","text":"Câu lệnh SQL để lấy danh sách các sách chưa được trả (nghĩa là ngaytra còn trống) là: SELECT * FROM muontra WHERE ngaytra IS NULL;."}]'::jsonb),
  ('c0184f7b-eca4-423d-a84a-99d4d296a958'::uuid, '12-B', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📝 **Đề thi thử các tỉnh / sở:** PHU YEN-0506-AZOTA

Nhà bạn A hợp đồng nhà cung cấp dịch vụ Internet (ISP). Nhà cung cấp lắp đặt một thiết bị Modem tích hợp Access Point, nhờ đó không chỉ máy tính để bàn mà các thiết bị không dây trong nhà cũng có thể truy cập Internet. Thiết bị này có cổng RJ-45 dành cho cáp mạng UTP.
Bạn A đưa ra các nhận xét về hệ thống mạng như sau:', '[{"key":"a","text":"Tín hiệu Wi-Fi từ modem ở tầng 1 phủ sóng không ổn định đến tầng 2, giải pháp đưa ra là kết nối modem với Access Point khác ở tầng 2 thông qua cáp xoắn đôi."},{"key":"b","text":"Máy tính để bàn kết nối Internet qua cáp xoắn đôi cổng RJ-45 thì Access Point không thể phát Wi-Fi."},{"key":"c","text":"Để dùng điện thoại thông minh truy cập Internet thông qua mạng Wi-Fi, người dùng bật chức năng Wi-Fi trên điện thoại, chọn đúng tên mạng và nhập mật khẩu (nếu có bảo mật)."},{"key":"d","text":"Tín hiệu Wi-Fi từ modem có thể bị suy giảm nếu người dùng ở xa thiết bị hoặc có nhiều vật cản."}]'::jsonb),
  ('e3664c91-d3ea-4a84-aff6-b7b1803aa197'::uuid, '11-F-ICT', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'ict'::public.topic_track, '> 📝 **Đề thi thử các tỉnh / sở:** HUE-AZOTA

Để quản lí điểm kiểm tra của học sinh của một trường THPT, ban công nghệ thông tin xây dựng một cơ sở dữ liệu (CSDL) gồm 2 bảng như sau:
Bảng HOC_SINH (MaHS, TenHS, NgaySinh, GT) lưu thông tin về học sinh gồm Mã học sinh, họ tên, ngày sinh, giới tính.
Bảng MON_HOC (MaMH, MaHS, TenMH, Diem) lưu thông tin điểm các môn học sinh tham gia kiểm tra gồm Mã môn học, mã học sinh, tên môn học, điểm.
Sau khi tìm hiểu về cơ sở dữ liệu này, các bạn học sinh đã đưa ra một số ý kiến như sau:', '[{"key":"a","text":"Mỗi một hàng trong bảng của cơ sở dữ liệu quan hệ còn được gọi là một thuộc tính."},{"key":"b","text":"Trường THPT chỉ có một máy tính để lưu trữ cơ sở dữ liệu quản lí điểm kiểm tra của học sinh, do vậy cơ sở dữ liệu quản lí điểm kiểm tra này là cơ sở dữ liệu tập trung."},{"key":"c","text":"Không thể hiển thị danh sách chỉ gồm tên các học sinh có điểm > 8,0."},{"key":"d","text":"Để hiển thị thông tin học sinh và điểm tất cả các môn (gồm các trường TenHS, TenMH, Diem) của các học sinh tham gia kiểm tra, ta thực hiện câu lệnh truy vấn sau:\nSELECT HOC_SINH.TenHS, MON_HOC.TenMH, MON_HOC.Diem\nFROM HOC_SINH INNER JOIN MON_HOC ON HOC_SINH.MaHS = MON_HOC.MaHS"}]'::jsonb),
  ('1d105fba-e3c7-46c8-a8af-fb0257318214'::uuid, '12-B', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📝 **Đề thi thử các tỉnh / sở:** HUE-AZOTA

Một trường THPT vừa được trang cấp thêm một phòng thực hành Tin học gồm 46 máy tính và 6 máy in (gồm 45 máy học sinh và 1 máy giáo viên) được kết nối với nhau bằng Switch. Máy in chỉ kết nối với máy của giáo viên, các máy tính chưa truy cập Internet do Nhà trường chưa kí hợp đồng với nhà cung cấp dịch vụ.
Một số bạn học sinh đưa ra các nhận xét sau về phòng thực hành trên:', '[{"key":"a","text":"Mạng máy tính trong phòng thực hành thuộc loại mạng LAN."},{"key":"b","text":"Khi chia sẻ máy in, lệnh in từ các máy tính được xử lý theo thứ tự máy gửi đến máy in."},{"key":"c","text":"Các máy tính và máy in trao đổi dữ liệu với nhau nhờ các thiết bị mạng, bài kiểm tra trong máy tính học sinh đều không thể in bằng máy in đã kết nối với máy giáo viên ở trên."},{"key":"d","text":"Không thể thực hiện chia sẻ máy in qua mạng Wifi khi phòng thực hành có bộ phát Wifi và tất cả các máy tính có kết nối được Wifi."}]'::jsonb),
  ('6d3ee42a-9042-472e-a9ee-6e2dc565bc67'::uuid, '11-F-ICT', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'ict'::public.topic_track, '> 📝 **Đề thi thử các tỉnh / sở:** HUE-AZOTA

Để hỗ trợ việc quản lí thông tin bán hàng tại một cửa hàng, người ta xây dựng một phần mềm quản lí với các cơ sở dữ liệu quan hệ gồm 3 bảng có cấu trúc như sau:
Bảng KHACH_HANG (MAKH, TENKH, SDT, DIACHI) quản lí thông tin khách hàng gồm Mã khách hàng, Tên khách hàng, Số điện thoại, Địa chỉ.
Bảng MAT_HANG (MAMH, TENMH, DONGIA) quản lí các mặt hàng gồm Mã mặt hàng, Tên mặt hàng, Đơn giá.
Bảng DON_HANG (SODON, MAKH, MAMH, SOLUONG, NGAYGH) quản lí các đơn hàng gồm Số hóa đơn, Mã khách hàng, Mã mặt hàng, Số lượng, Ngày giao hàng.
Sau khi tìm hiểu, một bạn học sinh đã đưa ra các nhận xét sau đây:', '[{"key":"a","text":"Nếu bảng DON_HANG được lưu trên một bảng tính Excel thì có thể sử dụng hàm COUNTIF để thống kê số lần mua hàng của một mã khách hàng."},{"key":"b","text":"Mối quan hệ giữa hai bảng KHACH_HANG và DON_HANG được thiết lập thông qua trường MAKH."},{"key":"c","text":"Trong bảng KHACH_HANG, chọn kiểu dữ liệu cho trường Tên khách hàng (TenKH) là kiểu dữ liệu số."},{"key":"d","text":"Để hiển thị đầy đủ thông tin mua hàng của các khách hàng có ngày giao hàng là 01/04/2025 thì chỉ cần kết nối 2 bảng KHACH_HANG và MAT_HANG."}]'::jsonb),
  ('6aeaadb0-2c96-4a4d-a285-15be036914ea'::uuid, '11-F', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📝 **Đề thi thử các tỉnh / sở:** QUANG BING-LAN2

Một thư viện trường học sử dụng hệ thống quản lý mượn trả sách. Dữ liệu được lưu trong các bảng như SACH (MaSach, TacGia, TenSach, TheLoai),
DOC_GIA (MaDocGia, TenDocGia, NgaySinh. DiaChi)
MUON_TRA (MaPhieuMuon, MaDocGia, MaSach, NgayMuon, NgayTra).
Bảng MUON_TRA lưu lại thông tin ai đã mượn cuốn sách nào và khi nào phải trả. Mỗi đầu sách có mã riêng (Ma_sach), mỗi người đọc có mã thành viên (Ma_doc_gia). Một số nhân viên thư viện đã đề xuất thay đổi cách lưu dữ liệu để thuận tiện hơn, tuy nhiên cần xem xét tác động đến tính đúng đắn của hệ thống.
Một số ý kiến được đưa ra:', '[{"key":"a","text":"Trong bảng DOC_GIA, MaDocGia có thể trùng vì một người có thể mượn nhiều sách."},{"key":"b","text":"Ten_sach có thể dùng làm khóa chính vì mỗi cuốn sách có tên riêng."},{"key":"c","text":"Cặp MaDocGia và MaSach có thể dùng làm khóa chính cho bảng MUON_TRA."},{"key":"d","text":"Nếu ngày trả sách bị NULL, hệ thống vẫn có thể tính tổng số sách đang được mượn."}]'::jsonb),
  ('b00c7301-f7d7-4d15-a409-97ff36f879b1'::uuid, '12-B', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📝 **Đề thi thử các tỉnh / sở:** QUANG BING-LAN2

Trường THCS Nam Sơn vừa hoàn thành việc lắp đặt mạng LAN cho ba phòng học tin học. Mỗi phòng có 20 máy tính kết nối với một switch riêng và được kết nối về một router tổng qua đường cáp. Router này cũng được kết nối đến modem của nhà cung cấp dịch vụ Internet. Trong quá trình sử dụng, một số máy không vào được Internet nhưng vẫn chia sẻ được tài liệu trong nội bộ phòng máy.
Một số ý kiến được đưa ra:', '[{"key":"a","text":"Switch có thể kết nối các máy tính thành mạng LAN nội bộ mà không cần cấu hình đặc biệt."},{"key":"b","text":"Router chỉ có chức năng cấp phát địa chỉ IP cho các máy tính trong mạng LAN."},{"key":"c","text":"Nếu không có kết nối Internet, các máy tính trong mạng LAN vẫn không thể chia sẻ tài liệu với nhau."},{"key":"d","text":"Nếu muốn tách riêng mạng giữa các phòng, cần cấu hình VLAN trên Switch quản lý."}]'::jsonb),
  ('4667e9f7-36be-4961-a32b-7b7be626b731'::uuid, '12-B', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📝 **Đề thi thử các tỉnh / sở:** BAC GIANG-AZOTA

Trong dịp tổ chức hội thi “Giáo viên dạy giỏi cấp trường”, Ban tổ chức đã bố trí lớp học 12C để các giáo viên thực hiện bài giảng minh họa. Lớp được trang bị một TV thông minh, hỗ trợ kết nối HDMI có dây và Bluetooth không dây. Mỗi giáo viên tham dự sử dụng laptop cá nhân để trình chiếu nội dung bài giảng. Tuy nhiên, do thiết kế khác nhau, một số laptop không có cổng HDMI, chỉ hỗ trợ các kết nối Bluetooth, Wi-Fi, USB Type-C hoặc USB 3.0. Trước giờ thi, ban kỹ thuật hỗ trợ giáo viên đã tranh luận về các phương án kết nối laptop với TV. Dưới đây là một số ý kiến được đưa ra, theo em ý kiến nào đúng, ý kiến nào sai?', '[{"key":"a","text":"Nếu laptop có cả HDMI và Bluetooth/ Wi-Fi thì giáo viên nên ưu tiên kết nối bằng Bluetooth vì nhanh chóng, tiện lợi và đảm bảo chất lượng."},{"key":"b","text":"Tất cả các giáo viên đều có thể kết nối laptop với TV thông qua Bluetooth."},{"key":"c","text":"Nếu laptop không có cổng HDMI thì giáo viên vẫn có thể kết nối với TV bằng Bluetooth hoặc thông qua cáp chuyển đổi phù hợp."},{"key":"d","text":"Chất lượng hình ảnh và âm thanh có thể bị ảnh hưởng khi kết nối laptop với TV bằng Bluetooth."}]'::jsonb),
  ('92b8f29b-e6fe-4ee2-a9a4-17987dc56a33'::uuid, '12-B', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📝 **Đề thi thử các tỉnh / sở:** VUNG TAU-LAN 2-Made 4003

Tại một trường học THPT tại địa phương em đang sinh sống, hệ thống mạng máy tính được sử dụng để kết nối các máy tính, máy in phục vụ việc giảng dạy. Khi tìm hiểu về mạng máy tính, học sinh đưa ra các nhận định sau:', '[{"key":"a","text":"Hệ thống mạng trong nhà trường có thể dùng để chia sẻ tài nguyên như máy in, tệp tin, phần mềm."},{"key":"b","text":"Hệ thống mạng máy tính được sừ dụng kết nối máy tính, máy in trong nhà trường là một mạng Lan."},{"key":"c","text":"Khi một máy tính trong hệ thống mạng trên gửi dữ liệu đến thiết bị khác, dữ liệu sẽ được chuyển đi dựa trên địa chỉ IP của thiết bị đích."},{"key":"d","text":"Trong mạng được xây dựng trên tất cả các thiết bị trên máy tính phải có cấu hình phần cứng giống nhau thì mới có thể kết nối và trao đổi dữ liệu."}]'::jsonb),
  ('4d658817-f3c6-4112-a4ca-55033b9ac7bf'::uuid, '11-F-ICT', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'ict'::public.topic_track, '> 📝 **Đề thi thử các tỉnh / sở:** VUNG TAU-LAN 2-Made 4003

Cho một CSDL bao gồm các bảng sau đây:
GIAOVIEN(MAGV, HOTENGV) có khóa chính là MAGV. LOP(MALOP, TENLOP, MAGV) có khóa chính MALOP và MAGV là khóa ngoài.
HOCSINH(MAHS, HOTENHS, MaLOP) có khóa chính MAHS và MALOP là khóa ngoài. Điều nào sau đây là đúng?', '[{"key":"a","text":"Để liệt kê tên học sinh đang học ở lớp nào đó, ta cần sử dụng hai bảng HOCSINH và LOP."},{"key":"b","text":"Để liệt kê tất cả tên giáo viên đang dạy ở lớp 12A1, câu lệnh SQL sau đây là đúng hay sai?\nSELECT g.hotengv from giaoVien g\nINNER JOIN LOP L ON G.MAGV = L.MAGV\nWHERE L.MALOP = ''12A1'';"},{"key":"c","text":"Để liệt kê tất cả học sinh có thông tin: HOTENHS, TENLOP học ở lớp 12A1, câu lệnh SQL sau đây là đúng hay sai?\nSELECT * fRoM lop where TENLOP= “12A1”"},{"key":"d","text":"Để in danh sách học sinh gồm có các cột MAHS, HOTENHS, HOTENGV thì sử dụng các bảng HoCsINH và GIAOVIEN."}]'::jsonb),
  ('6cdc8cba-9a57-4d56-aa2c-905d759cff5c'::uuid, '12-F-ICT', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'ict'::public.topic_track, '> 📝 **Đề thi thử các tỉnh / sở:** VUNG TAU-LAN 2-Made 4003

Một học sinh sử dụng phần mềm thiết kế website giới thiệu câu lạc bộ thể thao của trường, gồm có 3 trang: Giới thiệu CLB, Lịch tập luyện, Hình ảnh hoạt động. Trước khi thiết kế, học sinh này đã có một số nhận định sau:', '[{"key":"a","text":"Các trang web được lưu dưới dạng tệp tin HTML và có thể chạy trên trình duyệt web."},{"key":"b","text":"Nếu muốn bạn bè của mình truy cập trang web trên internet chỉ cần gửi đường dẫn của file HTML lưu trữ trang chủ của website."},{"key":"c","text":"Để website này dễ dàng liên kết với các trang web con cần tạo các siêu liên kết (hyperlinks)."},{"key":"d","text":"Để tạo được website này, bắt buộc cần phải tạo 3 file HTML để lưu nội dung tương ứng của 3 trang."}]'::jsonb),
  ('055abce3-a635-424c-a587-02b9de877e80'::uuid, '11-F', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📝 **Đề thi thử các tỉnh / sở:** VUNG TAU-LAN 2-Made 4003

Một học sinh có ý định xây dựng CSDL quản lý thông tin học sinh và kết quả học tập bằng hệ quản trị cơ sở dữ liệu. Cơ sở dữ liệu gồm có 3 bảng:
SINHVIEN (MaSV, HoTen, Lop) lưu trữ thông tin sinh viên.
MONHOC (MaMH, TenMH) lưu danh sách các môn học.
KETQUA (MaSV, MaMH, Diem) lưu kết quả học tập của từng sinh viên theo từng môn.
Học sinh này đã đưa ra một số nhận định sau:', '[{"key":"a","text":"Hệ quản trị cơ sở dữ liệu cho phép tạo liên kết giữa các bảng thông qua việc sử dụng khóa chính và khóa ngoại, giúp thực hiện các truy vấn kết hợp từ nhiều bảng khác nhau."},{"key":"b","text":"Nếu trong bảng KETQUA có một sinh viên không có điểm, hệ quản trị cơ sở dữ liệu sẽ tự động tạo giá trị mặc định là 0 để đảm bảo không bị lỗi khi truy vấn."},{"key":"c","text":"Hệ quản trị cơ sở dữ liệu không thể truy vấn dữ liệu từ nhiều bảng cùng lúc, mà chỉ có thể lấy dữ liệu từ một bảng duy nhất trong mỗi truy vấn."},{"key":"d","text":"Khi mở rộng hệ thống quản lý học tập, có thể thêm bảng GIANGVIEN (MaGV, HoTenGV, BoMon) để lưu thông tin giảng viên và liên kết với bảng MONHOC qua MaMH."}]'::jsonb),
  ('939b0686-7ec7-4ade-a44d-5774710820a0'::uuid, '12-B', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📝 **Đề thi thử các tỉnh / sở:** LAO CAI

Hệ thống mạng trong trường THPT Chu Văn An cho phép kết nối các máy tính trong phòng thực hành. Các máy tính trong phòng thực hành có thể truy cập vào thư mục chung để lấy và gửi bài, nhưng không thể thực hiện gửi bài của mình ra bên ngoài. Ngoài ra, hệ thống mạng còn cho phép các máy tính ở khu hiệu bộ gồm các phòng Ban giám hiệu, phòng tổ bộ môn, các phòng chức năng của tổ văn phòng và các điện thoại thông minh, laptop của các giáo viên, nhân viên và học sinh có thể truy cập vào mạng Internet. Nhận định về hệ thống mạng của nhà trường có học sinh đưa ra các phát biểu sau.', '[{"key":"a","text":"Thiết bị bắt buộc phải sử dụng để kết nối các thiết bị với mạng Internet là Switch."},{"key":"b","text":"Hệ thống mạng nhà trường sử dụng thiết bị có chức năng chia sẻ mạng wifi."},{"key":"c","text":"Các máy tính trong phòng thực hành kết nối với nhau qua dây cable."},{"key":"d","text":"Hệ thống máy tính trong phòng thực hành có thể khai thác để tổ chức các cuộc thi qua Internet."}]'::jsonb),
  ('fbd92dd3-e0be-4add-a273-640ff2ef5bb7'::uuid, '12-B', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📝 **Đề thi thử các tỉnh / sở:** LAO CAI

Trong một công ty truyền thông XYZ có một đường truyền internet duy nhất và có 200 máy tính kết nối có dây vào các switch tạo thành hệ thống mạng LAN. Công ty có 4 bộ phận khác nhau, cần chia thành các mạng riêng rẽ. Vì thế kĩ sư công nghệ thông tin của công ty đã chia mạng thành 4 mạng con bằng cách đánh địa chỉ IP cố định. Mỗi bộ phận được lắp 2 Access Point để phủ sóng Wifi.
Từ tình huống trên, một số bạn đưa ra các ý kiến sau:', '[{"key":"a","text":"Địa chỉ IPv4 được mã hóa bằng chuỗi 48 bít."},{"key":"b","text":"Máy tính PC không thể kết nối được vào mạng Wifi."},{"key":"c","text":"Các máy tính được đặt IP ở lớp C."},{"key":"d","text":"Các máy tính được chia thành các subnet: 192.168.1.1/26; subnetmask: 255.255.255.192; số máy tính tối đa của mỗi bộ phận là 62."}]'::jsonb),
  ('30808245-6d75-45ad-adf7-cf1bcebc5348'::uuid, '11-F', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📝 **Đề thi thử các tỉnh / sở:** DA NANG-MA DE 1256-AZOTA

Một công ty vận tải sử dụng hệ quản trị CSDL để quản lí thông tin về tài xế, phương tiện và lịch trình vận chuyển. Cơ sở dữ liệu gồm:
Bảng TAI_XE lưu thông tin về tài xế với các cột: Mã tài xế (MaTX), Họ tên (HoTen), Số điện thoại (SDT), Bằng lái (BangLai).
Bảng PHUONG_TIEN lưu thông tin về phương tiện với các cột: Mã phương tiện (MaPT), Biển số (BienSo), Loại phương tiện (LoaiPT).
Bảng LICH_TRINH lưu thông tin về lịch trình vận chuyển với các cột: Mã lịch trình (MaLT), Mã tài xế (MaTX), Mã phương tiện (MaPT), Điểm xuất phát (DiemXP), Điểm đến (DiemDen).
Sau khi xem xét thiết kế CSDL, một số nhân viên trong công ty đưa ra các nhận định sau:', '[{"key":"a","text":"Mỗi lịch trình vận chuyển phải liên kết với một tài xế và một phương tiện, do đó mối quan hệ giữa bảng LICH_TRINH và bảng TAI_XE là quan hệ 1-n."},{"key":"b","text":"Hai bảng LICH_TRINH và PHUONG_TIEN được thiết lập liên kết bằng khóa ngoại MaPT."},{"key":"c","text":"Để dễ dàng tìm kiếm lịch trình theo phương tiện, có thể bổ sung thông tin về điểm xuất phát và điểm đến trực tiếp vào bảng PHUONG_TIEN."},{"key":"d","text":"Câu lệnh sau giúp tìm danh sách tài xế đã thực hiện chuyến vận chuyển từ Hà Nội đến TP.HCM trong tháng 3 năm 2024:\nSELeCt TAI_XE.MaTX, TAI_XE.HoTen, TaI_XE.sDt\nFROM TAI_XE\nJOIN LICH_TRINH ON TAI_XE.MaTX = LICH_TRINH.MaTX\nwhere LICH_TRINH.DiemXP = ''Hà Nội''\nAND LICH_TRINH.DiemDen = ''TP.HCM''\nAND LICH_TRINH.NgayKhoiHanh BETWEEN ''2024-03-01'' AND ''2024-03-31'';"}]'::jsonb),
  ('f643fd08-2d03-4347-ac17-b7bd4d6c5999'::uuid, '12-B', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📝 **Đề thi thử các tỉnh / sở:** DA NANG-MA DE 1256-AZOTA

Một thư viện tại trường đại học có một phòng máy tính với 25 máy tính để bàn (không hỗ trợ Wi-Fi) và một máy in. Để phục vụ nhu cầu học tập và tra cứu tài liệu của sinh viên, phòng máy được thiết lập một hệ thống mạng nội bộ với các đặc điểm sau:
Các máy tính có thể chia sẻ tài liệu với nhau và truy cập Internet.
Một thiết bị Access Point được lắp đặt để cung cấp kết nối Wi-Fi cho laptop của sinh viên.
Tất cả các máy tính để bàn và Access Point đều được kết nối thông qua một Switch.
Một dây cáp mạng từ Modem của nhà cung cấp dịch vụ Internet (ISP) được kết nối vào phòng máy.
Dưới đây là một số nhận định về hệ thống mạng này:', '[{"key":"a","text":"Các máy tính để bàn trong phòng sử dụng cáp mạng để kết nối với Switch."},{"key":"b","text":"Nếu hệ thống bị mất kết nối Internet, các máy tính trong phòng vẫn có thể giao tiếp với nhau qua mạng LAN."},{"key":"c","text":"Có thể thay thế Switch bằng Router sẽ giúp tăng tốc độ mạng nội bộ trong phòng máy."},{"key":"d","text":"Để chia sẻ máy in trong phòng, thực hiện thao tác kết nối máy in với Modem bằng dây mạng, bật nguồn máy in, và các máy tính sẽ tự động nhận diện."}]'::jsonb),
  ('6ea5562c-925e-4298-a624-55f25137cacc'::uuid, '11-F', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📝 **Đề thi thử các tỉnh / sở:** DE 0501-BEN TRE

Một trường cao đẳng thiết lập hệ thống quản lý thư viện bằng cơ sở dữ liệu quan hệ với ba bảng chính:
SACH (MaSach, TenSach, TacGia, NamXB, TheLoai, SoLuong): Lưu thông tin về sách, bao gồm mã sách, tên, tác giả, năm xuất bản, thể loại và số lượng tồn kho.
SINHVIEN (MaSV, TenSV, Khoa): Lưu trữ thông tin về sinh viên, gồm mã số, tên và khoa học.
MUONTRA (MaSV, MaSach, NgayMuon, NgayTra, SoLuong): Theo dõi các giao dịch mượn sách, bao gồm mã sinh viên, mã sách, ngày mượn, ngày trả và số lượng.
Hệ thống này giúp thư viện quản lý và theo dõi sách hiệu quả, đồng thời cải thiện khả năng phục vụ sinh viên trong việc tiếp cận tài liệu học tập. Một sinh viên nhận định như sau:', '[{"key":"a","text":"Bảng SACH lưu trữ thông tin về các cuốn sách như tên sách, tác giả và số lượng."},{"key":"b","text":"Bảng SINHVIEN chứa thông tin liên quan đến mã số sinh viên và lớp học của họ."},{"key":"c","text":"Bảng MUONTRA cho phép theo dõi các giao dịch mượn sách và ngày trả sách của sinh viên."},{"key":"d","text":"Trường có thể sử dụng thông tin từ bảng MUONTRA để phân tích thói quen mượn sách của sinh viên và điều chỉnh số lượng sách trong thư viện cho phù hợp."}]'::jsonb),
  ('c76225fa-f89a-4f4c-a6b6-5a3e082497c2'::uuid, '12-B', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📝 **Đề thi thử các tỉnh / sở:** DE 0501-BEN TRE

Một trung tâm đào tạo nghề có 20 máy tính dành cho học viên và 3 máy tính dành cho giảng viên. Hệ thống mạng tại trung tâm được thiết lập để kết nối tất cả các máy tính, phục vụ cho việc giảng dạy và học tập. Các thiết bị mạng đang sử dụng gồm: 1 Switch 24 cổng, 1 Router với 1 cổng WAN và 2 cổng LAN; cùng với các dây cáp mạng cần thiết.
Xem xét các nhận định sau và cho biết chúng đúng hay sai:', '[{"key":"a","text":"Switch được sử dụng để nhận diện địa chỉ IP và định tuyến dữ liệu giữa các máy tính."},{"key":"b","text":"Router có khả năng kết nối mạng nội bộ với Internet và phân phối địa chỉ IP cho các thiết bị trong mạng."},{"key":"c","text":"Tất cả các máy tính của học viên sẽ được kết nối vào Switch để truy cập mạng nội bộ."},{"key":"d","text":"Để mở rộng khả năng kết nối không dây cho học viên sử dụng thiết bị di động, trung tâm cần mua thêm một Access Point và kết nối vào Switch hoặc Router."}]'::jsonb),
  ('e78807df-e0fd-4066-ac51-bcd64716e8bf'::uuid, '11-F', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📝 **Đề thi thử các tỉnh / sở:** Tin 0533

Bạn B thiết kế cơ sở dữ liệu Quản lý thư viện gồm 3 bảng như sau:
● SACH (Masach, Tensach): lưu thông tin về sách (Mã sách, Tên sách).
● DOCGIA (MaDG, HoTenDG): lưu thông tin về độc giả (Mã độc giả, Họ tên độc giả).
● MUONSACH (MaDG, Masach): lưu thông tin mượn sách (Mã đọc giả, Mã sách).
Sau khi B trình bày thiết kế của mình trước lớp, một số học sinh khác có nhận xét như sau:', '[{"key":"a","text":"Với thiết kế như trên, một độc giả không thể mượn nhiều quyển sách."},{"key":"b","text":"Bảng SACH cần chọn trường Masach làm khóa chính, bảng DOCGIA cần chọn trường MaDG làm khóa chính. Mảng MUONSACH không có khóa chính."},{"key":"c","text":"Bảng SACH liên kết với bảng MUONSACH thông qua trường MaDG."},{"key":"d","text":"Để biết độc giả nào mượn quyển sách tên gì, cần phải liên kết cả 3 bảng lại với nhau."}]'::jsonb),
  ('1e933da9-05b7-43e9-a561-e51797600fb1'::uuid, '12-B', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📝 **Đề thi thử các tỉnh / sở:** Tin 0533

Gia đình bạn A có 1 máy tính để bàn, 2 máy tính xách tay, 1 tivi thông minh và 5 điện thoại thông minh. Bạn A cần kết nối mạng internet cho tất cả các thiết bị trong nhà.
Bạn A đưa ra các nhận xét sau về việc kết nối mạng cho gia đình:', '[{"key":"a","text":"Để chia sẻ dữ liệu giữa các thiết bị trong gia đình, phải sử dụng ứng dụng lưu trữ trực tuyến."},{"key":"b","text":"Để kết nối mạng cho máy tính để bàn, cần có dây mạng để kết nối hoặc gắn thiết bị thu nhận tín hiệu wifi."},{"key":"c","text":"Để đảm bảo tốc độ kết nối mạng, cần định kỳ thay thế modem."},{"key":"d","text":"Chỉ cần sử dụng một modem là có thể đảm bảo kết nối cho tất cả các thiết bị thông minh trong gia đình.\nB. Phần riêng"}]'::jsonb),
  ('83029e38-1b8d-48bc-a3ec-0b8483e0af00'::uuid, '12-F', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📝 **Đề thi thử các tỉnh / sở:** HA NOI-3210-2026

Cho đoạn mã HTML và CSS dưới đây: <head>
<style>
table {width: 50%;}
th {background-color: lightgray;}
</style>
</head>
<body>
<table border="1">
<tr>
<th><center>Họ tên</center></th>
<th><center>Lớp</center></th>
</tr>
<tr>
<td>Nguyễn An</td>
<td><center>12A</center></td>
</tr>
</table> </body>
Sau khi nghiên cứu, một nhóm học sinh đã đưa ra một số nhận xét như sau:', '[{"key":"a","text":"Đoạn mã trên tạo một bảng có đường viền."},{"key":"b","text":"Các ô tiêu đề của bảng có nền màu xám nhạt."},{"key":"c","text":"Chiều rộng bảng bằng chiều rộng của cửa sổ trình duyệt web."},{"key":"d","text":"Để tạo một cột \"STT\" ở bên trái bảng, chỉ cần thêm đoạn mã <th> STT </th> ngay sau thẻ <tr> đầu tiên trong đoạn mã trên, bảng vẫn hiển thị đúng cấu trúc và không bị lệch cột."}]'::jsonb),
  ('a8d40728-479b-4c96-a442-61d34aca9e6d'::uuid, '12-B', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📝 **Đề thi thử các tỉnh / sở:** HA NOI-3210-2026

Để cung cấp Internet cho hộ gia đình, nhà cung cấp dịch vụ Internet (ISP) thường lắp đặt một thiết bị Modem quang tích hợp đồng thời: chuyển đổi tín hiệu quang, định tuyến, phát sóng Wi-Fi và cung cấp các cổng LAN để thiết lập mạng nội bộ trong gia đình.
Sau khi tìm hiểu hệ thống mạng trên, một nhóm học sinh đưa ra các nhận định sau:', '[{"key":"a","text":"Thiết bị Modem quang có thể phát sóng Wi-Fi để điện thoại, máy tính xách tay kết nối vào mạng Internet."},{"key":"b","text":"Các cổng LAN trên thiết bị Modem quang không thể dùng để kết nối các thiết bị như máy tính, ti vi, camera IP."},{"key":"c","text":"Đặt Modem quang ở vị trí thoáng và gần trung tâm nhà giúp tín hiệu phủ đều hơn, giảm suy hao do tường và vật cản."},{"key":"d","text":"Để mở rộng vùng phủ sóng đến các khu vực cách xa Modem quang, có thể sử dụng dây cáp truyền thông để kết nối với điểm truy cập không dây (WAP) bổ sung.\nB. Phần riêng"}]'::jsonb),
  ('5abc8334-b3d5-45b8-a46a-92a5bacf13a0'::uuid, '12-F-CS', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'cs'::public.topic_track, '> 📝 **Đề thi thử các tỉnh / sở:** HA NOI-3210-2026

Một công ty muốn xây dựng hệ thống lọc thư rác cho các email gửi đến bộ phận chăm sóc khách hàng. Đơn vị này đã thu thập được 50.000 email từ các tháng trước và mỗi email đều được gán nhãn là “rác” hoặc “không rác”. Nhóm kĩ thuật sử dụng tập dữ liệu trên để huấn luyện mô hình, sau đó dùng mô hình để phân loại các email mới.
Trong quá trình thảo luận, một số nhân viên của công ty đưa ra các nhận định:', '[{"key":"a","text":"Bộ 50.000 email đã được gán nhãn “rác” hoặc “không rác” là tập dữ liệu để huấn luyện mô hình học máy cho bài toán phân loại thư rác."},{"key":"b","text":"Đối với mỗi email mới, hệ thống sẽ xuất ra email kèm nhãn dự đoán là “rác” hoặc “không rác”."},{"key":"c","text":"Mô hình học máy được sử dụng trong bài toán này là học không có giám sát."},{"key":"d","text":"Có thể kết luận mô hình tốt nếu huấn luyện trên toàn bộ 50.000 email rồi đo độ chính xác cũng trên chính 50.000 email đó."}]'::jsonb),
  ('963ee83d-8542-459b-a82c-54673c960c79'::uuid, '11-F-ICT', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'ict'::public.topic_track, '> 📝 **Đề thi thử các tỉnh / sở:** HA NOI-3210-2026

Để xây dựng phần mềm quản lí bán hàng của gia đình, một bạn học sinh đã thiết kế cơ sở dữ liệu gồm các bảng:
SANPHAM (maSP, tenSP, giaNhap, giaBan): lưu thông tin mã sản phẩm, tên sản phẩm, giá nhập, giá bán của sản phẩm; mỗi sản phẩm có một mã duy nhất.
KHACHHANG (maKH, tenKH, soDT, diaChi): lưu thông tin mã khách hàng, tên khách hàng, số điện thoại và địa chỉ; mỗi khách hàng có một mã duy nhất.
DONHANG (maDH, maKH, ngayBan): lưu thông tin đơn hàng gồm mã đơn hàng, mã khách hàng, ngày bán hàng; mỗi đơn hàng có một mã duy nhất.
CHITIET (maDH, maSP, soLuong): lưu các mặt hàng trong từng đơn hàng bao gồm mã đơn hàng, mã sản phẩm, số lượng.
Sau khi tìm hiểu các phần mềm để quản trị cơ sở dữ liệu trên, bạn học sinh đó đưa ra các ý kiến sau:', '[{"key":"a","text":"Trường maSP là khóa chính của bảng SANPHAM."},{"key":"b","text":"Để truy xuất thông tin về giá bán (giaBan) của một mã sản phẩm có trong một đơn hàng cụ thể, người dùng cần truy xuất dữ liệu từ hai bảng SANPHAM và DONHANG."},{"key":"c","text":"Trong bảng DONHANG, trường maKH là khóa ngoài liên kết với bảng KHACHHANG, do đó mỗi đơn hàng xác định được tên khách hàng đã mua."},{"key":"d","text":"Để liệt kê các mã đơn hàng có bán sản phẩm tên là ''A'' có thể thực hiện truy vấn sau:\nSELECT DONHANG.maDH\nFROM DONHANG INNER JOIN SANPHAM\nON DONHANG.maSP = SANPHAM.maSP\nWHERE SANPHAM.tenSP = ''A''"}]'::jsonb),
  ('356dcd47-b810-4198-a0e5-1464c7f2ef7c'::uuid, '12-F-ICT', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'ict'::public.topic_track, '> 📝 **Đề thi thử các tỉnh / sở:** HA NOI-3210-2026

Một công ty du lịch đang sử dụng một phần mềm tạo trang web để xây dựng website quảng bá các tour du lịch mới. Website có trang chủ và các trang chuyên đề: "Tour trong nước", "Tour nước ngoài" và "Đặt chỗ". Website cần có hình ảnh thu hút và liên kết đến các trang chi tiết giới thiệu từng điểm du lịch. Trong quá trình xây dựng và phát hành website này, một số nhân viên đưa ra các ý kiến sau:', '[{"key":"a","text":"Phần mềm tạo trang web cho phép người dùng thay thế các hình ảnh mặc định trong mẫu có sẵn bằng hình ảnh chất lượng cao khác."},{"key":"b","text":"Để trang \"Đặt chỗ\" có thể nhận thông tin đăng ký từ khách hàng, nên sử dụng chức năng Biểu mẫu tích hợp sẵn trong phần mềm tạo trang web."},{"key":"c","text":"Khi muốn thay đổi tên của mục \"Tour trong nước\" thành \"Du lịch nội địa\" trên thanh điều hướng, bắt buộc phải chỉnh sửa trực tiếp mã nguồn HTML."},{"key":"d","text":"Để người dùng từ trang \"Tour trong nước\" chuyển nhanh sang trang \"Đặt chỗ\", cần tạo trang \"Đặt chỗ\" như một trang con nằm bên trong trang J''Tour trong nước\" trên thanh điều hướng."}]'::jsonb),
  ('0f1a9b36-fc74-46f4-aa04-1964dd664f33'::uuid, '11-F-ICT', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'ict'::public.topic_track, '> 📝 **Đề thi thử các tỉnh / sở:** Ma de thi 0501 Tin hoc TT lan 2 (2025-2026)

Cho cơ sở dữ liệu quản lí điểm của nhà trường gồm các bảng hocsinh, monhoc và diem.
hocsinh(idHocsinh, hoten, lop, namBD)
monhoc(idMonhoc, tenmon)
diem(idHocsinh, idMonhoc, hocki, hesodiem, diem)
Nhà trường muốn khai thác dữ liệu để xem bảng điểm và xếp hạng học sinh theo điểm trung bình.
Một số bạn học sinh đưa ra các nhận định sau:', '[{"key":"a","text":"Cần sử dụng JOIN giữa bảng hocsinh và diem theo idHocsinh để hiển thị họ tên học sinh kèm điểm các môn."},{"key":"b","text":"Trong Excel, có thể dùng hàm AVERAGE trực tiếp trên cột điểm để thay thế hoàn toàn cho việc tính trung bình có hệ số trong cơ sở dữ liệu."},{"key":"c","text":"Để tính điểm trung bình và xếp hạng học sinh từ cao xuống thấp sử dụng câu lệnh:\nSELECT hocsinh.hoten SUM(diem.diem * diem.hesodiem) / SUM(diem.hesodiem) AS diemTB\nFROM hocsinh INNER JOIN diem ON hocsinh.idHocsinh = diem.idHocsinh\nGROUP BY hocsinh.idHocsinh, hocsinh.hoten ORDER BY diemTB DESC;"},{"key":"d","text":"Chỉ cần sử dụng bảng monhoc là có thể tính được điểm trung bình và xếp hạng học sinh mà không cần bảng diem."}]'::jsonb),
  ('f7f80407-ef61-4b11-a744-b956800bb62e'::uuid, '11-F-CS', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'cs'::public.topic_track, '> 📝 **Đề thi thử các tỉnh / sở:** Tin - Đề 0501

Chọn một trong hai ngôn ngữ Python hoặc C++ để tìm hiểu chương trình sau đây.
Viết bằng ngôn ngữ C++
Viết bằng ngôn ngữ Python
int binary_search(const vector<int>& arr, int left, int right, int x) {
if (left > right) return -1;
int mid = (left + right) / 2;
if (arr[mid] == x) return mid;
else if (arr[mid] > x) return binary_search(arr, left, mid - 1, x);
else return binary_search(arr, mid + 1, right, x); }
def binary_search(arr, left, right, x):
if left > right: return -1
mid = (left + right) // 2
if arr[mid] == x: return mid
elif arr[mid] > x: return binary_search(arr, left, mid - 1, x)
else: return binary_search(arr, mid + 1, right, x)
Một số bạn học sinh nhận xét về chương trình trên như sau:', '[{"key":"a","text":"Hàm binary_search là một ví dụ của thuật toán tìm kiếm tuyến tính đệ quy."},{"key":"b","text":"Điều kiện dừng của thuật toán là khi left > right, trả về -1."},{"key":"c","text":"Khi giá trị cần tìm nằm ở giữa danh sách, thuật toán tìm kiếm trong thời gian ngắn nhất."},{"key":"d","text":"Nếu danh sách chưa được sắp xếp, kết quả của tìm kiếm có thể không chính xác."}]'::jsonb),
  ('1e3eb06e-7af6-4ef7-a951-1e7bdc6cb6c8'::uuid, '12-F-ICT', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'ict'::public.topic_track, '> 📝 **Đề thi thử các tỉnh / sở:** Tin - Đề 0501

Một nhóm học sinh thiết kế một website giới thiệu trường THPT của mình. Nội dung website gồm các mục như: Giới thiệu trường, Hình ảnh hoạt động, Tin tức, Liên hệ. Logo của trường cần hiển thị ở mọi trang, và website có thể xem tốt trên điện thoại di động.
Sau đây là các ý kiến được đưa ra trong nhóm:', '[{"key":"a","text":"Nên chèn Logo bằng cách dán vào từng bài viết trong phần nội dung chính, để đảm bảo logo hiện thị trên mọi trang."},{"key":"b","text":"Có thể sử dụng phần mềm như Google Sites để tạo website mà không cần biết lập trình."},{"key":"c","text":"Tất cả các trang con của website bắt buộc phải gộp chung vào một tệp HTML duy nhất thì website mới hoạt động được."},{"key":"d","text":"Nên sử dụng các mẫu (templates) có bố cục phản hồi (responsive) để phù hợp với máy tính và điện thoại."}]'::jsonb),
  ('1204fea9-20b5-4e74-aebe-dd0680778fb8'::uuid, '11-F-ICT', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'ict'::public.topic_track, '> 📝 **Đề thi thử các tỉnh / sở:** Tin - Đề 0502

Một cửa hàng quản lý việc bán hàng bằng cơ sở dữ liệu quan hệ gồm 3 bảng:
- Bảng SAN_PHAM (MaSP, TenSP, Giaban) lưu thông tin: mã sản phẩm, tên sản phẩm, giá bán.
- Bảng KHACH_HANG (MaKH, TenKH, Diachi, SDT) lưu thông tin: mã khách hàng, tên khách hàng, địa chỉ, số điện thoại.
- Bảng HOA_DON (MaHD, MaKH, MaSP, Soluong, Ngaylap) lưu thông tin: mã hóa đơn, mã khách hàng, mã sản phẩm, số lượng, ngày lập hóa đơn.
Một khách hàng có thể mua nhiều sản phẩm và một sản phẩm có thể được nhiều khách hàng mua. Một số nhân viên đưa ra các nhận xét:', '[{"key":"a","text":"TenKH là một trường tương ứng với một cột của bảng KHACH_HANG."},{"key":"b","text":"Bộ hai thuộc tính MaHD và MaSP là khóa chính của bảng HOA_DON."},{"key":"c","text":"Để quản lý dữ liệu của cửa hàng, nên sử dụng hệ cơ sở dữ liệu tập trung thay vì phân tán."},{"key":"d","text":"Câu lệnh SQL sau đây liệt kê tên khách hàng và tên sản phẩm trong hóa đơn có mã là \"HD001\".\nSELECT KHACH_HANG.TenKH, SAN_PHAM.TenSP\nFROM KHACH_HANG\nINNER JOIN HOA_DON ON KHACH_HANG.MaKH = HOA_DON.MaKH\nINNER JOIN SAN_PHAM ON HOA_DON.MaSP = SAN_PHAM.MaSP\nWHERE HOA_DON.MaHD = “HD001”;\nB. Phần riêng"}]'::jsonb),
  ('19d837fc-a0e1-4803-a8b4-4e506620a26d'::uuid, '12-F-CS', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'cs'::public.topic_track, '> 📝 **Đề thi thử các tỉnh / sở:** Tin - Đề 0502

Tại một trường THPT, một nhóm học sinh lớp 12 đã xây dựng một ứng dụng học máy nhằm dự đoán điểm thi tốt nghiệp THPT của học sinh dựa trên dữ liệu các năm trước. Bộ dữ liệu thu thập gồm 1000 học sinh từ các khóa trước. Mỗi bản ghi trong bộ dữ liệu gồm các đặc trưng sau:
Số buổi học thêm mỗi tuần
Số buổi nghỉ học trong năm
Điểm trung bình môn Toán, Văn, Anh trong năm lớp 12
Điểm thi thử TN THPT
Điểm thi tốt nghiệp THPT (dùng làm nhãn trong huấn luyện)
Một số học sinh đưa ra các nhận xét sau:', '[{"key":"a","text":"Phương pháp học máy được sử dụng ở đây là học có giám sát."},{"key":"b","text":"“Điểm thi thử THPT Quốc gia” là nhãn của dữ liệu."},{"key":"c","text":"Mô hình học máy có thể được dùng để dự đoán điểm thi tốt nghiệp cho học sinh năm nay nếu có dữ liệu đầu vào cùng định dạng."},{"key":"d","text":"Nếu có thêm thông tin như thời gian tự học ở nhà mỗi tuần, có thể cải thiện độ chính xác của mô hình."}]'::jsonb),
  ('2b60eabf-63f4-4707-ac1f-34a6fbe99be7'::uuid, '11-F-CS', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'cs'::public.topic_track, '> 📝 **Đề thi thử các tỉnh / sở:** Tin - Đề 0502

Chọn một trong hai ngôn ngữ Python hoặc C++ để tìm hiểu chương trình sau đây:
Viết bằng ngôn ngữ C++
Viết bằng ngôn ngữ Python
int linearSearchRecursive(const vector<int>& arr, int index, int x) {
if (index >= arr.size()) return -1;
if (arr[index] == x) return index;
return linearSearchRecursive(arr, index + 1, x); }
def linear_search_recursive(arr, index, x):
if index >= len(arr): return -1
if arr[index] == x: return index
return linear_search_recursive(arr, index + 1, x)
Một số bạn học sinh nhận xét về chương trình trên như sau:', '[{"key":"a","text":"Thuật toán sử dụng đệ quy để duyệt qua từng phần tử trong danh sách."},{"key":"b","text":"Điều kiện dừng là khi phần tử bằng với giá trị cần tìm."},{"key":"c","text":"Độ phức tạp của thuật toán này là O(log n) trong trường hợp tốt nhất."},{"key":"d","text":"Khi phần tử cần tìm không có trong danh sách, hàm sẽ trả về -1."}]'::jsonb),
  ('100d1d04-002c-4c0e-a21f-f1855f86647d'::uuid, '12-F-ICT', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'ict'::public.topic_track, '> 📝 **Đề thi thử các tỉnh / sở:** Tin - Đề 0502

Một nhóm học sinh thiết kế website quảng bá du lịch địa phương. Website có các mục như: Danh lam thắng cảnh, Lễ hội truyền thống, Món ăn đặc sản. Nhóm thống nhất sử dụng phần mềm tạo web có sẵn mẫu.
Sau đây là các ý kiến được đưa ra:', '[{"key":"a","text":"Có thể sử dụng bất kỳ mẫu giao diện nào vì mẫu nào cũng phù hợp với nội dung du lịch."},{"key":"b","text":"Website nên chia thành các trang con tương ứng với từng chuyên mục."},{"key":"c","text":"Ảnh đại diện (thumbnail) cho mỗi bài viết nên được dùng để tăng tính hấp dẫn trực quan."},{"key":"d","text":"Phần mềm tạo website không hỗ trợ tạo menu liên kết giữa các trang nên cần tạo thủ công bằng mã HTML."}]'::jsonb),
  ('4af48ee3-f81c-426a-a6b2-3de5336d9e38'::uuid, '11-F-ICT', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'ict'::public.topic_track, '> 📝 **Đề thi thử các tỉnh / sở:** Tin - Đề 0502

Cho cơ sở dữ liệu quản lý bán hàng của một cửa hàng bán xe máy điện với 3 bảng sau:
- KHACHHANG (MaKH, TenKH, DiaChi)Lưu thông tin về khách hàng: mã khách, họ tên khách, địa chỉ.
- HOADON (MaHD, MaKH, NgayMua) Lưu thông tin về hóa đơn: mã hóa đơn, mã khách, ngày mua.
- HANGBAN (MaHD, TenHang, SoLuong, DonGia, ThanhTien) Lưu thông tin về hàng hóa: mã hóa đơn, tên hàng, số lượng, đơn giá, thành tiền.
Một số bạn học sinh có ý kiến về việc sử dụng các phần mềm khai thác cơ sở dữ liệu trên như sau:', '[{"key":"a","text":"Phần mềm bảng tính Excel có thể tự động liên kết ba bảng này để trích xuất danh sách mặt hàng đã bán."},{"key":"b","text":"Dùng Excel có thể biểu diễn số lượng từng mặt hàng đã bán bằng biểu đồ cột."},{"key":"c","text":"Phần mềm quản trị cơ sở dữ liệu không thể tính tổng doanh số từng ngày vì dữ liệu bị phân tán trên nhiều bảng."},{"key":"d","text":"Nếu chỉ có bảng HANGBAN, vẫn có thể xác định được thông tin khách hàng đã mua hàng."}]'::jsonb),
  ('854b2c5e-67bf-479c-a6e9-b1efc1c69bf6'::uuid, '11-F', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📝 **Đề thi thử các tỉnh / sở:** CHU DE 11F Ngôn ngữ truy vấn SQL

Đánh giá tính đúng (Đ) hay sai (S) của các nhận định sau về các lệnh thao tác dữ liệu cơ bản (DML) trong SQL:', '[{"key":"a","text":"Lệnh DELETE FROM không thể được sử dụng nếu không có mệnh đề WHERE."},{"key":"b","text":"Lệnh INSERT INTO bắt buộc phải cung cấp giá trị cho tất cả các cột của bảng."},{"key":"c","text":"Lệnh UPDATE cho phép tăng giá trị của một cột (ví dụ: SET Gia = Gia + 10)."},{"key":"d","text":"Nếu DELETE FROM TenBang được thực hiện mà không có WHERE, tất cả dữ liệu trong bảng sẽ bị xóa."}]'::jsonb),
  ('ef097ebd-029c-4a82-a0b1-461e0b04c399'::uuid, '11-F', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📝 **Đề thi thử các tỉnh / sở:** CHU DE 11F Ngôn ngữ truy vấn SQL

Để tạo lập một bảng CSDL (sử dụng DDL), những thông tin nào sau đây là bắt buộc phải xác định?', '[{"key":"a","text":"Tên của bảng."},{"key":"b","text":"Tên và kiểu dữ liệu cho từng cột."},{"key":"c","text":"Cột (hoặc tập hợp cột) được chọn làm Khóa chính (Primary Key)."},{"key":"d","text":"Dữ liệu thực tế của 10 bản ghi đầu tiên."}]'::jsonb),
  ('3e4716ff-3405-4e18-a9fd-a2727ffc507e'::uuid, '11-F', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📝 **Đề thi thử các tỉnh / sở:** CHU DE 11F Ngôn ngữ truy vấn SQL

Đánh giá tính đúng (Đ) hay sai (S) của các nhận định sau về các loại lệnh trong SQL:', '[{"key":"a","text":"Nhóm lệnh DDL (Data Definition Language) dùng để tạo ra các bảng, cột và ràng buộc."},{"key":"b","text":"Nhóm lệnh DML (Data Manipulation Language) bao gồm các lệnh CREATE TABLE và DROP TABLE."},{"key":"c","text":"Lệnh SELECT thuộc nhóm DML, vì nó thao tác trên dữ liệu."},{"key":"d","text":"Lệnh ALTER TABLE thuộc nhóm DDL (Data Definition Language)."}]'::jsonb),
  ('7d78a36e-b014-4a99-af94-b101db3761c4'::uuid, '11-F', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📝 **Đề thi thử các tỉnh / sở:** Chủ đề 11F - NEO

Cho cơ sở dữ liệu quản lí bán xe của một cửa hàng với 3 bảng có cấu trúc sau đây:
KHACHHANG (MaKH PK, TenKH, DiaChi, SDT)
XE (MaXe PK, TenXe, HangXe, MauSac, NamSX, GiaBan, LuongTK)
HOADON (MaHD PK, MaKH FK, MaXe FK, NgayBan, SoLuong, TongTien)
Phát biểu sau đây là Đúng hay Sai dựa trên cấu trúc CSDL trên?', '[{"key":"a","text":"Trong bảng HOADON, nếu có hai dòng có cùng MaXe và NgayBan thì chúng chắc chắn là của cùng một khách hàng."},{"key":"b","text":"Bảng HOADON có mối quan hệ \"nhiều-một\" với bảng KHACHHANG vì một khách hàng có thể có nhiều hóa đơn."},{"key":"c","text":"Khi xóa một hóa đơn thì dữ liệu ở bảng HOADON và bảng XE bị thay đổi do cả hai bảng đều cùng chứa dữ liệu MaXe."},{"key":"d","text":"MaXe ở bảng HOADON có thể được chọn làm khóa chính."}]'::jsonb),
  ('33e135fa-5fc9-41f9-acd6-476ca7534ff3'::uuid, '11-F', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📝 **Đề thi thử các tỉnh / sở:** Chủ đề 11F - NEO

Một phần mềm quản lí sách sử dụng cơ sở dữ liệu quan hệ (được đặt tên là thuvien) gồm ba bảng được mô tả như sau: SACH (tensach, masach, trangthai); MUONSACH (mahocsinh, ngaymuon, masach); TRASACH (mahocsinh, ngaytra, masach, quahan).
Phát biểu sau đây là Đúng hay Sai về cấu trúc và khai thác CSDL trên?', '[{"key":"a","text":"Khóa chính của bảng SACH là trangthai."},{"key":"b","text":"Ghép hai trường ngaytra và quahan làm khóa chính cho bảng TRASACH."},{"key":"c","text":"Để thống kê số lượng sách quá hạn trả trong một khoảng thời gian nhất định, cần xây dựng một truy vấn SQL phức tạp, kết hợp dữ liệu từ bảng TRASACH và MUONSACH, đồng thời tính toán dựa trên cột quahan và ngaytra."},{"key":"d","text":"Để cải thiện hiệu suất truy vấn và giảm thời gian xử lý khi thống kê số lượng sách mượn theo từng học sinh, ta có thể tạo chỉ mục (index) trên cột mahocsinh của bảng MUONSACH."}]'::jsonb),
  ('e158dfae-d461-46b6-a2bc-49e46a921471'::uuid, '11-F', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📝 **Đề thi thử các tỉnh / sở:** Chủ đề 11F - NEO

Một nhóm học sinh đang thiết kế CSDL Quản lí bệnh nhân để hỗ trợ việc lưu trữ thông tin bệnh nhân, đơn thuốc và lịch khám. Hệ thống gồm các bảng sau:
BENH_NHAN (Ma_BN PK, Ho_ten, CCCD)
LICH_KHAM (Ma_LK PK, Ma_BN FK, Ngay_kham)
DON_THUOC (Ma_DT PK, Ma_LK FK, Ma_Thuoc)
Trong quá trình xây dựng CSDL trên, phát biểu sau đây là Đúng hay Sai?', '[{"key":"a","text":"Khóa chính của bảng LICH_KHAM là {Ma_LK, MA_BN}."},{"key":"b","text":"Bệnh viện muốn tìm danh sách các bệnh nhân đã từng khám bệnh. Cần thực hiện lệnh truy vấn như sau: SELECT * FROM BENH_NHAN WHERE Ma_BN NOT IN (SELECT Ma_BN FROM LICH_KHAM)."},{"key":"c","text":"Câu lệnh UPDATE có thể được sử dụng để thay đổi giá trị của một thuộc tính không phải khóa chính mà không ảnh hưởng đến các bảng khác."},{"key":"d","text":"Bảng LICH_KHAM liên kết với bảng DON_THUOC qua trường Ma_LK và liên kết với bảng BENH_NHAN qua Ma_BN."}]'::jsonb),
  ('ae1d1d48-a194-43cd-ae56-d0f92c7faf86'::uuid, '11-F-ICT', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'ict'::public.topic_track, '> 📝 **Đề thi thử các tỉnh / sở:** Chủ đề 11F - NEO

Một trung tâm đào tạo có cơ sở dữ liệu gồm ba bảng sau:
HOCVIEN (MaHV PK, TenHV, KhoaHoc)
DANGKY (MaDK PK, MaHV FK, NgayDK)
KHOAHOC (MaDK FK, TenKhoaHoc, DiemTB, HocPhi)
(Lưu ý: Giả sử MaDK trong KHOAHOC là Khóa Chính, và MaDK trong DANGKY là Khóa Ngoại.)
Phát biểu sau đây là Đúng hay Sai về việc sử dụng các phần mềm khai thác cơ sở dữ liệu này?', '[{"key":"a","text":"Phần mềm bảng tính Excel có thể tạo biểu đồ phân tích học phí của từng khóa học một cách thuận tiện."},{"key":"b","text":"Để tìm danh sách các khóa học của một học viên cụ thể, cần thực hiện truy vấn kết hợp giữa bảng HOCVIEN và KHOAHOC. Truy vấn này sẽ thông qua bảng trung gian DANGKY, vì HOCVIEN và KHOAHOC không liên kết trực tiếp với nhau."},{"key":"c","text":"Nếu bảng KHOAHOC được lưu trong bảng tính Excel, bạn có thể dùng hàm AVERAGE để tính điểm trung bình của các khóa học."},{"key":"d","text":"Phần mềm quản trị cơ sở dữ liệu có thể tính tổng học phí của các học viên chỉ với bảng KHOAHOC."}]'::jsonb),
  ('2a502cea-98bd-44ac-a4b6-6b06fc473c57'::uuid, '11-F', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📝 **Đề thi thử các tỉnh / sở:** Chủ đề 11F - NEO

Để quản lý điểm thi Tốt nghiệp THPT của học sinh trong toàn quốc, Bộ Giáo dục và đào tạo thiết kế CSDL quan hệ gồm 2 bảng và lưu trữ tại máy chủ của Bộ:
HOSO (Số báo danh, Họ và tên, Ngày sinh, Nơi sinh, Số điện thoại, Căn cước công dân).
DIEM (Số báo danh, Điểm môn 1, Điểm môn 2, Điểm môn 3, Điểm môn 4).
Phát biểu sau đây là Đúng hay Sai về CSDL trên?', '[{"key":"a","text":"Dữ liệu có thể tổ chức lưu trữ trong một bảng để tăng tốc độ xử lý."},{"key":"b","text":"Có thể chọn một trong ba trường Số báo danh, Số điện thoại hoặc Căn cước công dân để làm khóa chính cho bảng HOSO."},{"key":"c","text":"Dữ liệu thuộc mô hình CSDL tập trung."},{"key":"d","text":"Để thông báo kết quả thi đến các thí sinh, cần sử dụng dữ liệu của cả hai bảng HOSO và DIEM."}]'::jsonb)
) AS v(id, topic_code, question_type, cognitive_level, track, content_md, options)
JOIN public.topics t ON t.code = v.topic_code
ON CONFLICT (id) DO NOTHING;

INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
SELECT v.question_id, v.correct_answer, v.explanation_md
FROM (VALUES
  ('222e14d5-1e06-491d-a7dd-26b4e75ca8d6'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Hệ thống xử lí ngôn ngữ tự nhiên dùng trong trợ lý ảo.'),
  ('a78ce892-5eb8-4c8e-acf7-8ca30ec11b1d'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Dùng AI dành cho doanh nghiệp có cam kết bảo mật dữ liệu.'),
  ('291e5eb6-5c23-445b-ad25-91f39d4bef4c'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Là địa chỉ do người dùng hoặc quản trị viên thiết lập cố định cho thiết bị.'),
  ('61d5413a-f377-46cc-aa67-94fe7de421ce'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Vì công nghệ thông tin thay đổi rất nhanh, đòi hỏi người lao động phải liên tục cập nhật kiến thức mới.'),
  ('4802125e-8278-4fa2-a191-b17bb115404d'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: TCP.'),
  ('fc256228-0f69-429b-ae73-a3ac011d8f94'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Nhà thiết kế giao diện người dùng (UI/UX Designer).'),
  ('d862c239-d16a-4f09-a657-0f07ac513828'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: 253 địa chỉ.'),
  ('af11d8b6-f36f-45ff-af5e-bd24b0468626'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Chỉ định tệp hình ảnh sẽ được hiển thị trên trang web.'),
  ('66a5851b-7afa-40b7-ae40-f8b073a605b1'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: AI yếu.'),
  ('627fde16-6f2a-487b-a0be-250476e792fe'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: <p style="color: red;">'),
  ('b3bf1f56-64e7-4a31-a48f-d7e4db9d186b'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Vì AI có thể tự động hóa một số công việc, đồng thời tạo ra những nghề mới liên quan đến AI.'),
  ('d1dd754e-70e6-42f4-a321-926a60b17ce4'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Khai báo loại tài liệu HTML để trình duyệt hiển thị trang web đúng chuẩn.'),
  ('db794501-6315-4879-ad63-68c46517eecc'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Làm suy giảm khả năng thấu cảm và nhận diện cảm xúc thực do thiếu các tín hiệu phi ngôn ngữ.'),
  ('ccad381e-cd76-494b-a7a0-2741c0fef7bd'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: CSS trực tiếp trong thẻ HTML.'),
  ('bfe7dbfd-60c9-4f73-a7b6-148ae7780dfe'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: ID dùng cho một phần tử duy nhất, Class có thể dùng cho nhiều phần tử.'),
  ('cfff06fc-9c85-4b61-a312-a41b33064070'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Vô hiệu hóa nút, người dùng không thể nhấn.'),
  ('07fb8f52-a5ad-4a00-a753-bdbdacae384d'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: <input type="text" maxlength="10">'),
  ('a2fba591-9de7-4307-a091-9c92d3128f86'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Sự cạn kiệt không gian địa chỉ IP.'),
  ('75890e53-f465-4eb0-adda-1ceca3a9da44'::uuid, '{"a":true,"b":true,"c":false,"d":true}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Đúng; b) Đúng; c) Sai; d) Đúng.'),
  ('c76b3afd-35ab-4597-ae7f-9136848d895f'::uuid, '{"a":false,"b":true,"c":false,"d":true}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Sai; b) Đúng; c) Sai; d) Đúng.'),
  ('f78aa21d-3204-47b2-a18c-3f5f68a9617a'::uuid, '{"a":true,"b":true,"c":false,"d":false}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Đúng; b) Đúng; c) Sai; d) Sai.'),
  ('87c5a346-a514-46c1-a917-9b1fb54fe3f8'::uuid, '{"a":false,"b":true,"c":false,"d":true}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Sai; b) Đúng; c) Sai; d) Đúng.'),
  ('793ad8c1-935a-42b9-a8a6-a31f96a49230'::uuid, '{"a":false,"b":true,"c":false,"d":true}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Sai; b) Đúng; c) Sai; d) Đúng.'),
  ('d1c333ae-792b-45c7-ad6b-ecd0ba38a0c8'::uuid, '{"a":true,"b":true,"c":false,"d":false}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Đúng; b) Đúng; c) Sai; d) Sai.'),
  ('e3427bf8-dd4e-44d1-ab39-869479d64041'::uuid, '{"a":true,"b":false,"c":true,"d":false}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Đúng; b) Sai; c) Đúng; d) Sai.'),
  ('4f8f896a-1be4-4ac5-a042-8b84f255fa64'::uuid, '{"a":true,"b":true,"c":false,"d":false}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Đúng; b) Đúng; c) Sai; d) Sai.'),
  ('95f54ebb-990d-4540-a624-266880f7dbbf'::uuid, '{"a":true,"b":true,"c":false,"d":false}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Đúng; b) Đúng; c) Sai; d) Sai.'),
  ('b3dea886-72c4-4b62-a939-f3408e8e3190'::uuid, '{"a":true,"b":true,"c":false,"d":true}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Đúng; b) Đúng; c) Sai; d) Đúng.'),
  ('1b16b1c7-8597-4ff9-aee6-c5c394485cc8'::uuid, '{"a":true,"b":true,"c":false,"d":false}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Đúng; b) Đúng; c) Sai; d) Sai.'),
  ('66c7147e-8852-4899-acc0-ed27ef5515de'::uuid, '{"a":true,"b":true,"c":false,"d":true}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Đúng; b) Đúng; c) Sai; d) Đúng.'),
  ('90c89a6b-ebb1-4b89-a7ff-7b3fd4fc8829'::uuid, '{"a":true,"b":true,"c":false,"d":true}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Đúng; b) Đúng; c) Sai; d) Đúng.'),
  ('1793a85d-c80a-4b90-a8e0-04e8f48d0dcd'::uuid, '{"a":true,"b":true,"c":false,"d":true}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Đúng; b) Đúng; c) Sai; d) Đúng.'),
  ('70d2346e-988f-4ce6-a0e6-7a03f9bf9183'::uuid, '{"a":false,"b":true,"c":false,"d":true}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Sai; b) Đúng; c) Sai; d) Đúng.'),
  ('5eb0a203-63d8-4ab8-aa1c-b848c5f29439'::uuid, '{"a":false,"b":true,"c":false,"d":true}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Sai; b) Đúng; c) Sai; d) Đúng.'),
  ('2cc2fee8-308b-4e75-a54d-a059b3998cba'::uuid, '{"a":false,"b":false,"c":true,"d":true}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Sai; b) Sai; c) Đúng; d) Đúng.'),
  ('c0184f7b-eca4-423d-a84a-99d4d296a958'::uuid, '{"a":true,"b":false,"c":true,"d":true}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Đúng; b) Sai; c) Đúng; d) Đúng.'),
  ('e3664c91-d3ea-4a84-aff6-b7b1803aa197'::uuid, '{"a":false,"b":true,"c":false,"d":true}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Sai; b) Đúng; c) Sai; d) Đúng.'),
  ('1d105fba-e3c7-46c8-a8af-fb0257318214'::uuid, '{"a":true,"b":true,"c":false,"d":false}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Đúng; b) Đúng; c) Sai; d) Sai.'),
  ('6d3ee42a-9042-472e-a9ee-6e2dc565bc67'::uuid, '{"a":true,"b":true,"c":false,"d":false}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Đúng; b) Đúng; c) Sai; d) Sai.'),
  ('6aeaadb0-2c96-4a4d-a285-15be036914ea'::uuid, '{"a":false,"b":false,"c":false,"d":true}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Sai; b) Sai; c) Sai; d) Đúng.'),
  ('b00c7301-f7d7-4d15-a409-97ff36f879b1'::uuid, '{"a":true,"b":false,"c":false,"d":true}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Đúng; b) Sai; c) Sai; d) Đúng.'),
  ('4667e9f7-36be-4961-a32b-7b7be626b731'::uuid, '{"a":false,"b":false,"c":true,"d":true}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Sai; b) Sai; c) Đúng; d) Đúng.'),
  ('92b8f29b-e6fe-4ee2-a9a4-17987dc56a33'::uuid, '{"a":true,"b":false,"c":true,"d":false}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Đúng; b) Sai; c) Đúng; d) Sai.'),
  ('4d658817-f3c6-4112-a4ca-55033b9ac7bf'::uuid, '{"a":true,"b":true,"c":false,"d":true}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Đúng; b) Đúng; c) Sai; d) Đúng.'),
  ('6cdc8cba-9a57-4d56-aa2c-905d759cff5c'::uuid, '{"a":true,"b":false,"c":true,"d":false}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Đúng; b) Sai; c) Đúng; d) Sai.'),
  ('055abce3-a635-424c-a587-02b9de877e80'::uuid, '{"a":true,"b":false,"c":false,"d":true}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Đúng; b) Sai; c) Sai; d) Đúng.'),
  ('939b0686-7ec7-4ade-a44d-5774710820a0'::uuid, '{"a":false,"b":false,"c":false,"d":true}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Sai; b) Sai; c) Sai; d) Đúng.'),
  ('fbd92dd3-e0be-4add-a273-640ff2ef5bb7'::uuid, '{"a":false,"b":false,"c":true,"d":true}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Sai; b) Sai; c) Đúng; d) Đúng.'),
  ('30808245-6d75-45ad-adf7-cf1bcebc5348'::uuid, '{"a":true,"b":true,"c":false,"d":true}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Đúng; b) Đúng; c) Sai; d) Đúng.'),
  ('f643fd08-2d03-4347-ac17-b7bd4d6c5999'::uuid, '{"a":true,"b":true,"c":false,"d":false}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Đúng; b) Đúng; c) Sai; d) Sai.'),
  ('6ea5562c-925e-4298-a624-55f25137cacc'::uuid, '{"a":true,"b":false,"c":true,"d":true}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Đúng; b) Sai; c) Đúng; d) Đúng.'),
  ('c76225fa-f89a-4f4c-a6b6-5a3e082497c2'::uuid, '{"a":false,"b":true,"c":true,"d":true}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Sai; b) Đúng; c) Đúng; d) Đúng.'),
  ('e78807df-e0fd-4066-ac51-bcd64716e8bf'::uuid, '{"a":false,"b":true,"c":false,"d":true}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Sai; b) Đúng; c) Sai; d) Đúng.'),
  ('1e933da9-05b7-43e9-a561-e51797600fb1'::uuid, '{"a":false,"b":true,"c":false,"d":false}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Sai; b) Đúng; c) Sai; d) Sai.'),
  ('83029e38-1b8d-48bc-a3ec-0b8483e0af00'::uuid, '{"a":true,"b":true,"c":false,"d":false}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Đúng; b) Đúng; c) Sai; d) Sai.'),
  ('a8d40728-479b-4c96-a442-61d34aca9e6d'::uuid, '{"a":true,"b":false,"c":true,"d":true}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Đúng; b) Sai; c) Đúng; d) Đúng.'),
  ('5abc8334-b3d5-45b8-a46a-92a5bacf13a0'::uuid, '{"a":true,"b":true,"c":false,"d":false}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Đúng; b) Đúng; c) Sai; d) Sai.'),
  ('963ee83d-8542-459b-a82c-54673c960c79'::uuid, '{"a":true,"b":false,"c":true,"d":false}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Đúng; b) Sai; c) Đúng; d) Sai.'),
  ('356dcd47-b810-4198-a0e5-1464c7f2ef7c'::uuid, '{"a":true,"b":true,"c":false,"d":false}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Đúng; b) Đúng; c) Sai; d) Sai.'),
  ('0f1a9b36-fc74-46f4-aa04-1964dd664f33'::uuid, '{"a":true,"b":false,"c":true,"d":false}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Đúng; b) Sai; c) Đúng; d) Sai.'),
  ('f7f80407-ef61-4b11-a744-b956800bb62e'::uuid, '{"a":false,"b":true,"c":true,"d":true}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Sai; b) Đúng; c) Đúng; d) Đúng.'),
  ('1e3eb06e-7af6-4ef7-a951-1e7bdc6cb6c8'::uuid, '{"a":false,"b":true,"c":false,"d":true}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Sai; b) Đúng; c) Sai; d) Đúng.'),
  ('1204fea9-20b5-4e74-aebe-dd0680778fb8'::uuid, '{"a":true,"b":false,"c":true,"d":false}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Đúng; b) Sai; c) Đúng; d) Sai.'),
  ('19d837fc-a0e1-4803-a8b4-4e506620a26d'::uuid, '{"a":true,"b":false,"c":true,"d":true}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Đúng; b) Sai; c) Đúng; d) Đúng.'),
  ('2b60eabf-63f4-4707-ac1f-34a6fbe99be7'::uuid, '{"a":true,"b":false,"c":false,"d":true}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Đúng; b) Sai; c) Sai; d) Đúng.'),
  ('100d1d04-002c-4c0e-a21f-f1855f86647d'::uuid, '{"a":false,"b":true,"c":true,"d":false}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Sai; b) Đúng; c) Đúng; d) Sai.'),
  ('4af48ee3-f81c-426a-a6b2-3de5336d9e38'::uuid, '{"a":false,"b":true,"c":false,"d":false}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Sai; b) Đúng; c) Sai; d) Sai.'),
  ('854b2c5e-67bf-479c-a6e9-b1efc1c69bf6'::uuid, '{"a":false,"b":false,"c":true,"d":true}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Sai; b) Sai; c) Đúng; d) Đúng.'),
  ('ef097ebd-029c-4a82-a0b1-461e0b04c399'::uuid, '{"a":true,"b":true,"c":true,"d":false}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Đúng; b) Đúng; c) Đúng; d) Sai.'),
  ('3e4716ff-3405-4e18-a9fd-a2727ffc507e'::uuid, '{"a":true,"b":false,"c":true,"d":true}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Đúng; b) Sai; c) Đúng; d) Đúng.'),
  ('7d78a36e-b014-4a99-af94-b101db3761c4'::uuid, '{"a":false,"b":true,"c":false,"d":false}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Sai; b) Đúng; c) Sai; d) Sai.'),
  ('33e135fa-5fc9-41f9-acd6-476ca7534ff3'::uuid, '{"a":false,"b":false,"c":false,"d":true}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Sai; b) Sai; c) Sai; d) Đúng.'),
  ('e158dfae-d461-46b6-a2bc-49e46a921471'::uuid, '{"a":false,"b":false,"c":true,"d":true}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Sai; b) Sai; c) Đúng; d) Đúng.'),
  ('ae1d1d48-a194-43cd-ae56-d0f92c7faf86'::uuid, '{"a":true,"b":true,"c":true,"d":false}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Đúng; b) Đúng; c) Đúng; d) Sai.'),
  ('2a502cea-98bd-44ac-a4b6-6b06fc473c57'::uuid, '{"a":false,"b":false,"c":true,"d":true}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Sai; b) Sai; c) Đúng; d) Đúng.')
) AS v(question_id, correct_answer, explanation_md)
JOIN public.questions q ON q.id = v.question_id
ON CONFLICT (question_id) DO NOTHING;

-- Batch 3 (75 câu)
INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
SELECT v.id, t.id, NULL, v.question_type, v.cognitive_level, v.track, v.content_md, v.options, false, true, false
FROM (VALUES
  ('562af989-bfda-48e7-a86b-6a8117a465f0'::uuid, '11-F', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📝 **Đề thi thử các tỉnh / sở:** Chủ đề 11F - NEO

Trong cơ sở dữ liệu phục vụ việc quản lý bán hàng có bảng Khách hàng với các cột Mã Khách hàng (khóa chính), Tên khách hàng, Địa chỉ và bảng Đơn hàng với các cột Mã đơn hàng (khóa chính), Mã Khách hàng, Ngày đặt hàng, Tổng tiền.
Phát biểu sau đây là Đúng hay Sai về cách tổ chức dữ liệu cho bài toán quản lý bán hàng trên?', '[{"key":"a","text":"Khóa ngoài của bảng Đơn hàng tham chiếu đến khóa chính của bảng Khách hàng để thực hiện liên kết giữa hai bảng."},{"key":"b","text":"Cần thiết lập liên kết 1 – n giữa bảng Đơn hàng với bảng Khách hàng."},{"key":"c","text":"Bảng Đơn hàng cần có một trường làm khóa ngoài để đảm bảo không thể thêm một đơn hàng cho một khách hàng không tồn tại."},{"key":"d","text":"Cần thêm cột Mã đơn hàng làm khóa ngoài trong bảng Khách hàng."}]'::jsonb),
  ('d1596167-4d39-4e44-a45c-1d3a557adfbe'::uuid, '11-F-ICT', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'ict'::public.topic_track, '> 📝 **Đề thi thử các tỉnh / sở:** Chủ đề 11F - NEO

Để quản lý việc quản lí thông tin giảng dạy tại một trường THTP, người ta xây dựng một phần mềm quản lí với cơ sở dữ liệu gồm 4 bảng, có cấu trúc như sau:
GIAO_VIEN (MaGV PK, Hoten, Gioitinh, Ns, Macon, Heso)
MON_HOC (MaMH PK, TenMH, Sotiet)
GIANG_DAY (MaLop FK, MaMH FK, MaGV FK, Tungay, Denngay) (Lưu ý: Khóa chính của bảng GIANG_DAY có thể là tổ hợp: {MaLop, MaMH, MaGV, Tungay})
LOP (MaLop PK, TenLop, Nienkhoa)
Phát biểu sau đây là Đúng hay Sai về CSDL trên?', '[{"key":"a","text":"Câu lệnh SQL sau đây liệt kê tên giáo viên, ngày sinh, hệ số lương đã được phân công giảng dạy tại lớp có mã 11A1:\nSELECT Hoten, Ns, Heso FROM GIANG_DAY INNER JOIN GIAO_VIEN ON GIANG_DAY.MaGV = GIAO_VIEN.MaGV WHERE MaLop = ''11A1'';"},{"key":"b","text":"Nhà trường chỉ sử dụng một máy tính để quản lí thông tin giảng dạy nên lựa chọn hệ CSDL tập trung (dữ liệu lưu trữ trên một máy chủ duy nhất)."},{"key":"c","text":"Thuật ngữ \"bản ghi\" dùng trong hệ CSDL quan hệ là để chỉ các cột trong bảng, là một tập hợp các giá trị, mỗi giá trị thuộc về một trường cụ thể trong bảng."},{"key":"d","text":"Bảng GIANG_DAY chỉ có 02 khóa ngoại là: MaGV và MaMH."}]'::jsonb),
  ('b6e29fcf-b202-43e8-a661-cc1cd30ba579'::uuid, '11-F-ICT', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'ict'::public.topic_track, '> 📝 **Đề thi thử các tỉnh / sở:** Chủ đề 11F - NEO

Cho cơ sở dữ liệu về quản lý tiêm chủng tại một trung tâm y tế có cấu trúc gồm ba bảng sau:
BENHNHAN (MaBN PK, TenBN, NhomTuoi)
VACXIN (MaVX PK, TenVX, SoMui)
TIEMCHUNG (MaBN FK, MaVX FK, NgayTiem) (Lưu ý: Khóa chính của bảng TIEMCHUNG có thể là tổ hợp: {MaBN, MaVX, NgayTiem})
Phát biểu sau đây là Đúng hay Sai về việc sử dụng CSDL trên?', '[{"key":"a","text":"Câu lệnh SQL sau đây dùng để liệt kê tên các loại vắc xin và tổng số lần đã được tiêm:\nSELECT VACXIN.TenVX, COUNT(*) AS SoLanTiem FROM TIEMCHUNG INNER JOIN VACXIN ON TIEMCHUNG.MaVX = VACXIN.MaVX GROUP BY VACXIN.TenVX;"},{"key":"b","text":"Phần mềm bảng tính Excel cho phép lọc được các bản ghi lưu thông tin bệnh nhân đã tiêm vào \"Ngày 15/04/2025\"."},{"key":"c","text":"Excel là hệ quản trị cơ sở dữ liệu, nên sẽ đảm bảo rằng buộc toàn vẹn dữ liệu giữa các bảng. Khi xóa một dòng trong bảng BENHNHAN, các dòng liên quan trong TIEMCHUNG sẽ bị ảnh hưởng theo."},{"key":"d","text":"Khi làm việc với phần mềm quản trị cơ sở dữ liệu, việc sử dụng INNER JOIN giữa bảng TIEMCHUNG và VACXIN trong câu truy vấn sẽ giúp tự động loại bỏ các loại vắc xin chưa từng được tiêm (không có bản ghi tương ứng trong TIEMCHUNG), vì vậy câu truy vấn sẽ liệt kê tất cả các loại vắc xin hiện có trong bảng VACXIN bất kể đã tiêm hay chưa."}]'::jsonb),
  ('468f0881-90fe-4754-a4e6-3c8ad4594e15'::uuid, '11-F', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📝 **Đề thi thử các tỉnh / sở:** Chủ đề 11F - NEO

Thư viện nhà trường sử dụng cơ sở dữ liệu quan hệ với 3 bảng sau:
BOOK (BookID PK, Title, Author, Publisher)
MEMBER (MemberID PK, Name, DateOfBirth)
BORROW (MemberID FK, BookID FK, BorrowDate)
Sau khi xem xét cơ sở dữ liệu trên, phát biểu sau đây là Đúng hay Sai?', '[{"key":"a","text":"Title là tên của cột lưu trữ tên sách trong bảng BOOK."},{"key":"b","text":"Bộ thuộc tính ({MemberID, BookID}) có thể sử dụng làm khóa chính của bảng BORROW."},{"key":"c","text":"Khóa ngoại trong bảng BORROW chỉ có tác dụng liên kết các bảng mà không giúp bảo vệ tính toàn vẹn của dữ liệu."},{"key":"d","text":"Câu lệnh SQL sau liệt kê tên thành viên và tựa sách mượn bởi thành viên có MemberID ''M001''. Người ta cho rằng cú pháp sai vì không sử dụng từ khóa JOIN:\nSELECT MEMBER.Name, BOOK.Title FROM MEMBER, BOOK, BORROW WHERE MEMBER.MemberID = BORROW.MemberID AND BOOK.BookID = BORROW.BookID AND MEMBER.MemberID = ''M001'';"}]'::jsonb),
  ('e6440d96-6d36-4c4b-a5ee-6a330e6a0c84'::uuid, '11-F', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📝 **Đề thi thử các tỉnh / sở:** Chủ đề 11F - NEO

Bệnh viện XYZ sử dụng một cơ sở dữ liệu quan hệ để quản lý thông tin bệnh nhân, bác sĩ và hồ sơ khám bệnh với 3 bảng:
PATIENT (PatientID PK, FullName, DateOfBirth, Address)
DOCTOR (DoctorID PK, FullName, Specialty)
MEDICAL_RECORD (RecordID PK, PatientID FK, DoctorID FK, Diagnosis, Treatment, Date)
Phát biểu sau đây là Đúng hay Sai về cơ sở dữ liệu trên?', '[{"key":"a","text":"Mỗi bệnh nhân trong bảng PATIENT có thể có nhiều hồ sơ khám bệnh trong bảng MEDICAL_RECORD, nhưng một hồ sơ khám bệnh chỉ liên quan đến một bệnh nhân duy nhất."},{"key":"b","text":"Mỗi hồ sơ khám bệnh chỉ ghi nhận thông tin của một bác sĩ."},{"key":"c","text":"Nếu một bệnh nhân bị xóa khỏi bảng PATIENT, thì các hồ sơ khám bệnh liên quan trong bảng MEDICAL_RECORD cũng sẽ bị xóa tự động."},{"key":"d","text":"Để tính tổng số hồ sơ khám bệnh mà mỗi bác sĩ đã điều trị, truy vấn có thể được thực hiện trên bảng MEDICAL_RECORD bằng cách nhóm theo DoctorID mà không cần kết nối với bảng DOCTOR."}]'::jsonb),
  ('274ad47c-4920-4b4f-aac6-dfd845b0e6a2'::uuid, '11-F-ICT', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'ict'::public.topic_track, '> 📝 **Đề thi thử các tỉnh / sở:** Chủ đề 11F - NEO

Một cửa hàng kinh doanh hải sản xây dựng cơ sở dữ liệu gồm với các bảng sau:
SANPHAM (MaSP, TenSP, LoaiSP, DonGia)
KHACHHANG (MaKH, TenKH, SDT)
HOADON (MaHD, MaKH FK, NgayLap)
CTHOADON (MaHD FK, MaSP FK, SoLuong)
Phát biểu sau đây là Đúng hay Sai về cơ sở dữ liệu trên?', '[{"key":"a","text":"Mỗi dòng trong bảng KHACHHANG là một bản ghi, chứa thông tin về một khách hàng cụ thể."},{"key":"b","text":"Trường MaKH trong bảng HOADON là khóa ngoại liên kết đến bảng KHACHHANG."},{"key":"c","text":"Liên kết bảng HOADON với CTHOADON qua MaKH để đảm bảo ràng buộc khóa chính."},{"key":"d","text":"Câu lệnh SQL sau sẽ liệt kê mã hóa đơn, mã sản phẩm và tên sản phẩm của các hóa đơn có sản phẩm được mua với số lượng lớn hơn 5kg:\nSELECT CTHOADON.MaHD, CTHOADON.MaSP, SANPHAM.TenSP FROM CTHOADON INNER JOIN SANPHAM ON CTHOADON.MaHD = SANPHAM.MaSP WHERE CTHOADON.SoLuong > 5"}]'::jsonb),
  ('435db83b-0aba-43bf-a5cf-bc7308a4a980'::uuid, '11-F', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📝 **Đề thi thử các tỉnh / sở:** Chủ đề 11F - NEO

Một cửa hàng mua bán nội thất có cơ sở dữ liệu gồm các bảng sau:
MATHANG (MaMH, TenMH, GiaMua, GiaBan)
KHACHHANG (MaKH, HoTen, SoDT, DiaChi)
GIAODICH (MaGD, MaKH FK, MaMH FK, SoLuong, NgayGD)
Phát biểu sau đây là Đúng hay Sai về việc khai thác cơ sở dữ liệu trên?', '[{"key":"a","text":"Khi nhập một mặt hàng mới (chưa có trong cơ sở dữ liệu) thì mặt hàng này được lưu vào bảng KhachHang."},{"key":"b","text":"Bảng GiaoDich và bảng MatHang liên kết với nhau qua trường MaGD."},{"key":"c","text":"Khi có một khách hàng mới lần đầu thực hiện giao dịch thành công thì cả ba bảng trong cơ sở dữ liệu cần được cập nhật."},{"key":"d","text":"Để trích xuất các trường: MaGD, MaKH, TenMH, SoLuong được mua bởi khách hàng có MaKH bằng 1 thì cần kết nối ít nhất hai bảng dữ liệu: MatHang, GiaoDich."}]'::jsonb),
  ('3ca2ac3c-b5fc-4d36-ab92-1727651e51a6'::uuid, '11-F', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📝 **Đề thi thử các tỉnh / sở:** Chủ đề 11F - NEO

Để hỗ trợ việc quản lý thông tin tại một sân bay, người ta xây dựng một phần mềm với cơ sở dữ liệu quan hệ gồm 4 bảng có cấu trúc như sau:
CHUYENBAY (MaCB PK, NoiXP, NoiDen, GioXP, GioDen)
PHICO (MaPhiCo PK, TenPhiCo, KCBay)
PHICONG (MaPhiCong PK, TenPhiCong, Luong)
CHUNGNHAN (MaPhiCong FK, MaPhiCo FK) (Lưu ý: Khóa chính là {MaPhiCong, MaPhiCo})
Phát biểu sau đây là Đúng hay Sai về CSDL trên?', '[{"key":"a","text":"Nên chọn khóa chính là khóa có ít thuộc tính nhất."},{"key":"b","text":"Vì đã đến tuổi nghỉ hưu nên một phi công đã không còn phục vụ tại sân bay, do vậy người ta cần thực hiện thao tác sửa trên bảng dữ liệu PHICONG và CHUNGNHAN."},{"key":"c","text":"Để tìm tên phi công có khả năng lái tất cả các loại phi cơ, chúng ta cần sử dụng 3 bảng PHICO, PHICONG, CHUNGNHAN."},{"key":"d","text":"Nên chọn trường MaPhiCo làm khóa chính hơn vì trường MaPhiCo ngắn hơn trường TenPhiCo."}]'::jsonb),
  ('0059e5c5-f576-4e58-a340-4118d33426a1'::uuid, '11-F', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📝 **Đề thi thử các tỉnh / sở:** Chủ đề 11F - NEO

Anh Vũ xây dựng cơ sở dữ liệu quản lý bán hàng gồm hai bảng như sau:
SanPham (MaSP PK, TenSP, DonGia, SLTonKho)
DonHang (MaDH PK, NgayBH, MaSP FK, SLBan) (Một đơn hàng chỉ ghi một sản phẩm.)
Anh Vũ chia sẻ một số kinh nghiệm về việc truy xuất dữ liệu trong hai bảng như sau, phát biểu nào Đúng hay Sai?', '[{"key":"a","text":"Lệnh SELECT MaSP, TenSP, SLTonKho FROM SanPham cho kết quả gồm mã sản phẩm, tên sản phẩm, số lượng tồn kho của tất cả sản phẩm trong bảng SanPham."},{"key":"b","text":"Lệnh SELECT s.TenSP, d.NgayBH, d.SLBan FROM SanPham s, DonHang d WHERE d.MaSP = s.MaSP cho kết quả gồm tên sản phẩm, Ngày bán hàng, số lượng bán trong đơn hàng của tất cả sản phẩm trong bảng SanPham."},{"key":"c","text":"MaSP là khóa ngoài của bảng DonHang."},{"key":"d","text":"Câu lệnh SELECT s.TenSP, s.DonGia, d.SLBan FROM SanPham s, DonHang d WHERE d.MaSP = s.MaSP AND MONTH(d.NgayBH) = 12 cho kết quả gồm tên sản phẩm, đơn giá, số lượng của sản phẩm trong đơn hàng của các đơn hàng bán hàng trong tháng 12."}]'::jsonb),
  ('c7adfec1-cd6e-4fa6-aa1d-a9b2d2c72db5'::uuid, '11-F-ICT', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'ict'::public.topic_track, '> 📝 **Đề thi thử các tỉnh / sở:** Chủ đề 11F - NEO

Trường THPT X xây dựng cơ sở dữ liệu quản lý kết quả Thi với 3 bảng có cấu trúc như sau:
THISINH (SBD PK, HoTen, NgaySinh, Lop)
PHACH (MP PK, SBD FK)
DIEMTHI (STT PK, MP FK, Diem)
Từ cơ sở dữ liệu trên, phát biểu sau đây là Đúng hay Sai?', '[{"key":"a","text":"Có thể chọn trường SBD làm khóa chính cho bảng THISINH."},{"key":"b","text":"Có thể chọn trường MP làm khóa ngoài để liên kết bảng PHACH và bảng THISINH."},{"key":"c","text":"Để biết Họ tên và điểm thi của thí sinh chỉ cần liên kết 2 bảng THISINH và DIEMTHI."},{"key":"d","text":"Câu lệnh SQL sau đây liệt kê họ tên, điểm thi các thí sinh của lớp 12A:\nSELECT THISINH.HoTen, DIEMTHI.Diem FROM PHACH INNER JOIN DIEMTHI ON PHACH.MP=DIEMTHI.MP INNER JOIN THISINH ON PHACH.SBD=THISINH.SBD WHERE THISINH.Lop = \"12A\";"}]'::jsonb),
  ('aa431891-cbc9-4fe5-afc3-aa1d6e2f4bad'::uuid, '11-F', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📝 **Đề thi thử các tỉnh / sở:** Chủ đề 11F - NEO

Một nhóm học sinh sử dụng phần mềm hệ quản trị CSDL để tạo lập một CSDL bán hàng bao gồm bảng CHI_TIẾT_HÓA_ĐƠN (Ma_hoa_don FK, Ma_mat_hang FK, So_luong).
Dữ liệu ví dụ của bảng:
 CHI_TIẾT_HÓA_ĐƠN.
Ma_hoa_don
Ma_mat_hang
So_luong
HD07
MH3
5
HD07
MH5
10
HD09
MH3
25
HD09
MH14
7
HD10
MH5
6
...
...
...
Lưu ý: Thông tin một mặt hàng được mua trong một hóa đơn được lưu trữ duy nhất ở một hàng.
Sau đây là các ý kiến của nhóm học sinh đó về việc tạo bảng CHI_TIẾT_HÓA_ĐƠN, phát biểu nào Đúng hay Sai?', '[{"key":"a","text":"Bảng này lưu trữ thông tin về đơn hàng nên chọn trường Ma_hoa_don và thiết đặt làm khóa chính cho bảng."},{"key":"b","text":"Do hai trường Ma_hoa_don và Ma_mat_hang là khóa chính của các bảng khác nên chọn hai trường này và thiết đặt làm khóa chính cho bảng."},{"key":"c","text":"Chọn hai trường Ma_hoa_don, Ma_mat_hang và thiết đặt chúng thành khóa của bảng."},{"key":"d","text":"Định nghĩa trường Ma_hoa_don và trường Ma_mat_hang với tên là Ma_hoa_don, Ma_mat_hang và kiểu dữ liệu là chuỗi kí tự."}]'::jsonb),
  ('10ab309e-b6f7-4de2-ae1b-90701ac4e739'::uuid, '11-F', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📝 **Đề thi thử các tỉnh / sở:** Chủ đề 11F - NEO

Một nhóm học sinh đang thực hành thiết kế cơ sở dữ liệu quản lý thông tin thuê bao điện thoại của một công ty viễn thông. Cơ sở dữ liệu này bao gồm hai bảng có cấu trúc như sau:
LOAI_THUE_BAO (LoaiTB PK, GiaCuoc, Mota)
THUE_BAO (Sdt PK, Hoten, LoaiTB FK)
Phát biểu sau đây là Đúng hay Sai về việc tạo hai bảng này?', '[{"key":"a","text":"Trường Sdt trong bảng THUE_BAO tuy chỉ chứa các ký tự số nhưng được định nghĩa kiểu dữ liệu là chuỗi ký tự."},{"key":"b","text":"Thiết lập trường LoaiTB trong cả hai bảng LOAI_THUE_BAO và THUE_BAO làm khóa chính của cả hai bảng."},{"key":"c","text":"Trường LoaiTB là khóa chính trong bảng THUE_BAO."},{"key":"d","text":"Thiết lập trường LoaiTB trong bảng THUE_BAO liên kết (tham chiếu) với trường LoaiTB trong bảng LOAI_THUE_BAO."}]'::jsonb),
  ('78a7f408-14ec-41f1-af3b-069e3e1c862f'::uuid, '11-F', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📝 **Đề thi thử các tỉnh / sở:** Chủ đề 11F - NEO

Một cửa hàng sách trực tuyến quản lý dữ liệu bằng cơ sở dữ liệu gồm 3 bảng:
KHACHHANG (MaKH PK, TenKH, Email)
SACH (MaSach PK, TenSach, Gia)
DONHANG (MaDon PK, MaKH FK, MaSach FK, NgayMua)
Một nhân viên trong cửa hàng có các nhận xét sau, phát biểu nào Đúng hay Sai?', '[{"key":"a","text":"Trong bảng SACH, thuộc tính Gia có thể được định dạng là kiểu số."},{"key":"b","text":"Thuộc tính MaKH trong bảng DONHANG là khóa chính."},{"key":"c","text":"Liên kết ba bảng là không cần thiết vì DONHANG đã có đầy đủ thông tin."},{"key":"d","text":"Để liệt kê tên khách hàng và tên sách mà họ đã mua, sử dụng câu truy vấn sau:\nSELECT KHACHHANG.TenKH, SACH.TenSach FROM KHACHHANG JOIN DONHANG ON KHACHHANG.MaKH = DONHANG.MaKH JOIN SACH ON DONHANG.MaSach = SACH.MaSach;"}]'::jsonb),
  ('2b4427e6-a6f5-4f45-ad6d-36e411d00b01'::uuid, '11-F-ICT', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'ict'::public.topic_track, '> 📝 **Đề thi thử các tỉnh / sở:** Chủ đề 11F - NEO

Cho CSDL HOCTAP gồm các bảng:
Hocsinh (HT, CCCD PK, ST PK, NS, DC) (Lưu ý: CCCD và ST đều có thể là khóa chính, ta chọn cả hai là khóa ứng viên)
Monhoc (TM, MM PK)
Diem (ST FK, MM FK, NAM, HK, LD, D) (Lưu ý: Khóa chính của bảng Diem là tổ hợp {ST, MM, NAM, HK, LD})
Khi tìm hiểu về CSDL trên, phát biểu sau đây là Đúng hay Sai?', '[{"key":"a","text":"MM là khóa chính của bảng monhoc, khóa ngoài của bảng diem."},{"key":"b","text":"Có thể lấy CCCD làm khóa chính cho bảng hocsinh."},{"key":"c","text":"Bảng diem liên kết với bảng hocsinh theo trường ST, và liên kết với bảng monhoc theo trường MM."},{"key":"d","text":"Câu lệnh SQL sau để chọn các học sinh có điểm >=8 từ bảng diem và bảng hocsinh gồm các thông tin: tên học sinh, loại điểm, điểm:\nSELECT hocsinh.HT, diem.LD, diem.D FROM hocsinh INNER JOIN diem WHERE diem.D>=8 ;"}]'::jsonb),
  ('8f0c801a-52b4-4baf-acd6-bde65bed00c6'::uuid, '11-F', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📝 **Đề thi thử các tỉnh / sở:** Chủ đề 11F - NEO

Một lập trình viên đang xây dựng CSDL cho một hệ thống quản lý kho hàng, bao gồm các bảng:
SanPham (MaSP PK, TenSP, SoLuong, Gia)
NhaCungCap (MaNCC PK, TenNCC, DiaChi, SDT)
NhapHang (MaNhap PK, MaSP FK, MaNCC FK, SoLuongNhap, NgayNhap)
Phát biểu sau đây là Đúng hay Sai về các thao tác với CSDL trên?', '[{"key":"a","text":"Để thống kê danh sách sản phẩm, số lượng và nhà cung cấp, cần kết hợp bảng SanPham, NhapHang, và NhaCungCap."},{"key":"b","text":"Để biết nhà cung cấp của sản phẩm có mã \"SP001\", cần dùng bảng SanPham và bảng NhaCungCap."},{"key":"c","text":"Chỉ cần dùng bảng SanPham và NhapHang là đủ để tính tổng số lượng sản phẩm trong kho."},{"key":"d","text":"Để biết thông tin về các sản phẩm nhập vào từ nhà cung cấp \"ABC\", cần sử dụng bảng NhapHang và bảng NhaCungCap."}]'::jsonb),
  ('f53ed9ea-de04-43cd-aecd-40e09a88544a'::uuid, '11-F', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📝 **Đề thi thử các tỉnh / sở:** Chủ đề 11F - NEO

Nam đã xây dựng cơ sở dữ liệu tên Tinhoc có ba bảng để quản lí điểm môn Tin học các lớp 11:
DSHS (idHS PK, hoten, ngaysinh, lop)
TinK1 (idHS FK, TXK1L1, TXK1L2, TXK1L3, GK1, CK1) (Lưu ý: Khóa chính của bảng TinK1 là idHS)
TinK2 (idHS FK, TXK2L1, TXK2L2, TXK2L3, GK2, CK2) (Lưu ý: Khóa chính của bảng TinK2 là idHS)
Khi tham khảo ý kiên một số bạn, Nam nhận được một số góp ý sau, phát biểu nào Đúng hay Sai?', '[{"key":"a","text":"Trường idHS là khóa chính trong các bảng trên."},{"key":"b","text":"Trong bảng DSHS phải chọn thêm trường lop làm khóa chính."},{"key":"c","text":"Thêm trường TB1, TB2 vào bảng TinK1, TinK2 để tính và lưu lại điểm trung bình ở mỗi học kì."},{"key":"d","text":"Hai câu lệnh SELECT idHS, hoten, ngaysinh, lop FROM DSHS và SELECT * FROM DSHS trả về cùng một kết quả."}]'::jsonb),
  ('61db79ba-576f-46bb-a809-170192c35349'::uuid, '11-F', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📝 **Đề thi thử các tỉnh / sở:** Chủ đề 11F - NEO

Bố mẹ Thảo bán hàng xe đạp điện. Để hỗ trợ bố mẹ trong việc quản lí bán hàng, Thảo muốn thiết lập một cơ sở dữ liệu Quản lý bán hàng xe đạp điện đơn giản gồm ba bảng sau:
XE (Mã Xe PK, Tên Xe, Hãng Xe)
HÓA ĐƠN (STT PK, Mã Xe FK, Mã Khách FK, Ngày Mua)
KHÁCH HÀNG (Mã khách PK, Tên Khách, Địa Chỉ)
Giang đã đưa ra các gợi ý sau cho Thảo, phát biểu nào Đúng hay Sai?', '[{"key":"a","text":"Cở sở dữ liệu trên phải được lưu trữ trên hệ thống máy tính."},{"key":"b","text":"Bảng XE có thể liên kết trực tiếp với bảng KHÁCH HÀNG."},{"key":"c","text":"Trường Mã Khách của bảng HÓA ĐƠN cần phải được tham chiếu đến trường Mã Khách của bảng KHÁCH HÀNG để liên kết 2 bảng."},{"key":"d","text":"Không thể lọc được danh sách những khách hàng gồm các thông tin: Mã Khách, Tên Khách."}]'::jsonb),
  ('4770be05-4460-42ea-aeaa-89db786761e3'::uuid, '11-F', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📝 **Đề thi thử các tỉnh / sở:** Chủ đề 11F - NEO

Để hỗ trợ việc quản lí thông tin giảng dạy tại một trường trung học phổ thông, người ta xây dựng một phần mềm với cơ sở dữ liệu quan hệ gồm 3 bảng có cấu trúc như sau:
GIAOVIEN (MaGV PK, HoTen, GioiTinh, NgaySinh, NgVL, HeSo)
MONHOC (MaMH PK, TenMH, SoTiet)
GIANGDAY (Lop, MaMH FK, MaGV FK, TuNgay, DenNgay)
Sau khi tìm hiểu dữ liệu của phần mềm, phát biểu nào Đúng hay Sai?', '[{"key":"a","text":"Thuật ngữ “thuộc tính” dùng trong hệ CSDL quan hệ là để chỉ đối tượng hàng."},{"key":"b","text":"MaGV là khóa ngoại của bảng GIANGDAY."},{"key":"c","text":"Nhà trường chỉ sử dụng một máy tính để quản lí thông tin giảng dạy, do vậy nên lựa chọn hệ cơ sở dữ liệu phân tán."},{"key":"d","text":"Muốn biết giáo viên từng giảng dạy những môn nào, người ta cần sử dụng 3 bảng GIAOVIEN, MONHOC và GIANGDAY."}]'::jsonb),
  ('c679843b-c054-40cb-a2ef-3cbb398c8b15'::uuid, '11-F-ICT', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'ict'::public.topic_track, '> 📝 **Đề thi thử các tỉnh / sở:** Chủ đề 11F - NEO

Để quản lí Tour du lịch, công ty đã triển khai xây dựng một phần mềm hỗ trợ khai thác dữ liệu gồm các bảng với cấu trúc như sau:
DIADANH (idDiadanh PK, tenDiadanh, tenTinh, dactrung)
TOUR (idTour PK, idDiadanh FK, tenTour, soNgay, soDem, PT_di, PT_ve, giatour)
Sau khi tìm hiểu dữ liệu của phần mềm, phát biểu nào Đúng hay Sai?', '[{"key":"a","text":"Khi nhập một địa danh vào cơ sở dữ liệu, dữ liệu về địa danh này sẽ được lưu vào bảng DIADANH."},{"key":"b","text":"Nếu bảng TOUR được lưu trên một bảng tính Excel thì sử dụng hàm AVERAGE để biết được bình quân giá của tất cả các Tour."},{"key":"c","text":"Trường idDiadanh của bảng TOUR có thể là khóa chính của bảng TOUR."},{"key":"d","text":"Để lấy danh sách tên các địa danh có giá tour dưới 5000000 đồng, câu lệnh SQL là:\nSELECT DIADANH.tenDiadanh FROM TOUR INNER JOIN DIADANH ON TOUR.idDiadanh = DIADANH.idDiadanh WHERE TOUR.giatour < 5000000"}]'::jsonb),
  ('f5a5178b-dabb-4258-a353-ab66104ddbcf'::uuid, '11-F', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📝 **Đề thi thử các tỉnh / sở:** Chủ đề 11F - NEO

Để quản lí nhân sự cho một công ty, người ta xây dựng một phần mềm với cơ sở dữ liệu quan hệ gồm 3 bảng có cấu trúc như sau:
CANBO (MaCB PK, Ten, NgaySinh, Luong, MaPh FK)
PHONG (MaPh PK, TenPh, DiaChi)
TRINHDOVANHOA (MaCB FK, TrinhDoHV, TrinhDoNN) (Lưu ý: Khóa chính của bảng TRINHDOVANHOA là MaCB)
Sau khi tìm hiểu dữ liệu của phần mềm, phát biểu nào Đúng hay Sai?', '[{"key":"a","text":"Trong mô hình quan hệ, về mặt cấu trúc thì dữ liệu được thể hiện trong các bảng."},{"key":"b","text":"MaPh là khoá chính của bảng CANBO."},{"key":"c","text":"Khi một cán bộ chuyển từ nơi khác đến, cần thực hiện thao tác thêm dữ liệu vào bảng CANBO và TRINHDOVANHOA."},{"key":"d","text":"Để biết tên phòng và địa chỉ phòng của một cán bộ cần sử dụng bảng CANBO và bảng TRINHDOVANHOA."}]'::jsonb),
  ('7c5513ca-31e5-437d-a9a7-4afa58a5c56f'::uuid, '11-F', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📝 **Đề thi thử các tỉnh / sở:** Chủ đề 11F - NEO

Một thư viện trường học sử dụng hệ thống quản lý mượn trả sách. Dữ liệu được lưu trong các bảng SACH, DOC_GIA và MUON_TRA.
Mỗi đầu sách có mã riêng (Ma_sach PK).
Mỗi người đọc có mã thành viên (Ma_doc_gia PK).
Bảng MUON_TRA (Ma_doc_gia FK, Ma_sach FK, Ngay_muon, Ngay_tra)
Phát biểu sau đây là Đúng hay Sai về cấu trúc và thao tác với CSDL này?', '[{"key":"a","text":"Ma_doc_gia có thể trùng vì một người có thể mượn nhiều sách."},{"key":"b","text":"Ten_sach có thể dùng làm khóa chính vì mỗi cuốn sách có tên riêng."},{"key":"c","text":"Cặp {Ma_doc_gia, Ma_sach} có thể dùng làm khóa chính cho bảng MUON_TRA."},{"key":"d","text":"Nếu ngày trả sách bị NULL, hệ thống vẫn có thể tính tổng số sách đang được mượn."}]'::jsonb),
  ('7ed796e4-e06a-47d0-a036-2fac5fca6579'::uuid, '11-F', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📝 **Đề thi thử các tỉnh / sở:** Chủ đề 11F - NEO

Bình đang thiết kế CSDL Bán hàng và xây dựng hệ thống gồm các bảng sau:
KHACH_HANG (Ma_KH PK, Ho_ten, CCCD)
SAN_PHAM (Ma_SP PK, Ten_SP, DonGia)
HOA_DON (Ma_HD PK, Ma_KH FK, Ma_SP FK, ThanhTien)
Trong quá trình xây dựng CSDL trên, phát biểu nào Đúng hay Sai?', '[{"key":"a","text":"Câu lệnh UPDATE có thể được sử dụng để thay đổi giá trị của một thuộc tính không phải khóa chính."},{"key":"b","text":"Cửa hàng muốn tìm danh sách các khách hàng chưa từng lập hóa đơn. Cần thực hiện lệnh truy vấn như sau: SELECT * FROM KHACH_HANG WHERE Ma_KH NOT IN (SELECT Ma_KH FROM HOA_DON)."},{"key":"c","text":"Bảng HOA_DON liên kết với bảng SAN_PHAM qua trường Ma_SP."},{"key":"d","text":"Khóa chính của bảng SAN_PHAM là {Ma_SP, Ten_SP}."}]'::jsonb),
  ('e8d7ec37-11d5-4066-aae8-91493acde580'::uuid, '11-F', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📝 **Đề thi thử các tỉnh / sở:** Chủ đề 11F - NEO

Một kho hàng vừa triển khai hệ thống quản lý vật liệu xây dựng. Hệ thống này bao gồm ba bảng dữ liệu:
VAT_TU (MaVT PK, TenVT, NgaySX, DonGia, KhoiLuong)
LENH_CHUYEN (MaLenhChuyen PK, MaXe FK, MaVT FK, SoLuong)
XE (MaXe PK, TrongTai, NVLaiXe)
Phát biểu sau đây là Đúng hay Sai về hệ thống này?', '[{"key":"a","text":"Bảng VAT_TU và bảng LENH_CHUYEN được liên kết với nhau qua trường MaVT."},{"key":"b","text":"Mỗi loại vật tư có nhiều hơn một mã vật tư trong bảng VAT_TU."},{"key":"c","text":"Trường MaLenhChuyen là khóa chính trong bảng LENH_CHUYEN."},{"key":"d","text":"Tổng khối lượng vật tư có thể lớn hơn trọng tải của xe."}]'::jsonb),
  ('c8188fe2-5674-45a2-a5a4-7ef8cbfafdd7'::uuid, '11-F', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📝 **Đề thi thử các tỉnh / sở:** Chủ đề 11F - NEO

Một hệ cơ sở dữ liệu (CSDL) thư viện được cài đặt trên một máy tính cá nhân, bao gồm 3 bảng:
NGUOIDOC (SoThe PK, HoTen, DiaChi, SoDT)
SACH (MaSach PK, TenSach, TacGia, NhaXuatban, NoiDung)
MUONTRA (ID PK, SoThe FK, MaSach FK, NgayMuon, NgayTra)
Phát biểu sau đây là Đúng hay Sai liên quan đến việc tạo báo cáo và cấu trúc của CSDL này?', '[{"key":"a","text":"Báo cáo được tạo ra từ hệ quản trị cơ sở dữ liệu thường cho phép người dùng sửa đổi trực tiếp dữ liệu hiển thị trong báo cáo."},{"key":"b","text":"Để tạo báo cáo theo dõi hoạt động mượn trả sách và phân tích số liệu liên quan đến thuộc tính TenSach (thuộc bảng SACH), cần thiết kế một truy vấn kết hợp dữ liệu từ bảng MUONTRA và bảng SACH."},{"key":"c","text":"Với cấu trúc được mô tả, đây là một hệ CSDL phân tán do có nhiều bảng dữ liệu khác nhau."},{"key":"d","text":"Nguồn dữ liệu để xây dựng báo cáo trong hệ CSDL quan hệ có thể là một hoặc nhiều bảng, hoặc kết quả của một truy vấn đã được định nghĩa."}]'::jsonb),
  ('764de870-d3c0-4ad1-a7af-f85e01576b1e'::uuid, '11-F', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📝 **Đề thi thử các tỉnh / sở:** Chủ đề 11F - NEO

Một cơ sở dữ liệu quản lí nhân sự của một công ty gồm các bảng có cấu trúc như sau:
NHANVIEN (idNhanvien PK, hoten, ngaysinh, diachi, soDT, idPhong FK)
PHONG (idPhong PK, tenphong, diachiPhong)
Phát biểu sau đây là Đúng hay Sai?', '[{"key":"a","text":"Khi xoá một nhân viên trong bảng NHANVIEN thì cần xóa phòng tương ứng của nhân viên đó trong bảng PHONG."},{"key":"b","text":"Nếu cho phép một nhân viên có thể thuộc nhiều hơn một phòng thì cơ sở dữ liệu với 2 bảng trên không đáp ứng được."},{"key":"c","text":"Khi muốn đổi tên “Phòng Kế hoạch Tài chính” thành “Phòng Kế hoạch”, chỉ cần cập nhật một dòng của bảng PHONG mà không cần thay đổi dữ liệu bảng NHANVIEN."},{"key":"d","text":"Khi bổ sung một nhân viên mới vào phòng “Phòng Kinh doanh\" đã có trong cơ sở dữ liệu với idPhong là 3 thì bộ dữ liệu phù hợp để nhập vào bảng NHANVIEN là (\"Nguyễn Văn Bình\", \"19/9/1998\", \"108 Cầu Giấy - Hà Nội\", \"0123456789\", \"Phòng Kinh doanh\")."}]'::jsonb),
  ('d06c9a04-f066-4513-adca-88d8f2b7f932'::uuid, '11-F', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📝 **Đề thi thử các tỉnh / sở:** Chủ đề 11F - NEO

Một công ty phần mềm ABC có một CSDL gồm các bảng:
NHAN_VIEN (MaNV PK, TenNV, PhongBan)
DU_AN (MaDA PK, TenDA, BatDau, KetThuc)
THUC_HIEN (MaNV FK, MaDA FK, VaiTro, TyLe) (Lưu ý: Khóa chính là {MaNV, MaDA})
Giám đốc muốn biết tên những nhân viên hoàn thành các dự án có tỷ lệ đạt trên 90%. Phát biểu nào Đúng hay Sai?', '[{"key":"a","text":"Chỉ cần truy xuất đến bảng NHAN_VIEN, ta có thể trả lời được yêu cầu của giám đốc."},{"key":"b","text":"Câu lệnh SQL sau đây đáp ứng đúng yêu cầu của giám đốc:\nSELECT NHAN_VIEN.TenNV FROM NHAN_VIEN INNER JOIN THUC_HIEN ON NHAN_VIEN.MaNV = THUC_HIEN.MaNV WHERE THUC_HIEN.TyLe > 0.90;"},{"key":"c","text":"Câu lệnh SQL sau đây đáp ứng đúng yêu cầu của giám đốc:\nSELECT NHAN_VIEN.TenNV FROM NHAN_VIEN INNER JOIN THUC_HIEN ON NHAN_VIEN.MaNV = THUC_HIEN.MaNV;"},{"key":"d","text":"Các bảng trong CSDL không thể phục vụ được yêu cầu của giám đốc."}]'::jsonb),
  ('c22ec382-7394-4df9-ab86-a6dcfe9c6b31'::uuid, '11-F', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📝 **Đề thi thử các tỉnh / sở:** Chủ đề 11F - NEO

Một học sinh đang xây CSDL quản lý điểm và sử dụng hệ quản trị cơ sở dữ liệu để theo dõi. Cơ sở dữ liệu gồm có 3 bảng:
HOCSINH (MaHS PK, HoTen, Lop)
MONHOC (MaMH PK, TenMH)
DIEM (MaHS FK, MaMH FK, DiemTB) (Lưu ý: Khóa chính là {MaHS, MaMH})
Phát biểu nào Đúng hay Sai về việc sử dụng hệ thống này?', '[{"key":"a","text":"Với CSDL đã cho hệ quản trị CSDL không thể truy xuất danh sách bảng điểm một môn học bất kỳ theo từng lớp học."},{"key":"b","text":"Mỗi bảng trong cơ sở dữ liệu phải được lưu trữ trong một tệp riêng biệt, không thể gộp chung vào một tệp duy nhất."},{"key":"c","text":"Hệ quản trị cơ sở dữ liệu cho phép lưu trữ, quản lý và truy vấn dữ liệu một cách có hệ thống thông qua các bảng liên kết với nhau."},{"key":"d","text":"Hệ quản trị cơ sở dữ liệu chỉ có thể truy xuất dữ liệu từ một bảng duy nhất trong mỗi truy vấn, không thể lấy dữ liệu từ nhiều bảng cùng lúc.\nNguồn tham khảo :\n+ Lý thuyết được tổng hợp và rút gọn từ 3 bộ sách giáo khoa Tin Học theo chương trình giáo dục phổ thông năm 2018.\n+ Bài tập được thu thập và sửa đổi từ nhiều nguồn tài liệu khác nhau như các đề sở , đề trường trên cả nước.\nMọi thiếu sót trong tài liệu có thể góp ý cho chúng mình qua:\nEmail : neo.tinhocthptqg@gmail.com\nFanpage : NEO - Cùng nhau Thủ khoa Tin học\nHãy tham gia group Zalo và Discord để có thể giao lưu,chia sẻ tài liệu.Đừng quên theo dõi Fanpage để nhận những tài liệu mới nhất từ chúng mình !!!"}]'::jsonb),
  ('2cc53920-f7af-4f08-aa1a-11c1e39af502'::uuid, '11-F-ICT', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'ict'::public.topic_track, '> 📚 **Tài liệu ôn thi:** ICT Thực hành tạo và khai thác CSDL

Cơ sở dữ liệu (Database) là gì?', '[{"key":"A","text":"Một tập hợp các bảng dữ liệu được lưu trữ trên máy tính"},{"key":"B","text":"Một phần mềm xử lý văn bản"},{"key":"C","text":"Một hệ thống tìm kiếm trên Internet"},{"key":"D","text":"Một phần mềm thiết kế đồ họa"}]'::jsonb),
  ('4357579c-e3d4-425a-a774-c6db909db6d5'::uuid, '11-F-ICT', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'ict'::public.topic_track, '> 📚 **Tài liệu ôn thi:** ICT Thực hành tạo và khai thác CSDL

Thành phần chính nào sau đây tạo nên một cơ sở dữ liệu?', '[{"key":"A","text":"Chỉ có bảng (Table)"},{"key":"B","text":"Bảng (Table) và truy vấn (Query)"},{"key":"C","text":"Bảng (Table), biểu mẫu (Form), và báo cáo (Report)"},{"key":"D","text":"Chỉ có biểu mẫu (Form)"}]'::jsonb),
  ('14904ba8-0d2b-434e-ab30-31df215f5377'::uuid, '11-F-ICT', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'ict'::public.topic_track, '> 📚 **Tài liệu ôn thi:** ICT Thực hành tạo và khai thác CSDL

Khóa chính (Primary Key) trong một bảng dùng để làm gì?', '[{"key":"A","text":"Để lưu trữ hình ảnh"},{"key":"B","text":"Để nhận diện duy nhất mỗi bản ghi trong bảng"},{"key":"C","text":"Để thiết lập mối quan hệ giữa các cột trong bảng"},{"key":"D","text":"Để thiết lập số lượng cột trong bảng"}]'::jsonb),
  ('529dda74-3d4e-4b26-aa26-3fcaa3956681'::uuid, '11-F-ICT', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'ict'::public.topic_track, '> 📚 **Tài liệu ôn thi:** ICT Thực hành tạo và khai thác CSDL

Câu lệnh SQL nào dùng để tạo một bảng mới trong cơ sở dữ liệu?', '[{"key":"A","text":"INSERT INTO"},{"key":"B","text":"CREATE TABLE"},{"key":"C","text":"SELECT"},{"key":"D","text":"DELETE TABLE"}]'::jsonb),
  ('3249661a-9b17-405e-a61e-2aeb3dddfada'::uuid, '11-F-ICT', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'ict'::public.topic_track, '> 📚 **Tài liệu ôn thi:** ICT Thực hành tạo và khai thác CSDL

Câu lệnh SQL nào sau đây dùng để thêm bản ghi vào bảng?', '[{"key":"A","text":"ADD RECORD"},{"key":"B","text":"CREATE RECORD"},{"key":"C","text":"INSERT INTO"},{"key":"D","text":"UPDATE"}]'::jsonb),
  ('2fb4695b-ef64-40aa-a6da-ae088fbceb6c'::uuid, '11-F-ICT', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'ict'::public.topic_track, '> 📚 **Tài liệu ôn thi:** ICT Thực hành tạo và khai thác CSDL

Khi nào nên sử dụng câu lệnh UPDATE trong SQL?', '[{"key":"A","text":"Khi cần thêm mới một bảng vào cơ sở dữ liệu"},{"key":"B","text":"Khi cần xóa toàn bộ dữ liệu của một bảng"},{"key":"C","text":"Khi cần thay đổi dữ liệu của một hoặc nhiều bản ghi hiện có"},{"key":"D","text":"Khi cần lấy dữ liệu từ cơ sở dữ liệu"}]'::jsonb),
  ('30506b5a-b8a1-4c19-abc4-a1430458159a'::uuid, '11-F-ICT', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'ict'::public.topic_track, '> 📚 **Tài liệu ôn thi:** ICT Thực hành tạo và khai thác CSDL

Để cập nhật giá trị của một trường (column) trong một bảng cụ thể, ta cần làm gì trước khi chạy câu lệnh UPDATE?', '[{"key":"A","text":"Phải xác định rõ bảng cần cập nhật và điều kiện cập nhật"},{"key":"B","text":"Phải tạo một bảng mới để thay thế"},{"key":"C","text":"Phải xóa dữ liệu cũ trước"},{"key":"D","text":"Phải sao lưu cơ sở dữ liệu"}]'::jsonb),
  ('ac5981f8-5693-419a-af28-a057a44b41de'::uuid, '11-F-ICT', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'ict'::public.topic_track, '> 📚 **Tài liệu ôn thi:** ICT Thực hành tạo và khai thác CSDL

Câu lệnh SELECT trong SQL có chức năng chính là gì?', '[{"key":"A","text":"Thêm dữ liệu mới vào bảng"},{"key":"B","text":"Xóa bảng khỏi cơ sở dữ liệu"},{"key":"C","text":"Lấy dữ liệu từ một hoặc nhiều bảng trong cơ sở dữ liệu"},{"key":"D","text":"Thay đổi cấu trúc của bảng"}]'::jsonb),
  ('117e1d7c-c413-4fe5-acfc-004491013d36'::uuid, '11-F-ICT', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'ict'::public.topic_track, '> 📚 **Tài liệu ôn thi:** ICT Thực hành tạo và khai thác CSDL

Tại sao cần sử dụng câu lệnh WHERE trong một truy vấn SQL?', '[{"key":"A","text":"Để sắp xếp dữ liệu theo một thứ tự nhất định"},{"key":"B","text":"Để xác định điều kiện và giới hạn dữ liệu được trả về"},{"key":"C","text":"Để kết nối các bảng với nhau"},{"key":"D","text":"Để tính toán dữ liệu trong bảng"}]'::jsonb),
  ('7589e3f7-acbb-4eda-a129-5c4f74d012cf'::uuid, '11-F-ICT', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'ict'::public.topic_track, '> 📚 **Tài liệu ôn thi:** ICT Thực hành tạo và khai thác CSDL

Tại sao nên sử dụng câu lệnh GROUP BY trong truy vấn SQL?', '[{"key":"A","text":"Để nhóm các bản ghi có cùng giá trị lại với nhau"},{"key":"B","text":"Để xóa các giá trị NULL trong bảng"},{"key":"C","text":"Để thay đổi dữ liệu trong bảng"},{"key":"D","text":"Để thay đổi tên bảng"}]'::jsonb),
  ('fa5f7cec-9f64-4996-a050-355cd5778977'::uuid, '11-F-ICT', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'ict'::public.topic_track, '> 📚 **Tài liệu ôn thi:** ICT Thực hành tạo và khai thác CSDL

Các trường học và cơ sở giáo dục thường sử dụng cơ sở dữ liệu để làm gì?', '[{"key":"A","text":"Để lưu trữ các tài liệu tham khảo cho học sinh"},{"key":"B","text":"Để quản lý hồ sơ học sinh, điểm số, và thông tin khóa học"},{"key":"C","text":"Để in chứng chỉ tốt nghiệp cho học sinh"},{"key":"D","text":"Để thiết kế giáo án cho giáo viên"}]'::jsonb),
  ('028b0ad9-2fed-40da-a076-1c10917c8fe9'::uuid, '11-F-ICT', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'ict'::public.topic_track, '> 📚 **Tài liệu ôn thi:** ICT Thực hành tạo và khai thác CSDL

Bệnh viện sử dụng cơ sở dữ liệu như thế nào trong quản lý hồ sơ bệnh nhân?', '[{"key":"A","text":"Để gửi thư mời khám bệnh"},{"key":"B","text":"Để lưu trữ, truy cập, và cập nhật hồ sơ sức khỏe của bệnh nhân"},{"key":"C","text":"Để quản lý thông tin về các nhà tài trợ cho bệnh viện"},{"key":"D","text":"Để tạo các bài quảng cáo về dịch vụ khám chữa bệnh"}]'::jsonb),
  ('3089471c-3016-4f82-a102-3ddd456d7b53'::uuid, '11-F-ICT', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'ict'::public.topic_track, '> 📚 **Tài liệu ôn thi:** ICT Thực hành tạo và khai thác CSDL

Trong lĩnh vực thương mại điện tử, cơ sở dữ liệu thường được sử dụng với mục đích gì?', '[{"key":"A","text":"Lưu trữ thông tin khách hàng, đơn hàng và hàng tồn kho"},{"key":"B","text":"Thiết kế giao diện website"},{"key":"C","text":"Tạo quảng cáo trực tuyến"},{"key":"D","text":"Quản lý các bản in hóa đơn"}]'::jsonb),
  ('ba9e3c60-ac70-4afa-a1d7-0c8bdbb577bb'::uuid, '11-F-ICT', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'ict'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Tin11 Chủ đề 6 Thực hành tạo và khai tác CSDL

Chức năng chính của hệ quản trị cơ sở dữ liệu (DBMS) là gì?', '[{"key":"A","text":"Tạo lập và duy trì cơ sở dữ liệu."},{"key":"B","text":"Quản lý hệ thống tệp tin của máy tính."},{"key":"C","text":"Quản lý phần cứng và phần mềm của máy tính."},{"key":"D","text":"Bảo vệ hệ điều hành của máy tính."}]'::jsonb),
  ('814cfccb-7f30-4088-ae8f-cb84c98169d0'::uuid, '11-F-ICT', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'ict'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Tin11 Chủ đề 6 Thực hành tạo và khai tác CSDL

Thao tác nào dưới đây KHÔNG phải là một chức năng của hệ quản trị cơ sở dữ liệu?', '[{"key":"A","text":"Cập nhật dữ liệu."},{"key":"B","text":"Tạo ra các kết nối mạng."},{"key":"C","text":"Tạo báo cáo dữ liệu."},{"key":"D","text":"Truy vấn dữ liệu."}]'::jsonb),
  ('71217b5d-b7dd-44bd-ab28-b9e32a404297'::uuid, '11-F-ICT', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'ict'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Tin11 Chủ đề 6 Thực hành tạo và khai tác CSDL

Một hệ quản trị cơ sở dữ liệu phổ biến hiện nay là:', '[{"key":"A","text":"Microsoft Word."},{"key":"B","text":"MySQL."},{"key":"C","text":"Google Chrome."},{"key":"D","text":"Windows 10."}]'::jsonb),
  ('01f64929-63eb-4402-a7b9-f8c54fe9204a'::uuid, '11-F-ICT', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'ict'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Tin11 Chủ đề 6 Thực hành tạo và khai tác CSDL

Trong hệ quản trị cơ sở dữ liệu, "truy vấn" là gì?', '[{"key":"A","text":"Một loại virus máy tính."},{"key":"B","text":"Một câu lệnh yêu cầu lấy thông tin từ cơ sở dữ liệu."},{"key":"C","text":"Một phần mềm bảo vệ dữ liệu."},{"key":"D","text":"Một phần của hệ điều hành."}]'::jsonb),
  ('15b34012-8e3e-4baa-af7b-b05ee5fde525'::uuid, '11-F-ICT', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'ict'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Tin11 Chủ đề 6 Thực hành tạo và khai tác CSDL

Chức năng nào dưới đây được hệ quản trị cơ sở dữ liệu thực hiện?', '[{"key":"A","text":"Xóa dữ liệu không cần thiết."},{"key":"B","text":"Sao lưu dữ liệu."},{"key":"C","text":"Điều chỉnh độ phân giải màn hình."},{"key":"D","text":"Cài đặt phần mềm diệt virus."}]'::jsonb),
  ('c7d381de-ce85-4611-a1b0-5366679f8da1'::uuid, '11-F-ICT', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'ict'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Tin11 Chủ đề 6 Thực hành tạo và khai tác CSDL

Chức năng "kiểm soát truy cập" trong hệ quản trị cơ sở dữ liệu nhằm mục đích gì?', '[{"key":"A","text":"Bảo mật thông tin và ngăn chặn truy cập trái phép."},{"key":"B","text":"Tăng tốc độ truy vấn dữ liệu."},{"key":"C","text":"Tối ưu hóa hệ điều hành."},{"key":"D","text":"Cải thiện hiệu suất phần cứng."}]'::jsonb),
  ('7a57992c-8580-4723-a98f-323e91ffd420'::uuid, '11-F-ICT', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'ict'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Tin11 Chủ đề 6 Thực hành tạo và khai tác CSDL

Cơ sở dữ liệu phân tán là loại cơ sở dữ liệu gì?', '[{"key":"A","text":"Cơ sở dữ liệu chỉ lưu trữ trên một máy chủ."},{"key":"B","text":"Cơ sở dữ liệu được phân tán trên nhiều máy chủ khác nhau."},{"key":"C","text":"Cơ sở dữ liệu lưu trữ tạm thời."},{"key":"D","text":"Cơ sở dữ liệu không có khả năng sao lưu."}]'::jsonb),
  ('e8173a7e-22bf-4402-a75e-256896a1c79a'::uuid, '11-F-ICT', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'ict'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Tin11 Chủ đề 6 Thực hành tạo và khai tác CSDL

Tại sao việc sao lưu dữ liệu lại quan trọng trong quản trị cơ sở dữ liệu?', '[{"key":"A","text":"Để tăng tốc độ truy vấn dữ liệu."},{"key":"B","text":"Để tránh mất dữ liệu trong trường hợp hệ thống gặp sự cố."},{"key":"C","text":"Để giảm kích thước cơ sở dữ liệu."},{"key":"D","text":"Để bảo vệ máy tính khỏi virus."}]'::jsonb),
  ('578f0416-eb01-4246-aa54-7e879c7c05db'::uuid, '11-F-ICT', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'ict'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Tin11 Chủ đề 6 Thực hành tạo và khai tác CSDL

Hệ quản trị cơ sở dữ liệu làm gì khi phát hiện một lỗi dữ liệu?', '[{"key":"A","text":"Khôi phục dữ liệu từ bản sao lưu."},{"key":"B","text":"Ngừng hoạt động ngay lập tức."},{"key":"C","text":"Gửi cảnh báo đến người dùng."},{"key":"D","text":"Xóa toàn bộ cơ sở dữ liệu."}]'::jsonb),
  ('b83bdf85-1b03-44e1-afaf-8f6400a4a568'::uuid, '11-F-ICT', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'ict'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Tin11 Chủ đề 6 Thực hành tạo và khai tác CSDL

Vai trò của người quản trị cơ sở dữ liệu (DBA) là gì?', '[{"key":"A","text":"Điều hành hệ điều hành máy tính."},{"key":"B","text":"Thiết kế, bảo trì và bảo vệ cơ sở dữ liệu."},{"key":"C","text":"Quản lý tất cả các phần mềm trong máy tính."},{"key":"D","text":"Tạo báo cáo hàng tháng cho hệ thống máy tính."}]'::jsonb),
  ('8e9db360-6bac-400d-a5f4-24e9f6b24baa'::uuid, '11-F-ICT', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'ict'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Tin11 Chủ đề 6 Thực hành tạo và khai tác CSDL

Bạn An đang quản lý cơ sở dữ liệu cho một cửa hàng bán lẻ. Hệ quản trị cơ sở dữ liệu của cửa hàng yêu cầu An thường xuyên sao lưu dữ liệu để tránh mất mát khi hệ thống gặp sự cố. An muốn biết liệu việc phân quyền truy cập có thể giúp bảo vệ dữ liệu an toàn hơn.', '[{"key":"a","text":"Việc sao lưu dữ liệu giúp phục hồi dữ liệu bị mất do hệ thống lỗi."},{"key":"b","text":"Phân quyền truy cập giúp hạn chế người dùng trái phép thay đổi thông tin trong cơ sở dữ liệu."},{"key":"c","text":"Sao lưu cơ sở dữ liệu thường xuyên sẽ làm giảm dung lượng ổ đĩa một cách đáng kể."},{"key":"d","text":"Người quản trị cơ sở dữ liệu có thể phân quyền cho từng người dùng dựa trên chức năng họ cần truy cập."}]'::jsonb),
  ('4f46a63b-1d55-4f0e-a374-f03da4537aee'::uuid, '11-F-ICT', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'ict'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Tin11 Chủ đề 6 Thực hành tạo và khai tác CSDL

Công ty của bạn Bình đang sử dụng hệ quản trị cơ sở dữ liệu để lưu trữ thông tin khách hàng. Bình được giao nhiệm vụ bảo mật cơ sở dữ liệu và đảm bảo rằng chỉ có những người có quyền truy cập hợp lệ mới có thể thay đổi dữ liệu. Tuy nhiên, Bình không biết liệu các quyền truy cập có tự động thay đổi khi dữ liệu được sao lưu hay không.', '[{"key":"a","text":"Quyền truy cập vào cơ sở dữ liệu sẽ thay đổi khi sao lưu dữ liệu được thực hiện."},{"key":"b","text":"Người quản trị cơ sở dữ liệu có thể cấu hình phân quyền cho mỗi người dùng trong hệ thống."},{"key":"c","text":"Việc hạn chế truy cập giúp bảo vệ dữ liệu trước các truy cập trái phép."},{"key":"d","text":"Khi sao lưu cơ sở dữ liệu, dữ liệu sẽ tự động được bảo vệ khỏi mọi tác động bên ngoài."}]'::jsonb),
  ('f4db9be9-93d8-461a-ad61-96e1bac73cc2'::uuid, '11-F-ICT', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'ict'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Tin11 Chủ đề 6 Thực hành tạo và khai tác CSDL

Bạn Lan đang xây dựng một cơ sở dữ liệu để quản lý thông tin nhân viên cho một công ty. Cô quyết định sử dụng trường "Mã nhân viên" làm khóa chính để đảm bảo mỗi nhân viên có một mã định danh duy nhất. Lan cũng tạo một bảng khác để quản lý thông tin về phòng ban, trong đó trường "Mã phòng ban" làm khóa chính. Lan cần thiết lập mối quan hệ giữa hai bảng này để mỗi nhân viên chỉ thuộc về một phòng ban duy nhất.', '[{"key":"a","text":"Trường \"Mã nhân viên\" có thể chứa giá trị trùng lặp trong bảng nhân viên."},{"key":"b","text":"Lan có thể sử dụng trường \"Mã phòng ban\" làm khóa ngoại trong bảng nhân viên."},{"key":"c","text":"Mối quan hệ giữa hai bảng được tạo ra nhờ việc liên kết giữa khóa chính và khóa ngoại."},{"key":"d","text":"Khi thiết lập khóa ngoại, Lan phải đảm bảo không có giá trị nào bị rỗng trong khóa chính."}]'::jsonb),
  ('893b3796-2150-4927-a8f2-e50a38364ace'::uuid, '11-F-ICT', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'ict'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Tin11 Chủ đề 6 Thực hành tạo và khai tác CSDL

Khi cập nhật bảng dữ liệu có tham chiếu, điều kiện quan trọng nào phải được đảm bảo?', '[{"key":"A","text":"Bảng phải có ít nhất một khóa ngoại."},{"key":"B","text":"Khóa ngoại phải trỏ đến khóa chính của bảng khác."},{"key":"C","text":"Dữ liệu khóa ngoại không được trùng lặp."},{"key":"D","text":"Không cần phải có khóa ngoại."}]'::jsonb),
  ('a21297dc-29a4-44f2-a226-3578c55affbf'::uuid, '11-F-ICT', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'ict'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Tin11 Chủ đề 6 Thực hành tạo và khai tác CSDL

Trong bảng "SinhVien", cột "MaLop" là khóa ngoại. Điều gì xảy ra nếu bạn xóa một bản ghi từ bảng "Lop" mà không cập nhật bảng "SinhVien"?', '[{"key":"A","text":"Bản ghi trong \"SinhVien\" tự động bị xóa."},{"key":"B","text":"Bản ghi trong \"SinhVien\" vẫn giữ nguyên."},{"key":"C","text":"Xảy ra lỗi do ràng buộc toàn vẹn."},{"key":"D","text":"Bản ghi trong \"Lop\" được phục hồi tự động."}]'::jsonb),
  ('dca5769f-b505-4a24-a744-a5c1e3cb370f'::uuid, '11-F-ICT', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'ict'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Tin11 Chủ đề 6 Thực hành tạo và khai tác CSDL

Trong cơ sở dữ liệu có tham chiếu, khóa ngoại là gì?', '[{"key":"A","text":"Một cột hoặc tập hợp các cột dùng để liên kết bảng."},{"key":"B","text":"Một cột duy nhất chứa các giá trị duy nhất trong bảng."},{"key":"C","text":"Một giá trị xác định cho mỗi bản ghi trong bảng."},{"key":"D","text":"Một cột chứa dữ liệu chuỗi."}]'::jsonb),
  ('526ec7b1-1a35-423c-ac6e-1dba2e76ab99'::uuid, '11-F-ICT', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'ict'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Tin11 Chủ đề 6 Thực hành tạo và khai tác CSDL

Trong quan hệ giữa hai bảng có tham chiếu, khóa ngoại thường có chức năng gì?', '[{"key":"A","text":"Liên kết các bảng với nhau."},{"key":"B","text":"Xóa dữ liệu của bảng khác."},{"key":"C","text":"Tạo ra các giá trị ngẫu nhiên cho bảng."},{"key":"D","text":"Sao chép dữ liệu giữa các bảng."}]'::jsonb),
  ('39a989bf-53b5-4b16-aead-79e993d251c0'::uuid, '11-F-ICT', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'ict'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Tin11 Chủ đề 6 Thực hành tạo và khai tác CSDL

Khi nào lệnh DELETE với tùy chọn CASCADE được sử dụng trong SQL?', '[{"key":"A","text":"Khi muốn xóa bản ghi có khóa ngoại."},{"key":"B","text":"Khi muốn thay đổi giá trị của khóa chính."},{"key":"C","text":"Khi muốn xóa bản ghi trong bảng cha và các bản ghi tham chiếu liên quan."},{"key":"D","text":"Khi muốn thêm mới dữ liệu vào bảng."}]'::jsonb),
  ('fcdbe13f-2376-454d-a430-da20e4a69612'::uuid, '11-F-ICT', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'ict'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Tin11 Chủ đề 6 Thực hành tạo và khai tác CSDL

Điều gì xảy ra khi sử dụng lệnh UPDATE để thay đổi giá trị khóa ngoại mà không có tham chiếu tương ứng?', '[{"key":"A","text":"Bản ghi sẽ được cập nhật bình thường."},{"key":"B","text":"Dữ liệu sẽ bị mất."},{"key":"C","text":"Một lỗi tham chiếu toàn vẹn sẽ xảy ra."},{"key":"D","text":"Cả bảng sẽ bị xóa."}]'::jsonb),
  ('97c590df-fc9c-43c7-a32d-051a04f8720d'::uuid, '11-F-ICT', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'ict'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Tin11 Chủ đề 6 Thực hành tạo và khai tác CSDL

Lệnh nào dưới đây giúp cập nhật dữ liệu có tham chiếu trong bảng?', '[{"key":"A","text":"UPDATE SinhVien SET MaLop=''L02'' WHERE MaSV=''SV01'';"},{"key":"B","text":"DELETE FROM Lop WHERE MaLop=''L01'';"},{"key":"C","text":"INSERT INTO Lop (MaLop) VALUES (''L03'');"},{"key":"D","text":"SELECT * FROM SinhVien WHERE MaLop=''L01'';"}]'::jsonb),
  ('7b66aad9-7abe-4a11-a595-7d268fa8cffa'::uuid, '11-F-ICT', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'ict'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Tin11 Chủ đề 6 Thực hành tạo và khai tác CSDL

Khóa ngoại trong một bảng thường tham chiếu đến yếu tố nào trong bảng khác?', '[{"key":"A","text":"Khóa ngoại của bảng khác."},{"key":"B","text":"Khóa chính của bảng khác."},{"key":"C","text":"Cột dữ liệu bất kỳ của bảng khác."},{"key":"D","text":"Cả khóa chính và khóa ngoại của bảng khác."}]'::jsonb),
  ('c8497218-887c-4e8c-a45d-064849a794de'::uuid, '11-F-ICT', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'ict'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Tin11 Chủ đề 6 Thực hành tạo và khai tác CSDL

Cú pháp nào dưới đây đúng để liên kết hai bảng "SinhVien" và "Lop" qua cột "MaLop"?', '[{"key":"A","text":"SELECT * FROM SinhVien JOIN Lop ON SinhVien.MaLop = Lop.MaLop;"},{"key":"B","text":"SELECT * FROM SinhVien WHERE MaLop = Lop.MaLop;"},{"key":"C","text":"INSERT INTO SinhVien (MaLop) VALUES (Lop.MaLop);"},{"key":"D","text":"DELETE FROM SinhVien WHERE MaLop = Lop.MaLop;"}]'::jsonb),
  ('96685bb4-cfb5-403e-a238-df8e6d19ffbd'::uuid, '11-F-ICT', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'ict'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Tin11 Chủ đề 6 Thực hành tạo và khai tác CSDL

Trong một liên kết giữa bảng "KhachHang" và "DonHang", nếu một khách hàng không có đơn hàng nào thì LEFT JOIN sẽ trả về gì?', '[{"key":"A","text":"Không trả về bản ghi nào."},{"key":"B","text":"Trả về các bản ghi trong \"KhachHang\" và giá trị NULL trong \"DonHang\"."},{"key":"C","text":"Trả về các bản ghi trong \"DonHang\" và giá trị NULL trong \"KhachHang\"."},{"key":"D","text":"Chỉ trả về giá trị NULL."}]'::jsonb),
  ('f1dcceca-6416-4113-a901-479ef7b249cb'::uuid, '11-F-ICT', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'ict'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Tin11 Chủ đề 6 Thực hành tạo và khai tác CSDL

Khi nào nên sử dụng RIGHT JOIN trong SQL?', '[{"key":"A","text":"Khi cần trả về tất cả các bản ghi từ bảng bên phải và các bản ghi khớp từ bảng bên trái."},{"key":"B","text":"Khi chỉ cần các bản ghi khớp từ cả hai bảng."},{"key":"C","text":"Khi cần trả về tất cả các bản ghi từ cả hai bảng."},{"key":"D","text":"Khi cần xóa bản ghi có liên kết giữa hai bảng."}]'::jsonb),
  ('ed5bad66-13a9-401a-a4dd-1ddf47aad62e'::uuid, '11-F-ICT', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'ict'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Tin11 Chủ đề 6 Thực hành tạo và khai tác CSDL

Lệnh nào dưới đây giúp liên kết bảng "Lop" và "SinhVien" để lấy tất cả sinh viên trong lớp L01?', '[{"key":"A","text":"SELECT * FROM SinhVien JOIN Lop ON SinhVien.MaLop = Lop.MaLop WHERE Lop.MaLop = ''L01'';"},{"key":"B","text":"DELETE FROM Lop WHERE MaLop = ''L01'';"},{"key":"C","text":"INSERT INTO Lop (MaLop) VALUES (''L01'');"},{"key":"D","text":"SELECT * FROM Lop WHERE Lop.MaLop = ''L01'';"}]'::jsonb),
  ('a1497f59-de8e-4a84-a886-1ec4cf158c91'::uuid, '11-F-ICT', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'ict'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Tin11 Chủ đề 6 Thực hành tạo và khai tác CSDL

Điều gì xảy ra nếu không có điều kiện ON trong câu lệnh JOIN?', '[{"key":"A","text":"Kết quả trả về là phép nhân Descartes của hai bảng."},{"key":"B","text":"Không có bản ghi nào được trả về."},{"key":"C","text":"Lỗi xảy ra vì thiếu điều kiện."},{"key":"D","text":"Kết quả trả về là một bảng rỗng."}]'::jsonb),
  ('318d8610-4ce1-4c18-a07b-138b6fefcca7'::uuid, '11-F-ICT', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'ict'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Tin11 Chủ đề 6 Thực hành tạo và khai tác CSDL

Phương thức sao lưu nào đảm bảo toàn bộ dữ liệu được lưu trữ, bao gồm cả những thay đổi từ lần sao lưu trước?', '[{"key":"A","text":"Sao lưu toàn bộ (Full Backup)"},{"key":"B","text":"Sao lưu vi sai (Differential Backup)"},{"key":"C","text":"Sao lưu gia tăng (Incremental Backup)"},{"key":"D","text":"Sao lưu tại chỗ (Local Backup)"}]'::jsonb),
  ('90447f5f-31d6-4798-a545-402569c77359'::uuid, '12-F-ICT', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'ict'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Bai27 Tin12 Tracnghiem KNTT

Khi tạo biểu mẫu trên Google Forms, thẻ nào cho phép bạn thêm câu hỏi mới?', '[{"key":"A","text":"Thẻ \"Tệp\""},{"key":"B","text":"Thẻ \"Câu hỏi\""},{"key":"C","text":"Thẻ \"Phản hồi\""},{"key":"D","text":"Thẻ \"Cài đặt\""}]'::jsonb),
  ('cc832175-1f55-4dfd-aa5a-f5732fb8ccc2'::uuid, '12-F-ICT', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'ict'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Bai27 Tin12 Tracnghiem KNTT

Trong Google Forms, làm thế nào để bạn cho phép người dùng lựa chọn nhiều mục từ danh sách các tùy chọn?', '[{"key":"A","text":"Sử dụng câu hỏi \"Hộp kiểm\""},{"key":"B","text":"Sử dụng câu hỏi \"Trắc nghiệm\""},{"key":"C","text":"Sử dụng câu hỏi \"Danh sách thả xuống\""},{"key":"D","text":"Sử dụng câu hỏi \"Tệp tải lên\""}]'::jsonb),
  ('221df2a3-53d1-495e-a6ff-815786323ef6'::uuid, '12-F-ICT', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'ict'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Bai27 Tin12 Tracnghiem KNTT

Việc tạo biểu mẫu (form) trên trang web để lấy ý kiến phản hồi của người dùng về bản chất là tạo biểu mẫu bằng ứng dụng Forms của Google rồi nhúng vào trang web được thiết kế bằng Google Sites. Sau đây là các phát biểu về tạo và nhúng biểu mẫu vào trang web:', '[{"key":"a","text":"Bạn có thể thay đổi giao diện của Google Forms, như màu sắc và phông chữ, thông qua tùy chọn \"Tùy chỉnh chủ đề\"."},{"key":"b","text":"Google Forms có thể được cấu hình để gửi kết quả phản hồi trực tiếp đến nhiều địa chỉ email khác nhau."},{"key":"c","text":"Khi nhúng Google Forms vào Google Sites, mọi thay đổi trên Google Forms sẽ tự động cập nhật trên Google Sites."},{"key":"d","text":"Google Forms có thể thiết lập để chỉ cho phép người dùng trả lời một lần bằng cách yêu cầu đăng nhập vào tài khoản Google."}]'::jsonb),
  ('0ea09a7d-36b3-425a-a61f-14f02bfbea86'::uuid, '12-F-ICT', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'ict'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Bai27 Tin12 Tracnghiem KNTT

Một nhóm nhân viên của công ty A đang thu thập ý kiến phản hồi từ khách hàng về sản phẩm của công ty thông qua biểu mẫu Google Forms, đã được nhúng vào trang web của công ty. Sau khi người dùng hoàn thành biểu mẫu, nhóm này cần thống kê và phân tích dữ liệu phản hồi. Các thành viên trong nhóm có những ý kiến sau đây:', '[{"key":"a","text":"Google Forms không hỗ trợ việc hiển thị phản hồi dưới dạng biểu đồ trực tiếp trên giao diện của Google Forms."},{"key":"b","text":"Google Forms hỗ trợ thu thập văn bản mà không hỗ trợ thu thập các loại dữ liệu khác như ngày tháng hay tệp tin."},{"key":"c","text":"Nhóm có thể nhận thông báo qua email mỗi khi có người gửi phản hồi trên Google Forms."},{"key":"d","text":"Kết quả phản hồi từ Google Forms có thể được tự động xuất vào Google Slides để phân tích."}]'::jsonb),
  ('a763d53e-d8a9-4e78-a17c-d823564d3471'::uuid, '12-F-ICT', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'ict'::public.topic_track, '> 📚 **Tài liệu ôn thi:** CH TRẮC NGHIỆM

Thành phần nào của trang web thường chứa logo và tiêu đề chính của trang web?', '[{"key":"A","text":"Phần nội dung"},{"key":"B","text":"Phần chân trang"},{"key":"C","text":"Phần đầu trang"},{"key":"D","text":"Thanh điều hướng"}]'::jsonb),
  ('a06e1a97-bf10-4d94-aa73-1c8824cf0c8d'::uuid, '12-F-ICT', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'ict'::public.topic_track, '> 📚 **Tài liệu ôn thi:** CH TRẮC NGHIỆM

Mobirise có đặc điểm nổi bật nào so với nhiều công cụ thiết kế web khác?', '[{"key":"A","text":"Yêu cầu kỹ năng lập trình cao"},{"key":"B","text":"Sử dụng giao diện kéo thả"},{"key":"C","text":"Chỉ hoạt động trên MacOS"},{"key":"D","text":"Đòi hỏi kết nối Internet liên tục"}]'::jsonb),
  ('3aae3ee2-4d1b-4986-a6fa-158f8a6d899d'::uuid, '11-F-ICT', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'ict'::public.topic_track, '> 📚 **Tài liệu ôn thi:** ÔN TẬP THỰC HÀNH KHAI THÁC CƠ SỞ DỮ LIỆU

Trong HeidiSQL, để chọn thiết lập chế độ AUTO_INCREMENT (tự động điền giá trị) cho trường khoá chính, ta chọn nhãn nào sau đây?', '[{"key":"A","text":"Mặc định."},{"key":"B","text":"Allow NULL."},{"key":"C","text":"Length/Set."},{"key":"D","text":"Unsigned."}]'::jsonb),
  ('cc5a599d-efde-4be1-a3af-6e929a3bc436'::uuid, '11-F-ICT', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'ict'::public.topic_track, '> 📚 **Tài liệu ôn thi:** ÔN TẬP THỰC HÀNH KHAI THÁC CƠ SỞ DỮ LIỆU

Trong HeidiSQL, để tạo khóa ngoài cho bảng ta chọn thẻ', '[{"key":"A","text":"Foreign keys."},{"key":"B","text":"Indexes."},{"key":"C","text":"Basic."},{"key":"D","text":"Tùy chọn."}]'::jsonb)
) AS v(id, topic_code, question_type, cognitive_level, track, content_md, options)
JOIN public.topics t ON t.code = v.topic_code
ON CONFLICT (id) DO NOTHING;

INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
SELECT v.question_id, v.correct_answer, v.explanation_md
FROM (VALUES
  ('562af989-bfda-48e7-a86b-6a8117a465f0'::uuid, '{"a":true,"b":false,"c":true,"d":false}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Đúng; b) Sai; c) Đúng; d) Sai.'),
  ('d1596167-4d39-4e44-a45c-1d3a557adfbe'::uuid, '{"a":true,"b":true,"c":false,"d":false}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Đúng; b) Đúng; c) Sai; d) Sai.'),
  ('b6e29fcf-b202-43e8-a661-cc1cd30ba579'::uuid, '{"a":true,"b":true,"c":false,"d":false}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Đúng; b) Đúng; c) Sai; d) Sai.'),
  ('468f0881-90fe-4754-a4e6-3c8ad4594e15'::uuid, '{"a":true,"b":false,"c":false,"d":false}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Đúng; b) Sai; c) Sai; d) Sai.'),
  ('e6440d96-6d36-4c4b-a5ee-6a330e6a0c84'::uuid, '{"a":true,"b":true,"c":false,"d":true}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Đúng; b) Đúng; c) Sai; d) Đúng.'),
  ('274ad47c-4920-4b4f-aac6-dfd845b0e6a2'::uuid, '{"a":true,"b":true,"c":false,"d":false}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Đúng; b) Đúng; c) Sai; d) Sai.'),
  ('435db83b-0aba-43bf-a5cf-bc7308a4a980'::uuid, '{"a":false,"b":false,"c":false,"d":true}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Sai; b) Sai; c) Sai; d) Đúng.'),
  ('3ca2ac3c-b5fc-4d36-ab92-1727651e51a6'::uuid, '{"a":true,"b":false,"c":true,"d":false}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Đúng; b) Sai; c) Đúng; d) Sai.'),
  ('0059e5c5-f576-4e58-a340-4118d33426a1'::uuid, '{"a":true,"b":false,"c":true,"d":true}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Đúng; b) Sai; c) Đúng; d) Đúng.'),
  ('c7adfec1-cd6e-4fa6-aa1d-a9b2d2c72db5'::uuid, '{"a":true,"b":false,"c":false,"d":true}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Đúng; b) Sai; c) Sai; d) Đúng.'),
  ('aa431891-cbc9-4fe5-afc3-aa1d6e2f4bad'::uuid, '{"a":false,"b":false,"c":true,"d":true}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Sai; b) Sai; c) Đúng; d) Đúng.'),
  ('10ab309e-b6f7-4de2-ae1b-90701ac4e739'::uuid, '{"a":true,"b":false,"c":false,"d":true}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Đúng; b) Sai; c) Sai; d) Đúng.'),
  ('78a7f408-14ec-41f1-af3b-069e3e1c862f'::uuid, '{"a":true,"b":false,"c":false,"d":true}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Đúng; b) Sai; c) Sai; d) Đúng.'),
  ('2b4427e6-a6f5-4f45-ad6d-36e411d00b01'::uuid, '{"a":true,"b":true,"c":true,"d":false}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Đúng; b) Đúng; c) Đúng; d) Sai.'),
  ('8f0c801a-52b4-4baf-acd6-bde65bed00c6'::uuid, '{"a":true,"b":false,"c":false,"d":true}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Đúng; b) Sai; c) Sai; d) Đúng.'),
  ('f53ed9ea-de04-43cd-aecd-40e09a88544a'::uuid, '{"a":false,"b":false,"c":true,"d":true}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Sai; b) Sai; c) Đúng; d) Đúng.'),
  ('61db79ba-576f-46bb-a809-170192c35349'::uuid, '{"a":true,"b":false,"c":false,"d":true}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Đúng; b) Sai; c) Sai; d) Đúng.'),
  ('4770be05-4460-42ea-aeaa-89db786761e3'::uuid, '{"a":false,"b":true,"c":false,"d":true}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Sai; b) Đúng; c) Sai; d) Đúng.'),
  ('c679843b-c054-40cb-a2ef-3cbb398c8b15'::uuid, '{"a":true,"b":true,"c":false,"d":true}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Đúng; b) Đúng; c) Sai; d) Đúng.'),
  ('f5a5178b-dabb-4258-a353-ab66104ddbcf'::uuid, '{"a":true,"b":false,"c":true,"d":false}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Đúng; b) Sai; c) Đúng; d) Sai.'),
  ('7c5513ca-31e5-437d-a9a7-4afa58a5c56f'::uuid, '{"a":true,"b":false,"c":true,"d":true}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Đúng; b) Sai; c) Đúng; d) Đúng.'),
  ('7ed796e4-e06a-47d0-a036-2fac5fca6579'::uuid, '{"a":true,"b":false,"c":true,"d":false}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Đúng; b) Sai; c) Đúng; d) Sai.'),
  ('e8d7ec37-11d5-4066-aae8-91493acde580'::uuid, '{"a":true,"b":false,"c":true,"d":true}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Đúng; b) Sai; c) Đúng; d) Đúng.'),
  ('c8188fe2-5674-45a2-a5a4-7ef8cbfafdd7'::uuid, '{"a":false,"b":true,"c":false,"d":true}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Sai; b) Đúng; c) Sai; d) Đúng.'),
  ('764de870-d3c0-4ad1-a7af-f85e01576b1e'::uuid, '{"a":false,"b":true,"c":true,"d":false}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Sai; b) Đúng; c) Đúng; d) Sai.'),
  ('d06c9a04-f066-4513-adca-88d8f2b7f932'::uuid, '{"a":false,"b":true,"c":false,"d":false}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Sai; b) Đúng; c) Sai; d) Sai.'),
  ('c22ec382-7394-4df9-ab86-a6dcfe9c6b31'::uuid, '{"a":false,"b":false,"c":true,"d":false}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Sai; b) Sai; c) Đúng; d) Sai.'),
  ('2cc53920-f7af-4f08-aa1a-11c1e39af502'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Một tập hợp các bảng dữ liệu được lưu trữ trên máy tính'),
  ('4357579c-e3d4-425a-a774-c6db909db6d5'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Bảng (Table), biểu mẫu (Form), và báo cáo (Report)'),
  ('14904ba8-0d2b-434e-ab30-31df215f5377'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Để nhận diện duy nhất mỗi bản ghi trong bảng'),
  ('529dda74-3d4e-4b26-aa26-3fcaa3956681'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: CREATE TABLE'),
  ('3249661a-9b17-405e-a61e-2aeb3dddfada'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: INSERT INTO'),
  ('2fb4695b-ef64-40aa-a6da-ae088fbceb6c'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Khi cần thay đổi dữ liệu của một hoặc nhiều bản ghi hiện có'),
  ('30506b5a-b8a1-4c19-abc4-a1430458159a'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Phải xác định rõ bảng cần cập nhật và điều kiện cập nhật'),
  ('ac5981f8-5693-419a-af28-a057a44b41de'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Lấy dữ liệu từ một hoặc nhiều bảng trong cơ sở dữ liệu'),
  ('117e1d7c-c413-4fe5-acfc-004491013d36'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Để xác định điều kiện và giới hạn dữ liệu được trả về'),
  ('7589e3f7-acbb-4eda-a129-5c4f74d012cf'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Để nhóm các bản ghi có cùng giá trị lại với nhau'),
  ('fa5f7cec-9f64-4996-a050-355cd5778977'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Để quản lý hồ sơ học sinh, điểm số, và thông tin khóa học'),
  ('028b0ad9-2fed-40da-a076-1c10917c8fe9'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Để lưu trữ, truy cập, và cập nhật hồ sơ sức khỏe của bệnh nhân'),
  ('3089471c-3016-4f82-a102-3ddd456d7b53'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Lưu trữ thông tin khách hàng, đơn hàng và hàng tồn kho'),
  ('ba9e3c60-ac70-4afa-a1d7-0c8bdbb577bb'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Tạo lập và duy trì cơ sở dữ liệu.'),
  ('814cfccb-7f30-4088-ae8f-cb84c98169d0'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Tạo ra các kết nối mạng.'),
  ('71217b5d-b7dd-44bd-ab28-b9e32a404297'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: MySQL.'),
  ('01f64929-63eb-4402-a7b9-f8c54fe9204a'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Một câu lệnh yêu cầu lấy thông tin từ cơ sở dữ liệu.'),
  ('15b34012-8e3e-4baa-af7b-b05ee5fde525'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Sao lưu dữ liệu.'),
  ('c7d381de-ce85-4611-a1b0-5366679f8da1'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Bảo mật thông tin và ngăn chặn truy cập trái phép.'),
  ('7a57992c-8580-4723-a98f-323e91ffd420'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Cơ sở dữ liệu được phân tán trên nhiều máy chủ khác nhau.'),
  ('e8173a7e-22bf-4402-a75e-256896a1c79a'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Để tránh mất dữ liệu trong trường hợp hệ thống gặp sự cố.'),
  ('578f0416-eb01-4246-aa54-7e879c7c05db'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Khôi phục dữ liệu từ bản sao lưu.'),
  ('b83bdf85-1b03-44e1-afaf-8f6400a4a568'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Thiết kế, bảo trì và bảo vệ cơ sở dữ liệu.'),
  ('8e9db360-6bac-400d-a5f4-24e9f6b24baa'::uuid, '{"a":true,"b":true,"c":false,"d":true}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Đúng; b) Đúng; c) Sai; d) Đúng.'),
  ('4f46a63b-1d55-4f0e-a374-f03da4537aee'::uuid, '{"a":false,"b":true,"c":true,"d":false}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Sai; b) Đúng; c) Đúng; d) Sai.'),
  ('f4db9be9-93d8-461a-ad61-96e1bac73cc2'::uuid, '{"a":false,"b":true,"c":true,"d":true}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Sai; b) Đúng; c) Đúng; d) Đúng.'),
  ('893b3796-2150-4927-a8f2-e50a38364ace'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Khóa ngoại phải trỏ đến khóa chính của bảng khác.'),
  ('a21297dc-29a4-44f2-a226-3578c55affbf'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Xảy ra lỗi do ràng buộc toàn vẹn.'),
  ('dca5769f-b505-4a24-a744-a5c1e3cb370f'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Một cột hoặc tập hợp các cột dùng để liên kết bảng.'),
  ('526ec7b1-1a35-423c-ac6e-1dba2e76ab99'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Liên kết các bảng với nhau.'),
  ('39a989bf-53b5-4b16-aead-79e993d251c0'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Khi muốn xóa bản ghi trong bảng cha và các bản ghi tham chiếu liên quan.'),
  ('fcdbe13f-2376-454d-a430-da20e4a69612'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Một lỗi tham chiếu toàn vẹn sẽ xảy ra.'),
  ('97c590df-fc9c-43c7-a32d-051a04f8720d'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: UPDATE SinhVien SET MaLop=''L02'' WHERE MaSV=''SV01'';'),
  ('7b66aad9-7abe-4a11-a595-7d268fa8cffa'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Khóa chính của bảng khác.'),
  ('c8497218-887c-4e8c-a45d-064849a794de'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: SELECT * FROM SinhVien JOIN Lop ON SinhVien.MaLop = Lop.MaLop;'),
  ('96685bb4-cfb5-403e-a238-df8e6d19ffbd'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Trả về các bản ghi trong "KhachHang" và giá trị NULL trong "DonHang".'),
  ('f1dcceca-6416-4113-a901-479ef7b249cb'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Khi cần trả về tất cả các bản ghi từ bảng bên phải và các bản ghi khớp từ bảng bên trái.'),
  ('ed5bad66-13a9-401a-a4dd-1ddf47aad62e'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: SELECT * FROM SinhVien JOIN Lop ON SinhVien.MaLop = Lop.MaLop WHERE Lop.MaLop = ''L01'';'),
  ('a1497f59-de8e-4a84-a886-1ec4cf158c91'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Kết quả trả về là phép nhân Descartes của hai bảng.'),
  ('318d8610-4ce1-4c18-a07b-138b6fefcca7'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Sao lưu toàn bộ (Full Backup)'),
  ('90447f5f-31d6-4798-a545-402569c77359'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Thẻ "Câu hỏi"'),
  ('cc832175-1f55-4dfd-aa5a-f5732fb8ccc2'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Sử dụng câu hỏi "Hộp kiểm"'),
  ('221df2a3-53d1-495e-a6ff-815786323ef6'::uuid, '{"a":true,"b":false,"c":true,"d":true}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Đúng; b) Sai; c) Đúng; d) Đúng.'),
  ('0ea09a7d-36b3-425a-a61f-14f02bfbea86'::uuid, '{"a":false,"b":false,"c":true,"d":false}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Sai; b) Sai; c) Đúng; d) Sai.'),
  ('a763d53e-d8a9-4e78-a17c-d823564d3471'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Phần đầu trang'),
  ('a06e1a97-bf10-4d94-aa73-1c8824cf0c8d'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Sử dụng giao diện kéo thả'),
  ('3aae3ee2-4d1b-4986-a6fa-158f8a6d899d'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Mặc định.'),
  ('cc5a599d-efde-4be1-a3af-6e929a3bc436'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Foreign keys.')
) AS v(question_id, correct_answer, explanation_md)
JOIN public.questions q ON q.id = v.question_id
ON CONFLICT (question_id) DO NOTHING;

-- Batch 4 (28 câu)
INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
SELECT v.id, t.id, NULL, v.question_type, v.cognitive_level, v.track, v.content_md, v.options, false, true, false
FROM (VALUES
  ('9dae8b83-9a3b-42ce-ae13-ea07c5fdd31b'::uuid, '11-F-ICT', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'ict'::public.topic_track, '> 📚 **Tài liệu ôn thi:** ÔN TẬP THỰC HÀNH KHAI THÁC CƠ SỞ DỮ LIỆU

Trong HeidiSQL, khi tạo khóa ngoài cho bảng, để chọn bảng tham chiếu ta chọn thẻ', '[{"key":"A","text":"Reference table."},{"key":"B","text":"Key name."},{"key":"C","text":"Foreign columns."},{"key":"D","text":"Columns."}]'::jsonb),
  ('4985714e-534b-4c00-a4b0-aba86227d935'::uuid, '11-F-ICT', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'ict'::public.topic_track, '> 📚 **Tài liệu ôn thi:** ÔN TẬP THỰC HÀNH KHAI THÁC CƠ SỞ DỮ LIỆU

Trong HeidiSQL, để thêm vào một hàng dữ liệu mới cho bảng, ta thực hiện', '[{"key":"A","text":"Nhấn phím Insert."},{"key":"B","text":"Nhấn Ctrl + Insert."},{"key":"C","text":"Nháy nút phải chuột Add column."},{"key":"D","text":"Nháy nút"}]'::jsonb),
  ('4a599643-39e0-4a40-a5ce-6d38d97ce1d6'::uuid, '11-F-ICT', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'ict'::public.topic_track, '> 📚 **Tài liệu ôn thi:** ÔN TẬP THỰC HÀNH KHAI THÁC CƠ SỞ DỮ LIỆU

Phần mềm nào KHÔNG phải là hệ QTCSDL?', '[{"key":"A","text":"Microsoft Word."},{"key":"B","text":"MySQL."},{"key":"C","text":"Microsoft SQL Sever."},{"key":"D","text":"ORACLE."}]'::jsonb),
  ('dd8146a6-261b-4fa6-a5a7-174396d042fe'::uuid, '11-F-ICT', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'ict'::public.topic_track, '> 📚 **Tài liệu ôn thi:** ÔN TẬP THỰC HÀNH KHAI THÁC CƠ SỞ DỮ LIỆU

Trong HeidiSQL, ô Foreign columns của thẻ Foreign keys (thẻ tạo khóa ngoài cho bảng) dùng để', '[{"key":"A","text":"chọn trường tham chiếu."},{"key":"B","text":"chọn bảng tham chiếu."},{"key":"C","text":"chọn trường làm khóa ngoài."},{"key":"D","text":"chọn trường khóa chính."}]'::jsonb),
  ('06156b1e-9ddd-4ef9-a5e7-8872725ccf2b'::uuid, '12-F', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** D2

Một công ty thiết kế web đang xây dựng trang chủ cho một khách hàng bán sản phẩm công nghệ. Họ cần hiển thị tiêu đề chính mô tả thương hiệu, tiêu đề phụ nêu ưu điểm nổi bật và đoạn văn bản giới thiệu về sản phẩm. Để đảm bảo tối ưu SEO và hiển thị đẹp trên trình duyệt, họ cần chọn đúng thẻ HTML phù hợp.', '[{"key":"a","text":"Thẻ <h1> thường được sử dụng để hiển thị tiêu đề chính của trang."},{"key":"b","text":"Một trang HTML chỉ nên có một thẻ <h1>."},{"key":"c","text":"Thẻ <p> được sử dụng để hiển thị tiêu đề phụ."},{"key":"d","text":"Để giúp tăng thứ hạng SEO, thẻ <h1> nên chứa từ khóa chính và không quá dài."}]'::jsonb),
  ('ddd5c3b9-0856-41ce-a916-dce64903f464'::uuid, '12-F', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** D2

Một lập trình viên đang thiết kế trang giới thiệu sản phẩm trên một website thương mại điện tử. Anh ấy muốn hiển thị hai loại danh sách: danh sách có thứ tự để mô tả các bước sử dụng sản phẩm và danh sách không có thứ tự để liệt kê các đặc điểm nổi bật. Việc chọn đúng thẻ HTML giúp hiển thị nội dung rõ ràng và dễ đọc.', '[{"key":"a","text":"Thẻ <ol> được sử dụng để tạo danh sách có thứ tự."},{"key":"b","text":"Thẻ <ul> tạo danh sách có đánh số thứ tự."},{"key":"c","text":"Các mục trong danh sách <ol> và <ul> được tạo bằng thẻ <li>."},{"key":"d","text":"Việc sử dụng <ul> cho danh sách đặc điểm sản phẩm giúp tăng tính thẩm mỹ và dễ đọc hơn so với <ol>."}]'::jsonb),
  ('dc4a6742-c2a7-4829-aa52-5ee7bef34ecf'::uuid, '12-F', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** D2

Một nhóm phát triển web muốn thiết kế menu điều hướng giúp người dùng dễ dàng di chuyển giữa các trang. Họ cần sử dụng liên kết HTML để dẫn đến các trang khác và có thể mở trang trong tab mới nếu cần.', '[{"key":"a","text":"Thẻ <a> được sử dụng để tạo liên kết đến các trang khác."},{"key":"b","text":"Thuộc tính href trong thẻ <a> xác định địa chỉ liên kết."},{"key":"c","text":"Thuộc tính target=\"_blank\" giúp mở liên kết trong cùng một tab."},{"key":"d","text":"Việc sử dụng target=\"_blank\" nên được cân nhắc để tránh làm gián đoạn trải nghiệm người dùng khi mở nhiều tab không cần thiết."}]'::jsonb),
  ('726bf902-9408-4e60-abd7-beb9af8354fb'::uuid, '12-F', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** D2

Một công ty muốn thu thập thông tin khách hàng thông qua một biểu mẫu trên trang web. Họ cần thu thập tên, email và số điện thoại, đồng thời đảm bảo dữ liệu nhập vào được xác thực để tránh lỗi. Việc chọn đúng thẻ HTML và thuộc tính giúp đảm bảo biểu mẫu hoạt động tốt và dễ sử dụng.', '[{"key":"a","text":"Thẻ <form> được sử dụng để tạo biểu mẫu nhập dữ liệu."},{"key":"b","text":"Thuộc tính required giúp bắt buộc người dùng nhập thông tin."},{"key":"c","text":"Thẻ <button> không thể dùng để gửi biểu mẫu."},{"key":"d","text":"Sử dụng thuộc tính type=\"email\" giúp kiểm tra định dạng email trước khi gửi."}]'::jsonb),
  ('ba634ced-4861-44f3-a46c-f76a2408eecb'::uuid, '12-F', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** D2

Một nhà phát triển web đang thiết kế một trang tin tức và muốn chia bố cục thành các phần: tiêu đề, nội dung chính, thanh bên và chân trang. Sử dụng các thẻ HTML5 phù hợp sẽ giúp trang web dễ đọc, dễ bảo trì và cải thiện SEO.', '[{"key":"a","text":"Thẻ <header> thường chứa tiêu đề và logo của trang web."},{"key":"b","text":"Thẻ <aside> được dùng cho nội dung phụ như quảng cáo hoặc thanh bên."},{"key":"c","text":"Thẻ <footer> chỉ được sử dụng để hiển thị bản quyền."},{"key":"d","text":"Việc sử dụng thẻ <section> và <article> giúp tổ chức nội dung rõ ràng hơn."}]'::jsonb),
  ('9bbefd30-6deb-4bb8-a4b2-9989a6192af8'::uuid, '12-F', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** D2

Một công ty muốn thiết kế trang web với giao diện chuyên nghiệp bằng cách sử dụng CSS để định dạng văn bản, màu sắc và bố cục. Họ cần hiểu cách áp dụng CSS nội tuyến, nội bộ và ngoài để tối ưu hóa hiệu suất và bảo trì.', '[{"key":"a","text":"CSS có thể được áp dụng bằng cách sử dụng thuộc tính style trong thẻ HTML."},{"key":"b","text":"CSS nội bộ được khai báo trong thẻ <style> bên trong <head>."},{"key":"c","text":"CSS bên ngoài không thể được sử dụng trong nhiều trang HTML."},{"key":"d","text":"Việc sử dụng CSS bên ngoài giúp quản lý phong cách dễ dàng và cải thiện hiệu suất tải trang."}]'::jsonb),
  ('b7591d0f-3582-4d7f-a0ac-7f95c3b535fd'::uuid, '12-F', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** D2

Một lập trình viên muốn thay đổi kiểu chữ, màu sắc và căn chỉnh văn bản trên một trang web để làm cho nội dung dễ đọc hơn. Anh ấy cần sử dụng các thuộc tính CSS phù hợp để đạt được hiệu ứng mong muốn.', '[{"key":"a","text":"Thuộc tính color được sử dụng để thay đổi màu chữ."},{"key":"b","text":"Thuộc tính text-align: center; giúp căn giữa văn bản."},{"key":"c","text":"Thuộc tính font-size chỉ chấp nhận giá trị cố định như px."},{"key":"d","text":"Việc sử dụng đơn vị em hoặc % trong font-size giúp văn bản hiển thị linh hoạt hơn trên các thiết bị."}]'::jsonb),
  ('a8bbbe8d-c81a-4fcf-a3a6-47526162666a'::uuid, '12-F', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** D2

Một nhà thiết kế web muốn sắp xếp các phần tử trong một bố cục linh hoạt và dễ điều chỉnh. Flexbox là một công cụ mạnh mẽ giúp tạo bố cục một cách hiệu quả.', '[{"key":"a","text":"Thuộc tính display: flex; giúp biến một phần tử thành container linh hoạt."},{"key":"b","text":"justify-content: space-between; giúp các phần tử con giãn cách đều, với phần tử đầu tiên và cuối cùng sát cạnh."},{"key":"c","text":"align-items: center; căn giữa các phần tử con theo trục ngang trong container."},{"key":"d","text":"Flexbox chỉ hoạt động với các phần tử div."}]'::jsonb),
  ('2d62df1c-0bfc-4c51-a522-23d022314f82'::uuid, '12-F', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** D2

Một lập trình viên muốn thiết kế một lưới bố cục phức tạp trên trang web, bao gồm nhiều hàng và cột với kích thước linh hoạt. CSS Grid là công cụ phù hợp cho nhiệm vụ này.', '[{"key":"a","text":"Thuộc tính display: grid; biến một phần tử thành container lưới."},{"key":"b","text":"grid-template-columns: 1fr 2fr; tạo hai cột với chiều rộng tỷ lệ 1:2."},{"key":"c","text":"grid-row: span 2; giúp một phần tử kéo dài hai hàng."},{"key":"d","text":"CSS Grid chỉ có thể tạo bố cục theo một chiều (ngang hoặc dọc)."}]'::jsonb),
  ('3dec8c69-03db-45c9-a294-d8de2d4d04d1'::uuid, '12-F', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** D2

Một nhà phát triển web đang thiết kế một trang web bán hàng và muốn sử dụng danh sách để hiển thị các sản phẩm nổi bật cũng như danh mục sản phẩm. Tuy nhiên, các danh sách mặc định có dấu đầu dòng hoặc số thứ tự không phù hợp với thiết kế giao diện của trang web. Nhà phát triển cần sử dụng CSS để thay đổi kiểu hiển thị của danh sách nhằm đảm bảo tính thẩm mỹ và phù hợp với bố cục tổng thể. Bên cạnh đó, họ cũng muốn thử nghiệm việc thay thế dấu đầu dòng bằng biểu tượng hoặc hình ảnh để làm nổi bật danh mục sản phẩm một cách trực quan hơn.', '[{"key":"a","text":"Thuộc tính list-style-type: none; giúp loại bỏ dấu đầu dòng trong danh sách."},{"key":"b","text":"list-style-position: inside; giúp đặt dấu đầu dòng bên trong phần nội dung của danh sách."},{"key":"c","text":"list-style-image có thể được sử dụng để thay thế dấu đầu dòng bằng hình ảnh."},{"key":"d","text":"CSS không hỗ trợ việc thay đổi dấu đầu dòng trong danh sách."}]'::jsonb),
  ('c2c322c6-6786-4da4-a6e9-2d6f640ab753'::uuid, '12-F', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** D2

Một lập trình viên đang xây dựng một trang web tin tức và gặp vấn đề với vị trí của các phần tử trên trang. Họ cần cố định thanh điều hướng ở đầu trang để luôn hiển thị khi cuộn xuống, đồng thời đảm bảo một hộp thông báo quan trọng luôn hiển thị ở góc dưới cùng bên phải màn hình. Ngoài ra, họ muốn căn chỉnh hình ảnh trong bài viết sao cho có thể thay đổi linh hoạt mà không làm ảnh hưởng đến bố cục tổng thể. Để làm được điều này, lập trình viên cần sử dụng thuộc tính position trong CSS để điều chỉnh vị trí của từng phần tử một cách chính xác và hiệu quả.', '[{"key":"a","text":"position: relative; giúp phần tử di chuyển dựa trên vị trí ban đầu của nó."},{"key":"b","text":"position: absolute; đặt phần tử dựa trên phần tử cha gần nhất có position: relative;."},{"key":"c","text":"position: fixed; giúp phần tử cố định ở một vị trí ngay cả khi cuộn trang."},{"key":"d","text":"position: sticky; giúp một phần tử cố định khi cuộn đến một vị trí nhất định."}]'::jsonb),
  ('5d05a5eb-17e7-472a-acff-d40cf428e2e3'::uuid, '12-F', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** D2

Trong thời đại thiết bị di động phát triển mạnh mẽ, một nhà thiết kế web muốn đảm bảo trang web của họ hiển thị tốt trên nhiều kích thước màn hình khác nhau. Họ cần thiết kế giao diện có thể thay đổi linh hoạt giữa máy tính để bàn, máy tính bảng và điện thoại di động. Đặc biệt, khi xem trên màn hình nhỏ, menu cần được thu gọn thành biểu tượng, văn bản phải co giãn phù hợp, và bố cục tổng thể phải tối ưu để không gây khó khăn cho người dùng. Để làm điều này, nhà thiết kế cần sử dụng Media Queries trong CSS để điều chỉnh giao diện trang web dựa trên kích thước màn hình của thiết bị.', '[{"key":"a","text":"Media Queries giúp thay đổi giao diện trang web dựa trên kích thước màn hình."},{"key":"b","text":"@media (max-width: 600px) {} giúp áp dụng CSS khi màn hình có chiều rộng tối đa 600px."},{"key":"c","text":"@media print {} giúp định dạng trang web khi in ra giấy."},{"key":"d","text":"Media Queries chỉ có thể sử dụng cho thiết bị di động."}]'::jsonb),
  ('fe87c0f0-9421-41fe-a371-db4ef18265bf'::uuid, '12-F', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** D2

Một nhà phát triển web đang tạo một trang web thương mại điện tử và muốn làm cho các nút bấm, hình ảnh và nội dung trên trang hiển thị sinh động hơn. Họ muốn khi người dùng di chuột vào nút "Mua ngay", nút này sẽ thay đổi màu sắc mượt mà thay vì thay đổi đột ngột. Ngoài ra, khi sản phẩm mới xuất hiện trên trang chủ, nó sẽ có hiệu ứng trượt vào từ bên trái để thu hút sự chú ý. Để thực hiện những hiệu ứng này, lập trình viên cần sử dụng các thuộc tính transition và animation trong CSS để tạo chuyển động mượt mà, giúp nâng cao trải nghiệm người dùng trên trang web.', '[{"key":"a","text":"Thuộc tính transition giúp tạo hiệu ứng thay đổi trạng thái một cách mượt mà."},{"key":"b","text":"animation có thể được sử dụng để tạo hiệu ứng chuyển động liên tục mà không cần tác động từ người dùng."},{"key":"c","text":"transform: translateX(100px); giúp di chuyển phần tử theo chiều ngang."},{"key":"d","text":"CSS không hỗ trợ hiệu ứng chuyển động cho phần tử HTML."}]'::jsonb),
  ('87222281-e051-4123-a8f9-e9b38718d416'::uuid, '12-F', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** D2

Một nhà thiết kế web đang xây dựng giao diện trang chủ cho một trang thương mại điện tử và muốn căn chỉnh các phần tử theo hàng ngang để tạo bố cục đẹp mắt. Họ muốn đảm bảo rằng các sản phẩm trong danh sách hiển thị theo hàng, có khoảng cách đều nhau và tự động điều chỉnh khi kích thước màn hình thay đổi. Bên cạnh đó, phần điều hướng cũng cần được căn giữa để đảm bảo tính thẩm mỹ. Để thực hiện những yêu cầu này, lập trình viên cần sử dụng CSS Flexbox để điều chỉnh bố cục trang web một cách linh hoạt và dễ dàng hơn.', '[{"key":"a","text":"display: flex; giúp biến một phần tử thành container linh hoạt."},{"key":"b","text":"justify-content: center; giúp căn giữa các phần tử theo chiều ngang."},{"key":"c","text":"align-items: stretch; giúp các phần tử con có cùng chiều cao."},{"key":"d","text":"Flexbox chỉ có thể sử dụng để căn chỉnh nội dung theo hàng ngang."}]'::jsonb),
  ('da05b603-dd0e-4232-aef3-fd9ee40353ac'::uuid, '12-F', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** D2

Một nhà phát triển web đang làm việc trên giao diện một blog cá nhân với nhiều bài viết và danh mục. Họ cần chia trang web thành các khu vực chính như tiêu đề, thanh điều hướng, nội dung chính và thanh bên. Vì nội dung bài viết cần được hiển thị theo dạng lưới để dễ đọc, họ quyết định sử dụng CSS Grid Layout để sắp xếp bố cục trang web một cách rõ ràng và linh hoạt. Grid giúp họ định nghĩa kích thước cột và hàng dễ dàng, đồng thời hỗ trợ việc thay đổi bố cục trang khi cần thiết.', '[{"key":"a","text":"display: grid; giúp tạo một bố cục dạng lưới."},{"key":"b","text":"grid-template-columns: repeat(3, 1fr); giúp tạo ba cột có chiều rộng bằng nhau."},{"key":"c","text":"grid-gap: 10px; giúp tạo khoảng cách giữa các phần tử trong lưới."},{"key":"d","text":"CSS Grid chỉ có thể sử dụng để sắp xếp nội dung theo hàng ngang."}]'::jsonb),
  ('3d9d3652-71ff-4022-a543-03bd34c558b7'::uuid, '12-F', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** D2

Một lập trình viên đang thiết kế menu điều hướng cho một trang web doanh nghiệp và muốn menu này hiển thị rõ ràng, dễ sử dụng trên cả máy tính và thiết bị di động. Trên màn hình lớn, menu sẽ hiển thị theo hàng ngang, nhưng khi màn hình thu nhỏ, menu sẽ chuyển thành biểu tượng có thể mở rộng khi nhấn vào. Để thực hiện điều này, họ cần sử dụng CSS để căn chỉnh menu, tạo hiệu ứng hover, và kết hợp Media Queries để làm menu responsive.', '[{"key":"a","text":"display: flex; giúp sắp xếp các mục menu theo hàng ngang."},{"key":"b","text":":hover có thể được sử dụng để thay đổi màu sắc khi di chuột vào mục menu."},{"key":"c","text":"position: fixed; giúp giữ menu luôn hiển thị trên màn hình khi cuộn trang."},{"key":"d","text":"CSS không thể tạo menu điều hướng mà phải sử dụng JavaScript."}]'::jsonb),
  ('85cc316d-c5fa-48f1-aeb8-4729aefc9390'::uuid, '12-F', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** D2

Một nhà thiết kế web muốn làm cho các nút bấm và liên kết trên trang trở nên sinh động hơn bằng cách thay đổi màu sắc hoặc kích thước khi người dùng di chuột vào. Họ muốn khi người dùng di chuột vào ảnh sản phẩm, ảnh sẽ phóng to nhẹ để thu hút sự chú ý. Ngoài ra, khi di chuột vào nút “Mua ngay”, màu nền sẽ thay đổi để tạo hiệu ứng nhấn mạnh. Để đạt được hiệu ứng này, lập trình viên cần sử dụng thuộc tính :hover trong CSS.', '[{"key":"a","text":":hover có thể thay đổi màu sắc của phần tử khi di chuột vào."},{"key":"b","text":"transform: scale(1.1); giúp phóng to hình ảnh khi di chuột vào."},{"key":"c","text":"transition giúp làm mượt hiệu ứng khi trạng thái phần tử thay đổi."},{"key":"d","text":"CSS không hỗ trợ hiệu ứng khi di chuột vào phần tử."}]'::jsonb),
  ('3adf58ff-f11a-4af3-a881-52062e7ded6c'::uuid, '12-F', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** D2

Một nhà phát triển web muốn tạo một hộp thông báo trên trang web nhưng không muốn nó hiển thị ngay từ đầu. Họ cần thiết lập một cách để chỉ hiển thị hộp thông báo khi người dùng nhấn vào một nút. Ngoài ra, họ cũng muốn ẩn một số phần tử không quan trọng trên phiên bản di động để giúp giao diện gọn gàng hơn. CSS có thể giúp họ thực hiện điều này bằng các thuộc tính như display, visibility và opacity.', '[{"key":"a","text":"display: none; giúp ẩn phần tử khỏi giao diện nhưng vẫn tồn tại trong mã HTML."},{"key":"b","text":"visibility: hidden; giúp ẩn phần tử nhưng vẫn chiếm không gian trên trang."},{"key":"c","text":"opacity: 0; giúp làm mờ hoàn toàn phần tử nhưng vẫn có thể tương tác."},{"key":"d","text":"CSS không thể dùng để ẩn phần tử trên trang web."}]'::jsonb),
  ('cf155e99-d150-45d6-a5e3-85d19a21bd6d'::uuid, '12-F', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** D2

Một lập trình viên đang thiết kế một trang web du lịch và muốn sử dụng hình ảnh làm nền để tạo cảm giác sống động hơn. Họ cần đảm bảo rằng hình nền luôn bao phủ toàn bộ màn hình, không bị lặp lại và điều chỉnh tốt trên các thiết bị có kích thước màn hình khác nhau. Ngoài ra, họ cũng muốn sử dụng màu nền trong một số phần của trang để làm nổi bật nội dung.', '[{"key":"a","text":"background-color giúp thiết lập màu nền cho phần tử."},{"key":"b","text":"background-image: url(\"image.jpg\"); giúp đặt hình ảnh làm nền trang web."},{"key":"c","text":"background-size: cover; giúp hình nền bao phủ toàn bộ phần tử mà không bị méo."},{"key":"d","text":"CSS không hỗ trợ thiết lập hình ảnh nền cho trang web."}]'::jsonb),
  ('38bf3279-675d-4da8-a03d-e45112d931ce'::uuid, '11-F-CS', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'cs'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chuyên đề 11,12 Fcs

Nếu f1(n) = O(g1(n)) và f2(n)= O(g2(n)) thì:', '[{"key":"A","text":"f1(n) × f2(n) = O(g1(n)) × O(g2(n))"},{"key":"B","text":"f1(n) × f2(n) = O(g1(n) × g2(n))"},{"key":"C","text":"f1(n) × f2(n) = O(min (g1(n), g2(n)))"},{"key":"D","text":"f1(n) × f2(n) = O(max (g1(n), g2(n)))"}]'::jsonb),
  ('ec4412fc-6bcd-43ed-a899-99f8a3d297d6'::uuid, '12-F-CS', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'cs'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chuyên đề 11,12 Fcs

Hệ thống Giám sát đánh bắt cá toàn cầu (Global Fishing Watch) sử dụng công nghệ gì để ngăn chặn đánh bắt cá bất hợp pháp?', '[{"key":"A","text":"Dữ liệu từ cảm biến nhiệt độ"},{"key":"B","text":"Dữ liệu vệ tinh từ hệ thống của Google"},{"key":"C","text":"Dữ liệu từ cảm biến âm thanh dưới nước"},{"key":"D","text":"Dữ liệu từ camera theo dõi"}]'::jsonb),
  ('9bd72920-550f-4d7b-a18b-85c8cb5a1518'::uuid, '12-F-CS', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'cs'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chuyên đề 11,12 Fcs

Học máy là nhánh của trí tuệ nhân tạo (AI) giúp máy tính làm gì?', '[{"key":"A","text":"Tự động phát hiện mối quan hệ trong dữ liệu."},{"key":"B","text":"Xây dựng hệ điều hành mới."},{"key":"C","text":"Tạo ra các phần mềm diệt virus."},{"key":"D","text":"Quản lý cơ sở dữ liệu."}]'::jsonb),
  ('90c2baf5-1822-45fa-acff-dfb134750d05'::uuid, '12-F-CS', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'cs'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chuyên đề 11,12 Fcs

Mô hình học máy được tạo ra từ gì?', '[{"key":"A","text":"Thuật toán học máy."},{"key":"B","text":"Dữ liệu huấn luyện."},{"key":"C","text":"Các ứng dụng phần mềm."},{"key":"D","text":"Hệ điều hành."}]'::jsonb),
  ('eb3b745c-85fc-417b-a35d-f1c817ac0d24'::uuid, '12-F-CS', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'cs'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chuyên đề 11,12 Fcs

Ứng dụng nào sau đây không phải là một ví dụ của nhận dạng tiếng nói?', '[{"key":"A","text":"Chuyển đổi chữ viết tay thành văn bản."},{"key":"B","text":"Tìm kiếm bằng lời nói."},{"key":"C","text":"Điều khiển thiết bị thông minh bằng lời nói."},{"key":"D","text":"Xác thực sinh trắc học tiếng nói."}]'::jsonb)
) AS v(id, topic_code, question_type, cognitive_level, track, content_md, options)
JOIN public.topics t ON t.code = v.topic_code
ON CONFLICT (id) DO NOTHING;

INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
SELECT v.question_id, v.correct_answer, v.explanation_md
FROM (VALUES
  ('9dae8b83-9a3b-42ce-ae13-ea07c5fdd31b'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Reference table.'),
  ('4985714e-534b-4c00-a4b0-aba86227d935'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Nhấn phím Insert.'),
  ('4a599643-39e0-4a40-a5ce-6d38d97ce1d6'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Microsoft Word.'),
  ('dd8146a6-261b-4fa6-a5a7-174396d042fe'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: chọn trường tham chiếu.'),
  ('06156b1e-9ddd-4ef9-a5e7-8872725ccf2b'::uuid, '{"a":true,"b":true,"c":false,"d":true}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Đúng; b) Đúng; c) Sai; d) Đúng.'),
  ('ddd5c3b9-0856-41ce-a916-dce64903f464'::uuid, '{"a":true,"b":false,"c":true,"d":true}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Đúng; b) Sai; c) Đúng; d) Đúng.'),
  ('dc4a6742-c2a7-4829-aa52-5ee7bef34ecf'::uuid, '{"a":true,"b":true,"c":false,"d":true}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Đúng; b) Đúng; c) Sai; d) Đúng.'),
  ('726bf902-9408-4e60-abd7-beb9af8354fb'::uuid, '{"a":true,"b":true,"c":false,"d":true}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Đúng; b) Đúng; c) Sai; d) Đúng.'),
  ('ba634ced-4861-44f3-a46c-f76a2408eecb'::uuid, '{"a":true,"b":true,"c":false,"d":true}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Đúng; b) Đúng; c) Sai; d) Đúng.'),
  ('9bbefd30-6deb-4bb8-a4b2-9989a6192af8'::uuid, '{"a":true,"b":true,"c":false,"d":true}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Đúng; b) Đúng; c) Sai; d) Đúng.'),
  ('b7591d0f-3582-4d7f-a0ac-7f95c3b535fd'::uuid, '{"a":true,"b":true,"c":false,"d":true}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Đúng; b) Đúng; c) Sai; d) Đúng.'),
  ('a8bbbe8d-c81a-4fcf-a3a6-47526162666a'::uuid, '{"a":true,"b":true,"c":false,"d":false}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Đúng; b) Đúng; c) Sai; d) Sai.'),
  ('2d62df1c-0bfc-4c51-a522-23d022314f82'::uuid, '{"a":true,"b":true,"c":true,"d":false}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Đúng; b) Đúng; c) Đúng; d) Sai.'),
  ('3dec8c69-03db-45c9-a294-d8de2d4d04d1'::uuid, '{"a":true,"b":true,"c":true,"d":false}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Đúng; b) Đúng; c) Đúng; d) Sai.'),
  ('c2c322c6-6786-4da4-a6e9-2d6f640ab753'::uuid, '{"a":true,"b":true,"c":true,"d":true}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Đúng; b) Đúng; c) Đúng; d) Đúng.'),
  ('5d05a5eb-17e7-472a-acff-d40cf428e2e3'::uuid, '{"a":true,"b":true,"c":true,"d":false}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Đúng; b) Đúng; c) Đúng; d) Sai.'),
  ('fe87c0f0-9421-41fe-a371-db4ef18265bf'::uuid, '{"a":true,"b":true,"c":true,"d":false}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Đúng; b) Đúng; c) Đúng; d) Sai.'),
  ('87222281-e051-4123-a8f9-e9b38718d416'::uuid, '{"a":true,"b":true,"c":true,"d":false}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Đúng; b) Đúng; c) Đúng; d) Sai.'),
  ('da05b603-dd0e-4232-aef3-fd9ee40353ac'::uuid, '{"a":true,"b":true,"c":true,"d":false}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Đúng; b) Đúng; c) Đúng; d) Sai.'),
  ('3d9d3652-71ff-4022-a543-03bd34c558b7'::uuid, '{"a":true,"b":true,"c":true,"d":false}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Đúng; b) Đúng; c) Đúng; d) Sai.'),
  ('85cc316d-c5fa-48f1-aeb8-4729aefc9390'::uuid, '{"a":true,"b":true,"c":true,"d":false}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Đúng; b) Đúng; c) Đúng; d) Sai.'),
  ('3adf58ff-f11a-4af3-a881-52062e7ded6c'::uuid, '{"a":true,"b":true,"c":true,"d":false}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Đúng; b) Đúng; c) Đúng; d) Sai.'),
  ('cf155e99-d150-45d6-a5e3-85d19a21bd6d'::uuid, '{"a":true,"b":true,"c":true,"d":false}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Đúng; b) Đúng; c) Đúng; d) Sai.'),
  ('38bf3279-675d-4da8-a03d-e45112d931ce'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: f1(n) × f2(n) = O(g1(n) × g2(n))'),
  ('ec4412fc-6bcd-43ed-a899-99f8a3d297d6'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Dữ liệu vệ tinh từ hệ thống của Google'),
  ('9bd72920-550f-4d7b-a18b-85c8cb5a1518'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Tự động phát hiện mối quan hệ trong dữ liệu.'),
  ('90c2baf5-1822-45fa-acff-dfb134750d05'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Thuật toán học máy.'),
  ('eb3b745c-85fc-417b-a35d-f1c817ac0d24'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Chuyển đổi chữ viết tay thành văn bản.')
) AS v(question_id, correct_answer, explanation_md)
JOIN public.questions q ON q.id = v.question_id
ON CONFLICT (question_id) DO NOTHING;
