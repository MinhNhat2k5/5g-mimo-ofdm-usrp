# Giải thích 16 test của bước 1

Test nằm ở `04_kiem-thu/`. Danh sách yêu cầu gốc nằm ở `04_kiem-thu/testplan_buoc1.md`. Mã P1, Q1, O3... trong tài liệu này khớp với file đó.

Tài liệu gồm 4 phần:
1. Test là gì, cách đọc một file test MATLAB.
2. Giải thích từng test: kiểm tra gì, vì sao cần, đọc code từng dòng.
3. **Thí nghiệm cài lỗi:** cố tình làm hỏng code để xem test nào bắt được. Đây là bằng chứng các test thật sự có tác dụng.
4. Cách chạy, cách đọc kết quả, và quy tắc khi test fail.

---

## Phần 1 – Test là gì

### 1.1. Ý tưởng

Test là **code kiểm tra code**. Thay vì mỗi lần sửa lại phải tự chạy, nhìn hình rồi đoán đúng hay sai, ta viết sẵn các câu hỏi có đáp án rõ ràng. Ví dụ "1 slot phải dài 7680 mẫu". Sau đó máy tự trả lời.

Lợi ích:
- **Sửa code không sợ hỏng chỗ khác.** Sửa xong chạy lại 16 test mất vài giây. Tất cả qua nghĩa là chưa làm hỏng gì.
- **Biết lỗi nằm ở đâu.** Mỗi test chỉ kiểm một điều. Test nào fail thì lỗi ở đúng chỗ đó.
- **Bằng chứng cho báo cáo.** "16/16 test qua" là một kết quả kiểm chứng được.

### 1.2. Vì sao viết test trước code

Test được viết từ **yêu cầu**, tức chuẩn 5G NR và mục tiêu của bước, **trước khi** có code. Nếu viết test sau, nhìn vào code, người viết dễ vô tình biến test thành "code nói gì thì kiểm tra cái đó". Khi đó code sai mà test vẫn qua.

Ví dụ: chuẩn nói CP ở symbol 1 và 8 dài hơn. Test P3 ghi đúng điều đó. Nếu code quên CP dài, test fail. Nếu viết test bằng cách copy giá trị từ code ra, test sẽ qua dù code sai.

### 1.3. Cấu trúc một file test MATLAB

Mọi file test của project có cùng dạng (gọi là *function-based test*):

```matlab
function tests = test_qam                    % (1) tên hàm chính = tên file
tests = functiontests(localfunctions);       % (2) gom các hàm test bên dưới
end

function testKhuHoi(tc)                      % (3) một hàm = một test
    p = nrParams('modOrder', 4);
    bits = randi([0 1], 2400, 1);
    verifyEqual(tc, qamDemod(qamMod(bits, p), p), bits);   % (4) câu kiểm tra
end
```

1. **Tên file bắt đầu bằng `test_`**: `runtests` tìm các file có tên như vậy.
2. **`functiontests(localfunctions)`**: lấy mọi hàm trong file có tên **bắt đầu hoặc kết thúc bằng `test`** (không phân biệt hoa thường) và biến mỗi hàm thành một test. Hàm phụ như `luoiNgauNhien` không có chữ `test` nên không bị tính.
3. **`tc`** (test case): đối tượng MATLAB truyền vào. Mọi lệnh kiểm tra đều cần nó làm đối số đầu.
4. **Câu kiểm tra** (`verify...`): sai thì test được đánh dấu Failed, nhưng các câu sau trong cùng test vẫn chạy tiếp.

### 1.4. Các lệnh kiểm tra dùng trong bước 1

