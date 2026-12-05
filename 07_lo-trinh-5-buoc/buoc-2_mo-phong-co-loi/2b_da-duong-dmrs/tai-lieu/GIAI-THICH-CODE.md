# Giải thích code bước 2b

Các hàm của bước 1 và 2a giữ nguyên ý nghĩa; xem tài liệu của bước đó. File này giải thích 6 file mới và 3 chỗ sửa.

---

## 1. Bức tranh tổng thể

```
bits ─► qamMod ─► chenDMRS ─► ofdmMod ─► tx ─► kenhTruyen ─► rx ─► ofdmDemod ─► Y ─┬─► uocLuongKenh ─► H ─┐
                  (thay taoLuoi)                (thêm k.tdl)        (đọc sớm 8 mẫu)  │                      ▼
                                                                                   └──────────────► canBang ─► qamDemod ─► bits
                                                                                                   (thay layLuoi)
```

So với 2a:
| 2a | 2b | Vì sao |
|---|---|---|
| `taoLuoi(sym, p)` | `chenDMRS(sym, p)` | Phải chừa chỗ và đặt DMRS |
| `layLuoi(Y, p)` | `canBang(Y, H, p, 'ZF')` | Phải bù kênh trước khi lấy dữ liệu |
| (không có) | `H = uocLuongKenh(Y, p)` | Máy thu phải tự đo kênh |
| `p = nrParams(...)` | `p = themDMRS(nrParams(...), 1)` | Thêm thông tin DMRS vào tham số |
| `k.snrdB` | `k.snrdB` + `k.tdl` + `k.fs` | Bật đa đường |

Số ô dữ liệu giảm từ 4032 xuống **3744** (= 288 × 13), vì cả symbol 3 dành cho DMRS.

---

## 2. `tham-so/themDMRS.m` – thông tin DMRS chuẩn NR

**Để làm gì:** tính sẵn **ô nào là DMRS, giá trị DMRS là gì, ô nào chở dữ liệu**, rồi gắn vào `p` để các hàm khác dùng.

```matlab
car = nrCarrierConfig('NSizeGrid', p.nPRB, 'SubcarrierSpacing', p.scs/1e3);
pd = nrPDSCHConfig('NumLayers', nLop, 'PRBSet', 0:p.nPRB-1, 'SymbolAllocation', [0 p.nSym], 'MappingType', 'A');
pd.DMRS.DMRSConfigurationType  = 1;
pd.DMRS.DMRSTypeAPosition      = 2;
pd.DMRS.DMRSAdditionalPosition = 0;
pd.DMRS.DMRSLength             = 1;
pd.DMRS.NumCDMGroupsWithoutData = 2;
p.idxDMRS = double(nrPDSCHDMRSIndices(car, pd));
p.symDMRS = nrPDSCHDMRS(car, pd);
p.idxData = double(nrPDSCHIndices(car, pd));
```

- **Vì sao dùng 5G Toolbox thay vì tự viết:** DMRS trong chuẩn gồm vị trí (TS 38.211 mục 7.4.1.1.2) và chuỗi giá trị sinh từ chuỗi Gold có khởi tạo theo số cell, số slot, số symbol (mục 7.4.1.1.1). Tự viết dễ sai một chỉ số mà không phát hiện được. Hàm của MathWorks đã được kiểm tra với chuẩn.
- **`nrCarrierConfig`**: mô tả lưới: 24 PRB, 15 kHz. Lưới của 5G Toolbox xếp hàng 1 là tần số thấp nhất, **giống hệt** lưới của ta (`scIdx` ở bước 1), nên chỉ số dùng trực tiếp được.
- **`nrPDSCHConfig`**: mô tả kênh dữ liệu đường xuống (PDSCH) chiếm cả 24 PRB, cả 14 symbol.
- **Các dòng `pd.DMRS...`** chọn cấu hình DMRS; ý nghĩa từng dòng ở [NGUON-GOC-THAM-SO.md](NGUON-GOC-THAM-SO.md), mục 3.
- **Ba lệnh cuối** trả về:
  - `idxDMRS`: 144 chỉ số tuyến tính vào lưới 288 × 14, cho các ô DMRS.
  - `symDMRS`: 144 giá trị QPSK của DMRS.
  - `idxData`: 3744 chỉ số các ô dữ liệu.
  - `double(...)`: hàm trả kiểu `uint32`; đổi sang `double` để tính toán bình thường.

