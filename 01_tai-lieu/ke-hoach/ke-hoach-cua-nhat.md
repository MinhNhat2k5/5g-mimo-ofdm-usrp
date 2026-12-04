# Kế hoạch của Nhật: 5 bước từ mô phỏng đến bo thật

Bổ sung cho [ke-hoach-2-tuan.md](ke-hoach-2-tuan.md) (bản đó giữ nguyên).
Thời gian: 04/12/2026 – 16/12/2026. Phần cứng: 1 bo USRP N210 (chưa có, bước 4–5 chờ bo).

## Ý chính

Máy phát (`02_mo-phong/may-phat/`) và máy thu (`02_mo-phong/may-thu/`) **viết một lần**, dùng cho cả 5 bước.
Mỗi bước chỉ thay khối ở giữa và thêm **một** yếu tố thực tế, nên lỗi mới luôn nằm ở phần vừa thêm.

```
máy phát ──IQ──> [ khối ở giữa ] ──IQ──> máy thu
                 B1: nối thẳng
                 B2: hàm kênh có lỗi giống bo
                 B3: ZMQ (2 chương trình riêng)
                 B4: USRP + cáp + suy hao 30 dB
                 B5: USRP + anten
```

Code chạy từng bước nằm ở `07_lo-trinh-5-buoc/buoc-N_.../`.

## Các bước

### Bước 1 – Mô phỏng thuần, kênh lý tưởng (04/12 – 05/12)
- Viết `nrParams.m`, QAM, OFDM (IFFT + CP), giải OFDM, giải QAM. SISO trước.
- Test trước: điều chế → giải điều chế không qua kênh phải ra đúng bit.
- **Đạt khi:** BER = 0.

### Bước 2 – Mô phỏng có lỗi giống bo thật (06/12 – 09/12)
Thêm lần lượt, mỗi lỗi một ngày-nửa ngày, mỗi lỗi kèm khối sửa ở máy thu:

| Thứ tự | Lỗi thêm vào kênh | Khối sửa ở máy thu |
|---|---|---|
| 2a | Nhiễu AWGN theo SNR | (không cần) – vẽ BER theo SNR, so lý thuyết |
| 2b | Đa đường (Rayleigh/TDL) | Ước lượng kênh bằng DMRS + cân bằng |
| 2c | Khung bắt đầu ở vị trí ngẫu nhiên | Đồng bộ bằng preamble |
| 2d | CFO (vài kHz) | Ước lượng + bù CFO |
| 2e | Giới hạn biên độ ±1 (DAC của bo) | Chuẩn hoá công suất ở máy phát |
| 2f | Mở rộng 2x2 MIMO | DMRS 2 port, ZF/MMSE |

- **Đạt khi:** BER theo SNR sát lý thuyết; chòm sao gọn khi bật đủ 2a–2e.
- Bước lâu nhất. Xong bước này thì bo thật chủ yếu là chỉnh thông số.

### Bước 3 – Mô phỏng qua ZMQ, "bo ảo" (10/12 – 11/12)
- Tách thành 2 chương trình MATLAB: `phat_zmq.m` gửi IQ, `thu_zmq.m` nhận IQ, qua ZeroMQ (gọi `pyzmq` từ MATLAB bằng `py.zmq`).
- Máy phát gửi khung lặp liên tục, chia gói; máy thu nhận dòng mẫu, tự tìm khung.
- Cần: Python + `pip install pyzmq`, MATLAB nhận Python (`pyenv`).
- **Đạt khi:** máy thu giải đúng khung trong dòng mẫu liên tục, kể cả khi bật máy thu sau máy phát.
- Thiếu thời gian: bỏ bước này, đi thẳng bước 4.

### Bước 4 – Bo thật, loopback cáp (12/12 – 13/12, khi có bo)
- Nối `TX/RX` → attenuator 30 dB → `RX2`. **Không nối thẳng khi chưa có suy hao.**
- Thứ tự: `findsdru` thấy bo → phát sine, xem phổ → phát 1 khung OFDM, lưu IQ vào `05_du-lieu/iq-tho/` → giải offline bằng máy thu bước 2.
- **Đạt khi:** chòm sao QPSK rõ, EVM < 15%.

### Bước 5 – Bo thật, qua anten + đối chiếu (14/12 – 15/12)
- Thay cáp bằng 2 anten (cách ≥ 1 m). Thử 16QAM. MIMO "ảo": đo 4 kênh h11, h12, h21, h22 rồi ghép H 2x2.
- **Đối chiếu:** đặt SNR ở bước 2 bằng SNR đo được trên bo, so BER/EVM, so chòm sao. Đây là kết quả chính của báo cáo.
- **Đạt khi:** có bảng so sánh mô phỏng vs thực tế + hình trong `06_ket-qua/hinh/`.

### 16/12 – Dự phòng, báo cáo, tổng duyệt demo

## Nếu chưa có bo đến 12/12
Làm kỹ bước 2–3, thêm lỗi giả lập phần cứng (DC offset, lệch IQ) vào kênh; bước 4–5 làm ngay khi có bo.
