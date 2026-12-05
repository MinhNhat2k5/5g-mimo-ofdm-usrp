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
