# Nguồn gốc mọi thứ trong bước 2e

| Nguồn | Nghĩa |
|---|---|
| **A. Chuẩn / lý thuyết / thiết bị** | Thông số phần cứng, công thức lý thuyết |
| **B. Lựa chọn của nhóm** | Nhiều cách làm đúng, nhóm chọn một |
| **C. Tính ra / đo ra từ A và B** | Hệ quả của phép tính hoặc đo mô phỏng |

---

## 1. Vì sao có bước 2e – B

[Kế hoạch của Nhật](../../../../01_tai-lieu/ke-hoach/ke-hoach-cua-nhat.md), bước 2 mục 2e: giới hạn biên độ ±1 và chuẩn hoá ở máy phát. Phải có trước khi lên bo (bước 3–5): UHD nhận mẫu float, và mẫu ngoài ±1 bị bão hoà.

---

## 2. Mô hình DAC

| Thứ | Giá trị | Nguồn | Giải thích |
|---|---|---|---|
| Tầm mẫu | **\|I\|, \|Q\| ≤ 1** | A | UHD, kiểu mẫu `fc32`: giá trị float ±1 ứng với toàn thang của DAC 16 bit (bo N210 dùng DAC 16 bit, 400 MS/s) |
| Cách cắt | **Riêng I và Q** | A + B | DAC có hai kênh I, Q độc lập; Nhật chọn 05/12/2026 |
| Vị trí trong kênh | Đầu tiên | A | DAC ở máy phát, trước anten và đa đường |
| Lượng tử hoá 16 bit | Bỏ qua | B | Nhiễu lượng tử ≈ −98 dB toàn thang, nhỏ hơn mọi nhiễu khác rất nhiều |

---

## 3. Chuẩn hoá ở máy phát

| Thứ | Giá trị | Nguồn | Giải thích |
|---|---|---|---|
| Kiểu | **Hệ số cố định** | B | Nhật chọn 05/12/2026: công suất phát không đổi giữa các khung |
| RMS khung chưa co | 0.74 | C | Công suất 0.5625 = 288/512 (thiết kế ở 2c), √0.5625 = 0.75 |
| Đỉnh I/Q mỗi khung (16QAM) | trung bình 2.16; lớn nhất **3.20** trên 5000 khung | C | Đo. Phân vị 99% là 2.62, 99.9% là 2.87 |
| PAPR slot | trung bình 9.9 dB, lớn nhất 12.0 dB (500 khung) | C | Đo; điển hình cho OFDM vài trăm sóng mang con |
| **g** | **0.5** | B + C | Cắt khoảng 0.03% mẫu (EVM 0.54% không nhiễu). Lịch sử: 0.35 (cắt 6/5000 khung, sai vì chọn từ 500 khung) → 0.30 (không bao giờ cắt, mất 10.5 dB, BER qua TDL-C kém 2.3 lần so với 0.5) → 0.5. Nhật chốt 05/12/2026 sau hình 3 |
| Mất SNR | 20·log10(0.5) = **−6.0 dB** | C | Nhiễu máy thu không đổi, tín hiệu nhỏ đi 0.5 lần |

---

## 4. Định nghĩa SNR – B

Giữ định nghĩa của 2a: `k.snrdB` cho nhiễu σ² = 10^(−SNR/10), so với điểm QAM công suất 1 **nếu phát không co**. Có co g thì SNR thật = `k.snrdB` + 20·log10(g). Nhật chọn 05/12/2026, để thấy được cái giá của việc co. Các script trước 2e không co, nên số liệu của chúng không đổi.

---

## 5. Ngưỡng test – B

| Test | Ngưỡng | Vì sao |
|---|---|---|
| N2 | dưới 0.1% mẫu bị cắt trên 200 khung | Chấp nhận cắt hiếm; đo 0.03% |
| N3 | không co: EVM ≥ 5%; co: < 1% | Đo 10.6% và 0.54%; ngưỡng ở giữa, xa cả hai |
| E2 | ≤ 1.1 lần, ở 15 dB | Nếu không cắt thì bằng nhau tuyệt đối; cắt hiếm thêm rất ít lỗi (đo 1.001) |

---

## 6. Các con số của script – B

| Thứ | Giá trị | Vì sao |
|---|---|---|
| Hình 1 | 2000 khung 16QAM | Đủ thấy đuôi phân bố |
| Hình 2 | 20 khung, không kênh, không nhiễu | Chỉ thấy méo do DAC |
| Hình 3 | g 0.15..1, SNR khi g = 1 là 30 và 40 dB, 150 slot | Phủ từ co mạnh đến không co |
| Seed | `rng(6)` script; `rng(51..55)` test | Lặp lại được |
