# Giải thích 7 test mới của bước 2e

Yêu cầu gốc: `04_kiem-thu/testplan_buoc2e.md` (cuối file có mục "Thay đổi"). Cách đọc file test: `buoc-1_mo-phong-thuan/tai-lieu/GIAI-THICH-TEST.md`, phần 1.

`runtests('04_kiem-thu')` chạy **63 test**: 56 của các bước trước, 7 của 2e. Tất cả qua (05/12/2026).

| Mã | Test | Kiểm tra |
|---|---|---|
| A1 | `test_kenh/testCatDAC` | 5 mẫu chọn sẵn: trong ±1 giữ nguyên; I, Q vượt ±1 bị chặn riêng |
| A2 | `test_kenh/testCatDACTruocKenh` | DAC áp trước đa đường |
| N1 | `test_dac/testHeSo` | `p.gPhat` = 0.5; `chuanHoaPhat` = 0.5·tx |
| N2 | `test_dac/testKhongCat` | 200 khung 16QAM sau chuẩn hoá: dưới 0.1% mẫu có |I| hoặc |Q| > 1 |
| N3 | `test_dac/testCatGayMeo` | Không co qua DAC: EVM ≥ 5%; có co: EVM < 1% |
| E1 | `test_chuoi_buoc2e/testKhongNhieu` | Toàn chuỗi 2b–2e, không nhiễu, QPSK: BER = 0 |
| E2 | `test_chuoi_buoc2e/testMatSNR` | BER(co + DAC, 15 dB) ≤ 1.1 × BER(không co, 15 + 20·log10(0.5) dB) |

---

## `test_kenh.m`

### A1 – `testCatDAC`
```matlab
tx = [0.3+0.4j; 1.5-0.3j; -2+3j; -0.99-1.01j; 1+1j];
verifyEqual(tc, rx, [0.3+0.4j; 1-0.3j; -1+1j; -0.99-1j; 1+1j]);
```
Mỗi mẫu kiểm một trường hợp:
- 0.3 + 0.4j: trong ±1, giữ nguyên.
- 1.5 − 0.3j: chỉ I vượt, chỉ I bị chặn (Q giữ −0.3). Bắt lỗi cắt theo |x| (X1): cắt theo |x| sẽ đổi cả Q.
- −2 + 3j: cả hai vượt, ra −1 + 1j (pha đổi từ 124° thành 135°: cắt I/Q riêng **không** giữ pha).
- −0.99 − 1.01j: vượt rất ít ở Q, I sát biên nhưng trong.
- 1 + 1j: đúng biên, giữ nguyên (kiểm ≤ chứ không phải <).

### A2 – `testCatDACTruocKenh`
Cùng seed, so `kenhTruyen(tx, {TDL, catDAC})` với `kenhTruyen(cắt(tx), {TDL})`. Phải bằng nhau. Nếu DAC đặt sau đa đường thì khác. Tín hiệu nhân 3 để chắc chắn có mẫu bị cắt.

## `test_dac.m`

### N1 – `testHeSo`
Kiểm giá trị đã chốt và phép nhân. Bắt X5, X6, X7.

### N2 – `testKhongCat`
200 khung 16QAM, seed 51. Đếm mẫu có |I| hoặc |Q| > 1 sau co; tỉ lệ phải dưới 0.1% (đo khoảng 0.03%).

**Lịch sử:** bản đầu đòi "không mẫu nào vượt" với g = 0.35; fail vì có khung đỉnh 3.20. Đổi g = 0.30 thì qua. Sau khi hình 3 cho thấy 0.30 tốn quá nhiều SNR, Nhật đổi g = 0.5 và N2 thành "dưới 0.1%".

