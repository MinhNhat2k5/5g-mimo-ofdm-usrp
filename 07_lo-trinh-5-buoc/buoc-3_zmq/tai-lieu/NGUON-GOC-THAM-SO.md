# Nguồn gốc tham số bước 3

| Tham số | Giá trị | Nguồn |
|---|---|---|
| Thư viện truyền | ZeroMQ (`py.zmq`, pyzmq 27.3.0, libzmq 4.3.5) | Kế hoạch đề tài (`ke-hoach-cua-nhat.md`, bước 3); GNU Radio có sẵn khối ZMQ |
| Kiểu socket | PUB/SUB | Nhật chốt 07/12/2026: giống radio (máy thu bật sau chỉ nhận từ lúc bật), giống khối ZMQ PUB Sink của GNU Radio |
| Python | CPython 3.11.9 | MATLAB R2025a hỗ trợ 3.9–3.12; bản MSYS2 có sẵn trên máy không được MATLAB nhận |
| Cổng | 5555 (chương trình), 5599 (test Z6) | Cổng thường dùng cho ZMQ trong ví dụ GNU Radio; test dùng cổng khác để không đụng nhau |
| Định dạng mẫu | fc32: float32 I, Q xen kẽ, little-endian | Kiểu `gr_complex` của GNU Radio; dùng lại cho file IQ ở bước 4 |
| Kích thước gói | 4096 mẫu (32 KB) | Chọn: nhỏ hơn một slot (7680) để mỗi slot trải qua 1–2 ranh giới gói (kiểm được tính liên tục), đủ lớn để ít gói |
| Tốc độ gửi | 1 triệu mẫu/s | Chọn: MATLAB không xử lý kịp 7.68 MS/s thời gian thực; 1 MS/s máy thu theo kịp, không rơi gói (chạy thật) |
| Kênh | AWGN + CFO, SNR 20 dB, CFO 9 kHz | Nhật chốt kênh ở máy phát; CFO trong tầm ±14 kHz của 2d; không đa đường (khó liên tục qua gói, đã kiểm ở 2b) |
| Payload | Cố định, `rng(1)`, QPSK | Để máy thu tính BER mà không cần số thứ tự khung |
| Cửa sổ đồng bộ | nKhung + 547 = 8775 mẫu | Ngắn nhất mà vẫn luôn chứa trọn một preamble 548 mẫu; dài hơn có thể chứa hai (test Z4) |
| Đợi buf | 2·nKhung = 16 456 mẫu | Preamble muộn nhất bắt đầu ở mẫu nKhung, slot của nó hết ở 2·nKhung − 1 |
| Số slot máy thu | 30 | Đủ thấy BER ổn định ở 20 dB trong vài giây |
| Timeout thu | 10 s | Máy phát tắt thì máy thu tự dừng |

## Ngưỡng test

| Test | Ngưỡng | Vì sao |
|---|---|---|
| Z1 | 10⁻⁶ × biên độ | Sai số làm tròn float32 (~6·10⁻⁸ tương đối) |
| Z2 | 10⁻¹² | Hai cách tính cùng công thức, chỉ khác làm tròn double |
| Z4 | ≥ 4 slot từ 6 khung, BER = 0 | Mất tối đa 1 khung đầu (cắt dở) và 1 khung cuối (thiếu cửa sổ) |
| Z5 | ≤ 2 × BER tham chiếu | Đồng bộ + CFO dư làm kém nhẹ, như ngưỡng 1.5 lần của 2d cộng thêm phần lấy khung từ dòng |
