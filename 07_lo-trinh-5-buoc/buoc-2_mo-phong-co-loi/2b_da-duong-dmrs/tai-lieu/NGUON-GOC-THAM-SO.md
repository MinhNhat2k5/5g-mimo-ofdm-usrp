# Nguồn gốc mọi thứ trong bước 2b

| Nguồn | Nghĩa |
|---|---|
| **A. Chuẩn / lý thuyết** | 3GPP TS 38.211 (lớp vật lý NR), TR 38.901 (mô hình kênh), hoặc công thức lý thuyết |
| **B. Lựa chọn của nhóm** | Nhiều cách làm đúng, nhóm chọn một |
| **C. Tính ra từ A và B** | Hệ quả của phép tính |

Tham số OFDM giữ nguyên bước 1; định nghĩa SNR giữ nguyên bước 2a.

---

## 1. Vì sao có bước 2b – B

[Kế hoạch của Nhật](../../../../01_tai-lieu/ke-hoach/ke-hoach-cua-nhat.md), bước 2 mục 2b: thêm đa đường, kèm DMRS + ước lượng kênh + cân bằng. Đa đường được thêm thứ hai, sau nhiễu, vì:
- Đây là hiện tượng lớn nhất khi chạy qua anten trong phòng (bước 5): tường, bàn, người đều phản xạ sóng.
- Chưa có lệch thời gian và lệch tần số, nên mọi lỗi lúc này chỉ có thể do ước lượng kênh.

---

## 2. Mô hình kênh

| Thứ | Giá trị | Nguồn | Giải thích |
|---|---|---|---|
| Mô hình | **TDL-C** | A + B | TR 38.901 mục 7.7.2 định nghĩa 5 mô hình TDL: A, B, C không có tia nhìn thẳng (NLOS); D, E có tia nhìn thẳng (LOS). Nhóm chọn TDL-C: NLOS, nhiều tia (24 tia), là mô hình hay dùng để đánh giá 5G. NLOS là trường hợp khó nhất, phù hợp làm mốc |
| Trải trễ (delay spread) | **100 ns** | A + B | TR 38.901 bảng 7.7.3-1 gợi ý các mức: 10 ns (rất ngắn), 30 ns (ngắn), 100 ns (danh định), 300 ns (dài), 1000 ns (rất dài). Nhóm chọn **mức danh định 100 ns**: cỡ trong nhà rộng hoặc ngoài trời gần. Phòng thí nghiệm thật có thể ngắn hơn (30 ns), nên 100 ns là thử khó hơn thực tế một chút |
| Tia xa nhất | 865 ns ≈ **6.6 mẫu** | C | TDL-C có tia xa nhất ở 8.6523 × trải trễ (bảng TR 38.901) = 865 ns; × 7.68 MHz = 6.6 mẫu |
| CP có đủ không | 36 mẫu ≫ 6.6 | C | CP dài gấp 5 lần tia xa nhất, nên không có ISI |
| Doppler | **0 Hz** | B | Kênh tĩnh trong slot. Trong phòng, anten đặt cố định, không ai di chuyển nhanh. Với Doppler 0, một symbol DMRS là đủ |
| Mẫu kênh | Mới mỗi slot | B | Mỗi slot một kênh độc lập, để BER là trung bình qua nhiều vị trí đặt anten khác nhau |
| Công suất | Tổng các tia = 1 | A | `nrTDLChannel` chuẩn hoá mặc định, để SNR trung bình giữ đúng định nghĩa 2a |
| Trễ bộ lọc | 7 mẫu, **được bù** | C + B | `nrTDLChannel` nội suy tia bằng bộ lọc, gây trễ 7 mẫu. Nhóm bù lại để kênh không tự thêm trễ; trễ được mô phỏng riêng ở 2c |

