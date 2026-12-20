-- ============================================================================
-- 0035_expand_theory_10f_11f.sql
-- Viết lại, mở rộng nội dung lý thuyết (content_md) của:
--   * Chủ đề 10-F (Lập trình Python, 4 bài): giải thích lại từ đầu, ví dụ có bảng
--     chạy tay, and/or/not, lỗi thường gặp, câu tự kiểm tra và tóm tắt.
--   * Chủ đề 11-F (CSDL, 6 bài): dùng xuyên suốt 3 CSDL ví dụ, mỗi CSDL 3 bảng:
--     QuanLiHocTap (LOP, HOCSINH, DIEM), ThuVien (BANDOC, SACH, MUONSACH),
--     AmNhac (NHACSI, BANNHAC, BANTHUAM); kèm hình bảng public/infographics/csdl-*.svg.
-- Chỉ cập nhật content_md theo slug; không đổi câu hỏi, đáp án hay cấu trúc bảng.
-- Chạy lại nhiều lần an toàn (idempotent).
-- ============================================================================
DO $do$
DECLARE
  v_count integer;
BEGIN
  UPDATE public.lessons SET content_md = $MD$## 🎯 Mục tiêu bài học
Sau bài này, em cần:
- Hiểu **biến** là gì, đặt tên biến đúng quy tắc và dùng **lệnh gán** `=`.
- Nhận biết 4 kiểu dữ liệu cơ bản **`int`, `float`, `str`, `bool`** và chuyển đổi kiểu bằng `int()`, `float()`, `str()`.
- Dùng đúng **`input()`** để nhập và **`print()`** để xuất dữ liệu.
- Tính đúng các biểu thức với toán tử số học **`+ - * / // % **`**, toán tử so sánh và toán tử logic **`and`, `or`, `not`**.
- Viết được câu lệnh rẽ nhánh **`if`**, **`if – else`**, **`if – elif – else`** với thụt lề chuẩn.

> 💬 **Lời khuyên:** Phần này em đã học từ lớp 10, nhưng đề thi tốt nghiệp vẫn hỏi rất nhiều câu "cho đoạn chương trình, hỏi kết quả in ra". Đọc kĩ từng ví dụ và **tự chạy tay** trước khi xem đáp án nhé.

## 🗺️ Infographic Tổng hợp Lập trình Python cơ bản
![Infographic Tổng hợp cấu trúc điều khiển, vòng lặp range, chỉ số danh sách và hàm trong Python](/infographics/infographic-python-basics-vi.svg)

## 1️⃣ Biến và lệnh gán

### Biến là gì?
**Biến** là một "chiếc hộp" có tên dùng để lưu giá trị trong bộ nhớ khi chương trình chạy. Trong Python, biến được tạo ra **ngay khi ta gán giá trị lần đầu**, không cần khai báo trước kiểu dữ liệu.

```python
ten = "An"        # biến ten lưu một xâu kí tự
tuoi = 17         # biến tuoi lưu một số nguyên
diem_tb = 8.25    # biến diem_tb lưu một số thực
```

### Lệnh gán `=`
Cú pháp: `<tên biến> = <biểu thức>`. Python **tính biểu thức bên phải trước**, rồi mới cất kết quả vào biến bên trái.

```python
x = 5
x = x + 3     # Lấy x cũ (5) cộng 3 được 8, rồi gán lại vào x
print(x)      # 8
```
> ⚠️ Dấu `=` trong lập trình là **gán**, không phải "bằng nhau" như trong Toán. Câu `x = x + 3` hoàn toàn hợp lệ.

**Các cách gán hay gặp:**
| Cách viết | Ý nghĩa | Ví dụ |
| :--- | :--- | :--- |
| Gán nhiều biến cùng lúc | Gán lần lượt từ trái sang phải | `a, b = 3, 7` → `a = 3`, `b = 7` |
| Gán cùng một giá trị | Nhiều biến nhận chung giá trị | `x = y = 0` |
| Đổi chỗ 2 biến | Không cần biến tạm | `a, b = b, a` |
| Gán kết hợp | Viết tắt của `x = x + 2` | `x += 2` (tương tự `-=`, `*=`, `//=`, `%=`) |

### Quy tắc đặt tên biến
- Chỉ gồm **chữ cái (a–z, A–Z), chữ số (0–9) và dấu gạch dưới `_`**.
- **Không được bắt đầu bằng chữ số** và **không chứa dấu cách**.
- **Không trùng từ khóa** của Python như `if`, `for`, `while`, `def`, `True`, `and`, `or`, `not`...
- **Phân biệt chữ hoa và chữ thường:** `Diem` và `diem` là **hai biến khác nhau**.

| Tên biến | Hợp lệ? | Lí do |
| :--- | :--- | :--- |
| `diem_toan` | ✅ | Đúng quy tắc |
| `_dem` | ✅ | Được bắt đầu bằng `_` |
| `lop12a1` | ✅ | Chữ số không đứng đầu |
| `12a1` | ❌ | Bắt đầu bằng chữ số |
| `diem toan` | ❌ | Có dấu cách |
| `for` | ❌ | Trùng từ khóa |
| `tong-so` | ❌ | Chứa dấu `-` (Python hiểu là phép trừ) |

## 2️⃣ Bốn kiểu dữ liệu cơ bản

| Kiểu | Tên gọi | Ví dụ giá trị | Ghi chú |
| :--- | :--- | :--- | :--- |
| `int` | Số nguyên | `17`, `-5`, `0` | Không có phần thập phân |
| `float` | Số thực | `8.25`, `3.0`, `-0.5` | Có dấu chấm thập phân (**dùng dấu chấm, không dùng dấu phẩy**) |
| `str` | Xâu kí tự | `"Tin học"`, `'A'`, `"123"` | Đặt trong cặp nháy đơn `' '` hoặc nháy kép `" "` |
| `bool` | Logic | `True`, `False` | Viết hoa chữ cái đầu; là kết quả của phép so sánh |

Dùng hàm **`type()`** để biết kiểu của một giá trị:
```python
print(type(5))       # <class 'int'>
print(type(5.0))     # <class 'float'>
print(type("5"))     # <class 'str'>   ← có dấu nháy nên là xâu!
print(type(5 > 3))   # <class 'bool'>
```

### Chuyển đổi kiểu dữ liệu
| Hàm | Tác dụng | Ví dụ | Kết quả |
| :--- | :--- | :--- | :--- |
| `int(x)` | Đổi sang số nguyên (**cắt bỏ phần thập phân**, không làm tròn) | `int(3.9)` · `int("12")` | `3` · `12` |
| `float(x)` | Đổi sang số thực | `float(7)` · `float("2.5")` | `7.0` · `2.5` |
| `str(x)` | Đổi sang xâu | `str(2025)` | `"2025"` |

> ⚠️ `int("3.5")` **báo lỗi `ValueError`** vì xâu `"3.5"` không phải số nguyên. Muốn đổi phải viết `int(float("3.5"))` → `3`.

## 3️⃣ Nhập và xuất dữ liệu

### Lệnh `input()` – nhập từ bàn phím
```python
ten = input("Nhập tên của em: ")   # Dòng chữ trong ngoặc là lời nhắc
```
**Điều quan trọng nhất:** `input()` **luôn trả về kiểu `str`**, kể cả khi em gõ số. Vì vậy muốn tính toán phải **ép kiểu**:

```python
a = input()          # Gõ 12 → a = "12" (xâu)
b = input()          # Gõ 34 → b = "34" (xâu)
print(a + b)         # 1234  ← NỐI XÂU, không phải cộng số!

a = int(input())     # Gõ 12 → a = 12 (số nguyên)
b = int(input())     # Gõ 34 → b = 34
print(a + b)         # 46
```
Nhập **nhiều số trên một dòng** (cách nhau dấu cách):
```python
a, b = map(int, input().split())   # Gõ: 5 8 → a = 5, b = 8
```

### Lệnh `print()` – xuất ra màn hình
```python
x = 7
print("Giá trị x là", x)            # Giá trị x là 7   (mặc định cách nhau 1 dấu cách)
print(1, 2, 3, sep="-")             # 1-2-3            (sep: kí tự ngăn cách)
print("Tin", end=" ")               # end: kí tự in cuối (mặc định là xuống dòng)
print("học")                        # → cả 2 lệnh in trên cùng 1 dòng: Tin học
print(f"Bình phương của {x} là {x**2}")   # f-string: Bình phương của 7 là 49
```

## 4️⃣ Toán tử và biểu thức

### Toán tử số học
| Toán tử | Ý nghĩa | Ví dụ | Kết quả |
| :--- | :--- | :--- | :--- |
| `+` `-` `*` | Cộng, trừ, nhân | `7 * 2` | `14` |
| `/` | Chia thực | `7 / 2` · `6 / 2` | `3.5` · `3.0` *(**luôn ra `float`**)* |
| `//` | Chia lấy phần nguyên | `7 // 2` | `3` |
| `%` | Chia lấy phần dư | `7 % 2` | `1` |
| `**` | Lũy thừa | `2 ** 3` | `8` |

**Ứng dụng của `//` và `%` (rất hay thi):**
- Kiểm tra **chẵn/lẻ**: `n % 2 == 0` là chẵn, `n % 2 == 1` (hoặc `!= 0`) là lẻ.
- Kiểm tra **chia hết**: `n % k == 0` nghĩa là n chia hết cho k.
- Lấy **chữ số hàng đơn vị**: `n % 10` (vd `257 % 10 = 7`).
- **Bỏ chữ số cuối**: `n // 10` (vd `257 // 10 = 25`).
- Đổi giây: `t = 3725` → `t // 3600 = 1` giờ, `t % 3600 // 60 = 2` phút, `t % 60 = 5` giây.

### Thứ tự ưu tiên của phép toán (từ cao đến thấp)
1. Dấu ngoặc `( )`
2. Lũy thừa `**`
3. Nhân, chia: `*`, `/`, `//`, `%` *(cùng mức, tính từ trái sang phải)*
4. Cộng, trừ: `+`, `-`
5. So sánh: `<`, `>`, `<=`, `>=`, `==`, `!=`
6. `not` → `and` → `or`

```python
print(2 + 3 * 4)       # 14   (nhân trước)
print((2 + 3) * 4)     # 20   (ngoặc trước)
print(10 - 4 // 3)     # 9    (4 // 3 = 1, rồi 10 - 1)
print(2 ** 3 ** 2)     # 512  (lũy thừa tính từ PHẢI sang trái: 3**2 = 9, 2**9 = 512)
```

### Toán tử so sánh – kết quả luôn là `True` hoặc `False`
| Toán tử | Ý nghĩa | Ví dụ | Kết quả |
| :--- | :--- | :--- | :--- |
| `==` | Bằng | `5 == 5` | `True` |
| `!=` | Khác | `5 != 3` | `True` |
| `<`, `>` | Nhỏ hơn, lớn hơn | `3 > 7` | `False` |
| `<=`, `>=` | Nhỏ hơn hoặc bằng, lớn hơn hoặc bằng | `5 >= 5` | `True` |

### Toán tử logic `and`, `or`, `not`
Dùng để **kết hợp nhiều điều kiện**.

| A | B | `A and B` | `A or B` | `not A` |
| :---: | :---: | :---: | :---: | :---: |
| `True` | `True` | `True` | `True` | `False` |
| `True` | `False` | `False` | `True` | `False` |
| `False` | `True` | `False` | `True` | `True` |
| `False` | `False` | `False` | `False` | `True` |

> 🧠 **Mẹo nhớ:** `and` = "**và**" → chỉ đúng khi **tất cả** đều đúng. `or` = "**hoặc**" → chỉ sai khi **tất cả** đều sai. `not` = **đảo ngược**.

```python
x = 15
print(x > 10 and x < 20)     # True  (cả hai đều đúng)
print(x % 2 == 0 or x > 12)  # True  (vế sau đúng là đủ)
print(not (x > 10))          # False
print(10 < x < 20)           # True  (Python cho phép viết so sánh nối liền)
```
**Ví dụ điều kiện hay gặp:**
- Điểm hợp lệ: `0 <= diem <= 10` (hoặc `diem >= 0 and diem <= 10`).
- Năm nhuận: `(nam % 4 == 0 and nam % 100 != 0) or nam % 400 == 0`.
- Kí tự là nguyên âm: `c in "aeiou"`.

## 5️⃣ Cấu trúc rẽ nhánh

Rẽ nhánh giúp chương trình **chọn việc để làm tùy theo điều kiện đúng hay sai**.

### Dạng 1: `if` (dạng thiếu)
```python
if <điều kiện>:
    <khối lệnh>      # chỉ chạy khi điều kiện ĐÚNG
```
### Dạng 2: `if – else` (dạng đủ)
```python
if <điều kiện>:
    <khối lệnh 1>    # chạy khi điều kiện ĐÚNG
else:
    <khối lệnh 2>    # chạy khi điều kiện SAI
```
### Dạng 3: `if – elif – else` (nhiều nhánh)
```python
if <điều kiện 1>:
    <khối lệnh 1>
elif <điều kiện 2>:
    <khối lệnh 2>
else:
    <khối lệnh 3>    # khi TẤT CẢ điều kiện phía trên đều sai
```
**Cách Python thực hiện:** kiểm tra các điều kiện **lần lượt từ trên xuống**; gặp điều kiện **đúng đầu tiên** thì chạy khối lệnh đó và **bỏ qua toàn bộ các nhánh còn lại**.

### Quy tắc viết bắt buộc
- Cuối dòng `if`, `elif`, `else` phải có **dấu hai chấm `:`**.
- Khối lệnh bên trong phải **thụt lề** (thường là **4 dấu cách**) và các lệnh cùng khối phải thụt lề **bằng nhau**.
- `else` **không** có điều kiện đi kèm.

## 🔍 Ví dụ minh họa có chạy tay

### Ví dụ 1: Xếp loại học lực
```python
diem = 7.8
if diem >= 8.0:
    kq = "Giỏi"
elif diem >= 6.5:
    kq = "Khá"
elif diem >= 5.0:
    kq = "Trung bình"
else:
    kq = "Yếu"
print(kq)
```
**Chạy tay:** `7.8 >= 8.0`? **Sai** → xuống `elif`. `7.8 >= 6.5`? **Đúng** → `kq = "Khá"`, **dừng**, không xét nhánh `5.0` nữa. In ra **`Khá`**.

> 💡 Vì sao nhánh `elif diem >= 6.5` không cần viết `diem < 8.0`? Vì nếu chạy được tới đó thì chắc chắn điều kiện trước (`diem >= 8.0`) đã sai.

### Ví dụ 2: Tìm số lớn nhất trong 3 số
```python
a, b, c = 4, 9, 6
ln = a               # Giả sử a lớn nhất
if b > ln:
    ln = b           # 9 > 4 → ln = 9
if c > ln:
    ln = c           # 6 > 9? Sai → giữ nguyên
print("Lớn nhất:", ln)   # Lớn nhất: 9
```
Lưu ý: ở đây dùng **hai lệnh `if` độc lập** (không phải `elif`) vì phải so sánh cả b và c.

### Ví dụ 3: Kiểm tra năm nhuận
```python
nam = 1900
if (nam % 4 == 0 and nam % 100 != 0) or nam % 400 == 0:
    print("Năm nhuận")
else:
    print("Không nhuận")
```
**Chạy tay với `nam = 1900`:** `1900 % 4 == 0` → True; `1900 % 100 != 0` → False ⇒ vế trong ngoặc là `True and False = False`. `1900 % 400 == 0` → False. Cả biểu thức: `False or False = False` ⇒ in **`Không nhuận`**.

### Ví dụ 4: Giải phương trình bậc nhất `ax + b = 0`
```python
a, b = 0, 5
if a != 0:
    print("Nghiệm x =", -b / a)
elif b == 0:
    print("Vô số nghiệm")
else:
    print("Vô nghiệm")     # a = 0, b = 5 → in ra: Vô nghiệm
```

### Ví dụ 5: Phép chia với số âm (bẫy nâng cao)
```python
print(-7 // 2)    # -4  (làm tròn XUỐNG về phía âm vô cùng, không phải -3)
print(-7 % 2)     # 1   (vì -7 = 2 * (-4) + 1)
print(int(-3.7))  # -3  (int() cắt bỏ phần thập phân)
```

## ⚠️ Lỗi thường gặp và bẫy đề thi
| Lỗi / Bẫy | Viết sai | Viết đúng |
| :--- | :--- | :--- |
| Quên ép kiểu sau `input()` | `a = input()` rồi `a + 1` → **TypeError** | `a = int(input())` |
| Nhầm `=` với `==` trong điều kiện | `if x = 5:` → **SyntaxError** | `if x == 5:` |
| Quên dấu `:` | `if x > 0` | `if x > 0:` |
| Thụt lề không đều | Lệnh trong khối lệch nhau → **IndentationError** | Thụt đều 4 dấu cách |
| Viết `else if` | `else if x > 0:` | `elif x > 0:` |
| Viết `true`/`false` thường | `x = true` → **NameError** | `x = True` |
| Dùng dấu phẩy cho số thực | `x = 2,5` (tạo ra bộ 2 giá trị) | `x = 2.5` |
| Nghĩ `/` cho số nguyên | `6 / 2` ra `3` | `6 / 2` ra **`3.0`** (float) |
| Nghĩ `int()` làm tròn | `int(3.9)` ra `4` | `int(3.9)` ra **`3`**; làm tròn dùng `round(3.9)` → `4` |
| Viết `0 < x and < 10` | Sai cú pháp | `0 < x and x < 10` hoặc `0 < x < 10` |

## 📝 Tự kiểm tra nhanh (làm xong rồi mới xem đáp án)
1. `print(17 // 5, 17 % 5, 17 / 5)` in ra gì?
2. Biểu thức `not (3 > 2) or 5 % 2 == 1` có giá trị gì?
3. Tên biến nào **không** hợp lệ: `so_hs`, `2so`, `_x`, `hoTen`?
4. Với `x = int(input())` và người dùng gõ `8`, đoạn sau in gì?
```python
if x % 2 == 0 and x > 5:
    print("A")
elif x > 5:
    print("B")
else:
    print("C")
```

**Đáp án:** 1) `3 2 3.4` · 2) `not True or True` = `False or True` = **`True`** · 3) **`2so`** (bắt đầu bằng chữ số) · 4) `8 % 2 == 0` đúng và `8 > 5` đúng → in **`A`** (không xét tiếp nhánh `elif`).

## ⚡ Tóm tắt – Ghi nhớ trong 30 giây
1. Biến tạo khi gán `=`; tên **không bắt đầu bằng số**, **không dấu cách**, **phân biệt hoa thường**.
2. 4 kiểu: `int`, `float`, `str`, `bool`. **`input()` luôn trả về `str`** → nhớ ép kiểu.
3. `/` luôn ra **`float`** · `//` chia nguyên · `%` chia dư · `**` lũy thừa. `int()` **cắt** chứ không làm tròn.
4. `and` đúng khi **tất cả** đúng · `or` sai khi **tất cả** sai · `not` đảo ngược.
5. `if – elif – else`: xét từ trên xuống, gặp điều kiện đúng **đầu tiên** thì chạy rồi **dừng**. Luôn có **`:`** và **thụt lề**.
$MD$
  WHERE slug = 'bai-1-cau-truc-dieu-khien-list-ham-python';
  GET DIAGNOSTICS v_count = ROW_COUNT;
  IF v_count <> 1 THEN RAISE EXCEPTION 'Không tìm thấy bài học %', 'bai-1-cau-truc-dieu-khien-list-ham-python'; END IF;
  UPDATE public.lessons SET content_md = $MD$## 🎯 Mục tiêu bài học
Sau bài này, em cần:
- Hiểu **vì sao cần vòng lặp** và phân biệt khi nào dùng **`for`**, khi nào dùng **`while`**.
- Liệt kê chính xác các giá trị do **`range()`** sinh ra (kể cả bước âm).
- **Chạy tay (lần vết)** một vòng lặp bằng bảng giá trị để tìm kết quả in ra.
- Thao tác được với **xâu kí tự (`str`)**: chỉ số dương/âm, `len()`, cắt lát, nối xâu, duyệt từng kí tự.
- Thao tác được với **danh sách (`list`)**: tạo, truy cập, sửa phần tử, `append()`, duyệt danh sách, tính tổng/đếm/tìm lớn nhất.

> 💬 **Lời khuyên:** Đây là phần **ra đề nhiều nhất** trong chủ đề lập trình. Bí quyết duy nhất là **chạy tay cẩn thận bằng bảng**. Đừng nhẩm vội!

## 1️⃣ Vì sao cần vòng lặp?
Giả sử cần in các số từ 1 đến 100. Viết 100 lệnh `print()` thì quá dài. **Vòng lặp** cho phép **lặp lại một khối lệnh nhiều lần** chỉ với vài dòng:
```python
for i in range(1, 101):
    print(i)
```
Python có 2 loại vòng lặp:
| Loại | Dùng khi | Ví dụ tình huống |
| :--- | :--- | :--- |
| **`for`** | **Biết trước** số lần lặp, hoặc duyệt qua từng phần tử của dãy | In 10 số đầu, duyệt từng học sinh trong danh sách |
| **`while`** | **Chưa biết trước** số lần lặp, lặp **khi điều kiện còn đúng** | Nhập đến khi đúng mật khẩu, tách chữ số của một số |

## 2️⃣ Hàm `range()` – sinh dãy số cho vòng `for`

| Cách viết | Ý nghĩa | Dãy sinh ra |
| :--- | :--- | :--- |
| `range(n)` | Từ `0` đến `n - 1` | `range(5)` → `0, 1, 2, 3, 4` |
| `range(a, b)` | Từ `a` đến `b - 1` | `range(2, 6)` → `2, 3, 4, 5` |
| `range(a, b, k)` | Từ `a`, mỗi lần cộng `k`, **dừng trước** `b` | `range(1, 10, 3)` → `1, 4, 7` |
| `range(a, b, -k)` | Bước âm: **đếm ngược**, dừng trước `b` | `range(10, 0, -3)` → `10, 7, 4, 1` |

