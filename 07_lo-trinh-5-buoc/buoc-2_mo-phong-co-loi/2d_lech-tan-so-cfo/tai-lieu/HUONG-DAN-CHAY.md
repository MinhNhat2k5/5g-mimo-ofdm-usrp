# Hướng dẫn chạy bước 2d – Lệch tần số (CFO), Schmidl-Cox, bù pha theo symbol

Đã chạy thử ngày 05/12/2026 trên MATLAB R2025a: 56/56 test qua. Với CFO ngẫu nhiên ±14 kHz, máy thu tìm đúng khung, ước lượng CFO sát giới hạn lý thuyết, và từ 18 dB trở lên BER gần bằng khi không có CFO.

Tài liệu khác của bước 2d, cùng thư mục:
- [GIAI-THICH-CODE.md](GIAI-THICH-CODE.md): CFO trong kênh, `dongBoCFO`, `buCFO`, `buPhaCPE`.
- [GIAI-THICH-HINH.md](GIAI-THICH-HINH.md): đọc 3 hình kết quả.
- [GIAI-THICH-TEST.md](GIAI-THICH-TEST.md): 9 test mới và thí nghiệm cài lỗi.
- [NGUON-GOC-THAM-SO.md](NGUON-GOC-THAM-SO.md): ±14 kHz, L = 256, ngưỡng test... lấy từ đâu.

---

## 1. Bước 2d làm gì

Máy phát và máy thu mỗi bên có một bộ dao động riêng. Hai bộ không bao giờ chạy đúng cùng tần số; chênh lệch đó là **CFO** (carrier frequency offset). Bo N210 dùng dao động TCXO sai số khoảng 2.5 ppm; ở 2.45 GHz là khoảng ±6 kHz mỗi bo (dự định lúc làm 2d; nay bo chạy 144 MHz, chỉ khoảng ±0.36 kHz).

CFO làm tín hiệu thu **quay pha liên tục** theo thời gian: mẫu thứ n bị nhân với exp(j2πf·n/fs). Hậu quả:
- Đồng bộ của 2c hỏng: quay pha trong 512 mẫu làm tương quan triệt tiêu (đo: đúng 200/200 tới 7.5 kHz, chỉ 4/200 ở 10 kHz, 0/200 ở 15 kHz).
- Pha mỗi symbol OFDM lệch dần, LS chỉ đo đúng pha ở symbol DMRS.
- CFO lớn còn làm các sóng mang con rò sang nhau (ICI).

Bước 2d thêm CFO vào kênh, và 3 khối vào máy thu:

```
... kênh: đa đường → trễ → CFO (MỚI) → nhiễu
máy thu: dongBoCFO (MỚI, thay dongBo) → buCFO (MỚI) → catKhung → OFDM⁻¹ → LS → ZF → buPhaCPE (MỚI) → QAM⁻¹
```

| Khối mới | Làm gì |
|---|---|
| **`dongBoCFO`** (Schmidl-Cox) | So nửa đầu preamble với nửa sau. CFO chỉ làm tích của hai nửa quay cùng một góc, không triệt tiêu, nên vẫn tìm được khung; góc đó cho ra CFO |
| **`buCFO`** | Quay ngược pha cả bản ghi theo CFO đã ước lượng |
| **`buPhaCPE`** | Bù phần pha còn trôi do CFO dư (vài chục đến vài trăm Hz), bám từ symbol DMRS ra hai phía |

**Câu hỏi bước 2d trả lời:**
1. Ước lượng CFO chính xác đến đâu, so với giới hạn lý thuyết?
2. Sau bù, BER kém hơn khi không có CFO bao nhiêu?

---

## 2. File của bước 2d

### File mới

| File | Để làm gì |
|---|---|
| `02_mo-phong/may-thu/dongBoCFO.m` | Schmidl-Cox: tìm khung thô + ước lượng CFO, rồi bù và gọi `dongBo` |
| `02_mo-phong/may-thu/buCFO.m` | Nhân với exp(−j2πf·n/fs) |
| `02_mo-phong/may-thu/buPhaCPE.m` | Bù pha trôi theo symbol, quyết định cứng + bám đường thẳng |
| `07_.../2d_lech-tan-so-cfo/chay_buoc2d.m` | Script chạy: vẽ 3 hình |
| `04_kiem-thu/testplan_buoc2d.md`, `test_cfo.m`, `test_chuoi_buoc2d.m` | Testplan và test (viết trước code) |

### File cũ có sửa

| File | Sửa gì | Có phá bước trước không |
|---|---|---|
| `kenhTruyen.m` | Thêm `k.cfoHz` (cần `k.fs`) | Không: thiếu hoặc bằng 0 thì như 2c |
| `test_kenh.m` | Thêm test R2 | Test cũ giữ nguyên |

---

## 3. Cách chạy

```matlab
cd 'E:\HUST\ET4240E - Truyen Thong Vo Tuyen\Project'
startup
runtests('04_kiem-thu')                                                                  % 56 test, tất cả phải qua
run('07_lo-trinh-5-buoc/buoc-2_mo-phong-co-loi/2d_lech-tan-so-cfo/chay_buoc2d.m')         % khoảng 5 phút
```

---

## 4. Kết quả đúng phải thấy

### 4.1. Command Window (trích)

