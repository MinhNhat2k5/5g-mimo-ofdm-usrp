# Nguồn gốc mọi thứ trong bước 1

Bước 1 mô phỏng gì, mỗi con số lấy từ đâu, và vì sao yêu cầu đầu ra là BER = 0.

Mọi thứ trong bước 1 đến từ **3 nguồn**:

| Nguồn | Nghĩa | Ví dụ |
|---|---|---|
| **A. Chuẩn 5G NR** (3GPP TS 38.211) | Bắt buộc theo, không được tự đổi | 15 kHz × 2^μ, 12 sóng mang con/PRB, 14 symbol/slot, độ dài CP |
| **B. Lựa chọn của nhóm** | Chuẩn cho phép nhiều giá trị, hoặc chuẩn không quy định; nhóm chọn một | FFT 512, 24 PRB, QPSK/16QAM, bỏ trống DC |
| **C. Tính ra từ A và B** | Không ai chọn, là hệ quả của phép tính | 7.68 MS/s, 288, 7680 mẫu, 8064 bit |

Trong file, mỗi mục đều ghi rõ nó thuộc nguồn nào.

---

## 1. Vì sao có bước 1

Bước 1 **không** đến từ chuẩn 5G. Nó đến từ **cách làm kỹ thuật** đã chốt trong [kế hoạch của Nhật](../../../01_tai-lieu/ke-hoach/ke-hoach-cua-nhat.md): đi từ mô phỏng đến bo thật qua 5 bước, mỗi bước chỉ thêm **một** yếu tố thực tế.

```
B1: nối thẳng → B2: thêm nhiễu, đa đường, CFO → B3: ZMQ → B4: bo + cáp → B5: bo + anten
```

Bước 1 là nền móng: chưa thêm yếu tố nào. Nếu làm thẳng bước 2 (có nhiễu) mà BER = 0.05, ta không biết 0.05 đó do nhiễu hay do code sai. Bước 1 loại trừ khả năng code sai trước.

---

## 2. "SISO-OFDM theo khung 5G NR": từng chữ từ đâu

| Chữ | Nguồn | Giải thích |
|---|---|---|
| **OFDM** | A | 5G NR dùng OFDM cho đường xuống. Đây cũng là nội dung chính của đề tài |
| **SISO** (1 anten phát, 1 anten thu) | B | Đề tài yêu cầu MIMO 2x2, nhưng MIMO được thêm ở bước 2f. MIMO là nhiều luồng SISO chạy song song cộng phép tách ma trận; SISO sai thì MIMO chắc chắn sai |
| **Khung 5G NR** | A | Cấu trúc slot, symbol, CP, PRB lấy theo chuẩn (mục 3) |
| **Kênh lý tưởng** `rx = tx` | B | Định nghĩa của bước 1 |

---

## 3. Từng con số: từ đâu ra

### 3.1. Khoảng cách sóng mang con 15 kHz – A + B

- **Chuẩn** (TS 38.211, mục 4.2): khoảng cách sóng mang con = **15 kHz × 2^μ**, với μ = 0, 1, 2, 3, 4. Tức là được chọn 15, 30, 60, 120 hoặc 240 kHz.
- **Nhóm chọn μ = 0**, vì:
  - μ càng nhỏ thì tốc độ lấy mẫu càng thấp, với cùng kích thước FFT.
  - Bo N210 truyền mẫu qua cổng Gigabit Ethernet, chỉ chạy ổn ở tốc độ thấp. Hãng Ettus ghi tối đa khoảng 25 MS/s; chạy thấp hơn nhiều sẽ an toàn hơn.
  - μ = 0 là cấu hình đơn giản nhất: 1 slot dài đúng 1 ms.

Trong code: `p.mu = 0; p.scs = 15e3 * 2^p.mu;` (`nrParams.m`).

### 3.2. FFT 512 điểm – B