| Lệnh | Qua khi | Ví dụ trong project |
|---|---|---|
| `verifyEqual(tc, A, B)` | A bằng B **chính xác** | Bit ra bằng bit vào |
| `verifyEqual(tc, A, B, 'AbsTol', e)` | \|A − B\| ≤ e | Lưới sau OFDM khứ hồi, lệch ≤ 1e-10 |
| `verifyEqual(tc, A, B, 'RelTol', e)` | \|A − B\| ≤ e·\|B\| | Công suất ≈ 1, lệch ≤ 5% |
| `verifyLessThan(tc, A, B)` | A < B | 288 < 512 |
| `verifyTrue(tc, x)` / `verifyFalse(tc, x)` | x đúng / x sai | Không có ô DC trong `scIdx` |
| `verifySize(tc, A, [m n])` | A có kích thước m × n | Lưới 288 × 14 |
| `verifyError(tc, @() f(x), 'id')` | Gọi `f(x)` **báo lỗi** có mã `'id'` | Thiếu ký hiệu thì `taoLuoi` báo lỗi |

**Vì sao cần dung sai (`AbsTol`, `RelTol`):** máy tính lưu số thực với khoảng 16 chữ số. Sau `ifft` rồi `fft`, giá trị lệch cỡ 1e-16 so với ban đầu. So sánh "bằng tuyệt đối" sẽ fail oan, nên ta cho phép lệch rất nhỏ (1e-10). Lệch nhỏ đến mức đó không thể là lỗi code, nhưng lỗi thật (sai hệ số, sai chỗ) thì tạo lệch rất lớn.

**Vì sao `verifyError` dùng `@() ...`:** nếu viết thẳng `taoLuoi(ones(10,1), p)`, lỗi xảy ra ngay và dừng luôn cả test. `@() ...` gói lời gọi thành một "hàm chưa chạy", để `verifyError` tự gọi, bắt lỗi và kiểm mã lỗi.

---

## Phần 2 – Giải thích từng test

Bảng tổng quan:

| Mã | File / hàm test | Kiểm tra hàm nào | Một câu |
|---|---|---|---|
| P1 | `test_nrParams/testNumerology` | `nrParams` | 15 kHz, FFT 512, 7.68 MS/s |
| P2 | `test_nrParams/testSoSongMangCon` | `nrParams` | 288 sóng mang con, < 512 |
| P3 | `test_nrParams/testCP` | `nrParams` | CP 40 ở symbol 1, 8; 36 ở symbol khác |
| P4 | `test_nrParams/testDoDaiSlot` | `nrParams` | 1 slot = 7680 mẫu = 1 ms |
| P5 | `test_nrParams/testChiSoSongMangCon` | `nrParams` | 288 ô không trùng, không có DC |
| Q1 | `test_qam/testKhuHoi` | `qamMod`, `qamDemod` | Điều chế rồi giải ra đúng bit |
| Q2 | `test_qam/testCongSuat` | `qamMod` | Công suất trung bình = 1 |
| Q3 | `test_qam/testSoDiem` | `qamMod` | Đúng 4 / 16 điểm |
| L1 | `test_luoi/testKhuHoi` | `taoLuoi`, `layLuoi` | Xếp lưới rồi lấy lại đúng thứ tự |
| L2 | `test_luoi/testSaiSoKyHieu` | `taoLuoi` | Sai số ký hiệu thì báo lỗi |
| O1 | `test_ofdm/testKhuHoi` | `ofdmMod`, `ofdmDemod` | OFDM rồi giải ra đúng lưới |
| O2 | `test_ofdm/testDoDai` | `ofdmMod` | Tín hiệu dài 7680 mẫu |
| O3 | `test_ofdm/testCP` | `ofdmMod` | CP = bản sao đoạn cuối |
| O4 | `test_ofdm/testCongSuat` | `ofdmMod` | Năng lượng giữ nguyên qua IFFT |
| O5 | `test_ofdm/testViTriPho` | `ofdmMod` | Ngoài 288 ô dữ liệu, phổ = 0 |
| E1 | `test_chuoi_buoc1/testBERbangKhong` | cả 6 hàm | Toàn chuỗi cho BER = 0 |

### 2.1. `test_nrParams.m` – tham số hệ thống