> 🧠 **Quy tắc vàng:** `range` **luôn lấy số đầu, không bao giờ lấy số cuối** (cận phải).

**Số phần tử** của `range(a, b)` (bước 1) là **`b - a`**. Ví dụ `range(3, 10)` có `10 - 3 = 7` số.

**Các trường hợp dễ nhầm:**
- `range(5, 1)` → **dãy rỗng** (bước mặc định +1 mà 5 đã lớn hơn 1) → vòng lặp không chạy lần nào.
- `range(1, 10, 2)` → `1, 3, 5, 7, 9` (các số lẻ từ 1 đến 9).
- `range(0, 10, 2)` → `0, 2, 4, 6, 8` (không có 10).
- `range(5, 0, -1)` → `5, 4, 3, 2, 1` (không có 0).

## 3️⃣ Vòng lặp `for`

### Cú pháp
```python
for <biến> in <dãy giá trị>:
    <khối lệnh lặp>        # thụt lề 4 dấu cách
```
Mỗi lần lặp, **biến lần lượt nhận một giá trị** trong dãy, rồi khối lệnh được thực hiện. Hết dãy thì vòng lặp dừng.

`<dãy giá trị>` có thể là: `range(...)`, một **xâu** (duyệt từng kí tự), hoặc một **danh sách** (duyệt từng phần tử).

### Kĩ thuật chạy tay bằng bảng (lần vết)
```python
s = 0
for i in range(1, 6):
    s = s + i
print(s)
```
| Lần lặp | `i` | `s` trước | `s = s + i` |
| :---: | :---: | :---: | :---: |
| 1 | 1 | 0 | 1 |
| 2 | 2 | 1 | 3 |
| 3 | 3 | 3 | 6 |
| 4 | 4 | 6 | 10 |
| 5 | 5 | 10 | 15 |
➡️ In ra **`15`** (tổng 1 + 2 + 3 + 4 + 5).

### 4 mẫu bài toán kinh điển với vòng lặp
**Mẫu 1 – Tính tổng (biến tích lũy bắt đầu bằng 0):**
```python
tong = 0
for i in range(1, n + 1):   # n + 1 để lấy được cả n
    tong += i
```
**Mẫu 2 – Tính tích / giai thừa (biến tích lũy bắt đầu bằng 1):**
```python
gt = 1                      # Bắt đầu bằng 1, KHÔNG phải 0 (nhân với 0 luôn ra 0)
for i in range(1, 6):
    gt *= i
print(gt)                   # 5! = 120
```
**Mẫu 3 – Đếm số thỏa mãn điều kiện:**
```python
dem = 0
for i in range(1, 21):
    if i % 3 == 0:          # chia hết cho 3
        dem += 1
print(dem)                  # 3, 6, 9, 12, 15, 18 → 6
```
**Mẫu 4 – Tìm giá trị lớn nhất:**
```python
a = [7, 3, 12, 5]
ln = a[0]                   # Giả sử phần tử đầu là lớn nhất
for x in a:
    if x > ln:
        ln = x
print(ln)                   # 12
```

## 4️⃣ Vòng lặp `while`

### Cú pháp
```python
while <điều kiện>:
    <khối lệnh lặp>
```
**Cách hoạt động:** kiểm tra điều kiện → nếu **đúng** thì chạy khối lệnh rồi **quay lại kiểm tra**; nếu **sai** thì thoát vòng lặp. Nếu ngay lần đầu điều kiện đã sai thì khối lệnh **không chạy lần nào**.

### Ví dụ: Tính tổng các chữ số của một số
```python
n = 2507
tong = 0
while n > 0:
    tong += n % 10      # cộng chữ số hàng đơn vị
    n = n // 10         # bỏ chữ số hàng đơn vị
print(tong)
```
| Lần lặp | `n` (đầu vòng) | `n % 10` | `tong` | `n // 10` |
| :---: | :---: | :---: | :---: | :---: |
| 1 | 2507 | 7 | 7 | 250 |
| 2 | 250 | 0 | 7 | 25 |
| 3 | 25 | 5 | 12 | 2 |
| 4 | 2 | 2 | 14 | 0 |
| — | 0 | *(điều kiện `0 > 0` sai → dừng)* | | |
➡️ In ra **`14`** (2 + 5 + 0 + 7). Vòng lặp chạy **4 lần** (đúng bằng số chữ số).

### Ví dụ: Tìm số nhỏ nhất thỏa mãn điều kiện
```python
# Tìm n nhỏ nhất để 1 + 2 + ... + n > 20
s, n = 0, 0
while s <= 20:
    n += 1
    s += n
print(n, s)          # 6 21   (1+2+3+4+5 = 15 ≤ 20; thêm 6 được 21 > 20)
```

> ⚠️ **Vòng lặp vô hạn:** Nếu quên lệnh làm thay đổi biến trong điều kiện (vd quên `n = n // 10`), điều kiện luôn đúng và chương trình **chạy mãi không dừng**.

### So sánh `for` và `while`
```python
# Cùng in 1, 2, 3, 4, 5
for i in range(1, 6):        # for: range tự tăng i
    print(i)

i = 1                        # while: phải tự khởi tạo
while i <= 5:                #        tự kiểm tra
    print(i)
    i += 1                   #        và tự tăng biến
```

## 5️⃣ Xâu kí tự (`str`)

### Chỉ số (vị trí) của kí tự
Mỗi kí tự trong xâu có một **chỉ số**. Chỉ số **dương bắt đầu từ 0** (tính từ trái), chỉ số **âm bắt đầu từ -1** (tính từ phải).
```text
 s =       "  P   y   t   h   o   n  "
 Chỉ số dương:  0   1   2   3   4   5
 Chỉ số âm:    -6  -5  -4  -3  -2  -1
```
| Biểu thức | Kết quả | Giải thích |
| :--- | :--- | :--- |
| `len(s)` | `6` | Số kí tự (kể cả dấu cách nếu có) |
| `s[0]` | `"P"` | Kí tự đầu tiên |
| `s[-1]` | `"n"` | Kí tự cuối cùng (= `s[len(s) - 1]`) |
| `s[2]` | `"t"` | Kí tự thứ **3** (chỉ số 2) |
| `s[6]` | **IndexError** | Chỉ số lớn nhất chỉ là `5` |

### Cắt lát (slicing) `s[a:b:k]`
Lấy các kí tự **từ chỉ số `a` đến trước `b`**, bước nhảy `k` (giống quy tắc của `range`).
| Biểu thức | Kết quả | Cách nhớ |
| :--- | :--- | :--- |
| `s[1:4]` | `"yth"` | Chỉ số 1, 2, 3 |
| `s[:3]` | `"Pyt"` | Bỏ trống `a` = từ đầu → 3 kí tự đầu |
| `s[3:]` | `"hon"` | Bỏ trống `b` = đến hết |
| `s[-3:]` | `"hon"` | 3 kí tự cuối |
| `s[::2]` | `"Pto"` | Cách 1 lấy 1 (chỉ số 0, 2, 4) |
| `s[::-1]` | `"nohtyP"` | **Đảo ngược xâu** |

### Các phép toán với xâu
| Phép toán | Ví dụ | Kết quả |
| :--- | :--- | :--- |
| Nối xâu `+` | `"Tin" + " " + "học"` | `"Tin học"` |
| Lặp xâu `*` | `"ab" * 3` | `"ababab"` |
| Kiểm tra xâu con `in` | `"ho" in "Python"` | `True` |
| So sánh `==` | `"abc" == "ABC"` | `False` (phân biệt hoa thường) |

### Duyệt xâu
```python
s = "Ha Noi"
# Cách 1: duyệt trực tiếp từng kí tự
for c in s:
    print(c, end="|")        # H|a| |N|o|i|

# Cách 2: duyệt theo chỉ số
for i in range(len(s)):
    print(i, s[i])           # 0 H, 1 a, 2  , 3 N, ...
```
**Ví dụ: Đếm số chữ `a` trong xâu**
```python
s = "banana"
dem = 0
for c in s:
    if c == "a":
        dem += 1
print(dem)                   # 3
```

> ⚠️ **Xâu là bất biến (immutable):** **không thể sửa** từng kí tự. Lệnh `s[0] = "h"` báo lỗi **TypeError**. Muốn "sửa" phải tạo xâu mới: `s = "h" + s[1:]`.

## 6️⃣ Danh sách (`list`)

### Tạo danh sách và truy cập phần tử
Danh sách là **dãy các giá trị** đặt trong ngoặc vuông `[ ]`, cách nhau dấu phẩy. Các phần tử có thể **khác kiểu nhau**.
```python
diem = [8, 6.5, 9, 7]
rong = []                        # danh sách rỗng
hon_hop = [1, "An", True, 2.5]   # khác kiểu vẫn được
so = list(range(1, 6))           # [1, 2, 3, 4, 5]
```
Chỉ số và cắt lát **giống hệt xâu**:
| Biểu thức (với `a = [10, 20, 30, 40, 50]`) | Kết quả |
| :--- | :--- |
| `a[0]`, `a[-1]` | `10`, `50` |
| `len(a)` | `5` |
| `a[1:3]` | `[20, 30]` |
| `a[:2]`, `a[3:]` | `[10, 20]`, `[40, 50]` |
| `a[::-1]` | `[50, 40, 30, 20, 10]` |
| `30 in a` | `True` |
| `sum(a)`, `max(a)`, `min(a)` | `150`, `50`, `10` |

### Khác biệt lớn nhất so với xâu: danh sách **sửa được**
```python
a = [10, 20, 30]
a[1] = 99          # Sửa phần tử chỉ số 1
print(a)           # [10, 99, 30]
a.append(40)       # Thêm 40 vào CUỐI danh sách
print(a)           # [10, 99, 30, 40]
print(a + [1, 2])  # [10, 99, 30, 40, 1, 2]  (nối danh sách)
print([0] * 3)     # [0, 0, 0]               (tạo danh sách 3 số 0)
```

### Duyệt danh sách – 2 cách
```python
a = [4, 7, 2, 9]
# Cách 1: duyệt theo PHẦN TỬ – dùng khi chỉ cần đọc giá trị
for x in a:
    print(x)

# Cách 2: duyệt theo CHỈ SỐ – dùng khi cần biết vị trí hoặc cần SỬA phần tử
for i in range(len(a)):
    a[i] = a[i] * 2
print(a)           # [8, 14, 4, 18]
```
> ⚠️ Viết `for x in a: x = x * 2` **không làm thay đổi** danh sách `a`, vì `x` chỉ là bản sao giá trị. Muốn sửa phải dùng chỉ số `a[i]`.

### Nhập danh sách từ bàn phím
```python
# Gõ trên một dòng: 5 8 7 10
a = list(map(int, input().split()))   # a = [5, 8, 7, 10]

# Hoặc nhập lần lượt n số
n = int(input())
a = []
for i in range(n):
    a.append(int(input()))
```

### Bẫy "gán danh sách": `b = a` không phải là sao chép
```python
a = [1, 2, 3]
b = a          # b và a cùng trỏ vào MỘT danh sách
b[0] = 100
print(a)       # [100, 2, 3]  ← a cũng bị đổi!

c = a[:]       # Sao chép thật sự (hoặc c = a.copy())
c[0] = 5
print(a)       # [100, 2, 3]  ← a không đổi
```

## 🔍 Ví dụ tổng hợp có chạy tay

### Ví dụ 1: Đếm học sinh đạt điểm giỏi và tính điểm trung bình
```python
diem = [5, 8, 7, 10, 6]
dem = 0
tong = 0
for x in diem:
    tong += x
    if x >= 8:
        dem += 1
print("Số HS giỏi:", dem)
print("Điểm TB:", tong / len(diem))
```
| `x` | `tong` | `x >= 8`? | `dem` |
| :---: | :---: | :---: | :---: |
| 5 | 5 | Sai | 0 |
| 8 | 13 | Đúng | 1 |
| 7 | 20 | Sai | 1 |
| 10 | 30 | Đúng | 2 |
| 6 | 36 | Sai | 2 |
➡️ In ra `Số HS giỏi: 2` và `Điểm TB: 7.2` (36 / 5).

### Ví dụ 2: Vòng lặp với bước nhảy
```python
s = 0
for i in range(10, 0, -3):
    s += i
print(s)
```
`i` nhận lần lượt `10, 7, 4, 1` → `s = 10 + 7 + 4 + 1 = 22`. In ra **`22`**.

### Ví dụ 3: Kiểm tra xâu đối xứng (palindrome)
```python
s = "level"
if s == s[::-1]:
    print("Đối xứng")
else:
    print("Không đối xứng")
```
`s[::-1]` = `"level"` bằng `s` → in **`Đối xứng`**.

### Ví dụ 4: Tìm vị trí phần tử lớn nhất
```python
a = [3, 9, 2, 9, 5]
vt = 0
for i in range(1, len(a)):
    if a[i] > a[vt]:
        vt = i
print(vt)
```
`i = 1`: `9 > 3` → `vt = 1`. `i = 2`: `2 > 9` sai. `i = 3`: `9 > 9` **sai** (dùng `>` chứ không phải `>=`). `i = 4`: `5 > 9` sai. In ra **`1`** (vị trí xuất hiện **đầu tiên** của số lớn nhất).

## ⚠️ Lỗi thường gặp và bẫy đề thi
| Lỗi / Bẫy | Hiểu sai | Hiểu đúng |
| :--- | :--- | :--- |
| `range(1, 5)` | Chạy đến 5 | Chỉ gồm `1, 2, 3, 4` (dừng trước 5) |
| Tính tổng 1 → n | `range(1, n)` | `range(1, n + 1)` mới lấy được n |
| `range(5, 1)` | Đếm ngược 5, 4, 3, 2 | **Dãy rỗng**; đếm ngược phải viết `range(5, 1, -1)` |
| Chỉ số đầu tiên | Bắt đầu từ 1 | Bắt đầu từ **0**; phần tử cuối là `len(a) - 1` hoặc `-1` |
| `a[len(a)]` | Phần tử cuối | **IndexError**; phần tử cuối là `a[len(a) - 1]` |
| `a[1:3]` | 3 phần tử | Chỉ 2 phần tử (chỉ số 1 và 2) |
| Sửa kí tự của xâu | `s[0] = "A"` | **TypeError** vì xâu bất biến |
| Biến tích của giai thừa | Khởi tạo `gt = 0` | Khởi tạo `gt = 1` |
| Quên cập nhật biến trong `while` | — | Gây **vòng lặp vô hạn** |
| Sao chép danh sách | `b = a` | `b = a[:]` hoặc `b = a.copy()` |
| Thụt lề `print()` vào trong vòng lặp | In một lần | In ra **mỗi lần lặp** (xem kĩ thụt lề!) |

## 📝 Tự kiểm tra nhanh (làm xong rồi mới xem đáp án)
1. `list(range(2, 12, 4))` cho kết quả gì?
2. Với `s = "THPT2025"`, giá trị `s[2:5]` và `s[-2:]` là gì?
3. Đoạn sau in ra gì?
```python
a = [2, 5, 8, 3]
t = 0
for i in range(len(a)):
    if i % 2 == 0:
        t += a[i]
print(t)
```
4. Đoạn sau lặp bao nhiêu lần và in ra gì?
```python
n, d = 100, 0
while n > 1:
    n = n // 2
    d += 1
print(d)
```

**Đáp án:** 1) `[2, 6, 10]` · 2) `s[2:5] = "PT2"`, `s[-2:] = "25"` · 3) Cộng phần tử ở chỉ số chẵn 0 và 2: `2 + 8` = **`10`** · 4) n lần lượt: 100 → 50 → 25 → 12 → 6 → 3 → 1, lặp **6 lần**, in **`6`**.

## ⚡ Tóm tắt – Ghi nhớ trong 30 giây
1. **`for`** khi biết trước số lần lặp / duyệt dãy · **`while`** khi lặp theo điều kiện (nhớ cập nhật biến để không lặp vô hạn).
2. `range(a, b, k)`: từ `a`, bước `k`, **dừng trước `b`**. `range(n)` bắt đầu từ `0`.
3. Chỉ số bắt đầu từ **`0`**, chỉ số âm **`-1`** là phần tử cuối. Cắt lát `[a:b]` **không lấy `b`**; `[::-1]` đảo ngược.
4. **Xâu không sửa được** từng kí tự · **Danh sách sửa được** (`a[i] = ...`, `append()`).
5. Tổng khởi tạo **0**, tích khởi tạo **1**, max khởi tạo bằng **phần tử đầu**. Gặp đề "kết quả in ra" → **lập bảng chạy tay**.
$MD$
  WHERE slug = 'bai-2-vong-lap-xau-va-danh-sach-python';
  GET DIAGNOSTICS v_count = ROW_COUNT;
  IF v_count <> 1 THEN RAISE EXCEPTION 'Không tìm thấy bài học %', 'bai-2-vong-lap-xau-va-danh-sach-python'; END IF;
  UPDATE public.lessons SET content_md = $MD$## 🎯 Mục tiêu bài học
Sau bài này, em cần:
- Hiểu **hàm là gì** và vì sao nên chia chương trình thành các hàm.
- Phân biệt **hàm có sẵn** (built-in) và **hàm tự định nghĩa** bằng từ khóa **`def`**.
- Phân biệt **tham số** và **đối số**; biết dùng **tham số mặc định**.
- Phân biệt rõ **`return`** (trả về giá trị) với **`print()`** (chỉ in ra màn hình).
- Hiểu **phạm vi biến**: biến **cục bộ** (local) và biến **toàn cục** (global), từ khóa **`global`**.

## 1️⃣ Hàm là gì? Vì sao cần hàm?
**Hàm** là một **đoạn chương trình được đặt tên**, thực hiện một công việc cụ thể và có thể **gọi lại nhiều lần**.

Lợi ích của hàm:
- **Tránh lặp lại** cùng một đoạn mã ở nhiều nơi.
- Chương trình **ngắn gọn, dễ đọc, dễ sửa lỗi** (sửa một chỗ trong hàm là mọi nơi gọi đều được sửa).
- **Chia bài toán lớn thành các bài toán nhỏ**, mỗi hàm giải một việc.

### Hàm có sẵn (built-in) – em đã dùng rất nhiều
| Hàm | Tác dụng | Ví dụ → Kết quả |
| :--- | :--- | :--- |
| `print()`, `input()` | Xuất, nhập dữ liệu | |
| `len(x)` | Độ dài xâu/danh sách | `len("abc")` → `3` |
| `int()`, `float()`, `str()` | Chuyển kiểu | `int("7")` → `7` |
| `abs(x)` | Giá trị tuyệt đối | `abs(-5)` → `5` |
| `round(x, k)` | Làm tròn đến k chữ số thập phân | `round(3.14159, 2)` → `3.14` |
| `max()`, `min()`, `sum()` | Lớn nhất, nhỏ nhất, tổng | `max(3, 8, 5)` → `8` |
| `type(x)` | Cho biết kiểu dữ liệu | `type(2.0)` → `float` |

Ngoài ra còn các hàm trong **thư viện**, phải `import` trước khi dùng:
```python
import math
print(math.sqrt(16))    # 4.0  (căn bậc hai)
print(math.pi)          # 3.141592653589793
```

## 2️⃣ Định nghĩa và gọi hàm tự viết

### Cú pháp định nghĩa
```python
def ten_ham(tham_so_1, tham_so_2):
    """Mô tả ngắn về hàm (không bắt buộc)"""
    <các lệnh trong thân hàm>      # thụt lề 4 dấu cách
    return <giá trị trả về>        # không bắt buộc
```
- Bắt đầu bằng từ khóa **`def`**, tiếp theo là **tên hàm**, cặp ngoặc `( )` chứa các tham số (có thể không có tham số nào), và **dấu hai chấm `:`**.
- Thân hàm phải **thụt lề**.
- Tên hàm đặt theo quy tắc giống tên biến.

### Gọi hàm
Định nghĩa hàm **chỉ mới "dạy" Python cách làm**, hàm **chưa chạy**. Hàm chỉ chạy khi được **gọi**: `ten_ham(doi_so_1, doi_so_2)`.

```python
def chao(ten):
    print("Xin chào", ten)

chao("An")       # Xin chào An
chao("Bình")     # Xin chào Bình  ← gọi lại lần 2, không cần viết lại mã
```
> ⚠️ Phải **định nghĩa hàm trước rồi mới gọi**. Gọi hàm ở dòng phía trên `def` sẽ báo lỗi **NameError**.

### Luồng thực hiện khi gọi hàm
```python
def binh_phuong(x):     # (2) x nhận giá trị 5
    kq = x * x          # (3) kq = 25
    return kq           # (4) trả 25 về nơi gọi

y = binh_phuong(5) + 1  # (1) gọi hàm với đối số 5 ... (5) y = 25 + 1 = 26
print(y)                # 26
```

## 3️⃣ Tham số và đối số
| Khái niệm | Ở đâu? | Ví dụ |
| :--- | :--- | :--- |
| **Tham số** (tham số hình thức) | Tên biến viết trong ngoặc **khi định nghĩa** hàm | `def tong(a, b):` → `a`, `b` là tham số |
| **Đối số** (tham số thực sự) | Giá trị cụ thể truyền vào **khi gọi** hàm | `tong(3, 4)` → `3`, `4` là đối số |

Khi gọi, đối số được gán cho tham số **theo đúng thứ tự**: `tong(3, 4)` → `a = 3`, `b = 4`. Số lượng đối số phải **khớp** với số tham số (trừ tham số có giá trị mặc định), nếu không sẽ báo **TypeError**.

