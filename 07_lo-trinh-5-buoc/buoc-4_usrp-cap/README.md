# Bước 4 – USRP N210, loopback cáp

`TX/RX` → attenuator 30 dB → `RX2`. **Không nối thẳng khi chưa có suy hao: có thể hỏng đầu thu.**
Đạt khi chòm sao QPSK rõ, EVM < 15%.

**Trạng thái (10/12/2026):** đã có script ra/vào file (bước 4a, 87/87 test). Chạy thử khứ hồi qua file với "bo giả" (suy hao, CFO 2 kHz, SNR 19 dB, ghi trễ): 19/20 khung, BER 0, EVM ≈ 15%. **Chưa chạy trên bo thật.**

## Phân công máy

| Máy | Làm gì |
|---|---|
| Windows (MATLAB) | `ghi_tx_file.m` tạo `tx.dat` + `tx_ref.mat`; `thu_file.m` giải `rx.dat` |
| Ubuntu (GNU Radio + UHD) | Phát `tx.dat` lên bo, ghi `rx.dat` từ bo |

## Các bước

1. **Windows**, MATLAB ở thư mục `Project`:
   ```matlab
   run('07_lo-trinh-5-buoc/buoc-4_usrp-cap/ghi_tx_file.m')
   ```
   Ra `05_du-lieu/iq-tho/tx.dat` (20 khung QPSK, 10 ms lặng đầu, ~1.9 MB) và `tx_ref.mat`. Chép `tx.dat` sang Ubuntu.
2. **Ubuntu**: `uhd_find_devices` thấy bo (N210 mặc định IP 192.168.10.2, card mạng PC đặt 192.168.10.1).
3. **Nối cáp qua suy hao 30 dB** (TX/RX → suy hao → RX2).
4. **GNU Radio**, một flowgraph, `samp_rate = 100e6/13` (N210 chỉ chạy 100 MHz/N; mẫu giữ nguyên, không resample):
   - Phát: `File Source` (`tx.dat`, kiểu complex, **Repeat = Yes**) → `UHD: USRP Sink` (antenna TX/RX, tần số ví dụ 2.45 GHz, gain thấp trước).
   - Thu: `UHD: USRP Source` (antenna **RX2**, cùng tần số) → `Head` (ví dụ 2 000 000 mẫu ≈ 0.26 s) → `File Sink` (`rx.dat`, kiểu complex, Unbuffered = Off).
   - Chạy; theo dõi terminal: chữ `U` (underflow) hoặc `O` (overflow) là mất mẫu, cần giảm tải máy.
5. Chép `rx.dat` về `05_du-lieu/iq-tho/` trên Windows, chạy:
   ```matlab
   run('07_lo-trinh-5-buoc/buoc-4_usrp-cap/thu_file.m')
   ```
   In: tỉ lệ mẫu chạm biên ADC, bit lỗi và EVM từng slot, BER/EVM tổng; lưu `06_ket-qua/hinh/buoc4_chom-sao-bo.png`.

## Chỉnh gain

| `thu_file.m` báo | Làm gì |
|---|---|
| Cảnh báo ADC bão hoà (> 0.1% mẫu chạm biên) | Giảm gain RX (hoặc TX) |
| RMS rất nhỏ (< 0.001), không tìm được khung | Tăng gain TX/RX từng bước 5 dB |
| EVM cao (> 15%), không bão hoà | Tăng gain đến khi EVM hết giảm hoặc bắt đầu bão hoà |

## Ghi chú

- Ô DC đã bỏ trống trong lưới (rò LO của N210 không đè lên dữ liệu); không cần `lo_off`.
- Phát và thu cùng một bo nên CFO ≈ 0; khối bù CFO vẫn chạy, không hại.
- `taoDongPhat` cắt I, Q ở ±1 trước khi ghi (khung seed 1: 2 giá trị/khung, như DAC ở 2e).
- Đây là SISO. MIMO 2x2 với 1 bo: xem `01_tai-lieu/ke-hoach/de-xuat-nang-cap-may-phat.md` mục 2.
