% ve_hinh_bao_cao.m  Vẽ bộ hình cho báo cáo từ một file thu SISO (rx.dat) của bo thật.
% Chỉ đọc file và vẽ; dùng đúng các hàm của máy thu nên số trên hình khớp thu_file.m.
% Biến đặt trước khi chạy (đều có mặc định):
%   tenFile   tên file trong 05_du-lieu/iq-tho         (mặc định 'rx.dat')
%   fThu      tần số thu đặt trên bo, Hz               (mặc định 44e6)
%   thuMucAnh thư mục lưu ảnh                          (mặc định 06_ket-qua/hinh)
%   tienTo    tiền tố tên ảnh                          (mặc định 'buoc4_')
% Ví dụ:  thuMucAnh = 'log/<buoi>/anh'; tienTo = 'B8_'; run('ve_hinh_bao_cao.m')
% Hình ra (mỗi hình một ý, để chèn thẳng vào LaTeX/PowerPoint):
%   evm-theo-slot          EVM và bit lỗi từng slot
%   pho-tin-hieu-thu       phổ công suất bản ghi, đánh dấu băng tín hiệu và vạch nhiễu ngoài
%   tuong-quan-preamble    đỉnh tương quan preamble (đồng bộ khung) trên cả bản ghi và quanh một đỉnh
%   chom-sao-truoc-sau     chòm sao một slot trước và sau cân bằng kênh
%   dap-ung-kenh           biên độ, pha kênh ước lượng từ DMRS theo tần số
%   chom-sao-moi-slot      chòm sao gộp mọi slot, tô riêng sóng mang con bị vạch nhiễu

goc = fileparts(fileparts(fileparts(mfilename('fullpath'))));
run(fullfile(goc, 'startup.m'));
if ~exist('tenFile', 'var'),   tenFile = 'rx.dat'; end
if ~exist('fThu', 'var'),      fThu = 44e6; end
if ~exist('thuMucAnh', 'var'), thuMucAnh = fullfile(goc, '06_ket-qua', 'hinh'); end
if ~exist('tienTo', 'var'),    tienTo = 'buoc4_'; end
if ~isfolder(thuMucAnh), thuMucAnh = fullfile(goc, thuMucAnh); end   % cho phép đường dẫn tương đối
assert(isfolder(thuMucAnh), 'Không có thư mục ảnh: %s', thuMucAnh);

thuMuc = fullfile(goc, '05_du-lieu', 'iq-tho');
load(fullfile(thuMuc, 'tx_ref.mat'), 'p', 'bits');
rx = docFileIQ(fullfile(thuMuc, tenFile));
kq = giaiDong(rx, p, bits);
nSlot = numel(kq.evm);
assert(nSlot > 0, 'Không giải được slot nào: kiểm file thu.');

% Hằng số chung cho mọi hình.
fsBo  = 100e6/12;                          % tốc độ mẫu thật của bo (p.fs là của mô phỏng)
xanh  = [0.145 0.490 0.878];               % #257de0: chuỗi chính
cam   = [0.957 0.447 0.188];               % #f47230: chỉ dùng cho chỗ cần chú ý (vạch nhiễu)
xam   = [0.40 0.40 0.40];                  % ngưỡng, chú thích phụ
lech  = [-(p.nSC/2):-1, 1:p.nSC/2].';      % chỉ số sóng mang con so với DC, khớp p.scIdx
fSC   = fThu + lech * fsBo / p.Nfft;       % tần số từng sóng mang con trên bo thu
fNhieu = 41.65e6;                          % vạch nhiễu ngoài thấy ở B2 (đo bằng mắt trên phổ)
set(groot, 'defaultAxesFontSize', 11);
luu = @(ten) exportgraphics(gcf, fullfile(thuMucAnh, [tienTo ten '.png']), 'Resolution', 200);

%% 1. EVM và bit lỗi theo slot
% Hai đại lượng khác thang nên hai ô chung trục slot, không dùng hai trục y.
figure('Theme', 'light', 'Position', [100 100 900 560]);
t = tiledlayout(2, 1, 'TileSpacing', 'compact');
nexttile;
plot(1:nSlot, 100*kq.evm, '.-', 'Color', xanh, 'LineWidth', 1, 'MarkerSize', 10); hold on;
yline(15, '--', 'Ngưỡng đạt 15%', 'Color', xam, 'LabelHorizontalAlignment', 'left');
yline(100*mean(kq.evm), ':', 'Color', xam);
ylim([0 20]); grid on; ylabel('EVM (%)');
title(sprintf('EVM từng slot (chấm mờ: trung bình %.1f%%)', 100*mean(kq.evm)));
nexttile;
bar(1:nSlot, kq.nLoi, 'FaceColor', xanh, 'EdgeColor', 'none');
grid on; ylabel('Bit lỗi / slot'); xlabel('Slot');
title(t, sprintf('%s: EVM và bit lỗi theo slot (%d slot, BER %.2e)', tenFile, nSlot, ...
    sum(kq.nLoi)/(nSlot*numel(bits))), 'Interpreter', 'none');
