% chay_buoc2f.m  Bước 2f - MIMO 2x2, hai lớp dữ liệu độc lập (ghép kênh không gian).
% So với 2e: máy phát dùng taoKhung (preamble chỉ anten 1, mỗi anten x 1/sqrt(2)), DMRS 2 cổng;
% kênh TDL-C 2x2; máy thu ước lượng 4 đường kênh từ OCC, cân bằng ZF hoặc MMSE.
% Chạy: mở file trong MATLAB, bấm Run. Mất vài phút.

clear; close all;
goc = fileparts(fileparts(fileparts(fileparts(mfilename('fullpath')))));   % lùi 4 cấp về gốc project
run(fullfile(goc, 'startup.m'));
thuMucHinh = fullfile(goc, '06_ket-qua', 'hinh');

% ===== Hình 1: BER theo SNR, toàn chuỗi (chuẩn hoá + DAC + TDL-C + trễ + CFO), 16QAM =====
% SISO 1x1 để tham chiếu: cùng tổng công suất phát, nhưng MIMO chở gấp đôi số bit mỗi slot.
dsSNR = 10:5:40;  slotMoiDiem = 100;
kieu = {'SISO ZF', 'MIMO ZF', 'MIMO MMSE'};
ber = zeros(numel(kieu), numel(dsSNR));
for iK = 1:numel(kieu)
    nLop = 1 + startsWith(kieu{iK}, 'MIMO');
    cb = kieu{iK}(end-1:end);  if endsWith(kieu{iK}, 'MMSE'), cb = 'MMSE'; end
    p = themDMRS(nrParams('modOrder', 16), nLop);
    for iS = 1:numel(dsSNR)
        rng(400 + iS);                                % cùng seed cho mọi kiểu ở một SNR
        k = struct('fs', p.fs, 'tdl', struct('loai', 'TDL-C', 'traiTre', 100e-9), ...
            'catDAC', true, 'snrdB', dsSNR(iS));
        sigma2 = 10^(-dsSNR(iS)/10);
        nLoi = 0; nBit = 0;
        for s = 1:slotMoiDiem
            bits = randi([0 1], p.nData*nLop*4, 1);
            tx = chuanHoaPhat(taoKhung(chenDMRS(qamMod(bits, p), p), p), p);
            k.treMau = randi([0 2000]);  k.cfoHz = (2*rand - 1) * 14e3;
            rx = kenhTruyen(tx, k);
            [viTri, fHat] = dongBoCFO(rx, p);
            Y = ofdmDemod(catKhung(buCFO(rx, fHat, p.fs), viTri, p), p);
            x = buPhaCPE(canBang(Y, uocLuongKenh(Y, p), p, cb, sigma2), p);
            nLoi = nLoi + sum(qamDemod(x, p) ~= bits);  nBit = nBit + numel(bits);
        end
        ber(iK, iS) = nLoi / nBit;
        fprintf('%-10s SNR %2d dB: BER %.2e\n', kieu{iK}, dsSNR(iS), ber(iK, iS));
    end
end
f1 = figure('Name', 'BER MIMO', 'Theme', 'light');
for iK = 1:numel(kieu)
    semilogy(dsSNR, max(ber(iK, :), 1e-6), '-o', 'DisplayName', kieu{iK}); hold on;
end
grid on; xlabel('SNR khi g = 1 (dB)'); ylabel('BER (16QAM)'); ylim([1e-6 1]);
title('Bước 2f: BER qua TDL-C, SISO vs MIMO 2x2 (ZF, MMSE)'); legend('Location', 'southwest');
exportgraphics(f1, fullfile(thuMucHinh, 'buoc2f_ber-zf-mmse.png'));

% ===== Hình 2: chòm sao lớp 1, cùng một slot, ZF vs MMSE ở SNR 35 dB (SNR thật 29 dB) =====
% Một slot có ô kênh gần suy biến: ZF khuếch đại nhiễu ở đó (điểm văng xa), MMSE co lại về 0.
p = themDMRS(nrParams('modOrder', 16), 2);
rng(500);
k = struct('fs', p.fs, 'tdl', struct('loai', 'TDL-C', 'traiTre', 100e-9), 'catDAC', true, 'snrdB', 35);
bits = randi([0 1], p.nData*2*4, 1);
rx = kenhTruyen(chuanHoaPhat(taoKhung(chenDMRS(qamMod(bits, p), p), p), p), k);
Y = ofdmDemod(catKhung(rx, 549, p), p);
H = uocLuongKenh(Y, p);
f2 = figure('Name', 'Chom sao ZF MMSE', 'Theme', 'light', 'Position', [100 100 1000 480]);
dsCB = {'ZF', 'MMSE'};
for j = 1:2
    x = canBang(Y, H, p, dsCB{j}, 10^(-35/10));
    subplot(1, 2, j);
    plot(real(x(:,1)), imag(x(:,1)), '.', 'MarkerSize', 3);
    axis equal; grid on; xlim([-2 2]); ylim([-2 2]);
    title(sprintf('%s, lớp 1: BER %.1e', dsCB{j}, mean(qamDemod(x, p) ~= bits)));
end
exportgraphics(f2, fullfile(thuMucHinh, 'buoc2f_chom-sao-zf-mmse.png'));

fprintf('Hình đã lưu ở %s\n', thuMucHinh);
