# Giải thích hình bước 4

Ba hình khảo sát vẽ bằng `khao_sat_mimo.m` ngày 12/12/2026. **Tất cả là mô phỏng.** Hình chòm sao từ bo chưa có.

SNR trong cả ba hình là công suất tín hiệu chia nhiễu **trên một ô, tại máy thu**, trung bình hai anten thu.

---

## Hình 1 – `buoc4d_evm-theo-snr.png`: cần SNR bao nhiêu

![](../../../06_ket-qua/hinh/buoc4d_evm-theo-snr.png)

**Trục:** ngang là SNR; dọc là EVM của luồng xấu hơn (thang log). Mỗi đường một mức `cond(H)`. QPSK, ZF, kênh phẳng, 30 slot mỗi điểm. Đường đứt là mức đạt 15%.

| `cond(H)` | SNR cần để EVM < 15% | Công thức dự đoán |
|---|---|---|
| 1 | 18,8 dB | 18,7 dB |
| 2,63 | 22,4 dB | 22,3 dB |
| 5 | 27,2 dB | 27,0 dB |
| 10 | 32,9 dB | 32,8 dB |

**Đọc hình:**
1. **Các đường song song, dốc xuống:** SNR tăng 20 dB thì EVM giảm 10 lần. EVM do nhiễu quyết định, không có sàn lỗi trong dải đã đo.
2. **`cond(H)` càng lớn, đường càng dịch sang phải.** Từ 1 lên 10 phải trả thêm khoảng 14 dB. Vì vậy đặt anten tốt có thể đáng giá hơn tăng công suất.
3. **Khớp công thức** EVM² = k·σ²·[(HᴴH)⁻¹]ₜₜ với k ≈ 1,67 trong 0,2 dB. Phần vượt quá 1 của k là do ước lượng kênh cũng dính nhiễu.
4. **Góc trái phía trên không còn đều** (đường cond 5 vọt lên ở 12 dB): ước lượng kênh sai nhiều, có ô H ước lượng gần suy biến nên ZF nhân nhiễu lên rất lớn. Vùng đó không dùng được, không cần so giữa các đường.

## Hình 2 – `buoc4d_ber-zf-mmse.png`: ZF hay MMSE

![](../../../06_ket-qua/hinh/buoc4d_ber-zf-mmse.png)

**Trục:** ngang là SNR, dọc là BER. Trái QPSK, phải 16QAM. Điểm nằm ở 10⁻⁶ nghĩa là **không gặp lỗi nào** trong số bit đã chạy, không phải BER đúng bằng 10⁻⁶.

**Đọc hình:**
1. **MMSE luôn tốt hơn hoặc bằng ZF**, rõ nhất khi `cond(H)` = 10 và SNR thấp: QPSK ở 25 dB, 4,3e-3 so với 1,8e-3.
2. **Ở vùng làm việc, chênh lệch nhỏ.** Tại SNR mà ZF vừa đạt EVM 15%, BER 16QAM của ZF chỉ gấp 1,01 đến 1,15 lần MMSE. Vì vậy máy thu dùng ZF.
3. MMSE ở đây được **biết trước** phương sai nhiễu, tức là trường hợp tốt nhất của nó.

## Hình 3 – `buoc4d_ber-tdlc.png`: kênh đa đường

![](../../../06_ket-qua/hinh/buoc4d_ber-tdlc.png)

TDL-C 100 ns, 2x2, QPSK, 100 slot mỗi điểm. Kênh này khắc nghiệt hơn cự ly vài mét trong phòng.

| SNR (dB) | ZF | MMSE |
|---|---|---|
| 15 | 4,3e-2 | 3,0e-2 |
| 25 | 5,0e-3 | 3,5e-3 |
| 35 | 5,9e-4 | 4,5e-4 |

**Đọc hình:** BER giảm chậm, khoảng 10 lần mỗi 10 dB, không rơi dốc như hình 2. Một số slot gặp kênh yếu hoặc gần suy biến và gây phần lớn lỗi. Tăng SNR không chữa hẳn được; cần mã kênh hoặc phân tập.

## Hình 4 – `buoc4_chom-sao-mimo.png`: chòm sao từ bo

**Chưa có**, do `thu_mimo.m` vẽ khi giải bản ghi thật. Khi có, đọc như sau:

| Thấy | Nghĩa là |
|---|---|
| 4 cụm gọn ở cả hai luồng (QPSK) | Tách luồng tốt |
| Một luồng gọn, một luồng nhoè | Anten **phát** của luồng nhoè yếu. Mô phỏng ở khoảng 25 dB: anten phát 2 yếu 10 dB cho EVM 12% / 36% |
| Cả hai xấu đi, một luồng xấu hơn | Một anten **thu** yếu. Cùng điều kiện, anten thu 2 yếu 10 dB cho EVM 20% / 34% (cân bằng: 11% / 11%) |
| Cả hai nhoè, SNR thấp hoặc `cond(H)` lớn | Tín hiệu yếu, hoặc hai luồng khó tách |
| Cả hai nhoè, SNR và `cond(H)` đều tốt | Hai file thu lệch giờ quá 3 mẫu: kiểm cáp MIMO, và hai file có cùng một lần ghi không |
| Cụm kéo thành cung tròn | Pha còn trôi: kiểm đồng bộ hai bo |
