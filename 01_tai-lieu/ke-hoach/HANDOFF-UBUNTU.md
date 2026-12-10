# HANDOFF – sang Ubuntu chạy bo USRP N210 (bước 4)

Viết 10/12/2026 cho session Claude trên máy Ubuntu. **Đọc hết file này trước khi làm gì.**

## 1. Bối cảnh

- Đề tài ET4240E (HUST): MIMO-OFDM theo 5G NR trên USRP N210. Nhóm 4 người. Người hỏi là **Nhật**, phụ trách **phần cứng** (đưa file phát lên bo, thu lại thành file). Thành làm máy thu, Hưng làm máy phát (đang theo chuỗi của Nhật).
- Repo: https://github.com/MinhNhat2k5/5g-mimo-ofdm-usrp, **nhánh `Nguyen-Minh-Nhat`** (gốc repo = thư mục `Project/` trên Windows). Nhánh này chỉ chứa việc của Nhật (không có code của Thành; code Thành ở `main` / `Nguyen-Chi-Thanh`).
- Phần cứng: **1 bo N210** (1 kênh TX + 1 kênh RX), chưa rõ daughterboard (kiểm bằng `uhd_usrp_probe`).
- **Chia máy:** Windows có MATLAB R2025a: tạo file phát, giải file thu. **Ubuntu không có MATLAB**: chỉ GNU Radio + UHD điều khiển bo. Hai máy trao đổi **file IQ** (USB/mạng).

## 2. Quy tắc làm việc (bắt buộc)

1. **Không commit/push/tạo nhánh/merge/rebase** khi Nhật chưa đồng ý rõ cho đúng lần đó. Commit message **không** có dòng ghi công Claude / Co-Authored-By.
2. **Báo lỗi trước khi sửa:** lỗi gì, bằng chứng, các cách sửa + đề xuất, rồi chờ.
3. **Test trước code**; không sửa test cho khớp code khi chưa báo.
4. Làm từng bước nhỏ, xong bước thì dừng chờ duyệt. Không tự xuất PDF.
5. Trả lời và tài liệu bằng **tiếng Việt**; code chú thích **vì sao**.
6. Mọi con số ghi vào tài liệu phải là số đo thật.
7. **An toàn phần cứng:** loopback chỉ nối qua **bộ suy hao 30 dB**; bắt đầu gain thấp.

## 3. Đã xong (trên Windows, đã push)

| Bước | Nội dung | Kết quả |
|---|---|---|
| 1, 2a–2f | Mô phỏng SISO-OFDM NR, AWGN, TDL-C + DMRS, đồng bộ ZC, CFO Schmidl-Cox, giới hạn DAC (g = 0.5), MIMO 2x2 ZF/MMSE | 75 test |
| 3 | "Bo ảo" qua ZeroMQ giữa 2 MATLAB | 30/30 khung, máy thu bật sau vẫn giải |
| 4a | `ghi_tx_file.m`, `thu_file.m`: ra/vào file IQ cho GNU Radio | 87/87 test; khứ hồi với bo giả 19/20 khung, BER 0 |

## 4. Giao tiếp file (đã chốt, không đổi)

| Mục | Giá trị |
|---|---|
| Định dạng | **complex64 / fc32**: float32 I, Q xen kẽ, little-endian = kiểu `complex` của GNU Radio (File Source/Sink) |
| Tốc độ mẫu bo | **`samp_rate = 100e6/13` ≈ 7.6923 MS/s** (N210 chỉ chạy 100 MHz/N, 7.68 không được). Mẫu giữ nguyên, **không resample** |
| Biên độ | |I|, |Q| ≤ 1 (đã cắt sẵn trong file) |
| Lưới | 24 PRB (288 sóng mang con), FFT 512, **ô DC bỏ trống** (rò LO của N210 không đè dữ liệu, không cần `lo_off`) |
| File phát | `tx.dat`: 10 ms lặng + 20 khung [preamble ZC 548 mẫu; slot 7680 mẫu], QPSK, 241 483 mẫu ≈ 1.9 MB |
| File thu | `rx.dat`: ghi từ RX2, khoảng 2 000 000 mẫu |

