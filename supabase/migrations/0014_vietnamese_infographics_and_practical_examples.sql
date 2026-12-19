-- ============================================================================
-- 0014_vietnamese_infographics_and_practical_examples.sql
-- 1) Chuyển toàn bộ 10 sơ đồ Infographic sang phiên bản Tiếng Việt chuẩn
--    (chỉ giữ nguyên các thuật ngữ chuyên ngành Tin học).
-- 2) Bổ sung 2–3 bộ ví dụ thực hành nhiều dạng (đầy đủ CSDL mẫu + các dạng
--    câu lệnh SQL, mã nguồn HTML/CSS, dự án tạo web ICT, bài chạy tay Python
--    & Thuật toán CS, tình huống chia sẻ mạng LAN) cho toàn bộ chủ đề thực hành.
-- Chạy lại nhiều lần hoàn toàn an toàn (idempotent).
-- ============================================================================

DO $$
BEGIN
  UPDATE public.lessons
  SET content_md = $MD$## 🎯 Mục tiêu bài học
- Nắm gọn khái niệm **Trí tuệ nhân tạo (AI)** và 2 mốc lịch sử: **Turing (1950)** – **Dartmouth (1956)**.
- Thuộc lòng **5 đặc trưng cốt lõi** của một hệ thống AI.
- Phân biệt rõ **AI hẹp (ANI)** và **AI tổng quát (AGI)**.

## 🗺️ Sơ đồ tổng quan AI
![Infographic Trí tuệ nhân tạo: 5 đặc trưng cốt lõi và so sánh AI hẹp với AI tổng quát](/infographics/infographic-ai-vi.svg)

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
3. **1950:** Phép thử Turing · **1956:** Hội thảo Dartmouth chính thức khai sinh thuật ngữ AI.$MD$
  WHERE slug = 'bai-1-gioi-thieu-tri-tue-nhan-tao-ai';

  UPDATE public.lessons
  SET content_md = $MD$## 🎯 Mục tiêu bài học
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
3. AI là **công cụ hỗ trợ**, không có cảm xúc thật và không thay thế trách nhiệm của con người.$MD$
  WHERE slug = 'bai-2-ung-dung-va-canh-bao-rui-ro-ai';

  UPDATE public.lessons
  SET content_md = $MD$## 🎯 Mục tiêu bài học
- Phân biệt chính xác chức năng của **Modem, Router, Switch, Hub, Access Point (WAP)** và **cáp mạng**.
- Đọc hiểu sơ đồ kết nối thiết bị từ nhà mạng (ISP) đến máy tính, máy in, điện thoại.

## 🗺️ Sơ đồ kết nối mạng chuẩn
![Infographic Thiết bị mạng thông dụng và kiến trúc mạng TCP/IP](/infographics/infographic-network-vi.jpg)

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
3. Mất Internet thì các máy nối chung **Switch** vẫn giao tiếp được với nhau trong **mạng LAN**.$MD$
  WHERE slug = 'bai-1-thiet-bi-mang-va-giao-thuc-tcp-ip';

  UPDATE public.lessons
  SET content_md = $MD$## 🎯 Mục tiêu bài học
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
3. **HTTPS** bảo mật hơn HTTP nhờ mã hóa dữ liệu truyền đi.$MD$
  WHERE slug = 'bai-2-giao-thuc-mang-tcp-ip-va-dia-chi-ip';

  UPDATE public.lessons
  SET content_md = $MD$## 🎯 Mục tiêu bài học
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


## 🛠️ Thực hành 3 tình huống mạng LAN & Thiết bị di động

### 📘 Tình huống 1: Chia sẻ thư mục đề ôn tập chỉ đọc (`Read`)
- **Yêu cầu:** Máy giáo viên chia sẻ thư mục `OnThiTin12` cho 40 máy học sinh tải bài nhưng **cấm sửa/xóa tệp gốc**.
- **Thao tác:** Bật *Turn on file and printer sharing* → Chuột phải `OnThiTin12` → *Properties → Sharing → Advanced Sharing → Share this folder → Permissions* → chọn `Everyone` → chỉ tích **`Read`**.

### 📗 Tình huống 2: Chia sẻ máy in trong phòng thực hành 40 máy
- **Cách 1 (Máy in nối USB vào máy giáo viên):** Chia sẻ qua *Printers & scanners → Share this printer*. **Lưu ý:** máy giáo viên phải luôn bật nguồn thì máy học sinh mới in được.
- **Cách 2 (Máy in mạng cắm trực tiếp vào Switch):** Mọi máy trong LAN gửi lệnh in độc lập, lệnh in xử lí theo hàng đợi (FIFO).

### 📙 Tình huống 3: Kết nối Internet cho điện thoại & máy tính bảng
- **Qua Wi-Fi:** Bật Wi-Fi → chọn đúng tên mạng (SSID) của Access Point → nhập mật khẩu.
- **Qua mạng có dây LAN:** Cắm cáp mạng RJ45 thông qua **bộ chuyển đổi USB-C sang LAN (RJ45)**.
- **Phát mạng từ điện thoại cho laptop:** Bật **Điểm truy cập di động (Mobile Hotspot)** dùng dữ liệu 4G/5G.
## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Máy in nối USB vào máy giáo viên:** Khi máy giáo viên **tắt nguồn**, các máy trạm khác trong LAN **không in được** (khác với máy in mạng nối trực tiếp vào Switch).
- **⚠️ Tín hiệu Wi-Fi:** Bị suy giảm khi xa Access Point hoặc có nhiều tường bê tông/vật cản kim loại.

## ⚡ Ghi nhớ trong 30 giây
1. Chỉ cho học sinh **xem và tải tài liệu, không được sửa/xóa** → chọn quyền **`Read`**.
2. Muốn chia sẻ tệp/máy in trong LAN phải bật **File and printer sharing**.
3. Điện thoại kết nối mạng qua **Wi-Fi**, **4G/5G** hoặc cáp chuyển **USB-C → RJ45**.$MD$
  WHERE slug = 'bai-2-chia-se-tai-nguyen-mang-va-thiet-bi-di-dong';

  UPDATE public.lessons
  SET content_md = $MD$## 🎯 Mục tiêu bài học
- Phân tích được **ưu điểm** và **nhược điểm** của giao tiếp qua không gian mạng.
- Vận dụng **4 nguyên tắc ứng xử nhân văn** vào tình huống thực tế trên mạng xã hội.

## 🗺️ Sơ đồ Công dân số văn minh
![Infographic Công dân số văn minh: Bảo vệ quyền riêng tư, Kiểm chứng thông tin, Ứng xử nhân văn và Tuân thủ pháp luật](/infographics/infographic-digital-ethics-vi.jpg)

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
2. Ứng xử nhân văn = **Chân thành – Đồng cảm – Tôn trọng – Phản biện xây dựng**.$MD$
  WHERE slug = 'bai-1-giu-gin-tinh-nhan-van-the-gioi-ao';

  UPDATE public.lessons
  SET content_md = $MD$## 🎯 Mục tiêu bài học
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
3. **Không gian mạng không vô danh:** Mọi hành vi vu khống, chia sẻ tin giả đều chịu trách nhiệm trước pháp luật.$MD$
  WHERE slug = 'bai-2-bao-ve-du-lieu-va-phap-luat-so';

  UPDATE public.lessons
  SET content_md = $MD$## 🎯 Mục tiêu bài học
- Hiểu cấu trúc cây **DOM** của một tài liệu HTML5 chuẩn (`<!DOCTYPE html>`, `<html>`, `<head>`, `<body>`).
- Sử dụng đúng các thẻ tiêu đề (`h1..h6`), đoạn văn (`p`), xuống dòng (`br`) và nhấn mạnh văn bản.

## 🗺️ Sơ đồ Cây DOM & Cấu trúc trang HTML5
![Infographic Cấu trúc cây DOM HTML5 và bố cục ngữ nghĩa trang web](/infographics/infographic-html-dom-vi.jpg)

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


## 🛠️ Thực hành 2 bài mẫu HTML văn bản trước khi làm trắc nghiệm

### 📘 Ví dụ thực hành 1: Trang giới thiệu lớp học với đủ cấp tiêu đề & nhấn mạnh
```html
<!DOCTYPE html>
<html lang="vi">
<head>
  <meta charset="UTF-8">
  <title>Lớp 12A1 - THPT Trần Phú</title>
</head>
<body>
  <h1>CHÀO MỪNG ĐẾN VỚI LỚP 12A1</h1>
  <h2>Mục tiêu ôn thi Tốt nghiệp THPT</h2>
  <p>Môn <strong>Tin học 12</strong> theo chương trình <em>GDPT 2018</em> rất trực quan.<br>
     Kí hiệu cần nhớ: <mark>HTML5 + CSS3</mark>.</p>
  <hr>
</body>
</html>
```