Các test này chỉ gọi `p = nrParams()` rồi kiểm các trường của `p`. Chúng nhanh và đơn giản, nhưng quan trọng: **tham số sai thì mọi hàm phía sau đều sai theo**, mà không hàm nào báo lỗi.

#### P1 – `testNumerology`
```matlab
p = nrParams();
verifyEqual(tc, p.scs, 15e3);     % khoảng cách sóng mang con
verifyEqual(tc, p.Nfft, 512);     % kích thước FFT
verifyEqual(tc, p.fs, 7.68e6);    % tốc độ lấy mẫu
```
- **Căn cứ:** 5G NR với μ = 0 có khoảng cách sóng mang con là 15 kHz. FFT 512 là lựa chọn thiết kế. Hai giá trị này buộc fs = 512 × 15 kHz = 7.68 MHz.
- **Bắt được lỗi:** đổi `Nfft` mà quên rằng `fs` cũng đổi theo; đổi `mu` không chủ ý.
- **Lưu ý:** `verifyEqual` ở đây so sánh chính xác. 15e3 × 512 cho ra đúng 7680000 trong số thực, nên không cần dung sai.

#### P2 – `testSoSongMangCon`
```matlab
verifyEqual(tc, p.nSC, 288);
verifyLessThan(tc, p.nSC, p.Nfft);
```
- **Căn cứ:** 1 PRB = 12 sóng mang con. Ta chọn 24 PRB nên có 288 sóng mang con, chiếm 288 × 15 kHz = 4.32 MHz.
- **Câu thứ hai:** số sóng mang con phải nhỏ hơn số ô FFT. Nếu không, không còn ô cho DC và dải bảo vệ, và `scIdx` sẽ vượt ra ngoài mảng.
- **Bắt được lỗi:** sửa `nPRB` mà không cập nhật yêu cầu (xem bài tập 3 trong HUONG-DAN-CHAY).

#### P3 – `testCP`
```matlab
verifyEqual(tc, numel(p.cpLen), 14);                       % 14 symbol, 14 CP
verifyEqual(tc, p.cpLen([1 8]), [40 40]);                  % CP dài
verifyEqual(tc, p.cpLen([2:7 9:14]), 36*ones(1,12));       % CP thường
```
- **Căn cứ:** chuẩn NR ở FFT 2048 có CP dài 160 mẫu ở symbol đầu mỗi nửa ms, các symbol khác 144 mẫu. Thu về FFT 512 (chia 4) được 40 và 36.
- **Đọc chỉ số:** `[1 8]` là symbol 1 và 8. `[2:7 9:14]` là 12 symbol còn lại. `36*ones(1,12)` tạo vector 12 số 36 để so sánh.
- **Bắt được lỗi:** quên CP dài, hoặc đặt CP dài sai symbol (ví dụ chỉ symbol 1).

#### P4 – `testDoDaiSlot`
```matlab
nMau = p.nSym*p.Nfft + sum(p.cpLen);         % 14×512 + (2×40 + 12×36)
verifyEqual(tc, nMau, 7680);
verifyEqual(tc, nMau/p.fs, 1e-3, 'AbsTol', 1e-12);   % = 1 ms
```
- **Căn cứ:** với μ = 0, 1 slot dài đúng 1 ms.
- **Vì sao cần dù đã có P1, P3:** đây là kiểm tra **chéo**. Có thể từng tham số trông hợp lý nhưng ghép lại sai thời lượng. 7680 mẫu ÷ 7.68 MHz = 1 ms chỉ đúng khi FFT, `fs` và CP cùng khớp.
- **Vì sao có `AbsTol` ở câu thứ hai:** phép chia 7680 / 7.68e6 có thể lệch ở chữ số thứ 16.

