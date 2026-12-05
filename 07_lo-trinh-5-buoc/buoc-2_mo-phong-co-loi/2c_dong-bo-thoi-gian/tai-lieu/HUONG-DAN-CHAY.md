# Hướng dẫn chạy bước 2c – Lệch thời gian, preamble Zadoff-Chu, đồng bộ

Đã chạy thử ngày 05/12/2026 trên MATLAB R2025a: 46/46 test qua. BER khi máy thu tự đồng bộ trùng với BER khi biết trước vị trí khung, ở mọi SNR từ 0 đến 30 dB.

Tài liệu khác của bước 2c, cùng thư mục:
- [GIAI-THICH-CODE.md](GIAI-THICH-CODE.md): preamble, đồng bộ, cắt khung, trễ trong kênh.
- [GIAI-THICH-HINH.md](GIAI-THICH-HINH.md): đọc 3 hình kết quả.
- [GIAI-THICH-TEST.md](GIAI-THICH-TEST.md): 8 test mới và thí nghiệm cài lỗi.
- [NGUON-GOC-THAM-SO.md](NGUON-GOC-THAM-SO.md): L = 256, u = 25, biên độ 0.75, CP 36... lấy từ đâu.

---

## 1. Bước 2c làm gì

Ở 2a và 2b, máy thu biết chính xác slot bắt đầu ở mẫu nào. Bo thật thì không: máy thu bật lên và ghi liên tục, khung tới lúc nào thì tới. Nếu đặt cửa sổ FFT sai vị trí, mọi symbol OFDM bị trộn với symbol bên cạnh và BER gần 0.5.

Bước 2c thêm hiện tượng đó vào kênh, và thêm 2 khối để sửa:

```
MÁY PHÁT                                           KÊNH                          MÁY THU
bit → QAM → chenDMRS → OFDM ─┐                                         ┌─ dongBo: tìm vị trí khung
        taoPreamble ─────────┴► [preamble; slot] ► trễ d mẫu ► TDL ► nhiễu ► catKhung ► OFDM⁻¹ → ... (như 2b)
        └ MỚI                                     └ MỚI                   └ MỚI
```

| Khối mới | Làm gì |
|---|---|
| **Preamble** (máy phát) | Đặt 548 mẫu đã biết (chuỗi Zadoff-Chu lặp 2 lần + CP) trước slot |
| **Đồng bộ** (máy thu) | Tương quan bản ghi thu với preamble; đỉnh lớn nhất cho vị trí khung |
| **Cắt khung** (máy thu) | Cắt đúng 7680 mẫu của slot kể từ vị trí tìm được |

**Câu hỏi bước 2c trả lời:**
1. Máy thu có tự tìm được khung, qua đa đường và nhiễu, không?
2. Sai lệch còn lại có làm BER tệ hơn so với biết vị trí không?

---

## 2. File của bước 2c

### File mới

| File | Để làm gì |
|---|---|
| `02_mo-phong/may-phat/taoPreamble.m` | Tạo preamble Zadoff-Chu L = 256, u = 25, [CP 36; z; z], biên độ 0.75 |
| `02_mo-phong/may-thu/dongBo.m` | Tương quan với [z; z], trả chỉ số mẫu đầu của slot |
| `02_mo-phong/may-thu/catKhung.m` | Cắt 1 slot; đệm 0 nếu bản ghi hết trước |
| `07_.../2c_dong-bo-thoi-gian/chay_buoc2c.m` | Script chạy: đo sai lệch và BER, vẽ 3 hình |
| `04_kiem-thu/testplan_buoc2c.md`, `test_dongbo.m`, `test_chuoi_buoc2c.m` | Testplan và test (viết trước code) |

### File cũ có sửa

| File | Sửa gì | Có phá bước trước không |
|---|---|---|
| `kenhTruyen.m` | Thêm `k.treMau`: chèn d mẫu 0 trước tín hiệu | Không: thiếu `k.treMau` thì như 2b |
| `canBang.m` | Thêm `xHat(~isfinite(xHat)) = 0;` | Không: chỉ đổi ô chia cho H = 0 (NaN/Inf) thành 0 |
| `test_kenh.m` | Thêm test R1 (`testTreMau`) | Test cũ giữ nguyên |

**Vì sao sửa `canBang.m`:** lần chạy đầu của `chay_buoc2c.m` dừng ở `qamdemod` vì có ô NaN. Khi kênh có ô H = 0 tuyệt đối, ZF chia 0/0. Đổi ô đó thành 0 để giải điều chế đoán bừa ô đó thay vì dừng cả chương trình.

---

## 3. Cách chạy

```matlab
cd 'E:\HUST\ET4240E - Truyen Thong Vo Tuyen\Project'
startup
runtests('04_kiem-thu')                                                                  % 46 test, tất cả phải qua
run('07_lo-trinh-5-buoc/buoc-2_mo-phong-co-loi/2c_dong-bo-thoi-gian/chay_buoc2c.m')        % khoảng 3 phút
```

Cần **5G Toolbox** (như 2b).

---

## 4. Kết quả đúng phải thấy

### 4.1. Command Window

