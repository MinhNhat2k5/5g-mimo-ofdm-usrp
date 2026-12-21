# Testplan bước 4e – Script phát/thu đồng bộ hai bo N210 (bước B4 của kế hoạch MIMO)

Trạng thái: Nhật duyệt 12/12/2026. Script đã viết. Nhóm W: 9/9 qua. Nhóm U: **chưa chạy**, cần Ubuntu. Test MATLAB: 126/126.
Kế hoạch: [KE-HOACH-MIMO-2BO.md](../01_tai-lieu/ke-hoach/KE-HOACH-MIMO-2BO.md). Máy phát: [4b](testplan_buoc4b.md). Máy thu: [4c](testplan_buoc4c.md).

## Lỗi phải tránh: khoảng lặng lặp lại trong bản ghi

File phát có 76 923 mẫu lặng ở đầu. Nếu phát lặp cả file (như `phat_thu_loopback.py`), khoảng lặng cũng lặp lại giữa bản ghi. `giaiDong` chỉ bỏ khoảng lặng **đầu tiên**, nên ở các khoảng sau nó cắt ra slot rác từ nhiễu.
Đo ngày 12/12/2026, MIMO, H = [1 0.5; 0.4 1], nhiễu rất nhỏ:

| Bản ghi chứa | Slot giải ra | Slot rác (BER > 0,1) | BER trung bình |
|---|---|---|---|
| 1 vòng file | 19 | 0 | 0 |
| 2 vòng | 45 | 6 | 0,067 |
| 3 vòng | 72 | 13 | 0,090 |

SISO cũng bị: 2 vòng cho 44 slot, 6 slot rác. Một bản ghi 2 000 000 mẫu chứa khoảng 8 vòng, nên kết quả trên bo thật sẽ sai dù đường truyền tốt.
**Cách tránh (đề xuất):** script bỏ qua đoạn lặng đầu file rồi chỉ lặp phần khung. Bản ghi khi đó gồm toàn khung nối liền, máy phát và máy thu MATLAB không phải sửa.

## Yêu cầu

Các mục ghi **(đề xuất)** đã được duyệt cùng testplan.

- **Script mới `03_phan-cung-usrp/phat_thu_mimo.py`**, chạy trên Ubuntu bằng GNU Radio + UHD. Dùng cho cả hai bước:
  - C3, MIMO: hai bo (mặc định).
  - C1, SISO: một bo, `--addr 192.168.10.2 --tx tx.dat --rx rx.dat`.
- **Thông số mặc định:**

| Tham số | Mặc định | Ghi chú |
|---|---|---|
| `--addr` | 192.168.10.2 192.168.10.3 | Bo chủ đứng trước |
| `--tx`, `--rx` | `tx0.dat tx1.dat`, `rx0.dat rx1.dat` | Số file phải bằng số bo |
| `--tx-fc`, `--rx-fc` | 144e6, 44e6 | Tần số đặt ở hai phía khác nhau vì ADC gập phổ |
| `--tx-subdev`, `--rx-subdev` | `A:A`, `A:A` | **Giả định**, sửa theo kết quả A1 |
| `--bien-do` | 0,1 | Nhân vào mẫu phát; trong khoảng (0; 1]. Bắt đầu nhỏ cho an toàn **(đề xuất)** |
| `--nsamp` | 1 000 000 | Mỗi bo, khoảng 0,12 s và 121 khung |
| `--bo-lang` | 76 923 | Số mẫu lặng đầu file bị bỏ qua |
| `--gia` | tắt | Bo giả: kênh 2x2 + nhiễu trong GNU Radio |

- Tốc độ mẫu cố định 100e6/12. Không đặt tên anten, không đặt gain RF, vì card Basic không có.
- **Đồng bộ (hai bo):**
  1. Bo 2 lấy nguồn nhịp và nguồn thời gian là `mimo`. `uhd_usrp_probe` của bo 1 đã liệt kê hai nguồn này và cảm biến `mimo_locked`.
  2. Đợi `mimo_locked` của bo 2 báo đã khoá, tối đa 2 s. Không khoá thì **dừng, không phát**.
  3. Đặt thời gian bo 1 về 0, rồi kiểm thời gian hai bo lệch < 10 ms. Đây chỉ là kiểm thô, vì hai lần đọc cách nhau cỡ ms.
  4. Phát và thu đều bắt đầu ở **thời điểm hẹn trước**: mọi kênh phát cùng lúc, mọi kênh thu cùng lúc và sau kênh phát 0,1 s. Nhờ vậy hai file thu thẳng hàng theo mẫu.