### Tham số có giá trị mặc định
```python
def tinh_tien(so_luong, don_gia=20000):
    return so_luong * don_gia

print(tinh_tien(3))            # Không truyền don_gia → dùng mặc định: 60000
print(tinh_tien(3, 15000))     # Truyền đủ → don_gia = 15000: 45000
print(tinh_tien(don_gia=5000, so_luong=2))   # Gọi theo TÊN tham số: 10000
```
> ⚠️ Tham số có giá trị mặc định phải đặt **sau** các tham số không có mặc định: `def f(a, b=1)` ✅, `def f(a=1, b)` ❌ (SyntaxError).

## 4️⃣ `return` và `print()` – cặp hay bị nhầm nhất

| | `return` | `print()` |
| :--- | :--- | :--- |
| Tác dụng | **Trả giá trị** về nơi gọi hàm | **Hiển thị** giá trị lên màn hình |
| Dùng kết quả để tính tiếp? | **Được** (gán vào biến, đưa vào biểu thức) | **Không** |
| Ảnh hưởng tới hàm | **Kết thúc hàm ngay lập tức** | Hàm vẫn chạy tiếp các lệnh sau |

```python
def tong_A(a, b):
    return a + b

def tong_B(a, b):
    print(a + b)

x = tong_A(2, 3)     # Không in gì, x = 5
y = tong_B(2, 3)     # In ra 5, nhưng y = None (vì hàm không có return)
print(x, y)          # 5 None
print(x * 2)         # 10
# print(y * 2)       # Lỗi TypeError: không nhân được None với 2
```

### Các điều cần nhớ về `return`
- Hàm **không có `return`** (hoặc chỉ viết `return` trơn) sẽ trả về giá trị đặc biệt **`None`**.
- Gặp `return` là **thoát hàm ngay**, các lệnh phía sau trong hàm **không được thực hiện**:
```python
def kiem_tra(n):
    if n < 0:
        return "Âm"
    return "Không âm"      # chỉ chạy tới đây khi n >= 0
    print("Dòng này không bao giờ chạy")

print(kiem_tra(-3))        # Âm
```
- Một hàm có thể **trả về nhiều giá trị** cùng lúc:
```python
def chia(a, b):
    return a // b, a % b

thuong, du = chia(17, 5)
print(thuong, du)          # 3 2
```

## 5️⃣ Phạm vi của biến (local và global)

| Loại biến | Tạo ở đâu? | Dùng được ở đâu? |
| :--- | :--- | :--- |
| **Biến cục bộ** (local) | **Bên trong** thân hàm (kể cả các tham số) | **Chỉ bên trong** hàm đó; hàm chạy xong là biến mất |
| **Biến toàn cục** (global) | **Bên ngoài** mọi hàm (ở chương trình chính) | Đọc được ở mọi nơi, kể cả trong hàm |

```python
he_so = 2                  # biến toàn cục

def nhan(x):               # x là biến cục bộ (tham số)
    kq = x * he_so         # kq là biến cục bộ; đọc he_so toàn cục được
    return kq

print(nhan(5))             # 10
# print(kq)                # Lỗi NameError: kq chỉ tồn tại trong hàm
```

### Muốn **sửa** biến toàn cục trong hàm → dùng `global`
Nếu **gán** giá trị cho một biến bên trong hàm, Python mặc định coi đó là **biến cục bộ mới**, dù có trùng tên với biến toàn cục.
```python
x = 10

def khong_doi():
    x = 99          # Tạo biến CỤC BỘ x mới, không đụng tới x bên ngoài

def co_doi():
    global x        # Báo cho Python: x ở đây là biến TOÀN CỤC
    x = 50

khong_doi()
print(x)            # 10
co_doi()
print(x)            # 50
```

## 🔍 Ví dụ minh họa có chạy tay

### Ví dụ 1: Hàm kiểm tra số nguyên tố
```python
def la_nguyen_to(n):
    if n < 2:
        return False
    for i in range(2, int(n ** 0.5) + 1):
        if n % i == 0:
            return False        # tìm thấy ước → không nguyên tố, thoát hàm ngay
    return True                 # chạy hết vòng lặp mà không có ước → nguyên tố

dem = 0
for so in range(1, 20):
    if la_nguyen_to(so):
        dem += 1
print(dem)
```
Các số nguyên tố nhỏ hơn 20: 2, 3, 5, 7, 11, 13, 17, 19 → in ra **`8`**.
> 💡 Chỉ cần kiểm tra ước từ 2 đến √n vì nếu n có ước lớn hơn √n thì chắc chắn có ước tương ứng nhỏ hơn √n.

### Ví dụ 2: Hàm tính tổng chữ số, dùng lại nhiều lần
```python
def tong_chu_so(n):
    t = 0
    while n > 0:
        t += n % 10
        n //= 10
    return t

print(tong_chu_so(123))                    # 6
print(tong_chu_so(999) + tong_chu_so(10))  # 27 + 1 = 28
```

### Ví dụ 3: Hàm làm việc với danh sách
```python
def dem_chan(ds):
    d = 0
    for x in ds:
        if x % 2 == 0:
            d += 1
    return d

a = [3, 8, 10, 7, 4]
print("Số phần tử chẵn:", dem_chan(a))    # 8, 10, 4 → 3
```

### Ví dụ 4: Bài chạy tay kiểu đề thi
```python
def f(a, b=3):
    a = a + b
    return a * 2

a = 1
print(f(a), f(a, 1), a)
```
- `f(1)`: `b = 3` → `a = 1 + 3 = 4` → trả về `8`.
- `f(1, 1)`: `a = 1 + 1 = 2` → trả về `4`.
- Biến `a` toàn cục **không đổi** (vì `a` trong hàm là biến cục bộ) → vẫn là `1`.
➡️ In ra **`8 4 1`**.

## ⚠️ Lỗi thường gặp và bẫy đề thi
| Lỗi / Bẫy | Hiểu sai | Hiểu đúng |
| :--- | :--- | :--- |
| Định nghĩa xong là hàm chạy | `def` chạy hàm | Hàm chỉ chạy khi được **gọi** |
| Hàm chỉ có `print()` | `kq = f()` nhận được số | `kq` nhận **`None`** |
| Lệnh sau `return` | Vẫn được thực hiện | **Không** chạy, vì `return` kết thúc hàm |
| `return` đặt **trong** vòng lặp | Lặp hết rồi mới trả về | Trả về và thoát **ngay ở lần lặp đầu tiên** gặp nó |
| Gán biến trùng tên trong hàm | Đổi biến toàn cục | Tạo **biến cục bộ mới**; muốn đổi phải dùng `global` |
| Dùng biến cục bộ ngoài hàm | Vẫn dùng được | **NameError** |
| Gọi thiếu/thừa đối số | Python tự bỏ qua | **TypeError** |
| Quên dấu `:` hoặc thụt lề sau `def` | — | **SyntaxError / IndentationError** |
| Quên ngoặc khi gọi hàm | `f` | Phải viết `f()` mới là gọi hàm |

## 📝 Tự kiểm tra nhanh (làm xong rồi mới xem đáp án)
1. Từ khóa nào dùng để định nghĩa hàm trong Python?
2. Đoạn sau in ra gì?
```python
def g(x):
    if x > 5:
        return x - 5
    return x + 5
print(g(8), g(2))
```
3. Đoạn sau in ra gì?
```python
def h(n):
    print(n * 2)
kq = h(4)
print(kq)
```
4. Đoạn sau in ra gì?
```python
t = 0
def cong(k):
    global t
    t = t + k
cong(3)
cong(4)
print(t)
```

**Đáp án:** 1) `def` · 2) `3 7` · 3) In `8` (do `print` trong hàm) rồi in **`None`** (hàm không có `return`) · 4) `t = 0 + 3 + 4` = **`7`** (nhờ `global t`).

## ⚡ Tóm tắt – Ghi nhớ trong 30 giây
1. Định nghĩa hàm: **`def ten_ham(tham_so):`** + thân hàm thụt lề; hàm **chỉ chạy khi được gọi**.
2. **Tham số** viết khi định nghĩa · **Đối số** truyền khi gọi; tham số mặc định đặt **sau cùng**.
3. **`return`** trả giá trị và **kết thúc hàm ngay**; hàm không có `return` trả về **`None`**. `print()` chỉ hiển thị.
4. Biến tạo trong hàm là **cục bộ**, chỉ dùng trong hàm. Muốn **sửa** biến toàn cục trong hàm phải khai báo **`global`**.
$MD$
  WHERE slug = 'bai-3-ham-def-va-pham-vi-bien-python';
  GET DIAGNOSTICS v_count = ROW_COUNT;
  IF v_count <> 1 THEN RAISE EXCEPTION 'Không tìm thấy bài học %', 'bai-3-ham-def-va-pham-vi-bien-python'; END IF;
  UPDATE public.lessons SET content_md = $MD$## 🎯 Mục tiêu bài học
Sau bài này, em cần:
- Phân biệt **hàm** và **phương thức**; biết phương thức nào **sửa trực tiếp** dữ liệu, phương thức nào **tạo giá trị mới**.
- Dùng đúng các **phương thức của danh sách** (`append`, `insert`, `remove`, `pop`, `sort`, `index`, `count`) và của **xâu** (`upper`, `lower`, `find`, `replace`, `split`, `join`, `isdigit`...).
- Hiểu tác dụng của **`break`**, **`continue`** và chạy tay được **vòng lặp lồng nhau**.
- Nhận biết các **loại lỗi** chương trình và biết cách **gỡ lỗi**.

## 1️⃣ Hàm và phương thức khác nhau thế nào?
- **Hàm** được gọi độc lập, dữ liệu đặt trong ngoặc: `len(a)`, `sum(a)`, `sorted(a)`.
- **Phương thức** là hàm "gắn liền" với một kiểu dữ liệu, gọi bằng **dấu chấm** sau tên biến: `a.append(5)`, `s.upper()`.

> 🧠 **Điều quan trọng nhất của bài:**
> - Danh sách **sửa được**, nên phương thức của danh sách thường **sửa trực tiếp** danh sách đó và **trả về `None`** (`append`, `insert`, `remove`, `sort`...).
> - Xâu **không sửa được**, nên phương thức của xâu **không đổi xâu gốc** mà **trả về một xâu mới** (`upper`, `replace`...). Muốn giữ kết quả phải **gán lại**: `s = s.upper()`.

```python
a = [3, 1, 2]
a.sort()            # sửa trực tiếp a
print(a)            # [1, 2, 3]

s = "hoc"
s.upper()           # tạo ra "HOC" nhưng không ai giữ lại
print(s)            # hoc   ← s không đổi!
s = s.upper()       # gán lại thì mới giữ được
print(s)            # HOC
```

## 2️⃣ Phương thức của danh sách (`list`)
| Lệnh | Tác dụng | Ví dụ với `A = [3, 1, 4]` (mỗi dòng xét độc lập) |
| :--- | :--- | :--- |
| `A.append(x)` | Thêm x vào **cuối** | `A.append(5)` → `[3, 1, 4, 5]` |
| `A.insert(i, x)` | Chèn x vào **vị trí i**, các phần tử sau lùi lại | `A.insert(0, 9)` → `[9, 3, 1, 4]` |
| `A.remove(x)` | Xóa **phần tử đầu tiên có giá trị x** (không có x → **ValueError**) | `A.remove(1)` → `[3, 4]` |
| `A.pop(i)` | Xóa và **trả về** phần tử ở **chỉ số i** (bỏ trống: phần tử cuối) | `A.pop()` trả về `4`, A còn `[3, 1]` |
| `del A[i]` | Xóa phần tử ở chỉ số i | `del A[0]` → `[1, 4]` |
| `A.sort()` | Sắp **tăng dần** tại chỗ; `A.sort(reverse=True)`: giảm dần | `[1, 3, 4]` |
| `A.reverse()` | Đảo ngược thứ tự tại chỗ | `[4, 1, 3]` |
| `A.index(x)` | Chỉ số của x **đầu tiên** (không có → **ValueError**) | `A.index(4)` → `2` |
| `A.count(x)` | Số lần x xuất hiện | `A.count(3)` → `1` |
| `A.clear()` | Xóa hết phần tử | `[]` |
| `len(A)`, `sum(A)`, `max(A)`, `min(A)` | Độ dài, tổng, lớn nhất, nhỏ nhất | `3`, `8`, `4`, `1` |
| `sorted(A)` | **Tạo danh sách mới** đã sắp xếp, A giữ nguyên | `[1, 3, 4]` |

**Chạy tay một chuỗi thao tác (kiểu đề thi):**
```python
A = [5, 2, 8]
A.append(2)        # [5, 2, 8, 2]
A.insert(1, 7)     # [5, 7, 2, 8, 2]
A.remove(2)        # xóa số 2 ĐẦU TIÊN → [5, 7, 8, 2]
x = A.pop(0)       # x = 5, A = [7, 8, 2]
A.sort()           # [2, 7, 8]
print(A, x, A.count(2))   # [2, 7, 8] 5 1
```

## 3️⃣ Phương thức của xâu (`str`)
| Lệnh | Tác dụng | Kết quả với `s = "Tin Hoc 12"` |
| :--- | :--- | :--- |
| `s.upper()` / `s.lower()` | Đổi thành chữ in hoa / chữ thường | `"TIN HOC 12"` / `"tin hoc 12"` |
| `s.find(t)` | Vị trí **đầu tiên** của xâu con t; **không có trả về `-1`** | `s.find("Hoc")` → `4` · `s.find("x")` → `-1` |
| `s.count(t)` | Số lần xâu con t xuất hiện | `s.count("o")` → `1` |
| `s.replace(a, b)` | Thay **mọi** xâu con a bằng b | `s.replace("12", "11")` → `"Tin Hoc 11"` |
| `s.split()` | Tách thành danh sách theo dấu cách | `["Tin", "Hoc", "12"]` |
| `s.split(",")` | Tách theo kí tự chỉ định | `"a,b,c".split(",")` → `["a", "b", "c"]` |
| `"-".join(ds)` | Nối các xâu trong danh sách, xen giữa là `"-"` | `"-".join(["a", "b"])` → `"a-b"` |
| `s.strip()` | Xóa dấu cách thừa ở **hai đầu** | `"  hi  ".strip()` → `"hi"` |
| `c.isdigit()` | Có phải toàn chữ số? | `"5".isdigit()` → `True` |
| `c.isalpha()` | Có phải toàn chữ cái? | `"a".isalpha()` → `True` |
| `c.isupper()` / `c.islower()` | Có phải chữ in hoa / chữ thường? | `"A".isupper()` → `True` |
| `t in s` | Kiểm tra xâu con | `"Hoc" in s` → `True` |

**Nhắc lại cắt lát** `s[a:b:c]`: lấy từ chỉ số **a** đến **trước b**, bước **c**. `s[0:3]` → `"Tin"`, `s[-2:]` → `"12"`, `s[::-1]` → `"21 coH niT"`.

**Một số hàm số học hay gặp:** `abs(-7)` → `7` · `round(3.14159, 2)` → `3.14` · `max(4, 9, 2)` → `9`.

## 4️⃣ `break` và `continue`
| Lệnh | Tác dụng |
| :--- | :--- |
| **`break`** | **Thoát hẳn** vòng lặp (vòng lặp **trong cùng** chứa nó), chuyển sang lệnh sau vòng lặp |
| **`continue`** | **Bỏ qua phần còn lại của lần lặp hiện tại**, chuyển ngay sang lần lặp tiếp theo |

```python
for i in range(1, 10):
    if i % 3 == 0:
        continue        # i = 3, 6, 9: bỏ qua, không in
    if i > 7:
        break           # i = 8: thoát hẳn vòng lặp
    print(i, end=" ")
# In ra: 1 2 4 5 7
```
| `i` | `i % 3 == 0`? | `i > 7`? | Kết quả |
| :---: | :---: | :---: | :--- |
| 1, 2 | Sai | Sai | in 1, 2 |
| 3 | **Đúng** | — | `continue` (bỏ qua) |
| 4, 5 | Sai | Sai | in 4, 5 |
| 6 | **Đúng** | — | `continue` |
| 7 | Sai | Sai | in 7 |
| 8 | Sai | **Đúng** | `break` → dừng hẳn |

**Ứng dụng `break`: tìm phần tử đầu tiên thỏa mãn rồi dừng**
```python
a = [4, 7, 10, 3, 12]
for x in a:
    if x > 8:
        print("Số đầu tiên lớn hơn 8 là", x)   # 10
        break
```
**Ứng dụng `while True` + `break`: lặp đến khi nhập đúng**
```python
while True:
    n = int(input("Nhập số dương: "))
    if n > 0:
        break           # nhập đúng thì thoát
print("Em đã nhập", n)
```

## 5️⃣ Vòng lặp lồng nhau
Vòng lặp **bên trong** chạy **trọn vẹn** cho **mỗi một lần** lặp của vòng ngoài. Nếu vòng ngoài lặp m lần, vòng trong lặp n lần thì lệnh trong cùng chạy **m × n** lần.

```python
for i in range(1, 4):           # i = 1, 2, 3
    for j in range(1, 3):       # j = 1, 2
        print(i, j)
# In 6 dòng: 1 1, 1 2, 2 1, 2 2, 3 1, 3 2
```

**Vòng trong phụ thuộc vòng ngoài (rất hay thi):**
```python
dem = 0
for i in range(1, 4):           # i = 1, 2, 3
    for j in range(i, 4):       # j chạy từ i đến 3
        dem = dem + 1
print(dem)
```
| `i` | `j` nhận | Số lần lặp trong |
| :---: | :---: | :---: |
| 1 | 1, 2, 3 | 3 |
| 2 | 2, 3 | 2 |
| 3 | 3 | 1 |
➡️ `dem = 3 + 2 + 1 =` **`6`**.

**In hình tam giác sao:**
```python
for i in range(1, 5):
    print("*" * i)
# *
# **
# ***
# ****
```

## 🛠️ Thực hành: Chạy tay đoạn chương trình tổng hợp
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
- Chữ in hoa: T, H, P, T, T, P → **6**; chữ số: 2, 0, 2, 5 → **4**. Dấu cách và chữ thường không được đếm.

```python
# Chuẩn hóa họ tên: xóa dấu cách thừa, viết hoa chữ cái đầu mỗi từ
ten = "  nguyen   van   an "
tu = ten.split()                 # ['nguyen', 'van', 'an']  (split() tự bỏ dấu cách thừa)
for i in range(len(tu)):
    tu[i] = tu[i][0].upper() + tu[i][1:]
print(" ".join(tu))              # Nguyen Van An
```

## 🐞 6️⃣ Các loại lỗi và cách gỡ lỗi
Có 3 nhóm lỗi:
1. **Lỗi cú pháp (SyntaxError):** viết sai quy tắc ngôn ngữ → chương trình **không chạy được dòng nào**.
2. **Lỗi khi chạy (runtime error / ngoại lệ):** cú pháp đúng nhưng **đang chạy thì gặp lỗi và dừng lại**.
3. **Lỗi logic:** chương trình **chạy bình thường, không báo lỗi** nhưng **kết quả sai**. Đây là lỗi **khó phát hiện nhất**.

| Lỗi | Nhóm | Nguyên nhân | Ví dụ |
| :--- | :--- | :--- | :--- |
| **SyntaxError** | Cú pháp | Thiếu `:`, thiếu ngoặc, dùng `=` thay `==` trong điều kiện | `if x > 0 print(x)` |
| **IndentationError** | Cú pháp | Thụt lề sai hoặc không đều | Lệnh trong `if` không thụt lề |
| **NameError** | Khi chạy | Dùng biến/hàm **chưa định nghĩa** hoặc viết sai tên | `Print(x)`, dùng biến chưa gán |
| **TypeError** | Khi chạy | Phép toán **sai kiểu** | `"Tuổi: " + 17` |
| **IndexError** | Khi chạy | Chỉ số **vượt phạm vi** | `A = [1, 2]; A[2]` |
| **ZeroDivisionError** | Khi chạy | **Chia cho 0** | `5 / 0`, `5 % 0` |
| **ValueError** | Khi chạy | Giá trị không hợp lệ | `int("abc")`, `A.remove(99)` khi 99 không có |
| **Lỗi logic** | Logic | Thuật toán sai | Dùng `range(1, n)` khi cần đến n; khởi tạo tích bằng 0 |

**Các bước gỡ lỗi:**
1. **Đọc thông báo lỗi**: tên lỗi cho biết loại lỗi, số dòng (`line ...`) cho biết lỗi ở đâu.
2. **In giá trị trung gian** bằng `print()` để xem biến thay đổi thế nào.
3. **Chạy tay** với bộ dữ liệu nhỏ và so với kết quả mong đợi.
4. **Kiểm thử các trường hợp đặc biệt** (trường hợp biên): danh sách rỗng, số 0, số âm, n = 1...

## ⚠️ Lỗi thường gặp và bẫy đề thi
| Bẫy | Hiểu sai | Hiểu đúng |
| :--- | :--- | :--- |
| `A.remove(x)` và `A.pop(i)` | Giống nhau | `remove` xóa theo **giá trị**, `pop` xóa theo **chỉ số** |
| `B = A.sort()` | B là danh sách đã sắp | `A.sort()` trả về **`None`** → B là `None`; muốn danh sách mới dùng `sorted(A)` |
| `s.upper()` không gán lại | s thành chữ hoa | s **không đổi**; phải viết `s = s.upper()` |
| `s.find("x")` khi không có | Báo lỗi | Trả về **`-1`** |
| `continue` | Thoát vòng lặp | Chỉ **bỏ qua lần lặp hiện tại** |
| `break` trong vòng lặp lồng | Thoát cả hai vòng | Chỉ thoát vòng **trong cùng** chứa nó |
| Lỗi logic | Máy sẽ báo lỗi | Máy **không báo gì**, chỉ có kết quả sai |

