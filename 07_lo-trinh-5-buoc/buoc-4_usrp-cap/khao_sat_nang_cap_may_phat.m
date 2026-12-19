% khao_sat_nang_cap_may_phat.m
% Đo số liệu chính thức (mô phỏng MATLAB, chưa có bo) cho nâng cấp máy phát MIMO 2x2:
%   H1/H2: tỉ lệ DAC cắt và EVM theo gPhat, có và không có giamPAPR (nhiễu cố định)
%   H4   : BER thô và BER sau giải mã LDPC theo SNR
% Hình lưu vào 06_ket-qua/hinh/nangcap_h*.png. Chép số in ra vào testplan_nang-cap-may-phat.md.
% Chạy khoảng vài phút.

goc = fileparts(fileparts(fileparts(mfilename('fullpath'))));
run(fullfile(goc, 'startup.m'));
if ~exist('thuMucHinh', 'var'), thuMucHinh = fullfile(goc, '06_ket-qua', 'hinh'); end
H = [1 0.5; 0.4 1];
% Nhiễu cố định ứng với SNR 25 dB khi g = 0.5: cùng cách đo với bảng H1 của đề xuất.
sigma2 = (0.5^2/2) * sum(abs(H(:)).^2)/2 / 10^(25/10);
nKhung = 60;

%% 1) H1, H2: quét gPhat, có và không có giảm PAPR
fprintf('\n=== H1/H2: nhiễu cố định (SNR 25 dB khi g = 0.5), %d khung, QPSK ===\n', nKhung);
cauHinh = {  % gPhat, soLanPAPR, nguongPAPR, tên
    0.5,       0, 0.95, 'g 0.5 (cũ)'
    1/sqrt(2), 0, 0.95, 'g 0.707 (H1)'
    0.85,      0, 0.95, 'g 0.85'
    1.0,       0, 0.95, 'g 1.0'
    0.85,      1, 0.95, 'g 0.85 + PAPR 1 lần'
    0.85,      2, 0.95, 'g 0.85 + PAPR 2 lần (H2)'
    0.85,      3, 0.95, 'g 0.85 + PAPR 3 lần'
    0.85,      2, 0.90, 'g 0.85 + PAPR 2 lần, 0.90'
    1.0,       3, 0.95, 'g 1.0 + PAPR 3 lần'};
nCH = size(cauHinh, 1);
tlCat = zeros(nCH, 1);  evmCat = zeros(nCH, 1);  evmNhieu = zeros(nCH, 1);
for c = 1:nCH
    rng(501);                                    % cùng dữ liệu, cùng nhiễu cho mọi cấu hình
    p = themDMRS(nrParams('modOrder', 4, 'preambleMoiAnten', true, 'gPhat', cauHinh{c, 1}, ...
        'soLanPAPR', cauHinh{c, 2}, 'nguongPAPR', cauHinh{c, 3}), 2);
    nVuot = 0;  nGT = 0;  e2Cat = 0;  e2Nhieu = 0;
    for s = 1:nKhung
        bits = randi([0 1], p.nData*4, 1);
        xGoc = reshape(qamMod(bits, p), [], 2);
        khung = chuanHoaPhat(taoKhung(giamPAPR(chenDMRS(xGoc, p), p), p), p);
        [tx, n] = taoDongPhat(khung, 1, 0);      % DAC cắt ±1
        nVuot = nVuot + n;  nGT = nGT + 2*numel(khung);
        rxSach = tx * H.';
        nhieu = sqrt(sigma2/2) * complex(randn(size(rxSach)), randn(size(rxSach)));
        e2Cat   = e2Cat   + mean(abs(giaiMotKhung(rxSach, p) - xGoc).^2, 'all');
        e2Nhieu = e2Nhieu + mean(abs(giaiMotKhung(rxSach + nhieu, p) - xGoc).^2, 'all');
    end
    tlCat(c) = nVuot / nGT;
    evmCat(c) = sqrt(e2Cat / nKhung);  evmNhieu(c) = sqrt(e2Nhieu / nKhung);
    fprintf('%-28s cắt %7.4f%%  EVM chỉ do cắt %5.2f%%  EVM có nhiễu %5.2f%%\n', ...
        cauHinh{c, 4}, 100*tlCat(c), 100*evmCat(c), 100*evmNhieu(c));
