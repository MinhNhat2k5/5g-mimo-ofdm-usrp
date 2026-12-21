# Buổi 21/12/2026 – SISO-OFDM 5G NR qua anten 144 MHz, một bo N210

Tổng kết: [`TONG-KET.md`](TONG-KET.md). Bo 1 (192.168.10.2), card Basic TX/RX, anten VERT400 ở RF1 (phát) và RF2 (thu), phát 144 MHz / thu 44 MHz, 100e6/12 S/s.

Các file trong thư mục đã bỏ tiền tố ngày `20261221_` (đổi tên ngày 21/12/2026 khi sắp xếp lại); lệnh trong các khối code giữ nguyên như lúc chạy, nên tên file `tee` trong lệnh vẫn có tiền tố cũ.

| Bước | Việc | Log | Ghi chú | Ảnh | Kết quả |
|---|---|---|---|---|---|
| B1a | Tăng buffer UDP | `B1a_tang-buffer-udp.log` | [`B1a_tang-buffer-udp.md`](B1a_tang-buffer-udp.md) | — | Đạt |
| B1b | Ping bo 1 | `B1b_ping-bo1.log` | [`B1b_ping-bo1.md`](B1b_ping-bo1.md) | — | Đạt |
| B1c | Gắn anten VERT400 vào RF1, RF2 | — | — | **Còn thiếu** ảnh thật bo + anten | Đã gắn |
| B2 | Khảo sát phổ nền 44 MHz (chỉ thu) | `B2_pho-nen-44MHz.log` | [`B2_pho-nen-44MHz.md`](B2_pho-nen-44MHz.md) | `anh/B2_pho-nen-44MHz.png`, `anh/B2_flowgraph-pho-nen.png` | Đạt |
| B3 | Sóng sin 144 MHz qua anten | `B3_sin-144MHz.log` | [`B3_sin-144MHz.md`](B3_sin-144MHz.md) | `anh/B3_pho-sin-144MHz.png`, `anh/B3_flowgraph-sin-144MHz.png` | Đạt, ~57 dB trên nền |
| B3b | Tháo anten thu khi đang phát | `B3b_thao-anten.log` | [`B3b_thao-anten.md`](B3b_thao-anten.md) | `anh/B3b_pho-thao-anten-RF2.png` | Đạt, vạch giảm ≥ 50 dB |
| B4 | Phát `tx.dat` biên độ 0,1, ghi `rx.dat` | `B4_phat-thu-ofdm-siso.log` | [`B4_phat-thu-ofdm-siso.md`](B4_phat-thu-ofdm-siso.md) | — | Đạt (1e6 mẫu, không mất mẫu) |
| B5 | `kiem_rx.py` cho B4 | `B5_kiem-rx.log` | [`B5_kiem-rx.md`](B5_kiem-rx.md) | — | 121 khung, SNR ~6,7 dB: quá yếu |
| B4b | Phát lại với biên độ 1,0 | `B4b_phat-thu-ofdm-siso-bd1.log` | [`B4b_phat-thu-ofdm-siso-bd1.md`](B4b_phat-thu-ofdm-siso-bd1.md) | — | Đạt |
| B5b | `kiem_rx.py` + numpy cho B4b | `B5b_kiem-rx-bd1.log`, `B5b_snr-numpy.log` | [`B5b_kiem-rx-bd1.md`](B5b_kiem-rx-bd1.md) | — | 121 khung, SNR ≥ 13,4 dB (cận dưới) |
| B6 | `thu_file.m` trên Windows | `B6_thu-file-matlab.log` | [`B6_thu-file-matlab.md`](B6_thu-file-matlab.md) | `anh/B6_chom-sao-qpsk.png` | Đạt: 119 slot, EVM TB 9,7%, BER 2,96e-4 |
| B7 | Phân tích bit lỗi theo sóng mang con (`phan_tich_loi.m`) | `B7_phan-tich-loi.log` | [`B7_phan-tich-loi.md`](B7_phan-tich-loi.md) | `anh/B7_loi-theo-song-mang.png` | 100% lỗi ở 1 sóng mang con 41,656 MHz (vạch nhiễu ngoài của B2) |
| B8 | Vẽ bộ hình báo cáo (`ve_hinh_bao_cao.m`) | `B8_ve-hinh-bao-cao.log` | [`B8_ve-hinh-bao-cao.md`](B8_ve-hinh-bao-cao.md) | 6 ảnh `anh/B8_*.png` | Xong |

## Ảnh cho báo cáo

| # | Ảnh | Bước | Dùng cho |
|---|---|---|---|
| 1 | Ảnh thật bo N210 + 2 anten VERT400 + laptop (**chưa có**) | B1c | Thiết lập thí nghiệm |
| 2 | `anh/B2_flowgraph-pho-nen.png` | B2 | Phần mềm điều khiển bo |
| 3 | `anh/B2_pho-nen-44MHz.png` | B2 | Nhiễu nền |
| 4 | `anh/B3_pho-sin-144MHz.png` | B3 | Kiểm tra đường truyền |
| 5 | `anh/B3b_pho-thao-anten-RF2.png` | B3b | Chứng minh truyền qua không khí |
| 6 | `anh/B6_chom-sao-qpsk.png` | B6 | Kết quả chính (slot cuối) |
| 7 | `anh/B7_loi-theo-song-mang.png` | B7 | Nguyên nhân bit lỗi |
| 8 | `anh/B8_evm-theo-slot.png` | B8 | **EVM và bit lỗi theo slot** |
| 9 | `anh/B8_pho-tin-hieu-thu.png` | B8 | Phổ tín hiệu thu, vạch nhiễu |
| 10 | `anh/B8_tuong-quan-preamble.png` | B8 | Đồng bộ khung |
| 11 | `anh/B8_chom-sao-truoc-sau.png` | B8 | **Tác dụng của cân bằng kênh** |
| 12 | `anh/B8_dap-ung-kenh.png` | B8 | Kênh ước lượng từ DMRS |
| 13 | `anh/B8_chom-sao-moi-slot.png` | B8 | **Chòm sao 119 slot, ô bị nhiễu tô riêng** |
