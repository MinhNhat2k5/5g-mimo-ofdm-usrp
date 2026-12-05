# Bước 2 – Mô phỏng có lỗi giống bo

Thay `rx = tx` của bước 1 bằng `rx = kenhTruyen(tx, k)` (`02_mo-phong/kenh-truyen/`). Mỗi lỗi có một trường "công tắc" trong struct `k`; thêm lần lượt, mỗi lỗi kèm khối sửa ở máy thu.

| Bước nhỏ | Lỗi thêm vào kênh | Khối sửa ở máy thu | Script | Tài liệu | Trạng thái |
|---|---|---|---|---|---|
| 2a | Nhiễu AWGN (`k.snrdB`) | (không cần) | `chay_buoc2a.m` | `tai-lieu/2a_nhieu-awgn/` | **Xong** 05/12/2026: 24/24 test, BER khớp lý thuyết |
| 2b | Đa đường | DMRS (đúng chuẩn NR) + ước lượng kênh + cân bằng | | | Chưa làm |
| 2c | Lệch thời gian | Preamble + đồng bộ | | | Chưa làm |
| 2d | CFO | Ước lượng + bù CFO | | | Chưa làm |
| 2e | Giới hạn biên độ ±1 | Chuẩn hoá biên độ ở máy phát | | | Chưa làm |
| 2f | MIMO 2x2 | DMRS 2 cổng, ZF / MMSE | | | Chưa làm |

Mỗi bước nhỏ có thư mục tài liệu riêng trong `tai-lieu/`, gồm `HUONG-DAN-CHAY`, `GIAI-THICH-CODE`, `GIAI-THICH-HINH`, `GIAI-THICH-TEST`, `NGUON-GOC-THAM-SO`. Đọc `HUONG-DAN-CHAY.md` trước.
