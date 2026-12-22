% doi_chieu_mo_phong.m  So bản ghi bo thật (SISO) với mô phỏng ở cùng SNR: in bảng, vẽ EVM theo sóng mang con.
% Không cần đo lại: chỉ đọc rx.dat và tx_ref.mat. Logic ở 02_mo-phong/doi-chieu/doiChieuMoPhong.m (có test).
% Biến đặt trước khi chạy (đều có mặc định):
%   tenFile   tên file trong 05_du-lieu/iq-tho   (mặc định 'rx.dat')
%   fThu      tần số thu đặt trên bo, Hz         (mặc định 44e6)
%   thuMucAnh thư mục lưu ảnh                    (mặc định 06_ket-qua/hinh)
%   tienTo    tiền tố tên ảnh                    (mặc định 'buoc4_')

goc = fileparts(fileparts(fileparts(mfilename('fullpath'))));
run(fullfile(goc, 'startup.m'));
if ~exist('tenFile', 'var'),   tenFile = 'rx.dat'; end
if ~exist('fThu', 'var'),      fThu = 44e6; end
if ~exist('thuMucAnh', 'var'), thuMucAnh = fullfile(goc, '06_ket-qua', 'hinh'); end
if ~exist('tienTo', 'var'),    tienTo = 'buoc4_'; end
if ~isfolder(thuMucAnh), thuMucAnh = fullfile(goc, thuMucAnh); end

thuMuc = fullfile(goc, '05_du-lieu', 'iq-tho');
load(fullfile(thuMuc, 'tx_ref.mat'), 'p', 'bits');
kq = doiChieuMoPhong(docFileIQ(fullfile(thuMuc, tenFile)), p, bits);

% Ô bị vạch nhiễu ngoài (B7) tách riêng: so phần còn lại mới thấy bo có khớp mô hình không.
fsBo = 100e6/12;
lech = [-(p.nSC/2):-1, 1:p.nSC/2].';
fSC  = fThu + lech * fsBo / p.Nfft;
con  = 4:p.nSC;                                   % bỏ 3 ô thấp nhất (ô vạch nhiễu và 2 ô bị rò, B7)

fprintf('%s: so với mô phỏng kênh phẳng + nhiễu trắng ở cùng SNR\n', tenFile);
fprintf('                       Bo thật     Mô phỏng\n');
fprintf('Số slot giải được     %8d     %8d\n', kq.nSlotBo, kq.nSlotSim);
fprintf('SNR đo ô trống (dB)   %8.2f     %8.2f\n', kq.snrBo, kq.snrSim);
fprintf('EVM trung bình (%%)    %8.2f     %8.2f\n', 100*kq.evmBo, 100*kq.evmSim);
fprintf('BER                   %8.2e     %8.2e\n', kq.berBo, kq.berSim);
fprintf('EVM trung vị ô 4–288  %8.2f     %8.2f   (%%, bỏ 3 ô gần vạch nhiễu)\n', ...
    100*median(kq.evmScBo(con)), 100*median(kq.evmScSim(con)));
fprintf('EVM ô 1, 2, 3 (%%)     %s     %s\n', mat2str(round(100*kq.evmScBo(1:3)', 1)), ...
    mat2str(round(100*kq.evmScSim(1:3)', 1)));

% Hình: hai đường trên cùng trục (cùng đại lượng, cùng thang), ô vạch nhiễu tự lộ ra.
xanh = [0.145 0.490 0.878];  cam = [0.957 0.447 0.188];
figure('Theme', 'light', 'Position', [100 100 900 460]);
plot(fSC/1e6, 100*kq.evmScBo, '.-', 'Color', xanh, 'LineWidth', 1); hold on; grid on;
plot(fSC/1e6, 100*kq.evmScSim, '.-', 'Color', cam, 'LineWidth', 1);
yline(15, '--', 'Ngưỡng 15%', 'Color', [0.4 0.4 0.4]);
ylim([0 30]);
xlabel('Tần số trên bo thu (MHz)'); ylabel('EVM (%)');
legend({sprintf('Bo thật (EVM TB %.1f%%)', 100*kq.evmBo), sprintf('Mô phỏng cùng SNR %.1f dB (EVM TB %.1f%%)', kq.snrSim, 100*kq.evmSim)}, ...
    'Location', 'northeast');
title(sprintf('%s: EVM theo sóng mang con, bo thật so với mô phỏng (ô thấp nhất vượt trục: %.0f%%)', ...
    tenFile, 100*kq.evmScBo(1)), 'Interpreter', 'none');
exportgraphics(gcf, fullfile(thuMucAnh, [tienTo 'doi-chieu-mo-phong.png']), 'Resolution', 200);
