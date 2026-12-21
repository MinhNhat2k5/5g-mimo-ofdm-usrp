# Testplan nâng cấp máy phát MIMO 2x2 (H1, H2, H3, H4)

Căn cứ: [de-xuat-nang-cap-may-phat.md](../01_tai-lieu/ke-hoach/de-xuat-nang-cap-may-phat.md), [HANDOFF-MIMO.md](../01_tai-lieu/ke-hoach/HANDOFF-MIMO.md).
Hệ: hai bo N210 phát hai luồng cùng lúc ở 144 MHz, 100e6/12 MS/s, mỗi bo một file (`tx0.dat`, `tx1.dat`).

Trạng thái (19/12/2026): **đã chạy trong MATLAB R2025a**: 14/14 test P1–P14 qua; toàn bộ thư mục 160/161 (test hỏng duy nhất là `test_zmq/testZMQThat`, lỗi `MATLAB:Python:PythonUnavailable` vì máy chạy không có Python, không liên quan máy phát).
Số liệu chính thức ở mục "Kết quả khảo sát (MATLAB)". Mục "Mô phỏng nhanh" là bản C# dùng lúc chưa có MATLAB, giữ lại để đối chiếu.
Chạy lại: `startup; runtests('04_kiem-thu')` và `run('07_lo-trinh-5-buoc/buoc-4_usrp-cap/khao_sat_nang_cap_may_phat.m')`.

## Yêu cầu

Giữ nguyên mọi mục ở bảng "Không được tự đổi" của đề xuất: lưới 24 PRB, FFT 512, bỏ ô DC, DMRS 2 cổng symbol 3, preamble 548 mẫu ở cả hai anten, thứ tự bit (nửa đầu lớp 1), file fc32, đoạn lặng 76 923 mẫu, tốc độ mẫu 100e6/12. Giá trị mặc định trong `nrParams.m` (gPhat 0.5) không đổi: các bước cũ vẫn dùng.

### H1 – Tăng biên độ phát
- `ghi_tx_mimo.m` truyền `gPhat = 1/sqrt(2)` vào `nrParams` (ghi đè được bằng biến `gPhat` trước khi chạy).
- In thêm tỉ lệ giá trị I/Q bị cắt và RMS từng anten; cảnh báo `ghi_tx_mimo:catNhieu` nếu tỉ lệ cắt > 0,1%.
- Đạt khi: RMS cao hơn bản cũ 3,0 ± 0,1 dB, mẫu bị cắt < 0,1%, mọi test qua.

### H2 – Giảm PAPR (`giamPAPR.m`)
- `grid = giamPAPR(grid, p, soLan, nguong)`, gọi giữa `chenDMRS` và `taoKhung`. Mỗi lần: IFFT → cắt **I, Q riêng** ở `nguong` × mức DAC → FFT → chỉ giữ 288 sóng mang con. Chỉ ô dữ liệu được thay đổi; DMRS và ô trống trả về giá trị gốc. Preamble không đi qua hàm.
- Mức DAC tính theo đơn vị mẫu IFFT: DAC cắt khi `|Re s|` hoặc `|Im s|` > `sqrt(nLop)/gPhat`.
- `nrParams` thêm `p.soLanPAPR = 0` (tắt) và `p.nguongPAPR = 0.95`.
- **Mặc định vẫn tắt** trong `ghi_tx_mimo.m`. Bật bằng `gPhat = 0.85; soLanPAPR = 2;`. Lý do không bật sẵn: đề xuất ghi rõ gPhat 0.85 là việc cả nhóm quyết.
- Đạt khi: ở cùng mức nhiễu, EVM thấp hơn H1 và mẫu bị DAC cắt < 0,1%.

### H3 – Bộ file 16QAM riêng
- Biến `hauTo` (mặc định rỗng): ghi `tx0<hauTo>.dat`, `tx1<hauTo>.dat`, `mimo_ref<hauTo>.mat`.
- Cuối script xoá các lựa chọn (`modOrder gPhat soLanPAPR hauTo maKenh tocDoMa`), để lần chạy sau không lặng lẽ dùng lại `modOrder = 16` rồi ghi đè bộ QPSK.
- Máy thu: `tenFile = {'rx0_16qam.dat','rx1_16qam.dat'}; tenRef = 'mimo_ref_16qam.mat';` (biến đã có sẵn trong `thu_mimo.m`).
- Đạt khi: tạo hai bộ liên tiếp, bộ QPSK không đổi một byte nào.

