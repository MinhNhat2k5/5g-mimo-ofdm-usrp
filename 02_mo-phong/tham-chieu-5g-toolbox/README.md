# Tham chiếu 5G Toolbox (Đóng góp: Thành)

Thư mục này chứa chuỗi mô phỏng SISO & MIMO 2x2 chuẩn 5G NR sử dụng **5G Toolbox** để đối chiếu với bộ mô phỏng thuần MATLAB của nhóm.

- `nrParams5G.m`: Tham số hệ thống (`NSizeGrid = 24`, `Nfft = 512`, `fs = 7.68 MS/s`, `fs_usrp = 6.25 MS/s`, `fs_gnuradio = 10 MS/s`). Đặt tên `nrParams5G` để không trùng với `02_mo-phong/tham-so/nrParams.m`.
- `generateNrTx.m`, `applyChannel.m`, `syncAndCfo.m`, `decodeNrRx.m`: Chuỗi phát, kênh AWGN/TDL-C, đồng bộ DMRS + bù CFO theo CP, giải mã ZF/MMSE.
- `run_siso_sim.m`, `run_mimo_sim.m`: Script chạy mô phỏng, xuất file tham chiếu `.mat` vào `05_du-lieu/da-xu-ly/`, file IQ `.dat` vào `05_du-lieu/iq-tho/`, và lưu hình kết quả vào `06_ket-qua/hinh/`.

## Cách chạy

```matlab
startup
run_siso_sim
run_mimo_sim
```
