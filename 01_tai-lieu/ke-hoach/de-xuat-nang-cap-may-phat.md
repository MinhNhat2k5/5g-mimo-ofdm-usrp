# Đề xuất nâng cấp máy phát (Hưng làm) – MIMO 2x2 và phát trên bo N210 thật

Người viết: Nhật (phần cứng), 10/12/2026. Gửi: Hưng (máy phát), Thành (máy thu).
Gốc: máy phát của Nhật (bước 2e–2f: `qamMod`, `themDMRS`, `chenDMRS`, `taoKhung`, `chuanHoaPhat`), Hưng đã làm theo.

**Mục tiêu:** từ chuỗi mô phỏng, ra được **file IQ** mà GNU Radio phát lên bo N210, cho cả SISO và MIMO 2x2, và máy thu (bản của Thành, nâng cấp theo `de-xuat-nang-cap-may-thu.md`) giải được.
**Nguyên tắc:** đơn giản, dùng hàm thư viện khi hợp lý; không viết lại phần đang chạy đúng.
**Gợi ý nhanh:** P1 + P7 (PDSCH và OFDM bằng 5G Toolbox) chính là những gì `generateNrTx.m` của Thành đã làm; Hưng có thể gọi lại hàm đó, rồi giữ phần của Nhật cho preamble (`taoPreamble`), biên độ cố định (`chuanHoaPhat`) và ghi file (`goiIQ`).

---

## 0. Vì sao chưa phát được ngay

| Thiếu | Hậu quả |
|---|---|
| Không có bước ghi file | GNU Radio không có gì để phát |
| Không xáo trộn bit, ánh xạ QPSK bằng `qammod` (không theo NR) | Máy thu chuẩn NR (`nrPDSCHDecode` của Thành) giải ra sai ~50% bit |
| Không lưu tham chiếu (bit gốc, cấu hình) | Máy thu không tính được BER/EVM |
| Preamble chỉ ở anten 1 | **MIMO "ảo" với 1 bo không căn được bản ghi của anten 2** (xem P5) |
| Chưa chốt tốc độ mẫu với bo | N210 không chạy được 7.68 MS/s |

## 1. Bảng đề xuất

| # | Ưu tiên | Đề xuất | Cách làm (ưu tiên thư viện) |
|---|---|---|---|
| P1 | **Bắt buộc** | **Ký hiệu PDSCH đúng chuẩn NR**, khớp máy thu của Thành | Thay `qamMod(bits)` bằng **`nrPDSCH(carrier, pdsch, bits)`**: tự xáo trộn bit, ánh xạ QPSK/16QAM chuẩn NR, chia lớp (1 hoặc 2). Chỉ số ô dùng **`nrPDSCHIndices`**, DMRS dùng **`nrPDSCHDMRS` / `nrPDSCHDMRSIndices`** (đã có trong `themDMRS`). Cấu hình dùng chung với máy thu: 24 PRB, DMRS type 1, pos2, `NumCDMGroupsWithoutData = 2` (chốt cho cả SISO và MIMO; bản của Thành đang để 1 cho SISO, phải đổi theo) |
| P2 | **Bắt buộc** | **Ghi file IQ cho GNU Radio** | Script `ghi_tx_file.m`: khung lặp N lần (ví dụ 20), ghi **complex64/fc32** bằng `goiIQ` (bước 3) hoặc `write_complex64` (của Thành, cùng định dạng). SISO: `tx.dat`. MIMO: **`tx0.dat`, `tx1.dat`** (mỗi anten một file, cùng độ dài, cùng thời điểm bắt đầu) |
| P3 | **Bắt buộc** | **Tốc độ mẫu 100e6/13 ≈ 7.692 MS/s**, không resample | Không đổi mẫu nào; trong GNU Radio đặt `samp_rate = 100e6/13`. Khoảng cách sóng mang con thành 15.024 kHz (lệch 0.16%, không ảnh hưởng giải) |
| P4 | **Bắt buộc** | **Lưu tham chiếu** cho máy thu | Cùng lúc ghi file, lưu `tx_ref.mat` (SISO) / `mimo_ref.mat` (MIMO): `carrier`, `pdsch`, bit gốc, ký hiệu PDSCH, chỉ số, hệ số biên độ, số lần lặp, tốc độ mẫu |
| P5 | **Bắt buộc cho MIMO** | **Preamble ở cả hai file** khi chạy MIMO "ảo" | Với 1 bo, `tx0.dat` và `tx1.dat` được phát **ở hai lần khác nhau**; máy thu căn từng bản ghi bằng preamble rồi mới cộng. Bản ghi của anten 2 phải có preamble riêng. Phát cả hai anten không gây hại: bước 2f đo được phát preamble cả 2 anten còn cho CFO chính xác hơn (RMS 181 so với 272 Hz). Thêm tuỳ chọn `p.preambleMoiAnten = true` trong `taoKhung` |
| P6 | **Bắt buộc** | **Biên độ cố định**, |I|, |Q| ≤ 1 | Hệ số co **cố định** g, không chia theo đỉnh từng khung (công suất mọi khung như nhau để SNR đo được có nghĩa). **Phải đo lại g** cho đầu ra `nrOFDMModulate` (P7): thang biên độ khác `ofdmMod` (đo một slot: RMS 0.032), nên g = 0.5 của bước 2e không dùng thẳng được. Cách đo như 2e: vài nghìn khung, lấy đỉnh |I|, |Q| lớn nhất, chọn g để gần như không cắt. Script kiểm: báo lỗi nếu file có mẫu vượt ±1 |
| P7 | **Bắt buộc** | **OFDM bằng `nrOFDMModulate`**, khớp `nrOFDMDemodulate` của máy thu Thành | Lưới 5G Toolbox **có dữ liệu ở ô DC** (đo: biên độ ô DC 0.78, như ô khác), mà N210 rò LO ở DC. Xử lý ở phần cứng: đặt **`lo_off` ≈ 2–5 MHz** trong khối UHD (Sink và Source) của GNU Radio (đề xuất U1 của máy thu). Không dùng `ofdmMod` của Nhật ở đây: nó bỏ ô DC nên vị trí sóng mang con lệch với `nrOFDMDemodulate` |
| P8 | Nên có | Khoảng lặng đầu file | Thêm ~10 ms mẫu 0 đầu file: bo/GNU Radio cần thời gian ổn định, máy thu bỏ đoạn đầu dễ hơn |
| P9 | Tuỳ chọn | PT-RS để máy thu bù pha (nếu máy thu làm đề xuất U4b) | `pdsch.EnablePTRS = 1`; `nrPDSCHPTRS` / `nrPDSCHPTRSIndices` chèn vào lưới |
| P10 | Sau | Mã kênh LDPC | `nrDLSCH` trước `nrPDSCH`; máy thu dùng `nrDLSCHDecoder`. Để sau khi BER thô đã ổn |

