# Sơ đồ khối và giải thích nguyên lý máy thu MIMO-OFDM 2x2

Tài liệu dành cho **Thành & Thiện** nắm chắc kiến trúc máy thu MIMO 2x2 và 3 phần nâng cấp (**T1, T2, T3**) trên nhánh `Nguyen-Chi-Thanh`, theo hướng kiến trúc của trưởng nhóm Nhật (`02_mo-phong/may-thu/` và `07_lo-trinh-5-buoc/buoc-4_usrp-cap/thu_mimo.m`).

---

## 1. Vì sao chuyển sang chuỗi của Nhật (không trộn 5G Toolbox cũ)

- Phần cũ (`02_mo-phong/tham-chieu-5g-toolbox/`) đã xoá khỏi main ngày 21/12/2026; xem lại: `git show 940164c:02_mo-phong/tham-chieu-5g-toolbox/README.md`.
- Máy phát và máy thu thực tế trên hai bo N210 ở 144 MHz dùng **toàn bộ chuỗi của Nhật** trong `02_mo-phong/`:
  1. **Ô DC:** chuỗi của Nhật bỏ ô DC (chỉ số FFT 1) để tránh rò sóng mang (LO leakage) trên bo thật, còn chuỗi 5G Toolbox cũ đặt sóng mang con ở ô DC nên không trộn lẫn hai chuỗi được.
  2. **Đồng bộ & CFO:** chuỗi của Nhật có sẵn preamble Zadoff-Chu lặp đôi 548 mẫu ở cả 2 anten, tách bằng Schmidl-Cox + ZC 512 và DMRS 2 cổng trực giao OCC.

---

## 2. Sơ đồ khối tổng thể máy thu MIMO 2x2

![Sơ đồ khối máy thu MIMO-OFDM 2x2](../../06_ket-qua/hinh/so-do-khoi-may-thu-mimo.png)

### Sơ đồ Mermaid

```mermaid
flowchart LR
    A["rx0.dat, rx1.dat<br/>(Bo 1 & Bo 2, fc32)"] --> B["docFileIQ & tiLeBaoHoa<br/>Kiểm tra chạm biên ADC < 0.1%"]
    B --> C["[T1] canHaiAnten<br/>Đo & bù lệch giờ +-4114 mẫu<br/>(Cảnh báo nếu mất preamble R9)"]
    C --> D["[T3] layKhungTuDong<br/>Bỏ đoạn rác dinh < 0.15<br/>Cắt cửa sổ 7680 mẫu"]
    D --> E["dongBoCFO & buCFO<br/>Schmidl-Cox (L=256)<br/>+ Tương quan ZC 512"]
    E --> F["ofdmDemod<br/>Bỏ CP, lùi FFT 8 mẫu<br/>Lấy 288 sóng mang con"]
    F --> G["[T2] uocLuongKenh<br/>DMRS 2 cổng 1000/1001<br/>Bỏ dốc pha + movmean 5 cặp"]
    F --> H["canBang ('ZF')<br/>x = inv(H'*H)*H'*y"]
    G --> H
    H --> I["buPhaCPE<br/>Bám pha tuyến tính từ sym 3"]
    I --> J["qamDemod<br/>QPSK / 16QAM -> bit 2 lớp"]
    J --> K["BER, EVM & Chòm sao<br/>Đạt khi EVM < 15% cả 2 luồng"]
    J -.-> L["[T4 - Tiếp theo] Giải mã LDPC<br/>LLR mềm -> nrDLSCHDecoder"]
    G --> M["pagesvd(H) -> cond(H)<br/>Cảnh báo nếu cond(H) >= 10"]
    D --> N["doSNR<br/>Đo nhiễu ô FFT trống 154..190"]
```

### Sơ đồ luồng xử lý ASCII (theo đúng thứ tự gọi hàm trong `thu_mimo.m` và `giaiDong.m`)

