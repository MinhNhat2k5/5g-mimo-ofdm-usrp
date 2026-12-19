# MIMO-OFDM theo chuẩn 5G NR trên USRP N210

Đề tài môn ET4240E – Truyền thông vô tuyến (Wicomlab, HUST).
Mục tiêu: viết bằng MATLAB một hệ thống phát/thu dữ liệu kiểu 5G (MIMO-OFDM), mô phỏng trước rồi chạy và đối chiếu trên bo USRP N210 thật.

## Người mới: đọc theo thứ tự này

1. [Giới thiệu đề tài và thuật ngữ (PDF)](01_tai-lieu/gioi-thieu/gioi-thieu-de-tai.pdf): đề tài làm gì, OFDM/MIMO/DMRS/CFO là gì.
2. [Kế hoạch chung](01_tai-lieu/ke-hoach/ke-hoach-2-tuan.md): phân công, các mốc và trạng thái.
3. Phần việc của mình: mở thư mục tương ứng, đọc `README.md` trong đó.

## Các thư mục (đánh số theo thứ tự làm việc)

| Thư mục | Chứa gì | Ai phụ trách |
|---|---|---|
| [`01_tai-lieu/`](01_tai-lieu/) | Giới thiệu, kế hoạch, báo cáo cuối kỳ | Cả nhóm |
| [`02_mo-phong/`](02_mo-phong/) | Code MATLAB mô phỏng: tham số, máy phát, kênh truyền, máy thu | A, B, C |
| [`03_phan-cung-usrp/`](03_phan-cung-usrp/) | Code phát/thu trên bo USRP N210 thật | D |
| [`04_kiem-thu/`](04_kiem-thu/) | Test tự động, viết **trước** khi viết code | Ai viết code nào thì viết test đó |
| [`05_du-lieu/`](05_du-lieu/) | Mẫu IQ thu từ bo (không đưa lên GitHub vì nặng) | D |
| [`06_ket-qua/`](06_ket-qua/) | Hình chòm sao, đường BER/EVM dùng cho báo cáo | Cả nhóm |

## Luồng dữ liệu

```
02_mo-phong/may-phat  →  02_mo-phong/kenh-truyen   →  02_mo-phong/may-thu  →  06_ket-qua
                          (mô phỏng)
                     hoặc 03_phan-cung-usrp (bo thật)
```
Máy phát và máy thu dùng chung cho cả mô phỏng và bo thật; chỉ khối ở giữa thay đổi. Nhờ vậy so sánh được mô phỏng với thực tế.

## Cách chạy

Cần MATLAB + Communications Toolbox (+ 5G Toolbox tuỳ chọn; Support Package for USRP Radio khi có bo).

```matlab
cd 'đường/dẫn/tới/5g-mimo-ofdm-usrp'
startup                 % nạp path cho mọi thư mục code
runtests('04_kiem-thu') % chạy toàn bộ test
```

## Quy tắc làm việc nhóm

- Không push thẳng `main`. Tạo nhánh riêng, mở Pull Request, một người khác review rồi mới merge.
- Mọi tham số lấy từ `02_mo-phong/tham-so/nrParams.m`, không gõ số trực tiếp trong code.
- File IQ lớn để ở `05_du-lieu/iq-tho/` (đã bị `.gitignore` bỏ qua), chia sẻ qua Drive.
