# HANDOFF – chuyển sang session mới (05/12/2026, lần 2)

Session mới: **đọc hết file này trước khi làm gì.** Cập nhật 06/12/2026: **bước 2f đã xong và đã push** (75/75 test). Việc tiếp theo: chờ Nhật duyệt 2c–2f, rồi bước 3 (ZMQ).

## 1. Bối cảnh

- Đề tài ET4240E (HUST): MIMO-OFDM theo chuẩn 5G NR trên USRP N210 (lab Wicomlab). Nhóm 4 người, người làm chính: Nhật.
- Ngôn ngữ: MATLAB. Phần cứng: **1 bo N210** (chưa có trong tay). Vì vậy MIMO 2x2 thật sẽ là mô phỏng + MIMO "ảo".
- Lộ trình 5 bước (`01_tai-lieu/ke-hoach/ke-hoach-cua-nhat.md`): B1 mô phỏng thuần → **B2 mô phỏng có lỗi (2a–2f)** → B3 ZMQ → B4 bo + cáp → B5 bo + anten.
- Repo: https://github.com/MinhNhat2k5/5g-mimo-ofdm-usrp (public). Gốc repo = thư mục `Project/`.

## 2. Bố cục thư mục (gốc `E:\HUST\ET4240E - Truyen Thong Vo Tuyen\Project`)

```
01_tai-lieu/        gioi-thieu/, ke-hoach/ (ke-hoach-2-tuan, ke-hoach-cua-nhat, HANDOFF), bao-cao/
02_mo-phong/        code dùng chung: tham-so/ (nrParams, themDMRS), may-phat/, may-thu/, kenh-truyen/
03_phan-cung-usrp/  (trống)
04_kiem-thu/        testplan_buocX.md + test_*.m  (runtests('04_kiem-thu'))
05_du-lieu/, 06_ket-qua/hinh/   hình kết quả buocX_*.png
07_lo-trinh-5-buoc/buoc-2_mo-phong-co-loi/
  README.md (bảng trạng thái 2a–2f)
  2a_nhieu-awgn/ 2b_da-duong-dmrs/ 2c_dong-bo-thoi-gian/ 2d_lech-tan-so-cfo/ 2e_gioi-han-bien-do/
startup.m           nạp path 02_, 03_, 04_ (KHÔNG nạp 07_: chạy script bằng run('...'))
```
Mỗi bước nhỏ: thư mục `2x_ten/` gồm `chay_buoc2x.m` + `tai-lieu/` với 5 file `HUONG-DAN-CHAY.md`, `GIAI-THICH-CODE.md`, `GIAI-THICH-HINH.md`, `GIAI-THICH-TEST.md`, `NGUON-GOC-THAM-SO.md`. Mẫu tốt nhất: `2d_lech-tan-so-cfo/tai-lieu/`.

## 3. Quy tắc bắt buộc (từ CLAUDE.md và bộ nhớ)

1. **Không commit/push/tạo nhánh** khi Nhật chưa nói rõ cho đúng lần đó. Commit message **không** có dòng ghi công Claude/Co-Authored-By.
2. **Báo lỗi trước khi sửa:** lỗi gì, bằng chứng, các cách sửa + đề xuất, rồi chờ. Ngoại lệ: Nhật nói "sửa luôn"/"tự làm tới cuối".
3. **Test trước code:** testplan + test từ yêu cầu trước; **không sửa test cho khớp code** khi chưa báo. Mọi lần đổi yêu cầu ghi vào mục "Thay đổi" cuối testplan.
4. **Làm từng bước nhỏ:** xong một bước (code + test + cài lỗi + 5 tài liệu + README) thì DỪNG chờ duyệt.
5. **Không tự xuất PDF.**
6. Code ngắn, chú thích **vì sao**; tài liệu và trả lời bằng tiếng Việt.
7. Mọi con số trong tài liệu phải là **số đã chạy thật**; đáp án bài tự thử phải chạy kiểm chứng. Hằng số chọn từ đo đạc phải đo đủ mẫu (bài học g = 0.35 ở 2e).
8. Hỏi Nhật trước các quyết định thiết kế có nhiều lựa chọn (đo trước để có số liệu, rồi hỏi bằng câu hỏi lựa chọn).