**Dòng `p.luiFFT = 8`** cũng nằm trong `themDMRS`; giải thích ở mục 6.

---

## 3. `may-phat/chenDMRS.m` và `may-thu/layDuLieu.m`

```matlab
% chenDMRS
grid = zeros(p.nSC, p.nSym, p.nLop);
grid(p.idxData) = x;
grid(p.idxDMRS) = p.symDMRS;
% layDuLieu
x = grid(p.idxData);
```
- Lưới bắt đầu toàn 0. Đặt dữ liệu vào 3744 ô, DMRS vào 144 ô. Còn lại 144 ô ở symbol 3 (sóng mang con lẻ khi đếm từ 0) **để trống**, theo chuẩn.
- `grid(chỉSố) = ...` gán bằng chỉ số tuyến tính: MATLAB coi ma trận như một cột dài, chỉ số đếm theo cột. Vì vậy một lệnh gán là đủ, không cần vòng lặp.
- Cũng có kiểm tra số ký hiệu đầu vào, giống `taoLuoi`.

---

## 4. `may-thu/uocLuongKenh.m` – đo kênh từ DMRS

```matlab
[k, ~] = ind2sub([p.nSC p.nSym], p.idxDMRS(:,1));                 % (0)
hLS = Y(p.idxDMRS(:,1)) ./ p.symDMRS(:,1);                         % (1)
hTatCa = interp1(k, hLS, (1:p.nSC).', 'linear', 'extrap');         % (2)
H = repmat(hTatCa, 1, p.nSym);                                     % (3)
```

**(0)** `ind2sub` đổi chỉ số tuyến tính thành (hàng, cột). Ta chỉ cần hàng, tức sóng mang con nào có DMRS: 1, 3, 5, ..., 287.

**(1) Ước lượng LS** (Least Squares, bình phương tối thiểu): ở ô DMRS, máy thu nhận `Y = H · X + nhiễu`, với X đã biết. Chia ra: `Ĥ = Y / X = H + nhiễu/X`. Đây là ước lượng đơn giản nhất: không cần biết gì về kênh hay nhiễu. Nhược điểm: nhiễu đi thẳng vào ước lượng.

**(2) Nội suy tuyến tính theo tần số:** DMRS chỉ có ở sóng mang con lẻ (đếm từ 1). Ô chẵn lấy trung bình hai ô DMRS hai bên. Ô 288 (ngoài cùng) không có ô bên phải nên **ngoại suy** theo đường thẳng (`'extrap'`).

**(3) Giữ nguyên theo thời gian:** chỉ có 1 symbol DMRS, và kênh tĩnh trong slot (Doppler = 0), nên mọi symbol dùng chung một đáp ứng. `repmat(..., 1, 14)` nhân bản cột thành 14 cột.

---

## 5. `may-thu/canBang.m` – bù kênh

```matlab
case 'ZF'
    xHat = Y(p.idxData) ./ H(p.idxData);
    xHat(~isfinite(xHat)) = 0;
```
- **ZF (Zero Forcing):** chia cho H để "ép" ảnh hưởng của kênh về 0. Ở SISO, ZF chỉ là phép chia từng ô.
- **Nhược điểm:** ở ô fade sâu (H rất nhỏ), chia cho H cũng khuếch đại nhiễu rất lớn. Đây là lý do BER đa đường kém AWGN nhiều. MMSE (bước 2f) giảm được vấn đề này.
- **Dòng thứ hai:** nếu H = 0 (ví dụ đồng bộ hỏng, cắt nhầm đoạn toàn 0) thì 0/0 = NaN và `qamdemod` báo lỗi. Đặt các ô đó bằng 0 để chương trình chạy tiếp; bit ở đó coi như hỏng.
- `switch kieu` để sau thêm `'MMSE'` mà không đổi chỗ gọi.

