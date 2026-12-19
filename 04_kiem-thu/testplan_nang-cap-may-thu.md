# Testplan nâng cấp máy thu MIMO 2x2 (Thành & Thiện: T1, T2, T3)

Căn cứ: [de-xuat-nang-cap-may-thu.md](../01_tai-lieu/ke-hoach/de-xuat-nang-cap-may-thu.md), [HANDOFF-MIMO.md](../01_tai-lieu/ke-hoach/HANDOFF-MIMO.md).
Trạng thái: Test viết trước code.

## Yêu cầu

Không thay đổi lưới 24 PRB, FFT 512, bỏ DC, DMRS symbol 3, preamble 548 mẫu ở cả 2 anten, định dạng `rx0.dat`/`rx1.dat`, các trường cũ của `giaiDong`, và SISO (`thu_file.m`, `giaiDong` 1 cột).

### T3 – Loại slot rác (cài trước để T1 dùng lại đỉnh tương quan)
- `dongBo` và `dongBoCFO` trả thêm đỉnh tương quan chuẩn hoá `dinh` trong `[0, 1]`:
  `dinh = sum(|c(nDinh)|^2) / (sum(|mau|^2) * sum_r(E_rx_r(nDinh)) + eps)`.
- Đo sơ bộ 200 khung với CFO ±3 kHz để chốt ngưỡng (theo yêu cầu trong đề xuất):
  - Kênh phẳng `H = [1 0.5; 0.4 1]`: min `dinh` = 0,9965 (25 dB), 0,9652 (15 dB), 0,8986 (10 dB), 0,7367 (5 dB).
  - Kênh triệt tiêu preamble ở 1 anten `H = [1 -1; 1 1]` (2 anten cộng): min `dinh` = 0,9416 (15 dB), 0,8339 (10 dB).
  - Kênh đa đường `TDL-C 100 ns`: min `dinh` = 0,3133 (25 dB), 0,2822 (15 dB), 0,1951 (10 dB).
  - Chỉ có nhiễu (200 đoạn × 8775 mẫu): max `dinh` = 0,0250 (1 cột) và 0,0162 (2 cột).
  - Vì vậy chọn `p.nguongPreamble = 0.15` (gấp 6 lần max nhiễu 1 cột và thấp hơn min TDL-C 100 ns ở 10 dB).
- `layKhungTuDong(buf, p, nguong)` trả thêm `nBo`: bỏ qua các đoạn có `dinh < nguong` (bảo vệ mép cửa sổ để không cắt ngang preamble kế tiếp hoặc bắt nhầm nửa đầu ZC).
- `giaiDong` thêm `kq.nBoQua` (tổng số đoạn đã bỏ). `thu_mimo.m` và `thu_file.m` in rõ số đoạn đã bỏ nếu > 0.

### T1 – Bù lệch giờ giữa hai file thu (`canHaiAnten.m`)
- Hàm `canHaiAnten(rx, p, nguong)` tìm vị trí preamble riêng từng cột sau khi bỏ đoạn lặng đầu và bù CFO chung.
- Hiệu vị trí `v2 - v1` được bọc về `[-floor(nKhung/2), floor(nKhung/2)-1]` (`±4114` mẫu) để tránh lệch nguyên 1 khung khi 2 anten bắt vào hai khung liền kề.
- Nếu `any(dinh < nguong)` (ví dụ R9, `H = [1 -1; 1 1]` mất preamble ở 1 anten): phát cảnh báo `canHaiAnten:matPreamble`, không bù (`lech = 0`), giữ nguyên `rx`.
- Gọi `canHaiAnten` trong `thu_mimo.m` trước `giaiDong` và in số mẫu đã bù (kèm µs).
- Đạt khi: với độ lệch trong `[−60, 60]` mẫu, EVM sau căn không kém quá 0,5 điểm % so với khi không lệch; test R9 vẫn qua.

### T2 – Lọc nhiễu cho ước lượng kênh (`uocLuongKenh.m`)
- Thêm `p.soCapLoc = 1` vào `nrParams.m` (mặc định 1 để mọi bước cũ và test M5 không đổi).
- Trong `uocLuongKenh`, nhánh MIMO, lọc trung bình trượt `movmean(hCap, p.soCapLoc, 1)` ngay sau bước tách OCC và bỏ dốc pha `luiFFT`, trước nội suy `interp1`.
- Trong `thu_mimo.m`, đặt mặc định `soCapLoc = 5` (cho phép ghi đè trước khi chạy) và in ra màn hình.
- Đạt khi: EVM kênh phẳng ở SNR 25 dB ≤ 9,6%; TDL-C 100 ns ở SNR 25 dB cải thiện so với `soCapLoc = 1`.