## 2. MIMO 2x2: phát thế nào với 1 bo

Một N210 chỉ có **1 kênh phát**, nên không phát `tx0` và `tx1` **cùng lúc** được. Hai cách:

**A. MIMO "ảo" (làm được ngay với 1 bo)** – 4 lần ghi, mỗi lần một cặp (anten phát t, vị trí anten thu r):

| Lần | Phát file | Anten thu đặt ở | Ghi ra |
|---|---|---|---|
| 1 | `tx0.dat` | B1 | `rx_t0_r0.dat` |
| 2 | `tx0.dat` | B2 | `rx_t0_r1.dat` |
| 3 | `tx1.dat` | B1 | `rx_t1_r0.dat` |
| 4 | `tx1.dat` | B2 | `rx_t1_r1.dat` |

Đổi "anten phát" bằng cách dời anten phát sang vị trí A2 (cách A1 ≥ nửa bước sóng, ~6 cm ở 2.45 GHz). Máy thu căn từng bản ghi theo preamble (P5), cộng: `rx_r = rx_t0_r + rx_t1_r`, rồi giải như MIMO thật. Điều kiện: **không đổi tần số, gain giữa 4 lần ghi; phòng đứng yên**. Giới hạn ghi vào báo cáo: nhiễu cộng 2 lần (+3 dB), không phải thời gian thực.

**B. MIMO thật (cần thêm phần cứng)** – mượn bo N210 thứ hai + cáp MIMO/nguồn 10 MHz + PPS chung, hoặc USRP B210 (2 kênh): GNU Radio phát `tx0.dat` và `tx1.dat` đồng thời trên 2 kênh. File của P2 dùng nguyên.

Máy phát làm theo P1–P6 thì **dùng được cho cả A và B**, không phải sửa lại.

## 3. Thứ tự làm đề xuất

1. P1 + P4 (đúng chuẩn, có tham chiếu) → kiểm bằng máy thu của Thành, không qua bo: BER = 0.
2. P2 + P3 + P6 + P8 (ra file) → Nhật phát loopback cáp SISO.
3. P5 → MIMO ảo qua anten.
4. P9, P10 nếu còn thời gian.

## 4. Test cần viết trước (theo quy ước nhóm)

| ID | Kiểm tra |
|---|---|
| F1 | Ký hiệu từ P1 qua `nrPDSCHDecode` (không kênh) ra đúng bit, SISO và 2 lớp |
| F2 | `tx.dat` đọc lại (`read_complex64`) = khung lặp N lần + khoảng lặng, sai số float32 |
| F3 | Mọi mẫu trong file có |I|, |Q| ≤ 1; công suất mọi khung bằng nhau |
| F4 | MIMO: `tx0.dat`, `tx1.dat` cùng độ dài; mỗi file có preamble ở cùng vị trí (P5); lưới lớp 1 chỉ ở `tx0`, lớp 2 chỉ ở `tx1` |
| F5 | `nrOFDMDemodulate` của tín hiệu phát (không kênh) trả đúng lưới đã đặt (khớp máy thu của Thành) |
| F6 | Toàn chuỗi mô phỏng MIMO ảo: 4 "bản ghi" qua kênh 2x2 với trễ/pha khác nhau → căn → cộng → máy thu của Thành: BER = 0 khi không nhiễu |

## 5. Hợp đồng giao tiếp với phần cứng (Nhật) và máy thu (Thành)

| Mục | Giá trị chốt |
|---|---|
| Định dạng file | complex64 / fc32: float32 I, Q xen kẽ, little-endian |
| Tốc độ mẫu | 100e6/13 MS/s, không resample |
| Biên độ | g cố định (đo lại cho `nrOFDMModulate`, P6), |I|, |Q| ≤ 1 |
| Lưới | 24 PRB, FFT 512, CP thường, DMRS type 1 pos2, `NumCDMGroupsWithoutData = 2`; OFDM bằng `nrOFDMModulate` / `nrOFDMDemodulate` (ô DC có dữ liệu, `lo_off` trong GNU Radio) |
| Khung | [preamble ZC 548 mẫu; slot 7680 mẫu], lặp N lần, 10 ms lặng đầu file |
| MIMO | `tx0.dat` (anten 1), `tx1.dat` (anten 2), preamble ở cả hai |
| Tham chiếu | `tx_ref.mat` / `mimo_ref.mat` đi kèm mọi file phát |
