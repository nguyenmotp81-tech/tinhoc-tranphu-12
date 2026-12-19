-- ============================================================================
-- 0028_bulk_tailieuonthi_questions.sql
-- Nạp bổ sung 1187 câu hỏi chuẩn hóa (Trắc nghiệm & Đúng/Sai)
-- đã trích xuất tự động từ kho tài liệu ôn thi Tailieuonthi (có đáp án xác
-- thực, lọc bỏ câu lỗi/OCR/phụ thuộc hình ảnh, phân đúng 11 chủ đề và khử
-- trùng lặp hoàn toàn với toàn bộ ngân hàng hiện có).
-- Chạy lại nhiều lần an toàn (idempotent).
-- ============================================================================

-- Batch 1 (80 câu)
INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
SELECT v.id, t.id, NULL, v.question_type, v.cognitive_level, v.track, v.content_md, v.options, false, true, false
FROM (VALUES
  ('6a6f858a-0ee8-464a-a416-568891b0718e'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Ôn tập về thiết bị và giao thức mạng - Câu hỏi TN

Lệnh tracert trong giao thức mạng dùng để làm gì?', '[{"key":"A","text":"Gửi một gói tin đến một địa chỉ IP và đo thời gian phản hồi."},{"key":"B","text":"Xác định đường đi của gói tin đến máy chủ."},{"key":"C","text":"Kiểm tra sự kết nối đến một địa chỉ IP."},{"key":"D","text":"Phân giải tên miền thành địa chỉ IP."}]'::jsonb),
  ('fac8be01-e50f-4203-af88-db67c2fff22e'::uuid, '11-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** De On Thi Tin Hoc 2025 Hoan Chinh

Cái gì không đổi khi cập nhật dữ liệu?', '[{"key":"A","text":"Nội dung cột"},{"key":"B","text":"Dữ liệu hàng"},{"key":"C","text":"Cấu trúc bảng"},{"key":"D","text":"Nội dung bản ghi"}]'::jsonb),
  ('fc93669b-f001-42ed-a986-4a0d0997dedd'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** CHỦ ĐỀ F Sử dụng CSS

Để áp dụng bộ chọn lớp có tên “Tên_bộ_chọn_lớp” cho một phần tử cụ thể trong văn bản HTML, ta cần làm gì?
Hãy chọn phương án đúng:', '[{"key":"A","text":"Khai báo phần tử đó là “Tên_bộ_chọn_lớp”."},{"key":"B","text":"Khai báo giá trị thuộc tính class của phần tử đó là “Tên_bộ_chọn_lớp”."},{"key":"C","text":"Văn bản HTML tự nhận dạng và đưa vào phần tử."},{"key":"D","text":"Định dạng văn bản theo Tên_bộ_chọn_lớp."}]'::jsonb),
  ('82dfdd53-9ee9-467e-a576-83ba48d748c3'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** nguyen thi binh on tap html TRAC nghiem bai 7-12

Thẻ nào sau đây dùng để mô tả các thông tin bổ sung như mã hoá và từ khoá?', '[{"key":"A","text":"<style>"},{"key":"B","text":"<meta>"},{"key":"C","text":"<script>"},{"key":"D","text":"<link>"}]'::jsonb),
  ('4948c36b-ff5b-4a9c-ae91-e56a669c1c3c'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** nguyen thi binh on tap html TRAC nghiem bai 7-12

Thẻ <p> trong HTML dùng để tạo phần tử nào?', '[{"key":"A","text":"Tiêu đề"},{"key":"B","text":"Đoạn văn bản"},{"key":"C","text":"Hình ảnh"},{"key":"D","text":"Liên kết"}]'::jsonb),
  ('e772e737-9099-4c59-adf4-ea9ba44e7ee9'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** nguyen thi binh on tap html TRAC nghiem bai 7-12

Thẻ HTML <h1> đến <h6> được sử dụng để?', '[{"key":"A","text":"Định dạng văn bản thành tiêu đề"},{"key":"B","text":"Chèn hình ảnh"},{"key":"C","text":"Tạo liên kết"},{"key":"D","text":"Tạo danh sách"}]'::jsonb),
  ('c36a3b79-e7bb-48a5-af9c-a7084aabd5dc'::uuid, '12-F', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** nguyen thi binh on tap html TRAC nghiem bai 7-12

Tên thẻ HTML có phân biệt chữ hoa và chữ thường không?', '[{"key":"A","text":"Có, luôn phải viết chữ hoa"},{"key":"B","text":"Có, luôn phải viết chữ thường"},{"key":"C","text":"Không phân biệt, nhưng thường viết chữ thường"},{"key":"D","text":"Không phân biệt, nhưng thường viết chữ hoa"}]'::jsonb),
  ('e3559e1b-667e-49e8-a5eb-4897162de622'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** nguyen thi binh on tap html TRAC nghiem bai 7-12

Thẻ HTML nào dưới đây là thẻ đơn?', '[{"key":"A","text":"<div>"},{"key":"B","text":"<img>"},{"key":"C","text":"<h1>"},{"key":"D","text":"<p>"}]'::jsonb),
  ('fec94ae0-ca6c-4590-ab79-c43ed48f9bf7'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** nguyen thi binh on tap html TRAC nghiem bai 7-12

Thẻ nào dùng để đặt tên cho trang web, xuất hiện trong kết quả tìm kiếm?', '[{"key":"A","text":"<meta>"},{"key":"B","text":"<title>"},{"key":"C","text":"<header>"},{"key":"D","text":"<script>"}]'::jsonb),
  ('fe9807f4-f7f9-4bfa-aa9d-4c75a0fa25f5'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Bộ 500 câu hỏi trắc nghiệm môn tin học lớp 10 (bộ sách kết nối tri ...

Chọn phát biểu sai trong các câu sau:', '[{"key":"A","text":"Máy tính xử lí đồng thời nhiều byte chứ không xử lí từng byte."},{"key":"B","text":"Các bộ phận của máy tính nối với nhau bởi các dây dẫn gọi là các tuyến."},{"key":"C","text":"Máy tính xử lí đồng thời một dãy bit chứ không xử lí từng bit."},{"key":"D","text":"Modem là một thiết bị hỗ trợ cho cả việc đưa thông tin vào và lấy thông tin ra."}]'::jsonb),
  ('229b976e-5e7b-4f53-a000-c5d764ccf885'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Bộ 500 câu hỏi trắc nghiệm môn tin học lớp 10 (bộ sách kết nối tri ...

Những ưu việt của máy tính điện tử là gì?', '[{"key":"A","text":"Các máy tính có thể liên kết với nhau thành một mạng và các mạng máy tính tạo ra khả năng thu thập và xử lí thông tin rất tốt."},{"key":"B","text":"Máy tính có thể lưu trữ một lượng lớn thông tin trong một không gian rất hạn chế."},{"key":"C","text":"Máy tính có thể làm việc đến 7/24 giờ."},{"key":"D","text":"Cả A, B."}]'::jsonb),
  ('1d209ea1-b94d-43aa-a5a5-ffc80198c9ae'::uuid, '10-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Bộ 500 câu hỏi trắc nghiệm môn tin học lớp 10 (bộ sách kết nối tri ...

Trong ngôn ngữ lập trình Python, giá trị đúng thể hiện bởi:', '[{"key":"A","text":"Đ."},{"key":"B","text":"Đúng."},{"key":"C","text":"0."},{"key":"D","text":"Bất kì số nào khác 0."}]'::jsonb),
  ('764ea89d-ee36-4189-a594-ae8c53c06959'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Bộ 500 câu hỏi trắc nghiệm môn tin học lớp 10 (bộ sách kết nối tri ...

Số bit cần thiết để biểu diễn được một giây âm thanh được gọi là gì?', '[{"key":"A","text":"Tốc độ bit."},{"key":"B","text":"Quãng đường bit."},{"key":"C","text":"Chiều dài bit."},{"key":"D","text":"Tín hiệu số."}]'::jsonb),
  ('8a33c46b-2752-455f-a009-2c45fa92dd44'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Bộ 500 câu hỏi trắc nghiệm môn tin học lớp 10 (bộ sách kết nối tri ...

Các thiết bị âm thanh số cần có mạch điện tử DAC làm gì?', '[{"key":"A","text":"Dẫn truyền điện."},{"key":"B","text":"Tạo lại tín hiệu tương tự từ tín hiệu số để phát ra loa hoặc tai nghe."},{"key":"C","text":"Dẫn truyền xung âm thanh."},{"key":"D","text":"Không có chức năng gì."}]'::jsonb),
  ('0e283504-8137-4352-a10d-62f277cde239'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Bộ 500 câu hỏi trắc nghiệm môn tin học lớp 10 (bộ sách kết nối tri ...

Bộ định tuyến (Router) có thể có mấy cổng mạng?', '[{"key":"A","text":"4."},{"key":"B","text":"5."},{"key":"C","text":"7."},{"key":"D","text":"Vô số."}]'::jsonb),
  ('b5c44086-00b3-49ce-aa87-f23c9f1e0485'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Bộ 500 câu hỏi trắc nghiệm môn tin học lớp 10 (bộ sách kết nối tri ...

Điện thoại thông minh được kết nối internet bằng cách nào?', '[{"key":"A","text":"Qua dịch vụ 3G, 4G, 5G."},{"key":"B","text":"Kết nối gián tiếp qua wifi."},{"key":"C","text":"Cả A và B."},{"key":"D","text":"Không thể kết nối."}]'::jsonb),
  ('2a188bed-df9e-4f47-af71-6dd505ead273'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Bộ 500 câu hỏi trắc nghiệm môn tin học lớp 10 (bộ sách kết nối tri ...

Theo phạm vi địa lí, mạng máy tính chia thành mấy loại?', '[{"key":"A","text":"3."},{"key":"B","text":"4."},{"key":"C","text":"2."},{"key":"D","text":"5."}]'::jsonb),
  ('b2459b53-de9f-4fd4-adf9-ee64f37deab4'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Bộ 500 câu hỏi trắc nghiệm môn tin học lớp 10 (bộ sách kết nối tri ...

Mạng cục bộ viết tắt là gì?', '[{"key":"A","text":"LAN."},{"key":"B","text":"WAN."},{"key":"C","text":"MCB."},{"key":"D","text":"Không có kí tự viết tắt."}]'::jsonb),
  ('d5a0ec1e-878e-4df9-ab01-80bba53c4ced'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Bộ 500 câu hỏi trắc nghiệm môn tin học lớp 10 (bộ sách kết nối tri ...

Mạng LAN có phạm vi địa lí…. mạng WAN.', '[{"key":"A","text":"Lớn hơn."},{"key":"B","text":"Bé hơn."},{"key":"C","text":"Bằng."},{"key":"D","text":"Bằng hoặc lớn hơn."}]'::jsonb),
  ('e7b9d946-2919-427c-aa58-7b48c1c5b7b9'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Bộ 500 câu hỏi trắc nghiệm môn tin học lớp 10 (bộ sách kết nối tri ...

Các LAN có thể kết nối với nhau thông qua thiết bị nào?', '[{"key":"A","text":"Switch."},{"key":"B","text":"HUB."},{"key":"C","text":"Router."},{"key":"D","text":"Không có."}]'::jsonb),
  ('1125ab8a-ea71-4f95-a43b-c6e5523e7052'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Bộ 500 câu hỏi trắc nghiệm môn tin học lớp 10 (bộ sách kết nối tri ...

Chọn phát biểu đúng?', '[{"key":"A","text":"Mạng cục bộ không có chủ sở hữu."},{"key":"B","text":"Mạng internet có chủ sở hữu."},{"key":"C","text":"Phạm vi của mạng internet là toàn cầu."},{"key":"D","text":"Mạng cục bộ không thể lắp đặt trong gia đình."}]'::jsonb),
  ('66421bbe-ce0a-4ba4-ae16-cd6a31e8edc5'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Bộ 500 câu hỏi trắc nghiệm môn tin học lớp 10 (bộ sách kết nối tri ...

Việc chia sẻ tài nguyên mạng theo nhu cầu qua internet miễn phí hoặc trả phí theo hạn mức sử dụng được gọi là', '[{"key":"A","text":"Thuê phần cứng."},{"key":"B","text":"Thuê ứng dụng."},{"key":"C","text":"Thuê phần mềm."},{"key":"D","text":"Dịch vụ điện toán đám mây."}]'::jsonb),
  ('3f9650ad-e121-4654-aefc-56663123ead5'::uuid, '12-B', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Bộ 500 câu hỏi trắc nghiệm môn tin học lớp 10 (bộ sách kết nối tri ...

Biện pháp nào bảo vệ thông tin cá nhân không đúng khi truy cập mạng?', '[{"key":"A","text":"Không ghi chép thông tin cá nhân ở nơi người khác có thể đọc."},{"key":"B","text":"Giữ máy tính không nhiễm phần mềm gián điệp."},{"key":"C","text":"Cẩn trọng khi truy cập mạng qua wifi công cộng."},{"key":"D","text":"Đăng tải tất cả thông tin cá nhân lên mạng cho mọi người cùng biết."}]'::jsonb),
  ('68d58da9-b43a-4688-adf3-6cac3b478fb1'::uuid, '12-D', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Bộ 500 câu hỏi trắc nghiệm môn tin học lớp 10 (bộ sách kết nối tri ...

Biện pháp nào phòng chống hành vi bắt nạt trên mạng?', '[{"key":"A","text":"Không kết bạn dễ dãi trên mạng."},{"key":"B","text":"Không trả lời thư từ với kẻ bắt nạt trên diễn đàn."},{"key":"C","text":"Chia sẻ với bố mẹ, thầy cô."},{"key":"D","text":"Cả 3 ý trên."}]'::jsonb),
  ('19f64682-1f84-4a34-a34b-a4c79b000b66'::uuid, '12-D', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Bộ 500 câu hỏi trắc nghiệm môn tin học lớp 10 (bộ sách kết nối tri ...

Hành vi nào xấu khi giao tiếp trên mạng?', '[{"key":"A","text":"Đưa thông tin sai lệch lên mạng."},{"key":"B","text":"Gửi thư rác, tin rác."},{"key":"C","text":"Vi phạm bản quyền khi sử dụng dữ liệu."},{"key":"D","text":"Cả 3 ý trên."}]'::jsonb),
  ('03897ae0-ac7b-4dfa-aed5-8c36a7d8855b'::uuid, '12-D', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Bộ 500 câu hỏi trắc nghiệm môn tin học lớp 10 (bộ sách kết nối tri ...

Quyền tác giả là gì?', '[{"key":"A","text":"Quyền của tổ chức, cá nhân đối với tác phẩm mình sáng tạo ra hoặc sở hữu."},{"key":"B","text":"Quyền của tổ chức, cá nhân đối với tác phẩm mình không sáng tạo ra hoặc không sở hữu."},{"key":"C","text":"Quyền của tất cả mọi người đối với tác phẩm mình sáng tạo ra hoặc sở hữu."},{"key":"D","text":"Không có quyền tác giả."}]'::jsonb),
  ('c574a48e-2517-46c1-a0d1-03da04bc1f13'::uuid, '12-D', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Bộ 500 câu hỏi trắc nghiệm môn tin học lớp 10 (bộ sách kết nối tri ...

Ngày 25 tháng 6 năm 2019, Quốc hội Việt Nam ban hành Luật gì quy định quyền tác giả đối với tác phẩm?', '[{"key":"A","text":"Luật tác giả."},{"key":"B","text":"Luật sở hữu."},{"key":"C","text":"Luật sở hữu trí tuệ."},{"key":"D","text":"Luật trí tuệ."}]'::jsonb),
  ('e91dd63e-34b3-4ef7-aae4-f1284a6c0c3a'::uuid, '12-D', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Bộ 500 câu hỏi trắc nghiệm môn tin học lớp 10 (bộ sách kết nối tri ...

Hoạt động nào dưới đây vi phạm bản quyền?', '[{"key":"A","text":"Mạo danh tác giả."},{"key":"B","text":"Sửa chữa, chuyển thể phần mềm mà không được phép của tác giả."},{"key":"C","text":"Sử dụng phần mềm lậu."},{"key":"D","text":"Cả 3 ý trên."}]'::jsonb),
  ('c4abf3c9-8396-4cdf-a254-ea10d70990dc'::uuid, '10-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Bộ 500 câu hỏi trắc nghiệm môn tin học lớp 10 (bộ sách kết nối tri ...

Ai đã phát triển Ngôn ngữ lập trình Python?', '[{"key":"A","text":"Wick van Rossum."},{"key":"B","text":"Rasmus Lerdorf."},{"key":"C","text":"Guido van Rossum."},{"key":"D","text":"Niene Stom."}]'::jsonb),
  ('b0ffda73-a8d3-4afc-a2a7-e0ccb1a166d6'::uuid, '10-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Bộ 500 câu hỏi trắc nghiệm môn tin học lớp 10 (bộ sách kết nối tri ...

Ngôn ngữ Python được ra mắt lần đầu vào năm nào?', '[{"key":"A","text":"1995."},{"key":"B","text":"1972."},{"key":"C","text":"1981."},{"key":"D","text":"1991."}]'::jsonb),
  ('c93b0735-a578-4b99-a110-800f2b6daab1'::uuid, '10-F', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Bộ 500 câu hỏi trắc nghiệm môn tin học lớp 10 (bộ sách kết nối tri ...

Ngôn ngữ nào sau đây không phải ngôn ngữ bậc cao?', '[{"key":"A","text":"C/C++."},{"key":"B","text":"Assembly."},{"key":"C","text":"Python."},{"key":"D","text":"Java."}]'::jsonb),
  ('dd12ffdc-baa2-474f-aece-b89bb767fa13'::uuid, '10-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Bộ 500 câu hỏi trắc nghiệm môn tin học lớp 10 (bộ sách kết nối tri ...

Giá trị của biểu thức Python sau sẽ là bao nhiêu?
4 + 15 / 5', '[{"key":"A","text":"7."},{"key":"B","text":"2."},{"key":"C","text":"4."},{"key":"D","text":"1."}]'::jsonb),
  ('42a5afd5-b67d-4cfd-a8d6-2a3a51da91ff'::uuid, '10-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Bộ 500 câu hỏi trắc nghiệm môn tin học lớp 10 (bộ sách kết nối tri ...

Để kết thúc một phiên làm việc trong python, ta có thể?', '[{"key":"A","text":"Nháy dấu X góc bên phải màn hình."},{"key":"B","text":"Gõ câu lệnh quit() rồi ấn Enter"},{"key":"C","text":"Sử dụng câu lệnh Exit."},{"key":"D","text":"Cả ba cách làm trên đều đúng."}]'::jsonb),
  ('bd251dce-414b-4797-a24a-628a124c1284'::uuid, '10-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Bộ 500 câu hỏi trắc nghiệm môn tin học lớp 10 (bộ sách kết nối tri ...

Output của lệnh sau là:
print(1+ 2 + 3+ 4)', '[{"key":"A","text":"10."},{"key":"B","text":"15."},{"key":"C","text":"1 + 2 + 3 + 4."},{"key":"D","text":"1 + 2 + 3."}]'::jsonb),
  ('08ce4c25-1586-40d0-ad38-a1bb24cc3262'::uuid, '10-F', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Bộ 500 câu hỏi trắc nghiệm môn tin học lớp 10 (bộ sách kết nối tri ...

Phát biểu nào sau đây sai khi nói về python?', '[{"key":"A","text":"Python là ngôn ngữ lập trình bậc cao."},{"key":"B","text":"Python có mã nguồn mở thu hút được nhiều nhà khoa học cùng phát triển."},{"key":"C","text":"Python có các lệnh phức tạp nên không phổ biến trong giáo dục."},{"key":"D","text":"Python có các câu lệnh khá gần ngôn ngữ tự nhiên."}]'::jsonb),
  ('54214cda-c27e-4124-ae72-bdc5292937b3'::uuid, '10-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Bộ 500 câu hỏi trắc nghiệm môn tin học lớp 10 (bộ sách kết nối tri ...

Chọn phát biểu đúng khi nói về môi trường lập trình Python?', '[{"key":"A","text":"Chế độ soạn thảo có dấu nhắc."},{"key":"B","text":"Ngoài chế độ gõ lệnh trực tiếp và soạn thảo còn có các chế độ khác"},{"key":"C","text":"Chế độ gõ lệnh trực tiếp thích hợp cho việc tính toán và kiểm tra nhanh các lệnh"},{"key":"D","text":"Chế độ gõ lệnh trực tiếp có con trỏ soạn thảo."}]'::jsonb),
  ('1bfc4802-ba28-4c0c-af50-90757863c9b9'::uuid, '10-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Bộ 500 câu hỏi trắc nghiệm môn tin học lớp 10 (bộ sách kết nối tri ...

Trong ngôn ngữ Python, tên nào sau đây là từ khoá?', '[{"key":"A","text":"program, sqr."},{"key":"B","text":"uses, var."},{"key":"C","text":"include, const."},{"key":"D","text":"if, else."}]'::jsonb),
  ('da9e363e-a428-4ce2-a4d8-651c92e3aed6'::uuid, '10-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Bộ 500 câu hỏi trắc nghiệm môn tin học lớp 10 (bộ sách kết nối tri ...

Đâu là quy tắc đúng khi đặt tên biến cho Python?', '[{"key":"A","text":"Tên biến có thể bắt đầu bằng dấu gạch dưới “_”"},{"key":"B","text":"Có thể sử dụng keyword làm tên biến"},{"key":"C","text":"Tên biến có thể bắt đầu bằng một chữ số"},{"key":"D","text":"Tên biến có thể có các kí hiệu @, #, %, &,…"}]'::jsonb),
  ('8784bbe7-4aca-4956-a675-a5877af4bf1c'::uuid, '10-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Bộ 500 câu hỏi trắc nghiệm môn tin học lớp 10 (bộ sách kết nối tri ...

Trong ngôn ngữ lập trình Python, từ khoá và tên:', '[{"key":"A","text":"Có ý nghĩa như nhau."},{"key":"B","text":"Người lập trình phải tuân theo quy tắc đặt tên."},{"key":"C","text":"Có thể trùng nhau."},{"key":"D","text":"Cả ba đáp án trên đều đúng."}]'::jsonb),
  ('c18aeae2-66cf-4d05-a3bb-db25575fb954'::uuid, '10-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Bộ 500 câu hỏi trắc nghiệm môn tin học lớp 10 (bộ sách kết nối tri ...

Trong ngôn ngữ Python, tên nào sau đây đặt sai theo quy tắc?', '[{"key":"A","text":"11tinhoc."},{"key":"B","text":"tinhoc11."},{"key":"C","text":"tin_hoc."},{"key":"D","text":"_11."}]'::jsonb),
  ('6a6635f5-13c2-4fd8-a11e-559697a7003a'::uuid, '10-F', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Bộ 500 câu hỏi trắc nghiệm môn tin học lớp 10 (bộ sách kết nối tri ...

Trường hợp nào sau đây không phải lệnh gán trong python?', '[{"key":"A","text":"cd = 50."},{"key":"B","text":"a = a * 2."},{"key":"C","text":"a = 10."},{"key":"D","text":"a + b = 100."}]'::jsonb),
  ('59acdc34-186e-4f05-add4-2cdc5a49e461'::uuid, '10-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Bộ 500 câu hỏi trắc nghiệm môn tin học lớp 10 (bộ sách kết nối tri ...

Tên biến nào sau đây là đúng trong Python?', '[{"key":"A","text":"–tich."},{"key":"B","text":"tong@."},{"key":"C","text":"1_dem."},{"key":"D","text":"ab_c1."}]'::jsonb),
  ('36e495dc-3670-4a7b-ac3f-7021cd7da27d'::uuid, '10-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Bộ 500 câu hỏi trắc nghiệm môn tin học lớp 10 (bộ sách kết nối tri ...

Đưa dữ liệu ra màn hình dùng thủ tục nào?', '[{"key":"A","text":"print()."},{"key":"B","text":"input()."},{"key":"C","text":"type()."},{"key":"D","text":"abs()."}]'::jsonb),
  ('13996bb0-ef36-474f-ac87-bf5fbf26dbe5'::uuid, '10-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Bộ 500 câu hỏi trắc nghiệm môn tin học lớp 10 (bộ sách kết nối tri ...

Câu lệnh nào dùng để đưa dữ liệu từ bàn phím vào?', '[{"key":"A","text":"print()."},{"key":"B","text":"input()."},{"key":"C","text":"nhap()."},{"key":"D","text":"enter()."}]'::jsonb),
  ('6f6f9889-caf4-4e18-a95a-797eaef11d5a'::uuid, '10-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Bộ 500 câu hỏi trắc nghiệm môn tin học lớp 10 (bộ sách kết nối tri ...

Phát biểu nào sau đây là sai?', '[{"key":"A","text":"Lệnh input() có chức năng nhập dữ liệu từ thiết bị chuẩn vào bàn phím"},{"key":"B","text":"Bàn phím là thiết bị chuẩn duy nhất"},{"key":"C","text":"Nội dung nhập có thể là số"},{"key":"D","text":"Kết quả của lệnh input() là một xâu kí tự"}]'::jsonb),
  ('5cce6486-425b-4903-a073-2f4068995568'::uuid, '10-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Bộ 500 câu hỏi trắc nghiệm môn tin học lớp 10 (bộ sách kết nối tri ...

1) Cú pháp lệnh input() : <biến> :=input(<Dòng thông báo>)
2) Lệnh print() có chức năng đưa dữ liệu ra thiết bị chuẩn, thường là bàn phím
3) Lệnh input() có chức năng nhập dữ liệu thường từ bàn phím
4) Thông tin cần đưa ra có thể gồm nhiều kiểu dữ liệu khác nhau, cho phép cả biểu thức tính toán
Số phát biểu đúng là', '[{"key":"A","text":"1."},{"key":"B","text":"2."},{"key":"C","text":"3."},{"key":"D","text":"4."}]'::jsonb),
  ('d1d9e3c0-d3dc-4636-a5b6-161604b0a6eb'::uuid, '10-F', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Bộ 500 câu hỏi trắc nghiệm môn tin học lớp 10 (bộ sách kết nối tri ...

Đâu không phải là kiểu dữ liệu cơ bản trong python ?', '[{"key":"A","text":"int."},{"key":"B","text":"float."},{"key":"C","text":"list."},{"key":"D","text":"string."}]'::jsonb),
  ('6a39a70f-fe0b-411c-a045-ac2e3b398263'::uuid, '10-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Bộ 500 câu hỏi trắc nghiệm môn tin học lớp 10 (bộ sách kết nối tri ...

Lệnh nào dùng để nhận biết kiểu dữ liệu của biến trong python?', '[{"key":"A","text":"type()."},{"key":"B","text":"int()."},{"key":"C","text":"size()."},{"key":"D","text":"abs()."}]'::jsonb),
  ('ef6d5290-b91a-4649-af08-dd71899d8279'::uuid, '10-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Bộ 500 câu hỏi trắc nghiệm môn tin học lớp 10 (bộ sách kết nối tri ...

Để nhập giá trị số thực cho biến x bạn An viết câu lệnh như sau:
>>x = input(“Nhập số thực x: ”)
Câu lệnh trên đúng theo yêu cầu đặt ra chưa?', '[{"key":"A","text":"Chương trình chạy đúng."},{"key":"B","text":"Chương trình báo lỗi không chạy."},{"key":"C","text":"Không xác định được lỗi."},{"key":"D","text":"Chương trình vẫn chạy nhưng không đúng yêu cầu đặt ra ."}]'::jsonb),
  ('2d0f880a-6a4b-46a7-a54e-b13c480354f4'::uuid, '10-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Bộ 500 câu hỏi trắc nghiệm môn tin học lớp 10 (bộ sách kết nối tri ...

Viết chương trình nhập vào 4 số và tính tổng của chúng. Các dòng lệnh số mấy bị sai?
a = int(input(“Nhập số a”))
b = float(input(“Nhập số b”))
c = int(input(“Nhập số c”))
d = input(“Nhập số d”)
print(“Tổng là: ”, a+b+c+d)', '[{"key":"A","text":"Dòng 1, 2"},{"key":"B","text":"Dòng 2, 4"},{"key":"C","text":"Dòng 3, 5"},{"key":"D","text":"Dòng 4"}]'::jsonb),
  ('deba9a82-91d5-48da-a9f8-79a4e89733aa'::uuid, '10-F', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Bộ 500 câu hỏi trắc nghiệm môn tin học lớp 10 (bộ sách kết nối tri ...

Phát biểu nào sau đây là sai khi nói về biểu thức lôgic?', '[{"key":"A","text":"Biểu thức lôgic là biểu thức chỉ nhận giá trị True hoặc False."},{"key":"B","text":"Giá trị của biểu thức lôgic thuộc kiểu bool"},{"key":"C","text":"Ngoài hai giá trị True, False biểu thức lôgic nhận giá trị undefined"},{"key":"D","text":"Biểu thức “2 * 3 // 5 == 1” mang giá trị True"}]'::jsonb),
  ('9fd65586-5f06-4a19-ae99-402cb49f4922'::uuid, '10-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Bộ 500 câu hỏi trắc nghiệm môn tin học lớp 10 (bộ sách kết nối tri ...

Biểu diễn nào sau đây là sai trong Python?', '[{"key":"A","text":"b*b>a*c, a*(1-a)+(a-b)>=0, 1/x-x<0."},{"key":"B","text":"(a-b)>c-d, 1//x-y>=2*x, b*b>a*c."},{"key":"C","text":"(a-b)>c-d, (a-b)<>b-a,12*a>5a."},{"key":"D","text":"(a-b)**0.5>x,1/x-y>=2*x,15*a>5."}]'::jsonb),
  ('0255f95c-b9a9-4d9a-a734-cc404c46a784'::uuid, '10-F', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Bộ 500 câu hỏi trắc nghiệm môn tin học lớp 10 (bộ sách kết nối tri ...

Phát biểu nào sau đây bị sai khi nói về lệnh if?', '[{"key":"A","text":"Sau <điều kiện> cần có dấu “:”"},{"key":"B","text":"Khối lệnh tiếp theo không bắt buộc lùi vào 1 tab và thẳng hàng"},{"key":"C","text":"Khi thực hiện lệnh, Python sẽ kiểm tra <điều kiện> nếu đúng thì thực hiện <khối lệnh>, ngược lại thì bỏ qua chuyến sang lệnh tiếp theo."},{"key":"D","text":"Tất cả phát biểu sai."}]'::jsonb),
  ('1f913c3d-7812-4296-a480-a0a9196f10b2'::uuid, '10-F', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Bộ 500 câu hỏi trắc nghiệm môn tin học lớp 10 (bộ sách kết nối tri ...

Biến chạy trong vòng lặp for i in range(<giá trị cuối>) tăng lên mấy đơn vị sau mỗi lần lặp?', '[{"key":"A","text":"1."},{"key":"B","text":"2."},{"key":"C","text":"0."},{"key":"D","text":"Tất cả đều sai."}]'::jsonb),
  ('747b9978-3327-4a83-a9c0-ce0400c59bdb'::uuid, '10-F', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Bộ 500 câu hỏi trắc nghiệm môn tin học lớp 10 (bộ sách kết nối tri ...

Bạn An thực hiện đoạn chương trình sau nhưng chương trình báo lỗi. Theo em, bạn An sai ở dòng thứ mấy:
numbers = [6, 5, 3, 8, 4, 2, 5, 4, 11]
sum == 0
## iterate over the list
for val in numbers:
sum = sum+val
print("The sum is", sum)', '[{"key":"A","text":"4."},{"key":"B","text":"3."},{"key":"C","text":"2."},{"key":"D","text":"5."}]'::jsonb),
  ('417f65c5-3b23-47e0-a558-a37931e81b96'::uuid, '10-F', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Bộ 500 câu hỏi trắc nghiệm môn tin học lớp 10 (bộ sách kết nối tri ...

Đoạn chương trình sau có lỗi tại một dòng lệnh. Theo em, đó là lỗi ở câu lệnh nào:
# program to display student''s marks from record
student_name = ''Soyuj''
marks = {''James'': 90, ''Jules'': 55, ''Arthur'': 77}
for student in marks:
if student == student_name:
print(marks(student))
break
else:
print(''No entry with that name found.'')', '[{"key":"A","text":"Sai kí hiệu chú thích."},{"key":"B","text":"Sai khi khai báo danh sách."},{"key":"C","text":"Sai khi gọi tới phần tử của danh sách."},{"key":"D","text":"Không có lỗi sai ở câu lệnh nào."}]'::jsonb),
  ('41b380ea-be83-420d-a850-468786b44dd2'::uuid, '10-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Bộ 500 câu hỏi trắc nghiệm môn tin học lớp 10 (bộ sách kết nối tri ...

Trong các phát biểu sau, phát biểu nào chưa chính xác?', '[{"key":"A","text":"While là lệnh lặp với số lần không biết trước."},{"key":"B","text":"For là lệnh lặp với số lần xác định trước."},{"key":"C","text":"Khối lệnh lặp while được thực hiện cho đến khi <điều kiện> = False."},{"key":"D","text":"Số lần lặp của lệnh lặp for luôn được xác định bởi vùng giá trị của lệnh range()."}]'::jsonb),
  ('92834544-e712-47a3-abd4-ec54b7d138f4'::uuid, '10-F', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Bộ 500 câu hỏi trắc nghiệm môn tin học lớp 10 (bộ sách kết nối tri ...

Cho đoạn chương trình python sau:
Tong = 0
while Tong < 10:
Tong = Tong + 1
Sau khi đoạn chương trình trên được thực hiện, giá trị của tổng bằng bao nhiêu:', '[{"key":"A","text":"9."},{"key":"B","text":"10."},{"key":"C","text":"11."},{"key":"D","text":"12."}]'::jsonb),
  ('40c4311d-b9cb-4fc8-a948-d069fb676def'::uuid, '10-F', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Bộ 500 câu hỏi trắc nghiệm môn tin học lớp 10 (bộ sách kết nối tri ...

Cho biết kết quả của đoạn chương trình dưới đây:
a = 10
while a < 11: print(a)', '[{"key":"A","text":"Trên màn hình xuất hiện một số 10."},{"key":"B","text":"Trên màn hình xuất hiện 10 chữ a."},{"key":"C","text":"Trên màn hình xuất hiện một số 11."},{"key":"D","text":"Chương trình bị lặp vô tận."}]'::jsonb),
  ('362303c4-17b8-45e1-a7ef-f40bab0630b5'::uuid, '10-F', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Bộ 500 câu hỏi trắc nghiệm môn tin học lớp 10 (bộ sách kết nối tri ...

Vòng lặp while – do kết thúc khi nào?', '[{"key":"A","text":"Khi một số điều kiện cho trước thoả mãn."},{"key":"B","text":"Khi đủ số vòng lặp."},{"key":"C","text":"Khi tìm được output."},{"key":"D","text":"Tất cả các phương án."}]'::jsonb),
  ('238ae416-2065-49be-a066-498d7097c637'::uuid, '10-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Bộ 500 câu hỏi trắc nghiệm môn tin học lớp 10 (bộ sách kết nối tri ...

Cú pháp lệnh lặp với số lần chưa biết trước:', '[{"key":"A","text":"while <điều kiện> to <câu lệnh>."},{"key":"B","text":"while <điều kiện> to <câu lệnh1> do<câu lệnh 2>."},{"key":"C","text":"while <điều kiện> do: <câu lệnh>."},{"key":"D","text":"while <điều kiện>: <câu lệnh>."}]'::jsonb),
  ('4c4afaf4-2adf-4a51-a9ae-a7323acc5530'::uuid, '10-F', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Bộ 500 câu hỏi trắc nghiệm môn tin học lớp 10 (bộ sách kết nối tri ...

Đoạn lệnh sau làm nhiệm vụ gì?
A = []
for x in range(10):
append(int(input()))', '[{"key":"A","text":"Nhập dữ liệu từ bàn phím cho mảng A có 10 phần tử là số nguyên."},{"key":"B","text":"Nhập dữ liệu từ bàn phím cho mảng A có 10 phần tử là số thực."},{"key":"C","text":"Nhập dữ liệu từ bàn phím cho mảng A có 10 phần tử là xâu."},{"key":"D","text":"Không có đáp án đúng."}]'::jsonb),
  ('584c37fb-90db-4339-a2d3-4e54fad3a9b9'::uuid, '10-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Bộ 500 câu hỏi trắc nghiệm môn tin học lớp 10 (bộ sách kết nối tri ...

Chọn phát biểu đúng khi nói về dữ liệu kiểu mảng(List) trong python.', '[{"key":"A","text":"Dữ liệu kiểu mảng là tập hợp các phần tử không có thứ tự và mọi phần tử có cùng một kiểu dữ liệu."},{"key":"B","text":"Dữ liệu kiểu mảng là tập hợp các phần tử có thứ tự và mỗi một phần tử trong mảng có thể có các kiểu dữ liệu khác nhau."},{"key":"C","text":"Dữ liệu kiểu mảng là tập hợp các phần tử có thứ tự và mọi phần tử phải có cùng một kiểu dữ liệu."},{"key":"D","text":"Tất cả ý trên đều sai."}]'::jsonb),
  ('b345af0f-871f-4e5d-ab11-d575afc3a649'::uuid, '10-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Bộ 500 câu hỏi trắc nghiệm môn tin học lớp 10 (bộ sách kết nối tri ...

Cho khai báo mảng sau:
A = list(“3456789”)
Để in giá trị phần tử thứ 2 của mảng một chiều A ra màn hình ta viết:', '[{"key":"A","text":"print(A[2])."},{"key":"B","text":"print(A[1])."},{"key":"C","text":"print(A[3])."},{"key":"D","text":"print(A[0])."}]'::jsonb),
  ('828da988-692d-49e8-a859-2d6a6f5faf3f'::uuid, '10-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Bộ 500 câu hỏi trắc nghiệm môn tin học lớp 10 (bộ sách kết nối tri ...

Phương thức nào sau đây dùng để thêm phần tử vào list trong python?', '[{"key":"A","text":"abs()."},{"key":"B","text":"link()."},{"key":"C","text":"append()."},{"key":"D","text":"add()."}]'::jsonb),
  ('54608dda-d6fe-4d01-a0e2-5b27eaa59589'::uuid, '10-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Bộ 500 câu hỏi trắc nghiệm môn tin học lớp 10 (bộ sách kết nối tri ...

Lệnh nào để duyệt từng phần tử của danh sách?', '[{"key":"A","text":"for."},{"key":"B","text":"while – for."},{"key":"C","text":"for kết hợp với lệnh range()."},{"key":"D","text":"while kết hợp với lệnh range()."}]'::jsonb),
  ('c54b4c9b-8718-4834-a876-5a53800cd27d'::uuid, '10-F', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Bộ 500 câu hỏi trắc nghiệm môn tin học lớp 10 (bộ sách kết nối tri ...

Chương trình sau thực hiện công việc gì?
>>> S = 0
>>> for i in range(len(A)):
if A[i] > 0:
S = S + A[i]
>>> print(S)', '[{"key":"A","text":"Duyệt từng phần tử trong A."},{"key":"B","text":"Tính tổng các phần tử trong A."},{"key":"C","text":"Tính tổng các phần tử không âm trong A."},{"key":"D","text":"Tính tổng các phần tử dương trong A."}]'::jsonb),
  ('dec0bcf5-2f80-43e2-a5e8-404d3185da4c'::uuid, '10-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Bộ 500 câu hỏi trắc nghiệm môn tin học lớp 10 (bộ sách kết nối tri ...

Sau khi thực hiện các câu lệnh sau, mảng A như thế nào?
>>> A = [1, 2, 3, 4, 5]
>>> A. remove(2)
>>> print(A)', '[{"key":"A","text":"[1, 2, 3, 4]."},{"key":"B","text":"[2, 3, 4, 5]."},{"key":"C","text":"[1, 2, 4, 5]."},{"key":"D","text":"[1, 3, 4, 5]."}]'::jsonb),
  ('4262caca-95f7-4f02-a723-68639f73f1bf'::uuid, '10-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Bộ 500 câu hỏi trắc nghiệm môn tin học lớp 10 (bộ sách kết nối tri ...

Phần tử thứ bao nhiêu trong mảng A bị xoá?
>>> A = [10, 20, 3, 30, 20, 30, 20, 6, 3, 2, 8, 9]
>>> A. remove(3)
>>> print(A)', '[{"key":"A","text":"2."},{"key":"B","text":"3."},{"key":"C","text":"8."},{"key":"D","text":"4."}]'::jsonb),
  ('f77ef201-19c7-4cc1-afa0-ab670493c0ca'::uuid, '10-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Bộ 500 câu hỏi trắc nghiệm môn tin học lớp 10 (bộ sách kết nối tri ...

Chọn phát biểu sai trong các phát biểu sau khi nói về câu lệnh insert trong python:', '[{"key":"A","text":"insert(index, value) sẽ chèn giá trị value vào danh sách tại vị trí index và đẩy các phần tử sang phải."},{"key":"B","text":"Nếu chỉ số chèn < 0 thì chèn vào đầu danh sách."},{"key":"C","text":"Phần tử có chỉ số k sẽ được thay thế bởi phần tử thêm vào."},{"key":"D","text":"Nếu chỉ số chèn > len(A) thì chèn vào cuối danh sách."}]'::jsonb),
  ('ee598f77-75a9-4e9e-a043-ca4faf18fd15'::uuid, '10-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Bộ 500 câu hỏi trắc nghiệm môn tin học lớp 10 (bộ sách kết nối tri ...

Trong Python, câu lệnh nào dùng để tính độ dài của xâu s?', '[{"key":"A","text":"len(s)."},{"key":"B","text":"length(s)."},{"key":"C","text":"s.len()."},{"key":"D","text":"s. length()."}]'::jsonb),
  ('61c25ad0-9c54-4ca0-aae9-3715c3f94107'::uuid, '10-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Bộ 500 câu hỏi trắc nghiệm môn tin học lớp 10 (bộ sách kết nối tri ...

Có bao nhiêu xâu kí tự nào hợp lệ?
1) “123_@##”
2) “hoa hau”
3) “346h7g84jd”
4) python
5) “01028475”
6) 123456', '[{"key":"A","text":"5."},{"key":"B","text":"6."},{"key":"C","text":"4."},{"key":"D","text":"3"}]'::jsonb),
  ('848d6437-758f-4102-afbe-4eeead97035c'::uuid, '10-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Bộ 500 câu hỏi trắc nghiệm môn tin học lớp 10 (bộ sách kết nối tri ...

Trong Python, xâu nào chương trình sẽ báo lỗi.', '[{"key":"A","text":"''This is a string in Python''\nmessage = \"This is also a string\"."},{"key":"B","text":"''\"Beautiful is better than ugly.\". Said Tim Peters''"},{"key":"C","text":"Không có xâu bị lỗi."},{"key":"D","text":"''It\\''s also a valid string''"}]'::jsonb),
  ('dc23fc16-376f-4d41-a41c-a83a7e5cb164'::uuid, '10-F', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Bộ 500 câu hỏi trắc nghiệm môn tin học lớp 10 (bộ sách kết nối tri ...

Chương trình sau giải quyết bài toán gì?
n = input("Nhập n")
s = ""
for i in range(n):
if i % 2 == 0:
s. append(i)
print(s)', '[{"key":"A","text":"In ra một chuỗi các số từ 0 tới n."},{"key":"B","text":"Chương trình bị lỗi."},{"key":"C","text":"In ra một chuỗi các số lẻ từ 0 đến n."},{"key":"D","text":"In ra một chuỗi các số chẵn từ 0 đến n – 1."}]'::jsonb),
  ('9c00d065-00d2-47a9-acb4-5f3e5a0631a4'::uuid, '10-F', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Bộ 500 câu hỏi trắc nghiệm môn tin học lớp 10 (bộ sách kết nối tri ...

Chuỗi sau được in ra mấy lần?
s = "abcdefghi"
for i in range(10):
if i % 4 == 0:
print(s)', '[{"key":"A","text":"0."},{"key":"B","text":"1."},{"key":"C","text":"2."},{"key":"D","text":"3."}]'::jsonb),
  ('a17c11ff-9daa-4cdb-a0b1-94a73ba2b4fe'::uuid, '10-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Bộ 500 câu hỏi trắc nghiệm môn tin học lớp 10 (bộ sách kết nối tri ...

Phát biểu nào sau đây là đúng khi nói về các phương thức trong python?', '[{"key":"A","text":"Python có một lệnh đặc biệt dành riêng cho xâu kí tự."},{"key":"B","text":"Cú pháp của lệnh find là: <xâu mẹ>. Find(<xâu con>)."},{"key":"C","text":"Lệnh find sẽ tìm vị trí đầu tiên của xâu con trong xâu mẹ."},{"key":"D","text":"Câu lệnh find có một cú pháp duy nhất."}]'::jsonb),
  ('2d8ca6e5-7b74-4804-ac5d-2375ad68ac3a'::uuid, '10-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Bộ 500 câu hỏi trắc nghiệm môn tin học lớp 10 (bộ sách kết nối tri ...

Điền đáp án đúng vào chỗ chấm (…) hoàn thành phát biểu đúng sau:
“Python có các … để xử lí xâu là … dùng để tách câu thành một danh sách và lệnh join() dùng để … các xâu thành một xâu”.', '[{"key":"A","text":"câu lệnh, split(), nối."},{"key":"B","text":"câu lệnh đặc biệt, split(), tách xâu."},{"key":"C","text":"câu lệnh đặc biệt, copy(), nối danh sách."},{"key":"D","text":"câu lệnh đặc biệt, split(), nối danh sách."}]'::jsonb),
  ('be69bb72-fd1c-4a54-aabc-9bb650af342e'::uuid, '10-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Bộ 500 câu hỏi trắc nghiệm môn tin học lớp 10 (bộ sách kết nối tri ...

Chọn phát biểu sai trong các phát biểu sau:', '[{"key":"A","text":"Lệnh print() thực hiện việc in ra màn hình."},{"key":"B","text":"Lệnh input() thực hiện yêu cầu nhập vào một biểu thức, số hay một xâu bất kì."},{"key":"C","text":"Lệnh type() trả lại kiểu dữ liệu của biểu thức trong ngoặc."},{"key":"D","text":"Lệnh str() chuyển đối tượng đã cho thành chuỗi."}]'::jsonb),
  ('ea0ea542-bfa9-4a69-a7b6-b6d2a908986d'::uuid, '10-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Bộ 500 câu hỏi trắc nghiệm môn tin học lớp 10 (bộ sách kết nối tri ...

Số phát biểu đúng trong số phát biểu sau:
1) Python cung cấp sẵn nhiều hàm thực hiện những công việc khác nhau cho người dùng tuỳ ý sử dụng.
2) Lệnh float() chuyển đối tượng đã cho thành kiểu số thực.
3) Lệnh int trả về số nguyên từ số hoặc chuỗi biểu thức.
4) Trong python, người dùng chỉ được sử dụng các hàm có sẵn được xây dựng.
5) Người dùng có thể xây dựng thêm một số hàm mới.', '[{"key":"A","text":"1."},{"key":"B","text":"2."},{"key":"C","text":"3."},{"key":"D","text":"4."}]'::jsonb),
  ('8e08c889-6a45-47d7-ae85-b6dc6571641d'::uuid, '10-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Bộ 500 câu hỏi trắc nghiệm môn tin học lớp 10 (bộ sách kết nối tri ...

Phát biểu đúng trong các phát biểu sau là:', '[{"key":"A","text":"Lệnh float() trả về số nguyên từ số hoặc chuỗi biểu thức."},{"key":"B","text":"Có ít hàm có sẵn được xây dựng trong python."},{"key":"C","text":"Lệnh bool() chuyển một giá trị sang Boolean."},{"key":"D","text":"Lệnh input() có thể nhập vào một số nguyên mà không cần chuyển đổi kiểu."}]'::jsonb)
) AS v(id, topic_code, question_type, cognitive_level, track, content_md, options)
JOIN public.topics t ON t.code = v.topic_code
ON CONFLICT (id) DO NOTHING;

INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
SELECT v.question_id, v.correct_answer, v.explanation_md
FROM (VALUES
  ('6a6f858a-0ee8-464a-a416-568891b0718e'::uuid, '{"answer":"B"}'::jsonb, 'Xác định đường đi của gói tin đến máy chủ.'),
  ('fac8be01-e50f-4203-af88-db67c2fff22e'::uuid, '{"answer":"C"}'::jsonb, 'Cập nhật không làm thay đổi cấu trúc bảng.'),
  ('fc93669b-f001-42ed-a986-4a0d0997dedd'::uuid, '{"answer":"B"}'::jsonb, 'Khai báo giá trị thuộc tính class của phần tử đó là “Tên_bộ_chọn_lớp”.'),
  ('82dfdd53-9ee9-467e-a576-83ba48d748c3'::uuid, '{"answer":"B"}'::jsonb, 'Hướng dẫn giải Thẻ <meta> được sử dụng trong phần <head> của tài liệu HTML để cung cấp các thông tin như mã hóa ký tự, từ khóa, và thông tin tác giả.'),
  ('4948c36b-ff5b-4a9c-ae91-e56a669c1c3c'::uuid, '{"answer":"B"}'::jsonb, 'Hướng dẫn giải Thẻ <p> dùng để tạo đoạn văn bản trong HTML.'),
  ('e772e737-9099-4c59-adf4-ea9ba44e7ee9'::uuid, '{"answer":"A"}'::jsonb, 'Hướng dẫn giải Các thẻ từ <h1> đến <h6> được sử dụng để định dạng văn bản thành các tiêu đề, với <h1> là tiêu đề lớn nhất và <h6> là tiêu đề nhỏ nhất.'),
  ('c36a3b79-e7bb-48a5-af9c-a7084aabd5dc'::uuid, '{"answer":"C"}'::jsonb, 'Hướng dẫn giải HTML không phân biệt chữ hoa và chữ thường cho tên thẻ, nhưng quy ước chung là viết bằng chữ thường.'),
  ('e3559e1b-667e-49e8-a5eb-4897162de622'::uuid, '{"answer":"C"}'::jsonb, 'Hướng dẫn giải HTML không phân biệt chữ hoa và chữ thường cho tên thẻ, nhưng quy ước chung là viết bằng chữ thường.'),
  ('fec94ae0-ca6c-4590-ab79-c43ed48f9bf7'::uuid, '{"answer":"B"}'::jsonb, 'Hướng dẫn giải Thẻ <title> được sử dụng để đặt tên cho trang web, và tên này thường xuất hiện trên tab của trình duyệt và trong kết quả tìm kiếm. II. Câu trắc nghiệm đúng sai. Thí sinh trả lời từ câu 1 đến câu 2. Trong mỗi ý a), b), c), d) ở mỗi câu, thí sinh chọn đúng hoặc sai'),
  ('fe9807f4-f7f9-4bfa-aa9d-4c75a0fa25f5'::uuid, '{"answer":"A"}'::jsonb, 'Trong quá trình xử lí dữ liệu, máy tính chỉ xử lí từng byte.'),
  ('229b976e-5e7b-4f53-a000-c5d764ccf885'::uuid, '{"answer":"D"}'::jsonb, 'Trong quá trình hoạt động, các máy tính có thể liên kết với nhau thành một mạng và các mạng máy tính tạo ra khả năng thu thập và xử lí thông tin rất tốt, và có thể lưu trữ một lượng lớn thông tin trong một không gian rất hạn chế.'),
  ('1d209ea1-b94d-43aa-a5a5-ffc80198c9ae'::uuid, '{"answer":"D"}'::jsonb, 'Trong ngôn ngữ lập trình Python, giá trị đúng thể hiện bởi số bất kì khác 0.'),
  ('764ea89d-ee36-4189-a594-ae8c53c06959'::uuid, '{"answer":"A"}'::jsonb, 'Số bit cần thiết để biểu diễn được một giây âm thanh được gọi là tốc độ bit.'),
  ('8a33c46b-2752-455f-a009-2c45fa92dd44'::uuid, '{"answer":"B"}'::jsonb, 'Các thiết bị âm thanh số cần có mạch điện tử DAC để tạo lại tín hiệu tương tự từ tín hiệu số để phát ra loa hoặc tai nghe.'),
  ('0e283504-8137-4352-a10d-62f277cde239'::uuid, '{"answer":"D"}'::jsonb, 'Bộ định tuyến (Router) có thể có vô số cổng mạng tùy vào ý định lắp.'),
  ('b5c44086-00b3-49ce-aa87-f23c9f1e0485'::uuid, '{"answer":"C"}'::jsonb, 'Điện thoại thông minh được kết nối internet qua dịch vụ 3G, 4G, 5G hoặc kết nối gián tiếp qua wifi.'),
  ('2a188bed-df9e-4f47-af71-6dd505ead273'::uuid, '{"answer":"C"}'::jsonb, 'Theo phạm vi địa lí, mạng máy tính chia thành 2 loại: LAN, WAN.'),
  ('b2459b53-de9f-4fd4-adf9-ee64f37deab4'::uuid, '{"answer":"A"}'::jsonb, 'Mạng cục bộ viết tắt là LAN.'),
  ('d5a0ec1e-878e-4df9-ab01-80bba53c4ced'::uuid, '{"answer":"B"}'::jsonb, 'Mạng LAN có phạm vi địa lí bé hơn mạng WAN.'),
  ('e7b9d946-2919-427c-aa58-7b48c1c5b7b9'::uuid, '{"answer":"C"}'::jsonb, 'Các LAN có thể kết nối với nhau thông qua thiết bị Router.'),
  ('1125ab8a-ea71-4f95-a43b-c6e5523e7052'::uuid, '{"answer":"C"}'::jsonb, '3 đáp án A, B, D đều sai.'),
  ('66421bbe-ce0a-4ba4-ae16-cd6a31e8edc5'::uuid, '{"answer":"D"}'::jsonb, 'Việc chia sẻ tài nguyên mạng theo nhu cầu qua internet miễn phí hoặc trả phí theo hạn mức sử dụng được gọi là dịch vụ điện toán đám mây.'),
  ('3f9650ad-e121-4654-aefc-56663123ead5'::uuid, '{"answer":"D"}'::jsonb, 'Đăng tải tất cả thông tin cá nhân lên mạng cho mọi người cùng biết là biện pháp bảo vệ thông tin cá nhân không đúng khi truy cập mạng.'),
  ('68d58da9-b43a-4688-adf3-6cac3b478fb1'::uuid, '{"answer":"D"}'::jsonb, 'Biện pháp nào phòng chống hành vi bắt nạt trên mạng là: - Không kết bạn dễ dãi trên mạng. - Không trả lời thư từ với kẻ bắt nạt trên diễn đàn. - Chia sẻ với bố mẹ, thầy cô.'),
  ('19f64682-1f84-4a34-a34b-a4c79b000b66'::uuid, '{"answer":"D"}'::jsonb, 'Đưa thông tin sai lệch lên mạng, gửi thư rác, tin rác, vi phạm bản quyền khi sử dụng dữ liệu đều là các hành vi xấu giao tiếp trên mạng.'),
  ('03897ae0-ac7b-4dfa-aed5-8c36a7d8855b'::uuid, '{"answer":"A"}'::jsonb, 'Quyền tác giả là quyền của tổ chức, cá nhân đối với tác phẩm mình sáng tạo ra hoặc sở hữu.'),
  ('c574a48e-2517-46c1-a0d1-03da04bc1f13'::uuid, '{"answer":"C"}'::jsonb, 'Ngày 25 tháng 6 năm 2019, Quốc hội Việt Nam ban hành Luật Sở hữu trí tuệ quy định quyền tác giả đối với tác phẩm.'),
  ('e91dd63e-34b3-4ef7-aae4-f1284a6c0c3a'::uuid, '{"answer":"D"}'::jsonb, '3 hoạt động trên đều là hành vi vi phạm bản quyền.'),
  ('c4abf3c9-8396-4cdf-a254-ea10d70990dc'::uuid, '{"answer":"C"}'::jsonb, 'Ngôn ngữ Python được thiết kế bởi một lập trình viên người Hà Lan Guido van Rossum.'),
  ('b0ffda73-a8d3-4afc-a2a7-e0ccb1a166d6'::uuid, '{"answer":"D"}'::jsonb, 'Ngôn ngữ Python được phát triển bởi Guido van Rossum và ra mắt lần đầu vào năm 1991.'),
  ('c93b0735-a578-4b99-a110-800f2b6daab1'::uuid, '{"answer":"B"}'::jsonb, 'Assembly là hợp ngữ.'),
  ('dd12ffdc-baa2-474f-aece-b89bb767fa13'::uuid, '{"answer":"A"}'::jsonb, 'Thứ tự ưu tiên là: /, +. Do đó, biểu thức trên, khi đơn giản hóa cho kết quả là 4 + 3 = 7. Do đó kết quả là 7'),
  ('42a5afd5-b67d-4cfd-a8d6-2a3a51da91ff'::uuid, '{"answer":"D"}'::jsonb, 'Để kết thúc một phiên làm việc trong python, ta có thể nháy dấu x góc bên phải màn hình, gõ câu lệnh quit() rồi ấn Enter hoặc sử dụng câu lệnh Exit.'),
  ('bd251dce-414b-4797-a24a-628a124c1284'::uuid, '{"answer":"A"}'::jsonb, '1 + 2 + 3 + 4 = 10'),
  ('08ce4c25-1586-40d0-ad38-a1bb24cc3262'::uuid, '{"answer":"C"}'::jsonb, 'Python có các câu lệnh gần với ngôn ngữ tự nhiên, phổ biến trong nghiên cứu và giáo dục.'),
  ('54214cda-c27e-4124-ae72-bdc5292937b3'::uuid, '{"answer":"C"}'::jsonb, 'Môi trường lập trình Python có hai chế độ: - Chế độ gõ lệnh trực tiếp thường được dùng để tính toán và kiểm tra nhanh các lệnh. - Chế độ soạn thảo dùng để viết các chương trình có nhiều dòng lệnh.'),
  ('1bfc4802-ba28-4c0c-af50-90757863c9b9'::uuid, '{"answer":"D"}'::jsonb, 'Từ khoá là các từ đặc biệt tham gia vào cấu trúc của ngôn ngữ lập trình như if, else, none, True, and, def,…'),
  ('da9e363e-a428-4ce2-a4d8-651c92e3aed6'::uuid, '{"answer":"A"}'::jsonb, 'Tên biến chỉ gồm các chữ cái tiếng Anh, các chữ số từ 0 đến 9 và kí tự gạch dưới “_”, không bắt đầu bằng chữ số.'),
  ('8784bbe7-4aca-4956-a675-a5877af4bf1c'::uuid, '{"answer":"B"}'::jsonb, 'Người lập trình phải tuân theo quy tắc đặt tên của ngôn ngữ Python, và không được phép đặt tên biến hay các định danh trùng với từ khoá'),
  ('c18aeae2-66cf-4d05-a3bb-db25575fb954'::uuid, '{"answer":"A"}'::jsonb, 'Tên biến không được bắt đầu bằng chữ số'),
  ('6a6635f5-13c2-4fd8-a11e-559697a7003a'::uuid, '{"answer":"D"}'::jsonb, 'Cú pháp lệnh gán <biến> = <giá trị> a + b = 100 là biểu thức không phải lệnh gán'),
  ('59acdc34-186e-4f05-add4-2cdc5a49e461'::uuid, '{"answer":"D"}'::jsonb, 'Tên biến chỉ gồm các chữ cái tiếng Anh, các chữ số từ 0 đến 9 và kí tự gạch dưới “_”, không bắt đầu bằng chữ số'),
  ('36e495dc-3670-4a7b-ac3f-7021cd7da27d'::uuid, '{"answer":"A"}'::jsonb, 'Sử dụng print() để đưa dữ liệu ra màn hình'),
  ('13996bb0-ef36-474f-ac87-bf5fbf26dbe5'::uuid, '{"answer":"B"}'::jsonb, 'Thủ tục input() đưa dữ liệu vào'),
  ('6f6f9889-caf4-4e18-a95a-797eaef11d5a'::uuid, '{"answer":"A"}'::jsonb, 'Có nhiều thiết bị chuẩn trong đó có bàn phím'),
  ('5cce6486-425b-4903-a073-2f4068995568'::uuid, '{"answer":"B"}'::jsonb, 'Các phát biểu đúng 3, 4'),
  ('d1d9e3c0-d3dc-4636-a5b6-161604b0a6eb'::uuid, '{"answer":"C"}'::jsonb, 'Các kiểu dữ liệu cơ bản trong python như int, string, float, double,…'),
  ('6a39a70f-fe0b-411c-a045-ac2e3b398263'::uuid, '{"answer":"A"}'::jsonb, 'Lệnh type() dùng để nhận biết kiểu dữ liệu của biến trong python'),
  ('ef6d5290-b91a-4649-af08-dd71899d8279'::uuid, '{"answer":"D"}'::jsonb, 'Về cú pháp câu lệnh đúng nhưng nếu cần nhập số thực thì cần dùng lệnh float() để chuyển sang kiểu số thực'),
  ('2d0f880a-6a4b-46a7-a54e-b13c480354f4'::uuid, '{"answer":"D"}'::jsonb, 'Nếu cần nhập số thì cần dùng lệnh float(), int(),… để chuyển sang kiểu số thực, nguyên,…'),
  ('deba9a82-91d5-48da-a9f8-79a4e89733aa'::uuid, '{"answer":"C"}'::jsonb, 'Biểu thức lôgic chỉ nhận giá trị True hoặc False, không nhận giá trị undefined'),
  ('9fd65586-5f06-4a19-ae99-402cb49f4922'::uuid, '{"answer":"C"}'::jsonb, 'Trong biểu thức lôgic không có biểu diễn <> và thiếu dấu sao ở 5a'),
  ('0255f95c-b9a9-4d9a-a734-cc404c46a784'::uuid, '{"answer":"B"}'::jsonb, 'Khối lệnh tiếp theo bắt buộc lùi vào 1 tab và thẳng hàng. Nếu không chương trình sẽ thông báo lỗi.'),
  ('1f913c3d-7812-4296-a480-a0a9196f10b2'::uuid, '{"answer":"A"}'::jsonb, 'Sau mỗi lần lặp biến chạy sẽ tăng thêm 1 đơn vị.'),
  ('747b9978-3327-4a83-a9c0-ce0400c59bdb'::uuid, '{"answer":"C"}'::jsonb, 'Khởi tạo giá trị cho biến s = 0 , s == 0 là biểu thức điều kiện.'),
  ('417f65c5-3b23-47e0-a558-a37931e81b96'::uuid, '{"answer":"C"}'::jsonb, 'Sửa câu lệnh print(marks(student)) thành print(marks[student]), sử dụng dấu ngoặc vuông khi gọi tới từng phần tử của danh sách.'),
  ('41b380ea-be83-420d-a850-468786b44dd2'::uuid, '{"answer":"D"}'::jsonb, 'Số lần lặp của lệnh lặp for thường được xác định bởi vùng giá trị của lệnh range().'),
  ('92834544-e712-47a3-abd4-ec54b7d138f4'::uuid, '{"answer":"B"}'::jsonb, 'Giá trị của Tong tăng từ 1 tới 10.'),
  ('40c4311d-b9cb-4fc8-a948-d069fb676def'::uuid, '{"answer":"D"}'::jsonb, 'Vì a = 10 luôn nhỏ hơn 11 nên chương trình bị lặp vô hạn.'),
  ('362303c4-17b8-45e1-a7ef-f40bab0630b5'::uuid, '{"answer":"A"}'::jsonb, 'Vòng lặp while – do là vòng lặp chưa biết số lần lặp nên chỉ kết thúc khi một số điều kiện cho trước thoả mãn.'),
  ('238ae416-2065-49be-a066-498d7097c637'::uuid, '{"answer":"D"}'::jsonb, 'Cấu trúc vòng lặp while: while <điều kiện>: <câu lệnh>'),
  ('4c4afaf4-2adf-4a51-a9ae-a7323acc5530'::uuid, '{"answer":"A"}'::jsonb, 'Hàm append() thêm phần tử vào cuối danh sách và hàm int(input()) chuyển kiểu dữ liệu nhập vào sang kiểu số nguyên.'),
  ('584c37fb-90db-4339-a2d3-4e54fad3a9b9'::uuid, '{"answer":"B"}'::jsonb, 'List là kiểu dữ liệu mảng trong python và các phần tử của danh sách có thể có các kiểu dữ liệu khác nhau.'),
  ('b345af0f-871f-4e5d-ab11-d575afc3a649'::uuid, '{"answer":"B"}'::jsonb, 'Trong mảng, các phần tử đánh số thứ tự từ 0 nên phần tử thứ hai trong mảng có chỉ số là 1.'),
  ('828da988-692d-49e8-a859-2d6a6f5faf3f'::uuid, '{"answer":"C"}'::jsonb, 'Phương thức append() thêm phần tử vào cuối danh sách.'),
  ('54608dda-d6fe-4d01-a0e2-5b27eaa59589'::uuid, '{"answer":"C"}'::jsonb, 'Có thể duyệt lần lượt các phần tử của danh sách bằng lệnh for kết hợp với vùng giá trị của lệnh range().'),
  ('c54b4c9b-8718-4834-a876-5a53800cd27d'::uuid, '{"answer":"D"}'::jsonb, 'Ở mỗi lần lặp nếu giá trị của phần tử A > 0 thì tổng sum cộng thêm phần tử đó. Kết quả cuối cùng sẽ ra được tổng các phần tử dương trong A.'),
  ('dec0bcf5-2f80-43e2-a5e8-404d3185da4c'::uuid, '{"answer":"D"}'::jsonb, 'Remove xoá phần tử có giá trị 2 đầu tiên trong mảng.'),
  ('4262caca-95f7-4f02-a723-68639f73f1bf'::uuid, '{"answer":"B"}'::jsonb, 'Remove xoá phần tử có giá trị 3 đầu tiên trong mảng. Phần tử đó nằm ở vị trí thứ 3.'),
  ('f77ef201-19c7-4cc1-afa0-ab670493c0ca'::uuid, '{"answer":"C"}'::jsonb, 'insert(index, value) sẽ chèn giá trị value vào danh sách tại vị trí index và đẩy các phần tử sang phải. ⇒ Phát biểu C sai.'),
  ('ee598f77-75a9-4e9e-a043-ca4faf18fd15'::uuid, '{"answer":"A"}'::jsonb, 'Lệnh len() tính độ dài của xâu kí tự với cấu trúc len(list).'),
  ('61c25ad0-9c54-4ca0-aae9-3715c3f94107'::uuid, '{"answer":"C"}'::jsonb, 'Các xâu hợp lệ: 1, 2, 3, 5 Xâu kí tự trong Python là dãy các kí tự Unicode và được đặt trong cặp dấu nháy đơn hoặc nháy kép.'),
  ('848d6437-758f-4102-afbe-4eeead97035c'::uuid, '{"answer":"C"}'::jsonb, 'Cả ba xâu đều đúng, có thể sử dụng “” trong ‘’ hoặc sử dụng kí hiệu “\” trong xâu.'),
  ('dc23fc16-376f-4d41-a41c-a83a7e5cb164'::uuid, '{"answer":"B"}'::jsonb, 'Do i có kiểu số nguyên nên không thể thêm vào chuỗi s được.'),
  ('9c00d065-00d2-47a9-acb4-5f3e5a0631a4'::uuid, '{"answer":"D"}'::jsonb, 'In ra 3 lần chuỗi s tương ứng với biến i bằng 0, 4, 8.'),
  ('a17c11ff-9daa-4cdb-a0b1-94a73ba2b4fe'::uuid, '{"answer":"C"}'::jsonb, 'Lệnh find sẽ tìm vị trí đầu tiên của xâu con trong xâu mẹ. Python có một số lệnh đặc biệt dành riêng cho xâu kí tự. Cú pháp của lệnh find là: <xâu mẹ>. find(<xâu con>). Câu lệnh find có nhiều hơn 1 cú pháp.'),
  ('2d8ca6e5-7b74-4804-ac5d-2375ad68ac3a'::uuid, '{"answer":"D"}'::jsonb, 'Python có các câu lệnh đặc biệt để xử lí xâu là split() dùng để tách câu thành một danh sách và lệnh join() dùng để nối danh sách các xâu thành một xâu.'),
  ('be69bb72-fd1c-4a54-aabc-9bb650af342e'::uuid, '{"answer":"B"}'::jsonb, 'Lệnh input() thực hiện yêu cầu nhập vào một xâu bất kì.'),
  ('ea0ea542-bfa9-4a69-a7b6-b6d2a908986d'::uuid, '{"answer":"D"}'::jsonb, 'Các phát biểu đúng: 1, 2, 3, 5. 4) Vì người dùng có thể xây dụng thêm một số hàm mới.'),
  ('8e08c889-6a45-47d7-ae85-b6dc6571641d'::uuid, '{"answer":"C"}'::jsonb, 'Lệnh bool() chuyển một giá trị sang Boolean.')
) AS v(question_id, correct_answer, explanation_md)
JOIN public.questions q ON q.id = v.question_id
ON CONFLICT (question_id) DO NOTHING;

-- Batch 2 (80 câu)
INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
SELECT v.id, t.id, NULL, v.question_type, v.cognitive_level, v.track, v.content_md, v.options, false, true, false
FROM (VALUES
  ('5f4adea4-8176-4e4f-af51-425660fa9dbd'::uuid, '10-F', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Bộ 500 câu hỏi trắc nghiệm môn tin học lớp 10 (bộ sách kết nối tri ...

Hàm sau có chức năng gì?
def sum(a, b):
print("sum = " + str(a + b))', '[{"key":"A","text":"Trả về tổng của hai số a và b được truyền vào."},{"key":"B","text":"Trả về hai giá trị a và b."},{"key":"C","text":"Tính tổng hai số a và b."},{"key":"D","text":"Tính tổng hai số a và b và hiển thị ra màn hình."}]'::jsonb),
  ('962294ad-e9be-437c-a6a0-d868286015dc'::uuid, '10-F', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Bộ 500 câu hỏi trắc nghiệm môn tin học lớp 10 (bộ sách kết nối tri ...

Chương trình sau ra kết quả bao nhiêu?
def get_sum(num):
tmp = 0
for i in num:
tmp += i
return tmp
result = get_sum(1, 2, 3, 4, 5)
print(result)', '[{"key":"A","text":"12."},{"key":"B","text":"13."},{"key":"C","text":"14."},{"key":"D","text":"15."}]'::jsonb),
  ('32e59336-2a98-4def-af28-92ff7c498294'::uuid, '10-F', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Bộ 500 câu hỏi trắc nghiệm môn tin học lớp 10 (bộ sách kết nối tri ...

Chương trình sau bị lỗi ở dòng lệnh thứ bao nhiêu?
def add(a, b)
sum = a + b
return sum
x = int(input("Nhập số thứ nhất:"))
y = int(input("Nhập số thứ hai:"))
tong = add(x, y)
print("Tổng là: " + str(tong))', '[{"key":"A","text":"1."},{"key":"B","text":"2."},{"key":"C","text":"3."},{"key":"D","text":"4."}]'::jsonb),
  ('05fda334-eddc-4af4-a79d-e6375956b9fe'::uuid, '10-F', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Bộ 500 câu hỏi trắc nghiệm môn tin học lớp 10 (bộ sách kết nối tri ...

Chương trình sau hiển thị kết quả như thế nào?
def ham():
print(country)
ham("Sweden")
ham("India")
ham("Brazil")', '[{"key":"A","text":"Sweden, India, Brazil."},{"key":"B","text":"Sweden, Brazil, India."},{"key":"C","text":"Sweden, Brazil."},{"key":"D","text":"Chương trình bị lỗi."}]'::jsonb),
  ('a59834e7-d318-4d30-a7ec-5a4a9699ed99'::uuid, '10-F', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Bộ 500 câu hỏi trắc nghiệm môn tin học lớp 10 (bộ sách kết nối tri ...

Hoàn thành chương trình tính tổng một mảng sau:
n = (…)(input())
lst = []
for i in range(n):
lst.append(int(input()))
answer = (…)
for v in lst:
answer *= v
print(answer)', '[{"key":"A","text":"float, 1."},{"key":"B","text":"int, 0."},{"key":"C","text":"int, 1."},{"key":"D","text":"float, 0."}]'::jsonb),
  ('4d9c2f78-a481-4665-a1c4-cea3b42ea3af'::uuid, '10-F', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Bộ 500 câu hỏi trắc nghiệm môn tin học lớp 10 (bộ sách kết nối tri ...

Hoàn thành chương trình kiểm tra một số có là số nguyên tố không:
def prime(n):
c = 0
k = 1
while(k<n):
if n%k == 0:
c = c + 1
k = k+ 1
if c == 1:
return (…)
else:
return (…)', '[{"key":"A","text":"True, False."},{"key":"B","text":"True, True."},{"key":"C","text":"False, False."},{"key":"D","text":"False, True."}]'::jsonb),
  ('433fccef-4172-4a26-adc7-c46861a58923'::uuid, '10-F', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Bộ 500 câu hỏi trắc nghiệm môn tin học lớp 10 (bộ sách kết nối tri ...

Chương trình sau bị lỗi ở dòng thứ bao nhiêu ?
def tinh(a, b):
if(b != 0):
return a // b
s = tinh(1, m)
print(s)', '[{"key":"A","text":"2."},{"key":"B","text":"3."},{"key":"C","text":"4."},{"key":"D","text":"5."}]'::jsonb),
  ('b3b6d801-34b5-46c8-aa4b-4bd9a986bf76'::uuid, '10-F', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Bộ 500 câu hỏi trắc nghiệm môn tin học lớp 10 (bộ sách kết nối tri ...

Hoàn thiện chương trình sau:
def USCLN_2(a, b):
r = a % b
while r != 0:
a = b
b = r
r = a % b
return (…)', '[{"key":"A","text":"a."},{"key":"B","text":"b."},{"key":"C","text":"r."},{"key":"D","text":"Chương trình bị lỗi."}]'::jsonb),
  ('f8cca418-6bda-414c-a54f-890ab46848f3'::uuid, '10-F', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Bộ 500 câu hỏi trắc nghiệm môn tin học lớp 10 (bộ sách kết nối tri ...

Hoàn thiện chương trình tìm UCLN của hai số?
def USCLN_1(a, b):
if (…):
return a
return USCLN_1(b, a % b)
a = input(''Nhap vao so nguyen duong a = '')
b = int(input(''Nhao vao so nguyen duong b = ''))
print(USCLN_1(a, b))', '[{"key":"A","text":"a > c."},{"key":"B","text":"a > b."},{"key":"C","text":"a == 1."},{"key":"D","text":"b == 0."}]'::jsonb),
  ('231050c1-bdbc-4c10-a975-068656c3a7cc'::uuid, '10-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Bộ 500 câu hỏi trắc nghiệm môn tin học lớp 10 (bộ sách kết nối tri ...

Hoàn thiện (…) trong phát biểu sau:
“Trong Python tất cả các biến khai báo bên trong hàm đều có tính …, không có hiệu lực ở bên … hàm”.', '[{"key":"A","text":"địa phương, trong."},{"key":"B","text":"cục bộ, ngoài."},{"key":"C","text":"địa phương, ngoài."},{"key":"D","text":"toàn cục, ngoài."}]'::jsonb),
  ('f129d741-a396-48cd-a6a3-ac80cf27df3f'::uuid, '10-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Bộ 500 câu hỏi trắc nghiệm môn tin học lớp 10 (bộ sách kết nối tri ...

Số phát biểu đúng trong các phát biểu sau là:
1) Tất cả các biến bên trong hàm đều có tính cục bộ.
2) Tất cả các biến bên trong hàm chỉ có tính cục bộ.
3) Biến cục bộ trong hàm nếu gọi bên ngoài hàm sẽ bị lỗi.', '[{"key":"A","text":"1."},{"key":"B","text":"2."},{"key":"C","text":"3."},{"key":"D","text":"0."}]'::jsonb),
  ('af6e0d75-6021-43a9-ad25-f7ceba6c8bf9'::uuid, '10-F', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Bộ 500 câu hỏi trắc nghiệm môn tin học lớp 10 (bộ sách kết nối tri ...

Kết quả của chương trình sau là bao nhiêu?
>>>def f(a,b):
return a + b + N
>>> N = 5
>>>f(3, 3)', '[{"key":"A","text":"5."},{"key":"B","text":"6."},{"key":"C","text":"11."},{"key":"D","text":"Chương trình bị lỗi."}]'::jsonb),
  ('5f3b654b-9e66-4e98-a606-70567e6b3d41'::uuid, '10-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Bộ 500 câu hỏi trắc nghiệm môn tin học lớp 10 (bộ sách kết nối tri ...

Nếu muốn biến bên ngoài vẫn có tác dụng bên trong hàm thì cần khai báo lại biến này bên trong hàm với từ khoá nào', '[{"key":"A","text":"global."},{"key":"B","text":"def."},{"key":"C","text":"Không thể thực hiện"},{"key":"D","text":"all."}]'::jsonb),
  ('e3f63808-811e-4249-a5b5-8ef46eb421e8'::uuid, '10-F', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Bộ 500 câu hỏi trắc nghiệm môn tin học lớp 10 (bộ sách kết nối tri ...

Chương trình sau bị lỗi ở dòng lệnh thứ bao nhiêu?
def msg():
a=10
print("Gia tri cua a la",a)
return msg()
print a', '[{"key":"A","text":"4."},{"key":"B","text":"5."},{"key":"C","text":"3."},{"key":"D","text":"Không có lỗi."}]'::jsonb),
  ('2dce4ad5-0be1-40ea-a681-cf874aca71c8'::uuid, '10-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Bộ 500 câu hỏi trắc nghiệm môn tin học lớp 10 (bộ sách kết nối tri ...

Số phát biểu đúng trong cac phát biểu sau là:
1) Chương trình chạy khi lỗi lôgic xảy ra
2) Khi có lỗi sai cấu trúc ngôn ngữ, chương trình vẫn chạy.
3) Khi có lỗi ngoại lệ, chương trình dừng và thông báo lỗi.
4) Mã lỗi ngoại lệ trả lại gọi là mã lỗi ngoại lệ.', '[{"key":"A","text":"2."},{"key":"B","text":"3."},{"key":"C","text":"4."},{"key":"D","text":"1."}]'::jsonb),
  ('5ceebe25-a224-41cf-ae3a-571b4e0e071e'::uuid, '10-F', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Bộ 500 câu hỏi trắc nghiệm môn tin học lớp 10 (bộ sách kết nối tri ...

Chương trình sau thông báo lỗi gì?
for i in range(10) print(i)', '[{"key":"A","text":"Type Error."},{"key":"B","text":"NameError."},{"key":"C","text":"SyntaxError."},{"key":"D","text":"ValueError."}]'::jsonb),
  ('f7968379-3cd0-4fe4-aca1-eeee2526a212'::uuid, '10-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Bộ 500 câu hỏi trắc nghiệm môn tin học lớp 10 (bộ sách kết nối tri ...

Mã lỗi ngoại lệ của lệnh sau là float(“2 + 3”)', '[{"key":"A","text":"IndexError."},{"key":"B","text":"TypeError."},{"key":"C","text":"ValueError."},{"key":"D","text":"SyntaxError."}]'::jsonb),
  ('5520d971-ff0e-42d0-a43c-5d085da09f85'::uuid, '10-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Bộ 500 câu hỏi trắc nghiệm môn tin học lớp 10 (bộ sách kết nối tri ...

Mã lỗi nào được đưa ra khi lệnh thực hiện phép chia cho giá trị 0', '[{"key":"A","text":"ZeroDivisionError."},{"key":"B","text":"TypeError."},{"key":"C","text":"ValueError."},{"key":"D","text":"SyntaxError."}]'::jsonb),
  ('d051aae8-c211-4ca2-a489-361a2f9c72d3'::uuid, '10-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Bộ 500 câu hỏi trắc nghiệm môn tin học lớp 10 (bộ sách kết nối tri ...

Khi dòng lệnh thụt vào không thẳng hàng chương trình đưa ra mã lỗi ngoại lệ nào?', '[{"key":"A","text":"ZeroDivisionError."},{"key":"B","text":"TypeError."},{"key":"C","text":"IndentationError."},{"key":"D","text":"SyntaxError."}]'::jsonb),
  ('2d40e421-dacc-41a5-af2e-78c6d5d4bed2'::uuid, '10-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Bộ 500 câu hỏi trắc nghiệm môn tin học lớp 10 (bộ sách kết nối tri ...

Mã lỗi ngoại lệ của lệnh sau là
s = “12” + 12', '[{"key":"A","text":"ZeroDivisionError."},{"key":"B","text":"TypeError."},{"key":"C","text":"IndentationError."},{"key":"D","text":"SyntaxError."}]'::jsonb),
  ('62595e0d-fbb5-4109-a8aa-f4884a51cd54'::uuid, '10-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Bộ 500 câu hỏi trắc nghiệm môn tin học lớp 10 (bộ sách kết nối tri ...

Mã lỗi nào được đưa ra khi lệnh gọi một hàm nhưng không có hàm đó', '[{"key":"A","text":"ZeroDivisionError."},{"key":"B","text":"TypeError."},{"key":"C","text":"IndentationError."},{"key":"D","text":"NameError."}]'::jsonb),
  ('eb70225c-19c8-433b-afdd-eda00158b2d6'::uuid, '10-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Bộ 500 câu hỏi trắc nghiệm môn tin học lớp 10 (bộ sách kết nối tri ...

Dòng lệnh sau bị lỗi gì?
>> >A = [1, 2]
>>>A[0.5]', '[{"key":"A","text":"Lỗi lôgic."},{"key":"B","text":"Lỗi ngoại lệ."},{"key":"C","text":"Lỗi cú pháp."},{"key":"D","text":"Không có lỗi."}]'::jsonb),
  ('ce52c85f-cad7-425c-ad4d-d3e6e0137f47'::uuid, '11-F-CS', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'cs'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Bộ 500 câu hỏi trắc nghiệm môn tin học lớp 10 (bộ sách kết nối tri ...

Hoàn thành phát biểu sau: “Có rất nhiều công cụ và phương pháp khác nhau để kiểm thử chương trình. Các công cụ có mục đích … của chương trình và …, … các lỗi phát sinh trong tương lai”', '[{"key":"A","text":"Tìm ra lỗi, phòng ngừa, ngăn chặn."},{"key":"B","text":"Tìm ra lỗi, phòng ngừa, xử lí."},{"key":"C","text":"Phòng ngừa, ngăn chặn, xử lí lỗi."},{"key":"D","text":"Xử lí lỗi, phòng ngừa, ngăn chặn."}]'::jsonb),
  ('098072d9-6eba-48bf-a90e-21f70f16380c'::uuid, '11-F-CS', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'cs'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Bộ 500 câu hỏi trắc nghiệm môn tin học lớp 10 (bộ sách kết nối tri ...

Đâu không là công cụ để kiểm thử chương trình?', '[{"key":"A","text":"Công cụ in biến trung gian."},{"key":"B","text":"Công cụ sinh các bộ dữ liệu test."},{"key":"C","text":"Công cụ thống kê dữ liệu"},{"key":"D","text":"Công cụ điểm dừng trong phần mềm soạn thảo lập trình."}]'::jsonb),
  ('13cfd425-366b-46cc-a4c5-89d7d80e278a'::uuid, '11-F-CS', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'cs'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Bộ 500 câu hỏi trắc nghiệm môn tin học lớp 10 (bộ sách kết nối tri ...

Trong các phát biểu sau, phát biểu nào chưa chính xác về kiểm thử chương trình?', '[{"key":"A","text":"Hiện nay, có ít phương pháp và công cụ khác nhau để kiểm thử chương trình."},{"key":"B","text":"Chương trình cần được thử với một số bộ dữ liệu test gồm đầu vào tiêu biểu và kết quả đầu ra biết trước."},{"key":"C","text":"Các bộ test phụ thuộc vào các tiêu chí khác nhau."},{"key":"D","text":"Các bộ test dữ liệu nên có nhiều bộ test ngẫu nhiên,..."}]'::jsonb),
  ('5c703d62-0d6d-42d5-aa88-65ee5a9dd43c'::uuid, '11-F-CS', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'cs'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Bộ 500 câu hỏi trắc nghiệm môn tin học lớp 10 (bộ sách kết nối tri ...

Phát biểu nào sau đây đúng nhất khi nói về các bộ dữ liệu test khi kiểm thử chương trình?', '[{"key":"A","text":"Các bộ test có thể có đầu vào theo các tiêu chí khác nhau."},{"key":"B","text":"Các bộ test có đầu vào theo một số tiêu chí nhất định."},{"key":"C","text":"Các bộ test có thể có đầu vào theo các tiêu chí khác nhau như độ lớn, tính đa dạng của dữ liệu."},{"key":"D","text":"Các bộ test có đầu vào phải theo các tiêu chí về độ lớn, tính đa dạng của dữ liệu."}]'::jsonb),
  ('e2bd442c-fef3-4a9e-a800-a63bd0d30a7d'::uuid, '10-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Bộ 500 câu hỏi trắc nghiệm môn tin học lớp 10 (bộ sách kết nối tri ...

Số phát biểu đúng trong các phát biểu sau:
1) Cần chú ý nên có nhiều bộ test khi test các bộ dữ liệu.
2) Việc sinh ngẫu nhiên dữ liệu đầu vào trong miền xác định của chương trình làm tăng khả năng tìm lỗi.
3) Thực tế cho thấy ít khi phát sinh lỗi tại các vùng biên hoặc lân cận biên.
4) Không thể sử dụng các lệnh print() để in ra các biến trung gian.', '[{"key":"A","text":"2."},{"key":"B","text":"3."},{"key":"C","text":"1."},{"key":"D","text":"4."}]'::jsonb),
  ('d043c827-6f01-45f9-ac44-c6ca60d3c3eb'::uuid, '10-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Bộ 500 câu hỏi trắc nghiệm môn tin học lớp 10 (bộ sách kết nối tri ...

Chương trình chạy phát sinh lỗi ngoại lệ ZeroDivision, nên xử lí như thế nào?', '[{"key":"A","text":"Kiểm tra lại giá trị số chia."},{"key":"B","text":"Kiểm tra lại chỉ số trong mảng."},{"key":"C","text":"Kiểm tra giá trị của số bị chia."},{"key":"D","text":"Kiểm tra kiểu dữ liệu nhập vào."}]'::jsonb),
  ('86ce3045-55b0-471d-a56e-83776acc3878'::uuid, '10-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Bộ 500 câu hỏi trắc nghiệm môn tin học lớp 10 (bộ sách kết nối tri ...

Chương trình sau phát sinh lỗi gì?
>>> 1 / 0
0.5
>>> 2 ** 3
8', '[{"key":"A","text":"NameError."},{"key":"B","text":"TypeError."},{"key":"C","text":"ZeroDivisionError."},{"key":"D","text":"Syntax Error."}]'::jsonb),
  ('efd2bf31-f84c-41fa-a971-6ac0a7690e3e'::uuid, '10-F', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Bộ 500 câu hỏi trắc nghiệm môn tin học lớp 10 (bộ sách kết nối tri ...

Chương trình sau có lỗi ở dòng lệnh nào?
n = int(input("Nhập số tự nhiên n: "))
s = ""
for i in range(10):
s = s + i', '[{"key":"A","text":"1."},{"key":"B","text":"2."},{"key":"C","text":"3."},{"key":"D","text":"4."}]'::jsonb),
  ('6f2470f2-537a-4a99-a2f1-b578c6c35ef4'::uuid, '10-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Bộ 500 câu hỏi trắc nghiệm môn tin học lớp 10 (bộ sách kết nối tri ...

Để tính giá trị trung bình của một danh sách số A, người lập trình đã dùng lệnh gttb = sum(A) / len(A). Những mã lỗi ngoại lệ nào có thể xảy ra ?', '[{"key":"A","text":"NameError."},{"key":"B","text":"ZeroDivisionError."},{"key":"C","text":"Không thể xảy ra lỗi"},{"key":"D","text":"Có thể xảy ra cả hai lỗi trên."}]'::jsonb),
  ('f09c0ae0-80fb-46cf-aff6-f2a5059236a7'::uuid, '10-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Bộ 500 câu hỏi trắc nghiệm môn tin học lớp 10 (bộ sách kết nối tri ...

Chương trình sau nên sửa như thế nào. Chọn phương án đúng nhất.
fruits = [''Banana'', ''Apple'', ''Lime'']
print(fruits[4])', '[{"key":"A","text":"Thay đổi kiểu dữ liệu của từng phần tử trong mảng."},{"key":"B","text":"Kiểm tra chỉ số của mảng khi thực hiện lệnh."},{"key":"C","text":"Thay đổi tên mảng."},{"key":"D","text":"Chương trình không có lỗi."}]'::jsonb),
  ('9e6a9530-1009-45d7-a0c6-7747d9db2440'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Bài 1, 2 - 12A

Yếu tố nào sau đây là điều kiện tiên quyết đảm bảo AI hạn chế vi phạm đạo đức?', '[{"key":"A","text":"Môi trường triển khai."},{"key":"B","text":"Phạm vi của thông tin."},{"key":"C","text":"Dữ liệu huấn luyện."},{"key":"D","text":"Mô hình xây dựng."}]'::jsonb),
  ('abf32e6a-4aea-4a62-af5d-0f59ca7d0f66'::uuid, '12-A', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Bài 1, 2 - 12A

Bài kiểm tra Turing nhằm mục đích xác định khả năng nào dưới đây về một hệ thống AI?', '[{"key":"A","text":"AI có thể học từ dữ liệu hay không."},{"key":"B","text":"AI có khả năng suy luận logic hay không."},{"key":"C","text":"AI có thể hành động như con người hay không."},{"key":"D","text":"AI có thể giao tiếp tự nhiên như con người hay không."}]'::jsonb),
  ('513feaa9-35c8-47c5-afaa-9f357e3ed9f5'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chủ đề 12F. Trắc nghiệm Ôn tập Định dạng văn bản bằng CSS - Nguyễn ...

Trong CSS, ký hiệu * đại diện cho gì?', '[{"key":"A","text":"Mọi phần tử HTML"},{"key":"B","text":"Các thẻ h1, h2, h3"},{"key":"C","text":"Các phần tử không được định dạng"},{"key":"D","text":"Các phần tử có định dạng"}]'::jsonb),
  ('34f3a7f2-7f74-417a-a361-7a502a819434'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chủ đề 12F. Trắc nghiệm Ôn tập Định dạng văn bản bằng CSS - Nguyễn ...

Khi sử dụng từ khóa !important trong CSS, nó sẽ có tác dụng gì?', '[{"key":"A","text":"Tăng mức độ ưu tiên của thuộc tính"},{"key":"B","text":"Giảm mức độ ưu tiên của thuộc tính"},{"key":"C","text":"Áp dụng cho phần tử đầu tiên"},{"key":"D","text":"Không có tác dụng gì đặc biệt"}]'::jsonb),
  ('3b999e16-5ac6-4639-ab66-fa2b69d45434'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chủ đề 12F. Trắc nghiệm Ôn tập Định dạng văn bản bằng CSS - Nguyễn ...

Giá trị nào sau đây thiết lập căn lề trái cho văn bản trong CSS?', '[{"key":"A","text":"text-align: center;"},{"key":"B","text":"text-align: left;"},{"key":"C","text":"text-align: right;"},{"key":"D","text":"text-align: justify;"}]'::jsonb),
  ('5539946e-423a-4d6f-ab4b-7e495c291648'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chủ đề 12F. Trắc nghiệm Ôn tập Định dạng văn bản bằng CSS - Nguyễn ...

Để thiết lập cỡ chữ là 16px cho thẻ h1, ta sử dụng đoạn mã nào?', '[{"key":"A","text":"h1 { font-size: 16px; }"},{"key":"B","text":"h1 { size: 16px; }"},{"key":"C","text":"h1 { text-size: 16px; }"},{"key":"D","text":"h1 { font: 16px; }"}]'::jsonb),
  ('4b757bc9-da54-4e5f-a920-e43b5adfe9c6'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** De On Thi Tin Hoc 2025 Hoan Chinh

Trí tuệ nhân tạo (AI) có khả năng nào sau đây?', '[{"key":"A","text":"Xử lý văn bản đơn giản."},{"key":"B","text":"Khả năng mô phỏng tư duy con người."},{"key":"C","text":"Tăng tốc độ mạng Internet."},{"key":"D","text":"Tạo ra bộ nhớ mới cho máy tính."}]'::jsonb),
  ('f768264c-e7ad-4176-ab81-b58b5072d30f'::uuid, '12-A', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** De On Thi Tin Hoc 2025 Hoan Chinh

Đâu KHÔNG phải là khả năng của AI?', '[{"key":"A","text":"Khả năng nấu ăn."},{"key":"B","text":"Khả năng học."},{"key":"C","text":"Khả năng nhận dạng hình ảnh."},{"key":"D","text":"Khả năng xử lý ngôn ngữ tự nhiên."}]'::jsonb),
  ('7937889a-413a-46d8-ab15-71ad109f95cb'::uuid, '12-F-CS', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'cs'::public.topic_track, '> 📚 **Tài liệu ôn thi:** De On Thi Tin Hoc 2025 Hoan Chinh

AI có thể học từ dữ liệu thông qua quá trình nào?', '[{"key":"A","text":"Giao tiếp."},{"key":"B","text":"Truyền tải dữ liệu."},{"key":"C","text":"Học máy (Machine Learning)."},{"key":"D","text":"Cài đặt thủ công."}]'::jsonb),
  ('d3a29c3d-d584-4730-a696-e279a384ee1d'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** De On Thi Tin Hoc 2025 Hoan Chinh

Một trong những rủi ro lớn nhất của AI là gì?', '[{"key":"A","text":"Tăng hiệu suất làm việc."},{"key":"B","text":"Lạm dụng dữ liệu cá nhân."},{"key":"C","text":"Tăng cường giao tiếp."},{"key":"D","text":"Hạn chế tốc độ xử lý."}]'::jsonb),
  ('e6dfaedf-f70d-491e-a830-9ec1d0da9438'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** De On Thi Tin Hoc 2025 Hoan Chinh

Giao thức TCP giúp gì trong truyền dữ liệu?', '[{"key":"A","text":"Đảm bảo dữ liệu đến đúng thứ tự và không bị mất."},{"key":"B","text":"Truyền tải siêu tốc."},{"key":"C","text":"Tăng khả năng phát sóng."},{"key":"D","text":"Mã hóa dữ liệu."}]'::jsonb),
  ('559632de-adc8-4674-ab63-512ebcdaa93a'::uuid, '12-B', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** De On Thi Tin Hoc 2025 Hoan Chinh

Tại sao cáp quang lại truyền nhanh hơn?', '[{"key":"A","text":"Không cần truyền sóng điện từ."},{"key":"B","text":"Không cần điện năng."},{"key":"C","text":"Truyền dữ liệu bằng ánh sáng."},{"key":"D","text":"Không bị hư hại."}]'::jsonb),
  ('7dce0f31-daf0-4207-a337-b7e07203b971'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** De On Thi Tin Hoc 2025 Hoan Chinh

Thẻ HTML dùng để chèn hình ảnh là gì?', '[{"key":"A","text":"<img>"},{"key":"B","text":"<src>"},{"key":"C","text":"<link>"},{"key":"D","text":"<media>"}]'::jsonb),
  ('b7ed8139-28ac-4bbe-a1ef-153f3a5f3492'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** De On Thi Tin Hoc 2025 Hoan Chinh

Thẻ dùng để tạo tiêu đề lớn nhất trên web là?', '[{"key":"A","text":"<h1>"},{"key":"B","text":"<head>"},{"key":"C","text":"<title>"},{"key":"D","text":"<header>"}]'::jsonb),
  ('da30d431-53a8-4ab2-a75b-0a7bd8e54758'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** De On Thi Tin Hoc 2025 Hoan Chinh

Nếu thẻ <a> không có href, chuyện gì xảy ra?', '[{"key":"A","text":"Dẫn về trang chủ."},{"key":"B","text":"Dẫn đến lỗi 404."},{"key":"C","text":"Không hoạt động như liên kết."},{"key":"D","text":"Tự động chuyển trang."}]'::jsonb),
  ('312f892a-3063-4069-a3b6-edb5b8450c39'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** De On Thi Tin Hoc 2025 Hoan Chinh

Thẻ HTML nào dùng để tạo ô tiêu đề trong bảng?', '[{"key":"A","text":"<td>"},{"key":"B","text":"<th>"},{"key":"C","text":"<tr>"},{"key":"D","text":"<table>"}]'::jsonb),
  ('eeb95ac8-4d07-4631-a5e1-60b8ebb5b3bd'::uuid, '11-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** De On Thi Tin Hoc 2025 Hoan Chinh

Trong cơ sở dữ liệu, truy vấn tham số cho phép làm gì?', '[{"key":"A","text":"Truy vấn dữ liệu với điều kiện cố định."},{"key":"B","text":"Yêu cầu người dùng nhập thông tin để truy vấn."},{"key":"C","text":"Kết hợp hai bảng dữ liệu."},{"key":"D","text":"Lọc dữ liệu theo tháng."}]'::jsonb),
  ('b4ba1160-7e61-49f1-a56b-27d255183055'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** De On Thi Tin Hoc 2025 Hoan Chinh

Để chèn âm thanh vào trang web dùng thẻ nào?', '[{"key":"A","text":"<video>"},{"key":"B","text":"<audio>"},{"key":"C","text":"<sound>"},{"key":"D","text":"<mp3>"}]'::jsonb),
  ('6713f0dd-f586-40fb-af91-3f3c51f4f9ff'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** De On Thi Tin Hoc 2025 Hoan Chinh

Để đặt lề trong 20px, thuộc tính CSS phù hợp là?', '[{"key":"A","text":"margin"},{"key":"B","text":"padding: 20px;"},{"key":"C","text":"border"},{"key":"D","text":"spacing"}]'::jsonb),
  ('463b19d6-c354-4c0a-a07e-ec0ca58c2fca'::uuid, '10-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** De On Thi Tin Hoc 2025 Hoan Chinh

Cho đoạn mã:
a = 10
b = 5
a += b
print(a*2)', '[{"key":"A","text":"20"},{"key":"B","text":"30"},{"key":"C","text":"15"},{"key":"D","text":"25"}]'::jsonb),
  ('8a76585a-465f-4c4e-ab00-2b1f45a4e515'::uuid, '12-D', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** De On Thi Tin Hoc 2025 Hoan Chinh

Thuật ngữ chỉ việc phát hiện tin giả:', '[{"key":"A","text":"Xác minh dữ kiện"},{"key":"B","text":"Xác thực thông tin"},{"key":"C","text":"Truy xuất nguồn"},{"key":"D","text":"Xử lý dữ liệu"}]'::jsonb),
  ('24f9046d-5edd-43cd-ab84-965d0dc5db7e'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** De On Thi Tin Hoc 2025 Hoan Chinh

Công việc nào KHÔNG thuộc về quản trị mạng?', '[{"key":"A","text":"Quản lí thiết bị mạng"},{"key":"B","text":"Giám sát hiệu năng mạng"},{"key":"C","text":"Thiết kế đồ họa."},{"key":"D","text":"Xử lý sự cố mạng"}]'::jsonb),
  ('c1cfc581-d36f-47a5-a088-bd6c462fded6'::uuid, '12-G', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** De On Thi Tin Hoc 2025 Hoan Chinh

Kiểm thử viên phần mềm làm gì?', '[{"key":"A","text":"Lập trình ứng dụng"},{"key":"B","text":"Quản lý dự án"},{"key":"C","text":"Tìm lỗi phần mềm"},{"key":"D","text":"Thiết kế giao diện"}]'::jsonb),
  ('ca28bbc4-8dda-49af-a87a-8d63a9481d21'::uuid, '11-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** De On Thi Tin Hoc 2025 Hoan Chinh

Lệnh SQL đúng để lấy toàn bộ dữ liệu:', '[{"key":"A","text":"GET DATA"},{"key":"B","text":"SELECT * FROM Customers;"},{"key":"C","text":"SHOW DATA"},{"key":"D","text":"FROM Customers SELECT ALL"}]'::jsonb),
  ('d90be7dd-0850-4dca-a1b3-1c549dee9a0d'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** bài 4 Giao thức mạng câu hỏi trắc nghiệm và câu hỏi đúng sai

Giao thức TCP/IP có vai trò gì trong mạng máy tính?', '[{"key":"A","text":"Chỉ cung cấp địa chỉ IP"},{"key":"B","text":"Chỉ giúp định tuyến dữ liệu"},{"key":"C","text":"Chỉ giúp bảo mật dữ liệu"},{"key":"D","text":"Đảm bảo việc truyền tải dữ liệu từ nguồn đến đích một cách đáng tin cậy"}]'::jsonb),
  ('55a104f1-a7b7-45ce-a90f-7bcd2104abfd'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** bài 4 Giao thức mạng câu hỏi trắc nghiệm và câu hỏi đúng sai

Giao thức HTTP được sử dụng để làm gì?', '[{"key":"A","text":"Truyền tải email giữa các máy chủ"},{"key":"B","text":"Truyền tải các tệp tin qua mạng"},{"key":"C","text":"Truy cập và truyền tải các trang web"},{"key":"D","text":"Quản lý địa chỉ IP trên mạng"}]'::jsonb),
  ('3f270ca2-2633-473b-a7f1-2686e60addc5'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** bài 4 Giao thức mạng câu hỏi trắc nghiệm và câu hỏi đúng sai

Giao thức SMTP được sử dụng để làm gì?', '[{"key":"A","text":"Truyền tải trang web"},{"key":"B","text":"Gửi email"},{"key":"C","text":"Quản lý mạng nội bộ"},{"key":"D","text":"Tìm kiếm dữ liệu trên Internet"}]'::jsonb),
  ('ba837700-5394-46bc-a14e-2e6e29482670'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** bài 4 Giao thức mạng câu hỏi trắc nghiệm và câu hỏi đúng sai

Giao thức mạng là gì?', '[{"key":"A","text":"Một phần cứng để kết nối các máy tính"},{"key":"B","text":"Một tập hợp các quy tắc xác định cách thức truyền tải dữ liệu"},{"key":"C","text":"Một phần mềm để bảo vệ máy tính"},{"key":"D","text":"Một loại dịch vụ kết nối Internet"}]'::jsonb),
  ('d886f483-89c0-40f5-abe7-512c15d2ad9c'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** bài 4 Giao thức mạng câu hỏi trắc nghiệm và câu hỏi đúng sai

Giao thức mạng có vai trò gì trong việc truyền thông tin?', '[{"key":"A","text":"Giúp bảo mật hoàn toàn thông tin"},{"key":"B","text":"Đảm bảo rằng thông tin được truyền đi đúng cách và hiểu đúng"},{"key":"C","text":"Tăng dung lượng lưu trữ"},{"key":"D","text":"Giúp các thiết bị kết nối với nguồn điện"}]'::jsonb),
  ('fc0d08e7-5f00-4099-a335-2fd0938f46b2'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** bài 4 Giao thức mạng câu hỏi trắc nghiệm và câu hỏi đúng sai

Giao thức nào sau đây dùng để truyền tải dữ liệu qua mạng Internet?', '[{"key":"A","text":"HTML"},{"key":"B","text":"USB"},{"key":"C","text":"TCP/IP"},{"key":"D","text":"SSD"}]'::jsonb),
  ('03e7c5d3-88ea-4a65-a376-dfb57aa2043b'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** bài 4 Giao thức mạng câu hỏi trắc nghiệm và câu hỏi đúng sai

Giao thức TCP có tên đầy đủ là gì?', '[{"key":"A","text":"Transmission Control Protocol"},{"key":"B","text":"Transfer Communication Protocol"},{"key":"C","text":"Transport Configuration Protocol"},{"key":"D","text":"Trusted Communication Protocol"}]'::jsonb),
  ('d378e03f-5101-4ba4-a7a6-8c9b2ab00ab6'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** bài 4 Giao thức mạng câu hỏi trắc nghiệm và câu hỏi đúng sai

Chức năng chính của giao thức TCP trong mạng máy tính là gì?', '[{"key":"A","text":"Đảm bảo tốc độ truyền tải nhanh hơn"},{"key":"B","text":"Đảm bảo việc truyền dữ liệu một cách đáng tin cậy từ nguồn đến đích"},{"key":"C","text":"Quản lý và phân phối địa chỉ IP"},{"key":"D","text":"Bảo mật dữ liệu bằng cách mã hóa thông tin"}]'::jsonb),
  ('dc67e211-59d2-4c05-aaa1-4ece29a5f08e'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** bài 4 Giao thức mạng câu hỏi trắc nghiệm và câu hỏi đúng sai

Trong giao thức TCP, khi một gói tin bị mất trong quá trình truyền tải, điều gì sẽ xảy ra?', '[{"key":"A","text":"Gói tin sẽ được bỏ qua"},{"key":"B","text":"Gói tin sẽ được mã hóa lại"},{"key":"C","text":"Gói tin sẽ được gửi lại từ nguồn"},{"key":"D","text":"Quá trình truyền dữ liệu sẽ dừng lại"}]'::jsonb),
  ('971d154f-5590-4d54-a705-39c6393a0929'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** bài 4 Giao thức mạng câu hỏi trắc nghiệm và câu hỏi đúng sai

Giao thức TCP hoạt động ở tầng nào trong mô hình OSI?', '[{"key":"A","text":"Tầng Vật lý (Physical Layer)"},{"key":"B","text":"Tầng Liên kết dữ liệu (Data Link Layer)"},{"key":"C","text":"Tầng Mạng (Network Layer)"},{"key":"D","text":"Tầng Giao vận (Transport Layer)"}]'::jsonb),
  ('0a5187b3-8a14-4235-a04f-1c759d80af1a'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** bài 4 Giao thức mạng câu hỏi trắc nghiệm và câu hỏi đúng sai

Giao thức TCP thường được sử dụng cho các ứng dụng nào dưới đây?', '[{"key":"A","text":"Ứng dụng truyền tải video trực tiếp"},{"key":"B","text":"Ứng dụng email và web"},{"key":"C","text":"Ứng dụng truyền tải âm thanh qua mạng không dây"},{"key":"D","text":"Ứng dụng truyền tải dữ liệu có độ trễ thấp"}]'::jsonb),
  ('b6ac78e2-675a-4e05-ad79-9ec6e2a3c116'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** CHỦ ĐỀ B MẠNG MÁY TÍNH VÀ INTERNET

Thiết bị mạng có khả năng tạo WLAN (Wireless Local Area Netwwork - mạng không dây nội bộ), được sử dụng để kết nối các thiết bị không dây vào mạng LAN hoặc mạng không dây được gọi là', '[{"key":"A","text":"Access point."},{"key":"B","text":"Modem"},{"key":"C","text":"Switch."},{"key":"D","text":"Hub."}]'::jsonb),
  ('22a5c766-5af4-4a51-a680-8397b560a530'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** CHỦ ĐỀ B MẠNG MÁY TÍNH VÀ INTERNET

Để kết nối những máy tính và các thiết bị số trong phạm vi nhỏ như tòa nhà, cơ quan, trường học, nhà riêng thì nên sử dụng phương thức kết nối nào sau đây là phù hợp nhất?', '[{"key":"A","text":"LAN."},{"key":"B","text":"WAN."},{"key":"C","text":"INTERNET."},{"key":"D","text":"TCP/IP."}]'::jsonb),
  ('44c85095-150e-4cd1-a84d-b63306014060'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** CHỦ ĐỀ B MẠNG MÁY TÍNH VÀ INTERNET

Trong các phát biểu về địa chỉ IP sau, phát biểu nào đúng?', '[{"key":"A","text":"Địa chỉ IP cho biết loại máy tính kết nối vào mạng."},{"key":"B","text":"Mỗi máy tính tham gia vào mạng Internet phải có một địa chỉ duy nhất."},{"key":"C","text":"IPv4 và IPv8 là hai phiên bản địa chỉ IP phổ biến hiện nay."},{"key":"D","text":"Các máy tính tham gia vào mạng Internet không cần địa chỉ IP."}]'::jsonb),
  ('50ab81c8-76fc-44ba-ad5c-c6cde4441737'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** CHỦ ĐỀ F Sử dụng CSS

Trong văn bản HTML thay vì viết lặp lại cùng một qui tắc định dạng cho nhiều phần tử, ta sử dụng khai báo CSS bắt đầu bằng dấu chấm (.) để khai báo định dạng chung. Các khai báo đó được gọi là gì?
Hãy chọn phương án đúng trong các phương án dưới đây:', '[{"key":"A","text":"Bộ chọn lớp"},{"key":"B","text":"Bộ định danh"},{"key":"C","text":"Phần tử trong văn bản HTML"},{"key":"D","text":"Định dạng cho văn bản"}]'::jsonb),
  ('67836351-2be5-439c-a45b-5c571b6b40cd'::uuid, '10-F', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Bộ 500 câu hỏi trắc nghiệm môn tin học lớp 10 (bộ sách kết nối tri ...

Chương trình sau bị lỗi ở dòng lệnh thứ bao nhiêu?
def add(a, b):
x = a + b
return(x)
add(1, 2)
add(5, 6)', '[{"key":"A","text":"2."},{"key":"B","text":"3."},{"key":"C","text":"1."},{"key":"D","text":"Không bị lỗi."}]'::jsonb),
  ('0895d1e6-f024-4d42-a4f8-992c45afa081'::uuid, '10-F', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Bộ 500 câu hỏi trắc nghiệm môn tin học lớp 10 (bộ sách kết nối tri ...

Chương trình sau bị lỗi ở dòng thứ bao nhiêu
>>> def fib(n):
>>> a, b = 0, 1
>>> while a < n:
>>> print(a, end='' '')
>>> a, b = b, a+b
>>> print()
>>> fib(1000)', '[{"key":"A","text":"3."},{"key":"B","text":"4."},{"key":"C","text":"Không có lỗi."},{"key":"D","text":"5."}]'::jsonb),
  ('ba517f94-1e3a-4b63-a80d-61238f01bc76'::uuid, '10-F', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Bộ 500 câu hỏi trắc nghiệm môn tin học lớp 10 (bộ sách kết nối tri ...

Kết quả của chương trình này là bao nhiêu?
s = "Tôi tên là: "
def kq(name):
s = s+ name
print(kq("Long"))', '[{"key":"A","text":"“Tôi tên là: Long”."},{"key":"B","text":"“Long”."},{"key":"C","text":"“Tôi tên là: ”."},{"key":"D","text":"Chương trình bị lỗi."}]'::jsonb),
  ('e966eae4-27a7-401f-af4f-64fd378f9347'::uuid, '10-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Bộ 500 câu hỏi trắc nghiệm môn tin học lớp 10 (bộ sách kết nối tri ...

Điền vào “…” hoàn thành phát biểu sau: “Chương trình chạy không lỗi ngoại lệ nhưng kết quả đưa ra …. Đây là lỗi … bên trong chương trình.”', '[{"key":"A","text":"sai, lôgic."},{"key":"B","text":"đúng, Syntax Error."},{"key":"C","text":"đúng, lôgic."},{"key":"D","text":"sai, ngoại lệ."}]'::jsonb),
  ('9d4578d2-1e22-479b-a6aa-1628f26c478c'::uuid, '10-F', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Bộ 500 câu hỏi trắc nghiệm môn tin học lớp 10 (bộ sách kết nối tri ...

Chương trình sau mắc lỗi gì?
#Tính tích của 3 số nguyên dương đầu tiên.
>>>s = 1
>> for i in range(3)
>>>s = s * i
>>>print(s)
0', '[{"key":"A","text":"Lôgic."},{"key":"B","text":"Sai cú pháp."},{"key":"C","text":"Lỗi ngoại lệ."},{"key":"D","text":"Không có lỗi."}]'::jsonb),
  ('01fc35c5-7e8f-4d60-a5a7-f67e69ad3ccd'::uuid, '10-F', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Bộ 500 câu hỏi trắc nghiệm môn tin học lớp 10 (bộ sách kết nối tri ...

Chương trình sau bị lỗi ở dòng lệnh thứ bao nhiêu ?
>>> fruits = [''Banana'', ''Apple'', ''Lime'']
>>> loud_fruits = [fruit.upper() for fruit in fruits]
>>> print(loud_fruits)
>>> list(enumerate(fruits))', '[{"key":"A","text":"2."},{"key":"B","text":"3."},{"key":"C","text":"4."},{"key":"D","text":"Không phát sinh lỗi"}]'::jsonb),
  ('95a97d2b-57cd-4d3d-ac6f-c0b4406796aa'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** ĐỀ THAM KHẢO THI TN THPT 2025 MÔN TIN NHOM 1

6.35_3_3_2 (I 16): Đoạn mã HTML nào sau đây phù hợp để tạo một nút chọn tệp (file upload) trong một biểu mẫu?', '[{"key":"A","text":"<input type=\"button\" name=\"file\">"},{"key":"B","text":"<input type=\"text\" name=\"file\">"},{"key":"C","text":"<input type=\"file\" name=\"file\">"},{"key":"D","text":"<input type=\"select\" name=\"file\">"}]'::jsonb),
  ('cae7d791-4d3d-4d98-a85b-0fd8338ec53e'::uuid, '12-F', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** ĐỀ THAM KHẢO THI TN THPT 2025 MÔN TIN NHOM 1

6.35_3_3_2 (I 17): Phương án nào cho bên dưới mô tả đúng định dạng của văn bản được hiển thị khi thực hiện đoạn mã HTML sau?
<head>
<style>
#container p {
color: green;
}
p.error {
color: red;
}
</style>
</head>
<body>
<div id="container">
<p>Văn bản màu xanh lá.</p>
<p class="error">Văn bản màu đỏ.</p>
</div>
<p>Văn bản màu mặc định.</p>
</body>', '[{"key":"A","text":"Tất cả các đoạn văn bản đều màu xanh lá."},{"key":"B","text":"Đoạn văn bản trong div màu xanh lá, đoạn văn bản ngoài div màu mặc định."},{"key":"C","text":"Tất cả các đoạn văn bản đều màu đỏ."},{"key":"D","text":"Đoạn văn bản trong div màu xanh lá, đoạn văn bản ngoài div màu đỏ."}]'::jsonb),
  ('8f8ff38e-5b51-4156-a2bf-408bc8a82d10'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Made 0501

Nhận định nào sau đây khái quát nhất về cách thức hoạt động của AI?', '[{"key":"A","text":"Cách thức hoạt động của AI mô phỏng trí tuệ của con người."},{"key":"B","text":"Cách thức hoạt động của AI chỉ có thể mô tả được những hành động đơn giản của trí tuệ con người."},{"key":"C","text":"Cách thức hoạt động của AI không mô phỏng trí tuệ của con người."},{"key":"D","text":"Cách thức hoạt động của AI bao gồm khả năng phản hồi các cuộc trò chuyện của con người."}]'::jsonb)
) AS v(id, topic_code, question_type, cognitive_level, track, content_md, options)
JOIN public.topics t ON t.code = v.topic_code
ON CONFLICT (id) DO NOTHING;

INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
SELECT v.question_id, v.correct_answer, v.explanation_md
FROM (VALUES
  ('5f4adea4-8176-4e4f-af51-425660fa9dbd'::uuid, '{"answer":"D"}'::jsonb, 'Trong hàm sum() có câu lệnh print("sum = " + str(a + b)) tính tổng của 2 số và hiển thị ra màn hình.'),
  ('962294ad-e9be-437c-a6a0-d868286015dc'::uuid, '{"answer":"D"}'::jsonb, 'Hàm tính tổng các số của mảng và kết quả là 1 + 2 + 3 + 4 + 5 = 15.'),
  ('32e59336-2a98-4def-af28-92ff7c498294'::uuid, '{"answer":"A"}'::jsonb, 'Thiếu dấu ":" khi định nghĩa hàm.'),
  ('05fda334-eddc-4af4-a79d-e6375956b9fe'::uuid, '{"answer":"D"}'::jsonb, 'Do thiếu tham số truyền vào cho hàm ham().'),
  ('a59834e7-d318-4d30-a7ec-5a4a9699ed99'::uuid, '{"answer":"C"}'::jsonb, 'Sử dụng lệnh int() chuyển kiểu dữ liệu cho n từ xâu sang số nguyên và gán giá trị answer bằng 1.'),
  ('4d9c2f78-a481-4665-a1c4-cea3b42ea3af'::uuid, '{"answer":"A"}'::jsonb, 'Nếu số ước của n là 1 thì n là số nguyên tố, trả về giá trị True, ngược lại trả về giá trị False.'),
  ('433fccef-4172-4a26-adc7-c46861a58923'::uuid, '{"answer":"C"}'::jsonb, 'Đối số m truyền vào chưa có giá trị cụ thể.'),
  ('b3b6d801-34b5-46c8-aa4b-4bd9a986bf76'::uuid, '{"answer":"B"}'::jsonb, 'Kết quả b cuối cùng sẽ là UCLN của hai số a và b ban đầu, nên cần trả về b.'),
  ('f8cca418-6bda-414c-a54f-890ab46848f3'::uuid, '{"answer":"D"}'::jsonb, 'Trong TH b = 0 thì UCLN của hai số bằng số còn lại.'),
  ('231050c1-bdbc-4c10-a975-068656c3a7cc'::uuid, '{"answer":"B"}'::jsonb, 'Trong Python tất cả các biến khai báo bên trong hàm đều có tính địa phương (cục bộ), không có hiệu lực ở bên ngoài hàm.'),
  ('f129d741-a396-48cd-a6a3-ac80cf27df3f'::uuid, '{"answer":"B"}'::jsonb, 'Phát biểu đúng: 1, 3.'),
  ('af6e0d75-6021-43a9-ad25-f7ceba6c8bf9'::uuid, '{"answer":"C"}'::jsonb, 'Hàm tính tổng của 3 số a, b, và N thu được kết quả là 11.'),
  ('5f3b654b-9e66-4e98-a606-70567e6b3d41'::uuid, '{"answer":"A"}'::jsonb, 'Từ khoá global giúp biến bên ngoài vẫn có tác dụng bên trong hàm.'),
  ('e3f63808-811e-4249-a5b5-8ef46eb421e8'::uuid, '{"answer":"B"}'::jsonb, 'Biến a ở trong hàm nên không thể được sử dụng bên ngoài hàm'),
  ('2dce4ad5-0be1-40ea-a681-cf874aca71c8'::uuid, '{"answer":"B"}'::jsonb, 'Các phát biểu đúng: 1, 3, 4.'),
  ('5ceebe25-a224-41cf-ae3a-571b4e0e071e'::uuid, '{"answer":"C"}'::jsonb, 'Sai cú pháp câu lệnh: SyntaxError'),
  ('f7968379-3cd0-4fe4-aca1-eeee2526a212'::uuid, '{"answer":"C"}'::jsonb, 'Lỗi liên quan đến giá trị đối tượng khi thực hiện chuyển kiểu dữ liệu.'),
  ('5520d971-ff0e-42d0-a43c-5d085da09f85'::uuid, '{"answer":"A"}'::jsonb, 'Mã lỗi ZeroDivisionError được đưa ra khi lệnh thực hiện phép chia cho giá trị 0.'),
  ('d051aae8-c211-4ca2-a489-361a2f9c72d3'::uuid, '{"answer":"C"}'::jsonb, 'Khi dòng lệnh thụt vào không thẳng hàng hoặc không đúng vị trí chương trình đưa ra mã lỗi IndentationError.'),
  ('2d40e421-dacc-41a5-af2e-78c6d5d4bed2'::uuid, '{"answer":"B"}'::jsonb, 'TypeError là lỗi kiểu dữ liệu khi lệnh tính một biểu thức số có một toán hạng không phải là số.'),
  ('62595e0d-fbb5-4109-a8aa-f4884a51cd54'::uuid, '{"answer":"D"}'::jsonb, 'Lỗi xảy ra khi chương trình muốn tìm một tên nhưng không tìm thấy'),
  ('eb70225c-19c8-433b-afdd-eda00158b2d6'::uuid, '{"answer":"B"}'::jsonb, 'Mã lỗi trong trường hợp này là TypeError do chỉ số phải mang kiểu nguyên.'),
  ('ce52c85f-cad7-425c-ad4d-d3e6e0137f47'::uuid, '{"answer":"A"}'::jsonb, 'Có rất nhiều công cụ và phương pháp khác nhau để kiểm thử chương trình. Các công cụ có mục đích tìm ra lỗi của chương trình và phòng ngừa, ngăn chặn các lỗi phát sinh trong tương lai.'),
  ('098072d9-6eba-48bf-a90e-21f70f16380c'::uuid, '{"answer":"C"}'::jsonb, 'Một số công cụ để kiểm thử chương trình như Công cụ in biến trung gian, công cụ sinh các bộ dữ liệu test, công cụ điểm dừng trong phần mềm soạn thảo lập trình,...'),
  ('13cfd425-366b-46cc-a4c5-89d7d80e278a'::uuid, '{"answer":"A"}'::jsonb, 'Có nhiều phương pháp và công cụ khác nhau để kiểm thử chương trình'),
  ('5c703d62-0d6d-42d5-aa88-65ee5a9dd43c'::uuid, '{"answer":"C"}'::jsonb, 'Các bộ test có thể có đầu vào theo các tiêu chí khác nhau như độ lớn, tính đa dạng của dữ liệu.'),
  ('e2bd442c-fef3-4a9e-a800-a63bd0d30a7d'::uuid, '{"answer":"A"}'::jsonb, 'Thực tế cho thấy thường khi phát sinh lỗi tại các vùng biên hoặc lân cận biên. ⇒ 3) Sai. Có thể sử dụng các lệnh print() để in ra các biến trung gian. ⇒ 4) Sai'),
  ('d043c827-6f01-45f9-ac44-c6ca60d3c3eb'::uuid, '{"answer":"A"}'::jsonb, 'Lỗi ngoại lệ ZeroDivision xảy ra khi lệnh thực hiện phép chia cho giá trị 0 nên cần kiểm tra lại giá trị số chia.'),
  ('86ce3045-55b0-471d-a56e-83776acc3878'::uuid, '{"answer":"C"}'::jsonb, 'ZeroDivisionError: câu lệnh chia cho số 0.'),
  ('efd2bf31-f84c-41fa-a971-6ac0a7690e3e'::uuid, '{"answer":"D"}'::jsonb, 'Sai cấu trúc ngữ pháp ở dòng 4: s = s + i.'),
  ('6f2470f2-537a-4a99-a2f1-b578c6c35ef4'::uuid, '{"answer":"D"}'::jsonb, 'NameError: chưa khai báo biến A ZeroDivisionError: danh sách A rỗng.'),
  ('f09c0ae0-80fb-46cf-aff6-f2a5059236a7'::uuid, '{"answer":"B"}'::jsonb, 'Danh sách có 3 phần tử nên trong lệnh print() cần thay đổi chỉ số của danh sách.'),
  ('9e6a9530-1009-45d7-a0c6-7747d9db2440'::uuid, '{"answer":"C"}'::jsonb, 'Một hệ thống AI đúng đắn khi dữ liệu học phải phù hợp với tiêu chuẩn đạo đức vì đây là cơ sở tri thức của hệ thống'),
  ('abf32e6a-4aea-4a62-af5d-0f59ca7d0f66'::uuid, '{"answer":"D"}'::jsonb, 'Bài kiểm tra Turing, do nhà khoa học máy tính Alan Turing đề xuất vào năm 1950, nhằm xác định khả năng giao tiếp tự nhiên của một hệ thống AI. Mục đích chính của bài kiểm tra là xem liệu một máy tính có thể giao tiếp bằng ngôn ngữ tự nhiên một cách mượt mà và thuyết phục như con người hay không, đến mức người tham gia không thể phân biệt được giữa máy tính và con người thông qua cuộc trò chuyện. Trong bài kiểm tra, một người sẽ trao đổi bằng văn bản với một máy tính và một con người mà không nhìn thấy họ. Nếu người tham gia không thể nhận ra liệu họ đang giao tiếp với máy hay với người, máy tính đó được xem là đã vượt qua bài kiểm tra Turing và có khả năng giao tiếp tự nhiên như con người.'),
  ('513feaa9-35c8-47c5-afaa-9f357e3ed9f5'::uuid, '{"answer":"A"}'::jsonb, 'Ký hiệu * đại diện cho tất cả các phần tử trong CSS.'),
  ('34f3a7f2-7f74-417a-a361-7a502a819434'::uuid, '{"answer":"A"}'::jsonb, '!important sẽ làm cho thuộc tính đó có mức độ ưu tiên cao nhất.'),
  ('3b999e16-5ac6-4639-ab66-fa2b69d45434'::uuid, '{"answer":"B"}'::jsonb, 'text-align: left; giúp căn lề trái cho văn bản.'),
  ('5539946e-423a-4d6f-ab4b-7e495c291648'::uuid, '{"answer":"A"}'::jsonb, 'font-size được dùng để điều chỉnh cỡ chữ trong CSS.'),
  ('4b757bc9-da54-4e5f-a920-e43b5adfe9c6'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Khả năng mô phỏng tư duy con người.'),
  ('f768264c-e7ad-4176-ab81-b58b5072d30f'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Khả năng nấu ăn.'),
  ('7937889a-413a-46d8-ab15-71ad109f95cb'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Học máy (Machine Learning).'),
  ('d3a29c3d-d584-4730-a696-e279a384ee1d'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Lạm dụng dữ liệu cá nhân.'),
  ('e6dfaedf-f70d-491e-a830-9ec1d0da9438'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Đảm bảo dữ liệu đến đúng thứ tự và không bị mất.'),
  ('559632de-adc8-4674-ab63-512ebcdaa93a'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Truyền dữ liệu bằng ánh sáng.'),
  ('7dce0f31-daf0-4207-a337-b7e07203b971'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: <img>'),
  ('b7ed8139-28ac-4bbe-a1ef-153f3a5f3492'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: <h1>'),
  ('da30d431-53a8-4ab2-a75b-0a7bd8e54758'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Không hoạt động như liên kết.'),
  ('312f892a-3063-4069-a3b6-edb5b8450c39'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: <th>'),
  ('eeb95ac8-4d07-4631-a5e1-60b8ebb5b3bd'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Yêu cầu người dùng nhập thông tin để truy vấn.'),
  ('b4ba1160-7e61-49f1-a56b-27d255183055'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: <audio>'),
  ('6713f0dd-f586-40fb-af91-3f3c51f4f9ff'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: padding: 20px;'),
  ('463b19d6-c354-4c0a-a07e-ec0ca58c2fca'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: 30'),
  ('8a76585a-465f-4c4e-ab00-2b1f45a4e515'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Xác thực thông tin'),
  ('24f9046d-5edd-43cd-ab84-965d0dc5db7e'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Thiết kế đồ họa.'),
  ('c1cfc581-d36f-47a5-a088-bd6c462fded6'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Tìm lỗi phần mềm'),
  ('ca28bbc4-8dda-49af-a87a-8d63a9481d21'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: SELECT * FROM Customers;'),
  ('d90be7dd-0850-4dca-a1b3-1c549dee9a0d'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Đảm bảo việc truyền tải dữ liệu từ nguồn đến đích một cách đáng tin cậy'),
  ('55a104f1-a7b7-45ce-a90f-7bcd2104abfd'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Truy cập và truyền tải các trang web'),
  ('3f270ca2-2633-473b-a7f1-2686e60addc5'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Gửi email'),
  ('ba837700-5394-46bc-a14e-2e6e29482670'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Một tập hợp các quy tắc xác định cách thức truyền tải dữ liệu'),
  ('d886f483-89c0-40f5-abe7-512c15d2ad9c'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Đảm bảo rằng thông tin được truyền đi đúng cách và hiểu đúng'),
  ('fc0d08e7-5f00-4099-a335-2fd0938f46b2'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: TCP/IP'),
  ('03e7c5d3-88ea-4a65-a376-dfb57aa2043b'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Transmission Control Protocol'),
  ('d378e03f-5101-4ba4-a7a6-8c9b2ab00ab6'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Đảm bảo việc truyền dữ liệu một cách đáng tin cậy từ nguồn đến đích'),
  ('dc67e211-59d2-4c05-aaa1-4ece29a5f08e'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Gói tin sẽ được gửi lại từ nguồn'),
  ('971d154f-5590-4d54-a705-39c6393a0929'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Tầng Giao vận (Transport Layer)'),
  ('0a5187b3-8a14-4235-a04f-1c759d80af1a'::uuid, '{"answer":"B"}'::jsonb, 'Câu hỏi dạng D2'),
  ('b6ac78e2-675a-4e05-ad79-9ec6e2a3c116'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Access point.'),
  ('22a5c766-5af4-4a51-a680-8397b560a530'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: LAN.'),
  ('44c85095-150e-4cd1-a84d-b63306014060'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Mỗi máy tính tham gia vào mạng Internet phải có một địa chỉ duy nhất.'),
  ('50ab81c8-76fc-44ba-ad5c-c6cde4441737'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Bộ chọn lớp'),
  ('67836351-2be5-439c-a45b-5c571b6b40cd'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Không bị lỗi.'),
  ('0895d1e6-f024-4d42-a4f8-992c45afa081'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Không có lỗi.'),
  ('ba517f94-1e3a-4b63-a80d-61238f01bc76'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Chương trình bị lỗi.'),
  ('e966eae4-27a7-401f-af4f-64fd378f9347'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: sai, lôgic.'),
  ('9d4578d2-1e22-479b-a6aa-1628f26c478c'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Lôgic.'),
  ('01fc35c5-7e8f-4d60-a5a7-f67e69ad3ccd'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Không phát sinh lỗi'),
  ('95a97d2b-57cd-4d3d-ac6f-c0b4406796aa'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: <input type="file" name="file">'),
  ('cae7d791-4d3d-4d98-a85b-0fd8338ec53e'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Đoạn văn bản trong div màu xanh lá, đoạn văn bản ngoài div màu mặc định.'),
  ('8f8ff38e-5b51-4156-a2bf-408bc8a82d10'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Cách thức hoạt động của AI mô phỏng trí tuệ của con người.')
) AS v(question_id, correct_answer, explanation_md)
JOIN public.questions q ON q.id = v.question_id
ON CONFLICT (question_id) DO NOTHING;

-- Batch 3 (80 câu)
INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
SELECT v.id, t.id, NULL, v.question_type, v.cognitive_level, v.track, v.content_md, v.options, false, true, false
FROM (VALUES
  ('e9594e0b-8f88-4349-a940-5806484db6ac'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Made 0501

Cho đoạn mã HTML và CSS sau:
HTML
CSS
<p style="color:green; font-family:Arial;">Đoạn văn bản mẫu</p>
p {
color: blue;
font-size: 18px;
font-weight: bold;
}
Khi hiển thị trang web trên, đoạn văn bản <p> sẽ có định dạng nào sau đây?', '[{"key":"A","text":"Màu xanh lá, font Arial, cỡ chữ 18px, đậm."},{"key":"B","text":"Màu xanh lá, font Arial, cỡ chữ mặc định."},{"key":"C","text":"Màu xanh dương, font Arial, cỡ chữ 18px, đậm."},{"key":"D","text":"Màu xanh dương, font mặc định, cỡ chữ 18px, đậm."}]'::jsonb),
  ('64502fce-8108-45e9-ac55-8284b8d6359d'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** KHANH HOA-AZOTA

Phát biểu nào sau đây là đúng nhất về trí tuệ nhân tạo (AI – Artificial Intelligence)?', '[{"key":"A","text":"Là một hệ thống cực kỳ thông minh, tuy nhiên không thể “bắt chước” quá trình suy nghĩ của bộ não con người."},{"key":"B","text":"Là hệ thống do con người xây dựng và lập trình nhằm giúp máy tính có thể thực hiện các hành vi thông minh như con người."},{"key":"C","text":"Là một phần mềm có thể giúp con người giải quyết bất cứ bài toán phức tạp nào được đặt ra từ trong cuộc sống."},{"key":"D","text":"Là công nghệ có thể dự đoán trước tương lai, giúp con người có thể phòng tránh những điều hiểm nguy sẽ đến bất chợt với họ."}]'::jsonb),
  ('f6b63b6f-1e78-4a39-a715-2d818de1d3b1'::uuid, '12-D', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** KHANH HOA-AZOTA

Trong không gian mạng xã hội Zalo, bạn K nhận được lời mời kết bạn và tin nhắn từ một người lạ. Quyết định nào sau đây của bạn K được xem là phù hợp nhất về tình huống trên?', '[{"key":"A","text":"Chấp nhận lời mời kết bạn và trả lời tin nhắn ngay lập tức."},{"key":"B","text":"Từ chối lời mời kết bạn và không trả lời tin nhắn."},{"key":"C","text":"Nhắn tin hỏi người đó là ai, nếu quen thì mới trả lời tin nhắn."},{"key":"D","text":"Vào Zalo của người đó để xem thông tin, nếu quen thì mới kết bạn."}]'::jsonb),
  ('605deb96-dfac-4d67-a551-d000d2e56e41'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** KHANH HOA-AZOTA

Trong phòng thực hành ở trường của em có rất nhiều máy tính để thực hành (khoảng 25 máy). Giáo viên muốn kết nối các máy tính thành mạng LAN. Theo em, sử dụng thiết bị nào sau đây là cần thiết và hợp lý nhất?', '[{"key":"A","text":"Modem."},{"key":"B","text":"Switch."},{"key":"C","text":"Access Point."},{"key":"D","text":"Router."}]'::jsonb),
  ('6118bf8d-7c2e-4d2d-a668-417fd03eeb8e'::uuid, '12-D', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** KHANH HOA-AZOTA

Bạn H thường sử dụng máy tính công cộng đăng nhập vào email cá nhân để gửi kết quả bài tập của mình cho thầy cô và bạn bè. Tuy nhiên sau khi sử dụng, bạn H không đăng xuất tài khoản email mà thiết lập chế độ lưu tự động trên máy tính để thuận tiện cho lần đăng nhập tiếp theo. Hành động trên của bạn H tiềm ẩn nguy cơ nào sau đây?', '[{"key":"A","text":"Góp phần gia tăng sự lười biếng thời công nghệ."},{"key":"B","text":"Đánh mất ngôn ngữ hình thể và tín hiệu cảm xúc."},{"key":"C","text":"Thông tin cá nhân có thể dễ dàng bị lộ hoặc mất."},{"key":"D","text":"Dùng quá nhiều thời gian trong không gian mạng."}]'::jsonb),
  ('ad1dae9f-63eb-49ca-ad3e-a1af6cd7e7ce'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** KHANH HOA-AZOTA

Trong cùng một mạng máy tính, các máy tính muốn trao đổi được dữ liệu thì điều kiện cần và đủ là gì?', '[{"key":"A","text":"Vị trí đặt các máy tính phải sát cạnh nhau."},{"key":"B","text":"Phải được kết nối vật lý trực tiếp với nhau."},{"key":"C","text":"Cùng dùng chung một giao thức mạng."},{"key":"D","text":"Sử dụng chung một mạng wifi."}]'::jsonb),
  ('69903a54-a38f-4996-a6c6-b71cf795921e'::uuid, '12-D', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** KHANH HOA-AZOTA

Hành động nào sau đây khó thực hiện được đầy đủ nhất khi ứng xử nhân văn trong không gian mạng?', '[{"key":"A","text":"Ứng xử có văn hóa, thể hiện tính nhân văn khi giao tiếp."},{"key":"B","text":"Đồng cảm và chia sẻ với những hoàn cảnh khó khăn."},{"key":"C","text":"Phê phán và phản đối những việc xấu, người xấu."},{"key":"D","text":"Ủng hộ việc tốt và tham gia trực tiếp vào việc tốt đó."}]'::jsonb),
  ('3773ee9c-02ed-44dc-aa75-fe4b9dee55bd'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** KHANH HOA-AZOTA

Nhà em hiện tại có 4 tầng. Ở tầng trệt, nhà em có sử dụng một modem wifi (đã đăng ký dịch vụ Internet với nhà mạng Viettel). Tuy nhiên, khi em lên tầng cao nhất của nhà mình, các thiết bị thông minh như (điện thoại, ipad, laptop,…) đều tiếp nhận sóng wifi từ tầng trệt rất yếu (thậm chí có khi không có sóng wifi đó). Vậy trong các thiết bị sau, em nên sử dụng thiết bị nào là tối ưu nhất dùng để mở rộng mạng wifi và khắc phục tình trạng sóng yếu trong trường hợp này?', '[{"key":"A","text":"Switch wifi."},{"key":"B","text":"Router wifi."},{"key":"C","text":"Repeater wifi."},{"key":"D","text":"Modem wifi (khác tầng trệt)."}]'::jsonb),
  ('d470b23d-9e2c-4c82-ab6c-a617ce3ad2ec'::uuid, '12-D', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** KHANH HOA-AZOTA

Sau khi kiểm tra giữa kì, bạn X gửi lời giải chi tiết môn Toán của mình trong nhóm Zalo lớp để các bạn trao đổi và chia sẻ kiến thức. Trong các ứng xử của các bạn trong lớp, ứng xử nào thể hiện tính nhân văn trong không gian mạng?', '[{"key":"A","text":"Bạn M nói cách giải của bạn X không tối ưu và mình có cách giải hay hơn."},{"key":"B","text":"Bạn N phản đối và cho rằng bạn X có tính sĩ diện hão, hay khoe khoang."},{"key":"C","text":"Bạn L không nói gì, chỉ sử dụng biểu tượng mặt buồn để bày tỏ cảm xúc."},{"key":"D","text":"Bạn P gửi lời cảm ơn và nhờ bạn X giải thích lại cách giải để mình hiểu rõ hơn."}]'::jsonb),
  ('6c7193e5-9281-410f-a216-e0699f637f00'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** KHANH HOA-AZOTA

Nói về chức năng của giao thức TCP, phát biểu nào sau đây là đúng nhất?', '[{"key":"A","text":"Là giao thức điều khiển việc truyền tải giữa các ứng dụng trên mạng, tuy nhiên, việc truyền tải dữ liệu luôn thiếu ổn định và không đúng thứ tự giữa các ứng dụng."},{"key":"B","text":"Là giao thức truyền tải dữ liệu theo đúng thứ tự từ nguồn đến đích, xác định cách chia dữ liệu thành các gói, kiểm tra tính toàn vẹn của dữ liệu và quản lý việc truyền lại dữ liệu nếu cần."},{"key":"C","text":"Là giao thức trao đổi dữ liệu chỉ được sử dụng để truyền tải dữ liệu và kết nối các thiết bị trong hệ thống mạng LAN."},{"key":"D","text":"Là giao thức không được sử dụng phổ biến cho các ứng dụng truyền tải dữ liệu trong thời gian thực."}]'::jsonb),
  ('1b098ce5-573b-4916-a925-4f5646b8c42d'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** KHANH HOA-AZOTA

Khai báo nào sau đây sẽ tạo ra một bảng có hai hàng: hàng 1 là tiêu đề, hàng 2 chứa nội dung, mỗi hàng gồm 2 ô?', '[{"key":"A","text":"<table> <tr><th> tiêu đề 1</th> <th>tiêu đề 2</th> </tr> <tr> <td> nội dung 1 </td><td>nội dung 2 </td> </tr> </table>."},{"key":"B","text":"<table> <tr><tr> tiêu đề 1</tr> <tr>tiêu đề 2</tr> </tr> <tr> <td> nội dung 1 </td><td>nội dung 2 </td> </tr> </table>."},{"key":"C","text":"<table> <tr><td> tiêu đề 1</td> <td>tiêu đề 2</td> </tr> <tr> <td> nội dung 1 </td><td>nội dung 2 </td> </tr> </table>."},{"key":"D","text":"<table> <tr><th> tiêu đề 1, tiêu đề 2</th> </tr> <tr> <td> nội dung 1 </td><td>nội dung 2 </td> </tr> </table>."}]'::jsonb),
  ('6fe4729f-30c9-49cf-a571-ab35dbae3f7d'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** KHANH HOA-AZOTA

Protocol trao đổi dữ liệu nào sau đây được sử dụng để truyền tải dữ liệu và kết nối các thiết bị trên mạng Internet?', '[{"key":"A","text":"IPX/SPX."},{"key":"B","text":"NetBEUI."},{"key":"C","text":"DLC."},{"key":"D","text":"TCP/IP."}]'::jsonb),
  ('8d01662d-f3be-4b37-aa65-b241629e1a8e'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** KHANH HOA-AZOTA

Cú pháp nào sau đây dùng để in đậm dòng chữ Nội dung trên trang web?', '[{"key":"A","text":"<strong> Nội dung </strong>."},{"key":"B","text":"<em> Nội dung </em>."},{"key":"C","text":"<bold> Nội dung </bold>."},{"key":"D","text":"<mark> Nội dung </mark>."}]'::jsonb),
  ('ba7d09c4-8aad-42ac-a2ec-e0f66c333903'::uuid, '12-A', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** NINH THUAN

Phương án nào sau đây KHÔNG PHẢI là đặc trưng cơ bản của Trí tuệ nhân tạo (AI)?', '[{"key":"A","text":"Khả năng xử lý tình huống."},{"key":"B","text":"Khả năng suy luận."},{"key":"C","text":"Khả năng học."},{"key":"D","text":"Khả năng hiểu ngôn ngữ."}]'::jsonb),
  ('6517d98c-4b87-4a3d-a65a-e83a75f4e41d'::uuid, '12-A', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** NINH THUAN

Phương án nào sau đây là SAI khi nói về ChatGPT?', '[{"key":"A","text":"ChatGPT là ví dụ về AI mạnh."},{"key":"B","text":"Có thể tạo ra văn bản hoặc âm thanh."},{"key":"C","text":"Là một hệ thống AI tạo sinh."},{"key":"D","text":"Có thể giải các bài toán phức tạp."}]'::jsonb),
  ('bec4b184-bb82-40b8-a72a-2498060405bb'::uuid, '12-A', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** NINH THUAN

Phát biểu nào là KHÔNG ĐÚNG khi nói về ứng dụng của AI trong y tế, chăm sóc sức khoẻ?', '[{"key":"A","text":"Tạo ra thuốc chữa bệnh theo yêu cầu."},{"key":"B","text":"Giúp lập phác đồ điều trị."},{"key":"C","text":"Dự đoán được sự tiến triển của bệnh."},{"key":"D","text":"Giúp chẩn đoán bệnh."}]'::jsonb),
  ('ebcb4ba1-f695-457d-af79-d31a70183fdf'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** NINH THUAN

Phát biểu nào sau đây là đúng khi nói về mạng Wi-Fi?', '[{"key":"A","text":"Mạng cục bộ không dây."},{"key":"B","text":"Mạng cục bộ."},{"key":"C","text":"Mạng diện rộng."},{"key":"D","text":"Mạng LAN."}]'::jsonb),
  ('15db82dd-04b1-4105-a04e-b5ead055c030'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** NINH THUAN

Phát biểu nào sau đây, giải thích đúng về các loại mạng máy tính?', '[{"key":"A","text":"WLAN là mạng cục bộ sử dụng công nghệ không dây, cho phép kết nối các thiết bị mà không cần sử dụng dây cáp."},{"key":"B","text":"LAN là loại mạng kết nối các thiết bị khác nhau có phạm vi địa lý rộng lớn, như một thành phố, một quốc gia."},{"key":"C","text":"WAN là mạng kết nối những máy tính và các thiết bị số trong một phạm vi nhỏ như phòng thực hành."},{"key":"D","text":"Internet là mạng máy tính chỉ cho phép các máy tính và thiết bị khác kết nối trong phạm vi một quốc gia."}]'::jsonb),
  ('b8dbb337-32c7-43d4-af28-42364be00c5b'::uuid, '12-B', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** NINH THUAN

Một phòng làm việc có 10 chiếc máy tính để bàn hỗ trợ cổng kết nối có dây. Với mục đích cả văn phòng dùng chung 2 máy in và 1 máy photocopy. Theo em loại thiết bị và số lượng cần thiết để kết nối mạng dành cho tất cả các máy tính và thiết bị trong văn phòng này là gì? Em hãy chọn phương án SAI trong các phương án dưới đây?', '[{"key":"A","text":"13 dây cáp quang."},{"key":"B","text":"Một Modem mạng."},{"key":"C","text":"13 dây cáp xoắn đôi có 2 đầu RJ45."},{"key":"D","text":"Một Switch 16 cổng kết nối."}]'::jsonb),
  ('d1e3c750-9eee-4f40-a1af-334561950db2'::uuid, '12-B', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** NINH THUAN

Một công ty muốn triển khai một hệ thống mạng nội bộ để nhân viên có thể chia sẻ tài liệu và giao tiếp hiệu quả. Vai trò và chức năng nào của giao thức mạng sau đây KHÔNG được sử dụng để thực hiện nhiệm vụ này?', '[{"key":"A","text":"Mã hóa và bảo mật dữ liệu."},{"key":"B","text":"Định tuyến và chuyển tiếp dữ liệu."},{"key":"C","text":"Quản lý và phân bổ địa chỉ IP."},{"key":"D","text":"Cung cấp các dịch vụ ứng dụng."}]'::jsonb),
  ('2427144b-40e6-469c-a4ea-6c09289d2e63'::uuid, '12-D', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** NINH THUAN

Phương án nào sau đây KHÔNG ĐÚNG khi đề cập đến các cách hình thành thói quen ứng xử nhân văn trong không gian mạng?', '[{"key":"A","text":"Tự kiểm tra, cải thiện hành vi trực tiếp của mình."},{"key":"B","text":"Cẩn trọng với ngôn từ và cách viết."},{"key":"C","text":"Lắng nghe và tôn trọng ý kiến của người khác."},{"key":"D","text":"Đặt mình vào vị trí của người khác."}]'::jsonb),
  ('90c7c6f4-4a1c-4d1d-affc-c401ce7eb199'::uuid, '12-D', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** NINH THUAN

Một bạn học sinh khiếm thị, thường xuyên sử dụng công nghệ hỗ trợ để giao tiếp trên không gian mạng. Bạn học sinh này muốn tham gia một diễn đàn trực tuyến để chia sẻ kinh nghiệm và kết nối với những người có cùng hoàn cảnh. Công nghệ hỗ trợ nào sau đây giúp bạn học sinh đọc được nội dung của nhóm chat trực tuyến?', '[{"key":"A","text":"Trình đọc màn hình."},{"key":"B","text":"Nhận dạng giọng nói."},{"key":"C","text":"Bàn phím chữ nổi."},{"key":"D","text":"Phiên dịch ngôn ngữ kí hiệu."}]'::jsonb),
  ('107ea197-156c-40f4-a724-bf51fe4c57aa'::uuid, '12-D', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** NINH THUAN

Qua các trang mạng xã hội, em biết được tin tức đồng bào khu vực miền Trung đang chịu thiên tai nặng nề do lũ lụt. Là người biết ứng xử nhân văn trong không gian mạng em KHÔNG nên làm điều gì sau đây trên các trang mạng xã hội mà mình tham gia?', '[{"key":"A","text":"Lập một tổ chức từ thiện, trực tiếp quyên góp cho vùng bị thiên tai."},{"key":"B","text":"Vận động mọi người và trực tiếp ủng hộ vùng bị thiên tai."},{"key":"C","text":"Lan toả những hình ảnh về các hoạt động tình nguyện tại vùng bị thiên tai."},{"key":"D","text":"Chia sẻ chân thành sự đồng cảm của mình đối với đồng bào bị thiên tai."}]'::jsonb),
  ('41cbb6d9-fa0d-4560-a0a0-133fcb3fd4cb'::uuid, '12-D', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** NINH THUAN

Bạn đang lướt mạng xã hội và bắt gặp một bài đăng có nội dung tiêu cực, xúc phạm đến một người bạn của bạn. Bài đăng này nhận được nhiều bình luận đồng tình và chia sẻ. Bạn sẽ làm gì trong tình huống này?', '[{"key":"A","text":"Báo cáo bài đăng vi phạm với mạng xã hội."},{"key":"B","text":"Bỏ qua, không quan tâm đến bài đăng hoặc ẩn bài đăng."},{"key":"C","text":"Nhắn tin riêng cho bạn của bạn để chia sẻ và động viên."},{"key":"D","text":"Tham gia bình luận, chỉ trích người đăng bài và những người đồng tình."}]'::jsonb),
  ('c847ec58-c3a2-4c32-a3cf-261bfd095826'::uuid, '12-G', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** NINH THUAN

Nhóm nghề nào trong ngành công nghệ thông tin chịu trách nhiệm cung cấp hỗ trợ kỹ thuật cho người dùng?', '[{"key":"A","text":"Kĩ thuật viên CNTT."},{"key":"B","text":"Nhà phân tích hệ thống."},{"key":"C","text":"Quản trị mạng."},{"key":"D","text":"Kỹ sư phần mềm."}]'::jsonb),
  ('c710e925-cd34-4019-a575-44f19cdcf190'::uuid, '12-G', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** NINH THUAN

Những ngành học có liên quan tới nghề sửa chữa và bảo trì máy tính ở các bậc học tiếp theo là?', '[{"key":"A","text":"Công nghệ thông tin, Điện tử - Viễn thông."},{"key":"B","text":"Quản trị kinh doanh, Kế toán, Ngân hàng."},{"key":"C","text":"Xây dựng dân dụng và công nghiệp."},{"key":"D","text":"Công nghệ sinh học, Công nghệ thực phẩm."}]'::jsonb),
  ('cc3661fc-e0bc-4223-a783-a59597e0d249'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** QUANG NAM-Made 1201

Phương án nào dưới đây được tích hợp trí tuệ nhân tạo trong lĩnh vực giao thông?', '[{"key":"A","text":"Chuông báo cháy."},{"key":"B","text":"Điều khiển xe tự hành."},{"key":"C","text":"Máy quét mã vạch."},{"key":"D","text":"Điện thoại cảm ứng."}]'::jsonb),
  ('4501a11c-5fcf-44fa-ac32-9fcad6705f9b'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** QUANG NAM-Made 1201

Nhận dạng vân tay và khuôn mặt trên thiết bị điểm danh học sinh là ứng dụng của AI trong lĩnh vực nào?', '[{"key":"A","text":"Điều khiển tự động."},{"key":"B","text":"Dịch vụ khách hàng."},{"key":"C","text":"Tiện ích thông minh."},{"key":"D","text":"Thiết kế đồ họa."}]'::jsonb),
  ('2d3d3fc2-7066-4db7-a0bb-8d78ee705450'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** QUANG NAM-Made 1201

Trong mạng máy tính, Router có chức năng gì?', '[{"key":"A","text":"Phân phối địa chỉ IP tĩnh."},{"key":"B","text":"Định tuyến dữ liệu giữa các mạng."},{"key":"C","text":"Phát sóng Wi-Fi."},{"key":"D","text":"Kết nối các thiết bị ngoại vi."}]'::jsonb),
  ('ed8bf5ef-795b-4ea2-aad0-fea3a30d4146'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** QUANG NAM-Made 1201

Để tạo liên kết đến trang web báo Khoa học và đời sống, đoạn mã HTML nào sau đây là đúng?', '[{"key":"A","text":"<a href=\"https://khoahocdoisong.vn/\">Google</a>"},{"key":"B","text":"<a path=\"https://khoahocdoisong.vn/\">Google</a>"},{"key":"C","text":"<a link=\"https://khoahocdoisong.vn/\">Google</a>"},{"key":"D","text":"<a src=\"https://khoahocdoisong.vn/\">Google</a>"}]'::jsonb),
  ('5c1174dd-8a0b-41d7-a95a-3f6ddab1906f'::uuid, '12-D', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** QUANG NAM-Made 1201

Phương án nào dưới đây thể hiện trách nhiệm trong giao tiếp trên không gian mạng?', '[{"key":"A","text":"Tạo nội dung gây hiểu lầm để thu hút lượt tương tác."},{"key":"B","text":"Chỉ đọc thông tin mà không đóng góp ý kiến."},{"key":"C","text":"Tham gia các cuộc tranh luận trực tuyến với ngôn từ xúc phạm."},{"key":"D","text":"Chia sẻ thông tin chính xác và có nguồn gốc rõ ràng."}]'::jsonb),
  ('d649d0eb-d74e-4850-aabb-4a5be604106a'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** QUANG NAM-Made 1201

Lĩnh vực nào dưới đây nghiên cứu cách máy tính và con người giao tiếp với nhau?', '[{"key":"A","text":"Thị giác máy tính."},{"key":"B","text":"Học máy."},{"key":"C","text":"AI tạo sinh."},{"key":"D","text":"Xử lý ngôn ngữ tự nhiên."}]'::jsonb),
  ('4b7d031a-552b-4ccb-a58a-355c0824b74a'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** QUANG NAM-Made 1201

Địa chỉ IP 11001011 10100010 00101001 11110010 dưới dạng thập phân là:', '[{"key":"A","text":"235.197.80.264"},{"key":"B","text":"203.126.71.244"},{"key":"C","text":"230.178.52.166"},{"key":"D","text":"203.162.41.242"}]'::jsonb),
  ('a126d3b9-67ca-4e3e-a8bf-438b2d125f61'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** QUANG NAM-Made 1201

Hãy chọn phương án đúng. Trong HTML, thuộc tính được dùng để tạo ô nhập mật khẩu:', '[{"key":"A","text":"<input type=\"secure\">"},{"key":"B","text":"<input type=\"private\">"},{"key":"C","text":"<input type=\"password\">"},{"key":"D","text":"<input type=\"text\">"}]'::jsonb),
  ('8f955421-1329-49e1-a7d2-bba668479e1e'::uuid, '12-D', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** QUANG NAM-Made 1201

Khi thấy một người bạn trong lớp bị bắt nạt trên mạng xã hội, bạn sẽ xử lý tình huống này như thế nào để thể hiện sự hỗ trợ đúng cách và tránh làm sự việc trở nên nghiêm trọng hơn?', '[{"key":"A","text":"Chụp màn hình và đăng lên mạng để “bóc phốt” người bắt nạt."},{"key":"B","text":"Nhắn tin riêng để an ủi bạn và khuyên bạn báo cáo sự việc."},{"key":"C","text":"Bình luận phản bác gay gắt người bắt nạt công khai."},{"key":"D","text":"Phớt lờ để tránh rắc rối vì không phải chuyện của mình."}]'::jsonb),
  ('a5299cf2-8e1c-4bee-a67b-dcf9d6840224'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** QUANG NAM-Made 1201

Trong tương lai, điều gì có thể xảy ra nếu AI phát triển mà không có sự kiểm soát chặt chẽ?', '[{"key":"A","text":"AI có thể vượt khỏi tầm kiểm soát của con người."},{"key":"B","text":"AI không thể gây ra bất kỳ rủi ro nào."},{"key":"C","text":"AI sẽ chỉ mang lại lợi ích cho con người."},{"key":"D","text":"AI sẽ tự động điều chỉnh để tránh gây hại."}]'::jsonb),
  ('0335ac41-7f6e-454c-a8b6-eb52218dcacd'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** QUANG NAM-Made 1201

Một trang web sử dụng nhiều tệp CSS khác nhau, bao gồm style1.css, style2.css, và style3.css, được liên kết trong phần <head> như sau:
<link rel="stylesheet" href="style1.css">
<link rel="stylesheet" href="style2.css">
<link rel="stylesheet" href="style3.css">
Nếu tất cả các tệp này đều chứa khai báo sau cho thẻ <p> nhưng có màu sắc khác nhau, màu nào sẽ được áp dụng?
style1.css: p { color: red; }
style2.css: p { color: blue; }
style3.css: p { color: yellow; }', '[{"key":"A","text":"Màu đỏ (red) vì nó xuất hiện đầu tiên trong danh sách tệp CSS."},{"key":"B","text":"Không màu nào được áp dụng vì có xung đột giữa các tệp CSS."},{"key":"C","text":"Màu vàng (yellow) vì nó nằm trong tệp được tải sau cùng."},{"key":"D","text":"Màu xanh dương (blue) vì nó được khai báo ở giữa."}]'::jsonb),
  ('4182c5d9-f836-43d4-a3f7-9a245940d4b9'::uuid, '12-D', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Đề thi thử Quang Ninh 2025-DEP

Ý kiến nào sau đây là không phù hợp khi nói về kỹ năng giao tiếp trong không gian mạng?', '[{"key":"A","text":"Có thể cải thiện kỹ năng nói và viết vì được tự do thể hiện bản thân."},{"key":"B","text":"Có thể làm giảm kỹ năng viết, sai chính tả, sai ngữ pháp, viết tắt tùy tiện."},{"key":"C","text":"Có thể thiếu tập trung, bị phân tán, giảm hiệu quả tương tác."},{"key":"D","text":"Có thể giảm nhẹ các rào cản như tính nhút nhát, e dè ở bước đầu giao tiếp."}]'::jsonb),
  ('e93116a8-1315-4b0c-aa3a-d18d301e0113'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Đề thi thử Quang Ninh 2025-DEP

Đoạn mã HTML nào sau đây được sử dụng để chèn tệp video “video. mp4” nằm trong thư mục “media” vào trang web?', '[{"key":"A","text":"<video src=\"media/video.mp4\"></video>"},{"key":"B","text":"<source file=\"media/video.mp4\"></source>"},{"key":"C","text":"<embed video=\"media/video.mp4\"></embed>"},{"key":"D","text":"<media file=\"media/video.mp4\"></media>"}]'::jsonb),
  ('e4b63d83-6346-4561-abd6-85d7ad680b23'::uuid, '12-A', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Đề thi thử Quang Ninh 2025-DEP

Phương án nào sau đây là điểm khác biệt chính giữa AI mạnh (AI rộng) và AI yếu (AI hẹp)?', '[{"key":"A","text":"AI mạnh chỉ có thể thực hiện một số nhiệm vụ cụ thể, trong khi AI yếu có thể suy luận như con người."},{"key":"B","text":"AI yếu không cần con người hỗ trợ, trong khi AI mạnh cần sự hướng dẫn."},{"key":"C","text":"AI mạnh hoạt động hiệu quả hơn AI yếu trong mọi lĩnh vực."},{"key":"D","text":"AI mạnh có khả năng suy luận, lập kế hoạch và giải quyết vấn đề như con người, còn AI yếu chỉ thực hiện các nhiệm vụ cụ thể."}]'::jsonb),
  ('6dfcbd94-a405-487f-ade9-8cef24ef9fd5'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Đề thi thử Quang Ninh 2025-DEP

Khả năng nào sau đây giúp hệ thống AI có thể giao tiếp với con người bằng ngôn ngữ tự nhiên?', '[{"key":"A","text":"Khả năng giải quyết vấn đề."},{"key":"B","text":"Khả năng suy luận."},{"key":"C","text":"Khả năng hiểu ngôn ngữ."},{"key":"D","text":"Khả năng nhận thức được môi trường xung quanh."}]'::jsonb),
  ('95f310ea-caf3-404c-a881-1bd047dd7a3a'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Đề thi thử Quang Ninh 2025-DEP

Bộ chọn CSS sau:
input[type="checkbox"] {width: 20px; height: 20px; }
trong trang web sẽ áp dụng cho phần tử nào sau đây?', '[{"key":"A","text":"Chỉ các phần tử <input> có type=\"checkbox\"."},{"key":"B","text":"Chỉ các phần tử <input> có id=\"checkbox\"."},{"key":"C","text":"Chỉ các phần tử <input> có thuộc tính class=\"checkbox\"."},{"key":"D","text":"Tất cả các phần tử <input>."}]'::jsonb),
  ('683ef2fa-4d13-48aa-a9d5-78d6ad8d7c8a'::uuid, '11-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Đề thi thử Quang Ninh 2025-DEP

Phương án nào sau đây giúp tăng cường tính bảo mật thông tin bằng mật khẩu?', '[{"key":"A","text":"Thay đổi mật khẩu một lần duy nhất sau khi người dùng đăng nhập vào hệ thống lần đầu tiên."},{"key":"B","text":"Không được thay đổi mật khẩu để đảm bảo tính nhất quán."},{"key":"C","text":"Thường xuyên thay đổi mật khẩu."},{"key":"D","text":"Chỉ nên thay đổi mật khẩu khi nghi ngờ bị lộ."}]'::jsonb),
  ('b685e1cb-4cce-4458-a236-2109d59a4cb5'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Đề thi thử Quang Ninh 2025-DEP

Một trang web HTML có đoạn mã như sau:
<iframe src="https://www.example.com" width="800" height="600"></iframe>
Phương án nào sau đây mô tả đúng kết quả thực hiện đoạn mã trên?', '[{"key":"A","text":"Không có lỗi, trang web sẽ hiển thị bình thường trong mọi trường hợp."},{"key":"B","text":"Không có lỗi nhưng nội dung trang web có thể không hiển thị nếu trang đích chặn nhúng."},{"key":"C","text":"Xảy ra lỗi vì thuộc tính width và height không được thiết lập đúng cách."},{"key":"D","text":"Xảy ra lỗi vì thuộc tính src không hợp lệ để nhúng trang web vào <iframe>."}]'::jsonb),
  ('601be002-8ba8-4318-aa64-87993f8d9ebe'::uuid, '12-F', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Đề thi thử Quang Ninh 2025-DEP

Phương án nào sau đây là kết quả hiển thị của trình duyệt khi thực hiện đoạn mã HTML?
<head>
<style>
p { font-size: 12px; font-weight: bold; color: red; }
</style>
</head>
<body>
<p>CSS rất quan trọng!</p>
</body>', '[{"key":"A","text":"Dòng chữ “CSS rất quan trọng!” màu đỏ, không in đậm, kích thước 12px."},{"key":"B","text":"Dòng chữ “CSS rất quan trọng!” màu đỏ, in đậm, kích thước 12px."},{"key":"C","text":"Dòng chữ “CSS rất quan trọng!” màu đỏ, kích thước mặc định."},{"key":"D","text":"Dòng chữ “CSS rất quan trọng!” màu mặc định, in đậm, kích thước 12px."}]'::jsonb),
  ('6edb0ba3-68dd-4e36-a035-2f71193c1aac'::uuid, '12-F', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Đề thi thử Quang Ninh 2025-DEP

Đoạn mã HTML nào sau đây phù hợp để tạo một trường nhập địa chỉ email trong biểu mẫu?', '[{"key":"A","text":"<input type=\"text\" name=\"email\">"},{"key":"B","text":"<input type=\"password\" name=\"email\">"},{"key":"C","text":"<input type=\"email\" name=\"email\">"},{"key":"D","text":"<textarea name=\"email\"></textarea>"}]'::jsonb),
  ('2fd430ef-2ae0-45c1-a0ec-c5b38027d79f'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Đề thi thử Quang Ninh 2025-DEP

Phương án nào sau đây là phát biểu đúng nhất về mạng LAN?', '[{"key":"A","text":"Mạng cục bộ kết nối trong phạm vi nhỏ như trường học, cơ quan."},{"key":"B","text":"Mạng truyền thông tin qua sóng vệ tinh."},{"key":"C","text":"Mạng kết nối không dây trên phạm vi rộng."},{"key":"D","text":"Mạng diện rộng bao phủ toàn cầu."}]'::jsonb),
  ('5a9fb382-0d61-4ba8-a1a3-f8a79b4cc275'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** SON LA-L2 MON TIN HOC

Phát biểu “Các công cụ AI tạo sinh có thể tạo ra những nội dung giả giống như thật” thể hiện cảnh báo nào sau đây về ứng dụng AI?', '[{"key":"A","text":"Vi phạm quyền riêng tư."},{"key":"B","text":"Áp lực mất việc làm đối với con người."},{"key":"C","text":"Đe doạ an ninh hệ thống."},{"key":"D","text":"Xuất hiện các hình thức lừa đảo thông qua không gian mạng."}]'::jsonb),
  ('eebb091c-7878-4452-aac3-b819fa86ce92'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** SON LA-L2 MON TIN HOC

Cần định dạng cho tất cả thẻ đoạn văn bản <p> trong một trang web có các đặc điểm sau:
Màu nền của khung bao quanh đoạn văn bản là màu xanh lá (#2ecc71).
Khoảng cách giữa hộp bao quanh đoạn văn bản và các phần tử xung quanh là 40px. Đoạn mã CSS nào sau đây phù hợp nhất để thực hiện công việc trên?', '[{"key":"A","text":"p {background: #2ecc71; padding: 40px;}"},{"key":"B","text":"p {background: #2ecc71; margin: 40px;}"},{"key":"C","text":"p {color: #2ecc71; padding: 40px;}"},{"key":"D","text":"p {background-colors: #2ecc71; margin: 40px;}"}]'::jsonb),
  ('344f3caa-4422-4264-a9b4-0f5b78a8c1ca'::uuid, '12-D', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** SON LA-L2 MON TIN HOC

Giao tiếp qua không gian mạng có thể đồng bộ hoặc không đồng bộ. Giao tiếp đồng bộ có nghĩa là gì?', '[{"key":"A","text":"Tin nhắn được lưu trữ để tham khảo sau này."},{"key":"B","text":"Thông tin không được đáp lại ngay lập tức."},{"key":"C","text":"Hai bên trao đổi ngay lập tức."},{"key":"D","text":"Giao tiếp không qua mạng."}]'::jsonb),
  ('625a5b35-ecff-4b91-aa17-357a0889b4f4'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** SON LA-L2 MON TIN HOC

Cáp quang truyền tín hiệu ánh sáng, vậy lõi của nó làm bằng chất liệu nào dưới đây?', '[{"key":"A","text":"Chất dẫn điện."},{"key":"B","text":"Kim loại."},{"key":"C","text":"Nhựa tổng hợp hoặc sợi thủy tinh."},{"key":"D","text":"Sợi thuỷ tinh."}]'::jsonb),
  ('42fd7496-c711-401d-a169-6e949460893f'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** SON LA-L2 MON TIN HOC

Định dạng (định kiểu) CSS nào sau đây được sử dụng để đặt màu nền của phần tử <p> là màu xám?', '[{"key":"A","text":"p {bg-color:gray;}"},{"key":"B","text":"p {backgroud:gray;}"},{"key":"C","text":"p {background-color:gray;}."},{"key":"D","text":"p {color:gray;}."}]'::jsonb),
  ('78d20ce7-0dd9-4ff0-ae88-7bd7ef6c1aa5'::uuid, '12-G', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** SON LA-L2 MON TIN HOC

Kiểm thử viên phần mềm chịu trách nhiệm chính trong việc gì?', '[{"key":"A","text":"Thiết kế giao diện người dùng."},{"key":"B","text":"Chạy thử phần mềm để tìm lỗi."},{"key":"C","text":"Quản lý dự án phát triển phần mềm."},{"key":"D","text":"Viết mã nguồn cho phần mềm."}]'::jsonb),
  ('dca854a0-2b03-41a7-abae-1051c97a3486'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** SON LA-L2 MON TIN HOC

Muốn tô màu vàng cho nền của nội dung văn bản trong HTML, sử dụng phần tử nào?', '[{"key":"A","text":"<em>"},{"key":"B","text":"<strong>"},{"key":"C","text":"<mark>"},{"key":"D","text":"<input>"}]'::jsonb),
  ('5997fb6a-146b-4dc9-aab4-06d6b18e9048'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** SON LA-L2 MON TIN HOC

Thiết bị nào sau đây cung cấp kết nối Wi-Fi trong mạng cục bộ?', '[{"key":"A","text":"Máy chiếu."},{"key":"B","text":"Access Point (AP)."},{"key":"C","text":"Máy in."},{"key":"D","text":"Loa."}]'::jsonb),
  ('8822b144-491d-486a-a8e5-fbc9eeb61fe2'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** SON LA-L2 MON TIN HOC

Khi người dùng gõ sai một đoạn văn bản, phần mềm soạn thảo tự động gạch chân từ bị sai và đề xuất một số từ thay thế. Hành động này thể hiện ứng dụng nào của AI?', '[{"key":"A","text":"Nhận dạng chữ viết tay."},{"key":"B","text":"Trợ lí ảo trong soạn thảo."},{"key":"C","text":"Hệ chuyên gia về chính tả."},{"key":"D","text":"Xử lí ngôn ngữ tự nhiên."}]'::jsonb),
  ('47c160b9-41ae-4d71-a8c5-84a8d566e105'::uuid, '12-D', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** SON LA-L2 MON TIN HOC

Khi tham gia thế giới ảo, hành vi nào sau đây được coi là nhân văn?', '[{"key":"A","text":"Gây mất trật tự và quấy rối trên mạng."},{"key":"B","text":"Tấn công và đe doạ người khác."},{"key":"C","text":"Đồng cảm và hỗ trợ người khác."},{"key":"D","text":"Khinh bỉ và chế nhạo người khác."}]'::jsonb),
  ('402d9276-8564-4f86-a3fb-3b4fb2ac7932'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** SON LA-L2 MON TIN HOC

Để liệt kê danh sách các môn học, đoạn mã lệnh HTML nào sau đây đúng?', '[{"key":"A","text":"<ol><il>Toán</il><il>Vật lí</il><il>Hóa học</il></ol>"},{"key":"B","text":"<ul><ol>Toán</ol><ol>Vật lí</ol><ol>Hóa học</ol></ul>"},{"key":"C","text":"<ol><li>Toán</li><li>Vật lí</li><li>Hóa học</li></ol>"},{"key":"D","text":"<ul><li>Toán, Vật lí, Hóa học</li></ul>"}]'::jsonb),
  ('805492ca-8215-4f76-a1cc-c0f4f0646add'::uuid, '12-G', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** SON LA-L2 MON TIN HOC

Nhiệm vụ nào không thuộc về kĩ sư an toàn thông tin?', '[{"key":"A","text":"Tư vấn an toàn thông tin cho bộ phận phát triển phần cứng và phần mềm."},{"key":"B","text":"Tạo và chỉnh sửa nội dung website."},{"key":"C","text":"Sử dụng công cụ theo dõi và báo động khi có tín hiệu đáng ngờ."},{"key":"D","text":"Thiết lập và hướng dẫn các quy định an toàn thông tin cho người dùng."}]'::jsonb),
  ('fdf7b99f-2f7b-4c0f-a27d-601894cae82e'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** TRA VINH

Trong các khai báo cấu trúc văn bản HTML sau, khai báo nào dưới đây đúng cú pháp?', '[{"key":"A","text":"<html><body><head><title></title></head></body></html>."},{"key":"B","text":"<html><head><title></title></head><body></body></html>."},{"key":"C","text":"<html><head><title<body></body>></title></head></html>."},{"key":"D","text":"<html><head</head><body>><title></title></body></html>."}]'::jsonb),
  ('37ed55a6-f822-4bc2-a009-1efba75f45d3'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** TRA VINH

Phát biểu nào sau đây là đúng về đoạn mã HTML tạo siêu liên kết sau?
<a href = ""> Trang web </a>', '[{"key":"A","text":"Đúng cú pháp, tuy nhiên khi nhấp chuột không chuyển đến vị trí khác."},{"key":"B","text":"Thừa thẻ đóng a."},{"key":"C","text":"Thiếu giá trị cho thuộc tính href trong thẻ a."},{"key":"D","text":"URL không đúng."}]'::jsonb),
  ('c71fa3b4-e846-40e4-a9d4-f26042ca61aa'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** TRA VINH

Khi học sinh gặp khó khăn trong việc hiểu bài học, phương pháp nào dưới đây là cách sử dụng AI hiệu quả để hỗ trợ việc học?', '[{"key":"A","text":"Nhờ AI làm toàn bộ bài tập mà không cần tự làm."},{"key":"B","text":"Sử dụng AI để sao chép bài giải và nộp mà không học."},{"key":"C","text":"Dùng AI để giải thích và cung cấp các ví dụ bổ sung về vấn đề học tập."},{"key":"D","text":"Sử dụng AI để thay thế hoàn toàn việc học từ thầy cô và bạn bè."}]'::jsonb),
  ('a269b439-2d09-43a9-a9f9-aa7ec6ffd76d'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** TRA VINH

Thiết bị nào sau đây được sử dụng để kết nối các mạng LAN với nhau?', '[{"key":"A","text":"Access point."},{"key":"B","text":"Switch."},{"key":"C","text":"Firewall."},{"key":"D","text":"Router."}]'::jsonb),
  ('9d9f8972-b314-4308-ab58-8f066e8bcd93'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** TRA VINH

Một bạn học sinh cần thực hiện in bài làm của mình thông qua một máy in đã được chia sẻ trong mạng LAN ở phòng thực hành Tin học. Các bước bạn học sinh đã thực hiện bao gồm:
Bước 1: Kết nối máy tính vào mạng phù hợp; Bước 2: Tìm máy trong mạng;
Bước 3: Thêm máy in; Bước 4:
Bước 5: Kiểm tra kết nối và in thử.
Phương án nào sau đây là phù hợp nhất để điền vào Bước 4?', '[{"key":"A","text":"Lựa chọn thư mục cần chia sẻ."},{"key":"B","text":"Đặt máy tính gần máy in."},{"key":"C","text":"Cài đặt driver máy in (nếu chưa cài đặt)."},{"key":"D","text":"Kết nối máy tính với Access Point."}]'::jsonb),
  ('37feb18e-720c-45ca-a2ae-4f87f1961270'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** TRA VINH

Tên miền của website www.edu.net.vn do nước nào sau đây quản lý?', '[{"key":"A","text":"Pháp."},{"key":"B","text":"Mỹ."},{"key":"C","text":"Việt Nam."},{"key":"D","text":"Trung Quốc."}]'::jsonb),
  ('2b6e86f5-d3c2-45d2-ae18-61a3072cee62'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** TRA VINH

Mạng LAN viết tắt của từ Local Area Network. Phương án nào sau đây là đúng khi nói về mạng LAN?', '[{"key":"A","text":"Là mạng diện rộng được dùng trong khu vực rộng lớn, tốc độ truyền tải cao."},{"key":"B","text":"Là mạng toàn cầu được dùng trong kết nối toàn thế giới, tốc độ truyền tải cao."},{"key":"C","text":"Là mạng cục bộ được dùng trong khu vực giới hạn nhất định, tốc độ truyền tải trung bình -thấp."},{"key":"D","text":"Là mạng cục bộ được dùng trong khu vực giới hạn nhất định, tốc độ truyền tải cao."}]'::jsonb),
  ('250e5665-7b46-4507-aee0-4a6848d76250'::uuid, '12-D', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** TRA VINH

Khi đọc được một bài viết hoặc thông tin có thể là tin đồn hoặc tin giả trên mạng xã hội, hành nào thể hiện tính nhân văn?', '[{"key":"A","text":"Phản bác và chỉ trích tác giả của bài viết."},{"key":"B","text":"Kiểm tra và xác minh thông tin trước khi chia sẻ."},{"key":"C","text":"Phản ứng mạnh mẽ và kêu gọi mọi người cùng phản bác."},{"key":"D","text":"Lan truyền thông tin mà không cần xác nhận tính chính xác."}]'::jsonb),
  ('d9970792-c2b3-4b8f-a13a-b7c83294cc9f'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** TRA VINH

Giao thức nào sau đây dùng để truyền tải tệp giữa máy tính và máy chủ?', '[{"key":"A","text":"FPT."},{"key":"B","text":"tcp/ip."},{"key":"C","text":"hTtP."},{"key":"D","text":"ftp."}]'::jsonb),
  ('214bb9fd-f58b-4a08-ac46-f09e7eec8b8f'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** TRA VINH

Đoạn mã (văn bản) HTML nào sau đây phù hợp để chèn tệp ảnh mon_ngon.jpg vào một trang web?', '[{"key":"A","text":"<img url=\"mon_ngon.jpg\" alt=\"Mô tả ảnh\">."},{"key":"B","text":"<image src=\"mon_ngon.jpg\" alt=\"Mô tả ảnh\">."},{"key":"C","text":"<image link=\"mon_ngon.jpg\" alt=\"Món ngon nhất\">."},{"key":"D","text":"<img src=\"mon_ngon.jpg\" alt=\"Món ngon nhất\">."}]'::jsonb),
  ('bc321b28-dac1-4112-a001-37483c1d33c3'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** TRA VINH

Với sự phát triển của AI, trong tương lai việc làm nào sau đây có thể KHÔNG cần con người thực hiện?', '[{"key":"A","text":"Bác sĩ tâm lí."},{"key":"B","text":"Vận động viên."},{"key":"C","text":"Giáo viên."},{"key":"D","text":"Nhân viên tư vấn."}]'::jsonb),
  ('dccefe25-66d8-4683-a6ed-8793e84ebf19'::uuid, '12-G', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** thi thử HN 24-25-AZOTA

Một vị trí việc làm yêu cầu: biết thiết kế, lắp đặt và quản trị được hệ thống mạng máy tính và đảm bảo hệ thống làm việc hiệu quả, bảo mật và an toàn. Vị trí việc làm này thuộc nhóm ngành nghề nào sau đây?', '[{"key":"A","text":"Nghề sửa chữa bảo trì máy tính."},{"key":"B","text":"Lập trình viên."},{"key":"C","text":"Quản trị và bảo trì hệ thống."},{"key":"D","text":"Phân tích và thiết kế."}]'::jsonb),
  ('02f14f9e-49ed-4e26-adb6-74318de430fd'::uuid, '12-D', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** thi thử HN 24-25-AZOTA

Khi tham gia giao tiếp trên không gian mạng, em nên tránh những hành vi nào sau đây?', '[{"key":"A","text":"Lan tỏa những hình ảnh đẹp về quê hương, đất nước."},{"key":"B","text":"Thảo luận về các vấn đề trong xã hội một cách có văn hóa."},{"key":"C","text":"Tôn trọng sự khác biệt trong quan điểm của mỗi người."},{"key":"D","text":"Chia sẻ những tin đồn chưa có kiểm chứng."}]'::jsonb),
  ('5926897b-ac4c-4c54-a791-7589c077b261'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** thi thử HN 24-25-AZOTA

Mạng xã hội hiện nay sử dụng công nghệ AI để đề xuất những sản phẩm theo nhu cầu của người dùng. Khi sử dụng mạng xã hội đó, người dùng có nguy cơ gì?', '[{"key":"A","text":"Ảnh hưởng quyền riêng tư."},{"key":"B","text":"Áp lực thất nghiệp."},{"key":"C","text":"Không có bất kì rủi ro."},{"key":"D","text":"Không mua được sản phẩm theo ý muốn."}]'::jsonb),
  ('902ce8f1-5801-444a-af07-bf5fe8b24c6b'::uuid, '12-D', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** thi thử HN 24-25-AZOTA

Đâu là hành vi ứng xử chưa thể hiện tính nhân văn khi giao tiếp trong không gian mạng?', '[{"key":"A","text":"Tôn trọng quyền riêng tư và quan điểm cá nhân của người khác."},{"key":"B","text":"Sử dụng ngôn từ đúng mực trong giao tiếp."},{"key":"C","text":"Bình tĩnh lắng nghe và thấu hiểu những khó khăn mà đối phương đang gặp phải."},{"key":"D","text":"Chê bai, công kích việc làm của người khác."}]'::jsonb),
  ('54f4790c-20e0-4c64-a210-b66026ebd511'::uuid, '12-F', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** thi thử HN 24-25-AZOTA

Cho mẫu định dạng CSS sau:
<style>
hl {color: red; font-style: italic;} hl {color: blue;}
</style>
Phương án nào dưới đây nêu đúng kết quả định dạng của mẫu định dạng trên các phần tử h1?', '[{"key":"A","text":"Các phần tử h1 có chữ màu xanh, in nghiêng, không in đậm."},{"key":"B","text":"Các phần tử h1 có chữ màu xanh, in nghiêng, in đậm."},{"key":"C","text":"Các phần tử h1 có chữ màu xanh, in đậm."},{"key":"D","text":"Các phần tử h1 có chữ màu đỏ, in nghiêng."}]'::jsonb),
  ('c8a704db-8d39-4a88-a91d-f897a609d5d1'::uuid, '12-F', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** thi thử HN 24-25-AZOTA

Trong HTML, khi tạo biểu mẫu sự khác biệt giữa type="password" và type="text" của thẻ <input> là gì?', '[{"key":"A","text":"type=\"password\" chỉ có thể sử dụng trong trình duyệt Google Chrome."},{"key":"B","text":"type=\"password\" chỉ để nhập số; type=\"text\" chỉ để nhập chữ cái."},{"key":"C","text":"type=\"password\" hiển thị kí tự nhập vào dưới dạng dấu chấm hoặc dấu sao; type=\"text\" hiển thị nội dung nhập vào bình thường."},{"key":"D","text":"type=\"password\" tự động mã hóa dữ liệu khi gửi đi; type=\"text\" không mã hoá dữ liệu."}]'::jsonb),
  ('c0fcd845-e13e-4e6d-af52-affd91f53970'::uuid, '12-D', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** thi thử HN 24-25-AZOTA

Phương án nào dưới đây thể hiện tính nhân văn khi kêu gọi bạn bè tham gia bình chọn cho cá nhân trong một cuộc thi hùng biện trực tuyến?', '[{"key":"A","text":"Bình luận tiêu cực vào bài thi của đối thủ."},{"key":"B","text":"Tạo nhiều tài khoản ảo để tự bình chọn cho bản thân."},{"key":"C","text":"Nhắn tin nhiều lần cho mọi người nhờ bình chọn."},{"key":"D","text":"Đăng bài viết lên mạng xã hội, chia sẻ link bình chọn để bạn bè tự nguyện ủng hộ."}]'::jsonb),
  ('9c786349-e15b-4db0-a652-dd7dd94d4a97'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** thi thử HN 24-25-AZOTA

Mô tả nào sau đây là đúng về chức năng của thiết bị Router?', '[{"key":"A","text":"Kết nối các thiết bị trong cùng một LAN nhưng không thể kết nối với mạng Internet."},{"key":"B","text":"Mã hóa dữ liệu để bảo mật thông tin khi truyền trên mạng."},{"key":"C","text":"Chuyển tiếp dữ liệu giữa các mạng LAN khác nhau và định tuyến gói tin đến đúng đích."},{"key":"D","text":"Lưu trữ dữ liệu tạm thời và cung cấp quyền truy cập từ xa vào mạng nội bộ."}]'::jsonb),
  ('888d1ad5-07d4-4ac2-a5c9-c941ca30020f'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** thi thử HN 24-25-AZOTA

Trong HTML, phương án nào sau đây để tạo liên kết đến trang web của Sở Giáo dục và Đào tạo Hà Nội có địa chỉ https://hanoi.edu.vn?', '[{"key":"A","text":"<a url = “https://hanoi.edu.vn”>SỞ Giáo dục và Đào tạo Hà Nội</a>"},{"key":"B","text":"<a href = “https://hanoi.edu.vn”>SỞ Giáo dục và Đào tạo Hà Nội </a>"},{"key":"C","text":"<a src = “https://hanoi.edu.vn”>SỞ Giáo dục và Đào tạo Hà Nội</a>"},{"key":"D","text":"<a link = “https://hanoi.edu.vn”>SỞ Giáo dục và Đào tạo Hà Nội</a>"}]'::jsonb),
  ('62294239-3c3e-43ef-a309-d933725be3e5'::uuid, '12-B', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** thi thử HN 24-25-AZOTA

Phát biểu nào sau đây mô tả sự khác biệt chính giữa giao thức TCP và IP?', '[{"key":"A","text":"TCP xác định địa chỉ IP của thiết bị trong mạng, còn IP kiểm soát tốc độ truyền dữ liệu."},{"key":"B","text":"IP chịu trách nhiệm chia nhỏ dữ liệu thành các gói tin đánh dấu địa chỉ cho chúng, trong khi TCP định tuyến các gói tin đến đúng đích."},{"key":"C","text":"TCP chịu trách nhiệm chia nhỏ dữ liệu thành các gói tin, trong khi IP định tuyến các gói tin đến đúng đích."},{"key":"D","text":"IP đảm bảo dữ liệu được truyền nguyên vẹn, còn TCP chỉ định địa chỉ cho thiết bị đích."}]'::jsonb)
) AS v(id, topic_code, question_type, cognitive_level, track, content_md, options)
JOIN public.topics t ON t.code = v.topic_code
ON CONFLICT (id) DO NOTHING;

INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
SELECT v.question_id, v.correct_answer, v.explanation_md
FROM (VALUES
  ('e9594e0b-8f88-4349-a940-5806484db6ac'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Màu xanh lá, font Arial, cỡ chữ 18px, đậm.'),
  ('64502fce-8108-45e9-ac55-8284b8d6359d'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Là hệ thống do con người xây dựng và lập trình nhằm giúp máy tính có thể thực hiện các hành vi thông minh như con người.'),
  ('f6b63b6f-1e78-4a39-a715-2d818de1d3b1'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Nhắn tin hỏi người đó là ai, nếu quen thì mới trả lời tin nhắn.'),
  ('605deb96-dfac-4d67-a551-d000d2e56e41'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Switch.'),
  ('6118bf8d-7c2e-4d2d-a668-417fd03eeb8e'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Thông tin cá nhân có thể dễ dàng bị lộ hoặc mất.'),
  ('ad1dae9f-63eb-49ca-ad3e-a1af6cd7e7ce'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Cùng dùng chung một giao thức mạng.'),
  ('69903a54-a38f-4996-a6c6-b71cf795921e'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Phê phán và phản đối những việc xấu, người xấu.'),
  ('3773ee9c-02ed-44dc-aa75-fe4b9dee55bd'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Repeater wifi.'),
  ('d470b23d-9e2c-4c82-ab6c-a617ce3ad2ec'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Bạn P gửi lời cảm ơn và nhờ bạn X giải thích lại cách giải để mình hiểu rõ hơn.'),
  ('6c7193e5-9281-410f-a216-e0699f637f00'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Là giao thức truyền tải dữ liệu theo đúng thứ tự từ nguồn đến đích, xác định cách chia dữ liệu thành các gói, kiểm tra tính toàn vẹn của dữ liệu và quản lý việc truyền lại dữ liệu nếu cần.'),
  ('1b098ce5-573b-4916-a925-4f5646b8c42d'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: <table> <tr><th> tiêu đề 1</th> <th>tiêu đề 2</th> </tr> <tr> <td> nội dung 1 </td><td>nội dung 2 </td> </tr> </table>.'),
  ('6fe4729f-30c9-49cf-a571-ab35dbae3f7d'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: TCP/IP.'),
  ('8d01662d-f3be-4b37-aa65-b241629e1a8e'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: <strong> Nội dung </strong>.'),
  ('ba7d09c4-8aad-42ac-a2ec-e0f66c333903'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Khả năng xử lý tình huống.'),
  ('6517d98c-4b87-4a3d-a65a-e83a75f4e41d'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: ChatGPT là ví dụ về AI mạnh.'),
  ('bec4b184-bb82-40b8-a72a-2498060405bb'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Tạo ra thuốc chữa bệnh theo yêu cầu.'),
  ('ebcb4ba1-f695-457d-af79-d31a70183fdf'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Mạng cục bộ không dây.'),
  ('15db82dd-04b1-4105-a04e-b5ead055c030'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: WLAN là mạng cục bộ sử dụng công nghệ không dây, cho phép kết nối các thiết bị mà không cần sử dụng dây cáp.'),
  ('b8dbb337-32c7-43d4-af28-42364be00c5b'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: 13 dây cáp quang.'),
  ('d1e3c750-9eee-4f40-a1af-334561950db2'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Mã hóa và bảo mật dữ liệu.'),
  ('2427144b-40e6-469c-a4ea-6c09289d2e63'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Tự kiểm tra, cải thiện hành vi trực tiếp của mình.'),
  ('90c7c6f4-4a1c-4d1d-affc-c401ce7eb199'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Trình đọc màn hình.'),
  ('107ea197-156c-40f4-a724-bf51fe4c57aa'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Lập một tổ chức từ thiện, trực tiếp quyên góp cho vùng bị thiên tai.'),
  ('41cbb6d9-fa0d-4560-a0a0-133fcb3fd4cb'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Báo cáo bài đăng vi phạm với mạng xã hội.'),
  ('c847ec58-c3a2-4c32-a3cf-261bfd095826'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Kĩ thuật viên CNTT.'),
  ('c710e925-cd34-4019-a575-44f19cdcf190'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Công nghệ thông tin, Điện tử - Viễn thông.'),
  ('cc3661fc-e0bc-4223-a783-a59597e0d249'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Điều khiển xe tự hành.'),
  ('4501a11c-5fcf-44fa-ac32-9fcad6705f9b'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Tiện ích thông minh.'),
  ('2d3d3fc2-7066-4db7-a0bb-8d78ee705450'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Định tuyến dữ liệu giữa các mạng.'),
  ('ed8bf5ef-795b-4ea2-aad0-fea3a30d4146'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: <a href="https://khoahocdoisong.vn/">Google</a>'),
  ('5c1174dd-8a0b-41d7-a95a-3f6ddab1906f'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Chia sẻ thông tin chính xác và có nguồn gốc rõ ràng.'),
  ('d649d0eb-d74e-4850-aabb-4a5be604106a'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Xử lý ngôn ngữ tự nhiên.'),
  ('4b7d031a-552b-4ccb-a58a-355c0824b74a'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: 203.162.41.242'),
  ('a126d3b9-67ca-4e3e-a8bf-438b2d125f61'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: <input type="password">'),
  ('8f955421-1329-49e1-a7d2-bba668479e1e'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Nhắn tin riêng để an ủi bạn và khuyên bạn báo cáo sự việc.'),
  ('a5299cf2-8e1c-4bee-a67b-dcf9d6840224'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: AI có thể vượt khỏi tầm kiểm soát của con người.'),
  ('0335ac41-7f6e-454c-a8b6-eb52218dcacd'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Màu vàng (yellow) vì nó nằm trong tệp được tải sau cùng.'),
  ('4182c5d9-f836-43d4-a3f7-9a245940d4b9'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Có thể cải thiện kỹ năng nói và viết vì được tự do thể hiện bản thân.'),
  ('e93116a8-1315-4b0c-aa3a-d18d301e0113'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: <video src="media/video.mp4"></video>'),
  ('e4b63d83-6346-4561-abd6-85d7ad680b23'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: AI mạnh có khả năng suy luận, lập kế hoạch và giải quyết vấn đề như con người, còn AI yếu chỉ thực hiện các nhiệm vụ cụ thể.'),
  ('6dfcbd94-a405-487f-ade9-8cef24ef9fd5'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Khả năng hiểu ngôn ngữ.'),
  ('95f310ea-caf3-404c-a881-1bd047dd7a3a'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Chỉ các phần tử <input> có type="checkbox".'),
  ('683ef2fa-4d13-48aa-a9d5-78d6ad8d7c8a'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Thường xuyên thay đổi mật khẩu.'),
  ('b685e1cb-4cce-4458-a236-2109d59a4cb5'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Không có lỗi nhưng nội dung trang web có thể không hiển thị nếu trang đích chặn nhúng.'),
  ('601be002-8ba8-4318-aa64-87993f8d9ebe'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Dòng chữ “CSS rất quan trọng!” màu đỏ, in đậm, kích thước 12px.'),
  ('6edb0ba3-68dd-4e36-a035-2f71193c1aac'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: <input type="email" name="email">'),
  ('2fd430ef-2ae0-45c1-a0ec-c5b38027d79f'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Mạng cục bộ kết nối trong phạm vi nhỏ như trường học, cơ quan.'),
  ('5a9fb382-0d61-4ba8-a1a3-f8a79b4cc275'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Xuất hiện các hình thức lừa đảo thông qua không gian mạng.'),
  ('eebb091c-7878-4452-aac3-b819fa86ce92'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: p {color: #2ecc71; padding: 40px;}'),
  ('344f3caa-4422-4264-a9b4-0f5b78a8c1ca'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Hai bên trao đổi ngay lập tức.'),
  ('625a5b35-ecff-4b91-aa17-357a0889b4f4'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Chất dẫn điện.'),
  ('42fd7496-c711-401d-a169-6e949460893f'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: p {color:gray;}.'),
  ('78d20ce7-0dd9-4ff0-ae88-7bd7ef6c1aa5'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Chạy thử phần mềm để tìm lỗi.'),
  ('dca854a0-2b03-41a7-abae-1051c97a3486'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: <mark>'),
  ('5997fb6a-146b-4dc9-aab4-06d6b18e9048'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Access Point (AP).'),
  ('8822b144-491d-486a-a8e5-fbc9eeb61fe2'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Xử lí ngôn ngữ tự nhiên.'),
  ('47c160b9-41ae-4d71-a8c5-84a8d566e105'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Đồng cảm và hỗ trợ người khác.'),
  ('402d9276-8564-4f86-a3fb-3b4fb2ac7932'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: <ol><li>Toán</li><li>Vật lí</li><li>Hóa học</li></ol>'),
  ('805492ca-8215-4f76-a1cc-c0f4f0646add'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Tạo và chỉnh sửa nội dung website.'),
  ('fdf7b99f-2f7b-4c0f-a27d-601894cae82e'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: <html><head><title></title></head><body></body></html>.'),
  ('37ed55a6-f822-4bc2-a009-1efba75f45d3'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Đúng cú pháp, tuy nhiên khi nhấp chuột không chuyển đến vị trí khác.'),
  ('c71fa3b4-e846-40e4-a9d4-f26042ca61aa'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Dùng AI để giải thích và cung cấp các ví dụ bổ sung về vấn đề học tập.'),
  ('a269b439-2d09-43a9-a9f9-aa7ec6ffd76d'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Switch.'),
  ('9d9f8972-b314-4308-ab58-8f066e8bcd93'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Cài đặt driver máy in (nếu chưa cài đặt).'),
  ('37feb18e-720c-45ca-a2ae-4f87f1961270'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Việt Nam.'),
  ('2b6e86f5-d3c2-45d2-ae18-61a3072cee62'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Là mạng cục bộ được dùng trong khu vực giới hạn nhất định, tốc độ truyền tải cao.'),
  ('250e5665-7b46-4507-aee0-4a6848d76250'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Kiểm tra và xác minh thông tin trước khi chia sẻ.'),
  ('d9970792-c2b3-4b8f-a13a-b7c83294cc9f'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: ftp.'),
  ('214bb9fd-f58b-4a08-ac46-f09e7eec8b8f'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: <img src="mon_ngon.jpg" alt="Món ngon nhất">.'),
  ('bc321b28-dac1-4112-a001-37483c1d33c3'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Nhân viên tư vấn.'),
  ('dccefe25-66d8-4683-a6ed-8793e84ebf19'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Quản trị và bảo trì hệ thống.'),
  ('02f14f9e-49ed-4e26-adb6-74318de430fd'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Chia sẻ những tin đồn chưa có kiểm chứng.'),
  ('5926897b-ac4c-4c54-a791-7589c077b261'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Ảnh hưởng quyền riêng tư.'),
  ('902ce8f1-5801-444a-af07-bf5fe8b24c6b'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Chê bai, công kích việc làm của người khác.'),
  ('54f4790c-20e0-4c64-a210-b66026ebd511'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Các phần tử h1 có chữ màu xanh, in nghiêng, in đậm.'),
  ('c8a704db-8d39-4a88-a91d-f897a609d5d1'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: type="password" hiển thị kí tự nhập vào dưới dạng dấu chấm hoặc dấu sao; type="text" hiển thị nội dung nhập vào bình thường.'),
  ('c0fcd845-e13e-4e6d-af52-affd91f53970'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Đăng bài viết lên mạng xã hội, chia sẻ link bình chọn để bạn bè tự nguyện ủng hộ.'),
  ('9c786349-e15b-4db0-a652-dd7dd94d4a97'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Chuyển tiếp dữ liệu giữa các mạng LAN khác nhau và định tuyến gói tin đến đúng đích.'),
  ('888d1ad5-07d4-4ac2-a5c9-c941ca30020f'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: <a href = “https://hanoi.edu.vn”>SỞ Giáo dục và Đào tạo Hà Nội </a>'),
  ('62294239-3c3e-43ef-a309-d933725be3e5'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: TCP chịu trách nhiệm chia nhỏ dữ liệu thành các gói tin, trong khi IP định tuyến các gói tin đến đúng đích.')
) AS v(question_id, correct_answer, explanation_md)
JOIN public.questions q ON q.id = v.question_id
ON CONFLICT (question_id) DO NOTHING;

-- Batch 4 (80 câu)
INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
SELECT v.id, t.id, NULL, v.question_type, v.cognitive_level, v.track, v.content_md, v.options, false, true, false
FROM (VALUES
  ('3d022ed7-6586-48ba-a001-8abc6515db91'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Made 0501-NINH BINH

Hệ thống AI trong lĩnh vực y tế có thể hỗ trợ bác sĩ như thế nào?', '[{"key":"A","text":"Lựa chọn thuốc ngẫu nhiên cho bệnh nhân."},{"key":"B","text":"Tự động phẫu thuật mà không cần kiểm soát."},{"key":"C","text":"Thay thế hoàn toàn bác sĩ trong việc khám chữa bệnh."},{"key":"D","text":"Chẩn đoán nhanh bệnh dựa trên dữ liệu bệnh án điện tử."}]'::jsonb),
  ('e35dca33-d955-49e9-abda-c695ae1372c6'::uuid, '12-D', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Made 0501-NINH BINH

Một nhóm TikToker đã tạo một đoạn video tái hiện sự kiện lịch sử trong dịp kỷ niệm 50 năm Giải phóng miền Nam được chia sẻ rộng rãi trên mạng xã hội. Tuy nhiên, video sử dụng nhạc nền sôi động, biểu cảm hài hước và lời bình trào phúng. Có ý kiến cho rằng video giúp giới trẻ dễ tiếp cận lịch sử, trong khi người khác cho rằng cách thể hiện này thiếu tôn trọng.
Theo em, hành động nào sau đây thể hiện ứng xử nhân văn trong môi trường số?', '[{"key":"A","text":"Báo cáo video và đề xuất góp ý tích cực để người làm nội dung điều chỉnh phù hợp hơn."},{"key":"B","text":"Đăng bài phản đối mạnh mẽ và kêu gọi cộng đồng mạng lên án nhóm thực hiện."},{"key":"C","text":"Chia sẻ video kèm bình luận cá nhân để mở rộng thảo luận."},{"key":"D","text":"Bỏ qua vì nội dung này không quá nghiêm trọng."}]'::jsonb),
  ('79907ffb-240a-4ea2-a80b-a52aed96e482'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Made 0501-NINH BINH

Một lập trình viên muốn xây dựng một trang web đơn giản. Thành phần nào trong HTML giúp xác định cấu trúc tổng thể của trang?', '[{"key":"A","text":"<section>, <article>, <footer>."},{"key":"B","text":"<html>, <head>, <body>."},{"key":"C","text":"table>, <div>, <span>."},{"key":"D","text":"<input>, <form>, <button>."}]'::jsonb),
  ('e10cf2a8-4ef9-4050-a5ae-e154e6b3a044'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Made 0501-NINH BINH

Đâu là chức năng của Router?', '[{"key":"A","text":"Định tuyến, chuyển tiếp dữ liệu giữa các mạng khác nhau."},{"key":"B","text":"Chuyển đổi tín hiệu số thành tín hiệu tương tự."},{"key":"C","text":"Kết nối mạng đơn giản, truyền dữ liệu đến tất cả các thiết bị được kết nối."},{"key":"D","text":"Kết nối mạng thông minh, truyền dữ liệu đến thiết bị đích."}]'::jsonb),
  ('41c55b6f-a823-4563-a29d-9b38dae586ec'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Made 0501-NINH BINH

Công ty AZPC cần thiết lập mạng LAN cho văn phòng gồm 10 máy tính và một máy in mạng kết nối Internet. Hãy sắp xếp các bước sau đây theo đúng trình tự:
Kết nối tất cả các máy tính và máy in vào switch.
Cấu hình router để kết nối Internet.
Đặt địa chỉ IP cho các thiết bị.
Kết nối switch với router', '[{"key":"A","text":"1 → 4 → 2 → 3."},{"key":"B","text":"1 → 3 → 4 → 2."},{"key":"C","text":"4 → 1 → 2 → 3."},{"key":"D","text":"1 → 4 → 3 → 2"}]'::jsonb),
  ('49c53478-6cdb-4f3e-a76b-adb1762c9955'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Made 0501-NINH BINH

Router sử dụng thông tin nào để quyết định đường đi của gói tin?', '[{"key":"A","text":"Dung lượng của gói tin để chọn đường đi phù hợp nhất."},{"key":"B","text":"Tốc độ mạng của các thiết bị trong mạng LAN."},{"key":"C","text":"Địa chỉ IP đích và bảng định tuyến để xác định đường đi tối ưu."},{"key":"D","text":"Địa chỉ MAC của thiết bị nguồn và đích."}]'::jsonb),
  ('2ab8722a-14e5-4b9a-a8e3-2f75d14c04c7'::uuid, '12-G', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Made 0501-NINH BINH

Trong nhóm nghề Dịch vụ và Quản trị liên quan đến Tin học, công việc nào sau đây đòi hỏi kỹ năng giao tiếp và làm việc nhóm tốt?', '[{"key":"A","text":"Chuyên viên phân tích dữ liệu."},{"key":"B","text":"Lập trình viên."},{"key":"C","text":"Kỹ sư mạng."},{"key":"D","text":"Quản trị dự án công nghệ thông tin."}]'::jsonb),
  ('67cdc239-cc40-4b2d-a403-91a08710006a'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Made 0501-NINH BINH

Khi ứng dụng trí tuệ nhân tạo vào việc tìm kiếm thông tin trên Internet, đâu là phương án ít liên quan nhất đến vai trò của AI trong việc nâng cao hiệu quả tìm kiếm?', '[{"key":"A","text":"Tự động phân tích nội dung và đề xuất kết quả phù hợp với nhu cầu người dùng."},{"key":"B","text":"Áp dụng kỹ thuật xử lý ngôn ngữ tự nhiên để tóm tắt và trích xuất thông tin quan trọng."},{"key":"C","text":"Hạn chế phạm vi tìm kiếm dựa trên bộ lọc do người dùng thiết lập trước đó."},{"key":"D","text":"Hỗ trợ tìm kiếm hình ảnh bằng cách nhận diện các đặc điểm tương đồng."}]'::jsonb),
  ('3661bf90-4dc3-449f-a8a7-d4be4fd447b4'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Made 0501-NINH BINH

Cho đoạn mã HTML và CSS dưới đây:
CSS
HTML
.box {color: blue; }
#box {color: red !important;}
div.box {color: green;}
<div id="box" class="box" style="color: orange;">Nội dung hiển thị</div>
Khi trang web được hiển thị, dòng chữ "Nội dung hiển thị" sẽ có màu gì?', '[{"key":"A","text":"Cam."},{"key":"B","text":"Đỏ."},{"key":"C","text":"Xanh lá."},{"key":"D","text":"Xanh dương."}]'::jsonb),
  ('a1ccd9cd-589e-4aa2-a91a-f3509c51b2ca'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Made 0501-NINH BINH

Trong CSS, thuộc tính nào sau đây được sử dụng để thiết lập màu nền cho một phần tử HTML?', '[{"key":"A","text":"background-color."},{"key":"B","text":"border-style."},{"key":"C","text":"color."},{"key":"D","text":"font-style."}]'::jsonb),
  ('e1298478-fed5-40e0-a3ac-17dce178e923'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Made 0501-NINH BINH

Theo xu hướng phát triển hiện nay, AI có thể thay thế con người hoàn toàn trong tương lai không?', '[{"key":"A","text":"Có, AI sẽ thay thế hoàn toàn con người trong mọi lĩnh vực."},{"key":"B","text":"Có, AI sẽ không cần sự giám sát của con người."},{"key":"C","text":"Không, AI chỉ thay thế con người ở một số công việc cụ thể."},{"key":"D","text":"Không, AI không thể thực hiện bất kỳ công việc nào của con người."}]'::jsonb),
  ('65cec810-70fc-44f8-a91c-230c229d205d'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Made 0501-NINH BINH

Khi xây dựng trang web giới thiệu hoạt động ngoại khoá, tệp HTML và hình ảnh có tên Hoatdong1.jpg được lưu trong cùng một thư mục. Đâu là đoạn mã HTML phù hợp để chèn hình ảnh vào trang web?', '[{"key":"A","text":"<image src-\"Hoatdong/Hoatdongl. jpg\" alt=“Hoạt động l’’>"},{"key":"B","text":"<img url=\"Hoatdong/Hoatdongl.jpg\" alt=\"Mô tả ảnh\">"},{"key":"C","text":"<img src=\"Hoatdongl.jpg\" alt=\"Hoạt động 1\">"},{"key":"D","text":"<image link=\"Hoatdongl.jpg\" alt=\"Mô tả ảnh\""}]'::jsonb),
  ('a8d51089-102d-4307-afe9-2700eec933f9'::uuid, '12-D', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Made 0501-NINH BINH

Qua các phương tiện truyền thông, em biết được tin tức đồng bào mình ở các tỉnh miền núi phía Bắc chịu thiên tai nặng nề. Là người biết ứng xử nhân văn trong không gian mạng, em nên làm điều gì để thể hiện hành động cao đẹp?', '[{"key":"A","text":"Tham gia và vận động mọi người ủng hộ vùng bị thiên tai với mặt trận tổ quốc Việt Nam."},{"key":"B","text":"Đăng thông tin như bài viết, hình ảnh về vùng bị thiên tai để mong mọi người cùng đồng cảm."},{"key":"C","text":"Chia sẻ chân thành sự đồng cảm của mình đối với đồng bào bị thiên tai"},{"key":"D","text":"Tự lập một tố chức từ thiện, vận động mọi người và trực tiếp quyên góp cho vùng bị thiên tai."}]'::jsonb),
  ('8c4512c0-7a65-4176-a8e9-b602c6415b99'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Made 0501-NINH BINH

Trong hệ thống mạng, vai trò chính của địa chỉ IP là gì?', '[{"key":"A","text":"Điều khiển phần mềm và tối ưu hiệu suất ứng dụng."},{"key":"B","text":"Định danh thiết bị và hỗ trợ định tuyến dữ liệu."},{"key":"C","text":"Bảo mật hệ thống và kiểm soát truy cập người dùng."},{"key":"D","text":"Lưu trữ dữ liệu và quản lý tài nguyên mạng."}]'::jsonb),
  ('4b58485d-f1bf-48e1-aa78-8dc5f2fc781c'::uuid, '12-D', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Made 0501-NINH BINH

Trong dịp kỷ niệm 50 năm Giải phóng miền Nam thống nhất đất nước, hành vi nào sau đây thể hiện ứng xử nhân văn trong môi trường số?', '[{"key":"A","text":"Đăng tải những hình ảnh chế giễu các nhân vật lịch sử để tạo nội dung giải trí."},{"key":"B","text":"Bình luận công kích cá nhân khi có quan điểm khác về sự kiện lịch sử."},{"key":"C","text":"Chia sẻ thông tin chưa kiểm chứng về các sự kiện lịch sử để thu hút sự chú ý."},{"key":"D","text":"Chia sẻ những bài viết chính thống, lan tỏa giá trị lịch sử và khơi dậy lòng tự hào dân tộc."}]'::jsonb),
  ('b9e0fab1-5324-4a13-a372-ce9daafd55cb'::uuid, '10-F', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Made 0501-NINH BINH

Chọn một trong hai ngôn ngữ Python hoặc C++ để xem xét đoạn chương trình sau:
Đoạn chương trình viết bằng ngôn ngữ Python
Đoạn chương trình viết bằng ngôn ngữ C++
i = 1
total = 0
while i <= 5:
total += i
i += 2
print(total)
int main() {
int i = 1;
int total = 0;
while (i <= 5) {
total += i;
i += 2;
}
cout << total << endl;
return 0;
}
Kết quả khi chạy chương trình trên là:', '[{"key":"A","text":"12"},{"key":"B","text":"9"},{"key":"C","text":"6"},{"key":"D","text":"15"}]'::jsonb),
  ('be520bf9-b936-4c7d-a04c-82c8feaa095d'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** NAM DINH-LAN 2-MÃ 1901

Thuộc tính nào sau đây của thẻ <img> trong HTML xác định văn bản thay thế cho hình ảnh nếu hình ảnh không thể hiển thị khi duyệt web?', '[{"key":"A","text":"alt"},{"key":"B","text":"text"},{"key":"C","text":"alter"},{"key":"D","text":"error"}]'::jsonb),
  ('f18a7d31-31ab-43b3-a49e-9086ec2161aa'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** NAM DINH-LAN 2-MÃ 1901

Cho đoạn mã HTML sau:
<form action="xuly.php" method="POST">
<input name="hoten">
<button type="submit"> Gửi</button>
</form>
Tên tệp nhận dữ liệu và phương thức nào dưới đây được sử dụng trong đoạn mã trên?', '[{"key":"A","text":"xuly. php, button"},{"key":"B","text":"hoten, POST"},{"key":"C","text":"xuly. php, POST"},{"key":"D","text":"hoten, submit"}]'::jsonb),
  ('d7154918-5eb2-4b98-a5d7-7462e556f961'::uuid, '12-G', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** NAM DINH-LAN 2-MÃ 1901

Phương án nào sau đây nêu đúng chức năng nghề bảo mật hệ thống thông tin?', '[{"key":"A","text":"Ngăn chặn truy cập trái phép, bảo vệ dữ liệu hệ thống."},{"key":"B","text":"Tổ chức sự kiện và quảng bá sản phẩm công nghệ."},{"key":"C","text":"Thiết kế giao diện và lập trình phần mềm ứng dụng."},{"key":"D","text":"Lập trình các trò chơi và phần mềm giải trí di động."}]'::jsonb),
  ('bd3b5596-de6f-4b89-a943-1bc7ec61c9ce'::uuid, '12-D', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** NAM DINH-LAN 2-MÃ 1901

Hành vi nào sau đây nêu đúng sự tôn trọng văn hóa giao tiếp trong không gian mạng?', '[{"key":"A","text":"Chia sẻ tin giả nhằm mục đích gây tranh cãi."},{"key":"B","text":"Tấn công cá nhân khi có bất đồng quan điểm."},{"key":"C","text":"Tôn trọng ý kiến người khác dù khác biệt."},{"key":"D","text":"Dùng lời lẽ thô tục để phản biện trái chiều."}]'::jsonb),
  ('352cfdcf-7896-4b33-a7d5-6d0515b6ced2'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** NAM DINH-LAN 2-MÃ 1901

Phương án nào dưới đây nêu đúng về khả năng ngôn ngữ của trí tuệ nhân tạo (AI)?', '[{"key":"A","text":"AI có thể tự tạo ra ngôn ngữ mới không dữ liệu."},{"key":"B","text":"AI không thể giao tiếp hoặc hiểu văn bản phức tạp."},{"key":"C","text":"AI có thể hiểu và phân tích ngôn ngữ tự nhiên."},{"key":"D","text":"AI chỉ thực hiện các lệnh lập trình cơ bản."}]'::jsonb),
  ('df72ea3f-61ee-48bd-a057-80f98bdb6c7e'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** NAM DINH-LAN 2-MÃ 1901

Đoạn mã HTMT, sau: <video controls src="video.mp4">Tên video</video>
Chức năng nào dưới đây
đúng với phần nội dung "Tên video" trong thẻ <video>?', '[{"key":"A","text":"Hiển thị \"Tên video\" thay thế khi video không thể phát được."},{"key":"B","text":"Hiển thị tiêu đề video khi video đang phát trên trang web."},{"key":"C","text":"Hiển thị “Tên video” trong thanh tiêu đề của trình duyệt."},{"key":"D","text":"Làm chú thích nội dung mà lập trình viên có thể đọc được."}]'::jsonb),
  ('068a3387-a3ca-450e-ac07-30bab7a3dbe8'::uuid, '12-D', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** NAM DINH-LAN 2-MÃ 1901

Nhiều video trên mạng xã hội lan truyền thông tin hàng giả chưa kiểm chứng, đôi khi để câu view. Hành động nào sau đây thể hiện tính nhân văn và trách nhiệm khi tham gia mạng?', '[{"key":"A","text":"Chia sẻ ngay video để cảnh báo và thu hút cộng đồng."},{"key":"B","text":"Kiểm chứng kỹ thông tin và cẩn trọng khi chia sẻ."},{"key":"C","text":"Bỏ qua vì cho rằng đó không phải việc của mình."},{"key":"D","text":"Bình luận công kích để bảo vệ quyền lợi người tiêu dùng."}]'::jsonb),
  ('0a19a61b-9a65-497d-a7b3-1cc0b74c2dd4'::uuid, '12-D', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** NAM DINH-LAN 2-MÃ 1901

Yếu tố nào sau đây nêu đúng ưu điểm khi giao tiếp trong thế giới ảo?', '[{"key":"A","text":"Người dùng dễ ẩn danh để xúc phạm, lừa đảo người khác."},{"key":"B","text":"Trao đổi nhanh, không bị giới hạn khoảng cách."},{"key":"C","text":"Thông tin sai lệch dễ lan truyền gây hậu quả tiêu cực."},{"key":"D","text":"Dễ hiểu sai do thiếu ngôn ngữ hình thể khi trò chuyện."}]'::jsonb),
  ('d8470b9b-3863-466e-a11f-8ebb4c49809d'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** NAM DINH-LAN 2-MÃ 1901

Phương án nào dưới đây thể hiện đúng chức năng mà hệ thống trí tuệ nhân tạo (AI) của YouTube
đang sử dụng để hỗ trợ người xem video trực tuyến?', '[{"key":"A","text":"Tự động tạo phụ đề chi tiết cho video mới tải lên."},{"key":"B","text":"Gợi ý các video phù hợp với sở thích, lịch sử người dùng."},{"key":"C","text":"Phân tích và sửa lỗi trong mã nguồn hệ thống YouTube."},{"key":"D","text":"Kiểm tra vi phạm bản quyền nội dung video được tải lên."}]'::jsonb),
  ('5a5aa2d2-c81a-4d02-a882-4f6b414499c1'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** NAM DINH-LAN 2-MÃ 1901

Phương án nào dưới đây liệt kê hai phân loại chính hiện nay của Trí tuệ nhân tạo (AI)?', '[{"key":"A","text":"AI hẹp và AI tổng quát."},{"key":"B","text":"AI tổng quát và AI tự học."},{"key":"C","text":"AI hẹp và AI siêu mạnh."},{"key":"D","text":"AI tự học và AI siêu mạnh"}]'::jsonb),
  ('0643ed29-052d-4a3e-a2f0-ce30810e7f67'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** NAM DINH-LAN 2-MÃ 1901

Trong các đoạn mã HTML sau, đâu là cú pháp chú thích đúng trong HTML?', '[{"key":"A","text":"<note> ... </note>"},{"key":"B","text":"<!-- ... -->"},{"key":"C","text":"<cmt> ... </cmt>"},{"key":"D","text":"<p> ... </p>"}]'::jsonb),
  ('b54fad25-97ef-4e1c-ab96-a3001e7c6832'::uuid, '12-G', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** BINH PHUOC-Tin hoc Ma de 0801 - hân lê

Người làm nghề quản trị trong ngành công nghệ thông tin cần thiết phải có kiến thức hoặc kĩ năng nào dưới đây?', '[{"key":"A","text":"Quản lý dự án phần mềm."},{"key":"B","text":"Kỹ thuật phần cứng."},{"key":"C","text":"Mạng máy tính."},{"key":"D","text":"Lập trình chuyên sâu."}]'::jsonb),
  ('cef271b8-cf54-468f-a547-2e342809352a'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** BINH PHUOC-Tin hoc Ma de 0801 - hân lê

Nếu AI thu thập một lượng lớn dữ liệu cá nhân mà không có sự kiểm soát chặt chẽ, mối nguy cơ nào dưới đây có thể xảy ra?', '[{"key":"A","text":"Gây rủi ro bảo mật cho hệ thống doanh nghiệp."},{"key":"B","text":"Làm giảm tính cá nhân hóa trong học tập."},{"key":"C","text":"Xâm phạm quyền riêng tư của người dùng."},{"key":"D","text":"Khiến các công ty phụ thuộc hoàn toàn vào AI."}]'::jsonb),
  ('768fc2dd-9d8a-42aa-af85-490b63bc0d03'::uuid, '12-B', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** BINH PHUOC-Tin hoc Ma de 0801 - hân lê

Trong một gia đình có hai máy tính A và B được kết nối trong cùng một mạng LAN. Máy in được kết nối trực tiếp với máy tính A và bạn X cần thiết lập để máy tính B có thể sử dụng chung máy in này. Bạn X cần thực hiện thao tác nào dưới đây?', '[{"key":"A","text":"Chỉ cần đảm bảo cả hai máy tính có kết nối Internet là có thể dùng chung máy in."},{"key":"B","text":"Thiết lập chia sẻ máy in trên máy tính A và kết nối máy tính B đến máy in."},{"key":"C","text":"Chia sẻ máy in trên máy tính A, máy tính B sẽ tự động nhận diện và sử dụng máy in được."},{"key":"D","text":"Chỉ cần thiết lập kết nối từ máy tính B đến máy in mà không cần thao tác trên máy A."}]'::jsonb),
  ('269619c0-de36-4e0f-a6a9-bdd2945eab6a'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** BINH PHUOC-Tin hoc Ma de 0801 - hân lê

Mục tiêu của AI giúp máy tính có khả năng nào dưới đây?', '[{"key":"A","text":"Tốc độ tính toán nhanh."},{"key":"B","text":"Trí tuệ như con người."},{"key":"C","text":"Khả năng lưu dữ liệu lớn."},{"key":"D","text":"Xử lý dữ liệu chính xác."}]'::jsonb),
  ('3aa7136c-8153-48b7-a650-7055fe94af14'::uuid, '12-G', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** BINH PHUOC-Tin hoc Ma de 0801 - hân lê

Nhóm nghề quản trị trong ngành Công nghệ thông tin có nhu cầu nhân lực cao do yếu tố nào dưới đây?', '[{"key":"A","text":"Nhu cầu giao tiếp qua không gian mạng ngày càng cao."},{"key":"B","text":"Xu hướng làm việc từ xa đang dần thay thế công việc truyền thống."},{"key":"C","text":"AI đã được áp dụng vào hầu hết các ngành nghề."},{"key":"D","text":"Doanh nghiệp ngày càng phụ thuộc vào hệ thống công nghệ thông tin."}]'::jsonb),
  ('7c0850d4-1c5c-4941-ab9a-20de4024ef89'::uuid, '12-D', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** BINH PHUOC-Tin hoc Ma de 0801 - hân lê

Phương án nào dưới đây là ưu điểm của giao tiếp qua không gian mạng?', '[{"key":"A","text":"Có thể diễn đạt tốt ý nghĩa cần giao tiếp."},{"key":"B","text":"Đảm bảo tính ổn định mạng khi giao tiếp."},{"key":"C","text":"Không phụ thuộc vào thời gian, địa điểm."},{"key":"D","text":"Hạn chế giao tiếp trực tiếp với nhau."}]'::jsonb),
  ('17bcd1cd-781c-4d66-aae1-d1816329cc13'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** BINH PHUOC-Tin hoc Ma de 0801 - hân lê

Đoạn mã HTML nào sau đây dùng để tạo liên kết tới trang web https://vnexpress.vn/?', '[{"key":"A","text":"<a domain=\"https://vnexpress.vn/\">VnExpress</a>"},{"key":"B","text":"<a href=\"https://vnexpress.vn/\">VnExpress</a>"},{"key":"C","text":"<a url=\"https://vnexpress.vn/\">VnExpress</a>"},{"key":"D","text":"<a link=\"https://vnexpress.vn/\">VnExpress</a>"}]'::jsonb),
  ('8f883253-809f-462b-adfc-1eaccb1765ed'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** AN GIANG-0801-AZOTA

Phương án nào sau đây là thách thức lớn nhất khi phát triển trí tuệ nhân tạo?', '[{"key":"A","text":"Đảm bảo tính bảo mật dữ liệu."},{"key":"B","text":"Tăng dung lượng lưu trữ."},{"key":"C","text":"Tối ưu hóa tốc độ xử lí."},{"key":"D","text":"Chi phí điều hành ngày càng cao."}]'::jsonb),
  ('47ff0d30-3e1b-4e79-aee3-b2dcbdbcf57b'::uuid, '12-A', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** AN GIANG-0801-AZOTA

Nguyên nhân nào sau đây giải thích “Xe tự lái xử lí các tình huống giao thông ngày càng hoàn thiện”?', '[{"key":"A","text":"Ghi nhận số km đi được."},{"key":"B","text":"Hệ thống tự lái không ngừng được cải tiến."},{"key":"C","text":"Tự cân bằng nhiệt độ trong xe."},{"key":"D","text":"Tốc độ xe ngày càng nhanh hơn."}]'::jsonb),
  ('d781b5d6-5944-489a-a2e4-87bb5b254818'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** AN GIANG-0801-AZOTA

Một bạn muốn thêm biểu tượng Facebook (có tên là fb.png) vào góc trên trang web, khi nhấn vào biểu tượng sẽ chuyển đến trang chủ Facebook. Phương án nào sau đây là đúng?', '[{"key":"A","text":"<img href=“fb.png”> <a src=“https://facebook.com”> </img>"},{"key":"B","text":"<a src=“https://facebook.com”> <img href=“fb.png”> </a>"},{"key":"C","text":"<a href= “https://facebook.com”> <img src=“fb.png”> </a>"},{"key":"D","text":"<img src=“fb.png”> <a href=“https://facebook.com”> </a>"}]'::jsonb),
  ('90ebecc4-f007-41e3-ae3d-96460800ec91'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** AN GIANG-0801-AZOTA

Phương án nào sau đây đúng khi áp dụng CSS để tạo viền 1px màu đen cho phần tử?', '[{"key":"A","text":"border: black 1px;"},{"key":"B","text":"border: 1px solid black;"},{"key":"C","text":"border: solid black;"},{"key":"D","text":"border-color: black;"}]'::jsonb),
  ('38b7c4e8-4960-488d-a904-ed98aa3d72ac'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** AN GIANG-0801-AZOTA

Cho đoạn mã CSS: style .lopl {color:red;} .lopl .lop2{color:green;} </style> và HTML: <ol class = "lopl" > <li class = ”lop2”>Khoa học tự nhiên</li> <li>Khoa học xã hội</li> </ol>. Giả sử 2 đoạn mã trên được viết thành một tệp HTML đúng cấu trúc. Phát biểu nào sau đây là đúng về các cụm từ khi sử dụng trình duyệt web mở đoạn mã trên?', '[{"key":"A","text":"“Khoa học tự nhiên” màu xanh lá."},{"key":"B","text":"“Khoa học tự nhiên” màu đỏ."},{"key":"C","text":"“Khoa học xã hội” màu xanh lá."},{"key":"D","text":"Toàn bộ văn bản màu đen."}]'::jsonb),
  ('1438d5ba-3a6e-43c9-aca7-01cb7b58eb65'::uuid, '12-G', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** AN GIANG-0801-AZOTA

Vì sao trong xã hội hiện nay nghề sửa chữa máy tính vẫn cần nhiều nhân lực?', '[{"key":"A","text":"Máy tính ngày càng phổ biến hơn."},{"key":"B","text":"Máy tính ngày càng tăng giá."},{"key":"C","text":"Máy tính ngày càng nhanh hỏng."},{"key":"D","text":"Máy tính ngày càng ít sản xuất."}]'::jsonb),
  ('26002cd9-07d7-4ea7-abab-6d2625c77cba'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Đề thi thử Lam Dong 2025

Để chuyển tiếp gói tin từ máy tính của mạng LAN 1 đến máy tính đích ở trong mạng LAN 2, cần sử dụng thiết bị nào sau đây?', '[{"key":"A","text":"Hub"},{"key":"B","text":"Access Point"},{"key":"C","text":"Router"},{"key":"D","text":"Switch"}]'::jsonb),
  ('2687e913-ba50-4d56-a3e9-9e8ee6991575'::uuid, '12-G', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Đề thi thử Lam Dong 2025

Người làm nghề dịch vụ CNTT cần thường xuyên cập nhật công nghệ vì lí do nào sau đây?', '[{"key":"A","text":"Thích nghi với sự thay đổi nhanh chóng trong công nghệ."},{"key":"B","text":"Nhà tuyển dụng luôn yêu cầu kỹ năng lập trình nâng cao."},{"key":"C","text":"Cạnh tranh với đồng nghiệp ở các lĩnh vực khác."},{"key":"D","text":"Để theo đuổi sở thích cá nhân."}]'::jsonb),
  ('91488e8a-1efd-44ec-a7d8-b4178664a80e'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Đề thi thử Lam Dong 2025

Phương án nào sau đây mô tả chính xác nhất khái niệm về “Trí tuệ nhân tạo”?', '[{"key":"A","text":"Chương trình máy tính thực hiện những tác vụ đơn giản theo các lệnh đã lập trình sẵn."},{"key":"B","text":"Hệ thống máy tính có khả năng thực hiện các hành vi thông minh như con người."},{"key":"C","text":"Hệ thống máy tính tự động thực hiện mọi tác vụ mà không cần sự can thiệp của con người."},{"key":"D","text":"Phần mềm máy tính tự động thực hiện các nhiệm vụ về ngôn ngữ con người."}]'::jsonb),
  ('0f053ef2-824d-4c57-ad47-d77061cd935b'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Đề thi thử Lam Dong 2025

Cần sử dụng CSS để tạo hiệu ứng hover cho tất cả các thẻ <a> trong trang web. Khi
người dùng di chuột vào liên kết, màu nền của nó sẽ thay đổi thành màu vàng và màu chữ thành
đỏ. Câu lệnh CSS nào dưới đây là đúng?', '[{"key":"A","text":"a:active {background-color: yellow; color: red;}"},{"key":"B","text":"a:hover {background-color: yellow; color: red;}"},{"key":"C","text":"a:hover {background-color: red; color: yellow;}"},{"key":"D","text":"a:focus {background-color: yellow; color: red;}"}]'::jsonb),
  ('819a74f5-991b-4125-af54-ec3bae3015c3'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Đề thi thử Lam Dong 2025

Thẻ nào sau đây được sử dụng để tạo một siêu liên kết trong HTML?', '[{"key":"A","text":"<a>"},{"key":"B","text":"<url>"},{"key":"C","text":"<href>"},{"key":"D","text":"<link>"}]'::jsonb),
  ('a6d456ee-f791-463d-a94b-f9d3b0b8b789'::uuid, '12-G', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Đề thi thử Lam Dong 2025

Công việc nào sau đây là nhiệm vụ chính của nghề Bảo mật thông tin?', '[{"key":"A","text":"Đảm bảo an toàn cho hệ thống và dữ liệu."},{"key":"B","text":"Phát triển ứng dụng di động."},{"key":"C","text":"Thiết kế cơ sở dữ liệu."},{"key":"D","text":"Duy trì hoạt động ổn định của hệ thống mạng."}]'::jsonb),
  ('8d8055f5-cecd-47ee-a5d8-bf976ca85d50'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Đề thi thử Lam Dong 2025

Phương án nào dưới đây nêu đúng về khả năng nhận thức của AI?', '[{"key":"A","text":"Khả năng vận dụng logic và tri thức để đưa ra quyết định hoặc kết luận."},{"key":"B","text":"Khả năng tìm ra cách giải quyết các tình huống phức tạp dựa trên thông tin và tri thức."},{"key":"C","text":"Cảm nhận và hiểu biết môi trường thông qua các cảm biến và thiết bị đầu vào."},{"key":"D","text":"Trích xuất thông tin từ dữ liệu để học và tích luỹ tri thức."}]'::jsonb),
  ('29999156-85bd-45a4-a21a-678de1f2edab'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Đề thi thử Lam Dong 2025

Có một tệp ảnh kích thước 600×800. Đoạn lệnh sau đây sẽ hiển thị ảnh có kích thước là bao nhiêu trên trình duyệt?
<image src="hnue.jpeg" alt="hnue" width="300"/>', '[{"key":"A","text":"600×800."},{"key":"B","text":"300x400."},{"key":"C","text":"300×600."},{"key":"D","text":"400×300."}]'::jsonb),
  ('638867bd-4ac5-43dc-ae29-7f59e3009136'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** PHU YEN-0506-AZOTA

Loại cáp nào sau đây được sử dụng phổ biến để kết nối các máy tính trong mạng LAN?', '[{"key":"A","text":"Cáp USB."},{"key":"B","text":"Cáp HDMI."},{"key":"C","text":"Cáp Ethernet."},{"key":"D","text":"Cáp đồng trục."}]'::jsonb),
  ('85199189-1310-422f-a7aa-cea935bf5852'::uuid, '12-D', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** PHU YEN-0506-AZOTA

Khi tham gia vào các cuộc thảo luận trực tuyến, ứng xử nào dưới đây thể hiện sự tôn trọng và tính nhân văn trong giao tiếp?', '[{"key":"A","text":"Tránh giao tiếp với người khác quan điểm."},{"key":"B","text":"Thảo luận một cách tích cực."},{"key":"C","text":"Tự do phát ngôn không suy nghĩ."},{"key":"D","text":"Tham gia mọi tranh cãi."}]'::jsonb),
  ('280b1ac1-021d-4811-a1e8-e8f84d38d928'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** PHU YEN-0506-AZOTA

Định dạng CSS nào sau đây được dùng để thiết lập khoảng cách giữa vùng nội dung và đường viền ngoài của bảng là 18pixel?', '[{"key":"A","text":"table { border: 4px solid; height: 18px }"},{"key":"B","text":"table { border: 4px solid; padding: 18px }"},{"key":"C","text":"table { border: 4px solid; size: 18px }"},{"key":"D","text":"table { border: 4px solid; margin: 18px }"}]'::jsonb),
  ('10d93a16-636e-4391-a4e9-ea000682b4b9'::uuid, '12-D', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** PHU YEN-0506-AZOTA

Phát biểu nào dưới đây là ưu điểm của giao tiếp trong không gian mạng?', '[{"key":"A","text":"Khó đánh giá tính chân thật thông tin."},{"key":"B","text":"Nguy cơ bảo mật và quyền riêng tư."},{"key":"C","text":"Thiếu tín hiệu phi ngôn ngữ."},{"key":"D","text":"Mở rộng kết nối xã hội."}]'::jsonb),
  ('6417ec6a-864a-4d2f-a224-5e4b019e0332'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** PHU YEN-0506-AZOTA

Trong HTML, khi thiết lập bảng thẻ nào sau đây khai báo các ô dữ liệu thông thường?', '[{"key":"A","text":"<th></th>"},{"key":"B","text":"<td></td>"},{"key":"C","text":"<tr></tr>"},{"key":"D","text":"<table></table>"}]'::jsonb),
  ('17f534a5-2d8d-4815-a546-b0db211f9877'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** PHU YEN-0506-AZOTA

Phương án nào dưới đây nêu điểm khác nhau giữa địa chỉ IP và địa chỉ MAC?', '[{"key":"A","text":"IP là địa chỉ mạng, MAC là địa chỉ thiết bị vật lý."},{"key":"B","text":"IP là địa chỉ động, MAC là địa chỉ mạng WAN."},{"key":"C","text":"IP là địa chỉ phần cứng, MAC là địa chỉ logic."},{"key":"D","text":"IP là địa chỉ cố định, MAC là địa chỉ tạm thời."}]'::jsonb),
  ('4aa9b899-c524-4192-a23f-4300e8d6888c'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** PHU YEN-0506-AZOTA

Khả năng nào dưới đây cho phép AI có khả năng nắm bắt thông tin từ dữ liệu và điều chỉnh hành vi dựa trên thông tin mới?', '[{"key":"A","text":"Suy luận."},{"key":"B","text":"Hiểu ngôn ngữ."},{"key":"C","text":"Nhận thức."},{"key":"D","text":"Học."}]'::jsonb),
  ('87a790af-571f-4748-ac79-50a3c2010a1f'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** PHU YEN-0506-AZOTA

Câu lệnh nào dưới đây chèn video "Doanca.mp4" vào trang web trong văn bản HTML?', '[{"key":"A","text":"<media src=\"Doanca.mp4\" controls ></media>"},{"key":"B","text":"<iframe src=\"Doanca.mp4\" controls ></iframe>"},{"key":"C","text":"<href src=\"Doanca.mp4\" controls ></href>"},{"key":"D","text":"<video src=\"Doanca.mp4\" controls ></video>"}]'::jsonb),
  ('c0cf59e2-95a3-45ca-accc-3b7cc9dba841'::uuid, '12-A', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** PHU YEN-0506-AZOTA

Hệ thống AI sử dụng khả năng giải quyết vấn đề để đưa ra quyết định tối ưu trong tình huống phức tạp. Vậy AI thực hiện như thế nào trong các phát biểu dưới đây?', '[{"key":"A","text":"Thu thập dữ liệu từ môi trường và học hỏi từ các quy luật tự nhiên xung quanh."},{"key":"B","text":"Vận dụng các quy tắc logic và tri thức đã tích lũy để dự đoán kết quả của mọi hành động."},{"key":"C","text":"Tương tác với con người tìm ra hướng giải quyết thông qua giao tiếp ngôn ngữ tự nhiên."},{"key":"D","text":"Phân tích dữ liệu, trích xuất tri thức và đề xuất giải pháp hiệu quả nhất để giải quyết vấn đề."}]'::jsonb),
  ('40be5c3c-bebf-4836-a166-feeb8960ef42'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** PHU YEN-0506-AZOTA

Để liên kết đến cổng thông tin điện tử của Đại học quốc gia Thành phố Hồ Chí Minh có địa chỉ https://vnuhcm.edu.vn/. Đoạn mã HTML nào dưới đây là đúng?', '[{"key":"A","text":"<a href = \"https://vnuhcm.edu.vn/\"> Đại học quốc gia"},{"key":"B","text":"<a = hyperlink “https://vnuhcm.edu.vn/\"> Đại học quốc gia </a>"},{"key":"C","text":"<a href = \"https://vnuhcm.edu.vn/\"> Đại học quốc gia </a>"},{"key":"D","text":"<a link = \"https://vnuhcm.edu.vn/\"> Đại học quốc gia </a>"}]'::jsonb),
  ('cde60a44-921b-422e-aa19-7dbc8dfc6968'::uuid, '12-A', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** PHU YEN-0506-AZOTA

Điều nào sau đây không phải là đặc trưng của hệ thống AI hiện tại?', '[{"key":"A","text":"Phát triển cảm xúc như con người."},{"key":"B","text":"Học từ dữ liệu lớn."},{"key":"C","text":"Tự động hóa quy trình công việc."},{"key":"D","text":"Thực hiện phân tích và suy luận logic."}]'::jsonb),
  ('a9d1f43d-d764-4722-ae7a-f14d91be8e11'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** PHU YEN-0506-AZOTA

Cho đoạn mã HTML sau: <p> <em> Đoạn văn bản </em> </p> Phát biểu nào sau đây nhận xét đúng về đoạn mã này?', '[{"key":"A","text":"Không có ý nghĩa khi thực hiện"},{"key":"B","text":"Định dạng gạch chân cụm từ Đoạn văn bản"},{"key":"C","text":"Theo cấu trúc thừa thẻ đóng </em>"},{"key":"D","text":"Định dạng in nghiêng cụm từ Đoạn văn bản"}]'::jsonb),
  ('8e2b81e2-cb82-4349-a4e7-6f39cde408b5'::uuid, '12-G', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** PHU YEN-0506-AZOTA

Nguyên nhân nào sau đây là lý do chính làm tăng nhu cầu tuyển dụng ngành bảo mật hệ thống thông tin?', '[{"key":"A","text":"Sự phát triển của các thiết bị thông minh gia đình."},{"key":"B","text":"Tăng cường ứng dụng kỹ thuật số trong trường học."},{"key":"C","text":"Gia tăng các cuộc tấn công mạng quy mô toàn cầu."},{"key":"D","text":"Các công ty đầu tư nhiều hơn vào lĩnh vực phát triển AI."}]'::jsonb),
  ('0ec14bd5-4df9-4a6a-a90f-034a53542622'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** PHU YEN-0506-AZOTA

Công ty cần thiết lập mạng LAN cho văn phòng gồm các máy tính và máy in. Sau đây là các việc thực hiện để sử dụng chung máy in. (1) Kết nối tất cả các máy tính và máy in vào switch. (2) Cài đặt drive máy in cho từng máy tính. (3) Thiết lập địa chỉ IP cho các thiết bị. Phương án nào sau đây nêu đúng thứ tự thực hiện công việc trên?', '[{"key":"A","text":"(2) - (3) - (1)."},{"key":"B","text":"(1) - (3) - (2)."},{"key":"C","text":"(1) - (2) - (3)."},{"key":"D","text":"(2) - (1) - (3)."}]'::jsonb),
  ('0c19d319-96b7-4575-a98a-52b772d22945'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** PHU YEN-0506-AZOTA

Trong HTML, khi thêm xâu kí tự để nhập liệu cho thông tin "Tên học sinh" ta sử dụng câu lệnh nào sau đây để khai báo?', '[{"key":"A","text":"<label>Tên học sinh: <input type = \"text\" name=\"txtten\"></label>"},{"key":"B","text":"<p>Tên học sinh: <input type = \"text\" name=\"txtten\"></input></p>"},{"key":"C","text":"<text> Tên học sinh: <type = \"text\" name=\"txtten\"> </text>"},{"key":"D","text":"Tên học sinh: <textbox type = \"text\" name=\"txtten\">"}]'::jsonb),
  ('fe3062c2-1737-45b1-a887-3d922554c630'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** HUE-AZOTA

Để đặt padding màu xanh lam, trên và dưới cùng bằng 10px và bo góc có bán kính 10px cho các hình ảnh đặt trong phần tử HTML có id là image-style, cách khai báo nào sau đây là chính xác?', '[{"key":"A","text":".image-style img { padding: 10px 0px; border-radius: 10px; background-color: blue;}"},{"key":"B","text":"#image-style img { padding-top: 10px; padding-bottom: 10px; border-radius: 10px; background-color: blue;}"},{"key":"C","text":".image-style img { padding: 0px 10px; background-color: blue; border-radius: 10px;}"},{"key":"D","text":".image-style .img { padding: 0px 10px; border-radius: 10px; background-color: blue;}"}]'::jsonb),
  ('6910a9d8-ba85-41c5-a7fc-99dc9b64e77b'::uuid, '12-G', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** HUE-AZOTA

Nhóm chuyên gia nào sau đây chịu trách nhiệm thiết kế, xử lý và biên tập hình ảnh cho các sản phẩm số, đảm bảo tính mỹ thuật thông qua ứng dụng công nghệ thông tin?', '[{"key":"A","text":"Chuyên viên thiết kế đồ họa."},{"key":"B","text":"Chuyên viên thiết kế giao diện người dùng."},{"key":"C","text":"Chuyên viên biên tập video."},{"key":"D","text":"Nhà phát triển web."}]'::jsonb),
  ('740a0d87-ae7f-4e46-ad4f-dc90402a37e4'::uuid, '12-A', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** HUE-AZOTA

Khẳng định nào sau đây SAI khi nói về ứng dụng của Trí tuệ nhân tạo (AI) trong y tế, chăm sóc sức khỏe?', '[{"key":"A","text":"Sử dụng robot thông minh để giúp chăm sóc người bệnh."},{"key":"B","text":"Sử dụng AI tạo sinh để tạo ra thuốc chữa bệnh theo yêu cầu."},{"key":"C","text":"Hỗ trợ bác sĩ lập phác đồ điều trị."},{"key":"D","text":"Giúp bác sĩ chẩn đoán bệnh chính xác hơn."}]'::jsonb),
  ('6f61a1eb-4e45-403b-abbc-ccb4bb964a8b'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** HUE-AZOTA

Phương án nào sau đây là cơ chế làm giảm nguy cơ quá tải mạng trong giao thức TCP/IP?', '[{"key":"A","text":"Cơ chế định vị các thiết bị trên mạng."},{"key":"B","text":"Cơ chế kiểm soát lỗi và tái tạo dữ liệu."},{"key":"C","text":"Cơ chế duy trì trật tự các gói tin."},{"key":"D","text":"Cơ chế điều chỉnh tốc độ truyền dữ liệu giữa nguồn và đích."}]'::jsonb),
  ('feadb0b0-5c58-4f46-ae38-cfc52c575934'::uuid, '12-D', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** HUE-AZOTA

Phát biểu nào sau đây thể hiện tính nhân văn khi tham gia trong không gian mạng?', '[{"key":"A","text":"Không gian mạng cung cấp một nền tảng giúp người khiếm thính, khiếm ngôn dễ dàng giao tiếp mà không cần người hỗ trợ."},{"key":"B","text":"Người giao tiếp có thể tạo các thông tin không chính xác về bản thân để kết nối với nhiều người hơn."},{"key":"C","text":"Like và chia sẻ bất cứ hình ảnh thương tâm nào cần sự giúp đỡ được đăng trên mạng mà bản thân nhìn thấy."},{"key":"D","text":"Người giao tiếp dễ dàng chia sẻ hình ảnh, thông tin riêng tư của bản thân và bạn bè lên mạng xã hội."}]'::jsonb),
  ('3f6e3e3c-b638-4691-a1a8-a50fb3be4a81'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** HUE-AZOTA

Phương án nào dưới đây mô tả đúng chức năng của đoạn mã HTML sau?
<a href="https://www.google.com.vn/">Trang Google </a>', '[{"key":"A","text":"Sao chép toàn bộ nội dung trang Google sang trang web hiện tại."},{"key":"B","text":"Sao chép toàn bộ nội dung trang web hiện tại sang trang Google."},{"key":"C","text":"Tạo một thông báo hiển thị nội dung của trang Google lên trang web hiện tại."},{"key":"D","text":"Tạo một siêu liên kết, giúp kết nối trang web hiện tại với trang Google."}]'::jsonb),
  ('5fe57ad1-075a-4ffe-aef5-5e3bf9345e45'::uuid, '12-G', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** HUE-AZOTA

Nghề sửa chữa và bảo trì máy tính yêu cầu kiến thức nào sau đây?', '[{"key":"A","text":"Kiến thức về bảo mật thông tin."},{"key":"B","text":"Kiến thức về luật pháp và tuân thủ quy định."},{"key":"C","text":"Kiến thức về quản lí hệ thống."},{"key":"D","text":"Kiến thức về phần cứng."}]'::jsonb),
  ('7bb05cc1-15be-4a80-a9b8-b2703abaab0c'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** HUE-AZOTA

Trong HTML, điều khiển nhập xâu kí tự nào sau đây là ĐÚNG?', '[{"key":"A","text":"<input type = \"lable\" name = \"Tên_điều_khiển\" value = \"Giá trị\">"},{"key":"B","text":"<input type = \"checkbox\" name = \"Tên_điều_khiển\" value = \"Giá trị\">"},{"key":"C","text":"<input type = \"audio\" name = \"Tên_điều_khiển\" value = \"Giá trị\">"},{"key":"D","text":"<input type = \"text\" name = \"Tên_điều_khiển\" value = \"Giá trị\">"}]'::jsonb),
  ('afd9cc5a-0a28-4b62-ae6a-3856f6cf0069'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** HUE-AZOTA

Trong ngôn ngữ HTML, đoạn mã lệnh nào sau đây là ĐÚNG để tạo một hình ảnh có độ rộng 200px, độ cao 150px và tên tệp ảnh là "du_lich_Hue.jpg"?', '[{"key":"A","text":"<image src=\"du_lich_Hue.jpg\" width=\"150\" height=\"200\">"},{"key":"B","text":"<img src=\"du_lich_Hue.jpg\" width=\"200\" height=\"150\">"},{"key":"C","text":"<img href=\"du_lich_Hue.jpg\" width=\"200\" height=\"150\">"},{"key":"D","text":"<picture src=\"du_lich_Hue.jpg\" width=\"200\" height=\"150\">"}]'::jsonb),
  ('800a4551-f8bb-4b5f-a977-67d3c423e382'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** HUE-AZOTA

Lựa chọn nào sau đây dùng để kết nối 32 máy tính trong phòng thực hành Tin học thành một mạng LAN?', '[{"key":"A","text":"1 switch 24 cổng."},{"key":"B","text":"2 switch 24 cổng."},{"key":"C","text":"1 switch 16 cổng."},{"key":"D","text":"4 switch 8 cổng."}]'::jsonb),
  ('8b233f32-6f87-4527-a4de-c2525896e054'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** NGHỆ AN

Khi nói về đặc điểm quan trọng nhất của ngành Trí tuệ nhân tạo, thì phương án nào sau đây là chính xác nhất?', '[{"key":"A","text":"Giúp máy tính tính toán có thể thực hiện nhanh các phép toán như con người"},{"key":"B","text":"Giúp máy tính thực hiện được nhiều phần mềm một lúc."},{"key":"C","text":"Giúp máy tính có thể làm những công việc mang tính trí tuệ con người."},{"key":"D","text":"Giúp máy tính tự động xử lí khối lượng lớn dữ liệu rất nhanh và chính xác."}]'::jsonb),
  ('ca403a2b-c7b9-4848-a3ba-e72b5562d2ee'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** NGHỆ AN

Trong một mạng máy tính, điều kiện nào sau đây giúp các máy tính giao tiếp được với nhau?', '[{"key":"A","text":"Có chung một phần mềm."},{"key":"B","text":"Có chung một giao thức mạng."},{"key":"C","text":"Có chung một loại cáp."},{"key":"D","text":"Có chung một mạng Internet."}]'::jsonb),
  ('37a6c619-5d0d-460e-a0c0-e61a490ff7e7'::uuid, '12-G', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** NGHỆ AN

Việc nào sau đây không phải là công việc của kĩ sư quản trị mạng phải làm?', '[{"key":"A","text":"Quản lí thiết bị mạng, vận hành mạng."},{"key":"B","text":"Cài đặt các phần mềm lập trình mạng."},{"key":"C","text":"Bảo vệ mạng trước các nguy cơ bị tấn công."},{"key":"D","text":"Khắc phục sự cố mạng."}]'::jsonb),
  ('434eaa7a-5b75-49ce-a215-30e42f6330b0'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** NGHỆ AN

Phương án nào sau đây là số lượng cấp tiêu đề mục mà ngôn ngữ HTML hỗ trợ?', '[{"key":"A","text":"4"},{"key":"B","text":"5"},{"key":"C","text":"6"},{"key":"D","text":"7"}]'::jsonb),
  ('1f068930-078f-432c-ad31-c16577e3c72a'::uuid, '12-F', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** NGHỆ AN

Trong văn bản HTML, để tạo biểu mẫu (form), phương án nào sau thể hiện đúng mục đích của thuộc tính action?', '[{"key":"A","text":"Xác định phương thức gửi dữ liệu đến máy chủ để xử lí."},{"key":"B","text":"Xác định tài nguyên web sẽ tiếp nhận và xử lí dữ liệu mà người dùng vừa gửi đến máy chủ."},{"key":"C","text":"Xác định khai báo điều khiển nhập dữ liệu kí tự trên nhiều dòng trong biểu mẫu."},{"key":"D","text":"Xác định khai báo các mục lựa chọn cho phép người dùng chọn nhiều lựa chọn trong biểu mẫu."}]'::jsonb),
  ('f705ca89-aa79-47d1-a754-4d57066b4c75'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** NGHỆ AN

Phát biểu nào sau đây là ĐÚNG về bộ chọn lớp trong ngôn ngữ HTML?', '[{"key":"A","text":"Trong khai báo, trước Tên_bộ_chọn_lớp là dấu chấm (#) và nó cho dùng để định dạng cho nhiều phần tử."},{"key":"B","text":"Bộ chọn lớp thường được dùng để khai báo các quy tắc định dạng được áp dụng cho một phần tử trong văn bản HTML."},{"key":"C","text":"Trong khai báo, trước Tên_bộ_chọn_lớp là dấu chấm (;), sau tên lớp là nhiều thuộc tính."},{"key":"D","text":"Bộ chọn lớp thường được dùng để khai báo các quy tắc định dạng được áp dụng chung cho nhiều phần tử trong văn bản HTML."}]'::jsonb),
  ('1c2eb5f1-a4fc-4bb4-ad27-7dd119b56a20'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** NGHỆ AN

Trong ngôn ngữ HTML, phương án nào sau đây là cú pháp đúng để khai báo việc chèn tệp ảnh có tên là “hoaphuong.jpg” vào một trang web?', '[{"key":"A","text":"<img alt=\"ảnh hoa phượng\" \"hoaphuong.jpg\"width=\"150\" height=\"200\">"},{"key":"B","text":"<img href=\"hoaphuong.jpg\" alt=\"ảnh hoa phượng\" width=\"150\" height=\"200\">"},{"key":"C","text":"<img link=\"hoaphuong.jpg\" alt=\"ảnh hoa phượng\" width=\"150\" height=\"200\">"},{"key":"D","text":"<img src=\"hoaphuong.jpg\" alt=\"ảnh hoa phượng\" width=\"150\" height=\"200\">"}]'::jsonb)
) AS v(id, topic_code, question_type, cognitive_level, track, content_md, options)
JOIN public.topics t ON t.code = v.topic_code
ON CONFLICT (id) DO NOTHING;

INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
SELECT v.question_id, v.correct_answer, v.explanation_md
FROM (VALUES
  ('3d022ed7-6586-48ba-a001-8abc6515db91'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Chẩn đoán nhanh bệnh dựa trên dữ liệu bệnh án điện tử.'),
  ('e35dca33-d955-49e9-abda-c695ae1372c6'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Báo cáo video và đề xuất góp ý tích cực để người làm nội dung điều chỉnh phù hợp hơn.'),
  ('79907ffb-240a-4ea2-a80b-a52aed96e482'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: <html>, <head>, <body>.'),
  ('e10cf2a8-4ef9-4050-a5ae-e154e6b3a044'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Định tuyến, chuyển tiếp dữ liệu giữa các mạng khác nhau.'),
  ('41c55b6f-a823-4563-a29d-9b38dae586ec'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: 1 → 4 → 2 → 3.'),
  ('49c53478-6cdb-4f3e-a76b-adb1762c9955'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Địa chỉ IP đích và bảng định tuyến để xác định đường đi tối ưu.'),
  ('2ab8722a-14e5-4b9a-a8e3-2f75d14c04c7'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Quản trị dự án công nghệ thông tin.'),
  ('67cdc239-cc40-4b2d-a403-91a08710006a'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Hạn chế phạm vi tìm kiếm dựa trên bộ lọc do người dùng thiết lập trước đó.'),
  ('3661bf90-4dc3-449f-a8a7-d4be4fd447b4'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Đỏ.'),
  ('a1ccd9cd-589e-4aa2-a91a-f3509c51b2ca'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: background-color.'),
  ('e1298478-fed5-40e0-a3ac-17dce178e923'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Không, AI chỉ thay thế con người ở một số công việc cụ thể.'),
  ('65cec810-70fc-44f8-a91c-230c229d205d'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: <img src="Hoatdongl.jpg" alt="Hoạt động 1">'),
  ('a8d51089-102d-4307-afe9-2700eec933f9'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Tham gia và vận động mọi người ủng hộ vùng bị thiên tai với mặt trận tổ quốc Việt Nam.'),
  ('8c4512c0-7a65-4176-a8e9-b602c6415b99'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Định danh thiết bị và hỗ trợ định tuyến dữ liệu.'),
  ('4b58485d-f1bf-48e1-aa78-8dc5f2fc781c'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Chia sẻ những bài viết chính thống, lan tỏa giá trị lịch sử và khơi dậy lòng tự hào dân tộc.'),
  ('b9e0fab1-5324-4a13-a372-ce9daafd55cb'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: 9'),
  ('be520bf9-b936-4c7d-a04c-82c8feaa095d'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: alt'),
  ('f18a7d31-31ab-43b3-a49e-9086ec2161aa'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: xuly. php, POST'),
  ('d7154918-5eb2-4b98-a5d7-7462e556f961'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Ngăn chặn truy cập trái phép, bảo vệ dữ liệu hệ thống.'),
  ('bd3b5596-de6f-4b89-a943-1bc7ec61c9ce'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Tôn trọng ý kiến người khác dù khác biệt.'),
  ('352cfdcf-7896-4b33-a7d5-6d0515b6ced2'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: AI có thể hiểu và phân tích ngôn ngữ tự nhiên.'),
  ('df72ea3f-61ee-48bd-a057-80f98bdb6c7e'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Hiển thị "Tên video" thay thế khi video không thể phát được.'),
  ('068a3387-a3ca-450e-ac07-30bab7a3dbe8'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Kiểm chứng kỹ thông tin và cẩn trọng khi chia sẻ.'),
  ('0a19a61b-9a65-497d-a7b3-1cc0b74c2dd4'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Trao đổi nhanh, không bị giới hạn khoảng cách.'),
  ('d8470b9b-3863-466e-a11f-8ebb4c49809d'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Gợi ý các video phù hợp với sở thích, lịch sử người dùng.'),
  ('5a5aa2d2-c81a-4d02-a882-4f6b414499c1'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: AI hẹp và AI tổng quát.'),
  ('0643ed29-052d-4a3e-a2f0-ce30810e7f67'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: <!-- ... -->'),
  ('b54fad25-97ef-4e1c-ab96-a3001e7c6832'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Mạng máy tính.'),
  ('cef271b8-cf54-468f-a547-2e342809352a'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Xâm phạm quyền riêng tư của người dùng.'),
  ('768fc2dd-9d8a-42aa-af85-490b63bc0d03'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Thiết lập chia sẻ máy in trên máy tính A và kết nối máy tính B đến máy in.'),
  ('269619c0-de36-4e0f-a6a9-bdd2945eab6a'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Trí tuệ như con người.'),
  ('3aa7136c-8153-48b7-a650-7055fe94af14'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Doanh nghiệp ngày càng phụ thuộc vào hệ thống công nghệ thông tin.'),
  ('7c0850d4-1c5c-4941-ab9a-20de4024ef89'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Không phụ thuộc vào thời gian, địa điểm.'),
  ('17bcd1cd-781c-4d66-aae1-d1816329cc13'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: <a href="https://vnexpress.vn/">VnExpress</a>'),
  ('8f883253-809f-462b-adfc-1eaccb1765ed'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Đảm bảo tính bảo mật dữ liệu.'),
  ('47ff0d30-3e1b-4e79-aee3-b2dcbdbcf57b'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Hệ thống tự lái không ngừng được cải tiến.'),
  ('d781b5d6-5944-489a-a2e4-87bb5b254818'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: <a href= “https://facebook.com”> <img src=“fb.png”> </a>'),
  ('90ebecc4-f007-41e3-ae3d-96460800ec91'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: border: 1px solid black;'),
  ('38b7c4e8-4960-488d-a904-ed98aa3d72ac'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: “Khoa học tự nhiên” màu xanh lá.'),
  ('1438d5ba-3a6e-43c9-aca7-01cb7b58eb65'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Máy tính ngày càng nhanh hỏng.'),
  ('26002cd9-07d7-4ea7-abab-6d2625c77cba'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Router'),
  ('2687e913-ba50-4d56-a3e9-9e8ee6991575'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Thích nghi với sự thay đổi nhanh chóng trong công nghệ.'),
  ('91488e8a-1efd-44ec-a7d8-b4178664a80e'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Hệ thống máy tính có khả năng thực hiện các hành vi thông minh như con người.'),
  ('0f053ef2-824d-4c57-ad47-d77061cd935b'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: a:hover {background-color: yellow; color: red;}'),
  ('819a74f5-991b-4125-af54-ec3bae3015c3'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: <a>'),
  ('a6d456ee-f791-463d-a94b-f9d3b0b8b789'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Đảm bảo an toàn cho hệ thống và dữ liệu.'),
  ('8d8055f5-cecd-47ee-a5d8-bf976ca85d50'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Cảm nhận và hiểu biết môi trường thông qua các cảm biến và thiết bị đầu vào.'),
  ('29999156-85bd-45a4-a21a-678de1f2edab'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: 300x400.'),
  ('638867bd-4ac5-43dc-ae29-7f59e3009136'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Cáp Ethernet.'),
  ('85199189-1310-422f-a7aa-cea935bf5852'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Thảo luận một cách tích cực.'),
  ('280b1ac1-021d-4811-a1e8-e8f84d38d928'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: table { border: 4px solid; padding: 18px }'),
  ('10d93a16-636e-4391-a4e9-ea000682b4b9'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Mở rộng kết nối xã hội.'),
  ('6417ec6a-864a-4d2f-a224-5e4b019e0332'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: <td></td>'),
  ('17f534a5-2d8d-4815-a546-b0db211f9877'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: IP là địa chỉ mạng, MAC là địa chỉ thiết bị vật lý.'),
  ('4aa9b899-c524-4192-a23f-4300e8d6888c'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Học.'),
  ('87a790af-571f-4748-ac79-50a3c2010a1f'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: <video src="Doanca.mp4" controls ></video>'),
  ('c0cf59e2-95a3-45ca-accc-3b7cc9dba841'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Phân tích dữ liệu, trích xuất tri thức và đề xuất giải pháp hiệu quả nhất để giải quyết vấn đề.'),
  ('40be5c3c-bebf-4836-a166-feeb8960ef42'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: <a href = "https://vnuhcm.edu.vn/"> Đại học quốc gia </a>'),
  ('cde60a44-921b-422e-aa19-7dbc8dfc6968'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Phát triển cảm xúc như con người.'),
  ('a9d1f43d-d764-4722-ae7a-f14d91be8e11'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Định dạng in nghiêng cụm từ Đoạn văn bản'),
  ('8e2b81e2-cb82-4349-a4e7-6f39cde408b5'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Gia tăng các cuộc tấn công mạng quy mô toàn cầu.'),
  ('0ec14bd5-4df9-4a6a-a90f-034a53542622'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: (1) - (3) - (2).'),
  ('0c19d319-96b7-4575-a98a-52b772d22945'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: <label>Tên học sinh: <input type = "text" name="txtten"></label>'),
  ('fe3062c2-1737-45b1-a887-3d922554c630'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: #image-style img { padding-top: 10px; padding-bottom: 10px; border-radius: 10px; background-color: blue;}'),
  ('6910a9d8-ba85-41c5-a7fc-99dc9b64e77b'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Chuyên viên thiết kế đồ họa.'),
  ('740a0d87-ae7f-4e46-ad4f-dc90402a37e4'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Sử dụng AI tạo sinh để tạo ra thuốc chữa bệnh theo yêu cầu.'),
  ('6f61a1eb-4e45-403b-abbc-ccb4bb964a8b'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Cơ chế điều chỉnh tốc độ truyền dữ liệu giữa nguồn và đích.'),
  ('feadb0b0-5c58-4f46-ae38-cfc52c575934'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Không gian mạng cung cấp một nền tảng giúp người khiếm thính, khiếm ngôn dễ dàng giao tiếp mà không cần người hỗ trợ.'),
  ('3f6e3e3c-b638-4691-a1a8-a50fb3be4a81'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Tạo một siêu liên kết, giúp kết nối trang web hiện tại với trang Google.'),
  ('5fe57ad1-075a-4ffe-aef5-5e3bf9345e45'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Kiến thức về phần cứng.'),
  ('7bb05cc1-15be-4a80-a9b8-b2703abaab0c'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: <input type = "text" name = "Tên_điều_khiển" value = "Giá trị">'),
  ('afd9cc5a-0a28-4b62-ae6a-3856f6cf0069'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: <img src="du_lich_Hue.jpg" width="200" height="150">'),
  ('800a4551-f8bb-4b5f-a977-67d3c423e382'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: 2 switch 24 cổng.'),
  ('8b233f32-6f87-4527-a4de-c2525896e054'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Giúp máy tính có thể làm những công việc mang tính trí tuệ con người.'),
  ('ca403a2b-c7b9-4848-a3ba-e72b5562d2ee'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Có chung một giao thức mạng.'),
  ('37a6c619-5d0d-460e-a0c0-e61a490ff7e7'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Cài đặt các phần mềm lập trình mạng.'),
  ('434eaa7a-5b75-49ce-a215-30e42f6330b0'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: 6'),
  ('1f068930-078f-432c-ad31-c16577e3c72a'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Xác định tài nguyên web sẽ tiếp nhận và xử lí dữ liệu mà người dùng vừa gửi đến máy chủ.'),
  ('f705ca89-aa79-47d1-a754-4d57066b4c75'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Bộ chọn lớp thường được dùng để khai báo các quy tắc định dạng được áp dụng chung cho nhiều phần tử trong văn bản HTML.'),
  ('1c2eb5f1-a4fc-4bb4-ad27-7dd119b56a20'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: <img src="hoaphuong.jpg" alt="ảnh hoa phượng" width="150" height="200">')
) AS v(question_id, correct_answer, explanation_md)
JOIN public.questions q ON q.id = v.question_id
ON CONFLICT (question_id) DO NOTHING;

-- Batch 5 (80 câu)
INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
SELECT v.id, t.id, NULL, v.question_type, v.cognitive_level, v.track, v.content_md, v.options, false, true, false
FROM (VALUES
  ('d3cd5f74-cce2-4ca3-ac25-b803fb57229a'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** NGHỆ AN

An thực hiện chèn tệp video “meyeucon.mp4” vào trang web bằng ngôn ngữ HTML. Thao tác khai báo nào sau đây của An là đúng?', '[{"key":"A","text":"<audio href=\"meyeucon.mp4\" controls> </audio>"},{"key":"B","text":"<audio src=\"meyeucon.mp4\" controls> </audio>"},{"key":"C","text":"<video src=\"meyeucon.mp4\" controls> </video>"},{"key":"D","text":"<video href=\"meyeucon.mp4\" controls> </video>"}]'::jsonb),
  ('44045a89-5963-4379-a583-5ef0c7d21f46'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** QUANG BING-LAN2

Nếu muốn thêm một đoạn văn bản mới vào trang HTML, ta cần sử dụng thẻ nào sau đây?', '[{"key":"A","text":"<div>."},{"key":"B","text":"<h2>."},{"key":"C","text":"<span>."},{"key":"D","text":"<p>."}]'::jsonb),
  ('d61615e3-e83a-4a30-a97c-8564a19c9f8e'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** QUANG BING-LAN2

Để chèn ảnh có chiều rộng 300px và chiều cao 200px từ thư mục "images" vào trang web, ta sẽ dùng mã nào sau đây?', '[{"key":"A","text":"<img src=\"images/photo.jpg\">."},{"key":"B","text":"<img src=\"images/photo.jpg\" style=\"width:300;height:200;\">."},{"key":"C","text":"<img src=\"images/photo.jpg\" width=\"300\" height=\"200\">."},{"key":"D","text":"<img width=\"300\" height=\"200\" src=\"photo.jpg\">."}]'::jsonb),
  ('1787f620-ce93-49b5-a658-4629eb0946af'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** QUANG BING-LAN2

Để tạo một bảng có khung màu đen, dày 2px và dạng đường kẻ liền, ta sẽ dùng mã nào sau đây trong thẻ <table>?', '[{"key":"A","text":"<table border=\"2px black\">."},{"key":"B","text":"<table border=\"2 solid black\">."},{"key":"C","text":"<table style=\"border-color:black;\">."},{"key":"D","text":"<table style=\"border:2px solid black;\">."}]'::jsonb),
  ('4a060e37-6ef1-461b-a028-bdfe74a79b5d'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** QUANG BING-LAN2

Để xác định kiểu kí tự đầu dòng trong danh sách không có thứ tự, thuộc tính nào sau đây được dùng?', '[{"key":"A","text":"start."},{"key":"B","text":"type."},{"key":"C","text":"text-align."},{"key":"D","text":"list-style-type."}]'::jsonb),
  ('a48edd35-c3a9-4555-a326-1f2b7d7d8837'::uuid, '12-A', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** QUANG BING-LAN2

Phương án nào sau đây là điểm khác biệt lớn giữa AI và các chương trình thông thường?', '[{"key":"A","text":"Có thể chạy không cần phần cứng."},{"key":"B","text":"Không cần cập nhật phần mềm."},{"key":"C","text":"Tự học và thích nghi từ kinh nghiệm."},{"key":"D","text":"Không dùng dữ liệu đầu vào."}]'::jsonb),
  ('52cad28b-ed2f-4c81-a137-403f03d666be'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** QUANG BING-LAN2

Trường hợp nào sau đây DHCP (Dynamic Host Configuration Protocol) sử dụng trong một mạng TCP/IP?', '[{"key":"A","text":"Đảm bảo việc truyền tải dữ liệu không bị mất mát."},{"key":"B","text":"Phân phát tự động địa chỉ IP cho các thiết bị kết nối vào mạng."},{"key":"C","text":"Cung cấp tên miền cho các trang web trên Internet."},{"key":"D","text":"Phân giải các địa chỉ IP thành tên miền dễ nhớ."}]'::jsonb),
  ('2abd4787-c7e6-4430-adba-416ecf212bea'::uuid, '12-A', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** QUANG BING-LAN2

Phương án nào sau đây mô tả sự khác biệt cơ bản giữa AI và các chương trình máy tính truyền thống?', '[{"key":"A","text":"AI chỉ có thể hoạt động khi có kết nối internet."},{"key":"B","text":"AI có thể thực hiện các tác vụ mà không cần sự can thiệp của con người."},{"key":"C","text":"AI sử dụng phần cứng mạnh mẽ hơn các phần mềm truyền thống."},{"key":"D","text":"AI chỉ có thể thực hiện những tác vụ đơn giản như các chương trình truyền thống."}]'::jsonb),
  ('d8c8cf61-170e-4e27-a067-db1995e20c81'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** QUANG BING-LAN2

Phương án nào dưới đây là chức năng của Wireless Access Point (WAP) trong mạng không dây?', '[{"key":"A","text":"Kết nối các thiết bị mạng qua cáp Ethernet."},{"key":"B","text":"Quản lý và phân phối các địa chỉ IP trong mạng."},{"key":"C","text":"Cung cấp kết nối mạng không dây cho các thiết bị di động."},{"key":"D","text":"Chuyển tiếp dữ liệu qua các thiết bị mạng LAN."}]'::jsonb),
  ('329a8795-2394-4380-a731-5ec5351e6322'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** QUANG BING-LAN2

Lựa chọn nào dưới đây là ứng dụng thực tế của AI trong ngành y tế?', '[{"key":"A","text":"Phân tích và chẩn đoán hình ảnh y học như X-quang, CT-scan."},{"key":"B","text":"Tự động tính toán chi phí điều trị cho bệnh nhân."},{"key":"C","text":"Thực hiện phẫu thuật mà không cần sự can thiệp của bác sĩ."},{"key":"D","text":"Quản lý lịch trình khám bệnh của bác sĩ."}]'::jsonb),
  ('0e02eac1-259d-457a-a3e4-a48bc49d4ba2'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** QUANG BING-LAN2

Lựa chọn nào sau đây mô tả đúng chức năng của SWITCH?', '[{"key":"A","text":"Kết nối tất cả các thiết bị trong mạng mà không phân biệt thiết bị đích."},{"key":"B","text":"Cung cấp kết nối không dây cho các thiết bị trong mạng."},{"key":"C","text":"Chuyển tiếp dữ liệu đến thiết bị đích dựa trên địa chỉ MAC."},{"key":"D","text":"Tăng cường tốc độ truyền dữ liệu giữa các thiết bị mạng."}]'::jsonb),
  ('f76f6513-0c56-4a50-a925-e0af1c50e53e'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** QUANG BING-LAN2

Phương án nào sau đây là ví dụ tiêu biểu cho việc áp dụng AI trong giáo dục?', '[{"key":"A","text":"Phân tích kết quả học tập và đề xuất nội dung phù hợp."},{"key":"B","text":"Bảng điện tử cảm ứng."},{"key":"C","text":"Máy chiếu không dây."},{"key":"D","text":"Ứng dụng tra cứu từ điển."}]'::jsonb),
  ('47c25ba1-6a95-40e6-a465-69f77b0046a7'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** BAC GIANG-AZOTA

Trong CSS, thuộc tính nào được sử dụng để tạo khoảng cách giữa các phần tử HTML?', '[{"key":"A","text":"spacing."},{"key":"B","text":"padding."},{"key":"C","text":"border."},{"key":"D","text":"margin."}]'::jsonb),
  ('3a4a7026-38de-4fd7-aead-eb1b996baea4'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** BAC GIANG-AZOTA

Phương án nào cho bên dưới mô tả đúng định dạng của văn bản để hiển thị chữ màu trắng, nền màu hồng, căn giữa nội dung đoạn văn bản?', '[{"key":"A","text":"p {color: pink; background-color: white;text-align: center;}"},{"key":"B","text":"p {font-size: 16px; background: pink; text-align: right;}"},{"key":"C","text":"p {text-decoration: underline; color: white;text-align: left;}"},{"key":"D","text":"p {color: white;background-color: pink;text-align: center;}"}]'::jsonb),
  ('51de8321-e87a-4772-a679-7e3da2feb965'::uuid, '12-D', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** BAC GIANG-AZOTA

Trong buổi chụp ảnh kỉ yếu, Hoa đã chụp một bức ảnh rồi đăng bức ảnh đó lên Facebook và gắn thẻ (tag) tất cả các bạn trong lớp, bao gồm cả Lan. Tuy nhiên, Lan không thích vì thấy ảnh của mình không đẹp. Phương án nào sau đây là hành động phù hợp và thể hiện tính nhân văn Lan nên làm?', '[{"key":"A","text":"Nhắn tin riêng cho Hoa và yêu cầu cô ấy gỡ bức ảnh đã đăng."},{"key":"B","text":"Chụp một bức ảnh \"trả đũa\" Hoa và đăng lên mạng xã hội."},{"key":"C","text":"Bình luận vào bức ảnh và yêu cầu Hoa gỡ ảnh xuống."},{"key":"D","text":"Im lặng và không làm gì cả."}]'::jsonb),
  ('67a7a693-fca0-49e4-ae3c-2534e9d3e515'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** BAC GIANG-AZOTA

Chức năng của giao thức IP là gì?', '[{"key":"A","text":"Đảm bảo truyền tải dữ liệu đúng thứ tự trong mạng."},{"key":"B","text":"Định danh và định tuyến các gói dữ liệu trong mạng."},{"key":"C","text":"Quản lý truyền dữ liệu theo từng ứng dụng trong mạng."},{"key":"D","text":"Truyền tải và trao đổi thông tin giữa máy chủ web và trình duyệt web."}]'::jsonb),
  ('744c6ef0-9274-4c1c-a46e-3e940c81763b'::uuid, '12-D', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** BAC GIANG-AZOTA

Phương án nào dưới đây đúng khi nói về ưu điểm của giao tiếp trong không gian mạng?', '[{"key":"A","text":"Không bị giới hạn về thời gian và địa điểm."},{"key":"B","text":"Có độ tin cậy cao."},{"key":"C","text":"Không bị ảnh hưởng bởi các sự cố kĩ thuật đường truyền."},{"key":"D","text":"Dễ dàng kiểm soát nguồn thông tin."}]'::jsonb),
  ('f866220e-a75a-4115-ab7d-3f05b25c2870'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** BAC GIANG-AZOTA

Chức năng nào của Google Dịch (Google Translate) thể hiện rõ nhất đặc trưng trí tuệ nhân tạo?', '[{"key":"A","text":"Nhận dạng khuôn mặt của người dùng."},{"key":"B","text":"Nhận dạng chữ viết tay và chuyển thành văn bản."},{"key":"C","text":"Nhận dạng và đọc văn bản, tự động phát hiện ra ngôn ngữ và phiên dịch tức thời."},{"key":"D","text":"Tìm kiếm và sửa lỗi chính tả trong văn bản."}]'::jsonb),
  ('4da6c3c6-790e-4249-a6d3-22d0dc07d162'::uuid, '12-G', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** BAC GIANG-AZOTA

Nghề nào sau đây chuyên về việc duy trì và đảm bảo hoạt động ổn định của hệ thống mạng máy tính?', '[{"key":"A","text":"Chuyên viên phân tích dữ liệu."},{"key":"B","text":"Thiết kế đồ họa."},{"key":"C","text":"Quản trị mạng."},{"key":"D","text":"Lập trình viên ứng dụng."}]'::jsonb),
  ('255a3ca8-0b25-4cc4-a1c2-0df815d50101'::uuid, '12-D', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** BAC GIANG-AZOTA

Khi ứng xử trong không gian mạng, người tham gia cần thực hiện các nguyên tắc nào sau đây?', '[{"key":"A","text":"Lịch sự, tôn trọng người khác và tuân thủ pháp luật."},{"key":"B","text":"Lịch sự, chia sẻ rộng rãi mọi thông tin cá nhân của mình một cách chính xác và trung thực."},{"key":"C","text":"Lịch sự, tôn trọng người khác, tích cực chia sẻ mọi thông tin."},{"key":"D","text":"Lịch sự, tôn trọng, luôn làm theo yêu cầu của người khác."}]'::jsonb),
  ('391be22f-01b4-4ea4-a7e2-f3710f4d1624'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** BAC GIANG-AZOTA

Trong mạng LAN, một máy tính có địa chỉ IP 192.168.1.100. Hỏi địa chỉ IP nào sau đây cũng là địa chỉ của một máy tính khác trong mạng?', '[{"key":"A","text":"192.168.3.11"},{"key":"B","text":"192.168.1.10"},{"key":"C","text":"192.168.2.12"},{"key":"D","text":"192.168.0.255"}]'::jsonb),
  ('d1cd9b98-53b1-4018-ade1-b70bb00a8f6e'::uuid, '12-A', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** BAC GIANG-AZOTA

Điểm khác biệt chính giữa khả năng suy luận và khả năng học của hệ thống AI là gì?', '[{"key":"A","text":"Khả năng suy luận liên quan đến việc giao tiếp với con người, trong khi khả năng học chỉ tập trung vào dữ liệu."},{"key":"B","text":"Khả năng suy luận và khả năng học không có sự khác biệt đáng kể nào."},{"key":"C","text":"Khả năng học chỉ áp dụng cho việc giải quyết vấn đề, trong khi khả năng suy luận dùng để hiểu ngôn ngữ tự nhiên."},{"key":"D","text":"Khả năng học tập trung vào tích lũy tri thức từ dữ liệu, trong khi khả năng suy luận áp dụng tri thức để đưa ra kết luận."}]'::jsonb),
  ('8b02faee-ba6b-48b5-acd4-9dbf04a48bd2'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** BAC GIANG-AZOTA

Hoa cần kết nối máy tính với Switch để truy cập Internet,Hoa cần thực hiện theo thứ tự các bước nào sau đây?
1. Cắm một đầu dây cáp vào cổng LAN trên máy tính.
2. Chuẩn bị một dây cáp mạng có hai đầu RJ45.
3. Khởi động trình duyệt web.
4. Cắm đầu dây cáp còn lại vào cổng LAN trên Switch.', '[{"key":"A","text":"1 → 3 → 2 → 4."},{"key":"B","text":"3 → 1 → 2 → 3."},{"key":"C","text":"2 → 1 → 4 → 3."},{"key":"D","text":"4 → 2 → 1 → 3."}]'::jsonb),
  ('7a1cd551-fce0-4029-a386-b627a1ad304b'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** VUNG TAU-LAN 2-Made 4003

Trí tuệ nhân tạo KHÔNG bao gồm lĩnh vực nào sau đây?', '[{"key":"A","text":"Thị giác máy tính."},{"key":"B","text":"Nhận dạng giọng nói."},{"key":"C","text":"Thiết kế mạch điện."},{"key":"D","text":"Học máy (Machine Learning)."}]'::jsonb),
  ('c6a7b4c8-af1c-464f-aeeb-6e5a72c64a99'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** VUNG TAU-LAN 2-Made 4003

Thuộc tính target="_blank" trong thẻ <a> có tác dụng gì?', '[{"key":"A","text":"Đổi màu liên kết."},{"key":"B","text":"Mở liên kết trong cửa sổ mới."},{"key":"C","text":"Làm mờ liên kết."},{"key":"D","text":"Bỏ đường gạch chân liên kết."}]'::jsonb),
  ('15eedad8-6136-4fa1-ab32-5c2544a26a53'::uuid, '12-B', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** VUNG TAU-LAN 2-Made 4003

Vì sao cần sử dụng địa chỉ IP trong mạng máy tính?', '[{"key":"A","text":"Để tăng tính bảo mật."},{"key":"B","text":"Để định danh các thiết bị và đảm bảo liên lạc đúng đích."},{"key":"C","text":"Để tăng tốc độ kết nối Internet."},{"key":"D","text":"Để mã hóa dữ liệu trên mạng."}]'::jsonb),
  ('0fcd2c39-a59f-4021-a156-9dad2e3752e8'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** VUNG TAU-LAN 2-Made 4003

Trong một mạng LAN, nếu một máy tính không truy cập được Internet còn các máy khác vẫn bình thường, nguyên nhân hợp lý nhất là gì?', '[{"key":"A","text":"Router không hoạt động."},{"key":"B","text":"Lỗi phần mềm diệt virus."},{"key":"C","text":"Modem bị mất nguồn."},{"key":"D","text":"Máy đó chưa được cấp hoặc cấp địa chỉ IP chưa đúng."}]'::jsonb),
  ('0dce915c-0512-4a37-a07a-178583d8cff0'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** VUNG TAU-LAN 2-Made 4003

Khả năng nhận diện khuôn mặt là ứng dụng của AI trong lĩnh vực nào?', '[{"key":"A","text":"Quản trị mạng."},{"key":"B","text":"Lập trình hệ website."},{"key":"C","text":"Thiết kế đồ họa."},{"key":"D","text":"Xử lý ảnh."}]'::jsonb),
  ('0d2757e3-4896-49ff-af60-2b1372c4a6ba'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** VUNG TAU-LAN 2-Made 4003

Thẻ nào sau đây KHÔNG cùng loại với các thẻ khác?', '[{"key":"A","text":"<br>"},{"key":"B","text":"<img>"},{"key":"C","text":"<hr>"},{"key":"D","text":"<u>"}]'::jsonb),
  ('1e6bb686-8288-457e-a7bb-002ce324d83b'::uuid, '12-D', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** VUNG TAU-LAN 2-Made 4003

Dịch vụ nào sau đây KHÔNG phải dịch vụ giao tiếp trong không gian mạng?', '[{"key":"A","text":"Dịch vụ thư điện tử."},{"key":"B","text":"Dịch vụ mạng xã hội Facebook."},{"key":"C","text":"Dịch vụ “bác sĩ gia đình” chăm sóc sức khỏe tại nhà."},{"key":"D","text":"Dịch vụ nhắn tin trực tuyến Zalo."}]'::jsonb),
  ('e40340be-b543-477d-a3b7-70ea3a3f8229'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** VUNG TAU-LAN 2-Made 4003

Nội dung của các ô trong tiêu đề của bảng được đặt trong các thẻ nào sau đây?', '[{"key":"A","text":"<td> </td>"},{"key":"B","text":"<table> </table>"},{"key":"C","text":"<th> </th>"},{"key":"D","text":"<tr> </tr>"}]'::jsonb),
  ('c10e5f68-a346-4b48-aaac-d009c160bfb1'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** VUNG TAU-LAN 2-Made 4003

Thẻ <head></head> KHÔNG có đặc điểm nào sau đây?', '[{"key":"A","text":"Thường chứa thẻ <title> </title>"},{"key":"B","text":"Có cả thẻ đóng và mở."},{"key":"C","text":"Nằm trong thẻ <body> </body>"},{"key":"D","text":"Dùng để khai báo các nội dung thuộc phần mở đầu của trang web."}]'::jsonb),
  ('e028cdfc-d87b-498b-abbd-f5fda83fda96'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** VUNG TAU-LAN 2-Made 4003

Vị trí công việc nào thường chịu trách nhiệm quản lý toàn bộ quá trình triển khai một dự án phần mềm, từ lên kế hoạch đến khi hoàn thành và bàn giao?', '[{"key":"A","text":"Chuyên viên SEO (Tối ưu hóa công cụ tìm kiếm)."},{"key":"B","text":"Quản lý dự án CNTT."},{"key":"C","text":"Kỹ sư mạng viễn thông."},{"key":"D","text":"Chuyên gia về trí tuệ nhân tạo (AI)."}]'::jsonb),
  ('f88da980-6eb3-45b2-a6ce-12ae452b40e2'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** VUNG TAU-LAN 2-Made 4003

Nguy cơ nào sau đây là hiện hữu nếu AI được dùng trong giám sát xã hội?', '[{"key":"A","text":"Tăng tốc độ xử lý."},{"key":"B","text":"Hạn chế quyền riêng tư cá nhân."},{"key":"C","text":"Cải thiện an ninh mạng."},{"key":"D","text":"Tăng nguy cơ tội phạm."}]'::jsonb),
  ('36e03d12-6206-4ad1-a268-f91c61073fbc'::uuid, '12-G', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** VUNG TAU-LAN 2-Made 4003

Ngành nghề nào trong lĩnh vực CNTT liên quan đến việc thu thập, xử lý, phân tích và diễn giải các tập dữ liệu lớn để đưa ra các quyết định kinh doanh sáng suốt?', '[{"key":"A","text":"An ninh mạng."},{"key":"B","text":"Thiết kế giao diện người dùng (UI/UX)."},{"key":"C","text":"Phát triển web."},{"key":"D","text":"Phân tích dữ liệu."}]'::jsonb),
  ('7b50f2ee-63c4-438b-a322-4b4099d0cb83'::uuid, '12-F-CS', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'cs'::public.topic_track, '> 📚 **Tài liệu ôn thi:** VUNG TAU-LAN 2-Made 4003

Vai trò của học máy (machine learning) trong trí tuệ nhân tạo là gì?', '[{"key":"A","text":"AI dùng cảm biến để phát âm thanh."},{"key":"B","text":"Hỗ trợ AI trong việc lưu trữ dữ liệu."},{"key":"C","text":"AI học từ dữ liệu để cải thiện hiệu suất."},{"key":"D","text":"Giúp AI sử dụng phần mềm đồ họa."}]'::jsonb),
  ('60852271-5377-46ac-aef0-42fc9872f4cc'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** LAO CAI

1. Switch hoạt động ở lớp nào của mô hình OSI?', '[{"key":"A","text":"Lớp 1 (lớp vật lý)."},{"key":"B","text":"Lớp 2 (lớp dữ liệu)."},{"key":"C","text":"Lớp 3 (lớp mạng)."},{"key":"D","text":"Lớp 4 (lớp vận chuyển)."}]'::jsonb),
  ('46182168-a4bb-440f-adfc-8b5a405c4206'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** LAO CAI

Em hãy cho biết thẻ nào trong HTML có thể tạo ra các mục mà người dùng có thể chọn một hoặc nhiều tùy chọn?', '[{"key":"A","text":"text."},{"key":"B","text":"radio"},{"key":"C","text":"checkbox;"},{"key":"D","text":"option."}]'::jsonb),
  ('252dc91a-a5c6-4b23-ac5b-550889e42d11'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** LAO CAI

Ứng dụng nào sau đây của AI được thể hiện rõ trong lĩnh vực giáo dục ?', '[{"key":"A","text":"Mô phỏng thí nghiệm vật lí trên máy tính."},{"key":"B","text":"Phân tích và định hướng kết quả học tập."},{"key":"C","text":"Tổ chức các kì thi trực tuyến trên internet."},{"key":"D","text":"Xây dựng các bài trình chiếu sinh động."}]'::jsonb),
  ('39ea1bb1-25d6-44b2-a8a9-0a3a1efe5ffd'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** LAO CAI

Khi chia sẻ một thư mục giữa các máy tính trong mạng LAN cho người dùng khác trong cùng mạng, loại quyền nào sau đây không có?', '[{"key":"A","text":"Full control."},{"key":"B","text":"Read."},{"key":"C","text":"Write."},{"key":"D","text":"Exchange."}]'::jsonb),
  ('45720cb3-88a9-4898-a4c2-1df8c8913d15'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** LAO CAI

Chuẩn đầu nối nào được sử dụng trong kết nối có dây giữa máy tính và switch', '[{"key":"A","text":"RJ-45."},{"key":"B","text":"RJ-11."},{"key":"C","text":"RJ-21."},{"key":"D","text":"RJ-50."}]'::jsonb),
  ('84c417ea-191b-4684-a4b2-d3c65522575d'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** LAO CAI

Chọn phương án đúng nhất về phạm vi hoạt động của mô hình mạng LAN?', '[{"key":"A","text":"Một cơ quan."},{"key":"B","text":"Một quốc gia."},{"key":"C","text":"Một tỉnh."},{"key":"D","text":"Phạm vi nhỏ, ví dụ như một toà nhà, một cơ quan nhỏ hay nhà riêng."}]'::jsonb),
  ('5a6f7400-04ed-4188-affb-b7c8a2d53137'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** LAO CAI

Giao thức mạng quy định cách thức truyển Siêu văn bản (Hypertext) có tên viết tắt nào sau đây?', '[{"key":"A","text":"HTTP hoặc HTTPS"},{"key":"B","text":"TCP/IT"},{"key":"C","text":"SMTP"},{"key":"D","text":"HYPERTEXT"}]'::jsonb),
  ('94a54f3d-fb26-4375-a1c4-027dc93ff35c'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** LAO CAI

Cách nào sau đây là ĐÚNG để liên kết tệp CSS bên ngoài với tài liệu HTML?', '[{"key":"A","text":"<link rel=\"stylesheet\" href=\"style.css\">"},{"key":"B","text":"<style src=\"style.css\"></style>"},{"key":"C","text":"<import url=\"style.css\">"},{"key":"D","text":"<css src=\"style.css\"></css>"}]'::jsonb),
  ('c65da3f0-bed4-48cd-af56-d5fd3cffd9f1'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** LAO CAI

Trong ngôn ngữ HTML, thẻ nào được sử dụng để tạo nút nhấn?', '[{"key":"A","text":"<input type=\"file\">"},{"key":"B","text":"<input type=\"button\">"},{"key":"C","text":"<input type=\"hidden\">"},{"key":"D","text":"<input type=\"image\">"}]'::jsonb),
  ('ec60aa1e-7675-437a-acc4-74ec137da6b8'::uuid, '12-B', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** LAO CAI

Đặc điểm nào sau đây KHÔNG PHẢI là đặc điểm phổ biến của bộ định tuyến?', '[{"key":"A","text":"Tường lửa bảo vệ khỏi các mối đe dọa bảo mật"},{"key":"B","text":"Kiểm soát của phụ huynh để hạn chế truy cập internet"},{"key":"C","text":"Mạng Wi-Fi khách cho khách truy cập"},{"key":"D","text":"Kết nối Bluetooth"}]'::jsonb),
  ('aeb02183-fa09-4cd7-ae9b-5d67d66328ea'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** HẬU GIANG-LAN 1-AZOTA

Giao thức nào sau đây được sử dụng phổ biến trên internet?', '[{"key":"A","text":"Ethernet"},{"key":"B","text":"TCP/IP"},{"key":"C","text":"OSI"},{"key":"D","text":"IEEE"}]'::jsonb),
  ('12975a7d-5f4e-48f5-a1da-900ecfb2b3ae'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** HẬU GIANG-LAN 1-AZOTA

Phần tử nào trong HTML dùng để khai báo việc chèn hình ảnh vào trang web?', '[{"key":"A","text":"<img>"},{"key":"B","text":"<audio>"},{"key":"C","text":"<video>"},{"key":"D","text":"<a>"}]'::jsonb),
  ('70d4a57f-6b6f-41dc-a06c-1a285752f6d9'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** HẬU GIANG-LAN 1-AZOTA

Trong đoạn mã HTML nào sau đây tạo ra một ô nhập liệu với nhiều dòng.', '[{"key":"A","text":"<textarea>"},{"key":"B","text":"<textbox>"},{"key":"C","text":"<input type= “textarea”>"},{"key":"D","text":"<inputtype= “text”>"}]'::jsonb),
  ('cbf7f18c-d4e7-41e8-a25d-d6e55086d575'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** HẬU GIANG-LAN 1-AZOTA

Thuộc tính nào sử dụng một lệnh duy nhất để đặt tất cả các thuộc tính của viền (border)?', '[{"key":"A","text":"border"},{"key":"B","text":"border-all"},{"key":"C","text":"border-style"},{"key":"D","text":"border-color"}]'::jsonb),
  ('3bad7f8c-27f9-4dec-a67b-3af2ce3f6351'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** HẬU GIANG-LAN 1-AZOTA

Phần tử HTML nào dùng để in đậm nội dung văn bản?', '[{"key":"A","text":"<strong> HTML </strong>"},{"key":"B","text":"<em> HTML</em>"},{"key":"C","text":"<mark> HTML </mark>"},{"key":"D","text":"<table> HTMT </table>"}]'::jsonb),
  ('9583da72-fb56-4bbf-a417-704efbb136b1'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** DA NANG-MA DE 1256-AZOTA

Khả năng nào sau đây ít phổ biến trong các hệ thống trí tuệ nhân tạo (AI)?', '[{"key":"A","text":"Tự phục hồi sau khi hỏng."},{"key":"B","text":"Học từ dữ liệu."},{"key":"C","text":"Suy luận dựa trên bối cảnh."},{"key":"D","text":"Cảm nhận và hiểu biết môi trường."}]'::jsonb),
  ('23f1463b-6005-4798-a0a6-386e1da76c2d'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** DA NANG-MA DE 1256-AZOTA

Hệ thống nào dưới đây không sử dụng trí tuệ nhân tạo để hoạt động?', '[{"key":"A","text":"Ứng dụng dịch thuật tự động Google Translate."},{"key":"B","text":"Xe ô tô có tính năng tự động phanh khi phát hiện vật cản."},{"key":"C","text":"Trợ lí ảo trên điện thoại trả lời câu hỏi của người dùng."},{"key":"D","text":"Máy điều hòa nhiệt độ phòng bằng cảm biến nhiệt."}]'::jsonb),
  ('ff473043-6e04-43b8-a4a9-6e0e7872b919'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** DA NANG-MA DE 1256-AZOTA

Điều nào sau đây là một trong những khả năng tác động của AI đến việc làm?', '[{"key":"A","text":"Sẽ thay thế mọi công việc, khiến con người không cần lao động trong tương lai."},{"key":"B","text":"Sẽ được con người kiểm soát hoàn toàn, không thể gây ảnh hưởng đến lao động."},{"key":"C","text":"Có thể gây mất việc làm, đặc biệt là công việc lặp lại hoặc dựa trên dữ liệu."},{"key":"D","text":"Có thể thay thế nhà khoa học, không cần con người phát triển công nghệ."}]'::jsonb),
  ('ba7db55e-86a1-46ac-a9ac-23b4dd3980b5'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** DA NANG-MA DE 1256-AZOTA

Phát biểu nào sau đây nêu đúng về thiết bị mạng Switch?', '[{"key":"A","text":"Có chức năng kết nối mạng LAN với mạng Internet cũng như kết nối các mạng LAN với nhau."},{"key":"B","text":"Đóng vai trò là thiết bị lưu trữ và chia sẻ dịch vụ cho các thiết bị trong một mạng máy tính."},{"key":"C","text":"Hoạt động như một thiết bị trung gian kết nối và quản lí việc truyền dữ liệu giữa các thiết bị trong mạng LAN."},{"key":"D","text":"Là một trong những thiết b ị có thể kết nối với modem thông qua dây cáp để nhận các gói dữ liệu Internet."}]'::jsonb),
  ('af6a8506-e8f2-4184-a660-db8b5426c4e9'::uuid, '12-D', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** DA NANG-MA DE 1256-AZOTA

Phương án nào sau đây nêu ưu điểm của giao tiếp trong không gian mạng?', '[{"key":"A","text":"Tạo cơ hội cho mọi người thể hiện ý kiến mà không lo sợ phán xét."},{"key":"B","text":"Giúp kết nối nhanh chóng không hạn chế khoảng cách địa lí."},{"key":"C","text":"Dễ dàng thể hiện được đầy đủ cảm xúc trong quá trình giao tiếp."},{"key":"D","text":"Tăng khả năng ngôn ngữ và cải thiện kĩ năng viết."}]'::jsonb),
  ('c58630b8-78bb-46c8-a021-801792239a5a'::uuid, '12-D', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** DA NANG-MA DE 1256-AZOTA

Hành động nào sau đây thể hiện việc thực hiện tính nhân văn khi tham gia các hoạt động trực tuyến?', '[{"key":"A","text":"Phản bác một cách xây dựng và tôn trọng quan điểm của người khác, dù không đồng ý."},{"key":"B","text":"Luôn đồng tình với tất cả các ý kiến của mọi người trong lúc thảo luận."},{"key":"C","text":"Sử dụng các biểu tượng cảm xúc để thể hiện cảm xúc cá nhân mà không cần chú ý đến ngữ cảnh."},{"key":"D","text":"Chia sẻ thường xuyên các tin nóng theo số đông để tạo hiệu ứng và thu hút sự chú ý."}]'::jsonb),
  ('8913de64-5a8f-44f4-a684-fe22a22d4801'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** DA NANG-MA DE 1256-AZOTA

Giao thức nào sau đây giúp định tuyến và định danh các gói tin để chuyển tiếp các gói tin giữa các mạng đảm bảo đúng địa chỉ máy nhận?', '[{"key":"A","text":"TCP"},{"key":"B","text":"IP"},{"key":"C","text":"HTTPS"},{"key":"D","text":"SMTP"}]'::jsonb),
  ('b34104b1-d510-49b9-a1d3-12b539a9c397'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** DA NANG-MA DE 1256-AZOTA

Khi cần tạo một bảng với hàng đầu tiên là tiêu đề và tất cả các cột trong hàng này được căn giữa, mã HTML nào sau đây là đúng?', '[{"key":"A","text":"<th style=\"text-align: center;\">Tiêu đề</th>"},{"key":"B","text":"<td style=\"text-align: center;\">Tiêu đề</td>"},{"key":"C","text":"<tr style=\"text-align: center;\">Tiêu đề</tr>"},{"key":"D","text":"<table style=\"text-align: center;\">Tiêu đề</table>"}]'::jsonb),
  ('28eaffa2-628c-41b9-a47c-b33141b23f0c'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** DA NANG-MA DE 1256-AZOTA

Khai báo CSS nào sau đây được sử dụng để đặt viền của phần tử <div> thành đường liền nét màu đen, độ dày 2px?', '[{"key":"A","text":"div {border: 2px dotted black;}"},{"key":"B","text":"div {line: 2px dotted black;}"},{"key":"C","text":"div {outline: 2px solid black;}"},{"key":"D","text":"div {border: 2px solid black;}"}]'::jsonb),
  ('a4582311-64c0-4bac-a546-96c5c4d739a4'::uuid, '12-F', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** DA NANG-MA DE 1256-AZOTA

Khi khai báo tạo trang web, một học sinh viết một khai báo CSS sau:
#main .highlight {background-color: blue; font-family: Arial;}
Quy tắc CSS trên sẽ áp dụng cho phần tử trong trường hợp nào sau đây?', '[{"key":"A","text":"cho tất cả các phần tử lớp highlight."},{"key":"B","text":"cho tất cả các phần tử có ID main."},{"key":"C","text":"cho các phần tử có lớp highlight nằm bên trong phần tử có ID main."},{"key":"D","text":"cho các phần tử có lớp main nằm bên trong phần tử có ID highlight."}]'::jsonb),
  ('b95f970e-f6ae-4803-a3be-ccf255191048'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** DA NANG-MA DE 1256-AZOTA

Minh muốn tạo một biểu mẫu nhập họ tên, trong đó nhãn (label) như “Họ và tên” được hiển thị theo dạng khối. Quy tắc CSS nào dưới đây đúng theo mong muốn của Minh?', '[{"key":"A","text":"<style> label { display: inline; }</style>."},{"key":"B","text":"<style>label { display: block; }</style>."},{"key":"C","text":"<style>label { display: flex; }</style>."},{"key":"D","text":"<style>label { display: inline-block; }</style>."}]'::jsonb),
  ('d3375a7c-195c-4164-a57d-da41aa1232f9'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** DA NANG-MA DE 1256-AZOTA

Cho đoạn mã HTML sau:
<iframe src="page.html" height="300"></iframe>
Đoạn mã trên có tác dụng nào sau đây?', '[{"key":"A","text":"Đặt chiều rộng của khung iframe thành 300px."},{"key":"B","text":"Đặt chiều cao của khung iframe thành 300px."},{"key":"C","text":"Đặt kích thước toàn bộ iframe thành 300px X 300px."},{"key":"D","text":"Đặt khoảng cách giữa các khung iframe thành 300px."}]'::jsonb),
  ('cc557bdb-e3ef-4a8f-a3d3-09ea0027e531'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** DA NANG-MA DE 1256-AZOTA

Hà đang thiết kế một trang web khảo sát về sở thích âm nhạc của học sinh. Bạn ấy cần tạo một biểu mẫu cho phép học sinh chọn nhiều thể loại nhạc mà họ yêu thích. Thuộc tính type nào sau đây của phần tử <input> giúp thực hiện điều đó?', '[{"key":"A","text":"checkbox"},{"key":"B","text":"radio"},{"key":"C","text":"text"},{"key":"D","text":"select"}]'::jsonb),
  ('015d78a9-f386-468e-a668-176c6a628459'::uuid, '12-B', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** DA NANG-MA DE 1256-AZOTA

Một trường học có 3 phòng máy tính cần được kết nối mạng LAN. Trường có các thiết bị mạng gồm Router, Modem và Switch. Tuy nhiên, Modem không tích hợp chức năng của Router và Access Point. Hãy chọn thứ tự kết nối đúng để thiết lập mạng LAN cho từng phòng máy?', '[{"key":"A","text":"Switch → Modem → Router → Các máy tính."},{"key":"B","text":"Modem → Router → Switch → Các máy tính."},{"key":"C","text":"Router → Modem → Switch → Các máy tính."},{"key":"D","text":"Router → Switch → Modem → Các máy tính."}]'::jsonb),
  ('7828d5e0-b8b8-49f7-a7f2-c5e6418de5bc'::uuid, '12-F', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** BẮC NINH LẦN 3-AZOTA

Một học sinh thiết kế trang web cho CLB Tin học của trường. Em muốn các thành viên CLB xuất hiện dưới dạng danh sách ảnh đại diện + tên sắp xếp theo hàng ngang. Yêu cầu:
Mỗi thành viên có ảnh và tên bên dưới,
Các thành viên hiển thị như các “the” (cards),
Phải đảm bảo giao diện linh hoạt khi xem trên điện thoại.
Cách tiếp cận hiệu quả nhất là gì?', '[{"key":"A","text":"Sử dụng bảng (<table>) để trình bày từng dòng thông tin."},{"key":"B","text":"Dùng thẻ <form> và đặt ảnh + tên trong các <input>."},{"key":"C","text":"Dùng thẻ kết hợp display: inline-block và media queries trong CSS."},{"key":"D","text":"Tạo từng mục bằng <ul><li> và căn chỉnh bằng thuộc tính float."}]'::jsonb),
  ('f96bfbb5-2d7c-4b9e-a07c-2c572df62ddd'::uuid, '12-D', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** BẮC NINH LẦN 3-AZOTA

Việc sử dụng ngôn ngữ lịch sự khi giao tiếp trên mạng có ý nghĩa gì?', '[{"key":"A","text":"Góp phần xây dựng môi trường giao tiếp tích cực, giảm mâu thuẫn."},{"key":"B","text":"Để không bị vi phạm quy tắc diễn đàn."},{"key":"C","text":"Vì mọi người đều mong muốn người khác nói chuyện nhẹ nhàng."},{"key":"D","text":"Để thể hiện kỹ năng ngôn ngữ của bản thân."}]'::jsonb),
  ('e126ad88-f02c-4339-ad20-0c53c46fb40e'::uuid, '12-B', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** BẮC NINH LẦN 3-AZOTA

Phát biểu nào sau đây đúng về điểm khác biệt giữa modem và router?', '[{"key":"A","text":"Router và modem là hai tên gọi của cùng một thiết bị."},{"key":"B","text":"Modem có thể chia sẻ kết nối mạng tới nhiều thiết bị, còn router thì không."},{"key":"C","text":"Router dùng để truy cập Internet trực tiếp, còn modem thì không."},{"key":"D","text":"Modem chuyển tín hiệu giữa nhà cung cấp dịch vụ và mạng nội bộ; router chia sẻ kết nối đó tới nhiều thiết bị."}]'::jsonb),
  ('74ac7ad4-7f13-4075-a8b7-3b8e56d2feed'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** BẮC NINH LẦN 3-AZOTA

Trong lĩnh vực xử lý ngôn ngữ tự nhiên (NLP), AI có thể được dùng để?', '[{"key":"A","text":"Điều khiển các thiết bị phần cứng cơ bản."},{"key":"B","text":"Phân tích và hiểu văn bản tiếng nói hay văn bản viết."},{"key":"C","text":"Tính toán tốc độ mạng Internet."},{"key":"D","text":"Gửi email tự động từ thiết bị ngoại vi."}]'::jsonb),
  ('00c05158-d73e-46d2-ac1d-3e56dd3d9f9b'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** BẮC NINH LẦN 3-AZOTA

Trong các nhận định dưới đây, nhận định nào đúng về kết quả khi hiển thị đoạn mã HTML sau đây?
<p><b>Chào mừng</b> đến với trang web!</p>', '[{"key":"A","text":"Toàn bộ dòng được in đậm."},{"key":"B","text":"Toàn bộ dòng có chữ in nghiêng."},{"key":"C","text":"“Chào mừng” được gạch chân."},{"key":"D","text":"“Chào mừng” được in đậm."}]'::jsonb),
  ('aedc17c6-e19e-4648-a976-3d5bfe329dfd'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Made 0801-AZOTA

Với các thiết bị dưới đây thiết bị nào cho phép máy tính kết nối Internet trong mạng không dây?', '[{"key":"A","text":"Router"},{"key":"B","text":"Máy chiếu"},{"key":"C","text":"USB"},{"key":"D","text":"Webcam"}]'::jsonb),
  ('dca17be8-8828-43af-a1fb-4df35ea86738'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Made 0801-AZOTA

Thuộc tính nào của thẻ <img> dùng để chỉ đường dẫn tệp hình ảnh trong các phương án sau đây?', '[{"key":"A","text":"href"},{"key":"B","text":"src"},{"key":"C","text":"link"},{"key":"D","text":"imgsrc"}]'::jsonb),
  ('bc8fd35f-84f9-44e4-a615-ee3f105aa9f4'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Made 0801-AZOTA

Bạn muốn khi người dùng nhấn nút "Gửi", dữ liệu được gửi đến file save.php và không hiển thị trên URL. Cấu trúc form nào đúng?', '[{"key":"A","text":"<form action=\"save.php\" method=\"get\">"},{"key":"B","text":"<form action=\"save.php\" method=\"post\">"},{"key":"C","text":"<form href=\"save.php\" method=\"post\">"},{"key":"D","text":"<form action=\"save.php\" method=\"send\">"}]'::jsonb),
  ('09f2a8e5-958a-4353-a641-6b867ae64042'::uuid, '12-G', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Made 0801-AZOTA

Phương án nào dưới đây lý giải tại sao nghề quản trị hệ thống lại đóng vai trò quan trọng trong các tổ chức hiện đại?', '[{"key":"A","text":"Vì đảm bảo hệ thống máy tính hoạt động ổn định và hiệu quả."},{"key":"B","text":"Vì chuyên thiết kế các giao diện người dùng cho phần mềm."},{"key":"C","text":"Vì thực hiện công việc thu thập và phân tích dữ liệu thị trường."},{"key":"D","text":"Vì tạo ra nội dung quảng cáo và chăm sóc khách hàng."}]'::jsonb),
  ('ab6b4e4c-0529-41b0-a261-a060e64017f8'::uuid, '12-D', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Made 0801-AZOTA

Chọn phương án phù hợp nhất thể hiện việc giữ thái độ ôn hòa khi tranh luận trong giao tiếp trên không gian mạng?', '[{"key":"A","text":"Tránh gây nhàm chán cho cuộc trò chuyện."},{"key":"B","text":"Giúp tranh luận trở nên vui vẻ hơn."},{"key":"C","text":"Thể hiện sự tôn trọng và tinh thần cầu thị khi trao đổi ý kiến."},{"key":"D","text":"Giúp người khác không bắt lỗi mình."}]'::jsonb),
  ('f54185d7-8efd-4b9a-ae4b-9ebe55b026eb'::uuid, '12-F', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Made 0801-AZOTA

Phương án nào sau đây thể hiện mục đích của thuộc tính name trong các phần tử biểu?', '[{"key":"A","text":"Dùng để hiển thị nhãn của trường nhập liệu trên trình duyệt."},{"key":"B","text":"Giúp xác định tên của biểu mẫu trong mã CSS."},{"key":"C","text":"Cho phép máy chủ nhận biết và xử lý giá trị của trường khi biểu mẫu được gửi."},{"key":"D","text":"Là cách để đánh số thứ tự các phần tử trong biểu mẫu."}]'::jsonb),
  ('19c85ba8-b9d7-44b5-a2bb-1fcd2f442b12'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Made 0801-AZOTA

Nếu một thuộc tính CSS được khai báo ở nhiều nơi khác nhau, khẳng định nào trong các phương án dưới đây là đúng để thể hiện thứ tự ưu tiên khi áp dụng thuộc tính CSS?', '[{"key":"A","text":"Thuộc tính được khai báo trong tệp CSS bên ngoài sẽ có ưu tiên cao nhất."},{"key":"B","text":"Thuộc tính được khai báo trong thẻ <style> trong trang HTML sẽ có ưu tiên cao nhất."},{"key":"C","text":"Thuộc tính được khai báo trực tiếp trong thẻ HTML (inline CSS) sẽ có ưu tiên cao nhất."},{"key":"D","text":"Tất cả các nơi khai báo đều có ưu tiên như nhau."}]'::jsonb),
  ('1a04e0ef-8c28-45cd-a70b-c55c5022fe99'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Made 0801-AZOTA

Trí tuệ nhân tạo hỗ trợ chẩn đoán bệnh bằng cách nào sau đây?', '[{"key":"A","text":"Nhận diện giọng nói của bác sĩ trưởng khoa."},{"key":"B","text":"Nhận diện các bệnh lý qua hình ảnh y khoa."},{"key":"C","text":"Phân tích giọng nói của bệnh nhân."},{"key":"D","text":"Quản lý hoạt động thể dục của bệnh nhân."}]'::jsonb),
  ('f07e25f3-ed06-48a6-af6e-2025a29e9964'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Made 0801-AZOTA

Trí tuệ nhân tạo hỗ trợ trong giao thông thông minh bằng cách nào?', '[{"key":"A","text":"Tạo ra bản đồ đường phố."},{"key":"B","text":"Giám sát hoạt động của các phương tiện cá nhân."},{"key":"C","text":"Phân tích dữ liệu giao thông để điều phối đèn tín hiệu tự động."},{"key":"D","text":"Hỗ trợ tài xế giao tiếp với hành khách."}]'::jsonb),
  ('daa337c8-b562-41e1-a618-cdf49cd40652'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Made 0801-AZOTA

Thuộc tính nào trong CSS dùng để căn giữa văn bản trong một phần tử?', '[{"key":"A","text":"align-text: center;"},{"key":"B","text":"text-align: center;"},{"key":"C","text":"vertical-align: center;"},{"key":"D","text":"font-align: center;"}]'::jsonb)
) AS v(id, topic_code, question_type, cognitive_level, track, content_md, options)
JOIN public.topics t ON t.code = v.topic_code
ON CONFLICT (id) DO NOTHING;

INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
SELECT v.question_id, v.correct_answer, v.explanation_md
FROM (VALUES
  ('d3cd5f74-cce2-4ca3-ac25-b803fb57229a'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: <video src="meyeucon.mp4" controls> </video>'),
  ('44045a89-5963-4379-a583-5ef0c7d21f46'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: <p>.'),
  ('d61615e3-e83a-4a30-a97c-8564a19c9f8e'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: <img src="images/photo.jpg" width="300" height="200">.'),
  ('1787f620-ce93-49b5-a658-4629eb0946af'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: <table style="border:2px solid black;">.'),
  ('4a060e37-6ef1-461b-a028-bdfe74a79b5d'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: list-style-type.'),
  ('a48edd35-c3a9-4555-a326-1f2b7d7d8837'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Tự học và thích nghi từ kinh nghiệm.'),
  ('52cad28b-ed2f-4c81-a137-403f03d666be'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Phân phát tự động địa chỉ IP cho các thiết bị kết nối vào mạng.'),
  ('2abd4787-c7e6-4430-adba-416ecf212bea'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: AI có thể thực hiện các tác vụ mà không cần sự can thiệp của con người.'),
  ('d8c8cf61-170e-4e27-a067-db1995e20c81'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Cung cấp kết nối mạng không dây cho các thiết bị di động.'),
  ('329a8795-2394-4380-a731-5ec5351e6322'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Phân tích và chẩn đoán hình ảnh y học như X-quang, CT-scan.'),
  ('0e02eac1-259d-457a-a3e4-a48bc49d4ba2'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Chuyển tiếp dữ liệu đến thiết bị đích dựa trên địa chỉ MAC.'),
  ('f76f6513-0c56-4a50-a925-e0af1c50e53e'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Phân tích kết quả học tập và đề xuất nội dung phù hợp.'),
  ('47c25ba1-6a95-40e6-a465-69f77b0046a7'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: margin.'),
  ('3a4a7026-38de-4fd7-aead-eb1b996baea4'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: p {color: white;background-color: pink;text-align: center;}'),
  ('51de8321-e87a-4772-a679-7e3da2feb965'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Nhắn tin riêng cho Hoa và yêu cầu cô ấy gỡ bức ảnh đã đăng.'),
  ('67a7a693-fca0-49e4-ae3c-2534e9d3e515'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Định danh và định tuyến các gói dữ liệu trong mạng.'),
  ('744c6ef0-9274-4c1c-a46e-3e940c81763b'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Không bị giới hạn về thời gian và địa điểm.'),
  ('f866220e-a75a-4115-ab7d-3f05b25c2870'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Nhận dạng và đọc văn bản, tự động phát hiện ra ngôn ngữ và phiên dịch tức thời.'),
  ('4da6c3c6-790e-4249-a6d3-22d0dc07d162'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Quản trị mạng.'),
  ('255a3ca8-0b25-4cc4-a1c2-0df815d50101'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Lịch sự, tôn trọng người khác và tuân thủ pháp luật.'),
  ('391be22f-01b4-4ea4-a7e2-f3710f4d1624'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: 192.168.1.10'),
  ('d1cd9b98-53b1-4018-ade1-b70bb00a8f6e'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Khả năng học tập trung vào tích lũy tri thức từ dữ liệu, trong khi khả năng suy luận áp dụng tri thức để đưa ra kết luận.'),
  ('8b02faee-ba6b-48b5-acd4-9dbf04a48bd2'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: 2 → 1 → 4 → 3.'),
  ('7a1cd551-fce0-4029-a386-b627a1ad304b'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Thiết kế mạch điện.'),
  ('c6a7b4c8-af1c-464f-aeeb-6e5a72c64a99'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Mở liên kết trong cửa sổ mới.'),
  ('15eedad8-6136-4fa1-ab32-5c2544a26a53'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Để định danh các thiết bị và đảm bảo liên lạc đúng đích.'),
  ('0fcd2c39-a59f-4021-a156-9dad2e3752e8'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Máy đó chưa được cấp hoặc cấp địa chỉ IP chưa đúng.'),
  ('0dce915c-0512-4a37-a07a-178583d8cff0'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Xử lý ảnh.'),
  ('0d2757e3-4896-49ff-af60-2b1372c4a6ba'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: <u>'),
  ('1e6bb686-8288-457e-a7bb-002ce324d83b'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Dịch vụ “bác sĩ gia đình” chăm sóc sức khỏe tại nhà.'),
  ('e40340be-b543-477d-a3b7-70ea3a3f8229'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: <th> </th>'),
  ('c10e5f68-a346-4b48-aaac-d009c160bfb1'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Nằm trong thẻ <body> </body>'),
  ('e028cdfc-d87b-498b-abbd-f5fda83fda96'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Quản lý dự án CNTT.'),
  ('f88da980-6eb3-45b2-a6ce-12ae452b40e2'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Hạn chế quyền riêng tư cá nhân.'),
  ('36e03d12-6206-4ad1-a268-f91c61073fbc'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Phân tích dữ liệu.'),
  ('7b50f2ee-63c4-438b-a322-4b4099d0cb83'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: AI học từ dữ liệu để cải thiện hiệu suất.'),
  ('60852271-5377-46ac-aef0-42fc9872f4cc'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Lớp 2 (lớp dữ liệu).'),
  ('46182168-a4bb-440f-adfc-8b5a405c4206'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: option.'),
  ('252dc91a-a5c6-4b23-ac5b-550889e42d11'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Phân tích và định hướng kết quả học tập.'),
  ('39ea1bb1-25d6-44b2-a8a9-0a3a1efe5ffd'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Exchange.'),
  ('45720cb3-88a9-4898-a4c2-1df8c8913d15'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: RJ-45.'),
  ('84c417ea-191b-4684-a4b2-d3c65522575d'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Phạm vi nhỏ, ví dụ như một toà nhà, một cơ quan nhỏ hay nhà riêng.'),
  ('5a6f7400-04ed-4188-affb-b7c8a2d53137'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: HTTP hoặc HTTPS'),
  ('94a54f3d-fb26-4375-a1c4-027dc93ff35c'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: <link rel="stylesheet" href="style.css">'),
  ('c65da3f0-bed4-48cd-af56-d5fd3cffd9f1'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: <input type="button">'),
  ('ec60aa1e-7675-437a-acc4-74ec137da6b8'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Kết nối Bluetooth'),
  ('aeb02183-fa09-4cd7-ae9b-5d67d66328ea'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: TCP/IP'),
  ('12975a7d-5f4e-48f5-a1da-900ecfb2b3ae'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: <img>'),
  ('70d4a57f-6b6f-41dc-a06c-1a285752f6d9'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: <input type= “textarea”>'),
  ('cbf7f18c-d4e7-41e8-a25d-d6e55086d575'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: border'),
  ('3bad7f8c-27f9-4dec-a67b-3af2ce3f6351'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: <strong> HTML </strong>'),
  ('9583da72-fb56-4bbf-a417-704efbb136b1'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Tự phục hồi sau khi hỏng.'),
  ('23f1463b-6005-4798-a0a6-386e1da76c2d'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Máy điều hòa nhiệt độ phòng bằng cảm biến nhiệt.'),
  ('ff473043-6e04-43b8-a4a9-6e0e7872b919'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Có thể gây mất việc làm, đặc biệt là công việc lặp lại hoặc dựa trên dữ liệu.'),
  ('ba7db55e-86a1-46ac-a9ac-23b4dd3980b5'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Hoạt động như một thiết bị trung gian kết nối và quản lí việc truyền dữ liệu giữa các thiết bị trong mạng LAN.'),
  ('af6a8506-e8f2-4184-a660-db8b5426c4e9'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Giúp kết nối nhanh chóng không hạn chế khoảng cách địa lí.'),
  ('c58630b8-78bb-46c8-a021-801792239a5a'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Phản bác một cách xây dựng và tôn trọng quan điểm của người khác, dù không đồng ý.'),
  ('8913de64-5a8f-44f4-a684-fe22a22d4801'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: IP'),
  ('b34104b1-d510-49b9-a1d3-12b539a9c397'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: <th style="text-align: center;">Tiêu đề</th>'),
  ('28eaffa2-628c-41b9-a47c-b33141b23f0c'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: div {border: 2px solid black;}'),
  ('a4582311-64c0-4bac-a546-96c5c4d739a4'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: cho các phần tử có lớp highlight nằm bên trong phần tử có ID main.'),
  ('b95f970e-f6ae-4803-a3be-ccf255191048'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: <style>label { display: block; }</style>.'),
  ('d3375a7c-195c-4164-a57d-da41aa1232f9'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Đặt chiều cao của khung iframe thành 300px.'),
  ('cc557bdb-e3ef-4a8f-a3d3-09ea0027e531'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: checkbox'),
  ('015d78a9-f386-468e-a668-176c6a628459'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Modem → Router → Switch → Các máy tính.'),
  ('7828d5e0-b8b8-49f7-a7f2-c5e6418de5bc'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Dùng thẻ kết hợp display: inline-block và media queries trong CSS.'),
  ('f96bfbb5-2d7c-4b9e-a07c-2c572df62ddd'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Góp phần xây dựng môi trường giao tiếp tích cực, giảm mâu thuẫn.'),
  ('e126ad88-f02c-4339-ad20-0c53c46fb40e'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Modem chuyển tín hiệu giữa nhà cung cấp dịch vụ và mạng nội bộ; router chia sẻ kết nối đó tới nhiều thiết bị.'),
  ('74ac7ad4-7f13-4075-a8b7-3b8e56d2feed'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Phân tích và hiểu văn bản tiếng nói hay văn bản viết.'),
  ('00c05158-d73e-46d2-ac1d-3e56dd3d9f9b'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: “Chào mừng” được in đậm.'),
  ('aedc17c6-e19e-4648-a976-3d5bfe329dfd'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Router'),
  ('dca17be8-8828-43af-a1fb-4df35ea86738'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: src'),
  ('bc8fd35f-84f9-44e4-a615-ee3f105aa9f4'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: <form action="save.php" method="post">'),
  ('09f2a8e5-958a-4353-a641-6b867ae64042'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Vì đảm bảo hệ thống máy tính hoạt động ổn định và hiệu quả.'),
  ('ab6b4e4c-0529-41b0-a261-a060e64017f8'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Thể hiện sự tôn trọng và tinh thần cầu thị khi trao đổi ý kiến.'),
  ('f54185d7-8efd-4b9a-ae4b-9ebe55b026eb'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Cho phép máy chủ nhận biết và xử lý giá trị của trường khi biểu mẫu được gửi.'),
  ('19c85ba8-b9d7-44b5-a2bb-1fcd2f442b12'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Thuộc tính được khai báo trực tiếp trong thẻ HTML (inline CSS) sẽ có ưu tiên cao nhất.'),
  ('1a04e0ef-8c28-45cd-a70b-c55c5022fe99'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Nhận diện các bệnh lý qua hình ảnh y khoa.'),
  ('f07e25f3-ed06-48a6-af6e-2025a29e9964'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Phân tích dữ liệu giao thông để điều phối đèn tín hiệu tự động.'),
  ('daa337c8-b562-41e1-a618-cdf49cd40652'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: text-align: center;')
) AS v(question_id, correct_answer, explanation_md)
JOIN public.questions q ON q.id = v.question_id
ON CONFLICT (question_id) DO NOTHING;

-- Batch 6 (80 câu)
INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
SELECT v.id, t.id, NULL, v.question_type, v.cognitive_level, v.track, v.content_md, v.options, false, true, false
FROM (VALUES
  ('958e3bca-f5c7-4081-a231-062c75c9d253'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Made 0801-AZOTA

Cần dùng giá trị nào trong các phương án sau cho thuộc tính type trong thẻ <input> để nút có chức năng gửi trong biểu mẫu?', '[{"key":"A","text":"text"},{"key":"B","text":"submit"},{"key":"C","text":"button"},{"key":"D","text":"send"}]'::jsonb),
  ('b71816ab-a0ec-42b3-a4fd-f301defa8b37'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Made 0801-AZOTA

Bạn muốn tạo một đoạn văn bản có màu nền xanh và chữ màu trắng, mã CSS nào trong các phương án dưới đây sẽ thực hiện điều này?', '[{"key":"A","text":"p { background-color: white; color: blue; }"},{"key":"B","text":"p { color: green; background-color: yellow; }"},{"key":"C","text":"p { background-color: blue; color: white; }"},{"key":"D","text":"p { font-color: white; background: green; }"}]'::jsonb),
  ('7aa629b6-6668-4cbc-aeed-b04ea66edcdc'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Made 0801-AZOTA

Trong các phương án sau đâu là cách để DNS giúp người dùng truy cập website?', '[{"key":"A","text":"Dịch địa chỉ IP thành tên miền."},{"key":"B","text":"Dịch tên miền thành địa chỉ IP giúp truy cập dễ dàng."},{"key":"C","text":"Ghi lại lịch sử truy cập."},{"key":"D","text":"Chặn truy cập các website độc hại."}]'::jsonb),
  ('922a96ec-5318-43e6-a03c-7f212f3f0b95'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** HA TINH-Ma de 0901

Biện pháp nào sau đây là quan trọng nhất để giảm thiểu nguy cơ tiềm ẩn từ việc ứng dụng AI?', '[{"key":"A","text":"Đưa ra các quy định và luật để quản lý việc phát triển và sử dụng AI."},{"key":"B","text":"Giới hạn độ tuổi sử dụng các ứng dụng AI."},{"key":"C","text":"Chỉ phát triển ứng dụng AI đảm bảo an toàn, minh bạch và chính xác."},{"key":"D","text":"Cấm sử dụng AI trong một số lĩnh vực có nguy cơ ảnh hưởng lớn."}]'::jsonb),
  ('cad3715f-b8c3-4542-a6f6-9518cca98924'::uuid, '12-D', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** HA TINH-Ma de 0901

Sau giờ kiểm tra 1 tiết môn Toán, bạn Hải gửi lời giải bài toán của mình lên nhóm Zalo của lớp để chia sẻ và trao đổi với các bạn. Ứng xử nào sau đây của các bạn học sinh đã thể hiện tính nhân văn trên môi trường số?', '[{"key":"A","text":"Bạn Hà nhắn lên nhóm “Cảm ơn bạn Hải và nhờ bạn Hải giảng giải lại cho mình hiểu”."},{"key":"B","text":"Bạn Hoàng thì nhắn lên nhóm rằng “Bài này dễ có gì mà khoe khoang, sĩ diện”."},{"key":"C","text":"Bạn Thành không nhắn gì, chỉ bày tỏ cảm xúc bằng biểu tượng mặt buồn."},{"key":"D","text":"Bạn An nhắn lên nhóm có ý phê phán “Cách giải chưa hay, không đáng để trao đổi, chia sẻ”."}]'::jsonb),
  ('134d194a-8c58-4051-a46c-86203bf6e773'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** HA TINH-Ma de 0901

Khi xây dựng một trang Web đơn giản, đoạn mã nào dưới đây được sử dụng nếu bạn muốn tạo một nút bấm để người dùng có thể nhấn vào và thực hiện một hành động như hiển thị thông báo?', '[{"key":"A","text":"<div>Nhấn vào đây</div>"},{"key":"B","text":"<button onclick=\"alert (''Xin chào!'')\">Nhấn vào đây</button>"},{"key":"C","text":"<input type=\"text\" value=\"Nhấn vào đây\">"},{"key":"D","text":"<a href=\"#\">Nhấn vào đây</a>"}]'::jsonb),
  ('7c6a3644-d462-42c2-adb9-508b6faca23e'::uuid, '10-F', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** HA TINH-Ma de 0901

Chọn một trong hai ngôn ngữ Python hoặc C++ để xem xét đoạn chương trình sau:
Đoạn chương trình viết bằng ngôn ngữ Python
Đoạn chương trình viết bằng ngôn ngữ C++
num_i = 10
total = 0
for i in range(1, num_i + 1):
if i % 2 != 0:
total += i
print(total)
int num_i = 10; int total = 0;
for (int i = 1; i <= num_i; i++)
{
if (i% 2!= 0) {total += i; }
}
cout << total;
Giá trị nào dưới đây là kết quả giá trị total sau khi thực hiện đoạn chương trình trên?', '[{"key":"A","text":"55"},{"key":"B","text":"45"},{"key":"C","text":"24"},{"key":"D","text":"25"}]'::jsonb),
  ('f9f2f239-45be-4972-a0b4-749cb12a86d2'::uuid, '12-A', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** HA TINH-Ma de 0901

Phát biểu nào sau đây không đúng về những lợi ích mà công nghệ AI có thể mang lại cho các doanh nghiệp?', '[{"key":"A","text":"Giúp các doanh nghiệp có thể định hướng mục tiêu phát triển."},{"key":"B","text":"Giúp các doanh nghiệp cắt giảm chi phí đầu tư ban đầu khi áp dụng công nghệ AI."},{"key":"C","text":"Hỗ trợ hệ thống nhận diện khuôn mặt trong chấm công tự động."},{"key":"D","text":"Hỗ trợ xử lý khối lượng lớn công việc trong nhiều lĩnh vực khác nhau."}]'::jsonb),
  ('1d9559aa-2f2d-465f-a26d-35a363c87455'::uuid, '12-A', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** HA TINH-Ma de 0901

Phương án nào sau đây không phải là đặc trưng cơ bản của AI?', '[{"key":"A","text":"Khả năng điều chỉnh cảm xúc."},{"key":"B","text":"Khả năng nhận thức."},{"key":"C","text":"Khả năng giải quyết vấn đề."},{"key":"D","text":"Khả năng hiểu ngôn ngữ."}]'::jsonb),
  ('69e2d038-8b53-4b7c-ac2a-1bfc44a0af00'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** HA TINH-Ma de 0901

Phương án nào sau đây là tên của một trong những thiết bị mạng?', '[{"key":"A","text":"Monitor."},{"key":"B","text":"Router."},{"key":"C","text":"Printer."},{"key":"D","text":"Scanner."}]'::jsonb),
  ('5593235f-7d5a-4e53-ae97-d9d4bcdecd8d'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** HA TINH-Ma de 0901

Thẻ HTML nào sau đây được sử dụng để tạo một biểu mẫu?', '[{"key":"A","text":"<textarea>"},{"key":"B","text":"<input>"},{"key":"C","text":"<form>"},{"key":"D","text":"<button>"}]'::jsonb),
  ('32d574c7-5da5-4c5c-a553-6a92d7c3ac11'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** HA TINH-Ma de 0901

Phương án nào dưới đây cho phép chúng ta tạo ra một bảng có hai hàng một cột trong ngôn ngữ HTML?', '[{"key":"A","text":"<table><td>Hàng 1</td><td>Hàng 2</td></table>"},{"key":"B","text":"<table><td><tr>Hàng 1</tr><tr> Hàng 2</tr></td></table>"},{"key":"C","text":"<table><tr> Hàng 1 </tr><tr>Hàng 2</tr></table>"},{"key":"D","text":"<table><tr><td> Hàng 1</td></tr><tr><td>Hàng 2</td></tr></table>"}]'::jsonb),
  ('c7ca37eb-36fd-4d71-abd0-49e67afee4f5'::uuid, '12-G', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** HA TINH-Ma de 0901

Lĩnh vực nào sau đây khi nói đến hành động ngăn cản, phòng ngừa sử dụng, truy cập, tiết lộ, chia sẻ, phát tán, ghi lại hoặc phá hủy thông tin khi chưa có sự cho phép?', '[{"key":"A","text":"An toàn thông tin."},{"key":"B","text":"Quản trị mạng."},{"key":"C","text":"Quản trị và bảo trì hệ thống."},{"key":"D","text":"Kĩ thuật an toàn thông tin."}]'::jsonb),
  ('ff2787b6-6d83-47ba-aa98-bac39eb5f8a1'::uuid, '12-G', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** HA TINH-Ma de 0901

Phương án nào dưới đây chỉ vai trò của một chuyên gia an ninh mạng?', '[{"key":"A","text":"Phát triển ứng dụng di động."},{"key":"B","text":"Thiết kế giao diện người dùng cho website."},{"key":"C","text":"Quản lý dự án phần mềm."},{"key":"D","text":"Bảo vệ hệ thống và dữ liệu khỏi các cuộc tấn công mạng."}]'::jsonb),
  ('a90947d0-402d-451e-aca9-51a086a2df54'::uuid, '12-D', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** HA TINH-Ma de 0901

Phương án nào sau đây nói lên mục đích của các quy định pháp luật về bảo vệ thông tin cá nhân trong môi trường số?', '[{"key":"A","text":"Thúc đẩy phát triển kinh tế."},{"key":"B","text":"Kiểm soát hoạt động mua sắm trực tuyến."},{"key":"C","text":"Đảm bảo quyền riêng tư của cá nhân."},{"key":"D","text":"Tăng cường sự minh bạch."}]'::jsonb),
  ('1467cba4-c93e-496c-aa19-b6491667ef6c'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** HA TINH-Ma de 0901

Phát biểu nào dưới đây là đúng nhất khi nói về chức năng của thiết bị mạng Access Point?', '[{"key":"A","text":"Chỉ có khả năng truyền dữ liệu."},{"key":"B","text":"Chỉ dùng kết nối mạng không dây."},{"key":"C","text":"Truyền và nhận dữ liệu."},{"key":"D","text":"Sử dụng để truy cập Internet thông qua nhà cung cấp ISP."}]'::jsonb),
  ('5823d926-8a0a-4477-a5d8-70a92a3ac033'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** HA TINH-Ma de 0901

Thiết bị nào sau đây phù hợp nhất dùng để kết nối nhiều máy tính trong cùng mạng LAN trực tiếp qua cáp mạng?', '[{"key":"A","text":"Modem."},{"key":"B","text":"Router."},{"key":"C","text":"Hub."},{"key":"D","text":"Access point."}]'::jsonb),
  ('ac32cf2e-ec54-44cc-a085-a00a98aceb4d'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** HA TINH-Ma de 0901

Trong mạng nội bộ (LAN), phương pháp nào sau đây thường được sử dụng để chia sẻ tài nguyên giữa các máy tính trong mạng?', '[{"key":"A","text":"Sử dụng phần mềm chia sẻ tệp tin qua email."},{"key":"B","text":"Chia sẻ tài nguyên qua một thư mục mạng được chia sẻ."},{"key":"C","text":"Sử dụng dịch vụ đám mây như Google Drive."},{"key":"D","text":"Cài đặt máy chủ FTP để chia sẻ tài nguyên."}]'::jsonb),
  ('2205b651-ef73-476a-a909-1d4b913083d4'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** HA TINH-Ma de 0901

Sử dụng đoạn mã HTML nào sau đây để tạo một dòng văn bản "Tên trường: THPT X" trên trang web mà khi nhấp chuột vào cụm từ "THPT X" sẽ chuyển đến trang chủ của website http://TruongTHPTX.edu.vn?', '[{"key":"A","text":"<p><a href= \"http://TruongTHPTX.edu.vn\"> Tên trường: THPT X </a> </p>"},{"key":"B","text":"<p><a Tên trường:THPT X href=\"http://TruongTHPTX.edu.vn\"> </a> </p>"},{"key":"C","text":"<p>Tên trường: <a href=\"http://TruongTHPTX.edu.vn\"> THPT X </a> </p>"},{"key":"D","text":"<p>Tên trường: <a href =\"http://TruongTHPTX.edu.vn\"> </a> THPT X </p>"}]'::jsonb),
  ('d72081ed-3660-43d4-a51b-77cd9a0343cc'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** HA TINH-Ma de 0901

Phương án nào sau đây đúng khi muốn thêm một tệp CSS vào HTML?', '[{"key":"A","text":"<stylesheet href=\"styles.css\"></stylesheet>"},{"key":"B","text":"<style src=\"styles.css\"></style>"},{"key":"C","text":"<css src=\"styles.css\"></css>"},{"key":"D","text":"<link href=\"styles.css\" rel=\"stylesheet\">"}]'::jsonb),
  ('78fb5b5f-198c-4f6e-aafc-f09b4c616d0e'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** HA TINH-Ma de 0901

Phương án nào sau đây được xem là ứng dụng phổ biến nhất của trí tuệ nhân tạo (AI) trong lĩnh vực giáo dục?', '[{"key":"A","text":"Tổ chức các lớp học trực tuyến qua video."},{"key":"B","text":"Tạo ra công cụ học tập cá nhân hóa cho học sinh"},{"key":"C","text":"Phát triển phần mềm xử lý hình ảnh cho sinh viên."},{"key":"D","text":"Số hóa tài liệu học tập truyền thống."}]'::jsonb),
  ('261c85e2-60ff-4008-a5ad-b8e3dd8ec99a'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** DE 0501-BEN TRE

Để thiết lập tiêu đề hiển thị trên thanh tiêu đề của trình duyệt khi thiết kế một trang web, cần sử dụng thẻ HTML nào và đặt nó trong thẻ <head>?', '[{"key":"A","text":"<title> Tiêu đề trang web </title> đặt trong thẻ <head>"},{"key":"B","text":"<h1> Tiêu đề trang web </h1> đặt trong thẻ <body>"},{"key":"C","text":"<header> Tiêu đề trang web </header> đặt trong thẻ <head>"},{"key":"D","text":"<meta title=\"Tiêu đề trang web\"> đặt trong thẻ <head>"}]'::jsonb),
  ('619faf1c-df3d-4e84-aa11-5337405f0fd9'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** DE 0501-BEN TRE

Yếu tố nào sau đây là cần thiết để đảm bảo việc giao tiếp hiệu quả và chính xác giữa các máy tính và thiết bị trong một mạng?', '[{"key":"A","text":"Giao dịch mạng (Network transactions)."},{"key":"B","text":"Giao thức mạng (Network protocol)."},{"key":"C","text":"Giao thông mạng (Network traffic)."},{"key":"D","text":"Giao tiếp mạng (Network communication)."}]'::jsonb),
  ('6546676a-863d-4b6b-a799-88160aeceb00'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** DE 0501-BEN TRE

Trí tuệ nhân tạo (AI) khi thu thập và xử lý thông tin cá nhân có thể gây ảnh hưởng đến quyền riêng tư của người dùng theo cách nào dưới đây?', '[{"key":"A","text":"Gây ra tình trạng thu thập và lạm dụng dữ liệu cá nhân."},{"key":"B","text":"Tối ưu hóa quy trình sản xuất."},{"key":"C","text":"Tăng cường bảo mật dữ liệu."},{"key":"D","text":"Cải thiện giao tiếp giữa các thiết bị."}]'::jsonb),
  ('93753131-e0ae-4938-a87c-a4bf0eb35a8a'::uuid, '12-D', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** DE 0501-BEN TRE

Để bảo vệ và gìn giữ tính nhân văn trong không gian mạng, hành động nào sau đây là cần thiết nhất đối với người dùng?', '[{"key":"A","text":"Nhận thức và tôn trọng sự đa dạng trong quan điểm của người khác."},{"key":"B","text":"Tham gia vào các cuộc tranh luận mà không cân nhắc đến ý kiến của đối phương."},{"key":"C","text":"Chỉ chia sẻ những thông tin mà bản thân cho là đúng mà không kiểm tra tính xác thực."},{"key":"D","text":"Tránh giao tiếp với những người có quan điểm trái ngược."}]'::jsonb),
  ('afc8b851-6cf7-4621-aff3-31002bfaecf3'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** DE 0501-BEN TRE

Thẻ <head> trong cấu trúc trang HTML có vai trò quan trọng nào sau đây trong việc tổ chức thông tin trang web?', '[{"key":"A","text":"Chứa nội dung chính mà người dùng thấy trên trang."},{"key":"B","text":"Cung cấp thông tin meta, tiêu đề và liên kết đến các tài nguyên bên ngoài."},{"key":"C","text":"Quản lý định dạng của văn bản và hình ảnh trong trang."},{"key":"D","text":"Tạo ra các phần tử tương tác như biểu mẫu và nút bấm."}]'::jsonb),
  ('a55cd68e-72ff-4685-a095-80aee9e0bb08'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** DE 0501-BEN TRE

Trong các chức năng sau đây, đâu là mô tả chính xác về vai trò của một Access Point trong mạng?', '[{"key":"A","text":"Kết nối thiết bị không dây vào mạng có dây qua Wi-Fi."},{"key":"B","text":"Phân phối địa chỉ IP cho các thiết bị kết nối trong mạng."},{"key":"C","text":"Định tuyến dữ liệu giữa các mạng khác nhau."},{"key":"D","text":"Bảo mật dữ liệu khi truyền qua mạng Internet."}]'::jsonb),
  ('71ff2559-f6d2-4bed-a0c4-659578377007'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** DE 0501-BEN TRE

Trong thiết kế trang web, CSS đóng vai trò quan trọng trong việc nào sau đây?', '[{"key":"A","text":"Tinh chỉnh giao diện và kiểu dáng cho trang web."},{"key":"B","text":"Định nghĩa cấu trúc HTML cho trang web."},{"key":"C","text":"Cải thiện hiệu suất tải trang web."},{"key":"D","text":"Lưu trữ và quản lý dữ liệu người dùng."}]'::jsonb),
  ('cd574832-a53a-4c41-a78c-033135800a4b'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** DE 0501-BEN TRE

Trong mạng máy tính, giao thức IP thực hiện chức năng quan trọng nào dưới đây?', '[{"key":"A","text":"Kiểm soát tốc độ truyền dữ liệu trong mạng nội bộ."},{"key":"B","text":"Định tuyến và truyền dữ liệu giữa các thiết bị trong mạng."},{"key":"C","text":"Cung cấp kết nối vật lý giữa các thiết bị."},{"key":"D","text":"Mã hóa dữ liệu để bảo mật thông tin."}]'::jsonb),
  ('133a59a1-4679-4a41-a5d5-8362f18f5b7e'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** DE 0501-BEN TRE

Trong CSS, cú pháp nào dưới đây được sử dụng để khai báo một phần tử hiển thị theo dạng khối?', '[{"key":"A","text":"display: inline;"},{"key":"B","text":"display: block;"},{"key":"C","text":"display: list-item;"},{"key":"D","text":"display: none;"}]'::jsonb),
  ('c4c93036-ee23-46b7-adf6-69c381c3a539'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** DE 0501-BEN TRE

Cấu trúc cơ bản của một trang web HTML bao gồm các phần tử nào sau đây?', '[{"key":"A","text":"<title>, <link>, <meta>"},{"key":"B","text":"<div>, <span>, <table>"},{"key":"C","text":"<header>, <footer>, <article>"},{"key":"D","text":"<html>, <head>, <body>"}]'::jsonb),
  ('d89471ad-c868-4165-a52d-0cc201f3ad2e'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** DE 0501-BEN TRE

Lĩnh vực nào của trí tuệ nhân tạo (AI) chuyên xử lý các tác vụ liên quan đến việc thu nhận, phân tích và nhận dạng hình ảnh từ thế giới thực?', '[{"key":"A","text":"Thị giác máy tính."},{"key":"B","text":"Học máy."},{"key":"C","text":"AI tạo sinh."},{"key":"D","text":"Xử lý ngôn ngữ tự nhiên."}]'::jsonb),
  ('45f8db59-8163-4046-a4b2-f0cdf1a34b0a'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** DE 0501-BEN TRE

Trong các khả năng sau đây, đâu là đặc điểm nổi bật giúp trí tuệ nhân tạo (AI) vượt trội hơn con người trong một số lĩnh vực ứng dụng?', '[{"key":"A","text":"Hiểu và đồng cảm."},{"key":"B","text":"Làm việc liên tục không nghỉ."},{"key":"C","text":"Phân tích thông tin nhanh."},{"key":"D","text":"Sáng tạo và đổi mới."}]'::jsonb),
  ('af179fbd-1333-4199-a00e-efb837dfd236'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** DE 0501-BEN TRE

Khi muốn gộp hai ô tiêu đề "Sản phẩm" và "Loại hàng" thành một ô duy nhất ở hàng tiêu đề trên cùng của bảng, sử dụng đoạn mã HTML nào sau đây?', '[{"key":"A","text":"<th colspan=\"2\">Sản phẩm - Loại hàng</th>"},{"key":"B","text":"<th rowspan=\"2\">Sản phẩm - Loại hàng</th>"},{"key":"C","text":"<td merge=\"2\">Sản phẩm - Loại hàng</td>"},{"key":"D","text":"<tr colspan=\"2\"><th>Sản phẩm - Loại hàng</th></tr>"}]'::jsonb),
  ('db600b2c-cb84-439e-ad0b-c26ed24989c7'::uuid, '12-D', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** DE 0501-BEN TRE

Khi gặp phải ý kiến trái chiều trong không gian mạng, hành động nào sau đây thể hiện ứng xử văn minh và tôn trọng nhất?', '[{"key":"A","text":"Lắng nghe và tôn trọng ý kiến của người khác."},{"key":"B","text":"Tự tin bác bỏ tất cả ý kiến khác với quan điểm của mình."},{"key":"C","text":"Để lại những bình luận thô lỗ trên mạng xã hội."},{"key":"D","text":"Phản đối quyết liệt mà không lắng nghe lý do của người khác."}]'::jsonb),
  ('02c0bdd2-68fe-49b1-a0c2-3f5d65133d77'::uuid, '12-G', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** DE 0501-BEN TRE

Trong quy trình phát triển phần mềm, mỗi thành viên đều đảm nhận một vai trò cụ thể để đảm bảo sản phẩm đạt chất lượng cao nhất. Vậy ai là người chịu trách nhiệm chính trong việc kiểm tra và phát hiện lỗi của phần mềm trước khi được đưa vào sử dụng?', '[{"key":"A","text":"Viết mã nguồn cho phần mềm."},{"key":"B","text":"Quản lý dự án phát triển phần mềm."},{"key":"C","text":"Chạy thử phần mềm để tìm lỗi."},{"key":"D","text":"Thiết kế giao diện người dùng."}]'::jsonb),
  ('51e893b0-dfc9-440f-a248-92624f860a14'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** BÌNH THUẬN-AZOTA

Phương án nào sau đây thể hiện ứng dụng của AI trong lĩnh vực giao thông vận tải?', '[{"key":"A","text":"Xe ô tô tự lái."},{"key":"B","text":"Xe ô tô điện."},{"key":"C","text":"Xe lăn chạy điện."},{"key":"D","text":"Xe máy siêu tiết kiệm xăng."}]'::jsonb),
  ('ef13d955-057e-43c5-ae81-3a9a22f53073'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** BÌNH THUẬN-AZOTA

Một hệ thống AI có khả năng vận dụng các quy tắc logic và tri thức đã tích lũy để đưa ra kết luận dựa trên các thông tin đang có. Trong số các đặc trưng cơ bản của AI, đặc trưng nào dưới đây thể hiện khả năng trên:', '[{"key":"A","text":"Suy luận."},{"key":"B","text":"Học tập."},{"key":"C","text":"Nhận thức được môi trường xung quanh."},{"key":"D","text":"Giải quyết vấn đề."}]'::jsonb),
  ('1deb83b1-b628-4313-a08f-3b9f8eba307f'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** BÌNH THUẬN-AZOTA

Hệ thống chăm sóc vật nuôi hay cây trồng có thể nhận biết được nhiệt độ, độ ẩm,… thông qua các cảm biến để điều chỉnh chế độ chăm sóc cho phù hợp. Ví dụ trên thể hiện khả năng nào sau đây của AI?', '[{"key":"A","text":"Nhận thức."},{"key":"B","text":"Suy luận."},{"key":"C","text":"Giải quyết vấn đề."},{"key":"D","text":"Học tập."}]'::jsonb),
  ('5449e18c-9a8a-4676-a9ed-bbab8cd2d61f'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** BÌNH THUẬN-AZOTA

Các máy tìm kiếm thông tin trên Internet như Google, Bing có thể hiểu yêu cầu tra cứu của người dùng được đưa vào bằng văn bản hay bằng tiếng nói. Ứng dụng trên thể hiện khả năng nào sau đây của AI?', '[{"key":"A","text":"Ngôn ngữ."},{"key":"B","text":"Tự học."},{"key":"C","text":"Suy luận."},{"key":"D","text":"Giải quyết vấn đề."}]'::jsonb),
  ('91019bc5-f604-4858-abfa-fcd3df540d3f'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** BÌNH THUẬN-AZOTA

Đặc trưng của AI được thể hiện ở các khả năng: học, suy luận, nhận thức, hiểu ngôn ngữ, giải quyết vấn đề. Phương án nào sau đây, cho biết khả năng suy luận của hệ thống chăm sóc sức khỏe được tích hợp AI?', '[{"key":"A","text":"Đưa ra các phương pháp điều trị dựa trên dữ liệu bệnh nhân."},{"key":"B","text":"Phân tích dữ liệu y tế để hỗ trợ chẩn đoán."},{"key":"C","text":"Hỗ trợ các bác sĩ trong việc chẩn đoán và điều trị."},{"key":"D","text":"Hỗ trợ bệnh nhân trong giao tiếp"}]'::jsonb),
  ('ac7d9278-ff95-456d-a7d4-c04413f63c30'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** BÌNH THUẬN-AZOTA

Phát biểu nào sau đây là SAI khi nói về Access Point?', '[{"key":"A","text":"Không thể sử dụng để kết nối mạng không dây vào mạng LAN."},{"key":"B","text":"Là thiết bị được sử dụng để cung cấp kết nối mạng không dây."},{"key":"C","text":"Hoạt động như một trạm phát mạng trong mạng không dây."},{"key":"D","text":"Có chức năng và hoạt động tương tự như Switch."}]'::jsonb),
  ('8209201f-8547-47f7-ab00-0733fef1ef06'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** BÌNH THUẬN-AZOTA

Trong một phòng học có 20 chiếc máy tính để bàn, mỗi máy đều có 1 cổng Ethernet để kết nối mạng có dây. Phương án nào sau đây cho biết loại thiết bị và số lượng cần thiết để kết nối mạng cho 20 máy tính trên một cách mở rộng và linh hoạt.', '[{"key":"A","text":"Một Switch có 24 cổng kết nối, 20 dây cáp xoắn đôi có 2 đầu RJ45."},{"key":"B","text":"Một Router có 20 cổng kết nối, 20 dây cáp xoắn đôi có 2 đầu RJ45."},{"key":"C","text":"Một Router có 24 cổng kết nối, 20 dây cáp xoắn đôi có 2 đầu RJ45."},{"key":"D","text":"Một Switch có 20 cổng kết nối, 20 dây cáp xoắn đôi có 2 đầu RJ45."}]'::jsonb),
  ('1fd87d81-4ee5-4e29-a752-7b7ea92e0023'::uuid, '12-G', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** BÌNH THUẬN-AZOTA

Phương án nào sau đây đúng khi nói về một trong những nhiệm vụ của Kĩ sư an toàn thông tin?', '[{"key":"A","text":"Lập kế hoạch chiến lược để đảm bảo an toàn thông tin."},{"key":"B","text":"Quản lý các thiết bị mạng, vận hành mạng, thiết lập mạng."},{"key":"C","text":"Khắc phục sự cố mạng."},{"key":"D","text":"Sửa chữa những lỗ hổng an toàn thông tin."}]'::jsonb),
  ('c6423673-1c9c-4b70-a156-4f611e40ddb5'::uuid, '12-D', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Đề 3

Một nhóm học sinh lớp 12 đang thảo luận về việc sử dụng internet để tìm kiếm thông tin và chia sẻ tài liệu học tập. Trong cuộc thảo luận, đã đưa ra các nhận định sau:', '[{"key":"a","text":"Chia sẻ tài liệu học tập có bản quyền lên mạng mà không có sự cho phép của tác giả là vi phạm pháp luật và không đạo đức."},{"key":"b","text":"Việc sử dụng các nguồn tài liệu học tập từ internet mà không kiểm chứng nguồn gốc có thể dẫn đến việc tiếp nhận thông tin sai lệch hoặc vi phạm bản quyền."},{"key":"c","text":"Khi tham gia vào một mạng nội bộ (LAN), mọi người dùng đều có quyền truy cập và chỉnh sửa tất cả các tệp tin trong mạng mà không cần sự cho phép của người khác."},{"key":"d","text":"Việc thiết kế một trang web phải đảm bảo trang có giao diện thân thiện với người dùng, tốc độ tải nhanh và tương thích với nhiều loại thiết bị."}]'::jsonb),
  ('322f727d-1119-4a8b-a359-b15b71c46502'::uuid, '11-F', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Đề 3

Để hỗ trợ việc quản lí thông tin bán hàng tại một siêu thị, người ta xây dựng một phần mềm quản lí với các cơ sở dữ liệu quan hệ gồm 3 bảng có cấu trúc như sau:
Bảng KHACH_HANG (MAKH, TENKH, SDT, DIACHI, MA_HANG, SOLUONG) quản lí thông tin khách hàng của siêu thị.
Bảng MAT_HANG (MA_HANG, TEN_HANG, MA_NSX, DON_GIA) quản lí các mặt hàng.
Bảng NHA_SX (MA_NSX, TEN_NSX, DIA_CHI) quản lí các mặt hàng.
Sau khi tìm hiểu dữ liệu của phần mềm, một bạn học sinh đã đưa ra các nhận xét sau đây:', '[{"key":"a","text":"Thuật ngữ “thuộc tính” dùng trong hệ CSDL quan hệ là chỉ đối tượng hàng."},{"key":"b","text":"Siêu thị chỉ có một máy tính để quản lí thông tin bán hàng, do vậy nên lựa chọn hệ cơ sở dữ liệu tập trung."},{"key":"c","text":"MA_HANG là khóa ngoài của bảng KHACH_HANG."},{"key":"d","text":"Để lấy ra đầy đủ thông tin mua hàng của một khách hàng tại siêu thị thì có MA_KH bằng MH001 thì chỉ cần kết nối 2 bảng KHACH_HANG và bảng MAT_HANG."}]'::jsonb),
  ('ae81f7ee-5d7e-4c3d-a746-8f7660e8a0e5'::uuid, '11-F-CS', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'cs'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Đề 4

Trong buổi chào cờ đầu tuần, Đoàn trường đã điều hành các lớp xếp hàng theo đúng vị trí đã chỉ định. Để đảm bảo không bị xáo trộn tất cả các học sinh đã đứng đúng hàng của lớp mình và không gây mất trật tự chung, Đoàn trường yêu cầu các lớp thực hiện sắp xếp thứ tự chiều cao của các bạn học sinh trong lớp theo thuật toán sau (chọn một trong hai ngôn ngữ Python hoặc C++ để tìm hiểu):
C++
Python
void sort(int a[], int n)
{
for (int i = 1; i < n; i++)
{ int key = a[i];
int j = i - 1;
while (j >= 0 && a[j] > key)
{ a[j + 1] = a[j]; j--; }
a[j + 1] = key; }
}
def sort(a):
for i in range(1, len(a)):
key = a[i]
j = i - 1
while j >= 0 and a[j] > key:
a[j + 1] = a[j]
j -= 1
a[j + 1] = key
Một số bạn học sinh đã đưa ra nhận xét sau:', '[{"key":"a","text":"Dữ liệu lưu trong mảng a gồm n số được đánh số thứ tự bắt đầu là 0."},{"key":"b","text":"Hàm sort thực hiện chức năng sắp xếp theo thứ tự tăng dần."},{"key":"c","text":"Với chiều cao (cm) các bạn trong một lớp như sau: 165, 159, 160, 174, 156, 167, thì sau khi sắp xếp kết quả là: 174, 167, 165, 160, 159, 156."},{"key":"d","text":"Với chiều cao (cm) các bạn trong một lớp như sau: 165, 159, 160, 174, 156, 167, thì câu lệnh a[j+1] = a[j] được thực hiện 7 lần."}]'::jsonb),
  ('b0c892af-495b-4dc8-a3fe-1aa5a10ffff4'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Đề 5

Thiết bị nào chuyên dùng để phát tín hiệu Wi-Fi trong mạng nội bộ?', '[{"key":"A","text":"Switch."},{"key":"B","text":"Hub."},{"key":"C","text":"Access Point."},{"key":"D","text":"Router."}]'::jsonb),
  ('2353cbcf-5937-4e5a-aecc-e99cee0a7f17'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Đề 5

Trong mạng cục bộ (LAN), khi không có kết nối Internet, thiết bị sử dụng địa chỉ nào để truyền dữ liệu trực tiếp với nhau?', '[{"key":"A","text":"Địa chỉ IP."},{"key":"B","text":"Địa chỉ MAC."},{"key":"C","text":"Địa chỉ LAN."},{"key":"D","text":"Địa chỉ Server."}]'::jsonb),
  ('ea3d68be-0cba-4524-a563-dae04a02ca2f'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Đề 5

(12, V, AC7) Mô tả nào chính xác nhất về Server trong mạng máy tính?', '[{"key":"A","text":"Là một máy tính mạnh."},{"key":"B","text":"Là một phần mềm cung cấp một dịch vụ nào đó."},{"key":"C","text":"Là một hệ thống gồm phần cứng và phần mềm cung cấp một dịch vụ nào đó trên mạng máy tính."},{"key":"D","text":"Là mạng máy tính để cung cấp dịch vụ."}]'::jsonb),
  ('2403f411-65f9-4b6a-a77a-c475280c9aca'::uuid, '12-D', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Đề 5

Nhược điểm nào sau đây có thể gặp phải khi giao tiếp trên không gian mạng?', '[{"key":"A","text":"Tiết kiệm thời gian và chi phí."},{"key":"B","text":"Mở rộng kết nối xã hội."},{"key":"C","text":"Tạo công cụ giao tiếp đa dạng."},{"key":"D","text":"Thông tin có thể sai lệch, không chính xác."}]'::jsonb),
  ('8e1f1ce9-b08f-4ef6-ac37-339c9c9658ca'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Đề 5

Trong ngôn ngữ HTML, thẻ nào sau đây được sử dụng để tạo siêu liên kết?', '[{"key":"A","text":"<p>"},{"key":"B","text":"<body>"},{"key":"C","text":"<a>"},{"key":"D","text":"<table>"}]'::jsonb),
  ('9ccf6fe4-a3a2-47e3-a4de-845ec5ed8012'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Đề 5

Trong HTML, cặp thẻ nào bao bọc toàn bộ nội dung của trang web?', '[{"key":"A","text":"<html>…</html>"},{"key":"B","text":"<head>…</head>"},{"key":"C","text":"<title>…</ title >"},{"key":"D","text":"<body>…</ body >"}]'::jsonb),
  ('20a19808-6e3f-4a2a-acc8-7593fee1fadc'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Đề 5

Để tạo dòng tiêu đề “Tin học ứng dụng” có kiểu chữ in đậm và màu đỏ trong HTML, mã lệnh nào sau đây là phù hợp nhất?', '[{"key":"A","text":"<h1 style=\"color:red\"><em> Tin học ứng dụng </em></h1>"},{"key":"B","text":"<p style=\"color:red\"><b> Tin học ứng dụng </b></p>"},{"key":"C","text":"<p style=\"color:red\"><strong> Tin học ứng dụng </strong></p>"},{"key":"D","text":"<h1 style=\"color:red\"><strong> Tin học ứng dụng </strong></h1>"}]'::jsonb),
  ('56f8fa04-5224-4100-ac6c-e20f8eae0661'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Đề 5

Trong đoạn mã HTML sau, từ "HTML" sẽ có màu gì khi hiển thị trên trình duyệt?
<p style="color: blue;">HTML</p>', '[{"key":"A","text":"Blue"},{"key":"B","text":"Red"},{"key":"C","text":"Green"},{"key":"D","text":"Cyan"}]'::jsonb),
  ('5fe4e588-e2aa-40ea-a54d-0f4da722cd84'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Đề 5

Trong HTML, để chèn hình ảnh có tên hoa.jpg vào trang web, ta sử dụng lệnh nào sau đây?', '[{"key":"A","text":"<img src=\"hoa.jpg\" alt=\"ảnh hoa bằng lăng\" width=\"150\" height=\"200\">"},{"key":"B","text":"<img href=\"hoa.jpg\" alt=\"ảnh hoa bằng lăng\" width=\"150\" height=\"200\">"},{"key":"C","text":"<img link=\"hoa.jpg\" alt=\"ảnh hoa bằng lăng\" width=\"150\" height=\"200\">"},{"key":"D","text":"<img alt=\"ảnh hoa bằng lăng\" \"hoa.jpg\"width=\"150\" height=\"200\">"}]'::jsonb),
  ('b8278384-57a8-4c2f-a009-23a4a68d27fa'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Đề 5

Với đoạn CSS: a:active {color: red;}, điều gì sẽ xảy ra khi người dùng tương tác với đối tượng có liên kết trên trang web?', '[{"key":"A","text":"Mẫu này không có tác dụng lên bất cứ phần tử nào của tệp HTML hiện thời."},{"key":"B","text":"Khi nhấn và giữ chuột lên một liên kết, liên kết đó chuyển màu đỏ."},{"key":"C","text":"Sau khi nháy chuột lên một liên kết, toàn bộ chữ của trang web chuyển màu đỏ."},{"key":"D","text":"Khi di chuyển chuột lên một liên kết, toàn bộ chữ của trang web chuyển màu đỏ."}]'::jsonb),
  ('9322839c-7eb4-4230-a9bf-a65642b53c75'::uuid, '12-F', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Đề 5

Với đoạn CSS:
<style>
h1+ p {color: red;}
h2 p {color: blue;}
</style>
Áp dụng trong đoạn HTML:
<body>
<h1>CSS</h1>
<p>Định dạng CSS</p>
</body>
Cụm từ “Định dạng CSS” sẽ hiển thị màu gì?', '[{"key":"A","text":"Màu xanh dương."},{"key":"B","text":"Màu đỏ."},{"key":"C","text":"Màu mặc định của trình duyệt."},{"key":"D","text":"Không thể xác định được màu của cụm từ “Định dạng CSS”"}]'::jsonb),
  ('a63ddf05-215b-4c11-a3cc-bb2e2f2de413'::uuid, '12-G', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Đề 5

Trong lĩnh vực giáo dục, hoạt động nào sau đây KHÔNG đòi hỏi sự tham gia của nhân lực công nghệ thông tin?', '[{"key":"A","text":"Xây dựng và phát triển phần mềm thi trắc nghiệm trên máy tính."},{"key":"B","text":"Xây dựng cơ sở dữ liệu quản lý thư viện của nhà trường."},{"key":"C","text":"Phát triển hệ thống hỗ trợ quản lý giảng dạy."},{"key":"D","text":"Thực hiện giảng dạy trực tuyến trên môi trường mạng."}]'::jsonb),
  ('95478066-d243-47e8-a2ea-6a289158a606'::uuid, '12-G', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Đề 5

Sửa chữa và bảo trì máy tính được coi là một phần quan trọng trong các dịch vụ công nghệ thông tin. Nhân viên làm trong lĩnh vực này có nhiệm vụ làm gì?', '[{"key":"A","text":"Duy trì sự ổn định của phần cứng máy tính."},{"key":"B","text":"Duy trì sự ổn định của phần mềm máy tính."},{"key":"C","text":"Hỗ trợ người dùng khi sử dụng máy tính."},{"key":"D","text":"Duy trì sự ổn định của máy tính cũng như các thiết bị liên quan tới máy tính, giúp người dùng được hỗ trợ kĩ thuật khi cần."}]'::jsonb),
  ('b7273b94-cc9b-46e6-afb5-b2564e7339c8'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Đề 8

Trong các thẻ sau, thẻ nào được dùng để liên kết một tập tin CSS ngoài vào một trang web trong ngôn ngữ HTML?', '[{"key":"A","text":"<style>."},{"key":"B","text":"<css>."},{"key":"C","text":"<link>."},{"key":"D","text":"<script>."}]'::jsonb),
  ('2ffc4224-1954-4558-ad6e-019bcd1b37e8'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Đề 8

Thuật ngữ AI bắt đầu được sử dụng tại hội thảo ở Đại học Dartmouth (Mỹ) vào năm nào?', '[{"key":"A","text":"1955."},{"key":"B","text":"1957."},{"key":"C","text":"1950."},{"key":"D","text":"1956."}]'::jsonb),
  ('00b3cda8-cbc3-40be-af7b-097be2a4d486'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Đề 8

Lĩnh vực nghiên cứu nào của AI có khả năng phân tích và nhận dạng các hình ảnh từ thế giới bên ngoài?', '[{"key":"A","text":"Thị giác máy tính."},{"key":"B","text":"AI tạo sinh."},{"key":"C","text":"Học máy."},{"key":"D","text":"Xử lí ngôn ngữ tự nhiên."}]'::jsonb),
  ('dd5f3adf-996e-47ee-a58c-646a71097d45'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Đề 8

Hệ thống AI có khả năng nào dưới đây giúp nó trở nên thông minh hơn?', '[{"key":"A","text":"Sử dụng cảm xúc."},{"key":"B","text":"Tự động học từ dữ liệu mới."},{"key":"C","text":"Sao chép tài liệu trước đó."},{"key":"D","text":"Khả năng đọc báo cáo"}]'::jsonb),
  ('ff3ece12-bfaa-4957-a78c-eac04fc3e92d'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Đề 8

Một chatbot sử dụng AI có thể giúp gì trong việc tư vấn tâm lý?', '[{"key":"A","text":"Đưa ra những câu trả lời tự động để hỗ trợ ban đầu cho người dùng."},{"key":"B","text":"Có thể chẩn đoán bệnh cho người dùng."},{"key":"C","text":"Chatbot sử dụng AI thay thế hoàn toàn nhà tâm lý học."},{"key":"D","text":"Ghi âm lại cuộc nói chuyện giữa người dùng với nhau."}]'::jsonb),
  ('d930ccf5-38ad-46c9-aae9-cd5a595ec2eb'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Đề 8

Phát biểu nào sau đây đúng?', '[{"key":"A","text":"Có thể truy cập trang web theo tên miền hay theo địa chỉ IP đều được."},{"key":"B","text":"Có thể kết nối trực tiếp 40 máy tính vào modem để truy cập Internet."},{"key":"C","text":"Máy tính cần được trang bị bộ giao tiếp mạng có dây để kết nối với Access Point."},{"key":"D","text":"Từ hệ thống mạng LAN, người dùng có thể lưu trữ dữ liệu trực tuyến."}]'::jsonb),
  ('3e39fe5c-dd79-4e35-aa67-eff0f8b22b9c'::uuid, '12-D', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Đề 8

Phương án nào sau đây KHÔNG thuộc về quyền của người dùng trong môi trường số?', '[{"key":"A","text":"Quyền truy cập thông tin công khai."},{"key":"B","text":"Quyền tự do đăng tải bất kỳ nội dung nào mà không cần kiểm duyệt."},{"key":"C","text":"Quyền bảo mật thông tin cá nhân."},{"key":"D","text":"Quyền xóa bỏ dữ liệu cá nhân khi cần thiết."}]'::jsonb),
  ('4d6b43a1-59c6-4be0-a878-5de71c08fd65'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Đề 8

Trong HTML, khi chèn hình ảnh vào trang web, thuộc tính nào sau đây được sử dụng để cung cấp văn bản thay thế (hiển thị khi hình ảnh không thể tải)?', '[{"key":"A","text":"alt"},{"key":"B","text":"title"},{"key":"C","text":"text"},{"key":"D","text":"description"}]'::jsonb),
  ('80aa2b6f-6944-45ff-a66e-b93362fe1b35'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Đề 8

Trong HTML để nhúng một video từ YouTube vào trang web, thuộc tính nào sau đây cần thiết trong thẻ <iframe> để video tự động phát khi tải trang?', '[{"key":"A","text":"autoplay=\"true\""},{"key":"B","text":"src=\"https://www.youtube.com/embed/VideoID?autoplay=1\""},{"key":"C","text":"play=\"auto\""},{"key":"D","text":"auto=\"yes\""}]'::jsonb),
  ('01f0eff2-32f4-426e-a7af-6d445dbb846a'::uuid, '12-G', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Đề 8

Phát biểu nào sau đây mô tả sai về nghề Bảo mật hệ thống thông tin?', '[{"key":"A","text":"Cần có hiểu biết sâu về các phương thức tấn công mạng, phương thức lây lan và phá hoại của các phần mềm độc hại."},{"key":"B","text":"Phải có khả năng thiết lập và vận hành hệ thống bảo vệ cho mạng LAN."},{"key":"C","text":"Phải biết lắp đặt, sửa chữa, thay thế các bộ phận hay linh kiện bị hỏng trong máy tính."},{"key":"D","text":"Có nhiều ngành học ở bậc học tiếp theo đang đào tạo nhân lực cho nghề Bảo mật hệ thống thông tin, chẳng hạn như: An ninh mạng, Quản trị mạng, Mạng máy tính và truyền thông, Quản trị và bảo trì hệ thống, Bảo mật hệ thống thông tin."}]'::jsonb),
  ('a52d7181-85cb-4510-aed9-01a6e2fdf76e'::uuid, '12-G', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Đề 8

Phát biểu nào sau đây mô tả đúng về nghề Quản trị mạng và hệ thống?', '[{"key":"A","text":"Kĩ thuật viên công nghệ thông tin là người phụ trách công việc Quản trị mạng và hệ thống."},{"key":"B","text":"Người Quản trị mạng và hệ thống nhất thiết phải lập trình thành thạo."},{"key":"C","text":"Để trở thành người Quản trị mạng và hệ thống cần phải được đào tạo một cách bài bản ở các bậc học tiếp theo."},{"key":"D","text":"Trong các văn bản pháp luật, không có nội dung nào liên quan đến công việc của người Quản trị mạng và hệ thống."}]'::jsonb),
  ('346ab583-795a-4818-ace3-fb8bcd442274'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Đề 8

Căn cứ vào Quyết định số 699/QĐ-BTTTT ngày 03/05/2024 Bô Thông tin truyền thông phê duyệt kế hoạch hành động năm 2024 triển khai chiến lược phát triển ứng dụng trí tuệ nhân tạo đến năm 2030, đến năm 2030 dịch vụ công trực tuyến toàn trình có ứng dụng AI(ví dụ: sử dụng trợ lý ảo, trả lời tự động, robot phần mềm…) hỗ trợ người dân, doanh nghiệp đạt bao nhiêu phần trăm?', '[{"key":"A","text":"30%"},{"key":"B","text":"50%"},{"key":"C","text":"70%"},{"key":"D","text":"100%"}]'::jsonb),
  ('0175df18-9ea1-46d4-a6ea-cea4eea3ef59'::uuid, '10-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Đề 8

Phát biểu nào sau đây chưa đúng về kiểu dữ liệu có cấu trúc?', '[{"key":"A","text":"Kiểu dữ liệu có cấu trúc giúp cho việc viết code ngắn gọn và hiệu quả."},{"key":"B","text":"Kiểu dữ liệu có cấu trúc giúp dễ dàng hơn trong việc định vị và lấy thông tin."},{"key":"C","text":"Kiểu dữ liệu có cấu trúc có thể lưu trữ nhiều giá trị trong một biến."},{"key":"D","text":"Kiểu số nguyên, kiểu số thực, kiểu xâu kí tự là các kiểu dữ liệu có cấu trúc."}]'::jsonb),
  ('3538a4fe-43aa-41d7-a6c7-5554491b1953'::uuid, '10-F', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Đề 8

Chọn một trong hai ngôn ngữ Python hoặc C++ để xem xét đoạn chương trình sau:
Đoạn chương trình viết bằng ngôn ngữ Python
Đoạn chương trình viết bằng ngôn ngữ C++
for i in range(1, 10):
if i % 2 == 0: print(i)
for (int i = 1; i < 10; i++)
{ if(i % 2 ==0) {cout << i << "\n";}}
Hãy cho biết đoạn chương trình trên thực hiện công việc gì?', '[{"key":"A","text":"In ra các số nguyên lẻ từ 1 đến 10."},{"key":"B","text":"In ra các số nguyên lẻ từ 1 đến 9."},{"key":"C","text":"In ra các số nguyên chẵn từ 1 đến 9."},{"key":"D","text":"In ra các số nguyên chẵn từ 1 đến 10."}]'::jsonb),
  ('6a000f40-2750-47bd-a4ac-252c9e828b12'::uuid, '11-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Đề 8

Phương án nào sau đây sai khi phát biểu về hệ cơ sở dữ liệu?', '[{"key":"A","text":"Cơ sở dữ liệu là tập hợp dữ liệu có liên quan được lưu trên thiết bị nhớ phục vụ cho hoạt động của một cơ quan, đơn vị nào đó."},{"key":"B","text":"Tất cả các phần mềm ứng dụng của một cơ quan, đơn vị có thể truy cập trực tiếp đến cơ sở dữ liệu của cơ quan, đơn vị đó."},{"key":"C","text":"Hệ quản trị cơ sở dữ liệu có cơ chế kiểm soát nhằm đảm bảo tính đúng đắn cho mỗi thao tác cập nhật và khai thác dữ liệu."},{"key":"D","text":"Hệ cơ sở dữ liệu là chỉ một tập hơp gồm: cơ sở dữ liệu, hệ quản trị cơ sở dữ liệu và các phần mềm ứng dụng cơ sở dữ liệu."}]'::jsonb),
  ('e8ec65b4-42fb-4175-a67e-b7c075154833'::uuid, '11-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Đề 8

Giả sử Cơ sở dữ liệu Thư viện có bảng MƯỢN_TRẢ liên kết với bảng NGƯỜI_ĐỌC qua khoá ngoài là Số thẻ TV như sau:
Bảng MƯỢN_TRẢ Bảng NGƯỜI_ĐỌC
Số thẻ TV
Mã sách
Ngày mượn
Ngày trả
Số thẻ TV
Họ tên
Ngày sinh
Lớp
HS001
Ti_01
14/10/24
19/10/24
HS001
Lê An
14/09/2008
11A
HS003
Ho_03
2/10/24
12/10/14
HS002
Ngô Thị Mai
02/03/2007
12B
HS003
Nguyễn Lộc
20/04/2007
12C
Phương án nào sau đây đúng khi phát biểu về cơ sở dữ liệu Thư viện?', '[{"key":"A","text":"Có thể cập nhật thêm một bản ghi cho bảng MƯỢN_TRẢ với dữ liệu tương ứng như sau:\nHS005\nTo03\n05/10/24\n17/10/24"},{"key":"B","text":"Có thể cập nhật thêm một bản ghi cho bảng NGƯỜI_ĐỌC với dữ liệu tương ứng như sau:\nHS100\nLê An\n24/03/2008\n11C"},{"key":"C","text":"Có thể chọn tập hợp gồm 2 trường: Số thẻ TV và Họ tên làm khoá của bảng NGƯỜI_ĐỌC"},{"key":"D","text":"Thuộc tính Số thẻ TV là khoá ngoài của bảng MƯỢN_TRẢ nên cũng phải là khoá chính của bảng MƯỢN_TRẢ."}]'::jsonb),
  ('7269bdf8-d565-4ee9-a5ed-122dec505ecf'::uuid, '12-B', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Đề 8

Một phòng thực hành tin học có 30 máy tính đã được lắp mạng LAN. Nhà trường đã đăng kí sử dụng Internet với nhà cung cấp dịch vụ và được họ lắp một Modem tích hợp chức năng của Router và Access Point. Để đảm bảo việc dạy và học môn Tin học có hiệu quả nhà trường muốn bổ sung thêm 20 máy tính mới kết nối vào mạng LAN của phòng thực hành.
Nhận định về hệ thống máy tính của phòng thực hành, một học sinh đã có những phát biểu sau:', '[{"key":"a","text":"Thiết bị Access Point được dùng để cung cấp kết nối không dây cho các thiết bị trong mạng cục bộ. ."},{"key":"b","text":"Một trong số thiết bị mạng phải có để máy tính có thể kết nối với Internet là Modem."},{"key":"c","text":"Học sinh muốn lưu trữ dữ liệu trực tuyến (như google Drive) thì nhà trường phải đăng kí thêm dịch vụ lưu trữ với nhà cung cấp mạng."},{"key":"d","text":"Muốn kết nối thêm 20 máy tính vào mạng LAN thì mỗi máy tính cần dùng dây cáp: một đầu gắn với máy tính, một đầu gắn với Modem."}]'::jsonb),
  ('994f01a7-1df2-4db4-a183-c2cd1b6d5a57'::uuid, '12-F', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Đề 8

Bạn Nam sử dụng phần mềm tạo web để thiết kế một trang web cá nhân giới thiệu bản thân, bao gồm các thông tin như họ tên, sở thích, hình ảnh, và liên kết đến các mạng xã hội cá nhân. Sau quá trình tạo bạn đã đưa ra các phát biểu sau:', '[{"key":"a","text":"Học sinh phải có kiến thức về lập trình Python."},{"key":"b","text":"Phải thành thạo về văn bản HTML."},{"key":"c","text":"Cần định hình được ý tưởng cho trang web."},{"key":"d","text":"Sử dụng thẻ <figure> và <figcaption> là cách tốt nhất để nhóm một hình ảnh và chú thích của nó trong HTML."}]'::jsonb),
  ('7c3c042a-ea86-4f52-a6d8-24a3b12744d8'::uuid, '11-F-CS', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'cs'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Đề 8

Xét đoạn mã giả mô tả thuật toán Tìm kiếm nhị phân trên một mảng số nguyên đã được sắp xếp theo thứ tự tăng dần như sau:
Thuật toán BinarySearch(A, n, x)
Input: A - mảng gồm n phần tử đã được sắp xếp theo thứ tự tăng dần
x - giá trị cần tìm kiếm
Output: Chỉ số của phần tử x trong mảng A, hoặc -1 nếu x không tồn tại.
left → 0
right → n - 1
while left <= right do
mid → (left + right) / 2
if A[mid] = x then
return mid
else if A[mid] < x then
left → mid + 1
else
right → mid - 1
end while
return -1
Các bạn học sinh nêu ra các ý kiến như sau:', '[{"key":"a","text":"Thuật toán tìm kiếm nhị phân yêu cầu mảng đầu vào phải được sắp xếp theo thứ tự tăng dần thì mới hoạt động đúng."},{"key":"b","text":"Biến mid trong thuật toán luôn là chỉ số của phần tử nằm giữa mảng con đang được xem xét."},{"key":"c","text":"Nếu giá trị cần tìm không tồn tại trong mảng, thuật toán sẽ trả về chỉ số của phần tử lớn nhất trong mảng."},{"key":"d","text":"Độ phức tạp thời gian của thuật toán tìm kiếm nhị phân trong trường hợp tốt nhất là O(1)."}]'::jsonb),
  ('5cdf8aff-851a-4ab7-a7f8-600488554f9d'::uuid, '12-F-ICT', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'ict'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Đề 8

Một bạn học sinh muốn tạo trang web giới thiệu về du lịch của thành phố Huế. Trang web sẽ bao gồm ba trang chính là Địa điểm du lịch, Quán ăn, và Lưu trú. Bạn học sinh cần tạo phần đầu trang cho tất cả các trang của website có thanh điều hướng (Menu), trong đó mỗi mục liên kết tới một trang trong website.
Với tình huống trên, một số bạn đưa ra các phát biểu dưới đây:', '[{"key":"a","text":"Website sẽ bao gồm 3 tệp tin có phần mở rộng là html."},{"key":"b","text":"Thanh điều hướng luôn cố định ở góc trên bên phải của phần đầu trang."},{"key":"c","text":"Thanh điều hướng có 3 mục có tên Địa điểm du lịch, Quán ăn và Lưu trú."},{"key":"d","text":"Khi bạn học sinh thay đổi tên trang Lưu trú thành Khách sạn, bạn cũng cần chỉnh sửa tên mục Lưu trú trên thanh điều hướng thành Khách sạn."}]'::jsonb)
) AS v(id, topic_code, question_type, cognitive_level, track, content_md, options)
JOIN public.topics t ON t.code = v.topic_code
ON CONFLICT (id) DO NOTHING;

INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
SELECT v.question_id, v.correct_answer, v.explanation_md
FROM (VALUES
  ('958e3bca-f5c7-4081-a231-062c75c9d253'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: submit'),
  ('b71816ab-a0ec-42b3-a4fd-f301defa8b37'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: p { background-color: blue; color: white; }'),
  ('7aa629b6-6668-4cbc-aeed-b04ea66edcdc'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Dịch tên miền thành địa chỉ IP giúp truy cập dễ dàng.'),
  ('922a96ec-5318-43e6-a03c-7f212f3f0b95'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Đưa ra các quy định và luật để quản lý việc phát triển và sử dụng AI.'),
  ('cad3715f-b8c3-4542-a6f6-9518cca98924'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Bạn Hà nhắn lên nhóm “Cảm ơn bạn Hải và nhờ bạn Hải giảng giải lại cho mình hiểu”.'),
  ('134d194a-8c58-4051-a46c-86203bf6e773'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: <button onclick="alert (''Xin chào!'')">Nhấn vào đây</button>'),
  ('7c6a3644-d462-42c2-adb9-508b6faca23e'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: 25'),
  ('f9f2f239-45be-4972-a0b4-749cb12a86d2'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Giúp các doanh nghiệp cắt giảm chi phí đầu tư ban đầu khi áp dụng công nghệ AI.'),
  ('1d9559aa-2f2d-465f-a26d-35a363c87455'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Khả năng điều chỉnh cảm xúc.'),
  ('69e2d038-8b53-4b7c-ac2a-1bfc44a0af00'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Router.'),
  ('5593235f-7d5a-4e53-ae97-d9d4bcdecd8d'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: <form>'),
  ('32d574c7-5da5-4c5c-a553-6a92d7c3ac11'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: <table><tr><td> Hàng 1</td></tr><tr><td>Hàng 2</td></tr></table>'),
  ('c7ca37eb-36fd-4d71-abd0-49e67afee4f5'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: An toàn thông tin.'),
  ('ff2787b6-6d83-47ba-aa98-bac39eb5f8a1'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Bảo vệ hệ thống và dữ liệu khỏi các cuộc tấn công mạng.'),
  ('a90947d0-402d-451e-aca9-51a086a2df54'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Đảm bảo quyền riêng tư của cá nhân.'),
  ('1467cba4-c93e-496c-aa19-b6491667ef6c'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Truyền và nhận dữ liệu.'),
  ('5823d926-8a0a-4477-a5d8-70a92a3ac033'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Hub.'),
  ('ac32cf2e-ec54-44cc-a085-a00a98aceb4d'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Chia sẻ tài nguyên qua một thư mục mạng được chia sẻ.'),
  ('2205b651-ef73-476a-a909-1d4b913083d4'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: <p>Tên trường: <a href="http://TruongTHPTX.edu.vn"> THPT X </a> </p>'),
  ('d72081ed-3660-43d4-a51b-77cd9a0343cc'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: <link href="styles.css" rel="stylesheet">'),
  ('78fb5b5f-198c-4f6e-aafc-f09b4c616d0e'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Tạo ra công cụ học tập cá nhân hóa cho học sinh'),
  ('261c85e2-60ff-4008-a5ad-b8e3dd8ec99a'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: <title> Tiêu đề trang web </title> đặt trong thẻ <head>'),
  ('619faf1c-df3d-4e84-aa11-5337405f0fd9'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Giao thức mạng (Network protocol).'),
  ('6546676a-863d-4b6b-a799-88160aeceb00'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Gây ra tình trạng thu thập và lạm dụng dữ liệu cá nhân.'),
  ('93753131-e0ae-4938-a87c-a4bf0eb35a8a'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Nhận thức và tôn trọng sự đa dạng trong quan điểm của người khác.'),
  ('afc8b851-6cf7-4621-aff3-31002bfaecf3'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Cung cấp thông tin meta, tiêu đề và liên kết đến các tài nguyên bên ngoài.'),
  ('a55cd68e-72ff-4685-a095-80aee9e0bb08'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Kết nối thiết bị không dây vào mạng có dây qua Wi-Fi.'),
  ('71ff2559-f6d2-4bed-a0c4-659578377007'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Tinh chỉnh giao diện và kiểu dáng cho trang web.'),
  ('cd574832-a53a-4c41-a78c-033135800a4b'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Định tuyến và truyền dữ liệu giữa các thiết bị trong mạng.'),
  ('133a59a1-4679-4a41-a5d5-8362f18f5b7e'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: display: block;'),
  ('c4c93036-ee23-46b7-adf6-69c381c3a539'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: <html>, <head>, <body>'),
  ('d89471ad-c868-4165-a52d-0cc201f3ad2e'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Thị giác máy tính.'),
  ('45f8db59-8163-4046-a4b2-f0cdf1a34b0a'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Làm việc liên tục không nghỉ.'),
  ('af179fbd-1333-4199-a00e-efb837dfd236'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: <th colspan="2">Sản phẩm - Loại hàng</th>'),
  ('db600b2c-cb84-439e-ad0b-c26ed24989c7'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Lắng nghe và tôn trọng ý kiến của người khác.'),
  ('02c0bdd2-68fe-49b1-a0c2-3f5d65133d77'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Chạy thử phần mềm để tìm lỗi.'),
  ('51e893b0-dfc9-440f-a248-92624f860a14'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Xe ô tô tự lái.'),
  ('ef13d955-057e-43c5-ae81-3a9a22f53073'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Suy luận.'),
  ('1deb83b1-b628-4313-a08f-3b9f8eba307f'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Nhận thức.'),
  ('5449e18c-9a8a-4676-a9ed-bbab8cd2d61f'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Ngôn ngữ.'),
  ('91019bc5-f604-4858-abfa-fcd3df540d3f'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Đưa ra các phương pháp điều trị dựa trên dữ liệu bệnh nhân.'),
  ('ac7d9278-ff95-456d-a7d4-c04413f63c30'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Không thể sử dụng để kết nối mạng không dây vào mạng LAN.'),
  ('8209201f-8547-47f7-ab00-0733fef1ef06'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Một Switch có 24 cổng kết nối, 20 dây cáp xoắn đôi có 2 đầu RJ45.'),
  ('1fd87d81-4ee5-4e29-a752-7b7ea92e0023'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Lập kế hoạch chiến lược để đảm bảo an toàn thông tin.'),
  ('c6423673-1c9c-4b70-a156-4f611e40ddb5'::uuid, '{"a":true,"b":true,"c":false,"d":true}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Đúng; b) Đúng; c) Sai; d) Đúng.'),
  ('322f727d-1119-4a8b-a359-b15b71c46502'::uuid, '{"a":false,"b":true,"c":true,"d":false}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Sai; b) Đúng; c) Đúng; d) Sai.'),
  ('ae81f7ee-5d7e-4c3d-a746-8f7660e8a0e5'::uuid, '{"a":true,"b":true,"c":false,"d":true}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Đúng; b) Đúng; c) Sai; d) Đúng.'),
  ('b0c892af-495b-4dc8-a3fe-1aa5a10ffff4'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Access Point.'),
  ('2353cbcf-5937-4e5a-aecc-e99cee0a7f17'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Địa chỉ MAC.'),
  ('ea3d68be-0cba-4524-a563-dae04a02ca2f'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Là một hệ thống gồm phần cứng và phần mềm cung cấp một dịch vụ nào đó trên mạng máy tính.'),
  ('2403f411-65f9-4b6a-a77a-c475280c9aca'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Thông tin có thể sai lệch, không chính xác.'),
  ('8e1f1ce9-b08f-4ef6-ac37-339c9c9658ca'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: <a>'),
  ('9ccf6fe4-a3a2-47e3-a4de-845ec5ed8012'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: <html>…</html>'),
  ('20a19808-6e3f-4a2a-acc8-7593fee1fadc'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: <h1 style="color:red"><strong> Tin học ứng dụng </strong></h1>'),
  ('56f8fa04-5224-4100-ac6c-e20f8eae0661'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Blue'),
  ('5fe4e588-e2aa-40ea-a54d-0f4da722cd84'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: <img src="hoa.jpg" alt="ảnh hoa bằng lăng" width="150" height="200">'),
  ('b8278384-57a8-4c2f-a009-23a4a68d27fa'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Khi nhấn và giữ chuột lên một liên kết, liên kết đó chuyển màu đỏ.'),
  ('9322839c-7eb4-4230-a9bf-a65642b53c75'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Màu đỏ.'),
  ('a63ddf05-215b-4c11-a3cc-bb2e2f2de413'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Thực hiện giảng dạy trực tuyến trên môi trường mạng.'),
  ('95478066-d243-47e8-a2ea-6a289158a606'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Duy trì sự ổn định của máy tính cũng như các thiết bị liên quan tới máy tính, giúp người dùng được hỗ trợ kĩ thuật khi cần.'),
  ('b7273b94-cc9b-46e6-afb5-b2564e7339c8'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: <link>.'),
  ('2ffc4224-1954-4558-ad6e-019bcd1b37e8'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: 1956.'),
  ('00b3cda8-cbc3-40be-af7b-097be2a4d486'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Thị giác máy tính.'),
  ('dd5f3adf-996e-47ee-a58c-646a71097d45'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Tự động học từ dữ liệu mới.'),
  ('ff3ece12-bfaa-4957-a78c-eac04fc3e92d'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Đưa ra những câu trả lời tự động để hỗ trợ ban đầu cho người dùng.'),
  ('d930ccf5-38ad-46c9-aae9-cd5a595ec2eb'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Có thể truy cập trang web theo tên miền hay theo địa chỉ IP đều được.'),
  ('3e39fe5c-dd79-4e35-aa67-eff0f8b22b9c'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Quyền tự do đăng tải bất kỳ nội dung nào mà không cần kiểm duyệt.'),
  ('4d6b43a1-59c6-4be0-a878-5de71c08fd65'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: alt'),
  ('80aa2b6f-6944-45ff-a66e-b93362fe1b35'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: src="https://www.youtube.com/embed/VideoID?autoplay=1"'),
  ('01f0eff2-32f4-426e-a7af-6d445dbb846a'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Phải biết lắp đặt, sửa chữa, thay thế các bộ phận hay linh kiện bị hỏng trong máy tính.'),
  ('a52d7181-85cb-4510-aed9-01a6e2fdf76e'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Để trở thành người Quản trị mạng và hệ thống cần phải được đào tạo một cách bài bản ở các bậc học tiếp theo.'),
  ('346ab583-795a-4818-ace3-fb8bcd442274'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: 100%'),
  ('0175df18-9ea1-46d4-a6ea-cea4eea3ef59'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Kiểu số nguyên, kiểu số thực, kiểu xâu kí tự là các kiểu dữ liệu có cấu trúc.'),
  ('3538a4fe-43aa-41d7-a6c7-5554491b1953'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: In ra các số nguyên chẵn từ 1 đến 9.'),
  ('6a000f40-2750-47bd-a4ac-252c9e828b12'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Tất cả các phần mềm ứng dụng của một cơ quan, đơn vị có thể truy cập trực tiếp đến cơ sở dữ liệu của cơ quan, đơn vị đó.'),
  ('e8ec65b4-42fb-4175-a67e-b7c075154833'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Có thể cập nhật thêm một bản ghi cho bảng NGƯỜI_ĐỌC với dữ liệu tương ứng như sau:
HS100
Lê An
24/03/2008
11C'),
  ('7269bdf8-d565-4ee9-a5ed-122dec505ecf'::uuid, '{"a":true,"b":true,"c":false,"d":false}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Đúng; b) Đúng; c) Sai; d) Sai.'),
  ('994f01a7-1df2-4db4-a183-c2cd1b6d5a57'::uuid, '{"a":false,"b":true,"c":true,"d":true}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Sai; b) Đúng; c) Đúng; d) Đúng.'),
  ('7c3c042a-ea86-4f52-a6d8-24a3b12744d8'::uuid, '{"a":true,"b":true,"c":false,"d":true}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Đúng; b) Đúng; c) Sai; d) Đúng.'),
  ('5cdf8aff-851a-4ab7-a7f8-600488554f9d'::uuid, '{"a":true,"b":false,"c":true,"d":true}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Đúng; b) Sai; c) Đúng; d) Đúng.')
) AS v(question_id, correct_answer, explanation_md)
JOIN public.questions q ON q.id = v.question_id
ON CONFLICT (question_id) DO NOTHING;

-- Batch 7 (80 câu)
INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
SELECT v.id, t.id, NULL, v.question_type, v.cognitive_level, v.track, v.content_md, v.options, false, true, false
FROM (VALUES
  ('0e9a1108-3e01-4ed3-a053-dd0741299cb9'::uuid, '10-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** CĐF Ôn chương trình con và thư viện

Chương trình con là', '[{"key":"A","text":"Một bộ phận của cả chương trình, thực hiện một bài toán nhỏ."},{"key":"B","text":"Một đoạn câu lệnh thực hiện một việc nào đó trong tổng số việc để giải một bài toán phức tạp."},{"key":"C","text":"Một đoạn câu lệnh thực hiện một việc nào đó được đặt tên."},{"key":"D","text":"Một đoạn câu lệnh thực hiện một phần việc trong cả chương trình."}]'::jsonb),
  ('bc10eced-a6d2-42a0-a70d-1bb5780faefa'::uuid, '10-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** CĐF Ôn chương trình con và thư viện

Có thể gọi chương trình con trong Python là', '[{"key":"A","text":"Một đoạn"},{"key":"B","text":"Dev"},{"key":"C","text":"Một hàm"},{"key":"D","text":"Def"}]'::jsonb),
  ('53bcc5cd-114f-4124-a0c3-9c6694166c7f'::uuid, '10-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** CĐF Ôn chương trình con và thư viện

Hàm trong Python được khai báo theo mẫu', '[{"key":"A","text":"def tên_hàm (tham số):\nCác lệnh mô tả hàm"},{"key":"B","text":"dev tên_hàm (tham số):\nCác lệnh mô tả hàm"},{"key":"C","text":"def tên_hàm:\nCác lệnh mô tả hàm"},{"key":"D","text":"def tên_hàm:"}]'::jsonb),
  ('b6e4445b-658c-40f0-ae30-1466d919675e'::uuid, '10-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** CĐF Ôn chương trình con và thư viện

Tên hàm được sử dụng như một biến trong', '[{"key":"A","text":"Chương trình gọi nó."},{"key":"B","text":"Chương trình con."},{"key":"C","text":"Chương trình tương ứng."},{"key":"D","text":"Chương trình cụ thể."}]'::jsonb),
  ('5dee1665-9c4f-48c5-a5e7-cb8dd65e5bf3'::uuid, '10-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** CĐF Ôn chương trình con và thư viện

Thư viện math cung cấp', '[{"key":"A","text":"Các biểu thức số học."},{"key":"B","text":"Các hàm toán học và biểu thức logic toán học."},{"key":"C","text":"Các hàm toán học."},{"key":"D","text":"Các hằng và hàm toán học."}]'::jsonb),
  ('2a5e0665-33cc-4f5a-a420-16488d916cb0'::uuid, '10-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** CĐF Ôn chương trình con và thư viện

Hàm nào sau đây là hàm tích hợp sẵn trong Python', '[{"key":"A","text":"sqrt()"},{"key":"B","text":"print"},{"key":"C","text":"ucln()"},{"key":"D","text":"abs"}]'::jsonb),
  ('fdeca253-9cf5-4eee-a5fc-2c991bab683f'::uuid, '10-F', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** CĐF Ôn chương trình con và thư viện

Phát biểu nào dưới đây không phải là cách viết một hàm trong Python', '[{"key":"A","text":"Tên hàm phải đặt theo quy tắc đặt tên trong Python."},{"key":"B","text":"Cuối hàm phải kết thúc bằng lệnh End;"},{"key":"C","text":"Tham số có thể có hoặc không"},{"key":"D","text":"Phần thân hàm phải viết lùi vào."}]'::jsonb),
  ('bd0fd0d4-3e33-4fa5-aba2-4a94723b0521'::uuid, '10-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** CĐF Ôn chương trình con và thư viện

Hàm có sẵn trong thư viện math là', '[{"key":"A","text":"input()"},{"key":"B","text":"print()"},{"key":"C","text":"sqrt()"},{"key":"D","text":"list()"}]'::jsonb),
  ('0ab9bc4d-6d9c-43ac-ab36-584f73e8641c'::uuid, '10-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** CĐF Ôn chương trình con và thư viện

Trong Python, lời gọi hàm thực hiện phải đặt ở vị trí nào', '[{"key":"A","text":"Không cần lời gọi hàm"},{"key":"B","text":"Trong thân hàm"},{"key":"C","text":"Trước khi khai báo hàm"},{"key":"D","text":"Sau khi đã khai báo hàm"}]'::jsonb),
  ('613731a6-a71b-4dd0-a29a-8efd845b6f2f'::uuid, '10-F', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** CĐF Ôn chương trình con và thư viện

Phát biểu nào dưới đây không đúng', '[{"key":"A","text":"Muốn xây dựng hàm trả về giá trị xử lí, cần kết thúc hàm bằng câu lệnh return cùng với biểu thức hay biến chứa giá trị trả về."},{"key":"B","text":"Tên hàm do người lập trình đặt không cần theo quy tắc."},{"key":"C","text":"Chương trình con là một đoạn câu lệnh thực hiện một việc nào đó được đặt tên."},{"key":"D","text":"Các lệnh mô tả hàm phải viết lùi vào theo quy định của Python."}]'::jsonb),
  ('086ef616-117b-48ba-aaa7-bc9742f3e639'::uuid, '10-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** CĐF Ôn chương trình con và thư viện

Phát biểu nào dưới đây đúng khi nói về hàm trong Python', '[{"key":"A","text":"Mỗi hàm chỉ được gọi một lần."},{"key":"B","text":"Hàm có thể được tái sử dụng trong chương trình."},{"key":"C","text":"Người viết chương trình không thể tự tạo các hàm."},{"key":"D","text":"Không thể gọi một hàm trong một hàm khác."}]'::jsonb),
  ('342edc6b-2c82-4ef8-a1e8-6c28c0bd5d4a'::uuid, '10-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** CĐF Ôn chương trình con và thư viện

Cho biết đâu là khai báo đúng cho hàm TongTich(a,b) có tham số truyền vào là 2 số a, b và giá trị trả về là tổng và tích của 2 số a và b đó', '[{"key":"A","text":"def TongTich(a,b):\nreturn a+b; a*b"},{"key":"B","text":"def TongTich(a,b)\nreturn a+b\nreturn a*b"},{"key":"C","text":"def TongTich(int a,int b):\nreturn a+b, a*b"},{"key":"D","text":"def TongTich(a,b):"}]'::jsonb),
  ('dbe843ce-a109-4d1a-a4ca-b57a1c8da3c6'::uuid, '10-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** CĐF Ôn Câu lệnh lặp

<Điều kiện> trong câu lệnh lặp với số lần không biết trước là', '[{"key":"A","text":"Hàm toán học."},{"key":"B","text":"Biểu thức quan hệ."},{"key":"C","text":"Biểu thức số học."},{"key":"D","text":"Biểu thức logic."}]'::jsonb),
  ('6ab7c968-a10b-450c-a3e9-24e5f5170810'::uuid, '10-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** CĐF Ôn Câu lệnh lặp

Hàm range(101) sẽ tạo ra', '[{"key":"A","text":"một dãy số từ 1 đến 101."},{"key":"B","text":"một dãy số từ 0 đến 100."},{"key":"C","text":"một dãy số ngẫu nhiên 101."},{"key":"D","text":"101 số ngẫu nhiên."}]'::jsonb),
  ('26b88c1d-7199-41ff-a692-43643e63e455'::uuid, '10-F', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** CĐF Ôn Câu lệnh lặp

Số đáp án đúng là
Trong các ngôn ngữ lập trình bậc cao đều có câu lệnh thể hiện cấu trúc lặp.
Trong Python chỉ có câu lệnh lặp white để thể hiện cấu trúc lặp.
Trong Python chỉ có câu lệnh lặp for để thể hiện cấu trúc lặp.
Có thể sử dụng câu lệnh while để thể hiện cấu trúc lặp với số lần lặp biết trước.
Có thể sử dụng câu lệnh for để thể hiện cấu trúc lặp với số lần lặp chưa biết trước.', '[{"key":"A","text":"3"},{"key":"B","text":"5"},{"key":"C","text":"2"},{"key":"D","text":"4"}]'::jsonb),
  ('7f2b7f08-57cd-4d2f-a6d9-8fb429e26139'::uuid, '10-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Trắc nghiệm danh sách

Lệnh nào sau đây dùng để tính độ dài danh sách A', '[{"key":"A","text":"len(A)"},{"key":"B","text":"A.append(x)"},{"key":"C","text":"del A[0]"},{"key":"D","text":"A.insert(k,x)"}]'::jsonb),
  ('65bffb09-2955-4d22-a9a5-8b8d9b881870'::uuid, '10-F', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Trắc nghiệm danh sách

Cho A=[1,2,3]. Lệnh nào sau đây không phải là lệnh xóa phần tử có giá trị 3 trong danh sách?', '[{"key":"A","text":"del A[len(A)-1]"},{"key":"B","text":"A.clear()"},{"key":"C","text":"del A[2]"},{"key":"D","text":"A.remove(3)"}]'::jsonb),
  ('39fe7795-3294-4e4d-a197-31af5c8c4ae9'::uuid, '10-F', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Trắc nghiệm Xâu

Kết quả của chương trình sau nếu s = “python122112” là gì?
s = input("Nhập xâu kí tự bất kì:")
kq = False
for i in range(len(s)-1):
if s[i] == "2" and s[i+1] == "1":
kq = True
break
print(kq)', '[{"key":"A","text":"True"},{"key":"B","text":"False"},{"key":"C","text":"Vòng lặp vô hạn"},{"key":"D","text":"Chương trình bị lỗi"}]'::jsonb),
  ('e200beb8-6d6d-4fa1-a2b1-b9c3c1d9af56'::uuid, '10-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Trắc nghiệm Xâu

Kết quả của chương trình sau là bao nhiêu?
>>> s = “012345”
>>> s[0] = “6”
>>> print(s[0])', '[{"key":"A","text":"“0”"},{"key":"B","text":"Chương trình bị lỗi"},{"key":"C","text":"“6”"},{"key":"D","text":"“1”"}]'::jsonb),
  ('4059b9ae-624c-40da-a378-99821311835d'::uuid, '10-F', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Trắc nghiệm Xâu

Sau khi thực hiện lệnh sau, biến s sẽ có kết quả là:
s1 =" 2341576"
s2 = ""
for ch in s1:
if int(ch) % 2 == 0:
s2 = s2 + ch
print(s2)', '[{"key":"A","text":"2456"},{"key":"B","text":"2341576"},{"key":"C","text":"3157"},{"key":"D","text":"246"}]'::jsonb),
  ('54f60e7c-8a18-48ca-a913-e3f4fdcda28c'::uuid, '10-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Trắc nghiệm Xâu

Kết quả của chương trình sau là bao nhiêu?
>>> s = “abcdefg”
>>> print(s[2])', '[{"key":"A","text":"‘c’"},{"key":"B","text":"‘a’"},{"key":"C","text":"‘d’"},{"key":"D","text":"‘b’"}]'::jsonb),
  ('22bdc6b5-4ac0-4a51-afae-07845d959538'::uuid, '10-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Trắc nghiệm Xâu

Có bao nhiêu xâu kí tự hợp lệ?
1) “@234abc” 2) “Cẩm Bình” 3) “Lớp 10”
4) python 5) “01010101” 6) 123456', '[{"key":"A","text":"1"},{"key":"B","text":"4"},{"key":"C","text":"3"},{"key":"D","text":"2"}]'::jsonb),
  ('bca46e83-d3b2-491e-a646-9bcd4590c609'::uuid, '10-F', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Trắc nghiệm Xâu

Chương trình sau giải quyết bài toán gì?
s = ""
for i in range(10):
s = s + str(i)
print(s)', '[{"key":"A","text":"In một chuỗi kí tự từ 0 tới 10"},{"key":"B","text":"In một chuỗi kí tự từ 1 đến 9"},{"key":"C","text":"In một chuỗi kí tự từ 0 tới 9"},{"key":"D","text":"In một chuỗi kí tự từ 1 tới 10"}]'::jsonb),
  ('26f98a77-f6f8-4ca7-ae7a-cdb0532300d9'::uuid, '10-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Trắc nghiệm Xâu

Cho xâu s=”ab cd ab cd ab cd ab cd ab cd”. Lệnh s.find(“ab”,4) sẽ trả về giá trị nào sau đây?', '[{"key":"A","text":"4"},{"key":"B","text":"7"},{"key":"C","text":"5"},{"key":"D","text":"6"}]'::jsonb),
  ('ba9316f4-50ab-4562-a406-fdaf67f6ca7a'::uuid, '10-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Trắc nghiệm Xâu

Lệnh "abcdefabcabab".find("b",3) trả lại giá trị gì?', '[{"key":"A","text":"7"},{"key":"B","text":"3"},{"key":"C","text":"8"},{"key":"D","text":"4"}]'::jsonb),
  ('4d3befbc-6e22-431b-a957-5aa87575b0a9'::uuid, '10-F', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Trắc nghiệm Xâu

Cho xâu s= "TRÍ THỨC LÀ SỨC MẠNH", để có kết quả in ra màn hình là: Trí Thức Là Sức Mạnh, thì cần sử dụng lệnh nào sau đây?', '[{"key":"A","text":"print(s.lower())"},{"key":"B","text":"print(s.split())"},{"key":"C","text":"print(s.upper())"},{"key":"D","text":"print(s.title())"}]'::jsonb),
  ('1e8d47e0-2124-46f7-ace0-5738d305baf0'::uuid, '11-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Ôn tập sql ngon ngu truy van co cau truc

SQL có mấy thành phần?', '[{"key":"A","text":"4"},{"key":"B","text":"3"},{"key":"C","text":"2"},{"key":"D","text":"1"}]'::jsonb),
  ('04af4d15-52bb-4a1a-aebf-acd1d83da547'::uuid, '11-F', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Ôn tập sql ngon ngu truy van co cau truc

BOOLEAN có ý nghĩa là?', '[{"key":"A","text":"Số nguyên"},{"key":"B","text":"Kiểu logic có giá trị Đúng (1) hay sai (0)"},{"key":"C","text":"Khóa trong, khóa ngoài"},{"key":"D","text":"Thời gian"}]'::jsonb),
  ('1c90b05f-e3ce-4a4c-a960-6200120c8457'::uuid, '11-F-ICT', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'ict'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Ôn tập sql ngon ngu truy van co cau truc

INNER JOIN là?', '[{"key":"A","text":"câu truy xuất dữ liệu của DML"},{"key":"B","text":"câu truy xuất dữ liệu của DCL"},{"key":"C","text":"câu truy xuất dữ liệu của DDL"},{"key":"D","text":"câu truy vấn dữ liệu của DDL"}]'::jsonb),
  ('ae596b7f-dda0-4ff8-a9a1-6fa09be52ad7'::uuid, '11-F-ICT', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'ict'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Ôn tập sql ngon ngu truy van co cau truc

INNER JOIN có nghĩa là?', '[{"key":"A","text":"Liên kết các bảng theo theo phép toán"},{"key":"B","text":"Liên kết các bảng theo theo điều kiện"},{"key":"C","text":"Kiểm soát các bảng theo điều kiện"},{"key":"D","text":"Kiểm soát các bảng theo yêu cầu"}]'::jsonb),
  ('f70b19e9-0af3-46ba-a821-747e785fa270'::uuid, '11-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Ôn tập sql ngon ngu truy van co cau truc

PRIMARY KEY là?', '[{"key":"A","text":"Khai báo khóa chính"},{"key":"B","text":"Khai báo khóa phụ"},{"key":"C","text":"Đặt làm khóa chính"},{"key":"D","text":"Đặt làm khóa phụ"}]'::jsonb),
  ('08cb6d85-6789-445c-a54e-e40c52c50203'::uuid, '11-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Ôn tập sql ngon ngu truy van co cau truc

FOREIGN KEY … REFERENCES…?', '[{"key":"A","text":"Khai báo khóa trong"},{"key":"B","text":"Khai báo khóa ngoài"},{"key":"C","text":"Ngắt dữ liệu khóa ngoài"},{"key":"D","text":"Ngắt dữ liệu khóa trong"}]'::jsonb),
  ('70e84744-2ff3-4126-a43e-ca54948cc489'::uuid, '11-F', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Ôn tập sql ngon ngu truy van co cau truc

Phép chọn SELECT là phép toán?', '[{"key":"A","text":"Tạo một quan hệ mới từ quan hệ nguồn"},{"key":"B","text":"Tạo một quan hệ mới, thoả mãn một tân từ xác định"},{"key":"C","text":"Tạo một nhóm các phụ thuộc."},{"key":"D","text":"Tạo một quan hệ mới, các bộ được rút ra một cách duy nhất từ quan hệ nguồn"}]'::jsonb),
  ('0923ad18-be29-4566-a42f-2f84e10c1491'::uuid, '11-F-ICT', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'ict'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Ôn tập sql ngon ngu truy van co cau truc

Các phép toán gộp nhóm được sử dụng sau mệnh đề', '[{"key":"A","text":"SELECT"},{"key":"B","text":"WHERE"},{"key":"C","text":"GROUP BY"},{"key":"D","text":"FROM"}]'::jsonb),
  ('f16bd589-4047-4db3-aba0-7a882da32e51'::uuid, '11-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Ôn tập sql ngon ngu truy van co cau truc

Trong SQL, ngôn ngữ định nghĩa dữ liệu bao gồm các chức năng?', '[{"key":"A","text":"Tạo, sửa và xóa cấu trúc quan hệ. Bảo mật và quyền truy nhập."},{"key":"B","text":"Bảo mật và quyền truy nhập."},{"key":"C","text":"Tạo, sửa và xóa cấu trúc quan hệ. Thêm cột, sửa cột và xoá cột"},{"key":"D","text":"Tạo, sửa và xóa các bộ quan hệ. Bảo mật và quyền truy nhập."}]'::jsonb),
  ('69ed1c1c-1333-4052-a4cb-542d6f748eb3'::uuid, '10-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Ôn tập sql ngon ngu truy van co cau truc

SQL có ba thành phần là?', '[{"key":"A","text":"MySQL, DDL, C++"},{"key":"B","text":"Python, DCL, SLQTM"},{"key":"C","text":"DDL, DML, DCL"},{"key":"D","text":"PosGreSQL, C++, C plus"}]'::jsonb),
  ('fc4e5a8f-68fc-470f-a0a7-9f30b7e06038'::uuid, '11-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Ôn tập sql ngon ngu truy van co cau truc

Dạng thu hồi quyền truy nhập', '[{"key":"A","text":"REVOKE <Các thao tác> ON <Quan hệ> FROM <Nhóm người sử dụng>"},{"key":"B","text":"REVOKE <Người sử dụng> ON <Quan hệ> FROM <Các thao tác>"},{"key":"C","text":"REVOKE <Quan hệ> ON <Thuộc tính> FROM <Nhóm người sử dụng>"},{"key":"D","text":"REVOKE SELECT ON <Quan hệ> FROM <Nhóm người sử dụng>"}]'::jsonb),
  ('5e19b27f-86a4-4683-abf3-08ea98378502'::uuid, '11-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Ôn tập sql ngon ngu truy van co cau truc

Dạng cấp quyền truy xuất trong SQL', '[{"key":"A","text":"GRANT ON TO"},{"key":"B","text":"GRANT OUT TO"},{"key":"C","text":"GRANT UP TO"},{"key":"D","text":"GRANT READ ON R"}]'::jsonb),
  ('0df8a24d-8e0b-46e4-adfa-bbe450548bf6'::uuid, '11-F-ICT', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'ict'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Ôn tập sql ngon ngu truy van co cau truc

Mẫu câu truy vấn kiểm soát quyền truy cập là?', '[{"key":"A","text":"HAVING và WHERE"},{"key":"B","text":"FORM và TO"},{"key":"C","text":"JOIN và SELECT"},{"key":"D","text":"GRANT và REVOKE"}]'::jsonb),
  ('b8e0dd27-e75b-4f2c-acd0-d4739b1e3c81'::uuid, '11-F-ICT', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'ict'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Ôn tập sql ngon ngu truy van co cau truc

Mệnh đề GROUP BY ... HAVING', '[{"key":"A","text":"Phân hoạch các bộ của một quan hệ thành các nhóm riêng biệt"},{"key":"B","text":"Áp dụng các phép toán gộp nhóm."},{"key":"C","text":"Phân hoạch các bộ của một quan hệ thành các nhóm riêng biệt và áp dụng các phép toán gộp cho các nhóm."},{"key":"D","text":"Tách các quan hệ thành các quan hệ con, không tổn thất thông tin"}]'::jsonb),
  ('7df6be25-089b-4286-af25-f0f2114bcf28'::uuid, '11-F-ICT', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'ict'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Ôn tập sql ngon ngu truy van co cau truc

Phép chiếu được thực hiện sau mệnh đề nào trong SELECT - FROM - WHERE', '[{"key":"A","text":"FRO"},{"key":"B","text":"SELEC"},{"key":"C","text":"GROUP BY HAVING"},{"key":"D","text":"WHERE"}]'::jsonb),
  ('71aa90ef-10ce-4283-a93a-92ec82da1737'::uuid, '11-F-ICT', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'ict'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Câu hỏi ôn tập phần thực hành khai thác CSDL nộp

Để truy vấn dữ liệu trong sql ta sử dụng?', '[{"key":"A","text":"Mệnh đề ORDER BY"},{"key":"B","text":"Cú pháp câu lệnh SELECT"},{"key":"C","text":"Dùng toán tử BETWEEN...AND"},{"key":"D","text":"Đáp án khác"}]'::jsonb),
  ('f2ad5170-418d-4128-ad61-6c38e2ef5076'::uuid, '11-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Câu hỏi ôn tập phần thực hành khai thác CSDL nộp

Phát biểu nào sau đây là đúng khi truy xuất dữ liệu qua liên kết các bảng?', '[{"key":"A","text":"Chỉ có thể truy xuất dữ liệu từ 2 bảng."},{"key":"B","text":"Truy vấn dữ liệu có thể thực hiện chức năng tổng hợp thông tin từ nhiều bảng và lọc ra danh sách thỏa mãn yêu cầu nào đó."},{"key":"C","text":"Để truy xuất dữ liệu qua liên kết các bảng ta chọn thẻ truy vấn và nhập câu lệnh truy vấn."},{"key":"D","text":"Mệnh đề JOIN chỉ dùng khi truy vấn từ 2 bảng trở lên."}]'::jsonb),
  ('a32778dd-c1de-417b-ab91-ac2170a01623'::uuid, '11-F-ICT', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'ict'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Câu hỏi ôn tập phần thực hành khai thác CSDL nộp

Câu lệnh SQL nào sau đây được dùng để kết hợp dữ liệu từ nhiều bảng?', '[{"key":"A","text":"SELECT ... FROM ... INNER JOIN ..."},{"key":"B","text":"SELECT ... WHERE ..."},{"key":"C","text":"UPDATE ... SET ..."},{"key":"D","text":"DELETE FROM ..."}]'::jsonb),
  ('a6e5d659-3c91-4da0-a890-92ad354d6809'::uuid, '11-F-ICT', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'ict'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Câu hỏi ôn tập phần thực hành khai thác CSDL nộp

Để truy vấn được nhiều hơn hai bảng theo liên kết khóa ngoài, ta dùng cách nào sau đây:', '[{"key":"A","text":"Lặp lại mệnh đề SELECT."},{"key":"B","text":"Lặp lại mệnh đề JOIN."},{"key":"C","text":"Lặp lại mệnh đề ORDER BY."},{"key":"D","text":"Lặp lại mệnh đề WHERE."}]'::jsonb),
  ('10438b64-04e7-46b6-a3ec-6f48677c29a8'::uuid, '11-F-ICT', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'ict'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Câu hỏi ôn tập phần thực hành khai thác CSDL nộp

Để lấy ra danh sách các bản nhạc gồm tenBannhac và tenNhacsi từ 2 bảng bannhac và nhacsi trong phần mềm HeidiSQL, ta chọn thẻ:', '[{"key":"A","text":"Truy vấn"},{"key":"B","text":"Tìm kiếm"},{"key":"C","text":"Chỉnh sửa"},{"key":"D","text":"Tập tin"}]'::jsonb),
  ('a4eaacae-584c-455e-a318-0a2d83737e21'::uuid, '11-F-ICT', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'ict'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Câu hỏi ôn tập phần thực hành khai thác CSDL nộp

Cho cơ sở dữ liệu gồm các bảng sau:
Sách (Mã sách, Tên sách, Mã tác giả, Mã thể loại, Mã NXB, Năm xuất bản)
Tác giả (Mã tác giả, Tên tác giả, website, Ghi chú)
Thể loại (Mã thể loại, Tên thể loại)
Câu lệnh:
SELECT Sách.ten_sach, Thể_loại.ten_thể_loại
FROM sach
INNER JOIN theloai ON Sách.Ma_the_loai = The_loai.Ma_the_loai;
Thực hiện nhiệm vụ gì?', '[{"key":"A","text":"Lấy danh sách tất cả các thông tin của bảng Sách."},{"key":"B","text":"Lấy danh sách tất cả các thông tin của bảng Thể loại."},{"key":"C","text":"Lấy danh sách gồm tên sách và tên thể loại thông qua Mã thể loại."},{"key":"D","text":"Lấy danh sách tất cả các thông tin của bảng Sách và Thể loại."}]'::jsonb),
  ('7f6f01cd-aca4-45a1-a9bf-c3b251fef69b'::uuid, '11-F-ICT', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'ict'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Câu hỏi ôn tập phần thực hành khai thác CSDL nộp

Để truy xuất dữ liệu từ bảng “banthuam” với điều kiện cụ thể trên trường “idbannhac” ta dùng câu lệnh?', '[{"key":"A","text":"SELECT * FROM banthuam;"},{"key":"B","text":"SELECT * FROM banthuam ORDER BY idbannhac ASC;"},{"key":"C","text":"SELECT idbannnhac, idcasi FROM banthuam;"},{"key":"D","text":"SELECT * FROM banthuam WHERE idbannhac = 1; --giả sử giá trị idbannhac cần tìm là 1"}]'::jsonb),
  ('6d6b696b-90a9-4574-a3c4-3153ffcbe26d'::uuid, '11-F-ICT', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'ict'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Câu hỏi ôn tập phần thực hành khai thác CSDL nộp

Để truy xuất dữ liệu từ bảng “quanhuyen” ta dùng câu lệnh?', '[{"key":"A","text":"SELECT * FROM quanhuyen WHERE danso > 100000 – Giả sử giá trị danso cần tìm là lớn hơn 1.000.000 AND dientich < 1000; -- Giả sử giá trị dientich cần tìm là nhỏ hơn 1000"},{"key":"B","text":"SELECT * FROM quanhuyen WHERE idquanhuyen = 1; --Giả sử giá trị idquanhuyen cần tìm là 1"},{"key":"C","text":"SELECT * FROM quanhuyen;"},{"key":"D","text":"SELECT idquanhuyen, tenquanhuyen FROM quanhuyen;"}]'::jsonb),
  ('351eb989-b41b-4b75-a613-7d56f286fb65'::uuid, '11-F-ICT', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'ict'::public.topic_track, '> 📚 **Tài liệu ôn thi:** ÔN TẬP THỰC HÀNH KHAI THÁC CƠ SỞ DỮ LIỆU

Phát biểu nào sau đây KHÔNG đúng khi nói về phần mềm HeidiSQL?', '[{"key":"A","text":"Là phần mềm mã nguồn đóng."},{"key":"B","text":"Giúp kết nối, làm việc với nhiều hệ QTCSDL."},{"key":"C","text":"Có hỗ trợ tiếng Việt."},{"key":"D","text":"Dùng giao diện đồ họa."}]'::jsonb),
  ('447ceda1-abfd-42a0-af88-5d178c9d72a7'::uuid, '11-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** ÔN TẬP THỰC HÀNH KHAI THÁC CƠ SỞ DỮ LIỆU

Trong bảng chitiet, trường MaTinh được khai báo làm khóa nào sau đây là đúng nhất?', '[{"key":"A","text":"khóa ngoài"},{"key":"B","text":"khóa cấm trùng lặp"},{"key":"C","text":"khóa chính"},{"key":"D","text":"khóa phụ"}]'::jsonb),
  ('c54a843c-2463-4d67-abd6-7a5ba90072fc'::uuid, '11-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** ÔN TẬP THỰC HÀNH KHAI THÁC CƠ SỞ DỮ LIỆU

Phát biểu nào sau đây đúng khi nói về mối quan hệ giữa cơ sở dữ liệu và bảng ?', '[{"key":"A","text":"Cơ sở dữ liệu chứa bảng."},{"key":"B","text":"Bảng chứa cơ sở dữ liệu."},{"key":"C","text":"Cơ sở dữ liệu và bảng cùng cấp."},{"key":"D","text":"Cơ sở dữ liệu và bảng không tồn tại đồng thời."}]'::jsonb),
  ('a223702d-58ea-41be-a965-534c50cf039e'::uuid, '11-F-ICT', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'ict'::public.topic_track, '> 📚 **Tài liệu ôn thi:** ÔN TẬP THỰC HÀNH KHAI THÁC CƠ SỞ DỮ LIỆU

Trong HeidiSQL, để tạo bảng, cách thực hiện nào sau đây là đúng?', '[{"key":"A","text":"Nháy chuột phải vào vùng danh sách các CSDL đã có; Chọn thẻ Tạo mới; Chọn Bảng; Nhập tên bảng."},{"key":"B","text":"Nháy chuột phải vào vùng danh sách các CSDL đã có; Chọn thẻ Tạo mới; Chọn Cơ sở dữ liệu; Nhập tên bảng."},{"key":"C","text":"Nháy chuột phải vào vùng danh sách các CSDL đã có; Chọn Bảng; Chọn Tạo mới; Nhập tên bảng."},{"key":"D","text":"Nháy chuột phải vào vùng danh sách các CSDL đã có; Chọn thẻ Tạo mới; Chọn Cơ sở dữ liệu; Nhập tên cơ sở dữ liệu."}]'::jsonb),
  ('e8ecd9e7-96f1-4e87-a2a7-fa2cb89f1431'::uuid, '11-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** ÔN TẬP THỰC HÀNH KHAI THÁC CƠ SỞ DỮ LIỆU

Mỗi bảng có bao nhiêu khóa chính? Hãy chọn phương án đúng.', '[{"key":"A","text":"1"},{"key":"B","text":"2"},{"key":"C","text":"3"},{"key":"D","text":"Nhiều khóa chính"}]'::jsonb),
  ('23b7b28a-06fc-4e46-a146-aa9d9b0f946e'::uuid, '11-F-ICT', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'ict'::public.topic_track, '> 📚 **Tài liệu ôn thi:** ÔN TẬP THỰC HÀNH KHAI THÁC CƠ SỞ DỮ LIỆU

Trong HeidiSQL, để khai báo khoá cấm trùng lặp cho các trường, cách thực hiện nào sau đây là đúng?', '[{"key":"A","text":"Đánh dấu các trường muốn khai báo làm khoá cấm trùng lặp, nháy chuột phải vào vùng đã đánh dấu, chọn Create new index, chọn UNIQUE."},{"key":"B","text":"Đánh dấu các trường muốn khai báo làm khoá cấm trùng lặp, nháy chuột phải vào vùng đã đánh dấu, chọn Create new index, chọn KEY."},{"key":"C","text":"Đánh dấu các trường muốn khai báo làm khoá cấm trùng lặp, nháy chuột phải vào vùng đã đánh dấu, chọn Create new index, chọn PRIMARY."},{"key":"D","text":"Đánh dấu các trường muốn khai báo làm khoá cấm trùng lặp, nháy chuột phải vào vùng đã đánh dấu, chọn Add to index, chọn PRIMARY."}]'::jsonb),
  ('a77a16cf-d9ed-41e5-a6e7-92e5fb0cb87e'::uuid, '11-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** ÔN TẬP THỰC HÀNH KHAI THÁC CƠ SỞ DỮ LIỆU

Các trường là khóa ngoài của bảng là', '[{"key":"A","text":"các trường tham chiếu đến một trường khóa chính của bảng khác."},{"key":"B","text":"các dữ liệu trong một cột liên kết đến một cột bất kì của bảng khác."},{"key":"C","text":"các ô trong bảng liên kết đến một ô của bảng khác."},{"key":"D","text":"tập hợp các trường có trong bảng."}]'::jsonb),
  ('9b7f7649-a011-4502-a911-9e776d0d2421'::uuid, '11-F-ICT', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'ict'::public.topic_track, '> 📚 **Tài liệu ôn thi:** ÔN TẬP THỰC HÀNH KHAI THÁC CƠ SỞ DỮ LIỆU

Trong HeidiSQL, để chọn những dòng dữ liệu tách rời nhau trong bảng, ta', '[{"key":"A","text":"nhấn giữ phím Ctrl và nháy chuột chọn những dòng dữ liệu tách rời."},{"key":"B","text":"nhấn giữ phím Shift và nháy chuột chọn những dòng dữ liệu tách rời."},{"key":"C","text":"nháy chuột chọn những dòng dữ liệu tách rời."},{"key":"D","text":"nhấn Ctrl + A."}]'::jsonb),
  ('4e77d1bc-0ca4-495d-a278-b0c55acb4ec0'::uuid, '11-F-ICT', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'ict'::public.topic_track, '> 📚 **Tài liệu ôn thi:** ÔN TẬP THỰC HÀNH KHAI THÁC CƠ SỞ DỮ LIỆU

Trong HeidiSQL, để chỉnh sửa dữ liệu trong bảng huyen ta', '[{"key":"A","text":"Nháy đúp chuột vào ô dữ liệu cần chỉnh sửa và nhập lại."},{"key":"B","text":"Nháy chuột vào ô dữ liệu cần sửa và nhập lại."},{"key":"C","text":"Chọn Ctrl + Insert."},{"key":"D","text":"Chọn Insert."}]'::jsonb),
  ('964b982b-c62a-42c3-af02-6af51a2d4852'::uuid, '11-F-ICT', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'ict'::public.topic_track, '> 📚 **Tài liệu ôn thi:** ÔN TẬP THỰC HÀNH KHAI THÁC CƠ SỞ DỮ LIỆU

Trong HeidiSQL, để xóa dòng dữ liệu trong bảng chitiet, ta chọn các dòng cần xóa, sau đó thực hiện', '[{"key":"A","text":"nhấn Ctrl + Delete → OK."},{"key":"B","text":"nhấn Delete → OK."},{"key":"C","text":"nhấn Shift + Delete → OK."},{"key":"D","text":"nhấn Alt + Delete → OK."}]'::jsonb),
  ('f151db26-206c-4b9f-a827-297559419dff'::uuid, '11-F-CS', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'cs'::public.topic_track, '> 📚 **Tài liệu ôn thi:** ÔN TẬP THỰC HÀNH KHAI THÁC CƠ SỞ DỮ LIỆU

Để kết quả truy vấn được sắp xếp theo thứ tự giảm dần của một trường. Thực hiện nhập từ khóa nào trong câu truy vấn sau đây là đúng?', '[{"key":"A","text":"DESC."},{"key":"B","text":"ASC."},{"key":"C","text":"LIKE."},{"key":"D","text":"AND."}]'::jsonb),
  ('f54fe55a-ca7b-4f16-a33e-66b211337754'::uuid, '11-F-ICT', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'ict'::public.topic_track, '> 📚 **Tài liệu ôn thi:** ÔN TẬP THỰC HÀNH KHAI THÁC CƠ SỞ DỮ LIỆU

HeidiSQL KHÔNG có chức năng nào trong các chức năng sau?', '[{"key":"A","text":"Lập trình."},{"key":"B","text":"Kết nối và quản lý cơ sở dữ liệu."},{"key":"C","text":"Quản lý bảng dữ liệu."},{"key":"D","text":"Thực thi truy vấn SQL."}]'::jsonb),
  ('b78ed260-35ba-40ff-aade-2b40c5501524'::uuid, '11-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** ÔN TẬP THỰC HÀNH KHAI THÁC CƠ SỞ DỮ LIỆU

Trong bảng phieudiem, trường nào sau đây có thể làm khóa chính?', '[{"key":"A","text":"MaPhieu."},{"key":"B","text":"MaMH."},{"key":"C","text":"Diem."},{"key":"D","text":"MaHS."}]'::jsonb),
  ('0612a510-202c-4baf-ab91-d8ac835fa85f'::uuid, '11-F-ICT', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'ict'::public.topic_track, '> 📚 **Tài liệu ôn thi:** ÔN TẬP THỰC HÀNH KHAI THÁC CƠ SỞ DỮ LIỆU

Thuộc tính AUTO_INCREMENT chỉ được thiết lập cho kiểu dữ liệu nào dưới đây?', '[{"key":"A","text":"INT."},{"key":"B","text":"VARCHAR."},{"key":"C","text":"TIME."},{"key":"D","text":"FLOAT."}]'::jsonb),
  ('c8818c53-a74d-4e4b-aeac-2b757c9153c4'::uuid, '11-F-ICT', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'ict'::public.topic_track, '> 📚 **Tài liệu ôn thi:** ÔN TẬP THỰC HÀNH KHAI THÁC CƠ SỞ DỮ LIỆU

Sử dụng lệnh ORDER BY trong câu truy vấn SQL để', '[{"key":"A","text":"sắp xếp kết quả truy vấn theo thứ tự tăng dần hoặc giảm dần."},{"key":"B","text":"nhóm các kết quả truy vấn theo từng nhóm."},{"key":"C","text":"trả về số lượng các dòng dữ liệu thoả mãn các điều kiện truy vấn."},{"key":"D","text":"in kết quả truy vấn."}]'::jsonb),
  ('175c1f96-06fc-4294-ad9d-53939e7b4a2c'::uuid, '11-F', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** ÔN TẬP THỰC HÀNH KHAI THÁC CƠ SỞ DỮ LIỆU

Câu truy vấn SELECT * FROM monhoc dùng để', '[{"key":"A","text":"lấy ra thông tin tất cả các trường của bảng monhoc."},{"key":"B","text":"lấy ra thông tin một trường bất kì của bảng monhoc."},{"key":"C","text":"xóa các trường của bảng monhoc."},{"key":"D","text":"chọn các trường của bảng monhoc."}]'::jsonb),
  ('b265b95a-5270-47c7-aa71-f6ce1aa73af3'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Bank NHAN TIN 12 GD1

Khái niệm về AI được định nghĩa như thế nào?', '[{"key":"A","text":"Khả năng của con người thực hiện công việc thông minh"},{"key":"B","text":"Khả năng của máy tính thực hiện các công việc không đòi hỏi trí tuệ"},{"key":"C","text":"Khả năng của máy tính làm những công việc mang tính trí tuệ của con người"},{"key":"D","text":"Khả năng của máy tính tự sửa chữa"}]'::jsonb),
  ('b0613bc6-0018-4443-a493-e594ed992356'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Bank NHAN TIN 12 GD1

Loại AI nào được thiết kế để thực hiện một nhiệm vụ cụ thể?', '[{"key":"A","text":"Trí tuệ nhân tạo hẹp"},{"key":"B","text":"Trí tuệ nhân tạo tổng quát"},{"key":"C","text":"Trí tuệ nhân tạo mạnh"},{"key":"D","text":"Trí tuệ nhân tạo yếu"}]'::jsonb),
  ('565734d7-a0f9-4509-aca7-7cc09f746922'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Bank NHAN TIN 12 GD1

Google Dịch sử dụng công nghệ AI để thực hiện nhiệm vụ gì?', '[{"key":"A","text":"Chẩn đoán bệnh"},{"key":"B","text":"Dịch thuật"},{"key":"C","text":"Điều khiển xe hơi"},{"key":"D","text":"Khuyến nghị video"}]'::jsonb),
  ('5bdfbdad-e6d1-4c7a-a5e2-6e0d00462a17'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Bank NHAN TIN 12 GD1

Robot Asimo là ví dụ về ứng dụng của AI trong lĩnh vực nào?', '[{"key":"A","text":"Y học"},{"key":"B","text":"Điều khiển"},{"key":"C","text":"Giáo dục"},{"key":"D","text":"Nông nghiệp"}]'::jsonb),
  ('5f9a1010-13b6-4c77-aa82-b81db25b1c9b'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Bank NHAN TIN 12 GD1

Theo em, hiện tại AI không có khả năng nào sau đây?', '[{"key":"A","text":"Dịch thuật;"},{"key":"B","text":"Phân biệt màu sắc;"},{"key":"C","text":"Làm thơ;"},{"key":"D","text":"Phân biệt mùi vị."}]'::jsonb),
  ('f4965dad-da2f-47b8-ade0-e26620e095a7'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Bank NHAN TIN 12 GD1

Ngoài chức năng kết nối không dây, Access point thường được tích hợp thêm chức năng nào dưới đây?', '[{"key":"A","text":"Mở rộng băng thông"},{"key":"B","text":"Điều chế tín hiệu"},{"key":"C","text":"Giải điều chế tín hiệu"},{"key":"D","text":"Định tuyến"}]'::jsonb),
  ('5de060d3-e6d5-4aac-a485-77fc9ca67fbf'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Bank NHAN TIN 12 GD1

Mạng cục bộ còn được gọi là?', '[{"key":"A","text":"mạng WAN."},{"key":"B","text":"mạng PAN."},{"key":"C","text":"mạng MAN."},{"key":"D","text":"mạng LAN."}]'::jsonb),
  ('004845ad-8a7a-4146-a643-9c4c08cd53ff'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Bank NHAN TIN 12 GD1

Điều nào sau đây là sai?', '[{"key":"A","text":"Switch có thể thay được hub trong mọi trường hợp."},{"key":"B","text":"Switch chỉ có thể thay thế cho hub khi số thiết bị mạng lớn hay tần suất sử dụng mạng cao."},{"key":"C","text":"Trong mạng gia đình có ít thiết bị, không cần dùng switch."},{"key":"D","text":"Hub không thể thay thế cho switch trong mọi trường hợp."}]'::jsonb),
  ('50b06780-5ab2-4b1c-ab6e-ecba65865361'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Bank NHAN TIN 12 GD1

AI có vai trò gì trong lĩnh vực giáo dục?', '[{"key":"A","text":"Thay thế giáo viên"},{"key":"B","text":"Đề xuất nội dung học tập phù hợp và theo dõi kết quả học tập"},{"key":"C","text":"Thiết kế trường học"},{"key":"D","text":"Cung cấp giáo trình miễn phí"}]'::jsonb),
  ('5b332aa7-e18b-489f-af47-da4221cf197e'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Bank NHAN TIN 12 GD1

Sự kết hợp giữa IoT và AI giúp:', '[{"key":"A","text":"Tạo ra thiết bị điện tử thông minh"},{"key":"B","text":"Theo dõi và giám sát môi trường hiệu quả hơn"},{"key":"C","text":"Giảm thiểu chi phí sản xuất"},{"key":"D","text":"Tăng cường hiệu suất làm việc của nhân viên"}]'::jsonb),
  ('9ba1770a-3fcb-456d-a5f1-91ade0322532'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Bank NHAN TIN 12 GD1

Thiết bị nào xác định cổng kết nối giữa thiết bị gửi và thiết bị nhận, sau đó thiết lập tạm thời kênh truyền giữa hai cổng kết nối để truyền dữ liệu và huỷ kết nối sau khi hoàn thành việc truyền?', '[{"key":"A","text":"Switch."},{"key":"B","text":"Router."},{"key":"C","text":"Hub."},{"key":"D","text":"Modem."}]'::jsonb),
  ('91c84c00-c4f8-4ce5-a9c2-d2725edb0339'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Bank NHAN TIN 12 GD1

Việc trao đổi dữ liệu giữa các máy tính trong mạng cục bộ tuân thủ theo giao thức nào?', '[{"key":"A","text":"Giao thức HTTPS."},{"key":"B","text":"Giao thức TCP/IP."},{"key":"C","text":"Giao thức DNS."},{"key":"D","text":"Giao thức Ethernet."}]'::jsonb),
  ('ee7ef2cc-350b-4085-ac8b-0cc932d163d7'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Bank NHAN TIN 12 GD1

Một nông dân muốn tối ưu hóa quy trình chăm sóc cây trồng của mình. Họ nên áp dụng AI như thế nào?', '[{"key":"A","text":"Dùng phân bón hóa học nhiều hơn"},{"key":"B","text":"Sử dụng phần mềm AI để theo dõi điều kiện thời tiết và sức đề kháng của cây trồng"},{"key":"C","text":"Mua thêm máy móc nông nghiệp"},{"key":"D","text":"Tham gia các khóa học truyền thống về nông nghiệp"}]'::jsonb),
  ('4dca8cbf-8ed1-48c4-a407-0fd12b321ebe'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Bank NHAN TIN 12 GD1

Lệnh nào của giao thức ICMP (Internet Control Message Protocol) giúp kiểm tra máy tính có kết nối được với một máy tính hay một thiết bị mạng hay không?', '[{"key":"A","text":"touch."},{"key":"B","text":"mkdir."},{"key":"C","text":"ping."},{"key":"D","text":"tracert."}]'::jsonb),
  ('7398ea18-e613-4e5a-a02e-c0b317d8f5ac'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Bank NHAN TIN 12 GD1

Giao thức mạng nào hỗ trợ lấy địa chỉ MAC theo địa chỉ IP?', '[{"key":"A","text":"DDS."},{"key":"B","text":"ICMP."},{"key":"C","text":"ARP."},{"key":"D","text":"BGP."}]'::jsonb)
) AS v(id, topic_code, question_type, cognitive_level, track, content_md, options)
JOIN public.topics t ON t.code = v.topic_code
ON CONFLICT (id) DO NOTHING;

INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
SELECT v.question_id, v.correct_answer, v.explanation_md
FROM (VALUES
  ('0e9a1108-3e01-4ed3-a053-dd0741299cb9'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Một đoạn câu lệnh thực hiện một việc nào đó được đặt tên.'),
  ('bc10eced-a6d2-42a0-a70d-1bb5780faefa'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Một hàm'),
  ('53bcc5cd-114f-4124-a0c3-9c6694166c7f'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: def tên_hàm (tham số):
Các lệnh mô tả hàm'),
  ('b6e4445b-658c-40f0-ae30-1466d919675e'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Chương trình gọi nó.'),
  ('5dee1665-9c4f-48c5-a5e7-cb8dd65e5bf3'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Các hằng và hàm toán học.'),
  ('2a5e0665-33cc-4f5a-a420-16488d916cb0'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: sqrt()'),
  ('fdeca253-9cf5-4eee-a5fc-2c991bab683f'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Cuối hàm phải kết thúc bằng lệnh End;'),
  ('bd0fd0d4-3e33-4fa5-aba2-4a94723b0521'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: sqrt()'),
  ('0ab9bc4d-6d9c-43ac-ab36-584f73e8641c'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Sau khi đã khai báo hàm'),
  ('613731a6-a71b-4dd0-a29a-8efd845b6f2f'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Tên hàm do người lập trình đặt không cần theo quy tắc.'),
  ('086ef616-117b-48ba-aaa7-bc9742f3e639'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Hàm có thể được tái sử dụng trong chương trình.'),
  ('342edc6b-2c82-4ef8-a1e8-6c28c0bd5d4a'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: def TongTich(a,b):
return a+b; a*b'),
  ('dbe843ce-a109-4d1a-a4ca-b57a1c8da3c6'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Biểu thức logic.'),
  ('6ab7c968-a10b-450c-a3e9-24e5f5170810'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: một dãy số từ 0 đến 100.'),
  ('26b88c1d-7199-41ff-a692-43643e63e455'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: 3'),
  ('7f2b7f08-57cd-4d2f-a6d9-8fb429e26139'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: len(A)'),
  ('65bffb09-2955-4d22-a9a5-8b8d9b881870'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: A.clear()'),
  ('39fe7795-3294-4e4d-a197-31af5c8c4ae9'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: True'),
  ('e200beb8-6d6d-4fa1-a2b1-b9c3c1d9af56'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Chương trình bị lỗi'),
  ('4059b9ae-624c-40da-a378-99821311835d'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: 246'),
  ('54f60e7c-8a18-48ca-a913-e3f4fdcda28c'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: ‘c’'),
  ('22bdc6b5-4ac0-4a51-afae-07845d959538'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: 4'),
  ('bca46e83-d3b2-491e-a646-9bcd4590c609'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: In một chuỗi kí tự từ 0 tới 9'),
  ('26f98a77-f6f8-4ca7-ae7a-cdb0532300d9'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: 6'),
  ('ba9316f4-50ab-4562-a406-fdaf67f6ca7a'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: 7'),
  ('4d3befbc-6e22-431b-a957-5aa87575b0a9'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: print(s.lower())'),
  ('1e8d47e0-2124-46f7-ace0-5738d305baf0'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: 3'),
  ('04af4d15-52bb-4a1a-aebf-acd1d83da547'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Kiểu logic có giá trị Đúng (1) hay sai (0)'),
  ('1c90b05f-e3ce-4a4c-a960-6200120c8457'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: câu truy xuất dữ liệu của DML'),
  ('ae596b7f-dda0-4ff8-a9a1-6fa09be52ad7'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Liên kết các bảng theo theo điều kiện'),
  ('f70b19e9-0af3-46ba-a821-747e785fa270'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Khai báo khóa chính'),
  ('08cb6d85-6789-445c-a54e-e40c52c50203'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Khai báo khóa ngoài'),
  ('70e84744-2ff3-4126-a43e-ca54948cc489'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Tạo một quan hệ mới, các bộ được rút ra một cách duy nhất từ quan hệ nguồn'),
  ('0923ad18-be29-4566-a42f-2f84e10c1491'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: GROUP BY'),
  ('f16bd589-4047-4db3-aba0-7a882da32e51'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Tạo, sửa và xóa cấu trúc quan hệ. Bảo mật và quyền truy nhập.'),
  ('69ed1c1c-1333-4052-a4cb-542d6f748eb3'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: DDL, DML, DCL'),
  ('fc4e5a8f-68fc-470f-a0a7-9f30b7e06038'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: REVOKE <Các thao tác> ON <Quan hệ> FROM <Nhóm người sử dụng>'),
  ('5e19b27f-86a4-4683-abf3-08ea98378502'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: GRANT ON TO'),
  ('0df8a24d-8e0b-46e4-adfa-bbe450548bf6'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: GRANT và REVOKE'),
  ('b8e0dd27-e75b-4f2c-acd0-d4739b1e3c81'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Phân hoạch các bộ của một quan hệ thành các nhóm riêng biệt và áp dụng các phép toán gộp cho các nhóm.'),
  ('7df6be25-089b-4286-af25-f0f2114bcf28'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: WHERE'),
  ('71aa90ef-10ce-4283-a93a-92ec82da1737'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Cú pháp câu lệnh SELECT'),
  ('f2ad5170-418d-4128-ad61-6c38e2ef5076'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Truy vấn dữ liệu có thể thực hiện chức năng tổng hợp thông tin từ nhiều bảng và lọc ra danh sách thỏa mãn yêu cầu nào đó.'),
  ('a32778dd-c1de-417b-ab91-ac2170a01623'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: SELECT ... FROM ... INNER JOIN ...'),
  ('a6e5d659-3c91-4da0-a890-92ad354d6809'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Lặp lại mệnh đề JOIN.'),
  ('10438b64-04e7-46b6-a3ec-6f48677c29a8'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Truy vấn'),
  ('a4eaacae-584c-455e-a318-0a2d83737e21'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Lấy danh sách gồm tên sách và tên thể loại thông qua Mã thể loại.'),
  ('7f6f01cd-aca4-45a1-a9bf-c3b251fef69b'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: SELECT * FROM banthuam WHERE idbannhac = 1; --giả sử giá trị idbannhac cần tìm là 1'),
  ('6d6b696b-90a9-4574-a3c4-3153ffcbe26d'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: SELECT * FROM quanhuyen;'),
  ('351eb989-b41b-4b75-a613-7d56f286fb65'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Là phần mềm mã nguồn đóng.'),
  ('447ceda1-abfd-42a0-af88-5d178c9d72a7'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: khóa ngoài'),
  ('c54a843c-2463-4d67-abd6-7a5ba90072fc'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Cơ sở dữ liệu chứa bảng.'),
  ('a223702d-58ea-41be-a965-534c50cf039e'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Nháy chuột phải vào vùng danh sách các CSDL đã có; Chọn thẻ Tạo mới; Chọn Bảng; Nhập tên bảng.'),
  ('e8ecd9e7-96f1-4e87-a2a7-fa2cb89f1431'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: 1'),
  ('23b7b28a-06fc-4e46-a146-aa9d9b0f946e'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Đánh dấu các trường muốn khai báo làm khoá cấm trùng lặp, nháy chuột phải vào vùng đã đánh dấu, chọn Create new index, chọn UNIQUE.'),
  ('a77a16cf-d9ed-41e5-a6e7-92e5fb0cb87e'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: các trường tham chiếu đến một trường khóa chính của bảng khác.'),
  ('9b7f7649-a011-4502-a911-9e776d0d2421'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: nhấn giữ phím Ctrl và nháy chuột chọn những dòng dữ liệu tách rời.'),
  ('4e77d1bc-0ca4-495d-a278-b0c55acb4ec0'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Nháy đúp chuột vào ô dữ liệu cần chỉnh sửa và nhập lại.'),
  ('964b982b-c62a-42c3-af02-6af51a2d4852'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: nhấn Ctrl + Delete → OK.'),
  ('f151db26-206c-4b9f-a827-297559419dff'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: DESC.'),
  ('f54fe55a-ca7b-4f16-a33e-66b211337754'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Lập trình.'),
  ('b78ed260-35ba-40ff-aade-2b40c5501524'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: MaPhieu.'),
  ('0612a510-202c-4baf-ab91-d8ac835fa85f'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: INT.'),
  ('c8818c53-a74d-4e4b-aeac-2b757c9153c4'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: sắp xếp kết quả truy vấn theo thứ tự tăng dần hoặc giảm dần.'),
  ('175c1f96-06fc-4294-ad9d-53939e7b4a2c'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: lấy ra thông tin tất cả các trường của bảng monhoc.'),
  ('b265b95a-5270-47c7-aa71-f6ce1aa73af3'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Khả năng của máy tính làm những công việc mang tính trí tuệ của con người'),
  ('b0613bc6-0018-4443-a493-e594ed992356'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Trí tuệ nhân tạo hẹp'),
  ('565734d7-a0f9-4509-aca7-7cc09f746922'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Dịch thuật'),
  ('5bdfbdad-e6d1-4c7a-a5e2-6e0d00462a17'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Điều khiển'),
  ('5f9a1010-13b6-4c77-aa82-b81db25b1c9b'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Phân biệt mùi vị.'),
  ('f4965dad-da2f-47b8-ade0-e26620e095a7'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Định tuyến'),
  ('5de060d3-e6d5-4aac-a485-77fc9ca67fbf'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: mạng LAN.'),
  ('004845ad-8a7a-4146-a643-9c4c08cd53ff'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Switch chỉ có thể thay thế cho hub khi số thiết bị mạng lớn hay tần suất sử dụng mạng cao.'),
  ('50b06780-5ab2-4b1c-ab6e-ecba65865361'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Đề xuất nội dung học tập phù hợp và theo dõi kết quả học tập'),
  ('5b332aa7-e18b-489f-af47-da4221cf197e'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Theo dõi và giám sát môi trường hiệu quả hơn'),
  ('9ba1770a-3fcb-456d-a5f1-91ade0322532'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Switch.'),
  ('91c84c00-c4f8-4ce5-a9c2-d2725edb0339'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Giao thức Ethernet.'),
  ('ee7ef2cc-350b-4085-ac8b-0cc932d163d7'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Sử dụng phần mềm AI để theo dõi điều kiện thời tiết và sức đề kháng của cây trồng'),
  ('4dca8cbf-8ed1-48c4-a407-0fd12b321ebe'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: ping.'),
  ('7398ea18-e613-4e5a-a02e-c0b317d8f5ac'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: ICMP.')
) AS v(question_id, correct_answer, explanation_md)
JOIN public.questions q ON q.id = v.question_id
ON CONFLICT (question_id) DO NOTHING;

-- Batch 8 (80 câu)
INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
SELECT v.id, t.id, NULL, v.question_type, v.cognitive_level, v.track, v.content_md, v.options, false, true, false
FROM (VALUES
  ('4153e12f-0187-4200-a4ce-e5952cf10484'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Bank NHAN TIN 12 GD1

Các LAN thường dùng loại cáp mạng nào?', '[{"key":"A","text":"FTP."},{"key":"B","text":"STP."},{"key":"C","text":"ETP."},{"key":"D","text":"UTP."}]'::jsonb),
  ('7ccf282d-01d0-4b67-a004-a1ea63ed237b'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Bank NHAN TIN 12 GD1

Một đoạn phim hoặc một bức ảnh sẽ được ẩn đi nếu chứa nội dung vi phạm vào chính sách của Facebook. Hành động này thể hiện ứng dụng nào của AI?', '[{"key":"A","text":"Nhận diện khuôn mặt"},{"key":"B","text":"Nhận diện người dùng"},{"key":"C","text":"Nhận diện nội dung"},{"key":"D","text":"Nhận diện đối tượng"}]'::jsonb),
  ('0b576590-fa6f-4bff-a840-af3d620375a2'::uuid, '12-A', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Bank NHAN TIN 12 GD1

Nhận định nào sau đây là SAI khi nói về sự ảnh hưởng của AI trong tương lai', '[{"key":"A","text":"AI tăng cường sự tự động hoá trong công việc."},{"key":"B","text":"AI có thể thay thế con người trong một số lĩnh vực."},{"key":"C","text":"AI tạo ra nguy cơ về an ninh mạng và quyền riêng tư."},{"key":"D","text":"AI sẽ luôn an toàn và có lợi cho con người."}]'::jsonb),
  ('c65f8742-018f-4ae1-a7a7-fc3abb90f6ea'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Bài 1, 2 - 12A

Thiết bị nào sau đây được tích hợp trợ lí ảo?', '[{"key":"A","text":"Máy tính cầm tay."},{"key":"B","text":"Điện thoại cảm ứng."},{"key":"C","text":"Chuông báo cháy."},{"key":"D","text":"Máy quét mã vạch."}]'::jsonb),
  ('188d6c7a-d6b8-45aa-ac6f-a400102ee9e3'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Bài 1, 2 - 12A

Phát biểu nào sau đây là phù hợp nhất khi nói về Trợ lí ảo?', '[{"key":"A","text":"Một phần mềm giúp máy tính có thể tự học và giải quyết vấn đề."},{"key":"B","text":"Một công nghệ Al có thể hiểu và thực hiện các yêu cầu bằng ngôn ngữ tự nhiên."},{"key":"C","text":"Một công nghệ Al có thể nhận dạng và hiểu suy nghĩ của con người."},{"key":"D","text":"Một thuật toán thông minh cho phép máy tính tư duy như con người."}]'::jsonb),
  ('811de3c6-a9f7-47e7-a72c-61ee1cc64842'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Bài 1, 2 - 12A

Việc AI có thể tự động điều chỉnh lịch học khi có sự thay đổi đột xuất là ví dụ của khả năng nào dưới đây?', '[{"key":"A","text":"Khả năng học."},{"key":"B","text":"Khả năng giải quyết vấn đề."},{"key":"C","text":"Khả năng nhận thức."},{"key":"D","text":"Khả năng suy luận."}]'::jsonb),
  ('f7de883b-f518-4af7-a30a-fb645e04c6f2'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** bài 1-Làm quen với Trí tuệ nhân tạo

Trợ lí ảo của Samsung là', '[{"key":"A","text":"Siri."},{"key":"B","text":"Cortana."},{"key":"C","text":"Alexa."},{"key":"D","text":"Bixby."}]'::jsonb),
  ('1bb372d4-92a8-4c7a-a088-4da68a5780d5'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** bài 1-Làm quen với Trí tuệ nhân tạo

Robot hình người đầu tiên trên thế giới được tích hợp một loạt ứng dụng AI là', '[{"key":"A","text":"Apollo."},{"key":"B","text":"Valkyrie."},{"key":"C","text":"Asimo."},{"key":"D","text":"Sophia."}]'::jsonb),
  ('4b744f24-3af2-4efb-a51c-49259e9cbaf5'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** bài 1-Làm quen với Trí tuệ nhân tạo

Ropot hình người đầu tiên trên thế giới được tích hợp một loạt ứng dụng AI do hãng nào sản xuất?', '[{"key":"A","text":"Tesla"},{"key":"B","text":"Honda"},{"key":"C","text":"NASA"},{"key":"D","text":"Toshiba"}]'::jsonb),
  ('36ea2a10-ad47-4279-abe3-28ca7942f5aa'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** bài 1-Làm quen với Trí tuệ nhân tạo

Hội thảo nào được coi là điểm mốc ghi nhận sự ra đời của thuật ngữ AI, đánh dấu sự khởi đầu của lĩnh vực AI, thúc đẩy sự phát triển của lĩnh vực này trong các năm tiếp theo?', '[{"key":"A","text":"Hội thảo Hampshire."},{"key":"B","text":"Hội thảo Bletchley."},{"key":"C","text":"Hội thảo Dartmouth."},{"key":"D","text":"Hội thảo Jenesys."}]'::jsonb),
  ('d401c209-7022-4577-ad64-93f26b9cbb78'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** bài 1-Làm quen với Trí tuệ nhân tạo

Hệ thống nào dưới đây không được coi là hệ thống có ứng dụng AI?', '[{"key":"A","text":"Google Translate."},{"key":"B","text":"ChatGPT."},{"key":"C","text":"Dây chuyền lắp ráp tự động."},{"key":"D","text":"Dự báo thời tiết."}]'::jsonb),
  ('471d2e25-ae08-46b4-af1b-4f502c85a954'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** bài 1-Làm quen với Trí tuệ nhân tạo

Máy tính điều khiển xe tự lái như thế nào?', '[{"key":"A","text":"Sử dụng cảm biến lidar và camera để phát hiện và nhận biết xe xung quanh, các chướng ngại vật, biển báo giao thông và người đi bộ trên đường."},{"key":"B","text":"Sử dụng cảm biến radar và siêu âm để phát hiện và nhận biết xe xung quanh, các chướng ngại vật, biển báo giao thông và người đi bộ trên đường."},{"key":"C","text":"Sử dụng cảm biến siêu âm và lidar để phát hiện và nhận biết xe xung quanh, các chướng ngại vật, biển báo giao thông và người đi bộ trên đường."},{"key":"D","text":"Sử dụng cảm biến radar và camera để phát hiện và nhận biết xe xung quanh, các chướng ngại vật, biển báo giao thông và người đi bộ trên đường."}]'::jsonb),
  ('22feec06-9439-4db1-a03f-23a4276cc378'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** bài 1-Làm quen với Trí tuệ nhân tạo

Có thể chia AI thành mấy loại chính theo chức năng?', '[{"key":"A","text":"2."},{"key":"B","text":"3."},{"key":"C","text":"4."},{"key":"D","text":"5."}]'::jsonb),
  ('a447244a-0036-4bb6-a1da-26edeef48698'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** bài 1-Làm quen với Trí tuệ nhân tạo

Phát biểu nào sau đây sai?', '[{"key":"A","text":"Mục tiêu của việc phát triển ứng dụng AI là nhằm xây dựng các phần mềm giúp máy tính có được những năng lực trí tuệ như con người."},{"key":"B","text":"Chương trình máy tính chơi cờ là một ví dụ của trí tuệ nhân tạo mạnh."},{"key":"C","text":"Giữa AI và tự động hoá có sự khác biệt."},{"key":"D","text":"Mọi ứng dụng AI trong thực tế đều cần có sự kết hợp ở các mức độ khác nhau của những đặc trưng trí tuệ."}]'::jsonb),
  ('af883079-8907-4bc2-a9db-6495583e7039'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** bài 1-Làm quen với Trí tuệ nhân tạo

Trợ lí ảo có chức năng nào sau đây?', '[{"key":"A","text":"Tìm kiếm thông tin bằng tiếng nói của người dùng."},{"key":"B","text":"Nhận dạng khuôn mặt."},{"key":"C","text":"Nhận dạng chữ viết tay."},{"key":"D","text":"Kiểm tra lỗi chính tả."}]'::jsonb),
  ('9dc875d9-5c6f-4ec0-a26a-4eaa1f8bcecc'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** bài 1-Làm quen với Trí tuệ nhân tạo

Hệ thống phân tích tài chính thuộc loại trí tuệ nhân tạo nào?', '[{"key":"A","text":"Siêu trí tuệ nhân tạo."},{"key":"B","text":"Trí tuệ nhân tạo tổng quát."},{"key":"C","text":"Trí tuệ nhân tạo hẹp."},{"key":"D","text":"Trí tuệ nhân tạo mạnh."}]'::jsonb),
  ('e8f01563-7943-4b27-ac2e-7972a2a6cc9f'::uuid, '12-A', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** bài 1-Làm quen với Trí tuệ nhân tạo

Phương án nào sau đây không phải là ứng dụng của AI trong lĩnh vực sản xuất?', '[{"key":"A","text":"Điều phối điều trị."},{"key":"B","text":"Quản lí tồn kho và dự báo nhu cầu."},{"key":"C","text":"Kiểm tra chất lượng sản phẩm."},{"key":"D","text":"Tối ưu hoá quá trình lắp ráp."}]'::jsonb),
  ('a4e9e69b-b2f9-4fc9-ae8a-db3eb90734ae'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** bài 1-Làm quen với Trí tuệ nhân tạo

AI có lợi ích như thế nào đối với khoa học và nghiên cứu?', '[{"key":"A","text":"AI có thể tự động chấm điểm bài kiểm tra và phân loại học sinh dựa trên thành tích học tập."},{"key":"B","text":"AI có thể phân tích dữ liệu bệnh lí của bệnh nhân và đề xuất phương pháp điều trị hiệu quả nhất."},{"key":"C","text":"Các hệ thống AI được tích hợp vào dây chuyền sản xuất giúp tăng hiệu suất, giảm sai sót và tiết kiệm chi phí nhờ khả năng làm việc liên tục và không cần nghỉ ngơi."},{"key":"D","text":"AI được sử dụng để dự đoán các kết quả trong các lĩnh vực như thời tiết, tác động của biến đổi khí hậu và địa chất học."}]'::jsonb),
  ('59b5d165-324a-4b72-a9a1-66ee6b7222cd'::uuid, '12-F-CS', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'cs'::public.topic_track, '> 📚 **Tài liệu ôn thi:** bài 1-Làm quen với Trí tuệ nhân tạo

Thị giác máy tính (tiếng Anh: Computer vision), là một lĩnh vực trong khoa học máy tính và trí tuệ nhân tạo (AI) tập trung vào việc phát triển phương pháp và công nghệ để máy tính có khả năng nhận diện, hiểu và xử lý hình ảnh và video một cách tự động. Thị giác máy tính sử dụng các thuật toán và mô hình học máy để phân tích và rút trích thông tin từ dữ liệu hình ảnh, như các đặc trưng, đối tượng, mối quan hệ và bối cảnh. Vậy theo em, thị giác máy tính thực hiện được tác vụ nào sau đây?', '[{"key":"A","text":"Dự báo thời tiết."},{"key":"B","text":"Tăng độ nét và làm mịn ảnh."},{"key":"C","text":"Phân tích hình ảnh y tế."},{"key":"D","text":"Nhận dạng giọng nói."}]'::jsonb),
  ('f157ade8-247a-45ff-a8c0-f8d209ae813e'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** bài 2- Trí tuệ nhân tạo trong khoa học và đời sống

Một thành tựu của xử lí ngôn ngữ tự nhiên và thị giác máy tính là', '[{"key":"A","text":"hệ thống tưới tiêu tự động."},{"key":"B","text":"hệ thống phân tích dữ liệu."},{"key":"C","text":"hệ thống lắp ráp tự động."},{"key":"D","text":"hệ thống nhận dạng hình ảnh và video."}]'::jsonb),
  ('6af2c7bd-b164-4dad-a6e7-90dab410b4eb'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** bài 2- Trí tuệ nhân tạo trong khoa học và đời sống

ChatGPT được phát triển bởi', '[{"key":"A","text":"Apple."},{"key":"B","text":"OpenAI."},{"key":"C","text":"Microsoft."},{"key":"D","text":"Meta."}]'::jsonb),
  ('b7216963-41db-47bc-a6e1-7e2ddee9422a'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** bài 2- Trí tuệ nhân tạo trong khoa học và đời sống

AI có ảnh hưởng như thế nào tới lĩnh vực khoa học xã hội và nhân văn?', '[{"key":"A","text":"Với sự phát triển của AI, đặc biệt là Học máy, nhiều hệ chuyên gia đã có khả năng tự học từ dữ liệu để tự hình thành các luật tri thức dựa trên dữ liệu."},{"key":"B","text":"AI được sử dụng để mô phỏng và mô hình hoá nhiều hiện tượng xã hội vân nhân học."},{"key":"C","text":"AI được sử dụng để cải thiện chất lượng hình ảnh y tế."},{"key":"D","text":"AI giúp tự động hoá nhiều quá trình, từ chế tạo, lắp ráp, kiểm tra chất lượng đến quản lí chuỗi cung ứng."}]'::jsonb),
  ('9f6bb7bb-0075-4163-ab22-6a211ac58ce9'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** bài 2- Trí tuệ nhân tạo trong khoa học và đời sống

Sự kết hợp IoT và AI (AIoT) giúp ích cho các nhà khoa học như thế nào?', '[{"key":"A","text":"Hỗ trợ quyết định đầu tư, phát hiện và ngăn chặn gian lận, nâng cao trải nghiệm khách hàng trong lĩnh vực tài chính, ngân hàng."},{"key":"B","text":"Cải thiện hiệu suất, hiệu quả của các lĩnh vực sản xuất."},{"key":"C","text":"Giúp giám sát môi trường tự nhiên và theo dõi tình hình biến đổi khí hậu."},{"key":"D","text":"Phát triển các nền tảng học trực tuyến thông minh."}]'::jsonb),
  ('51517416-3f45-4ede-a3f7-34567adb36ae'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** bài 2- Trí tuệ nhân tạo trong khoa học và đời sống

Em hãy tìm hiểu trên Internet và cho biết phương án nào sau đây là tên của một ứng dụng AI có khả năng sáng tạo các tác phẩm âm nhạc?', '[{"key":"A","text":"Beatoven."},{"key":"B","text":"DALL-E."},{"key":"C","text":"Playment."},{"key":"D","text":"PaleBlue."}]'::jsonb),
  ('eef48799-5c45-4311-ae03-b80d351b7447'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** bài 2- Trí tuệ nhân tạo trong khoa học và đời sống

Em hãy tìm hiểu trên Internet và cho biết phương án nào sau đây là tên của một ứng dụng AI giúp xây dựng trải nghiệm giao tiếp tự nhiên?', '[{"key":"A","text":"TensorFlow."},{"key":"B","text":"Dialogflow."},{"key":"C","text":"Rainbird."},{"key":"D","text":"Origami."}]'::jsonb),
  ('a5d2ff3d-05c1-4e6a-a868-d05e558fca83'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** bài 2- Trí tuệ nhân tạo trong khoa học và đời sống

Em hãy tìm hiểu trên Internet và cho biết phương án nào sau đây là tên của một phần mềm AI giúp tạo hình ảnh dựa trên các miêu tả văn bản hoặc lời nói?', '[{"key":"A","text":"Codex."},{"key":"B","text":"Midjourney."},{"key":"C","text":"Whisper."},{"key":"D","text":"Rytr."}]'::jsonb),
  ('0159ffc5-3570-45c2-a8f8-61382c6856f1'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** BỘ CÂU HỎI ÔN TẬP MÔN TIN HỌC 12 - Bùi Thị Hồng Thu

Trí tuệ nhân tạo (AI) là gì?', '[{"key":"A","text":"Một loại phần mềm hỗ trợ người dùng."},{"key":"B","text":"Là khả năng của máy tính có thể làm được những việc mang tính trí tuệ con người."},{"key":"C","text":"Một thiết bị phần cứng dành riêng cho các tác vụ tính toán."},{"key":"D","text":"Một ngôn ngữ lập trình mới."}]'::jsonb),
  ('d26b7755-5da4-4de5-aefa-206d80e92b2b'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** BỘ CÂU HỎI ÔN TẬP MÔN TIN HỌC 12 - Bùi Thị Hồng Thu

Phát biểu nào đúng về khái niệm AI?', '[{"key":"A","text":"Là trí tuệ do con người lập trình tạo nên với mục tiêu giúp máy tính có thể tự động hoá các hành vi một cách thông minh như con người."},{"key":"B","text":"Là trí tuệ do con người lập trình tạo nên với mục tiêu giúp máy tính có thể thực hiện được các hành vi giống như con người một cách nhanh nhất."},{"key":"C","text":"Là trí tuệ do con người lập trình tạo nên với mục tiêu giúp máy tính có thể tự động hoá các hành vi tương tự như hành vi của con người."},{"key":"D","text":"Là trí tuệ do con người lập trình tạo nên với mục tiêu giúp máy tính có thể thực hiện được thật nhiều công việc trong cùng một thời điểm."}]'::jsonb),
  ('22f48ace-bc95-48ab-aa47-fcba0c17b166'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** BỘ CÂU HỎI ÔN TẬP MÔN TIN HỌC 12 - Bùi Thị Hồng Thu

Mục tiêu chính của việc phát triển các ứng dụng trí tuệ nhân tạo (AI) là gì?', '[{"key":"A","text":"Tạo ra các phần mềm có khả năng tự sửa lỗi mà không cần sự can thiệp của con người."},{"key":"B","text":"Phát triển các hệ thống có thể tự học, tự cải thiện và thực hiện các nhiệm vụ thông minh một cách tự động, từ đó tăng cường hiệu suất và giảm bớt gánh nặng công việc cho con người."},{"key":"C","text":"Giảm chi phí phần cứng và phần mềm cho các hệ thống máy tính."},{"key":"D","text":"Tạo ra các sản phẩm công nghệ có thể thay thế hoàn toàn con người trong tất cả các lĩnh vực."}]'::jsonb),
  ('6b264c2c-f855-4e9f-aaab-b1598954cc0f'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** BỘ CÂU HỎI ÔN TẬP MÔN TIN HỌC 12 - Bùi Thị Hồng Thu

“Turing test” là gì?', '[{"key":"A","text":"Bài kiểm tra tốc độ xử lí dữ liệu của máy tính"},{"key":"B","text":"Bài kiểm tra tốc độ tính toán của máy tính"},{"key":"C","text":"Bài kiểm tra khả năng học của máy tính"},{"key":"D","text":"Bài kiểm tra trí tuệ của máy tính"}]'::jsonb),
  ('e1002f60-9f94-46f9-aebf-36020b170f7a'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** BỘ CÂU HỎI ÔN TẬP MÔN TIN HỌC 12 - Bùi Thị Hồng Thu

AI được phân loại thành những nhóm chính nào?', '[{"key":"A","text":"AI mạnh và AI yếu"},{"key":"B","text":"AI nhanh và AI chậm"},{"key":"C","text":"AI cố định và AI linh hoạt"},{"key":"D","text":"AI công nghiệp và AI y tế"}]'::jsonb),
  ('ea642642-a8b3-4180-ae21-099a0a96890d'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** BỘ CÂU HỎI ÔN TẬP MÔN TIN HỌC 12 - Bùi Thị Hồng Thu

AI mạnh được hiểu là gì?', '[{"key":"A","text":"AI chỉ có thể thực hiện các nhiệm vụ đã được lập trình trước"},{"key":"B","text":"AI có khả năng tự học và tư duy độc lập giống con người"},{"key":"C","text":"AI không cần cập nhật dữ liệu để hoạt động hiệu quả"},{"key":"D","text":"AI có thể phân tích dữ liệu phức tạp"}]'::jsonb),
  ('4677fc6b-0082-408c-ac40-7d2f3215b10f'::uuid, '12-A', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** BỘ CÂU HỎI ÔN TẬP MÔN TIN HỌC 12 - Bùi Thị Hồng Thu

Ứng dụng nào sau đây không phải là ví dụ của AI hẹp?', '[{"key":"A","text":"Chương trình chơi cờ AlphaGo"},{"key":"B","text":"Máy chấm công bằng nhận diện khuôn mặt"},{"key":"C","text":"Quản lí điểm của học sinh bằng sổ điểm điện tử"},{"key":"D","text":"Hệ chuyên gia MYCIN tư vấn trong lĩnh vực y tế"}]'::jsonb),
  ('4c7e43c7-ca6f-4266-aaec-0240da0e262f'::uuid, '12-F-CS', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'cs'::public.topic_track, '> 📚 **Tài liệu ôn thi:** BỘ CÂU HỎI ÔN TẬP MÔN TIN HỌC 12 - Bùi Thị Hồng Thu

Khái niệm “machine learning” (học máy) trong trí tuệ nhân tạo đề cập đến:', '[{"key":"A","text":"Việc máy tính thực hiện các nhiệm vụ theo cách cố định, không thay đổi."},{"key":"B","text":"Việc máy tính học hỏi từ dữ liệu và cải thiện hiệu suất theo thời gian."},{"key":"C","text":"Việc máy tính sử dụng phần mềm diệt virus để bảo vệ hệ thống."},{"key":"D","text":"Việc máy tính thực hiện các phép toán số học cơ bản."}]'::jsonb),
  ('2b357a31-2fdd-4010-adf3-6f556fd27562'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** BỘ CÂU HỎI ÔN TẬP MÔN TIN HỌC 12 - Bùi Thị Hồng Thu

ChatGPT là một ứng dụng AI thuộc lĩnh vực nào sau đây?', '[{"key":"A","text":"Học máy"},{"key":"B","text":"Xử lí ngôn ngữ tự nhiên"},{"key":"C","text":"Thị giác máy tính"},{"key":"D","text":"AI tạo sinh"}]'::jsonb),
  ('45e4f24b-e829-4362-ac3f-67d3a2cfe2db'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** BỘ CÂU HỎI ÔN TẬP MÔN TIN HỌC 12 - Bùi Thị Hồng Thu

Thị giác máy tính góp phần phát triển các hệ thống AI để ứng dụng trong việc nào sau đây?', '[{"key":"A","text":"Sáng tác nhạc"},{"key":"B","text":"Vẽ tranh theo mô tả"},{"key":"C","text":"Điều khiển phương tiện tự lái"},{"key":"D","text":"Sửa lỗi lập trình"}]'::jsonb),
  ('9a7f1abc-8688-4643-a214-c2b25a6c1556'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** BỘ CÂU HỎI ÔN TẬP MÔN TIN HỌC 12 - Bùi Thị Hồng Thu

Lĩnh vực xử lý ngôn ngữ tự nhiên được ứng dụng như thế nào trong hệ thống trợ lý ảo như Siri hay Google Assistant?', '[{"key":"A","text":"Chuyển đổi giọng nói thành văn bản để tìm kiếm thông tin"},{"key":"B","text":"Phân tích cảm xúc của người dùng để đưa ra phản hồi cảm xúc"},{"key":"C","text":"Tự động dịch văn bản từ ngôn ngữ này sang ngôn ngữ khác mà không cần internet"},{"key":"D","text":"Lưu trữ dữ liệu cuộc gọi và tin nhắn"}]'::jsonb),
  ('ba9ecc68-3aa6-4375-a115-aaa1cffc347d'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** BỘ CÂU HỎI ÔN TẬP MÔN TIN HỌC 12 - Bùi Thị Hồng Thu

Đặc trưng nào của AI được thể hiện từ lĩnh vực nghiên cứu về xử lí ngôn ngữ tự nhiên? Hãy chọn đáp án đúng nhất.', '[{"key":"A","text":"Khả năng học."},{"key":"B","text":"Khả năng hiểu hiểu ngôn ngữ."},{"key":"C","text":"Khả năng suy luận."},{"key":"D","text":"Khả năng giải quyết vấn đề."}]'::jsonb),
  ('6834ab6d-5da1-4cf6-a99d-6c08d3a42821'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** BỘ CÂU HỎI ÔN TẬP MÔN TIN HỌC 12 - Bùi Thị Hồng Thu

Sản phẩm người máy nào của công ty AILife ở Mỹ có khả năng nghe và nhìn, nhận biết môi trường xung quanh, hiểu ngôn ngữ tự nhiên và có khả năng học?', '[{"key":"A","text":"Grace"},{"key":"B","text":"Xoxe"},{"key":"C","text":"Asimo"},{"key":"D","text":"Sophia"}]'::jsonb),
  ('cc4bc2a4-f169-4290-a8b1-8782d2afeb47'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** BỘ CÂU HỎI ÔN TẬP MÔN TIN HỌC 12 - Bùi Thị Hồng Thu

Phương án nào sau đây là ví dụ về AI tạo sinh trong sáng tác nhạc?', '[{"key":"A","text":"DALL-E"},{"key":"B","text":"Mubert"},{"key":"C","text":"ChatGPT"},{"key":"D","text":"Midjourney"}]'::jsonb),
  ('938a0bc3-6a85-41f8-a7e7-97c35a6c67bf'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** BỘ CÂU HỎI ÔN TẬP MÔN TIN HỌC 12 - Bùi Thị Hồng Thu

AI đã giúp ích như thế nào trong lĩnh vực chăm sóc khách hàng?', '[{"key":"A","text":"Thực hiện cuộc gọi tự động để mời khách hàng."},{"key":"B","text":"Tạo ra các chatbot hỗ trợ khách hàng trực tuyến 24/7."},{"key":"C","text":"Quản lý dữ liệu khách hàng một cách tự động."},{"key":"D","text":"Tự động phân loại khách hàng theo nhu cầu mua sắm."}]'::jsonb),
  ('7edb44d9-6b20-4ed0-a9ec-2276018560c5'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** BỘ CÂU HỎI ÔN TẬP MÔN TIN HỌC 12 - Bùi Thị Hồng Thu

Trong lĩnh vực y tế, thành tựu nào sau đây dựa trên sự phát triển của AI?', '[{"key":"A","text":"Đặt lịch khám với chuyên gia bằng cách sử dụng ứng dụng của bệnh viện trên điện thoại di động."},{"key":"B","text":"Tra cứu hồ sơ điện tử của bệnh nhân bằng số căn cước công dân."},{"key":"C","text":"Thanh toán viện phí bằng hình thức chuyển khoản."},{"key":"D","text":"Phần mềm hỗ trợ phân tích hình ảnh X-quang để phát hiện bất thường."}]'::jsonb),
  ('5e979744-41a3-44f8-a5d9-93383f693f4c'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** BỘ CÂU HỎI ÔN TẬP MÔN TIN HỌC 12 - Bùi Thị Hồng Thu

Lĩnh vực sản xuất nào sau đây có ứng dụng thành tựu của AI?', '[{"key":"A","text":"Sản xuất người máy thông minh."},{"key":"B","text":"Sản xuất tủ lạnh, ti vi tiết kiệm điện."},{"key":"C","text":"Sản xuất ô tô chạy bằng điện."},{"key":"D","text":"Sản xuất túi có thể phân huỷ sinh học."}]'::jsonb),
  ('25ef173f-9e2f-41f0-af4e-5e309fc62425'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** BỘ CÂU HỎI ÔN TẬP MÔN TIN HỌC 12 - Bùi Thị Hồng Thu

Trong lĩnh vực điều khiển tự động, thiết bị nào sau đây không có ứng dụng AI?', '[{"key":"A","text":"Robot thực hiện nhiệm vụ lắp ráp ô tô trong dây chuyền sản xuất."},{"key":"B","text":"Đèn chiếu sáng có cảm ứng tự bật/tắt"},{"key":"C","text":"Xe ô tô tự lái"},{"key":"D","text":"Máy bay giao hàng không người lái"}]'::jsonb),
  ('1003e2df-d458-4c7a-a8be-5d018e94d564'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** BỘ CÂU HỎI ÔN TẬP MÔN TIN HỌC 12 - Bùi Thị Hồng Thu

Phần mềm nào dưới đây là trợ lí ảo của công ty Apple?', '[{"key":"A","text":"Google Assistant"},{"key":"B","text":"Alexa"},{"key":"C","text":"Bixby"},{"key":"D","text":"Siri"}]'::jsonb),
  ('542ed865-2d91-4625-a9e4-45de42afd2c2'::uuid, '12-A', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** BỘ CÂU HỎI ÔN TẬP MÔN TIN HỌC 12 - Bùi Thị Hồng Thu

Phát biểu nào sau đây không phải là một cảnh báo về ứng dụng AI?', '[{"key":"A","text":"Có nhiều sản phẩm được trang bị tính năng thông minh."},{"key":"B","text":"Xuất hiện các hình ảnh, âm thanh, video giả mạo."},{"key":"C","text":"Một số công việc có thể bị thay thế bởi các robot tự động."},{"key":"D","text":"Dữ liệu cá nhân có thể bị thu thập và lạm dụng để làm việc xấu."}]'::jsonb),
  ('b86e5aca-a3ae-4446-a229-719165cf02d5'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** BỘ CÂU HỎI ÔN TẬP MÔN TIN HỌC 12 - Bùi Thị Hồng Thu

Công việc có tính chất như thế nào thì ứng dụng AI sẽ lấy mất việc làm của con người?', '[{"key":"A","text":"Cần sự sáng tạo và trí tưởng tượng."},{"key":"B","text":"Đòi hỏi sự đồng cảm và thấu hiểu."},{"key":"C","text":"Lặp lại một vài thao tác đơn giản."},{"key":"D","text":"Đòi hỏi kĩ năng vận động tinh tế."}]'::jsonb),
  ('e30fc164-e333-4641-a3cc-3b445f85d9d9'::uuid, '12-A', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** BỘ CÂU HỎI ÔN TẬP MÔN TIN HỌC 12 - Bùi Thị Hồng Thu

Tình huống nào sau đây không phải là nguy cơ của ứng dụng AI đối với quyền riêng tư của con người?', '[{"key":"A","text":"Hệ thống camera công cộng có khả năng nhận diện khuôn mặt để giám sát và theo dõi hành động của công dân."},{"key":"B","text":"Dữ liệu cá nhân của người dùng mạng xã hội được thu thập và phân tích để tìm các thông tin riêng tư."},{"key":"C","text":"Tích hợp thông tin cá nhân khác vào thẻ căn cước công dân có gắn chip."},{"key":"D","text":"Phân tích lịch sử của người dùng để dự đoán hành vi."}]'::jsonb),
  ('05ed1051-bbbe-402a-a9eb-9bd04d63a578'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** BỘ CÂU HỎI ÔN TẬP MÔN TIN HỌC 12 - Bùi Thị Hồng Thu

Thuật ngữ “deepfake” dùng để nói về hành vi nào sau đây?', '[{"key":"A","text":"Tạo ra các hình ảnh, âm thanh,… giả mạo"},{"key":"B","text":"Phát hiện ra các hình ảnh, âm thanh,… giả mạo"},{"key":"C","text":"Tạo ra các thông tin không có thật trên mạng"},{"key":"D","text":"Phát hiện ra các thông tin giả mạo trên mạng"}]'::jsonb),
  ('cccf45a8-38a4-49b6-abef-8e234a4f2c8e'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** BỘ CÂU HỎI ÔN TẬP MÔN TIN HỌC 12 - Bùi Thị Hồng Thu

Mạng máy tính là gì?', '[{"key":"A","text":"Là hệ thống các máy tính được kết nối với nhau để truyền dữ liệu và trao đổi thông tin."},{"key":"B","text":"Là hệ thống các thiết bị số được kết nối với nhau để truyền dữ liệu và trao đổi thông tin."},{"key":"C","text":"Là hệ thống bao gồm nhiều máy tính hoạt động độc lập."},{"key":"D","text":"Là hệ thống các thiết bị số được đặt cạnh nhau để truyền dữ liệu và trao đổi thông tin."}]'::jsonb),
  ('132fe068-de13-4981-ac13-d8618f67bc7a'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** BỘ CÂU HỎI ÔN TẬP MÔN TIN HỌC 12 - Bùi Thị Hồng Thu

Các thiết bị số trong mạng máy tính bao gồm những thiết bị nào?', '[{"key":"A","text":"Thiết bị mạng và máy tính"},{"key":"B","text":"Thiết bị mạng và thiết bị đầu cuối"},{"key":"C","text":"Thiết bị mạng và điện thoại di động, máy tính bảng"},{"key":"D","text":"Thiết bị mạng và modem"}]'::jsonb),
  ('93f0d5c1-d842-4bbe-abb5-163a0ef2cb83'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** BỘ CÂU HỎI ÔN TẬP MÔN TIN HỌC 12 - Bùi Thị Hồng Thu

Các thiết bị số trong mạng máy tính có thể kết nối với nhau thông qua những cách nào?', '[{"key":"A","text":"Dây cáp mạng và sóng siêu âm"},{"key":"B","text":"Dây cáp quang và sóng vô tuyến"},{"key":"C","text":"Dây cáp mạng và sóng vô tuyến"},{"key":"D","text":"Dây cáp quang và sóng điện từ"}]'::jsonb),
  ('5568eca6-a231-43d6-a58f-d79c42d044e9'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** BỘ CÂU HỎI ÔN TẬP MÔN TIN HỌC 12 - Bùi Thị Hồng Thu

Trong mạng máy tính, những thiết bị sau được gọi chung là gì?
Máy tính cá nhân, điện thoại thông minh, máy tính bảng, máy in, ti vi thông minh, camera, cảm biến nhiệt độ.', '[{"key":"A","text":"Thiết bị kết nối mạng"},{"key":"B","text":"Thiết bị mạng"},{"key":"C","text":"Thiết bị đầu cuối"},{"key":"D","text":"Thiết bị số thông minh"}]'::jsonb),
  ('47dcdaf9-c969-4133-a184-df74031f1f0e'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** BỘ CÂU HỎI ÔN TẬP MÔN TIN HỌC 12 - Bùi Thị Hồng Thu

NIC – Network Interface Card là gì?', '[{"key":"A","text":"Bộ giao tiếp mạng"},{"key":"B","text":"Bộ giao tiếp mạng không dây"},{"key":"C","text":"Bộ giao tiếp mạng có dây"},{"key":"D","text":"Bộ chuyển mạch"}]'::jsonb),
  ('c674ec43-f7b1-46b5-ac5e-562b8091fc4e'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** BỘ CÂU HỎI ÔN TẬP MÔN TIN HỌC 12 - Bùi Thị Hồng Thu

Bộ giao tiếp mạng được dùng để làm gì?', '[{"key":"A","text":"Bảo mật thông tin trong mạng máy tính"},{"key":"B","text":"Giúp máy tính đọc hiểu được các thông tin từ mạng Internet"},{"key":"C","text":"Xác định đường đi cho các gói tin trong mạng"},{"key":"D","text":"Truyền và nhận dữ liệu qua cáp mạng hoặc sóng vô tuyến"}]'::jsonb),
  ('6dcca5b4-d57a-4ffd-a568-6b5563d6071d'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** BỘ CÂU HỎI ÔN TẬP MÔN TIN HỌC 12 - Bùi Thị Hồng Thu

Địa chỉ MAC là gì?', '[{"key":"A","text":"Là địa chỉ vật lí duy nhất được gán cho mỗi bộ giao tiếp mạng trong các thiết bị số"},{"key":"B","text":"Là địa chỉ dùng để truy cập vào mạng Internet"},{"key":"C","text":"Là địa chỉ của máy tính khi tham gia vào mạng"},{"key":"D","text":"Là địa chỉ dùng để xác định người dùng máy tính trong mạng"}]'::jsonb),
  ('474a81b6-a3b7-4999-addc-3abe834a93e3'::uuid, '12-B', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** BỘ CÂU HỎI ÔN TẬP MÔN TIN HỌC 12 - Bùi Thị Hồng Thu

Tại sao cần có địa chỉ MAC (Media Access Control)?', '[{"key":"A","text":"Để biết được loại thiết bị nào đang tham gia vào mạng"},{"key":"B","text":"Để xác định được vị trí người dung máy tính trong mạng"},{"key":"C","text":"Để đảm bảo tính duy nhất và định danh mỗi thiết bị trong mạng máy tính"},{"key":"D","text":"Để xác định được vị trí máy tính trong mạng"}]'::jsonb),
  ('e8a1e8d8-eb05-4328-a998-21c761c0f8fc'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** BỘ CÂU HỎI ÔN TẬP MÔN TIN HỌC 12 - Bùi Thị Hồng Thu

Cấu trúc của địa chỉ MAC được biểu diễn như thế nào?', '[{"key":"A","text":"Biểu diễn bằng 6 cặp số khác nhau tương đương với 12 kí tự trong hệ thập phân"},{"key":"B","text":"Biểu diễn bằng 6 cặp số khác nhau tương đương với 12 kí tự trong hệ thập lục phân"},{"key":"C","text":"Biểu diễn bằng 12 cặp số khác nhau tương đương với 24 kí tự trong hệ thập lục phân"},{"key":"D","text":"Biểu diễn bằng 12 cặp số khác nhau tương đương với 24 kí tự trong hệ thập phân"}]'::jsonb),
  ('3999989a-79e3-48ee-a608-3339dc0a69bd'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Câu hỏi TN -CHỦ ĐỀ A

AI không có đặc trưng nào sau đây?', '[{"key":"A","text":"Khả năng hiểu ngôn ngữ."},{"key":"B","text":"Khả năng nhận thức được môi trường xung quanh."},{"key":"C","text":"Khả năng rút kinh nghiệm từ những sai lầm."},{"key":"D","text":"Khả năng giải quyết vấn đề."}]'::jsonb),
  ('fa85a8a0-b7a6-49c3-a3e2-b3644d4a0e4c'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Câu hỏi TN -CHỦ ĐỀ A

Chức năng tìm kiếm trên Google bằng hình ảnh thuộc loại AI nào?', '[{"key":"A","text":"AI mạnh."},{"key":"B","text":"AI rộng."},{"key":"C","text":"Siêu AI."},{"key":"D","text":"AI hẹp."}]'::jsonb),
  ('9fe2c0b0-f71d-4aa0-aed1-e9840fbd88f0'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Câu hỏi TN -CHỦ ĐỀ A

AI có lợi ích như thế nào đối với sản xuất nông nghiệp?', '[{"key":"A","text":"Các ứng dụng định vị GPS sử dụng AI để đề xuất lựa chọn đường đi tối ưu, cung cấp hướng dẫn lái xe dựa trên tình hình giao thông thời gian thực."},{"key":"B","text":"Hệ thống AI có khả năng chẩn đoán các bệnh dựa trên hình ảnh y khoa như chụp X-quang, MRI hay CT scan."},{"key":"C","text":"AI có thể dự đoán thời tiết và tác động của nó đối với cây trồng."},{"key":"D","text":"AI có thể phân tích kiểu học tập và sở thích của học sinh để đề xuất các nội dung giảng dạy phù hợp."}]'::jsonb),
  ('0c26b538-b831-4b1e-a045-643363ed877a'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Câu hỏi TN -CHỦ ĐỀ A

Công nghệ nào giúp UAV tránh va chạm, xác định vị trí, theo dõi mục tiêu hay phân tích và ghi lại thông tin trên mặt đất?', '[{"key":"A","text":"Cảm biến gắn trên thiết bị bay."},{"key":"B","text":"Công nghệ thị giác máy tính."},{"key":"C","text":"Kết hợp dữ liệu từ cảm biến và công nghệ thị giác máy tính."},{"key":"D","text":"Trí tuệ nhân tạo (AI)."}]'::jsonb),
  ('a8ffc77c-b6ec-496d-a51e-8fa67a659a8a'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Câu hỏi TN -CHỦ ĐỀ A

Công ty nào đã tạo ra hệ thống dạy học ngoại ngữ sử dụng chatbot?', '[{"key":"A","text":"Google"},{"key":"B","text":"Microsoft"},{"key":"C","text":"Duolingo"},{"key":"D","text":"Facebook"}]'::jsonb),
  ('1cf19b5a-2d40-42af-a5a8-d42bf841bdf7'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Câu hỏi TN -CHỦ ĐỀ A

Khoa học người máy là lĩnh vực nghiên cứu về:', '[{"key":"A","text":"thiết kế và chế tạo máy móc công nghiệp."},{"key":"B","text":"thiết kế, chế tạo, vận hành và sử dụng robot."},{"key":"C","text":"lập trình và điều khiển các thiết bị điện tử."},{"key":"D","text":"phát triển trí tuệ nhân tạo cho máy móc."}]'::jsonb),
  ('3534d28d-9d4d-4918-a047-f9d73347d37c'::uuid, '12-A', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Câu hỏi TN -CHỦ ĐỀ A

Tác động tiêu cực nào sau đây KHÔNG PHẢI là do AI gây ra?', '[{"key":"A","text":"Áp lực mất việc làm đối với con người."},{"key":"B","text":"Xuất hiện các hình thức lừa đảo thông qua mạng xã hội."},{"key":"C","text":"Vi phạm quyền riêng tư cá nhân."},{"key":"D","text":"Giảm hiệu quả làm việc của con người."}]'::jsonb),
  ('dfa3caa4-3f1d-4f12-aa14-63f2c3729009'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Câu hỏi TN -CHỦ ĐỀ A

AI đóng vai trò gì trong việc ứng dụng UAV?', '[{"key":"A","text":"Giúp UAV bay tự động theo lộ trình được lập trình sẵn."},{"key":"B","text":"Xử lý dữ liệu thu thập từ cảm biến và camera để đưa ra quyết định điều khiển."},{"key":"C","text":"Cho phép UAV học hỏi và thích nghi với môi trường xung quanh."},{"key":"D","text":"Cả B và C đều đúng."}]'::jsonb),
  ('ffd04d17-1240-4c05-a1b6-2e9d2019b065'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Câu hỏi TN -CHỦ ĐỀ A

Lĩnh vực nào sau đây KHÔNG sử dụng UAV ứng dụng AI?', '[{"key":"A","text":"Chuyển phát hàng tiêu dùng."},{"key":"B","text":"Tự động giám sát an ninh."},{"key":"C","text":"Hoạt động quân sự."},{"key":"D","text":"Sản xuất công nghiệp."}]'::jsonb),
  ('febf8f6b-0146-4da9-a2e1-37a0ce1b848d'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Câu hỏi TN -CHỦ ĐỀ A

AI CHƯA được ứng dụng trong lĩnh vực nào sau đây?', '[{"key":"A","text":"Nông nghiệp"},{"key":"B","text":"Giao thông vận tải"},{"key":"C","text":"Sản xuất công nghiệp"},{"key":"D","text":"Dịch vụ công chứng"}]'::jsonb),
  ('bf1c1f6e-d000-4776-aee7-ac5ba4fcb825'::uuid, '12-A', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Câu hỏi TN -CHỦ ĐỀ A

Khả năng nào sau đây không phải là lợi ích của việc sử dụng robot?', '[{"key":"A","text":"Tăng năng suất lao động"},{"key":"B","text":"Làm việc trong môi trường nguy hiểm cho con người"},{"key":"C","text":"Cải thiện độ chính xác và chất lượng sản phẩm"},{"key":"D","text":"Giảm chi phí sản xuất"}]'::jsonb),
  ('c99389b0-6397-410d-a5ee-37a8d6613d90'::uuid, '12-A', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Câu hỏi TN -CHỦ ĐỀ A

AI giúp phát triển người máy thông minh:', '[{"key":"a","text":"Khoa học người máy chỉ kết hợp kĩ thuật cơ khí và điện tử."},{"key":"b","text":"AI giúp robot xử lí thông tin và điều khiển hoạt động thông minh."},{"key":"c","text":"Người máy Grace không thể giao tiếp bằng tiếng Trung và tiếng Anh."},{"key":"d","text":"Robot không thể hoạt động tự chủ mà luôn cần con người điều khiển."}]'::jsonb),
  ('495f15a4-c49a-4625-a6cd-222e9e39418e'::uuid, '12-A', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Câu hỏi TN -CHỦ ĐỀ A

AI trong điều khiển tự động:', '[{"key":"a","text":"Hệ thống điều khiển tự động cần sự can thiệp của con người."},{"key":"b","text":"UAV chỉ được sử dụng trong chuyển phát hàng tiêu dùng."},{"key":"c","text":"AI giúp UAV tránh va chạm và theo dõi mục tiêu."},{"key":"d","text":"Ứng dụng AI trong nhà máy giúp loại bỏ sản phẩm lỗi."}]'::jsonb),
  ('31a74adb-3df4-4b35-a169-cec76a1b80cb'::uuid, '12-A', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Câu hỏi TN -CHỦ ĐỀ A

AI trong phát triển dịch vụ:', '[{"key":"a","text":"Trợ lí ảo của Apple là Siri."},{"key":"b","text":"Chatbot có thể giúp khách hàng thực hiện giao dịch mua bán."},{"key":"c","text":"American Express sử dụng AI để phát hiện gian lận."},{"key":"d","text":"DeepMind chỉ được sử dụng trong ngành y tế."}]'::jsonb),
  ('8fddfb6b-76d1-4da0-a75d-f2d3bd8d0a31'::uuid, '12-A', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Câu hỏi TN -CHỦ ĐỀ A

AI trong y tế và chăm sóc sức khoẻ:', '[{"key":"a","text":"DeepMind có thể chẩn đoán bệnh và lập phác đồ điều trị."},{"key":"b","text":"Infervision giúp bác sĩ X-quang đọc ảnh quét chính xác hơn."},{"key":"c","text":"AI không thể phát hiện bệnh kịp thời."},{"key":"d","text":"AI hỗ trợ bác sĩ đọc ảnh quét chính xác và hiệu quả hơn."}]'::jsonb),
  ('e4ceef73-219a-4c1d-a9c1-742bbcaebefa'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** CÂU HỎI TRẮC NGHIỆM BAI 1.2-TRI TUE NHAN TAO AI

Phương án nào sau đây nêu đúng về Trí tuệ nhân tạo (AI)?', '[{"key":"A","text":"Một lĩnh vực khoa học và kĩ thuật nhằm chế tạo các máy móc thông minh"},{"key":"B","text":"Một loại phần mềm giúp máy tính có thể thực hiện các hành vi thông minh"},{"key":"C","text":"Một loại máy tính thông minh có thể thực hiện các nhiệm vụ giống như con người"},{"key":"D","text":"Một loại thuật toán thông minh cho phép máy tính tư duy như con người."}]'::jsonb),
  ('be281c22-5a55-422e-aa8c-b9b05eab198e'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** CÂU HỎI TRẮC NGHIỆM BAI 1.2-TRI TUE NHAN TAO AI

Phát biểu nào sau đây phù hợp nhất khi nói về khả năng của Trí tuệ nhân tạo hẹp?', '[{"key":"A","text":"Tự chuyển đổi để giải quyết các nhiệm vụ khác nhau"},{"key":"B","text":"Suy luận và giải quyết các vấn đề phức tạp như con người"},{"key":"C","text":"Hiểu ngôn ngữ tự nhiên và tạo ra văn bản giống con người"},{"key":"D","text":"Giải quyết nhiệm vụ cụ thể theo những gì đã được học."}]'::jsonb),
  ('7f404612-1389-42a8-a02e-bcea13f12825'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** CÂU HỎI TRẮC NGHIỆM BAI 1.2-TRI TUE NHAN TAO AI

Youtube được trang bị hệ thống trí tuệ nhân tạo để gợi ý cho người dùng. Hãy cho biết hệ thống này làm nhiệm vụ gì dưới đây?', '[{"key":"A","text":"Hiển thị các quảng cáo phù hợp với người dùng."},{"key":"B","text":"Đề xuất các video dựa trên sở thích của người dùng"},{"key":"C","text":"Đề xuất các chức năng mới của Youtube"},{"key":"D","text":"Đề xuất các video có số lượng xem nhiều"}]'::jsonb),
  ('295a9173-eb66-4c41-a048-f53147eeb07e'::uuid, '12-A', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** CÂU HỎI TRẮC NGHIỆM BAI 1.2-TRI TUE NHAN TAO AI

Trong những tính năng sau, tính năng nào KHÔNG phải là trợ lý ảo?', '[{"key":"A","text":"Tương tác với con người bằng ngôn ngữ tự nhiên"},{"key":"B","text":"Tự động cải thiện hiệu suất máy tính"},{"key":"C","text":"Cung cấp thông tin và trả lời câu hỏi của người dùng."},{"key":"D","text":"Điều khiển thiết bị điện tử trong nhà theo yêu cầu"}]'::jsonb),
  ('e2f89b19-28a4-44a1-a683-67e6636ac990'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** CÂU HỎI TRẮC NGHIỆM BAI 1.2-TRI TUE NHAN TAO AI

Thiết bị nào sau đây KHÔNG sử dụng Trí tuệ nhân tạo để điều khiển tự động?', '[{"key":"A","text":"Xe ô tô không người lái"},{"key":"B","text":"Ấm điện siêu tốc tự động ngắt"},{"key":"C","text":"Máy bay không người lái"},{"key":"D","text":"Robot hút bụi thông minh"}]'::jsonb),
  ('fd11adf1-9157-41c7-a495-6b4ed2235fa4'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** CÂU HỎI TRẮC NGHIỆM BAI 1.2-TRI TUE NHAN TAO AI

Phương án nào dưới đây KHÔNG phù hợp để minh họa cho hệ thống Trí tuệ nhân tạo có tri thức?', '[{"key":"A","text":"Mô hình AI có thể trả lời câu hỏi dựa trên thông tin từ Wikipedia"},{"key":"B","text":"Chatbot có thể trò chuyện và đưa ra câu trả lời hợp lí cho các câu hỏi mở"},{"key":"C","text":"Hệ thông AI có thể chẩn đoán bệnh dựa trên triệu chứng và bệnh án"},{"key":"D","text":"Robot hút bụi tự động làm sạch sàn nhà theo lịch trình định sẵn"}]'::jsonb),
  ('774b9517-0e23-47d9-abca-49dcebadd2d5'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** CÂU HỎI TRẮC NGHIỆM BAI 1.2-TRI TUE NHAN TAO AI

Phát biểu nào dưới đây là thách lớn nhất liên quan đến việc sử dụng AI?', '[{"key":"A","text":"AI không lưu trữ và sử dụng quyền riêng tư của cá nhân"},{"key":"B","text":"Khả năng AI không vượt qua trí thông minh của con người"},{"key":"C","text":"Khả năng AI không làm mất đi một số ngành nghề đang có"},{"key":"D","text":"Thiếu quy định và luật lệ về việc sử dụng AI trong xã hội ngày nay."}]'::jsonb)
) AS v(id, topic_code, question_type, cognitive_level, track, content_md, options)
JOIN public.topics t ON t.code = v.topic_code
ON CONFLICT (id) DO NOTHING;

INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
SELECT v.question_id, v.correct_answer, v.explanation_md
FROM (VALUES
  ('4153e12f-0187-4200-a4ce-e5952cf10484'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: UTP.'),
  ('7ccf282d-01d0-4b67-a004-a1ea63ed237b'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Nhận diện đối tượng'),
  ('0b576590-fa6f-4bff-a840-af3d620375a2'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: AI sẽ luôn an toàn và có lợi cho con người.'),
  ('c65f8742-018f-4ae1-a7a7-fc3abb90f6ea'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Điện thoại cảm ứng.'),
  ('188d6c7a-d6b8-45aa-ac6f-a400102ee9e3'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Một công nghệ Al có thể hiểu và thực hiện các yêu cầu bằng ngôn ngữ tự nhiên.'),
  ('811de3c6-a9f7-47e7-a72c-61ee1cc64842'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Khả năng giải quyết vấn đề.'),
  ('f7de883b-f518-4af7-a30a-fb645e04c6f2'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Bixby.'),
  ('1bb372d4-92a8-4c7a-a088-4da68a5780d5'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Asimo.'),
  ('4b744f24-3af2-4efb-a51c-49259e9cbaf5'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Honda'),
  ('36ea2a10-ad47-4279-abe3-28ca7942f5aa'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Hội thảo Dartmouth.'),
  ('d401c209-7022-4577-ad64-93f26b9cbb78'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Dây chuyền lắp ráp tự động.'),
  ('471d2e25-ae08-46b4-af1b-4f502c85a954'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Sử dụng cảm biến radar và camera để phát hiện và nhận biết xe xung quanh, các chướng ngại vật, biển báo giao thông và người đi bộ trên đường.'),
  ('22feec06-9439-4db1-a03f-23a4276cc378'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: 2.'),
  ('a447244a-0036-4bb6-a1da-26edeef48698'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Chương trình máy tính chơi cờ là một ví dụ của trí tuệ nhân tạo mạnh.'),
  ('af883079-8907-4bc2-a9db-6495583e7039'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Tìm kiếm thông tin bằng tiếng nói của người dùng.'),
  ('9dc875d9-5c6f-4ec0-a26a-4eaa1f8bcecc'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Trí tuệ nhân tạo hẹp.'),
  ('e8f01563-7943-4b27-ac2e-7972a2a6cc9f'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Điều phối điều trị.'),
  ('a4e9e69b-b2f9-4fc9-ae8a-db3eb90734ae'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: AI được sử dụng để dự đoán các kết quả trong các lĩnh vực như thời tiết, tác động của biến đổi khí hậu và địa chất học.'),
  ('59b5d165-324a-4b72-a9a1-66ee6b7222cd'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Phân tích hình ảnh y tế.'),
  ('f157ade8-247a-45ff-a8c0-f8d209ae813e'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: hệ thống nhận dạng hình ảnh và video.'),
  ('6af2c7bd-b164-4dad-a6e7-90dab410b4eb'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: OpenAI.'),
  ('b7216963-41db-47bc-a6e1-7e2ddee9422a'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: AI được sử dụng để mô phỏng và mô hình hoá nhiều hiện tượng xã hội vân nhân học.'),
  ('9f6bb7bb-0075-4163-ab22-6a211ac58ce9'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Giúp giám sát môi trường tự nhiên và theo dõi tình hình biến đổi khí hậu.'),
  ('51517416-3f45-4ede-a3f7-34567adb36ae'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Beatoven.'),
  ('eef48799-5c45-4311-ae03-b80d351b7447'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Dialogflow.'),
  ('a5d2ff3d-05c1-4e6a-a868-d05e558fca83'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Midjourney.'),
  ('0159ffc5-3570-45c2-a8f8-61382c6856f1'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Là khả năng của máy tính có thể làm được những việc mang tính trí tuệ con người.'),
  ('d26b7755-5da4-4de5-aefa-206d80e92b2b'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Là trí tuệ do con người lập trình tạo nên với mục tiêu giúp máy tính có thể tự động hoá các hành vi một cách thông minh như con người.'),
  ('22f48ace-bc95-48ab-aa47-fcba0c17b166'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Phát triển các hệ thống có thể tự học, tự cải thiện và thực hiện các nhiệm vụ thông minh một cách tự động, từ đó tăng cường hiệu suất và giảm bớt gánh nặng công việc cho con người.'),
  ('6b264c2c-f855-4e9f-aaab-b1598954cc0f'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Bài kiểm tra trí tuệ của máy tính'),
  ('e1002f60-9f94-46f9-aebf-36020b170f7a'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: AI mạnh và AI yếu'),
  ('ea642642-a8b3-4180-ae21-099a0a96890d'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: AI có khả năng tự học và tư duy độc lập giống con người'),
  ('4677fc6b-0082-408c-ac40-7d2f3215b10f'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Quản lí điểm của học sinh bằng sổ điểm điện tử'),
  ('4c7e43c7-ca6f-4266-aaec-0240da0e262f'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Việc máy tính học hỏi từ dữ liệu và cải thiện hiệu suất theo thời gian.'),
  ('2b357a31-2fdd-4010-adf3-6f556fd27562'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: AI tạo sinh'),
  ('45e4f24b-e829-4362-ac3f-67d3a2cfe2db'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Điều khiển phương tiện tự lái'),
  ('9a7f1abc-8688-4643-a214-c2b25a6c1556'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Chuyển đổi giọng nói thành văn bản để tìm kiếm thông tin'),
  ('ba9ecc68-3aa6-4375-a115-aaa1cffc347d'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Khả năng hiểu hiểu ngôn ngữ.'),
  ('6834ab6d-5da1-4cf6-a99d-6c08d3a42821'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Xoxe'),
  ('cc4bc2a4-f169-4290-a8b1-8782d2afeb47'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Mubert'),
  ('938a0bc3-6a85-41f8-a7e7-97c35a6c67bf'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Tạo ra các chatbot hỗ trợ khách hàng trực tuyến 24/7.'),
  ('7edb44d9-6b20-4ed0-a9ec-2276018560c5'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Phần mềm hỗ trợ phân tích hình ảnh X-quang để phát hiện bất thường.'),
  ('5e979744-41a3-44f8-a5d9-93383f693f4c'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Sản xuất người máy thông minh.'),
  ('25ef173f-9e2f-41f0-af4e-5e309fc62425'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Đèn chiếu sáng có cảm ứng tự bật/tắt'),
  ('1003e2df-d458-4c7a-a8be-5d018e94d564'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Siri'),
  ('542ed865-2d91-4625-a9e4-45de42afd2c2'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Có nhiều sản phẩm được trang bị tính năng thông minh.'),
  ('b86e5aca-a3ae-4446-a229-719165cf02d5'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Lặp lại một vài thao tác đơn giản.'),
  ('e30fc164-e333-4641-a3cc-3b445f85d9d9'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Tích hợp thông tin cá nhân khác vào thẻ căn cước công dân có gắn chip.'),
  ('05ed1051-bbbe-402a-a9eb-9bd04d63a578'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Tạo ra các hình ảnh, âm thanh,… giả mạo'),
  ('cccf45a8-38a4-49b6-abef-8e234a4f2c8e'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Là hệ thống các máy tính được kết nối với nhau để truyền dữ liệu và trao đổi thông tin.'),
  ('132fe068-de13-4981-ac13-d8618f67bc7a'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Thiết bị mạng và thiết bị đầu cuối'),
  ('93f0d5c1-d842-4bbe-abb5-163a0ef2cb83'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Dây cáp mạng và sóng vô tuyến'),
  ('5568eca6-a231-43d6-a58f-d79c42d044e9'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Thiết bị đầu cuối'),
  ('47dcdaf9-c969-4133-a184-df74031f1f0e'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Bộ giao tiếp mạng'),
  ('c674ec43-f7b1-46b5-ac5e-562b8091fc4e'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Truyền và nhận dữ liệu qua cáp mạng hoặc sóng vô tuyến'),
  ('6dcca5b4-d57a-4ffd-a568-6b5563d6071d'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Là địa chỉ vật lí duy nhất được gán cho mỗi bộ giao tiếp mạng trong các thiết bị số'),
  ('474a81b6-a3b7-4999-addc-3abe834a93e3'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Để đảm bảo tính duy nhất và định danh mỗi thiết bị trong mạng máy tính'),
  ('e8a1e8d8-eb05-4328-a998-21c761c0f8fc'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Biểu diễn bằng 6 cặp số khác nhau tương đương với 12 kí tự trong hệ thập lục phân'),
  ('3999989a-79e3-48ee-a608-3339dc0a69bd'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Khả năng rút kinh nghiệm từ những sai lầm.'),
  ('fa85a8a0-b7a6-49c3-a3e2-b3644d4a0e4c'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: AI hẹp.'),
  ('9fe2c0b0-f71d-4aa0-aed1-e9840fbd88f0'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: AI có thể dự đoán thời tiết và tác động của nó đối với cây trồng.'),
  ('0c26b538-b831-4b1e-a045-643363ed877a'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Kết hợp dữ liệu từ cảm biến và công nghệ thị giác máy tính.'),
  ('a8ffc77c-b6ec-496d-a51e-8fa67a659a8a'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Duolingo'),
  ('1cf19b5a-2d40-42af-a5a8-d42bf841bdf7'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: thiết kế, chế tạo, vận hành và sử dụng robot.'),
  ('3534d28d-9d4d-4918-a047-f9d73347d37c'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Xuất hiện các hình thức lừa đảo thông qua mạng xã hội.'),
  ('dfa3caa4-3f1d-4f12-aa14-63f2c3729009'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Cả B và C đều đúng.'),
  ('ffd04d17-1240-4c05-a1b6-2e9d2019b065'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Sản xuất công nghiệp.'),
  ('febf8f6b-0146-4da9-a2e1-37a0ce1b848d'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Dịch vụ công chứng'),
  ('bf1c1f6e-d000-4776-aee7-ac5ba4fcb825'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Giảm chi phí sản xuất'),
  ('c99389b0-6397-410d-a5ee-37a8d6613d90'::uuid, '{"a":false,"b":true,"c":false,"d":false}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Sai; b) Đúng; c) Sai; d) Sai.'),
  ('495f15a4-c49a-4625-a6cd-222e9e39418e'::uuid, '{"a":false,"b":false,"c":true,"d":true}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Sai; b) Sai; c) Đúng; d) Đúng.'),
  ('31a74adb-3df4-4b35-a169-cec76a1b80cb'::uuid, '{"a":true,"b":true,"c":true,"d":false}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Đúng; b) Đúng; c) Đúng; d) Sai.'),
  ('8fddfb6b-76d1-4da0-a75d-f2d3bd8d0a31'::uuid, '{"a":true,"b":true,"c":false,"d":true}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Đúng; b) Đúng; c) Sai; d) Đúng.'),
  ('e4ceef73-219a-4c1d-a9c1-742bbcaebefa'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Một lĩnh vực khoa học và kĩ thuật nhằm chế tạo các máy móc thông minh'),
  ('be281c22-5a55-422e-aa8c-b9b05eab198e'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Giải quyết nhiệm vụ cụ thể theo những gì đã được học.'),
  ('7f404612-1389-42a8-a02e-bcea13f12825'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Đề xuất các video dựa trên sở thích của người dùng'),
  ('295a9173-eb66-4c41-a048-f53147eeb07e'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Tự động cải thiện hiệu suất máy tính'),
  ('e2f89b19-28a4-44a1-a683-67e6636ac990'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Ấm điện siêu tốc tự động ngắt'),
  ('fd11adf1-9157-41c7-a495-6b4ed2235fa4'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Robot hút bụi tự động làm sạch sàn nhà theo lịch trình định sẵn'),
  ('774b9517-0e23-47d9-abca-49dcebadd2d5'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Thiếu quy định và luật lệ về việc sử dụng AI trong xã hội ngày nay.')
) AS v(question_id, correct_answer, explanation_md)
JOIN public.questions q ON q.id = v.question_id
ON CONFLICT (question_id) DO NOTHING;

-- Batch 9 (80 câu)
INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
SELECT v.id, t.id, NULL, v.question_type, v.cognitive_level, v.track, v.content_md, v.options, false, true, false
FROM (VALUES
  ('7913c373-d523-4cb0-a330-1f159deaf281'::uuid, '12-A', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** CÂU HỎI TRẮC NGHIỆM BAI 1.2-TRI TUE NHAN TAO AI

Hành vi nào sau đây KHÔNG phải là lạm dụng dữ liệu cá nhân bởi mô hình AI?', '[{"key":"A","text":"Gửi quảng cáo cá nhân hóa dựa trên lịch sử duyệt web"},{"key":"B","text":"Tạo hồ sơ cá nhân chi tiết để bán cho các công ty khác"},{"key":"C","text":"Phân tích dữ liệu y tế cá nhân để đưa ra chẩn đoán bệnh"},{"key":"D","text":"Sử dụng thông tin cá nhân để lừa đảo hoặc đe dọa"}]'::jsonb),
  ('819a2ebf-8864-4f9c-aa95-4002a4d46cee'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** CÂU HỎI TRẮC NGHIỆM BAI 1.2-TRI TUE NHAN TAO AI

Phương án nào sau đây đúng khi nói về tác động của AI đối với việc làm của con người?', '[{"key":"A","text":"AI thay thế hoàn toàn con người trong lĩnh vực việc làm"},{"key":"B","text":"AI tạo ra những việc làm mới và thay thế một số công việc hiện có"},{"key":"C","text":"AI chỉ tác động đến các công việc đơn giản, lặp đi lặp lại"},{"key":"D","text":"AI không có tác động đáng kể đến việc làm của con người."}]'::jsonb),
  ('e05c3164-844b-46ad-ac7e-eecf3f287ce7'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** CÂU HỎI TRẮC NGHIỆM BAI 1.2-TRI TUE NHAN TAO AI

Ví dụ nào sau đây là một ứng dụng của AI yếu?', '[{"key":"A","text":"Xe tự lái."},{"key":"B","text":"Hệ thống AlphaGo của Google."},{"key":"C","text":"MYCIN – hệ chuyên gia trong lĩnh vực y tế."},{"key":"D","text":"Chatbot ChatGPT."}]'::jsonb),
  ('f4e5827f-2597-4d25-a59e-c69ed2fc9a7d'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** ÔN TẬP 12

Trong phòng thực hành Tin học có 30 Máy tính, muốn dùng cáp mạng để kết nối các máy tính này lại với nhau tạo thành mạng cục bộ, ta sử dụng thiết bị nào trong các thiết bị sau đây?', '[{"key":"A","text":"Switch."},{"key":"B","text":"Modem."},{"key":"C","text":"Access point."},{"key":"D","text":"Router."}]'::jsonb),
  ('7668db48-39e7-4cf3-ab2d-506290d7127e'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Bai 4 THANHLAN CAUHOITRACNGHIEM

Cho địa chỉ IP dưới dạng nhị phân 11000000 10101000 00001100 11010011. Hãy xác định địa chỉ ở dạng thập phân tương ứng?', '[{"key":"A","text":"192.168.12.211."},{"key":"B","text":"192.168.11.210."},{"key":"C","text":"198.168.11.211."},{"key":"D","text":"255.168.12.210."}]'::jsonb),
  ('717cfd6f-44f6-4754-af78-32c5b0a28971'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Cau hoi TN mạng máy tinh

Làm thế nào để thiết kế một mạng LAN nhỏ cho một văn phòng, đảm bảo chia sẻ tài nguyên hiệu quả và an toàn, đồng thời cân nhắc đến khả năng mở rộng trong tương lai? Chọn phương án SAI?', '[{"key":"A","text":"Chọn phòng có diện tích rộng"},{"key":"B","text":"Chọn thiết bị mạng, Lập sơ đồ mạng, Cấu hình thiết bị"},{"key":"C","text":"Chia sẻ tài nguyên, Mở rộng như công nghệ mới"},{"key":"D","text":"Đặt mật khẩu mạnh cho tất cả các thiết bị."}]'::jsonb),
  ('66c87fd7-21d6-4b70-a1c9-e1eca2ed9293'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Cau hoi TN mạng máy tinh

Sử dụng loại cáp chuyển đổi nào sau đây để kết nối thiết bị thông minh vào mạng máy tính?', '[{"key":"A","text":"Cáp USB-C sang LAN."},{"key":"B","text":"Cáp USB-A sang LAN."},{"key":"C","text":"Cáp HDMI sang LAN."},{"key":"D","text":"Cáp VGA sang LAN."}]'::jsonb),
  ('259cf782-db13-49d0-a728-eaa29794ec10'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Cau hoi TN mạng máy tinh

Để kết nối thiết bị thông minh với mạng qua Wifi, bước cuối cùng là gì?', '[{"key":"A","text":"Kiểm tra kết nối."},{"key":"B","text":"Nhập mật khẩu."},{"key":"C","text":"Chọn mạng."},{"key":"D","text":"Bật wifi."}]'::jsonb),
  ('7b65102c-27a8-4c9f-a131-5b487abf7a8d'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Cau hoi TN mạng máy tinh

Sau khi kết nối cáp USB-C sang LAN và dây cáp mạng, bạn cần làm gì để kiểm tra kết nối?', '[{"key":"A","text":"Chọn Network trong File Explorer."},{"key":"B","text":"Mở trình duyệt web."},{"key":"C","text":"Mở ứng dụng mạng."},{"key":"D","text":"Khởi động lại thiết bị."}]'::jsonb),
  ('c15d6af4-e338-4631-aa25-19ea82350e91'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Cau hoi TN mạng máy tinh

Khi thực hiện kết nối mạng với thiết bị thông minh, được kết nối thông qua phương thức nào?', '[{"key":"A","text":"Wifi."},{"key":"B","text":"Bluetooth."},{"key":"C","text":"Ethernet."},{"key":"D","text":"NFC."}]'::jsonb),
  ('2b343fe1-a17f-4419-a230-e6cd86630fbb'::uuid, '12-B', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chủ đề Mạng máy tính-trac nghiem, đúng sai

Trong các thiết bị dưới đây, thiết bị nào không phải là thiết bị mạng?', '[{"key":"A","text":"Modem"},{"key":"B","text":"Router"},{"key":"C","text":"Webcam"},{"key":"D","text":"Switch"}]'::jsonb),
  ('f7a641fd-816f-4ffc-a7d1-eeade7f726a1'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chủ đề Mạng máy tính-trac nghiem, đúng sai

Access Point truyền thông tin tới các máy tính xách tay thông qua:', '[{"key":"A","text":"Dây cáp"},{"key":"B","text":"Tia hồng ngoại"},{"key":"C","text":"Sóng điện từ"},{"key":"D","text":"Sóng Bluetooth"}]'::jsonb),
  ('56e1bf93-be6c-4ca9-ab76-6a4a1bb16153'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chủ đề Mạng máy tính-trac nghiem, đúng sai

Hai thiết bị nào sau đây có hoạt động tương tự nhau:', '[{"key":"A","text":"Access Point và cáp mạng"},{"key":"B","text":"Access Point và switch"},{"key":"C","text":"Switch và cáp mạng"},{"key":"D","text":"Sever và Switch"}]'::jsonb),
  ('4406cb33-a365-4b41-a487-1eda741533dc'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chủ đề Mạng máy tính-trac nghiem, đúng sai

Ta sử dụng thiết bị nào để mở rộng mạng WIFI, khắc phục tình trạng sóng yếu?', '[{"key":"A","text":"Hub."},{"key":"B","text":"Access Point."},{"key":"C","text":"Modem."},{"key":"D","text":"Switch."}]'::jsonb),
  ('652c463d-d317-44c9-acea-f7e1f99c015d'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** CuongTran Chu de B Tin hoc 12

Trên router, cổng nào được dùng để kết nối với các router khác?', '[{"key":"A","text":"Cổng WAP."},{"key":"B","text":"Cổng WAN."},{"key":"C","text":"Cổng LAN."},{"key":"D","text":"Cổng AP."}]'::jsonb),
  ('1f6002b6-c28e-4efa-aef4-c34ebd236972'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** CuongTran Chu de B Tin hoc 12

Trong mạng cục bộ, việc truyền dữ liệu trong mạng sẽ căn cứ vào loại địa chỉ nào sau đây?', '[{"key":"A","text":"IP."},{"key":"B","text":"MAC."},{"key":"C","text":"IPv4."},{"key":"D","text":"IPv6."}]'::jsonb),
  ('e8f738e5-14e2-443a-abd3-87c9af49747e'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** CuongTran Chu de B Tin hoc 12

Trong các mạng sau đây, đâu là mạng cục bộ?', '[{"key":"A","text":"WAN."},{"key":"B","text":"PAN."},{"key":"C","text":"MAN."},{"key":"D","text":"LAN."}]'::jsonb),
  ('572a0665-004b-49f9-a501-f2cd79218f34'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** CuongTran Chu de B Tin hoc 12

Dựa vào chức năng hoạt động nên Router còn được gọi là gì?', '[{"key":"A","text":"Bộ chuyển mạch."},{"key":"B","text":"Bộ thu phát không dây."},{"key":"C","text":"Bộ định tuyến."},{"key":"D","text":"Bộ chia tín hiệu."}]'::jsonb),
  ('cbb77a1f-73d0-4068-a55b-821a7b5170f0'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** CuongTran Chu de B Tin hoc 12

Wi-Fi sử dụng loại sóng nào để truyền dữ liệu?', '[{"key":"A","text":"Sóng điện từ."},{"key":"B","text":"Sóng vô tuyến điện."},{"key":"C","text":"Sóng ánh sáng."},{"key":"D","text":"Sóng mang 3G, 4G, 5G."}]'::jsonb),
  ('73a9bd33-0da8-41d2-aa0d-779c950307fd'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** CuongTran Chu de B Tin hoc 12

Loại modem nào cho phép nối hai máy tính qua hệ thống chuyển mạch của mạng điện thoại công cộng?', '[{"key":"A","text":"Modem quay số."},{"key":"B","text":"Modem GSM 3G, 4G, 5G,…"},{"key":"C","text":"Modem ADSL."},{"key":"D","text":"Modem quang."}]'::jsonb),
  ('e1ddc25c-f332-40db-a2d5-f0754a6a5c4f'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** CuongTran Chu de B Tin hoc 12

Để kết nối giữa một máy tính ở Cần Thơ với một máy tính tại Hà Nội qua Internet, ta sử dụng thiết bị nào dưới đây để kết nối chúng với nhau là hợp lí nhất?', '[{"key":"A","text":"Modem."},{"key":"B","text":"Wireless Access Point."},{"key":"C","text":"Switch."},{"key":"D","text":"Router."}]'::jsonb),
  ('421ff212-d1e0-4e2f-ab59-d45bcc826fff'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** CuongTran Chu de B Tin hoc 12

Dựa vào chức năng thì Wireless Access Point (WAP) được dùng để làm gì?', '[{"key":"A","text":"Chuyển đổi tín hiệu từ tín hiệu số sang tín hiệu tương tự và ngược lại, thường dùng khi kết nối LAN với Internet."},{"key":"B","text":"Kết nối các máy tính trong cùng LAN trực tiếp qua cáp mạng."},{"key":"C","text":"Kết nối các thiết bị đầu cuối qua sóng Wi-Fi giúp giảm chi phí thiết lập LAN."},{"key":"D","text":"Dùng để dẫn đường cho dữ liệu khi kết nối trên mạng diện rộng như Internet."}]'::jsonb),
  ('493a7db7-630e-4931-a498-82e5485e30c8'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** CuongTran Chu de B Tin hoc 12

Phát biểu nào sau đây là tên thường gọi của mạng Wi-Fi?', '[{"key":"A","text":"Mạng WLAN."},{"key":"B","text":"Mạng Internet."},{"key":"C","text":"Mạng không dây."},{"key":"D","text":"Mạng cục bộ."}]'::jsonb),
  ('b592615c-d637-4212-a2c5-d5316ad8236d'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** CuongTran Chu de B Tin hoc 12

Modem là thiết bị có khả năng nào sau đây?', '[{"key":"A","text":"Định tuyến dữ liệu từ thiết bị gửi tới thiết bị nhận."},{"key":"B","text":"Chuyển đổi từ tín hiệu tương tự sang dữ liệu số và ngược lại."},{"key":"C","text":"Quản lí truy cập người dùng trong mạng."},{"key":"D","text":"Chuyển tiếp dữ liệu giữa các mạng LAN."}]'::jsonb),
  ('4ddb595b-b17d-44be-a3f5-995796dfc235'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** CuongTran Chu de B Tin hoc 12

Bộ định tuyến là thiết bị nào sau đây?', '[{"key":"A","text":"Router."},{"key":"B","text":"WAP."},{"key":"C","text":"Modem."},{"key":"D","text":"Switch."}]'::jsonb),
  ('fb982417-d15a-4332-ae29-6b4bfab674a9'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** CuongTran Chu de B Tin hoc 12

Thiết bị Switch KHÔNG có khả năng nào sau đây?', '[{"key":"A","text":"Kết nối các thiết bị với nhau theo mô hình mạng hình sao."},{"key":"B","text":"Kết nối các thiết bị không dây vào mạng. Cho phép kết nối nhiều thiết bị vào mạng."},{"key":"C","text":"Kết nối trực tiếp các máy tính với đường truyền của nhà cung cấp dịch vụ."},{"key":"D","text":"Kết nối các máy tính trong cùng mạng LAN."}]'::jsonb),
  ('bf892a83-8fe9-4cd8-a709-a4354d68388e'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** CuongTran Chu de B Tin hoc 12

Thiết bị Modem KHÔNG cho phép kết nối trong trường hợp nào sau đây?', '[{"key":"A","text":"Máy tính để bàn qua cổng mạng RJ45."},{"key":"B","text":"Các thiết bị di động."},{"key":"C","text":"Các thiết bị mạng khác như Switch, Router để mở rộng mạng."},{"key":"D","text":"Các thiết bị khác thông qua cổng USB - C."}]'::jsonb),
  ('e5f6fda2-9b82-4280-a7f3-e727eb1f722b'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** CuongTran Chu de B Tin hoc 12

Ngoài việc kết nối các thiết bị theo mô hình mạng hình sao, Switch còn có chức năng nào sau đây?', '[{"key":"A","text":"Mở rộng băng thông của đường truyền (số bit truyền trên giây)."},{"key":"B","text":"Biến đổi dữ liệu số thành tín hiệu tương tự."},{"key":"C","text":"Biến đổi tín hiệu tương tự thành dữ liệu số."},{"key":"D","text":"Truyền tín hiệu tương tự giữa các máy."}]'::jsonb),
  ('95779c82-fbae-4e57-a69e-247a867fa505'::uuid, '12-B', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** CuongTran Chu de B Tin hoc 12

Nội dung nào sau đây KHÔNG phải là giao thức mạng hoạt động trên thiết bị gửi?', '[{"key":"A","text":"Đóng gói dữ liệu."},{"key":"B","text":"Xác định địa chỉ IP."},{"key":"C","text":"Giải nén dữ liệu."},{"key":"D","text":"Truyền gói dữ liệu."}]'::jsonb),
  ('323f3fdd-b75a-4cfb-ae9d-61b7558f7dd4'::uuid, '12-B', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** CÂU TRẮC NGHIỆM ĐÚNG SAI CHỦ ĐỀ B CS THIẾT KẾ MẠNG LAN

Trong một trường học có một phòng máy bao gồm 40 máy tính để bàn (không hỗ trợ kết nối không dây) được lắp đặt một hệ thống mạng kết nối với đặc điểm như sau:
• Các máy tính có thể chia sẻ thư mục với nhau và đều có mạng Internet.
• Có một bộ thu phát Wi-fi.
• Các máy tính và bộ thu phát Wi-fi được kết nối với một Switch.
• Có một dây cáp Internet được dẫn vào phòng máy.
Sau đây là các nhận xét về thiết kế mạng của phòng máy nói trên:', '[{"key":"a","text":"Các thiết bị trong phòng được kết nối với nhau bằng dây cáp mạng."},{"key":"b","text":"Nếu không kết nối với Internet, mạng kết nối giữa các máy tính trong phòng máy được gọi là mạng LAN."},{"key":"c","text":"Sử dụng Hub trong trường hợp này sẽ có hiệu suất cao hơn so với Switch."},{"key":"d","text":"Dây cáp Internet được kết nối với bộ thu phát Wi-fi."}]'::jsonb),
  ('a006799a-9129-4a31-a2dc-eff8b3ef6353'::uuid, '12-B', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** CÂU TRẮC NGHIỆM ĐÚNG SAI CHỦ ĐỀ B CS THIẾT KẾ MẠNG LAN

Trong một trường học có 06 phòng cho các tổ chuyên môn, mỗi phòng được lắp đặt 02 máy tính để bàn và 01 máy in được kết nối với 01 cổng Hub. Các Hub này được kết nối với nhau thông qua một Switch trung tâm.', '[{"key":"a","text":"Có thể dùng cáp quang để kết nối giữa máy tính và Hub."},{"key":"b","text":"Nên sử dụng Switch thay thế cho Hub để tiết kiệm chi phí hơn."},{"key":"c","text":"Cấu trúc mạng trong mỗi phòng là cấu trúc hình sao."},{"key":"d","text":"Máy tính ở trong phòng này không thể chia sẻ thư mục với máy tính ở phòng khác."}]'::jsonb),
  ('86e793f1-2aba-4ca5-acb4-5a6fe41c01f1'::uuid, '12-B', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** CÂU TRẮC NGHIỆM ĐÚNG SAI CHỦ ĐỀ B CS THIẾT KẾ MẠNG LAN

Gia đình bạn Kiên cần lắp đặt hệ thống mạng Internet để các thành viên trong nhà (diện tích 70 m²) có nhu cầu sử dụng bao gồm 03 máy tính để bàn và một số điện thoại thông minh. Ngoài ra, 03 máy tính này cần được kết nối với nhau để có thể truyền dữ liệu ngay cả khi không có Internet. Sau đây là một số nhận xét của bạn Kiên sau khi hệ thống đã được lắp đặt.', '[{"key":"a","text":"Có thể sử dụng cáp xoắn đôi để kết nối các máy tính thành một mạng LAN."},{"key":"b","text":"Có thể sử dụng một Access Point để cho phép truy cập Internet không dây."},{"key":"c","text":"Sử dụng mạng không dây sẽ có tốc độ nhanh hơn sử dụng cáp xoắn đôi khi thực hiện chia sẻ các tệp trong trường hợp không có Internet."},{"key":"d","text":"Có thể sử dụng một Switch để kết nối giữa các máy tính với nhau và giữa các máy tính với Internet."}]'::jsonb),
  ('26543776-0f26-4f18-a4d0-52c245d6d028'::uuid, '12-B', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** CÂU TRẮC NGHIỆM ĐÚNG SAI CHỦ ĐỀ B CS THIẾT KẾ MẠNG LAN

Một công ty vừa mở cửa đang triển khai việc lắp đặt hệ thống mạng mới. Trụ sở của công ty này gồm 10 tầng cần một hệ thống mạng hoàn chỉnh để kết nối tất cả các máy tính trong văn phòng, cung cấp truy cập Internet, và cho phép chia sẻ tài nguyên như máy in và dữ liệu từ Server.
Sau đây là một số nhận xét về hệ thống mạng trên sau khi được lắp đặt.', '[{"key":"a","text":"Có thể sử dụng cáp xoắn đôi để kết nối các máy tính thành một mạng LAN."},{"key":"b","text":"Server có thể truyền dữ liệu tới các máy tính trong văn phòng thông qua mạng LAN."},{"key":"c","text":"Sử dụng mạng Wi-fĩ để truyền dữ liệu sẽ nhanh hơn sử dụng cáp xoắn đôi."},{"key":"d","text":"Vật cản như tường, sàn nhà không làm ảnh hưởng đến tốc độ truyền dữ liệu của Wi-fi."}]'::jsonb),
  ('d3c4b750-3a85-40d2-a12d-a00b18ca0ccb'::uuid, '12-B', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** CÂU TRẮC NGHIỆM ĐÚNG SAI CHỦ ĐỀ B CS THIẾT KẾ MẠNG LAN

Một chuyên viên IT được giao nhiệm vụ lắp đặt một hệ thống mạng mới cho một trường học. Hệ thống này cần cung cấp kết nối mạng cho các phòng học, văn phòng quản lí, thư viện và phòng học trực tuyến.
Sau đây là một số nhận xét về hệ thống mạng trên sau khi được lắp đặt.', '[{"key":"a","text":"Các máy tính trong cùng một phòng có thể kết nối với nhau qua mạng LAN thông qua Switch."},{"key":"b","text":"Cáp xoắn đôi sẽ hiệu quả hơn khi truyền dữ liệu đi xa so với cáp quang."},{"key":"c","text":"Để kết nối các mạng LAN ở các phòng với nhau cần sử dụng Router."},{"key":"d","text":"Vùng phủ sóng của Wi-fĩ phụ thuộc vào kích thước phòng lắp đặt thiết bị phát sóng."}]'::jsonb),
  ('1656bb76-c029-4165-add0-9cfd9b159938'::uuid, '12-B', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** CÂU TRẮC NGHIỆM ĐÚNG SAI CHỦ ĐỀ B CS THIẾT KẾ MẠNG LAN

Trong phòng máy của trường có 30 máy tính được kết nối với nhau bằng Switch tạo thành một mạng LAN và chỉ có duy nhất một máy in. Giáo viên thực hiện kết nối máy in và máy tính của giáo viên để có thể cung cấp dịch vụ in cho các máy tính khác trong phòng máy. Sau đây là một số nhận xét về hệ thống mạng trên.', '[{"key":"a","text":"Không thể chia sẻ máy in qua mạng LAN."},{"key":"b","text":"Có thể thực hiện chia sẻ máy in qua mạng Wi-fi."},{"key":"c","text":"Khi chia sẻ máy in, lệnh in từ các máy tính được chia sẻ sẽ được ưu tiên theo số thứ tự máy ở trong phòng."},{"key":"d","text":"Nếu máy giáo viên tắt, các máy khác sẽ vẫn có thể sử dụng máy in."}]'::jsonb),
  ('cbd54e1a-6d08-4689-a3b1-020830dd2968'::uuid, '12-B', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** CÂU TRẮC NGHIỆM ĐÚNG SAI CHỦ ĐỀ B CS THIẾT KẾ MẠNG LAN

Một công ty thực hiện thiết lập hệ thống mạng cho 04 phòng ban, mỗi phòng ban có 30 máy tính và có từ 20 đến 30 thiết bị thông minh không dây. Công ty đã thiết lập các máy tính và Access Point ở mỗi phòng sẽ được kết nối với một Switch. Hệ thống trên hỗ trợ kết nối giữa các máy tính trong phòng ban với nhau và kết nối với Internet. Sau đây là một số nhận xét về phương án thiết kế mạng trên.', '[{"key":"a","text":"Access Point đóng vai trò cung cấp kết nối mạng không dây trong mỗi phòng ban."},{"key":"b","text":"Số lượng các thiết bị thông minh truy cập vào mạng sẽ không làm ảnh hưởng đến tốc độ mạng."},{"key":"c","text":"Khi kết nối Switch ở các phòng ban với Router, các máy tính ở các phòng ban có thể thực hiện chia sẻ thư mục với nhau qua mạng LAN."},{"key":"d","text":"Khoảng cách giữa các thiết bị không dây và Access Point ảnh hưởng đến tốc độ truy cập Internet."}]'::jsonb),
  ('fcf65f99-0455-489c-a846-997dbd630a89'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Pham Tri Thuc Chu De Mang May Tinh

Điểm khác nhau của switch và hub là gì?', '[{"key":"A","text":"Hình dạng."},{"key":"B","text":"Số cổng."},{"key":"C","text":"Cách thức hoạt động."},{"key":"D","text":"Màu sắc."}]'::jsonb),
  ('56c3bc01-7fa6-4155-ac58-488719e391f4'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Pham Tri Thuc Chu De Mang May Tinh

Khi kết nối máy tính với các thiết bị mạng, cần cắm một đầu giắc của cáp vào cổng nào của máy tính?', '[{"key":"A","text":"RJ45."},{"key":"B","text":"VJ45."},{"key":"C","text":"CJ45."},{"key":"D","text":"PJ45."}]'::jsonb),
  ('03f8366e-0a9b-4312-ae3a-d74230412e0a'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Pham Tri Thuc Chu De Mang May Tinh

Các quy định liên quan đến gửi thư có tên là gì?', '[{"key":"A","text":"Giao thức IMAP."},{"key":"B","text":"Giao thức MQTT."},{"key":"C","text":"Giao thức SMTP."},{"key":"D","text":"Giao thức POP3."}]'::jsonb),
  ('0a095cde-79da-4f82-a648-1cff7b1a0eea'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** thuylinh MangMayTinh D1 D2

Trong quá trình thiết lập kết nối bằng giao thức TCP, bước đầu tiên là gì?', '[{"key":"A","text":"Gửi dữ liệu."},{"key":"B","text":"Kiểm tra lỗi."},{"key":"C","text":"Thiết lập kết nối giữa hai máy tính."},{"key":"D","text":"Đóng kết nối."}]'::jsonb),
  ('6bf8f05b-fa19-41cf-ac0a-d0ac8b58830f'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** thuylinh MangMayTinh D1 D2

Mạng LAN là…', '[{"key":"A","text":"Mạng máy tính trong một phạm vi lớn như quốc gia."},{"key":"B","text":"Mạng máy tính trong một phạm vi nhỏ như tòa nhà."},{"key":"C","text":"Mạng máy tính toàn cầu."},{"key":"D","text":"Mạng không dây trong một phạm vi nhỏ."}]'::jsonb),
  ('bc135c0d-59cf-4dc5-acbd-dbf2eafb3e6e'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** thuylinh MangMayTinh D1 D2

Địa chỉ IP dạng IPv4 gồm bao nhiêu octet?', '[{"key":"A","text":"8"},{"key":"B","text":"2"},{"key":"C","text":"16"},{"key":"D","text":"4"}]'::jsonb),
  ('963c4b09-3648-4e5b-afd3-1254fc907384'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** thuylinh MangMayTinh D1 D2

Địa chỉ IP dạng IPv6 được chia thành bao nhiêu phần?', '[{"key":"A","text":"4"},{"key":"B","text":"2"},{"key":"C","text":"16"},{"key":"D","text":"8"}]'::jsonb),
  ('368f72eb-ef25-4afd-a0f2-329a6f0e89a6'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** thuylinh MangMayTinh D1 D2

Trong mạng máy tính, MODEM có chức năng chính là…', '[{"key":"A","text":"Phân phối tín hiệu Wi-fi cho các thiết bị."},{"key":"B","text":"Chuyển đổi tín hiệu từ nhà cung cấp dịch vụ Internet thành tín hiệu kỹ thuật số."},{"key":"C","text":"Mở rộng phạm vi phủ sóng Wi-fi trong mạng nội bộ."},{"key":"D","text":"Kết nối nhiều thiết bị trong mạng nội bộ qua dây cáp."}]'::jsonb),
  ('187ef369-59f0-4c6c-ae9d-db76c6c91552'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** thuylinh MangMayTinh D1 D2

Thiết bị nào dưới đây là thiết bị đầu cuối?', '[{"key":"A","text":"Màn hình."},{"key":"B","text":"Modem."},{"key":"C","text":"Camera."},{"key":"D","text":"Switch."}]'::jsonb),
  ('61b8d694-26de-4c1d-a9a6-880d94f4b88a'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** thuylinh MangMayTinh D1 D2

Nếu máy chủ DNS không thể phân giải tên miền thành địa chỉ IP, kết quả sẽ là gì?', '[{"key":"A","text":"Trình duyệt sẽ hiển thị trang web một cách bình thường."},{"key":"B","text":"Trình duyệt sẽ hiển thị thông báo lỗi không tìm thấy trang web."},{"key":"C","text":"Trình duyệt sẽ tự động chuyển sang một máy chủ DNS khác."},{"key":"D","text":"Trình duyệt sẽ gửi yêu cầu lại nhiều lần cho máy chủ DNS."}]'::jsonb),
  ('ef0d00c3-cfb6-4e9e-ae1f-d4dc3aab898d'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** thuylinh MangMayTinh D1 D2

Địa chỉ IPv6 nào sau đây là KHÔNG hợp lệ?', '[{"key":"A","text":"2001:0DB8:85A3:0000:0000:8A2E:0370:7334"},{"key":"B","text":"2001:DB8:85A3:0:0:8A2E:0370:7334"},{"key":"C","text":"200:8:85:12:37:73:0:34"},{"key":"D","text":"2001:DB8:85:A3:0:0:8A2E:0370:7334"}]'::jsonb),
  ('0d8552b6-6b96-4a8c-a0b2-156a19633928'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Ôn tập về thiết bị và giao thức mạng - Câu hỏi TN

Switch hoạt động chủ yếu ở tầng nào của mô hình OSI?', '[{"key":"A","text":"Tầng vật lý"},{"key":"B","text":"Tầng liên kết dữ liệu"},{"key":"C","text":"Tầng mạng"},{"key":"D","text":"Tầng vận chuyển"}]'::jsonb),
  ('f33887cf-d850-40c0-a7fc-60246decf109'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Ôn tập về thiết bị và giao thức mạng - Câu hỏi TN

Access Point có chức năng gì?', '[{"key":"A","text":"Kết nối các thiết bị không dây với mạng có dây."},{"key":"B","text":"Mã hóa dữ liệu mạng."},{"key":"C","text":"Định tuyến lưu lượng mạng."},{"key":"D","text":"Giám sát và bảo vệ mạng."}]'::jsonb),
  ('9eeeaff0-3309-4809-a93d-2a3b6985571f'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Ôn tập về thiết bị và giao thức mạng - Câu hỏi TN

Thiết bị nào thường được sử dụng để chia sẻ kết nối Internet trong gia đình?', '[{"key":"A","text":"Switch"},{"key":"B","text":"Hub"},{"key":"C","text":"Router"},{"key":"D","text":"Access Point"}]'::jsonb),
  ('f6fe219a-8b8f-41ef-a85f-6d815ea6db20'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Ôn tập về thiết bị và giao thức mạng - Câu hỏi TN

Modem có nhiệm vụ gì trong mạng?', '[{"key":"A","text":"Kết nối các mạng khác nhau."},{"key":"B","text":"Mã hóa dữ liệu truyền tải."},{"key":"C","text":"Chuyển đổi tín hiệu số thành tín hiệu tương tự và ngược lại."},{"key":"D","text":"Giám sát lưu lượng mạng."}]'::jsonb),
  ('6927fca8-2959-4963-a9c0-c88dc54c88bb'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Ôn tập về thiết bị và giao thức mạng - Câu hỏi TN

Thiết bị nào có thể làm tăng phạm vi phủ sóng Wi-Fi trong nhà?', '[{"key":"A","text":"Router"},{"key":"B","text":"Hub"},{"key":"C","text":"Repeater"},{"key":"D","text":"Switch"}]'::jsonb),
  ('fcbde319-35c4-4379-ae83-3c1538fb1244'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Ôn tập về thiết bị và giao thức mạng - Câu hỏi TN

Firewall là gì?', '[{"key":"A","text":"Thiết bị định tuyến lưu lượng mạng."},{"key":"B","text":"Thiết bị giám sát và lọc các gói dữ liệu ra vào mạng để bảo vệ mạng."},{"key":"C","text":"Thiết bị lưu trữ dữ liệu."},{"key":"D","text":"Thiết bị phát sóng Wi-Fi."}]'::jsonb),
  ('630e80bc-6b12-4fb3-af33-f22165bfe74e'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Ôn tập về thiết bị và giao thức mạng - Câu hỏi TN

Để thiết lập kết nối không dây (Wi-Fi) giữa máy tính và Router, bạn cần thực hiện bước nào đầu tiên trên máy tính?', '[{"key":"A","text":"Kết nối cáp mạng từ Router tới máy tính."},{"key":"B","text":"Bật chế độ máy bay."},{"key":"C","text":"Mở danh sách mạng Wi-Fi khả dụng và chọn mạng của bạn."},{"key":"D","text":"Tắt bộ định tuyến (Router)."}]'::jsonb),
  ('477122e8-9e5e-482e-afcc-c153846717d6'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Ôn tập về thiết bị và giao thức mạng - Câu hỏi TN

Khi kết nối máy tính với một router bằng cáp mạng, đầu cáp nào sẽ được cắm vào cổng mạng của máy tính?', '[{"key":"A","text":"Cổng USB"},{"key":"B","text":"Cổng HDMI"},{"key":"C","text":"Cổng Ethernet (RJ-45)"},{"key":"D","text":"Cổng VGA"}]'::jsonb),
  ('54cd2119-5ed3-45da-a9cd-055a38de9d1d'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Ôn tập về thiết bị và giao thức mạng - Câu hỏi TN

Nhóm địa chỉ IP 172.18.*.* có cổng', '[{"key":"A","text":"1."},{"key":"B","text":"2."},{"key":"C","text":"3."},{"key":"D","text":"4."}]'::jsonb),
  ('e53be5d6-4c6a-42a6-a4a2-65ae630a891c'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Ôn tập về thiết bị và giao thức mạng - Câu hỏi TN

Giao thức TCP (Transmission Control Protocol) cung cấp tính năng gì quan trọng nhất?', '[{"key":"A","text":"Giao thức không kết nối"},{"key":"B","text":"Đảm bảo tính toàn vẹn của dữ liệu và kiểm soát lỗi"},{"key":"C","text":"Xác thực người dùng"},{"key":"D","text":"Mã hóa dữ liệu"}]'::jsonb),
  ('bb4aed2e-fe8b-41a1-abb2-6e2bbf7d4f00'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Ôn tập về thiết bị và giao thức mạng - Câu hỏi TN

Giao thức HTTP (Hypertext Transfer Protocol) chủ yếu được sử dụng để làm gì?', '[{"key":"A","text":"Truyền dữ liệu giữa máy chủ và máy khách trên web."},{"key":"B","text":"Kết nối các thiết bị mạng."},{"key":"C","text":"Quản lý địa chỉ IP."},{"key":"D","text":"Kiểm soát lưu lượng mạng."}]'::jsonb),
  ('fa49bd99-4cc3-4165-a4d3-5d6bec40334a'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Ôn tập về thiết bị và giao thức mạng - Câu hỏi TN

Giao thức nào đảm bảo việc truyền tải dữ liệu đến đúng địa chỉ IP?', '[{"key":"A","text":"ARP"},{"key":"B","text":"DHCP"},{"key":"C","text":"DNS"},{"key":"D","text":"ICMP"}]'::jsonb),
  ('2e180f57-cfeb-41f2-ab93-6ac4c320f0e3'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Ôn tập về thiết bị và giao thức mạng - Câu hỏi TN

Giao thức nào được sử dụng để phân giải tên miền thành địa chỉ IP?', '[{"key":"A","text":"FTP"},{"key":"B","text":"DNS"},{"key":"C","text":"DHCP"},{"key":"D","text":"SMTP"}]'::jsonb),
  ('199d8f7c-91b9-49ac-a269-e780c59d8a83'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Ôn tập về thiết bị và giao thức mạng - Câu hỏi TN

Giao thức nào giúp máy tính nhận địa chỉ IP tự động từ máy chủ?', '[{"key":"A","text":"DNS"},{"key":"B","text":"DHCP"},{"key":"C","text":"HTTP"},{"key":"D","text":"ICMP"}]'::jsonb),
  ('6ffeaf33-24c9-4fa9-ac65-3bf52a466fea'::uuid, '12-D', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** CHTN-UU-NHUOC DIEM GIAO TIEP TREN KHONG GIAN MANG

Giao tiếp trong không gian mạng không có hạn chế nào sau đây?', '[{"key":"A","text":"Luôn thiếu ngôn ngữ hình thể, thiếu tín hiệu cảm xúc."},{"key":"B","text":"Nghiện Internet với hàng giờ giao lưu trên mạng."},{"key":"C","text":"Có thể gặp rủi ro về bảo mật và quyền riêng tư."},{"key":"D","text":"Phụ thuộc vào các phương tiện giao tiếp kĩ thuật số."}]'::jsonb),
  ('1484725a-a2c5-4d27-aabc-4d78b1137ba1'::uuid, '12-D', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** CHTN-UU-NHUOC DIEM GIAO TIEP TREN KHONG GIAN MANG

Đặc điểm nào sau đây của giao tiếp trong không gian mạng thể hiện rõ nhất ưu điểm tiết kiệm thời gian, công sức và chi phí?', '[{"key":"A","text":"Tạo điều kiện thuận lợi cho việc lưu trữ nội dung trò chuyện."},{"key":"B","text":"Không cần di chuyển đến cùng một nơi để tham gia."},{"key":"C","text":"Các công cụ giao tiếp đa dạng miễn sao có kết nối mạng."},{"key":"D","text":"Nhiều người có thể tham gia ở các thời điểm khác nhau."}]'::jsonb),
  ('f43bb582-0fb2-48ae-ad4d-3781eeaa4933'::uuid, '12-D', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** CHTN-UU-NHUOC DIEM GIAO TIEP TREN KHONG GIAN MANG

Giao tiếp trong không gian mạng có thể thực hiện mọi lúc, mọi nơi tuy nhiên không có ưu điểm nào sau đây?', '[{"key":"A","text":"Không phụ thuộc vào không gian và địa điểm."},{"key":"B","text":"Không bị hạn chế về thời gian và khoảng cách."},{"key":"C","text":"Người tham gia không cần cùng có mặt tại một thời điểm."},{"key":"D","text":"Người tham gia không cần kết nối Internet."}]'::jsonb),
  ('c332f938-93d8-48b6-a79e-9072f209dc5a'::uuid, '12-D', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** CHTN-UU-NHUOC DIEM GIAO TIEP TREN KHONG GIAN MANG

Đặc điểm nào sau đây của giao tiếp trong không gian mạng mở rộng khả năng tham gia đối với những người khiếm khuyết ngoại hình, khiếm thính hoặc khiếm ngôn?', '[{"key":"A","text":"Cho phép một số lượng lớn người tham gia cùng một lúc."},{"key":"B","text":"Cho phép người không thuận lợi trong giao tiếp trực tiếp tham gia."},{"key":"C","text":"Cho phép kết nối nhiều người cùng sở thích, quan điểm, nhu cầu."},{"key":"D","text":"Cho phép kết nối với công cụ giao tiếp đa dạng."}]'::jsonb),
  ('e30e44b5-2c9c-470a-a5e0-dfec474dbdeb'::uuid, '12-D', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** CHTN-UU-NHUOC DIEM GIAO TIEP TREN KHONG GIAN MANG

Điều nào sau đây đáng tiếc nhất có thể xảy ra vì thiếu ngôn ngữ hình thể, thiếu tín hiệu cảm xúc khi giao tiếp trên không gian mạng qua các phương tiện như tin nhắn, thư điện tử?', '[{"key":"A","text":"Hiểu lầm nội dung văn bản."},{"key":"B","text":"Hiểu lầm về thái độ của người viết."},{"key":"C","text":"Không cảm nhận được cảm xúc của người viết."},{"key":"D","text":"Không thấy được nét mặt của người viết."}]'::jsonb),
  ('ca318dfc-5642-443d-a5d5-5f01d8d3ecd3'::uuid, '12-D', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** CHTN-UU-NHUOC DIEM GIAO TIEP TREN KHONG GIAN MANG

Người nghiện Internet thường mắc phải hạn chế nào sau đây nhất về giao tiếp khi dành quá nhiều thời gian trên không gian mạng để giao lưu?', '[{"key":"A","text":"Lười biếng trong giao tiếp trực tiếp."},{"key":"B","text":"Ngây ngô trong giao tiếp, khó hòa nhập cộng đồng."},{"key":"C","text":"Sống ảo, thích khoe khoang, thể hiện bản thân."},{"key":"D","text":"Ít trải nghiệm cuộc sống thực, tổn hại tinh thần và vật chất."}]'::jsonb),
  ('38845b9e-352a-43bf-a82a-f35d39b9a979'::uuid, '12-D', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** CHTN-UU-NHUOC DIEM GIAO TIEP TREN KHONG GIAN MANG

Khi giao tiếp qua không gian mạng, người sử dụng được lợi ích nào sau đây?', '[{"key":"A","text":"Hạn chế số lượng người tham gia."},{"key":"B","text":"Dễ dàng chia sẻ thông tin."},{"key":"C","text":"Nguy cơ nghiện Internet."},{"key":"D","text":"Thông tin cá nhân dễ bị đánh cắp."}]'::jsonb),
  ('154e2cfb-4c3e-4da9-a78f-bd99080ca0c6'::uuid, '12-D', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** CHTN-UU-NHUOC DIEM GIAO TIEP TREN KHONG GIAN MANG

. Phát biểu nào sau đây không phải là ưu điểm cúa giao tiếp trong thế giới ảo?', '[{"key":"A","text":"Giao tiếp trong thế giới ao có thể diễn ra mọi lúc, mọi nơi."},{"key":"B","text":"Giao tiếp trong thế giới ảo giúp thuận tiện trong việc truyền tải cảm xúc."},{"key":"C","text":"Thế giới ảo cung cấp nhiều công cụ giao tiếp đa dạng."},{"key":"D","text":"Giao tiếp trong thế giới ảo giúp tạo điều kiện thuận lợi cho việc lưu trữ thông tin."}]'::jsonb),
  ('a8010c58-8390-43e2-a99a-d0d1ce0ea624'::uuid, '12-D', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** CHTN-UU-NHUOC DIEM GIAO TIEP TREN KHONG GIAN MANG

. Vấn đề nào sau đây có thể gặp phải khi thường xuyên sử dụng thông tin cá nhân của mình để giao tiếp trên không gian mạng?', '[{"key":"A","text":"Tạo ra sự phụ thuộc vào giao tiếp trực tiếp."},{"key":"B","text":"Dễ bị hacker tấn công và đánh cắp thông tin cá nhân."},{"key":"C","text":"Giảm tốc độ truyền đạt thông tin trong giao tiếp."},{"key":"D","text":"Hạn chế sự truyền tải cảm xúc và tương tác trực tiếp."}]'::jsonb),
  ('b3fbcc64-fa74-4faf-a85c-25223f4aad31'::uuid, '12-D', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** CHTN-UU-NHUOC DIEM GIAO TIEP TREN KHONG GIAN MANG

Giải thích nào sau đây đúng nhất về trường hợp một kẻ xấu mạo danh thông tin cá nhân của một người để lừa đảo gia đình của người đó qua dịch vụ nhắn tin và thư điện tử?', '[{"key":"A","text":"Người đó bị lộ hoặc mất thông tin cá nhân khi giao tiếp trong không gian mạng."},{"key":"B","text":"Người đó dùng cùng mật khẩu cho nhiều tài khoảng, hoặc mật khẩu dễ đoán."},{"key":"C","text":"Người đó đăng nhiều thông tin riêng tư và nhạy cảm của người khác."},{"key":"D","text":"Người đó dành nhiều ngày liên tục trên Internet để giao lưu với bạn bè."}]'::jsonb),
  ('dc071750-34ea-4a91-a619-730a97085ef9'::uuid, '12-D', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** CHTN-UU-NHUOC DIEM GIAO TIEP TREN KHONG GIAN MANG

Có hai bạn ở rất xa nhau, muốn chuyện trò với nhau trên không gian mạng. Hai bạn cần sử dụng loại công cụ giao tiếp nào sau đây để có thể cảm nhận được thái độ, cảm xúc của nhau?', '[{"key":"A","text":"Email (thư điện tử)."},{"key":"B","text":"Message Chat (nhắn tin nhanh bằng văn bản)."},{"key":"C","text":"Voice call (gọi điện trực tuyến sử dụng kênh âm thanh)."},{"key":"D","text":"Video call (gọi điện trực tuyến sử dụng 2 kênh: âm thanh và hình ảnh)."}]'::jsonb),
  ('60e078fc-de38-4019-a01b-fad90c4db042'::uuid, '12-D', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** CHTN-UU-NHUOC DIEM GIAO TIEP TREN KHONG GIAN MANG

Một nhóm các bạn tạo một tập san với chủ đề “Những việc xấu cần phê phán, phản đối trên không gian mạng”. Các bạn đã mắc phải sai lầm nào sau đây khi đưa vào tập san tất cả các thông tin đã tìm được trên Internet về chủ đề.', '[{"key":"A","text":"Tiếp tay cho việc bắt nạt, quấy rối trên không gian mạng."},{"key":"B","text":"Phát tán thông tin không rõ nguồn gốc."},{"key":"C","text":"Sử dụng thông tin chưa được kiểm chứng."},{"key":"D","text":"Phân biệt đối xử sắc tộc, giới tính, tôn giáo ."}]'::jsonb),
  ('31f79089-1353-461d-a2dc-5ee5f5faf6e1'::uuid, '12-F-ICT', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'ict'::public.topic_track, '> 📚 **Tài liệu ôn thi:** 12E - ICT - Bai 12

Công dụng chính của biểu mẫu trên trang web là gì?', '[{"key":"A","text":"Thu thập thông tin người dùng"},{"key":"B","text":"Hiển thị quảng cáo"},{"key":"C","text":"Tải nội dung video"},{"key":"D","text":"Phát nhạc"}]'::jsonb),
  ('efe64594-4751-4fdd-a34b-ad241e6201e5'::uuid, '12-F-ICT', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'ict'::public.topic_track, '> 📚 **Tài liệu ôn thi:** 12E - ICT - Bai 12

Biểu mẫu web có thể chứa những thành phần nào sau đây?', '[{"key":"A","text":"Chỉ ô nhập văn bản"},{"key":"B","text":"Chỉ nút lệnh"},{"key":"C","text":"Cả ô nhập văn bản và nút lệnh"},{"key":"D","text":"Chỉ hình ảnh"}]'::jsonb),
  ('8b3852b5-6965-4650-a2cf-e9297b7ef904'::uuid, '12-F-ICT', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'ict'::public.topic_track, '> 📚 **Tài liệu ôn thi:** 12E - ICT - Bai 12

Khi xuất bản website, chức năng FTP cho phép bạn làm gì?', '[{"key":"A","text":"Lưu trang web vào máy tính cá nhân"},{"key":"B","text":"Gửi email"},{"key":"C","text":"Tải lên máy chủ web"},{"key":"D","text":"Lưu vào USB"}]'::jsonb),
  ('83080ee3-22a4-4736-ac07-efb0aa971f32'::uuid, '12-F-ICT', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'ict'::public.topic_track, '> 📚 **Tài liệu ôn thi:** 12E - ICT - Bai 12

Biểu mẫu có thể được sử dụng để làm gì trong một trang web?', '[{"key":"A","text":"Chỉ thu thập email"},{"key":"B","text":"Thu thập nhiều loại thông tin khác nhau"},{"key":"C","text":"Chỉ để đăng nhập"},{"key":"D","text":"Chỉ để đăng ký nhận bản tin"}]'::jsonb),
  ('c27e0095-a2de-4127-a1d6-f9aaec135bad'::uuid, '12-F-ICT', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'ict'::public.topic_track, '> 📚 **Tài liệu ôn thi:** 12E - ICT - Bai 12

Tính năng kéo thả trong phần mềm tạo website có ý nghĩa gì?', '[{"key":"A","text":"Giúp chỉnh sửa mã nguồn dễ dàng hơn"},{"key":"B","text":"Cho phép người dùng thêm nội dung vào website mà không cần biết lập trình"},{"key":"C","text":"Giúp tối ưu hóa tốc độ tải trang"},{"key":"D","text":"Giúp website bảo mật tốt hơn"}]'::jsonb),
  ('d850acd5-30b4-4f2e-ab06-25531240d2c9'::uuid, '12-F-ICT', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'ict'::public.topic_track, '> 📚 **Tài liệu ôn thi:** 12E - ICT - Bai 12

Một nhóm học sinh muốn tạo một website như một sổ nhật kí để lưu lại các sự kiện của lớp trong những năm học cấp THPT. Trong mỗi năm học, các sự kiện được ghi lại bằng hình ảnh có chú thích kèm theo. Trên thanh điều hướng, nhóm học sinh mong muốn có bảng chọn chứa các liên kết đến các chủ đề con ứng với mỗi năm học, có liên kết phân cấp đến các trang con ứng với mỗi sự kiện của năm học đó. Mỗi sự kiện được lưu lại bởi nhiều ảnh chụp và chú thích tương ứng với từng ảnh.
Các ý kiến của các thành viên trong nhóm làm website như sau:', '[{"key":"a","text":"Các phần mềm tạo website không có sẵn các mẫu (templates hoặc themes) phù hợp theo mong muốn trên."},{"key":"b","text":"Website nên có thanh điều hướng chứa các liên kết đến các chủ đề con tương ứng với mỗi năm học."},{"key":"c","text":"Sử dụng các mẫu điều hướng có sẵn phù hợp hoặc sử dụng tính năng như Ad Subpage hoặc Add Submenu trong các phần mềm để tạo thanh điều hướng nhiều cấp như vậy."},{"key":"d","text":"Để tạo các trang tương ứng với mỗi sự kiện, nội dung trang bao gồm tập hợp các ảnh xuất hiện theo dạng băng chuyền (hoặc thanh trượt), cần xác định vị trí cho tim ảnh, nhập chú thích, tiếp đó tải lên từng ảnh vào vị trí phù hợp với chú thích."}]'::jsonb),
  ('ec23ee41-ff88-4609-a1b3-2040ca33b342'::uuid, '12-F-ICT', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'ict'::public.topic_track, '> 📚 **Tài liệu ôn thi:** 12E - ICT - Bai 12

Một nhóm học sinh muốn xây dựng một website giới thiệu các hoạt động trong mùa hè của đoàn thanh niên trường. Website có một trang “Giới thiệu” với nội dung tiếng là các poster về một số dự án sẽ thực hiện trong ba tháng hè. Các poster này do các trưởng nhóm dự án thiết kế để đưa thông tin chính về dự án như mục tiêu, địa điểm, thời gian,... Ngoài ra, website có một trang “Đăng kí” có chứa biểu mẫu để nhận thông tin đăng kí tham gia các dự án.
Nhóm xây dựng website đã đưa ra một vài ý kiến để thực hiện như sau:', '[{"key":"a","text":"Các phần mềm thiết kế website miễn phí có cung cấp các tính năng, các mẫu để cho nhóm có thể tự xây dựng được website."},{"key":"b","text":"Không thể sử dụng các ảnh khác nhau để làm hình nền cho phần đầu trang và phần nội dung của các trang web."},{"key":"c","text":"Các phần mềm xây dựng website không hỗ trợ các mẫu poster phong phú nên cần tạo poster từ phần mềm thiết kế đồ hoạ khác và chèn vào trang web bằng tính năng chèn ảnh."},{"key":"d","text":"Khi chèn biểu mẫu để tiếp nhận đăng kí tham gia tình nguyện, cần sử dụng các ô nhập văn bản để người dùng nhập thông tin cá nhân. Để cho người dùng chọn một dự án mong muốn tham gia, có thể chèn một đối tượng dạng danh sách thả xuống bao gồm tên các dự án, người dùng chỉ cần nháy chuột chọn một dự án phù hợp trong danh sách."}]'::jsonb)
) AS v(id, topic_code, question_type, cognitive_level, track, content_md, options)
JOIN public.topics t ON t.code = v.topic_code
ON CONFLICT (id) DO NOTHING;

INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
SELECT v.question_id, v.correct_answer, v.explanation_md
FROM (VALUES
  ('7913c373-d523-4cb0-a330-1f159deaf281'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Phân tích dữ liệu y tế cá nhân để đưa ra chẩn đoán bệnh'),
  ('819a2ebf-8864-4f9c-aa95-4002a4d46cee'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: AI tạo ra những việc làm mới và thay thế một số công việc hiện có'),
  ('e05c3164-844b-46ad-ac7e-eecf3f287ce7'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: MYCIN – hệ chuyên gia trong lĩnh vực y tế.'),
  ('f4e5827f-2597-4d25-a59e-c69ed2fc9a7d'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Switch.'),
  ('7668db48-39e7-4cf3-ab2d-506290d7127e'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: 192.168.12.211.'),
  ('717cfd6f-44f6-4754-af78-32c5b0a28971'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Chọn phòng có diện tích rộng'),
  ('66c87fd7-21d6-4b70-a1c9-e1eca2ed9293'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Cáp USB-C sang LAN.'),
  ('259cf782-db13-49d0-a728-eaa29794ec10'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Kiểm tra kết nối.'),
  ('7b65102c-27a8-4c9f-a131-5b487abf7a8d'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Chọn Network trong File Explorer.'),
  ('c15d6af4-e338-4631-aa25-19ea82350e91'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Wifi.'),
  ('2b343fe1-a17f-4419-a230-e6cd86630fbb'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Webcam'),
  ('f7a641fd-816f-4ffc-a7d1-eeade7f726a1'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Sóng điện từ'),
  ('56e1bf93-be6c-4ca9-ab76-6a4a1bb16153'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Switch và cáp mạng'),
  ('4406cb33-a365-4b41-a487-1eda741533dc'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Access Point.'),
  ('652c463d-d317-44c9-acea-f7e1f99c015d'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Cổng WAN.'),
  ('1f6002b6-c28e-4efa-aef4-c34ebd236972'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: MAC.'),
  ('e8f738e5-14e2-443a-abd3-87c9af49747e'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: LAN.'),
  ('572a0665-004b-49f9-a501-f2cd79218f34'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Bộ định tuyến.'),
  ('cbb77a1f-73d0-4068-a55b-821a7b5170f0'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Sóng vô tuyến điện.'),
  ('73a9bd33-0da8-41d2-aa0d-779c950307fd'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Modem quay số.'),
  ('e1ddc25c-f332-40db-a2d5-f0754a6a5c4f'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Router.'),
  ('421ff212-d1e0-4e2f-ab59-d45bcc826fff'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Kết nối các thiết bị đầu cuối qua sóng Wi-Fi giúp giảm chi phí thiết lập LAN.'),
  ('493a7db7-630e-4931-a498-82e5485e30c8'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Mạng WLAN.'),
  ('b592615c-d637-4212-a2c5-d5316ad8236d'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Chuyển đổi từ tín hiệu tương tự sang dữ liệu số và ngược lại.'),
  ('4ddb595b-b17d-44be-a3f5-995796dfc235'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Router.'),
  ('fb982417-d15a-4332-ae29-6b4bfab674a9'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Kết nối các thiết bị không dây vào mạng. Cho phép kết nối nhiều thiết bị vào mạng.'),
  ('bf892a83-8fe9-4cd8-a709-a4354d68388e'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Các thiết bị khác thông qua cổng USB - C.'),
  ('e5f6fda2-9b82-4280-a7f3-e727eb1f722b'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Mở rộng băng thông của đường truyền (số bit truyền trên giây).'),
  ('95779c82-fbae-4e57-a69e-247a867fa505'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Giải nén dữ liệu.'),
  ('323f3fdd-b75a-4cfb-ae9d-61b7558f7dd4'::uuid, '{"a":true,"b":true,"c":false,"d":false}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Đúng; b) Đúng; c) Sai; d) Sai.'),
  ('a006799a-9129-4a31-a2dc-eff8b3ef6353'::uuid, '{"a":false,"b":false,"c":true,"d":false}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Sai; b) Sai; c) Đúng; d) Sai.'),
  ('86e793f1-2aba-4ca5-acb4-5a6fe41c01f1'::uuid, '{"a":true,"b":true,"c":false,"d":true}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Đúng; b) Đúng; c) Sai; d) Đúng.'),
  ('26543776-0f26-4f18-a4d0-52c245d6d028'::uuid, '{"a":true,"b":true,"c":false,"d":false}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Đúng; b) Đúng; c) Sai; d) Sai.'),
  ('d3c4b750-3a85-40d2-a12d-a00b18ca0ccb'::uuid, '{"a":true,"b":false,"c":true,"d":false}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Đúng; b) Sai; c) Đúng; d) Sai.'),
  ('1656bb76-c029-4165-add0-9cfd9b159938'::uuid, '{"a":false,"b":true,"c":false,"d":false}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Sai; b) Đúng; c) Sai; d) Sai.'),
  ('cbd54e1a-6d08-4689-a3b1-020830dd2968'::uuid, '{"a":true,"b":false,"c":true,"d":true}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Đúng; b) Sai; c) Đúng; d) Đúng.'),
  ('fcf65f99-0455-489c-a846-997dbd630a89'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Cách thức hoạt động.'),
  ('56c3bc01-7fa6-4155-ac58-488719e391f4'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: RJ45.'),
  ('03f8366e-0a9b-4312-ae3a-d74230412e0a'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Giao thức SMTP.'),
  ('0a095cde-79da-4f82-a648-1cff7b1a0eea'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Thiết lập kết nối giữa hai máy tính.'),
  ('6bf8f05b-fa19-41cf-ac0a-d0ac8b58830f'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Mạng máy tính trong một phạm vi nhỏ như tòa nhà.'),
  ('bc135c0d-59cf-4dc5-acbd-dbf2eafb3e6e'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: 4'),
  ('963c4b09-3648-4e5b-afd3-1254fc907384'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: 8'),
  ('368f72eb-ef25-4afd-a0f2-329a6f0e89a6'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Chuyển đổi tín hiệu từ nhà cung cấp dịch vụ Internet thành tín hiệu kỹ thuật số.'),
  ('187ef369-59f0-4c6c-ae9d-db76c6c91552'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Camera.'),
  ('61b8d694-26de-4c1d-a9a6-880d94f4b88a'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Trình duyệt sẽ hiển thị thông báo lỗi không tìm thấy trang web.'),
  ('ef0d00c3-cfb6-4e9e-ae1f-d4dc3aab898d'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: 2001:DB8:85:A3:0:0:8A2E:0370:7334'),
  ('0d8552b6-6b96-4a8c-a0b2-156a19633928'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Tầng liên kết dữ liệu'),
  ('f33887cf-d850-40c0-a7fc-60246decf109'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Kết nối các thiết bị không dây với mạng có dây.'),
  ('9eeeaff0-3309-4809-a93d-2a3b6985571f'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Router'),
  ('f6fe219a-8b8f-41ef-a85f-6d815ea6db20'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Chuyển đổi tín hiệu số thành tín hiệu tương tự và ngược lại.'),
  ('6927fca8-2959-4963-a9c0-c88dc54c88bb'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Repeater'),
  ('fcbde319-35c4-4379-ae83-3c1538fb1244'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Thiết bị giám sát và lọc các gói dữ liệu ra vào mạng để bảo vệ mạng.'),
  ('630e80bc-6b12-4fb3-af33-f22165bfe74e'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Mở danh sách mạng Wi-Fi khả dụng và chọn mạng của bạn.'),
  ('477122e8-9e5e-482e-afcc-c153846717d6'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Cổng Ethernet (RJ-45)'),
  ('54cd2119-5ed3-45da-a9cd-055a38de9d1d'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: 2.'),
  ('e53be5d6-4c6a-42a6-a4a2-65ae630a891c'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Đảm bảo tính toàn vẹn của dữ liệu và kiểm soát lỗi'),
  ('bb4aed2e-fe8b-41a1-abb2-6e2bbf7d4f00'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Truyền dữ liệu giữa máy chủ và máy khách trên web.'),
  ('fa49bd99-4cc3-4165-a4d3-5d6bec40334a'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: ARP'),
  ('2e180f57-cfeb-41f2-ab93-6ac4c320f0e3'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: DNS'),
  ('199d8f7c-91b9-49ac-a269-e780c59d8a83'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: DHCP'),
  ('6ffeaf33-24c9-4fa9-ac65-3bf52a466fea'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Luôn thiếu ngôn ngữ hình thể, thiếu tín hiệu cảm xúc.'),
  ('1484725a-a2c5-4d27-aabc-4d78b1137ba1'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Không cần di chuyển đến cùng một nơi để tham gia.'),
  ('f43bb582-0fb2-48ae-ad4d-3781eeaa4933'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Người tham gia không cần kết nối Internet.'),
  ('c332f938-93d8-48b6-a79e-9072f209dc5a'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Cho phép người không thuận lợi trong giao tiếp trực tiếp tham gia.'),
  ('e30e44b5-2c9c-470a-a5e0-dfec474dbdeb'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Hiểu lầm về thái độ của người viết.'),
  ('ca318dfc-5642-443d-a5d5-5f01d8d3ecd3'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Ngây ngô trong giao tiếp, khó hòa nhập cộng đồng.'),
  ('38845b9e-352a-43bf-a82a-f35d39b9a979'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Dễ dàng chia sẻ thông tin.'),
  ('154e2cfb-4c3e-4da9-a78f-bd99080ca0c6'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Giao tiếp trong thế giới ảo giúp thuận tiện trong việc truyền tải cảm xúc.'),
  ('a8010c58-8390-43e2-a99a-d0d1ce0ea624'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Dễ bị hacker tấn công và đánh cắp thông tin cá nhân.'),
  ('b3fbcc64-fa74-4faf-a85c-25223f4aad31'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Người đó bị lộ hoặc mất thông tin cá nhân khi giao tiếp trong không gian mạng.'),
  ('dc071750-34ea-4a91-a619-730a97085ef9'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Video call (gọi điện trực tuyến sử dụng 2 kênh: âm thanh và hình ảnh).'),
  ('60e078fc-de38-4019-a01b-fad90c4db042'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Sử dụng thông tin chưa được kiểm chứng.'),
  ('31f79089-1353-461d-a2dc-5ee5f5faf6e1'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Thu thập thông tin người dùng'),
  ('efe64594-4751-4fdd-a34b-ad241e6201e5'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Cả ô nhập văn bản và nút lệnh'),
  ('8b3852b5-6965-4650-a2cf-e9297b7ef904'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Tải lên máy chủ web'),
  ('83080ee3-22a4-4736-ac07-efb0aa971f32'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Thu thập nhiều loại thông tin khác nhau'),
  ('c27e0095-a2de-4127-a1d6-f9aaec135bad'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Cho phép người dùng thêm nội dung vào website mà không cần biết lập trình'),
  ('d850acd5-30b4-4f2e-ab06-25531240d2c9'::uuid, '{"a":false,"b":true,"c":true,"d":true}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Sai; b) Đúng; c) Đúng; d) Đúng.'),
  ('ec23ee41-ff88-4609-a1b3-2040ca33b342'::uuid, '{"a":true,"b":false,"c":true,"d":true}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Đúng; b) Sai; c) Đúng; d) Đúng.')
) AS v(question_id, correct_answer, explanation_md)
JOIN public.questions q ON q.id = v.question_id
ON CONFLICT (question_id) DO NOTHING;

-- Batch 10 (80 câu)
INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
SELECT v.id, t.id, NULL, v.question_type, v.cognitive_level, v.track, v.content_md, v.options, false, true, false
FROM (VALUES
  ('8ad11172-704f-4db9-a8ce-fce01035eca0'::uuid, '12-F-ICT', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'ict'::public.topic_track, '> 📚 **Tài liệu ôn thi:** CH TRẮC NGHIỆM

Phần chân trang của trang web thường chứa những thông tin gì?', '[{"key":"A","text":"Logo và tiêu đề"},{"key":"B","text":"Nội dung chính"},{"key":"C","text":"Thông tin bản quyền và liên kết liên hệ"},{"key":"D","text":"Liên kết điều hướng"}]'::jsonb),
  ('fa69335e-c75b-4a7b-aeb7-1ff1e1642adf'::uuid, '12-F-ICT', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'ict'::public.topic_track, '> 📚 **Tài liệu ôn thi:** CH TRẮC NGHIỆM

Phát biểu nào sau đây KHÔNG đúng về thanh điều hướng trong trang web?', '[{"key":"A","text":"Hiển thị trên tất cả các trang web."},{"key":"B","text":"Thanh điều hướng có thể có 1 hoặc nhiều cấp."},{"key":"C","text":"Không chứa liên kết đến các website khác."},{"key":"D","text":"Thanh điều hướng giúp người dùng di chuyển nhanh tới các chuyên mục mình quan tâm bằng cách chọn vào mục tương ứng."}]'::jsonb),
  ('3351609c-54c8-40f5-af34-951504bb38b2'::uuid, '12-F-ICT', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'ict'::public.topic_track, '> 📚 **Tài liệu ôn thi:** CH TRẮC NGHIỆM

Khi tạo một trang web mới trong Mobirise, bước đầu tiên là gì?', '[{"key":"A","text":"Chọn màu sắc chủ đạo"},{"key":"B","text":"Đặt tên cho dự án và chọn chủ đề"},{"key":"C","text":"Viết nội dung trang chủ"},{"key":"D","text":"Thêm block vào trang"}]'::jsonb),
  ('79c08549-2045-4c6d-a99d-d6b0cc6b7512'::uuid, '12-F-ICT', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'ict'::public.topic_track, '> 📚 **Tài liệu ôn thi:** CH TRẮC NGHIỆM

Xem xét các nhận định sau về cấu trúc của một website:', '[{"key":"a","text":"Một website có 1 trang chủ, có thể không có trang chuyên mục và nhiều trang chi tiết."},{"key":"b","text":"Một website có 1 trang chủ, một số trang chuyên mục, nhiều trang chi tiết."},{"key":"c","text":"Trang chuyên mục chứa trang chủ."},{"key":"d","text":"Trang chuyên mục chứa liên kết đến trang chi tiết."}]'::jsonb),
  ('2a3c5c85-7b7a-4279-ab43-b4d4e50a6da2'::uuid, '12-F-ICT', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'ict'::public.topic_track, '> 📚 **Tài liệu ôn thi:** CH TRẮC NGHIỆM

Bạn đang thiết kế thanh điều hướng cho một website học tập trực tuyến về lập trình. Bạn muốn người dùng dễ dàng tìm thấy các khóa học, tài liệu và diễn đàn.
Những yếu tố nào sau đây cần được cân nhắc khi thiết kế thanh điều hướng?', '[{"key":"a","text":"Số lượng các mục trong thanh điều hướng nên càng nhiều càng tốt để đảm bảo đầy đủ các chức năng."},{"key":"b","text":"Các mục trong thanh điều hướng nên được sắp xếp theo thứ tự ưu tiên, từ quan trọng đến ít quan trọng."},{"key":"c","text":"Sử dụng các icon hoặc hình ảnh minh họa để giúp người dùng dễ dàng nhận biết các mục."},{"key":"d","text":"Thanh điều hướng nên được cố định ở đầu trang để người dùng dễ dàng truy cập."}]'::jsonb),
  ('d23aa559-cc04-4c0c-a6f8-be9b1b459303'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** ÔN TẬP BÀI 8 ĐỊNH DẠNG VĂN BẢN

Trên trang HTML, giá trị màu sắc được sử dụng theo giá trị trong hệ màu nào?', '[{"key":"A","text":"RBG."},{"key":"B","text":"CMYK."},{"key":"C","text":"RGB."},{"key":"D","text":"RYB."}]'::jsonb),
  ('a18786ad-177b-4373-ac90-f94178142c67'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** ÔN TẬP BÀI 8 ĐỊNH DẠNG VĂN BẢN

Giá trị nào trong thuộc tính style dùng để định dạng cỡ chữ?', '[{"key":"A","text":"Color:màu."},{"key":"B","text":"font-family:tên phông."},{"key":"C","text":"Font-size:cỡ."},{"key":"D","text":"Background-color:tên màu."}]'::jsonb),
  ('0cf95b21-d228-475f-a8f1-620143222b43'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** ÔN TẬP BÀI 8 ĐỊNH DẠNG VĂN BẢN

Để giảm cỡ chữ, em sử dụng thẻ nào trong HTML?', '[{"key":"A","text":"<small>."},{"key":"B","text":"<downsize>."},{"key":"C","text":"<sup>."},{"key":"D","text":"<figure>."}]'::jsonb),
  ('f232f1b2-21c0-47ef-a95a-28ca40579dd5'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** ÔN TẬP BÀI 8 ĐỊNH DẠNG VĂN BẢN

Trong HTML5, thẻ nào dùng để đánh dấu xoá (bằng nét gạch giữa chữ)?', '[{"key":"A","text":"<u>."},{"key":"B","text":"<del>."},{"key":"C","text":"<cut>."},{"key":"D","text":"<remove>."}]'::jsonb),
  ('37b7f99b-c77e-49eb-aa4f-53c7c924ba92'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** ÔN TẬP BÀI 8 ĐỊNH DẠNG VĂN BẢN

Trong HTML5, đoạn mã dùng để hiển thị dòng chữ Note là', '[{"key":"A","text":"<p><u>Note</u></p>."},{"key":"B","text":"<p style=\"font-decoration:underline\">Note</p>."},{"key":"C","text":"<p style=\"text-decoration:underline\">Note</p>."},{"key":"D","text":"<p style=\"font-style:underline\">Note</p>."}]'::jsonb),
  ('98c68fb4-4aff-4bfa-a81c-bf8951621e53'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** ÔN TẬP BÀI 8 ĐỊNH DẠNG VĂN BẢN

Để định dạng kiểu chữ đậm và chữ màu đỏ cho tiêu đề “Lịch sử phát triển HTML”, em cần viết mã HTML như thế nào?', '[{"key":"A","text":"<h1 style=\"color:red\"><em>Lịch sử phát triển của HTML</em></h1>."},{"key":"B","text":"<h1 style=\"color:rgb(205, 0, 0)\"><b>Lịch sử phát triển của HTML</b></h1>."},{"key":"C","text":"<p style=\"color:red\"><strong>Lịch sử phát triển của HTML</strong></p>."},{"key":"D","text":"<h1 style=\"color:red\"><strong>Lịch sử phát triển của HTML</strong></h1>."}]'::jsonb),
  ('f860802b-fa20-41ff-a44a-bcd87e852600'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** ÔN TẬP BÀI 8 ĐỊNH DẠNG VĂN BẢN

Để đưa tiêu đề “Lịch sử phát triển HTML” ra giữa trang, em cần viết mã HTML như thế nào?', '[{"key":"A","text":"<h1 style=\"text-align:center\">Lịch sử phát triển của HTML</h1>."},{"key":"B","text":"<h1 style=\"text-position:center\">Lịch sử phát triển của HTML</h1>."},{"key":"C","text":"<h1 style=\"vertical-align:center\">Lịch sử phát triển của HTML</h1>."},{"key":"D","text":"<h1 style=\"text-decoration\">Lịch sử phát triển của HTML</h1>."}]'::jsonb),
  ('19e8e7d8-2f70-406c-a282-c2504c9b01f9'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** ÔN TẬP BÀI 8 ĐỊNH DẠNG VĂN BẢN

Thẻ <br> được sử dụng để làm gì?', '[{"key":"A","text":"Xuống dòng."},{"key":"B","text":"Gạch chân một đoạn văn bản."},{"key":"C","text":"In đậm một đoạn văn bản."},{"key":"D","text":"In nghiêng một đoạn văn bản"}]'::jsonb),
  ('4918e671-d5d3-451c-a68c-d285125f7175'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** ÔN TẬP BÀI 8 ĐỊNH DẠNG VĂN BẢN

Bạn muốn đánh dấu một đoạn văn bản để người đọc chú ý, bạn sẽ sử dụng thẻ nào?', '[{"key":"A","text":"<mark>"},{"key":"B","text":"<i>"},{"key":"C","text":"<b>"},{"key":"D","text":"<del>"}]'::jsonb),
  ('dc1a3d09-b48f-4b1f-aa34-99d1265ce5e6'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** CAU TRUC HTML - KNTT - NGOC LINH

HTML được gọi là ngôn ngữ gì sau đây?', '[{"key":"A","text":"Ngôn ngữ lập trình siêu văn bản."},{"key":"B","text":"Ngôn ngữ thiết kế siêu văn bản."},{"key":"C","text":"Ngôn ngữ đánh dấu siêu văn bản."},{"key":"D","text":"Ngôn ngữ trình bày siêu văn bản."}]'::jsonb),
  ('b7424cb0-5590-4449-abfc-04aecb22cec4'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** CAU TRUC HTML - KNTT - NGOC LINH

Phương án nào sau đây thể hiện phần mở rộng của trang HTML?', '[{"key":"A","text":".hltm"},{"key":"B","text":".hml"},{"key":"C","text":".htl"},{"key":"D","text":".html"}]'::jsonb),
  ('3a5b40d5-7c93-4269-aa04-8aba777bb6d5'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** CAU TRUC HTML - KNTT - NGOC LINH

Em sử dụng thẻ nào sau đây để chèn dòng kẻ ngang vào trang HTML?', '[{"key":"A","text":"<br/>."},{"key":"B","text":"<hr/>."},{"key":"C","text":"<qr/>."},{"key":"D","text":"<dr/>."}]'::jsonb),
  ('17fc551e-db3a-464a-ac5e-6c95ee21de6a'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** CAU TRUC HTML - KNTT - NGOC LINH

HTML5 KHÔNG hỗ trợ thẻ nào sau đây?', '[{"key":"A","text":"<em>."},{"key":"B","text":"<u>."},{"key":"C","text":"<strong>."},{"key":"D","text":"<del>."}]'::jsonb),
  ('79334a60-586e-4a88-afa6-6847bcca088c'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** CAU TRUC HTML - KNTT - NGOC LINH

Thẻ HTML nào sau đây dùng để tạo các ô dữ liệu trong bảng?', '[{"key":"A","text":"<td>."},{"key":"B","text":"<th>."},{"key":"C","text":"<table>."},{"key":"D","text":"<tr>."}]'::jsonb),
  ('b20ede0b-62c1-4c4f-a878-c4949c472c48'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** CAU TRUC HTML - KNTT - NGOC LINH

Phương án nào sau đây chỉ ra đúng khái niệm siêu văn bản?', '[{"key":"A","text":"Siêu văn bản là văn bản chứa nhiều loại dữ liệu và các liên kết tới siêu văn bản khác."},{"key":"B","text":"Siêu văn bản là văn bản chứa nhiều loại dữ liệu và không liên kết tới siêu văn bản khác."},{"key":"C","text":"Siêu văn bản là văn bản chứa dữ liệu và các liên kết tới siêu văn bản khác."},{"key":"D","text":"Siêu văn bản là văn bản chứa dữ liệu."}]'::jsonb),
  ('8470373e-2027-45f1-ae6f-8180956e0b48'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** CAU TRUC HTML - KNTT - NGOC LINH

Phương án nào sau đây chỉ ra đúng khái niệm đường dẫn tuyệt đối?', '[{"key":"A","text":"Địa chỉ đầy đủ gồm giao thức (http:// hoặc https://), tên miền, tên đường dẫn đến tài liệu"},{"key":"B","text":"Đường dẫn tới tài liệu, thường không bao gồm giao thức hay tên miền."},{"key":"C","text":"Địa chỉ giao thức đầy đủ, bao gồm đường dẫn đến tài liệu"},{"key":"D","text":"Đường dẫn đầy đủ gồm giao thức (http:// hoặc https://), thường không bao gồm giao thức hay tên miền."}]'::jsonb),
  ('1d973049-2a7d-446c-a9e1-00ef33d6d8b7'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** CAU TRUC HTML - KNTT - NGOC LINH

Trong các phương án dưới đây, dường dẫn nào là đường dẫn tuyệt đối?', '[{"key":"A","text":"html/cach_tao_lien_ket.html."},{"key":"B","text":"index/baitap1.html."},{"key":"C","text":"http://facebook.com."},{"key":"D","text":"mail.google.com/mail/u/0/#inbox."}]'::jsonb),
  ('dd8979ef-9f92-4f63-a363-eec733407ec9'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** CAU TRUC HTML - KNTT - NGOC LINH

Từ khóa nào sau đây là tên siêu văn bản?', '[{"key":"A","text":"hyperlink."},{"key":"B","text":"hypertxt."},{"key":"C","text":"hyperpage."},{"key":"D","text":"hypertext."}]'::jsonb),
  ('12bc2c48-9d04-4a04-abcb-2e95dbc8c477'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** CAU TRUC HTML - KNTT - NGOC LINH

Để chèn ảnh vào trang web ta sử dụng thẻ nào sau đây?', '[{"key":"A","text":"<img>."},{"key":"B","text":"<src>."},{"key":"C","text":"<png>."},{"key":"D","text":"<picture>."}]'::jsonb),
  ('d538ead5-d6cc-4d1e-a1fc-91eccb513bc7'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** CAU TRUC HTML - KNTT - NGOC LINH

Để thiết lập kích thước ảnh cho thẻ <img>, ta sử dụng thuộc tính nào sau đây?', '[{"key":"A","text":"Crop, Height."},{"key":"B","text":"Crap, Width."},{"key":"C","text":"Width, Height."},{"key":"D","text":"Crop, Align."}]'::jsonb),
  ('368f9bff-a405-4397-a087-c88aa81d9b8a'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** CAU TRUC HTML - KNTT - NGOC LINH

Phương án nào sau đây chỉ ra đúng công dụng thẻ <iframe>?', '[{"key":"A","text":"Chèn một đường dẫn vào trong trang web khác."},{"key":"B","text":"Chèn một dòng hoặc một đoạn văn bản vào trang web."},{"key":"C","text":"Chèn file đa phương tiện vào một trang web khác."},{"key":"D","text":"Chèn một trang web hoặc một tài nguyên web vào trong một trang web khác."}]'::jsonb),
  ('55541d08-a2d7-48f5-aca2-3f345cb92d6b'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** CD F12- bai 7 html va cau truc trang web NGUYENTHIHIEU

Phương án nào sau đây là tên của một phần mềm soạn thảo HTML?', '[{"key":"A","text":"Mozilla Firefox."},{"key":"B","text":"w3schools.com."},{"key":"C","text":"Spotify."},{"key":"D","text":"Sublime Text."}]'::jsonb),
  ('54ed4d47-98e0-4553-a2c4-38a1dcc56532'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** CD F12- bai 7 html va cau truc trang web NGUYENTHIHIEU

Phiên bản hiện tại của HTML là', '[{"key":"A","text":"HTML4."},{"key":"B","text":"HTML5."},{"key":"C","text":"HTML6."},{"key":"D","text":"HTML7."}]'::jsonb),
  ('cbfc28af-cf58-4fc7-a8b3-1968b985dac1'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** CD F12- bai 7 html va cau truc trang web NGUYENTHIHIEU

Đoạn mã HTML của câu “The RMS Titanic, a luxury steamship, sank on April 15, 1912 after striking an iceberg.” là', '[{"key":"A","text":"<p>The <b>RMS Titanic</b>, a luxury steamship, sank on <i>April 15, 1912</i> after striking an iceberg.</p>."},{"key":"B","text":"<p>The <i>RMS Titanic</i>, a luxury steamship, sank on <u>April 15, 1912</u> after striking an iceberg.</p>."},{"key":"C","text":"<p>The <u>RMS Titanic</u>, a luxury steamship, sank on <b>April 15, 1912</b> after striking an iceberg.</p>."},{"key":"D","text":"<p>The <i>RMS Titanic</i>, a luxury steamship, sank on <b>April 15, 1912</b> after striking an iceberg.</p>."}]'::jsonb),
  ('1330f640-5746-4b04-af34-d8edb2591686'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** CD F12- bai 7 html va cau truc trang web NGUYENTHIHIEU

Để phần mềm Notepad hiển thị và hỗ trợ soạn thảo HTML em cần thực hiện lệnh gì?', '[{"key":"A","text":"View Syntax HTML."},{"key":"B","text":"View H HTML."},{"key":"C","text":"Language H HTML."},{"key":"D","text":"Language Syntax HTML."}]'::jsonb),
  ('132ebe6d-7eaf-4b3b-ad5d-76fec1466910'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chủ đề F lớp 12 trắc nghiệm Hải Lê

Thẻ nào sau đây không được sử dụng để xác định một đoạn hoặc một khối văn bản?', '[{"key":"A","text":"<p>…</p>"},{"key":"B","text":"<div>…</div>"},{"key":"C","text":"<em>…</em>"},{"key":"D","text":"<span>…</span>"}]'::jsonb),
  ('1f124964-74b3-4f58-aa61-7018370089ae'::uuid, '12-F', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chủ đề F lớp 12 trắc nghiệm Hải Lê

Đâu không phải là một địa chỉ liên kết được đặt trong một siêu liên kết?', '[{"key":"A","text":"http://fit.hnue.edu.vn/index.html"},{"key":"B","text":"https://hnue.edu.vn/index.html"},{"key":"C","text":"ftp://hnue.edu.vn/index.html"},{"key":"D","text":"img://fit/index.html"}]'::jsonb),
  ('d803e22f-3283-4043-a02e-589d80611486'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chủ đề F lớp 12 trắc nghiệm Hải Lê

Địa chỉ URL nào sau đây là đúng?', '[{"key":"A","text":"fit.hnue.edu.vn"},{"key":"B","text":"https://fit.hnue.edu.vn"},{"key":"C","text":"http://hnue.edu.vn/index.html"},{"key":"D","text":"C://fit.hnue.edu.vn"}]'::jsonb),
  ('32f8b546-69ce-458b-aaff-6f3104a33fc3'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chủ đề F lớp 12 trắc nghiệm Hải Lê

Khi nhấp chuột vào một siêu liên kết, theo mặc định, nội dung trang web liên kết sẽ hiển thị ở đâu?', '[{"key":"A","text":"Trong cửa sổ trình duyệt hiện tại."},{"key":"B","text":"Trong một cửa sổ trình duyệt mới."},{"key":"C","text":"Trong một tab mới của trình duyệt."},{"key":"D","text":"Trong một cửa sổ mới."}]'::jsonb),
  ('350eb1d5-0fec-48b5-ae13-3c8d3145e702'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chủ đề F lớp 12 trắc nghiệm Hải Lê

Khi đặt một siêu liên kết vào một đoạn văn bản nào đó, đoạn văn bản sẽ có định dạng mặc định là gì?', '[{"key":"A","text":"In nghiêng và màu xanh."},{"key":"B","text":"In nghiêng và gạch dưới."},{"key":"C","text":"Gạch dưới và màu xanh."},{"key":"D","text":"Gạch dưới và màu tím."}]'::jsonb),
  ('afd4a344-82fd-4cfd-ad62-f19de16fb5b4'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chủ đề F lớp 12 trắc nghiệm Hải Lê

Thành phần nào sau đây không có trong thẻ hiển thị ảnh của HTML?', '[{"key":"A","text":"img"},{"key":"B","text":"src"},{"key":"C","text":"alt"},{"key":"D","text":"size"}]'::jsonb),
  ('5451fe26-1a5e-4aed-acae-daa472a9db91'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chủ đề F lớp 12 trắc nghiệm Hải Lê

Thuộc tính nào sau đây không có trong thẻ hiển thị âm thanh?', '[{"key":"A","text":"autoplay"},{"key":"B","text":"width, height"},{"key":"C","text":"alt"},{"key":"D","text":"src"}]'::jsonb),
  ('c90f8fe0-82f1-401a-a2aa-89431960a878'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chủ đề F lớp 12 trắc nghiệm Hải Lê

Thẻ HTML nào sau đây được sử dụng để tạo các dòng trong bảng?', '[{"key":"A","text":"<th>"},{"key":"B","text":"<tl>"},{"key":"C","text":"<tr>"},{"key":"D","text":"<trow>"}]'::jsonb),
  ('949d5944-42f5-44d1-ae18-bf8788515caa'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chủ đề F lớp 12 trắc nghiệm Hải Lê

Thẻ HTML nào sau đây được sử dụng để liệt kê các danh mục trong một danh sách?', '[{"key":"A","text":"<li>"},{"key":"B","text":"<ul>"},{"key":"C","text":"<ol>"},{"key":"D","text":"<item>"}]'::jsonb),
  ('e068c540-781c-4202-afc6-beb5c1a660e9'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chủ đề F lớp 12 trắc nghiệm Hải Lê

Thẻ HTML nào sau đây cho phép xác định nơi viết các lệnh CSS trong nội bộ một trang web?', '[{"key":"A","text":"<style>"},{"key":"B","text":"<link>"},{"key":"C","text":"<stylesheet>"},{"key":"D","text":"<script>"}]'::jsonb),
  ('a659c6ee-6c1e-4f68-a4e2-a93d3f8b5cbe'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chủ đề F lớp 12 trắc nghiệm Hải Lê

Bộ chọn lớp có chức năng gì?', '[{"key":"A","text":"Chọn các phần tử HTML có cùng giá trị thuộc tính class."},{"key":"B","text":"Chọn các phần tử HTML có cùng giá trị thuộc tính id."},{"key":"C","text":"Chọn các phần tử HTML là con, cháu của phần tử cho trước."},{"key":"D","text":"Chọn một tập các phần tử HTML có cùng loại."}]'::jsonb),
  ('0a100e64-4b85-4617-ab4c-280e70c11737'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chủ đề F lớp 12 trắc nghiệm Hải Lê

Chức năng chọn các phần tử HTML có cùng giá trị thuộc tính id là của bộ chọn nào sau đây?', '[{"key":"A","text":"Bộ chọn lớp."},{"key":"B","text":"Bộ chọn phần tử."},{"key":"C","text":"Bộ chọn chức năng."},{"key":"D","text":"Bộ chọn định danh."}]'::jsonb),
  ('290ba39b-e2b9-42ac-a48a-54ae90158e3f'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chủ đề F lớp 12 trắc nghiệm Hải Lê

Đoạn lệnh HTML nào sau đây là đúng để hiển thị kết quả sau trên trình duyệt?
Hợp kim titan cứng nhất thế giới tạo bằng công nghệ in 3D', '[{"key":"A","text":"Hợp kim <em>titan</em> cứng nhất thế giới tạo bằng <strong>công nghệ in 3D<strong>."},{"key":"B","text":"Hợp kim <em>titan</em> cứng nhất thế giới tạo bằng <h1>công nghệ in 3D<h1>."},{"key":"C","text":"Hợp kim <p><em>titan</em</p> cứng nhất thế giới tạo bằng <b>công nghệ in 3D<b>."},{"key":"D","text":"Hợp kim <i>titan</i> cứng nhất thế giới tạo bằng <h3>công nghệ in 3D</h3>."}]'::jsonb),
  ('2ccd1312-abb0-4888-a943-261f27bb2580'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chủ đề F lớp 12 trắc nghiệm Hải Lê

Để xác định font chữ “Times New Roman" cho một đoạn văn bản, đoạn mã lệnh HTML nào dưới đây là đúng?', '[{"key":"A","text":"<p font=\"Times New Roman\">... </p>"},{"key":"B","text":"<p style=\"font-family: Times New Roman\">... </p>"},{"key":"C","text":"<p font-family=\"Times New Roman\"> ... </p>"},{"key":"D","text":"<p style=\"font: Times New Roman\"> ...</p>"}]'::jsonb),
  ('d263973a-f4d0-4c7e-af54-79dd1113e936'::uuid, '12-F', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chủ đề F lớp 12 trắc nghiệm Hải Lê

Nội dung đoạn mã lệnh HTML bên trái có hiển thị đúng nội dung đoạn văn bản bên phải hay không? Vì sao?
<p>PT hoá học có thể xảy ra:
Al +3Ag<sup>+</sup> =>
Al<sup>3+</sup> +3Ag</p>
PT hoá học có thể xảy ra:
Al + 3Ag+ =>
Al3+ + 3Ag', '[{"key":"A","text":"Hiển thị đúng."},{"key":"B","text":"Không hiển thị đúng, sử dụng sai thẻ <sup>."},{"key":"C","text":"Không hiển thị đúng, cần thêm thẻ <p>."},{"key":"D","text":"Không hiển thị đúng, sử dụng sai thẻ <p>."}]'::jsonb),
  ('cf858679-4db3-4b6f-ae16-ac75541ce7e8'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chủ đề F lớp 12 trắc nghiệm Hải Lê

Để liên kết các trang web trong cùng một thư mục, đoạn mã nào sau đây là đúng nhất?', '[{"key":"A","text":"<a href=\"C:\\ home\\news.html\"> News </a>"},{"key":"B","text":"<a href=\"news.html\"> News</a>"},{"key":"C","text":"<a href=\"http://fit.hnue.edu.vn/news.html\"> News </a>"},{"key":"D","text":"<a href=\"ftp://fit.hnue.edu.vn/news.html\"> News</a>"}]'::jsonb),
  ('1d4f6a50-c794-4126-a95e-37951c735e80'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chủ đề F lớp 12 trắc nghiệm Hải Lê

Cú pháp HTML nào sau đây là đúng để hiển thị một hình ảnh biểu tượng trên trình duyệt?', '[{"key":"A","text":"<image href=\"icon.jpg\" alt=\"FIT HNUE\">"},{"key":"B","text":"<img src=\"icon.png\" alt=\"FIT HNUE\">"},{"key":"C","text":"<img href=\"icon.tiff\">"},{"key":"D","text":"<icon src=\"icon.bmp\">"}]'::jsonb),
  ('0985cbab-dd16-4550-a811-7d0190ea9c2a'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chủ đề F lớp 12 trắc nghiệm Hải Lê

Cú pháp HTML nào sau đây là đúng để hiển thị một video trên trình duyệt?', '[{"key":"A","text":"<media src=\"fit.mp4\" alt=\"FIT HNUE\">"},{"key":"B","text":"<img src=\"hnue.mp4\" alt=\"FIT HNUE\">"},{"key":"C","text":"<audio href=\"fit.mp4\">"},{"key":"D","text":"<video src=\"hnue/fit.mp4\">"}]'::jsonb),
  ('b40fe579-fb50-4f69-a6a0-1cbe9a10a9fd'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chủ đề F lớp 12 trắc nghiệm Hải Lê

Cho một cú pháp HTML như sau: <audio src="hnue/fit.mp3">
Cú pháp trên dùng để hiển thị thông tin gì trên trình duyệt?', '[{"key":"A","text":"Hình ảnh."},{"key":"B","text":"Văn bản."},{"key":"C","text":"Video."},{"key":"D","text":"Âm thanh."}]'::jsonb),
  ('1be2ed8c-8670-4141-abec-ac91281001b4'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chủ đề F lớp 12 trắc nghiệm Hải Lê

Cú pháp HTML nào sau đây là đúng để tạo ra một bảng có 2 dòng, mỗi dòng 1 ô?', '[{"key":"A","text":"<table><tr><th></th></tr> <tr><td></td></tr></table>"},{"key":"B","text":"<table><tr><td></td><td></td></tr></table>"},{"key":"C","text":"<tbl><tr><th></th></tr><tr><td></td></tr></tbl>"},{"key":"D","text":"<tbl><tr><td></td><td></td></tr></tbl>"}]'::jsonb),
  ('8f7cff66-3bb0-480e-ace5-2187a076a0a5'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chủ đề F lớp 12 trắc nghiệm Hải Lê

Khai báo nào sau đây là đúng để liên kết với một tệp CSS bên ngoài?', '[{"key":"A","text":"<link href=\"fit.css\" rel=\"stylesheet\">"},{"key":"B","text":"<a href=\"fit.css\" style=\"stylesheet\">"},{"key":"C","text":"<source href=\"fit.css\" style=\"stylesheet\">"},{"key":"D","text":"<script src=\"fit.css\" value=\"stylesheet\">"}]'::jsonb),
  ('ecc14bb7-5f98-4175-aa78-ee67287fb577'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chủ đề F lớp 12 trắc nghiệm Hải Lê

Giải thích nào sau đây là đúng về mã lệnh CSS sau?
h1 h2 h3 {border: dashed 3px red;}', '[{"key":"A","text":"Đây là cú pháp CSS sai vì các thẻ phải cách nhau bởi dấu phẩy."},{"key":"B","text":"Đây là cú pháp CSS sai vì các thuộc tính không được đặt đúng thứ tự."},{"key":"C","text":"Đây là cú pháp CSS sai vì giá trị thuộc tính bị sai."},{"key":"D","text":"Tất cả các nội dung trong thẻ h1, h2, h3 sẽ hiển thị với biên màu đỏ, dày 3px và"}]'::jsonb),
  ('8bc180a4-564c-4fa9-a63c-784edf526774'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chủ đề F lớp 12 trắc nghiệm Hải Lê

Cú pháp CSS nào sau đây là đúng để định nghĩa một bộ chọn lớp?', '[{"key":"A","text":".page-detail {color: red; line-height: 1.2em;}"},{"key":"B","text":"page-detail {background-color: red; font-weight: bold;}"},{"key":"C","text":"#page-detail {color: red; text-align: center;}"},{"key":"D","text":"*.page-detail {background-color: red; padding: 5px;}"}]'::jsonb),
  ('e77a8df9-8bde-4655-a374-5a2719e9bcc0'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chủ đề F lớp 12 trắc nghiệm Hải Lê

Cho đoạn mã lệnh CSS:
p.text-red {color: red; font-style: italic;}
#text-blue {color: blue; font-weight: bold;}
Đoạn mã lệnh HTML nào sau đây sẽ áp dụng định dạng trên khi được khai báo?', '[{"key":"A","text":"<p class=\"text-red\"> Gió đưa cành trúc la đà</p>"},{"key":"B","text":"<span id=\"text-red\"> Gió đưa cành trúc la đà</span>"},{"key":"C","text":"<div class=\"text-blue\"> Gió đưa cành trúc la đà</div>"},{"key":"D","text":"<div class=\"text-red\"> Gió đưa cành trúc la đà</div>"}]'::jsonb),
  ('a95ee0bb-5269-464d-ad8c-158c2cdc28a5'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chủ đề F lớp 12 trắc nghiệm Hải Lê

Trên trang web cần hiển thị nội dung văn bản như sau:
Trong Rails2, các khái niệm về class method, instance method và scope đều liên quan đến việc xử lí dữ liệu và logic trong ứng dụng.
Những cặp thẻ HTML nào sau đây cần được sử dụng để thực hiện được yêu cầu trên?', '[{"key":"A","text":"<b>, <i>, <sup>."},{"key":"B","text":"<b>, <u>, <sub>."},{"key":"C","text":"<strong>, <em>, <sub>."},{"key":"D","text":"<strong>, <u>, <sup>."}]'::jsonb),
  ('f58c0b87-8a7e-4459-a3e9-b10e64b63985'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chủ đề F lớp 12 trắc nghiệm Hải Lê

Trên trang web hiển thị một bảng có cấu trúc như dưới đây:
Cú pháp HTML nào sau đây là đúng để thực hiện công việc trên?', '[{"key":"A","text":"<table> <tr><td rowspan=\"2\"></td><td></td><td></td></tr> <tr><td></td><td></td></tr> </table>"},{"key":"B","text":"<table> <tr><td colspan=\"2\"></td><td></td><td></td></tr> <tr><td></td><td> </td></tr> </table>"},{"key":"C","text":"<table> <tr><td rowspan=\"2\"></td><td></td><td></td></tr> <tr><td></td><td></td><td></td></tr> </table>"},{"key":"D","text":"<table> <tr><td colspan=\"2\"></td><td></td><td></td></tr> <tr><td>"}]'::jsonb),
  ('25a1ada7-1e0b-4f6d-a45f-2ea60986bcb3'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Minh Hanh 12F ÔN TẬP CẤU TRÚC HTML

Phương án nào sau đây nêu đúng các thành phần của một phần tử (element) HTML?', '[{"key":"A","text":"Thẻ mở, thuộc tính, nội dung và thẻ đóng (nếu có)."},{"key":"B","text":"Tiêu đề, đoạn văn bản và siêu liên kết."},{"key":"C","text":"Thẻ mở, nội dung và thẻ đóng."},{"key":"D","text":"Thẻ mở, thẻ đóng và thuộc tính."}]'::jsonb),
  ('6d4b029f-0c84-4dd5-a253-2ebeb54aff24'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Minh Hanh 12F ÔN TẬP CẤU TRÚC HTML

Trong một văn bản HTML cơ bản, thẻ nào sau đây quy định phần chứa thông tin về tiêu đề của trang, siêu dữ liệu và các định dạng CSS?', '[{"key":"A","text":"<header>"},{"key":"B","text":"<body>"},{"key":"C","text":"<head>"},{"key":"D","text":"<title>"}]'::jsonb),
  ('ba4faf1b-2955-4c3a-a187-70f808ecb2a4'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Minh Hanh 12F ÔN TẬP CẤU TRÚC HTML

Thẻ HTML nào sau đây được dùng để nhấn mạnh văn bản quan trọng bằng cách bôi đậm?', '[{"key":"A","text":"<important>"},{"key":"B","text":"<strong>"},{"key":"C","text":"<bold>"},{"key":"D","text":"<em>"}]'::jsonb),
  ('f6b76519-4403-4f4b-a2e5-205a27513697'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Minh Hanh 12F ÔN TẬP CẤU TRÚC HTML

Siêu liên kết trong HTML được biễu diễn bằng phần tử nào sau đây?', '[{"key":"A","text":"<link>"},{"key":"B","text":"<href>"},{"key":"C","text":"<a>"},{"key":"D","text":"<url>"}]'::jsonb),
  ('29f8689a-3252-48a1-a479-28b18cd3b2a2'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Minh Hanh 12F ÔN TẬP CẤU TRÚC HTML

Thẻ nào dưới đây có thể xuất hiện nhiều hơn một lần trong một trang web?', '[{"key":"A","text":"<html>"},{"key":"B","text":"<body>"},{"key":"C","text":"<p>"},{"key":"D","text":"<head>"}]'::jsonb),
  ('819f2145-45db-455e-aadd-277ff7eed8ae'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Minh Hanh 12F ÔN TẬP CẤU TRÚC HTML

Khi muốn chèn vào một bài hát được lưu ở tệp tin baihat.mp3 vào trang web, thẻ HTML nào sau đây cần được sử dụng?', '[{"key":"A","text":"<video>"},{"key":"B","text":"<audio>"},{"key":"C","text":"<img>"},{"key":"D","text":"<mp3>"}]'::jsonb),
  ('9da07231-b12d-417b-acb0-9603570a85d0'::uuid, '12-F', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Minh Hanh 12F ÔN TẬP CẤU TRÚC HTML

Phương án nào sau đây nêu đúng mục đích sử dụng khung nội tuyến (iframe) trong HTML?', '[{"key":"A","text":"Hiển thị các văn bản HTML khác trong cùng một trang web."},{"key":"B","text":"Tạo ra một không gian để chứa các phần tử HTML khác."},{"key":"C","text":"Nhúng một trang web hoặc tài nguyên từ một nguồn bên ngoài vào trang web hiện tại."},{"key":"D","text":"Chỉ được sử dụng để hiển thị hình ảnh hoặc video."}]'::jsonb),
  ('8bf71e58-e8e7-4b50-a794-c417b403cd31'::uuid, '12-F', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Minh Hanh 12F ÔN TẬP CẤU TRÚC HTML

Phát biểu nào sau đây nêu đúng mục đích sử dụng biểu mẫu trong HTML?', '[{"key":"A","text":"Hiển thị dữ liệu dưới dạng bảng."},{"key":"B","text":"Thu thập và gửi dữ liệu từ người dùng đến máy chủ của trang web."},{"key":"C","text":"Tạo các phần tử trình bày như tiêu đề, đoạn văn."},{"key":"D","text":"Định dạng và trình bày nội dung trang web."}]'::jsonb),
  ('16d02463-4d2c-43a1-aee3-6ff0dd928cba'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chủ đề G Câu 1PA

Công việc chính của kĩ sư điện toán đám mây là?', '[{"key":"A","text":"Thiết kế, phát triển, triển khai và bảo trì các hệ thống IoT"},{"key":"B","text":"Xây dựng mô hình AI."},{"key":"C","text":"Thiết kế, phát triển, bảo trì và khắc phục sự cố cơ sở hạ tầng đám mây."},{"key":"D","text":"Quản lí quy trình phát triển AI và triển khai mô hình AI vào sản xuất."}]'::jsonb),
  ('6e495320-5b08-4d0d-a51b-a81bd8d2904e'::uuid, '12-G', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chủ đề G Câu 1PA

Ngành học nào sau đây không liên quan tới nhóm nghề quản trị trong lĩnh vực công nghệ thông tin??', '[{"key":"A","text":"Mạng máy tính và truyền thông dữ liệu."},{"key":"B","text":"An ninh mạng."},{"key":"C","text":"Công nghệ phần mềm."},{"key":"D","text":"Hệ thống thông tin."}]'::jsonb),
  ('14c310c8-4850-443e-af5c-34fa4657deec'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chủ đề G Câu 1PA

Các lĩnh vực mới của ngành CNTT là:', '[{"key":"A","text":"IT Teacher, IT Researcher, Network Administrator."},{"key":"B","text":"AI, IoT, Blockchain, SMAC."},{"key":"C","text":"IT Consultant, IoT, AI, MIS."},{"key":"D","text":"Blockchain, AI, IoT, IT Researcher."}]'::jsonb),
  ('74fdf129-c91e-40fa-a8c6-fbe28a011ddd'::uuid, '12-G', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Nguyên Phúc - Chủ đề 12G. Ôn tập Nghề Sửa chữa và bảo trì máy tính

Công việc của kỹ thuật viên sửa chữa máy tính thường bao gồm việc:', '[{"key":"A","text":"Cài đặt phần mềm đồ họa"},{"key":"B","text":"Thay thế bộ phận hư hỏng"},{"key":"C","text":"Thiết kế giao diện người dùng"},{"key":"D","text":"Phát triển ứng dụng di động"}]'::jsonb),
  ('f8d7b31b-4f6b-4285-a5e1-d9523fb5f5e8'::uuid, '12-G', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Nguyên Phúc - Chủ đề 12G. Ôn tập Nghề Sửa chữa và bảo trì máy tính

Tại sao dịch vụ sửa chữa và bảo trì máy tính ngày càng trở nên quan trọng trong cuộc sống hiện đại?', '[{"key":"A","text":"Vì máy tính cần được nâng cấp phần mềm liên tục"},{"key":"B","text":"Vì nhu cầu sử dụng máy tính trong công việc và giải trí ngày càng tăng"},{"key":"C","text":"Vì máy tính không thể tự hoạt động mà không có bảo trì"},{"key":"D","text":"Vì máy tính cần phải kết nối Internet liên tục"}]'::jsonb),
  ('843c09ce-303d-491e-a8c9-88838cbdfdc6'::uuid, '12-G', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Nguyên Phúc - Chủ đề 12G. Ôn tập Nghề Sửa chữa và bảo trì máy tính

Người làm dịch vụ sửa chữa và bảo trì máy tính cần có kỹ năng giải quyết vấn đề để hỗ trợ cho việc gì?', '[{"key":"A","text":"Tìm ra nguyên nhân và khắc phục sự cố một cách hiệu quả"},{"key":"B","text":"Thay thế toàn bộ hệ thống"},{"key":"C","text":"Cập nhật phần mềm điều khiển"},{"key":"D","text":"Thay thế phần cứng mà không cần kiểm tra"}]'::jsonb),
  ('b89e8635-780a-4d17-a677-3c1657a30666'::uuid, '12-G', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Nguyên Phúc - Chủ đề 12G. Ôn tập Nghề Sửa chữa và bảo trì máy tính

Kỹ năng quản lý thời gian quan trọng với kỹ thuật viên sửa chữa và bảo trì máy tính vì:', '[{"key":"A","text":"Giúp họ hoàn thành công việc trong thời gian quy định và đáp ứng yêu cầu của khách hàng"},{"key":"B","text":"Tăng cường khả năng phát hiện lỗi và khắc phục"},{"key":"C","text":"Giúp bảo mật thông tin khách hàng tốt hơn"},{"key":"D","text":"Giảm thiểu chi phí sửa chữa"}]'::jsonb),
  ('8b2006a3-a7c5-4a2d-a16c-2bf0ba42156e'::uuid, '12-G', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Nguyên Phúc - Chủ đề 12G. Ôn tập Nghề Sửa chữa và bảo trì máy tính

Nhu cầu nhân lực cho ngành sửa chữa và bảo trì máy tính ngày càng tăng vì:', '[{"key":"A","text":"Các thiết bị máy tính ngày càng phức tạp và phổ biến trong mọi lĩnh vực"},{"key":"B","text":"Máy tính không thể tự sửa chữa khi gặp sự cố"},{"key":"C","text":"Máy tính không còn được sử dụng rộng rãi"},{"key":"D","text":"Các phần mềm máy tính ngày càng đơn giản hơn"}]'::jsonb),
  ('34a762dd-1d70-4dba-a565-f044f85a505c'::uuid, '12-G', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Nguyên Phúc - Chủ đề 12G. Ôn tập Nghề Sửa chữa và bảo trì máy tính

Tại sao ngành Công nghệ phần mềm lại quan trọng đối với nghề sửa chữa và bảo trì máy tính?', '[{"key":"A","text":"Giúp kỹ thuật viên hiểu và giải quyết các lỗi phần mềm cũng như cài đặt các ứng dụng mới cho hệ thống"},{"key":"B","text":"Giúp kỹ thuật viên phát triển phần mềm quản lý hệ thống mạng"},{"key":"C","text":"Giảm thiểu lỗi phần cứng trong máy tính"},{"key":"D","text":"Tăng tốc độ kết nối mạng cho hệ thống"}]'::jsonb),
  ('c5ea9ef3-dc0f-4f04-ad3d-65345d69e175'::uuid, '12-G', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Nguyên Phúc - Chủ đề 12G. Ôn tập Nghề Sửa chữa và bảo trì máy tính

Trong nghề sửa chữa máy tính, việc quản lý hệ thống mạng đòi hỏi kiến thức về:', '[{"key":"A","text":"Cập nhật phần mềm diệt virus"},{"key":"B","text":"Thay thế bo mạch chủ"},{"key":"C","text":"Thay thế ổ cứng"},{"key":"D","text":"Cài đặt và cấu hình các thiết bị mạng"}]'::jsonb),
  ('53c3c3e9-0841-49c0-afb4-b4a48a46a87e'::uuid, '12-G', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Trắc nghiệm Bài 1 CĐG

Phải có kiến thức về phần cứng, phần mềm, mạng máy tính và một số kĩ năng mềm để nâng cao hiệu quả năng suất làm việc. Các kiến thức này cần có của nhóm nghề nào trong các nghề sau đây?', '[{"key":"A","text":"Quản trị mạng."},{"key":"B","text":"Quản trị và bảo trì hệ thống."},{"key":"C","text":"Kỹ sư an toàn thông tin."},{"key":"D","text":"Kĩ thuật viên công nghệ thông tin."}]'::jsonb),
  ('dbf6d3ad-039f-46c8-a9cb-347877bc1dce'::uuid, '12-G', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Trắc nghiệm Bài 1 CĐG

Nếu muốn trở thành người Quản trị mạng, em nên lựa chọn ngành học nào sau đây ở các bậc học tiếp theo?', '[{"key":"A","text":"Công nghệ phần mềm."},{"key":"B","text":"Mạng máy tính và truyền thông."},{"key":"C","text":"Truyền thông đa phương tiện ."},{"key":"D","text":"Xử lí ảnh."}]'::jsonb),
  ('017c712a-0119-4b5d-a383-453ad2c8abc0'::uuid, '12-G', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Trắc nghiệm Bài 1 CĐG

Kĩ thuật viên công nghệ thông tin không có nhiệm vụ nào trong các nhiệm vụ sau?', '[{"key":"A","text":"Cài đặt phần mềm bảo vệ máy tính khỏi phần mềm độc hại."},{"key":"B","text":"Giám sát các thiết bị mạng, vận hành và quản lí các hoạt động của mạng."},{"key":"C","text":"Hướng dẫn người dùng sử dụng máy tính sao cho đúng cách và hiệu quả."},{"key":"D","text":"Thay màn hình có độ phân giải cao hơn hoặc thay thế cả bo mạch chủ theo yêu cầu."}]'::jsonb),
  ('878f33d7-8385-40d8-aa87-40fa1ca2b973'::uuid, '11-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** CHU DE 11F Ngôn ngữ truy vấn SQL

Để lấy ra tất cả các cột và tất cả các bản ghi từ bảng HOCSINH, câu lệnh SQL nào sau đây là đúng?', '[{"key":"A","text":"SELECT HOCSINH FROM *."},{"key":"B","text":"SELECT * FROM HOCSINH."},{"key":"C","text":"GET ALL FROM HOCSINH."},{"key":"D","text":"QUERY HOCSINH."}]'::jsonb),
  ('b02f4f7a-826a-4fd2-a0e4-505d9be8e9eb'::uuid, '11-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** CHU DE 11F Ngôn ngữ truy vấn SQL

Lệnh SQL nào được sử dụng để sửa đổi dữ liệu (giá trị của một hoặc nhiều trường) trong các bản ghi đã tồn tại?', '[{"key":"A","text":"CHANGE."},{"key":"B","text":"INSERT."},{"key":"C","text":"UPDATE."},{"key":"D","text":"MODIFY."}]'::jsonb),
  ('0030bf99-10b0-4fb4-ae91-4b462c99abb9'::uuid, '10-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** CHU DE 11F Ngôn ngữ truy vấn SQL

Khi sử dụng toán tử AND và OR trong mệnh đề WHERE, toán tử nào có độ ưu tiên thực hiện cao hơn?', '[{"key":"A","text":"Cả hai có độ ưu tiên ngang nhau."},{"key":"B","text":"Toán tử AND có độ ưu tiên cao hơn OR."},{"key":"C","text":"Toán tử OR có độ ưu tiên cao hơn AND."},{"key":"D","text":"Độ ưu tiên phụ thuộc vào vị trí trong câu lệnh."}]'::jsonb)
) AS v(id, topic_code, question_type, cognitive_level, track, content_md, options)
JOIN public.topics t ON t.code = v.topic_code
ON CONFLICT (id) DO NOTHING;

INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
SELECT v.question_id, v.correct_answer, v.explanation_md
FROM (VALUES
  ('8ad11172-704f-4db9-a8ce-fce01035eca0'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Thông tin bản quyền và liên kết liên hệ'),
  ('fa69335e-c75b-4a7b-aeb7-1ff1e1642adf'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Không chứa liên kết đến các website khác.'),
  ('3351609c-54c8-40f5-af34-951504bb38b2'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Đặt tên cho dự án và chọn chủ đề'),
  ('79c08549-2045-4c6d-a99d-d6b0cc6b7512'::uuid, '{"a":true,"b":true,"c":false,"d":true}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Đúng; b) Đúng; c) Sai; d) Đúng.'),
  ('2a3c5c85-7b7a-4279-ab43-b4d4e50a6da2'::uuid, '{"a":false,"b":true,"c":true,"d":true}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Sai; b) Đúng; c) Đúng; d) Đúng.'),
  ('d23aa559-cc04-4c0c-a6f8-be9b1b459303'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: RGB.'),
  ('a18786ad-177b-4373-ac90-f94178142c67'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Font-size:cỡ.'),
  ('0cf95b21-d228-475f-a8f1-620143222b43'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: <small>.'),
  ('f232f1b2-21c0-47ef-a95a-28ca40579dd5'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: <del>.'),
  ('37b7f99b-c77e-49eb-aa4f-53c7c924ba92'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: <p style="text-decoration:underline">Note</p>.'),
  ('98c68fb4-4aff-4bfa-a81c-bf8951621e53'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: <h1 style="color:red"><strong>Lịch sử phát triển của HTML</strong></h1>.'),
  ('f860802b-fa20-41ff-a44a-bcd87e852600'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: <h1 style="text-align:center">Lịch sử phát triển của HTML</h1>.'),
  ('19e8e7d8-2f70-406c-a282-c2504c9b01f9'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Xuống dòng.'),
  ('4918e671-d5d3-451c-a68c-d285125f7175'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: <mark>'),
  ('dc1a3d09-b48f-4b1f-aa34-99d1265ce5e6'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Ngôn ngữ đánh dấu siêu văn bản.'),
  ('b7424cb0-5590-4449-abfc-04aecb22cec4'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: .html'),
  ('3a5b40d5-7c93-4269-aa04-8aba777bb6d5'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: <hr/>.'),
  ('17fc551e-db3a-464a-ac5e-6c95ee21de6a'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: <u>.'),
  ('79334a60-586e-4a88-afa6-6847bcca088c'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: <td>.'),
  ('b20ede0b-62c1-4c4f-a878-c4949c472c48'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Siêu văn bản là văn bản chứa nhiều loại dữ liệu và các liên kết tới siêu văn bản khác.'),
  ('8470373e-2027-45f1-ae6f-8180956e0b48'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Địa chỉ đầy đủ gồm giao thức (http:// hoặc https://), tên miền, tên đường dẫn đến tài liệu'),
  ('1d973049-2a7d-446c-a9e1-00ef33d6d8b7'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: http://facebook.com.'),
  ('dd8979ef-9f92-4f63-a363-eec733407ec9'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: hypertext.'),
  ('12bc2c48-9d04-4a04-abcb-2e95dbc8c477'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: <img>.'),
  ('d538ead5-d6cc-4d1e-a1fc-91eccb513bc7'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Width, Height.'),
  ('368f9bff-a405-4397-a087-c88aa81d9b8a'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Chèn một trang web hoặc một tài nguyên web vào trong một trang web khác.'),
  ('55541d08-a2d7-48f5-aca2-3f345cb92d6b'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Sublime Text.'),
  ('54ed4d47-98e0-4553-a2c4-38a1dcc56532'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: HTML5.'),
  ('cbfc28af-cf58-4fc7-a8b3-1968b985dac1'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: <p>The <i>RMS Titanic</i>, a luxury steamship, sank on <b>April 15, 1912</b> after striking an iceberg.</p>.'),
  ('1330f640-5746-4b04-af34-d8edb2591686'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Language H HTML.'),
  ('132ebe6d-7eaf-4b3b-ad5d-76fec1466910'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: <em>…</em>'),
  ('1f124964-74b3-4f58-aa61-7018370089ae'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: img://fit/index.html'),
  ('d803e22f-3283-4043-a02e-589d80611486'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: https://fit.hnue.edu.vn'),
  ('32f8b546-69ce-458b-aaff-6f3104a33fc3'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Trong cửa sổ trình duyệt hiện tại.'),
  ('350eb1d5-0fec-48b5-ae13-3c8d3145e702'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Gạch dưới và màu xanh.'),
  ('afd4a344-82fd-4cfd-ad62-f19de16fb5b4'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: size'),
  ('5451fe26-1a5e-4aed-acae-daa472a9db91'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: width, height'),
  ('c90f8fe0-82f1-401a-a2aa-89431960a878'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: <tr>'),
  ('949d5944-42f5-44d1-ae18-bf8788515caa'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: <li>'),
  ('e068c540-781c-4202-afc6-beb5c1a660e9'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: <style>'),
  ('a659c6ee-6c1e-4f68-a4e2-a93d3f8b5cbe'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Chọn các phần tử HTML có cùng giá trị thuộc tính class.'),
  ('0a100e64-4b85-4617-ab4c-280e70c11737'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Bộ chọn định danh.'),
  ('290ba39b-e2b9-42ac-a48a-54ae90158e3f'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Hợp kim <em>titan</em> cứng nhất thế giới tạo bằng <strong>công nghệ in 3D<strong>.'),
  ('2ccd1312-abb0-4888-a943-261f27bb2580'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: <p style="font-family: Times New Roman">... </p>'),
  ('d263973a-f4d0-4c7e-af54-79dd1113e936'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Không hiển thị đúng, cần thêm thẻ <p>.'),
  ('cf858679-4db3-4b6f-ae16-ac75541ce7e8'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: <a href="news.html"> News</a>'),
  ('1d4f6a50-c794-4126-a95e-37951c735e80'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: <img src="icon.png" alt="FIT HNUE">'),
  ('0985cbab-dd16-4550-a811-7d0190ea9c2a'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: <video src="hnue/fit.mp4">'),
  ('b40fe579-fb50-4f69-a6a0-1cbe9a10a9fd'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Âm thanh.'),
  ('1be2ed8c-8670-4141-abec-ac91281001b4'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: <table><tr><th></th></tr> <tr><td></td></tr></table>'),
  ('8f7cff66-3bb0-480e-ace5-2187a076a0a5'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: <link href="fit.css" rel="stylesheet">'),
  ('ecc14bb7-5f98-4175-aa78-ee67287fb577'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Đây là cú pháp CSS sai vì các thẻ phải cách nhau bởi dấu phẩy.'),
  ('8bc180a4-564c-4fa9-a63c-784edf526774'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: .page-detail {color: red; line-height: 1.2em;}'),
  ('e77a8df9-8bde-4655-a374-5a2719e9bcc0'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: <p class="text-red"> Gió đưa cành trúc la đà</p>'),
  ('a95ee0bb-5269-464d-ad8c-158c2cdc28a5'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: <b>, <i>, <sup>.'),
  ('f58c0b87-8a7e-4459-a3e9-b10e64b63985'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: <table> <tr><td rowspan="2"></td><td></td><td></td></tr> <tr><td></td><td></td></tr> </table>'),
  ('25a1ada7-1e0b-4f6d-a45f-2ea60986bcb3'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Thẻ mở, thuộc tính, nội dung và thẻ đóng (nếu có).'),
  ('6d4b029f-0c84-4dd5-a253-2ebeb54aff24'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: <head>'),
  ('ba4faf1b-2955-4c3a-a187-70f808ecb2a4'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: <strong>'),
  ('f6b76519-4403-4f4b-a2e5-205a27513697'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: <a>'),
  ('29f8689a-3252-48a1-a479-28b18cd3b2a2'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: <p>'),
  ('819f2145-45db-455e-aadd-277ff7eed8ae'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: <audio>'),
  ('9da07231-b12d-417b-acb0-9603570a85d0'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Nhúng một trang web hoặc tài nguyên từ một nguồn bên ngoài vào trang web hiện tại.'),
  ('8bf71e58-e8e7-4b50-a794-c417b403cd31'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Thu thập và gửi dữ liệu từ người dùng đến máy chủ của trang web.'),
  ('16d02463-4d2c-43a1-aee3-6ff0dd928cba'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Thiết kế, phát triển, bảo trì và khắc phục sự cố cơ sở hạ tầng đám mây.'),
  ('6e495320-5b08-4d0d-a51b-a81bd8d2904e'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Công nghệ phần mềm.'),
  ('14c310c8-4850-443e-af5c-34fa4657deec'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: AI, IoT, Blockchain, SMAC.'),
  ('74fdf129-c91e-40fa-a8c6-fbe28a011ddd'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Thay thế bộ phận hư hỏng'),
  ('f8d7b31b-4f6b-4285-a5e1-d9523fb5f5e8'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Vì nhu cầu sử dụng máy tính trong công việc và giải trí ngày càng tăng'),
  ('843c09ce-303d-491e-a8c9-88838cbdfdc6'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Tìm ra nguyên nhân và khắc phục sự cố một cách hiệu quả'),
  ('b89e8635-780a-4d17-a677-3c1657a30666'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Giúp họ hoàn thành công việc trong thời gian quy định và đáp ứng yêu cầu của khách hàng'),
  ('8b2006a3-a7c5-4a2d-a16c-2bf0ba42156e'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Các thiết bị máy tính ngày càng phức tạp và phổ biến trong mọi lĩnh vực'),
  ('34a762dd-1d70-4dba-a565-f044f85a505c'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Giúp kỹ thuật viên hiểu và giải quyết các lỗi phần mềm cũng như cài đặt các ứng dụng mới cho hệ thống'),
  ('c5ea9ef3-dc0f-4f04-ad3d-65345d69e175'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Cài đặt và cấu hình các thiết bị mạng'),
  ('53c3c3e9-0841-49c0-afb4-b4a48a46a87e'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Kĩ thuật viên công nghệ thông tin.'),
  ('dbf6d3ad-039f-46c8-a9cb-347877bc1dce'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Mạng máy tính và truyền thông.'),
  ('017c712a-0119-4b5d-a383-453ad2c8abc0'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Giám sát các thiết bị mạng, vận hành và quản lí các hoạt động của mạng.'),
  ('878f33d7-8385-40d8-aa87-40fa1ca2b973'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: SELECT * FROM HOCSINH.'),
  ('b02f4f7a-826a-4fd2-a0e4-505d9be8e9eb'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: UPDATE.'),
  ('0030bf99-10b0-4fb4-ae91-4b462c99abb9'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Toán tử AND có độ ưu tiên cao hơn OR.')
) AS v(question_id, correct_answer, explanation_md)
JOIN public.questions q ON q.id = v.question_id
ON CONFLICT (question_id) DO NOTHING;

-- Batch 11 (80 câu)
INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
SELECT v.id, t.id, NULL, v.question_type, v.cognitive_level, v.track, v.content_md, v.options, false, true, false
FROM (VALUES
  ('968da395-1cca-4fb2-a019-86dc2946f31a'::uuid, '11-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** CHU DE 11F Ngôn ngữ truy vấn SQL

Để cập nhật DiaChi (Địa chỉ) thành ''Hà Nội'' cho tất cả các khách hàng có MaKH bằng ''KH005'' trong bảng KHACHHANG, ta dùng câu lệnh nào?', '[{"key":"A","text":"UPDATE KHACHHANG (DiaChi=''Hà Nội'') WHERE MaKH=''KH005''."},{"key":"B","text":"UPDATE KHACHHANG WHERE MaKH=''KH005'' SET DiaChi=''Hà Nội''."},{"key":"C","text":"UPDATE KHACHHANG SET DiaChi = ''Hà Nội'' WHERE MaKH = ''KH005''."},{"key":"D","text":"MODIFY KHACHHANG SET DiaChi = ''Hà Nội'' WHERE MaKH = ''KH005''."}]'::jsonb),
  ('9068dbfb-9615-4919-a260-13b1bab5f3e5'::uuid, '11-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** CHU DE 11F Ngôn ngữ truy vấn SQL

Lệnh ALTER TABLE được dùng để làm gì?', '[{"key":"A","text":"Thêm dữ liệu mới vào bảng."},{"key":"B","text":"Thay đổi cấu trúc của bảng."},{"key":"C","text":"Xóa dữ liệu khỏi bảng."},{"key":"D","text":"Truy vấn dữ liệu từ bảng."}]'::jsonb),
  ('d22b6909-a266-431c-a502-0e5f96c7fba9'::uuid, '11-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** CHU DE 11F Ngôn ngữ truy vấn SQL

Lệnh SQL nào sau đây cho phép tạo một bảng mới với hai cột: MaSV (Khóa chính, kiểu INTEGER) và HoTen (kiểu VARCHAR(50))?', '[{"key":"A","text":"CREATE TABLE SinhVien (MaSV INT PRIMARY KEY, HoTen VARCHAR(50))."},{"key":"B","text":"INSERT INTO SinhVien (MaSV INT, HoTen VARCHAR(50))."},{"key":"C","text":"ALTER TABLE SinhVien ADD (MaSV, HoTen)."},{"key":"D","text":"CREATE DATABASE SinhVien (MaSV INT, HoTen VARCHAR(50))."}]'::jsonb),
  ('72415f34-5370-4098-a386-802798ef918b'::uuid, '11-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** CHU DE 11F Ngôn ngữ truy vấn SQL

Lệnh SQL nào để tìm các nhân viên (từ bảng NhanVien) làm việc ở phòng ban ''IT'' HOẶC làm việc ở phòng ban ''Marketing''?', '[{"key":"A","text":"SELECT * FROM NhanVien WHERE PhongBan = ''IT'' OR ''Marketing'';"},{"key":"B","text":"SELECT * FROM NhanVien WHERE PhongBan = ''IT'' AND PhongBan = ''Marketing'';"},{"key":"C","text":"SELECT * FROM NhanVien WHERE PhongBan IN (''IT'', ''Marketing'');"},{"key":"D","text":"SELECT * FROM NhanVien WHERE PhongBan LIKE ''IT'' OR ''Marketing'';"}]'::jsonb),
  ('c04d0212-d639-4bff-a4f5-d1634548bf40'::uuid, '10-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chuyên đề 10F. Lập trình cơ bản

Câu lệnh lặp nào sau đây sẽ lặp từ 0 đến 4?', '[{"key":"A","text":"for i in range(5):"},{"key":"B","text":"for i in range(1, 5):"},{"key":"C","text":"for i in range(0, 5, 2):"},{"key":"D","text":"for i in range(5, 0):"}]'::jsonb),
  ('00e79676-2579-4ef9-a46a-72552bc09c55'::uuid, '10-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chuyên đề 10F. Lập trình cơ bản

Khái niệm nào sau đây mô tả chính xác nhất về chương trình con?', '[{"key":"A","text":"Đoạn mã thực hiện một chức năng cụ thể và có thể được gọi từ nhiều nơi trong chương trình."},{"key":"B","text":"Một chương trình hoàn chỉnh có thể chạy độc lập."},{"key":"C","text":"Một biến dùng để lưu trữ giá trị tạm thời trong chương trình."},{"key":"D","text":"Một cách tổ chức dữ liệu trong lập trình."}]'::jsonb),
  ('24df9b75-20a1-4234-a0ae-6e59957b65ec'::uuid, '10-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chuyên đề 10F. Lập trình cơ bản

Khi bạn tạo một chương trình con, điều gì sau đây là đúng?', '[{"key":"A","text":"Chương trình con phải có ít nhất một tham số."},{"key":"B","text":"Chương trình con không thể trả về giá trị."},{"key":"C","text":"Chương trình con có thể được gọi từ nhiều vị trí khác nhau trong mã."},{"key":"D","text":"Chương trình con luôn phải là một hàm."}]'::jsonb),
  ('81cf1cb8-7193-44a4-ae8d-ff6282696134'::uuid, '10-F', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chuyên đề 10F. Lập trình cơ bản

Trong lập trình, xâu ký tự có thể được coi là một cấu trúc dữ liệu. Hãy cho biết đặc điểm chính nào của xâu ký tự giúp nó khác biệt với các kiểu dữ liệu khác?', '[{"key":"A","text":"Có thể thay đổi kích thước linh hoạt."},{"key":"B","text":"Chỉ có thể chứa ký tự chữ cái."},{"key":"C","text":"Là một chuỗi không thay đổi (immutable)."},{"key":"D","text":"Không thể thực hiện các phép toán trên xâu."}]'::jsonb),
  ('b4fae4bb-3273-4e68-ad67-2d3fa41b6d4e'::uuid, '10-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chuyên đề 10F. Lập trình cơ bản

Người tạo ra phiên bản đầu tiên của ngôn ngữ lập trình Python là người nước nào?', '[{"key":"A","text":"Hà Lan."},{"key":"B","text":"Đức."},{"key":"C","text":"Pháp."},{"key":"D","text":"Bỉ."}]'::jsonb),
  ('3ac1813a-e4aa-475e-a577-d9ced6281084'::uuid, '10-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chuyên đề 10F. Lập trình cơ bản

Biểu thức số học nào sau đây là hợp lệ trong Python?', '[{"key":"A","text":"5 + 3 * 2"},{"key":"B","text":"4 / 0"},{"key":"C","text":"7 %"},{"key":"D","text":"3 ^ 2 + 1"}]'::jsonb),
  ('ec991ed0-8b84-4452-a9bf-108e170d0f0d'::uuid, '10-F', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chuyên đề 10F. Lập trình cơ bản

Khi chạy đoạn mã sau, kết quả nào sẽ được in ra màn hình?
x=6
y=2
print(x//y)', '[{"key":"A","text":"6"},{"key":"B","text":"3"},{"key":"C","text":"2"},{"key":"D","text":"0"}]'::jsonb),
  ('cb797367-c67f-4f02-a34b-f5d93b9afb80'::uuid, '10-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chuyên đề 10F. Lập trình cơ bản

Nếu muốn nhập một số thực từ bàn phím và gán cho biến x, dòng lệnh nào sau đây là đúng trong Python?', '[{"key":"A","text":"x = input(\"Nhập số thực: \")"},{"key":"B","text":"x = float(input(\"Nhập số thực: \")"},{"key":"C","text":"x = int(input(\"Nhập số thực: \"))"},{"key":"D","text":"x = str(input(\"Nhập số thực: \"))"}]'::jsonb),
  ('46a41e7c-9449-4014-aa57-9c6f1db096ee'::uuid, '10-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chuyên đề 10F. Lập trình cơ bản

Khi nào khối lệnh bên trong câu lệnh if sẽ được thực hiện?', '[{"key":"A","text":"Khi điều kiện sai"},{"key":"B","text":"Khi điều kiện đúng"},{"key":"C","text":"Khi không có điều kiện"},{"key":"D","text":"Khi điều kiện là số 0"}]'::jsonb),
  ('61ea004e-93e1-4b12-ae64-3ee5ba5586e2'::uuid, '10-F', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chuyên đề 10F. Lập trình cơ bản

Cho đoạn chương trình sau:
s=0
for i in range(6):
s=s+i
Sau khi thực hiện đoạn chương trình trên giá trị của s là:', '[{"key":"A","text":"1"},{"key":"B","text":"15"},{"key":"C","text":"6"},{"key":"D","text":"21"}]'::jsonb),
  ('6b4b9103-9077-453d-ac14-9fb1bde1677f'::uuid, '10-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chuyên đề 10F. Lập trình cơ bản

Đoạn mã nào sau đây định nghĩa chính xác một chương trình con trong Python?', '[{"key":"A","text":"function my_function():"},{"key":"B","text":"def my_function():"},{"key":"C","text":"define my_function():"},{"key":"D","text":"sub my_function():"}]'::jsonb),
  ('c2f79b5d-4ee1-4c5d-a6a3-e9310f5d7bba'::uuid, '10-F', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chuyên đề 10F. Lập trình cơ bản

Khi nói về việc thao tác với xâu ký tự, thuật ngữ "chuỗi con" (substring) có ý nghĩa gì?', '[{"key":"A","text":"Một xâu ký tự nằm bên trong một xâu ký tự khác."},{"key":"B","text":"Một xâu ký tự hoàn toàn khác biệt với xâu gốc."},{"key":"C","text":"Một phần của một danh sách các xâu ký tự."},{"key":"D","text":"Một phép toán giữa hai xâu ký tự."}]'::jsonb),
  ('fef077d5-b211-41af-a189-1dec59660947'::uuid, '10-F', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chuyên đề 10F. Lập trình cơ bản

Trong đoạn mã sau, nếu giá trị của biến y là 4, kết quả in ra sẽ là gì?
y = 4
if y % 2 == 0:
print("Là số chẵn")
else:
print("Là số lẻ")', '[{"key":"A","text":"\"Là số chẵn\""},{"key":"B","text":"\"Là số lẻ\""},{"key":"C","text":"Không có gì được in ra"},{"key":"D","text":"Lỗi cú pháp"}]'::jsonb),
  ('e8f1ccd5-fbfd-450c-ac3f-3333c7378d20'::uuid, '12-F-CS', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'cs'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chuyên đề 11,12 Fcs. Kĩ thuật lập trình, giới thiệu học máy và khoa...

Dự án nào sau đây không phải là một thành tựu của Khoa học dữ liệu?', '[{"key":"A","text":"Dự án Bộ gen người HGP"},{"key":"B","text":"Phát triển trí tuệ nhân tạo với các trợ lý ảo"},{"key":"C","text":"Nghiên cứu và phát triển các phương pháp dạy học truyền thống"},{"key":"D","text":"Phát hiện gian lận trong giao dịch tài chính"}]'::jsonb),
  ('d3d11ce5-dbe2-4691-aa42-c2d1d05dbe0e'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chuyên đề 11,12 Fcs. Kĩ thuật lập trình, giới thiệu học máy và khoa...

Phân tích dữ liệu khách hàng để đưa ra các quyết định kinh doanh hiệu quả là ứng dụng của lĩnh vực nào?', '[{"key":"A","text":"Học máy"},{"key":"B","text":"Trí tuệ nhân tạo"},{"key":"C","text":"Khoa học dữ liệu"},{"key":"D","text":"Tất cả các đáp án trên"}]'::jsonb),
  ('dec84381-22e9-49c7-a2d7-8164845d580b'::uuid, '12-F-CS', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'cs'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chuyên đề 11,12 Fcs. Kĩ thuật lập trình, giới thiệu học máy và khoa...

Khi nói máy tính là nền tảng để chạy các thuật toán học máy, điều đó có nghĩa là:', '[{"key":"A","text":"Máy tính tự tạo ra các thuật toán."},{"key":"B","text":"Máy tính cung cấp môi trường để thực thi các thuật toán."},{"key":"C","text":"Máy tính quyết định thuật toán nào nên được sử dụng."},{"key":"D","text":"Máy tính chỉ chạy được các thuật toán đơn giản."}]'::jsonb),
  ('93127c92-d84b-46d7-a856-2beaa63433ce'::uuid, '12-F-CS', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'cs'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chuyên đề 11,12 Fcs. Kĩ thuật lập trình, giới thiệu học máy và khoa...

Mục đích chính của việc chuẩn hóa dữ liệu trước khi đưa vào mô hình học máy là gì?', '[{"key":"A","text":"Tăng tốc độ tính toán"},{"key":"B","text":"Giảm kích thước dữ liệu"},{"key":"C","text":"Đưa các thuộc tính về cùng một quy mô"},{"key":"D","text":"Loại bỏ các giá trị ngoại lệ"}]'::jsonb),
  ('446b701a-ae2f-427a-aba8-efac2a817c25'::uuid, '12-F-CS', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'cs'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chuyên đề 11,12 Fcs. Kĩ thuật lập trình, giới thiệu học máy và khoa...

American Express đã cải thiện khả năng phát hiện gian lận bằng cách nào?', '[{"key":"A","text":"Triển khai mô hình học máy"},{"key":"B","text":"Tăng cường đội ngũ nhân viên kiểm tra"},{"key":"C","text":"Sử dụng phần mềm chống virus mới"},{"key":"D","text":"Cải thiện giao diện người dùng"}]'::jsonb),
  ('fe57d627-b36d-43de-afee-448f984a786c'::uuid, '12-F-CS', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'cs'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chuyên đề 11,12 Fcs. Kĩ thuật lập trình, giới thiệu học máy và khoa...

Trong quy trình học máy, bước nào là bước đầu tiên?', '[{"key":"A","text":"Chuẩn bị dữ liệu."},{"key":"B","text":"Đánh giá mô hình."},{"key":"C","text":"Thu thập dữ liệu."},{"key":"D","text":"Triển khai ứng dụng mô hình."}]'::jsonb),
  ('6c20feb5-c26b-400e-a175-5f908ea391c5'::uuid, '12-F-CS', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'cs'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chuyên đề 11,12 Fcs. Kĩ thuật lập trình, giới thiệu học máy và khoa...

Trong học có giám sát, dữ liệu huấn luyện bao gồm gì?', '[{"key":"A","text":"Các mẫu dữ liệu được gán với nhãn đầu ra tương ứng."},{"key":"B","text":"Các dữ liệu không có nhãn."},{"key":"C","text":"Dữ liệu chỉ chứa thuộc tính đặc trưng."},{"key":"D","text":"Dữ liệu không cần chuẩn bị trước."}]'::jsonb),
  ('b9f2cb17-628b-4a1a-a647-aba28661781e'::uuid, '12-F-CS', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'cs'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chuyên đề 11,12 Fcs. Kĩ thuật lập trình, giới thiệu học máy và khoa...

Bài toán phân loại nào dưới đây là ví dụ điển hình trong học máy?', '[{"key":"A","text":"Phân loại thư rác."},{"key":"B","text":"Phân cụm dữ liệu khách hàng."},{"key":"C","text":"Phân tích thị trường chứng khoán."},{"key":"D","text":"Dự đoán giá cổ phiếu."}]'::jsonb),
  ('3366b4e6-6e10-418f-a702-a2ceb0cbd93a'::uuid, '12-F-CS', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'cs'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chuyên đề 11,12 Fcs. Kĩ thuật lập trình, giới thiệu học máy và khoa...

Trong bài toán phân cụm, dữ liệu huấn luyện có đặc điểm gì?', '[{"key":"A","text":"Không có nhãn."},{"key":"B","text":"Được gán nhãn với đầu ra cụ thể."},{"key":"C","text":"Chỉ chứa các thuộc tính đặc trưng của đối tượng."},{"key":"D","text":"Dữ liệu được chuẩn bị trước và có cấu trúc."}]'::jsonb),
  ('31f636dc-c81f-4550-ada0-1a6e2e81bb66'::uuid, '12-F-CS', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'cs'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chuyên đề 11,12 Fcs. Kĩ thuật lập trình, giới thiệu học máy và khoa...

Bài toán nào dưới đây thuộc học không giám sát?', '[{"key":"A","text":"Phân cụm dữ liệu khách hàng."},{"key":"B","text":"Dự đoán giá nhà dựa trên dữ liệu lịch sử."},{"key":"C","text":"Phân tích văn bản để tìm các chủ đề."},{"key":"D","text":"Xác định spam trong email."}]'::jsonb),
  ('bf48f8c5-d1ca-4395-a0c3-dde1c36c08ce'::uuid, '12-F-CS', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'cs'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chuyên đề 11,12 Fcs. Kĩ thuật lập trình, giới thiệu học máy và khoa...

Học máy có thể giúp bác sĩ trong việc nào dưới đây?', '[{"key":"A","text":"Phân tích triệu chứng và kết quả xét nghiệm để dự đoán bệnh."},{"key":"B","text":"Viết đơn thuốc cho bệnh nhân."},{"key":"C","text":"Điều chỉnh máy móc y tế."},{"key":"D","text":"Tổ chức lịch làm việc của bác sĩ."}]'::jsonb),
  ('5f4ec3cb-dd79-4261-a35d-75c14f6ff05e'::uuid, '12-F-CS', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'cs'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chuyên đề 11,12 Fcs. Kĩ thuật lập trình, giới thiệu học máy và khoa...

Trong phân tích thị trường, học máy giúp gì cho doanh nghiệp?', '[{"key":"A","text":"Xây dựng chiến lược tiếp thị hiệu quả."},{"key":"B","text":"Đánh giá hiệu suất nhân viên."},{"key":"C","text":"Quản lý kho hàng."},{"key":"D","text":"Tổ chức các sự kiện quảng cáo."}]'::jsonb),
  ('105c45cd-e8bd-48e1-a032-ecb547d04f4f'::uuid, '12-F-CS', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'cs'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chuyên đề 11,12 Fcs. Kĩ thuật lập trình, giới thiệu học máy và khoa...

Khoa học dữ liệu là gì?', '[{"key":"A","text":"Một lĩnh vực chỉ sử dụng toán học để phân tích dữ liệu."},{"key":"B","text":"Một lĩnh vực nghiên cứu các ứng dụng của máy tính trong lĩnh vực nghệ thuật."},{"key":"C","text":"Một lĩnh vực liên ngành kết hợp toán học, thống kê và khoa học máy tính để phân tích và trực quan hóa dữ liệu."},{"key":"D","text":"Một lĩnh vực nghiên cứu về cách thức hoạt động của các thiết bị điện tử."}]'::jsonb),
  ('56f3beec-b08d-4579-a125-ac3b260f9b65'::uuid, '12-F-CS', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'cs'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chuyên đề 11,12 Fcs. Kĩ thuật lập trình, giới thiệu học máy và khoa...

Giai đoạn nào sau đây không phải là một phần của dự án Khoa học dữ liệu?', '[{"key":"A","text":"Xác định vấn đề"},{"key":"B","text":"Thu thập dữ liệu"},{"key":"C","text":"Thực hiện quảng cáo"},{"key":"D","text":"Đánh giá và giải thích"}]'::jsonb),
  ('69948b49-0dcd-4883-ac8a-c4223ae22d03'::uuid, '12-D', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chuyên đề 11D, 12D - DD, VH, PL TRONG MT SO

Đâu KHÔNG phải là ưu điểm của việc giáo tiếp qua không gian mạng', '[{"key":"A","text":"Liên lạc nhanh chóng và tiện lợi."},{"key":"B","text":"Không phụ thuộc vào thời gian và địa điểm."},{"key":"C","text":"Nhận phản hồi ngay lập tức khi giao tiếp."},{"key":"D","text":"Cho phép một lượng lớn người tham gia."}]'::jsonb),
  ('80a42b01-a899-4375-a345-7db6197ae203'::uuid, '12-D', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chuyên đề 11D, 12D - DD, VH, PL TRONG MT SO

Trong các cách giao tiếp sau đây, đâu KHÔNG phải là giao tiếp qua không gian mạng.', '[{"key":"A","text":"Gọi điện thoại."},{"key":"B","text":"Gọi điện qua Zalo."},{"key":"C","text":"Gọi điện qua Skype."},{"key":"D","text":"Nhắn tin trên Mesenger."}]'::jsonb),
  ('cf57f432-c66a-40b3-aeda-fe7b7fc2bbee'::uuid, '12-D', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chuyên đề 11D, 12D - DD, VH, PL TRONG MT SO

Đâu là vấn đề tiềm ẩn của việc giao tiếp qua không gian mạng.', '[{"key":"A","text":"Người khiếm thính không thể giao tiếp qua không gian mạng được."},{"key":"B","text":"Có thể bị lộ thông tin cá nhân."},{"key":"C","text":"Có thể nâng cao kỹ năng viết."},{"key":"D","text":"Không bao giờ bị bắt nạt vì không gian mạng là ảo."}]'::jsonb),
  ('d3a71a08-087e-4ef2-aeb0-7dde3796a4f5'::uuid, '12-D', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chuyên đề 11D, 12D - DD, VH, PL TRONG MT SO

Đâu là những hành vi ứng xử KHÔNG nhân văn trên không gian mạng', '[{"key":"A","text":"Không mạo danh người khác."},{"key":"B","text":"Chỉ trích gay gắt với bất kể ai khi họ làm sai."},{"key":"C","text":"Đưa tin chân thực."},{"key":"D","text":"Chia sẻ những tấm gương người tốt việc tốt."}]'::jsonb),
  ('7f54dec6-ffda-4774-a788-4f84a6b4a46f'::uuid, '12-D', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chuyên đề 11D, 12D - DD, VH, PL TRONG MT SO

Ứng xử nhân văn trên không gian mạng làm cho', '[{"key":"A","text":"Kinh tế phát triển nhanh chóng."},{"key":"B","text":"Tất cả mọi người đều tham gia mạng xã hội."},{"key":"C","text":"Thông tin đến nhanh tróng tới mọi người."},{"key":"D","text":"Góp phần lan tỏa những giá trị nhân văn."}]'::jsonb),
  ('4f9d78f3-426d-47fd-a55e-2a4f9b4e67f1'::uuid, '12-D', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chuyên đề 11D, 12D - DD, VH, PL TRONG MT SO

Hình thức nào sau đây KHÔNG phải là giao tiếp trong không gian mạng?', '[{"key":"A","text":"Gọi video qua Skype"},{"key":"B","text":"Gửi thư tay qua bưu điện."},{"key":"C","text":"Tham gia diễn đàn trực tuyến"},{"key":"D","text":"Nhắn tin qua ứng dụng WhatsApp."}]'::jsonb),
  ('01ebeb1b-f6bf-412b-aef1-0228e720dd08'::uuid, '12-D', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chuyên đề 11D, 12D - DD, VH, PL TRONG MT SO

Nguyên tắc nào sau đây là cần thiết khi giao tiếp trong không gian mạng để đảm bảo an toàn thông tin?', '[{"key":"A","text":"Chia sẻ thông tin cá nhân một cách tự do."},{"key":"B","text":"Chỉ sử dụng các nền tảng giao tiếp không rõ nguồn gốc."},{"key":"C","text":"Luôn kiểm tra nguồn gốc thông tin trước khi chia sẻ."},{"key":"D","text":"Không cần quan tâm đến việc bảo mật thông tin."}]'::jsonb),
  ('e5b34f0f-830e-4b63-a523-5b6657c9eb7d'::uuid, '12-D', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chuyên đề 11D, 12D - DD, VH, PL TRONG MT SO

Thuật ngữ “Phishing” dùng để nói về hành vi nào sau đây?', '[{"key":"A","text":"Lừa đảo tài sản."},{"key":"B","text":"Lấy cắp thông tin cá nhân."},{"key":"C","text":"Lừa đảo tình cảm."},{"key":"D","text":"Lừa đảo qua mạng xã hội"}]'::jsonb),
  ('e2ed674f-cf58-4878-a69b-f7428d0d6d2c'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chuyên đề 11D, 12D - DD, VH, PL TRONG MT SO

Dấu hiệu nào sau đây để nhận biết lừa đảo qua mạng?', '[{"key":"A","text":"Thông tin rõ ràng."},{"key":"B","text":"Địa chỉ email chính thức."},{"key":"C","text":"Tên miền dễ nhớ."},{"key":"D","text":"Lỗi chính tả trong tên miền."}]'::jsonb),
  ('f72e25f2-7267-44ad-a202-d9d88d0ed25f'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chuyên đề 11D, 12D - DD, VH, PL TRONG MT SO

Tên miền lừa đảo thường có đặc điểm nào sau đây?', '[{"key":"A","text":"Tên miền lừa đảo thường có tên miền ngắn, dễ nhầm lẫn, đuôi lạ và thiếu thông tin liên hệ."},{"key":"B","text":"Tên miền lừa đảo thường có đuôi .com.vn và thông tin liên hệ rõ ràng."},{"key":"C","text":"Tên miền lừa đảo thường có tên miền giống hệt với tên miền chính thức."},{"key":"D","text":"Tên miền lừa đảo thường có tên miền dài và phức tạp."}]'::jsonb),
  ('0483e33a-38c4-44bb-ad31-62e26567b708'::uuid, '12-D', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chuyên đề 11D, 12D - DD, VH, PL TRONG MT SO

Phương án nào dưới đây mô tả đúng về giao tiếp trong không gian mạng?', '[{"key":"A","text":"Là hình thức giao tiếp sử dụng công cụ công nghệ số."},{"key":"B","text":"Là hình thức giao tiếp trực tiếp trong không gian có các thiết bị số."},{"key":"C","text":"Là hình thức giao tiếp sử dụng các phương tiện kỹ thuật số để liên lạc với nhau thông qua các nền tảng."},{"key":"D","text":"Là hình thức giao tiếp trực tiếp giữa người với người trong môi trường mạng."}]'::jsonb),
  ('29acdf48-a58f-49b1-acb2-2125699a46f4'::uuid, '12-D', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chuyên đề 11D, 12D - DD, VH, PL TRONG MT SO

Theo quyết định số 874/QĐ-BTTTT ngày 17 tháng 6 năm 2021, văn bản nào dưới đây được Bộ Thông tin và Truyền thông ban hành có liên quan đến trao đổi thông tin trong không gian mạng?', '[{"key":"A","text":"Bộ luật về An ninh mạng."},{"key":"B","text":"Bộ quy tắc ứng xử trên mạng xã hội."},{"key":"C","text":"Bộ quy tắc giao tiếp trên không gian mạng."},{"key":"D","text":"Bộ quy tắc bảo đảm an ninh mạng"}]'::jsonb),
  ('0f2918cb-c2be-4171-ac94-ec5e3ae9cd4a'::uuid, '12-D', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chuyên đề 11D, 12D - DD, VH, PL TRONG MT SO

Khi giao tiếp trên không gian mạng ta nên:', '[{"key":"A","text":"Nhắn tin hoặc gọi điện thật nhanh tránh lãng phí thời gian của mình và người khác."},{"key":"B","text":"Sử dụng từ ngữ ngắn gọn, các từ tắt để đỡ viết nhiều."},{"key":"C","text":"Tự bảo vệ thông tin cá nhân quan trọng (số điện thoại, địa chỉ …)."},{"key":"D","text":"Chia sẻ các thông tin nóng ngay khi đọc để mọi người cũng biết."}]'::jsonb),
  ('bfb05f69-11e1-4985-a600-00ed84d7d1ad'::uuid, '12-D', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chuyên đề 11D, 12D - DD, VH, PL TRONG MT SO

Phát biểu nào sau đây là ĐÚNG.', '[{"key":"A","text":"Giao tiếp qua mạng diễn tả cảm xúc tốt hơn hơn giao tiếp trực tiếp."},{"key":"B","text":"Giao tiếp qua mạng mang lại cảm giác gần gũi và thân thuộc hơn giao tiếp trực tiếp."},{"key":"C","text":"Giao tiếp trực tiếp giúp xây dựng mối quan hệ bền chặt hơn giao tiếp qua mạng."},{"key":"D","text":"Giao tiếp trực tiếp thường tiết kiệm hơn so với giao tiếp qua mạng."}]'::jsonb),
  ('8580b418-973b-4071-a49a-5ae7ffbb30fa'::uuid, '12-D', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chuyên đề 11D, 12D - DD, VH, PL TRONG MT SO

Hãy cho biết đâu lợi ích của việc lưu trữ thông tin trao đổi qua không gian mạng là gì?', '[{"key":"A","text":"Cho phép một số lượng lớn người cùng tham gia."},{"key":"B","text":"Dễ dàng lưu trữ và tham khảo lại sau này"},{"key":"C","text":"Giảm sự tự ti của bản thân khi giao tiếp."},{"key":"D","text":"Tránh việc bị lộ thông tin."}]'::jsonb),
  ('9ccf35bd-f827-493a-ad28-dda5c452dbea'::uuid, '12-D', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chuyên đề 11D, 12D - DD, VH, PL TRONG MT SO

. Hãy cho biết trong các hành vi sau, đâu là hành vi ứng xử nhân văn trên không gian mạng.', '[{"key":"A","text":"Thường xuyên khoe hình ảnh tiệc tùng lên mạng xã hội."},{"key":"B","text":"Đọc được tin vận động ủng hộ là ủng hộ ngay."},{"key":"C","text":"Kiểm chứng các thông tin trước khi thích và chia sẻ."},{"key":"D","text":"Sử dụng công cụ Deepfake để mạo người khác với mục trêu đùa."}]'::jsonb),
  ('c2e266bb-ccf7-40b9-ae98-f126bb4fea65'::uuid, '12-D', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chuyên đề 11D, 12D - DD, VH, PL TRONG MT SO

Bạn A tham gia vào một diễn đàn thảo luận về sức khoẻ tâm thần và thường xuyên chia sẻ những trải nghiệm cá nhân của mình. Tuy nhiên, một số thành viên trong diễn đàn đã chỉ trích và chế giễu những chia sẻ của bạn A, khiến bạn A cảm thấy không thoải mái.
Tình huống trên phản ánh những vấn đề nào dưới đây trong giao tiếp trên mạng xã hội?', '[{"key":"A","text":"Thiếu sự tôn trọng."},{"key":"B","text":"Thiếu thông tin."},{"key":"C","text":"Thiếu sự hỗ trợ."},{"key":"D","text":"Thiếu sự đồng cảm."}]'::jsonb),
  ('b255101a-d5db-4fe6-a345-ebe092e9c7eb'::uuid, '12-D', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chuyên đề 11D, 12D - DD, VH, PL TRONG MT SO

Trong một buổi họp trực tuyến, bạn A thường xuyên bị gián đoạn bởi tiếng ồn từ môi trường xung quanh và không thể nghe rõ ý kiến của các thành viên khác. Tình huống này của bạn A thể hiện nhược điểm nào dưới đây của việc giao tiếp qua không gian mạng?', '[{"key":"A","text":"Thiếu tập trung, thiếu chất lượng âm thanh."},{"key":"B","text":"Thiếu liên tục, thiếu chất lượng âm thanh."},{"key":"C","text":"Thiếu bảo mật, thiếu tin cậy."},{"key":"D","text":"Thiếu tin cậy, thiếu tập trung."}]'::jsonb),
  ('ac2bd5aa-b121-4c29-a7b5-8b5affdde764'::uuid, '12-D', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chuyên đề 11D, 12D - DD, VH, PL TRONG MT SO

Tại sao cần đặt mình vào vị trí người khác khi giao tiếp trên mạng?', '[{"key":"A","text":"Để tăng cường sự cạnh tranh trong cuộc trò chuyện."},{"key":"B","text":"Để tránh việc lắng nghe ý kiến của người khác."},{"key":"C","text":"Cần đặt mình vào vị trí người khác để tăng cường sự thông cảm và hiểu biết trong giao tiếp trên mạng."},{"key":"D","text":"Để thể hiện sự tự tin trong giao tiếp."}]'::jsonb),
  ('1a66256a-1e9e-4124-a680-5f0d924f1625'::uuid, '12-D', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chuyên đề 11D, 12D - DD, VH, PL TRONG MT SO

Khi ứng xử trong không gian mạng, người tham gia KHÔNG nên thực hiện hành vi nào sau đây?', '[{"key":"A","text":"Tôn trọng pháp luật, tôn trọng người đối diện."},{"key":"B","text":"Sẵn sàng chịu trách nhiệm với hành vi và lời nói của mình, thoải mái chia sẻ và đóng góp quan điểm cá nhân, thúc đẩy hợp tác người trẻ."},{"key":"C","text":"Chia sẻ, lan tỏa những hình ảnh tốt đẹp về các hoạt động tình nguyện vì cộng đồng."},{"key":"D","text":"Kêu gọi mọi người chỉ đăng, phát tán các thông tin rõ nguồn gốc, thông tin đã được kiểm chứng, không vi phạm pháp luật."}]'::jsonb),
  ('f2e0a8f8-3751-4e28-a0d3-d703387ba064'::uuid, '12-D', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chuyên đề 11D, 12D - DD, VH, PL TRONG MT SO

Nội dung nào dưới đây KHÔNG phải là hạn chế khi giao tiếp trong không gian mạng?', '[{"key":"A","text":"Thiếu tin cậy, thiếu liên tục, thiếu tập trung."},{"key":"B","text":"Thiếu tin cậy, thiếu kiểm soát các địa điểm có khoảng cách địa lí lớn."},{"key":"C","text":"Thiếu bảo mật, thiếu tin cậy, thiếu thời gian phản hồi."},{"key":"D","text":"Thiếu thời gian, thiếu tin cậy, khó khăn cho người khuyết tật dễ dàng giao tiếp."}]'::jsonb),
  ('716c8a25-bb9c-4776-a8cc-f100a3404189'::uuid, '12-D', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chuyên đề 11D, 12D - DD, VH, PL TRONG MT SO

Đặc điểm "thiếu sự gần gũi, thân thiết" khi giao tiếp trong không gian mạng là do nguyên nhân nào sau đây?', '[{"key":"A","text":"Mọi người dễ dàng giả mạo danh tính trên mạng."},{"key":"B","text":"Người dùng chỉ tiếp xúc với nhau qua màn hình, thiết bị, thiếu các yếu tố ngôn ngữ và cử chỉ không lời."},{"key":"C","text":"Sự thiếu tính ổn định của nền tảng mạng và hệ thống thiết bị mạng."},{"key":"D","text":"Thiếu phương tiện hỗ trợ, không gian gặp gỡ, giao tiếp trong thực tế."}]'::jsonb),
  ('1f49d78d-1a95-4659-ab8a-48952def40d0'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chuyên đề 12A. Giới thiệu trí tuệ nhân tạo

Sự kiện nào đánh dấu sự khởi đầu của lịch sử trí tuệ nhân tạo?', '[{"key":"A","text":"Hội thảo tại MIT vào năm 1960."},{"key":"B","text":"Hội thảo tại Stanford vào năm 1955."},{"key":"C","text":"Hội thảo Dartmouth năm 1956."},{"key":"D","text":"Sự phát triển của hệ thống MYCIN vào những năm 1970."}]'::jsonb),
  ('848749e3-be26-442c-acc6-3775352bafd8'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chuyên đề 12A. Giới thiệu trí tuệ nhân tạo

Trong các phương án sau đây, phương án nào ĐÚNG khi nói về sự khác nhau giữa Trí tuệ nhân tạo hẹp (AI hẹp) và Trí tuệ nhân tạo tổng quát (AI mạnh)?', '[{"key":"A","text":"AI hẹp chỉ thực hiện một nhiệm vụ cụ thể;"},{"key":"B","text":"AI mạnh thực hiện được một công việc giống như con người;"},{"key":"C","text":"AI hẹp có khả năng tự học;"},{"key":"D","text":"AI hẹp không thể ra quyết định."}]'::jsonb),
  ('5e8bea15-1f26-41af-afa8-9ab45bad7641'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chuyên đề 12A. Giới thiệu trí tuệ nhân tạo

Câu nào dưới đây là đúng khi nói về khả năng nhận thức môi trường xung quanh của AI được cải thiện chủ yếu?', '[{"key":"A","text":"Sự phát triển tự nhiên."},{"key":"B","text":"Lập trình cố định."},{"key":"C","text":"Mô hình học sâu."},{"key":"D","text":"Cảm biến và dữ liệu thu thập."}]'::jsonb),
  ('187ed00f-01e7-4a49-ab03-ce40bf50d42f'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chuyên đề 12A. Giới thiệu trí tuệ nhân tạo

AI có thể giúp tối ưu hóa lĩnh vực sản xuất công nghiệp bằng cách nào dưới đây?', '[{"key":"A","text":"Tự động hóa dây chuyền sản xuất"},{"key":"B","text":"Quản lý nhân viên thủ công."},{"key":"C","text":"Tăng tốc độ làm việc của công nhân."},{"key":"D","text":"Kiểm tra chất lượng sản phẩm thủ công."}]'::jsonb),
  ('d23fb0e9-ad20-4a9f-a421-c264af45dbd6'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chuyên đề 12A. Giới thiệu trí tuệ nhân tạo

Trí tuệ nhân tạo có tên viết tắt tiếng Anh là gì?', '[{"key":"A","text":"AI"},{"key":"B","text":"BI"},{"key":"C","text":"AA"},{"key":"D","text":"BB"}]'::jsonb),
  ('628c5208-5626-469f-aecb-39564df0562a'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chuyên đề 12A. Giới thiệu trí tuệ nhân tạo

Lĩnh vực nào dưới đây đã ứng dụng AI để dự đoán hành vi khách hàng?', '[{"key":"A","text":"Y tế."},{"key":"B","text":"Kinh doanh."},{"key":"C","text":"Giáo dục."},{"key":"D","text":"Xây dựng."}]'::jsonb),
  ('b79035bc-5f24-4df4-a7ba-42953e3f9dad'::uuid, '12-A', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chuyên đề 12A. Giới thiệu trí tuệ nhân tạo

Mục đích chính của AI là gì?', '[{"key":"A","text":"Xây dựng các phần mềm diệt virus"},{"key":"B","text":"Xây dựng các phần mềm giúp máy tính có năng lực trí tuệ tương tự con người"},{"key":"C","text":"Tạo ra các ứng dụng giải trí"},{"key":"D","text":"Phát triển các trò chơi điện tử"}]'::jsonb),
  ('8767e323-dffc-4600-a951-1974cd9728c2'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chuyên đề 12A. Giới thiệu trí tuệ nhân tạo

Phương án nào sau đây đúng khi nói về ứng dụng của Trí tuệ nhân tạo trong lĩnh vực y tế?', '[{"key":"A","text":"Trí tuệ nhân tạo không có ứng dụng trong y tế."},{"key":"B","text":"Trí tuệ nhân tạo chỉ được dùng để lập kế hoạch tài chính trong y tế."},{"key":"C","text":"Trí tuệ nhân tạo giúp tăng cường sức khoẻ thể chất mà không liên quan đến bệnh tật."},{"key":"D","text":"Trí tuệ nhân tạo được ứng dụng trong y tế để chuẩn đoán bệnh, phân tích hình ảnh, phát triển thuốc, quản lý hồ sơ bệnh nhân và quyết định hỗ trợ lâm sàng."}]'::jsonb),
  ('311aa5c4-3edc-4222-ab08-9e389f8fd9bb'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chuyên đề 12A. Giới thiệu trí tuệ nhân tạo

Nhận định nào sau đây là ĐÚNG khi nói về Trí tuệ nhân tạo?', '[{"key":"A","text":"Trí tuệ nhân tạo là một loại thực phẩm sử dụng hàng ngày trong đời sống con người."},{"key":"B","text":"Trí tuệ nhân tạo là lĩnh vực nghiên cứu các hệ thống máy tính có khả năng thực hiện nhiệm vụ mang tính trí tuệ như con người."},{"key":"C","text":"Trí tuệ nhân tạo là lĩnh vực nghiên cứu không liên quan đến máy tính."},{"key":"D","text":"Trí tuệ nhân tạo là một phần mềm đơn giản được cài đặt trong máy tính như một tiện ích thông thường."}]'::jsonb),
  ('e80f14d8-4219-4a6e-ab9c-967fe3868fa1'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chuyên đề 12A. Giới thiệu trí tuệ nhân tạo

Phương án nào dưới đây đúng khi nói về trợ lý ảo?', '[{"key":"A","text":"Trợ lý ảo là một loại robot vật lý có thể di chuyển trong nhà."},{"key":"B","text":"Trợ lý ảo là phần mềm AI tương tác với người dùng qua giọng nói hoặc văn bản."},{"key":"C","text":"Trợ lý ảo là một thiết bị phần cứng."},{"key":"D","text":"Trợ lý ảo là một ứng dụng chỉ hoạt động trên máy tính để bàn."}]'::jsonb),
  ('434ee846-dc71-450e-a1ea-b762631b2533'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chuyên đề 12A. Giới thiệu trí tuệ nhân tạo

Thiết bị nào sao đây được tích hợp AI?', '[{"key":"A","text":"Đồng hồ treo tường chạy bằng pin."},{"key":"B","text":"Hệ thống điện mặt trời."},{"key":"C","text":"Camera nhận dạng."},{"key":"D","text":"Máy cắt cỏ chạy bằng xăng."}]'::jsonb),
  ('7ae3bb47-441f-42ec-a118-913bce39d17c'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chuyên đề 12A. Giới thiệu trí tuệ nhân tạo

Đâu là chức năng chính của hệ chuyên gia MYCIN?', '[{"key":"A","text":"Phát triển phần mềm quản lý bệnh viện."},{"key":"B","text":"Tư vấn dinh dưỡng cho bệnh nhân."},{"key":"C","text":"Đưa ra các chuẩn đoán về bệnh nhiễm trùng máu."},{"key":"D","text":"Nghiên cứu về bệnh tim mạch."}]'::jsonb),
  ('4e142f7c-4058-417b-a025-77cb1720c31e'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chuyên đề 12A. Giới thiệu trí tuệ nhân tạo

Một trong những lợi ích của AI trong giáo dục là', '[{"key":"A","text":"Tạo bài giảng tự động."},{"key":"B","text":"Thay thế hoàn toàn giáo viên."},{"key":"C","text":"Theo dõi tiến trình học tập và đề xuất nội dung học tập phù hợp với người học."},{"key":"D","text":"Chỉ dùng để ra bài tập luyện tập."}]'::jsonb),
  ('e799e00e-a48a-4d38-a400-92524af50cfb'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chuyên đề 12A. Giới thiệu trí tuệ nhân tạo

Thiết bị nào dưới đây được tích hợp ứng dụng AI?', '[{"key":"A","text":"Máy điều hoà nhiệt độ."},{"key":"B","text":"Xe tự lái."},{"key":"C","text":"Quạt công nghiệp."},{"key":"D","text":"Bếp từ thông thường."}]'::jsonb),
  ('bb7494e4-4ac4-4969-aa24-3c7bf015814e'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chuyên đề 12A. Giới thiệu trí tuệ nhân tạo

Tập hợp quy tắc suy diễn của hệ chuyên gia MYCIN được biểu dưới dạng nào dưới đây?', '[{"key":"A","text":"IF … ELSE …"},{"key":"B","text":"FOR … THEN …"},{"key":"C","text":"WHILE … IN …"},{"key":"D","text":"IF … THEN …"}]'::jsonb),
  ('4393d83d-5a49-406a-a750-baa64a4efa3c'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chuyên đề 12A. Giới thiệu trí tuệ nhân tạo

Trong các phương án sau đây Khả năng học của AI được thể hiện như thế nào?', '[{"key":"A","text":"Hệ thống AI vận dụng các quy tắc logic và tri thức đã tích luỹ để đưa ra kết luận dựa trên các thông tin đang có."},{"key":"B","text":"Hệ thống AI học từ dữ liệu đầu vào, tìm ra được các tính chất và quy luật tiềm ẩn trong dữ liệu, rút ra được tri thức để thực hiện công việc tốt hơn trước."},{"key":"C","text":"Hệ thống AI nhận dữ liệu đầu vào từ các cảm biến, xử lí dữ liệu, rút ra thông tin và hiểu biết môi trường xung quanh để có hành vi phù hợp."},{"key":"D","text":"Hệ thống AI có các kĩ thuật, phương pháp phân tích dữ liệu từ đó trích xuất được tri thức, đề xuất cách giải quyết vấn đề và ra quyết định tối ưu để đạt được mục tiêu đặt ra."}]'::jsonb),
  ('f48426bd-549f-4a0a-abf0-81e83717022c'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chuyên đề 12A. Giới thiệu trí tuệ nhân tạo

Phương án nào dưới đây là đúng khi giải thích về sự phát triển của trí tuệ nhân tạo (AI) lại có thể trở thành mối đe dọa tiềm ẩn đối với an ninh và an toàn?', '[{"key":"A","text":"AI có thể bị sử dụng để tạo ra các cuộc tấn công mạng tinh vi hơn, khó phát hiện hơn."},{"key":"B","text":"AI có khả năng thay thế hoàn toàn con người trong mọi công việc, khiến cho nhân lực trở nên không còn cần thiết."},{"key":"C","text":"AI chỉ có thể áp dụng trong các lĩnh vực giải trí và không ảnh hưởng đến các lĩnh vực quan trọng khác."},{"key":"D","text":"Sự phát triển của AI chỉ làm tăng hiệu suất công việc mà không có tác động tiêu cực nào."}]'::jsonb),
  ('907d1610-93bd-4759-aab6-27a7d825eed8'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chuyên đề 12A. Giới thiệu trí tuệ nhân tạo

AI khác với tự động hóa ở điểm nào sau đây?', '[{"key":"A","text":"AI yêu cầu sự kết hợp của nhiều đặc trưng trí tuệ."},{"key":"B","text":"AI chỉ làm việc với dữ liệu số."},{"key":"C","text":"AI không cần con người can thiệp."},{"key":"D","text":"AI không thể học hỏi từ dữ liệu mới"}]'::jsonb),
  ('8b7643b1-9f89-470a-a881-2d5008533d52'::uuid, '12-A', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chuyên đề 12A. Giới thiệu trí tuệ nhân tạo

Ví dụ nào sau đây KHÔNG phải là ứng dụng của AI tạo sinh?', '[{"key":"A","text":"ChatGPT."},{"key":"B","text":"Mubert."},{"key":"C","text":"Google Search."},{"key":"D","text":"Midjourney."}]'::jsonb),
  ('a6de0f2d-2226-40b1-a4b5-8ea98d17bdb1'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chuyên đề 12A. Giới thiệu trí tuệ nhân tạo

Hệ thống đề xuất các bộ phim trên Netflix là ví dụ về đặc trưng nào của AI?', '[{"key":"A","text":"Khả năng giải quyết vấn đề suy luận."},{"key":"B","text":"Khả năng học."},{"key":"C","text":"Khả năng hiểu ngôn ngữ."},{"key":"D","text":"Khả năng nhận thức."}]'::jsonb),
  ('d39ea6b5-dd75-4fd5-a6a6-ac6d07dd0194'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chuyên đề 12A. Giới thiệu trí tuệ nhân tạo

Sự phát triển của AI mang lại lợi ích như thế nào cho lĩnh vực giáo dục?', '[{"key":"A","text":"AI hỗ trợ tự động hoá cập nhật chứng từ, hoá đơn vào cơ sở dữ liệu của ngân hàng."},{"key":"B","text":"AI được sử dụng để phát triển các phương tiện tự lái, quản lí giao thông thông minh và định tuyến phương tiện vận tải."},{"key":"C","text":"Các trợ lí ảo học tập dựa trên AI có thể hỗ trợ học sinh và giáo viên bằng cách trả lời câu hỏi, cung cấp hướng dẫn và tài liệu học tập."},{"key":"D","text":"AI có thể giúp người nông dân tối ưu hoá quy trình chăm sóc vật nuôi và cây trồng."}]'::jsonb),
  ('987ac615-656e-4f8e-a755-155dec5e6553'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chuyên đề 12A. Giới thiệu trí tuệ nhân tạo

Phương án nào sau đây là ứng dụng của AI trong lĩnh vực y học?', '[{"key":"A","text":"Dịch thuật."},{"key":"B","text":"Bảo mật thông tin."},{"key":"C","text":"Nhận dạng biển số xe."},{"key":"D","text":"Xác định các bất thường trên hình ảnh CT/MRI sọ não."}]'::jsonb),
  ('c10397f8-333f-4d70-a8f3-a32e62f28029'::uuid, '12-D', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chuyên đề 12A. Giới thiệu trí tuệ nhân tạo

“Chia sẻ thông tin chính xác và đáng tin cậy, tránh lan truyền thông tin sai lệch hoặc tin đồn” thể hiện khía cạnh nào trong việc ứng xử nhân văn trong không gian mạng?', '[{"key":"A","text":"Tôn trọng."},{"key":"B","text":"Lịch sự."},{"key":"C","text":"Thấu hiểu."},{"key":"D","text":"Hỗ trợ."}]'::jsonb),
  ('4da5d0f3-1e3a-483f-a141-a8c7a5ce7810'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chuyên đề 12A. Giới thiệu trí tuệ nhân tạo

Lĩnh vực nghiên cứu nào của AI tập trung vào việc xây dựng các thuật toán và mô hình có thể tạo nội dung (hình ảnh, âm thanh, văn bản) một cách tự động, được sử dụng trong nhiều lĩnh vực, bao gồm nghệ thuật, giải trí, quảng cáo và trò chơi?', '[{"key":"A","text":"Thị giác máy tính."},{"key":"B","text":"Học máy."},{"key":"C","text":"Xử lí ngôn ngữ tự nhiên."},{"key":"D","text":"AI tạo sinh."}]'::jsonb),
  ('9c8624a0-ce14-4ea7-a654-a265c355d3d2'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chuyên đề 12A. Giới thiệu trí tuệ nhân tạo

Câu nào nói đúng nhất về ứng dụng của AI trong lĩnh vực Y tế?', '[{"key":"A","text":"Chuẩn đoán bệnh nhanh chóng và chính xác."},{"key":"B","text":"Chữa bệnh cảm nắng hiệu quả."},{"key":"C","text":"Phẫu thuật thay Bác Sĩ."},{"key":"D","text":"Chụp CT phổi."}]'::jsonb),
  ('e826fb08-421f-4ef0-a27c-fbd43eba7cdc'::uuid, '12-A', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chuyên đề 12A. Giới thiệu trí tuệ nhân tạo

Phương án nào dưới đây chỉ ra nhược điểm lớn nhất của AI hiện nay?', '[{"key":"A","text":"Thông tin sai do thu thập dữ liệu sai."},{"key":"B","text":"Có thể thay thế con người."},{"key":"C","text":"Không thể sửa thông tin sai lệch."},{"key":"D","text":"Không có cảm xúc."}]'::jsonb),
  ('26655f9b-59a5-41ad-a655-547933136178'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chuyên đề 12A. Giới thiệu trí tuệ nhân tạo

Hiện nay Trí tuệ nhân tạo KHÔNG có đặc trưng nào?', '[{"key":"A","text":"Khả năng học và tích lũy tri thức."},{"key":"B","text":"Khả năng hiểu ngôn ngữ của con người."},{"key":"C","text":"Khả năng cảm nhận và thấu hiểu cảm xúc của con người một cách trọn vẹn."},{"key":"D","text":"Khả năng giải quyết vấn đề."}]'::jsonb)
) AS v(id, topic_code, question_type, cognitive_level, track, content_md, options)
JOIN public.topics t ON t.code = v.topic_code
ON CONFLICT (id) DO NOTHING;

INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
SELECT v.question_id, v.correct_answer, v.explanation_md
FROM (VALUES
  ('968da395-1cca-4fb2-a019-86dc2946f31a'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: UPDATE KHACHHANG SET DiaChi = ''Hà Nội'' WHERE MaKH = ''KH005''.'),
  ('9068dbfb-9615-4919-a260-13b1bab5f3e5'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Thay đổi cấu trúc của bảng.'),
  ('d22b6909-a266-431c-a502-0e5f96c7fba9'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: CREATE TABLE SinhVien (MaSV INT PRIMARY KEY, HoTen VARCHAR(50)).'),
  ('72415f34-5370-4098-a386-802798ef918b'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: SELECT * FROM NhanVien WHERE PhongBan IN (''IT'', ''Marketing'');'),
  ('c04d0212-d639-4bff-a4f5-d1634548bf40'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: for i in range(5):'),
  ('00e79676-2579-4ef9-a46a-72552bc09c55'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Đoạn mã thực hiện một chức năng cụ thể và có thể được gọi từ nhiều nơi trong chương trình.'),
  ('24df9b75-20a1-4234-a0ae-6e59957b65ec'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Chương trình con có thể được gọi từ nhiều vị trí khác nhau trong mã.'),
  ('81cf1cb8-7193-44a4-ae8d-ff6282696134'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Là một chuỗi không thay đổi (immutable).'),
  ('b4fae4bb-3273-4e68-ad67-2d3fa41b6d4e'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Hà Lan.'),
  ('3ac1813a-e4aa-475e-a577-d9ced6281084'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: 5 + 3 * 2'),
  ('ec991ed0-8b84-4452-a9bf-108e170d0f0d'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: 3'),
  ('cb797367-c67f-4f02-a34b-f5d93b9afb80'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: x = float(input("Nhập số thực: ")'),
  ('46a41e7c-9449-4014-aa57-9c6f1db096ee'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Khi điều kiện đúng'),
  ('61ea004e-93e1-4b12-ae64-3ee5ba5586e2'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: 15'),
  ('6b4b9103-9077-453d-ac14-9fb1bde1677f'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: def my_function():'),
  ('c2f79b5d-4ee1-4c5d-a6a3-e9310f5d7bba'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Một xâu ký tự nằm bên trong một xâu ký tự khác.'),
  ('fef077d5-b211-41af-a189-1dec59660947'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: "Là số chẵn"'),
  ('e8f1ccd5-fbfd-450c-ac3f-3333c7378d20'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Nghiên cứu và phát triển các phương pháp dạy học truyền thống'),
  ('d3d11ce5-dbe2-4691-aa42-c2d1d05dbe0e'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Tất cả các đáp án trên'),
  ('dec84381-22e9-49c7-a2d7-8164845d580b'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Máy tính cung cấp môi trường để thực thi các thuật toán.'),
  ('93127c92-d84b-46d7-a856-2beaa63433ce'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Đưa các thuộc tính về cùng một quy mô'),
  ('446b701a-ae2f-427a-aba8-efac2a817c25'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Triển khai mô hình học máy'),
  ('fe57d627-b36d-43de-afee-448f984a786c'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Thu thập dữ liệu.'),
  ('6c20feb5-c26b-400e-a175-5f908ea391c5'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Các mẫu dữ liệu được gán với nhãn đầu ra tương ứng.'),
  ('b9f2cb17-628b-4a1a-a647-aba28661781e'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Phân loại thư rác.'),
  ('3366b4e6-6e10-418f-a702-a2ceb0cbd93a'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Không có nhãn.'),
  ('31f636dc-c81f-4550-ada0-1a6e2e81bb66'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Phân cụm dữ liệu khách hàng.'),
  ('bf48f8c5-d1ca-4395-a0c3-dde1c36c08ce'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Phân tích triệu chứng và kết quả xét nghiệm để dự đoán bệnh.'),
  ('5f4ec3cb-dd79-4261-a35d-75c14f6ff05e'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Xây dựng chiến lược tiếp thị hiệu quả.'),
  ('105c45cd-e8bd-48e1-a032-ecb547d04f4f'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Một lĩnh vực liên ngành kết hợp toán học, thống kê và khoa học máy tính để phân tích và trực quan hóa dữ liệu.'),
  ('56f3beec-b08d-4579-a125-ac3b260f9b65'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Thực hiện quảng cáo'),
  ('69948b49-0dcd-4883-ac8a-c4223ae22d03'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Nhận phản hồi ngay lập tức khi giao tiếp.'),
  ('80a42b01-a899-4375-a345-7db6197ae203'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Gọi điện thoại.'),
  ('cf57f432-c66a-40b3-aeda-fe7b7fc2bbee'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Có thể bị lộ thông tin cá nhân.'),
  ('d3a71a08-087e-4ef2-aeb0-7dde3796a4f5'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Chỉ trích gay gắt với bất kể ai khi họ làm sai.'),
  ('7f54dec6-ffda-4774-a788-4f84a6b4a46f'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Góp phần lan tỏa những giá trị nhân văn.'),
  ('4f9d78f3-426d-47fd-a55e-2a4f9b4e67f1'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Gửi thư tay qua bưu điện.'),
  ('01ebeb1b-f6bf-412b-aef1-0228e720dd08'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Luôn kiểm tra nguồn gốc thông tin trước khi chia sẻ.'),
  ('e5b34f0f-830e-4b63-a523-5b6657c9eb7d'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Lấy cắp thông tin cá nhân.'),
  ('e2ed674f-cf58-4878-a69b-f7428d0d6d2c'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Lỗi chính tả trong tên miền.'),
  ('f72e25f2-7267-44ad-a202-d9d88d0ed25f'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Tên miền lừa đảo thường có tên miền ngắn, dễ nhầm lẫn, đuôi lạ và thiếu thông tin liên hệ.'),
  ('0483e33a-38c4-44bb-ad31-62e26567b708'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Là hình thức giao tiếp sử dụng công cụ công nghệ số.'),
  ('29acdf48-a58f-49b1-acb2-2125699a46f4'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Bộ luật về An ninh mạng.'),
  ('0f2918cb-c2be-4171-ac94-ec5e3ae9cd4a'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Tự bảo vệ thông tin cá nhân quan trọng (số điện thoại, địa chỉ …).'),
  ('bfb05f69-11e1-4985-a600-00ed84d7d1ad'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Giao tiếp trực tiếp giúp xây dựng mối quan hệ bền chặt hơn giao tiếp qua mạng.'),
  ('8580b418-973b-4071-a49a-5ae7ffbb30fa'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Dễ dàng lưu trữ và tham khảo lại sau này'),
  ('9ccf35bd-f827-493a-ad28-dda5c452dbea'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Kiểm chứng các thông tin trước khi thích và chia sẻ.'),
  ('c2e266bb-ccf7-40b9-ae98-f126bb4fea65'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Thiếu sự tôn trọng.'),
  ('b255101a-d5db-4fe6-a345-ebe092e9c7eb'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Thiếu tập trung, thiếu chất lượng âm thanh.'),
  ('ac2bd5aa-b121-4c29-a7b5-8b5affdde764'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Cần đặt mình vào vị trí người khác để tăng cường sự thông cảm và hiểu biết trong giao tiếp trên mạng.'),
  ('1a66256a-1e9e-4124-a680-5f0d924f1625'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Kêu gọi mọi người chỉ đăng, phát tán các thông tin rõ nguồn gốc, thông tin đã được kiểm chứng, không vi phạm pháp luật.'),
  ('f2e0a8f8-3751-4e28-a0d3-d703387ba064'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Thiếu tin cậy, thiếu liên tục, thiếu tập trung.'),
  ('716c8a25-bb9c-4776-a8cc-f100a3404189'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Người dùng chỉ tiếp xúc với nhau qua màn hình, thiết bị, thiếu các yếu tố ngôn ngữ và cử chỉ không lời.'),
  ('1f49d78d-1a95-4659-ab8a-48952def40d0'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Hội thảo Dartmouth năm 1956.'),
  ('848749e3-be26-442c-acc6-3775352bafd8'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: AI hẹp chỉ thực hiện một nhiệm vụ cụ thể;'),
  ('5e8bea15-1f26-41af-afa8-9ab45bad7641'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Cảm biến và dữ liệu thu thập.'),
  ('187ed00f-01e7-4a49-ab03-ce40bf50d42f'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Tự động hóa dây chuyền sản xuất'),
  ('d23fb0e9-ad20-4a9f-a421-c264af45dbd6'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: AI'),
  ('628c5208-5626-469f-aecb-39564df0562a'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Kinh doanh.'),
  ('b79035bc-5f24-4df4-a7ba-42953e3f9dad'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Xây dựng các phần mềm giúp máy tính có năng lực trí tuệ tương tự con người'),
  ('8767e323-dffc-4600-a951-1974cd9728c2'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Trí tuệ nhân tạo được ứng dụng trong y tế để chuẩn đoán bệnh, phân tích hình ảnh, phát triển thuốc, quản lý hồ sơ bệnh nhân và quyết định hỗ trợ lâm sàng.'),
  ('311aa5c4-3edc-4222-ab08-9e389f8fd9bb'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Trí tuệ nhân tạo là lĩnh vực nghiên cứu các hệ thống máy tính có khả năng thực hiện nhiệm vụ mang tính trí tuệ như con người.'),
  ('e80f14d8-4219-4a6e-ab9c-967fe3868fa1'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Trợ lý ảo là phần mềm AI tương tác với người dùng qua giọng nói hoặc văn bản.'),
  ('434ee846-dc71-450e-a1ea-b762631b2533'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Camera nhận dạng.'),
  ('7ae3bb47-441f-42ec-a118-913bce39d17c'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Đưa ra các chuẩn đoán về bệnh nhiễm trùng máu.'),
  ('4e142f7c-4058-417b-a025-77cb1720c31e'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Theo dõi tiến trình học tập và đề xuất nội dung học tập phù hợp với người học.'),
  ('e799e00e-a48a-4d38-a400-92524af50cfb'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Xe tự lái.'),
  ('bb7494e4-4ac4-4969-aa24-3c7bf015814e'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: IF … THEN …'),
  ('4393d83d-5a49-406a-a750-baa64a4efa3c'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Hệ thống AI học từ dữ liệu đầu vào, tìm ra được các tính chất và quy luật tiềm ẩn trong dữ liệu, rút ra được tri thức để thực hiện công việc tốt hơn trước.'),
  ('f48426bd-549f-4a0a-abf0-81e83717022c'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: AI có thể bị sử dụng để tạo ra các cuộc tấn công mạng tinh vi hơn, khó phát hiện hơn.'),
  ('907d1610-93bd-4759-aab6-27a7d825eed8'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: AI yêu cầu sự kết hợp của nhiều đặc trưng trí tuệ.'),
  ('8b7643b1-9f89-470a-a881-2d5008533d52'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Google Search.'),
  ('a6de0f2d-2226-40b1-a4b5-8ea98d17bdb1'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Khả năng học.'),
  ('d39ea6b5-dd75-4fd5-a6a6-ac6d07dd0194'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Các trợ lí ảo học tập dựa trên AI có thể hỗ trợ học sinh và giáo viên bằng cách trả lời câu hỏi, cung cấp hướng dẫn và tài liệu học tập.'),
  ('987ac615-656e-4f8e-a755-155dec5e6553'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Xác định các bất thường trên hình ảnh CT/MRI sọ não.'),
  ('c10397f8-333f-4d70-a8f3-a32e62f28029'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Lịch sự.'),
  ('4da5d0f3-1e3a-483f-a141-a8c7a5ce7810'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: AI tạo sinh.'),
  ('9c8624a0-ce14-4ea7-a654-a265c355d3d2'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Chuẩn đoán bệnh nhanh chóng và chính xác.'),
  ('e826fb08-421f-4ef0-a27c-fbd43eba7cdc'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Thông tin sai do thu thập dữ liệu sai.'),
  ('26655f9b-59a5-41ad-a655-547933136178'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Khả năng cảm nhận và thấu hiểu cảm xúc của con người một cách trọn vẹn.')
) AS v(question_id, correct_answer, explanation_md)
JOIN public.questions q ON q.id = v.question_id
ON CONFLICT (question_id) DO NOTHING;

-- Batch 12 (80 câu)
INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
SELECT v.id, t.id, NULL, v.question_type, v.cognitive_level, v.track, v.content_md, v.options, false, true, false
FROM (VALUES
  ('6fa105f4-9e33-4aa4-a2c5-79b4610241f7'::uuid, '12-A', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chuyên đề 12A. Giới thiệu trí tuệ nhân tạo

Đánh dấu đúng hoặc sai về một số lĩnh vực nghiên cứu phát triển AI?', '[{"key":"a","text":"Học máy là lĩnh vực nghiên cứu làm cho máy tính có khả năng học từ dữ liệu thu được."},{"key":"b","text":"Xử lý ngôn ngữ tự nhiên là nghiên cứu các mô hình ngôn ngữ để máy tính và con người giao tiếp với nhau."},{"key":"c","text":"Thị giác máy tính là lĩnh vực nghiên cứu phương pháp thu nhận và phân tích nhận dạng hình ảnh."},{"key":"d","text":"AI tạo sinh chỉ tạo ra văn bản từ dữ liệu đã có."}]'::jsonb),
  ('f0e805ab-d994-4df7-a325-ce19bbe922b9'::uuid, '12-A', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chuyên đề 12A. Giới thiệu trí tuệ nhân tạo

Trong nhiều lĩnh vực khoa học công nghệ, hoạt động kinh tế - xã hội và đời sống con người đều có dấu ấn của AI. Đánh dấu đúng hoặc sai trong các phát biểu dưới đây.', '[{"key":"a","text":"Các nghiên cứu AI giúp phát triển robot thành “cobot” có thể hoạt động tự chủ và phối hợp cùng với con người."},{"key":"b","text":"Tính năng mở khoá điện thoại thông minh bằng vân tay là một ứng dụng của AI trong lĩnh vực học máy."},{"key":"c","text":"DeepMind của IBM là một hệ thống AI có thể “bắt chước” quá trình suy nghĩ của bộ não con người."},{"key":"d","text":"Các công cụ AI tạo sinh có thể tạo ra những nội dung giả giống như thật."}]'::jsonb),
  ('427a4944-e344-4589-a4e9-1e39cf6a9653'::uuid, '12-A', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chuyên đề 12A. Giới thiệu trí tuệ nhân tạo

Một số lĩnh vực phát triển nhờ ứng dụng AI đúng hay sai?', '[{"key":"a","text":"AI giúp phát triển người máy thông minh."},{"key":"b","text":"AI giúp chế tạo ra các nhạc cụ truyền thống."},{"key":"c","text":"AI giúp phát triển một số sản phẩm, tiện ích thông minh."},{"key":"d","text":"AI giúp phát triển các dịch vụ."}]'::jsonb),
  ('bc844fb8-27c4-4dd2-a6a6-df47b3629509'::uuid, '12-A', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chuyên đề 12A. Giới thiệu trí tuệ nhân tạo

Mục tiêu của việc phát triển ứng dụng AI là nhằm xây dựng các phần mềm giúp máy tính có được những năng lực trí tuệ như con người.', '[{"key":"a","text":"Khả năng học là khả năng vận dụng logic và tri thức để đưa ra quyết định hoặc kết luận."},{"key":"b","text":"Các dây chuyền lắp ráp là các hệ thống có ứng dụng AI."},{"key":"c","text":"Trí tuệ nhân tạo tổng quát hay Trí tuệ nhân tạo mạnh có khả năng tự học, tự thích nghi và thực hiện được nhiều công việc giống như con người."},{"key":"d","text":"Các máy tìm kiếm thông tin trên Internet như Google, Bing có thể hiểu yêu cầu tra cứu của người dùng được đưa vào bằng văn bản hay bằng tiếng nói."}]'::jsonb),
  ('d4b02ce4-99f3-4617-a33e-5f4346710132'::uuid, '12-A', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chuyên đề 12A. Giới thiệu trí tuệ nhân tạo

Ngày nay, các ứng dụng AI đang trở thành phổ biến trong nhiều lĩnh vực khác nhau.', '[{"key":"a","text":"Robot Asimo của hãng Tesla là robot hình người đầu tiên trên thế giới được tích hợp một loạt ứng dụng AI như tự động điều khiển, nhận dạng hình ảnh, nhận dạng tiếng nói."},{"key":"b","text":"Phiên bản Google dịch được dùng phổ biến hiện nay cho phép dịch nhiều dạng văn bản như các từ, cụm từ, tệp văn bản, trang web."},{"key":"c","text":"Hệ chuyên gia MYCIN sử dụng các kĩ thuật Học máy."},{"key":"d","text":"Facebook ứng dụng nhận dạng khuôn mặt để xác định và gán nhãn tên khá chính xác những người quen xuất hiện trong ảnh của người dùng đưa lên trang cá nhân."}]'::jsonb),
  ('8f60dff3-15b4-4dd2-a27d-2ac7429afb05'::uuid, '12-A', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chuyên đề 12A. Giới thiệu trí tuệ nhân tạo

Nhiều lĩnh vực khoa học, công nghệ và đời sống đã và đang nhận được rất nhiều lợi ích từ sự phát triển của AI.', '[{"key":"a","text":"Các chuyên gia y tế khẳng định phần mềm IBM Watson for Oncology đã góp phần nâng cao hiệu quả điều trị bệnh gan."},{"key":"b","text":"Hệ thống nhận dạng chữ viết tay là một thành tựu của xử lí ngôn ngữ tự nhiên trong AI."},{"key":"c","text":"Trong nông nghiệp, AI được sử dụng trong các trang trại thông minh để theo dõi những yếu tố có ảnh hưởng trực tiếp tới hiệu quả nuôi trồng."},{"key":"d","text":"Trong lĩnh vực khoa học xã hội và nhân văn, AI được sử dụng để mô phỏng và mô hình hoá nhiều hiện tượng xã hội và nhân học."}]'::jsonb),
  ('3bb537e0-fa80-4d85-adaf-c0c702a868bc'::uuid, '12-A', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chuyên đề 12A. Giới thiệu trí tuệ nhân tạo

Phát biểu sau đây đúng hay sai cảnh báo về ứng dụng AI?', '[{"key":"a","text":"AI có khả năng tự động hoá nhiều công việc, dẫn đến áp lực thất nghiệp"},{"key":"b","text":"Vi phạm quyền riêng tư khi dữ liệu cá nhân bị lạm dụng"},{"key":"c","text":"Đe dọa an ninh hệ thống khi bị tấn công xâm nhập hoặc thay đổi dữ liệu"},{"key":"d","text":"Có thể kiểm soát hoặc thay đổi ý thức, hành vi con người một cách không mong muốn"}]'::jsonb),
  ('7d8392d2-f9d5-4d9b-a329-cfdb5b9673f3'::uuid, '12-A', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chuyên đề 12A. Giới thiệu trí tuệ nhân tạo

Sự phát triển của AI đã và đang diễn ra với tốc độ nhanh chóng, có tiềm năng cách mạng hoá nhiều lĩnh vực khoa học và đời sống nhưng cũng kéo theo những nguy cơ cần được cảnh báo.', '[{"key":"a","text":"ChatGPT là một ví dụ điển hình của AI tạo sinh."},{"key":"b","text":"AI tạo sinh tập trung vào việc nghiên cứu làm cho máy tính có khả năng học từ dữ liệu thu được trong quá trình hoạt động để tự hoàn thiện và nâng cao năng lực nhận thức."},{"key":"c","text":"AI có khả năng tự động hoá nhiều công việc, điều này làm tăng mối lo ngại về quyền riêng tư có khả năng bị lạm dụng."},{"key":"d","text":"Những quyết định không chính xác do AI đưa ra có thể gây nguy hại trực tiếp cho con người, ví dụ chẩn đoán sai về tình trạng bệnh tật hay ra quyết định tấn công các mục tiêu dân sự trong xung đột vũ trang,…"}]'::jsonb),
  ('fe124391-099a-4248-a7c8-7a1206fdbf28'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chuyên đề 12B. Kết nối mạng

Mạng LAN là viết tắt của cụm từ nào?', '[{"key":"A","text":"Local Arian Network"},{"key":"B","text":"Lomal Area Network"},{"key":"C","text":"Local Area ."},{"key":"D","text":"Local Area Network"}]'::jsonb),
  ('15d89564-af25-44e5-a293-25b47c12f28b'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chuyên đề 12B. Kết nối mạng

Trường hợp nào không thích hợp để sử dụng mạng LAN?', '[{"key":"A","text":"Tòa nhà"},{"key":"B","text":"Cơ quan"},{"key":"C","text":"Nhà riêng"},{"key":"D","text":"Quận/huyện"}]'::jsonb),
  ('21a68911-c505-4b03-a658-98f38f63214a'::uuid, '12-B', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chuyên đề 12B. Kết nối mạng

Đâu không phải là lợi ích của việc sử dụng mạng máy tính?', '[{"key":"A","text":"Giảm chi phí khi dùng chung phần cứng."},{"key":"B","text":"Giảm chi phí khi dùng chung phần mềm."},{"key":"C","text":"Người sử dụng có quyền kiểm soát độc quyền đối với dữ liệu và ứng dụng của riêng họ."},{"key":"D","text":"Cho phép chia sẻ dữ liệu, tăng hiệu quả sử dụng."}]'::jsonb),
  ('a28baec1-bb3a-4ab5-a714-35bfe666a24b'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chuyên đề 12B. Kết nối mạng

Phát biểu nào sao đây là sai ?', '[{"key":"A","text":"Trong một mạng máy tính các tài nguyên như máy in có thể được chia sẻ."},{"key":"B","text":"Virus có thể lây lan sang các máy tính khác trong một mạng máy tính."},{"key":"C","text":"Người sử dụng có thể giao tiếp với nhau trên mạng máy tính."},{"key":"D","text":"Người sử dụng không thể chia sẻ dữ liệu trên máy tính của mình cho người khác trong cùng một mạng máy tính."}]'::jsonb),
  ('a04cf98d-5b40-4c8b-a3a0-6cc09a8235ce'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chuyên đề 12B. Kết nối mạng

Điền vào chỗ chấm: “Nhờ vào mạng máy tính, người sử dụng có thể (1)….. để trao đổi (2)….. chia sẻ (3)….. và dùng chung các (4)….. trên mạng”.', '[{"key":"A","text":"Liên lạc với nhau – dữ liệu – thông tin – thiết bị"},{"key":"B","text":"Dữ liệu – thông tin – liên lạc với nhau – thiết bị"},{"key":"C","text":"Thông tin – dữ liệu – liên lạc với nhau – thiết bị"},{"key":"D","text":"Liên lạc với nhau – thông tin – dữ liệu – thiết bị"}]'::jsonb),
  ('3a540542-6db1-4272-ae7e-0cc8d113d9d2'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chuyên đề 12B. Kết nối mạng

Mô tả nào sau đây nói về Internet là sai?', '[{"key":"A","text":"Là một mạng máy tính"},{"key":"B","text":"Có phạm vi bao phủ khắp thế giới"},{"key":"C","text":"Hàng tỉ người truy cập và sử dụng"},{"key":"D","text":"Là tài sản và hoạt động dưới sự quản lí của một công ty tin học lớn nhất thế giới"}]'::jsonb),
  ('e840a763-c876-4242-a31f-13c1311286ec'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chuyên đề 12B. Kết nối mạng

Mạng WLAN sử dụng công nghệ nào để kết nối các thiết bị?', '[{"key":"A","text":"Bluetooth"},{"key":"B","text":"Ethernet"},{"key":"C","text":"Wi-Fi"},{"key":"D","text":"Zigbee"}]'::jsonb),
  ('61924d5a-7d97-4532-a238-918989c2e221'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chuyên đề 12B. Kết nối mạng

Mạng diện rộng (WAN) có phạm vi địa lý như thế nào?', '[{"key":"A","text":"Trong một phòng"},{"key":"B","text":"Trong một tòa nhà"},{"key":"C","text":"Trong một thành phố hoặc quốc gia"},{"key":"D","text":"Trong một khu vực nhỏ"}]'::jsonb),
  ('4597459d-3968-442b-a0a1-694947edae55'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chuyên đề 12B. Kết nối mạng

Nhà cung cấp dịch vụ truy cập Internet được gọi là gì?', '[{"key":"A","text":"ISP"},{"key":"B","text":"AP"},{"key":"C","text":"WAN"},{"key":"D","text":"LAN"}]'::jsonb),
  ('b23b8d28-c01f-4d5f-a3f3-08073eb4eb21'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chuyên đề 12B. Kết nối mạng

Giao thức Internet (IP) có vai trò gì trong mạng máy tính?', '[{"key":"A","text":"Chia dữ liệu thành gói tin"},{"key":"B","text":"Quản lý và định tuyến gói tin trên mạng"},{"key":"C","text":"Gửi và nhận thư điện tử"},{"key":"D","text":"Truyền tải dữ liệu của các trang web"}]'::jsonb),
  ('12566b2f-d66c-480f-a407-5f41b4606742'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chuyên đề 12B. Kết nối mạng

Giao thức TCP đảm bảo điều gì trong truyền dữ liệu?', '[{"key":"A","text":"Đảm bảo độ tin cậy và đúng thứ tự"},{"key":"B","text":"Chia dữ liệu thành các tệp"},{"key":"C","text":"Chuyển đổi địa chỉ IP thành tên miền"},{"key":"D","text":"Truyền tải dữ liệu không yêu cầu kết nối"}]'::jsonb),
  ('be632f5d-97ca-460c-a87b-2b939c6d5577'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chuyên đề 12B. Kết nối mạng

Khi kết nối máy tính với Switch, dấu hiệu nào cho thấy kết nối vật lý đã thành công?', '[{"key":"A","text":"Đèn báo hiệu trên cổng sáng"},{"key":"B","text":"Máy tính khởi động lại"},{"key":"C","text":"Địa chỉ IP thay đổi"},{"key":"D","text":"Tự động mở trình duyệt web"}]'::jsonb),
  ('a2d98edf-ef81-490b-a911-ac7a0e089e1f'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chuyên đề 12B. Kết nối mạng

Để kết nối điện thoại thông minh vào Access Point, bạn cần thực hiện bước nào sau đây đầu tiên?', '[{"key":"A","text":"Mở trình duyệt web"},{"key":"B","text":"Chọn mạng cần kết nối"},{"key":"C","text":"Bật Wi-Fi trong cài đặt"},{"key":"D","text":"Nhập mật khẩu mạng"}]'::jsonb),
  ('279dbd51-b7ad-4921-a590-c6504c2eb17c'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chuyên đề 12B. Kết nối mạng

Để kiểm tra kết nối mạng sau khi kết nối với Access Point, bạn nên làm gì?', '[{"key":"A","text":"Kiểm tra đèn báo hiệu trên Access Point"},{"key":"B","text":"Kiểm tra địa chỉ IP"},{"key":"C","text":"Mở trình duyệt web và truy cập vào trang web bất kỳ"},{"key":"D","text":"Kiểm tra cài đặt mạng"}]'::jsonb),
  ('84b32469-96f3-4e7c-a181-921b616fd4b0'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chuyên đề 12B. Kết nối mạng

Khi kết nối máy tính với Switch, loại cáp nào được sử dụng?', '[{"key":"A","text":"Cáp USB"},{"key":"B","text":"Cáp HDMI"},{"key":"C","text":"Cáp mạng RJ45"},{"key":"D","text":"Cáp quang"}]'::jsonb),
  ('e293465a-b62b-467d-a61f-dbd8d45aafb8'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chuyên đề 12B. Kết nối mạng

Dịch vụ nào sau đây không là dịch vụ của điện toán đám mây?', '[{"key":"A","text":"Dịch vụ cung cấp quyền sử dụng hạ tầng qua internet"},{"key":"B","text":"Dịch vụ cung cấp quyền sử dụng phần mềm ứng dụng qua internet"},{"key":"C","text":"Dịch vụ cung cấp quyền sử dụng nền tảng"},{"key":"D","text":"Dịch vụ cung cấp xe tự lái"}]'::jsonb),
  ('b9597d1e-d7e0-4a61-a9cf-da90bfaf7c38'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chuyên đề 12B. Kết nối mạng

DNS có nghĩa là gì?', '[{"key":"A","text":"Dịch vụ tên miền"},{"key":"B","text":"Dịch vụ phân giải tên miền"},{"key":"C","text":"Dịch vụ máy chủ"},{"key":"D","text":"Dịch vụ phân giải máy chủ"}]'::jsonb),
  ('ea213b01-7dc6-41c8-a9d7-bbb73a508d90'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chuyên đề 12B. Kết nối mạng

Muốn kết nối các máy tính trong phạm vi gia đình thành một mạng, nên dùng loại thiết bị nào sau đây?', '[{"key":"A","text":"Switch"},{"key":"B","text":"WAP"},{"key":"C","text":"Modem"},{"key":"D","text":"Router"}]'::jsonb),
  ('2fd69619-e827-4cda-a732-6f7334ca37f0'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chuyên đề 12B. Kết nối mạng

Wi-Fi là một bộ tiêu chuẩn kĩ thuật truyền dữ liệu bằng … được sử dụng rộng rãi trong các mạng cục bộ. Điền cụm từ còn thiếu vào dấu ba chấm.', '[{"key":"A","text":"Cáp xoắn đôi"},{"key":"B","text":"Sóng vô tuyến điện"},{"key":"C","text":"Cáp đồng trục"},{"key":"D","text":"Đường dây điện thoại"}]'::jsonb),
  ('73abfdfd-b3b0-4b17-a805-4c74193e7ddc'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chuyên đề 12B. Kết nối mạng

Mỗi thiết bị tham gia Internet đều phải có địa chỉ. Hiện nay (2024) có bao nhiêu loại địa chỉ IP?', '[{"key":"A","text":"4 loại"},{"key":"B","text":"1 loại"},{"key":"C","text":"3 loại"},{"key":"D","text":"2 loại"}]'::jsonb),
  ('0622fb36-e1f1-4b93-a1f2-fcdd3894f5db'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chuyên đề 12B. Kết nối mạng

Xác định địa chỉ IP tương ứng ở dạng thập phân của địa chỉ sau: 11000000 10101000 00000010 00000011', '[{"key":"A","text":"131.214.23.16"},{"key":"B","text":"192.168.13.210"},{"key":"C","text":"192.168.13.200"},{"key":"D","text":"192.168.2.3"}]'::jsonb),
  ('2a8c5ef4-05ef-4e7b-a838-cceef81253ff'::uuid, '12-B', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chuyên đề 12B. Kết nối mạng

Mệnh đề nào sau đây là SAI khi nói về việc kết nối máy tính và Access Point?', '[{"key":"A","text":"Access Point cần được kết nối với Router hoặc Modem để cung cấp truy cập Internet."},{"key":"B","text":"Máy tính có thể kết nối với Access Point bằng cáp Ethernet hoặc Wi-fi."},{"key":"C","text":"Access Point có thể cung cấp kết nối Internet cho nhiều máy tính cùng lúc."},{"key":"D","text":"Tất cả Access Point khi truy cập đều cần mật khẩu."}]'::jsonb),
  ('aa248e6b-857c-4d91-a447-801b0d12baf6'::uuid, '12-G', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chuyên đề 12G. Giới thiệu nhóm nghề dịch vụ và quản trị

Nhiệm vụ nào sau đây là công việc chính của một kĩ sư quản trị mạng?', '[{"key":"A","text":"Phát triển và triển khai các biện pháp bảo mật mạng để ngăn chặn các cuộc tấn công từ hacker."},{"key":"B","text":"Cài đặt phần cứng và phần mềm cho hệ thống mạng."},{"key":"C","text":"Xây dựng các hệ thống quản lí CSDL trên mạng để lưu trữ thông tin quan trọng của doanh nghiệp."},{"key":"D","text":"Phân tích và xác định nhu cầu về hệ thống thông tin của tổ chức."}]'::jsonb),
  ('cdf3f703-8e9d-4c82-ad7a-ea4a248410a8'::uuid, '12-G', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chuyên đề 12G. Giới thiệu nhóm nghề dịch vụ và quản trị

Trong lĩnh vực Sửa chữa và bảo trì máy tính, vai trò chính của kĩ thuật viên là gì?', '[{"key":"A","text":"Xây dựng CSDL."},{"key":"B","text":"Phân tích dữ liệu."},{"key":"C","text":"Sửa chữa và bảo trì phần cứng máy tính."},{"key":"D","text":"Phát triển ứng dụng di động."}]'::jsonb),
  ('f47f5079-82f6-4fb5-a098-7abbf33a19f1'::uuid, '12-G', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chuyên đề 12G. Giới thiệu nhóm nghề dịch vụ và quản trị

Phương án nào sau đây là kĩ năng không cần thiết đối với nhân lực trong nghề bảo mật hệ thống thông tin?', '[{"key":"A","text":"Kĩ năng phát hiện và phòng ngừa các cuộc tấn công mạng."},{"key":"B","text":"Kĩ năng phân tích và đánh giá các rủi ro bảo mật."},{"key":"C","text":"Kĩ năng phân tích dữ liệu và phát hiện lỗ hổng bảo mật."},{"key":"D","text":"Kĩ năng phân tích và quản trị CSDL."}]'::jsonb),
  ('2989a75f-b135-4edc-aa64-308904ea86ec'::uuid, '12-G', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chuyên đề 12G. Giới thiệu nhóm nghề dịch vụ và quản trị

Nhu cầu nhân lực của xã hội trong hiện tại và tương lai gần về nhóm nghề Bảo mật hệ thống thông tin là gì?', '[{"key":"A","text":"Giảm dần do sự phát triển của công nghệ tự động hoá."},{"key":"B","text":"Tăng cao do nguy cơ tấn công mạng ngày càng gia tăng."},{"key":"C","text":"Ôn định với nhu cầu hiện tại và không có xu hướng thay đổi trong tương lai."},{"key":"D","text":"Giảm do chuyển sang các nghề khác như quản lí dữ liệu, lập trình hệ thống...."}]'::jsonb),
  ('40ba7031-7d20-4e78-acaf-29c543053dc8'::uuid, '12-G', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chuyên đề 12G. Giới thiệu nhóm nghề dịch vụ và quản trị

Lí do chính nào dẫn đến sự gia tăng nhu cầu tuyển dụng nhân lực trong lĩnh vực Quản trị và bảo trì hệ thống?', '[{"key":"A","text":"Sự suy thoái trong việc phát triển các ứng dụng công nghệ thông tin."},{"key":"B","text":"Sự phát triển mạnh mẽ của ngành công nghiệp số."},{"key":"C","text":"Sự tự động hoá trong quản trị hệ thống, giảm thiểu nguy cơ lỗi do con người."},{"key":"D","text":"Sự thay đổi xu hướng sử dụng máy tính và mạng lưới trong doanh nghiệp."}]'::jsonb),
  ('8bdd42e1-ac55-423f-aa37-019f79daa663'::uuid, '12-G', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chuyên đề 12G. Giới thiệu nhóm nghề dịch vụ và quản trị

Dịch vụ sửa chữa và bảo trì máy tính có nhiệm vụ gì?', '[{"key":"A","text":"Chỉ bảo trì phần cứng."},{"key":"B","text":"Hỗ trợ kỹ thuật cho người dùng."},{"key":"C","text":"Chỉ sửa chữa phần mềm."},{"key":"D","text":"Chỉ cung cấp phần mềm mới."}]'::jsonb),
  ('5029f12c-6ef4-486d-a332-0dcbf72ebd87'::uuid, '12-G', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chuyên đề 12G. Giới thiệu nhóm nghề dịch vụ và quản trị

Một trong những công việc liên quan đến phần mềm trong sửa chữa và bảo trì máy tính là gì?', '[{"key":"A","text":"Thay thế bo mạch chủ."},{"key":"B","text":"Lắp đặt thêm thiết bị mạng."},{"key":"C","text":"Cài đặt, cấu hình các phần mềm thông dụng."},{"key":"D","text":"Thay màn hình có độ phân giải cao."}]'::jsonb),
  ('20557c74-0867-4e23-a862-f51b30e07ac2'::uuid, '12-G', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chuyên đề 12G. Giới thiệu nhóm nghề dịch vụ và quản trị

Một trong những kỹ năng mềm cần thiết cho người làm nghề sửa chữa và bảo trì máy tính là gì?', '[{"key":"A","text":"Kỹ năng thiết kế đồ họa"},{"key":"B","text":"Kỹ năng giao tiếp"},{"key":"C","text":"Kỹ năng lập trình web"},{"key":"D","text":"Kỹ năng kế toán"}]'::jsonb),
  ('607394a2-48de-4899-a8d2-4c8d71f29a01'::uuid, '12-G', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chuyên đề 12G. Giới thiệu nhóm nghề dịch vụ và quản trị

Ngành học nào sau đây liên quan đến dịch vụ sửa chữa và bảo trì máy tính?', '[{"key":"A","text":"Kỹ thuật sửa chữa, lắp ráp máy tính"},{"key":"B","text":"Kỹ thuật xây dựng"},{"key":"C","text":"Kỹ thuật điện tử viễn thông"},{"key":"D","text":"Kỹ thuật cơ khí"}]'::jsonb),
  ('1b54ed91-e006-4999-a145-8d5ec9a2d096'::uuid, '12-G', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chuyên đề 12G. Giới thiệu nhóm nghề dịch vụ và quản trị

Một trong những nhiệm vụ chính của người làm nghề sửa chữa và bảo trì máy tính liên quan đến phần mềm là gì?', '[{"key":"A","text":"Thay ổ cứng"},{"key":"B","text":"Cài đặt hoặc cập nhật driver"},{"key":"C","text":"Lắp ráp linh kiện máy tính"},{"key":"D","text":"Bảo trì mạng cục bộ"}]'::jsonb),
  ('e5ef078e-d62c-4e29-a278-47dc81ed244e'::uuid, '12-G', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chuyên đề 12G. Giới thiệu nhóm nghề dịch vụ và quản trị

Chuyên gia quản trị mạng có nhiệm vụ chính nào sau đây?', '[{"key":"A","text":"Thiết kế đồ họa"},{"key":"B","text":"Quản lý và duy trì hệ thống mạng"},{"key":"C","text":"Lập trình phần mềm ứng dụng"},{"key":"D","text":"Kiểm thử phần mềm"}]'::jsonb),
  ('4d5a8ad6-4a6d-47b1-a88e-7a3632782e0c'::uuid, '12-G', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chuyên đề 12G. Giới thiệu nhóm nghề dịch vụ và quản trị

Trong bảo mật hệ thống thông tin, chuyên gia cần hiểu biết về gì?', '[{"key":"A","text":"Phát triển web"},{"key":"B","text":"Tối ưu hóa công cụ tìm kiếm (SEO)"},{"key":"C","text":"Phương thức tấn công mạng như DoS"},{"key":"D","text":"Thiết kế giao diện người dùng"}]'::jsonb),
  ('e151909d-ecef-4843-a935-d2b4cb8ad6a7'::uuid, '12-G', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chuyên đề 12G. Giới thiệu nhóm nghề dịch vụ và quản trị

Tại sao nhu cầu về chuyên gia bảo mật thông tin ngày càng tăng?', '[{"key":"A","text":"Do sự phát triển của lĩnh vực giải trí"},{"key":"B","text":"Do nguy cơ tấn công mạng ngày càng phức tạp"},{"key":"C","text":"Do sự phát triển của thể thao điện tử"},{"key":"D","text":"Do nhu cầu về game trực tuyến"}]'::jsonb),
  ('f6814433-8d5f-4cf4-a143-d412cb7b4395'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chuyên đề 12G. Giới thiệu nhóm nghề dịch vụ và quản trị

Một trong những yêu cầu chính đối với chuyên gia quản trị mạng là gì?', '[{"key":"A","text":"Kỹ năng chỉnh sửa video"},{"key":"B","text":"Kỹ năng nấu ăn"},{"key":"C","text":"Kiến thức về cấu trúc và hoạt động của mạng máy tính"},{"key":"D","text":"Kỹ năng viết lách"}]'::jsonb),
  ('be1a15fc-3304-46c1-ae57-7f1a10ac5547'::uuid, '12-G', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chuyên đề 12G. Giới thiệu nhóm nghề dịch vụ và quản trị

Các cơ sở giáo dục ở Việt Nam cung cấp ngành học nào liên quan đến nhóm nghề quản trị?', '[{"key":"A","text":"Y học"},{"key":"B","text":"Nghệ thuật biểu diễn"},{"key":"C","text":"Quản trị mạng máy tính"},{"key":"D","text":"Du lịch"}]'::jsonb),
  ('ab44dcad-c1a9-4463-afd6-d7b89017ce91'::uuid, '12-G', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chuyên đề 12G. Giới thiệu nhóm nghề dịch vụ và quản trị

Quản trị và bảo trì hệ thống bao gồm những công việc gì?', '[{"key":"A","text":"Quản lí và duy trì hệ thống mạng máy tính của tổ chức."},{"key":"B","text":"Phát triển và triển khai biện pháp bảo mật, giám sát mạng để phát hiện sự xâm nhập trái phép và xử lí các vụ việc liên quan đến bảo mật."},{"key":"C","text":"Cài đặt, cấu hình và bảo mật mạng, theo dõi hiệu suất, xử lí sự cố mạng và đảm bảo mạng luôn hoạt động ổn định."},{"key":"D","text":"Cài đặt, cập nhật và xử lí sự cố để đảm bảo sự ổn định và hiệu suất làm việc của hệ thống."}]'::jsonb),
  ('db7d8d06-2cca-48dd-a237-74d4a6ea81f9'::uuid, '12-G', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chuyên đề 12G. Giới thiệu nhóm nghề dịch vụ và quản trị

Vì sao người làm việc trong nhóm nghề quản trị trong ngành Công nghệ thông tin cần có kiến thức về Luật pháp và tuân thủ quy định?', '[{"key":"A","text":"Để nắm được cách xử lí hiệu quả các sự cố hệ thống, sửa lỗi phần mềm và phần cứng, đảm bảo sự ổn định của hệ thống."},{"key":"B","text":"Để nắm được cấu trúc và hoạt động của mạng máy tính, bao gồm giao thức mạng, phân tích lưu lượng mạng và các thiết bị mạng."},{"key":"C","text":"Để có hiểu biết và tuân thủ luật pháp, các quy định, cũng như các tiêu chuẩn quốc tế hiện hành về bảo mật thông tin và an ninh mạng."},{"key":"D","text":"Để nắm được các phương thức tấn công mạng."}]'::jsonb),
  ('458d8ee0-1d89-453a-aa5c-530042142c13'::uuid, '12-G', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chuyên đề 12G. Giới thiệu nhóm nghề dịch vụ và quản trị

Vì sao người làm nghề sửa chữa, bảo trì máy tính cần có kĩ năng giao tiếp?', '[{"key":"A","text":"Để biết cách tìm kiếm, tra cứu tài liệu hướng dẫn, thông tin hữu ích được chia sẻ trên Internet và phương pháp khắc phục lỗi."},{"key":"B","text":"Để hoàn thành dự án sửa chữa, bảo trì trong thời gian quy định và đáp ứng yêu cầu của khách hàng."},{"key":"C","text":"Để hiểu các yêu cầu của người dùng từ đó có thể giải thích và tư vấn cho họ các giải pháp kĩ thuật một cách dễ hiểu."},{"key":"D","text":"Để có hiểu biết về công nghệ mới."}]'::jsonb),
  ('28757b46-cae3-4a58-aa77-d948bf22d5dc'::uuid, '12-G', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chuyên đề 12G. Giới thiệu nhóm nghề dịch vụ và quản trị

Kĩ năng nào dưới đây KHÔNG cần thiết đối với một kĩ thuật viên CNTT?', '[{"key":"A","text":"Sửa chữa các lỗi thường gặp của máy tính."},{"key":"B","text":"Cài đặt phần mềm."},{"key":"C","text":"Phân tích, thiết kế hệ thống."},{"key":"D","text":"Lắp ráp máy tính."}]'::jsonb),
  ('6e7dd4a1-a41e-43df-a227-69e45cc3ec0f'::uuid, '12-G', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chuyên đề 12G. Giới thiệu nhóm nghề dịch vụ và quản trị

Kĩ năng nào dưới đây KHÔNG cần thiết đối với chuyên viên an toàn thông tin?', '[{"key":"A","text":"Bảo vệ thông tin tránh các truy cập bất hợp pháp."},{"key":"B","text":"Kiểm tra các thành phần phần cứng máy tính như RAM, ổ cứng."},{"key":"C","text":"Bảo đảm hệ thống thông tin sẵn sàng, tin cậy."},{"key":"D","text":"Nghiên cứu, thử nghiệm và đề xuất các giải pháp bảo mật."}]'::jsonb),
  ('b719f691-23ed-497e-abd8-eadc46b18c0f'::uuid, '12-G', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chuyên đề 12G. Giới thiệu nhóm nghề dịch vụ và quản trị

Kĩ năng nào sau đây KHÔNG cần thiết đối với chuyên viên quản trị mạng?', '[{"key":"A","text":"Lập trình điều khiển thiết bị bay không người lái (Drone)."},{"key":"B","text":"Cách sử dụng và xử lí các lỗi thường gặp của bộ phần mềm Microsoft Office."},{"key":"C","text":"Kiến thức về hệ thống mạng, thông tin hạ tầng kĩ thuật phần cứng."},{"key":"D","text":"Kiến thức về phần mềm có liên quan về bảo mật dữ liệu."}]'::jsonb),
  ('fcaceb2e-fcb8-44a6-a38f-7f726d7d8b6f'::uuid, '12-G', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chuyên đề 12G. Giới thiệu nhóm nghề dịch vụ và quản trị

Sao lưu dữ liệu của hệ thống máy tính là nhiệm vụ của nhân viên nào dưới đây?', '[{"key":"A","text":"Kĩ thuật viên sửa chữa và bảo trì máy tính."},{"key":"B","text":"Nhân viên quản trị hệ thống mạng."},{"key":"C","text":"Nhân viên quản trị và bảo trì hệ thống."},{"key":"D","text":"Nhân viên bảo mật hệ thống thông tin."}]'::jsonb),
  ('fcb4c0a7-4f5a-4fbc-a842-010095b2c781'::uuid, '12-G', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chuyên đề 12G. Giới thiệu nhóm nghề dịch vụ và quản trị

Khi hệ thống máy tính bị tấn công DDoS (Distributed Denial of Service – tấn công từ chối dịch vụ phân tán), một quản trị viên mạng sẽ phải làm gì sau đây?', '[{"key":"A","text":"Tắt hệ thống để ngăn chặn cuộc tấn công."},{"key":"B","text":"Cập nhật trạng thái trên mạng xã hội."},{"key":"C","text":"Triển khai các biện pháp bảo mật và khôi phục dịch vụ của hệ thống."},{"key":"D","text":"Thay đổi mật khẩu của tất cả người dùng."}]'::jsonb),
  ('4b1a3abe-8a0d-4710-abdb-8f8f23d2f098'::uuid, '12-G', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chuyên đề 12G. Giới thiệu nhóm nghề dịch vụ và quản trị

Khi đọc thông báo tuyển dụng nghề nghiệp có liên quan đến lĩnh vực Công nghệ thông tin, thông tin nào sau đây là quan trọng nhất?', '[{"key":"A","text":"Mức thu nhập chính thức của người lao động."},{"key":"B","text":"Thông tin của đơn vị tuyển dụng (số lượng nhân viên, mức độ ứng dụng công nghệ thông tin trong công việc)."},{"key":"C","text":"Cơ hội nghề nghiệp, phù hợp với định hướng phát triển cá nhân của em hay không."},{"key":"D","text":"Yêu cầu công việc, kĩ năng và các chứng chỉ cần có đối với ứng viên, mức lương và quyền lợi của người lao động."}]'::jsonb),
  ('da312e55-61e3-4266-afa6-ac2a2a154023'::uuid, '12-B', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** THPT TQT-ĐỀ THI TỐT NGHIỆP THPT

Thiết bị nào có khả năng chuyển tiếp dữ liệu chỉ đến thiết bị đích mà không phải gửi đến tất cả các thiết bị khác trong mạng qua cáp mạng?', '[{"key":"A","text":"Hub"},{"key":"B","text":"Switch"},{"key":"C","text":"Router"},{"key":"D","text":"Modem"}]'::jsonb),
  ('263a95e7-08ee-48ca-ad96-8063fec3511d'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** THPT TQT-ĐỀ THI TỐT NGHIỆP THPT

Có bao nhiêu phiên bản địa chỉ IP chính?', '[{"key":"A","text":"1"},{"key":"B","text":"2"},{"key":"C","text":"3"},{"key":"D","text":"4"}]'::jsonb),
  ('6fc4a065-6b99-4969-a11b-153ee7131200'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** THPT TQT-ĐỀ THI TỐT NGHIỆP THPT

Để mở rộng phạm vi của một mạng LAN không dây, thiết bị nào thường được sử dụng?', '[{"key":"A","text":"Hub"},{"key":"B","text":"Switch"},{"key":"C","text":"Router"},{"key":"D","text":"Wireless Access Point"}]'::jsonb),
  ('b8d566f7-4a00-400f-a188-103f0cb818c5'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** THPT TQT-ĐỀ THI TỐT NGHIỆP THPT

Phương án nào sau đây nêu đúng dạng nhị phân của địa chỉ IP là 192.168.13.7?', '[{"key":"A","text":"11000000.10101000.00001101.01111001"},{"key":"B","text":"11000000.10101000.00001101.00000111"},{"key":"C","text":"11000010.10100110.00000010.01111000"},{"key":"D","text":"11000000.10101000.00000010.00000111"}]'::jsonb),
  ('9f96e7a8-21ec-4cba-a7d5-c34e21b05f68'::uuid, '12-D', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** THPT TQT-ĐỀ THI TỐT NGHIỆP THPT

Thuật ngữ nào sau đây thay thế cho cụm từ "Không gian mạng"?', '[{"key":"A","text":"thế giới số."},{"key":"B","text":"thế giới công nghệ."},{"key":"C","text":"thế giới thực."},{"key":"D","text":"thế giới ảo."}]'::jsonb),
  ('54e46df1-83e3-4edc-a6af-858638ea0541'::uuid, '12-D', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** THPT TQT-ĐỀ THI TỐT NGHIỆP THPT

Hành vi nào sau đây thể hiện sự thấu hiểu đối với những người có hoàn cảnh khó khăn trên không gian mạng?', '[{"key":"A","text":"Lan tỏa các hình ảnh khi trao quà tài trợ."},{"key":"B","text":"Khó chịu khi thấy các thông tin tương tự."},{"key":"C","text":"Nhắn tin động viên bằng sự chân thành."},{"key":"D","text":"Ca ngợi công sức của các tổ chức tài trợ."}]'::jsonb),
  ('c86c7884-c29a-46ce-a983-ad98d2c1658e'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** THPT TQT-ĐỀ THI TỐT NGHIỆP THPT

Có thể nhận biết một AI thông qua mấy đặc trưng?', '[{"key":"A","text":"5"},{"key":"B","text":"3"},{"key":"C","text":"6"},{"key":"D","text":"4"}]'::jsonb),
  ('ab1c2018-5037-439a-a303-813a6571219b'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** THPT TQT-ĐỀ THI TỐT NGHIỆP THPT

Một máy tính được coi là có trí tuệ nhân tạo nếu vượt qua bài kiểm tra nào sau đây?', '[{"key":"A","text":"Computer Test."},{"key":"B","text":"Machine Test."},{"key":"C","text":"Alan Test."},{"key":"D","text":"Turing Test."}]'::jsonb),
  ('348e1718-046a-41c7-a979-707c505157c7'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** THPT TQT-ĐỀ THI TỐT NGHIỆP THPT

Thẻ nào được sử dụng để tạo dòng kẻ ngang trên trang web?', '[{"key":"A","text":"<br>"},{"key":"B","text":"<hr>"},{"key":"C","text":"<line>"},{"key":"D","text":"<span>"}]'::jsonb),
  ('756a9c97-4809-4e76-a2b0-ecc5f64cccca'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** THPT TQT-ĐỀ THI TỐT NGHIỆP THPT

(12F, Chung, D1, NLc, Hiểu
Trong HTML, thẻ <label> thường được sử dụng để làm gì?', '[{"key":"A","text":"Nhập dữ liệu"},{"key":"B","text":"Nhóm phần tử"},{"key":"C","text":"Định nghĩa nhãn cho phần tử input"},{"key":"D","text":"Hiển thị các lựa chọn"}]'::jsonb),
  ('90f3f7c8-cfd4-4c74-a830-d1db426bcc6e'::uuid, '12-F', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** THPT TQT-ĐỀ THI TỐT NGHIỆP THPT

Trong HTML, khi sử dụng thẻ <input> với type="radio", mục đích của nó là để làm gì?', '[{"key":"A","text":"Cho phép chọn nhiều tùy chọn"},{"key":"B","text":"Cho phép chọn một tùy chọn duy nhất trong một nhóm"},{"key":"C","text":"Nhập dữ liệu dạng chữ"},{"key":"D","text":"Nhập dữ liệu dạng số"}]'::jsonb),
  ('31661acc-b304-497d-a85c-8de5124c1359'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** THPT TQT-ĐỀ THI TỐT NGHIỆP THPT

Đoạn mã HTML nào sau đây phù hợp để tạo một phần tử cho phép nhập mật khẩu trong một biểu mẫu đăng nhập?', '[{"key":"A","text":"<input type=\"text\" name=\"password\">"},{"key":"B","text":"<input type=\"password\" name=\"password\">"},{"key":"C","text":"<textarea name=\"password\"></textarea>"},{"key":"D","text":"<textarea type=\"password\"></textarea>"}]'::jsonb),
  ('bc230d1a-f414-4f38-ad85-e2cfc4242125'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** TN-Bai1-6

Em hãy tìm hiểu trên Internet và cho biết phương án nào sau đây là tên của hệ chuyên gia về Toán học?', '[{"key":"A","text":"DENDRAL."},{"key":"B","text":"MYCIN."},{"key":"C","text":"HEARSAY."},{"key":"D","text":"MACSYMA."}]'::jsonb),
  ('a26edb27-3c13-40c9-a60a-4890c0f7332b'::uuid, '12-D', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** TN-Bai1-6

Các quy tắc ứng xử trên mạng xã hội phù hợp với quy định của pháp luật được nêu trong văn bản nào?', '[{"key":"A","text":"Quyết định số 874-QĐ-BTTTT ngày 17/6/2021."},{"key":"B","text":"Quyết định số 874-QĐ-BTTTT ngày 17/6/2019."},{"key":"C","text":"Quyết định số 847-QĐ-BTTTT ngày 17/6/2021."},{"key":"D","text":"Quyết định số 784-QĐ-BTTTT ngày 17/6/2020."}]'::jsonb),
  ('6126998f-8f69-4ab0-ae11-25e2e55c89cd'::uuid, '12-D', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** TN-Bai1-6

Phương án nào sau đây không là công cụ giao tiếp trong không gian mạng?', '[{"key":"A","text":"Mạng xã hội."},{"key":"B","text":"Hội nghị truyền hình."},{"key":"C","text":"Thư giấy."},{"key":"D","text":"FaceTime."}]'::jsonb),
  ('b6cd908f-560c-4c4f-aa55-07b11b07a893'::uuid, '12-D', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** TN-Bai1-6

Giao tiếp trong không gian mạng giúp mở rộng kết nối xã hội như thế nào?', '[{"key":"A","text":"Không gian mạng cung cấp nhiều công cụ giao tiếp trực tuyến như hội nghị truyền hình, nhắn tin nhanh, thư điện tử, mạng xã hội, ..."},{"key":"B","text":"Những người sống xa nhau có thể giao tiếp với nhau mọi lúc, mọi nơi, miễn là có kết nối mạng."},{"key":"C","text":"Điện thoại video giúp con người gần nhau hơn khi không có điều kiện sống cùng nhau."},{"key":"D","text":"Giúp xây dựng thương hiệu cá nhân hoặc doanh nghiệp bằng cách thông qua các kênh truyền thông xã hội, tạo ấn tượng tốt để thu hút khách hàng và bạn bè."}]'::jsonb),
  ('b076ea6d-9453-42dd-ac5d-ba774db02a47'::uuid, '12-D', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** TN-Bai1-6

Vì sao lại nói giao tiếp trong không gian mạng ẩn chứa nhiều nguy cơ về bảo mật và quyền riêng tư?', '[{"key":"A","text":"Trong không gian mạng, người sử dụng có thể dễ dàng giấu mặt, tạo ra các bản sao không đầy đủ của bản thân hoặc giả mạo thông tin, làm cho người khác khó đánh giá được tính chân thật của thông tin và sự thật về người đối diện."},{"key":"B","text":"Mất kết nối mạng dẫn đến giao tiếp bị trì hoãn hoặc bị gián đoạn."},{"key":"C","text":"Dữ liệu bị xâm phạm khiến các thông tin riêng tư và nhạy cảm bị rò rỉ hoặc bị tấn công bởi những kẻ xấu."},{"key":"D","text":"Thư điện tử hay tin nhắn có thể gây khó khăn trong việc truyền đạt cảm xúc và dẫn đến những hiểu lầm không đáng có."}]'::jsonb),
  ('baa4430d-9d92-4ce4-a293-2c189f14efb0'::uuid, '12-D', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** TN-Bai1-6

Em cần ứng xử như thế nào để thể hiện sự tôn trọng khi giao tiếp trong không gian mạng?', '[{"key":"A","text":"Cố gắng đặt mình vào hoàn cảnh của người khác để có thể hiểu được những suy nghĩ, tình cảm, vấn đề của họ."},{"key":"B","text":"Không sử dụng ngôn từ nhạy cảm, lăng mạ, châm chọc, phỉ bảng hoặc phân biệt chủng tộc, giới tính, tôn giáo,…"},{"key":"C","text":"Không châm chọc hoặc làm cho người khác cảm thấy bị tổn thương."},{"key":"D","text":"Gửi những lời động viên chân thành, những tin nhắn an ủi khi người khác đang gặp khó khăn."}]'::jsonb),
  ('e7f68683-7da3-4014-a2c6-1d2ab41fe5f4'::uuid, '12-D', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** TN-Bai1-6

Khi tham một cuộc thảo luận trên mạng xã hội, em cần ứng xử như thế nào?', '[{"key":"A","text":"Tự ý trao đổi thông tin riêng tư trong thư điện tử giữa hai người với bên thứ ba."},{"key":"B","text":"Mặc quần áo lịch sự và không để lộ những vật dụng hoặc cảnh quan không phù hợp."},{"key":"C","text":"Sử dụng ngôn từ khiêu khích khi không đồng tình với ý kiến của người khác."},{"key":"D","text":"Nếu có ý kiến trái ngược, cần trao đổi một cách lịch sự trên tinh thần tôn trọng quan điểm của người khác."}]'::jsonb),
  ('4e0c09c0-ddcb-4460-a887-574572271085'::uuid, '12-D', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** TN-Bai1-6

Phương án nào sau đây không là tình huống sử dụng giao tiếp trong không gian mạng?', '[{"key":"A","text":"Tham gia một cuộc họp trực tuyến."},{"key":"B","text":"Tới thăm nhà họ hàng."},{"key":"C","text":"Nộp bài tập bằng thư điện tử."},{"key":"D","text":"Trò chuyện nhóm trên Facebook."}]'::jsonb),
  ('9bec0375-8015-46a8-a706-9e49d7901368'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Tin - Đề 0502

Trí tuệ nhân tạo hẹp (AI yếu) có đặc điểm nào sau đây?', '[{"key":"A","text":"Có khả năng tự đưa ra quyết định trong mọi tình huống."},{"key":"B","text":"Có thể tự học và tự thích nghi."},{"key":"C","text":"Thực hiện được mọi công việc như con người."},{"key":"D","text":"Chỉ thực hiện được một nhiệm vụ cụ thể."}]'::jsonb),
  ('9ed3a917-f24e-4205-aa94-bbf0af3cbe48'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Tin - Đề 0502

Công nghệ nhận dạng chữ viết tay bằng trí tuệ nhân tạo được ứng dụng phổ biến trong lĩnh vực:', '[{"key":"A","text":"Dịch thuật văn bản đa ngôn ngữ."},{"key":"B","text":"Tự động hoá nhập liệu và xác minh chữ kí trong các giao dịch điện tử."},{"key":"C","text":"Tạo hiệu ứng chữ viết trong thiết kế đồ họa."},{"key":"D","text":"Giải trí và trò chơi trực tuyến."}]'::jsonb),
  ('df110226-4dc7-47ee-a9cf-3b4cf479f7b5'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Tin - Đề 0502

Trước sự phát triển mạnh mẽ của trí tuệ nhân tạo (AI), công việc nào sau đây vẫn cần đến vai trò trực tiếp của con người trong tương lai?', '[{"key":"A","text":"Vận hành robot lắp ráp trong nhà máy sản xuất ô tô."},{"key":"B","text":"Tư vấn và hỗ trợ khách hàng trên các trang thương mại điện tử."},{"key":"C","text":"Điều khiển xe taxi trên các tuyến đường cố định."},{"key":"D","text":"Thực hiện các ca phẫu thuật phức tạp."}]'::jsonb),
  ('21d2abce-b872-4864-a4f9-a65645297c6e'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Tin - Đề 0502

Giao thức TCP không đảm nhận nhiệm vụ nào trong các nhiệm vụ sau đây?', '[{"key":"A","text":"Quản lí việc thiết lập, duy trì và đóng kết nối giữa các thiết bị mạng."},{"key":"B","text":"Quản lí việc định địa chỉ và định tuyến các gói dữ liệu trong mạng."},{"key":"C","text":"Đảm bảo truyền tải dữ liệu đáng tin cậy và theo đúng thứ tự từ nguồn đến đích."},{"key":"D","text":"Xác định cách chia dữ liệu thành các gói, kiểm tra tính toàn vẹn của dữ liệu và quản lí việc truyền dữ liệu lại nếu cần."}]'::jsonb),
  ('1853be11-d0ff-4365-a460-83587ec19196'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Tin - Đề 0502

Trong mạng LAN của một cơ quan, nhân viên cần thực hiện những bước nào sau đây để truy cập đến thư mục đã được chia sẻ?', '[{"key":"A","text":"Bật Bluetooth trên máy tính → Tìm thiết bị ở gần → Nháy chọn vào thư mục được chia sẻ."},{"key":"B","text":"Truy cập vào email → Gửi yêu cầu truy cập → Đợi trưởng phòng cấp quyền → Nháy chọn vào thư mục được chia sẻ."},{"key":"C","text":"Kết nối máy tính với Access Point → Lựa chọn thư mục được chia sẻ → Truy cập vào thư mục được chia sẻ."},{"key":"D","text":"Mở File Explorer trên máy tính → Nháy chọn Network → Nháy chọn máy tính chứa thư mục chia sẻ → Nháy chọn tên thư mục được chia sẻ."}]'::jsonb),
  ('e724b628-8ef1-4c27-ad17-9c7c936a91ba'::uuid, '12-D', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Tin - Đề 0502

Điểm nào sau đây thể hiện rõ nhất sự tiện lợi trong giao tiếp trên không gian mạng?', '[{"key":"A","text":"Có thể xóa toàn bộ lịch sử trò chuyện bất kỳ lúc nào."},{"key":"B","text":"Người dùng phải đăng nhập cùng lúc để trò chuyện."},{"key":"C","text":"Có thể liên hệ với nhau mọi lúc, mọi nơi chỉ cần có kết nối Internet."},{"key":"D","text":"Tất cả thông tin đều được lưu trữ trên thiết bị cá nhân."}]'::jsonb)
) AS v(id, topic_code, question_type, cognitive_level, track, content_md, options)
JOIN public.topics t ON t.code = v.topic_code
ON CONFLICT (id) DO NOTHING;

INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
SELECT v.question_id, v.correct_answer, v.explanation_md
FROM (VALUES
  ('6fa105f4-9e33-4aa4-a2c5-79b4610241f7'::uuid, '{"a":true,"b":true,"c":true,"d":false}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Đúng; b) Đúng; c) Đúng; d) Sai.'),
  ('f0e805ab-d994-4df7-a325-ce19bbe922b9'::uuid, '{"a":true,"b":false,"c":false,"d":true}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Đúng; b) Sai; c) Sai; d) Đúng.'),
  ('427a4944-e344-4589-a4e9-1e39cf6a9653'::uuid, '{"a":true,"b":false,"c":true,"d":true}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Đúng; b) Sai; c) Đúng; d) Đúng.'),
  ('bc844fb8-27c4-4dd2-a6a6-df47b3629509'::uuid, '{"a":false,"b":false,"c":true,"d":true}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Sai; b) Sai; c) Đúng; d) Đúng.'),
  ('d4b02ce4-99f3-4617-a33e-5f4346710132'::uuid, '{"a":false,"b":true,"c":false,"d":true}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Sai; b) Đúng; c) Sai; d) Đúng.'),
  ('8f60dff3-15b4-4dd2-a27d-2ac7429afb05'::uuid, '{"a":false,"b":false,"c":true,"d":true}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Sai; b) Sai; c) Đúng; d) Đúng.'),
  ('3bb537e0-fa80-4d85-adaf-c0c702a868bc'::uuid, '{"a":true,"b":true,"c":true,"d":true}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Đúng; b) Đúng; c) Đúng; d) Đúng.'),
  ('7d8392d2-f9d5-4d9b-a329-cfdb5b9673f3'::uuid, '{"a":true,"b":false,"c":false,"d":true}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Đúng; b) Sai; c) Sai; d) Đúng.'),
  ('fe124391-099a-4248-a7c8-7a1206fdbf28'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Local Area Network'),
  ('15d89564-af25-44e5-a293-25b47c12f28b'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Quận/huyện'),
  ('21a68911-c505-4b03-a658-98f38f63214a'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Người sử dụng có quyền kiểm soát độc quyền đối với dữ liệu và ứng dụng của riêng họ.'),
  ('a28baec1-bb3a-4ab5-a714-35bfe666a24b'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Người sử dụng không thể chia sẻ dữ liệu trên máy tính của mình cho người khác trong cùng một mạng máy tính.'),
  ('a04cf98d-5b40-4c8b-a3a0-6cc09a8235ce'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Liên lạc với nhau – thông tin – dữ liệu – thiết bị'),
  ('3a540542-6db1-4272-ae7e-0cc8d113d9d2'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Là tài sản và hoạt động dưới sự quản lí của một công ty tin học lớn nhất thế giới'),
  ('e840a763-c876-4242-a31f-13c1311286ec'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Wi-Fi'),
  ('61924d5a-7d97-4532-a238-918989c2e221'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Trong một thành phố hoặc quốc gia'),
  ('4597459d-3968-442b-a0a1-694947edae55'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: ISP'),
  ('b23b8d28-c01f-4d5f-a3f3-08073eb4eb21'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Quản lý và định tuyến gói tin trên mạng'),
  ('12566b2f-d66c-480f-a407-5f41b4606742'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Đảm bảo độ tin cậy và đúng thứ tự'),
  ('be632f5d-97ca-460c-a87b-2b939c6d5577'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Đèn báo hiệu trên cổng sáng'),
  ('a2d98edf-ef81-490b-a911-ac7a0e089e1f'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Bật Wi-Fi trong cài đặt'),
  ('279dbd51-b7ad-4921-a590-c6504c2eb17c'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Mở trình duyệt web và truy cập vào trang web bất kỳ'),
  ('84b32469-96f3-4e7c-a181-921b616fd4b0'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Cáp mạng RJ45'),
  ('e293465a-b62b-467d-a61f-dbd8d45aafb8'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Dịch vụ cung cấp xe tự lái'),
  ('b9597d1e-d7e0-4a61-a9cf-da90bfaf7c38'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Dịch vụ phân giải tên miền'),
  ('ea213b01-7dc6-41c8-a9d7-bbb73a508d90'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Switch'),
  ('2fd69619-e827-4cda-a732-6f7334ca37f0'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Sóng vô tuyến điện'),
  ('73abfdfd-b3b0-4b17-a805-4c74193e7ddc'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: 2 loại'),
  ('0622fb36-e1f1-4b93-a1f2-fcdd3894f5db'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: 192.168.2.3'),
  ('2a8c5ef4-05ef-4e7b-a838-cceef81253ff'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Tất cả Access Point khi truy cập đều cần mật khẩu.'),
  ('aa248e6b-857c-4d91-a447-801b0d12baf6'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Phát triển và triển khai các biện pháp bảo mật mạng để ngăn chặn các cuộc tấn công từ hacker.'),
  ('cdf3f703-8e9d-4c82-ad7a-ea4a248410a8'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Sửa chữa và bảo trì phần cứng máy tính.'),
  ('f47f5079-82f6-4fb5-a098-7abbf33a19f1'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Kĩ năng phân tích và quản trị CSDL.'),
  ('2989a75f-b135-4edc-aa64-308904ea86ec'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Tăng cao do nguy cơ tấn công mạng ngày càng gia tăng.'),
  ('40ba7031-7d20-4e78-acaf-29c543053dc8'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Sự tự động hoá trong quản trị hệ thống, giảm thiểu nguy cơ lỗi do con người.'),
  ('8bdd42e1-ac55-423f-aa37-019f79daa663'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Hỗ trợ kỹ thuật cho người dùng.'),
  ('5029f12c-6ef4-486d-a332-0dcbf72ebd87'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Cài đặt, cấu hình các phần mềm thông dụng.'),
  ('20557c74-0867-4e23-a862-f51b30e07ac2'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Kỹ năng giao tiếp'),
  ('607394a2-48de-4899-a8d2-4c8d71f29a01'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Kỹ thuật sửa chữa, lắp ráp máy tính'),
  ('1b54ed91-e006-4999-a145-8d5ec9a2d096'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Cài đặt hoặc cập nhật driver'),
  ('e5ef078e-d62c-4e29-a278-47dc81ed244e'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Quản lý và duy trì hệ thống mạng'),
  ('4d5a8ad6-4a6d-47b1-a88e-7a3632782e0c'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Phương thức tấn công mạng như DoS'),
  ('e151909d-ecef-4843-a935-d2b4cb8ad6a7'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Do nguy cơ tấn công mạng ngày càng phức tạp'),
  ('f6814433-8d5f-4cf4-a143-d412cb7b4395'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Kiến thức về cấu trúc và hoạt động của mạng máy tính'),
  ('be1a15fc-3304-46c1-ae57-7f1a10ac5547'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Quản trị mạng máy tính'),
  ('ab44dcad-c1a9-4463-afd6-d7b89017ce91'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Phát triển và triển khai biện pháp bảo mật, giám sát mạng để phát hiện sự xâm nhập trái phép và xử lí các vụ việc liên quan đến bảo mật.'),
  ('db7d8d06-2cca-48dd-a237-74d4a6ea81f9'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Để có hiểu biết và tuân thủ luật pháp, các quy định, cũng như các tiêu chuẩn quốc tế hiện hành về bảo mật thông tin và an ninh mạng.'),
  ('458d8ee0-1d89-453a-aa5c-530042142c13'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Để hiểu các yêu cầu của người dùng từ đó có thể giải thích và tư vấn cho họ các giải pháp kĩ thuật một cách dễ hiểu.'),
  ('28757b46-cae3-4a58-aa77-d948bf22d5dc'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Phân tích, thiết kế hệ thống.'),
  ('6e7dd4a1-a41e-43df-a227-69e45cc3ec0f'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Kiểm tra các thành phần phần cứng máy tính như RAM, ổ cứng.'),
  ('b719f691-23ed-497e-abd8-eadc46b18c0f'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Lập trình điều khiển thiết bị bay không người lái (Drone).'),
  ('fcaceb2e-fcb8-44a6-a38f-7f726d7d8b6f'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Nhân viên quản trị và bảo trì hệ thống.'),
  ('fcb4c0a7-4f5a-4fbc-a842-010095b2c781'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Triển khai các biện pháp bảo mật và khôi phục dịch vụ của hệ thống.'),
  ('4b1a3abe-8a0d-4710-abdb-8f8f23d2f098'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Yêu cầu công việc, kĩ năng và các chứng chỉ cần có đối với ứng viên, mức lương và quyền lợi của người lao động.'),
  ('da312e55-61e3-4266-afa6-ac2a2a154023'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Switch'),
  ('263a95e7-08ee-48ca-ad96-8063fec3511d'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: 2'),
  ('6fc4a065-6b99-4969-a11b-153ee7131200'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Wireless Access Point'),
  ('b8d566f7-4a00-400f-a188-103f0cb818c5'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: 11000000.10101000.00001101.00000111'),
  ('9f96e7a8-21ec-4cba-a7d5-c34e21b05f68'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: thế giới ảo.'),
  ('54e46df1-83e3-4edc-a6af-858638ea0541'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Nhắn tin động viên bằng sự chân thành.'),
  ('c86c7884-c29a-46ce-a983-ad98d2c1658e'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: 5'),
  ('ab1c2018-5037-439a-a303-813a6571219b'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Turing Test.'),
  ('348e1718-046a-41c7-a979-707c505157c7'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: <hr>'),
  ('756a9c97-4809-4e76-a2b0-ecc5f64cccca'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Định nghĩa nhãn cho phần tử input'),
  ('90f3f7c8-cfd4-4c74-a830-d1db426bcc6e'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Cho phép chọn một tùy chọn duy nhất trong một nhóm'),
  ('31661acc-b304-497d-a85c-8de5124c1359'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: <input type="password" name="password">'),
  ('bc230d1a-f414-4f38-ad85-e2cfc4242125'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: MACSYMA.'),
  ('a26edb27-3c13-40c9-a60a-4890c0f7332b'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Quyết định số 874-QĐ-BTTTT ngày 17/6/2021.'),
  ('6126998f-8f69-4ab0-ae11-25e2e55c89cd'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Thư giấy.'),
  ('b6cd908f-560c-4c4f-aa55-07b11b07a893'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Giúp xây dựng thương hiệu cá nhân hoặc doanh nghiệp bằng cách thông qua các kênh truyền thông xã hội, tạo ấn tượng tốt để thu hút khách hàng và bạn bè.'),
  ('b076ea6d-9453-42dd-ac5d-ba774db02a47'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Dữ liệu bị xâm phạm khiến các thông tin riêng tư và nhạy cảm bị rò rỉ hoặc bị tấn công bởi những kẻ xấu.'),
  ('baa4430d-9d92-4ce4-a293-2c189f14efb0'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Không châm chọc hoặc làm cho người khác cảm thấy bị tổn thương.'),
  ('e7f68683-7da3-4014-a2c6-1d2ab41fe5f4'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Nếu có ý kiến trái ngược, cần trao đổi một cách lịch sự trên tinh thần tôn trọng quan điểm của người khác.'),
  ('4e0c09c0-ddcb-4460-a887-574572271085'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Tới thăm nhà họ hàng.'),
  ('9bec0375-8015-46a8-a706-9e49d7901368'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Chỉ thực hiện được một nhiệm vụ cụ thể.'),
  ('9ed3a917-f24e-4205-aa94-bbf0af3cbe48'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Tự động hoá nhập liệu và xác minh chữ kí trong các giao dịch điện tử.'),
  ('df110226-4dc7-47ee-a9cf-3b4cf479f7b5'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Thực hiện các ca phẫu thuật phức tạp.'),
  ('21d2abce-b872-4864-a4f9-a65645297c6e'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Quản lí việc định địa chỉ và định tuyến các gói dữ liệu trong mạng.'),
  ('1853be11-d0ff-4365-a460-83587ec19196'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Mở File Explorer trên máy tính → Nháy chọn Network → Nháy chọn máy tính chứa thư mục chia sẻ → Nháy chọn tên thư mục được chia sẻ.'),
  ('e724b628-8ef1-4c27-ad17-9c7c936a91ba'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Có thể liên hệ với nhau mọi lúc, mọi nơi chỉ cần có kết nối Internet.')
) AS v(question_id, correct_answer, explanation_md)
JOIN public.questions q ON q.id = v.question_id
ON CONFLICT (question_id) DO NOTHING;

-- Batch 13 (80 câu)
INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
SELECT v.id, t.id, NULL, v.question_type, v.cognitive_level, v.track, v.content_md, v.options, false, true, false
FROM (VALUES
  ('6e99841a-302a-409e-aa2b-ecd945b47d6d'::uuid, '12-D', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Tin - Đề 0502

Ưu điểm nào sau đây của giao tiếp qua mạng góp phần giúp người dùng dễ dàng trao đổi thông tin mà không tốn nhiều thời gian, chi phí đi lại?', '[{"key":"A","text":"Có thể sử dụng biểu tượng cảm xúc để thể hiện cảm xúc."},{"key":"B","text":"Thông tin được mã hóa và bảo mật tốt hơn."},{"key":"C","text":"Có thể trò chuyện, hội họp từ xa chỉ cần thiết bị kết nối Internet."},{"key":"D","text":"Mỗi cuộc trò chuyện đều được lưu lại trên nền tảng mạng xã hội."}]'::jsonb),
  ('4514c6fa-2d33-4e36-a7f3-e5f9d5dd71e6'::uuid, '12-D', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Tin - Đề 0502

Trong nhóm Chat của lớp, một bạn chia sẻ bài viết hữu ích về ôn tập thi học kỳ, một số bạn khác buông lời trêu chọc, không tôn trọng nỗ lực của bạn ấy. Ứng xử nào sau đây là phù hợp với văn hóa giao tiếp văn minh trên không gian mạng?', '[{"key":"A","text":"Khuyên bạn đó nên im lặng để tránh bị trêu chọc."},{"key":"B","text":"Góp ý với các bạn trêu chọc và thể hiện sự ủng hộ với người chia sẻ."},{"key":"C","text":"Đăng bài viết khác nhằm thu hút sự chú ý khỏi tình huống đó."},{"key":"D","text":"Báo cáo sự việc với giáo viên chủ nhiệm ngay lập tức."}]'::jsonb),
  ('7fff0ab4-e90b-4a7f-aefb-47d5a547b7ca'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Tin - Đề 0502

Thẻ nào sau đây thường được nằm trong thẻ <head>?', '[{"key":"A","text":"<html>"},{"key":"B","text":"<body>"},{"key":"C","text":"<p>"},{"key":"D","text":"<title>"}]'::jsonb),
  ('da79500e-d08e-43e7-aecc-af2babb54e2c'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Tin - Đề 0502

Thuộc tính nào trong thẻ tạo siêu liên kết dùng để xác định địa chỉ tài liệu được liên kết?', '[{"key":"A","text":"link"},{"key":"B","text":"src"},{"key":"C","text":"href"},{"key":"D","text":"target"}]'::jsonb),
  ('3fd23231-8ff7-42a9-abb4-7f13cbd84706'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Tin - Đề 0502

Để liệt kê danh sách có thứ tự các môn thi, đoạn mã lệnh HTML nào sau đây là đúng?', '[{"key":"A","text":"<li><ul> Văn, Toán, Lựa chọn 1, Lựa chọn 2 </ul></li>"},{"key":"B","text":"<ul><ol>Văn</ol><ol>Toán</ol><ol>Lựa chọn 1</ol><ol>Lựa chọn 2 </ol></ul>"},{"key":"C","text":"<ol><li>Văn</li><li>Toán</li><li>Lựa chọn 1</li><li> Lựa chọn 2 </li></ol>"},{"key":"D","text":"<ul><li>Văn</li><li>Toán</li><li>Lựa chọn 1</li><li> Lựa chọn 2 </li></ul>"}]'::jsonb),
  ('3010e795-aa07-4f65-acf6-41f80c1e94a7'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Tin - Đề 0502

Cho đoạn mã lệnh CSS sau:
.content {color: red;}
div {color: yellow !important;}
div.content {color: blue;}
và đoạn mã lệnh HTML sau đây:
<div class="content"><p>Màu sắc văn bản.</p></div>
Nội dung trong thẻ <p> có màu sắc gì?', '[{"key":"A","text":"Đen"},{"key":"B","text":"Đỏ"},{"key":"C","text":"Vàng"},{"key":"D","text":"Xanh"}]'::jsonb),
  ('a8b03ecd-428e-4f80-a7b2-ae20894bb807'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Tin - Đề 0502

Đoạn mã HTML phù hợp để tạo một nút cho phép chọn một tập tin và tải lên máy chủ là:', '[{"key":"A","text":"<input type = \"file\" value =\"Gửi thông tin\">"},{"key":"B","text":"<input type = \"button\" value =\"Gửi thông tin\">"},{"key":"C","text":"<input type = \"submit\" value =\"Gửi thông tin\">"},{"key":"D","text":"<input type = \"password\" value =\"Gửi thông tin\">"}]'::jsonb),
  ('4bb75c22-b288-4e0c-acc4-5a34f0bfd1b8'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Tin - Đề 0502

Nếu muốn tất cả các thẻ tiêu đề h3 hiển thị trên trang web có cỡ chữ 30px và chiều rộng khung 500px thì cần viết lệnh CSS nào cho đúng?', '[{"key":"A","text":"h3 {font-size: 30px; height: 500px;}"},{"key":"B","text":"h3 {font-size: 500px; width: 30px;}"},{"key":"C","text":"h3 {font-size: 30px; width: 500px;}"},{"key":"D","text":"h3 {font-size: 500px; height: 30px;}"}]'::jsonb),
  ('75a5702f-ccce-4f0e-ac2c-9f95803c2d29'::uuid, '12-G', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Tin - Đề 0502

Nhiệm vụ nào sau đây thuộc về công việc của một kỹ sư an ninh mạng?', '[{"key":"A","text":"Cài đặt máy in và thiết bị ngoại vi cho văn phòng."},{"key":"B","text":"Quản lí lịch làm việc và tài nguyên nhân sự."},{"key":"C","text":"Phát hiện, ngăn chặn và xử lí các mối đe dọa an ninh mạng."},{"key":"D","text":"Thiết kế giao diện người dùng cho phần mềm di động."}]'::jsonb),
  ('7acd804c-b43e-4a14-a523-eab70498dddd'::uuid, '12-G', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Tin - Đề 0502

Chuyên viên quản lý dự án công nghệ thông tin thường thực hiện nhiệm vụ gì?', '[{"key":"A","text":"Viết mã nguồn cho hệ thống phần mềm."},{"key":"B","text":"Quản lý tiến độ, ngân sách và tài nguyên của dự án công nghệ thông tin."},{"key":"C","text":"Bảo trì thiết bị phần cứng."},{"key":"D","text":"Thiết lập các thiết bị mạng cơ bản."}]'::jsonb),
  ('cdeaa395-51e5-4a56-aad8-99afec7f56d4'::uuid, '12-G', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Tin - Đề 0502

Sinh viên ngành Công nghệ thông tin thường được học những môn học nào đặc trưng cho chuyên ngành của mình là:', '[{"key":"A","text":"Thiết kế đồ họa; Lịch sử Đảng; Quản trị kinh doanh."},{"key":"B","text":"Nhập môn lập trình; Cơ sở dữ liệu; Mạng máy tính."},{"key":"C","text":"Kinh tế học đại cương; Kỹ năng giao tiếp; Âm nhạc ứng dụng."},{"key":"D","text":"Văn học; Tâm lý học; Quản lý giáo dục."}]'::jsonb),
  ('f296c109-23ae-4320-a92f-58b429231048'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Tin - Đề 0503

Phát biểu nào sau đây là đúng về Router?', '[{"key":"A","text":"Chỉ hoạt động trong mạng nội bộ (LAN)"},{"key":"B","text":"Không cần cấu hoạt động."},{"key":"C","text":"Kết nối các mạng khác nhau và định tuyến đường truyền giữa chúng."},{"key":"D","text":"Chỉ hỗ trợ kết nối không dây."}]'::jsonb),
  ('712e434e-82d1-4f2e-a70c-0ece444b2919'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Tin - Đề 0503

Phát biểu nào sau đây mô tả sai về giao thức IP?', '[{"key":"A","text":"Mỗi thiết bị kết nối Internet đều cần có một địa chỉ IP."},{"key":"B","text":"Giao thức IP sử dụng địa chỉ MAC để phân chia dữ liệu thành các gói nhỏ."},{"key":"C","text":"Router sử dụng giao thức IP để xác định đường đi tối ưu cho gói dữ liệu."},{"key":"D","text":"IP là tên viết tắt của Internet Protocol."}]'::jsonb),
  ('e15fa2cc-d3fd-448e-a42d-df1875d0dbe7'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Tin - Đề 0503

Phát biểu nào sau đây là chính xác nhất về Trí tuệ nhân tạo tổng quát (AI mạnh)?', '[{"key":"A","text":"Có trí thông minh tương đương với con người trong nhiều lĩnh vực."},{"key":"B","text":"Chỉ thực hiện được một nhiệm vụ cụ thể."},{"key":"C","text":"Có khả năng tự học và thực hiện nhiều công việc giống như con người."},{"key":"D","text":"Hoạt động mà không cần khả năng học tập hay suy luận."}]'::jsonb),
  ('f030c39f-68b8-4c04-abed-417a74e941ba'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Tin - Đề 0503

Cổng RJ45 trên Switch có vai trò nào dưới đây trong việc kết nối mạng?', '[{"key":"A","text":"Là nơi kết nối giữa các thiết bị trong mạng LAN."},{"key":"B","text":"Dùng để sạc pin cho các thiết bị mạng."},{"key":"C","text":"Kết nối dùng trong việc cấu hình phần mềm mạng."},{"key":"D","text":"Là nơi gắn ăng-ten phát sóng WiFi."}]'::jsonb),
  ('3a17d048-d3ff-46ee-a195-9246140d56b8'::uuid, '12-D', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Tin - Đề 0503

Phương án nào dưới đây là lợi ích của việc giao tiếp qua mạng xã hội?', '[{"key":"A","text":"Giúp kết nối với bạn bè, người thân một cách nhanh chóng."},{"key":"B","text":"Làm giảm khả năng tương tác trong đời sống thực."},{"key":"C","text":"Thông tin được kiểm duyệt nghiêm ngặt trước khi đăng."},{"key":"D","text":"Dễ dẫn đến hiểu lầm vì thiếu ngôn ngữ cơ thể."}]'::jsonb),
  ('e1593e49-a33b-4f45-ada4-f16f72c4b347'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Tin - Đề 0503

Nếu muốn tất cả các thẻ tiêu đề h2 hiển thị trên trang web có chiều rộng khung 400px và nội dung căn giữa thì cần viết lệnh CSS nào cho đúng?', '[{"key":"A","text":"h2 {height: 400px; text-align: justify;}"},{"key":"B","text":"h2 {height: 400px; text-align: center;}"},{"key":"C","text":"h2 {width: 400px; text-align: justify;}"},{"key":"D","text":"h2 {width: 400px; text-align: center;}"}]'::jsonb),
  ('06156f4b-08ee-40ee-a5d2-dcd01d2268b1'::uuid, '12-D', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Tin - Đề 0503

Trong lúc học trực tuyến, bạn Lý nhận được nhiều tin nhắn riêng trên điện thoại và phải trả lời liên tục. Đôi khi chất lượng đường truyền không đảm bảo, bạn Lý cũng không nghe được đấy đủ nội dung giảng của thầy cô. Tình huống của bạn Lý thể hiện nhược điểm nào của việc giao tiếp trong không gian mạng?', '[{"key":"A","text":"Thiếu bảo mật, thiếu liên tục"},{"key":"B","text":"Thiếu tập trung, thiếu liên tục."},{"key":"C","text":"Thiếu tập trung, thiếu bảo mật."},{"key":"D","text":"Thiếu tin cậy, thiếu bảo mật."}]'::jsonb),
  ('42a4dd3d-2be4-40d3-a197-f926cec293c2'::uuid, '12-D', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Tin - Đề 0503

Trong nhóm Zalo của lớp: Khi lớp trưởng yêu cầu mọi người nộp bài tập cuối kỳ, An trả lời: "Nộp bài tập thì ai cũng phải làm, đừng có làm như mình đặc biệt vậy!". Phương án nào sau đây là cách bạn nên xử lý phù hợp nhất với ứng xử nhân văn trong giao tiếp trên không gian mạng trong tình huống này?', '[{"key":"A","text":"Bỏ qua vì chuyện nhỏ, không cần quan tâm đến lời An nói."},{"key":"B","text":"Góp ý nhẹ nhàng và nhắc An nên tôn trọng công sức của người khác."},{"key":"C","text":"Rời khỏi nhóm lớp để tránh những xung đột không đáng có."},{"key":"D","text":"Đáp trả lại An bằng lời lẽ gay gắt để bảo vệ lớp trưởng."}]'::jsonb),
  ('c4e68211-7f1b-4963-a45f-8a0a586eaaa4'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** KSCL12.1 2025 TI 0901

Phương án nào sau đây thể hiện khả năng cảm nhận và hiểu biết môi trường xung quanh của AI?', '[{"key":"A","text":"Khả năng học."},{"key":"B","text":"Khả năng hiểu ngôn ngữ."},{"key":"C","text":"Khả năng nhận thức."},{"key":"D","text":"Khả năng suy luận."}]'::jsonb),
  ('d90895ef-514e-41b5-a77d-4f69027ef9ff'::uuid, '12-D', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** KSCL12.1 2025 TI 0901

Hành vi nào sau đây bị xem là vi phạm pháp luật trên không gian mạng?', '[{"key":"A","text":"Phát tán phần mềm độc hại gây ảnh hưởng đến dữ liệu của người khác."},{"key":"B","text":"Bình luận thể hiện ý kiến cá nhân về một bộ phim đang chiếu."},{"key":"C","text":"Tạo nhóm trò chuyện riêng để thảo luận học tập cùng bạn bè."},{"key":"D","text":"Sử dụng biệt danh thay cho tên thật khi đăng ký tài khoản."}]'::jsonb),
  ('85f1a0f8-7b63-41c7-a7ce-7a795e3d0348'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** KSCL12.1 2025 TI 0901

Để tạo một danh sách không có thứ tự trong HTML với các mục được hiển thị bằng hình vuông đặc (square bullets). Đoạn mã nào sau đây là đúng?', '[{"key":"A","text":"<ol type=\"square\">"},{"key":"B","text":"<ul start=\"square\">"},{"key":"C","text":"<ol start=\"square\">"},{"key":"D","text":"<ul type=\"square\">"}]'::jsonb),
  ('e182823b-4984-4eca-a9ac-591d212e1c5f'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** KSCL12.1 2025 TI 0901

Để kết nối 20 máy tính trong phòng máy thành một mạng LAN sao cho đảm bảo hiệu quả và tối ưu, phương án nào dưới đây là phù hợp nhất?', '[{"key":"A","text":"2 switch 10 cổng."},{"key":"B","text":"4 switch 5 cổng."},{"key":"C","text":"1 switch 24 cổng."},{"key":"D","text":"3 switch 8 cổng."}]'::jsonb),
  ('cc72ce17-141a-4156-ab1f-a9dc1407f48a'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** KSCL12.1 2025 TI 0901

Đoạn mã HTML nào sau đây là đúng để tạo ra một bảng đơn giản có một hàng chứa hai ô dữ liệu riêng biệt với nội dung lần lượt là "Tên" và "Nguyễn Văn A"?', '[{"key":"A","text":"<table><tr><td>Tên</td></tr><tr><td>Nguyễn Văn A</td></tr></table>"},{"key":"B","text":"<table><tr><td>Tên</td><td>Nguyễn Văn A</td></tr></table>"},{"key":"C","text":"<table><tr><td>Tên Nguyễn Văn A</td></tr></table>"},{"key":"D","text":"<table><tr>Tên</tr><tr>Nguyễn Văn A</tr></table>"}]'::jsonb),
  ('931498aa-d185-4ad3-a10e-1557eea6dae8'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** KSCL12.1 2025 TI 0901

Hệ thống nào sau đây thể hiện AI có khả năng học và suy luận dựa trên tri thức đã thu thập?', '[{"key":"A","text":"Máy bán hàng tự động hoàn tiền nếu người dùng không nhận được sản phẩm sau khi thanh toán."},{"key":"B","text":"Ứng dụng gợi ý video ngày càng chính xác nhờ phân tích thói quen xem của người dùng."},{"key":"C","text":"Trang web bán hàng trực tuyến luôn hiển thị danh mục sản phẩm giống nhau cho mọi người dùng."},{"key":"D","text":"Thiết bị báo thức thay đổi giờ chuông dựa trên lịch sử ngủ, theo các quy tắc cài đặt sẵn."}]'::jsonb),
  ('8d8ee6f6-0aca-4010-addf-883e0ed4be3c'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** KSCL12.1 2025 TI 0901

Nhúng một hình ảnh vào trang web bằng thẻ <img>, để hiển thị một đoạn văn bản "Logo công ty" thay thế cho hình ảnh bị lỗi. Thuộc tính trong thẻ <img> nào dưới đây là đúng?', '[{"key":"A","text":"alt=\"Logo công ty\""},{"key":"B","text":"href=\"Logo công ty \""},{"key":"C","text":"src=\"Logo công ty \""},{"key":"D","text":"title=\"Logo công ty\""}]'::jsonb),
  ('e0e07b92-34ae-4cec-a71d-7646e75c3731'::uuid, '12-G', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** KSCL12.1 2025 TI 0901

Trong cuộc hội thảo vớg tini chủ đề “Nhân lực CNTT: Cơ hội và Thách thức”, một khách mời đã chia sẻ: “Trong thời đại hiện nay, có rất nhiều mối đe doạ từ tấn công mạng ngày cành vi. Nhiệm vụ của các chuyên viên trong ngành này là phải đảm bảo dữ liệu và hệ thống khỏi các mối đe doạ đó”. Em hãy cho biết vị khách mời đang nhắc đến nhóm công việc nào dưới đây?', '[{"key":"A","text":"Sửa chữa và bảo trì máy tính."},{"key":"B","text":"Bảo mật hệ thống thông tin."},{"key":"C","text":"Phân tích, xử lí dữ liệu."},{"key":"D","text":"Quản trị mạng."}]'::jsonb),
  ('3bcf05d7-4b0a-405a-afab-2d3a086a0c46'::uuid, '12-F', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** KSCL12.1 2025 TI 0901

Phương án nào dưới đây là đúng về kết quả áp dụng CSS, khi một trang web sử dụng cả tệp CSS ngoài (liên kết bằng thẻ <link>) và thẻ <style> nội bộ, trong đó có các thuộc tính trùng lặp được định nghĩa cho cùng một phần tử?', '[{"key":"A","text":"Trang web sẽ không hiển thị đúng cách do xung đột CSS."},{"key":"B","text":"Các thuộc tính trong tệp CSS ngoài sẽ được ưu tiên áp dụng."},{"key":"C","text":"Các thuộc tính trong thẻ <style> nội bộ sẽ được ưu tiên áp dụng."},{"key":"D","text":"Trình duyệt sẽ ngẫu nhiên chọn một trong hai thuộc tính để áp dụng."}]'::jsonb),
  ('b4c5b381-1edd-425d-a6f7-dda92e51d74a'::uuid, '12-F-CS', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'cs'::public.topic_track, '> 📚 **Tài liệu ôn thi:** KSCL12.1 2025 TI 0901

Ứng dụng nào sau đây là ví dụ điển hình của trí tuệ nhân tạo (AI) trong chẩn đoán bệnh?', '[{"key":"A","text":"Hệ thống hỗ trợ theo dõi tình trạng bệnh nhân và cảnh báo khi có chỉ số bất thường."},{"key":"B","text":"Ứng dụng nhắc lịch uống thuốc và ghi nhận phản hồi của bệnh nhân theo thời gian thực."},{"key":"C","text":"Phần mềm sử dụng học máy để phân tích hình ảnh y khoa và phát hiện dấu hiệu bệnh lý."},{"key":"D","text":"Nền tảng phân tích thống kê hồ sơ bệnh án nhằm đưa ra các báo cáo sức khỏe tổng quát."}]'::jsonb),
  ('3203440e-b2e1-4c68-aa47-04de890d0029'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** KSCL12.1 2025 TI 0901

Phương án nào sau đây là nguyên nhân mà các thiết bị trong mạng có thể trao đổi dữ liệu với nhau khi sử dụng cùng một giao thức mạng?', '[{"key":"A","text":"Vì dữ liệu được mã hóa bằng cùng một phương pháp bảo mật đặc biệt."},{"key":"B","text":"Do dữ liệu được đóng gói và truyền theo một quy tắc chung đã được thỏa thuận."},{"key":"C","text":"Bởi mạng sẽ cung cấp tốc độ truy cập Internet ổn định cho mọi thiết bị."},{"key":"D","text":"Nhờ khả năng nhận dạng địa chỉ vật lý (MAC) giữa các thiết bị."}]'::jsonb),
  ('a0240997-72c5-47de-a2c8-ced78d0a923c'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** KSCL12.1 2025 TI 0901

Phát biểu nào sau đây về liên kết trong trang web là đúng?', '[{"key":"A","text":"Nếu trong trang web có sử dụng liên kết trong thì nên sử dụng đường dẫn tuyệt đối."},{"key":"B","text":"Nên sử dụng đường dẫn trực tiếp vì luôn đảm bảo có thể truy cập từ bất cứ đâu."},{"key":"C","text":"Hai phần trên cùng một trang web có thể được liên kết với nhau bởi một siêu liên kết."},{"key":"D","text":"Nếu trong trang Web có sử dụng liên kết ngoài thì nên sử dụng đường dẫn tương đối."}]'::jsonb),
  ('b177ea84-6065-4933-ac8f-c73d28653678'::uuid, '12-D', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** KSCL12.1 2025 TI 0901

Hành vi nào dưới đây là biểu hiện của ứng xử nhân văn trên không gian mạng?', '[{"key":"A","text":"Bình luận tích cực, động viên người gặp khó khăn trên mạng xã hội."},{"key":"B","text":"Gửi tin nhắn mang tính xúc phạm khi không đồng tình với quan điểm người khác."},{"key":"C","text":"Chia sẻ hình ảnh của người khác mà chưa có sự đồng ý."},{"key":"D","text":"Lợi dụng mạng xã hội để trêu chọc, chế giễu người có hoàn cảnh đặc biệt."}]'::jsonb),
  ('12d642e1-1ef0-4cd1-a172-a49ab85c9b06'::uuid, '12-G', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** KSCL12.1 2025 TI 0901

Kỹ năng nào dưới đây KHÔNG thuộc phạm vi công việc của chuyên viên quản trị hệ thống mạng?', '[{"key":"A","text":"Cập nhật phần mềm bảo mật định kỳ."},{"key":"B","text":"Cấu hình và giám sát hoạt động của hệ thống mạng."},{"key":"C","text":"Thiết kế giao diện đồ họa cho website."},{"key":"D","text":"Phân tích và xử lý sự cố kết nối mạng."}]'::jsonb),
  ('351d6cfc-f5dc-4cc1-a754-6e1212e75c0c'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** KSCL12.1 2025 TI 0901

Giao thức TCP trong bộ TCP/IP đảm nhận chức năng nào sau đây?', '[{"key":"A","text":"Phân giải tên miền để tìm địa chỉ IP tương ứng."},{"key":"B","text":"Đảm bảo dữ liệu được truyền chính xác, đúng thứ tự."},{"key":"C","text":"Mã hóa dữ liệu trước khi tiến hành truyền qua mạng."},{"key":"D","text":"Cấp phát địa chỉ IP cho các thiết bị trong hệ thống mạng."}]'::jsonb),
  ('307414a1-1565-45c6-af5f-aac0596531ed'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** KSCL12.1 2025 TI 0901

Phương án nào sau đây là đúng khi nói về vai trò của Modem ?', '[{"key":"A","text":"Lưu trữ tạm thời dữ liệu mạng và thực hiện phân phối gói tin đến đích."},{"key":"B","text":"Chuyển đổi tín hiệu giữa dạng số và dạng tương tự khi truyền dữ liệu."},{"key":"C","text":"Kết nối các máy tính trong mạng cục bộ thông qua cáp mạng chuyên dụng."},{"key":"D","text":"Phát tín hiệu không dây và cấp địa chỉ IP cho các thiết bị trong mạng."}]'::jsonb),
  ('9265e2b9-8e3f-40bf-a0bc-b4c19dba9bae'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** KSCL12.1 2025 TI 0901

Phương án nào dưới đây mô tả đúng chức năng của đoạn mã HTML sau?
Mật khẩu: <input type= “password” name= “Matkhau”>', '[{"key":"A","text":"Hiển thị dòng có nhãn Mật khẩu và ô password để người dùng nhập mật khẩu."},{"key":"B","text":"Hiển thị dòng có nhãn password và ô Matkhau để người dùng nhập mật khẩu."},{"key":"C","text":"Hiển thị dòng có nhãn Matkhau và ô password để người dùng nhập mật khẩu."},{"key":"D","text":"Hiển thị dòng có nhãn password và ô Mật khẩu để người dùng nhập mật khẩu."}]'::jsonb),
  ('6fb7b991-97d5-4f6a-ac4a-b3c509bcd0e8'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** KSCL12.1 2025 TI 0901

Phương án nào sau đây là một nguy cơ rủi ro về an ninh, an toàn khi sử dụng AI?', '[{"key":"A","text":"AI không thể tương tác bằng ngôn ngữ tự nhiên."},{"key":"B","text":"AI có thể bị lợi dụng để đưa ra quyết định tấn công hoặc gây hại."},{"key":"C","text":"AI dễ bị lỗi nếu không cập nhật phần mềm."},{"key":"D","text":"AI có thể đưa ra dự đoán sai nếu thiếu dữ liệu học tập."}]'::jsonb),
  ('8fd78afc-db57-41c4-a94d-bbffbcbddd76'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** BẮC NINH - LẦN 1 - ĐA

Trong phòng máy thực hành Tin học có một bảng hướng dẫn với nội dung như sau: Kết nối máy tính vào mạng phù hợp → Tìm máy in trong mạng → Thêm máy in → Cài đặt driver máy in → Kiểm tra kết nối và in thử.
Quy trình trên thực hiện công việc gì sau đây?', '[{"key":"A","text":"Hướng dẫn kết nối và sử dụng máy in đã được chia sẻ trong mạng."},{"key":"B","text":"Hướng dẫn chia sẻ máy in trong mạng LAN."},{"key":"C","text":"Hướng dẫn thiết lập máy in."},{"key":"D","text":"Hướng dẫn cài đặt driver cho máy in trong phòng máy."}]'::jsonb),
  ('c05be500-f5ee-43b2-a41c-5b803ce43a71'::uuid, '12-D', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** HA NOI-3210-2026

Học sinh H sử dụng công cụ AI để viết giới thiệu các điểm mới của kỳ thi tốt nghiệp THPT năm 2026 và dự định đăng lên mạng xã hội. Để thể hiện ứng xử nhân văn và có trách nhiệm trong môi trường số, H nên làm gì?', '[{"key":"A","text":"Kiểm tra tính chính xác của thông tin trong bài viết, ghi rõ có dùng AI."},{"key":"B","text":"Thêm tiêu đề gây chú ý để tăng lượt xem, chia sẻ và kiểm tra lại nội dung sau."},{"key":"C","text":"Đăng ngay để kịp thời phổ biến cho mọi người, nếu phát hiện sai thì sửa lại sau."},{"key":"D","text":"Chỉ chia sẻ trong nhóm nhỏ để tránh gây tranh cãi và hạn chế bình luận tiêu cực."}]'::jsonb),
  ('c8fdb175-8e11-44a6-a77b-07ac6f33447c'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** HA NOI-3210-2026

Các nhân viên phòng kinh doanh đồng loạt báo cáo rằng họ không thể truy cập vào bất kỳ trang web nào trên Internet để làm việc, nhưng họ vẫn có thể in tải liệu qua mạng nội bộ và gửi dữ liệu cho nhau qua hệ thống máy chủ nội bộ. Với vai trò là người quản trị mạng, thao tác nào sau đây cần thực hiện ngay?', '[{"key":"A","text":"Kiểm tra và tìm lỗi trong mã nguồn trang web của công ty."},{"key":"B","text":"Kiểm tra lại kết nối mạng nội bộ của từng máy vì có thể đang bị lỏng dây."},{"key":"C","text":"Kiểm tra trạng thái kết nối Internet của Modem và khởi động lại."},{"key":"D","text":"Kiểm tra máy chủ nội bộ của công ty vì có thể máy chủ đang bị lỗi."}]'::jsonb),
  ('f3def3e4-84f4-4fbe-a00e-27a408f47e1f'::uuid, '12-A', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** HA NOI-3210-2026

Một cửa hàng sử dụng chatbot AI để tư vấn và chốt đơn. Chatbot yêu cầu khách hàng cung cấp họ tên, số điện thoại và địa chỉ để giao hàng. Bạn A không nên thực hiện hành động nào sau đây để đảm bảo an toàn cho bản thân khi sử dụng hệ thống này?', '[{"key":"A","text":"Kiểm tra các điều khoản dịch vụ và cam kết về việc thực hiện đảm bảo quyền riêng tư của khách hàng."},{"key":"B","text":"Gửi ảnh giấy tờ tùy thân và các thông tin cần thiết cho giao hàng để chatbot tự điền đơn nhanh hơn."},{"key":"C","text":"Yêu cầu xác nhận đơn hàng trước khi giao và chỉ thanh toán thông qua phương thức đã lựa chọn."},{"key":"D","text":"Chỉ cung cấp thông tin cần thiết qua kênh nhắn tin chính thức và hạn chế chia sẻ dữ liệu ở nơi công khai."}]'::jsonb),
  ('a949517e-f4a5-4b1a-ae88-c7a52bd88df3'::uuid, '12-B', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** HA NOI-3210-2026

Phương án nào dưới đây nêu đúng sự khác biệt chính giữa Modem và Router?', '[{"key":"A","text":"Modem chỉ dùng cho kết nối có dây, Router chỉ dùng cho kết nối không dây trong mạng nội bộ."},{"key":"B","text":"Modem có nhiệm vụ kết nối các thiết bị trong mạng nội bộ, Router kết nối mạng nội bộ với nhà cung cấp dịch vụ."},{"key":"C","text":"Modem chuyển đổi tín hiệu từ nhà cung cấp dịch vụ thành tín hiệu số, Router chia sẻ kết nối đó tới nhiều thiết bị trong mạng nội bộ."},{"key":"D","text":"Router dùng để giải mã tín hiệu từ đường dây cáp quang, Modem dùng để quản lý địa chỉ IP của các thiết bị di động."}]'::jsonb),
  ('6f4527aa-f262-4e06-aaf0-6b436ebaa36d'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** HA NOI-3210-2026

Thiết bị nào dưới đây tích hợp đồng thời chức năng của bộ định tuyến, bộ chuyển mạch và điểm truy cập không dây (WAP)?', '[{"key":"A","text":"Router Wi-Fi."},{"key":"B","text":"Switch 24 cổng."},{"key":"C","text":"Hub 24 cổng."},{"key":"D","text":"Modem ADSL."}]'::jsonb),
  ('d45e93c3-56c3-478a-ab28-c2152a7f1b46'::uuid, '11-F', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** HA NOI-3210-2026

Cơ sở dữ liệu THUVIEN có hai bảng: DOCGIA (maDG, tenDG) lưu trữ mã và tên độc giả, MUONTRA (maMT, maDG, ngayMuon) lưu trữ mã mượn trả, mã độc giả và ngày mượn. Hai bảng này liên kết với nhau qua trường maDG.
Phương án nào dưới đây nêu đúng ý nghĩa của trường maDG trong bảng MUONTRA?', '[{"key":"A","text":"Khóa chống trùng lặp."},{"key":"B","text":"Bản ghi."},{"key":"C","text":"Khóa chính."},{"key":"D","text":"Khóa ngoại."}]'::jsonb),
  ('3485bfe4-63a2-49e5-a56b-8eea0fa4e09e'::uuid, '10-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** HA NOI-3210-2026

Chọn một trong hai ngôn ngữ Python hoặc C++ để xem xét đoạn chương trình sau:
Đoạn chương trình viết bằng ngôn ngữ Python
Đoạn chương trình viết bằng ngôn ngữ C++
s = "kstinthpt2026tin" print(s.find("tin"))
string s = "kstinthpt2026tin"; cout << s.find("tin");
Phương án nào dưới đây nêu đúng dữ liệu được in ra của đoạn chương trình trên?', '[{"key":"A","text":"2"},{"key":"B","text":"3"},{"key":"C","text":"14"},{"key":"D","text":"13"}]'::jsonb),
  ('a96a8935-8326-491e-ad27-790de9fe160b'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** HA NOI-3210-2026

Ví dụ nào sau đây thể hiện rõ nhất khả năng học từ dữ liệu của hệ thống AI?', '[{"key":"A","text":"Camera an ninh hiển thị hình ảnh theo thuật toán cố định, không thay đổi theo thói quen sử dụng."},{"key":"B","text":"Youtube đề xuất video ngày càng phù hợp sau khi phân tích lịch sử xem của người dùng."},{"key":"C","text":"Đèn hành lang tự bật khi phát hiện chuyển động, rồi tự tắt sau một khoảng thời gian đã cài đặt."},{"key":"D","text":"Máy tính bỏ túi xử lí thông tin tự động theo chương trình cố định (thuật toán xác định trước)."}]'::jsonb),
  ('0effd973-eea8-40a0-a4a1-739a746c3f61'::uuid, '10-F', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** HA NOI-3210-2026

Chọn một trong hai ngôn ngữ Python hoặc C++ để xem xét đoạn chương trình sau:
Đoạn chương trình viết bằng ngôn ngữ Python
Đoạn chương trình viết bằng ngôn ngữ C++
n = 10
int n = 10;
s = 0
int s = 0;
while n > 0:
while(n > 0){
s = s + n // 3
s = s + n / 3;
n = n - 1
n = n - 1;
print(s)
}
cout << s;
Phương án nào dưới đây nêu đúng giá trị của s sau khi thực hiện đoạn chương trình trên?', '[{"key":"A","text":"12"},{"key":"B","text":"13"},{"key":"C","text":"15"},{"key":"D","text":"14"}]'::jsonb),
  ('2cca9643-b6fb-413e-a952-4cc5aef4fb31'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** HA NOI-3210-2026

Cho đoạn mã HTML tạo bảng sau đây:
<table>
<tr> <th> Name 1 </th> <th> Name 2 </th> </tr>
<tr> <td> Nội dung </td> <td> Nội dung </td> </tr>
<tr> <td> Nội dung </td> <td> Nội dung </td> </tr>
</table>
Phương án nào dưới đây nêu đúng số hàng và cột của bảng được tạo bởi câu lệnh trên?', '[{"key":"A","text":"2 hàng, 2 cột."},{"key":"B","text":"3 hàng, 2 cột."},{"key":"C","text":"3 hàng, 3 cột."},{"key":"D","text":"2 hàng, 3 cột."}]'::jsonb),
  ('35655bb0-efaa-4960-a8a9-9f82054feb11'::uuid, '12-B', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** HA NOI-3210-2026

Khi tải một tệp tin có dung lượng lớn trên Internet về máy tính, vì sao người dùng có thể tạm dừng và sau đó tiếp tục tải mà không cần tải lại từ đầu?', '[{"key":"A","text":"Vì máy chủ web tự động chia tệp tin thành hai phần bằng nhau trước khi gửi."},{"key":"B","text":"Vì bộ định tuyến (Router) lưu trữ tạm thời toàn bộ tệp tin đang truyền."},{"key":"C","text":"Vì giao thức TCP đánh số thứ tự các gói tin và có cơ chế xác nhận dữ liệu."},{"key":"D","text":"Vì giao thức IP có khả năng ghi nhớ toàn bộ tiến trình truyền dữ liệu."}]'::jsonb),
  ('797515ac-bb53-45a0-ab56-b11afa798078'::uuid, '10-F', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** HÀ TĨNH (0906) - LẦN 1 - ĐA

Lựa chọn ngôn ngữ Python hoặc C++ để tìm hiểu đoạn chương trình sau:
Đoạn chương trình viết bằng Python
Đoạn chương trình viết bằng C++
n = 8
s = 0
for i in range(1, n+1):
if i % 3 == 0:
s += i
print(s)
int n = 8, s = 0;
for(int i = 1; i <= n; i++){
if(i % 3 == 0)
s += i;
}
cout << s;
Sau khi thực hiện đoạn chương trình trên, giá trị của biến s được in ra trên màn hình là bao nhiêu?', '[{"key":"A","text":"12"},{"key":"B","text":"9"},{"key":"C","text":"15"},{"key":"D","text":"18"}]'::jsonb),
  ('ed613037-530f-4990-ac3e-f9d66713d497'::uuid, '10-F', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** NGHỆ AN (0902) - LẦN 1 - ĐA

Lựa chọn ngôn ngữ Python hoặc C++ để tìm hiểu đoạn chương trình sau:
Đoạn chương trình viết bằng Python
Đoạn chương trình viết bằng C++
s = 0
for i in range(1, 5):
if i > 2:
s = s + i * 2
else:
s = s + i
print(s)
int s = 0;
for (int i = 1; i < 5; i++)
if (i > 2)
s = s + i * 2;
else
s = s + i;
cout << s;
Sau khi thực hiện xong đoạn chương trình trên, kết quả nào sau đây được hiển thị trên màn hình?', '[{"key":"A","text":"17"},{"key":"B","text":"20"},{"key":"C","text":"10"},{"key":"D","text":"14"}]'::jsonb),
  ('4b945c1b-2be9-433c-a172-27358b29a169'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Ma de thi 0501 Tin hoc TT lan 2 (2025-2026)

Muốn sử dụng tệp CSS ngoài có tên fit.css để định dạng cho trang web, em cần khai báo như thế nào trong phần <head>?', '[{"key":"A","text":"<script rel=\"stylesheet\" href=\"fit.css\"></script>"},{"key":"B","text":"<style href=\"fit.css\"></style>"},{"key":"C","text":"<link rel=\"stylesheet\" href=\"fit.css\">"},{"key":"D","text":"<a rel=\"stylesheet\" href=\"fit.css\">"}]'::jsonb),
  ('975e22e4-3ac6-4f98-af51-e815aeab1e4e'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Ma de thi 0501 Tin hoc TT lan 2 (2025-2026)

Các quy tắc định dạng kiểu internal CSS thường được đặt trong cặp thẻ nào?', '[{"key":"A","text":"<label> </label>"},{"key":"B","text":"<table> </table>"},{"key":"C","text":"<style> </style>"},{"key":"D","text":"<form> </form>"}]'::jsonb),
  ('17858055-b21b-4b09-a082-91387ca76d5c'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Ma de thi 0501 Tin hoc TT lan 2 (2025-2026)

Quan sát địa chỉ IPv4 172.16.5.24. Theo cấu trúc địa chỉ IPv4 trong bài học, đâu là Network ID?', '[{"key":"A","text":"172.16.5."},{"key":"B","text":"16.5.24."},{"key":"C","text":"172.5.24."},{"key":"D","text":"172.16."}]'::jsonb),
  ('414917bc-39f9-4632-a094-c2444b161c0d'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Ma de thi 0501 Tin hoc TT lan 2 (2025-2026)

Một hệ thống AI chỉ được tạo ra để nhận diện khuôn mặt khi mở khóa điện thoại. Hệ thống đó thuộc loại nào?”', '[{"key":"A","text":"AI yếu."},{"key":"B","text":"Mạng máy tính."},{"key":"C","text":"AI mạnh."},{"key":"D","text":"Siêu trí tuệ nhân tạo."}]'::jsonb),
  ('f676313d-35d6-49a4-a98b-a32d65e9e527'::uuid, '12-B', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Ma de thi 0501 Tin hoc TT lan 2 (2025-2026)

Một trường học có hai mạng LAN ở hai dãy nhà khác nhau và cần kết nối để truyền dữ liệu qua mạng diện rộng. Thiết bị nào đóng vai trò xác định đường đi tối ưu cho gói tin?”', '[{"key":"A","text":"Card mạng."},{"key":"B","text":"Access Point."},{"key":"C","text":"Switch."},{"key":"D","text":"Router."}]'::jsonb),
  ('042c0638-bb1e-42fc-a5c2-80cb79a785a5'::uuid, '12-D', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Ma de thi 0501 Tin hoc TT lan 2 (2025-2026)

Vấn đề nào sau đây không phải là vấn đề tiềm ẩn của giao tiếp qua không gian mạng?', '[{"key":"A","text":"Nguy cơ bị rình rập, quấy rối."},{"key":"B","text":"Nguy cơ nghiện Internet."},{"key":"C","text":"Tăng cường kỹ năng viết."},{"key":"D","text":"Hiểu lầm trong giao tiếp văn bản."}]'::jsonb),
  ('737ef9a6-bf4b-444a-a7e1-22fae04b9d5b'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Ma de thi 0501 Tin hoc TT lan 2 (2025-2026)

Hệ thống AI nào giúp máy tính có khả năng tạo ảnh từ mô tả văn bản?', '[{"key":"A","text":"ChatGPT."},{"key":"B","text":"Mubert."},{"key":"C","text":"Beatoven."},{"key":"D","text":"Midjourney."}]'::jsonb),
  ('384c4c40-e0ef-406d-a80a-4a2446ebe9c3'::uuid, '12-D', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Ma de thi 0501 Tin hoc TT lan 2 (2025-2026)

Trong một cuộc họp trực tuyến, bạn Sơn nhận ra rằng một số người tham gia đang bị gián đoạn bởi tiếng ồn từ môi trường xung quanh. Phương án nào sau đây là hành động phù hợp để gìn giữ tính nhân văn và tôn trọng người khác?', '[{"key":"A","text":"Gửi tin nhắn riêng đề nghị họ tắt mic trong lúc không phát biểu."},{"key":"B","text":"Gửi một email sau cuộc họp nhắc nhở về vấn đề này."},{"key":"C","text":"Phản ứng bằng cách nâng giọng lên để yêu cầu mọi người lắng nghe."},{"key":"D","text":"Gửi tin nhắn công khai nhắc nhở tất cả mọi người về vấn đề này."}]'::jsonb),
  ('1e31894f-226b-4a19-a5f2-9dd71875d1d8'::uuid, '12-F', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Ma de thi 0501 Tin hoc TT lan 2 (2025-2026)

Phát biểu nào bên dưới nêu đúng mục đích của đoạn mã CSS sau?
.container {
max-width: 600px;
margin: 0 auto;
text-align: center; }', '[{"key":"A","text":"Thiết lập thuộc tính cho một đoạn văn bản."},{"key":"B","text":"Thiết lập các thuộc tính cho phần tử container."},{"key":"C","text":"Tạo ra một bộ chọn lớp."},{"key":"D","text":"Tạo ra một bộ chọn định danh."}]'::jsonb),
  ('1dd9adf5-776c-48cb-ac80-3b26f03accf1'::uuid, '10-F', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Ma de thi 0501 Tin hoc TT lan 2 (2025-2026)

Chọn một trong hai ngôn ngữ Python hoặc C++ để xem xét đoạn chương trình sau:
Đoạn chương trình viết bằng ngôn ngữ Python
Đoạn chương trình viết bằng ngôn ngữ C++
import math
def Kiemtra(n):
if n <= 1:
return False
tong = 1
for i in range(2, int(math.sqrt(n)) + 1):
if n % i == 0:
tong += i
if i != n // i:
tong += n // i
return tong == n
n = int(input())
if Kiemtra(n):
print("YES")
else:
print("NO")
bool Kiemtra(int n) {
if (n <= 0) return false;
int tong = 0;
for (int i = 1; i < n; i++) {
if (n % i == 0) {
tong += i;
}
}
return tong == n;
}
int main() {
int n;
cin >> n;
if (Kiemtra(n))
cout << n << "YES";
else
cout << n << "NO";
return 0;
}
Khi nhập giá trị n = 28, chương trình sẽ in ra kết quả gì?', '[{"key":"A","text":"YES"},{"key":"B","text":"Tổng các ước của 28 là 54."},{"key":"C","text":"Chương trình bị lỗi."},{"key":"D","text":"NO"}]'::jsonb),
  ('c6a6a0f3-9080-4822-ae31-c8028121bb40'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Ma de thi 0501 Tin hoc TT lan 2 (2025-2026)

Phần tử nào dưới đây không sử dụng thẻ đóng để kết thúc khai báo?', '[{"key":"A","text":"<em>, <mark>, <table>."},{"key":"B","text":"<body>, <strong>, <mark>."},{"key":"C","text":"<img>, <meta>, <input>."},{"key":"D","text":"<img>, <strong>, <input>."}]'::jsonb),
  ('837303bc-027f-4210-afbe-3667e791f5cc'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chủ đề 12B - Đáp Án - NEO

Phát biểu nào sau đây đúng với chức năng của Access Point?', '[{"key":"A","text":"Cung cấp kết nối mạng Internet."},{"key":"B","text":"Kết nối các mạng LAN với nhau."},{"key":"C","text":"Xác định đường đi tối ưu cho gói tin trong mạng WAN."},{"key":"D","text":"Thiết lập mạng WLAN, cung cấp điểm truy cập không dây cho các thiết bị đầu cuối của người dùng."}]'::jsonb),
  ('f90e889e-0078-4979-a0d9-1667455f822b'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chủ đề 12B - Đáp Án - NEO

Trong mạng máy tính, chức năng chính của hub là gì?', '[{"key":"A","text":"Kết nối các thiết bị đầu cuối qua sóng WIFI."},{"key":"B","text":"Kết nối các máy tính trong cùng một mạng LAN trực tiếp thông qua cáp mạng."},{"key":"C","text":"Xác định đường đi tối ưu cho dữ liệu trong mạng Internet."},{"key":"D","text":"Kiểm tra và lọc lưu lượng mạng để tăng hiệu suất truyền dữ liệu."}]'::jsonb),
  ('db49a732-b50b-4c92-aa68-c13f814f7a7f'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chủ đề 12B - Đáp Án - NEO

Trong mạng máy tính, thiết bị nào có chức năng khuếch đại và truyền tín hiệu đi xa hơn?', '[{"key":"A","text":"Router."},{"key":"B","text":"Modem."},{"key":"C","text":"Repeater."},{"key":"D","text":"Hub."}]'::jsonb),
  ('3f1184b7-8f6b-4bbc-ae24-40e8e84ce32b'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chủ đề 12B - Đáp Án - NEO

Trong quá trình truyền dữ liệu trên Internet, một gói tin cần được chuyển đến đúng địa chỉ của thiết bị nhận. Giao thức nào dưới đây chịu trách nhiệm chính trong việc định tuyến và xác định địa chỉ của thiết bị nhận?', '[{"key":"A","text":"TCP."},{"key":"B","text":"IP."},{"key":"C","text":"HTTP."},{"key":"D","text":"SMTP."}]'::jsonb),
  ('fccf26e9-a954-407e-a280-d8ba8f69128d'::uuid, '12-B', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chủ đề 12B - Đáp Án - NEO

Sự khác biệt chính giữa mạng LAN và mạng WAN là điểm nào sau đây?', '[{"key":"A","text":"Loại cáp sử dụng."},{"key":"B","text":"Tốc độ truyền dữ liệu."},{"key":"C","text":"Số lượng thiết bị kết nối."},{"key":"D","text":"Phạm vi địa lý."}]'::jsonb),
  ('cbeb42a8-c020-4826-a9ea-4b18433d8d07'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chủ đề 12B - Đáp Án - NEO

Thiết bị nào được sử dụng để kết nối điện thoại thông minh với mạng máy tính?', '[{"key":"A","text":"Switch."},{"key":"B","text":"Router."},{"key":"C","text":"Modem."},{"key":"D","text":"Access Point."}]'::jsonb),
  ('00f20363-edce-41a9-a955-8d3a032c4bd6'::uuid, '12-B', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chủ đề 12B - Đáp Án - NEO

Ý nào dưới đây là mục đích chính của việc thiết lập một mạng LAN trong gia đình hoặc văn phòng?', '[{"key":"A","text":"Tăng tốc độ bộ xử lý của từng máy tính."},{"key":"B","text":"Chia sẻ tài nguyên và cho phép giao tiếp giữa các thiết bị."},{"key":"C","text":"Cải thiện khả năng làm mát cho các thiết bị."},{"key":"D","text":"Tạo ra một trang web cá nhân."}]'::jsonb),
  ('7a289531-3960-42dd-a981-43e1dd679933'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chủ đề 12B - Đáp Án - NEO

Thiết bị mạng nào sau đây dùng để kết nối các thiết bị (kể cả máy tính) với nhau theo mô hình mạng hình sao và đóng vai trò trung tâm?', '[{"key":"A","text":"Modem."},{"key":"B","text":"Access point."},{"key":"C","text":"Switch."},{"key":"D","text":"Firewall."}]'::jsonb),
  ('3b049290-71a2-48e3-a6b4-296ac0184740'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chủ đề 12B - Đáp Án - NEO

Một máy tính ở Hà Nội kết nối với một máy tính ở thành phố Hồ Chí Minh để có thể sao chép tệp và gửi thư điện tử.Theo em, được xếp vào loại mạng nào?', '[{"key":"A","text":"Mạng có dây"},{"key":"B","text":"Mạng WAN"},{"key":"C","text":"Mạng LAN"},{"key":"D","text":"Mạng không dây"}]'::jsonb),
  ('d1486faf-2ea6-4de8-a497-c2163a49070b'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chủ đề 12B - Đáp Án - NEO

Một bạn học sinh cần thiết lập máy tính của mình thành máy cung cấp dịch vụ in cho các máy tính của các bạn khác trong phòng máy. Thao tác bạn thực hiện bao gồm các lệnh sau: Kết nối máy in với máy tính\ Cấu hình chia sẻ máy in\ ….\ In thử từ máy tính khác trong mạng. Phương án nào sau đây là phù hợp nhất để điền vào bước 3?', '[{"key":"A","text":"Chia sẻ thư mục."},{"key":"B","text":"Kết nối với mạng."},{"key":"C","text":"Cài đặt phần mềm diệt virus."},{"key":"D","text":"Kết nối với Bluetooth."}]'::jsonb),
  ('80cbf413-2b85-4412-a907-ff6a41367ddf'::uuid, '12-D', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chủ đề 12B - Đáp Án - NEO

Tình huống nào sau đây KHÔNG ĐƯỢC coi là giao tiếp trên không gian mạng?', '[{"key":"A","text":"Nhận tệp tin từ một thư điện tử."},{"key":"B","text":"Gửi tin nhắn thông qua Facebook."},{"key":"C","text":"Chia sẻ tệp trong mạng LAN."},{"key":"D","text":"Gửi tin nhắn thông qua SMS."}]'::jsonb),
  ('af3526e9-8b5f-46d5-a7af-cba03b8e8a83'::uuid, '12-D', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chủ đề 12D - Đáp Án - NEO

Hành vi nào sau đây không nên làm khi giao tiếp trong không gian mạng?', '[{"key":"A","text":"Chia sẻ thông tin ngay khi vừa đọc được trên mạng xã hội."},{"key":"B","text":"Tham gia các hội nhóm để tự học, tự nghiên cứu các vấn đề mà mình yêu thích."},{"key":"C","text":"Tham gia lớp học trực tuyến về nội dung mà mình chưa hiểu rõ."},{"key":"D","text":"Chia sẻ các thông tin về sự thành công của thần tượng hay các nhân vật nổi tiếng."}]'::jsonb),
  ('ba7cdf82-5360-4457-a39a-49acacfaeca3'::uuid, '12-D', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chủ đề 12D - Đáp Án - NEO

Thói quen nào sau đây là ứng xử nhân văn trong không gian mạng?', '[{"key":"A","text":"Sử dụng ngôn ngữ phân biệt giới tính, tôn giáo."},{"key":"B","text":"Suy nghĩ kỹ trước khi đăng bất cứ điều gì lên mạng."},{"key":"C","text":"Không tôn trọng ý kiến của người khác."},{"key":"D","text":"Sử dụng ngôn từ và cách viết tùy hứng"}]'::jsonb),
  ('78b817e4-1f1e-40ab-a9da-3b464723314d'::uuid, '12-D', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chủ đề 12D - Đáp Án - NEO

Có một truyện ngắn, tác giả để trên website để mọi người có thể đọc. Hành vi nào sau đây là vi phạm bản quyền?', '[{"key":"A","text":"Gửi đường link qua email cho bạn vào đọc."},{"key":"B","text":"Tải về máy của mình để đọc."},{"key":"C","text":"Tải về và đăng lại trên trang Facebook của mình cho bạn bè cùng đọc."},{"key":"D","text":"Đăng tải đường link trên trang Facebook của mình cho mọi người tìm đọc."}]'::jsonb),
  ('4a1d91a1-738e-4e46-a290-9a3ec6049c3e'::uuid, '12-D', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chủ đề 12D - Đáp Án - NEO

Đối với hình thức giao tiếp trong không gian mạng, ưu điểm “thuận tiện” được hiểu như thế nào?', '[{"key":"A","text":"Giảm chi phí ăn ở, đi lại, hội họp trực tiếp."},{"key":"B","text":"Có thể thực hiện giao tiếp ở mọi lúc, mọi nơi miễn là có kết nối Internet."},{"key":"C","text":"Người giao tiếp có thể dễ dàng tạo các thông tin không chính xác về bản thân, giúp kết nối với nhiều người hơn."},{"key":"D","text":"Có nhiều phương tiện, công cụ giúp cho việc giao tiếp dễ dàng hơn."}]'::jsonb),
  ('781c1308-dc72-47d1-a3a3-8468df76ef67'::uuid, '12-D', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chủ đề 12D - Đáp Án - NEO

Hãy chọn nội dung thích hợp dưới đây để điền vào chỗ trống: “Việc ... thông tin cá nhân của người khác mà không có sự đồng ý của họ là vi phạm quyền riêng tư và không phản ánh tính nhân văn.”', '[{"key":"A","text":"bảo vệ."},{"key":"B","text":"chia sẻ."},{"key":"C","text":"giữ bí mật."},{"key":"D","text":"giấu."}]'::jsonb),
  ('a739e1d8-716b-41fc-a3b6-f8d6ab131c93'::uuid, '12-D', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chủ đề 12D - Đáp Án - NEO

Trong các tình huống sau, tình huống nào phù hợp với tính nhân văn khi giao tiếp trong không gian mạng', '[{"key":"A","text":"Do không hài lòng về việc trọng tài từ chối quả phạt đền của đội tuyển Việt Nam trong trận đấu với UAE, không ít người hâm mộ bóng đá Việt Nam đã tấn công trang cá nhân của ông bằng những lời miệt thị nặng nề."},{"key":"B","text":"Bạn G và các bạn rất thích học theo những trào lưu mới trên mạng xã hội, cập nhật các cách sử dụng từ ngữ mới đôi khi hơi khó hiểu và hướng dẫn lại cho các bạn trong lớp cùng học và sử dụng theo."},{"key":"C","text":"Bạn C thích sưu tầm những tin tức giật gân và chia sẻ công khai trên trang Facebook cá nhân, chia sẻ riêng cho các bạn trên nhiều nền tảng mạng xã hội."},{"key":"D","text":"Khi gửi thư điện tử A thường có thói quen viết đầy đủ thông tin người gửi, người nhận và chủ đề liên quan đến nội dung gửi"}]'::jsonb),
  ('292a9856-f563-4a8e-a701-9a7833c78e18'::uuid, '12-D', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Chủ đề 12D - Đáp Án - NEO

Ưu điểm nào sau đây không phải của giao tiếp qua không gian mạng?', '[{"key":"A","text":"Linh hoạt về thời gian và địa điểm."},{"key":"B","text":"Thông tin thiếu chính xác"},{"key":"C","text":"Hiểu rõ hơn về ngôn ngữ cơ thể của người khác."},{"key":"D","text":"Có thể đồng thời tham gia nhiều người."}]'::jsonb)
) AS v(id, topic_code, question_type, cognitive_level, track, content_md, options)
JOIN public.topics t ON t.code = v.topic_code
ON CONFLICT (id) DO NOTHING;

INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
SELECT v.question_id, v.correct_answer, v.explanation_md
FROM (VALUES
  ('6e99841a-302a-409e-aa2b-ecd945b47d6d'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Có thể trò chuyện, hội họp từ xa chỉ cần thiết bị kết nối Internet.'),
  ('4514c6fa-2d33-4e36-a7f3-e5f9d5dd71e6'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Góp ý với các bạn trêu chọc và thể hiện sự ủng hộ với người chia sẻ.'),
  ('7fff0ab4-e90b-4a7f-aefb-47d5a547b7ca'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: <title>'),
  ('da79500e-d08e-43e7-aecc-af2babb54e2c'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: href'),
  ('3fd23231-8ff7-42a9-abb4-7f13cbd84706'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: <ol><li>Văn</li><li>Toán</li><li>Lựa chọn 1</li><li> Lựa chọn 2 </li></ol>'),
  ('3010e795-aa07-4f65-acf6-41f80c1e94a7'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Vàng'),
  ('a8b03ecd-428e-4f80-a7b2-ae20894bb807'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: <input type = "file" value ="Gửi thông tin">'),
  ('4bb75c22-b288-4e0c-acc4-5a34f0bfd1b8'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: h3 {font-size: 30px; width: 500px;}'),
  ('75a5702f-ccce-4f0e-ac2c-9f95803c2d29'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Phát hiện, ngăn chặn và xử lí các mối đe dọa an ninh mạng.'),
  ('7acd804c-b43e-4a14-a523-eab70498dddd'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Quản lý tiến độ, ngân sách và tài nguyên của dự án công nghệ thông tin.'),
  ('cdeaa395-51e5-4a56-aad8-99afec7f56d4'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Nhập môn lập trình; Cơ sở dữ liệu; Mạng máy tính.'),
  ('f296c109-23ae-4320-a92f-58b429231048'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Kết nối các mạng khác nhau và định tuyến đường truyền giữa chúng.'),
  ('712e434e-82d1-4f2e-a70c-0ece444b2919'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Giao thức IP sử dụng địa chỉ MAC để phân chia dữ liệu thành các gói nhỏ.'),
  ('e15fa2cc-d3fd-448e-a42d-df1875d0dbe7'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Có khả năng tự học và thực hiện nhiều công việc giống như con người.'),
  ('f030c39f-68b8-4c04-abed-417a74e941ba'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Là nơi kết nối giữa các thiết bị trong mạng LAN.'),
  ('3a17d048-d3ff-46ee-a195-9246140d56b8'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Giúp kết nối với bạn bè, người thân một cách nhanh chóng.'),
  ('e1593e49-a33b-4f45-ada4-f16f72c4b347'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: h2 {width: 400px; text-align: center;}'),
  ('06156f4b-08ee-40ee-a5d2-dcd01d2268b1'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Thiếu tập trung, thiếu liên tục.'),
  ('42a4dd3d-2be4-40d3-a197-f926cec293c2'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Góp ý nhẹ nhàng và nhắc An nên tôn trọng công sức của người khác.'),
  ('c4e68211-7f1b-4963-a45f-8a0a586eaaa4'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Khả năng nhận thức.'),
  ('d90895ef-514e-41b5-a77d-4f69027ef9ff'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Phát tán phần mềm độc hại gây ảnh hưởng đến dữ liệu của người khác.'),
  ('85f1a0f8-7b63-41c7-a7ce-7a795e3d0348'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: <ul type="square">'),
  ('e182823b-4984-4eca-a9ac-591d212e1c5f'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: 2 switch 10 cổng.'),
  ('cc72ce17-141a-4156-ab1f-a9dc1407f48a'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: <table><tr><td>Tên</td><td>Nguyễn Văn A</td></tr></table>'),
  ('931498aa-d185-4ad3-a10e-1557eea6dae8'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Ứng dụng gợi ý video ngày càng chính xác nhờ phân tích thói quen xem của người dùng.'),
  ('8d8ee6f6-0aca-4010-addf-883e0ed4be3c'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: alt="Logo công ty"'),
  ('e0e07b92-34ae-4cec-a71d-7646e75c3731'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Bảo mật hệ thống thông tin.'),
  ('3bcf05d7-4b0a-405a-afab-2d3a086a0c46'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Các thuộc tính trong thẻ <style> nội bộ sẽ được ưu tiên áp dụng.'),
  ('b4c5b381-1edd-425d-a6f7-dda92e51d74a'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Phần mềm sử dụng học máy để phân tích hình ảnh y khoa và phát hiện dấu hiệu bệnh lý.'),
  ('3203440e-b2e1-4c68-aa47-04de890d0029'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Nhờ khả năng nhận dạng địa chỉ vật lý (MAC) giữa các thiết bị.'),
  ('a0240997-72c5-47de-a2c8-ced78d0a923c'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Nên sử dụng đường dẫn trực tiếp vì luôn đảm bảo có thể truy cập từ bất cứ đâu.'),
  ('b177ea84-6065-4933-ac8f-c73d28653678'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Bình luận tích cực, động viên người gặp khó khăn trên mạng xã hội.'),
  ('12d642e1-1ef0-4cd1-a172-a49ab85c9b06'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Thiết kế giao diện đồ họa cho website.'),
  ('351d6cfc-f5dc-4cc1-a754-6e1212e75c0c'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Đảm bảo dữ liệu được truyền chính xác, đúng thứ tự.'),
  ('307414a1-1565-45c6-af5f-aac0596531ed'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Chuyển đổi tín hiệu giữa dạng số và dạng tương tự khi truyền dữ liệu.'),
  ('9265e2b9-8e3f-40bf-a0bc-b4c19dba9bae'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Hiển thị dòng có nhãn Matkhau và ô password để người dùng nhập mật khẩu.'),
  ('6fb7b991-97d5-4f6a-ac4a-b3c509bcd0e8'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: AI có thể bị lợi dụng để đưa ra quyết định tấn công hoặc gây hại.'),
  ('8fd78afc-db57-41c4-a94d-bbffbcbddd76'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Hướng dẫn kết nối và sử dụng máy in đã được chia sẻ trong mạng.'),
  ('c05be500-f5ee-43b2-a41c-5b803ce43a71'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Kiểm tra tính chính xác của thông tin trong bài viết, ghi rõ có dùng AI.'),
  ('c8fdb175-8e11-44a6-a77b-07ac6f33447c'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Kiểm tra trạng thái kết nối Internet của Modem và khởi động lại.'),
  ('f3def3e4-84f4-4fbe-a00e-27a408f47e1f'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Gửi ảnh giấy tờ tùy thân và các thông tin cần thiết cho giao hàng để chatbot tự điền đơn nhanh hơn.'),
  ('a949517e-f4a5-4b1a-ae88-c7a52bd88df3'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Modem chuyển đổi tín hiệu từ nhà cung cấp dịch vụ thành tín hiệu số, Router chia sẻ kết nối đó tới nhiều thiết bị trong mạng nội bộ.'),
  ('6f4527aa-f262-4e06-aaf0-6b436ebaa36d'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Router Wi-Fi.'),
  ('d45e93c3-56c3-478a-ab28-c2152a7f1b46'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Khóa ngoại.'),
  ('3485bfe4-63a2-49e5-a56b-8eea0fa4e09e'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: 2'),
  ('a96a8935-8326-491e-ad27-790de9fe160b'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Youtube đề xuất video ngày càng phù hợp sau khi phân tích lịch sử xem của người dùng.'),
  ('0effd973-eea8-40a0-a4a1-739a746c3f61'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: 15'),
  ('2cca9643-b6fb-413e-a952-4cc5aef4fb31'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: 3 hàng, 2 cột.'),
  ('35655bb0-efaa-4960-a8a9-9f82054feb11'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Vì giao thức TCP đánh số thứ tự các gói tin và có cơ chế xác nhận dữ liệu.'),
  ('797515ac-bb53-45a0-ab56-b11afa798078'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: 9'),
  ('ed613037-530f-4990-ac3e-f9d66713d497'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: 17'),
  ('4b945c1b-2be9-433c-a172-27358b29a169'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: <link rel="stylesheet" href="fit.css">'),
  ('975e22e4-3ac6-4f98-af51-e815aeab1e4e'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: <style> </style>'),
  ('17858055-b21b-4b09-a082-91387ca76d5c'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: 172.16.5.'),
  ('414917bc-39f9-4632-a094-c2444b161c0d'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: AI yếu.'),
  ('f676313d-35d6-49a4-a98b-a32d65e9e527'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Router.'),
  ('042c0638-bb1e-42fc-a5c2-80cb79a785a5'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Tăng cường kỹ năng viết.'),
  ('737ef9a6-bf4b-444a-a7e1-22fae04b9d5b'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Midjourney.'),
  ('384c4c40-e0ef-406d-a80a-4a2446ebe9c3'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Gửi tin nhắn riêng đề nghị họ tắt mic trong lúc không phát biểu.'),
  ('1e31894f-226b-4a19-a5f2-9dd71875d1d8'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Tạo ra một bộ chọn lớp.'),
  ('1dd9adf5-776c-48cb-ac80-3b26f03accf1'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: YES'),
  ('c6a6a0f3-9080-4822-ae31-c8028121bb40'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: <img>, <meta>, <input>.'),
  ('837303bc-027f-4210-afbe-3667e791f5cc'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Thiết lập mạng WLAN, cung cấp điểm truy cập không dây cho các thiết bị đầu cuối của người dùng.'),
  ('f90e889e-0078-4979-a0d9-1667455f822b'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Kết nối các máy tính trong cùng một mạng LAN trực tiếp thông qua cáp mạng.'),
  ('db49a732-b50b-4c92-aa68-c13f814f7a7f'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Repeater.'),
  ('3f1184b7-8f6b-4bbc-ae24-40e8e84ce32b'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: IP.'),
  ('fccf26e9-a954-407e-a280-d8ba8f69128d'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Phạm vi địa lý.'),
  ('cbeb42a8-c020-4826-a9ea-4b18433d8d07'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Access Point.'),
  ('00f20363-edce-41a9-a955-8d3a032c4bd6'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Chia sẻ tài nguyên và cho phép giao tiếp giữa các thiết bị.'),
  ('7a289531-3960-42dd-a981-43e1dd679933'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Switch.'),
  ('3b049290-71a2-48e3-a6b4-296ac0184740'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Mạng WAN'),
  ('d1486faf-2ea6-4de8-a497-c2163a49070b'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Kết nối với mạng.'),
  ('80cbf413-2b85-4412-a907-ff6a41367ddf'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Gửi tin nhắn thông qua SMS.'),
  ('af3526e9-8b5f-46d5-a7af-cba03b8e8a83'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Chia sẻ thông tin ngay khi vừa đọc được trên mạng xã hội.'),
  ('ba7cdf82-5360-4457-a39a-49acacfaeca3'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Suy nghĩ kỹ trước khi đăng bất cứ điều gì lên mạng.'),
  ('78b817e4-1f1e-40ab-a9da-3b464723314d'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Tải về và đăng lại trên trang Facebook của mình cho bạn bè cùng đọc.'),
  ('4a1d91a1-738e-4e46-a290-9a3ec6049c3e'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Có thể thực hiện giao tiếp ở mọi lúc, mọi nơi miễn là có kết nối Internet.'),
  ('781c1308-dc72-47d1-a3a3-8468df76ef67'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: chia sẻ.'),
  ('a739e1d8-716b-41fc-a3b6-f8d6ab131c93'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Khi gửi thư điện tử A thường có thói quen viết đầy đủ thông tin người gửi, người nhận và chủ đề liên quan đến nội dung gửi'),
  ('292a9856-f563-4a8e-a701-9a7833c78e18'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Hiểu rõ hơn về ngôn ngữ cơ thể của người khác.')
) AS v(question_id, correct_answer, explanation_md)
JOIN public.questions q ON q.id = v.question_id
ON CONFLICT (question_id) DO NOTHING;

-- Batch 14 (80 câu)
INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
SELECT v.id, t.id, NULL, v.question_type, v.cognitive_level, v.track, v.content_md, v.options, false, true, false
FROM (VALUES
  ('0f0621ca-b835-4246-a591-412af177fef2'::uuid, '12-F', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** GV TÀI LIỆU TIN 12 HK2

Ý nghĩa của bộ chọn E + F là gì?', '[{"key":"A","text":"Quan hệ anh em liền kề. Áp dụng cho các phần tử F là phần tử liền kề ngay sau E, E và F phải có cùng phần tử cha."},{"key":"B","text":"Quan hệ anh em. Áp dụng cho các phần tử F là phần tử đứng sau, không cần liên tục với E, E và F phải có cùng phần tử cha."},{"key":"C","text":"Quan hệ cha con trực tiếp. Áp dụng cho các phần tử F với điều kiện F là phần tử con/cháu của E, tức là E phải ở phía trên F trong cây HTML."},{"key":"D","text":"Quan hệ con cháu. Áp dụng cho các phần tử F với điều kiện F là phần tử con của E."}]'::jsonb),
  ('12b622a9-9d97-43da-a4ea-f04c542bed17'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** GV TÀI LIỆU TIN 12 HK2

Hệ màu nào sau đây được HTML và CSS hỗ trợ?', '[{"key":"A","text":"RYB."},{"key":"B","text":"HSB."},{"key":"C","text":"HSL."},{"key":"D","text":"CMYK."}]'::jsonb),
  ('037ee569-a368-4522-a245-84acb006be34'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Nhóm 1-SP tập huấn CHTN TN THPT 2025

Công việc nào sau đây gây khó khăn cho AI trong quá trình xử lí?', '[{"key":"A","text":"Nhận diện biển số xe."},{"key":"B","text":"Dự báo thời tiết."},{"key":"C","text":"Xử lý ngôn ngữ tự nhiên."},{"key":"D","text":"Nhận diện chính xác cảm xúc của con người."}]'::jsonb),
  ('4f77fb82-dd77-4d98-af29-a7f5e9781cea'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Nhóm 1-SP tập huấn CHTN TN THPT 2025

:
Cặp thẻ nào sau đây được dùng để tạo bảng trong thiết kế trang Web.', '[{"key":"A","text":"<table>…</table>"},{"key":"B","text":"<ol>…</ol>"},{"key":"C","text":"<tr>…</tr>"},{"key":"D","text":"<ul>…</ul>"}]'::jsonb),
  ('b8c0c85f-bb60-49af-a5ce-0e050308c327'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** ĐỀ THAM KHẢO THI TN THPT 2025 MÔN TIN NHOM 1

2.13_1_1_2 (I.5) Phương án nào sau đây chỉ ra chức năng chính của Modem?', '[{"key":"A","text":"Chuyển đổi tín hiệu số trong mạng LAN thành tín hiệu analog và ngược lại"},{"key":"B","text":"Phân phối tín hiệu Internet đến các thiết bị trong mạng LAN"},{"key":"C","text":"Thiết lập một mạng Wi-Fi cho các thiết bị kết nối không dây"},{"key":"D","text":"Chuyển đổi tín hiệu giữa các thiết bị trong mạng LAN không phân biệt có dây và không dây"}]'::jsonb),
  ('4894d7ef-51ee-49ec-a7ce-f942e2a7a0f2'::uuid, '12-D', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** ĐỀ THAM KHẢO THI TN THPT 2025 MÔN TIN NHOM 1

4.20_1_2_2. (I.19) Khi giao tiếp trong không gian mạng, nên tránh hành vi nào sau đây?', '[{"key":"A","text":"Chia sẻ thông tin về các tấm gương người tốt, việc tốt."},{"key":"B","text":"Nói xấu hoặc đe dọa người khác trên mạng xã hội."},{"key":"C","text":"Gửi các thông tin thời sự chính thống cho bạn bè qua Zalo."},{"key":"D","text":"Mặc quần áo lịch sự khi trò chuyện qua video."}]'::jsonb),
  ('db8765b1-1477-488f-a0e3-abd89e1c93e1'::uuid, '12-D', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** ĐỀ THAM KHẢO THI TN THPT 2025 MÔN TIN NHOM 1

4.20_2_2_2. (I.20) Hành vi nào sau đây bị xem là vi phạm bản quyền âm nhạc trong môi trường số?', '[{"key":"A","text":"Xem video trên Tiktok, Shorts (Google), Reels (Facebook)."},{"key":"B","text":"Tải video về cắt, sử dụng mà chưa có sự cho phép của tác giả."},{"key":"C","text":"Chia sẻ video của tác giả trên Youtube lên Facebook."},{"key":"D","text":"Gửi link video Youtube cho bạn bè qua Zalo."}]'::jsonb),
  ('86059c05-572d-41bd-a220-98402371bf34'::uuid, '12-G', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** ĐỀ THAM KHẢO THI TN THPT 2025 MÔN TIN NHOM 1

5.43_1_2_2: Các tài khoản ngân hàng bị các hacker tấn công xâm nhập vào hệ thống của người dùng. Để khắc phục sự cố này là trách nhiệm của người làm nghề nào dưới đây?', '[{"key":"A","text":"Quản trị và bảo trì hệ thống."},{"key":"B","text":"Sử chữa và bảo trì máy tính."},{"key":"C","text":"Quản trị mạng máy tính."},{"key":"D","text":"Bảo mật hệ thống thông tin."}]'::jsonb),
  ('d8280035-8714-45cc-a75c-2e9d8cf41c0e'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** 1 - AN GIANG - BẢN 1-TAN

Dựa vào chức năng thì AI được chia thành 2 loại nào sau đây?', '[{"key":"A","text":"Trí tuệ nhân tạo hẹp và Trí tuệ nhân tạo tổng quát."},{"key":"B","text":"Trí tuệ nhân tạo tổng quát và Trí tuệ nhân tạo mạnh."},{"key":"C","text":"Trí tuệ nhân tạo hẹp và Trí tuệ nhân tạo yếu."},{"key":"D","text":"Trí tuệ nhân tạo nhỏ và Trí tuệ nhân tạo lớn."}]'::jsonb),
  ('1b304b69-5271-43e2-aa44-811e497ad951'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** 1 - AN GIANG - BẢN 1-TAN

Lạm dụng AI trong hoạt động học tập gây ra hậu quả nào sau đây?', '[{"key":"A","text":"Hạn chế hoạt động trí tuệ."},{"key":"B","text":"Nâng cao kĩ năng máy tính."},{"key":"C","text":"Giảm thiểu thời gian học."},{"key":"D","text":"Kết quả học tập tiến bộ."}]'::jsonb),
  ('5c1694e6-a5b8-4897-a6b2-98d88e07f6fd'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** 1 - AN GIANG - BẢN 1-TAN

Phương án nào sau đây nói về chức năng của giao thức IP?', '[{"key":"A","text":"Thiết lập địa chỉ và dẫn đường các gói dữ liệu."},{"key":"B","text":"Chia dữ liệu thành các gói nhỏ."},{"key":"C","text":"Xác định địa chỉ MAC cho các thiết bị."},{"key":"D","text":"Kiểm tra lỗi trong truyền dữ liệu."}]'::jsonb),
  ('c5492584-2943-4e8f-a523-9d47ab28f147'::uuid, '12-D', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** 1 - AN GIANG - BẢN 1-TAN

Phát biểu nào sau đây là đúng về không gian mạng?', '[{"key":"A","text":"Môi trường được tạo ra nhờ các mạng máy tính."},{"key":"B","text":"Môi trường truyền thông không dây."},{"key":"C","text":"Môi trường giao tiếp thông qua điện thoại."},{"key":"D","text":"Môi trường chỉ dành cho việc chơi game."}]'::jsonb),
  ('0c8b9e17-5272-4492-a470-dbb63e83d653'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** 1 - AN GIANG - BẢN 1-TAN

Thiết lập CSS sử dụng kiểu căn hàng nào sau đây của thuộc tính text-align để căn đều nội dung cho các phần tử được chọn?', '[{"key":"A","text":"justify."},{"key":"B","text":"center."},{"key":"C","text":"right."},{"key":"D","text":"left."}]'::jsonb),
  ('a587de01-f8b6-47d1-a0fd-757bae1b5f2c'::uuid, '12-G', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** 1 - AN GIANG - BẢN 1-TAN

Nghề sửa chữa và bảo trì máy tính luôn có nhu cầu tuyển dụng cao vì lí do nào sau đây?', '[{"key":"A","text":"Công nghệ thông tin ngày càng phát triển, máy tính hiện diện ở hầu hết các gia đình, cơ quan, công sở."},{"key":"B","text":"Máy tính đắt đỏ hơn những loại mấy móc khác."},{"key":"C","text":"Nghề này đóng vai trò quan trọng hơn các nghề khác trong lĩnh vực công nghệ thông tin."},{"key":"D","text":"Máy tính thường xuyên gặp sự cố trong quá trình hoạt động."}]'::jsonb),
  ('8b0b9859-0fb8-46d3-a272-a785e5179cf9'::uuid, '12-B', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** 1 - AN GIANG - BẢN 1-TAN

Giờ thực hành các học sinh sau khi quan sát các thiết bị mạng trong phòng máy, một số học sinh đưa ra các ý kiến như sau.', '[{"key":"a","text":"Access Point có chức năng và cách hoạt động tương tự như Router nhưng được trang bị thêm khả năng truyền/nhận dữ liệu thông qua kết nối không dây."},{"key":"b","text":"Access Point là thiết bị được sử dụng để hỗ trợ kết nối mạng không dây."},{"key":"c","text":"Switch là bộ định tuyến được sử dụng để kết nối các mạng LAN với nhau, giữa mạng LAN và mạng Internet."},{"key":"d","text":"Modem được sử dụng để truy cập Internet thông qua nhà cung cấp dịch vụ Internet."}]'::jsonb),
  ('baeda0ce-1b38-4a0e-a3f1-0aa85aeda590'::uuid, '12-D', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** 2 - AN GIANG - BẢN 2-TAN

Hành vi nào sau đây là hành xử đúng mực trên không gian mạng?', '[{"key":"A","text":"Sử dụng ngôn ngữ lịch sự khi bình luận."},{"key":"B","text":"Xúc phạm người khác trên mạng xã hội."},{"key":"C","text":"Đăng tải tin giả để thu hút sự chú ý."},{"key":"D","text":"Công khai mật khẩu cho bạn bè."}]'::jsonb),
  ('387b28ba-2bf4-4d19-a00a-2b64d8a12216'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** 2 - AN GIANG - BẢN 2-TAN

Gốc của cấu trúc cây các phần tử HTML là phần tử nào sau đây?', '[{"key":"A","text":"<html>"},{"key":"B","text":"<body>"},{"key":"C","text":"<head>"},{"key":"D","text":"<style>"}]'::jsonb),
  ('619d0a6d-20cb-4464-a399-03139f0903bc'::uuid, '12-F', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** 2 - AN GIANG - BẢN 2-TAN

Phương án nào sau đây thể hiện sự khác biệt giữa danh sách có thứ tự (<ol>) và danh sách không thứ tự (<ul>)?', '[{"key":"A","text":"<ol> sử dụng số thứ tự, còn <ul> sử dụng kí hiệu đầu dòng."},{"key":"B","text":"<ol> sử dụng kí hiệu đầu dòng, còn <ul> sử dụng số."},{"key":"C","text":"<ol> và <ul> không có sự khác biệt."},{"key":"D","text":"<ul> chỉ hiển thị trong phần <head>."}]'::jsonb),
  ('674f5945-4990-435c-a810-110559e2022c'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** 2 - AN GIANG - BẢN 2-TAN

Trong HTML, để tạo một tiêu đề lớn nhất hiển thị nội dung "Đây là trang chủ", cần sử dụng lệnh nào sau đây?', '[{"key":"A","text":"<h1>Đây là trang chủ</h1>"},{"key":"B","text":"<h6>Đây là trang chủ</h6>"},{"key":"C","text":"<p>Đây là trang chủ</p>"},{"key":"D","text":"<title>Đây là trang chủ</title>"}]'::jsonb),
  ('5b0a1ece-5345-4b52-a7c0-c06708dc0ced'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** 2 - AN GIANG - BẢN 2-TAN

Để tạo một liên kết với văn bản hiển thị là "Tìm hiểu thêm" và dẫn đến "https://example.com". Cách viết nào sau đây đúng?', '[{"key":"A","text":"<a href=\"https://example.com\">Tìm hiểu thêm</a>"},{"key":"B","text":"<a>Tìm hiểu thêm</a href=\"https://example.com\">"},{"key":"C","text":"<link href=\"https://example.com\">Tìm hiểu thêm</link>"},{"key":"D","text":"<a src=\"https://example.com\">Tìm hiểu thêm</a>"}]'::jsonb),
  ('b2492e6c-1bc5-4593-ae88-e1850ed8dfc8'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** 2 - AN GIANG - BẢN 2-TAN

CSS viết tắt của từ tiếng Anh nào sau đây?', '[{"key":"A","text":"Cascading Style Sheets"},{"key":"B","text":"Cascading Script Sheets"},{"key":"C","text":"Color Style Sheets"},{"key":"D","text":"Cascading Style Systems"}]'::jsonb),
  ('d75ff0c5-9b3c-4420-a0a2-89a8e133c7b9'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** 2 - AN GIANG - BẢN 2-TAN

Trong cấu trúc CSS, xác định các thẻ HTML nào sẽ được áp dụng định dạng bằng phần nào sau đây?', '[{"key":"A","text":"Bộ chọn."},{"key":"B","text":"Thuộc tính."},{"key":"C","text":"Vùng mô tả."},{"key":"D","text":"Giá trị."}]'::jsonb),
  ('a78a9a87-adcf-4db6-a22f-3507a466d6f9'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** 2 - AN GIANG - BẢN 2-TAN

Đoạn mã nào sau đây là ví dụ về CSS với nhiều quy định trong vùng mô tả?', '[{"key":"A","text":"p {text-indent: 15px; color: blue;}"},{"key":"B","text":"h1 {color: red;}"},{"key":"C","text":"div {background: yellow;}"},{"key":"D","text":"a {font-size: 14px;}"}]'::jsonb),
  ('fab44803-daf2-4f8c-a751-15169038e5e7'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** 2 - AN GIANG - BẢN 2-TAN

Phương án nào sau đây dùng để hiển thị viền 1 phần tử với kích thước đường viền như sau: The top border = 10 pixels The bottom border = 5 pixels The left border = 20 pixels The right border = 1pixel?', '[{"key":"A","text":"border-width:10px 5px 20px 1px"},{"key":"B","text":"border-width:5px 20px 10px 1px"},{"key":"C","text":"border-width:10px 1px 5px 20px"},{"key":"D","text":"border-width:10px 20px 5px 1px"}]'::jsonb),
  ('4321116a-b165-4eb3-aa6a-774a12780ece'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** 2 - AN GIANG - BẢN 2-TAN

Muốn liên kết HTML với 1 file định nghĩa CSS ta dùng dòng lệnh nào sau đây?', '[{"key":"A","text":"<link rel=\"stylesheet\" type=\"text/css\" href=\"mystyle.css\">"},{"key":"B","text":"<stylesheet>mystyle.css</stylesheet>"},{"key":"C","text":"<style src=\"mystyle.css\">"},{"key":"D","text":"<link rel=\"stylesheet\" style src=\"style.css\" type=type=\"text/css\">"}]'::jsonb),
  ('5b967bec-17ac-439e-a5dd-6a9cfec2b3a3'::uuid, '12-G', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** 2 - AN GIANG - BẢN 2-TAN

Kĩ năng giao tiếp trong nghề sửa chữa và bảo trì máy tính đóng vai trò nào sau đây?', '[{"key":"A","text":"Để hiểu được các yêu cầu của khách hàng."},{"key":"B","text":"Không quan trọng vì công việc chủ yếu là làm việc với máy tính."},{"key":"C","text":"Chỉ cần trong quá trình đào tạo."},{"key":"D","text":"Để có thể tham gia các sự kiện xã hội."}]'::jsonb),
  ('b3c9e31f-91d2-45b0-ac1c-504551b360f8'::uuid, '12-G', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** 2 - AN GIANG - BẢN 2-TAN

Người làm nghề quản trị mạng có nhiệm vụ chính nào sau đây?', '[{"key":"A","text":"Quản lí và duy trì hệ thống mạng của máy tính."},{"key":"B","text":"Lập kế hoạch truyền thông cho tổ chức."},{"key":"C","text":"Phát triển các ứng dụng di động."},{"key":"D","text":"Thực hiện khảo sát về nhu cầu của khách hàng."}]'::jsonb),
  ('82e76177-93c4-4887-a13d-4fe432f5ae4d'::uuid, '12-G', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** 2 - AN GIANG - BẢN 2-TAN

Phương án nào sau đây là yếu tố dẫn đến sự gia tăng nhanh chóng của dữ liệu, khiến gia tăng nhu cầu về số lượng chuyên gia bảo mật hệ thống?', '[{"key":"A","text":"Chuyển đổi số trong các đơn vị và tổ chức."},{"key":"B","text":"Sự thất thoát dữ liệu do các cuộc tấn công mạng."},{"key":"C","text":"Sự giảm thiểu của các vấn đề bảo mật."},{"key":"D","text":"Sự hạn chế của dịch vụ đám mây an toàn."}]'::jsonb),
  ('f84cb71e-e21f-4c19-ad18-f72c84f4d029'::uuid, '12-F-ICT', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'ict'::public.topic_track, '> 📚 **Tài liệu ôn thi:** 2 - AN GIANG - BẢN 2-TAN

Khi xây dựng trang web theo chủ đề đã chọn, các yêu cầu sau là đúng hay sai?', '[{"key":"a","text":"Các bước chuẩn bị xây dựng trang web không cần phân tích và thiết kế chi tiết."},{"key":"b","text":"Trang web cần có bảng chọn trên thanh điều hướng để đi tới các trang con."},{"key":"c","text":"Sử dụng Google Sites để xây dựng các trang web là không bắt buộc."},{"key":"d","text":"Thuyết minh sản phẩm phải dưới dạng một bài giới thiệu ngắn gọn về mục đích và ý nghĩa của sản phẩm."}]'::jsonb),
  ('2bf124ac-6f4e-4b52-af0a-3f582bfbca72'::uuid, '12-D', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** 4 - BĂC GIANG

Hành vi nào dưới đây KHÔNG phù hợp với tính nhân văn khi giao tiếp trên không gian mạng?', '[{"key":"A","text":"Thể hiện sự không đồng tình, phê phán gay gắt về việc làm không đúng của một bạn cùng lớp trên facebook."},{"key":"B","text":"Thể hiện sự ủng hộ, đánh giá cao về sự việc tích cực, việc tốt, người tốt."},{"key":"C","text":"Kêu gọi sự ủng hộ giúp đỡ từ cộng đồng mạng đối với một bạn học sinh có hoàn cảnh khó khăn."},{"key":"D","text":"Chúc mừng sinh nhật bạn bè trên mạng xã hội."}]'::jsonb),
  ('b6700bec-e09b-43c4-a82d-88bc85cd1e55'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** 4 - BĂC GIANG

Các công cụ AI tạo sinh có thể tạo ra những hình ảnh, video, đoạn ghi âm giả mạo mà con người khó nhận biết là giả có thể gây ra nguy cơ gì?', '[{"key":"A","text":"Xuất hiện các hình thức lừa đảo qua không gian mạng."},{"key":"B","text":"Áp lực mất việc làm đối với con người."},{"key":"C","text":"Vi phạm quyền riêng tư."},{"key":"D","text":"Đe dọa an ninh hệ thống."}]'::jsonb),
  ('4d04637e-a2ea-4fb2-ad3b-0ad800033bb9'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** 4 - BĂC GIANG

Lĩnh vực nghiên cứu nào của AI có khả năng tạo ra văn bản, hình ảnh, âm thanh, … từ dữ liệu đã có và theo yêu cầu của người sử dụng?', '[{"key":"A","text":"AI tạo sinh."},{"key":"B","text":"Thị giác máy tính."},{"key":"C","text":"Học máy."},{"key":"D","text":"Xử lí ngôn ngữ tự nhiên."}]'::jsonb),
  ('ecf0e7f3-c6f5-49f8-abc7-98733b5ce356'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** 4 - BĂC GIANG

Phương án nào sau đây chỉ ra một trong những lĩnh vực của Trí tuệ nhân tạo?', '[{"key":"A","text":"Phát triển máy móc thông minh."},{"key":"B","text":"Cải thiện an ninh."},{"key":"C","text":"Làm cho con người thông minh hơn."},{"key":"D","text":"Nhằm mục đích khai thác dữ liệu."}]'::jsonb),
  ('b422deed-cddb-4a50-adf1-1f2e0021e8b6'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** 4 - BĂC GIANG

Phát biểu nào trong các phát biểu sau là đúng?', '[{"key":"A","text":"Mạng LAN là mạng kết nối các máy tính và thiết bị số trong một phạm vi nhỏ như tòa nhà, cơ quan, trường học, nhà riêng."},{"key":"B","text":"Mạng LAN cho phép các máy tính và các thiết bị khác truy cập và trao đổi thông tin trên toàn thế giới."},{"key":"C","text":"Mạng Internet là mạng kết nối các máy tính và thiết bị số trong một phạm vi nhỏ như tòa nhà, cơ quan, trường học, nhà riêng."},{"key":"D","text":"Không thể thực hiện kết nối mạng LAN và mạng Internet với nhau."}]'::jsonb),
  ('c9154c37-cd41-45b6-a2db-be6878dff0bd'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** 4 - BĂC GIANG

Cho địa chỉ IP dưới dạng nhị phân 10100000 10000000 10000001 01100000. Địa chỉ IP dưới dạng thập phân của nó là:', '[{"key":"A","text":"160.128.129.96"},{"key":"B","text":"160.127.128.90"},{"key":"C","text":"160.128.127.96"},{"key":"D","text":"16.127.128.96"}]'::jsonb),
  ('35d306ff-9e58-4525-aa1f-94b09fb63387'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** 4 - BĂC GIANG

Phần tử HTML nào cho phép nhúng một trang web vào trang web hiện tại?', '[{"key":"A","text":"iframe."},{"key":"B","text":"include."},{"key":"C","text":"embeb."},{"key":"D","text":"form."}]'::jsonb),
  ('f30329ad-5037-41b0-a0d9-e73a4e477afd'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** 4 - BĂC GIANG

Trong ngôn ngữ HTML, phát biểu nào sau đây là đúng?', '[{"key":"A","text":"Các phần tử hiển thị nội dung được đặt trong phần tử body."},{"key":"B","text":"Phải sử dụng đấu Tab để viết các phần tử theo đúng cấu trúc khối trong – ngoài."},{"key":"C","text":"Phần tử style không được đặ trong phần tử body."},{"key":"D","text":"Các phần tử title có thể đặt trong bất kỳ phần tử nào."}]'::jsonb),
  ('d43f0e7b-ce94-4d8e-a4dc-548aea2c8a35'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** 4 - BĂC GIANG

Trong một trang web HTML, một phần tử có thể có bao nhiêu id?', '[{"key":"A","text":"Chỉ 1."},{"key":"B","text":"Có thể mang 2 id cùng một lúc."},{"key":"C","text":"Có thể mang tối đa 3 id."},{"key":"D","text":"Không giới hạn."}]'::jsonb),
  ('543e677e-c0c0-4b24-ae39-e31e45e5e56c'::uuid, '12-A', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** 4 - BĂC GIANG

Năm 1997, máy tính Deep Blue của IBM đánh bại đại kiện tướng cờ vua Garry Kasparov. Đây là lần đầu tiên một chương trình đánh bại một nhà vô địch thế giới về cờ vua. Một số bạn học sinh đưa ra các ý kiến sau:', '[{"key":"a","text":"AI làm cho máy tính có khả năng thực hiện những công việc cần có trí tuệ như của con người ở một số công việc cụ thể."},{"key":"b","text":"Cách thức đánh cờ của con người và máy tính là giống nhau."},{"key":"c","text":"Máy tính có thể hiểu được tâm lý đối thủ là người chơi."},{"key":"d","text":"Khả năng tính toán của máy tính vượt qua người chơi."}]'::jsonb),
  ('0a8a3259-a35a-4de8-a886-138628294232'::uuid, '11-F', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** 4 - BĂC GIANG

Bạn Hằng thiết kế cơ sở dữ liệu quản lý thư viện gồm các bảng sau:
- SACH (Masach, Tensach, Tentacgia, NXB).
- NGUOIMUON (Mathe, Hoten, Diachi).
- MUONSACH (Sophieu, Mathe, Masach, Soluong, Ngaymuon, Ngaytra).
Bạn Hằng đưa ra một số ý kiến như sau:', '[{"key":"a","text":"Khoá chính của bảng SACH là: Masach."},{"key":"b","text":"Khoá ngoài của bảng NGUOIMUON là Mathe."},{"key":"c","text":"Để lấy được thông tin chi tiết về các cuốn sách được mượn và người mượn sách chỉ cần sử dụng bảng NGUOIMUON và bảng MUONSACH."},{"key":"d","text":"Câu lệnh SQL để lấy thông tin về các cuốn sách đã được mượn như sau:"}]'::jsonb),
  ('475146b1-0945-4fc6-a0f2-1e3595190a8a'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Đề 10

Trong các nhiệm vụ sau, đâu là thách thức lớn đối với trí tuệ nhân tạo (AI) do tính phức tạp và khó định lượng chính xác?', '[{"key":"A","text":"Nhận diện biển số xe."},{"key":"B","text":"Dự báo thời tiết."},{"key":"C","text":"Xử lý ngôn ngữ tự nhiên."},{"key":"D","text":"Nhận diện chính xác cảm xúc của con người."}]'::jsonb),
  ('7f9ce296-adaf-4a36-a01d-743a3900be5a'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Đề 10

Thiết bị nào dùng để kết nối mạng không dây cho các thiết bị trong một mạng cục bộ?', '[{"key":"A","text":"Switch"},{"key":"B","text":"Modem"},{"key":"C","text":"Access Point"},{"key":"D","text":"Router"}]'::jsonb),
  ('da2a0633-f540-45a7-a8c6-5359b7ec0880'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Đề 10

Những thẻ HTML nào sau đây được dùng để định nghĩa cấu trúc của bảng?', '[{"key":"A","text":"<table>, <tr> và <tt>"},{"key":"B","text":"<table>, <tr> và <td>"},{"key":"C","text":"<table>, <head> và <th>"},{"key":"D","text":"<body>, <td> và <tt>"}]'::jsonb),
  ('80991a61-7bf3-4cd7-a901-218bcc67ffee'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Đề 10

Trong các phát biểu sau, phát biểu nào sai?', '[{"key":"A","text":"Có hai loại URL chính là đường dẫn tuyệt đối và đường dẫn tương đối."},{"key":"B","text":"Đường dẫn tương đối không yêu cầu giao thức hay tên miền mà chỉ cần tên đường dẫn."},{"key":"C","text":"Các tệp có phần mở rộng .txt là các siêu văn bản."},{"key":"D","text":"Siêu văn bản là loại văn bản mà nội dung của nó không chỉ chứa văn bản mà còn có thể chứa nhiều dạng dữ liệu khác như âm thanh, hình ảnh,… và đặc biệt là chứa các siêu liên kết tới siêu văn bản khác."}]'::jsonb),
  ('0e9b8400-a37a-43fa-ac02-9fc60a5fae7c'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Đề 10

Lệnh HTML nào sau đây sẽ tạo liên kết đến trang “Báo điện tử VnExpress” khi người dùng nhấp vào từ “vnexpress”?', '[{"key":"A","text":"<h1 style=\"color:red\"><em> Tin học ứng dụng </em></h1>"},{"key":"B","text":"<p style=\"color:red\"><b> Tin học ứng dụng </b></p>"},{"key":"C","text":"<p style=\"color:red\"><strong> Tin học ứng dụng </strong></p>"},{"key":"D","text":"<h1 style=\"color:red\"><strong> Tin học ứng dụng </strong></h1>"}]'::jsonb),
  ('985af434-b31e-4734-a61b-eee9ea8d89e6'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Đề 10

Lệnh HTML nào sau đây hiển thị đúng công thức hóa học của nước (H₂O)?', '[{"key":"A","text":"<p>H<small>2</small >O</p>"},{"key":"B","text":"<p>H<down>2</down>O</p>"},{"key":"C","text":"<p>H<sup>2</sup>O</p>"},{"key":"D","text":"<p>H<sub>2</sub>O</p>"}]'::jsonb),
  ('37c71a51-a159-469f-a180-186f9952723e'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** Đề 10

Đoạn mã HTML nào sau đây để đưa tiêu đề “Định dạng văn bản” ra giữa trang?', '[{"key":"A","text":"<h1 style=\"text-align:center\">Định dạng văn bản</h1>"},{"key":"B","text":"<h1 style=\"text-position:center\">Định dạng văn bản</h1>"},{"key":"C","text":"<h1 style=\"vertical-align:center\">Định dạng văn bản</h1>"},{"key":"D","text":"<h1 style=\"text-decoration\">Định dạng văn bản</h1>"}]'::jsonb),
  ('8f9e228a-075e-49e9-a188-6b02f6d91182'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** 15 - VÕ HOÀNG GIANG

Phát biểu nào sau đây là một ví dụ điển hình của ứng dụng AI trong y tế?', '[{"key":"A","text":"Phân tích hình ảnh chụp MRI để phát hiện bệnh."},{"key":"B","text":"Tạo ra các bài thuốc truyền thống."},{"key":"C","text":"Điều khiển các thiết bị y tế qua internet."},{"key":"D","text":"Xây dựng các bảo mật máy tính."}]'::jsonb),
  ('23820951-626b-417f-a303-f7bb6c2f5c4b'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** 15 - VÕ HOÀNG GIANG

Loại trí tuệ nhân tạo nào sau đây chỉ có thể thực hiện một nhiệm vụ hoặc một tập hợp các nhiệm vụ cụ thể?', '[{"key":"A","text":"Trí tuệ nhân tạo tổng quát (AGI)."},{"key":"B","text":"Trí tuệ nhân tạo hẹp (Narrow AI)."},{"key":"C","text":"Trí tuệ nhân tạo nhân tạo (AGI)."},{"key":"D","text":"Trí tuệ nhân tạo sinh học (BAI)."}]'::jsonb),
  ('dbf1f044-767d-4851-ac39-1ebebc5a8799'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** 15 - VÕ HOÀNG GIANG

Trong ngôn ngữ HTML, thẻ nào sau đây được sử dụng để đánh dấu một đoạn văn bản có kích thước tiêu đề lớn nhất?', '[{"key":"A","text":"<h1>."},{"key":"B","text":"<title>."},{"key":"C","text":"<header>."},{"key":"D","text":"<h6>."}]'::jsonb),
  ('22cca176-7e0f-49a2-a947-0cf43f0307a1'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** 15 - VÕ HOÀNG GIANG

Trong ngôn ngữ HTML, để tạo một liên kết đến một trang web khác thì sử dụng thẻ nào sau đây?', '[{"key":"A","text":"<link>."},{"key":"B","text":"<href>."},{"key":"C","text":"<a>."},{"key":"D","text":"<url>."}]'::jsonb),
  ('f8a5a6ae-141a-43c7-a919-0541eafbd45f'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** 15 - VÕ HOÀNG GIANG

Trong ngôn ngữ HTML, để chỉ định nơi sẽ mở tài liệu của một liên kết đến một trang web trên cửa sổ mới thì sử dụng từ khóa gì trong thuộc tính target của thẻ <a>?', '[{"key":"A","text":"_blank."},{"key":"B","text":"_self."},{"key":"C","text":"_parent."},{"key":"D","text":"_top."}]'::jsonb),
  ('fb196c8c-cf81-4e49-ab9d-d59d416e4c72'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** 15 - VÕ HOÀNG GIANG

Trong ngôn ngữ HTML, thẻ <img> được sử dụng để chèn hình ảnh vào trang web. Hãy cho biết phương án nào sau đây là cấu trúc cơ bản của thẻ <img> ?', '[{"key":"A","text":"<img src= “đường_dẫn_đến_hình_ảnh” alt= “mô_tả_hình_ảnh” >."},{"key":"B","text":"<img src= “đường_dẫn_đến_hình_ảnh” alt= “mô_tả_hình_ảnh” width= “rộng” >."},{"key":"C","text":"<img src= “đường_dẫn_đến_hình_ảnh” alt= “mô_tả_hình_ảnh” height= “cao”>."},{"key":"D","text":"<img src= “đường_dẫn_đến_hình_ảnh” alt= “mô_tả_hình_ảnh” style= “thuộc tính”>."}]'::jsonb),
  ('158a3634-1362-41c1-a483-982b0ff16ce7'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** 15 - VÕ HOÀNG GIANG

Trong ngôn ngữ HTML, muốn áp dụng kiểu CSS để hình ảnh tự động thay đổi kích thước sao cho chiều rộng luôn bằng 100% chiều rộng của vùng chứa và chiều cao tự động điều chỉnh để giữ nguyên tỷ lệ khung hình, thì nên sử dụng thuộc tính CSS nào sau đây trong thẻ <img>?', '[{"key":"A","text":"style= “width: 100%; height: auto;”."},{"key":"B","text":"style= “width: auto; height: 100%;”."},{"key":"C","text":"style= “max-width: 100%; height: auto;”."},{"key":"D","text":"style= “max-width: auto; height: 100%;”"}]'::jsonb),
  ('ba69b65e-ef13-4959-ac7f-fa885c13de48'::uuid, '12-D', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** 15 - VÕ HOÀNG GIANG

Trong các tình huống dưới đây, theo em đâu là tình huống sử dụng giao tiếp trong không gian mạng?', '[{"key":"A","text":"Tham gia một lớp học trực tuyến qua Zoom."},{"key":"B","text":"Hẹn gặp bạn tại một quán cà phê internet."},{"key":"C","text":"Tham gia câu lạc bộ tin học tại trường."},{"key":"D","text":"Giao tiếp với một trợ lý ảo chatbot trên trang web tuyển sinh."}]'::jsonb),
  ('72db7960-f145-4312-a093-2eb3acaec109'::uuid, '12-D', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** 15 - VÕ HOÀNG GIANG

Phát biểu nào dưới đây minh hoạ cho việc vận dụng lợi ích của giao tiếp trong không gian mạng để tạo sự tiện lợi cho công việc hoặc cuộc sống ?', '[{"key":"A","text":"Giao tiếp trực tuyến giữa giáo viên và học sinh qua nền tảng Google Meet mang lại nhiều tiện ích trong việc tổ chức buổi học, thảo luận."},{"key":"B","text":"Khi xảy ra sự cố kĩ thuật về phần mềm, không ảnh hưởng đến giao tiếp trực tuyến."},{"key":"C","text":"Không lọt các thông tin riêng tư, nhạy cảm hay bị bởi kẻ xấu tấn công."},{"key":"D","text":"Đảm bảo tương tác trực tiếp giữa con người với con người, thông tin luôn được truyền tải đầy đủ nên hạn chế được hành vi lừa đảo."}]'::jsonb),
  ('36993a51-eb1c-4a4f-a11e-36f9b5b07ff6'::uuid, '12-G', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** 15 - VÕ HOÀNG GIANG

Phát biểu nào sau đây KHÔNG phải yếu tố dẫn đến nhu cầu cần có nhân lực của nghề bảo mật hệ thống thông tin?', '[{"key":"A","text":"Nguy cơ tấn công ngày càng phức tạp với những phương thức tấn công đa dạng."},{"key":"B","text":"Chuyển đổi số dẫn đến sự sự gia tăng nhanh chóng của dữ liệu."},{"key":"C","text":"Các cơ quan ngày càng chú trọng đến việc tuân thủ các quy định về an ninh thông tin."},{"key":"D","text":"Do quy định cơ quan, tổ chức cần có nhân lực bảo mật hệ thống thông tin."}]'::jsonb),
  ('5d23fd71-faa9-4cca-a9fc-62eaefb3cf06'::uuid, '12-G', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** 15 - VÕ HOÀNG GIANG

Một công ty kinh doanh trực tuyến, có hệ thống mạng để quản lí đơn hàng, thanh toán, thông tin sản phẩm và dữ liệu khách hàng. Thời gian gần đây, công ty đang gặp vấn đề về bảo mật và sự cố mạng kiến hệ thống không ổn định. Nếu là quản lý công ty, em sử dụng chuyên gia trong nhóm nghề nào trong ngành công nghệ thông tin?', '[{"key":"A","text":"Quản trị mạng, bảo mật và bảo trì hệ thống."},{"key":"B","text":"Quản trị và bảo trì hệ thống."},{"key":"C","text":"An toàn thông tin trên máy tính."},{"key":"D","text":"Sửa chữa và bảo trì máy tính."}]'::jsonb),
  ('93521cc8-e815-4ffc-a136-9fb84deef810'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** 15 - VÕ HOÀNG GIANG

Khi tìm hiểu về mạng máy tính thì ISP được hiểu là gì?', '[{"key":"A","text":"Nhà cung cấp dịch vụ truy cập Internet."},{"key":"B","text":"Chủ sở hữu của mạng Internet."},{"key":"C","text":"Là một giao thức truyền thông."},{"key":"D","text":"Thiết bị dùng để kết nối mạng."}]'::jsonb),
  ('b754afe7-0031-4b81-a75e-1587f6b82fcf'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** 15 - VÕ HOÀNG GIANG

Trong những loại thiết bị truyền dẫn sau thiết bị nào có tốc độ truyền cao nhất:', '[{"key":"A","text":"Các loại cáp có tốc độ truyền dẫn như nhau."},{"key":"B","text":"Cáp xoắn đôi."},{"key":"C","text":"Cáp quang."},{"key":"D","text":"Cáp đồng trục."}]'::jsonb),
  ('582ef95a-2875-43fc-ab9c-845d12a727e0'::uuid, '12-B', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** 15 - VÕ HOÀNG GIANG

Để kết nối các thiết bị văn phòng của một công ty gồm nhiều thiết bị như máy tính, máy in, camera an ninh… ta thường dùng loại mạng nào sau đây?', '[{"key":"A","text":"LAN."},{"key":"B","text":"WAN."},{"key":"C","text":"Internet."},{"key":"D","text":"WLAN."}]'::jsonb),
  ('c4662064-bf42-480d-aa5c-56a06c1ccf4f'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** 15 - VÕ HOÀNG GIANG

Tại trường học ABC cần thiết kế mạng có dây để phục vụ học sinh và giáo viên, các thiết bị mạng tối thiểu nào sau đây cần được dùng đến.', '[{"key":"A","text":"Switch, cáp mạng."},{"key":"B","text":"Access point."},{"key":"C","text":"Router, Hub/Switch."},{"key":"D","text":"Hub, cáp mạng."}]'::jsonb),
  ('1b33ccf7-0f27-4e1d-a778-929f7e2d177e'::uuid, '11-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** 15 - VÕ HOÀNG GIANG

Một siêu thị có nhiều quầy bán hàng. Để quản lý bán hàng người ta có sử dụng phần mềm quản lý CSDL bán hàng. Mỗi quầy bán hàng đều có 1 máy tính để thu ngân khai thác CSDL để bán hàng và 1 máy tính ở phòng quản lí để lưu toàn bộ CSDL bán hàng. CSDL của siêu thị này là gì?', '[{"key":"A","text":"CSDL tập trung có kiến trúc khách – chủ (kiến trúc 2 tầng)."},{"key":"B","text":"CSDL tập trung có kiến trúc khách – chủ (kiến trúc 1 tầng)."},{"key":"C","text":"CSDL tập trung có kiến trúc khách – chủ (kiến trúc 3 tầng)."},{"key":"D","text":"CSDL phân tán có kiến trúc ngang hàng."}]'::jsonb),
  ('773eb2bb-d736-4594-afef-201f79164515'::uuid, '11-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** 15 - VÕ HOÀNG GIANG

CSDL tập trung phù hợp với những bài toán quản lí nào sau đây?', '[{"key":"A","text":"Quản lí bán hàng cửa hàng tạp hóa nhỏ."},{"key":"B","text":"Quản lí hoạt động của ngân hàng nhiều chi nhánh."},{"key":"C","text":"Quản lí sinh viên trường Đại học nhiều cơ sở."},{"key":"D","text":"Hệ thống tìm kiếm Google."}]'::jsonb),
  ('4021053c-513e-4812-a0af-9b8cbd8dcba3'::uuid, '11-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** 15 - VÕ HOÀNG GIANG

Để nâng cao công tác quản lý và cải thiện hiệu năng của CSDL của một tập đoàn toàn cầu chuyên lĩnh vực lưu trữ đám mây thì phương án sau đây là phù hợp nhất?', '[{"key":"A","text":"Sử dụng CSDL phân tán để tối ưu hóa tốc độ và phù hợp đặc trưng của công ty."},{"key":"B","text":"Sử dụng CSDL tập trung để tăng cường sự bảo mật và quản lý."},{"key":"C","text":"Sử dụng CSDL phân tán là phù hợp nhất vì tối ưu hóa chi phí."},{"key":"D","text":"Sử dụng CSDL tập trung vì tiết kiệm chi phí vận hành."}]'::jsonb),
  ('10c88ad8-9a5b-4b7c-aa06-b2b88643ccc2'::uuid, '11-F', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** 15 - VÕ HOÀNG GIANG

Trong giờ thực hành của lớp 11B, cô giao cho lớp thực hành với CSDL_BANHANG có các bảng được mô tả như sau:
Bảng HANG_HOA: MAHH (mã hàng hoá), TENHANG (tên hàng hoá), DONVI (đơn vị), DONGIA (đơn giá).
Bảng KHACH_HANG: MAKH (mã khách hàng), TENKHACHHANG (Tên khách hàng) SDT (số điện thoại), DIACHI (Địa chỉ).
Bảng BAN_HANG: MADH (mã đơn hàng), NGAYBAN (ngày bán), MAKH (mã khách hàng), MAHH (mã hàng hoá), SOLUONG (số lượng).
Có một số nhận xét về CSDL dưới đây:', '[{"key":"a","text":"Dựa vào trường MAHH trong bảng BAN_HANG ta biết được tên hàng hoá được bán."},{"key":"b","text":"Sử dụng trường MAKH làm khoá chính cho bảng KHACH_HANG là phù hợp."},{"key":"c","text":"Dữ liệu của trường MAKH trong bảng BAN_HANG không phải là dữ liệu tham chiếu đến trường MAKH trong bảng KHACH_HANG."},{"key":"d","text":"Để kết xuất được các thông tin: TENHANG, NGAYBAN, THANHTIEN ta phải sử dụng bảng BAN_HANG và bảng HANG_HOA."}]'::jsonb),
  ('6cba60a2-841b-4069-a1f4-e9b8236ccf53'::uuid, '11-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** On tap bai toan quan li va khai niem csdl

Điền vào chỗ chấm: “CSDL là một … có liên quan với nhau, được lưu trữ một cách có tổ chức trong hệ thống máy tính.”', '[{"key":"A","text":"cấu trúc"},{"key":"B","text":"tập hợp dữ liệu"},{"key":"C","text":"bảo mật và an toàn"},{"key":"D","text":"toàn vẹn dữ liệu"}]'::jsonb),
  ('2f4e41c7-5277-428d-a12e-82db4f147c28'::uuid, '11-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** On tap bai toan quan li va khai niem csdl

Một hệ quản trị CSDL không có chức năng nào trong các chức năng dưới đây?', '[{"key":"A","text":"Cung cấp môi trường tạo lập CSDL"},{"key":"B","text":"Cung cấp môi trường cập nhật và khai thác dữ liệu"},{"key":"C","text":"Cung cấp công cụ quản lí bộ nhớ"},{"key":"D","text":"Cung cấp công cụ kiểm soát, điều khiển truy cập vào CSDL."}]'::jsonb),
  ('f4c44519-9ba3-49f7-a7f4-bd6988d2619c'::uuid, '11-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** On tap bai toan quan li va khai niem csdl

Ngôn ngữ CSDL được sử dụng phổ biến hiện nay là:', '[{"key":"A","text":"SQL"},{"key":"B","text":"Access"},{"key":"C","text":"Foxpro"},{"key":"D","text":"Java"}]'::jsonb),
  ('ef37221b-0f27-4d5b-a24d-d3369fecb734'::uuid, '11-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** On tap bai toan quan li va khai niem csdl

Những nhiệm vụ nào dưới đây không thuộc nhiệm vụ của công cụ kiểm soát, điều khiển truy cập vào CSDL?', '[{"key":"A","text":"Duy trì tính nhất quán của CSDL"},{"key":"B","text":"Cập nhật (thêm, sửa, xóa dữ liệu)"},{"key":"C","text":"Khôi phục CSDL khi có sự cố"},{"key":"D","text":"Phát hiện và ngăn chặn sự truy cập không được phép"}]'::jsonb),
  ('ab5c34d0-23cb-4b58-a83b-062d7e32749f'::uuid, '11-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** On tap bai toan quan li va khai niem csdl

Người nào có vai trò quan trọng trong vấn đề phân quyền hạn truy cập sử dụng CSDL?', '[{"key":"A","text":"Người lập trình"},{"key":"B","text":"Người dùng"},{"key":"C","text":"Người quản trị"},{"key":"D","text":"Người quản trị CSDL"}]'::jsonb),
  ('411674b8-95e9-4a2c-a8b0-a75ecbb709f2'::uuid, '11-F', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** On tap bai toan quan li va khai niem csdl

Hãy nêu các ưu điểm khi sử dụng CSDL trên máy tính:', '[{"key":"A","text":"Gọn, thời sự (Cập nhật đầy đủ, kịp thời...)"},{"key":"B","text":"Gọn, nhanh chóng"},{"key":"C","text":"Gọn, thời sự, nhanh chóng, nhiều nguời có thể sử dụng chung CSDL"},{"key":"D","text":"Gọn, thời sự, nhanh chóng"}]'::jsonb),
  ('e5916435-305f-4df3-a5ee-7b8b75ebc2a2'::uuid, '11-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** On tap bai toan quan li va khai niem csdl

Ngôn ngữ thao tác dữ liệu thật chất là:', '[{"key":"A","text":"Ngôn ngữ để người dùng diễn tả yêu cầu cập nhật hay khai thác thông tin"},{"key":"B","text":"Ngôn ngữ để người dùng diễn tả yêu cầu cập nhật thông tin"},{"key":"C","text":"Ngôn ngữ SQL"},{"key":"D","text":"Ngôn ngữ bậc cao"}]'::jsonb),
  ('ad4a1bf6-66eb-4902-a563-f87d9cecc59c'::uuid, '11-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** On tap bai toan quan li va khai niem csdl

Người sử dụng có thể truy nhập:', '[{"key":"A","text":"Hạn chế"},{"key":"B","text":"Một phần cơ sở dữ liệu"},{"key":"C","text":"Toàn bộ cơ sở dữ liệu"},{"key":"D","text":"Phụ thuộc vào quyền truy nhập"}]'::jsonb),
  ('aa4ce25c-f67e-4b9a-a8d2-6928e01a96ae'::uuid, '11-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** On tap bai toan quan li va khai niem csdl

Cơ sở dữ liệu của Facebook được tổ chức ở dạng hệ cơ sở dữ liệu nào?', '[{"key":"A","text":"Hệ CSDL phân tán"},{"key":"B","text":"Hệ CSDL khách - chủ"},{"key":"C","text":"Hệ CSDL trung tâm"},{"key":"D","text":"Hệ CSDL cá nhân"}]'::jsonb),
  ('f8169ef1-2b1e-412e-a9ac-807c464f57da'::uuid, '11-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** On tap bai toan quan li va khai niem csdl

“Một người dùng máy tính cá nhân để quản lí thu, chi của gia đình” thì chọn kiến trúc nào của hệ CSDL cho phù hợp?', '[{"key":"A","text":"Tập trung"},{"key":"B","text":"Phân tán"},{"key":"C","text":"Vừa tập trung vừa phân tán"},{"key":"D","text":"Kiểu kiến trúc nhiều tầng"}]'::jsonb),
  ('ba2cfb06-505d-4b7d-ade9-505bdfc74077'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** DE TN - THPT CHAU THANH 2

Cho các thiết bị sau (1) robot hút bụi hiện đại, (2) máy in hóa đơn tính tiền ở siêu thị, (3) máy tìm kiếm thông tin trên Internet, (4) cửa ra vào tự động ở siêu thị, (5) máy in 3D tự động, (6) máy bay không người láy (drone). Phương án nào sau đây có sử dụng ứng dụng AI?', '[{"key":"A","text":"1,3,5."},{"key":"B","text":"1,3,6."},{"key":"C","text":"1,2,3."},{"key":"D","text":"4,5,6."}]'::jsonb),
  ('938532f5-6a80-4f23-af1e-c9cc59388bff'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** DE TN - THPT CHAU THANH 2

Ứng dụng điển hình của AI trong lĩnh vực điều khiển là?', '[{"key":"A","text":"Google Assitant, Siri"},{"key":"B","text":"Nhận dạng giọng nói, khuôn mặt"},{"key":"C","text":"Robot thông minh"},{"key":"D","text":"Hệ chuyên gia MYCIN"}]'::jsonb),
  ('4126a542-bf33-4637-a522-c925d37fb96e'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** DE TN - THPT CHAU THANH 2

Một phòng máy của nhà trường được kết nối mạng LAN giữa 01 máy giáo viên (GV) và các máy học sinh (HS). Phòng máy được cấp thêm một máy in có cổng giao tiếp với máy tính qua cổng USB. Sau đây là các công việc cần làm để máy HS có thể dùng chung máy in thông qua máy GV.
Kết nối và cài đặt máy in trên máy GV.
Tìm và cài đặt máy in trên mąng cho các máy HS.
Chia sẽ quyền truy cập máy in qua mąng từ máy GV.
Phương án nào sau đây nêu đúng thứ tự thực hiện các công việc trên?', '[{"key":"A","text":"1 🡺 2 🡺 3."},{"key":"B","text":"1 🡺 3 🡺 2."},{"key":"C","text":"3 🡺1 🡺 2."},{"key":"D","text":"3 🡺 2 🡺 1."}]'::jsonb),
  ('abf5300a-4bda-4944-a2a6-bd90a8085b94'::uuid, '12-B', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** DE TN - THPT CHAU THANH 2

Trong văn phòng của một doanh nghiệp gồm 50 thiết bị khác nhau bao gồm máy tính để bàn, máy in, server. Các nhân viên cần truyền tải một lượng rất lớn dữ liệu qua lại với nhau liên tục trong mạng. Thiết bị nào sau đây là phù hợp nhất để có thể kết nối các thiết bị qua mạng trong tình huống trên?', '[{"key":"A","text":"Switch."},{"key":"B","text":"Hub."},{"key":"C","text":"Router."},{"key":"D","text":"Modem."}]'::jsonb)
) AS v(id, topic_code, question_type, cognitive_level, track, content_md, options)
JOIN public.topics t ON t.code = v.topic_code
ON CONFLICT (id) DO NOTHING;

INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
SELECT v.question_id, v.correct_answer, v.explanation_md
FROM (VALUES
  ('0f0621ca-b835-4246-a591-412af177fef2'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Quan hệ anh em liền kề. Áp dụng cho các phần tử F là phần tử liền kề ngay sau E, E và F phải có cùng phần tử cha.'),
  ('12b622a9-9d97-43da-a4ea-f04c542bed17'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: HSL.'),
  ('037ee569-a368-4522-a245-84acb006be34'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Nhận diện chính xác cảm xúc của con người.'),
  ('4f77fb82-dd77-4d98-af29-a7f5e9781cea'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: <table>…</table>'),
  ('b8c0c85f-bb60-49af-a5ce-0e050308c327'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Chuyển đổi tín hiệu số trong mạng LAN thành tín hiệu analog và ngược lại'),
  ('4894d7ef-51ee-49ec-a7ce-f942e2a7a0f2'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Nói xấu hoặc đe dọa người khác trên mạng xã hội.'),
  ('db8765b1-1477-488f-a0e3-abd89e1c93e1'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Tải video về cắt, sử dụng mà chưa có sự cho phép của tác giả.'),
  ('86059c05-572d-41bd-a220-98402371bf34'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Bảo mật hệ thống thông tin.'),
  ('d8280035-8714-45cc-a75c-2e9d8cf41c0e'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Trí tuệ nhân tạo hẹp và Trí tuệ nhân tạo tổng quát.'),
  ('1b304b69-5271-43e2-aa44-811e497ad951'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Hạn chế hoạt động trí tuệ.'),
  ('5c1694e6-a5b8-4897-a6b2-98d88e07f6fd'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Thiết lập địa chỉ và dẫn đường các gói dữ liệu.'),
  ('c5492584-2943-4e8f-a523-9d47ab28f147'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Môi trường được tạo ra nhờ các mạng máy tính.'),
  ('0c8b9e17-5272-4492-a470-dbb63e83d653'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: justify.'),
  ('a587de01-f8b6-47d1-a0fd-757bae1b5f2c'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Công nghệ thông tin ngày càng phát triển, máy tính hiện diện ở hầu hết các gia đình, cơ quan, công sở.'),
  ('8b0b9859-0fb8-46d3-a272-a785e5179cf9'::uuid, '{"a":false,"b":true,"c":false,"d":true}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Sai; b) Đúng; c) Sai; d) Đúng.'),
  ('baeda0ce-1b38-4a0e-a3f1-0aa85aeda590'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Sử dụng ngôn ngữ lịch sự khi bình luận.'),
  ('387b28ba-2bf4-4d19-a00a-2b64d8a12216'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: <html>'),
  ('619d0a6d-20cb-4464-a399-03139f0903bc'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: <ol> sử dụng số thứ tự, còn <ul> sử dụng kí hiệu đầu dòng.'),
  ('674f5945-4990-435c-a810-110559e2022c'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: <h1>Đây là trang chủ</h1>'),
  ('5b0a1ece-5345-4b52-a7c0-c06708dc0ced'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: <a href="https://example.com">Tìm hiểu thêm</a>'),
  ('b2492e6c-1bc5-4593-ae88-e1850ed8dfc8'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Cascading Style Sheets'),
  ('d75ff0c5-9b3c-4420-a0a2-89a8e133c7b9'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Bộ chọn.'),
  ('a78a9a87-adcf-4db6-a22f-3507a466d6f9'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: p {text-indent: 15px; color: blue;}'),
  ('fab44803-daf2-4f8c-a751-15169038e5e7'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: border-width:10px 5px 20px 1px'),
  ('4321116a-b165-4eb3-aa6a-774a12780ece'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: <link rel="stylesheet" type="text/css" href="mystyle.css">'),
  ('5b967bec-17ac-439e-a5dd-6a9cfec2b3a3'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Để hiểu được các yêu cầu của khách hàng.'),
  ('b3c9e31f-91d2-45b0-ac1c-504551b360f8'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Quản lí và duy trì hệ thống mạng của máy tính.'),
  ('82e76177-93c4-4887-a13d-4fe432f5ae4d'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Chuyển đổi số trong các đơn vị và tổ chức.'),
  ('f84cb71e-e21f-4c19-ad18-f72c84f4d029'::uuid, '{"a":false,"b":true,"c":true,"d":true}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Sai; b) Đúng; c) Đúng; d) Đúng.'),
  ('2bf124ac-6f4e-4b52-af0a-3f582bfbca72'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Thể hiện sự không đồng tình, phê phán gay gắt về việc làm không đúng của một bạn cùng lớp trên facebook.'),
  ('b6700bec-e09b-43c4-a82d-88bc85cd1e55'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Xuất hiện các hình thức lừa đảo qua không gian mạng.'),
  ('4d04637e-a2ea-4fb2-ad3b-0ad800033bb9'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: AI tạo sinh.'),
  ('ecf0e7f3-c6f5-49f8-abc7-98733b5ce356'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Phát triển máy móc thông minh.'),
  ('b422deed-cddb-4a50-adf1-1f2e0021e8b6'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Mạng LAN là mạng kết nối các máy tính và thiết bị số trong một phạm vi nhỏ như tòa nhà, cơ quan, trường học, nhà riêng.'),
  ('c9154c37-cd41-45b6-a2db-be6878dff0bd'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: 160.128.129.96'),
  ('35d306ff-9e58-4525-aa1f-94b09fb63387'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: iframe.'),
  ('f30329ad-5037-41b0-a0d9-e73a4e477afd'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Các phần tử hiển thị nội dung được đặt trong phần tử body.'),
  ('d43f0e7b-ce94-4d8e-a4dc-548aea2c8a35'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Chỉ 1.'),
  ('543e677e-c0c0-4b24-ae39-e31e45e5e56c'::uuid, '{"a":true,"b":false,"c":false,"d":true}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Đúng; b) Sai; c) Sai; d) Đúng.'),
  ('0a8a3259-a35a-4de8-a886-138628294232'::uuid, '{"a":true,"b":false,"c":false,"d":true}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Đúng; b) Sai; c) Sai; d) Đúng.'),
  ('475146b1-0945-4fc6-a0f2-1e3595190a8a'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Nhận diện chính xác cảm xúc của con người.'),
  ('7f9ce296-adaf-4a36-a01d-743a3900be5a'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Access Point'),
  ('da2a0633-f540-45a7-a8c6-5359b7ec0880'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: <table>, <tr> và <td>'),
  ('80991a61-7bf3-4cd7-a901-218bcc67ffee'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Các tệp có phần mở rộng .txt là các siêu văn bản.'),
  ('0e9b8400-a37a-43fa-ac02-9fc60a5fae7c'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: <h1 style="color:red"><strong> Tin học ứng dụng </strong></h1>'),
  ('985af434-b31e-4734-a61b-eee9ea8d89e6'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: <p>H<sub>2</sub>O</p>'),
  ('37c71a51-a159-469f-a180-186f9952723e'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: <h1 style="text-align:center">Định dạng văn bản</h1>'),
  ('8f9e228a-075e-49e9-a188-6b02f6d91182'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Phân tích hình ảnh chụp MRI để phát hiện bệnh.'),
  ('23820951-626b-417f-a303-f7bb6c2f5c4b'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Trí tuệ nhân tạo hẹp (Narrow AI).'),
  ('dbf1f044-767d-4851-ac39-1ebebc5a8799'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: <h1>.'),
  ('22cca176-7e0f-49a2-a947-0cf43f0307a1'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: <a>.'),
  ('f8a5a6ae-141a-43c7-a919-0541eafbd45f'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: _blank.'),
  ('fb196c8c-cf81-4e49-ab9d-d59d416e4c72'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: <img src= “đường_dẫn_đến_hình_ảnh” alt= “mô_tả_hình_ảnh” >.'),
  ('158a3634-1362-41c1-a483-982b0ff16ce7'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: style= “width: 100%; height: auto;”.'),
  ('ba69b65e-ef13-4959-ac7f-fa885c13de48'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Tham gia một lớp học trực tuyến qua Zoom.'),
  ('72db7960-f145-4312-a093-2eb3acaec109'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Giao tiếp trực tuyến giữa giáo viên và học sinh qua nền tảng Google Meet mang lại nhiều tiện ích trong việc tổ chức buổi học, thảo luận.'),
  ('36993a51-eb1c-4a4f-a11e-36f9b5b07ff6'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Do quy định cơ quan, tổ chức cần có nhân lực bảo mật hệ thống thông tin.'),
  ('5d23fd71-faa9-4cca-a9fc-62eaefb3cf06'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Quản trị mạng, bảo mật và bảo trì hệ thống.'),
  ('93521cc8-e815-4ffc-a136-9fb84deef810'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Nhà cung cấp dịch vụ truy cập Internet.'),
  ('b754afe7-0031-4b81-a75e-1587f6b82fcf'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Cáp quang.'),
  ('582ef95a-2875-43fc-ab9c-845d12a727e0'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: LAN.'),
  ('c4662064-bf42-480d-aa5c-56a06c1ccf4f'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Switch, cáp mạng.'),
  ('1b33ccf7-0f27-4e1d-a778-929f7e2d177e'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: CSDL tập trung có kiến trúc khách – chủ (kiến trúc 2 tầng).'),
  ('773eb2bb-d736-4594-afef-201f79164515'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Quản lí bán hàng cửa hàng tạp hóa nhỏ.'),
  ('4021053c-513e-4812-a0af-9b8cbd8dcba3'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Sử dụng CSDL phân tán để tối ưu hóa tốc độ và phù hợp đặc trưng của công ty.'),
  ('10c88ad8-9a5b-4b7c-aa06-b2b88643ccc2'::uuid, '{"a":true,"b":true,"c":false,"d":true}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Đúng; b) Đúng; c) Sai; d) Đúng.'),
  ('6cba60a2-841b-4069-a1f4-e9b8236ccf53'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: tập hợp dữ liệu'),
  ('2f4e41c7-5277-428d-a12e-82db4f147c28'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Cung cấp công cụ quản lí bộ nhớ'),
  ('f4c44519-9ba3-49f7-a7f4-bd6988d2619c'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: SQL'),
  ('ef37221b-0f27-4d5b-a24d-d3369fecb734'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Cập nhật (thêm, sửa, xóa dữ liệu)'),
  ('ab5c34d0-23cb-4b58-a83b-062d7e32749f'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Người quản trị CSDL'),
  ('411674b8-95e9-4a2c-a8b0-a75ecbb709f2'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Gọn, thời sự, nhanh chóng, nhiều nguời có thể sử dụng chung CSDL'),
  ('e5916435-305f-4df3-a5ee-7b8b75ebc2a2'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Ngôn ngữ để người dùng diễn tả yêu cầu cập nhật hay khai thác thông tin'),
  ('ad4a1bf6-66eb-4902-a563-f87d9cecc59c'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Phụ thuộc vào quyền truy nhập'),
  ('aa4ce25c-f67e-4b9a-a8d2-6928e01a96ae'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Hệ CSDL phân tán'),
  ('f8169ef1-2b1e-412e-a9ac-807c464f57da'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Tập trung'),
  ('ba2cfb06-505d-4b7d-ade9-505bdfc74077'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: 1,3,6.'),
  ('938532f5-6a80-4f23-af1e-c9cc59388bff'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Robot thông minh'),
  ('4126a542-bf33-4637-a522-c925d37fb96e'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: 1 🡺 3 🡺 2.'),
  ('abf5300a-4bda-4944-a2a6-bd90a8085b94'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Switch.')
) AS v(question_id, correct_answer, explanation_md)
JOIN public.questions q ON q.id = v.question_id
ON CONFLICT (question_id) DO NOTHING;

-- Batch 15 (67 câu)
INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
SELECT v.id, t.id, NULL, v.question_type, v.cognitive_level, v.track, v.content_md, v.options, false, true, false
FROM (VALUES
  ('c0eb41c2-bc77-4e9a-a60f-46c1aa350566'::uuid, '12-B', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** DE TN - THPT CHAU THANH 2

Khi lựa chọn Wireless Access Point (WAP) cho một quán cà phê, điều nào sau đây là ưu điểm của nó?', '[{"key":"A","text":"WAP giúp mở rộng mạng không dây cho nhiều thiết bị di động cùng một lúc."},{"key":"B","text":"WAP chỉ có thể kết nối với một thiết bị duy nhất trong một thời gian."},{"key":"C","text":"WAP không cần thiết phải kết nối với mạng có dây để hoạt động."},{"key":"D","text":"WAP giúp tăng tốc độ internet cho các thiết bị đang sử dụng mạng có dây."}]'::jsonb),
  ('e0d426c9-36fb-4ecb-a28c-6bfc26787cf4'::uuid, '12-D', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** DE TN - THPT CHAU THANH 2

Phương án nào sau đây không phải là ưu điểm của không gian mạng?', '[{"key":"A","text":"Giúp mở rộng kết nối xã hội."},{"key":"B","text":"Hỗ trợ nhiều công cụ giao tiếp đa dạng."},{"key":"C","text":"Tiết kiệm thời gian và chi phí."},{"key":"D","text":"Không có sự cố kỹ thuật xảy ra."}]'::jsonb),
  ('86250043-4b84-4468-af2e-21e5bc4d51c3'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** DE TN - THPT CHAU THANH 2

Trong trang HTML, để định dạng tiêu đề ta dùng thẻ nào sau đây?', '[{"key":"A","text":"<h>….</h>"},{"key":"B","text":"<p>….</p>"},{"key":"C","text":"<br>"},{"key":"D","text":"<div>….</div>"}]'::jsonb),
  ('dbfed59a-8ac5-4c87-a298-5d41090c49e9'::uuid, '12-F', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** DE TN - THPT CHAU THANH 2

Phương án nào cho bên dưới mô tả đúng định dạng của văn bản được hiển thị khi thực hiện đọan mã HTML sau?
<head> <style>
h1{color: blue; font-size: 13px} h1{color: green; font-size: 14px}
</style> </head>
<body> <h1>Hôm nay có bão</h1> </body>', '[{"key":"A","text":"Chữ màu xanh dương, kích thước 14px."},{"key":"B","text":"Chữ màu xanh dương, kích thước 13px."},{"key":"C","text":"Chữ màu xanh lá, kích thước 14px."},{"key":"D","text":"Chữ màu xanh lá, kích thước l3px."}]'::jsonb),
  ('4827938b-553c-4734-a4bd-50dd6ef1a53d'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** DE TN - THPT CHAU THANH 2

Phương án nào sau đây chỉ ra đúng cặp thẻ HTML để hiển thị một danh sách học sinh trong lớp được đánh số thứ tự từ 10?', '[{"key":"A","text":"<ul type =”10”>…</ul>"},{"key":"B","text":"<ol start =”10” >…</ol>"},{"key":"C","text":"<ol type =”10”>…</ol>"},{"key":"D","text":"<ul start =”10”>…</ul>"}]'::jsonb),
  ('f19da85d-e1b2-4ca6-a9c4-44dd48803ced'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** DE TN - THPT CHAU THANH 2

Xét dòng lệnh sau trong một đọan mã HTML để tạo bảng:
<tr> <td> Họ tên </td> <td> Tuổi </td> </tr>
Phương án nào sau đây nêu đúng y nghĩa của dòng lệnh trên?', '[{"key":"A","text":"Tạo 1 hàng có 2 cột trong bảng."},{"key":"B","text":"Tạo 1 cột có 2 hàng trong bảng."},{"key":"C","text":"Tạo 2 hàng, mỗi hàng có 1 cột."},{"key":"D","text":"Tạo tiêu đề cho 2 cột của bảng."}]'::jsonb),
  ('af154410-454a-4da8-a299-2854f68baa8e'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** DE TN-THPT LAP VO 1

Những đặc trưng của AI là:', '[{"key":"A","text":"khả Lôgic"},{"key":"B","text":"khả năng sản xuất"},{"key":"C","text":"khả năng nhận thức"},{"key":"D","text":"khả năng trao đổi thông tin"}]'::jsonb),
  ('15b03ed6-5576-472e-aae7-5af3b82f4cd0'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** DE TN-THPT LAP VO 1

Hệ thống chẩn đoán y tế dựa trên AI có thể dựa vào tri thức về các triệu chứng bệnh lí để đưa ra chẩn đoán tình trạng sức khỏe của người bệnh, cần vận dụng khả năng của AI là:', '[{"key":"A","text":"Khả năng suy luận."},{"key":"B","text":"Khả năng học."},{"key":"C","text":"Khả năng hiểu ngôn ngữ"},{"key":"D","text":"Khả năng giải quyết vấn đề"}]'::jsonb),
  ('7ddfdea4-3eed-4a6a-a7ec-575b002cfa46'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** DE TN-THPT LAP VO 1

Trong sản xuất, bước nào sau đây không có ứng dụng Trí tuệ nhân tạo (AI)?', '[{"key":"A","text":"Dùng robot trong lắp ráp tự động các bộ phận của sản phẩm."},{"key":"B","text":"Sử dụng phần mềm quản lí để tính lương dựa trên số ngày công."},{"key":"C","text":"Sử dụng phần mềm có hỗ trợ sinh ra bản thiết kế từ mô tả ý tưởng."},{"key":"D","text":"Dùng robot đóng gói và xếp dỡ hàng hóa."}]'::jsonb),
  ('e723d29f-d4b5-45d6-a775-e7100ea79b72'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** DE TN-THPT LAP VO 1

AI thể hiện rõ nhất trong ứng dụng thực tế nào sau đây?', '[{"key":"A","text":"Điểm danh bằng vân tay."},{"key":"B","text":"Máy tính tiền tại quầy thanh toán của siêu thị."},{"key":"C","text":"Tìm kiếm bằng giọng nói trên Youtobe."},{"key":"D","text":"Phần mềm tính lương cho nhân viên của một công ty."}]'::jsonb),
  ('42fde7e1-a526-44d1-a132-36790e466a3c'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** DE TN-THPT LAP VO 1

Mạng WLAN còn được gọi là gì?', '[{"key":"A","text":"Mạng diện rộng"},{"key":"B","text":"Mạng cục bộ không dây"},{"key":"C","text":"Mạng LAN"},{"key":"D","text":"Mạng Internet"}]'::jsonb),
  ('7e7c1e97-c868-490a-aaa4-40123fba204e'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** DE TN-THPT LAP VO 1

Thiết bị nào sau đây có chức năng truyền tải dữ liệu giữa các thành phần trong mạng?', '[{"key":"A","text":"Cáp mạng."},{"key":"B","text":"Hub."},{"key":"C","text":"Switch."},{"key":"D","text":"Access Point."}]'::jsonb),
  ('f4e42a75-6737-449f-a12d-0af254d47a3a'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** DE TN-THPT LAP VO 1

Địa chỉ IP 11000000 10101000 11111111 00000111 dưới dạng thập phân?', '[{"key":"A","text":"193.168.255.7."},{"key":"B","text":"192.168.252.7."},{"key":"C","text":"192.168.255.5"},{"key":"D","text":"192.168.255.7."}]'::jsonb),
  ('08e3b5cb-c1a9-4e53-a4a4-d2732cfa0ce8'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** DE TN-THPT LAP VO 1

Bố mẹ có nhờ em đọc một hướng dẫn trên mạng xã hội và thực hiện theo quy trình sau trên điện thoại thông minh:
Bật Wi-fi trên điện thoại ⭢ Tìm và chọn mạng Wi-fi tương ứng với Access Point ⭢ Nhập mật khẩu (nếu có) ⭢ Nhấn chọn kết nối.
Em hãy giải thích cho bố mẹ biết quy trình trên thực hiện công việc gì sau đây:', '[{"key":"A","text":"Chia sẻ máy in qua mạng Wi-fi."},{"key":"B","text":"Kết nối điện thoại với một mạng Wi-fi."},{"key":"C","text":"Kết nối điện thoại với một thiết bị Bluetooth."},{"key":"D","text":"Chia sẻ thư mục và tệp thông qua mạng LAN."}]'::jsonb),
  ('ef2b0a04-ee58-4c89-a9ea-56e276367090'::uuid, '12-D', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** DE TN-THPT LAP VO 1

Điều nào sau đây không phải là một hành vi ứng xử nhân văn trên không gian mạng?', '[{"key":"A","text":"Chia sẻ thông tin chính xác và trung thực"},{"key":"B","text":"Phát tán tin đồn gây hại cho người khác"},{"key":"C","text":"Giúp đỡ người khác khi họ cần"},{"key":"D","text":"Phản đối những hành vi xấu trên mạng"}]'::jsonb),
  ('4c9a4d7b-e7c5-4115-a3c5-b487d163b69e'::uuid, '12-D', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** DE TN-THPT LAP VO 1

Phương án nào sau đây là một vấn đề tiềm ẩn của giao tiếp qua không gian mạng?', '[{"key":"A","text":"Lưu trữ thông tin dễ dàng"},{"key":"B","text":"Giảm rào cản giao tiếp ban đầu"},{"key":"C","text":"Kết nối với nhiều người hơn"},{"key":"D","text":"Nguy cơ nghiện Internet"}]'::jsonb),
  ('573976dd-5217-4b8f-a6c3-a7526c817ce7'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** DE TN-THPT LAP VO 1

Phần tử <title> nằm trong phần tử nào sau đây?', '[{"key":"A","text":"<! DOCTYPE html>"},{"key":"B","text":"<body>"},{"key":"C","text":"<p>"},{"key":"D","text":"<head>"}]'::jsonb),
  ('bed355e3-c3a4-47b5-ac29-c6834210b308'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** DE TN-THPT LAP VO 1

Thuộc tính của phần tử HTML KHÔNG có đặc điểm nào sau đây?', '[{"key":"A","text":"Nằm trong thẻ mở."},{"key":"B","text":"Mỗi phần tử bắt buộc phải có 1 thuộc tính."},{"key":"C","text":"Mỗi phần tử có thể có một hoặc nhiều thuộc tính."},{"key":"D","text":"Có phần tử không có thuộc tính nào."}]'::jsonb),
  ('123560e3-babb-4658-aba6-3f93746fa3e6'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** THPT LONG KHANH A DEMINHHOA TN2025

AI ngoài những lợi ích to lớn thì cũng có một số cảnh báo trong tương lai, chọn một cảnh báo.', '[{"key":"A","text":"Cơ hội việc làm cao và nhanh chống"},{"key":"B","text":"Rủi ro về an ninh, an toàn"},{"key":"C","text":"Hoàn toàn không còn lao động chân tay"},{"key":"D","text":"Ai cũng có khả năng sử dụng AI"}]'::jsonb),
  ('4b3d747a-ae9e-4db5-a264-6fa4f3aeea9e'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** THPT LONG KHANH A DEMINHHOA TN2025

Hệ chuyên gia MYCIN là một trong những ứng dụng của AI thuộc lĩnh vực nào?', '[{"key":"A","text":"Giáo dục"},{"key":"B","text":"Y học"},{"key":"C","text":"Nông nghiệp"},{"key":"D","text":"Du lịch"}]'::jsonb),
  ('9848e24d-2c83-409b-a895-6fa411b8af19'::uuid, '12-B', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** THPT LONG KHANH A DEMINHHOA TN2025

Phát biểu nào sau đây sai khi nói về việc kết nối PC (máy tính để bàn) với mạng Wi-Fi thông qua các thiết bị kết nối mạng', '[{"key":"A","text":"Cả máy tính để bàn lẫn máy tính xách tay đều có thể kết nối vào mạng Wi-Fi nếu được trang bị đầy đủ về phần cứng thiết bị"},{"key":"B","text":"Hiện nay, mọi Laptop và điện thoại thông minh đều được trang bị sẵn Card mạng (NIC) không dây để kết nối vào mạng Wi-Fi"},{"key":"C","text":"Hiện nay, các máy tính để bàn thông thường đều được trang bị sẵn Card mạng (NIC) không dây để kết nối vào mạng Wi-Fi"},{"key":"D","text":"Hiện nay, các máy tính để bàn cần được lắp thêm Card mạng không dây (NIC) thì mới kết nối được vào mạng Wi-Fi"}]'::jsonb),
  ('e611f025-3251-42c4-a4bd-81112918f569'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** THPT LONG KHANH A DEMINHHOA TN2025

. Chọn phát biểu sai trong các phát biểu dưới đây', '[{"key":"A","text":"Giao thức IP thực hiện thiết lập địa chỉ MAC cho các thiết bị tham gia mạng"},{"key":"B","text":"Giao thức TCP thực hiện cấp phát một số hiệu (cổng ứng dụng), số cổng này sẽ được gán vào gói dữ liệu"},{"key":"C","text":"Giao thức IP định tuyến để dữ liệu có thể đi từ thiết bị gửi đến thiết bị nhận"},{"key":"D","text":"Trong giao thức TCP dữ liệu được chia thành nhiều gói có độ dài xác định, các gói được đánh số thứ tự để nơi nhận có thể ráp lại"}]'::jsonb),
  ('c2546d59-5421-42ac-a818-255600dafc3d'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** THPT LONG KHANH A DEMINHHOA TN2025

Địa chỉ IP 11101001 10111100 01011010 11110011 dưới dạng thập phân là', '[{"key":"A","text":"233.188.90.243"},{"key":"B","text":"230.178.52.166."},{"key":"C","text":"233.90.188.243"},{"key":"D","text":"230.166.52.178"}]'::jsonb),
  ('e790f26c-55c2-413f-a906-be34ef420d85'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** THPT LONG KHANH A DEMINHHOA TN2025

Để kết nối các mạng ở các thành phố trong một quốc gia ta dùng', '[{"key":"A","text":"Switch"},{"key":"B","text":"Hub"},{"key":"C","text":"Router"},{"key":"D","text":"Wirless Access Point"}]'::jsonb),
  ('9e52b29c-d182-4ed2-a06f-91d40e9e3602'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** THPT LONG KHANH A DEMINHHOA TN2025

Thẻ nào sau đây có định dạng tiêu đề nhỏ hơn h2 và lớn hơn h4 trong một trang HTML?', '[{"key":"A","text":"h1"},{"key":"B","text":"h2"},{"key":"C","text":"h3"},{"key":"D","text":"h4"}]'::jsonb),
  ('4e54c8d5-8bf5-4e78-a120-24969715f9aa'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** THPT LONG KHANH A DEMINHHOA TN2025

Thẻ nào sau đây dùng để định dạng chữ in nghiêng cho nội dung văn bản?', '[{"key":"A","text":"<b> và <i>"},{"key":"B","text":"<em> và <strong>"},{"key":"C","text":"<em> và <i>"},{"key":"D","text":"<u> và <em>"}]'::jsonb),
  ('034a845c-487f-4884-a073-39bd764493b3'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** THPT LONG KHANH A DEMINHHOA TN2025

Phương án nào dưới đây thể hiện được cấu trúc của một trang web?', '[{"key":"A","text":"<head> và <body>"},{"key":"B","text":"<head> và <title>"},{"key":"C","text":"<body> và <p>"},{"key":"D","text":"<body> và <div>"}]'::jsonb),
  ('1977526d-4591-4aa4-a32b-b47187362f99'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** THPT TPSADEC DEMINHHOA TN2025

Các ứng dụng nào sau đây được phát triển nhờ thành tựu của Trí tuệ nhân tạo (AI)?', '[{"key":"A","text":"Quản lí hành chính Nhà nước thông qua hệ thống các phần mềm."},{"key":"B","text":"Trao đổi thông tin bằng sử dụng thư điện tử."},{"key":"C","text":"Xác thực mở khóa điện thoại bằng nhận diện khuôn mặt."},{"key":"D","text":"Quét mã vạch để tra cứu sản phẩm tồn kho."}]'::jsonb),
  ('8726f9d7-72e9-443e-ab16-4dbad3c16a70'::uuid, '12-A', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** THPT TPSADEC DEMINHHOA TN2025

Tình huống nào sau đây không có ứng dụng của AI trong các hoạt động thương mại điện tử?', '[{"key":"A","text":"Đề xuất các sản phẩm phù hợp dựa trên hành vi tiêu dùng của khách hàng."},{"key":"B","text":"Khách hàng xem được ảnh, video và thông số kĩ thuật của sản phẩm."},{"key":"C","text":"Khách hàng trò chuyện với chatbot tự động để tìm hiểu sản phẩm."},{"key":"D","text":"Tìm kiếm sản phẩm phù hợp dựa trên lịch sử tìm kiếm, sở thích của khách hàng."}]'::jsonb),
  ('9eb567c2-24fd-4114-a03f-89ecb1f319bc'::uuid, '12-A', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** THPT TPSADEC DEMINHHOA TN2025

Tình huống nào sau đây không là ứng dụng của Trí tuệ nhân tạo (AI) trong nhận dạng chữ viết tay, tiếng nói và khuôn mặt?', '[{"key":"A","text":"Mở khóa màn hình điện thoại bằng xác thực qua khuôn mặt được đưa vào trước camera của điện thoại."},{"key":"B","text":"Nhận diện khuôn mặt trong chấm công hoặc điểm danh."},{"key":"C","text":"Tìm kiếm các video, hình ảnh bằng giọng nói."},{"key":"D","text":"Thu âm lời thuyết minh thành một tệp âm thanh để lưu trên máy tính."}]'::jsonb),
  ('5029b39c-9307-48b4-a0cf-925b6dba20a8'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** THPT TPSADEC DEMINHHOA TN2025

Trong lĩnh vực y tế, Trí tuệ nhân tạo (AI) được ứng dụng trong công việc nào sau đây?', '[{"key":"A","text":"Quản lí hồ sơ bệnh nhân và lịch sử khám bệnh bằng phần mềm."},{"key":"B","text":"Bệnh nhân đặt lịch khám thông qua ứng dụng của bệnh viện."},{"key":"C","text":"Thu viện phí thông qua các ứng dụng như ví điện tử, thẻ tín dụng, quét mã vạch thanh toán."},{"key":"D","text":"Sử dụng robot thông minh hỗ trợ phẫu thuật nội soi."}]'::jsonb),
  ('fc0445b1-1473-46f7-a4da-69363df96b8e'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** THPT TPSADEC DEMINHHOA TN2025

Máy tính A và máy tính B đang được kết nối với nhau trong mạng LAN. Phòng làm việc chỉ có một máy in đang được kết nối trực tiếp vào máy tính A. Cách nào sau đây là đúng để thực hiện chia sẻ tài nguyên sao cho hai máy tính A và B có thể dùng chung máy in?', '[{"key":"A","text":"Thêm máy in đã chia sẻ trên máy tính B → Cài đặt driver máy in trên máy tính B."},{"key":"B","text":"Cài đặt driver máy in trên máy tính A → Cài đặt chế độ chia sẻ máy in trên máy tính A."},{"key":"C","text":"Cài đặt driver máy in trên máy tính A → Cài đặt driver máy in trên máy tính B → Thêm máy in đã chia sẻ trên máy tính B → Cài đặt chế độ chia sẻ máy in trên máy tính A."},{"key":"D","text":"Cài đặt driver máy in trên máy tính A → Cài đặt chế độ chia sẻ máy in trên máy tính A → Cài đặt driver máy in trên máy tính B → Thêm máy in đã chia sẻ trên máy tính B."}]'::jsonb),
  ('3a7fc6b6-c12a-4267-ab72-35fc9f393e37'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** THPT TPSADEC DEMINHHOA TN2025

Cho quy trình truy cập thư mục đã được chia sẻ trong mạng LAN bao gồm các bước sau:
Bước 1: Mở File Explorer.
Bước 2:
Bước 3: Nhấp vào tên máy tính chứa thư mục được chia sẻ.
Bước 4: Nhấp vào tên thư mục được chia sẻ.
Phương án nào sau đây phù hợp nhất để điền vào Bước 2?', '[{"key":"A","text":"Nhấp vào Desktop."},{"key":"B","text":"Nhấp vào Network."},{"key":"C","text":"Nhấp vào Documents."},{"key":"D","text":"Nhấp vào Pictures."}]'::jsonb),
  ('62b7a520-845d-4123-a591-ae37fb31fb6a'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** THPT TPSADEC DEMINHHOA TN2025

Thao tác nào sau đây cần thực hiện khi cần kết nối điện thoại thông minh với bộ thu phát Wi-Fi (Wi-Fi Access Point)?', '[{"key":"A","text":"Nhập mật khẩu Wi-Fi của Access Point."},{"key":"B","text":"Nhập địa chỉ IP của Access Point vào thanh địa chỉ."},{"key":"C","text":"Lựa chọn tìm kiếm thiết bị Bluetooth của Access Point."},{"key":"D","text":"Mở trình duyệt web."}]'::jsonb),
  ('5a8a2e7c-62a2-4386-a6c1-de2d68d8676b'::uuid, '12-D', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** THPT TPSADEC DEMINHHOA TN2025

Nhóm của bạn Trang đang tìm kiếm nội dung chuẩn bị cho bài thuyết trình môn Địa lí. Trang tìm được một trang web có kho dữ liệu phong phú với nhiều tài liệu hay và được yêu cầu phải đăng kí tài khoản để truy cập có trả phí. Phương án nào sau đây không phải là nguy cơ mà Trang có thể gặp phải khi thực hiện hoạt động trên?', '[{"key":"A","text":"Có thể lộ thông tin cá nhân."},{"key":"B","text":"Có thể các tài liệu trên là vi phạm bản quyền."},{"key":"C","text":"Máy tính có thể bị xâm nhập bởi các phần mềm độc hại."},{"key":"D","text":"Máy tính có thể cài đặt tường lửa để hạn chế việc xâm nhập."}]'::jsonb),
  ('2e2681f0-6883-4784-a4c3-9f94782f5c8e'::uuid, '12-D', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** THPT TPSADEC DEMINHHOA TN2025

Trong một nhóm chat trên mạng xã hội, bạn Chiến đăng một bài viết phê phán một quan điểm hoặc hành động của một người khác. Phương án nào sau đây là phản ứng tích cực nhất để gìn giữ tính nhân văn?', '[{"key":"A","text":"Thảo luận công khai về vấn đề và mời người đó tham gia."},{"key":"B","text":"Gửi tin nhắn riêng để giải quyết một cách tôn trọng."},{"key":"C","text":"Bình luận trực tiếp trên bài đăng của người đó để diễn đạt ý kiến."},{"key":"D","text":"Tạo một bài đăng mới phản biện ý kiến của người đó."}]'::jsonb),
  ('289c70d3-5b05-418c-a3a2-3ec718db7302'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** THPT TPSADEC DEMINHHOA TN2025

Thành phần nào sau đây bắt buộc phải có trong cấu trúc của một trang web?', '[{"key":"A","text":"title"},{"key":"B","text":"body"},{"key":"C","text":"html"},{"key":"D","text":"head"}]'::jsonb),
  ('96e81689-4991-4e96-a4f0-f920fd909d91'::uuid, '12-F', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** THPT TPSADEC DEMINHHOA TN2025

Phương án nào sau đây không phải là một cú pháp đúng của một cấu trúc trang web?', '[{"key":"A","text":"<html><head><title></title></head><body></body></html>"},{"key":"B","text":"<html><head><meta></meta></head><body></body></html>"},{"key":"C","text":"<html><title><head></head></title><body></body></html>"},{"key":"D","text":"<html><head></head><body><p></p></body></html>"}]'::jsonb),
  ('843290ea-b822-414b-a432-c140eea50535'::uuid, '12-G', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** THPT TPSADEC DEMINHHOA TN2025

Để tự tìm kiếm thông tin hướng nghiệp trong lĩnh vực tin học, phương tiện nào sau đây có thể sử dụng để có thông tin về các chương trình đào tạo và thông báo tuyển dụng nhân lực?', '[{"key":"A","text":"Các diễn đàn trực tuyến và cộng đồng chuyên ngành."},{"key":"B","text":"Trang web chia sẻ kinh nghiệm và hướng dẫn cá nhân."},{"key":"C","text":"Các ứng dụng di động dành cho việc tìm kiếm việc làm."},{"key":"D","text":"Các trang web giáo dục trực tuyến và mạng xã hội chuyên về việc làm."}]'::jsonb),
  ('41069651-26cc-4b03-abb7-39f08bf7b5ff'::uuid, '12-B', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** 5 - NINH THUẬN

Một người vừa mới xây dựng hoàn thiện ngôi nhà với 3 tầng lầu, có hợp đồng sử dụng Internet tại nhà với một nhà cung cấp dịch vụ Internet (ISP). ISP này cử người đến nhà lắp đặt một thiết bị Modem (là thiết bị kết nối với nhà cung cấp dịch vụ ISP để giúp người dùng truy cập và sử dụng dịch vụ Internet) kiêm Access Point (là thiết bị cung cấp kết nối không dây), nhờ đó không chỉ máy tính bàn mà các thiết bị không dây trong nhà cũng có thể truy cập Internet. Một vị khách đến chơi nhà và muốn dùng điện thoại thông minh truy cập Internet thông qua mạng Wi-Fi của chủ nhà. Biết rằng, sóng Wi-Fi bị suy giảm rất nhiều khi vượt qua tường, sàn và trần nhà.
Sau khi đọc nhận xét trên, một số bạn học sinh có các ý kiến như sau:', '[{"key":"a","text":"Một số thiết bị mạng thông dụng chỉ có duy nhất Modem và Aceess Point."},{"key":"b","text":"Để kết nối được Internet, vị khách cần hỏi chủ nhà tên mạng Wi-Fi và mật khẩu truy cập tương ứng."},{"key":"c","text":"Người dùng có thể truy cập mạng Wi-Fi tại bất cứ đâu, miễn là còn trong vùng phủ sóng của Access Point thuộc mạng Wi-Fi đó."},{"key":"d","text":"Để khắc phục tình trạng sóng Wi-Fi bị suy giảm khi sử dụng các thiết bị không dây trên tầng 3, chủ nhà có thể lắp đặt thêm các Access Point tại mỗi tầng."}]'::jsonb),
  ('5c0d9fba-241d-4b9c-a4f6-ac16d2261b1d'::uuid, '11-F', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** 6 - BÌNH THUẬN

Để hỗ trợ việc quản lí bán hoa và trái cây tại một của hàng, người ta xây dựng một phần mềm với cơ sở dữ liệu quan hệ gồm 4 bảng có cấu trúc như sau:
- SANPHAM (MaSP, TenSP, LoaiSP, GiaSP, SoLuongHangTonKho)
- KHACHHANG (MaKH, HoTenKH, Email, SoDienThoai)
- DONHANG (MaDH, MaKH, NgayDatHang, TongTien, TrangThai)
- CHITIETDONHANG (MaChiTietDH, MaDH, MaSP, SoLuong)
Trong đó, bảng SANPHAM lưu các thông tin về sản phẩm (mã sản phẩm, tên sản phẩm, loại sản phẩm là tên các loại trái cây hoặc các loại hoa, giá sản phẩm, số lượng hàng tồn kho), bảng KHACHHANG lưu các thông tin về khách hàng (Mã khách hàng, Họ tên khách hàng, email, số điện thoại), bảng DONHANG lưu các thông tin về đơn hàng (Mã đơn hàng, mã khách hàng, ngày đặt hàng, tổng tiền, trạng thái đơn hàng (đã hoàn thành, đã hủy, chờ xư lí), bảng CHITIETDONHANG lưu các thông tin về chi tiết đơn hàng (mã chi tiết đơn hàng, mã đơn hàng, mã sản phẩm, số lượng mua)
Sau khi tìm hiểu dữ liệu của phần mềm, một số bạn học sinh đã đưa ra các nhận xét sau đây:', '[{"key":"a","text":"Thuật ngữ “Trường” dùng trong cơ sở dữ liệu quan hệ là để chỉ đối tượng Hàng."},{"key":"b","text":"MaKH là khóa ngoài của bảng DONHANG."},{"key":"c","text":"Bảng CHITIETDONHANG có khóa chính bao gồm các trường: MaChiTietDH, MaHD, MaSP."},{"key":"d","text":"Để liệt kê ra những khách hàng đã mua với đơn hàng trên 500.000đ trong ngày 8/3/2024. Người ta cần sử dụng hai bảng DONHANG và SANPHAM."}]'::jsonb),
  ('fa1e1b7b-3722-4366-a0c5-aa8431c5cf3a'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** ĐỀ CƯƠNG ÔN THI TỐT NGHIỆP TIN HỌC ĐỢT 1

Phương thức nào sau đây KHÔNG dùng để kết nối máy tính với điện thoại di động?', '[{"key":"A","text":"Cáp USB."},{"key":"B","text":"Bluetooth."},{"key":"C","text":"Wifi."},{"key":"D","text":"Cáp VGA."}]'::jsonb),
  ('532b8529-d6e0-4d12-ae4f-cb93fb0d675e'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** ĐỀ CƯƠNG ÔN THI TỐT NGHIỆP TIN HỌC ĐỢT 1

Trong ngành sản xuất các phương tiện giao thông vận tải, thành tựu nào là kết quả nổi bật do ứng dụng AI?', '[{"key":"A","text":"Tăng mức độ an toàn cho người sử dụng."},{"key":"B","text":"Có khả năng tự lái, tự vận hành."},{"key":"C","text":"Có khả năng vận chuyển lớn."},{"key":"D","text":"Tăng tính thẩm mỹ."}]'::jsonb),
  ('f2a92fb9-9b5b-4bbd-a20b-bd44b145a90f'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** ĐỀ CƯƠNG ÔN THI TỐT NGHIỆP TIN HỌC ĐỢT 1

Phát biểu nào sau đây là sai về ứng dụng AI?', '[{"key":"A","text":"Hình ảnh, video tạo ra từ AI có thể là giả mạo để lừa đảo."},{"key":"B","text":"Câu trả lời của hệ thống tư vấn AI luôn luôn đáng tin cậy."},{"key":"C","text":"Người dùng không được biết quá trình suy luận trong ứng dụng AI."},{"key":"D","text":"Gợi ý do hệ thống AI đưa ra có thể không chính xác nếu dữ liệu huấn luyện sai lệch."}]'::jsonb),
  ('9a55d151-0c66-4a7a-a285-3176abe0c166'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** ĐỀ CƯƠNG ÔN THI TỐT NGHIỆP TIN HỌC ĐỢT 1

Phát biểu nào đúng về khái niệm AI hẹp hoặc AI yếu?', '[{"key":"A","text":"Là một hệ thống có khả năng tự học và tự cải thiện qua thời gian mà không cần sự hỗ trợ của con người."},{"key":"B","text":"Là một hệ thống có khả năng tự tạo ra những ý tưởng và sáng kiến mới mà không cần sự hướng dẫn của con người."},{"key":"C","text":"Là một hệ thống được thiết kế để thực hiện một số nhiệm vụ cụ thể theo những gì đã được học."},{"key":"D","text":"Là một hệ thống có khả năng thích nghi và giải quyết được nhiều nhiệm vụ ở các lĩnh vực khác nhau."}]'::jsonb),
  ('c474ba15-66dc-489e-a841-5fa4f51e7437'::uuid, '12-A', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** ĐỀ CƯƠNG ÔN THI TỐT NGHIỆP TIN HỌC ĐỢT 1

Tình huống nào sau đây có ứng dụng của AI?', '[{"key":"A","text":"Khách hàng trò chuyện với một chatbot để tìm hiểu thông tin về sản phẩm quan tâm."},{"key":"B","text":"Khách hàng thực hiện việc đặt đơn hàng trên website bằng việc tích chọn mặt hàng, nhập số lượng, chọn phương thức vận chuyển và thanh toán."},{"key":"C","text":"Người quản lý xem thống kê hàng tồn kho thông qua một phần mềm quản lý hàng hóa."},{"key":"D","text":"Nhân viên đóng gói sản phẩm theo danh sách đơn hàng được trích xuất từ website bán hàng của công ty."}]'::jsonb),
  ('bd3f14e1-43bb-43ca-afb2-4fc8c9a14ffa'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** ĐỀ CƯƠNG ÔN THI TỐT NGHIỆP TIN HỌC ĐỢT 1

Hệ thống nào sau đây sử dụng AI để chơi cờ ở trình độ cao?', '[{"key":"A","text":"Google Search."},{"key":"B","text":"Siri."},{"key":"C","text":"AlphaGo."},{"key":"D","text":"Robot Asimo."}]'::jsonb),
  ('b02c7aa1-67d8-40a8-a800-e1a8ed96ecd0'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** ĐỀ CƯƠNG ÔN THI TỐT NGHIỆP TIN HỌC ĐỢT 1

Đánh giá nào không phù hợp về tri thức của ChatGPT?', '[{"key":"A","text":"Có hiểu biết rộng về nhiều lĩnh vực."},{"key":"B","text":"Có khả năng tạo văn bản theo nhiều phong cách khác nhau."},{"key":"C","text":"Có khả năng trả lời câu hỏi ở nhiều dạng khác nhau."},{"key":"D","text":"Có kiến thức chuyên sâu về nhiều lĩnh vực"}]'::jsonb),
  ('b412c076-c154-4ccf-a24b-e044ff9de635'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** ĐỀ CƯƠNG ÔN THI TỐT NGHIỆP TIN HỌC ĐỢT 1

Phương án nào sau đây không là ví dụ cho khả năng học của hệ thống AI?', '[{"key":"A","text":"Robot người máy thông minh Xoxe có thể nhận diện khuôn mặt của người mới bằng cách được cung cấp hình ảnh."},{"key":"B","text":"Robot hút bụi có thể nhận biết khu vực cần làm sạch nhiều hơn để điều chỉnh phương pháp làm sạch phù hợp."},{"key":"C","text":"Robot trong dây chuyền lắp ráp ô tô có khả năng hoạt động liên tục nhiều giờ."},{"key":"D","text":"Robot xếp dỡ hàng hóa ngày càng thực hiện xếp hàng chính xác và nhanh chóng hơn."}]'::jsonb),
  ('64bc1f88-21e5-493a-a180-e8464f029f6c'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** ĐỀ CƯƠNG ÔN THI TỐT NGHIỆP TIN HỌC ĐỢT 1

Đâu không là ví dụ về khả năng nhận thức được môi trường xung quanh của hệ thống AI?', '[{"key":"A","text":"Robot hút bụi có khả năng tránh vật cản trên đường đi."},{"key":"B","text":"Xe tự lái có khả năng đi đúng làn đường."},{"key":"C","text":"Phần mềm chụp ảnh có thể thay đổi chế độ tùy thuộc mức độ ánh sáng thực."},{"key":"D","text":"Trợ lý ảo có thể trả lời câu hỏi bằng nhận diện giọng nói của người dùng"}]'::jsonb),
  ('5ce654c6-13ad-419e-aa7a-1e78db5e4b79'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** ĐỀ CƯƠNG ÔN THI TỐT NGHIỆP TIN HỌC ĐỢT 1

Ngoài chức năng kết nối không dây, thiết bị Access point còn có thêm chức năng:', '[{"key":"A","text":"mở rộng băng thông Internet."},{"key":"B","text":"điều chế."},{"key":"C","text":"giải điều chế."},{"key":"D","text":"định tuyến trong mạng không dây."}]'::jsonb),
  ('b7bfb135-2689-4b83-afd1-3daa83541bba'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** ĐỀ CƯƠNG ÔN THI TỐT NGHIỆP TIN HỌC ĐỢT 1

Tại thiết bị gửi, ngay sau khi đóng gói dữ liệu, xác định địa chỉ IP và địa chỉ MAC, giao thức mạng nào sau đây sẽ được thực hiện?', '[{"key":"A","text":"Truyền gói dữ liệu ngay lập tức."},{"key":"B","text":"Xác định đường đi tối ưu cho gói dữ liệu."},{"key":"C","text":"Tiếp nhận gói dữ liệu từ thiết bị khác."},{"key":"D","text":"Kiểm tra lỗi và đảm bảo độ tin cậy sau khi truyền gói dữ liệu."}]'::jsonb),
  ('d52996c8-c5da-492f-a29a-26facae8b5b5'::uuid, '12-B', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** ĐỀ CƯƠNG ÔN THI TỐT NGHIỆP TIN HỌC ĐỢT 1

Đặc tính nào sau đây là một trong các nhược điểm của giao thức TCP/IP?', '[{"key":"A","text":"Không hỗ trợ đa phương tiện."},{"key":"B","text":"Khả năng kiểm soát luồng kém."},{"key":"C","text":"Không có khả năng mở rộng mạng."},{"key":"D","text":"Không có độ tin cậy."}]'::jsonb),
  ('eb410a84-94ef-4299-a76d-365fc9ddf859'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** ĐỀ CƯƠNG ÔN THI TỐT NGHIỆP TIN HỌC ĐỢT 1

Chức năng chính của Access Point là gì?', '[{"key":"A","text":"Chia sẻ file và thư mục giữa các máy tính trong mạng."},{"key":"B","text":"Kết nối các thiết bị mạng với nhau."},{"key":"C","text":"Cung cấp dịch vụ DHCP để cấp địa chỉ IP cho các thiết bị."},{"key":"D","text":"Mở rộng vùng phủ sóng Wi-Fi cho mạng LAN."}]'::jsonb),
  ('416eede4-ffbe-477a-ada5-4ec6f9fda214'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** ĐỀ CƯƠNG ÔN THI TỐT NGHIỆP TIN HỌC ĐỢT 1

Phát biểu nào sau đây là đúng về giao thức FTP?', '[{"key":"A","text":"Là giao thức để truyền tải tập tin giữa máy tính và máy chủ."},{"key":"B","text":"Là giao thức để duyệt web."},{"key":"C","text":"Là giao thức để gửi email."},{"key":"D","text":"Là giao thức để chia sẻ dữ liệu giữa các máy tính trong cùng mạng LAN."}]'::jsonb),
  ('bb33be13-42fd-4bff-a374-185ae4aa56c4'::uuid, '12-B', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** ĐỀ CƯƠNG ÔN THI TỐT NGHIỆP TIN HỌC ĐỢT 1

Phát biểu nào sau đây là sai khi nói về mạng máy tính?', '[{"key":"A","text":"Mạng máy tính là một tập hợp các thiết bị điện tử được kết nối với nhau để truyền thông tin."},{"key":"B","text":"Mạng máy tính bao gồm các loại mạng như LAN (Local Area Network) và WAN (Wide Area Network)."},{"key":"C","text":"Mạng máy tính không bao gồm các thiết bị phần cứng."},{"key":"D","text":"Mạng máy tính sử dụng các giao thức như TCP/IP để truyền dữ liệu giữa các thiết bị trong mạng."}]'::jsonb),
  ('3a11e1a7-e3fd-4b15-a1ff-2789ff86278a'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** ĐỀ CƯƠNG ÔN THI TỐT NGHIỆP TIN HỌC ĐỢT 1

Phát biểu nào sau đây là sai về mạng LAN?', '[{"key":"A","text":"Mạng LAN (Local Area Network) là một mạng máy tính mà các thiết bị kết nối với nhau trong phạm vi hạn chế như một văn phòng, một tòa nhà hoặc một căn hộ."},{"key":"B","text":"Mạng LAN có thể sử dụng kỹ thuật truyền dẫn dây cáp để kết nối."},{"key":"C","text":"Mạng LAN không thể kết nối được với Internet."},{"key":"D","text":"Mạng LAN có thể bao gồm các dịch vụ như chia sẻ tập tin, máy in và kết nối Internet chung."}]'::jsonb),
  ('d0537525-e3fa-4f57-a088-16c5b8a702f7'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** ĐỀ CƯƠNG ÔN THI TỐT NGHIỆP TIN HỌC ĐỢT 1

Chọn phát biểu không phù hợp về địa chỉ IPv4.', '[{"key":"A","text":"Địa chỉ IPv4 là một chuỗi 32-bit được biểu diễn dưới dạng các số thập phân."},{"key":"B","text":"IPv4 được sử dụng phổ biến nhất trên Internet và trong các mạng máy tính."},{"key":"C","text":"Địa chỉ IPv4 là một tập hợp các số nguyên từ 0 đến 255."},{"key":"D","text":"Địa chỉ IPv4 là loại địa chỉ IP duy nhất."}]'::jsonb),
  ('e1de8a7f-1855-402c-afc5-7db11be787c2'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** ĐỀ CƯƠNG ÔN THI TỐT NGHIỆP TIN HỌC ĐỢT 1

Phát biểu nào sau đây là sai về Switch?', '[{"key":"A","text":"Switch có chi phí rẻ hơn Hub."},{"key":"B","text":"Switch cho phép tín hiệu đi từ máy gửi đến máy nhận trong mạng."},{"key":"C","text":"Switch không phù hợp với các mạng có ít thiết bị đầu cuối."},{"key":"D","text":"Switch cho phép nhiều máy tính gửi tín hiệu cho nhau trong mạng."}]'::jsonb),
  ('746a80b4-8e95-4a87-aa20-6bc0d710ce2d'::uuid, '12-B', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** ĐỀ CƯƠNG ÔN THI TỐT NGHIỆP TIN HỌC ĐỢT 1

Phương án nào sau đây không phải là một thiết bị mạng?', '[{"key":"A","text":"Router."},{"key":"B","text":"Switch."},{"key":"C","text":"Access Point."},{"key":"D","text":"Màn hình máy tính."}]'::jsonb),
  ('de378ac3-cfde-4feb-a8cf-989de88ed2ea'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** ĐỀ CƯƠNG ÔN THI TỐT NGHIỆP TIN HỌC ĐỢT 1

Phát biểu nào sau đây là sai về giao thức TCP/IP?', '[{"key":"A","text":"Giao thức TCP/IP gồm hai phần chính là giao thức kiểm soát truyền tin và giao thức Internet."},{"key":"B","text":"Giao thức TCP/IP không áp dụng khi truyền dữ liệu trên mạng Internet."},{"key":"C","text":"Giao thức TCP/IP đảm bảo việc truyền dữ liệu ổn định trên mạng."},{"key":"D","text":"Giao thức TCP/IP là bộ giao thức được sử dụng phổ biến hiện nay."}]'::jsonb),
  ('9880aa66-0778-45c9-a8b8-369d41e81360'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** ĐỀ CƯƠNG ÔN THI TỐT NGHIỆP TIN HỌC ĐỢT 1

Phương án nào sau đây là lợi ích của việc chia sẻ máy in trong mạng LAN?', '[{"key":"A","text":"Tiết kiệm chi phí mua sắm thiết bị."},{"key":"B","text":"Tăng tốc độ in ấn."},{"key":"C","text":"Đảm bảo an toàn dữ liệu tuyệt đối."},{"key":"D","text":"Giảm thiểu sự phụ thuộc vào mạng Internet."}]'::jsonb),
  ('498249f0-0a12-4b12-a01b-fb2c2f919eb5'::uuid, '12-B', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** ĐỀ CƯƠNG ÔN THI TỐT NGHIỆP TIN HỌC ĐỢT 1

Thiết bị nào sau đây không phải là thiết bị đầu cuối?', '[{"key":"A","text":"Điện thoại thông minh."},{"key":"B","text":"Máy tính bảng."},{"key":"C","text":"Bộ thu phát Wi-Fi."},{"key":"D","text":"Máy tính xách tay."}]'::jsonb),
  ('fe652fbb-7506-48b1-a86e-85b240dcaa57'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** ĐỀ CƯƠNG ÔN THI TỐT NGHIỆP TIN HỌC ĐỢT 1

Cổng nào trên một thiết bị máy tính được dùng để cắm trực tiếp dây cáp mạng có đầu RJ45?', '[{"key":"A","text":"Cổng Ethernet."},{"key":"B","text":"Cổng USB."},{"key":"C","text":"Cổng HDMI."},{"key":"D","text":"Cổng nguồn."}]'::jsonb),
  ('bfa46315-54db-403d-ae52-dbaf6fcb6090'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** ĐỀ CƯƠNG ÔN THI TỐT NGHIỆP TIN HỌC ĐỢT 1

Trong phòng thực hành Tin học của trường học có các máy tính được kết nối với nhau thành một mạng LAN và chỉ có duy nhất một máy in. Quy trình nào sau đây thực hiện kết nối và thiết lập máy tính của giáo viên thành máy cung cấp dịch vụ in cho các máy tính khác trong phòng máy? Hãy chọn đáp án đúng nhất.', '[{"key":"A","text":"Kết nối máy in với máy tính qua dây kết nối → cấu hình chia sẻ máy in → Kết nối máy tính với mạng → In thử từ máy tính khác trong mạng."},{"key":"B","text":"Bật Wi-Fi trên máy tính → Tìm và chọn mạng Wi-Fi tương ứng với Access Point → Nhập mật khẩu (nếu có) - Nhấn chọn kết nối."},{"key":"C","text":"Mở File Explorer trên máy tính → Nháy chọn vào Network → Nháy chọn vào tên máy tính chứa thư mục được chia sẻ Nháy chọn vào tên thư mục được chia sẻ."},{"key":"D","text":"Bật tính năng chia sẻ thư mục trên máy tính muốn chia sẻ → Chọn thư mục cần chia sẻ - Thiết lập quyền truy cập cho người dùng - Chia sẻ thư mục."}]'::jsonb),
  ('cde008ad-dbbf-4848-a65d-8a7b69973543'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** [TIN HỌC 12] - CHỦ ĐỀ F. GIẢI QUYẾT VẤN ĐỀ VỚI SỰ TRỢ GIÚP CỦA MÁY ...

Để tạo ra một thành phần cho phép chọn một ngày trong năm, đoạn mã lệnh HTML nào sau đây là đúng?', '[{"key":"A","text":"<input type=\"month\">"},{"key":"B","text":"<input type=\"date\">"},{"key":"C","text":"<input type=\"year\">"},{"key":"D","text":"<input type=\"calendar\">"}]'::jsonb),
  ('cace7956-2f7d-4f25-af01-58191d0b45d2'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 📚 **Tài liệu ôn thi:** ĐỀ THAM KHẢO THI TN THPT 2025 MÔN TIN NHOM 1

2.13_2_1_2(I.7) Nếu không có giao thức mạng, điều gì có thể xảy ra khi truyền dữ liệu giữa các thiết bị?', '[{"key":"A","text":"Các thiết bị có thể không hiểu nhau và không thể trao đổi dữ liệu"},{"key":"B","text":"Tốc độ mạng sẽ nhanh hơn bình thường"},{"key":"C","text":"Mọi thiết bị đều có thể giao tiếp tự do mà không cần quy tắc"},{"key":"D","text":"Dữ liệu sẽ được truyền nhưng không cần kiểm soát lỗi"}]'::jsonb)
) AS v(id, topic_code, question_type, cognitive_level, track, content_md, options)
JOIN public.topics t ON t.code = v.topic_code
ON CONFLICT (id) DO NOTHING;

INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
SELECT v.question_id, v.correct_answer, v.explanation_md
FROM (VALUES
  ('c0eb41c2-bc77-4e9a-a60f-46c1aa350566'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: WAP giúp mở rộng mạng không dây cho nhiều thiết bị di động cùng một lúc.'),
  ('e0d426c9-36fb-4ecb-a28c-6bfc26787cf4'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Không có sự cố kỹ thuật xảy ra.'),
  ('86250043-4b84-4468-af2e-21e5bc4d51c3'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: <h>….</h>'),
  ('dbfed59a-8ac5-4c87-a298-5d41090c49e9'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Chữ màu xanh lá, kích thước 14px.'),
  ('4827938b-553c-4734-a4bd-50dd6ef1a53d'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: <ol start =”10” >…</ol>'),
  ('f19da85d-e1b2-4ca6-a9c4-44dd48803ced'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Tạo 1 hàng có 2 cột trong bảng.'),
  ('af154410-454a-4da8-a299-2854f68baa8e'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: khả năng nhận thức'),
  ('15b03ed6-5576-472e-aae7-5af3b82f4cd0'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Khả năng suy luận.'),
  ('7ddfdea4-3eed-4a6a-a7ec-575b002cfa46'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Sử dụng phần mềm quản lí để tính lương dựa trên số ngày công.'),
  ('e723d29f-d4b5-45d6-a775-e7100ea79b72'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Tìm kiếm bằng giọng nói trên Youtobe.'),
  ('42fde7e1-a526-44d1-a132-36790e466a3c'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Mạng cục bộ không dây'),
  ('7e7c1e97-c868-490a-aaa4-40123fba204e'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Cáp mạng.'),
  ('f4e42a75-6737-449f-a12d-0af254d47a3a'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: 192.168.255.7.'),
  ('08e3b5cb-c1a9-4e53-a4a4-d2732cfa0ce8'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Kết nối điện thoại với một mạng Wi-fi.'),
  ('ef2b0a04-ee58-4c89-a9ea-56e276367090'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Phát tán tin đồn gây hại cho người khác'),
  ('4c9a4d7b-e7c5-4115-a3c5-b487d163b69e'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Nguy cơ nghiện Internet'),
  ('573976dd-5217-4b8f-a6c3-a7526c817ce7'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: <head>'),
  ('bed355e3-c3a4-47b5-ac29-c6834210b308'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Mỗi phần tử bắt buộc phải có 1 thuộc tính.'),
  ('123560e3-babb-4658-aba6-3f93746fa3e6'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Rủi ro về an ninh, an toàn'),
  ('4b3d747a-ae9e-4db5-a264-6fa4f3aeea9e'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Y học'),
  ('9848e24d-2c83-409b-a895-6fa411b8af19'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Hiện nay, các máy tính để bàn thông thường đều được trang bị sẵn Card mạng (NIC) không dây để kết nối vào mạng Wi-Fi'),
  ('e611f025-3251-42c4-a4bd-81112918f569'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Giao thức IP thực hiện thiết lập địa chỉ MAC cho các thiết bị tham gia mạng'),
  ('c2546d59-5421-42ac-a818-255600dafc3d'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: 233.188.90.243'),
  ('e790f26c-55c2-413f-a906-be34ef420d85'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Router'),
  ('9e52b29c-d182-4ed2-a06f-91d40e9e3602'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: h3'),
  ('4e54c8d5-8bf5-4e78-a120-24969715f9aa'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: <b> và <i>'),
  ('034a845c-487f-4884-a073-39bd764493b3'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: <head> và <body>'),
  ('1977526d-4591-4aa4-a32b-b47187362f99'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Xác thực mở khóa điện thoại bằng nhận diện khuôn mặt.'),
  ('8726f9d7-72e9-443e-ab16-4dbad3c16a70'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Khách hàng xem được ảnh, video và thông số kĩ thuật của sản phẩm.'),
  ('9eb567c2-24fd-4114-a03f-89ecb1f319bc'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Thu âm lời thuyết minh thành một tệp âm thanh để lưu trên máy tính.'),
  ('5029b39c-9307-48b4-a0cf-925b6dba20a8'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Sử dụng robot thông minh hỗ trợ phẫu thuật nội soi.'),
  ('fc0445b1-1473-46f7-a4da-69363df96b8e'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Cài đặt driver máy in trên máy tính A → Cài đặt driver máy in trên máy tính B → Thêm máy in đã chia sẻ trên máy tính B → Cài đặt chế độ chia sẻ máy in trên máy tính A.'),
  ('3a7fc6b6-c12a-4267-ab72-35fc9f393e37'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Nhấp vào Network.'),
  ('62b7a520-845d-4123-a591-ae37fb31fb6a'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Nhập mật khẩu Wi-Fi của Access Point.'),
  ('5a8a2e7c-62a2-4386-a6c1-de2d68d8676b'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Máy tính có thể cài đặt tường lửa để hạn chế việc xâm nhập.'),
  ('2e2681f0-6883-4784-a4c3-9f94782f5c8e'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Gửi tin nhắn riêng để giải quyết một cách tôn trọng.'),
  ('289c70d3-5b05-418c-a3a2-3ec718db7302'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: html'),
  ('96e81689-4991-4e96-a4f0-f920fd909d91'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: <html><title><head></head></title><body></body></html>'),
  ('843290ea-b822-414b-a432-c140eea50535'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Các diễn đàn trực tuyến và cộng đồng chuyên ngành.'),
  ('41069651-26cc-4b03-abb7-39f08bf7b5ff'::uuid, '{"a":false,"b":true,"c":true,"d":true}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Sai; b) Đúng; c) Đúng; d) Đúng.'),
  ('5c0d9fba-241d-4b9c-a4f6-ac16d2261b1d'::uuid, '{"a":false,"b":true,"c":false,"d":false}'::jsonb, 'Đáp án đúng/sai lần lượt là: a) Sai; b) Đúng; c) Sai; d) Sai.'),
  ('fa1e1b7b-3722-4366-a0c5-aa8431c5cf3a'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Cáp VGA.'),
  ('532b8529-d6e0-4d12-ae4f-cb93fb0d675e'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Có khả năng tự lái, tự vận hành.'),
  ('f2a92fb9-9b5b-4bbd-a20b-bd44b145a90f'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Câu trả lời của hệ thống tư vấn AI luôn luôn đáng tin cậy.'),
  ('9a55d151-0c66-4a7a-a285-3176abe0c166'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Là một hệ thống được thiết kế để thực hiện một số nhiệm vụ cụ thể theo những gì đã được học.'),
  ('c474ba15-66dc-489e-a841-5fa4f51e7437'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Khách hàng trò chuyện với một chatbot để tìm hiểu thông tin về sản phẩm quan tâm.'),
  ('bd3f14e1-43bb-43ca-afb2-4fc8c9a14ffa'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: AlphaGo.'),
  ('b02c7aa1-67d8-40a8-a800-e1a8ed96ecd0'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Có kiến thức chuyên sâu về nhiều lĩnh vực'),
  ('b412c076-c154-4ccf-a24b-e044ff9de635'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Robot trong dây chuyền lắp ráp ô tô có khả năng hoạt động liên tục nhiều giờ.'),
  ('64bc1f88-21e5-493a-a180-e8464f029f6c'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Trợ lý ảo có thể trả lời câu hỏi bằng nhận diện giọng nói của người dùng'),
  ('5ce654c6-13ad-419e-aa7a-1e78db5e4b79'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: định tuyến trong mạng không dây.'),
  ('b7bfb135-2689-4b83-afd1-3daa83541bba'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Xác định đường đi tối ưu cho gói dữ liệu.'),
  ('d52996c8-c5da-492f-a29a-26facae8b5b5'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Không hỗ trợ đa phương tiện.'),
  ('eb410a84-94ef-4299-a76d-365fc9ddf859'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Mở rộng vùng phủ sóng Wi-Fi cho mạng LAN.'),
  ('416eede4-ffbe-477a-ada5-4ec6f9fda214'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Là giao thức để truyền tải tập tin giữa máy tính và máy chủ.'),
  ('bb33be13-42fd-4bff-a374-185ae4aa56c4'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Mạng máy tính không bao gồm các thiết bị phần cứng.'),
  ('3a11e1a7-e3fd-4b15-a1ff-2789ff86278a'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Mạng LAN không thể kết nối được với Internet.'),
  ('d0537525-e3fa-4f57-a088-16c5b8a702f7'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Địa chỉ IPv4 là loại địa chỉ IP duy nhất.'),
  ('e1de8a7f-1855-402c-afc5-7db11be787c2'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Switch có chi phí rẻ hơn Hub.'),
  ('746a80b4-8e95-4a87-aa20-6bc0d710ce2d'::uuid, '{"answer":"D"}'::jsonb, 'Đáp án đúng là **D**: Màn hình máy tính.'),
  ('de378ac3-cfde-4feb-a8cf-989de88ed2ea'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: Giao thức TCP/IP không áp dụng khi truyền dữ liệu trên mạng Internet.'),
  ('9880aa66-0778-45c9-a8b8-369d41e81360'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Tiết kiệm chi phí mua sắm thiết bị.'),
  ('498249f0-0a12-4b12-a01b-fb2c2f919eb5'::uuid, '{"answer":"C"}'::jsonb, 'Đáp án đúng là **C**: Bộ thu phát Wi-Fi.'),
  ('fe652fbb-7506-48b1-a86e-85b240dcaa57'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Cổng Ethernet.'),
  ('bfa46315-54db-403d-ae52-dbaf6fcb6090'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Kết nối máy in với máy tính qua dây kết nối → cấu hình chia sẻ máy in → Kết nối máy tính với mạng → In thử từ máy tính khác trong mạng.'),
  ('cde008ad-dbbf-4848-a65d-8a7b69973543'::uuid, '{"answer":"B"}'::jsonb, 'Đáp án đúng là **B**: <input type="date">'),
  ('cace7956-2f7d-4f25-af01-58191d0b45d2'::uuid, '{"answer":"A"}'::jsonb, 'Đáp án đúng là **A**: Các thiết bị có thể không hiểu nhau và không thể trao đổi dữ liệu')
) AS v(question_id, correct_answer, explanation_md)
JOIN public.questions q ON q.id = v.question_id
ON CONFLICT (question_id) DO NOTHING;
