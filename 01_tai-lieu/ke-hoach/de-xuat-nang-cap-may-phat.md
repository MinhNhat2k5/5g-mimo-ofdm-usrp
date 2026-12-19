# Việc của Hưng: nâng cấp máy phát MIMO 2x2

Người viết: Nhật, 12/12/2026. Thay bản ngày 10/12 (viết cho card 2,45 GHz và một bo, nay không còn đúng; bản cũ xem trong lịch sử git).

**Máy phát hiện tại đã chạy được.** Các việc dưới đây làm nó tốt hơn, không việc nào chặn lần phát thử đầu tiên.
Mọi số đo trong file này là **mô phỏng**, chưa có số đo từ bo.

> **Tình trạng 19/12/2026:** H1–H4 đã làm xong và **đạt cả bốn tiêu chí** (mô phỏng MATLAB R2025a, test P1–P14 qua 14/14, toàn bộ 160/161; test còn lại là ZMQ thiếu Python). Chi tiết và số đo: [testplan_nang-cap-may-phat.md](../../04_kiem-thu/testplan_nang-cap-may-phat.md).
> - H1: mặc định `gPhat = 1/sqrt(2)` trong `ghi_tx_mimo.m`. EVM 11,1% → 7,8%.
> - H2: `giamPAPR.m`, cắt **I, Q riêng** (cắt theo |x| không đủ hạ tỉ lệ DAC cắt). EVM 6,85%, cắt 0,01%. Mặc định tắt; bật bằng `gPhat = 0.85; soLanPAPR = 2;` khi cả nhóm đồng ý.
> - H3: biến `hauTo`.
> - H4: `maHoaLDPC.m` / `giaiMaLDPC.m`, `maKenh = true`. BER sau giải mã = 0 khi BER thô 5,5e-2. Tốc độ 0,5 **chờ Thành đồng ý**.

## 1. Bối cảnh

- Hệ MIMO 2x2 thật: hai bo N210 phát hai luồng khác nhau cùng lúc, ở 144 MHz, qua anten VERT400. Xem [KE-HOACH-MIMO-2BO.md](KE-HOACH-MIMO-2BO.md).
- Cả nhóm dùng **chuỗi của Nhật** trong `02_mo-phong/`. Không trộn với chuỗi 5G Toolbox của Thành: hai chuỗi đặt sóng mang con ở ô DC khác nhau.
- Card Basic TX **không có khuếch đại**, nên công suất phát là điểm yếu nhất của hệ. Việc H1 và H2 nhằm vào đó.

## 2. Đọc code theo thứ tự

| # | File | Làm gì |
|---|---|---|
| 1 | `07_lo-trinh-5-buoc/buoc-4_usrp-cap/ghi_tx_mimo.m` | Toàn bộ máy phát, đọc từ trên xuống |
| 2 | `02_mo-phong/tham-so/nrParams.m`, `themDMRS.m` | Thông số, vị trí và giá trị DMRS |
| 3 | `02_mo-phong/may-phat/qamMod.m`, `chenDMRS.m` | Bit → QAM → đặt lên lưới |
| 4 | `02_mo-phong/may-phat/taoKhung.m` | OFDM, ghép preamble ở hai anten |
| 5 | `02_mo-phong/may-phat/chuanHoaPhat.m`, `taoDongPhat.m` | Nhân biên độ, lặp khung, cắt ở ±1 |
| 6 | `04_kiem-thu/testplan_buoc4b.md`, `test_phat_mimo.m` | Yêu cầu và 12 test |

Chạy thử trước khi sửa, ở thư mục `Project`: `startup; runtests('04_kiem-thu')`, phải qua 126/126.

## 3. Không được tự đổi

Đổi một trong các mục này thì máy thu không giải được. Muốn đổi phải báo Nhật và Thành trước.

| Mục | Giá trị |
|---|---|
| Lưới | 24 PRB, FFT 512, 14 symbol, bỏ ô DC |
| DMRS | 2 cổng 1000/1001, type 1, symbol 3 |
| Preamble | 548 mẫu, giống nhau ở cả hai anten |
| Thứ tự bit | Nửa đầu là luồng 1, nửa sau là luồng 2 |
| File | `complex64`, `tx0.dat` cho bo 1, `tx1.dat` cho bo 2, dài bằng nhau |
| Đoạn lặng đầu | 76 923 mẫu. Đổi thì phải đổi `--bo-lang` của `phat_thu_mimo.py` |
| Tốc độ mẫu | 100e6/12, không resample |
| Tham chiếu | `mimo_ref.mat` có `p`, `bits`, `modOrder`, `nLap`, `nLang` |

## 4. Việc phải làm

### H1. Tăng biên độ phát (làm trước, dễ nhất)