### 📗 Ví dụ thực hành 2: Trình bày công thức Hóa học & Toán học (`sub` vs `sup`)
```html
<p>Phản ứng hóa học: 2H<sub>2</sub> + O<sub>2</sub> &rarr; 2H<sub>2</sub>O</p>
<p>Định lí Py-ta-go: a<sup>2</sup> + b<sup>2</sup> = c<sup>2</sup> (diện tích 100 m<sup>2</sup>)</p>
```
→ **Kết quả hiển thị:** 2H₂ + O₂ → 2H₂O và a² + b² = c² (diện tích 100 m²).
## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Nhầm `<title>` nằm trong `<body>`:** Sai! `<title>` và `<meta>` đặt bên trong **`<head>`**; tiêu đề bài viết hiển thị trong trang dùng **`<h1>`..`<h6>`**.
- **⚠️ Nhầm `<sub>` và `<sup>`:** **`sub`** (subscript) = chỉ số **dưới** (H₂O); **`sup`** (superscript) = chỉ số **trên** (m²).

## ⚡ Ghi nhớ trong 30 giây
1. Khung chuẩn: `<!DOCTYPE html>` → `<html>` → `<head>` (chứa `meta`, `title`, `style`, `link`) + `<body>` (nội dung).
2. `<br>`, `<hr>`, `<img>`, `<meta>`, `<input>` là **thẻ đơn** (không cần thẻ đóng).
3. `<h1>` lớn nhất, `<h6>` nhỏ nhất; `sub` ở dưới, `sup` ở trên.$MD$
  WHERE slug = 'bai-1-cau-truc-html-lien-ket-bang-bieu-mau';

  UPDATE public.lessons
  SET content_md = $MD$## 🎯 Mục tiêu bài học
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


## 🛠️ Thực hành 3 dạng bài HTML: Danh sách – Bảng gộp ô – Liên kết

### 📘 Ví dụ 1: Danh sách có thứ tự bắt đầu từ số 5 & danh sách lồng nhau
```html
<ol type="A" start="5">
  <li>Chủ đề E (bắt đầu từ chữ E)</li>
  <li>Chủ đề F:
    <ul>
      <li>HTML5 cơ bản</li>
      <li>CSS định dạng</li>
    </ul>
  </li>
</ol>
```

### 📗 Ví dụ 2: Bảng Thời khóa biểu gộp cột (`colspan`) & gộp hàng (`rowspan`)
```html
<table border="1">
  <tr>
    <th rowspan="2">Buổi</th>
    <th colspan="2">Lịch ôn thi Tin học</th>
  </tr>
  <tr>
    <th>Thứ 3</th>
    <th>Thứ 5</th>
  </tr>
  <tr>
    <td>Chiều</td>
    <td>HTML &amp; CSS</td>
    <td>SQL &amp; Python</td>
  </tr>
</table>
```

### 📙 Ví dụ 3: 3 loại siêu liên kết hay thi (Ngoài, Tab mới, Nhảy trong trang)
```html
<a href="https://tranphu.edu.vn" target="_blank">Mở cổng thông tin trường ở tab mới</a><br>
<a href="bai-tap.html">Chuyển sang trang nội bộ cùng thư mục</a><br>
<a href="#phan-cuoi">Nhảy xuống mục có id="phan-cuoi" trong cùng trang</a>
```
## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Nhầm `<a href>` với `<link href>`:** Tạo siêu liên kết bấm được trên trang dùng **`<a href="...">`**; còn `<link rel="stylesheet" href="...">` dùng để nhúng tệp CSS ngoài trong `<head>`.
- **⚠️ Nhầm `colspan` và `rowspan`:** **`col`** (column) = gộp **cột** (theo chiều ngang); **`row`** = gộp **hàng** (theo chiều dọc).
- **⚠️ Nhầm `<th>` và `<td>`:** `<th>` là ô tiêu đề (mặc định **in đậm, căn giữa**); `<td>` là ô dữ liệu thường.

## ⚡ Ghi nhớ trong 30 giây
1. **`<ul>`** (chấm tròn) · **`<ol>`** (đánh số) · mỗi mục đều bọc trong **`<li>`**.
2. **`<tr>`** = dòng · **`<th>`** = ô tiêu đề · **`<td>`** = ô dữ liệu · **`colspan`** gộp cột · **`rowspan`** gộp hàng.
3. Siêu liên kết bắt buộc dùng thẻ **`<a>`** với thuộc tính **`href`** (không phải `src`).$MD$
  WHERE slug = 'bai-2-danh-sach-bang-va-lien-ket-html';

  UPDATE public.lessons
  SET content_md = $MD$## 🎯 Mục tiêu bài học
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


## 🛠️ Thực hành 2 bài mẫu Đa phương tiện & Khung ngữ nghĩa HTML5

### 📘 Ví dụ 1: Chèn đủ Ảnh, Âm thanh, Video có ảnh bìa & Khung nhúng `iframe`
```html
<!-- Ảnh có thuộc tính thay thế alt -->
<img src="anh-truong.jpg" alt="Sân trường THPT Trần Phú" width="480">

<!-- Âm thanh có thanh điều khiển và lặp lại -->
<audio controls loop>
  <source src="nhac-nen.mp3" type="audio/mpeg">
</audio>

<!-- Video có ảnh bìa poster và nút phát -->
<video width="600" controls poster="bia-clip.jpg">
  <source src="gioi-thieu-clb.mp4" type="video/mp4">
</video>

<!-- Nhúng trực tiếp một trang web khác -->
<iframe src="https://tranphu.edu.vn" width="600" height="350"></iframe>
```

### 📗 Ví dụ 2: Bố cục chuẩn trang báo tường điện tử bằng thẻ ngữ nghĩa HTML5
```html
<header><h1>Báo tường 20/11 — Lớp 12A1</h1></header>
<nav>
  <a href="#trang-chu">Trang chủ</a> | <a href="#bai-viet">Bài viết</a>
</nav>
<main>
  <section>
    <article>
      <h2>Kỉ niệm mái trường Trần Phú</h2>
      <p>Nội dung bài viết độc lập đặt trong thẻ &lt;article&gt;.</p>
    </article>
  </section>
</main>
<footer><p>&copy; 2025 THPT Trần Phú</p></footer>
```
## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Nhầm `src` với `href`:** `<img>`, `<audio>`, `<video>`, `<iframe>`, `<source>` đều dùng **`src`** (không dùng `href`).
- **⚠️ Quên thuộc tính `controls`:** Thiếu `controls` trong `<audio>` / `<video>` sẽ **không hiện nút phát và thanh âm lượng**.

## ⚡ Ghi nhớ trong 30 giây
1. `<img>` là thẻ đơn, luôn nên có **`src`** và **`alt`**.
2. `<audio>` & `<video>` cần **`controls`** để người dùng điều khiển phát/dừng.
3. `<iframe>` nhúng trang web khác vào bên trong trang hiện tại.$MD$
  WHERE slug = 'bai-2-da-phuong-tien-va-bo-cuc-html5';

  UPDATE public.lessons
  SET content_md = $MD$## 🎯 Mục tiêu bài học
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


## 🛠️ Thực hành 3 mẫu Biểu mẫu (Form) chuẩn đề thi THPT

### 📘 Mẫu 1: Biểu mẫu Đăng nhập (`text`, `password`, `submit`)
```html
<form action="/login" method="POST">
  <label for="user">Tên đăng nhập:</label>
  <input type="text" id="user" name="username" required><br>
  <label for="pass">Mật khẩu:</label>
  <input type="password" id="pass" name="password" required><br>
  <input type="submit" value="Đăng nhập">
</form>
```

### 📗 Mẫu 2: Biểu mẫu chọn 1 (`radio`) kết hợp chọn nhiều (`checkbox`)
```html
<form>
  <!-- Chọn 1 định hướng (bắt buộc CÙNG name="huong") -->
  <input type="radio" id="r1" name="huong" value="ICT"><label for="r1">ICT</label>
  <input type="radio" id="r2" name="huong" value="CS"><label for="r2">CS</label><br>

  <!-- Chọn nhiều CLB cùng lúc -->
  <input type="checkbox" id="c1" name="clb" value="tin"><label for="c1">CLB Tin học</label>
  <input type="checkbox" id="c2" name="clb" value="anh"><label for="c2">CLB Tiếng Anh</label>
</form>
```

