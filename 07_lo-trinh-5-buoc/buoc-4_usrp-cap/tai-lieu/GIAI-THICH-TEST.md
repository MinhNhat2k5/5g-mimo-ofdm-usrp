# Giải thích test bước 4b–4e

Yêu cầu gốc: `04_kiem-thu/testplan_buoc4b.md` đến `testplan_buoc4e.md` (mục "Thay đổi" ghi mọi lần sửa). Cách đọc file test MATLAB: [bước 1](../../buoc-1_mo-phong-thuan/tai-lieu/GIAI-THICH-TEST.md), phần 1.

| Chạy | Lệnh | Kết quả 12/12/2026 |
|---|---|---|
| Test MATLAB | `runtests('04_kiem-thu')` | 126/126 qua: 87 của bước 1–4a, 39 của 4b–4d |
| Test script bo | `python -m unittest 04_kiem-thu/test_phat_thu_mimo.py` | 9 test nhóm W qua; **3 test nhóm U chưa chạy**, cần GNU Radio trên Ubuntu |

---

## 1. Máy phát: `test_phat_mimo.m` (12 test)

| Mã | Test | Kiểm tra |
|---|---|---|
| T1, T2 | `testPreambleHaiAnten`, `testCongSuatPreamble` | Preamble ở cả hai anten, chia √2, tổng công suất bằng SISO |
| T3 | `testMacDinhKhongDoi` | Không bật tham số mới thì khung 2f và SISO không đổi |
| T4, T5 | `testDongPhatHaiCot`, `testDemMauBiCat` | Lặp khung không trộn hai anten; đếm đúng số giá trị bị cắt |
| T6 | `testTiLeCat` | g = 0,5: dưới 0,1% giá trị bị cắt, QPSK và 16QAM |
| T7, T8 | `testBaFile`, `testThamChieu` | Đúng kích thước file; từ `mimo_ref.mat` dựng lại đúng hai file |
| T9 | `testDungLuong` | `tx0.dat` chứa lớp 1, `tx1.dat` chứa lớp 2 |
| T10, T11 | `testDongBoKenhNgauNhien`, `testPreambleTrietTieu` | Tìm đúng khung qua 100 kênh ngẫu nhiên, kể cả khi preamble mất ở một anten thu |
| T12 | `testGiaiTuFile` | Đọc hai file, trộn qua H, giải bằng máy thu 2f: BER = 0 |

**Nên đọc T12 trước:** đó là toàn hệ thống thu nhỏ trong một test.

## 2. Máy thu: `test_thu_mimo.m` (15 test)

| Mã | Test | Kiểm tra |
|---|---|---|
| R1, R2 | `testCatChung`, `testChuaDuMau` | Hai cột cắt cùng chỗ; đếm theo hàng, không theo `numel` |
| R3, R4 | `testQPSK`, `test16QAM` | Toàn chuỗi qua "bo giả" trong MATLAB, BER = 0 |
| R5 | `testKhongNhamLop` | Lỗi của lớp 2 không bị tính cho lớp 1 |
| R6, R7 | `testCondVaH`, `testKenhXau` | `cond(H)` và biên độ kênh đúng, cả khi kênh xấu |
| R8, R9 | `testMucThuLech`, `testPreambleTrietTieu` | Một anten yếu hơn 20 dB; preamble mất ở một anten |
| R10 | `testDoanLangDau` | Bỏ đúng đoạn chỉ có nhiễu ở đầu bản ghi |
| R11 | `testLechHaiBo` | Hai file lệch 3 mẫu vẫn giải được |
| R12 | `testSISO` | SISO giữ nguyên dạng kết quả |
| R13–R15 | `testScript`, `testHaiFileLechDoDai`, `testCanhBao` | `thu_mimo.m` chạy trọn vẹn; đủ ba cảnh báo |

