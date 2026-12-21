# GNU Radio + USRP N210 — Nhật ký các bước

Mỗi bước gồm: tác dụng, lệnh cần chạy, và phần **Kết quả** (tóm tắt output + ảnh chụp). Ảnh lưu trong `docs/img/`.

Trước mọi lệnh GNU Radio/UHD, bật môi trường:

```bash
source ~/apps/GNU/radioconda/bin/activate
```

---

## Bước 0. Cài đặt GNU Radio (đã xong)

Cài GNU Radio, UHD và firmware USRP vào `~/apps/GNU`, không đụng hệ thống.

### 0.1 Cài radioconda

```bash
mkdir -p ~/apps/GNU && cd ~/apps/GNU
curl -L -O https://github.com/radioconda/radioconda-installer/releases/download/2025.03.14/radioconda-2025.03.14-Linux-x86_64.sh
bash ~/apps/GNU/radioconda-2025.03.14-Linux-x86_64.sh -b -p ~/apps/GNU/radioconda
```

### 0.2 Tải firmware/FPGA image cho USRP

```bash
uhd_images_downloader
```

### 0.3 Tạo lệnh tắt `gnu` (bật môi trường + mở GNU Radio Companion)

```bash
echo "alias gnu='source ~/apps/GNU/radioconda/bin/activate && gnuradio-companion'" >> ~/.bashrc
```

**Kết quả:**
- GNU Radio 3.10.12 cài trong `~/apps/GNU/radioconda`.
- Có đủ image cho N210 (`usrp_n210_fw.bin`, `usrp_n210_r4_fpga.bin`…).
- Alias `gnu` đã có trong `~/.bashrc`.

---

## Bước 1. Kết nối và kiểm tra USRP N210

Cho máy tính nói chuyện được với N210 qua cổng mạng dây `eno1`, xác định loại daughterboard (quyết định dải tần dùng được).

### 1.1 Xóa file bộ cài (không bắt buộc)

Giải phóng khoảng 680 MB.

```bash
rm ~/apps/GNU/radioconda-2025.03.14-Linux-x86_64.sh
```

**Kết quả:** _(chưa chạy)_

### 1.2 Đặt IP tĩnh cho cổng mạng nối N210

Tạo cấu hình mạng `usrp` cho `eno1` với địa chỉ `192.168.10.1` (N210 mặc định là `192.168.10.2`). Chỉ làm một lần.

```bash
nmcli con add type ethernet ifname eno1 con-name usrp ipv4.method manual ipv4.addresses 192.168.10.1/24 ipv6.method disabled connection.autoconnect-priority 10
```

(`autoconnect-priority 10`: ưu tiên hơn cấu hình DHCP "Wired connection 1" có sẵn trên máy.)

**Kết quả:** Đã tạo cấu hình mạng `usrp` (UUID `978a2b1e-...`) cho `eno1`, IP tĩnh 192.168.10.1/24. Chưa bật, bật ở mục 1.4.

### 1.3 Tăng buffer mạng

Tránh mất mẫu khi truyền 10 Msps qua Ethernet. Giữ nguyên sau khi khởi động lại.

```bash
printf "net.core.rmem_max=33554432\nnet.core.wmem_max=33554432\n" | sudo tee /etc/sysctl.d/90-usrp.conf && sudo sysctl --system
```

**Kết quả:** _(chưa chạy)_

### 1.4 Cắm N210 và kiểm tra kết nối mạng

Cắm nguồn N210, nối cáp mạng từ N210 vào `eno1`, rồi bật cấu hình và ping thử.

```bash
nmcli con up usrp
ping -c 3 192.168.10.2
```

**Kết quả:** _(chưa chạy)_

### 1.5 Tìm thiết bị

Xác nhận UHD nhìn thấy N210.

```bash
uhd_find_devices
```

**Kết quả:**
- Lần 1: UHD 4.8.0 chạy được nhưng báo `No UHD Devices Found`. Nguyên nhân: cổng `eno1` chưa có link (`/sys/class/net/eno1/carrier` = 0), tức cáp mạng/nguồn bo chưa thông; ping 192.168.10.2 cũng mất 100% gói.
- Lần 2 (sau khi cáp có link, `usrp` tự bật): ping 192.168.10.2 thông (~1–2 ms). `uhd_find_devices` thấy **1 bo**: `type: usrp2`, `addr: 192.168.10.2`, `serial: 320AFE1`.

### 1.6 Đọc thông tin chi tiết của bo

Xem daughterboard (WBX/SBX/CBX/UBX), dải tần, và firmware có khớp UHD không.

```bash
uhd_usrp_probe --args addr=192.168.10.2
```

**Kết quả:**
- Lần 1: `LookupError: No devices found` cho `addr: 192.168.10.2`. Cùng nguyên nhân với 1.5: `eno1` báo `NO-CARRIER` (không có link vật lý).
- Lần 2: đọc được bo.

