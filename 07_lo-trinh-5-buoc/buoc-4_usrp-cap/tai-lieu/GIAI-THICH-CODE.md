# Giải thích code bước 4 – MIMO 2x2 trên hai bo N210

Theo code ngày 12/12/2026. Đọc theo thứ tự tín hiệu đi: máy phát → script chạy bo → máy thu → khảo sát. Chỉ giải thích phần mới hoặc sửa; các khối OFDM, DMRS, ước lượng kênh và cân bằng xem [bước 2f](../../buoc-2_mo-phong-co-loi/2f_mimo-2x2/tai-lieu/GIAI-THICH-CODE.md), phần lấy khung xem [bước 3](../../buoc-3_zmq/tai-lieu/GIAI-THICH-CODE.md).

**Chưa chạy trên bo.** Phần MATLAB đã qua test; `phat_thu_mimo.py` mới kiểm là gọi đúng lệnh.

---

## 1. Hai luồng đi qua hệ thống thế nào

```
bits ─► QAM ─► lớp 1 ─► lưới 1 + DMRS cổng 1000 ─► OFDM ─► tx0.dat ─► bo 1 ─┐ h11 h12 ┌─► bo 1 ─► rx0.dat
            └► lớp 2 ─► lưới 2 + DMRS cổng 1001 ─► OFDM ─► tx1.dat ─► bo 2 ─┘ h21 h22 └─► bo 2 ─► rx1.dat
```
Mỗi anten thu nhận tổng của cả hai luồng. Máy thu đo bốn hệ số h từ DMRS rồi giải hệ hai phương trình, hai ẩn trên từng sóng mang con.

Quy ước mảng trong code: **mỗi cột là một anten hoặc một lớp**.

## 2. Máy phát

### 2.1. `nrParams.m`: `p.preambleMoiAnten`
Mặc định `false`, để bước 2f và SISO giữ nguyên kết quả. `ghi_tx_mimo.m` bật `true`.

### 2.2. `taoKhung.m`: preamble ở cả hai anten
```matlab
if p.preambleMoiAnten
    dauKhung = repmat(pre, 1, nLop) / sqrt(nLop);
else
    dauKhung = [pre, zeros(numel(pre), nLop-1)];
end
```
- **Vì sao cả hai anten:** lần đo đầu đặt anten thu 2 gần anten phát 2 và xa anten phát 1. Preamble chỉ từ anten 1 thì tới anten thu 2 sẽ yếu.
- **Vì sao chia √2:** tổng công suất preamble bằng SISO, và trên từng anten preamble mạnh ngang phần dữ liệu.
- **Rủi ro:** anten thu r nhận (h_r1 + h_r2) × preamble. Nếu h_r1 ≈ −h_r2 thì preamble triệt tiêu ở anten đó. `dongBo` cộng năng lượng của cả hai anten thu nên vẫn tìm được khung (test T11, K9).

### 2.3. `taoDongPhat.m`: giữ mỗi anten một cột
```matlab
x = [zeros(nLang, size(khung, 2)); repmat(khung, nLap, 1)];
```
Bản cũ dùng `khung(:)`, với khung 2 cột sẽ nối hai anten thành một cột dài. `repmat(khung, nLap, 1)` lặp theo hàng, tức theo thời gian. Sau đó I và Q bị cắt riêng ở ±1, như DAC.

### 2.4. `ghi_tx_mimo.m`
1. Tạo bit cố định từ `rng(1)`. Nửa đầu là lớp 1, nửa sau là lớp 2.
2. QAM → DMRS → khung → nhân g = 0,5 → lặp 20 lần.
3. Ghi **mỗi cột một file**, vì mỗi bo chỉ có một kênh phát.
4. Lưu `mimo_ref.mat` (bit gốc và cấu hình). Máy thu thật không có file này; ở đây chỉ dùng để đo BER, EVM.

