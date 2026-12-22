# Testplan – Đối chiếu bản ghi bo thật với mô phỏng SISO (`doiChieuMoPhong`)

Viết 22/12/2026, trước khi viết code.

## Yêu cầu

Cho một bản ghi thu SISO (`rx`) cùng `p`, `bits` của file phát:
1. Giải bản ghi bằng máy thu hiện có (`giaiDong`), lấy EVM, BER và SNR đo từ ô FFT trống (`doSNR`, độc lập với EVM).
2. Tạo bản ghi mô phỏng: đúng khung đã phát (như `ghi_tx_file.m`), kênh phẳng, nhiễu Gauss trắng chỉnh sao cho **SNR đo bằng cùng cách (`doSNR`) bằng SNR của bản ghi**; giải bằng cùng máy thu.
3. Trả EVM, BER của cả hai, và EVM theo từng sóng mang con của cả hai, để thấy chỗ bo khác mô hình.

## Bảng test (`04_kiem-thu/test_doi_chieu.m`)

| ID | Kiểm tra | Căn cứ |
|---|---|---|
| D1 | "Bản ghi bo" là mô phỏng AWGN ở SNR 20 dB (`kenhTruyen`, `k.snrdB = 20`), 10 khung: SNR đo lệch 20 + 20·log10(g) dB < 1 dB (`kenhTruyen` tính SNR trên ký hiệu chưa co g); SNR mô phỏng lệch SNR đo < 0,5 dB; EVM mô phỏng lệch EVM "bo" < 10 %; BER cả hai < 1e-3 | Khi bo đúng mô hình, đối chiếu phải ra gần bằng nhau |
| D2 | Như D1 nhưng cộng thêm một vạch sin đúng tần số sóng mang con thấp nhất: EVM "bo" ở sóng mang con 1 > 3 lần EVM mô phỏng ở đó; trung vị EVM các sóng mang con còn lại lệch < 15 % | Đối chiếu phải chỉ ra được đúng chỗ lệch (như vạch 41,65 MHz ở B7) |
| D3 | Kết quả có đủ trường `snrBo`, `snrSim`, `evmBo`, `evmSim`, `berBo`, `berSim`, `evmScBo`, `evmScSim` (dài `p.nSC`) | Script và hình dùng các trường này |
