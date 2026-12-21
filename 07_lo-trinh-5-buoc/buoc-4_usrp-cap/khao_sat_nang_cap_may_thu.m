% khao_sat_nang_cap_may_thu.m
% Khảo sát số liệu thật và vẽ hình minh hoạ cho 3 nâng cấp máy thu MIMO 2x2:
%   T1: Bù lệch giờ hai anten thu (canHaiAnten)
%   T2: Lọc nhiễu ước lượng kênh theo tần số (uocLuongKenh với soCapLoc)
%   T3: Loại slot rác bằng đỉnh tương quan chuẩn hoá (layKhungTuDong + giaiDong)
%   + Vẽ sơ đồ khối máy thu MIMO 2x2 lưu vào 06_ket-qua/hinh/so-do-khoi-may-thu-mimo.png

goc = fileparts(fileparts(fileparts(mfilename('fullpath'))));
run(fullfile(goc, 'startup.m'));
thuMucHinh = fullfile(goc, '06_ket-qua', 'hinh');
H = [1 0.5; 0.4 1];

%% 1) Khảo sát T1: Bù lệch giờ hai anten thu (SNR 25 dB, H = [1 0.5; 0.4 1], CFO 3 kHz)
fprintf('\n=== KHAO SAT T1: BU LECH GIO HAI ANTEN (SNR 25 dB, CFO 3 kHz) ===\n');
rng(301);
p = themDMRS(nrParams('modOrder', 4, 'preambleMoiAnten', true), 2);
bits = randi([0 1], p.nData*4, 1);
khung = chuanHoaPhat(taoKhung(chenDMRS(qamMod(bits, p), p), p), p);
xDong = taoDongPhat(khung, 25, 5000) * H.';
sach = kenhTruyen(xDong, struct('fs', p.fs, 'cfoHz', 3e3));
sigma2 = (p.gPhat^2/2) * sum(abs(H(:)).^2)/2 / 10^(25/10);
rxGoc = sach + sqrt(sigma2/2)*complex(randn(size(sach)), randn(size(sach)));

cacLech = [-60 -30 -10 -3 0 3 10 30 60];
evmTruoc = zeros(2, numel(cacLech));
evmSau   = zeros(2, numel(cacLech));
lechDoArr = zeros(1, numel(cacLech));
for i = 1:numel(cacLech)
    d = cacLech(i);
    if d >= 0
        rxLech = [rxGoc(1+d:end, 1), rxGoc(1:end-d, 2)];
    else
        k = -d;
        rxLech = [rxGoc(1:end-k, 1), rxGoc(1+k:end, 2)];
    end
    kqTruoc = giaiDong(rxLech, p, bits);
    [rxCan, lechDoArr(i)] = canHaiAnten(rxLech, p);
    kqSau = giaiDong(rxCan, p, bits);
    evmTruoc(:, i) = 100 * mean(kqTruoc.evm, 2);
    evmSau(:, i)   = 100 * mean(kqSau.evm, 2);
    fprintf('Lech %+3d mau (do %+3d): Truoc = %6.1f%% | %6.1f%%  -->  Sau can = %5.1f%% | %5.1f%%\n', ...
        d, lechDoArr(i), evmTruoc(1, i), evmTruoc(2, i), evmSau(1, i), evmSau(2, i));
end

