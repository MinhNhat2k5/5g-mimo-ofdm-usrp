# Hướng dẫn chạy bước 2b – Đa đường, DMRS, ước lượng kênh, cân bằng

Đã chạy thử ngày 05/12/2026 trên MATLAB R2025a: tất cả test qua. Với kênh biết trước, BER khớp lý thuyết Rayleigh; với ước lượng LS, BER kém hơn khoảng 3 dB, đúng như dự đoán.

Tài liệu khác của bước 2b, cùng thư mục:
- [GIAI-THICH-CODE.md](GIAI-THICH-CODE.md): các hàm mới và phần sửa.
- [GIAI-THICH-HINH.md](GIAI-THICH-HINH.md): đọc 4 hình kết quả.
- [GIAI-THICH-TEST.md](GIAI-THICH-TEST.md): 14 test mới và thí nghiệm cài lỗi.
- [NGUON-GOC-THAM-SO.md](NGUON-GOC-THAM-SO.md): TDL-C, 100 ns, DMRS, lùi FFT 8 mẫu... lấy từ đâu.

---

## 1. Bước 2b làm gì

Bước 2a chỉ có nhiễu: mọi sóng mang con bị nhiễu như nhau, máy thu không cần sửa gì. Trong thực tế, sóng còn **dội vào tường, bàn, người** và đến máy thu theo nhiều đường, mỗi đường trễ khác nhau. Các bản sao này cộng lại làm:
- **mỗi sóng mang con bị nhân với một số phức khác nhau** (co giãn biên độ và xoay pha), gọi là đáp ứng kênh H;
- có sóng mang con bị **triệt tiêu gần hết** (fade sâu).

Bước 2b thêm hiện tượng đó vào kênh, và thêm 3 khối vào hệ thống để sửa:

```
MÁY PHÁT                                     KÊNH                     MÁY THU
bit → QAM → chenDMRS → OFDM → tx ──► đa đường TDL-C ──► nhiễu ──► OFDM⁻¹ → uocLuongKenh → canBang → QAM⁻¹ → bit
            └ MỚI: chèn ô đã biết              └ MỚI                          └ MỚI: đo H     └ MỚI: chia cho H
```

| Khối mới | Làm gì |
|---|---|
| **DMRS** (ở máy phát) | Đặt 144 ô có giá trị **máy thu đã biết trước** vào lưới, đúng vị trí theo chuẩn 5G NR |
| **Ước lượng kênh** (ở máy thu) | So ô DMRS nhận được với giá trị đã biết, tính ra H; nội suy cho các ô dữ liệu |
| **Cân bằng ZF** (ở máy thu) | Chia mỗi ô dữ liệu cho H để trả điểm QAM về đúng chỗ |

**Câu hỏi bước 2b trả lời:**
1. Máy thu có ước lượng và bù được kênh đa đường không?
2. Ước lượng thật (LS) kém hơn "biết kênh hoàn hảo" bao nhiêu dB?

---

## 2. File của bước 2b

### File mới

| File | Để làm gì |
|---|---|
| `02_mo-phong/tham-so/themDMRS.m` | Thêm vị trí và giá trị DMRS chuẩn NR vào tham số `p` (dùng 5G Toolbox) |
| `02_mo-phong/may-phat/chenDMRS.m` | Đặt dữ liệu + DMRS lên lưới. Thay `taoLuoi` từ bước 2b |
| `02_mo-phong/may-thu/layDuLieu.m` | Lấy ô dữ liệu ra khỏi lưới, bỏ ô DMRS |
| `02_mo-phong/may-thu/uocLuongKenh.m` | Ước lượng H bằng LS tại ô DMRS + nội suy tuyến tính |
| `02_mo-phong/may-thu/canBang.m` | Cân bằng ZF: chia cho H |
| `02_mo-phong/kenh-truyen/dapUngTanSo.m` | Tính H **thật** từ kênh mô phỏng (để so sánh, máy thu thật không có) |
| `07_.../buoc-2_mo-phong-co-loi/2b_da-duong-dmrs/chay_buoc2b.m` | Script chạy: đo BER, vẽ 4 hình |
| `04_kiem-thu/testplan_buoc2b.md`, `test_dmrs.m`, `test_uocluongkenh.m`, `test_chuoi_buoc2b.m` | Testplan và test (viết trước code) |

