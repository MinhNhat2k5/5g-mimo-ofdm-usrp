function tests = test_cfo
% Test bù CFO và đồng bộ Schmidl-Cox, bước 2d (testplan_buoc2d B1, F1-F3, CP1, CP2).
tests = functiontests(localfunctions);
end

function [rx, d, f] = khungCFO(p, k, f)
% Tạo 1 khung [preamble; slot], qua kênh có trễ ngẫu nhiên và CFO f (Hz).
bits = randi([0 1], p.nData*2, 1);
tx = [taoPreamble(p); ofdmMod(chenDMRS(qamMod(bits, p), p), p)];
d = randi([0 2000]);
k.treMau = d;
k.cfoHz = f;
rx = kenhTruyen(tx, k);
end

function testBuCFO(tc)               % B1
p = nrParams();
x = complex(randn(1000, 1), randn(1000, 1));
for f = [-14e3 3e3]
    y = kenhTruyen(x, struct('cfoHz', f, 'fs', p.fs));
    verifyEqual(tc, buCFO(y, f, p.fs), x, 'AbsTol', 1e-9);
end
end

function testKhongNhieu(tc)          % F1
rng(41);
p = themDMRS(nrParams(), 1);
for f = [-14e3 -5e3 0 3e3 14e3]
    [rx, d] = khungCFO(p, struct('fs', p.fs), f);
    [viTri, fHat] = dongBoCFO(rx, p);
    verifyLessThan(tc, abs(fHat - f), 1);
    verifyEqual(tc, viTri, d + 549);
end
end

function testNhieu10dB(tc)           % F2
rng(42);
p = themDMRS(nrParams(), 1);
loi = zeros(100, 1);
for i = 1:100
    f = (2*rand - 1) * 14e3;
    [rx, d] = khungCFO(p, struct('fs', p.fs, 'snrdB', 10), f);
    [viTri, fHat] = dongBoCFO(rx, p);
    loi(i) = fHat - f;
    verifyEqual(tc, viTri, d + 549);
end
verifyLessThan(tc, max(abs(loi)), 500);
verifyLessThan(tc, sqrt(mean(loi.^2)), 200);
end

function testDaDuong(tc)             % F3
rng(43);
p = themDMRS(nrParams(), 1);
k = struct('fs', p.fs, 'tdl', struct('loai', 'TDL-C', 'traiTre', 100e-9), 'snrdB', 10);
for i = 1:100
    f = (2*rand - 1) * 14e3;
    [rx, d] = khungCFO(p, k, f);
    [viTri, fHat] = dongBoCFO(rx, p);
    % Ngưỡng 1 kHz (không phải 500 Hz như AWGN): kênh fade làm preamble tới yếu hơn,
    % sai số CFO lớn hơn (đo: RMS 247 Hz, lớn nhất 922 Hz). Nhật chốt 05/12/2026.
    verifyLessThan(tc, abs(fHat - f), 1000);
    lech = viTri - (d + 549);
    verifyGreaterThanOrEqual(tc, lech, -p.luiFFT);
    verifyLessThanOrEqual(tc, lech, 7);
end
end

function testBuPhaCPE(tc)            % CP1
rng(46);
for M = [4 16]
    p = themDMRS(nrParams('modOrder', M), 1);
    x = qamMod(randi([0 1], p.nData*log2(M), 1), p);
    [~, l] = ind2sub([p.nSC p.nSym], double(p.idxData));   % symbol của từng ô dữ liệu
    % Pha trôi tuyến tính như CFO dư: góc = a*(l - lDMRS), a ngẫu nhiên trong ±0.2 rad/symbol
    % (≈ ±450 Hz dư; ở symbol 14 lệch tới 2.2 rad, vượt xa pi/4).
    [~, lDMRS] = ind2sub([p.nSC p.nSym], double(p.idxDMRS(1)));
    a = 0.4*rand - 0.2;
    goc = a * ((1:p.nSym).' - lDMRS);
    y = buPhaCPE(x .* exp(1j*goc(l)), p);
    verifyEqual(tc, y, x, 'AbsTol', 1e-10);
end
end

function testKhongXoay(tc)           % CP2
rng(47);
p = themDMRS(nrParams('modOrder', 16), 1);
x = qamMod(randi([0 1], p.nData*4, 1), p);
verifyEqual(tc, buPhaCPE(x, p), x, 'AbsTol', 1e-10);
end
