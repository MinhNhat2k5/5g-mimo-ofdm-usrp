function tests = test_chuoi_buoc2e
% Test toàn chuỗi bước 2e: chuẩn hoá + DAC (testplan_buoc2e E1, E2).
tests = functiontests(localfunctions);
end

function testKhongNhieu(tc)          % E1
rng(53);
p = themDMRS(nrParams('modOrder', 4), 1);
k = struct('fs', p.fs, 'tdl', struct('loai', 'TDL-C', 'traiTre', 100e-9), 'catDAC', true);
nLoi = 0;
for s = 1:20
    bits = randi([0 1], p.nData*2, 1);
    tx = chuanHoaPhat([taoPreamble(p); ofdmMod(chenDMRS(qamMod(bits, p), p), p)], p);
    k.treMau = randi([0 2000]);  k.cfoHz = (2*rand - 1) * 14e3;
    rx = kenhTruyen(tx, k);
    [viTri, fHat] = dongBoCFO(rx, p);
    rx = buCFO(rx, fHat, p.fs);
    Y = ofdmDemod(catKhung(rx, viTri, p), p);
    x = buPhaCPE(canBang(Y, uocLuongKenh(Y, p), p, 'ZF'), p);
    nLoi = nLoi + sum(qamDemod(x, p) ~= bits);
end
verifyEqual(tc, nLoi, 0);
end

function ber = berAWGN(snr, coChuanHoa)
% AWGN, vị trí khung biết trước, 100 slot QPSK.
p = themDMRS(nrParams('modOrder', 4), 1);
nLoi = 0; nBit = 0;
for s = 1:100
    bits = randi([0 1], p.nData*2, 1);
    tx = [taoPreamble(p); ofdmMod(chenDMRS(qamMod(bits, p), p), p)];
    k = struct('snrdB', snr);
    if coChuanHoa, tx = chuanHoaPhat(tx, p); k.catDAC = true; end
    rx = kenhTruyen(tx, k);
    Y = ofdmDemod(catKhung(rx, 549, p), p);
    nLoi = nLoi + sum(qamDemod(canBang(Y, uocLuongKenh(Y, p), p, 'ZF'), p) ~= bits);
    nBit = nBit + numel(bits);
end
ber = nLoi / nBit;
end

function testMatSNR(tc)              % E2
rng(54); b1 = berAWGN(15, true);       % SNR thật 9 dB: đủ lỗi bit để so
rng(54); b0 = berAWGN(15 + 20*log10(0.5), false);
verifyGreaterThan(tc, b0, 0);        % đủ lỗi để phép so có nghĩa
% Không còn bằng tuyệt đối vì g = 0.5 có cắt hiếm; méo nhỏ nên chỉ cho kém hơn 10%.
verifyLessThanOrEqual(tc, b1, 1.1 * b0);
end