---

## 6. Lùi cửa sổ FFT 8 mẫu (`p.luiFFT`, `ofdmDemod.m`)

```matlab
% ofdmDemod
lui = 0; if isfield(p, 'luiFFT'), lui = p.luiFFT; end
s = rx(dau+1-lui : dau+p.Nfft-lui);
```

**Vấn đề phát hiện khi chạy test:** không nhiễu, dùng cả **H thật** mà 16QAM vẫn sai vài bit.

**Nguyên nhân:** mô hình kênh TDL được lấy mẫu bằng bộ lọc nội suy dạng sinc. Sau khi bù trễ bộ lọc, đáp ứng xung có vài tap **trước** thời điểm 0 (n = −7 .. −1, rất nhỏ). Các tap này kéo một chút của symbol **sau** vào cửa sổ FFT của symbol hiện tại, phá tính "tuần hoàn" mà CP tạo ra. Bình thường phần rò này nhỏ không đáng kể, nhưng ở ô kênh fade sâu (|H| ≈ 0.006), phép chia ZF khuếch đại nó thành lỗi.

**Cách sửa (chuẩn trong máy thu OFDM thật):** đọc cửa sổ FFT **sớm 8 mẫu**, nằm trong CP. Khi đó mọi tap, từ −7 đến khoảng +15, đều rơi vào CP 36 mẫu, nên không còn rò.

**Tác dụng phụ:** đọc sớm d mẫu làm mỗi sóng mang con k quay pha thêm 2π·k·d/512, tức một độ dốc pha tuyến tính. Ước lượng kênh từ DMRS đo luôn độ dốc này như một phần của H, nên tự bù. Thấy rõ ở hình 2, phần pha.

**Không phá bước 1:** `nrParams` đặt `luiFFT = 0`; chỉ `themDMRS` (từ bước 2b) mới đặt 8. Bước 1 không có ước lượng kênh nên không được lùi.

---

## 7. `kenhTruyen.m` – thêm đa đường

```matlab
if isfield(k, 'tdl')
    [rx, tt] = quaKenhTDL(rx, k);
end
```
Hàm con `quaKenhTDL`:

```matlab
persistent ch khoaCu
...
ch = nrTDLChannel('DelayProfile', k.tdl.loai, 'DelaySpread', k.tdl.traiTre, ...
    'MaximumDopplerShift', 0, 'SampleRate', k.fs, ...
    'NumTransmitAntennas', nTx, 'NumReceiveAntennas', nRx, ...
    'NormalizeChannelOutputs', false, 'RandomStream', 'Global stream');
reset(ch);
d = info(ch).ChannelFilterDelay;
[y, g] = ch([tx; zeros(d, nTx)]);
rx = y(d+1:end, :);
```

- **`nrTDLChannel`**: mô hình kênh đa đường TDL (Tapped Delay Line) theo 3GPP TR 38.901, có sẵn trong 5G Toolbox. Ta không tự viết bảng các tia và cách sinh pha-đinh Rayleigh.
- **`persistent`**: biến giữ giá trị giữa các lần gọi hàm. Tạo đối tượng kênh **một lần**, các lần sau chỉ `reset`. Nhanh hơn nhiều: 50 slot mất 0.36 giây. `khoa` ghi lại cấu hình; đổi cấu hình thì tạo đối tượng mới.
- **`reset(ch)`** với `'Global stream'`: rút mẫu kênh mới từ bộ sinh số ngẫu nhiên chung của MATLAB. Mỗi slot một kênh độc lập, và `rng(...)` ở đầu script/test làm kết quả lặp lại được.
- **Bù trễ bộ lọc:** bộ lọc kênh làm tín hiệu trễ `d = 7` mẫu. Thêm 7 mẫu 0 ở cuối rồi bỏ 7 mẫu đầu, để đa đường không tự thêm trễ. Lệch thời gian được mô phỏng riêng ở bước 2c.
- **`NormalizeChannelOutputs = false`**: không để hàm tự chia công suất theo số anten; ta tự quản lý công suất phát ở bước 2f.

