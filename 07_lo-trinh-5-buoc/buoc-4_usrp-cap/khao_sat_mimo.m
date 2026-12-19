% khao_sat_mimo.m  Bước 4d - cần SNR bao nhiêu để MIMO 2x2 chạy, và ZF có đủ không.
% Chỉ mô phỏng, không cần bo. Chạy: mở file trong MATLAB, bấm Run. Mất vài phút.

goc = fileparts(fileparts(fileparts(mfilename('fullpath'))));
run(fullfile(goc, 'startup.m'));
thuMucHinh = fullfile(goc, '06_ket-qua', 'hinh');
Hcond = @(c) [1, (c-1)/(c+1); (c-1)/(c+1), 1];      % ma trận đối xứng có cond(H) = c
goi = struct('nSlot', 30, 'modOrder', 4, 'kieu', 'ZF', 'cfoHz', 3e3);

% ===== Hình 1 + bảng: EVM của luồng xấu hơn theo SNR, từng cond(H) =====
dsCond = [1 2.63 5 10];  dsSNR = 12:3:39;
evm = zeros(numel(dsCond), numel(dsSNR));  canSNR = zeros(size(dsCond));
for i = 1:numel(dsCond)
    for j = 1:numel(dsSNR)
        rng(600 + j);  c = goi;  c.H = Hcond(dsCond(i));  c.snrdB = dsSNR(j);
        evm(i, j) = max(motDiemMimo(c).evm);
    end
    % Nội suy trên log(EVM) vì EVM theo dB gần như là đường thẳng.
    canSNR(i) = interp1(log(evm(i, :)), dsSNR, log(0.15));
    fprintf('cond(H) = %5.2f: cần SNR %.1f dB để EVM < 15%%\n', dsCond(i), canSNR(i));
end
f1 = figure('Name', 'EVM theo SNR', 'Theme', 'light');
semilogy(dsSNR, 100*evm, '-o'); hold on; grid on;
yline(15, 'k--', 'Mức đạt 15%');
xlabel('SNR mỗi ô tại máy thu (dB)'); ylabel('EVM luồng xấu hơn (%)');
legend(compose('cond(H) = %g', dsCond), 'Location', 'northeast');
title('Bước 4d: EVM của MIMO 2x2 (ZF, kênh phẳng)');
exportgraphics(f1, fullfile(thuMucHinh, 'buoc4d_evm-theo-snr.png'));

% ===== Hình 2: BER ZF và MMSE, hai mức cond(H), hai kiểu điều chế =====
f2 = figure('Name', 'BER ZF MMSE', 'Theme', 'light', 'Position', [100 100 1000 430]);
dsSNR2 = 5:5:35;  dsKieu = {'ZF', 'MMSE'};  dsM = [4 16];
for iM = 1:2
    subplot(1, 2, iM);
    for cH = [2.63 10]
        for iK = 1:2
            ber = zeros(size(dsSNR2));
            for j = 1:numel(dsSNR2)
                rng(700 + j);                       % cùng seed để ZF và MMSE gặp cùng nhiễu
                c = goi;  c.H = Hcond(cH);  c.snrdB = dsSNR2(j);
                c.modOrder = dsM(iM);  c.kieu = dsKieu{iK};
                ber(j) = mean(motDiemMimo(c).ber);
            end
            fprintf('M=%2d cond %5.2f %-4s BER:%s\n', dsM(iM), cH, dsKieu{iK}, sprintf(' %.1e', ber));
            semilogy(dsSNR2, max(ber, 1e-6), '-o', 'DisplayName', sprintf('%s, cond %g', dsKieu{iK}, cH));
            hold on;
        end
    end
    grid on; ylim([1e-6 1]); legend('Location', 'southwest');
    xlabel('SNR mỗi ô tại máy thu (dB)'); ylabel('BER'); title(sprintf('%d-QAM', dsM(iM)));
end
exportgraphics(f2, fullfile(thuMucHinh, 'buoc4d_ber-zf-mmse.png'));

% ===== Hình 3: kênh đa đường TDL-C 100 ns =====
f3 = figure('Name', 'BER TDL-C', 'Theme', 'light');
for iK = 1:2
    ber = zeros(size(dsSNR2));
    for j = 1:numel(dsSNR2)
        rng(800 + j);  c = goi;  c.nSlot = 100;  c.snrdB = dsSNR2(j);  c.kieu = dsKieu{iK};
        c.tdl = struct('loai', 'TDL-C', 'traiTre', 100e-9);
        ber(j) = mean(motDiemMimo(c).ber);
    end
    fprintf('TDL-C QPSK %-4s BER:%s\n', dsKieu{iK}, sprintf(' %.1e', ber));
    semilogy(dsSNR2, max(ber, 1e-6), '-o', 'DisplayName', dsKieu{iK}); hold on;
end
grid on; ylim([1e-6 1]); legend('Location', 'southwest');
xlabel('SNR trung bình mỗi ô (dB)'); ylabel('BER'); title('Bước 4d: MIMO 2x2 qua TDL-C 100 ns, QPSK');
exportgraphics(f3, fullfile(thuMucHinh, 'buoc4d_ber-tdlc.png'));

% ===== Quyết định ZF hay MMSE: tại SNR mà ZF vừa đạt EVM 15%, BER chênh bao nhiêu lần =====
% Dùng 16QAM vì QPSK ở EVM 15% hầu như không có lỗi để so.
for i = 1:numel(dsCond)
    b = zeros(1, 2);
    for iK = 1:2
        rng(900);  c = goi;  c.nSlot = 100;  c.H = Hcond(dsCond(i));  c.snrdB = canSNR(i);
        c.modOrder = 16;  c.kieu = dsKieu{iK};
        b(iK) = mean(motDiemMimo(c).ber);
    end
    fprintf('cond %5.2f, SNR %.1f dB, 16QAM: BER ZF %.2e, MMSE %.2e, tỉ số %.2f\n', ...
        dsCond(i), canSNR(i), b, b(1)/b(2));
end
