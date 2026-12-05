# Testplan bước 2d – Lệch tần số (CFO), Schmidl-Cox

## Yêu cầu

- **CFO trong kênh:** `k.cfoHz = f` nhân tín hiệu thu với exp(j2πf·n/fs), n = 0, 1, ... tính từ mẫu đầu bản ghi. Áp sau đa đường và trễ, trước nhiễu (CFO sinh ở bộ trộn tần của máy thu; nhiễu nhiệt cộng sau).
- **Tầm CFO cần chịu:** |f| ≤ 14 kHz. Giới hạn lý thuyết của phương pháp là ±fs/(2L) = ±15 kHz (L = 256); để 1 kHz dự phòng vì ở sát ±15 kHz góc đo nhảy ±π.
- **Đồng bộ chịu CFO (Schmidl-Cox):** `[viTri, cfoHz] = dongBoCFO(rx, p)`.
  1. Tìm khung thô bằng tương quan giữa hai nửa preamble: P(d) = Σ conj(r(d+m))·r(d+m+L), m = 0..L−1; chọn d có M(d) = |P|²/R² lớn nhất (R = năng lượng nửa sau). M không phụ thuộc CFO vì CFO chỉ làm P quay pha.
  2. Ước lượng CFO = angle(P(d))·fs/(2πL).
  3. Bù CFO cho cả bản ghi, rồi tìm vị trí chính xác bằng `dongBo` của 2c.
  Nhiều anten: cộng P và R các anten.
- **Bù CFO:** `y = buCFO(x, f, fs)` nhân x với exp(−j2πf·n/fs), n từ 0. Ngược hẳn với CFO của kênh.
- **Độ chính xác:**
  - Không nhiễu, không đa đường: sai số CFO < 1 Hz.
  - AWGN 10 dB: sai số < 500 Hz mỗi lần, RMS < 200 Hz. Căn cứ: giới hạn Cramér-Rao σ = fs/(2πL)/√(L·SNR mẫu) ≈ 126 Hz ở 10 dB (SNR mỗi mẫu thời gian = 0.5625/0.1 = 7.5 dB).
  - TDL-C 10 dB: sai số < 1 kHz mỗi lần (fade làm preamble yếu hơn AWGN).
  - Vị trí khung có CFO: như 2c (đúng tuyệt đối khi không đa đường; −8..7 mẫu qua TDL-C).
- **Toàn chuỗi:** không nhiễu, CFO bất kỳ trong ±14 kHz: BER = 0 (QPSK). SNR 20 dB: BER có CFO ≤ 1.5 × BER không CFO.
- **Bù pha theo symbol (CPE):** CFO còn dư (40–200 Hz ở 20–10 dB) làm pha tăng tuyến tính theo symbol; LS chỉ đúng pha ở symbol DMRS. Sau ZF, `y = buPhaCPE(x, p)` bám pha từ symbol DMRS ra hai phía: mỗi symbol dự đoán góc theo đường thẳng qua góc 0 ở symbol DMRS, đo phần lệch φ = angle(Σ x·conj(x̂)) (x̂ là điểm QAM gần nhất), cập nhật độ dốc, rồi xoay ngược. Phải chịu được độ dốc tới ±0.2 rad/symbol (≈ ±450 Hz dư), tổng lệch ở symbol xa nhất vượt π/4. Không có xoay thì giữ nguyên.

## Bảng test

| ID | File | Kiểm tra | Căn cứ |
|---|---|---|---|
| R2 | `test_kenh.m` (thêm) | `k.cfoHz = f`, không nhiễu: rx = tx·exp(j2πfn/fs) đúng từng mẫu; f = 0 thì rx = tx | Mô hình CFO |
| B1 | `test_cfo.m` | `buCFO` sau CFO của kênh trả đúng tín hiệu gốc | Bù ngược |
| F1 | | Không nhiễu, không đa đường, f ∈ {−14, −5, 0, 3, 14} kHz: sai số CFO < 1 Hz, vị trí đúng tuyệt đối | Schmidl-Cox chính xác khi không nhiễu |
| F2 | | AWGN 10 dB, 100 lần, f ngẫu nhiên ±14 kHz: mỗi lần sai < 500 Hz, RMS < 200 Hz, vị trí đúng tuyệt đối | CRLB ≈ 126 Hz |
| F3 | | TDL-C + AWGN 10 dB, 100 lần, f ngẫu nhiên ±14 kHz: sai CFO < 1 kHz, vị trí lệch −8..7 | Kênh tĩnh không làm lệch CFO; vị trí như 2c |
| CP1 | `test_cfo.m` | Dữ liệu QPSK và 16QAM, pha trôi tuyến tính a·(l − lDMRS), a ngẫu nhiên ±0.2 rad/symbol, không nhiễu: `buPhaCPE` trả đúng dữ liệu gốc (≤ 1e-10) | Bù đúng pha trôi do CFO dư |
| CP2 | | Không xoay: `buPhaCPE` không đổi dữ liệu | Không làm hỏng khi không cần |
| E1 | `test_chuoi_buoc2d.m` | TDL + trễ + CFO ngẫu nhiên, không nhiễu, QPSK, 20 slot: BER = 0 | Bù đủ chính xác |
| E2 | | TDL + trễ, 20 dB, QPSK, 200 slot, cùng chuỗi ngẫu nhiên: BER (CFO ngẫu nhiên ±14 kHz, `dongBoCFO`) ≤ 1.5 × BER (không CFO, `dongBo`); nhánh có CFO dùng thêm `buPhaCPE` | CFO không làm tệ hơn nhiều |

## Thay đổi

- 05/12/2026, Nhật chốt: F3 nới từ 500 Hz lên 1 kHz (đo: RMS 247 Hz, lớn nhất 922 Hz qua TDL-C); E2 đo được 1.65 > 1.5 (biết đúng CFO thì ≈ 1.0, nên phần kém thêm là do CFO dư làm trôi pha). Nhật chọn thêm khối bù pha theo symbol `buPhaCPE` (test CP1, CP2), giữ yêu cầu E2 = 1.5.
- 05/12/2026: CP1 ban đầu dùng ±0.3 rad (đoán), vượt giới hạn 0.295 rad tính được cho 16QAM nên fail; Nhật đồng ý đổi thành ±0.25 rad.
- 05/12/2026 (Nhật cho tự làm tới cuối): bản `buPhaCPE` đầu đo độc lập từng symbol chỉ cải thiện rất ít (QPSK 12 dB: 8.6e-2 so với 5.0e-2 khi không CFO), vì CFO dư ~200 Hz làm góc ở symbol xa vượt π/4 và quyết định cứng nhận nhầm. Đổi sang bám pha theo đường thẳng từ symbol DMRS; CP1 đổi theo mô hình đúng của lỗi (pha trôi tuyến tính) thay vì góc độc lập mỗi symbol.