## 3. Script chạy bo: `phat_thu_mimo.py`

### 3.1. `kiem_truoc`
Bắt mọi lỗi tham số **trước khi mở bo**: thiếu file, hai file dài khác nhau, biên độ ngoài (0; 1], đỉnh sau khi nhân vượt 1, file hỏng chứa NaN. Đỉnh lấy bằng `np.max`, không dùng `max` của Python: `max` so sánh lần lượt nên bỏ qua NaN khi nó không đứng đầu, và file 2 hỏng sẽ lọt qua.

### 3.2. `tao_flowgraph`
```python
nguon = blocks.file_source(c, t, True, a.bo_lang, 0)
```
`True` là lặp vô hạn, `a.bo_lang = 76923` là vị trí bắt đầu. Nhờ vậy chỉ phần khung được lặp. Nếu lặp cả đoạn lặng, giữa bản ghi có khoảng chỉ chứa nhiễu và `giaiDong` giải ra slot rác (đo: bản ghi 2 vòng file có 6/45 slot rác).

### 3.3. `tao_bo_that`
- Kênh i = bo i. Hai địa chỉ ghép thành `addr0=...,addr1=...` để UHD coi hai bo là một thiết bị hai kênh.
- Phát đặt 144 MHz, thu đặt **44 MHz**: ADC lấy mẫu 100 MS/s nên 144 MHz gập về 144 − 100 = 44 MHz.
- Không đặt anten, không đặt gain: card Basic không có.

### 3.4. `dong_bo`
```python
khoi.set_clock_source('mimo', 1)
khoi.set_time_source('mimo', 1)
```
Số 1 là bo 2. Bo 2 lấy nhịp và giờ của bo 1 qua cáp MIMO. Sau đó script đợi cảm biến `mimo_locked`; quá 2 s chưa khoá thì thoát, **không phát**. Nhịp không chung thì hai luồng lệch tần số với nhau, máy thu chỉ bù được một CFO chung nên không giải được.

### 3.5. Hẹn giờ
```python
sink.set_start_time(uhd.time_spec(t0))
source.set_start_time(uhd.time_spec(t0 + 0.1))
```
Mọi kênh phát bắt đầu cùng lúc, mọi kênh thu bắt đầu cùng lúc. Đây là điều kiện để `rx0.dat` và `rx1.dat` thẳng hàng theo mẫu. Thu trễ 0,1 s để bỏ đoạn bo vừa khởi động.

### 3.6. `noi_bo_gia` (`--gia`)
Thay hai bo bằng y = H·x + nhiễu, H = [0.5 0.25; 0.2 0.5]. Khối `throttle` giữ nhịp, vì không có bo thì GNU Radio chạy nhanh hết mức máy cho phép.

### 3.7. `main`
Bên phát lặp vô hạn nên flowgraph không tự dừng. `main` đợi mọi file đủ mẫu, hoặc quá giờ, rồi mới `stop`.

## 4. Máy thu

### 4.1. `layKhungTuDong.m`
Đổi `numel(buf)` thành `size(buf, 1)` và thêm `, :` ở mọi chỗ cắt. Hai cột luôn bị cắt ở **cùng một vị trí** và bù **cùng một CFO**.

### 4.2. `giaiDong.m`
```matlab
P = mean(reshape(sum(abs(rx(1:nK*nKhoi, :)).^2, 2), nK, nKhoi), 1);
```
Cộng công suất hai anten thu rồi mới tìm chỗ tín hiệu bắt đầu. Tìm riêng từng anten có thể cắt lệch nhau.

```matlab
loi = reshape(qamDemod(x, p) ~= bits, [], p.nLop);
```
Bit xếp hết lớp 1 rồi tới lớp 2, nên `reshape` theo số lớp cho cột i là lỗi của lớp i.

