# Kế hoạch: MIMO 2x2 OFDM thật với hai bo N210, qua anten ở 144 MHz

Viết 12/12/2026. Nhật chốt hướng này cùng ngày, sau khi có bo N210 thứ hai.
Thay thế hướng SISO một bo trước đó. Bối cảnh, quy tắc làm việc và môi trường: [HANDOFF-MIMO.md](HANDOFF-MIMO.md). Thông số bo: [thong-so-bo-n210.md](../../03_phan-cung-usrp/cau-hinh/thong-so-bo-n210.md).

## 1. Mục tiêu

Phát **đồng thời** hai luồng dữ liệu khác nhau từ hai anten, cùng tần số, thu bằng hai anten và giải lại được cả hai luồng.
Đạt khi **EVM < 15% trên cả hai luồng** qua anten. SISO chỉ là bước kiểm đường truyền, không phải mục tiêu.

## 2. Cơ sở đã có và điều chưa biết

| Nội dung | Tình trạng |
|---|---|
| Bo 1: N210 r4, card Basic TX + Basic RX | Đã đọc bằng `uhd_usrp_probe` |
| Bo 2 giống bo 1 | Nhật xác nhận; chưa có kết quả probe riêng trong repo |
| Cáp MIMO, 4 anten VERT400, phép phát | Nhật xác nhận đã có |
| Thuật toán MIMO 2x2 (DMRS 2 cổng, ước lượng kênh, cân bằng) | Đã có trong mô phỏng bước 2f |
| Tín hiệu rộng 4,34 MHz (99% công suất) | Đã đo trên `tx.dat`, khớp thiết kế 24 PRB |
| RF1 là phát, RF2 là thu | **Giả định**, kiểm ở A1 |
| SNR qua anten có đủ không | **Chưa biết**, card Basic không có khuếch đại; kiểm ở A3, C1 |
| Kênh 2x2 có tách được hai luồng không | **Chưa biết**; kiểm ở C2 |

## 3. Cấu hình

### 3.1. Nối dây

| Cổng | Bo 1 (chủ) | Bo 2 (phụ) |
|---|---|---|
| RF1 | Anten TX1, phát `tx0.dat` | Anten TX2, phát `tx1.dat` |
| RF2 | Anten RX1, ghi `rx0.dat` | Anten RX2, ghi `rx1.dat` |
| MIMO EXPANSION | Cáp MIMO sang bo 2 | Cáp MIMO sang bo 1 |
| GB ETHERNET | Máy Ubuntu | Để trống, dữ liệu đi qua cáp MIMO |
| REF IN, PPS IN | Để trống | Để trống |
| IP | 192.168.10.2 | 192.168.10.3 (phải đổi, hai bo đang trùng IP) |

Vì sao mỗi bo phát một luồng: N210 chỉ có 1 TX DSP nên một bo không phát được hai luồng độc lập ở 144 MHz.

### 3.2. Thông số vô tuyến

| Mục | Giá trị | Lý do |
|---|---|---|
| Tần số phát | 144 MHz | Trong dải TX DSP ±200 MHz và băng 144 MHz của VERT400 |
| Tần số đặt ở bên thu | 44 MHz | ADC 100 MS/s: 144 MHz gập về 144 − 100 = 44 MHz, không đảo phổ |
| Tốc độ mẫu | 100e6/12 ≈ 8,333 MS/s | Nhật chốt 12/12/2026, thay 100e6/13. Hệ số chẵn dùng được bộ lọc nửa băng: mép băng tụt khoảng 1,1 dB mỗi phía thay vì 4,6 dB (tính toán, chưa đo). File phát giữ nguyên, không resample; tín hiệu rộng khoảng 4,7 MHz |
| Đồng bộ bo 2 | Nguồn nhịp và nguồn thời gian đều là `mimo` | Hai bo chung nhịp: không lệch tần số, không trôi thời gian |
| Lưu lượng | Khoảng 533 Mbit/s mỗi chiều (2 kênh, 16 bit) | Vừa Gigabit Ethernet |
| Tên anten, gain RF | Để trống, 0 | Card Basic không có |

