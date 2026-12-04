# Hướng dẫn chạy mô phỏng bước 1

Đã chạy thử ngày 04/12/2026 trên MATLAB R2025a: 16/16 test qua, BER = 0 cho cả QPSK và 16QAM.

## 0. Đọc tài liệu này thế nào

- **Mới bắt đầu:** đọc lần lượt từ phần 1 đến hết.
- **Chỉ cần chạy:** nhảy tới phần 3.
- **Muốn hiểu từng dòng code:** đọc file [GIAI-THICH-CODE.md](GIAI-THICH-CODE.md).

---

## 1. Bước 1 làm gì và vì sao làm trước

Bước 1 dựng máy phát và máy thu 5G NR, rồi **nối thẳng** chúng với nhau, không có nhiễu và không có kênh truyền:

```
bit ─► [MÁY PHÁT: QAM → lưới → OFDM] ─► tín hiệu ═(nối thẳng)═► [MÁY THU: OFDM⁻¹ → lưới⁻¹ → QAM⁻¹] ─► bit
```

**Câu hỏi bước 1 trả lời:** máy thu có làm ngược **chính xác** máy phát không?
- Nếu có, bit thu được giống hệt bit phát và **BER = 0**.
- Nếu BER khác 0 khi không có nhiễu, chắc chắn code sai. Phải sửa xong mới sang bước 2.

**Vì sao không làm thẳng với nhiễu:** khi có nhiễu, BER luôn lớn hơn 0. Lúc đó không phân biệt được lỗi do nhiễu hay lỗi do code. Bước 1 loại trừ khả năng code sai trước.

---

## 2. Các file của bước 1 nằm ở đâu, để làm gì

Thư mục gốc project trên máy Nhật là `E:\HUST\ET4240E - Truyen Thong Vo Tuyen\Project`. Trên GitHub, đó là gốc của repo `5g-mimo-ofdm-usrp`.

### File code (giải thích chi tiết trong [GIAI-THICH-CODE.md](GIAI-THICH-CODE.md))

| File | Để làm gì |
|---|---|
| `startup.m` | Báo MATLAB các thư mục chứa hàm, để gọi hàm ở đâu cũng được |
| `02_mo-phong/tham-so/nrParams.m` | Chứa mọi con số của hệ thống: FFT 512, 288 sóng mang con, 14 symbol, độ dài CP, QPSK hay 16QAM |
| `02_mo-phong/may-phat/qamMod.m` | Biến bit thành điểm trên chòm sao (số phức) |
| `02_mo-phong/may-phat/taoLuoi.m` | Xếp các điểm lên lưới 288 tần số × 14 thời điểm |
| `02_mo-phong/may-phat/ofdmMod.m` | Biến lưới thành tín hiệu theo thời gian (IFFT + thêm CP) – thứ bo USRP sẽ phát |
| `02_mo-phong/may-thu/ofdmDemod.m` | Ngược `ofdmMod`: bỏ CP + FFT, lấy lại lưới |
| `02_mo-phong/may-thu/layLuoi.m` | Ngược `taoLuoi`: lưới → dãy điểm |
| `02_mo-phong/may-thu/qamDemod.m` | Ngược `qamMod`: điểm → bit |

### File chạy (trong `07_lo-trinh-5-buoc/buoc-1_mo-phong-thuan/`)

Thư mục bước chỉ chứa **code MATLAB**. Mọi tài liệu nằm riêng trong thư mục con `tai-lieu/`.

| File | Để làm gì |
|---|---|
| `chay_buoc1.m` | **Script chính.** Nối 6 hàm trên, chạy QPSK và 16QAM, in BER, vẽ và lưu 3 hình kết quả |
| `ve_hinh_minh_hoa.m` | Vẽ 7 hình minh hoạ cho tài liệu giải thích. Không phải mô phỏng |

### Tài liệu (trong `buoc-1_mo-phong-thuan/tai-lieu/`)

