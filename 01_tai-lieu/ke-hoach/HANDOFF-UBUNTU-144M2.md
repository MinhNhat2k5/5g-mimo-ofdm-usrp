# HANDOFF – Đo lại SISO-OFDM qua anten ở 144,2 MHz (Ubuntu)

Viết 21/12/2026 trên Windows, cho session trên **Ubuntu (GNU Radio + UHD, không MATLAB)**. **Đọc hết file này trước khi làm gì.**
Bối cảnh chung: [HANDOFF-MIMO.md](HANDOFF-MIMO.md). Lần đo trước và kết quả giải mã: [`log/20261221_siso-ofdm-1bo-anten-144MHz/`](../../log/20261221_siso-ofdm-1bo-anten-144MHz/README.md) (B6, B7). Handoff Windows trước đó ([HANDOFF-SISO-WINDOWS.md](HANDOFF-SISO-WINDOWS.md)) đã làm xong.

## 1. Tóm tắt

Lần đo 21/12/2026 ở 144 MHz (một bo, hai anten VERT400) đã giải mã trên Windows:

| Mục | Kết quả (số đo thật) |
|---|---|
| Slot giải được | 119 |
| EVM trung bình | **9,7%** (đạt, ngưỡng < 15%) |
| BER | 2,96·10⁻⁴ (264 bit lỗi) |
| Bit lỗi nằm ở đâu (B7) | **Cả 264 bit** ở 1/288 sóng mang con: ô thấp nhất, 41,656 MHz trên bo thu |
| Nguyên nhân | Vạch nhiễu ngoài ~41,65 MHz (thấy ở B2, mất khi tháo anten ở B3b) rơi đúng mép dưới băng |
| Bỏ ô đó | BER = 0 |

**Việc của session này:** đo lại y hệt nhưng **dời cả băng lên 200 kHz**: phát **144,2 MHz**, thu **44,2 MHz**. Băng mới trên bo thu là 41,856–46,544 MHz, mép dưới cách vạch 41,65 MHz khoảng 206 kHz (~12 sóng mang con). Kỳ vọng BER = 0 (chưa chắc: 0 lỗi trên ~889 000 bit chỉ cho biết BER < ~3·10⁻⁶).

Không cần sửa code bo: `phat_thu_mimo.py` đã có `--tx-fc`, `--rx-fc`.

## 2. Quy tắc làm việc (bắt buộc)

1. **Không commit, push, tạo nhánh, merge** khi Nhật chưa đồng ý rõ cho đúng lần đó. Commit message **không** có dòng ghi công Claude hay Co-Authored-By.
2. **Không tự chạy lệnh lên bo.** Claude giải thích → đưa lệnh → Nhật tự chạy và dán kết quả → tóm tắt → hỏi rồi mới làm bước tiếp.
3. Báo lỗi trước khi sửa (lỗi gì, bằng chứng, các cách, đề xuất). Test trước code. Tiếng Việt. Chỉ ghi số đo thật.
4. Làm từng bước nhỏ, xong thì dừng chờ duyệt. Viết chat ngắn, rõ.
5. **Log ghi thẳng vào thư mục buổi trong repo** (`log/YYYYMMDD_ten-buoi/`, quy ước ở [`log/README.md`](../../log/README.md)): mỗi lệnh một `Bx_ten.log` (tee, không sửa tay) + `Bx_ten.md` (lệnh, mục đích, kết quả, kết luận). Không để log ngoài repo.
6. **An toàn bo:** giữ thiết lập anten như lần trước; không nối thẳng RF1 sang RF2.

## 3. Thiết lập (giữ như lần 21/12, chỉ đổi tần số)