### 📙 Mẫu 3: Danh sách thả xuống (`select`) & Vùng góp ý nhiều dòng (`textarea`)
```html
<label for="lop">Chọn lớp:</label>
<select id="lop" name="lop">
  <option value="12A1">12A1</option>
  <option value="12A2">12A2</option>
</select><br>
<label for="gopy">Ý kiến đóng góp:</label><br>
<textarea id="gopy" name="gopy" rows="4" cols="40" placeholder="Nhập góp ý..."></textarea>
```
## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Radio khác `name`:** Nếu 2 nút `type="radio"` đặt `name` **khác nhau**, trình duyệt cho chọn cả 2 (mất tác dụng chọn 1!).
- **⚠️ Nhầm `for` gắn với `name`:** Thuộc tính `for` của `<label>` phải trùng khít với **`id`** của `<input>` (không phải `name`).

## ⚡ Ghi nhớ trong 30 giây
1. **`radio`** (trùng `name`) = chọn 1 · **`checkbox`** = chọn nhiều · **`password`** = ẩn kí tự.
2. **`<label for="A">`** luôn khớp với **`id="A"`**.
3. Nhập văn bản nhiều dòng dùng **`<textarea>`**; danh sách thả xuống dùng **`<select>` + `<option>`**.$MD$
  WHERE slug = 'bai-4-bieu-mau-html-form';

  UPDATE public.lessons
  SET content_md = $MD$## 🎯 Mục tiêu bài học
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


## 🛠️ Thực hành 3 cách nhúng CSS & Định dạng văn bản

### 📘 Ví dụ 1: External CSS (tệp `style.css` dùng chung cho cả website)
```html
<!-- Trong thẻ <head> của tệp index.html -->
<link rel="stylesheet" href="style.css">
```
```css
/* Nội dung tệp style.css */
body { font-family: Arial, sans-serif; background-color: #f8fafc; }
h1   { color: #1e3a8a; text-align: center; font-size: 28px; }
a    { color: #2563eb; text-decoration: none; font-weight: bold; }
```

### 📗 Ví dụ 2: Internal CSS vs Inline CSS (Kiểm tra quy tắc nào thắng)
```html
<head>
  <style>
    p { color: blue; font-style: italic; }   /* Internal CSS */
  </style>
</head>
<body>
  <p>Đoạn 1: Chữ màu xanh dương, in nghiêng.</p>
  <p style="color: crimson;">Đoạn 2: Chữ màu đỏ đậm (Inline thắng Internal), vẫn in nghiêng.</p>
</body>
```
## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Nhầm `color` với `font-color` / `text-color`:** CSS **CHỈ** dùng **`color`** để chỉnh màu chữ (không có `font-color`).
- **⚠️ Nhầm cách liên kết External CSS:** Dùng **`<link rel="stylesheet" href="style.css">`** trong `<head>` (không dùng `src=` và không dùng thẻ `<a>`).
- **⚠️ Nhầm `font-style: italic` với `font-weight: bold`:** `style` = nghiêng; `weight` = đậm.

## ⚡ Ghi nhớ trong 30 giây
1. **3 cách nhúng:** Inline (`style="..."`) · Internal (`<style>`) · External (`<link rel="stylesheet" href="...">`).
2. **Màu chữ = `color`** · **Màu nền = `background-color`** · **Đậm = `font-weight: bold`** · **Nghiêng = `font-style: italic`**.
3. Cuối mỗi khai báo thuộc tính CSS ngăn cách bằng dấu chấm phẩy **`;`**.$MD$
  WHERE slug = 'bai-5-gioi-thieu-css-va-dinh-dang-van-ban';

  UPDATE public.lessons
  SET content_md = $MD$## 🎯 Mục tiêu bài học
- Sử dụng thành thạo các bộ chọn: **thẻ**, **`.class`**, **`#id`**, **tổ hợp (`p, h1` vs `div p`)** và **lớp giả (`:hover`, `:focus`, `:active`)**.
- Nắm chắc **Tháp độ ưu tiên CSS** và cấu tạo 4 lớp của **Mô hình hộp (Box Model)**.

## 🗺️ Infographic Mô hình hộp & Tháp độ ưu tiên CSS
![Infographic Mô hình hộp CSS Box Model và Tháp độ ưu tiên bộ chọn CSS](/infographics/infographic-css-box-model-vi.jpg)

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


## 🛠️ Thực hành 3 dạng bài tập CSS hay ra trong đề thi

### 📘 Bài tập 1: Xác định màu chữ theo Tháp độ ưu tiên bộ chọn
```html
<style>
  p { color: black; }             /* Ưu tiên: 1 (Thẻ) */
  .noi-bat { color: blue; }       /* Ưu tiên: 10 (Class) */
  #tieu-diem { color: green; }    /* Ưu tiên: 100 (ID) → THẮNG! */
</style>
<p id="tieu-diem" class="noi-bat">Đoạn văn này hiển thị màu xanh lá (green)!</p>
```

### 📗 Bài tập 2: Tính tổng chiều rộng hộp (CSS Box Model mặc định)
```css
.hop {
  width: 200px;            /* Nội dung: 200px */
  padding: 15px;           /* Đệm trái 15px + phải 15px = 30px */
  border: 2px solid blue;  /* Viền trái 2px + phải 2px = 4px */
  margin: 10px;            /* Lề ngoài tách hộp khác */
}
/* Tổng chiều rộng hộp (tính cả viền) = 200 + 15*2 + 2*2 = 234px */
```

### 📙 Bài tập 3: Hiệu ứng tương tác bảng & ô nhập với `:hover` và `:focus`
```css
table { width: 100%; border-collapse: collapse; }
th, td { border: 1px solid #cbd5e1; padding: 8px; }
tr:hover { background-color: #eff6ff; }                  /* Đổi màu nền dòng khi rê chuột */
input[type="text"]:focus { border: 2px solid #2563eb; }  /* Viền xanh khi bấm chọn ô nhập */
```
## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Nhầm `padding` và `margin`:** **`padding`** nằm **bên trong** đường viền (đẩy chữ khỏi viền); **`margin`** nằm **bên ngoài** đường viền (tạo khoảng cách giữa hai phần tử).
- **⚠️ Nhầm `.` (class) và `#` (id):** **Dấu chấm `.`** = `class` (dùng lại nhiều lần); **Dấu thăng `#`** = `id` (duy nhất).
- **⚠️ Trạng thái `display: none` vs `visibility: hidden`:** `display: none` xóa khỏi bố cục (không chiếm chỗ); `visibility: hidden` làm tàng hình nhưng **vẫn chiếm chỗ**.

## ⚡ Ghi nhớ trong 30 giây
1. **Box Model từ trong ra ngoài:** `Content` → `Padding` → `Border` → `Margin`.
2. **Tháp ưu tiên:** `!important` > Inline > `#id` > `.class` / `:hover` > thẻ (`p`, `h1`); cùng mức ưu tiên thì **quy tắc viết sau thắng**.
3. Một phần tử HTML có thể gắn **nhiều `class`** (cách nhau bằng dấu cách), nhưng chỉ nên có **1 `id` duy nhất**.$MD$
  WHERE slug = 'bai-2-dinh-dang-css-bo-chon-box-model';

  UPDATE public.lessons
  SET content_md = $MD$## 🎯 Mục tiêu bài học
- Nêu rõ công việc chính của nghề **Sửa chữa và bảo trì máy tính** (nhóm nghề Dịch vụ).
- Xác định yêu cầu kiến thức, kĩ năng mềm, ngành đào tạo liên quan và nhu cầu nhân lực.

## 🗺️ Infographic 2 nhóm nghề cốt lõi trong Tin học 12
![Infographic Hai trụ cột nghề nghiệp CNTT: Nhóm nghề Dịch vụ và Nhóm nghề Quản trị](/infographics/infographic-it-careers-vi.svg)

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
2. Không chỉ cần giỏi kĩ thuật mà còn cần **kĩ năng giao tiếp và tư vấn khách hàng**.$MD$
  WHERE slug = 'bai-1-nhom-nghe-dich-vu-va-quan-tri-cntt';

  UPDATE public.lessons
  SET content_md = $MD$## 🎯 Mục tiêu bài học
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
3. Khi chọn chứng chỉ CNTT, quan trọng nhất là **mức độ công nhận của nhà tuyển dụng**, lộ trình học và chi phí.$MD$
  WHERE slug = 'bai-2-nhom-nghe-quan-tri-cntt';

  UPDATE public.lessons
  SET content_md = $MD$## 🎯 Mục tiêu bài học