### H4 – Mã LDPC (`maHoaLDPC.m`, `giaiMaLDPC.m`)
- `maHoaLDPC(p, tocDo, seed)`: khối truyền tải ngẫu nhiên, cỡ theo `nrTBS` (QPSK, 2 lớp, 24 PRB, 156 ô/PRB), mã bằng `nrDLSCH` ra đúng `nData·nLop·log2(M)` bit; một từ mã cho hai lớp, một khối mỗi slot.
- `ghi_tx_mimo.m`: `maKenh = true` (tốc độ `tocDoMa`, mặc định 0,5). `bits` trong `mimo_ref.mat` là bit **đã mã**, nên `thu_mimo.m` vẫn in BER thô như cũ; thêm biến `ldpc` (tocDo, tbs, tb, dieuChe, nLop, rv). Bộ không mã không có biến `ldpc`.
- `giaiDong` thêm trường `kq.xSlot` [nData x nLop x nSlot] (đề xuất máy thu cho phép thêm trường).
- `giaiMaLDPC(x, p, ldpc)`: LLR bằng `qamdemod` (cùng ánh xạ Gray với `qamMod`), nhiễu ước lượng **theo từng sóng mang con**, từng lớp (quyết định cứng trên 13 symbol, trung bình trượt 5 sóng mang con), giải bằng `nrDLSCHDecoder`. Đây là bản tham chiếu để Thành làm T4; **tốc độ mã 0,5 là đề xuất, cần Thành đồng ý**.
- `thu_mimo.m`: nếu tham chiếu có `ldpc` thì giải mã từng slot, in số slot sai CRC và BER sau giải mã; thêm `kq.loiKhoi`, `kq.nLoiTin`.
- Đạt khi: BER sau giải mã = 0 ở SNR mà BER thô còn khoảng 1e-2.

## Bảng test (`04_kiem-thu/test_nang_cap_may_phat.m`)

| ID | Nhóm | Kiểm tra | Căn cứ |
|---|---|---|---|
| P1 | H1 | Chạy script mặc định và với `gPhat = 0.5`: `p.gPhat` = 1/√2; RMS hai file cao hơn 3,0 ± 0,1 dB; tỉ lệ cắt < 0,1% | Tiêu chí H1 |
| P2 | H1 | Nhiễu cố định (SNR 25 dB khi g = 0,5), H = [1 .5; .4 1], 10 khung qua `giaiDong`: EVM với g = 0,707 < 0,8 × EVM với g = 0,5 | Lợi 3 dB có thật ở máy thu |
| P3 | H2 | `soLan = 0` trả lại đúng lưới vào | Tắt thì không đổi gì |
| P4 | H2 | 16QAM, soLan 2: mọi ô không phải dữ liệu giữ nguyên từng bit; ô dữ liệu có đổi | Máy thu cần DMRS, ô trống |
| P5 | H2 | 50 khung, g = 0,85: có H2 thì tỉ lệ DAC cắt < 0,1% và ít hơn 5 lần so với không có H2 | Mục tiêu giảm đỉnh |
| P6 | H2 | 20 slot, g = 0,85, sau DAC: năng lượng ở dải bảo vệ + ô DC khi có H2 < 0,5 lần khi không có | Phổ sạch hơn |
| P7 | H2 | Như P2: EVM (g 0,85 + H2) < EVM (g 0,707, H1) | Tiêu chí đạt H2 |
| P8 | H2 | Script với `gPhat = 0.85; soLanPAPR = 2`: dựng lại đúng file từ `mimo_ref.mat`; giải không nhiễu BER = 0 | Tham chiếu đủ, máy thu hiểu |
| P9 | H3 | Tạo bộ QPSK rồi bộ `_16qam` cùng thư mục: ba file QPSK không đổi byte nào; bộ 16QAM đúng `modOrder`, đúng độ dài; bộ không mã không có `ldpc` | Tiêu chí H3 |
| P10 | H3 | Cùng workspace: chạy với `modOrder = 16, hauTo` rồi chạy trơn: lần 2 ra QPSK, tên không hậu tố | Không ghi đè nhầm |
| P11 | H4 | QPSK và 16QAM: độ dài từ mã đúng G, bit 0/1, tbs/G trong (0,4; 0,55); giải ký hiệu không nhiễu ra đúng `tb`, CRC đúng | Mã hoá, giải mã khớp nhau |
| P12 | H4 | SNR 12 dB, 10 khung qua `giaiDong`: BER thô > 1e-3 và mọi slot giải mã đúng | Tiêu chí H4 |
| P13 | H4 | Script `maKenh = true` → kênh không nhiễu → `thu_mimo.m` không cảnh báo; mọi slot CRC đúng, 0 bit lỗi | Chạy thông phát – thu |
| P14 | H4 | `kq.xSlot` đúng kích thước, trang cuối bằng `kq.x` | Trường mới của `giaiDong` |
| — | — | Toàn bộ test cũ vẫn qua (126 + test của Thành) | Không phá bước cũ |

