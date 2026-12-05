# Testplan bước 2f – MIMO 2x2 (ghép kênh không gian), ZF và MMSE

## Yêu cầu (Nhật chốt ngày 05/12/2026)

- **Hai lớp độc lập (ghép kênh không gian):** lớp 1 phát ở anten 1, lớp 2 ở anten 2 (không tiền mã hoá). Bit chia theo thứ tự: nData ký hiệu đầu cho lớp 1, nData sau cho lớp 2 (đúng thứ tự cột của `p.idxData`).
- **DMRS 2 cổng 1000/1001** (`themDMRS(p, 2)`): cùng nhóm CDM 0, cùng vị trí ô (symbol 3, sóng mang con lẻ khi đếm từ 1). Phân biệt bằng OCC tần số theo TS 38.211 bảng 7.4.1.1.2-1: cổng 1001 = cổng 1000 × w, w = [+1, −1] lặp lại theo từng cặp ô DMRS liền kề (k′ = 0, 1).
- **Khung phát:** `tx = taoKhung(grid, p)` trả [nMau x nLop]. Preamble **chỉ ở anten 1** (anten khác phát 0 lúc đó). Phần slot: mỗi anten `ofdmMod` lưới của lớp mình rồi nhân 1/√nLop, để tổng công suất phát bằng SISO. Với nLop = 1, `taoKhung` = [preamble; ofdmMod] như các bước trước.
- **Biên độ DAC:** giữ `p.gPhat = 0.5` cho cả MIMO (đo 5000 khung 16QAM 2 anten: đỉnh I/Q lớn nhất 2.12, trung bình 1.59; g = 0.5 cắt 8/5000 khung, ~0.0000% mẫu; mất 6.0 dB). Một giá trị cho SISO và MIMO để so BER công bằng.
- **Kênh:** `kenhTruyen` nhận tx nhiều cột; TDL 2x2 (`nTx` = số cột, `nRx` mặc định = `nTx`). Không bật TDL thì kênh là ma trận đơn vị (anten i tới thẳng anten thu i).
- **Đồng bộ:** `dongBoCFO` giữ nguyên, cộng năng lượng các anten thu.
- **OFDM thu:** `ofdmDemod(rx, p)` với rx [nMau x nRx] trả lưới [nSC x nSym x nRx].
- **Ước lượng kênh 2x2:** `H = uocLuongKenh(Y, p)` trả [nSC x nSym x nRx x nLop]. Mỗi anten thu, mỗi cặp ô DMRS liền kề (a, b): z = Y / DMRS cổng 1000, nhân exp(+j2π·f·luiFFT/Nfft) để bỏ dốc pha do lùi FFT; giả sử kênh phẳng trên cặp ô, h₁ = (z_a + z_b)/2, h₂ = (z_a − z_b)/2 (vì w = [+1, −1]). Gán cho tần số giữa cặp ô, nội suy tuyến tính theo tần số (ngoại suy ở mép), giữ nguyên theo thời gian. SISO (nLop = 1) giữ cách 2b.
- **Cân bằng:** `x = canBang(Y, H, p, kieu, sigma2)` trả [nData x nLop]. Mỗi ô: y = H·x + n.
  - ZF: x̂ = H⁻¹·y.
  - MMSE: x̂ = (Hᴴ·H + σ²·I)⁻¹·Hᴴ·y, σ² = phương sai nhiễu mỗi ô (mô phỏng biết σ² = 10^(−SNR/10)). σ² = 0 thì MMSE = ZF.
  - SISO gọi kiểu cũ `canBang(Y, H, p, 'ZF')` vẫn chạy như 2b.
- **Bù pha CPE:** `buPhaCPE(x, p)` nhận x [nData x nLop]; các lớp cùng chịu một CFO nên đo góc chung trên mọi lớp của symbol.

## Bảng test