## 📝 Tự kiểm tra nhanh (làm xong rồi mới xem đáp án)
1. Sau các lệnh `A = [1, 2, 3, 2]`, `A.remove(2)`, `A.append(5)`, danh sách A là gì?
2. `"a b  c".split()` cho kết quả gì? `"Python".find("th")` bằng bao nhiêu?
3. Đoạn sau in ra gì?
```python
t = 0
for i in range(1, 11):
    if i % 2 == 0:
        continue
    t += i
print(t)
```
4. Lệnh `print(10 / (5 - 5))` gây ra loại lỗi gì?

**Đáp án:** 1) `[1, 3, 2, 5]` (chỉ xóa số 2 đầu tiên) · 2) `['a', 'b', 'c']`; `2` · 3) Chỉ cộng số lẻ: `1 + 3 + 5 + 7 + 9` = **`25`** · 4) **ZeroDivisionError** (lỗi khi chạy).

## ⚡ Tóm tắt – Ghi nhớ trong 30 giây
1. Phương thức gọi bằng **dấu chấm**. Phương thức list **sửa tại chỗ** (trả về `None`); phương thức str **tạo xâu mới** (phải gán lại).
2. List: `append` cuối · `insert` vị trí · `remove` giá trị · `pop` chỉ số · `sort` tăng dần.
3. Str: `upper/lower` · `find` (không có → `-1`) · `replace` · `split/join` · `s[::-1]` đảo xâu.
4. `continue` = bỏ qua lần này · `break` = thoát vòng lặp trong cùng. Lồng nhau: vòng trong chạy hết cho **mỗi** lần vòng ngoài.
5. 3 nhóm lỗi: **cú pháp** (không chạy được) · **khi chạy** (đang chạy thì dừng) · **logic** (chạy được nhưng sai kết quả).
$MD$
  WHERE slug = 'bai-4-phuong-thuc-xau-danh-sach-break-continue-go-loi';
  GET DIAGNOSTICS v_count = ROW_COUNT;
  IF v_count <> 1 THEN RAISE EXCEPTION 'Không tìm thấy bài học %', 'bai-4-phuong-thuc-xau-danh-sach-break-continue-go-loi'; END IF;
  UPDATE public.lessons SET content_md = $MD$## 🎯 Mục tiêu bài học
Sau bài này, em cần:
- Hiểu **cơ sở dữ liệu (CSDL)** là gì và vì sao các bài toán quản lí cần CSDL.
- Nêu được **hệ quản trị CSDL** là phần mềm gì và có **3 nhóm chức năng** nào.
- Phân biệt rõ **CSDL – Hệ QTCSDL – Hệ CSDL**; nêu được **5 yêu cầu** của hệ CSDL.
- So sánh **hệ CSDL tập trung** và **hệ CSDL phân tán**.

> 🎵 **Ba CSDL đồng hành cả chủ đề:** Từ bài này đến Bài 6, chúng ta dùng xuyên suốt **3 ví dụ quen thuộc, mỗi ví dụ chỉ gồm 3 bảng** để dễ thực hành: **Quản lí học sinh**, **Quản lí thư viện (sách)** và **Quản lí âm nhạc**. Mỗi bài sẽ "xây tiếp" lên 3 CSDL này: Bài 1 hiểu vì sao cần chúng → Bài 2 thiết kế bảng và khóa → Bài 3 tạo bảng bằng SQL → Bài 4 thêm, sửa, xóa dữ liệu → Bài 5 truy vấn, thống kê → Bài 6 phân quyền, bảo mật.

## 🧭 0. Làm quen với 3 CSDL đồng hành
| CSDL | Quản lí những gì? | Ai sử dụng? | Câu hỏi thường cần trả lời |
| :--- | :--- | :--- | :--- |
| 🏫 **QuanLiHocTap** (quản lí học sinh) | Lớp, học sinh, điểm các môn | Giáo viên nhập điểm, học sinh tra cứu, ban giám hiệu thống kê | Lớp 12A1 có bao nhiêu HS? Điểm TB môn Tin của từng lớp? |
| 📚 **ThuVien** (quản lí sách) | Sách, bạn đọc, phiếu mượn – trả | Thủ thư cho mượn, bạn đọc tìm sách | Sách nào đang được mượn? Bạn đọc nào chưa trả sách? |
| 🎵 **AmNhac** (quản lí âm nhạc) | Nhạc sĩ, bản nhạc, bản thu âm (ca sĩ thể hiện) | Người nghe tìm bài hát, đơn vị phát hành quản lí bản quyền | Nhạc sĩ Văn Cao sáng tác những bài nào? Ca sĩ nào đã thu âm bài "Diễm xưa"? |

Ở bài này em chỉ cần hiểu **mỗi CSDL lưu cái gì và phục vụ ai**. Các bảng cụ thể sẽ được thiết kế ở Bài 2.

## 📘 1. Cơ sở dữ liệu (CSDL)
> **CSDL** là một tập hợp các dữ liệu **có liên quan với nhau**, được **tổ chức và lưu trữ** trên thiết bị nhớ của máy tính để **nhiều người dùng** khai thác thông tin theo những mục đích khác nhau.

Hãy để ý 3 ý chính trong định nghĩa:
1. **Có liên quan với nhau:** điểm gắn với học sinh, học sinh gắn với lớp; phiếu mượn gắn với sách và bạn đọc; bài hát gắn với nhạc sĩ, bản thu âm gắn với bài hát.
2. **Được tổ chức, lưu trữ** trên máy tính theo một cấu trúc nhất định (các bảng), chứ không phải ghi chép lộn xộn.
3. **Nhiều người dùng, nhiều mục đích:** cùng một CSDL thư viện, thủ thư dùng để cho mượn, học sinh dùng để tìm sách, nhà trường dùng để thống kê sách đọc nhiều nhất.

### Vì sao cần CSDL thay cho nhiều tệp Excel rời rạc?
Thử hình dung thư viện ghi chép bằng 3 tệp Excel riêng: tệp danh sách sách, tệp danh sách bạn đọc, tệp sổ mượn. Trong sổ mượn, mỗi lần mượn lại **chép lại** tên sách, tên tác giả, họ tên bạn đọc, lớp...
| Lưu bằng nhiều tệp rời | Lưu bằng CSDL |
| :--- | :--- |
| Một dữ liệu bị chép lặp ở nhiều tệp → **dư thừa**, dễ **mâu thuẫn** (sửa tên sách ở tệp này nhưng quên tệp kia) | Mỗi dữ liệu lưu **một nơi**, các bảng **liên kết** với nhau qua mã (mã sách, mã bạn đọc) |
| Khó tìm kiếm, thống kê khi dữ liệu lớn | Truy vấn nhanh bằng ngôn ngữ **SQL** |
| Khó phân quyền: ai mở tệp cũng sửa được | **Phân quyền** chi tiết từng người, từng bảng |
| Nhiều người sửa cùng lúc dễ ghi đè lên nhau | Hệ QTCSDL điều khiển **truy cập đồng thời** an toàn |

## 🛠️ 2. Hệ quản trị cơ sở dữ liệu (Hệ QTCSDL)
> **Hệ QTCSDL** là **phần mềm** cung cấp môi trường để **tạo lập, cập nhật, lưu trữ, khai thác** CSDL và **kiểm soát truy cập** vào CSDL.

**Ví dụ phần mềm:** MySQL, Microsoft SQL Server, Oracle, PostgreSQL, SQLite, Microsoft Access. Cả 3 CSDL đồng hành của chúng ta đều có thể được quản trị bằng **MySQL**.

| Nhóm chức năng | Hệ QTCSDL cho phép | Ví dụ với 3 CSDL đồng hành | Lệnh SQL |
| :--- | :--- | :--- | :--- |
| **Định nghĩa dữ liệu** | Tạo CSDL, tạo bảng, khai báo kiểu dữ liệu, khóa, ràng buộc; sửa cấu trúc bảng | Tạo bảng `SACH`; thêm cột `SoDT` vào bảng `HOCSINH` | `CREATE`, `ALTER`, `DROP` *(nhóm **DDL**)* |
| **Cập nhật & truy xuất dữ liệu** | Thêm, sửa, xóa bản ghi; tìm kiếm, sắp xếp, thống kê | Nhập điểm Tin cho HS; tìm các bài hát của Trịnh Công Sơn | `INSERT`, `UPDATE`, `DELETE`, `SELECT` *(nhóm **DML**)* |
| **Kiểm soát, bảo vệ dữ liệu** | Phân quyền, bảo mật, đảm bảo toàn vẹn, khôi phục khi có sự cố | Học sinh chỉ được **xem** điểm, không được sửa | `GRANT`, `REVOKE` *(nhóm **DCL**)* |

## 🗺️ 3. Hệ cơ sở dữ liệu (Hệ CSDL)
```text
   NGƯỜI DÙNG ──► PHẦN MỀM ỨNG DỤNG ──► HỆ QUẢN TRỊ CSDL ──► CƠ SỞ DỮ LIỆU
   (HS, GV, BGH)  (trang web tra điểm)   (MySQL)              (các bảng dữ liệu)
   └─────────────────────────── HỆ CƠ SỞ DỮ LIỆU ───────────────────────────┘
```
> **Hệ CSDL** gồm **CSDL** + **hệ QTCSDL** quản trị và khai thác CSDL đó (+ các **phần mềm ứng dụng** giúp người dùng khai thác thuận tiện).

| Thành phần | Bản chất | 🏫 Quản lí học sinh | 📚 Thư viện | 🎵 Âm nhạc |
| :--- | :--- | :--- | :--- | :--- |
| **CSDL** | **Dữ liệu** | Bảng lớp, học sinh, điểm | Bảng sách, bạn đọc, phiếu mượn | Bảng nhạc sĩ, bài hát, bản thu âm |
| **Hệ QTCSDL** | **Phần mềm** quản trị dữ liệu | MySQL | MySQL | MySQL |
| **Phần mềm ứng dụng** | Phần mềm phục vụ công việc cụ thể | Trang web tra cứu điểm | Phần mềm mượn – trả sách ở quầy thủ thư | Ứng dụng nghe nhạc trên điện thoại |
| **Hệ CSDL** | **Cả hệ thống** gồm các thành phần trên | Hệ thống quản lí học tập | Hệ thống thư viện điện tử | Hệ thống phát hành nhạc trực tuyến |

> 💡 Người nghe nhạc **không gõ lệnh SQL**. Họ bấm tìm "Diễm xưa" trên ứng dụng; ứng dụng gửi lệnh tới hệ QTCSDL; hệ QTCSDL tìm trong CSDL rồi trả kết quả về. Đó là lí do hệ CSDL cần cả 3 thành phần.

## 📊 4. Năm yêu cầu cơ bản của hệ CSDL
| Yêu cầu | Ý nghĩa | Ví dụ minh họa |
| :--- | :--- | :--- |
| **Tính nhất quán** | Một dữ liệu ở mọi nơi đều như nhau, không mâu thuẫn | Chuyển HS An sang lớp 12A2 thì mọi báo cáo đều thấy An ở 12A2 |
| **Tính toàn vẹn** | Dữ liệu luôn thỏa các ràng buộc | Điểm chỉ từ 0 đến 10; không có phiếu mượn của một cuốn sách không tồn tại |
| **Tính độc lập** | Thay đổi cách lưu trữ không phải viết lại phần mềm ứng dụng | Thư viện chuyển máy chủ mới, phần mềm mượn – trả vẫn chạy như cũ |
| **Không dư thừa** | Hạn chế lưu lặp một dữ liệu ở nhiều nơi | Tên nhạc sĩ chỉ lưu ở bảng `NHACSI`, bảng bài hát chỉ lưu **mã** nhạc sĩ |
| **An toàn, bảo mật** | Chỉ người có quyền mới xem/sửa; có sao lưu, phục hồi | Học sinh chỉ xem điểm của mình, không sửa được |

> 🧠 **Mẹo nhớ 5 yêu cầu:** "**Nhất – Toàn – Độc – Không dư – An**" (nhất quán, toàn vẹn, độc lập, không dư thừa, an toàn bảo mật).

## 🌐 5. Hệ CSDL tập trung và hệ CSDL phân tán
| Tiêu chí | Hệ CSDL tập trung | Hệ CSDL phân tán |
| :--- | :--- | :--- |
| **Nơi lưu dữ liệu** | Toàn bộ trên **một** máy chủ (một nơi) | Chia nhỏ/nhân bản trên **nhiều máy** ở nhiều nơi, nối mạng với nhau |
| **Ưu điểm** | Dễ quản trị, dễ bảo đảm nhất quán, chi phí thấp | Truy cập tại chỗ nhanh, **một trạm hỏng hệ thống vẫn chạy**, dễ mở rộng |
| **Nhược điểm** | Máy chủ hỏng thì cả hệ thống dừng | Thiết kế, quản trị phức tạp; khó đảm bảo nhất quán |
| **Ví dụ** | CSDL quản lí điểm của **một trường**; thư viện của **một trường** | Ứng dụng nghe nhạc phục vụ **hàng triệu người** đặt máy chủ ở nhiều nơi; ngân hàng nhiều chi nhánh |

## ⚠️ Lỗi thường gặp và bẫy đề thi
- **⚠️** *"MySQL là một cơ sở dữ liệu"* → **Sai.** MySQL là **hệ QTCSDL** (phần mềm); CSDL là **dữ liệu**.
- **⚠️** *"Hệ CSDL chỉ gồm các bảng dữ liệu"* → **Sai.** Hệ CSDL gồm CSDL **và** hệ QTCSDL (cùng phần mềm ứng dụng).
- **⚠️** Ứng dụng nghe nhạc, trang web tra cứu điểm là **phần mềm ứng dụng**, không phải hệ QTCSDL.
- **⚠️** Hệ CSDL phân tán **không** có nghĩa là mỗi máy lưu một CSDL riêng không liên quan. Các phần vẫn thuộc **một CSDL thống nhất**.
- **⚠️** Tạo bảng thuộc chức năng **định nghĩa** dữ liệu; thêm/sửa/xóa bản ghi thuộc chức năng **cập nhật**. Đề hay đánh tráo hai nhóm này.

## 📝 Tự kiểm tra nhanh (làm xong rồi mới xem đáp án)
1. Trong hệ thống thư viện của trường, đâu là CSDL, đâu là hệ QTCSDL, đâu là phần mềm ứng dụng: (a) MySQL; (b) phần mềm mượn – trả ở quầy thủ thư; (c) các bảng sách, bạn đọc, phiếu mượn?
2. Thủ thư thêm một cột "Năm xuất bản" vào bảng sách. Việc này thuộc nhóm chức năng nào của hệ QTCSDL?
3. Bảng bài hát lưu cả tên nhạc sĩ lẫn năm sinh nhạc sĩ cho **mỗi** bài hát. Cách lưu này vi phạm yêu cầu nào?
4. Đúng hay sai: "Hệ CSDL tập trung có ưu điểm là khi máy chủ hỏng, hệ thống vẫn hoạt động."

**Đáp án:** 1) (c) là CSDL, (a) là hệ QTCSDL, (b) là phần mềm ứng dụng · 2) **Định nghĩa dữ liệu** (thay đổi cấu trúc bảng, lệnh `ALTER`) · 3) **Không dư thừa** (và dễ dẫn tới mất **nhất quán** khi sửa) · 4) **Sai**, đó là ưu điểm của hệ **phân tán**.

## ⚡ Tóm tắt – Ghi nhớ trong 30 giây
1. **CSDL** = dữ liệu · **Hệ QTCSDL** = phần mềm · **Hệ CSDL** = CSDL + Hệ QTCSDL (+ phần mềm ứng dụng).
2. Hệ QTCSDL có 3 nhóm chức năng: **Định nghĩa (DDL) – Cập nhật, truy xuất (DML) – Kiểm soát (DCL)**.
3. 5 yêu cầu: **Nhất quán – Toàn vẹn – Độc lập – Không dư thừa – An toàn bảo mật**.
4. Một máy chủ = **tập trung**; nhiều máy nối mạng = **phân tán**.
5. Ba CSDL đồng hành: 🏫 **QuanLiHocTap** · 📚 **ThuVien** · 🎵 **AmNhac**, sẽ được thiết kế bảng ở Bài 2.
$MD$
  WHERE slug = 'bai-4-khai-niem-nen-tang-csdl-khoa-truy-van-loc';
  GET DIAGNOSTICS v_count = ROW_COUNT;
  IF v_count <> 1 THEN RAISE EXCEPTION 'Không tìm thấy bài học %', 'bai-4-khai-niem-nen-tang-csdl-khoa-truy-van-loc'; END IF;
  UPDATE public.lessons SET content_md = $MD$## 🎯 Mục tiêu bài học
Sau bài này, em cần:
- Phân biệt **Bảng (quan hệ)**, **Bản ghi (hàng, bộ)**, **Trường (cột, thuộc tính)**.
- Xác định đúng **khóa, khóa chính, khóa ghép, khóa ngoài** của một bảng.
- Nhận ra kiểu liên kết **1 – N** và **N – N** giữa các bảng.
- Giải thích **ràng buộc toàn vẹn** và **toàn vẹn tham chiếu**.
- Đọc hiểu cấu trúc và dữ liệu mẫu của **3 CSDL đồng hành** (dùng lại ở Bài 3, 4, 5, 6).

## 🗺️ Sơ đồ liên kết khóa chính – khóa ngoài (1 : N)
![Sơ đồ quan hệ khóa chính – khóa ngoài](/infographics/infographic-sql-erd-vi.svg)

## 📊 1. Các thành phần của CSDL quan hệ
Trong **mô hình quan hệ**, dữ liệu được tổ chức thành các **bảng** hai chiều.
| Thuật ngữ | Tên gọi khác | Đặc điểm |
| :--- | :--- | :--- |
| **Bảng (Table)** | Quan hệ (Relation) | Lưu dữ liệu về **một loại đối tượng** (học sinh, sách, bài hát...) |
| **Hàng (Row)** | **Bản ghi (Record), Bộ** | Thông tin của **một** đối tượng cụ thể (một học sinh, một cuốn sách) |
| **Cột (Column)** | **Trường (Field), Thuộc tính** | Một đặc điểm của đối tượng, có **kiểu dữ liệu** xác định |

**Đặc điểm của một bảng quan hệ:**
- Mỗi cột có **tên riêng**, không trùng nhau trong cùng bảng.
- Mỗi ô chỉ chứa **một giá trị** (không ghi "Toán, Tin" vào cùng một ô).
- **Không có hai hàng giống hệt nhau**; thứ tự các hàng, các cột không quan trọng.

## 🧩 2. Ba CSDL đồng hành: cấu trúc và dữ liệu mẫu
> Kí hiệu: trường **in đậm** trong lược đồ là **khóa chính**; trường có dấu `#` là **khóa ngoài**. Dữ liệu trong các bảng chỉ để minh họa.

