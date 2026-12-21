# Hướng dẫn chạy MIMO 2x2 trên hai bo N210

Viết 12/12/2026 theo code bước 4b–4e. Kế hoạch đầy đủ: [KE-HOACH-MIMO-2BO.md](../../../01_tai-lieu/ke-hoach/KE-HOACH-MIMO-2BO.md).

**Tình trạng:**

| Phần | Đã kiểm đến đâu |
|---|---|
| Lệnh MATLAB trên Windows (mục 3, 5, 9) | Đã chạy thật, 126/126 test qua |
| Script `phat_thu_mimo.py` | Mới kiểm là gọi đúng lệnh. **Chưa chạy** với GNU Radio |
| Mọi bước có bo (mục 6, 7, 8) | **Chưa làm lần nào.** Số chờ đợi là dự đoán |

Nếu kết quả thật khác hướng dẫn, ghi lại rồi sửa hướng dẫn.

---

## 1. Toàn cảnh

```
Windows (MATLAB)          Ubuntu (GNU Radio + UHD)                     Windows (MATLAB)
ghi_tx_mimo.m             phat_thu_mimo.py                             thu_mimo.m
  tx0.dat  ────────────►  bo 1 phát ─┐            ┌─► bo 1 thu ► rx0.dat ─►  tách 2 luồng
  tx1.dat  ────────────►  bo 2 phát ─┴─ không khí ┴─► bo 2 thu ► rx1.dat ─►  BER, EVM
  mimo_ref.mat ──────────────── giữ lại trên Windows ──────────────────────►  để so sánh
```

| File | Chạy ở | Làm gì |
|---|---|---|
| `ghi_tx_mimo.m` | Windows | Tạo `tx0.dat`, `tx1.dat`, `mimo_ref.mat` |
| `03_phan-cung-usrp/phat_thu_mimo.py` | Ubuntu | Phát và thu đồng thời trên hai bo |
| `thu_mimo.m` | Windows | Giải hai luồng từ `rx0.dat`, `rx1.dat` |
| `khao_sat_mimo.m` | Windows | Mô phỏng SNR cần thiết, không cần bo |
| `ghi_tx_file.m`, `thu_file.m` | Windows | Bản SISO, để kiểm từng bo |

Mọi file `.dat`, `.mat` nằm ở `05_du-lieu/iq-tho/`.

## 2. Đồ cần có

- 2 bo N210 card Basic TX + Basic RX, 2 nguồn 6 V 3 A.
- 1 cáp MIMO, 1 cáp mạng, 4 anten VERT400.
- 1 cáp SMA và **1 bộ suy hao 30 dB** cho bước kiểm bằng cáp.
- Windows: MATLAB R2025a, 5G Toolbox, Communications Toolbox.
- Ubuntu: radioconda (GNU Radio 3.10.12, UHD 4.8.0), cài theo [nhật ký Ubuntu](../../../03_phan-cung-usrp/cau-hinh/nhat-ky-cai-dat-ubuntu.md).

> **An toàn cho bo:** không nối thẳng RF1 sang RF2 bằng cáp khi thiếu suy hao. Luôn bắt đầu với biên độ 0,1.

## 3. Windows: tạo file phát

Mở MATLAB ở thư mục `Project`:

```matlab
run('07_lo-trinh-5-buoc/buoc-4_usrp-cap/ghi_tx_mimo.m')
```

Phải thấy:

```
Đã ghi tx0.dat, tx1.dat: mỗi file 241483 mẫu (29.0 ms ở 100/12 MS/s), 20 khung, gPhat 0.707, đỉnh I/Q 1.000, ... giá trị bị cắt ±1 (...%)
RMS mỗi anten (phần có tín hiệu): ... | ...
```

Từ 19/12/2026 máy phát mặc định dùng `gPhat = 0.707` (việc H1, mạnh hơn bản cũ 3 dB). Vì vậy đỉnh I/Q chạm 1 và có vài giá trị bị cắt; tỉ lệ cắt phải dưới 0,1%. Số đúng điền lại sau lần chạy đầu. Muốn bộ cũ thì gõ `gPhat = 0.5;` trước `run`.

**Các lựa chọn của máy phát** (đặt trước `run`; script tự xoá sau mỗi lần chạy, chạy trơn là về mặc định QPSK):

