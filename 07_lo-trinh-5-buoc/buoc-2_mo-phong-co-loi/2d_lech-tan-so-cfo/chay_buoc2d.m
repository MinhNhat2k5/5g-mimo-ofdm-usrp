% chay_buoc2d.m  Bước 2d - lệch tần số (CFO); máy thu dùng Schmidl-Cox + bù pha theo symbol.
% So với 2c: kênh thêm k.cfoHz; máy thu thay dongBo bằng dongBoCFO, thêm buCFO trước
% ofdmDemod và buPhaCPE sau canBang.
% Chạy: mở file trong MATLAB, bấm Run. Mất khoảng 5 phút.

clear; close all;
goc = fileparts(fileparts(fileparts(fileparts(mfilename('fullpath')))));   % lùi 4 cấp về gốc project
run(fullfile(goc, 'startup.m'));
thuMucHinh = fullfile(goc, '06_ket-qua', 'hinh');
rng(5);
mau = [0 0.45 0.74; 0.85 0.33 0.1; 0.47 0.67 0.19];
p = themDMRS(nrParams('modOrder', 4), 1);
kTDL = struct('fs', p.fs, 'tdl', struct('loai', 'TDL-C', 'traiTre', 100e-9));
L = 256;

% ===== Hình 1: vì sao cần Schmidl-Cox. Một khung trễ 1000 mẫu, CFO 12 kHz, AWGN 10 dB =====
bits = randi([0 1], p.nData*2, 1);
tx = [taoPreamble(p); ofdmMod(chenDMRS(qamMod(bits, p), p), p)];
k = struct('fs', p.fs, 'snrdB', 10, 'treMau', 1000, 'cfoHz', 12e3);
rx = kenhTruyen(tx, k);
pre = taoPreamble(p); mauZZ = pre(37:end);
c = abs(filter(flipud(conj(mauZZ)), 1, rx)).^2;                 % tương quan của 2c
r1 = rx(1:end-L); r2 = rx(L+1:end);                             % thước đo M của dongBoCFO
P = filter(ones(L,1), 1, conj(r1).*r2);
M = abs(P).^2 ./ (filter(ones(L,1),1,abs(r1).^2) .* filter(ones(L,1),1,abs(r2).^2) + eps);
M(1:L-1) = 0;
[viTri, fHat] = dongBoCFO(rx, p);
f1 = figure('Name', 'Schmidl-Cox', 'Theme', 'light', 'Position', [100 100 1000 600]);
subplot(2,1,1);
plot(c / max(c)); hold on; xline(k.treMau + 548, 'r--', 'hết preamble (đúng)');
grid on; xlim([1 numel(rx)]); xlabel('Chỉ số mẫu'); ylabel('Tương quan (chuẩn hoá)');
title(sprintf('Tương quan với preamble như 2c, CFO 12 kHz: đỉnh ở mẫu %d, sai %d mẫu', ...
    dongBo(rx, p) - 1, dongBo(rx, p) - (k.treMau + 549)));
subplot(2,1,2);
plot(L + (1:numel(M)) - 1, M); hold on;    % M(n) ứng với cửa sổ sau kết thúc ở mẫu n+L
xline(k.treMau + 548, 'r--', 'hết preamble');
grid on; xlim([1 numel(rx)]); ylim([0 1.05]); xlabel('Chỉ số mẫu (cuối cửa sổ sau)'); ylabel('M');
% Có nhiễu thì đỉnh M chỉ còn (S/(S+N))^2: SNR mỗi mẫu 0.5625/0.1 = 5.6 -> (5.6/6.6)^2 = 0.72.
title(sprintf('Thước đo Schmidl-Cox M: một đỉnh rộng, không bị CFO làm yếu; CFO ước lượng %.0f Hz (đúng 12000), slot ở mẫu %d (đúng %d)', ...
    fHat, viTri, k.treMau + 549));
exportgraphics(f1, fullfile(thuMucHinh, 'buoc2d_schmidl-cox.png'));

% ===== Hình 2: sai số ước lượng CFO theo SNR, so với giới hạn Cramér-Rao =====
dsSNRcfo = 0:5:30;  nLan = 300;
rmsLoi = zeros(2, numel(dsSNRcfo));                % hàng 1 AWGN, hàng 2 TDL-C
tenKenh = {'AWGN', 'TDL'};
for kieu = 1:2
    for iS = 1:numel(dsSNRcfo)
        if kieu == 1, k = struct('fs', p.fs); else, k = kTDL; end
        k.snrdB = dsSNRcfo(iS);
        loi = zeros(nLan, 1);
        for i = 1:nLan
            bits = randi([0 1], p.nData*2, 1);
            tx = [taoPreamble(p); ofdmMod(chenDMRS(qamMod(bits, p), p), p)];
            k.treMau = randi([0 2000]);  k.cfoHz = (2*rand - 1) * 14e3;
            [~, fHat] = dongBoCFO(kenhTruyen(tx, k), p);
            loi(i) = fHat - k.cfoHz;
        end
        rmsLoi(kieu, iS) = sqrt(mean(loi.^2));
        fprintf('%-5s SNR %2d dB: sai số CFO RMS %6.1f Hz, lớn nhất %6.0f Hz\n', ...
            tenKenh{kieu}, dsSNRcfo(iS), rmsLoi(kieu, iS), max(abs(loi)));
    end