| File | Để làm gì |
|---|---|
| `HUONG-DAN-CHAY.md` / `.pdf` | Tài liệu này |
| `GIAI-THICH-CODE.md` / `.pdf` | Giải thích từng file code |
| `GIAI-THICH-HINH.md` / `.pdf` | Giải thích 3 hình kết quả và 7 hình minh hoạ |
| `GIAI-THICH-TEST.md` / `.pdf` | Giải thích chi tiết 16 test và thí nghiệm cài lỗi |
| `hinh-minh-hoa/` | 7 hình minh hoạ do `ve_hinh_minh_hoa.m` tạo |

### File test và kết quả

| File | Để làm gì |
|---|---|
| `04_kiem-thu/testplan_buoc1.md` | Danh sách các yêu cầu cần kiểm tra, viết từ chuẩn 5G trước khi viết code |
| `04_kiem-thu/test_*.m` | 5 file test, tổng cộng 16 test (giải thích ở phần 4) |
| `06_ket-qua/hinh/buoc1_*.png` | 3 hình kết quả do `chay_buoc1.m` tạo (giải thích ở phần 5) |

---

## 3. Cách chạy

### 3.1. Cần có

- MATLAB (đã thử với R2025a) và **Communications Toolbox**, vì code dùng `qammod`/`qamdemod`.
- Kiểm tra bằng lệnh `ver` trong MATLAB: phải thấy dòng "Communications Toolbox".

### 3.2. Chạy trong giao diện MATLAB

1. Mở MATLAB.
2. Chuyển tới thư mục gốc project, bằng ô Current Folder hoặc gõ:
   ```matlab
   cd 'E:\HUST\ET4240E - Truyen Thong Vo Tuyen\Project'
   ```
3. Nạp path:
   ```matlab
   startup
   ```
   Thấy dòng `Project path da nap: ...` là được.
4. Chạy test:
   ```matlab
   runtests('04_kiem-thu')
   ```
   Kết quả đúng: `16 Passed, 0 Failed, 0 Incomplete`.
5. Chạy mô phỏng:
   ```matlab
   run('07_lo-trinh-5-buoc/buoc-1_mo-phong-thuan/chay_buoc1.m')
   ```
   Hoặc mở file `chay_buoc1.m` rồi bấm **Run** (F5).
6. (Không bắt buộc) Vẽ lại hình minh hoạ:
   ```matlab
   run('07_lo-trinh-5-buoc/buoc-1_mo-phong-thuan/ve_hinh_minh_hoa.m')
   ```

**Lưu ý:** gõ `chay_buoc1` trực tiếp sẽ báo lỗi `Unrecognized function or variable 'chay_buoc1'`. Lý do là `startup.m` chưa nạp thư mục `07_lo-trinh-5-buoc/`. Hãy dùng `run(...)` hoặc nút Run như trên.

### 3.3. Chạy từ PowerShell (không mở giao diện)

```powershell
cd 'E:\HUST\ET4240E - Truyen Thong Vo Tuyen\Project'
& 'D:\APP\MATLAB\R2025a\R2025a\bin\matlab.exe' -batch "startup; runtests('04_kiem-thu'); run('07_lo-trinh-5-buoc/buoc-1_mo-phong-thuan/chay_buoc1.m')"
```

- Đường dẫn `matlab.exe` ở trên là của máy Nhật. Máy khác phải sửa lại cho đúng.
- Chữ tiếng Việt trong cửa sổ PowerShell có thể hiển thị lỗi. Điều này không ảnh hưởng kết quả.

---

## 4. Test: kiểm tra cái gì, vì sao tin được

Giải thích chi tiết từng test, kèm thí nghiệm cài lỗi để chứng minh test có tác dụng: [GIAI-THICH-TEST.md](GIAI-THICH-TEST.md).

### 4.1. Test là gì

Test là một đoạn code **tự kiểm tra** code khác. Ví dụ "điều chế QAM rồi giải điều chế thì phải ra đúng bit ban đầu". Chạy `runtests` thì MATLAB chạy hết các test và báo cái nào qua (Passed), cái nào hỏng (Failed).

**Vì sao viết test trước code:** test được viết từ **yêu cầu của chuẩn 5G**, ví dụ "1 slot phải dài 1 ms", chứ không viết từ code. Nhờ vậy test không bị "uốn" theo code. Code sai thì test bắt được.

