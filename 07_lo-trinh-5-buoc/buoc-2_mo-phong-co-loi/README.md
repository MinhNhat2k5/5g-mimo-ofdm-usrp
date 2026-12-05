# Bước 2 – Mô phỏng có lỗi giống bo

Thay `rx = tx` của bước 1 bằng `rx = kenhTruyen(tx, k)` (`02_mo-phong/kenh-truyen/`). Mỗi lỗi có một trường "công tắc" trong struct `k`; thêm lần lượt, mỗi lỗi kèm khối sửa ở máy thu.

| Bước nhỏ | Lỗi thêm vào kênh | Khối sửa ở máy thu | Script | Tài liệu | Trạng thái |
|---|---|---|---|---|---|
| 2a | Nhiễu AWGN (`k.snrdB`) | (không cần) | `2a_nhieu-awgn/chay_buoc2a.m` | `2a_nhieu-awgn/tai-lieu/` | **Xong** 05/12/2026: BER khớp lý thuyết AWGN |
| 2b | Đa đường TDL-C 100 ns (`k.tdl`) | DMRS chuẩn NR + ước lượng LS + cân bằng ZF | `2b_da-duong-dmrs/chay_buoc2b.m` | `2b_da-duong-dmrs/tai-lieu/` | **Xong** 05/12/2026, chờ duyệt: biết kênh khớp Rayleigh, LS tổn thất ~3 dB |
| 2c | Lệch thời gian (`k.treMau`) | Preamble Zadoff-Chu + đồng bộ | `2c_dong-bo-thoi-gian/chay_buoc2c.m` | `2c_dong-bo-thoi-gian/tai-lieu/` | **Xong** 05/12/2026, chờ duyệt: sai lệch trong −8..7 mẫu, BER tự đồng bộ = BER biết vị trí; 0 dB TDL bắt nhầm 2/1000 |
| 2d | Lệch tần số CFO ±14 kHz (`k.cfoHz`) | Schmidl-Cox + bù CFO + bù pha theo symbol | `2d_lech-tan-so-cfo/chay_buoc2d.m` | `2d_lech-tan-so-cfo/tai-lieu/` | **Xong** 05/12/2026, chờ duyệt: sai số CFO sát Cramér-Rao (AWGN); BER từ 18 dB gần bằng không CFO |
| 2e | Giới hạn DAC ±1, cắt I/Q riêng (`k.catDAC`) | Co cố định g = 0.5 ở máy phát (`chuanHoaPhat`) | `2e_gioi-han-bien-do/chay_buoc2e.m` | `2e_gioi-han-bien-do/tai-lieu/` | **Xong** 05/12/2026, chờ duyệt: cắt ~0.03% mẫu, mất 6.0 dB SNR; BER qua TDL-C tốt hơn g = 0.30 khoảng 2.3 lần |
| 2f | MIMO 2x2, TDL-C 2x2 (2 cột tx) | DMRS 2 cổng (OCC) + ước lượng 2x2 + ZF / MMSE (`taoKhung`) | `2f_mimo-2x2/chay_buoc2f.m` | `2f_mimo-2x2/tai-lieu/` | **Xong** 06/12/2026, chờ duyệt: 2 lớp, gấp đôi bit, BER kém SISO 1.4–1.8 lần; MMSE tốt hơn ZF 7–13% |

Mỗi bước nhỏ là một thư mục riêng (`2a_...`, `2b_...`), chứa script chạy và `tai-lieu/` gồm `HUONG-DAN-CHAY`, `GIAI-THICH-CODE`, `GIAI-THICH-HINH`, `GIAI-THICH-TEST`, `NGUON-GOC-THAM-SO`. Đọc `HUONG-DAN-CHAY.md` trước.
