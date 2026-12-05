# Hướng dẫn chạy bước 2a – Nhiễu AWGN

Đã chạy thử ngày 05/12/2026 trên MATLAB R2025a: 24/24 test qua (16 test bước 1 + 8 test mới), BER mô phỏng khớp lý thuyết ở mọi mức SNR.

Tài liệu khác của bước 2a, cùng thư mục này:
- [GIAI-THICH-CODE.md](GIAI-THICH-CODE.md): giải thích `kenhTruyen.m` và `chay_buoc2a.m`.
- [GIAI-THICH-HINH.md](GIAI-THICH-HINH.md): đọc đường BER và chòm sao.
- [GIAI-THICH-TEST.md](GIAI-THICH-TEST.md): 8 test mới.
- [NGUON-GOC-THAM-SO.md](NGUON-GOC-THAM-SO.md): định nghĩa SNR, công thức lý thuyết, các con số từ đâu.

---

## 1. Bước 2a làm gì

Bước 1 nối thẳng máy phát với máy thu (`rx = tx`). Bước 2a thay dòng đó bằng một **hàm kênh** có cộng **nhiễu trắng Gauss** (AWGN):

```
bit → [máy phát bước 1] → tx → kenhTruyen(tx, k) → rx → [máy thu bước 1] → bit
                                  └─ cộng nhiễu theo SNR
```

Máy phát và máy thu **giữ nguyên 100%** như bước 1. Chỉ có một thứ mới, nên nếu có sai thì chỉ có thể sai ở hàm kênh.

**Câu hỏi bước 2a trả lời:** khi có nhiễu, hệ thống có cho BER **đúng như lý thuyết** không?
- Nếu đúng, ta tin được cả hệ thống lẫn cách đo SNR. Mọi bước sau sẽ so sánh với đường này.
- Nếu lệch, hoặc định nghĩa SNR sai, hoặc máy phát/thu có lỗi mà bước 1 không lộ ra.

**Vì sao nhiễu là lỗi đầu tiên được thêm:** mọi máy thu thật đều có nhiễu (nhiễu nhiệt của mạch). Nó là lỗi đơn giản nhất, có công thức lý thuyết chính xác để đối chiếu, và không cần thêm khối sửa lỗi nào ở máy thu.

---

## 2. File của bước 2a

| File | Mới hay cũ | Để làm gì |
|---|---|---|
| `02_mo-phong/kenh-truyen/kenhTruyen.m` | **Mới** | Hàm kênh: cộng nhiễu AWGN theo SNR. Các bước 2b–2f sẽ thêm lỗi vào hàm này |
| `07_lo-trinh-5-buoc/buoc-2_mo-phong-co-loi/2a_nhieu-awgn/chay_buoc2a.m` | **Mới** | Quét SNR 0–20 dB, đo BER, vẽ 2 hình |
| `04_kiem-thu/testplan_buoc2a.md` | **Mới** | Yêu cầu và danh sách test, viết trước code |
| `04_kiem-thu/test_kenh.m` | **Mới** | 5 test cho hàm kênh |
| `04_kiem-thu/test_chuoi_buoc2a.m` | **Mới** | 3 test BER toàn chuỗi |
| `06_ket-qua/hinh/buoc2a_*.png` | **Mới** | 2 hình kết quả |
| Mọi file của máy phát, máy thu, `nrParams.m` | Cũ, **không sửa** | |

---

## 3. Cách chạy

Trong MATLAB:
```matlab
cd 'E:\HUST\ET4240E - Truyen Thong Vo Tuyen\Project'
startup
runtests('04_kiem-thu')                                         % phải ra 24 Passed
run('07_lo-trinh-5-buoc/buoc-2_mo-phong-co-loi/2a_nhieu-awgn/chay_buoc2a.m')   % mất khoảng 1–2 phút
```

Từ PowerShell:
```powershell
cd 'E:\HUST\ET4240E - Truyen Thong Vo Tuyen\Project'
& 'D:\APP\MATLAB\R2025a\R2025a\bin\matlab.exe' -batch "startup; runtests('04_kiem-thu'); run('07_lo-trinh-5-buoc/buoc-2_mo-phong-co-loi/2a_nhieu-awgn/chay_buoc2a.m')"
```

Script dùng `rng(2)` nên mỗi lần chạy ra đúng cùng một kết quả.

---

## 4. Kết quả đúng phải thấy

### 4.1. Bảng in ra Command Window (trích)