luu('evm-theo-slot');

%% 2. Phổ công suất bản ghi
% Welch, cửa sổ 4096 mẫu (~2 kHz/ô). Vạch dọc không vẽ lên chỗ vạch nhiễu (sẽ che nó): đánh dấu
% bằng tam giác ở tần số đã thấy ở B2 (đo khi chưa phát). Vạch 41,65 MHz nằm dưới mức tín hiệu
% nên trên phổ lúc phát không tách ra được; bằng chứng nó gây lỗi là EVM theo sóng mang con (B7).
[Pxx, f] = pwelch(double(rx), hann(4096), 2048, 4096, fsBo, 'centered');
fMHz = (fThu + f)/1e6;  PdB = 10*log10(Pxx);
figure('Theme', 'light', 'Position', [100 100 900 420]);
plot(fMHz, PdB, 'Color', xanh, 'LineWidth', 0.8); hold on; grid on;
xline([fSC(1) fSC(end)]/1e6, '--', 'Color', xam);
text(fThu/1e6, min(PdB) + 3, sprintf('Băng tín hiệu %.3f–%.3f MHz', fSC(1)/1e6, fSC(end)/1e6), ...
    'HorizontalAlignment', 'center', 'Color', xam);
nhan = {'40,4 MHz', '41,65 MHz (dưới mức tín hiệu)'};  canh = {'center', 'left'};
fv = [40.4e6 fNhieu];
for i = 1:2                                       % hai vạch nhiễu ngoài thấy ở B2
    pv = max(PdB(abs(fMHz - fv(i)/1e6) < 0.01));
    plot(fv(i)/1e6, pv + 2, 'v', 'Color', cam, 'MarkerFaceColor', cam, 'MarkerSize', 7);
    text(fv(i)/1e6, pv + 5, nhan{i}, 'HorizontalAlignment', canh{i}, 'Color', cam);
end
xlim([fThu - fsBo/2, fThu + fsBo/2]/1e6);  ylim([min(PdB) - 2, max(PdB) + 8]);
xlabel('Tần số trên bo thu (MHz)'); ylabel('PSD (dB/Hz, tương đối)');
title(sprintf('%s: phổ tín hiệu thu (tam giác: vạch nhiễu ngoài thấy ở B2)', tenFile), 'Interpreter', 'none');
luu('pho-tin-hieu-thu');

%% 3. Tương quan preamble
% Cùng công thức với dongBo.m: lọc phối hợp với [z; z] rồi chuẩn hoá theo năng lượng cửa sổ,
% nên 1 = khớp hoàn toàn. Ngưỡng nhận khung như layKhungTuDong (tx_ref.mat cũ chưa có trường này).
if isfield(p, 'nguongPreamble'), nguong = p.nguongPreamble; else, nguong = 0.15; end
pre = taoPreamble(p);  mau = pre(p.cpLen(2)+1:end);
c   = abs(filter(flipud(conj(mau)), 1, rx)).^2;
eRx = filter(ones(numel(mau), 1), 1, abs(rx).^2);
rho = c ./ (sum(abs(mau).^2) * eRx + eps);
tMs = (0:numel(rx)-1).' / fsBo * 1e3;
[dinh, viTriDinh] = findpeaks(rho, 'MinPeakHeight', nguong, 'MinPeakDistance', 4000);
figure('Theme', 'light', 'Position', [100 100 900 560]);
t = tiledlayout(2, 1, 'TileSpacing', 'compact');
nexttile;
plot(tMs, rho, 'Color', xanh, 'LineWidth', 0.8); hold on; grid on;
yline(nguong, '--', 'Ngưỡng nhận khung', 'Color', xam);
ylim([0 1]); xlabel('Thời gian (ms)'); ylabel('Tương quan chuẩn hoá');
title(sprintf('Cả bản ghi: %d đỉnh vượt ngưỡng, đỉnh trung vị %.2f', numel(dinh), median(dinh)));
nexttile;
k0 = viTriDinh(round(end/2));  vung = max(1, k0-600) : min(numel(rx), k0+600);
plot(vung - k0, rho(vung), '.-', 'Color', xanh, 'LineWidth', 1, 'MarkerSize', 8); grid on;
ylim([0 1]); xlabel('Mẫu so với đỉnh'); ylabel('Tương quan chuẩn hoá');
title('Quanh một đỉnh: đỉnh nhọn, rộng vài mẫu');
title(t, sprintf('%s: đồng bộ khung bằng preamble Zadoff-Chu', tenFile), 'Interpreter', 'none');
luu('tuong-quan-preamble');