| Mục | Giá trị |
|---|---|
| Bo | Bo 1, N210 r4 serial 320AFE1, IP 192.168.10.2, card Basic TX + Basic RX, subdev `A:A` |
| Anten | 2 × VERT400, RF1 phát, RF2 thu, cùng mặt bo, cách ~10 cm, dựng đứng |
| Tần số | **Phát 144,2 MHz, thu 44,2 MHz** (trước: 144 / 44) |
| Tốc độ mẫu | 100e6/12 ≈ 8,333 MS/s |
| File phát | `05_du-lieu/iq-tho/tx.dat` (trên git, không tạo lại) |
| Biên độ | `--bien-do 1.0` (lần trước: không bão hoà, RMS 0,0021) |
| File thu | `rx_144M2.dat` (tên mới, để không đè `rx.dat` cũ) |

## 4. Lệnh từng bước

### B0 – Chuẩn bị (mỗi lần mở terminal)

```bash
source ~/apps/GNU/radioconda/bin/activate
cd ~/Documents/ET4240E_TTVT/github/Nguyen-Minh-Nhat
git status                      # có file sửa dở thì báo trước khi pull
git fetch origin && git checkout main && git pull
BUOI=log/$(date +%Y%m%d)_siso-ofdm-1bo-anten-144M2
mkdir -p $BUOI/anh $BUOI/du-lieu
```

Mở terminal mới thì chạy lại 2 dòng đầu và dòng `BUOI=...` (thư mục đã tạo thì `mkdir -p` không làm gì).

### B1 – Kiểm buffer UDP và ping bo

```bash
sysctl net.core.rmem_max net.core.wmem_max 2>&1 | tee $BUOI/B1a_buffer-udp.log
ping -c 3 192.168.10.2 2>&1 | tee $BUOI/B1b_ping-bo1.log
```

Đạt khi: `rmem_max = 50000000`, `wmem_max = 2500000`; ping 3/3. Nếu buffer về giá trị cũ:

```bash
printf "net.core.rmem_max=50000000\nnet.core.wmem_max=2500000\n" | sudo tee /etc/sysctl.d/90-usrp.conf && sudo sysctl --system
```

### B2 – Phổ nền (chưa phát)

Flowgraph cũ vẫn dùng được: thu ở 44 MHz, hiện 39,8–48,2 MHz, phủ hết băng mới 41,856–46,544 MHz.

```bash
python 03_phan-cung-usrp/pho_nen_44mhz.py 2>&1 | tee $BUOI/B2_pho-nen.log
```

Chụp cửa sổ phổ → `$BUOI/anh/B2_pho-nen.png`. Đọc:
- Vạch 41,65 MHz và 40,4 MHz còn không, cao bao nhiêu (lần trước ~−96 và ~−93 dB, nền ~−120 dB).
- **Trong 41,86–46,54 MHz có vạch lạ nào không.** Có thì dừng, báo lại (có thể phải dời tần số khác).

Đóng cửa sổ để dừng.

### B3 – Phát OFDM ở 144,2 MHz và ghi file thu

```bash
python 03_phan-cung-usrp/phat_thu_mimo.py --addr 192.168.10.2 --tx tx.dat --rx rx_144M2.dat \
    --tx-fc 144.2e6 --rx-fc 44.2e6 --bien-do 1.0 2>&1 | tee $BUOI/B3_phat-thu-ofdm-144M2.log
```

Đạt khi log có:
- `TX: 8333333.33 S/s, bo 1 144.200 MHz` và `RX: 8333333.33 S/s, bo 1 44.200 MHz`.
- `Đã ghi .../05_du-lieu/iq-tho/rx_144M2.dat: 1000000 mẫu (120.0 ms)`.
- Không có chữ `O`, `U`, `D`, `L` lẻ (overflow, underflow, mất gói). Cảnh báo `pthread_setschedparam` là bình thường (lần trước cũng có).

### B4 – Kiểm nhanh file thu

```bash
python 03_phan-cung-usrp/kiem_rx.py 05_du-lieu/iq-tho/rx_144M2.dat 2>&1 | tee $BUOI/B4_kiem-rx.log
```

