% thu_mimo.m  Bước 4c - giải MIMO 2x2 từ hai file thu: rx0.dat (bo 1), rx1.dat (bo 2).
% Chép hai file từ Ubuntu vào 05_du-lieu/iq-tho/ rồi chạy. Cần mimo_ref.mat do ghi_tx_mimo.m tạo.
% Hai file phải bắt đầu ghi cùng lúc, lệch không quá 3 mẫu (0.4 us). Lệch làm pha kênh dốc theo tần
% số, phép tách DMRS theo cặp ô sai đi (đo, không nhiễu: 3 mẫu EVM 5%, 10 mẫu 17%, 30 mẫu có bit lỗi).
% Đọc file khác:  tenFile = {'rx0_lan2.dat', 'rx1_lan2.dat'}; run('thu_mimo.m')

goc = fileparts(fileparts(fileparts(mfilename('fullpath'))));
run(fullfile(goc, 'startup.m'));
if ~exist('tenFile', 'var'),    tenFile = {'rx0.dat', 'rx1.dat'}; end
if ~exist('tenRef', 'var'),     tenRef = 'mimo_ref.mat'; end
if ~exist('soCapLoc', 'var'),   soCapLoc = 5; end
if ~exist('thuMuc', 'var'),     thuMuc = fullfile(goc, '05_du-lieu', 'iq-tho'); end
if ~exist('thuMucHinh', 'var'), thuMucHinh = fullfile(goc, '06_ket-qua', 'hinh'); end
ref = load(fullfile(thuMuc, tenRef));                     % p, bits; thêm ldpc nếu phát có mã kênh (H4)
ref.p.soCapLoc = soCapLoc;

% 1) Đọc hai file, kiểm mức thu của từng bo trước khi giải.
rx0 = docFileIQ(fullfile(thuMuc, tenFile{1}));
rx1 = docFileIQ(fullfile(thuMuc, tenFile{2}));
if numel(rx0) ~= numel(rx1)
    warning('thu_mimo:doDai', 'Hai file dài khác nhau (%d và %d mẫu): cắt về file ngắn hơn.', ...
        numel(rx0), numel(rx1));
end
n = min(numel(rx0), numel(rx1));
rx = [rx0(1:n), rx1(1:n)];
for r = 1:2
    bh = tiLeBaoHoa(rx(:, r));
    fprintf('%s: %d mẫu, RMS %.4f, chạm biên ADC %.3f%%\n', tenFile{r}, n, rms(rx(:, r)), 100*bh);
    if bh > 1e-3
        warning('thu_mimo:baoHoa', '%s: ADC bão hoà (%.2f%% mẫu), giảm mức thu.', tenFile{r}, 100*bh);
    end
end

% 1b) Căn thời gian giữa hai bo nếu bị lệch (T1).
[rx, lechMau] = canHaiAnten(rx, ref.p);
if lechMau ~= 0
    fprintf('Đã bù lệch giữa hai bo: %d mẫu (%.2f us ở 100/12 MS/s)\n', lechMau, lechMau/(100e6/12)*1e6);
else
    fprintf('Hai bo đồng bộ (lệch 0 mẫu).\n');
end

% 2) Giải mọi slot.
fprintf('Lọc ước lượng kênh: trung bình trượt %d cặp DMRS.\n', ref.p.soCapLoc);
kq = giaiDong(rx, ref.p, ref.bits);
if kq.nBoQua > 0
    fprintf('Đã bỏ qua %d đoạn không có preamble hợp lệ (khoảng lặng/nhiễu).\n', kq.nBoQua);
end
if isempty(kq.nLoi)
    fprintf('Không tìm được khung nào: kiểm tra bên phát có chạy, samp_rate, tần số, mức thu.\n');
    return
end
nBit = numel(ref.bits) / 2;                              % số bit mỗi lớp trong một slot
for i = 1:size(kq.nLoi, 2)
    fprintf('Slot %2d: lỗi %4d | %4d bit / %d, EVM %5.1f | %5.1f%%, cond(H) %.1f, SNR %.1f | %.1f dB\n', ...
        i, kq.nLoi(:, i), nBit, 100*kq.evm(:, i), kq.condH(i), kq.snrdB(:, i));
end
for t = 1:2
    fprintf('Luồng %d: BER %.2e, EVM trung bình %.1f%% (đạt khi < 15%%)\n', ...
        t, mean(kq.nLoi(t, :)) / nBit, 100*mean(kq.evm(t, :)));
end

% 2b) H4: bộ phát có mã LDPC thì giải mã từng slot, so với bit thông tin gốc.
if isfield(ref, 'ldpc')
    nSlot = size(kq.xSlot, 3);
    kq.loiKhoi = false(1, nSlot);  kq.nLoiTin = zeros(1, nSlot);
    for s = 1:nSlot
        [tbHat, kq.loiKhoi(s)] = giaiMaLDPC(kq.xSlot(:, :, s), ref.p, ref.ldpc);
        kq.nLoiTin(s) = sum(tbHat ~= ref.ldpc.tb);
    end
    fprintf('LDPC tốc độ %.2f: %d/%d slot sai CRC, BER sau giải mã %.2e (BER thô %.2e)\n', ...
        ref.ldpc.tocDo, sum(kq.loiKhoi), nSlot, sum(kq.nLoiTin) / (nSlot*ref.ldpc.tbs), ...
        sum(kq.nLoi, 'all') / (nSlot*numel(ref.bits)));
end

% 3) Kênh: đường chéo phụ cho biết hai luồng trộn vào nhau nhiều hay ít.
fprintf('Biên độ kênh (dB so với đường mạnh nhất), hàng = anten thu, cột = anten phát:\n');
fprintf('  %6.1f %6.1f\n', 20*log10(kq.H / max(kq.H(:))).');
if median(kq.condH) >= 10
    warning('thu_mimo:condH', 'cond(H) = %.1f >= 10: khó tách hai luồng, đổi vị trí anten.', median(kq.condH));
end

% 4) Chòm sao slot cuối.
f = figure('Name', 'Chom sao MIMO', 'Theme', 'light', 'Position', [100 100 900 430]);
for t = 1:2
    ax = subplot(1, 2, t);
    plot(real(kq.x(:, t)), imag(kq.x(:, t)), '.');  axis equal; grid on;
    title(sprintf('Luồng %d: EVM %.1f%%', t, 100*kq.evm(t, end)));
    ax.Toolbar = [];                     % không để nút công cụ lọt vào hình lưu ra
end
exportgraphics(f, fullfile(thuMucHinh, 'buoc4_chom-sao-mimo.png'));
