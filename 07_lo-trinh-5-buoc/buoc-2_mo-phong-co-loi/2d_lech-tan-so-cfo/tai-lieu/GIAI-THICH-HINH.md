# Giải thích hình bước 2d

Ba hình trong `06_ket-qua/hinh/`, do `chay_buoc2d.m` vẽ (`rng(5)`, chạy ngày 05/12/2026).

---

## Hình 1 – `buoc2d_schmidl-cox.png`: vì sao cần Schmidl-Cox

![](../../../../06_ket-qua/hinh/buoc2d_schmidl-cox.png)

### Hình gì
Một khung trễ 1000 mẫu, CFO 12 kHz, AWGN 10 dB, không đa đường. Vạch đỏ: mẫu cuối của preamble (vị trí đúng).
- Trên: tương quan với preamble như `dongBo` của 2c.
- Dưới: thước đo M = |P|²/(E1·E2) của `dongBoCFO`.

### Phải thấy
- **Trên: đỉnh lớn nhất ở mẫu 1804, sai 256 mẫu**; tại vạch đỏ chỉ còn khoảng 0.4. CFO 12 kHz làm pha quay 2π·12000·512/7.68 MHz ≈ 0.8 vòng trong 512 mẫu, tích các mẫu triệt tiêu nhau. Đỉnh phụ ở ±256 (chỉ chồng 256 mẫu, quay ít hơn) thắng.
- **Dưới: M có một đỉnh ở đúng vạch đỏ**, không bị CFO làm yếu. CFO ước lượng 11954 Hz (đúng 12000, sai 46 Hz). Vị trí slot 1549, đúng.
- **Đỉnh M cao 0.72, không phải 1:** có nhiễu thì M ≈ (S/(S+N))². SNR mỗi mẫu = 0.5625/0.1 = 5.6, nên (5.6/6.6)² = 0.72.
- **Đỉnh M rộng** (khoảng 500 mẫu ở chân): cửa sổ trượt dần vào và ra khỏi preamble. Vì vậy M chỉ dùng để ước lượng CFO; vị trí chính xác lấy bằng `dongBo` sau khi bù.

---

## Hình 2 – `buoc2d_sai-so-cfo.png`: sai số ước lượng CFO

![](../../../../06_ket-qua/hinh/buoc2d_sai-so-cfo.png)

### Hình gì
Sai số CFO RMS theo SNR, 300 lần mỗi điểm, CFO ngẫu nhiên ±14 kHz, trễ ngẫu nhiên. Đường đứt: giới hạn Cramér-Rao cho AWGN (không ước lượng không lệch nào tốt hơn).

### Phải thấy
- **AWGN bám sát Cramér-Rao từ 5 dB:** 137 Hz (giới hạn 126) ở 10 dB; 42.7 (40) ở 20 dB; 12.4 (12.6) ở 30 dB. Schmidl-Cox gần tối ưu.
- **AWGN 0 dB lệch lên** (615 so với 400 Hz): ở SNR thấp góc đo đôi khi nhảy gần ±π.
- **TDL-C cao hơn AWGN 1.3–1.5 lần từ 10 dB:** kênh fade làm năng lượng preamble tới máy thu dao động; lần nào fade sâu thì sai nhiều.
- **TDL-C 0–5 dB vọt lên vài kHz:** có lần bắt nhầm khung (như 2c ở 0 dB) hoặc fade sâu toàn băng; góc đo lúc đó gần ngẫu nhiên.
- Mỗi 10 dB, sai số giảm √10 ≈ 3.16 lần: đúng quy luật Cramér-Rao (σ ∝ 1/√SNR).

### Dùng trong báo cáo
Trả lời câu hỏi 1 của 2d. Tham chiếu so sánh: khoảng cách sóng mang con 15 kHz; 137 Hz ở 10 dB là 0.9%.

---

## Hình 3 – `buoc2d_ber-cfo.png`: BER với CFO

![](../../../../06_ket-qua/hinh/buoc2d_ber-cfo.png)

### Hình gì
BER theo SNR, QPSK (xanh) và 16QAM (cam), TDL-C, trễ ngẫu nhiên, 200 slot mỗi điểm. Ba cách:
- ○ liền: không CFO, máy thu của 2c (mốc).
- △ chấm: CFO ±14 kHz, Schmidl-Cox + `buCFO`, không bù pha theo symbol.
- × đứt: như △, thêm `buPhaCPE`.

### Phải thấy
- **× gần trùng ○ từ 18 dB:** QPSK 18 dB 1.20×10⁻² so với 1.16×10⁻²; 16QAM 24 dB bằng nhau (1.33×10⁻²). Bù CFO + bù pha gần như xoá hết ảnh hưởng của CFO.
- **△ kém rõ ở 12–24 dB:** QPSK 18 dB 1.97×10⁻² (1.7 lần). Đây là phần CFO dư làm pha trôi.
- **Ở 0–12 dB, × vẫn kém ○ một ít** (QPSK 12 dB: 6.1×10⁻² so với 5.5×10⁻²): CFO dư lớn hơn, và nhiều quyết định cứng sai làm bù pha kém.
- **Ở 30 dB cả ba gần bằng nhau:** CFO dư chỉ 12–16 Hz, pha trôi không đáng kể.

### Ý nghĩa
Trả lời câu hỏi 2: sau bù, CFO tốn gần như 0 dB từ 18 dB trở lên. Khối bù pha theo symbol là cần thiết; chỉ Schmidl-Cox thì không đủ.