Đạt khi: ~121 khung, chạm biên 0%, RMS ~0,002 (cùng mức lần trước). Bỏ qua dòng "SNR thô" (lỗi đã biết: bản ghi không có đoạn lặng).

### B5 – Đưa file thu lên git để giải trên Windows

`*.dat` bị `.gitignore` chặn; chỉ bản này đưa lên bằng `-f` như lần trước. **Hỏi Nhật trước khi commit/push.**

```bash
cp 05_du-lieu/iq-tho/rx_144M2.dat $BUOI/du-lieu/
ls -l $BUOI/du-lieu/rx_144M2.dat         # phải đúng 8000000 byte
git add -f $BUOI/du-lieu/rx_144M2.dat
git add $BUOI
git commit -m "Đo lại SISO-OFDM qua anten ở 144,2 MHz (B1-B4), rx_144M2.dat"
git push origin main
```

Viết `README.md` của buổi (bảng các bước, như `log/20261221_siso-ofdm-1bo-anten-144MHz/README.md`) và các `Bx_*.md` trước khi commit; thêm dòng buổi mới vào `log/README.md`.

## 5. Việc trên Windows sau đó (để session Windows làm)

Chép `log/<buoi>/du-lieu/rx_144M2.dat` sang `05_du-lieu/iq-tho/`, rồi trong MATLAB ở thư mục `Project` (ghi log bằng `diary` vào thư mục buổi):

```matlab
tenFile = 'rx_144M2.dat'; run('07_lo-trinh-5-buoc/buoc-4_usrp-cap/thu_file.m')
tenFile = 'rx_144M2.dat'; fThu = 44.2e6; run('07_lo-trinh-5-buoc/buoc-4_usrp-cap/phan_tich_loi.m')
thuMucAnh = 'log/<buoi>/anh'; tienTo = 'B8_'; run('07_lo-trinh-5-buoc/buoc-4_usrp-cap/ve_hinh_bao_cao.m')   % 6 hình báo cáo
```

`phan_tich_loi.m` mới nhận `fThu` (mặc định 44e6) để tính đúng tần số từng sóng mang con.

| Mục | Đạt khi |
|---|---|
| EVM trung bình | < 15% (lần trước 9,7%) |
| BER | Kỳ vọng 0; ghi số thật |
| EVM mép dưới (hàng 1–12) | Gần mức giữa băng (~8%), không còn vọt lên 18% như lần trước |

## 6. Nếu kết quả không như mong đợi

| Hiện tượng | Có thể do | Hướng xử lý (báo Nhật trước) |
|---|---|---|
| Log không hiện 144.200 / 44.200 MHz | Gõ sai tham số | Kiểm lại lệnh B3 |
| B2 thấy vạch lạ mới trong băng | Nhiễu ngoài thay đổi | Chọn tần số khác, đo lại B2 |
| BER vẫn ≠ 0 | Lỗi theo sóng mang con khác, hoặc nhiễu xung | `phan_tich_loi.m` trên Windows chỉ ra ô và symbol |
| Ít khung hơn 121, RMS thấp hơn nhiều | Anten bị xê dịch | Kiểm anten, đo lại B3 |

## 7. Vấn đề còn mở (không chặn việc này)

| Vấn đề | Trạng thái |
|---|---|
| `kiem_rx.py`: "SNR thô" sai khi bản ghi không có đoạn lặng | Đã báo, chưa sửa |
| SISO hai bo có khoảng cách | Cần USB-LAN Gigabit hoặc switch (+ đổi IP bo 2 thành 192.168.10.3) |
| MIMO 2x2 đồng thời | Cần cáp MIMO (lab chưa có) |
| Ngưỡng BER cho đo bo thật | Chưa chốt; đề xuất BER thô < 10⁻³ (chưa duyệt) |
| Ảnh chụp thật bo + anten cho báo cáo | Chưa có |
