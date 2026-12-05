# Giải thích hình bước 2b

4 hình do `chay_buoc2b.m` tạo, lưu ở `06_ket-qua/hinh/`.

---

## Hình 1 – `buoc2b_ber-theo-snr.png`: BER qua kênh đa đường

![BER TDL](../../../../06_ket-qua/hinh/buoc2b_ber-theo-snr.png)

### Hình gì

- Trục ngang: SNR **trung bình** trên mỗi sóng mang con (dB). "Trung bình" vì kênh pha-đinh làm SNR từng ô lên xuống; trung bình qua nhiều mẫu kênh mới bằng giá trị đặt.
- Trục dọc: BER, thang log.
- Mỗi kiểu điều chế (xanh QPSK, cam 16QAM) có 4 đường:

| Kiểu vẽ | Là gì |
|---|---|
| Chấm chấm | Lý thuyết **AWGN** (bước 2a), để so |
| Đường liền | Lý thuyết **Rayleigh** (`berfading`) |
| Chấm tròn đặc | Mô phỏng, máy thu **biết kênh hoàn hảo** |
| Ô vuông, nét đứt | Mô phỏng, máy thu **ước lượng LS** từ DMRS (cách thật) |

### Phải thấy

1. **Chấm tròn nằm trên đường Rayleigh** cho cả QPSK và 16QAM. Hệ thống OFDM + cân bằng ZF đạt đúng giới hạn lý thuyết khi biết kênh.
2. **Ô vuông (LS) song song với đường biết kênh, lệch phải khoảng 3 dB.** Đó là cái giá của việc phải tự đo kênh từ DMRS có nhiễu.
3. **Đường Rayleigh đổ dốc chậm hơn nhiều so với AWGN.** AWGN: BER giảm theo hàm mũ của SNR. Rayleigh: giảm tỉ lệ nghịch với SNR, cứ thêm 10 dB thì BER giảm khoảng 10 lần. Ở BER 10⁻³, QPSK trên AWGN cần khoảng 10 dB, qua đa đường cần khoảng 27 dB.

### Vì sao đa đường tốn nhiều SNR như vậy

Đa đường làm một số sóng mang con bị **fade sâu**: các tia đến lệch pha, triệt tiêu nhau, nên |H| rất nhỏ. Ở các ô đó SNR thực tế rất thấp, bit gần như chắc chắn sai. Dù SNR trung bình cao, những ô fade sâu đó vẫn chiếm phần lớn số lỗi. AWGN không có hiện tượng này.

**Cách giảm (không làm ở bước này):** mã sửa lỗi (rải bit qua nhiều sóng mang con, ô hỏng thì ô khác sửa), hoặc **phân tập** nhiều anten (bước 2f, MIMO). Anten khác ít khi fade cùng lúc.

### Vì sao LS mất khoảng 3 dB

Ở ô DMRS, LS cho `Ĥ = H + nhiễu/X`. Nhiễu trên Ĥ có công suất bằng nhiễu trên dữ liệu. Khi chia dữ liệu cho Ĥ, cả nhiễu của dữ liệu lẫn nhiễu của Ĥ cùng vào kết quả, nên công suất nhiễu hiệu dụng tăng gần gấp đôi, tức khoảng 3 dB. Ở ô nội suy (trung bình 2 ô DMRS), nhiễu của Ĥ giảm một nửa, nên tổn thất ở đó ít hơn 3 dB.

### Dùng trong báo cáo

> "Qua kênh TDL-C 100 ns, BER với kênh biết trước khớp lý thuyết Rayleigh. Ước lượng kênh LS từ DMRS chuẩn NR (type 1, 1 symbol) gây tổn thất khoảng 3 dB so với kênh biết trước."

---

## Hình 2 – `buoc2b_uoc-luong-kenh.png`: một mẫu kênh và ước lượng của nó

![Ước lượng kênh](../../../../06_ket-qua/hinh/buoc2b_uoc-luong-kenh.png)

### Hình gì

Một slot 16QAM, SNR 20 dB. Trục ngang: tần số từ −2.16 đến +2.16 MHz (288 sóng mang con).
- **Ô trên, biên độ |H| (dB):**
  - đường đen: kênh thật;
  - chấm cam: LS tại 144 ô DMRS;
  - đường xanh: sau nội suy, tức cái máy thu dùng.
- **Ô dưới, pha:** đen là thật, xanh là ước lượng.

### Phải thấy

