# Giải thích 9 test mới của bước 2c

Yêu cầu gốc: `04_kiem-thu/testplan_buoc2c.md`. Cách đọc file test và các lệnh `verify...`: `buoc-1_mo-phong-thuan/tai-lieu/GIAI-THICH-TEST.md`, phần 1.

`runtests('04_kiem-thu')` chạy **47 test**: 24 của bước 1 và 2a, 14 của 2b, 9 của 2c. Tất cả qua (05/12/2026).

| Mã | Test | Kiểm tra |
|---|---|---|
| P1 | `test_dongbo/testCauTrucPreamble` | Dài 548; biên độ mọi mẫu 0.75; hai nửa giống nhau; CP đúng |
| P2 | `test_dongbo/testTuTuongQuanZC` | Tự tương quan vòng của z bằng 0 ở mọi độ trễ ≠ 0 |
| R1 | `test_kenh/testTreMau` | `k.treMau = d` chèn đúng d mẫu 0 ở đầu |
| S1 | `test_dongbo/testKhongNhieu` | Không nhiễu, không đa đường: đúng tuyệt đối 20/20 lần |
| S2 | `test_dongbo/testNhieu0dB` | AWGN 0 dB: đúng tuyệt đối 50/50 lần |
| S3 | `test_dongbo/testDaDuong` | TDL-C 10 dB: sai lệch trong −8..7, 100/100 lần |
| K1 | `test_dongbo/testCatKhungThieuMau` | Bản ghi thiếu mẫu: `catKhung` vẫn trả 7680 mẫu, đệm 0 |
| E1 | `test_chuoi_buoc2c/testKhongNhieu` | TDL + trễ, không nhiễu, QPSK: BER = 0 |
| E2 | `test_chuoi_buoc2c/testSoVoiBietViTri` | 20 dB: BER tự đồng bộ ≤ 1.05 × BER biết vị trí |

---

## `test_dongbo.m` – preamble và đồng bộ

### P1 – `testCauTrucPreamble`
```matlab
verifyEqual(tc, numel(pre), 548);
verifyEqual(tc, abs(pre), 0.75*ones(548,1), 'AbsTol', 1e-12);
verifyEqual(tc, pre(37:292), pre(293:548), 'AbsTol', 1e-12);
verifyEqual(tc, pre(1:36), pre(end-35:end), 'AbsTol', 1e-12);
```
Bốn dòng là bốn yêu cầu thiết kế: độ dài; biên độ không đổi 0.75 (để công suất bằng slot); hai nửa giống nhau (cho 2d); CP là bản sao của đuôi. Mỗi lỗi M5, M6, M7 trong thí nghiệm chỉ bị dòng tương ứng bắt.

### P2 – `testTuTuongQuanZC`
```matlab
r = ifft(fft(z) .* conj(fft(z)));
verifyLessThan(tc, max(abs(r(2:end))) / abs(r(1)), 1e-9);
```
- `ifft(fft(z).*conj(fft(z)))` là tự tương quan **vòng** (tính nhanh qua FFT). `r(1)` là độ trễ 0, `r(2:end)` là mọi độ trễ khác.
- Zadoff-Chu đúng thì mọi độ trễ khác 0 bằng 0 (chỉ còn sai số làm tròn, cỡ 1e-15). Ngưỡng 1e-9 rộng hơn sai số làm tròn nhiều nhưng vẫn bắt được mọi chuỗi không phải ZC.
- Bắt lỗi chọn u không nguyên tố cùng nhau với 256 (M4: u = 24 cho tỉ số 1.0).

### Hàm phụ `khungTre`
Tạo một khung [preamble; slot QPSK], đặt `k.treMau = d` ngẫu nhiên 0..2000, cho qua kênh. Trả `rx` và `d`. Vị trí đúng luôn là `d + 549`.

### S1 – `testKhongNhieu`
Kênh chỉ có trễ: `dongBo` phải trả đúng `d + 549` cả 20 lần. Bắt mọi lỗi tính chỉ số (M1 lệch 1 mẫu, M3 cộng thừa CP).

### S2 – `testNhieu0dB`
Như S1, thêm AWGN 0 dB, 50 lần, vẫn đúng tuyệt đối. Căn cứ: tương quan 512 mẫu có độ lợi 10·log10(512) ≈ 27 dB, nên đỉnh ở 0 dB vẫn cao hơn nhiễu khoảng 27 dB. Bài tự thử 3 cho thấy còn đúng 500/500 tới −10 dB.

### S3 – `testDaDuong`
```matlab
lech = dongBo(rx, p) - (d + 549);
verifyGreaterThanOrEqual(tc, lech, -p.luiFFT);
verifyLessThanOrEqual(tc, lech, 7);
```
TDL-C 10 dB, 100 lần, sai lệch phải trong **−8..7**.

**Vì sao không đòi đúng tuyệt đối:** đa đường làm đỉnh rơi vào tia mạnh nhất (GIAI-THICH-HINH, hình 2). Lệch trong −8..7 vô hại vì cửa sổ FFT vẫn nằm trong CP (GIAI-THICH-CODE mục 7).

**Lịch sử:** bản đầu đòi 0..7, dựa trên suy luận "đỉnh không thể rơi trước tia đầu". Chạy 1000 lần thì thấy lệch −1, −2 (do bộ lọc nội suy của kênh). Test vẫn qua nhờ seed `rng(32)` tình cờ không gặp trường hợp đó. Nhật chốt đổi thành −8..7 ngày 05/12/2026, để test không phụ thuộc may rủi của seed.