```
rx0.dat (Bo 1) ──┐
                 ├─► docFileIQ ──► tiLeBaoHoa (< 0.1%?)
rx1.dat (Bo 2) ──┘                     │
                                       ▼
                        [T1] canHaiAnten(rx, p)
                (bỏ lặng đầu -> bù CFO chung -> dongBo từng cột
                 -> bọc hiệu vị trí về +-4114 -> cắt thẳng 2 cột)
                                       │
                                       ▼
                           giaiDong(rx, p, bits)
                                       │
         ┌─────────────────────────────┴──────────────────────────────┐
         ▼                                                            │
  Bỏ đoạn lặng đầu                                                    │
  (cộng công suất 2 anten)                                            │
         │                                                            │
         ▼                                                            │
  [T3] layKhungTuDong(buf, p) ◄── lặp cho tới hết bản ghi ────────────┘
    ├─ Cửa sổ 8775 mẫu -> dongBoCFO (Schmidl-Cox + ZC 512) -> dinh
    ├─ Nếu dinh < 0.15: bỏ nKhung mẫu nhiễu (nBoQua++), tiếp tục tìm
    └─ Nếu dinh >= 0.15: buCFO -> cắt slot 7680 mẫu ──► doSNR(slot)
                                       │
                                       ▼
                         ofdmDemod(slot, p)  (lùi FFT 8 mẫu)
                                       │
                    ┌──────────────────┴──────────────────┐
                    ▼                                     │
      [T2] uocLuongKenh(Y, p)                             │
       ├─ Tách OCC 2 cổng DMRS trên cặp ô liền kề         │
       ├─ Bỏ dốc pha luiFFT trước khi cộng/trừ cặp ô      │
       ├─ Lọc trượt movmean(..., 5) giảm nhiễu tần số     │
       └─ Nội suy interp1 + trả lại dốc pha -> H          │
                    │                                     │
                    ├────► pagesvd(H) -> cond(H), |H|     │
                    ▼                                     ▼
             canBang(Y, H, p, 'ZF')  ◄────────────────────┘
                    │
                    ▼
             buPhaCPE(x, p)  (bám pha dư CFO từ symbol 3)
                    │
                    ▼
             qamDemod(x, p) ──► BER, EVM từng luồng, Chòm sao
```

---

## 3. Giải thích chi tiết từng khối (phần nền & phần nâng cấp)

### 3.1. Phần nền của máy thu (`02_mo-phong/may-thu/`)

1. **`dongBoCFO.m` & `buCFO.m` (Schmidl-Cox + Zadoff-Chu):**
   - Preamble gồm `[CP 36 mẫu; z; z]` (548 mẫu), trong đó `z` là chuỗi Zadoff-Chu dài `L = 256`.
   - Khi có lệch tần số (CFO), mỗi mẫu thứ `n` quay pha `2*pi*f*n/fs`, làm phép tương quan dài 512 mẫu bị triệt tiêu nếu không bù trước.
   - Schmidl-Cox nhân liên hợp nửa trước với nửa sau cách `L = 256` mẫu: mọi tích quay cùng một góc `2*pi*f*L/fs`, nên cộng dồn không bị triệt tiêu. Góc của tổng cho ra ước lượng `fHat` (đo được `|f| < fs/(2L) = 15 kHz`).
   - Sau khi gọi `buCFO` bù `fHat`, gọi `dongBo` tương quan với `[z; z]` đã biết để tìm chính xác ranh giới đầu slot.
2. **`ofdmDemod.m` (lùi cửa sổ FFT `p.luiFFT = 8` mẫu):**
   - Trong kênh đa đường, bộ lọc nội suy tạo trải trễ cả phía trước và sau tia chính (tap từ khoảng `-7` đến `+15` mẫu).
   - Nếu đặt cửa sổ FFT đúng cuối CP, các tia đến sớm/muộn có thể gây nhiễu liên ký tự (ISI). Lùi cửa sổ vào trong CP 8 mẫu (trong tổng 36 mẫu CP) giữ toàn bộ tia nằm gọn trong CP. Lùi thời gian chỉ tạo độ dốc pha tuyến tính `exp(-j*2*pi*k*8/512)` trong miền tần số — độ dốc này được ước lượng kênh DMRS tự động bù.
