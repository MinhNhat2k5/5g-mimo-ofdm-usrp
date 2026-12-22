# Nhật ký thí nghiệm trên bo USRP N210

Bằng chứng của mọi lệnh đã chạy (Ubuntu chạy bo, Windows chạy MATLAB), để làm báo cáo LaTeX và PowerPoint. **Mỗi buổi đo một thư mục.**

## Các buổi

| Ngày | Thư mục | Nội dung | Kết quả chính |
|---|---|---|---|
| 10/12/2026 | [`20261210_ket-noi-probe-bo1/`](20261210_ket-noi-probe-bo1/) | Kết nối bo 1, đọc thông tin bo | N210 r4, card Basic TX/RX |
| 21/12/2026 | [`20261221_kiem-tra-bo2/`](20261221_kiem-tra-bo2/README.md) | Kết nối và đọc thông tin bo 2 | N210 r4 serial 320AFD4, card Basic TX/RX, giống bo 1 |
| 21/12/2026 | [`20261221_siso-ofdm-1bo-anten-144MHz/`](20261221_siso-ofdm-1bo-anten-144MHz/README.md) | SISO-OFDM 5G NR qua anten 144 MHz, một bo | Bắt đủ 121/121 khung qua anten; B6: EVM TB 9,7%, BER 2,96e-4 |
| 21/12/2026 | [`20261221_test-matlab-sau-don-main/`](20261221_test-matlab-sau-don-main/README.md) | Chạy lại toàn bộ test MATLAB sau đợt dọn main (Windows, không dùng bo) | 156/156 test đạt |
| 22/12/2026 | [`20261222_doi-chieu-mo-phong/`](20261222_doi-chieu-mo-phong/README.md) | Đối chiếu `rx.dat` (bo thật) với mô phỏng SISO cùng SNR (Windows, không dùng bo) | EVM ô 4–288: bo 8,13 % / mô phỏng 8,27 %; 159/159 test |

## Quy ước

### Thư mục buổi

```
log/
└── YYYYMMDD_ten-buoi/          ví dụ 20261221_siso-ofdm-1bo-anten-144MHz
    ├── README.md               bảng các bước của buổi + ảnh cần cho báo cáo
    ├── TONG-KET.md             tổng kết buổi
    ├── Bx_ten-viec.log         output thô của lệnh (tee, không sửa tay)
    ├── Bx_ten-viec.md          ghi chú: lệnh, mục đích, kết quả, kết luận
    └── anh/
        └── Bx_ten-anh.png      ảnh chụp màn hình / ảnh thật
```

- Tên buổi: ngày + việc chính, chữ thường không dấu, nối bằng `-` (ví dụ `20261228_siso-2bo-khoang-cach`, `20270105_mimo-2x2-ao`).
- `Bx` = số bước **trong buổi** (B1, B2, B3b…), bắt đầu lại từ B1 ở mỗi buổi.
- Lệnh chạy dạng (thay `<buoi>` và `<ten>`):
  ```bash
  cd ~/Documents/ET4240E_TTVT && <lệnh> 2>&1 | tee log/<buoi>/<ten>.log
  ```
  Tạo thư mục buổi trước: `mkdir -p log/<buoi>/anh`.

### Cho báo cáo

- **Output dạng chữ:** đưa vào LaTeX từ file `.log` (`lstlisting`/`verbatim`), không chụp ảnh terminal.
- **Chỉ chụp ảnh** khi là hình (đồ thị phổ, chòm sao, sơ đồ GRC) hoặc ảnh thật thiết bị.
- Ảnh: PNG, chụp đúng cửa sổ, không có thông tin cá nhân (mật khẩu, token, email).
