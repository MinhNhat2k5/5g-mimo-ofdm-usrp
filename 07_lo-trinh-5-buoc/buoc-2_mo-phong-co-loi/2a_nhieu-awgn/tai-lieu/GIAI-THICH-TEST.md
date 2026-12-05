# Giải thích 8 test mới của bước 2a

Yêu cầu gốc: `04_kiem-thu/testplan_buoc2a.md`. Cách đọc một file test MATLAB và các lệnh `verify...`: xem `buoc-1_mo-phong-thuan/tai-lieu/GIAI-THICH-TEST.md`, phần 1.

Chạy `runtests('04_kiem-thu')` chạy **cả 24 test**: 16 test bước 1 và 8 test mới. 16 test cũ vẫn phải qua, để chắc bước 2a không phá bước 1.

| Mã | Test | Kiểm tra |
|---|---|---|
| K1 | `test_kenh/testCongTacTat` | Không bật nhiễu thì `rx = tx` |
| K2 | `test_kenh/testKichThuoc` | `rx` cùng kích thước `tx` |
| K3 | `test_kenh/testPhuongSaiNhieu` | Công suất nhiễu = 10^(−SNR/10) |
| K4 | `test_kenh/testNhieuPhucTron` | Nhiễu chia đều hai phần thực/ảo, trung bình 0 |
| K5 | `test_kenh/testSNRSongMangCon` | SNR đo sau FFT trên ô dữ liệu = SNR đặt |
| A1 | `test_chuoi_buoc2a/testQPSK` | BER QPSK ở 6 dB khớp lý thuyết |
| A2 | `test_chuoi_buoc2a/testQAM16` | BER 16QAM ở 14 dB khớp lý thuyết |
| A3 | `test_chuoi_buoc2a/testKhongNhieu` | Qua `kenhTruyen` không nhiễu thì BER = 0 |

---

## `test_kenh.m` – kiểm hàm kênh

Hàm phụ `tinHieuMau(p)` tạo 1 slot OFDM ngẫu nhiên, dùng chung cho các test. Tên không có chữ `test` nên không bị tính là test.

### K1 – `testCongTacTat`
```matlab
verifyEqual(tc, kenhTruyen(tx, struct()), tx);                % không có trường snrdB
verifyEqual(tc, kenhTruyen(tx, struct('snrdB', Inf)), tx);    % snrdB = Inf
```
- **Ý nghĩa:** khi không bật lỗi nào, kênh phải là kênh lý tưởng, giống `rx = tx` của bước 1.
- **Vì sao kiểm cả hai cách tắt:** thiếu trường và `Inf` là hai cách tắt khác nhau trong code (`isfield` và `isinf`). Mỗi cách cần một câu kiểm tra.
- **So sánh chính xác, không dung sai:** tắt nhiễu thì không được có bất kỳ thay đổi nào, kể cả 1e-16.

### K2 – `testKichThuoc`
```matlab
verifySize(tc, kenhTruyen(tx, struct('snrdB', 10)), size(tx));
```
Vào và ra phải cùng kích thước, để sau này thay được bằng bo USRP và để `ofdmDemod` đọc đúng 7680 mẫu.

### K3 – `testPhuongSaiNhieu`
```matlab
tx = repmat(tinHieuMau(p), 20, 1);           % 20 slot = 153 600 mẫu
for snr = [0 10 20]
    n = kenhTruyen(tx, struct('snrdB', snr)) - tx;     % tách riêng phần nhiễu
    verifyEqual(tc, mean(abs(n).^2), 10^(-snr/10), 'RelTol', 0.05);
end
```
- **Cách đo:** `rx − tx` chỉ còn lại nhiễu. `mean(abs(n).^2)` là công suất nhiễu trung bình.
- **Yêu cầu:** bằng 10^(−SNR/10), tức 1, 0.1, 0.01 ở 0, 10, 20 dB.
- **Vì sao 20 slot và dung sai 5%:** với 153 600 mẫu, sai số thống kê của công suất đo được khoảng 0.3%. Dung sai 5% đủ rộng để không fail oan, nhưng hẹp hơn nhiều so với lỗi định nghĩa SNR (sai 44%, xem bài tự thử 1).
- **Vì sao 3 mức SNR:** để bắt lỗi đổi dB sai, ví dụ viết `10^(-snr/20)`. Lỗi đó vẫn cho đúng ở 0 dB nhưng sai ở 10 và 20 dB.

### K4 – `testNhieuPhucTron`
```matlab
n = kenhTruyen(tx, struct('snrdB', 0)) - tx;       % sigma^2 = 1
verifyEqual(tc, mean(real(n).^2), 0.5, 'RelTol', 0.05);
verifyEqual(tc, mean(imag(n).^2), 0.5, 'RelTol', 0.05);
verifyLessThan(tc, abs(mean(n)), 0.02);
```
- **Hai câu đầu:** phần thực và phần ảo mỗi phần mang đúng một nửa công suất. Bắt lỗi chỉ cộng nhiễu thực (`randn` không có phần ảo); khi đó công suất tổng có thể đúng nhưng nhiễu dồn hết vào trục I.
- **Câu cuối:** trung bình nhiễu ≈ 0. Bắt lỗi nhiễu bị lệch (ví dụ dùng `rand` phân bố đều 0..1 thay vì `randn`).