3. **`canBang.m` (chọn ZF thay vì MMSE):**
   - Trên từng ô dữ liệu, mỗi sóng mang con là hệ 2 phương trình 2 ẩn `y = H*x + n`.
   - Cân bằng Zero-Forcing tính `xHat = (H^H * H)^(-1) * H^H * y`.
   - Khảo sát ở `testplan_buoc4d.md` cho thấy tại ngưỡng đạt EVM 15% (với `cond(H) <= 10`), BER của ZF chỉ cao hơn MMSE tối đa **1,15 lần** (và MMSE còn đòi hỏi ước lượng chính xác phương sai nhiễu `sigma2` vốn bị lệch 1–2 dB trên bo thật do bộ lọc CIC). Vì vậy giữ ZF theo chốt ngày 12/12/2026 của Nhật.
4. **`buPhaCPE.m` (bù lỗi pha chung - Common Phase Error):**
   - Sau Schmidl-Cox vẫn còn CFO dư vài chục đến vài trăm Hz, làm các ký hiệu sau DMRS (symbol 3) bị trôi pha tuyến tính theo chỉ số symbol.
   - `buPhaCPE` bám dần từ symbol DMRS ra hai phía (symbol 4..14 và 2..1), dự đoán góc theo độ dốc hiện tại rồi cập nhật độ dốc mới bằng `angle(sum(xr .* conj(xq)))` gộp trên cả 2 lớp.
5. **`doSNR.m`:**
   - Tín hiệu chỉ chiếm 288 sóng mang con quanh DC (144 ô mỗi phía). Các ô trống cách tâm 154..190 chỉ chứa nhiễu, giúp ước lượng SNR từng bo thu ngay cả khi không biết bit phát (chú ý: trên bo thật, độ suy hao ở mép băng của bộ lọc CIC làm `doSNR` báo cao hơn thực tế khoảng 1–2 dB ở `100e6/12 MS/s`).

---

### 3.2. Ba nâng cấp mới của Thành & Thiện (T1, T2, T3)

#### [T1] Bù lệch giờ giữa hai file thu (`canHaiAnten.m`)
- **Vấn đề:** Nếu hai bo thu bắt đầu ghi lệch nhau `d` mẫu (khi thiếu cáp/lệnh hẹn giờ hoặc trễ phần cứng), đáp ứng kênh đo được nhân thêm `exp(-j*2*pi*k*d/512)`. Khi `d > 3` mẫu, giả thiết "kênh phẳng trên 2 sóng mang con liền kề" của cặp ô DMRS OCC bị phá vỡ, làm luồng 1 rò sang luồng 2 và EVM tăng vọt (lệch 30 mẫu đã làm EVM lên tới `35,5% / 73,1%`).
- **Cách làm trong `canHaiAnten.m`:**
  1. Bỏ đoạn lặng đầu theo khối 1000 mẫu (cộng công suất 2 cột) để lấy cùng một đoạn `2*nKhung` mẫu có tín hiệu.
  2. Bù CFO chung bằng `dongBoCFO` + `buCFO` để tránh triệt tiêu tương quan ZC.
  3. Gọi `dongBo` **riêng từng cột** thu được vị trí `v1, v2` và đỉnh chuẩn hoá `dinh(1), dinh(2)`.
  4. **An toàn trường hợp R9 (`H = [1 -1; 1 1]`):** nếu preamble bị triệt tiêu ở một anten thu (`any(dinh < nguong)`), vị trí của cột đó là sai ngẫu nhiên → phát cảnh báo `canHaiAnten:matPreamble`, **không bù** (`lech = 0`) để `giaiDong` vẫn giải bình thường bằng năng lượng cộng hai anten.
  5. **Bọc nửa khung (`±4114` mẫu):** `lech = mod(v2 - v1 + floor(nKhung/2), nKhung) - floor(nKhung/2)`, tránh sai bội số `8228` mẫu khi hai cột bắt nhầm vào hai khung liên tiếp giống hệt nhau. Cắt bớt đầu cột trễ và cuối cột kia để hai cột thẳng hàng.