f1 = figure('Name', 'T1 - Bu lech gio hai anten', 'Theme', 'light', 'Position', [100 100 920 460]);
ax1 = axes(f1);
plot(cacLech, min(evmTruoc(1,:), 80), '--o', 'LineWidth', 1.6, 'Color', [0.85 0.33 0.10]); hold on;
plot(cacLech, min(evmTruoc(2,:), 80), '--s', 'LineWidth', 1.6, 'Color', [0.93 0.69 0.13]);
plot(cacLech, evmSau(1,:), '-o', 'LineWidth', 2.0, 'Color', [0.00 0.45 0.74]);
plot(cacLech, evmSau(2,:), '-s', 'LineWidth', 2.0, 'Color', [0.30 0.75 0.93]);
yline(15, ':r', 'Ngưỡng đạt 15%', 'LineWidth', 1.5, 'LabelHorizontalAlignment', 'left');
grid on;
xlabel('Độ lệch giữa rx1 và rx0 (mẫu)');
ylabel('EVM trung bình (%) [cắt hiển thị tại 80%]');
title('T1: Ảnh hưởng lệch thời gian ghi giữa hai bo và hiệu quả của canHaiAnten (SNR 25 dB)');
legend('Trước căn - Luồng 1', 'Trước căn - Luồng 2', 'Sau căn (T1) - Luồng 1', 'Sau căn (T1) - Luồng 2', ...
    'Location', 'north');
ylim([0 85]);
ax1.Toolbar = [];
exportgraphics(f1, fullfile(thuMucHinh, 'nangcap_t1_bu-lech-gio.png'), 'Resolution', 150);

%% 2) Khảo sát T2: Lọc nhiễu ước lượng kênh (SNR 25 dB, phẳng & TDL-C 100 ns)
fprintf('\n=== KHAO SAT T2: LOC NHIEU UOC LUONG KENH (SNR 25 dB, 100 slot) ===\n');
dsW = [1 3 5 9 15];
evmPhang = zeros(1, numel(dsW));
evmTDLC  = zeros(1, numel(dsW));
saiSoM5  = zeros(1, numel(dsW));
tdlCfg = struct('loai', 'TDL-C', 'traiTre', 100e-9);

for iw = 1:numel(dsW)
    w = dsW(iw);
    % Kênh phẳng
    rng(302);
    evmPhang(iw) = 100 * mean(chayNhieuSlot(H, [], 25, 100, w), 'all');
    % Kênh đa đường TDL-C 100 ns
    rng(303);
    evmTDLC(iw) = 100 * median(chayNhieuSlot([], tdlCfg, 25, 100, w), 'all');
    % Sai số M5 (TDL-C không nhiễu, seed 73 giống test_mimo.m)
    rng(73);
    pM5 = themDMRS(nrParams('modOrder', 4, 'soCapLoc', w), 2);
    xM5 = reshape(qamMod(randi([0 1], pM5.nData*4, 1), pM5), pM5.nData, 2);
    [rxM5, tt] = kenhTruyen(taoKhung(chenDMRS(xM5, pM5), pM5), struct('fs', pM5.fs, 'tdl', tdlCfg));
    Hc = uocLuongKenh(ofdmDemod(rxM5(549:end, :), pM5), pM5);
    nTap = (0:size(tt.cir,1)-1).' + tt.n0 + pM5.luiFFT;
    E = exp(-1j*2*pi*(pM5.scIdx-1) * nTap.' / pM5.Nfft);
    [kD, ~] = ind2sub([pM5.nSC pM5.nSym], pM5.idxData(:,1));
    ss = 0; tg = 0;
    for r = 1:2
        for t = 1:2
            hTrue = E * tt.cir(:, t, r) / sqrt(2);
            ss = ss + sum(abs(Hc(kD, 1, r, t) - hTrue(kD)).^2);
            tg = tg + sum(abs(hTrue(kD)).^2);
        end
    end
    saiSoM5(iw) = 100 * ss / tg;
    fprintf('soCapLoc = %2d: EVM phang TB = %5.2f%%, EVM TDL-C trung vi = %5.2f%%, sai so M5 = %.4f%%\n', ...
        w, evmPhang(iw), evmTDLC(iw), saiSoM5(iw));
end

f2 = figure('Name', 'T2 - Loc nhieu uoc luong kenh', 'Theme', 'light', 'Position', [100 100 920 450]);
ax2 = axes(f2);
plot(dsW, evmPhang, '-o', 'LineWidth', 2.0, 'MarkerSize', 7, 'Color', [0.00 0.45 0.74]); hold on;
plot(dsW, evmTDLC, '-s', 'LineWidth', 2.0, 'MarkerSize', 7, 'Color', [0.85 0.33 0.10]);
plot(5, evmPhang(dsW==5), 'p', 'MarkerSize', 14, 'MarkerFaceColor', [0.2 0.7 0.2], 'Color', [0.1 0.5 0.1]);
yline(9.6, ':b', 'Mục tiêu kênh phẳng 9.6%', 'LineWidth', 1.4, 'LabelHorizontalAlignment', 'right');
grid on;
xticks(dsW);
xlabel('Số cặp ô DMRS lấy trung bình trượt (soCapLoc)');
ylabel('EVM (%) ở SNR 25 dB');
title('T2: Giảm nhiễu ước lượng kênh theo kích thước cửa sổ lọc trượt');
legend('Kênh phẳng H=[1 0.5;0.4 1] (TB)', 'Kênh đa đường TDL-C 100 ns (trung vị)', 'Điểm chọn (soCapLoc = 5)', ...
    'Location', 'east');
ax2.Toolbar = [];
exportgraphics(f2, fullfile(thuMucHinh, 'nangcap_t2_loc-kenh.png'), 'Resolution', 150);

%% 3) Khảo sát T3: Đỉnh tương quan chuẩn hoá và loại slot rác
fprintf('\n=== KHAO SAT T3: DINH TUONG QUAN VA LOAI SLOT RAC ===\n');
rng(304);
pT3 = themDMRS(nrParams('modOrder', 4, 'preambleMoiAnten', true), 2);
khungT3 = chuanHoaPhat(taoKhung(chenDMRS(qamMod(randi([0 1], pT3.nData*4, 1), pT3), pT3), pT3), pT3);

