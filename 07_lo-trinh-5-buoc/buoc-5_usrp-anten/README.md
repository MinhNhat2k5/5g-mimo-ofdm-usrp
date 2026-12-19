# Bước 5 – Hai bo N210 qua anten, 144 MHz

**Trạng thái (12/12/2026): chưa làm.** Cần xong bước 4 trước.

1. Sóng sin qua anten: vạch cao hơn nền ≥ 20 dB.
2. SISO từng bo: EVM < 15%.
3. Đo kênh 2x2, rồi **MIMO 2x2 thật**: EVM < 15% ở cả hai luồng.
4. Đo vài khoảng cách và cách đặt anten, đối chiếu mô phỏng ở cùng SNR và `cond(H)`.

Bốn anten VERT400, hai cặp cách nhau khoảng 1 m. Lệnh chạy: [hướng dẫn bước 4](../buoc-4_usrp-cap/tai-lieu/HUONG-DAN-CHAY.md), mục 6.4 đến 9.
Dự phòng nếu hai bo không chạy đồng thời được: MIMO ảo (phát lần lượt rồi cộng), phải ghi rõ trong báo cáo.

Hình lưu vào `06_ket-qua/hinh/`.
