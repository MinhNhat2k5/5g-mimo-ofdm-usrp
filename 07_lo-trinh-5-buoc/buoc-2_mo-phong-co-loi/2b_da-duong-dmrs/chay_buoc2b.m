% chay_buoc2b.m  Bước 2b - kênh đa đường TDL-C + DMRS chuẩn NR + ước lượng kênh LS + cân bằng ZF.
% So với 2a: thêm k.tdl ở kênh; máy phát dùng chenDMRS thay taoLuoi; máy thu thêm
% uocLuongKenh + canBang thay layLuoi.
% Chạy: mở file trong MATLAB, bấm Run. Mất khoảng 3-5 phút.

clear; close all;
goc = fileparts(fileparts(fileparts(fileparts(mfilename('fullpath')))));   % lùi 4 cấp về gốc project
run(fullfile(goc, 'startup.m'));
thuMucHinh = fullfile(goc, '06_ket-qua', 'hinh');
rng(3);

dsSNR     = 0:3:30;
loiToiDa  = 200;                     % dừng khi đủ 200 bit lỗi...
slotToiThieu = 500;                  % ...nhưng chạy ít nhất 500 slot: kênh pha-đinh làm lỗi dồn cụm
                                     % trong vài slot xấu, cần nhiều mẫu kênh để BER đáng tin
slotToiDa = 1000;
dsM = [4 16];  ten = {'QPSK', '16QAM'};
dsUL = {'biet', 'LS'};                       % 'biet' = biết kênh hoàn hảo (chỉ mô phỏng có), 'LS' = ước lượng thật
ber = nan(numel(dsM), numel(dsUL), numel(dsSNR));

for iM = 1:numel(dsM)
    M = dsM(iM);
    p = themDMRS(nrParams('modOrder', M), 1);
    for iU = 1:numel(dsUL)
        for iS = 1:numel(dsSNR)
            k = struct('fs', p.fs, 'tdl', struct('loai', 'TDL-C', 'traiTre', 100e-9), 'snrdB', dsSNR(iS));
            nLoi = 0; nBit = 0; slot = 0;
            while (nLoi < loiToiDa || slot < slotToiThieu) && slot < slotToiDa
                % ===== Máy phát: dữ liệu + DMRS =====
                bits = randi([0 1], p.nData*log2(M), 1);
                tx = ofdmMod(chenDMRS(qamMod(bits, p), p), p);
                % ===== Kênh: đa đường + nhiễu =====
                [rx, tt] = kenhTruyen(tx, k);
                % ===== Máy thu: FFT, ước lượng kênh, cân bằng, giải QAM =====
                Y = ofdmDemod(rx, p);
                if strcmp(dsUL{iU}, 'biet'), H = dapUngTanSo(tt, p); else, H = uocLuongKenh(Y, p); end
                bitsRx = qamDemod(canBang(Y, H, p, 'ZF'), p);
                nLoi = nLoi + sum(bitsRx ~= bits);
                nBit = nBit + numel(bits);
                slot = slot + 1;
            end
            ber(iM, iU, iS) = nLoi / nBit;
            fprintf('%-6s %-4s SNR = %2d dB: %8d bit, %4d lỗi, BER = %.2e\n', ten{iM}, dsUL{iU}, dsSNR(iS), nBit, nLoi, ber(iM,iU,iS));
        end
    end
end

% ===== Hình 1: BER theo SNR =====
f1 = figure('Name', 'BER TDL', 'Theme', 'light');
mau = [0 0.45 0.74; 0.85 0.33 0.1];
snrMin = 0:0.5:30;
for iM = 1:numel(dsM)
    M = dsM(iM); eb = snrMin - 10*log10(log2(M));
    semilogy(snrMin, berawgn(eb, 'qam', M), ':', 'Color', mau(iM,:), 'DisplayName', [ten{iM} ' AWGN (lý thuyết)']); hold on;
    semilogy(snrMin, berfading(eb, 'qam', M, 1), '-', 'Color', mau(iM,:), 'LineWidth', 1.2, 'DisplayName', [ten{iM} ' Rayleigh (lý thuyết)']);
    b = squeeze(ber(iM,1,:)).'; co = b > 0;
    semilogy(dsSNR(co), b(co), 'o', 'Color', mau(iM,:), 'MarkerFaceColor', mau(iM,:), 'DisplayName', [ten{iM} ' biết kênh']);
    b = squeeze(ber(iM,2,:)).'; co = b > 0;
    semilogy(dsSNR(co), b(co), 's--', 'Color', mau(iM,:), 'DisplayName', [ten{iM} ' ước lượng LS']);