nhomTen = {'Phẳng 25 dB', 'Phẳng 15 dB', 'Phẳng 10 dB', 'Phẳng 5 dB', 'TDL-C 15 dB', 'TDL-C 10 dB', 'Chỉ nhiễu'};
dinhMin = zeros(1, numel(nhomTen));
dinhMed = zeros(1, numel(nhomTen));
dinhMax = zeros(1, numel(nhomTen));
tatCaDinh = cell(1, numel(nhomTen));

snrsPhang = [25 15 10 5];
for is = 1:numel(snrsPhang)
    tatCaDinh{is} = doDinhNhom(pT3, khungT3, H, [], snrsPhang(is), 200);
end
tatCaDinh{5} = doDinhNhom(pT3, khungT3, [], tdlCfg, 15, 200);
tatCaDinh{6} = doDinhNhom(pT3, khungT3, [], tdlCfg, 10, 200);
dn = zeros(1, 200);
for r = 1:200
    [~, ~, dn(r)] = dongBoCFO(complex(randn(8775, 2), randn(8775, 2)), pT3);
end
tatCaDinh{7} = dn;

for g = 1:numel(nhomTen)
    dinhMin(g) = min(tatCaDinh{g});
    dinhMed(g) = median(tatCaDinh{g});
    dinhMax(g) = max(tatCaDinh{g});
    fprintf('%-14s: min=%.4f, med=%.4f, max=%.4f\n', nhomTen{g}, dinhMin(g), dinhMed(g), dinhMax(g));
end

