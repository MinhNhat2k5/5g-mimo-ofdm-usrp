# Giải thích 14 test mới của bước 2b

Yêu cầu gốc: `04_kiem-thu/testplan_buoc2b.md`. Cách đọc file test và các lệnh `verify...`: `buoc-1_mo-phong-thuan/tai-lieu/GIAI-THICH-TEST.md`, phần 1.

`runtests('04_kiem-thu')` hiện chạy **46 test**: 24 của bước 1 và 2a, 14 của 2b, 8 của 2c (đã viết sẵn). Tất cả qua.

| Mã | Test | Kiểm tra |
|---|---|---|
| D1 | `test_dmrs/testViTriDMRS` | 144 ô DMRS ở symbol 3, hàng 1, 3, ..., 287 |
| D2 | `test_dmrs/testViTriDuLieu` | 3744 ô dữ liệu, không trùng DMRS, không ở symbol 3 |
| D3 | `test_dmrs/testBienDoDMRS` | DMRS có biên độ 1 |
| D4 | `test_dmrs/testChenLay` | `chenDMRS` rồi `layDuLieu` trả đúng dữ liệu |
| H1 | `test_uocluongkenh/testKenhPhang` | Kênh hằng số, không nhiễu: ước lượng đúng tuyệt đối |
| H2 | `test_uocluongkenh/testKenhTuyenTinh` | Kênh tuyến tính theo tần số: ước lượng đúng tuyệt đối |
| C1 | `test_uocluongkenh/testCanBangZF` | ZF với H đúng trả đúng dữ liệu |
| T1 | `test_kenh/testTDLCoTacDung` | Bật TDL thì tín hiệu bị thay đổi, kích thước giữ nguyên |
| T2 | `test_kenh/testTDLCongSuat` | Trung bình 200 mẫu kênh: công suất ra ≈ vào |
| T3 | `test_kenh/testTDLMoiLanKhac` | Mỗi lần gọi một mẫu kênh khác |
| T4 | `test_kenh/testTDLKhongThemTre` | Kênh không tự thêm trễ (đỉnh tương quan ở 0..7 mẫu) |
| B1 | `test_chuoi_buoc2b/testKhongNhieu` | TDL, không nhiễu, LS, 200 slot: BER < 10⁻⁵ |
| B2 | `test_chuoi_buoc2b/testBietKenh` | Biết kênh, QPSK 20 dB: BER khớp lý thuyết Rayleigh (±40%) |
| B3 | `test_chuoi_buoc2b/testUocLuongLS` | LS ở 20 dB không tệ hơn biết kênh ở 17 dB (tổn thất ≤ 3 dB) |

---

## `test_dmrs.m` – DMRS đúng chuẩn

