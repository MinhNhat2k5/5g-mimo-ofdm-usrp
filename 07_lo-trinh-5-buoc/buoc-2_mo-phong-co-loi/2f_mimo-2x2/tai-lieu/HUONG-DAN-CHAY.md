# Hướng dẫn chạy bước 2f – MIMO 2x2, ghép kênh không gian, ZF và MMSE

Đã chạy thử ngày 05/12/2026 trên MATLAB R2025a: 75/75 test qua. Hai lớp dữ liệu độc lập qua kênh TDL-C 2x2 (kèm DAC, trễ, CFO ±14 kHz) được tách đúng; MIMO chở gấp đôi số bit mỗi slot, BER chỉ kém SISO khoảng 1.5 lần; MMSE tốt hơn ZF 7–13%.

Tài liệu khác của bước 2f, cùng thư mục:
- [GIAI-THICH-CODE.md](GIAI-THICH-CODE.md): `taoKhung`, DMRS 2 cổng, ước lượng kênh 2x2, ZF/MMSE.
- [GIAI-THICH-HINH.md](GIAI-THICH-HINH.md): đọc 2 hình kết quả.
- [GIAI-THICH-TEST.md](GIAI-THICH-TEST.md): 12 test mới và thí nghiệm cài lỗi.
- [NGUON-GOC-THAM-SO.md](NGUON-GOC-THAM-SO.md): 1/√2, OCC, ngưỡng test... lấy từ đâu.

---

## 1. Bước 2f làm gì

Từ 2a tới 2e hệ thống là SISO: 1 anten phát, 1 anten thu. Bước 2f dùng **2 anten phát, 2 anten thu** và phát **hai luồng dữ liệu khác nhau cùng lúc, cùng tần số** (ghép kênh không gian). Mỗi anten thu nhận **tổng** của hai luồng:

```
y1 = h11·x1 + h12·x2 + n1
y2 = h21·x1 + h22·x2 + n2        (mỗi ô tài nguyên một hệ 2 phương trình, 2 ẩn)
```

Máy thu phải (1) biết 4 hệ số kênh h_rt, (2) giải hệ để tách x1, x2.

```
máy phát: QAM → chenDMRS (2 lớp, DMRS 2 cổng) → taoKhung (MỚI: OFDM từng anten, ×1/√2, preamble anten 1) → chuanHoaPhat
kênh:     DAC → TDL-C 2x2 → trễ → CFO → nhiễu (mỗi anten thu)
máy thu:  dongBoCFO (cộng 2 anten) → buCFO → catKhung → OFDM⁻¹ từng anten → uocLuongKenh 2x2 (MỚI) → canBang ZF/MMSE (MỚI) → buPhaCPE (2 lớp) → QAM⁻¹
```

| Khối mới / sửa | Làm gì |
|---|---|
| **`taoKhung`** | Ghép preamble (chỉ anten 1) với slot OFDM của từng anten, chia 1/√2 để tổng công suất bằng SISO |
| **`uocLuongKenh` 2x2** | Hai cổng DMRS cùng ô, phân biệt bằng mã OCC [+1, −1]: cộng/trừ hai ô liền kề tách được h của từng anten phát |
| **`canBang` ZF / MMSE** | Giải hệ 2x2 mỗi ô. ZF: x = H⁻¹y. MMSE: x = (HᴴH + σ²I)⁻¹Hᴴy |

**Câu hỏi bước 2f trả lời:**
1. Tách được 2 luồng không, và trả giá bao nhiêu so với SISO?
2. MMSE hơn ZF bao nhiêu?

---

## 2. File của bước 2f

### File mới

| File | Để làm gì |
|---|---|
| `02_mo-phong/may-phat/taoKhung.m` | Preamble + slot, 1 hoặc nhiều anten |
| `07_.../2f_mimo-2x2/chay_buoc2f.m` | Script chạy: vẽ 2 hình |
| `04_kiem-thu/testplan_buoc2f.md`, `test_mimo.m`, `test_chuoi_buoc2f.m` | Testplan và test (viết trước code) |

### File cũ có sửa

| File | Sửa gì | Có phá bước trước không |
|---|---|---|
| `ofdmMod.m` | Lưới 3D → mỗi anten một cột | Không: lưới 2D như cũ |
| `ofdmDemod.m` | Nhiều cột → lưới 3D | Không: 1 cột như cũ |
| `uocLuongKenh.m` | Nhánh `p.nLop == 2` | Không: SISO giữ cách 2b |
| `canBang.m` | Thêm MMSE, nhánh MIMO, tham số `sigma2` | Không: gọi 4 tham số như cũ vẫn chạy |
| `buPhaCPE.m` | Nhận x nhiều cột, đo góc chung | Không |

`kenhTruyen.m`, `themDMRS.m`, `dongBoCFO.m` đã hỗ trợ nhiều anten từ trước, không sửa.

---

## 3. Cách chạy

```matlab
cd 'E:\HUST\ET4240E - Truyen Thong Vo Tuyen\Project'
startup
runtests('04_kiem-thu')                                                       % 75 test, tất cả phải qua
run('07_lo-trinh-5-buoc/buoc-2_mo-phong-co-loi/2f_mimo-2x2/chay_buoc2f.m')     % khoảng 5 phút
```

---

## 4. Kết quả đúng phải thấy

### 4.1. Command Window (trích)

```
SISO ZF    SNR 25 dB: BER 4.19e-02
SISO ZF    SNR 30 dB: BER 1.37e-02
MIMO ZF    SNR 25 dB: BER 6.69e-02
MIMO ZF    SNR 30 dB: BER 2.50e-02
MIMO MMSE  SNR 25 dB: BER 5.96e-02
MIMO MMSE  SNR 30 dB: BER 2.21e-02
```
(SNR là "SNR khi g = 1"; SNR thật thấp hơn 6.0 dB do co g = 0.5, như 2e.)

