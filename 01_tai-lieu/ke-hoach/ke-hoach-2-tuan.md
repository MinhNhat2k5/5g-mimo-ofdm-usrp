# Kế hoạch 2 tuần: MIMO-OFDM 5G NR trên USRP

Thời gian: 03/12/2026 – 16/12/2026 (14 ngày). Nhóm 4 người.
Phần cứng: **1 bo USRP N210** (1 kênh TX + 1 kênh RX, phát và thu cùng lúc được).
Kết quả cuối:
- SISO-OFDM khung 5G NR chạy thật trên N210 (loopback dây, rồi qua anten): chòm sao, BER/EVM.
- 2x2 MIMO-OFDM: mô phỏng đầy đủ + MIMO "ảo" dùng kênh đo thật từ N210 (xem mục 3, ngày 8–10).
- Báo cáo nêu rõ giới hạn: 1 bo không phát 2 luồng đồng thời được.

## 0. Việc phải chốt ngay (ngày 1)

- **Bo: USRP N210** (mỗi bo 1 kênh TX + 1 kênh RX, master clock 100 MHz, GigE).
  - Cổng phát: `TX/RX`; cổng thu: `RX2`. Loopback: `TX/RX` → attenuator 30 dB → `RX2`.
  - TX và RX cùng bo dùng chung clock: không có lệch tần số giữa phát/thu khi loopback, CFO ≈ 0. Muốn kiểm thử khối bù CFO thì cộng CFO giả trong MATLAB.
  - Hỏi lab mượn thêm 1 bo N210 nếu được: có 2 bo thì phát/thu tách rời, CFO thật, sát thực tế hơn.
  - Xem daughterboard (WBX/SBX/CBX...) để chọn tần số sóng mang.
- Kiểm tra MATLAB: `ver` phải có Communications Toolbox và Support Package for USRP Radio. 5G Toolbox là tuỳ chọn.
- Thử kết nối: `findsdru` phải thấy bo (N2xx mặc định IP `192.168.10.2`, đặt card mạng PC `192.168.10.1`).
- Có cáp SMA + **attenuator 30 dB** để loopback có dây. Không nối TX thẳng vào RX khi chưa có suy hao: có thể hỏng đầu thu.

## 1. Tham số hệ thống (chốt ngày 1, ghi vào `02_mo-phong/tham-so/nrParams.m`)

| Tham số | Giá trị | Lý do |
|---|---|---|
| Numerology μ | 0 (Δf = 15 kHz) | Sample rate thấp, N2xx qua GigE chạy ổn |
| NFFT | 512 | |
| Sample rate | 7.68 MS/s (chuẩn) | = 512 × 15 kHz; N210 không đặt được đúng giá trị này, xem mục 1b |
| Số subcarrier dùng | 24 PRB × 12 = 288 | ~4.3 MHz băng thông |
| CP | Normal CP, 14 symbol/slot | Đúng chuẩn NR |
| Điều chế | QPSK, rồi 16QAM | |
| Pilot | DMRS kiểu NR (type 1, comb-2), 2 port trực giao cho 2 layer | Ước lượng kênh MIMO |
| Đồng bộ | Preamble (PSS-like, chuỗi Zadoff-Chu) đầu frame | Tìm điểm bắt đầu + CFO |
| Tần số sóng mang | 915 MHz hoặc 2.45 GHz (theo daughterboard, theo phòng lab) | |

**1b. Sample rate trên N210:** master clock 100 MHz, sample rate = 100e6 / số nguyên. 7.68 MS/s không chia hết. Chọn một trong hai:
- Giữ NFFT=512, đặt fs = 100e6/16 = 6.25 MS/s, Δf thực = 12.2 kHz (lệch chuẩn, ghi rõ trong báo cáo); hoặc
- Resample 7.68 ↔ 6.25 MS/s trong MATLAB (`resample`), giữ đúng chuẩn. Đề xuất: cách 1 cho nhanh, cách 2 nếu thừa thời gian.

## 2. Phân công

| Người | Phụ trách chính | Thư mục |
|---|---|---|
| A | Máy phát: bit → QAM → layer mapping → resource grid → OFDM + CP, chèn DMRS, preamble | `02_mo-phong/may-phat/` |
| B | Đồng bộ: dò preamble, ước lượng/bù CFO, cắt khung | `02_mo-phong/may-thu/` |
| C | Ước lượng kênh DMRS, cân bằng ZF/MMSE 2x2, giải điều chế, BER/EVM; mô hình kênh | `02_mo-phong/may-thu/`, `02_mo-phong/kenh-truyen/` |
| D | USRP: cài đặt, loopback, script phát/thu, thu IQ; trưởng nhóm báo cáo | `03_phan-cung-usrp/`, `01_tai-lieu/bao-cao/` |

Mỗi người viết test cho phần của mình trong `04_kiem-thu/` **trước** khi viết code (`runtests('04_kiem-thu')`).
Mỗi tính năng làm trên nhánh riêng, mở Pull Request, một người khác review rồi mới merge vào `main`.

## 3. Lịch theo ngày

### Tuần 1: mô phỏng chạy hết chuỗi