### N3 – `testCatGayMeo`
Hàm phụ `evmQuaDAC`: 50 khung 16QAM qua DAC (không kênh, không nhiễu), LS + ZF, tính EVM. Không co phải ≥ 5% (đo 10.6%): chứng minh cắt gây méo thật, tức là DAC trong mô phỏng có tác dụng. Có co phải < 1% (đo 0.54%). Bắt X4 (quên cắt): khi đó EVM không co chỉ còn 0.46%.

## `test_chuoi_buoc2e.m`

### E1 – `testKhongNhieu`
Toàn bộ máy phát và máy thu đến 2e: chuẩn hoá, DAC, TDL-C, trễ, CFO ±14 kHz, `dongBoCFO`, `buCFO`, LS, ZF, `buPhaCPE`. 20 slot QPSK không nhiễu: BER = 0. Kiểm 2e không phá gì của các bước trước.

### E2 – `testMatSNR`
```matlab
rng(54); b1 = berAWGN(15, true);
rng(54); b0 = berAWGN(15 + 20*log10(0.5), false);
verifyLessThanOrEqual(tc, b1, 1.1 * b0);
```
- Cùng seed nên cùng bit và cùng các số `randn` của nhiễu.
- Nhánh 1: thu cắt(0.5·tx) + σ₁·w. Nhánh 0: thu tx + σ₀·w, với σ₀ = σ₁/0.5. Nếu không mẫu nào bị cắt thì nhánh 0 đúng bằng nhánh 1 chia 0.5, mà LS + ZF không đổi khi nhân cả tín hiệu thu với một hằng số: BER bằng nhau tuyệt đối. (Bản g = 0.30 kiểm đúng điều này.)
- Với g = 0.5 có cắt hiếm, nên cho phép kém hơn 10%. Đo: 1.269×10⁻² so với 1.268×10⁻² (tỉ lệ 1.001).
- SNR 15 dB (SNR thật 9 dB) để có đủ lỗi bit; ở 20 dB (thật 14 dB) QPSK gần như không lỗi.
- `verifyGreaterThan(tc, b0, 0)`: phải có lỗi bit, nếu không thì "bằng nhau" là 0 = 0, không chứng minh gì.

---

## Thí nghiệm cài lỗi

Cài 7 lỗi vào bản sao code, chạy `test_kenh`, `test_dac`, `test_chuoi_buoc2e`. Chạy thật ngày 05/12/2026.

| # | Lỗi cài vào | File | Test fail |
|---|---|---|---|
| X1 | Cắt theo \|x\| thay vì I, Q riêng | `kenhTruyen.m` | A1, A2 |
| X2 | Ngưỡng cắt 1.2 | `kenhTruyen.m` | A1, A2 |
| X3 | Chỉ cắt phần thực | `kenhTruyen.m` | A1, A2 |
| X4 | Bỏ hẳn DAC | `kenhTruyen.m` | A1, A2, N3 |
| X5 | `chuanHoaPhat` không co | `chuanHoaPhat.m` | N1, N2, N3 |
| X6 | g = 0.30 như bản trước | `nrParams.m` | N1, E2 |
| X7 | Chia theo đỉnh từng khung | `chuanHoaPhat.m` | N1, E2 |

### Rút ra gì
- **Cả 7 lỗi đều bị bắt.**
- **Lỗi mô hình DAC (X1–X3) chỉ bị A1, A2 bắt**, không test chuỗi nào: với g = 0.5 rất ít mẫu chạm ngưỡng, nên cắt sai kiểu cũng không lộ ra ở BER. Cần test riêng cho kênh.
- **X6 (g = 0.30) bị E2 bắt** vì 0.30 làm SNR thấp hơn mức E2 so sánh (mất 10.5 thay vì 6.0 dB).
- **X7 (chia theo đỉnh) không bị N2 bắt** vì không cắt; chỉ N1 và E2 bắt, do công suất phát mỗi khung khác nhau làm SNR khác.
- Chưa có lỗi cài cho thứ tự DAC trong kênh (A2); công cụ cài lỗi chỉ thay một đoạn liền, không dời được khối code.
