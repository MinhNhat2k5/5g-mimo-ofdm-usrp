# Bước 2 – Mô phỏng có lỗi giống bo

Thay `rx = tx` của bước 1 bằng `rx = kenhTruyen(tx, k)` (`02_mo-phong/kenh-truyen/`). Mỗi lỗi có một trường "công tắc" trong struct `k`; thêm lần lượt, mỗi lỗi kèm khối sửa ở máy thu.

| Bước nhỏ | Lỗi thêm vào kênh | Khối sửa ở máy thu | Script | Tài liệu | Trạng thái |
|---|---|---|---|---|---|
| 2a | Nhiễu AWGN (`k.snrdB`) | (không cần) | `2a_nhieu-awgn/chay_buoc2a.m` | `2a_nhieu-awgn/tai-lieu/` | **Xong** 05/12/2026: BER khớp lý thuyết AWGN |
| 2b | Đa đường TDL-C 100 ns (`k.tdl`) | DMRS chuẩn NR + ước lượng LS + cân bằng ZF | `2b_da-duong-dmrs/chay_buoc2b.m` | `2b_da-duong-dmrs/tai-lieu/` | **Xong** 05/12/2026, chờ duyệt: biết kênh khớp Rayleigh, LS tổn thất ~3 dB |
| 2c | Lệch thời gian (`k.treMau`) | Preamble Zadoff-Chu + đồng bộ | `2c_dong-bo-thoi-gian/chay_buoc2c.m` | `2c_dong-bo-thoi-gian/tai-lieu/` | **Xong** 05/12/2026, chờ duyệt: sai lệch trong −8..7 mẫu, BER tự đồng bộ = BER biết vị trí; 0 dB TDL bắt nhầm 2/1000 |
| 2d | CFO | Ước lượng + bù CFO | | | Chưa làm |
| 2e | Giới hạn biên độ ±1 | Chuẩn hoá biên độ ở máy phát | | | Chưa làm |
| 2f | MIMO 2x2 | DMRS 2 cổng, ZF / MMSE | | | Chưa làm |

Mỗi bước nhỏ là một thư mục riêng (`2a_...`, `2b_...`), chứa script chạy và `tai-lieu/` gồm `HUONG-DAN-CHAY`, `GIAI-THICH-CODE`, `GIAI-THICH-HINH`, `GIAI-THICH-TEST`, `NGUON-GOC-THAM-SO`. Đọc `HUONG-DAN-CHAY.md` trước.
