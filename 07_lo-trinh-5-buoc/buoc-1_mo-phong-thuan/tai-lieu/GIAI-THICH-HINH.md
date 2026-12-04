# Giải thích các hình của bước 1

Hai nhóm hình:

- **Hình kết quả mô phỏng** (`06_ket-qua/hinh/buoc1_*.png`): do `chay_buoc1.m` tạo. Chứng minh bước 1 chạy đúng.
- **Hình minh hoạ** (`tai-lieu/hinh-minh-hoa/h1..h7_*.png`): do `ve_hinh_minh_hoa.m` tạo. Không phải kết quả, chỉ để giải thích khái niệm mà code dùng.

---

## Phần A – Hình kết quả mô phỏng

### A1. `buoc1_chom-sao_qpsk.png` – chòm sao QPSK

![Chòm sao QPSK](../../../06_ket-qua/hinh/buoc1_chom-sao_qpsk.png)

**Hình gì.** Mỗi chấm là 1 ký hiệu máy thu nhận được, vẽ trên mặt phẳng phức: trục ngang **I** (phần thực), trục dọc **Q** (phần ảo).

**Phải thấy.** Đúng 4 chấm gọn ở (±0.707, ±0.707).
- Thực ra có 4032 điểm, chồng khít nhau vì kênh không nhiễu.
- Mỗi chấm chở 2 bit (00, 01, 10, 11).
- 0.707 = 1/√2 để công suất mỗi điểm = 0.707² + 0.707² = 1. Vì sao: ở bước 2, đặt SNR = 10 dB thì nhiễu đúng bằng 1/10 công suất tín hiệu.

**Chứng minh gì.** Máy thu nhận lại **đúng vị trí** điểm máy phát gửi: cặp OFDM phát/thu không làm méo dữ liệu.

**Nếu sai trông thế nào** (sẽ gặp ở các bước sau):

| Hình dạng | Nguyên nhân |
|---|---|
| Mỗi chấm loang thành đám mây tròn | Có nhiễu (bước 2) |
| 4 chấm xoay lệch một góc cố định | Lệch pha của kênh, cần ước lượng kênh |
| Chấm trải thành vòng tròn | Lệch tần số CFO làm điểm xoay liên tục |
| Rải rác, không thành cụm | Đồng bộ sai, cắt khung sai vị trí |

### A2. `buoc1_chom-sao_16qam.png` – chòm sao 16QAM

![Chòm sao 16QAM](../../../06_ket-qua/hinh/buoc1_chom-sao_16qam.png)

**Phải thấy.** 16 chấm lưới 4×4, toạ độ ±0.316 và ±0.949 (= ±1/√10, ±3/√10).
- Mỗi chấm chở **4 bit**, nên 1 slot chở gấp đôi QPSK (16128 so với 8064 bit).
- Đổi lại, chấm **gần nhau hơn**: khoảng cách 2 chấm kề nhau 0.632, còn QPSK là 1.414. Vì vậy 16QAM chịu nhiễu kém hơn: nhiễu dễ đẩy điểm sang chấm bên cạnh.

**Chứng minh gì.** Code đúng cả với điều chế bậc cao.

**Ý cho báo cáo.** QPSK và 16QAM là đánh đổi **tốc độ** và **độ bền với nhiễu**. Bước 2 sẽ đo bằng đường BER. Theo lý thuyết, để đạt cùng một BER, 16QAM cần cao hơn QPSK khoảng **4 dB nếu tính theo Eb/N0** (năng lượng mỗi bit), hay khoảng **7 dB nếu tính theo SNR** (năng lượng mỗi điểm, như `awgn(tx, snr)` trong code). Hai con số khác nhau vì 16QAM chở 4 bit mỗi điểm, còn QPSK chở 2 bit: 10·log10(4/2) ≈ 3 dB.

### A3. `buoc1_pho.png` – phổ tín hiệu OFDM

![Phổ tín hiệu](../../../06_ket-qua/hinh/buoc1_pho.png)

