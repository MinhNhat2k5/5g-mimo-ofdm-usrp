% thu_file.m  Bước 4 - giải file thu rx.dat do GNU Radio ghi (UHD: USRP Source -> File Sink).
% Chép rx.dat từ Ubuntu vào 05_du-lieu/iq-tho/ rồi chạy. Cần tx_ref.mat do ghi_tx_file.m tạo.
% Đọc file khác:  tenFile = 'rx_lan2.dat'; run('thu_file.m')

goc = fileparts(fileparts(fileparts(mfilename('fullpath'))));
run(fullfile(goc, 'startup.m'));
if ~exist('tenFile', 'var'), tenFile = 'rx.dat'; end
thuMuc = fullfile(goc, '05_du-lieu', 'iq-tho');
load(fullfile(thuMuc, 'tx_ref.mat'), 'p', 'bits');

rx = docFileIQ(fullfile(thuMuc, tenFile));
fprintf('%s: %d mẫu (%.1f ms ở 100/12 MS/s)\n', tenFile, numel(rx), numel(rx)/(100e6/12)*1e3);

% Kiểm gain RX trước: ADC bão hoà làm méo mà không có lỗi nào báo.
bh = tiLeBaoHoa(rx);
fprintf('Mẫu chạm biên ADC: %.3f%%, RMS %.4f\n', 100*bh, rms(rx));
if bh > 1e-3, warning('ADC bão hoà (%.2f%% mẫu): giảm gain RX hoặc gain TX.', 100*bh); end

kq = giaiDong(rx, p, bits);
if kq.nBoQua > 0
    fprintf('Đã bỏ qua %d đoạn không có preamble hợp lệ (khoảng lặng/nhiễu).\n', kq.nBoQua);
end
if isempty(kq.nLoi)
    fprintf('Không tìm được khung nào: kiểm tra bên phát có chạy, samp_rate, tần số, gain.\n');
    return
end
for i = 1:numel(kq.nLoi)
    fprintf('Slot %2d: %4d bit lỗi / %d, EVM %5.1f%%\n', i, kq.nLoi(i), numel(bits), 100*kq.evm(i));
end
fprintf('Tổng: %d slot, BER %.2e, EVM trung bình %.1f%% (đạt bước 4 khi < 15%%)\n', ...
    numel(kq.nLoi), sum(kq.nLoi)/(numel(kq.nLoi)*numel(bits)), 100*mean(kq.evm));

figure('Name', 'Chom sao bo that', 'Theme', 'light');
plot(real(kq.x), imag(kq.x), '.');  axis equal; grid on;
title(sprintf('Bước 4: chòm sao slot cuối, EVM %.1f%%', 100*kq.evm(end)));
exportgraphics(gcf, fullfile(goc, '06_ket-qua', 'hinh', 'buoc4_chom-sao-bo.png'));