## Bảng test (`04_kiem-thu/test_nang_cap_may_thu.m`)

| ID | Nhóm | Kiểm tra | Căn cứ |
|---|---|---|---|
| N1 | T3 | `dongBo` và `dongBoCFO` trả `dinh` ∈ [0, 1]; không nhiễu ≈ 1; chỉ nhiễu < 0,05 | Chuẩn hoá Cauchy-Schwarz |
| N2 | T3 | Kênh phẳng, SNR 10 dB, CFO ±3 kHz, 200 khung: 100% khung có `dinh >= p.nguongPreamble` | Không bỏ nhầm khung |
| N3 | T3 | TDL-C 100 ns, SNR 15 dB, CFO ±3 kHz, 50 khung: 100% qua ngưỡng và cao hơn nhiễu rõ rệt | An toàn đa đường |
| N4 | T3 | Bản ghi 3 vòng phát xen 2 khoảng lặng dài 40 000 mẫu, SNR 25 dB, CFO 3 kHz: không có slot rác (mọi slot BER < 1e-2), `kq.nBoQua > 0` | Loại slot rác |
| N5 | T3 | Bản ghi chỉ có nhiễu (80 000 mẫu): `kq.nLoi` rỗng, `kq.nBoQua > 0` | Không tạo slot giả |
| N6 | T3 | SISO có khoảng lặng ở giữa: không còn slot rác, `kq.nBoQua > 0` | SISO tương thích |
| C1 | T1 | Lệch `d` ∈ `{-60, -30, -10, -3, 0, 3, 10, 30, 60}` mẫu, SNR 25 dB, `H=[1 0.5;0.4 1]`, CFO 3 kHz: `lech == d`, EVM sau căn không kém quá 0,5 điểm % so với `d=0` | Mục tiêu T1 |
| C2 | T1 | Hai anten bắt lệch sang hai khung liền kề (dịch đúng `nKhung - 25` mẫu): bọc về `±4114`, căn xong `giaiDong` giải BER = 0 | Bọc nửa khung |
| C3 | T1 | `H = [1 -1; 1 1]` (mất preamble ở anten 1): cảnh báo `canHaiAnten:matPreamble`, `lech == 0`, `giaiDong` vẫn giải BER = 0 | An toàn R9 |
| C4 | T1 | SISO 1 cột: `canHaiAnten` trả nguyên `rx`, `lech == 0` | Không phá SISO |
| C5 | T1 | Tích hợp `thu_mimo.m` với `rx1.dat` trễ hơn `rx0.dat` 30 mẫu (thư mục tạm): không lỗi/cảnh báo, BER = 0, EVM < 1% | Kịch bản bo thật |
| L1 | T2 | `nrParams().soCapLoc == 1` mặc định; kết quả `uocLuongKenh` khớp bản chưa lọc | Giữ nguyên bước cũ |
| L2 | T2 | Kênh phẳng, không nhiễu, `soCapLoc = 5`: `uocLuongKenh` đúng `AbsTol 1e-10` | Không méo kênh phẳng |
| L3 | T2 | Kênh phẳng, `H=[1 0.5;0.4 1]`, SNR 25 dB, 100 slot: EVM trung bình với `soCapLoc=5` ≤ 9,6% và < `soCapLoc=1` | Mục tiêu T2 |
| L4 | T2 | TDL-C 100 ns, SNR 25 dB, 100 slot: trung vị EVM với `soCapLoc=5` < `soCapLoc=1` | Lợi đa đường |
| L5 | T2 | SISO với `soCapLoc=5`: không lỗi và kết quả y như `soCapLoc=1` | SISO không đổi |

## File sẽ đổi / tạo mới

