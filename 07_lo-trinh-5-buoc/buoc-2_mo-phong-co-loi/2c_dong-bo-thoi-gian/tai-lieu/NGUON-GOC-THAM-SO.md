# Nguồn gốc mọi thứ trong bước 2c

| Nguồn | Nghĩa |
|---|---|
| **A. Chuẩn / lý thuyết** | 3GPP TS 38.211, hoặc tính chất toán học đã biết |
| **B. Lựa chọn của nhóm** | Nhiều cách làm đúng, nhóm chọn một |
| **C. Tính ra từ A và B** | Hệ quả của phép tính |

Tham số OFDM giữ nguyên bước 1; SNR giữ nguyên 2a; kênh TDL-C 100 ns, DMRS, LS, ZF, lùi FFT 8 mẫu giữ nguyên 2b.

---

## 1. Vì sao có bước 2c – B

[Kế hoạch của Nhật](../../../../01_tai-lieu/ke-hoach/ke-hoach-cua-nhat.md), bước 2 mục 2c: thêm lệch thời gian, kèm preamble + đồng bộ. Đặt sau đa đường vì:
- Bo thật (bước 3–5) ghi liên tục, không bao giờ biết khung bắt đầu ở đâu. Không có đồng bộ thì không chạy được trên bo.
- Phải có đa đường trước, để thấy đồng bộ chịu được đa đường (đỉnh tương quan không còn ở đúng một mẫu).

---

## 2. Vì sao dùng preamble riêng, không dùng PSS/SSS của NR – B

NR đồng bộ bằng khối SSB (PSS + SSS + PBCH, TS 38.211 mục 7.4.3): PSS là chuỗi m-sequence dài 127 trên 127 sóng mang con, phát định kỳ 20 ms. Nhóm **không** dùng SSB vì:
- SSB cần cả cấu trúc khung 10 ms và nhiều slot; đề tài chỉ phát từng slot.
- Mục tiêu của đề tài là MIMO-OFDM, không phải tìm cell.

Thay vào đó, đặt một preamble miền thời gian trước mỗi slot, kiểu Wi-Fi (802.11 dùng preamble lặp để đồng bộ và đo CFO). Vẫn dùng **Zadoff-Chu**, là họ chuỗi NR dùng cho PRACH và SRS (TS 38.211 mục 6.3.3.1, 5.2.2), nên vẫn "đúng tinh thần NR".

---

## 3. Preamble

| Thứ | Giá trị | Nguồn | Giải thích |
|---|---|---|---|
| Loại chuỗi | **Zadoff-Chu** | A | Biên độ không đổi; tự tương quan vòng bằng 0 ở mọi độ trễ khác 0 (Chu 1972). Đỉnh tương quan nhọn nhất có thể |
| Công thức | z(n) = exp(−jπun²/L), n = 0..L−1 | A | Dạng cho L chẵn. NR dùng dạng có (n+1) cho L lẻ (PRACH L = 139, 839); cả hai cho cùng tính chất |
| Độ dài L | **256** | B | Bằng nửa Nfft = 512, để [z; z] dài đúng 512 mẫu = 1 symbol OFDM. Dài hơn thì độ lợi tương quan cao hơn nhưng tốn thời gian phát |
| Gốc u | **25** | B (điều kiện A) | Điều kiện: gcd(u, L) = 1. 256 = 2⁸ nên mọi u lẻ đều được. Chọn 25 không có lý do đặc biệt. u = 24 làm hỏng (bài tự thử 1) |
| Lặp 2 lần | [z; z] | B | Cho bước 2d: ước lượng CFO kiểu Schmidl-Cox (1997), đo góc quay giữa hai nửa giống nhau. Tầm đo ±fs/(2L) = ±15 kHz |
| CP | **36 mẫu** | B (từ A) | Bằng CP thường của symbol OFDM (`p.cpLen(2)`; TS 38.211: 144 mẫu ở Nfft 2048, × 512/2048 = 36). Che được đa đường như symbol dữ liệu |
| Tổng độ dài | **548 mẫu** ≈ 71 µs | C | 36 + 512; 548 / 7.68 MHz. Khoảng 7% thời lượng slot 1 ms |
| Biên độ | **0.75** | C | √(288/512): công suất mỗi mẫu 0.5625 bằng công suất trung bình mỗi mẫu OFDM (288 sóng mang con có dữ liệu, công suất 1, chia 512 qua IFFT unitary). Preamble và slot cùng SNR |

