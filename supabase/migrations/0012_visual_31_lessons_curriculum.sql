-- ============================================================================
-- 0012_visual_31_lessons_curriculum.sql
-- Tổ chức trọn bộ 31 bài học lý thuyết trực quan (2–6 bài/chủ đề trên đủ 11 chủ đề
-- phân theo lớp 12 / 11 / 10): trình bày dạng sơ đồ, bảng đối chiếu, khối kiến thức
-- ngắn gọn dễ học, mã nguồn mẫu, bẫy đề thi và 10 Infographic + câu hỏi tự kiểm tra.
-- Chạy lại nhiều lần hoàn toàn an toàn (idempotent).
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

  -- [12-A] Bài 1. Khái niệm, 5 đặc trưng cốt lõi và phân loại Trí tuệ nhân tạo (AI)
  INSERT INTO public.lessons (topic_id, title, slug, summary, content_md, estimated_minutes, xp_reward, order_index, is_published, is_key_lesson)
  VALUES (
    v_12a,
    'Bài 1. Khái niệm, 5 đặc trưng cốt lõi và phân loại Trí tuệ nhân tạo (AI)',
    'bai-1-gioi-thieu-tri-tue-nhan-tao-ai',
    'Sơ đồ 5 năng lực cốt lõi của AI, mốc lịch sử Turing 1950 – Dartmouth 1956 và bảng so sánh AI hẹp (ANI) với AI tổng quát (AGI).',
    $MD$## 🎯 Mục tiêu bài học
- Nắm gọn khái niệm **Trí tuệ nhân tạo (AI)** và 2 mốc lịch sử: **Turing (1950)** – **Dartmouth (1956)**.
- Thuộc lòng **5 đặc trưng cốt lõi** của một hệ thống AI.
- Phân biệt rõ **AI hẹp (ANI)** và **AI tổng quát (AGI)**.

## 🗺️ Sơ đồ tổng quan AI
![Infographic Trí tuệ nhân tạo: 5 đặc trưng cốt lõi và so sánh AI hẹp với AI tổng quát](/infographics/infographic-ai.jpg)

```text
            ┌────────────────────────────────────────┐
            │        TRÍ TUỆ NHÂN TẠO (AI)           │
            │  Máy tính thực hiện tác vụ trí tuệ     │
            └───────────────────┬────────────────────┘
                                │
        ┌───────────────────────┼───────────────────────┐
        ▼                       ▼                       ▼
  [5 ĐẶC TRƯNG]          [PHÂN LOẠI AI]          [MỐC LỊCH SỬ]
  1. Học (Learn)         • AI hẹp (ANI):         • 1950: Phép thử
  2. Suy luận              1 nhiệm vụ cụ thể       Alan Turing
  3. Nhận thức             (hiện nay đang dùng)  • 1956: Hội thảo
  4. Hiểu ngôn ngữ       • AI tổng quát (AGI):     Dartmouth (John
  5. Giải quyết vấn đề     đa nhiệm như người      McCarthy đặt tên)
                           (mục tiêu tương lai)
```

## 📊 Bảng so sánh: AI hẹp (ANI) vs AI tổng quát (AGI)
| Tiêu chí | AI hẹp / AI yếu (ANI) | AI tổng quát / AI mạnh (AGI) |
| :--- | :--- | :--- |
| **Phạm vi** | Giỏi **1 nhiệm vụ cụ thể** (nhận mặt, dịch thuật, chơi cờ) | Tự học, giải quyết **mọi vấn đề đa lĩnh vực** như con người |
| **Hiện trạng** | **Đang phổ biến** trong mọi ứng dụng hiện nay | **Chưa xuất hiện** ngoài thực tế (đang nghiên cứu) |
| **Ví dụ** | MYCIN (y tế), AlphaGo, Siri, Google Translate, ChatGPT | Chưa có hệ thống đạt chuẩn AGI hoàn chỉnh |

## 💡 Ví dụ minh họa
- **Ví dụ phân biệt AI vs Thiết bị tự động thường:**
  - *Có phải AI:* **Camera nhận dạng khuôn mặt mở khóa điện thoại** (học đặc trưng khuôn mặt từ dữ liệu, nhận diện được ngay cả khi đổi góc chụp/ánh sáng) → **AI hẹp (ANI)**.
  - *Không phải AI:* **Máy điều hòa tự ngắt khi đạt 26°C** → chỉ so sánh ngưỡng cảm biến cố định, không có khả năng học hay suy luận.

## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Nhầm ChatGPT / xe tự hành là AI tổng quát (AGI):** Sai! Mọi hệ thống AI hiện nay (kể cả ChatGPT) vẫn thuộc **AI hẹp (ANI)**.
- **⚠️ Nhầm máy giặt / nồi cơm hẹn giờ là AI:** Các thiết bị chỉ chạy theo luật cố định cài sẵn, **không có khả năng học từ dữ liệu**, không phải AI.

## ⚡ Ghi nhớ trong 30 giây
1. **5 năng lực AI:** Học – Suy luận – Nhận thức – Hiểu ngôn ngữ – Giải quyết vấn đề.
2. **Mọi AI hiện nay = AI hẹp (ANI)**; **AGI** vẫn là mục tiêu tương lai.
3. **1950:** Phép thử Turing · **1956:** Hội thảo Dartmouth chính thức khai sinh thuật ngữ AI.$MD$,
    12, 25, 1, true, true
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

  -- [12-A] Bài 2. Ứng dụng điển hình và 5 cảnh báo rủi ro của AI
  INSERT INTO public.lessons (topic_id, title, slug, summary, content_md, estimated_minutes, xp_reward, order_index, is_published, is_key_lesson)
  VALUES (
    v_12a,
    'Bài 2. Ứng dụng điển hình và 5 cảnh báo rủi ro của AI',
    'bai-2-ung-dung-va-canh-bao-rui-ro-ai',
    'Khối tổng hợp các nhánh ứng dụng AI (Thị giác máy tính, NLP, y tế, giao thông, nông nghiệp) và 5 nhóm rủi ro đạo đức – pháp lí cần cảnh giác.',
    $MD$## 🎯 Mục tiêu bài học
- Nhận diện nhanh ứng dụng AI thuộc **Thị giác máy tính (CV)**, **Xử lí ngôn ngữ tự nhiên (NLP)** và **Điều khiển tự động**.
- Nắm chắc **5 nhóm cảnh báo rủi ro** khi phát triển và sử dụng AI.

## 📊 Khối 1: Bản đồ ứng dụng điển hình của AI
| Nhánh kĩ thuật AI | Ứng dụng thực tế dễ gặp trong đề thi |
| :--- | :--- |
| **Thị giác máy tính (Computer Vision)** | Nhận dạng khuôn mặt mở khóa điện thoại, đọc chữ viết tay (OCR), đọc phim X-quang/MRI, nhận diện biển báo |
| **Xử lí ngôn ngữ tự nhiên (NLP)** | Dịch tự động, chuyển giọng nói ↔ văn bản, trợ lí ảo (Siri, Google Assistant), Chatbot |
| **Điều khiển tự động & Robotics** | Xe tự hành, UAV tránh vật cản, robot phân loại kho hàng, hệ chuyên gia **MYCIN** (y tế) |
| **Nông nghiệp & Tài chính** | Tưới tiêu thông minh theo cảm biến, phát hiện gian lận thẻ tín dụng, chấm điểm tín dụng |

## 🗺️ Khối 2: 5 cảnh báo rủi ro của AI
```text
                 ⚠️ 5 RỦI RO CỐT LÕI CỦA AI
  ┌──────────────────────────────────────────────────────┐
  │ 1. QUYỀN RIÊNG TƯ  → Thu thập dữ liệu khuôn mặt/hành vi│
  │ 2. DEEPFAKE & TIN GIẢ → Giả giọng nói, ghép mặt lừa đảo│
  │ 3. THIÊN LỆCH (BIAS) → Dữ liệu lệch → quyết định bất công│
  │ 4. VIỆC LÀM & LỆ THUỘC → Tự động hóa công việc lặp lại │
  │ 5. AN TOÀN & PHÁP LÍ → AI không tự chịu trách nhiệm    │
  └──────────────────────────────────────────────────────┘
```

## 💡 Ví dụ minh họa
- **Tình huống thực tế (Y tế & An toàn):** Bác sĩ dùng hệ thống AI đọc ảnh chụp phổi phát hiện nốt mờ nghi ngờ, nhưng **bác sĩ vẫn là người kiểm chứng, chẩn đoán cuối cùng và chịu trách nhiệm pháp lí**.
- **Tình huống phòng tránh Deepfake:** Nhận cuộc gọi video từ "người thân" vay tiền gấp có biểu cảm hơi cứng → **tắt máy và gọi trực tiếp số điện thoại đã lưu** để xác minh trước khi chuyển khoản.

## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Cho rằng AI có thể tự chịu trách nhiệm pháp lí:** Sai! AI **không có tư cách pháp nhân**; trách nhiệm luôn thuộc về con người/tổ chức vận hành.
- **⚠️ Tin tuyệt đối vào Chatbot AI:** AI tạo sinh vẫn có thể sinh thông tin sai (*ảo giác AI*), luôn phải kiểm chứng nguồn tin cậy.

## ⚡ Ghi nhớ trong 30 giây
1. **Ảnh/Video/Khuôn mặt/Chữ viết tay** → Thị giác máy tính; **Giọng nói/Dịch/Chatbot** → NLP.
2. **MYCIN** = hệ chuyên gia nổi tiếng trong lĩnh vực **Y tế**.
3. AI là **công cụ hỗ trợ**, không có cảm xúc thật và không thay thế trách nhiệm của con người.$MD$,
    12, 25, 2, true, false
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

  -- [12-B] Bài 1. Thiết bị mạng thông dụng (Modem, Router, Switch, Hub, WAP)
  INSERT INTO public.lessons (topic_id, title, slug, summary, content_md, estimated_minutes, xp_reward, order_index, is_published, is_key_lesson)
  VALUES (
    v_12b,
    'Bài 1. Thiết bị mạng thông dụng (Modem, Router, Switch, Hub, WAP)',
    'bai-1-thiet-bi-mang-va-giao-thuc-tcp-ip',
    'Sơ đồ kết nối thực tế từ Internet vào mạng LAN/WLAN và bảng phân biệt nhanh chức năng từng thiết bị mạng.',
    $MD$## 🎯 Mục tiêu bài học
- Phân biệt chính xác chức năng của **Modem, Router, Switch, Hub, Access Point (WAP)** và **cáp mạng**.
- Đọc hiểu sơ đồ kết nối thiết bị từ nhà mạng (ISP) đến máy tính, máy in, điện thoại.

## 🗺️ Sơ đồ kết nối mạng chuẩn
![Infographic Thiết bị mạng thông dụng và kiến trúc mạng TCP/IP](/infographics/infographic-network.jpg)

```text
[ Internet (ISP) ] ──Cáp quang──► [ MODEM ] ──► [ ROUTER ]
                                                    │
                        ┌───────────────────────────┴───────────────────────────┐
                        ▼                                                       ▼
               [ SWITCH (Mạng LAN) ]                                  [ ACCESS POINT (WLAN) ]
               (Chuyển theo địa chỉ MAC)                              (Phát sóng Wi-Fi)
                 ├── Máy tính 1 (RJ45)                                  ├── Laptop
                 ├── Máy tính 2 (RJ45)                                  └── Điện thoại
                 └── Máy in mạng
```

## 📊 Bảng đối chiếu nhanh 5 thiết bị mạng
| Thiết bị | Chức năng cốt lõi (từ khóa ra đề) | Phân biệt nhanh |
| :--- | :--- | :--- |
| **Modem** | **Biến đổi tín hiệu** (điều chế / giải điều chế) giữa đường truyền ISP và mạng cục bộ | Cổng nối ra Internet từ ISP |
| **Router** | **Định tuyến** gói tin giữa các mạng khác nhau dựa trên **địa chỉ IP** | Nối mạng LAN với Internet/LAN khác |
| **Switch** | Kết nối các máy trong **mạng LAN hình sao**, chuyển gói tin **đích danh** theo **địa chỉ MAC** | Thông minh hơn Hub, giảm xung đột |
| **Hub** | Kết nối các máy trong LAN nhưng **phát quảng bá (broadcast)** tới mọi cổng | Dễ xung đột, kém bảo mật hơn Switch |
| **Access Point (WAP)** | **Điểm truy cập không dây** phát sóng Wi-Fi tạo mạng **WLAN** | Mở rộng vùng phủ sóng không dây |

## 💡 Ví dụ minh họa
- **Bài toán phòng Tin học 40 máy bàn + 1 máy in:**
  - Kết nối 40 máy tính và máy in thành mạng **LAN** bằng **cáp xoắn đôi (RJ45)** cắm vào **Switch** (hoạt động theo địa chỉ MAC).
  - Để cả phòng ra được Internet, nối Switch với **Router** và **Modem** của nhà mạng (ISP); muốn thêm Wi-Fi cho laptop/điện thoại thì gắn thêm **Access Point (WAP)**.

## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Nhầm Switch với Router:** Trong cùng 1 phòng máy **LAN** dùng **Switch** (theo MAC); nối **khác mạng / ra Internet** dùng **Router** (theo IP).
- **⚠️ Nhầm Switch với Hub:** Switch gửi đúng tới máy đích (giảm xung đột); Hub phát tràn tới tất cả các cổng.

## ⚡ Ghi nhớ trong 30 giây
1. **Modem** = Biến đổi tín hiệu · **Router** = Định tuyến (IP) · **Switch** = Chuyển mạch LAN (MAC) · **WAP** = Phát Wi-Fi.
2. Phòng máy tính kết nối có dây chuẩn dùng **cáp xoắn đôi + đầu nối RJ45** cắm vào **Switch**.
3. Mất Internet thì các máy nối chung **Switch** vẫn giao tiếp được với nhau trong **mạng LAN**.$MD$,
    12, 25, 1, true, true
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

  -- [12-B] Bài 2. Giao thức mạng TCP/IP, Địa chỉ IP và Địa chỉ MAC
  INSERT INTO public.lessons (topic_id, title, slug, summary, content_md, estimated_minutes, xp_reward, order_index, is_published, is_key_lesson)
  VALUES (
    v_12b,
    'Bài 2. Giao thức mạng TCP/IP, Địa chỉ IP và Địa chỉ MAC',
    'bai-2-giao-thuc-mang-tcp-ip-va-dia-chi-ip',
    'Sơ đồ vai trò giao thức TCP vs IP, quy trình gửi – nhận gói tin và bảng so sánh nhanh IPv4, IPv6 và địa chỉ MAC.',
    $MD$## 🎯 Mục tiêu bài học
- Hiểu rõ vai trò của **giao thức mạng** nói chung và bộ giao thức **TCP/IP** nói riêng.
- Phân biệt chính xác nhiệm vụ của **TCP** với **IP**, và phân biệt **địa chỉ IP (IPv4/IPv6)** với **địa chỉ MAC**.

## 🗺️ Sơ đồ quy trình truyền dữ liệu TCP/IP
```text
  [MÁY GỬI]                                                  [MÁY NHẬN]
  1. TCP: Chia dữ liệu thành gói nhỏ, đánh số thứ tự         5. TCP: Kiểm tra lỗi, sắp xếp lại đúng thứ tự
  2. IP:  Gắn địa chỉ IP nguồn & IP đích                     4. IP:  Kiểm tra địa chỉ IP đích khớp máy nhận
  3. LAN: Xác định địa chỉ MAC → Truyền qua đường truyền ──► 3. LAN: Nhận khung dữ liệu qua địa chỉ MAC
```

## 📊 Khối kiến thức so sánh: TCP vs IP và IP vs MAC
| Thành phần | Chức năng chính | Đặc điểm dễ nhớ |
| :--- | :--- | :--- |
| **Giao thức TCP** | Đảm bảo truyền tin **tin cậy**: chia gói, đánh số, kiểm tra lỗi, yêu cầu gửi lại nếu mất gói | Giống dịch vụ gửi hàng có mã vận đơn & kiểm đếm |
| **Giao thức IP** | **Định danh thiết bị** (địa chỉ IP) và **định tuyến** gói tin đi tới đích qua nhiều mạng | Giống địa chỉ nhà ghi trên phong bì thư |
| **HTTP / HTTPS** | Truyền tải trang web (HTTPS có mã hóa bảo mật SSL/TLS) | Dùng khi duyệt web |
| **DNS** | Phân giải **tên miền** (vd `tranphu.edu.vn`) thành **địa chỉ IP** | Giống danh bạ điện thoại của Internet |

| Tiêu chí | Địa chỉ IPv4 | Địa chỉ IPv6 | Địa chỉ MAC |
| :--- | :--- | :--- | :--- |
| **Độ dài** | **32 bit** (4 nhóm thập phân `0–255`) | **128 bit** (8 nhóm hệ 16) | **48 bit** (6 cặp hệ 16) |
| **Ví dụ** | `192.168.1.10` | `2001:0db8::1` | `00:1A:2B:3C:4D:5E` |
| **Tính chất** | Có thể thay đổi khi đổi mạng | Không gian cực lớn | Gắn cứng vào card mạng (NIC) |

## 💡 Ví dụ minh họa
- **Ví dụ kiểm tra nhanh IPv4 hợp lệ:**
  - `192.168.1.105` → **Hợp lệ** (đủ 4 nhóm số nguyên trong đoạn `0–255`).
  - `192.168.260.1` → **Không hợp lệ** (vì `260 > 255`).
- **Ví dụ gửi tệp báo cáo 10 MB qua mạng:** **TCP** cắt tệp thành nhiều gói nhỏ đánh số `1, 2, 3...` và kiểm tra đủ gói khi nhận; **IP** gắn địa chỉ IP máy gửi/máy nhận để các Router dẫn đường tới đúng đích.

## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Địa chỉ IPv4 không hợp lệ:** Mỗi số trong 4 nhóm của IPv4 chỉ nằm từ **`0` đến `255`** (ví dụ `192.168.300.1` là **SAI** vì `300 > 255`).
- **⚠️ Nhầm vai trò TCP và IP:** **IP** lo địa chỉ & dẫn đường; **TCP** lo chia gói, kiểm soát lỗi và ghép lại đúng thứ tự.

## ⚡ Ghi nhớ trong 30 giây
1. **IPv4 = 32 bit** (4 số `0..255`), **IPv6 = 128 bit**, **MAC = 48 bit** (gắn trên card mạng).
2. **TCP** = Đáng tin cậy (chia/ghép/kiểm lỗi) · **IP** = Địa chỉ & định tuyến · **DNS** = Tên miền → IP.
3. **HTTPS** bảo mật hơn HTTP nhờ mã hóa dữ liệu truyền đi.$MD$,
    12, 25, 2, true, true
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
      $QMD$Trong bộ giao thức TCP/IP, giao thức **IP** đảm nhiệm chức năng chính nào sau đây?$QMD$,
      '[{"key":"A","text":"Gán địa chỉ định danh cho thiết bị và định tuyến gói tin tới đích."},{"key":"B","text":"Định dạng màu sắc văn bản trên trang web HTML."},{"key":"C","text":"Biến đổi tín hiệu số thành tín hiệu quang trên đường dây ISP."},{"key":"D","text":"Nén hình ảnh thành định dạng JPEG."}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"A"}'::jsonb, $EXP$IP (Internet Protocol) quản lí địa chỉ thiết bị và dẫn đường (định tuyến) cho các gói tin qua mạng.$EXP$);

    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_12b, v_lesson_id, 'mcq', 'hieu', 'common',
      $QMD$Địa chỉ nào sau đây là một **địa chỉ IPv4 hợp lệ**?$QMD$,
      '[{"key":"A","text":"192.168.1.25"},{"key":"B","text":"192.168.300.1"},{"key":"C","text":"10.0.256.5"},{"key":"D","text":"172.16.1"}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"A"}'::jsonb, $EXP$IPv4 gồm 4 số nguyên từ 0 đến 255 ngăn cách bởi dấu chấm. 300 và 256 vượt quá 255; 172.16.1 thiếu 1 nhóm.$EXP$);

    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_12b, v_lesson_id, 'true_false_group', 'hieu', 'common',
      $QMD$Xét các phát biểu về bộ giao thức TCP/IP và địa chỉ mạng:$QMD$,
      '[{"key":"a","text":"Giao thức TCP đảm bảo dữ liệu đến đích đầy đủ và đúng thứ tự nhờ cơ chế đánh số và kiểm tra lỗi."},{"key":"b","text":"Địa chỉ IPv6 có độ dài 128 bit, giúp khắc phục tình trạng cạn kiệt địa chỉ IPv4 (32 bit)."},{"key":"c","text":"Địa chỉ MAC dùng để phân giải tên miền trang web thành địa chỉ IP."},{"key":"d","text":"Hệ thống DNS giúp chuyển đổi tên miền dễ nhớ sang địa chỉ IP tương ứng."}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"a":true,"b":true,"c":false,"d":true}'::jsonb, $EXP$- **a, b, d) Đúng.**
- **c) Sai:** Phân giải tên miền thành IP là nhiệm vụ của **DNS**, không phải địa chỉ MAC.$EXP$);

  END IF;

  -- [12-B] Bài 3. Chia sẻ tài nguyên mạng LAN và Kết nối thiết bị di động
  INSERT INTO public.lessons (topic_id, title, slug, summary, content_md, estimated_minutes, xp_reward, order_index, is_published, is_key_lesson)
  VALUES (
    v_12b,
    'Bài 3. Chia sẻ tài nguyên mạng LAN và Kết nối thiết bị di động',
    'bai-2-chia-se-tai-nguyen-mang-va-thiet-bi-di-dong',
    'Quy trình 3 bước chia sẻ thư mục/máy in trên Windows, bảng phân biệt 3 mức quyền Read – Change – Full Control và cách kết nối mạng cho điện thoại.',
    $MD$## 🎯 Mục tiêu bài học
- Thực hiện đúng quy trình chia sẻ **thư mục** và **máy in** trong mạng LAN bằng hệ điều hành.
- Chọn đúng 3 mức phân quyền: **`Read`**, **`Change`**, **`Full Control`**.
- Biết các phương thức kết nối mạng cho **điện thoại / máy tính bảng**.

## 🗺️ Sơ đồ 3 bước chia sẻ thư mục & máy in trong LAN
```text
  [Bước 1: Bật chia sẻ]       [Bước 2: Chọn đối tượng]      [Bước 3: Phân quyền]
  Network & Sharing Center ─► Chuột phải Thư mục/Máy in  ─► Chọn Permissions:
  • Turn on network discovery • Properties → Sharing        • Read (chỉ xem/chép)
  • Turn on file & printer    • Share this folder/printer   • Change (xem/sửa/xóa)
    sharing                                                 • Full Control (toàn quyền)
```

## 📊 Bảng đối chiếu 3 mức quyền chia sẻ & Kết nối di động
| Mức phân quyền | Xem & Sao chép | Sửa & Xóa tệp | Đổi quyền chia sẻ | Khi nào dùng? |
| :--- | :---: | :---: | :---: | :--- |
| **`Read`** | ✅ | ❌ | ❌ | Giáo viên phát tài liệu cho học sinh xem, tránh xóa nhầm |
| **`Change`** | ✅ | ✅ | ❌ | Nhóm học sinh cùng nộp/chỉnh sửa bài tập |
| **`Full Control`** | ✅ | ✅ | ✅ | Chỉ dành cho quản trị viên / chủ sở hữu |

**Kết nối thiết bị di động vào mạng:**
- **Wi-Fi:** Cài đặt → Wi-Fi → chọn tên mạng (SSID) → nhập mật khẩu.
- **Dữ liệu di động (4G/5G):** Qua SIM nhà mạng; có thể bật **Mobile Hotspot** phát Wi-Fi cho máy tính.
- **Mạng LAN có dây:** Qua cáp chuyển đổi **USB-C sang RJ45**.

## 💡 Ví dụ minh họa
- **Tình huống lớp học:** Thầy giáo chia sẻ thư mục `DeOnThi12` trên máy chủ cho 40 máy học sinh tải về làm bài nhưng **không cho học sinh sửa hoặc xóa đề gốc** → Chọn **Properties → Sharing → Permissions → tích `Read`** (bỏ tích `Change` và `Full Control`).

## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Máy in nối USB vào máy giáo viên:** Khi máy giáo viên **tắt nguồn**, các máy trạm khác trong LAN **không in được** (khác với máy in mạng nối trực tiếp vào Switch).
- **⚠️ Tín hiệu Wi-Fi:** Bị suy giảm khi xa Access Point hoặc có nhiều tường bê tông/vật cản kim loại.

## ⚡ Ghi nhớ trong 30 giây
1. Chỉ cho học sinh **xem và tải tài liệu, không được sửa/xóa** → chọn quyền **`Read`**.
2. Muốn chia sẻ tệp/máy in trong LAN phải bật **File and printer sharing**.
3. Điện thoại kết nối mạng qua **Wi-Fi**, **4G/5G** hoặc cáp chuyển **USB-C → RJ45**.$MD$,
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

  -- [12-D] Bài 1. Giao tiếp trong thế giới ảo và Giữ gìn tính nhân văn
  INSERT INTO public.lessons (topic_id, title, slug, summary, content_md, estimated_minutes, xp_reward, order_index, is_published, is_key_lesson)
  VALUES (
    v_12d,
    'Bài 1. Giao tiếp trong thế giới ảo và Giữ gìn tính nhân văn',
    'bai-1-giu-gin-tinh-nhan-van-the-gioi-ao',
    'Bảng so sánh ưu – nhược điểm giao tiếp trực tuyến và 4 nguyên tắc ứng xử nhân văn trong không gian mạng.',
    $MD$## 🎯 Mục tiêu bài học
- Phân tích được **ưu điểm** và **nhược điểm** của giao tiếp qua không gian mạng.
- Vận dụng **4 nguyên tắc ứng xử nhân văn** vào tình huống thực tế trên mạng xã hội.

## 🗺️ Sơ đồ Công dân số văn minh
![Infographic Công dân số văn minh: Bảo vệ quyền riêng tư, Kiểm chứng thông tin, Ứng xử nhân văn và Tuân thủ pháp luật](/infographics/infographic-digital-ethics.jpg)

## 📊 Khối 1: Ưu điểm vs Nhược điểm của giao tiếp trong thế giới ảo
| ✅ Ưu điểm nổi bật | ⚠️ Nhược điểm & Thách thức |
| :--- | :--- |
| **Không giới hạn khoảng cách & thời gian** (mọi lúc, mọi nơi) | **Thiếu tín hiệu phi ngôn ngữ** (ánh mắt, nét mặt, giọng điệu → dễ hiểu lầm) |
| **Tiết kiệm chi phí**, hỗ trợ đa phương tiện (văn bản, ảnh, video) | **Dễ mất tập trung**, **thiếu liên tục** khi mạng chập chờn |
| **Kết nối số đông cùng lúc** (học trực tuyến, hội thảo) | **Nguy cơ ẩn danh**, mạo danh, thiếu tin cậy và bắt nạt mạng |
| Hỗ trợ người rụt rè hoặc khiếm khuyết dễ hòa nhập | **Nghiện Internet / mạng xã hội**, giảm giao tiếp trực tiếp |

## 💡 Khối 2: 4 nguyên tắc ứng xử nhân văn (Nhớ nhanh: TÔN – ĐỒNG – KIỂM – HỖ)
1. **Tôn trọng:** Lịch sự, không công kích cá nhân, không phân biệt đối xử, phản biện văn minh trên tinh thần xây dựng.
2. **Đồng cảm:** Đặt mình vào vị trí người khác trước khi bình luận; không hùa theo đám đông chế giễu (*bắt nạt mạng*).
3. **Kiểm chứng:** Không chia sẻ tin đồn thất thiệt, tin giật gân chưa xác thực.
4. **Hỗ trợ tích cực:** Lan tỏa thông tin hữu ích, lên tiếng bảo vệ hoặc báo cáo hành vi xấu độc.

## 💡 Ví dụ minh họa
- **So sánh 2 cách ứng xử khi thấy bạn đăng quan điểm chưa đúng trong nhóm lớp:**
  - ❌ *Thiếu nhân văn:* Bình luận công khai chế giễu, miệt thị hoặc chia sẻ sang nhóm khác để đám đông công kích.
  - ✅ *Nhân văn:* Nhắn tin riêng góp ý lịch sự kèm nguồn tài liệu chính xác, tôn trọng danh dự của bạn.

## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Nhầm lẫn "Phê bình gay gắt công khai bạn cùng lớp trên Facebook là thẳng thắn":** Đây là hành vi **thiếu nhân văn**; góp ý nên trao đổi riêng nhẹ nhàng, tôn trọng danh dự người khác.

## ⚡ Ghi nhớ trong 30 giây
1. Giao tiếp mạng nhanh, rộng, rẻ nhưng **thiếu tín hiệu phi ngôn ngữ** và tiềm ẩn **rủi ro ẩn danh**.
2. Ứng xử nhân văn = **Chân thành – Đồng cảm – Tôn trọng – Phản biện xây dựng**.$MD$,
    10, 25, 1, true, true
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

  -- [12-D] Bài 2. Bảo vệ dữ liệu cá nhân, Bản quyền số và Pháp luật mạng
  INSERT INTO public.lessons (topic_id, title, slug, summary, content_md, estimated_minutes, xp_reward, order_index, is_published, is_key_lesson)
  VALUES (
    v_12d,
    'Bài 2. Bảo vệ dữ liệu cá nhân, Bản quyền số và Pháp luật mạng',
    'bai-2-bao-ve-du-lieu-va-phap-luat-so',
    'Khối quy tắc bảo vệ quyền riêng tư, nhận diện lừa đảo trực tuyến và trách nhiệm pháp lí theo Luật An ninh mạng.',
    $MD$## 🎯 Mục tiêu bài học
- Nhận biết các hành vi xâm phạm **quyền riêng tư**, **bản quyền số** và **Luật An ninh mạng**.
- Thực hành quy tắc **phòng chống lừa đảo trực tuyến** và bảo vệ dữ liệu cá nhân.

## 🗺️ Sơ đồ 4 trụ cột An toàn & Pháp luật số
```text
                  ┌────────────────────────────────────┐
                  │   AN TOÀN & PHÁP LUẬT MÔI TRƯỜNG SỐ │
                  └─────────────────┬──────────────────┘
       ┌────────────────────────────┼────────────────────────────┐
       ▼                            ▼                            ▼
[1. QUYỀN RIÊNG TƯ]        [2. BẢN QUYỀN SỐ]            [3. CHỐNG LỪA ĐẢO]
• Không đăng công khai     • Trích dẫn rõ nguồn         • Không bấm link lạ,
  CCCD, SĐT, địa chỉ         khi dùng bài/ảnh             không cung cấp OTP
• Không chia sẻ ảnh/tin    • Không dùng phần mềm        • Gọi điện xác minh khi
  người khác khi chưa        bẻ khóa (crack)              người quen mượn tiền
  được đồng ý              • Tôn trọng quyền tác giả    • Bật xác thực 2 lớp 2FA
```

## 📊 Bảng tình huống Pháp luật hay ra trong đề thi
| Hành vi trên không gian mạng | Đánh giá pháp lí & đạo đức |
| :--- | :--- |
| Đăng ảnh CCCD, SĐT, địa chỉ của người khác lên mạng khi chưa xin phép | **Vi phạm quyền riêng tư & bảo vệ dữ liệu cá nhân** |
| Dùng tài khoản ảo (ẩn danh) tung tin giả, vu khống, xúc phạm danh dự | **Vi phạm Luật An ninh mạng** — vẫn bị truy cứu trách nhiệm pháp lí |
| Sao chép bài viết/ảnh của tác giả khác làm của mình, không ghi nguồn | **Vi phạm quyền sở hữu trí tuệ / bản quyền số** |
| Trích dẫn nguồn rõ ràng, dùng tài nguyên có giấy phép mở (Creative Commons) | **Đúng pháp luật & văn hóa số** |

## 💡 Ví dụ minh họa
- **Tình huống làm bài thuyết trình Tin học:** Bạn An lấy 2 biểu đồ từ báo điện tử uy tín và ảnh chụp của tác giả khác đưa vào slide.
  - ✅ *Đúng bản quyền:* Ghi rõ **`Nguồn: Tên tác giả / Tên báo, năm xuất bản`** ngay dưới biểu đồ và ưu tiên ảnh giấy phép mở (Creative Commons).

## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Nghĩ dùng tài khoản ẩn danh thì không bị pháp luật xử lí:** **SAI!** Cơ quan chức năng hoàn toàn truy vết được danh tính thật để xử phạt hành chính hoặc truy cứu hình sự.

## ⚡ Ghi nhớ trong 30 giây
1. **3 Không:** Không lộ CCCD/OTP · Không bấm link lạ · Không chuyển tiền trước khi gọi xác minh trực tiếp.
2. **Tôn trọng bản quyền:** Ghi rõ nguồn tác giả, không phát tán nội dung lậu.
3. **Không gian mạng không vô danh:** Mọi hành vi vu khống, chia sẻ tin giả đều chịu trách nhiệm trước pháp luật.$MD$,
    10, 25, 2, true, false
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
      v_12d, v_lesson_id, 'mcq', 'biet', 'common',
      $QMD$Hành vi đăng tải công khai số CCCD, địa chỉ nhà riêng của bạn học lên mạng xã hội khi chưa có sự đồng ý là vi phạm quyền nào?$QMD$,
      '[{"key":"A","text":"Quyền riêng tư và bảo vệ dữ liệu cá nhân"},{"key":"B","text":"Quyền tự do kinh doanh"},{"key":"C","text":"Quyền sở hữu công nghiệp"},{"key":"D","text":"Quyền tự do sáng tạo nghệ thuật"}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"A"}'::jsonb, $EXP$Dữ liệu cá nhân như CCCD, số điện thoại, địa chỉ thuộc quyền riêng tư được pháp luật bảo vệ.$EXP$);

    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_12d, v_lesson_id, 'mcq', 'hieu', 'common',
      $QMD$Khi nhận được tin nhắn Facebook từ tài khoản người thân nhờ chuyển tiền gấp vào một số tài khoản ngân hàng lạ, cách xử lí an toàn nhất là gì?$QMD$,
      '[{"key":"A","text":"Gọi điện thoại trực tiếp qua số di động đã lưu để xác minh trước khi thực hiện giao dịch."},{"key":"B","text":"Chuyển tiền ngay lập tức để giúp đỡ kịp thời."},{"key":"C","text":"Gửi mã OTP ngân hàng cho tài khoản đó tự rút."},{"key":"D","text":"Chia sẻ tin nhắn lên nhóm lớp để mọi người cùng chuyển."}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"A"}'::jsonb, $EXP$Tài khoản mạng xã hội có thể bị chiếm đoạt hoặc giả mạo (kể cả gọi video Deepfake); luôn xác minh trực tiếp qua số điện thoại đáng tin cậy.$EXP$);

    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_12d, v_lesson_id, 'true_false_group', 'hieu', 'common',
      $QMD$Xét các phát biểu về pháp luật và bản quyền trong môi trường số:$QMD$,
      '[{"key":"a","text":"Sử dụng tài khoản ẩn danh tung tin giả, vu khống người khác vẫn phải chịu trách nhiệm trước pháp luật."},{"key":"b","text":"Trích dẫn rõ tên tác giả và nguồn bài viết khi tham khảo tài liệu là biểu hiện tôn trọng bản quyền số."},{"key":"c","text":"Mọi hình ảnh tìm thấy trên công cụ tìm kiếm đều được phép dùng tự do cho mục đích thương mại không cần xin phép."},{"key":"d","text":"Bật xác thực hai yếu tố (2FA) giúp giảm đáng kể nguy cơ bị chiếm đoạt tài khoản trực tuyến."}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"a":true,"b":true,"c":false,"d":true}'::jsonb, $EXP$- **a, b, d) Đúng.**
