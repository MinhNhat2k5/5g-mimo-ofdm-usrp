function tests = test_chuoi_buoc2c
% Test toàn chuỗi bước 2c: preamble + trễ + đồng bộ (testplan_buoc2c E1, E2).
tests = functiontests(localfunctions);
end

function ber = berDongBo(snr, nSlot, tuDongBo)
% tuDongBo = true: máy thu tự tìm khung; false: dùng vị trí thật (để so sánh).
p = themDMRS(nrParams('modOrder', 4), 1);
k = struct('fs', p.fs, 'tdl', struct('loai', 'TDL-C', 'traiTre', 100e-9), 'snrdB', snr);
nLoi = 0; nBit = 0;
for s = 1:nSlot
    bits = randi([0 1], p.nData*2, 1);
    tx = [taoPreamble(p); ofdmMod(chenDMRS(qamMod(bits, p), p), p)];
    k.treMau = randi([0 2000]);
    rx = kenhTruyen(tx, k);
    if tuDongBo, viTri = dongBo(rx, p); else, viTri = k.treMau + 549; end
    Y = ofdmDemod(catKhung(rx, viTri, p), p);
    bitsRa = qamDemod(canBang(Y, uocLuongKenh(Y, p), p, 'ZF'), p);
    nLoi = nLoi + sum(bitsRa ~= bits);
    nBit = nBit + numel(bits);
end
ber = nLoi / nBit;
end

function testKhongNhieu(tc)          % E1
rng(33);
verifyEqual(tc, berDongBo(Inf, 20, true), 0);
end

function testSoVoiBietViTri(tc)      % E2
rng(34); b1 = berDongBo(20, 200, true);
rng(34); b0 = berDongBo(20, 200, false);
verifyLessThanOrEqual(tc, b1, 1.05 * b0);
end
