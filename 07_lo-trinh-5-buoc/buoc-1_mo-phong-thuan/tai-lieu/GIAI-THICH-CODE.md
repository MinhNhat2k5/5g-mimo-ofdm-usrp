# Giải thích code bước 1 – Mô phỏng thuần

Tài liệu này giải thích **từng file code của bước 1**: để làm gì, nhận gì, trả gì, và vì sao viết như vậy.
Cách chạy và cách đọc hình kết quả nằm ở file kia: [HUONG-DAN-CHAY.md](HUONG-DAN-CHAY.md).

Hình trong tài liệu này là **hình minh hoạ khái niệm**, không phải kết quả mô phỏng. Chúng được vẽ bằng script `ve_hinh_minh_hoa.m` và lưu ở `tai-lieu/hinh-minh-hoa/`.

---

## 1. Bức tranh tổng thể

Bước 1 dựng một "điện thoại 5G mini" gồm máy phát và máy thu, nối thẳng với nhau bằng một dòng code `rx = tx`. Chưa có nhiễu, chưa có kênh truyền.

```
MÁY PHÁT                                              MÁY THU
bits ─► qamMod ─► taoLuoi ─► ofdmMod ─► tx ══► rx ─► ofdmDemod ─► layLuoi ─► qamDemod ─► bits
                                            (rx = tx)
```

Mỗi hàm bên máy thu làm **ngược đúng** một hàm bên máy phát:

| Máy phát | Ngược lại ở máy thu | Cặp này làm gì |
|---|---|---|
| `qamMod` | `qamDemod` | bit ⇄ điểm trên chòm sao |
| `taoLuoi` | `layLuoi` | dãy điểm ⇄ lưới tần số × thời gian |
| `ofdmMod` | `ofdmDemod` | lưới ⇄ mẫu tín hiệu IQ theo thời gian |

Vì từng cặp ngược nhau và kênh không làm gì, bit thu được phải **giống hệt** bit phát. Tức là BER = 0.

### Theo dõi một slot dữ liệu đi qua chuỗi (QPSK)

| Sau hàm | Dữ liệu là gì | Kích thước | Giải thích con số |
|---|---|---|---|
| (đầu vào) | bit 0/1 | 8064 × 1 | 288 sóng mang con × 14 symbol × 2 bit |
| `qamMod` | số phức (điểm QPSK) | 4032 × 1 | 8064 bit ÷ 2 bit/điểm |
| `taoLuoi` | ma trận số phức | 288 × 14 | 4032 = 288 × 14 |
| `ofdmMod` | mẫu IQ (số phức theo thời gian) | 7680 × 1 | 14 × 512 + CP (2×40 + 12×36) = 7680 mẫu = 1 ms |
| `ofdmDemod` | ma trận số phức | 288 × 14 | lấy lại đúng lưới |
| `layLuoi` | số phức | 4032 × 1 | |
| `qamDemod` | bit 0/1 | 8064 × 1 | so với đầu vào → BER |

Với 16QAM, mỗi điểm chở 4 bit nên đầu vào là 16128 bit. Các kích thước còn lại giữ nguyên.

**Mẫu IQ là gì?** Bo USRP phát ra sóng từ một dãy số phức gọi là mẫu IQ. Phần thực là I, phần ảo là Q. Hàm `ofdmMod` tạo ra đúng dãy này. Đến bước 4, dãy này được gửi thẳng vào bo.

---

## 2. `startup.m` – nạp đường dẫn

**Để làm gì:** báo cho MATLAB biết các hàm nằm ở những thư mục nào.

**Vì sao cần:** MATLAB chỉ tìm hàm trong thư mục hiện tại và các thư mục có trong "path". Code nằm rải ở `02_mo-phong/may-phat/`, `02_mo-phong/may-thu/`, ... Nếu không nạp path, gõ `qamMod` sẽ báo `Unrecognized function`.

```matlab
root = fileparts(mfilename('fullpath'));          % thư mục chứa startup.m = gốc project
addpath(genpath(fullfile(root, '02_mo-phong')));  % genpath: lấy cả thư mục con
addpath(genpath(fullfile(root, '03_phan-cung-usrp')));
addpath(fullfile(root, '04_kiem-thu'));
```