**Hình gì.** Sóng phát ra chiếm tần số nào. Trục ngang: tần số so với tâm (MHz). Trục dọc: độ mạnh (dB).

**Phải thấy.**

| Vùng | Giá trị | Giải thích |
|---|---|---|
| Khối cao từ −2.16 đến +2.16 MHz | ~35–45 dB | 288 sóng mang con × 15 kHz = **4.32 MHz** băng thông |
| Hai bên, ±2.16 đến ±3.84 MHz | thấp hơn ~30 dB | **Dải bảo vệ**: các ô FFT để trống |
| Mép ±3.84 MHz | | = 7.68 / 2, nửa tốc độ lấy mẫu |

**Vì sao đỉnh lởm chởm.** Dữ liệu ngẫu nhiên và chỉ có 1 slot, chưa lấy trung bình. Trung bình nhiều slot sẽ phẳng.

**Vì sao dải bảo vệ không về 0.** Đây là **rò phổ**: mỗi symbol OFDM bị "cắt" đột ngột ở chỗ nối giữa hai symbol, chỗ cắt sinh ra tần số cao lan ra hai bên. Bình thường; hệ thống thật thêm cửa sổ (windowing) hoặc bộ lọc. Trong mô phỏng không ảnh hưởng vì máy thu chỉ đọc các ô dữ liệu; lên bo thật nên lọc để không lấn sang tần số khác.

**Vì sao không thấy lỗ ở DC.** Chỉ 1 trong 512 ô bị bỏ trống, mà ảnh phổ tính trên cả 7680 mẫu nên độ phân giải rất mịn; lỗ quá hẹp và bị rò phổ của sóng mang con bên cạnh lấp. Xem hình minh hoạ H3, H4 để thấy rõ.

**Chứng minh gì.** Tín hiệu nằm **đúng băng thông thiết kế** (4.32 MHz), dữ liệu đặt **đúng vị trí** trong FFT, và vừa trong 7.68 MHz.

### Tóm lại phần A

| Hình | Trả lời câu hỏi |
|---|---|
| Chòm sao QPSK | Bit ra đúng không? Có: 4 chấm khít, BER = 0 |
| Chòm sao 16QAM | Điều chế bậc cao đúng không? Có, và thấy đánh đổi tốc độ / độ bền |
| Phổ | Sóng phát ra đúng tần số không? Có: 4.32 MHz ở giữa, hai bên là dải bảo vệ |

Ba hình này là **mốc chuẩn**. Ở bước 2 (thêm nhiễu) và bước 4–5 (bo thật), đặt hình mới cạnh hình này để thấy kênh truyền làm méo tín hiệu đến đâu.

---

## Phần B – Hình minh hoạ khái niệm

### H1. `h1_chom-sao_qpsk.png` – QPSK, mỗi điểm chở 2 bit

![H1](hinh-minh-hoa/h1_chom-sao_qpsk.png)

**Hình gì.** 4 điểm QPSK, mỗi điểm ghi cặp bit nó đại diện.

**Đọc hình.**
- Bit thứ nhất chọn trái/phải (0 trái, 1 phải); bit thứ hai chọn trên/dưới (0 trên, 1 dưới).
- Đây là **mã Gray**: hai điểm **cạnh nhau** chỉ khác **1 bit** (ví dụ 00 và 10).

**Vì sao cần mã Gray.** Nhiễu thường đẩy điểm sang điểm **ngay cạnh**. Với mã Gray, nhầm như vậy chỉ sai 1 bit thay vì 2, nên BER thấp hơn.

**Liên quan code.** `qamMod.m` lấy 2 bit trả về 1 điểm; `qamDemod.m` tìm điểm chuẩn gần nhất rồi đọc ra 2 bit.

### H2. `h2_chom-sao_16qam.png` – 16QAM, mỗi điểm chở 4 bit

![H2](hinh-minh-hoa/h2_chom-sao_16qam.png)