| Lựa chọn | Tác dụng | Phải đổi ở bên Ubuntu và bên thu |
|---|---|---|
| `modOrder = 16; hauTo = '_16qam';` | Bộ 16QAM riêng, không đè bộ QPSK (H3) | `--tx tx0_16qam.dat tx1_16qam.dat`; trên Windows `tenRef = 'mimo_ref_16qam.mat';` |
| `gPhat = 0.85; soLanPAPR = 2;` | Giảm PAPR rồi phát mạnh hơn (H2). Cả nhóm quyết trước khi dùng | Không |
| `maKenh = true;` | Mã LDPC tốc độ 0,5 (H4). `thu_mimo.m` tự giải mã, in BER sau giải mã | Không |

Nên chạy bộ QPSK mặc định trước. Đổi lựa chọn nào cũng phải chép lại hai file `.dat` sang Ubuntu và giữ đúng file `mimo_ref*.mat` đi kèm.

**Ba file đi thành bộ.** Bit phát cố định (seed 1), nên chạy lại với cùng thiết lập cho ra đúng bộ cũ. Nhưng khi đổi `modOrder` hoặc sửa code máy phát, phải chép lại cả hai file `.dat` sang Ubuntu và giữ `mimo_ref.mat` mới. Dùng lẫn bit của hai bộ khác nhau thì BER khoảng 0,5.

Với bộ QPSK mặc định, `tx.dat`, `tx0.dat`, `tx1.dat` được phép đưa lên git, nên sau khi đã commit và push chỉ cần `git pull` trên Ubuntu. File thu `rx*.dat` bị git chặn, phải chép bằng USB hoặc mạng.

## 4. Ubuntu: chuẩn bị mỗi lần mở máy

```bash
source ~/apps/GNU/radioconda/bin/activate
cd ~/Documents/ET4240E_TTVT/github/Nguyen-Minh-Nhat
git pull
```

Tăng bộ đệm mạng, chỉ làm một lần. Thiếu bước này dễ mất mẫu:

```bash
printf "net.core.rmem_max=50000000\nnet.core.wmem_max=2500000\n" | sudo tee /etc/sysctl.d/90-usrp.conf && sudo sysctl --system
```

## 5. Chạy thử bằng bo giả (không cần bo)

**5.1.** Trên Ubuntu, chạy test:

```bash
python -m unittest 04_kiem-thu/test_phat_thu_mimo.py
```

Phải thấy `Ran 12 tests` và `OK`, **không có** chữ `skipped`. Có `skipped=3` nghĩa là đang dùng sai python, chưa bật radioconda.

**5.2.** Tạo hai file thu giả:

```bash
python 03_phan-cung-usrp/phat_thu_mimo.py --gia
```

**5.3.** Chép `rx0.dat`, `rx1.dat` về Windows, rồi chạy:

```matlab
run('07_lo-trinh-5-buoc/buoc-4_usrp-cap/thu_mimo.m')
```

**Đạt khi:** BER = 0 ở cả hai luồng, `cond(H)` khoảng 2,6, mọi slot đều tốt. Chưa đạt thì **dừng ở đây**, chưa lên bo.

## 6. Kiểm từng bo

### 6.1. Sóng sin qua cáp (bước A1)

Làm riêng từng bo, chưa nối cáp MIMO. Mục đích: biết RF1, RF2 ứng với subdev nào.

1. Nối **RF1 → suy hao 30 dB → RF2**. Cắm Ethernet và nguồn.
2. Kiểm kết nối: `uhd_find_devices` phải thấy bo.
3. Mở GNU Radio Companion bằng lệnh `gnu`, dựng **một** flowgraph gồm cả phát và thu (hai chương trình riêng không dùng chung một bo được):

| Khối | Thông số |
|---|---|
| Signal Source | Cosine, 100 kHz, biên độ 0.1, samp_rate 1e6 |
| UHD: USRP Sink | Nối từ Signal Source. Center Freq `144e6`, Subdev `A:A`, samp_rate 1e6, Gain 0, Antenna để trống |
| UHD: USRP Source | Center Freq `44e6`, Subdev `A:A`, samp_rate 1e6, Gain 0, Antenna để trống |
| QT GUI Frequency Sink | Nối từ USRP Source, Bandwidth 1e6 |