- `mfilename('fullpath')` trả đường dẫn của chính file đang chạy. Nhờ vậy project để ở ổ nào cũng chạy được.
- MATLAB **tự chạy** `startup.m` nếu bạn mở MATLAB ngay tại thư mục gốc project.
- `07_lo-trinh-5-buoc/` chưa được nạp. Vì thế phải chạy script bước 1 bằng `run(...)`.

---

## 3. `02_mo-phong/tham-so/nrParams.m` – mọi tham số hệ thống

**Để làm gì:** trả về một struct `p` chứa tất cả các con số của hệ thống. Mọi hàm khác chỉ đọc số từ `p`.

**Vì sao gom về một chỗ:** muốn đổi băng thông hay đổi điều chế thì chỉ sửa một file. Nếu mỗi file tự gõ số `512` hay `288`, đổi một chỗ mà quên chỗ khác thì hệ thống sai mà không báo lỗi.

**Cách gọi:**
```matlab
p = nrParams();                  % mặc định, QPSK
p = nrParams('modOrder', 16);    % ghi đè một trường: 16QAM
```

### 3.1. Numerology – khoảng cách sóng mang con

```matlab
p.mu    = 0;
p.scs   = 15e3 * 2^p.mu;     % 15 kHz
p.Nfft  = 512;
p.fs    = p.Nfft * p.scs;    % 7.68 MS/s
```

| Tham số | Giá trị | Ý nghĩa |
|---|---|---|
| `mu` | 0 | "Numerology" trong 5G NR. 5G cho chọn μ = 0, 1, 2, ...; μ càng lớn thì sóng mang con càng thưa |
| `scs` | 15 kHz | Khoảng cách giữa 2 sóng mang con cạnh nhau (subcarrier spacing) = 15 kHz × 2^μ |
| `Nfft` | 512 | Số điểm FFT. Phải lớn hơn số sóng mang con dùng (288) để còn chỗ cho dải bảo vệ |
| `fs` | 7.68 MHz | Tốc độ lấy mẫu = Nfft × scs. Mỗi giây có 7.68 triệu mẫu IQ |

**Vì sao chọn μ = 0:** sample rate thấp (7.68 MS/s), bo N210 qua cổng mạng GigE chạy được ổn định.

### 3.2. Lưới tài nguyên

```matlab
p.nPRB  = 24;
p.nSC   = 12 * p.nPRB;       % 288
p.nSym  = 14;
```

- **PRB** (Physical Resource Block) là đơn vị cấp phát của 5G. 1 PRB gồm 12 sóng mang con. 24 PRB cho ra 288 sóng mang con.
- Băng thông chiếm dụng = 288 × 15 kHz = **4.32 MHz**.
- **1 slot** = 14 symbol OFDM, theo chuẩn NR khi dùng CP thường (normal CP).

### 3.3. Cyclic prefix (CP)

```matlab
heSo     = p.Nfft / 2048;
p.cpLen  = 144 * heSo * ones(1, p.nSym);   % 36 mẫu
p.cpLen([1 8]) = 160 * heSo;               % 40 mẫu
```

- Chuẩn NR định nghĩa CP theo Nfft = 2048: CP dài **160 mẫu** ở symbol đầu mỗi nửa mili giây, các symbol khác **144 mẫu**.
- Ta dùng Nfft = 512, nhỏ hơn 4 lần, nên chia 4 để **giữ đúng thời lượng CP**: 160 → 40 và 144 → 36.
- Với μ = 0, một slot dài 1 ms. Nửa ms đầu bắt đầu ở symbol 1, nửa ms sau bắt đầu ở symbol 8. Vì thế hai symbol này có CP dài.

![Cấu trúc slot](hinh-minh-hoa/h7_cau-truc-slot.png)

*Hình 1: Một slot gồm 14 symbol. Mỗi symbol có phần CP (đỏ) đứng trước 512 mẫu dữ liệu (xanh). Tổng cộng 7680 mẫu = 1 ms. Đây là lý do 1 slot NR với μ = 0 dài đúng 1 ms.*

CP làm gì được giải thích ở mục 6.

### 3.4. Vị trí sóng mang con trong FFT: `scIdx`

```matlab
nua     = p.nSC / 2;                                 % 144
p.scIdx = [p.Nfft-nua+1 : p.Nfft, 2 : nua+1].';      % [369..512, 2..145]
```

