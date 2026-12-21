# HANDOFF – Giải file thu SISO qua anten trên Windows (MATLAB)

> **Đã xong 21/12/2026** (B6: EVM 9,7%, BER 2,96·10⁻⁴; B7: mọi bit lỗi do vạch nhiễu 41,65 MHz). Test MATLAB 156/156: `log/20261221_test-matlab-sau-don-main/`. Việc tiếp theo: [HANDOFF-UBUNTU-144M2.md](HANDOFF-UBUNTU-144M2.md).

Viết 21/12/2026 trên máy Ubuntu, cho session Claude trên **Windows (có MATLAB R2025a)**. **Đọc hết file này trước khi làm gì.**
Bối cảnh chung và kế hoạch MIMO: [HANDOFF-MIMO.md](HANDOFF-MIMO.md), [KE-HOACH-MIMO-2BO.md](KE-HOACH-MIMO-2BO.md). Nhật ký đo: [`log/`](../../log/README.md).

## 1. Tóm tắt

Ngày 21/12/2026 trên Ubuntu, Nhật đã **phát khung OFDM 5G NR (SISO, QPSK) qua anten ở 144 MHz trên một bo N210** và ghi được file thu `rx.dat`. Trên Ubuntu chỉ kiểm được: **bắt đủ 121/121 khung**, không bão hoà, không mất mẫu, SNR đo nhanh ≥ 13,4 dB (cận dưới). **Chưa có BER/EVM**: Ubuntu không có MATLAB.

**Việc của session Windows:** chạy `thu_file.m` trên `rx.dat` để có **BER, EVM từng slot và hình chòm sao** (bước B6 của buổi đo), ghi kết quả vào thư mục log của buổi.

## 2. Quy tắc làm việc (bắt buộc)

1. **Không commit, push, tạo nhánh, merge** khi Nhật chưa đồng ý rõ cho đúng lần đó. Commit message **không** có dòng ghi công Claude hay Co-Authored-By.
2. **Hỏi trước khi làm.** Giải thích → đưa lệnh → Nhật chạy và dán kết quả (hoặc Nhật cho phép Claude tự chạy) → tóm tắt → hỏi rồi mới làm bước tiếp.
3. Báo lỗi trước khi sửa (bằng chứng, các cách, đề xuất). Test trước code. Tiếng Việt. Chỉ ghi số đo thật, nói rõ số nào là mô phỏng.
4. Viết chat **ngắn, chậm, rõ ràng**: Nhật cần theo kịp từng bước.
5. **Ghi bằng chứng:** mỗi lệnh có `.log` + ghi chú `.md` trong thư mục buổi (quy ước ở `log/README.md`); báo rõ bước nào cần chụp ảnh cho báo cáo LaTeX/PowerPoint.

## 3. Thiết lập lúc đo (đã xong, không đổi)

| Mục | Giá trị |
|---|---|
| Bo | N210 r4 serial 320AFE1 (bo 1), card **Basic TX + Basic RX** (không tầng RF, không gain) |
| Anten | 2 × VERT400, RF1 phát, RF2 thu, cùng mặt bo, cách ~10 cm (trong vùng gần: λ ≈ 2,08 m) |
| Tần số | Phát 144 MHz; thu đặt 44 MHz (lấy mẫu dưới, không đảo phổ) |
| Tốc độ mẫu | 100e6/12 ≈ 8,333 MS/s; mẫu `tx.dat` giữ nguyên, không resample |
| Script | `03_phan-cung-usrp/phat_thu_mimo.py --addr 192.168.10.2 --tx tx.dat --rx rx.dat --bien-do 1.0` |
| File phát | `05_du-lieu/iq-tho/tx.dat` + `tx_ref.mat` (trên git, commit `2c7abc2`): QPSK, 24 PRB, preamble ZC, 20 khung |
| File thu | `rx.dat`: 1 000 000 mẫu fc32 (8 000 000 byte, 120 ms), lần biên độ **1,0** (lần 0,1 đã bị ghi đè) |

Chi tiết từng bước: `log/20261221_siso-ofdm-1bo-anten-144MHz/` (README, TONG-KET, B1a…B5b).

## 4. Lấy file

