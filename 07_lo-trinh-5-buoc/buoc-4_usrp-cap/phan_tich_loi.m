% phan_tich_loi.m  Bit lỗi của rx.dat (SISO) nằm ở đâu: theo sóng mang con, theo symbol.
% Chỉ đọc file và in kết quả; không đổi máy thu. Chạy sau thu_file.m (cùng rx.dat, tx_ref.mat).
% Vì sao: B6 có EVM ~9% (QPSK lẽ ra gần như không lỗi) mà vẫn 0–7 bit lỗi/slot,
% nên nghi lỗi dồn vào vài ô hỏng (vạch nhiễu, mép băng) chứ không rải đều do nhiễu Gauss.
% Đọc file khác:  tenFile = 'rx_lan2.dat'; run('phan_tich_loi.m')  (tần số khác: xem fThu bên dưới)

goc = fileparts(fileparts(fileparts(mfilename('fullpath'))));
run(fullfile(goc, 'startup.m'));
if ~exist('tenFile', 'var'), tenFile = 'rx.dat'; end
thuMuc = fullfile(goc, '05_du-lieu', 'iq-tho');
load(fullfile(thuMuc, 'tx_ref.mat'), 'p', 'bits');
kq = giaiDong(docFileIQ(fullfile(thuMuc, tenFile)), p, bits);
nSlot = numel(kq.nLoi);

% --- Vị trí từng ô dữ liệu trong lưới: hàng = sóng mang con (1 = tần số thấp nhất), cột = symbol.
[sc, sym] = ind2sub([p.nSC, p.nSym], p.idxData(:, 1));

% --- Tần số thật của từng sóng mang con trên bo (Hz).
% File phát ở 100e6/12 S/s chứ không ở p.fs, nên khoảng cách sóng mang con thật là fsBo/Nfft.
fsBo = 100e6/12;                          % tốc độ mẫu bo đã chốt
% Tần số thu đặt trên bo (144 MHz gập về 44 MHz, không đảo phổ). Đo ở tần số khác thì đặt
% trước khi chạy, ví dụ  tenFile = 'rx_144M2.dat'; fThu = 44.2e6; run('phan_tich_loi.m')
if ~exist('fThu', 'var'), fThu = 44e6; end
lech = [-(p.nSC/2):-1, 1:p.nSC/2].';      % chỉ số so với DC, khớp p.scIdx (bỏ ô DC)
fSC  = fThu + lech * fsBo / p.Nfft;

% --- Bit lỗi và lỗi vector từng ô, cộng dồn qua mọi slot.
xGoc = qamMod(bits, p);
loiO = zeros(p.nData, 1);  e2 = zeros(p.nData, 1);  loiSlotSym = zeros(p.nSym, nSlot);
for s = 1:nSlot
    x = kq.xSlot(:, 1, s);
    loi = reshape(qamDemod(x, p) ~= bits, log2(p.modOrder), []);   % cột k = các bit của ô k
    nLoiO = sum(loi, 1).';
    loiO = loiO + nLoiO;
    e2   = e2 + abs(x - xGoc).^2;
    loiSlotSym(:, s) = accumarray(sym, nLoiO, [p.nSym 1]);
end
% Tự kiểm: tổng bit lỗi phải khớp số giaiDong đếm.
assert(sum(loiO) == sum(kq.nLoi), 'Tổng bit lỗi không khớp giaiDong: sai thứ tự bit?');

loiSC = accumarray(sc, loiO, [p.nSC 1]);
evmSC = sqrt(accumarray(sc, e2, [p.nSC 1]) ./ accumarray(sc, 1, [p.nSC 1]) / nSlot);  % xGoc công suất 1
loiSym = sum(loiSlotSym, 2);

fprintf('%s: %d slot, %d bit lỗi\n', tenFile, nSlot, sum(loiO));
fprintf('Khoảng cách sóng mang con thật: %.3f kHz; băng %.4f – %.4f MHz\n', ...
    fsBo/p.Nfft/1e3, fSC(1)/1e6, fSC(end)/1e6);

% Bao nhiêu sóng mang con chiếm phần lớn bit lỗi?
[loiGiam, thuTu] = sort(loiSC, 'descend');
tichLuy = cumsum(loiGiam) / sum(loiSC);
fprintf('Sóng mang con có lỗi: %d / %d. 5 ô lỗi nhiều nhất chiếm %.0f%% bit lỗi, 10 ô chiếm %.0f%%\n', ...
    nnz(loiSC), p.nSC, 100*tichLuy(5), 100*tichLuy(10));
fprintf('\nTop 15 sóng mang con theo bit lỗi:\n  hàng  tần số (MHz)  bit lỗi  EVM\n');
for i = 1:15
    k = thuTu(i);
    fprintf('  %4d  %11.4f  %7d  %5.1f%%\n', k, fSC(k)/1e6, loiSC(k), 100*evmSC(k));
end
fprintf('\nEVM trung vị theo sóng mang con: %.1f%%; mép dưới (hàng 1–12) %.1f%%, mép trên (277–288) %.1f%%\n', ...
    100*median(evmSC), 100*mean(evmSC(1:12)), 100*mean(evmSC(end-11:end)));

fprintf('\nBit lỗi theo symbol (symbol 3 là DMRS, không có dữ liệu):\n');
fprintf('  symbol %2d: %4d\n', [1:p.nSym; loiSym.']);

% --- Hình: bit lỗi và EVM theo tần số sóng mang con.
figure('Name', 'Loi theo song mang con', 'Theme', 'light');
tiledlayout(2, 1);
nexttile; stem(fSC/1e6, loiSC, '.'); grid on;
ylabel('Bit lỗi (cộng mọi slot)'); title(sprintf('%s: bit lỗi theo sóng mang con, %d slot', tenFile, nSlot), 'Interpreter', 'none');
nexttile; plot(fSC/1e6, 100*evmSC, '.-'); grid on;
xlabel('Tần số trên bo thu (MHz)'); ylabel('EVM (%)'); title('EVM theo sóng mang con');
exportgraphics(gcf, fullfile(goc, '06_ket-qua', 'hinh', 'buoc4_loi-theo-song-mang.png'));
