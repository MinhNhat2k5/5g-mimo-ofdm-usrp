# Kế hoạch của Nhật: 5 bước từ mô phỏng đến bo thật

Cập nhật 12/12/2026 theo hướng hai bo, MIMO 2x2 thật. **Không đặt hạn theo ngày:** xong bước trước mới sang bước sau.
Bổ sung cho [kế hoạch chung](ke-hoach-2-tuan.md). Phần cứng: hai bo N210 card Basic TX/RX, cáp MIMO, bốn anten VERT400.

## Ý chính

Máy phát (`02_mo-phong/may-phat/`) và máy thu (`02_mo-phong/may-thu/`) **viết một lần**, dùng cho cả 5 bước.
Mỗi bước chỉ thay khối ở giữa và thêm **một** yếu tố thực tế, nên lỗi mới luôn nằm ở phần vừa thêm.

```
máy phát ──IQ──> [ khối ở giữa ] ──IQ──> máy thu
                 B1: nối thẳng
                 B2: hàm kênh có lỗi giống bo
                 B3: ZMQ (2 chương trình riêng)
                 B4: hai bo N210, kiểm từng bo qua cáp + suy hao 30 dB
                 B5: hai bo N210 + 4 anten, MIMO 2x2 thật
```

Code chạy từng bước nằm ở `07_lo-trinh-5-buoc/buoc-N_.../`.

## Các bước

### Bước 1 – Mô phỏng thuần, kênh lý tưởng – **xong**
- Viết `nrParams.m`, QAM, OFDM (IFFT + CP), giải OFDM, giải QAM. SISO trước.
- Test trước: điều chế → giải điều chế không qua kênh phải ra đúng bit.
- **Đạt khi:** BER = 0.

### Bước 2 – Mô phỏng có lỗi giống bo thật – **xong**
Thêm lần lượt từng lỗi, mỗi lỗi kèm khối sửa ở máy thu:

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

### Bước 3 – Mô phỏng qua ZMQ, "bo ảo" – **xong**
- Tách thành 2 chương trình MATLAB: `phat_zmq.m` gửi IQ, `thu_zmq.m` nhận IQ, qua ZeroMQ (gọi `pyzmq` từ MATLAB bằng `py.zmq`).
- Máy phát gửi khung lặp liên tục, chia gói; máy thu nhận dòng mẫu, tự tìm khung.
- Cần: Python + `pip install pyzmq`, MATLAB nhận Python (`pyenv`).
- **Đạt khi:** máy thu giải đúng khung trong dòng mẫu liên tục, kể cả khi bật máy thu sau máy phát.

### Bước 4 – Phần mềm hai bo và kiểm từng bo bằng cáp – **đang làm**

| Việc | Đạt khi | Trạng thái |
|---|---|---|
| Máy phát 2 luồng, máy thu 2 luồng, khảo sát SNR | Test qua | Xong, 126/126 test MATLAB |
| Script `phat_thu_mimo.py` | Test qua, kể cả 3 test cần GNU Radio thật | 9 test kiểm lệnh qua; **3 test chưa chạy**, cần Ubuntu |
| Chạy thử bằng bo giả trên Ubuntu | `thu_mimo.m` ra BER = 0 ở cả hai luồng | Chưa làm |
| Sóng sin qua cáp, từng bo | Thấy vạch; biết RF1, RF2 ứng với subdev nào | Chưa làm |
| Đổi IP bo 2, nối cáp MIMO | UHD thấy cả hai bo, bo 2 khoá nhịp | Chưa làm |

**Không nối thẳng RF1 sang RF2 khi chưa có suy hao 30 dB.**

### Bước 5 – Hai bo qua anten, 144 MHz – chưa làm

1. Sóng sin qua anten: vạch cao hơn nền ≥ 20 dB.
2. SISO từng bo: EVM < 15%.
3. Đo kênh 2x2, rồi **MIMO 2x2 thật**: EVM < 15% ở cả hai luồng.
4. Đo nhiều khoảng cách và cách đặt anten, thử 16QAM.
5. **Đối chiếu:** so với mô phỏng ở cùng SNR và `cond(H)`. Đây là kết quả chính của báo cáo.

**Đạt khi:** có bảng so sánh mô phỏng và thực tế, cùng hình trong `06_ket-qua/hinh/`.

Lệnh từng bước: [HUONG-DAN-CHAY.md](../../07_lo-trinh-5-buoc/buoc-4_usrp-cap/tai-lieu/HUONG-DAN-CHAY.md). Rủi ro và dự phòng: [KE-HOACH-MIMO-2BO.md](KE-HOACH-MIMO-2BO.md).

### Sau cùng – Báo cáo, slide, tổng duyệt demo
