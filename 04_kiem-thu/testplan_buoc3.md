# Testplan bước 3 – "Bo ảo" qua ZeroMQ

## Yêu cầu (Nhật chốt ngày 07/12/2026)

- **Hai chương trình MATLAB riêng trên Windows:** `phat_zmq.m` gửi dòng mẫu IQ, `thu_zmq.m` nhận, qua ZeroMQ (`py.zmq`, Python 3.11 + pyzmq). Kiểu socket **PUB/SUB**: máy phát phát liên tục dù không ai nghe; máy thu bật sau chỉ nhận từ lúc bật (giống radio, giống khối ZMQ PUB Sink của GNU Radio).
- **Định dạng gói:** mỗi gói là các mẫu phức dạng **fc32**: float32 I, Q xen kẽ, little-endian (đúng `gr_complex` của GNU Radio, dùng lại ở bước 4). Mặc định 4096 mẫu/gói.
  - `b = goiIQ(x)`: vector phức → `uint8` (8 byte/mẫu). `x = moGoiIQ(b)`: ngược lại, trả cột `double` phức.
- **Dòng phát:** khung SISO của 2e (`chuanHoaPhat(taoKhung(...))`, QPSK) lặp lại liên tục, nối sát nhau, **cùng một payload** (sinh từ seed cố định) để máy thu tự tính BER.
- **Kênh ở máy phát, trước khi gửi:** AWGN + CFO. CFO phải **liên tục pha** giữa các gói: thêm trường `k.n0` vào `kenhTruyen` = chỉ số mẫu đầu của đoạn trong dòng (mặc định 0, như cũ). Không có đa đường ở bước 3 (đã kiểm ở 2b; TDL liên tục qua gói để sau).
- **Lấy khung từ dòng:** `[slot, conLai] = layKhungTuDong(buf, p)`, buf là các mẫu đã nhận, nối liền.
  - Khi buf chưa đủ 2 khung (2·8228 mẫu): `slot = []`, `conLai = buf` (chờ thêm).
  - Đủ: `dongBoCFO` trên cửa sổ đầu buf dài 1 khung + 547 mẫu (chứa trọn đúng một preamble), bù CFO. Nếu slot đầy đủ nằm trong buf: trả slot 7680 mẫu (đã bù CFO), `conLai` = phần sau slot. Nếu slot bị thiếu ở cuối: `slot = []`, `conLai` = buf từ đầu preamble của khung đó.
- **Máy thu:** mỗi slot → `ofdmDemod` → LS → ZF → `buPhaCPE` → bit; so với payload đã biết.
- **Đạt khi:** máy thu giải đúng khung trong dòng mẫu liên tục, kể cả khi bật máy thu sau máy phát.

## Bảng test

| ID | File | Kiểm tra | Căn cứ |
|---|---|---|---|
| Z1 | `test_zmq.m` | `moGoiIQ(goiIQ(x)) = x` (sai số float32 < 1e-6); `goiIQ` cho 8·N byte, thứ tự [I₁ Q₁ I₂ Q₂ ...] float32 little-endian (so với `typecast`) | Định dạng gr_complex |
| Z2 | | `kenhTruyen` CFO liên tục: CFO(x) = [CFO(x(1:a), n0 = 0); CFO(x(a+1:end), n0 = a)] (sai số < 1e-12); thiếu `n0` như cũ | Pha liên tục giữa gói |
| Z3 | | `layKhungTuDong`: buf < 2 khung → slot rỗng, conLai = buf | Chờ đủ mẫu |
| Z4 | | Dòng 6 khung liên tục, CFO ±14 kHz, không nhiễu, cắt bỏ một số mẫu đầu ngẫu nhiên (bật máy thu sau), đưa vào theo gói 4096 mẫu: lấy được ≥ 4 slot, mọi slot BER = 0 | Bật thu sau, giải đúng |
| Z5 | | Như Z4, AWGN 12 dB (SNR thật 6 dB sau g = 0.5, đủ lỗi để so), 20 khung: BER trung bình ≤ 2 × BER cùng SNR không CFO, vị trí khung biết trước | Lấy khung từ dòng không làm hỏng |
| Z6 | | ZMQ thật trong một tiến trình: PUB và SUB qua `tcp://127.0.0.1`, gửi 20 gói sau khi SUB đã kết nối: nhận đủ 20 gói, byte giống hệt | Môi trường + đường truyền |
| — | mọi test cũ | 75 test của bước 1–2f vẫn qua | Không phá bước trước |

## Thay đổi

- 07/12/2026: Z4 fail (3 slot từ 6 khung): cửa sổ 2 khung chứa hai preamble giống hệt, `dongBoCFO` chọn cái sau, bỏ qua một khung. Đổi yêu cầu: tìm trong cửa sổ 1 khung + 547 mẫu. Test giữ nguyên.
- 07/12/2026: Z6 lỗi môi trường (MATLAB không nhớ `pyenv` giữa các lần chạy `-batch`). `startup.m` tự trỏ `pyenv` tới `%LOCALAPPDATA%\Programs\Python311` nếu có. Test giữ nguyên.