```
SNR  0 dB: sai lệch đồng bộ từ -2 đến 5388 mẫu, 67.4% trùng khớp tuyệt đối, 2 lần bắt nhầm (ngoài -8..7)
SNR 10 dB: sai lệch đồng bộ từ -1 đến 5 mẫu, 71.6% trùng khớp tuyệt đối, 0 lần bắt nhầm (ngoài -8..7)
SNR 20 dB: sai lệch đồng bộ từ 0 đến 5 mẫu, 68.7% trùng khớp tuyệt đối, 0 lần bắt nhầm (ngoài -8..7)
QPSK   SNR 12 dB: BER biết vị trí 4.72e-02, tự đồng bộ 4.71e-02
QPSK   SNR 30 dB: BER biết vị trí 8.84e-04, tự đồng bộ 8.89e-04
16QAM  SNR 30 dB: BER biết vị trí 2.76e-03, tự đồng bộ 2.76e-03
```
- **Sai lệch nhỏ, trong −8..7 mẫu**, ngoại trừ 2/1000 lần bắt nhầm ở 0 dB (mục 6).
- **Chỉ 70% trùng khớp tuyệt đối, nhưng không sao:** đa đường làm đỉnh rơi vào tia mạnh nhất, không phải tia đầu. Lệch vài mẫu vẫn nằm trong CP nhờ lùi cửa sổ FFT 8 mẫu; ước lượng kênh LS coi phần lệch đó là một phần của kênh và bù luôn.
- **BER tự đồng bộ ≈ BER biết vị trí** ở mọi SNR, cả QPSK và 16QAM. Đồng bộ không làm hệ thống tệ thêm.

### 4.2. Hình (trong `06_ket-qua/hinh/`)

| File | Phải thấy |
|---|---|
| `buoc2c_tuong-quan.png` | Một đỉnh nhọn đúng vị trí; hai đỉnh phụ ở ±256 mẫu, công suất 0.33 và 0.24 |
| `buoc2c_sai-lech-dong-bo.png` | Cột tập trung ở 0 và 1, tất cả nằm giữa hai vạch đỏ −8.5 và 7.5 |
| `buoc2c_ber-dong-bo.png` | Dấu × (tự đồng bộ) nằm chồng lên dấu ○ (biết vị trí) |

Giải thích chi tiết: [GIAI-THICH-HINH.md](GIAI-THICH-HINH.md).

---

## 5. Điều kiện đạt bước 2c

| Yêu cầu | Kết quả |
|---|---|
| Tất cả test qua | Đạt: 46/46 |
| Không đa đường: tìm đúng tuyệt đối, kể cả SNR 0 dB | Đạt: test S1, S2 |
| Có đa đường: sai lệch trong −8..7 mẫu | Đạt ở 10 và 20 dB; ở 0 dB có 2/1000 lần bắt nhầm |
| BER tự đồng bộ không tệ hơn biết vị trí | Đạt: hình 3 |

## 6. Điều cần biết (giới hạn của bước 2c)

1. **Ở SNR 0 dB qua TDL-C, 2/1000 lần bắt nhầm đỉnh** (sai tới 5388 mẫu). Xảy ra khi kênh fade sâu trên gần cả băng tần: năng lượng preamble tới máy thu quá nhỏ, nên một đỉnh nhiễu hoặc dữ liệu vượt lên. Ở 10 và 20 dB không thấy lần nào. Máy thu hiện tại luôn chọn đỉnh lớn nhất, không có ngưỡng để nói "không thấy khung". Nhật chốt ngày 05/12/2026: ghi nhận là giới hạn, chưa thêm ngưỡng.
2. **Đỉnh có thể rơi trước tia đầu 1–2 mẫu** (lệch −1, −2). Bộ lọc nội suy của `nrTDLChannel` làm năng lượng tia đầu lan sang mẫu trước nó. Vô hại: cửa sổ FFT lùi thêm vài mẫu, vẫn trong CP 36.
3. **Mỗi bản ghi chỉ có một khung.** Bo thật nhận liên tục nhiều khung; khi đó cần tìm nhiều đỉnh. Để bước 3–4.
4. **Chưa có lệch tần số (CFO).** CFO làm tương quan yếu đi; preamble lặp 2 lần là để bước 2d đo CFO.

## 7. Tự thử để hiểu

**Bài 1 – Chọn sai gốc Zadoff-Chu.** Trong `taoPreamble.m`, đổi `u = 25` thành `u = 24`.
> **Đáp án** (đã chạy thử, AWGN 10 dB, 200 lần): đồng bộ đúng chỉ còn 110/200 (với u = 25 là 200/200). 24 và 256 có ước chung 8, nên chuỗi không còn là Zadoff-Chu đúng nghĩa: tự tương quan vòng có đỉnh phụ cao bằng đỉnh chính (tỉ số 1.000, với u = 25 là 0.000). Máy thu không phân biệt được đỉnh thật với đỉnh phụ. Test P2, S1, S2, S3, E2 fail.

**Bài 2 – Bỏ đồng bộ.** Trong `chay_buoc2c.m`, ở hình 3, thay `viTri = dongBo(rx, pM)` bằng `viTri = 549` (coi như khung tới ngay, không trễ).
> **Đáp án** (đã chạy thử, QPSK, TDL-C 24 dB, 100 slot, trễ ngẫu nhiên 0..2000 mẫu): BER = 0.476, gần đoán bừa. Cửa sổ FFT lệch hàng trăm mẫu, lớn hơn nhiều CP 36 mẫu, nên mỗi FFT trộn hai symbol khác nhau.

**Bài 3 – SNR rất thấp.** Bỏ đa đường (chỉ AWGN), chạy `dongBo` 500 lần ở SNR −5, −10, −15, −20 dB.
> **Đáp án** (đã chạy thử): đúng tuyệt đối 500/500 ở −5 dB, 500/500 ở −10 dB, 258/500 ở −15 dB, 22/500 ở −20 dB. Tương quan 512 mẫu cho độ lợi khoảng 27 dB, nên đồng bộ còn chạy tốt ở SNR mà dữ liệu đã hỏng hoàn toàn. Tức là trong hệ thống này, đồng bộ không phải khâu yếu nhất khi chỉ có nhiễu; khâu yếu là fade sâu của đa đường (mục 6.1).
