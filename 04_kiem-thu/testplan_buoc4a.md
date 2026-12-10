# Testplan bước 4a – Phát/thu qua file IQ cho GNU Radio + N210

## Yêu cầu (Nhật chốt ngày 10/12/2026)

- **Phạm vi:** chuỗi SISO của Nhật (bước 2e + 3) ra/vào file để GNU Radio (Ubuntu) phát/thu trên N210. MATLAB chạy trên Windows, không điều khiển bo.
- **Định dạng file:** fc32/complex64 (float32 I, Q xen kẽ, little-endian) = `goiIQ`/`moGoiIQ` của bước 3.
  - `ghiFileIQ(ten, x)`: ghi vector phức ra file. `x = docFileIQ(ten)`: đọc lại (cột, double).
- **Tốc độ mẫu bo:** 100e6/13 MS/s; mẫu giữ nguyên, không resample (chỉ đặt trong GNU Radio).
- **Dòng phát:** `[x, nCat] = taoDongPhat(khung, nLap, nLang)` = [nLang mẫu 0; khung lặp nLap lần], rồi **cắt I, Q riêng ở ±1** (như DAC, 2e); nCat = số giá trị bị cắt. Khung = `chuanHoaPhat(taoKhung(...))` (payload cố định, g = 0.5). Mặc định nLap = 20, nLang = 76 923 (10 ms ở 100/13 MS/s) để bo ổn định.
- **Giải dòng thu:** `kq = giaiDong(rx, p, bits)`: lặp `layKhungTuDong` qua cả bản ghi, mỗi slot: OFDM⁻¹ → LS → ZF → `buPhaCPE` → bit. Trả `kq.nLoi` (bit lỗi mỗi slot), `kq.evm` (EVM rms mỗi slot, so với ký hiệu gốc), `kq.x` (ký hiệu slot cuối).
- **Cảnh báo ADC bão hoà:** `bh = tiLeBaoHoa(rx)` = tỉ lệ mẫu có max(|I|, |Q|) ≥ 0.99. Máy thu in cảnh báo nếu > 0.1%.
- **Script:** `ghi_tx_file.m` (ghi `05_du-lieu/iq-tho/tx.dat` + `tx_ref.mat`), `thu_file.m` (đọc `rx.dat`, in BER/EVM từng slot, cảnh báo bão hoà, vẽ chòm sao).

## Bảng test

| ID | File | Kiểm tra | Căn cứ |
|---|---|---|---|
| B1 | `test_file_iq.m` | `docFileIQ(ghiFileIQ(x))` = x (sai số float32); kích thước file = 8·N byte | Định dạng GNU Radio |
| B2 | | `taoDongPhat`: độ dài nLang + nLap·8228; nLang mẫu đầu = 0; mọi khung = khung đã cắt ±1; mọi mẫu |I|, |Q| ≤ 1; tỉ lệ cắt < 0.1% | Dòng phát đúng, không vượt DAC |
| B3 | | Dòng phát qua kênh giả bo (nhân hệ số 0.02·e^{jφ}, CFO 3 kHz, cắt ngẫu nhiên phần đầu trong vùng lặng, không nhiễu): giải được ≥ nLap − 2 slot, mọi slot BER = 0, EVM < 1% | Gain bo + CFO + bắt đầu tuỳ ý |
| B4 | | Như B3 với AWGN 25 dB: BER trung bình < 1e-3 | Chạy được có nhiễu |
| B5 | | `tiLeBaoHoa`: tín hiệu biên độ nhỏ → 0; 2% mẫu chạm ±1 → ≈ 0.02 | Cảnh báo gain |
| B6 | | Bản ghi mở đầu bằng 80 000 mẫu chỉ có nhiễu (như 10 ms lặng + bo ghi trước), rồi 10 khung, AWGN 25 dB: mọi slot giải ra BER < 1e-2 (không có slot rác), ≥ 8 slot | Bỏ đoạn lặng đầu |
| — | mọi test cũ | 81 test vẫn qua | |

## Thay đổi

- 10/12/2026 (trước khi chạy code): thêm yêu cầu `giaiDong` bỏ đoạn lặng đầu bản ghi (khối 1000 mẫu đầu tiên có công suất ≥ 10% trung vị) và test B6. Lý do: file phát có 77k mẫu lặng; đồng bộ trên đoạn chỉ có nhiễu cho slot rác.
- 10/12/2026: B4, B6 fail (BER 0.5) do test đặt sai dấu SNR (`25 + 20·log10(0.02)` = −9 dB). Sửa test thành `25 − 20·log10(0.02)` (25 dB so với tín hiệu đã suy hao). Yêu cầu giữ nguyên.
- 10/12/2026: B2 fail: khung seed 1 với g = 0.5 có đỉnh 1.093 (2/16456 giá trị > 1). Nhật chọn: `taoDongPhat` cắt ±1 trước khi ghi (giữ g = 0.5), báo số mẫu cắt. B2 đổi theo.
