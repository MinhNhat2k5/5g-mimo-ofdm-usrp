# B3b – Tháo anten thu để chứng minh truyền qua không khí (21/12/2026)

## Mục đích

Ở B3 hai anten chỉ cách ~10 cm trên cùng bo. Cần chứng minh vạch thu được là tín hiệu **đi qua anten và không khí**, không phải rò bên trong vỏ bo.

## Cách làm

Chạy lại flowgraph B3 (phát sin 100 kHz ở 144 MHz qua RF1), trong lúc chạy **tháo anten ở RF2** (anten thu), chụp phổ, rồi lắp lại.

```bash
cd ~/Documents/ET4240E_TTVT && ~/apps/GNU/radioconda/bin/python github/Nguyen-Minh-Nhat/03_phan-cung-usrp/sin_144mhz.py 2>&1 | tee log/20261221_B3b_thao-anten.log
```

## Kết quả

Log: `20261221_B3b_thao-anten.log`. Mở bo bình thường, không có `O`, `U`, `D` (chỉ cảnh báo ưu tiên luồng, bỏ qua được).

![Phổ khi tháo anten RF2](anh/20261221_B3b_pho-thao-anten-RF2.png)

| Mục | Có anten RF2 (B3) | Tháo anten RF2 (B3b) |
|---|---|---|
| Vạch sin 44,1 MHz | ~−63 dB | **Không còn thấy**, chìm vào nền (< ~−115 dB) |
| Hai vạch lạ 40,4 và 41,65 MHz | ~−93 dB | **Cũng biến mất** |
| Vạch tâm 44,0 MHz | ~−107 dB | ~−107 dB (không đổi) |
| Nền nhiễu | ~−120 dB | ~−125 dB |

## Kết luận

**Đạt.**
- Tháo anten thu, vạch sin giảm **ít nhất ~50 dB** (từ −63 dB xuống dưới nền): tín hiệu đi **qua anten và không khí**, rò bên trong bo không đáng kể.
- Hai vạch lạ 40,4 và 41,65 MHz cũng mất theo: chúng là **nhiễu từ bên ngoài** do anten thu bắt được, không phải do bo tự sinh.
- Vạch 44,0 MHz không đổi: vạch tâm do chính bo (DC của bộ đổi tần), không phải tín hiệu.