- **c) Sai:** Hình ảnh trên Internet vẫn thuộc quyền sở hữu của tác giả trừ khi có giấy phép mở cho phép sử dụng thương mại.$EXP$);

  END IF;

  -- [12-F] Bài 1. Cấu trúc văn bản HTML và Định dạng văn bản cơ bản
  INSERT INTO public.lessons (topic_id, title, slug, summary, content_md, estimated_minutes, xp_reward, order_index, is_published, is_key_lesson)
  VALUES (
    v_12f,
    'Bài 1. Cấu trúc văn bản HTML và Định dạng văn bản cơ bản',
    'bai-1-cau-truc-html-lien-ket-bang-bieu-mau',
    'Cây DOM HTML5, bộ khung chuẩn một trang HTML và bảng tổng hợp nhanh các thẻ tiêu đề, đoạn văn, định dạng chữ đậm/nghiêng/chỉ số.',
    $MD$## 🎯 Mục tiêu bài học
- Hiểu cấu trúc cây **DOM** của một tài liệu HTML5 chuẩn (`<!DOCTYPE html>`, `<html>`, `<head>`, `<body>`).
- Sử dụng đúng các thẻ tiêu đề (`h1..h6`), đoạn văn (`p`), xuống dòng (`br`) và nhấn mạnh văn bản.

## 🗺️ Sơ đồ Cây DOM & Cấu trúc trang HTML5
![Infographic Cấu trúc cây DOM HTML5 và bố cục ngữ nghĩa trang web](/infographics/infographic-html-dom.jpg)

```html
<!DOCTYPE html>                 <!-- Khai báo chuẩn HTML5 -->
<html lang="vi">                <!-- Phần tử gốc (root) -->
  <head>                        <!-- Thông tin đầu trang (không hiện trong khung nội dung) -->
    <meta charset="UTF-8">      <!-- Hỗ trợ gõ tiếng Việt không lỗi font -->
    <title>Ôn thi Tin 12</title><!-- Tiêu đề trên thanh tab trình duyệt -->
  </head>
  <body>                        <!-- Toàn bộ nội dung hiển thị trên trang web -->
    <h1>Tiêu đề lớn nhất</h1>
    <p>Đoạn văn có <strong>chữ đậm</strong>, <em>chữ nghiêng</em> và H<sub>2</sub>O, x<sup>2</sup>.</p>
  </body>
</html>
```

## 📊 Bảng thẻ định dạng văn bản hay gặp nhất trong đề thi
| Nhóm thẻ | Cú pháp HTML | Tác dụng hiển thị |
| :--- | :--- | :--- |
| **Tiêu đề** | `<h1>` → `<h6>` | Cỡ chữ giảm dần từ `h1` (lớn nhất) đến `h6` (nhỏ nhất) |
| **Đoạn & Ngắt** | `<p>`, `<br>`, `<hr>` | `<p>`: đoạn văn · `<br>`: xuống dòng (thẻ đơn) · `<hr>`: đường kẻ ngang |
| **Đậm / Nghiêng** | `<b>` / `<strong>`, `<i>` / `<em>` | In đậm (`strong` nhấn mạnh ngữ nghĩa) · In nghiêng (`em` nhấn mạnh) |
| **Chỉ số** | `<sub>`, `<sup>` | `H<sub>2</sub>O` → H₂O (chỉ số dưới) · `x<sup>2</sup>` → x² (chỉ số trên) |
| **Gạch chân / Đánh dấu** | `<u>`, `<mark>` | Gạch chân văn bản · Tô sáng (highlight) |

## 💡 Ví dụ minh họa
- **Hiển thị công thức Hóa học & Toán học trong HTML:**
  - Đoạn mã `<p>Nước là <strong>H<sub>2</sub>O</strong>, diện tích là <em>100 m<sup>2</sup></em>.</p>`
  - Kết quả trên trình duyệt: Nước là **H₂O**, diện tích là *100 m²*.

## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Nhầm `<title>` nằm trong `<body>`:** Sai! `<title>` và `<meta>` đặt bên trong **`<head>`**; tiêu đề bài viết hiển thị trong trang dùng **`<h1>`..`<h6>`**.
- **⚠️ Nhầm `<sub>` và `<sup>`:** **`sub`** (subscript) = chỉ số **dưới** (H₂O); **`sup`** (superscript) = chỉ số **trên** (m²).

## ⚡ Ghi nhớ trong 30 giây
1. Khung chuẩn: `<!DOCTYPE html>` → `<html>` → `<head>` (chứa `meta`, `title`, `style`, `link`) + `<body>` (nội dung).
2. `<br>`, `<hr>`, `<img>`, `<meta>`, `<input>` là **thẻ đơn** (không cần thẻ đóng).
3. `<h1>` lớn nhất, `<h6>` nhỏ nhất; `sub` ở dưới, `sup` ở trên.$MD$,
    12, 25, 1, true, true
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

  -- [12-F] Bài 2. Tạo Danh sách, Bảng và Siêu liên kết trong HTML
  INSERT INTO public.lessons (topic_id, title, slug, summary, content_md, estimated_minutes, xp_reward, order_index, is_published, is_key_lesson)
  VALUES (
    v_12f,
    'Bài 2. Tạo Danh sách, Bảng và Siêu liên kết trong HTML',
    'bai-2-danh-sach-bang-va-lien-ket-html',
    'Khối cú pháp chuẩn tạo danh sách có/không thứ tự (ol/ul), bảng gộp ô (colspan/rowspan) và siêu liên kết (a href/target).',
    $MD$## 🎯 Mục tiêu bài học
- Phân biệt danh sách có thứ tự (`<ol>`), không thứ tự (`<ul>`) và danh sách mô tả (`<dl>`).
- Viết đúng cấu trúc bảng (`<table>`, `<tr>`, `<th>`, `<td>`) cùng thuộc tính gộp ô **`colspan`**, **`rowspan`**.
- Tạo siêu liên kết (`<a href="...">`) mở trang ngoài, liên kết nội bộ và mở tab mới (`target="_blank"`).

## 📊 Khối 1: Danh sách & Siêu liên kết
| Loại | Thẻ chính | Thuộc tính quan trọng |
| :--- | :--- | :--- |
| **Danh sách không thứ tự** | `<ul>` + `<li>` | CSS `list-style-type`: `disc`, `circle`, `square`, `none` |
| **Danh sách có thứ tự** | `<ol>` + `<li>` | `type="1 | A | a | I | i"`, `start="5"` |
| **Siêu liên kết** | `<a href="URL">...</a>` | `href` (địa chỉ đích), `target="_blank"` (mở thẻ mới), `#id` (nhảy trong trang) |

## 💻 Khối 2: Mã nguồn Bảng gộp ô & Liên kết
```html
<!-- Siêu liên kết mở ở tab mới -->
<a href="https://tranphu.edu.vn" target="_blank">Website Trường THPT Trần Phú</a>

<!-- Bảng có gộp 2 cột (colspan) và gộp 2 hàng (rowspan) -->
<table border="1">
  <caption>Bảng điểm Tin học 12</caption>
  <tr>
    <th rowspan="2">Họ và tên</th>     <!-- Gộp 2 hàng dọc -->
    <th colspan="2">Điểm thành phần</th> <!-- Gộp 2 cột ngang -->
  </tr>
  <tr>
    <th>Thường xuyên</th>
    <th>Giữa kì</th>
  </tr>
  <tr>
    <td>Nguyễn Minh An</td>
    <td>9.0</td>
    <td>9.5</td>
  </tr>
</table>
```

## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Nhầm `<a href>` với `<link href>`:** Tạo siêu liên kết bấm được trên trang dùng **`<a href="...">`**; còn `<link rel="stylesheet" href="...">` dùng để nhúng tệp CSS ngoài trong `<head>`.
- **⚠️ Nhầm `colspan` và `rowspan`:** **`col`** (column) = gộp **cột** (theo chiều ngang); **`row`** = gộp **hàng** (theo chiều dọc).
- **⚠️ Nhầm `<th>` và `<td>`:** `<th>` là ô tiêu đề (mặc định **in đậm, căn giữa**); `<td>` là ô dữ liệu thường.

## ⚡ Ghi nhớ trong 30 giây
1. **`<ul>`** (chấm tròn) · **`<ol>`** (đánh số) · mỗi mục đều bọc trong **`<li>`**.
2. **`<tr>`** = dòng · **`<th>`** = ô tiêu đề · **`<td>`** = ô dữ liệu · **`colspan`** gộp cột · **`rowspan`** gộp hàng.
3. Siêu liên kết bắt buộc dùng thẻ **`<a>`** với thuộc tính **`href`** (không phải `src`).$MD$,
    15, 25, 2, true, true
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
      v_12f, v_lesson_id, 'mcq', 'biet', 'common',
      $QMD$Thẻ và thuộc tính HTML nào sau đây tạo siêu liên kết mở trang web ở **một thẻ (tab) trình duyệt mới**?$QMD$,
      '[{"key":"A","text":"<a href=\"https://example.com\" target=\"_blank\">Xem ngay</a>"},{"key":"B","text":"<link src=\"https://example.com\" target=\"_new\">Xem ngay</link>"},{"key":"C","text":"<a src=\"https://example.com\" open=\"new\">Xem ngay</a>"},{"key":"D","text":"<href url=\"https://example.com\">Xem ngay</href>"}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"A"}'::jsonb, $EXP$Thẻ `<a>` dùng thuộc tính `href` chỉ định đường dẫn và `target="_blank"` để mở liên kết trong tab mới.$EXP$);

    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_12f, v_lesson_id, 'mcq', 'hieu', 'common',
      $QMD$Trong bảng HTML, để gộp **3 ô liên tiếp trên cùng một hàng** (gộp 3 cột thành 1 ô), ta dùng thuộc tính nào trong thẻ `<td>` hoặc `<th>`?$QMD$,
      '[{"key":"A","text":"colspan=\"3\""},{"key":"B","text":"rowspan=\"3\""},{"key":"C","text":"merge=\"3\""},{"key":"D","text":"width=\"3\""}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"A"}'::jsonb, $EXP$`colspan="3"` gộp 3 cột trên cùng một hàng; `rowspan="3"` gộp 3 hàng theo chiều dọc.$EXP$);

    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_12f, v_lesson_id, 'true_false_group', 'hieu', 'common',
      $QMD$Xét các phát biểu về danh sách và bảng trong HTML:$QMD$,
      '[{"key":"a","text":"Thẻ <ol> dùng để tạo danh sách có thứ tự, còn thẻ <ul> tạo danh sách không có thứ tự."},{"key":"b","text":"Nội dung trong ô tiêu đề <th> mặc định được trình duyệt hiển thị in đậm và căn giữa."},{"key":"c","text":"Trong một bảng HTML, thẻ <td> dùng để tạo một hàng mới còn thẻ <tr> tạo một ô dữ liệu."},{"key":"d","text":"Thuộc tính start=\"5\" trong thẻ <ol> giúp danh sách đánh số bắt đầu từ 5."}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"a":true,"b":true,"c":false,"d":true}'::jsonb, $EXP$- **a, b, d) Đúng.**
