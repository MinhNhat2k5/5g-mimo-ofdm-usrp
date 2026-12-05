function tests = test_kenh
% Test hàm kênh truyền, bước 2a: AWGN (testplan_buoc2a K1-K5).
tests = functiontests(localfunctions);
end

function tx = tinHieuMau(p)
% 1 slot OFDM ngẫu nhiên, dùng chung cho các test.
bits = randi([0 1], p.nSC*p.nSym*log2(p.modOrder), 1);
tx = ofdmMod(taoLuoi(qamMod(bits, p), p), p);
end

function testCongTacTat(tc)          % K1
p = nrParams();
tx = tinHieuMau(p);
verifyEqual(tc, kenhTruyen(tx, struct()), tx);                 % không có trường snrdB
verifyEqual(tc, kenhTruyen(tx, struct('snrdB', Inf)), tx);     % snrdB = Inf
end

function testKichThuoc(tc)           % K2
p = nrParams();
tx = tinHieuMau(p);
verifySize(tc, kenhTruyen(tx, struct('snrdB', 10)), size(tx));
end

function testPhuongSaiNhieu(tc)      % K3
p = nrParams();
tx = repmat(tinHieuMau(p), 20, 1);   % 20 slot cho đủ mẫu thống kê
for snr = [0 10 20]
    n = kenhTruyen(tx, struct('snrdB', snr)) - tx;
    verifyEqual(tc, mean(abs(n).^2), 10^(-snr/10), 'RelTol', 0.05);
end
end

function testNhieuPhucTron(tc)       % K4
p = nrParams();
tx = repmat(tinHieuMau(p), 20, 1);
n = kenhTruyen(tx, struct('snrdB', 0)) - tx;         % sigma^2 = 1
verifyEqual(tc, mean(real(n).^2), 0.5, 'RelTol', 0.05);
verifyEqual(tc, mean(imag(n).^2), 0.5, 'RelTol', 0.05);
verifyLessThan(tc, abs(mean(n)), 0.02);
end

function testSNRSongMangCon(tc)      % K5
p = nrParams();
tx = tinHieuMau(p);
gTx = ofdmDemod(tx, p);
snr = 10;
loi = [];
for lan = 1:20                       % 20 slot: 80640 ô
    gRx = ofdmDemod(kenhTruyen(tx, struct('snrdB', snr)), p);
    loi = [loi; gRx(:) - gTx(:)]; %#ok<AGROW>
end
snrDo = 10*log10(mean(abs(gTx(:)).^2) / mean(abs(loi).^2));
verifyEqual(tc, snrDo, snr, 'AbsTol', 0.3);
end

% ===== Bước 2b: kênh đa đường TDL (testplan_buoc2b T1-T4) =====

function k = cauHinhTDL()
p = nrParams();
k = struct('fs', p.fs, 'tdl', struct('loai', 'TDL-C', 'traiTre', 100e-9));
end

function testTDLCoTacDung(tc)        % T1
p = nrParams();
tx = tinHieuMau(p);
rx = kenhTruyen(tx, cauHinhTDL());
verifySize(tc, rx, size(tx));
verifyGreaterThan(tc, norm(rx - tx), 0.1 * norm(tx));
end

function testTDLCongSuat(tc)         % T2
p = nrParams();
tx = tinHieuMau(p);
pRa = zeros(200,1);
for i = 1:200
    pRa(i) = mean(abs(kenhTruyen(tx, cauHinhTDL())).^2);
end
verifyEqual(tc, mean(pRa), mean(abs(tx).^2), 'RelTol', 0.1);
end

function testTDLMoiLanKhac(tc)       % T3
p = nrParams();
tx = tinHieuMau(p);
verifyNotEqual(tc, kenhTruyen(tx, cauHinhTDL()), kenhTruyen(tx, cauHinhTDL()));
end

function testTDLKhongThemTre(tc)     % T4
p = nrParams();
tx = tinHieuMau(p);
for i = 1:20
    rx = kenhTruyen(tx, cauHinhTDL());
    [c, lag] = xcorr(rx, tx, 20);
    [~, iMax] = max(abs(c));
    verifyGreaterThanOrEqual(tc, lag(iMax), 0);
    verifyLessThanOrEqual(tc, lag(iMax), 7);
end
end

% ===== Bước 2c: lệch thời gian (testplan_buoc2c R1) =====

function testTreMau(tc)              % R1
p = nrParams();
tx = tinHieuMau(p);
for d = [0 1 137]
    rx = kenhTruyen(tx, struct('treMau', d));
    verifyEqual(tc, numel(rx), numel(tx) + d);
    verifyEqual(tc, rx(1:d), zeros(d, 1));
    verifyEqual(tc, rx(d+1:end), tx);
end
end

% ===== Bước 2d: lệch tần số (testplan_buoc2d R2) =====

function testCFO(tc)                 % R2
p = nrParams();
tx = tinHieuMau(p);
n = (0:numel(tx)-1).';
for f = [0 -14e3 2.5e3]
    rx = kenhTruyen(tx, struct('cfoHz', f, 'fs', p.fs));
    verifyEqual(tc, rx, tx .* exp(1j*2*pi*f*n/p.fs), 'AbsTol', 1e-12);
end
end

% ===== Bước 2e: giới hạn DAC (testplan_buoc2e A1, A2) =====

function testCatDAC(tc)              % A1
tx = [0.3+0.4j; 1.5-0.3j; -2+3j; -0.99-1.01j; 1+1j];
rx = kenhTruyen(tx, struct('catDAC', true));
verifyEqual(tc, rx, [0.3+0.4j; 1-0.3j; -1+1j; -0.99-1j; 1+1j]);
end

function testCatDACTruocKenh(tc)     % A2
p = nrParams();
tx = 3 * tinHieuMau(p);                       % đủ lớn để chắc chắn bị cắt
k = cauHinhTDL(); k.catDAC = true;
rng(55); rx = kenhTruyen(tx, k);
txCat = complex(min(max(real(tx), -1), 1), min(max(imag(tx), -1), 1));
rng(55); rxMong = kenhTruyen(txCat, cauHinhTDL());
verifyEqual(tc, rx, rxMong, 'AbsTol', 1e-12);
end
