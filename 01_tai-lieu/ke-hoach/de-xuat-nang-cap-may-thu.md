# Việc của Thành: nâng cấp máy thu MIMO 2x2

Người viết: Nhật, 12/12/2026. Thay bản ngày 10/12 (viết cho card 2,45 GHz, một bo, và chuỗi 5G Toolbox; nay không còn đúng; bản cũ xem trong lịch sử git).

**Máy thu hiện tại đã chạy được.** Các việc dưới đây làm nó chịu lỗi tốt hơn, không việc nào chặn lần phát thử đầu tiên.
Mọi số đo trong file này là **mô phỏng**, chưa có số đo từ bo.

## 1. Bối cảnh

- Hệ MIMO 2x2 thật: hai bo N210 phát hai luồng khác nhau cùng lúc, hai bo cùng thu. Xem [KE-HOACH-MIMO-2BO.md](KE-HOACH-MIMO-2BO.md).
- Cả nhóm dùng **chuỗi của Nhật** trong `02_mo-phong/`. Không đưa tín hiệu này vào máy thu `decodeNrRx`: hai chuỗi đặt sóng mang con ở ô DC khác nhau, và chuỗi này không xáo trộn bit.
- Phần Thành đã làm (`tham-chieu-5g-toolbox/`, `03_phan-cung-usrp/thu-phat-file/`) đã xoá khỏi main ngày 21/12/2026; xem lại: `git show 940164c:02_mo-phong/tham-chieu-5g-toolbox/README.md`.

## 2. Đọc code theo thứ tự

| # | File | Làm gì |
|---|---|---|
| 1 | `07_lo-trinh-5-buoc/buoc-4_usrp-cap/thu_mimo.m` | Đọc hai file, gọi máy thu, in kết quả |
| 2 | `02_mo-phong/may-thu/giaiDong.m` | Vòng lặp chính: lấy khung → giải → đo |
| 3 | `layKhungTuDong.m`, `dongBoCFO.m`, `dongBo.m` (cùng thư mục) | Tìm khung, đo và bù CFO |
| 4 | `ofdmDemod.m`, `uocLuongKenh.m` | FFT, ước lượng ma trận kênh 2x2 từ DMRS |
| 5 | `canBang.m`, `buPhaCPE.m` | Tách hai luồng bằng ZF, bù pha |
| 6 | `doSNR.m` | Đo SNR từ các ô FFT trống |
| 7 | `04_kiem-thu/testplan_buoc4c.md`, `testplan_buoc4d.md` | Yêu cầu, giới hạn và kết quả khảo sát |

Chạy thử trước khi sửa, ở thư mục `Project`: `startup; runtests('04_kiem-thu')`, phải qua 126/126.

## 3. Không được tự đổi

Muốn đổi phải báo Nhật và Hưng trước.

| Mục | Giá trị |
|---|---|
| Lưới, DMRS, preamble | Như file của Hưng: 24 PRB, FFT 512, bỏ ô DC, DMRS symbol 3, preamble 548 mẫu ở cả hai anten |
| File vào | `rx0.dat` từ bo 1, `rx1.dat` từ bo 2, `complex64`, **cùng một lần ghi** |
| Kết quả `giaiDong` | `nLoi`, `evm` [nLop x nSlot]; `x`, `condH`, `H`, `snrdB` như hiện tại. Thêm trường mới thì được |
| SISO | `giaiDong` và `thu_file.m` với một anten vẫn phải chạy như cũ |

## 4. Việc phải làm

### T1. Bù lệch giờ giữa hai file thu (làm trước, quan trọng nhất)

**Vì sao:** nếu hai bo bắt đầu ghi lệch nhau, phép tách DMRS sai đi. Đo ở SNR 25 dB, H = [1 0.5; 0.4 1]:

| `rx1` trễ hơn `rx0` (mẫu) | EVM hiện tại, luồng 1 / 2 | EVM sau khi căn lại |
|---|---|---|
| 0 | 11% / 11% | 11,4% / 11,0% |
| 3 | 12% / 12% | 11,4% / 10,9% |
| 10 | 14% / 21% | 11,4% / 10,9% |
| 30 | 35% / 73% | 11,4% / 10,9% |
| 60 | hỏng | 11,5% / 10,9% |
| −30 | 45% / 94% | 11,4% / 10,9% |

**Làm:** hai anten phát cùng một preamble, nên mỗi anten thu tự tìm được vị trí khung. Gọi `dongBo` **riêng cho từng cột** trên đoạn đầu bản ghi, lấy hiệu hai vị trí, cắt bớt đầu của cột đến trễ. Bản thử của Nhật làm đúng như vậy và đo đúng cả 7 mức lệch ở bảng trên.
Viết thành hàm `02_mo-phong/may-thu/canHaiAnten.m`, gọi trong `thu_mimo.m` trước `giaiDong`, và **in ra số mẫu đã bù** để biết hai bo có thật sự đồng bộ không.

