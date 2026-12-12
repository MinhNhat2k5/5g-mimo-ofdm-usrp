# Thông số bo mạch USRP N210 của nhóm

Cập nhật 10/12/2026. Hai nguồn, ghi rõ từng dòng:
- **[Đọc]**: đọc từ bo bằng `uhd_usrp_probe --args addr=192.168.10.2` (UHD 4.8.0) hoặc từ máy tính.
- **[Hãng]**: thông số danh định của Ettus Research, chưa đo trên bo này.

---

## 1. Bo mẹ (motherboard)

| Thông số | Giá trị | Nguồn |
|---|---|---|
| Loại | USRP N210, **revision r4** (`N210r4`) | [Đọc] |
| Mã phần cứng | 2577 | [Đọc] |
| Serial | 320AFE1 | [Đọc] |
| MAC | 00:80:2f:32:29:fa | [Đọc] |
| Firmware | 12.4 | [Đọc] |
| FPGA image | 11.1 | [Đọc] |
| Tương thích UHD 4.8.0 | Có (không báo lỗi `compat number`), không cần nạp lại | [Đọc] |
| GPSDO | Không có | [Đọc] |
| Nguồn clock | internal (đang dùng), external, mimo | [Đọc] |
| Nguồn thời gian | none, external, mimo | [Đọc] |
| Cảm biến | mimo_locked, ref_locked | [Đọc] |
| FPGA | Xilinx Spartan-3A DSP 3400 | [Hãng] |
| Master clock | 100 MHz cố định; tốc độ mẫu = 100 MHz / số nguyên | [Hãng] |
| ADC | 14 bit, 100 MS/s (codec **ads62p44**, gain số 0–6 dB bước 0.5, tinh 0–0.5 dB bước 0.1) | [Đọc] tên codec + gain; [Hãng] số bit, tốc độ |
| DAC | 16 bit, 400 MS/s (codec **ad9777**, không có gain) | [Đọc] tên codec; [Hãng] số bit, tốc độ |
| Băng thông qua Gigabit Ethernet | tối đa khoảng 25 MS/s (16 bit) mỗi chiều | [Hãng] |

## 2. Bộ xử lý số trong FPGA (DSP)

| Khối | Số lượng | Dải dịch tần số | Nguồn |
|---|---|---|---|
| RX DSP (DDC) | 2 (RX DSP 0, 1) | −50 … +50 MHz | [Đọc] |
| TX DSP (DUC) | 1 (TX DSP 0) | −200 … +200 MHz | [Đọc] |

Hệ quả: thu được **2 luồng cùng lúc**, phát chỉ **1 luồng phức** (phần thực ra cổng A, phần ảo ra cổng B khi dùng frontend `AB`).

## 3. Daughterboard

### 3.1 Phía thu: **Basic RX** (ID 0x0001, serial 3205138) [Đọc]

| Frontend | Kiểu nối | Dải tần | Băng thông | Gain analog | Anten | LO offset |
|---|---|---|---|---|---|---|
| AB | IQ (A = I, B = Q) | −250 … 250 MHz | 500 MHz | Không có | (trống) | Không |
| BA | QI | −250 … 250 MHz | 500 MHz | Không có | (trống) | Không |
| A | I (chỉ cổng A, tín hiệu thực) | −250 … 250 MHz | 250 MHz | Không có | (trống) | Không |
| B | Q (chỉ cổng B, tín hiệu thực) | −250 … 250 MHz | 250 MHz | Không có | (trống) | Không |

### 3.2 Phía phát: **Basic TX** (ID 0x0000, serial 3205142) [Đọc]

| Frontend | Kiểu nối | Dải tần | Băng thông | Gain analog | Anten | LO offset |
|---|---|---|---|---|---|---|
| AB | IQ | −250 … 250 MHz | 500 MHz | Không có | (trống) | Không |
| BA | QI | −250 … 250 MHz | 500 MHz | Không có | (trống) | Không |
| A | I | −250 … 250 MHz | 250 MHz | Không có | (trống) | Không |
| B | Q | −250 … 250 MHz | 250 MHz | Không có | (trống) | Không |

**Ý nghĩa:** Basic TX/RX **không có tầng RF** (không bộ trộn, không LO, không khuếch đại, không bộ lọc chọn băng). DAC/ADC nối thẳng ra đầu SMA. Không phát được ở GHz; chỉ làm việc ở tần số thấp (thực tế đến khoảng 100–200 MHz).

## 4. Mặt bo (quan sát)

| Cổng | Dùng cho |
|---|---|
| RF1, RF2 (SMA, mặt trước) | Đầu tín hiệu nối với card Basic bên trong. **Chưa xác định** chính xác RF1/RF2 nối với cổng A/B nào của Basic TX/RX |
| Gigabit Ethernet | Nối máy tính (đang dùng) |
| MIMO | Nối 2 N210 với nhau (không dùng) |
| REF IN | Clock tham chiếu 10 MHz ngoài (không dùng) |
| PPS IN | Xung 1 giây (không dùng) |
| 6 LED A–F | Trạng thái bo |

## 5. Anten có sẵn

| Thông số | Giá trị | Nguồn |
|---|---|---|
| Loại | **VERT400** | Quan sát |
| Băng tần | 144 MHz, 400 MHz, 1200 MHz | [Hãng] |
| Dùng được với Basic TX/RX | Chỉ băng **144 MHz** (phát `fc` = 144 MHz; thu bằng lấy mẫu dưới, ảnh rơi về 144 − 100 = **44 MHz**) | Suy luận, **chưa thử** |
| Lưu ý | 144–146 MHz là băng nghiệp dư: hỏi thầy/lab trước khi phát qua anten | |

## 6. Kết nối mạng với máy tính

| Thông số | Giá trị | Nguồn |
|---|---|---|
| IP bo | 192.168.10.2 (subnet/gateway trên bo: 255.255.255.255) | [Đọc] |
| Cổng máy tính | `eno1`, cấu hình NetworkManager `usrp`, IP tĩnh 192.168.10.1/24 | [Đọc] |
| Ping | ~1–2 ms | [Đọc] |
| Khung UDP | recv/send 1472 byte | [Đọc] |
| Buffer UDP | 212 992 byte, **chưa tăng** (UHD muốn rmem 50 MB, wmem 2.5 MB) | [Đọc] |
| Cảnh báo khác | Không đặt được ưu tiên luồng (`pthread_setschedparam`), không ảnh hưởng ở 7.69 MS/s | [Đọc] |

## 7. Thông số chạy đã chốt / cần sửa

| Mục | Giá trị | Trạng thái |
|---|---|---|
| Tốc độ mẫu | 100e6/12 ≈ 8.333 MS/s | Chốt 12/12/2026, thay 100e6/13 ([lý do](../../07_lo-trinh-5-buoc/buoc-4_usrp-cap/tai-lieu/NGUON-GOC-THAM-SO.md)) |
| Tần số | Phát 144 MHz, thu đặt 44 MHz | Chốt; đã có trong `phat_thu_mimo.py`. Script và flowgraph `loopback` cũ để 2.45 GHz, **không dùng được** |
| Subdev | `A:A` cả phát và thu | **Giả định**, kiểm ở bước A1 rồi ghi kết quả vào đây. Card Basic không có tên anten `TX/RX`, `RX2` |
| Gain TX/RX | | **Không có tác dụng** (không có gain analog); chỉnh biên độ bằng file phát và gain số ADC |