### K1 – `testCatKhungThieuMau`
```matlab
slot = catKhung(ones(100, 1), 50, p);
verifyEqual(tc, size(slot), [7680 1]);
verifyEqual(tc, slot(1:51), ones(51, 1));
verifyEqual(tc, slot(52:end), zeros(7629, 1));
```
Bản ghi 100 mẫu toàn 1, cắt từ mẫu 50: chỉ còn 51 mẫu thật (50..100). Kết quả phải đủ 7680 mẫu, 51 mẫu đầu giữ nguyên, 7629 mẫu sau là 0. Mô phỏng trường hợp đồng bộ bắt nhầm sát cuối bản ghi: chương trình không được dừng. Thêm sau thí nghiệm cài lỗi (Nhật đồng ý ngày 05/12/2026), vì lỗi M9 lọt qua mọi test cũ.

---

## `test_kenh.m` – R1 `testTreMau`
```matlab
for d = [0 1 137]
    rx = kenhTruyen(tx, struct('treMau', d));
    verifyEqual(tc, numel(rx), numel(tx) + d);
    verifyEqual(tc, rx(1:d), zeros(d, 1));
    verifyEqual(tc, rx(d+1:end), tx);
end
```
Ba giá trị: d = 0 (biên, phải như không có trễ), d = 1 (nhỏ nhất), d = 137 (bất kỳ). Kiểm độ dài, phần đầu là 0, phần sau đúng là `tx`. Bắt lỗi chèn 0 ở cuối thay vì ở đầu (M8).

---

## `test_chuoi_buoc2c.m` – toàn chuỗi

Hàm phụ `berDongBo(snr, nSlot, tuDongBo)`: chạy toàn chuỗi QPSK qua TDL-C + trễ ngẫu nhiên; `tuDongBo = false` thì dùng vị trí thật để so sánh.

### E1 – `testKhongNhieu`
TDL + trễ, không nhiễu, 20 slot: BER = 0. Tức là đồng bộ + LS đủ chính xác để không mất bit nào khi không có nhiễu (QPSK; khác 16QAM ở 2b, xem test B1 của 2b).

### E2 – `testSoVoiBietViTri`
```matlab
rng(34); b1 = berDongBo(20, 200, true);
rng(34); b0 = berDongBo(20, 200, false);
verifyLessThanOrEqual(tc, b1, 1.05 * b0);
```
Cùng seed cho hai cách, nên cùng bit, kênh, nhiễu, trễ. BER tự đồng bộ không được tệ hơn 5%. Đây là yêu cầu "đồng bộ không tốn SNR" viết thành test.

---

## Thí nghiệm cài lỗi

Cài 9 lỗi vào **bản sao** code, mỗi lần một lỗi, đặt bản sao lên đầu path, chạy 3 file test của 2c (`test_dongbo`, `test_kenh`, `test_chuoi_buoc2c`). Chạy thật trên MATLAB R2025a ngày 05/12/2026. Code thật không bị sửa.

| # | Lỗi cài vào | File | Test fail |
|---|---|---|---|
| M1 | Trả vị trí sớm 1 mẫu (`- 1`) | `dongBo.m` | S1, S2 |
| M2 | Bỏ `conj` trong bộ lọc phối hợp | `dongBo.m` | S1, S2, S3, E1, E2 |
| M3 | Cộng thừa CP vào vị trí (`+ cp`) | `dongBo.m` | S1, S2, S3, E1, E2 |
| M4 | Gốc ZC u = 24 | `taoPreamble.m` | P2, S1, S2, S3, E2 |
| M5 | Nửa sau là `conj(z)` thay vì z | `taoPreamble.m` | P1 |
| M6 | Bỏ hệ số biên độ 0.75 | `taoPreamble.m` | P1 |
| M7 | CP lấy 36 mẫu đầu thay vì cuối | `taoPreamble.m` | P1 |
| M8 | Chèn mẫu 0 ở cuối thay vì đầu | `kenhTruyen.m` | R1, S1, S2, S3 |
| M9 | Bỏ đệm 0 trong `catKhung` | `catKhung.m` | K1 |

### Rút ra gì

- **Cả 9 lỗi đều bị bắt** (lần chạy đầu 8/9; M9 lọt, nên thêm K1).
- **M1 (lệch 1 mẫu) chỉ bị S1, S2 bắt.** S3 không bắt vì −1 nằm trong −8..7; E1, E2 không bắt vì lệch 1 mẫu thật sự vô hại. Đây là lý do cần test không đa đường đòi đúng tuyệt đối: chỉ ở đó mới thấy lỗi tính chỉ số.
- **M5, M6, M7 chỉ bị P1 bắt.** Đồng bộ vẫn chạy tốt với các lỗi này (M5: tương quan với [z; conj(z)] vẫn ra đỉnh vì máy thu tạo cùng preamble lỗi). Nhưng chúng phá yêu cầu khác: M5 làm 2d không đo được CFO, M6 làm preamble mạnh hơn dữ liệu, M7 làm CP không còn tác dụng. Yêu cầu thiết kế không kiểm được bằng BER.
- **M9 chỉ bị K1 bắt.** Trước khi có K1, không test nào bắt được. `rx` hết ngay sau slot, nên đồng bộ muộn Δ mẫu thì `catKhung` thiếu Δ mẫu ở cuối. Nhưng `ofdmDemod` đọc sớm 8 mẫu (`luiFFT`), nên 8 mẫu cuối slot không bao giờ được đọc. Trong test, Δ tối đa vài mẫu (≤ 7), nên thiếu mẫu cũng không sao. Đệm 0 chỉ cần khi đồng bộ muộn hơn 8 mẫu, tức là khi **bắt nhầm** (như 2 lần ở 0 dB trong `chay_buoc2c.m`): không đệm thì `ofdmDemod` lỗi chỉ số và script dừng. Các test đồng bộ không tạo ra trường hợp này, nên cần K1 gọi thẳng `catKhung`.
