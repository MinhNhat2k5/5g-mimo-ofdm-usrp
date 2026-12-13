# Testplan bước 4b – Máy phát 2 luồng cho hai bo N210 (bước B1 của kế hoạch MIMO)

Trạng thái: **Nhật duyệt 12/12/2026, đã làm xong**. 12/12 test của bước này qua; toàn bộ 99/99 test MATLAB qua.
Kế hoạch: [KE-HOACH-MIMO-2BO.md](../01_tai-lieu/ke-hoach/KE-HOACH-MIMO-2BO.md).

## Yêu cầu

Nhật chốt ngày 12/12/2026: dùng toàn bộ máy phát, máy thu của Nhật; preamble phát ở cả hai anten. Các mục ghi **(đề xuất)** đã được duyệt cùng testplan.

- **Phạm vi:** tạo file phát cho hai bo. Máy thu 2 luồng (B2), kênh giả lập có nhiễu (B3) và script chạy bo (B4) làm ở bước sau.
- **Preamble hai anten:** thêm tham số `p.preambleMoiAnten` trong `nrParams`.
  - `false` (mặc định): như bước 2f, preamble chỉ ở anten 1. Mọi kết quả và test cũ giữ nguyên.
  - `true`: `taoKhung` đặt cùng một preamble ở mọi anten, mỗi anten nhân 1/√nLop **(đề xuất)**. Tổng công suất preamble bằng SISO, và trên mỗi anten preamble mạnh bằng phần slot.
- **Dòng phát nhiều cột:** `[x, nCat] = taoDongPhat(khung, nLap, nLang)` nhận khung [nMau x nLop], trả x [(nLang + nLap·nMau) x nLop]. Cắt I, Q ở ±1 từng giá trị; nCat là tổng số giá trị bị cắt ở mọi cột. SISO giữ nguyên kết quả cũ. Hàm hiện tại dùng `khung(:)` nên sẽ nối hai anten thành một cột dài, phải sửa.
- **Script `ghi_tx_mimo.m`** (đặt ở `buoc-4_usrp-cap/`), ghi ba file:
  - `tx0.dat`: anten 1, phát từ bo 1. `tx1.dat`: anten 2, phát từ bo 2. Định dạng fc32 như `tx.dat`.
  - `mimo_ref.mat`: `p`, `bits`, `modOrder`, `nLap`, `nLang`. Đủ để máy thu tính BER, EVM.
  - Đặt trước khi chạy được: `modOrder` (4), `nLap` (20), `nLang` (76 923), `thuMuc` (`05_du-lieu/iq-tho`). `thuMuc` để test ghi vào thư mục tạm, không đè file thật.
- `ghi_tx_file.m` và `tx.dat` (SISO) giữ nguyên, vẫn cần cho bước C1.
- **Biên độ:** giữ `p.gPhat = 0.5` như bước 2f.

## Bảng test

File test: `test_phat_mimo.m`.

| ID | Kiểm tra | Căn cứ |
|---|---|---|
| T1 | `preambleMoiAnten = true`, nLop = 2: 548 mẫu đầu của **mỗi** cột = preamble/√2; phần slot cột i = `ofdmMod` lưới lớp i chia √2 | Preamble hai anten |
| T2 | Công suất preamble cộng hai anten bằng SISO (sai số < 1e-12) | Chia 1/√nLop |
| T3 | Không đặt `preambleMoiAnten`: cột 2 bằng 0 trong 548 mẫu đầu. nLop = 1: đặt `true` hay `false` đều ra cùng khung | Không phá bước 2f và SISO |
| T4 | `taoDongPhat` với khung 2 cột có giá trị khác nhau: đúng kích thước; nLang mẫu đầu bằng 0 ở cả hai cột; mọi khung ở cột i = khung cột i đã cắt ±1 | Không trộn hai anten |
| T5 | `taoDongPhat`, khung tự dựng có số giá trị vượt ±1 biết trước ở từng cột: nCat = tổng của hai cột × nLap; mọi \|I\|, \|Q\| ≤ 1 | Không gửi mẫu vượt biên cho UHD |
| T6 | 200 khung dữ liệu ngẫu nhiên, QPSK và 16QAM, g = 0.5: tỉ lệ giá trị bị cắt < 0.1% | Cùng ngưỡng với B2 của bước 4a |
| T7 | Chạy `ghi_tx_mimo.m` vào thư mục tạm: có đủ ba file; `tx0.dat`, `tx1.dat` đều dài 8·(nLang + nLap·8228) byte; đọc lại được, mọi \|I\|, \|Q\| ≤ 1 | Định dạng GNU Radio, hai file cùng độ dài |
| T8 | Chỉ dùng `mimo_ref.mat` dựng lại dòng phát: khớp `tx0.dat`, `tx1.dat` (sai số float32) | Tham chiếu đủ và đúng thứ tự anten |
| T9 | Cắt một slot từ từng file, `ofdmDemod`: file i cho lưới lớp i (EVM < 1%, do có vài mẫu bị cắt), và hai lưới khác nhau | Đúng luồng ở đúng file |
| T10 | Đồng bộ với preamble hai anten: 100 kênh phẳng 2x2 ngẫu nhiên, trễ 0–2000 mẫu, CFO 3 kHz, không nhiễu: `dongBoCFO` trả đúng vị trí 100/100 | Máy thu hiện có vẫn tìm được khung |
| T11 | Trường hợp xấu: H = [1 −1; 1 1], preamble triệt tiêu hẳn ở anten thu 1: `dongBoCFO` vẫn đúng vị trí nhờ anten thu 2 | Hai preamble giống nhau có thể triệt nhau |
| T12 | Một khung đọc từ hai file, qua H = [1 0.5; 0.4 1], trễ 777 mẫu, CFO 3 kHz, không nhiễu, giải bằng các hàm 2f có sẵn (ZF): BER = 0 ở cả hai lớp | File phát giải được bằng máy thu của Nhật |
| — | Mọi test MATLAB cũ vẫn qua | SISO và bước 2f không đổi |

## Vì sao cần T11

Hai anten phát cùng một preamble, nên anten thu r nhận `(h_r1 + h_r2) × preamble`. Nếu `h_r1 ≈ −h_r2` thì anten đó mất preamble.
Cả hai anten thu chỉ cùng mất khi `H·[1; 1] = 0`, tức H suy biến; lúc đó hai luồng cũng không tách được. `dongBo` cộng năng lượng của các anten thu, nên về nguyên tắc chỉ cần một anten thu còn preamble.
Khi có nhiễu, trường hợp gần triệt tiêu vẫn kém chính xác hơn. Phần này đo ở B3.

## Điều cần biết khi lên bo

Hệ số 1/√2 có từ bước 2f để so BER với SISO ở cùng tổng công suất. Trên bo thật, mỗi anten có DAC riêng, nên hệ số này làm mỗi anten yếu đi 3 dB không cần thiết. Giữ nguyên ở bước này; nếu C2 cho thấy thiếu SNR thì xét tăng `gPhat` và đo lại tỉ lệ cắt.

## Thay đổi

- 12/12/2026: chạy test trước khi có code: 10/12 fail như mong đợi. T3 và T5 qua ngay vì chỉ kiểm phần hành vi cũ phải giữ. Sau khi viết code không sửa test nào.