**R5 làm thế nào:** đảo bit tham chiếu của riêng lớp 2. Kết quả phải là lớp 1 không lỗi, lớp 2 lỗi toàn bộ. Nhầm thứ tự lớp ở đâu cũng lộ ra.

## 3. Khứ hồi có nhiễu: `test_khuhoi_mimo.m` (12 test)

| Mã | Test | Kiểm tra |
|---|---|---|
| K1 | `testDungSNR` | SNR tạo ra đúng SNR đặt, lệch < 0,2 dB |
| K2 | `testKhongNhieu` | Không nhiễu: BER = 0 |
| K3 | `testCongThucEVM` | EVM khớp công thức lý thuyết, k trong [1; 2,1] |
| K4, K5 | `testEVMGiamTheoSNR`, `testEVMTangTheoCond` | EVM giảm khi SNR tăng, tăng khi `cond(H)` tăng |
| K6 | `testDatNguong` | `cond(H)` = 2,63, 24 dB: cả hai luồng EVM < 15% |
| K7 | `testMMSE` | MMSE không tệ hơn ZF |
| K8, K9 | `testDongBo`, `testDongBoTrietTieu` | 15 dB: 200/200 khung đúng vị trí |
| K10–K12 | `testDoSNR`, `testDoSNRTungAnten`, `testSNRTrongGiaiDong` | `doSNR` lệch < 1 dB |

**K3 có giá trị nhất cho báo cáo:** nó so mô phỏng với công thức tính độc lập. Hai cạnh của khoảng k có lý do: k = 1 là biết kênh chính xác, k = 2 là cận trên khi ước lượng từ DMRS, cộng 5% dư.

## 4. Script hai bo: `test_phat_thu_mimo.py` (12 test)

**Nhóm W (9 test)** chạy ở mọi máy. Lớp `BoGia` thay thư viện `gnuradio` bằng bản giả, chỉ ghi lại script đã gọi lệnh nào, tham số gì.

| Mã | Kiểm tra |
|---|---|
| W1 | Tốc độ, địa chỉ, biên độ mặc định |
| W2 | Chín kiểu tham số hoặc file sai đều bị chặn trước khi chạm vào bo |
| W3, W4 | Bo 2 lấy nhịp từ cáp MIMO; không khoá được thì không phát |
| W5 | Hẹn giờ phát và thu đúng thứ tự, cách nhau 0,1 s |
| W6 | 144 MHz phát, 44 MHz thu; không đặt anten, không đặt gain |
| W7 | Không phát lặp đoạn lặng |
| W8 | Chế độ một bo không đụng tới cáp MIMO |
| W9 | Không tráo file giữa hai bo |

**Nhóm U (3 test)** chạy GNU Radio thật với `--gia`: đủ mẫu, khung nối liền, hai file thẳng hàng.

**Nhóm W không chứng minh được gì về bo thật**, chỉ chứng minh script ra lệnh đúng như thiết kế.

## 5. Lỗi test đã tìm ra

| Lỗi | Ở đâu | Cách phát hiện |
|---|---|---|
| Dung sai lệch giờ ghi 36 mẫu, thực tế khoảng 3 | Yêu cầu 4c | Đo EVM theo độ lệch |
| Phát lặp cả đoạn lặng sinh slot rác | Thiết kế script cũ | Giải bản ghi dài hơn một vòng file |
| R1, W4, W9 hỏng do chính test | Test | Kiểm ý định của test trên bản sao ngoài repo |
| NaN ở file phát thứ hai lọt qua `kiem_truoc` | `phat_thu_mimo.py` | Thử lại điều tài liệu khẳng định; đã thêm vào W2 |
| R13 lúc qua lúc không | `thu_mimo.m` để lọt thanh công cụ vào hình | Chạy lại nhiều lần |

Chưa làm **thí nghiệm cài lỗi** có hệ thống như bước 2 và 3. Mới thử một lỗi: tráo hai file phát trong script thì W9 bắt được.
