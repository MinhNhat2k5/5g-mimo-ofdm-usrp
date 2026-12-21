# MIMO-OFDM theo chuẩn 5G NR trên USRP N210

Đề tài môn ET4240E – Truyền thông vô tuyến (Wicomlab, HUST).
Mục tiêu: viết bằng MATLAB một hệ thống phát/thu dữ liệu kiểu 5G NR (OFDM, MIMO 2x2), mô phỏng trước rồi chạy và đối chiếu trên bo USRP N210 thật, truyền không dây qua anten.

## Hiện trạng (21/12/2026)

| Phần | Trạng thái |
|---|---|
| Mô phỏng SISO và MIMO 2x2 (bước 1–3) | Xong, có test |
| Máy phát/thu MIMO 2x2 cho hai bo, nâng cấp T1–T3 (máy thu), H1–H4 (máy phát) | Xong trên mô phỏng, có test |
| Bo thật | Hai N210 lắp card **Basic TX/Basic RX** (không tầng RF): phát **144 MHz**, thu đặt **44 MHz** (lấy mẫu dưới), anten **VERT400**, 100e6/12 S/s |
| SISO qua anten, một bo | Đã phát/thu khung OFDM qua anten (21/12/2026), bắt đủ 121/121 khung; chờ BER/EVM bằng `thu_file.m`. Chi tiết: [`log/`](log/) |
| MIMO 2x2 đồng thời hai bo | Cần cáp MIMO (chưa có). Hiện có: 1 laptop, 1 cổng mạng |

## Người mới: đọc theo thứ tự này

1. [Giới thiệu đề tài và thuật ngữ (PDF)](01_tai-lieu/gioi-thieu/gioi-thieu-de-tai.pdf)
2. [Kế hoạch MIMO 2x2 hai bo](01_tai-lieu/ke-hoach/KE-HOACH-MIMO-2BO.md) và [handoff](01_tai-lieu/ke-hoach/HANDOFF-MIMO.md)
3. [Nhật ký thí nghiệm trên bo](log/README.md) và [tổng kết 21/12](log/20261221_siso-ofdm-1bo-anten-144MHz/TONG-KET.md)
4. Phần việc của mình: `README.md` trong thư mục tương ứng

## Các thư mục

| Thư mục | Chứa gì |
|---|---|
| [`01_tai-lieu/`](01_tai-lieu/) | Giới thiệu, kế hoạch, đề xuất nâng cấp, báo cáo |
| [`02_mo-phong/`](02_mo-phong/) | Code MATLAB dùng chung: tham số, máy phát, kênh, máy thu, truyền IQ |
| [`03_phan-cung-usrp/`](03_phan-cung-usrp/) | Script GNU Radio chạy bo (Ubuntu), flowgraph, cấu hình và thông số bo |
| [`04_kiem-thu/`](04_kiem-thu/) | Test MATLAB và Python, testplan (viết test trước code) |
| [`05_du-lieu/`](05_du-lieu/) | File phát `tx*.dat` và tham chiếu `*_ref.mat`; file thu `rx*.dat` không lên git |
| [`06_ket-qua/`](06_ket-qua/) | Hình kết quả mô phỏng và đo |
| [`07_lo-trinh-5-buoc/`](07_lo-trinh-5-buoc/) | Script chạy từng bước 1–5 kèm tài liệu |
| [`log/`](log/) | Nhật ký đo trên bo, mỗi buổi một thư mục `YYYYMMDD_ten-buoi/` (log, ghi chú, ảnh, tổng kết) |

## Luồng dữ liệu

```
02_mo-phong/may-phat ──► khối ở giữa ──► 02_mo-phong/may-thu ──► 06_ket-qua
                          B1–B2: hàm kênh mô phỏng
                          B3:    ZeroMQ
                          B4–B5: file fc32 ─► GNU Radio + N210 (Ubuntu) ─► file fc32
```
Máy phát và máy thu dùng chung cho mô phỏng và bo thật; chỉ khối ở giữa thay đổi, nên so sánh được mô phỏng với thực tế.

## Phân công

| Người | Phần |
|---|---|
| Nhật | Phần cứng, chạy bo, chuỗi phát/thu gốc |
| Thành, Thiện | Nâng cấp máy thu (T1–T4) |
| Hưng | Nâng cấp máy phát (H1–H4) |

## Cách chạy

**MATLAB (Windows):** cần Communications Toolbox và 5G Toolbox.

```matlab
cd 'đường/dẫn/tới/5g-mimo-ofdm-usrp'
startup                 % nạp path cho mọi thư mục code
runtests('04_kiem-thu') % chạy toàn bộ test MATLAB
```

**Ubuntu (GNU Radio 3.10 + UHD 4.8, radioconda):**

```bash
python -m unittest 04_kiem-thu/test_phat_thu_mimo.py 04_kiem-thu/test_kiem_rx.py
```

Chạy bo: xem [`03_phan-cung-usrp/README.md`](03_phan-cung-usrp/README.md) và [hướng dẫn bước 4](07_lo-trinh-5-buoc/buoc-4_usrp-cap/tai-lieu/HUONG-DAN-CHAY.md).

## Quy tắc làm việc nhóm

- Làm trên nhánh riêng, test qua rồi mới gộp vào `main`.
- Mọi tham số lấy từ `02_mo-phong/tham-so/nrParams.m`, không gõ số trực tiếp trong code.
- File thu `rx*.dat` (lớn) không đưa lên git; chép tay hoặc qua Drive.
- Mọi lệnh chạy trên bo ghi log vào `log/` (quy ước trong [`log/README.md`](log/README.md)).
