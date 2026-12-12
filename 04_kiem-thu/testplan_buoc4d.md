# Testplan bước 4d – Khứ hồi MIMO 2x2 qua kênh có nhiễu (bước B3 của kế hoạch MIMO)

Trạng thái: Nhật duyệt 12/12/2026. Đã làm xong: 12/12 test của bước này qua, toàn bộ 126/126 test MATLAB qua.
Kế hoạch: [KE-HOACH-MIMO-2BO.md](../01_tai-lieu/ke-hoach/KE-HOACH-MIMO-2BO.md). Máy phát: [4b](testplan_buoc4b.md). Máy thu: [4c](testplan_buoc4c.md).

## Câu hỏi B3 phải trả lời

1. Với từng `cond(H)`, cần SNR bao nhiêu để **cả hai luồng** có EVM < 15%?
2. ZF có đủ không, hay phải thêm MMSE?
3. Đồng bộ còn chạy khi có nhiễu và preamble yếu hoặc mất ở một anten thu không?

## Yêu cầu

Các mục ghi **(đề xuất)** đã được duyệt cùng testplan.

- **Định nghĩa SNR:** tại máy thu, công suất tín hiệu trên một ô chia công suất nhiễu trên một ô, trung bình hai anten thu. Tín hiệu đã gồm kênh, g = 0,5 và 1/√2. Định nghĩa này khác `snrdB` của `kenhTruyen` (tính theo tín hiệu phát có công suất 1), nên kết quả so được với số đo trên bo.
- **Hàm `motDiemMimo(c)`** (ở `02_mo-phong/kenh-truyen/`) chạy một điểm khảo sát qua đúng máy phát 4b và các hàm máy thu 4c. `c` gồm: `H` (2x2) hoặc `tdl`, `snrdB`, `modOrder`, `nSlot`, `kieu` ('ZF' hoặc 'MMSE'), `cfoHz`. Trả BER, EVM từng lớp, số khung tìm sai vị trí, SNR thật đã tạo.
  - MMSE dùng phương sai nhiễu **biết trước** của mô phỏng. Đây là mức tốt nhất MMSE có thể đạt, đủ để quyết định có đáng làm không.
- **Đo SNR ở máy thu (đề xuất):** hàm `doSNR(slot, p)` trả SNR từng anten thu, lấy nhiễu từ các ô FFT trống ngoài băng tín hiệu (cách tâm 154–190 ô). `giaiDong` thêm `kq.snrdB`, `thu_mimo.m` in ra. Cần số này để đối chiếu bo thật với mô phỏng ở cùng SNR (bước C4).
- **Script `khao_sat_mimo.m`** (ở `buoc-4_usrp-cap/`) vẽ ba hình:
  1. EVM của luồng xấu hơn theo SNR, với `cond(H)` = 1; 2,63; 5; 10. H = [1 a; a 1], a = (cond − 1)/(cond + 1). Kẻ ngang mức 15%.
  2. BER theo SNR, ZF và MMSE, với `cond(H)` = 2,63 và 10, QPSK và 16QAM.
  3. BER theo SNR qua TDL-C 100 ns 2x2, ZF và MMSE. Kênh này khắc nghiệt hơn cự ly vài mét trong phòng.
- In bảng **SNR cần để EVM < 15%** theo `cond(H)`.

## Dự đoán trước khi đo

Với ZF, kênh phẳng: EVM² của luồng t = k · σ² · [(HᴴH)⁻¹]ₜₜ.
- k = 1 nếu biết kênh chính xác.
- Ước lượng từ DMRS thêm tối đa σ²/2 cho mỗi đường kênh, hai đường cộng lại thành k ≤ 2. Nội suy trung bình bớt nhiễu, nên dự đoán k ≈ 1,67.

| `cond(H)` | SNR cần, k = 1 | SNR dự đoán, k = 1,67 | SNR cần, k = 2 |
|---|---|---|---|
| 1 | 16,5 dB | 18,7 dB | 19,5 dB |
| 2,63 | 20,0 dB | 22,3 dB | 23,0 dB |
| 5 | 24,8 dB | 27,0 dB | 27,8 dB |
| 10 | 30,5 dB | 32,8 dB | 33,6 dB |
| 20 | 36,5 dB | 38,7 dB | 39,5 dB |

Nếu đúng, ngưỡng `cond(H)` < 10 phải đi kèm SNR khoảng 33 dB. SNR chỉ 25 dB thì cần `cond(H)` dưới khoảng 4.

## Bảng test

File test: `test_khuhoi_mimo.m`. Mặc định QPSK, kênh phẳng, CFO ngẫu nhiên trong ±3 kHz.