- `02_mo-phong/tham-so/nrParams.m` (thêm `nguongPreamble`, `soCapLoc`)
- `02_mo-phong/may-thu/dongBo.m` (trả thêm `dinh`)
- `02_mo-phong/may-thu/dongBoCFO.m` (trả thêm `dinh`)
- `02_mo-phong/may-thu/layKhungTuDong.m` (lọc đoạn có `dinh < nguong`, trả thêm `nBo`)
- `02_mo-phong/may-thu/giaiDong.m` (thêm `kq.nBoQua`)
- `02_mo-phong/may-thu/canHaiAnten.m` (mới)
- `02_mo-phong/may-thu/uocLuongKenh.m` (thêm lọc `movmean` theo `p.soCapLoc`)
- `07_lo-trinh-5-buoc/buoc-4_usrp-cap/thu_mimo.m` (gọi `canHaiAnten`, `soCapLoc=5`, in `nBoQua`, hỗ trợ `tenRef`)
- `07_lo-trinh-5-buoc/buoc-4_usrp-cap/thu_file.m` (in `nBoQua` nếu > 0)

## Kết quả đo thật (chạy `khao_sat_nang_cap_may_thu.m` ngày 13/12/2026)

- **T1 (SNR 25 dB, H = [1 0.5; 0.4 1], CFO 3 kHz):**
  - Lệch −60 / −30 / −10 / 0 / +10 / +30 / +60 mẫu: trước căn EVM luồng 1 \| 2 lần lượt là `790,8% | 1548,2%`, `44,5% | 93,1%`, `14,9% | 23,2%`, `11,2% | 10,8%`, `13,7% | 20,6%`, `35,5% | 73,1%`, `504,0% | 1009,8%`.
  - Sau `canHaiAnten`: đo đúng cả 9/9 mức lệch, EVM trở về `11,2% | 10,8%` ở mọi mức lệch (đạt ≤ 0,5 điểm % so với 0 mẫu).
- **T2 (SNR 25 dB, 100 slot):**
  - `soCapLoc = 1`: Phẳng TB 11,07%, TDL-C trung vị 15,90%, M5 0,0248%.
  - `soCapLoc = 3`: Phẳng TB 9,68%, TDL-C trung vị 13,89%, M5 0,0285%.
  - `soCapLoc = 5` (chọn): Phẳng TB **9,26%** (đạt ≤ 9,6%), TDL-C trung vị **13,48%**, M5 **0,0499%** (< 0,2%).
  - `soCapLoc = 9`: Phẳng TB 8,94%, TDL-C trung vị 14,35%, M5 0,2369%.
  - `soCapLoc = 15`: Phẳng TB 8,77%, TDL-C trung vị 18,84%, M5 1,2312%.
- **T3 (200 khung/nhóm, CFO ±3 kHz):**
  - Phẳng 25 / 15 / 10 / 5 dB: min `dinh` = 0,9965 / 0,9659 / 0,9007 / 0,7371.
  - TDL-C 15 / 10 dB: min `dinh` = 0,2095 / 0,1779.
  - Chỉ có nhiễu (2 cột): max `dinh` = 0,0182.
  - Bản ghi 3 vòng xen 2 khoảng lặng 40 000 mẫu: trước T3 sinh 6/19 slot rác lỗi nặng; sau T3 còn 0/14 slot lỗi nặng (bỏ qua 8 đoạn).
- Hình lưu tại `06_ket-qua/hinh/`: `so-do-khoi-may-thu-mimo.png`, `nangcap_t1_bu-lech-gio.png`, `nangcap_t2_loc-kenh.png`, `nangcap_t3_loai-slot-rac.png`.

## Thay đổi

- 13/12/2026: Đo TDL-C 100 ns + CFO ±3 kHz ở SNR 10 dB cho min `dinh` = 0,1951 (nhiễu thuần max = 0,0250), nên chốt `nguongPreamble = 0.15` thay cho 0,3 (đo không đa đường trong đề xuất).
- 13/12/2026: Sửa 3 chi tiết viết nhầm trong test mới (không nới yêu cầu): C2 dịch `nKhung - 25` làm khung sau của `rx2` trễ hơn `+25` mẫu chứ không phải `-25`; C5 tăng `nLap` từ 10 lên 12 khung để đủ 8 slot trọn vẹn sau khi cắt 30 mẫu đầu + 30 mẫu cuối; L2 nhân thêm `p.gPhat` và dốc pha `luiFFT` vì đầu vào qua `chuanHoaPhat` và `ofdmDemod`.