4. Chạy. **Đạt khi** thấy vạch rõ ở +100 kHz, và vạch mất khi đặt biên độ về 0.
5. Không thấy vạch: thử lần lượt `A:A`, `A:B` ở bên phát và bên thu (4 tổ hợp). Vẫn không thấy thì RF1, RF2 có thể không nối như giả định; dừng lại và kiểm dây bên trong vỏ.
6. **Ghi lại** subdev đúng của từng bo vào `03_phan-cung-usrp/cau-hinh/thong-so-bo-n210.md`.

Script mặc định `A:A` cho cả hai phía. Khác thì thêm vào mọi lệnh bên dưới, ví dụ `--tx-subdev A:B --rx-subdev A:A`. Script dùng chung một giá trị cho cả hai bo, nên hai bo phải đấu dây giống nhau.

### 6.2. Đổi IP bo 2 (bước A2)

Hai bo đang cùng IP `192.168.10.2`. Chỉ cắm **riêng bo 2**, rồi:

```bash
uhd_usrp_probe --args addr=192.168.10.2
```

Lưu kết quả và kiểm số serial: bo 1 là 320AFE1, nên phải thấy **số khác**. Nếu đúng là bo 2, đổi IP:

```bash
~/apps/GNU/radioconda/lib/uhd/utils/usrp_burn_mb_eeprom --args="addr=192.168.10.2" --values="ip-addr=192.168.10.3"
```

Tắt nguồn rồi bật lại, kiểm bằng `ping -c 3 192.168.10.3`.

### 6.3. Nối hai bo

| Cổng | Bo 1 (192.168.10.2) | Bo 2 (192.168.10.3) |
|---|---|---|
| RF1 | Anten phát 1 | Anten phát 2 |
| RF2 | Anten thu 1 | Anten thu 2 |
| MIMO EXPANSION | Cáp MIMO | Cáp MIMO |
| GB ETHERNET | Máy Ubuntu | Để trống |

Tắt nguồn cả hai bo khi cắm cáp MIMO. Bật lại rồi kiểm:

```bash
uhd_find_devices
ping -c 3 192.168.10.2
ping -c 3 192.168.10.3
```

**Đạt khi** cả hai địa chỉ đều trả lời.

### 6.4. Sóng sin qua anten (bước A3)

Như 6.1 nhưng thay cáp bằng hai anten, bắt đầu ở 20–30 cm rồi xa dần. **Đạt khi** vạch cao hơn nền ≥ 20 dB. Ghi lại khoảng cách xa nhất còn đạt.

## 7. SISO từng bo qua anten (bước C1)

```bash
python 03_phan-cung-usrp/phat_thu_mimo.py --addr 192.168.10.2 --tx tx.dat --rx rx.dat
```

Chép `rx.dat` về Windows, chạy `thu_file.m`. **Đạt khi EVM < 15%.**
Làm lại với bo 2: đổi `--addr 192.168.10.3` và `--rx rx_bo2.dat`. Trên Windows gõ `tenFile = 'rx_bo2.dat';` trước khi `run`.

Chỉ tăng biên độ (0,2 rồi 0,4...) khi tín hiệu yếu và chưa chạm biên ADC. Không dùng "SNR thô" của `kiem_rx.py` với các file này, vì bản ghi không còn đoạn lặng để đo nền nhiễu.

## 8. MIMO 2x2 (bước C2, C3)

**8.1. Đặt anten.** Lần đầu: anten thu 1 gần anten phát 1, anten thu 2 gần anten phát 2; hai cặp cách nhau khoảng 1 m. Đo và ghi lại khoảng cách.

**8.2. Phát và thu:**

```bash
python 03_phan-cung-usrp/phat_thu_mimo.py
```

Script tự làm: kiểm file → nối hai bo → đợi bo 2 khoá nhịp → đặt giờ → cùng phát, 0,1 s sau cùng thu → dừng khi đủ 1 000 000 mẫu mỗi bo. Bo 2 không khoá nhịp thì script thoát và **không phát**.

Nhìn terminal: có chữ `O`, `U`, `D` hoặc `L` là mất mẫu hoặc trễ giờ, phải ghi lại.

**8.3.** Chép `rx0.dat` và `rx1.dat` của **cùng một lần ghi** về Windows, chạy `thu_mimo.m`.

## 9. Đọc kết quả của `thu_mimo.m`

