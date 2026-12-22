# Buổi 22/12/2026 – Đối chiếu bản ghi bo thật với mô phỏng SISO

Windows, MATLAB R2025a. Không dùng bo: dùng lại `rx.dat` của buổi [`20261221_siso-ofdm-1bo-anten-144MHz`](../20261221_siso-ofdm-1bo-anten-144MHz/README.md).

| Bước | Việc | Log | Ghi chú | Ảnh | Kết quả |
|---|---|---|---|---|---|
| B1 | `runtests('04_kiem-thu')` sau khi thêm `doiChieuMoPhong` và test D1–D3 | `B1_runtests-matlab.log` | — | — | 159/159 |
| B2 | Đối chiếu `rx.dat` với mô phỏng ở cùng SNR | `B2_doi-chieu-rx.log` | [`B2_doi-chieu-rx.md`](B2_doi-chieu-rx.md) | `anh/B2_doi-chieu-mo-phong.png` | EVM ô 4–288: bo 8,13 % / mô phỏng 8,27 % |