#### [T2] Lọc nhiễu ước lượng kênh theo tần số (`uocLuongKenh.m`)
- **Vấn đề:** Khi tách 2 cổng DMRS `1000/1001` trên từng cặp ô liền kề (`h1 = (z_a + z_b)/2`, `h2 = (z_a - z_b)/2`), mỗi hệ số kênh chỉ trung bình trên 2 ô nên còn khá nhạy nhiễu ở SNR trung bình (~25 dB).
- **Vì sao phải bỏ dốc pha `luiFFT` trước khi lọc:** lùi cửa sổ FFT 8 mẫu tạo độ quay pha nhanh `2*pi*8/512 ≈ 0,098 rad/SC` (`~0,20 rad` giữa hai cặp DMRS liên tiếp). Nếu lọc trượt trực tiếp trên vector đang quay pha nhanh sẽ làm suy giảm biên độ và méo pha; do đó phải nhân khử `doc` trước, lọc trượt `movmean(hCap, p.soCapLoc, 1)`, rồi mới nội suy và chia trả lại `doc`.
- **Chọn cửa sổ `soCapLoc = 5` trong `thu_mimo.m`:** giữ mặc định `p.soCapLoc = 1` trong `nrParams.m` để không làm đổi bất kỳ test hay số liệu bước cũ nào; trong `thu_mimo.m` đặt mặc định `soCapLoc = 5` (cho phép ghi đè trước khi chạy). Lọc 5 cặp cho lợi ~1,8 điểm % EVM ở SNR 25 dB trên cả kênh phẳng (`11,07% → 9,26%`) và đa đường TDL-C (`15,90% → 13,48%`) mà sai số không nhiễu M5 vẫn chỉ `0,0499%` (< `0,2%`).

#### [T3] Loại slot rác bằng đỉnh tương quan chuẩn hoá (`dongBo.m`, `layKhungTuDong.m`, `giaiDong.m`)
- **Vấn đề:** Nếu giữa bản ghi có khoảng lặng hoặc một bo dừng phát giữa chừng, `dongBo` cũ luôn lấy `max(nangLuong)` bất kể đoạn đó chỉ có nhiễu, khiến `layKhungTuDong` cắt ra các slot rác làm sai lệch BER tổng.
- **Chuẩn hoá theo Cauchy-Schwarz:**
  $$\text{dinh} = \frac{\sum_{r} |c_r(n_{\text{đỉnh}})|^2}{\left(\sum |m|^2\right) \cdot \left(\sum_{r} E_{rx,r}(n_{\text{đỉnh}})\right) + \varepsilon} \in [0, 1]$$
  - Khớp preamble hoàn toàn: `dinh -> 1.0`.
  - Chỉ có nhiễu trắng: `dinh <= 0.025`.
- **Chốt ngưỡng `p.nguongPreamble = 0.15`:** kiểm chứng 200 khung có CFO `±3 kHz` cho thấy trên kênh đa đường khắc nghiệt `TDL-C 100 ns` ở SNR 10 dB, đỉnh thấp nhất rơi xuống `0,1779 – 0,1951`. Ngưỡng `0,15` vừa giữ trọn 100% khung thật ở đa đường, vừa cao gấp 6 lần max nhiễu thuần (`0,025`).
- **Xử lý bẫy mép cửa sổ:** khi preamble nằm vắt ngang mép phải `cuaSo`, nửa đầu ZC có thể tạo đỉnh giả lệch 256 mẫu; nếu `viTri > size(cuaSo, 1) - nPre`, `layKhungTuDong` mở rộng vùng kiểm tra sang phải để bắt trọn preamble thật trước khi quyết định bỏ hay nhận. Khi bỏ qua đoạn nhiễu, chỉ nhảy đúng `nKhung` mẫu (giữ lại 547 mẫu cuối `cuaSo`) để không bao giờ cắt ngang preamble của vòng phát kế tiếp.

---

## 4. Kết quả đo mô phỏng thực tế (`khao_sat_nang_cap_may_thu.m`)

### 4.1. Kết quả T1 – Bù lệch giờ (`H = [1 0.5; 0.4 1]`, SNR 25 dB, CFO 3 kHz)