Ví dụ từ **mô phỏng** (SNR 28 dB, không phải số đo từ bo):

```
rx0.dat: 326121 mẫu, RMS 0.0150, chạm biên ADC 0.000%
rx1.dat: 326121 mẫu, RMS 0.0144, chạm biên ADC 0.000%
Slot  1: lỗi    0 |    0 bit / 7488, EVM   8.0 |   7.6%, cond(H) 2.6, SNR 28.1 | 27.8 dB
...
Luồng 1: BER 0.00e+00, EVM trung bình 8.0% (đạt khi < 15%)
Luồng 2: BER 0.00e+00, EVM trung bình 7.8% (đạt khi < 15%)
Biên độ kênh (dB so với đường mạnh nhất), hàng = anten thu, cột = anten phát:
     0.0   -6.0
    -8.0   -0.0
```

Số bên trái dấu `|` là của luồng 1 (riêng SNR: anten thu 1), bên phải là luồng 2 (anten thu 2).

| Số | Ý nghĩa | Mức cần |
|---|---|---|
| Chạm biên ADC | Tín hiệu vào quá mạnh | < 0,1% |
| `cond(H)` | Hai luồng dễ tách hay không, gần 1 là tốt | Càng nhỏ càng tốt, < 10 |
| SNR | Tín hiệu so với nhiễu. Trên bo có thể cao hơn thật 1–2 dB | Xem bảng dưới |
| EVM | Điểm chòm sao lệch bao nhiêu | **< 15% ở cả hai luồng** |
| Biên độ kênh, hai số ngoài đường chéo | Hai luồng trộn vào nhau nhiều hay ít | Xem ghi chú |

**SNR cần để đạt EVM 15%** (mô phỏng, kênh phẳng):

| `cond(H)` | 1 | 2,63 | 5 | 10 |
|---|---|---|---|---|
| SNR cần | 18,8 dB | 22,4 dB | 27,2 dB | 32,9 dB |

**Ghi chú về biên độ kênh:** nếu hai số ngoài đường chéo rất nhỏ (ví dụ −30 dB), hai luồng gần như không trộn vào nhau. Khi đó hệ giống hai đường SISO song song, chưa cho thấy máy thu tách được luồng. Hãy đặt các anten gần nhau hơn rồi đo lại.

Chòm sao lưu ở `06_ket-qua/hinh/buoc4_chom-sao-mimo.png`. QPSK đúng thì thấy 4 cụm điểm rõ ở mỗi luồng.

Đọc bản ghi khác: `tenFile = {'rx0_lan2.dat', 'rx1_lan2.dat'};` rồi `run`. Trước khi đo nhiều lần, gõ `clear` để không dùng nhầm biến cũ.

## 10. Gặp lỗi thì làm gì

| Dấu hiệu | Nguyên nhân có thể | Cách xử lý |
|---|---|---|
| `No devices found` | Chưa có link mạng, sai IP, bo chưa có nguồn | Kiểm đèn cổng mạng, `ping`, `nmcli con up usrp` |
| `Bo 2 không khoá nhịp` | Cáp MIMO lỏng hoặc sai loại | Tắt nguồn, cắm lại cáp MIMO, bật lại |
| `Không có file phát` | Chưa chép hoặc chưa `git pull` | Kiểm `05_du-lieu/iq-tho/` |
| `Các file phát dài khác nhau` | Hai file từ hai lần tạo khác nhau | Tạo lại cả bộ (mục 3) |
| Có `U`, `O`, `D` trên terminal | Mất mẫu | Tăng bộ đệm mạng (mục 4), giảm `--nsamp` |
| `Không tìm được khung nào` | Không có tín hiệu: sai subdev, sai tần số, quá yếu | Quay lại sóng sin 6.1, 6.4 |
| Cảnh báo `ADC bão hoà` | Tín hiệu vào quá mạnh | Giảm `--bien-do`, hoặc đặt anten xa hơn |
| BER khoảng 0,5 nhưng SNR cao | `mimo_ref.mat` không cùng bộ với file đã phát | Tạo lại cả bộ, chép lại hai file `.dat` (mục 3) |
| Bảng biên độ kênh có số lớn nằm ngoài đường chéo | Tráo hai bo, hai file hoặc hai anten. BER vẫn đúng, vì DMRS cho biết luồng nào là luồng nào | Kiểm dây: bo 1 phát `tx0.dat`, ghi `rx0.dat` |
| EVM xấu ở cả hai luồng, SNR và `cond(H)` đều tốt | Hai file thu lệch nhau quá 3 mẫu | Kiểm cáp MIMO; không ghép file của hai lần ghi |
| `cond(H)` ≥ 10 | Hai luồng quá giống nhau | Giãn anten, đổi vị trí, đặt một cặp đứng một cặp nằm |
| SNR thấp | Tín hiệu yếu | Đặt anten gần hơn, tăng `--bien-do` từng nấc |