- **c) Sai:** Ngược lại — `<tr>` (table row) tạo hàng, `<td>` (table data) tạo ô dữ liệu.$EXP$);

  END IF;

  -- [12-F] Bài 3. Chèn Đa phương tiện (img, audio, video, iframe) & Ngữ nghĩa HTML5
  INSERT INTO public.lessons (topic_id, title, slug, summary, content_md, estimated_minutes, xp_reward, order_index, is_published, is_key_lesson)
  VALUES (
    v_12f,
    'Bài 3. Chèn Đa phương tiện (img, audio, video, iframe) & Ngữ nghĩa HTML5',
    'bai-2-da-phuong-tien-va-bo-cuc-html5',
    'Cú pháp ngắn gọn chèn ảnh, âm thanh, video, khung nhúng iframe và sơ đồ bố cục ngữ nghĩa header – nav – main – footer.',
    $MD$## 🎯 Mục tiêu bài học
- Viết đúng cú pháp chèn ảnh (`<img>`), âm thanh (`<audio>`), video (`<video>`) và khung nhúng (`<iframe>`).
- Hiểu rõ vai trò các thẻ bố cục ngữ nghĩa HTML5 (`<header>`, `<nav>`, `<main>`, `<section>`, `<article>`, `<footer>`).

## 📊 Bảng tổng hợp 4 thẻ Đa phương tiện & Nhúng
| Thẻ | Cú pháp chuẩn cần nhớ | Thuộc tính then chốt |
| :--- | :--- | :--- |
| **Ảnh** | `<img src="anh.jpg" alt="Mô tả" width="400">` | `src` (đường dẫn ảnh), `alt` (chữ thay thế khi lỗi ảnh / hỗ trợ người khiếm thị) |
| **Âm thanh** | `<audio src="nhac.mp3" controls></audio>` | `controls` (hiện thanh phát/âm lượng), `autoplay`, `loop`, `muted` |
| **Video** | `<video width="600" controls poster="bia.jpg"><source src="clip.mp4" type="video/mp4"></video>` | `controls`, `poster` (ảnh bìa trước khi bấm phát), `width`/`height` |
| **Khung nhúng** | `<iframe src="https://..." width="600" height="400"></iframe>` | Nhúng trực tiếp trang web khác, bản đồ Google Maps hoặc video YouTube |

## 🗺️ Sơ đồ bố cục thẻ ngữ nghĩa HTML5
```text
┌────────────────────────────────────────────────────────┐
│  <header>  Logo, tên trang web, banner đầu trang       │
├────────────────────────────────────────────────────────┤
│  <nav>     Thanh điều hướng (Menu các liên kết chính)  │
├──────────────────────────────────┬─────────────────────┤
│  <main>  Nội dung chính          │ <aside>             │
│   ├── <section> Khu vực chủ đề   │ Thanh bên, mục lục  │
│   └── <article> Bài viết độc lập │                     │
├──────────────────────────────────┴─────────────────────┤
│  <footer>  Bản quyền, địa chỉ liên hệ cuối trang       │
└────────────────────────────────────────────────────────┘
```

## 💡 Ví dụ minh họa
```html
<!-- Chèn ảnh + video có ảnh bìa và nút điều khiển + nhúng bản đồ -->
<img src="truong-tran-phu.jpg" alt="Cổng trường THPT Trần Phú" width="480">
<video width="560" controls poster="bia-video.jpg">
  <source src="gioi-thieu-clb.mp4" type="video/mp4">
</video>
<iframe src="https://tranphu.edu.vn" width="600" height="350"></iframe>
```

## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Nhầm `src` với `href`:** `<img>`, `<audio>`, `<video>`, `<iframe>`, `<source>` đều dùng **`src`** (không dùng `href`).
- **⚠️ Quên thuộc tính `controls`:** Thiếu `controls` trong `<audio>` / `<video>` sẽ **không hiện nút phát và thanh âm lượng**.

## ⚡ Ghi nhớ trong 30 giây
1. `<img>` là thẻ đơn, luôn nên có **`src`** và **`alt`**.
2. `<audio>` & `<video>` cần **`controls`** để người dùng điều khiển phát/dừng.
3. `<iframe>` nhúng trang web khác vào bên trong trang hiện tại.$MD$,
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

  -- [12-F] Bài 4. Tạo Biểu mẫu (Form) và Các phần tử nhập liệu HTML
  INSERT INTO public.lessons (topic_id, title, slug, summary, content_md, estimated_minutes, xp_reward, order_index, is_published, is_key_lesson)
  VALUES (
    v_12f,
    'Bài 4. Tạo Biểu mẫu (Form) và Các phần tử nhập liệu HTML',
    'bai-4-bieu-mau-html-form',
    'Sơ đồ các loại thẻ input (text, password, radio, checkbox, submit), thẻ label liên kết for/id và select/textarea.',
    $MD$## 🎯 Mục tiêu bài học
- Biết tạo biểu mẫu thu thập dữ liệu người dùng bằng thẻ `<form>`.
- Phân biệt rõ **`radio`** (chọn 1) với **`checkbox`** (chọn nhiều) và cách liên kết `<label for="...">` với `id`.

## 📊 Khối kiến thức: Các loại điều khiển nhập liệu trong `<form>`
| Phần tử / Thuộc tính | Vai trò & Hành vi trên trình duyệt |
| :--- | :--- |
| `<input type="text">` | Ô nhập văn bản một dòng (họ tên, tên đăng nhập) |
| `<input type="password">` | Ô nhập mật khẩu (ẩn kí tự thành dấu chấm tròn `••••`) |
| `<input type="radio" name="g">` | **Chọn duy nhất 1** phương án trong cùng nhóm có **cùng `name`** |
| `<input type="checkbox">` | **Chọn nhiều** phương án độc lập cùng lúc |
| `<input type="submit">` | Nút gửi dữ liệu biểu mẫu lên máy chủ |
| `<textarea rows="4">` | Vùng nhập văn bản **nhiều dòng** (góp ý, mô tả) |
| `<select>` + `<option>` | Danh sách chọn thả xuống (Dropdown) |
| `<label for="x">` | Nhãn gắn với ô có `id="x"` → bấm vào chữ nhãn cũng kích hoạt ô nhập |

## 💻 Mã nguồn Biểu mẫu đăng kí chuẩn thi THPT
```html
<form action="/dang-ki" method="POST">
  <label for="hoten">Họ và tên:</label>
  <input type="text" id="hoten" name="hoten" required><br>

  <!-- Radio cùng name="nhanh" → chỉ chọn được 1 -->
  <p>Chọn định hướng thi:</p>
  <input type="radio" id="cs" name="nhanh" value="CS">
  <label for="cs">Khoa học máy tính (CS)</label>
  <input type="radio" id="ict" name="nhanh" value="ICT">
  <label for="ict">Tin học ứng dụng (ICT)</label><br>

  <!-- Checkbox → chọn nhiều CLB -->
  <input type="checkbox" id="clb1" name="clb" value="coding">
  <label for="clb1">CLB Lập trình</label>

  <input type="submit" value="Gửi đăng kí">
</form>
```

## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Radio khác `name`:** Nếu 2 nút `type="radio"` đặt `name` **khác nhau**, trình duyệt cho chọn cả 2 (mất tác dụng chọn 1!).
- **⚠️ Nhầm `for` gắn với `name`:** Thuộc tính `for` của `<label>` phải trùng khít với **`id`** của `<input>` (không phải `name`).

## ⚡ Ghi nhớ trong 30 giây
1. **`radio`** (trùng `name`) = chọn 1 · **`checkbox`** = chọn nhiều · **`password`** = ẩn kí tự.
2. **`<label for="A">`** luôn khớp với **`id="A"`**.
3. Nhập văn bản nhiều dòng dùng **`<textarea>`**; danh sách thả xuống dùng **`<select>` + `<option>`**.$MD$,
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
      v_12f, v_lesson_id, 'mcq', 'biet', 'common',
      $QMD$Để tạo nhóm nút chọn **chỉ cho phép người dùng chọn duy nhất một** phương án (ví dụ giới tính Nam/Nữ), ta dùng loại `<input>` nào?$QMD$,
      '[{"key":"A","text":"type=\"radio\" và đặt cùng giá trị thuộc tính name"},{"key":"B","text":"type=\"checkbox\" và đặt khác giá trị thuộc tính name"},{"key":"C","text":"type=\"text\" và đặt cùng giá trị id"},{"key":"D","text":"type=\"submit\" và đặt cùng value"}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"A"}'::jsonb, $EXP$Các nút `type="radio"` có cùng thuộc tính `name` tạo thành một nhóm loại trừ lẫn nhau, chỉ chọn được 1 phương án.$EXP$);

    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_12f, v_lesson_id, 'mcq', 'biet', 'common',
      $QMD$Thẻ HTML nào dùng để tạo **vùng nhập văn bản nhiều dòng** (như ô nhập nhận xét, ghi chú) trong biểu mẫu?$QMD$,
      '[{"key":"A","text":"<textarea>"},{"key":"B","text":"<select>"},{"key":"C","text":"<label>"},{"key":"D","text":"<input type=\"password\">"}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"A"}'::jsonb, $EXP$`<textarea>` tạo khung nhập văn bản nhiều dòng; `<input type="text">` chỉ nhập 1 dòng.$EXP$);

    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_12f, v_lesson_id, 'true_false_group', 'hieu', 'common',
      $QMD$Xét đoạn mã HTML biểu mẫu:
```html
<input type="checkbox" id="tin" name="mon">
<label for="tin">Tin học</label>
```$QMD$,
      '[{"key":"a","text":"Khi bấm vào chữ \"Tin học\", ô kiểm phía trước cũng được đánh dấu chọn."},{"key":"b","text":"Người dùng có thể chọn đồng thời nhiều ô có kiểu type=\"checkbox\"."},{"key":"c","text":"Thuộc tính for của <label> phải khớp với thuộc tính name của <input> chứ không phải id."},{"key":"d","text":"Thẻ <input type=\"password\"> sẽ che dấu kí tự người dùng gõ vào."}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"a":true,"b":true,"c":false,"d":true}'::jsonb, $EXP$- **a, b, d) Đúng.**
