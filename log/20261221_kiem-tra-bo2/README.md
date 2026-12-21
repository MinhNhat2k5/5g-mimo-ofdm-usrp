# Buổi 21/12/2026 – Kiểm tra bo 2

Bo 2 cắm thay bo 1 vào cùng cổng mạng `eno1` của laptop (mỗi lúc một bo). Các lệnh dưới do Claude chạy theo yêu cầu của Nhật, chỉ đọc thông tin, **không phát gì**.

## Lệnh

```bash
cd ~/Documents/ET4240E_TTVT && B=log/20261221_kiem-tra-bo2
cat /sys/class/net/eno1/carrier; ip -br addr show eno1; nmcli -t -f NAME,DEVICE con show --active | grep eno1   # -> B1_link-mang.log
ping -c 3 -W 1 192.168.10.2                                                                                     # -> B2_ping-192.168.10.2.log
uhd_find_devices                                                                                                # -> B3_uhd-find-devices.log
uhd_usrp_probe --args addr=192.168.10.2                                                                         # -> B4_uhd-usrp-probe.log
```

## Kết quả

| Bước | Việc | Kết quả |
|---|---|---|
| B1 | Link mạng | `eno1` UP, có link (carrier = 1), IP 192.168.10.1/24, cấu hình `usrp` đang bật |
| B2 | Ping 192.168.10.2 | 3/3 gói, mất 0%, trễ TB 1,25 ms |
| B3 | `uhd_find_devices` | Thấy 1 bo `usrp2`, **serial 320AFD4** (khác bo 1: 320AFE1), IP 192.168.10.2 |
| B4 | `uhd_usrp_probe` | Mở bình thường, không lỗi; không còn cảnh báo buffer UDP |

## So sánh hai bo

| Mục | Bo 1 | **Bo 2** | Giống? |
|---|---|---|---|
| Loại | N210 r4 | N210 r4 | ✅ |
| Serial | 320AFE1 | **320AFD4** | (khác, đúng là bo khác) |
| MAC | 00:80:2f:32:29:fa | **00:80:2f:32:29:ed** | — |
| IP | 192.168.10.2 | 192.168.10.2 | Trùng (chỉ lo khi cắm hai bo cùng lúc) |
| Firmware / FPGA | 12.4 / 11.1 | 12.4 / 11.1 | ✅ khớp UHD 4.8.0, không cần nạp lại |
| RX daughterboard | Basic RX (serial 3205138) | **Basic RX (serial 3201499)** | ✅ cùng loại |
| TX daughterboard | Basic TX (serial 3205142) | **Basic TX (serial 320A874)** | ✅ cùng loại |
| Dải tần dboard / RX DSP / TX DSP | ±250 / ±50 / ±200 MHz | ±250 / ±50 / ±200 MHz | ✅ |
| Gain analog | Không có | Không có | ✅ |

## Kết luận

**Bo 2 hoạt động, giống bo 1 về phần cứng và firmware.** Mọi cấu hình đã dùng cho bo 1 (144/44 MHz, 100e6/12, subdev `A:A`, không tên anten, gain 0) dùng được cho bo 2.

Chưa kiểm phần phát/thu RF của bo 2 (phổ nền, sóng sin, OFDM qua anten). Khi cần dùng hai bo cùng lúc, phải đổi IP một bo (ví dụ bo 2 thành 192.168.10.3) vì hai bo đang trùng IP.
