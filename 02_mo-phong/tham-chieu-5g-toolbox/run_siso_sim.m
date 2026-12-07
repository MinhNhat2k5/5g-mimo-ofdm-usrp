% =========================================================================
% SCRIPT: Mô phỏng SISO 5G NR (AWGN) & xuất file phát cho USRP / GNU Radio
% =========================================================================
clear; clc; close all;

p = nrParams5G('NumLayers', 1, 'Modulation', 'QPSK');
[txWaveform, txInfo] = generateNrTx(p);

fprintf('Tốc độ lấy mẫu NR: %.2f MS/s (NSizeGrid = %d PRB)\n', p.fs / 1e6, p.NSizeGrid);

% Lưu tham chiếu vào 05_du-lieu/da-xu-ly/
save(fullfile('05_du-lieu', 'da-xu-ly', 'tx_ref.mat'), 'p', 'txInfo');

% Xuất file complex64 (10 MS/s cho GNU Radio; đổi thành p.fs_usrp nếu dùng 6.25 MS/s)
exportComplex64Frame(txWaveform, fullfile('05_du-lieu', 'iq-tho', 'tx.dat'), p.fs_gnuradio, p.fs);
disp('Đã xuất 05_du-lieu/iq-tho/tx.dat thành công.');

% Mô phỏng BER theo SNR qua kênh AWGN
SNR_dB = 0:2:20;
BER = zeros(size(SNR_dB));
txRep = repmat((txWaveform / max(abs(txWaveform))) * 0.7, 10, 1);

for i = 1:length(SNR_dB)
    rxWaveform = applyChannel(txRep, p, SNR_dB(i), 'awgn');
    rxSlot = rxWaveform(1:p.slotLength);
    res = decodeNrRx(rxSlot, p, txInfo, 'MMSE');
    BER(i) = res.ber;
end

fig = figure('Name', 'SISO 5G NR BER (AWGN)');
semilogy(SNR_dB, BER, 'b-o', 'LineWidth', 1.5);
grid on;
xlabel('SNR (dB)');
ylabel('Tỷ lệ lỗi bit (BER)');
title(sprintf('Mô phỏng BER - SISO 5G NR (%s, %d PRB, AWGN)', p.modulation, p.NSizeGrid));
saveas(fig, fullfile('06_ket-qua', 'hinh', 'thanh_siso_ber_awgn.png'));
