# B5 – Kiểm nhanh rx.dat của B4 trên Ubuntu (21/12/2026)

## Mục đích

Trước khi chép sang Windows giải bằng MATLAB, kiểm file thu `rx.dat` (B4, biên độ phát 0,1): có khung OFDM không, có bão hoà không, SNR bao nhiêu.

## Lệnh

```bash
cd ~/Documents/ET4240E_TTVT/github/Nguyen-Minh-Nhat && ~/apps/GNU/radioconda/bin/python 03_phan-cung-usrp/kiem_rx.py 2>&1 | tee ~/Documents/ET4240E_TTVT/log/20261221_B5_kiem-rx.log
```

## Kết quả

Log: `B5_kiem-rx.log`

| Mục | Giá trị | Nhận xét |
|---|---|---|
| Số mẫu | 1 000 000 (120 ms) | Đủ |
| RMS | 0,0003 | Nhỏ |
| Đỉnh \|I\|,\|Q\| | 0,073 | Là **một xung lúc bắt đầu** (mẫu thứ 8), không phải tín hiệu; chỉ 1 mẫu > 0,01 |
| Chạm biên ADC | 0,000% | Không bão hoà |
| Số khung tìm thấy | **121** | 120 ms / 0,987 ms mỗi khung ≈ 121,5: **tìm thấy mọi khung** |
| SNR thô (kiem_rx) | −7,5 dB | **Không tin được**, xem dưới |
| Lời khuyên của script | Tín hiệu yếu, tăng mức phát | Đúng hướng |

### Kiểm thêm bằng numpy (Claude chạy, chỉ đọc file)

| Mục | Giá trị |
|---|---|
| RMS từng đoạn 1,2 ms | ~0,00026, đều (đoạn đầu 0,00078 do xung khởi động) |
| **SNR ước lượng từ ô FFT trống** (cách của `doSNR.m`: ô 1–144 có tín hiệu so với ô 154–190 chỉ có nhiễu) | **≈ 6,7 dB** |

### Vì sao SNR thô của kiem_rx sai

`kiem_rx.py` lấy nền nhiễu từ đoạn lặng 10 ms đầu `tx.dat`. Nhưng `phat_thu_mimo.py` bỏ đoạn lặng khi lặp file (`--bo-lang`), nên bản ghi không có đoạn lặng nào; phép tính trừ hai mức gần bằng nhau ra số âm. Số khung và độ bão hoà vẫn đúng. (Đã báo Nhật; chưa sửa.)

## Kết luận

**Chưa đạt về mức tín hiệu.** Khung OFDM được tìm thấy đủ, không bão hoà, nhưng SNR chỉ ~6,7 dB, thấp hơn nhiều mức cần cho QPSK EVM < 15% (~19 dB theo mô phỏng). Nguyên nhân: biên độ phát 0,1 (−20 dB so với tối đa). Đối chiếu B3: sin biên độ 0,3 cao hơn nền ~57 dB trên một ô FFT; OFDM ở 0,1 yếu hơn ~18 dB và trải trên ~1 150 ô, nên SNR ~7–8 dB là khớp.

**Việc tiếp:** chạy lại B4 với `--bien-do 1.0` (+20 dB, dự kiến SNR ~27 dB, đỉnh thu vẫn xa mức bão hoà).