**Đọc hình.**
- 2 bit đầu chọn cột, 2 bit sau chọn hàng.
- Vẫn là mã Gray: sang điểm kề bên (ngang hoặc dọc) chỉ đổi 1 bit.
- Điểm sát nhau hơn QPSK, vì tổng công suất vẫn bằng 1 nhưng chia cho 16 vị trí.

**Ý chính.** Chở nhiều bit hơn mỗi điểm thì điểm phải xếp dày hơn, nên dễ nhầm hơn khi có nhiễu.

### H3. `h3_vi-tri-song-mang-con.png` – mảng FFT 512 ô chứa gì

![H3](hinh-minh-hoa/h3_vi-tri-song-mang-con.png)

**Hình gì.** Mảng 512 ô đưa vào `ifft`, mỗi ô là một tần số. Màu cho biết ô dùng làm gì.

| Màu | Ô | Ý nghĩa |
|---|---|---|
| Đỏ (vạch mảnh rìa trái) | 1 | **DC** (tần số 0), để trống |
| Xanh trái | 2..145 | 144 sóng mang con **tần số dương** |
| Xám giữa | 146..368 | 223 ô trống = **dải bảo vệ** |
| Xanh phải | 369..512 | 144 sóng mang con **tần số âm** |

Tổng ô trống = 1 ô DC + 223 ô dải bảo vệ = 224 (trên hình ghi gộp "224 ô trống").

**Chỗ dễ khó hiểu: vì sao tần số âm nằm cuối mảng?** Quy ước của FFT: ô 1 là tần số 0, các ô tăng dần theo tần số dương, tới nửa sau thì "quay vòng" về tần số âm. Vì vậy vùng xám ở giữa mảng thực ra là **các tần số cao nhất** (cả âm lẫn dương), không phải giữa băng.

**Vì sao bỏ trống ô DC.** Trên USRP thật, bộ dao động rò vào đúng tần số 0; đặt dữ liệu ở đó sẽ hỏng.

**Vì sao cần dải bảo vệ.** Để tín hiệu không lấn sang kênh bên cạnh, và để bộ lọc trên bo có chỗ cắt bớt.

**Liên quan code.** Hình vẽ đúng biến `p.scIdx` trong `nrParams.m` (danh sách 288 ô xanh).

### H4. `h4_pho-sau-fftshift.png` – cùng mảng, xếp lại như phổ thật

![H4](hinh-minh-hoa/h4_pho-sau-fftshift.png)

**Hình gì.** Mảng H3 sau `fftshift`: xoay nửa sau lên trước để trục tần số chạy từ −3.84 đến +3.84 MHz như phổ bình thường.

**Đọc hình.**
- Vạch xanh chiếm −2.16 đến +2.16 MHz: 288 sóng mang con, cách nhau 15 kHz.
- Vạch đỏ ở 0 MHz: ô DC để trống.
- Hai bên ngoài: dải bảo vệ.

**Ý chính.** H3 là cách **máy tính lưu**, H4 là cách **người nhìn phổ**: cùng một dữ liệu. So H4 với `buoc1_pho.png` sẽ thấy khớp: khối tín hiệu đúng ±2.16 MHz.

### H5. `h5_luoi-tai-nguyen.png` – lưới tài nguyên 288 × 14

![H5](hinh-minh-hoa/h5_luoi-tai-nguyen.png)

**Hình gì.** Lưới 288 hàng (sóng mang con = **tần số**) × 14 cột (symbol OFDM = **thời gian**) = 4032 ô. Màu = **thứ tự** ký hiệu được điền vào.

**Đọc hình.** Màu tăng dần từ dưới lên trong cột 1, rồi mới sang cột 2. Nghĩa là `taoLuoi.m` **điền đầy cột rồi mới sang cột tiếp**: ký hiệu 1..288 vào symbol 1, 289..576 vào symbol 2, và cứ thế.