end

f1 = figure('Name', 'H1-H2', 'Theme', 'light', 'Position', [100 100 900 420]);
ax = axes(f1);
b = bar(ax, categorical(cauHinh(:, 4), cauHinh(:, 4)), 100*[evmCat evmNhieu]);
b(1).DisplayName = 'EVM chỉ do cắt';  b(2).DisplayName = 'EVM có nhiễu';
ylabel(ax, 'EVM (%)');  grid(ax, 'on');  legend(ax, 'Location', 'northwest');
title(ax, 'H1/H2: EVM theo biên độ phát và giảm PAPR (nhiễu cố định, mô phỏng)');
ax.Toolbar = [];
exportgraphics(f1, fullfile(thuMucHinh, 'nangcap_h1h2_evm.png'), 'Resolution', 150);

%% 2) H4: BER thô và sau giải mã LDPC theo SNR
fprintf('\n=== H4: LDPC tốc độ 0.5, QPSK, H = [1 .5; .4 1], 20 slot mỗi điểm ===\n');
cacSNR = 4:2:16;
berTho = zeros(size(cacSNR));  berMa = zeros(size(cacSNR));  bler = zeros(size(cacSNR));
p = themDMRS(nrParams('modOrder', 4, 'preambleMoiAnten', true, 'gPhat', 1/sqrt(2)), 2);
[cw, ldpc] = maHoaLDPC(p, 0.5, 1);
khung = chuanHoaPhat(taoKhung(chenDMRS(qamMod(cw, p), p), p), p);
for i = 1:numel(cacSNR)
    rng(600 + i);
    sg2 = (p.gPhat^2/2) * sum(abs(H(:)).^2)/2 / 10^(cacSNR(i)/10);
    rx = kenhTruyen(taoDongPhat(khung, 20, 5000) * H.', struct('fs', p.fs, 'cfoHz', 3e3));
    rx = rx + sqrt(sg2/2) * complex(randn(size(rx)), randn(size(rx)));
    kq = giaiDong(rx, p, cw);
    nS = size(kq.xSlot, 3);  loiTin = 0;  nHong = 0;
    for s = 1:nS
        [tbHat, hong] = giaiMaLDPC(kq.xSlot(:, :, s), p, ldpc);
        loiTin = loiTin + sum(tbHat ~= ldpc.tb);  nHong = nHong + hong;
    end
    berTho(i) = sum(kq.nLoi, 'all') / (nS*numel(cw));
    berMa(i) = loiTin / (nS*ldpc.tbs);  bler(i) = nHong / nS;
    fprintf('SNR %2d dB: %2d slot, BER thô %.2e, BER sau LDPC %.2e, slot sai CRC %d\n', ...
        cacSNR(i), nS, berTho(i), berMa(i), nHong);
end
f2 = figure('Name', 'H4', 'Theme', 'light', 'Position', [100 100 700 430]);
ax = axes(f2);
semilogy(ax, cacSNR, max(berTho, 1e-6), '-o', 'LineWidth', 1.8, 'DisplayName', 'BER thô');  hold(ax, 'on');
semilogy(ax, cacSNR, max(berMa, 1e-6), '-s', 'LineWidth', 1.8, 'DisplayName', 'BER sau LDPC (0 vẽ ở 1e-6)');
grid(ax, 'on');  xlabel(ax, 'SNR mỗi ô ở máy thu (dB)');  ylabel(ax, 'BER');
legend(ax, 'Location', 'southwest');
title(ax, sprintf('H4: LDPC tốc độ 0.5, %d bit/slot, MIMO 2x2 QPSK (mô phỏng)', ldpc.tbs));
ax.Toolbar = [];
exportgraphics(f2, fullfile(thuMucHinh, 'nangcap_h4_ldpc.png'), 'Resolution', 150);

function x = giaiMotKhung(rx, p)
% Máy thu của Nhật cho một khung đã biết vị trí (không trễ, không CFO): FFT, ước lượng kênh, ZF.
Y = ofdmDemod(catKhung(rx, 549, p), p);
x = buPhaCPE(canBang(Y, uocLuongKenh(Y, p), p, 'ZF'), p);
end
