# Giải thích code bước 2c

Đọc theo thứ tự dưới đây: máy phát → kênh → máy thu → script. Code của 2a, 2b giữ nguyên, trừ một dòng trong `canBang.m` (mục 6).

---

## 1. Bức tranh tổng thể

So với 2b, chuỗi xử lý thêm 4 chỗ:

```matlab
tx = [taoPreamble(p); ofdmMod(chenDMRS(qamMod(bits, p), p), p)];   % máy phát: thêm preamble
k.treMau = randi([0 2000]);                                         % kênh: khung tới muộn d mẫu
rx = kenhTruyen(tx, k);
viTri = dongBo(rx, p);                                              % máy thu: tìm khung
Y = ofdmDemod(catKhung(rx, viTri, p), p);                           % máy thu: cắt đúng 1 slot
```

Phần sau `ofdmDemod` (ước lượng LS, ZF, giải điều chế) giống hệt 2b.

Quy ước vị trí: khung trễ d mẫu thì preamble chiếm mẫu d+1 .. d+548 của `rx`, slot bắt đầu ở **d + 549**. Mọi test và script đều so với con số này.

---

## 2. `may-phat/taoPreamble.m` – preamble Zadoff-Chu

```matlab
L = 256;  u = 25;
n = (0:L-1).';
z = exp(-1j*pi*u*n.^2/L);
z = sqrt(p.nSC/p.Nfft) * z;
zz = [z; z];
cp = p.cpLen(2);
pre = [zz(end-cp+1:end); zz];
```

Đọc từng dòng:
1. `z = exp(-1j*pi*u*n.^2/L)`: công thức Zadoff-Chu cho L chẵn. Mỗi mẫu là một số phức biên độ 1, pha tăng theo n². 
2. **Vì sao Zadoff-Chu:** tự tương quan vòng bằng 0 ở mọi độ trễ khác 0 (test P2). Nên khi tương quan, chỉ đúng vị trí mới ra đỉnh lớn; lệch một mẫu là gần 0. Biên độ không đổi giúp bo (DAC) không bị quá biên độ ở bước 2e.
3. **Vì sao u = 25:** u phải nguyên tố cùng nhau với L thì tính chất trên mới đúng. 256 = 2⁸, nên u phải lẻ. Bài tự thử 1 cho thấy u = 24 làm hỏng đồng bộ.
4. `sqrt(p.nSC/p.Nfft)` = √(288/512) = 0.75: công suất mỗi mẫu 0.5625, bằng công suất trung bình một mẫu OFDM của slot (288 sóng mang con có dữ liệu trên 512). Preamble không mạnh hơn hay yếu hơn dữ liệu, nên SNR của preamble bằng SNR của slot.
5. `zz = [z; z]`: lặp 2 lần. Bước 2c chỉ cần tương quan với cả 512 mẫu; lặp là để **bước 2d** đo lệch tần số (nửa sau quay pha so với nửa trước).
6. `pre = [zz(end-cp+1:end); zz]`: CP 36 mẫu = 36 mẫu cuối của `zz`, giống CP của symbol OFDM. CP hấp thụ đa đường, để phần [z; z] thu được là "tích chập vòng" sạch, cần cho 2d.

Tổng: 36 + 512 = **548 mẫu**.

---

## 3. `kenh-truyen/kenhTruyen.m` – thêm trễ

```matlab
if isfield(k, 'treMau') && k.treMau > 0
    rx = [zeros(k.treMau, size(rx, 2)); rx];
end
```

- Mô phỏng máy thu bật **trước** khi khung tới: d mẫu đầu bản ghi chỉ có nhiễu.
- Đặt **trước** đoạn cộng nhiễu, nên nhiễu cộng lên cả d mẫu 0 đó, giống bo thật.
- `size(rx, 2)` giữ đúng số anten thu, để dùng lại ở 2f (MIMO).
- Thiếu `k.treMau` hoặc bằng 0: không làm gì, giống hệt 2b (test R1 kiểm d = 0).

---

## 4. `may-thu/dongBo.m` – tìm khung

```matlab
pre = taoPreamble(p);
cp  = p.cpLen(2);
mau = pre(cp+1:end);                          % 512 mẫu [z; z]
c = filter(flipud(conj(mau)), 1, rx);
nangLuong = sum(abs(c).^2, 2);
[~, nDinh] = max(nangLuong);
batDauZZ = nDinh - numel(mau) + 1;
viTri = batDauZZ + numel(mau);
```

1. **Máy thu tự tạo lại preamble** bằng cùng hàm `taoPreamble`. Máy thu thật cũng làm vậy: preamble là thứ hai bên thoả thuận trước.
2. **Bỏ CP khi làm mẫu.** Chỉ tương quan với 512 mẫu [z; z]. Dùng cả CP cũng được, nhưng CP là bản sao của đuôi, không thêm thông tin.
3. **`filter(flipud(conj(mau)), 1, rx)` là tương quan chéo.** Bộ lọc có hệ số là mẫu đảo ngược, liên hợp (bộ lọc phối hợp). Đầu ra tại mẫu n là Σ rx(n−511+m)·conj(mau(m)): so 512 mẫu **kết thúc tại n** với mẫu. Khi 512 mẫu đó đúng là [z; z], các tích cộng cùng pha thành đỉnh lớn.
   - **Vì sao phải `conj`:** z·conj(z) = |z|² luôn dương, cộng dồn được. Bỏ `conj` thì các tích có pha lung tung, không có đỉnh (lỗi M2 trong thí nghiệm cài lỗi).