### 🏫 CSDL QuanLiHocTap (quản lí học sinh)
Lược đồ:
- LOP(**MaLop**, TenLop, SiSo)
- HOCSINH(**MaHS**, HoTen, NgaySinh, GioiTinh, #MaLop)
- DIEM(**#MaHS, MaMon**, Diem) *(MaMon là mã môn: TIN, TOAN...)*

![Hình: Cấu trúc và bản ghi của CSDL QuanLiHocTap, mũi tên nối khóa chính với khóa ngoài](/infographics/csdl-hoc-sinh-du-lieu.svg)

**Chi tiết từng bảng:**

**Bảng `LOP`**
| MaLop | TenLop | SiSo |
| :--- | :--- | :---: |
| `12A1` | Lớp 12A1 | 40 |
| `12A2` | Lớp 12A2 | 38 |
| `12A3` | Lớp 12A3 | 41 |

**Bảng `HOCSINH`**
| MaHS | HoTen | NgaySinh | GioiTinh | MaLop |
| :--- | :--- | :--- | :--- | :--- |
| `HS01` | Nguyễn Văn An | 2008-03-15 | Nam | `12A1` |
| `HS02` | Trần Thị Bình | 2008-11-02 | Nữ | `12A1` |
| `HS03` | Lê Minh Châu | 2008-07-21 | Nam | `12A2` |
| `HS04` | Phạm Thu Dung | 2008-01-09 | Nữ | `12A2` |
| `HS05` | Nguyễn Hoàng Em | 2008-05-30 | Nam | `12A1` |

**Bảng `DIEM`**
| MaHS | MaMon | Diem |
| :--- | :--- | :---: |
| `HS01` | `TIN` | 9.0 |
| `HS01` | `TOAN` | 7.5 |
| `HS02` | `TIN` | 6.5 |
| `HS02` | `TOAN` | 8.0 |
| `HS03` | `TIN` | 8.0 |
| `HS04` | `TIN` | 5.5 |
| `HS04` | `TOAN` | 9.0 |
| `HS05` | `TIN` | 7.0 |

### 📚 CSDL ThuVien (quản lí sách)
Lược đồ:
- SACH(**MaSach**, TenSach, TacGia, TheLoai, DonGia)
- BANDOC(**MaBD**, HoTen, Lop)
- MUONSACH(**MaPhieu**, #MaBD, #MaSach, NgayMuon, NgayTra)

![Hình: Cấu trúc và bản ghi của CSDL ThuVien, mũi tên nối khóa chính với khóa ngoài](/infographics/csdl-thu-vien-du-lieu.svg)

**Chi tiết từng bảng:**

**Bảng `SACH`**
| MaSach | TenSach | TacGia | TheLoai | DonGia |
| :--- | :--- | :--- | :--- | :---: |
| `S01` | Dế Mèn phiêu lưu kí | Tô Hoài | Văn học | 45000 |
| `S02` | Tắt đèn | Ngô Tất Tố | Văn học | 38000 |
| `S03` | Số đỏ | Vũ Trọng Phụng | Văn học | 52000 |
| `S04` | Lược sử thời gian | Stephen Hawking | Khoa học | 120000 |
| `S05` | Nhà giả kim | Paulo Coelho | Văn học | 79000 |
| `S06` | Vũ trụ | Carl Sagan | Khoa học | 150000 |

**Bảng `BANDOC`**
| MaBD | HoTen | Lop |
| :--- | :--- | :--- |
| `BD01` | Nguyễn Văn An | 12A1 |
| `BD02` | Lê Minh Châu | 12A2 |
| `BD03` | Vũ Thảo Linh | 11B2 |

**Bảng `MUONSACH`** *(NgayTra để trống = chưa trả sách)*
| MaPhieu | MaBD | MaSach | NgayMuon | NgayTra |
| :---: | :--- | :--- | :--- | :--- |
| 1 | `BD01` | `S01` | 2026-10-05 | 2026-10-12 |
| 2 | `BD01` | `S04` | 2026-10-20 | *(trống)* |
| 3 | `BD02` | `S03` | 2026-11-02 | 2026-11-09 |
| 4 | `BD03` | `S01` | 2026-11-15 | *(trống)* |
| 5 | `BD02` | `S05` | 2026-12-01 | *(trống)* |

### 🎵 CSDL AmNhac (quản lí âm nhạc)
Lược đồ:
- NHACSI(**MaNS**, TenNS)
- BANNHAC(**MaBN**, TenBN, #MaNS)
- BANTHUAM(**MaBTA**, #MaBN, CaSi, ThoiLuong) *(CaSi: ca sĩ thể hiện; ThoiLuong tính bằng giây)*

![Hình: Cấu trúc và bản ghi của CSDL AmNhac, mũi tên nối khóa chính với khóa ngoài](/infographics/csdl-am-nhac-du-lieu.svg)

**Chi tiết từng bảng:**

**Bảng `NHACSI`**
| MaNS | TenNS |
| :--- | :--- |
| `NS01` | Văn Cao |
| `NS02` | Trịnh Công Sơn |
| `NS03` | Phạm Tuyên |

**Bảng `BANNHAC`**
| MaBN | TenBN | MaNS |
| :--- | :--- | :--- |
| `BN01` | Tiến quân ca | `NS01` |
| `BN02` | Mùa xuân đầu tiên | `NS01` |
| `BN03` | Diễm xưa | `NS02` |
| `BN04` | Nối vòng tay lớn | `NS02` |
| `BN05` | Như có Bác trong ngày đại thắng | `NS03` |

**Bảng `BANTHUAM`**
| MaBTA | MaBN | CaSi | ThoiLuong |
| :--- | :--- | :--- | :---: |
| `T01` | `BN03` | Khánh Ly | 245 |
| `T02` | `BN04` | Khánh Ly | 198 |
| `T03` | `BN02` | Thanh Lam | 262 |
| `T04` | `BN03` | Hồng Nhung | 251 |
| `T05` | `BN05` | Thanh Lam | 230 |

> 🔍 **Cách đọc hình:** ô tô **vàng** có nhãn `PK` là khóa chính, ô tô **xanh** có nhãn `FK` là khóa ngoài (trường `MaHS` của bảng `DIEM` mang cả hai nhãn vì vừa thuộc khóa chính ghép vừa là khóa ngoài); dòng chữ nhỏ dưới tên trường là **kiểu dữ liệu**; mỗi hàng bên dưới là **một bản ghi**. Đường nối đi từ khóa chính (đầu chấm tròn, phía **1**) tới khóa ngoài (đầu mũi tên, phía **N**). Bấm vào hình để phóng to.

> 💡 Ví dụ đọc bảng: bảng `HOCSINH` có **5 bản ghi** và **5 trường**. Bản ghi thứ nhất cho biết học sinh `HS01` tên Nguyễn Văn An, học lớp `12A1`.

## 🔑 3. Các loại khóa
| Khóa | Đặc điểm | Ví dụ trong 3 CSDL đồng hành |
| :--- | :--- | :--- |
| **Khóa** (khóa dự tuyển) | Một hay nhiều trường xác định **duy nhất** mỗi bản ghi | Bảng `HOCSINH`: `MaHS` là khóa; nếu có thêm cột số CCCD thì `SoCCCD` cũng là khóa |
| **Khóa chính** (Primary Key) | Một khóa được **chọn** làm đại diện; giá trị **không trùng** và **không rỗng (NULL)**; mỗi bảng **chỉ có một** khóa chính | `MaLop`, `MaHS`, `MaSach`, `MaNS`, `MaBN`... |
| **Khóa ghép** | Khóa chính gồm **nhiều trường** | `DIEM` có khóa chính `(MaHS, MaMon)`: một HS có nhiều điểm (nhiều môn), một môn có nhiều điểm (nhiều HS), nhưng mỗi **cặp** HS – môn chỉ có **một** điểm |
| **Khóa ngoài** (Foreign Key) | Trường của bảng này **tham chiếu tới khóa chính** của bảng khác để liên kết; **được phép lặp lại** | `HOCSINH.MaLop` → `LOP.MaLop`; `MUONSACH.MaSach` → `SACH.MaSach`; `BANNHAC.MaNS` → `NHACSI.MaNS` |

**Vì sao không chọn `HoTen` làm khóa chính?** Vì có thể có hai học sinh **trùng họ tên** (trong ví dụ, bạn đọc `BD01` và học sinh `HS01` đều tên Nguyễn Văn An). Tương tự, hai bài hát khác nhau có thể trùng tên. **Khóa chính tốt** là mã số: ngắn gọn, ổn định, không bao giờ trùng.

**Cách tìm khóa chính của một bảng:** tự hỏi *"Trường nào (hoặc nhóm trường nào) đủ để phân biệt hai hàng bất kì?"*
- `MUONSACH`: một bạn đọc có thể mượn cùng một cuốn sách **nhiều lần**, nên `(MaBD, MaSach)` **chưa đủ** làm khóa → cần thêm `MaPhieu`.
- `BANTHUAM`: một bài hát có nhiều bản thu (`BN03` có `T01` và `T04`), một ca sĩ thu nhiều bài, nên cả `MaBN` lẫn `CaSi` đều lặp lại → dùng `MaBTA` làm khóa chính.

## 🔗 4. Liên kết giữa các bảng
| Kiểu liên kết | Ý nghĩa | Ví dụ | Cách thể hiện |
| :--- | :--- | :--- | :--- |
| **1 – N** (một – nhiều) | Một bản ghi bảng A ứng với **nhiều** bản ghi bảng B | Một **lớp** có nhiều **học sinh**; một **học sinh** có nhiều **điểm**; một **nhạc sĩ** sáng tác nhiều **bài hát**; một **bài hát** có nhiều **bản thu** | Đặt **khóa ngoài** ở bảng phía "nhiều": `HOCSINH.MaLop`, `DIEM.MaHS`, `BANNHAC.MaNS`, `BANTHUAM.MaBN` |
| **N – N** (nhiều – nhiều) | Mỗi bên đều ứng với **nhiều** bản ghi bên kia | Một bạn đọc mượn nhiều sách, một cuốn sách được nhiều bạn đọc mượn | Tách **bảng trung gian** chứa **2 khóa ngoài**: `MUONSACH(#MaBD, #MaSach)` |

```text
 🏫  LOP ──1───N── HOCSINH ──1───N── DIEM          (chuỗi 1 – N nối tiếp)
 🎵  NHACSI ──1───N── BANNHAC ──1───N── BANTHUAM   (chuỗi 1 – N nối tiếp)
 📚  BANDOC ──1───N── MUONSACH ──N───1── SACH      (N – N qua bảng trung gian)
```
> 🧠 CSDL học sinh và CSDL âm nhạc có **cùng một "khuôn"**: 3 bảng nối tiếp bằng 2 liên kết 1 – N. CSDL thư viện minh họa **quan hệ nhiều – nhiều**: bảng `MUONSACH` ở giữa có **2 khóa ngoài** nối `BANDOC` với `SACH`.

## 🛡️ 5. Ràng buộc toàn vẹn
**Ràng buộc toàn vẹn** là các điều kiện mà dữ liệu **luôn phải thỏa mãn**. Hệ QTCSDL tự động kiểm tra và **từ chối** những thay đổi vi phạm.
| Loại ràng buộc | Nội dung | Ví dụ vi phạm (bị từ chối) |
| :--- | :--- | :--- |
| **Miền giá trị** | Dữ liệu đúng kiểu và đúng phạm vi | Nhập `Diem = 11`; nhập `ThoiLuong = -5` |
| **Khóa chính** | Không trùng, không rỗng | Thêm học sinh mới cũng có mã `HS01`; thêm sách không có mã |
| **Toàn vẹn tham chiếu** | Giá trị khóa ngoài ở bảng con **phải có** ở khóa chính của bảng cha | Xem các tình huống bên dưới |

**Toàn vẹn tham chiếu – các tình huống hay thi:**
- 🏫 Thêm học sinh vào lớp `12A9` khi bảng `LOP` chưa có `12A9` → **từ chối**.
- 📚 Lập phiếu mượn sách `S99` khi bảng `SACH` không có `S99` → **từ chối**.
- 🎵 Thêm bài hát với `MaNS = 'NS09'` khi bảng `NHACSI` chưa có `NS09` → **từ chối**.
- Xóa nhạc sĩ `NS02` khi bảng `BANNHAC` vẫn còn bài của `NS02` → **từ chối** (hoặc xóa dây chuyền nếu được thiết lập).
- Ngược lại: thêm lớp `12A3` chưa có học sinh nào, hay nhạc sĩ chưa có bài hát nào → **hoàn toàn hợp lệ** (cha không bắt buộc phải có con).

## ⚠️ Lỗi thường gặp và bẫy đề thi
- **⚠️** *"Hàng là thuộc tính"* → **Sai.** Hàng = bản ghi; **cột** = thuộc tính.
- **⚠️** *"Một bảng có thể có nhiều khóa chính"* → **Sai.** Chỉ **một** khóa chính (có thể gồm nhiều trường – khóa ghép); nhưng có thể có **nhiều khóa ngoài** (`MUONSACH` có 2 khóa ngoài).
- **⚠️** *"Giá trị khóa ngoài không được trùng nhau"* → **Sai.** Nhiều học sinh cùng `MaLop = '12A1'`, nhiều bài cùng `MaNS = 'NS01'` là bình thường.
- **⚠️** Khóa ghép `(MaHS, MaMon)`: từng trường **riêng lẻ được lặp lại**, chỉ **cặp giá trị** là không được trùng.
- **⚠️** Khóa ngoài và khóa chính được tham chiếu phải **cùng kiểu dữ liệu**.

## 📝 Tự kiểm tra nhanh (làm xong rồi mới xem đáp án)
1. Bảng `SACH` mẫu ở trên có bao nhiêu bản ghi, bao nhiêu trường?
2. Trong bảng `BANNHAC`, trường nào là khóa ngoài? Nó tham chiếu tới bảng nào?
3. Liên kết giữa `BANDOC` và `SACH` là kiểu gì? Bảng nào thể hiện liên kết đó?
4. Lệnh thêm vào bảng `DIEM` bản ghi `('HS02', 'TIN', 7.0)` có bị từ chối không? Vì sao?

**Đáp án:** 1) 6 bản ghi, 5 trường · 2) `MaNS`, tham chiếu `NHACSI(MaNS)` · 3) **N – N**, thể hiện qua bảng trung gian `MUONSACH` · 4) **Bị từ chối**: cặp `(HS02, TIN)` đã có, trùng **khóa chính ghép**.

## ⚡ Tóm tắt – Ghi nhớ trong 30 giây
1. **Hàng = Bản ghi · Cột = Trường (thuộc tính)**; mỗi ô chỉ một giá trị.
2. **Khóa chính:** không trùng, không NULL, mỗi bảng một khóa chính (có thể là khóa ghép).
3. **Khóa ngoài:** tham chiếu khóa chính bảng khác, **được lặp lại** → tạo liên kết.
4. Quan hệ **1 – N**: khóa ngoài đặt ở phía "nhiều". Quan hệ **N – N**: tách **bảng trung gian** có 2 khóa ngoài (`MUONSACH`).
5. **Toàn vẹn tham chiếu:** con chỉ nhận giá trị mà cha đã có; không xóa cha khi còn con.
$MD$
  WHERE slug = 'bai-1-csdl-quan-he-khoa-va-sql-co-ban';
  GET DIAGNOSTICS v_count = ROW_COUNT;
  IF v_count <> 1 THEN RAISE EXCEPTION 'Không tìm thấy bài học %', 'bai-1-csdl-quan-he-khoa-va-sql-co-ban'; END IF;
  UPDATE public.lessons SET content_md = $MD$## 🎯 Mục tiêu bài học
Sau bài này, em cần:
- Biết **SQL** là gì và gồm 3 nhóm lệnh **DDL – DML – DCL**.
- Chọn đúng **kiểu dữ liệu** cho từng trường.
- Viết được lệnh **tạo CSDL** và **tạo bảng** có **khóa chính**, **khóa ngoài** và các ràng buộc (`NOT NULL`, `UNIQUE`, `DEFAULT`, `CHECK`).
- Viết được lệnh **thay đổi cấu trúc bảng** (`ALTER TABLE`) và **xóa bảng** (`DROP TABLE`).

> 🧩 **Nhắc lại 3 CSDL đồng hành** (đã thiết kế ở Bài 2). Bài này sẽ **tạo thật** các bảng đó bằng SQL:
> - 🏫 `LOP(MaLop, TenLop, SiSo)` · `HOCSINH(MaHS, HoTen, NgaySinh, GioiTinh, #MaLop)` · `DIEM(#MaHS, MaMon, Diem)`
> - 📚 `SACH(MaSach, TenSach, TacGia, TheLoai, DonGia)` · `BANDOC(MaBD, HoTen, Lop)` · `MUONSACH(MaPhieu, #MaBD, #MaSach, NgayMuon, NgayTra)`
> - 🎵 `NHACSI(MaNS, TenNS)` · `BANNHAC(MaBN, TenBN, #MaNS)` · `BANTHUAM(MaBTA, #MaBN, CaSi, ThoiLuong)`
>
> Các ví dụ dùng cú pháp **MySQL** (dùng với phần mềm HeidiSQL như trong sách giáo khoa).

## 📊 1. Ngôn ngữ SQL và 3 nhóm lệnh
**SQL** (Structured Query Language – ngôn ngữ truy vấn có cấu trúc) là ngôn ngữ chuẩn để làm việc với CSDL quan hệ. Hầu hết hệ QTCSDL (MySQL, SQL Server, Oracle, PostgreSQL...) đều dùng SQL.
| Nhóm | Tên đầy đủ | Lệnh | Tác động lên | Học ở |
| :--- | :--- | :--- | :--- | :--- |
| **DDL** | Ngôn ngữ **định nghĩa** dữ liệu | `CREATE`, `ALTER`, `DROP` | **Cấu trúc**: CSDL, bảng, cột, khóa | **Bài 3** |
| **DML** | Ngôn ngữ **thao tác** dữ liệu | `INSERT`, `UPDATE`, `DELETE`, `SELECT` | **Dữ liệu**: các bản ghi | Bài 4, 5 |
| **DCL** | Ngôn ngữ **kiểm soát** dữ liệu | `GRANT`, `REVOKE` | **Quyền** truy cập | Bài 6 |

**Quy ước viết lệnh SQL:**
- Mỗi lệnh kết thúc bằng dấu **chấm phẩy `;`**.
- Từ khóa SQL **không phân biệt hoa thường** (`CREATE` = `create`), nhưng nên viết hoa cho dễ đọc.
- Xâu kí tự và ngày tháng đặt trong **nháy đơn** `'...'`.
- Chú thích một dòng bắt đầu bằng `-- ` (hai gạch ngang và một dấu cách).

## 🧱 2. Kiểu dữ liệu thường dùng
| Kiểu | Ý nghĩa | Dùng cho trường nào trong 3 CSDL? |
| :--- | :--- | :--- |
| `INT` | Số nguyên | `SiSo`, `DonGia`, `ThoiLuong`, `MaPhieu` |
| `DECIMAL(4,2)` | Số thực: tối đa 4 chữ số, trong đó 2 chữ số sau dấu phẩy | `Diem` (vd `8.75`) |
| `FLOAT` | Số thực dấu phẩy động | Các số đo không cần chính xác tuyệt đối |
| `CHAR(n)` | Xâu **độ dài cố định** n kí tự | Mã có độ dài cố định: `MaLop CHAR(4)`, `MaHS CHAR(4)`, `MaSach CHAR(3)` |
| `VARCHAR(n)` | Xâu **độ dài thay đổi**, **tối đa** n kí tự | `HoTen VARCHAR(50)`, `TenSach VARCHAR(100)`, `TenBN VARCHAR(100)` |
| `DATE` | Ngày, dạng `'YYYY-MM-DD'` | `NgaySinh`, `NgayMuon`, `NgayTra` |
| `BOOLEAN` | Đúng/Sai (`TRUE`/`FALSE`) | Các trường có/không, vd "đã thanh toán" |

> 🔍 Mỗi hình bên dưới cho biết: tên bảng, tên trường, **kiểu dữ liệu** (chữ nhỏ dưới tên trường), khóa chính `PK`, khóa ngoài `FK` và đường liên kết giữa các bảng. Đối chiếu hình với câu lệnh `CREATE TABLE` để thấy mỗi dòng lệnh tạo ra phần nào của bảng.

> 💡 `CHAR(50)` luôn chiếm đủ 50 kí tự (thiếu thì thêm dấu cách); `VARCHAR(50)` chỉ chiếm đúng số kí tự thực tế. Họ tên dài ngắn khác nhau nên dùng `VARCHAR`.

## 🗄️ 3. Tạo, chọn và xóa cơ sở dữ liệu
```sql
CREATE DATABASE QuanLiHocTap;   -- tạo CSDL mới
CREATE DATABASE ThuVien;
CREATE DATABASE AmNhac;

USE AmNhac;                     -- chọn CSDL để làm việc (các lệnh sau áp dụng cho AmNhac)
DROP DATABASE AmNhac;           -- xóa cả CSDL (mất toàn bộ bảng và dữ liệu!)
```

## 🔑 4. Tạo bảng có khóa chính
**Cú pháp chung:**
```sql
CREATE TABLE TenBang (
  TenCot1 KieuDuLieu [Ràng buộc],
  TenCot2 KieuDuLieu [Ràng buộc],
  ...
  PRIMARY KEY (CotKhoa)
);
```
| Ràng buộc | Ý nghĩa | Ví dụ |
| :--- | :--- | :--- |
| `PRIMARY KEY` | Khóa chính: không trùng, không NULL | `MaHS CHAR(4) PRIMARY KEY` |
| `NOT NULL` | Không được bỏ trống | `HoTen VARCHAR(50) NOT NULL` |
| `UNIQUE` | Không được trùng (nhưng không phải khóa chính) | `TenLop VARCHAR(20) UNIQUE` |
| `DEFAULT giá_trị` | Giá trị mặc định khi không nhập | `SiSo INT DEFAULT 0` |
| `CHECK (điều kiện)` | Giá trị phải thỏa điều kiện | `CHECK (Diem BETWEEN 0 AND 10)` |
| `AUTO_INCREMENT` | Số nguyên tự tăng 1, 2, 3... (MySQL) | `MaPhieu INT AUTO_INCREMENT` |

**Hai cách khai báo khóa chính:**
```sql
-- Cách 1: viết PRIMARY KEY ngay sau cột (chỉ dùng khi khóa chính gồm 1 trường)
CREATE TABLE NHACSI (
  MaNS  CHAR(4)     PRIMARY KEY,
  TenNS VARCHAR(50) NOT NULL
);

-- Cách 2: khai báo ở cuối (BẮT BUỘC dùng cách này với khóa ghép)
CREATE TABLE LOP (
  MaLop  CHAR(4),
  TenLop VARCHAR(20) NOT NULL UNIQUE,
  SiSo   INT DEFAULT 0 CHECK (SiSo >= 0),
  PRIMARY KEY (MaLop)
);
```

## 🔗 5. Tạo bảng có khóa ngoài
**Cú pháp:** `FOREIGN KEY (CotKhoaNgoai) REFERENCES BangCha(CotKhoaChinh)`

> 🧠 **Quy tắc thứ tự:** Bảng **cha** (được tham chiếu) phải được tạo **trước**, bảng **con** (chứa khóa ngoài) tạo **sau**. Tạo `HOCSINH` khi chưa có `LOP` sẽ báo lỗi vì khóa ngoài tham chiếu tới bảng chưa tồn tại.

### 🏫 Tạo các bảng của CSDL QuanLiHocTap
![Hình: Cấu trúc các bảng của CSDL QuanLiHocTap sẽ được tạo (tên trường, kiểu dữ liệu, khóa)](/infographics/csdl-hoc-sinh-cau-truc.svg)

```sql
USE QuanLiHocTap;

-- (1) Bảng LOP: đã tạo ở mục 4 (cách 2)

CREATE TABLE HOCSINH (                      -- (2) con của LOP
  MaHS     CHAR(4)     PRIMARY KEY,
  HoTen    VARCHAR(50) NOT NULL,
  NgaySinh DATE,
  GioiTinh VARCHAR(3),
  MaLop    CHAR(4),
  FOREIGN KEY (MaLop) REFERENCES LOP(MaLop)
);

CREATE TABLE DIEM (                         -- (3) con của HOCSINH
  MaHS  CHAR(4),
  MaMon VARCHAR(6),                         -- mã môn: 'TIN', 'TOAN', 'VAN'...
  Diem  DECIMAL(4,2) CHECK (Diem BETWEEN 0 AND 10),
  PRIMARY KEY (MaHS, MaMon),                -- khóa chính GHÉP
  FOREIGN KEY (MaHS) REFERENCES HOCSINH(MaHS)
);
```

### 📚 Tạo các bảng của CSDL ThuVien
![Hình: Cấu trúc các bảng của CSDL ThuVien sẽ được tạo (tên trường, kiểu dữ liệu, khóa)](/infographics/csdl-thu-vien-cau-truc.svg)

```sql
USE ThuVien;

CREATE TABLE SACH (
  MaSach  CHAR(3)      PRIMARY KEY,
  TenSach VARCHAR(100) NOT NULL,
  TacGia  VARCHAR(50),
  TheLoai VARCHAR(30),
  DonGia  INT          CHECK (DonGia > 0)
);

CREATE TABLE BANDOC (
  MaBD  CHAR(4)     PRIMARY KEY,
  HoTen VARCHAR(50) NOT NULL,
  Lop   CHAR(4)
);

CREATE TABLE MUONSACH (
  MaPhieu  INT AUTO_INCREMENT PRIMARY KEY,  -- tự tăng: 1, 2, 3...
  MaBD     CHAR(4) NOT NULL,
  MaSach   CHAR(3) NOT NULL,
  NgayMuon DATE    NOT NULL,
  NgayTra  DATE,                            -- được để trống (NULL) khi chưa trả
  FOREIGN KEY (MaBD)   REFERENCES BANDOC(MaBD),
  FOREIGN KEY (MaSach) REFERENCES SACH(MaSach)
);
```

### 🎵 Tạo các bảng của CSDL AmNhac
![Hình: Cấu trúc các bảng của CSDL AmNhac sẽ được tạo (tên trường, kiểu dữ liệu, khóa)](/infographics/csdl-am-nhac-cau-truc.svg)

```sql
USE AmNhac;
-- NHACSI đã tạo ở mục 4

CREATE TABLE BANNHAC (
  MaBN  CHAR(4)      PRIMARY KEY,
  TenBN VARCHAR(100) NOT NULL,
  MaNS  CHAR(4),
  FOREIGN KEY (MaNS) REFERENCES NHACSI(MaNS)
);

CREATE TABLE BANTHUAM (
  MaBTA     CHAR(3) PRIMARY KEY,
  MaBN      CHAR(4) NOT NULL,
  CaSi      VARCHAR(50) NOT NULL,           -- ca sĩ thể hiện
  ThoiLuong INT     CHECK (ThoiLuong > 0),  -- tính bằng giây
  FOREIGN KEY (MaBN) REFERENCES BANNHAC(MaBN)
);
```
> 🔎 **So sánh 3 CSDL:** mỗi CSDL có đúng **3 bảng**. `MUONSACH` có **2 khóa ngoài** (nối bạn đọc với sách); `DIEM`, `BANTHUAM` có **1 khóa ngoài**. `DIEM` dùng **khóa ghép** `(MaHS, MaMon)` vì mỗi HS chỉ có một điểm mỗi môn; còn `MUONSACH`, `BANTHUAM` dùng **mã riêng** (`MaPhieu`, `MaBTA`) vì một người có thể mượn lại cùng một cuốn sách, một ca sĩ có thể thu âm một bài nhiều lần.

## 🔧 6. Thay đổi cấu trúc bảng: `ALTER TABLE`
Khi bảng **đã có dữ liệu** mà cần thay đổi cấu trúc, ta dùng `ALTER TABLE` (không cần xóa bảng tạo lại, dữ liệu cũ được giữ nguyên).
| Mục đích | Câu lệnh (MySQL) |
| :--- | :--- |
| Thêm cột | `ALTER TABLE HOCSINH ADD SoDT VARCHAR(11);` |
| Thêm cột có giá trị mặc định | `ALTER TABLE SACH ADD SoLuong INT DEFAULT 1;` |
| Sửa kiểu dữ liệu của cột | `ALTER TABLE BANNHAC MODIFY TenBN VARCHAR(150) NOT NULL;` |
| Đổi tên cột | `ALTER TABLE HOCSINH RENAME COLUMN SoDT TO DienThoai;` |
| Xóa cột | `ALTER TABLE HOCSINH DROP COLUMN DienThoai;` |
| Thêm khóa chính | `ALTER TABLE NHACSI ADD PRIMARY KEY (MaNS);` |
| Thêm khóa ngoài (có đặt tên) | `ALTER TABLE BANNHAC ADD CONSTRAINT fk_bn_ns FOREIGN KEY (MaNS) REFERENCES NHACSI(MaNS);` |
| Xóa khóa ngoài | `ALTER TABLE BANNHAC DROP FOREIGN KEY fk_bn_ns;` |
| Đổi tên bảng | `ALTER TABLE BANDOC RENAME TO DOCGIA;` |

**Ví dụ tình huống:** Thư viện muốn lưu thêm **năm xuất bản** cho mỗi cuốn sách:
```sql
ALTER TABLE SACH ADD NamXB INT;
```
→ Bảng `SACH` có thêm cột `NamXB`; 6 cuốn sách đã có vẫn giữ nguyên, cột mới của chúng nhận giá trị `NULL` cho đến khi được cập nhật bằng `UPDATE` (Bài 4).

## 🗑️ 7. Xóa bảng: `DROP TABLE`
```sql
DROP TABLE BANTHUAM;   -- xóa CẢ cấu trúc LẪN dữ liệu của bảng
```
- Muốn xóa **bảng cha** (vd `BANNHAC`) thì phải xóa **bảng con** đang tham chiếu tới nó (`BANTHUAM`) hoặc xóa khóa ngoài trước.
- Quy tắc: **tạo cha trước – con sau**; **xóa con trước – cha sau**.

## ⚠️ Lỗi thường gặp và bẫy đề thi
| Lỗi / Bẫy | Viết sai / Hiểu sai | Đúng |
| :--- | :--- | :--- |
| Dùng `ALTER` để sửa dữ liệu | `ALTER TABLE SACH SET DonGia = 50000` | Sửa **dữ liệu** dùng `UPDATE` (Bài 4); `ALTER` chỉ sửa **cấu trúc** |
| Nhầm `DROP` với `DELETE` | `DROP TABLE` chỉ xóa dữ liệu | `DROP TABLE` xóa **cả bảng**; `DELETE FROM` chỉ xóa **bản ghi**, bảng vẫn còn |
| Khóa ghép viết sau từng cột | `MaHS CHAR(4) PRIMARY KEY, MaMon VARCHAR(6) PRIMARY KEY` | `PRIMARY KEY (MaHS, MaMon)` (viết như bên trái là **lỗi**: một bảng không thể có 2 khóa chính) |
| Kiểu khóa ngoài không khớp | `MaNS INT` tham chiếu `NHACSI(MaNS CHAR(4))` | Khóa ngoài phải **cùng kiểu** với khóa chính được tham chiếu |
| Tạo bảng con trước bảng cha | Tạo `BANNHAC` trước `NHACSI` | Tạo `NHACSI` trước |
| Thiếu `REFERENCES` | `FOREIGN KEY (MaNS) NHACSI(MaNS)` | `FOREIGN KEY (MaNS) REFERENCES NHACSI(MaNS)` |
| Hiểu sai `VARCHAR(50)` | Luôn chiếm 50 kí tự | **Tối đa** 50 kí tự (luôn chiếm đủ là `CHAR(50)`) |

## 📝 Tự kiểm tra nhanh (làm xong rồi mới xem đáp án)
1. Lệnh `ALTER TABLE NHACSI ADD QueQuan VARCHAR(50);` thuộc nhóm lệnh nào? Tác dụng gì?
2. Trong CSDL ThuVien, phải tạo bảng nào trước: `SACH`, `BANDOC` hay `MUONSACH`? Vì sao?
3. Viết lệnh tạo bảng `BANDOC(MaBD, HoTen, Lop)` với `MaBD` là khóa chính kiểu `CHAR(4)`, `HoTen` không được bỏ trống.
4. Đúng hay sai: "Lệnh `DROP TABLE NHACSI;` luôn thực hiện được dù bảng `BANNHAC` đang tham chiếu tới `NHACSI`."

**Đáp án:** 1) **DDL**; thêm cột `QueQuan` vào bảng `NHACSI` · 2) `SACH` và `BANDOC` trước (bảng cha), `MUONSACH` sau vì chứa khóa ngoài tham chiếu 2 bảng kia · 3) `CREATE TABLE BANDOC (MaBD CHAR(4) PRIMARY KEY, HoTen VARCHAR(50) NOT NULL, Lop CHAR(4));` · 4) **Sai**, bảng cha đang được tham chiếu sẽ không xóa được.