Đây là dòng khó hiểu nhất của bước 1. Mảng FFT có 512 ô, mỗi ô ứng với một tần số. **Thứ tự tần số trong mảng FFT không đi từ âm lên dương**:

- Ô 1 là tần số 0, gọi là **DC**.
- Ô 2 đến ô 256 là tần số dương, tăng dần.
- Ô 257 đến ô 512 là tần số âm, nằm ở **cuối mảng**.

Ta muốn 288 sóng mang con nằm quanh tần số 0: 144 ô bên âm và 144 ô bên dương. Vì vậy:
- 144 ô dương là ô 2..145. Bỏ ô 1 là DC.
- 144 ô âm là ô 369..512, tức 144 ô cuối mảng.

![Vị trí sóng mang con](hinh-minh-hoa/h3_vi-tri-song-mang-con.png)

*Hình 2: Mảng FFT 512 ô như MATLAB lưu. Xanh là ô chở dữ liệu, đỏ (vạch mỏng sát bên trái) là ô DC, xám là ô để trống. Dữ liệu nằm ở **hai đầu** mảng.*

![Phổ sau fftshift](hinh-minh-hoa/h4_pho-sau-fftshift.png)

*Hình 3: Cùng mảng đó sau khi đổi về thứ tự tần số quen thuộc, từ âm đến dương (lệnh `fftshift`). Lúc này 288 sóng mang con nằm liền nhau quanh tần số 0, từ −2.16 đến +2.16 MHz. Vạch đỏ ở giữa là DC, được để trống.*

**Vì sao bỏ trống DC?** Trên bo USRP thật, mạch trộn tần bị rò một phần sóng mang vào đúng tần số 0 (gọi là LO leakage). Dữ liệu đặt ở ô DC sẽ bị đè. Bỏ trống ô này ngay từ đầu thì không phải sửa lại khi chạy bo.

**Vì sao để trống 224 ô ở giữa mảng (dải bảo vệ)?** Đó là các tần số xa tâm nhất, sát ±fs/2. Để trống chúng giúp tín hiệu không lấn sang kênh bên cạnh, và bộ lọc trên bo có chỗ để cắt.

**Hàng 1 của lưới tương ứng với ô nào?** Thứ tự trong `scIdx` là phần âm trước, phần dương sau. Vì vậy hàng 1 của lưới là tần số **thấp nhất** (−2.16 MHz) và hàng 288 là tần số cao nhất.

### 3.5. Điều chế và ghi đè

```matlab
p.modOrder = 4;              % 4 = QPSK, 16 = 16QAM
for k = 1:2:numel(varargin)
    ten = varargin{k};
    if ~isfield(p, ten)
        error('nrParams:tenSai', 'Không có tham số "%s".', ten);
    end
    p.(ten) = varargin{k+1};
end
```

- `modOrder` = M là số điểm trên chòm sao. Mỗi điểm chở log2(M) bit.
- Vòng `for` đọc các cặp tên–giá trị, ví dụ `'modOrder', 16`, rồi ghi đè lên giá trị mặc định.
- **Vì sao báo lỗi khi tên sai:** nếu gõ nhầm `'modOder'` mà không báo lỗi, MATLAB sẽ lặng lẽ tạo trường mới và vẫn chạy QPSK. Khi đó bạn tưởng đang chạy 16QAM mà thực ra không phải.

**Lưu ý:** ghi đè `nPRB` sẽ **không** tự tính lại `nSC` và `scIdx`. Muốn đổi băng thông, sửa trực tiếp trong file.

---

## 4. `qamMod.m` và `qamDemod.m` – bit ⇄ điểm chòm sao

**Để làm gì:**
- `qamMod` gom log2(M) bit thành một số phức, gọi là **điểm QAM**.
- `qamDemod` làm ngược lại: số phức → bit.

```matlab
% qamMod
sym = qammod(bits(:), p.modOrder, 'InputType', 'bit', 'UnitAveragePower', true);
% qamDemod
bits = qamdemod(sym(:), p.modOrder, 'OutputType', 'bit', 'UnitAveragePower', true);
```

Hai dòng này dùng hàm có sẵn `qammod`/`qamdemod` của Communications Toolbox, không tự viết lại.

![QPSK](hinh-minh-hoa/h1_chom-sao_qpsk.png)

*Hình 4: Chòm sao QPSK. 4 điểm, mỗi điểm mang một tổ hợp 2 bit.*

