-- ============================================================================
-- 0052_hsg_danang_2526_questions.sql
-- Nạp 68 câu hỏi (60 trắc nghiệm + 8 đúng/sai) từ 2 đề Khảo sát đội tuyển
-- HSG 12 năm học 2025–2026 – Liên trường THPT TP. Đà Nẵng (Mã đề 901)
-- vào đúng các chủ đề tương ứng trong ngân hàng luyện tập của ứng dụng.
--   * Tất cả câu hỏi có is_published = true, is_lesson_check = false,
--     is_archived = false, kèm đáp án trong public.question_keys.
--   * Chạy lại nhiều lần an toàn (idempotent: ON CONFLICT DO NOTHING).
-- ============================================================================

INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
SELECT v.id, t.id, NULL, v.question_type, v.cognitive_level, v.track, v.content_md, v.options, false, true, false
FROM (VALUES
  ('6ec8df52-7f57-5bac-8ede-f97d8113e776'::uuid, '11-F-CS', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'cs'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát đội tuyển HSG 12 (2025–2026) – Liên trường THPT TP. Đà Nẵng (Đề 1, Mã 901)

Độ phức tạp thời gian trong trường hợp xấu nhất của thuật toán “Sắp xếp nổi bọt” để sắp xếp một mảng có `n` phần tử là:', '[{"key": "A", "text": "`T(n) = O(n³)`"}, {"key": "B", "text": "`T(n) = O(n²)`"}, {"key": "C", "text": "`T(n) = O(n)`"}, {"key": "D", "text": "`T(n) = O(n × log₂ n)`"}]'::jsonb),
  ('4f521af6-699e-5010-b53c-c43df723f567'::uuid, '12-G', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát đội tuyển HSG 12 (2025–2026) – Liên trường THPT TP. Đà Nẵng (Đề 1, Mã 901)

Lí do nào sau đây là lí do chính dẫn đến sự gia tăng nhu cầu tuyển dụng nhân lực trong lĩnh vực Quản trị và bảo trì hệ thống?', '[{"key": "A", "text": "Sự suy thoái trong việc phát triển các ứng dụng công nghệ thông tin."}, {"key": "B", "text": "Sự thay đổi xu hướng sử dụng máy tính và mạng lưới trong doanh nghiệp."}, {"key": "C", "text": "Sự tự động hoá trong quản trị hệ thống, giảm thiểu nguy cơ lỗi do con người."}, {"key": "D", "text": "Sự phát triển mạnh mẽ của ngành công nghiệp số."}]'::jsonb),
  ('5d89f5f2-aa80-519d-b84f-b02dc7059f25'::uuid, '12-G', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát đội tuyển HSG 12 (2025–2026) – Liên trường THPT TP. Đà Nẵng (Đề 1, Mã 901)

Chuyên gia phân tích thiết kế hệ thống thường làm công việc gì sau đây?', '[{"key": "A", "text": "Phân tích dữ liệu và dự báo xu hướng phát triển."}, {"key": "B", "text": "Phân tích và lập kế hoạch cho hệ thống thông tin."}, {"key": "C", "text": "Phân tích và thiết kế trang web."}, {"key": "D", "text": "Bảo trì hệ thống thông tin."}]'::jsonb),
  ('0cef318b-e0a4-592b-801a-00a946d07b0d'::uuid, '11-F-CS', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'cs'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát đội tuyển HSG 12 (2025–2026) – Liên trường THPT TP. Đà Nẵng (Đề 1, Mã 901)

Trong thuật toán “Sắp xếp chèn”, xét dãy con `a[0], …, a[i-1]` có thứ tự tăng dần (không giảm). Cần chèn phần tử `a[i]` vào dãy con này sao cho cuối cùng dãy con `a[0], …, a[i]` có thứ tự tăng dần, phải thực hiện công việc nào sau đây?', '[{"key": "A", "text": "`a[i]` được chèn vào vị trí bất kỳ trong dãy con `a[0], …, a[i]`."}, {"key": "B", "text": "`a[i]` được chèn vào chính giữa dãy con `a[0], …, a[i-1]`."}, {"key": "C", "text": "`a[i]` được chèn vào ngay sau `a[j]` với `a[j]` nhỏ hơn hoặc bằng `a[i]`."}, {"key": "D", "text": "`a[i]` được chèn vào trước `a[0]`."}]'::jsonb),
  ('095cea64-321f-5077-a69b-c34eec4df0e2'::uuid, '10-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát đội tuyển HSG 12 (2025–2026) – Liên trường THPT TP. Đà Nẵng (Đề 1, Mã 901)

Cho khai báo mảng sau: `A = list("3456789")`. Để in giá trị phần tử thứ 2 của mảng một chiều `A` ra màn hình ta viết:', '[{"key": "A", "text": "`print(A[3]).`"}, {"key": "B", "text": "`print(A[0]).`"}, {"key": "C", "text": "`print(A[1]).`"}, {"key": "D", "text": "`print(A[2]).`"}]'::jsonb),
  ('bf478fa0-98a1-5d72-9c7c-4fc4d146d4ca'::uuid, '11-F-ICT', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'ict'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát đội tuyển HSG 12 (2025–2026) – Liên trường THPT TP. Đà Nẵng (Đề 1, Mã 901)

Khi nào thì dùng `AUTO_INCREMENT`?', '[{"key": "A", "text": "`AUTO_INCREMENT` thường được dùng cho các trường khoá chính và có kiểu dữ liệu là kiểu `CHAR`."}, {"key": "B", "text": "`AUTO_INCREMENT` thường được dùng cho các trường khoá chính và có kiểu dữ liệu là kiểu `INT`."}, {"key": "C", "text": "`AUTO_INCREMENT` thường được dùng cho các trường khoá chính và có kiểu dữ liệu là kiểu `VARCHAR`."}, {"key": "D", "text": "`AUTO_INCREMENT` thường được dùng cho các trường khoá chính và có kiểu dữ liệu là kiểu `FLOAT`."}]'::jsonb),
  ('0d418a35-8345-5d11-8c0d-545990283b77'::uuid, '12-B', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát đội tuyển HSG 12 (2025–2026) – Liên trường THPT TP. Đà Nẵng (Đề 1, Mã 901)

Trong một phòng thực hành có hai máy tính A và B được kết nối với nhau qua mạng LAN và một máy in C được kết nối với máy tính A. Phát biểu nào sau đây là đúng khi thực hiện chia sẻ máy in C giữa máy tính A và máy tính B?', '[{"key": "A", "text": "Khi máy in C ngắt kết nối với máy tính A thì máy tính B vẫn có thể thực hiện in được."}, {"key": "B", "text": "Trong khi thực hiện chia sẻ, máy in C sẽ không nhận lệnh in từ máy tính A."}, {"key": "C", "text": "Nếu máy tính A tắt đi, máy tính B sẽ không sử dụng được máy in C nữa."}, {"key": "D", "text": "Chỉ cần máy tính A cài đặt driver của máy in C, còn máy tính B thì không."}]'::jsonb),
  ('6ba8c3ad-050a-522b-a09d-d8461c63d1b1'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát đội tuyển HSG 12 (2025–2026) – Liên trường THPT TP. Đà Nẵng (Đề 1, Mã 901)

Phương án nào sau đây không phải là một địa chỉ IPv4?', '[{"key": "A", "text": "`192.168.256.50`"}, {"key": "B", "text": "`192.168.1.50`"}, {"key": "C", "text": "`192.168.250.50`"}, {"key": "D", "text": "`192.168.10.50`"}]'::jsonb),
  ('df20abbb-8666-59bb-822d-997f207aaa05'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát đội tuyển HSG 12 (2025–2026) – Liên trường THPT TP. Đà Nẵng (Đề 1, Mã 901)

Đoạn mã HTML nào sau đây phù hợp để tạo một biểu mẫu trong đó có phần tử cho phép người dùng nhập mật khẩu?', '[{"key": "A", "text": "`<input type = \"password\" name = \"password\">`"}, {"key": "B", "text": "`<input type = \"text\" name = \"password\">`"}, {"key": "C", "text": "`<select name = \"password\"></select>`"}, {"key": "D", "text": "`<textarea name = \"password\"></textarea>`"}]'::jsonb),
  ('4bbca325-d862-577d-8eb1-af1a6cd9f941'::uuid, '10-F', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát đội tuyển HSG 12 (2025–2026) – Liên trường THPT TP. Đà Nẵng (Đề 1, Mã 901)

Chọn một trong hai ngôn ngữ Python hoặc C++ để tìm hiểu chương trình sau:

**Python**
```python
n = int(input("Nhập n<=1000: "))
k = 0
n = abs(n)
while n != 0:
    n = n // 10
    k = k + 1
print(k)
```

**C++**
```cpp
#include <bits/stdc++.h>
using namespace std;
int main()
{ int n, k = 0;
  cin >> n;
  n = abs(n);
  while (n != 0) {
    n = n / 10;
    k += 1; }
  cout << k;
}
```

Đoạn chương trình trên biến `k` thực hiện công việc gì?', '[{"key": "A", "text": "`k` là số chữ số khác 0 của `n`."}, {"key": "B", "text": "`k` là số chữ số có nghĩa của `n`."}, {"key": "C", "text": "`k` là chữ số khác 0 lớn nhất của `n`."}, {"key": "D", "text": "`k` là chữ số hàng đơn vị của `n`."}]'::jsonb),
  ('8b419158-9644-54a7-8091-535a5ca8a9f7'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát đội tuyển HSG 12 (2025–2026) – Liên trường THPT TP. Đà Nẵng (Đề 1, Mã 901)

Tình huống nào sau đây có ứng dụng của AI?', '[{"key": "A", "text": "Nhân viên đóng gói sản phẩm theo danh sách đơn hàng được trích xuất từ website bán hàng của công ty."}, {"key": "B", "text": "Người quản lý xem thống kê hàng tồn kho thông qua một phần mềm quản lý hàng hoá."}, {"key": "C", "text": "Khách hàng trò chuyện với một chatbot để tìm hiểu thông tin về sản phẩm quan tâm."}, {"key": "D", "text": "Khách hàng thực hiện việc đặt đơn hàng trên website bằng việc tích chọn mặt hàng, nhập số lượng, chọn phương thức vận chuyển và thanh toán."}]'::jsonb),
  ('5c3c1a48-9633-597f-a81a-f553ce087fa9'::uuid, '10-F', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát đội tuyển HSG 12 (2025–2026) – Liên trường THPT TP. Đà Nẵng (Đề 1, Mã 901)

Giả sử `A = [5, 6, 7, 8, 9, 10, 11, 12]`. Biểu thức `(3 + 4 - 5 + 18 // 4) in A` trả về giá trị đúng hay sai?', '[{"key": "A", "text": "Câu lệnh bị lỗi."}, {"key": "B", "text": "Không xác định."}, {"key": "C", "text": "`True`."}, {"key": "D", "text": "`False`."}]'::jsonb),
  ('5dd89b81-3106-5d56-8055-4f14b36a0f37'::uuid, '12-D', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát đội tuyển HSG 12 (2025–2026) – Liên trường THPT TP. Đà Nẵng (Đề 1, Mã 901)

Hành vi nào sau đây là vi phạm Luật Sở hữu trí tuệ?', '[{"key": "A", "text": "Du khách chụp ảnh một bức phù điêu đặt tại công viên."}, {"key": "B", "text": "Một học sinh mượn sách của bạn rồi đem đi photo một bản để có sách học."}, {"key": "C", "text": "Tự sao chép một bài báo khoa học của người khác đã công bố nhằm mục đích nghiên cứu khoa học, giảng dạy của cá nhân."}, {"key": "D", "text": "Một nhân viên thiết kế thời trang sử dụng phần mềm chỉnh sửa ảnh trong công việc hàng ngày ở cơ quan. Đây là phần mềm lậu, nghĩa là đã bị bẻ khóa để người sử dụng không phải trả phí bản quyền."}]'::jsonb),
  ('27d4d512-0023-5f48-b96d-71747df899d1'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát đội tuyển HSG 12 (2025–2026) – Liên trường THPT TP. Đà Nẵng (Đề 1, Mã 901)

Phát biểu nào sau đây nêu đúng chức năng của Router?', '[{"key": "A", "text": "Biến đổi các tín hiệu số thành tín hiệu tương tự và ngược lại."}, {"key": "B", "text": "Chuyển tiếp dữ liệu giữa các thiết bị trong cùng một mạng LAN."}, {"key": "C", "text": "Cung cấp kết nối không dây cho các thiết bị mạng cục bộ."}, {"key": "D", "text": "Chuyển tiếp dữ liệu giữa các mạng LAN khác nhau và xác định đường đi đúng để đưa gói tin đến được địa chỉ đích."}]'::jsonb),
  ('3d5dd395-33eb-56f2-8f32-3805ade806d6'::uuid, '12-F', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát đội tuyển HSG 12 (2025–2026) – Liên trường THPT TP. Đà Nẵng (Đề 1, Mã 901)

Để định dạng kiểu chữ đậm và chữ màu đỏ cho tiêu đề “Lịch sử phát triển HTML”, em cần viết mã HTML nào sau đây?', '[{"key": "A", "text": "`<h1 style=\"color:rgb(205, 0, 0)\"><b>Lịch sử phát triển của HTML</b></h1>.`"}, {"key": "B", "text": "`<p style=\"color:red\"><strong>Lịch sử phát triển của HTML</strong></p>.`"}, {"key": "C", "text": "`<h1 style=\"color:red\"><strong>Lịch sử phát triển của HTML</strong></h1>.`"}, {"key": "D", "text": "`<h1 style=\"color:red\"><em>Lịch sử phát triển của HTML</em></h1>.`"}]'::jsonb),
  ('2a465fc6-2b75-5c4a-a092-8ea0f47afb8a'::uuid, '12-F-ICT', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'ict'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát đội tuyển HSG 12 (2025–2026) – Liên trường THPT TP. Đà Nẵng (Đề 1, Mã 901)

Nếu muốn trang web hiển thị tốt trên điện thoại di động, bạn cần làm gì?', '[{"key": "A", "text": "Xem trước trang web trên điện thoại trước khi xuất bản."}, {"key": "B", "text": "Chỉ chỉnh sửa nội dung văn bản."}, {"key": "C", "text": "Chỉ kiểm tra trên máy tính để bàn."}, {"key": "D", "text": "Không cần quan tâm đến giao diện di động."}]'::jsonb),
  ('e2418063-8ede-5386-9075-95424fd076ec'::uuid, '11-F-ICT', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'ict'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát đội tuyển HSG 12 (2025–2026) – Liên trường THPT TP. Đà Nẵng (Đề 1, Mã 901)

Để lấy ra danh sách các bản nhạc gồm `tenBannhac`, `tenNhacsi`, dùng câu truy vấn nào sau đây là đúng? (Lưu ý: `tenBannhac` nằm trong bảng `bannhac`, `tenNhacsi` nằm trong bảng `nhacsi`).', '[{"key": "A", "text": "`SELECT bannhac.tenBannhac, nhacsi.tenNhacsi FROM bannhac INNER JOIN nhacsi ON bannhac.idNhacsi = nhacsi.idNhacsi`"}, {"key": "B", "text": "`SELECT bannhac.tenBannhac, nhacsi.tenNhacsi FROM bannhac INNER JOIN nhacsi ON bannhac.idBannhac = nhacsi.idNhacsi`"}, {"key": "C", "text": "`SELECT bannhac.tenBannhac, nhacsi.tenNhacsi FROM bannhac INNER JOIN nhacsi IN bannhac.idNhacsi = nhacsi.idNhacsi`"}, {"key": "D", "text": "`SELECT bannhac.tenBannhac, nhacsi.tenNhacsi FROM bannhac INNER JOIN nhacsi ON bannhac,idNhacsi = nhacsi,idNhacsi`"}]'::jsonb),
  ('718568e7-08b9-5cf7-a055-5895748f7a3a'::uuid, '10-F', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát đội tuyển HSG 12 (2025–2026) – Liên trường THPT TP. Đà Nẵng (Đề 1, Mã 901)

Chọn một trong hai ngôn ngữ Python hoặc C++ để tìm hiểu chương trình sau:

**Python**
```python
t = 0
for i in range(1, 101):
    if(i % 3 == 0 and i % 5 == 0):
        t = t + i
print(t)
```

**C++**
```cpp
#include <bits/stdc++.h>
using namespace std;
int main()
{
    int i, t = 0;
    for (i = 1; i <= 100; i++) {
        if(i % 3 == 0 and i % 5 == 0)
            t += i;
    }
    cout << t;
}
```

Đoạn chương trình trên giải bài toán nào?', '[{"key": "A", "text": "Tính tổng các số chia hết cho 3 hoặc 5 trong phạm vi từ 1 đến 101."}, {"key": "B", "text": "Tính tổng các số chia hết cho 3 hoặc 5 trong phạm vi từ 1 đến 100."}, {"key": "C", "text": "Tính tổng các số chia hết cho 3 và 5 trong phạm vi từ 1 đến 101."}, {"key": "D", "text": "Tính tổng các số chia hết cho 3 và 5 trong phạm vi từ 1 đến 100."}]'::jsonb),
  ('ea53f62a-ca72-53ec-bb75-db5f8b69850a'::uuid, '11-F-CS', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'cs'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát đội tuyển HSG 12 (2025–2026) – Liên trường THPT TP. Đà Nẵng (Đề 1, Mã 901)

Cho mảng `A = [1, 3, 4, 5, 6, 7, 9]` có thứ tự tăng dần. Thuật toán “tìm kiếm nhị phân” sẽ so sánh giá trị `k = 3` với các số nào trong mảng này để cho kết quả tìm thấy giá trị `k`?', '[{"key": "A", "text": "`1, 3`"}, {"key": "B", "text": "`5, 1, 3`"}, {"key": "C", "text": "`5, 4, 3`"}, {"key": "D", "text": "`5, 3`"}]'::jsonb),
  ('36c645b2-519e-52c2-9a22-48422f2d2233'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát đội tuyển HSG 12 (2025–2026) – Liên trường THPT TP. Đà Nẵng (Đề 1, Mã 901)

Phương án nào sau đây nêu đúng cú pháp khai báo ngoài (ngoại tuyến) trong một đoạn mã HTML?', '[{"key": "A", "text": "`<link src = \"dulieu.css\" rel = \"stylesheet\">`"}, {"key": "B", "text": "`<link href = \"dulieu.css\" rel = \"stylesheet\">`"}, {"key": "C", "text": "`<style link = \"dulieu.css\" rel = \"stylesheet\">`"}, {"key": "D", "text": "`<css link = \"dulieu.css\" rel = \"stylesheet\">`"}]'::jsonb),
  ('359a108b-a498-5263-98f7-57eb32d9f7f2'::uuid, '11-F-CS', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'cs'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát đội tuyển HSG 12 (2025–2026) – Liên trường THPT TP. Đà Nẵng (Đề 1, Mã 901)

Thư viện chương trình giúp ích gì cho người lập trình?', '[{"key": "A", "text": "Chia sẻ các ý kiến và kinh nghiệm về viết chương trình cho người lập trình."}, {"key": "B", "text": "Người lập trình thiết kế các trường hợp kiểm thử để chạy kiểm tra các chương trình do mình viết."}, {"key": "C", "text": "Người lập trình hiểu rõ thuật toán của các chương trình trong thư viện lập trình."}, {"key": "D", "text": "Làm tăng năng suất lập trình của người lập trình: không tốn thời gian và công sức viết lại các chương trình trong thư viện lập trình."}]'::jsonb),
  ('d2448779-9459-56d8-a529-16f7d28d4457'::uuid, '11-F', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát đội tuyển HSG 12 (2025–2026) – Liên trường THPT TP. Đà Nẵng (Đề 1, Mã 901)

Bảng `banthuam`, bảng `casi` và bảng `bannhac` được viết ngắn gọn như bên dưới:
- `banthuam(idBanthuam, idBannhac, idCasi)`
- `casi(idCasi, tenCasi)`
- `bannhac(idBannhac, tenBannhac, tenNhacsi)`

Hãy cho biết các bảng trên quan hệ với nhau thông qua các trường nào?', '[{"key": "A", "text": "Bảng `banthuam` quan hệ với bảng `casi` thông qua trường `tenCasi`, bảng `banthuam` quan hệ với bảng `bannhac` thông qua trường `idBannhac`."}, {"key": "B", "text": "Bảng `banthuam` quan hệ với bảng `casi` thông qua trường `tenCasi`, bảng `banthuam` quan hệ với bảng `bannhac` thông qua trường `tenBannhac`."}, {"key": "C", "text": "Bảng `banthuam` quan hệ với bảng `casi` thông qua trường `idCasi`, bảng `banthuam` quan hệ với bảng `bannhac` thông qua trường `tenBannhac`."}, {"key": "D", "text": "Bảng `banthuam` quan hệ với bảng `casi` thông qua trường `idCasi`, bảng `banthuam` quan hệ với bảng `bannhac` thông qua trường `idBannhac`."}]'::jsonb),
  ('1bc36b00-94fc-5591-a137-2b35bbf6e8ae'::uuid, '11-F-CS', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'cs'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát đội tuyển HSG 12 (2025–2026) – Liên trường THPT TP. Đà Nẵng (Đề 1, Mã 901)

“Làm mịn dần từng bước” là kỹ thuật nào trong các phương án dưới đây?', '[{"key": "A", "text": "Duyệt quay lui."}, {"key": "B", "text": "Chia để trị."}, {"key": "C", "text": "Đệ quy."}, {"key": "D", "text": "Thiết kế từ trên xuống."}]'::jsonb),
  ('9f7697d2-90bd-5b15-b1ef-a6b67bfa30c7'::uuid, '12-F-ICT', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'ict'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát đội tuyển HSG 12 (2025–2026) – Liên trường THPT TP. Đà Nẵng (Đề 1, Mã 901)

Ở Google Sites, để thay đổi ảnh nền của phần đầu trang, em thực hiện như thế nào?', '[{"key": "A", "text": "Nháy chuột vào biểu tượng thùng rác (Xóa) và thiết lập lại ảnh nền."}, {"key": "B", "text": "Nháy chuột vào nút Đặt lại và thiết lập lại ảnh nền."}, {"key": "C", "text": "Nháy chuột vào nút Thay đổi hình ảnh và thiết lập lại ảnh nền."}, {"key": "D", "text": "Nháy chuột vào biểu tượng cây bút (Chỉnh sửa) và thiết lập lại ảnh nền."}]'::jsonb),
  ('915fd477-db5d-5a32-b449-1b732fcdfba1'::uuid, '10-F', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát đội tuyển HSG 12 (2025–2026) – Liên trường THPT TP. Đà Nẵng (Đề 1, Mã 901)

Chọn một trong hai ngôn ngữ Python hoặc C++ để tìm hiểu chương trình sau:

**Python**
```python
i = 1
d = 1
sum = 0
while i <= 10:
    sum += i
    i += d
    d += 1
print(sum)
```

**C++**
```cpp
#include <bits/stdc++.h>
using namespace std;
int main()
{
    int i = 1, d = 1, sum = 0;
    while (i <= 10)
    { sum += i;
      i += d;
      d += 1; }
    cout << sum;
}
```

Sau khi thực hiện chương trình biến `sum` nhận giá trị nào trong các giá trị sau đây?', '[{"key": "A", "text": "`30`"}, {"key": "B", "text": "`10`"}, {"key": "C", "text": "`55`"}, {"key": "D", "text": "`14`"}]'::jsonb),
  ('c1ec2412-b6e2-5eeb-a222-8a6be9b0ffdc'::uuid, '12-F', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát đội tuyển HSG 12 (2025–2026) – Liên trường THPT TP. Đà Nẵng (Đề 1, Mã 901)

Cho đoạn mã (văn bản) HTML sau, phát biểu nào cho ở dưới nhận xét đúng về đoạn mã này?

```html
<p>
<strong> Đây là đoạn văn bản quan trọng. </strong>
<p>
```', '[{"key": "A", "text": "Thẻ `<strong>` phải đặt ngoài thẻ `<p>`."}, {"key": "B", "text": "Thừa thẻ đóng `</strong>`."}, {"key": "C", "text": "Thẻ `<strong>` không được sử dụng để nhấn mạnh văn bản quan trọng."}, {"key": "D", "text": "Thiếu kí tự `/` ở thẻ `<p>` thứ hai."}]'::jsonb),
  ('79921eaa-5bd4-596d-990f-d238c7d1dbfa'::uuid, '12-F-ICT', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'ict'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát đội tuyển HSG 12 (2025–2026) – Liên trường THPT TP. Đà Nẵng (Đề 1, Mã 901)

Khi người dùng muốn thêm một bài viết chi tiết về một địa danh vào trang web, cần thực hiện bước nào sau đây?', '[{"key": "A", "text": "Không thể thêm bài viết vào trang web."}, {"key": "B", "text": "Tạo trang con và thêm nội dung vào đó."}, {"key": "C", "text": "Viết trực tiếp lên trang chủ mà không cần tạo trang con."}, {"key": "D", "text": "Chỉ cần tạo một liên kết đến trang web khác."}]'::jsonb),
  ('610b08c2-57f8-5ef8-9256-4d6195693bf9'::uuid, '11-F', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát đội tuyển HSG 12 (2025–2026) – Liên trường THPT TP. Đà Nẵng (Đề 1, Mã 901)

Bảng **Lớp** có khóa chính là `{MãLớp}`. Bảng **HọcSinh** có trường khóa ngoài `MãLớp` tham chiếu vào khóa chính của bảng **Lớp**. Để tạo mối liên kết “khóa chính-khóa ngoài” giữa bảng **Lớp** với bảng **HọcSinh**, thứ tự tạo các bảng này như thế nào sau đây?', '[{"key": "A", "text": "Tạo bảng **HọcSinh** có trường `MãLớp` là khóa ngoài. Sau đó tạo bảng **Lớp** có trường `MãLớp` là khóa chính."}, {"key": "B", "text": "Tạo bảng **Lớp** có trường `MãLớp` là khóa chính. Sau đó tạo bảng **HọcSinh** có trường `MãLớp` là khóa ngoài tham chiếu vào trường `MãLớp` của bảng **Lớp**."}, {"key": "C", "text": "Tạo bảng **HọcSinh** có trường `MãLớp` là khóa chính. Sau đó tạo bảng **Lớp** có trường `MãLớp` là khóa ngoài tham chiếu vào trường `MãLớp` của bảng **HọcSinh**."}, {"key": "D", "text": "Tạo bảng **Lớp** trước hoặc tạo bảng **HọcSinh** trước. Sau đó, khai báo khóa ngoài của bảng **HọcSinh**, rồi khai báo khóa chính của bảng **Lớp**."}]'::jsonb),
  ('b0a81a7d-4d9d-5c4a-a517-21e81f2015b2'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát đội tuyển HSG 12 (2025–2026) – Liên trường THPT TP. Đà Nẵng (Đề 1, Mã 901)

Phương án nào sau đây không phải là một cú pháp đúng của một cấu trúc trang web?', '[{"key": "A", "text": "`<html><head></head><body><p></p></body></html>`"}, {"key": "B", "text": "`<html><title><head></head></title><body></body></html>`"}, {"key": "C", "text": "`<html><head><meta></meta></head><body></body></html>`"}, {"key": "D", "text": "`<html><head><title></title></head><body></body></html>`"}]'::jsonb),
  ('592c7a97-be3c-5103-ad30-312fc2c52433'::uuid, '11-F-ICT', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'ict'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát đội tuyển HSG 12 (2025–2026) – Liên trường THPT TP. Đà Nẵng (Đề 1, Mã 901)

Tạo lập bảng `nhacsi(idNhacsi, tenNhacsi)`, `idNhacsi` kiểu `INT`, `tenNhacsi` kiểu `VARCHAR(255)`. Vậy `INT`, `VARCHAR` và `255` được khai báo ở các nhãn nào?', '[{"key": "A", "text": "`INT` và `VARCHAR` được khai báo ở nhãn Kiểu dữ liệu, `255` được khai báo ở nhãn `Length/Set`."}, {"key": "B", "text": "`INT` và `VARCHAR` được khai báo ở nhãn `Length/Set`, `255` được khai báo ở nhãn Kiểu dữ liệu."}, {"key": "C", "text": "`INT` và `VARCHAR` được khai báo ở nhãn Kiểu dữ liệu, `255` được khai báo ở nhãn `Allow NULL`."}, {"key": "D", "text": "`INT` được khai báo ở nhãn Kiểu dữ liệu, `VARCHAR` được khai báo ở nhãn `Length/Set`, `255` được khai báo ở nhãn `Allow NULL`."}]'::jsonb),
  ('2903b287-8114-5a04-b5f8-70646d70fc78'::uuid, '12-F-CS', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'cs'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát đội tuyển HSG 12 (2025–2026) – Liên trường THPT TP. Đà Nẵng (Đề 1, Mã 901)

Trong giờ học môn Vật lí, thầy giáo cho học sinh tự khám phá cách sử dụng mô phỏng về hoạt động của con lắc đơn trực tuyến miễn phí, không cần đăng kí tài khoản trên một trang web. Học sinh được yêu cầu thay đổi góc lệch ban đầu, khối lượng vật treo, chiều dài dây treo để quan sát sự thay đổi trong chuyển động và thay đổi thế năng/động năng tương ứng. Sau đây là một số ý kiến của các bạn học sinh đưa ra sau tiết học:', '[{"key": "a", "text": "Học sinh cần phải đăng kí với nhà trường để sử dụng được phần mềm mô phỏng này."}, {"key": "b", "text": "Phần mềm mô phỏng này là một ứng dụng trong lĩnh vực giáo dục."}, {"key": "c", "text": "Lựa chọn phần mềm mô phỏng này giúp kích thích sự tìm tòi, khám phá cho học sinh; dễ dàng cho nhiều học sinh cùng được thực hiện mô phỏng."}, {"key": "d", "text": "Học sinh sau khi học kiến thức về con lắc đơn sẽ biết được cách điều chỉnh theo yêu cầu và hiểu được kết quả mô phỏng."}]'::jsonb),
  ('3f519ae7-32c1-5554-9a38-418474f4674f'::uuid, '12-F', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát đội tuyển HSG 12 (2025–2026) – Liên trường THPT TP. Đà Nẵng (Đề 1, Mã 901)

Giả sử có một văn bản HTML có một số thẻ như sau:

```html
<!DOCTYPE html>
<html>
<head>
    <meta charset="utf-8">
    <title> Đề thi </title>
</head>
<body>
    <img src="Tinhoc1.jpg" alt = "Ảnh thành viên">
    <p> THI TỐT NGHIỆP THPT NĂM 2026 </p>
    <p> <strong>Đề thi môn TIN HỌC</p>
</body>
</html>
```

Một số bạn đưa ra ý kiến như sau:', '[{"key": "a", "text": "Nội dung trang Web sẽ hiển thị 1 hình ảnh (hoặc dòng chữ: Ảnh thành viên) và 2 dòng văn bản: THI TỐT NGHIỆP THPT NĂM 2026 và Đề thi môn TIN HỌC."}, {"key": "b", "text": "Vì dòng 10 bị lỗi thiếu thẻ đóng `</strong>` nên khi mở bằng trình duyệt web sẽ không hiển thị dòng thứ 2 in đậm được."}, {"key": "c", "text": "Khi bấm chuột vào dòng Đề thi môn TIN HỌC thì sẽ mở ra một trang đề thi cụ thể."}, {"key": "d", "text": "Khi mở bằng trình duyệt web thì dòng trên thanh tiêu đề là: Đề thi."}]'::jsonb),
  ('00bc687a-7ea3-5b81-9131-352089b48d2f'::uuid, '11-F-ICT', 'true_false_group'::public.question_type, 'van_dung'::public.cognitive_level, 'ict'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát đội tuyển HSG 12 (2025–2026) – Liên trường THPT TP. Đà Nẵng (Đề 1, Mã 901)

Một cơ sở dữ liệu quản lý điểm có tên là **QLDIEM**, gồm có 3 bảng sau:
- Bảng `hocsinh (idHocsinh, hoten, ngaysinh, lop, namhoc)` lưu thông tin về học sinh, gồm: id học sinh, họ tên, ngày sinh, lớp, năm học.
- Bảng `mon (idmon, tenmon, heso)` lưu thông tin môn học, gồm id môn học, tên môn học, hệ số (Toán, Ngữ văn hệ số 2, các môn khác hệ số 1).
- Bảng `diem (idHocsinh, idmon, diemTB)` lưu điểm trung bình môn, gồm: id học sinh, id môn, điểm trung bình môn.

Một số bạn học sinh đưa ra các ý kiến về việc khai thác cơ sở dữ liệu trên như sau:', '[{"key": "a", "text": "Cần phải thêm một trường mới vào bảng `hocsinh` để lưu kết quả tính điểm trung bình chung các môn (có hệ số)."}, {"key": "b", "text": "Để trích xuất bảng điểm trung bình các môn học của tất cả học sinh, câu lệnh SQL là: `SELECT hocsinh.idHocsinh, hocsinh.hoten, hocsinh.ngaysinh, hocsinh.lop, mon.tenmon, mon.heso, diem.diemTB FROM diem INNER JOIN mon ON diem.idmon = mon.idMon INNER JOIN hocsinh ON diem.idHocsinh = hocsinh.idHocsinh`"}, {"key": "c", "text": "Sử dụng câu lệnh SQL là: `SELECT * FROM diem WHERE idHocsinh = 3` để lọc ra điểm trung bình các môn của một học sinh có `idHocsinh` bằng 3."}, {"key": "d", "text": "Để nhập điểm trung bình môn Toán của một học sinh, nếu dữ liệu môn Toán đã có trong bảng `mon` và dữ liệu về học sinh đó chưa có trong bảng `hocsinh` thì thứ tự nhập là: Bước 1. Nhập dữ liệu điểm Toán vào bảng `diem`; Bước 2. Nhập dữ liệu về học sinh đó vào bảng `hocsinh`."}]'::jsonb),
  ('8fd04291-fae2-5598-902b-9d41e2ec9bbc'::uuid, '11-F-CS', 'true_false_group'::public.question_type, 'van_dung'::public.cognitive_level, 'cs'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát đội tuyển HSG 12 (2025–2026) – Liên trường THPT TP. Đà Nẵng (Đề 1, Mã 901)

Giả sử bạn có một dãy số sau: `B = [2, 5, 8, 12, 15, 18, 20, 25, 30, 40]`. Chỉ số đầu của dãy là `0`. Áp dụng thuật toán tìm kiếm nhị phân để tìm vị trí của số `18` trong dãy số này và tính số lần lặp lại của thuật toán. Một số bạn đưa ra những nhận xét sau:', '[{"key": "a", "text": "Thuật toán tìm kiếm nhị phân chỉ có thể áp dụng với dãy số đã được sắp xếp theo thứ tự giảm dần."}, {"key": "b", "text": "Lần lặp đầu tiên chỉ số giữa là `4`."}, {"key": "c", "text": "Số lần lặp để tìm số `18` là `3` lần."}, {"key": "d", "text": "Thuật toán tìm kiếm nhị phân sẽ luôn tìm thấy kết quả sau ít nhất `3` lần lặp."}]'::jsonb),
  ('92ae3e33-149c-5c71-82dd-4d364d39ed55'::uuid, '10-F', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát đội tuyển HSG 12 (2025–2026) – Liên trường THPT TP. Đà Nẵng (Đề 2 – Chính thức, Mã 901)

Cho đoạn chương trình Python sau: `a = [[1,2], [3,4]]; b = a.copy(); b[0][0] = 99; print(a)`. Khi thực hiện đoạn chương trình trên kết quả trên màn hình là:', '[{"key": "A", "text": "`[[1,2],[3,4]]`"}, {"key": "B", "text": "`[[99,2],[3,4]]`"}, {"key": "C", "text": "`[[99,2],[99,4]]`"}, {"key": "D", "text": "Lỗi"}]'::jsonb),
  ('5b1f8c5a-b57c-58fe-8d46-3d8bfeeb5468'::uuid, '10-F', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát đội tuyển HSG 12 (2025–2026) – Liên trường THPT TP. Đà Nẵng (Đề 2 – Chính thức, Mã 901)

Phương án nào sau đây là kết quả đúng khi thực hiện 2 lệnh Python sau: `a = [1,2,3,4]; print(a[-3:-1])`', '[{"key": "A", "text": "`[2,3,4]`"}, {"key": "B", "text": "`[1,2]`"}, {"key": "C", "text": "`[2,3]`"}, {"key": "D", "text": "`[3,4]`"}]'::jsonb),
  ('0552bf5f-bb51-5bc5-ae64-1ad70b846047'::uuid, '10-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát đội tuyển HSG 12 (2025–2026) – Liên trường THPT TP. Đà Nẵng (Đề 2 – Chính thức, Mã 901)

Phương án nào sau đây là kết quả đúng khi thực hiện 2 lệnh Python sau: `a = [1,2,3]; print(a[::-1])`', '[{"key": "A", "text": "`[3,2,1]`"}, {"key": "B", "text": "`[1,2,3]`"}, {"key": "C", "text": "Lỗi"}, {"key": "D", "text": "`None`"}]'::jsonb),
  ('1e0a914e-9275-5da2-87a8-10159e5e0f8c'::uuid, '10-F', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát đội tuyển HSG 12 (2025–2026) – Liên trường THPT TP. Đà Nẵng (Đề 2 – Chính thức, Mã 901)

Chọn phương án đúng. Xóa phần tử khi đang duyệt có thể:', '[{"key": "A", "text": "Lỗi cú pháp"}, {"key": "B", "text": "Bỏ sót phần tử"}, {"key": "C", "text": "Không ảnh hưởng"}, {"key": "D", "text": "Tăng tốc"}]'::jsonb),
  ('db842602-7d36-5f44-b2a6-3461dabeb393'::uuid, '11-F-CS', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'cs'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát đội tuyển HSG 12 (2025–2026) – Liên trường THPT TP. Đà Nẵng (Đề 2 – Chính thức, Mã 901)

Trong Python, cho đoạn chương trình sau:

```python
def tim_kiem(A, x):
    for i in range(len(A)):
        if A[i] == x:
            return i
    return -1
```

Nếu mảng `A = [4, 2, -1, 5, 7, 8, 53, -2, 5]` và `x = 7`, giá trị trả về của hàm `tim_kiem(A, x)` là:', '[{"key": "A", "text": "`3`"}, {"key": "B", "text": "`0`"}, {"key": "C", "text": "`4`"}, {"key": "D", "text": "`-1`"}]'::jsonb),
  ('b47b40a5-3495-5b3f-aef6-13076a9c2dcc'::uuid, '11-F-CS', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'cs'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát đội tuyển HSG 12 (2025–2026) – Liên trường THPT TP. Đà Nẵng (Đề 2 – Chính thức, Mã 901)

Phương án nào sau đây đúng về cặp số sẽ được thay đổi vị trí ở lần lặp thứ 3 khi áp dụng thuật toán “Sắp xếp Nổi bọt” vào dãy `A = [5, 3, 9, 7, 2]`?', '[{"key": "A", "text": "`(5, 2)`"}, {"key": "B", "text": "`(5, 3)`"}, {"key": "C", "text": "`(9, 7)`"}, {"key": "D", "text": "`(3, 9)`"}]'::jsonb),
  ('b92489c4-f45b-5bc8-8f42-2eb715509d16'::uuid, '10-F', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát đội tuyển HSG 12 (2025–2026) – Liên trường THPT TP. Đà Nẵng (Đề 2 – Chính thức, Mã 901)

Cho danh sách `a` không quá 100 phần tử số nguyên. Hãy xác định lỗi có thể xảy ra khi thực hiện câu lệnh sau: `tb = sum(a) / len(a)`', '[{"key": "A", "text": "Lỗi ngoại lệ."}, {"key": "B", "text": "Lỗi cú pháp."}, {"key": "C", "text": "Lỗi bộ nhớ."}, {"key": "D", "text": "Lỗi không xác định."}]'::jsonb),
  ('a57962a6-4bc5-5342-bcd5-c2a206c02584'::uuid, '10-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát đội tuyển HSG 12 (2025–2026) – Liên trường THPT TP. Đà Nẵng (Đề 2 – Chính thức, Mã 901)

Lệnh nào sau đây sẽ tạo mảng `a` là một dãy các số nguyên `4, 6, 7, 3, 2, 1`?', '[{"key": "A", "text": "`a = array([4,6,7,3,2,1])`"}, {"key": "B", "text": "`a = [4,6,7,3,2,1]`"}, {"key": "C", "text": "`a = array(''i'', [4,6,7,3,2,1])`"}, {"key": "D", "text": "`a = {4,6,7,3,2,1}`"}]'::jsonb),
  ('a28d2574-6601-52af-959f-8bdb6c11023f'::uuid, '11-F-CS', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'cs'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát đội tuyển HSG 12 (2025–2026) – Liên trường THPT TP. Đà Nẵng (Đề 2 – Chính thức, Mã 901)

Cho mảng `a = [4, 6, 9, 3, 7, 1, 2, 5]`. Theo thuật toán “Sắp xếp Nổi bọt”, sau bao nhiêu bước lặp thì mảng `a = [4, 3, 6, 1, 2, 5, 7, 9]`?', '[{"key": "A", "text": "`1`"}, {"key": "B", "text": "`2`"}, {"key": "C", "text": "`3`"}, {"key": "D", "text": "`4`"}]'::jsonb),
  ('8dda12fd-4cd6-562a-844f-b2831a362f09'::uuid, '11-F-CS', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'cs'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát đội tuyển HSG 12 (2025–2026) – Liên trường THPT TP. Đà Nẵng (Đề 2 – Chính thức, Mã 901)

Phương án nào sau đây nêu đúng độ phức tạp tốt nhất của tìm kiếm nhị phân?', '[{"key": "A", "text": "`O(1)`"}, {"key": "B", "text": "`O(n)`"}, {"key": "C", "text": "`O(log n)`"}, {"key": "D", "text": "`O(n log n)`"}]'::jsonb),
  ('e8bce01c-a316-5e46-a282-aa9d98e20a79'::uuid, '11-F', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát đội tuyển HSG 12 (2025–2026) – Liên trường THPT TP. Đà Nẵng (Đề 2 – Chính thức, Mã 901)

Kết quả hiển thị của lệnh truy vấn sau đây: `SELECT HoTen FROM HOCSINH ORDER BY DiemTB DESC LIMIT 1;`', '[{"key": "A", "text": "Học sinh đầu tiên."}, {"key": "B", "text": "Học sinh điểm thấp nhất."}, {"key": "C", "text": "Học sinh điểm cao nhất."}, {"key": "D", "text": "Tất cả học sinh."}]'::jsonb),
  ('4fb21ae3-9c80-5497-afd9-51d12fcaa547'::uuid, '11-F-ICT', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'ict'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát đội tuyển HSG 12 (2025–2026) – Liên trường THPT TP. Đà Nẵng (Đề 2 – Chính thức, Mã 901)

Mệnh đề `HAVING` của lệnh `SELECT` dùng để làm gì?', '[{"key": "A", "text": "Giới hạn số lượng bản ghi."}, {"key": "B", "text": "Chọn các nhóm sau khi đã nhóm."}, {"key": "C", "text": "Chọn các bản ghi trước khi nhóm."}, {"key": "D", "text": "Kết nối dữ liệu giữa các bảng."}]'::jsonb),
  ('fb62c425-979a-5f45-b732-e5fb14ecc464'::uuid, '11-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát đội tuyển HSG 12 (2025–2026) – Liên trường THPT TP. Đà Nẵng (Đề 2 – Chính thức, Mã 901)

Thuật ngữ “quan hệ” dùng trong cơ sở dữ liệu quan hệ là để chỉ đối tượng nào sau đây?', '[{"key": "A", "text": "Cột."}, {"key": "B", "text": "Hàng."}, {"key": "C", "text": "Bảng."}, {"key": "D", "text": "Kiểu dữ liệu."}]'::jsonb),
  ('bf841a01-3144-5d98-a28a-58a368876c96'::uuid, '11-F', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát đội tuyển HSG 12 (2025–2026) – Liên trường THPT TP. Đà Nẵng (Đề 2 – Chính thức, Mã 901)

Giả sử một CSDL **QLHS** gồm 03 bảng như sau:
- `HOCSINH(MaHS, HoTen, Lop, NgaySinh, DiemTB)`
- `MONHOC(MaMH, TenMH, SoTiet)`
- `KETQUA(MaHS, MaMH, Diem)`

Kết quả hiển thị của lệnh truy vấn sau đây:

```sql
SELECT HoTen, TenMH, Diem FROM HOCSINH, MONHOC, KETQUA
WHERE HOCSINH.MaHS = KETQUA.MaHS AND MONHOC.MaMH = KETQUA.MaMH;
```', '[{"key": "A", "text": "Liệt kê và đếm số học sinh theo từng môn học."}, {"key": "B", "text": "Liệt kê môn học theo từng học sinh."}, {"key": "C", "text": "Liệt kê kết quả học tập từng học sinh theo môn."}, {"key": "D", "text": "Liệt kê kết quả học tập của từng học sinh."}]'::jsonb),
  ('091f21e5-f99b-50be-a2f7-6c0227a28f5f'::uuid, '11-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát đội tuyển HSG 12 (2025–2026) – Liên trường THPT TP. Đà Nẵng (Đề 2 – Chính thức, Mã 901)

Phương án nào sau đây là phù hợp nhất để trả lời cho câu hỏi: *“Tại sao trong mô hình CSDL quan hệ, dữ liệu được chia thành nhiều bảng?”*', '[{"key": "A", "text": "Để dễ dàng truy xuất giữa các bảng."}, {"key": "B", "text": "Để tránh dư thừa dữ liệu."}, {"key": "C", "text": "Để giúp truy xuất thông tin từ CSDL dễ dàng và nhanh hơn."}, {"key": "D", "text": "Để lưu trữ và quản lí CSDL dễ dàng hơn."}]'::jsonb),
  ('447601d5-0476-5305-b418-60a212b94362'::uuid, '12-A', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát đội tuyển HSG 12 (2025–2026) – Liên trường THPT TP. Đà Nẵng (Đề 2 – Chính thức, Mã 901)

Phương án nào sau đây liệt kê các đặc trưng cơ bản của AI?', '[{"key": "A", "text": "Khả năng học, hiểu ngôn ngữ, suy luận, nhận thức và giải quyết vấn đề."}, {"key": "B", "text": "Khả năng học, dịch ngôn ngữ, suy luận, nhận thức và giải quyết vấn đề."}, {"key": "C", "text": "Khả năng học, hiểu ngôn ngữ, suy luận, lưu dữ liệu và giải quyết vấn đề."}, {"key": "D", "text": "Khả năng học, hiểu ngôn ngữ, suy luận, lưu dữ liệu và phản ứng nhanh."}]'::jsonb),
  ('b33fb695-953c-58ec-92b1-42ef48ce18ab'::uuid, '12-B', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát đội tuyển HSG 12 (2025–2026) – Liên trường THPT TP. Đà Nẵng (Đề 2 – Chính thức, Mã 901)

Đặc tính nào sau đây là một trong các ưu điểm của giao thức TCP/IP?', '[{"key": "A", "text": "Khả năng đối phó với độ trễ."}, {"key": "B", "text": "Khả năng kiểm soát luồng."}, {"key": "C", "text": "Khả năng hỗ trợ đa phương tiện."}, {"key": "D", "text": "Hiệu suất trong môi trường yêu cầu thời gian thực."}]'::jsonb),
  ('cb3c320c-3130-5a9e-8e9b-a5085cffaa12'::uuid, '12-B', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát đội tuyển HSG 12 (2025–2026) – Liên trường THPT TP. Đà Nẵng (Đề 2 – Chính thức, Mã 901)

Một bạn học sinh cần thiết lập máy tính của mình thành máy cung cấp dịch vụ in cho các máy tính của các bạn khác trong phòng máy. Các bước cần thực hiện bao gồm:
- Bước 1: Kết nối máy tính với máy in.
- Bước 2: ....................................................
- Bước 3: Kết nối mạng.
- Bước 4: In thử từ máy tính khác trong mạng.

Phương án nào sau đây là phù hợp để điền vào bước 2?', '[{"key": "A", "text": "Chia sẻ thư mục."}, {"key": "B", "text": "Cấu hình chia sẻ máy in."}, {"key": "C", "text": "Tìm máy in trong mạng."}, {"key": "D", "text": "Thêm máy in."}]'::jsonb),
  ('2a9cb2af-c603-5b87-a8e1-95f242cc29a6'::uuid, '12-D', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát đội tuyển HSG 12 (2025–2026) – Liên trường THPT TP. Đà Nẵng (Đề 2 – Chính thức, Mã 901)

Khi tham gia khóa học trực tuyến, bạn Lan nhận thấy một số trường hợp học liệu không được cập nhật hoặc không đảm bảo về chất lượng giảng dạy. Phương án nào sau đây thể hiện nhược điểm chính của việc tham gia khoá học trực tuyến trong trường hợp này?', '[{"key": "A", "text": "Có thể gây ra những rủi ro hoặc những điều không mong muốn trong khi làm việc nhóm."}, {"key": "B", "text": "Có thể bị mất phí hoặc bị lừa đảo trong các khoá học không chất lượng."}, {"key": "C", "text": "Gây ra nguy cơ cho việc mất kiểm soát về thông tin cá nhân và an ninh mạng trong quá trình học trực tuyến."}, {"key": "D", "text": "Có thể không đảm bảo về tính tương tác và sự hỗ trợ từ giảng viên hoặc cộng đồng học trực tuyến."}]'::jsonb),
  ('bd0827d0-7b12-5acb-8aad-4ba5bf1a320d'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát đội tuyển HSG 12 (2025–2026) – Liên trường THPT TP. Đà Nẵng (Đề 2 – Chính thức, Mã 901)

Trong ngôn ngữ HTML, để tạo một thanh trượt có giá trị từ 0 đến 10, đoạn mã nào là đúng?', '[{"key": "A", "text": "`<input type=\"text\" min=\"0\" max=\"10\">`"}, {"key": "B", "text": "`<input type=\"slider\" min=\"0\" max=\"10\">`"}, {"key": "C", "text": "`<input type=\"range\" name=\"slider\" min=\"0\" max=\"10\">`"}, {"key": "D", "text": "`<input type=\"number\" name=\"slider\" min=\"0\" max=\"10\">`"}]'::jsonb),
  ('04d96365-028c-5a87-8be9-e2e64b1edba9'::uuid, '12-F', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát đội tuyển HSG 12 (2025–2026) – Liên trường THPT TP. Đà Nẵng (Đề 2 – Chính thức, Mã 901)

Cho đoạn mã lệnh CSS như sau:

```css
p.text_blue {Color: Blue;}
#text-red {Color: red;}
```

Thẻ `p` nào sau đây có mức độ ưu tiên cao nhất khi thực hiện trên trình duyệt?', '[{"key": "A", "text": "`<p class=\"text_blue\" id=\"text_red\"> Quê hương là chùm khế ngọt </p>`"}, {"key": "B", "text": "`<p id=\"text_red\"> Quê hương là chùm khế ngọt </p>`"}, {"key": "C", "text": "`<p class=\"text_blue\"> Quê hương là chùm khế ngọt </p>`"}, {"key": "D", "text": "`<p style=\"color:green\"> Quê hương là chùm khế ngọt </p>`"}]'::jsonb),
  ('a8c9c8cb-b44a-54c9-bb79-4b74bf3febde'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát đội tuyển HSG 12 (2025–2026) – Liên trường THPT TP. Đà Nẵng (Đề 2 – Chính thức, Mã 901)

Trong CSS, cú pháp nào sau đây được dùng để tạo một `id` `Text` có chiều rộng `750px`, chiều cao `30px` và có màu đỏ?', '[{"key": "A", "text": "`#Text {height: 30 px; wdith: 750px; color:red}`"}, {"key": "B", "text": "`#Text {height: 750 px; width: 30px; color:red}`"}, {"key": "C", "text": "`#Text {height: 30 px; width: 750px; color:red}`"}, {"key": "D", "text": "`#.Text {height: 30 px; width: 750px; colour:red}`"}]'::jsonb),
  ('517ecebc-f4b1-5db7-ba71-8dc204780f6e'::uuid, '12-F', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát đội tuyển HSG 12 (2025–2026) – Liên trường THPT TP. Đà Nẵng (Đề 2 – Chính thức, Mã 901)

Trên trang web hiển thị một bảng có cấu trúc như dưới đây:

```ket-qua
<table border="1" cellspacing="0">
  <tr>
    <th rowspan="2">Họ và tên</th>
    <th colspan="3">Điểm thi</th>
  </tr>
  <tr>
    <td>Toán</td>
    <td>Lí</td>
    <td>Hoá</td>
  </tr>
</table>
```

Đoạn HTML nào sau đây là đúng để thực hiện công việc trên?', '[{"key": "A", "text": "`<table border=\"1\" cellspacing=\"0\"><tr><th rowspan=\"2\">Họ và tên</th><th colspan=\"3\">Điểm thi</th></tr><tr><td>Toán</td><td>Lí</td><td>Hoá</td></tr></table>`"}, {"key": "B", "text": "`<table border=\"1\" cellspacing=\"0\"><tr><th rowspan=\"2\">Họ và tên</th><th colspan=\"3\">Điểm thi</th></tr><tr><td>Toán</td><td>Lí</td><td>Hoá</td><td></td></tr></table>`"}, {"key": "C", "text": "`<table border=\"1\" cellspacing=\"0\"><tr><th rowspan=\"3\">Họ và tên</th><th colspan=\"2\">Điểm thi</th></tr><tr><td>Toán</td><td>Lí</td><td>Hoá</td></tr></table>`"}, {"key": "D", "text": "`<table border=\"1\" cellspacing=\"0\"><tr><th rowspan=\"3\">Họ và tên</th><th colspan=\"3\">Điểm thi</th></tr><tr><td></td><td>Toán</td><td>Lí</td><td>Hoá</td></tr></table>`"}]'::jsonb),
  ('f374a896-05a5-5057-ad54-f542b2507e63'::uuid, '12-G', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát đội tuyển HSG 12 (2025–2026) – Liên trường THPT TP. Đà Nẵng (Đề 2 – Chính thức, Mã 901)

Dữ liệu của công ty B phải thường xuyên được sao lưu dự phòng để khi gặp sự cố về phần cứng có thể khôi phục dữ liệu cho công ty, công việc đó thuộc nhóm nghề nào sau đây?', '[{"key": "A", "text": "Kĩ thuật viên công nghệ thông tin."}, {"key": "B", "text": "Kĩ sư an toàn thông tin."}, {"key": "C", "text": "Quản trị và bảo trì hệ thống."}, {"key": "D", "text": "Quản trị mạng."}]'::jsonb),
  ('4826637a-b43f-5c7a-86b0-dbe2d0605d91'::uuid, '12-D', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát đội tuyển HSG 12 (2025–2026) – Liên trường THPT TP. Đà Nẵng (Đề 2 – Chính thức, Mã 901)

Các tổ chức và cơ quan chính phủ ngày càng chú trọng đến việc tuân thủ các quy định an ninh thông tin để:', '[{"key": "A", "text": "tạo ra sự cạnh tranh trong ngành công nghiệp."}, {"key": "B", "text": "giảm thiểu rủi ro của việc bị tấn công mạng."}, {"key": "C", "text": "thúc đẩy sự phát triển của các dịch vụ du lịch."}, {"key": "D", "text": "tăng cường sức mạnh của họ trên thị trường quốc tế."}]'::jsonb),
  ('5560d681-8f06-592f-8eb8-ba3403d9b9b0'::uuid, '12-F', 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát đội tuyển HSG 12 (2025–2026) – Liên trường THPT TP. Đà Nẵng (Đề 2 – Chính thức, Mã 901)

Cho ảnh có kích thước gốc là `720x450` pixel. Chèn ảnh vào trang web bằng câu lệnh: `<img src="images/anh.png" alt="chiếc lá" width="600">`. Hỏi ảnh trong trang web có kích thước bao nhiêu?', '[{"key": "A", "text": "`600 x 375 pixels.`"}, {"key": "B", "text": "`600 x 300 pixels.`"}, {"key": "C", "text": "`600 x 360 pixels.`"}, {"key": "D", "text": "`600 x 400 pixels.`"}]'::jsonb),
  ('74ccc3c9-7bb8-5560-8af1-fd6390820f72'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát đội tuyển HSG 12 (2025–2026) – Liên trường THPT TP. Đà Nẵng (Đề 2 – Chính thức, Mã 901)

Phương án nào sau đây để khai báo `padding` cho một phần tử?', '[{"key": "A", "text": "`Padding: 10px, 20px, 30px, 40px;`"}, {"key": "B", "text": "`Padding=10px 20px 30px 40px;`"}, {"key": "C", "text": "`Padding: 10px 20px 30px 40px;`"}, {"key": "D", "text": "`10px 20px 30px 40px: padding;`"}]'::jsonb),
  ('62671b59-eacb-52e3-b850-014f8042b8ab'::uuid, '12-F', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát đội tuyển HSG 12 (2025–2026) – Liên trường THPT TP. Đà Nẵng (Đề 2 – Chính thức, Mã 901)

Khai báo nào sau đây là đúng để liên kết với một tệp CSS bên ngoài?', '[{"key": "A", "text": "`<link href=\"mau.css\" rel=\"stylesheet\">`"}, {"key": "B", "text": "`<a href=\"mau.css\" rel=\"stylesheet\">`"}, {"key": "C", "text": "`<link href=\"mau.html\" rel=\"stylesheet\">`"}, {"key": "D", "text": "`<scrip src=\"mau.css\" value=\"stylesheet\">`"}]'::jsonb),
  ('2640f297-c92a-548f-937e-a0a9276acc9f'::uuid, '12-F-CS', 'mcq'::public.question_type, 'biet'::public.cognitive_level, 'cs'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát đội tuyển HSG 12 (2025–2026) – Liên trường THPT TP. Đà Nẵng (Đề 2 – Chính thức, Mã 901)

Phương án nào sau đây là giai đoạn đầu của quy trình Khoa học dữ liệu?', '[{"key": "A", "text": "Thu thập dữ liệu."}, {"key": "B", "text": "Xác định vấn đề."}, {"key": "C", "text": "Chuẩn bị dữ liệu."}, {"key": "D", "text": "Đánh giá."}]'::jsonb),
  ('f6944b5f-c0f7-5179-a5d8-6f935ad25a12'::uuid, '12-F', 'mcq'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát đội tuyển HSG 12 (2025–2026) – Liên trường THPT TP. Đà Nẵng (Đề 2 – Chính thức, Mã 901)

Tệp `style.css` có các khai báo định dạng sau:

```css
.style1 {color: red; font-size: 14px;}
.style2 {font-family: "Arial"; font-size: 14px;}
#style3 {color: red; font-size: 14px;}
#style4 {font-family: "Arial"; font-size: 14px;}
```

Áp dụng tệp `style.css` để định dạng cho phần tử `p` trong văn bản HTML. Khai báo nào sau đây được sử dụng để định dạng phần tử `p` có chữ màu đỏ và phông chữ Arial?', '[{"key": "A", "text": "`<p class=\"style3 style4\">Đoạn văn bản áp dụng tệp style.css</p>`"}, {"key": "B", "text": "`<p class=\"style1 style4\">Đoạn văn bản áp dụng tệp style.css</p>`"}, {"key": "C", "text": "`<p class=\"style2 style3\">Đoạn văn bản áp dụng tệp style.css</p>`"}, {"key": "D", "text": "`<p class=\"style1 style2\">Đoạn văn bản áp dụng tệp style.css</p>`"}]'::jsonb),
  ('1e529905-858c-5de6-9faf-5fc5bb961196'::uuid, '11-F-ICT', 'true_false_group'::public.question_type, 'van_dung'::public.cognitive_level, 'ict'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát đội tuyển HSG 12 (2025–2026) – Liên trường THPT TP. Đà Nẵng (Đề 2 – Chính thức, Mã 901)

Cho CSDL **Mymusic** gồm các bảng dữ liệu:
- `Casi (idCasi, tenCasi)`
- `Nhacsi (idNhacsi, tenNhacsi)`
- `Bannhac (idBannhac, tenBannhac, idNhacsi)`
- `Banthuam (idBanthuam, idBannhac, idCasi)`

Với các khoá như sau: `idCasi`, `idNhacsi`, `idBannhac`, `idBanthuam` là các khoá chính tương ứng của các bảng `Casi`, `Nhacsi`, `Bannhac` và `Banthuam`. `idNhacsi` là khoá ngoài của bảng `Bannhac`, `idBannhac` và `idCasi` là khoá ngoài của bảng `Banthuam`.

Một nhân viên nhập truy vấn sau để tìm danh sách các bản nhạc mà ca sĩ Trần Khánh đã từng thu âm:

```sql
SELECT tenBannhac
FROM Bannhac
JOIN Banthuam ON Bannhac.idBannhac = Banthuam.idBannhac
JOIN Casi ON Banthuam.idCasi = Casi.idCasi
WHERE Casi.tenCasi = ''Trần Khánh'';
```

Nhận định sau đúng hay sai?', '[{"key": "a", "text": "Truy vấn trên sẽ hiển thị danh sách các bản nhạc mà ca sĩ Trần Khánh đã từng thu âm."}, {"key": "b", "text": "Nếu trong bảng `Casi` không có ca sĩ tên Trần Khánh, khi truy vấn sẽ thông báo lỗi."}, {"key": "c", "text": "Nếu ca sĩ Trần Khánh thu âm nhiều bản nhạc, truy vấn có thể trả về nhiều dòng kết quả."}, {"key": "d", "text": "Nếu thay `WHERE Casi.tenCasi = ''Trần Khánh''` bằng `WHERE Casi.tenCasi LIKE \"Trần Khánh%\";` thì kết quả nhận được vẫn không thay đổi."}]'::jsonb),
  ('b4226262-30e0-572c-8ca9-174a68362102'::uuid, '11-F-CS', 'true_false_group'::public.question_type, 'van_dung'::public.cognitive_level, 'cs'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát đội tuyển HSG 12 (2025–2026) – Liên trường THPT TP. Đà Nẵng (Đề 2 – Chính thức, Mã 901)

Sau khi học lập trình Python, một bạn học sinh viết đoạn mã như sau:

```python
def tim(a, k):
    n = len(a)
    i = n - 1
    while i >= 0:
        if a[i] == k:
            return i
        else:
            i = i - 1
    return n

a = [4, 2, 6, 5, 6, 7, 1]
k = int(input("nhập k="))
i = tim(a, k)
print(i)
```

Thầy giáo chiếu chương trình của bạn lên màn hình và đưa ra một số nhận định như sau:', '[{"key": "a", "text": "Biến `a` có chỉ số bắt đầu từ `1`."}, {"key": "b", "text": "Khi nhập vào số `9` thì `i` có giá trị `7`."}, {"key": "c", "text": "Nếu thay dòng 3 và 4 bằng lệnh `for i in range(n):` thì khi nhập vào số `6` kết quả vẫn không thay đổi."}, {"key": "d", "text": "Hàm `tim` có độ phức tạp là `O(n²)`."}]'::jsonb),
  ('bb308a87-81b5-5190-8af9-a3daa60a576c'::uuid, '12-F-CS', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'cs'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát đội tuyển HSG 12 (2025–2026) – Liên trường THPT TP. Đà Nẵng (Đề 2 – Chính thức, Mã 901)

Một nhóm bác sĩ đang nghiên cứu sự tác động của các phương pháp điều trị ung thư trên mô phỏng cơ thể người trước khi thực hiện thử nghiệm lâm sàng. Với vấn đề nêu trên, một số học sinh đưa ra ý kiến sau:', '[{"key": "a", "text": "Mô phỏng trong y tế có thể giúp mô phỏng các phản ứng của cơ thể người đối với thuốc mà không cần thực hiện thử nghiệm trên người."}, {"key": "b", "text": "Phần mềm mô phỏng có thể thay thế hoàn toàn việc thử nghiệm trên người trong các nghiên cứu y tế."}, {"key": "c", "text": "Mô phỏng trong y tế chỉ có thể mô phỏng các bệnh đơn giản và không thể áp dụng cho các bệnh phức tạp như ung thư."}, {"key": "d", "text": "Mô phỏng giúp đánh giá các phương pháp điều trị để xác định phương pháp an toàn và hiệu quả trước khi thực hiện thử nghiệm trên người."}]'::jsonb),
  ('8c1e8082-a3ae-5a75-935b-cbd7ce744e6e'::uuid, '12-F', 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, 'common'::public.topic_track, '> 🏛️ **Nguồn:** Khảo sát đội tuyển HSG 12 (2025–2026) – Liên trường THPT TP. Đà Nẵng (Đề 2 – Chính thức, Mã 901)

Trong tiết học, các bạn học sinh đang báo cáo về nội dung tạo biểu mẫu là một khung đăng nhập. Sản phẩm như hình dưới đây:

```ket-qua
<form>
  <div style="text-align:center; font-weight:bold;">Thông tin đăng nhập</div>
  <p><label>Username: <input type="text"></label></p>
  <p><label>Password: <input type="password"></label> <input type="submit" value="Đăng nhập"></p>
</form>
```

Một học sinh đưa ra nhận định sau:', '[{"key": "a", "text": "Khung nhập dữ liệu của Username được thực hiện bởi lệnh `<input type=\"text\">`."}, {"key": "b", "text": "Giá trị của thuộc tính `for` trong `label` và giá trị thuộc tính `id` trong thẻ `input` giống nhau để người dùng nhấn vào nhãn sẽ chuyển con trỏ văn bản vào vùng nhập liệu."}, {"key": "c", "text": "Khi nhấn vào nút Đăng nhập, các thông tin đăng nhập sẽ được gửi đến máy chủ để xử lí thông qua `action` và `method`."}, {"key": "d", "text": "Đoạn mã HTML sau đây thực hiện đúng định dạng biểu mẫu trên: `<from><h1>Thông tin đăng nhập</h1><label for=\"usename\">Username:</label><input type=\"text\" id=\"usename\" name=\"Usename\"><br><label for=\"matkhau\">password:</label><input type=\"Password\" id=\"matkhau\" name=\"matkhau\"><input type=\"submit\" name=\"dangki\" value=\"Đăng nhập\"></from>`"}]'::jsonb)
) AS v(id, topic_code, question_type, cognitive_level, track, content_md, options)
JOIN public.topics t ON t.code = v.topic_code
ON CONFLICT (id) DO NOTHING;

INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
VALUES
  ('6ec8df52-7f57-5bac-8ede-f97d8113e776'::uuid, '{"answer": "B"}'::jsonb, 'Đáp án đúng là **B**: Sắp xếp nổi bọt gồm hai vòng lặp lồng nhau duyệt qua mảng `n` phần tử nên độ phức tạp thời gian trường hợp xấu nhất là `O(n²)`.'),
  ('4f521af6-699e-5010-b53c-c43df723f567'::uuid, '{"answer": "C"}'::jsonb, 'Đáp án đúng theo đáp án đề khảo sát là **C**: Nhu cầu nhân lực Quản trị và bảo trì hệ thống gắn với yêu cầu hiện đại hóa, tự động hóa quản trị hệ thống và giảm thiểu lỗi do con người.'),
  ('5d89f5f2-aa80-519d-b84f-b02dc7059f25'::uuid, '{"answer": "B"}'::jsonb, 'Đáp án đúng là **B**: Chuyên gia phân tích thiết kế hệ thống chịu trách nhiệm khảo sát yêu cầu, phân tích và lập kế hoạch/thiết kế kiến trúc cho hệ thống thông tin.'),
  ('0cef318b-e0a4-592b-801a-00a946d07b0d'::uuid, '{"answer": "C"}'::jsonb, 'Đáp án đúng là **C**: Sắp xếp chèn dịch các phần tử lớn hơn `a[i]` sang phải và đặt `a[i]` ngay sau phần tử `a[j] <= a[i]` (hoặc đầu dãy nếu mọi phần tử đều lớn hơn).'),
  ('095cea64-321f-5077-a69b-c34eec4df0e2'::uuid, '{"answer": "C"}'::jsonb, 'Đáp án đúng là **C**: Chỉ số danh sách trong Python bắt đầu từ `0`, nên phần tử thứ 2 nằm ở chỉ số `1` (`A[1]`).'),
  ('bf478fa0-98a1-5d72-9c7c-4fc4d146d4ca'::uuid, '{"answer": "B"}'::jsonb, 'Đáp án đúng là **B**: Thuộc tính `AUTO_INCREMENT` tự động tăng số nguyên mỗi khi thêm bản ghi mới, thường dùng cho khóa chính kiểu `INT`.'),
  ('0d418a35-8345-5d11-8c0d-545990283b77'::uuid, '{"answer": "C"}'::jsonb, 'Đáp án đúng là **C**: Vì máy in C kết nối trực tiếp vào máy tính A và được chia sẻ qua máy A, nên khi máy tính A tắt đi thì máy B không thể gửi lệnh in tới C.'),
  ('6ba8c3ad-050a-522b-a09d-d8461c63d1b1'::uuid, '{"answer": "A"}'::jsonb, 'Đáp án đúng là **A**: Mỗi octet trong địa chỉ IPv4 chỉ nhận giá trị nguyên từ `0` đến `255`, nên `256` không hợp lệ.'),
  ('df20abbb-8666-59bb-822d-997f207aaa05'::uuid, '{"answer": "A"}'::jsonb, 'Đáp án đúng là **A**: Ô nhập mật khẩu ẩn kí tự dùng thẻ `<input type="password">`.'),
  ('4bbca325-d862-577d-8eb1-af1a6cd9f941'::uuid, '{"answer": "B"}'::jsonb, 'Đáp án đúng là **B**: Mỗi bước lặp chia nguyên `n` cho `10` (bỏ đi chữ số cuối) và tăng `k` lên `1` cho đến khi `n == 0`, nên `k` đếm số chữ số có nghĩa của `n`.'),
  ('8b419158-9644-54a7-8091-535a5ca8a9f7'::uuid, '{"answer": "C"}'::jsonb, 'Đáp án đúng là **C**: Chatbot sử dụng xử lý ngôn ngữ tự nhiên (một lĩnh vực của Trí tuệ nhân tạo) để hiểu câu hỏi và giao tiếp với khách hàng.'),
  ('5c3c1a48-9633-597f-a81a-f553ce087fa9'::uuid, '{"answer": "C"}'::jsonb, 'Đáp án đúng là **C**: `18 // 4 = 4`, nên `3 + 4 - 5 + 4 = 6`. Vì `6` thuộc danh sách `A` nên biểu thức trả về `True`.'),
  ('5dd89b81-3106-5d56-8055-4f14b36a0f37'::uuid, '{"answer": "D"}'::jsonb, 'Đáp án đúng là **D**: Sử dụng phần mềm bẻ khóa (không có bản quyền) cho công việc tại cơ quan là hành vi xâm phạm quyền tác giả theo Luật Sở hữu trí tuệ.'),
  ('27d4d512-0023-5f48-b96d-71747df899d1'::uuid, '{"answer": "D"}'::jsonb, 'Đáp án đúng là **D**: Router (bộ định tuyến) kết nối các mạng khác nhau và tìm đường đi (định tuyến) đưa gói tin đến đúng địa chỉ đích.'),
  ('3d5dd395-33eb-56f2-8f32-3805ade806d6'::uuid, '{"answer": "C"}'::jsonb, 'Đáp án đúng là **C**: Dùng thẻ tiêu đề `<h1>`, màu đỏ `style="color:red"` và nhấn mạnh in đậm bằng `<strong>`.'),
  ('2a465fc6-2b75-5c4a-a092-8ea0f47afb8a'::uuid, '{"answer": "A"}'::jsonb, 'Đáp án đúng là **A**: Cần sử dụng chế độ xem trước (Preview) trên màn hình điện thoại trước khi xuất bản để kịp thời điều chỉnh bố cục.'),
  ('e2418063-8ede-5386-9075-95424fd076ec'::uuid, '{"answer": "A"}'::jsonb, 'Đáp án đúng là **A**: Kết nối hai bảng `bannhac` và `nhacsi` bằng `INNER JOIN ... ON` theo cặp khóa ngoài `bannhac.idNhacsi = nhacsi.idNhacsi`.'),
  ('718568e7-08b9-5cf7-a055-5895748f7a3a'::uuid, '{"answer": "D"}'::jsonb, 'Đáp án đúng là **D**: `range(1, 101)` duyệt `i` từ `1` đến `100`, điều kiện `and` yêu cầu đồng thời chia hết cho 3 và 5.'),
  ('ea53f62a-ca72-53ec-bb75-db5f8b69850a'::uuid, '{"answer": "D"}'::jsonb, 'Đáp án đúng là **D**: Lần 1 `mid = (0 + 6) // 2 = 3` → so sánh với `A[3] = 5` (vì `3 < 5` thu hẹp về `[0..2]`). Lần 2 `mid = (0 + 2) // 2 = 1` → so sánh với `A[1] = 3` (tìm thấy). Vậy so sánh với `5, 3`.'),
  ('36c645b2-519e-52c2-9a22-48422f2d2233'::uuid, '{"answer": "B"}'::jsonb, 'Đáp án đúng là **B**: Liên kết tệp CSS ngoài dùng thẻ `<link href="..." rel="stylesheet">` đặt trong `<head>`.'),
  ('359a108b-a498-5263-98f7-57eb32d9f7f2'::uuid, '{"answer": "D"}'::jsonb, 'Đáp án đúng là **D**: Thư viện cung cấp sẵn các hàm/thuật toán đã kiểm chứng, giúp tái sử dụng và tăng năng suất lập trình.'),
  ('d2448779-9459-56d8-a529-16f7d28d4457'::uuid, '{"answer": "D"}'::jsonb, 'Đáp án đúng là **D**: Bảng `banthuam` chứa hai khóa ngoài là `idCasi` (tham chiếu `casi.idCasi`) và `idBannhac` (tham chiếu `bannhac.idBannhac`).'),
  ('1bc36b00-94fc-5591-a137-2b35bbf6e8ae'::uuid, '{"answer": "D"}'::jsonb, 'Đáp án đúng là **D**: Kỹ thuật thiết kế từ trên xuống (top-down) còn gọi là làm mịn dần từng bước, chia bài toán lớn thành các bài toán con đơn giản hơn.'),
  ('9f7697d2-90bd-5b15-b1ef-a6b67bfa30c7'::uuid, '{"answer": "C"}'::jsonb, 'Đáp án đúng là **C**: Rê chuột vào phần đầu trang (Header) trên Google Sites rồi chọn nút **Thay đổi hình ảnh** (Change image) để tải lên hoặc chọn ảnh nền mới.'),
  ('915fd477-db5d-5a32-b449-1b732fcdfba1'::uuid, '{"answer": "D"}'::jsonb, 'Đáp án đúng là **D**: Các bước lặp lần lượt: `i=1 → sum=1, i=2, d=2`; `i=2 → sum=3, i=4, d=3`; `i=4 → sum=7, i=7, d=4`; `i=7 → sum=14, i=11, d=5` (dừng vì `11 > 10`). Kết quả `sum = 14`.'),
  ('c1ec2412-b6e2-5eeb-a222-8a6be9b0ffdc'::uuid, '{"answer": "D"}'::jsonb, 'Đáp án đúng là **D**: Thẻ đóng đoạn văn phải viết là `</p>`, nhưng dòng cuối đang viết `<p>` (thiếu dấu `/`).'),
  ('79921eaa-5bd4-596d-990f-d238c7d1dbfa'::uuid, '{"answer": "B"}'::jsonb, 'Đáp án đúng là **B**: Để trang chủ gọn gàng và tổ chức thông tin khoa học, nên tạo trang con cho từng địa danh rồi thêm nội dung chi tiết vào đó.'),
  ('610b08c2-57f8-5ef8-9256-4d6195693bf9'::uuid, '{"answer": "B"}'::jsonb, 'Đáp án đúng là **B**: Quy tắc toàn vẹn tham chiếu yêu cầu tạo bảng cha (**Lớp** có khóa chính `MãLớp`) trước, sau đó mới tạo bảng con (**HọcSinh** có khóa ngoài `MãLớp` tham chiếu tới bảng cha).'),
  ('b0a81a7d-4d9d-5c4a-a517-21e81f2015b2'::uuid, '{"answer": "B"}'::jsonb, 'Đáp án đúng là **B**: Thẻ `<title>` phải nằm bên trong `<head>`, không thể đặt `<head>` bên trong `<title>`.'),
  ('592c7a97-be3c-5103-ad30-312fc2c52433'::uuid, '{"answer": "A"}'::jsonb, 'Đáp án đúng là **A**: Trong HeidiSQL, kiểu dữ liệu (`INT`, `VARCHAR`) chọn ở cột **Kiểu dữ liệu (Data type)**, còn độ dài tối đa `255` nhập ở cột **`Length/Set`**.'),
  ('2903b287-8114-5a04-b5f8-70646d70fc78'::uuid, '{"a": false, "b": true, "c": true, "d": true}'::jsonb, 'a) **Sai** vì phần mềm trực tuyến miễn phí, không cần đăng kí tài khoản. b) **Đúng**. c) **Đúng**. d) **Đúng**.'),
  ('3f519ae7-32c1-5554-9a38-418474f4674f'::uuid, '{"a": true, "b": false, "c": false, "d": true}'::jsonb, 'a) **Đúng**: có 1 `<img>` (alt là Ảnh thành viên) và 2 đoạn `<p>`. b) **Sai**: trình duyệt tự khắc phục lỗi thiếu `</strong>` nên chữ vẫn hiển thị in đậm. c) **Sai**: không có thẻ liên kết `<a>`. d) **Đúng**: thẻ `<title>` là `Đề thi`.'),
  ('00bc687a-7ea3-5b81-9131-352089b48d2f'::uuid, '{"a": false, "b": true, "c": true, "d": false}'::jsonb, 'a) **Sai**: điểm trung bình chung là dữ liệu tính toán được từ `diem` và `mon`, không cần lưu dư thừa trong `hocsinh`. b) **Đúng**: nối đủ 3 bảng qua `idmon` và `idHocsinh`. c) **Đúng**. d) **Sai**: phải nhập bảng cha (`hocsinh`) trước rồi mới nhập bảng con (`diem`).'),
  ('8fd04291-fae2-5598-902b-9d41e2ec9bbc'::uuid, '{"a": false, "b": true, "c": true, "d": false}'::jsonb, 'a) **Sai**: áp dụng cho dãy đã sắp xếp tăng dần hoặc giảm dần. b) **Đúng**: `(0 + 9) // 2 = 4` (`B[4] = 15`). c) **Đúng**: Lần 1 `mid=4` (`15<18` → `[5..9]`), Lần 2 `mid=7` (`25>18` → `[5..6]`), Lần 3 `mid=5` (`B[5]=18`, tìm thấy). d) **Sai**: nếu phần tử cần tìm nằm ngay ở giữa thì chỉ cần `1` lần lặp.'),
  ('92ae3e33-149c-5c71-82dd-4d364d39ed55'::uuid, '{"answer": "B"}'::jsonb, 'Đáp án đúng là **B**: `a.copy()` chỉ tạo bản sao nông (shallow copy), nên `b[0]` và `a[0]` cùng tham chiếu tới danh sách con `[1, 2]`; khi sửa `b[0][0] = 99` thì `a[0][0]` cũng thành `99`.'),
  ('5b1f8c5a-b57c-58fe-8d46-3d8bfeeb5468'::uuid, '{"answer": "C"}'::jsonb, 'Đáp án đúng là **C**: Chỉ số `-3` ứng với phần tử `2`, chỉ số `-1` ứng với `4` (không lấy cận phải), nên `a[-3:-1]` là `[2, 3]`.'),
  ('0552bf5f-bb51-5bc5-ae64-1ad70b846047'::uuid, '{"answer": "A"}'::jsonb, 'Đáp án đúng là **A**: Cắt lát với bước `-1` (`a[::-1]`) tạo danh sách đảo ngược `[3, 2, 1]`.'),
  ('1e0a914e-9275-5da2-87a8-10159e5e0f8c'::uuid, '{"answer": "B"}'::jsonb, 'Đáp án đúng là **B**: Khi xóa phần tử trong danh sách đang duyệt, các phần tử phía sau bị dồn chỉ số về trước nên dễ bị bỏ sót phần tử kế tiếp.'),
  ('db842602-7d36-5f44-b2a6-3461dabeb393'::uuid, '{"answer": "C"}'::jsonb, 'Đáp án đúng là **C**: Đếm chỉ số từ `0`: `A[0]=4, A[1]=2, A[2]=-1, A[3]=5, A[4]=7`, nên hàm trả về `4`.'),
  ('b47b40a5-3495-5b3f-aef6-13076a9c2dcc'::uuid, '{"answer": "A"}'::jsonb, 'Đáp án đúng là **A**: Lần 1: `[3, 5, 7, 2, 9]`; Lần 2: `[3, 5, 2, 7, 9]`; Lần 3: hoán đổi cặp `(5, 2)` để được `[3, 2, 5, 7, 9]`.'),
  ('b92489c4-f45b-5bc8-8f42-2eb715509d16'::uuid, '{"answer": "A"}'::jsonb, 'Đáp án đúng là **A**: Nếu danh sách `a` rỗng (`len(a) == 0`), phép chia cho `0` sẽ phát sinh lỗi ngoại lệ khi chạy (`ZeroDivisionError`).'),
  ('a57962a6-4bc5-5342-bcd5-c2a206c02584'::uuid, '{"answer": "B"}'::jsonb, 'Đáp án đúng là **B**: Trong Python cơ bản, dùng cặp ngoặc vuông `[...]` để khởi tạo danh sách/mảng `a = [4,6,7,3,2,1]`.'),
  ('a28d2574-6601-52af-959f-8bdb6c11023f'::uuid, '{"answer": "B"}'::jsonb, 'Đáp án đúng là **B**: Sau bước 1 số `9` nổi về cuối (`[4, 6, 3, 7, 1, 2, 5, 9]`); sau bước 2 số `7` nổi về áp cuối (`[4, 3, 6, 1, 2, 5, 7, 9]`).'),
  ('8dda12fd-4cd6-562a-844f-b2831a362f09'::uuid, '{"answer": "A"}'::jsonb, 'Đáp án đúng là **A**: Trường hợp tốt nhất là phần tử cần tìm nằm ngay vị trí chính giữa ở phép so sánh đầu tiên → độ phức tạp `O(1)`.'),
  ('e8bce01c-a316-5e46-a282-aa9d98e20a79'::uuid, '{"answer": "C"}'::jsonb, 'Đáp án đúng là **C**: `ORDER BY DiemTB DESC` sắp xếp điểm giảm dần và `LIMIT 1` lấy đúng 1 dòng đầu → học sinh có điểm cao nhất.'),
  ('4fb21ae3-9c80-5497-afd9-51d12fcaa547'::uuid, '{"answer": "B"}'::jsonb, 'Đáp án đúng là **B**: `WHERE` lọc bản ghi trước khi gom nhóm, còn `HAVING` lọc các nhóm sau khi đã thực hiện `GROUP BY`.'),
  ('fb62c425-979a-5f45-b732-e5fb14ecc464'::uuid, '{"answer": "C"}'::jsonb, 'Đáp án đúng là **C**: Trong mô hình CSDL quan hệ, mỗi **bảng (Table)** được gọi là một **quan hệ (Relation)**.'),
  ('bf841a01-3144-5d98-a28a-58a368876c96'::uuid, '{"answer": "C"}'::jsonb, 'Đáp án đúng là **C**: Câu lệnh nối 3 bảng theo `MaHS` và `MaMH` để xuất `HoTen`, `TenMH`, `Diem` — tức liệt kê kết quả học tập của từng học sinh theo từng môn.'),
  ('091f21e5-f99b-50be-a2f7-6c0227a28f5f'::uuid, '{"answer": "B"}'::jsonb, 'Đáp án đúng là **B**: Tách dữ liệu thành nhiều bảng liên kết qua khóa giúp tránh lặp lại (dư thừa) dữ liệu và hạn chế sai lệch khi cập nhật.'),
  ('447601d5-0476-5305-b418-60a212b94362'::uuid, '{"answer": "A"}'::jsonb, 'Đáp án đúng là **A**: 5 đặc trưng cơ bản của AI gồm: Học, Hiểu ngôn ngữ, Suy luận, Nhận thức và Giải quyết vấn đề.'),
  ('b33fb695-953c-58ec-92b1-42ef48ce18ab'::uuid, '{"answer": "B"}'::jsonb, 'Đáp án đúng là **B**: Giao thức TCP cung cấp cơ chế kiểm soát luồng, kiểm tra lỗi và truyền lại gói tin mất để đảm bảo truyền dữ liệu tin cậy.'),
  ('cb3c320c-3130-5a9e-8e9b-a5085cffaa12'::uuid, '{"answer": "B"}'::jsonb, 'Đáp án đúng là **B**: Sau khi kết nối máy tính với máy in, cần bật/cấu hình chia sẻ máy in (Share this printer) để các máy khác trong mạng LAN có thể dùng chung.'),
  ('2a9cb2af-c603-5b87-a8e1-95f242cc29a6'::uuid, '{"answer": "B"}'::jsonb, 'Đáp án đúng là **B**: Khi học liệu kém chất lượng hoặc không được kiểm chứng, người học có nguy cơ mất phí hoặc gặp các khóa học kém chất lượng/lừa đảo.'),
  ('bd0827d0-7b12-5acb-8aad-4ba5bf1a320d'::uuid, '{"answer": "C"}'::jsonb, 'Đáp án đúng là **C**: Thanh trượt trong HTML5 dùng `<input type="range" min="0" max="10">`.'),
  ('04d96365-028c-5a87-8be9-e2e64b1edba9'::uuid, '{"answer": "D"}'::jsonb, 'Đáp án đúng là **D**: Định dạng nội tuyến (`style="..."` — Inline CSS) có độ ưu tiên cao hơn cả bộ chọn `#id`, `.class` và thẻ.'),
  ('a8c9c8cb-b44a-54c9-bb79-4b74bf3febde'::uuid, '{"answer": "C"}'::jsonb, 'Đáp án đúng là **C**: Bộ chọn id dùng `#Text`, chiều cao `height: 30px`, chiều rộng `width: 750px`, màu chữ `color: red` (A sai chính tả `wdith`, B ngược chiều rộng/cao, D sai `#.Text` và `colour`).'),
  ('517ecebc-f4b1-5db7-ba71-8dc204780f6e'::uuid, '{"answer": "A"}'::jsonb, 'Đáp án đúng là **A**: Ô `Họ và tên` gộp 2 hàng (`rowspan="2"`), ô `Điểm thi` gộp 3 cột (`colspan="3"`), hàng 2 có đúng 3 ô `Toán`, `Lí`, `Hoá`.'),
  ('f374a896-05a5-5057-ad54-f542b2507e63'::uuid, '{"answer": "C"}'::jsonb, 'Đáp án đúng là **C**: Sao lưu dự phòng và khôi phục dữ liệu hệ thống là nhiệm vụ đặc trưng của nhóm nghề Quản trị và bảo trì hệ thống.'),
  ('4826637a-b43f-5c7a-86b0-dbe2d0605d91'::uuid, '{"answer": "B"}'::jsonb, 'Đáp án đúng là **B**: Tuân thủ quy định an ninh thông tin nhằm bảo vệ dữ liệu và giảm thiểu rủi ro trước các cuộc tấn công mạng.'),
  ('5560d681-8f06-592f-8eb8-ba3403d9b9b0'::uuid, '{"answer": "A"}'::jsonb, 'Đáp án đúng là **A**: Khi chỉ đặt `width="600"`, trình duyệt giữ nguyên tỉ lệ gốc: `height = 450 × (600 / 720) = 375` pixels.'),
  ('74ccc3c9-7bb8-5560-8af1-fd6390820f72'::uuid, '{"answer": "C"}'::jsonb, 'Đáp án đúng là **C**: Trong CSS, cặp thuộc tính – giá trị ngăn cách bởi dấu `:`, 4 giá trị `padding` cách nhau bởi **dấu cách** (không dùng dấu phẩy).'),
  ('62671b59-eacb-52e3-b850-014f8042b8ab'::uuid, '{"answer": "A"}'::jsonb, 'Đáp án đúng là **A**: Liên kết tệp CSS bên ngoài dùng `<link href="mau.css" rel="stylesheet">`.'),
  ('2640f297-c92a-548f-937e-a0a9276acc9f'::uuid, '{"answer": "B"}'::jsonb, 'Đáp án đúng là **B**: Giai đoạn đầu tiên của quy trình Khoa học dữ liệu là **Xác định vấn đề** (sau đó mới thu thập, làm sạch/chuẩn bị dữ liệu, phân tích mô hình và đánh giá).'),
  ('f6944b5f-c0f7-5179-a5d8-6f935ad25a12'::uuid, '{"answer": "D"}'::jsonb, 'Đáp án đúng là **D**: `.style1` và `.style2` là bộ chọn lớp (`.`), nên gán đồng thời bằng thuộc tính `class="style1 style2"` (còn `#style3`, `#style4` là `id`, không gán vào `class`).'),
  ('1e529905-858c-5de6-9faf-5fc5bb961196'::uuid, '{"a": true, "b": false, "c": true, "d": false}'::jsonb, 'a) **Đúng**: nối đúng 3 bảng `Bannhac`, `Banthuam`, `Casi` và lọc theo `tenCasi = ''Trần Khánh''`. b) **Sai**: nếu không có dữ liệu khớp, truy vấn trả về tập rỗng (0 dòng), không báo lỗi. c) **Đúng**. d) **Sai**: `LIKE ''Trần Khánh%''` còn khớp cả những ca sĩ có tên mở rộng như `Trần Khánh Vy`.'),
  ('b4226262-30e0-572c-8ca9-174a68362102'::uuid, '{"a": false, "b": true, "c": false, "d": false}'::jsonb, 'a) **Sai**: danh sách Python đánh chỉ số từ `0`. b) **Đúng**: `9` không có trong `a` nên hàm trả về `n = len(a) = 7`. c) **Sai**: hàm gốc duyệt ngược từ cuối về đầu nên tìm `6` trả về chỉ số `4`; nếu đổi thành `for i in range(n)` duyệt xuôi sẽ trả về chỉ số `2`. d) **Sai**: chỉ có 1 vòng lặp nên độ phức tạp là `O(n)`.'),
  ('bb308a87-81b5-5190-8af9-a3daa60a576c'::uuid, '{"a": true, "b": false, "c": false, "d": true}'::jsonb, 'a) **Đúng**. b) **Sai**: mô phỏng chỉ hỗ trợ nghiên cứu ban đầu, không thể thay thế hoàn toàn thử nghiệm lâm sàng trên người. c) **Sai**: mô phỏng y sinh hiện nay được ứng dụng rộng rãi cho cả các bệnh phức tạp như ung thư. d) **Đúng**.'),
  ('8c1e8082-a3ae-5a75-935b-cbd7ce744e6e'::uuid, '{"a": true, "b": true, "c": true, "d": false}'::jsonb, 'a) **Đúng**. b) **Đúng**: `for` của `<label>` trùng `id` của `<input>` giúp bấm vào nhãn tự trỏ vào ô nhập. c) **Đúng**. d) **Sai**: đoạn mã viết sai chính tả thẻ `<form>` thành `<from>` và `</from>`.')
ON CONFLICT (question_id) DO NOTHING;
