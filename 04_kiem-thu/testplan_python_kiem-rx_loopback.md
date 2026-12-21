# Testplan hai script Python trên Ubuntu: `kiem_rx.py` và `phat_thu_loopback.py`

**Viết bổ sung ngày 12/12/2026, sau khi code và test đã có.** Yêu cầu dưới đây lấy lại từ chú thích trong hai file test và [nhật ký Ubuntu](../03_phan-cung-usrp/cau-hinh/nhat-ky-cai-dat-ubuntu.md), không phải viết trước như các testplan khác.

## 1. `kiem_rx.py`: kiểm nhanh bản ghi SISO, không cần MATLAB

**Yêu cầu:** đọc file fc32, cho biết RMS, tỉ lệ mẫu chạm biên, số khung tìm thấy và SNR thô, rồi kết luận một trong bốn: `bao_hoa`, `khong_co_khung`, `yeu`, `tot`.

File test: `test_kiem_rx.py`. Bản ghi giả dựng từ `tx.dat` thật: nhân hệ số nhỏ, cắt ở vị trí tuỳ ý, thêm nhiễu.

| ID | Kiểm tra | Căn cứ |
|---|---|---|
| R1 | 600 000 mẫu, SNR 20 dB: ≥ 45 khung, cách nhau 8228 mẫu (hoặc thêm 76 923 mẫu lặng ở chỗ lặp file); kết luận `tot` | Cấu trúc file phát |
| R2 | Tín hiệu bị cắt ở ±1: tỉ lệ chạm biên > 0,1%, kết luận `bao_hoa` | Cùng ngưỡng với `thu_file.m` |
| R3 | Chỉ có nhiễu: 0 khung, kết luận `khong_co_khung` | Bên phát không chạy |
| R4 | RMS < 0,001 nhưng vẫn có khung: kết luận `yeu` | Tín hiệu quá nhỏ |
| R5 | SNR thô lệch < 3 dB so với SNR đặt, ở 10, 20, 30 dB | Chỉ cần ước lượng thô |
| R6 | File bị cắt giữa một mẫu: bỏ phần lẻ, không lỗi | GNU Radio có thể dừng giữa chừng |

**Giới hạn:** SNR thô dựa vào đoạn lặng trong file phát. Bản ghi của `phat_thu_mimo.py` không còn đoạn lặng, nên không dùng số SNR này cho các bản ghi đó.

## 2. `phat_thu_loopback.py`: phát và thu SISO một bo, card RF

**Đã xoá khỏi repo ngày 21/12/2026** (cùng `test_phat_thu_loopback.py`). Mục này giữ làm lịch sử; xem lại code: `git show 940164c:03_phan-cung-usrp/phat_thu_loopback.py`.

**Không dùng với card Basic TX/RX.** Giữ lại để tham khảo; thay bằng `phat_thu_mimo.py`.

**Yêu cầu:** phát `tx.dat` lặp, ghi `rx.dat` đủ số mẫu rồi tự dừng. `--gia` chạy bằng bo giả trong GNU Radio.

File test: `test_phat_thu_loopback.py`. Cần GNU Radio thật, chạy trên Ubuntu.

| ID | Kiểm tra | Căn cứ |
|---|---|---|
| P1 | `--gia`, 500 000 mẫu: file đúng 8·500 000 byte, tự dừng | File phát lặp vô hạn không được làm treo |
| P2 | `--gia`, 600 000 mẫu: `kiem_rx` thấy ≥ 40 khung, kết luận `tot` | Nội dung giải được |
| P3 | Thông số mặc định: 100e6/13, `TX/RX`, `RX2`, 192.168.10.2 | Thông số chốt lúc đó, **nay đã đổi** |
| P4 | Thiếu file phát: báo lỗi, không tạo file thu | Không chạy mù |

## Kết quả

| Ngày | Máy | Kết quả |
|---|---|---|
| 12/12/2026 | Ubuntu | 10/10 qua (theo `HANDOFF-SISO.md`) |
| 12/12/2026 | Windows | `test_kiem_rx.py` 6/6 qua, sau khi đổi số in ra sang 100e6/12. `test_phat_thu_loopback.py` không chạy được vì không có GNU Radio |