### 3.3. Đặt anten

- Hai anten phát cách nhau khoảng 1 m, hai anten thu cũng vậy (nửa bước sóng ở 144 MHz là 1,04 m).
- Lần đầu đặt RX1 gần TX1, RX2 gần TX2: `h11`, `h22` lớn, `h12`, `h21` nhỏ nên dễ tách. Sau đó mới thử cách đặt khác.
- Ghi vào báo cáo cách đặt của từng lần đo. Cách đặt đầu tiên gần giống hai đường SISO song song, nên phải đo cả `h12`, `h21` để cho thấy hai luồng có trộn vào nhau.

### 3.4. Chuỗi xử lý

**Nhật chốt 12/12/2026:** dùng toàn bộ máy phát và máy thu **tự viết của Nhật** trong `02_mo-phong/`, vì đã có preamble, bù CFO và MIMO 2x2. Không dùng chuỗi PDSCH 5G Toolbox của Thành.
**Không trộn** máy phát của chuỗi này với máy thu của chuỗi kia: chuỗi tự viết bỏ ô DC, chuỗi 5G Toolbox đặt dữ liệu ở ô DC, nên vị trí sóng mang con lệch nhau.

## 4. Các bước

Làm từng bước, xong mỗi bước thì dừng chờ Nhật duyệt. Nhánh A và B chạy song song được.

### A. Phần cứng (Ubuntu, Nhật chạy lệnh)

| Bước | Việc | Đạt khi |
|---|---|---|
| A1 | Sóng sin 100 kHz, biên độ 0,1, qua **cáp có suy hao** RF1 → RF2, làm trên từng bo. Thử subdev `A:A`, `A:B`, `A:AB` | Thấy vạch rõ; biết RF1, RF2 ứng với subdev nào |
| A2 | Cắm riêng bo 2, lưu kết quả probe, đổi IP thành 192.168.10.3, tắt bật nguồn. Sau đó mới nối cáp MIMO | UHD thấy cả hai bo; bo 2 báo khoá nhịp theo cáp MIMO |
| A3 | Sóng sin qua anten, từ 20–30 cm rồi xa dần | Vạch cao hơn nền ≥ 20 dB; ghi lại khoảng cách xa nhất còn đạt |

Không nối thẳng RF1 sang RF2 khi chưa có suy hao. Bắt đầu bằng biên độ nhỏ.

### B. Phần mềm (viết test trước code)

| Bước | Việc | Đạt khi |
|---|---|---|
| B1 | **Máy phát 2 luồng**: ghi `tx0.dat`, `tx1.dat` và `mimo_ref.mat` | Hai file cùng độ dài; mọi mẫu có \|I\|, \|Q\| ≤ 1; đọc lại đúng khung đã tạo |
| B2 | **Máy thu 2 luồng**: đọc `rx0.dat`, `rx1.dat`, tìm khung chung một vị trí, giải 2x2, in BER, EVM từng luồng và `cond(H)` | Test qua |
| B3 | Khứ hồi B1 → kênh 2x2 giả lập → B2 | BER = 0 khi không nhiễu, cả khi file thu bắt đầu ở vị trí bất kỳ |
| B4 | **Script chạy hai bo**: tham số tần số phát và thu riêng, subdev, hai địa chỉ; hai kênh phát và hai kênh thu bắt đầu cùng thời điểm, hai file thu lệch không quá 3 mẫu (0,4 µs, đo ở `testplan_buoc4c.md`) | Test qua ở chế độ bo giả |

Phần phải sửa so với code hiện có:
- `ghi_tx_file.m`, `thu_file.m`, `layKhungTuDong.m`: đang chỉ xử lý một luồng.
- `phat_thu_loopback.py` và hai file `.grc`: đang đặt 2,45 GHz, anten `TX/RX` và `RX2`, gain RF, một bo. (Đã xoá ngày 21/12/2026.)

