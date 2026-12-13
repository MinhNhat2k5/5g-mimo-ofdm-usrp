# Giải thích code bước 2f – MIMO 2x2

Đọc theo thứ tự tín hiệu đi: máy phát → kênh → máy thu. Chỉ giải thích phần mới hoặc sửa so với 2e.

---

## 1. Lớp, cổng, anten

- **Lớp (layer):** một luồng ký hiệu QAM độc lập. 2f có 2 lớp.
- **Cổng DMRS (port):** mỗi lớp có một chuỗi DMRS riêng để máy thu đo kênh của lớp đó. Lớp 1 ↔ cổng 1000, lớp 2 ↔ cổng 1001.
- **Anten:** không tiền mã hoá, lớp i ra thẳng anten i.

Mọi mảng nhiều anten trong code theo quy ước: **chiều cuối là anten / lớp**. Lưới phát `[nSC x nSym x nLop]`, mẫu IQ `[nMau x nAnten]`, kênh ước lượng `[nSC x nSym x nRx x nLop]`.

## 2. Máy phát

### 2.1. `themDMRS(p, 2)` (không sửa, đã có từ 2b)
Gọi 5G Toolbox với `NumLayers = 2`. Kết quả:
- `p.idxDMRS` 144 x 2: cột 2 = cột 1 + 288·14, tức **cùng ô** trên lưới của lớp 2.
- `p.symDMRS(:,2) = p.symDMRS(:,1) .* [+1; −1; +1; −1; ...]`: mã OCC tần số của cổng 1001 (TS 38.211 bảng 7.4.1.1.2-1).
- `p.idxData` 3744 x 2: lớp 1 rồi lớp 2.

### 2.2. `chenDMRS` (không sửa)
`grid(p.idxData) = x` với x có 2·3744 ký hiệu: 3744 đầu vào lưới lớp 1, 3744 sau vào lưới lớp 2, vì `idxData(:)` xếp cột 1 trước.

### 2.3. `ofdmMod` (sửa)
```matlab
if size(grid, 3) > 1
    for i = 1:size(grid, 3), x(:, i) = ofdmMod(grid(:, :, i), p); end
    return
end
```
Mỗi anten là một máy phát OFDM riêng, nên gọi lại chính hàm cho từng lớp. Lưới 2D đi thẳng xuống phần cũ.

### 2.4. `taoKhung` (mới)
```matlab
if p.preambleMoiAnten                                  % bước 4b, hai bo thật
    dauKhung = repmat(pre, 1, nLop) / sqrt(nLop);
else                                                   % mặc định, bước 2f
    dauKhung = [pre, zeros(numel(pre), nLop-1)];
end
tx = [dauKhung;
      ofdmMod(grid, p) / sqrt(nLop)];
```
- **Chia √nLop:** mỗi anten công suất 1/2, tổng bằng SISO. So BER SISO – MIMO là so cùng tổng công suất phát.
- **Preamble chỉ ở anten 1** (mặc định, `p.preambleMoiAnten = false`; mọi kết quả 2f dùng cách này): `dongBoCFO` không phải sửa. Xem bài tự thử 2: phát cả hai anten thực ra còn tốt hơn.
- **Preamble ở mọi anten** (`p.preambleMoiAnten = true`, thêm 12/12/2026): dùng cho hai bo thật, vì anten thu 2 có thể ở xa anten phát 1. Xem [tài liệu bước 4](../../../buoc-4_usrp-cap/tai-lieu/GIAI-THICH-CODE.md).
- nLop = 1: `zeros(548, 0)` là mảng rỗng, kết quả đúng bằng `[pre; ofdmMod]` như 2c–2e.

Sau đó `chuanHoaPhat` nhân cả khung với g = 0.5 như 2e.

## 3. Kênh (không sửa)

`kenhTruyen` đã viết cho nhiều cột từ 2b–2e: DAC cắt từng phần tử, `quaKenhTDL` lấy `nTx = size(tx, 2)` và `nRx = nTx`, trễ/CFO/nhiễu áp cho mọi cột. Không bật TDL thì `rx = tx`: anten phát i nối thẳng anten thu i (kênh đơn vị, dùng ở test E2).

## 4. Máy thu

### 4.1. Đồng bộ (không sửa)
`dongBoCFO` và `dongBo` đã cộng năng lượng tương quan các anten thu (`sum(..., 2)`). Preamble chỉ từ anten phát 1 nhưng tới cả hai anten thu qua h₁₁, h₂₁: cộng hai anten thu là phân tập thu.

### 4.2. `ofdmDemod` (sửa)
Đối xứng với `ofdmMod`: nhiều cột → gọi lại cho từng cột → lưới `[nSC x nSym x nRx]`.

