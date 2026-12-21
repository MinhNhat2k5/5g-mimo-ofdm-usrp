# Tổng kết buổi thí nghiệm 21/12/2026 – SISO-OFDM 5G NR qua anten 144 MHz, một bo N210

Người chạy: Nhật (Ubuntu, GNU Radio 3.10.12, UHD 4.8.0). Chi tiết từng bước: các file `B*.md` trong thư mục này; bảng tổng: `README.md`.

## 1. Mục tiêu buổi

Chứng minh một bo USRP N210 (card Basic TX/Basic RX) **phát và thu được khung OFDM theo 5G NR qua anten không dây** ở 144 MHz, làm nền cho SISO hai bo và MIMO 2x2 sau này.

## 2. Thiết lập

| Mục | Giá trị |
|---|---|
| Phần cứng | 1 laptop Ubuntu, 1 cáp Ethernet, bo N210 r4 (serial 320AFE1, IP 192.168.10.2), card Basic TX + Basic RX |
| Anten | 2 × VERT400 (băng 144 MHz), RF1 = phát, RF2 = thu, cùng mặt bo, cách ~10 cm, dựng đứng |
| Tần số | Phát 144 MHz; thu đặt 44 MHz (ADC 100 MS/s gập 144 MHz về 44 MHz, không đảo phổ) |
| Tốc độ mẫu | 100e6/12 ≈ 8,333 MS/s (đo đúng 8 333 333,33 S/s) |
| Subdev | `A:A` cho cả phát và thu (xác nhận ở B3) |
| Tín hiệu OFDM | `tx.dat`: preamble Zadoff-Chu 548 mẫu + slot 14 symbol, FFT 512, 24 PRB (288 sóng mang con), DMRS, QPSK, 20 khung |
| Công cụ | GRC (flowgraph `pho_nen_44mhz.grc`, `sin_144mhz.grc`), `phat_thu_mimo.py` (chế độ một bo), `kiem_rx.py`, numpy |

## 3. Các bước và kết quả

| Bước | Việc | Kết quả chính | Đạt? |
|---|---|---|---|
| B0 (10/12) | Kết nối, probe bo 1 | N210 r4, FW 12.4/FPGA 11.1; card Basic TX/RX | ✅ |
| B1a | Tăng buffer UDP | rmem 50 MB, wmem 2,5 MB; hết cảnh báo buffer | ✅ |
| B1b | Ping bo 1 | 3/3 gói, trễ TB 1,28 ms | ✅ |
| B1c | Gắn anten | Đã gắn; **chưa có ảnh chụp thật** | ⏳ ảnh |
| B2 | Phổ nền 44 MHz (chưa phát) | Nền ~−120 dB; 2 vạch yếu ~−95 dB ở 40,4 và 41,65 MHz; 1 overflow trong 47,6 s | ✅ |
| B3 | Sin 100 kHz ở 144 MHz qua anten | Vạch ở 44,1 MHz, ~−63 dB, **cao hơn nền ~57 dB**; phổ không đảo | ✅ |
| B3b | Tháo anten thu khi đang phát | Vạch giảm **≥ 50 dB** (mất vào nền); 2 vạch lạ cũng mất | ✅ chứng minh truyền qua không khí |
| B4 | Phát OFDM, biên độ 0,1 | 1 000 000 mẫu, không mất mẫu | ✅ |
| B5 | kiem_rx cho B4 | 121/121 khung, không bão hoà, **SNR ~6,7 dB (quá yếu)** | ⚠️ |
| B4b | Phát OFDM, biên độ 1,0 | 1 000 000 mẫu, không mất mẫu | ✅ |
| B5b | kiem_rx + numpy cho B4b | 121/121 khung, không bão hoà, RMS +18 dB, **SNR ≥ 13,4 dB** (cận dưới) | ✅ chuyển giải mã |
| B6 | `thu_file.m` trên Windows | 119 slot, **EVM TB 9,7%** (8,0–14,7%), **BER 2,96·10⁻⁴** (264 bit lỗi), SNR suy từ EVM ≈ 20 dB | ✅ |
| B7 | Bit lỗi theo sóng mang con | **Cả 264 bit lỗi ở 1/288 sóng mang con** (41,656 MHz) = vạch nhiễu ngoài 41,65 MHz của B2; bỏ ô đó thì BER = 0 | ✅ tìm ra nguyên nhân |
| B8 | Vẽ bộ hình báo cáo | 6 hình: EVM theo slot, phổ, tương quan preamble, chòm sao trước/sau cân bằng, đáp ứng kênh, chòm sao 119 slot | ✅ |