### 4.2. Danh sách 16 test

Mã trong cột đầu (P1, Q1, ...) khớp với file `04_kiem-thu/testplan_buoc1.md`.

| Mã | Test (file/hàm) | Kiểm tra điều gì | Nếu fail nghĩa là |
|---|---|---|---|
| P1 | `test_nrParams/testNumerology` | 15 kHz, FFT 512, 7.68 MS/s | Sai numerology 5G |
| P2 | `test_nrParams/testSoSongMangCon` | 288 sóng mang con, ít hơn 512 | Sai số PRB |
| P3 | `test_nrParams/testCP` | 14 CP; symbol 1 và 8 dài 40, còn lại 36 | Sai độ dài CP theo chuẩn |
| P4 | `test_nrParams/testDoDaiSlot` | 1 slot = 7680 mẫu = 1 ms | Tổng CP hoặc FFT sai |
| P5 | `test_nrParams/testChiSoSongMangCon` | 288 vị trí khác nhau, không dùng ô DC | Đặt dữ liệu sai chỗ hoặc trùng ô |
| Q1 | `test_qam/testKhuHoi` | QAM rồi giải QAM ra đúng bit | Cặp điều chế không ngược nhau |
| Q2 | `test_qam/testCongSuat` | Công suất trung bình = 1 | Quên chuẩn hoá, SNR ở bước 2 sẽ sai |
| Q3 | `test_qam/testSoDiem` | QPSK có 4 điểm, 16QAM có 16 điểm | Sai bậc điều chế |
| L1 | `test_luoi/testKhuHoi` | Xếp lưới rồi lấy lại ra đúng; lưới 288 × 14 | Sai thứ tự xếp |
| L2 | `test_luoi/testSaiSoKyHieu` | Thiếu ký hiệu thì báo lỗi | Mất kiểm tra đầu vào |
| O1 | `test_ofdm/testKhuHoi` | OFDM rồi giải OFDM ra đúng lưới | IFFT/FFT hoặc CP sai |
| O2 | `test_ofdm/testDoDai` | Tín hiệu dài 7680 mẫu | Thêm CP sai |
| O3 | `test_ofdm/testCP` | CP đúng bằng đoạn cuối symbol | Chép CP sai đoạn |
| O4 | `test_ofdm/testCongSuat` | Năng lượng giữ nguyên qua IFFT | Sai hệ số `sqrt(Nfft)` |
| O5 | `test_ofdm/testViTriPho` | Ngoài 288 ô dữ liệu thì phổ bằng 0 | Dữ liệu rơi vào ô DC hoặc dải bảo vệ |
| E1 | `test_chuoi_buoc1/testBERbangKhong` | Cả chuỗi cho BER = 0, cả QPSK và 16QAM | Có chỗ sai trong chuỗi |

### 4.3. Đọc kết quả `runtests`

```
Totals:
   16 Passed, 0 Failed, 0 Incomplete.
```
- **Passed:** test qua.
- **Failed:** test hỏng. MATLAB in tên test, giá trị mong đợi (Expected) và giá trị thực tế (Actual). Dùng mã test để tra bảng trên.
- **Incomplete:** test không chạy được đến cuối, thường do code báo lỗi giữa chừng.

---

## 5. Kết quả và giải thích từng hình

### 5.1. Kết quả in ra Command Window

```
QPSK  : 8064 bit, 0 bit sai, BER = 0
16QAM : 16128 bit, 0 bit sai, BER = 0
```

- **8064 bit** = 288 sóng mang con × 14 symbol × 2 bit (QPSK). Đây đúng bằng số bit vừa đủ một slot.
- 16QAM chở 4 bit mỗi điểm nên có **16128 bit**.
- **0 bit sai, BER = 0:** máy thu làm ngược đúng máy phát. **Đây là điều kiện đạt của bước 1.**

### 5.2. Hình chòm sao QPSK – `06_ket-qua/hinh/buoc1_chom-sao_qpsk.png`

![Chòm sao QPSK](../../../06_ket-qua/hinh/buoc1_chom-sao_qpsk.png)

