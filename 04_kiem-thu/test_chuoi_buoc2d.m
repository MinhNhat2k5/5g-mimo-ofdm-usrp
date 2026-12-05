function tests = test_chuoi_buoc2d
% Test toàn chuỗi bước 2d: trễ + CFO + Schmidl-Cox (testplan_buoc2d E1, E2).
tests = functiontests(localfunctions);
end

function ber = berCFO(snr, nSlot, coCFO)
% coCFO = true: CFO ngẫu nhiên ±14 kHz, máy thu dùng dongBoCFO + buCFO + buPhaCPE.
% coCFO = false: không CFO, máy thu dùng dongBo của 2c (mốc so sánh).
p = themDMRS(nrParams('modOrder', 4), 1);
k = struct('fs', p.fs, 'tdl', struct('loai', 'TDL-C', 'traiTre', 100e-9), 'snrdB', snr);
nLoi = 0; nBit = 0;
for s = 1:nSlot
    bits = randi([0 1], p.nData*2, 1);
    tx = [taoPreamble(p); ofdmMod(chenDMRS(qamMod(bits, p), p), p)];
    k.treMau = randi([0 2000]);
    f = (2*rand - 1) * 14e3;             % rút cả khi không dùng, để hai cách cùng chuỗi ngẫu nhiên
    k.cfoHz = coCFO * f;
    rx = kenhTruyen(tx, k);
    if coCFO
        [viTri, fHat] = dongBoCFO(rx, p);
        rx = buCFO(rx, fHat, p.fs);
    else
        viTri = dongBo(rx, p);
    end
    Y = ofdmDemod(catKhung(rx, viTri, p), p);
    x = canBang(Y, uocLuongKenh(Y, p), p, 'ZF');
    if coCFO, x = buPhaCPE(x, p); end   % bù pha trôi do CFO dư
    bitsRa = qamDemod(x, p);
    nLoi = nLoi + sum(bitsRa ~= bits);
    nBit = nBit + numel(bits);
end
ber = nLoi / nBit;
end

function testKhongNhieu(tc)          % E1
rng(44);
verifyEqual(tc, berCFO(Inf, 20, true), 0);
end

function testSoVoiKhongCFO(tc)       % E2
rng(45); b1 = berCFO(20, 200, true);
rng(45); b0 = berCFO(20, 200, false);
verifyLessThanOrEqual(tc, b1, 1.5 * b0);
end