- **c) Sai:** Thuộc tính `for` của `<label>` liên kết qua **`id`** của `<input>`.$EXP$);

  END IF;

  -- [12-F] Bài 5. Giới thiệu CSS, 3 cách nhúng CSS và Định dạng Văn bản – Màu sắc
  INSERT INTO public.lessons (topic_id, title, slug, summary, content_md, estimated_minutes, xp_reward, order_index, is_published, is_key_lesson)
  VALUES (
    v_12f,
    'Bài 5. Giới thiệu CSS, 3 cách nhúng CSS và Định dạng Văn bản – Màu sắc',
    'bai-5-gioi-thieu-css-va-dinh-dang-van-ban',
    'Bảng phân biệt Inline / Internal / External CSS và bộ thuộc tính định dạng phông chữ, màu sắc, căn lề hay ra nhất trong đề thi.',
    $MD$## 🎯 Mục tiêu bài học
- Phân biệt rõ **3 cách áp dụng CSS** vào HTML (**Inline, Internal, External**).
- Viết chuẩn cú pháp CSS và thuộc các thuộc tính định dạng **màu chữ, màu nền, phông chữ, căn lề**.

## 📊 Khối 1: So sánh 3 cách gắn CSS vào trang web
| Cách nhúng CSS | Vị trí viết | Cú pháp mẫu | Khi nào dùng? |
| :--- | :--- | :--- | :--- |
| **1. Inline CSS** | Thuộc tính `style` ngay trong thẻ mở | `<p style="color: red;">Chào</p>` | Định dạng nhanh **1 phần tử duy nhất** (độ ưu tiên cao nhất) |
| **2. Internal CSS** | Trong cặp thẻ `<style>...</style>` đặt ở `<head>` | `<style> p { color: blue; } </style>` | Định dạng riêng cho **1 trang HTML** |
| **3. External CSS** | Tệp `.css` riêng, liên kết bằng `<link>` ở `<head>` | `<link rel="stylesheet" href="style.css">` | **Khuyên dùng** cho nhiều trang web dùng chung 1 giao diện |

## 💻 Khối 2: Cú pháp & Thuộc tính văn bản – màu sắc chuẩn
```css
/* Cú pháp: bộ_chọn { thuộc_tính: giá_trị; } */
h1 {
  color: #1e3a8a;              /* Màu chữ (tên màu / mã HEX / rgb) */
  background-color: #fef3c7;   /* Màu nền */
  font-family: Arial, sans-serif; /* Phông chữ */
  font-size: 24px;             /* Cỡ chữ */
  font-weight: bold;           /* Độ đậm: normal | bold */
  font-style: italic;          /* Kiểu nghiêng: normal | italic */
  text-align: center;          /* Căn lề: left | center | right | justify */
  text-decoration: none;       /* Gạch chân: underline | none */
}
```

## 💡 Ví dụ minh họa
```html
<head>
  <style>
    h2 { color: #1d4ed8; text-align: center; }   /* Tiêu đề màu xanh dương, căn giữa */
    p  { font-size: 16px; font-style: italic; }  /* Chữ cỡ 16px, in nghiêng */
  </style>
</head>
<body>
  <h2>Ôn thi Tốt nghiệp Tin học 12</h2>
  <p style="color: red;">Đoạn này chữ màu đỏ vì Inline CSS ưu tiên cao hơn Internal CSS!</p>
</body>
```

## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Nhầm `color` với `font-color` / `text-color`:** CSS **CHỈ** dùng **`color`** để chỉnh màu chữ (không có `font-color`).
- **⚠️ Nhầm cách liên kết External CSS:** Dùng **`<link rel="stylesheet" href="style.css">`** trong `<head>` (không dùng `src=` và không dùng thẻ `<a>`).
- **⚠️ Nhầm `font-style: italic` với `font-weight: bold`:** `style` = nghiêng; `weight` = đậm.

## ⚡ Ghi nhớ trong 30 giây
1. **3 cách nhúng:** Inline (`style="..."`) · Internal (`<style>`) · External (`<link rel="stylesheet" href="...">`).
2. **Màu chữ = `color`** · **Màu nền = `background-color`** · **Đậm = `font-weight: bold`** · **Nghiêng = `font-style: italic`**.
3. Cuối mỗi khai báo thuộc tính CSS ngăn cách bằng dấu chấm phẩy **`;`**.$MD$,
    12, 25, 5, true, true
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
      v_12f, v_lesson_id, 'mcq', 'biet', 'common',
      $QMD$Câu lệnh HTML nào dùng để liên kết một tệp **External CSS** có tên `main.css` vào bên trong thẻ `<head>`?$QMD$,
      '[{"key":"A","text":"<link rel=\"stylesheet\" href=\"main.css\">"},{"key":"B","text":"<style src=\"main.css\"></style>"},{"key":"C","text":"<a href=\"main.css\">CSS</a>"},{"key":"D","text":"<css link=\"main.css\">"}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"A"}'::jsonb, $EXP$External CSS được liên kết bằng thẻ `<link rel="stylesheet" href="tên_tệp.css">` đặt trong `<head>`.$EXP$);

    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_12f, v_lesson_id, 'mcq', 'biet', 'common',
      $QMD$Trong CSS, khai báo nào đặt **chữ in đậm** và **căn giữa** cho đoạn văn bản?$QMD$,
      '[{"key":"A","text":"font-weight: bold; text-align: center;"},{"key":"B","text":"font-style: bold; align: center;"},{"key":"C","text":"text-bold: true; center: true;"},{"key":"D","text":"weight: bold; font-align: middle;"}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"A"}'::jsonb, $EXP$`font-weight: bold` đặt chữ đậm; `text-align: center` căn giữa văn bản.$EXP$);

    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_12f, v_lesson_id, 'true_false_group', 'hieu', 'common',
      $QMD$Xét khai báo CSS: `p, h1 { color: blue; font-style: italic; }`$QMD$,
      '[{"key":"a","text":"Quy tắc áp dụng đồng thời cho tất cả các thẻ <p> và thẻ <h1>."},{"key":"b","text":"Chữ của các phần tử này sẽ hiển thị màu xanh dương và in nghiêng."},{"key":"c","text":"Khai báo trên sẽ đổi màu nền của trang web thành màu xanh dương."},{"key":"d","text":"External CSS giúp áp dụng thống nhất một bộ định dạng cho nhiều trang HTML khác nhau."}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"a":true,"b":true,"c":false,"d":true}'::jsonb, $EXP$- **a, b, d) Đúng.**
- **c) Sai:** `color` đổi **màu chữ**, muốn đổi màu nền phải dùng `background-color`.$EXP$);

  END IF;

  -- [12-F] Bài 6. Bộ chọn CSS, Độ ưu tiên, Lớp giả và Mô hình hộp (Box Model)
  INSERT INTO public.lessons (topic_id, title, slug, summary, content_md, estimated_minutes, xp_reward, order_index, is_published, is_key_lesson)
  VALUES (
    v_12f,
    'Bài 6. Bộ chọn CSS, Độ ưu tiên, Lớp giả và Mô hình hộp (Box Model)',
    'bai-2-dinh-dang-css-bo-chon-box-model',
    'Infographic Mô hình hộp Box Model + Tháp độ ưu tiên bộ chọn (!important > Inline > #id > .class > thẻ) và lớp giả :hover/:focus.',
    $MD$## 🎯 Mục tiêu bài học
- Sử dụng thành thạo các bộ chọn: **thẻ**, **`.class`**, **`#id`**, **tổ hợp (`p, h1` vs `div p`)** và **lớp giả (`:hover`, `:focus`, `:active`)**.
- Nắm chắc **Tháp độ ưu tiên CSS** và cấu tạo 4 lớp của **Mô hình hộp (Box Model)**.

## 🗺️ Infographic Mô hình hộp & Tháp độ ưu tiên CSS
![Infographic Mô hình hộp CSS Box Model và Tháp độ ưu tiên bộ chọn CSS](/infographics/infographic-css-box-model.jpg)

## 📊 Khối 1: Bảng tra nhanh Bộ chọn & Lớp giả CSS
| Bộ chọn | Kí hiệu | Ý nghĩa | Độ ưu tiên |
| :--- | :--- | :--- | :---: |
| **Inline style** | `style="..."` | Gắn trực tiếp trên thẻ HTML | Cao nhất (sau `!important`) |
| **ID** | `#tieu-de` | Chọn phần tử có `id="tieu-de"` (duy nhất 1 phần tử) | Rất cao (100) |
| **Class** | `.noi-bat` | Chọn mọi phần tử có `class="noi-bat"` (1 thẻ có thể mang nhiều class) | Trung bình (10) |
| **Lớp giả** | `a:hover`, `input:focus` | Trạng thái khi di chuột vào (`:hover`), đang chọn ô nhập (`:focus`), đang nhấn (`:active`) | Trung bình (10) |
| **Phần tử (Tag)** | `p`, `h1` | Chọn tất cả thẻ cùng tên | Thấp (1) |
| **Nhóm vs Con cháu** | `p, h1` vs `div p` | `p, h1`: cả `p` và `h1` · `div p`: thẻ `p` nằm bên trong `div` | Tính theo từng thành phần |

## 💻 Khối 2: Mô hình hộp (Box Model) từ trong ra ngoài
```css
.card {
  width: 300px;               /* 1. Content: Vùng chứa nội dung */
  padding: 16px;              /* 2. Padding: Khoảng đệm TRONG viền */
  border: 2px solid #2563eb;  /* 3. Border:  Đường viền hộp */
  margin: 20px;               /* 4. Margin:  Lề NGOÀI tách các hộp với nhau */
}
.card:hover {
  background-color: #eff6ff;  /* Đổi nền khi di chuột vào */
}
```

## 💡 Ví dụ minh họa
- **Bài toán tính độ ưu tiên CSS (rất hay gặp trong đề thi):**
```html
<style>
  p { color: black; }          /* Độ ưu tiên: 1 (Thẻ) */
  .chu-xanh { color: blue; }   /* Độ ưu tiên: 10 (Class) */
  #dac-biet { color: green; }  /* Độ ưu tiên: 100 (ID) → THẮNG! */
</style>
<p id="dac-biet" class="chu-xanh">Dòng chữ này có màu gì?</p>
```
→ Kết quả hiển thị màu **xanh lá (`green`)** vì bộ chọn ID `#dac-biet` ưu tiên cao hơn `.class` và thẻ `p`.

## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Nhầm `padding` và `margin`:** **`padding`** nằm **bên trong** đường viền (đẩy chữ khỏi viền); **`margin`** nằm **bên ngoài** đường viền (tạo khoảng cách giữa hai phần tử).
- **⚠️ Nhầm `.` (class) và `#` (id):** **Dấu chấm `.`** = `class` (dùng lại nhiều lần); **Dấu thăng `#`** = `id` (duy nhất).
- **⚠️ Trạng thái `display: none` vs `visibility: hidden`:** `display: none` xóa khỏi bố cục (không chiếm chỗ); `visibility: hidden` làm tàng hình nhưng **vẫn chiếm chỗ**.

## ⚡ Ghi nhớ trong 30 giây
1. **Box Model từ trong ra ngoài:** `Content` → `Padding` → `Border` → `Margin`.
2. **Tháp ưu tiên:** `!important` > Inline > `#id` > `.class` / `:hover` > thẻ (`p`, `h1`); cùng mức ưu tiên thì **quy tắc viết sau thắng**.
3. Một phần tử HTML có thể gắn **nhiều `class`** (cách nhau bằng dấu cách), nhưng chỉ nên có **1 `id` duy nhất**.$MD$,
    15, 30, 6, true, true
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

  -- [12-G] Bài 1. Nhóm nghề Dịch vụ trong ngành CNTT (Sửa chữa & Bảo trì máy tính)
  INSERT INTO public.lessons (topic_id, title, slug, summary, content_md, estimated_minutes, xp_reward, order_index, is_published, is_key_lesson)
  VALUES (
    v_12g,
    'Bài 1. Nhóm nghề Dịch vụ trong ngành CNTT (Sửa chữa & Bảo trì máy tính)',
    'bai-1-nhom-nghe-dich-vu-va-quan-tri-cntt',
    'Infographic 2 trụ cột nghề CNTT, khối mô tả công việc, yêu cầu kiến thức – kĩ năng và cơ hội việc làm của Kĩ thuật viên sửa chữa, bảo trì máy tính.',
    $MD$## 🎯 Mục tiêu bài học
- Nêu rõ công việc chính của nghề **Sửa chữa và bảo trì máy tính** (nhóm nghề Dịch vụ).
- Xác định yêu cầu kiến thức, kĩ năng mềm, ngành đào tạo liên quan và nhu cầu nhân lực.

## 🗺️ Infographic 2 nhóm nghề cốt lõi trong Tin học 12
![Infographic Hai trụ cột nghề nghiệp CNTT: Nhóm nghề Dịch vụ và Nhóm nghề Quản trị](/infographics/infographic-it-careers.jpg)

## 📊 Khối kiến thức: Nghề Sửa chữa & Bảo trì máy tính (Nhóm Dịch vụ)
| Yếu tố hướng nghiệp | Nội dung trọng tâm |
| :--- | :--- |
| **Công việc chính** | • **Phần cứng:** Lắp đặt, thay thế linh kiện (RAM, SSD, nguồn...), vệ sinh, chẩn đoán lỗi thiết bị.<br>• **Phần mềm:** Cài đặt/cập nhật hệ điều hành, trình điều khiển (driver), diệt virus, sao lưu dữ liệu.<br>• **Hỗ trợ người dùng (Helpdesk):** Tư vấn cấu hình, hướng dẫn sử dụng, khắc phục sự cố máy trạm. |
| **Kiến thức & Kĩ năng** | Hiểu cấu trúc máy tính, hệ điều hành, mạng cơ bản; **kĩ năng giao tiếp**, lắng nghe, chẩn đoán sự cố và tự cập nhật công nghệ mới. |
| **Ngành học liên quan** | Kĩ thuật sửa chữa lắp ráp máy tính (Cao đẳng/Trung cấp nghề), Công nghệ kĩ thuật máy tính, Công nghệ thông tin. |
| **Nhu cầu nhân lực** | Ổn định và cao tại doanh nghiệp, trường học, bệnh viện, trung tâm bảo hành nhờ số lượng thiết bị số ngày càng lớn. |

## 💡 Ví dụ minh họa
- **Tình huống thực tế của Kĩ thuật viên bảo trì máy tính:** Máy tính phòng kế toán khởi động chậm và báo lỗi thiếu bộ nhớ. Kĩ thuật viên kiểm tra phần cứng → nâng cấp ổ cứng HDD lên **SSD**, nâng cấp **RAM**, cài lại hệ điều hành, sao lưu dữ liệu và hướng dẫn nhân viên cách sử dụng an toàn.

## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Nhầm việc của Kĩ thuật viên sửa chữa với Kĩ sư quản trị mạng:** Kĩ thuật viên sửa chữa tập trung vào **máy tính cá nhân, linh kiện, cài phần mềm & hỗ trợ người dùng**; còn thiết kế hạ tầng mạng, tường lửa, bảo mật hệ thống lớn thuộc **Nhóm nghề Quản trị**.

## ⚡ Ghi nhớ trong 30 giây
1. **Nhóm Dịch vụ** = Sửa chữa, bảo trì phần cứng + cài đặt phần mềm + hỗ trợ khách hàng.
2. Không chỉ cần giỏi kĩ thuật mà còn cần **kĩ năng giao tiếp và tư vấn khách hàng**.$MD$,
    10, 25, 1, true, true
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

  -- [12-G] Bài 2. Nhóm nghề Quản trị trong ngành CNTT (Mạng, Hệ thống & An toàn thông tin)
  INSERT INTO public.lessons (topic_id, title, slug, summary, content_md, estimated_minutes, xp_reward, order_index, is_published, is_key_lesson)
  VALUES (
    v_12g,
    'Bài 2. Nhóm nghề Quản trị trong ngành CNTT (Mạng, Hệ thống & An toàn thông tin)',
    'bai-2-nhom-nghe-quan-tri-cntt',
    'Bảng phân biệt 3 nghề Quản trị trọng điểm: Quản trị mạng, Bảo mật hệ thống thông tin và Quản trị – bảo trì hệ thống, cùng cách tra cứu thông tin hướng nghiệp.',
    $MD$## 🎯 Mục tiêu bài học
- Phân biệt rõ công việc của **Quản trị mạng**, **Bảo mật hệ thống thông tin** và **Quản trị & bảo trì hệ thống**.
- Biết cách tự tìm kiếm, đánh giá thông tin hướng nghiệp và chứng chỉ CNTT uy tín.

## 📊 Bảng đối chiếu 3 vị trí thuộc Nhóm nghề Quản trị
| Vị trí nghề nghiệp | Công việc cốt lõi | Ngành đào tạo liên quan |
| :--- | :--- | :--- |
| **Quản trị mạng** | Thiết kế, cấu hình thiết bị mạng (Router, Switch), phân quyền truy cập, giám sát hiệu năng và xử lí sự cố đường truyền | Mạng máy tính và Truyền thông dữ liệu |
| **Bảo mật hệ thống thông tin** | Thiết lập tường lửa, mã hóa, kiểm tra lỗ hổng, phát hiện và ứng phó tấn công mạng, tuân thủ luật an ninh mạng | An toàn thông tin (An ninh mạng) |
| **Quản trị & Bảo trì hệ thống** | Vận hành máy chủ (Server), hệ CSDL, sao lưu phục hồi dữ liệu, đảm bảo hệ thống thông tin hoạt động 24/7 | Hệ thống thông tin, Công nghệ thông tin |

## 💡 Kĩ năng tra cứu hướng nghiệp thông minh
- Tra cứu **chương trình đào tạo** (chuẩn đầu ra, tổ hợp xét tuyển) trên cổng thông tin các trường ĐH/CĐ uy tín.
- Đọc **tin tuyển dụng thực tế** để biết yêu cầu chứng chỉ (CCNA, CompTIA, AWS...) và kĩ năng ngoại ngữ.
- Giao lưu trao đổi qua các kênh truyền thông số đáng tin cậy với thầy cô, cựu học sinh, chuyên gia.

## 💡 Ví dụ minh họa
- **Phân vai xử lí sự cố tại doanh nghiệp:**
  - *Đứt kết nối mạng giữa 2 tầng lầu, cần cấu hình lại Router/Switch* → **Kĩ sư Quản trị mạng**.
  - *Phát hiện dấu hiệu truy cập trái phép, tấn công mã độc đòi tiền chuộc* → **Chuyên viên Bảo mật hệ thống thông tin**.
  - *Máy chủ CSDL quá tải, cần sao lưu và phục hồi dữ liệu* → **Quản trị & Bảo trì hệ thống**.

## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Nhầm "Quản trị mạng phải tự lập trình ứng dụng di động / thiết kế web thương mại":** Sai! Quản trị mạng tập trung **vận hành, phân quyền, bảo vệ và khắc phục sự cố hạ tầng mạng**.

## ⚡ Ghi nhớ trong 30 giây
1. **Nhóm Quản trị gồm 3 nhánh lớn:** Quản trị mạng · Bảo mật HTTT · Quản trị & bảo trì hệ thống.
2. Chuyển đổi số làm **nhu cầu nhân lực Quản trị và An toàn thông tin tăng rất mạnh**.
3. Khi chọn chứng chỉ CNTT, quan trọng nhất là **mức độ công nhận của nhà tuyển dụng**, lộ trình học và chi phí.$MD$,
    10, 25, 2, true, false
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
      $QMD$Công việc nào sau đây **KHÔNG** thuộc nhiệm vụ chính của kĩ sư quản trị mạng?$QMD$,
      '[{"key":"A","text":"Quản lí thiết bị mạng và vận hành hạ tầng mạng ổn định."},{"key":"B","text":"Lập trình viết trò chơi giải trí trên điện thoại di động."},{"key":"C","text":"Bảo vệ mạng trước các nguy cơ tấn công và truy cập trái phép."},{"key":"D","text":"Phân quyền truy cập và khắc phục sự cố kết nối mạng."}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"B"}'::jsonb, $EXP$Lập trình trò chơi di động thuộc nhóm nghề phát triển phần mềm, không phải nhiệm vụ của kĩ sư quản trị mạng.$EXP$);

    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_12g, v_lesson_id, 'mcq', 'biet', 'common',
      $QMD$Ngành học đại học nào gắn trực tiếp nhất với công việc **phát hiện lỗ hổng, phòng chống tấn công mạng và bảo vệ dữ liệu tổ chức**?$QMD$,
      '[{"key":"A","text":"An toàn thông tin"},{"key":"B","text":"Thiết kế đồ họa"},{"key":"C","text":"Sư phạm Mĩ thuật"},{"key":"D","text":"Kế toán doanh nghiệp"}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"A"}'::jsonb, $EXP$Ngành An toàn thông tin đào tạo chuyên sâu về bảo mật mạng, mã hóa, kiểm thử xâm nhập và ứng phó sự cố an ninh mạng.$EXP$);

    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_12g, v_lesson_id, 'true_false_group', 'hieu', 'common',
      $QMD$Xét các nhận định về nhóm nghề Quản trị trong ngành CNTT:$QMD$,
      '[{"key":"a","text":"Quản trị và bảo trì hệ thống chịu trách nhiệm vận hành máy chủ, sao lưu và đảm bảo hệ thống thông tin hoạt động liên tục."},{"key":"b","text":"Người làm bảo mật hệ thống thông tin cần hiểu biết về mạng máy tính, pháp luật an ninh mạng và quản lí rủi ro."},{"key":"c","text":"Kĩ sư quản trị mạng chỉ cần học xong đại học một lần và không bao giờ cần cập nhật công nghệ mới."},{"key":"d","text":"Đọc mô tả công việc trên các trang tuyển dụng uy tín giúp học sinh hiểu yêu cầu thực tế của nghề."}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"a":true,"b":true,"c":false,"d":true}'::jsonb, $EXP$- **a, b, d) Đúng.**
