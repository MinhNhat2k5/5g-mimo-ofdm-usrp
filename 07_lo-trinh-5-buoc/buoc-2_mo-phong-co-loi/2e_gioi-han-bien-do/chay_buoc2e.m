% chay_buoc2e.m  Bước 2e - DAC chỉ nhận |I|, |Q| <= 1; máy phát co khung bằng hệ số cố định g.
% So với 2d: máy phát thêm chuanHoaPhat; kênh thêm k.catDAC (đầu tiên). Máy thu không đổi.
% Chạy: mở file trong MATLAB, bấm Run. Mất khoảng 4 phút.

clear; close all;
goc = fileparts(fileparts(fileparts(fileparts(mfilename('fullpath')))));   % lùi 4 cấp về gốc project
run(fullfile(goc, 'startup.m'));
thuMucHinh = fullfile(goc, '06_ket-qua', 'hinh');
rng(6);
p16 = themDMRS(nrParams('modOrder', 16), 1);

% ===== Hình 1: đỉnh I/Q của từng khung chưa co, so với ngưỡng DAC sau khi co g =====
nKhung = 2000;  dinh = zeros(nKhung, 1);
for i = 1:nKhung
    tx = [taoPreamble(p16); ofdmMod(chenDMRS(qamMod(randi([0 1], p16.nData*4, 1), p16), p16), p16)];
    dinh(i) = max(abs([real(tx); imag(tx)]));
end
rmsKhung = sqrt(mean(abs(tx).^2));
fprintf('Đỉnh I/Q mỗi khung (chưa co): trung bình %.2f, lớn nhất %.2f; RMS khung %.2f\n', mean(dinh), max(dinh), rmsKhung);
f1 = figure('Name', 'Dinh IQ', 'Theme', 'light');
histogram(dinh, 40); hold on;
for g = [1 0.5 0.30]
    % Co g thì DAC cắt khi đỉnh chưa co vượt 1/g.
    xline(1/g, '--', sprintf('g = %.2f: cắt nếu > %.2f (%d/%d khung)', g, 1/g, sum(dinh > 1/g), nKhung), ...
        'LabelVerticalAlignment', 'middle');
end
grid on; xlabel('Đỉnh max(|I|, |Q|) của một khung chưa co'); ylabel(sprintf('Số khung (trên %d)', nKhung));
title('Bước 2e: đỉnh I/Q của khung 16QAM so với giới hạn DAC ±1');
exportgraphics(f1, fullfile(thuMucHinh, 'buoc2e_dinh-iq.png'));

% ===== Hình 2: chòm sao 16QAM sau LS, không kênh, không nhiễu: g = 1 (bị cắt) và g = p.gPhat =====
f2 = figure('Name', 'Chom sao DAC', 'Theme', 'light', 'Position', [100 100 1000 480]);
dsG = [1 p16.gPhat];
for j = 1:2
    rng(60);
    x = []; x0 = [];
    for s = 1:20
        bits = randi([0 1], p16.nData*4, 1);
        tx = dsG(j) * [taoPreamble(p16); ofdmMod(chenDMRS(qamMod(bits, p16), p16), p16)];
        rx = kenhTruyen(tx, struct('catDAC', true));
        Y = ofdmDemod(catKhung(rx, 549, p16), p16);
        x = [x; canBang(Y, uocLuongKenh(Y, p16), p16, 'ZF')]; %#ok<AGROW>
        x0 = [x0; qamMod(bits, p16)]; %#ok<AGROW>
    end
    evm = sqrt(mean(abs(x - x0).^2));
    fprintf('g = %.2f: EVM %.2f%% (%.1f dB), BER không nhiễu %.1e\n', dsG(j), 100*evm, 20*log10(evm), ...
        mean(qamDemod(x, p16) ~= qamDemod(x0, p16)));
    subplot(1, 2, j);
    plot(real(x), imag(x), '.', 'MarkerSize', 3); hold on;
    plot(real(x0(1:16:end)), imag(x0(1:16:end)), 'r+', 'MarkerSize', 10);
    axis equal; grid on; xlim([-1.5 1.5]); ylim([-1.5 1.5]);
    title(sprintf('g = %.2f: EVM %.1f%%', dsG(j), 100*evm));
end
exportgraphics(f2, fullfile(thuMucHinh, 'buoc2e_chom-sao-dac.png'));

% ===== Hình 3: BER theo g, nhiễu cố định: đánh đổi giữa cắt (g lớn) và mất SNR (g nhỏ) =====
% Toàn chuỗi 2d: TDL-C + trễ + CFO ±14 kHz + DAC; 16QAM. "SNR khi g = 1" là SNR nếu phát
% không co (nhiễu cố định σ² = 10^(-SNR/10)); SNR thật = SNR + 20*log10(g).
dsG = [0.15 0.2 0.25 0.3 0.4 0.5 0.7 1.0];  dsSNR = [30 40];  slotMoiDiem = 150;
kTDL = struct('fs', p16.fs, 'tdl', struct('loai', 'TDL-C', 'traiTre', 100e-9), 'catDAC', true);
ber = zeros(numel(dsSNR), numel(dsG));
for iS = 1:numel(dsSNR)
    for iG = 1:numel(dsG)
        rng(300 + iG);
        pM = p16;  pM.gPhat = dsG(iG);
        k = kTDL;  k.snrdB = dsSNR(iS);
        nLoi = 0; nBit = 0;
        for s = 1:slotMoiDiem
            bits = randi([0 1], pM.nData*4, 1);
            tx = chuanHoaPhat([taoPreamble(pM); ofdmMod(chenDMRS(qamMod(bits, pM), pM), pM)], pM);
            k.treMau = randi([0 2000]);  k.cfoHz = (2*rand - 1) * 14e3;
            rx = kenhTruyen(tx, k);
            [viTri, fHat] = dongBoCFO(rx, pM);
            rx = buCFO(rx, fHat, pM.fs);
            Y = ofdmDemod(catKhung(rx, viTri, pM), pM);
            x = buPhaCPE(canBang(Y, uocLuongKenh(Y, pM), pM, 'ZF'), pM);
            nLoi = nLoi + sum(qamDemod(x, pM) ~= bits);  nBit = nBit + numel(bits);
        end
        ber(iS, iG) = nLoi / nBit;
        fprintf('SNR khi g=1: %d dB, g = %.2f (SNR thật %.1f dB): BER %.2e\n', ...
            dsSNR(iS), dsG(iG), dsSNR(iS) + 20*log10(dsG(iG)), ber(iS, iG));
    end
end
f3 = figure('Name', 'BER theo g', 'Theme', 'light');
for iS = 1:numel(dsSNR)
    semilogy(dsG, ber(iS, :), '-o', 'DisplayName', sprintf('SNR khi g = 1: %d dB', dsSNR(iS))); hold on;
end
xline(p16.gPhat, 'r--', 'g đã chọn = 0.5', 'HandleVisibility', 'off');
grid on; xlabel('Hệ số co g ở máy phát'); ylabel('BER (16QAM)');
title('Bước 2e: BER theo g, nhiễu cố định; TDL-C + trễ + CFO + DAC ±1'); legend('Location', 'north');
exportgraphics(f3, fullfile(thuMucHinh, 'buoc2e_ber-theo-g.png'));

fprintf('Hình đã lưu ở %s\n', thuMucHinh);
