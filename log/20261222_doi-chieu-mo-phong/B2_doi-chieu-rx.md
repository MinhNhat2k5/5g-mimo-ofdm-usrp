# B2 – Đối chiếu rx.dat (bo thật) với mô phỏng ở cùng SNR (22/12/2026)

## Mục đích

Kiểm bo thật có cư xử đúng như mô hình không: mô phỏng kênh phẳng + nhiễu trắng ở **đúng SNR đo trên bo**, giải bằng cùng máy thu, rồi so EVM/BER. Không đo lại: dùng `rx.dat` của buổi 21/12/2026 (SISO qua anten 144 MHz, biên độ 1,0).

SNR lấy từ ô FFT trống (`doSNR`), độc lập với EVM; suy SNR từ EVM thì mô phỏng chắc chắn khớp EVM, đối chiếu thành vòng tròn.

## Lệnh

Claude chạy trên Windows, MATLAB R2025a. Logic ở `02_mo-phong/doi-chieu/doiChieuMoPhong.m` (testplan `04_kiem-thu/testplan_doi-chieu.md`, test D1–D3 qua, xem `B1_runtests-matlab.log`).

```matlab
diary('log/20261222_doi-chieu-mo-phong/B2_doi-chieu-rx.log'); diary on
thuMucAnh = 'log/20261222_doi-chieu-mo-phong/anh'; tienTo = 'B2_';
run('07_lo-trinh-5-buoc/buoc-4_usrp-cap/doi_chieu_mo_phong.m')
diary off
```

## Kết quả

| Chỉ số | Bo thật | Mô phỏng cùng SNR |
|---|---|---|
| Số slot giải được | 119 | 119 |
| SNR đo ô trống | 24,18 dB | 24,17 dB |
| EVM trung bình | 9,68 % | 8,23 % |
| BER | 2,96·10⁻⁴ | 0 |
| **EVM trung vị ô 4–288** (bỏ 3 ô gần vạch nhiễu) | **8,13 %** | **8,27 %** |
| EVM ô 1, 2, 3 | 84,7 / 36,3 / 13,6 % | 8,7 / 7,6 / 8,5 % |

![EVM theo sóng mang con, bo thật so với mô phỏng](anh/B2_doi-chieu-mo-phong.png)

## Nhận xét

1. **Bỏ 3 ô gần vạch nhiễu thì bo khớp mô phỏng: 8,13 % so với 8,27 %** (lệch 0,14 điểm %). Bo thật cư xử đúng như mô hình kênh phẳng + nhiễu trắng.
2. Toàn bộ chênh lệch EVM trung bình (9,68 % so với 8,23 %) và toàn bộ BER nằm ở 3 ô thấp nhất, đúng chỗ vạch nhiễu ngoài 41,65 MHz (B7 buổi 21/12). Mô phỏng sạch không có chỗ xấu ở mép dưới, nên đây không phải lỗi của máy thu.
3. Ở mép trên (khoảng 45,8–46,3 MHz) bo tốt hơn mô phỏng ~2 điểm %. Giả thuyết, **chưa kiểm**: nhiễu thật không trắng, thấp hơn ở xa tâm do bộ lọc CIC của bo (ghi chú trong `doSNR.m`). Nếu đúng, SNR đo ở ô trống (nằm ngoài băng) cao hơn SNR thật ở giữa băng.
4. SNR đo ô trống (24,2 dB) cao hơn SNR suy từ EVM: EVM 8,1 % ứng với ~21,8 dB, chênh ~2,4 dB. Mô phỏng nhiễu trắng cũng có khoảng chênh này (EVM 8,2 % ở 24,2 dB), nên nguyên nhân không phải nhiễu của bo. Có lẽ do ước lượng kênh từ DMRS cũng dính nhiễu, làm EVM tăng thêm: khảo sát bước 4d (đường MIMO) đo được hệ số k ≈ 1,67, tức ~2,2 dB. Chưa đo riêng hệ số này cho SISO. Con số ~20 dB ở B6 thấp hơn nữa vì EVM ở đó gộp cả 3 ô hỏng.

## Kết luận

**Đạt.** Ở cùng SNR, EVM trên bo khớp mô phỏng trong 0,14 điểm % (ngoài 3 ô bị vạch nhiễu ngoài). Đây là bảng đối chiếu mô phỏng – thực tế cho báo cáo.