- **c) Sai:** Công nghệ mạng và an ninh mạng thay đổi liên tục nên người làm nghề phải học tập suốt đời.$EXP$);

  END IF;

  -- [12-F-ICT] Bài 1 (ICT). Bố cục Website, Thanh điều hướng và Tạo trang con bằng phần mềm
  INSERT INTO public.lessons (topic_id, title, slug, summary, content_md, estimated_minutes, xp_reward, order_index, is_published, is_key_lesson)
  VALUES (
    v_12f_ict,
    'Bài 1 (ICT). Bố cục Website, Thanh điều hướng và Tạo trang con bằng phần mềm',
    'bai-1-ict-phan-mem-tao-trang-web',
    'Quy trình thiết kế website bằng Mobirise / Google Sites, cấu trúc 4 vùng Header – Nav – Main – Footer và quản lí trang con.',
    $MD$## 🎯 Mục tiêu bài học
- Nắm quy trình chuẩn thiết kế website bằng phần mềm kéo – thả (**Mobirise, Google Sites**).
- Tổ chức hợp lí cấu trúc **Header – Thanh điều hướng (Menu) – Nội dung chính – Chân trang (Footer)** và hệ thống **trang con**.

## 🗺️ Sơ đồ bố cục chuẩn & Quy trình 4 bước tạo Website
![Infographic Bố cục trang web chuẩn HTML5 gồm Header, Nav, Main Content và Footer](/infographics/infographic-html-dom.jpg)

```text
  [1. Lập kế hoạch]   ──► [2. Dựng khung]     ──► [3. Thêm nội dung]   ──► [4. Kiểm tra & Xuất bản]
  • Mục tiêu trang        • Chọn Theme đồng bộ    • Khối văn bản, ảnh      • Xem trước PC & Mobile
  • Sơ đồ trang con       • Header + Logo         • Bộ sưu tập, video      • Kiểm tra mọi liên kết
  • Chuẩn bị ảnh/bài      • Menu + Footer chung   • Biểu mẫu liên hệ       • Publish lên Internet
```

## 📊 So sánh nhanh 2 công cụ phổ biến
| Tiêu chí | Mobirise (Ngoại tuyến) | Google Sites (Trực tuyến) |
| :--- | :--- | :--- |
| **Cách vận hành** | Cài trên máy tính, kéo thả các khối (Block) | Chạy ngay trên trình duyệt web, lưu trên Google Drive |
| **Xuất bản** | Xuất ra thư mục tĩnh (`index.html` + `assets/`) rồi tải lên hosting | Bấm **Publish** là có đường link công khai ngay |
| **Điểm chung** | Không cần tự gõ toàn bộ HTML/CSS, tự động tối ưu giao diện điện thoại (Responsive) | |

## 💡 Ví dụ minh họa
- **Sơ đồ website Câu lạc bộ Tin học (4 trang con):**
  - **Trang chủ (`index.html`):** Banner giới thiệu + 3 bài viết nổi bật.
  - **Giới thiệu:** Mục tiêu CLB, danh sách thành viên.
  - **Hoạt động:** Bộ sưu tập ảnh cuộc thi lập trình.
  - **Liên hệ:** Biểu mẫu đăng kí + bản đồ trường.
  - Thanh điều hướng đặt cố định ở **Header** của cả 4 trang để chuyển qua lại bằng 1 cú nhấp.

## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Chỉ đặt Thanh điều hướng (Menu) ở Trang chủ:** Sai! Menu cần hiển thị **nhất quán ở tất cả các trang con** để người xem chuyển trang dễ dàng.
- **⚠️ Nghĩ phần mềm tạo web bắt buộc phải viết toàn bộ code CSS bằng tay:** Sai! Phần mềm cung cấp sẵn **Theme** và **khối mẫu (Block)** kéo thả.

## ⚡ Ghi nhớ trong 30 giây
1. **4 vùng chuẩn:** Header (Logo/Banner) · Nav (Menu chuyển trang) · Main (Nội dung) · Footer (Bản quyền/Liên hệ).
2. Luôn lập **sơ đồ trang con (Sitemap)** và chuẩn bị tư liệu trước khi kéo thả giao diện.$MD$,
    12, 25, 1, true, true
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

  -- [12-F-ICT] Bài 2 (ICT). Chèn Đa phương tiện, Biểu mẫu và Xuất bản Website
  INSERT INTO public.lessons (topic_id, title, slug, summary, content_md, estimated_minutes, xp_reward, order_index, is_published, is_key_lesson)
  VALUES (
    v_12f_ict,
    'Bài 2 (ICT). Chèn Đa phương tiện, Biểu mẫu và Xuất bản Website',
    'bai-2-ict-da-phuong-tien-bieu-mau-xuat-ban-web',
    'Khối hướng dẫn chèn bộ sưu tập ảnh, nhúng video YouTube/Google Maps, biểu mẫu đăng kí và kiểm tra Responsive trước khi xuất bản.',
    $MD$## 🎯 Mục tiêu bài học
- Chọn đúng thành phần chèn **ảnh, bộ sưu tập (Gallery/Carousel), video, bản đồ và biểu mẫu (Form)**.
- Thực hiện kiểm tra đa thiết bị (**Preview**) và **xuất bản (Publish)** trang web đúng quy trình, tuân thủ bản quyền.

## 📊 Khối kiến thức: Chọn đúng thành phần cho từng nhu cầu thực tế
| Nhu cầu trên trang web | Thành phần nên dùng trong phần mềm tạo web | Lưu ý quan trọng |
| :--- | :--- | :--- |
| Trưng bày nhiều ảnh hoạt động đẹp mắt | **Bộ sưu tập ảnh (Gallery / Image Carousel)** | Tối ưu dung lượng ảnh, tôn trọng bản quyền/ghi nguồn |
| Chèn video giới thiệu trường/CLB | **Nhúng liên kết YouTube (URL / Embed)** | Giúp web nhẹ, tải nhanh hơn so với tải tệp video nặng lên web |
| Thu thập đăng kí CLB / Góp ý | **Biểu mẫu (Form / Google Forms)** | Đặt ở trang Liên hệ hoặc khu vực nội dung chính (không nhét chật vào chân trang) |
| Chỉ đường tới trường / cửa hàng | **Nhúng Bản đồ (Google Maps)** | Cho phép phóng to, thu nhỏ, xem chỉ đường trực tiếp |
| Kiểm tra trước khi công khai | **Xem trước (Preview)** trên PC, Tablet, Mobile | Soát lỗi chính tả, vỡ khung, liên kết hỏng |

## 💡 Ví dụ minh họa
- **Tình huống tối ưu trang web du lịch địa phương:**
  - Có 15 ảnh danh lam thắng cảnh → dùng **Băng chuyền ảnh (Image Carousel / Gallery)** thay vì xếp 15 ảnh khổng lồ dọc trang.
  - Có video giới thiệu 5 phút trên YouTube → **dán đường link YouTube (Embed)** giúp trang web tải dưới 2 giây.
  - Bấm **Preview (Mobile & Desktop)** kiểm tra không vỡ khung → bấm **Publish** lấy đường dẫn chia sẻ.

## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Nhầm cách chia sẻ website duy nhất là gửi tệp `.html` qua email:** Sai! Cần **xuất bản (Publish)** lên máy chủ lưu trữ (Google Sites, GitHub Pages, Vercel...) để mọi người truy cập qua đường dẫn URL.
- **⚠️ Cho rằng mọi ảnh trên web đều phải tự chụp 100%:** Sai! Có thể dùng ảnh có giấy phép mở (Creative Commons) hoặc có xin phép và ghi nguồn đầy đủ.

## ⚡ Ghi nhớ trong 30 giây
1. Video nên **nhúng qua URL YouTube** thay vì tải tệp nặng; đăng kí/liên hệ dùng **Biểu mẫu (Form)**.
2. Trước khi **Publish**, bắt buộc **Preview** trên cả màn hình máy tính và điện thoại.
3. Khi xuất bản ra máy cục bộ (Mobirise), tệp trang chủ mặc định tên là **`index.html`**.$MD$,
    12, 25, 2, true, false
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
      v_12f_ict, v_lesson_id, 'mcq', 'biet', 'ict',
      $QMD$Trong phần mềm tạo trang web, để thu thập thông tin học sinh đăng kí tham gia Câu lạc bộ Tin học, ta nên chèn thành phần nào vào trang Liên hệ?$QMD$,
      '[{"key":"A","text":"Biểu mẫu (Form)"},{"key":"B","text":"Đường kẻ phân cách (Divider)"},{"key":"C","text":"Logo chân trang"},{"key":"D","text":"Chú thích bản quyền"}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"A"}'::jsonb, $EXP$Biểu mẫu (Form / Google Forms) cho phép người truy cập nhập thông tin và gửi dữ liệu về cho người quản trị website.$EXP$);

    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_12f_ict, v_lesson_id, 'mcq', 'hieu', 'ict',
      $QMD$Vì sao nên nhúng video giới thiệu từ YouTube bằng liên kết thay vì tải trực tiếp tệp video dung lượng 500 MB lên thư mục trang web?$QMD$,
      '[{"key":"A","text":"Giúp trang web nhẹ hơn, tải nhanh hơn và tiết kiệm dung lượng lưu trữ."},{"key":"B","text":"Giúp video phát được ngay cả khi ngắt kết nối Internet."},{"key":"C","text":"Vì trang web không thể hiển thị hình ảnh."},{"key":"D","text":"Để bỏ qua mọi quy định về bản quyền."}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"A"}'::jsonb, $EXP$Nhúng video từ YouTube tận dụng hạ tầng truyền phát của YouTube, giảm tải băng thông và dung lượng cho website.$EXP$);

    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_12f_ict, v_lesson_id, 'true_false_group', 'hieu', 'ict',
      $QMD$Xét quy trình hoàn thiện và xuất bản website giới thiệu câu lạc bộ bằng phần mềm tạo web:$QMD$,
      '[{"key":"a","text":"Nên dùng chế độ Xem trước (Preview) trên cả máy tính và điện thoại trước khi xuất bản."},{"key":"b","text":"Khi xuất bản trang web tĩnh ra máy tính bằng Mobirise, tệp trang chủ mặc định là index.html."},{"key":"c","text":"Cách duy nhất để chia sẻ website cho mọi người xem là nén thư mục thành tệp ZIP gửi qua email."},{"key":"d","text":"Sử dụng hình ảnh của tác giả khác cần tuân thủ bản quyền và ghi nguồn rõ ràng."}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"a":true,"b":true,"c":false,"d":true}'::jsonb, $EXP$- **a, b, d) Đúng.**
- **c) Sai:** Website được xuất bản lên máy chủ lưu trữ (hosting/Google Sites) để mọi người truy cập qua địa chỉ URL.$EXP$);

  END IF;

  -- [12-F-CS] Bài 1 (CS). Học máy (Machine Learning): Có giám sát & Không giám sát
  INSERT INTO public.lessons (topic_id, title, slug, summary, content_md, estimated_minutes, xp_reward, order_index, is_published, is_key_lesson)
  VALUES (
    v_12f_cs,
    'Bài 1 (CS). Học máy (Machine Learning): Có giám sát & Không giám sát',
    'bai-1-cs-hoc-may-va-khoa-hoc-du-lieu',
    'Infographic quan hệ AI – ML – DL, quy trình 4 bước huấn luyện mô hình học máy và bảng so sánh Học có giám sát vs Học không giám sát.',
    $MD$## 🎯 Mục tiêu bài học
- Phân biệt rõ quan hệ bao hàm **AI ⊃ Học máy (ML) ⊃ Học sâu (DL)**.
- Nắm quy trình **4 bước huấn luyện mô hình Học máy**.
- Phân biệt chính xác **Học có giám sát (Supervised)** và **Học không giám sát (Unsupervised)** qua ví dụ thực tế.

## 🗺️ Infographic AI – Học máy – Học sâu & 2 Phương pháp học
![Infographic Mối quan hệ AI – Học máy – Học sâu và phân biệt Học có giám sát với Không giám sát](/infographics/infographic-ml-datascience.jpg)

```text
  QUY TRÌNH 4 BƯỚC HỌC MÁY:
  [1. Thu thập & Chuẩn bị dữ liệu] ─► [2. Huấn luyện mô hình] ─► [3. Đánh giá (Test)] ─► [4. Triển khai]
```

## 📊 Bảng đối chiếu: Học có giám sát vs Học không giám sát
| Tiêu chí | Học có giám sát (Supervised Learning) | Học không giám sát (Unsupervised Learning) |
| :--- | :--- | :--- |
| **Dữ liệu huấn luyện** | **Có nhãn (đáp án sẵn)** do con người/hệ thống gắn | **Không có nhãn** |
| **2 bài toán tiêu biểu** | • **Phân loại (Classification):** Lọc thư rác (Spam/Thường), chẩn đoán bệnh<br>• **Hồi quy (Regression):** Dự đoán giá nhà, nhiệt độ | • **Phân cụm (Clustering):** Gom nhóm khách hàng theo hành vi mua sắm<br>• Phát hiện bất thường |

## 💡 Ví dụ minh họa
- **Phân loại nhanh 2 bài toán thực tế:**
  - *Bài toán 1 (Học có giám sát):* Huấn luyện trên 10 000 email đã đánh nhãn `Spam` / `Bình thường` để lọc thư rác tự động.
  - *Bài toán 2 (Học không giám sát):* Gom 50 000 khách hàng chưa gắn nhãn thành 4 nhóm theo mức chi tiêu và khung giờ mua sắm (Phân cụm).

## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Cho rằng lọc thư rác là học không giám sát:** Sai! Tập email huấn luyện đã được gắn nhãn *Thư rác / Thư thường* → **Học có giám sát**.
- **⚠️ Cho rằng mô hình học máy dự đoán chính xác tuyệt đối 100%:** Sai! Mô hình học máy hoạt động theo xác suất và phụ thuộc chất lượng dữ liệu, luôn có sai số nhất định.

## ⚡ Ghi nhớ trong 30 giây
1. **Có nhãn** → Học có giám sát (Phân loại / Hồi quy); **Không nhãn** → Học không giám sát (Phân cụm).
2. **Bước 1** của mọi dự án Học máy luôn là **Thu thập và chuẩn bị dữ liệu**.$MD$,
    12, 25, 1, true, true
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

  -- [12-F-CS] Bài 2 (CS). Khoa học dữ liệu, Big Data 5V và Vai trò của máy tính
  INSERT INTO public.lessons (topic_id, title, slug, summary, content_md, estimated_minutes, xp_reward, order_index, is_published, is_key_lesson)
  VALUES (
    v_12f_cs,
    'Bài 2 (CS). Khoa học dữ liệu, Big Data 5V và Vai trò của máy tính',
    'bai-2-cs-khoa-hoc-du-lieu',
    'Sơ đồ 3 trụ cột Khoa học dữ liệu, 5 đặc trưng 5V của Dữ liệu lớn và vai trò của GPU/TPU, Điện toán đám mây.',
    $MD$## 🎯 Mục tiêu bài học
- Hiểu mục tiêu, **3 nền tảng liên ngành** và quy trình của **Khoa học dữ liệu (Data Science)**.
- Thuộc **5 đặc trưng 5V của Dữ liệu lớn (Big Data)** và vai trò của **máy tính, GPU/TPU, Điện toán đám mây**.

## 🗺️ Sơ đồ Khoa học dữ liệu & 5V của Big Data
```text
        [Toán & Thống kê]  +  [Khoa học máy tính]  +  [Tri thức lĩnh vực]
                                       │
                                       ▼
                     ┌───────────────────────────────────┐
                     │    KHOA HỌC DỮ LIỆU (DATA SCIENCE) │
                     │  Biến dữ liệu thô → Tri thức hữu ích│
                     └───────────────────────────────────┘
```

| 5V của Dữ liệu lớn (Big Data) | Ý nghĩa ngắn gọn |
| :--- | :--- |
| **1. Volume (Khối lượng)** | Lượng dữ liệu khổng lồ (Terabyte, Petabyte...) |
| **2. Velocity (Tốc độ)** | Dữ liệu sinh ra và cần xử lí cực nhanh theo thời gian thực |
| **3. Variety (Đa dạng)** | Đủ định dạng: bảng (có cấu trúc), JSON (bán cấu trúc), ảnh/video/văn bản (phi cấu trúc) |
| **4. Veracity (Độ xác thực)** | Mức độ tin cậy, chính xác, không nhiễu của dữ liệu |
| **5. Value (Giá trị)** | Tri thức và lợi ích thực tế khai thác được từ dữ liệu |

## 💡 Vai trò đột phá của Máy tính trong Khoa học dữ liệu
- **GPU / TPU:** Xử lí **song song** hàng nghìn phép toán ma trận cùng lúc → rút ngắn thời gian phân tích & huấn luyện mô hình.
- **Điện toán đám mây (Cloud):** Lưu trữ và tính toán phân tán linh hoạt trên nhiều máy chủ.
- **Công cụ tiêu biểu:** Python (Pandas, Scikit-learn), Excel (**PivotTable**), SAS, SPSS, Power BI.

## 💡 Ví dụ minh họa
- **Ví dụ thực tế ứng dụng Khoa học dữ liệu:** Sàn thương mại điện tử thu thập hàng triệu lượt xem và giỏ hàng mỗi giờ (**Volume + Velocity**), gồm cả bảng đơn hàng, ảnh sản phẩm và bình luận văn bản (**Variety**), chạy phân tích trên **điện toán đám mây + GPU** để tự động gợi ý đúng món hàng khách đang tìm (**Value**).

## ⚡ Ghi nhớ trong 30 giây
1. **Khoa học dữ liệu** = Toán/Thống kê + Khoa học máy tính + Tri thức chuyên ngành → **Hỗ trợ con người ra quyết định** (không thay thế con người).
2. **Trực quan hóa dữ liệu** = biểu diễn dữ liệu bằng biểu đồ, đồ thị để thấy ngay quy luật.
3. **5V:** Volume – Velocity – Variety – Veracity – Value.$MD$,
    12, 25, 2, true, false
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
      v_12f_cs, v_lesson_id, 'mcq', 'biet', 'cs',
      $QMD$Trong 5 đặc trưng (5V) của Dữ liệu lớn (Big Data), thuật ngữ **Variety** biểu thị đặc điểm nào?$QMD$,
      '[{"key":"A","text":"Sự đa dạng về định dạng và nguồn dữ liệu (bảng, văn bản, ảnh, âm thanh, video)."},{"key":"B","text":"Tốc độ phát sinh dữ liệu rất nhanh."},{"key":"C","text":"Khối lượng dữ liệu cực lớn."},{"key":"D","text":"Giá trị kinh tế của dữ liệu."}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"A"}'::jsonb, $EXP$Variety = Đa dạng (có cấu trúc, bán cấu trúc, phi cấu trúc); Volume = Khối lượng; Velocity = Tốc độ; Value = Giá trị.$EXP$);

    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_12f_cs, v_lesson_id, 'mcq', 'hieu', 'cs',
      $QMD$Mục tiêu cốt lõi của **Khoa học dữ liệu** là gì?$QMD$,
      '[{"key":"A","text":"Khám phá tri thức và trích rút thông tin hữu ích từ dữ liệu để hỗ trợ ra quyết định."},{"key":"B","text":"Thay thế hoàn toàn vai trò ra quyết định của con người."},{"key":"C","text":"Chỉ phục vụ thiết kế giao diện đồ họa tĩnh."},{"key":"D","text":"Thu thập và công khai dữ liệu riêng tư cá nhân."}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"A"}'::jsonb, $EXP$Khoa học dữ liệu khai phá quy luật, trực quan hóa và hỗ trợ con người đưa ra quyết định tối ưu hơn.$EXP$);

    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_12f_cs, v_lesson_id, 'true_false_group', 'hieu', 'cs',
      $QMD$Xét các phát biểu về Khoa học dữ liệu và vai trò của máy tính:$QMD$,
      '[{"key":"a","text":"Khoa học dữ liệu kết hợp Toán – Thống kê, Khoa học máy tính và tri thức lĩnh vực chuyên ngành."},{"key":"b","text":"Bộ xử lí GPU/TPU và thuật toán song song giúp giảm mạnh thời gian xử lí dữ liệu lớn."},{"key":"c","text":"Công cụ PivotTable trong Excel dùng để tổng hợp và phân tích bảng dữ liệu nhanh chóng."},{"key":"d","text":"Trực quan hóa dữ liệu là quá trình mã hóa mật khẩu người dùng thành dãy nhị phân."}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"a":true,"b":true,"c":true,"d":false}'::jsonb, $EXP$- **a, b, c) Đúng.**