% Đếm slot rác trên bản ghi có 2 khoảng lặng dài ở giữa (3 vòng x 5 khung, SNR 25 dB, CFO 3 kHz)
rng(305);
bitsT3 = randi([0 1], pT3.nData*4, 1);
k3 = chuanHoaPhat(taoKhung(chenDMRS(qamMod(bitsT3, pT3), pT3), pT3), pT3);
vong = taoDongPhat(k3, 5, 40000);
sach3 = kenhTruyen([vong; vong; vong] * H.', struct('fs', pT3.fs, 'cfoHz', 3e3));
sig3 = (pT3.gPhat^2/2) * sum(abs(H(:)).^2)/2 / 10^(25/10);
rx3 = sach3 + sqrt(sig3/2)*complex(randn(size(sach3)), randn(size(sach3)));
kqKhongLoc = giaiDong(rx3, nrParams_nguong(pT3, 0), bitsT3);
kqCoLoc    = giaiDong(rx3, pT3, bitsT3);
nRacKhongLoc = sum(max(kqKhongLoc.nLoi, [], 1) > 100);
nRacCoLoc    = sum(max(kqCoLoc.nLoi, [], 1) > 100);
fprintf('Ban ghi 3 vong co khoang lang: Truoc T3 = %d/%d slot loi nang; Sau T3 = %d/%d (bo qua %d doan)\n', ...
    nRacKhongLoc, size(kqKhongLoc.nLoi, 2), nRacCoLoc, size(kqCoLoc.nLoi, 2), kqCoLoc.nBoQua);

f3 = figure('Name', 'T3 - Dinh tuong quan preamble', 'Theme', 'light', 'Position', [100 100 960 460]);
ax3 = axes(f3);
xg = 1:numel(nhomTen);
plot(xg, dinhMed, 'o', 'MarkerSize', 9, 'MarkerFaceColor', [0.00 0.45 0.74], 'Color', [0.00 0.45 0.74]); hold on;
for g = xg
    plot([g g], [dinhMin(g) dinhMax(g)], '-', 'LineWidth', 3.0, 'Color', [0.35 0.65 0.85]);
    plot([g-0.15 g+0.15], [dinhMin(g) dinhMin(g)], '-', 'LineWidth', 1.8, 'Color', [0.1 0.3 0.6]);
    plot([g-0.15 g+0.15], [dinhMax(g) dinhMax(g)], '-', 'LineWidth', 1.8, 'Color', [0.1 0.3 0.6]);
end
yline(pT3.nguongPreamble, '--r', sprintf('Ngưỡng p.nguongPreamble = %.2f', pT3.nguongPreamble), ...
    'LineWidth', 1.8, 'LabelHorizontalAlignment', 'left');
grid on;
xticks(xg); xticklabels(nhomTen);
ylim([0 1.08]); xlim([0.4 numel(nhomTen)+0.6]);
ylabel('Đỉnh tương quan chuẩn hoá (dinh)');
title(sprintf('T3: Phân tách đỉnh tương quan (200 khung/nhóm, CFO ±3 kHz) | Slot rác: %d -> %d', ...
    nRacKhongLoc, nRacCoLoc));
legend('Trung vị', 'Khoảng [min, max]', 'Location', 'southwest');
ax3.Toolbar = [];
exportgraphics(f3, fullfile(thuMucHinh, 'nangcap_t3_loai-slot-rac.png'), 'Resolution', 150);

%% 4) Vẽ sơ đồ khối máy thu MIMO 2x2 hoàn chỉnh
veSoDoKhoiMayThu(fullfile(thuMucHinh, 'so-do-khoi-may-thu-mimo.png'));
fprintf('Da luu 4 hinh tai: %s\n', thuMucHinh);