Test cũ bị ảnh hưởng vì mặc định của script đổi sang g = 0,707: `test_phat_mimo` T7–T9, T12 và `test_thu_mimo` R13–R15, `test_nang_cap_may_thu` C5 chạy `ghi_tx_mimo.m`. Đã đọc lại từng test: chúng tự đọc `p.gPhat` từ `mimo_ref.mat` hoặc chỉ kiểm BER, nên không cần sửa. Nếu test nào hỏng, báo lại, không sửa test cho qua.

## Kết quả khảo sát (MATLAB, `khao_sat_nang_cap_may_phat.m`)

### H1, H2

Mô hình như bảng H1 của đề xuất: 60 khung QPSK, H = [1 .5; .4 1], máy thu của Nhật (ước lượng kênh từ DMRS, ZF), nhiễu cố định ứng với SNR 25 dB khi g = 0,5. Hình: `06_ket-qua/hinh/nangcap_h1h2_evm.png`.

| Cấu hình | DAC cắt | EVM chỉ do cắt | EVM có nhiễu |
|---|---|---|---|
| g 0,5 (cũ) | 0,0000% | 0,00% | 11,08% |
| **g 0,707 (H1, mặc định mới)** | 0,0135% | 0,30% | **7,83%** |
| g 0,85 | 0,1396% | 1,15% | 6,60% |
| g 1,0 | 0,6593% | 2,86% | 6,21% |
| g 0,85 + PAPR 1 lần | 0,0566% | 1,81% | 6,74% |
| **g 0,85 + PAPR 2 lần (H2)** | **0,0098%** | 2,18% | **6,85%** |
| g 0,85 + PAPR 3 lần | 0,0001% | 2,42% | 6,93% |
| g 0,85 + PAPR 2 lần, ngưỡng 0,90 | 0,0004% | 2,90% | 7,10% |
| g 1,0 + PAPR 3 lần | 0,0041% | 5,40% | 7,70% |

- H1 khớp bảng của đề xuất (7,8%) và **đạt**: RMS +3,0 dB (P1), cắt 0,0135%.
- H2 **đạt tiêu chí**: 6,85% < 7,83%, cắt 0,0098% < 0,1%. Lợi khoảng 1,2 dB so với H1. PAPR 1 lần tốt hơn một chút (6,74%, cắt 0,057%) nhưng sát ngưỡng hơn; chọn 2 lần cho có dư.
- g 0,85 không giảm PAPR cho EVM thấp nhất (6,60%) nhưng cắt 0,14%, vượt ngưỡng 0,1% của nhóm, và phổ tràn ra ngoài băng nhiều hơn (P6).
- Bật H2 (gPhat 0,85) vẫn là việc cả nhóm quyết, theo đề xuất.

### H4

LDPC tốc độ 0,5, 7424 bit thông tin / slot (14 976 bit kênh), QPSK, H = [1 .5; .4 1], CFO 3 kHz, 19 slot mỗi điểm. Hình: `06_ket-qua/hinh/nangcap_h4_ldpc.png`.