---

## 4. Đồng bộ

| Thứ | Giá trị | Nguồn | Giải thích |
|---|---|---|---|
| Phương pháp | Tương quan chéo (bộ lọc phối hợp) với [z; z] | A | Bộ lọc phối hợp cho SNR lớn nhất tại đỉnh khi có AWGN (lý thuyết phát hiện tín hiệu) |
| Quyết định | Đỉnh **lớn nhất** trong bản ghi | B | Đơn giản nhất; mỗi bản ghi có đúng 1 khung. Không có ngưỡng: luôn trả một vị trí, kể cả khi không có khung |
| Độ lợi tương quan | 10·log10(512) ≈ **27 dB** | C | Cộng 512 mẫu cùng pha: tín hiệu tăng 512² lần, nhiễu tăng 512 lần |
| Nhiều anten | Cộng năng lượng tương quan các anten | B | Cho 2f (MIMO); một anten fade thì anten kia bù |

---

## 5. Lệch thời gian trong kênh

| Thứ | Giá trị | Nguồn | Giải thích |
|---|---|---|---|
| Mô hình | Chèn d mẫu 0 trước tín hiệu | B | Máy thu bật trước khi khung tới. Chỉ trễ nguyên mẫu; trễ lẻ (dưới 1 mẫu) đã có sẵn trong các tia TDL |
| Tầm d | **0..2000 mẫu** ngẫu nhiên | B | Lớn hơn nhiều độ dài preamble (548), để máy thu phải thật sự dò tìm. 2000 mẫu ≈ 0.26 ms |
| Thứ tự | Đa đường → trễ → nhiễu | A | Như thực tế: nhiễu sinh ở máy thu, có cả khi chưa có tín hiệu |

---

## 6. Yêu cầu độ chính xác

| Thứ | Giá trị | Nguồn | Giải thích |
|---|---|---|---|
| Không đa đường | Đúng tuyệt đối, kể cả 0 dB | C | Độ lợi 27 dB và tự tương quan ZC bằng 0 ở trễ ≠ 0 |
| Có đa đường | **−8..7 mẫu** | C + B | Dương: lùi FFT 8 mẫu nên muộn tới 7 vẫn trong CP. Âm: cửa sổ lùi tối đa 8 + 8 = 16 < 36 mẫu CP. Ban đầu ghi 0..7; Nhật chốt −8..7 ngày 05/12/2026 sau khi đo thấy −1, −2 |
| BER | Tự đồng bộ ≤ 1.05 × biết vị trí | B | 5% là dung sai thống kê cho 200 slot |
| Bắt nhầm ở 0 dB TDL | 2/1000, ghi nhận là giới hạn | B | Nhật chốt ngày 05/12/2026: chưa thêm ngưỡng phát hiện |

---

## 7. Các con số của script và test – B

| Thứ | Giá trị | Vì sao |
|---|---|---|
| Hình 1 | trễ 1000, TDL-C 10 dB | Đủ xa đầu bản ghi để thấy vùng chỉ có nhiễu |
| Hình 2 | 1000 lần × {0, 10, 20} dB | 1000 lần để thấy sự kiện hiếm (bắt nhầm 2/1000) |
| Hình 3 | 300 slot/điểm, 0..30 dB bước 6 | Như 2b, đủ để BER 10⁻³ có hàng nghìn bit lỗi |
| Seed | `rng(4)` script; `rng(31)`, `rng(32)`, `rng(33)`, `rng(34)` test | Kết quả lặp lại được |

---

## 8. Nguồn

- 3GPP TS 38.211 v17: mục 5.2.2 (chuỗi Zadoff-Chu), 6.3.3.1 (PRACH), 7.4.3 (SSB).
- D. C. Chu, "Polyphase codes with good periodic correlation properties", IEEE Trans. Inf. Theory, 1972.
- T. M. Schmidl, D. C. Cox, "Robust frequency and timing synchronization for OFDM", IEEE Trans. Commun., 1997.
