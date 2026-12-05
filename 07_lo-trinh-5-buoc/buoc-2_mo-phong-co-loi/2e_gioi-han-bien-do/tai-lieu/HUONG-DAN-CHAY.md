# Hướng dẫn chạy bước 2e – Giới hạn biên độ DAC ±1, chuẩn hoá ở máy phát

Đã chạy thử ngày 05/12/2026 trên MATLAB R2025a: 63/63 test qua. Co khung với g = 0.5 thì chỉ khoảng 0.03% mẫu bị cắt (méo không đáng kể); cái giá là SNR giảm 6.0 dB.

Tài liệu khác của bước 2e, cùng thư mục:
- [GIAI-THICH-CODE.md](GIAI-THICH-CODE.md): `k.catDAC`, `chuanHoaPhat`, `p.gPhat`.
- [GIAI-THICH-HINH.md](GIAI-THICH-HINH.md): đọc 3 hình kết quả.
- [GIAI-THICH-TEST.md](GIAI-THICH-TEST.md): 7 test mới và thí nghiệm cài lỗi.
- [NGUON-GOC-THAM-SO.md](NGUON-GOC-THAM-SO.md): ±1, g = 0.5... lấy từ đâu.

---

## 1. Bước 2e làm gì

Bo N210 nhận mẫu IQ dạng số thực, nhưng DAC chỉ biểu diễn được |I| ≤ 1 và |Q| ≤ 1. Mẫu vượt ra ngoài bị **chặn** ở ±1 (bão hoà). Đến bước 2d, mô phỏng chưa quan tâm điều này, trong khi khung của ta:
- có RMS 0.74 (công suất mỗi mẫu 0.5625 như thiết kế ở 2c);
- nhưng **đỉnh I/Q trung bình 2.16, lớn nhất 3.20**: OFDM cộng 288 sóng mang con, thỉnh thoảng nhiều sóng cùng pha tạo đỉnh cao gấp ~4 lần RMS (PAPR lớn).

Đưa thẳng khung này vào bo thì khoảng 10% số mẫu bị cắt, chòm sao 16QAM nhoè (EVM 10.6%).

Bước 2e thêm hiện tượng đó vào kênh và một khối ở máy phát:

```
MÁY PHÁT: ... → OFDM → [preamble; slot] → chuanHoaPhat (MỚI: × g = 0.5)
KÊNH:     catDAC (MỚI: chặn I, Q ở ±1) → đa đường → trễ → CFO → nhiễu
MÁY THU:  không đổi (LS coi g là một phần của kênh)
```

**Câu hỏi bước 2e trả lời:**
1. Co bao nhiêu thì không (hoặc hiếm khi) bị cắt?
2. Co thì mất gì, và co bao nhiêu là vừa?

---

## 2. File của bước 2e

### File mới

| File | Để làm gì |
|---|---|
| `02_mo-phong/may-phat/chuanHoaPhat.m` | Nhân khung với hệ số cố định `p.gPhat` |
| `07_.../2e_gioi-han-bien-do/chay_buoc2e.m` | Script chạy: vẽ 3 hình |
| `04_kiem-thu/testplan_buoc2e.md`, `test_dac.m`, `test_chuoi_buoc2e.m` | Testplan và test (viết trước code) |

### File cũ có sửa

| File | Sửa gì | Có phá bước trước không |
|---|---|---|
| `kenhTruyen.m` | Thêm `k.catDAC`, áp đầu tiên | Không: thiếu trường thì như 2d |
| `nrParams.m` | Thêm `p.gPhat = 0.5` | Không: chỉ dùng khi gọi `chuanHoaPhat` |
| `test_kenh.m` | Thêm A1, A2 | Test cũ giữ nguyên |

---

## 3. Cách chạy

```matlab
cd 'E:\HUST\ET4240E - Truyen Thong Vo Tuyen\Project'
startup
runtests('04_kiem-thu')                                                                  % 63 test, tất cả phải qua
run('07_lo-trinh-5-buoc/buoc-2_mo-phong-co-loi/2e_gioi-han-bien-do/chay_buoc2e.m')         % khoảng 4 phút
```

---

## 4. Kết quả đúng phải thấy

### 4.1. Command Window (trích)