- **Hình gì:** mỗi chấm là một điểm QAM **máy thu nhận được**. Có 4032 chấm. Trục ngang là phần thực (I), trục dọc là phần ảo (Q).
- **Phải thấy:** đúng **4 chấm nhỏ, gọn** tại (±0.71, ±0.71).
- **Vì sao chỉ thấy 4 chấm dù có 4032 điểm:** không có nhiễu, nên mọi điểm thu được nằm **chồng đúng** lên 1 trong 4 vị trí của chòm sao QPSK.
- **Vì sao là 0.71:** chuẩn hoá công suất bằng 1, nên mỗi điểm cách tâm 1, tức 0.71² + 0.71² = 1.
- **Nếu sai sẽ thấy gì** (để nhận ra ở các bước sau):

  | Hình thấy được | Nguyên nhân thường gặp |
  |---|---|
  | Mỗi chấm thành một **đám mây tròn** | Có nhiễu (bước 2). Đám mây càng to thì SNR càng thấp |
  | Các chấm **xoay thành vòng tròn** | Lệch tần số (CFO) chưa bù |
  | Cả chòm sao **xoay một góc cố định** | Lệch pha do kênh, chưa cân bằng |
  | Chấm **lộn xộn khắp nơi** | Đồng bộ sai: bắt đầu FFT sai vị trí |

- **Câu dùng cho báo cáo:** "Với kênh lý tưởng, chòm sao thu được gồm 4 điểm trùng khít vị trí chuẩn của QPSK, BER = 0. Điều này xác nhận chuỗi phát–thu được cài đặt đúng."

### 5.3. Hình chòm sao 16QAM – `06_ket-qua/hinh/buoc1_chom-sao_16qam.png`

![Chòm sao 16QAM](../../../06_ket-qua/hinh/buoc1_chom-sao_16qam.png)

- **Phải thấy:** đúng **16 chấm** xếp thành lưới 4 × 4, các toạ độ là ±0.32 và ±0.95.
- **Ý nghĩa:** giống QPSK, nhưng 16QAM chở gấp đôi số bit trên mỗi điểm.
- **Điểm cần nhớ cho bước 2:** các chấm 16QAM **gần nhau hơn** QPSK (cách nhau 0.63, so với 1.41 của QPSK). Vì thế cùng một mức nhiễu, 16QAM sẽ sai nhiều hơn. Đây là đánh đổi giữa tốc độ và độ bền.

### 5.4. Hình phổ – `06_ket-qua/hinh/buoc1_pho.png`

![Phổ tín hiệu](../../../06_ket-qua/hinh/buoc1_pho.png)

- **Hình gì:** độ lớn của tín hiệu ở mỗi tần số, tính bằng FFT của cả 7680 mẫu trong 1 slot. Trục ngang là tần số so với tâm (MHz), trục dọc là biên độ (dB).
- **Phải thấy:**
  1. **Một khối cao, phẳng** từ khoảng −2.16 đến +2.16 MHz, ở mức khoảng 30–45 dB. Đây là 288 sóng mang con × 15 kHz = 4.32 MHz. Khối có độ rộng đúng như vậy chứng tỏ dữ liệu được đặt đúng chỗ.
  2. **Hai bên thấp hơn khoảng 30 dB**, kéo tới ±3.84 MHz (= fs/2). Đây là dải bảo vệ: không có dữ liệu.
  3. Khối nhìn "lởm chởm" là bình thường, vì mỗi sóng mang con mang một giá trị QAM ngẫu nhiên.
- **Vì sao dải bảo vệ không bằng 0 (−∞ dB):** mỗi symbol OFDM bị "cắt" đột ngột ở chỗ nối giữa symbol này và symbol sau. Chỗ cắt này làm năng lượng rò ra hai bên, gọi là rò phổ (spectral leakage). Hệ thống 5G thật dùng lọc hoặc cửa sổ hoá để giảm rò. Bước 1 chưa làm việc này, vì nó không ảnh hưởng BER.
- **Ô DC:** chỉ 1 ô trong số 7680 ô tần số của hình, quá hẹp nên không nhìn thấy trên hình này. Xem hình minh hoạ 3 trong [GIAI-THICH-CODE.md](GIAI-THICH-CODE.md).
- **Dùng ở bước 4:** khi chạy bo thật, phổ thu được phải có cùng hình dạng này. Nếu khối lệch khỏi tâm thì có CFO. Nếu có vạch nhô lên ở giữa thì đó là rò DC của bo.