| ID | Kiểm tra | Căn cứ |
|---|---|---|
| K1 | `motDiemMimo`, 20 slot, SNR đặt 10, 20, 30 dB: SNR thật lệch < 0,2 dB so với SNR đặt | Định nghĩa SNR |
| K2 | Không nhiễu, `cond(H)` = 1; 2,63; 10, QPSK và 16QAM: BER = 0, không khung nào sai vị trí | Chuỗi đúng |
| K3 | `cond(H)` = 2,63, SNR 25 và 30 dB, 50 slot: EVM² từng lớp chia cho σ²·[(HᴴH)⁻¹]ₜₜ nằm trong [1; 2,1] | Công thức dự đoán, biên k = 1 và k = 2, dư 5% |
| K4 | SNR tăng 10 → 30 dB, bước 5: EVM từng lớp giảm đều | Không có sàn lỗi bất thường |
| K5 | SNR 25 dB, `cond(H)` = 1; 2,63; 5; 10: EVM tăng theo `cond(H)` | Kênh xấu thì khó tách |
| K6 | `cond(H)` = 2,63, SNR 24 dB, 50 slot: EVM < 15% ở cả hai luồng | Cao hơn biên k = 2 (23,0 dB) 1 dB |
| K7 | `cond(H)` = 10, SNR 15 dB, 16QAM, cùng seed: BER(MMSE) ≤ BER(ZF) | Như E3 của bước 2f |
| K8 | SNR 15 dB, H = [1 0.5; 0.4 1], 200 khung: 100% khung tìm đúng trong ±2 mẫu | Máy thu lùi FFT 8 mẫu nên chịu được ±2 |
| K9 | Như K8 với H = [1 −1; 1 1] (preamble mất ở anten thu 1) | Phần T11 của 4b để lại cho B3 |
| K10 | `doSNR` so với SNR thật từng anten, 10–30 dB, kênh phẳng: lệch trung bình < 1 dB | Đo được SNR trên bản ghi |
| K11 | `doSNR` khi anten thu 2 nhận tín hiệu yếu hơn 10 dB, cùng mức nhiễu: hai giá trị chênh 10 ± 1 dB | Đo riêng từng bo |
| K12 | `giaiDong` trên dòng 10 khung, SNR 25 dB: `kq.snrdB` [2 x N], trung bình lệch < 1 dB. SISO: [1 x N] | Nối vào máy thu |
| — | Mọi test MATLAB cũ (114 test) vẫn qua | Không phá phần đã có |

Hình và bảng khảo sát không có ngưỡng đạt; chúng là kết quả để quyết định.

## Cách quyết định ZF hay MMSE

Giữ ZF nếu tại điểm ZF đạt EVM 15%, với `cond(H)` ≤ 10, BER của ZF không quá 2 lần BER của MMSE (đề xuất). Nếu quá, thêm MMSE vào `giaiDong`, dùng nhiễu từ `doSNR`.
So bằng BER, không so bằng EVM: MMSE co điểm chòm sao về gốc nên EVM của nó không so trực tiếp được với ZF.

## Kết quả khảo sát (12/12/2026, `khao_sat_mimo.m`)

SNR cần để EVM của luồng xấu hơn < 15% (ZF, QPSK, kênh phẳng, 30 slot mỗi điểm), và BER 16QAM tại đúng SNR đó (100 slot):

| `cond(H)` | Dự đoán (k = 1,67) | Mô phỏng | BER ZF | BER MMSE | Tỉ số |
|---|---|---|---|---|---|
| 1 | 18,7 dB | 18,8 dB | 1,15e-3 | 1,14e-3 | 1,01 |
| 2,63 | 22,3 dB | 22,4 dB | 1,18e-3 | 1,10e-3 | 1,08 |
| 5 | 27,0 dB | 27,2 dB | 1,14e-3 | 1,01e-3 | 1,13 |
| 10 | 32,8 dB | 32,9 dB | 1,21e-3 | 1,06e-3 | 1,15 |

- **Giữ ZF:** tỉ số lớn nhất 1,15, dưới ngưỡng 2 lần.
- Ở SNR thấp hơn, MMSE có lợi hơn: QPSK, `cond(H)` = 10, BER của ZF gấp 2,4 lần ở 25 dB. Vùng đó EVM đã vượt 15%.
- Qua TDL-C 100 ns, QPSK, 35 dB, BER vẫn còn 5,9e-4 (ZF) và 4,5e-4 (MMSE): một số slot gặp kênh gần suy biến.
- Hình: `06_ket-qua/hinh/buoc4d_evm-theo-snr.png`, `buoc4d_ber-zf-mmse.png`, `buoc4d_ber-tdlc.png`.

## Giới hạn

- Kênh phẳng và TDL-C chỉ là mô hình. `cond(H)` thật phải đo ở C2.
- Nhiễu mô phỏng là trắng. Trên bo, bộ lọc CIC làm phổ thấp dần ra mép, nên nhiễu đo ở ô trống thấp hơn nhiễu ở giữa băng và `doSNR` sẽ **báo cao hơn thật**. Ước tính ở cách tâm 154–190 ô: 5–8 dB nếu tốc độ mẫu là 100e6/13, 1–2 dB nếu là 100e6/12.

## Thay đổi

- 12/12/2026: trước khi có code cả 12 test fail như mong đợi; sau khi có code cả 12 qua ngay, không sửa test nào.