- **Kiểm trước khi chạm vào bo:** đủ file phát, hai file phát dài bằng nhau, biên độ sau khi nhân ≤ 1. Sai thì báo lỗi rõ và thoát.
- **Tự dừng** khi mọi file thu đủ `nsamp` mẫu, hoặc khi quá giờ. Thiếu mẫu thì báo lỗi.
- In tốc độ mẫu và tần số **thật** mà UHD trả về; cảnh báo nếu tốc độ lệch với 100e6/12.
- **Sửa số in ra ở MATLAB:** các dòng ghi "100/13 MS/s" trong `ghi_tx_mimo.m`, `ghi_tx_file.m`, `thu_file.m`, và `FS` trong `kiem_rx.py` đổi sang 100/12. Chỉ là chữ và số ms in ra, dữ liệu không đổi.
- `phat_thu_loopback.py` và hai file `.grc` cũ giữ nguyên, ghi trong README là không dùng với card Basic **(đề xuất)**. Cập nhật 21/12/2026: đã xoá khỏi repo.

## Bảng test

File test: `test_phat_thu_mimo.py`. Máy Windows không có GNU Radio, nên test chia hai nhóm:
- **Nhóm W** chạy ở mọi máy. Thay `gnuradio` bằng một bản giả chỉ ghi lại các lệnh được gọi, để kiểm script ra lệnh cho UHD đúng hay không.
- **Nhóm U** cần GNU Radio thật, **Nhật chạy trên Ubuntu**. Trên Windows các test này tự bỏ qua.

| ID | Nhóm | Kiểm tra | Căn cứ |
|---|---|---|---|
| W1 | W | Mặc định: tốc độ 8333333,33; phát 144e6, thu 44e6; hai địa chỉ đúng thứ tự; biên độ 0,1 | Thông số đã chốt |
| W2 | W | Thiếu file phát; số file khác số bo; hai file dài khác nhau; `--bien-do` bằng 0 hoặc 1,5; đỉnh vượt 1; file phát 1 hoặc 2 chứa NaN: thoát có mã lỗi, **không tạo khối UHD nào** | Kiểm trước khi chạm vào bo |
| W3 | W | Hai bo: nguồn nhịp và thời gian của bo 2 là `mimo`, ở cả khối phát và khối thu; bo 1 không bị đổi | Đồng bộ |
| W4 | W | `mimo_locked` luôn trả sai: thoát có mã lỗi, flowgraph không chạy | Không phát khi chưa khoá |
| W5 | W | Phát và thu đều có thời điểm bắt đầu hẹn trước; thu sau phát 0,1 s; hẹn giờ sau khi đặt lại thời gian bo | Hai file thẳng hàng |
| W6 | W | Mỗi kênh phát đặt 144e6, mỗi kênh thu đặt 44e6; subdev đặt cho từng bo; **không** gọi đặt anten hay gain | Card Basic |
| W7 | W | File phát được lặp từ mẫu 76 923, không lặp đoạn lặng | Lỗi nêu ở đầu file này |
| W8 | W | Một bo (`--addr` một địa chỉ): 1 kênh phát, 1 kênh thu, không gọi nguồn `mimo`, không đọc `mimo_locked` | Bước C1 |
| W9 | W | Kênh phát 0 nối `tx0.dat`, kênh 1 nối `tx1.dat`; tương tự phía thu | Không tráo bo |
| U1 | U | `--gia`, 300 000 mẫu: hai file đúng 8·300 000 byte, tự dừng | Không treo |
| U2 | U | `--gia`: preamble xuất hiện đều mỗi 8228 mẫu ở cả hai file, không có khoảng lặng, cùng vị trí ở hai file (lệch 0 mẫu) | Khung nối liền và thẳng hàng |
| U3 | U | `--gia` với một bo: một file, đúng độ dài | Bước C1 |
| — | | Test MATLAB (126) và test Python cũ của `kiem_rx` vẫn qua | Không phá phần đã có |

Kiểm cuối: Nhật chép hai file của U1 sang Windows, chạy `thu_mimo.m`: BER = 0 ở cả hai luồng, không có slot rác.

## Giới hạn

- Nhóm W chỉ chứng minh script **gọi đúng lệnh**. Bo có thật sự thẳng hàng hay không phải đo ở C2, dung sai 3 mẫu.
- Bản ghi không còn khoảng lặng, nên "SNR thô" của `kiem_rx.py` không dùng được với file của script này. Dùng SNR do `thu_mimo.m` in.
- Trước A1 chưa biết subdev đúng. Chạy với subdev sai thì không thu được tín hiệu.

## Thay đổi

- 12/12/2026: trước khi có script, cả 9 test nhóm W fail như mong đợi.
- 12/12/2026: W4 hỏng vì test bắt `SystemExit` nhưng không ghi lại thông báo của nó, nên không thấy chữ "mimo". W9 hỏng vì bản giả trả **cùng một** khối nhân biên độ cho cả hai kênh, nên không phân biệt được hai đường. Sửa trên bản sao ngoài repo: 9/9 qua; cố ý tráo hai file phát thì W9 fail đúng như phải thế. Nhật đồng ý, đã sửa vào repo. Yêu cầu giữ nguyên.
- 12/12/2026: NaN ở file phát thứ hai lọt qua `kiem_truoc`, vì `max` của Python bỏ qua NaN khi nó không đứng đầu. Thêm hai ca NaN vào W2 (ca file 2 fail trước khi sửa), rồi đổi sang `np.max` và báo lỗi riêng cho file hỏng. Nhật đồng ý.
