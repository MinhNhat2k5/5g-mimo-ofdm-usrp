# HANDOFF – MIMO 2x2 thật với hai bo N210, 144 MHz

Viết 12/12/2026 trên máy Windows, cho session tiếp theo (chủ yếu trên Ubuntu). **Đọc hết file này trước khi làm gì.**
Đây là handoff **duy nhất còn dùng**. Ba bản cũ (`HANDOFF.md`, `HANDOFF-UBUNTU.md`, `HANDOFF-SISO.md`) đã xoá ngày 12/12/2026; cần tra thì xem commit `1823924`, ví dụ `git show 1823924:01_tai-lieu/ke-hoach/HANDOFF-SISO.md`.

## 1. Tóm tắt

Nhật có thêm bo N210 thứ hai, nên đề tài quay lại **MIMO 2x2 thật**: hai bo phát hai luồng khác nhau cùng lúc, cùng tần số, qua anten VERT400 ở 144 MHz. SISO chỉ là bước kiểm đường truyền.

Phần mềm phát, thu và script chạy hai bo **đã viết xong, đã qua test trên Windows**. Nhưng:
- Script hai bo **chưa chạy lần nào với GNU Radio thật**.
- **Chưa phát tín hiệu nào từ bo**, kể cả một bo. Mọi kết quả BER, EVM đến nay là mô phỏng.

**Việc đầu tiên:** mục 7, bước 1 (chạy thử bằng bo giả trên Ubuntu).

## 2. Bối cảnh và quyết định

- Đề tài ET4240E (HUST). **Nhật**: phần cứng, chạy bo. **Hưng**: nâng cấp máy phát. **Thành**: nâng cấp máy thu. Hai bạn làm trên code của Nhật.
- Repo: nhánh `Nguyen-Minh-Nhat` của https://github.com/MinhNhat2k5/5g-siso-ofdm-usrp. Gốc repo là thư mục `Project/` trên Windows.
- **Chia máy:** Windows có MATLAB R2025a (tạo file phát, giải file thu). Ubuntu không có MATLAB, chỉ có GNU Radio + UHD để chạy bo.

Nhật đã chốt ngày 12/12/2026, **không hỏi lại**:

| Mục | Quyết định |
|---|---|
| Mục tiêu | MIMO 2x2 thật, hai bo, qua anten |
| Chuỗi xử lý | Toàn bộ máy phát, máy thu của Nhật; không dùng chuỗi 5G Toolbox của Thành |
| Tốc độ mẫu | 100e6/12, thay 100e6/13 |
| Preamble | Ở cả hai anten |
| Cân bằng | ZF |
| Ngưỡng đạt | EVM < 15% ở cả hai luồng; `cond(H)` < 10, xem lại sau lần đo đầu |
| Thiết bị, phép phát 144 MHz | Nhật xác nhận đã có đủ |

## 3. Quy tắc làm việc (bắt buộc)

1. **Không commit, push, tạo nhánh, merge** khi Nhật chưa đồng ý rõ cho đúng lần đó. Commit message **không** có dòng ghi công Claude hay Co-Authored-By.
2. **Không tự chạy lệnh lên bo.** Claude giải thích → đưa lệnh → Nhật tự chạy và dán kết quả → tóm tắt → hỏi rồi mới làm bước tiếp.
3. **Báo lỗi trước khi sửa:** lỗi gì, bằng chứng, các cách, đề xuất; rồi chờ. Kể cả lỗi nhỏ, lỗi trong test, lỗi do Claude gây ra.
4. **Test trước code.** Không sửa test cho khớp code khi chưa báo.
5. Làm từng bước nhỏ, xong thì dừng chờ duyệt. Không tự xuất PDF.
6. Tiếng Việt. Code có chú thích lý do. Chỉ ghi số đo thật, và nói rõ số nào là mô phỏng.
7. **An toàn bo:** không nối thẳng RF1 sang RF2 khi thiếu suy hao 30 dB. Bắt đầu với `--bien-do 0.1`.