1. `git pull` trên nhánh **`main`** (đã gộp đủ code của Nhật, Thành, Hưng và dọn dẹp ngày 21/12/2026).
2. `rx.dat` **có trên git** (ngoại lệ, chỉ bản này) ở `log/20261221_siso-ofdm-1bo-anten-144MHz/du-lieu/rx.dat`. Chép sang `Project/05_du-lieu/iq-tho/rx.dat` (nơi `thu_file.m` đọc). Kiểm kích thước đúng **8 000 000 byte**.
3. `tx_ref.mat` dùng bản trên git (cùng bộ với `tx.dat` đã phát). Không chạy lại `ghi_tx_file.m` trước khi giải: tạo lại sẽ ghi đè `tx_ref.mat`.

## 5. Việc cần làm (B6)

Trong MATLAB, ở thư mục `Project`:

```matlab
run('07_lo-trinh-5-buoc/buoc-4_usrp-cap/thu_file.m')
```

`thu_file.m` in: số mẫu, tỉ lệ chạm biên ADC, RMS, số đoạn bị bỏ, **bit lỗi + EVM từng slot**, tổng BER và EVM trung bình; lưu hình `06_ket-qua/hinh/buoc4_chom-sao-bo.png`.

| Mục | Đạt khi |
|---|---|
| Số slot giải được | Gần 120 (bản ghi 120 ms, mỗi khung ~0,987 ms) |
| EVM trung bình | **< 15%** |
| BER | Ghi số thật; với SNR ≥ 13 dB, QPSK kỳ vọng rất thấp |

Ghi kết quả:
- Output Command Window → `log/20261221_siso-ofdm-1bo-anten-144MHz/B6_thu-file-matlab.log` (dùng `diary` trong MATLAB, hoặc chép tay).
- Hình chòm sao → chép vào `log/20261221_siso-ofdm-1bo-anten-144MHz/anh/B6_chom-sao-qpsk.png` (**ảnh kết quả chính cho báo cáo**).
- Viết `B6_thu-file-matlab.md` (mục đích, lệnh, bảng kết quả, kết luận); cập nhật bảng trong `README.md` của buổi và mục 3, 4 của `TONG-KET.md` (+ `TONG-KET.html`).

Gợi ý ghi log bằng `diary`:

```matlab
diary('log/20261221_siso-ofdm-1bo-anten-144MHz/B6_thu-file-matlab.log'); diary on
run('07_lo-trinh-5-buoc/buoc-4_usrp-cap/thu_file.m')
diary off
```

## 6. Nếu kết quả không như mong đợi

| Hiện tượng | Có thể do | Hướng xử lý (báo Nhật trước khi sửa) |
|---|---|---|
| "Không tìm được khung nào" | Sai file, file thiếu byte | Kiểm 8 000 000 byte, đúng thư mục |
| EVM > 15% dù không bão hoà | Kênh vùng gần, nhiễu ngoài ở 41,65 MHz (mép dưới băng), lỗi pha | Xem chòm sao (xoay? nhoè?), EVM theo slot; đo thêm ở biên độ khác |
| Cảnh báo ADC bão hoà | Không kỳ vọng (Ubuntu đo 0%) | Báo lại |
| Chòm sao xoay đều | Bù CFO/CPE | Một bo nên CFO ≈ 0; kiểm `buPhaCPE` |

## 7. Việc khác nên làm trên Windows

- Chạy lại toàn bộ test MATLAB sau đợt dọn main 21/12/2026 (đã xoá `test_pipeline_5g_toolbox.m` và chuỗi 5G Toolbox cũ): `startup; runtests('04_kiem-thu')`. Chưa ai chạy sau khi dọn.
- Nếu Hưng đã chạy `ghi_tx_mimo.m` bản mới (H1, +3 dB): đưa `tx0.dat`, `tx1.dat`, `mimo_ref.mat` mới lên git (hỏi Nhật).

## 8. Vấn đề còn mở (không chặn B6)

| Vấn đề | Trạng thái |
|---|---|
| `kiem_rx.py`: "SNR thô" sai khi bản ghi không có đoạn lặng (`phat_thu_mimo.py` bỏ đoạn lặng) | Đã báo, chưa sửa |
| Chỉ có 1 laptop, 1 cổng mạng: chưa làm được SISO hai bo có khoảng cách | Cần USB-LAN Gigabit hoặc switch (+ đổi IP bo 2 thành 192.168.10.3) |
| MIMO 2x2 đồng thời | Cần cáp MIMO (lab chưa có) |
| Bo 2 (serial 320AFD4): đã probe, giống bo 1; chưa thử RF | `log/20261221_kiem-tra-bo2/` |
| Ảnh chụp thật bo + anten cho báo cáo | Chưa có |