- Chuẩn **không quy định** kích thước FFT. Đó là chi tiết cài đặt của từng thiết bị.
- Ràng buộc duy nhất: số điểm FFT phải **lớn hơn** số sóng mang con dùng (288), để còn ô cho DC và dải bảo vệ.
- Nhóm chọn **512**: luỹ thừa của 2 nhỏ nhất mà lớn hơn 288. FFT chạy nhanh nhất với luỹ thừa của 2. Kích thước nhỏ thì tốc độ lấy mẫu thấp, hợp với N210.

### 3.3. Tốc độ lấy mẫu 7.68 MS/s – C

```
fs = Nfft × khoảng cách sóng mang con = 512 × 15 000 = 7 680 000 mẫu/giây
```
Không ai chọn con số này. Muốn FFT 512 điểm có các ô cách nhau đúng 15 kHz thì bắt buộc lấy mẫu ở 7.68 MHz.

**Lưu ý cho bước 4:** N210 chỉ đặt được tốc độ = 100 MHz chia cho một số nguyên, nên không đặt đúng 7.68 MS/s được. [Kế hoạch 2 tuần](../../../01_tai-lieu/ke-hoach/ke-hoach-2-tuan.md), mục 1b, ghi 2 cách xử lý. Nhật chốt 12/12/2026: chạy bo ở 100e6/12 ≈ 8,33 MS/s, giữ nguyên mẫu ([lý do](../../buoc-4_usrp-cap/tai-lieu/NGUON-GOC-THAM-SO.md)). Ở bước 1 chưa liên quan.

### 3.4. 12 sóng mang con mỗi PRB – A

Chuẩn (TS 38.211, mục 4.4.4): 1 **khối tài nguyên** (Resource Block, RB) luôn gồm **12 sóng mang con** liên tiếp. Đây là đơn vị nhỏ nhất mà trạm gốc cấp cho người dùng.

### 3.5. 24 PRB – B

- Chuẩn cho phép số PRB thay đổi theo băng thông kênh, tối đa 275 PRB.
- Nhóm chọn **24**, vì:
  - 24 PRB chiếm khoảng 4.3 MHz, vừa gọn trong 7.68 MHz lấy mẫu, còn dải bảo vệ hai bên.
  - Băng thông nhỏ thì bo chạy ổn định hơn.
  - 24 RB là cỡ nhỏ nhất của **CORESET#0**, vùng mà điện thoại 5G đọc đầu tiên khi bắt sóng trạm (khối đồng bộ SSB chiếm 20 RB nằm gọn trong đó). Đây là kích thước "nhỏ mà vẫn có thật trong 5G".

### 3.6. 288 sóng mang con và 4.32 MHz – C

```
288      = 24 PRB × 12 sóng mang con/PRB
4.32 MHz = 288 × 15 kHz
```

### 3.7. 14 symbol mỗi slot – A

Chuẩn (TS 38.211, mục 4.3.2): với **CP thường** (normal CP), mỗi slot có **14 symbol OFDM**, ở mọi giá trị μ. Chuẩn còn có "CP mở rộng" (extended CP) với 12 symbol/slot, nhưng chỉ dùng được với μ = 2. Nhóm dùng CP thường.

### 3.8. Độ dài CP: 40 và 36 mẫu – A, đổi đơn vị theo B

Chuẩn (TS 38.211, mục 5.3.1) cho công thức CP theo một đơn vị thời gian rất nhỏ. Quy ra số mẫu ở FFT **2048** (cấu hình tham chiếu với μ = 0):
- **160 mẫu** cho symbol đầu của mỗi nửa mili giây: symbol 1 và 8 theo cách đếm từ 1 của MATLAB (chuẩn đếm từ 0 nên ghi là symbol 0 và 7).
- **144 mẫu** cho 12 symbol còn lại.

Ta dùng FFT **512**, nhỏ hơn 2048 bốn lần. Muốn giữ đúng **thời lượng** CP thì số mẫu cũng chia 4:
```
160 / 4 = 40 mẫu        144 / 4 = 36 mẫu        36 mẫu ÷ 7.68 MHz ≈ 4.7 µs
```
4.7 µs là độ dài tiếng vọng tối đa CP chống được: sóng dội đi thêm khoảng 1.4 km so với sóng thẳng, quá đủ cho trong phòng.