**Vì sao quan trọng.**
- Mỗi **cột** là 1 symbol OFDM = 1 lần gọi `ifft`.
- Đây là "bản đồ" chuẩn 5G dùng để đặt mọi thứ. Bước 2 sẽ dành một số ô cho **DMRS** (tín hiệu dẫn đường), không chứa dữ liệu.
- `layLuoi.m` ở máy thu đọc **đúng thứ tự này**; đọc sai thứ tự thì bit ra lộn xộn.

### H6. `h6_cyclic-prefix.png` – CP là bản sao đoạn cuối

![H6](hinh-minh-hoa/h6_cyclic-prefix.png)

**Hình gì.** Dạng sóng (phần thực) của symbol OFDM đầu tiên trong miền thời gian: 40 + 512 = 552 mẫu.

**Đọc hình.**
- **Đỏ ở đầu** (40 mẫu) = CP. **Đỏ ở cuối** (40 mẫu) = phần gốc được chép. Hai đoạn **giống hệt nhau**.
- Đường đứt nét đánh dấu chỗ hết CP.
- Phần xám trông như nhiễu, thực ra là tổng của 288 sóng sin, mỗi sóng mang 1 ký hiệu QAM.

**Vì sao cần CP.** Qua không khí, sóng dội vào tường đến muộn hơn (đa đường). "Tiếng vọng" của symbol trước rơi vào phần CP của symbol sau. Máy thu **bỏ CP**, nên 512 mẫu còn lại sạch.

**Vì sao CP là bản sao chứ không phải khoảng trống.** Nhờ là bản sao, tiếng vọng chỉ làm mỗi sóng mang con bị **nhân với một hệ số** (đổi biên độ và pha). Máy thu chỉ cần chia lại cho hệ số đó (cân bằng), làm ở bước 2.

**Liên quan code.** `ofdmMod.m` dòng `[s(end-cp+1:end); s]` dán CP lên đầu; `ofdmDemod.m` bỏ `cpLen` mẫu đầu. Test O3 kiểm tra đúng điều hình này cho thấy.

### H7. `h7_cau-truc-slot.png` – 1 slot = 14 symbol = 1 ms

![H7](hinh-minh-hoa/h7_cau-truc-slot.png)

**Hình gì.** Toàn bộ 7680 mẫu của 1 slot, trải theo thời gian.

**Đọc hình.**
- 14 khối **xanh**, mỗi khối 512 mẫu dữ liệu.
- Trước mỗi khối có vạch **đỏ** = CP. Ở symbol 1 và 8, vạch đỏ dài hơn: 40 mẫu so với 36.
- Tổng: 14 × 512 + 2 × 40 + 12 × 36 = **7680 mẫu**. Ở 7.68 triệu mẫu/giây, đúng **1 ms**.

**Vì sao symbol 1 và 8 có CP dài hơn.** Chuẩn NR cần mỗi nửa ms (0.5 ms) chứa số mẫu tròn. Chỉ dùng CP 36 thì tổng bị thiếu, nên phần dư dồn vào symbol đầu của mỗi nửa ms: symbol 1 và 8.

**Liên quan code.** Biến `p.cpLen` trong `nrParams.m`. Test P3, P4 kiểm tra 40/36 và tổng 7680.

### Các hình minh hoạ nối với nhau thế nào

Đi theo đường dữ liệu trong máy phát:

```
bit --H1/H2--> điểm QAM --H5--> lưới 288x14 --H3/H4--> đặt vào FFT --ifft--> H6 (thêm CP) --> H7 (ghép 14 symbol = 1 slot)
```

Máy thu đi ngược lại đúng từng bước. Đọc hình theo thứ tự này, kèm file `.m` tương ứng, là đọc được toàn bộ code bước 1.

## Tạo lại hình

```matlab
cd 'E:\HUST\ET4240E - Truyen Thong Vo Tuyen\Project'
run('07_lo-trinh-5-buoc/buoc-1_mo-phong-thuan/chay_buoc1.m')        % hình kết quả (phần A)
run('07_lo-trinh-5-buoc/buoc-1_mo-phong-thuan/ve_hinh_minh_hoa.m')  % hình minh hoạ (phần B)
```
