% chay_buoc2a.m  Bước 2a - thêm nhiễu AWGN, đo BER theo SNR, so với lý thuyết.
% Thay đổi duy nhất so với bước 1: rx = tx  ->  rx = kenhTruyen(tx, k).
% Chạy: mở file trong MATLAB, bấm Run.

clear; close all;

% --- Nạp path ---
goc = fileparts(fileparts(fileparts(fileparts(mfilename('fullpath')))));   % lùi 4 cấp về gốc project
run(fullfile(goc, 'startup.m'));
thuMucHinh = fullfile(goc, '06_ket-qua', 'hinh');
rng(2);                                  % cố định số ngẫu nhiên: chạy lại ra đúng kết quả cũ

% --- Cấu hình quét ---
dsSNR    = 0:2:20;                       % SNR (dB) theo Es/N0 trên mỗi sóng mang con
loiToiDa = 300;                          % dừng ở 1 SNR khi đã đếm đủ 300 bit lỗi (đủ tin cậy thống kê)
slotToiDa = 200;                         % hoặc khi đã chạy 200 slot (BER rất nhỏ thì không đợi được 300 lỗi)
dsM      = [4 16];
ten      = {'QPSK', '16QAM'};

berMP = nan(numel(dsM), numel(dsSNR));   % BER mô phỏng
berLT = nan(numel(dsM), numel(dsSNR));   % BER lý thuyết

for iM = 1:numel(dsM)
    M = dsM(iM);
    p = nrParams('modOrder', M);
    nBitSlot = p.nSC * p.nSym * log2(M);
    for iS = 1:numel(dsSNR)
        k = struct('snrdB', dsSNR(iS));
        nLoi = 0; nBit = 0; slot = 0;
        while nLoi < loiToiDa && slot < slotToiDa
            % ===== Máy phát (giữ nguyên bước 1) =====
            bits = randi([0 1], nBitSlot, 1);
            tx = ofdmMod(taoLuoi(qamMod(bits, p), p), p);
            % ===== Kênh: CHỈ thay đổi ở đây =====
            rx = kenhTruyen(tx, k);
            % ===== Máy thu (giữ nguyên bước 1) =====
            bitsRx = qamDemod(layLuoi(ofdmDemod(rx, p), p), p);
            nLoi = nLoi + sum(bitsRx ~= bits);
            nBit = nBit + nBitSlot;
            slot = slot + 1;
        end
        berMP(iM, iS) = nLoi / nBit;
        % Lý thuyết: berawgn nhận Eb/N0 = Es/N0 - 10log10(số bit mỗi điểm).
        berLT(iM, iS) = berawgn(dsSNR(iS) - 10*log10(log2(M)), 'qam', M);
        fprintf('%-6s SNR = %2d dB: %7d bit, %5d lỗi, BER = %.2e (lý thuyết %.2e)\n', ...
            ten{iM}, dsSNR(iS), nBit, nLoi, berMP(iM, iS), berLT(iM, iS));
    end
end

% ===== Hình 1: BER theo SNR, mô phỏng (chấm) so lý thuyết (đường) =====
f1 = figure('Name', 'BER theo SNR', 'Theme', 'light');
mau = [0 0.45 0.74; 0.85 0.33 0.1];
for iM = 1:numel(dsM)
    semilogy(dsSNR, berLT(iM,:), '-', 'Color', mau(iM,:), 'LineWidth', 1.5, ...
        'DisplayName', [ten{iM} ' lý thuyết']); hold on;
    co = berMP(iM,:) > 0;                % BER = 0 không vẽ được trên trục log
    semilogy(dsSNR(co), berMP(iM,co), 'o', 'Color', mau(iM,:), 'MarkerFaceColor', mau(iM,:), ...
        'DisplayName', [ten{iM} ' mô phỏng']);
end
grid on; ylim([1e-6 1]);
xlabel('SNR = E_s/N_0 trên mỗi sóng mang con (dB)'); ylabel('BER');
title('Bước 2a: BER qua kênh AWGN, mô phỏng so với lý thuyết');
legend('Location', 'southwest');
exportgraphics(f1, fullfile(thuMucHinh, 'buoc2a_ber-theo-snr.png'));

% ===== Hình 2: chòm sao ở 3 mức SNR, để thấy nhiễu làm nhòe điểm =====
f2 = figure('Name', 'Chom sao theo SNR', 'Theme', 'light', 'Position', [100 100 1100 720]);
dsSNRve = [20 14 8];
for iM = 1:numel(dsM)
    p = nrParams('modOrder', dsM(iM));
    bits = randi([0 1], p.nSC*p.nSym*log2(dsM(iM)), 1);
    tx = ofdmMod(taoLuoi(qamMod(bits, p), p), p);
    for j = 1:numel(dsSNRve)
        sym = layLuoi(ofdmDemod(kenhTruyen(tx, struct('snrdB', dsSNRve(j))), p), p);
        subplot(2, 3, (iM-1)*3 + j);
        plot(real(sym), imag(sym), '.', 'MarkerSize', 4, 'Color', mau(iM,:));
        axis equal; grid on; xlim([-1.6 1.6]); ylim([-1.6 1.6]);
        title(sprintf('%s, SNR = %d dB', ten{iM}, dsSNRve(j)));
        xlabel('I'); ylabel('Q');
    end
end
exportgraphics(f2, fullfile(thuMucHinh, 'buoc2a_chom-sao-theo-snr.png'));

fprintf('Hình đã lưu ở %s\n', thuMucHinh);