4. `sum(abs(c).^2, 2)`: lấy năng lượng; nhiều anten thì cộng năng lượng các anten (dùng ở 2f). Lấy `abs` vì kênh xoay pha tuỳ ý, chỉ biên độ mới đáng tin.
5. `nDinh` là mẫu **cuối** của [z; z] trong `rx`. Lùi 511 mẫu ra mẫu đầu, rồi tiến 512 mẫu ra mẫu đầu của slot. Kết quả `viTri = nDinh + 1`, viết dài để đọc được ý.

Với đa đường, đỉnh rơi vào **tia mạnh nhất**, không nhất thiết tia đầu, nên `viTri` có thể muộn vài mẫu. Vì sao vẫn không sao: xem mục 7.

---

## 5. `may-thu/catKhung.m` – cắt 1 slot

```matlab
nMau = p.nSym*p.Nfft + sum(p.cpLen);          % 7680
cuoi = min(viTri + nMau - 1, size(rx, 1));
slot = rx(viTri:cuoi, :);
slot = [slot; zeros(nMau - size(slot, 1), size(rx, 2))];
```

- Cắt đúng 7680 mẫu kể từ `viTri`; `ofdmDemod` của bước 1 nhận đúng độ dài này.
- **Vì sao có `min` và đệm 0:** nếu đồng bộ muộn vài mẫu, slot vượt quá cuối bản ghi (trong mô phỏng, bản ghi hết ngay sau slot). Không đệm thì `ofdmDemod` lỗi chỉ số. Muộn tới 8 mẫu thì phần đệm nằm ngoài cửa sổ FFT của symbol cuối (đã lùi 8 mẫu), không ảnh hưởng gì. Muộn hơn (bắt nhầm) thì symbol cuối hỏng, nhưng chương trình không dừng.

---

## 6. `may-thu/canBang.m` – chặn NaN

```matlab
xHat(~isfinite(xHat)) = 0;
```

Lần chạy đầu `chay_buoc2c.m` dừng ở `qamdemod` vì có ô NaN: ô mà ước lượng H = 0 tuyệt đối, ZF chia 0/0. Đổi ô NaN/Inf thành 0 thì giải điều chế đoán bừa ô đó (đúng một nửa số bit), thay vì dừng cả chương trình. Không đổi kết quả của 2b (46/46 test vẫn qua).

---

## 7. Vì sao lệch vài mẫu không làm hỏng BER

Có 3 lớp an toàn chồng nhau:
1. **CP 36 mẫu.** Kênh TDL-C 100 ns có tia xa nhất 6.6 mẫu. Cửa sổ FFT dời trước hay sau chút ít vẫn chỉ đọc mẫu thuộc cùng một symbol.
2. **Lùi FFT 8 mẫu** (`p.luiFFT`, từ 2b): cửa sổ FFT đặt sớm 8 mẫu, vào vùng CP. Đồng bộ muộn tới 7 mẫu thì cửa sổ vẫn còn trong CP. Đồng bộ sớm tới 8 mẫu thì cửa sổ lùi tối đa 16 mẫu, vẫn trong CP 36.
3. **Ước lượng kênh LS.** Lệch thời gian Δ mẫu làm mỗi sóng mang con k quay pha 2πkΔ/512, tức là "một phần của kênh". DMRS cũng bị quay y hệt, nên LS đo ra và ZF bù luôn.

Vì vậy yêu cầu đồng bộ là **−8..7 mẫu**, không phải đúng tuyệt đối.

---

## 8. `chay_buoc2c.m`

Ba phần, mỗi phần một hình:
1. **Hình 1:** một khung trễ 1000 mẫu, TDL-C 10 dB. Tự tính tương quan như `dongBo` để vẽ cả đường cong.
2. **Hình 2:** 1000 lần × 3 mức SNR (0, 10, 20 dB), trễ ngẫu nhiên 0..2000. Ghi sai lệch `dongBo − (d + 549)`. In min, max, tỉ lệ đúng tuyệt đối, số lần bắt nhầm (ngoài −8..7). Trục vẽ −10..10; lần bắt nhầm nằm ngoài trục nên in số lần ở tiêu đề.
3. **Hình 3:** BER theo SNR 0..30 dB, 300 slot mỗi điểm, QPSK và 16QAM, hai cách: dùng vị trí thật (`d + 549`) và tự đồng bộ. `rng(100 + iS)` đặt lại trước mỗi cách, để hai cách gặp **cùng** bit, cùng kênh, cùng nhiễu: chênh lệch BER chỉ do đồng bộ.
