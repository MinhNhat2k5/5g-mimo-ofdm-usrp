# Giải thích hình bước 2a

Hai hình do `chay_buoc2a.m` tạo, lưu ở `06_ket-qua/hinh/`.

---

## Hình 1 – `buoc2a_ber-theo-snr.png`: BER theo SNR

![BER theo SNR](../../../../06_ket-qua/hinh/buoc2a_ber-theo-snr.png)

### Hình gì

- **Trục ngang:** SNR (dB), tính theo Es/N0 trên mỗi sóng mang con dữ liệu.
- **Trục dọc:** BER, **thang log**. Mỗi vạch chia lớn nhỏ hơn vạch trên 10 lần.
- **Đường liền:** BER lý thuyết, tính bằng công thức (`berawgn`).
- **Chấm tròn:** BER đo được từ mô phỏng.
- Xanh là QPSK, cam là 16QAM.

### Phải thấy

1. **Chấm nằm đúng trên đường** ở mọi mức SNR, cho cả hai kiểu điều chế. Đây là điều kiện đạt của bước 2a.
2. **Đường cong đổ dốc dần** khi SNR tăng: mỗi 2 dB thêm vào giảm BER ngày càng nhiều. Đây là dáng đặc trưng của kênh AWGN (BER giảm theo hàm mũ của SNR).
3. **Đường 16QAM nằm bên phải đường QPSK** khoảng 7 dB: cần tín hiệu mạnh hơn 5 lần để đạt cùng BER.
4. **QPSK không có chấm từ 14 dB trở lên:** mô phỏng đếm được 0 lỗi, và log(0) không vẽ được. Lý thuyết cho BER 2.7×10⁻⁷ ở 14 dB; với 1.6 triệu bit, số lỗi kỳ vọng chỉ 0.4.

### Chứng minh gì

- **Máy phát và máy thu đúng** khi có nhiễu, không chỉ khi kênh sạch.
- **Định nghĩa SNR đúng.** Nếu đo SNR sai chỗ, cả đường mô phỏng sẽ dịch ngang so với lý thuyết (xem bài tự thử 1 trong HUONG-DAN-CHAY).
- OFDM **không làm hại** hiệu năng: mỗi sóng mang con hoạt động như một kênh AWGN riêng, nên BER của OFDM bằng đúng BER của QAM đơn lẻ.

### Nếu sai trông thế nào

| Hình thấy | Nguyên nhân |
|---|---|
| Cả đường mô phỏng dịch đều sang **trái** lý thuyết (tốt hơn lý thuyết) | Nhiễu thực tế nhỏ hơn mức đặt: sai định nghĩa SNR. Không có hệ thống nào tốt hơn lý thuyết |
| Dịch đều sang **phải** | Nhiễu lớn hơn mức đặt, hoặc tín hiệu mất công suất (sai hệ số `sqrt(Nfft)`) |
| Đường **bằng phẳng** ở BER cao dù SNR tăng ("sàn lỗi") | Có lỗi khác ngoài nhiễu: đồng bộ sai, CFO, ISI. Sẽ gặp ở các bước sau |

### Dùng trong báo cáo

> "Trên kênh AWGN, BER mô phỏng của hệ thống OFDM theo khung 5G NR trùng với BER lý thuyết của QPSK và 16QAM mã Gray trong toàn dải SNR 0–20 dB. Điều này xác nhận chuỗi phát–thu và cách định nghĩa SNR."

Đường này là **mốc chuẩn** cho mọi bước sau: đa đường, CFO, bo thật... đều sẽ làm đường dịch sang phải, và độ dịch cho biết lỗi đó tốn bao nhiêu dB.

---

## Hình 2 – `buoc2a_chom-sao-theo-snr.png`: chòm sao ở 3 mức SNR

![Chòm sao theo SNR](../../../../06_ket-qua/hinh/buoc2a_chom-sao-theo-snr.png)

### Hình gì

6 ô: hàng trên QPSK, hàng dưới 16QAM; cột từ trái qua phải là SNR 20, 14, 8 dB. Mỗi ô là 1 slot điểm thu được sau khi qua kênh, chưa quyết định bit.

### Phải thấy

| | 20 dB | 14 dB | 8 dB |
|---|---|---|---|
| **QPSK** | 4 đám nhỏ, gọn | 4 đám to hơn, vẫn tách xa nhau | 4 đám loang, mép bắt đầu chạm trục |
| **16QAM** | 16 đám nhỏ, tách rõ | 16 đám to, gần chạm nhau | **Không còn thấy 16 đám**, chỉ còn một khối điểm |

### Giải thích

- **Mỗi đám là một điểm chòm sao cộng nhiễu.** Nhiễu Gauss phức tròn nên đám có dạng tròn, tâm đúng tại vị trí chuẩn.
- **Bán kính đám tỉ lệ với √σ² = 10^(−SNR/20).** Giảm 6 dB thì đám to gấp đôi: từ 20 xuống 14 dB, rồi 14 xuống 8 dB, mỗi lần đám to gấp đôi.
- **Bit sai khi điểm bị đẩy qua đường biên** giữa hai điểm chuẩn (với QPSK là trục I hoặc Q). Đám càng chạm biên, BER càng cao.
- **Vì sao 16QAM kém hơn:** các điểm 16QAM cách nhau 0.63, QPSK cách nhau 1.41. Cùng một đám nhiễu, 16QAM bị đẩy qua biên sớm hơn nhiều. Ở 8 dB, QPSK vẫn tách được (BER 6×10⁻³), còn 16QAM gần như mù (BER 10⁻¹).

Đối chiếu với hình 1: ở 8 dB, chấm QPSK ở khoảng 6×10⁻³ và chấm 16QAM ở khoảng 10⁻¹, khớp với độ loang thấy trong hình 2.

### Dùng ở bước 4–5

Khi chạy bo thật, vẽ chòm sao thu được và so với các ô này để **ước lượng SNR thực tế** của đường truyền. Ví dụ chòm sao QPSK trông giống ô 14 dB thì SNR khoảng 14 dB.