#### P5 – `testChiSoSongMangCon`
```matlab
verifyEqual(tc, numel(unique(p.scIdx)), p.nSC);         % (a) 288 ô khác nhau
verifyFalse(tc, any(p.scIdx == 1));                      % (b) không có ô 1 = DC
verifyTrue(tc, all(p.scIdx >= 1 & p.scIdx <= p.Nfft));   % (c) nằm trong 1..512
```
- **(a)** `unique` bỏ phần tử trùng. Nếu còn đủ 288 thì không có ô nào bị dùng hai lần. Ô bị dùng hai lần nghĩa là 2 sóng mang con đè lên nhau, mất dữ liệu.
- **(b)** `p.scIdx == 1` cho một vector đúng/sai; `any` hỏi "có phần tử nào đúng không". Phải là không, vì ô DC bị rò sóng mang trên bo USRP.
- **(c)** Mọi chỉ số phải nằm trong mảng FFT 512 ô.
- **Bắt được lỗi:** viết sai công thức `scIdx`, ví dụ `1:nua` thay vì `2:nua+1` (xem phần 3, lỗi số 3).

### 2.2. `test_qam.m` – điều chế QAM

Mỗi test có vòng `for M = [4 16]`, chạy cho cả QPSK lẫn 16QAM. Số bit luôn nhân `log2(M)` để chia vừa thành từng điểm: 2 bit cho QPSK, 4 bit cho 16QAM.

#### Q1 – `testKhuHoi`
```matlab
for M = [4 16]
    p = nrParams('modOrder', M);
    bits = randi([0 1], 1200*log2(M), 1);       % 1200 điểm
    verifyEqual(tc, qamDemod(qamMod(bits, p), p), bits);
end
```
- **Ý nghĩa:** điều chế rồi giải điều chế ngay, không qua kênh, phải ra đúng bit ban đầu. "Khứ hồi" là đi rồi về.
- **Vì sao bit ngẫu nhiên:** để gặp mọi tổ hợp bit. Với 1200 điểm, xác suất bỏ sót một trong 16 điểm của 16QAM gần như bằng 0.
- **Bắt được lỗi:** cài `qamMod` và `qamDemod` không khớp nhau, ví dụ một bên chuẩn hoá công suất còn bên kia không, hoặc khác cách gán bit.

#### Q2 – `testCongSuat`
```matlab
s = qamMod(bits, p);                                   % 20000 điểm
verifyEqual(tc, mean(abs(s).^2), 1, 'RelTol', 0.05);
```
- **Ý nghĩa:** `abs(s).^2` là công suất từng điểm; `mean` lấy trung bình. Kết quả phải ≈ 1.
- **Vì sao dung sai 5%:** bit ngẫu nhiên nên số lần xuất hiện mỗi điểm không đều tuyệt đối. Với 20000 điểm, độ lệch thực tế dưới 1%.
- **Vì sao quan trọng:** bước 2 cộng nhiễu bằng `awgn(tx, snr)`. Nếu công suất tín hiệu không phải 1, SNR thực tế lệch khỏi giá trị đặt, đường BER sai, và so sánh QPSK với 16QAM không công bằng.
- **Q1 không bắt được lỗi này** (xem phần 3, lỗi số 4): nếu cả hai bên cùng không chuẩn hoá thì vẫn khớp nhau, bit vẫn đúng.

#### Q3 – `testSoDiem`
```matlab
s = qamMod(bits, p);                                   % 5000 điểm
verifyEqual(tc, numel(unique(round(s, 8))), M);
```
- **Ý nghĩa:** đếm số điểm khác nhau. QPSK phải có 4 điểm, 16QAM phải có 16 điểm.
- **Vì sao `round(s, 8)`:** hai điểm cùng vị trí có thể lệch nhau ở chữ số thứ 16. Khi đó `unique` coi chúng là 2 điểm. Làm tròn đến 8 chữ số thập phân để gộp chúng lại.
- **Bắt được lỗi:** `modOrder` không được truyền đúng, ví dụ chạy 16QAM nhưng thực chất ra QPSK.

### 2.3. `test_luoi.m` – lưới tài nguyên

