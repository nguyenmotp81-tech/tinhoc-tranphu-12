-- ============================================================================
-- 0037_restore_code_formatting_in_questions.sql
-- Khôi phục định dạng cho 67 câu hỏi đang dùng có đoạn mã bị dồn dòng khi nhập
-- từ đề Word/PDF (mất thụt lề, không có khối ```), ví dụ câu Kiemtra(n) – Mã đề
-- 0501 TT lần 2 (2025-2026), Câu 28:
--   * Python / C++ / HTML / CSS / SQL / mã giả đưa vào khối ```<ngôn ngữ> riêng,
--     khôi phục xuống dòng & thụt lề; đề "chọn Python hoặc C++" tách 2 khối có nhãn.
--   * Lược đồ bảng / các bước liệt kê chuyển thành danh sách gạch đầu dòng.
-- CHỈ đổi định dạng: giữ nguyên chữ, mã lệnh (kể cả lỗi cố ý), phương án, đáp án.
-- Mỗi lệnh chỉ chạy khi nội dung còn đúng bản cũ (md5) nên chạy lại an toàn và
-- không ghi đè chỉnh sửa sau này của giáo viên.
-- ============================================================================

UPDATE public.questions SET content_md = $QMD$> 📚 **Tài liệu ôn thi:** thi thử HN 24-25-AZOTA

Cho mẫu định dạng CSS sau:

```html
<style>
  hl {color: red; font-style: italic;} hl {color: blue;}
</style>
```

Phương án nào dưới đây nêu đúng kết quả định dạng của mẫu định dạng trên các phần tử h1?$QMD$
WHERE id = '54f4790c-20e0-4c64-a210-b66026ebd511'::uuid AND md5(content_md) = '27842bb6c400ec4c60df40bde1731223';

UPDATE public.questions SET content_md = $QMD$> 📚 **Tài liệu ôn thi:** Made 0501-NINH BINH

Chọn một trong hai ngôn ngữ Python hoặc C++ để xem xét đoạn chương trình sau:

**Đoạn chương trình viết bằng ngôn ngữ Python**

```python
i = 1
total = 0
while i <= 5:
    total += i
    i += 2
print(total)
```

**Đoạn chương trình viết bằng ngôn ngữ C++**

```cpp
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
```

Kết quả khi chạy chương trình trên là:$QMD$
WHERE id = 'b9e0fab1-5324-4a13-a372-ce9daafd55cb'::uuid AND md5(content_md) = '2e0bd10c5b789744b27e67e46bf63aad';

UPDATE public.questions SET content_md = $QMD$> 📚 **Tài liệu ôn thi:** Bộ 500 câu hỏi trắc nghiệm môn tin học lớp 10 (bộ sách kết nối tri ...

Bạn An thực hiện đoạn chương trình sau nhưng chương trình báo lỗi. Theo em, bạn An sai ở dòng thứ mấy:

```python
numbers = [6, 5, 3, 8, 4, 2, 5, 4, 11]
sum == 0
## iterate over the list
for val in numbers:
    sum = sum+val
print("The sum is", sum)
```$QMD$
WHERE id = '747b9978-3327-4a83-a9c0-ce0400c59bdb'::uuid AND md5(content_md) = '017a36a4d3063fda5f3c95fd2dc8d058';

UPDATE public.questions SET content_md = $QMD$> 📚 **Tài liệu ôn thi:** Bộ 500 câu hỏi trắc nghiệm môn tin học lớp 10 (bộ sách kết nối tri ...

Đoạn chương trình sau có lỗi tại một dòng lệnh. Theo em, đó là lỗi ở câu lệnh nào:

```python
# program to display student's marks from record
student_name = 'Soyuj'
marks = {'James': 90, 'Jules': 55, 'Arthur': 77}
for student in marks:
    if student == student_name:
        print(marks(student))
        break
else:
    print('No entry with that name found.')
```$QMD$
WHERE id = '417f65c5-3b23-47e0-a558-a37931e81b96'::uuid AND md5(content_md) = 'c870ea87f16bfdd1e3cb25773872ebe2';

UPDATE public.questions SET content_md = $QMD$> 📚 **Tài liệu ôn thi:** Bộ 500 câu hỏi trắc nghiệm môn tin học lớp 10 (bộ sách kết nối tri ...

Cho đoạn chương trình python sau:

```python
Tong = 0
while Tong < 10:
    Tong = Tong + 1
```

Sau khi đoạn chương trình trên được thực hiện, giá trị của tổng bằng bao nhiêu:$QMD$
WHERE id = '92834544-e712-47a3-abd4-ec54b7d138f4'::uuid AND md5(content_md) = '86970faa8eb14d3a611316482c58879b';

UPDATE public.questions SET content_md = $QMD$> 📚 **Tài liệu ôn thi:** Bộ 500 câu hỏi trắc nghiệm môn tin học lớp 10 (bộ sách kết nối tri ...

Chương trình sau giải quyết bài toán gì?

```python
n = input("Nhập n")
s = ""
for i in range(n):
    if i % 2 == 0:
        s. append(i)
print(s)
```$QMD$
WHERE id = 'dc23fc16-376f-4d41-a41c-a83a7e5cb164'::uuid AND md5(content_md) = 'b7fc9ceb07a056eb9a33c978f8183ba1';

UPDATE public.questions SET content_md = $QMD$> 📚 **Tài liệu ôn thi:** Bộ 500 câu hỏi trắc nghiệm môn tin học lớp 10 (bộ sách kết nối tri ...

Chuỗi sau được in ra mấy lần?

```python
s = "abcdefghi"
for i in range(10):
    if i % 4 == 0:
        print(s)
```$QMD$
WHERE id = '9c00d065-00d2-47a9-acb4-5f3e5a0631a4'::uuid AND md5(content_md) = '423634c1b7023e484e289f36fb054aac';

UPDATE public.questions SET content_md = $QMD$> 📚 **Tài liệu ôn thi:** Bộ 500 câu hỏi trắc nghiệm môn tin học lớp 10 (bộ sách kết nối tri ...

Chương trình sau ra kết quả bao nhiêu?

```python
def get_sum(num):
    tmp = 0
    for i in num:
        tmp += i
    return tmp
result = get_sum(1, 2, 3, 4, 5)
print(result)
```$QMD$
WHERE id = '962294ad-e9be-437c-a6a0-d868286015dc'::uuid AND md5(content_md) = '742e643b4a37f54e76f3d9b0a39a5cb6';

UPDATE public.questions SET content_md = $QMD$> 📚 **Tài liệu ôn thi:** Bộ 500 câu hỏi trắc nghiệm môn tin học lớp 10 (bộ sách kết nối tri ...

Chương trình sau bị lỗi ở dòng lệnh thứ bao nhiêu?

```python
def add(a, b)
    sum = a + b
    return sum
x = int(input("Nhập số thứ nhất:"))
y = int(input("Nhập số thứ hai:"))
tong = add(x, y)
print("Tổng là: " + str(tong))
```$QMD$
WHERE id = '32e59336-2a98-4def-af28-92ff7c498294'::uuid AND md5(content_md) = '53a0346c93ff3f2a15fd905e0519dae6';

UPDATE public.questions SET content_md = $QMD$> 📚 **Tài liệu ôn thi:** Bộ 500 câu hỏi trắc nghiệm môn tin học lớp 10 (bộ sách kết nối tri ...

Hoàn thành chương trình tính tổng một mảng sau:

```python
n = (…)(input())
lst = []
for i in range(n):
    lst.append(int(input()))
answer = (…)
for v in lst:
    answer *= v
print(answer)
```$QMD$
WHERE id = 'a59834e7-d318-4d30-a7ec-5a4a9699ed99'::uuid AND md5(content_md) = 'c5838a7f3acb3709d4415b0c4453f094';

UPDATE public.questions SET content_md = $QMD$> 📚 **Tài liệu ôn thi:** Bộ 500 câu hỏi trắc nghiệm môn tin học lớp 10 (bộ sách kết nối tri ...

Hoàn thành chương trình kiểm tra một số có là số nguyên tố không:

```python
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
        return (…)
```$QMD$
WHERE id = '4d9c2f78-a481-4665-a1c4-cea3b42ea3af'::uuid AND md5(content_md) = '07a93b95671c9a27bdc29cfde0b32f70';

UPDATE public.questions SET content_md = $QMD$> 📚 **Tài liệu ôn thi:** Bộ 500 câu hỏi trắc nghiệm môn tin học lớp 10 (bộ sách kết nối tri ...

Chương trình sau bị lỗi ở dòng thứ bao nhiêu ?

```python
def tinh(a, b):
    if(b != 0):
        return a // b
s = tinh(1, m)
print(s)
```$QMD$
WHERE id = '433fccef-4172-4a26-adc7-c46861a58923'::uuid AND md5(content_md) = 'ca144e1ef30dee529f0fd5de20266f36';

UPDATE public.questions SET content_md = $QMD$> 📚 **Tài liệu ôn thi:** Bộ 500 câu hỏi trắc nghiệm môn tin học lớp 10 (bộ sách kết nối tri ...

Hoàn thiện chương trình tìm UCLN của hai số?

```python
def USCLN_1(a, b):
    if (…):
        return a
    return USCLN_1(b, a % b)
a = input('Nhap vao so nguyen duong a = ')
b = int(input('Nhao vao so nguyen duong b = '))
print(USCLN_1(a, b))
```$QMD$
WHERE id = 'f8cca418-6bda-414c-a54f-890ab46848f3'::uuid AND md5(content_md) = '8a0744e309bcf48f4267172662f561ce';

UPDATE public.questions SET content_md = $QMD$> 📚 **Tài liệu ôn thi:** Bộ 500 câu hỏi trắc nghiệm môn tin học lớp 10 (bộ sách kết nối tri ...

Chương trình sau có lỗi ở dòng lệnh nào?

```python
n = int(input("Nhập số tự nhiên n: "))
s = ""
for i in range(10):
    s = s + i
```$QMD$
WHERE id = 'efd2bf31-f84c-41fa-a971-6ac0a7690e3e'::uuid AND md5(content_md) = '0ed84acb0848098f04ca20274ab87220';

UPDATE public.questions SET content_md = $QMD$> 📚 **Tài liệu ôn thi:** Bộ 500 câu hỏi trắc nghiệm môn tin học lớp 10 (bộ sách kết nối tri ...

Kết quả của chương trình này là bao nhiêu?

```python
s = "Tôi tên là: "
def kq(name):
    s = s+ name
print(kq("Long"))
```$QMD$
WHERE id = 'ba517f94-1e3a-4b63-a80d-61238f01bc76'::uuid AND md5(content_md) = 'b7b796bb730ca958f9fdc2ea4a6346be';

UPDATE public.questions SET content_md = $QMD$> 📚 **Tài liệu ôn thi:** Đề 5

Với đoạn CSS:

```html
<style>
  h1+ p {color: red;}
  h2 p {color: blue;}
</style>
```

Áp dụng trong đoạn HTML:

```html
<body>
  <h1>CSS</h1>
  <p>Định dạng CSS</p>
</body>
```

Cụm từ “Định dạng CSS” sẽ hiển thị màu gì?$QMD$
WHERE id = '9322839c-7eb4-4230-a9bf-a65642b53c75'::uuid AND md5(content_md) = 'bb8b65957487e11c0602f40711578549';

UPDATE public.questions SET content_md = $QMD$> 📚 **Tài liệu ôn thi:** ĐỀ THAM KHẢO THI TN THPT 2025 MÔN TIN NHOM 1

6.35_3_3_2 (I 17): Phương án nào cho bên dưới mô tả đúng định dạng của văn bản được hiển thị khi thực hiện đoạn mã HTML sau?

```html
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
</body>
```$QMD$
WHERE id = 'cae7d791-4d3d-4d98-a85b-0fd8338ec53e'::uuid AND md5(content_md) = '3be2082945914eb764e3216c855c9a94';

UPDATE public.questions SET content_md = $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Bình Phước

Giáo viên dạy Tin học lớp 12A đưa ra một đoạn mã HTML như bên dưới và yêu cầu học sinh dự đoán kết quả hiển thị của đoạn chương trình trên trình duyệt.

```html
<body>
  <table border="1" width=100%>
    <tr>
      <td align="center">Họ và tên</td>
      <td align="center">Môn lựa chọn</td>
    </tr>
    <tr>
      <td>Nguyễn Văn A</td>
      <td><ol><li>Lý</li><li>Tin</li></ol></td>
    </tr>
    <tr>
      <td>Nguyễn Thị B</td>
      <td><ol><li>Anh</li><li>Sử</li></ol></td>
    </tr>
  </table>
</body>
```

Các học sinh lớp 12A đã nêu các ý kiến sau:$QMD$
WHERE id = '52b22c58-1527-4abf-ab91-5288d7affa68'::uuid AND md5(content_md) = 'ed4215775d6bd115d61b43f55caa4240';

UPDATE public.questions SET content_md = $QMD$> 📚 **Tài liệu ôn thi:** NAM DINH-LAN 2-MÃ 1901

Cho đoạn mã HTML sau:

```html
<form action="xuly.php" method="POST">
  <input name="hoten">
  <button type="submit"> Gửi</button>
</form>
```

Tên tệp nhận dữ liệu và phương thức nào dưới đây được sử dụng trong đoạn mã trên?$QMD$
WHERE id = 'f18a7d31-31ab-43b3-a49e-9086ec2161aa'::uuid AND md5(content_md) = '855a210bc204a827d4ac1324234ae87f';

UPDATE public.questions SET content_md = $QMD$> 📝 **Đề thi thử các tỉnh / sở:** Ma de 0901

Cho đoạn mã HTML sau:

```html
<form method="POST" enctype="multipart/form-data">
  <input type="file" name="myfile">
</form>
```

Phương án nào sau đây đúng về chức năng của đoạn mã trên?$QMD$
WHERE id = 'd70c0973-1fe7-47dc-ae74-11f3aa1e2fbf'::uuid AND md5(content_md) = '24b997fa15198eec691f56ad152554a7';

UPDATE public.questions SET content_md = $QMD$> 📚 **Tài liệu ôn thi:** HA TINH-Ma de 0901

Chọn một trong hai ngôn ngữ Python hoặc C++ để xem xét đoạn chương trình sau:

**Đoạn chương trình viết bằng ngôn ngữ Python**

```python
num_i = 10
total = 0
for i in range(1, num_i + 1):
    if i % 2 != 0:
        total += i
print(total)
```

**Đoạn chương trình viết bằng ngôn ngữ C++**

```cpp
int num_i = 10; int total = 0;
for (int i = 1; i <= num_i; i++)
{
    if (i% 2!= 0) {total += i; }
}
cout << total;
```

Giá trị nào dưới đây là kết quả giá trị total sau khi thực hiện đoạn chương trình trên?$QMD$
WHERE id = '7c6a3644-d462-42c2-adb9-508b6faca23e'::uuid AND md5(content_md) = 'd91ac6f5fd49926c2eaac798b0511bbb';

UPDATE public.questions SET content_md = $QMD$> 📚 **Tài liệu ôn thi:** Đề thi thử Quang Ninh 2025-DEP

Phương án nào sau đây là kết quả hiển thị của trình duyệt khi thực hiện đoạn mã HTML?

```html
<head>
  <style>
    p { font-size: 12px; font-weight: bold; color: red; }
  </style>
</head>
<body>
  <p>CSS rất quan trọng!</p>
</body>
```$QMD$
WHERE id = '601be002-8ba8-4318-aa64-87993f8d9ebe'::uuid AND md5(content_md) = 'b03099b0e8155410e539534ac976773f';

UPDATE public.questions SET content_md = $QMD$> 📝 **Đề thi thử các tỉnh / sở:** Ma de 0901

Cho đoạn mã HTML và CSS sau:

```html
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
```

Kết quả nào sau đây đúng khi hiển thị trang web?$QMD$
WHERE id = 'f8fc64b1-4f0f-4183-a559-934b4507ef0f'::uuid AND md5(content_md) = '7cf7c7c923d5ce532dca5ba68717d989';

UPDATE public.questions SET content_md = $QMD$> 📝 **Đề thi thử các tỉnh / sở:** HA NOI-3210-2026

Cho đoạn mã HTML và CSS dưới đây:

```html
<head>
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
  </table>
</body>
```

Sau khi nghiên cứu, một nhóm học sinh đã đưa ra một số nhận xét như sau:$QMD$
WHERE id = '83029e38-1b8d-48bc-a3ec-0b8483e0af00'::uuid AND md5(content_md) = 'a90fc8314b8549f3646ff4c3a652af7a';

UPDATE public.questions SET content_md = $QMD$> 📚 **Tài liệu ôn thi:** Đề 8

Chọn một trong hai ngôn ngữ Python hoặc C++ để xem xét đoạn chương trình sau:

**Đoạn chương trình viết bằng ngôn ngữ Python**

```python
for i in range(1, 10):
    if i % 2 == 0: print(i)
```

**Đoạn chương trình viết bằng ngôn ngữ C++**

```cpp
for (int i = 1; i < 10; i++)
{ if(i % 2 ==0) {cout << i << "\n";}}
```

Hãy cho biết đoạn chương trình trên thực hiện công việc gì?$QMD$
WHERE id = '3538a4fe-43aa-41d7-a6c7-5554491b1953'::uuid AND md5(content_md) = 'bf574d2aadeb79d67147b4f80170eb4d';

UPDATE public.questions SET content_md = $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT Trà Vinh

Một kỹ thuật viên giới thiệu quy trình thực hiện công việc liên quan đến lắp đặt mạng bao gồm các bước sau đây:

- Bước 1: Chuẩn bị cáp mạng và cổng Ethernet trên máy tính;
- Bước 2: Kết nối cáp mạng vào cổng Ethernet trên máy tính, đầu còn lại cắm vào cổng trên bộ định tuyến hoặc bộ chuyển mạch;
- Bước 3: Đảm bảo cáp mạng được cắm chặt vào cả hai thiết bị và đèn LED trên cổng Ethernet của máy tính sáng lên;
- Bước 4: Trên máy tính, thực hiện kiểm tra kết nối.

Kỹ thuật viên thực hiện quy trình trên nhằm mục đích gì sau đây?$QMD$
WHERE id = '88292bad-4944-44cb-a20b-3d7fddce185f'::uuid AND md5(content_md) = '1a5d180b99f3eb749d549c674f6f741b';

UPDATE public.questions SET content_md = $QMD$> 📚 **Tài liệu ôn thi:** Trắc nghiệm Xâu

Sau khi thực hiện lệnh sau, biến s sẽ có kết quả là:

```python
s1 =" 2341576"
s2 = ""
for ch in s1:
    if int(ch) % 2 == 0:
        s2 = s2 + ch
print(s2)
```$QMD$
WHERE id = '4059b9ae-624c-40da-a378-99821311835d'::uuid AND md5(content_md) = '9b4db0b86cd527b9d9b484c4592f78fa';

UPDATE public.questions SET content_md = $QMD$> 📚 **Tài liệu ôn thi:** Trắc nghiệm Xâu

Chương trình sau giải quyết bài toán gì?

```python
s = ""
for i in range(10):
    s = s + str(i)
print(s)
```$QMD$
WHERE id = 'bca46e83-d3b2-491e-a646-9bcd4590c609'::uuid AND md5(content_md) = '26a82530627ce8662c8bdabbbf71213d';

UPDATE public.questions SET content_md = $QMD$> 📚 **Tài liệu ôn thi:** Câu hỏi ôn tập phần thực hành khai thác CSDL nộp

Cho cơ sở dữ liệu gồm các bảng sau:

- Sách (Mã sách, Tên sách, Mã tác giả, Mã thể loại, Mã NXB, Năm xuất bản)
- Tác giả (Mã tác giả, Tên tác giả, website, Ghi chú)
- Thể loại (Mã thể loại, Tên thể loại)

Câu lệnh:

```sql
SELECT Sách.ten_sach, Thể_loại.ten_thể_loại
FROM sach
INNER JOIN theloai ON Sách.Ma_the_loai = The_loai.Ma_the_loai;
```

Thực hiện nhiệm vụ gì?$QMD$
WHERE id = 'a4eaacae-584c-455e-a318-0a2d83737e21'::uuid AND md5(content_md) = '63c49c9a67ff179fe10f94a09df76b75';

UPDATE public.questions SET content_md = $QMD$> 📚 **Tài liệu ôn thi:** Chuyên đề 10F. Lập trình cơ bản

Khi chạy đoạn mã sau, kết quả nào sẽ được in ra màn hình?

```python
x=6
y=2
print(x//y)
```$QMD$
WHERE id = 'ec991ed0-8b84-4452-a9bf-108e170d0f0d'::uuid AND md5(content_md) = '18c526292d152a818b8b6725c5e23d2c';

UPDATE public.questions SET content_md = $QMD$> 📚 **Tài liệu ôn thi:** Chuyên đề 10F. Lập trình cơ bản

Cho đoạn chương trình sau:

```python
s=0
for i in range(6):
    s=s+i
```

Sau khi thực hiện đoạn chương trình trên giá trị của s là:$QMD$
WHERE id = '61ea004e-93e1-4b12-ae64-3ee5ba5586e2'::uuid AND md5(content_md) = 'a5e3a17738c664606476ffe184ffa93d';

UPDATE public.questions SET content_md = $QMD$> 📚 **Tài liệu ôn thi:** Tin - Đề 0502

Cho đoạn mã lệnh CSS sau:

```css
.content {color: red;}
div {color: yellow !important;}
div.content {color: blue;}
```

và đoạn mã lệnh HTML sau đây:

```html
<div class="content"><p>Màu sắc văn bản.</p></div>
```

Nội dung trong thẻ `<p>` có màu sắc gì?$QMD$
WHERE id = '3010e795-aa07-4f65-acf6-41f80c1e94a7'::uuid AND md5(content_md) = '5d0462090c0767cd82c769b8632f588c';

UPDATE public.questions SET content_md = $QMD$> 📚 **Tài liệu ôn thi:** HA NOI-3210-2026

Chọn một trong hai ngôn ngữ Python hoặc C++ để xem xét đoạn chương trình sau:

**Đoạn chương trình viết bằng ngôn ngữ Python**

```python
n = 10
s = 0
while n > 0:
    s = s + n // 3
    n = n - 1
print(s)
```

**Đoạn chương trình viết bằng ngôn ngữ C++**

```cpp
int n = 10;
int s = 0;
while(n > 0){
    s = s + n / 3;
    n = n - 1;
}
cout << s;
```

Phương án nào dưới đây nêu đúng giá trị của s sau khi thực hiện đoạn chương trình trên?$QMD$
WHERE id = '0effd973-eea8-40a0-a4a1-739a746c3f61'::uuid AND md5(content_md) = '65438e47a06c0e9b4d963e60b1372d79';

UPDATE public.questions SET options = jsonb_set(options, '{3,text}', to_jsonb($QMD$Câu lệnh SQL hiển thị các sản phẩm có giá bán từ 30000 trở lên là:

```sql
SELECT SANpHAM.MaSP, SANpHAM.TenSP, SANPHAM.GiaBan
FROM HOADON INNER JOIN SANPHAM ON HOADON.MaSP = SANPHAM.MaSP
WHERE (((SANPHAM.GiaBan) < 30000));
```$QMD$::text))
WHERE id = '4f8f896a-1be4-4ac5-a042-8b84f255fa64'::uuid AND options -> 3 ->> 'key' = 'd' AND md5(options -> 3 ->> 'text') = '15b7247d6333e61d493c0f4753c0982d';

UPDATE public.questions SET content_md = $QMD$> 📚 **Tài liệu ôn thi:** HÀ TĨNH (0906) - LẦN 1 - ĐA

Lựa chọn ngôn ngữ Python hoặc C++ để tìm hiểu đoạn chương trình sau:

**Đoạn chương trình viết bằng Python**

```python
n = 8
s = 0
for i in range(1, n+1):
    if i % 3 == 0:
        s += i
print(s)
```

**Đoạn chương trình viết bằng C++**

```cpp
int n = 8, s = 0;
for(int i = 1; i <= n; i++){
    if(i % 3 == 0)
        s += i;
}
cout << s;
```

Sau khi thực hiện đoạn chương trình trên, giá trị của biến s được in ra trên màn hình là bao nhiêu?$QMD$
WHERE id = '797515ac-bb53-45a0-ab56-b11afa798078'::uuid AND md5(content_md) = '1193a597f1a631743135cab2b3058992';

UPDATE public.questions SET content_md = $QMD$> 📚 **Tài liệu ôn thi:** NGHỆ AN (0902) - LẦN 1 - ĐA

Lựa chọn ngôn ngữ Python hoặc C++ để tìm hiểu đoạn chương trình sau:

**Đoạn chương trình viết bằng Python**

```python
s = 0
for i in range(1, 5):
    if i > 2:
        s = s + i * 2
    else:
        s = s + i
print(s)
```

**Đoạn chương trình viết bằng C++**

```cpp
int s = 0;
for (int i = 1; i < 5; i++)
    if (i > 2)
        s = s + i * 2;
    else
        s = s + i;
cout << s;
```

Sau khi thực hiện xong đoạn chương trình trên, kết quả nào sau đây được hiển thị trên màn hình?$QMD$
WHERE id = 'ed613037-530f-4990-ac3e-f9d66713d497'::uuid AND md5(content_md) = '7b1c682d1c82783f38a468ac4eba6e96';

UPDATE public.questions SET content_md = $QMD$> 📚 **Tài liệu ôn thi:** Ma de thi 0501 Tin hoc TT lan 2 (2025-2026)

Phát biểu nào bên dưới nêu đúng mục đích của đoạn mã CSS sau?

```css
.container {
    max-width: 600px;
    margin: 0 auto;
    text-align: center; }
```$QMD$
WHERE id = '1e31894f-226b-4a19-a5f2-9dd71875d1d8'::uuid AND md5(content_md) = '218db3dc62ac82a35192eddc92d84e8c';

UPDATE public.questions SET content_md = $QMD$> 📝 **Đề thi thử các tỉnh / sở:** NGHỆ AN - LẦN 1 - 2024 - 2025

Để hỗ trợ quản lý hoạt động bán hàng online, một cơ sở dữ liệu quan hệ được xây dựng với 4 bảng như sau:

- SANPHAM (idSanpham, tenSanpham, Gianhap, Giaban, Soluong) lưu thông tin các sản phẩm được bán trên website: mã sản phẩm, tên sản phẩm, giá nhập, giá bán, và số lượng có trong kho.
- KHACHHANG (idKhachhang, Hoten, Diachi) lưu thông tin người mua hàng: mã khách hàng, họ tên, Địa chỉ.
- DONHANG (idDonhang, idKhachhang, ngayDathang) lưu thông tin mỗi đơn hàng được đặt: mã đơn hàng, mã khách hàng, ngày đặt hàng.
- CHITIETDONHANG (idSanpham, idDonhang, soLuongmua) lưu chi tiết sản phẩm được đặt trong từng đơn hàng: Mã sản phẩm, Mã đơn hàng và số lượng mua.

Một số bạn học sinh đưa ra các ý kiến về việc khai thác cơ sở dữ liệu trên như sau:

```sql
SELECT SANPHAM.tenSanpham, CHITIETDONHANG.soLuongmua
FROM CHITIETDONHANG
INNER JOIN SANPHAM ON CHITIETDONHANG.idSanpham = SANPHAM.idSanpham;
```$QMD$
WHERE id = '3ee3bab9-4962-403c-ac66-f6bdcd8d8616'::uuid AND md5(content_md) = 'b32810540c0112b1ea4d42e0081aa581';

UPDATE public.questions SET content_md = $QMD$> 📝 **Đề thi thử các tỉnh / sở:** NGHỆ AN - LẦN 1 - 2024 - 2025

Để quản lý hoạt động mượn sách thư viện trong trường THPT, một cơ sở dữ liệu quan hệ được xây dựng với 3 bảng như sau:

- SACH (Masach, Tensach, Tacgia) lưu thông tin mã sách, Tên sách và tên Tác giả.
- NGUOIDOC (Mathe, HotenHS, Lop) lưu thông tin Mã thẻ, họ tên học sinh và lớp của học sinh.
- MUONSACH (Mathe, Masach, Ngaymuon, Ngaytra) lưu thông tin việc mượn sách, gồm: Mã thẻ, Mã sách, Ngày mượn và Ngày trả.

Một học sinh có thể mượn nhiều sách và mỗi sách có thể được nhiều học sinh mượn vào những thời điểm khác nhau. Khi tìm hiểu về cơ sở dữ liệu trên, một số bạn học sinh đưa ra các nhận xét sau:

```sql
SELECT HotenHS, Lop
FROM NGUOIDOC
WHERE Lop = '12B2';
```

```sql
SELECT NGUOIDOC.HotenHS, MUONSACH.Ngaymuon
FROM MUONSACH
INNER JOIN NGUOIDOC ON MUONSACH.Mathe = NGUOIDOC.Mathe
WHERE SACH.Masach = 1;
```$QMD$
WHERE id = 'f678c26d-e1d5-424d-ab48-56ea48c38203'::uuid AND md5(content_md) = '04bb4c39a5f5db7e2a0a2da5a74c7bab';

UPDATE public.questions SET content_md = $QMD$> 📝 **Đề thi thử các tỉnh / sở:** Made 0501

Xét tệp index.html và tệp style.css sau:

**index.html**

```html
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
```

**style.css**

```css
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
```

Khi mở tệp index.html bằng trình duyệt web, Minh đưa ra các nhận định sau:$QMD$
WHERE id = 'c76b3afd-35ab-4597-ae7f-9136848d895f'::uuid AND md5(content_md) = 'd1675ace3c4e74362a181136bfd7dc90';

UPDATE public.questions SET content_md = $QMD$> 📝 **Đề thi thử các tỉnh / sở:** Tin - Đề 0501

Chọn một trong hai ngôn ngữ Python hoặc C++ để tìm hiểu chương trình sau đây.

**Viết bằng ngôn ngữ C++**

```cpp
vector<int> arr = {12, 7, 9, 20, 15};
int even_total = 0;
for (int x : arr)
    if (x % 2 == 0)
        even_total += x;
arr.push_back(even_total);
```

**Viết bằng ngôn ngữ Python**

```python
arr = [12, 7, 9, 20, 15]
even_total = 0
for x in arr:
    if x % 2 == 0: even_total += x
arr.append(even_total)
```

Một số bạn học sinh nhận xét về chương trình trên như sau:$QMD$
WHERE id = 'f78aa21d-3204-47b2-a18c-3f5f68a9617a'::uuid AND md5(content_md) = 'fe80cc427c40c12ee2ad844fe0c75596';

UPDATE public.questions SET options = jsonb_set(options, '{2,text}', to_jsonb($QMD$Câu lệnh SQL sau đây liệt kê mã mặt hàng, tên mặt hàng của những mặt hàng có đơn giá lớn hơn 10000:

```sql
SELECT ma_mh, ten_mh, don_gia
FROM MAT_HANG
WHERE don_gia> 10000
```$QMD$::text))
WHERE id = 'b3dea886-72c4-4b62-a939-f3408e8e3190'::uuid AND options -> 2 ->> 'key' = 'c' AND md5(options -> 2 ->> 'text') = '0628e18fe94daa15b0ae03a56ede2bde';

UPDATE public.questions SET options = jsonb_set(options, '{2,text}', to_jsonb($QMD$Để tính điểm trung bình và xếp hạng học sinh từ cao xuống thấp sử dụng câu lệnh:

```sql
SELECT hocsinh.hoten SUM(diem.diem * diem.hesodiem) / SUM(diem.hesodiem) AS diemTB
FROM hocsinh INNER JOIN diem ON hocsinh.idHocsinh = diem.idHocsinh
GROUP BY hocsinh.idHocsinh, hocsinh.hoten ORDER BY diemTB DESC;
```$QMD$::text))
WHERE id = '0f1a9b36-fc74-46f4-aa04-1964dd664f33'::uuid AND options -> 2 ->> 'key' = 'c' AND md5(options -> 2 ->> 'text') = 'd33dc78005b0018e3d559d8c8516be9a';

UPDATE public.questions SET content_md = $QMD$> 📚 **Tài liệu ôn thi:** Đề 8

Xét đoạn mã giả mô tả thuật toán Tìm kiếm nhị phân trên một mảng số nguyên đã được sắp xếp theo thứ tự tăng dần như sau:

```text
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
```

Các bạn học sinh nêu ra các ý kiến như sau:$QMD$
WHERE id = '7c3c042a-ea86-4f52-a6d8-24a3b12744d8'::uuid AND md5(content_md) = '200c3286b8eb3fe5dbcb3137dd8cd1d9';

UPDATE public.questions SET content_md = $QMD$> 📝 **Đề thi thử các tỉnh / sở:** Tin - Đề 0501

Chọn một trong hai ngôn ngữ Python hoặc C++ để tìm hiểu chương trình sau đây.

**Viết bằng ngôn ngữ C++**

```cpp
int binary_search(const vector<int>& arr, int left, int right, int x) {
    if (left > right) return -1;
    int mid = (left + right) / 2;
    if (arr[mid] == x) return mid;
    else if (arr[mid] > x) return binary_search(arr, left, mid - 1, x);
    else return binary_search(arr, mid + 1, right, x);
}
```

**Viết bằng ngôn ngữ Python**

```python
def binary_search(arr, left, right, x):
    if left > right: return -1
    mid = (left + right) // 2
    if arr[mid] == x: return mid
    elif arr[mid] > x: return binary_search(arr, left, mid - 1, x)
    else: return binary_search(arr, mid + 1, right, x)
```

Một số bạn học sinh nhận xét về chương trình trên như sau:$QMD$
WHERE id = 'f7f80407-ef61-4b11-a744-b956800bb62e'::uuid AND md5(content_md) = '3b75556a88ea3dda580cdc5419aff5ac';

UPDATE public.questions SET content_md = $QMD$> 📝 **Đề thi thử các tỉnh / sở:** Tin - Đề 0502

Chọn một trong hai ngôn ngữ Python hoặc C++ để tìm hiểu chương trình sau đây:

**Viết bằng ngôn ngữ C++**

```cpp
int linearSearchRecursive(const vector<int>& arr, int index, int x) {
    if (index >= arr.size()) return -1;
    if (arr[index] == x) return index;
    return linearSearchRecursive(arr, index + 1, x);
}
```

**Viết bằng ngôn ngữ Python**

```python
def linear_search_recursive(arr, index, x):
    if index >= len(arr): return -1
    if arr[index] == x: return index
    return linear_search_recursive(arr, index + 1, x)
```

Một số bạn học sinh nhận xét về chương trình trên như sau:$QMD$
WHERE id = '2b60eabf-63f4-4707-ac1f-34a6fbe99be7'::uuid AND md5(content_md) = '17092dd44d54088ab589eb50cdfcbb3f';

UPDATE public.questions SET content_md = $QMD$> 📚 **Tài liệu ôn thi:** Đề 4

Trong buổi chào cờ đầu tuần, Đoàn trường đã điều hành các lớp xếp hàng theo đúng vị trí đã chỉ định. Để đảm bảo không bị xáo trộn tất cả các học sinh đã đứng đúng hàng của lớp mình và không gây mất trật tự chung, Đoàn trường yêu cầu các lớp thực hiện sắp xếp thứ tự chiều cao của các bạn học sinh trong lớp theo thuật toán sau (chọn một trong hai ngôn ngữ Python hoặc C++ để tìm hiểu):

**C++**

```cpp
void sort(int a[], int n)
{
    for (int i = 1; i < n; i++)
    {
        int key = a[i];
        int j = i - 1;
        while (j >= 0 && a[j] > key)
        {
            a[j + 1] = a[j]; j--;
        }
        a[j + 1] = key;
    }
}
```

**Python**

```python
def sort(a):
    for i in range(1, len(a)):
        key = a[i]
        j = i - 1
        while j >= 0 and a[j] > key:
            a[j + 1] = a[j]
            j -= 1
        a[j + 1] = key
```

Một số bạn học sinh đã đưa ra nhận xét sau:$QMD$
WHERE id = 'ae81f7ee-5d7e-4c3d-a746-8f7660e8a0e5'::uuid AND md5(content_md) = 'f12ba7f56f016c83aa60b923e82d6baf';

UPDATE public.questions SET content_md = $QMD$> 📚 **Tài liệu ôn thi:** Bộ 500 câu hỏi trắc nghiệm môn tin học lớp 10 (bộ sách kết nối tri ...

Viết chương trình nhập vào 4 số và tính tổng của chúng. Các dòng lệnh số mấy bị sai?

```python
a = int(input(“Nhập số a”))
b = float(input(“Nhập số b”))
c = int(input(“Nhập số c”))
d = input(“Nhập số d”)
print(“Tổng là: ”, a+b+c+d)
```$QMD$
WHERE id = '2d0f880a-6a4b-46a7-a54e-b13c480354f4'::uuid AND md5(content_md) = '819f8aa389e34c4566521a9bb4001983';

UPDATE public.questions SET content_md = $QMD$> 📚 **Tài liệu ôn thi:** Ma de thi 0501 Tin hoc TT lan 2 (2025-2026)

Chọn một trong hai ngôn ngữ Python hoặc C++ để xem xét đoạn chương trình sau:

**Đoạn chương trình viết bằng ngôn ngữ Python**

```python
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
```

**Đoạn chương trình viết bằng ngôn ngữ C++**

```cpp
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
```

Khi nhập giá trị n = 28, chương trình sẽ in ra kết quả gì?$QMD$
WHERE id = '1dd9adf5-776c-48cb-ac80-3b26f03accf1'::uuid AND md5(content_md) = '2ae42a910e49a04f3d1b01006e96540d';

UPDATE public.questions SET content_md = $QMD$> 📚 **Tài liệu ôn thi:** Trắc nghiệm Xâu

Kết quả của chương trình sau nếu s = “python122112” là gì?

```python
s = input("Nhập xâu kí tự bất kì:")
kq = False
for i in range(len(s)-1):
    if s[i] == "2" and s[i+1] == "1":
        kq = True
        break
print(kq)
```$QMD$
WHERE id = '39fe7795-3294-4e4d-a197-31af5c8c4ae9'::uuid AND md5(content_md) = '19195d4221d63565b9679674b3afca6d';

UPDATE public.questions SET content_md = $QMD$> 📚 **Tài liệu ôn thi:** Chuyên đề 10F. Lập trình cơ bản

Trong đoạn mã sau, nếu giá trị của biến y là 4, kết quả in ra sẽ là gì?

```python
y = 4
if y % 2 == 0:
    print("Là số chẵn")
else:
    print("Là số lẻ")
```$QMD$
WHERE id = 'fef077d5-b211-41af-a189-1dec59660947'::uuid AND md5(content_md) = '3eb77fd4a9898a129e245c620e450067';

UPDATE public.questions SET content_md = $QMD$> 📚 **Tài liệu ôn thi:** Bộ 500 câu hỏi trắc nghiệm môn tin học lớp 10 (bộ sách kết nối tri ...

Hoàn thiện chương trình sau:

```python
def USCLN_2(a, b):
    r = a % b
    while r != 0:
        a = b
        b = r
        r = a % b
    return (…)
```$QMD$
WHERE id = 'b3b6d801-34b5-46c8-aa4b-4bd9a986bf76'::uuid AND md5(content_md) = '7ab4278c1eefcc31a2e86d95352b6c53';

UPDATE public.questions SET content_md = $QMD$> 📚 **Tài liệu ôn thi:** Bộ 500 câu hỏi trắc nghiệm môn tin học lớp 10 (bộ sách kết nối tri ...

Chương trình sau bị lỗi ở dòng lệnh thứ bao nhiêu?

```python
def msg():
    a=10
    print("Gia tri cua a la",a)
    return msg()
print a
```$QMD$
WHERE id = 'e3f63808-811e-4249-a5b5-8ef46eb421e8'::uuid AND md5(content_md) = '6cc09680648f12d1a348ee35aa4d831e';

UPDATE public.questions SET content_md = $QMD$> 📚 **Tài liệu ôn thi:** Bộ 500 câu hỏi trắc nghiệm môn tin học lớp 10 (bộ sách kết nối tri ...

Chương trình sau bị lỗi ở dòng lệnh thứ bao nhiêu?

```python
def add(a, b):
    x = a + b
    return(x)
add(1, 2)
add(5, 6)
```$QMD$
WHERE id = '67836351-2be5-439c-a45b-5c571b6b40cd'::uuid AND md5(content_md) = '5103623f78527ee9a2d17b618b3ef8e4';

UPDATE public.questions SET options = jsonb_set(options, '{3,text}', to_jsonb($QMD$Câu lệnh SQL để liệt kê tên độc giả, tên sách và ngày mượn với các giao dịch có ngày mượn "18/7/2025" là:

```sql
SELECT DOCGIA.TenDG, SACH.TenSach, MUONTRA.NgayMuon
FROM MUONTRA JOIN DOCGIA ON MUONTRA.MaDG = DOCGIA.MaDG
JOIN SACH ON MUONTRA.MaSach = SACH.MaSach
WHERE MUONTRA.NgayMuon = '2025-07-18';
```$QMD$::text))
WHERE id = '7fccafd8-3a69-47f5-9b61-5d8d5ec5d4c1'::uuid AND options -> 3 ->> 'key' = 'd' AND md5(options -> 3 ->> 'text') = '17e593566012baad903e448c3ba60557';

UPDATE public.questions SET content_md = $QMD$> 📚 **Tài liệu ôn thi:** Bộ 500 câu hỏi trắc nghiệm môn tin học lớp 10 (bộ sách kết nối tri ...

Cho biết kết quả của đoạn chương trình dưới đây:

```python
a = 10
while a < 11: print(a)
```$QMD$
WHERE id = '40c4311d-b9cb-4fc8-a948-d069fb676def'::uuid AND md5(content_md) = 'f5713deec4dbaa0fc033a4c9f64b93c2';

UPDATE public.questions SET content_md = $QMD$> 📚 **Tài liệu ôn thi:** Bộ 500 câu hỏi trắc nghiệm môn tin học lớp 10 (bộ sách kết nối tri ...

Đoạn lệnh sau làm nhiệm vụ gì?

```python
A = []
for x in range(10):
    append(int(input()))
```$QMD$
WHERE id = '4c4afaf4-2adf-4a51-a9ae-a7323acc5530'::uuid AND md5(content_md) = '1e307f7e14ce46f2ade298b83cc2f7f7';

UPDATE public.questions SET content_md = $QMD$> 📚 **Tài liệu ôn thi:** Bộ 500 câu hỏi trắc nghiệm môn tin học lớp 10 (bộ sách kết nối tri ...

Hàm sau có chức năng gì?

```python
def sum(a, b):
    print("sum = " + str(a + b))
```$QMD$
WHERE id = '5f4adea4-8176-4e4f-af51-425660fa9dbd'::uuid AND md5(content_md) = 'b7c0a9fa80be4db8a227bea85cebdba0';

UPDATE public.questions SET content_md = $QMD$> 📚 **Tài liệu ôn thi:** Bộ 500 câu hỏi trắc nghiệm môn tin học lớp 10 (bộ sách kết nối tri ...

Chương trình sau hiển thị kết quả như thế nào?

```python
def ham():
    print(country)
ham("Sweden")
ham("India")
ham("Brazil")
```$QMD$
WHERE id = '05fda334-eddc-4af4-a79d-e6375956b9fe'::uuid AND md5(content_md) = '8b2cd613b6265041eb9a7fc8da6b61c5';

UPDATE public.questions SET content_md = $QMD$> 🏛️ **Nguồn:** Đề thi thử TN THPT 2025 – Sở GD&ĐT An Giang

Nam đã viết một đoạn mã CSS để định dạng văn bản cho trang web của lớp như sau:

```html
<style> .doan1 {color:red; font-size: 20px;}
#doan2 {color:green; font-size:150%;} </style>
```

Một số bạn trong lớp, sau khi xem đoạn mã của Nam đã đưa ra các phát biểu sau:$QMD$
WHERE id = 'fffe4d87-8b79-45b9-a841-1684f5e25885'::uuid AND md5(content_md) = '0b7db01c8be2d59ba0ab592bb69bbe83';

UPDATE public.questions SET options = jsonb_set(options, '{3,text}', to_jsonb($QMD$Câu lệnh sau giúp tìm danh sách tài xế đã thực hiện chuyến vận chuyển từ Hà Nội đến TP.HCM trong tháng 3 năm 2024:

```sql
SELeCt TAI_XE.MaTX, TAI_XE.HoTen, TaI_XE.sDt
FROM TAI_XE
JOIN LICH_TRINH ON TAI_XE.MaTX = LICH_TRINH.MaTX
where LICH_TRINH.DiemXP = 'Hà Nội'
AND LICH_TRINH.DiemDen = 'TP.HCM'
AND LICH_TRINH.NgayKhoiHanh BETWEEN '2024-03-01' AND '2024-03-31';
```$QMD$::text))
WHERE id = '30808245-6d75-45ad-adf7-cf1bcebc5348'::uuid AND options -> 3 ->> 'key' = 'd' AND md5(options -> 3 ->> 'text') = '54bc8ac576c55210060a524d4f4cb91d';

UPDATE public.questions SET content_md = $QMD$> 📚 **Tài liệu ôn thi:** DE TN - THPT CHAU THANH 2

Phương án nào cho bên dưới mô tả đúng định dạng của văn bản được hiển thị khi thực hiện đọan mã HTML sau?

```html
<head> <style>
  h1{color: blue; font-size: 13px} h1{color: green; font-size: 14px}
</style> </head>
<body> <h1>Hôm nay có bão</h1> </body>
```$QMD$
WHERE id = 'dbfed59a-8ac5-4c87-a298-5d41090c49e9'::uuid AND md5(content_md) = '11f5c73730848c469746c3bb8e0112db';

UPDATE public.questions SET options = jsonb_set(options, '{3,text}', to_jsonb($QMD$Để liệt kê các mã đơn hàng có bán sản phẩm tên là 'A' có thể thực hiện truy vấn sau:

```sql
SELECT DONHANG.maDH
FROM DONHANG INNER JOIN SANPHAM
ON DONHANG.maSP = SANPHAM.maSP
WHERE SANPHAM.tenSP = 'A'
```$QMD$::text))
WHERE id = '963ee83d-8542-459b-a82c-54673c960c79'::uuid AND options -> 3 ->> 'key' = 'd' AND md5(options -> 3 ->> 'text') = '4e17f09aab6d007445ba353215c71aef';

UPDATE public.questions SET options = jsonb_set(options, '{3,text}', to_jsonb($QMD$Để hiển thị thông tin học sinh và điểm tất cả các môn (gồm các trường TenHS, TenMH, Diem) của các học sinh tham gia kiểm tra, ta thực hiện câu lệnh truy vấn sau:

```sql
SELECT HOC_SINH.TenHS, MON_HOC.TenMH, MON_HOC.Diem
FROM HOC_SINH INNER JOIN MON_HOC ON HOC_SINH.MaHS = MON_HOC.MaHS
```$QMD$::text))
WHERE id = 'e3664c91-d3ea-4a84-aff6-b7b1803aa197'::uuid AND options -> 3 ->> 'key' = 'd' AND md5(options -> 3 ->> 'text') = '0a51a4cc846c493001a54a0af9c339db';

UPDATE public.questions SET options = jsonb_set(options, '{3,text}', to_jsonb($QMD$Câu lệnh SQL sau đây liệt kê tên khách hàng và tên sản phẩm trong hóa đơn có mã là "HD001".

```sql
SELECT KHACH_HANG.TenKH, SAN_PHAM.TenSP
FROM KHACH_HANG
INNER JOIN HOA_DON ON KHACH_HANG.MaKH = HOA_DON.MaKH
INNER JOIN SAN_PHAM ON HOA_DON.MaSP = SAN_PHAM.MaSP
WHERE HOA_DON.MaHD = “HD001”;
```

B. Phần riêng$QMD$::text))
WHERE id = '1204fea9-20b5-4e74-aebe-dd0680778fb8'::uuid AND options -> 3 ->> 'key' = 'd' AND md5(options -> 3 ->> 'text') = 'dff9b44ce5597dab2b00af483ccf16a0';

UPDATE public.questions SET content_md = $QMD$> 📚 **Tài liệu ôn thi:** Bộ 500 câu hỏi trắc nghiệm môn tin học lớp 10 (bộ sách kết nối tri ...

Chương trình sau nên sửa như thế nào. Chọn phương án đúng nhất.

```python
fruits = ['Banana', 'Apple', 'Lime']
print(fruits[4])
```$QMD$
WHERE id = 'f09c0ae0-80fb-46cf-aff6-f2a5059236a7'::uuid AND md5(content_md) = 'a4ce9d53c89476078f1a87749cadc256';

UPDATE public.questions SET content_md = $QMD$> 📚 **Tài liệu ôn thi:** Bộ 500 câu hỏi trắc nghiệm môn tin học lớp 10 (bộ sách kết nối tri ...

Chương trình sau thực hiện công việc gì?

```python
>>> S = 0
>>> for i in range(len(A)):
        if A[i] > 0:
            S = S + A[i]
>>> print(S)
```$QMD$
WHERE id = 'c54b4c9b-8718-4834-a876-5a53800cd27d'::uuid AND md5(content_md) = '4cf9dd623a19e14cfe1320027ec0ad92';
