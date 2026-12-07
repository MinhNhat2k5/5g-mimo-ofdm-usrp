% =========================================================================
% SCRIPT: Mô phỏng MIMO 2x2 5G NR (TDL-C: ZF vs MMSE) & xuất file tx0/tx1
% =========================================================================
clear; clc; close all;

p = nrParams5G('NumLayers', 2, 'Modulation', 'QPSK');
[txWaveform, txInfo] = generateNrTx(p);

save(fullfile('05_du-lieu', 'da-xu-ly', 'mimo_ref.mat'), 'p', 'txInfo');

% Xuất 2 luồng complex64 (10 MS/s cho GNU Radio ZMQ)
outFiles = {fullfile('05_du-lieu', 'iq-tho', 'tx0.dat'), fullfile('05_du-lieu', 'iq-tho', 'tx1.dat')};
exportComplex64Frame(txWaveform, outFiles, p.fs_gnuradio, p.fs);
disp('Đã xuất 05_du-lieu/iq-tho/tx0.dat và tx1.dat thành công.');

% Mô phỏng MIMO 2x2 trên kênh 3GPP TDL-C: so sánh ZF vs MMSE
SNR_dB = 0:3:24;
BER_MMSE = zeros(size(SNR_dB));
BER_ZF = zeros(size(SNR_dB));

for i = 1:length(SNR_dB)
    [rxWaveform, offset] = applyChannel(txWaveform, p, SNR_dB(i), 'tdl');
    rxAligned = rxWaveform(1 + offset : end, :);

    resMMSE = decodeNrRx(rxAligned, p, txInfo, 'MMSE');
    resZF = decodeNrRx(rxAligned, p, txInfo, 'ZF');

    BER_MMSE(i) = resMMSE.ber;
    BER_ZF(i) = resZF.ber;
end

fig = figure('Name', 'So sánh ZF vs MMSE trên MIMO 2x2 (TDL-C)');
semilogy(SNR_dB, BER_ZF, 'r--s', 'LineWidth', 1.5); hold on;
semilogy(SNR_dB, BER_MMSE, 'b-o', 'LineWidth', 1.5);
grid on;
xlabel('SNR (dB)');
ylabel('BER');
legend('MIMO 2x2 - Zero Forcing (ZF)', 'MIMO 2x2 - MMSE');
title(sprintf('Hiệu năng MIMO 2x2 trên TDL-C (%s, %d PRB)', p.modulation, p.NSizeGrid));
saveas(fig, fullfile('06_ket-qua', 'hinh', 'thanh_mimo_2x2_zf_vs_mmse.png'));
