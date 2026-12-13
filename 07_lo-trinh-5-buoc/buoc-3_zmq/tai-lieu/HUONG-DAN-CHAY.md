# Hướng dẫn chạy bước 3 – "Bo ảo" qua ZeroMQ

Đã chạy thử ngày 07/12/2026 trên MATLAB R2025a (Windows): 81/81 test qua. Hai cửa sổ MATLAB riêng, máy thu bật khi máy phát đã gửi ~6000 gói: giải đúng 30/30 slot liên tiếp, BER 3.6×10⁻⁵ ở SNR 20 dB, CFO 9 kHz.

Tài liệu khác của bước 3, cùng thư mục:
- [GIAI-THICH-CODE.md](GIAI-THICH-CODE.md): gói fc32, CFO liên tục, `layKhungTuDong`, hai chương trình.
- [GIAI-THICH-HINH.md](GIAI-THICH-HINH.md): hình chòm sao.
- [GIAI-THICH-TEST.md](GIAI-THICH-TEST.md): 6 test mới và thí nghiệm cài lỗi.
- [NGUON-GOC-THAM-SO.md](NGUON-GOC-THAM-SO.md): cổng, kích thước gói, tốc độ... lấy từ đâu.

---

## 1. Bước 3 làm gì

Từ bước 1 tới 2f, máy phát, kênh và máy thu nằm trong **một** script: máy thu nhận nguyên một bản ghi, biết trước nó dài bao nhiêu. Bo thật thì khác: máy phát đẩy mẫu ra liên tục, máy thu nhận **dòng mẫu không có đầu cuối**, chia thành từng gói, và có thể bật lúc khung đang phát dở.

Bước 3 tách thành **hai chương trình MATLAB chạy song song**, nối nhau bằng ZeroMQ (thư viện gửi tin qua TCP, gọi từ MATLAB qua Python):

```
phat_zmq.m:  khung (2e, lặp liên tục) → kênh (CFO liên tục + AWGN) → goiIQ → ZMQ PUB ──┐
                                                                                    TCP 5555
thu_zmq.m:   ZMQ SUB → moGoiIQ → nối vào buf → layKhungTuDong → OFDM⁻¹ → LS → ZF → CPE → bit ◄┘
```

| Khối mới | Làm gì |
|---|---|
| `goiIQ`, `moGoiIQ` | Mẫu phức ⇄ byte fc32 (float32 I, Q xen kẽ), đúng định dạng `gr_complex` của GNU Radio |
| `kenhTruyen` + `k.n0` | CFO nối liền pha giữa các gói |
| `layKhungTuDong` | Tìm một khung trọn vẹn trong dòng mẫu, cắt slot, giữ phần còn lại |
| PUB/SUB | Máy phát không chờ ai; máy thu bật sau chỉ nhận từ lúc kết nối, giống radio |

## 2. File của bước 3

| File | Để làm gì |
|---|---|
| `07_.../buoc-3_zmq/phat_zmq.m` | Máy phát, cửa sổ MATLAB 1 |
| `07_.../buoc-3_zmq/thu_zmq.m` | Máy thu, cửa sổ MATLAB 2; lưu hình chòm sao |
| `02_mo-phong/truyen-iq/goiIQ.m`, `moGoiIQ.m` | Gói fc32 |
| `02_mo-phong/may-thu/layKhungTuDong.m` | Lấy khung từ dòng |
| `04_kiem-thu/testplan_buoc3.md`, `test_zmq.m` | Testplan và test (viết trước code) |
| Sửa `kenhTruyen.m` | Thêm `k.n0` (thiếu thì như cũ) |
| Sửa `startup.m` | Tự trỏ `pyenv` tới Python 3.11 nếu có |

## 3. Cài đặt (một lần)

MATLAB R2025a cần CPython 3.9–3.12 có `pyzmq`. Đã cài sẵn trên máy Nhật ngày 07/12/2026: Python 3.11.9 ở `%LOCALAPPDATA%\Programs\Python311` (gói CPython chính thức của PSF trên nuget; bộ cài .exe lỗi 0x80070003), `pyzmq` 27.3.0. Máy khác:
```powershell
py -3.11 -m pip install pyzmq
```
rồi trong MATLAB: `pyenv('Version', '<đường dẫn python.exe>')`. Kiểm tra: `py.importlib.import_module('zmq')`.