- **d) Sai:** Trực quan hóa dữ liệu là biểu diễn dữ liệu qua biểu đồ, đồ thị, hình ảnh để dễ quan sát quy luật.$EXP$);

  END IF;

  -- [12-F-CS] Bài 3 (CS). Kĩ thuật mô phỏng và Phần mềm mô phỏng
  INSERT INTO public.lessons (topic_id, title, slug, summary, content_md, estimated_minutes, xp_reward, order_index, is_published, is_key_lesson)
  VALUES (
    v_12f_cs,
    'Bài 3 (CS). Kĩ thuật mô phỏng và Phần mềm mô phỏng',
    'bai-3-cs-ki-thuat-mo-phong',
    'Khối kiến thức về lợi ích kĩ thuật mô phỏng trong đời sống và bảng tổng hợp các phần mềm mô phỏng điển hình (PhET, Cisco Packet Tracer, Flight Simulator).',
    $MD$## 🎯 Mục tiêu bài học
- Giải thích được **kĩ thuật mô phỏng** và 4 lợi ích cốt lõi khi giải quyết vấn đề thực tế.
- Nêu đúng tên và lĩnh vực ứng dụng của các **phần mềm mô phỏng** quen thuộc.

## 🗺️ Khối 1: Khi nào cần dùng Kĩ thuật mô phỏng?
```text
  Vấn đề thực tế:  Nguy hiểm (phẫu thuật, bay) │ Tốn kém (thử va chạm xe) │ Quá chậm/nhanh (thiên văn, phản ứng)
                                               ▼
  MÔ PHỎNG SỐ:     ✅ An toàn tuyệt đối  ·  ✅ Tiết kiệm chi phí  ·  ✅ Lặp lại vô hạn  ·  ✅ Tùy chỉnh tham số ngay
```

## 📊 Khối 2: Bảng phần mềm mô phỏng tiêu biểu
| Phần mềm / Hệ thống mô phỏng | Lĩnh vực ứng dụng | Lợi ích cụ thể |
| :--- | :--- | :--- |
| **PhET Interactive Simulations** | Giáo dục (Vật lí, Hóa, Sinh, Toán) | Thí nghiệm mạch điện, phản ứng hóa học, quang học an toàn ngay trên trình duyệt |
| **Cisco Packet Tracer** | Mạng máy tính | Thiết kế, cấu hình Router/Switch, quan sát đường đi gói tin không cần mua thiết bị thật |
| **Flight Simulator** | Hàng không | Đào tạo phi công xử lí thời tiết xấu, sự cố động cơ an toàn |
| **Mô phỏng va chạm / Y khoa / Thời tiết** | Công nghiệp, Y tế, Khí tượng | Kiểm tra độ an toàn ô tô, tập phẫu thuật, dự báo đường đi bão |

## 💡 Ví dụ minh họa
- **Ví dụ trong học tập THPT:**
  - Học Vật lí về mạch điện xoay chiều mà sợ chập cháy dụng cụ → Mở **PhET**, lắp bóng đèn, điện trở, pin ảo và tăng giảm hiệu điện thế ngay trên màn hình.
  - Học Tin học về mạng LAN 10 máy + 1 Router → Mở **Cisco Packet Tracer**, kéo thả thiết bị, gán IP `192.168.1.x` và gửi gói tin `ping` kiểm tra thông mạng.

## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Cho rằng mô phỏng luôn thay thế hoàn toàn thực nghiệm thật 100%:** Mô phỏng dựa trên mô hình toán học gần đúng — giúp tối ưu và giảm rủi ro trước khi kiểm chứng ngoài thực tế.

## ⚡ Ghi nhớ trong 30 giây
1. **4 lợi ích vàng của mô phỏng:** An toàn – Tiết kiệm – Lặp lại dễ dàng – Quan sát hiện tượng không thể thấy bằng mắt thường.
2. **PhET** = Thí nghiệm khoa học · **Cisco Packet Tracer** = Mạng máy tính.$MD$,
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
      v_12f_cs, v_lesson_id, 'mcq', 'biet', 'cs',
      $QMD$Phần mềm mô phỏng **PhET Interactive Simulations** được sử dụng phổ biến trong lĩnh vực nào?$QMD$,
      '[{"key":"A","text":"Mô phỏng thí nghiệm giáo dục các môn Vật lí, Hóa học, Sinh học, Toán học."},{"key":"B","text":"Mô phỏng cấu hình bộ định tuyến Cisco."},{"key":"C","text":"Quản lí kế toán kho hàng."},{"key":"D","text":"Chỉnh sửa ảnh nghệ thuật."}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"A"}'::jsonb, $EXP$PhET chuyên cung cấp các mô phỏng thí nghiệm tương tác cho học sinh và giáo viên môn khoa học tự nhiên.$EXP$);

    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_12f_cs, v_lesson_id, 'mcq', 'biet', 'cs',
      $QMD$Phần mềm **Cisco Packet Tracer** hỗ trợ học sinh mô phỏng hoạt động của hệ thống nào?$QMD$,
      '[{"key":"A","text":"Hệ thống mạng máy tính (Router, Switch, PC, gói tin)."},{"key":"B","text":"Hệ mặt trời và chuyển động hành tinh."},{"key":"C","text":"Cấu trúc phân tử DNA."},{"key":"D","text":"Buồng lái máy bay thương mại."}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"A"}'::jsonb, $EXP$Cisco Packet Tracer là công cụ mô phỏng thiết kế và kiểm thử mạng máy tính rất phổ biến.$EXP$);

    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_12f_cs, v_lesson_id, 'true_false_group', 'hieu', 'cs',
      $QMD$Xét các phát biểu về lợi ích của kĩ thuật mô phỏng:$QMD$,
      '[{"key":"a","text":"Mô phỏng giúp thực hiện các thí nghiệm nguy hiểm hoặc tốn kém một cách an toàn và ít chi phí."},{"key":"b","text":"Người dùng có thể thay đổi các tham số đầu vào và lặp lại thí nghiệm mô phỏng nhiều lần."},{"key":"c","text":"Kĩ thuật mô phỏng chỉ dùng cho giải trí, không áp dụng được trong y tế hay hàng không."},{"key":"d","text":"Mô phỏng thời tiết giúp dự báo đường đi của bão để chủ động phòng tránh thiên tai."}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"a":true,"b":true,"c":false,"d":true}'::jsonb, $EXP$- **a, b, d) Đúng.**
- **c) Sai:** Mô phỏng được ứng dụng sâu rộng trong y tế (mô phỏng phẫu thuật), hàng không (mô phỏng bay), kỹ thuật và giáo dục.$EXP$);

  END IF;

  -- [11-F] Bài 1. CSDL quan hệ, Khóa chính, Khóa ngoài và Toàn vẹn tham chiếu
  INSERT INTO public.lessons (topic_id, title, slug, summary, content_md, estimated_minutes, xp_reward, order_index, is_published, is_key_lesson)
  VALUES (
    v_11f,
    'Bài 1. CSDL quan hệ, Khóa chính, Khóa ngoài và Toàn vẹn tham chiếu',
    'bai-1-csdl-quan-he-khoa-va-sql-co-ban',
    'Infographic sơ đồ ERD 1–N, bảng khái niệm cốt lõi (Bảng, Bản ghi, Trường, Khóa chính, Khóa ngoài) và nguyên tắc toàn vẹn dữ liệu.',
    $MD$## 🎯 Mục tiêu bài học
- Phân biệt rõ **Bảng (Quan hệ)**, **Hàng (Bản ghi / Bộ)**, **Cột (Trường / Thuộc tính)**.
- Xác định đúng **Khóa chính (Primary Key)**, **Khóa ngoài (Foreign Key)** và **Toàn vẹn tham chiếu**.

## 🗺️ Infographic Sơ đồ quan hệ ERD (1 : N) & Luồng xử lí SQL
![Infographic Sơ đồ quan hệ khóa chính – khóa ngoài và thứ tự thực thi câu lệnh SQL](/infographics/infographic-sql-erd.jpg)

## 📊 Bảng thuật ngữ CSDL quan hệ hay hỏi trong đề thi
| Thuật ngữ | Tên gọi khác | Đặc điểm cốt lõi |
| :--- | :--- | :--- |
| **Bảng (Table)** | Quan hệ (Relation) | Lưu dữ liệu về 1 loại đối tượng (vd: `HOCSINH`, `DIEM`) |
| **Hàng (Row)** | **Bản ghi (Record) / Bộ** | Thông tin đầy đủ của **1 cá thể** (1 học sinh) |
| **Cột (Column)** | **Trường (Field) / Thuộc tính** | Lưu 1 đặc trưng cùng kiểu dữ liệu (vd: `HoTen`, `NgaySinh`) |
| **Khóa chính (PK)** | Primary Key | **Duy nhất** (không trùng) và **khác rỗng (`NOT NULL`)** — nhận diện duy nhất mỗi bản ghi |
| **Khóa ngoài (FK)** | Foreign Key | Cột ở bảng con **tham chiếu tới Khóa chính** của bảng cha để tạo liên kết |

## 💡 Ví dụ minh họa
- **CSDL quản lí điểm gồm 2 bảng:**
  - `HOCSINH(MaHS [PK], HoTen, Lop)` — 1 học sinh có mã `HS01` duy nhất.
  - `DIEM(Id [PK], MaHS [FK], MonHoc, DiemSo)` — cột `MaHS` là khóa ngoài tham chiếu `HOCSINH.MaHS`.
  - **Toàn vẹn tham chiếu:** Nếu bảng `HOCSINH` chưa có mã `HS99`, hệ QTCSDL sẽ **từ chối** thêm điểm cho `HS99` vào bảng `DIEM`.

## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Nhầm Hàng là Thuộc tính:** Sai! **Hàng = Bản ghi (Bộ)**; **Cột = Trường (Thuộc tính)**.
- **⚠️ Chọn `HoTen` làm khóa chính:** Sai! Hai học sinh có thể trùng tên → phải chọn mã định danh duy nhất như `MaHS` hoặc `CCCD`.
- **⚠️ Toàn vẹn tham chiếu:** Không được nhập giá trị khóa ngoài ở bảng con nếu giá trị đó **chưa tồn tại** ở khóa chính bảng cha.

## ⚡ Ghi nhớ trong 30 giây
1. **Hàng = Bản ghi** · **Cột = Trường/Thuộc tính**.
2. **Khóa chính (PK)** = Không trùng + Không `NULL` · **Khóa ngoài (FK)** = Cầu nối liên kết giữa 2 bảng.
3. Mỗi bảng có **tối đa 1 khóa chính** (có thể gồm 1 hoặc nhiều cột ghép lại — khóa ghép), nhưng có thể có **nhiều khóa ngoài**.$MD$,
    12, 25, 1, true, true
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

  -- [11-F] Bài 2. Ngôn ngữ truy vấn SQL: SELECT, WHERE, JOIN và ORDER BY
  INSERT INTO public.lessons (topic_id, title, slug, summary, content_md, estimated_minutes, xp_reward, order_index, is_published, is_key_lesson)
  VALUES (
    v_11f,
    'Bài 2. Ngôn ngữ truy vấn SQL: SELECT, WHERE, JOIN và ORDER BY',
    'bai-2-ngon-ngu-truy-van-sql-co-ban',
    'Sơ đồ thứ tự thực thi 6 bước của SQL, cú pháp mẫu JOIN nhiều bảng và bảng toán tử điều kiện WHERE thường gặp trong đề thi.',
    $MD$## 🎯 Mục tiêu bài học
- Viết và đọc hiểu câu lệnh `SELECT ... FROM ... INNER JOIN ... WHERE ... ORDER BY`.
- Nắm đúng **thứ tự thực thi logic** của truy vấn SQL và điều kiện kết nối bảng qua khóa.

## 🗺️ Sơ đồ thứ tự thực thi SQL
```text
  CÚ PHÁP VIẾT:     SELECT  ──►  FROM / JOIN  ──►  WHERE  ──►  ORDER BY
  THỨ TỰ MÁY CHẠY:  [1] FROM & JOIN (ghép bảng) → [2] WHERE (lọc dòng) → [3] SELECT (chọn cột) → [4] ORDER BY (sắp xếp)
```

## 💻 Mã nguồn SQL chuẩn hay xuất hiện trong đề THPT
```sql
-- Lấy Họ tên, Lớp và Điểm Tin >= 8.0, sắp xếp điểm giảm dần
SELECT hs.HoTen, hs.Lop, d.Diem
FROM HOCSINH AS hs
INNER JOIN DIEM AS d ON hs.MaHS = d.MaHS   -- Nối bảng qua Khóa chính = Khóa ngoài
WHERE d.Diem >= 8.0 AND hs.Lop = '12A1'    -- Lọc điều kiện (chuỗi đặt trong nháy đơn '...')
ORDER BY d.Diem DESC;                      -- ASC: tăng dần (mặc định) | DESC: giảm dần
```

## 📊 Bảng tra nhanh các từ khóa SQL cốt lõi
| Từ khóa | Tác dụng | Lưu ý hay bị gài bẫy |
| :--- | :--- | :--- |
| `SELECT DISTINCT` | Loại bỏ các dòng kết quả trùng lặp | `SELECT *` lấy tất cả các cột |
| `INNER JOIN ... ON` | Ghép 2 bảng dựa trên cặp khóa khớp nhau | **Bắt buộc có `ON`** (thiếu `ON` là sai cú pháp/tích Đề-các) |
| `WHERE` | Lọc từng bản ghi thỏa điều kiện | Dùng `=`, `<>`, `AND`, `OR`, `BETWEEN`, `LIKE 'Ng%'` |
| `ORDER BY` | Sắp xếp kết quả trả về | `ASC` = tăng dần (mặc định) · `DESC` = giảm dần |

## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ `INNER JOIN` thiếu điều kiện `ON`:** Rất hay gặp trong câu Đúng/Sai! Ví dụ `FROM hocsinh INNER JOIN diem WHERE ...` thiếu `ON hocsinh.MaHS = diem.MaHS` là **SAI**.
- **⚠️ Muốn lấy dữ liệu từ 3 bảng liên kết dây chuyền** (vd `HOCSINH` → `LOP` → `GIAOVIEN`) thì phải **`JOIN` qua bảng trung gian `LOP`** chứ không nối thẳng `HOCSINH` với `GIAOVIEN` khi không có khóa chung.

## ⚡ Ghi nhớ trong 30 giây
1. Ghép bảng luôn viết: `FROM BangA INNER JOIN BangB ON BangA.Khoa = BangB.Khoa`.
2. Chuỗi văn bản trong SQL đặt trong **nháy đơn `'12A1'`**; kí tự đại diện `%` dùng với **`LIKE`**.
3. **`ASC`** = Tăng dần · **`DESC`** = Giảm dần.$MD$,
    15, 30, 2, true, true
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
      $QMD$Trong câu lệnh `SELECT` của SQL, mệnh đề nào dùng để **sắp xếp** kết quả truy vấn theo thứ tự tăng dần hoặc giảm dần?$QMD$,
      '[{"key":"A","text":"ORDER BY"},{"key":"B","text":"WHERE"},{"key":"C","text":"INNER JOIN"},{"key":"D","text":"FROM"}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"A"}'::jsonb, $EXP$`ORDER BY cot ASC` sắp xếp tăng dần; `ORDER BY cot DESC` sắp xếp giảm dần.$EXP$);

    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_11f, v_lesson_id, 'mcq', 'hieu', 'common',
      $QMD$Câu lệnh SQL nào dưới đây lấy danh sách `HoTen`, `Diem` của các học sinh có `Diem >= 8` từ 2 bảng `HOCSINH(MaHS, HoTen)` và `DIEM(MaHS, Diem)` một cách **đúng cú pháp**?$QMD$,
      '[{"key":"A","text":"SELECT HOCSINH.HoTen, DIEM.Diem FROM HOCSINH INNER JOIN DIEM ON HOCSINH.MaHS = DIEM.MaHS WHERE DIEM.Diem >= 8;"},{"key":"B","text":"SELECT HoTen, Diem FROM HOCSINH INNER JOIN DIEM WHERE Diem >= 8;"},{"key":"C","text":"SELECT HoTen, Diem WHERE Diem >= 8 FROM HOCSINH, DIEM;"},{"key":"D","text":"FROM HOCSINH SELECT HoTen WHERE Diem >= 8;"}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"A"}'::jsonb, $EXP$`INNER JOIN` bắt buộc có mệnh đề `ON` để chỉ rõ trường khóa kết nối giữa 2 bảng (`HOCSINH.MaHS = DIEM.MaHS`).$EXP$);

    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_11f, v_lesson_id, 'true_false_group', 'hieu', 'common',
      $QMD$Cho câu lệnh SQL:
```sql
SELECT HoTen, Diem FROM HOCSINH WHERE Lop = '12A1' ORDER BY Diem DESC;
```$QMD$,
      '[{"key":"a","text":"Kết quả chỉ hiển thị 2 cột là HoTen và Diem."},{"key":"b","text":"Chỉ những học sinh thuộc lớp 12A1 mới xuất hiện trong kết quả."},{"key":"c","text":"Danh sách kết quả được sắp xếp theo điểm tăng dần từ thấp đến cao."},{"key":"d","text":"Nếu muốn lấy tất cả các cột của bảng HOCSINH, có thể thay HoTen, Diem bằng dấu *."}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"a":true,"b":true,"c":false,"d":true}'::jsonb, $EXP$- **a, b, d) Đúng.**