## ⚡ Tóm tắt – Ghi nhớ trong 30 giây
1. **DDL** = `CREATE / ALTER / DROP` → tác động lên **cấu trúc**.
2. Khóa chính: `PRIMARY KEY`; khóa ghép: `PRIMARY KEY (cot1, cot2)` ở cuối; khóa ngoài: `FOREIGN KEY (...) REFERENCES Cha(...)`.
3. Ràng buộc: `NOT NULL`, `UNIQUE`, `DEFAULT`, `CHECK`, `AUTO_INCREMENT`.
4. Tạo **cha trước, con sau**; xóa **con trước, cha sau**.
5. `ALTER TABLE ... ADD / MODIFY / RENAME COLUMN / DROP COLUMN / ADD CONSTRAINT` sửa **cấu trúc**, dữ liệu cũ vẫn giữ nguyên.
$MD$
  WHERE slug = 'bai-3-sql-tao-csdl-tao-bang-khoa-chinh-khoa-ngoai-sua-cau-truc';
  GET DIAGNOSTICS v_count = ROW_COUNT;
  IF v_count <> 1 THEN RAISE EXCEPTION 'Không tìm thấy bài học %', 'bai-3-sql-tao-csdl-tao-bang-khoa-chinh-khoa-ngoai-sua-cau-truc'; END IF;
  UPDATE public.lessons SET content_md = $MD$## 🎯 Mục tiêu bài học
Sau bài này, em cần:
- Viết đúng lệnh **thêm** (`INSERT`), **sửa** (`UPDATE`), **xóa** (`DELETE`) bản ghi.
- Dự đoán được **bảng thay đổi thế nào** sau khi chạy một dãy lệnh.
- Giải thích khi nào hệ QTCSDL **từ chối** lệnh vì vi phạm khóa chính, khóa ngoài hoặc ràng buộc.

> 🧩 **Nhắc lại 3 CSDL đồng hành** (cấu trúc và dữ liệu mẫu ở Bài 2, lệnh tạo bảng ở Bài 3):
> - 🏫 `LOP(MaLop, TenLop, SiSo)` · `HOCSINH(MaHS, HoTen, NgaySinh, GioiTinh, #MaLop)` · `DIEM(#MaHS, MaMon, Diem)`
> - 📚 `SACH(MaSach, TenSach, TacGia, TheLoai, DonGia)` · `BANDOC(MaBD, HoTen, Lop)` · `MUONSACH(MaPhieu, #MaBD, #MaSach, NgayMuon, NgayTra)`
> - 🎵 `NHACSI(MaNS, TenNS)` · `BANNHAC(MaBN, TenBN, #MaNS)` · `BANTHUAM(MaBTA, #MaBN, CaSi, ThoiLuong)`

## 🖼️ Dữ liệu mẫu dùng trong bài
Các ví dụ trong bài đều chạy trên dữ liệu ở 3 hình dưới đây (bấm vào hình để phóng to).

![Hình: CSDL QuanLiHocTap – cấu trúc và bản ghi mẫu](/infographics/csdl-hoc-sinh-du-lieu.svg)

![Hình: CSDL ThuVien – cấu trúc và bản ghi mẫu](/infographics/csdl-thu-vien-du-lieu.svg)

![Hình: CSDL AmNhac – cấu trúc và bản ghi mẫu](/infographics/csdl-am-nhac-du-lieu.svg)


Bảng vừa tạo bằng `CREATE TABLE` (Bài 3) còn **trống**. Ba lệnh `INSERT`, `UPDATE`, `DELETE` thuộc nhóm **DML** giúp ta đưa dữ liệu vào và giữ cho dữ liệu luôn đúng với thực tế.

## ➕ 1. Thêm bản ghi: `INSERT INTO ... VALUES`
**Cú pháp:**
```sql
INSERT INTO TenBang (cot1, cot2, ...) VALUES (giatri1, giatri2, ...);
```
**Ví dụ với 3 CSDL đồng hành:**
```sql
-- 🏫 Cách 1 (khuyên dùng): liệt kê tên cột, giá trị khớp ĐÚNG THỨ TỰ cột đã liệt kê
INSERT INTO LOP (MaLop, TenLop, SiSo) VALUES ('12A1', 'Lớp 12A1', 40);

-- 🏫 Cách 2: không liệt kê cột → phải nhập ĐỦ giá trị cho MỌI cột, đúng thứ tự lúc tạo bảng
INSERT INTO LOP VALUES ('12A2', 'Lớp 12A2', 38);

-- 📚 Thêm nhiều bản ghi trong một lệnh (các bộ giá trị cách nhau dấu phẩy)
INSERT INTO SACH (MaSach, TenSach, TacGia, TheLoai, DonGia) VALUES
  ('S01', 'Dế Mèn phiêu lưu kí', 'Tô Hoài', 'Văn học', 45000),
  ('S02', 'Tắt đèn', 'Ngô Tất Tố', 'Văn học', 38000);

-- 📚 MaPhieu tự tăng, NgayTra chưa có → không cần nhập 2 cột này
INSERT INTO MUONSACH (MaBD, MaSach, NgayMuon) VALUES ('BD01', 'S04', '2026-10-20');

-- 🎵 Thêm nhạc sĩ, rồi mới thêm bài hát của nhạc sĩ đó (cha trước, con sau)
INSERT INTO NHACSI (MaNS, TenNS) VALUES ('NS01', 'Văn Cao');
INSERT INTO BANNHAC (MaBN, TenBN, MaNS) VALUES ('BN01', 'Tiến quân ca', 'NS01');
```
**Lưu ý khi viết giá trị:**
- **Xâu** và **ngày** đặt trong **nháy đơn**: `'Văn Cao'`, `'2026-10-20'`. **Số** thì **không** đặt trong nháy: `40`, `45000`.
- Cột **không được nhập** sẽ nhận giá trị `DEFAULT` (nếu có), giá trị tự tăng (nếu `AUTO_INCREMENT`), còn lại là `NULL`.
- Số giá trị phải **bằng** số cột được liệt kê.

## ✏️ 2. Sửa dữ liệu: `UPDATE ... SET ... WHERE`
**Cú pháp:**
```sql
UPDATE TenBang SET cot1 = giatri1, cot2 = giatri2 WHERE dieu_kien;
```
- `SET` cho biết **sửa cột nào thành giá trị gì** (có thể sửa nhiều cột, cách nhau dấu phẩy).
- `WHERE` cho biết **sửa những bản ghi nào**.

```sql
-- 🏫 Chuyển học sinh HS02 sang lớp 12A2
UPDATE HOCSINH SET MaLop = '12A2' WHERE MaHS = 'HS02';

-- 🏫 Phúc khảo: điểm Tin của HS04 được nâng lên 6.0
UPDATE DIEM SET Diem = 6.0 WHERE MaHS = 'HS04' AND MaMon = 'TIN';

-- 📚 Bạn đọc trả sách ở phiếu số 2
UPDATE MUONSACH SET NgayTra = '2026-10-27' WHERE MaPhieu = 2;

-- 📚 Giảm giá 10% cho mọi sách thể loại Khoa học (giá trị mới tính từ giá trị cũ)
UPDATE SACH SET DonGia = DonGia * 0.9 WHERE TheLoai = 'Khoa học';

-- 🎵 Bản thu T03 được biên tập lại, thời lượng còn 255 giây
UPDATE BANTHUAM SET ThoiLuong = 255 WHERE MaBTA = 'T03';
```
> 💡 Mỗi lệnh `UPDATE` chỉ sửa dữ liệu của **một bảng**. Muốn sửa cả bảng `BANNHAC` lẫn `BANTHUAM` phải viết **hai** lệnh.

## 🗑️ 3. Xóa bản ghi: `DELETE FROM ... WHERE`
**Cú pháp:**
```sql
DELETE FROM TenBang WHERE dieu_kien;
```
```sql
-- 🏫 Xóa điểm môn Toán của học sinh HS01
DELETE FROM DIEM WHERE MaHS = 'HS01' AND MaMon = 'TOAN';

-- 📚 Xóa các phiếu mượn đã trả trước ngày 01/11/2026
DELETE FROM MUONSACH WHERE NgayTra < '2026-11-01';

-- 🎵 Xóa bản thu âm T05
DELETE FROM BANTHUAM WHERE MaBTA = 'T05';
```
> ❗ **Nguy hiểm: thiếu `WHERE`!** `UPDATE SACH SET DonGia = 0;` đặt giá **mọi** cuốn sách bằng 0. `DELETE FROM BANTHUAM;` xóa **toàn bộ** bản thu âm (bảng vẫn còn nhưng trống rỗng). Luôn kiểm tra kĩ `WHERE` trước khi chạy.

## 🛡️ 4. Khi nào hệ QTCSDL từ chối lệnh?
Hệ QTCSDL tự kiểm tra các ràng buộc đã khai báo ở Bài 3. Lệnh nào vi phạm sẽ **bị từ chối**, dữ liệu **giữ nguyên**.
| Lệnh | Kết quả | Lí do |
| :--- | :--- | :--- |
| 🏫 `INSERT INTO HOCSINH (MaHS, HoTen, MaLop) VALUES ('HS01', 'Lý Văn Phú', '12A1');` | **Từ chối** | `HS01` đã có → trùng **khóa chính** |
| 🏫 `INSERT INTO HOCSINH (MaHS, HoTen, MaLop) VALUES ('HS06', 'Lý Văn Phú', '12A9');` | **Từ chối** | Bảng `LOP` không có `12A9` → vi phạm **toàn vẹn tham chiếu** |
| 🏫 `INSERT INTO DIEM VALUES ('HS05', 'TOAN', 11);` | **Từ chối** | Vi phạm `CHECK (Diem BETWEEN 0 AND 10)` → **miền giá trị** |
| 📚 `INSERT INTO SACH (MaSach, TacGia) VALUES ('S07', 'Nam Cao');` | **Từ chối** | Thiếu `TenSach` mà cột này `NOT NULL` |
| 📚 `INSERT INTO MUONSACH (MaBD, MaSach, NgayMuon) VALUES ('BD02', 'S99', '2026-12-10');` | **Từ chối** | Không có sách `S99` → vi phạm **toàn vẹn tham chiếu** |
| 🎵 `DELETE FROM NHACSI WHERE MaNS = 'NS02';` | **Từ chối** (mặc định) | Bảng `BANNHAC` còn bài của `NS02` → bản ghi cha đang được tham chiếu |
| 🎵 `DELETE FROM BANNHAC WHERE MaBN = 'BN01';` | **Thực hiện được** | `BN01` (Tiến quân ca) chưa có bản thu nào trong `BANTHUAM` |
| 🎵 `UPDATE BANTHUAM SET MaBN = 'BN09' WHERE MaBTA = 'T01';` | **Từ chối** | Không có bài hát `BN09` |

> 🧠 **Thứ tự đúng:** **thêm** dữ liệu vào **bảng cha trước** rồi đến **bảng con**; **xóa** thì **bảng con trước**, bảng cha sau. Muốn xóa nhạc sĩ `NS02` phải xóa các bản thu, rồi các bài hát của `NS02` trước.

## 🛠️ 5. Thực hành: dự đoán bảng sau khi chạy lệnh

### 📚 Ví dụ 1: Bảng `SACH`
Bảng `SACH` ban đầu (như Bài 2):
| MaSach | TenSach | TheLoai | DonGia |
| :--- | :--- | :--- | :---: |
| `S01` | Dế Mèn phiêu lưu kí | Văn học | 45000 |
| `S02` | Tắt đèn | Văn học | 38000 |
| `S03` | Số đỏ | Văn học | 52000 |
| `S04` | Lược sử thời gian | Khoa học | 120000 |
| `S05` | Nhà giả kim | Văn học | 79000 |
| `S06` | Vũ trụ | Khoa học | 150000 |

Chạy lần lượt:
```sql
UPDATE SACH SET DonGia = DonGia * 0.9 WHERE TheLoai = 'Khoa học';  -- (1)
DELETE FROM SACH WHERE DonGia < 40000;                              -- (2)
INSERT INTO SACH (MaSach, TenSach, TacGia, TheLoai, DonGia)
VALUES ('S07', 'Chí Phèo', 'Nam Cao', 'Văn học', 30000);            -- (3)
```
**Phân tích từng bước:**
- (1) Chỉ `S04`, `S06` là Khoa học: `120000 × 0.9 = 108000`; `150000 × 0.9 = 135000`.
- (2) Chỉ `S02` có giá `38000 < 40000` → bị xóa.
- (3) Thêm `S07`. Lưu ý: lệnh (2) **đã chạy xong trước**, nên `S07` dù giá 30000 **không** bị xóa.

**Kết quả:**
| MaSach | TenSach | TheLoai | DonGia |
| :--- | :--- | :--- | :---: |
| `S01` | Dế Mèn phiêu lưu kí | Văn học | 45000 |
| `S03` | Số đỏ | Văn học | 52000 |
| `S04` | Lược sử thời gian | Khoa học | 108000 |
| `S05` | Nhà giả kim | Văn học | 79000 |
| `S06` | Vũ trụ | Khoa học | 135000 |
| `S07` | Chí Phèo | Văn học | 30000 |

### 🏫 Ví dụ 2: Bảng `DIEM`
Từ bảng `DIEM` mẫu (8 bản ghi, Bài 2), chạy:
```sql
UPDATE DIEM SET Diem = Diem + 0.5 WHERE MaMon = 'TIN' AND Diem < 7;
DELETE FROM DIEM WHERE MaMon = 'TOAN' AND Diem < 8;
```
- Lệnh 1: các điểm Tin dưới 7 là `HS02` (6.5) và `HS04` (5.5) → thành **7.0** và **6.0**. `HS05` có 7.0, **không** nhỏ hơn 7 nên giữ nguyên.
- Lệnh 2: điểm Toán dưới 8 chỉ có `HS01` (7.5) → bị xóa. `HS02` có 8.0 **không** nhỏ hơn 8 nên còn.
- Bảng còn **7 bản ghi**.