**Ví dụ:** 4 bit `[0 0 1 1]` được tách thành 2 cặp `00` và `11`. Cặp `00` thành điểm góc trên-trái, khoảng (−0.71 + 0.71j). Cặp `11` thành điểm góc dưới-phải, khoảng (0.71 − 0.71j). Kết quả là 2 số phức.

![16QAM](hinh-minh-hoa/h2_chom-sao_16qam.png)

*Hình 5: Chòm sao 16QAM. 16 điểm, mỗi điểm chở 4 bit. Hai điểm cạnh nhau chỉ khác nhau **1 bit**. Cách gán bit như vậy gọi là **mã Gray**.*

**Vì sao dùng mã Gray:** khi có nhiễu, máy thu hay nhầm sang điểm **bên cạnh**. Với mã Gray, nhầm sang điểm bên cạnh chỉ làm sai 1 bit thay vì nhiều bit, nên BER thấp hơn.

**Vì sao `'UnitAveragePower', true`:** chuẩn hoá để công suất trung bình của các điểm bằng 1. Sang bước 2, khi cộng nhiễu với SNR = 10 dB, công suất nhiễu sẽ đúng bằng 1/10 công suất tín hiệu. Nếu không chuẩn hoá, 16QAM (điểm xa tâm hơn) và QPSK sẽ có công suất khác nhau, so sánh BER giữa hai loại sẽ sai.

**`qamDemod` quyết định thế nào:** với mỗi số phức nhận được, chọn điểm chòm sao **gần nhất** rồi trả lại bit của điểm đó. Cách này gọi là **quyết định cứng** (hard decision).

**Lưu ý so với chuẩn:** cách gán bit của MATLAB khác bảng điều chế trong chuẩn 3GPP TS 38.211. Ví dụ theo chuẩn, `00` nằm ở góc trên-phải. Điều này **không ảnh hưởng BER** vì cả hai đều là mã Gray. Nhưng nếu sau này cần thu tín hiệu từ thiết bị 5G thật thì phải đổi lại bảng gán bit.

---

## 5. `taoLuoi.m` và `layLuoi.m` – dãy điểm ⇄ lưới tài nguyên

**Để làm gì:** 5G không phát dữ liệu thành một dãy, mà xếp lên **lưới tài nguyên** (resource grid):
- trục dọc là tần số, gồm 288 sóng mang con;
- trục ngang là thời gian, gồm 14 symbol.

Mỗi ô trong lưới chứa một điểm QAM.

```matlab
% taoLuoi
canCo = p.nSC * p.nSym;                       % 4032 ô
if numel(sym) ~= canCo
    error('taoLuoi:soKyHieu', 'Cần %d ký hiệu, nhận %d.', canCo, numel(sym));
end
grid = reshape(sym, p.nSC, p.nSym);
% layLuoi
sym = grid(:);
```

![Lưới tài nguyên](hinh-minh-hoa/h5_luoi-tai-nguyen.png)

*Hình 6: Lưới 288 × 14. Màu cho biết thứ tự điền: ký hiệu 1 đến 288 vào cột 1 (symbol 1), ký hiệu 289 đến 576 vào cột 2, và cứ thế tiếp. Cả cột cùng màu vì `reshape` của MATLAB điền **theo cột**.*

- `reshape` chỉ xếp lại, không đổi giá trị. `grid(:)` duỗi ma trận về một cột theo đúng thứ tự cũ. Vì thế hai hàm ngược nhau chính xác.
- **Vì sao báo lỗi khi sai số lượng:** nếu thiếu ký hiệu, `reshape` cũng báo lỗi, nhưng thông báo khó hiểu. Thông báo riêng ghi rõ "cần 4032, nhận 10".
- `layLuoi` nhận tham số `p` dù hiện chưa dùng. Lý do: bước 2 sẽ thêm ô pilot DMRS vào lưới. Khi đó `layLuoi` phải bỏ các ô pilot, và cần `p` để biết chúng nằm ở đâu. Giữ sẵn tham số thì sau này không phải sửa chỗ gọi hàm.

---

## 6. `ofdmMod.m` – lưới → mẫu IQ

**Để làm gì:** biến mỗi cột của lưới (288 giá trị trên 288 tần số) thành 512 mẫu theo thời gian, rồi thêm CP. Làm như vậy cho 14 cột và nối lại.