## 4. Môi trường

- MATLAB R2025a: `D:\APP\MATLAB\R2025a\R2025a\bin\matlab.exe`, có 5G Toolbox. Chạy không giao diện:
  ```powershell
  cd 'E:\HUST\ET4240E - Truyen Thong Vo Tuyen\Project'
  & 'D:\APP\MATLAB\R2025a\R2025a\bin\matlab.exe' -batch "startup; r=runtests('04_kiem-thu'); fprintf('PASS %d/%d\n',sum([r.Passed]),numel(r))"
  ```
  Cảnh báo `C:\cvx...` và `axes toolbar`: bỏ qua. Tiếng Việt trong console batch lỗi font: bình thường.
- Nhiều file `.m` dùng CRLF: khi sửa bằng script Python, thay `\n` theo kiểu xuống dòng của file.
- Thí nghiệm cài lỗi: viết hàm như `chay_dotbien(goc)`: với mỗi lỗi, đọc file gốc, `strrep` đúng 1 chỗ, ghi bản sao vào thư mục tạm, `addpath` lên đầu, `clear functions`, `runtests` các file test liên quan, `rmpath`. (Các bản cũ ở scratchpad session trước có thể đã mất.)

## 5. Kết quả đã có

| Bước | Trạng thái | Kết quả chính |
|---|---|---|
| 1, 2a | Commit `ea70aa4`, `eb1277c` | SISO-OFDM NR (15 kHz, FFT 512, 288 SC, slot 7680 mẫu); AWGN khớp lý thuyết |
| 2b | Commit `39f4852` | TDL-C 100 ns, DMRS type 1 pos2, LS + ZF; LS tổn thất ~3 dB; `p.luiFFT = 8` |
| 2c | Commit `7779a3a` + **K1 chưa commit** | Preamble ZC L=256 u=25 [CP36; z; z] 548 mẫu; `dongBo`; sai lệch −8..7; test K1 (`catKhung` thiếu mẫu) thêm sau, chưa commit |
| 2d | **Xong, đã commit/push 06/12** | Schmidl-Cox `dongBoCFO` (chuẩn hoá E1·E2, bỏ L−1 mẫu đầu), `buCFO`, `buPhaCPE` (bám pha tuyến tính từ symbol DMRS); CFO ±14 kHz; sai số sát Cramér-Rao; BER từ 18 dB ≈ không CFO |
| 2e | **Xong, đã commit/push 06/12** | `k.catDAC` (cắt I/Q riêng ±1, đầu tiên trong kênh), `chuanHoaPhat` (× `p.gPhat = 0.5`); cắt ~0.03% mẫu, mất 6.0 dB |
| 2f | **Xong, đã commit/push 06/12** | `taoKhung` (preamble anten 1, ×1/√2), DMRS 2 cổng OCC, ước lượng cặp ô (bỏ dốc pha luiFFT trước), ZF/MMSE; BER kém SISO 1.4–1.8 lần với gấp đôi bit; MMSE hơn ZF 7–13%; cài lỗi 9/10 |

Test hiện tại: **63/63 qua**. Nhật nói "chưa commit" cho K1 + 2d + 2e (khoảng 27 dòng `git status`); đề xuất tách 3 commit (K1, 2d, 2e) khi Nhật cho phép.

Quyết định đã chốt (đừng hỏi lại): S3 −8..7; 2d chọn Schmidl-Cox; F3 < 1 kHz; E2(2d) ≤ 1.5; CP1 pha trôi tuyến tính ±0.2 rad/symbol; 2e cắt I/Q riêng, hệ số cố định, SNR theo công suất thật (σ² cố định, SNR thật = snrdB + 20·log10(g)), g = 0.5.

## 6. Việc tiếp theo: bước 2f (MIMO 2x2)