### 4.3. `uocLuongKenh` nhánh MIMO (sửa)

Ở ô DMRS k, anten thu r nhận: Y = h_r1·d(k) + h_r2·w(k)·d(k). Chia cho d(k) (DMRS cổng 1000):
```
z(k) = h_r1 + w(k)·h_r2,      w = +1, −1, +1, −1 ...
```
Một ô, hai ẩn: không giải được. Lấy cặp ô liền kề (a, b) với w = +1, −1 và **giả sử kênh bằng nhau trên hai ô**:
```
z_a = h1 + h2,  z_b = h1 − h2   ⇒   h1 = (z_a + z_b)/2,  h2 = (z_a − z_b)/2
```
```matlab
a = 1:2:numel(k);  b = a + 1;
kGiua = (k(a) + k(b)) / 2;
doc = exp(1j*2*pi*(p.scIdx - 1)*p.luiFFT/p.Nfft);
z = Yr(p.idxDMRS(:,1)) ./ p.symDMRS(:,1) .* doc(k);
hCap = [(z(a) + z(b))/2, (z(a) - z(b))/2];
h = interp1(kGiua, hCap(:, t), (1:p.nSC).', 'linear', 'extrap') ./ doc;
```
- **`kGiua`:** trung bình hai ô là ước lượng ở **giữa** cặp, nên gán ở đó rồi mới nội suy (gán ở ô a sẽ lệch 1 sóng mang con).
- **`doc` (dốc pha):** máy thu đọc sớm 8 mẫu (`luiFFT`, từ 2b), làm H quay thêm exp(−j2π·k·8/512): 0.196 rad giữa hai ô cách 2 sóng mang con. Giả thiết "bằng nhau trên hai ô" khi đó sai, và phần h₁ rò sang h₂. Dốc này máy thu tự biết nên nhân `doc` để gỡ ra trước, chia `doc` để trả lại sau. Đo: sai số 1.14% → 0.017%.
- `p.scIdx − 1` ở nửa âm của FFT là 368..511 thay vì −144..−1; vì luiFFT nguyên nên exp cho cùng giá trị.

Ước lượng tự gồm cả 1/√2 của `taoKhung` và g của `chuanHoaPhat`, như LS ở 2b–2e.

### 4.4. `canBang` (sửa)
```matlab
xHat(i, :) = ((Hi'*Hi + sigma2*eye(p.nLop)) \ (Hi' * Yd(i, :).')).';
```
- **ZF** (σ² = 0): (HᴴH)⁻¹Hᴴy = H⁻¹y khi H vuông khả nghịch. Khử sạch lớp kia, nhưng nếu H gần suy biến thì H⁻¹ rất lớn và nhân to nhiễu.
- **MMSE**: thêm σ²I. Ở ô kênh tốt (HᴴH ≫ σ²) gần như ZF; ở ô kênh xấu không chia cho số gần 0 nữa, chấp nhận còn chút xuyên lớp để nhiễu không bị phóng to. Đây là lời giải cực tiểu E|x̂ − x|² (test M7).
- Dùng `\` thay `inv(...)*`: MATLAB giải hệ trực tiếp, chính xác và nhanh hơn.
- SISO: công thức thu gọn conj(h)·y / (|h|² + σ²); với ZF bằng y/h như 2b.
- σ² do người gọi đưa vào (mô phỏng biết 10^(−SNR/10)). Vì sao σ² này đúng dù tín hiệu đã co 1/√2 và g: ký hiệu x vẫn có công suất 1, phần co nằm trong H ước lượng, nhiễu mỗi ô vẫn σ².

### 4.5. `buPhaCPE` (sửa)
```matlab
xr = reshape(x(o, :), [], 1) .* exp(-1j*duDoan);
```
CFO dư là của bộ dao động máy thu nên làm **mọi lớp** quay cùng góc. Gộp ô của cả hai lớp trong một symbol để đo góc: gấp đôi số ô, góc đo ít nhiễu hơn. `l` lấy từ `idxData(:,1)` vì cột 2 có chỉ số lệch 288·14.

## 5. Script `chay_buoc2f.m`

- **Hình 1:** 3 cấu hình (SISO ZF, MIMO ZF, MIMO MMSE) x 7 SNR x 100 slot 16QAM qua toàn chuỗi. Cùng `rng(400 + iS)` ở mỗi SNR để các cấu hình gặp cùng chuỗi ngẫu nhiên.
- **Hình 2:** một slot TDL-C ở 35 dB, vị trí khung biết trước, vẽ chòm sao lớp 1 sau ZF và MMSE.
