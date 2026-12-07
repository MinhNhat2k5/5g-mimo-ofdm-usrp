# Bước 3 – ZMQ (bo ảo)

**Xong 07/12/2026, chờ duyệt.** Hai cửa sổ MATLAB trên Windows: `phat_zmq.m` phát dòng khung liên tục (kênh AWGN + CFO ở máy phát) qua ZeroMQ PUB, `thu_zmq.m` nhận qua SUB, tự tìm và giải khung. Chạy thật: máy thu bật sau máy phát, 30/30 slot, BER 3.6×10⁻⁵ ở SNR 20 dB, CFO 9 kHz. 81/81 test qua.

Cần: Python 3.11 + `pyzmq` (đã cài ở `%LOCALAPPDATA%\Programs\Python311`, `startup.m` tự trỏ `pyenv`).

Đọc trước: [tai-lieu/HUONG-DAN-CHAY.md](tai-lieu/HUONG-DAN-CHAY.md). Tài liệu khác: `GIAI-THICH-CODE`, `GIAI-THICH-HINH`, `GIAI-THICH-TEST`, `NGUON-GOC-THAM-SO` trong `tai-lieu/`.

Gói fc32 (`goiIQ`, `moGoiIQ`) đúng kiểu `gr_complex` của GNU Radio: bước 4–5 (Ubuntu + GNU Radio) dùng lại để ghi/đọc file IQ.
