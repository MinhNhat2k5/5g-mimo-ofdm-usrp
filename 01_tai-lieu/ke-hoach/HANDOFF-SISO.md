# HANDOFF – Bo N210 thật: card Basic TX/RX, chuyển hướng sang SISO-OFDM qua anten

Viết 12/12/2026 trên máy Ubuntu. **Đọc hết file này trước khi làm gì.** Nối tiếp [HANDOFF-UBUNTU.md](HANDOFF-UBUNTU.md) (giả định card RF, nay đã sai một phần) và [HANDOFF.md](HANDOFF.md) (các bước mô phỏng).

## 1. Tóm tắt một đoạn

Đã kết nối được bo N210 thật. Kiểm bằng `uhd_usrp_probe`: bo lắp **card Basic TX + Basic RX**, **không phải card RF** (WBX/SBX/UBX). Card Basic không có bộ trộn, LO, khuếch đại hay lọc: chỉ làm việc ở tần số thấp (≤ khoảng 200 MHz), **không phát được 2.45 GHz**, mọi giả định "anten 2.4 GHz, `TX/RX` → `RX2`, gain RF" trong kế hoạch cũ đều sai. Lab không có bo/card khác. Nhật chốt: **mục tiêu tối cao là truyền qua anten**; đề tài chuyển từ MIMO-OFDM sang **SISO-OFDM theo 5G NR**, phát không dây ở **băng 144 MHz** bằng anten **VERT400** có sẵn. **Chưa phát gì lên bo**, chưa xin phép băng tần, chưa báo thầy.

## 2. Bối cảnh, quy tắc

- Đề tài ET4240E (HUST). Nhật làm phần cứng (Ubuntu + GNU Radio). Thành máy thu, Hưng máy phát. Repo nhánh `Nguyen-Minh-Nhat` chỉ chứa việc của Nhật.
- **Chia máy:** Windows có MATLAB (tạo `tx.dat`, giải `rx.dat`); Ubuntu **không có MATLAB**, chỉ GNU Radio + UHD điều khiển bo.
- Quy tắc (bắt buộc, giữ từ các handoff trước):
  1. **Không commit/push/tạo nhánh** khi Nhật chưa đồng ý rõ cho đúng lần đó. Commit message **không** có dòng ghi công Claude / Co-Authored-By.
  2. **Hỏi trước khi làm.** Nhật tự chạy lệnh để học: Claude giải thích → đưa lệnh → chờ Nhật dán kết quả → tóm tắt → hỏi rồi mới ghi file/làm bước tiếp. Không tự chạy lệnh lên bo, không tự sửa file.
  3. Báo lỗi trước khi sửa (bằng chứng + các cách + đề xuất). Test trước code. Tiếng Việt. Chỉ ghi số đo thật.
  4. An toàn: bắt đầu biên độ nhỏ; nối cáp TX → RX qua suy hao nếu có.

## 3. Phần cứng đã đọc được (chi tiết: `03_phan-cung-usrp/cau-hinh/thong-so-bo-n210.md`)

| Mục | Giá trị |
|---|---|
| Bo mẹ | N210 r4, serial 320AFE1, MAC 00:80:2f:32:29:fa, IP 192.168.10.2 |
| FW / FPGA | 12.4 / 11.1, **khớp UHD 4.8.0** (không lỗi compat, không cần nạp lại) |
| RX DSP | 2 bộ, dịch ±50 MHz |
| TX DSP | 1 bộ, dịch ±200 MHz |
| **RX dboard** | **Basic RX** (serial 3205138): frontend AB/BA/A/B, −250…250 MHz, **không gain, không tên anten** |
| **TX dboard** | **Basic TX** (serial 3205142): như trên |
| ADC / DAC | ads62p44 (gain số 0–6 dB) / ad9777 (không gain); danh định 14 bit 100 MS/s / 16 bit 400 MS/s |
| Mặt bo | RF1, RF2 (SMA), REF IN, PPS IN, GigE, MIMO, 6 LED A–F. **Chưa biết** RF1/RF2 nối cổng A/B nào của card Basic |
| Anten | **VERT400** (ba băng 144 / 400 / 1200 MHz theo hãng); chỉ băng 144 MHz dùng được với card Basic |