- Nắm quy trình chuẩn thiết kế website bằng phần mềm kéo – thả (**Mobirise, Google Sites**).
- Tổ chức hợp lí cấu trúc **Header – Thanh điều hướng (Menu) – Nội dung chính – Chân trang (Footer)** và hệ thống **trang con**.

## 🗺️ Sơ đồ bố cục chuẩn & Quy trình 4 bước tạo Website
![Infographic Bố cục trang web chuẩn HTML5 gồm Header, Nav, Main Content và Footer](/infographics/infographic-html-dom-vi.jpg)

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


## 🛠️ Thực hành 2 dự án lập cấu trúc Website (Mobirise / Google Sites)

### 📘 Dự án mẫu 1: Website Câu lạc bộ Tin học THPT Trần Phú
- **Sơ đồ 4 trang con:** `Trang chủ (index.html)` · `Giới thiệu` · `Hoạt động` · `Liên hệ`.
- **Thiết kế Header & Menu:** Đặt Logo CLB góc trái (nhấp vào quay về Trang chủ), thanh Menu ngang hiển thị đồng nhất trên cả 4 trang.
- **Thiết kế Footer:** Ghi tên trường, email CLB, liên kết nhóm học tập và năm bản quyền.

### 📗 Dự án mẫu 2: Website Giới thiệu Du lịch & Làng nghề địa phương
- **Chọn Theme đồng bộ:** Tông màu xanh – vàng, chọn 1 cặp phông chữ dễ đọc trên toàn site.
- **Trang chủ:** Khối Banner toàn màn hình kèm nút CTA *"Khám phá ngay"* dẫn tới trang *Địa điểm nổi bật*.
- **Trang con Địa điểm:** Chia bố cục lưới 3 cột gồm ảnh đại diện + tên địa điểm + tóm tắt 2 dòng.
## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Chỉ đặt Thanh điều hướng (Menu) ở Trang chủ:** Sai! Menu cần hiển thị **nhất quán ở tất cả các trang con** để người xem chuyển trang dễ dàng.
- **⚠️ Nghĩ phần mềm tạo web bắt buộc phải viết toàn bộ code CSS bằng tay:** Sai! Phần mềm cung cấp sẵn **Theme** và **khối mẫu (Block)** kéo thả.

## ⚡ Ghi nhớ trong 30 giây
1. **4 vùng chuẩn:** Header (Logo/Banner) · Nav (Menu chuyển trang) · Main (Nội dung) · Footer (Bản quyền/Liên hệ).
2. Luôn lập **sơ đồ trang con (Sitemap)** và chuẩn bị tư liệu trước khi kéo thả giao diện.$MD$
  WHERE slug = 'bai-1-ict-phan-mem-tao-trang-web';

  UPDATE public.lessons
  SET content_md = $MD$## 🎯 Mục tiêu bài học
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


## 🛠️ Thực hành 2 kịch bản hoàn thiện & xuất bản Website

### 📘 Kịch bản 1: Tối ưu trang Đa phương tiện & Đăng kí CLB (Google Sites)
1. Trang *Hoạt động*: Chèn **Băng chuyền hình ảnh (Image Carousel)** cho 12 ảnh sự kiện + nhúng **video YouTube bằng URL** (giúp trang tải nhanh, không nặng dung lượng).
2. Trang *Liên hệ*: Chèn **Google Forms** thu thập Họ tên, Lớp, Định hướng (ICT/CS) + nhúng **Google Maps** chỉ đường tới trường.
3. Kiểm tra **Xem trước (Preview)** trên đủ 3 khung hình (**Máy tính · Máy tính bảng · Điện thoại**) → bấm **Publish** lấy đường link công khai.

### 📗 Kịch bản 2: Xuất bản Website tĩnh bằng Mobirise
1. Bấm **Publish → Local drive folder** chọn thư mục `Website_CLB`.
2. Kiểm tra thư mục kết quả luôn gồm tệp trang chủ **`index.html`**, các trang con (`gioithieu.html`, `lienhe.html`) và thư mục **`assets/`** (chứa ảnh, CSS, JS).
3. Đưa toàn bộ thư mục lên máy chủ lưu trữ (GitHub Pages / Vercel / Hosting) để mọi người truy cập qua URL (không gửi rời từng tệp `.html` qua email).
## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Nhầm cách chia sẻ website duy nhất là gửi tệp `.html` qua email:** Sai! Cần **xuất bản (Publish)** lên máy chủ lưu trữ (Google Sites, GitHub Pages, Vercel...) để mọi người truy cập qua đường dẫn URL.
- **⚠️ Cho rằng mọi ảnh trên web đều phải tự chụp 100%:** Sai! Có thể dùng ảnh có giấy phép mở (Creative Commons) hoặc có xin phép và ghi nguồn đầy đủ.

## ⚡ Ghi nhớ trong 30 giây
1. Video nên **nhúng qua URL YouTube** thay vì tải tệp nặng; đăng kí/liên hệ dùng **Biểu mẫu (Form)**.
2. Trước khi **Publish**, bắt buộc **Preview** trên cả màn hình máy tính và điện thoại.
3. Khi xuất bản ra máy cục bộ (Mobirise), tệp trang chủ mặc định tên là **`index.html`**.$MD$
  WHERE slug = 'bai-2-ict-da-phuong-tien-bieu-mau-xuat-ban-web';

  UPDATE public.lessons
  SET content_md = $MD$## 🎯 Mục tiêu bài học
- Phân biệt rõ quan hệ bao hàm **AI ⊃ Học máy (ML) ⊃ Học sâu (DL)**.
- Nắm quy trình **4 bước huấn luyện mô hình Học máy**.
- Phân biệt chính xác **Học có giám sát (Supervised)** và **Học không giám sát (Unsupervised)** qua ví dụ thực tế.

## 🗺️ Infographic AI – Học máy – Học sâu & 2 Phương pháp học
![Infographic Mối quan hệ AI – Học máy – Học sâu và phân biệt Học có giám sát với Không giám sát](/infographics/infographic-ml-datascience-vi.svg)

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
2. **Bước 1** của mọi dự án Học máy luôn là **Thu thập và chuẩn bị dữ liệu**.$MD$
  WHERE slug = 'bai-1-cs-hoc-may-va-khoa-hoc-du-lieu';

  UPDATE public.lessons
  SET content_md = $MD$## 🎯 Mục tiêu bài học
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
3. **5V:** Volume – Velocity – Variety – Veracity – Value.$MD$
  WHERE slug = 'bai-2-cs-khoa-hoc-du-lieu';

  UPDATE public.lessons
  SET content_md = $MD$## 🎯 Mục tiêu bài học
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
2. **PhET** = Thí nghiệm khoa học · **Cisco Packet Tracer** = Mạng máy tính.$MD$
  WHERE slug = 'bai-3-cs-ki-thuat-mo-phong';

  UPDATE public.lessons
  SET content_md = $MD$## 🎯 Mục tiêu bài học
- Phân biệt rõ **Bảng (Quan hệ)**, **Hàng (Bản ghi / Bộ)**, **Cột (Trường / Thuộc tính)**.
- Xác định đúng **Khóa chính (Primary Key)**, **Khóa ngoài (Foreign Key)** và **Toàn vẹn tham chiếu**.

## 🗺️ Infographic Sơ đồ quan hệ ERD (1 : N) & Luồng xử lí SQL
![Infographic Sơ đồ quan hệ khóa chính – khóa ngoài và thứ tự thực thi câu lệnh SQL](/infographics/infographic-sql-erd-vi.svg)

## 📊 Bảng thuật ngữ CSDL quan hệ hay hỏi trong đề thi
| Thuật ngữ | Tên gọi khác | Đặc điểm cốt lõi |
| :--- | :--- | :--- |
| **Bảng (Table)** | Quan hệ (Relation) | Lưu dữ liệu về 1 loại đối tượng (vd: `HOCSINH`, `DIEM`) |
| **Hàng (Row)** | **Bản ghi (Record) / Bộ** | Thông tin đầy đủ của **1 cá thể** (1 học sinh) |
| **Cột (Column)** | **Trường (Field) / Thuộc tính** | Lưu 1 đặc trưng cùng kiểu dữ liệu (vd: `HoTen`, `NgaySinh`) |
| **Khóa chính (PK)** | Primary Key | **Duy nhất** (không trùng) và **khác rỗng (`NOT NULL`)** — nhận diện duy nhất mỗi bản ghi |
| **Khóa ngoài (FK)** | Foreign Key | Cột ở bảng con **tham chiếu tới Khóa chính** của bảng cha để tạo liên kết |


