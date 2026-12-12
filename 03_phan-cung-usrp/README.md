# 03 – Phần cứng USRP N210 (Nhật)

Bo điều khiển bằng **GNU Radio + UHD trên Ubuntu** (máy Ubuntu không có MATLAB). MATLAB trên Windows chỉ tạo file phát (`tx0.dat`, `tx1.dat`; SISO là `tx.dat`) và giải file thu; hai máy trao đổi file fc32 trong `05_du-lieu/iq-tho/`.

| File | Tác dụng |
|---|---|
| `phat_thu_mimo.py` | **Dùng script này với card Basic TX/RX.** Hai bo đồng bộ qua cáp MIMO (mặc định) hoặc một bo. Phát 144 MHz, thu 44 MHz, 100e6/12. `--gia`: không cần bo. Testplan: `04_kiem-thu/testplan_buoc4e.md` |
| `phat_thu_loopback.py` | **Không dùng với card Basic** (viết cho card RF 2.45 GHz, như hai file `.grc`). Phát `tx.dat` lặp (TX/RX), ghi `rx.dat` từ RX2, `samp_rate = 100e6/13`. Tham số `--fc --tx-gain --rx-gain --nsamp`; `--gia` chạy bo giả không cần phần cứng |
| `phat_thu_loopback.grc` | Cùng flowgraph đó dạng kéo-thả cho GNU Radio Companion, thêm thanh trượt gain và đồ thị phổ RX2. Ghi đủ `nsamp` mẫu thì đóng cửa sổ (File Source lặp nên không tự dừng). Đường dẫn file tính từ thư mục này |
| `kiem_rx.py` | Kiểm nhanh `rx.dat` (RMS, bão hoà, số khung, SNR thô) và gợi ý chỉnh gain, trước khi chép sang Windows |
| `cau-hinh/` | IP bo, daughterboard, tần số, gain đã dùng |

Test: `python -m unittest 04_kiem-thu/test_phat_thu_mimo.py 04_kiem-thu/test_kiem_rx.py 04_kiem-thu/test_phat_thu_loopback.py` (python của radioconda).

Cách chạy từng bước: [hướng dẫn bước 4](../07_lo-trinh-5-buoc/buoc-4_usrp-cap/tai-lieu/HUONG-DAN-CHAY.md).

An toàn: loopback bằng cáp phải qua bộ suy hao 30 dB (`RF1` → suy hao → `RF2`).