## 4. Đã làm trên Ubuntu

| Việc | Kết quả |
|---|---|
| Cài GNU Radio 3.10.12 + UHD 4.8.0 bằng radioconda (`~/apps/GNU/radioconda`), image N210 đã tải | Xong |
| Cấu hình mạng `usrp` (eno1, 192.168.10.1/24) | Xong; ping bo ~1–2 ms |
| `uhd_find_devices`, `uhd_usrp_probe` | Thấy bo; lần đầu lỗi vì cáp chưa có link (`NO-CARRIER`) |
| Buffer UDP | **Chưa xác nhận đã tăng** (lúc probe vẫn 212 992 byte) |
| `03_phan-cung-usrp/kiem_rx.py` + `04_kiem-thu/test_kiem_rx.py` (6 test) | Kiểm nhanh `rx.dat` (RMS, bão hoà, số khung, SNR thô, gợi ý gain). Qua test với bản ghi giả từ `tx.dat` |
| `03_phan-cung-usrp/phat_thu_loopback.py` + `test_phat_thu_loopback.py` (4 test) | Phát `tx.dat` lặp, ghi `rx.dat`, tự dừng; `--gia` = bo giả. Qua test ở chế độ bo giả. **Viết cho card RF → phải sửa** (mục 7) |
| `phat_thu_loopback.grc` (Claude) và `loopback_tu_lam.grc` (Nhật tự dựng, đã đối chiếu: tương đương) | **Viết cho card RF → phải sửa** |
| 10/10 test Python | Qua (`python -m unittest 04_kiem-thu/test_kiem_rx.py 04_kiem-thu/test_phat_thu_loopback.py`, python của radioconda) |

## 5. Vấn đề gặp phải và thảo luận

1. **Card Basic thay vì card RF.** Không phát được GHz. Không có gain analog (chỉ gain số ADC), không có tên anten `TX/RX`/`RX2`.
2. **Không có bo/card khác** để làm MIMO 2x2 qua anten. Đã xét các phương án:
   - MIMO ảo qua cáp (4 lần ghi rồi ghép) – làm được nhưng không qua anten.
   - MIMO thật qua cáp dùng 2 cổng DAC (A, B) + 2 cổng ADC (A, B) của card Basic (1 TX DSP: phần thực → cổng A, phần ảo → cổng B; ghép `x1_IF + j·x2_IF` ở ~20 MS/s) – khả thi về lý thuyết, chưa thử.
   - MIMO qua anten: **không làm được** với phần cứng này.
   - Mô phỏng giữa 2 máy tính qua mạng (ZMQ): vẫn là mô phỏng, **không** thay được bo.
3. **Quyết định của Nhật:** ưu tiên tuyệt đối là **truyền qua anten** ⇒ **SISO-OFDM 5G NR không dây ở 144 MHz**. MIMO 2x2 (bước 2f) giữ làm phần mô phỏng / hướng mở rộng.
4. **Từ khoá đề tài gốc là MIMO** ⇒ đổi sang SISO là thay đổi lớn: **phải báo thầy và được đồng ý**; báo Thành, Hưng.

Tên đề tài đề xuất (chờ thầy chốt):
- "Hệ thống SISO-OFDM theo chuẩn 5G NR trên USRP N210, truyền không dây ở băng 144 MHz"
- hoặc giữ MIMO: "… mô phỏng MIMO 2x2 và thực nghiệm SISO trên USRP N210".

## 6. Phương án kỹ thuật: SISO không dây 144 MHz

