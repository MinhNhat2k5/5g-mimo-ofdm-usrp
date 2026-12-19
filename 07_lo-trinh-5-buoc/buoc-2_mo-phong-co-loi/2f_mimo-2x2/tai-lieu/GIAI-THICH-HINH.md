# Giải thích hình bước 2f

Hai hình trong `06_ket-qua/hinh/`, vẽ bằng `chay_buoc2f.m` ngày 05/12/2026.

---

## Hình 1 – `buoc2f_ber-zf-mmse.png`: BER theo SNR, SISO vs MIMO

![](../../../../06_ket-qua/hinh/buoc2f_ber-zf-mmse.png)

**Trục:** ngang là "SNR khi g = 1" (SNR thật thấp hơn 6.0 dB, như 2e); dọc là BER 16QAM (thang log). Mỗi điểm 100 slot qua toàn chuỗi: chuẩn hoá + DAC + TDL-C + trễ + CFO ±14 kHz.

| SNR (dB) | SISO ZF | MIMO ZF | MIMO MMSE |
|---|---|---|---|
| 10 | 3.39e-1 | 3.81e-1 | 3.54e-1 |
| 20 | 1.02e-1 | 1.46e-1 | 1.30e-1 |
| 25 | 4.19e-2 | 6.69e-2 | 5.96e-2 |
| 30 | 1.37e-2 | 2.50e-2 | 2.21e-2 |
| 35 | 6.19e-3 | 6.65e-3 | 5.91e-3 |
| 40 | 1.41e-3 | 2.65e-3 | 2.32e-3 |

**Đọc hình:**
1. **MIMO gần SISO dù chở gấp đôi bit.** Mỗi slot MIMO mang 2 x 3744 ký hiệu, SISO 3744. Cùng tổng công suất, mỗi lớp chỉ được một nửa (−3 dB), lại phải tách khỏi lớp kia; nên BER kém hơn 1.3–1.8 lần ở 20–30 dB (MMSE 1.3–1.6, ZF 1.4–1.8). Đổi lại thông lượng gấp đôi.
2. **MMSE luôn dưới ZF**, khoảng 7–13%. Lợi nhỏ vì kênh TDL-C 2x2 phần lớn ô có H điều kiện tốt; MMSE chỉ khác ZF rõ ở các ô H gần suy biến.
3. **Ở 35 dB ba đường gần chạm nhau**: bit lỗi không ít (SISO ~9 000 trên 1.5 triệu bit) nhưng dồn vào vài slot bị fade sâu, nên 100 kênh vẫn dao động nhiều giữa các điểm; không nên đọc là MIMO bằng SISO ở 35 dB.
4. **Đường không dốc như AWGN:** fade Rayleigh, không mã kênh; mỗi 10 dB BER giảm chừng 3–10 lần.

## Hình 2 – `buoc2f_chom-sao-zf-mmse.png`: chòm sao lớp 1, ZF vs MMSE

![](../../../../06_ket-qua/hinh/buoc2f_chom-sao-zf-mmse.png)

Một slot, TDL-C 2x2, SNR 35 dB (SNR thật 29 dB), vị trí khung biết trước. Mỗi chấm là một ô dữ liệu lớp 1 sau cân bằng.

- **Cả hai thấy rõ 16 cụm**: tách lớp và ước lượng kênh đúng (nếu sai, cụm sẽ xoay hoặc nhoè thành vòng).
- **ZF (trái): nhiều điểm văng xa** (tới ±1.8). Đó là các ô H gần suy biến: H⁻¹ lớn, nhân to nhiễu. BER lớp 1: 8.5e-3.
- **MMSE (phải): gọn hơn**, các điểm xấu bị co về phía 0 thay vì văng ra. BER 7.3e-3.
- Bản đầu vẽ ở 25 dB (SNR thật 19 dB) thì hai bên đều thành đám mây, không thấy cụm; đã đổi sang 35 dB.