### 🎵 Ví dụ 3: Chuỗi thao tác trên CSDL AmNhac
```sql
INSERT INTO BANNHAC (MaBN, TenBN, MaNS) VALUES ('BN06', 'Hà Nội niềm tin và hy vọng', 'NS03'); -- (1)
INSERT INTO BANTHUAM (MaBTA, MaBN, CaSi, ThoiLuong) VALUES ('T06', 'BN06', 'Thanh Lam', 210);    -- (2)
UPDATE BANTHUAM SET ThoiLuong = ThoiLuong + 10 WHERE CaSi = 'Khánh Ly';                          -- (3)
DELETE FROM BANTHUAM WHERE ThoiLuong > 250;                                        -- (4)
```
- (1) Thêm bài hát `BN06` của nhạc sĩ `NS03` (đã có) → bảng `BANNHAC` có 6 bản ghi.
- (2) Hợp lệ vì bài hát `BN06` vừa được thêm → `BANTHUAM` có 6 bản ghi.
- (3) Bản thu của Khánh Ly: `T01` 245 → **255**, `T02` 198 → **208**.
- (4) Các bản thu dài hơn 250 giây: `T01` (255), `T03` (262), `T04` (251) → bị xóa. `BANTHUAM` còn `T02`, `T05`, `T06`.
> 💡 Nếu đảo thứ tự, chạy (2) **trước** (1), lệnh (2) sẽ **bị từ chối** vì bài hát `BN06` chưa tồn tại.

## ⚠️ Lỗi thường gặp và bẫy đề thi
| Lỗi / Bẫy | Viết sai / Hiểu sai | Đúng |
| :--- | :--- | :--- |
| Thiếu `WHERE` | Nghĩ chỉ sửa/xóa một dòng | `UPDATE` / `DELETE` không có `WHERE` tác động lên **mọi** bản ghi |
| Nhầm `DELETE` với `DROP` | `DELETE FROM SACH;` xóa luôn bảng | `DELETE FROM SACH;` xóa hết bản ghi, **bảng còn**; `DROP TABLE SACH;` xóa **cả bảng** |
| Thiếu `SET` | `UPDATE SACH DonGia = 0 WHERE ...` | `UPDATE SACH SET DonGia = 0 WHERE ...` |
| Thiếu `FROM` | `DELETE SACH WHERE ...` | `DELETE FROM SACH WHERE ...` (chuẩn SQL) |
| Dùng `UPDATE` để thêm bản ghi | `UPDATE NHACSI SET MaNS = 'NS04' ...` để thêm nhạc sĩ mới | Thêm bản ghi mới dùng `INSERT` |
| `INSERT` không liệt kê cột | Nhập thiếu giá trị | Phải nhập **đủ** giá trị cho mọi cột, **đúng thứ tự** |
| Xâu không có nháy | `WHERE MaNS = NS01` | `WHERE MaNS = 'NS01'` |
| Nghĩ bị từ chối là "lỗi máy" | — | Đó là hệ QTCSDL **bảo vệ tính toàn vẹn** của dữ liệu |

## 📝 Tự kiểm tra nhanh (làm xong rồi mới xem đáp án)
1. Viết lệnh thêm học sinh `HS06`, họ tên `Đỗ Gia Huy`, lớp `12A3` vào bảng `HOCSINH`.
2. Viết lệnh ghi nhận phiếu mượn số 4 đã trả sách vào ngày `2026-11-22`.
3. Từ bảng `BANTHUAM` mẫu, lệnh `DELETE FROM BANTHUAM WHERE MaBN = 'BN03';` xóa bao nhiêu bản ghi?
4. Lệnh `DELETE FROM LOP WHERE MaLop = '12A3';` có thực hiện được với dữ liệu mẫu ở Bài 2 không? Còn sau khi đã chạy câu 1 thì sao?

**Đáp án:** 1) `INSERT INTO HOCSINH (MaHS, HoTen, MaLop) VALUES ('HS06', 'Đỗ Gia Huy', '12A3');` · 2) `UPDATE MUONSACH SET NgayTra = '2026-11-22' WHERE MaPhieu = 4;` · 3) **2** bản ghi (`T01` và `T04`) · 4) Với dữ liệu mẫu: **được**, vì lớp `12A3` chưa có học sinh nào. Sau câu 1: **bị từ chối**, vì `HS06` đang tham chiếu tới `12A3`.

## ⚡ Tóm tắt – Ghi nhớ trong 30 giây
1. Thêm: `INSERT INTO Bang (cot, ...) VALUES (...);`
2. Sửa: `UPDATE Bang SET cot = giá_trị WHERE điều_kiện;`
3. Xóa: `DELETE FROM Bang WHERE điều_kiện;`
4. **Luôn kiểm tra `WHERE`**: thiếu `WHERE` là tác động lên **toàn bộ** bảng.
5. Thêm: **cha trước**, con sau · Xóa: **con trước**, cha sau. Vi phạm khóa chính, khóa ngoài, `CHECK`, `NOT NULL` → **bị từ chối**.
$MD$
  WHERE slug = 'bai-4-sql-cap-nhat-du-lieu-insert-update-delete';
  GET DIAGNOSTICS v_count = ROW_COUNT;
  IF v_count <> 1 THEN RAISE EXCEPTION 'Không tìm thấy bài học %', 'bai-4-sql-cap-nhat-du-lieu-insert-update-delete'; END IF;
  UPDATE public.lessons SET content_md = $MD$## 🎯 Mục tiêu bài học
Sau bài này, em cần:
- Viết và đọc hiểu câu lệnh `SELECT ... FROM ... WHERE ... ORDER BY`.
- Lọc dữ liệu với các phép so sánh, `AND/OR/NOT`, `BETWEEN`, `IN`, `LIKE`, `IS NULL`.
- **Kết nối nhiều bảng** bằng `INNER JOIN ... ON` qua cặp khóa chính – khóa ngoài.
- **Thống kê** với `COUNT`, `SUM`, `AVG`, `MAX`, `MIN`, `GROUP BY`, `HAVING`.
- **Dự đoán chính xác kết quả** của một câu truy vấn trên bảng dữ liệu cho trước.

> 🧩 **Nhắc lại 3 CSDL đồng hành** (dữ liệu mẫu đầy đủ ở **Bài 2**: mọi kết quả trong bài này đều tính từ dữ liệu đó):
> - 🏫 `LOP(MaLop, TenLop, SiSo)` · `HOCSINH(MaHS, HoTen, NgaySinh, GioiTinh, #MaLop)` · `DIEM(#MaHS, MaMon, Diem)`
> - 📚 `SACH(MaSach, TenSach, TacGia, TheLoai, DonGia)` · `BANDOC(MaBD, HoTen, Lop)` · `MUONSACH(MaPhieu, #MaBD, #MaSach, NgayMuon, NgayTra)`
> - 🎵 `NHACSI(MaNS, TenNS)` · `BANNHAC(MaBN, TenBN, #MaNS)` · `BANTHUAM(MaBTA, #MaBN, CaSi, ThoiLuong)`

## 🖼️ Dữ liệu mẫu dùng trong bài
Các ví dụ trong bài đều chạy trên dữ liệu ở 3 hình dưới đây (bấm vào hình để phóng to).

![Hình: CSDL QuanLiHocTap – cấu trúc và bản ghi mẫu](/infographics/csdl-hoc-sinh-du-lieu.svg)

![Hình: CSDL ThuVien – cấu trúc và bản ghi mẫu](/infographics/csdl-thu-vien-du-lieu.svg)

![Hình: CSDL AmNhac – cấu trúc và bản ghi mẫu](/infographics/csdl-am-nhac-du-lieu.svg)


Lưu dữ liệu là để **khai thác**. Câu lệnh `SELECT` (nhóm **DML**) trả lời các câu hỏi như *"Lớp 12A1 có những ai?"*, *"Ai đang mượn sách chưa trả?"*, *"Ca sĩ nào đã thu âm bài Diễm xưa?"*. `SELECT` **chỉ đọc**, không làm thay đổi dữ liệu.

## 🗺️ 1. Cấu trúc câu lệnh SELECT
```sql
SELECT [DISTINCT] cột1, cột2, ...      -- (5) lấy những cột nào
FROM Bang1 [INNER JOIN Bang2 ON ...]   -- (1) từ bảng nào
WHERE điều_kiện_lọc_bản_ghi            -- (2) lọc từng bản ghi
GROUP BY cột_nhóm                      -- (3) gom nhóm để thống kê
HAVING điều_kiện_lọc_nhóm              -- (4) lọc các nhóm
ORDER BY cột [ASC | DESC];             -- (6) sắp xếp kết quả
```
- Chỉ `SELECT` và `FROM` là **bắt buộc**; các mệnh đề khác dùng khi cần, nhưng phải viết **đúng thứ tự** như trên.
- Số trong ngoặc là **thứ tự máy thực hiện**: `FROM/JOIN → WHERE → GROUP BY → HAVING → SELECT → ORDER BY`.

## 🔎 2. Truy vấn trên một bảng

### Chọn cột và lọc bản ghi
```sql
SELECT * FROM HOCSINH;                                     -- * = lấy MỌI cột, mọi bản ghi
SELECT HoTen, NgaySinh FROM HOCSINH WHERE MaLop = '12A1';  -- chọn 2 cột, chỉ lớp 12A1
```
Kết quả câu thứ hai:
| HoTen | NgaySinh |
| :--- | :--- |
| Nguyễn Văn An | 2008-03-15 |
| Trần Thị Bình | 2008-11-02 |
| Nguyễn Hoàng Em | 2008-05-30 |

### Các phép dùng trong `WHERE`
| Phép | Ví dụ | Ý nghĩa |
| :--- | :--- | :--- |
| `=`, `<>`, `>`, `>=`, `<`, `<=` | `DonGia >= 50000` | So sánh (`<>` là **khác**) |
| `AND`, `OR`, `NOT` | `TheLoai = 'Văn học' AND DonGia < 50000` | Kết hợp điều kiện |
| `BETWEEN a AND b` | `Diem BETWEEN 6.5 AND 8` | Từ a đến b, **gồm cả a và b** |
| `IN (...)` | `MaNS IN ('NS01', 'NS03')` | Thuộc danh sách (thay cho nhiều `OR`) |
| `LIKE` | `HoTen LIKE 'Nguyễn%'` | So khớp mẫu: `%` thay **nhiều** kí tự (kể cả 0 kí tự), `_` thay **đúng 1** kí tự |
| `IS NULL` / `IS NOT NULL` | `NgayTra IS NULL` | Kiểm tra ô **trống** (**không** viết `= NULL`) |

**Ví dụ trên 3 CSDL (kèm kết quả):**
| Câu truy vấn | Kết quả |
| :--- | :--- |
| 🏫 `SELECT HoTen FROM HOCSINH WHERE HoTen LIKE 'Nguyễn%';` | Nguyễn Văn An, Nguyễn Hoàng Em |
| 🏫 `SELECT DISTINCT MaLop FROM HOCSINH;` | `12A1`, `12A2` *(mỗi lớp chỉ hiện một lần)* |
| 📚 `SELECT TenSach, DonGia FROM SACH WHERE TheLoai = 'Văn học' AND DonGia BETWEEN 40000 AND 80000;` | Dế Mèn phiêu lưu kí 45000 · Số đỏ 52000 · Nhà giả kim 79000 |
| 📚 `SELECT MaPhieu, MaBD, MaSach FROM MUONSACH WHERE NgayTra IS NULL;` | Phiếu 2 (`BD01`, `S04`) · Phiếu 4 (`BD03`, `S01`) · Phiếu 5 (`BD02`, `S05`) |
| 🎵 `SELECT TenBN FROM BANNHAC WHERE MaNS IN ('NS01', 'NS03');` | Tiến quân ca · Mùa xuân đầu tiên · Như có Bác trong ngày đại thắng |
| 🎵 `SELECT MaBTA FROM BANTHUAM WHERE NOT (ThoiLuong > 240);` | `T02` (198) · `T05` (230) |

### Sắp xếp với `ORDER BY`
```sql
SELECT MaHS, Diem FROM DIEM WHERE MaMon = 'TIN' ORDER BY Diem DESC;
```
| MaHS | Diem |
| :--- | :---: |
| HS01 | 9.0 |
| HS03 | 8.0 |
| HS05 | 7.0 |
| HS02 | 6.5 |
| HS04 | 5.5 |
- `ASC` = **tăng dần** (mặc định, có thể bỏ qua) · `DESC` = **giảm dần**.
- Sắp theo nhiều cột: `ORDER BY TheLoai ASC, DonGia DESC` → sắp theo thể loại trước, cùng thể loại thì giá cao đứng trước.

## 🔗 3. Kết nối nhiều bảng: `INNER JOIN ... ON`
Bảng `BANNHAC` chỉ lưu **mã** nhạc sĩ (`MaNS`), không lưu **tên**. Muốn in tên bài hát **kèm tên nhạc sĩ**, ta phải **ghép** hai bảng theo cặp khóa ngoài – khóa chính.

**Cú pháp:**
```sql
SELECT ...
FROM BangA INNER JOIN BangB ON BangA.khoa_ngoai = BangB.khoa_chinh;
```
`INNER JOIN` ghép mỗi bản ghi của bảng A với bản ghi **khớp** điều kiện `ON` ở bảng B; bản ghi nào **không khớp** thì **không** xuất hiện trong kết quả.

### 🎵 Ví dụ 1: Các bài hát của nhạc sĩ Văn Cao
```sql
SELECT b.TenBN, n.TenNS
FROM BANNHAC AS b
INNER JOIN NHACSI AS n ON b.MaNS = n.MaNS
WHERE n.TenNS = 'Văn Cao';
```
| TenBN | TenNS |
| :--- | :--- |
| Tiến quân ca | Văn Cao |
| Mùa xuân đầu tiên | Văn Cao |
- `AS b`, `AS n` là **bí danh** (tên gọi tắt) của bảng, giúp câu lệnh ngắn gọn.
- Cột có ở cả hai bảng (`MaNS`) phải ghi rõ **bảng nào**: `b.MaNS`, `n.MaNS`.

### 🎵 Ví dụ 2: Ca sĩ nào đã thu âm bài "Diễm xưa"?
```sql
SELECT t.CaSi, t.ThoiLuong
FROM BANTHUAM AS t
INNER JOIN BANNHAC AS b ON t.MaBN = b.MaBN
WHERE b.TenBN = 'Diễm xưa';
```
| CaSi | ThoiLuong |
| :--- | :---: |
| Khánh Ly | 245 |
| Hồng Nhung | 251 |

**Ghép cả 3 bảng:** mỗi bản thu kèm tên bài hát và tên nhạc sĩ.
```sql
SELECT t.MaBTA, b.TenBN, n.TenNS, t.CaSi
FROM BANTHUAM AS t
INNER JOIN BANNHAC AS b ON t.MaBN = b.MaBN
INNER JOIN NHACSI  AS n ON b.MaNS = n.MaNS
ORDER BY t.MaBTA;
```
| MaBTA | TenBN | TenNS | CaSi |
| :--- | :--- | :--- | :--- |
| T01 | Diễm xưa | Trịnh Công Sơn | Khánh Ly |
| T02 | Nối vòng tay lớn | Trịnh Công Sơn | Khánh Ly |
| T03 | Mùa xuân đầu tiên | Văn Cao | Thanh Lam |
| T04 | Diễm xưa | Trịnh Công Sơn | Hồng Nhung |
| T05 | Như có Bác trong ngày đại thắng | Phạm Tuyên | Thanh Lam |

### 📚 Ví dụ 3: Danh sách bạn đọc đang mượn sách chưa trả
```sql
SELECT bd.HoTen, s.TenSach, m.NgayMuon
FROM MUONSACH AS m
INNER JOIN BANDOC AS bd ON m.MaBD = bd.MaBD
INNER JOIN SACH   AS s  ON m.MaSach = s.MaSach
WHERE m.NgayTra IS NULL
ORDER BY m.NgayMuon;
```
| HoTen | TenSach | NgayMuon |
| :--- | :--- | :--- |
| Nguyễn Văn An | Lược sử thời gian | 2026-10-20 |
| Vũ Thảo Linh | Dế Mèn phiêu lưu kí | 2026-11-15 |
| Lê Minh Châu | Nhà giả kim | 2026-12-01 |

### 🏫 Ví dụ 4: Họ tên, tên lớp và điểm Tin từ 8 trở lên
```sql
SELECT hs.HoTen, l.TenLop, d.Diem
FROM HOCSINH AS hs
INNER JOIN LOP  AS l ON hs.MaLop = l.MaLop
INNER JOIN DIEM AS d ON hs.MaHS  = d.MaHS
WHERE d.MaMon = 'TIN' AND d.Diem >= 8
ORDER BY d.Diem DESC;
```
| HoTen | TenLop | Diem |
| :--- | :--- | :---: |
| Nguyễn Văn An | Lớp 12A1 | 9.0 |
| Lê Minh Châu | Lớp 12A2 | 8.0 |

> 🧠 **Mẹo viết JOIN:** nhìn lược đồ, đi theo "đường" khóa ngoài → khóa chính. Ghép n bảng cần **n – 1** điều kiện `ON`. Bài hát → nhạc sĩ: `BANNHAC.MaNS = NHACSI.MaNS`; bản thu → bài hát: `BANTHUAM.MaBN = BANNHAC.MaBN`.

## 📊 4. Thống kê: hàm gộp, `GROUP BY`, `HAVING`
| Hàm | Ý nghĩa | Ví dụ (kết quả) |
| :--- | :--- | :--- |
| `COUNT(*)` | Đếm số bản ghi | `SELECT COUNT(*) FROM SACH;` → `6` |
| `SUM(cot)` | Tổng | `SELECT SUM(ThoiLuong) FROM BANTHUAM;` → `1186` |
| `AVG(cot)` | Trung bình | `SELECT AVG(Diem) FROM DIEM WHERE MaMon = 'TIN';` → `7.2` |
| `MAX(cot)`, `MIN(cot)` | Lớn nhất, nhỏ nhất | `SELECT MAX(DonGia), MIN(DonGia) FROM SACH;` → `150000`, `38000` |

**`GROUP BY`** chia các bản ghi thành từng **nhóm** có cùng giá trị ở cột nhóm, rồi tính hàm gộp **cho từng nhóm**.

### 🏫 Sĩ số thực tế của từng lớp
```sql
SELECT MaLop, COUNT(*) AS SoHS FROM HOCSINH GROUP BY MaLop;
```
| MaLop | SoHS |
| :--- | :---: |
| 12A1 | 3 |
| 12A2 | 2 |
> 💡 Lớp `12A3` **không xuất hiện** vì bảng `HOCSINH` không có học sinh nào thuộc `12A3`. `AS SoHS` đặt **tên mới** cho cột kết quả.

### 📚 Thống kê sách theo thể loại
```sql
SELECT TheLoai, COUNT(*) AS SoSach, AVG(DonGia) AS GiaTB, MAX(DonGia) AS GiaCaoNhat
FROM SACH
GROUP BY TheLoai;
```
| TheLoai | SoSach | GiaTB | GiaCaoNhat |
| :--- | :---: | :---: | :---: |
| Văn học | 4 | 53500 | 79000 |
| Khoa học | 2 | 135000 | 150000 |

### 🎵 Số bản thu và tổng thời lượng của từng ca sĩ
```sql
SELECT CaSi, COUNT(*) AS SoBanThu, SUM(ThoiLuong) AS TongGiay
FROM BANTHUAM
GROUP BY CaSi
ORDER BY SoBanThu DESC, TongGiay DESC;
```
| CaSi | SoBanThu | TongGiay |
| :--- | :---: | :---: |
| Thanh Lam | 2 | 492 |
| Khánh Ly | 2 | 443 |
| Hồng Nhung | 1 | 251 |

### Lọc nhóm với `HAVING`
- `WHERE` lọc **từng bản ghi**, **trước khi** gom nhóm.
- `HAVING` lọc **các nhóm**, **sau khi** gom; điều kiện thường chứa hàm gộp (`COUNT`, `AVG`...).

```sql
-- 🏫 Điểm TB môn Tin của từng lớp, chỉ lấy lớp có điểm TB từ 7 trở lên
SELECT hs.MaLop, AVG(d.Diem) AS DiemTB
FROM HOCSINH AS hs
INNER JOIN DIEM AS d ON hs.MaHS = d.MaHS
WHERE d.MaMon = 'TIN'          -- bước 1: chỉ giữ điểm Tin
GROUP BY hs.MaLop              -- bước 2: gom theo lớp
HAVING AVG(d.Diem) >= 7;       -- bước 3: chỉ giữ lớp có TB >= 7
```
**Chạy tay:** lớp 12A1 có điểm Tin 9.0 (An), 6.5 (Bình), 7.0 (Em) → TB **7.5**; lớp 12A2 có 8.0 (Châu), 5.5 (Dung) → TB **6.75** < 7 → bị loại. Kết quả: `12A1 | 7.5`.

```sql
-- 📚 Những cuốn sách được mượn từ 2 lần trở lên
SELECT s.TenSach, COUNT(*) AS SoLanMuon
FROM MUONSACH AS m
INNER JOIN SACH AS s ON m.MaSach = s.MaSach
GROUP BY s.TenSach
HAVING COUNT(*) >= 2;
```
Kết quả: `Dế Mèn phiêu lưu kí | 2` (phiếu 1 và phiếu 4).

