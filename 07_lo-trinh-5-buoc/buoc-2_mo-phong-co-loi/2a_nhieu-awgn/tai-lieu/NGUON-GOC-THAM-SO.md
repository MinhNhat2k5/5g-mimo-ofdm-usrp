# Nguồn gốc mọi thứ trong bước 2a

Cùng cách phân loại với bước 1:

| Nguồn | Nghĩa |
|---|---|
| **A. Chuẩn / lý thuyết** | Chuẩn 5G NR hoặc công thức lý thuyết thông tin, không được tự đổi |
| **B. Lựa chọn của nhóm** | Nhiều cách làm đúng, nhóm chọn một |
| **C. Tính ra từ A và B** | Hệ quả của phép tính |

Các tham số OFDM (15 kHz, FFT 512, 288 sóng mang con, CP...) giữ nguyên bước 1; xem `buoc-1_mo-phong-thuan/tai-lieu/NGUON-GOC-THAM-SO.md`.

---

## 1. Vì sao có bước 2a – B

Đến từ [kế hoạch của Nhật](../../../../01_tai-lieu/ke-hoach/ke-hoach-cua-nhat.md), bước 2 mục 2a: thêm lỗi vào kênh **từng cái một**, mỗi lỗi kèm khối sửa ở máy thu. Nhiễu được thêm đầu tiên vì:
- Mọi máy thu thật đều có nhiễu nhiệt.
- Có công thức BER lý thuyết **chính xác** để đối chiếu.
- Không cần khối sửa lỗi mới ở máy thu, nên chỉ có hàm kênh là thứ mới.

---

## 2. Định nghĩa SNR – B, và hệ quả C

### 2.1. Chọn gì

**SNR = Es/N0 trên mỗi sóng mang con dữ liệu**: công suất một điểm QAM chia công suất nhiễu trên một ô FFT.

### 2.2. Vì sao phải chọn

"SNR" có nhiều cách hiểu, chênh nhau vài dB:

| Cách đo SNR | Giá trị ở cùng một mức nhiễu |
|---|---|
| Trên mỗi sóng mang con dữ liệu (**ta chọn**) | X dB |
| Trên toàn băng lấy mẫu 7.68 MHz | X − 2.5 dB |
| Trên mỗi bit, Eb/N0 (QPSK) | X − 3 dB |
| Trên mỗi bit, Eb/N0 (16QAM) | X − 6 dB |

Không ghi rõ thì không ai so được kết quả. Ta chọn **theo sóng mang con** vì:
- Đây là SNR máy thu thật sự "thấy" khi quyết định bit, sau FFT.
- So trực tiếp được với công thức BER của QAM.
- Không phụ thuộc kích thước FFT: đổi FFT 512 sang 1024 mà giữ 288 sóng mang con thì SNR vẫn như cũ.

### 2.3. Hệ quả: σ² = 10^(−SNR/10) – C

- Mỗi điểm QAM có công suất **1** (bước 1 đã chuẩn hoá).
- `ofdmMod` / `ofdmDemod` dùng FFT **unitary** (nhân và chia `sqrt(Nfft)`). Biến đổi unitary giữ nguyên công suất của nhiễu trắng: σ² mỗi mẫu thời gian thành σ² mỗi ô tần số.
- Vậy SNR mỗi ô = 1 / σ², suy ra **σ² = 1 / SNR = 10^(−SNR_dB/10)**.

### 2.4. Con số 2.5 dB – C

Tín hiệu chỉ chiếm 288 trong 512 ô FFT. Công suất tín hiệu trung bình trên mỗi mẫu thời gian = 288/512 = 0.5625. Nhiễu trắng thì phủ đủ 512 ô. Nên SNR toàn băng thấp hơn SNR mỗi sóng mang con một lượng:
```
10·log10(512/288) = 2.50 dB
```

---

## 3. Mô hình nhiễu AWGN phức tròn – A