%% 4. Chòm sao trước và sau cân bằng (slot đầu tiên)
% Làm lại đúng các bước của giaiDong cho một slot để lấy được ô dữ liệu trước cân bằng.
[slot, ~] = layKhungTuDong(rx, p);
Y = ofdmDemod(slot, p);  H = uocLuongKenh(Y, p);
x = buPhaCPE(canBang(Y, H, p, 'ZF'), p);
yTruoc = Y(p.idxData) / rms(Y(p.idxData));          % chuẩn hoá công suất để so cùng thang
figure('Theme', 'light', 'Position', [100 100 900 440]);
t = tiledlayout(1, 2, 'TileSpacing', 'compact');
nexttile; plot(real(yTruoc), imag(yTruoc), '.', 'Color', xanh, 'MarkerSize', 4);
axis equal; grid on; xlim([-2 2]); ylim([-2 2]); title('Trước cân bằng (sau FFT)');
xlabel('I'); ylabel('Q');
nexttile; plot(real(x), imag(x), '.', 'Color', xanh, 'MarkerSize', 4);
axis equal; grid on; xlim([-1.5 1.5]); ylim([-1.5 1.5]);
title(sprintf('Sau cân bằng, EVM %.1f%%', 100*kq.evm(1))); xlabel('I'); ylabel('Q');
title(t, sprintf('%s: chòm sao QPSK slot 1', tenFile), 'Interpreter', 'none');
luu('chom-sao-truoc-sau');

%% 5. Đáp ứng kênh ước lượng từ DMRS
% H chỉ một cột vì kênh coi như không đổi trong slot. Pha gỡ cuộn để thấy độ dốc (trễ),
% gồm cả 8 mẫu lùi cửa sổ FFT (p.luiFFT) cố ý.
h = H(:, 1);
figure('Theme', 'light', 'Position', [100 100 900 560]);
t = tiledlayout(2, 1, 'TileSpacing', 'compact');
nexttile; plot(fSC/1e6, 20*log10(abs(h)), '.-', 'Color', xanh, 'LineWidth', 1); grid on;
xline(fNhieu/1e6, '-', 'Vạch nhiễu', 'Color', cam, 'LineWidth', 1.5);
ylabel('|H| (dB)'); title('Biên độ');
nexttile; plot(fSC/1e6, unwrap(angle(h)), '.-', 'Color', xanh, 'LineWidth', 1); grid on;
ylabel('Pha (rad)'); xlabel('Tần số trên bo thu (MHz)'); title('Pha (đã gỡ cuộn)');
title(t, sprintf('%s: đáp ứng kênh ước lượng từ DMRS, slot 1', tenFile), 'Interpreter', 'none');
luu('dap-ung-kenh');

%% 6. Chòm sao gộp mọi slot, tách sóng mang con bị nhiễu
[sc, ~] = ind2sub([p.nSC, p.nSym], p.idxData(:, 1));
[~, oNhieu] = min(abs(fSC - fNhieu));               % sóng mang con gần vạch nhiễu nhất
laNhieu = (sc == oNhieu);
xAll = reshape(kq.xSlot(:, 1, :), p.nData, nSlot);
figure('Theme', 'light', 'Position', [100 100 640 600]);
plot(real(xAll(~laNhieu, :)), imag(xAll(~laNhieu, :)), '.', 'Color', xanh, 'MarkerSize', 2); hold on;
plot(real(xAll(laNhieu, :)), imag(xAll(laNhieu, :)), '.', 'Color', cam, 'MarkerSize', 6);
axis equal; grid on; xlim([-2 2]); ylim([-2 2]); xlabel('I'); ylabel('Q');
% Chú thích bằng hai đường giả để mỗi nhóm có đúng một mục.
l1 = plot(nan, nan, '.', 'Color', xanh, 'MarkerSize', 14);
l2 = plot(nan, nan, '.', 'Color', cam, 'MarkerSize', 14);
legend([l1 l2], {sprintf('%d sóng mang con còn lại', p.nSC - 1), ...
    sprintf('Sóng mang con %.3f MHz (vạch nhiễu)', fSC(oNhieu)/1e6)}, 'Location', 'southoutside');
title(sprintf('%s: chòm sao gộp %d slot', tenFile, nSlot), 'Interpreter', 'none');
luu('chom-sao-moi-slot');

fprintf('Đã lưu 6 hình vào %s (tiền tố %s)\n', thuMucAnh, tienTo);
fprintf('Slot %d, EVM TB %.1f%%, BER %.2e; %d đỉnh preamble vượt ngưỡng, đỉnh trung vị %.2f\n', ...
    nSlot, 100*mean(kq.evm), sum(kq.nLoi)/(nSlot*numel(bits)), numel(dinh), median(dinh));
