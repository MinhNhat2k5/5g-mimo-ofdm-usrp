# Kế hoạch chung: MIMO-OFDM 5G NR trên hai bo USRP N210

Cập nhật 12/12/2026. **Không đặt hạn theo ngày:** làm theo mốc, xong mốc trước mới sang mốc sau.
Bản đầu (lịch 14 ngày, một bo, MIMO "ảo") xem bằng `git show 1823924:01_tai-lieu/ke-hoach/ke-hoach-2-tuan.md`. Tên file giữ nguyên để các link cũ không hỏng.

Phần cứng: **hai bo N210** card Basic TX/RX, nối nhau bằng cáp MIMO, bốn anten VERT400.

Kết quả cuối:
- **MIMO 2x2 thật:** hai bo phát hai luồng khác nhau cùng lúc, qua anten ở 144 MHz, EVM < 15% ở cả hai luồng.
- SISO qua anten trên từng bo, làm bước kiểm đường truyền.
- Đối chiếu số đo với mô phỏng ở cùng SNR và `cond(H)`.

Chi tiết phần bo: [KE-HOACH-MIMO-2BO.md](KE-HOACH-MIMO-2BO.md). Lệnh chạy: [HUONG-DAN-CHAY.md](../../07_lo-trinh-5-buoc/buoc-4_usrp-cap/tai-lieu/HUONG-DAN-CHAY.md).

## 1. Tham số hệ thống (`02_mo-phong/tham-so/nrParams.m`)

| Tham số | Giá trị | Lý do |
|---|---|---|
| Numerology μ | 0 (Δf = 15 kHz) | Tốc độ mẫu thấp, N210 qua Gigabit chạy được |
| NFFT | 512 | |
| Số sóng mang con dùng | 24 PRB × 12 = 288, bỏ ô DC | Khoảng 4,3 MHz ở tốc độ thiết kế |
| CP | Normal CP, 14 symbol/slot | Đúng chuẩn NR |
| Điều chế | QPSK trước, rồi 16QAM | |
| Pilot | DMRS type 1, 2 cổng trực giao cho 2 luồng | Ước lượng kênh MIMO |
| Đồng bộ | Preamble Zadoff-Chu đầu khung, ở cả hai anten | Tìm khung và đo CFO |
| Tốc độ mẫu | Thiết kế 7,68 MS/s; trên bo 100e6/12 ≈ 8,33 MS/s | Xem mục 1b |
| Tần số | Phát 144 MHz, bên thu đặt 44 MHz | Card Basic chỉ chạy tần số thấp; ADC 100 MS/s gập 144 MHz về 44 MHz |

**1b. Tốc độ mẫu trên N210:** bo chỉ chạy 100 MHz chia số nguyên, nên không đặt đúng 7,68 MS/s được. Có hai cách xử lý:
1. Giữ nguyên mẫu, chạy ở tốc độ gần nhất; khoảng cách sóng mang con lệch chuẩn. **Đã chọn cách này**, với 100e6/12: Δf thực khoảng 16,28 kHz, phải ghi trong báo cáo.
2. Resample trong MATLAB để giữ đúng 15 kHz. Không dùng.

## 2. Phân công

| Người | Phụ trách | Tài liệu |
|---|---|---|
| **Nhật** | Phần cứng: hai bo, GNU Radio, đo đạc. Chuỗi phát và thu gốc mà cả nhóm đang dùng | [KE-HOACH-MIMO-2BO.md](KE-HOACH-MIMO-2BO.md), [ke-hoach-cua-nhat.md](ke-hoach-cua-nhat.md) |
| **Hưng** | Nâng cấp máy phát | [de-xuat-nang-cap-may-phat.md](de-xuat-nang-cap-may-phat.md) |
| **Thành** | Nâng cấp máy thu | [de-xuat-nang-cap-may-thu.md](de-xuat-nang-cap-may-thu.md) |
| Người thứ tư | **Chưa ghi phân công.** Nhóm chốt; phần còn trống là báo cáo và slide | `01_tai-lieu/bao-cao/` |

## 3. Các mốc

| Mốc | Nội dung | Xong khi | Trạng thái |
|---|---|---|---|
| M1 | Mô phỏng SISO và MIMO 2x2 có lỗi giống bo (bước 1, 2) | BER sát lý thuyết; tách được hai luồng | **Xong** |
| M2 | "Bo ảo" qua ZeroMQ (bước 3) | Giải đúng khung trong dòng mẫu liên tục | **Xong** |
| M3 | Phần mềm MIMO cho hai bo (bước 4) | Test qua; chạy thử bằng bo giả trên Ubuntu, BER = 0 | Test MATLAB qua. **Chưa chạy trên Ubuntu** |
| M4 | Kiểm từng bo: sóng sin qua cáp, đồng bộ hai bo, sóng sin qua anten | Thấy vạch; bo 2 khoá nhịp; vạch cao hơn nền ≥ 20 dB | Chưa làm |
| M5 | SISO qua anten, từng bo | EVM < 15% | Chưa làm |
| M6 | **MIMO 2x2 thật qua anten** | EVM < 15% ở cả hai luồng | Chưa làm |
| M7 | Đo nhiều khoảng cách và cách đặt anten, thử 16QAM, đối chiếu mô phỏng | Bảng và hình cho báo cáo | Chưa làm |
| M8 | Báo cáo, slide, demo | Cả nhóm duyệt; demo chạy 3 lần liên tiếp không lỗi | Chưa làm |

**Làm song song được:** việc của Hưng và Thành, và phần mô phỏng của báo cáo (M1, M2 đã có số liệu và hình). Không việc nào phải chờ M4.

## 4. Rủi ro và phương án dự phòng

| Rủi ro | Dấu hiệu | Dự phòng |
|---|---|---|
| Tín hiệu yếu, card Basic không có khuếch đại | SNR thấp dù anten gần | Tăng biên độ, đặt anten gần hơn, việc H1 của Hưng, thêm LNA |
| Hai luồng khó tách | `cond(H)` lớn | Giãn anten, đổi vị trí hoặc hướng phân cực |
| Hai bo không đồng bộ | Bo 2 không khoá nhịp, hai file thu lệch quá 3 mẫu | Kiểm cáp MIMO; nguồn 10 MHz + PPS chung; việc T1 của Thành |
| Mất mẫu | Terminal in `O`, `U`, `D` | Tăng bộ đệm mạng, ghi file ngắn |
| MIMO đồng thời không đạt | M6 không đạt sau các cách trên | MIMO 2x2 ảo (phát lần lượt rồi cộng), ghi rõ trong báo cáo |

## 5. Quy tắc làm việc nhóm

- Viết test trước khi viết code. Chạy `runtests('04_kiem-thu')` trước khi mở Pull Request.
- Không push thẳng `main`; mỗi việc một nhánh, một Pull Request, một người khác review.
- Không commit file thu lớn (`rx*.dat`, đã bị `.gitignore` chặn); chia sẻ qua Drive.
- Tham số lấy từ struct `p` của `nrParams.m`, không gõ số trực tiếp.
- Họp ngắn khi xong một mốc hoặc khi có người bị vướng.