- **Additive:** nhiễu cộng vào tín hiệu, `rx = tx + n`.
- **White:** mỗi mẫu độc lập, nên công suất trải đều trên mọi tần số.
- **Gaussian:** biên độ phân bố chuẩn. Theo định lý giới hạn trung tâm, nhiễu nhiệt là tổng của rất nhiều dao động nhỏ của electron, nên có phân bố Gauss.
- **Phức tròn:** phần thực (I) và phần ảo (Q) độc lập, mỗi phần mang σ²/2. Máy thu thật có hai nhánh trộn tần I và Q riêng, mỗi nhánh có nhiễu nhiệt riêng.

Đây là mô hình chuẩn trong mọi giáo trình thông tin số, và cũng là mô hình 3GPP dùng làm mốc khi đánh giá hiệu năng.

---

## 4. Công thức BER lý thuyết – A

Hàm `berawgn(EbN0_dB, 'qam', M)` trong MATLAB tính BER chính xác cho M-QAM vuông, mã Gray, trên kênh AWGN.

**Đổi SNR sang Eb/N0** – C:
```
Eb/N0 (dB) = Es/N0 (dB) − 10·log10(log2 M)
QPSK : trừ 10·log10(2) = 3.01 dB
16QAM: trừ 10·log10(4) = 6.02 dB
```
Một điểm chở log2(M) bit, nên năng lượng mỗi bit bằng năng lượng mỗi điểm chia log2(M).

**Công thức QPSK**, để tự kiểm tay: BER = Q(√(2·Eb/N0)), với Q là hàm đuôi Gauss. Ví dụ SNR = 10 dB → Eb/N0 = 6.99 dB = 5.0 lần → BER = Q(√10) = Q(3.16) ≈ 7.8×10⁻⁴. Khớp với bảng kết quả (lý thuyết 7.83×10⁻⁴).

---

## 5. Các con số của script `chay_buoc2a.m` – B

| Con số | Giá trị | Vì sao |
|---|---|---|
| Dải SNR | 0 đến 20 dB, bước 2 dB | Phủ từ BER ~10⁻¹ (QPSK, 16QAM ở 0 dB) đến ~10⁻⁶ (16QAM ở 20 dB). Bước 2 dB đủ mịn để thấy dáng đường cong |
| Dừng khi đủ lỗi | 300 bit lỗi | Sai số thống kê ≈ 1/√300 ≈ 6%, đủ cho đồ thị log |
| Số slot tối đa | 200 | Giới hạn thời gian chạy khoảng 1–2 phút. 200 slot QPSK = 1.6 triệu bit, đo được BER tới ~10⁻⁶ |
| SNR vẽ chòm sao | 20, 14, 8 dB | Cách nhau 6 dB nên mỗi bước đám nhiễu to gấp đôi; 8 dB là mức 16QAM bắt đầu không phân biệt được |
| `rng(2)` | | Cố định số ngẫu nhiên, để chạy lại ra đúng kết quả cũ |

## 6. Các con số của test – B

| Test | Giá trị | Vì sao |
|---|---|---|
| A1 | QPSK, 6 dB, 30 slot, ±15% | BER 2.3×10⁻², ~5500 lỗi, sai số thống kê ~1.4% |
| A2 | 16QAM, 14 dB, 60 slot, ±20% | BER 9.4×10⁻³, ~9000 lỗi |
| K3, K4 | 20 slot, ±5% | 153 600 mẫu, sai số công suất ~0.3% |
| K5 | 20 slot, ±0.3 dB | Lỗi định nghĩa SNR gây lệch 2.5 dB, vượt xa 0.3 dB |

---

## 7. Yêu cầu đầu ra bước 2a và nguồn

| Yêu cầu | Nguồn |
|---|---|
| BER mô phỏng sát lý thuyết, lệch < 1 dB | Kế hoạch của Nhật, bước 2. 1 dB là mức lệch thường chấp nhận khi so mô phỏng với lý thuyết |
| Có đường BER theo SNR cho QPSK, 16QAM | Kế hoạch của Nhật; là đường mốc cho mọi bước sau |
| 24/24 test qua | Testplan bước 1 và 2a; 16 test cũ phải qua để chắc không phá bước 1 |