## 4. Bố cục thư mục cần biết

| Đường dẫn | Nội dung |
|---|---|
| `01_tai-lieu/ke-hoach/KE-HOACH-MIMO-2BO.md` | Kế hoạch A, B, C; rủi ro và dự phòng |
| `07_lo-trinh-5-buoc/buoc-4_usrp-cap/tai-lieu/HUONG-DAN-CHAY.md` | **Lệnh từng bước**, đọc kết quả, bảng lỗi. Làm theo file này |
| `07_lo-trinh-5-buoc/buoc-4_usrp-cap/*.m` | `ghi_tx_mimo.m` (phát), `thu_mimo.m` (thu), `khao_sat_mimo.m` (mô phỏng SNR); `ghi_tx_file.m`, `thu_file.m` (SISO) |
| `03_phan-cung-usrp/phat_thu_mimo.py` | Script chạy một hoặc hai bo. `phat_thu_loopback.py` và các file `.grc` cho card RF đã xoá ngày 21/12/2026 |
| `03_phan-cung-usrp/cau-hinh/` | Thông số bo 1, kết quả probe, nhật ký cài Ubuntu |
| `02_mo-phong/` | Hàm máy phát, máy thu, kênh |
| `04_kiem-thu/testplan_buoc4b.md` … `4e.md` | Yêu cầu, số đo và lịch sử thay đổi |
| `05_du-lieu/iq-tho/` | `tx0.dat`, `tx1.dat`, `mimo_ref.mat`, `tx.dat`, `tx_ref.mat` (có trên git). `rx*.dat` bị git chặn, chép tay |

## 5. Môi trường Ubuntu

- GNU Radio 3.10.12, UHD 4.8.0, cài bằng radioconda ở `~/apps/GNU/radioconda`.
- Repo ở `~/Documents/ET4240E_TTVT/github/Nguyen-Minh-Nhat`.
- Cổng mạng `eno1`, cấu hình `usrp`, IP tĩnh `192.168.10.1/24`.
- Mỗi lần mở terminal:

```bash
source ~/apps/GNU/radioconda/bin/activate
cd ~/Documents/ET4240E_TTVT/github/Nguyen-Minh-Nhat
```

- **Bộ đệm UDP:** lần kiểm gần nhất vẫn là 212 992 byte, chưa thấy ghi nhận đã tăng. Lệnh tăng ở mục 4 của hướng dẫn chạy.

## 6. Kết quả đã có

### 6.1. Phần mềm

| Bước | Nội dung | Test |
|---|---|---|
| B1 (4b) | Máy phát 2 luồng | 12/12 |
| B2 (4c) | Máy thu 2 luồng | 15/15 |
| B3 (4d) | Khứ hồi có nhiễu, đo SNR | 12/12 |
| B4 (4e) | Script hai bo | 9/9 nhóm W (kiểm lệnh, bằng thư viện giả); **3 test nhóm U chưa chạy** |

Toàn bộ test MATLAB: 126/126.

### 6.2. Số liệu để đối chiếu khi đo (mô phỏng, kênh phẳng)

| `cond(H)` | 1 | 2,63 | 5 | 10 |
|---|---|---|---|---|
| SNR cần để EVM < 15% | 18,8 dB | 22,4 dB | 27,2 dB | 32,9 dB |

- Hai file thu lệch nhau **không quá 3 mẫu** (0,36 µs). Không nhiễu: lệch 3 mẫu cho EVM 5,1%, lệch 10 mẫu cho 17,3% ở luồng xấu hơn.
- Tráo hai bo không làm hỏng BER, chỉ làm bảng biên độ kênh bị đổi chỗ.
- SNR do `thu_mimo.m` in trên bo có thể cao hơn thật 1–2 dB (ước tính).

### 6.3. Phần cứng

