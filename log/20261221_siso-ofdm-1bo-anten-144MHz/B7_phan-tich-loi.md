# B7 – Bit lỗi của B6 nằm ở đâu (21/12/2026)

## Mục đích

B6 có EVM trung bình 9,7%: với QPSK, nếu nhiễu chỉ là Gauss thì BER gần như bằng 0. Thế mà vẫn có 264 bit lỗi (0–7 bit mỗi slot). B7 tìm chỗ các bit lỗi dồn vào: sóng mang con nào, symbol nào.

## Lệnh

Claude chạy trên Windows, MATLAB R2025a, cùng `rx.dat` và `tx_ref.mat` như B6. Script mới `07_lo-trinh-5-buoc/buoc-4_usrp-cap/phan_tich_loi.m` chỉ đọc file, không đổi máy thu. Script tự kiểm: tổng bit lỗi phải khớp số `giaiDong` đếm.

```matlab
diary('log/20261221_siso-ofdm-1bo-anten-144MHz/B7_phan-tich-loi.log'); diary on
run('07_lo-trinh-5-buoc/buoc-4_usrp-cap/phan_tich_loi.m')
diary off
```

Log: `B7_phan-tich-loi.log`. Hình: `anh/B7_loi-theo-song-mang.png`.

## Kết quả (số đo thật)

| Mục | Giá trị |
|---|---|
| Tổng bit lỗi | 264 (khớp B6) |
| Số sóng mang con có lỗi | **1 / 288** |
| Sóng mang con đó | Hàng 1 (thấp nhất), **41,6562 MHz** trên bo thu, tức 141,6562 MHz ngoài không khí |
| Bit lỗi ở sóng mang con đó | **264 / 264 (100%)**, EVM 84,7% |
| Hai sóng mang con kế bên | Hàng 2: EVM 36,3%, 0 bit lỗi; hàng 3: EVM 13,6%, 0 bit lỗi |
| Phần còn lại của băng | EVM trung vị 8,1%; mép trên (hàng 277–288) 6,7% |
| Theo symbol | Lỗi rải trên mọi symbol dữ liệu (10–43 bit mỗi symbol), không dồn vào symbol nào |

![Bit lỗi và EVM theo sóng mang con](anh/B7_loi-theo-song-mang.png)

## Nguyên nhân

**Vạch nhiễu ngoài ở ~41,65 MHz** đã thấy ở B2 (cao hơn nền ~25 dB, "ngay mép dưới băng") rơi đúng vào sóng mang con thấp nhất (41,6562 MHz). B3b cho thấy vạch này mất khi tháo anten thu, nên đây là **nhiễu từ bên ngoài**, do anten thu bắt được. Không phải lỗi của máy phát hay máy thu.

Lỗi rải đều trên mọi symbol, nghĩa là nhiễu có mặt suốt bản ghi. Đây là một vạch liên tục, không phải xung.

Bỏ sóng mang con này đi thì **BER = 0** trên 119 slot.

## Kết luận

Hệ SISO-OFDM qua anten không có lỗi hệ thống. Toàn bộ BER 2,96·10⁻⁴ của B6 là do một vạch nhiễu ngoài ở mép dưới băng. EVM mép dưới cao hơn (18,3% trên hàng 1–12) cũng do vạch này rò sang các ô kế bên.
