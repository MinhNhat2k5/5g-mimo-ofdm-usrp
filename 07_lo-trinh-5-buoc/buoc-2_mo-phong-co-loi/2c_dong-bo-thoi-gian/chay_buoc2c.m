% chay_buoc2c.m  Bước 2c - khung đến muộn ngẫu nhiên; máy thu tìm khung bằng preamble Zadoff-Chu.
% So với 2b: máy phát thêm taoPreamble trước slot; kênh thêm k.treMau;
% máy thu thêm dongBo + catKhung trước ofdmDemod.
% Chạy: mở file trong MATLAB, bấm Run. Mất khoảng 3 phút.

clear; close all;
goc = fileparts(fileparts(fileparts(fileparts(mfilename('fullpath')))));   % lùi 4 cấp về gốc project
run(fullfile(goc, 'startup.m'));
thuMucHinh = fullfile(goc, '06_ket-qua', 'hinh');
rng(4);
mau = [0 0.45 0.74; 0.85 0.33 0.1];
p = themDMRS(nrParams('modOrder', 4), 1);
kTDL = struct('fs', p.fs, 'tdl', struct('loai', 'TDL-C', 'traiTre', 100e-9));

% ===== Hình 1: tương quan của 1 khung, SNR 10 dB =====
bits = randi([0 1], p.nData*2, 1);
tx = [taoPreamble(p); ofdmMod(chenDMRS(qamMod(bits, p), p), p)];
k = kTDL; k.snrdB = 10; k.treMau = 1000;
rx = kenhTruyen(tx, k);
pre = taoPreamble(p); mauZZ = pre(37:end);
c = abs(filter(flipud(conj(mauZZ)), 1, rx)).^2;
viTri = dongBo(rx, p);
f1 = figure('Name', 'Tuong quan', 'Theme', 'light', 'Position', [100 100 1000 600]);
subplot(2,1,1);
plot(c / max(c)); hold on; xline(viTri - 1, 'r--', 'đỉnh = hết preamble');
xline(k.treMau, 'k:', 'khung tới'); grid on; xlim([1 numel(rx)]);
xlabel('Chỉ số mẫu trong bản ghi thu'); ylabel('Tương quan (chuẩn hoá)');
title(sprintf('Tương quan với preamble: khung trễ %d mẫu, tìm được slot bắt đầu ở mẫu %d (đúng: %d)', ...
    k.treMau, viTri, k.treMau + 549));
subplot(2,1,2);
vung = viTri-1-300 : viTri-1+300;
plot(vung - (viTri-1), c(vung) / max(c), '.-'); grid on;
xlabel('Mẫu so với đỉnh'); ylabel('Tương quan (chuẩn hoá)');
% Ở độ trễ ±256 chỉ một nửa mẫu [z;z] chồng lên z: biên độ còn 1/2, công suất còn 1/4.
title('Phóng to quanh đỉnh: đỉnh phụ ở ±256 mẫu, công suất ≈ 1/4 đỉnh chính (do preamble lặp 2 lần)');
exportgraphics(f1, fullfile(thuMucHinh, 'buoc2c_tuong-quan.png'));

% ===== Hình 2: phân bố sai lệch đồng bộ, 1000 lần, TDL =====
dsSNRdb = [0 10 20];
lech = zeros(1000, numel(dsSNRdb));
for j = 1:numel(dsSNRdb)
    k = kTDL; k.snrdB = dsSNRdb(j);
    for i = 1:1000
        bits = randi([0 1], p.nData*2, 1);
        tx = [taoPreamble(p); ofdmMod(chenDMRS(qamMod(bits, p), p), p)];
        k.treMau = randi([0 2000]);
        lech(i, j) = dongBo(kenhTruyen(tx, k), p) - (k.treMau + 549);
    end
    fprintf('SNR %2d dB: sai lệch đồng bộ từ %d đến %d mẫu, %.1f%% trùng khớp tuyệt đối, %d lần bắt nhầm (ngoài -8..7)\n', ...
        dsSNRdb(j), min(lech(:,j)), max(lech(:,j)), 100*mean(lech(:,j) == 0), ...
        sum(lech(:,j) < -p.luiFFT | lech(:,j) > 7));