**Đầu ra thứ hai `tt`:**
```matlab
f = getPathFilters(ch);                          % bộ lọc nội suy của từng tia
gTia = reshape(g(1,:,:,:), size(g,2), nTx*nRx);  % độ lợi từng tia
tt.cir = reshape(f * gTia, size(f,1), nTx, nRx); % đáp ứng xung = tổng các tia
tt.n0 = -d;
```
Đáp ứng xung thật của kênh: mỗi tia đóng góp (độ lợi) × (bộ lọc nội suy của tia đó). `tt.n0 = -d` ghi lại tap đầu ứng với thời điểm −7. Chỉ mô phỏng mới có `tt`; dùng cho `dapUngTanSo`.

---

## 8. `kenh-truyen/dapUngTanSo.m` – kênh thật để so sánh

```matlab
n = (0:size(tt.cir,1)-1).' + tt.n0 + p.luiFFT;
E = exp(-1j*2*pi*(p.scIdx-1) * n.' / p.Nfft);
H = repmat(E * tt.cir(:,1,1), 1, p.nSym);
```
- Đáp ứng tần số H(k) = Σₙ h(n)·e^(−j2πkn/512): biến đổi Fourier của đáp ứng xung, tính tại đúng 288 ô FFT ta dùng (`scIdx`).
- `+ p.luiFFT`: đọc cửa sổ sớm 8 mẫu tương đương kênh trễ thêm 8 mẫu, phải tính vào để H thật khớp với cái máy thu thấy.
- **Dùng để làm gì:** chạy cùng một tín hiệu với "biết kênh hoàn hảo" và với ước lượng LS. Chênh lệch BER giữa hai cách là cái giá của việc phải ước lượng kênh.

---

## 9. `chay_buoc2b.m`

**Vòng lặp chính**, giống 2a nhưng thêm DMRS, ước lượng kênh, cân bằng:
```matlab
tx = ofdmMod(chenDMRS(qamMod(bits, p), p), p);
[rx, tt] = kenhTruyen(tx, k);
Y = ofdmDemod(rx, p);
if strcmp(dsUL{iU}, 'biet'), H = dapUngTanSo(tt, p); else, H = uocLuongKenh(Y, p); end
bitsRx = qamDemod(canBang(Y, H, p, 'ZF'), p);
```

**Điều kiện dừng khác 2a:**
```matlab
while (nLoi < loiToiDa || slot < slotToiThieu) && slot < slotToiDa
```
Chạy đến khi đủ 200 bit lỗi **và** ít nhất 500 slot. Vì sao cần số slot tối thiểu: với kênh pha-đinh, lỗi dồn thành cụm trong vài slot có kênh xấu. Lần chạy đầu (chỉ dừng theo số lỗi) cho đường BER nhấp nhô vô lý, vì có điểm chỉ chạy 1–2 slot. Kênh 100 ns chỉ có khoảng 2 dải tần độc lập mỗi slot, nên cần hàng trăm slot để trung bình đủ nhiều mẫu kênh.

**Hình 1** vẽ thêm 2 đường lý thuyết: `berawgn` (để thấy đa đường tốn bao nhiêu) và `berfading(..., 1)`, BER trên kênh Rayleigh với 1 nhánh phân tập. Mỗi sóng mang con của kênh TDL-C (không có tia nhìn thẳng) là một kênh Rayleigh.

**Hình 2–4** dùng một slot 16QAM ở 20 dB để minh hoạ ước lượng kênh, chòm sao trước và sau cân bằng, và lưới DMRS.
