# Giải thích code bước 2a

Bước 2a chỉ thêm **2 file code**: hàm kênh `kenhTruyen.m` và script `chay_buoc2a.m`. Mọi hàm của bước 1 giữ nguyên; giải thích của chúng ở `buoc-1_mo-phong-thuan/tai-lieu/GIAI-THICH-CODE.md`.

---

## 1. Bức tranh tổng thể

```
bits ─► qamMod ─► taoLuoi ─► ofdmMod ─► tx ─► kenhTruyen(tx, k) ─► rx ─► ofdmDemod ─► layLuoi ─► qamDemod ─► bits
                                              └ MỚI: cộng nhiễu
```

So với bước 1, chỉ một dòng thay đổi:
```matlab
rx = tx;                    % bước 1
rx = kenhTruyen(tx, k);     % bước 2a
```

---

## 2. `02_mo-phong/kenh-truyen/kenhTruyen.m`

**Để làm gì:** giả lập mọi thứ xảy ra với tín hiệu giữa anten phát và anten thu. Ở bước 2a chỉ có nhiễu. Các bước 2b–2f sẽ thêm đa đường, lệch thời gian, lệch tần số... vào **cùng hàm này**.

**Vào / ra:**
- `tx`: vector cột mẫu IQ, ví dụ 7680 × 1 cho 1 slot.
- `k`: struct cấu hình. Mỗi trường là một "công tắc" bật một loại lỗi.
- `rx`: cùng kích thước với `tx`.

### 2.1. Vì sao vào/ra là mẫu IQ

Ở bước 4, hàm này sẽ được thay bằng "gửi `tx` ra bo USRP, thu về `rx`". Bo cũng nhận và trả mẫu IQ. Giữ đúng dạng vào/ra thì máy phát và máy thu **không phải sửa gì** khi chuyển sang bo thật.

### 2.2. Vì sao dùng struct công tắc

```matlab
k = struct('snrdB', 10);    % bước 2a: chỉ bật nhiễu
% bước 2b sẽ thêm, ví dụ: k.daDuong = 'TDL-A';
% bước 2d sẽ thêm, ví dụ: k.cfoHz = 2000;
```
- **Thiếu trường nào thì lỗi đó tắt.** `kenhTruyen(tx, struct())` cho `rx = tx`, đúng như bước 1. Nhờ vậy test bước 1 vẫn chạy qua hàm kênh được (test A3).
- Muốn kiểm từng lỗi riêng thì chỉ bật một trường. Đây là cách tìm xem lỗi nào gây ra vấn đề.

### 2.3. Đọc code

```matlab
rx = tx;
if isfield(k, 'snrdB') && ~isinf(k.snrdB)
    sigma2 = 10^(-k.snrdB/10);
    nhieu = sqrt(sigma2/2) * complex(randn(size(tx)), randn(size(tx)));
    rx = rx + nhieu;
end
```

**Dòng 1** `rx = tx`: bắt đầu từ tín hiệu sạch, rồi cộng lần lượt từng lỗi.

**Dòng 2** điều kiện bật nhiễu:
- `isfield(k, 'snrdB')`: struct có trường `snrdB` không.
- `~isinf(k.snrdB)`: SNR không phải vô cùng. `Inf` nghĩa là "không có nhiễu", tiện cho vòng lặp quét SNR.

**Dòng 3** `sigma2 = 10^(-k.snrdB/10)`: **công suất nhiễu** trên mỗi mẫu.
- SNR tính bằng dB nên phải đổi về tỉ số: SNR (lần) = 10^(SNR_dB/10). Ví dụ 10 dB = 10 lần, 20 dB = 100 lần.
- Tín hiệu có công suất 1 trên mỗi sóng mang con, nên nhiễu phải có công suất 1/SNR = 10^(−SNR_dB/10).
- **Vì sao công suất nhiễu mỗi mẫu thời gian lại bằng công suất nhiễu mỗi ô FFT:** `ofdmMod` nhân `sqrt(Nfft)` và `ofdmDemod` chia `sqrt(Nfft)`. Cặp biến đổi này là *unitary*: nhiễu trắng có công suất σ² mỗi mẫu thì sau FFT vẫn có công suất σ² mỗi ô. Test K5 kiểm điều này. Chi tiết: [NGUON-GOC-THAM-SO.md](NGUON-GOC-THAM-SO.md), mục 2.

