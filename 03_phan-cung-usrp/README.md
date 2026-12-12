# 03 – Phần cứng USRP N210 (Nhật)

Bo điều khiển bằng **GNU Radio + UHD trên Ubuntu** (máy Ubuntu không có MATLAB). MATLAB trên Windows chỉ tạo `tx.dat` và giải `rx.dat`; hai máy trao đổi file fc32 trong `05_du-lieu/iq-tho/`.

| File | Tác dụng |
|---|---|
| `phat_thu_loopback.py` | Phát `tx.dat` lặp (TX/RX), ghi `rx.dat` từ RX2, `samp_rate = 100e6/13`. Tham số `--fc --tx-gain --rx-gain --nsamp`; `--gia` chạy bo giả không cần phần cứng |
| `phat_thu_loopback.grc` | Cùng flowgraph đó dạng kéo-thả cho GNU Radio Companion, thêm thanh trượt gain và đồ thị phổ RX2. Ghi đủ `nsamp` mẫu thì đóng cửa sổ (File Source lặp nên không tự dừng). Đường dẫn file tính từ thư mục này |
| `kiem_rx.py` | Kiểm nhanh `rx.dat` (RMS, bão hoà, số khung, SNR thô) và gợi ý chỉnh gain, trước khi chép sang Windows |
| `cau-hinh/` | IP bo, daughterboard, tần số, gain đã dùng |

Test: `python -m unittest 04_kiem-thu/test_kiem_rx.py 04_kiem-thu/test_phat_thu_loopback.py` (python của GNU Radio).

An toàn: loopback bằng cáp phải qua attenuator 30 dB (`TX/RX` → suy hao → `RX2`).