end
f2 = figure('Name', 'Sai lech', 'Theme', 'light');
canh = -10.5:1:10.5;                 % lần bắt nhầm nằm ngoài trục, nên đếm riêng ở tiêu đề
for j = 1:numel(dsSNRdb)
    histogram(lech(:,j), canh, 'DisplayName', sprintf('%d dB', dsSNRdb(j))); hold on;
end
hGH = xline([-p.luiFFT-0.5, 7.5], 'r--', 'DisplayName', 'giới hạn an toàn -8..7 (lùi FFT 8 mẫu)');
hGH(2).HandleVisibility = 'off';     % hai vạch cùng nghĩa, chú thích một lần
nNham = sum(lech < -p.luiFFT | lech > 7);
grid on; xlabel('Sai lệch vị trí tìm được so với vị trí thật (mẫu)'); ylabel('Số lần (trên 1000)');
title(sprintf('Sai lệch đồng bộ qua TDL-C; bắt nhầm (ngoài -8..7): %d / %d / %d lần ở 0 / 10 / 20 dB', nNham));
legend;
exportgraphics(f2, fullfile(thuMucHinh, 'buoc2c_sai-lech-dong-bo.png'));

% ===== Hình 3: BER khi biết vị trí khung và khi tự đồng bộ =====
dsSNR = 0:6:30;  slotMoiDiem = 300;
ten = {'QPSK', '16QAM'};  dsM = [4 16];
ber = nan(2, 2, numel(dsSNR));
for iM = 1:2
    pM = themDMRS(nrParams('modOrder', dsM(iM)), 1);
    for iS = 1:numel(dsSNR)
        for cachDB = 1:2                         % 1 = biết vị trí, 2 = tự đồng bộ
            rng(100 + iS);                       % cùng chuỗi ngẫu nhiên cho 2 cách: so sánh công bằng
            nLoi = 0; nBit = 0;
            k = kTDL; k.snrdB = dsSNR(iS);
            for s = 1:slotMoiDiem
                bits = randi([0 1], pM.nData*log2(dsM(iM)), 1);
                tx = [taoPreamble(pM); ofdmMod(chenDMRS(qamMod(bits, pM), pM), pM)];
                k.treMau = randi([0 2000]);
                rx = kenhTruyen(tx, k);
                if cachDB == 1, viTri = k.treMau + 549; else, viTri = dongBo(rx, pM); end
                Y = ofdmDemod(catKhung(rx, viTri, pM), pM);
                bitsRx = qamDemod(canBang(Y, uocLuongKenh(Y, pM), pM, 'ZF'), pM);
                nLoi = nLoi + sum(bitsRx ~= bits);  nBit = nBit + numel(bits);
            end
            ber(iM, cachDB, iS) = nLoi / nBit;
        end
        fprintf('%-6s SNR %2d dB: BER biết vị trí %.2e, tự đồng bộ %.2e\n', ten{iM}, dsSNR(iS), ber(iM,1,iS), ber(iM,2,iS));
    end
end
f3 = figure('Name', 'BER dong bo', 'Theme', 'light');
for iM = 1:2
    semilogy(dsSNR, squeeze(ber(iM,1,:)), '-o', 'Color', mau(iM,:), 'DisplayName', [ten{iM} ' biết vị trí khung']); hold on;
    semilogy(dsSNR, squeeze(ber(iM,2,:)), '--x', 'Color', mau(iM,:), 'MarkerSize', 10, 'DisplayName', [ten{iM} ' tự đồng bộ']);
end
grid on; xlabel('SNR trung bình trên mỗi sóng mang con (dB)'); ylabel('BER');
title('Bước 2c: TDL-C + trễ ngẫu nhiên, ước lượng LS'); legend('Location', 'southwest');
exportgraphics(f3, fullfile(thuMucHinh, 'buoc2c_ber-dong-bo.png'));

fprintf('Hình đã lưu ở %s\n', thuMucHinh);