## 🛠️ Thực hành 3 bộ CSDL mẫu trước khi làm trắc nghiệm

### 📘 Ví dụ CSDL 1: Quản lí Thư viện trường học
Gồm 3 bảng liên kết theo quan hệ **1 : N**:
- `SACH(MaSach [PK], TenSach, TheLoai, DonGia)`
- `BANDOC(MaBD [PK], HoTen, Lop)`
- `MUONSACH(MaPhieu [PK], MaBD [FK], MaSach [FK], NgayMuon, DaTra)`

| MaSach (PK) | TenSach | TheLoai | DonGia |
| :--- | :--- | :--- | :---: |
| `S01` | Tin học 12 – KNTT | Giáo khoa | 28000 |
| `S02` | Lập trình Python cơ bản | Tham khảo | 65000 |
| `S03` | Cơ sở dữ liệu SQL | Tham khảo | 72000 |

- **Nhận diện khóa & toàn vẹn tham chiếu:**
  - `SACH.MaSach`, `BANDOC.MaBD`, `MUONSACH.MaPhieu` là **Khóa chính (PK)** — duy nhất, không `NULL`.
  - `MUONSACH.MaBD` và `MUONSACH.MaSach` là **Khóa ngoài (FK)** — chỉ được nhập mã đã tồn tại ở 2 bảng cha (nhập `MaSach = 'S99'` sẽ bị hệ QTCSDL **từ chối**).

### 📗 Ví dụ CSDL 2: Quản lí Điểm thi Tin học THPT
- `LOP(MaLop [PK], TenLop, GVCN)`
- `HOCSINH(MaHS [PK], HoTen, NgaySinh, MaLop [FK])`
- `DIEM(MaHS [PK, FK], MaMon [PK], DiemTX, DiemGK, DiemCK)`
- **Điểm cần chú ý (Khóa chính ghép):** Một học sinh có nhiều môn học nên bảng `DIEM` dùng **khóa chính ghép `(MaHS, MaMon)`** — cặp giá trị này không được trùng nhau!

### 📙 Ví dụ CSDL 3: Quản lí Cửa hàng bán lẻ trực tuyến
- `KHACHHANG(MaKH [PK], TenKH, SDT, DiaChi)`
- `SANPHAM(MaSP [PK], TenSP, GiaBan, TonKho)`
- `HOADON(MaHD [PK], MaKH [FK], NgayLap)`
- `CHITIET_HD(MaHD [PK, FK], MaSP [PK, FK], SoLuong)`
- **Giải thích thiết kế:** Vì 1 hóa đơn mua được nhiều sản phẩm và 1 sản phẩm xuất hiện trong nhiều hóa đơn (**quan hệ N : N**), ta tách thành bảng trung gian `CHITIET_HD` chứa 2 khóa ngoài `MaHD` và `MaSP`.
## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Nhầm Hàng là Thuộc tính:** Sai! **Hàng = Bản ghi (Bộ)**; **Cột = Trường (Thuộc tính)**.
- **⚠️ Chọn `HoTen` làm khóa chính:** Sai! Hai học sinh có thể trùng tên → phải chọn mã định danh duy nhất như `MaHS` hoặc `CCCD`.
- **⚠️ Toàn vẹn tham chiếu:** Không được nhập giá trị khóa ngoài ở bảng con nếu giá trị đó **chưa tồn tại** ở khóa chính bảng cha.

## ⚡ Ghi nhớ trong 30 giây
1. **Hàng = Bản ghi** · **Cột = Trường/Thuộc tính**.
2. **Khóa chính (PK)** = Không trùng + Không `NULL` · **Khóa ngoài (FK)** = Cầu nối liên kết giữa 2 bảng.
3. Mỗi bảng có **tối đa 1 khóa chính** (có thể gồm 1 hoặc nhiều cột ghép lại — khóa ghép), nhưng có thể có **nhiều khóa ngoài**.$MD$
  WHERE slug = 'bai-1-csdl-quan-he-khoa-va-sql-co-ban';

  UPDATE public.lessons
  SET content_md = $MD$## 🎯 Mục tiêu bài học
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


## 🛠️ Thực hành 3 bộ CSDL với đầy đủ các dạng câu lệnh SQL

### 📘 Bộ thực hành 1: CSDL Thư viện (`SACH`, `BANDOC`, `MUONSACH`)
```sql
-- Dạng 1: Chọn cột + Lọc điều kiện kết hợp (WHERE ... AND ... BETWEEN)
SELECT TenSach, DonGia
FROM SACH
WHERE TheLoai = 'Tham khảo' AND DonGia BETWEEN 50000 AND 100000
ORDER BY DonGia DESC;

-- Dạng 2: Tìm kiếm gần đúng với LIKE ('%' đại diện chuỗi bất kì)
SELECT MaBD, HoTen, Lop
FROM BANDOC
WHERE HoTen LIKE 'Nguyễn%' AND Lop = '12A1';

-- Dạng 3: Loại bỏ giá trị trùng lặp (DISTINCT)
SELECT DISTINCT TheLoai FROM SACH;

-- Dạng 4: Ghép 3 bảng (INNER JOIN) lấy tên bạn đọc, tên sách chưa trả
SELECT bd.HoTen, s.TenSach, ms.NgayMuon
FROM MUONSACH AS ms
INNER JOIN BANDOC AS bd ON ms.MaBD = bd.MaBD
INNER JOIN SACH   AS s  ON ms.MaSach = s.MaSach
WHERE ms.DaTra = FALSE
ORDER BY ms.NgayMuon ASC;
```

### 📗 Bộ thực hành 2: CSDL Điểm thi (`LOP`, `HOCSINH`, `DIEM`)
```sql
-- Dạng 5: Lọc điểm giỏi >= 8.0 và nối bảng HOCSINH – LOP – DIEM
SELECT hs.HoTen, l.TenLop, l.GVCN, d.DiemCK
FROM HOCSINH AS hs
INNER JOIN LOP  AS l ON hs.MaLop = l.MaLop
INNER JOIN DIEM AS d ON hs.MaHS = d.MaHS
WHERE d.MaMon = 'TIN12' AND d.DiemCK >= 8.0
ORDER BY d.DiemCK DESC, hs.HoTen ASC;

-- Dạng 6: Lọc theo tập hợp (IN) và phủ định (<> / NOT)
SELECT HoTen, MaLop
FROM HOCSINH
WHERE MaLop IN ('12A1', '12A2', '12A3');
```
**Kết quả mẫu truy vấn Dạng 5:**
| HoTen | TenLop | GVCN | DiemCK |
| :--- | :--- | :--- | :---: |
| Trần Gia Huy | 12A1 | Cô Nguyễn Lan | 9.5 |
| Lê Minh An | 12A2 | Thầy Phạm Hùng | 8.75 |

### 📙 Bộ thực hành 3: CSDL Bán hàng (`KHACHHANG`, `SANPHAM`, `HOADON`, `CHITIET_HD`)
```sql
-- Dạng 7: Tính cột thành tiền ngay trong SELECT từ 3 bảng
SELECT hd.MaHD, kh.TenKH, sp.TenSP, ct.SoLuong, (ct.SoLuong * sp.GiaBan) AS ThanhTien
FROM HOADON AS hd
INNER JOIN KHACHHANG  AS kh ON hd.MaKH = kh.MaKH
INNER JOIN CHITIET_HD AS ct ON hd.MaHD = ct.MaHD
INNER JOIN SANPHAM    AS sp ON ct.MaSP = sp.MaSP
WHERE hd.NgayLap >= '2025-05-01'
ORDER BY ThanhTien DESC;
```
## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ `INNER JOIN` thiếu điều kiện `ON`:** Rất hay gặp trong câu Đúng/Sai! Ví dụ `FROM hocsinh INNER JOIN diem WHERE ...` thiếu `ON hocsinh.MaHS = diem.MaHS` là **SAI**.
- **⚠️ Muốn lấy dữ liệu từ 3 bảng liên kết dây chuyền** (vd `HOCSINH` → `LOP` → `GIAOVIEN`) thì phải **`JOIN` qua bảng trung gian `LOP`** chứ không nối thẳng `HOCSINH` với `GIAOVIEN` khi không có khóa chung.