`tx.dat` và `tx_ref.mat` **có trên git** ở `05_du-lieu/iq-tho/` (ngoại lệ trong `.gitignore`): clone nhánh là có. File thu `rx*.dat` (~16 MB/lần) vẫn bị `.gitignore` chặn: chép về Windows bằng USB/mạng, không commit.

## 5. Việc cần làm trên Ubuntu

1. **Cài:** `sudo apt install gnuradio uhd-host`, rồi `sudo uhd_images_downloader`.
2. **Mạng:** card nối bo đặt IP tĩnh `192.168.10.1/24`; N210 mặc định `192.168.10.2`. Kiểm: `uhd_find_devices`, `uhd_usrp_probe` (ghi lại daughterboard và dải tần).
3. **Cáp:** TX/RX → suy hao 30 dB → RX2.
4. **Flowgraph** (`gnuradio-companion`, hoặc file Python tương đương):
   - Biến `samp_rate = 100e6/13`; tần số `fc` trong dải daughterboard (ví dụ 2.45 GHz).
   - Phát: `File Source` (`tx.dat`, complex, **Repeat = Yes**) → `UHD: USRP Sink` (antenna **TX/RX**, gain ~10 dB lúc đầu).
   - Thu: `UHD: USRP Source` (antenna **RX2**, cùng `fc`, gain ~20 dB) → `Head` (2 000 000 mẫu) → `File Sink` (`rx.dat`, complex).
   - Chạy; theo dõi terminal: `U` (underflow) / `O` (overflow) = mất mẫu → báo lại.
5. Chép `rx.dat` về Windows `Project/05_du-lieu/iq-tho/`; Nhật chạy `thu_file.m` trên Windows.
6. Chỉnh gain theo kết quả `thu_file.m`:

| `thu_file.m` báo | Làm gì |
|---|---|
| ADC bão hoà (> 0.1% mẫu chạm biên) | Giảm gain RX hoặc TX |
| RMS < 0.001, không tìm được khung | Tăng gain TX/RX từng 5 dB; kiểm `fc`, cáp, `samp_rate` |
| EVM > 15%, không bão hoà | Tăng gain đến khi EVM hết giảm |

**Đạt bước 4:** chòm sao QPSK rõ, **EVM < 15%**.

## 6. Việc Claude bên Ubuntu có thể giúp

- Cài và kiểm GNU Radio/UHD, cấu hình mạng.
- Viết flowgraph dạng file Python (`phat_thu_loopback.py`) để chạy lặp lại bằng một lệnh, tham số `--fc --tx-gain --rx-gain --nsamp`. Đặt trong `03_phan-cung-usrp/` của repo.
- Kiểm `tx.dat` trên Ubuntu trước khi phát (Python numpy): kích thước = 8 × 241 483 byte, max(|I|, |Q|) ≤ 1.
- Đọc nhanh `rx.dat` bằng numpy: RMS, tỉ lệ mẫu chạm biên (> 0.99), để chỉnh gain ngay trên Ubuntu mà không cần chép về Windows mỗi lần.

## 7. Sau bước 4

- Bước 5: qua anten (cách ≥ 1 m), 16QAM; MIMO 2x2 "ảo" với 1 bo: 4 lần ghi (phát tx0/tx1 × anten thu B1/B2) rồi ghép trên MATLAB. Chi tiết: `01_tai-lieu/ke-hoach/de-xuat-nang-cap-may-phat.md` mục 2.
- Tài liệu bước 4 (5 file, theo mẫu `07_lo-trinh-5-buoc/buoc-2_mo-phong-co-loi/2d_lech-tan-so-cfo/tai-lieu/`) viết sau khi có số đo thật.

## 8. File nên đọc trong repo

- `07_lo-trinh-5-buoc/buoc-4_usrp-cap/README.md`: hướng dẫn bước 4.
- `01_tai-lieu/ke-hoach/HANDOFF.md`: bối cảnh đầy đủ các bước mô phỏng.
- `01_tai-lieu/ke-hoach/de-xuat-nang-cap-may-phat.md`, `de-xuat-nang-cap-may-thu.md`: đề xuất cho Hưng, Thành.
