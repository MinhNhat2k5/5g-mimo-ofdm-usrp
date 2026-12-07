% =========================================================================
% SCRIPT: Bộ thu MIMO 2x2 từ 2 file IQ complex64 (05_du-lieu/iq-tho/rx0.dat, rx1.dat)
% =========================================================================
clear; clc; close all;

load(fullfile('05_du-lieu', 'da-xu-ly', 'mimo_ref.mat'), 'p', 'txInfo');

rx0 = resample_rx(read_complex64(fullfile('05_du-lieu', 'iq-tho', 'rx0.dat')), p.fs_gnuradio, p.fs);
rx1 = resample_rx(read_complex64(fullfile('05_du-lieu', 'iq-tho', 'rx1.dat')), p.fs_gnuradio, p.fs);
minLen = min(length(rx0), length(rx1));
rxWave = [rx0(1:minLen), rx1(1:minLen)];

[rxSlotComp, syncInfo] = syncAndCfo(rxWave, p, txInfo);
resMMSE = decodeNrRx(rxSlotComp, p, txInfo, 'MMSE');
resZF = decodeNrRx(rxSlotComp, p, txInfo, 'ZF');

fprintf('--- KẾT QUẢ MIMO 2x2 ---\n');
fprintf('StartIdx   : %d | CFO : %.2f Hz\n', syncInfo.startIdx, syncInfo.cfoOffset);
fprintf('BER (ZF)   : %.5f\n', resZF.ber);
fprintf('BER (MMSE) : %.5f | EVM (MMSE): %.2f %%\n', resMMSE.ber, resMMSE.evm);

fig = figure('Name', 'Chòm sao MIMO 2x2');
for layer = 1:2
    subplot(1, 2, layer);
    plot(real(resMMSE.eqSym(:, layer)), imag(resMMSE.eqSym(:, layer)), 'b.'); hold on;
    plot(real(txInfo.pdschSym(:, layer)), imag(txInfo.pdschSym(:, layer)), 'ro', 'LineWidth', 2);
    grid on; axis equal; xlim([-1.5 1.5]); ylim([-1.5 1.5]);
    title(sprintf('Layer %d (BER=%.4f)', layer, resMMSE.ber));
end
saveas(fig, fullfile('06_ket-qua', 'hinh', 'thanh_rx_mimo_constellation.png'));