## ⚡ Ghi nhớ trong 30 giây
1. Ghép bảng luôn viết: `FROM BangA INNER JOIN BangB ON BangA.Khoa = BangB.Khoa`.
2. Chuỗi văn bản trong SQL đặt trong **nháy đơn `'12A1'`**; kí tự đại diện `%` dùng với **`LIKE`**.
3. **`ASC`** = Tăng dần · **`DESC`** = Giảm dần.$MD$
  WHERE slug = 'bai-2-ngon-ngu-truy-van-sql-co-ban';

  UPDATE public.lessons
  SET content_md = $MD$## 🎯 Mục tiêu bài học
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


## 🛠️ Thực hành phân loại & viết đủ 3 nhóm lệnh DDL – DML – DCL

### 📘 Ví dụ 1 (DDL — Tạo & sửa cấu trúc bảng CSDL Trường học)
```sql
-- Tạo bảng LOP có ràng buộc khóa chính & kiểm tra sĩ số
CREATE TABLE LOP (
  MaLop  VARCHAR(10) PRIMARY KEY,
  TenLop VARCHAR(30) NOT NULL,
  SiSo   INT CHECK (SiSo > 0)
);
-- Bổ sung thêm cột Phòng học vào bảng đã có
ALTER TABLE LOP ADD COLUMN PhongHoc VARCHAR(15);
```

### 📗 Ví dụ 2 (DML — Thêm, cập nhật, xóa dữ liệu có điều kiện)
```sql
-- Thêm mới 2 bản ghi
INSERT INTO LOP (MaLop, TenLop, SiSo) VALUES ('12A1', 'Lớp 12A1', 42), ('12A2', 'Lớp 12A2', 40);
-- Cập nhật sĩ số lớp 12A1 (LUÔN CÓ WHERE!)
UPDATE LOP SET SiSo = 43 WHERE MaLop = '12A1';
-- Xóa lớp không còn tồn tại
DELETE FROM LOP WHERE MaLop = '12A9';
```

### 📙 Ví dụ 3 (DCL — Phân quyền bảo mật theo vai trò)
```sql
-- Chỉ cho học sinh xem bảng điểm, KHÔNG cho sửa hay xóa
GRANT SELECT ON DIEM TO role_hocsinh;
-- Cho giáo viên xem, thêm và sửa điểm
GRANT SELECT, INSERT, UPDATE ON DIEM TO role_giaovien;
-- Thu hồi quyền xóa nếu cấp nhầm
REVOKE DELETE ON DIEM FROM role_giaovien;
```
## ⚡ Ghi nhớ trong 30 giây
1. **DDL** (`CREATE/ALTER/DROP`) = Cấu trúc · **DML** (`SELECT/INSERT/UPDATE/DELETE`) = Dữ liệu · **DCL** (`GRANT/REVOKE`) = Phân quyền.
2. Lưu trên 1 máy = **Tập trung** · Lưu trên nhiều máy nối mạng = **Phân tán**.$MD$
  WHERE slug = 'bai-2-he-qtcsdl-kien-truc-va-bao-mat-csdl';

  UPDATE public.lessons
  SET content_md = $MD$## 🎯 Mục tiêu bài học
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


## 🛠️ Thực hành 3 kịch bản tạo lập & cập nhật CSDL (HeidiSQL / MySQL)

### 📘 Thực hành 1: Tạo CSDL Quản lí Thư viện (Tạo bảng cha trước, bảng con sau)
```sql
CREATE TABLE BANDOC (
  MaBD   VARCHAR(10) PRIMARY KEY,
  HoTen  VARCHAR(100) NOT NULL,
  SDT    VARCHAR(15)                 -- Dùng VARCHAR để KHÔNG mất số 0 ở đầu
);

CREATE TABLE SACH (
  MaSach  VARCHAR(10) PRIMARY KEY,
  TenSach VARCHAR(150) NOT NULL,
  DonGia  INT CHECK (DonGia >= 0)
);

CREATE TABLE MUONSACH (
  MaPhieu  INT AUTO_INCREMENT PRIMARY KEY,
  MaBD     VARCHAR(10) NOT NULL,
  MaSach   VARCHAR(10) NOT NULL,
  NgayMuon DATE NOT NULL,
  FOREIGN KEY (MaBD)   REFERENCES BANDOC(MaBD),
  FOREIGN KEY (MaSach) REFERENCES SACH(MaSach)
);
```

### 📗 Thực hành 2: Thêm dữ liệu đúng thứ tự & sửa lỗi ràng buộc khóa
```sql
-- Bước 1: Nhập bảng cha trước
INSERT INTO BANDOC VALUES ('BD01', 'Nguyễn Minh An', '0912345678');
INSERT INTO SACH   VALUES ('S01', 'Tin học 12', 28000);
-- Bước 2: Sau đó mới nhập bảng con MUONSACH
INSERT INTO MUONSACH (MaBD, MaSach, NgayMuon) VALUES ('BD01', 'S01', '2025-04-15');
-- ❌ Lệnh sau sẽ BÁO LỖI toàn vẹn tham chiếu vì 'S99' chưa có trong bảng SACH:
-- INSERT INTO MUONSACH (MaBD, MaSach, NgayMuon) VALUES ('BD01', 'S99', '2025-04-15');
```

### 📙 Thực hành 3: Cập nhật giá bán & xóa đơn hàng an toàn
```sql
-- Tăng giá 10% cho tất cả sách có giá dưới 50 000đ
UPDATE SACH SET DonGia = DonGia * 1.1 WHERE DonGia < 50000;
-- Xóa duy nhất phiếu mượn mã 15 (tuyệt đối không bỏ quên WHERE!)
DELETE FROM MUONSACH WHERE MaPhieu = 15;
```
## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Quên `WHERE` trong `UPDATE` / `DELETE`:** Sẽ sửa hoặc xóa **toàn bộ các dòng** trong bảng!
- **⚠️ Nhập sai kiểu dữ liệu:** Cột giá tiền, điểm số, số lượng phải dùng **kiểu số** (`INT`, `DECIMAL`) để tính tổng/so sánh; cột tên, số điện thoại (có số 0 đầu) dùng **kiểu xâu kí tự** (`VARCHAR`).

## ⚡ Ghi nhớ trong 30 giây
1. Luôn tạo và nhập dữ liệu **bảng cha (chứa PK)** trước, **bảng con (chứa FK)** sau.
2. `AUTO_INCREMENT` tự động tăng cho khóa chính số nguyên.
3. Không dùng kiểu số cho SĐT/CCCD vì dễ mất số `0` ở đầu.$MD$
  WHERE slug = 'bai-1-ict-thiet-ke-va-khai-thac-csdl-quan-li';

  UPDATE public.lessons
  SET content_md = $MD$## 🎯 Mục tiêu bài học
- Sử dụng thành thạo các hàm tổng hợp **`COUNT`, `SUM`, `AVG`, `MAX`, `MIN`** kết hợp **`GROUP BY`** và **`HAVING`**.
- Kết nối nhiều bảng (`INNER JOIN`) để kết xuất báo cáo thống kê thực tế.

## 🗺️ Infographic Thứ tự thực thi 6 bước của truy vấn tổng hợp
![Infographic Sơ đồ ERD và Thứ tự thực thi 6 bước của câu lệnh SQL](/infographics/infographic-sql-erd-vi.svg)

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


## 🛠️ Thực hành 3 bài toán truy vấn thống kê SQL đầy đủ dạng

### 📘 Bài thực hành 1: Thống kê thư viện (`COUNT`, `GROUP BY`, `HAVING`)
```sql
-- Đếm số lượt mượn sách theo từng bạn đọc trong năm 2025, chỉ lấy bạn mượn >= 3 lượt
SELECT bd.MaBD, bd.HoTen, COUNT(ms.MaPhieu) AS SoLuotMuon
FROM BANDOC AS bd
INNER JOIN MUONSACH AS ms ON bd.MaBD = ms.MaBD
WHERE ms.NgayMuon >= '2025-01-01'
GROUP BY bd.MaBD, bd.HoTen
HAVING COUNT(ms.MaPhieu) >= 3
ORDER BY SoLuotMuon DESC;
```

### 📗 Bài thực hành 2: Thống kê điểm thi theo lớp (`AVG`, `MAX`, `MIN`)
```sql
-- Tính sĩ số, điểm TB, điểm cao nhất và thấp nhất môn Tin học của từng lớp
SELECT hs.Lop,
       COUNT(d.MaHS) AS SiSo,
       ROUND(AVG(d.DiemTin), 2) AS DiemTB,
       MAX(d.DiemTin) AS CaoNhat,
       MIN(d.DiemTin) AS ThapNhat
FROM HOCSINH AS hs
INNER JOIN DIEM AS d ON hs.MaHS = d.MaHS
GROUP BY hs.Lop
HAVING AVG(d.DiemTin) >= 7.5
ORDER BY DiemTB DESC;
```
**Kết quả mẫu:**
| Lop | SiSo | DiemTB | CaoNhat | ThapNhat |
| :--- | :---: | :---: | :---: | :---: |
| 12A1 | 42 | 8.65 | 10.0 | 6.75 |
| 12A2 | 40 | 8.10 | 9.5 | 6.25 |