**Băng thông kết hợp** (khoảng tần số mà kênh coi như không đổi) ≈ 1/(5 × trải trễ) = 1/(5 × 100 ns) = **2 MHz** – C. Băng 4.32 MHz của ta rộng gấp khoảng 2 lần, nên kênh **chọn lọc tần số**: thấy khoảng 2 "sóng" trong hình 2. Đây cũng là lý do mỗi slot chỉ có khoảng 2 mẫu kênh độc lập.

---

## 3. DMRS – A (TS 38.211 mục 7.4.1.1)

| Tham số trong code | Giá trị | Nghĩa | Nguồn |
|---|---|---|---|
| `MappingType` | `'A'` | PDSCH bắt đầu từ đầu slot, DMRS đặt theo vị trí cố định | A: kiểu thường dùng cho slot đầy đủ 14 symbol |
| `DMRSConfigurationType` | 1 | DMRS chiếm 1/2 số sóng mang con (comb-2) trên symbol DMRS | A + B: type 1 mật độ tần số cao hơn type 2, ước lượng tốt hơn |
| `DMRSTypeAPosition` | 2 | DMRS đầu ở symbol 2 (đếm từ 0) = symbol 3 (đếm từ 1) | A + B: chuẩn cho chọn 2 hoặc 3; 2 là mặc định |
| `DMRSAdditionalPosition` | 0 | Không có symbol DMRS phụ | B: kênh tĩnh (Doppler 0), không cần theo dõi kênh thay đổi trong slot |
| `DMRSLength` | 1 | DMRS 1 symbol | B: đủ cho 2 lớp (bước 2f) nhờ OCC tần số |
| `NumCDMGroupsWithoutData` | 2 | Cả 2 nhóm CDM không chở dữ liệu: cả symbol 3 không có dữ liệu | A: giá trị mặc định của chuẩn |

**Hệ quả** – C:
- DMRS: 144 ô = 288 / 2, ở symbol 3, sóng mang con 0, 2, 4, ..., 286 (đếm từ 0).
- Dữ liệu: 288 × 13 = 3744 ô.
- Tỉ lệ dành cho DMRS và ô trống: 288 / 4032 = 7.1%.
- Bit mỗi slot: 3744 × 2 = 7488 (QPSK), 3744 × 4 = 14976 (16QAM).

**Giá trị DMRS** – A: chuỗi QPSK `r(n) = [(1 − 2c(2n)) + j(1 − 2c(2n+1))]/√2`, với c là chuỗi Gold độ dài 31. Khởi tạo chuỗi phụ thuộc số cell, số slot, số symbol. Nhóm dùng `nrPDSCHDMRS` với cell ID mặc định của `nrCarrierConfig` (NCellID = 1) và slot 0.

---

## 4. Ước lượng và cân bằng – B (có lý thuyết A)

| Lựa chọn | Thay thế khác | Vì sao chọn |
|---|---|---|
| **LS** (chia cho DMRS) | MMSE, LMMSE (cần biết thống kê kênh và nhiễu) | Đơn giản nhất, không cần thông tin trước. Là mốc để so sánh nếu sau này làm cách tốt hơn |
| **Nội suy tuyến tính** theo tần số | Nearest, spline, DFT (lọc trong miền thời gian) | Đơn giản; với kênh 100 ns, sai số nội suy nhỏ so với sai số do nhiễu (bài tự thử 3) |
| **Giữ nguyên theo thời gian** | Nội suy giữa nhiều symbol DMRS | Kênh tĩnh, chỉ có 1 symbol DMRS |
| **ZF** | MMSE | SISO: ZF và MMSE cho cùng quyết định với QPSK; với 16QAM MMSE cần bù biên độ. Để MMSE cho MIMO (2f) |

**Tổn thất lý thuyết của LS ≈ 3 dB** – A: `Ĥ = H + n/X` có phương sai nhiễu bằng phương sai nhiễu dữ liệu. Sau ZF, nhiễu hiệu dụng gần gấp đôi, tức khoảng 3 dB. Đo được: khoảng 3 dB.

---