**Nhật đã chốt (05/12/2026):**
- Preamble **chỉ phát từ anten 1** (anten 2 im lặng lúc đó); `dongBoCFO` giữ nguyên, cộng năng lượng 2 anten thu (đã hỗ trợ nhiều cột).
- Cân bằng: **viết cả ZF và MMSE**, vẽ BER để so.
- Từ kế hoạch: DMRS 2 cổng 1000/1001 (CDM nhóm 0, OCC tần số), `nrTDLChannel` 2x2 (`quaKenhTDL` đã có `k.tdl.nRx`, `nTx` lấy từ số cột tx), chia công suất 1/√2 mỗi anten (tổng công suất phát như SISO).

**Còn phải hỏi Nhật trước khi viết test** (đo trước nếu được):
- Ước lượng kênh 2x2 với OCC: trung bình 2 ô liền kề (giả sử kênh phẳng trên 2 sóng mang con) hay cách khác?
- `p.gPhat` cho 2 anten: giữ 0.5 hay đo lại đỉnh I/Q mỗi anten (sau chia 1/√2 đỉnh nhỏ hơn)?
- Lớp (layer): 2 luồng dữ liệu độc lập (ghép kênh không gian), đúng không?
- "MIMO ảo" cho bo 1 kênh (bước 4–5): ghi hướng trong tài liệu hay chưa cần?

**Thứ tự làm:** hỏi → testplan_buoc2f + test → code → chạy test → `chay_buoc2f.m` + hình → cài lỗi → bài tự thử (chạy thật) → 5 tài liệu → README → DỪNG, hỏi commit.

## 7. Vấn đề còn mở

1. Test F3 (2d): lớn nhất đo được 922 Hz, ngưỡng 1 kHz: sát, đổi seed có thể fail.
2. Chưa chạy lint `checkcode` cho code mới 2c–2e.
3. Thứ tự DAC trong kênh (test A2) chưa có lỗi cài thử (công cụ cài lỗi chỉ thay một đoạn liền).
4. 2e: chưa xem lại ảnh `buoc2e_dinh-iq.png`, `buoc2e_chom-sao-dac.png` sau khi vẽ lại với g = 0.5 (số Command Window đã khớp tài liệu).
5. Qua TDL-C, BER còn tốt hơn với g > 0.5 (cắt nhiều); chọn 0.5 vì tràn phổ chưa mô phỏng. Xem lại khi lên bo.

## 8. Ghi chú sau 2f (06/12/2026)

- Nhật vắng, cho Claude tự quyết theo đề xuất và push. Các quyết định tự làm: bỏ dốc pha luiFFT trong ước lượng 2x2 (sai số 1.14% → 0.017%); ngưỡng M5 0.2%; hình chòm sao ở 35 dB. Xem `04_kiem-thu/testplan_buoc2f.md`, mục "Thay đổi".
- Vấn đề mở 2f: phát preamble cả 2 anten cho CFO tốt hơn (RMS 181 so với 272 Hz) – xem lại nếu cần; MMSE cần ước lượng σ² trên bo thật; lỗi cài L8 (CPE chỉ lớp 1) không test nào bắt (chỉ khác độ chính xác).

## 9. Bước 3 (07/12/2026)

- Xong, chờ duyệt, **chưa commit**. 81/81 test. ZMQ PUB/SUB giữa 2 MATLAB trên Windows; kênh AWGN + CFO ở máy phát (`k.n0` cho CFO liên tục); `layKhungTuDong` (cửa sổ nKhung + 547). Chạy thật 30/30 slot.
- Python 3.11.9 (nuget PSF) ở `%LOCALAPPDATA%\Programs\Python311` + pyzmq 27.3.0; `startup.m` tự đặt `pyenv`.
- Phần cứng (bước 4–5): **1 bo N210**, điều khiển bằng **GNU Radio trên Ubuntu** (Ubuntu không có MATLAB). MATLAB (Windows) ghi file fc32 khung phát + giải offline file thu. Tốc độ mẫu bo: **100/13 ≈ 7.6923 MS/s** (Nhật chốt; giữ nguyên mẫu, chỉ đổi p.fs). MIMO trên bo: "ảo", ghép 4 bản ghi.