end
% Cramér-Rao: SNR mỗi mẫu thời gian = công suất preamble 0.5625 / phương sai nhiễu 10^(-SNR/10).
snrMau = 0.5625 ./ 10.^(-dsSNRcfo/10);
crlb = p.fs/(2*pi*L) ./ sqrt(L * snrMau);
f2 = figure('Name', 'Sai so CFO', 'Theme', 'light');
semilogy(dsSNRcfo, rmsLoi(1,:), '-o', 'Color', mau(1,:), 'DisplayName', 'AWGN'); hold on;
semilogy(dsSNRcfo, rmsLoi(2,:), '-s', 'Color', mau(2,:), 'DisplayName', 'TDL-C 100 ns');
semilogy(dsSNRcfo, crlb, 'k--', 'DisplayName', 'giới hạn Cramér-Rao (AWGN)');
grid on; xlabel('SNR trung bình trên mỗi sóng mang con (dB)'); ylabel('Sai số CFO RMS (Hz)');
title('Bước 2d: sai số ước lượng CFO, CFO ngẫu nhiên ±14 kHz'); legend;
exportgraphics(f2, fullfile(thuMucHinh, 'buoc2d_sai-so-cfo.png'));

% ===== Hình 3: BER không CFO / CFO + Schmidl-Cox / CFO + Schmidl-Cox + bù pha =====
dsSNR = 0:6:30;  slotMoiDiem = 200;
ten = {'QPSK', '16QAM'};  dsM = [4 16];
tenCach = {'không CFO (2c)', 'CFO, chỉ Schmidl-Cox', 'CFO, Schmidl-Cox + bù pha'};
ber = nan(2, 3, numel(dsSNR));
for iM = 1:2
    pM = themDMRS(nrParams('modOrder', dsM(iM)), 1);
    for iS = 1:numel(dsSNR)
        for cach = 1:3
            rng(200 + iS);                       % cùng chuỗi ngẫu nhiên cho 3 cách
            nLoi = 0; nBit = 0;
            k = kTDL; k.snrdB = dsSNR(iS);
            for s = 1:slotMoiDiem
                bits = randi([0 1], pM.nData*log2(dsM(iM)), 1);
                tx = [taoPreamble(pM); ofdmMod(chenDMRS(qamMod(bits, pM), pM), pM)];
                k.treMau = randi([0 2000]);
                f = (2*rand - 1) * 14e3;  k.cfoHz = (cach > 1) * f;
                rx = kenhTruyen(tx, k);
                if cach == 1
                    viTri = dongBo(rx, pM);
                else
                    [viTri, fHat] = dongBoCFO(rx, pM);  rx = buCFO(rx, fHat, pM.fs);
                end
                Y = ofdmDemod(catKhung(rx, viTri, pM), pM);
                x = canBang(Y, uocLuongKenh(Y, pM), pM, 'ZF');
                if cach == 3, x = buPhaCPE(x, pM); end
                bitsRx = qamDemod(x, pM);
                nLoi = nLoi + sum(bitsRx ~= bits);  nBit = nBit + numel(bits);
            end
            ber(iM, cach, iS) = nLoi / nBit;
        end
        fprintf('%-6s SNR %2d dB: BER không CFO %.2e | chỉ SC %.2e | SC + bù pha %.2e\n', ...
            ten{iM}, dsSNR(iS), ber(iM,1,iS), ber(iM,2,iS), ber(iM,3,iS));
    end
end
f3 = figure('Name', 'BER CFO', 'Theme', 'light');
kieuDuong = {'-o', ':^', '--x'};
for iM = 1:2
    for cach = 1:3
        semilogy(dsSNR, squeeze(ber(iM,cach,:)), kieuDuong{cach}, 'Color', mau(iM,:), ...
            'MarkerSize', 8, 'DisplayName', [ten{iM} ' ' tenCach{cach}]); hold on;
    end
end
grid on; xlabel('SNR trung bình trên mỗi sóng mang con (dB)'); ylabel('BER');
title('Bước 2d: TDL-C + trễ + CFO ngẫu nhiên ±14 kHz, ước lượng LS'); legend('Location', 'southwest');
exportgraphics(f3, fullfile(thuMucHinh, 'buoc2d_ber-cfo.png'));

fprintf('Hình đã lưu ở %s\n', thuMucHinh);
