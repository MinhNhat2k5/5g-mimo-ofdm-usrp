# Giải thích 9 test mới của bước 2d

Yêu cầu gốc: `04_kiem-thu/testplan_buoc2d.md` (cuối file có mục "Thay đổi": ghi lại mọi lần sửa yêu cầu và lý do). Cách đọc file test: `buoc-1_mo-phong-thuan/tai-lieu/GIAI-THICH-TEST.md`, phần 1.

`runtests('04_kiem-thu')` chạy **56 test**: 24 của bước 1 và 2a, 14 của 2b, 9 của 2c, 9 của 2d. Tất cả qua (05/12/2026).

| Mã | Test | Kiểm tra |
|---|---|---|
| R2 | `test_kenh/testCFO` | `k.cfoHz` nhân đúng exp(j2πfn/fs) từng mẫu; f = 0 không đổi |
| B1 | `test_cfo/testBuCFO` | `buCFO` là phép ngược của CFO trong kênh |
| F1 | `test_cfo/testKhongNhieu` | Không nhiễu, 5 giá trị CFO trong ±14 kHz: sai < 1 Hz, vị trí đúng |
| F2 | `test_cfo/testNhieu10dB` | AWGN 10 dB, 100 lần: mỗi lần sai < 500 Hz, RMS < 200 Hz, vị trí đúng |
| F3 | `test_cfo/testDaDuong` | TDL-C 10 dB, 100 lần: sai < 1 kHz, vị trí −8..7 |
| CP1 | `test_cfo/testBuPhaCPE` | Pha trôi tuyến tính tới ±0.2 rad/symbol, QPSK và 16QAM: bù đúng tuyệt đối |
| CP2 | `test_cfo/testKhongXoay` | Không trôi pha: `buPhaCPE` không đổi dữ liệu |
| E1 | `test_chuoi_buoc2d/testKhongNhieu` | TDL + trễ + CFO, không nhiễu, QPSK: BER = 0 |
| E2 | `test_chuoi_buoc2d/testSoVoiKhongCFO` | 20 dB: BER có CFO ≤ 1.5 × BER không CFO |

---

## `test_kenh.m` – R2 `testCFO`
```matlab
for f = [0 -14e3 2.5e3]
    rx = kenhTruyen(tx, struct('cfoHz', f, 'fs', p.fs));
    verifyEqual(tc, rx, tx .* exp(1j*2*pi*f*n/p.fs), 'AbsTol', 1e-12);
end
```
So từng mẫu với công thức. f = 0 kiểm "thiếu lỗi thì không đổi"; −14 kHz kiểm dấu âm và biên tầm. Bắt lỗi D1 (ngược dấu).

## `test_cfo.m`

### Hàm phụ `khungCFO(p, k, f)`
Tạo [preamble; slot QPSK], trễ ngẫu nhiên 0..2000, CFO f. Vị trí đúng luôn là `d + 549`.

### B1 – `testBuCFO`
Tín hiệu ngẫu nhiên 1000 mẫu qua CFO của kênh rồi `buCFO` cùng f: phải ra đúng tín hiệu gốc (1e-9). Đảm bảo `buCFO` và kênh dùng cùng quy ước n và dấu. Bắt D1, D7.

### F1 – `testKhongNhieu`
f ∈ {−14, −5, 0, 3, 14} kHz, không nhiễu. Sai số < 1 Hz và vị trí đúng tuyệt đối. Không nhiễu thì Schmidl-Cox phải chính xác (chỉ còn sai số làm tròn). Test này phát hiện lỗi chuẩn hoá E2² (sai 8 Hz ở f = 3 kHz) khi viết code.

### F2 – `testNhieu10dB`
```matlab
verifyLessThan(tc, max(abs(loi)), 500);
verifyLessThan(tc, sqrt(mean(loi.^2)), 200);
```
Giới hạn Cramér-Rao ở 10 dB là 126 Hz. RMS < 200 Hz: không tệ hơn giới hạn quá 1.6 lần. Mỗi lần < 500 Hz ≈ 4σ. Đo được RMS 120 Hz. Test này phát hiện lỗi đỉnh giả ở L−1 mẫu đầu (sai tới 27 kHz) khi viết code.

### F3 – `testDaDuong`
Như F2 qua TDL-C. Ngưỡng 1 kHz (không phải 500 Hz): kênh fade làm preamble tới yếu hơn. Đo: RMS 247 Hz, lớn nhất 922 Hz. Ngưỡng ban đầu 500 Hz fail 10/100 lần; Nhật chốt nới thành 1 kHz. **Lưu ý:** 922 Hz khá sát 1 kHz; đổi seed có thể làm test này hỏng.