1. **Kênh thật lượn sóng theo tần số:** biên độ dao động vài dB trên 4.32 MHz. Đây là **pha-đinh chọn lọc tần số**: các tia trễ khác nhau làm mỗi tần số thấy tổng các tia khác nhau. Trải trễ 100 ns cho băng thông kết hợp khoảng 2 MHz, nên trong 4.32 MHz thấy khoảng 2 "sóng".
2. **Chấm LS rải quanh đường đen**, lệch lên xuống khoảng ±1 dB. Đó là nhiễu ở SNR 20 dB.
3. **Đường xanh nối các chấm** (nội suy tuyến tính), nên có răng cưa giống chấm. Nó bám đúng dáng kênh thật.
4. **Pha dốc thẳng xuống khoảng 30 rad** trên cả băng. Phần lớn độ dốc này do lùi cửa sổ FFT 8 mẫu: đọc sớm 8 mẫu tương đương kênh trễ 8 mẫu, làm quay pha 2π·8·k/512 ở sóng mang con thứ k. Ước lượng (xanh) trùng hoàn toàn đường thật (đen), tức độ dốc này được tự bù.

### Nếu sai trông thế nào

| Hình thấy | Nguyên nhân |
|---|---|
| Đường xanh lệch đều lên/xuống so với đen | Quên chia cho giá trị DMRS (`Y` thay vì `Y./X`), hoặc sai biên độ DMRS |
| Pha xanh khác dốc với pha đen | `dapUngTanSo` hoặc `ofdmDemod` dùng `luiFFT` khác nhau |
| Đường xanh nhảy bậc thang | Nội suy `'nearest'` thay vì `'linear'` |

---

## Hình 3 – `buoc2b_chom-sao-truoc-sau.png`: trước và sau cân bằng

![Chòm sao trước và sau](../../../../06_ket-qua/hinh/buoc2b_chom-sao-truoc-sau.png)

### Hình gì

Cùng slot 16QAM, 20 dB như hình 2. Trái: điểm dữ liệu **ngay sau FFT**, chưa cân bằng. Phải: sau khi chia cho Ĥ (ZF với ước lượng LS).

### Phải thấy

- **Trái: không còn thấy 16 điểm**, chỉ là các vòng tròn chồng nhau. Mỗi sóng mang con bị nhân với một H khác nhau. Pha của H thay đổi gần 30 rad dọc băng, làm điểm xoay đủ mọi góc, nên vẽ chung thành vòng tròn. Biên độ |H| khác nhau làm vòng to nhỏ khác nhau.
- **Phải: 16 đám tách rõ**, giống chòm sao 16QAM ở 20 dB của bước 2a nhưng loang hơn một chút. Có vài điểm văng xa: đó là các ô fade sâu, nơi ZF khuếch đại nhiễu.

### Ý nghĩa

Hình trái cho thấy **không cân bằng thì không giải được gì** (bài tự thử 1: BER = 0.5). Hình phải cho thấy ước lượng LS + ZF đưa điểm về đúng chỗ. **Đây là điều kiện đạt của bước 2b** theo kế hoạch: "chòm sao gọn lại sau cân bằng".

---

## Hình 4 – `buoc2b_luoi-dmrs.png`: lưới tài nguyên có DMRS

![Lưới DMRS](../../../../06_ket-qua/hinh/buoc2b_luoi-dmrs.png)

### Hình gì

Lưới 288 sóng mang con × 14 symbol của 1 slot. Xanh nhạt: dữ liệu. Đỏ: DMRS. Trắng: để trống.

### Phải thấy

- **Chỉ symbol 3 khác**: sọc đỏ–trắng xen kẽ. Đỏ ở sóng mang con 1, 3, 5, ..., 287 (đếm từ 1) là 144 ô DMRS. Trắng ở 2, 4, ..., 288 là 144 ô trống.
- 13 symbol còn lại toàn xanh: 288 × 13 = 3744 ô dữ liệu.

### Vì sao có ô trống

Chuẩn NR chia ô DMRS type 1 thành 2 nhóm CDM: nhóm 0 (sóng mang con chẵn khi đếm từ 0) và nhóm 1 (lẻ). Cổng anten 1000 và 1001 dùng nhóm 0; cổng 1002, 1003 dùng nhóm 1. Cấu hình "2 nhóm CDM không chở dữ liệu" (mặc định) nghĩa là **cả hai nhóm đều không được đặt dữ liệu**, kể cả khi chỉ dùng nhóm 0. Lý do: để trạm gốc có thể phục vụ thiết bị khác dùng nhóm 1 cùng lúc mà không giẫm lên nhau. Ta theo đúng mặc định này.

### So với bước 1

Bước 1 dùng hết 4032 ô cho dữ liệu. Bước 2b dành 288 ô (7%) cho DMRS và ô trống. Đó là "phí" để máy thu đo được kênh. Không có nó, như hình 3 bên trái, không giải được gì.