#### L1 – `testKhuHoi`
```matlab
sym  = complex(randn(p.nSC*p.nSym,1), randn(p.nSC*p.nSym,1));   % 4032 số phức ngẫu nhiên
grid = taoLuoi(sym, p);
verifySize(tc, grid, [p.nSC p.nSym]);                             % 288 × 14
verifyEqual(tc, layLuoi(grid, p), sym);                           % đúng giá trị, đúng thứ tự
```
- **Vì sao dùng số ngẫu nhiên thay vì điểm QAM:** test chỉ quan tâm việc xếp chỗ. Số ngẫu nhiên khác nhau hết, nên chỉ cần lệch thứ tự một ô là test thấy ngay. Nếu dùng điểm QPSK, nhiều ô có cùng giá trị nên lỗi đổi chỗ có thể không lộ.
- **Bắt được lỗi:** `taoLuoi` xếp theo hàng còn `layLuoi` đọc theo cột (xem phần 3, lỗi số 6). Khi đó từng điểm vẫn đúng giá trị nhưng sai vị trí, nên bit ra bị xáo trộn.

#### L2 – `testSaiSoKyHieu`
```matlab
verifyError(tc, @() taoLuoi(ones(10,1), p), 'taoLuoi:soKyHieu');
```
- **Ý nghĩa:** đưa vào 10 ký hiệu trong khi cần 4032. Hàm **phải** dừng và báo lỗi có mã `taoLuoi:soKyHieu`.
- **Vì sao cần kiểm tra cả việc báo lỗi:** nếu ai đó xoá đoạn `if numel(sym) ~= canCo`, `reshape` vẫn báo lỗi, nhưng với thông báo khó hiểu. Nếu sau này đổi sang cách xếp khác, có thể không còn lỗi nào và hàm trả về lưới thiếu dữ liệu. Test giữ cho kiểm tra đầu vào luôn còn đó.
- **Mã lỗi** `taoLuoi:soKyHieu` là chuỗi định danh đặt trong lệnh `error(...)` của `taoLuoi.m`. Kiểm tra mã giúp chắc chắn đúng lỗi đó được báo, chứ không phải một lỗi khác tình cờ xảy ra.

### 2.4. `test_ofdm.m` – điều chế OFDM

Các test dùng hàm phụ tạo lưới ngẫu nhiên:
```matlab
function grid = luoiNgauNhien(p)
grid = complex(randn(p.nSC,p.nSym), randn(p.nSC,p.nSym)) / sqrt(2);
end
```
Chia `sqrt(2)` để mỗi ô có công suất trung bình bằng 1, giống điểm QAM. Hàm này không mang chữ `test` nên không bị tính là test.

#### O1 – `testKhuHoi`
```matlab
grid = luoiNgauNhien(p);
verifyEqual(tc, ofdmDemod(ofdmMod(grid, p), p), grid, 'AbsTol', 1e-10);
```
- **Ý nghĩa:** OFDM rồi giải OFDM phải trả lại đúng lưới.
- **Dung sai 1e-10:** IFFT rồi FFT sinh lệch cỡ 1e-15. Lỗi thật, như sai chỗ cắt hay sai ô, tạo lệch cỡ 1.
- **Bắt được lỗi:** `ofdmDemod` cắt sai vị trí (bỏ CP sai số mẫu), lấy sai ô FFT, quên chia hệ số.

#### O2 – `testDoDai`
```matlab
verifyEqual(tc, numel(ofdmMod(luoiNgauNhien(p), p)), 7680);
```
- **Khác P4 thế nào:** P4 kiểm **tham số** cộng lại ra 7680. O2 kiểm **code** `ofdmMod` thật sự tạo ra 7680 mẫu, ví dụ không quên thêm CP ở symbol nào và không lặp symbol.

