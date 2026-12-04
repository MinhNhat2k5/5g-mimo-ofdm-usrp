# Bước 4 – USRP N210, loopback cáp

`TX/RX` → attenuator 30 dB → `RX2`. **Không nối thẳng khi chưa có suy hao: có thể hỏng đầu thu.**
Thứ tự: `findsdru` → phát sine → phát 1 khung OFDM, lưu IQ vào `05_du-lieu/iq-tho/` → giải offline.
Đạt khi chòm sao QPSK rõ, EVM < 15%.