%% ---------- Hàm phụ ----------
function evmMat = chayNhieuSlot(H, tdl, snrdB, nSlot, soCapLoc)
p = themDMRS(nrParams('modOrder', 4, 'preambleMoiAnten', true, 'soCapLoc', soCapLoc), 2);
k = struct('fs', p.fs);
if isempty(tdl), doLoi = sum(abs(H(:)).^2); else, k.tdl = tdl; doLoi = 4; end
sigma2 = (p.gPhat^2/2) * doLoi/2 / 10^(snrdB/10);
evmMat = zeros(nSlot, 2);
for s = 1:nSlot
    bits = randi([0 1], p.nData*4, 1);
    xGoc = reshape(qamMod(bits, p), [], 2);
    tx = chuanHoaPhat(taoKhung(chenDMRS(xGoc, p), p), p);
    if ~isempty(H), tx = tx * H.'; end
    k.treMau = randi([0 500]); k.cfoHz = (2*rand - 1)*3e3;
    sach = kenhTruyen(tx, k);
    rx = sach + sqrt(sigma2/2)*complex(randn(size(sach)), randn(size(sach)));
    [viTri, fHat] = dongBoCFO(rx, p);
    Y = ofdmDemod(catKhung(buCFO(rx, fHat, p.fs), viTri, p), p);
    x = buPhaCPE(canBang(Y, uocLuongKenh(Y, p), p, 'ZF'), p);
    evmMat(s, :) = sqrt(mean(abs(x - xGoc).^2, 1));
end
end

function dArr = doDinhNhom(p, khung, H, tdl, snrdB, nRun)
dArr = zeros(1, nRun);
if isempty(H), doLoi = 4; else, doLoi = sum(abs(H(:)).^2); end
sigma2 = (p.gPhat^2/2) * doLoi/2 / 10^(snrdB/10);
for r = 1:nRun
    tx = khung;
    if ~isempty(H), tx = tx * H.'; end
    k = struct('fs', p.fs, 'treMau', randi([0 400]), 'cfoHz', (2*rand - 1)*3e3);
    if ~isempty(tdl), k.tdl = tdl; end
    sach = kenhTruyen(tx, k);
    rx = sach + sqrt(sigma2/2)*complex(randn(size(sach)), randn(size(sach)));
    [~, ~, dArr(r)] = dongBoCFO(rx, p);
end
end

function pOut = nrParams_nguong(pIn, nguong)
pOut = pIn;
pOut.nguongPreamble = nguong;
end

function veSoDoKhoiMayThu(duongDanHinh)
f = figure('Name', 'So do khoi may thu MIMO 2x2', 'Theme', 'light', ...
    'Position', [40 40 1440 780], 'Color', 'w');
ax = axes(f, 'Position', [0 0 1 1]);
axis(ax, [0 100 0 100]);
axis(ax, 'off');
hold(ax, 'on');
ax.Toolbar = [];

% Tiêu đề chính
text(ax, 50, 95.5, 'SƠ ĐỒ KHỐI MÁY THU MIMO-OFDM 2x2 (5G NR / USRP N210)', ...
    'HorizontalAlignment', 'center', 'FontSize', 16, 'FontWeight', 'bold', 'Color', [0.08 0.14 0.25], 'Interpreter', 'none');
text(ax, 50, 91.8, 'Đầu vào: rx0.dat (Bo 1), rx1.dat (Bo 2)  |  Màu vàng cam: Các khối nâng cấp của Thành & Thiện (T1, T2, T3)', ...
    'HorizontalAlignment', 'center', 'FontSize', 10.5, 'Color', [0.35 0.35 0.35], 'Interpreter', 'none');

% Màu chuẩn
mauGoc   = {[0.92 0.96 1.00], [0.15 0.42 0.72], '-'};
mauMoi   = {[1.00 0.95 0.85], [0.85 0.40 0.05], '-'};
mauTuong = {[0.95 0.95 0.96], [0.45 0.48 0.52], '--'};