```matlab
Hk = permute(H(:, 1, :, :), [3 4 1 2]);
s = pagesvd(Hk);
kq.condH(end+1) = median(s(1, 1, :) ./ s(end, 1, :));
```
- `H(:, 1, :, :)`: chỉ lấy symbol 1, vì ước lượng kênh không đổi trong slot.
- `permute`: đổi thành 288 ma trận 2x2 xếp chồng, đúng dạng `pagesvd` cần.
- `cond(H)` = giá trị kỳ dị lớn / nhỏ. Bằng 1 là dễ tách nhất; càng lớn thì H⁻¹ càng nhân to nhiễu.
- Lấy trung vị để vài sóng mang con xấu không kéo lệch con số chung.

### 4.3. `doSNR.m`
```matlab
xa = 154:190;
q.scIdx = [1 + xa, p.Nfft + 1 - xa].';
```
Tín hiệu chỉ chiếm 144 ô mỗi bên tâm. Các ô cách tâm 154–190 không có tín hiệu nên chỉ chứa nhiễu. Hàm gọi lại `ofdmDemod` với `scIdx` trỏ vào các ô đó. SNR = (công suất ô dữ liệu − nhiễu) / nhiễu.

Trên bo, bộ lọc làm nhiễu ở xa tâm nhỏ hơn ở giữa băng, nên số này **cao hơn thật**, ước tính 1–2 dB ở 100e6/12.

### 4.4. `thu_mimo.m`
1. Đọc hai file, cắt về độ dài ngắn hơn, kiểm ADC có chạm biên không.
2. Gọi `giaiDong`, in kết quả từng slot và trung bình từng luồng.
3. In bảng biên độ kênh. Hai số ngoài đường chéo cho biết hai luồng trộn vào nhau nhiều hay ít.
4. Vẽ chòm sao. `ax.Toolbar = []` để nút công cụ của MATLAB không lọt vào hình lưu ra.

**Vì sao hai file không được lệch quá 3 mẫu:** lệch d mẫu làm pha kênh quay theo tần số. Phép tách DMRS giả thiết kênh bằng nhau trên cặp ô cách 2 sóng mang con, nên pha dốc làm h₁ rò sang h₂. Đo, không nhiễu: 3 mẫu cho EVM 5,1% ở luồng xấu hơn, 10 mẫu cho 17,3%.

### 4.5. Hàm dùng chung từ bước 4a

- **`ghiFileIQ(ten, x)`**: ghi mẫu phức ra file fc32 bằng `goiIQ` của bước 3. `onCleanup` luôn đóng file, kể cả khi ghi lỗi giữa chừng.
- **`docFileIQ(ten)`**: đọc ngược lại. GNU Radio có thể dừng khi mới ghi nửa mẫu, nên hàm bỏ phần lẻ cuối không đủ 8 byte.
- **`tiLeBaoHoa(rx)`**: tỉ lệ mẫu có |I| hoặc |Q| ≥ 0,99. Bão hoà làm chòm sao méo trông giống nhiễu mà không có lỗi nào báo, nên phải kiểm **trước** khi nhìn EVM.
- **`ghi_tx_file.m`, `thu_file.m`**: bản SISO của `ghi_tx_mimo.m`, `thu_mimo.m`, để kiểm từng bo (bước C1). Vẫn gọi chung `taoDongPhat` và `giaiDong`.

## 5. Khảo sát mô phỏng

- **`motDiemMimo.m`** chạy một mức SNR: phát → kênh → nhiễu → thu. SNR tính trên **một ô tại máy thu**, khác `k.snrdB` của `kenhTruyen` (tính theo tín hiệu phát công suất 1), nên so được với số đo trên bo.
- **`khao_sat_mimo.m`** gọi hàm trên nhiều lần. Dùng cùng `rng` cho ZF và MMSE để hai bên gặp cùng dữ liệu và cùng nhiễu.

Kết quả và cách đọc: [GIAI-THICH-HINH.md](GIAI-THICH-HINH.md).