**Ba chỗ phải cẩn thận:**
- Hiệu vị trí phải đưa về khoảng ±4114 mẫu (nửa khung), vì hai anten có thể bắt vào hai khung khác nhau.
- `dongBo` chưa bù CFO. Hai bo chung nhịp thì CFO gần 0; để chắc chắn, đo CFO bằng `dongBoCFO` trên cả hai cột rồi bù trước.
- Nếu preamble mất ở một anten thu (H = [1 −1; 1 1]), vị trí của anten đó là sai. Phải phát hiện bằng đỉnh tương quan ở T3, và khi đó **không bù**, chỉ cảnh báo.

**Đạt khi:** lệch từ −60 đến 60 mẫu, EVM không kém quá 0,5 điểm % so với khi không lệch; test R9 (preamble mất ở một anten) vẫn qua.

### T2. Lọc nhiễu cho ước lượng kênh

**Vì sao:** mỗi hệ số kênh hiện chỉ lấy trung bình trên 2 ô DMRS. Kênh trong phòng đổi chậm theo tần số, nên lấy trung bình trên nhiều cặp ô sẽ bớt nhiễu. Đo ở SNR 25 dB:

| Số cặp lấy trung bình | EVM, kênh phẳng | EVM trung vị, TDL-C 100 ns |
|---|---|---|
| 1 (hiện tại) | 11,0% | 17,6% |
| 3 | 9,9% | 15,8% |
| **5** | **9,3%** | **15,1%** |
| 9 | 9,0% | 15,5% |
| 15 | 8,8% | 19,5% |

**Làm:** trong `uocLuongKenh.m`, phần MIMO, lấy trung bình trượt của `hCap` theo tần số **sau khi đã bỏ dốc pha**, trước khi nội suy. Chọn 5 cặp: lợi khoảng 1,4 dB và vẫn an toàn với kênh đa đường. Cửa sổ quá rộng làm hỏng kênh đa đường, như dòng cuối bảng.
Bảng trên lấy từ bản thử nhanh (trung bình trượt sau nội suy), nên số của bản chính thức có thể khác một chút.

**Đạt khi:** EVM kênh phẳng ở SNR 25 dB ≤ 9,6%. Test M5 (không nhiễu, TDL-C, sai số < 0,2%) có thể hỏng vì lọc làm mất một chút chi tiết: nếu hỏng thì báo số đo cho Nhật để cùng quyết, **không tự nới ngưỡng**. Cách tránh: thêm tham số chọn số cặp, mặc định 1.

### T3. Loại slot rác

**Vì sao:** nếu bản ghi có khoảng chỉ có nhiễu, `giaiDong` vẫn cắt ra slot và làm BER sai: bản ghi có một khoảng lặng ở giữa cho 6/45 slot rác. Script hiện tại đã tránh được, nhưng một bo dừng phát giữa chừng thì lại bị.

**Làm:** tính đỉnh tương quan chuẩn hoá với preamble (từ 0 đến 1) và bỏ khung có đỉnh thấp. Đo được khoảng cách rất rộng:

| Trường hợp | Đỉnh tương quan |
|---|---|
| Có khung, SNR 25 / 15 / 10 / 5 dB (nhỏ nhất trong 100 khung) | 1,00 / 0,97 / 0,90 / 0,74 |
| Chỉ có nhiễu (lớn nhất trong 200 đoạn) | 0,018 |

Ngưỡng đề xuất: 0,3. Bảng đo với kênh phẳng và không CFO; phải kiểm thêm với TDL-C và CFO 3 kHz trước khi chốt. In ra số khung đã bỏ, không bỏ âm thầm.

**Đạt khi:** bản ghi 3 vòng file có khoảng lặng: không còn slot rác nào. Ở SNR 10 dB không bỏ nhầm khung nào trong 200 khung.

### T4. Giải mã LDPC (làm cùng Hưng, sau cùng)

**Làm:** tính độ tin cậy từng bit (LLR) thay cho quyết định cứng, rồi dùng `nrDLSCHDecoder`. Thống nhất định dạng với Hưng trước, xem việc H4.

**Đạt khi:** BER sau giải mã = 0 ở mức SNR mà BER thô còn khoảng 1e-2.

### Không cần làm: MMSE

Ở SNR mà ZF vừa đạt EVM 15%, BER của ZF chỉ gấp tối đa 1,15 lần MMSE. Xem `testplan_buoc4d.md`.

## 5. Trước khi kết luận máy thu sai

Với bản ghi từ bo, xem theo thứ tự:
1. Mẫu chạm biên ADC có dưới 0,1% không?
2. SNR có đủ so với `cond(H)` không? Cần 22,4 dB khi `cond(H)` = 2,63; 32,9 dB khi 10.
3. Hai file có cùng một lần ghi không?
4. `mimo_ref.mat` có đúng bộ với file đã phát không?

SNR do `doSNR` báo trên bo có thể cao hơn thật khoảng 1–2 dB (ước tính, do bộ lọc của bo).

## 6. Cách làm việc

1. Tạo nhánh riêng từ nhánh `Nguyen-Minh-Nhat`.
2. Mỗi việc: viết testplan và test **trước**, chạy thấy fail, rồi mới viết code.
3. Chạy lại toàn bộ test. Test cũ hỏng thì tìm nguyên nhân, không sửa test cho qua.
4. Mỗi việc một commit riêng, rồi mở pull request để Nhật xem.
