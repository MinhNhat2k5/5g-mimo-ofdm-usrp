# MIMO-OFDM theo chuẩn 5G NR trên USRP (Wicomlab)

Đề tài ET4240E: thực hiện hệ thống MIMO-OFDM theo chuẩn 5G trên bo mạch USRP.

## Cấu trúc

| Thư mục | Nội dung |
|---|---|
| `docs/notes/` | Ghi chú lý thuyết, tham số 5G NR (numerology, PRB, DMRS) |
| `docs/report/` | Báo cáo, slide bảo vệ |
| `sim/common/` | Tham số chung, hàm dùng lại (điều chế QAM, CP, FFT) |
| `sim/tx/` | Máy phát: bit → QAM → layer mapping/precoding → OFDM |
| `sim/channel/` | Mô hình kênh MIMO (AWGN, Rayleigh, TDL) để kiểm thử offline |
| `sim/rx/` | Máy thu: đồng bộ, CFO, ước lượng kênh (DMRS), cân bằng ZF/MMSE, giải điều chế |
| `usrp/` | Script phát/thu trên USRP (`comm.SDRuTransmitter` / `comm.SDRuReceiver`) |
| `usrp/config/` | Cấu hình bo: tần số, gain, sample rate, IP |
| `data/raw/` | Mẫu IQ thu từ USRP (không sửa) |
| `data/processed/` | Dữ liệu đã xử lý |
| `tests/` | Test MATLAB (`runtests('tests')`), viết trước code |
| `results/figures/` | Hình kết quả: chòm sao, BER/EVM, đáp ứng kênh |

Tài liệu môn học ở `../references/` (`slides/`, `books/`).

## Công cụ

- MATLAB, mở MATLAB tại `Project/` để `startup.m` tự thêm path.
- Communications Toolbox + Support Package for USRP Radio.
- 5G Toolbox (tuỳ chọn, để đối chiếu tham số NR).

## Lộ trình gợi ý

1. Mô phỏng SISO-OFDM theo numerology 5G NR (`sim/`), đo BER qua AWGN.
2. Mở rộng 2x2 MIMO, ước lượng kênh bằng DMRS, cân bằng ZF/MMSE.
3. Chạy loopback trên USRP, thêm đồng bộ thời gian và bù CFO.
4. Đo qua kênh thật, so sánh với mô phỏng, viết báo cáo.