- **c) Sai:** `DESC` là sắp xếp **giảm dần** (cao xuống thấp); tăng dần là `ASC`.$EXP$);

  END IF;

  -- [11-F] Bài 3. Hệ QTCSDL (DDL/DML/DCL), Kiến trúc tập trung – phân tán & Bảo mật
  INSERT INTO public.lessons (topic_id, title, slug, summary, content_md, estimated_minutes, xp_reward, order_index, is_published, is_key_lesson)
  VALUES (
    v_11f,
    'Bài 3. Hệ QTCSDL (DDL/DML/DCL), Kiến trúc tập trung – phân tán & Bảo mật',
    'bai-2-he-qtcsdl-kien-truc-va-bao-mat-csdl',
    'Bảng phân loại 3 nhóm lệnh SQL (DDL – DML – DCL), so sánh CSDL tập trung vs phân tán và 4 biện pháp bảo mật CSDL.',
    $MD$## 🎯 Mục tiêu bài học
- Phân loại đúng 3 nhóm ngôn ngữ của SQL: **DDL, DML, DCL**.
- Phân biệt rõ kiến trúc **CSDL tập trung** và **CSDL phân tán**.
- Nêu được các biện pháp cốt lõi **bảo mật và sao lưu** hệ CSDL.

## 📊 Khối 1: 3 nhóm lệnh của ngôn ngữ SQL
| Nhóm lệnh | Tên đầy đủ | Lệnh tiêu biểu | Tác dụng |
| :--- | :--- | :--- | :--- |
| **DDL** *(Định nghĩa)* | Data Definition Language | `CREATE`, `ALTER`, `DROP` | Tạo mới, sửa cấu trúc, xóa **bảng / CSDL** |
| **DML** *(Thao tác)* | Data Manipulation Language | `SELECT`, `INSERT`, `UPDATE`, `DELETE` | Truy vấn, thêm, sửa, xóa **dữ liệu (bản ghi)** |
| **DCL** *(Kiểm soát)* | Data Control Language | `GRANT`, `REVOKE` | Cấp quyền và thu hồi quyền truy cập |

## 📊 Khối 2: Kiến trúc Tập trung vs Phân tán
| Tiêu chí | CSDL Tập trung (Centralized) | CSDL Phân tán (Distributed) |
| :--- | :--- | :--- |
| **Nơi lưu trữ** | Toàn bộ dữ liệu nằm trên **1 máy tính / 1 máy chủ** duy nhất | Dữ liệu chia nhỏ/nhân bản trên **nhiều trạm** nối mạng |
| **Ưu điểm** | Dễ quản trị, dễ đảm bảo nhất quán | Tốc độ truy cập địa phương nhanh, **chịu lỗi cao**, dễ mở rộng |
| **Ví dụ** | CSDL quản lí điểm tại 1 trường THPT | Hệ thống ngân hàng đa chi nhánh, thương mại điện tử toàn quốc |

## 🔒 Khối 3: 4 biện pháp bảo mật CSDL bắt buộc nhớ
1. **Xác thực người dùng:** Tên đăng nhập, mật khẩu mạnh, xác thực đa yếu tố.
2. **Phân quyền theo vai trò (Đặc quyền tối thiểu):** Học sinh chỉ xem điểm của mình; chỉ giáo viên/quản trị mới được nhập/sửa.
3. **Mã hóa dữ liệu & Ghi nhật kí (Log):** Bảo vệ mật khẩu, lưu vết truy cập để kiểm tra khi có sự cố.
4. **Sao lưu định kì (Backup):** Phục hồi dữ liệu khi hỏng ổ cứng hoặc bị mã độc tấn công.

## 💡 Ví dụ minh họa
- **Nhận diện nhanh 3 nhóm lệnh SQL:**
  - `CREATE TABLE LOP (...)` → **DDL** (tạo cấu trúc bảng).
  - `INSERT INTO LOP VALUES ('12A1', 42)` → **DML** (thêm dữ liệu).
  - `GRANT SELECT ON DIEM TO hs_role` → **DCL** (phân quyền chỉ xem cho học sinh).

## ⚡ Ghi nhớ trong 30 giây
1. **DDL** (`CREATE/ALTER/DROP`) = Cấu trúc · **DML** (`SELECT/INSERT/UPDATE/DELETE`) = Dữ liệu · **DCL** (`GRANT/REVOKE`) = Phân quyền.
2. Lưu trên 1 máy = **Tập trung** · Lưu trên nhiều máy nối mạng = **Phân tán**.$MD$,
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

  -- [11-F-ICT] Bài 1 (ICT). Thực hành tạo bảng, thiết lập Khóa, Liên kết và Cập nhật CSDL
  INSERT INTO public.lessons (topic_id, title, slug, summary, content_md, estimated_minutes, xp_reward, order_index, is_published, is_key_lesson)
  VALUES (
    v_11f_ict,
    'Bài 1 (ICT). Thực hành tạo bảng, thiết lập Khóa, Liên kết và Cập nhật CSDL',
    'bai-1-ict-thiet-ke-va-khai-thac-csdl-quan-li',
    'Quy trình thực hành tạo lập CSDL quản lí trên HeidiSQL/MySQL, chọn kiểu dữ liệu, thiết lập khóa chính/ngoài và thêm–sửa–xóa dữ liệu an toàn.',
    $MD$## 🎯 Mục tiêu bài học
- Tạo được bảng, chọn đúng **kiểu dữ liệu**, chỉ định **khóa chính (`PRIMARY KEY`)** và **khóa ngoài (`FOREIGN KEY`)**.
- Thực hiện chính xác thao tác **thêm (`INSERT`), sửa (`UPDATE`), xóa (`DELETE`)** và đảm bảo toàn vẹn tham chiếu.

## 🗺️ Sơ đồ quy trình tạo lập CSDL quản lí thực tế
```text
  [1. Tạo CSDL] ─► [2. Tạo bảng cha trước] ─► [3. Tạo bảng con + FK] ─► [4. Nhập/Cập nhật dữ liệu]
  CREATE DATABASE  SACH(MaSach PK, ...)       MUONSACH(MaPhieu PK,      INSERT bảng cha trước,
                   BANDOC(MaBD PK, ...)         MaSach FK, MaBD FK)     rồi mới INSERT bảng con!
```

## 💻 Mã nguồn SQL tạo bảng & cập nhật mẫu
```sql
CREATE TABLE SACH (
  MaSach  VARCHAR(10) PRIMARY KEY,
  TenSach VARCHAR(150) NOT NULL,
  DonGia  INT CHECK (DonGia >= 0)
);

CREATE TABLE MUONSACH (
  MaPhieu  INT AUTO_INCREMENT PRIMARY KEY,
  MaSach   VARCHAR(10) NOT NULL,
  NgayMuon DATE NOT NULL,
  FOREIGN KEY (MaSach) REFERENCES SACH(MaSach)
);

-- Cập nhật giá sách có mã 'S01' (LUÔN PHẢI CÓ WHERE!)
UPDATE SACH SET DonGia = 45000 WHERE MaSach = 'S01';
```

## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Quên `WHERE` trong `UPDATE` / `DELETE`:** Sẽ sửa hoặc xóa **toàn bộ các dòng** trong bảng!
- **⚠️ Nhập sai kiểu dữ liệu:** Cột giá tiền, điểm số, số lượng phải dùng **kiểu số** (`INT`, `DECIMAL`) để tính tổng/so sánh; cột tên, số điện thoại (có số 0 đầu) dùng **kiểu xâu kí tự** (`VARCHAR`).

## ⚡ Ghi nhớ trong 30 giây
1. Luôn tạo và nhập dữ liệu **bảng cha (chứa PK)** trước, **bảng con (chứa FK)** sau.
2. `AUTO_INCREMENT` tự động tăng cho khóa chính số nguyên.
3. Không dùng kiểu số cho SĐT/CCCD vì dễ mất số `0` ở đầu.$MD$,
    12, 25, 1, true, true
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

  -- [11-F-ICT] Bài 2 (ICT). Truy vấn thống kê (GROUP BY, HAVING) và Khai thác CSDL
  INSERT INTO public.lessons (topic_id, title, slug, summary, content_md, estimated_minutes, xp_reward, order_index, is_published, is_key_lesson)
  VALUES (
    v_11f_ict,
    'Bài 2 (ICT). Truy vấn thống kê (GROUP BY, HAVING) và Khai thác CSDL',
    'bai-2-ict-truy-van-thong-ke-khai-thac-csdl',
    'Infographic đường ống SQL 6 bước, bảng hàm tổng hợp (COUNT, SUM, AVG, MAX, MIN) và phân biệt rõ WHERE vs HAVING.',
    $MD$## 🎯 Mục tiêu bài học
- Sử dụng thành thạo các hàm tổng hợp **`COUNT`, `SUM`, `AVG`, `MAX`, `MIN`** kết hợp **`GROUP BY`** và **`HAVING`**.
- Kết nối nhiều bảng (`INNER JOIN`) để kết xuất báo cáo thống kê thực tế.

## 🗺️ Infographic Thứ tự thực thi 6 bước của truy vấn tổng hợp
![Infographic Sơ đồ ERD và Thứ tự thực thi 6 bước của câu lệnh SQL](/infographics/infographic-sql-erd.jpg)

## 💻 Mã nguồn Truy vấn thống kê chuẩn
```sql
-- Thống kê số lượng sách đã mượn theo từng bạn đọc, chỉ lấy bạn mượn >= 3 quyển
SELECT bd.HoTen, COUNT(ms.MaPhieu) AS SoLuotMuon
FROM BANDOC AS bd
INNER JOIN MUONSACH AS ms ON bd.MaBD = ms.MaBD
WHERE ms.NgayMuon >= '2025-01-01'         -- Lọc từng phiếu mượn TRƯỚC khi gom nhóm
GROUP BY bd.MaBD, bd.HoTen                -- Gom nhóm theo từng bạn đọc
HAVING COUNT(ms.MaPhieu) >= 3             -- Lọc kết quả NHÓM SAU khi đếm
ORDER BY SoLuotMuon DESC;                 -- Sắp xếp giảm dần
```

## 📊 Bảng so sánh kinh điển: `WHERE` vs `HAVING`
| Tiêu chí | `WHERE` | `HAVING` |
| :--- | :--- | :--- |
| **Thời điểm chạy** | **Trước** `GROUP BY` | **Sau** `GROUP BY` |
| **Đối tượng lọc** | Lọc **từng bản ghi (dòng)** đơn lẻ | Lọc **từng nhóm** đã gom |
| **Dùng được `COUNT/SUM/AVG`?** | ❌ **KHÔNG** | ✅ **CÓ** |

## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Viết `WHERE SUM(ThanhTien) > 5000000`:** **SAI!** Mọi điều kiện chứa hàm tổng hợp (`COUNT`, `SUM`, `AVG`, `MAX`, `MIN`) bắt buộc phải đặt ở **`HAVING`**.

## ⚡ Ghi nhớ trong 30 giây
1. **5 hàm tổng hợp:** `COUNT` (đếm) · `SUM` (tổng) · `AVG` (trung bình) · `MAX` (lớn nhất) · `MIN` (nhỏ nhất).
2. **Thứ tự 6 bước:** `FROM/JOIN` → `WHERE` → `GROUP BY` → `HAVING` → `SELECT` → `ORDER BY`.$MD$,
    15, 30, 2, true, true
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
      $QMD$Trong SQL, hàm tổng hợp nào dùng để tính **giá trị trung bình** của một cột số?$QMD$,
      '[{"key":"A","text":"AVG()"},{"key":"B","text":"SUM()"},{"key":"C","text":"COUNT()"},{"key":"D","text":"MAX()"}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"A"}'::jsonb, $EXP$`AVG()` tính trung bình cộng; `SUM()` tính tổng; `COUNT()` đếm số bản ghi; `MAX()` tìm giá trị lớn nhất.$EXP$);

    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_11f_ict, v_lesson_id, 'mcq', 'hieu', 'ict',
      $QMD$Câu lệnh nào lọc ra các lớp có **sĩ số lớn hơn 40 học sinh** từ bảng `HOCSINH(MaHS, HoTen, Lop)`?$QMD$,
      '[{"key":"A","text":"SELECT Lop, COUNT(*) FROM HOCSINH GROUP BY Lop HAVING COUNT(*) > 40;"},{"key":"B","text":"SELECT Lop, COUNT(*) FROM HOCSINH WHERE COUNT(*) > 40 GROUP BY Lop;"},{"key":"C","text":"SELECT Lop, SUM(*) FROM HOCSINH GROUP BY Lop HAVING SUM(*) > 40;"},{"key":"D","text":"SELECT Lop FROM HOCSINH ORDER BY COUNT(*) > 40;"}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"A"}'::jsonb, $EXP$Gom nhóm theo `Lop` bằng `GROUP BY Lop` và lọc điều kiện trên hàm đếm `COUNT(*)` bằng mệnh đề `HAVING`.$EXP$);

    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_11f_ict, v_lesson_id, 'true_false_group', 'hieu', 'ict',
      $QMD$Xét các mệnh đề trong truy vấn thống kê SQL:$QMD$,
      '[{"key":"a","text":"Mệnh đề WHERE lọc từng bản ghi trước khi thực hiện gom nhóm GROUP BY."},{"key":"b","text":"Mệnh đề HAVING dùng để lọc điều kiện trên kết quả của các hàm tổng hợp như COUNT, SUM, AVG."},{"key":"c","text":"Có thể dùng hàm SUM(SoLuong) trực tiếp bên trong mệnh đề WHERE."},{"key":"d","text":"Thứ tự thực thi logic của SELECT diễn ra sau FROM, WHERE, GROUP BY và HAVING."}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"a":true,"b":true,"c":false,"d":true}'::jsonb, $EXP$- **a, b, d) Đúng.**
- **c) Sai:** Không dùng hàm tổng hợp trong `WHERE`, phải dùng `HAVING`.$EXP$);

  END IF;

  -- [11-F-CS] Bài 1 (CS). Tìm kiếm tuần tự, Tìm kiếm nhị phân & Độ phức tạp Big-O
  INSERT INTO public.lessons (topic_id, title, slug, summary, content_md, estimated_minutes, xp_reward, order_index, is_published, is_key_lesson)
  VALUES (
    v_11f_cs,
    'Bài 1 (CS). Tìm kiếm tuần tự, Tìm kiếm nhị phân & Độ phức tạp Big-O',
    'bai-1-cs-tim-kiem-nhi-phan-sap-xep-do-phuc-tap',
    'Infographic cơ chế chia đôi Tìm kiếm nhị phân O(log n) + Đồ thị tăng trưởng Big-O, mã nguồn Python chuẩn và quy tắc đánh giá độ phức tạp.',
    $MD$## 🎯 Mục tiêu bài học
- Phân biệt điều kiện và cơ chế hoạt động của **Tìm kiếm tuần tự** và **Tìm kiếm nhị phân**.
- Xác định nhanh **độ phức tạp thời gian Big-O** của các thuật toán và đoạn chương trình cơ bản.

## 🗺️ Infographic Tìm kiếm nhị phân & Đồ thị Big-O
![Infographic Cơ chế chia đôi Tìm kiếm nhị phân O(log n) và Đồ thị tăng trưởng độ phức tạp Big-O](/infographics/infographic-algorithms-bigo.jpg)

## 💻 Mã nguồn Tìm kiếm nhị phân (Python)
```python
def binary_search(a, x):
    left, right = 0, len(a) - 1
    while left <= right:
        mid = (left + right) // 2      # Chọn phần tử chính giữa
        if a[mid] == x:
            return mid                 # Tìm thấy tại chỉ số mid
        elif a[mid] < x:
            left = mid + 1             # Loại bỏ nửa bên trái
        else:
            right = mid - 1            # Loại bỏ nửa bên phải
    return -1                          # Không tìm thấy
```

## 📊 Bảng so sánh & Quy tắc tính nhanh Big-O
| Thuật toán / Cấu trúc | Điều kiện đầu vào | Độ phức tạp xấu nhất |
| :--- | :--- | :---: |
| **Tìm kiếm tuần tự** | Mảng bất kì (không cần sắp xếp) | `O(n)` |
| **Tìm kiếm nhị phân** | **Bắt buộc mảng đã sắp xếp** | `O(log n)` |
| 1 vòng lặp chạy `n` lần | — | `O(n)` |
| 2 vòng lặp lồng nhau chạy `n` lần | — | `O(n²)` |

**Thứ tự tăng trưởng (nhanh → chậm):** `O(1) < O(log n) < O(n) < O(n log n) < O(n²) < O(2ⁿ)`.

## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Quên điều kiện mảng đã sắp xếp:** Tìm kiếm nhị phân cho kết quả **sai** nếu mảng đầu vào chưa có thứ tự.
- **⚠️ Nhầm quy tắc cộng và nhân Big-O:** Hai vòng lặp **nối tiếp** nhau → `O(n) + O(n) = O(n)`; hai vòng lặp **lồng** nhau → `O(n) × O(n) = O(n²)`.

## ⚡ Ghi nhớ trong 30 giây
1. Tìm kiếm nhị phân: **Mảng đã sắp xếp** + chia đôi liên tục → **`O(log n)`**.
2. Nối tiếp lấy **max**, lồng nhau lấy **tích**, bỏ **hằng số nhân**.$MD$,
    15, 30, 1, true, true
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

  -- [11-F-CS] Bài 2 (CS). Các thuật toán Sắp xếp (Chọn, Chèn, Nổi bọt) & Đệ quy
  INSERT INTO public.lessons (topic_id, title, slug, summary, content_md, estimated_minutes, xp_reward, order_index, is_published, is_key_lesson)
  VALUES (
    v_11f_cs,
    'Bài 2 (CS). Các thuật toán Sắp xếp (Chọn, Chèn, Nổi bọt) & Đệ quy',
    'bai-2-cs-cac-thuat-toan-sap-xep-va-de-quy',
    'Bảng so sánh ý tưởng, từng bước chạy và độ phức tạp của 3 thuật toán sắp xếp kinh điển cùng cấu trúc 2 phần của hàm đệ quy.',
    $MD$## 🎯 Mục tiêu bài học
- Mô phỏng được từng bước chạy của **Sắp xếp chọn (Selection)**, **Sắp xếp chèn (Insertion)** và **Sắp xếp nổi bọt (Bubble)**.
- Viết và lần vết được một **hàm đệ quy** có điều kiện dừng.

## 📊 Bảng so sánh 3 thuật toán Sắp xếp cơ bản
| Thuật toán | Ý tưởng cốt lõi (1 dòng dễ nhớ) | Tốt nhất | Xấu nhất |
| :--- | :--- | :---: | :---: |
| **Sắp xếp Chọn (Selection)** | Mỗi bước tìm phần tử **nhỏ nhất** đoạn chưa xếp, đổi chỗ lên đầu | `O(n²)` | `O(n²)` |
| **Sắp xếp Chèn (Insertion)** | Lấy `a[i]` **chèn vào đúng vị trí** trong dãy con `a[0..i-1]` đã xếp | **`O(n)`** *(đã tăng dần)* | `O(n²)` *(giảm dần)* |
| **Sắp xếp Nổi bọt (Bubble)** | So sánh **cặp kề nhau** `a[j]` và `a[j+1]`, sai thứ tự thì hoán đổi để số lớn "nổi" về cuối | `O(n)` *(có cờ dừng)* | `O(n²)` |

## 💻 Mã nguồn mẫu: Sắp xếp Chèn & Đệ quy
```python
# 1. Sắp xếp Chèn (Insertion Sort) tăng dần
def insertion_sort(a):
    for i in range(1, len(a)):
        x = a[i]
        j = i - 1
        while j >= 0 and a[j] > x:     # Dịch các phần tử > x sang phải
            a[j + 1] = a[j]
            j -= 1
        a[j + 1] = x                   # Chèn x vào đúng vị trí

# 2. Hàm Đệ quy tính giai thừa n!
def giaithua(n):
    if n <= 1:                         # (1) Điều kiện dừng (Base case) — BẮT BUỘC
        return 1
    return n * giaithua(n - 1)         # (2) Lời gọi đệ quy thu nhỏ bài toán
```

## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Hàm đệ quy thiếu điều kiện dừng:** Gây lặp vô hạn dẫn tới lỗi tràn ngăn xếp (`RecursionError`).
- **⚠️ Nhầm kết quả sau `k` bước:**
  - **Selection Sort** sau `k` bước → `k` phần tử **nhỏ nhất toàn mảng** ở đầu mảng.
  - **Bubble Sort** sau `k` bước → `k` phần tử **lớn nhất toàn mảng** ở cuối mảng.
  - **Insertion Sort** sau `k` bước → đoạn đầu `a[0..k]` được sắp xếp tương đối với nhau.

## ⚡ Ghi nhớ trong 30 giây
1. **Chọn** = tìm min đưa lên đầu · **Chèn** = chèn vào dãy đã xếp · **Nổi bọt** = đổi chỗ cặp kề nhau.
2. **Insertion Sort** chạy nhanh nhất `O(n)` khi mảng **đã tăng dần** và chậm nhất `O(n²)` khi mảng **giảm dần**.
3. Đệ quy luôn gồm 2 phần: **Điều kiện dừng** + **Bước gọi lại chính nó tiến về điểm dừng**.$MD$,
    15, 30, 2, true, true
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
      v_11f_cs, v_lesson_id, 'mcq', 'biet', 'cs',
      $QMD$Thuật toán **Sắp xếp chèn (Insertion Sort)** đạt độ phức tạp tốt nhất `O(n)` trong trường hợp nào?$QMD$,
      '[{"key":"A","text":"Mảng đầu vào đã được sắp xếp tăng dần sẵn."},{"key":"B","text":"Mảng đầu vào đang sắp xếp giảm dần."},{"key":"C","text":"Mảng đầu vào ngẫu nhiên hoàn toàn."},{"key":"D","text":"Mảng chỉ gồm các số âm."}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"A"}'::jsonb, $EXP$Khi mảng đã tăng dần sẵn, vòng lặp `while` dừng ngay sau 1 phép so sánh ở mỗi bước → tổng `O(n)`.$EXP$);

    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_11f_cs, v_lesson_id, 'mcq', 'hieu', 'cs',
      $QMD$Cho mảng `a = [5, 2, 8, 1, 4]`. Sau **2 bước lặp đầu tiên** của thuật toán **Sắp xếp chọn (Selection Sort)** tăng dần, 2 phần tử đầu mảng là:$QMD$,
      '[{"key":"A","text":"1, 2"},{"key":"B","text":"2, 5"},{"key":"C","text":"1, 4"},{"key":"D","text":"4, 8"}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"A"}'::jsonb, $EXP$Bước 1 đưa phần tử nhỏ nhất (1) lên đầu → `[1, 2, 8, 5, 4]`. Bước 2 chọn min đoạn còn lại (2) giữ nguyên vị trí 1 → 2 phần tử đầu là `1, 2`.$EXP$);

    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_11f_cs, v_lesson_id, 'true_false_group', 'hieu', 'cs',
      $QMD$Xét các phát biểu về thuật toán sắp xếp và đệ quy:$QMD$,
      '[{"key":"a","text":"Thuật toán Sắp xếp nổi bọt so sánh từng cặp phần tử kề nhau và hoán đổi nếu sai thứ tự."},{"key":"b","text":"Độ phức tạp thời gian trường hợp xấu nhất của Sắp xếp chọn, Sắp xếp chèn và Sắp xếp nổi bọt đều là O(n²)."},{"key":"c","text":"Một hàm đệ quy không cần điều kiện dừng vẫn luôn tự kết thúc sau 10 bước."},{"key":"d","text":"Sau bước lặp thứ nhất của Sắp xếp nổi bọt tăng dần, phần tử lớn nhất toàn mảng nằm ở vị trí cuối cùng."}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"a":true,"b":true,"c":false,"d":true}'::jsonb, $EXP$- **a, b, d) Đúng.**
