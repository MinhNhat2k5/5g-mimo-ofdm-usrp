# Nguồn gốc tham số bước 4

Theo code ngày 12/12/2026. Cột "Loại": **Đọc** = đọc từ bo; **Chốt** = Nhật quyết định; **Tính** = suy ra; **Đo** = đo bằng mô phỏng; **Giả định** = chưa kiểm.

## 1. Vô tuyến và phần cứng

| Tham số | Giá trị | Loại | Nguồn, lý do |
|---|---|---|---|
| Card | Basic TX + Basic RX | Đọc | `uhd_usrp_probe` bo 1. Bo 2 giống hệt theo Nhật, chưa có kết quả probe |
| Tần số phát | 144 MHz | Chốt | VERT400 có ba băng 144, 400 và 1200 MHz; chỉ băng 144 MHz nằm trong dải card Basic (tới khoảng 250 MHz) |
| Tần số đặt bên thu | 44 MHz | Tính | ADC 100 MS/s: 144 − 100 = 44 MHz. Nằm ở vùng Nyquist 3 nên phổ không bị đảo |
| Tốc độ mẫu | 100e6/12 ≈ 8,333 MS/s | Chốt | Xem mục 2 |
| Nguồn nhịp và giờ bo 2 | `mimo` | Đọc | Bo liệt kê nguồn này và cảm biến `mimo_locked` |
| Subdev | `A:A` cả hai phía | **Giả định** | Kiểm ở bước A1 |
| RF1 phát, RF2 thu | | **Giả định** | Kiểm ở bước A1 |
| Khoảng cách anten | khoảng 1 m | Tính | Nửa bước sóng: 3e8 / 144e6 / 2 = 1,04 m |
| IP | 192.168.10.2 và .3 | Chốt | Mặc định của N210 là .2; bo 2 phải đổi |

## 2. Vì sao 100e6/12

N210 chỉ chạy được 100 MHz chia số nguyên. Hệ thống thiết kế ở 7,68 MS/s; hai lựa chọn gần nhất là 100/13 và 100/12.

| | 100e6/13 | 100e6/12 |
|---|---|---|
| Tốc độ | 7,692 MS/s | 8,333 MS/s |
| Bộ lọc nửa băng của bo | Không dùng được (số lẻ) | Dùng được |
| Phổ tụt ở mép băng, mỗi phía | 4,6 dB | 1,1 dB |
| Khoảng cách sóng mang con thật | 15,02 kHz | 16,28 kHz |
| Băng thông (99% công suất) | 4,34 MHz | khoảng 4,7 MHz |
| Lưu lượng 2 kênh, 16 bit | 492 Mbit/s | 533 Mbit/s |

Độ tụt tính theo bộ lọc CIC 4 tầng, **chưa đo trên bo**. File phát dùng nguyên cho cả hai tốc độ: 512 mẫu vẫn là một symbol, chỉ kéo giãn hay co lại theo thời gian. Khoảng cách sóng mang con lệch chuẩn 15 kHz khoảng 8,5%; phải ghi trong báo cáo.

`p.fs` trong MATLAB vẫn là 7,68 MS/s. Phát và giải không bị ảnh hưởng, vì ước lượng và bù CFO dùng cùng một `p.fs`. Nhưng CFO in ra Hz sẽ thấp hơn thật khoảng 7,8%.

## 3. Tín hiệu

| Tham số | Giá trị | Loại | Nguồn, lý do |
|---|---|---|---|
| Lưới, FFT, CP, DMRS | như bước 1, 2b, 2f | Chốt | [Bước 1](../../buoc-1_mo-phong-thuan/tai-lieu/NGUON-GOC-THAM-SO.md), [2f](../../buoc-2_mo-phong-co-loi/2f_mimo-2x2/tai-lieu/NGUON-GOC-THAM-SO.md) |
| Preamble | cả hai anten, ×1/√2 | Chốt | Anten thu 2 có thể ở xa anten phát 1 |
| `gPhat` | 0,5 | Chốt | Giữ từ 2e, 2f. Bộ file hiện tại có đỉnh 0,80, không mẫu nào bị cắt |
| Số khung trong file | 20 | Chốt | Như bước 4a |
| Đoạn lặng đầu file | 76 923 mẫu | Chốt | Từ 4a (10 ms ở 100/13; nay là 9,2 ms). Script hai bo bỏ qua đoạn này |
| `--bien-do` | 0,1 | Chốt | Bắt đầu nhỏ cho an toàn |
| `--nsamp` | 1 000 000 mỗi bo | Chọn | 0,12 s, khoảng 121 khung; đủ để tính trung bình, file 8 MB |
| Thu sau phát | 0,1 s | Chọn | Bỏ đoạn bo mới khởi động |

## 4. Máy thu

| Tham số | Giá trị | Loại | Nguồn, lý do |
|---|---|---|---|
| Cân bằng | ZF | Đo | BER chỉ gấp tối đa 1,15 lần MMSE ở vùng làm việc (4d) |
| Ngưỡng EVM | 15% | Chốt | Kế hoạch đề tài |
| Ngưỡng `cond(H)` | 10 | Chốt | Xem lại sau lần đo đầu. Ở mức 10 cần SNR 32,9 dB |
| Lệch tối đa hai file thu | 3 mẫu ≈ 0,36 µs | Đo | 3 mẫu: EVM 5,1%; 10 mẫu: 17,3% (4c) |
| Ngưỡng chạm biên ADC | 0,1% mẫu có \|I\| hoặc \|Q\| ≥ 0,99 | Chốt | Từ bước 4a |
| Ô đo nhiễu | cách tâm 154–190 | Chọn | Ngoài băng tín hiệu (144), chừa 9 ô tránh rò; không ra quá xa vì bộ lọc của bo giảm nhiễu ở mép |

## 5. Ngưỡng test

| Test | Ngưỡng | Vì sao |
|---|---|---|
| T6 | < 0,1% giá trị bị cắt | Như B2 của bước 4a |
| T9 | EVM < 1% | Không có kênh; chừa chỗ cho vài mẫu bị cắt |
| R3 | ≥ 8 trên 10 khung | Mất tối đa một khung đầu và một khung cuối |
| R7 | `cond(H)` lệch < 5% | H gần suy biến nên sai số ước lượng bị khuếch đại |
| K3 | k trong [1; 2,1] | Hai cận lý thuyết, cộng 5% dư |
| K6 | 24 dB | Cao hơn cận k = 2 (23,0 dB) 1 dB |
| K8 | ±2 mẫu | Máy thu đọc FFT sớm 8 mẫu nên chịu được |
| K10 | < 1 dB | Đủ để tra bảng SNR cần thiết |