**Vì sao:** `taoKhung` chia mỗi anten cho √2 để so công bằng với SISO trong mô phỏng. Trên bo thật mỗi anten có DAC riêng, nên ta đang bỏ phí công suất.

**Đo trước** (60 khung, H = [1 0.5; 0.4 1], nhiễu cố định ứng với SNR 25 dB khi g = 0,5; QPSK và 16QAM cho kết quả gần như nhau):

| `gPhat` | Mẫu bị cắt | EVM chỉ do cắt | EVM khi có nhiễu |
|---|---|---|---|
| 0,5 (hiện tại) | 0% | 0,0% | 11,1% |
| **0,707** | 0,014% | 0,3% | **7,8%** |
| 0,85 | 0,14% | 1,2% | 6,6% |
| 1,0 | 0,66% | 2,9% | 6,2% |
| 1,2 | 2,3% | 6,3% | 7,8% |

**Làm:** trong `ghi_tx_mimo.m`, truyền `'gPhat', 1/sqrt(2)` vào `nrParams`. **Không** sửa `taoKhung.m` và giá trị mặc định trong `nrParams.m`, vì các bước cũ dùng chúng.
Chọn 0,707 vì tăng đúng 3 dB mà mẫu bị cắt vẫn dưới ngưỡng 0,1% của nhóm. Giá trị 0,85 tốt hơn một chút nhưng vượt ngưỡng; muốn dùng thì cả nhóm quyết.

**Đạt khi:** `tx0.dat`, `tx1.dat` mới có RMS cao hơn bản cũ 3,0 ± 0,1 dB, mẫu bị cắt < 0,1%, mọi test qua.

**Lưu ý:** khi chạy bo, biên độ ra còn nhân với `--bien-do` (mặc định 0,1). Lợi ích của H1 chỉ dùng hết khi `--bien-do` đã lên 1. Lần thử đầu cứ tăng `--bien-do` trước.

### H2. Giảm đỉnh tín hiệu (PAPR)

**Vì sao:** OFDM có đỉnh cao hơn trung bình nhiều lần. Hạ được đỉnh thì tăng được `gPhat` mà không bị cắt nhiều.

**Làm:** thử cách đơn giản trước: cắt đỉnh rồi lọc bỏ phần phổ tràn ra ngoài 288 sóng mang con (clipping and filtering), lặp 2–3 lần. Viết thành hàm riêng `02_mo-phong/may-phat/giamPAPR.m`, chỉ áp lên phần slot, **không** đụng vào preamble và không làm đổi ô DMRS.

**Đạt khi:** so với H1 ở cùng mức nhiễu, EVM khi có nhiễu thấp hơn 7,8%, và mẫu bị cắt < 0,1%. Không đạt thì bỏ việc này, giữ H1; đó vẫn là một kết quả để viết báo cáo.

### H3. Bộ file 16QAM riêng

**Vì sao:** hiện đổi `modOrder = 16` sẽ ghi đè bộ QPSK.

**Làm:** thêm biến `hauTo` (mặc định rỗng) để ghi `tx0_16qam.dat`, `tx1_16qam.dat`, `mimo_ref_16qam.mat`. Báo Thành để `thu_mimo.m` đọc được tên tham chiếu tương ứng.

**Đạt khi:** tạo hai bộ liên tiếp, bộ QPSK không đổi một byte nào.

### H4. Mã kênh LDPC (làm cùng Thành, sau cùng)

**Vì sao:** BER hiện tại là BER thô. Có mã kênh thì sửa được bit lỗi, gần hệ 5G thật hơn.

**Làm:** dùng `nrDLSCH` của 5G Toolbox tạo từ mã, thay cho bit ngẫu nhiên trước `qamMod`. Lưu bit gốc và cấu hình vào `mimo_ref.mat`. Thống nhất với Thành trước khi viết: tốc độ mã, kích thước khối, thứ tự bit hai luồng.

**Đạt khi:** máy phát của Hưng và máy giải của Thành chạy thông, BER sau giải mã = 0 ở mức SNR mà BER thô còn khoảng 1e-2.

## 5. Cách làm việc

1. Tạo nhánh riêng từ nhánh `Nguyen-Minh-Nhat`.
2. Mỗi việc: viết testplan và test **trước**, chạy thấy fail, rồi mới viết code.
3. Chạy lại toàn bộ test. Test cũ hỏng thì tìm nguyên nhân, không sửa test cho qua.
4. Mỗi việc một commit riêng, rồi mở pull request để Nhật xem.
5. Không đưa file `tx*.dat` mới lên git khi chưa báo Nhật, vì Ubuntu đang dùng bộ hiện tại để kiểm bo.