### D1 – `testViTriDMRS`
```matlab
[k, l] = ind2sub([p.nSC p.nSym], double(p.idxDMRS));
verifyEqual(tc, numel(p.idxDMRS), 144);
verifyEqual(tc, unique(l), 3);
verifyEqual(tc, sort(k), (1:2:287).');
```
- `ind2sub` đổi chỉ số tuyến tính thành (hàng k, cột l).
- `unique(l)` phải đúng bằng 3: mọi ô DMRS ở symbol 3 (= `dmrs-TypeA-Position pos2` của chuẩn, đếm từ 0 là symbol 2).
- `sort(k)` phải là 1, 3, 5, ..., 287: DMRS type 1, cổng 1000 chiếm sóng mang con chẵn khi đếm từ 0 (TS 38.211: k = 4n + 2k' + Δ, với Δ = 0).
- **Vì sao test này cần dù đã dùng hàm chuẩn của MathWorks:** để chắc **cấu hình** ta đưa vào hàm là đúng. Đặt nhầm `DMRSTypeAPosition = 3` thì hàm vẫn chạy bình thường, chỉ là sai chuẩn. Test bắt được (xem thí nghiệm, lỗi 1).

### D2 – `testViTriDuLieu`
```matlab
verifyEqual(tc, numel(p.idxData), 3744);
verifyEmpty(tc, intersect(p.idxData, p.idxDMRS));
verifyFalse(tc, any(l == 3));
```
- 3744 = 288 × 13: cả symbol 3 không chở dữ liệu.
- `intersect` tìm phần tử chung của hai danh sách; phải rỗng, tức không ô nào vừa là dữ liệu vừa là DMRS.
- Không ô dữ liệu nào ở symbol 3. Bắt lỗi đặt `NumCDMGroupsWithoutData = 1`: khi đó ô lẻ ở symbol 3 bị dùng cho dữ liệu, sai với cấu hình đã chọn (lỗi 7).

### D3 – `testBienDoDMRS`
DMRS là ký hiệu QPSK chuẩn hoá: (±1 ± j)/√2, biên độ 1. Nếu biên độ sai, ước lượng LS vẫn chia đúng (vì chia cho đúng giá trị đã biết), nhưng công suất DMRS khác dữ liệu sẽ làm sai cách tính SNR.

### D4 – `testChenLay`
Đặt dữ liệu ngẫu nhiên vào lưới, lấy lại phải ra đúng. Kiểm thêm: lưới 288 × 14, ô DMRS có đúng giá trị DMRS.

---

## `test_uocluongkenh.m` – ước lượng và cân bằng

Hàm phụ `luoiMau()` tạo một lưới có dữ liệu QPSK và DMRS.

### H1 – `testKenhPhang`
```matlab
h = 0.6 - 0.8j;
H = uocLuongKenh(h * g, p);
verifyEqual(tc, H, h * ones(p.nSC, p.nSym), 'AbsTol', 1e-10);
```
Kênh nhân mọi ô với cùng số phức h = 0.6 − 0.8j (biên độ 1, xoay −53°). Không nhiễu thì LS cho đúng h ở mọi ô DMRS, nội suy giữa các giá trị bằng nhau vẫn là h. Bắt lỗi quên chia cho X (lỗi 6).

### H2 – `testKenhTuyenTinh`
```matlab
hk = linspace(0.5+0.2j, 1.2-0.7j, p.nSC).';
H = uocLuongKenh(hk .* g, p);
verifyEqual(tc, H, repmat(hk, 1, p.nSym), 'AbsTol', 1e-10);
```
- Kênh thay đổi **tuyến tính** theo tần số, từ 0.5 + 0.2j ở sóng mang con 1 đến 1.2 − 0.7j ở sóng mang con 288.
- Nội suy tuyến tính **chính xác tuyệt đối** với hàm tuyến tính, kể cả ngoại suy ở ô 288. Nên ước lượng phải đúng ở mọi ô, không chỉ ô DMRS.
- Bắt lỗi dùng nội suy khác (`'nearest'`, lỗi 2) hoặc quên ngoại suy ở mép.

### C1 – `testCanBangZF`
H ngẫu nhiên khác nhau ở mỗi sóng mang con; nhân vào lưới rồi ZF với đúng H phải trả lại đúng dữ liệu. Bắt lỗi viết nhầm phép nhân thay vì chia (lỗi 4).

---

## `test_kenh.m` – 4 test kênh đa đường

Hàm phụ `cauHinhTDL()` tạo `k` với TDL-C 100 ns.

### T1 – `testTDLCoTacDung`
Bật TDL thì `rx` khác `tx` rõ rệt (`norm(rx − tx) > 0.1·norm(tx)`) và cùng kích thước. Bắt lỗi quên gọi kênh hoặc gọi mà không dùng kết quả.

### T2 – `testTDLCongSuat`
```matlab
for i = 1:200
    pRa(i) = mean(abs(kenhTruyen(tx, cauHinhTDL())).^2);
end
verifyEqual(tc, mean(pRa), mean(abs(tx).^2), 'RelTol', 0.1);
```
Từng mẫu kênh có thể làm tín hiệu mạnh lên hay yếu đi, nhưng **trung bình** qua 200 mẫu kênh, công suất ra phải bằng công suất vào. Đây là điều kiện để "SNR trung bình" có nghĩa giống bước 2a. Dung sai 10% vì 200 mẫu kênh Rayleigh vẫn có sai số thống kê vài phần trăm.

### T3 – `testTDLMoiLanKhac`
Hai lần gọi phải cho hai kết quả khác nhau. Bắt lỗi quên `reset(ch)`: khi đó mọi slot dùng cùng một kênh, và đường BER chỉ phản ánh một mẫu kênh duy nhất.

### T4 – `testTDLKhongThemTre`
```matlab
[c, lag] = xcorr(rx, tx, 20);
[~, iMax] = max(abs(c));
verifyGreaterThanOrEqual(tc, lag(iMax), 0);
verifyLessThanOrEqual(tc, lag(iMax), 7);
```
`xcorr` tìm độ trễ mà `rx` giống `tx` nhất. Kênh đã bù trễ bộ lọc thì đỉnh rơi vào tia mạnh nhất, trong khoảng 0..7 mẫu. Không bù thì đỉnh ở khoảng 7..14 mẫu. Bắt lỗi 5.

---

## `test_chuoi_buoc2b.m` – toàn chuỗi

Hàm phụ `berTDL(M, snr, nSlot, kieuUocLuong)` chạy toàn chuỗi; `kieuUocLuong` là `'LS'` hoặc `'biet'` (dùng `dapUngTanSo`).

### B1 – `testKhongNhieu`
```matlab
for M = [4 16]
    verifyLessThan(tc, berTDL(M, Inf, 200, 'LS'), 1e-5);
end
```
TDL không nhiễu, LS, 200 slot (1.5 triệu bit QPSK, 3 triệu bit 16QAM): BER < 10⁻⁵.

**Vì sao không đòi BER = 0:** phiên bản đầu của test đòi BER = 0 với 20 slot, và qua được nhờ seed cố định. Khi chạy 200 slot 16QAM thì có 4 bit lỗi trên 3 triệu bit (≈ 1.3×10⁻⁶). Nguyên nhân: ở ô fade sâu, nội suy tuyến tính sai tới 27%, đủ đẩy điểm 16QAM sang ô bên cạnh. Đây là giới hạn thật của LS + nội suy tuyến tính, không phải lỗi code. Ngưỡng 10⁻⁵ do Nhật chốt ngày 05/12/2026. 200 slot để ngưỡng có nghĩa: 3 triệu bit × 10⁻⁵ = 30 bit, trong khi đo được 4.

**Vẫn bắt được lỗi thật:** đã chạy lại thí nghiệm cài lỗi với ngưỡng mới. B1 vẫn fail với cả 5 lỗi mà nó bắt được trước đây (lỗi 2, 3, 4, 5, 6 ở bảng cuối file).

### B2 – `testBietKenh`
```matlab
ber = berTDL(4, 20, 400, 'biet');
lt = berfading(20 - 10*log10(2), 'qam', 4, 1);
verifyGreaterThan(tc, ber/lt, 0.6);
verifyLessThan(tc, ber/lt, 1.4);
```
Biết kênh hoàn hảo thì BER phải khớp lý thuyết Rayleigh. Dung sai ±40% rộng vì kênh 100 ns chỉ có khoảng 2 dải tần độc lập mỗi slot: 400 slot ≈ 800 mẫu kênh độc lập, sai số thống kê khoảng 10–15%.

### B3 – `testUocLuongLS`
```matlab
berLS   = berTDL(4, 20, 400, 'LS');
berBiet = berTDL(4, 17, 400, 'biet');
verifyLessThanOrEqual(tc, berLS, 1.2 * berBiet);
```
LS ở 20 dB không được tệ hơn biết kênh ở 17 dB (thêm 20% dung sai thống kê). Tức là ước lượng kênh tốn **không quá 3 dB**, đúng như lý thuyết LS trên một ô (xem GIAI-THICH-HINH, hình 1).

---

## Thí nghiệm cài lỗi

Cài 7 lỗi vào **bản sao** code, mỗi lần một lỗi, chạy lại 46 test. Chạy thật trên MATLAB R2025a ngày 05/12/2026. Code thật không bị sửa.

| # | Lỗi cài vào | File | Test fail (của 2b) |
|---|---|---|---|
| 1 | DMRS ở symbol 4: `DMRSTypeAPosition = 3` | `themDMRS.m` | D1, D2 |
| 2 | Nội suy `'nearest'` thay `'linear'` | `uocLuongKenh.m` | H2, B1 |
| 3 | Không lùi cửa sổ FFT: `luiFFT = 0` | `themDMRS.m` | B1 (và E1 của 2c) |
| 4 | ZF nhân với `conj(H)` thay vì chia cho H | `canBang.m` | C1, B1 |
| 5 | Không bù trễ bộ lọc kênh | `kenhTruyen.m` | T4, B1, B2 |
| 6 | LS quên chia cho giá trị DMRS | `uocLuongKenh.m` | H1, H2, B1, B3 |
| 7 | Cho dữ liệu vào ô lẻ của symbol DMRS: `NumCDMGroupsWithoutData = 1` | `themDMRS.m` | D2 |

### Rút ra gì

- **Cả 7 lỗi đều bị bắt.**
- **Lỗi 1 và 7 chỉ bị test DMRS bắt**, không test BER nào phát hiện. DMRS ở symbol 4 hay dữ liệu chen vào symbol 3 vẫn cho hệ thống chạy tốt, chỉ là **không còn đúng chuẩn NR**. Đây là lý do cần test riêng cho vị trí DMRS: yêu cầu "đúng chuẩn" không thể kiểm bằng BER.
- **Lỗi 3** chỉ lộ ra khi không có nhiễu (B1): có nhiễu thì phần rò nhỏ bị nhiễu che. Test không nhiễu bắt được lỗi mà test có nhiễu bỏ sót.
- **Lỗi 4** (nhân `conj(H)`): với QPSK thì BER gần đúng, vì nhân `conj(H)` xoay điểm về đúng góc, chỉ sai biên độ, mà QPSK không mang thông tin ở biên độ. Với 16QAM thì hỏng. B1 bắt được nhờ chạy cả 16QAM.