### CP1 – `testBuPhaCPE`
```matlab
a = 0.4*rand - 0.2;
goc = a * ((1:p.nSym).' - lDMRS);
y = buPhaCPE(x .* exp(1j*goc(l)), p);
verifyEqual(tc, y, x, 'AbsTol', 1e-10);
```
Pha trôi tuyến tính, góc 0 ở symbol DMRS, như CFO dư thật. Độ dốc tới ±0.2 rad/symbol (≈ ±450 Hz dư), ở symbol 14 lệch tới 2.2 rad. Chạy cả QPSK và 16QAM. Không nhiễu thì phải bù đúng tuyệt đối.

**Lịch sử:** bản đầu của CP1 cho mỗi symbol một góc độc lập ±0.3 rad. Fail vì 16QAM chỉ chịu được 0.295 rad (điểm góc (3,3)/√10 xoay quá 16.9° thì sang ô bên cạnh). Sau đó phát hiện cách đo độc lập từng symbol không giúp được BER (GIAI-THICH-CODE mục 5.3), nên đổi `buPhaCPE` sang bám đường thẳng và CP1 sang mô hình đúng của lỗi (pha trôi tuyến tính).

### CP2 – `testKhongXoay`
16QAM không xoay: phải giữ nguyên. Bắt lỗi khối bù pha tự làm hỏng dữ liệu khi không cần.

## `test_chuoi_buoc2d.m`

Hàm phụ `berCFO(snr, nSlot, coCFO)`: chuỗi đầy đủ qua TDL-C + trễ. `coCFO = true`: CFO ngẫu nhiên ±14 kHz, máy thu `dongBoCFO` + `buCFO` + `buPhaCPE`. `false`: không CFO, máy thu của 2c. CFO luôn được rút ngẫu nhiên kể cả khi không dùng, để hai nhánh cùng chuỗi ngẫu nhiên.

### E1 – `testKhongNhieu`
20 slot, không nhiễu: BER = 0. Bắt mọi lỗi làm bù sai hẳn (D2, D3, D6, D7).

### E2 – `testSoVoiKhongCFO`
20 dB, 200 slot, cùng seed: BER có CFO ≤ 1.5 × không CFO. Trước khi có `buPhaCPE`, tỉ lệ là 1.65 (fail); biết đúng CFO thì ≈ 1.0. Nhật chọn thêm khối bù pha và giữ yêu cầu 1.5.

---

## Thí nghiệm cài lỗi

Cài 9 lỗi vào bản sao code, mỗi lần một lỗi, chạy 5 file test (`test_cfo`, `test_kenh`, `test_chuoi_buoc2d`, `test_dongbo`, `test_chuoi_buoc2c`). Chạy thật ngày 05/12/2026.

| # | Lỗi cài vào | File | Test fail |
|---|---|---|---|
| D1 | CFO của kênh ngược dấu | `kenhTruyen.m` | R2, B1, F1, F2, F3 |
| D2 | Đổi góc ra Hz sai 2 lần (`pi*L` thay `2*pi*L`) | `dongBoCFO.m` | F1, F2, F3, E1, E2 |
| D3 | Bỏ `conj` trong P | `dongBoCFO.m` | F1, F2, F3, E1, E2 |
| D4 | Không bỏ L−1 mẫu đầu | `dongBoCFO.m` | F2, F3, E2 |
| D5 | Chuẩn hoá E2² như bài báo gốc | `dongBoCFO.m` | F1, F3 |
| D6 | Không bù CFO trước `dongBo` | `dongBoCFO.m` | F1, F2, F3, E1, E2 |
| D7 | `buCFO` sai dấu | `buCFO.m` | B1, F1, F2, F3, E1, E2 |
| D8 | Bỏ cập nhật độ dốc (đo độc lập từng symbol) | `buPhaCPE.m` | CP1 |
| D9 | Không xoay ngược | `buPhaCPE.m` | CP1, E2 |

### Rút ra gì
- **Cả 9 lỗi đều bị bắt.**
- **D4 không bị F1 bắt:** không nhiễu thì vùng trước khung toàn 0, M = 0/eps nhỏ, không có đỉnh giả. Chỉ khi có nhiễu (F2) mới lộ. Giống bài học của 2b: test có nhiễu và không nhiễu bắt các lỗi khác nhau.
- **D5 chỉ lệch vài Hz đến vài trăm Hz**, nên không làm BER hỏng (E1, E2 qua). Chỉ test đòi độ chính xác CFO (F1 < 1 Hz) mới bắt được.
- **D8 chỉ bị CP1 bắt.** Ở 20 dB, CFO dư nhỏ (~40 Hz) nên đo độc lập vẫn đủ, E2 qua. Hỏng ở 12 dB (BER 8.6×10⁻² so với 5.8×10⁻²) nhưng không có test chuỗi ở 12 dB. CP1 với độ dốc lớn bắt được.
