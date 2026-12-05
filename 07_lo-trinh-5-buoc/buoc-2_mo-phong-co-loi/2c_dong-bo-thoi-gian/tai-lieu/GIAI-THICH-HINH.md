# Giải thích hình bước 2c

Ba hình trong `06_ket-qua/hinh/`, do `chay_buoc2c.m` vẽ (`rng(4)`, chạy ngày 05/12/2026).

---

## Hình 1 – `buoc2c_tuong-quan.png`: tương quan với preamble

![](../../../../06_ket-qua/hinh/buoc2c_tuong-quan.png)

### Hình gì
Một khung trễ 1000 mẫu, qua TDL-C, SNR 10 dB. Trục ngang là chỉ số mẫu trong bản ghi; trục dọc là |tương quan|², chuẩn hoá để đỉnh = 1.
- Trên: cả bản ghi. Vạch đen "khung tới" ở mẫu 1000; vạch đỏ ở đỉnh = mẫu cuối của preamble.
- Dưới: phóng to ±300 mẫu quanh đỉnh.

### Phải thấy
- **Một đỉnh nhọn duy nhất**, cao gấp nhiều lần mọi thứ khác. Tiêu đề: tìm được slot ở mẫu 1549, đúng bằng 1000 + 549.
- Vùng trước khung (chỉ nhiễu) và vùng slot (dữ liệu OFDM) đều gần 0: dữ liệu ngẫu nhiên không giống Zadoff-Chu.
- **Hai đỉnh phụ ở −256 và +256 mẫu**, công suất khoảng 0.31 và 0.29 trong hình này.

### Vì sao có đỉnh phụ, và vì sao cao chừng ấy
Preamble là [CP; z; z]. Khi mẫu [z; z] trượt lệch 256 mẫu, chỉ một nửa của nó chồng lên một z thật:
- **Ở +256:** nửa đầu của mẫu chồng lên z thứ hai, nửa sau chồng lên dữ liệu. 256 trên 512 mẫu khớp: biên độ 1/2, **công suất 1/4 = 0.25**.
- **Ở −256:** nửa sau của mẫu chồng lên z thứ nhất, và 36 mẫu ngay trước đó chồng lên **CP** (CP chính là đuôi của z). 256 + 36 = 292 mẫu khớp: công suất (292/512)² = **0.325**.

Kiểm chứng (không nhiễu, không đa đường): đo được 0.325 ở −256 và 0.235 ở +256. Hình 1 có nhiễu và đa đường nên lệch chút ít (0.31, 0.29).

Đỉnh phụ không gây hại: thấp hơn đỉnh chính khoảng 5 dB và cách xa 256 mẫu. Đây là cái giá của việc lặp preamble để đo CFO ở bước 2d.

---

## Hình 2 – `buoc2c_sai-lech-dong-bo.png`: phân bố sai lệch

![](../../../../06_ket-qua/hinh/buoc2c_sai-lech-dong-bo.png)

### Hình gì
1000 lần đồng bộ ở mỗi mức SNR (0, 10, 20 dB), TDL-C, trễ ngẫu nhiên 0..2000. Trục ngang: sai lệch = vị trí tìm được − vị trí thật (mẫu). Hai vạch đỏ: giới hạn an toàn −8..7.

### Phải thấy
- **Khoảng 70% ở 0**, khoảng 27–30% ở +1, vài lần ở +2..+5, rất ít ở −1, −2.
- **Mọi cột nằm giữa hai vạch đỏ.** Tiêu đề: bắt nhầm 2 / 0 / 0 lần ở 0 / 10 / 20 dB.
- **Ba mức SNR gần giống nhau.** Sai lệch do **đa đường** (đỉnh rơi vào tia mạnh nhất), không do nhiễu. Tăng SNR không làm đỉnh về tia đầu.

### Vì sao lệch +1 nhiều thế
TDL-C có nhiều tia trong 0..6.6 mẫu; mỗi mẫu kênh, tia mạnh nhất là ngẫu nhiên. Đỉnh tương quan rơi vào tia mạnh nhất. Tia đầu thường mạnh, nên 0 là phổ biến nhất; tiếp theo là các tia cách 1 mẫu.

### Vì sao có lệch âm
Kênh `nrTDLChannel` dùng bộ lọc nội suy để đặt tia ở độ trễ lẻ (không nguyên). Bộ lọc làm năng lượng tia lan ra cả mẫu **trước** nó. Khi tia đầu mạnh, đỉnh đôi khi rơi trước 1–2 mẫu.

### 2 lần bắt nhầm ở 0 dB
Sai 5388 mẫu, tức đỉnh nằm ở giữa slot dữ liệu. Xảy ra khi kênh fade sâu trên gần cả băng tần: năng lượng preamble tới máy thu quá nhỏ. Hai lần này nằm ngoài trục, chỉ thấy ở tiêu đề. Đây là giới hạn đã biết (HUONG-DAN-CHAY mục 6).

---

## Hình 3 – `buoc2c_ber-dong-bo.png`: BER biết vị trí và tự đồng bộ

![](../../../../06_ket-qua/hinh/buoc2c_ber-dong-bo.png)

### Hình gì
BER theo SNR 0..30 dB, QPSK (xanh) và 16QAM (cam), TDL-C, ước lượng LS, 300 slot mỗi điểm. Đường liền ○: dùng vị trí thật. Đường đứt ×: tự đồng bộ. Hai cách dùng cùng chuỗi ngẫu nhiên.

### Phải thấy
- **Dấu × nằm chồng lên dấu ○** ở mọi điểm. Ví dụ QPSK 30 dB: 8.84×10⁻⁴ (biết) và 8.89×10⁻⁴ (tự đồng bộ); 16QAM: bằng nhau đến 3 chữ số ở mọi SNR.
- Đường cong giống đường LS của 2b: QPSK đạt 10⁻³ ở khoảng 30 dB.

### Ý nghĩa
Đồng bộ lệch vài mẫu không tốn SNR nào, vì lệch đó nằm trong CP và LS bù luôn (GIAI-THICH-CODE mục 7). 2 lần bắt nhầm ở 0 dB cũng không thấy trên hình: ở 0 dB BER đã khoảng 0.3, một slot hỏng thêm không đổi đáng kể.

### Dùng trong báo cáo
Hình 3 trả lời câu hỏi 2 của bước 2c; hình 2 trả lời câu hỏi 1. Hình 1 dùng để giải thích cách đồng bộ làm việc.
