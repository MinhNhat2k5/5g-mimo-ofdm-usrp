# Testplan bước 1 – Mô phỏng thuần (SISO, kênh lý tưởng)

Viết từ yêu cầu (chuẩn 5G NR, μ = 0) trước khi có code. Chạy: `runtests('04_kiem-thu')`.

| ID | File test | Yêu cầu kiểm tra | Căn cứ |
|---|---|---|---|
| P1 | `test_nrParams.m` | `scs = 15 kHz`, `Nfft = 512`, `fs = 7.68 MHz` | Numerology μ = 0 |
| P2 | | `nSC = 288` (24 PRB × 12) và `nSC < Nfft` | 1 PRB = 12 sóng mang con |
| P3 | | `cpLen` có 14 phần tử; symbol 0 và 7 dài 40, còn lại 36 | Normal CP: 160/144 ở Nfft 2048, chia 4 |
| P4 | | 1 slot = 7680 mẫu = đúng 1 ms | Slot μ = 0 dài 1 ms |
| P5 | | `scIdx` có 288 chỉ số khác nhau, không chứa ô DC (chỉ số 1) | Bỏ trống DC để tránh rò sóng mang trên bo |
| Q1 | `test_qam.m` | QPSK và 16QAM: `qamDemod(qamMod(bits))` trả đúng `bits` | Điều chế/giải điều chế là cặp ngược |
| Q2 | | Công suất trung bình chòm sao = 1 | Chuẩn hoá để SNR ở bước 2 có nghĩa |
| Q3 | | QPSK có đúng 4 điểm, 16QAM có đúng 16 điểm | Định nghĩa M-QAM |
| O1 | `test_ofdm.m` | `ofdmDemod(ofdmMod(grid))` trả đúng `grid` (sai số < 1e-10) | OFDM là cặp IFFT/FFT ngược |
| O2 | | Độ dài tín hiệu 1 slot = 7680 mẫu | P4 |
| O3 | | CP của mỗi symbol bằng đúng đoạn cuối của symbol đó | Định nghĩa cyclic prefix |
| O4 | | Công suất mỗi sóng mang con giữ nguyên qua OFDM (Parseval) | FFT chuẩn hoá unitary |
| O5 | | Phổ tín hiệu: ô DC và các ô ngoài 288 sóng mang con bằng 0 | Đúng vị trí ánh xạ |
| L1 | `test_luoi.m` | `layLuoi(taoLuoi(sym))` trả đúng `sym`; lưới kích thước 288 × 14 | Xếp lưới là cặp ngược |
| L2 | | Số ký hiệu sai thì báo lỗi | Kiểm tra đầu vào |
| E1 | `test_chuoi_buoc1.m` | Toàn chuỗi, kênh `rx = tx`: BER = 0 với QPSK và 16QAM | Mục tiêu bước 1 |
