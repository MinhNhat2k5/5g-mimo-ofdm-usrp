function tests = test_chuoi_buoc2b
% Test toàn chuỗi bước 2b: TDL + DMRS + ước lượng LS + ZF (testplan_buoc2b B1-B3).
tests = functiontests(localfunctions);
end

function ber = berTDL(M, snr, nSlot, kieuUocLuong)
% Chạy nSlot slot qua kênh TDL-C. kieuUocLuong: 'LS' hoặc 'biet' (perfect CSI).
p = themDMRS(nrParams('modOrder', M), 1);
k = struct('fs', p.fs, 'tdl', struct('loai', 'TDL-C', 'traiTre', 100e-9), 'snrdB', snr);
nLoi = 0; nBit = 0;
for s = 1:nSlot
    bits = randi([0 1], p.nData*log2(M), 1);
    tx = ofdmMod(chenDMRS(qamMod(bits, p), p), p);
    [rx, tt] = kenhTruyen(tx, k);
    Y = ofdmDemod(rx, p);
    if strcmp(kieuUocLuong, 'biet')
        H = dapUngTanSo(tt, p);
    else
        H = uocLuongKenh(Y, p);
    end
    bitsRa = qamDemod(canBang(Y, H, p, 'ZF'), p);
    nLoi = nLoi + sum(bitsRa ~= bits);
    nBit = nBit + numel(bits);
end
ber = nLoi / nBit;
end

function testKhongNhieu(tc)          % B1
% Không đòi BER = 0: LS + nội suy tuyến tính sai ở ô kênh gần bằng 0 (xem testplan).
% 200 slot = 1.5 triệu bit (QPSK), 3 triệu bit (16QAM): đủ để ngưỡng 1e-5 có nghĩa.
rng(21);
for M = [4 16]
    verifyLessThan(tc, berTDL(M, Inf, 200, 'LS'), 1e-5);
end
end

function testBietKenh(tc)            % B2
rng(22);
ber = berTDL(4, 20, 400, 'biet');
lt = berfading(20 - 10*log10(2), 'qam', 4, 1);
verifyGreaterThan(tc, ber/lt, 0.6);
verifyLessThan(tc, ber/lt, 1.4);
end

function testUocLuongLS(tc)          % B3
rng(23);
berLS   = berTDL(4, 20, 400, 'LS');
berBiet = berTDL(4, 17, 400, 'biet');
verifyLessThanOrEqual(tc, berLS, 1.2 * berBiet);
end
