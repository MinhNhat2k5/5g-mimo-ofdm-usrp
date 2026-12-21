# Nhật ký thí nghiệm – SISO/MIMO-OFDM 5G NR trên USRP N210 (144 MHz)

Thư mục lưu **bằng chứng** của mọi lệnh đã chạy trên Ubuntu, để làm báo cáo LaTeX và PowerPoint.
Bắt đầu: 21/12/2026. Người chạy: Nhật.

## Quy ước

| Loại | Tên file | Nội dung |
|---|---|---|
| Log | `YYYYMMDD_Bx_ten-viec.log` | Output thô của lệnh, ghi tự động bằng `tee` (không sửa tay) |
| Ghi chú | `YYYYMMDD_Bx_ten-viec.md` | Lệnh đã chạy, mục đích, tóm tắt kết quả, kết luận đạt/không đạt, ảnh liên quan |
| Ảnh | `anh/YYYYMMDD_Bx_ten-anh.png` | Ảnh chụp màn hình (đồ thị phổ, cửa sổ GRC) hoặc ảnh chụp thật (bo, anten) |

- `Bx` = số bước trong buổi (B1, B2a, …), khớp với bảng bên dưới.
- Lệnh luôn chạy dạng `lệnh 2>&1 | tee log/<tên>.log` ở thư mục `~/Documents/ET4240E_TTVT`, để vừa hiện trên màn hình vừa lưu file.
- **Output dạng chữ:** đưa vào LaTeX bằng file `.log` (môi trường `lstlisting`/`verbatim`), **không cần chụp ảnh terminal**: chữ trong PDF sắc nét, tìm kiếm được.
- **Chỉ chụp ảnh** khi là hình (đồ thị phổ, chòm sao, sơ đồ GRC) hoặc ảnh thật của thiết bị.
- Ảnh: PNG, chụp đúng cửa sổ (không cả màn hình), không có thông tin cá nhân (mật khẩu, token, email).

**Tổng kết buổi 21/12/2026:** [`20261221_TONG-KET.md`](20261221_TONG-KET.md)

## Bảng các bước (cập nhật sau mỗi bước)

| Ngày | Bước | Việc | Log | Ghi chú | Ảnh cần chụp | Trạng thái |
|---|---|---|---|---|---|---|
| 10/12 | B0 | Kết nối bo 1, `uhd_find_devices`, `uhd_usrp_probe` (đã làm trước khi có thư mục này) | `../03_phan-cung-usrp/cau-hinh/uhd_usrp_probe.txt` (trong nhánh `Nguyen-Minh-Nhat`) | `20261210_B0_ket-noi-va-probe-bo1.md` | — | Xong |
| 21/12 | B1a | Tăng buffer UDP | `20261221_B1a_tang-buffer-udp.log` | `20261221_B1a_tang-buffer-udp.md` | — | Xong (đạt) |
| 21/12 | B1b | Ping bo 1 | `20261221_B1b_ping-bo1.log` | `20261221_B1b_ping-bo1.md` | — | Xong (đạt) |
| 21/12 | B1c | Gắn anten VERT400 vào RF1, RF2 | — | | **Ảnh thật**: bo + 2 anten | |
| 21/12 | B2 | Khảo sát phổ nền 44 MHz (chỉ thu) | `20261221_B2_pho-nen-44MHz.log` | `20261221_B2_pho-nen-44MHz.md` | `anh/20261221_B2_pho-nen-44MHz.png`, `anh/20261221_B2_flowgraph-pho-nen.png` (đã lưu) | Xong (đạt) |
| 21/12 | B3 | Sóng sin 144 MHz qua anten | `20261221_B3_sin-144MHz.log` | `20261221_B3_sin-144MHz.md` | `anh/20261221_B3_pho-sin-144MHz.png`, `anh/20261221_B3_flowgraph-sin-144MHz.png` (đã lưu) | Xong (đạt, ~57 dB trên nền) |
| 21/12 | B3b | Tháo anten để chứng minh truyền qua không khí | `20261221_B3b_thao-anten.log` | `20261221_B3b_thao-anten.md` | `anh/20261221_B3b_pho-thao-anten-RF2.png` (đã lưu) | Xong (đạt, vạch giảm ≥ 50 dB) |
| 21/12 | B4 | Phát `tx.dat`, ghi `rx.dat` qua anten | `20261221_B4_phat-thu-ofdm-siso.log` | `20261221_B4_phat-thu-ofdm-siso.md` | (chữ, không cần ảnh) | Xong (1e6 mẫu, không mất mẫu) |
| 21/12 | B5 | `kiem_rx.py` | `20261221_B5_kiem-rx.log` | `20261221_B5_kiem-rx.md` | (chữ) | 121 khung, SNR ~6,7 dB: **quá yếu**, chạy lại B4 với biên độ 1,0 |
| 21/12 | B4b | Phát lại `tx.dat` với `--bien-do 1.0` | `20261221_B4b_phat-thu-ofdm-siso-bd1.log` | `20261221_B4b_phat-thu-ofdm-siso-bd1.md` | (chữ) | Xong (1e6 mẫu, không mất mẫu) |
| 21/12 | B5b | `kiem_rx.py` cho lần biên độ 1,0 | `20261221_B5b_kiem-rx-bd1.log`, `20261221_B5b_snr-numpy.log` | `20261221_B5b_kiem-rx-bd1.md` | (chữ) | Xong: 121 khung, không bão hoà, SNR ≥ 13,4 dB (cận dưới) |
| | B6 | `thu_file.m` trên Windows | | | **Hình MATLAB**: chòm sao (tự lưu `buoc4_chom-sao-bo.png`) | |

## Danh sách ảnh cho báo cáo (tổng hợp)

| # | Ảnh | Ở bước | Dùng cho |
|---|---|---|---|
| 1 | Ảnh thật bo N210 + 2 anten VERT400 + laptop | B1c | Slide/LaTeX phần "Thiết lập thí nghiệm" |
| 2 | Sơ đồ flowgraph GRC (cửa sổ GRC) | B2 | Phần "Phần mềm điều khiển bo" |
| 3 | Phổ nền ở 44 MHz khi chưa phát | B2 | Phần "Khảo sát kênh / nhiễu nền" |
| 4 | Phổ khi phát sóng sin | B3 | Phần "Kiểm tra đường truyền" |
| 5 | Chòm sao QPSK thu qua anten (MATLAB) | B6 | Phần "Kết quả", ảnh chính |