```
AWGN  SNR 10 dB: sai số CFO RMS  137.3 Hz, lớn nhất    347 Hz
AWGN  SNR 20 dB: sai số CFO RMS   42.7 Hz, lớn nhất    133 Hz
TDL   SNR 10 dB: sai số CFO RMS  197.0 Hz, lớn nhất    870 Hz
TDL   SNR  0 dB: sai số CFO RMS 4441.5 Hz, lớn nhất  26178 Hz
QPSK   SNR 12 dB: BER không CFO 5.50e-02 | chỉ SC 9.60e-02 | SC + bù pha 6.13e-02
QPSK   SNR 18 dB: BER không CFO 1.16e-02 | chỉ SC 1.97e-02 | SC + bù pha 1.20e-02
16QAM  SNR 24 dB: BER không CFO 1.33e-02 | chỉ SC 1.92e-02 | SC + bù pha 1.33e-02
```
- **AWGN: sai số CFO sát giới hạn Cramér-Rao** (126 Hz ở 10 dB, 40 Hz ở 20 dB).
- **TDL-C kém hơn AWGN khoảng 1.3–1.5 lần từ 10 dB trở lên**: khi kênh fade, năng lượng preamble tới máy thu nhỏ hơn.
- **TDL-C ở 0 và 5 dB hỏng hẳn** (RMS vài kHz): có lần bắt nhầm khung hoặc góc nhảy ±π.
- **Bù pha theo symbol cần thiết:** không có nó, QPSK 18 dB kém 1.7 lần; có nó, chỉ kém 1.03 lần. Từ 24 dB trở lên, bằng hẳn khi không có CFO.

### 4.2. Hình (trong `06_ket-qua/hinh/`)

| File | Phải thấy |
|---|---|
| `buoc2d_schmidl-cox.png` | Trên: tương quan của 2c ở CFO 12 kHz bắt nhầm đỉnh phụ (sai 256 mẫu). Dưới: M có một đỉnh rộng ở đúng chỗ, CFO ước lượng 11954 Hz (đúng 12000) |
| `buoc2d_sai-so-cfo.png` | Đường AWGN bám đường Cramér-Rao; đường TDL-C ở trên, vọt lên ở 0–5 dB |
| `buoc2d_ber-cfo.png` | Đường "SC + bù pha" (×) gần trùng "không CFO" (○) từ 18 dB; "chỉ SC" (△) kém rõ ở 12–24 dB |

---

## 5. Điều kiện đạt bước 2d

| Yêu cầu | Kết quả |
|---|---|
| Tất cả test qua | Đạt: 56/56 |
| Chịu CFO ±14 kHz | Đạt: test F1–F3 |
| AWGN 10 dB: sai số CFO RMS < 200 Hz | Đạt: 137 Hz (hình 2), 120 Hz (test F2) |
| BER có CFO ≤ 1.5 × không CFO ở 20 dB | Đạt: test E2; hình 3 cho 1.03 lần ở 18 dB |

## 6. Điều cần biết (giới hạn của bước 2d)

1. **Tầm ±15 kHz là cứng.** CFO 15.5 kHz bị đo thành −14.5 kHz (lệch đúng 30 kHz = fs/L), máy thu bù sai, BER hỏng (bài tự thử 1).
2. **Ở SNR thấp qua TDL-C (≤ 5 dB), ước lượng CFO hỏng thường xuyên.** Hệ thống lúc đó BER đã trên 10⁻¹ nên không phải khâu yếu nhất.
3. **Ở 12 dB còn kém khoảng 1.1 lần (QPSK), 1.2 lần (16QAM)** so với không CFO: nhiều quyết định cứng sai làm bù pha kém chính xác. Chuẩn NR giải quyết bằng PT-RS (ô tham chiếu pha đã biết); chưa làm.
4. **Kênh tĩnh, CFO không đổi trong khung.** Bo thật có nhiễu pha (phase noise) thay đổi nhanh; để bước 4–5 đo.

## 7. Tự thử để hiểu

**Bài 1 – CFO vượt tầm.** Trong MATLAB, tạo một khung không nhiễu, trễ 700 mẫu, CFO lần lượt 14.9, 15.5, 20 kHz, gọi `[viTri, fHat] = dongBoCFO(rx, p)`.
> **Đáp án** (đã chạy thử): 14.9 kHz → fHat = 14900, vị trí đúng. 15.5 kHz → fHat = −14500; 20 kHz → fHat = −10000: đều lệch đúng 30 kHz, vì góc đo được chỉ nằm trong (−π, π]. Vị trí cũng lệch 41 mẫu: sau khi bù sai còn dư 30 kHz, mà với chuỗi Zadoff-Chu, lệch tần số làm đỉnh tương quan dời theo thời gian.

**Bài 2 – Bỏ bù pha theo symbol.** So đường "chỉ SC" và "SC + bù pha" trong hình 3.
> **Đáp án** (số của `chay_buoc2d.m`): QPSK 18 dB: 1.97×10⁻² không bù pha, 1.20×10⁻² có bù pha, 1.16×10⁻² khi không CFO. 16QAM 24 dB: 1.92×10⁻², 1.33×10⁻², 1.33×10⁻². CFO dư chỉ vài chục Hz nhưng tích luỹ qua 1 ms đủ làm hỏng nhiều bit.

**Bài 3 – Có CFO nhỏ mà không bù.** Chỉ dùng `viTri` của `dongBoCFO`, bỏ `buCFO` và `buPhaCPE`, TDL-C 24 dB, QPSK, 100 slot.
> **Đáp án** (đã chạy thử): CFO 100 Hz → BER 5.3×10⁻³ (không CFO ≈ 3.8×10⁻³); 500 Hz → 0.35; 1000 Hz → 0.54. Chỉ 500 Hz (3% khoảng cách sóng mang con) đã làm pha trôi 2π·500·0.7 ms ≈ 2.2 rad tới symbol xa nhất: hỏng hoàn toàn. Đó là lý do phải bù CFO dù rất nhỏ.