### 📙 Bài thực hành 3: Thống kê doanh thu khách hàng (`SUM` trên tích 2 cột)
```sql
-- Tìm khách hàng có tổng tiền mua hàng > 5 000 000đ
SELECT kh.MaKH, kh.TenKH, SUM(ct.SoLuong * sp.GiaBan) AS TongChiTieu
FROM KHACHHANG AS kh
INNER JOIN HOADON     AS hd ON kh.MaKH = hd.MaKH
INNER JOIN CHITIET_HD AS ct ON hd.MaHD = ct.MaHD
INNER JOIN SANPHAM    AS sp ON ct.MaSP = sp.MaSP
GROUP BY kh.MaKH, kh.TenKH
HAVING SUM(ct.SoLuong * sp.GiaBan) > 5000000
ORDER BY TongChiTieu DESC;
```
## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Viết `WHERE SUM(ThanhTien) > 5000000`:** **SAI!** Mọi điều kiện chứa hàm tổng hợp (`COUNT`, `SUM`, `AVG`, `MAX`, `MIN`) bắt buộc phải đặt ở **`HAVING`**.

## ⚡ Ghi nhớ trong 30 giây
1. **5 hàm tổng hợp:** `COUNT` (đếm) · `SUM` (tổng) · `AVG` (trung bình) · `MAX` (lớn nhất) · `MIN` (nhỏ nhất).
2. **Thứ tự 6 bước:** `FROM/JOIN` → `WHERE` → `GROUP BY` → `HAVING` → `SELECT` → `ORDER BY`.$MD$
  WHERE slug = 'bai-2-ict-truy-van-thong-ke-khai-thac-csdl';

  UPDATE public.lessons
  SET content_md = $MD$## 🎯 Mục tiêu bài học
- Phân biệt điều kiện và cơ chế hoạt động của **Tìm kiếm tuần tự** và **Tìm kiếm nhị phân**.
- Xác định nhanh **độ phức tạp thời gian Big-O** của các thuật toán và đoạn chương trình cơ bản.

## 🗺️ Infographic Tìm kiếm nhị phân & Đồ thị Big-O
![Infographic Cơ chế chia đôi Tìm kiếm nhị phân O(log n) và Đồ thị tăng trưởng độ phức tạp Big-O](/infographics/infographic-algorithms-bigo-vi.svg)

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


## 🛠️ Thực hành chạy tay Tìm kiếm nhị phân & Đánh giá Big-O

### 📘 Bài thực hành 1: Chạy tay Tìm kiếm nhị phân trên `a = [2, 5, 8, 12, 16, 23, 38]`
| Trường hợp | Bước | `left` | `right` | `mid` | `a[mid]` | Kết luận bước |
| :--- | :---: | :---: | :---: | :---: | :---: | :--- |
| **Tìm `x = 23`** | 1 | 0 | 6 | 3 | 12 | `12 < 23` → dời `left = 4` |
| | 2 | 4 | 6 | 5 | **23** | **Tìm thấy tại chỉ số `5`** (2 bước) |
| **Tìm `x = 10`** | 1 | 0 | 6 | 3 | 12 | `12 > 10` → dời `right = 2` |
| | 2 | 0 | 2 | 1 | 5 | `5 < 10` → dời `left = 2` |
| | 3 | 2 | 2 | 2 | 8 | `8 < 10` → `left = 3 > right` → **Không thấy (-1)** |

### 📗 Bài thực hành 2: Xác định nhanh độ phức tạp Big-O của 3 đoạn mã
```python
# Đoạn 1: 2 vòng lặp NỐI TIẾP → O(n) + O(n) = O(n)
for i in range(n): print(i)
for j in range(n): print(j)

# Đoạn 2: 2 vòng lặp LỒNG NHAU → O(n) * O(n) = O(n²)
for i in range(n):
    for j in range(n):
        tong += 1

# Đoạn 3: Chia đôi biến k sau mỗi bước → O(log n)
k = n
while k > 1:
    k //= 2
```
## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Quên điều kiện mảng đã sắp xếp:** Tìm kiếm nhị phân cho kết quả **sai** nếu mảng đầu vào chưa có thứ tự.
- **⚠️ Nhầm quy tắc cộng và nhân Big-O:** Hai vòng lặp **nối tiếp** nhau → `O(n) + O(n) = O(n)`; hai vòng lặp **lồng** nhau → `O(n) × O(n) = O(n²)`.

## ⚡ Ghi nhớ trong 30 giây
1. Tìm kiếm nhị phân: **Mảng đã sắp xếp** + chia đôi liên tục → **`O(log n)`**.
2. Nối tiếp lấy **max**, lồng nhau lấy **tích**, bỏ **hằng số nhân**.$MD$
  WHERE slug = 'bai-1-cs-tim-kiem-nhi-phan-sap-xep-do-phuc-tap';

  UPDATE public.lessons
  SET content_md = $MD$## 🎯 Mục tiêu bài học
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


## 🛠️ Thực hành chạy tay 3 thuật toán Sắp xếp & 2 hàm Đệ quy

### 📘 Bài thực hành 1: So sánh trạng thái mảng `a = [5, 2, 8, 1, 4]` sau từng bước tăng dần
| Thuật toán | Sau bước 1 | Sau bước 2 | Nhận xét nhanh để khoanh trắc nghiệm |
| :--- | :--- | :--- | :--- |
| **Selection Sort (Chọn)** | `[1, 2, 8, 5, 4]` | `[1, 2, 8, 5, 4]` | 2 phần tử nhỏ nhất (`1, 2`) cố định ở **đầu mảng** |
| **Insertion Sort (Chèn)** | `[2, 5, 8, 1, 4]` | `[2, 5, 8, 1, 4]` | Đoạn đầu `a[0..2]` tăng dần tương đối với nhau |
| **Bubble Sort (Nổi bọt)** | `[2, 5, 1, 4, 8]` | `[2, 1, 4, 5, 8]` | 2 phần tử lớn nhất (`5, 8`) nổi về **cuối mảng** |

### 📗 Bài thực hành 2: Lần vết 2 hàm Đệ quy kinh điển
```python
# 1. Tính tổng S(n) = 1 + 2 + ... + n
def tong(n):
    if n == 1: return 1          # Điều kiện dừng
    return n + tong(n - 1)
# tong(4) = 4 + tong(3) = 4 + 3 + 2 + 1 = 10

# 2. Số Fibonacci: F(0)=0, F(1)=1, F(n)=F(n-1)+F(n-2)
def fib(n):
    if n <= 1: return n
    return fib(n - 1) + fib(n - 2)
# fib(5) = 5 (dãy: 0, 1, 1, 2, 3, 5)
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
3. Đệ quy luôn gồm 2 phần: **Điều kiện dừng** + **Bước gọi lại chính nó tiến về điểm dừng**.$MD$
  WHERE slug = 'bai-2-cs-cac-thuat-toan-sap-xep-va-de-quy';

  UPDATE public.lessons
  SET content_md = $MD$## 🎯 Mục tiêu bài học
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


## 🛠️ Thực hành Mảng 2 chiều, Stack/Queue và Thiết kế Test-case

### 📘 Bài thực hành 1: Duyệt Mảng 2 chiều tính tổng từng hàng & đường chéo chính
```python
a = [
    [1, 4, 7],
    [2, 5, 8],
    [3, 6, 9],
]
tong_cheo = sum(a[i][i] for i in range(len(a)))   # 1 + 5 + 9 = 15
tong_hang_1 = sum(a[1])                           # 2 + 5 + 8 = 15
print("Đường chéo:", tong_cheo, "| Hàng 1:", tong_hang_1)
```

### 📗 Bài thực hành 2: Mô phỏng Ngăn xếp (Stack – LIFO) vs Hàng đợi (Queue – FIFO)
```python
# Ngăn xếp (LIFO — vào sau ra trước)
stack = []
stack.append(10); stack.append(20); stack.append(30)
print(stack.pop())     # Lấy ra 30 (phần tử vào sau cùng)

