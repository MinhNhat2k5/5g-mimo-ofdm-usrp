# B4b – Phát lại khung OFDM SISO với biên độ 1,0 (21/12/2026)

## Mục đích

B5 cho thấy SNR chỉ ~6,7 dB khi phát với biên độ 0,1. Phát lại với biên độ tối đa 1,0 (+20 dB).

## Lệnh

```bash
cd ~/Documents/ET4240E_TTVT/github/Nguyen-Minh-Nhat && ~/apps/GNU/radioconda/bin/python 03_phan-cung-usrp/phat_thu_mimo.py --addr 192.168.10.2 --tx tx.dat --rx rx.dat --bien-do 1.0 2>&1 | tee ~/Documents/ET4240E_TTVT/log/20261221_B4b_phat-thu-ofdm-siso-bd1.log
```

Thiết lập như B4 (bo 1, anten RF1/RF2 cách ~10 cm, subdev `A:A`, 144/44 MHz, 100e6/12). `rx.dat` bị ghi đè; kết quả lần biên độ 0,1 đã lưu ở B4, B5.

## Kết quả

Log: `20261221_B4b_phat-thu-ofdm-siso-bd1.log`

| Mục | Giá trị |
|---|---|
| Đỉnh I/Q phát ra | **1,000** (bằng tối đa của DAC) |
| Tốc độ mẫu TX / RX | 8 333 333,33 S/s |
| Tần số TX / RX | 144,000 / 44,000 MHz |
| File thu | `rx.dat`: 1 000 000 mẫu (120 ms) |
| Mất mẫu | Không có `O`, `U`, `D`, `L` |

## Kết luận

**Đạt (phần phát/thu).** Chất lượng tín hiệu kiểm ở B5b.
