function tests = test_chuoi_buoc1
% Test toàn chuỗi bước 1, kênh lý tưởng (testplan E1).
tests = functiontests(localfunctions);
end

function testBERbangKhong(tc)       % E1
for M = [4 16]
    p = nrParams('modOrder', M);
    nBit = p.nSC * p.nSym * log2(M);
    bits = randi([0 1], nBit, 1);
    tx = ofdmMod(taoLuoi(qamMod(bits, p), p), p);
    rx = tx;                                   % kênh lý tưởng
    bitsRa = qamDemod(layLuoi(ofdmDemod(rx, p), p), p);
    verifyEqual(tc, bitsRa, bits);
end
end