# Hàng đợi (FIFO — vào trước ra trước)
queue = []
queue.append(10); queue.append(20); queue.append(30)
print(queue.pop(0))    # Lấy ra 10 (phần tử vào đầu tiên)
```

### 📙 Bài thực hành 3: Thiết kế bộ Test-case phủ biên cho hàm `binary_search(a, x)`
- `TC1: a = [], x = 5` *(mảng rỗng)* → `-1`
- `TC2: a = [2, 5, 9], x = 2` *(đầu mảng)* → `0`
- `TC3: a = [2, 5, 9], x = 9` *(cuối mảng)* → `2`
- `TC4: a = [2, 5, 9], x = 7` *(không có trong mảng)* → `-1`
## ⚡ Ghi nhớ trong 30 giây
1. **Stack = LIFO** (Vào sau ra trước) · **Queue = FIFO** (Vào trước ra trước).
2. **Mảng** truy cập `O(1)`; **Danh sách liên kết** truy cập `O(n)` nhưng chèn/xóa linh hoạt.
3. **Kiểm thử** chỉ phát hiện lỗi — **không chứng minh tính đúng tuyệt đối**.$MD$
  WHERE slug = 'bai-2-cs-thiet-ke-mo-dun-mang-2-chieu-kiem-thu';

  UPDATE public.lessons
  SET content_md = $MD$## 🎯 Mục tiêu bài học
- Nhận biết 4 kiểu dữ liệu cơ bản (**`int`, `float`, `str`, `bool`**) và chuyển đổi kiểu (`int()`, `float()`, `str()`).
- Phân biệt chuẩn các toán tử **`/`, `//`, `%`, `**`** và câu lệnh rẽ nhánh **`if – elif – else`**.

## 🗺️ Infographic Tổng hợp Lập trình Python cơ bản
![Infographic Tổng hợp cấu trúc điều khiển, vòng lặp range, chỉ số danh sách và hàm trong Python](/infographics/infographic-python-basics-vi.svg)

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


## 🛠️ Thực hành 3 bài mẫu Python cơ bản & chạy tay kiểm tra

### 📘 Bài thực hành 1: Phân biệt phép chia `/`, `//`, `%` và ép kiểu `input()`
```python
a, b = 17, 5
print(a / b)        # 3.4  (chia thực → kiểu float)
print(a // b)       # 3    (chia lấy phần nguyên → kiểu int)
print(a % b)        # 2    (chia lấy phần dư → kiểu int)
print("12" + "34")  # 1234 (nối 2 xâu vì chưa ép kiểu int!)
```

### 📗 Bài thực hành 2: Xếp loại học lực bằng `if – elif – else`
```python
diem = 7.8
if diem >= 8.0:
    kq = "Giỏi"
elif diem >= 6.5:
    kq = "Khá"      # Điều kiện 7.8 >= 6.5 ĐÚNG → chọn nhánh này và dừng!
else:
    kq = "Đạt"
print(kq)           # In ra: Khá
```

### 📙 Bài thực hành 3: Kiểm tra số chẵn chia hết cho 3
```python
n = 18
if n % 2 == 0 and n % 3 == 0:
    print("Chia hết cho 6")
else:
    print("Không thỏa mãn")
# Với n = 18: 18 % 2 == 0 (True) và 18 % 3 == 0 (True) → In ra: Chia hết cho 6
```
## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Quên ép kiểu sau `input()`:** `"12" + "34"` cho ra **`"1234"`** (nối xâu), muốn cộng số phải ép `int(input())`.
- **⚠️ Nhầm `=` (gán) với `==` (so sánh bằng):** Trong điều kiện `if` bắt buộc dùng `==`.

## ⚡ Ghi nhớ trong 30 giây
1. `input()` luôn trả về **`str`** · `/` luôn trả về **`float`**.
2. **`//`** = chia nguyên · **`%`** = chia dư · **`**`** = lũy thừa.
3. Python phân tách khối lệnh bằng **thụt lề (indentation)** sau dấu hai chấm **`:`**.$MD$
  WHERE slug = 'bai-1-cau-truc-dieu-khien-list-ham-python';

  UPDATE public.lessons
  SET content_md = $MD$## 🎯 Mục tiêu bài học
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


## 🛠️ Thực hành 3 bài mẫu Vòng lặp – Xâu – Danh sách có bảng chạy tay

### 📘 Bài thực hành 1: Tính tổng số lẻ với `for ... range()`
```python
s = 0
for i in range(1, 8, 2):   # i lần lượt là: 1, 3, 5, 7 (dừng trước 8)
    s += i
print(s)                   # 1 + 3 + 5 + 7 = 16
```

### 📗 Bài thực hành 2: Đếm số chữ số & tính tổng chữ số bằng `while`
```python
n, tong = 259, 0
while n > 0:
    tong += n % 10         # Vòng 1: +9 (n=25) | Vòng 2: +5 (n=2) | Vòng 3: +2 (n=0)
    n //= 10
print(tong)                # Kết quả: 16
```

### 📙 Bài thực hành 3: Thao tác Danh sách `list` & Xâu `str`
```python
ds = [6, 9, 7, 10]
ds.append(8)               # ds = [6, 9, 7, 10, 8]
print(ds[1:4])             # [9, 7, 10] (từ chỉ số 1 đến 3)
print(ds[-1], len(ds))     # 8 5

cau = "THPT Tran Phu"
tu = cau.split()           # ['THPT', 'Tran', 'Phu']
print(len(tu))             # 3 từ
```
## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Nhầm `range(1, 5)` chạy tới 5:** Sai! `range(a, b)` dừng ở **`b - 1`** (chỉ gồm `1, 2, 3, 4`).
- **⚠️ Xâu `str` là bất biến (immutable):** Không thể gán `s[0] = 'A'` (báo lỗi `TypeError`), trong khi `list` thì sửa được `a[0] = 9`.
- **⚠️ Gán `b = a` với danh sách:** `a` và `b` trỏ chung 1 vùng nhớ; muốn sao chép độc lập dùng `b = a[:]`.

## ⚡ Ghi nhớ trong 30 giây
1. Chỉ số Python bắt đầu từ **`0`**; chỉ số cuối là **`-1`** hoặc **`len(a) - 1`**.
2. `range(a, b)` và cắt lát `a[i:j]` đều **không lấy cận phải**.
3. Biết trước số lần lặp dùng **`for`**; chưa biết trước dùng **`while`**.$MD$
  WHERE slug = 'bai-2-vong-lap-xau-va-danh-sach-python';

  UPDATE public.lessons
  SET content_md = $MD$## 🎯 Mục tiêu bài học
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


## 🛠️ Thực hành 3 bài mẫu Hàm & Phạm vi biến hay gặp trong đề thi

### 📘 Bài thực hành 1: Hàm có tham số mặc định & `return`
```python
def tinh_tien(so_luong, don_gia=20000):
    return so_luong * don_gia

print(tinh_tien(3))          # Dùng don_gia mặc định 20000 → 60000
print(tinh_tien(3, 15000))   # Truyền đủ 2 đối số → 45000
```

### 📗 Bài thực hành 2: Hàm kiểm tra số nguyên tố
```python
def la_nguyen_to(n):
    if n < 2:
        return False
    for i in range(2, int(n ** 0.5) + 1):
        if n % i == 0:
            return False
    return True

print(la_nguyen_to(11), la_nguyen_to(12))   # True False
```

### 📙 Bài thực hành 3: Phân biệt Biến cục bộ vs `global` (Bẫy kinh điển!)
```python
x = 10
def khong_doi():
    x = 99           # Tạo biến CỤC BỘ mới, KHÔNG ảnh hưởng x bên ngoài
def co_doi():
    global x
    x = 50           # Khai báo global → sửa trực tiếp biến x bên ngoài

khong_doi()
print(x)             # Vẫn in ra: 10
co_doi()
print(x)             # Bây giờ in ra: 50
```
## ⚠️ Bẫy hay gặp trong đề thi
- **⚠️ Gọi `kq = ham_chi_co_print()`:** Hàm chỉ có `print()` mà không có `return` sẽ trả về **`None`**.
- **⚠️ Gán `x = 20` trong hàm mà không khai báo `global x`:** Python tạo một **biến cục bộ mới** tên `x`, biến toàn cục `x` bên ngoài **không thay đổi**.

## ⚡ Ghi nhớ trong 30 giây
1. Khai báo hàm bằng **`def ten_ham(tham_so):`**, trả giá trị bằng **`return`**.
2. Hàm không có `return` trả về **`None`**.
3. Muốn thay đổi biến toàn cục bên trong hàm cần khai báo **`global`**.$MD$
  WHERE slug = 'bai-3-ham-def-va-pham-vi-bien-python';

END $$;
