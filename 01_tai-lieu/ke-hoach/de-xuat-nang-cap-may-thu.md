# Đề xuất nâng cấp máy thu của Thành để chạy trên bo N210 thật

Người viết: Nhật (phần cứng), 10/12/2026. Gửi: Thành (máy thu), Hưng (máy phát).
Phạm vi: máy thu trong `02_mo-phong/tham-chieu-5g-toolbox/` và `03_phan-cung-usrp/thu-phat-file/` (PR #1).

**Nguyên tắc:** giữ máy thu **đơn giản**. Bản hiện tại đã dùng thư viện cho hầu hết các khâu (`nrOFDMDemodulate`, `nrChannelEstimate`, `nrExtractResources`, `nrEqualizeMMSE`, `nrPDSCHDecode`, `comm.EVM`); chỉ phần đồng bộ/CFO tự viết. Đề xuất **ưu tiên hàm thư viện khi nó hợp lý hơn**, không thay những phần đang ổn; khi thư viện không có thì thêm vài dòng. Các hàm đã kiểm có trong MATLAB R2025a trên máy Nhật: `nrTimingEstimate`, `nrChannelEstimate`, `nrEqualizeMMSE`, `nrPDSCHDecode`, `nrPDSCHPTRS`, `nrPDSCHPTRSIndices`, `comm.EVM`.

---

## 0. Hiện trạng (đã chạy kiểm 10/12/2026)

- `test_pipeline_5g_toolbox.m`: **5/5 test qua** (không nhiễu, CFO 1.5 kHz, khứ hồi file complex64).
- Điểm mạnh, giữ nguyên: chuỗi PDSCH chuẩn NR (`nrPDSCH` / `nrPDSCHDecode` có xáo trộn bit), `nrChannelEstimate` tự ước lượng nhiễu, `nrEqualizeMMSE`, đọc/ghi complex64 đúng định dạng GNU Radio.
- Điểm chưa sẵn sàng cho bo thật: liệt kê ở mục 1, xếp theo mức ưu tiên.

## 1. Bảng đề xuất

| # | Ưu tiên | Vấn đề hiện tại (bằng chứng) | Đề xuất (thư viện) | Thay đổi code |
|---|---|---|---|---|
| U1 | **Bắt buộc** | Ô DC chở dữ liệu: đo phổ một symbol của lưới 24 PRB, ô FFT số 0 có biên độ 0.78 (như các ô khác). N210 bị rò LO đúng ở DC → ô đó luôn sai, kéo EVM lên | **Lệch LO trong GNU Radio**: khối UHD đặt tune request `uhd.tune_request(fc, lo_off)` với `lo_off` ≈ 2–5 MHz (ngoài băng 4.3 MHz) ở **cả** Sink và Source. Rò LO rơi ra ngoài băng, máy thu không đổi gì | 0 dòng MATLAB; sửa 2 khối GNU Radio |
| U2 | **Bắt buộc** | Tốc độ mẫu lệch nhóm: máy thu resample từ 10 hoặc 6.25 MS/s; phần cứng chốt 100/13 ≈ 7.692 MS/s (N210 chỉ chạy 100 MHz/N) | Chạy bo ở **100e6/13**, **bỏ resample**: mẫu vẫn là lưới 512 điểm, chỉ khoảng cách sóng mang con thành 15.024 kHz (lệch 0.16%, không ảnh hưởng giải). Giữ `resample_rx` làm tuỳ chọn | Xoá 1 dòng resample trong `rx_*_file.m`; đặt `samp_rate = 100e6/13` trong GNU Radio |
| U3 | **Bắt buộc** | `syncAndCfo` chỉ lấy **một** khung, báo lỗi nếu khung thiếu; file thu từ bo dài hàng triệu mẫu, có đoạn đầu chưa ổn định (vài ms đầu sau khi bật) | Dùng **`nrTimingEstimate(carrier, rx, refGrid)`** (5G Toolbox, tương quan với lưới DMRS đã biết) trên **từng cửa sổ** của file; lặp qua mọi khung trọn vẹn, giải hết, báo EVM/BER trung bình và từng khung. Bỏ ~10 ms đầu file | Thay `xcorr` bằng `nrTimingEstimate`; thêm vòng lặp ~10 dòng |
| U4 | Nên có | CFO ước lượng từ CP của **một** symbol (36 mẫu): tầm ±7.5 kHz, nhạy nhiễu; test chỉ thử 1.5 kHz không nhiễu. Loopback 1 bo: CFO ≈ 0 nên tạm ổn; qua anten / 2 bo thì không | (a) Trung bình tương quan CP trên **cả 14 symbol** (vẫn ±7.5 kHz, giảm nhiễu ~11 dB) – 3 dòng. (b) Phần pha còn dư: bật **PT-RS** ở máy phát (`pdsch.EnablePTRS = 1`) và dùng `nrPDSCHPTRS` / `nrPDSCHPTRSIndices` để bù pha từng symbol – đúng cách chuẩn NR làm | (a) sửa vòng `syncAndCfo`; (b) 1 dòng cấu hình + ~8 dòng bù pha |
| U5 | Nên có | Biên độ: `exportComplex64Frame` chia theo **đỉnh từng khung** rồi × 0.7. Công suất phát đổi theo khung nên SNR đo không so được giữa các lần | Hệ số **cố định** (ví dụ `0.7 / đỉnh lớn nhất đo trên nhiều khung`), ghi vào `tx_ref.mat`. Máy thu không cần sửa (`nrChannelEstimate` coi hệ số là một phần của kênh) | 2 dòng ở phía phát |
| U6 | Nên có | Không kiểm **ADC bão hoà** ở máy thu: gain RX cao thì |I|, |Q| chạm 1, chòm sao méo mà không ai biết | Máy thu in tỉ lệ mẫu có max(|I|, |Q|) > 0.9; nếu > 0.1% thì báo "giảm gain RX" | 2 dòng |
| U7 | Nên có | Chỉ in BER/EVM; bước 5 cần **SNR đo được** để đối chiếu với mô phỏng | Lấy `noiseEst` từ `nrChannelEstimate` (đã có): SNR ≈ 10·log10(mean(|H|²)/noiseEst); in ra cùng EVM | 1 dòng |
| U8 | Cho MIMO | `rx_mimo_file.m` cần **2 file thu cùng lúc** (`rx0`, `rx1`); 1 bo N210 chỉ thu 1 kênh | **MIMO "ảo"** bằng 4 lần ghi: phát `tx0.dat` (lớp 1, đã có từ `run_mimo_sim`), thu ở vị trí anten B1 rồi B2; tương tự `tx1.dat`. Mỗi bản ghi căn bằng `nrTimingEstimate`, cắt cùng độ dài, rồi **cộng**: `rx_r = rx(tx0,B_r) + rx(tx1,B_r)`. Đưa `[rx_1 rx_2]` vào `decodeNrRx` như cũ (DMRS 2 cổng tự tách kênh; pha lệch giữa các lần ghi chỉ làm đổi H) | Script mới ~25 dòng, dùng lại toàn bộ hàm |
| U9 | Dọn | `decodeNrRx` đánh giá EVM bằng `comm.EVM` mới mỗi lần; `rx_siso_file.m` đọc nhầm `tx.dat` (ghi chú "đổi thành rx.dat") | Tham số hoá tên file đầu vào; giữ `comm.EVM` (đúng là thư viện) | Vài dòng |

## 2. Thứ tự làm đề xuất

1. **U2 + U1 + U3** trước khi lên bo: không có ba cái này thì lần chạy đầu khó ra kết quả.
2. Loopback cáp (TX/RX → **suy hao 30 dB** → RX2): kiểm U6 (gain), đo EVM, SNR (U7).
3. **U4, U5** trước khi qua anten.
4. **U8** cho phần MIMO của báo cáo.

## 3. Test cần thêm (viết trước khi sửa, theo quy ước nhóm)

| ID | Kiểm tra |
|---|---|
| T1 | File dài 20 khung + 5000 mẫu rác đầu + khung cuối bị cắt dở: giải đúng ≥ 19 khung, không báo lỗi |
| T2 | AWGN 10 dB + CFO ±5 kHz (trong tầm CP): BER ≤ 1.5 × BER không CFO |
| T3 | Không resample, dữ liệu coi là 100/13 MS/s: BER = 0 khi không nhiễu |
| T4 | MIMO ảo: 4 "bản ghi" mô phỏng (kênh 2x2 ngẫu nhiên, mỗi bản ghi trễ và pha khác nhau) → ghép → BER = 0 khi không nhiễu |
| T5 | Mẫu thu bị cắt ±1 ở 1% mẫu: máy thu báo cảnh báo gain (U6) |
| T6 | `noiseEst` → SNR in ra lệch < 1 dB so với SNR đặt trong AWGN 5–25 dB |

## 4. Điều Hưng (máy phát) cần khớp

Máy thu dùng `tx_ref.mat` (bit gốc, chỉ số PDSCH, DMRS) do máy phát tạo, nên máy phát phải:
- Dùng chung `nrParams5G` (24 PRB, DMRS type 1, pos2) và lưu `tx_ref.mat` / `mimo_ref.mat` cùng lúc ghi file phát.
- Ghi file **complex64** ở **100e6/13 MS/s** (U2), hệ số biên độ cố định (U5), |I|, |Q| ≤ 1.
- MIMO: ghi riêng `tx0.dat`, `tx1.dat` (đã có trong `run_mimo_sim.m`).

## 5. Ghi chú

- Phần đồng bộ CFO rộng (±14 kHz, Schmidl-Cox) và lấy khung từ dòng liên tục đã có ở chuỗi tự viết (`dongBoCFO`, `layKhungTuDong`, bước 2d và 3). Nếu U4 chưa đủ khi qua anten, có thể ghép preamble + `dongBoCFO` vào trước máy thu của Thành.
- Cả hai chuỗi chưa có mã kênh LDPC; BER là BER thô. Nếu cần, 5G Toolbox có `nrDLSCH` / `nrDLSCHDecoder` (thêm vào sau cùng).