| Phía | Đặt | Lý do |
|---|---|---|
| Phát (Basic TX) | `fc` = **144 MHz** | DAC 400 MS/s, TX DSP ±200 MHz |
| Thu (Basic RX) | `fc` = **44 MHz** | ADC 100 MS/s: 144 MHz gập (lấy mẫu dưới, vùng Nyquist 3, không đảo phổ) về 144 − 100 = 44 MHz; RX DSP chỉ ±50 MHz |
| Tốc độ mẫu | 100e6/13 (giữ nguyên, `tx.dat` dùng được) | Như HANDOFF-UBUNTU |
| Anten (trường antenna của UHD) | **để trống** | Card Basic không có tên anten |
| Gain | 0 (không có tác dụng) | Chỉnh mức bằng biên độ file / gain số ADC |

Rủi ro và cách giảm:

| Rủi ro | Không tốn tiền | Nếu mua thêm |
|---|---|---|
| SNR thấp (không PA/LNA) | Anten gần (20–50 cm), cùng phân cực; biên độ phát cao hơn | LNA/PA băng 144 MHz |
| Không có lọc chọn băng (nhiễu dải khác gập vào) | 144→44 MHz không trùng FM (gập về 0–12 MHz); xem phổ trước khi phát | Lọc thông dải 144 MHz trước RF2 |
| Ảnh phụ của DAC (vd 400 − 144 = 256 MHz) | Biên độ vừa phải, khoảng cách ngắn | Lọc sau RF1 |
| RF1/RF2 nối cổng nào | Bước 1 (sóng sin qua cáp) hoặc mở vỏ xem | – |
| 144–146 MHz là băng nghiệp dư | **Hỏi thầy/lab trước khi phát** | – |

## 7. Việc tiếp theo (theo thứ tự, mỗi bước hỏi Nhật)

0. Hỏi thầy/lab: đồng ý chuyển SISO + được phát 144 MHz công suất nhỏ trong lab. Báo Thành, Hưng.
1. **Sóng sin qua cáp**: RF1 → (suy hao) → RF2. Flowgraph mới (Nhật tự dựng): `Signal Source` (sin 100 kHz, biên độ 0.1) → `USRP Sink` (fc 144 MHz, antenna trống, gain 0); `USRP Source` (fc 44 MHz) → `QT GUI Frequency Sink`. Đạt khi thấy vạch rõ. Đồng thời xác định RF1/RF2 ứng với subdev nào (thử `A:A`, `A:B`, `A:AB`).
2. **Sóng sin qua anten VERT400**: 20–30 cm rồi xa dần; đo vạch cao hơn nền ≥ 20 dB ở khoảng cách nào.
3. **Sửa `phat_thu_loopback.py` + `.grc`** cho card Basic (viết test trước): tham số `--tx-fc`, `--rx-fc` riêng, bỏ antenna/gain RF, chọn subdev; `kiem_rx.py` giữ nguyên.
4. **`tx.dat` qua anten** → `kiem_rx.py` trên Ubuntu → chép `rx.dat` sang Windows → `thu_file.m`. Đạt khi EVM < 15%.
5. Đo nhiều khoảng cách, đối chiếu mô phỏng (bước 2) ở cùng SNR → bảng/hình cho báo cáo.
6. Cập nhật kế hoạch, README các bước theo hướng SISO.

## 8. File liên quan

- `03_phan-cung-usrp/cau-hinh/` – thông số bo, kết quả probe, nhật ký cài đặt Ubuntu.
- `03_phan-cung-usrp/README.md` – các script phần cứng.
- `07_lo-trinh-5-buoc/buoc-4_usrp-cap/` – `ghi_tx_file.m`, `thu_file.m` (MATLAB, Windows).
- `05_du-lieu/iq-tho/tx.dat`, `tx_ref.mat` – file phát SISO QPSK (241 483 mẫu, đỉnh 1.0, 76 923 mẫu lặng đầu; đã kiểm bằng numpy).
