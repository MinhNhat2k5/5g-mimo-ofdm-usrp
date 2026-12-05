# Giải thích code bước 2d

Đọc theo thứ tự: kênh → `buCFO` → `dongBoCFO` → `buPhaCPE` → script. Code các bước trước giữ nguyên.

---

## 1. Bức tranh tổng thể

```matlab
k.cfoHz = f;                                       % kênh: lệch tần số f Hz
rx = kenhTruyen(tx, k);
[viTri, fHat] = dongBoCFO(rx, p);                  % tìm khung + ước lượng CFO
rx = buCFO(rx, fHat, p.fs);                        % bù CFO cho cả bản ghi
Y = ofdmDemod(catKhung(rx, viTri, p), p);
x = canBang(Y, uocLuongKenh(Y, p), p, 'ZF');
x = buPhaCPE(x, p);                                % bù pha còn trôi do CFO dư
bits = qamDemod(x, p);
```

---

## 2. `kenhTruyen.m` – thêm CFO

```matlab
if isfield(k, 'cfoHz') && k.cfoHz ~= 0
    n = (0:size(rx, 1)-1).';
    rx = rx .* exp(1j*2*pi*k.cfoHz*n/k.fs);
end
```
- Mẫu thứ n quay thêm góc 2πf·n/fs: đúng là tín hiệu sau bộ trộn tần lệch f Hz.
- **Đặt sau đa đường và trễ, trước nhiễu:** CFO sinh ở bộ trộn của máy thu, sau khi sóng đã đi qua kênh; nhiễu nhiệt cộng sau cùng. Nhiễu tròn nên quay hay không cũng như nhau.
- n đếm từ mẫu đầu bản ghi. Gốc pha bất kỳ: máy thu không biết, nhưng LS coi pha ban đầu là một phần của kênh.

---

## 3. `may-thu/buCFO.m`

```matlab
n = (0:size(x, 1)-1).';
y = x .* exp(-1j*2*pi*f*n/fs);
```
Đúng phép ngược của dòng trong kênh (test B1). Gọi trên **cả bản ghi**, trước `catKhung`, nên n của hai bên trùng nhau.

---

## 4. `may-thu/dongBoCFO.m` – Schmidl-Cox

### 4.1. Ý tưởng
Preamble là [CP; z; z]. Nếu r là tín hiệu thu, trong vùng preamble r(n+L) = r(n)·exp(j2πfL/fs): nửa sau giống nửa đầu, chỉ quay thêm một góc **cố định** 2πfL/fs. Nhân conj(r(n))·r(n+L) và cộng L tích:
- Mọi tích có **cùng góc**, nên cộng dồn được, không triệt tiêu dù CFO lớn. Khác hẳn tương quan của 2c, nơi góc tăng dần theo n.
- Góc của tổng chính là 2πfL/fs → ra f.

### 4.2. Code
```matlab
L = 256;
r1 = rx(1:end-L, :);  r2 = rx(L+1:end, :);
P  = sum(filter(ones(L, 1), 1, conj(r1) .* r2), 2);
E1 = sum(filter(ones(L, 1), 1, abs(r1).^2), 2);
E2 = sum(filter(ones(L, 1), 1, abs(r2).^2), 2);
M = abs(P).^2 ./ (E1.*E2 + eps);
M(1:L-1) = 0;
[~, nDinh] = max(M);
cfoHz = angle(P(nDinh)) * p.fs / (2*pi*L);
viTri = dongBo(buCFO(rx, cfoHz, p.fs), p);
```
1. `r1`, `r2`: hai cửa sổ cách nhau L mẫu.
2. `filter(ones(L,1), 1, ...)`: tổng trượt L phần tử, tính một lần cho mọi vị trí (nhanh hơn vòng lặp).
3. `M = |P|²/(E1·E2)`: chuẩn hoá về 0..1. Theo bất đẳng thức Cauchy-Schwarz M ≤ 1, bằng 1 khi hai cửa sổ giống hệt nhau (chỉ khác pha).
   - **Vì sao không chia E2² như bài báo gốc:** khi cửa sổ đầu mạnh hơn cửa sổ sau (ở mép preamble), E2² nhỏ làm M vượt 1, đỉnh dời ra ngoài vùng lặp, sai CFO 8 Hz ngay cả khi không nhiễu. Lỗi này tìm ra khi test F1 fail; thí nghiệm cài lỗi D5 xác nhận.