| SNR (dB) | 4 | 6 | 8 | 10 | 12 | 14 | 16 |
|---|---|---|---|---|---|---|---|
| BER thô | 2,7e-1 | 1,7e-1 | 1,0e-1 | 5,5e-2 | 2,3e-2 | 5,8e-3 | 8,6e-4 |
| BER sau LDPC | 2,9e-1 | 1,9e-1 | 4,3e-5 | **0** | 0 | 0 | 0 |
| Slot sai CRC | 19 | 19 | 2 | 0 | 0 | 0 | 0 |

H4 **đạt**: BER sau giải mã = 0 khi BER thô còn tới 5,5e-2 (tiêu chí là khoảng 1e-2).

## Mô phỏng nhanh (C#, không phải MATLAB)

Mô hình: kênh phẳng H = [1 .5; .4 1], biết trước kênh (không ước lượng từ DMRS), ZF, QPSK, 40 slot, DAC cắt I, Q ở ±1, nhiễu cố định ứng với SNR 25 dB khi g = 0,5. Vì biết trước kênh nên EVM thấp hơn bảng của đề xuất (bảng đó có ước lượng kênh); chỉ dùng để so tương đối.

| Cấu hình | DAC cắt | EVM chỉ do cắt | EVM có nhiễu |
|---|---|---|---|
| g 0,5 (cũ) | 0,0001% | 0,00% | 8,45% |
| **g 0,707 (H1)** | 0,016% | 0,33% | **5,99%** |
| g 0,85 | 0,17% | 1,20% | 5,11% |
| g 1,0 | 0,77% | 2,94% | 5,15% |
| g 0,85, cắt theo \|s\| ở 2,4·rms, 2 lần | 0,15% | 1,91% | 5,33% |
| g 0,85, cắt I/Q ở 0,85 DAC, 2 lần | 0,0000% | 3,97% | 6,36% |
| g 0,85, cắt I/Q ở 1,0 DAC, 2 lần | 0,16% | 1,86% | 5,31% |
| g 0,85, cắt I/Q ở 0,95 DAC, 3 lần | 0,0003% | 2,50% | 5,57% |
| **g 0,85, cắt I/Q ở 0,95 DAC, 2 lần (H2)** | **0,011%** | 2,26% | **5,46%** |
| g 1,0, cắt I/Q ở 0,95 DAC, 3 lần | 0,001% | 5,54% | 6,97% |

Đọc bảng:
- Tỉ lệ cắt và EVM chỉ do cắt của H1 khớp bảng đo của đề xuất (0,014%, 0,3% / 1,2% / 2,9% / 6,3%), nên mô hình đáng tin để so.
- Cắt theo |s| (bản đề xuất ban đầu) **không** đủ: ở g 0,85 vẫn còn 0,15% mẫu bị DAC cắt. Phải cắt I, Q riêng cho khớp DAC.
- H2 (g 0,85, cắt I/Q 0,95, 2 lần) hạ EVM từ 5,99% xuống 5,46% (khoảng 0,8 dB) với mẫu bị cắt 0,011%. Lợi ít vì méo trong băng của cắt đỉnh vẫn còn; lợi chính là phổ ngoài băng sạch hơn.

## Thay đổi

- 19/12/2026: viết yêu cầu, test P1–P14 và code H1–H4. Chưa chạy trong MATLAB.
- 19/12/2026: chạy MATLAB lần đầu: 12/14 qua. Hai lỗi:
  - P8 hỏng vì **test thiết kế sai**: file chỉ có 3 khung mà `quaKenh` cắt ngẫu nhiên tới 4000 mẫu đầu, chỉ còn 1 slot (test đòi ≥ 2). Sửa test: không cắt đầu bản ghi. Yêu cầu của P8 giữ nguyên.
  - P12 hỏng vì **lỗi code** trong `giaiMaLDPC`: 1/9 slot sai CRC ở SNR 12 dB (BER thô 2,1%). Slot đó EVM 71–83% do vài ô bị ZF khuếch đại nhiễu rất lớn; dùng một mức nhiễu cho cả lớp thì các ô đó cho LLR lớn mà sai dấu. Sửa: ước lượng nhiễu theo từng sóng mang con. Sau khi sửa slot đó giải đúng; không sửa test.
  - Chạy lại: 14/14 qua, toàn bộ 160/161 (chỉ `testZMQThat` thiếu Python).
