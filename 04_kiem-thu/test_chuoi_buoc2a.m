function tests = test_chuoi_buoc2a
% Test toàn chuỗi bước 2a: BER qua AWGN so với lý thuyết (testplan_buoc2a A1-A3).
tests = functiontests(localfunctions);
end

function [ber, nBit] = berMoPhong(M, snr, nSlot)
% Chạy nSlot slot qua kênh AWGN, trả BER mô phỏng.
p = nrParams('modOrder', M);
nLoi = 0; nBit = 0;
for s = 1:nSlot
    bits = randi([0 1], p.nSC*p.nSym*log2(M), 1);
    rx = kenhTruyen(ofdmMod(taoLuoi(qamMod(bits, p), p), p), struct('snrdB', snr));
    bitsRa = qamDemod(layLuoi(ofdmDemod(rx, p), p), p);
    nLoi = nLoi + sum(bitsRa ~= bits);
    nBit = nBit + numel(bits);
end
ber = nLoi / nBit;
end

function b = berLyThuyet(M, snr)
% SNR ở đây là Es/N0; berawgn cần Eb/N0 = Es/N0 - 10log10(log2 M).
b = berawgn(snr - 10*log10(log2(M)), 'qam', M);
end

function testQPSK(tc)                % A1
rng(11);
ber = berMoPhong(4, 6, 30);          % ~240k bit, ~5500 bit lỗi
tiLe = ber / berLyThuyet(4, 6);
verifyGreaterThan(tc, tiLe, 0.85);
verifyLessThan(tc, tiLe, 1.15);
end

function testQAM16(tc)               % A2
rng(12);
ber = berMoPhong(16, 14, 60);        % ~970k bit
tiLe = ber / berLyThuyet(16, 14);
verifyGreaterThan(tc, tiLe, 0.8);
verifyLessThan(tc, tiLe, 1.2);
end

function testKhongNhieu(tc)          % A3
for M = [4 16]
    verifyEqual(tc, berMoPhong(M, Inf, 2), 0);
end
end
