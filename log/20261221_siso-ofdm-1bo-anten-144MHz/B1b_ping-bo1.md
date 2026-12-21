# B1b – Ping bo 1 (21/12/2026)

## Mục đích

Kiểm tra laptop (cổng `eno1`, IP 192.168.10.1) liên lạc được với bo 1 (IP 192.168.10.2) qua Ethernet trước khi chạy GNU Radio.

## Lệnh

```bash
cd ~/Documents/ET4240E_TTVT && ping -c 3 192.168.10.2 2>&1 | tee log/20261221_B1b_ping-bo1.log
```

## Kết quả

Log: `B1b_ping-bo1.log`

| Mục | Giá trị |
|---|---|
| Gói gửi / nhận | 3 / 3, **mất 0%** |
| Thời gian khứ hồi | min 1,089 ms, trung bình 1,280 ms, max 1,634 ms |

## Kết luận

**Đạt.** Mạng giữa laptop và bo 1 thông, độ trễ ~1 ms (bình thường với cáp nối thẳng).