### File cũ có sửa

| File | Sửa gì | Có phá bước trước không |
|---|---|---|
| `kenhTruyen.m` | Thêm `k.tdl` (đa đường), `k.fs`, đầu ra thứ hai `tt` (kênh thật) | Không: thiếu `k.tdl` thì giống hệt 2a |
| `nrParams.m` | Thêm `p.luiFFT = 0` | Không: 0 = giữ nguyên bước 1 |
| `ofdmDemod.m` | Đọc cửa sổ FFT sớm `p.luiFFT` mẫu | Không: `luiFFT = 0` thì như cũ |
| `test_kenh.m` | Thêm 4 test T1–T4 | Test cũ giữ nguyên |

`kenhTruyen.m` và thư mục `04_kiem-thu/` còn có phần của **bước 2c** (lệch thời gian, đồng bộ). Phần đó đã viết trước, sẽ giải thích khi làm 2c.

---

## 3. Cách chạy

```matlab
cd 'E:\HUST\ET4240E - Truyen Thong Vo Tuyen\Project'
startup
runtests('04_kiem-thu')                                                        % 46 test, tất cả phải qua
run('07_lo-trinh-5-buoc/buoc-2_mo-phong-co-loi/2b_da-duong-dmrs/chay_buoc2b.m')  % khoảng 4 phút
```

Cần **5G Toolbox** (dùng `nrTDLChannel`, `nrPDSCHDMRS`, `nrPDSCHDMRSIndices`, `nrPDSCHIndices`). Kiểm bằng `ver`.

---

## 4. Kết quả đúng phải thấy

### 4.1. Command Window (trích)

```
QPSK   biet SNR = 18 dB:  3744000 bit, 26958 lỗi, BER = 7.20e-03
QPSK   biet SNR = 30 dB:  3744000 bit,  1845 lỗi, BER = 4.93e-04
QPSK   LS   SNR = 21 dB:  3744000 bit, 25739 lỗi, BER = 6.87e-03
QPSK   LS   SNR = 30 dB:  3744000 bit,  3906 lỗi, BER = 1.04e-03
16QAM  biet SNR = 30 dB:  7488000 bit, 14625 lỗi, BER = 1.95e-03
16QAM  LS   SNR = 30 dB:  7488000 bit, 23888 lỗi, BER = 3.19e-03
```
- `biet` = máy thu biết kênh hoàn hảo (chỉ mô phỏng làm được, dùng làm mốc). `LS` = máy thu tự ước lượng từ DMRS (cách thật).
- **QPSK biết kênh khớp lý thuyết Rayleigh:** 7.2×10⁻³ ở 18 dB (lý thuyết 7.7×10⁻³), 4.9×10⁻⁴ ở 30 dB (lý thuyết 5.0×10⁻⁴).
- **LS mất khoảng 3 dB:** LS ở 21 dB (6.9×10⁻³) ≈ biết kênh ở 18 dB (7.2×10⁻³).
- **So với 2a:** QPSK trên AWGN đạt 10⁻³ ở khoảng 10 dB; qua đa đường cần khoảng 27 dB (biết kênh). Đa đường tốn khoảng 17 dB ở BER 10⁻³. Lý do: thỉnh thoảng có sóng mang con bị fade sâu, các bit ở đó gần như chắc chắn sai.

### 4.2. Hình (trong `06_ket-qua/hinh/`)