```matlab
x = zeros(p.nSym*p.Nfft + sum(p.cpLen), 1);       % 7680 mẫu, cấp phát trước
dau = 0;
for l = 1:p.nSym
    X = zeros(p.Nfft, 1);                          % (1)
    X(p.scIdx) = grid(:, l);
    s = ifft(X) * sqrt(p.Nfft);                    % (2)
    cp = p.cpLen(l);                               % (3)
    x(dau+1 : dau+cp+p.Nfft) = [s(end-cp+1:end); s];
    dau = dau + cp + p.Nfft;
end
```

**(1) Đặt dữ liệu vào mảng FFT.** Tạo mảng 512 ô toàn 0, rồi đặt 288 giá trị của cột `l` vào đúng các ô `scIdx` (xem mục 3.4). Các ô còn lại giữ bằng 0: đó là DC và dải bảo vệ.

**(2) IFFT: từ tần số sang thời gian.** Đây là bản chất của OFDM. IFFT cộng 288 sóng sin, mỗi sóng ở một tần số và mang một giá trị QAM làm biên độ và pha. Kết quả là 512 mẫu theo thời gian.
- **Vì sao nhân `sqrt(Nfft)`:** `ifft` của MATLAB tự chia cho Nfft, làm tín hiệu nhỏ đi. Nhân `sqrt(512)` để năng lượng trong miền thời gian **bằng đúng** năng lượng trong miền tần số (định lý Parseval). Máy thu chia lại `sqrt(512)` nên hai bên khử nhau.

**(3) Thêm CP.** Chép `cp` mẫu **cuối** của symbol rồi dán lên **đầu** symbol.

![Cyclic prefix](hinh-minh-hoa/h6_cyclic-prefix.png)

*Hình 7: Symbol đầu tiên theo thời gian. 40 mẫu đỏ ở đầu là CP, giống hệt 40 mẫu đỏ ở cuối. Đường nét đứt đánh dấu chỗ hết CP và bắt đầu 512 mẫu dữ liệu.*

**Vì sao cần CP:** trong thực tế sóng dội vào tường rồi đến máy thu muộn hơn sóng đi thẳng. Phần đến muộn của symbol trước sẽ đè lên đầu symbol sau, gọi là nhiễu liên ký hiệu (ISI). CP là vùng đệm hứng phần bị đè. Máy thu vứt CP đi nên dữ liệu không bị ảnh hưởng, miễn là tiếng vọng ngắn hơn CP: 36 mẫu ≈ 4.7 µs.

Ở bước 1 chưa có tiếng vọng, nên CP chưa có tác dụng gì. Nó trở nên quan trọng ở bước 2 khi thêm kênh đa đường.

**Vì sao cấp phát `x = zeros(...)` trước vòng lặp:** để MATLAB không phải nới mảng sau mỗi vòng, chạy nhanh hơn.

---

## 7. `ofdmDemod.m` – mẫu IQ → lưới

**Để làm gì:** ngược với `ofdmMod`. Với mỗi symbol: bỏ CP, FFT, rồi lấy 288 ô dữ liệu.

```matlab
dau = 0;
for l = 1:p.nSym
    dau = dau + p.cpLen(l);                 % bỏ CP: nhảy qua cp mẫu
    s = rx(dau+1 : dau+p.Nfft);             % lấy 512 mẫu dữ liệu
    X = fft(s) / sqrt(p.Nfft);              % về miền tần số, khử hệ số sqrt
    grid(:, l) = X(p.scIdx);                % chỉ lấy 288 ô chở dữ liệu
    dau = dau + p.Nfft;
end
```

- `dau` là con trỏ chỉ vị trí đang đọc trong dãy mẫu. Mỗi symbol, con trỏ nhảy qua CP, đọc 512 mẫu, rồi nhảy tiếp.
- **Giả thiết quan trọng:** `rx` bắt đầu **đúng** ở mẫu đầu tiên của slot. Ở bước 1 điều này đúng vì `rx = tx`. Trên bo thật, máy thu không biết slot bắt đầu ở đâu. Bước 2 sẽ thêm khối **đồng bộ** để tìm điểm bắt đầu.

---

## 8. `chay_buoc1.m` – script chạy cả chuỗi

**Để làm gì:** nối 6 hàm thành một hệ thống, chạy cho QPSK và 16QAM, in BER và lưu hình.

