function tests = test_dac
% Test chuẩn hoá biên độ ở máy phát và cắt DAC, bước 2e (testplan_buoc2e N1-N3).
tests = functiontests(localfunctions);
end

function tx = khungMau(p)
% Một khung [preamble; slot] với dữ liệu ngẫu nhiên.
bits = randi([0 1], p.nData*log2(p.modOrder), 1);
tx = [taoPreamble(p); ofdmMod(chenDMRS(qamMod(bits, p), p), p)];
end

function testHeSo(tc)                % N1
p = themDMRS(nrParams(), 1);
verifyEqual(tc, p.gPhat, 0.5);
tx = khungMau(p);
verifyEqual(tc, chuanHoaPhat(tx, p), 0.5 * tx, 'AbsTol', 1e-15);
end

function testKhongCat(tc)            % N2
rng(51);
p = themDMRS(nrParams('modOrder', 16), 1);
nCat = 0; nMau = 0;
for i = 1:200
    tx = chuanHoaPhat(khungMau(p), p);
    nCat = nCat + sum(abs(real(tx)) > 1 | abs(imag(tx)) > 1);
    nMau = nMau + numel(tx);
end
% g = 0.5 chấp nhận cắt hiếm (đo ~0.03% mẫu); ngưỡng 0.1% để chắc phần lớn khung không méo.
verifyLessThan(tc, nCat / nMau, 1e-3);
end

function e = evmQuaDAC(p, coChuanHoa)
% EVM (căn của sai số trung bình bình phương / công suất điểm QAM = 1) sau DAC + LS.
e2 = 0; n = 0;
for i = 1:50
    bits = randi([0 1], p.nData*4, 1);
    tx = [taoPreamble(p); ofdmMod(chenDMRS(qamMod(bits, p), p), p)];
    if coChuanHoa, tx = chuanHoaPhat(tx, p); end
    rx = kenhTruyen(tx, struct('catDAC', true));
    Y = ofdmDemod(catKhung(rx, 549, p), p);
    x = canBang(Y, uocLuongKenh(Y, p), p, 'ZF');
    e2 = e2 + sum(abs(x - qamMod(bits, p)).^2);
    n = n + numel(x);
end
e = sqrt(e2 / n);
end

function testCatGayMeo(tc)           % N3
rng(52);
p = themDMRS(nrParams('modOrder', 16), 1);
verifyGreaterThanOrEqual(tc, evmQuaDAC(p, false), 0.05);
verifyLessThan(tc, evmQuaDAC(p, true), 0.01);
end
