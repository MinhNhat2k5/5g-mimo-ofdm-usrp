# Testplan bước 2e – Giới hạn biên độ DAC ±1, chuẩn hoá ở máy phát

## Yêu cầu (Nhật chốt ngày 05/12/2026)

- **Giới hạn DAC trong kênh:** `k.catDAC = true` chặn **riêng** phần thực và phần ảo của tín hiệu phát trong [−1, 1], giống DAC và thư viện UHD của bo N210 (mẫu float ngoài ±1 bị bão hoà). Áp **đầu tiên** trong kênh, trước đa đường (DAC nằm ở máy phát). Mẫu trong ±1 giữ nguyên.
- **Chuẩn hoá ở máy phát:** `tx = chuanHoaPhat(tx, p)` nhân cả khung với **hệ số cố định** `p.gPhat`. Cố định (không chia theo đỉnh từng khung) để công suất phát không đổi giữa các khung, giống bo thật đặt gain một lần.
- **Chọn `p.gPhat = 0.5`:** đo 5000 khung 16QAM, đỉnh |I|, |Q| lớn nhất là 3.20 (trung bình 2.16). Với g = 0.5 khoảng 0.03% mẫu bị cắt (méo nhỏ, EVM ≈ 0.5% khi không nhiễu), mất 6.0 dB SNR. Không chọn g = 0.30 (không bao giờ cắt) vì mất 10.5 dB, và qua TDL-C BER kém hơn 6–10 lần so với co ít.
- **SNR tính theo công suất thật:** nhiễu ở máy thu giữ nguyên σ² = 10^(−SNR/10) như 2a; co tín hiệu đi g thì SNR thực giảm 20·log10(g) (≈ −6.0 dB với g = 0.5). Máy thu không cần sửa: LS coi g là một phần của kênh H.
- **Cái giá phải thấy:** không co (g = 1) thì khoảng 10% mẫu bị cắt, EVM ≈ 10%; co 0.5 thì cắt rất hiếm (~0.03% mẫu), mất 6.0 dB SNR.

## Bảng test

| ID | File | Kiểm tra | Căn cứ |
|---|---|---|---|
| A1 | `test_kenh.m` (thêm) | `k.catDAC = true`, không lỗi khác: mẫu trong ±1 giữ nguyên; phần thực, phần ảo vượt ±1 bị chặn riêng ở ±1 (ví dụ 1.5 − 0.3j → 1 − 0.3j; −2 + 3j → −1 + 1j) | Mô hình DAC |
| A2 | | `k.catDAC` là bước đầu tiên: với đa đường, rx = kênh(cắt(tx)), không phải cắt(kênh(tx)) | DAC ở máy phát |
| N1 | `test_dac.m` | `p.gPhat` = 0.5; `chuanHoaPhat(tx, p)` = 0.5·tx | Thiết kế |
| N2 | | 200 khung 16QAM ngẫu nhiên sau `chuanHoaPhat`: tỉ lệ mẫu có |I| hoặc |Q| > 1 dưới 0.1% | Cắt hiếm khi đã chuẩn hoá |
| N3 | | 50 khung 16QAM không chuẩn hoá qua `catDAC` (không kênh, không nhiễu): EVM sau LS ≥ 5%. Có chuẩn hoá: EVM < 1% | Cắt gây méo thật, chuẩn hoá tránh được |
| E1 | `test_chuoi_buoc2e.m` | Toàn chuỗi (chuẩn hoá + DAC + TDL + trễ + CFO), không nhiễu, QPSK, 20 slot: BER = 0 | Thêm 2e không phá chuỗi |
| E2 | | AWGN, QPSK, 100 slot, cùng seed: BER(chuẩn hoá + DAC, SNR 15 dB) ≤ 1.1 × BER(không chuẩn hoá, không DAC, SNR 15 + 20·log10(0.5) dB) | Co g ⇔ mất 20·log10(g) dB SNR, cộng méo nhỏ do cắt hiếm |

## Thay đổi

- 05/12/2026: g ban đầu 0.35, chọn từ 500 khung (đỉnh 2.83). Test N2 fail: trong 200 khung với seed 51 có đỉnh 3.20. Đo 5000 khung: g = 0.35 cắt 6 khung, 0.33 cắt 2, 0.30 cắt 0. Nhật chốt g = 0.30.
- 05/12/2026: hình BER theo g (qua TDL-C) cho thấy g = 0.30 kém BER tốt nhất 6–10 lần. Nhật đổi g = 0.5. N2 đổi từ "không mẫu nào vượt ±1" thành "dưới 0.1% mẫu"; E2 đổi từ "bằng tuyệt đối" thành "≤ 1.1 lần" và SNR 20 → 15 dB (với g = 0.5, SNR thật 14 dB gần như không có lỗi bit để so).