**Đoạn 1 – chuẩn bị**
```matlab
goc = fileparts(fileparts(fileparts(mfilename('fullpath'))));
run(fullfile(goc, 'startup.m'));
rng(1);
```
- `fileparts` 3 lần để lùi từ file script lên thư mục gốc project: `buoc-1_.../` → `07_.../` → gốc.
- `rng(1)` cố định bộ sinh số ngẫu nhiên. Mỗi lần chạy ra đúng cùng một dãy bit, nên kết quả lặp lại được và dễ so sánh.

**Đoạn 2 – vòng lặp cho QPSK rồi 16QAM**
```matlab
nBit = p.nSC * p.nSym * log2(M);   % vừa đủ 1 slot
bits = randi([0 1], nBit, 1);      % bit ngẫu nhiên 0/1
```
Phần còn lại gọi lần lượt 6 hàm theo sơ đồ ở mục 1. Dòng `rx = tx;` chính là "kênh truyền". Đây là **dòng duy nhất** thay đổi ở các bước sau.

**Đoạn 3 – đếm lỗi và vẽ**
```matlab
nLoi = sum(bitsRx ~= bits);        % so từng bit, đếm số bit khác nhau
```
BER = `nLoi / nBit`. Sau đó vẽ chòm sao và phổ, lưu vào `06_ket-qua/hinh/`. Các hình này được giải thích trong [HUONG-DAN-CHAY.md](HUONG-DAN-CHAY.md), phần 5.

---

## 9. `ve_hinh_minh_hoa.m` – vẽ hình cho tài liệu này

Script này vẽ 7 hình minh hoạ ở trên, dùng đúng các hàm của bước 1. Nhờ vậy hình luôn khớp với code. Nếu sửa tham số trong `nrParams.m`, chạy lại script này để cập nhật hình:
```matlab
run('07_lo-trinh-5-buoc/buoc-1_mo-phong-thuan/ve_hinh_minh_hoa.m')
```

---

## 10. Từ điển thuật ngữ bước 1

| Thuật ngữ | Nghĩa |
|---|---|
| **BER** (Bit Error Rate) | Tỉ lệ bit sai = số bit sai / tổng số bit |
| **Chòm sao** (constellation) | Tập các điểm QAM vẽ trên mặt phẳng I–Q |
| **CP** (Cyclic Prefix) | Đoạn cuối symbol chép lên đầu, làm vùng đệm chống tiếng vọng |
| **DC** | Tần số 0, ô 1 của mảng FFT; để trống vì bo bị rò sóng mang ở đây |
| **Dải bảo vệ** (guard band) | Các ô FFT để trống ở rìa băng, tránh lấn kênh bên cạnh |
| **FFT / IFFT** | Biến đổi thời gian → tần số và ngược lại |
| **fftshift** | Đổi thứ tự mảng FFT thành tần số âm → 0 → dương |
| **I / Q** | Phần thực / phần ảo của mẫu tín hiệu |
| **ISI** | Nhiễu liên ký hiệu: phần cuối của symbol trước đè lên symbol sau |
| **Lưới tài nguyên** (resource grid) | Ma trận tần số × thời gian chứa các điểm QAM |
| **Mã Gray** | Cách gán bit sao cho hai điểm cạnh nhau chỉ khác 1 bit |
| **Mẫu IQ** | Một số phức của tín hiệu tại một thời điểm; bo USRP phát/thu dãy mẫu này |
| **Numerology μ** | Tham số 5G NR chọn khoảng cách sóng mang con = 15 kHz × 2^μ |
| **OFDM** | Chia băng thành nhiều sóng mang con trực giao, phát song song |
| **PRB** | Khối tài nguyên 5G = 12 sóng mang con |
| **QAM / QPSK** | Điều chế biên độ–pha; QPSK = 4 điểm (2 bit), 16QAM = 16 điểm (4 bit) |
| **Sample rate** `fs` | Số mẫu IQ mỗi giây; ở đây 7.68 MS/s |
| **Slot** | 14 symbol OFDM; với μ = 0 dài 1 ms |
| **Sóng mang con** (subcarrier) | Một "làn" tần số hẹp trong OFDM, cách nhau 15 kHz |
| **Symbol OFDM** | 512 mẫu sinh từ một cột lưới qua IFFT, cộng CP |
