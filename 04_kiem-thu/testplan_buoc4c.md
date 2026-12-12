# Testplan bước 4c – Máy thu 2 luồng cho hai bo N210 (bước B2 của kế hoạch MIMO)

Trạng thái: Nhật duyệt 12/12/2026. Đã làm xong: 15/15 test của bước này qua, toàn bộ 114/114 test MATLAB qua.
Kế hoạch: [KE-HOACH-MIMO-2BO.md](../01_tai-lieu/ke-hoach/KE-HOACH-MIMO-2BO.md). Máy phát: [testplan_buoc4b.md](testplan_buoc4b.md).

## Yêu cầu

Nhật chốt ngày 12/12/2026: dùng toàn bộ máy thu của Nhật. Các mục ghi **(đề xuất)** đã được duyệt cùng testplan.

- **Phạm vi:** đọc `rx0.dat` (bo 1), `rx1.dat` (bo 2), tìm mọi khung, giải hai lớp, in kết quả. Khảo sát theo SNR và kênh đa đường để ở B3.
- **Điều kiện đầu vào:** hai file bắt đầu ghi **cùng thời điểm** và cùng nhịp mẫu. Việc này do script chạy bo (B4) và cáp MIMO bảo đảm, máy thu không tự căn hai file với nhau.
- **`layKhungTuDong(buf, p)`** nhận buf [nMau x nRx], trả slot và conLai cùng số cột. Hai anten thu dùng **chung một vị trí khung và một CFO**. Hàm hiện tại đếm bằng `numel(buf)` và cắt theo một cột nên chỉ đúng với SISO.
- **`kq = giaiDong(rx, p, bits)`** nhận rx [nMau x nRx]. Với N là số slot giải được:
  - `kq.nLoi` [nLop x N]: số bit lỗi **từng lớp**. `kq.evm` [nLop x N]: EVM từng lớp.
  - `kq.x` [nData x nLop]: ký hiệu đã cân bằng của slot cuối.
  - `kq.condH` [1 x N]: trung vị của `cond(H)` trên các sóng mang con. Chỉ có ý nghĩa khi nLop = 2; SISO luôn bằng 1.
  - `kq.H` [nRx x nLop]: biên độ trung bình (rms theo sóng mang con) của từng đường kênh ở slot cuối. Cần số này để cho thấy hai luồng có trộn vào nhau thật hay không.
  - SISO: `nLoi`, `evm`, `x` giữ đúng kích thước và giá trị như bước 4a, nên `thu_file.m` không phải sửa.
- **Bỏ đoạn lặng đầu:** giữ quy tắc của 4a, công suất cộng trên các anten thu để hai cột bị cắt ở cùng một chỗ.
- **Cân bằng: ZF (đề xuất).** MMSE cần phương sai nhiễu, mà máy thu thật chưa đo. Với `cond(H)` < 10, ZF là đủ cho lần chạy đầu. Nếu B3 cho thấy cần MMSE thì bổ sung sau.
- **Script `thu_mimo.m`** (ở `buoc-4_usrp-cap/`):
  - In cho từng file: số mẫu, RMS, tỉ lệ mẫu chạm biên ADC.
  - In cho từng slot: bit lỗi và EVM của hai lớp, `cond(H)`. Dòng cuối: BER và EVM trung bình từng lớp.
  - In bảng 2x2 biên độ kênh theo dB, so với đường mạnh nhất.
  - Vẽ chòm sao hai lớp, lưu `buoc4_chom-sao-mimo.png`.
  - Cảnh báo khi: ADC chạm biên > 0,1%; trung vị `cond(H)` ≥ 10; hai file dài khác nhau (cắt về độ dài ngắn hơn) **(đề xuất)**.
  - Đặt trước khi chạy được: `tenFile` ({'rx0.dat', 'rx1.dat'}), `thuMuc`, `thuMucHinh`. Nhờ đó test không đè file thật.
  - Để lại biến `kq` sau khi chạy.

## Bảng test

File test: `test_thu_mimo.m`. Kênh mặc định: H = [1 0.5; 0.4 1], phát từ `taoDongPhat` 2 cột, 10 khung, QPSK. "Bo giả" nghĩa là nhân 0,02·e^{jφ}, CFO 3 kHz, bắt đầu ghi ở chỗ ngẫu nhiên.

