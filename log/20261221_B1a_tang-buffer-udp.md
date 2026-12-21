# B1a – Tăng buffer UDP (21/12/2026)

## Mục đích

UHD cảnh báo buffer nhận/gửi UDP chỉ 212 992 byte, có thể mất mẫu khi truyền 8,33 MS/s qua Ethernet. UHD đề nghị rmem 50 MB, wmem 2,5 MB.

## Lệnh

```bash
printf "net.core.rmem_max=50000000\nnet.core.wmem_max=2500000\n" | sudo tee /etc/sysctl.d/90-usrp.conf && sudo sysctl --system
```

Kiểm lại (ghi log):

```bash
cd ~/Documents/ET4240E_TTVT && sysctl net.core.rmem_max net.core.wmem_max 2>&1 | tee log/20261221_B1a_tang-buffer-udp.log
```

## Kết quả

Log: `20261221_B1a_tang-buffer-udp.log`

| Tham số | Trước | Sau |
|---|---|---|
| `net.core.rmem_max` (buffer nhận) | 212 992 byte | **50 000 000 byte** |
| `net.core.wmem_max` (buffer gửi) | 212 992 byte | **2 500 000 byte** |

Cấu hình lưu ở `/etc/sysctl.d/90-usrp.conf`, nên vẫn giữ sau khi khởi động lại máy.

## Kết luận

**Đạt.** Đúng giá trị UHD yêu cầu; lần chạy bo sau không còn cảnh báo buffer UDP.