## 11. Ghi lại sau mỗi lần đo

Không có các số này thì không dùng kết quả cho báo cáo được:

| Ngày giờ | Cách đặt anten, khoảng cách | `--bien-do` | Điều chế | SNR 1 / 2 | `cond(H)` | EVM 1 / 2 | BER 1 / 2 | Tên file thu |
|---|---|---|---|---|---|---|---|---|
| | | | | | | | | |

Đổi tên `rx0.dat`, `rx1.dat` sau mỗi lần đo, vì lần chạy sau sẽ ghi đè.

## 12. Tự thử để hiểu (không cần bo)

Các bài đều chạy trên máy Windows. Tín hiệu lấy từ `tx0.dat`, `tx1.dat`, qua H = [0.5 0.25; 0.2 0.5], SNR khoảng 27 dB. Dán đoạn chuẩn bị này vào MATLAB ở thư mục `Project`:

```matlab
startup; rng(21); d = '05_du-lieu/iq-tho/';  r = load([d 'mimo_ref.mat']);
x = 0.1 * [docFileIQ([d 'tx0.dat']) docFileIQ([d 'tx1.dat'])];  x = x(76924:end, :);
H = [.5 .25; .2 .5];
thu = @(tx) tx*H.' + 0.9e-3/sqrt(2)*complex(randn(size(tx)), randn(size(tx)));
kq = giaiDong(thu(x), r.p, r.bits);  mean(kq.nLoi, 2)/7488, 100*mean(kq.evm, 2)
```
Kết quả gốc: 19 slot, BER = 0 cả hai luồng, EVM 9,3% và 8,9%, `cond(H)` 2,6.

**Bài 1 – Tráo hai file phát.** Thay `thu(x)` bằng `thu(x(:, [2 1]))`. BER có hỏng không?
> **Đáp án** (đã chạy): không, BER vẫn = 0, EVM 9,0% và 9,3%. DMRS đi kèm từng luồng nên máy thu vẫn nhận ra luồng nào là luồng nào. Chỉ `kq.H` bị đổi cột: số lớn chuyển ra ngoài đường chéo.

**Bài 2 – Dùng sai `mimo_ref.mat`.** Thay `r.bits` bằng `randi([0 1], size(r.bits))`.
> **Đáp án** (đã chạy): BER 0,49 và 0,51, nhưng SNR vẫn 27 dB, `cond(H)` vẫn 2,6. Đường truyền tốt, chỉ bản đối chiếu sai.

**Bài 3 – Hai bo cùng phát `tx0.dat`.** Dùng `thu(x(:, [1 1]))`.
> **Đáp án** (đã chạy): `cond(H)` tăng lên 86, luồng 2 BER 0,50. Không có DMRS của luồng 2 nên máy thu thấy luồng đó gần như không tồn tại (yếu hơn 34 dB).

**Bài 4 – Ghép file của hai lần ghi.** `y = thu(x);` rồi giải `[y(1:end-500, 1), y(501:end, 2)]` (lệch 500 mẫu).
> **Đáp án** (đã chạy): BER 0,29 và 0,47. `cond(H)` vẫn 2,8, nên chỉ nhìn `cond(H)` không phát hiện được lỗi này.

**Bài 5 – Hai bo không chung nhịp.** Nhân cột 2 với `exp(1j*2*pi*f*(0:size(x,1)-1).'/r.p.fs)`, thử f = 100 rồi 500 Hz.
> **Đáp án** (đã chạy): 100 Hz: BER = 0 nhưng EVM 16,8%, đã trượt ngưỡng 15%. 500 Hz: BER 0,22 và 0,17. Dao động N210 sai số khoảng 2,5 ppm, tức tới 360 Hz mỗi bo ở 144 MHz, nên bắt buộc phải có cáp MIMO.
