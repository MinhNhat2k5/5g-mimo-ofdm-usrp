# Testplan bước 2a – Kênh AWGN

Viết từ yêu cầu trước khi có code. Chạy: `runtests('04_kiem-thu')` (chạy cả test bước 1).

## Yêu cầu

- Hàm kênh `kenhTruyen(tx, k)` thay cho `rx = tx`. Vào/ra là vector mẫu IQ cùng kích thước, để sau này thay được bằng bo USRP.
- Mỗi loại lỗi có **công tắc** trong struct `k`. Bước 2a chỉ có `k.snrdB`; không có trường này hoặc bằng `Inf` thì không cộng nhiễu.
- **Định nghĩa SNR:** SNR = Es/N0 **trên mỗi sóng mang con dữ liệu**, tức công suất một điểm QAM (= 1) chia công suất nhiễu trên một ô FFT. Chọn định nghĩa này để so trực tiếp với công thức BER lý thuyết.
  - Hệ quả: nhiễu phức trên mỗi mẫu thời gian có phương sai σ² = 10^(−SNR/10), vì FFT chuẩn hoá unitary giữ nguyên công suất nhiễu mỗi ô.
- BER mô phỏng phải sát BER lý thuyết của QPSK/16QAM mã Gray trên kênh AWGN.

## Bảng test

| ID | File test | Kiểm tra | Căn cứ |
|---|---|---|---|
| K1 | `test_kenh.m` | `k` không có `snrdB`, hoặc `snrdB = Inf`: `rx` bằng đúng `tx` | Công tắc tắt thì kênh lý tưởng như bước 1 |
| K2 | | `rx` cùng kích thước với `tx` | Vào/ra thay được bằng bo |
| K3 | | Phương sai nhiễu `rx − tx` ≈ 10^(−SNR/10), lệch ≤ 5%, ở SNR 0, 10, 20 dB | Định nghĩa SNR ở trên |
| K4 | | Nhiễu phức tròn: phần thực và phần ảo mỗi phần mang một nửa công suất (lệch ≤ 5%), trung bình ≈ 0 | AWGN phức chuẩn |
| K5 | | Sau `ofdmDemod`, SNR đo trên các ô dữ liệu ≈ SNR đặt, lệch ≤ 0.3 dB | Kiểm định nghĩa SNR theo sóng mang con, đúng với FFT 512 và 288 ô dữ liệu |
| A1 | `test_chuoi_buoc2a.m` | QPSK, SNR = 6 dB: BER mô phỏng / BER lý thuyết trong [0.85, 1.15] | Công thức BER Gray trên AWGN (`berawgn`) |
| A2 | | 16QAM, SNR = 14 dB: tỉ số trong [0.8, 1.2] | Như trên |
| A3 | | SNR = Inf: BER = 0 (bước 1 vẫn đúng khi đi qua `kenhTruyen`) | Không phá bước 1 |

Dung sai A1, A2 rộng hơn K vì BER mô phỏng có sai số thống kê. Số bit được chọn để có trên 1000 bit lỗi, sai số thống kê khoảng 3%.