end
grid on; ylim([1e-5 1]); xlabel('SNR trung bình trên mỗi sóng mang con (dB)'); ylabel('BER');
title('Bước 2b: BER qua kênh đa đường TDL-C 100 ns'); legend('Location', 'southwest', 'FontSize', 8);
exportgraphics(f1, fullfile(thuMucHinh, 'buoc2b_ber-theo-snr.png'));

% ===== Hình 2: một mẫu kênh - đáp ứng thật và ước lượng LS =====
p = themDMRS(nrParams('modOrder', 16), 1);
k = struct('fs', p.fs, 'tdl', struct('loai', 'TDL-C', 'traiTre', 100e-9), 'snrdB', 20);
bits = randi([0 1], p.nData*4, 1);
tx = ofdmMod(chenDMRS(qamMod(bits, p), p), p);
[rx, tt] = kenhTruyen(tx, k);
Y = ofdmDemod(rx, p);  Hb = dapUngTanSo(tt, p);  H = uocLuongKenh(Y, p);
fMHz = ((1:p.nSC) - (p.nSC+1)/2) * p.scs / 1e6;     % tần số so với tâm
[kD, ~] = ind2sub([p.nSC p.nSym], p.idxDMRS);
f2 = figure('Name', 'Kenh', 'Theme', 'light', 'Position', [100 100 900 600]);
subplot(2,1,1);
plot(fMHz, 20*log10(abs(Hb(:,1))), 'k-', 'LineWidth', 1.5, 'DisplayName', 'kênh thật'); hold on;
plot(fMHz(kD), 20*log10(abs(Y(p.idxDMRS) ./ p.symDMRS)), '.', 'Color', mau(2,:), 'DisplayName', 'LS tại ô DMRS');
plot(fMHz, 20*log10(abs(H(:,1))), '-', 'Color', mau(1,:), 'DisplayName', 'sau nội suy');
grid on; ylabel('|H| (dB)'); legend('Location', 'best'); title('Một mẫu kênh TDL-C, SNR 20 dB: biên độ');
subplot(2,1,2);
plot(fMHz, unwrap(angle(Hb(:,1))), 'k-', 'LineWidth', 1.5); hold on;
plot(fMHz, unwrap(angle(H(:,1))), '-', 'Color', mau(1,:));
grid on; xlabel('Tần số so với tâm (MHz)'); ylabel('Pha (rad)'); title('Pha (dốc tuyến tính do lùi cửa sổ FFT 8 mẫu)');
exportgraphics(f2, fullfile(thuMucHinh, 'buoc2b_uoc-luong-kenh.png'));

% ===== Hình 3: chòm sao trước và sau cân bằng (cùng slot trên) =====
f3 = figure('Name', 'Chom sao', 'Theme', 'light', 'Position', [100 100 900 420]);
subplot(1,2,1); yd = Y(p.idxData);
plot(real(yd), imag(yd), '.', 'MarkerSize', 3); axis equal; grid on; xlim([-3 3]); ylim([-3 3]);
title('Trước cân bằng: điểm bị co giãn, xoay'); xlabel('I'); ylabel('Q');
subplot(1,2,2); xh = canBang(Y, H, p, 'ZF');
plot(real(xh), imag(xh), '.', 'MarkerSize', 3); axis equal; grid on; xlim([-1.6 1.6]); ylim([-1.6 1.6]);
title('Sau cân bằng ZF (ước lượng LS)'); xlabel('I'); ylabel('Q');
exportgraphics(f3, fullfile(thuMucHinh, 'buoc2b_chom-sao-truoc-sau.png'));

% ===== Hình 4: lưới tài nguyên có DMRS =====
f4 = figure('Name', 'Luoi DMRS', 'Theme', 'light');
loai = zeros(p.nSC, p.nSym); loai(p.idxData) = 1; loai(p.idxDMRS) = 2;
imagesc(1:p.nSym, 1:p.nSC, loai); axis xy; colormap([1 1 1; 0.75 0.85 1; 0.85 0.2 0.2]); clim([0 2]);
xlabel('Symbol (1..14)'); ylabel('Sóng mang con (1..288)');
title({'Lưới 1 slot: xanh = dữ liệu (3744 ô), đỏ = DMRS (144 ô)', 'trắng = ô trống ở symbol 3 (nhóm CDM không chở dữ liệu)'});
exportgraphics(f4, fullfile(thuMucHinh, 'buoc2b_luoi-dmrs.png'));

fprintf('Hình đã lưu ở %s\n', thuMucHinh);
