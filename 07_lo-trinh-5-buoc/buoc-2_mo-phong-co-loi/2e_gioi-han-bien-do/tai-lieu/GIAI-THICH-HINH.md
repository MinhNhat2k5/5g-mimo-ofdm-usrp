# Giải thích hình bước 2e

Ba hình trong `06_ket-qua/hinh/`, do `chay_buoc2e.m` vẽ (`rng(6)`, chạy ngày 05/12/2026).

---

## Hình 1 – `buoc2e_dinh-iq.png`: đỉnh I/Q của khung

![](../../../../06_ket-qua/hinh/buoc2e_dinh-iq.png)

### Hình gì
Histogram đỉnh max(|I|, |Q|) của 2000 khung 16QAM **chưa co**. Ba vạch đứt ở 1/g: co g thì khung có đỉnh lớn hơn 1/g bị DAC cắt.

### Phải thấy
- Đỉnh nằm trong khoảng **1.8..2.9**, đông nhất quanh 2.1. RMS khung chỉ 0.74: đỉnh cao gấp ~3 lần RMS. Đây là PAPR của OFDM.
- **g = 1** (vạch ở 1.0): cả 2000 khung đều có mẫu bị cắt.
- **g = 0.5** (vạch ở 2.0, đã chọn): phần lớn khung có đỉnh vượt 2.0, tức có vài mẫu bị cắt. Nhưng chỉ vài mẫu mỗi khung: tính theo mẫu là khoảng 0.03%.
- **g = 0.30** (vạch ở 3.33): không khung nào. Đỉnh lớn nhất từng đo là 3.20.
- **Đuôi dài bên phải:** hiếm nhưng có. Muốn "không bao giờ cắt" thì đuôi quyết định g; chấp nhận cắt hiếm thì nhìn phần thân.

---

## Hình 2 – `buoc2e_chom-sao-dac.png`: méo do cắt

![](../../../../06_ket-qua/hinh/buoc2e_chom-sao-dac.png)

### Hình gì
Chòm sao 16QAM sau LS + ZF, 20 khung, **không kênh, không nhiễu**, chỉ có DAC. Dấu + đỏ là điểm chuẩn.

### Phải thấy
- **Trái, g = 1:** mỗi điểm thành một đám tròn. EVM 10.6%. Không có nhiễu mà vẫn nhoè: đó là méo do cắt. Đám tròn đều (giống nhiễu) vì phần bị cắt của mỗi mẫu thời gian rải đều lên mọi sóng mang con qua FFT.
- **Phải, g = 0.5:** 16 điểm gọn, EVM 0.54%. Gần bằng sai số của nội suy LS khi không cắt chút nào (0.46%): cắt 0.03% mẫu gần như không méo.

### Ý nghĩa
EVM 10.6% ≈ −19.5 dB: tương đương thêm một nguồn nhiễu có SNR 19.5 dB. Với 16QAM ở SNR trên 20 dB, mức này đáng kể (BER không nhiễu đã là 1.3×10⁻⁵).

---

## Hình 3 – `buoc2e_ber-theo-g.png`: đánh đổi khi chọn g

![](../../../../06_ket-qua/hinh/buoc2e_ber-theo-g.png)

### Hình gì
BER 16QAM theo g, toàn chuỗi (TDL-C + trễ + CFO + DAC + máy thu 2d). Nhiễu ở máy thu **cố định**; "SNR khi g = 1" là SNR nếu không co (30 và 40 dB). SNR thật = SNR khi g = 1 + 20·log10(g). 150 slot mỗi điểm.

### Phải thấy
- **BER giảm đều khi g tăng, kể cả tới g = 1** (cắt 10% mẫu). Ở 30 dB: 3.5×10⁻² tại g = 0.30, 5.5×10⁻³ tại g = 1. Ở 40 dB: 4.1×10⁻³ và 4.2×10⁻⁴.
- Vạch đỏ g = 0.5: lựa chọn đã chốt. Tốt hơn g = 0.30 khoảng 2.3 lần (30 dB: 1.48×10⁻² so với 3.49×10⁻²), kém g = 1 khoảng 2.7–4 lần.

### Vì sao không có điểm tối ưu như mong đợi
Qua TDL-C, BER bị chi phối bởi các sóng mang con fade sâu, nơi SNR thật thấp hơn trung bình nhiều. Mỗi dB SNR trung bình đều có giá. Méo do cắt (≈ −19.5 dB) nhỏ hơn ảnh hưởng của fade, nên tăng g luôn lợi. Trên AWGN ở SNR cao thì có điểm tối ưu quanh g = 0.5 (HUONG-DAN, bài tự thử 3).

### Dùng trong báo cáo
Hình này là căn cứ đổi g từ 0.30 sang 0.5. g lớn hơn nữa cho BER tốt hơn trong mô phỏng, nhưng cắt nhiều gây tràn phổ (không mô phỏng). Nói rõ trong báo cáo và xem lại khi đo trên bo.
