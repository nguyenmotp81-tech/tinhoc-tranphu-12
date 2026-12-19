-- ============================================================================
-- 0017_supplement_theory_for_exam.sql
-- Bổ sung 12 bài lý thuyết còn thiếu so với Yêu cầu cần đạt GDPT 2018 và
-- ma trận đề thi TN THPT môn Tin học, gắn vào đúng chủ đề tương ứng:
--   12-A (2 bài), 12-B, 12-D, 12-F, 12-G, 12-F-ICT, 12-F-CS,
--   11-F, 11-F-ICT, 11-F-CS, 10-F (mỗi chủ đề 1 bài).
-- Mỗi bài kèm 2 câu kiểm tra nhanh (có đáp án và lời giải).
-- Chạy lại nhiều lần an toàn (idempotent, khóa theo slug bài học).
-- ============================================================================

DO $$
DECLARE
  v_12a      uuid;
  v_12b      uuid;
  v_12d      uuid;
  v_12f      uuid;
  v_12g      uuid;
  v_12f_ict  uuid;
  v_12f_cs   uuid;
  v_11f      uuid;
  v_11f_ict  uuid;
  v_11f_cs   uuid;
  v_10f      uuid;
  v_lesson_id uuid;
  v_q_id      uuid;
BEGIN
  SELECT id INTO v_12a      FROM public.topics WHERE code IN ('12-A', 'A') LIMIT 1;
  SELECT id INTO v_12b      FROM public.topics WHERE code IN ('12-B', 'B') LIMIT 1;
  SELECT id INTO v_12d      FROM public.topics WHERE code IN ('12-D', 'D') LIMIT 1;
  SELECT id INTO v_12f      FROM public.topics WHERE code IN ('12-F', 'F') LIMIT 1;
  SELECT id INTO v_12g      FROM public.topics WHERE code IN ('12-G', 'G') LIMIT 1;
  SELECT id INTO v_12f_ict  FROM public.topics WHERE code IN ('12-F-ICT', 'ICT-2') LIMIT 1;
  SELECT id INTO v_12f_cs   FROM public.topics WHERE code IN ('12-F-CS', 'CS-1') LIMIT 1;
  SELECT id INTO v_11f      FROM public.topics WHERE code IN ('11-F', 'CSDL') LIMIT 1;
  SELECT id INTO v_11f_ict  FROM public.topics WHERE code IN ('11-F-ICT', 'ICT-1') LIMIT 1;
  SELECT id INTO v_11f_cs   FROM public.topics WHERE code IN ('11-F-CS', 'CS-2') LIMIT 1;
  SELECT id INTO v_10f      FROM public.topics WHERE code IN ('10-F', 'LT') LIMIT 1;

  IF v_12a IS NULL THEN RAISE EXCEPTION 'Thiếu chủ đề cho biến v_12a'; END IF;
  IF v_12b IS NULL THEN RAISE EXCEPTION 'Thiếu chủ đề cho biến v_12b'; END IF;
  IF v_12d IS NULL THEN RAISE EXCEPTION 'Thiếu chủ đề cho biến v_12d'; END IF;
  IF v_12f IS NULL THEN RAISE EXCEPTION 'Thiếu chủ đề cho biến v_12f'; END IF;
  IF v_12g IS NULL THEN RAISE EXCEPTION 'Thiếu chủ đề cho biến v_12g'; END IF;
  IF v_12f_ict IS NULL THEN RAISE EXCEPTION 'Thiếu chủ đề cho biến v_12f_ict'; END IF;
  IF v_12f_cs IS NULL THEN RAISE EXCEPTION 'Thiếu chủ đề cho biến v_12f_cs'; END IF;
  IF v_11f IS NULL THEN RAISE EXCEPTION 'Thiếu chủ đề cho biến v_11f'; END IF;
  IF v_11f_ict IS NULL THEN RAISE EXCEPTION 'Thiếu chủ đề cho biến v_11f_ict'; END IF;
  IF v_11f_cs IS NULL THEN RAISE EXCEPTION 'Thiếu chủ đề cho biến v_11f_cs'; END IF;
  IF v_10f IS NULL THEN RAISE EXCEPTION 'Thiếu chủ đề cho biến v_10f'; END IF;

  -- [v_12a] Bài 3. AI có tri thức, suy luận, học & Các lĩnh vực phát triển nhờ AI
  INSERT INTO public.lessons (topic_id, title, slug, summary, content_md, estimated_minutes, xp_reward, order_index, is_published, is_key_lesson)
  VALUES (
    v_12a,
    'Bài 3. AI có tri thức, suy luận, học & Các lĩnh vực phát triển nhờ AI',
    'bai-3-ai-tri-thuc-suy-luan-hoc-va-linh-vuc-phat-trien',
    'Ví dụ cụ thể cho thấy hệ thống AI có tri thức, biết suy luận và biết học; các lĩnh vực khoa học, đời sống phát triển mạnh nhờ AI và AI tạo sinh.',
    $MD$## 🎯 Mục tiêu bài học
- Nêu được ví dụ chứng tỏ một hệ thống AI **có tri thức**, **biết suy luận** và **biết học**.
- Kể được các **lĩnh vực khoa học, công nghệ và đời sống** đang phát triển mạnh nhờ AI.
- Nhận biết **AI tạo sinh** (Generative AI) và cách dùng AI có trách nhiệm.

## 🗺️ Sơ đồ 3 năng lực "giống người" của AI
```text
        DỮ LIỆU / KINH NGHIỆM
                 │  (HỌC)
                 ▼
   ┌──────────────────────────┐   (SUY LUẬN)   ┌──────────────────┐
   │  CƠ SỞ TRI THỨC (luật,   │ ─────────────► │  KẾT LUẬN /      │
   │  sự kiện, mô hình đã học)│                │  QUYẾT ĐỊNH MỚI  │
   └──────────────────────────┘                └──────────────────┘
```

## 📊 Khối 1: Tri thức – Suy luận – Học qua ví dụ
| Năng lực | Hiểu ngắn gọn | Ví dụ hay ra đề |
| :--- | :--- | :--- |
| **Có tri thức** | Lưu trữ hiểu biết về một lĩnh vực dưới dạng sự kiện, luật, mô hình | **Hệ chuyên gia** chẩn đoán bệnh lưu hàng nghìn luật "nếu triệu chứng… thì bệnh…" |
| **Suy luận** | Từ tri thức đã có rút ra kết luận mới | Từ "sốt + ho + mất vị giác" hệ thống suy ra khả năng mắc bệnh và đề nghị xét nghiệm; AI chơi cờ suy tính các nước đi |
| **Học** | Tự cải thiện kết quả nhờ dữ liệu, kinh nghiệm (không cần lập trình lại từng luật) | Bộ **lọc thư rác** ngày càng chính xác khi người dùng đánh dấu thư; ứng dụng **nhận dạng chữ viết tay** học từ hàng triệu mẫu chữ |

## 📊 Khối 2: Lĩnh vực phát triển mạnh nhờ AI
| Lĩnh vực | Ứng dụng tiêu biểu |
| :--- | :--- |
| **Y tế** | Đọc ảnh X-quang, CT phát hiện khối u; hỗ trợ chẩn đoán; dự đoán cấu trúc protein phục vụ nghiên cứu thuốc |
| **Giáo dục** | Hệ thống học tập cá nhân hóa, chấm bài tự động, trợ lí học tập trả lời câu hỏi |
| **Giao thông** | **Xe tự lái**, camera nhận dạng biển số, điều khiển đèn tín hiệu thông minh, gợi ý đường đi tránh tắc |
| **Nông nghiệp** | Drone + camera phát hiện sâu bệnh, tưới tiêu tự động theo độ ẩm, dự báo năng suất |
| **Tài chính – Thương mại** | Phát hiện giao dịch gian lận, chấm điểm tín dụng, gợi ý sản phẩm, chatbot chăm sóc khách hàng |
| **Sản xuất** | Robot công nghiệp, kiểm tra lỗi sản phẩm bằng thị giác máy tính, bảo trì dự đoán |
| **Khoa học** | Dự báo thời tiết, phân tích dữ liệu thiên văn, mô phỏng vật liệu mới |

## 🤖 Khối 3: AI tạo sinh (Generative AI)
- **AI tạo sinh** là AI **tạo ra nội dung mới** (văn bản, hình ảnh, âm thanh, video, mã nguồn) từ yêu cầu của người dùng (prompt).
- Ví dụ: **ChatGPT, Gemini, Copilot** (chatbot, trợ lí soạn thảo, viết mã), các công cụ tạo ảnh từ mô tả.
- Vẫn là **AI hẹp (ANI)**: rất giỏi tạo nội dung nhưng **có thể sai** ("ảo giác" – bịa thông tin), có thể bị lợi dụng tạo **deepfake**.
- Dùng có trách nhiệm: **kiểm chứng** thông tin, **ghi rõ** khi có dùng AI, không nộp nguyên văn sản phẩm AI làm bài của mình, không đưa dữ liệu cá nhân nhạy cảm vào chatbot.

## 💡 Ví dụ minh họa
- **Trợ lí ảo trên điện thoại:** nghe giọng nói (nhận thức – nhận dạng tiếng nói) → hiểu câu hỏi (hiểu ngôn ngữ) → tra cứu tri thức → trả lời; càng dùng càng nhận ra giọng chủ máy tốt hơn (học).
- **Phần mềm Geogebra, WinRAR, Notepad** là phần mềm thông thường, **không phải** chatbot AI (câu hỏi có thật trong đề thi 2026).

## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️** Máy tính bỏ túi tính rất nhanh **không** phải AI vì không học, không suy luận – chỉ thực hiện đúng phép tính được lập trình sẵn.
- **⚠️** "Nhận diện khuôn mặt" là năng lực **nhận thức (thị giác máy tính)**, **không** phải "hiểu ngôn ngữ".
- **⚠️** Kết quả do AI tạo ra phải được **xem xét thận trọng, kiểm chứng** trước khi dùng – không tin tưởng tuyệt đối, không chia sẻ khi chưa kiểm tra.

## ⚡ Ghi nhớ trong 30 giây
1. **Tri thức** = biết · **Suy luận** = rút ra kết luận mới · **Học** = tự cải thiện nhờ dữ liệu.
2. AI thay đổi mạnh: **y tế, giáo dục, giao thông (xe tự lái), nông nghiệp, tài chính, sản xuất**.
3. **AI tạo sinh** (ChatGPT, Gemini, Copilot) tạo nội dung mới nhưng có thể sai → luôn kiểm chứng.$MD$,
    12, 25, 3, true, true
  )
  ON CONFLICT (slug) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    title = EXCLUDED.title,
    summary = EXCLUDED.summary,
    content_md = EXCLUDED.content_md,
    estimated_minutes = EXCLUDED.estimated_minutes,
    xp_reward = EXCLUDED.xp_reward,
    order_index = EXCLUDED.order_index,
    is_published = EXCLUDED.is_published,
    is_key_lesson = EXCLUDED.is_key_lesson
  RETURNING id INTO v_lesson_id;

  IF NOT EXISTS (SELECT 1 FROM public.questions WHERE lesson_id = v_lesson_id AND is_lesson_check = true) THEN
    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_12a, v_lesson_id, 'mcq', 'hieu', 'common',
      $QMD$Ví dụ nào sau đây thể hiện rõ nhất **khả năng học** của một hệ thống AI?$QMD$,
      '[{"key": "A", "text": "Bộ lọc thư rác ngày càng phân loại chính xác hơn khi người dùng đánh dấu thư rác."}, {"key": "B", "text": "Máy tính bỏ túi thực hiện phép nhân hai số rất lớn trong tích tắc."}, {"key": "C", "text": "Đèn đường tự bật lúc 18 giờ theo hẹn giờ cài sẵn."}, {"key": "D", "text": "Trình soạn thảo lưu tệp văn bản vào ổ cứng."}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"A"}'::jsonb, $EXP$Hệ thống tự cải thiện kết quả nhờ dữ liệu mới (thư được đánh dấu) chính là **khả năng học**. Các phương án còn lại chỉ thực hiện đúng lệnh lập trình sẵn.$EXP$);

    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_12a, v_lesson_id, 'mcq', 'biet', 'common',
      $QMD$Ứng dụng nào sau đây là một **chatbot có sử dụng AI tạo sinh**?$QMD$,
      '[{"key": "A", "text": "Geogebra."}, {"key": "B", "text": "Gemini."}, {"key": "C", "text": "WinRAR."}, {"key": "D", "text": "Notepad."}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"B"}'::jsonb, $EXP$**Gemini** (cùng với ChatGPT, Copilot) là chatbot AI tạo sinh. Geogebra là phần mềm toán, WinRAR nén tệp, Notepad soạn văn bản thô.$EXP$);

  END IF;

  -- [v_12a] Bài 4. Kết nối máy tính với các thiết bị số thông dụng
  INSERT INTO public.lessons (topic_id, title, slug, summary, content_md, estimated_minutes, xp_reward, order_index, is_published, is_key_lesson)
  VALUES (
    v_12a,
    'Bài 4. Kết nối máy tính với các thiết bị số thông dụng',
    'bai-4-ket-noi-may-tinh-voi-thiet-bi-so',
    'Các cách kết nối PC với điện thoại, ti vi thông minh, máy chiếu, đồng hồ/vòng đeo tay thông minh, kính thực tế ảo: cổng có dây (USB, HDMI) và không dây (Bluetooth, Wi-Fi).',
    $MD$## 🎯 Mục tiêu bài học
- Biết chọn **cổng/chuẩn kết nối** phù hợp giữa máy tính và thiết bị số: điện thoại, ti vi thông minh, máy chiếu, máy in, đồng hồ/vòng đeo tay thông minh, kính thực tế ảo (VR).
- Phân biệt kết nối **có dây** và **không dây**, nêu ưu – nhược điểm.

## 🗺️ Sơ đồ các kiểu kết nối
```text
                         ┌──── USB / USB-C ───► Điện thoại, máy in, chuột, USB flash
                         ├──── HDMI ──────────► Ti vi, máy chiếu, màn hình (hình + tiếng)
   [ MÁY TÍNH (PC) ] ────┤
                         ├──── Bluetooth ─────► Tai nghe, loa, đồng hồ/vòng đeo tay
                         └──── Wi-Fi ─────────► Smart TV (chiếu màn hình), máy in Wi-Fi,
                                                 điện thoại (chia sẻ tệp), kính VR
```

## 📊 Bảng chọn nhanh chuẩn kết nối
| Chuẩn | Có dây / không dây | Dùng để | Ghi nhớ |
| :--- | :--- | :--- | :--- |
| **USB / USB-C** | Có dây | Truyền dữ liệu, sạc điện thoại, kết nối máy in, chuột, bàn phím | Cắm là nhận (Plug & Play) |
| **HDMI** | Có dây | Truyền **đồng thời hình ảnh và âm thanh** chất lượng cao sang ti vi, máy chiếu | Trình chiếu bài giảng lên ti vi |
| **VGA** | Có dây | Truyền **chỉ hình ảnh** (tín hiệu tương tự) sang máy chiếu đời cũ | Không truyền âm thanh |
| **Bluetooth** | Không dây | Kết nối **tầm gần (khoảng 10 m)**, ít tốn pin: tai nghe, loa, đồng hồ/vòng đeo tay | Phải **ghép đôi (pair)** lần đầu |
| **Wi-Fi** | Không dây | Kết nối qua mạng: chiếu màn hình lên Smart TV, in qua máy in Wi-Fi, đồng bộ dữ liệu | Thiết bị phải **cùng mạng** |

## 🛠️ Thực hành 3 tình huống kết nối
### 📘 Tình huống 1: Trình chiếu bài thuyết trình từ laptop lên ti vi lớp học
1. Cắm cáp **HDMI** từ laptop sang ti vi, chọn nguồn vào (Input/Source) **HDMI** trên ti vi.
2. Trên Windows nhấn **Windows + P** → chọn **Duplicate** (nhân bản) hoặc **Extend** (mở rộng).
3. Không có cáp? Dùng **chiếu màn hình không dây** (Miracast/Smart View): laptop và ti vi phải **cùng mạng Wi-Fi**.

### 📗 Tình huống 2: Chép ảnh từ điện thoại sang máy tính
- **Cáp USB:** cắm cáp → trên điện thoại chọn chế độ **Truyền tệp (MTP)** → mở thư mục điện thoại trong File Explorer.
- **Không dây:** gửi qua **Bluetooth** (chậm, tệp nhỏ) hoặc dùng ứng dụng chia sẻ qua **Wi-Fi**/dịch vụ lưu trữ đám mây.

### 📙 Tình huống 3: Đồng hồ thông minh và kính thực tế ảo
- **Đồng hồ/vòng đeo tay thông minh** kết nối với điện thoại hoặc máy tính qua **Bluetooth** để đồng bộ bước chân, nhịp tim.
- **Kính thực tế ảo (VR)** có loại cắm cáp (USB-C/DisplayPort) vào máy tính cấu hình cao, có loại kết nối không dây qua **Wi-Fi**.

## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️** Cần cả **hình và tiếng** lên ti vi → chọn **HDMI**, không chọn VGA.
- **⚠️** Bluetooth là kết nối **tầm gần**, không dùng để truy cập Internet thay Wi-Fi.
- **⚠️** Chiếu màn hình không dây chỉ thực hiện được khi hai thiết bị **cùng một mạng** hoặc đã ghép nối trực tiếp.

## ⚡ Ghi nhớ trong 30 giây
1. **USB** = dữ liệu + sạc · **HDMI** = hình + tiếng · **VGA** = chỉ hình.
2. **Bluetooth** = không dây tầm gần, cần ghép đôi · **Wi-Fi** = không dây qua mạng.
3. Laptop lên ti vi: **HDMI + Windows + P**.$MD$,
    12, 25, 4, true, false
  )
  ON CONFLICT (slug) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    title = EXCLUDED.title,
    summary = EXCLUDED.summary,
    content_md = EXCLUDED.content_md,
    estimated_minutes = EXCLUDED.estimated_minutes,
    xp_reward = EXCLUDED.xp_reward,
    order_index = EXCLUDED.order_index,
    is_published = EXCLUDED.is_published,
    is_key_lesson = EXCLUDED.is_key_lesson
  RETURNING id INTO v_lesson_id;

  IF NOT EXISTS (SELECT 1 FROM public.questions WHERE lesson_id = v_lesson_id AND is_lesson_check = true) THEN
    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_12a, v_lesson_id, 'mcq', 'biet', 'common',
      $QMD$Để trình chiếu **cả hình ảnh và âm thanh** từ máy tính lên ti vi bằng một sợi cáp, nên dùng chuẩn kết nối nào?$QMD$,
      '[{"key": "A", "text": "VGA."}, {"key": "B", "text": "HDMI."}, {"key": "C", "text": "RJ45."}, {"key": "D", "text": "Bluetooth."}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"B"}'::jsonb, $EXP$**HDMI** truyền đồng thời hình ảnh và âm thanh. VGA chỉ truyền hình ảnh; RJ45 là đầu cáp mạng; Bluetooth không dùng cáp.$EXP$);

    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_12a, v_lesson_id, 'mcq', 'hieu', 'common',
      $QMD$Vòng đeo tay thông minh thường đồng bộ dữ liệu sức khỏe với điện thoại qua kết nối nào?$QMD$,
      '[{"key": "A", "text": "Cáp HDMI."}, {"key": "B", "text": "Cáp VGA."}, {"key": "C", "text": "Bluetooth."}, {"key": "D", "text": "Cáp quang."}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"C"}'::jsonb, $EXP$Thiết bị đeo dùng **Bluetooth** – kết nối không dây tầm gần, tiết kiệm pin, cần ghép đôi lần đầu.$EXP$);

  END IF;

  -- [v_12b] Bài 4. Mạng LAN – WAN – Internet, Các giao thức ứng dụng & Điểm phát sóng di động
  INSERT INTO public.lessons (topic_id, title, slug, summary, content_md, estimated_minutes, xp_reward, order_index, is_published, is_key_lesson)
  VALUES (
    v_12b,
    'Bài 4. Mạng LAN – WAN – Internet, Các giao thức ứng dụng & Điểm phát sóng di động',
    'bai-4-lan-wan-giao-thuc-ung-dung-diem-phat-song',
    'Phân biệt LAN, WAN, Internet; vai trò các giao thức HTTP/HTTPS, DNS, DHCP, FTP, SMTP; cách chia sẻ Internet từ điện thoại (điểm phát sóng) và Bluetooth.',
    $MD$## 🎯 Mục tiêu bài học
- Phân biệt **LAN – WAN – Internet**.
- Nêu vai trò của các **giao thức ứng dụng** thường gặp chạy trên nền **TCP/IP**.
- Thiết lập **điểm phát sóng di động** (hotspot) để chia sẻ Internet.

## 📊 Khối 1: LAN – WAN – Internet
| Loại mạng | Phạm vi | Ví dụ |
| :--- | :--- | :--- |
| **LAN** (mạng cục bộ) | Một phòng, một tòa nhà, một trường | Phòng máy Tin học nối qua Switch |
| **WLAN** | Mạng cục bộ không dây | Wi-Fi của thư viện trường |
| **WAN** (mạng diện rộng) | Thành phố, quốc gia, nhiều quốc gia | Mạng nối các chi nhánh ngân hàng |
| **Internet** | Toàn cầu – "mạng của các mạng" | Kết nối hàng tỉ thiết bị theo **TCP/IP** |

## 📊 Khối 2: Giao thức ứng dụng hay gặp
| Giao thức | Chức năng | Từ khóa nhận biết |
| :--- | :--- | :--- |
| **HTTP** | Truyền trang web giữa trình duyệt và máy chủ web | `http://` |
| **HTTPS** | HTTP có **mã hóa** (SSL/TLS) – an toàn khi đăng nhập, thanh toán | Biểu tượng ổ khóa, `https://` |
| **DNS** | **Phân giải tên miền** thành địa chỉ IP | `thptranphu.edu.vn` → `103.x.x.x` |
| **DHCP** | **Tự động cấp phát địa chỉ IP** cho thiết bị khi vào mạng | Không phải đặt IP thủ công |
| **FTP** | Truyền tệp tin giữa máy khách và máy chủ | Tải tệp lên máy chủ web |
| **SMTP** | Gửi thư điện tử | Gửi email |
| **POP3 / IMAP** | Nhận thư điện tử về máy | Đọc email |

```text
 Gõ thptranphu.edu.vn ─► DNS trả về IP ─► Trình duyệt gửi yêu cầu HTTPS
                                           ─► TCP chia gói, đánh số ─► IP định tuyến gói tới máy chủ
```

## 📱 Khối 3: Chia sẻ Internet từ điện thoại
- **Điểm phát sóng di động (Hotspot / Wi-Fi tethering):** điện thoại dùng **dữ liệu di động (4G/5G)** rồi phát Wi-Fi cho laptop, máy tính bảng.
  - Cài đặt → Kết nối → **Điểm truy cập di động** → đặt **tên mạng (SSID)** và **mật khẩu WPA2/WPA3** → bật.
- **Chia sẻ qua USB (USB tethering):** cắm cáp USB, bật "Chia sẻ kết nối qua USB".
- **Chia sẻ qua Bluetooth:** chậm, ít dùng; chỉ phù hợp tầm gần.
- Kết nối điện thoại vào Wi-Fi: Cài đặt → Wi-Fi → chọn mạng → nhập mật khẩu (hoặc quét mã QR).

## 💡 Ví dụ minh họa
- Gõ đúng tên miền nhưng không vào được web, trong khi gõ trực tiếp địa chỉ IP vẫn vào được → nghi ngờ **lỗi DNS**.
- Máy mới cắm mạng tự nhận địa chỉ `192.168.1.25` mà không cần cài đặt → nhờ **DHCP** trên Router.

## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️** **DNS** phân giải tên miền, **DHCP** cấp IP – rất hay bị đảo.
- **⚠️** **HTTPS** mã hóa đường truyền nhưng **không** đảm bảo nội dung trang web là đúng sự thật.
- **⚠️** Bật điểm phát sóng tốn **dữ liệu di động và pin**; luôn đặt mật khẩu để tránh người lạ dùng ké.

## ⚡ Ghi nhớ trong 30 giây
1. **LAN** nhỏ – **WAN** rộng – **Internet** toàn cầu.
2. **HTTP(S)** web · **DNS** tên miền→IP · **DHCP** cấp IP · **FTP** tệp · **SMTP** gửi thư.
3. **Hotspot** = điện thoại biến 4G/5G thành Wi-Fi cho thiết bị khác.$MD$,
    12, 25, 4, true, false
  )
  ON CONFLICT (slug) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    title = EXCLUDED.title,
    summary = EXCLUDED.summary,
    content_md = EXCLUDED.content_md,
    estimated_minutes = EXCLUDED.estimated_minutes,
    xp_reward = EXCLUDED.xp_reward,
    order_index = EXCLUDED.order_index,
    is_published = EXCLUDED.is_published,
    is_key_lesson = EXCLUDED.is_key_lesson
  RETURNING id INTO v_lesson_id;

  IF NOT EXISTS (SELECT 1 FROM public.questions WHERE lesson_id = v_lesson_id AND is_lesson_check = true) THEN
    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_12b, v_lesson_id, 'mcq', 'biet', 'common',
      $QMD$Giao thức nào có chức năng **chuyển tên miền** (ví dụ `vnexpress.net`) **thành địa chỉ IP**?$QMD$,
      '[{"key": "A", "text": "DHCP."}, {"key": "B", "text": "DNS."}, {"key": "C", "text": "FTP."}, {"key": "D", "text": "SMTP."}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"B"}'::jsonb, $EXP$**DNS** (Domain Name System) phân giải tên miền thành địa chỉ IP. DHCP cấp phát IP tự động, FTP truyền tệp, SMTP gửi thư.$EXP$);

    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_12b, v_lesson_id, 'mcq', 'hieu', 'common',
      $QMD$Bạn An muốn dùng gói 4G của điện thoại để laptop truy cập Internet khi không có Wi-Fi. An nên làm gì?$QMD$,
      '[{"key": "A", "text": "Bật điểm phát sóng di động (hotspot) trên điện thoại rồi cho laptop kết nối vào."}, {"key": "B", "text": "Cắm cáp HDMI từ điện thoại sang laptop."}, {"key": "C", "text": "Đặt địa chỉ IP của laptop trùng với điện thoại."}, {"key": "D", "text": "Bật chế độ máy bay trên điện thoại."}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"A"}'::jsonb, $EXP$**Điểm phát sóng di động** chia sẻ dữ liệu di động thành mạng Wi-Fi cho thiết bị khác. HDMI chỉ truyền hình ảnh/âm thanh; trùng IP gây xung đột; chế độ máy bay tắt mọi kết nối.$EXP$);

  END IF;

  -- [v_12d] Bài 3. Quy tắc ứng xử trên mạng, Bảo vệ tài khoản & Phòng tránh lừa đảo trực tuyến
  INSERT INTO public.lessons (topic_id, title, slug, summary, content_md, estimated_minutes, xp_reward, order_index, is_published, is_key_lesson)
  VALUES (
    v_12d,
    'Bài 3. Quy tắc ứng xử trên mạng, Bảo vệ tài khoản & Phòng tránh lừa đảo trực tuyến',
    'bai-3-ung-xu-mang-bao-ve-tai-khoan-phong-lua-dao',
    'Quy tắc ứng xử văn minh (netiquette), mật khẩu mạnh và xác thực hai lớp, nhận diện lừa đảo trực tuyến, tin giả, bắt nạt qua mạng và các văn bản pháp luật liên quan.',
    $MD$## 🎯 Mục tiêu bài học
- Vận dụng **quy tắc ứng xử trên mạng (netiquette)** trong các tình huống cụ thể.
- Biết cách **bảo vệ tài khoản**: mật khẩu mạnh, xác thực hai lớp.
- Nhận diện và xử lí **lừa đảo trực tuyến, tin giả, bắt nạt qua mạng**.

## 📊 Khối 1: 6 quy tắc ứng xử văn minh trên mạng
| Quy tắc | Nên làm | Không nên |
| :--- | :--- | :--- |
| **Tôn trọng** | Dùng ngôn từ lịch sự, góp ý xây dựng | Chửi bới, miệt thị, body shaming |
| **Trung thực** | Ghi nguồn khi chia sẻ, thừa nhận khi sai | Mạo danh người khác, đạo bài |
| **Kiểm chứng** | Đối chiếu nhiều nguồn chính thống trước khi chia sẻ | Lan truyền tin đồn, tin giả |
| **Riêng tư** | Xin phép trước khi đăng ảnh người khác | Tiết lộ thông tin cá nhân của bạn bè |
| **Đồng cảm** | Động viên, giúp đỡ người bị bắt nạt | "Hùa theo", bình luận ác ý |
| **Tuân thủ pháp luật** | Báo cáo nội dung vi phạm | Đăng nội dung kích động, xúc phạm |

## 🔐 Khối 2: Bảo vệ tài khoản
- **Mật khẩu mạnh:** tối thiểu **8–12 kí tự**, kết hợp **chữ hoa, chữ thường, chữ số, kí hiệu**; không dùng ngày sinh, tên, `123456`.
- **Mỗi tài khoản một mật khẩu**; có thể dùng trình quản lí mật khẩu.
- Bật **xác thực hai lớp (2FA)**: ngoài mật khẩu cần thêm mã OTP gửi về điện thoại/ứng dụng xác thực.
- **Không chia sẻ mã OTP** cho bất kì ai, kể cả người tự xưng là nhân viên ngân hàng, công an.
- **Đăng xuất** khi dùng máy công cộng; cập nhật phần mềm, cài phần mềm diệt virus.

## 🚨 Khối 3: Nhận diện lừa đảo trực tuyến
| Dấu hiệu | Ví dụ |
| :--- | :--- |
| Tạo **gấp gáp, sợ hãi** | "Tài khoản của bạn sẽ bị khóa sau 30 phút" |
| **Lợi ích quá hấp dẫn** | "Bạn trúng thưởng iPhone, chỉ cần nộp phí vận chuyển" |
| **Đường link lạ**, tên miền giả | `vietcombank-xacthuc.com` thay vì tên miền chính thức |
| **Yêu cầu thông tin nhạy cảm** | Hỏi mật khẩu, mã OTP, số thẻ |
| **Mạo danh người quen** | Tài khoản bạn bè bị chiếm nhắn "chuyển gấp tiền giúp mình" |

**Xử lí:** không bấm link, không chuyển tiền; **gọi điện xác minh** trực tiếp; báo cáo tài khoản giả mạo; báo cho người lớn, nhà trường hoặc cơ quan công an khi bị lừa hoặc bị bắt nạt.

## ⚖️ Khối 4: Văn bản pháp luật cần biết
- **Luật An ninh mạng 2018:** nghiêm cấm đăng tải thông tin sai sự thật, xúc phạm danh dự người khác, lừa đảo trên mạng.
- **Nghị định 13/2023/NĐ-CP về bảo vệ dữ liệu cá nhân:** thu thập, xử lí dữ liệu cá nhân phải có sự **đồng ý** của chủ thể dữ liệu.
- **Luật Sở hữu trí tuệ:** bảo hộ quyền tác giả với phần mềm, bài viết, hình ảnh, âm nhạc, video.

## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️** Ẩn danh trên mạng **không** có nghĩa là được nói gì cũng được – mọi hành vi vẫn chịu trách nhiệm trước pháp luật.
- **⚠️** "Chia sẻ để cảnh báo" một tin **chưa kiểm chứng** vẫn là góp phần lan truyền tin giả.
- **⚠️** Mật khẩu dài nhưng toàn chữ số dễ đoán (như ngày sinh) vẫn là mật khẩu **yếu**.

## ⚡ Ghi nhớ trong 30 giây
1. Ứng xử: **Tôn trọng – Trung thực – Kiểm chứng – Riêng tư – Đồng cảm – Đúng luật**.
2. Tài khoản: **mật khẩu mạnh + 2FA + không bao giờ đưa OTP**.
3. Lừa đảo: **gấp gáp, quá hấp dẫn, link lạ, đòi OTP** → dừng lại, xác minh, báo cáo.$MD$,
    12, 25, 3, true, false
  )
  ON CONFLICT (slug) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    title = EXCLUDED.title,
    summary = EXCLUDED.summary,
    content_md = EXCLUDED.content_md,
    estimated_minutes = EXCLUDED.estimated_minutes,
    xp_reward = EXCLUDED.xp_reward,
    order_index = EXCLUDED.order_index,
    is_published = EXCLUDED.is_published,
    is_key_lesson = EXCLUDED.is_key_lesson
  RETURNING id INTO v_lesson_id;

  IF NOT EXISTS (SELECT 1 FROM public.questions WHERE lesson_id = v_lesson_id AND is_lesson_check = true) THEN
    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_12d, v_lesson_id, 'mcq', 'hieu', 'common',
      $QMD$Mật khẩu nào sau đây **mạnh nhất**?$QMD$,
      '[{"key": "A", "text": "12345678"}, {"key": "B", "text": "nguyenvanan2008"}, {"key": "C", "text": "Tr@nPhu#2025vn"}, {"key": "D", "text": "password"}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"C"}'::jsonb, $EXP$`Tr@nPhu#2025vn` dài, kết hợp chữ hoa, chữ thường, chữ số và kí hiệu. Các mật khẩu còn lại ngắn hoặc dễ đoán (dãy số, tên + năm sinh, từ thông dụng).$EXP$);

    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_12d, v_lesson_id, 'mcq', 'van_dung', 'common',
      $QMD$Bình nhận tin nhắn từ một số lạ tự xưng nhân viên ngân hàng, yêu cầu đọc **mã OTP** vừa gửi về điện thoại để "mở khóa tài khoản". Bình nên làm gì?$QMD$,
      '[{"key": "A", "text": "Đọc mã OTP để giữ an toàn cho tài khoản."}, {"key": "B", "text": "Không cung cấp mã OTP, liên hệ tổng đài chính thức của ngân hàng để xác minh."}, {"key": "C", "text": "Gửi mã OTP cho bạn bè nhờ kiểm tra giúp."}, {"key": "D", "text": "Bấm vào đường link trong tin nhắn để xác thực."}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"B"}'::jsonb, $EXP$Ngân hàng **không bao giờ** yêu cầu khách hàng đọc mã OTP. Cần từ chối và **xác minh qua kênh chính thức**.$EXP$);

  END IF;

  -- [v_12f] Bài 7. CSS nâng cao: Đường viền, Nền, Kích thước, Kế thừa & Nhóm bộ chọn; Thẻ div – span
  INSERT INTO public.lessons (topic_id, title, slug, summary, content_md, estimated_minutes, xp_reward, order_index, is_published, is_key_lesson)
  VALUES (
    v_12f,
    'Bài 7. CSS nâng cao: Đường viền, Nền, Kích thước, Kế thừa & Nhóm bộ chọn; Thẻ div – span',
    'bai-7-css-duong-vien-nen-kich-thuoc-ke-thua',
    'Các thuộc tính CSS đường viền (border-style dashed/dotted/solid), nền, kích thước, thụt lề dòng đầu, khoảng cách dòng; tính kế thừa, nhóm bộ chọn, bộ chọn con cháu; thẻ div, span, liên kết mailto và khung iframe.',
    $MD$## 🎯 Mục tiêu bài học
- Đọc – viết được các thuộc tính **đường viền, nền, kích thước, văn bản** hay ra trong đề thi.
- Hiểu **tính kế thừa**, **nhóm bộ chọn**, **bộ chọn con cháu**.
- Dùng đúng thẻ khối **`<div>`** và thẻ nội tuyến **`<span>`**.

## 📊 Khối 1: Đường viền (border)
| Thuộc tính | Giá trị hay gặp | Ý nghĩa |
| :--- | :--- | :--- |
| `border-width` | `1px`, `3px`, `thin`, `thick` | Độ dày viền |
| `border-style` | `solid` (liền), `dashed` (nét đứt), `dotted` (chấm), `double` (đôi), `none` | Kiểu viền – **bắt buộc có** thì viền mới hiện |
| `border-color` | `red`, `#0000ff`, `rgb(0,128,0)` | Màu viền |
| `border` (viết gộp) | `border: 3px dashed blue;` | Độ dày – kiểu – màu |
| `border-radius` | `8px`, `50%` | Bo tròn góc |

```css
p.canh-bao {
  border-width: 3px;
  border-style: dashed;   /* nét đứt */
  border-color: red;
}
/* Viết gộp tương đương: border: 3px dashed red; */
```

## 📊 Khối 2: Nền, kích thước và văn bản
| Thuộc tính | Ví dụ | Tác dụng |
| :--- | :--- | :--- |
| `background-color` | `background-color: #fff3cd;` | Màu nền |
| `background-image` | `background-image: url("nen.jpg");` | Ảnh nền |
| `width` / `height` | `width: 50%; height: 200px;` | Chiều rộng / chiều cao |
| `text-indent` | `text-indent: 30px;` | **Thụt lề dòng đầu** đoạn văn |
| `line-height` | `line-height: 1.5;` | Khoảng cách giữa các dòng |
| `text-decoration` | `none`, `underline`, `line-through` | Gạch chân / gạch ngang / bỏ gạch chân liên kết |
| `font-weight` | `bold` | Chữ đậm |
| `font-style` | `italic` | Chữ nghiêng |

**Đơn vị:** `px` (điểm ảnh, cố định) · `%` (theo phần tử cha) · `em` (theo cỡ chữ phần tử cha, `2em` = gấp đôi).

## 🧬 Khối 3: Kế thừa – Nhóm bộ chọn – Bộ chọn con cháu
- **Kế thừa:** thuộc tính chữ (`color`, `font-family`, `font-size`…) đặt cho phần tử cha sẽ **truyền xuống** phần tử con nếu con không tự định nghĩa. Thuộc tính hộp (`border`, `margin`, `padding`, `background`) **không** kế thừa.
- **Nhóm bộ chọn:** `h1, h2, h3 { color: navy; }` – dấu **phẩy** áp dụng cho nhiều bộ chọn cùng lúc.
- **Bộ chọn con cháu:** `div p { color: green; }` – dấu **cách**: mọi `<p>` nằm **bên trong** `<div>`.
- **Thứ tự viết:** hai quy tắc cùng độ ưu tiên thì quy tắc **viết sau** thắng.

## 🧱 Khối 4: `<div>`, `<span>`, liên kết đặc biệt và khung
| Thẻ | Loại | Dùng để |
| :--- | :--- | :--- |
| `<div>` | Khối (block) – chiếm trọn dòng | Gom nhóm nhiều phần tử để định dạng/bố cục |
| `<span>` | Nội tuyến (inline) – nằm trong dòng | Định dạng **một phần** chữ trong đoạn |
| `<a href="mailto:gv@thptranphu.edu.vn">` | Liên kết | Mở trình soạn thư điện tử |
| `<iframe src="...">` | Khung nhúng | Nhúng trang web khác, bản đồ, video vào trang |

> Thẻ `<frame>`/`<frameset>` (chia khung) **đã lỗi thời, không còn trong HTML5** – dùng `<iframe>` thay thế.

## 🛠️ Thực hành: Đoán kết quả hiển thị
```html
<style>
  div { color: blue; font-size: 18px; border: 2px solid black; }
  div p { color: green; }
  .nho { font-size: 12px; }
</style>
<div>
  Lời chào
  <p>Chúc các em <span class="nho">thi tốt</span>!</p>
</div>
```
- "Lời chào": màu **xanh dương**, cỡ **18px** (từ `div`).
- Đoạn `<p>`: màu **xanh lá** (bộ chọn con cháu `div p`), cỡ 18px (**kế thừa** từ `div`), **không** có viền riêng (border không kế thừa).
- "thi tốt": màu xanh lá (kế thừa từ `p`), cỡ **12px** (lớp `.nho`).

## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️** Có `border-width`, `border-color` nhưng **thiếu `border-style`** → viền **không hiện**.
- **⚠️** `dashed` = nét **đứt**, `dotted` = **chấm chấm**, `solid` = nét **liền**.
- **⚠️** `p.border` chọn thẻ `<p>` có `class="border"`; `p border` (không có dấu chấm) là sai cú pháp bộ chọn lớp.
- **⚠️** `text-indent` chỉ thụt **dòng đầu tiên**, khác `padding-left` (đẩy cả khối).

## ⚡ Ghi nhớ trong 30 giây
1. `border: độ-dày kiểu màu;` – kiểu `solid/dashed/dotted/double`.
2. **Phẩy** = nhóm bộ chọn · **Cách** = con cháu · chữ **kế thừa**, hộp **không** kế thừa.
3. `<div>` khối · `<span>` nội tuyến · `mailto:` gửi thư · `<iframe>` nhúng khung.$MD$,
    15, 30, 7, true, true
  )
  ON CONFLICT (slug) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    title = EXCLUDED.title,
    summary = EXCLUDED.summary,
    content_md = EXCLUDED.content_md,
    estimated_minutes = EXCLUDED.estimated_minutes,
    xp_reward = EXCLUDED.xp_reward,
    order_index = EXCLUDED.order_index,
    is_published = EXCLUDED.is_published,
    is_key_lesson = EXCLUDED.is_key_lesson
  RETURNING id INTO v_lesson_id;

  IF NOT EXISTS (SELECT 1 FROM public.questions WHERE lesson_id = v_lesson_id AND is_lesson_check = true) THEN
    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_12f, v_lesson_id, 'mcq', 'hieu', 'common',
      $QMD$Đoạn mã CSS nào thiết lập đường viền **dày 3 pixel, kiểu nét đứt, màu đỏ** cho các đoạn văn có `class="ghichu"`?$QMD$,
      '[{"key": "A", "text": "p.ghichu {border-width: 3px; border-style: dashed; border-color: red;}"}, {"key": "B", "text": "p ghichu {border-width: 3px; border-style: dotted; border-color: red;}"}, {"key": "C", "text": "p.ghichu {border-width: 3px; border-style: solid; border-color: red;}"}, {"key": "D", "text": "p#ghichu {border: 3px dashed red;}"}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"A"}'::jsonb, $EXP$Bộ chọn lớp viết `p.ghichu`; nét đứt là `dashed`. `dotted` là chấm chấm, `solid` là nét liền, `#ghichu` là bộ chọn id.$EXP$);

    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_12f, v_lesson_id, 'mcq', 'hieu', 'common',
      $QMD$Cho CSS `div { color: blue; border: 1px solid black; }`. Đoạn `<p>` nằm trong `<div>` (không có CSS riêng) sẽ hiển thị thế nào?$QMD$,
      '[{"key": "A", "text": "Chữ màu xanh dương và có viền đen riêng."}, {"key": "B", "text": "Chữ màu xanh dương, không có viền riêng."}, {"key": "C", "text": "Chữ màu đen mặc định, có viền đen riêng."}, {"key": "D", "text": "Chữ màu đen mặc định, không có viền."}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"B"}'::jsonb, $EXP$`color` là thuộc tính chữ nên **được kế thừa**; `border` là thuộc tính hộp nên **không kế thừa**.$EXP$);

  END IF;

  -- [v_12g] Bài 3. Quản trị & Bảo trì hệ thống, Ngành học liên quan và Nhu cầu nhân lực
  INSERT INTO public.lessons (topic_id, title, slug, summary, content_md, estimated_minutes, xp_reward, order_index, is_published, is_key_lesson)
  VALUES (
    v_12g,
    'Bài 3. Quản trị & Bảo trì hệ thống, Ngành học liên quan và Nhu cầu nhân lực',
    'bai-3-quan-tri-bao-tri-he-thong-nganh-hoc-nhu-cau-nhan-luc',
    'Công việc của nghề Quản trị và bảo trì hệ thống; ngành học liên quan ở bậc cao đẳng, đại học; nhu cầu nhân lực và cách tự tìm kiếm thông tin hướng nghiệp, tuyển dụng.',
    $MD$## 🎯 Mục tiêu bài học
- Mô tả công việc của nghề **Quản trị và bảo trì hệ thống** và phân biệt với 3 nghề còn lại trong nhóm Dịch vụ – Quản trị.
- Kể được **ngành học liên quan** và **nhu cầu nhân lực** của nhóm nghề.
- Biết **tự tìm kiếm, khai thác thông tin hướng nghiệp**.

## 📊 Khối 1: Bảng tổng hợp 4 nghề trong nhóm Dịch vụ – Quản trị
| Nghề | Nhóm | Công việc chính | Kiến thức – kĩ năng thiết yếu |
| :--- | :--- | :--- | :--- |
| **Sửa chữa và bảo trì máy tính** | Dịch vụ | Lắp ráp, cài đặt, chẩn đoán, thay thế linh kiện, bảo dưỡng máy tính và thiết bị ngoại vi | **Phần cứng máy tính**, hệ điều hành, kĩ năng giao tiếp với khách hàng |
| **Quản trị mạng** | Quản trị | Thiết kế, lắp đặt, cấu hình, giám sát, khắc phục sự cố mạng | Mạng máy tính, TCP/IP, thiết bị mạng (Router, Switch) |
| **Bảo mật hệ thống thông tin** | Quản trị | Đánh giá rủi ro, thiết lập tường lửa, phát hiện – ứng phó tấn công, sao lưu dữ liệu | An toàn thông tin, mật mã, pháp luật về an ninh mạng |
| **Quản trị và bảo trì hệ thống** | Quản trị | Quản lí máy chủ, tài khoản người dùng, phân quyền, cập nhật phần mềm, sao lưu – phục hồi, đảm bảo hệ thống chạy ổn định | Hệ điều hành máy chủ, CSDL, mạng, kĩ năng xử lí sự cố |

## 🎓 Khối 2: Ngành học liên quan
- **Đại học:** Công nghệ thông tin, Khoa học máy tính, Mạng máy tính và truyền thông dữ liệu, **An toàn thông tin**, Hệ thống thông tin, Kĩ thuật máy tính.
- **Cao đẳng, trung cấp:** Kĩ thuật sửa chữa, lắp ráp máy tính; Quản trị mạng máy tính; Quản trị hệ thống.
- **Chứng chỉ nghề quốc tế** (bổ trợ): chứng chỉ phần cứng, mạng, bảo mật của các hãng công nghệ.

## 📈 Khối 3: Nhu cầu nhân lực
- Mọi cơ quan, doanh nghiệp, trường học, bệnh viện, ngân hàng đều cần người **vận hành, bảo trì, bảo mật** hệ thống CNTT.
- Chuyển đổi số, thương mại điện tử, điện toán đám mây khiến nhu cầu về **an toàn thông tin** và **quản trị hệ thống** tăng mạnh.
- Nghề sửa chữa – bảo trì máy tính có thể **tự mở dịch vụ**, phù hợp cả ở địa phương nhỏ.

## 🔎 Khối 4: Tự tìm kiếm thông tin hướng nghiệp
1. **Chương trình đào tạo:** trang tuyển sinh của các trường đại học, cao đẳng (mã ngành, môn học, tổ hợp xét tuyển).
2. **Thông báo tuyển dụng:** các trang việc làm, trang tuyển dụng của doanh nghiệp → đọc mục *mô tả công việc* và *yêu cầu ứng viên*.
3. **Giao lưu, trao đổi:** hỏi thầy cô, cựu học sinh, tham gia nhóm hướng nghiệp qua mạng xã hội, diễn đàn – chọn nguồn **đáng tin cậy**.

## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️** **Sửa chữa và bảo trì máy tính** thuộc nhóm **Dịch vụ**; ba nghề còn lại (Quản trị mạng, Bảo mật HTTT, Quản trị và bảo trì hệ thống) thuộc nhóm **Quản trị**.
- **⚠️** Thiết kế đồ họa, kiểm thử phần mềm, lập trình viên **không** thuộc nhóm Dịch vụ – Quản trị.
- **⚠️** Người làm nghề sửa chữa máy tính bắt buộc có kiến thức **phần cứng máy tính**.

## ⚡ Ghi nhớ trong 30 giây
1. **Dịch vụ:** Sửa chữa – bảo trì máy tính. **Quản trị:** Mạng · Bảo mật HTTT · Quản trị – bảo trì hệ thống.
2. Ngành học: CNTT, Mạng máy tính, An toàn thông tin, Hệ thống thông tin.
3. Thông tin nghề: **chương trình đào tạo + tin tuyển dụng + giao lưu nguồn tin cậy**.$MD$,
    10, 25, 3, true, false
  )
  ON CONFLICT (slug) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    title = EXCLUDED.title,
    summary = EXCLUDED.summary,
    content_md = EXCLUDED.content_md,
    estimated_minutes = EXCLUDED.estimated_minutes,
    xp_reward = EXCLUDED.xp_reward,
    order_index = EXCLUDED.order_index,
    is_published = EXCLUDED.is_published,
    is_key_lesson = EXCLUDED.is_key_lesson
  RETURNING id INTO v_lesson_id;

  IF NOT EXISTS (SELECT 1 FROM public.questions WHERE lesson_id = v_lesson_id AND is_lesson_check = true) THEN
    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_12g, v_lesson_id, 'mcq', 'biet', 'common',
      $QMD$Nghề nào sau đây thuộc **nhóm nghề Dịch vụ** trong ngành Công nghệ thông tin?$QMD$,
      '[{"key": "A", "text": "Quản trị mạng máy tính."}, {"key": "B", "text": "Bảo mật hệ thống thông tin."}, {"key": "C", "text": "Sửa chữa và bảo trì máy tính."}, {"key": "D", "text": "Quản trị và bảo trì hệ thống."}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"C"}'::jsonb, $EXP$**Sửa chữa và bảo trì máy tính** thuộc nhóm Dịch vụ; ba nghề còn lại thuộc nhóm Quản trị.$EXP$);

    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_12g, v_lesson_id, 'mcq', 'hieu', 'common',
      $QMD$Công việc **quản lí tài khoản người dùng, phân quyền, cập nhật và sao lưu – phục hồi máy chủ** là công việc chính của nghề nào?$QMD$,
      '[{"key": "A", "text": "Sửa chữa và bảo trì máy tính."}, {"key": "B", "text": "Quản trị và bảo trì hệ thống."}, {"key": "C", "text": "Thiết kế đồ họa."}, {"key": "D", "text": "Kiểm thử phần mềm."}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"B"}'::jsonb, $EXP$Đây là công việc đặc trưng của **Quản trị và bảo trì hệ thống**, nhằm đảm bảo hệ thống vận hành ổn định, an toàn.$EXP$);

  END IF;

  -- [v_11f] Bài 4. Khái niệm nền tảng: CSDL, Hệ QTCSDL, Các loại khóa & Truy vấn lọc dữ liệu
  INSERT INTO public.lessons (topic_id, title, slug, summary, content_md, estimated_minutes, xp_reward, order_index, is_published, is_key_lesson)
  VALUES (
    v_11f,
    'Bài 4. Khái niệm nền tảng: CSDL, Hệ QTCSDL, Các loại khóa & Truy vấn lọc dữ liệu',
    'bai-4-khai-niem-nen-tang-csdl-khoa-truy-van-loc',
    'Phân biệt CSDL – hệ QTCSDL – hệ CSDL; các yêu cầu của hệ CSDL (nhất quán, toàn vẹn, độc lập, không dư thừa, bảo mật); khóa dự tuyển, khóa chính, khóa ngoài; các phép lọc LIKE, BETWEEN, IN, IS NULL, DISTINCT và biện pháp bảo mật.',
    $MD$## 🎯 Mục tiêu bài học
- Phân biệt **CSDL – Hệ quản trị CSDL – Hệ CSDL**.
- Nêu các **yêu cầu cơ bản** của một hệ CSDL và vì sao cần CSDL cho bài toán quản lí.
- Phân biệt **khóa dự tuyển, khóa chính, khóa ngoài**; viết được truy vấn lọc dữ liệu.

## 🗺️ Sơ đồ hệ CSDL
```text
   NGƯỜI DÙNG ──► PHẦN MỀM ỨNG DỤNG ──► HỆ QUẢN TRỊ CSDL ──► CƠ SỞ DỮ LIỆU
   (HS, GV)       (web quản lí điểm)    (MySQL, SQL Server)   (các bảng dữ liệu)
   └──────────────────────────── HỆ CƠ SỞ DỮ LIỆU ───────────────────────────┘
```

## 📊 Khối 1: Thuật ngữ cốt lõi
| Khái niệm | Định nghĩa ngắn |
| :--- | :--- |
| **Cơ sở dữ liệu (CSDL)** | Tập hợp dữ liệu **có liên quan**, được tổ chức, lưu trữ trên máy tính để nhiều người khai thác |
| **Hệ quản trị CSDL** | Phần mềm để **tạo lập, cập nhật, truy vấn, bảo mật** CSDL (MySQL, SQL Server, Oracle, PostgreSQL) |
| **Hệ CSDL** | CSDL + Hệ QTCSDL + phần mềm ứng dụng (và con người khai thác) |
| **Bảng (quan hệ)** | Gồm các **hàng (bản ghi)** và **cột (trường/thuộc tính)** |
| **Bản ghi** | Một hàng – thông tin về một đối tượng (một học sinh) |
| **Trường** | Một cột – một thuộc tính (Họ tên, Ngày sinh), có **kiểu dữ liệu** xác định |

## 📊 Khối 2: 5 yêu cầu của hệ CSDL
| Yêu cầu | Ý nghĩa |
| :--- | :--- |
| **Tính nhất quán** | Một dữ liệu ở mọi nơi phải giống nhau, không mâu thuẫn |
| **Tính toàn vẹn** | Dữ liệu thỏa các ràng buộc (điểm từ 0 đến 10, khóa không trùng) |
| **Tính độc lập** | Thay đổi cách lưu trữ không làm hỏng chương trình ứng dụng |
| **Không dư thừa** | Hạn chế lưu lặp lại một dữ liệu ở nhiều nơi → tránh sai lệch, tốn bộ nhớ |
| **An toàn, bảo mật** | Chỉ người có quyền mới được xem, sửa; có sao lưu phục hồi |

## 🔑 Khối 3: Các loại khóa
| Khóa | Đặc điểm | Ví dụ bảng `HOCSINH(MaHS, SoCCCD, HoTen, MaLop)` |
| :--- | :--- | :--- |
| **Khóa (dự tuyển)** | Tập thuộc tính xác định **duy nhất** mỗi bản ghi | `MaHS`, `SoCCCD` |
| **Khóa chính** | Một khóa được **chọn** làm khóa chính; **không trùng, không rỗng (NULL)** | `MaHS` |
| **Khóa ngoài** | Thuộc tính tham chiếu tới **khóa chính của bảng khác** → tạo liên kết | `MaLop` tham chiếu `LOP(MaLop)` |

## 💻 Khối 4: Truy vấn lọc dữ liệu
```sql
-- Học sinh có họ "Nguyễn"
SELECT * FROM HOCSINH WHERE HoTen LIKE 'Nguyễn%';
-- Điểm từ 8 đến 10 (bao gồm cả 8 và 10)
SELECT * FROM DIEM WHERE Diem BETWEEN 8 AND 10;
-- Học sinh thuộc một trong ba lớp
SELECT * FROM HOCSINH WHERE MaLop IN ('12A1', '12A2', '12A3');
-- Học sinh chưa có số điện thoại
SELECT * FROM HOCSINH WHERE SoDT IS NULL;
-- Danh sách các lớp (không lặp lại)
SELECT DISTINCT MaLop FROM HOCSINH;
```
- `%` thay cho **nhiều kí tự**, `_` thay cho **đúng 1 kí tự** trong `LIKE`.

## 🔒 Khối 5: Biện pháp bảo mật CSDL
- **Xác thực** người dùng (tài khoản, mật khẩu) và **phân quyền** theo vai trò.
- **Mã hóa** dữ liệu nhạy cảm; **sao lưu** định kì để phục hồi khi sự cố.
- Ghi **nhật kí (log)** truy cập để phát hiện truy cập trái phép.
- Chính sách, ý thức người dùng: không chia sẻ tài khoản, đặt mật khẩu mạnh.

## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️** Hệ QTCSDL là **phần mềm**, CSDL là **dữ liệu** – không đồng nhất hai khái niệm.
- **⚠️** Khóa chính **không được để trống** và **không trùng**; khóa ngoài **có thể lặp lại** (nhiều HS cùng một lớp).
- **⚠️** Viết `= NULL` là sai, phải viết `IS NULL`.

## ⚡ Ghi nhớ trong 30 giây
1. **CSDL** = dữ liệu · **Hệ QTCSDL** = phần mềm · **Hệ CSDL** = cả hai + ứng dụng.
2. 5 yêu cầu: **Nhất quán – Toàn vẹn – Độc lập – Không dư thừa – Bảo mật**.
3. Lọc: `LIKE`, `BETWEEN`, `IN`, `IS NULL`, `DISTINCT`.$MD$,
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
    is_published = EXCLUDED.is_published,
    is_key_lesson = EXCLUDED.is_key_lesson
  RETURNING id INTO v_lesson_id;

  IF NOT EXISTS (SELECT 1 FROM public.questions WHERE lesson_id = v_lesson_id AND is_lesson_check = true) THEN
    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_11f, v_lesson_id, 'mcq', 'biet', 'common',
      $QMD$Phần mềm **MySQL** đóng vai trò nào trong một hệ cơ sở dữ liệu?$QMD$,
      '[{"key": "A", "text": "Là cơ sở dữ liệu chứa các bảng điểm."}, {"key": "B", "text": "Là hệ quản trị cơ sở dữ liệu."}, {"key": "C", "text": "Là thiết bị lưu trữ dữ liệu."}, {"key": "D", "text": "Là một bảng trong cơ sở dữ liệu."}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"B"}'::jsonb, $EXP$**MySQL** là **hệ quản trị CSDL** – phần mềm dùng để tạo lập, cập nhật, truy vấn và bảo mật CSDL.$EXP$);

    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_11f, v_lesson_id, 'mcq', 'hieu', 'common',
      $QMD$Câu lệnh SQL nào lấy ra các học sinh **chưa có số điện thoại** (trường `SoDT` rỗng)?$QMD$,
      '[{"key": "A", "text": "SELECT * FROM HOCSINH WHERE SoDT = NULL;"}, {"key": "B", "text": "SELECT * FROM HOCSINH WHERE SoDT IS NULL;"}, {"key": "C", "text": "SELECT * FROM HOCSINH WHERE SoDT = 0;"}, {"key": "D", "text": "SELECT NULL FROM HOCSINH;"}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"B"}'::jsonb, $EXP$Kiểm tra giá trị rỗng phải dùng `IS NULL`; phép so sánh `= NULL` luôn không cho kết quả đúng.$EXP$);

  END IF;

  -- [v_11f_cs] Bài 4 (CS). Phép toán tích cực, Quy tắc tính độ phức tạp, Làm mịn dần & Tạo thư viện
  INSERT INTO public.lessons (topic_id, title, slug, summary, content_md, estimated_minutes, xp_reward, order_index, is_published, is_key_lesson)
  VALUES (
    v_11f_cs,
    'Bài 4 (CS). Phép toán tích cực, Quy tắc tính độ phức tạp, Làm mịn dần & Tạo thư viện',
    'bai-4-cs-phep-toan-tich-cuc-lam-min-dan-thu-vien',
    'Phép toán tích cực, quy tắc cộng và quy tắc nhân khi xác định độ phức tạp thời gian; phương pháp làm mịn dần; thiết kế chương trình theo mô-đun và tạo thư viện Python riêng để import.',
    $MD$## 🎯 Mục tiêu bài học
- Xác định **phép toán tích cực** và vận dụng **quy tắc cộng, quy tắc nhân** để tính độ phức tạp.
- Giải thích và vận dụng phương pháp **làm mịn dần**.
- **Tạo thư viện (mô-đun)** Python riêng và dùng lại bằng `import`.

## 📊 Khối 1: Phép toán tích cực & quy tắc tính độ phức tạp
- **Phép toán tích cực:** phép toán được thực hiện **nhiều lần nhất**, quyết định thời gian chạy (thường là phép so sánh/gán trong vòng lặp trong cùng).
- Ước lượng độ phức tạp bằng cách **đếm số lần thực hiện phép toán tích cực** theo n, giữ lại thành phần **lớn nhất**, bỏ hằng số.

| Quy tắc | Phát biểu | Ví dụ |
| :--- | :--- | :--- |
| **Quy tắc cộng** | Hai đoạn chương trình **nối tiếp** O(f) và O(g) → O(max(f, g)) | Vòng lặp O(n) rồi vòng lặp O(n²) → **O(n²)** |
| **Quy tắc nhân** | Hai vòng lặp **lồng nhau** O(f) và O(g) → O(f·g) | `for i` (n lần) chứa `for j` (n lần) → **O(n²)** |
| **Bỏ hằng số** | O(3n + 5) = O(n) | Ba vòng lặp nối tiếp mỗi vòng n lần → O(n) |

```python
s = 0
for i in range(n):          # n lần
    s = s + i               # O(n)
for i in range(n):          # n lần
    for j in range(n):      # n lần  → quy tắc nhân: n*n
        s = s + i * j       # phép toán tích cực
# Quy tắc cộng: O(n) + O(n^2) = O(n^2)
```

| Độ phức tạp | Ví dụ thuật toán |
| :--- | :--- |
| **O(1)** | Truy cập `a[i]`, hoán đổi hai biến |
| **O(log n)** | Tìm kiếm nhị phân |
| **O(n)** | Tìm kiếm tuần tự, tính tổng mảng |
| **O(n²)** | Sắp xếp chọn, chèn, nổi bọt (trường hợp xấu nhất) |

## 🪜 Khối 2: Phương pháp làm mịn dần
- Bắt đầu từ **ý tưởng tổng quát**, chia thành các bước lớn, rồi **chi tiết hóa dần** từng bước cho tới khi viết được thành câu lệnh.
- Ví dụ "Đếm số nguyên tố trong danh sách A":
  1. *Bước 1 (tổng quát):* Duyệt từng phần tử của A, nếu là số nguyên tố thì tăng biến đếm.
  2. *Bước 2 (làm mịn):* "Kiểm tra x nguyên tố" ⇒ x ≥ 2 và không chia hết cho số nào từ 2 đến √x.
  3. *Bước 3:* Viết hàm `la_nguyen_to(x)` và vòng lặp chính bằng Python.

## 🧩 Khối 3: Thiết kế mô-đun & tạo thư viện
- **Mô-đun hóa:** chia chương trình thành các hàm/tệp độc lập, mỗi phần làm một việc.
- **Lợi ích:** nhiều người **làm việc đồng thời**, **dễ bảo trì, nâng cấp**, **tái sử dụng** cho chương trình khác, dễ kiểm thử từng phần.

```python
# Tệp toanhoc.py  (thư viện tự tạo)
def la_nguyen_to(x):
    if x < 2:
        return False
    i = 2
    while i * i <= x:
        if x % i == 0:
            return False
        i = i + 1
    return True

def tong_chu_so(n):
    s = 0
    while n > 0:
        s = s + n % 10
        n = n // 10
    return s
```
```python
# Tệp chuongtrinh.py (đặt cùng thư mục với toanhoc.py)
import toanhoc
A = [2, 9, 11, 15, 17]
dem = 0
for x in A:
    if toanhoc.la_nguyen_to(x):
        dem = dem + 1
print(dem)                       # 3
print(toanhoc.tong_chu_so(2025)) # 9
# Hoặc: from toanhoc import la_nguyen_to
```

## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️** Hai vòng lặp **nối tiếp** dùng quy tắc **cộng** (lấy max), **không** nhân.
- **⚠️** Kiểm thử giúp **phát hiện lỗi, tăng độ tin cậy** nhưng **không chứng minh** được chương trình đúng hoàn toàn.
- **⚠️** Tệp thư viện phải đặt **cùng thư mục** (hoặc trong đường dẫn tìm kiếm của Python) thì mới `import` được; tên tệp không gồm đuôi `.py` khi import.

## ⚡ Ghi nhớ trong 30 giây
1. **Phép toán tích cực** = phép thực hiện nhiều nhất → đếm nó để ra Big-O.
2. **Nối tiếp → cộng (lấy max)** · **Lồng nhau → nhân**.
3. **Làm mịn dần**: tổng quát → chi tiết. **Mô-đun/thư viện**: làm song song, dễ bảo trì, tái sử dụng.$MD$,
    15, 30, 4, true, true
  )
  ON CONFLICT (slug) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    title = EXCLUDED.title,
    summary = EXCLUDED.summary,
    content_md = EXCLUDED.content_md,
    estimated_minutes = EXCLUDED.estimated_minutes,
    xp_reward = EXCLUDED.xp_reward,
    order_index = EXCLUDED.order_index,
    is_published = EXCLUDED.is_published,
    is_key_lesson = EXCLUDED.is_key_lesson
  RETURNING id INTO v_lesson_id;

  IF NOT EXISTS (SELECT 1 FROM public.questions WHERE lesson_id = v_lesson_id AND is_lesson_check = true) THEN
    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_11f_cs, v_lesson_id, 'mcq', 'hieu', 'cs',
      $QMD$Một chương trình gồm một vòng lặp n lần, **tiếp theo sau** là hai vòng lặp lồng nhau, mỗi vòng n lần. Độ phức tạp thời gian của chương trình là:$QMD$,
      '[{"key": "A", "text": "O(n)."}, {"key": "B", "text": "O(n³)."}, {"key": "C", "text": "O(n²)."}, {"key": "D", "text": "O(2n)."}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"C"}'::jsonb, $EXP$Hai vòng lồng nhau: quy tắc nhân → O(n²). Nối tiếp với O(n): quy tắc cộng → O(max(n, n²)) = **O(n²)**.$EXP$);

    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_11f_cs, v_lesson_id, 'mcq', 'biet', 'cs',
      $QMD$Lợi ích nào sau đây **không** phải là lợi ích của việc thiết kế chương trình theo mô-đun?$QMD$,
      '[{"key": "A", "text": "Nhiều người có thể làm việc đồng thời."}, {"key": "B", "text": "Dễ bảo trì, nâng cấp chương trình."}, {"key": "C", "text": "Có thể tái sử dụng mô-đun cho chương trình khác."}, {"key": "D", "text": "Chứng minh được chương trình hoàn toàn không có lỗi."}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"D"}'::jsonb, $EXP$Mô-đun hóa giúp làm việc song song, dễ bảo trì và tái sử dụng, nhưng **không** chứng minh được chương trình không có lỗi.$EXP$);

  END IF;

  -- [v_12f_cs] Bài 4 (CS). Quy trình Học máy, Ứng dụng thực tế & Thành tựu của Khoa học dữ liệu
  INSERT INTO public.lessons (topic_id, title, slug, summary, content_md, estimated_minutes, xp_reward, order_index, is_published, is_key_lesson)
  VALUES (
    v_12f_cs,
    'Bài 4 (CS). Quy trình Học máy, Ứng dụng thực tế & Thành tựu của Khoa học dữ liệu',
    'bai-4-cs-quy-trinh-hoc-may-ung-dung-thanh-tuu-khdl',
    'Các bước xây dựng mô hình học máy (thu thập, gán nhãn, chia tập huấn luyện – kiểm tra, đánh giá), hiện tượng quá khớp; vai trò học máy trong lọc thư rác, chẩn đoán, phân tích thị trường, nhận dạng tiếng nói, dịch tự động; thành tựu của khoa học dữ liệu.',
    $MD$## 🎯 Mục tiêu bài học
- Mô tả **quy trình xây dựng mô hình học máy**.
- Nêu **vai trò của học máy** trong các công việc thực tế.
- Kể được **mục tiêu và thành tựu** của Khoa học dữ liệu.

## 🗺️ Sơ đồ quy trình học máy
```text
 1. Thu thập dữ liệu ─► 2. Làm sạch & gán nhãn ─► 3. Chia dữ liệu
                                                    ├─ Tập HUẤN LUYỆN (≈ 70–80%) ─► 4. Huấn luyện mô hình
                                                    └─ Tập KIỂM TRA  (≈ 20–30%) ─► 5. Đánh giá độ chính xác
                                                                                     ─► 6. Triển khai & cập nhật
```
- **Tập huấn luyện:** dùng để mô hình học. **Tập kiểm tra:** dữ liệu mô hình **chưa thấy**, dùng để đánh giá khách quan.
- **Quá khớp (overfitting):** mô hình "học thuộc" tập huấn luyện, đạt kết quả rất cao trên dữ liệu cũ nhưng **dự đoán kém trên dữ liệu mới**.
- Dữ liệu càng **nhiều, đa dạng, đúng nhãn** thì mô hình càng tốt; dữ liệu lệch → mô hình **thiên vị**.

## 📊 Khối 1: Vai trò của học máy trong thực tế
| Công việc | Mô hình học gì? | Phương pháp |
| :--- | :--- | :--- |
| **Lọc thư rác** | Học từ thư đã gán nhãn "rác / không rác" | Có giám sát (phân loại) |
| **Chẩn đoán bệnh** | Học từ ảnh y tế, triệu chứng đã có kết luận của bác sĩ | Có giám sát |
| **Phân tích thị trường** | Nhóm khách hàng có hành vi mua sắm giống nhau | **Không giám sát** (phân cụm) |
| **Nhận dạng tiếng nói, chữ viết** | Học từ hàng triệu mẫu giọng nói, chữ viết kèm văn bản đúng | Có giám sát |
| **Dịch tự động** | Học từ các cặp câu song ngữ | Có giám sát |
| **Gợi ý sản phẩm, video** | Học từ lịch sử xem, mua của người dùng | Kết hợp nhiều phương pháp |

## 📊 Khối 2: Khoa học dữ liệu – mục tiêu và thành tựu
- **Mục tiêu:** khai thác **tri thức, thông tin hữu ích** từ dữ liệu để **hỗ trợ ra quyết định**, dự báo, tối ưu hoạt động.
- **Quy trình:** thu thập → làm sạch → phân tích, khám phá → **trực quan hóa** → rút ra tri thức.
- **Thành tựu tiêu biểu:**
  - **Y học:** phân tích dữ liệu gen, dự đoán cấu trúc protein, phát hiện dịch bệnh sớm.
  - **Kinh doanh:** dự báo nhu cầu, cá nhân hóa quảng cáo, phát hiện gian lận thẻ.
  - **Giao thông, đô thị:** dự báo ùn tắc, tối ưu tuyến xe buýt.
  - **Khoa học:** dự báo thời tiết, phân tích dữ liệu thiên văn khổng lồ.
- **Máy tính và thuật toán hiệu quả** giúp xử lí khối dữ liệu lớn mà con người không thể làm thủ công: lưu trữ phân tán, tính toán song song, thuật toán O(n log n) thay O(n²).

## 💡 Ví dụ minh họa
- Một trường muốn dự đoán học sinh có nguy cơ học yếu: thu thập điểm, chuyên cần các năm trước (đã biết kết quả) → gán nhãn → chia 80% huấn luyện, 20% kiểm tra → đánh giá → dùng để **hỗ trợ** giáo viên quan tâm sớm (quyết định cuối cùng vẫn do con người).

## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️** **Không** cần dùng toàn bộ dữ liệu để huấn luyện – phải **giữ lại một phần** làm tập kiểm tra.
- **⚠️** Phân nhóm khách hàng **chưa có nhãn** → **học không giám sát**; dữ liệu đã gán nhãn "tích cực/tiêu cực" → **có giám sát**.
- **⚠️** Đánh giá chất lượng mô hình dựa vào **độ chính xác trên tập kiểm tra**, không chỉ trên tập huấn luyện.

## ⚡ Ghi nhớ trong 30 giây
1. Quy trình: **Thu thập → Gán nhãn → Chia tập → Huấn luyện → Đánh giá → Triển khai**.
2. **Quá khớp** = giỏi dữ liệu cũ, kém dữ liệu mới.
3. Học máy: **lọc thư rác, chẩn đoán, phân tích thị trường, nhận dạng tiếng nói – chữ viết, dịch tự động**.$MD$,
    12, 25, 4, true, false
  )
  ON CONFLICT (slug) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    title = EXCLUDED.title,
    summary = EXCLUDED.summary,
    content_md = EXCLUDED.content_md,
    estimated_minutes = EXCLUDED.estimated_minutes,
    xp_reward = EXCLUDED.xp_reward,
    order_index = EXCLUDED.order_index,
    is_published = EXCLUDED.is_published,
    is_key_lesson = EXCLUDED.is_key_lesson
  RETURNING id INTO v_lesson_id;

  IF NOT EXISTS (SELECT 1 FROM public.questions WHERE lesson_id = v_lesson_id AND is_lesson_check = true) THEN
    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_12f_cs, v_lesson_id, 'mcq', 'hieu', 'cs',
      $QMD$Vì sao khi xây dựng mô hình học máy cần tách riêng một phần dữ liệu làm **tập kiểm tra**?$QMD$,
      '[{"key": "A", "text": "Để mô hình được huấn luyện nhanh hơn."}, {"key": "B", "text": "Để đánh giá khách quan khả năng dự đoán của mô hình trên dữ liệu chưa từng thấy."}, {"key": "C", "text": "Để giảm dung lượng lưu trữ."}, {"key": "D", "text": "Vì tập kiểm tra không cần gán nhãn."}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"B"}'::jsonb, $EXP$Tập kiểm tra là dữ liệu mô hình **chưa thấy** khi học, giúp đánh giá khách quan và phát hiện hiện tượng quá khớp.$EXP$);

    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_12f_cs, v_lesson_id, 'mcq', 'hieu', 'cs',
      $QMD$Một siêu thị muốn **chia khách hàng thành các nhóm** có thói quen mua sắm giống nhau, khi chưa biết trước có những nhóm nào. Nên dùng phương pháp nào?$QMD$,
      '[{"key": "A", "text": "Học có giám sát."}, {"key": "B", "text": "Học không giám sát."}, {"key": "C", "text": "Mô phỏng."}, {"key": "D", "text": "Tìm kiếm nhị phân."}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"B"}'::jsonb, $EXP$Dữ liệu **chưa có nhãn**, mục tiêu tìm các nhóm tương đồng (phân cụm) → **học không giám sát**.$EXP$);

  END IF;

  -- [v_10f] Bài 4. Phương thức của Xâu & Danh sách, break – continue, Vòng lặp lồng nhau & Gỡ lỗi
  INSERT INTO public.lessons (topic_id, title, slug, summary, content_md, estimated_minutes, xp_reward, order_index, is_published, is_key_lesson)
  VALUES (
    v_10f,
    'Bài 4. Phương thức của Xâu & Danh sách, break – continue, Vòng lặp lồng nhau & Gỡ lỗi',
    'bai-4-phuong-thuc-xau-danh-sach-break-continue-go-loi',
    'Các phương thức hay thi của list (append, insert, remove, pop, sort, index, count) và str (upper, lower, isupper, isdigit, find, replace, split, join), cắt lát, hàm sum/max/min/abs/round, lệnh break – continue, vòng lặp lồng nhau và các loại lỗi chương trình.',
    $MD$## 🎯 Mục tiêu bài học
- Dùng đúng các **phương thức của danh sách và xâu kí tự** hay xuất hiện trong đề thi.
- Hiểu tác dụng của **`break`, `continue`** và chạy tay **vòng lặp lồng nhau**.
- Nhận biết các **loại lỗi** thường gặp và cách gỡ lỗi.

## 📊 Khối 1: Phương thức của danh sách (`list`)
| Lệnh | Tác dụng | Ví dụ với `A = [3, 1, 4]` |
| :--- | :--- | :--- |
| `A.append(x)` | Thêm x vào **cuối** | `A.append(5)` → `[3, 1, 4, 5]` |
| `A.insert(i, x)` | Chèn x vào **vị trí i** | `A.insert(0, 9)` → `[9, 3, 1, 4]` |
| `A.remove(x)` | Xóa **phần tử đầu tiên có giá trị x** | `A.remove(1)` → `[3, 4]` |
| `A.pop(i)` | Xóa và trả về phần tử ở **chỉ số i** (mặc định cuối) | `A.pop()` → trả về `4` |
| `del A[i]` | Xóa phần tử ở chỉ số i | `del A[0]` → `[1, 4]` |
| `A.sort()` | Sắp xếp **tăng dần** tại chỗ (`reverse=True`: giảm dần) | `[1, 3, 4]` |
| `A.index(x)` | Chỉ số của x đầu tiên | `A.index(4)` → `2` |
| `A.count(x)` | Số lần x xuất hiện | `A.count(3)` → `1` |
| `len(A)`, `sum(A)`, `max(A)`, `min(A)` | Độ dài, tổng, lớn nhất, nhỏ nhất | `3`, `8`, `4`, `1` |

## 📊 Khối 2: Phương thức của xâu (`str`) và cắt lát
| Lệnh | Kết quả với `s = "Tin Hoc 12"` |
| :--- | :--- |
| `s.upper()` / `s.lower()` | `"TIN HOC 12"` / `"tin hoc 12"` |
| `s.find("Hoc")` | `4` (vị trí đầu tiên; **không có trả về -1**) |
| `s.replace("12", "11")` | `"Tin Hoc 11"` |
| `s.split()` | `["Tin", "Hoc", "12"]` |
| `"-".join(["a", "b", "c"])` | `"a-b-c"` |
| `"A".isupper()`, `"5".isdigit()` | `True`, `True` |
| `"Hoc" in s` | `True` |
| `s[0:3]`, `s[-2:]`, `s[::-1]` | `"Tin"`, `"12"`, `"21 coH niT"` |

- Cắt lát `s[a:b:c]`: lấy từ chỉ số **a** đến **trước b**, bước **c**. Xâu **không thể sửa** từng kí tự (`s[0] = "t"` báo lỗi).
- `abs(-7)` → `7` · `round(3.14159, 2)` → `3.14` · `7 // 2` → `3` · `7 % 2` → `1` · `2 ** 3` → `8`.

## 🔁 Khối 3: `break`, `continue` và vòng lặp lồng nhau
```python
for i in range(1, 10):
    if i % 3 == 0:
        continue        # bỏ qua phần còn lại, sang lần lặp tiếp
    if i > 7:
        break           # thoát hẳn vòng lặp
    print(i, end=" ")
# In ra: 1 2 4 5 7
```
```python
dem = 0
for i in range(1, 4):           # i = 1, 2, 3
    for j in range(i, 4):       # j chạy từ i đến 3
        dem = dem + 1
print(dem)                      # 3 + 2 + 1 = 6
```

## 🛠️ Thực hành: Chạy tay đoạn chương trình
```python
s = "THPT Tran Phu 2025"
dem_hoa = 0
dem_so = 0
for c in s:
    if c.isupper():
        dem_hoa += 1
    elif c.isdigit():
        dem_so += 1
print(dem_hoa, dem_so)          # 6 4
```
- Chữ in hoa: T, H, P, T, T, P → **6**; chữ số: 2, 0, 2, 5 → **4**.

## 🐞 Khối 4: Các loại lỗi và gỡ lỗi
| Lỗi | Nguyên nhân | Ví dụ |
| :--- | :--- | :--- |
| **SyntaxError** (lỗi cú pháp) | Viết sai quy tắc: thiếu `:`, sai thụt lề, thiếu ngoặc | `if x > 0 print(x)` |
| **NameError** | Dùng biến/hàm chưa định nghĩa hoặc viết sai tên | `Print(x)` |
| **TypeError** | Phép toán sai kiểu | `"Tuổi: " + 17` |
| **IndexError** | Chỉ số vượt phạm vi | `A = [1, 2]; A[2]` |
| **ZeroDivisionError** | Chia cho 0 | `5 / 0` |
| **ValueError** | Giá trị không hợp lệ | `int("abc")` |
| **Lỗi logic** | Chạy được nhưng **kết quả sai** | Dùng `range(1, n)` khi cần đến n |

**Gỡ lỗi:** đọc thông báo lỗi (tên lỗi + số dòng), dùng `print()` in giá trị trung gian, **chạy tay** với bộ dữ liệu nhỏ, kiểm thử các trường hợp biên.

## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️** `A.remove(x)` xóa theo **giá trị**, `A.pop(i)` xóa theo **chỉ số**.
- **⚠️** `A.sort()` thay đổi chính danh sách và **trả về `None`**; `sorted(A)` tạo danh sách mới.
- **⚠️** `continue` **không** thoát vòng lặp – chỉ bỏ qua lần lặp hiện tại; `break` thoát vòng lặp **trong cùng** chứa nó.
- **⚠️** `s.find()` trả về **-1** khi không tìm thấy (không báo lỗi).

## ⚡ Ghi nhớ trong 30 giây
1. List: `append` cuối · `insert` vị trí · `remove` giá trị · `pop` chỉ số.
2. Str: `upper/lower`, `find` (-1), `replace`, `split/join`, `s[::-1]` đảo xâu.
3. `continue` = bỏ qua lần này · `break` = thoát vòng lặp · lỗi cú pháp ≠ lỗi logic.$MD$,
    15, 30, 4, true, true
  )
  ON CONFLICT (slug) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    title = EXCLUDED.title,
    summary = EXCLUDED.summary,
    content_md = EXCLUDED.content_md,
    estimated_minutes = EXCLUDED.estimated_minutes,
    xp_reward = EXCLUDED.xp_reward,
    order_index = EXCLUDED.order_index,
    is_published = EXCLUDED.is_published,
    is_key_lesson = EXCLUDED.is_key_lesson
  RETURNING id INTO v_lesson_id;

  IF NOT EXISTS (SELECT 1 FROM public.questions WHERE lesson_id = v_lesson_id AND is_lesson_check = true) THEN
    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_10f, v_lesson_id, 'mcq', 'hieu', 'common',
      $QMD$Cho `A = [5, 2, 8, 2]`. Sau khi thực hiện `A.remove(2)` rồi `A.append(1)`, danh sách A là:$QMD$,
      '[{"key": "A", "text": "[5, 8, 2, 1]"}, {"key": "B", "text": "[5, 8, 1]"}, {"key": "C", "text": "[5, 2, 8, 1]"}, {"key": "D", "text": "[1, 5, 8, 2]"}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"A"}'::jsonb, $EXP$`remove(2)` xóa phần tử **đầu tiên** có giá trị 2 → `[5, 8, 2]`; `append(1)` thêm vào cuối → `[5, 8, 2, 1]`.$EXP$);

    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_10f, v_lesson_id, 'mcq', 'van_dung', 'common',
      $QMD$Đoạn chương trình sau in ra gì?

