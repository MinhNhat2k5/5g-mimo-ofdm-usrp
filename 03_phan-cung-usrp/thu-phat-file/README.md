# Thu/Phát file IQ complex64 cho USRP & GNU Radio (Đóng góp: Thành)

Thư mục này chứa các hàm đọc/ghi file IQ `complex64` (`float32` xen kẽ I/Q, little-endian), đổi tốc độ lấy mẫu (`resample_tx.m`, `resample_rx.m`), và script giải mã offline từ file thu.

- `read_complex64.m` / `write_complex64.m`: Đọc/ghi định dạng `complex64` tương thích GNU Radio / USRP.
- `resample_tx.m` / `resample_rx.m`: Đổi sample rate giữa chuẩn NR (`7.68 MS/s`) và phần cứng (`10 MS/s` GNU Radio hoặc `6.25 MS/s` N210).
- `exportComplex64Frame.m`: Chuẩn hóa biên độ `0.7`, lặp 10 lần, đệm 0 và xuất file `.dat`.
- `rx_siso_file.m` / `rx_mimo_file.m`: Giải mã file IQ trong `05_du-lieu/iq-tho/` sử dụng file tham chiếu trong `05_du-lieu/da-xu-ly/`.

## Cách chạy

```matlab
startup
rx_siso_file
rx_mimo_file
```