**Ghi chú:** các hình kết quả luôn có nền trắng (`'Theme', 'light'` trong `chay_buoc1.m`) để in vào báo cáo, bất kể giao diện MATLAB của máy đang sáng hay tối.

---

## 6. Tự thử để hiểu (có đáp án)

Sửa trong `chay_buoc1.m`, chạy lại, quan sát kết quả. Thử xong nhớ **sửa trả lại** như cũ.

**Bài 1 – Thêm nhiễu.** Thay `rx = tx;` bằng:
```matlab
rx = awgn(tx, 10, 'measured');     % SNR = 10 dB
```
> **Đáp án** (đã chạy thử): chòm sao QPSK thành 4 đám mây nhưng vẫn tách rời, BER = 0. Chòm sao 16QAM có các đám mây chạm vào nhau, BER ≈ 2 × 10⁻². Thử với SNR = 20 dB thì cả hai lại gọn. Đây chính là bước 2.

**Bài 2 – Lệch thời gian.** Thay `rx = tx;` bằng:
```matlab
rx = [zeros(5,1); tx(1:end-5)];    % tín hiệu đến muộn 5 mẫu
```
> **Đáp án** (đã chạy thử): BER ≈ 0.47 với QPSK và ≈ 0.41 với 16QAM, tức gần như đoán bừa. Chòm sao trải thành **vòng tròn**. Lý do: 5 mẫu trễ vẫn nằm trong CP nên không bị ISI, nhưng làm mỗi sóng mang con quay một góc 2π·5·k/512, tỉ lệ với vị trí k của nó. Ở rìa băng (k = ±144), góc này lên tới khoảng ±2.8 rad, gần nửa vòng. Không gì sửa góc quay này nên bit sai hàng loạt. Bước 2 sẽ dùng **đồng bộ** và **ước lượng kênh bằng DMRS** để đo và bù góc quay. Bài này cho thấy vì sao không thể bỏ qua hai khối đó.

**Bài 3 – Đổi băng thông.** Trong `nrParams.m`, đổi `p.nPRB = 24;` thành `p.nPRB = 12;`.
> **Đáp án:** phổ hẹp còn một nửa (±1.08 MHz), BER vẫn bằng 0. Test P2 **fail** vì yêu cầu vẫn là 288 sóng mang con. Đây là ví dụ test bắt được thay đổi ngoài ý muốn.

---

## 7. Lỗi thường gặp

| Thông báo | Nguyên nhân | Cách xử lý |
|---|---|---|
| `Unrecognized function or variable 'nrParams'` | Chưa chạy `startup` hoặc đang đứng sai thư mục | `cd` về thư mục gốc project rồi chạy `startup` |
| `Unrecognized function or variable 'chay_buoc1'` | Thư mục `07` chưa nằm trong path | Dùng `run('07_lo-trinh-5-buoc/buoc-1_mo-phong-thuan/chay_buoc1.m')` |
| `Unrecognized function or variable 'qammod'` | Thiếu Communications Toolbox | Cài thêm qua Home → Add-Ons |
| Cảnh báo `Name is nonexistent or not a directory: C:\cvx...` | Path cũ của máy (công cụ CVX), không liên quan project | Bỏ qua |
| Cảnh báo `Exported image displays axes toolbar` | Thông báo của MATLAB khi lưu hình | Bỏ qua, hình vẫn đúng |
| Test fail | Code bị sửa sai | Đọc tên test, tra mã ở phần 4.2 |

## 8. Giải thích các hình

Giải thích chi tiết 3 hình kết quả và 7 hình minh hoạ: [GIAI-THICH-HINH.md](GIAI-THICH-HINH.md).