## 4. Cách chạy

```matlab
% Cửa sổ MATLAB 1 (thư mục Project):
run('07_lo-trinh-5-buoc/buoc-3_zmq/phat_zmq.m')      % chạy mãi, Ctrl+C để dừng
% Cửa sổ MATLAB 2, bật lúc nào cũng được:
run('07_lo-trinh-5-buoc/buoc-3_zmq/thu_zmq.m')       % dừng sau 30 slot
```
Đổi tham số bằng cách đặt biến trước khi `run`, ví dụ `snrdB = 10; cfoHz = -12e3; run(...)`.

Test: `runtests('04_kiem-thu')`. Lúc xong bước 3 có 81 test; từ bước 4d là 126 test.

## 5. Kết quả đúng phải thấy

Cửa sổ thu (chạy thật 07/12/2026, mặc định SNR 20 dB, CFO 9 kHz, máy thu bật trễ 20 s):
```
Đang nghe tcp://127.0.0.1:5555
Slot   1:    0 bit lỗi / 7488
...
Slot  12:    4 bit lỗi / 7488
...
Tổng: 64 gói, 30 slot, BER 3.56e-05
```
- **Bật sau vẫn giải đúng:** máy phát đã ở gói ~6000 khi máy thu kết nối; slot đầu tiên giải được ngay.
- **64 gói cho 30 slot:** 64 × 4096 = 262 144 mẫu ≈ 32 khung (8228 mẫu); 2 khung cuối chưa dùng vì cần đủ cửa sổ.
- **Vài bit lỗi rải rác** là do nhiễu (SNR thật 14 dB sau co g = 0.5), không phải mất khung.

## 6. Điều kiện đạt bước 3

| Yêu cầu | Kết quả |
|---|---|
| Tất cả test qua | Đạt: 81/81 |
| Máy thu giải đúng khung trong dòng liên tục | Đạt: 30/30 slot, test Z4, Z5 |
| Kể cả khi bật máy thu sau máy phát | Đạt: chạy thật, test Z4 |

## 7. Điều cần biết (giới hạn)

1. **Không thời gian thực:** máy phát gửi trung bình 1 triệu mẫu/s (`tocDo`), chậm hơn 7.68 MS/s của hệ thống; MATLAB không kịp xử lý thời gian thực. Bo thật ở bước 4 do GNU Radio đẩy mẫu, MATLAB chỉ tạo file và giải offline.
2. **PUB/SUB có thể rơi gói** khi máy thu chậm (hàng đợi đầy, mặc định 1000 gói). Mất gói làm đứt khung đang dở; `layKhungTuDong` bỏ khung đó và tìm khung sau. Lần chạy thật không rơi gói nào.
3. **Không có đa đường** trong bước 3 (đã kiểm ở 2b). Kênh chỉ AWGN + CFO.
4. **Payload lặp lại** giống nhau mọi khung để đo BER; không có số thứ tự khung.

## 8. Tự thử để hiểu

Cả hai bài chạy offline đúng cách hai chương trình làm (gói 4096 mẫu, SNR 20 dB, 80 gói ≈ 38 slot), không cần mở hai cửa sổ.

**Bài 1 – CFO vượt tầm.** Chạy máy phát với `cfoHz = 16e3`.
> **Đáp án** (đã chạy): 38 slot đều hỏng, BER 0.507 (so với 2.5×10⁻⁵ ở 9 kHz). Schmidl-Cox chỉ đo được |f| < 15 kHz; 16 kHz bị đọc thành −14 kHz, bù sai 30 kHz. Khung vẫn được tìm thấy (đủ 38 slot), chỉ giải sai.

**Bài 2 – Bỏ `k.n0`.** Trong `phat_zmq.m` xoá dòng `k.n0 = n0;`.
> **Đáp án** (đã chạy): 38 slot đều hỏng, BER 0.383. Không có `n0`, mỗi gói CFO bắt đầu lại từ pha 0: pha nhảy ở mỗi ranh giới gói (4096 mẫu), mà một slot (7680 mẫu) chứa 1–2 ranh giới. LS đo pha ở symbol 3, `buPhaCPE` chỉ bám pha trôi đều, không bám được bước nhảy. Đây là lý do thêm `k.n0` (test Z2).