```
Đỉnh I/Q mỗi khung (chưa co): trung bình 2.16, lớn nhất 2.86; RMS khung 0.74
g = 1.00: EVM 10.63% (-19.5 dB), BER không nhiễu 1.3e-05
g = 0.50: EVM 0.54% (-45.3 dB), BER không nhiễu 0.0e+00
SNR khi g=1: 30 dB, g = 0.30 (SNR thật 19.5 dB): BER 3.49e-02
SNR khi g=1: 30 dB, g = 0.50 (SNR thật 24.0 dB): BER 1.48e-02
SNR khi g=1: 30 dB, g = 1.00 (SNR thật 30.0 dB): BER 5.50e-03
```
- **Không co thì méo:** EVM 10.6%, có lỗi bit ngay cả khi không nhiễu. Co 0.5: EVM 0.54%, gần bằng sai số còn lại của LS + nội suy (0.46% khi không cắt chút nào).
- **Co thì mất SNR:** g = 0.5 là 20·log10(0.5) = −6.0 dB. Test E2: BER khi co + DAC ở 15 dB là 1.269×10⁻², không co ở 9 dB là 1.268×10⁻² (tỉ lệ 1.001): cắt hiếm gần như không thêm lỗi.
- **Vì sao 0.5 mà không 0.30:** qua TDL-C, 0.5 cho BER tốt hơn 0.30 khoảng 2.3 lần (1.48×10⁻² so với 3.49×10⁻² ở 30 dB).

### 4.2. Hình (trong `06_ket-qua/hinh/`)

| File | Phải thấy |
|---|---|
| `buoc2e_dinh-iq.png` | Đỉnh khung nằm trong 1.8..2.9; vạch g = 1 ở 1.0 (mọi khung bị cắt), g = 0.5 ở 2.0 (phần lớn khung có vài mẫu bị cắt), g = 0.30 ở 3.33 (không khung nào) |
| `buoc2e_chom-sao-dac.png` | g = 1: 16 đám nhoè; g = 0.5: 16 điểm gọn |
| `buoc2e_ber-theo-g.png` | Qua TDL-C, nhiễu cố định: BER **giảm dần khi g tăng tới 1** |

---

## 5. Điều kiện đạt bước 2e

| Yêu cầu | Kết quả |
|---|---|
| Tất cả test qua | Đạt: 63/63 |
| Sau chuẩn hoá dưới 0.1% mẫu vượt ±1 | Đạt: test N2 (đo khoảng 0.03%) |
| Toàn chuỗi 2b–2e không nhiễu: BER = 0 | Đạt: test E1 |
| Co g ⇔ mất 20·log10(g) dB, méo do cắt không đáng kể | Đạt: test E2 (tỉ lệ 1.001) |

## 6. Điều cần biết (giới hạn của bước 2e) – quan trọng

1. **g = 0.5 là điểm giữa.** Hình 3: qua TDL-C với nhiễu cố định, BER còn tốt hơn nữa khi g = 0.7 hoặc 1 (cắt 1–10% mẫu), vì fading lấn át méo do cắt. Trên AWGN ở SNR cao thì g ≈ 0.5 là tốt nhất (bài tự thử 3). Nhật chốt g = 0.5 ngày 05/12/2026 (bản trước dùng 0.30, không bao giờ cắt nhưng mất 10.5 dB).
2. **Không chọn g lớn hơn vì:** cắt làm phổ tràn ra ngoài băng (phát xạ ra kênh bên cạnh), mô phỏng này không đo; bo thật còn có khuếch đại sau DAC. Khi lên bo (bước 4) nên đo phổ và EVM thật rồi chỉnh g.
3. **Chưa giảm PAPR** (cắt và lọc, tone reservation...). Đó là cách lấy lại phần lớn 6.0 dB; ngoài phạm vi đề tài.
4. **Đỉnh khung có đuôi dài:** 500 khung thấy lớn nhất 2.83, 5000 khung thấy 3.20. Muốn "không bao giờ cắt" thì phải chọn g từ đuôi, không từ trung bình (bản đầu g = 0.35 đã sai vì vậy).

## 7. Tự thử để hiểu

**Bài 1 – Cắt theo độ lớn thay vì I, Q riêng.** g = 1, không kênh, không nhiễu, 16QAM, 50 khung. Thay `complex(min(max(real...` bằng `rx ./ max(1, abs(rx))`.
> **Đáp án** (đã chạy thử): cắt I, Q riêng: 10.1% mẫu bị cắt, EVM 10.7%. Cắt theo |x|: 14.9% mẫu bị cắt, EVM 14.5%. Vùng |x| ≤ 1 là hình tròn, nằm gọn trong hình vuông |I|, |Q| ≤ 1, nên nhiều mẫu bị cắt hơn. Đây là lý do mô hình phải đúng với DAC thật.

**Bài 2 – Co 0.5.** g = 0.5, AWGN, SNR khi g = 1 là 40 dB.
> **Đáp án** (đã chạy thử): 0.029% mẫu bị cắt (gần như không), EVM 2.70%, BER = 0 trên 100 slot.

**Bài 3 – Tìm g tốt nhất trên AWGN.** Như bài 2, g = 0.3, 0.5, 0.7, 1.
> **Đáp án** (đã chạy thử): EVM 4.44%, 2.70%, 3.36%, 10.64%; BER 0, 0, 0, 2.5×10⁻⁵. g nhỏ: EVM do nhiễu (SNR thật thấp). g lớn: EVM do cắt. Tốt nhất quanh 0.5. Qua TDL-C thì điểm tốt nhất dời về g = 1 (hình 3), vì fading lấn át méo do cắt.
