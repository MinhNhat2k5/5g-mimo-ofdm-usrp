function tests = test_chuoi_buoc2f
% Test toàn chuỗi bước 2f: MIMO 2x2 (testplan_buoc2f E1, E2, E3).
tests = functiontests(localfunctions);
end

function nLoi = chayMIMO(k, nSlot, kieu, p)
% Chuỗi 2x2 đầy đủ: phát -> kênh -> đồng bộ + CFO -> ước lượng -> cân bằng -> CPE. Trả số bit lỗi.
nLoi = 0;
sigma2 = 0; if isfield(k, 'snrdB'), sigma2 = 10^(-k.snrdB/10); end
for s = 1:nSlot
    bits = randi([0 1], p.nData*2*log2(p.modOrder), 1);
    tx = chuanHoaPhat(taoKhung(chenDMRS(qamMod(bits, p), p), p), p);
    k.treMau = randi([0 2000]);  k.cfoHz = (2*rand - 1) * 14e3;
    rx = kenhTruyen(tx, k);
    [viTri, fHat] = dongBoCFO(rx, p);
    Y = ofdmDemod(catKhung(buCFO(rx, fHat, p.fs), viTri, p), p);
    x = buPhaCPE(canBang(Y, uocLuongKenh(Y, p), p, kieu, sigma2), p);
    nLoi = nLoi + sum(qamDemod(x, p) ~= bits);
end
end

function testKhongNhieu(tc)          % E1
p = themDMRS(nrParams('modOrder', 4), 2);
k = struct('fs', p.fs, 'tdl', struct('loai', 'TDL-C', 'traiTre', 100e-9), 'catDAC', true);
for kieu = ["ZF" "MMSE"]
    rng(81);
    verifyEqual(tc, chayMIMO(k, 20, char(kieu), p), 0, char(kieu));
end
end

function ber = berAWGN(snr, nLop)
% Kênh đơn vị + AWGN, vị trí khung biết trước, 100 slot QPSK, ZF.
p = themDMRS(nrParams('modOrder', 4), nLop);
nLoi = 0; nBit = 0;
for s = 1:100
    bits = randi([0 1], p.nData*nLop*2, 1);
    rx = kenhTruyen(taoKhung(chenDMRS(qamMod(bits, p), p), p), struct('snrdB', snr));
    Y = ofdmDemod(catKhung(rx, 549, p), p);
    nLoi = nLoi + sum(qamDemod(canBang(Y, uocLuongKenh(Y, p), p, 'ZF', 0), p) ~= bits);
    nBit = nBit + numel(bits);
end
ber = nLoi / nBit;
end

function testMat3dB(tc)              % E2
rng(82); b2 = berAWGN(10, 2);
rng(82); b1 = berAWGN(10 - 10*log10(2), 1);
verifyGreaterThan(tc, b1, 0);        % đủ lỗi để phép so có nghĩa
verifyGreaterThanOrEqual(tc, b2, 0.8 * b1);
verifyLessThanOrEqual(tc, b2, 1.25 * b1);
end

function testMMSETotHon(tc)          % E3
p = themDMRS(nrParams('modOrder', 4), 2);
k = struct('fs', p.fs, 'tdl', struct('loai', 'TDL-C', 'traiTre', 100e-9), 'catDAC', true, 'snrdB', 15);
rng(83); nZF = chayMIMO(k, 100, 'ZF', p);
rng(83); nMM = chayMIMO(k, 100, 'MMSE', p);
verifyGreaterThan(tc, nZF, 0);
verifyLessThanOrEqual(tc, nMM, nZF);
end
