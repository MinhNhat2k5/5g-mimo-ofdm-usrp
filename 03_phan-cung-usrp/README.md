# 03 – Phần cứng USRP N210 (Nhật)

Bo điều khiển bằng **GNU Radio + UHD trên Ubuntu** (máy Ubuntu không có MATLAB). MATLAB trên Windows chỉ tạo file phát (`tx0.dat`, `tx1.dat`; SISO là `tx.dat`) và giải file thu; hai máy trao đổi file fc32 trong `05_du-lieu/iq-tho/`.

| File | Tác dụng |
|---|---|
| `phat_thu_mimo.py` | **Dùng script này với card Basic TX/RX.** Hai bo đồng bộ qua cáp MIMO (mặc định) hoặc một bo. Phát 144 MHz, thu 44 MHz, 100e6/12. `--gia`: không cần bo. Testplan: `04_kiem-thu/testplan_buoc4e.md` |
| `pho_nen_44mhz.grc` / `.py` | Flowgraph GRC chỉ thu: xem phổ nền quanh 44 MHz (dải 144 MHz gập về) trước khi phát. Dùng ở bước B2 của `log/` |
| `sin_144mhz.grc` / `.py` | Như trên, thêm nhánh phát sóng sin 100 kHz ở 144 MHz: kiểm bo phát/thu qua anten. Dùng ở bước B3 |
| `kiem_rx.py` | Kiểm nhanh `rx.dat` (RMS, bão hoà, số khung, SNR thô) và gợi ý chỉnh gain, trước khi chép sang Windows |
| `cau-hinh/` | IP bo, daughterboard, tần số, gain đã dùng |

Test: `python -m unittest 04_kiem-thu/test_phat_thu_mimo.py 04_kiem-thu/test_kiem_rx.py` (python của radioconda).

Cách chạy từng bước: [hướng dẫn bước 4](../07_lo-trinh-5-buoc/buoc-4_usrp-cap/tai-lieu/HUONG-DAN-CHAY.md).

Đã xoá 21/12/2026 (viết cho card RF 2,45 GHz, không dùng được với card Basic): `phat_thu_loopback.py`, `phat_thu_loopback.grc`, `loopback_tu_lam.grc`. Xem lại: `git show 940164c:03_phan-cung-usrp/phat_thu_loopback.py`.

An toàn: loopback bằng cáp phải qua bộ suy hao 30 dB (`RF1` → suy hao → `RF2`).
