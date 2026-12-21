# B6 – Giải rx.dat bằng thu_file.m trên Windows (21/12/2026)

## Mục đích

Có số **BER, EVM từng slot và chòm sao** cho bản ghi `rx.dat` lần biên độ 1,0 (B4b). Ubuntu không có MATLAB nên B5b chỉ kiểm được số khung và SNR cận dưới.

## Chuẩn bị

- Nhánh `main`, commit `8c719b5`.
- Chép `du-lieu/rx.dat` sang `05_du-lieu/iq-tho/rx.dat`; kích thước đúng **8 000 000 byte**.
- `tx_ref.mat` dùng bản trên git (cùng bộ với `tx.dat` đã phát), không chạy lại `ghi_tx_file.m`.

## Lệnh

Claude chạy trên Windows, MATLAB R2025a, ở thư mục `Project`:

```matlab
diary('log/20261221_siso-ofdm-1bo-anten-144MHz/B6_thu-file-matlab.log'); diary on
run('07_lo-trinh-5-buoc/buoc-4_usrp-cap/thu_file.m')
diary off
```

Log đầy đủ: `B6_thu-file-matlab.log`. Hình: `anh/B6_chom-sao-qpsk.png` (bản chép của `06_ket-qua/hinh/buoc4_chom-sao-bo.png`).

## Kết quả (số đo thật)

| Mục | Giá trị |
|---|---|
| Số mẫu | 1 000 000 (120,0 ms ở 100/12 MS/s) |
| Chạm biên ADC | 0,000%, RMS 0,0021 |
| Đoạn bị bỏ qua | 0 |
| Số slot giải được | **119** |
| Bit lỗi | **264 / 891 072** (119 × 7 488), 42 slot không lỗi bit nào, nhiều nhất 7 bit/slot |
| **BER** | **2,96·10⁻⁴** |
| **EVM trung bình** | **9,7%** (ngưỡng < 15%) |
| EVM từng slot | 8,0% … 14,7%; 12 slot trên 12% |
| SNR suy từ EVM | ≈ 20,3 dB (−20·log10(0,097), coi EVM chỉ do nhiễu) |

![Chòm sao QPSK slot cuối](anh/B6_chom-sao-qpsk.png)

Chòm sao slot cuối (EVM 8,6%): bốn cụm QPSK gọn, không xoay, không nhoè theo vòng; có **vài điểm lạc** nằm xa cụm.

## Nhận xét

1. SNR ≈ 20 dB cao hơn cận dưới 13,4 dB của B5b, khớp nhận xét ở B5b (đo ô trống không đồng bộ cho số thấp hơn thật).
2. Với QPSK ở EVM ~9%, nếu nhiễu chỉ là Gauss thì BER phải gần 0. Bit lỗi ở đây (0–7 bit/slot) có lẽ đến từ **các điểm lạc** trong chòm sao, không phải từ độ rộng cụm. Giả thuyết (**chưa kiểm**): vài sóng mang con bị hỏng, ví dụ vạch nhiễu ngoài 41,65 MHz ở mép dưới băng (B2) hoặc phổ tụt ở mép băng do bộ lọc. Kiểm được bằng cách xem bit lỗi theo sóng mang con.
3. Trục hình chỉ tới ±0,9 nên vài điểm lạc nằm ngoài khung hình.

## Kết luận

**Đạt.** EVM trung bình 9,7% < 15%, giải được 119 slot, BER 2,96·10⁻⁴. SISO-OFDM 5G NR qua anten 144 MHz trên một bo N210 đã chạy đầu cuối.
