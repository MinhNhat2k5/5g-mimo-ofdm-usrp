# Giải thích code bước 2e

Bước 2e chỉ có 3 chỗ code, đều ngắn. Máy thu không sửa.

---

## 1. Bức tranh tổng thể

```matlab
tx = chuanHoaPhat([taoPreamble(p); ofdmMod(chenDMRS(qamMod(bits, p), p), p)], p);   % × 0.5
k.catDAC = true;                                                                    % DAC ±1
rx = kenhTruyen(tx, k);
... máy thu như 2d ...
```

---

## 2. `nrParams.m` – `p.gPhat`

```matlab
p.gPhat = 0.5;
```
- Một hệ số cho cả hệ thống, như mọi tham số khác: đổi ở đây là cả chuỗi đổi theo.
- Vì sao 0.5: đỉnh I/Q trung bình 2.16, nên co 0.5 chỉ cắt các đỉnh hiếm (~0.03% mẫu), mất 6.0 dB. Co 0.30 thì không bao giờ cắt nhưng mất 10.5 dB và BER qua TDL-C kém hơn 2.3 lần. Xem NGUON-GOC-THAM-SO.
- Có thể ghi đè: `nrParams('gPhat', 0.5)` (script hình 3 dùng cách tương tự để quét g).

---

## 3. `may-phat/chuanHoaPhat.m`

```matlab
tx = p.gPhat * tx;
```
- **Vì sao hệ số cố định**, không chia cho đỉnh của từng khung: chia theo đỉnh thì khung nào có đỉnh thấp sẽ phát mạnh hơn, khung có đỉnh cao phát yếu hơn. Công suất phát nhảy theo khung, SNR ở máy thu nhảy theo, khó so sánh. Bo thật cũng đặt gain một lần.
- **Vì sao máy thu không cần nhân lại 1/g:** tín hiệu thu = g·H·X + nhiễu. Ước lượng LS từ DMRS đo được g·H, ZF chia cho g·H, nên g tự khử. Chỉ còn lại tác dụng thật: nhiễu không bị co, tức SNR giảm 20·log10(g).
- Áp cho **cả khung**, gồm preamble: preamble có biên độ 0.75, sau co 0.375, không bao giờ cắt; đồng bộ của 2c, 2d chuẩn hoá nên không bị ảnh hưởng.

---

## 4. `kenh-truyen/kenhTruyen.m` – `k.catDAC`

```matlab
if isfield(k, 'catDAC') && k.catDAC
    rx = complex(min(max(real(rx), -1), 1), min(max(imag(rx), -1), 1));
end
```
- `min(max(a, -1), 1)`: chặn a vào [−1, 1]. Làm riêng cho phần thực và phần ảo, rồi ghép lại bằng `complex`.
- **Vì sao riêng I, Q:** DAC của bo có hai kênh độc lập (I và Q), mỗi kênh tự bão hoà. Cắt theo |x| (giữ pha) là mô hình của bộ khuếch đại công suất, cắt nhiều hơn (bài tự thử 1).
- **Vì sao đặt đầu tiên trong kênh:** DAC nằm ở máy phát, trước khi sóng ra anten và qua đa đường. Test A2 kiểm thứ tự này.
- Dùng `complex(...)` thay vì `a + 1j*b` để kết quả luôn là số phức kể cả khi phần ảo bằng 0 (so sánh `verifyEqual` cần cùng kiểu).

---

## 5. `chay_buoc2e.m`

1. **Hình 1:** 2000 khung 16QAM chưa co, ghi đỉnh max(|I|, |Q|) của mỗi khung, vẽ histogram. Vạch ở 1/g: khung có đỉnh vượt 1/g sẽ bị cắt khi co g.
2. **Hình 2:** 20 khung, không kênh, không nhiễu, chỉ DAC. Chòm sao sau LS + ZF, g = 1 và g = 0.5, kèm EVM = √(trung bình |x − x₀|²) (công suất điểm QAM là 1).
3. **Hình 3:** toàn chuỗi 2d + DAC, 16QAM, nhiễu cố định ("SNR khi g = 1" là 30 và 40 dB), quét g từ 0.15 đến 1, 150 slot mỗi điểm. Gán `pM.gPhat = dsG(iG)` rồi gọi `chuanHoaPhat`, để quét g mà không sửa hàm.