% Hàng 1 (y = 68..82): Đọc file -> Căn 2 anten [T1] -> Cắt khung & Lọc rác [T3] -> Đồng bộ & bù CFO -> FFT
veKhoi(ax,  2, 68, 15.0, 14, {'Đọc IQ & Kiểm ADC', 'docFileIQ, tiLeBaoHoa', '(rx0.dat, rx1.dat)'}, mauGoc);
veKhoi(ax, 20, 68, 17.0, 14, {'[T1] Căn 2 anten thu', 'canHaiAnten', 'Bù lệch ±4114 mẫu', 'Cảnh báo nếu mất (R9)'}, mauMoi);
veKhoi(ax, 40, 68, 18.0, 14, {'[T3] Lấy khung & Lọc rác', 'layKhungTuDong', 'Bỏ đoạn dinh < 0.15', 'Cắt slot 7680 mẫu'}, mauMoi);
veKhoi(ax, 61, 68, 16.5, 14, {'Đồng bộ & Bù CFO', 'dongBoCFO, buCFO', 'Schmidl-Cox (L=256)', 'Chính xác bằng ZC 512'}, mauGoc);
veKhoi(ax, 80.5, 68, 14.5, 14, {'Tách OFDM (FFT)', 'ofdmDemod', 'Bỏ CP, lùi FFT 8 mẫu', 'Lấy 288 sóng mang con'}, mauGoc);

muiTen(ax, 17.0, 75, 20, 75);
muiTen(ax, 37.0, 75, 40, 75);
muiTen(ax, 58.0, 75, 61, 75);
muiTen(ax, 77.5, 75, 80.5, 75);

% Hàng 2 (y = 36..51): Ước lượng kênh [T2] -> Cân bằng ZF -> Bù pha CPE -> Giải QAM
veKhoi(ax, 74, 36, 21.0, 15, {'[T2] Ước lượng kênh 2x2', 'uocLuongKenh (DMRS OCC)', 'Bỏ dốc pha luiFFT trước', 'Lọc trượt movmean 5 cặp'}, mauMoi);
veKhoi(ax, 51, 36, 19.0, 15, {'Cân bằng kênh ZF', 'canBang (''ZF'')', 'x = inv(H''*H) * H'' * y', 'Tách 2 luồng không gian'}, mauGoc);
veKhoi(ax, 28, 36, 19.0, 15, {'Bù pha trôi CPE', 'buPhaCPE', 'Bám pha tuyến tính', 'từ DMRS symbol 3'}, mauGoc);
veKhoi(ax,  5, 36, 19.0, 15, {'Giải điều chế QAM', 'qamDemod', 'QPSK / 16QAM -> bit', 'Tách 2 lớp (nData x 2)'}, mauGoc);

% Nối từ ofdmDemod xuống uocLuongKenh và canBang
muiTen(ax, 87.5, 68, 87.5, 51);
line(ax, [83.5 83.5 60.5 60.5], [68 58.5 58.5 51], 'Color', [0.25 0.30 0.38], 'LineWidth', 1.6);
muiTen(ax, 60.5, 55, 60.5, 51);
text(ax, 72, 60.3, 'Lưới Y [288 x 14 x 2]', 'HorizontalAlignment', 'center', 'FontSize', 9, 'Color', [0.25 0.3 0.4], 'Interpreter', 'none');

muiTen(ax, 74, 43.5, 70, 43.5);
muiTen(ax, 51, 43.5, 47, 43.5);
muiTen(ax, 28, 43.5, 24, 43.5);

% Hàng 3 (y = 11..25): Các nhánh đo kiểm & LDPC
veKhoi(ax,  5, 11, 21.5, 14, {'Đầu ra & Đánh giá', 'BER, EVM từng luồng', 'Vẽ chòm sao QPSK/16QAM', 'Kiểm ngưỡng EVM < 15%'}, mauGoc);
veKhoi(ax, 30, 11, 21.5, 14, {'[T4 - Hướng phát triển]', 'Giải mã LDPC (H4 + T4)', 'Tính LLR mềm -> nrDLSCHDecoder', '(Chờ chốt định dạng với Hưng)'}, mauTuong);
veKhoi(ax, 55, 11, 18.5, 14, {'Đánh giá kênh 2x2', 'pagesvd(H) -> cond(H)', 'Bảng biên độ |H| (dB)', 'Cảnh báo nếu cond(H) >= 10'}, mauGoc);
veKhoi(ax, 77, 11, 20.0, 14, {'Đo SNR ngoài băng', 'doSNR', 'Ô FFT trống xa tâm 154..190', 'Đối chiếu bo thật - mô phỏng'}, mauGoc);