#### O3 – `testCP`
```matlab
x = ofdmMod(luoiNgauNhien(p), p);
dau = 0;
for l = 1:p.nSym
    cp  = p.cpLen(l);
    seg = x(dau+1 : dau+cp+p.Nfft);                          % symbol l kèm CP
    verifyEqual(tc, seg(1:cp), seg(end-cp+1:end), 'AbsTol', 1e-12);
    dau = dau + cp + p.Nfft;                                 % nhảy sang symbol sau
end
```
- **Đọc code:** `dau` là con trỏ vị trí trong dãy 7680 mẫu. Mỗi vòng cắt ra một symbol dài `cp + 512` mẫu, rồi so `cp` mẫu đầu với `cp` mẫu cuối.
- **Ý nghĩa:** CP phải là **bản sao đoạn cuối**. Đây là định nghĩa của cyclic prefix và là lý do CP chống được tiếng vọng.
- **Vì sao O1 không đủ:** máy thu vứt CP đi. Nếu CP chép **sai đoạn**, ví dụ chép đoạn đầu, O1 vẫn qua và BER vẫn bằng 0 ở bước 1. Lỗi chỉ lộ ở bước 2 khi có đa đường. O3 bắt lỗi này ngay từ bước 1 (xem phần 3, lỗi số 1).

#### O4 – `testCongSuat`
```matlab
grid = luoiNgauNhien(p);
x = ofdmMod(grid, p);
dau = 0;
for l = 1:p.nSym
    dau = dau + p.cpLen(l);                                  % bỏ CP
    sym = x(dau+1 : dau+p.Nfft);                             % 512 mẫu dữ liệu
    verifyEqual(tc, sum(abs(sym).^2), sum(abs(grid(:,l)).^2), 'RelTol', 1e-10);
    dau = dau + p.Nfft;
end
```
- **Ý nghĩa:** năng lượng của symbol trong miền thời gian bằng năng lượng của cột lưới trong miền tần số. Đây là **định lý Parseval**, chỉ đúng khi biến đổi được chuẩn hoá ("unitary"), tức nhân `sqrt(Nfft)` sau `ifft`.
- **Vì sao O1 không đủ:** nếu **cả** `ofdmMod` lẫn `ofdmDemod` cùng quên hệ số `sqrt(Nfft)`, hai lỗi khử nhau nên O1 vẫn qua. Nhưng tín hiệu phát nhỏ đi 512 lần về công suất. Sang bước 2, SNR thực tế sai khoảng 27 dB (xem phần 3, lỗi số 2).

#### O5 – `testViTriPho`
```matlab
x = ofdmMod(luoiNgauNhien(p), p);
sym = x(p.cpLen(1)+1 : p.cpLen(1)+p.Nfft);   % symbol 1, bỏ CP
X = fft(sym);                                % về miền tần số
tat = true(p.Nfft,1);
tat(p.scIdx) = false;                        % tat = các ô KHÔNG được có dữ liệu
verifyLessThan(tc, max(abs(X(tat))), 1e-9);
```
- **Đọc code:** `tat` ("tắt") là mặt nạ đúng/sai dài 512. Ban đầu mọi ô đều "phải tắt", rồi bật lại 288 ô dữ liệu. Còn lại 224 ô (DC và dải bảo vệ). Phổ ở các ô đó phải gần 0.
- **Ý nghĩa:** kiểm `ofdmMod` đặt dữ liệu đúng chỗ, độc lập với máy thu. Test tự làm FFT, không dùng `ofdmDemod`.
- **Bắt được lỗi:** trong `ofdmMod` viết `X(1:288) = ...` thay vì `X(p.scIdx) = ...`. Khi đó dữ liệu rơi vào ô DC.
- **Giới hạn:** O5 dùng chính `p.scIdx` làm chuẩn. Nếu bản thân `scIdx` sai (có DC), O5 vẫn qua. Lỗi đó do P5 bắt (xem phần 3, lỗi số 3). Hai test bổ sung cho nhau.

### 2.5. `test_chuoi_buoc1.m` – toàn chuỗi