- **MIMO chở 2 lần số bit** (2 x 3744 ký hiệu 16QAM mỗi slot), BER kém SISO 1.4–1.8 lần ở 25–30 dB (MMSE 1.4–1.6, ZF 1.6–1.8).
- **MMSE tốt hơn ZF 7–13%** ở mọi SNR (ví dụ 30 dB: 2.21e-2 so với 2.50e-2).

### 4.2. Hình (trong `06_ket-qua/hinh/`)

| File | Phải thấy |
|---|---|
| `buoc2f_ber-zf-mmse.png` | Ba đường dốc xuống; MIMO ZF trên cùng, MIMO MMSE ngay dưới, SISO thấp nhất |
| `buoc2f_chom-sao-zf-mmse.png` | 16 cụm rõ ở cả hai; ZF có nhiều điểm văng xa hơn MMSE (BER lớp 1: 8.5e-3 so với 7.3e-3) |

---

## 5. Điều kiện đạt bước 2f

| Yêu cầu | Kết quả |
|---|---|
| Tất cả test qua | Đạt: 75/75 |
| Không nhiễu, toàn chuỗi 2x2: BER = 0 (ZF và MMSE) | Đạt: test E1 |
| Kênh đơn vị: mỗi lớp mất đúng 3 dB do chia công suất | Đạt: test E2 |
| MMSE không kém ZF | Đạt: test E3, M7; hình 1 |

## 6. Điều cần biết (giới hạn của bước 2f)

1. **Ước lượng kênh 2x2 kém SISO khoảng 6 lần** (sai số 0.017% so với 0.003% khi không nhiễu): lấy trung bình 2 ô coi kênh phẳng trên 2 sóng mang con. Vẫn nhỏ hơn nhiễu rất nhiều (−38 dB).
2. **Phải bỏ dốc pha do lùi FFT trước khi lấy trung bình.** Không bỏ thì sai số 1.14% (lớn hơn 68 lần), vì lùi 8 mẫu làm pha quay ~0.2 rad trên cặp ô. Đây là lỗi tìm ra khi viết 2f (testplan, mục "Thay đổi").
3. **Preamble chỉ ở anten 1 không phải cách tốt nhất:** phát cả 2 anten thì CFO chính xác hơn (bài tự thử 2). Bước 2f giữ một anten để các kết quả đã đo không đổi; bước 4 phát ở cả hai anten (`p.preambleMoiAnten = true`).
4. **MMSE cần biết σ².** Mô phỏng biết chính xác; bo thật phải ước lượng (ví dụ từ phần dư ở ô DMRS). σ² sai 10 lần thì MMSE kém hơn cả ZF (bài tự thử 3).
5. **Không tiền mã hoá, không phản hồi kênh.** Lớp i luôn ra anten i. Khi kênh gần suy biến (hai anten giống nhau), cả hai lớp cùng hỏng.
6. **Một bo N210 chỉ phát được 1 luồng.** Từ 12/12/2026 có hai bo, MIMO 2x2 thật làm ở [bước 4](../../../buoc-4_usrp-cap/tai-lieu/HUONG-DAN-CHAY.md), dùng lại máy phát và máy thu của 2f.

## 7. Tự thử để hiểu

**Bài 1 – Bỏ bù dốc pha trong ước lượng 2x2.** Trong `uocLuongKenh.m`, đặt `doc = ones(size(p.scIdx));`, đo sai số ước lượng không nhiễu qua TDL-C (như test M5) trên nhiều kênh.
> **Đáp án** (đã chạy, 200 kênh): sai số trung bình 1.14%, lớn nhất 1.43% (có bù: 0.017%, 0.08%; SISO 0.003%). Test M5 fail. Lùi FFT 8 mẫu nhân H với exp(−j2π·k·8/512): giữa hai ô DMRS cách 2 sóng mang con, pha quay 0.196 rad, nên z_a − z_b không còn bằng 2h₂ mà lẫn thêm phần của h₁.

**Bài 2 – Phát preamble cả 2 anten.** Sau `taoKhung` + `chuanHoaPhat`, gán `tx(1:548, 2) = tx(1:548, 1)`. TDL-C 2x2, 10 dB, 300 lần, CFO ±14 kHz.
> **Đáp án** (đã chạy): chỉ anten 1: vị trí đúng 300/300, sai số CFO RMS 272 Hz, lớn nhất 1044 Hz. Cả 2 anten: 300/300, RMS 181 Hz, lớn nhất 626 Hz. Tốt hơn, vì preamble mạnh thêm 3 dB; tổng h₁ + h₂ vẫn là một kênh Rayleigh nên không có triệt tiêu xấu hơn 1 anten.

**Bài 3 – MMSE với σ² sai.** 16QAM, TDL-C 2x2, SNR 30 dB (σ² thật = 10⁻³), 100 slot, biết vị trí khung, cho `canBang(..., 'MMSE', c·1e-3)`.
> **Đáp án** (đã chạy): c = 0 (tức ZF): 2.51e-2; c = 0.1: 2.44e-2; c = 1: **2.27e-2** (tốt nhất); c = 10: 4.76e-2; c = 100: 1.94e-1. Đặt σ² nhỏ quá chỉ mất lợi thế, về gần ZF; lớn quá thì MMSE co ký hiệu về 0 quá mức, 16QAM (biên độ có nghĩa) giải sai vòng trong/vòng ngoài.
