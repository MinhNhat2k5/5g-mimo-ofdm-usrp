# B0 – Kết nối và đọc thông tin bo 1 (10/12/2026)

Làm trước khi có thư mục `log/`; output gốc lưu ở nhánh `Nguyen-Minh-Nhat`, thư mục `03_phan-cung-usrp/cau-hinh/`.

## Lệnh đã chạy

```bash
nmcli con add type ethernet ifname eno1 con-name usrp ipv4.method manual ipv4.addresses 192.168.10.1/24 ipv6.method disabled connection.autoconnect-priority 10
ping -c 3 192.168.10.2
uhd_find_devices
uhd_usrp_probe --args addr=192.168.10.2
uhd_usrp_probe --args addr=192.168.10.2 --tree
uhd_config_info --print-all
```

## Kết quả

| Mục | Kết quả |
|---|---|
| Lần đầu | `ping` mất 100%, UHD "No devices found": cổng `eno1` chưa có link (`NO-CARRIER`) |
| Sau khi sửa cáp | Ping ~1–2 ms; `uhd_find_devices` thấy `usrp2`, serial 320AFE1 |
| Bo | N210 r4, FW 12.4 / FPGA 11.1 (khớp UHD 4.8.0) |
| Daughterboard | **Basic TX + Basic RX**: không tầng RF, không gain, dải −250…250 MHz |
| Cảnh báo | Buffer UDP 212 992 byte (nhỏ), không đặt được ưu tiên luồng |

File gốc: `uhd_usrp_probe.txt`, `uhd_usrp_probe_tree.txt`, `uhd_config_info.txt`, `thong-so-bo-n210.md`.

## Kết luận

Kết nối được bo 1. Card Basic nên chuyển sang phát 144 MHz / thu 44 MHz qua anten VERT400.