#### E1 – `testBERbangKhong`
```matlab
for M = [4 16]
    p = nrParams('modOrder', M);
    nBit = p.nSC * p.nSym * log2(M);           % 8064 (QPSK) hoặc 16128 (16QAM)
    bits = randi([0 1], nBit, 1);
    tx = ofdmMod(taoLuoi(qamMod(bits, p), p), p);
    rx = tx;                                    % kênh lý tưởng
    bitsRa = qamDemod(layLuoi(ofdmDemod(rx, p), p), p);
    verifyEqual(tc, bitsRa, bits);
end
```
- **Ý nghĩa:** nối cả 6 hàm như `chay_buoc1.m`. Bit ra phải trùng bit vào, tức BER = 0. **Đây là điều kiện đạt của bước 1.**
- **Vì sao cần dù các mảnh đều đã có test:** các mảnh có thể đúng riêng lẻ nhưng ghép sai, ví dụ gọi sai thứ tự hàm hoặc truyền nhầm `p`.
- **Đọc lời gọi lồng nhau:** đọc **từ trong ra ngoài**. `qamMod(bits, p)` chạy trước, kết quả đưa vào `taoLuoi`, rồi vào `ofdmMod`.

---

## Phần 3 – Thí nghiệm cài lỗi: test có bắt được lỗi thật không?

Test luôn qua chưa chứng minh được gì: có thể test quá dễ. Để kiểm tra chính các test, mình **cố tình cài 7 lỗi** vào bản sao của code, mỗi lần một lỗi, rồi chạy lại 16 test. Đây gọi là *mutation testing*. Kết quả dưới đây là kết quả **chạy thật** trên MATLAB R2025a ngày 04/12/2026. Code thật của project không bị sửa.

| # | Lỗi cài vào | File | Test fail | E1 (toàn chuỗi) có bắt được? |
|---|---|---|---|---|
| 1 | CP chép **đoạn đầu** thay vì đoạn cuối: `[s(1:cp); s]` | `ofdmMod.m` | **O3** | Không, BER vẫn = 0 |
| 2 | Bỏ hệ số `sqrt(Nfft)` ở **cả** `ofdmMod` và `ofdmDemod` | 2 file OFDM | **O4** | Không, BER vẫn = 0 |
| 3 | `scIdx` dùng ô DC: `1:nua` thay vì `2:nua+1` | `nrParams.m` | **P5** | Không, BER vẫn = 0 |
| 4 | Bỏ chuẩn hoá công suất ở **cả** `qamMod` và `qamDemod` | 2 file QAM | **Q2** | Không, BER vẫn = 0 |
| 5 | Quên CP dài: mọi symbol đều CP 36 | `nrParams.m` | **P3, P4, O2** | Không, BER vẫn = 0 |
| 6 | Xếp lưới sai thứ tự: `reshape(sym, nSym, nSC).'` | `taoLuoi.m` | **L1, E1** | Có |
| 7 | Bỏ đoạn kiểm tra số ký hiệu | `taoLuoi.m` | **L2** | Không áp dụng |

### Rút ra gì

- **Cả 7 lỗi đều bị bắt**, mỗi lỗi bởi ít nhất một test.
- **6/7 lỗi lọt qua E1**, tức BER vẫn bằng 0. Nếu chỉ nhìn "BER = 0" để kết luận bước 1 đúng, ta sẽ bỏ sót cả 6 lỗi này. Chúng sẽ bùng ra ở bước sau:

  | Lỗi | Lộ ra ở đâu nếu không có test |
  |---|---|
  | 1. CP sai đoạn | Bước 2: thêm đa đường, BER cao bất thường, rất khó tìm nguyên nhân |
  | 2. Thiếu `sqrt(Nfft)` | Bước 2: SNR lệch ~27 dB, đường BER sai hoàn toàn |
  | 3. Dùng ô DC | Bước 4: chạy trên bo, các bit ở ô DC luôn sai do rò sóng mang |
  | 4. Không chuẩn hoá | Bước 2: so sánh QPSK với 16QAM sai |
  | 5. CP không đúng chuẩn | Báo cáo: khung không đúng 5G NR, slot không đúng 1 ms |

- Đây là lý do mỗi test chỉ kiểm **một tính chất**: chiều dài, CP, năng lượng, vị trí phổ... chứ không chỉ kiểm "kết quả cuối đúng".

