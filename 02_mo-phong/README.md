# 02 – Mô phỏng (MATLAB)

Chuỗi xử lý: `tham-so` → `may-phat` → `kenh-truyen` → `may-thu`.

| Thư mục | Nội dung | Phụ trách |
|---|---|---|
| `tham-so/` | `nrParams.m`: mọi tham số 5G NR (FFT, CP, số sóng mang con, DMRS...) | Cả nhóm |
| `may-phat/` | bit → QAM → lưới 5G + DMRS → IFFT → CP | A |
| `kenh-truyen/` | Mô phỏng kênh: nhiễu AWGN, Rayleigh, lệch tần số (CFO), lệch thời gian | C |
| `may-thu/` | Đồng bộ, bù CFO, FFT, ước lượng kênh, ZF/MMSE, giải QAM | B, C |

Quy ước: hàm kênh nhận và trả mẫu IQ cùng dạng với code USRP ở `03_phan-cung-usrp/`, để thay qua lại được.