| File | Phải thấy |
|---|---|
| `buoc2b_ber-theo-snr.png` | Chấm "biết kênh" nằm trên đường Rayleigh lý thuyết; đường LS song song, lệch phải ~3 dB; cả hai xa hơn nhiều đường AWGN |
| `buoc2b_uoc-luong-kenh.png` | Đường "sau nội suy" bám sát kênh thật, có răng cưa do nhiễu; pha dốc thẳng |
| `buoc2b_chom-sao-truoc-sau.png` | Trước cân bằng: vòng tròn rối; sau cân bằng: 16 đám rõ ràng |
| `buoc2b_luoi-dmrs.png` | Symbol 3 có vạch đỏ xen trắng (DMRS và ô trống), các symbol khác xanh (dữ liệu) |

Giải thích chi tiết: [GIAI-THICH-HINH.md](GIAI-THICH-HINH.md).

---

## 5. Điều kiện đạt bước 2b

| Yêu cầu (kế hoạch: "chòm sao gọn lại sau cân bằng") | Kết quả |
|---|---|
| Tất cả test qua | Đạt: 46/46 |
| Không nhiễu, LS: BER < 10⁻⁵ | Đạt: ≈ 1.3×10⁻⁶ |
| Chòm sao gọn lại sau cân bằng | Đạt: hình 3 |
| Biết kênh: BER khớp lý thuyết Rayleigh | Đạt |
| LS kém biết kênh không quá 3 dB | Đạt: khoảng 3 dB |

## 6. Điều cần biết (giới hạn của bước 2b)

1. **Khi không nhiễu, LS + nội suy tuyến tính không cho BER đúng bằng 0 tuyệt đối.** Chạy 200 slot 16QAM: 4 bit lỗi trên 3 triệu bit (≈ 1.3×10⁻⁶). Nguyên nhân: ở sóng mang con mà kênh gần bằng 0 (|H| ≈ 0.006), nội suy tuyến tính giữa hai ô DMRS sai tới 27%, đủ đẩy điểm 16QAM sang ô bên cạnh. Vì vậy test B1 yêu cầu **BER < 10⁻⁵** (Nhật chốt ngày 05/12/2026), không phải BER = 0.
2. **SISO, 1 symbol DMRS, kênh tĩnh trong slot.** Nếu người hoặc vật di chuyển nhanh (kênh đổi trong slot), cần thêm symbol DMRS phụ.
3. **ZF khuếch đại nhiễu ở ô fade sâu.** MMSE tốt hơn, sẽ dùng ở bước 2f (MIMO).

## 7. Tự thử để hiểu

**Bài 1 – Bỏ cân bằng.** Trong `chay_buoc2b.m`, thay `canBang(Y, H, p, 'ZF')` bằng `layDuLieu(Y, p)`.
> **Đáp án** (đã chạy thử, QPSK 24 dB, 300 slot): BER = 0.50, tức đoán bừa. Đa đường làm mỗi điểm xoay một góc ngẫu nhiên, không cân bằng thì không giải được.

**Bài 2 – Nội suy "gần nhất".** Trong `uocLuongKenh.m`, đổi `'linear'` thành `'nearest'`.
> **Đáp án** (đã chạy thử, QPSK 24 dB): BER tăng từ 3.6×10⁻³ lên 4.1×10⁻³, khoảng 17%. Test H2 và B1 fail. Ô lẻ lấy luôn giá trị ô DMRS bên cạnh, nên sai khi kênh thay đổi theo tần số. Sai ít vì kênh 100 ns thay đổi chậm so với khoảng 30 kHz giữa hai ô DMRS.

**Bài 3 – Trải trễ lớn.** Trong `chay_buoc2b.m`, đổi `100e-9` thành `300e-9`.
> **Đáp án** (đã chạy thử, QPSK 24 dB): đáp ứng kênh (hình 2) gợn nhanh hơn theo tần số. Tia xa nhất trễ khoảng 20 mẫu, vẫn nằm trong CP 36 mẫu, nên hệ thống vẫn chạy. BER biết kênh 2.3×10⁻³, LS 3.9×10⁻³: tỉ lệ LS/biết kênh 1.72, gần bằng 1.76 ở 100 ns. Tức là nội suy tuyến tính vẫn đủ tốt ở 300 ns; phần lớn chênh lệch của LS là do nhiễu trên ô DMRS, không phải do nội suy.