## 5. Lùi cửa sổ FFT 8 mẫu – B (dựa trên C)

| Con số | Giá trị | Nguồn |
|---|---|---|
| Tap sớm nhất của kênh (sau bù trễ) | −7 | C: bộ lọc nội suy có nửa độ dài 7 mẫu |
| Tap muộn nhất | khoảng +15 | C: 6.6 mẫu tia xa nhất + 7 mẫu đuôi bộ lọc |
| Lùi cửa sổ | **8** | B: nhỏ nhất mà đẩy tap −7 thành dương |
| Còn dư trong CP | 36 − 8 − 15 = 13 mẫu | C: dự phòng cho sai lệch đồng bộ (bước 2c) |

Đây là kỹ thuật chuẩn trong máy thu OFDM thật: đặt cửa sổ FFT vào giữa CP thay vì sát cuối CP, để chịu được cả sai lệch đồng bộ lẫn tia đến sớm.

---

## 6. Lý thuyết BER Rayleigh – A

`berfading(EbN0, 'qam', M, 1)`: BER của M-QAM mã Gray trên kênh Rayleigh phẳng, 1 nhánh phân tập, kênh biết hoàn hảo. Với QPSK có công thức đóng:
```
BER = ½ · (1 − √(γb / (1 + γb))),   γb = Eb/N0 (lần)
```
Ví dụ SNR = 30 dB → Eb/N0 = 27 dB = 501 lần → BER = ½(1 − √(501/502)) ≈ 5.0 × 10⁻⁴. Đo được: 4.9 × 10⁻⁴.

**Vì sao dùng được công thức Rayleigh phẳng cho kênh TDL nhiều tia:** sau OFDM, mỗi sóng mang con thấy một hệ số H duy nhất, là tổng của 24 tia có pha ngẫu nhiên. Theo định lý giới hạn trung tâm, H có phân bố Gauss phức, nên |H| có phân bố Rayleigh. Các sóng mang con khác nhau có H tương quan, nhưng trung bình BER chỉ phụ thuộc phân bố của từng H.

---

## 7. Các con số của script và test – B

| Con số | Giá trị | Vì sao |
|---|---|---|
| Dải SNR | 0–30 dB, bước 3 | Rayleigh đổ dốc chậm, cần tới 30 dB để BER xuống ~5 × 10⁻⁴ |
| Slot tối thiểu mỗi điểm | 500 | Khoảng 1000 mẫu kênh độc lập; chạy 150 slot cho đường còn nhấp nhô |
| Slot tối đa | 1000 | Giới hạn thời gian, khoảng 4 phút cả script |
| Hình 2, 3 | 16QAM, 20 dB | Đủ nhiễu để thấy răng cưa LS, đủ sạch để thấy 16 đám sau cân bằng |
| Test B2 | 400 slot, ±40% | Khoảng 800 mẫu kênh độc lập, sai số thống kê 10–15% |
| Test B3 | so 20 dB với 17 dB, ×1.2 | Kiểm tổn thất ≤ 3 dB, cộng 20% dung sai thống kê |
| Test T2 | 200 mẫu kênh, ±10% | Trung bình 200 giá trị phân bố mũ (công suất Rayleigh): sai số ~7% |

---

## 8. Yêu cầu đầu ra và nguồn

| Yêu cầu | Nguồn |
|---|---|
| Chòm sao gọn lại sau cân bằng | Kế hoạch của Nhật, bước 2b |
| DMRS đúng chuẩn NR | Nhật chốt ngày 05/12/2026 ("DMRS đúng chuẩn") |
| Biết kênh: BER khớp Rayleigh | Lý thuyết; kiểm mô hình kênh và cân bằng |
| LS tổn thất ≤ 3 dB | Lý thuyết LS một ô |
| Không nhiễu, LS: BER < 10⁻⁵ (test B1) | Nhật chốt ngày 05/12/2026; LS + nội suy tuyến tính đo được ≈ 1.3×10⁻⁶ |
