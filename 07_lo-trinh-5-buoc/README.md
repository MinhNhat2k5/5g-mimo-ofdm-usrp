# 07 – Lộ trình 5 bước (kế hoạch của Nhật)

Script chạy từng bước. Máy phát/máy thu lấy từ `02_mo-phong/`, mỗi bước chỉ thay khối ở giữa.
Chi tiết: [ke-hoach-cua-nhat.md](../01_tai-lieu/ke-hoach/ke-hoach-cua-nhat.md). Đề tài là SISO-OFDM; phần MIMO ở bước 2f và bước 4 là mở rộng, chỉ có trên mô phỏng.

| Bước | Thư mục | Khối ở giữa | Đạt khi |
|---|---|---|---|
| 1 | `buoc-1_mo-phong-thuan/` | Nối thẳng | BER = 0 |
| 2 | `buoc-2_mo-phong-co-loi/` | Hàm kênh: AWGN, đa đường, lệch thời gian, CFO, giới hạn ±1 | BER sát lý thuyết |
| 3 | `buoc-3_zmq/` | ZMQ giữa 2 chương trình MATLAB (Windows) | Tự tìm khung trong dòng mẫu: **xong 07/12/2026**, 30/30 slot |
| 4 | `buoc-4_usrp-cap/` | Phần mềm phát, thu cho bo N210 qua file fc32 (Ubuntu + GNU Radio): bản SISO dùng để đo, bản MIMO 2x2 là mở rộng | Test qua |
| 5 | `buoc-5_usrp-anten/` | Một N210 + 2 anten, 144 MHz: SISO | EVM < 15%, có đối chiếu với mô phỏng: **xong 22/12/2026**, EVM 9,7% |

## Quy ước mỗi thư mục bước

```
buoc-N_.../
├── README.md        tóm tắt bước, trỏ vào tai-lieu/
├── *.m              chỉ code MATLAB (script chạy bước, script vẽ hình)
└── tai-lieu/        mọi tài liệu, tách riêng khỏi code
    ├── HUONG-DAN-CHAY.md / .pdf
    ├── GIAI-THICH-CODE.md / .pdf
    ├── GIAI-THICH-HINH.md / .pdf
    ├── GIAI-THICH-TEST.md / .pdf
    └── hinh-minh-hoa/
```
Hàm dùng chung vẫn nằm ở `02_mo-phong/`; hình kết quả ở `06_ket-qua/hinh/`.
