# Giải thích 12 test mới của bước 2f

Yêu cầu gốc: `04_kiem-thu/testplan_buoc2f.md` (cuối file có mục "Thay đổi"). Cách đọc file test: `buoc-1_mo-phong-thuan/tai-lieu/GIAI-THICH-TEST.md`, phần 1.

`runtests('04_kiem-thu')` chạy **75 test**: 63 của bước 1–2e, 12 của 2f. Tất cả qua (06/12/2026).

| Mã | Test | Kiểm tra |
|---|---|---|
| D5 | `test_mimo/testDMRS2Cong` | DMRS 2 cổng: cùng ô, symbol 3, OCC [+1, −1], nData = 3744 |
| M1 | `test_mimo/testOFDM2Anten` | OFDM mỗi anten một cột; khứ hồi 2 anten đúng |
| M2 | `test_mimo/testTaoKhung` | Preamble chỉ anten 1 (mặc định; preamble hai anten kiểm ở test T1–T3 của bước 4), slot chia √2; SISO như cũ |
| M3 | `test_mimo/testCongSuat` | Tổng công suất 2 anten = SISO (±2%) |
| M4 | `test_mimo/testUocLuongPhang` | Kênh phẳng 2x2: ước lượng đúng tuyệt đối cả 4 hệ số |
| M5 | `test_mimo/testUocLuongTDL` | TDL-C 2x2 không nhiễu: sai số < 0.2% |
| M6 | `test_mimo/testZF` | H ngẫu nhiên từng ô, không nhiễu: ZF và MMSE(σ² = 0) ra đúng x |
| M7 | `test_mimo/testMMSE` | 0 dB: MSE(MMSE) < MSE(ZF) |
| M8 | `test_mimo/testCPE2Lop` | Bù pha trôi 0.2 rad/symbol trên 2 lớp |
| E1 | `test_chuoi_buoc2f/testKhongNhieu` | Toàn chuỗi 2x2 không nhiễu: BER = 0 với ZF và MMSE |
| E2 | `test_chuoi_buoc2f/testMat3dB` | Kênh đơn vị: BER MIMO(s) ≈ BER SISO(s − 3 dB) |
| E3 | `test_chuoi_buoc2f/testMMSETotHon` | TDL-C 15 dB: BER MMSE ≤ ZF |

---

## `test_mimo.m`

### Hàm phụ
- `kyHieu2Lop(M)`: ký hiệu QAM ngẫu nhiên `[nData x 2]` và `p` 2 lớp.
- `oNgauNhien(sigma2)`: mỗi ô dữ liệu một H 2x2 Rayleigh **khác nhau**, Y = H·x + nhiễu. H khác nhau từng ô để chắc `canBang` không lẫn ô này với ô khác.

### D5 – `testDMRS2Cong`
```matlab
w = repmat([1; -1], 72, 1);
verifyEqual(tc, p.symDMRS(:,2), p.symDMRS(:,1) .* w, 'AbsTol', 1e-12);
```
Kiểm tra 5G Toolbox cho đúng điều chuẩn ghi, vì `uocLuongKenh` dựa vào đúng mẫu [+1, −1] này.

### M1 – `testOFDM2Anten`
Đặt `p.luiFFT = 0` vì lùi FFT làm quay pha, khứ hồi chỉ khớp khi không lùi (như O1 của bước 1). **Lịch sử:** bản đầu quên dòng này nên fail; lỗi ở test, đã ghi trong testplan.

### M2, M3 – khung và công suất
M2 so từng mẫu: 548 mẫu đầu anten 2 phải bằng 0. M3 cộng công suất 2 anten trên 200 khung, so với SISO cùng ký hiệu lớp 1.

### M4 – `testUocLuongPhang`
Y dựng tay: Y_r = G(r,1)·lưới lớp 1 + G(r,2)·lưới lớp 2, G ngẫu nhiên. Kênh phẳng thì giả thiết "bằng nhau trên cặp ô" đúng hoàn toàn, nên phải ra đúng G (1e-10). Đặt `p.luiFFT = 0` vì Y dựng tay không qua `ofdmDemod`, không có dốc pha.

### M5 – `testUocLuongTDL`
Đáp ứng thật tính độc lập với code: DFT của `tt.cir(:, t, r)` tại 288 sóng mang con, tính cả `luiFFT`, nhân 1/√2. So trên ô dữ liệu. **Test này phát hiện lỗi thật** khi viết 2f: không bỏ dốc pha thì sai 1.19% (xem GIAI-THICH-CODE 4.3).