| Ngày | Mục tiêu | Ai | Xong khi |
|---|---|---|---|
| 1 (03/12) | Chốt bo, tham số, phân công. D cài support package, `findsdru` thấy bo | Cả nhóm | `nrParams.m` có trên `main`; ảnh chụp `findsdru` |
| 2 (04/12) | A: QAM + OFDM SISO. C: kênh AWGN. D: phát sine 100 kHz, thu lại, thấy phổ | A, C, D | Test OFDM mod→demod không nhiễu cho BER = 0 |
| 3 (05/12) | SISO end-to-end qua AWGN, vẽ BER theo SNR, so lý thuyết | A, C | Đường BER QPSK sát lý thuyết (sai < 1 dB) |
| 4 (06/12) | B: preamble Zadoff-Chu, dò thời gian, bù CFO. D: loopback có dây, phát/thu 1 khung OFDM SISO | B, D | Mô phỏng: khử được CFO ±5 kHz. Bo: lưu được IQ vào `05_du-lieu/iq-tho/` |
| 5 (07/12) | **Mốc 1:** xử lý offline IQ thu từ bo (SISO), ra chòm sao QPSK | B, C, D | Chòm sao QPSK rõ 4 cụm từ dữ liệu thật |
| 6 (08/12) | A: 2 layer, DMRS 2 port. C: kênh Rayleigh 2x2 / TDL | A, C | Grid 2 anten đúng vị trí DMRS (test so với bảng) |
| 7 (09/12) | C: ước lượng kênh + ZF/MMSE 2x2. **Mốc 2:** MIMO 2x2 mô phỏng, BER theo SNR | C, A | BER MMSE ≤ ZF; có hình trong `06_ket-qua/hinh/` |

### Tuần 2: chạy trên bo thật

| Ngày | Mục tiêu | Ai | Xong khi |
|---|---|---|---|
| 8 (10/12) | SISO qua anten (TX/RX và RX2 mỗi cổng 1 anten, cách nhau ≥ 1 m); sửa ngưỡng dò preamble, DC offset, IQ imbalance | B, D | EVM < 15% với QPSK qua anten |
| 9 (11/12) | MIMO "ảo" bước 1: đo 4 kênh h11, h12, h21, h22 bằng cách đặt anten ở 2 vị trí phát × 2 vị trí thu (cách nhau ≥ λ/2), mỗi cấu hình phát khung DMRS, lưu IQ | D, C | 4 file IQ + 4 ước lượng kênh theo subcarrier |
| 10 (12/12) | MIMO "ảo" bước 2: ghép H 2x2 thật từ 4 lần đo, chạy chuỗi 2x2 (tx → H đo + nhiễu → ZF/MMSE) | C, A | Chòm sao 2 layer tách được dùng kênh thật; so sánh với Rayleigh mô phỏng |
| 11 (13/12) | **Mốc 3:** thử 16QAM trên bo thật; đo BER/EVM theo gain TX | Cả nhóm | Bảng BER/EVM SISO thật, lưu IQ |
| 12 (14/12) | Đo đủ số liệu: nhiều vị trí, so ZF/MMSE, so mô phỏng | C, D | Bảng kết quả + hình |
| 13 (15/12) | Viết báo cáo + slide; script demo chạy 1 lệnh | D (chính), cả nhóm | `03_phan-cung-usrp/run_demo.m` chạy được; bản nháp báo cáo |
| 14 (16/12) | Dự phòng + tổng duyệt demo | Cả nhóm | Demo chạy 3 lần liên tiếp không lỗi |

## 4. Rủi ro và phương án dự phòng

| Rủi ro | Dấu hiệu | Dự phòng |
|---|---|---|
| Giảng viên yêu cầu MIMO phát đồng thời thật | Khi duyệt đề cương | Mượn thêm bo (cần 4 N210 + 2 cáp MIMO) hoặc 1 bo B210 (2x2 trên một bo) |
| Rò TX sang RX trên cùng bo | RX thấy tín hiệu khi đã rút cáp | Giảm gain TX, tăng khoảng cách anten |
| Mất mẫu (overflow `O`/underflow `U`) | Cảnh báo trong MATLAB | Giảm sample rate; chạy thu ra file rồi xử lý offline thay vì thời gian thực |
| Không dò được preamble | Đỉnh tương quan thấp | Tăng gain TX, tăng độ dài preamble, kiểm tra attenuator |
| CFO lớn | Chòm sao xoay | Bù CFO thô bằng preamble + tinh bằng CP/DMRS |
| Trễ tiến độ | Mốc 1 hoặc 2 trễ quá 1 ngày | Bỏ 16QAM và kênh TDL; giữ QPSK + AWGN/Rayleigh |

## 5. Quy tắc làm việc nhóm

- Họp 15 phút mỗi tối: hôm nay xong gì, mai làm gì, vướng gì.
- Không push thẳng `main`; mọi thay đổi qua Pull Request.
- Không commit IQ lớn (`05_du-lieu/iq-tho/` đã nằm trong `.gitignore`); chia sẻ qua Drive.
- Hàm nhận và trả tham số qua struct `p` từ `nrParams.m`, không hard-code số.