## 🛠️ 5. Thực hành: dự đoán kết quả truy vấn
Dựa vào dữ liệu mẫu ở Bài 2:
| Truy vấn | Kết quả |
| :--- | :--- |
| 🏫 `SELECT COUNT(*) FROM DIEM WHERE MaMon = 'TIN';` | `5` |
| 🏫 `SELECT MaHS FROM DIEM WHERE Diem BETWEEN 6.5 AND 8 ORDER BY Diem;` | `HS02` (6.5) · `HS05` (7.0) · `HS01` (7.5, môn Toán) · `HS02` (8.0, Toán) · `HS03` (8.0, Tin) *(hai điểm 8.0 bằng nhau có thể hiện theo thứ tự bất kì)* |
| 📚 `SELECT COUNT(*) FROM MUONSACH WHERE MaBD = 'BD01';` | `2` |
| 📚 `SELECT TenSach FROM SACH WHERE TenSach LIKE 'N%';` | Nhà giả kim |
| 🎵 `SELECT MaNS, COUNT(*) FROM BANNHAC GROUP BY MaNS HAVING COUNT(*) = 2;` | `NS01 | 2` · `NS02 | 2` |
| 🎵 `SELECT MAX(ThoiLuong) FROM BANTHUAM WHERE CaSi = 'Khánh Ly';` | `245` |

## ⚠️ Lỗi thường gặp và bẫy đề thi
| Lỗi / Bẫy | Hiểu sai | Đúng |
| :--- | :--- | :--- |
| `INNER JOIN` thiếu `ON` | Máy tự biết ghép theo cột nào | Phải ghi rõ điều kiện ghép `ON A.x = B.x` |
| Cột trùng tên ở 2 bảng | `SELECT MaNS FROM BANNHAC JOIN NHACSI ...` | Ghi rõ `b.MaNS` hoặc `n.MaNS` |
| `ORDER BY` mặc định | Giảm dần | Mặc định **`ASC` (tăng dần)** |
| So sánh với ô trống | `WHERE NgayTra = NULL` | `WHERE NgayTra IS NULL` |
| Điều kiện trên hàm gộp | `WHERE AVG(Diem) >= 7` | Đặt ở **`HAVING`**: `HAVING AVG(Diem) >= 7` |
| `BETWEEN` | Không gồm hai đầu | `BETWEEN 6.5 AND 8` **gồm cả** 6.5 và 8 |
| `LIKE 'N_'` | Mọi tên bắt đầu bằng N | `_` chỉ thay **đúng 1** kí tự → xâu đúng **2** kí tự bắt đầu bằng N |
| `SELECT` làm đổi dữ liệu | — | `SELECT` **chỉ đọc**, không thay đổi bảng |
| Thứ tự mệnh đề | `SELECT ... WHERE ... FROM ...` | `SELECT – FROM – WHERE – GROUP BY – HAVING – ORDER BY` |

## 📝 Tự kiểm tra nhanh (làm xong rồi mới xem đáp án)
1. Viết câu truy vấn đưa ra tên các sách của tác giả "Tô Hoài".
2. Câu sau cho kết quả gì? `SELECT DISTINCT CaSi FROM BANTHUAM WHERE CaSi LIKE '%h%';`
3. Viết câu truy vấn đưa ra **tên bài hát** và **tên ca sĩ** của mọi bản thu âm dài trên 240 giây.
4. Câu sau cho kết quả gì? `SELECT MaLop, COUNT(*) FROM HOCSINH WHERE GioiTinh = 'Nam' GROUP BY MaLop;`

**Đáp án:**
1) `SELECT TenSach FROM SACH WHERE TacGia = 'Tô Hoài';` → Dế Mèn phiêu lưu kí.
2) Khánh Ly · Thanh Lam · Hồng Nhung, mỗi tên chỉ hiện một lần nhờ `DISTINCT` (cả 3 tên đều chứa chữ `h`: Khánh, Thanh, Nhung).
3) `SELECT b.TenBN, t.CaSi FROM BANTHUAM AS t INNER JOIN BANNHAC AS b ON t.MaBN = b.MaBN WHERE t.ThoiLuong > 240;` → Diễm xưa – Khánh Ly (245) · Mùa xuân đầu tiên – Thanh Lam (262) · Diễm xưa – Hồng Nhung (251).
4) Học sinh nam: An, Em (12A1), Châu (12A2) → `12A1 | 2` · `12A2 | 1`.

## ⚡ Tóm tắt – Ghi nhớ trong 30 giây
1. `SELECT` cột `FROM` bảng `WHERE` lọc `ORDER BY` sắp xếp (`ASC` tăng – mặc định, `DESC` giảm).
2. Lọc: `BETWEEN` gồm 2 đầu · `IN (...)` · `LIKE` (`%` nhiều kí tự, `_` một kí tự) · rỗng dùng `IS NULL`.
3. Nối bảng: `FROM A INNER JOIN B ON A.khoa_ngoai = B.khoa_chinh`; n bảng cần n – 1 điều kiện `ON`.
4. Thống kê: `COUNT/SUM/AVG/MAX/MIN` + `GROUP BY`; lọc **bản ghi** bằng `WHERE`, lọc **nhóm** bằng `HAVING`.
5. Thứ tự viết: `SELECT – FROM – WHERE – GROUP BY – HAVING – ORDER BY`.
$MD$
  WHERE slug = 'bai-2-ngon-ngu-truy-van-sql-co-ban';
  GET DIAGNOSTICS v_count = ROW_COUNT;
  IF v_count <> 1 THEN RAISE EXCEPTION 'Không tìm thấy bài học %', 'bai-2-ngon-ngu-truy-van-sql-co-ban'; END IF;
  UPDATE public.lessons SET content_md = $MD$## 🎯 Mục tiêu bài học
Sau bài này, em cần:
- Hiểu vì sao phải **phân quyền** người dùng trong CSDL.
- Viết và đọc hiểu lệnh **cấp quyền `GRANT`** và **thu hồi quyền `REVOKE`** (nhóm lệnh **DCL**).
- Thiết kế được bảng phân quyền **theo vai trò** cho một hệ thống cụ thể.
- Nêu được các biện pháp **bảo mật, an toàn** dữ liệu khác: xác thực, mã hóa, nhật kí, sao lưu và phục hồi.

> 🧩 **Nhắc lại 3 CSDL đồng hành** (Bài 2): 🏫 **QuanLiHocTap** (`LOP`, `HOCSINH`, `DIEM`) · 📚 **ThuVien** (`BANDOC`, `SACH`, `MUONSACH`) · 🎵 **AmNhac** (`NHACSI`, `BANNHAC`, `BANTHUAM`). Ở bài này ta trả lời câu hỏi cuối cùng: **ai được làm gì** với dữ liệu trong 3 CSDL đó?

## 🤔 1. Vì sao phải phân quyền?
Hãy hình dung nếu **ai cũng có mọi quyền**:
- 🏫 Học sinh có thể tự **sửa điểm** của mình trong bảng `DIEM`.
- 📚 Bạn đọc có thể tự **xóa phiếu mượn** để "quên" trả sách.
- 🎵 Người nghe nhạc có thể **xóa** bản thu âm của ca sĩ khỏi hệ thống.

Vì vậy hệ QTCSDL cho phép **quản trị viên** quy định chi tiết: **mỗi tài khoản** được thực hiện **những thao tác nào** trên **những bảng nào**. Đây chính là nhóm chức năng **kiểm soát, bảo vệ dữ liệu** đã học ở Bài 1.

## 👥 2. Tài khoản và các loại quyền
- Mỗi người dùng đăng nhập hệ QTCSDL bằng một **tài khoản** (tên + mật khẩu).
- Tài khoản mới tạo **chưa có quyền gì**; chỉ làm được những việc **được cấp quyền**.

```sql
-- Tạo tài khoản trong MySQL: 'tên'@'máy được phép đăng nhập'
CREATE USER 'gv_tin'@'localhost'    IDENTIFIED BY 'MatKhauManh#2026';
CREATE USER 'hs_tracuu'@'localhost' IDENTIFIED BY 'TraCuu#2026';
CREATE USER 'thu_thu'@'localhost'   IDENTIFIED BY 'ThuVien#2026';
CREATE USER 'nguoi_nghe'@'%'        IDENTIFIED BY 'NgheNhac#2026';  -- '%' = đăng nhập từ máy bất kì
```

| Quyền | Cho phép | Ứng với lệnh đã học |
| :--- | :--- | :--- |
| `SELECT` | **Xem** (truy xuất) dữ liệu | Bài 5 |
| `INSERT` | **Thêm** bản ghi | Bài 4 |
| `UPDATE` | **Sửa** dữ liệu | Bài 4 |
| `DELETE` | **Xóa** bản ghi | Bài 4 |
| `ALL PRIVILEGES` | **Mọi** quyền trên đối tượng | |

**Đối tượng được cấp quyền** viết dạng `TenCSDL.TenBang`:
- `QuanLiHocTap.DIEM` → chỉ bảng `DIEM` của CSDL QuanLiHocTap.
- `ThuVien.*` → **mọi bảng** của CSDL ThuVien (dấu `*` = tất cả).

## ✅ 3. Cấp quyền: `GRANT`
**Cú pháp:**
```sql
GRANT danh_sách_quyền ON đối_tượng TO người_dùng;
```
**Ví dụ với 3 CSDL đồng hành:**
```sql
-- 🏫 Học sinh chỉ được XEM bảng điểm
GRANT SELECT ON QuanLiHocTap.DIEM TO 'hs_tracuu'@'localhost';

-- 🏫 Giáo viên được xem, thêm, sửa điểm (không được xóa)
GRANT SELECT, INSERT, UPDATE ON QuanLiHocTap.DIEM TO 'gv_tin'@'localhost';

-- 📚 Thủ thư: xem sách, bạn đọc; lập và cập nhật phiếu mượn
GRANT SELECT ON ThuVien.SACH   TO 'thu_thu'@'localhost';
GRANT SELECT ON ThuVien.BANDOC TO 'thu_thu'@'localhost';
GRANT SELECT, INSERT, UPDATE ON ThuVien.MUONSACH TO 'thu_thu'@'localhost';

-- 🎵 Người nghe: chỉ xem danh sách bài hát và bản thu âm
GRANT SELECT ON AmNhac.BANNHAC  TO 'nguoi_nghe'@'%';
GRANT SELECT ON AmNhac.BANTHUAM TO 'nguoi_nghe'@'%';

-- Quản trị viên có mọi quyền trên cả CSDL
GRANT ALL PRIVILEGES ON ThuVien.* TO 'admin_tv'@'localhost';
```
- Có thể cấp **nhiều quyền** trong một lệnh, các quyền cách nhau **dấu phẩy**.
- Thêm `WITH GRANT OPTION` ở cuối để người được cấp có thể **cấp tiếp** quyền đó cho người khác:
```sql
GRANT SELECT ON QuanLiHocTap.DIEM TO 'gv_tin'@'localhost' WITH GRANT OPTION;
```

## ⛔ 4. Thu hồi quyền: `REVOKE`
**Cú pháp:**
```sql
REVOKE danh_sách_quyền ON đối_tượng FROM người_dùng;
```
```sql
-- 🏫 Hết đợt nhập điểm: thu hồi quyền SỬA điểm của giáo viên (vẫn còn SELECT, INSERT)
REVOKE UPDATE ON QuanLiHocTap.DIEM FROM 'gv_tin'@'localhost';

-- 📚 Thủ thư nghỉ việc: thu hồi mọi quyền trên bảng phiếu mượn
REVOKE SELECT, INSERT, UPDATE ON ThuVien.MUONSACH FROM 'thu_thu'@'localhost';

-- Xem các quyền hiện có của một tài khoản
SHOW GRANTS FOR 'gv_tin'@'localhost';
```
> 🧠 **Mẹo nhớ giới từ:** **GRANT ... TO** (cấp **cho** ai) · **REVOKE ... FROM** (thu hồi **từ** ai). Đề thi rất hay đánh tráo `TO` và `FROM`.

## 🧭 5. Nguyên tắc phân quyền và vai trò (role)
- **Đặc quyền tối thiểu:** chỉ cấp **vừa đủ** quyền cần cho công việc, không cấp thừa "cho tiện".
- **Phân quyền theo vai trò:** nhóm những người làm cùng công việc, cấp quyền giống nhau.

**Bảng phân quyền theo vai trò cho 3 CSDL đồng hành:**
| CSDL | Vai trò | Bảng | Quyền |
| :--- | :--- | :--- | :--- |
| 🏫 QuanLiHocTap | Học sinh | `DIEM`, `HOCSINH` | `SELECT` |
| | Giáo viên bộ môn | `DIEM` | `SELECT`, `INSERT`, `UPDATE` |
| | Quản trị (giáo vụ) | Mọi bảng | `ALL PRIVILEGES` |
| 📚 ThuVien | Bạn đọc | `SACH` | `SELECT` |
| | Thủ thư | `SACH`, `BANDOC` / `MUONSACH` | `SELECT` / `SELECT`, `INSERT`, `UPDATE` |
| | Quản trị thư viện | Mọi bảng | `ALL PRIVILEGES` |
| 🎵 AmNhac | Người nghe | `NHACSI`, `BANNHAC`, `BANTHUAM` | `SELECT` |
| | Biên tập viên | `BANTHUAM` | `SELECT`, `INSERT`, `UPDATE` |
| | Quản trị hệ thống | Mọi bảng | `ALL PRIVILEGES` |

Trong MySQL 8 có thể gom quyền vào một **vai trò (role)** rồi gán vai trò cho nhiều người:
```sql
CREATE ROLE 'giao_vien';
GRANT SELECT, INSERT, UPDATE ON QuanLiHocTap.DIEM TO 'giao_vien';
GRANT 'giao_vien' TO 'gv_tin'@'localhost', 'gv_toan'@'localhost';
```
→ Khi cần đổi quyền của **tất cả** giáo viên, chỉ cần sửa quyền của vai trò `giao_vien`.

## 🔒 6. Các biện pháp bảo mật, an toàn khác
Phân quyền là quan trọng nhưng **chưa đủ**. Một hệ CSDL an toàn cần kết hợp nhiều biện pháp:
| Biện pháp | Mục đích | Ví dụ |
| :--- | :--- | :--- |
| **Xác thực** (mật khẩu mạnh, xác thực 2 lớp) | Chỉ đúng người mới đăng nhập được | Giáo viên đăng nhập bằng mật khẩu + mã OTP trên điện thoại |
| **Phân quyền** | Mỗi người chỉ làm được việc của mình | Học sinh chỉ `SELECT` bảng điểm |
| **Mã hóa dữ liệu** | Dữ liệu bị đánh cắp cũng không đọc được | Mật khẩu người dùng được lưu ở dạng mã hóa |
| **Ghi nhật kí (log)** | Lưu vết ai đã làm gì, khi nào → phát hiện truy cập trái phép | Nhật kí ghi "tài khoản gv_tin sửa điểm HS04 lúc 14:05" |
| **Sao lưu định kì (backup) & phục hồi (restore)** | Khôi phục dữ liệu khi hỏng thiết bị, bị mã độc, xóa nhầm | Thư viện sao lưu CSDL mỗi tối lên ổ cứng ngoài và đám mây |
| **Chính sách & ý thức người dùng** | Giảm rủi ro do con người | Không chia sẻ tài khoản, đăng xuất sau khi dùng, không ghi mật khẩu lên giấy dán màn hình |

## 🛠️ 7. Thực hành: tình huống phân quyền

### 🏫 Tình huống 1: Trường học
Yêu cầu: tài khoản `hs_tracuu` chỉ được xem điểm; tài khoản `gv_tin` được xem và nhập, sửa điểm nhưng **không được xóa**.
```sql
GRANT SELECT ON QuanLiHocTap.DIEM TO 'hs_tracuu'@'localhost';
GRANT SELECT, INSERT, UPDATE ON QuanLiHocTap.DIEM TO 'gv_tin'@'localhost';
```
| Tài khoản chạy lệnh | Lệnh | Kết quả |
| :--- | :--- | :--- |
| `hs_tracuu` | `SELECT * FROM DIEM WHERE MaHS = 'HS01';` | ✅ Thực hiện được |
| `hs_tracuu` | `UPDATE DIEM SET Diem = 10 WHERE MaHS = 'HS01';` | ❌ **Từ chối**: không có quyền `UPDATE` |
| `gv_tin` | `INSERT INTO DIEM VALUES ('HS03', 'TOAN', 8.5);` | ✅ Thực hiện được |
| `gv_tin` | `DELETE FROM DIEM WHERE MaHS = 'HS04';` | ❌ **Từ chối**: không có quyền `DELETE` |
| `gv_tin` | `SELECT * FROM HOCSINH;` | ❌ **Từ chối**: chỉ được cấp quyền trên bảng `DIEM` |

### 📚 Tình huống 2: Thư viện
Lỡ tay chạy `GRANT DELETE ON ThuVien.MUONSACH TO 'thu_thu'@'localhost';`. Sửa sai bằng:
```sql
REVOKE DELETE ON ThuVien.MUONSACH FROM 'thu_thu'@'localhost';
```

### 🎵 Tình huống 3: Ứng dụng nghe nhạc
Một biên tập viên cần **thêm** bản thu âm mới và **sửa** thời lượng, nhưng không được xóa và không được động vào bảng nhạc sĩ:
```sql
CREATE USER 'bien_tap'@'localhost' IDENTIFIED BY 'BienTap#2026';
GRANT SELECT, INSERT, UPDATE ON AmNhac.BANTHUAM TO 'bien_tap'@'localhost';
```

## ⚠️ Lỗi thường gặp và bẫy đề thi
| Lỗi / Bẫy | Viết sai / Hiểu sai | Đúng |
| :--- | :--- | :--- |
| Nhầm giới từ | `REVOKE UPDATE ON DIEM TO 'gv_tin';` | `REVOKE UPDATE ON DIEM FROM 'gv_tin';` |
| Nhầm giới từ | `GRANT SELECT ON DIEM FROM 'hs_tracuu';` | `GRANT SELECT ON DIEM TO 'hs_tracuu';` |
| Nhầm nhóm lệnh | `GRANT`, `REVOKE` thuộc DDL | Thuộc nhóm **DCL** |
| Hiểu sai quyền `SELECT` | Có `SELECT` là sửa được | `SELECT` **chỉ xem**; muốn sửa cần `UPDATE` |
| Quyền trên một bảng | Có quyền bảng `DIEM` là xem được mọi bảng | Quyền chỉ áp dụng cho **đúng đối tượng** được cấp (trừ khi cấp `TenCSDL.*`) |
| Nhầm với lệnh xóa dữ liệu | Thu hồi quyền bằng `DELETE` | `DELETE` xóa **bản ghi**; thu hồi **quyền** dùng `REVOKE` |
| Sao lưu cùng chỗ | Sao lưu vào chính ổ đĩa chứa dữ liệu gốc | Lưu bản sao **ở nơi khác** (ổ khác, đám mây) |
| Cấp thừa "cho tiện" | Cấp `ALL PRIVILEGES` cho mọi giáo viên | Vi phạm **đặc quyền tối thiểu** |

## 📝 Tự kiểm tra nhanh (làm xong rồi mới xem đáp án)
1. Viết lệnh cho phép tài khoản `ban_doc` chỉ được xem bảng `SACH` của CSDL ThuVien.
2. Viết lệnh thu hồi quyền thêm bản thu âm (`INSERT`) trên bảng `BANTHUAM` của tài khoản `bien_tap`.
3. Tài khoản `nguoi_nghe` có quyền như ở mục 3. Lệnh nào sau đây thực hiện được: (a) `SELECT TenBN FROM BANNHAC;` (b) `DELETE FROM BANTHUAM WHERE MaBTA = 'T01';` (c) `SELECT TenNS FROM NHACSI;`?
4. Kể tên 3 biện pháp bảo vệ CSDL ngoài phân quyền.

**Đáp án:** 1) `GRANT SELECT ON ThuVien.SACH TO 'ban_doc'@'localhost';` · 2) `REVOKE INSERT ON AmNhac.BANTHUAM FROM 'bien_tap'@'localhost';` · 3) Chỉ **(a)**. (b) bị từ chối vì không có quyền `DELETE`; (c) bị từ chối vì ở mục 3 `nguoi_nghe` chưa được cấp quyền trên bảng `NHACSI` · 4) Ví dụ: xác thực (mật khẩu mạnh, 2 lớp), mã hóa dữ liệu, ghi nhật kí, sao lưu và phục hồi.

## ⚡ Tóm tắt – Ghi nhớ trong 30 giây
1. **GRANT quyền ON đối_tượng TO người_dùng** · **REVOKE quyền ON đối_tượng FROM người_dùng** (nhóm **DCL**).
2. Quyền: `SELECT – INSERT – UPDATE – DELETE – ALL PRIVILEGES`; `TenCSDL.*` = mọi bảng.
3. Nguyên tắc **đặc quyền tối thiểu**, phân quyền **theo vai trò** (học sinh – giáo viên – quản trị; bạn đọc – thủ thư; người nghe – biên tập viên).
4. Bảo mật toàn diện: **Xác thực – Phân quyền – Mã hóa – Nhật kí – Sao lưu & phục hồi**.
5. Tổng kết cả chủ đề với 3 CSDL đồng hành: **hiểu CSDL** (Bài 1) → **thiết kế bảng, khóa** (Bài 2) → **tạo bảng** (Bài 3) → **thêm, sửa, xóa** (Bài 4) → **truy vấn, thống kê** (Bài 5) → **phân quyền, bảo mật** (Bài 6).
$MD$
  WHERE slug = 'bai-2-he-qtcsdl-kien-truc-va-bao-mat-csdl';
  GET DIAGNOSTICS v_count = ROW_COUNT;
  IF v_count <> 1 THEN RAISE EXCEPTION 'Không tìm thấy bài học %', 'bai-2-he-qtcsdl-kien-truc-va-bao-mat-csdl'; END IF;
END $do$;
