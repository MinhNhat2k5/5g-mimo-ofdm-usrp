% =========================================================================
% SCRIPT: Bộ thu 5G NR SISO từ file IQ complex64 (05_du-lieu/iq-tho/)
% =========================================================================
clear; clc; close all;

load(fullfile('05_du-lieu', 'da-xu-ly', 'tx_ref.mat'), 'p', 'txInfo');

% Đổi thành 'rx.dat' khi thu từ USRP / GNU Radio
rxFile = fullfile('05_du-lieu', 'iq-tho', 'tx.dat');
rxWaveform = resample_rx(read_complex64(rxFile), p.fs_gnuradio, p.fs);

[rxSlotComp, syncInfo] = syncAndCfo(rxWaveform, p, txInfo);
res = decodeNrRx(rxSlotComp, p, txInfo, 'MMSE');

fprintf('--- KẾT QUẢ GIẢI MÃ SISO ---\n');
fprintf('StartIdx : %d | CFO : %.2f Hz\n', syncInfo.startIdx, syncInfo.cfoOffset);
fprintf('BER      : %.5f | EVM : %.2f %%\n', res.ber, res.evm);

fig = figure('Name', 'Kết quả xử lý bộ thu 5G SISO', 'Position', [100, 100, 1000, 400]);
subplot(1, 2, 1);
plot(syncInfo.lags, syncInfo.corrMag); hold on;
plot(syncInfo.lags(syncInfo.peakIdx), syncInfo.corrMag(syncInfo.peakIdx), 'ro', 'MarkerSize', 8, 'LineWidth', 2);
grid on;
title('Tương quan đồng bộ khung (Frame Sync)');
xlabel('Độ trễ mẫu (Lag)');
ylabel('Biên độ tương quan');

subplot(1, 2, 2);
plot(real(res.eqSym), imag(res.eqSym), 'b.', 'MarkerSize', 8); hold on;
plot(real(txInfo.pdschSym), imag(txInfo.pdschSym), 'ro', 'MarkerSize', 10, 'LineWidth', 2);
grid on; axis equal; xlim([-1.5 1.5]); ylim([-1.5 1.5]);
title(sprintf('Chòm sao %s (EVM = %.2f%%)', p.modulation, res.evm));
xlabel('In-Phase (I)');
ylabel('Quadrature (Q)');
legend('Tín hiệu thu', 'Điểm chuẩn lý thuyết');
saveas(fig, fullfile('06_ket-qua', 'hinh', 'thanh_rx_siso_constellation.png'));