| Độ lệch `rx1` so với `rx0` (mẫu) | `canHaiAnten` đo được | EVM trước căn (Luồng 1 \| 2) | EVM sau căn T1 (Luồng 1 \| 2) |
|---:|---:|---:|---:|
| −60 | −60 | 790,8% \| 1548,2% | 11,2% \| 10,8% |
| −30 | −30 | 44,5% \| 93,1% | 11,2% \| 10,8% |
| −10 | −10 | 14,9% \| 23,2% | 11,2% \| 10,8% |
| −3 | −3 | 11,5% \| 12,0% | 11,2% \| 10,8% |
| 0 | 0 | 11,2% \| 10,8% | 11,2% \| 10,8% |
| +3 | +3 | 11,5% \| 12,0% | 11,2% \| 10,8% |
| +10 | +10 | 13,7% \| 20,6% | 11,2% \| 10,8% |
| +30 | +30 | 35,5% \| 73,1% | 11,2% \| 10,8% |
| +60 | +60 | 504,0% \| 1009,8% | 11,2% \| 10,8% |

![Hiệu quả bù lệch giờ hai anten T1](../../06_ket-qua/hinh/nangcap_t1_bu-lech-gio.png)

### 4.2. Kết quả T2 – Lọc nhiễu ước lượng kênh (SNR 25 dB, 100 slot)

| Số cặp lọc (`soCapLoc`) | EVM kênh phẳng TB | EVM TDL-C 100 ns trung vị | Sai số M5 không nhiễu |
|---:|---:|---:|---:|
| 1 (gốc) | 11,07% | 15,90% | 0,0248% |
| 3 | 9,68% | 13,89% | 0,0285% |
| **5 (chọn)** | **9,26%** | **13,48%** | **0,0499%** |
| 9 | 8,94% | 14,35% | 0,2369% |
| 15 | 8,77% | 18,84% | 1,2312% |

![Giảm nhiễu ước lượng kênh theo kích thước cửa sổ T2](../../06_ket-qua/hinh/nangcap_t2_loc-kenh.png)

### 4.3. Kết quả T3 – Đỉnh tương quan chuẩn hoá và loại slot rác (200 khung/nhóm, CFO ±3 kHz)

| Nhóm tín hiệu | Min `dinh` | Trung vị `dinh` | Max `dinh` |
|---|---:|---:|---:|
| Kênh phẳng 25 dB | 0,9965 | 0,9968 | 0,9971 |
| Kênh phẳng 15 dB | 0,9659 | 0,9689 | 0,9714 |
| Kênh phẳng 10 dB | 0,9007 | 0,9079 | 0,9164 |
| Kênh phẳng 5 dB | 0,7371 | 0,7570 | 0,7742 |
| TDL-C 100 ns 15 dB | 0,2095 | 0,5295 | 0,8923 |
| TDL-C 100 ns 10 dB | 0,1779 | 0,4635 | 0,7822 |
| Chỉ có nhiễu (2 cột) | 0,0095 | 0,0117 | 0,0182 |

Thử nghiệm bản ghi 3 vòng phát (mỗi vòng 5 khung) xen 2 khoảng lặng dài 40 000 mẫu ở giữa (SNR 25 dB, CFO 3 kHz):
- **Trước T3:** sinh **6/19 slot rác** lỗi nặng.
- **Sau T3:** **0/14 slot lỗi nặng** (tự động loại bỏ đúng 8 đoạn khoảng lặng/nhiễu và in báo cáo `kq.nBoQua`).

![Phân tách đỉnh tương quan preamble T3](../../06_ket-qua/hinh/nangcap_t3_loai-slot-rac.png)

---

## 5. Hướng phát triển tiếp theo: [T4] Giải mã kênh LDPC

Việc T4 phụ thuộc vào việc thống nhất cấu hình từ mã với phần máy phát **H4** của Hưng (`nrDLSCH` / `nrDLSCHDecoder` của 5G Toolbox):
1. Sau khi `buPhaCPE` trả ra ký hiệu cân bằng `x` [3744 × 2], tính phương sai nhiễu hiệu dụng sau cân bằng ZF cho từng luồng/sóng mang con (từ `doSNR` và độ khuếch đại nhiễu `diag(inv(H'*H))`).
2. Thay quyết định cứng `qamDemod(x, p)` bằng `nrSymbolDemodulate(..., 'DecisionType', 'soft', 'Variance', ...)` để sinh chuỗi LLR mềm.
3. Đưa từng luồng LLR qua `nrDLSCHDecoder` với đúng `TargetCodeRate` và kích thước khối truyền tải đã lưu trong `mimo_ref.mat` (cùng biến `tenRef` mà `thu_mimo.m` đã hỗ trợ sẵn).
