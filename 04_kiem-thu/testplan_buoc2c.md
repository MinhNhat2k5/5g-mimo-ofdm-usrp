# Testplan bước 2c – Lệch thời gian, preamble, đồng bộ

## Yêu cầu

- **Lệch thời gian trong kênh:** `k.treMau = d` (số nguyên ≥ 0) chèn d mẫu 0 trước tín hiệu, giống máy thu bật trước khi khung tới. Nhiễu cộng lên cả các mẫu 0 đó.
- **Preamble:** chuỗi Zadoff-Chu độ dài L = 256, gốc u = 25, lặp hai lần, có CP 36 mẫu ở đầu: tổng 548 mẫu, đặt trước slot. Biên độ không đổi 0.75, để công suất bằng công suất trung bình mỗi mẫu của slot OFDM (288/512 = 0.5625). Lặp hai lần để bước 2d dùng lại cho ước lượng CFO.
- **Đồng bộ:** tương quan chéo tín hiệu thu với 512 mẫu [z; z] đã biết; đỉnh lớn nhất cho vị trí khung. Trả về chỉ số mẫu đầu tiên của slot trong `rx`.
- **Độ chính xác:** không đa đường thì đúng tuyệt đối, kể cả ở SNR 0 dB (độ lợi tương quan 512 lần ≈ 27 dB). Có đa đường thì sai lệch nằm trong −8..7 mẫu (đỉnh rơi vào tia mạnh nhất; mọi tia trong 0..6.6 mẫu; bộ lọc nội suy của kênh có thể kéo đỉnh lên trước tia đầu 1–2 mẫu). Lệch dương tới 7 nhỏ hơn mức lùi cửa sổ FFT 8 mẫu; lệch âm tới −8 thì cửa sổ lùi tối đa 16 mẫu, vẫn trong CP 36. Cả hai không gây ISI. (Ban đầu ghi 0..7; chạy 1000 lần thấy −1, −2 nên Nhật chốt đổi thành −8..7.)
- **Giới hạn đã biết:** ở SNR 0 dB qua TDL-C, khoảng 1/1000 lần bắt nhầm đỉnh khi kênh fade sâu toàn băng. Không có test cho trường hợp này; tài liệu báo tỉ lệ bắt nhầm theo SNR.

## Bảng test

| ID | File | Kiểm tra | Căn cứ |
|---|---|---|---|
| P1 | `test_dongbo.m` | Preamble dài 548; biên độ mọi mẫu = 0.75; hai nửa 256 giống nhau; 36 mẫu đầu = 36 mẫu cuối | Thiết kế preamble |
| P2 | | Tự tương quan vòng của z bằng 0 ở mọi độ trễ ≠ 0 (≤ 1e-9 so với đỉnh) | Tính chất Zadoff-Chu |
| R1 | `test_kenh.m` (thêm) | `k.treMau = d`: `rx` dài thêm d; d mẫu đầu = 0; phần sau = `tx` | Mô hình trễ |
| S1 | `test_dongbo.m` | Không nhiễu, không đa đường, d ngẫu nhiên 0..2000: vị trí tìm được = d + 549, cả 20 lần | Đồng bộ đúng tuyệt đối |
| S2 | | AWGN 0 dB, không đa đường: đúng tuyệt đối cả 50 lần | Độ lợi tương quan ≈ 27 dB |
| S3 | | TDL-C + AWGN 10 dB: sai lệch trong −8..7 mẫu, cả 100 lần | Đỉnh tại tia mạnh nhất |
| K1 | `test_dongbo.m` | `catKhung` khi bản ghi hết trước khi đủ 1 slot: vẫn trả 7680 mẫu, phần có thật giữ nguyên, phần thiếu đệm 0 | Đồng bộ bắt nhầm (muộn hơn lùi FFT) không được làm dừng chương trình |
| E1 | `test_chuoi_buoc2c.m` | TDL + trễ ngẫu nhiên, không nhiễu, QPSK: BER = 0 | Đồng bộ + ước lượng kênh đủ chính xác |
| E2 | | TDL + trễ + SNR 20 dB, QPSK, cùng chuỗi ngẫu nhiên: BER khi tự đồng bộ ≤ 1.05 × BER khi biết vị trí thật | Đồng bộ không làm tệ thêm |
