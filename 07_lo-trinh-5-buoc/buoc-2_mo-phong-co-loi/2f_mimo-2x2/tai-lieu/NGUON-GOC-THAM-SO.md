# Nguồn gốc tham số bước 2f

Mỗi con số trong code và test của 2f: lấy từ đâu, đo thế nào.

| Tham số | Giá trị | Nguồn |
|---|---|---|
| Số lớp, số anten | 2 lớp, 2x2, không tiền mã hoá | Kế hoạch đề tài (MIMO 2x2); Nhật chốt 05/12/2026: hai luồng độc lập (ghép kênh không gian) |
| Cổng DMRS | 1000, 1001, nhóm CDM 0 | TS 38.211 mục 7.4.1.1.2, bảng 7.4.1.1.2-1: 2 lớp đầu dùng nhóm CDM 0 |
| OCC tần số | w = [+1, −1] cho cổng 1001 | Như trên, cột w_f(k′); 5G Toolbox `nrPDSCHDMRS` sinh sẵn, test D5 kiểm |
| Ước lượng 2x2 | Trung bình cặp ô liền kề, giả sử kênh phẳng | Nhật chốt 05/12/2026 (cách đơn giản nhất, khớp LS của 2b) |
| Bỏ dốc pha `luiFFT` trước khi ghép cặp | exp(+j2π·k·luiFFT/Nfft) | Đo khi làm 2f: không bỏ sai số 1.14%, có bỏ 0.017% (200 kênh TDL-C). Ghi ở testplan, mục "Thay đổi" |
| Chia công suất | 1/√2 mỗi anten | Kế hoạch: tổng công suất phát như SISO, để so công bằng |
| Preamble | Chỉ anten 1 | Nhật chốt 05/12/2026; `dongBoCFO` không sửa |
| `p.gPhat` | 0.5 (như 2e) | Đo 5000 khung 16QAM 2 anten: đỉnh I/Q lớn nhất 2.12, trung bình 1.59; g = 0.5 cắt 8/5000 khung (~0.0000% mẫu), 0.6: 1037 khung, 0.7: 4855 khung (0.012% mẫu). Nhật chọn giữ 0.5 để một g cho cả SISO và MIMO |
| σ² của MMSE | 10^(−SNR/10) | Mô phỏng biết; cùng công thức nhiễu của `kenhTruyen` (2a) |

## Ngưỡng test

| Test | Ngưỡng | Vì sao |
|---|---|---|
| M3 | Công suất ±2% | 200 khung ngẫu nhiên; sai lệch thống kê nhỏ hơn nhiều |
| M5 | Sai số ước lượng < 0.2% | Đo 200 kênh TDL-C: trung bình 0.017%, lớn nhất 0.08%. 0.2% = −27 dB, nhỏ hơn nhiễu ở mọi SNR dự án dùng. Ngưỡng ban đầu 1% đặt chưa đo |
| M7 | MSE(MMSE) < MSE(ZF) | Lý thuyết: MMSE cực tiểu MSE |
| E2 | BER MIMO ∈ [0.8, 1.25] × BER SISO ở SNR − 3.01 dB | Kênh đơn vị, H = I/√2: ZF chia √2 làm nhiễu mỗi lớp gấp đôi ⇔ mất 10·log10(2) = 3.01 dB. Biên ±20–25% cho dao động thống kê 100 slot |
| E3 | BER(MMSE) ≤ BER(ZF) | Cùng seed, 100 slot, 15 dB |
| SNR hình 2 | 35 dB | Ở 25 dB không thấy cụm (xem GIAI-THICH-HINH) |