**Nhật chốt 12/12/2026:** preamble phát ở **cả hai anten** (bước 2f chỉ phát ở anten 1), vì khi RX2 đặt gần TX2 và xa TX1, preamble chỉ từ TX1 đến RX2 sẽ yếu. Chi tiết: `04_kiem-thu/testplan_buoc4b.md`.

### C. Ghép phần cứng và phần mềm

| Bước | Việc | Đạt khi |
|---|---|---|
| C1 | SISO qua anten, từng bo một, dùng `tx.dat` | EVM < 15% |
| C2 | Phát hai luồng, đo ma trận kênh 2x2 | `cond(H)` < 10 (Nhật duyệt 12/12/2026, xem lại sau lần đo đầu) |
| C3 | MIMO 2x2 thật | EVM < 15% trên cả hai luồng |
| C4 | Đo vài khoảng cách và cách đặt anten, đối chiếu mô phỏng ở cùng SNR | Có bảng và hình cho báo cáo |

## 5. Rủi ro và phương án dự phòng

| Rủi ro | Dấu hiệu | Xử lý |
|---|---|---|
| Tín hiệu yếu | A3 không đạt 20 dB ở cự ly ngắn | Đặt anten gần hơn, tăng biên độ; cuối cùng là thêm LNA |
| Kênh khó tách hai luồng | `cond(H)` lớn, EVM xấu dù SNR tốt | Giãn anten, đổi vị trí, một cặp đứng một cặp nằm; cuối cùng là Alamouti (cùng dữ liệu trên hai anten) |
| Hai bo không khoá nhịp | Hai luồng lệch tần số, EVM xấu dần trong file | Kiểm cáp MIMO; thay bằng nguồn 10 MHz và PPS chung, mỗi bo một đường Ethernet |
| Rớt mẫu | Terminal in `U`, `O` hoặc `D` | Tăng buffer UDP (chưa xác nhận đã tăng), ghi file ngắn |
| Nhiễu dải khác gập vào 44 MHz | Có vạch lạ khi chưa phát | Xem phổ trước khi phát; lọc thông dải trước RF2 |
| MIMO đồng thời không đạt | C3 không đạt sau các cách trên | MIMO 2x2 ảo (phát lần lượt rồi cộng), ghi rõ trong báo cáo là không đồng thời |

## 6. Phối hợp

| Người | Việc | Tài liệu |
|---|---|---|
| Nhật | Phần cứng, chạy bo (nhánh A và C) | [Hướng dẫn chạy](../../07_lo-trinh-5-buoc/buoc-4_usrp-cap/tai-lieu/HUONG-DAN-CHAY.md) |
| Hưng | Nâng cấp máy phát | [de-xuat-nang-cap-may-phat.md](de-xuat-nang-cap-may-phat.md) |
| Thành | Nâng cấp máy thu | [de-xuat-nang-cap-may-thu.md](de-xuat-nang-cap-may-thu.md) |

Hai bạn làm trên code của Nhật (mục 3.4), song song với phần cứng. Không việc nào của hai bạn chặn lần phát thử đầu tiên.

## 7. Việc tiếp theo

1. B1 xong ngày 12/12/2026 (`04_kiem-thu/testplan_buoc4b.md`, 12/12 test qua).
2. B2 xong ngày 12/12/2026 (`04_kiem-thu/testplan_buoc4c.md`, 15/15 test qua).
3. B3 xong ngày 12/12/2026 (`04_kiem-thu/testplan_buoc4d.md`, 12/12 test qua). Giữ ZF. SNR cần: 18,8 dB khi `cond(H)` = 1; 22,4 dB khi 2,63; 27,2 dB khi 5; 32,9 dB khi 10.
4. B4 đã viết ngày 12/12/2026 (`03_phan-cung-usrp/phat_thu_mimo.py`, `04_kiem-thu/testplan_buoc4e.md`). Còn lại: chạy 3 test nhóm U trên Ubuntu, rồi chép hai file thu của bo giả về Windows chạy `thu_mimo.m`. Song song: Nhật làm A1 trên Ubuntu.