```python
for i in range(1, 10):
    if i % 3 == 0:
        continue
    if i > 7:
        break
    print(i, end=" ")
```$QMD$,
      '[{"key": "A", "text": "1 2 4 5 7"}, {"key": "B", "text": "1 2 3 4 5 6 7"}, {"key": "C", "text": "1 2 4 5 7 8"}, {"key": "D", "text": "1 2"}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"A"}'::jsonb, $EXP$Bỏ qua 3 và 6 (`continue`); khi i = 8 > 7 thì `break`. Kết quả: **1 2 4 5 7**.$EXP$);

  END IF;

  -- [v_12f_ict] Bài 3 (ICT). Mẫu thiết kế, Hiển thị trên nhiều thiết bị, Tên miền & Chia sẻ quyền chỉnh sửa
  INSERT INTO public.lessons (topic_id, title, slug, summary, content_md, estimated_minutes, xp_reward, order_index, is_published, is_key_lesson)
  VALUES (
    v_12f_ict,
    'Bài 3 (ICT). Mẫu thiết kế, Hiển thị trên nhiều thiết bị, Tên miền & Chia sẻ quyền chỉnh sửa',
    'bai-3-ict-mau-thiet-ke-responsive-ten-mien-chia-se-quyen',
    'Dùng mẫu (template) và tùy biến giao diện; thiết kế đáp ứng hiển thị trên máy tính và điện thoại; nhúng nội dung từ YouTube, Google Maps, Google Forms; tên miền, lưu trữ (hosting) và phân quyền cộng tác khi xây dựng website.',
    $MD$## 🎯 Mục tiêu bài học
- Dùng **mẫu (template)** và **chủ đề (theme)** để thiết kế nhanh, tùy biến giao diện.
- Hiểu **thiết kế đáp ứng (responsive)** và cách xem trước trên nhiều thiết bị.
- Phân biệt **nhúng** với **tải lên**; hiểu **tên miền, hosting, phân quyền cộng tác**.

## 📊 Khối 1: Mẫu thiết kế và tùy biến
- **Mẫu (template):** bố cục dựng sẵn (đầu trang, thanh điều hướng, các khối nội dung, chân trang) giúp **tiết kiệm thời gian**.
- Sau khi áp dụng mẫu **vẫn thay đổi được** nội dung, màu sắc, phông chữ, hình ảnh, thêm/bớt khối.
- **Chủ đề (theme):** bộ màu sắc – phông chữ thống nhất cho **toàn bộ** website.

## 📱 Khối 2: Thiết kế đáp ứng (Responsive)
- Website **tự co giãn, sắp xếp lại bố cục** theo kích thước màn hình: máy tính, máy tính bảng, điện thoại.
- Phần mềm hiện đại (Google Sites, Mobirise…) hỗ trợ sẵn → **không cần làm hai phiên bản** website riêng.
- Dùng chức năng **Xem trước (Preview)** ở chế độ Desktop / Tablet / Mobile để phát hiện chữ tràn, ảnh vỡ bố cục **trước khi xuất bản**.

## 🔗 Khối 3: Nhúng nội dung
| Nội dung | Cách đưa vào trang | Ghi chú |
| :--- | :--- | :--- |
| Video YouTube | **Nhúng** (embed) đường liên kết / mã nhúng | Video vẫn phát từ máy chủ YouTube, **không tải về** máy chủ website |
| Bản đồ | Nhúng Google Maps | Người xem phóng to, chỉ đường trực tiếp |
| Biểu mẫu | Nhúng Google Forms | Câu trả lời lưu ở Google Forms/Sheets |
| Ảnh, tệp PDF của mình | **Tải lên (upload)** | Tệp được lưu cùng website |

## 🌐 Khối 4: Xuất bản, tên miền và cộng tác
- **Xuất bản:** đưa website lên mạng để mọi người truy cập qua địa chỉ URL.
- **Tên miền:** địa chỉ dễ nhớ của website (ví dụ `clbtinhoc-tranphu.com`); có thể dùng **địa chỉ miễn phí** do nền tảng cấp hoặc **mua tên miền riêng**.
- **Hosting (lưu trữ):** nơi đặt các tệp của website trên máy chủ; Google Sites lưu trữ sẵn, Mobirise cho phép xuất tệp để tải lên hosting.
- **Thay đổi vị trí mục trên thanh điều hướng** chỉ đổi **bố cục menu**, **không** đổi đường dẫn hay nội dung trang tương ứng.
- **Chia sẻ quyền (Google Sites):** mời cộng tác với quyền **Người chỉnh sửa** (sửa nội dung) hoặc chỉ cho **xem**; giới hạn người xem trong tổ chức hoặc công khai.

## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️** Nhúng video YouTube **không** tải video về máy chủ website.
- **⚠️** Muốn hiển thị tốt trên điện thoại **không bắt buộc** tạo hai website – dùng thiết kế đáp ứng.
- **⚠️** Sửa nội dung trên trình soạn thảo xong phải **Xuất bản lại** thì người xem mới thấy bản mới.

## ⚡ Ghi nhớ trong 30 giây
1. **Template** tiết kiệm thời gian, vẫn tùy biến được.
2. **Responsive** = một website hiển thị tốt mọi thiết bị → kiểm tra bằng **Preview**.
3. **Nhúng ≠ tải lên** · **Tên miền** = địa chỉ · **Hosting** = nơi lưu · **Chia sẻ quyền** để cộng tác.$MD$,
    10, 25, 3, true, false
  )
  ON CONFLICT (slug) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    title = EXCLUDED.title,
    summary = EXCLUDED.summary,
    content_md = EXCLUDED.content_md,
    estimated_minutes = EXCLUDED.estimated_minutes,
    xp_reward = EXCLUDED.xp_reward,
    order_index = EXCLUDED.order_index,
    is_published = EXCLUDED.is_published,
    is_key_lesson = EXCLUDED.is_key_lesson
  RETURNING id INTO v_lesson_id;

  IF NOT EXISTS (SELECT 1 FROM public.questions WHERE lesson_id = v_lesson_id AND is_lesson_check = true) THEN
    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_12f_ict, v_lesson_id, 'mcq', 'hieu', 'ict',
      $QMD$Khi nhúng một video YouTube vào trang web tạo bằng Google Sites, điều nào sau đây **đúng**?$QMD$,
      '[{"key": "A", "text": "Video được tải về và lưu trên máy chủ của website."}, {"key": "B", "text": "Video vẫn được phát từ máy chủ YouTube, trang web chỉ chứa khung phát."}, {"key": "C", "text": "Người xem phải tải video về máy mới xem được."}, {"key": "D", "text": "Video bị giảm chất lượng xuống còn ảnh tĩnh."}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"B"}'::jsonb, $EXP$**Nhúng** chỉ chèn khung phát liên kết tới YouTube; video không được tải về máy chủ website.$EXP$);

    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_12f_ict, v_lesson_id, 'mcq', 'biet', 'ict',
      $QMD$Để website hiển thị phù hợp trên cả máy tính và điện thoại, cách làm phù hợp nhất là gì?$QMD$,
      '[{"key": "A", "text": "Tạo hai website riêng cho hai loại thiết bị."}, {"key": "B", "text": "Dùng phần mềm hỗ trợ thiết kế đáp ứng và xem trước ở chế độ máy tính, điện thoại."}, {"key": "C", "text": "Chỉ dùng chữ, không dùng hình ảnh."}, {"key": "D", "text": "Thu nhỏ toàn bộ nội dung bằng phông chữ cỡ 8."}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"B"}'::jsonb, $EXP$Thiết kế **đáp ứng (responsive)** tự co giãn bố cục; kiểm tra bằng chế độ **Preview** trên nhiều thiết bị.$EXP$);

  END IF;

  -- [v_11f_ict] Bài 3 (ICT). Khai thác CSDL trên giao diện HeidiSQL, Sao lưu – Phục hồi & Ứng dụng CSDL trong tổ chức
  INSERT INTO public.lessons (topic_id, title, slug, summary, content_md, estimated_minutes, xp_reward, order_index, is_published, is_key_lesson)
  VALUES (
    v_11f_ict,
    'Bài 3 (ICT). Khai thác CSDL trên giao diện HeidiSQL, Sao lưu – Phục hồi & Ứng dụng CSDL trong tổ chức',
    'bai-3-ict-heidisql-sao-luu-phuc-hoi-ung-dung-csdl',
    'Thao tác tìm kiếm, lọc, sắp xếp, kết xuất dữ liệu trên giao diện HeidiSQL; sao lưu và phục hồi CSDL MySQL; các tổ chức cần ứng dụng CSDL và tính ưu việt của quản lí dữ liệu bằng CSDL so với bảng tính, sổ sách.',
    $MD$## 🎯 Mục tiêu bài học
- Khai thác dữ liệu trên giao diện **HeidiSQL** (kết nối hệ QTCSDL **MySQL**): lọc, sắp xếp, tìm kiếm, kết xuất.
- Thực hiện **sao lưu (backup)** và **phục hồi (restore)** CSDL.
- Nêu các **tổ chức cần CSDL** và **tính ưu việt** của quản lí dữ liệu bằng CSDL.

## 🗺️ Sơ đồ làm việc với HeidiSQL
```text
 HeidiSQL (giao diện) ──kết nối──► Máy chủ MySQL ──► CSDL "thuvien"
   │ Tab "Dữ liệu": xem, lọc, sắp xếp, sửa trực tiếp bản ghi
   │ Tab "Truy vấn": gõ câu lệnh SQL, bấm Thực thi (F9)
   └ Công cụ: Xuất CSDL thành tệp .sql (sao lưu) · Nạp tệp .sql (phục hồi)
```

## 📊 Khối 1: Khai thác dữ liệu trên giao diện
| Thao tác | Cách làm trên HeidiSQL | Câu lệnh SQL tương đương |
| :--- | :--- | :--- |
| Sắp xếp | Nháy vào tiêu đề cột | `ORDER BY` |
| Lọc | Nhập điều kiện vào ô lọc (Filter) | `WHERE` |
| Tìm kiếm chuỗi | Ô tìm kiếm nhanh | `LIKE '%...%'` |
| Sửa bản ghi | Nháy đúp vào ô, sửa, bấm Lưu | `UPDATE ... SET ...` |
| Kết xuất | Xuất lưới dữ liệu ra CSV/Excel/HTML | (công cụ xuất) |

## 💾 Khối 2: Sao lưu và phục hồi
- **Sao lưu:** chọn CSDL → **Công cụ → Xuất CSDL dưới dạng SQL** → chọn xuất cả **cấu trúc (CREATE)** và **dữ liệu (INSERT)** → lưu tệp `thuvien_backup.sql`.
- **Phục hồi:** tạo CSDL (nếu chưa có) → **Tệp → Nạp tệp SQL** → chạy tệp sao lưu.
- Nguyên tắc: sao lưu **định kì**, lưu bản sao ở **nơi khác** (ổ đĩa ngoài, đám mây), **kiểm tra** bản sao lưu phục hồi được.

## 🏢 Khối 3: Tổ chức cần ứng dụng CSDL
| Tổ chức | Dữ liệu quản lí |
| :--- | :--- |
| **Trường học** | Hồ sơ học sinh, điểm, thời khóa biểu, thư viện |
| **Bệnh viện** | Hồ sơ bệnh án, lịch khám, đơn thuốc |
| **Ngân hàng** | Tài khoản, giao dịch, khoản vay |
| **Siêu thị, sàn thương mại điện tử** | Hàng hóa, kho, hóa đơn, khách hàng |
| **Cơ quan hành chính** | Dân cư, hộ tịch, đất đai |

## 🏆 Khối 4: Vì sao quản lí bằng CSDL ưu việt hơn sổ sách, bảng tính?
- **Truy vấn nhanh** trên khối dữ liệu lớn, nhiều điều kiện phức tạp.
- **Nhiều người dùng đồng thời**, phân quyền rõ ràng.
- **Ràng buộc toàn vẹn** (khóa chính, khóa ngoài) hạn chế nhập sai, trùng.
- **Giảm dư thừa**, dữ liệu nhất quán; **sao lưu, phục hồi** dễ dàng.
- So với phần mềm quản lí hoàn chỉnh (quản lí thư viện, bán hàng): phần mềm có **giao diện thân thiện**, còn bản chất vẫn lưu trên một **CSDL** phía sau.

## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️** HeidiSQL là **phần mềm giao diện**; hệ QTCSDL thực sự lưu và xử lí dữ liệu là **MySQL/MariaDB**.
- **⚠️** Khi phục hồi, bảng cha (được tham chiếu) phải tạo **trước** bảng con có khóa ngoài.
- **⚠️** Sao lưu chỉ cấu trúc mà không có dữ liệu thì phục hồi được **bảng rỗng**.

## ⚡ Ghi nhớ trong 30 giây
1. HeidiSQL: **giao diện**; MySQL: **hệ QTCSDL**.
2. **Sao lưu = Xuất tệp .sql** · **Phục hồi = Nạp tệp .sql**; sao lưu định kì, để nơi khác.
3. CSDL ưu việt: **nhanh, nhiều người dùng, toàn vẹn, ít dư thừa, dễ sao lưu**.$MD$,
    12, 25, 3, true, false
  )
  ON CONFLICT (slug) DO UPDATE SET
    topic_id = EXCLUDED.topic_id,
    title = EXCLUDED.title,
    summary = EXCLUDED.summary,
    content_md = EXCLUDED.content_md,
    estimated_minutes = EXCLUDED.estimated_minutes,
    xp_reward = EXCLUDED.xp_reward,
    order_index = EXCLUDED.order_index,
    is_published = EXCLUDED.is_published,
    is_key_lesson = EXCLUDED.is_key_lesson
  RETURNING id INTO v_lesson_id;

  IF NOT EXISTS (SELECT 1 FROM public.questions WHERE lesson_id = v_lesson_id AND is_lesson_check = true) THEN
    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_11f_ict, v_lesson_id, 'mcq', 'biet', 'ict',
      $QMD$Trong bộ công cụ thực hành, **HeidiSQL** đóng vai trò gì?$QMD$,
      '[{"key": "A", "text": "Là hệ quản trị CSDL lưu trữ dữ liệu."}, {"key": "B", "text": "Là phần mềm giao diện giúp kết nối và làm việc với hệ QTCSDL MySQL."}, {"key": "C", "text": "Là ngôn ngữ truy vấn dữ liệu."}, {"key": "D", "text": "Là một bảng dữ liệu mẫu."}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"B"}'::jsonb, $EXP$HeidiSQL là **phần mềm giao diện (client)**; việc lưu trữ, xử lí dữ liệu do hệ QTCSDL **MySQL/MariaDB** đảm nhận.$EXP$);

    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_11f_ict, v_lesson_id, 'mcq', 'hieu', 'ict',
      $QMD$Biện pháp nào giúp **khôi phục được dữ liệu** khi máy chủ CSDL gặp sự cố hỏng ổ cứng?$QMD$,
      '[{"key": "A", "text": "Đặt mật khẩu mạnh cho tài khoản quản trị."}, {"key": "B", "text": "Sao lưu định kì CSDL ra tệp và lưu bản sao ở nơi khác."}, {"key": "C", "text": "Thêm khóa chính cho mọi bảng."}, {"key": "D", "text": "Dùng câu lệnh SELECT thường xuyên."}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"B"}'::jsonb, $EXP$Chỉ có **bản sao lưu** đặt ở nơi khác mới giúp phục hồi dữ liệu khi thiết bị lưu trữ bị hỏng.$EXP$);

  END IF;
END $$;
