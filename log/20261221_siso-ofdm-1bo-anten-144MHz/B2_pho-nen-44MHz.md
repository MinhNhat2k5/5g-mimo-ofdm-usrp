# B2 – Khảo sát phổ nền ở 44 MHz, chỉ thu (21/12/2026)

## Mục đích

Trước khi phát, xem quanh 44 MHz có nhiễu hoặc tín hiệu lạ không. Với card Basic RX, ADC 100 MS/s gập dải 144 MHz về 44 MHz, nên đây là phổ của dải 144 MHz (cùng mọi dải khác gập vào 44 MHz). Đồng thời là lần đầu bo 1 thu thật.

## Thiết lập

- Bo 1 (192.168.10.2), anten VERT400 ở RF1, RF2; **không phát gì**.
- Flowgraph `github/Nguyen-Minh-Nhat/03_phan-cung-usrp/pho_nen_44mhz.grc`: UHD USRP Source (Sync `No Sync`, subdev `A:A`, 100e6/12 S/s, fc 44 MHz, gain 0, không tên anten) → QT GUI Frequency Sink (FFT 2048).

![Flowgraph](anh/B2_flowgraph-pho-nen.png)

## Lệnh

```bash
cd ~/Documents/ET4240E_TTVT && ~/apps/GNU/radioconda/bin/python github/Nguyen-Minh-Nhat/03_phan-cung-usrp/pho_nen_44mhz.py 2>&1 | tee log/20261221_B2_pho-nen-44MHz.log
```

## Kết quả

Log: `B2_pho-nen-44MHz.log`

| Mục | Kết quả |
|---|---|
| Mở bo | Bình thường; **không còn cảnh báo buffer UDP** (B1a có tác dụng) |
| Thời gian chạy | ~47,6 s |
| Mất mẫu | 1 lần tràn (overflow `O`) trong 47,6 s; `DD` (2 gói mất) cuối log, nhiều khả năng lúc đóng cửa sổ |

![Phổ nền 44 MHz](anh/B2_pho-nen-44MHz.png)

Đọc phổ (trục ngang 40–48 MHz, trục dọc dB tương đối so với tầm ADC):

| Mục | Giá trị đọc trên hình |
|---|---|
| Nền nhiễu | khoảng −120 đến −125 dB, khá phẳng; hơi thấp hơn sau 46 MHz (bộ lọc của bo) |
| Vạch lạ 1 | ~40,4 MHz, ~−93 dB (cao hơn nền ~30 dB). **Ngoài** băng tín hiệu |
| Vạch lạ 2 | ~41,65 MHz, ~−96 dB (cao hơn nền ~25 dB). **Ngay mép dưới** băng tín hiệu (44 ± 2,35 MHz = 41,65–46,35 MHz) |
| Vạch ở 44,0 MHz | ~−107 dB: vạch ở tâm (DC của bộ đổi tần số), bình thường |
| Trong băng 41,65–46,35 MHz | Ngoài 2 vạch trên, không thấy tín hiệu lạ |

Chưa biết nguồn gốc 2 vạch lạ (có thể là nhiễu từ thiết bị gần, hoặc từ dải khác gập vào 44 MHz). Chúng rất yếu (gần −95 dB) so với mức tín hiệu sẽ phát.

## Kết luận

**Đạt.** Bo 1 thu ổn định qua Ethernet ở 8,33 MS/s. Băng quanh 44 MHz (tức 144 MHz) sạch, chỉ có một vạch yếu ở mép dưới băng; giữ fc = 144 / 44 MHz. Sau khi phát có thể so mức tín hiệu với nền −120 dB này.