```
QPSK   SNR =  0 dB:    8064 bit,  1272 lỗi, BER = 1.58e-01 (lý thuyết 1.59e-01)
QPSK   SNR =  6 dB:   16128 bit,   404 lỗi, BER = 2.50e-02 (lý thuyết 2.30e-02)
QPSK   SNR = 10 dB:  370944 bit,   307 lỗi, BER = 8.28e-04 (lý thuyết 7.83e-04)
QPSK   SNR = 12 dB: 1612800 bit,    53 lỗi, BER = 3.29e-05 (lý thuyết 3.43e-05)
QPSK   SNR = 14 dB: 1612800 bit,     0 lỗi, BER = 0.00e+00 (lý thuyết 2.70e-07)
16QAM  SNR = 10 dB:   16128 bit,   980 lỗi, BER = 6.08e-02 (lý thuyết 5.90e-02)
16QAM  SNR = 16 dB:  177408 bit,   320 lỗi, BER = 1.80e-03 (lý thuyết 1.79e-03)
16QAM  SNR = 20 dB: 3225600 bit,     8 lỗi, BER = 2.48e-06 (lý thuyết 2.90e-06)
```

Cách đọc:
- **BER mô phỏng sát BER lý thuyết** ở mọi mức SNR. Chênh lệch chỉ vài phần trăm, do số bit lỗi đếm được có hạn.
- **Số bit tăng khi SNR tăng:** script chạy đến khi đếm đủ 300 bit lỗi hoặc đủ 200 slot. SNR cao thì lỗi hiếm, phải chạy nhiều bit hơn.
- **QPSK từ 14 dB: 0 lỗi** dù lý thuyết là 2.7×10⁻⁷. Lý do: 1.6 triệu bit × 2.7×10⁻⁷ ≈ 0.4 lỗi, tức gần như chắc chắn đếm được 0. Đây không phải sai; muốn đo thì phải chạy hàng trăm triệu bit.
- **16QAM cần SNR cao hơn QPSK khoảng 7 dB** để đạt cùng BER. Ví dụ BER ≈ 10⁻³: QPSK ở khoảng 10 dB, 16QAM ở khoảng 16.5 dB.

### 4.2. Hình

| File | Phải thấy |
|---|---|
| `06_ket-qua/hinh/buoc2a_ber-theo-snr.png` | Chấm (mô phỏng) nằm **trên** đường (lý thuyết) cho cả QPSK và 16QAM |
| `06_ket-qua/hinh/buoc2a_chom-sao-theo-snr.png` | 6 ô: chòm sao QPSK và 16QAM ở 20, 14, 8 dB. SNR càng thấp, mỗi chấm càng loang thành đám mây to |

Giải thích chi tiết: [GIAI-THICH-HINH.md](GIAI-THICH-HINH.md).

---

## 5. Điều kiện đạt bước 2a

| Yêu cầu | Kết quả |
|---|---|
| 24/24 test qua (bước 1 không bị phá) | Đạt |
| BER mô phỏng sát lý thuyết, lệch < 1 dB | Đạt: các chấm nằm trên đường lý thuyết, lệch về SNR dưới 0.3 dB |
| Có đường BER theo SNR cho QPSK và 16QAM | Đạt |

---

## 6. Tự thử để hiểu

**Bài 1 – Sai định nghĩa SNR.** Trong `kenhTruyen.m`, đổi `sigma2 = 10^(-k.snrdB/10);` thành `sigma2 = 288/512 * 10^(-k.snrdB/10);` (SNR tính trên toàn băng 7.68 MHz thay vì trên mỗi sóng mang con).
> **Đáp án:** đường mô phỏng dịch **sang trái khoảng 2.5 dB** so với lý thuyết (= 10·log10(512/288)): hệ thống trông "tốt hơn lý thuyết", điều không thể xảy ra. Test K3 và K5 fail. Bài này cho thấy vì sao phải chốt rõ SNR đo ở đâu. Nhớ sửa trả lại.

**Bài 2 – Bỏ chuẩn hoá công suất QAM.** Trong `qamMod.m` và `qamDemod.m`, đổi `'UnitAveragePower', true` thành `false`.
> **Đáp án:** điểm 16QAM nằm ở ±1, ±3 với công suất trung bình 10, nên SNR thực tế cao hơn SNR đặt khoảng 10 dB. Đường 16QAM mô phỏng nằm xa bên trái đường lý thuyết. Test Q2 của bước 1 bắt lỗi này. Nhớ sửa trả lại.

---

## 7. Lỗi thường gặp

| Thông báo | Nguyên nhân | Cách xử lý |
|---|---|---|
| `Unrecognized function or variable 'kenhTruyen'` | Chưa chạy `startup` | `cd` về gốc project, chạy `startup` |
| `Unrecognized function or variable 'berawgn'` | Thiếu Communications Toolbox | Cài thêm qua Add-Ons |
| Script chạy lâu | SNR cao cần nhiều slot | Bình thường, khoảng 1–2 phút. Giảm `slotToiDa` nếu cần chạy nhanh |
| Đường mô phỏng lệch hẳn đường lý thuyết | Sai định nghĩa SNR hoặc công suất | Chạy `runtests`; xem K3, K5, Q2 |
