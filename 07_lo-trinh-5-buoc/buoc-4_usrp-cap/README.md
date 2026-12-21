# Bước 4 – MIMO 2x2 cho hai bo N210

Phần mềm phát, thu cho hai bo N210 card Basic TX/RX và kiểm từng bo bằng cáp. Đo qua anten thuộc [bước 5](../buoc-5_usrp-anten/README.md).

**Không nối thẳng RF1 sang RF2 khi chưa có suy hao 30 dB: có thể hỏng đầu thu.**

**Trạng thái (12/12/2026):** phần mềm xong, 126/126 test MATLAB và 9/9 test kiểm lệnh của script qua. **Chưa chạy với GNU Radio thật, chưa phát trên bo.**

Đọc trước: [tai-lieu/HUONG-DAN-CHAY.md](tai-lieu/HUONG-DAN-CHAY.md).

| Tài liệu | Nội dung |
|---|---|
| [GIAI-THICH-CODE](tai-lieu/GIAI-THICH-CODE.md) | Máy phát, script hai bo, máy thu |
| [GIAI-THICH-HINH](tai-lieu/GIAI-THICH-HINH.md) | SNR cần thiết, ZF so với MMSE |
| [GIAI-THICH-TEST](tai-lieu/GIAI-THICH-TEST.md) | Test 4b–4e |
| [NGUON-GOC-THAM-SO](tai-lieu/NGUON-GOC-THAM-SO.md) | Mỗi con số lấy từ đâu |
| [Kế hoạch](../../01_tai-lieu/ke-hoach/KE-HOACH-MIMO-2BO.md) | Các bước A, B, C và rủi ro |

| File | Chạy ở | Làm gì |
|---|---|---|
| `ghi_tx_mimo.m` | Windows | Ghi `tx0.dat`, `tx1.dat`, `mimo_ref.mat` |
| `../../03_phan-cung-usrp/phat_thu_mimo.py` | Ubuntu | Phát và thu đồng bộ, hai bo hoặc một bo |
| `thu_mimo.m` | Windows | Giải hai luồng, in BER, EVM, `cond(H)`, SNR |
| `khao_sat_mimo.m` | Windows | Mô phỏng SNR cần thiết |
| `ghi_tx_file.m`, `thu_file.m` | Windows | Bản SISO (bước 4a), để kiểm từng bo |