**Dòng 4** tạo nhiễu phức:
- `randn(size(tx))`: số ngẫu nhiên phân bố Gauss (chuẩn), trung bình 0, phương sai 1, cùng kích thước `tx`.
- `complex(randn, randn)`: phần thực và phần ảo là **hai dãy Gauss độc lập**. Tổng công suất = 1 + 1 = 2.
- Nhân `sqrt(sigma2/2)`: mỗi phần còn công suất σ²/2, tổng σ². Đây là **nhiễu Gauss phức tròn** (circularly-symmetric), đúng mô hình nhiễu nhiệt ở máy thu. Test K4 kiểm hai phần chia đều.

**Dòng 5** `rx = rx + nhieu`: nhiễu **cộng** vào tín hiệu, nên gọi là AWGN (*Additive* White Gaussian Noise). "White" (trắng) nghĩa là mỗi mẫu độc lập, nên công suất trải đều trên mọi tần số.

---

## 3. `chay_buoc2a.m` – script đo BER theo SNR

### 3.1. Cấu hình quét

```matlab
dsSNR     = 0:2:20;     % 11 mức SNR
loiToiDa  = 300;        % dừng khi đếm đủ 300 bit lỗi
slotToiDa = 200;        % hoặc khi đã chạy 200 slot
```

**Vì sao dừng ở 300 bit lỗi:** BER đo được có sai số thống kê. Với N bit lỗi, sai số tương đối khoảng 1/√N. 300 lỗi cho sai số khoảng 6%, đủ để vẽ đường cong trên thang log. Đếm 300 lỗi thay vì chạy cố định số bit giúp SNR thấp chạy nhanh (lỗi nhiều) và SNR cao chạy đủ lâu.

**Vì sao giới hạn 200 slot:** ở SNR cao, BER có thể nhỏ tới 10⁻¹⁰. Đợi 300 lỗi sẽ mất hàng năm. 200 slot QPSK = 1.6 triệu bit, đủ đo BER tới khoảng 10⁻⁶.

### 3.2. Vòng lặp chính

```matlab
for iM = 1:numel(dsM)                 % QPSK rồi 16QAM
    for iS = 1:numel(dsSNR)           % từng mức SNR
        k = struct('snrdB', dsSNR(iS));
        nLoi = 0; nBit = 0; slot = 0;
        while nLoi < loiToiDa && slot < slotToiDa
            bits = randi([0 1], nBitSlot, 1);
            tx = ofdmMod(taoLuoi(qamMod(bits, p), p), p);       % máy phát bước 1
            rx = kenhTruyen(tx, k);                              % CHỈ đổi ở đây
            bitsRx = qamDemod(layLuoi(ofdmDemod(rx, p), p), p);  % máy thu bước 1
            nLoi = nLoi + sum(bitsRx ~= bits);
            ...
```
Mỗi vòng `while` là 1 slot: tạo bit mới, phát, qua kênh, thu, đếm lỗi, cộng dồn. Bit mới mỗi slot và nhiễu mới mỗi lần gọi `kenhTruyen`, nên mỗi slot là một lần thử độc lập.

### 3.3. BER lý thuyết

```matlab
berLT(iM, iS) = berawgn(dsSNR(iS) - 10*log10(log2(M)), 'qam', M);
```
- `berawgn` là hàm có sẵn của Communications Toolbox: tính BER **chính xác theo công thức** cho M-QAM mã Gray trên kênh AWGN.
- `berawgn` nhận **Eb/N0** (năng lượng mỗi **bit**), còn SNR của ta là **Es/N0** (năng lượng mỗi **điểm**). Một điểm chở log2(M) bit, nên Eb/N0 = Es/N0 − 10·log10(log2 M). QPSK trừ 3 dB, 16QAM trừ 6 dB.

### 3.4. Vẽ hình

- **Hình 1:** `semilogy` vẽ trục BER theo thang log, vì BER trải từ 10⁻¹ đến 10⁻⁶. Lý thuyết vẽ bằng đường, mô phỏng bằng chấm. Điểm BER = 0 bị bỏ (`co = berMP > 0`) vì log(0) = −∞.
- **Hình 2:** `subplot(2, 3, ...)` chia cửa sổ thành 2 hàng (QPSK, 16QAM) × 3 cột (20, 14, 8 dB). Mỗi ô vẽ 1 slot sau khi qua kênh. Trục cố định ±1.6 để so sánh độ loang giữa các ô.
