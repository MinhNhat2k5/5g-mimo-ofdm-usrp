# Nguồn gốc mọi thứ trong bước 2d

| Nguồn | Nghĩa |
|---|---|
| **A. Chuẩn / lý thuyết / thiết bị** | Tài liệu chuẩn, công thức lý thuyết, thông số phần cứng |
| **B. Lựa chọn của nhóm** | Nhiều cách làm đúng, nhóm chọn một |
| **C. Tính ra từ A và B** | Hệ quả của phép tính |

Tham số OFDM, SNR, kênh TDL-C, DMRS, preamble giữ nguyên các bước trước.

---

## 1. Vì sao có bước 2d – B

[Kế hoạch của Nhật](../../../../01_tai-lieu/ke-hoach/ke-hoach-cua-nhat.md), bước 2 mục 2d: thêm lệch tần số, kèm ước lượng và bù. Đặt sau đồng bộ thời gian vì ước lượng CFO cần biết preamble ở đâu, và đặt trước giới hạn biên độ (2e), MIMO (2f).

---

## 2. CFO

| Thứ | Giá trị | Nguồn | Giải thích |
|---|---|---|---|
| Sai số dao động N210 | ±2.5 ppm (TCXO) | A | Thông số Ettus N210. Có thể gắn GPSDO để giảm, lab không có |
| CFO một bo ở 2.45 GHz | ±6.1 kHz | C | 2.5e-6 × 2.45e9 |
| CFO hai bo | tới ±12 kHz | C | Hai sai số cộng lại khi khác dấu |
| Tầm phải chịu | **±14 kHz** | B | Phủ trường hợp hai bo, dự phòng 2 kHz. Tính khi dự định dùng 2.45 GHz. Nay chạy 144 MHz với hai bo chung nhịp qua cáp MIMO nên CFO ≈ 0 (không chung nhịp cũng chỉ ±0.36 kHz mỗi bo); giữ ±14 kHz làm dự phòng |
| Mô hình | rx·exp(j2πf·n/fs), sau trễ, trước nhiễu | A | CFO sinh ở bộ trộn của máy thu |
| CFO không đổi trong khung | | B | Dao động trôi chậm (giây), một khung chỉ ~1 ms. Nhiễu pha nhanh chưa mô phỏng |

---

## 3. Schmidl-Cox

| Thứ | Giá trị | Nguồn | Giải thích |
|---|---|---|---|
| Phương pháp | Tương quan giữa hai nửa giống nhau | A | Schmidl, Cox, "Robust frequency and timing synchronization for OFDM", IEEE Trans. Commun. 1997 |
| Độ trễ giữa hai nửa L | **256** | C | Bằng độ dài z của preamble 2c |
| Tầm đo | ±fs/(2L) = **±15 kHz** | C | `angle` chỉ cho (−π, π]. Bằng đúng khoảng cách sóng mang con, đủ cho ±14 kHz |
| Chuẩn hoá | **E1·E2** (bài báo dùng E2²) | B | E1·E2 cho M ≤ 1 (Cauchy-Schwarz); E2² làm đỉnh lệch ở mép (đo: sai 8 Hz không nhiễu) |
| Vị trí chính xác | `dongBo` sau khi bù CFO | B | Đỉnh M rộng, không đủ chính xác; tương quan với preamble đã biết thì nhọn |
| Giới hạn Cramér-Rao | σ = fs/(2πL)/√(L·SNR mẫu) | A | Cho ước lượng tần số từ tích của hai cửa sổ L mẫu (Schmidl-Cox 1997). 126 Hz ở 10 dB, 40 Hz ở 20 dB |
| SNR mỗi mẫu | 0.5625 / 10^(−SNR/10) | C | Công suất preamble 0.5625 (2c), nhiễu mỗi mẫu σ² (2a) |

---

## 4. Bù pha theo symbol

| Thứ | Giá trị | Nguồn | Giải thích |
|---|---|---|---|
| Cần không | Có | C | CFO dư 200 Hz (TDL-C 10 dB) trôi ~1 rad ở symbol 14 > π/4 |
| Cách đo | Quyết định cứng, cộng x·conj(x̂) mọi ô trong symbol | B | Không cần ô tham chiếu thêm. Chuẩn NR dùng PT-RS (TS 38.211 mục 7.4.1.2); chưa làm vì phải sửa lưới tài nguyên |
| Mô hình | Pha tuyến tính, 0 ở symbol DMRS | C | CFO dư không đổi → pha tăng đều theo thời gian; LS bù đúng pha ở symbol DMRS |
| Tầm chịu (test CP1) | ±0.2 rad/symbol ≈ ±450 Hz dư | C | 0.2 / (2π × 71.4 µs) = 446 Hz; khoảng 2 lần sai số RMS đo được ở 10 dB qua TDL-C (197 Hz); lần xấu nhất (870 Hz) vượt tầm này |
| Giới hạn quyết định cứng 16QAM | 0.295 rad | C | Điểm (3,3)/√10, bán kính 3√2: hoành độ 3√2·cos(45° + θ) phải ≥ 2 → θ ≤ 16.9° |

---

## 5. Ngưỡng test – B (Nhật chốt ngày 05/12/2026)

| Test | Ngưỡng | Vì sao |
|---|---|---|
| F1 | < 1 Hz | Không nhiễu, chỉ còn sai số làm tròn |
| F2 | mỗi lần < 500 Hz, RMS < 200 Hz | ≈ 4σ và 1.6σ của Cramér-Rao 126 Hz |
| F3 | < 1 kHz | Ban đầu 500 Hz; đo qua TDL-C lớn nhất 922 Hz nên nới |
| CP1 | dốc ±0.2 rad/symbol | Xem mục 4 |
| E2 | ≤ 1.5 × không CFO | Dung sai thống kê và phần còn lại sau bù pha |

---

## 6. Các con số của script – B

| Thứ | Giá trị | Vì sao |
|---|---|---|
| Hình 1 | CFO 12 kHz, AWGN 10 dB, trễ 1000 | 12 kHz nằm trong vùng `dongBo` của 2c hỏng (> 7.5 kHz), gần trường hợp hai bo |
| Hình 2 | 300 lần, 0..30 dB bước 5 | Đủ để RMS ổn định ±10% |
| Hình 3 | 200 slot, 0..30 dB bước 6, 3 cách | Như 2c; 3 cách cùng seed |
| Seed | `rng(5)` script; `rng(41..47)` test | Lặp lại được |