### K5 – `testSNRSongMangCon`
```matlab
gTx = ofdmDemod(tx, p);                              % lưới gốc
for lan = 1:20
    gRx = ofdmDemod(kenhTruyen(tx, struct('snrdB', 10)), p);
    loi = [loi; gRx(:) - gTx(:)];                    % nhiễu trên từng ô dữ liệu
end
snrDo = 10*log10(mean(abs(gTx(:)).^2) / mean(abs(loi).^2));
verifyEqual(tc, snrDo, 10, 'AbsTol', 0.3);
```
- **Đây là test quan trọng nhất của 2a.** K3 đo nhiễu trên mẫu thời gian; K5 đo SNR **đúng chỗ máy thu nhìn thấy**: trên 288 ô dữ liệu sau FFT.
- **Cách đo:** giải OFDM cả tín hiệu sạch và tín hiệu có nhiễu, lấy hiệu trên từng ô. SNR = công suất tín hiệu / công suất hiệu.
- **Yêu cầu:** SNR đo được bằng SNR đặt, lệch ≤ 0.3 dB.
- **Bắt được lỗi gì:** nếu FFT không unitary, hoặc nhiễu được chuẩn hoá theo toàn băng 7.68 MHz thay vì theo sóng mang con, SNR đo lệch khoảng 2.5 dB. K5 fail ngay.

---

## `test_chuoi_buoc2a.m` – kiểm BER toàn chuỗi

Hai hàm phụ:
- `berMoPhong(M, snr, nSlot)`: chạy toàn chuỗi qua `kenhTruyen`, trả BER đo được.
- `berLyThuyet(M, snr)`: gọi `berawgn` với Eb/N0 = SNR − 10·log10(log2 M).

### A1 – `testQPSK`
```matlab
rng(11);
ber = berMoPhong(4, 6, 30);          % 30 slot ≈ 240 000 bit, ~5 500 bit lỗi
tiLe = ber / berLyThuyet(4, 6);
verifyGreaterThan(tc, tiLe, 0.85);
verifyLessThan(tc, tiLe, 1.15);
```
- **Ý nghĩa:** BER mô phỏng chia BER lý thuyết phải nằm trong 0.85–1.15.
- **Vì sao 6 dB:** BER lý thuyết 2.3×10⁻², đủ lớn để đếm được hàng nghìn lỗi trong vài giây.
- **Vì sao dung sai ±15%:** với ~5 500 lỗi, sai số thống kê khoảng 1.4%. Dung sai ±15% vẫn hẹp so với lỗi 1 dB, vốn làm BER lệch khoảng 50% ở vùng này.
- **`rng(11)`:** cố định số ngẫu nhiên, để test cho cùng kết quả mỗi lần chạy, không lúc qua lúc fail.

### A2 – `testQAM16`
Giống A1, với 16QAM ở 14 dB (BER lý thuyết 9.4×10⁻³), 60 slot ≈ 970 000 bit, dung sai ±20%.

### A3 – `testKhongNhieu`
```matlab
verifyEqual(tc, berMoPhong(M, Inf, 2), 0);
```
Đi qua `kenhTruyen` với SNR = Inf phải cho BER = 0, đúng như bước 1. Bảo đảm việc thêm hàm kênh không phá kết quả bước 1.

---

## Thí nghiệm cài lỗi

Giống bước 1, mình cố tình cài 6 lỗi vào **bản sao** của `kenhTruyen.m`, mỗi lần một lỗi, rồi chạy lại 24 test. Kết quả chạy thật trên MATLAB R2025a ngày 05/12/2026. Code thật không bị sửa.

| # | Lỗi cài vào | Test fail |
|---|---|---|
| 1 | Chuẩn hoá nhiễu theo toàn băng: `sigma2 = 288/512*10^(-snr/10)` | K3, K4, K5, A1, A2 |
| 2 | Đổi dB sai: `10^(-snr/20)` thay vì `/10` | K3, K5, A1, A2 |
| 3 | Chỉ cộng nhiễu thực: `sqrt(2)*randn(...)` | **chỉ K4** |
| 4 | Nhiễu phân bố đều (`rand`) thay vì Gauss (`randn`) | K3, K4, K5, A1, A2 |
| 5 | Quên chia 2: `sqrt(sigma2)` thay vì `sqrt(sigma2/2)` | K3, K4, K5, A1, A2 |
| 6 | Bỏ kiểm tra `~isinf(k.snrdB)` | **không test nào fail** |

### Rút ra gì

- **Lỗi 1, 2, 4, 5** làm sai công suất nhiễu, nên nhiều test cùng bắt, kể cả test BER toàn chuỗi.
- **Lỗi 3** (nhiễu chỉ có phần thực) **lọt qua mọi test BER**: sau FFT, nhiễu thực trên từng mẫu bị trộn thành nhiễu phức trên từng ô, nên BER vẫn đúng. Chỉ K4 bắt được. Nếu không có K4, lỗi này sẽ không lộ ở bước 2a nhưng sai về mô hình vật lý: nhiễu nhiệt ở máy thu thật luôn có cả hai thành phần I và Q.
- **Lỗi 6 không phải lỗi thật.** Khi `snrdB = Inf` thì `sigma2 = 10^(-Inf) = 0`, nhiễu bằng 0, nên `rx` vẫn đúng bằng `tx`. Đoạn kiểm tra `~isinf` chỉ để không phải tạo dãy số ngẫu nhiên vô ích. Thí nghiệm này cho thấy không phải mọi thay đổi code đều là lỗi; test đúng là **không** fail ở đây.
