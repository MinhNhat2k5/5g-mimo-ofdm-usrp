# B3 – Phát sóng sin 144 MHz qua anten, thu lại trên cùng bo (21/12/2026)

## Mục đích

Kiểm tra bo 1 phát được ở 144 MHz qua anten RF1 và thu lại qua anten RF2 (lấy mẫu dưới, hiện ở 44 MHz), trước khi phát khung OFDM.

## Thiết lập

- Bo 1, anten VERT400 ở RF1 và RF2, dựng đứng, cách nhau ~10 cm (cùng mặt bo).
- Flowgraph `github/Nguyen-Minh-Nhat/03_phan-cung-usrp/sin_144mhz.grc` = flowgraph B2 + nhánh phát:
  Signal Source (Cosine, 100 kHz, biên độ 0,3, 100e6/12 S/s) → UHD USRP Sink (No Sync, subdev `A:A`, fc 144 MHz, gain 0, không tên anten).

![Flowgraph](anh/B3_flowgraph-sin-144MHz.png)

## Lệnh

```bash
cd ~/Documents/ET4240E_TTVT && ~/apps/GNU/radioconda/bin/python github/Nguyen-Minh-Nhat/03_phan-cung-usrp/sin_144mhz.py 2>&1 | tee log/20261221_B3_sin-144MHz.log
```

## Kết quả

Log: `B3_sin-144MHz.log`. Mở bo bình thường, không có `O`, `U`, `D` trong log.

![Phổ khi phát sin](anh/B3_pho-sin-144MHz.png)

| Mục | Giá trị đọc trên hình |
|---|---|
| Vạch sin | **~44,1 MHz**, đỉnh **~−63 dB** |
| Nền nhiễu | ~−120 dB (như B2) |
| Cao hơn nền | **~57 dB** (ngưỡng đạt: ≥ 20 dB) |
| Vị trí 44,1 chứ không 43,9 MHz | Phổ **không bị đảo**, đúng dự đoán (144 MHz nằm ở vùng Nyquist thứ 3 của ADC 100 MS/s) |
| Hai vạch lạ 40,4 và 41,65 MHz | Vẫn như B2, ~−93 dB: không do bo phát ra |

## Kết luận

**Đạt.**
- Card Basic TX phát được 144 MHz (TX DSP dịch được tới 144 MHz).
- Card Basic RX thu được bằng lấy mẫu dưới, ảnh rơi đúng 44 MHz, không đảo phổ.
- Subdev `A:A` cho cả phát và thu là đúng (RF1 phát, RF2 thu).
- Dư ~57 dB so với nền: đủ cho OFDM QPSK (cần ~19 dB cho EVM < 15%, theo mô phỏng).

Lưu ý: hai anten chỉ cách ~10 cm nên tín hiệu rất mạnh; chưa loại trừ được phần rò bên trong vỏ bo (xem kiểm tra B3b).