**Vì sao chuẩn cho symbol đầu CP dài hơn:** chuẩn muốn mỗi nửa mili giây chứa đúng một số nguyên mẫu, khớp với khung thời gian của LTE. Chỉ dùng CP 144 thì tổng bị thiếu; phần thiếu dồn vào symbol đầu mỗi nửa ms.

Trong code: `p.cpLen = 144*heSo*ones(1,14); p.cpLen([1 8]) = 160*heSo;` với `heSo = 512/2048`.

### 3.9. 7680 mẫu = 1 ms – C, khớp A

```
14 × 512 + (2 × 40 + 12 × 36) = 7168 + 512 = 7680 mẫu
7680 ÷ 7 680 000 = 0.001 s = 1 ms
```
Chuẩn (TS 38.211, mục 4.3.1–4.3.2) quy định với μ = 0, **1 slot = 1 ms**. Phép tính ra đúng 1 ms là **bằng chứng** các lựa chọn ở trên khớp với chuẩn. Đó là lý do có test P4.

### 3.10. QPSK và 16QAM – A + B

- **Chuẩn** (TS 38.211, mục 5.1) định nghĩa các kiểu điều chế cho kênh dữ liệu: QPSK, 16QAM, 64QAM, 256QAM.
- **Nhóm chọn 2 kiểu đơn giản nhất:**
  - **QPSK:** bền với nhiễu, dùng kiểm tra đầu tiên trên bo thật.
  - **16QAM:** chở gấp đôi số bit, để thấy đánh đổi giữa tốc độ và độ bền.

**Lưu ý:** cách gán bit cho từng điểm trong code là của hàm `qammod` trong MATLAB, **khác** bảng trong TS 38.211 (ví dụ QPSK: chuẩn đặt `00` ở góc trên-phải, MATLAB đặt ở góc trên-trái). Cả hai đều là mã Gray nên BER như nhau. Nếu sau này cần thu tín hiệu từ trạm 5G thật thì phải đổi lại bảng.

### 3.11. Bỏ trống ô DC – B, không phải chuẩn

- Đây là lựa chọn của nhóm, **không** phải quy định của 5G NR. Đường xuống 5G NR **không** bỏ trống DC; bỏ trống DC là cách làm của LTE.
- Nhóm bỏ trống DC vì **phần cứng**: bo USRP bị rò sóng mang (LO leakage), tạo một vạch nhiễu mạnh đúng ở tần số 0. Dữ liệu đặt ở đó sẽ sai.
- Chi phí: mất 1 ô trong 289 ô, khoảng 0.35% dung lượng.

### 3.12. 8064 và 16128 bit – C

```
QPSK : 288 sóng mang con × 14 symbol × 2 bit/điểm = 8064 bit   (vừa đủ 1 slot)
16QAM: 288 × 14 × 4                                = 16128 bit
```

---

## 4. Yêu cầu đầu ra: từ đâu mà có

| Đầu ra | Yêu cầu | Kết quả (04/12/2026) |
|---|---|---|
| BER | **= 0** cho QPSK và 16QAM | 0/8064 và 0/16128 bit sai |
| Test | 16/16 qua | 16/16 qua |
| Chòm sao | Đúng 4 / 16 chấm gọn tại vị trí chuẩn | Đạt |
| Phổ | Khối phẳng ±2.16 MHz, hai bên là dải bảo vệ | Đạt |
| Tín hiệu | 1 slot = 7680 mẫu IQ | Đạt |

### 4.1. BER = 0 – từ toán học

Mọi khối trong chuỗi đều có phép ngược **chính xác**:

| Máy phát | Máy thu | Vì sao ngược chính xác |
|---|---|---|
| `qamMod` | `qamDemod` | Mỗi tổ hợp bit ứng với đúng 1 điểm. Không nhiễu thì điểm thu trùng khít, chọn "điểm gần nhất" luôn đúng |
| `taoLuoi` (`reshape`) | `layLuoi` (`(:)`) | Chỉ xếp lại vị trí, không đổi giá trị |
| IFFT + thêm CP | bỏ CP + FFT | FFT là nghịch đảo của IFFT; CP bị vứt đi nên không ảnh hưởng |

Kênh `rx = tx` không làm gì. Vì vậy **về lý thuyết**, BER phải **đúng bằng 0**, không phải "gần 0". BER khác 0 chỉ có thể do code sai. Đó là lý do BER = 0 là điều kiện đạt.

### 4.2. 16 test qua – từ testplan

Mỗi test đến từ một dòng trong `04_kiem-thu/testplan_buoc1.md`. Mỗi dòng có cột "Căn cứ" trỏ về nguồn A, B hoặc C:
- P3 (CP 40/36): chuẩn, mục 3.8.
- P5 (không dùng DC): lựa chọn của nhóm, mục 3.11.
- O4 (giữ năng lượng): định lý Parseval, cần để SNR ở bước 2 đúng.

Chi tiết từng test: [GIAI-THICH-TEST.md](GIAI-THICH-TEST.md).

### 4.3. Chòm sao 4 / 16 chấm gọn – từ 4.1

Không nhiễu thì mọi điểm thu nằm chồng đúng lên vị trí chuẩn. Toạ độ đến từ việc **chuẩn hoá công suất trung bình bằng 1**:
- QPSK: ±0.71, vì 0.71² + 0.71² = 1.
- 16QAM: ±1/√10 ≈ ±0.32 và ±3/√10 ≈ ±0.95.

### 4.4. Phổ ±2.16 MHz – từ 3.6

Một nửa của 4.32 MHz là 2.16 MHz. Dữ liệu nằm đối xứng quanh tần số 0, nên phổ chiếm từ −2.16 đến +2.16 MHz. Hai bên, đến ±3.84 MHz (= 7.68 / 2), là dải bảo vệ.

---

## 5. Bước 1 không yêu cầu gì

Các phần dưới đây để bước 2 trở đi, **không** phải thiếu sót của bước 1:
- Đường BER theo SNR (cần nhiễu).
- Đồng bộ thời gian (cần lệch thời gian).
- Bù CFO (cần lệch tần số).
- Ước lượng kênh bằng DMRS và cân bằng ZF/MMSE (cần kênh đa đường).
- MIMO 2x2.
- Lọc phổ hoặc cửa sổ hoá (không ảnh hưởng BER).

---

## 6. Tóm tắt một trang

```
CHUẨN 5G NR (A)               NHÓM CHỌN (B)                   TÍNH RA (C)
15 kHz × 2^μ           +      μ = 0                    →      15 kHz
                              FFT 512                  →      fs = 7.68 MS/s
12 sóng mang con/PRB   +      24 PRB                   →      288 sóng mang con, 4.32 MHz
14 symbol/slot (CP thường)
CP 160/144 @ FFT 2048  +      FFT 512 (chia 4)         →      CP 40/36 mẫu
                                                       →      7680 mẫu = 1 ms (khớp chuẩn)
QPSK, 16QAM, ...       +      chọn QPSK, 16QAM         →      8064 / 16128 bit mỗi slot
                              bỏ trống DC (vì bo USRP)
                              SISO, kênh lý tưởng (định nghĩa bước 1)

Yêu cầu đầu ra: BER = 0 (mọi khối có phép ngược chính xác) + 16 test qua (từ testplan)
```

## 7. Tài liệu chuẩn để tra

- **3GPP TS 38.211** – *NR; Physical channels and modulation*: numerology (mục 4.2), khung và slot (4.3), khối tài nguyên (4.4), điều chế (5.1), tạo tín hiệu OFDM và CP (5.3). Tải miễn phí tại trang 3GPP hoặc ETSI (ETSI TS 138 211).
- Giáo trình môn: `references/slides/Wireless communoication - Chapter5 - OFDM-lecture12.pdf` (OFDM, CP).