| Mục | Giá trị | Ý nghĩa |
|---|---|---|
| Bo mẹ | **N210 r4**, serial 320AFE1, MAC 00:80:2f:32:29:fa | Đúng loại bo |
| Firmware / FPGA | 12.4 / 11.1, **không báo lỗi `compat number`** | Không cần nạp lại (bỏ qua 1.7) |
| GPSDO | Không có | Bình thường |
| **RX daughterboard** | **Basic RX**, dải −250…250 MHz, **không có gain, không có tên anten** | Không có bộ trộn RF: chỉ thu được tín hiệu tần số thấp (IF), **không lên được 2.45 GHz** |
| **TX daughterboard** | **Basic TX**, dải −250…250 MHz, **không có gain** | Tương tự: chỉ phát ở tần số thấp |
| ADC | ads62p44, gain số 0–6 dB | Chỉ có gain số rất nhỏ |
| Cảnh báo | Buffer UDP chỉ 212 992 byte (cần chạy mục 1.3); không đặt được ưu tiên luồng | Buffer phải sửa; ưu tiên luồng không quan trọng |

**Hệ quả:** bo này **không có daughterboard RF** (WBX/SBX/UBX…). Loopback qua cáp vẫn làm được nhưng ở tần số trung tần (ví dụ fc = 10 MHz), cổng SMA trên Basic TX/RX (không có `TX/RX`, `RX2`); qua anten thì gần như không làm được. Script/flowgraph phải sửa `fc`, anten, gain.

### 1.7 Nạp lại firmware (chỉ khi 1.6 báo lỗi `compat number`)

Đồng bộ firmware/FPGA trên bo với phiên bản UHD. Nạp xong tắt rồi bật lại nguồn N210, chạy lại 1.6.

```bash
uhd_image_loader --args "type=usrp2,addr=192.168.10.2"
```

**Kết quả:** _(chưa chạy)_

### 1.8 Việc ngoài máy

- [ ] Kiểm tra license MATLAB 5G Toolbox
- [ ] Mượn cáp SMA + bộ suy hao 30 dB (không bao giờ nối thẳng TX vào RX khi thiếu suy hao)
- [ ] Hỏi lab có N210 thứ hai + cáp MIMO không

---

## Bước 2. Loopback cáp trên N210 (bước 4 của repo)

Phát `tx.dat` của Nhật qua `TX/RX` → suy hao 30 dB → `RX2`, ghi lại `rx.dat`. Thông số đã chốt trong repo: `samp_rate = 100e6/13`, không resample, không cần `lo_off`. Code ở `~/Documents/ET4240E_TTVT/github/Nguyen-Minh-Nhat`.

### 2.1 Chạy flowgraph phát/thu

Phát `tx.dat` lặp liên tục và đồng thời ghi `rx.dat` (2 000 000 mẫu ≈ 0.26 s), tự dừng khi đủ. Chỉ chạy khi đã nối **TX/RX → suy hao 30 dB → RX2**. `--fc` phải nằm trong dải daughterboard (biết sau mục 1.6).


> Ghi chú 21/12/2026: `phat_thu_loopback.py` và các `.grc` cho card RF đã xoá khỏi repo (bo dùng card Basic). Nhật ký từ 21/12 ở thư mục `log/`.

```bash
cd ~/Documents/ET4240E_TTVT/github/Nguyen-Minh-Nhat
~/apps/GNU/radioconda/bin/python 03_phan-cung-usrp/phat_thu_loopback.py --fc 2.45e9 --tx-gain 10 --rx-gain 20
```

Muốn dùng giao diện kéo-thả thay cho lệnh trên: gõ `gnu`, mở `03_phan-cung-usrp/phat_thu_loopback.grc`. Flowgraph có thanh trượt gain TX/RX và đồ thị phổ thu từ RX2; bấm chạy, đợi khoảng 1 giây rồi đóng cửa sổ.

Chạy thử không cần bo (bo giả trong GNU Radio): thêm `--gia`. Xem thông số đang dùng: `--in-thong-so`. Trong lúc chạy, nếu terminal in chữ `O`, `U` hoặc `D` là mất mẫu.

**Kết quả:** _(chưa chạy)_

### 2.2 Kiểm nhanh rx.dat ngay trên Ubuntu

In số mẫu, RMS, tỉ lệ bão hoà, số khung tìm thấy, SNR thô và lời khuyên chỉnh gain. Chỉ khi báo "Ổn" mới chép `rx.dat` sang Windows chạy `thu_file.m`.

```bash
cd ~/Documents/ET4240E_TTVT/github/Nguyen-Minh-Nhat
~/apps/GNU/radioconda/bin/python 03_phan-cung-usrp/kiem_rx.py
```

Kiểm một file khác: thêm đường dẫn sau lệnh, ví dụ `... kiem_rx.py 05_du-lieu/iq-tho/rx_lan2.dat`.

**Kết quả:** _(chưa chạy)_