### M6, M7 – cân bằng
M6: không nhiễu thì ZF phải đúng tuyệt đối, MMSE với σ² = 0 cũng thế. M7: 20 lần x 3744 ô ở 0 dB, tổng sai số bình phương MMSE phải nhỏ hơn ZF, đúng định nghĩa của MMSE.

### M8 – `testCPE2Lop`
Cả hai lớp xoay 0.2·(l − 3) rad. Không nhiễu nên phải bù đúng tuyệt đối.

## `test_chuoi_buoc2f.m`

Hàm phụ `chayMIMO(k, nSlot, kieu, p)`: toàn chuỗi 2x2 với trễ 0..2000 và CFO ±14 kHz ngẫu nhiên, trả số bit lỗi.

### E1
20 slot, TDL-C + DAC + trễ + CFO, không nhiễu. Chạy cả ZF và MMSE (σ² = 0 khi không nhiễu).

### E2 – `testMat3dB`
Kênh đơn vị, AWGN 10 dB, 100 slot, vị trí biết trước. H ước lượng = I/√2, ZF nhân √2 nên nhiễu mỗi lớp gấp đôi: tương đương SISO ở 10 − 3.01 dB. Cho lệch ±20–25% vì ước lượng LS hai bên có nhiễu khác nhau đôi chút.

### E3 – `testMMSETotHon`
TDL-C 2x2, 15 dB, 100 slot, cùng seed cho hai kiểu cân bằng.

---

## Thí nghiệm cài lỗi

Cài 10 lỗi vào bản sao code, mỗi lần một lỗi, chạy `test_mimo` và `test_chuoi_buoc2f`. Chạy thật ngày 06/12/2026.

| # | Lỗi cài vào | File | Test fail |
|---|---|---|---|
| L1 | h₂ = (z_a **+** z_b)/2 (sai dấu OCC) | `uocLuongKenh.m` | M4, M5, E1, E2 |
| L2 | Không bỏ dốc pha `luiFFT` | `uocLuongKenh.m` | M5, E1, E2 |
| L3 | Gán ước lượng ở ô a thay vì giữa cặp | `uocLuongKenh.m` | E1 |
| L4 | MMSE quên σ² (thành ZF) | `canBang.m` | M7 |
| L5 | Chuyển vị thường `.'` thay chuyển vị liên hợp `'` | `canBang.m` | M6, E1, E2 |
| L6 | Không chia √2 | `taoKhung.m` | M2, M3, M5, E2 |
| L7 | Preamble phát cả 2 anten | `taoKhung.m` | M2 |
| L8 | Bù pha chỉ đo trên lớp 1 | `buPhaCPE.m` | **(không test nào)** |
| L9 | `ofdmDemod` lấy cột 1 cho mọi anten | `ofdmDemod.m` | M1, M5, E1, E2 |
| L10 | `ofdmMod` lấy lớp 1 cho mọi anten | `ofdmMod.m` | M1, M5, E1, E2 |

### Rút ra gì
- **9/10 lỗi bị bắt.**
- **L8 lọt, và đó không hẳn là lỗi:** CFO dư làm hai lớp quay cùng một góc, nên đo trên lớp 1 vẫn ra đúng góc, chỉ dùng một nửa số ô (ít chính xác hơn khi nhiễu lớn). M8 không nhiễu nên không phân biệt được. Không thêm test vì khác biệt chỉ là độ chính xác, không phải đúng/sai.
- **L3 chỉ bị E1 bắt:** lệch 1 sóng mang con làm sai số nhỏ, M5 (< 0.2%) vẫn qua; nhưng toàn chuỗi có CFO và DAC thì đủ để sinh vài bit lỗi. Kênh phẳng (M4) không thấy vì nội suy hằng số thì gán ở đâu cũng vậy.
- **L4 chỉ bị M7 bắt:** E3 cho phép bằng nhau (≤), mà MMSE quên σ² chính là ZF nên BER bằng hệt. Cần test so MSE trực tiếp như M7.
- **L7 chỉ bị M2 bắt:** phát preamble cả 2 anten không làm hỏng đồng bộ, còn tốt hơn (bài tự thử 2). Chỉ test kiểm đúng yêu cầu thiết kế mới thấy.
