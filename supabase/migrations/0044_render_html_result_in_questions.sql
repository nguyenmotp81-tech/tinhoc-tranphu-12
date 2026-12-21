-- ============================================================================
-- 0044_render_html_result_in_questions.sql
-- Câu hỏi HTML dạng "Đoạn lệnh HTML nào ... hiển thị kết quả sau trên trình duyệt?"
-- bị mất định dạng phần kết quả khi nhập từ Word/PDF (in đậm, in nghiêng, gạch chân,
-- chỉ số trên/dưới) hoặc mất hẳn hình minh họa (bảng, ô nhập, hộp kiểm).
--   * Phần kết quả đưa vào khối ```ket-qua (mã HTML); giao diện dựng khối này thành
--     khung "Kết quả hiển thị trên trình duyệt" (HtmlResultPreview, dựng an toàn).
--   * Kết quả lấy theo tài liệu gốc (Hải Lê, Ôn tập bài 8) hoặc theo đáp án đúng.
--   * Câu "Hợp kim titan": sửa thẻ đóng của phương án đúng A (<strong>…</strong>).
-- Không đổi đáp án, phương án khác, tiến độ học sinh. So khớp theo nội dung (áp dụng cả
-- bản sao của câu), mỗi lệnh chỉ chạy khi còn đúng chữ cũ nên chạy lại an toàn.
-- ============================================================================

BEGIN;

DO $MIG$
DECLARE
  n integer;
  total integer := 0;
BEGIN
  -- 1. Hợp kim titan (Hải Lê)
  UPDATE public.questions
     SET content_md = replace(content_md, $O$trên trình duyệt?
Hợp kim titan cứng nhất thế giới tạo bằng công nghệ in 3D$O$, $N$trên trình duyệt?

```ket-qua
Hợp kim <i>titan</i> cứng nhất thế giới tạo bằng <b>công nghệ in 3D</b>
```$N$)
   WHERE strpos(content_md, $O$trên trình duyệt?
Hợp kim titan cứng nhất thế giới tạo bằng công nghệ in 3D$O$) > 0
     AND strpos(content_md, '```ket-qua') = 0
     AND strpos(content_md, 'H₂SO₄') = 0;
  GET DIAGNOSTICS n = ROW_COUNT; total := total + n;
  RAISE NOTICE '1. Hợp kim titan (Hải Lê): % câu', n;

  -- 2. Rails2 (Hải Lê)
  UPDATE public.questions
     SET content_md = replace(content_md, $O$như sau:
Trong Rails2, các khái niệm về class method, instance method và scope đều liên quan đến việc xử lí dữ liệu và logic trong ứng dụng.
$O$, $N$như sau:

```ket-qua
Trong <b>Rails<sup>2</sup></b>, các khái niệm về <b><i>class method, instance method</i></b> và <b><i>scope</i></b> đều liên quan đến việc xử lí dữ liệu và logic trong ứng dụng.
```

$N$)
   WHERE strpos(content_md, $O$như sau:
Trong Rails2, các khái niệm về class method, instance method và scope đều liên quan đến việc xử lí dữ liệu và logic trong ứng dụng.
$O$) > 0
     AND strpos(content_md, '```ket-qua') = 0
     AND strpos(content_md, 'H₂SO₄') = 0;
  GET DIAGNOSTICS n = ROW_COUNT; total := total + n;
  RAISE NOTICE '2. Rails2 (Hải Lê): % câu', n;

  -- 3. Note gạch chân (Bài 8)
  UPDATE public.questions
     SET content_md = replace(content_md, $O$Trong HTML5, đoạn mã dùng để hiển thị dòng chữ Note là$O$, $N$Trong HTML5, đoạn mã dùng để hiển thị dòng chữ Note như kết quả dưới đây là

```ket-qua
<u>Note</u>
```$N$)
   WHERE strpos(content_md, $O$Trong HTML5, đoạn mã dùng để hiển thị dòng chữ Note là$O$) > 0
     AND strpos(content_md, '```ket-qua') = 0
     AND strpos(content_md, 'H₂SO₄') = 0;
  GET DIAGNOSTICS n = ROW_COUNT; total := total + n;
  RAISE NOTICE '3. Note gạch chân (Bài 8): % câu', n;

  -- 4. PT hoá học (Hải Lê)
  UPDATE public.questions
     SET content_md = replace(content_md, $O$Nội dung đoạn mã lệnh HTML bên trái có hiển thị đúng nội dung đoạn văn bản bên phải hay không? Vì sao?
<p>PT hoá học có thể xảy ra:
Al +3Ag<sup>+</sup> =>
Al<sup>3+</sup> +3Ag</p>
PT hoá học có thể xảy ra:
Al + 3Ag+ =>
Al3+ + 3Ag$O$, $N$Đoạn mã lệnh HTML sau có hiển thị đúng nội dung đoạn văn bản cần hiển thị (bên dưới) hay không? Vì sao?

**Đoạn mã lệnh HTML:**

```html
<p>PT hoá học có thể xảy ra:
Al +3Ag<sup>+</sup> =>
Al<sup>3+</sup> +3Ag</p>
```

**Đoạn văn bản cần hiển thị:**

```ket-qua
PT hoá học có thể xảy ra:<br>Al + 3Ag<sup>+</sup> =&gt;<br>Al<sup>3+</sup> + 3Ag
```$N$)
   WHERE strpos(content_md, $O$Nội dung đoạn mã lệnh HTML bên trái có hiển thị đúng nội dung đoạn văn bản bên phải hay không? Vì sao?
<p>PT hoá học có thể xảy ra:
Al +3Ag<sup>+</sup> =>
Al<sup>3+</sup> +3Ag</p>
PT hoá học có thể xảy ra:
Al + 3Ag+ =>
Al3+ + 3Ag$O$) > 0
     AND strpos(content_md, '```ket-qua') = 0
     AND strpos(content_md, 'H₂SO₄') = 0;
  GET DIAGNOSTICS n = ROW_COUNT; total := total + n;
  RAISE NOTICE '4. PT hoá học (Hải Lê): % câu', n;

  -- 5. Bảng gộp ô (Hải Lê)
  UPDATE public.questions
     SET content_md = replace(content_md, $O$Trên trang web hiển thị một bảng có cấu trúc như dưới đây:
$O$, $N$Trên trang web hiển thị một bảng có cấu trúc như dưới đây:

```ket-qua
<table border="1"><tr><td rowspan="2"></td><td></td><td></td></tr><tr><td></td><td></td></tr></table>
```

$N$)
   WHERE strpos(content_md, $O$Trên trang web hiển thị một bảng có cấu trúc như dưới đây:
$O$) > 0
     AND strpos(content_md, '```ket-qua') = 0
     AND strpos(content_md, 'H₂SO₄') = 0;
  GET DIAGNOSTICS n = ROW_COUNT; total := total + n;
  RAISE NOTICE '5. Bảng gộp ô (Hải Lê): % câu', n;

  -- 6. Bảng THỜI GIAN THI (Bình Thuận)
  UPDATE public.questions
     SET content_md = replace(content_md, $O$Đoạn mã HTML nào dưới đây cho kết quả hiển thị như hình sau?$O$, $N$Đoạn mã HTML nào dưới đây cho kết quả hiển thị như sau?

```ket-qua
<table border="1" style="text-align: center;"><caption><b>THỜI GIAN THI</b></caption><tr><td><i>Môn Thi</i></td><td><i>Thời Gian</i></td></tr><tr><td>Tin học</td><td>50 phút</td></tr></table>
```$N$)
   WHERE strpos(content_md, $O$Đoạn mã HTML nào dưới đây cho kết quả hiển thị như hình sau?$O$) > 0
     AND strpos(content_md, '```ket-qua') = 0
     AND strpos(content_md, 'H₂SO₄') = 0;
  GET DIAGNOSTICS n = ROW_COUNT; total := total + n;
  RAISE NOTICE '6. Bảng THỜI GIAN THI (Bình Thuận): % câu', n;

  -- 7. Hộp kiểm Cá/Trứng (Hà Nội)
  UPDATE public.questions
     SET content_md = replace(content_md, $O$Đoạn mã HTML nào dưới đây cho kết quả hiển thị trên trình duyệt web như hình ảnh sau?$O$, $N$Đoạn mã HTML nào dưới đây cho kết quả hiển thị trên trình duyệt web như sau?

```ket-qua
<p>Món ăn bạn yêu thích là:</p><input type="checkbox"> Cá <input type="checkbox"> Trứng
```$N$)
   WHERE strpos(content_md, $O$Đoạn mã HTML nào dưới đây cho kết quả hiển thị trên trình duyệt web như hình ảnh sau?$O$) > 0
     AND strpos(content_md, '```ket-qua') = 0
     AND strpos(content_md, 'H₂SO₄') = 0;
  GET DIAGNOSTICS n = ROW_COUNT; total := total + n;
  RAISE NOTICE '7. Hộp kiểm Cá/Trứng (Hà Nội): % câu', n;

  -- 8. Ô mật khẩu (Hà Nội)
  UPDATE public.questions
     SET content_md = replace(content_md, $O$Đoạn mã HTML nào dưới đây cho kết quả hiển thị như hình ảnh?$O$, $N$Đoạn mã HTML nào dưới đây cho kết quả hiển thị như sau (ô nhập hiện dấu chấm tròn khi gõ)?

```ket-qua
<label>Mật khẩu:</label> <input type="password">
```$N$)
   WHERE strpos(content_md, $O$Đoạn mã HTML nào dưới đây cho kết quả hiển thị như hình ảnh?$O$) > 0
     AND strpos(content_md, '```ket-qua') = 0
     AND strpos(content_md, 'H₂SO₄') = 0;
  GET DIAGNOSTICS n = ROW_COUNT; total := total + n;
  RAISE NOTICE '8. Ô mật khẩu (Hà Nội): % câu', n;

  -- 9. Hộp nhập Họ và tên (Bắc Ninh)
  UPDATE public.questions
     SET content_md = replace(content_md, $O$Để tạo ra một hộp nhập liệu như hình dưới dây, đoạn mã lệnh HTML nào là đúng?$O$, $N$Để tạo ra một hộp nhập liệu như dưới đây, đoạn mã lệnh HTML nào là đúng?

```ket-qua
Họ và tên: <input type="text" value="Nguyễn Văn A">
```$N$)
   WHERE strpos(content_md, $O$Để tạo ra một hộp nhập liệu như hình dưới dây, đoạn mã lệnh HTML nào là đúng?$O$) > 0
     AND strpos(content_md, '```ket-qua') = 0
     AND strpos(content_md, 'H₂SO₄') = 0;
  GET DIAGNOSTICS n = ROW_COUNT; total := total + n;
  RAISE NOTICE '9. Hộp nhập Họ và tên (Bắc Ninh): % câu', n;

  -- 10. Công thức H2SO4 (Trà Vinh)
  UPDATE public.questions
     SET content_md = replace(content_md, $O$dùng để hiển thị công thức H2SO4?$O$, $N$dùng để hiển thị công thức H₂SO₄?$N$)
   WHERE strpos(content_md, $O$dùng để hiển thị công thức H2SO4?$O$) > 0
     AND strpos(content_md, '```ket-qua') = 0
     AND strpos(content_md, 'H₂SO₄') = 0;
  GET DIAGNOSTICS n = ROW_COUNT; total := total + n;
  RAISE NOTICE '10. Công thức H2SO4 (Trà Vinh): % câu', n;

  -- Phương án đúng A của câu "Hợp kim titan": đóng thẻ <strong> cho đúng cú pháp
  UPDATE public.questions
     SET options = replace(options::text, '<strong>công nghệ in 3D<strong>.', '<strong>công nghệ in 3D</strong>.')::jsonb
   WHERE strpos(content_md, 'Hợp kim <i>titan</i>') > 0
     AND strpos(options::text, '<strong>công nghệ in 3D<strong>.') > 0;
  GET DIAGNOSTICS n = ROW_COUNT;
  RAISE NOTICE 'Sửa phương án A câu titan: % câu', n;

  UPDATE public.question_keys k
     SET explanation_md = replace(k.explanation_md, '<strong>công nghệ in 3D<strong>.', '<strong>công nghệ in 3D</strong>.')
    FROM public.questions q
   WHERE q.id = k.question_id
     AND strpos(q.content_md, 'Hợp kim <i>titan</i>') > 0
     AND strpos(k.explanation_md, '<strong>công nghệ in 3D<strong>.') > 0;

  RAISE NOTICE 'Tổng số câu đã sửa phần kết quả: %', total;
END
$MIG$;

COMMIT;