% Mũi tên xuống hàng 3 (không cắt qua hộp nào)
muiTen(ax, 14.5, 36, 14.5, 25);
line(ax, [18 18 40.5 40.5], [36 30.5 30.5 25], 'Color', [0.45 0.48 0.52], 'LineWidth', 1.3, 'LineStyle', '--');
muiTen(ax, 40.5, 28, 40.5, 25);
line(ax, [80 80 64 64], [36 30.5 30.5 25], 'Color', [0.25 0.30 0.38], 'LineWidth', 1.6);
muiTen(ax, 64, 28, 64, 25);

% Đường slot đi ngoài mép phải (x = 97.5) từ tầng slot xuống doSNR, không đi xuyên qua hộp T2
line(ax, [95 97.5 97.5 87 87], [75 75 29.5 29.5 25], 'Color', [0.25 0.30 0.38], 'LineWidth', 1.6);
muiTen(ax, 87, 28, 87, 25);
text(ax, 97.0, 56, 'slot', 'HorizontalAlignment', 'right', 'FontSize', 9, 'Color', [0.25 0.3 0.4], 'Interpreter', 'none');

% Chú thích chân trang
rectangle(ax, 'Position', [5 3.0 2.5 2.5], 'FaceColor', mauGoc{1}, 'EdgeColor', mauGoc{2}, 'LineWidth', 1.5);
text(ax, 8.5, 4.2, 'Khối gốc của Nhật (02_mo-phong)', 'FontSize', 9.5, 'VerticalAlignment', 'middle', 'Interpreter', 'none');
rectangle(ax, 'Position', [33 3.0 2.5 2.5], 'FaceColor', mauMoi{1}, 'EdgeColor', mauMoi{2}, 'LineWidth', 1.8);
text(ax, 36.5, 4.2, 'Nâng cấp mới (T1, T2, T3 - Thành & Thiện)', 'FontSize', 9.5, 'VerticalAlignment', 'middle', 'Interpreter', 'none');
rectangle(ax, 'Position', [67 3.0 2.5 2.5], 'FaceColor', mauTuong{1}, 'EdgeColor', mauTuong{2}, 'LineWidth', 1.5, 'LineStyle', '--');
text(ax, 70.5, 4.2, 'Bước tiếp theo (T4 - phối hợp Hưng H4)', 'FontSize', 9.5, 'VerticalAlignment', 'middle', 'Interpreter', 'none');

exportgraphics(f, duongDanHinh, 'Resolution', 160);
end

function veKhoi(ax, x, y, w, h, dongChu, mau)
rectangle(ax, 'Position', [x y w h], 'Curvature', 0.14, ...
    'FaceColor', mau{1}, 'EdgeColor', mau{2}, 'LineWidth', 1.8, 'LineStyle', mau{3});
text(ax, x + w/2, y + h/2, dongChu, 'HorizontalAlignment', 'center', ...
    'VerticalAlignment', 'middle', 'FontSize', 9.5, 'Color', [0.08 0.10 0.14], 'Interpreter', 'none');
end

function muiTen(ax, x1, y1, x2, y2)
line(ax, [x1 x2], [y1 y2], 'Color', [0.25 0.30 0.38], 'LineWidth', 1.7);
dx = x2 - x1; dy = y2 - y1;
L = hypot(dx, dy);
if L < 1e-6, return; end
ux = dx / L; uy = dy / L;
px = -uy; py = ux;
dai = 1.1; rong = 0.55;
xv = [x2, x2 - dai*ux + rong*px, x2 - dai*ux - rong*px];
yv = [y2, y2 - dai*uy + rong*py, y2 - dai*uy - rong*py];
patch(ax, xv, yv, [0.25 0.30 0.38], 'EdgeColor', 'none');
end