| ID | Kiểm tra | Căn cứ |
|---|---|---|
| R1 | `layKhungTuDong` với buf 2 cột gồm 3 khung, bắt đầu ở mẫu tuỳ ý, không CFO: slot [7680 x 2] đúng bằng phần slot của khung ở cả hai cột (sai số < 1e-9); conLai có 2 cột | Cắt chung vị trí |
| R2 | buf 2 cột ngắn hơn 2 khung, nhưng tổng số phần tử nhiều hơn 2 khung: slot = [], conLai = buf | Bẫy `numel(buf)` |
| R3 | Bo giả, không nhiễu: ≥ 8 slot, BER = 0 ở cả hai lớp, EVM < 1% | Toàn chuỗi đúng |
| R4 | Như R3 với 16QAM | Thứ tự bit đúng với M = 16 |
| R5 | Bit của riêng lớp 2 trong `bits` bị đảo hết: `nLoi(1,:)` = 0, `nLoi(2,:)` = toàn bộ số bit của lớp | Không nhầm hai lớp |
| R6 | `condH` khớp `cond([1 0.5; 0.4 1])` = 2,63 trong ±1%; `kq.H` tỉ lệ với \|H\| trong ±1% | Định nghĩa |
| R7 | H = [1 0.95; 0.95 1]: `condH` khớp 39 trong ±5%, không nhiễu vẫn BER = 0 | Nhận ra kênh xấu |
| R8 | Anten thu 2 yếu hơn anten thu 1 20 dB, không nhiễu: BER = 0 cả hai lớp | Hai bo có mức thu khác nhau |
| R9 | H = [1 −1; 1 1], preamble mất ở anten thu 1: ≥ 8 slot, BER = 0 | Trường hợp T11 của 4b trong cả chuỗi |
| R10 | Mở đầu bằng 80 000 mẫu chỉ có nhiễu, rồi 10 khung, SNR 30 dB so với tín hiệu đã suy hao: ≥ 8 slot, mọi slot BER < 1e-2 | Bỏ đoạn lặng đầu với 2 cột |
| R11 | `rx1` trễ hơn `rx0` 3 mẫu, không nhiễu: BER = 0 | Lệch nhỏ nằm trong CP; đo được EVM 2,3% và 5,1% |
| R12 | SISO: `giaiDong` với rx 1 cột cho `nLoi`, `evm` kích thước [1 x N]; `kq.x` [3744 x 1]; `condH` = 1 | Không phá 4a |
| R13 | Chạy `ghi_tx_mimo.m` rồi `thu_mimo.m` trong thư mục tạm, qua bo giả: `kq` có BER = 0; có file hình; không đụng vào `05_du-lieu/` | Script chạy thật |
| R14 | Như R13 nhưng `rx1.dat` ngắn hơn 5000 mẫu: có cảnh báo, vẫn giải được | Bo dừng ghi lệch nhau |
| R15 | H = [1 0.95; 0.95 1]: có cảnh báo `cond(H)`. Mức thu quá cao, mẫu bị cắt ở ±1: có cảnh báo ADC | Hai cảnh báo còn lại của script |
| — | Mọi test MATLAB cũ (99 test) vẫn qua | SISO, ZMQ và 2f không đổi |

## File sẽ đổi

| File | Thay đổi |
|---|---|
| `02_mo-phong/may-thu/layKhungTuDong.m` | Đếm và cắt theo hàng, giữ mọi cột |
| `02_mo-phong/may-thu/giaiDong.m` | Nhận nhiều cột, kết quả từng lớp, thêm `condH`, `H` |
| `07_lo-trinh-5-buoc/buoc-4_usrp-cap/thu_mimo.m` | Mới |

Các hàm `dongBoCFO`, `ofdmDemod`, `uocLuongKenh`, `canBang`, `buPhaCPE` đã nhận 2 anten từ bước 2f, dùng nguyên.

## Giới hạn

- Hai bo phải bắt đầu ghi cùng lúc, **lệch không quá 3 mẫu (0,4 µs)**. Dấu hiệu khi lệch nhiều: EVM xấu ở cả hai lớp dù tín hiệu mạnh. Phải sửa ở B4, không sửa ở máy thu. Đo với `rx1` trễ hơn `rx0`, H = [1 0.5; 0.4 1], QPSK, không nhiễu:

  | Lệch (mẫu) | BER | EVM lớp 1 | EVM lớp 2 |
  |---|---|---|---|
  | 0 | 0 | 0,0% | 0,0% |
  | 3 | 0 | 2,3% | 5,1% |
  | 10 | 0 | 7,8% | 17,3% |
  | 30 | 8,0e-4 | 32,7% | 70,0% |
  | 60 | 0,31 | 492% | 979% |

  Nguyên nhân: lệch giờ làm pha kênh dốc theo tần số, nên giả thiết kênh phẳng trên cặp ô DMRS không còn đúng.

- BER tính theo dữ liệu đã biết trong `mimo_ref.mat`, chưa có mã kênh.

## Thay đổi

- 12/12/2026: thêm R15, vì bảng đã duyệt chỉ kiểm một trong ba cảnh báo mà yêu cầu nêu.
- 12/12/2026: trước khi có code, cả 15 test fail như mong đợi. Sau khi có code, 14/15 qua. R1 dừng vì test gọi `verifySize(tc, conLai, [NaN 2])`, mà `verifySize` không nhận NaN. Nhật đồng ý đổi thành `verifyEqual(tc, size(conLai, 2), 2)`; yêu cầu của R1 giữ nguyên.
- 12/12/2026: sửa dung sai lệch giờ từ 36 mẫu (độ dài CP, chưa đo) thành 3 mẫu theo số đo ở mục Giới hạn. Nhật đồng ý.
- 12/12/2026: R13 lúc qua lúc không (hỏng 2 trong 3 lần chạy) vì MATLAB đôi khi cảnh báo thanh công cụ lọt vào hình lưu ra. Sửa `thu_mimo.m`: tắt thanh công cụ của hình; test giữ nguyên. Nhật đồng ý.