4. `M(1:L-1) = 0`: ở L−1 mẫu đầu, `filter` mới cộng được ít tích (với 1 tích thì M = 1 luôn), tạo đỉnh giả ở đầu bản ghi. Lỗi này làm test F2 sai CFO tới 27 kHz trước khi sửa (thí nghiệm D4).
5. `cfoHz = angle(P)·fs/(2πL)`: `angle` cho góc trong (−π, π], nên đo được |f| < fs/(2L) = 15 kHz. Vượt thì bị gập (bài tự thử 1).
6. **Vị trí chính xác:** bù CFO trước, rồi dùng `dongBo` của 2c. CFO dư sau bù chỉ vài trăm Hz, không còn làm tương quan triệt tiêu. Vì sao không dùng đỉnh của M làm vị trí: M có vùng gần bằng đỉnh dài 37 mẫu (cả CP cũng lặp), lại rộng do nhiễu, không đủ chính xác.

Nhiều anten: `sum(..., 2)` cộng P, E1, E2 các anten (cho 2f).

---

## 5. `may-thu/buPhaCPE.m` – bù pha trôi theo symbol

### 5.1. Vì sao cần
CFO dư Δf (sau Schmidl-Cox: khoảng 40 Hz ở 20 dB, 200 Hz ở 10 dB qua TDL-C) làm pha tăng đều 2πΔf·t. LS đo kênh ở symbol 3 (DMRS), nên pha ở symbol 3 đúng; symbol 14 cách 11 symbol ≈ 0.78 ms, lệch 2π·200·0.78e-3 ≈ 1 rad. QPSK chịu được tối đa π/4 ≈ 0.79 rad.

### 5.2. Code
```matlab
[~, l] = ind2sub([p.nSC p.nSym], double(p.idxData));
[~, lDMRS] = ind2sub([p.nSC p.nSym], double(p.idxDMRS(1)));
goc = zeros(p.nSym, 1);
for huong = [1 -1]
    doc = 0;
    for lc = lDMRS+huong : huong : (huong > 0)*p.nSym + (huong < 0)*1
        kc = lc - lDMRS;
        duDoan = doc * kc;
        o = (l == lc);
        xr = x(o) .* exp(-1j*duDoan);
        xq = qamMod(qamDemod(xr, p), p);
        goc(lc) = duDoan + angle(sum(xr .* conj(xq)));
        doc = goc(lc) / kc;
    end
end
y = x .* exp(-1j*goc(l));
```
1. `l`: symbol của từng ô dữ liệu; `lDMRS`: symbol tham chiếu (= 3), góc ở đó là 0.
2. Hai lượt: đi lên (4, 5, ..., 14) và đi xuống (2, 1).
3. Mỗi symbol: **dự đoán** góc = độ dốc × khoảng cách tới DMRS (pha trôi tuyến tính theo thời gian).
4. Xoay trước theo dự đoán, rồi **quyết định cứng** (`qamMod(qamDemod(...))` = điểm QAM gần nhất). Cộng xr·conj(xq) của mọi ô trong symbol: ô nào cũng lệch cùng góc nên cộng dồn, nhiễu trung bình đi. Góc của tổng là phần dự đoán còn thiếu.
5. Cập nhật độ dốc = góc mới / khoảng cách. Symbol sau dự đoán chính xác hơn.

### 5.3. Vì sao bám, không đo độc lập
Bản đầu đo độc lập mỗi symbol (không dự đoán). Kết quả: QPSK 12 dB, BER 8.6×10⁻² so với 5.0×10⁻² khi không CFO, gần như không giúp. Lý do: symbol xa lệch quá π/4, quyết định cứng nhận nhầm sang điểm bên cạnh, góc đo bị "gập". Bám theo đường thẳng thì phần cần đo mỗi symbol chỉ là sai số dự đoán, nhỏ. Sau sửa: 5.8×10⁻². Thí nghiệm cài lỗi D8 (bỏ cập nhật độ dốc) bị test CP1 bắt.

---

## 6. `chay_buoc2d.m`

1. **Hình 1:** một khung trễ 1000 mẫu, CFO 12 kHz, AWGN 10 dB. Vẽ tương quan của 2c (bắt nhầm) và thước đo M (đúng).
2. **Hình 2:** 300 lần × SNR 0..30 dB × {AWGN, TDL-C}, CFO và trễ ngẫu nhiên. Sai số CFO RMS, so với Cramér-Rao fs/(2πL)/√(L·SNR mẫu), SNR mẫu = 0.5625/10^(−SNR/10).
3. **Hình 3:** BER, 200 slot mỗi điểm, 3 cách: không CFO (chuỗi 2c), CFO + chỉ Schmidl-Cox, CFO + Schmidl-Cox + bù pha. `rng(200 + iS)` giống nhau cho 3 cách; CFO luôn được rút (kể cả khi không dùng) để 3 cách cùng chuỗi ngẫu nhiên.
