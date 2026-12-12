# Giải thích code bước 3 – "Bo ảo" qua ZeroMQ

Đọc theo thứ tự: gói fc32 → kênh liên tục → máy phát → máy thu → lấy khung từ dòng.

---

## 1. `goiIQ` / `moGoiIQ`: mẫu phức ⇄ byte

```matlab
b = typecast(single(reshape([real(x) imag(x)].', [], 1)), 'uint8').';
```
Đọc từ trong ra:
1. `[real(x) imag(x)]` là ma trận N x 2; chuyển vị `.'` thành 2 x N; `reshape(..., [], 1)` đọc theo cột nên ra [I₁; Q₁; I₂; Q₂; ...]. Đây là thứ tự xen kẽ.
2. `single`: mỗi số 4 byte (float32). GNU Radio `gr_complex` và file của UHD cũng là float32 I, Q xen kẽ, nên bước 4 đọc/ghi file bằng đúng hai hàm này.
3. `typecast(..., 'uint8')`: nhìn cùng vùng nhớ dưới dạng byte, không đổi giá trị. Máy x86 (Windows, Ubuntu) là little-endian, đúng định dạng GNU Radio.

`moGoiIQ` làm ngược: `typecast` byte → single → `double` (để các khối sau tính như mô phỏng), rồi lấy phần tử lẻ làm I, chẵn làm Q.

Sai số: float32 giữ khoảng 7 chữ số, nhỏ hơn nhiễu rất nhiều (test Z1: < 10⁻⁶).

## 2. `kenhTruyen` với `k.n0`: CFO liên tục giữa các gói

```matlab
n0 = 0; if isfield(k, 'n0'), n0 = k.n0; end
n = n0 + (0:size(rx, 1)-1).';
```
CFO nhân mẫu thứ n với exp(j2πf·n/fs). Ở bước 2, mỗi lần gọi `kenhTruyen` là một bản ghi riêng nên n bắt đầu từ 0 là đúng. Ở bước 3, máy phát gọi `kenhTruyen` cho **từng gói** của một dòng dài: nếu gói nào cũng bắt đầu từ n = 0 thì pha nhảy ở mỗi ranh giới gói, điều mà bộ dao động thật không bao giờ làm. `n0` = vị trí mẫu đầu gói trong dòng, nên pha nối liền (test Z2; bài tự thử 2: thiếu `n0` thì mọi slot hỏng).

## 3. `phat_zmq.m`

- **Tham số dạng `if ~exist('x', 'var')`:** giữ giá trị mặc định nhưng cho đặt trước khi `run` (không dùng `clear` ở đầu script).
- **Khung:** như 2e (`chuanHoaPhat(taoKhung(...))`), payload từ `rng(1)`; máy thu cũng `rng(1)` để biết bit gốc mà tính BER.
- **ZMQ PUB:** `pub.bind('tcp://*:5555')`: máy phát mở cổng, ai muốn nghe thì kết nối tới. PUB gửi đi dù không có ai, giống anten phát.
- **Vòng phát:**
  ```matlab
  idx = mod(n0 + (0:goi-1), L) + 1;
  ```
  Dòng là khung lặp vô hạn; mẫu thứ n của dòng là mẫu `mod(n, L)` của khung. Không cần dựng sẵn dòng dài.
- **Giữ tốc độ:** `tre = n0/tocDo - toc(t0)`: nếu đã gửi nhiều mẫu hơn thời gian cho phép thì `pause`. Không giữ tốc độ thì máy phát đẩy quá nhanh, hàng đợi của máy thu đầy và rơi gói.
- `onCleanup(@() ctx.destroy(...))`: Ctrl+C vẫn đóng socket, cổng 5555 không bị giữ.

## 4. `thu_zmq.m`

- **ZMQ SUB:** `connect` tới máy phát, `SUBSCRIBE` với bộ lọc rỗng (nhận mọi gói), `RCVTIMEO` để `recv` không chờ mãi khi máy phát tắt.
- **Vòng thu:** mỗi gói nhận được nối vào `buf`, rồi gọi `layKhungTuDong` lặp lại đến khi không lấy được slot nào nữa (một gói 4096 mẫu có thể hoàn tất 0 hoặc 1 slot; sau khoảng lặng có thể nhiều hơn).
- Mỗi slot giải như 2e: `ofdmDemod` → `uocLuongKenh` → `canBang` ZF → `buPhaCPE` → `qamDemod`.

## 5. `layKhungTuDong`: lấy khung từ dòng

Đây là khối mới quan trọng nhất. Đầu vào là `buf`: các mẫu đã nhận nhưng chưa dùng, mỗi cột một anten thu. Bước 3 có 1 cột; từ bước 4c (12/12/2026) hàm nhận nhiều cột và cắt mọi cột ở cùng một vị trí.

```matlab
nKhung = 548 + 7680;                      % preamble + slot
if size(buf, 1) < 2*nKhung, return; end   % chưa đủ: chờ. Đếm hàng, vì numel đếm gấp số anten
cuaSo = buf(1 : 2*nKhung - nSlot - 1, :); % = nKhung + 547 mẫu
[viTri, fHat] = dongBoCFO(cuaSo, p);
```
- **Vì sao cửa sổ dài nKhung + 547:** khung lặp với chu kỳ nKhung, nên trong mọi đoạn dài nKhung + 547 có **đúng một** preamble (548 mẫu) nằm trọn. Cửa sổ dài hơn có thể chứa hai preamble giống hệt, `dongBoCFO` chọn bất kỳ cái nào và có khi bỏ qua một khung (lỗi tìm ra nhờ test Z4, ghi ở testplan).
- **Vì sao đợi buf đủ 2 khung:** preamble bắt đầu muộn nhất ở mẫu nKhung, slot của nó kết thúc muộn nhất ở mẫu 2·nKhung − 1. Có đủ 2 khung thì slot chắc chắn đã về.

```matlab
doan = buCFO(buf(1 : viTri + nSlot - 1, :), fHat, p.fs);
slot = doan(viTri : end, :);
conLai = buf(viTri + nSlot : end, :);
```
- Bù CFO từ đầu buf tới hết slot, cắt slot 7680 mẫu.
- `conLai`: bỏ mọi mẫu tới hết slot vừa lấy; phần sau là đầu khung kế tiếp, giữ cho lần gọi sau.
- Nhánh "slot chưa đủ" (`viTri + nSlot - 1 > size(buf, 1)`) chỉ xảy ra khi đồng bộ bắt nhầm (nhiễu lớn); khi đó giữ từ đầu preamble lại và chờ.

## 6. `startup.m`

```matlab
if isfile(pyExe) && pyenv().Status == "NotLoaded"
    pyenv('Version', pyExe, 'ExecutionMode', 'OutOfProcess');
end
```
MATLAB không nhớ `pyenv` giữa các lần chạy `-batch`, và không đổi được Python sau khi đã nạp, nên chỉ đặt khi chưa nạp. `OutOfProcess`: Python chạy tiến trình riêng, lỗi bên Python không làm sập MATLAB.