- Bo 1: N210 r4, serial 320AFE1, IP 192.168.10.2, FW 12.4 / FPGA 11.1, khớp UHD 4.8.0. Card Basic TX + Basic RX: không gain, không tên anten.
- Bo 2: Nhật xác nhận giống bo 1. **Chưa có kết quả probe trong repo.**

## 7. Việc tiếp theo

Chi tiết và lệnh đầy đủ ở [HUONG-DAN-CHAY.md](../../07_lo-trinh-5-buoc/buoc-4_usrp-cap/tai-lieu/HUONG-DAN-CHAY.md). Bước trước chưa đạt thì không làm bước sau.

| # | Việc | Đạt khi | Mục hướng dẫn |
|---|---|---|---|
| 1 | Chạy test và bo giả trên Ubuntu | `Ran 12 tests`, `OK`, không có `skipped`; `thu_mimo.m` trên Windows ra BER = 0 | 5 |
| 2 | A1: sóng sin qua cáp có suy hao, từng bo | Thấy vạch; biết RF1, RF2 ứng với subdev nào | 6.1 |
| 3 | A2: probe bo 2, đổi IP thành .3, nối cáp MIMO | Ping được cả hai bo, `uhd_find_devices` thấy cả hai | 6.2, 6.3 |
| 4 | A3: sóng sin qua anten | Vạch cao hơn nền ≥ 20 dB | 6.4 |
| 5 | C1: SISO qua anten, từng bo | EVM < 15% | 7 |
| 6 | C2, C3: MIMO 2x2 | EVM < 15% ở cả hai luồng | 8, 9 |
| 7 | C4: nhiều khoảng cách, đối chiếu mô phỏng | Bảng và hình cho báo cáo | 11 |

Lệnh cho bước 1:

```bash
git pull
python -m unittest 04_kiem-thu/test_phat_thu_mimo.py
python 03_phan-cung-usrp/phat_thu_mimo.py --gia
```

## 8. Vấn đề còn mở

| Vấn đề | Ảnh hưởng | Khi nào biết |
|---|---|---|
| Script chưa chạy với GNU Radio thật | Có thể lỗi API mà thư viện giả không phát hiện | Bước 1 |
| Subdev `A:A` và RF1 phát, RF2 thu là **giả định** | Sai thì không thu được gì. Sửa bằng `--tx-subdev`, `--rx-subdev` | Bước 2 |
| Hai bo có thật sự bắt đầu thu cùng lúc không | Lệch quá 3 mẫu thì EVM xấu. Việc T1 của Thành sẽ bù được | Bước 6 |
| SNR qua anten có đủ không | Card Basic không có khuếch đại. Việc H1 của Hưng thêm được 3 dB | Bước 4, 5 |
| `cond(H)` thật | Bước sóng 2,08 m, anten gần nhau thì hai luồng khó tách | Bước 6 |
| Hai luồng trộn quá ít | Nếu hai số ngoài đường chéo của bảng kênh rất nhỏ thì chỉ giống hai đường SISO song song, chưa chứng minh được MIMO | Bước 6 |
| Phổ tụt ở mép băng do bộ lọc của bo | Tính ra 1,1 dB mỗi phía ở 100e6/12, chưa đo | Bước 5 |
| Đường dẫn công cụ đổi IP `usrp_burn_mb_eeprom` | Suy ra từ cách cài radioconda, có thể phải tìm lại | Bước 3 |

## 9. Việc song song của Hưng và Thành

- [de-xuat-nang-cap-may-phat.md](de-xuat-nang-cap-may-phat.md): H1 tăng biên độ, H2 giảm PAPR, H3 bộ file 16QAM, H4 LDPC.
- [de-xuat-nang-cap-may-thu.md](de-xuat-nang-cap-may-thu.md): T1 bù lệch giờ, T2 lọc nhiễu kênh, T3 loại slot rác, T4 LDPC.

Không việc nào chặn các bước ở mục 7.
