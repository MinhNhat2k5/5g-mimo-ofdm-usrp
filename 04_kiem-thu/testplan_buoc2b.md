# Testplan bước 2b – Kênh đa đường, DMRS, ước lượng kênh, cân bằng

Viết từ yêu cầu trước khi có code.

## Yêu cầu

- **Kênh đa đường theo 3GPP TR 38.901:** mô hình TDL-C, trải trễ (delay spread) 100 ns, kênh tĩnh trong 1 slot (Doppler 0), mỗi slot một mẫu kênh mới. Bật bằng `k.tdl` trong `kenhTruyen`. Tổng công suất các tia chuẩn hoá bằng 1, nên SNR trung bình giữ nguyên định nghĩa của bước 2a. Độ trễ do bộ lọc kênh được bù để kênh không tự thêm trễ (lệch thời gian là việc của bước 2c).
- **DMRS đúng chuẩn NR (TS 38.211, mục 7.4.1.1):** PDSCH mapping type A, DMRS type 1, một symbol, `dmrs-TypeA-Position = pos2` (symbol thứ 3, đếm từ 1), không có DMRS phụ, 2 nhóm CDM không chứa dữ liệu. Hệ quả: DMRS ở symbol 3, các sóng mang con 1, 3, 5, ..., 287 (đếm từ 1), 144 ô; cả symbol 3 không chở dữ liệu; còn 288 × 13 = 3744 ô dữ liệu.
- **Ước lượng kênh:** LS tại ô DMRS, nội suy tuyến tính theo tần số, giữ nguyên theo thời gian (kênh tĩnh trong slot).
- **Cân bằng:** ZF trên từng ô (SISO).
- **Hiệu năng:** với kênh biết trước hoàn toàn (perfect CSI), BER khớp lý thuyết Rayleigh. Với ước lượng LS, BER không tệ hơn perfect CSI quá 3 dB.

## Bảng test

| ID | File | Kiểm tra | Căn cứ |
|---|---|---|---|
| D1 | `test_dmrs.m` | `themDMRS(p,1)`: 144 ô DMRS, đều ở symbol 3, hàng 1, 3, ..., 287 | TS 38.211 DMRS type 1, pos2 |
| D2 | | 3744 ô dữ liệu, không trùng ô DMRS, không có ô nào ở symbol 3 | 2 nhóm CDM không chứa dữ liệu |
| D3 | | Ký hiệu DMRS có biên độ 1 (QPSK chuẩn hoá) | TS 38.211 mục 7.4.1.1.1 |
| D4 | | `layDuLieu(chenDMRS(x,p),p)` trả đúng `x`; lưới có DMRS đúng chỗ | Cặp ngược |
| H1 | `test_uocluongkenh.m` | Kênh phẳng hằng số h, không nhiễu: Ĥ = h ở mọi ô (sai ≤ 1e-10) | LS chính xác khi không nhiễu |
| H2 | | Kênh tuyến tính theo tần số, không nhiễu: Ĥ đúng ở mọi ô (sai ≤ 1e-10) | Nội suy tuyến tính chính xác với hàm tuyến tính |
| C1 | | `canBang` ZF với H đúng, không nhiễu: trả đúng ký hiệu dữ liệu | ZF là nghịch đảo |
| T1 | `test_kenh.m` (thêm) | `k.tdl` bật: kích thước giữ nguyên, tín hiệu bị thay đổi | Kênh có tác dụng |
| T2 | | Công suất ra trung bình qua 200 mẫu kênh ≈ công suất vào (lệch ≤ 10%) | Chuẩn hoá công suất tia |
| T3 | | Hai lần gọi cho hai mẫu kênh khác nhau | Mỗi slot một mẫu kênh |
| T4 | | Kênh không tự thêm trễ: tương quan chéo giữa ra và vào lớn nhất ở độ trễ 0..7 mẫu | Bù trễ bộ lọc; tia xa nhất ≈ 6.6 mẫu |
| B1 | `test_chuoi_buoc2b.m` | TDL, không nhiễu, ước lượng LS, 200 slot: BER < 10⁻⁵ (QPSK, 16QAM) | CP 36 mẫu > trải trễ ≈ 7 mẫu. Không đòi BER = 0: ở ô kênh gần bằng 0, nội suy tuyến tính có thể sai đủ để lật bit 16QAM (đo được ~1.3×10⁻⁶). Nhật chốt ngưỡng 10⁻⁵ ngày 05/12/2026 |
| B2 | | QPSK, SNR 20 dB, perfect CSI: BER / lý thuyết Rayleigh trong [0.6, 1.4] | `berfading`, phân tập 1 |
| B3 | | QPSK, SNR 20 dB, ước lượng LS: BER ≤ 1.2 × BER perfect CSI ở 17 dB | Mất tối đa 3 dB do ước lượng |

Dung sai B2 rộng vì kênh pha-đinh: số mẫu kênh độc lập ít hơn nhiều so với số bit.
