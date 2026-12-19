-- ============================================================================
-- 0026_audit_topics_and_reference_questions.sql
-- 1) Rà soát & sửa 14 câu hỏi bị phân sai chủ đề/định hướng ở cả 11 chủ đề
--    (trong đó có câu Đúng/Sai tạo biểu mẫu web bị lạc vào 10-F Python).
-- 2) Sửa 5 lỗi OCR/chính tả/trùng lặp đã phát hiện trong ngân hàng câu hỏi.
-- 3) Bổ sung 108 câu hỏi Trắc nghiệm & Đúng/Sai chuẩn hóa từ các tài liệu
--    tham khảo trong thư mục Tailieuonthi cho đủ cả 11 chủ đề.
-- Chạy lại nhiều lần an toàn (idempotent).
-- ============================================================================

-- 1) Chuyển đúng chủ đề, định hướng và gỡ lesson_id cũ không khớp ------------
-- CSDL quan hệ: điều kiện tạo liên kết giữa 2 bảng (từ 10-F)
UPDATE public.questions SET topic_id = (SELECT id FROM public.topics WHERE code = '11-F'), track = 'common'::public.topic_track, lesson_id = NULL WHERE id = 'a987470f-0627-4444-a1a3-9c074233fbe9'::uuid;
-- Phần mềm thiết kế biểu mẫu trang web Ngày hội Công nghệ (từ 10-F)
UPDATE public.questions SET topic_id = (SELECT id FROM public.topics WHERE code = '12-F-ICT'), track = 'ict'::public.topic_track, lesson_id = NULL WHERE id = 'f0da1f6b-6864-4b60-a2d2-8d5ebe1e2b53'::uuid;
-- Tính chất dịch vụ trong lĩnh vực tin học (từ 11-F)
UPDATE public.questions SET topic_id = (SELECT id FROM public.topics WHERE code = '12-G'), track = 'common'::public.topic_track, lesson_id = NULL WHERE id = '78314038-cf6e-47c6-afcf-fdaead6eeadf'::uuid;
-- Thuê chuyên viên quản trị CSDL (từ 11-F)
UPDATE public.questions SET topic_id = (SELECT id FROM public.topics WHERE code = '12-G'), track = 'common'::public.topic_track, lesson_id = NULL WHERE id = '8f6bb1c9-7e58-4446-a69a-62d23214a1ca'::uuid;
-- Khái niệm kĩ sư an toàn thông tin (từ 11-F)
UPDATE public.questions SET topic_id = (SELECT id FROM public.topics WHERE code = '12-G'), track = 'common'::public.topic_track, lesson_id = NULL WHERE id = 'ef85ff9c-5059-42fa-af86-50a726dbf229'::uuid;
-- Công việc thuộc nghề bảo mật mạng (từ 11-F)
UPDATE public.questions SET topic_id = (SELECT id FROM public.topics WHERE code = '12-G'), track = 'common'::public.topic_track, lesson_id = NULL WHERE id = 'f1bcb672-753f-4ae0-a691-d9d7e0b149be'::uuid;
-- Trang web đăng kí dự thi HSG bằng biểu mẫu (từ 11-F)
UPDATE public.questions SET topic_id = (SELECT id FROM public.topics WHERE code = '12-F-ICT'), track = 'ict'::public.topic_track, lesson_id = NULL WHERE id = '89abc59f-fd22-44b3-acb8-dff870b4f958'::uuid;
-- Câu lệnh SQL CREATE định nghĩa cấu trúc bảng (từ 11-F-CS)
UPDATE public.questions SET topic_id = (SELECT id FROM public.topics WHERE code = '11-F'), track = 'common'::public.topic_track, lesson_id = NULL WHERE id = 'd26d5487-bac2-4839-aefd-0447ed222f8b'::uuid;
-- Đơn vị lưu trữ dữ liệu 100 MB / USB 8 GB (từ 12-B)
UPDATE public.questions SET topic_id = (SELECT id FROM public.topics WHERE code = '12-A'), track = 'common'::public.topic_track, lesson_id = NULL WHERE id = '75274cfd-39bc-49a6-a640-1b72f26a7334'::uuid;
-- Công việc thuộc lĩnh vực phát triển phần mềm (từ 12-B)
UPDATE public.questions SET topic_id = (SELECT id FROM public.topics WHERE code = '12-G'), track = 'common'::public.topic_track, lesson_id = NULL WHERE id = 'c4b02674-eb0a-47d8-a13a-74a29f12e933'::uuid;
-- Phần mềm tạo website cửa hàng 3 trang (từ 12-F)
UPDATE public.questions SET topic_id = (SELECT id FROM public.topics WHERE code = '12-F-ICT'), track = 'ict'::public.topic_track, lesson_id = NULL WHERE id = '3b8e8563-9762-43f8-a96f-24a69347c5bf'::uuid;
-- Dự án tạo trang web CLB bằng phần mềm (từ 12-F)
UPDATE public.questions SET topic_id = (SELECT id FROM public.topics WHERE code = '12-F-ICT'), track = 'ict'::public.topic_track, lesson_id = NULL WHERE id = '6bf0dbe6-317b-4c6f-a602-5f4f8f438cd8'::uuid;
-- Lĩnh vực nghiên cứu phát triển AI (từ 12-F-CS)
UPDATE public.questions SET topic_id = (SELECT id FROM public.topics WHERE code = '12-A'), track = 'common'::public.topic_track, lesson_id = NULL WHERE id = '8acb8dd9-af82-4cad-adb1-4a2d898e3761'::uuid;
-- Công việc ngành Trí tuệ nhân tạo và Học máy (từ 12-F-CS)
UPDATE public.questions SET topic_id = (SELECT id FROM public.topics WHERE code = '12-G'), track = 'common'::public.topic_track, lesson_id = NULL WHERE id = 'e0790e95-8937-4246-aae7-78edc146dea5'::uuid;

-- 2) Sửa lỗi OCR / chính tả / trùng lặp đã phát hiện -------------------------
UPDATE public.questions
SET options = jsonb_build_array(
  jsonb_build_object('key', 'A', 'text', 'AA:BB:CC:DD:EE:FF'),
  jsonb_build_object('key', 'B', 'text', '00:1G:2H:3I:4J:5K'),
  jsonb_build_object('key', 'C', 'text', '00:1A:2B:3C:4D:5E'),
  jsonb_build_object('key', 'D', 'text', '01:23:45:67:89:AB')
)
WHERE id = '5f99e610-cb87-4af1-aaa5-3363ecc9289d'::uuid;
UPDATE public.questions
SET options = jsonb_set(options, '{0,text}', '"Hỏi thăm người thân quen đang bệnh nằm trong viện."'::jsonb)
WHERE id = 'ea83260c-5e32-4533-a7c5-4e05ed45744d'::uuid;
UPDATE public.questions
SET options = jsonb_set(options, '{2,text}', '"h1"'::jsonb)
WHERE id = '0f037455-8de0-4ea5-a0da-db7380c28b98'::uuid;
UPDATE public.questions
SET options = replace(options::text, 'textbox''', 'textbox')::jsonb
WHERE id = 'f0da1f6b-6864-4b60-a2d2-8d5ebe1e2b53'::uuid;
UPDATE public.questions
SET content_md = replace(content_md, 'tahor luận', 'thảo luận')
WHERE id = '6bf0dbe6-317b-4c6f-a602-5f4f8f438cd8'::uuid;
UPDATE public.questions
SET content_md = replace(content_md, 'phát phiển', 'phát triển')
WHERE id = '8acb8dd9-af82-4cad-adb1-4a2d898e3761'::uuid;
UPDATE public.questions
SET
  content_md = E'> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Lâm Đồng\n\nMột bạn học sinh viết đoạn chương trình HTML như sau:\n```html\n<ul style="list-style-type: square;">\n  <li>Môn Toán</li>\n  <li>Môn Văn</li>\n  <li>Môn Tin</li>\n  <li>Môn Tiếng Anh</li>\n</ul>\n```\nCác bạn trong lớp có một số ý kiến như sau:',
  options = jsonb_set(options, '{1,text}', '"Kí tự hiển thị đầu mỗi dòng là dấu hình vuông đặc (■)."'::jsonb)
WHERE id = 'b9a80612-016a-424f-a82f-d55aafa80082'::uuid;
UPDATE public.questions q
SET is_archived = true
WHERE q.id = '03833e2f-a86d-46ff-aa4a-2d823d8fda06'::uuid
  AND NOT EXISTS (SELECT 1 FROM public.exam_questions eq WHERE eq.question_id = q.id);

-- 3) Bổ sung 108 câu hỏi từ tài liệu tham khảo (Tailieuonthi) --------------
DO $$
DECLARE
  v_topic_id uuid;
  v_track public.topic_track;
