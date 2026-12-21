# B5b – Kiểm rx.dat lần biên độ 1,0 (21/12/2026)

## Lệnh

```bash
cd ~/Documents/ET4240E_TTVT/github/Nguyen-Minh-Nhat && ~/apps/GNU/radioconda/bin/python 03_phan-cung-usrp/kiem_rx.py 2>&1 | tee ~/Documents/ET4240E_TTVT/log/20261221_B5b_kiem-rx-bd1.log
```

Đo thêm SNR bằng numpy (Claude chạy, Nhật đồng ý, chỉ đọc file; log `B5b_snr-numpy.log`): FFT 512 điểm trên 3 đoạn (bắt đầu ở mẫu 100 000, 400 000, 700 000; mỗi đoạn 400 khối), so công suất ô tín hiệu (1–144 mỗi phía) với ô trống (154–190 mỗi phía).

## Kết quả

| Mục | B5 (biên độ 0,1) | **B5b (biên độ 1,0)** |
|---|---|---|
| RMS | 0,00026 | **0,0021** (+18 dB) |
| Đỉnh \|I\|,\|Q\| | 0,073 (xung khởi động) | 0,006 |
| Chạm biên ADC | 0% | **0%** |
| Số khung tìm thấy | 121 | **121** (đủ) |
| Kết luận kiem_rx | Tín hiệu yếu | **Ổn** |
| SNR thô (kiem_rx) | −7,5 dB | −6,4 dB (không tin được, bản ghi không có đoạn lặng) |
| SNR ô trống (numpy) | 6,7 dB | **13,3 / 13,4 / 13,4 dB** (3 đoạn, ổn định) |

### Nhận xét về SNR

Tín hiệu mạnh lên 18 dB nhưng SNR đo kiểu này chỉ tăng 6,7 dB, tức "nhiễu" ở ô trống tăng ~11 dB. Nhiễu nhiệt của bo không phụ thuộc mức phát, nên phần tăng thêm là **tín hiệu rò sang ô trống**: cửa sổ FFT ở đây không căn theo symbol OFDM (không đồng bộ, không bỏ CP), nên phổ OFDM tràn sang ô cạnh băng. Vì vậy **13,4 dB là cận dưới**; SNR thật cao hơn. Số đáng tin là SNR và EVM do `thu_file.m` tính sau khi đồng bộ khung (B6).

## Kết luận

**Đạt để chuyển sang giải mã.** Đủ khung, không bão hoà, tín hiệu mạnh hơn 18 dB so với B5. Bước tiếp: chép `rx.dat` + `tx_ref.mat` sang Windows, chạy `thu_file.m` (BER, EVM, chòm sao).