- **c) Sai:** Thiếu điều kiện dừng sẽ gây đệ quy vô hạn (tràn ngăn xếp).$EXP$);

  END IF;

  -- [11-F-CS] Bài 3 (CS). Thiết kế mô-đun, Mảng 2 chiều, Danh sách liên kết & Kiểm thử
  INSERT INTO public.lessons (topic_id, title, slug, summary, content_md, estimated_minutes, xp_reward, order_index, is_published, is_key_lesson)
  VALUES (
    v_11f_cs,
    'Bài 3 (CS). Thiết kế mô-đun, Mảng 2 chiều, Danh sách liên kết & Kiểm thử',
    'bai-2-cs-thiet-ke-mo-dun-mang-2-chieu-kiem-thu',
    'Khối kiến thức về làm mịn dần, thiết kế mô-đun, cấu trúc dữ liệu (Mảng 2D, Linked List, Stack, Queue) và nguyên tắc kiểm thử chương trình.',
    $MD$## 🎯 Mục tiêu bài học
- Nắm kĩ thuật **Thiết kế từ trên xuống (Làm mịn dần)** và lợi ích của **Thiết kế mô-đun / Thư viện chương trình**.
- Phân biệt **Mảng 2 chiều**, **Danh sách liên kết**, **Ngăn xếp (Stack – LIFO)** và **Hàng đợi (Queue – FIFO)**.
- Biết vai trò và cách thiết kế **bộ dữ liệu kiểm thử (Test-suite)**.

## 📊 Khối 1: Bảng so sánh 4 Cấu trúc dữ liệu cốt lõi
| Cấu trúc dữ liệu | Nguyên tắc / Cách tổ chức | Truy cập `i` | Thêm / Xóa |
| :--- | :--- | :---: | :---: |
| **Mảng 1 chiều & 2 chiều** | Các ô nhớ liên tiếp, truy cập trực tiếp `a[i]` hoặc `a[hang][cot]` | **`O(1)`** | Chậm `O(n)` ở giữa |
| **Danh sách liên kết** | Mỗi nút chứa `(dữ liệu + con trỏ trỏ nút kế tiếp)` | Chậm `O(n)` | **Nhanh `O(1)`** tại con trỏ |
| **Ngăn xếp (Stack)** | **LIFO** — Vào sau, ra trước (giống chồng đĩa / nút Undo) | Đỉnh `O(1)` | Đỉnh `O(1)` |
| **Hàng đợi (Queue)** | **FIFO** — Vào trước, ra trước (giống hàng đợi in ấn) | Đầu `O(1)` | Đầu/Cuối `O(1)` |

## 💻 Khối 2: Mảng 2 chiều Python & Nguyên tắc Kiểm thử
```python
# Mảng 2 chiều (2 hàng × 3 cột)
a = [
    [1, 4, 7],   # hàng 0
    [2, 5, 8],   # hàng 1
]
print(a[1][2])   # In ra 8 (hàng 1, cột 2)
```

- **Làm mịn dần (Top-down):** Phân rã bài toán lớn thành các mô-đun con độc lập → nhiều người làm song song, dễ bảo trì & tái sử dụng.
- **Kiểm thử (Testing):** Giúp **phát hiện lỗi và tăng độ tin cậy**, nhưng **KHÔNG chứng minh tuyệt đối** chương trình đúng với mọi dữ liệu. Bộ test tốt phải phủ **trường hợp biên** (mảng rỗng `[]`, đầu mảng, cuối mảng, không tìm thấy).

## 💡 Ví dụ minh họa
- **Ví dụ thiết kế bộ test (Test-suite) cho hàm tìm `x` trong mảng tăng dần `a`:**
  - `TC1: a = [], x = 5` *(mảng rỗng — biên dưới)* → trả về `-1`.
  - `TC2: a = [2, 5, 9], x = 2` *(ở đầu mảng)* → trả về `0`.
  - `TC3: a = [2, 5, 9], x = 9` *(ở cuối mảng)* → trả về `2`.
  - `TC4: a = [2, 5, 9], x = 7` *(không tồn tại)* → trả về `-1`.

## ⚡ Ghi nhớ trong 30 giây
1. **Stack = LIFO** (Vào sau ra trước) · **Queue = FIFO** (Vào trước ra trước).
2. **Mảng** truy cập `O(1)`; **Danh sách liên kết** truy cập `O(n)` nhưng chèn/xóa linh hoạt.
3. **Kiểm thử** chỉ phát hiện lỗi — **không chứng minh tính đúng tuyệt đối**.$MD$,
    15, 30, 3, true, false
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

  -- [10-F] Bài 1. Biến, Kiểu dữ liệu, Toán tử và Cấu trúc rẽ nhánh trong Python
  INSERT INTO public.lessons (topic_id, title, slug, summary, content_md, estimated_minutes, xp_reward, order_index, is_published, is_key_lesson)
  VALUES (
    v_10f,
    'Bài 1. Biến, Kiểu dữ liệu, Toán tử và Cấu trúc rẽ nhánh trong Python',
    'bai-1-cau-truc-dieu-khien-list-ham-python',
    'Infographic nền tảng Python, bảng kiểu dữ liệu (int, float, str, bool), toán tử chia nguyên/chia dư và cấu trúc if – elif – else.',
    $MD$## 🎯 Mục tiêu bài học
- Nhận biết 4 kiểu dữ liệu cơ bản (**`int`, `float`, `str`, `bool`**) và chuyển đổi kiểu (`int()`, `float()`, `str()`).
- Phân biệt chuẩn các toán tử **`/`, `//`, `%`, `**`** và câu lệnh rẽ nhánh **`if – elif – else`**.

## 🗺️ Infographic Tổng hợp Lập trình Python cơ bản
![Infographic Tổng hợp cấu trúc điều khiển, vòng lặp range, chỉ số danh sách và hàm trong Python](/infographics/infographic-python-basics.jpg)

## 📊 Khối 1: Kiểu dữ liệu & Toán tử hay bị hỏi nhất
| Nhóm | Kí hiệu / Hàm | Ví dụ | Kết quả |
| :--- | :--- | :--- | :--- |
| **Kiểu dữ liệu** | `int`, `float`, `str`, `bool` | `type(5)`, `type(5.0)`, `type("5")` | `int`, `float`, `str` |
| **Chia thực** | `/` | `7 / 2` | `3.5` *(luôn trả về `float`)* |
| **Chia lấy nguyên** | `//` | `7 // 2` | `3` |
| **Chia lấy dư** | `%` | `7 % 2` | `1` *(kiểm tra chẵn: `n % 2 == 0`)* |
| **Lũy thừa** | `**` | `2 ** 3` | `8` |
| **Nhập / Xuất** | `input()`, `print()` | `x = int(input())` | `input()` **luôn trả về kiểu `str`** |

## 💻 Khối 2: Cấu trúc rẽ nhánh `if – elif – else`
```python
diem = float(input("Nhập điểm: "))
if diem >= 8.0:
    print("Giỏi")          # Khối lệnh thụt lề 4 dấu cách
elif diem >= 6.5:
    print("Khá")
else:
    print("Đạt / Cần cố gắng")
```

## 💡 Ví dụ minh họa
```python
a = 17
b = 5
print(a // b)   # 3  (phần nguyên)
print(a % b)    # 2  (phần dư)
print(a / b)    # 3.4 (chia thực → luôn kiểu float)
```

## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Quên ép kiểu sau `input()`:** `"12" + "34"` cho ra **`"1234"`** (nối xâu), muốn cộng số phải ép `int(input())`.
- **⚠️ Nhầm `=` (gán) với `==` (so sánh bằng):** Trong điều kiện `if` bắt buộc dùng `==`.

## ⚡ Ghi nhớ trong 30 giây
1. `input()` luôn trả về **`str`** · `/` luôn trả về **`float`**.
2. **`//`** = chia nguyên · **`%`** = chia dư · **`**`** = lũy thừa.
3. Python phân tách khối lệnh bằng **thụt lề (indentation)** sau dấu hai chấm **`:`**.$MD$,
    12, 25, 1, true, true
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

  -- [10-F] Bài 2. Vòng lặp (for / while), Xâu kí tự và Danh sách (list) trong Python
  INSERT INTO public.lessons (topic_id, title, slug, summary, content_md, estimated_minutes, xp_reward, order_index, is_published, is_key_lesson)
  VALUES (
    v_10f,
    'Bài 2. Vòng lặp (for / while), Xâu kí tự và Danh sách (list) trong Python',
    'bai-2-vong-lap-xau-va-danh-sach-python',
    'Khối quy tắc range(start, stop, step), chỉ số dương/âm của list & str, phép cắt lát slicing và các phương thức hay gặp.',
    $MD$## 🎯 Mục tiêu bài học
- Lần vết chính xác vòng lặp **`for i in range(...)`** và **`while`**.
- Thao tác thành thạo trên **Danh sách (`list`)** và **Xâu kí tự (`str`)**: chỉ số, `len()`, `append()`, `split()`, cắt lát `[:]`.

## 📊 Khối 1: Bảng tra nhanh `range()`, `list` và `str`
| Cú pháp | Ý nghĩa & Kết quả |
| :--- | :--- |
| `range(5)` | `0, 1, 2, 3, 4` *(5 số, **không gồm số 5**)* |
| `range(2, 10, 3)` | `2, 5, 8` *(từ `start=2`, bước `+3`, dừng trước `10`)* |
| `a = [10, 20, 30, 40]` | `a[0] = 10` (đầu) · `a[-1] = 40` (cuối) · `len(a) = 4` |
| `a[1:3]` *(cắt lát)* | `[20, 30]` *(từ chỉ số `1` đến `3-1 = 2`)* |
| `a.append(50)` | Thêm `50` vào **cuối** danh sách `a` |
| `s.split()` | Tách xâu thành danh sách các từ theo dấu cách |

## 💻 Khối 2: Mẫu vòng lặp & duyệt danh sách hay thi
```python
ds = [5, 8, 7, 10, 6]
dem = 0
for x in ds:               # Duyệt trực tiếp từng phần tử
    if x >= 8:
        dem += 1
print("Số điểm giỏi:", dem)  # Kết quả: 2 (gồm 8 và 10)

# Tách từng chữ số bằng while
n, tong = 1234, 0
while n > 0:
    tong += n % 10         # Lấy chữ số cuối
    n //= 10               # Bỏ chữ số cuối
print(tong)                # Kết quả: 10
```

## 💡 Ví dụ minh họa
```python
s = "TinHoc12"
print(len(s))     # 8
print(s[0:3])     # "Tin" (chỉ số 0, 1, 2)
a = [2, 4, 6, 8]
a.append(10)
print(a[-1])      # 10 (phần tử cuối cùng)
```

## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Nhầm `range(1, 5)` chạy tới 5:** Sai! `range(a, b)` dừng ở **`b - 1`** (chỉ gồm `1, 2, 3, 4`).
- **⚠️ Xâu `str` là bất biến (immutable):** Không thể gán `s[0] = 'A'` (báo lỗi `TypeError`), trong khi `list` thì sửa được `a[0] = 9`.
- **⚠️ Gán `b = a` với danh sách:** `a` và `b` trỏ chung 1 vùng nhớ; muốn sao chép độc lập dùng `b = a[:]`.

## ⚡ Ghi nhớ trong 30 giây
1. Chỉ số Python bắt đầu từ **`0`**; chỉ số cuối là **`-1`** hoặc **`len(a) - 1`**.
2. `range(a, b)` và cắt lát `a[i:j]` đều **không lấy cận phải**.
3. Biết trước số lần lặp dùng **`for`**; chưa biết trước dùng **`while`**.$MD$,
    15, 30, 2, true, true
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
      v_10f, v_lesson_id, 'mcq', 'biet', 'common',
      $QMD$Vòng lặp `for i in range(1, 6, 2):` sẽ cho biến `i` lần lượt nhận các giá trị nào?$QMD$,
      '[{"key":"A","text":"1, 3, 5"},{"key":"B","text":"1, 2, 3, 4, 5"},{"key":"C","text":"1, 3, 5, 6"},{"key":"D","text":"2, 4, 6"}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"A"}'::jsonb, $EXP$Bắt đầu từ `1`, bước nhảy `+2`, dừng trước `6` → nhận các giá trị `1, 3, 5`.$EXP$);

    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_10f, v_lesson_id, 'mcq', 'hieu', 'common',
      $QMD$Cho danh sách `a = [10, 20, 30, 40, 50]`. Kết quả của biểu thức `a[1:4]` là:$QMD$,
      '[{"key":"A","text":"[20, 30, 40]"},{"key":"B","text":"[10, 20, 30, 40]"},{"key":"C","text":"[20, 30, 40, 50]"},{"key":"D","text":"[10, 40]"}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"A"}'::jsonb, $EXP$Cắt lát `a[1:4]` lấy các phần tử ở chỉ số `1, 2, 3` (không lấy chỉ số `4`), tức `[20, 30, 40]`.$EXP$);

    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_10f, v_lesson_id, 'true_false_group', 'hieu', 'common',
      $QMD$Cho danh sách `a = [3, 6, 9]` và xâu `s = "THPT"` trong Python:$QMD$,
      '[{"key":"a","text":"Giá trị của a[-1] là 9 và len(s) là 4."},{"key":"b","text":"Sau lệnh a.append(12), danh sách a trở thành [3, 6, 9, 12]."},{"key":"c","text":"Lệnh s[0] = \"A\" sẽ đổi xâu s thành \"AHPT\" mà không báo lỗi."},{"key":"d","text":"Để sao chép danh sách a sang b độc lập nhau, có thể viết b = a[:]."}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"a":true,"b":true,"c":false,"d":true}'::jsonb, $EXP$- **a, b, d) Đúng.**
- **c) Sai:** Xâu kí tự (`str`) trong Python là bất biến (immutable), không thể gán trực tiếp phần tử `s[0]`.$EXP$);

  END IF;

  -- [10-F] Bài 3. Hàm (def), Tham số, Giá trị trả về và Phạm vi biến trong Python
  INSERT INTO public.lessons (topic_id, title, slug, summary, content_md, estimated_minutes, xp_reward, order_index, is_published, is_key_lesson)
  VALUES (
    v_10f,
    'Bài 3. Hàm (def), Tham số, Giá trị trả về và Phạm vi biến trong Python',
    'bai-3-ham-def-va-pham-vi-bien-python',
    'Cấu trúc hàm def, phân biệt tham số hình thức – đối số thực, return vs print và biến cục bộ vs biến toàn cục (global).',
    $MD$## 🎯 Mục tiêu bài học
- Khai báo và gọi đúng hàm bằng từ khóa **`def`**, phân biệt **tham số** với **đối số**.
- Phân biệt rõ hàm có **`return`** với lệnh **`print()`**, và **biến cục bộ** với **biến toàn cục**.

## 💻 Khối 1: Cấu trúc Hàm & Phạm vi biến trong Python
```python
x = 10                          # Biến TOÀN CỤC (global) — dùng được trong cả chương trình

def tinh_tong(a, b=5):          # a, b là tham số (b có giá trị mặc định là 5)
    kq = a + b                  # kq là biến CỤC BỘ (local) — chỉ tồn tại bên trong hàm
    return kq                   # Trả kết quả về nơi gọi và KẾT THÚC HÀM NGAY

print(tinh_tong(3, 4))          # Truyền đủ 2 đối số → 7
print(tinh_tong(3))             # Dùng b mặc định = 5 → 8
```

## 📊 Khối 2: Bảng đối chiếu hay ra đề
| Cặp khái niệm | Điểm khác biệt cốt lõi |
| :--- | :--- |
| **`return` vs `print()`** | `return` trả giá trị để gán vào biến/tính tiếp và **dừng hàm**; `print()` chỉ in ra màn hình (hàm không có `return` trả về `None`) |
| **Biến cục bộ vs Toàn cục** | Biến tạo **bên trong hàm** chỉ dùng được trong hàm; muốn **sửa** biến toàn cục bên trong hàm phải khai báo **`global ten_bien`** |
| **Tham số vs Đối số** | **Tham số** khai báo trong `def f(a, b)`; **Đối số** là giá trị truyền vào khi gọi `f(3, 4)` |

## 💡 Ví dụ minh họa
```python
def tinh_tb(a, b):
    return (a + b) / 2

tb = tinh_tb(8, 9)   # tb = 8.5 (nhận được giá trị nhờ return)
print("Điểm TB:", tb)
```

## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Gọi `kq = ham_chi_co_print()`:** Hàm chỉ có `print()` mà không có `return` sẽ trả về **`None`**.
- **⚠️ Gán `x = 20` trong hàm mà không khai báo `global x`:** Python tạo một **biến cục bộ mới** tên `x`, biến toàn cục `x` bên ngoài **không thay đổi**.

## ⚡ Ghi nhớ trong 30 giây
1. Khai báo hàm bằng **`def ten_ham(tham_so):`**, trả giá trị bằng **`return`**.
2. Hàm không có `return` trả về **`None`**.
3. Muốn thay đổi biến toàn cục bên trong hàm cần khai báo **`global`**.$MD$,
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
      v_10f, v_lesson_id, 'mcq', 'biet', 'common',
      $QMD$Trong Python, từ khóa nào dùng để khai báo một **hàm tự định nghĩa**?$QMD$,
      '[{"key":"A","text":"def"},{"key":"B","text":"func"},{"key":"C","text":"function"},{"key":"D","text":"define"}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"A"}'::jsonb, $EXP$Python sử dụng từ khóa `def` (viết tắt của define) để định nghĩa hàm.$EXP$);

    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_10f, v_lesson_id, 'mcq', 'hieu', 'common',
      $QMD$Cho đoạn chương trình Python:
```python
x = 5
def doi():
    x = 20
doi()
print(x)
```
Kết quả in ra màn hình là:$QMD$,
      '[{"key":"A","text":"5"},{"key":"B","text":"20"},{"key":"C","text":"25"},{"key":"D","text":"None"}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"answer":"A"}'::jsonb, $EXP$Bên trong `doi()` không khai báo `global x`, nên `x = 20` là biến cục bộ riêng; biến toàn cục `x` bên ngoài vẫn giữ nguyên giá trị `5`.$EXP$);

    INSERT INTO public.questions (topic_id, lesson_id, question_type, cognitive_level, track, content_md, options, is_lesson_check, is_published)
    VALUES (
      v_10f, v_lesson_id, 'true_false_group', 'hieu', 'common',
      $QMD$Xét các phát biểu về hàm trong Python:$QMD$,
      '[{"key":"a","text":"Lệnh return vừa trả giá trị về nơi gọi vừa kết thúc việc thực thi hàm ngay lập tức."},{"key":"b","text":"Một hàm không có câu lệnh return sẽ mặc định trả về giá trị None."},{"key":"c","text":"Biến cục bộ khai báo bên trong hàm có thể truy cập trực tiếp ở ngoài thân hàm."},{"key":"d","text":"Muốn thay đổi giá trị biến toàn cục bên trong thân hàm, ta cần dùng từ khóa global."}]'::jsonb,
      true, true
    ) RETURNING id INTO v_q_id;
    INSERT INTO public.question_keys (question_id, correct_answer, explanation_md)
    VALUES (v_q_id, '{"a":true,"b":true,"c":false,"d":true}'::jsonb, $EXP$- **a, b, d) Đúng.**
- **c) Sai:** Biến cục bộ chỉ có phạm vi hoạt động bên trong thân hàm chứa nó.$EXP$);

  END IF;

END $$;