BEGIN
  SELECT id, track INTO v_topic_id, v_track FROM public.topics WHERE code = '10-F';
  IF v_topic_id IS NOT NULL THEN
    INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
    VALUES ('19f8bb5a-8b87-480e-9061-a5034502bc7c'::uuid, v_topic_id, NULL, 'mcq'::public.question_type, 'biet'::public.cognitive_level, v_track, '> 📚 **Tài liệu tham khảo:** Ôn tập Câu lệnh lặp – Chủ đề F (Lớp 10)

Hàm `range(101)` trong Python tạo ra dãy số nguyên nào sau đây?', '[{"key":"A","text":"Từ 1 đến 101."},{"key":"B","text":"Từ 0 đến 100."},{"key":"C","text":"Từ 0 đến 101."},{"key":"D","text":"Từ 1 đến 100."}]'::jsonb, false, true, false)
    ON CONFLICT (id) DO NOTHING;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES ('19f8bb5a-8b87-480e-9061-a5034502bc7c'::uuid, '{"answer":"B"}'::jsonb, '`range(n)` sinh dãy số nguyên liên tiếp từ `0` đến `n - 1`, nên `range(101)` gồm các số từ `0` đến `100`.')
    ON CONFLICT (question_id) DO NOTHING;
  END IF;
  SELECT id, track INTO v_topic_id, v_track FROM public.topics WHERE code = '10-F';
  IF v_topic_id IS NOT NULL THEN
    INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
    VALUES ('8e050f13-e847-4377-8346-ab3cb4cf5257'::uuid, v_topic_id, NULL, 'mcq'::public.question_type, 'biet'::public.cognitive_level, v_track, '> 📚 **Tài liệu tham khảo:** Ôn tập Câu lệnh lặp – Chủ đề F (Lớp 10)

Vòng lặp `while <điều kiện>:` trong Python kết thúc khi nào?', '[{"key":"A","text":"`<điều kiện>` có giá trị bằng 0."},{"key":"B","text":"`<điều kiện>` lớn hơn 0."},{"key":"C","text":"`<điều kiện>` có giá trị đúng (True)."},{"key":"D","text":"`<điều kiện>` có giá trị sai (False)."}]'::jsonb, false, true, false)
    ON CONFLICT (id) DO NOTHING;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES ('8e050f13-e847-4377-8346-ab3cb4cf5257'::uuid, '{"answer":"D"}'::jsonb, 'Vòng lặp `while` tiếp tục thực hiện khi điều kiện đúng và dừng lại ngay khi biểu thức điều kiện nhận giá trị `False`.')
    ON CONFLICT (question_id) DO NOTHING;
  END IF;
  SELECT id, track INTO v_topic_id, v_track FROM public.topics WHERE code = '10-F';
  IF v_topic_id IS NOT NULL THEN
    INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
    VALUES ('94be3b7e-5667-465c-99f1-12ae15fe78c7'::uuid, v_topic_id, NULL, 'mcq'::public.question_type, 'hieu'::public.cognitive_level, v_track, '> 📚 **Tài liệu tham khảo:** Ôn tập Câu lệnh lặp – Chủ đề F (Lớp 10)

Cho đoạn chương trình Python:
```python
a = 5
b = 7
X = (a < b or a < 0) and (b < 0)
```
Giá trị của biến `X` là gì?', '[{"key":"A","text":"True"},{"key":"B","text":"False"},{"key":"C","text":"True hoặc False"},{"key":"D","text":"Chương trình báo lỗi"}]'::jsonb, false, true, false)
    ON CONFLICT (id) DO NOTHING;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES ('94be3b7e-5667-465c-99f1-12ae15fe78c7'::uuid, '{"answer":"B"}'::jsonb, '`a < b` là `True` nên `(a < b or a < 0)` là `True`; tuy nhiên `b < 0` là `False`, suy ra `True and False` bằng `False`.')
    ON CONFLICT (question_id) DO NOTHING;
  END IF;
  SELECT id, track INTO v_topic_id, v_track FROM public.topics WHERE code = '10-F';
  IF v_topic_id IS NOT NULL THEN
    INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
    VALUES ('3d3b655b-cc73-46ad-b841-87c1ebbb3804'::uuid, v_topic_id, NULL, 'mcq'::public.question_type, 'hieu'::public.cognitive_level, v_track, '> 📚 **Tài liệu tham khảo:** Ôn tập Xâu kí tự – Chủ đề F (Lớp 10)

Cho đoạn chương trình Python:
```python
s1 = "3986443"
s2 = ""
for ch in s1:
    if int(ch) % 2 == 0:
        s2 = s2 + ch
print(s2)
```
Kết quả in ra màn hình là:', '[{"key":"A","text":"3986443"},{"key":"B","text":"8644"},{"key":"C","text":"39864"},{"key":"D","text":"443"}]'::jsonb, false, true, false)
    ON CONFLICT (id) DO NOTHING;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES ('3d3b655b-cc73-46ad-b841-87c1ebbb3804'::uuid, '{"answer":"B"}'::jsonb, 'Vòng lặp duyệt từng kí tự chữ số của `s1` và ghép các chữ số chẵn (`8`, `6`, `4`, `4`) vào `s2`, kết quả là `"8644"`.')
    ON CONFLICT (question_id) DO NOTHING;
  END IF;
  SELECT id, track INTO v_topic_id, v_track FROM public.topics WHERE code = '10-F';
  IF v_topic_id IS NOT NULL THEN
    INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
    VALUES ('caa2d27b-f392-4eec-8c9c-968a3bcf8ee4'::uuid, v_topic_id, NULL, 'mcq'::public.question_type, 'hieu'::public.cognitive_level, v_track, '> 📚 **Tài liệu tham khảo:** Ôn tập Xâu kí tự – Chủ đề F (Lớp 10)

Cho các xâu `s = "12 34 56 ab cd de "`. Kết quả của ba lệnh sau lần lượt là gì?
```python
print(s.find(" "))
print(s.find("12"))
print(s.find("34"))
```', '[{"key":"A","text":"2, 0, 3"},{"key":"B","text":"2, 1, 3"},{"key":"C","text":"3, 5, 2"},{"key":"D","text":"1, 4, 5"}]'::jsonb, false, true, false)
    ON CONFLICT (id) DO NOTHING;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES ('caa2d27b-f392-4eec-8c9c-968a3bcf8ee4'::uuid, '{"answer":"A"}'::jsonb, 'Chỉ số xâu bắt đầu từ 0: dấu cách đầu tiên ở vị trí `2`, `"12"` ở vị trí `0`, `"34"` ở vị trí `3`.')
    ON CONFLICT (question_id) DO NOTHING;
  END IF;
  SELECT id, track INTO v_topic_id, v_track FROM public.topics WHERE code = '10-F';
  IF v_topic_id IS NOT NULL THEN
    INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
    VALUES ('7ba62658-3a45-4953-ae61-f34d7df11124'::uuid, v_topic_id, NULL, 'mcq'::public.question_type, 'hieu'::public.cognitive_level, v_track, '> 📚 **Tài liệu tham khảo:** Ôn tập Xâu kí tự – Chủ đề F (Lớp 10)

Hai lời gọi phương thức `find()` dưới đây lần lượt trả về giá trị nào?
```python
"abcdabcd".find("cd")
"abcdabcd".find("cd", 4)
```', '[{"key":"A","text":"2 và 6"},{"key":"B","text":"3 và 3"},{"key":"C","text":"2 và 2"},{"key":"D","text":"2 và 7"}]'::jsonb, false, true, false)
    ON CONFLICT (id) DO NOTHING;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES ('7ba62658-3a45-4953-ae61-f34d7df11124'::uuid, '{"answer":"A"}'::jsonb, '`"cd"` xuất hiện lần đầu tại chỉ số `2`; tìm bắt đầu từ chỉ số `4` (`"abcd"`) thì `"cd"` nằm tại chỉ số `6`.')
    ON CONFLICT (question_id) DO NOTHING;
  END IF;
  SELECT id, track INTO v_topic_id, v_track FROM public.topics WHERE code = '10-F';
  IF v_topic_id IS NOT NULL THEN
    INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
    VALUES ('1e74f38d-451b-4afa-91ee-b778b5c9d09e'::uuid, v_topic_id, NULL, 'mcq'::public.question_type, 'biet'::public.cognitive_level, v_track, '> 📚 **Tài liệu tham khảo:** Ôn tập Xâu kí tự – Chủ đề F (Lớp 10)

Trong Python, phương thức nào dùng để tách một xâu thành danh sách các xâu con theo kí tự phân cách?', '[{"key":"A","text":"split()"},{"key":"B","text":"join()"},{"key":"C","text":"remove()"},{"key":"D","text":"copy()"}]'::jsonb, false, true, false)
    ON CONFLICT (id) DO NOTHING;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES ('1e74f38d-451b-4afa-91ee-b778b5c9d09e'::uuid, '{"answer":"A"}'::jsonb, '`s.split(sep)` tách xâu `s` thành danh sách các từ/xâu con; ngược lại `sep.join(list)` nối danh sách thành một xâu.')
    ON CONFLICT (question_id) DO NOTHING;
  END IF;
  SELECT id, track INTO v_topic_id, v_track FROM public.topics WHERE code = '10-F';
  IF v_topic_id IS NOT NULL THEN
    INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
    VALUES ('418da017-40d6-47cb-9fc4-685591f48d6b'::uuid, v_topic_id, NULL, 'mcq'::public.question_type, 'hieu'::public.cognitive_level, v_track, '> 📚 **Tài liệu tham khảo:** Ôn thi TN Chủ đề F – Lớp 10

Cho đoạn chương trình Python:
```python
x = 3
def f():
    global x
    x = x + 1
    print(x)
f()
print(x)
```
Hai giá trị được in ra lần lượt là:', '[{"key":"A","text":"3 và 3"},{"key":"B","text":"4 và 3"},{"key":"C","text":"4 và 4"},{"key":"D","text":"3 và 4"}]'::jsonb, false, true, false)
    ON CONFLICT (id) DO NOTHING;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES ('418da017-40d6-47cb-9fc4-685591f48d6b'::uuid, '{"answer":"C"}'::jsonb, 'Từ khóa `global x` cho phép hàm `f()` thay đổi trực tiếp biến toàn cục `x` từ `3` thành `4`, nên cả hai lệnh `print(x)` đều in `4`.')
    ON CONFLICT (question_id) DO NOTHING;
  END IF;
  SELECT id, track INTO v_topic_id, v_track FROM public.topics WHERE code = '10-F';
  IF v_topic_id IS NOT NULL THEN
    INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
    VALUES ('c86ea59f-d367-4bf5-85cc-263ebdadc5eb'::uuid, v_topic_id, NULL, 'mcq'::public.question_type, 'hieu'::public.cognitive_level, v_track, '> 📚 **Tài liệu tham khảo:** Ôn thi TN Chủ đề F – Lớp 10

Cho đoạn chương trình Python:
```python
def f(a):
    s = 0
    for x in a:
        if x % 2 == 0:
            s += x
    return s
print(f([1, 2, 3, 4, 5]))
```
Kết quả in ra là:', '[{"key":"A","text":"6"},{"key":"B","text":"9"},{"key":"C","text":"10"},{"key":"D","text":"14"}]'::jsonb, false, true, false)
    ON CONFLICT (id) DO NOTHING;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES ('c86ea59f-d367-4bf5-85cc-263ebdadc5eb'::uuid, '{"answer":"A"}'::jsonb, 'Hàm tính tổng các phần tử chẵn trong danh sách: `2 + 4 = 6`.')
    ON CONFLICT (question_id) DO NOTHING;
  END IF;
  SELECT id, track INTO v_topic_id, v_track FROM public.topics WHERE code = '10-F';
  IF v_topic_id IS NOT NULL THEN
    INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
    VALUES ('89f19b64-f585-4535-a629-fb09fe2b3aec'::uuid, v_topic_id, NULL, 'mcq'::public.question_type, 'hieu'::public.cognitive_level, v_track, '> 📚 **Tài liệu tham khảo:** Ôn thi TN Chủ đề F – Lớp 10

Cho đoạn chương trình Python:
```python
def f(a):
    b = []
    for i in range(len(a)):
        if i % 2 == 0:
            b.append(a[i])
    return b
print(f([10, 20, 30, 40, 50]))
```
Kết quả in ra là:', '[{"key":"A","text":"[20, 40]"},{"key":"B","text":"[10, 30, 50]"},{"key":"C","text":"[30, 50]"},{"key":"D","text":"[10, 20, 30]"}]'::jsonb, false, true, false)
    ON CONFLICT (id) DO NOTHING;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES ('89f19b64-f585-4535-a629-fb09fe2b3aec'::uuid, '{"answer":"B"}'::jsonb, 'Vòng lặp lấy các phần tử ở chỉ số chẵn `i = 0, 2, 4`, tương ứng với `[10, 30, 50]`.')
    ON CONFLICT (question_id) DO NOTHING;
  END IF;
  SELECT id, track INTO v_topic_id, v_track FROM public.topics WHERE code = '10-F';
  IF v_topic_id IS NOT NULL THEN
    INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
    VALUES ('9aa90bf6-49ea-44e2-b145-8cbdc124cb62'::uuid, v_topic_id, NULL, 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, v_track, '> 📚 **Tài liệu tham khảo:** Ôn thi TN Chủ đề F – Lớp 10

Cho đoạn chương trình Python:
```python
def f(a):
    s = 0
    for x in a:
        if x > 0:
            s += x
        else:
            s -= x
    return s
print(f([1, -2, 3, -4]))
```
Kết quả in ra là:', '[{"key":"A","text":"10"},{"key":"B","text":"4"},{"key":"C","text":"6"},{"key":"D","text":"8"}]'::jsonb, false, true, false)
    ON CONFLICT (id) DO NOTHING;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES ('9aa90bf6-49ea-44e2-b145-8cbdc124cb62'::uuid, '{"answer":"A"}'::jsonb, 'Với số dương cộng `x`, với số âm trừ `x` (tức cộng `|x|`): `1 + 2 + 3 + 4 = 10`.')
    ON CONFLICT (question_id) DO NOTHING;
  END IF;
  SELECT id, track INTO v_topic_id, v_track FROM public.topics WHERE code = '10-F';
  IF v_topic_id IS NOT NULL THEN
    INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
    VALUES ('a95429b0-74a1-427b-a67a-e900716bb0bb'::uuid, v_topic_id, NULL, 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, v_track, '> 📚 **Tài liệu tham khảo:** Ôn thi TN Chủ đề F – Lớp 10

Cho đoạn chương trình Python:
```python
def f(a):
    for x in a:
        if x % 2 == 0:
            return x
    return -1
print(f([1, 3, 5, 8, 10]))
```
Kết quả in ra là:', '[{"key":"A","text":"10"},{"key":"B","text":"8"},{"key":"C","text":"-1"},{"key":"D","text":"1"}]'::jsonb, false, true, false)
    ON CONFLICT (id) DO NOTHING;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES ('a95429b0-74a1-427b-a67a-e900716bb0bb'::uuid, '{"answer":"B"}'::jsonb, 'Lệnh `return x` kết thúc hàm ngay khi gặp phần tử chẵn đầu tiên trong danh sách là `8`.')
    ON CONFLICT (question_id) DO NOTHING;
  END IF;
  SELECT id, track INTO v_topic_id, v_track FROM public.topics WHERE code = '10-F';
  IF v_topic_id IS NOT NULL THEN
    INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
    VALUES ('d6397f02-c632-4da5-b45e-bd487ccdecd8'::uuid, v_topic_id, NULL, 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, v_track, '> 📚 **Tài liệu tham khảo:** Ôn thi TN Chủ đề F – Lớp 10

Cho đoạn chương trình Python sau:
```python
for i in range(2, 7):
    print(i, end=" ")
```
Xét các nhận định sau:', '[{"key":"a","text":"Vòng lặp thực hiện đúng 5 lần."},{"key":"b","text":"Giá trị lớn nhất mà biến i nhận được là 7."},{"key":"c","text":"Đoạn chương trình in ra màn hình: 2 3 4 5 6"},{"key":"d","text":"Hàm range(2, 7) không bao gồm giá trị 7."}]'::jsonb, false, true, false)
    ON CONFLICT (id) DO NOTHING;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES ('d6397f02-c632-4da5-b45e-bd487ccdecd8'::uuid, '{"a":true,"b":false,"c":true,"d":true}'::jsonb, '- **a, c, d) Đúng:** `range(2, 7)` sinh 5 số `2, 3, 4, 5, 6`.
- **b) Sai:** Giá trị lớn nhất của `i` là `6`, không phải `7`.')
    ON CONFLICT (question_id) DO NOTHING;
  END IF;
  SELECT id, track INTO v_topic_id, v_track FROM public.topics WHERE code = '10-F';
  IF v_topic_id IS NOT NULL THEN
    INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
    VALUES ('963a1b24-1ac4-4579-a5f8-b84aef6c5822'::uuid, v_topic_id, NULL, 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, v_track, '> 📚 **Tài liệu tham khảo:** Ôn thi TN Chủ đề F – Lớp 10

Cho đoạn chương trình Python sau:
```python
i = 1
while i <= 3:
    i += 1
```
Xét các nhận định sau:', '[{"key":"a","text":"Vòng lặp chạy đúng 3 lần."},{"key":"b","text":"Sau khi vòng lặp kết thúc, giá trị của biến i là 4."},{"key":"c","text":"Nếu thay điều kiện i <= 3 bằng i < 3 thì số lần lặp không thay đổi."},{"key":"d","text":"Trong vòng lặp while, điều kiện được kiểm tra trước mỗi lượt lặp."}]'::jsonb, false, true, false)
    ON CONFLICT (id) DO NOTHING;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES ('963a1b24-1ac4-4579-a5f8-b84aef6c5822'::uuid, '{"a":true,"b":true,"c":false,"d":true}'::jsonb, '- **a, b, d) Đúng:** `i` tăng `1 → 2 → 3 → 4` (3 lượt lặp), dừng khi `i = 4`.
- **c) Sai:** Thay thành `i < 3` thì vòng lặp chỉ chạy 2 lần (`i = 1, 2`).')
    ON CONFLICT (question_id) DO NOTHING;
  END IF;
  SELECT id, track INTO v_topic_id, v_track FROM public.topics WHERE code = '10-F';
  IF v_topic_id IS NOT NULL THEN
    INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
    VALUES ('a34a47d5-42bc-4de0-8539-d341689b453a'::uuid, v_topic_id, NULL, 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, v_track, '> 📚 **Tài liệu tham khảo:** Ôn thi TN Chủ đề F – Lớp 10

Cho đoạn chương trình Python sau:
```python
A = [4, 7, 2, 9]
print(A[1] + A[-2])
```
Xét các nhận định sau:', '[{"key":"a","text":"Phần tử A[1] có giá trị bằng 7."},{"key":"b","text":"Phần tử A[-2] có giá trị bằng 2."},{"key":"c","text":"Kết quả in ra màn hình là 9."},{"key":"d","text":"Trong Python, chỉ số âm dùng để truy cập phần tử tính từ đầu danh sách."}]'::jsonb, false, true, false)
    ON CONFLICT (id) DO NOTHING;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES ('a34a47d5-42bc-4de0-8539-d341689b453a'::uuid, '{"a":true,"b":true,"c":true,"d":false}'::jsonb, '- **a, b, c) Đúng:** `A[1] = 7`, `A[-2] = 2`, tổng `7 + 2 = 9`.
- **d) Sai:** Chỉ số âm (`-1, -2, ...`) đếm từ **cuối** danh sách về đầu.')
    ON CONFLICT (question_id) DO NOTHING;
  END IF;
  SELECT id, track INTO v_topic_id, v_track FROM public.topics WHERE code = '10-F';
  IF v_topic_id IS NOT NULL THEN
    INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
    VALUES ('ab761914-bd02-40c7-9a7b-335f65ddb700'::uuid, v_topic_id, NULL, 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, v_track, '> 📚 **Tài liệu tham khảo:** Ôn thi TN Chủ đề F – Lớp 10

Cho đoạn chương trình Python sau:
```python
A = [5, 10, 15, 20]
for i in range(1, len(A), 2):
    print(A[i], end=" ")
```
Xét các nhận định sau:', '[{"key":"a","text":"Các chỉ số i được duyệt lần lượt là 1 và 3."},{"key":"b","text":"Kết quả in ra màn hình là: 10 20"},{"key":"c","text":"Nếu đổi range(1, len(A), 2) thành range(len(A)) thì kết quả in ra không đổi."},{"key":"d","text":"Giá trị của biểu thức len(A) bằng 4."}]'::jsonb, false, true, false)
    ON CONFLICT (id) DO NOTHING;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES ('ab761914-bd02-40c7-9a7b-335f65ddb700'::uuid, '{"a":true,"b":true,"c":false,"d":true}'::jsonb, '- **a, b, d) Đúng:** `len(A) = 4`, bước nhảy 2 nên `i` nhận `1, 3` và in `10 20`.
- **c) Sai:** Đổi thành `range(len(A))` sẽ in tất cả 4 phần tử `5 10 15 20`.')
    ON CONFLICT (question_id) DO NOTHING;
  END IF;
  SELECT id, track INTO v_topic_id, v_track FROM public.topics WHERE code = '10-F';
  IF v_topic_id IS NOT NULL THEN
    INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
    VALUES ('b9af79ea-a368-4548-9153-99f2e41743f3'::uuid, v_topic_id, NULL, 'true_false_group'::public.question_type, 'van_dung'::public.cognitive_level, v_track, '> 📚 **Tài liệu tham khảo:** Ôn thi TN Chủ đề F – Lớp 10

Cho đoạn chương trình Python sau:
```python
A = [1, 2, 3]
i = 0
while i < len(A):
    print(A[i])
```
Xét các nhận định sau:', '[{"key":"a","text":"Đoạn chương trình bị lỗi cú pháp nên không thể chạy."},{"key":"b","text":"Chương trình rơi vào vòng lặp vô hạn và liên tục in số 1."},{"key":"c","text":"Cần bổ sung lệnh i += 1 bên trong thân vòng lặp để in hết các phần tử của A."},{"key":"d","text":"Biểu thức điều kiện i < len(A) là hợp lệ trong Python."}]'::jsonb, false, true, false)
    ON CONFLICT (id) DO NOTHING;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES ('b9af79ea-a368-4548-9153-99f2e41743f3'::uuid, '{"a":false,"b":true,"c":true,"d":true}'::jsonb, '- **a) Sai:** Không có lỗi cú pháp, đây là lỗi logic (vòng lặp vô hạn).
- **b, c, d) Đúng:** Vì `i` luôn bằng `0 < 3`, cần thêm `i += 1` để tiến dần tới điều kiện dừng.')
    ON CONFLICT (question_id) DO NOTHING;
  END IF;
  SELECT id, track INTO v_topic_id, v_track FROM public.topics WHERE code = '10-F';
  IF v_topic_id IS NOT NULL THEN
    INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
    VALUES ('5047a5d4-6d1a-40d9-921f-8d7b2a1c501e'::uuid, v_topic_id, NULL, 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, v_track, '> 📚 **Tài liệu tham khảo:** Ôn thi TN Chủ đề F – Lớp 10

Cho đoạn chương trình Python sau:
```python
def g(x):
    x = x + 1

print(g(5))
```
Xét các nhận định sau:', '[{"key":"a","text":"Chương trình in ra màn hình số 6."},{"key":"b","text":"Chương trình in ra màn hình giá trị None."},{"key":"c","text":"Hàm g(x) không có câu lệnh return trả về giá trị cụ thể."},{"key":"d","text":"Lệnh print(g(5)) gây lỗi khi thực thi."}]'::jsonb, false, true, false)
    ON CONFLICT (id) DO NOTHING;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES ('5047a5d4-6d1a-40d9-921f-8d7b2a1c501e'::uuid, '{"a":false,"b":true,"c":true,"d":false}'::jsonb, '- **b, c) Đúng:** Hàm không có `return` sẽ tự động trả về `None` nên `print(g(5))` in `None`.
- **a, d) Sai.**')
    ON CONFLICT (question_id) DO NOTHING;
  END IF;
  SELECT id, track INTO v_topic_id, v_track FROM public.topics WHERE code = '10-F';
  IF v_topic_id IS NOT NULL THEN
    INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
    VALUES ('47434360-66ae-462a-a5f6-7bbdec067d90'::uuid, v_topic_id, NULL, 'true_false_group'::public.question_type, 'van_dung'::public.cognitive_level, v_track, '> 📚 **Tài liệu tham khảo:** Ôn thi TN Chủ đề F – Lớp 10

Cho đoạn chương trình Python sau:
```python
def change(A):
    A.append(10)

B = [1, 2]
change(B)
print(B)
```
Xét các nhận định sau:', '[{"key":"a","text":"Kết quả in ra màn hình là [1, 2]."},{"key":"b","text":"Kết quả in ra màn hình là [1, 2, 10]."},{"key":"c","text":"Danh sách B bị thay đổi nội dung sau khi gọi hàm change(B)."},{"key":"d","text":"Trong Python, danh sách (list) là kiểu dữ liệu có thể thay đổi (mutable) và tham số A cùng tham chiếu tới đối tượng B."}]'::jsonb, false, true, false)
    ON CONFLICT (id) DO NOTHING;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES ('47434360-66ae-462a-a5f6-7bbdec067d90'::uuid, '{"a":false,"b":true,"c":true,"d":true}'::jsonb, '- **b, c, d) Đúng:** `A` và `B` cùng trỏ đến một đối tượng list trong bộ nhớ nên `A.append(10)` làm thay đổi trực tiếp `B` thành `[1, 2, 10]`.
- **a) Sai.**')
    ON CONFLICT (question_id) DO NOTHING;
  END IF;
  SELECT id, track INTO v_topic_id, v_track FROM public.topics WHERE code = '10-F';
  IF v_topic_id IS NOT NULL THEN
    INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
    VALUES ('09fe7635-a413-4da4-91ef-85d2c8c21fcd'::uuid, v_topic_id, NULL, 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, v_track, '> 📚 **Tài liệu tham khảo:** Ôn thi TN Chủ đề F – Lớp 10

Cho đoạn chương trình Python sau:
```python
for i in range(5):
    if i == 2:
        continue
    print(i, end=" ")
```
Xét các nhận định sau:', '[{"key":"a","text":"Kết quả in ra màn hình là: 0 1 3 4"},{"key":"b","text":"Câu lệnh continue bỏ qua các lệnh còn lại của lượt lặp hiện tại và chuyển sang lượt lặp kế tiếp."},{"key":"c","text":"Câu lệnh continue kết thúc hoàn toàn vòng lặp ngay khi i bằng 2."},{"key":"d","text":"Biến i lần lượt nhận 5 giá trị là 0, 1, 2, 3, 4."}]'::jsonb, false, true, false)
    ON CONFLICT (id) DO NOTHING;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES ('09fe7635-a413-4da4-91ef-85d2c8c21fcd'::uuid, '{"a":true,"b":true,"c":false,"d":true}'::jsonb, '- **a, b, d) Đúng:** Khi `i = 2`, `continue` chỉ bỏ qua `print(2)` rồi tiếp tục với `i = 3, 4`.
- **c) Sai:** Lệnh kết thúc hoàn toàn vòng lặp là `break`, không phải `continue`.')
    ON CONFLICT (question_id) DO NOTHING;
  END IF;
  SELECT id, track INTO v_topic_id, v_track FROM public.topics WHERE code = '10-F';
  IF v_topic_id IS NOT NULL THEN
    INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
    VALUES ('3c253206-254a-42e8-80e0-f4773c6ec443'::uuid, v_topic_id, NULL, 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, v_track, '> 📚 **Tài liệu tham khảo:** Ôn thi TN Chủ đề F – Lớp 10

Cho đoạn chương trình Python sau:
```python
A = [1, 2, 3, 4, 5]
print(A[1:4])
```
Xét các nhận định sau:', '[{"key":"a","text":"Kết quả in ra màn hình là [2, 3, 4]."},{"key":"b","text":"Phép cắt lát A[1:4] không bao gồm phần tử tại chỉ số 4."},{"key":"c","text":"Phép cắt lát A[1:4] lấy cả phần tử ở chỉ số 1 và phần tử ở chỉ số 4."},{"key":"d","text":"Phép cắt lát tạo ra một danh sách mới và không làm thay đổi danh sách A ban đầu."}]'::jsonb, false, true, false)
    ON CONFLICT (id) DO NOTHING;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES ('3c253206-254a-42e8-80e0-f4773c6ec443'::uuid, '{"a":true,"b":true,"c":false,"d":true}'::jsonb, '- **a, b, d) Đúng:** Cắt lát `A[start:stop]` lấy từ chỉ số `start` đến `stop - 1` (`A[1], A[2], A[3]`) và giữ nguyên `A`.
- **c) Sai.**')
    ON CONFLICT (question_id) DO NOTHING;
  END IF;
  SELECT id, track INTO v_topic_id, v_track FROM public.topics WHERE code = '10-F';
  IF v_topic_id IS NOT NULL THEN
    INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
    VALUES ('1a50eaa0-a1ee-49bb-8e67-65aa786342e6'::uuid, v_topic_id, NULL, 'true_false_group'::public.question_type, 'van_dung'::public.cognitive_level, v_track, '> 📚 **Tài liệu tham khảo:** Ôn thi TN Chủ đề F – Lớp 10

Cho đoạn chương trình Python sau:
```python
def f(A):
    for i in range(len(A)):
        A[i] += 1

B = [1, 2, 3]
f(B)
print(B)
```
Xét các nhận định sau:', '[{"key":"a","text":"Kết quả in ra màn hình là [2, 3, 4]."},{"key":"b","text":"Hàm f(A) làm tăng mỗi phần tử của danh sách ban đầu thêm 1 đơn vị."},{"key":"c","text":"Nếu thay dòng A[i] += 1 bằng lệnh i += 1 thì kết quả in ra vẫn không đổi."},{"key":"d","text":"Vòng lặp duyệt chỉ số i từ 0 đến 2."}]'::jsonb, false, true, false)
    ON CONFLICT (id) DO NOTHING;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES ('1a50eaa0-a1ee-49bb-8e67-65aa786342e6'::uuid, '{"a":true,"b":true,"c":false,"d":true}'::jsonb, '- **a, b, d) Đúng:** Gán trực tiếp `A[i] += 1` cập nhật từng phần tử của `B` thành `[2, 3, 4]`.
- **c) Sai:** Thay bằng `i += 1` chỉ tăng biến cục bộ `i`, không sửa phần tử nào trong `B`.')
    ON CONFLICT (question_id) DO NOTHING;
  END IF;
  SELECT id, track INTO v_topic_id, v_track FROM public.topics WHERE code = '11-F';
  IF v_topic_id IS NOT NULL THEN
    INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
    VALUES ('904dab05-2918-4988-8347-5ecaeb8d648f'::uuid, v_topic_id, NULL, 'mcq'::public.question_type, 'biet'::public.cognitive_level, v_track, '> 📚 **Tài liệu tham khảo:** Ôn tập CSDL quan hệ – Chủ đề F (Lớp 11)

Trong mô hình cơ sở dữ liệu quan hệ, mỗi **bản ghi (record)** tương ứng với thành phần nào của bảng?', '[{"key":"A","text":"Một hàng chứa đầy đủ thông tin về một đối tượng cụ thể."},{"key":"B","text":"Một cột thể hiện tên của một thuộc tính."},{"key":"C","text":"Toàn bộ tên các bảng có trong cơ sở dữ liệu."},{"key":"D","text":"Chỉ riêng giá trị của trường khóa ngoài."}]'::jsonb, false, true, false)
    ON CONFLICT (id) DO NOTHING;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES ('904dab05-2918-4988-8347-5ecaeb8d648f'::uuid, '{"answer":"A"}'::jsonb, 'Trong bảng dữ liệu quan hệ, mỗi hàng là một bản ghi (record) mô tả một đối tượng, còn mỗi cột là một trường (field/thuộc tính).')
    ON CONFLICT (question_id) DO NOTHING;
  END IF;
  SELECT id, track INTO v_topic_id, v_track FROM public.topics WHERE code = '11-F';
  IF v_topic_id IS NOT NULL THEN
    INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
    VALUES ('8a17d4df-c626-4cea-88f9-b399d8a423e2'::uuid, v_topic_id, NULL, 'mcq'::public.question_type, 'biet'::public.cognitive_level, v_track, '> 📚 **Tài liệu tham khảo:** Ôn tập CSDL quan hệ – Chủ đề F (Lớp 11)

Khi một bảng có nhiều khóa ứng viên khác nhau, người thiết kế CSDL thường ưu tiên chọn khóa nào làm **khóa chính**?', '[{"key":"A","text":"Khóa gồm nhiều trường nhất."},{"key":"B","text":"Khóa gồm ít trường nhất (thường là 1 trường ngắn gọn, ổn định)."},{"key":"C","text":"Bất kỳ trường nào chứa dữ liệu văn bản dài."},{"key":"D","text":"Trường cho phép để trống giá trị NULL."}]'::jsonb, false, true, false)
    ON CONFLICT (id) DO NOTHING;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES ('8a17d4df-c626-4cea-88f9-b399d8a423e2'::uuid, '{"answer":"B"}'::jsonb, 'Trong số các khóa của bảng, ta thường chọn khóa ít trường nhất (ví dụ `MaHS`, `MaSach`) làm khóa chính để tối ưu lưu trữ và liên kết.')
    ON CONFLICT (question_id) DO NOTHING;
  END IF;
  SELECT id, track INTO v_topic_id, v_track FROM public.topics WHERE code = '11-F';
  IF v_topic_id IS NOT NULL THEN
    INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
    VALUES ('d14a43be-a9c5-4c11-9e82-255ec775891c'::uuid, v_topic_id, NULL, 'mcq'::public.question_type, 'biet'::public.cognitive_level, v_track, '> 📚 **Tài liệu tham khảo:** Ôn tập CSDL quan hệ – Chủ đề F (Lớp 11)

Khái niệm **khóa ngoài (Foreign Key)** của một bảng trong CSDL quan hệ là gì?', '[{"key":"A","text":"Một trường không thuộc bất kỳ bảng nào trong CSDL."},{"key":"B","text":"Một trường hoặc nhóm trường của bảng này làm khóa chính ở một bảng khác để tạo liên kết."},{"key":"C","text":"Một mật khẩu bảo vệ tệp CSDL khi sao lưu."},{"key":"D","text":"Trường chỉ dùng để sắp xếp bảng theo bảng chữ cái."}]'::jsonb, false, true, false)
    ON CONFLICT (id) DO NOTHING;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES ('d14a43be-a9c5-4c11-9e82-255ec775891c'::uuid, '{"answer":"B"}'::jsonb, 'Khóa ngoài tham chiếu tới khóa chính của bảng khác nhằm liên kết dữ liệu giữa các bảng và đảm bảo toàn vẹn tham chiếu.')
    ON CONFLICT (question_id) DO NOTHING;
  END IF;
  SELECT id, track INTO v_topic_id, v_track FROM public.topics WHERE code = '11-F';
  IF v_topic_id IS NOT NULL THEN
    INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
    VALUES ('6f67254d-b499-49e9-a653-a4caf9c5cb5b'::uuid, v_topic_id, NULL, 'mcq'::public.question_type, 'hieu'::public.cognitive_level, v_track, '> 📚 **Tài liệu tham khảo:** Ôn tập CSDL quan hệ – Chủ đề F (Lớp 11)

Vì sao cần xác định đúng kiểu dữ liệu và phạm vi lưu trữ cho từng trường khi tạo bảng CSDL?', '[{"key":"A","text":"Để mọi cột đều bắt buộc phải lưu cùng một kiểu văn bản."},{"key":"B","text":"Để tránh lãng phí dung lượng lưu trữ và kiểm soát tính đúng đắn về mặt logic của dữ liệu nhập vào."},{"key":"C","text":"Để hệ QTCSDL tự động xóa các bản ghi cũ sau mỗi ngày."},{"key":"D","text":"Để bảng không cần phải đặt khóa chính."}]'::jsonb, false, true, false)
    ON CONFLICT (id) DO NOTHING;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES ('6f67254d-b499-49e9-a653-a4caf9c5cb5b'::uuid, '{"answer":"B"}'::jsonb, 'Chọn đúng kiểu dữ liệu (INT, DATE, VARCHAR...) giúp tiết kiệm bộ nhớ và ngăn người dùng nhập sai định dạng dữ liệu.')
    ON CONFLICT (question_id) DO NOTHING;
  END IF;
  SELECT id, track INTO v_topic_id, v_track FROM public.topics WHERE code = '11-F';
  IF v_topic_id IS NOT NULL THEN
    INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
    VALUES ('6121c49e-51c7-4db8-9020-c9d71d3a064b'::uuid, v_topic_id, NULL, 'mcq'::public.question_type, 'hieu'::public.cognitive_level, v_track, '> 📚 **Tài liệu tham khảo:** Ôn tập Ngôn ngữ truy vấn SQL – Lớp 11

Trong câu lệnh SQL `SELECT`, từ khóa `DISTINCT` được dùng để làm gì?', '[{"key":"A","text":"Sắp xếp kết quả truy vấn theo thứ tự giảm dần."},{"key":"B","text":"Loại bỏ các dòng kết quả trùng lặp, chỉ giữ lại các giá trị phân biệt."},{"key":"C","text":"Xóa vĩnh viễn các bản ghi trùng lặp khỏi bảng gốc."},{"key":"D","text":"Đếm số cột có trong bảng dữ liệu."}]'::jsonb, false, true, false)
    ON CONFLICT (id) DO NOTHING;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES ('6121c49e-51c7-4db8-9020-c9d71d3a064b'::uuid, '{"answer":"B"}'::jsonb, '`SELECT DISTINCT <cột> FROM <bảng>` lọc bỏ các giá trị trùng lặp trong kết quả hiển thị mà không sửa bảng gốc.')
    ON CONFLICT (question_id) DO NOTHING;
  END IF;
  SELECT id, track INTO v_topic_id, v_track FROM public.topics WHERE code = '11-F';
  IF v_topic_id IS NOT NULL THEN
    INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
    VALUES ('4fb5b6cd-2c2d-41ce-b494-a893a911d53e'::uuid, v_topic_id, NULL, 'mcq'::public.question_type, 'hieu'::public.cognitive_level, v_track, '> 📚 **Tài liệu tham khảo:** Ôn tập Ngôn ngữ truy vấn SQL – Lớp 11

Để cập nhật giá bán tăng thêm 10% cho các mặt hàng thuộc loại `"Sach"` trong bảng `SANPHAM(MaSP, Loai, Gia)`, câu lệnh SQL nào đúng?', '[{"key":"A","text":"UPDATE SANPHAM SET Gia = Gia * 1.1 WHERE Loai = ''Sach'';"},{"key":"B","text":"SELECT SANPHAM SET Gia = Gia * 1.1 WHERE Loai = ''Sach'';"},{"key":"C","text":"INSERT INTO SANPHAM SET Gia = Gia * 1.1 WHERE Loai = ''Sach'';"},{"key":"D","text":"ALTER TABLE SANPHAM SET Gia = Gia * 1.1 WHERE Loai = ''Sach'';"}]'::jsonb, false, true, false)
    ON CONFLICT (id) DO NOTHING;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES ('4fb5b6cd-2c2d-41ce-b494-a893a911d53e'::uuid, '{"answer":"A"}'::jsonb, 'Câu lệnh `UPDATE <bảng> SET <cột = giá trị> WHERE <điều kiện>` dùng để sửa đổi dữ liệu các bản ghi thỏa mãn điều kiện.')
    ON CONFLICT (question_id) DO NOTHING;
  END IF;
  SELECT id, track INTO v_topic_id, v_track FROM public.topics WHERE code = '11-F';
  IF v_topic_id IS NOT NULL THEN
    INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
    VALUES ('2fbd6cad-abf0-42e4-8f1a-ad85343eba8b'::uuid, v_topic_id, NULL, 'mcq'::public.question_type, 'hieu'::public.cognitive_level, v_track, '> 📚 **Tài liệu tham khảo:** Ôn tập Ngôn ngữ truy vấn SQL – Lớp 11

Câu lệnh SQL nào tìm các học sinh có điểm Toán trong đoạn từ 8 đến 10 (kể cả 8 và 10) ở bảng `DIEM(MaHS, Toan)`?', '[{"key":"A","text":"SELECT * FROM DIEM WHERE Toan BETWEEN 8 AND 10;"},{"key":"B","text":"SELECT * FROM DIEM WHERE Toan IN (8, 10);"},{"key":"C","text":"SELECT * FROM DIEM HAVING Toan = 8..10;"},{"key":"D","text":"SELECT * FROM DIEM ORDER BY Toan 8 TO 10;"}]'::jsonb, false, true, false)
    ON CONFLICT (id) DO NOTHING;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES ('2fbd6cad-abf0-42e4-8f1a-ad85343eba8b'::uuid, '{"answer":"A"}'::jsonb, 'Toán tử `BETWEEN 8 AND 10` kiểm tra giá trị nằm trong đoạn `[8, 10]`, tương đương `Toan >= 8 AND Toan <= 10`.')
    ON CONFLICT (question_id) DO NOTHING;
  END IF;
  SELECT id, track INTO v_topic_id, v_track FROM public.topics WHERE code = '11-F';
  IF v_topic_id IS NOT NULL THEN
    INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
    VALUES ('9528b670-a6b6-458c-af06-1b23d92afce7'::uuid, v_topic_id, NULL, 'mcq'::public.question_type, 'biet'::public.cognitive_level, v_track, '> 📚 **Tài liệu tham khảo:** Ôn tập Ngôn ngữ truy vấn SQL – Lớp 11

Trong SQL, nhóm lệnh nào sau đây thuộc **Ngôn ngữ định nghĩa dữ liệu (DDL)**?', '[{"key":"A","text":"CREATE TABLE, ALTER TABLE, DROP TABLE"},{"key":"B","text":"SELECT, INSERT, UPDATE"},{"key":"C","text":"GRANT, REVOKE"},{"key":"D","text":"SUM, AVG, COUNT"}]'::jsonb, false, true, false)
    ON CONFLICT (id) DO NOTHING;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES ('9528b670-a6b6-458c-af06-1b23d92afce7'::uuid, '{"answer":"A"}'::jsonb, 'DDL (Data Definition Language) gồm các lệnh tạo, sửa, xóa cấu trúc CSDL và bảng như `CREATE`, `ALTER`, `DROP`.')
    ON CONFLICT (question_id) DO NOTHING;
  END IF;
  SELECT id, track INTO v_topic_id, v_track FROM public.topics WHERE code = '11-F';
  IF v_topic_id IS NOT NULL THEN
    INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
    VALUES ('b388dc5a-cdec-4ae2-9535-b68ad4c46c09'::uuid, v_topic_id, NULL, 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, v_track, '> 📚 **Tài liệu tham khảo:** Ôn tập CSDL quan hệ – Chủ đề F (Lớp 11)

Cho CSDL quản lí âm nhạc gồm 3 bảng: `NHACSI(idNhacsi, tenNhacsi)`, `BANNHAC(idBannhac, tenBannhac, idNhacsi)` và `CASI(idCasi, tenCasi)`. Xét các phát biểu sau:', '[{"key":"a","text":"Trong bảng BANNHAC, trường idNhacsi là khóa ngoài tham chiếu tới khóa chính idNhacsi của bảng NHACSI."},{"key":"b","text":"Một nhạc sĩ có thể sáng tác nhiều bản nhạc khác nhau nên quan hệ giữa NHACSI và BANNHAC là quan hệ 1–nhiều."},{"key":"c","text":"Hai bản ghi trong bảng NHACSI có thể có cùng giá trị ở trường khóa chính idNhacsi."},{"key":"d","text":"Mỗi cột trong bảng BANNHAC chỉ lưu các giá trị có cùng một kiểu dữ liệu."}]'::jsonb, false, true, false)
    ON CONFLICT (id) DO NOTHING;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES ('b388dc5a-cdec-4ae2-9535-b68ad4c46c09'::uuid, '{"a":true,"b":true,"c":false,"d":true}'::jsonb, '- **a, b, d) Đúng.**
- **c) Sai:** Khóa chính có tính duy nhất, không cho phép hai bản ghi trùng giá trị khóa chính.')
    ON CONFLICT (question_id) DO NOTHING;
  END IF;
  SELECT id, track INTO v_topic_id, v_track FROM public.topics WHERE code = '11-F-ICT';
  IF v_topic_id IS NOT NULL THEN
    INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
    VALUES ('b4c91d79-ff91-483b-9558-73080df10fc0'::uuid, v_topic_id, NULL, 'mcq'::public.question_type, 'biet'::public.cognitive_level, v_track, '> 📚 **Tài liệu tham khảo:** Ôn tập Thực hành khai thác CSDL – Tin 11 ICT

Để kết nối và truy vấn dữ liệu từ **3 bảng** có liên kết khóa ngoài trong SQL, ta thực hiện như thế nào?', '[{"key":"A","text":"Lặp lại mệnh đề SELECT 3 lần."},{"key":"B","text":"Lặp lại mệnh đề JOIN (kèm điều kiện ON tương ứng) để nối tiếp bảng thứ ba."},{"key":"C","text":"Chỉ cần liệt kê 3 tên cột sau WHERE."},{"key":"D","text":"Không thể truy vấn quá 2 bảng trong một câu lệnh SQL."}]'::jsonb, false, true, false)
    ON CONFLICT (id) DO NOTHING;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES ('b4c91d79-ff91-483b-9558-73080df10fc0'::uuid, '{"answer":"B"}'::jsonb, 'Ta có thể nối nhiều bảng liên tiếp bằng cách dùng nhiều mệnh đề `INNER JOIN <bảng> ON <điều kiện nối>` trong cùng một câu truy vấn `SELECT`.')
    ON CONFLICT (question_id) DO NOTHING;
  END IF;
  SELECT id, track INTO v_topic_id, v_track FROM public.topics WHERE code = '11-F-ICT';
  IF v_topic_id IS NOT NULL THEN
    INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
    VALUES ('f93d7a92-a0da-4bce-8647-e47940ceac4e'::uuid, v_topic_id, NULL, 'mcq'::public.question_type, 'hieu'::public.cognitive_level, v_track, '> 📚 **Tài liệu tham khảo:** Ôn tập Thực hành khai thác CSDL – Tin 11 ICT

Để tìm danh sách các nhạc sĩ có tên **bắt đầu bằng chữ "P"** trong bảng `nhacsi(idNhacsi, tenNhacsi)`, câu lệnh SQL nào đúng?', '[{"key":"A","text":"SELECT * FROM nhacsi WHERE tenNhacsi = ''P'';"},{"key":"B","text":"SELECT * FROM nhacsi WHERE tenNhacsi LIKE ''P%'';"},{"key":"C","text":"SELECT * FROM nhacsi WHERE tenNhacsi = ''%P%'';"},{"key":"D","text":"SELECT * FROM nhacsi ORDER BY tenNhacsi;"}]'::jsonb, false, true, false)
    ON CONFLICT (id) DO NOTHING;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES ('f93d7a92-a0da-4bce-8647-e47940ceac4e'::uuid, '{"answer":"B"}'::jsonb, 'Toán tử `LIKE` kết hợp kí tự đại diện `%` (chuỗi bất kì) trong `''P%''` giúp lọc các tên bắt đầu bằng chữ `P`.')
    ON CONFLICT (question_id) DO NOTHING;
  END IF;
  SELECT id, track INTO v_topic_id, v_track FROM public.topics WHERE code = '11-F-ICT';
  IF v_topic_id IS NOT NULL THEN
    INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
    VALUES ('4f757e13-627c-4789-bfda-cfbdf896be67'::uuid, v_topic_id, NULL, 'mcq'::public.question_type, 'hieu'::public.cognitive_level, v_track, '> 📚 **Tài liệu tham khảo:** Ôn tập Thực hành khai thác CSDL – Tin 11 ICT

Cho câu lệnh SQL sau:
```sql
SELECT bannhac.tenBannhac, nhacsi.tenNhacsi
FROM bannhac
INNER JOIN nhacsi ON bannhac.idNhacsi = nhacsi.idNhacsi;
```
Câu lệnh trên thực hiện nhiệm vụ gì?', '[{"key":"A","text":"Lấy tất cả các cột của bảng bannhac."},{"key":"B","text":"Lấy tất cả các cột của bảng nhacsi."},{"key":"C","text":"Xóa các bản nhạc không có nhạc sĩ."},{"key":"D","text":"Lấy danh sách tên bản nhạc kèm tên nhạc sĩ sáng tác thông qua khóa liên kết idNhacsi."}]'::jsonb, false, true, false)
    ON CONFLICT (id) DO NOTHING;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES ('4f757e13-627c-4789-bfda-cfbdf896be67'::uuid, '{"answer":"D"}'::jsonb, 'Mệnh đề `SELECT` chỉ chọn 2 cột `tenBannhac`, `tenNhacsi` sau khi ghép hai bảng qua `idNhacsi`.')
    ON CONFLICT (question_id) DO NOTHING;
  END IF;
  SELECT id, track INTO v_topic_id, v_track FROM public.topics WHERE code = '11-F-ICT';
  IF v_topic_id IS NOT NULL THEN
    INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
    VALUES ('7d54dd75-4803-45bf-81b9-870b1048f12f'::uuid, v_topic_id, NULL, 'mcq'::public.question_type, 'biet'::public.cognitive_level, v_track, '> 📚 **Tài liệu tham khảo:** Ôn tập Thực hành khai thác CSDL – Tin 11 ICT

Trong phần mềm HeidiSQL, để nhập và chạy một câu lệnh truy vấn SQL tùy chỉnh trên CSDL đang mở, ta chuyển sang thẻ nào?', '[{"key":"A","text":"Thẻ Truy vấn (Query)"},{"key":"B","text":"Thẻ Lịch sử sao lưu (Backup)"},{"key":"C","text":"Thẻ Cài đặt hệ thống (Preferences)"},{"key":"D","text":"Thẻ Biểu đồ (Charts)"}]'::jsonb, false, true, false)
    ON CONFLICT (id) DO NOTHING;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES ('7d54dd75-4803-45bf-81b9-870b1048f12f'::uuid, '{"answer":"A"}'::jsonb, 'Thẻ **Query (Truy vấn)** trong HeidiSQL là nơi soạn thảo và nhấn `F9` để thực thi câu lệnh SQL.')
    ON CONFLICT (question_id) DO NOTHING;
  END IF;
  SELECT id, track INTO v_topic_id, v_track FROM public.topics WHERE code = '11-F-ICT';
  IF v_topic_id IS NOT NULL THEN
    INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
    VALUES ('5b5a5f66-c260-4ff4-8873-886c4e5ae5b5'::uuid, v_topic_id, NULL, 'mcq'::public.question_type, 'hieu'::public.cognitive_level, v_track, '> 📚 **Tài liệu tham khảo:** Ôn tập Thực hành khai thác CSDL – Tin 11 ICT

Trong HeidiSQL, thao tác sao lưu (Export database as SQL) một cơ sở dữ liệu tạo ra tệp có phần mở rộng phổ biến nào?', '[{"key":"A","text":".sql"},{"key":"B","text":".pptx"},{"key":"C","text":".mp3"},{"key":"D","text":".jpg"}]'::jsonb, false, true, false)
    ON CONFLICT (id) DO NOTHING;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES ('5b5a5f66-c260-4ff4-8873-886c4e5ae5b5'::uuid, '{"answer":"A"}'::jsonb, 'Tệp sao lưu chuẩn của MySQL/HeidiSQL là tệp kịch bản `.sql` chứa lệnh tạo bảng và chèn dữ liệu để phục hồi khi cần.')
    ON CONFLICT (question_id) DO NOTHING;
  END IF;
  SELECT id, track INTO v_topic_id, v_track FROM public.topics WHERE code = '11-F-ICT';
  IF v_topic_id IS NOT NULL THEN
    INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
    VALUES ('0dc4939e-d204-4281-b1e9-605e544201f3'::uuid, v_topic_id, NULL, 'mcq'::public.question_type, 'hieu'::public.cognitive_level, v_track, '> 📚 **Tài liệu tham khảo:** Ôn tập Thực hành khai thác CSDL – Tin 11 ICT

Khi tạo bảng trong HeidiSQL, ràng buộc **NOT NULL** trên một trường (ví dụ `hoTen`) có ý nghĩa gì?', '[{"key":"A","text":"Trường đó không được phép để trống khi nhập bản ghi mới."},{"key":"B","text":"Trường đó chỉ được nhập giá trị bằng 0."},{"key":"C","text":"Trường đó tự động ẩn khi truy vấn SELECT."},{"key":"D","text":"Trường đó không thể dùng trong mệnh đề WHERE."}]'::jsonb, false, true, false)
    ON CONFLICT (id) DO NOTHING;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES ('0dc4939e-d204-4281-b1e9-605e544201f3'::uuid, '{"answer":"A"}'::jsonb, 'Ràng buộc `NOT NULL` bắt buộc mọi bản ghi phải có giá trị hợp lệ tại trường đó, tránh thiếu sót dữ liệu quan trọng.')
    ON CONFLICT (question_id) DO NOTHING;
  END IF;
  SELECT id, track INTO v_topic_id, v_track FROM public.topics WHERE code = '11-F-ICT';
  IF v_topic_id IS NOT NULL THEN
    INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
    VALUES ('f89b35a1-bbd2-4fc7-8262-033157b936ee'::uuid, v_topic_id, NULL, 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, v_track, '> 📚 **Tài liệu tham khảo:** Ôn tập Thực hành khai thác CSDL – Tin 11 ICT

Cho bảng `QUANHUYEN(id, tenQH, danSo, dienTich)`. Câu lệnh nào lấy các quận/huyện có **dân số trên 100 000 và diện tích nhỏ hơn 1 000**?', '[{"key":"A","text":"SELECT * FROM QUANHUYEN WHERE danSo > 100000 AND dienTich < 1000;"},{"key":"B","text":"SELECT * FROM QUANHUYEN WHERE danSo > 100000 OR dienTich < 1000;"},{"key":"C","text":"SELECT * FROM QUANHUYEN ORDER BY danSo > 100000, dienTich < 1000;"},{"key":"D","text":"SELECT * FROM QUANHUYEN GROUP BY danSo > 100000;"}]'::jsonb, false, true, false)
    ON CONFLICT (id) DO NOTHING;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES ('f89b35a1-bbd2-4fc7-8262-033157b936ee'::uuid, '{"answer":"A"}'::jsonb, 'Cần đồng thời thỏa mãn cả hai điều kiện nên phải kết hợp bằng toán tử logic `AND` trong mệnh đề `WHERE`.')
    ON CONFLICT (question_id) DO NOTHING;
  END IF;
  SELECT id, track INTO v_topic_id, v_track FROM public.topics WHERE code = '11-F-CS';
  IF v_topic_id IS NOT NULL THEN
    INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
    VALUES ('ccd296a7-b6b8-4f6c-a47b-14092f79b285'::uuid, v_topic_id, NULL, 'mcq'::public.question_type, 'biet'::public.cognitive_level, v_track, '> 📚 **Tài liệu tham khảo:** Ôn tập Thuật toán tìm kiếm và sắp xếp – Tin 11 CS

Phát biểu nào sau đây là **đúng** về thuật toán tìm kiếm tuần tự (Linear Search)?', '[{"key":"A","text":"Yêu cầu mảng đầu vào bắt buộc phải được sắp xếp tăng dần."},{"key":"B","text":"Không yêu cầu mảng đầu vào phải được sắp xếp trước."},{"key":"C","text":"Luôn bắt đầu kiểm tra từ phần tử đứng chính giữa mảng."},{"key":"D","text":"Luôn có độ phức tạp thời gian là O(log n)."}]'::jsonb, false, true, false)
    ON CONFLICT (id) DO NOTHING;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES ('ccd296a7-b6b8-4f6c-a47b-14092f79b285'::uuid, '{"answer":"B"}'::jsonb, 'Tìm kiếm tuần tự duyệt lần lượt từng phần tử nên áp dụng được trên mọi mảng bất kì, kể cả chưa sắp xếp.')
    ON CONFLICT (question_id) DO NOTHING;
  END IF;
  SELECT id, track INTO v_topic_id, v_track FROM public.topics WHERE code = '11-F-CS';
  IF v_topic_id IS NOT NULL THEN
    INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
    VALUES ('6f3fdcb1-024c-4152-b8aa-a1f978253e15'::uuid, v_topic_id, NULL, 'mcq'::public.question_type, 'hieu'::public.cognitive_level, v_track, '> 📚 **Tài liệu tham khảo:** Ôn tập Thuật toán tìm kiếm và sắp xếp – Tin 11 CS

Thuật toán **tìm kiếm tuần tự** (duyệt từ đầu mảng) cần bao nhiêu bước so sánh để tìm thấy số `12` trong dãy `[1, 9, 12, 7, 19, 20]`?', '[{"key":"A","text":"1 bước"},{"key":"B","text":"3 bước"},{"key":"C","text":"4 bước"},{"key":"D","text":"6 bước"}]'::jsonb, false, true, false)
    ON CONFLICT (id) DO NOTHING;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES ('6f3fdcb1-024c-4152-b8aa-a1f978253e15'::uuid, '{"answer":"B"}'::jsonb, 'Duyệt lần lượt `1` (bước 1), `9` (bước 2), `12` (bước 3) → tìm thấy ngay sau **3 bước**.')
    ON CONFLICT (question_id) DO NOTHING;
  END IF;
  SELECT id, track INTO v_topic_id, v_track FROM public.topics WHERE code = '11-F-CS';
  IF v_topic_id IS NOT NULL THEN
    INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
    VALUES ('e27dff82-2b4c-46c1-9f05-ab1fd8342a83'::uuid, v_topic_id, NULL, 'mcq'::public.question_type, 'biet'::public.cognitive_level, v_track, '> 📚 **Tài liệu tham khảo:** Ôn tập Thuật toán tìm kiếm và sắp xếp – Tin 11 CS

Trong thuật toán tìm kiếm nhị phân trên mảng tăng dần, khi giá trị cần tìm `K` **nhỏ hơn** phần tử ở vị trí giữa `A[mid]`, bước tiếp theo ta làm gì?', '[{"key":"A","text":"Thu hẹp phạm vi tìm kiếm về nửa đầu (bên trái mid)."},{"key":"B","text":"Thu hẹp phạm vi tìm kiếm về nửa sau (bên phải mid)."},{"key":"C","text":"Dừng thuật toán và kết luận không tìm thấy."},{"key":"D","text":"Hoán đổi A[mid] với phần tử đầu mảng."}]'::jsonb, false, true, false)
    ON CONFLICT (id) DO NOTHING;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES ('e27dff82-2b4c-46c1-9f05-ab1fd8342a83'::uuid, '{"answer":"A"}'::jsonb, 'Do mảng tăng dần và `K < A[mid]`, mọi phần tử từ `mid` về sau đều lớn hơn `K`, nên chỉ cần tìm ở nửa bên trái (`right = mid - 1`).')
    ON CONFLICT (question_id) DO NOTHING;
  END IF;
  SELECT id, track INTO v_topic_id, v_track FROM public.topics WHERE code = '11-F-CS';
  IF v_topic_id IS NOT NULL THEN
    INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
    VALUES ('770ced5f-8fd9-40d1-a235-4ff7fe012824'::uuid, v_topic_id, NULL, 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, v_track, '> 📚 **Tài liệu tham khảo:** Ôn tập Thuật toán tìm kiếm và sắp xếp – Tin 11 CS

Cho mảng tăng dần `A = [18, 21, 25, 27, 67, 69, 72, 77, 79, 81]` (10 phần tử, chỉ số 0..9). Với `mid = (left + right) // 2`, tìm kiếm nhị phân giá trị `K = 25` cần bao nhiêu vòng lặp?', '[{"key":"A","text":"2 vòng lặp"},{"key":"B","text":"3 vòng lặp"},{"key":"C","text":"4 vòng lặp"},{"key":"D","text":"5 vòng lặp"}]'::jsonb, false, true, false)
    ON CONFLICT (id) DO NOTHING;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES ('770ced5f-8fd9-40d1-a235-4ff7fe012824'::uuid, '{"answer":"B"}'::jsonb, 'Lượt 1: `left=0, right=9, mid=4` (`A[4]=67 > 25` → `right=3`). Lượt 2: `mid=1` (`A[1]=21 < 25` → `left=2`). Lượt 3: `mid=2` (`A[2]=25 == 25`, dừng) → **3 vòng lặp**.')
    ON CONFLICT (question_id) DO NOTHING;
  END IF;
  SELECT id, track INTO v_topic_id, v_track FROM public.topics WHERE code = '11-F-CS';
  IF v_topic_id IS NOT NULL THEN
    INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
    VALUES ('afe48de7-6353-4cfe-90ef-d5ee3bdb182d'::uuid, v_topic_id, NULL, 'mcq'::public.question_type, 'hieu'::public.cognitive_level, v_track, '> 📚 **Tài liệu tham khảo:** Ôn tập Thuật toán tìm kiếm và sắp xếp – Tin 11 CS

Trong thuật toán tìm kiếm tuần tự trên mảng `A` khác rỗng, trường hợp **tốt nhất** (số bước duyệt ít nhất = 1) xảy ra khi giá trị cần tìm `K` nằm ở đâu?', '[{"key":"A","text":"Tại phần tử đầu tiên A[0]."},{"key":"B","text":"Tại phần tử cuối cùng A[len(A) - 1]."},{"key":"C","text":"Tại phần tử chính giữa mảng."},{"key":"D","text":"Không tồn tại trong mảng A."}]'::jsonb, false, true, false)
    ON CONFLICT (id) DO NOTHING;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES ('afe48de7-6353-4cfe-90ef-d5ee3bdb182d'::uuid, '{"answer":"A"}'::jsonb, 'Nếu `K == A[0]`, thuật toán tìm thấy ngay ở phép so sánh đầu tiên (`O(1)`).')
    ON CONFLICT (question_id) DO NOTHING;
  END IF;
  SELECT id, track INTO v_topic_id, v_track FROM public.topics WHERE code = '11-F-CS';
  IF v_topic_id IS NOT NULL THEN
    INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
    VALUES ('4b15fdba-13f1-480a-8b61-c9c5c8b28344'::uuid, v_topic_id, NULL, 'mcq'::public.question_type, 'hieu'::public.cognitive_level, v_track, '> 📚 **Tài liệu tham khảo:** Ôn tập Thuật toán tìm kiếm và sắp xếp – Tin 11 CS

Cho mảng `A = [-4, 0, 1, 5, 9, 10]` (chỉ số 0..5). Với `mid = (left + right) // 2`, ở bước so sánh đầu tiên của tìm kiếm nhị phân, phần tử `A[mid]` có giá trị là bao nhiêu?', '[{"key":"A","text":"1"},{"key":"B","text":"5"},{"key":"C","text":"0"},{"key":"D","text":"9"}]'::jsonb, false, true, false)
    ON CONFLICT (id) DO NOTHING;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES ('4b15fdba-13f1-480a-8b61-c9c5c8b28344'::uuid, '{"answer":"A"}'::jsonb, '`left = 0, right = 5` ⇒ `mid = (0 + 5) // 2 = 2`, suy ra `A[2] = 1`.')
    ON CONFLICT (question_id) DO NOTHING;
  END IF;
  SELECT id, track INTO v_topic_id, v_track FROM public.topics WHERE code = '11-F-CS';
  IF v_topic_id IS NOT NULL THEN
    INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
    VALUES ('95cc81bc-eccd-4f8d-8bf3-390d28e269f6'::uuid, v_topic_id, NULL, 'mcq'::public.question_type, 'biet'::public.cognitive_level, v_track, '> 📚 **Tài liệu tham khảo:** Ôn tập Thuật toán tìm kiếm và sắp xếp – Tin 11 CS

Phát biểu nào sau đây nêu đúng **ý nghĩa của việc kiểm thử chương trình**?', '[{"key":"A","text":"Giúp phát hiện lỗi và nâng cao độ tin cậy của chương trình, nhưng không thể chứng minh tuyệt đối chương trình đúng với mọi đầu vào."},{"key":"B","text":"Chỉ cần kiểm thử với 1 bộ dữ liệu là chứng minh được chương trình hoàn toàn không có lỗi."},{"key":"C","text":"Thay thế hoàn toàn bước thiết kế thuật toán."},{"key":"D","text":"Tự động giảm độ phức tạp thuật toán từ O(n²) xuống O(n)."}]'::jsonb, false, true, false)
    ON CONFLICT (id) DO NOTHING;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES ('95cc81bc-eccd-4f8d-8bf3-390d28e269f6'::uuid, '{"answer":"A"}'::jsonb, 'Theo yêu cầu cần đạt Tin học 11 CS, kiểm thử giúp phát hiện lỗi và tăng độ tin cậy, nhưng chưa chứng minh được tính đúng tuyệt đối của chương trình.')
    ON CONFLICT (question_id) DO NOTHING;
  END IF;
  SELECT id, track INTO v_topic_id, v_track FROM public.topics WHERE code = '11-F-CS';
  IF v_topic_id IS NOT NULL THEN
    INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
    VALUES ('1a9247bd-4b23-4791-9631-cf7fb93a93c1'::uuid, v_topic_id, NULL, 'mcq'::public.question_type, 'hieu'::public.cognitive_level, v_track, '> 📚 **Tài liệu tham khảo:** Ôn tập Thuật toán tìm kiếm và sắp xếp – Tin 11 CS

Một đoạn chương trình có hai vòng lặp `for` lồng nhau đều chạy từ `0` đến `n - 1`, bên trong chỉ thực hiện phép cộng đơn giản. Độ phức tạp thời gian của đoạn chương trình là:', '[{"key":"A","text":"O(1)"},{"key":"B","text":"O(log n)"},{"key":"C","text":"O(n)"},{"key":"D","text":"O(n²)"}]'::jsonb, false, true, false)
    ON CONFLICT (id) DO NOTHING;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES ('1a9247bd-4b23-4791-9631-cf7fb93a93c1'::uuid, '{"answer":"D"}'::jsonb, 'Vòng ngoài chạy `n` lần, mỗi lần vòng trong chạy `n` lần ⇒ tổng `n × n = n²` phép toán tích cực, độ phức tạp `O(n²)`.')
    ON CONFLICT (question_id) DO NOTHING;
  END IF;
  SELECT id, track INTO v_topic_id, v_track FROM public.topics WHERE code = '11-F-CS';
  IF v_topic_id IS NOT NULL THEN
    INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
    VALUES ('560b6cfe-323d-4070-b5b7-d01d7de56655'::uuid, v_topic_id, NULL, 'true_false_group'::public.question_type, 'van_dung'::public.cognitive_level, v_track, '> 📚 **Tài liệu tham khảo:** Ôn tập Thuật toán tìm kiếm và sắp xếp – Tin 11 CS

Cho hàm tìm kiếm nhị phân trên dãy `A` đã sắp xếp **giảm dần** viết bằng Python:
```python
def BinarySearchDesc(A, K):
    left, right = 0, len(A) - 1
    while left <= right:
        mid = (left + right) // 2
        if A[mid] == K:
            return mid
        elif A[mid] > K:
            left = mid + 1
        else:
            right = mid - 1
    return -1
```
Xét các nhận định sau:', '[{"key":"a","text":"Khi A[mid] > K trên dãy giảm dần, các phần tử nhỏ hơn A[mid] nằm ở nửa bên phải nên cập nhật left = mid + 1 là đúng."},{"key":"b","text":"Nếu không tìm thấy K trong mảng A, hàm trả về giá trị -1."},{"key":"c","text":"Độ phức tạp thời gian trong trường hợp xấu nhất của hàm trên là O(n)."},{"key":"d","text":"Với A = [90, 70, 50, 30, 10] và K = 30, hàm trả về chỉ số 3."}]'::jsonb, false, true, false)
    ON CONFLICT (id) DO NOTHING;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES ('560b6cfe-323d-4070-b5b7-d01d7de56655'::uuid, '{"a":true,"b":true,"c":false,"d":true}'::jsonb, '- **a, b, d) Đúng:** Trên dãy giảm dần, giá trị nhỏ hơn nằm bên phải (`left = mid + 1`); `A[3] = 30`.
- **c) Sai:** Độ phức tạp thời gian của tìm kiếm nhị phân là `O(log n)`.')
    ON CONFLICT (question_id) DO NOTHING;
  END IF;
  SELECT id, track INTO v_topic_id, v_track FROM public.topics WHERE code = '12-A';
  IF v_topic_id IS NOT NULL THEN
    INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
    VALUES ('97d51624-1abe-491d-b953-bb581cc88058'::uuid, v_topic_id, NULL, 'mcq'::public.question_type, 'biet'::public.cognitive_level, v_track, '> 📚 **Tài liệu tham khảo:** Câu hỏi trắc nghiệm Chủ đề A – Tin 12

Thuật ngữ **Trí tuệ nhân tạo (Artificial Intelligence – AI)** bắt đầu được sử dụng chính thức tại đâu và vào năm nào?', '[{"key":"A","text":"Hội thảo tại Đại học Dartmouth (Mỹ) năm 1955."},{"key":"B","text":"Hội thảo tại Đại học Stanford (Mỹ) năm 1956."},{"key":"C","text":"Hội thảo tại Đại học Harvard (Mỹ) năm 1950."},{"key":"D","text":"Hội thảo tại Đại học Dartmouth (Mỹ) năm 1956."}]'::jsonb, false, true, false)
    ON CONFLICT (id) DO NOTHING;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES ('97d51624-1abe-491d-b953-bb581cc88058'::uuid, '{"answer":"D"}'::jsonb, 'Thuật ngữ AI được John McCarthy đề xuất tại Hội thảo Dartmouth (Mỹ) mùa hè năm 1956.')
    ON CONFLICT (question_id) DO NOTHING;
  END IF;
  SELECT id, track INTO v_topic_id, v_track FROM public.topics WHERE code = '12-A';
  IF v_topic_id IS NOT NULL THEN
    INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
    VALUES ('0c06363e-60d8-4f3c-b69d-56c5031723c4'::uuid, v_topic_id, NULL, 'mcq'::public.question_type, 'biet'::public.cognitive_level, v_track, '> 📚 **Tài liệu tham khảo:** Câu hỏi trắc nghiệm Chủ đề A – Tin 12

Phần mềm AI nào của Google DeepMind đã đánh bại nhà vô địch cờ vây thế giới Lee Sedol vào năm 2016?', '[{"key":"A","text":"AlphaZero"},{"key":"B","text":"Stockfish"},{"key":"C","text":"AlphaGo"},{"key":"D","text":"MYCIN"}]'::jsonb, false, true, false)
    ON CONFLICT (id) DO NOTHING;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES ('0c06363e-60d8-4f3c-b69d-56c5031723c4'::uuid, '{"answer":"C"}'::jsonb, '**AlphaGo** (DeepMind, Google) đánh bại kỳ thủ cờ vây Lee Sedol năm 2016 — cột mốc nổi bật của AI hiện đại.')
    ON CONFLICT (question_id) DO NOTHING;
  END IF;
  SELECT id, track INTO v_topic_id, v_track FROM public.topics WHERE code = '12-A';
  IF v_topic_id IS NOT NULL THEN
    INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
    VALUES ('41d4973b-e95f-42c2-b286-f52589bae820'::uuid, v_topic_id, NULL, 'mcq'::public.question_type, 'biet'::public.cognitive_level, v_track, '> 📚 **Tài liệu tham khảo:** Đề cương Chuyên đề Trí tuệ nhân tạo AI 2026

Thuật ngữ **AGI (Artificial General Intelligence)** dùng để chỉ loại trí tuệ nhân tạo nào?', '[{"key":"A","text":"Trí tuệ nhân tạo tổng quát có khả năng tư duy, học hỏi và thích nghi toàn diện như con người."},{"key":"B","text":"Trí tuệ nhân tạo hẹp chỉ giải được một nhiệm vụ đơn lẻ."},{"key":"C","text":"Chương trình tự động hóa chạy theo quy tắc cứng."},{"key":"D","text":"Hệ thống lưu trữ dữ liệu trên đám mây."}]'::jsonb, false, true, false)
    ON CONFLICT (id) DO NOTHING;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES ('41d4973b-e95f-42c2-b286-f52589bae820'::uuid, '{"answer":"A"}'::jsonb, 'AGI (Trí tuệ nhân tạo tổng quát / AI mạnh) là mục tiêu dài hạn tạo ra hệ thống có trí tuệ linh hoạt đa lĩnh vực như con người.')
    ON CONFLICT (question_id) DO NOTHING;
  END IF;
  SELECT id, track INTO v_topic_id, v_track FROM public.topics WHERE code = '12-A';
  IF v_topic_id IS NOT NULL THEN
    INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
    VALUES ('bd7e233f-669f-47d8-a8c8-2ef3d7b39ec9'::uuid, v_topic_id, NULL, 'mcq'::public.question_type, 'biet'::public.cognitive_level, v_track, '> 📚 **Tài liệu tham khảo:** Câu hỏi trắc nghiệm Chủ đề A – Tin 12

Chức năng tìm kiếm thông tin bằng hình ảnh trên Google thuộc loại trí tuệ nhân tạo nào?', '[{"key":"A","text":"AI mạnh (AGI)"},{"key":"B","text":"Siêu AI"},{"key":"C","text":"AI hẹp (ANI)"},{"key":"D","text":"Hệ chuyên gia y tế"}]'::jsonb, false, true, false)
    ON CONFLICT (id) DO NOTHING;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES ('bd7e233f-669f-47d8-a8c8-2ef3d7b39ec9'::uuid, '{"answer":"C"}'::jsonb, 'Mọi hệ thống AI ứng dụng hiện nay (tìm kiếm ảnh, dịch máy, nhận dạng khuôn mặt...) đều là **AI hẹp (ANI)** — chuyên sâu cho một nhiệm vụ xác định.')
    ON CONFLICT (question_id) DO NOTHING;
  END IF;
  SELECT id, track INTO v_topic_id, v_track FROM public.topics WHERE code = '12-A';
  IF v_topic_id IS NOT NULL THEN
    INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
    VALUES ('8500e9d0-a482-470f-8d5e-7ffbad9d2d51'::uuid, v_topic_id, NULL, 'mcq'::public.question_type, 'biet'::public.cognitive_level, v_track, '> 📚 **Tài liệu tham khảo:** Câu hỏi trắc nghiệm Chủ đề A – Tin 12

**Khoa học người máy (Robotics)** là một lĩnh vực liên ngành kết hợp những ngành nào?', '[{"key":"A","text":"Chỉ kĩ thuật cơ khí."},{"key":"B","text":"Chỉ ngôn ngữ học và tâm lí học."},{"key":"C","text":"Kĩ thuật cơ khí, kĩ thuật điện tử, khoa học máy tính và nhiều lĩnh vực khác."},{"key":"D","text":"Chỉ thiết kế đồ họa 2D."}]'::jsonb, false, true, false)
    ON CONFLICT (id) DO NOTHING;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES ('8500e9d0-a482-470f-8d5e-7ffbad9d2d51'::uuid, '{"answer":"C"}'::jsonb, 'Robotics tích hợp cơ khí, điện tử, cảm biến, điều khiển tự động và khoa học máy tính/AI để chế tạo và vận hành rô-bốt.')
    ON CONFLICT (question_id) DO NOTHING;
  END IF;
  SELECT id, track INTO v_topic_id, v_track FROM public.topics WHERE code = '12-A';
  IF v_topic_id IS NOT NULL THEN
    INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
    VALUES ('7b11f8ba-58f9-4003-a972-35e40198ff7e'::uuid, v_topic_id, NULL, 'mcq'::public.question_type, 'hieu'::public.cognitive_level, v_track, '> 📚 **Tài liệu tham khảo:** Câu hỏi trắc nghiệm Chủ đề A – Tin 12

Công nghệ nào giúp thiết bị bay không người lái (**UAV / Drone**) tránh va chạm, xác định vị trí và theo dõi mục tiêu hiệu quả?', '[{"key":"A","text":"Chỉ sử dụng bản đồ giấy in sẵn."},{"key":"B","text":"Kết hợp dữ liệu từ các cảm biến gắn trên UAV với công nghệ thị giác máy tính và AI."},{"key":"C","text":"Chỉ sử dụng kết nối cáp đồng trục."},{"key":"D","text":"Tăng khối lượng pin lên gấp đôi."}]'::jsonb, false, true, false)
    ON CONFLICT (id) DO NOTHING;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES ('7b11f8ba-58f9-4003-a972-35e40198ff7e'::uuid, '{"answer":"B"}'::jsonb, 'UAV ứng dụng AI kết hợp cảm biến (radar, lidar, GPS...) và thị giác máy tính để nhận diện chướng ngại vật và tự điều khiển.')
    ON CONFLICT (question_id) DO NOTHING;
  END IF;
  SELECT id, track INTO v_topic_id, v_track FROM public.topics WHERE code = '12-A';
  IF v_topic_id IS NOT NULL THEN
    INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
    VALUES ('1565880b-1f8d-475f-9504-250c451a99b9'::uuid, v_topic_id, NULL, 'mcq'::public.question_type, 'biet'::public.cognitive_level, v_track, '> 📚 **Tài liệu tham khảo:** Đề cương Chuyên đề Trí tuệ nhân tạo AI 2026

Công nghệ AI nào thường bị kẻ xấu lợi dụng để giả mạo khuôn mặt và giọng nói người khác nhằm lừa đảo trực tuyến?', '[{"key":"A","text":"Deepfake"},{"key":"B","text":"Mã hóa đối xứng AES"},{"key":"C","text":"Sao lưu dữ liệu đám mây"},{"key":"D","text":"Định tuyến gói tin IP"}]'::jsonb, false, true, false)
    ON CONFLICT (id) DO NOTHING;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES ('1565880b-1f8d-475f-9504-250c451a99b9'::uuid, '{"answer":"A"}'::jsonb, '**Deepfake** dùng học sâu để ghép khuôn mặt, mô phỏng giọng nói như thật, tạo rủi ro lớn về lừa đảo và tin giả.')
    ON CONFLICT (question_id) DO NOTHING;
  END IF;
  SELECT id, track INTO v_topic_id, v_track FROM public.topics WHERE code = '12-A';
  IF v_topic_id IS NOT NULL THEN
    INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
    VALUES ('9b9aac2f-d8a7-4e50-9a28-ed06e80b8d43'::uuid, v_topic_id, NULL, 'mcq'::public.question_type, 'biet'::public.cognitive_level, v_track, '> 📚 **Tài liệu tham khảo:** Đề cương Chuyên đề Trí tuệ nhân tạo AI 2026

Trong lĩnh vực tài chính – ngân hàng, ứng dụng phổ biến của AI là gì?', '[{"key":"A","text":"Phát hiện tự động các giao dịch bất thường, có dấu hiệu gian lận thẻ."},{"key":"B","text":"In hóa đơn giấy tại quầy giao dịch."},{"key":"C","text":"Thay thế hoàn toàn pháp luật về ngân hàng."},{"key":"D","text":"Tắt kết nối mạng của toàn bộ cây ATM."}]'::jsonb, false, true, false)
    ON CONFLICT (id) DO NOTHING;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES ('9b9aac2f-d8a7-4e50-9a28-ed06e80b8d43'::uuid, '{"answer":"A"}'::jsonb, 'Các tổ chức tài chính (như American Express, ngân hàng) dùng AI phân tích mẫu giao dịch theo thời gian thực để phát hiện gian lận.')
    ON CONFLICT (question_id) DO NOTHING;
  END IF;
  SELECT id, track INTO v_topic_id, v_track FROM public.topics WHERE code = '12-A';
  IF v_topic_id IS NOT NULL THEN
    INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
    VALUES ('46626fbb-d31f-42c5-a747-a3ddf3ced1a6'::uuid, v_topic_id, NULL, 'mcq'::public.question_type, 'hieu'::public.cognitive_level, v_track, '> 📚 **Tài liệu tham khảo:** Câu hỏi trắc nghiệm Chủ đề A – Tin 12

Giải pháp nào sau đây **KHÔNG** phù hợp để hạn chế các tác động tiêu cực của AI?', '[{"key":"A","text":"Giáo dục đạo đức, pháp luật và văn hóa trong môi trường số."},{"key":"B","text":"Cấm sử dụng AI trong mọi lĩnh vực đời sống và sản xuất."},{"key":"C","text":"Nâng cao nhận thức và năng lực kiểm chứng thông tin của người dùng."},{"key":"D","text":"Xây dựng hành lang pháp lí và quy chuẩn an toàn cho AI."}]'::jsonb, false, true, false)
    ON CONFLICT (id) DO NOTHING;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES ('46626fbb-d31f-42c5-a747-a3ddf3ced1a6'::uuid, '{"answer":"B"}'::jsonb, 'AI mang lại rất nhiều lợi ích; cần quản lí, hoàn thiện pháp luật và sử dụng có trách nhiệm chứ không cấm tuyệt đối.')
    ON CONFLICT (question_id) DO NOTHING;
  END IF;
  SELECT id, track INTO v_topic_id, v_track FROM public.topics WHERE code = '12-A';
  IF v_topic_id IS NOT NULL THEN
    INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
    VALUES ('c5c44669-3d1a-4847-88aa-05c0cded13e6'::uuid, v_topic_id, NULL, 'mcq'::public.question_type, 'biet'::public.cognitive_level, v_track, '> 📚 **Tài liệu tham khảo:** Câu hỏi trắc nghiệm Chủ đề A – Tin 12

Công nghệ nhận dạng vân tay **KHÔNG** được sử dụng cho mục đích nào sau đây?', '[{"key":"A","text":"Xác thực giao dịch ngân hàng trực tuyến."},{"key":"B","text":"Xử lí ngôn ngữ tự nhiên để dịch văn bản."},{"key":"C","text":"Mở khóa điện thoại thông minh."},{"key":"D","text":"Quản lí điểm danh, chấm công."}]'::jsonb, false, true, false)
    ON CONFLICT (id) DO NOTHING;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES ('c5c44669-3d1a-4847-88aa-05c0cded13e6'::uuid, '{"answer":"B"}'::jsonb, 'Nhận dạng vân tay thuộc lĩnh vực nhận dạng sinh trắc học, không dùng để dịch hay xử lí ngôn ngữ tự nhiên.')
    ON CONFLICT (question_id) DO NOTHING;
  END IF;
  SELECT id, track INTO v_topic_id, v_track FROM public.topics WHERE code = '12-A';
  IF v_topic_id IS NOT NULL THEN
    INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
    VALUES ('8f3a18d6-c01f-4f0f-81ba-7b075246737b'::uuid, v_topic_id, NULL, 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, v_track, '> 📚 **Tài liệu tham khảo:** Câu hỏi trắc nghiệm Chủ đề A – Tin 12

Trí tuệ nhân tạo góp phần thúc đẩy mạnh mẽ sự phát triển của khoa học người máy thông minh. Xét các nhận định sau:', '[{"key":"a","text":"Khoa học người máy chỉ kết hợp kĩ thuật cơ khí và kĩ thuật điện tử, không liên quan đến khoa học máy tính."},{"key":"b","text":"AI giúp rô-bốt xử lí thông tin từ cảm biến và điều khiển hoạt động một cách thông minh, linh hoạt hơn."},{"key":"c","text":"Một số người máy hiện đại tích hợp AI có thể giao tiếp với con người bằng ngôn ngữ tự nhiên."},{"key":"d","text":"Mọi rô-bốt ứng dụng AI đều hoàn toàn không thể tự chủ mà luôn phải có người cầm tay điều khiển từng động tác."}]'::jsonb, false, true, false)
    ON CONFLICT (id) DO NOTHING;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES ('8f3a18d6-c01f-4f0f-81ba-7b075246737b'::uuid, '{"a":false,"b":true,"c":true,"d":false}'::jsonb, '- **b, c) Đúng.**
- **a) Sai:** Khoa học người máy kết hợp cơ khí, điện tử, khoa học máy tính và AI.
- **d) Sai:** Nhiều rô-bốt AI (rô-bốt hút bụi, xe tự hành, rô-bốt kho vận...) hoạt động tự chủ theo cảm biến.')
    ON CONFLICT (question_id) DO NOTHING;
  END IF;
  SELECT id, track INTO v_topic_id, v_track FROM public.topics WHERE code = '12-A';
  IF v_topic_id IS NOT NULL THEN
    INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
    VALUES ('a40a7662-8405-4eed-8ea5-d2770c82ac07'::uuid, v_topic_id, NULL, 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, v_track, '> 📚 **Tài liệu tham khảo:** Câu hỏi trắc nghiệm Chủ đề A – Tin 12

Trí tuệ nhân tạo được ứng dụng rộng rãi trong lĩnh vực điều khiển tự động. Xét các phát biểu sau:', '[{"key":"a","text":"Mọi hệ thống điều khiển tự động bằng AI đều cần con người can thiệp thủ công ở từng bước nhỏ."},{"key":"b","text":"Thiết bị bay không người lái (UAV) chỉ có thể sử dụng trong lĩnh vực giao hàng tiêu dùng."},{"key":"c","text":"AI kết hợp cảm biến và thị giác máy tính giúp UAV tránh va chạm và theo dõi mục tiêu."},{"key":"d","text":"Trong nhà máy thông minh, hệ thống thị giác máy tính ứng dụng AI có thể phát hiện và loại bỏ sản phẩm lỗi trên dây chuyền."}]'::jsonb, false, true, false)
    ON CONFLICT (id) DO NOTHING;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES ('a40a7662-8405-4eed-8ea5-d2770c82ac07'::uuid, '{"a":false,"b":false,"c":true,"d":true}'::jsonb, '- **c, d) Đúng.**
- **a) Sai:** Hệ thống tự động hóa AI có khả năng tự điều chỉnh trong phạm vi thiết kế.
- **b) Sai:** UAV còn dùng trong nông nghiệp, giám sát an ninh, cứu hộ, khảo sát địa hình...')
    ON CONFLICT (question_id) DO NOTHING;
  END IF;
  SELECT id, track INTO v_topic_id, v_track FROM public.topics WHERE code = '12-A';
  IF v_topic_id IS NOT NULL THEN
    INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
    VALUES ('65028b03-6d30-491f-878a-aeddcefd6d25'::uuid, v_topic_id, NULL, 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, v_track, '> 📚 **Tài liệu tham khảo:** Câu hỏi trắc nghiệm Chủ đề A – Tin 12

AI hiện diện ngày càng nhiều trong các sản phẩm và tiện ích thông minh hằng ngày. Xét các phát biểu sau:', '[{"key":"a","text":"Công nghệ nhận dạng vân tay đã được tích hợp trên điện thoại di động từ những năm 2000 và ngày càng phổ biến."},{"key":"b","text":"Chỉ duy nhất điện thoại iPhone mới hỗ trợ tính năng nhận dạng khuôn mặt."},{"key":"c","text":"Google Assistant và Siri là các ví dụ tiêu biểu về trợ lí ảo có sử dụng AI."},{"key":"d","text":"Công nghệ nhận dạng kí tự quang học (OCR) hiện đại hoàn toàn không thể nhận dạng chữ viết tay."}]'::jsonb, false, true, false)
    ON CONFLICT (id) DO NOTHING;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES ('65028b03-6d30-491f-878a-aeddcefd6d25'::uuid, '{"a":true,"b":false,"c":true,"d":false}'::jsonb, '- **a, c) Đúng.**
- **b) Sai:** Rất nhiều hãng điện thoại Android cũng hỗ trợ mở khóa nhận dạng khuôn mặt.
- **d) Sai:** OCR ứng dụng học sâu hiện nay nhận dạng được cả chữ in và chữ viết tay.')
    ON CONFLICT (question_id) DO NOTHING;
  END IF;
  SELECT id, track INTO v_topic_id, v_track FROM public.topics WHERE code = '12-A';
  IF v_topic_id IS NOT NULL THEN
    INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
    VALUES ('d865a4f2-5d24-4e6b-8a14-e2ed5c2a6d97'::uuid, v_topic_id, NULL, 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, v_track, '> 📚 **Tài liệu tham khảo:** Câu hỏi trắc nghiệm Chủ đề A – Tin 12

AI đang tạo ra nhiều thay đổi tích cực trong lĩnh vực dịch vụ và chăm sóc sức khỏe. Xét các phát biểu sau:', '[{"key":"a","text":"Chatbot tích hợp AI có thể hỗ trợ giải đáp thắc mắc khách hàng tự động 24/7."},{"key":"b","text":"Hệ thống AI như Infervision có thể hỗ trợ bác sĩ đọc ảnh chụp X-quang, CT nhanh và chính xác hơn."},{"key":"c","text":"AI trong y tế đã có thể thay thế hoàn toàn vai trò và trách nhiệm pháp lí của bác sĩ điều trị."},{"key":"d","text":"Khi sử dụng kết quả do AI tạo ra, con người vẫn cần kiểm chứng thận trọng và chịu trách nhiệm cuối cùng."}]'::jsonb, false, true, false)
    ON CONFLICT (id) DO NOTHING;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES ('d865a4f2-5d24-4e6b-8a14-e2ed5c2a6d97'::uuid, '{"a":true,"b":true,"c":false,"d":true}'::jsonb, '- **a, b, d) Đúng.**
- **c) Sai:** AI chỉ đóng vai trò công cụ hỗ trợ, bác sĩ vẫn là người chịu trách nhiệm chẩn đoán và quyết định điều trị.')
    ON CONFLICT (question_id) DO NOTHING;
  END IF;
  SELECT id, track INTO v_topic_id, v_track FROM public.topics WHERE code = '12-A';
  IF v_topic_id IS NOT NULL THEN
    INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
    VALUES ('b95662df-df3f-4a21-8775-ca46f8a14910'::uuid, v_topic_id, NULL, 'true_false_group'::public.question_type, 'van_dung'::public.cognitive_level, v_track, '> 📚 **Tài liệu tham khảo:** Đề cương Chuyên đề Trí tuệ nhân tạo AI 2026

Một nhóm học sinh sử dụng AI tạo sinh (như ChatGPT, Gemini) để hỗ trợ ôn thi Tốt nghiệp THPT môn Tin học. Xét các nhận định sau:', '[{"key":"a","text":"AI tạo sinh có thể tạo ra câu hỏi luyện tập, giải thích khái niệm và gợi ý ví dụ minh họa theo yêu cầu."},{"key":"b","text":"Mọi câu trả lời do AI tạo sinh đưa ra đều chính xác tuyệt đối 100%, không cần đối chiếu sách giáo khoa."},{"key":"c","text":"Nếu phụ thuộc hoàn toàn vào AI để làm thay bài tập, học sinh có nguy cơ giảm khả năng tư duy độc lập."},{"key":"d","text":"Không nên nhập thông tin cá nhân nhạy cảm (số CCCD, mật khẩu, tài khoản ngân hàng) vào các công cụ AI công cộng."}]'::jsonb, false, true, false)
    ON CONFLICT (id) DO NOTHING;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES ('b95662df-df3f-4a21-8775-ca46f8a14910'::uuid, '{"a":true,"b":false,"c":true,"d":true}'::jsonb, '- **a, c, d) Đúng.**
- **b) Sai:** AI tạo sinh có thể mắc hiện tượng "ảo giác" (hallucination) đưa ra thông tin sai lệch nên luôn cần kiểm chứng.')
    ON CONFLICT (question_id) DO NOTHING;
  END IF;
  SELECT id, track INTO v_topic_id, v_track FROM public.topics WHERE code = '12-B';
  IF v_topic_id IS NOT NULL THEN
    INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
    VALUES ('7a9add66-6ed1-4df0-97c9-8c9311572033'::uuid, v_topic_id, NULL, 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, v_track, '> 📚 **Tài liệu tham khảo:** Ôn tập Thiết bị và Giao thức mạng – Chủ đề B (Tin 12)

Mạng máy tính và các thiết bị mạng đóng vai trò quan trọng trong việc kết nối và truyền tải dữ liệu. Xét các nhận định sau:', '[{"key":"a","text":"Mạng máy tính chỉ bao gồm các thiết bị kết nối bằng dây cáp, không bao gồm thiết bị không dây."},{"key":"b","text":"Switch sử dụng địa chỉ MAC để chuyển tiếp khung dữ liệu đúng tới cổng đích, giúp giảm xung đột tín hiệu trong mạng LAN."},{"key":"c","text":"Modem có chức năng chính là chuyển đổi tín hiệu giữa mạng nội bộ và đường truyền của nhà cung cấp dịch vụ Internet (ISP)."},{"key":"d","text":"Router Wi-Fi có thể định tuyến gói tin giữa các mạng dựa vào địa chỉ IP đồng thời phát sóng Wi-Fi cho thiết bị di động."}]'::jsonb, false, true, false)
    ON CONFLICT (id) DO NOTHING;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES ('7a9add66-6ed1-4df0-97c9-8c9311572033'::uuid, '{"a":false,"b":true,"c":true,"d":true}'::jsonb, '- **b, c, d) Đúng.**
- **a) Sai:** Mạng máy tính bao gồm cả thiết bị có dây và không dây (Wi-Fi, Bluetooth, di động).')
    ON CONFLICT (question_id) DO NOTHING;
  END IF;
  SELECT id, track INTO v_topic_id, v_track FROM public.topics WHERE code = '12-B';
  IF v_topic_id IS NOT NULL THEN
    INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
    VALUES ('651e8aa2-c08f-4aae-8f77-5293523c332f'::uuid, v_topic_id, NULL, 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, v_track, '> 📚 **Tài liệu tham khảo:** Ôn tập Thiết bị và Giao thức mạng – Chủ đề B (Tin 12)

Xét các nhận định so sánh chức năng của các thiết bị mạng Hub, Switch, Router, Modem và Access Point:', '[{"key":"a","text":"Hub thường gây xung đột tín hiệu nhiều hơn Switch vì Hub phát lại tín hiệu tới tất cả các cổng kết nối."},{"key":"b","text":"Modem chỉ dùng để kết nối các máy tính trong cùng một phòng và không có vai trò kết nối ra Internet."},{"key":"c","text":"Switch có chức năng chính là định tuyến gói tin giữa nhiều mạng LAN khác nhau trên Internet, còn Router thì không."},{"key":"d","text":"Wireless Access Point (WAP) giúp kết nối các thiết bị không dây vào một mạng LAN có dây."}]'::jsonb, false, true, false)
    ON CONFLICT (id) DO NOTHING;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES ('651e8aa2-c08f-4aae-8f77-5293523c332f'::uuid, '{"a":true,"b":false,"c":false,"d":true}'::jsonb, '- **a, d) Đúng.**
- **b) Sai:** Modem là thiết bị điều chế/giải điều chế tín hiệu để kết nối ra đường truyền Internet của ISP.
- **c) Sai:** Ngược lại — Router định tuyến giữa các mạng, còn Switch chuyển mạch trong nội bộ mạng LAN.')
    ON CONFLICT (question_id) DO NOTHING;
  END IF;
  SELECT id, track INTO v_topic_id, v_track FROM public.topics WHERE code = '12-B';
  IF v_topic_id IS NOT NULL THEN
    INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
    VALUES ('0687bdae-7d94-4943-8170-53bb94ad72d5'::uuid, v_topic_id, NULL, 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, v_track, '> 📚 **Tài liệu tham khảo:** Ôn tập Thiết bị và Giao thức mạng – Chủ đề B (Tin 12)

Xét các nhận định về một số giao thức mạng phổ biến trên Internet:', '[{"key":"a","text":"HTTP là giao thức truyền tải siêu văn bản cho trang web, không mã hóa dữ liệu như HTTPS."},{"key":"b","text":"FTP là giao thức chuyên dùng để gửi và nhận thư điện tử (email)."},{"key":"c","text":"TCP kiểm tra lỗi và đảm bảo dữ liệu truyền đầy đủ, đúng thứ tự."},{"key":"d","text":"Giao thức IP chịu trách nhiệm định địa chỉ và định tuyến gói tin tới đích."}]'::jsonb, false, true, false)
    ON CONFLICT (id) DO NOTHING;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES ('0687bdae-7d94-4943-8170-53bb94ad72d5'::uuid, '{"a":true,"b":false,"c":true,"d":true}'::jsonb, '- **a, c, d) Đúng.**
- **b) Sai:** FTP (File Transfer Protocol) dùng để truyền tệp; giao thức gửi/nhận email là SMTP, POP3, IMAP.')
    ON CONFLICT (question_id) DO NOTHING;
  END IF;
  SELECT id, track INTO v_topic_id, v_track FROM public.topics WHERE code = '12-B';
  IF v_topic_id IS NOT NULL THEN
    INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
    VALUES ('1c2455c3-75b1-4485-adec-4c986892cc9b'::uuid, v_topic_id, NULL, 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, v_track, '> 📚 **Tài liệu tham khảo:** Ôn tập Thiết bị và Giao thức mạng – Chủ đề B (Tin 12)

Xét các nhận định về bộ giao thức TCP/IP và bảo mật web:', '[{"key":"a","text":"Giao thức IP trực tiếp kiểm soát thứ tự lắp ghép lại các gói tin tại máy nhận."},{"key":"b","text":"Giao thức TCP có cơ chế phát hiện mất gói tin và yêu cầu truyền lại để bảo đảm độ tin cậy."},{"key":"c","text":"Bộ giao thức TCP/IP chỉ hoạt động trong mạng cục bộ (LAN), không hoạt động trên mạng diện rộng (WAN)."},{"key":"d","text":"HTTPS là phiên bản bảo mật của HTTP, giúp mã hóa dữ liệu trao đổi giữa trình duyệt và máy chủ web."}]'::jsonb, false, true, false)
    ON CONFLICT (id) DO NOTHING;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES ('1c2455c3-75b1-4485-adec-4c986892cc9b'::uuid, '{"a":false,"b":true,"c":false,"d":true}'::jsonb, '- **b, d) Đúng.**
- **a) Sai:** Đánh số thứ tự và lắp ghép gói tin là nhiệm vụ của TCP, không phải IP.
- **c) Sai:** TCP/IP là nền tảng của cả mạng LAN, WAN và toàn bộ Internet.')
    ON CONFLICT (question_id) DO NOTHING;
  END IF;
  SELECT id, track INTO v_topic_id, v_track FROM public.topics WHERE code = '12-D';
  IF v_topic_id IS NOT NULL THEN
    INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
    VALUES ('b2836853-e74b-470d-98bb-fd2828dedea0'::uuid, v_topic_id, NULL, 'mcq'::public.question_type, 'biet'::public.cognitive_level, v_track, '> 📚 **Tài liệu tham khảo:** Ôn tập Chủ đề 12D – Giao tiếp trong không gian mạng

Đặc điểm nào của giao tiếp trong không gian mạng giúp mở rộng cơ hội hòa nhập cho người khiếm thính hoặc gặp khó khăn trong giao tiếp trực tiếp?', '[{"key":"A","text":"Cho phép nhiều người cùng xem một video giải trí."},{"key":"B","text":"Cho phép giao tiếp bằng văn bản, kí hiệu, công cụ hỗ trợ mà không bị rào cản ngoại hình hay giọng nói."},{"key":"C","text":"Bắt buộc phải gặp mặt trực tiếp trước khi nhắn tin."},{"key":"D","text":"Chỉ hoạt động trong cùng một tòa nhà."}]'::jsonb, false, true, false)
    ON CONFLICT (id) DO NOTHING;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES ('b2836853-e74b-470d-98bb-fd2828dedea0'::uuid, '{"answer":"B"}'::jsonb, 'Không gian mạng cung cấp đa dạng kênh giao tiếp (văn bản, hình ảnh, phụ đề...) giúp giảm rào cản cho người khó khăn khi giao tiếp trực tiếp.')
    ON CONFLICT (question_id) DO NOTHING;
  END IF;
  SELECT id, track INTO v_topic_id, v_track FROM public.topics WHERE code = '12-D';
  IF v_topic_id IS NOT NULL THEN
    INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
    VALUES ('112e6e5d-70ab-428c-8b9c-98e6651e8d16'::uuid, v_topic_id, NULL, 'mcq'::public.question_type, 'hieu'::public.cognitive_level, v_track, '> 📚 **Tài liệu tham khảo:** Ôn tập Chủ đề 12D – Giao tiếp trong không gian mạng

Hai người bạn ở xa nhau muốn trò chuyện trực tuyến sao cho dễ cảm nhận được nét mặt, cử chỉ và cảm xúc của nhau nhất. Công cụ nào phù hợp nhất?', '[{"key":"A","text":"Thư điện tử (Email)"},{"key":"B","text":"Nhắn tin văn bản thuần túy"},{"key":"C","text":"Gọi thoại chỉ có âm thanh (Voice call)"},{"key":"D","text":"Gọi video trực tuyến có cả âm thanh và hình ảnh (Video call)"}]'::jsonb, false, true, false)
    ON CONFLICT (id) DO NOTHING;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES ('112e6e5d-70ab-428c-8b9c-98e6651e8d16'::uuid, '{"answer":"D"}'::jsonb, 'Video call truyền tải đồng thời giọng nói và biểu cảm khuôn mặt/cử chỉ, khắc phục tốt nhất hạn chế thiếu tín hiệu phi ngôn ngữ.')
    ON CONFLICT (question_id) DO NOTHING;
  END IF;
  SELECT id, track INTO v_topic_id, v_track FROM public.topics WHERE code = '12-D';
  IF v_topic_id IS NOT NULL THEN
    INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
    VALUES ('c56ebb72-7750-4e54-9b05-509efc05c179'::uuid, v_topic_id, NULL, 'mcq'::public.question_type, 'hieu'::public.cognitive_level, v_track, '> 📚 **Tài liệu tham khảo:** Ôn tập Chủ đề 12D – Giao tiếp trong không gian mạng

Bạn An đăng nhập email cá nhân trên máy tính phòng Tin học của trường để gửi bài, sau đó không đăng xuất mà bật chế độ lưu mật khẩu tự động. Hành động này tiềm ẩn nguy cơ lớn nhất nào?', '[{"key":"A","text":"Nghiện Internet."},{"key":"B","text":"Bị lộ hoặc đánh cắp thông tin cá nhân và tài khoản."},{"key":"C","text":"Giảm tốc độ đường truyền mạng của trường."},{"key":"D","text":"Mất kết nối máy in trong phòng học."}]'::jsonb, false, true, false)
    ON CONFLICT (id) DO NOTHING;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES ('c56ebb72-7750-4e54-9b05-509efc05c179'::uuid, '{"answer":"B"}'::jsonb, 'Lưu mật khẩu và không đăng xuất trên máy tính công cộng khiến người dùng tiếp theo dễ dàng truy cập trái phép vào tài khoản cá nhân.')
    ON CONFLICT (question_id) DO NOTHING;
  END IF;
  SELECT id, track INTO v_topic_id, v_track FROM public.topics WHERE code = '12-D';
  IF v_topic_id IS NOT NULL THEN
    INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
    VALUES ('361c32ed-28d6-4ea1-ae3a-393fb8774c5f'::uuid, v_topic_id, NULL, 'mcq'::public.question_type, 'hieu'::public.cognitive_level, v_track, '> 📚 **Tài liệu tham khảo:** Ôn tập Chủ đề 12D – Giao tiếp trong không gian mạng

Tình huống nào sau đây **không nên** chỉ dùng hình thức họp trực tuyến qua tin nhắn mà nên ưu tiên gặp mặt trực tiếp?', '[{"key":"A","text":"Trao đổi nội dung nhạy cảm, dễ gây hiểu lầm và rất cần giao tiếp phi ngôn ngữ."},{"key":"B","text":"Cần mời nhiều người ở các tỉnh thành khác nhau tham dự nhanh."},{"key":"C","text":"Phổ biến thông báo chung tới hàng trăm thành viên."},{"key":"D","text":"Lập bảng khảo sát lấy ý kiến nhanh trong nhóm học tập."}]'::jsonb, false, true, false)
    ON CONFLICT (id) DO NOTHING;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES ('361c32ed-28d6-4ea1-ae3a-393fb8774c5f'::uuid, '{"answer":"A"}'::jsonb, 'Các cuộc trao đổi nhạy cảm đòi hỏi sự thấu hiểu cảm xúc và cử chỉ trực tiếp nên gặp mặt trực tiếp để tránh hiểu lầm.')
    ON CONFLICT (question_id) DO NOTHING;
  END IF;
  SELECT id, track INTO v_topic_id, v_track FROM public.topics WHERE code = '12-D';
  IF v_topic_id IS NOT NULL THEN
    INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
    VALUES ('73a393f9-56c0-4528-84a1-f9a29cfae43f'::uuid, v_topic_id, NULL, 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, v_track, '> 📚 **Tài liệu tham khảo:** Ôn tập Chủ đề 12D – Giao tiếp trong không gian mạng

Một nhóm học sinh làm tập san điện tử về các hiện tượng xã hội nhưng sao chép tất cả tin bài tìm được trên mạng xã hội mà không kiểm tra nguồn gốc. Nhóm đã mắc sai lầm nào?', '[{"key":"A","text":"Phân biệt đối xử về ngôn ngữ."},{"key":"B","text":"Sử dụng và lan truyền thông tin chưa được kiểm chứng."},{"key":"C","text":"Vi phạm quy tắc đặt tên tệp máy tính."},{"key":"D","text":"Làm chậm tốc độ truy cập Internet của nhà trường."}]'::jsonb, false, true, false)
    ON CONFLICT (id) DO NOTHING;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES ('73a393f9-56c0-4528-84a1-f9a29cfae43f'::uuid, '{"answer":"B"}'::jsonb, 'Khi thu thập và xuất bản thông tin từ Internet, bắt buộc phải kiểm chứng độ tin cậy và ghi rõ nguồn trích dẫn hợp lệ.')
    ON CONFLICT (question_id) DO NOTHING;
  END IF;
  SELECT id, track INTO v_topic_id, v_track FROM public.topics WHERE code = '12-D';
  IF v_topic_id IS NOT NULL THEN
    INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
    VALUES ('8cc6c71a-7191-4e9c-b73b-7b15325b49b2'::uuid, v_topic_id, NULL, 'mcq'::public.question_type, 'biet'::public.cognitive_level, v_track, '> 📚 **Tài liệu tham khảo:** Ôn tập Chủ đề 12D – Giao tiếp trong không gian mạng

Hạn chế nào sau đây thường gặp khi dành quá nhiều thời gian cho thế giới ảo (nghiện Internet)?', '[{"key":"A","text":"Tăng cường sức khỏe thể chất."},{"key":"B","text":"Giảm trải nghiệm cuộc sống thực, ảnh hưởng sức khỏe tinh thần và kĩ năng giao tiếp trực tiếp."},{"key":"C","text":"Tự động nâng cao độ bảo mật tài khoản cá nhân."},{"key":"D","text":"Loại bỏ hoàn toàn nguy cơ gặp tin giả."}]'::jsonb, false, true, false)
    ON CONFLICT (id) DO NOTHING;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES ('8cc6c71a-7191-4e9c-b73b-7b15325b49b2'::uuid, '{"answer":"B"}'::jsonb, 'Lạm dụng không gian mạng gây thiếu hụt tương tác thực tế, ảnh hưởng sức khỏe tâm lí, học tập và thể chất.')
    ON CONFLICT (question_id) DO NOTHING;
  END IF;
  SELECT id, track INTO v_topic_id, v_track FROM public.topics WHERE code = '12-D';
  IF v_topic_id IS NOT NULL THEN
    INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
    VALUES ('9ab429cc-eaa4-4096-9dd4-81e01ab9bb02'::uuid, v_topic_id, NULL, 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, v_track, '> 📚 **Tài liệu tham khảo:** Ôn tập Chủ đề 12D – Giao tiếp trong không gian mạng

Hiện nay nhu cầu mua sắm trực tuyến ngày càng cao; một số đối tượng xấu tạo các đường liên kết giả mạo để lôi kéo người dùng thanh toán và đánh cắp thông tin cá nhân. Xét các nhận định sau:', '[{"key":"a","text":"Dịch vụ mua sắm qua không gian mạng ngày càng phổ biến nhờ sự tiện lợi."},{"key":"b","text":"Người dùng luôn bị mất toàn bộ thông tin cá nhân ngay khi truy cập bất kì trang web hợp pháp nào."},{"key":"c","text":"Người dùng không cần cảnh giác với đường link lạ nếu máy tính đã cài sẵn phần mềm diệt virus."},{"key":"d","text":"Cần kiểm tra kĩ địa chỉ trang web, đánh giá uy tín người bán và không cung cấp mã OTP cho người lạ khi giao dịch trực tuyến."}]'::jsonb, false, true, false)
    ON CONFLICT (id) DO NOTHING;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES ('9ab429cc-eaa4-4096-9dd4-81e01ab9bb02'::uuid, '{"a":true,"b":false,"c":false,"d":true}'::jsonb, '- **a, d) Đúng.**
- **b) Sai:** Chỉ có nguy cơ lộ thông tin khi thiếu cảnh giác hoặc truy cập trang giả mạo/không an toàn.
- **c) Sai:** Phần mềm diệt virus không thể bảo vệ nếu người dùng tự nhập thông tin/OTP vào trang lừa đảo.')
    ON CONFLICT (question_id) DO NOTHING;
  END IF;
  SELECT id, track INTO v_topic_id, v_track FROM public.topics WHERE code = '12-D';
  IF v_topic_id IS NOT NULL THEN
    INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
    VALUES ('7c8bed1a-23eb-40a6-bf0e-be88e5a8007e'::uuid, v_topic_id, NULL, 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, v_track, '> 📚 **Tài liệu tham khảo:** Ôn tập Chủ đề 12D – Giao tiếp trong không gian mạng

Xét các phát biểu về đặc điểm của giao tiếp trong không gian mạng:', '[{"key":"a","text":"Giao tiếp trong không gian mạng cho phép con người kết nối với nhau ở nhiều khu vực địa lí khác nhau một cách nhanh chóng."},{"key":"b","text":"Giao tiếp chỉ bằng tin nhắn văn bản có thể gây hiểu lầm về thái độ do thiếu tín hiệu phi ngôn ngữ."},{"key":"c","text":"Sử dụng cuộc gọi video (video call) giúp truyền tải cảm xúc tự nhiên và gần gũi hơn so với chỉ nhắn tin văn bản."},{"key":"d","text":"Mọi thông tin đăng tải công khai trên mạng xã hội đều tự động được bảo mật tuyệt đối và không bao giờ bị sao chép."}]'::jsonb, false, true, false)
    ON CONFLICT (id) DO NOTHING;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES ('7c8bed1a-23eb-40a6-bf0e-be88e5a8007e'::uuid, '{"a":true,"b":true,"c":true,"d":false}'::jsonb, '- **a, b, c) Đúng.**
- **d) Sai:** Thông tin công khai trên mạng rất dễ bị chụp màn hình, sao chép và lan truyền ngoài tầm kiểm soát.')
    ON CONFLICT (question_id) DO NOTHING;
  END IF;
  SELECT id, track INTO v_topic_id, v_track FROM public.topics WHERE code = '12-D';
  IF v_topic_id IS NOT NULL THEN
    INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
    VALUES ('1548bfa6-c1ac-487a-b586-279338fd954c'::uuid, v_topic_id, NULL, 'true_false_group'::public.question_type, 'van_dung'::public.cognitive_level, v_track, '> 📚 **Tài liệu tham khảo:** Ôn tập Chủ đề 12D – Giao tiếp trong không gian mạng

Một lớp 12 lập nhóm trực tuyến trên mạng xã hội để trao đổi bài tập ôn thi Tốt nghiệp THPT. Xét các quy tắc ứng xử sau:', '[{"key":"a","text":"Các thành viên nên dùng ngôn từ lịch sự, tôn trọng ý kiến của nhau ngay cả khi tranh luận về cách giải bài."},{"key":"b","text":"Có thể tự ý chụp ảnh đời tư của bạn trong lớp rồi đăng lên nhóm để trêu đùa khi bạn chưa đồng ý."},{"key":"c","text":"Nếu phát hiện bạn mình chia sẻ một tài liệu ôn thi có nội dung sai lệch, nên góp ý lịch sự và chỉ rõ nguồn kiến thức chuẩn."},{"key":"d","text":"Chỉ nên đăng tải những nội dung phù hợp với mục tiêu học tập chung của nhóm, tránh spam gây loãng thông tin."}]'::jsonb, false, true, false)
    ON CONFLICT (id) DO NOTHING;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES ('1548bfa6-c1ac-487a-b586-279338fd954c'::uuid, '{"a":true,"b":false,"c":true,"d":true}'::jsonb, '- **a, c, d) Đúng.**
- **b) Sai:** Đăng ảnh đời tư người khác không xin phép vi phạm quyền riêng tư và thiếu văn hóa ứng xử số.')
    ON CONFLICT (question_id) DO NOTHING;
  END IF;
  SELECT id, track INTO v_topic_id, v_track FROM public.topics WHERE code = '12-F';
  IF v_topic_id IS NOT NULL THEN
    INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
    VALUES ('53e369f6-951f-47ee-b390-3ccc16d9d2f8'::uuid, v_topic_id, NULL, 'mcq'::public.question_type, 'biet'::public.cognitive_level, v_track, '> 📚 **Tài liệu tham khảo:** Ôn tập Định dạng văn bản bằng CSS – Chủ đề 12F

Để thiết lập nhóm phông chữ **không chân** trong CSS, ta sử dụng giá trị nào cho thuộc tính `font-family`?', '[{"key":"A","text":"serif"},{"key":"B","text":"monospace"},{"key":"C","text":"cursive"},{"key":"D","text":"sans-serif"}]'::jsonb, false, true, false)
    ON CONFLICT (id) DO NOTHING;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES ('53e369f6-951f-47ee-b390-3ccc16d9d2f8'::uuid, '{"answer":"D"}'::jsonb, '`sans-serif` là họ phông chữ không chân (như Arial, Inter, Roboto), còn `serif` là phông có chân (như Times New Roman).')
    ON CONFLICT (question_id) DO NOTHING;
  END IF;
  SELECT id, track INTO v_topic_id, v_track FROM public.topics WHERE code = '12-F';
  IF v_topic_id IS NOT NULL THEN
    INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
    VALUES ('3b7c13c7-5d4a-4ed5-89d9-d6285e5d8550'::uuid, v_topic_id, NULL, 'mcq'::public.question_type, 'biet'::public.cognitive_level, v_track, '> 📚 **Tài liệu tham khảo:** Ôn tập Định dạng văn bản bằng CSS – Chủ đề 12F

Thuộc tính CSS nào dùng để điều chỉnh **chiều cao dòng** (khoảng cách theo chiều dọc giữa các dòng văn bản)?', '[{"key":"A","text":"line-height"},{"key":"B","text":"text-align"},{"key":"C","text":"font-weight"},{"key":"D","text":"text-indent"}]'::jsonb, false, true, false)
    ON CONFLICT (id) DO NOTHING;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES ('3b7c13c7-5d4a-4ed5-89d9-d6285e5d8550'::uuid, '{"answer":"A"}'::jsonb, '`line-height` quy định chiều cao mỗi dòng văn bản (có thể dùng số, `px`, `em` hoặc `%`).')
    ON CONFLICT (question_id) DO NOTHING;
  END IF;
  SELECT id, track INTO v_topic_id, v_track FROM public.topics WHERE code = '12-F';
  IF v_topic_id IS NOT NULL THEN
    INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
    VALUES ('ddad9683-77b9-43d8-b654-d426d568ef3e'::uuid, v_topic_id, NULL, 'mcq'::public.question_type, 'biet'::public.cognitive_level, v_track, '> 📚 **Tài liệu tham khảo:** Ôn tập Định dạng văn bản bằng CSS – Chủ đề 12F

Trong CSS, bộ chọn toàn cục ký hiệu `*` đại diện cho đối tượng nào?', '[{"key":"A","text":"Tất cả mọi phần tử HTML trên trang."},{"key":"B","text":"Chỉ các thẻ tiêu đề h1, h2, h3."},{"key":"C","text":"Chỉ các phần tử chưa có thuộc tính class."},{"key":"D","text":"Chỉ các thẻ nằm trong phần head."}]'::jsonb, false, true, false)
    ON CONFLICT (id) DO NOTHING;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES ('ddad9683-77b9-43d8-b654-d426d568ef3e'::uuid, '{"answer":"A"}'::jsonb, 'Bộ chọn `*` (universal selector) áp dụng quy tắc CSS cho toàn bộ các phần tử HTML trong tài liệu.')
    ON CONFLICT (question_id) DO NOTHING;
  END IF;
  SELECT id, track INTO v_topic_id, v_track FROM public.topics WHERE code = '12-F';
  IF v_topic_id IS NOT NULL THEN
    INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
    VALUES ('47b25a38-33bc-4453-aadf-ee008c993ddb'::uuid, v_topic_id, NULL, 'mcq'::public.question_type, 'hieu'::public.cognitive_level, v_track, '> 📚 **Tài liệu tham khảo:** Ôn tập Định dạng văn bản bằng CSS – Chủ đề 12F

Từ khóa `!important` đặt sau giá trị của một thuộc tính CSS có tác dụng gì?', '[{"key":"A","text":"Nâng mức độ ưu tiên của khai báo thuộc tính đó lên cao nhất."},{"key":"B","text":"Vô hiệu hóa quy tắc CSS hiện tại."},{"key":"C","text":"Chỉ áp dụng cho phần tử đầu tiên xuất hiện trong trang."},{"key":"D","text":"Tự động xóa khoảng cách lề của phần tử."}]'::jsonb, false, true, false)
    ON CONFLICT (id) DO NOTHING;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES ('47b25a38-33bc-4453-aadf-ee008c993ddb'::uuid, '{"answer":"A"}'::jsonb, '`!important` ghi đè thứ tự ưu tiên thông thường (tag, class, id) để áp dụng giá trị thuộc tính đó.')
    ON CONFLICT (question_id) DO NOTHING;
  END IF;
  SELECT id, track INTO v_topic_id, v_track FROM public.topics WHERE code = '12-F';
  IF v_topic_id IS NOT NULL THEN
    INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
    VALUES ('a177ff7e-5f35-4db7-8db5-fb16f7c0ff28'::uuid, v_topic_id, NULL, 'mcq'::public.question_type, 'biet'::public.cognitive_level, v_track, '> 📚 **Tài liệu tham khảo:** Ôn tập Định dạng văn bản bằng CSS – Chủ đề 12F

Khai báo CSS nào căn **đều hai bên lề** cho đoạn văn bản?', '[{"key":"A","text":"text-align: center;"},{"key":"B","text":"text-align: left;"},{"key":"C","text":"text-align: right;"},{"key":"D","text":"text-align: justify;"}]'::jsonb, false, true, false)
    ON CONFLICT (id) DO NOTHING;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES ('a177ff7e-5f35-4db7-8db5-fb16f7c0ff28'::uuid, '{"answer":"D"}'::jsonb, '`text-align: justify;` căn thẳng đồng thời cả lề trái và lề phải của các dòng văn bản.')
    ON CONFLICT (question_id) DO NOTHING;
  END IF;
  SELECT id, track INTO v_topic_id, v_track FROM public.topics WHERE code = '12-F';
  IF v_topic_id IS NOT NULL THEN
    INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
    VALUES ('04ee3d92-8d90-4469-8569-97704d32e1ae'::uuid, v_topic_id, NULL, 'mcq'::public.question_type, 'hieu'::public.cognitive_level, v_track, '> 📚 **Tài liệu tham khảo:** Ôn tập Định dạng văn bản bằng CSS – Chủ đề 12F

Trong CSS, khi nào một phần tử con **không** hiển thị theo giá trị thuộc tính màu chữ (`color`) kế thừa từ phần tử cha?', '[{"key":"A","text":"Khi phần tử cha được đặt trong thẻ body."},{"key":"B","text":"Khi phần tử con có khai báo thuộc tính color riêng."},{"key":"C","text":"Khi sử dụng tệp CSS ngoài (external CSS)."},{"key":"D","text":"Khi phần tử con là thẻ p hoặc span."}]'::jsonb, false, true, false)
    ON CONFLICT (id) DO NOTHING;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES ('04ee3d92-8d90-4469-8569-97704d32e1ae'::uuid, '{"answer":"B"}'::jsonb, 'Giá trị khai báo trực tiếp cho phần tử con luôn được ưu tiên hơn giá trị kế thừa từ phần tử cha.')
    ON CONFLICT (question_id) DO NOTHING;
  END IF;
  SELECT id, track INTO v_topic_id, v_track FROM public.topics WHERE code = '12-F';
  IF v_topic_id IS NOT NULL THEN
    INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
    VALUES ('03a38816-745d-415a-9814-bcee35633483'::uuid, v_topic_id, NULL, 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, v_track, '> 📚 **Tài liệu tham khảo:** Ôn tập Định dạng văn bản bằng CSS – Chủ đề 12F

Xét các phát biểu về **tính kế thừa (Inheritance)** trong CSS:', '[{"key":"a","text":"Tất cả mọi thuộc tính CSS của phần tử cha đều tự động kế thừa xuống phần tử con."},{"key":"b","text":"Thuộc tính định dạng văn bản như color và font-family có tính kế thừa từ phần tử cha sang phần tử con."},{"key":"c","text":"Các thuộc tính định dạng khung hộp như margin và border có tính kế thừa tự động từ cha sang con."},{"key":"d","text":"Giá trị kế thừa từ phần tử cha có thể bị ghi đè khi phần tử con có quy tắc định dạng riêng."}]'::jsonb, false, true, false)
    ON CONFLICT (id) DO NOTHING;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES ('03a38816-745d-415a-9814-bcee35633483'::uuid, '{"a":false,"b":true,"c":false,"d":true}'::jsonb, '- **b, d) Đúng.**
- **a, c) Sai:** Chỉ các thuộc tính văn bản (`color`, `font-*`, `text-align`...) thường kế thừa; còn `margin`, `padding`, `border`, `background` không kế thừa.')
    ON CONFLICT (question_id) DO NOTHING;
  END IF;
  SELECT id, track INTO v_topic_id, v_track FROM public.topics WHERE code = '12-F';
  IF v_topic_id IS NOT NULL THEN
    INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
    VALUES ('c0f02f1c-e775-4afd-9c09-14bb62af2a8c'::uuid, v_topic_id, NULL, 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, v_track, '> 📚 **Tài liệu tham khảo:** Ôn tập Định dạng văn bản bằng CSS – Chủ đề 12F

Xét các phát biểu về các họ phông chữ cơ bản trong CSS (`font-family`):', '[{"key":"a","text":"Serif là họ phông chữ có nét chân ở đầu các nét chữ (như Times New Roman)."},{"key":"b","text":"Sans-serif là họ phông chữ không chân, thường dễ đọc trên màn hình điện tử."},{"key":"c","text":"Monospace là họ phông chữ mà mọi kí tự đều có bề rộng bằng nhau, thường dùng hiển thị mã nguồn."},{"key":"d","text":"Cursive là họ phông chữ bắt buộc mọi chữ cái phải in hoa."}]'::jsonb, false, true, false)
    ON CONFLICT (id) DO NOTHING;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES ('c0f02f1c-e775-4afd-9c09-14bb62af2a8c'::uuid, '{"a":true,"b":true,"c":true,"d":false}'::jsonb, '- **a, b, c) Đúng.**
- **d) Sai:** `cursive` là kiểu chữ viết tay mềm mại, không bắt buộc in hoa.')
    ON CONFLICT (question_id) DO NOTHING;
  END IF;
  SELECT id, track INTO v_topic_id, v_track FROM public.topics WHERE code = '12-F';
  IF v_topic_id IS NOT NULL THEN
    INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
    VALUES ('9e6c5f8c-8b9f-4135-9c6a-446df7b09562'::uuid, v_topic_id, NULL, 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, v_track, '> 📚 **Tài liệu tham khảo:** Ôn tập Định dạng văn bản bằng CSS – Chủ đề 12F

Xét các phát biểu về thuộc tính `line-height` và `text-align` trong CSS:', '[{"key":"a","text":"Thuộc tính line-height có thể nhận giá trị theo đơn vị px, em, phần trăm (%) hoặc số không đơn vị."},{"key":"b","text":"Thuộc tính line-height chỉ chấp nhận giá trị là số nguyên dương."},{"key":"c","text":"Thuộc tính text-align hỗ trợ các giá trị căn lề phổ biến: left, right, center và justify."},{"key":"d","text":"Thuộc tính text-align có tính kế thừa từ phần tử cha sang các phần tử văn bản con."}]'::jsonb, false, true, false)
    ON CONFLICT (id) DO NOTHING;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES ('9e6c5f8c-8b9f-4135-9c6a-446df7b09562'::uuid, '{"a":true,"b":false,"c":true,"d":true}'::jsonb, '- **a, c, d) Đúng.**
- **b) Sai:** `line-height` chấp nhận cả số thập phân (ví dụ `1.5`), `px`, `em`, `%`.')
    ON CONFLICT (question_id) DO NOTHING;
  END IF;
  SELECT id, track INTO v_topic_id, v_track FROM public.topics WHERE code = '12-F-ICT';
  IF v_topic_id IS NOT NULL THEN
    INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
    VALUES ('c37fa1f6-4511-41f8-b59c-28d43cd5bb4b'::uuid, v_topic_id, NULL, 'mcq'::public.question_type, 'biet'::public.cognitive_level, v_track, '> 📚 **Tài liệu tham khảo:** Bài 27 – Biểu mẫu trên trang web (Tin 12 ICT)

Khi tạo trang web bằng **Google Sites**, công cụ nào của Google được tích hợp trực tiếp để tạo biểu mẫu khảo sát và thu thập dữ liệu người dùng?', '[{"key":"A","text":"Google Forms"},{"key":"B","text":"Google Slides"},{"key":"C","text":"Google Docs"},{"key":"D","text":"Google Draw"}]'::jsonb, false, true, false)
    ON CONFLICT (id) DO NOTHING;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES ('c37fa1f6-4511-41f8-b59c-28d43cd5bb4b'::uuid, '{"answer":"A"}'::jsonb, 'Google Sites cho phép nhúng trực tiếp biểu mẫu tạo từ **Google Forms** để thu thập phản hồi của khách truy cập.')
    ON CONFLICT (question_id) DO NOTHING;
  END IF;
  SELECT id, track INTO v_topic_id, v_track FROM public.topics WHERE code = '12-F-ICT';
  IF v_topic_id IS NOT NULL THEN
    INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
    VALUES ('08dabffc-d207-4ccb-8216-1499832d4c61'::uuid, v_topic_id, NULL, 'mcq'::public.question_type, 'hieu'::public.cognitive_level, v_track, '> 📚 **Tài liệu tham khảo:** Bài 27 – Biểu mẫu trên trang web (Tin 12 ICT)

Trong Google Forms, để đảm bảo mỗi học sinh chỉ được gửi biểu mẫu **tối đa 1 lần**, ta bật tùy chọn nào trong phần Cài đặt?', '[{"key":"A","text":"Giới hạn ở 1 câu trả lời (yêu cầu đăng nhập tài khoản Google)."},{"key":"B","text":"Đổi màu nền biểu mẫu sang màu đỏ."},{"key":"C","text":"Tắt chế độ xem trước biểu mẫu."},{"key":"D","text":"Xóa toàn bộ câu hỏi trắc nghiệm."}]'::jsonb, false, true, false)
    ON CONFLICT (id) DO NOTHING;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES ('08dabffc-d207-4ccb-8216-1499832d4c61'::uuid, '{"answer":"A"}'::jsonb, 'Tính năng *Giới hạn ở 1 câu trả lời* yêu cầu người điền đăng nhập Google để hệ thống kiểm soát mỗi tài khoản chỉ gửi 1 lần.')
    ON CONFLICT (question_id) DO NOTHING;
  END IF;
  SELECT id, track INTO v_topic_id, v_track FROM public.topics WHERE code = '12-F-ICT';
  IF v_topic_id IS NOT NULL THEN
    INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
    VALUES ('57568ceb-9350-44a1-8711-6d77e5e0b2f0'::uuid, v_topic_id, NULL, 'mcq'::public.question_type, 'hieu'::public.cognitive_level, v_track, '> 📚 **Tài liệu tham khảo:** Bài 27 – Biểu mẫu trên trang web (Tin 12 ICT)

Trong Google Forms, khi muốn người dùng được chọn **nhiều phương án cùng lúc** từ một danh sách (ví dụ chọn nhiều CLB muốn tham gia), ta dùng loại câu hỏi nào?', '[{"key":"A","text":"Hộp kiểm (Checkboxes)"},{"key":"B","text":"Trắc nghiệm (Multiple choice)"},{"key":"C","text":"Trả lời ngắn (Short answer)"},{"key":"D","text":"Ngày (Date)"}]'::jsonb, false, true, false)
    ON CONFLICT (id) DO NOTHING;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES ('57568ceb-9350-44a1-8711-6d77e5e0b2f0'::uuid, '{"answer":"A"}'::jsonb, '**Hộp kiểm (Checkboxes)** cho phép chọn nhiều mục cùng lúc, còn Trắc nghiệm (Radio) chỉ cho phép chọn 1 mục duy nhất.')
    ON CONFLICT (question_id) DO NOTHING;
  END IF;
  SELECT id, track INTO v_topic_id, v_track FROM public.topics WHERE code = '12-F-ICT';
  IF v_topic_id IS NOT NULL THEN
    INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
    VALUES ('f2718d85-b953-4540-b1ba-c8dddc87c516'::uuid, v_topic_id, NULL, 'mcq'::public.question_type, 'van_dung'::public.cognitive_level, v_track, '> 📚 **Tài liệu tham khảo:** Bài 27 – Biểu mẫu trên trang web (Tin 12 ICT)

Sau khi đã nhúng một biểu mẫu Google Forms vào Google Sites, nếu muốn thêm một câu hỏi mới vào biểu mẫu đó, cách làm đúng nhất là gì?', '[{"key":"A","text":"Mở biểu mẫu gốc trên Google Forms để chỉnh sửa; thay đổi sẽ tự động cập nhật trên trang Google Sites."},{"key":"B","text":"Phải xóa toàn bộ trang Google Sites và tạo website mới từ đầu."},{"key":"C","text":"Tải mã nguồn HTML của Google Forms về sửa bằng Notepad."},{"key":"D","text":"Chụp ảnh màn hình câu hỏi mới rồi dán đè lên biểu mẫu."}]'::jsonb, false, true, false)
    ON CONFLICT (id) DO NOTHING;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES ('f2718d85-b953-4540-b1ba-c8dddc87c516'::uuid, '{"answer":"A"}'::jsonb, 'Google Forms nhúng vào Google Sites được đồng bộ trực tiếp theo liên kết đám mây, nên sửa trên Google Forms là trang web tự cập nhật.')
    ON CONFLICT (question_id) DO NOTHING;
  END IF;
  SELECT id, track INTO v_topic_id, v_track FROM public.topics WHERE code = '12-F-ICT';
  IF v_topic_id IS NOT NULL THEN
    INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
    VALUES ('d7ea3ccf-d179-4419-aa57-ed24a2882518'::uuid, v_topic_id, NULL, 'mcq'::public.question_type, 'hieu'::public.cognitive_level, v_track, '> 📚 **Tài liệu tham khảo:** Bài 27 – Biểu mẫu trên trang web (Tin 12 ICT)

Để kết quả phản hồi của khách hàng từ Google Forms dễ dàng thống kê, lọc và tính toán bằng công thức bảng tính, ta nên liên kết câu trả lời với công cụ nào?', '[{"key":"A","text":"Google Sheets"},{"key":"B","text":"Google Slides"},{"key":"C","text":"Google Drawings"},{"key":"D","text":"Google Meet"}]'::jsonb, false, true, false)
    ON CONFLICT (id) DO NOTHING;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES ('d7ea3ccf-d179-4419-aa57-ed24a2882518'::uuid, '{"answer":"A"}'::jsonb, 'Google Forms cho phép liên kết trực tiếp tab *Câu trả lời* sang **Google Sheets** để tự động ghi từng dòng phản hồi.')
    ON CONFLICT (question_id) DO NOTHING;
  END IF;
  SELECT id, track INTO v_topic_id, v_track FROM public.topics WHERE code = '12-F-ICT';
  IF v_topic_id IS NOT NULL THEN
    INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
    VALUES ('49adfa55-1be7-464e-a2e5-ce1b478590cf'::uuid, v_topic_id, NULL, 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, v_track, '> 📚 **Tài liệu tham khảo:** Bài 27 – Biểu mẫu trên trang web (Tin 12 ICT)

Một nhóm học sinh tạo biểu mẫu bằng Google Forms rồi nhúng vào trang web thiết kế bằng Google Sites để thu thập ý kiến. Xét các nhận định sau:', '[{"key":"a","text":"Có thể tùy chỉnh màu sắc, phông chữ và ảnh tiêu đề của Google Forms cho hài hòa với giao diện trang web."},{"key":"b","text":"Khi chỉnh sửa câu hỏi trên Google Forms, biểu mẫu đang nhúng trên Google Sites sẽ tự động cập nhật theo."},{"key":"c","text":"Google Forms không thể thiết lập giới hạn mỗi người chỉ trả lời một lần."},{"key":"d","text":"Google Forms có thể tự động tổng hợp kết quả câu trả lời thành biểu đồ trực quan ở mục Câu trả lời."}]'::jsonb, false, true, false)
    ON CONFLICT (id) DO NOTHING;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES ('49adfa55-1be7-464e-a2e5-ce1b478590cf'::uuid, '{"a":true,"b":true,"c":false,"d":true}'::jsonb, '- **a, b, d) Đúng.**
- **c) Sai:** Google Forms hỗ trợ bật tùy chọn *Giới hạn ở 1 câu trả lời* trong mục Cài đặt.')
    ON CONFLICT (question_id) DO NOTHING;
  END IF;
  SELECT id, track INTO v_topic_id, v_track FROM public.topics WHERE code = '12-F-ICT';
  IF v_topic_id IS NOT NULL THEN
    INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
    VALUES ('2cccf7c6-0647-4606-8ab3-169dc18705e2'::uuid, v_topic_id, NULL, 'true_false_group'::public.question_type, 'van_dung'::public.cognitive_level, v_track, '> 📚 **Tài liệu tham khảo:** Bài 27 – Biểu mẫu trên trang web (Tin 12 ICT)

Một công ty nhúng biểu mẫu Google Forms lên website để khảo sát đánh giá sản phẩm của khách hàng. Xét các nhận định sau:', '[{"key":"a","text":"Google Forms chỉ hỗ trợ nhập văn bản ngắn, không hỗ trợ các kiểu câu hỏi như ngày tháng, thang đo tuyến tính hay tải tệp."},{"key":"b","text":"Quản trị viên có thể bật tính năng nhận thông báo qua email mỗi khi có khách hàng gửi phản hồi mới."},{"key":"c","text":"Dữ liệu phản hồi từ Google Forms có thể xuất sang Google Sheets để lọc, sắp xếp và lập báo cáo."},{"key":"d","text":"Có thể đặt thuộc tính Bắt buộc (Required) cho những trường thông tin quan trọng như Họ tên và Đánh giá."}]'::jsonb, false, true, false)
    ON CONFLICT (id) DO NOTHING;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES ('2cccf7c6-0647-4606-8ab3-169dc18705e2'::uuid, '{"a":false,"b":true,"c":true,"d":true}'::jsonb, '- **b, c, d) Đúng.**
- **a) Sai:** Google Forms hỗ trợ đa dạng kiểu dữ liệu: văn bản, trắc nghiệm, hộp kiểm, ngày/giờ, thang đo, lưới, tải tệp...')
    ON CONFLICT (question_id) DO NOTHING;
  END IF;
  SELECT id, track INTO v_topic_id, v_track FROM public.topics WHERE code = '12-F-CS';
  IF v_topic_id IS NOT NULL THEN
    INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
    VALUES ('3588f1c0-3551-483d-9fcb-04bbb889ebd8'::uuid, v_topic_id, NULL, 'mcq'::public.question_type, 'biet'::public.cognitive_level, v_track, '> 📚 **Tài liệu tham khảo:** Đề cương AI, Học máy & Khoa học dữ liệu – Tin 12 CS

Trong quy trình huấn luyện mô hình học máy có giám sát, mục đích của việc chia dữ liệu thành **tập huấn luyện (Training set)** và **tập kiểm thử (Test set)** là gì?', '[{"key":"A","text":"Để đánh giá khách quan khả năng tổng quát hóa của mô hình trên dữ liệu chưa từng thấy."},{"key":"B","text":"Để giảm một nửa số cột thuộc tính của bảng dữ liệu."},{"key":"C","text":"Để xóa bỏ toàn bộ dữ liệu có nhãn khỏi mô hình."},{"key":"D","text":"Để máy tính không cần sử dụng bộ nhớ RAM."}]'::jsonb, false, true, false)
    ON CONFLICT (id) DO NOTHING;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES ('3588f1c0-3551-483d-9fcb-04bbb889ebd8'::uuid, '{"answer":"A"}'::jsonb, 'Tập kiểm thử tách riêng giúp đo độ chính xác thực tế của mô hình trên dữ liệu mới, tránh hiện tượng học vẹt (overfitting).')
    ON CONFLICT (question_id) DO NOTHING;
  END IF;
  SELECT id, track INTO v_topic_id, v_track FROM public.topics WHERE code = '12-F-CS';
  IF v_topic_id IS NOT NULL THEN
    INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
    VALUES ('4cc76be8-cf45-44b8-9ec1-3a9cff64e1fe'::uuid, v_topic_id, NULL, 'mcq'::public.question_type, 'hieu'::public.cognitive_level, v_track, '> 📚 **Tài liệu tham khảo:** Đề cương AI, Học máy & Khoa học dữ liệu – Tin 12 CS

Bài toán dự đoán **giá bán một căn nhà** (giá trị số liên tục tính theo tỉ đồng) dựa trên diện tích, vị trí và số phòng thuộc loại bài toán học có giám sát nào?', '[{"key":"A","text":"Bài toán Hồi quy (Regression)"},{"key":"B","text":"Bài toán Phân cụm không nhãn (Clustering)"},{"key":"C","text":"Bài toán Nén tệp tin"},{"key":"D","text":"Bài toán Sắp xếp nổi bọt"}]'::jsonb, false, true, false)
    ON CONFLICT (id) DO NOTHING;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES ('4cc76be8-cf45-44b8-9ec1-3a9cff64e1fe'::uuid, '{"answer":"A"}'::jsonb, 'Dự đoán giá trị số liên tục là bài toán **Hồi quy (Regression)**, còn dự đoán nhãn rời rạc (ví dụ đậu/trượt, spam/không spam) là **Phân loại (Classification)**.')
    ON CONFLICT (question_id) DO NOTHING;
  END IF;
  SELECT id, track INTO v_topic_id, v_track FROM public.topics WHERE code = '12-F-CS';
  IF v_topic_id IS NOT NULL THEN
    INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
    VALUES ('6c2ff446-a377-49dd-b23a-0d894b138d98'::uuid, v_topic_id, NULL, 'mcq'::public.question_type, 'hieu'::public.cognitive_level, v_track, '> 📚 **Tài liệu tham khảo:** Đề cương AI, Học máy & Khoa học dữ liệu – Tin 12 CS

Trong Học máy, hiện tượng **quá khớp (Overfitting)** xảy ra khi mô hình có biểu hiện nào sau đây?', '[{"key":"A","text":"Đạt độ chính xác rất cao trên tập huấn luyện nhưng dự đoán kém trên dữ liệu kiểm thử mới."},{"key":"B","text":"Không thể đọc được tệp dữ liệu định dạng CSV."},{"key":"C","text":"Dự đoán chính xác trên cả tập huấn luyện và tập kiểm thử."},{"key":"D","text":"Chạy quá nhanh trên bộ xử lí GPU."}]'::jsonb, false, true, false)
    ON CONFLICT (id) DO NOTHING;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES ('6c2ff446-a377-49dd-b23a-0d894b138d98'::uuid, '{"answer":"A"}'::jsonb, 'Overfitting xảy ra khi mô hình "học thuộc" cả nhiễu trong tập huấn luyện nên mất khả năng tổng quát hóa với dữ liệu thực tế mới.')
    ON CONFLICT (question_id) DO NOTHING;
  END IF;
  SELECT id, track INTO v_topic_id, v_track FROM public.topics WHERE code = '12-F-CS';
  IF v_topic_id IS NOT NULL THEN
    INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
    VALUES ('90a49376-5fe3-45d4-838b-4c59568d5388'::uuid, v_topic_id, NULL, 'mcq'::public.question_type, 'biet'::public.cognitive_level, v_track, '> 📚 **Tài liệu tham khảo:** Đề cương AI, Học máy & Khoa học dữ liệu – Tin 12 CS

Vì sao cần thực hiện bước **tiền xử lí dữ liệu (làm sạch dữ liệu)** trước khi đưa dữ liệu vào huấn luyện mô hình học máy?', '[{"key":"A","text":"Để xử lí giá trị thiếu, loại bỏ nhiễu, bản ghi trùng lặp và chuẩn hóa định dạng giúp mô hình học chính xác hơn."},{"key":"B","text":"Để tự động tăng kích thước tệp dữ liệu lên gấp 10 lần."},{"key":"C","text":"Để biến mọi dữ liệu số thành tệp âm thanh."},{"key":"D","text":"Để bỏ qua bước đánh giá mô hình sau huấn luyện."}]'::jsonb, false, true, false)
    ON CONFLICT (id) DO NOTHING;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES ('90a49376-5fe3-45d4-838b-4c59568d5388'::uuid, '{"answer":"A"}'::jsonb, 'Dữ liệu thô thường thiếu sót hoặc có nhiễu ("rác vào – rác ra"), nên tiền xử lí là bước bắt buộc để đảm bảo chất lượng mô hình.')
    ON CONFLICT (question_id) DO NOTHING;
  END IF;
  SELECT id, track INTO v_topic_id, v_track FROM public.topics WHERE code = '12-F-CS';
  IF v_topic_id IS NOT NULL THEN
    INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
    VALUES ('d48fb782-df51-426b-8b30-2410f09069e8'::uuid, v_topic_id, NULL, 'mcq'::public.question_type, 'biet'::public.cognitive_level, v_track, '> 📚 **Tài liệu tham khảo:** Đề cương AI, Học máy & Khoa học dữ liệu – Tin 12 CS

Trong 5 đặc trưng **5V của Dữ liệu lớn (Big Data)**, chữ **Variety** đề cập đến yếu tố nào?', '[{"key":"A","text":"Sự đa dạng về loại và cấu trúc dữ liệu (bảng, văn bản, ảnh, âm thanh, video, nhật kí cảm biến...)."},{"key":"B","text":"Tốc độ đường truyền mạng cáp quang."},{"key":"C","text":"Giá bán thiết bị lưu trữ ổ cứng."},{"key":"D","text":"Số lượng màn hình máy tính trong phòng điều khiển."}]'::jsonb, false, true, false)
    ON CONFLICT (id) DO NOTHING;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES ('d48fb782-df51-426b-8b30-2410f09069e8'::uuid, '{"answer":"A"}'::jsonb, '5V gồm: Volume (khối lượng lớn), Velocity (tốc độ cao), Variety (đa dạng kiểu dữ liệu), Veracity (độ tin cậy), Value (giá trị).')
    ON CONFLICT (question_id) DO NOTHING;
  END IF;
  SELECT id, track INTO v_topic_id, v_track FROM public.topics WHERE code = '12-F-CS';
  IF v_topic_id IS NOT NULL THEN
    INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
    VALUES ('04ec9e40-c5a6-4da3-98cf-a6951b77be3c'::uuid, v_topic_id, NULL, 'true_false_group'::public.question_type, 'van_dung'::public.cognitive_level, v_track, '> 📚 **Tài liệu tham khảo:** Đề cương AI, Học máy & Khoa học dữ liệu – Tin 12 CS

Một trung tâm khí tượng sử dụng mô hình học máy và kĩ thuật mô phỏng số để dự báo lượng mưa theo dữ liệu nhiệt độ, độ ẩm, áp suất và tốc độ gió thu thập trong 10 năm qua. Xét các nhận định sau:', '[{"key":"a","text":"Dự báo lượng mưa (tính theo mm — một giá trị số liên tục) thuộc bài toán Hồi quy trong học có giám sát."},{"key":"b","text":"Các thuộc tính như nhiệt độ, độ ẩm, áp suất, tốc độ gió đóng vai trò là đặc trưng (features) đầu vào của mô hình."},{"key":"c","text":"Không cần làm sạch các bản ghi bị lỗi cảm biến (ví dụ độ ẩm âm hoặc trống) vì mô hình học máy luôn tự bỏ qua lỗi."},{"key":"d","text":"Mô phỏng số giúp các nhà khoa học thử nghiệm nhiều kịch bản biến đổi thời tiết khác nhau mà không tốn chi phí thực nghiệm ngoài tự nhiên."}]'::jsonb, false, true, false)
    ON CONFLICT (id) DO NOTHING;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES ('04ec9e40-c5a6-4da3-98cf-a6951b77be3c'::uuid, '{"a":true,"b":true,"c":false,"d":true}'::jsonb, '- **a, b, d) Đúng.**
- **c) Sai:** Dữ liệu lỗi/nhiễu làm sai lệch trọng số mô hình nên bắt buộc phải tiền xử lí làm sạch.')
    ON CONFLICT (question_id) DO NOTHING;
  END IF;
  SELECT id, track INTO v_topic_id, v_track FROM public.topics WHERE code = '12-G';
  IF v_topic_id IS NOT NULL THEN
    INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
    VALUES ('18a19864-a151-482e-88f4-f908fe583165'::uuid, v_topic_id, NULL, 'mcq'::public.question_type, 'biet'::public.cognitive_level, v_track, '> 📚 **Tài liệu tham khảo:** Ôn tập Nghề Bảo mật HTTT – Chủ đề 12G

Công cụ nào sau đây thường được kĩ sư an toàn thông tin cấu hình để giám sát và kiểm soát lưu lượng mạng ra/vào hệ thống?', '[{"key":"A","text":"Tường lửa (Firewall)"},{"key":"B","text":"Phần mềm trình chiếu PowerPoint"},{"key":"C","text":"Phần mềm chỉnh sửa ảnh Paint"},{"key":"D","text":"Ứng dụng nghe nhạc"}]'::jsonb, false, true, false)
    ON CONFLICT (id) DO NOTHING;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES ('18a19864-a151-482e-88f4-f908fe583165'::uuid, '{"answer":"A"}'::jsonb, 'Tường lửa (Firewall) giám sát, lọc lưu lượng mạng theo quy tắc bảo mật nhằm ngăn chặn truy cập trái phép.')
    ON CONFLICT (question_id) DO NOTHING;
  END IF;
  SELECT id, track INTO v_topic_id, v_track FROM public.topics WHERE code = '12-G';
  IF v_topic_id IS NOT NULL THEN
    INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
    VALUES ('0a02ac5f-1b95-436d-a4be-111c0630601d'::uuid, v_topic_id, NULL, 'mcq'::public.question_type, 'hieu'::public.cognitive_level, v_track, '> 📚 **Tài liệu tham khảo:** Ôn tập Nghề Bảo mật HTTT – Chủ đề 12G

Khi phát hiện dấu hiệu truy cập bất thường trên hệ thống máy chủ của cơ quan, kĩ sư an toàn thông tin nên thực hiện việc nào trước tiên?', '[{"key":"A","text":"Tắt nguồn toàn bộ máy tính của nhân viên mà không lưu dữ liệu."},{"key":"B","text":"Ghi nhận nhật kí (log), cô lập mối đe dọa và đánh giá mức độ sự cố."},{"key":"C","text":"Xóa ngay toàn bộ cơ sở dữ liệu hiện có."},{"key":"D","text":"Đăng tải mật khẩu quản trị lên nhóm chung để mọi người kiểm tra."}]'::jsonb, false, true, false)
    ON CONFLICT (id) DO NOTHING;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES ('0a02ac5f-1b95-436d-a4be-111c0630601d'::uuid, '{"answer":"B"}'::jsonb, 'Quy trình ứng phó sự cố chuẩn bắt đầu từ việc phát hiện, ghi nhận dấu vết, cô lập phạm vi ảnh hưởng và đánh giá tình hình.')
    ON CONFLICT (question_id) DO NOTHING;
  END IF;
  SELECT id, track INTO v_topic_id, v_track FROM public.topics WHERE code = '12-G';
  IF v_topic_id IS NOT NULL THEN
    INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
    VALUES ('d38a89b5-92ac-4a18-b64c-72a6994e6a4d'::uuid, v_topic_id, NULL, 'mcq'::public.question_type, 'hieu'::public.cognitive_level, v_track, '> 📚 **Tài liệu tham khảo:** Ôn tập Nghề Bảo mật HTTT – Chủ đề 12G

Kĩ năng chuyên môn quan trọng giúp kĩ sư an toàn thông tin chủ động phòng ngừa các cuộc tấn công mạng là gì?', '[{"key":"A","text":"Kĩ năng phân tích, đánh giá rủi ro và rà quét lỗ hổng bảo mật."},{"key":"B","text":"Kĩ năng thiết kế poster quảng cáo sự kiện."},{"key":"C","text":"Kĩ năng biên tập video nghệ thuật."},{"key":"D","text":"Kĩ năng kế toán tiền lương."}]'::jsonb, false, true, false)
    ON CONFLICT (id) DO NOTHING;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES ('d38a89b5-92ac-4a18-b64c-72a6994e6a4d'::uuid, '{"answer":"A"}'::jsonb, 'Phân tích rủi ro và phát hiện sớm lỗ hổng bảo mật là năng lực cốt lõi của nghề Bảo mật hệ thống thông tin.')
    ON CONFLICT (question_id) DO NOTHING;
  END IF;
  SELECT id, track INTO v_topic_id, v_track FROM public.topics WHERE code = '12-G';
  IF v_topic_id IS NOT NULL THEN
    INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
    VALUES ('932e9f8e-660f-4856-8fd0-a27cccaa048d'::uuid, v_topic_id, NULL, 'mcq'::public.question_type, 'biet'::public.cognitive_level, v_track, '> 📚 **Tài liệu tham khảo:** Ôn tập Chủ đề 12G – Các nghề ứng dụng Tin học

Người làm nghề **Thiết kế giao diện người dùng (UI)** và **Trải nghiệm người dùng (UX)** tập trung vào công việc chính nào?', '[{"key":"A","text":"Thiết kế bố cục trực quan, dễ thao tác và tối ưu cảm nhận tiện ích, hiệu quả của người dùng khi sử dụng phần mềm."},{"key":"B","text":"Lắp đặt dây cáp quang ngoài trời cho nhà mạng."},{"key":"C","text":"Sửa chữa bo mạch chủ máy tính bị chập điện."},{"key":"D","text":"Lập báo cáo kiểm toán tài chính doanh nghiệp."}]'::jsonb, false, true, false)
    ON CONFLICT (id) DO NOTHING;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES ('932e9f8e-660f-4856-8fd0-a27cccaa048d'::uuid, '{"answer":"A"}'::jsonb, 'UI tập trung vào các yếu tố người dùng nhìn thấy/thao tác; UX tối ưu sự dễ dùng, tiện ích và hiệu quả toàn diện.')
    ON CONFLICT (question_id) DO NOTHING;
  END IF;
  SELECT id, track INTO v_topic_id, v_track FROM public.topics WHERE code = '12-G';
  IF v_topic_id IS NOT NULL THEN
    INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
    VALUES ('6562fb91-6f74-456d-a8e0-56f6e0a0614b'::uuid, v_topic_id, NULL, 'mcq'::public.question_type, 'biet'::public.cognitive_level, v_track, '> 📚 **Tài liệu tham khảo:** Ôn tập Chủ đề 12G – Các nghề ứng dụng Tin học

Công việc chính của **Kĩ sư GIS (Hệ thống thông tin địa lí)** là gì?', '[{"key":"A","text":"Xây dựng và khai thác bản đồ số kết hợp dữ liệu địa lí với dữ liệu chuyên ngành (quy hoạch, môi trường, giao thông...)."},{"key":"B","text":"Lắp ráp linh kiện máy tính để bàn."},{"key":"C","text":"Quản lí chấm công nhân sự văn phòng."},{"key":"D","text":"Sáng tác nhạc điện tử."}]'::jsonb, false, true, false)
    ON CONFLICT (id) DO NOTHING;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES ('6562fb91-6f74-456d-a8e0-56f6e0a0614b'::uuid, '{"answer":"A"}'::jsonb, 'GIS (Geographic Information System) tích hợp dữ liệu không gian địa lí với dữ liệu ứng dụng để tạo bản đồ số thông minh.')
    ON CONFLICT (question_id) DO NOTHING;
  END IF;
  SELECT id, track INTO v_topic_id, v_track FROM public.topics WHERE code = '12-G';
  IF v_topic_id IS NOT NULL THEN
    INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
    VALUES ('07cb4576-02c2-4102-acd5-e0886fd2e3e9'::uuid, v_topic_id, NULL, 'mcq'::public.question_type, 'biet'::public.cognitive_level, v_track, '> 📚 **Tài liệu tham khảo:** Ôn tập Chủ đề 12G – Các nghề ứng dụng Tin học

Nghề **Công nghệ tài chính (Fintech)** ứng dụng tin học chủ yếu nhằm mục đích gì?', '[{"key":"A","text":"Áp dụng công nghệ số, phân tích dữ liệu và bảo mật để nâng cao hiệu quả, tiện ích của dịch vụ tài chính – ngân hàng."},{"key":"B","text":"Sửa chữa phần cứng máy in hóa đơn."},{"key":"C","text":"Sản xuất giấy in tiền tại xưởng."},{"key":"D","text":"Thiết kế bảng hiệu quảng cáo ngoài trời."}]'::jsonb, false, true, false)
    ON CONFLICT (id) DO NOTHING;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES ('07cb4576-02c2-4102-acd5-e0886fd2e3e9'::uuid, '{"answer":"A"}'::jsonb, 'Fintech kết hợp CNTT (thanh toán số, AI phân tích rủi ro, dữ liệu lớn) vào lĩnh vực tài chính – ngân hàng – đầu tư.')
    ON CONFLICT (question_id) DO NOTHING;
  END IF;
  SELECT id, track INTO v_topic_id, v_track FROM public.topics WHERE code = '12-G';
  IF v_topic_id IS NOT NULL THEN
    INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
    VALUES ('8f9d16ab-1263-49f2-9f78-320cb2bd7346'::uuid, v_topic_id, NULL, 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, v_track, '> 📚 **Tài liệu tham khảo:** Chủ đề G – Bài 2: Nghề ứng dụng Tin học

Xét các phát biểu về công việc của **Kiểm thử viên phần mềm (Tester)** và **Người quản lí kiểm thử (Test Manager)**:', '[{"key":"a","text":"Kiểm thử viên thực hiện chạy thử phần mềm với nhiều bộ dữ liệu và kịch bản khác nhau để phát hiện lỗi."},{"key":"b","text":"Người quản lí kiểm thử lập kế hoạch, quy trình kiểm thử và phối hợp đảm bảo chất lượng phần mềm."},{"key":"c","text":"Kiểm thử phần mềm chỉ cần thực hiện duy nhất một lần sau khi phần mềm đã ngừng hoạt động."},{"key":"d","text":"Công việc kiểm thử góp phần giúp phần mềm đáp ứng đúng yêu cầu thiết kế và vận hành ổn định."}]'::jsonb, false, true, false)
    ON CONFLICT (id) DO NOTHING;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES ('8f9d16ab-1263-49f2-9f78-320cb2bd7346'::uuid, '{"a":true,"b":true,"c":false,"d":true}'::jsonb, '- **a, b, d) Đúng.**
- **c) Sai:** Kiểm thử phải thực hiện xuyên suốt quá trình phát triển và mỗi khi nâng cấp, sửa lỗi phần mềm.')
    ON CONFLICT (question_id) DO NOTHING;
  END IF;
  SELECT id, track INTO v_topic_id, v_track FROM public.topics WHERE code = '12-G';
  IF v_topic_id IS NOT NULL THEN
    INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
    VALUES ('fe34f48b-07cd-4ad8-8e38-1eada6ce609f'::uuid, v_topic_id, NULL, 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, v_track, '> 📚 **Tài liệu tham khảo:** Chủ đề G – Bài 2: Nghề ứng dụng Tin học

Xét các phát biểu về nghề **Thiết kế giao diện (UI) và Trải nghiệm người dùng (UX)**:', '[{"key":"a","text":"Giao diện người dùng (UI) gồm các thành phần mà người dùng trực tiếp nhìn thấy và tương tác trên màn hình."},{"key":"b","text":"Trải nghiệm người dùng (UX) phản ánh cảm nhận về tính tiện ích, dễ sử dụng và hiệu quả của sản phẩm số."},{"key":"c","text":"Nhà thiết kế UI/UX chỉ cần biết sửa chữa phần cứng máy tính, không cần tìm hiểu hành vi người dùng."},{"key":"d","text":"Hiểu biết về mĩ thuật, tâm lí học người dùng và nguyên lí thiết kế giúp nhà thiết kế UI/UX tạo ra sản phẩm thân thiện hơn."}]'::jsonb, false, true, false)
    ON CONFLICT (id) DO NOTHING;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES ('fe34f48b-07cd-4ad8-8e38-1eada6ce609f'::uuid, '{"a":true,"b":true,"c":false,"d":true}'::jsonb, '- **a, b, d) Đúng.**
- **c) Sai:** Thiết kế UI/UX gắn chặt với nghiên cứu hành vi, tâm lí người dùng và thiết kế tương tác, không phải sửa phần cứng.')
    ON CONFLICT (question_id) DO NOTHING;
  END IF;
  SELECT id, track INTO v_topic_id, v_track FROM public.topics WHERE code = '12-G';
  IF v_topic_id IS NOT NULL THEN
    INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
    VALUES ('2e767a48-5677-48cb-b06f-839c82e520aa'::uuid, v_topic_id, NULL, 'true_false_group'::public.question_type, 'hieu'::public.cognitive_level, v_track, '> 📚 **Tài liệu tham khảo:** Chủ đề G – Bài 2: Nghề ứng dụng Tin học

Xét các phát biểu về nghề **Nhà phân tích dữ liệu** và **Nhà khoa học dữ liệu**:', '[{"key":"a","text":"Công việc chính là phân tích tập dữ liệu thu thập được để phát hiện quy luật và tri thức hỗ trợ ra quyết định."},{"key":"b","text":"Nhà khoa học dữ liệu thường sử dụng kĩ năng lập trình, thống kê cùng các phương pháp học máy và AI."},{"key":"c","text":"Hiểu biết chuyên môn về lĩnh vực hoạt động của doanh nghiệp giúp việc phân tích dữ liệu sát thực tế hơn."},{"key":"d","text":"Nghề khoa học dữ liệu chỉ làm việc với văn bản giấy, không sử dụng máy tính hay CSDL."}]'::jsonb, false, true, false)
    ON CONFLICT (id) DO NOTHING;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES ('2e767a48-5677-48cb-b06f-839c82e520aa'::uuid, '{"a":true,"b":true,"c":true,"d":false}'::jsonb, '- **a, b, c) Đúng.**
- **d) Sai:** Khoa học dữ liệu dựa hoàn toàn vào hệ thống máy tính, CSDL lớn và công cụ phân tích hiện đại.')
    ON CONFLICT (question_id) DO NOTHING;
  END IF;
  SELECT id, track INTO v_topic_id, v_track FROM public.topics WHERE code = '12-G';
  IF v_topic_id IS NOT NULL THEN
    INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
    VALUES ('c14aebef-27ac-4de0-a1ce-a4bfec2fcec5'::uuid, v_topic_id, NULL, 'true_false_group'::public.question_type, 'van_dung'::public.cognitive_level, v_track, '> 📚 **Tài liệu tham khảo:** Ôn tập Nghề Bảo mật HTTT – Chủ đề 12G

Trong một công ty, kĩ sư an toàn thông tin phát hiện máy chủ bị tấn công mạng và một số tệp dữ liệu quan trọng bị mã hóa/xóa. Nhóm IT lập tức ngắt kết nối máy chủ bị ảnh hưởng khỏi mạng nội bộ, điều tra nguyên nhân rồi khôi phục dữ liệu từ bản sao lưu an toàn gần nhất. Xét các nhận định sau:', '[{"key":"a","text":"Ngắt kết nối máy chủ bị tấn công khỏi mạng là hành động đúng để ngăn mã độc lan rộng sang các máy khác."},{"key":"b","text":"Sao lưu dữ liệu định kì giúp khôi phục hệ thống nhanh chóng và giảm thiểu thiệt hại khi xảy ra sự cố."},{"key":"c","text":"Nhóm IT nên để nguyên máy chủ kết nối mạng và tiếp tục sử dụng bình thường mà không cần tìm nguyên nhân lỗ hổng."},{"key":"d","text":"Điều tra nguyên nhân và vá lỗ hổng bảo mật trước khi đưa máy chủ vận hành trở lại là bước rất cần thiết."}]'::jsonb, false, true, false)
    ON CONFLICT (id) DO NOTHING;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES ('c14aebef-27ac-4de0-a1ce-a4bfec2fcec5'::uuid, '{"a":true,"b":true,"c":false,"d":true}'::jsonb, '- **a, b, d) Đúng.**
- **c) Sai:** Tiếp tục dùng máy chủ chưa xử lí sẽ khiến tấn công tái diễn và lây lan toàn hệ thống.')
    ON CONFLICT (question_id) DO NOTHING;
  END IF;
  SELECT id, track INTO v_topic_id, v_track FROM public.topics WHERE code = '12-G';
  IF v_topic_id IS NOT NULL THEN
    INSERT INTO public.questions (id, topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published, is_archived)
    VALUES ('c9ac90c0-9580-4e85-8048-5932bf558eaa'::uuid, v_topic_id, NULL, 'true_false_group'::public.question_type, 'van_dung'::public.cognitive_level, v_track, '> 📚 **Tài liệu tham khảo:** Ôn tập Nghề Bảo mật HTTT – Chủ đề 12G

Một nhân viên văn phòng nhận được email từ địa chỉ lạ giả danh quản trị viên yêu cầu nhập tên đăng nhập và mật khẩu hệ thống công ty vào một biểu mẫu trực tuyến. Xét các nhận định sau:', '[{"key":"a","text":"Nhân viên nên cung cấp ngay mật khẩu theo yêu cầu để tránh bị khóa tài khoản."},{"key":"b","text":"Kiểm tra địa chỉ người gửi và xác minh trực tiếp với bộ phận IT của công ty là biện pháp an toàn cần thiết."},{"key":"c","text":"Đây là dấu hiệu điển hình của tấn công giả mạo (Phishing) nhằm đánh cắp thông tin đăng nhập."},{"key":"d","text":"Kĩ sư an toàn thông tin có trách nhiệm đào tạo, hướng dẫn người dùng trong tổ chức nhận diện các hình thức tấn công giả mạo."}]'::jsonb, false, true, false)
    ON CONFLICT (id) DO NOTHING;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES ('c9ac90c0-9580-4e85-8048-5932bf558eaa'::uuid, '{"a":false,"b":true,"c":true,"d":true}'::jsonb, '- **b, c, d) Đúng.**
- **a) Sai:** Tuyệt đối không cung cấp mật khẩu qua email hoặc đường link lạ chưa được xác thực.')
    ON CONFLICT (question_id) DO NOTHING;
  END IF;
END;
$$;
