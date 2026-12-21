# B4 – Phát khung OFDM 5G NR (SISO, QPSK) qua anten, một bo (21/12/2026)

## Mục đích

Phát `tx.dat` (khung OFDM theo 5G NR: preamble Zadoff-Chu + slot 14 symbol, 24 PRB, DMRS, QPSK, lặp 20 khung) qua anten RF1 ở 144 MHz và đồng thời ghi tín hiệu anten RF2 thu được (44 MHz sau lấy mẫu dưới) vào `rx.dat`.

## Thiết lập

- Bo 1, anten VERT400 ở RF1 (phát) và RF2 (thu), cách ~10 cm.
- Script `github/Nguyen-Minh-Nhat/03_phan-cung-usrp/phat_thu_mimo.py`, chế độ một bo (không cần cáp MIMO), subdev `A:A` (đã xác nhận ở B3).
- Biên độ phát `--bien-do 0.1`.

## Lệnh

```bash
cd ~/Documents/ET4240E_TTVT/github/Nguyen-Minh-Nhat && ~/apps/GNU/radioconda/bin/python 03_phan-cung-usrp/phat_thu_mimo.py --addr 192.168.10.2 --tx tx.dat --rx rx.dat --bien-do 0.1 2>&1 | tee ~/Documents/ET4240E_TTVT/log/20261221_B4_phat-thu-ofdm-siso.log
```

## Kết quả

Log: `20261221_B4_phat-thu-ofdm-siso.log`

| Mục | Giá trị |
|---|---|
| Đỉnh I/Q phát ra | 0,100 (DAC tối đa 1) |
| Tốc độ mẫu thật TX / RX | 8 333 333,33 S/s (= 100e6/12, đúng) |
| Tần số TX / RX | 144,000 MHz / 44,000 MHz |
| File thu | `github/Nguyen-Minh-Nhat/05_du-lieu/iq-tho/rx.dat`: **1 000 000 mẫu (120 ms)**, đủ |
| Mất mẫu | **Không** có `O`, `U`, `D`, `L` |

## Kết luận

**Đạt (phần phát/thu).** Bo phát và ghi đủ 1 000 000 mẫu, không mất mẫu. Chất lượng tín hiệu (có tìm thấy khung, SNR) kiểm ở B5 bằng `kiem_rx.py`; BER/EVM ở B6 trên Windows (`thu_file.m`).
