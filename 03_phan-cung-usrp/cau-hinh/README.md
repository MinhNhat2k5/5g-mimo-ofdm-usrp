# Cấu hình bo và máy Ubuntu

| File | Nội dung |
|---|---|
| [`thong-so-bo-n210.md`](thong-so-bo-n210.md) | **Mọi thông số bo** (đọc từ bo + danh định của hãng), daughterboard Basic TX/RX, anten VERT400, mạng, các chỗ phải sửa |
| [`uhd_usrp_probe.txt`](uhd_usrp_probe.txt) | Kết quả `uhd_usrp_probe` thật (10/12/2026) |
| [`uhd_usrp_probe_tree.txt`](uhd_usrp_probe_tree.txt) | Cây thuộc tính (`--tree`): chỉ tên, không có giá trị |
| [`uhd_config_info.txt`](uhd_config_info.txt) | UHD trên máy Ubuntu (4.8.0, radioconda) |
| [`nhat-ky-cai-dat-ubuntu.md`](nhat-ky-cai-dat-ubuntu.md) | Nhật ký từng lệnh đã chạy trên Ubuntu và kết quả |

## Tóm tắt

- Bo: **USRP N210 r4**, serial 320AFE1, FW 12.4 / FPGA 11.1 (khớp UHD 4.8.0).
- **Daughterboard: Basic TX + Basic RX** (không có tầng RF, không gain, dải −250…250 MHz).
- Mạng: bo `192.168.10.2`; PC cổng `eno1`, cấu hình NetworkManager `usrp`, `192.168.10.1/24`:
  ```bash
  nmcli con add type ethernet ifname eno1 con-name usrp ipv4.method manual ipv4.addresses 192.168.10.1/24 ipv6.method disabled connection.autoconnect-priority 10
  ```
- Buffer UDP (UHD cảnh báo nếu thiếu):
  ```bash
  printf "net.core.rmem_max=50000000\nnet.core.wmem_max=2500000\n" | sudo tee /etc/sysctl.d/90-usrp.conf && sudo sysctl --system
  ```
- GNU Radio 3.10.12 + UHD 4.8.0 cài bằng radioconda ở `~/apps/GNU/radioconda`.
