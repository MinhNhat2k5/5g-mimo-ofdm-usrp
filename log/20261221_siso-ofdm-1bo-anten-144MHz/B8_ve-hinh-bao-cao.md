# B8 – Bộ hình cho báo cáo từ rx.dat (21/12/2026)

## Mục đích

Có đủ hình cho báo cáo LaTeX/PowerPoint về lần thu SISO qua anten 144 MHz: EVM theo slot, phổ, đồng bộ khung, chòm sao trước/sau cân bằng, đáp ứng kênh, chòm sao gộp mọi slot.

## Lệnh

Claude chạy trên Windows, MATLAB R2025a, cùng `rx.dat` và `tx_ref.mat` như B6. Script mới `07_lo-trinh-5-buoc/buoc-4_usrp-cap/ve_hinh_bao_cao.m` chỉ đọc file và vẽ. Nó gọi đúng các hàm của máy thu (`giaiDong`, `layKhungTuDong`, `uocLuongKenh`, `canBang`, `buPhaCPE`), nên số trên hình khớp B6.

```matlab
diary('log/20261221_siso-ofdm-1bo-anten-144MHz/B8_ve-hinh-bao-cao.log'); diary on
thuMucAnh = 'log/20261221_siso-ofdm-1bo-anten-144MHz/anh'; tienTo = 'B8_';
run('07_lo-trinh-5-buoc/buoc-4_usrp-cap/ve_hinh_bao_cao.m')
diary off
```

Đo ở tần số khác (ví dụ 144,2 MHz) thì đặt thêm `tenFile = 'rx_144M2.dat'; fThu = 44.2e6;` trước khi chạy.

## Hình (đều trong `anh/`)

| Ảnh | Nội dung | Đọc được gì |
|---|---|---|
| `B8_evm-theo-slot.png` | EVM (trên) và bit lỗi (dưới) từng slot | EVM 8–14,7%, mọi slot dưới ngưỡng 15%, không trôi theo thời gian; bit lỗi 0–7 mỗi slot |
| `B8_pho-tin-hieu-thu.png` | Phổ công suất cả dải thu (Welch, 4096 điểm) | Băng tín hiệu 41,656–46,344 MHz phẳng; vạch 40,4 MHz rõ ngoài băng; vạch 41,65 MHz nằm dưới mức tín hiệu ở mép dưới |
| `B8_tuong-quan-preamble.png` | Tương quan chuẩn hoá với preamble ZC trên cả bản ghi và quanh một đỉnh | 121 đỉnh vượt ngưỡng 0,15, đỉnh trung vị 0,69; hai đỉnh phụ ở ±256 mẫu do preamble có dạng [z; z] |
| `B8_chom-sao-truoc-sau.png` | Chòm sao slot 1 trước và sau cân bằng | Trước: một vòng tròn (pha kênh quay theo tần số). Sau LS + ZF + bù pha: 4 cụm QPSK, EVM 9,5% |
| `B8_dap-ung-kenh.png` | Biên độ, pha kênh ước lượng từ DMRS, slot 1 | Biên độ gần phẳng (dao động ~1 dB), tụt ~3,5 dB ở 3 sóng mang con thấp nhất; pha giảm tuyến tính = trễ thuần |
| `B8_chom-sao-moi-slot.png` | Chòm sao gộp 119 slot, tô cam sóng mang con 41,656 MHz | Điểm cam (ô bị vạch nhiễu) rải khắp mặt phẳng; 287 ô còn lại gọn trong 4 cụm |

## Nhận xét

1. Hình chòm sao trước cân bằng là một vòng tròn vì pha kênh quay đều theo tần số (hình đáp ứng kênh, pha tuyến tính). Độ dốc gồm trễ truyền và 8 mẫu lùi cửa sổ FFT (`p.luiFFT`) cố ý. Sau cân bằng vòng tròn thu về 4 điểm: ước lượng kênh từ DMRS làm đúng việc.
2. Biên độ kênh tụt ở mép dưới (~3,5 dB ở ô thấp nhất) có thể do vạch nhiễu làm sai ước lượng LS ở ô DMRS đó, hoặc do bộ lọc của bo ở mép băng. **Chưa tách được** hai nguyên nhân; đo lại ở 144,2 MHz sẽ trả lời (nếu hết tụt thì là do vạch nhiễu).
3. Ngay ngoài mép băng, phổ chỉ thấp hơn trong băng ~14 dB rồi giảm dần ra hai bên. Có lẽ đây là đuôi phổ của OFDM không lọc (máy phát không có cửa sổ hay bộ lọc định dạng), không phải nền nhiễu. Chưa kiểm bằng cách so với phổ của `tx.dat`.

## Kết luận

Đủ 6 hình cho phần kết quả SISO. Ảnh kết quả chính cho báo cáo: `B8_evm-theo-slot.png`, `B8_chom-sao-truoc-sau.png`, `B8_chom-sao-moi-slot.png`.
