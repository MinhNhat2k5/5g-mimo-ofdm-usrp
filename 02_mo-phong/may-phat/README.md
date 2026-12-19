# Máy phát (A)

bit → điều chế QAM → xếp lên lưới 5G + chèn DMRS → IFFT (OFDM) → thêm CP → mẫu IQ.

Nâng cấp cho hai bo N210 ở 144 MHz (xem `04_kiem-thu/testplan_nang-cap-may-phat.md`):

| Hàm | Việc | Đặt ở đâu trong chuỗi |
|---|---|---|
| `maHoaLDPC.m` | H4: khối truyền tải + mã LDPC (`nrDLSCH`), thay cho bit ngẫu nhiên | Trước `qamMod` |
| `giamPAPR.m` | H2: cắt đỉnh I, Q rồi lọc, chỉ đổi ô dữ liệu. Tắt khi `p.soLanPAPR = 0` | Giữa `chenDMRS` và `taoKhung` |