## 4. Kết luận đến hiện tại

1. Card Basic TX/RX **phát được 144 MHz** và **thu được bằng lấy mẫu dưới** ở 44 MHz.
2. Tín hiệu **đi qua anten và không khí** (B3b: tháo anten thu thì mất ≥ 50 dB).
3. Khung OFDM 5G NR được **phát và bắt được đủ 121/121 khung** trong 120 ms qua anten.
4. Biên độ phát 0,1 là quá yếu cho đường truyền qua anten; cần biên độ 1,0.
5. Giải mã trên Windows (B6): **EVM trung bình 9,7% < 15%, BER 2,96·10⁻⁴** trên 119 slot. SISO-OFDM qua anten chạy đầu cuối. B7: toàn bộ bit lỗi nằm ở sóng mang con thấp nhất, trùng vạch nhiễu ngoài 41,65 MHz; phần còn lại của băng không lỗi bit nào.

## 5. Vấn đề phát hiện

| Vấn đề | Ảnh hưởng | Trạng thái |
|---|---|---|
| `kiem_rx.py` tính "SNR thô" từ đoạn lặng, nhưng `phat_thu_mimo.py` bỏ đoạn lặng khi lặp | Số SNR thô âm, vô nghĩa (số khung, bão hoà vẫn đúng) | Đã báo, **chưa sửa** |
| SNR đo kiểu ô FFT trống không đồng bộ symbol | Tín hiệu rò sang ô "nhiễu", chỉ cho cận dưới (13,4 dB) | Dùng số của `thu_file.m` |
| Hai anten cách ~10 cm trên cùng bo | Không đổi được khoảng cách; kênh rất mạnh, gần như không đa đường | Cần thêm cổng mạng (USB-LAN) để làm hai bo |
| Hai vạch nhiễu ngoài ~−95 dB (40,4 và 41,65 MHz) | Vạch 41,65 MHz rơi đúng sóng mang con thấp nhất: gây **toàn bộ** bit lỗi của B6 (B7) | Đã xác định; chưa chọn cách xử lý |

## 6. Bằng chứng cho báo cáo

| Loại | File |
|---|---|
| Log chữ (đưa vào LaTeX bằng `lstlisting`) | `B1a…B8_*.log` |
| Ảnh flowgraph | `anh/B2_flowgraph-pho-nen.png`, `anh/B3_flowgraph-sin-144MHz.png` |
| Ảnh phổ | `anh/B2_pho-nen-44MHz.png`, `anh/B3_pho-sin-144MHz.png`, `anh/B3b_pho-thao-anten-RF2.png` |
| Ảnh kết quả | `anh/B6_chom-sao-qpsk.png`, `anh/B7_loi-theo-song-mang.png`, `anh/B8_*.png` (6 hình, xem `B8_ve-hinh-bao-cao.md`) |
| **Còn thiếu** | Ảnh chụp thật bo + anten (B1c) |
| File dữ liệu | `github/Nguyen-Minh-Nhat/05_du-lieu/iq-tho/rx.dat` (lần biên độ 1,0; không lên git) |

## 7. Việc tiếp theo

1. ~~B6: chạy `thu_file.m` trên Windows~~ (xong: EVM 9,7%, BER 2,96·10⁻⁴).
2. Chụp ảnh thật thiết lập (B1c).
3. Mua USB-LAN Gigabit + 1 cáp mạng để làm SISO hai bo có khoảng cách và MIMO 2x2 ảo.
4. Hỏi lab về cáp MIMO (cho MIMO 2x2 đồng thời).
5. Sửa phần SNR của `kiem_rx.py` (khi Nhật đồng ý).