| ID | File | Kiểm tra | Căn cứ |
|---|---|---|---|
| D5 | `test_mimo.m` | `themDMRS(p, 2)`: idxDMRS, symDMRS 144x2; hai cột cùng vị trí (cột 2 = cột 1 + nSC·nSym); chỉ symbol 3; symDMRS(:,2) = symDMRS(:,1)·w, w = [+1, −1, +1, −1, ...]; nData = 3744 | TS 38.211 7.4.1.1 |
| M1 | | `ofdmMod` lưới 3D → [7680 x 2], cột i = `ofdmMod` lưới lớp i; `ofdmDemod` 2 cột trả lại đúng lưới 3D (khứ hồi, sai số < 1e-10) | OFDM từng anten |
| M2 | | `taoKhung`, nLop = 2: kích thước [548+7680 x 2]; 548 mẫu đầu: anten 1 = preamble, anten 2 = 0; phần slot = `ofdmMod`/√2; nLop = 1: bằng [preamble; ofdmMod] | Preamble 1 anten; chia công suất |
| M3 | | Công suất trung bình phần slot cộng 2 anten (200 khung) bằng SISO trong ±2% | Tổng công suất như SISO |
| M4 | | Kênh phẳng 2x2 bất kỳ (ma trận ngẫu nhiên, giống mọi ô), không nhiễu: `uocLuongKenh` trả đúng H trên mọi ô (sai số < 1e-10) | Tách OCC |
| M5 | | TDL-C 100 ns 2x2, không nhiễu: sai số chuẩn hoá ∑|Ĥ − H|² / ∑|H|² < 0.2% so với đáp ứng thật trên các ô dữ liệu | Giả thiết phẳng trên 2 ô đủ đúng |
| M6 | | ZF 2x2: H ngẫu nhiên khác nhau từng ô, không nhiễu → x̂ = x (sai số < 1e-10). MMSE với σ² = 0 cũng vậy | Định nghĩa ZF |
| M7 | | H Rayleigh ngẫu nhiên từng ô, SNR 0 dB, 3744 ô x 20 lần: MSE(MMSE) < MSE(ZF) | MMSE cực tiểu MSE |
| M8 | | `buPhaCPE` 2 lớp, cả hai xoay 0.2 rad/symbol tính từ symbol DMRS: trả lại đúng ký hiệu (sai số < 1e-10) | Bù pha chung |
| E1 | `test_chuoi_buoc2f.m` | Toàn chuỗi 2x2 (taoKhung + chuanHoaPhat + DAC + TDL-C 2x2 + trễ + CFO ±14 kHz), không nhiễu, QPSK, 20 slot: BER = 0 với cả ZF và MMSE | Thêm 2f không phá chuỗi |
| E2 | | Không TDL (kênh đơn vị), AWGN, QPSK, 100 slot, vị trí khung biết trước: BER MIMO ZF ở SNR s nằm trong [0.8, 1.25] × BER SISO ở SNR s − 3.01 dB | Chia 1/√2 ⇔ mỗi lớp mất 3 dB |
| E3 | | TDL-C 2x2, SNR 15 dB, QPSK, 100 slot, cùng seed: BER(MMSE) ≤ BER(ZF) | MMSE không khuếch đại nhiễu khi H gần suy biến |
| — | mọi test cũ | 63 test của bước 1–2e vẫn qua | SISO không đổi |

## Thay đổi

- 05/12/2026: M1 fail vì `themDMRS` đặt `luiFFT = 8` (lùi FFT quay pha nên khứ hồi không khớp). Sửa test: M1 chạy với `p.luiFFT = 0`, như O1 của bước 1.
- 05/12/2026: M5 fail (1.19% > 1%, ngưỡng đặt chưa đo). Đo 200 kênh TDL-C: MIMO 1.14% so với SISO 0.003%. Nguyên nhân: lùi FFT 8 mẫu làm H quay ~0.2 rad trên cặp ô, phá giả thiết phẳng. Sửa yêu cầu ước lượng: **bỏ dốc pha đã biết exp(−j2π·f·luiFFT/Nfft) trước khi lấy trung bình cặp, trả lại sau nội suy**. Đo lại: trung bình 0.017%, lớn nhất 0.08% (gấp 5.7 lần SISO, do kênh tự biến thiên trên 2 sóng mang con). Ngưỡng M5 đổi thành < 0.2% (−27 dB). Nhật cho tự làm trong lúc vắng.
- 05/12/2026: hệ quả của thay đổi trên, M4 dựng Y phẳng bằng tay (không qua `ofdmDemod`, không có dốc pha) nên phải chạy với `p.luiFFT = 0` cho nhất quán.