### Tự làm lại thí nghiệm

Muốn tự thấy một test fail:
1. Mở `02_mo-phong/may-phat/ofdmMod.m`, sửa dòng `x(dau+1 : dau+cp+p.Nfft) = [s(end-cp+1:end); s];` thành `[s(1:cp); s]`.
2. Chạy `runtests('04_kiem-thu')`. Sẽ thấy `15 Passed, 1 Failed`, test fail là `test_ofdm/testCP`.
3. **Sửa trả lại như cũ**, chạy lại để thấy 16/16 qua.

---

## Phần 4 – Chạy test và đọc kết quả

### 4.1. Chạy

```matlab
cd 'E:\HUST\ET4240E - Truyen Thong Vo Tuyen\Project'
startup
runtests('04_kiem-thu')                    % chạy cả 16 test
runtests('04_kiem-thu/test_ofdm.m')        % chỉ chạy 1 file
runtests('04_kiem-thu/test_ofdm.m', 'ProcedureName', 'testCP')   % chỉ 1 test
```

Muốn xem bảng kết quả gọn:
```matlab
r = runtests('04_kiem-thu');
table(r)
```

### 4.2. Đọc kết quả

Khi tất cả qua:
```
Totals:
   16 Passed, 0 Failed, 0 Incomplete.
```

| Trạng thái | Nghĩa |
|---|---|
| **Passed** | Mọi câu `verify` trong test đều đúng |
| **Failed** | Ít nhất một câu `verify` sai. MATLAB in tên test, dòng code, giá trị mong đợi (**Expected**) và giá trị thực tế (**Actual**) |
| **Incomplete** | Test không chạy được đến cuối, thường do code báo lỗi (ví dụ gọi hàm không tồn tại) |

Khi một test fail, MATLAB in một khối thông báo. Dưới đây là thông báo **thật** khi cài lỗi số 1 (CP chép sai đoạn), đã cắt bớt bảng:
```
Verification failed in test_ofdm/testCP.
    ---------------------
    Framework Diagnostic:
    ---------------------
    verifyEqual failed.
    --> The numeric values are not equal using "isequaln".
    --> The error was not within absolute tolerance.
    --> Failure table:
            Index    Actual                    Expected                  Error   ...  AbsoluteTolerance
            _____    ______                    ________                  _____        _________________
             1       0.0299494620938039-...    0.156021705149364+...     ...              1e-12
             2       -0.0384110180662922-...   -0.403053268035279+...    ...              1e-12
             ...     (mỗi mẫu CP lệch một dòng)
```
Đọc theo thứ tự:
1. **Tên test** (dòng đầu): `test_ofdm/testCP`, tức O3.
2. **Lệnh nào fail:** `verifyEqual`, và lệch vượt dung sai `1e-12`.
3. **Bảng lệch:** `Actual` là CP thực tế, `Expected` là đoạn cuối symbol. Giá trị khác hẳn nhau (lệch cỡ 0.1–1, không phải 1e-15), nên đây là lỗi thật, không phải lỗi làm tròn.
4. **Dòng trong file test:** lệnh kiểm tra CP nằm ở dòng 28 của `test_ofdm.m`. Sau đó tra mã test ở bảng phần 2 để biết hàm nào có khả năng sai.

### 4.3. Quy tắc khi test fail

1. **Sửa code, không sửa test.** Test được viết từ yêu cầu. Test fail nghĩa là code không đáp ứng yêu cầu.
2. Chỉ sửa test khi **yêu cầu thật sự thay đổi**, ví dụ nhóm quyết định đổi sang 12 PRB. Khi đó sửa cả `testplan_buoc1.md` và ghi lý do.
3. Sau mỗi lần sửa code, chạy lại **toàn bộ** 16 test, không chỉ test vừa fail. Sửa chỗ này có thể làm hỏng chỗ khác.
4. Trước khi commit, 16/16 phải qua.
