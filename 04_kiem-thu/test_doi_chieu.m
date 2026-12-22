function tests = test_doi_chieu
% test_doi_chieu  Test đối chiếu bản ghi bo với mô phỏng (testplan_doi-chieu.md).
tests = functiontests(localfunctions);
end

function setupOnce(tc)
% Một file phát QPSK như ghi_tx_file.m, 10 khung, không có đoạn lặng.
rng(1);
p = themDMRS(nrParams(), 1);
bits = randi([0 1], p.nData*log2(p.modOrder), 1);
khung = chuanHoaPhat(taoKhung(chenDMRS(qamMod(bits, p), p), p), p);
tc.TestData.p = p;  tc.TestData.bits = bits;
tc.TestData.tx = repmat(khung, 10, 1);
end

function [rx, p, bits] = banGhi(tc, snrdB)
% "Bản ghi bo" giả: mô phỏng AWGN ở SNR đã biết.
p = tc.TestData.p;  bits = tc.TestData.bits;
rng(2);
rx = kenhTruyen(tc.TestData.tx, struct('snrdB', snrdB));
end

function testD1KhopKhiDungMoHinh(tc)
[rx, p, bits] = banGhi(tc, 20);
kq = doiChieuMoPhong(rx, p, bits);
% kenhTruyen tính SNR trên ký hiệu chưa co; máy phát co g nên doSNR đo thấp hơn 20*log10(1/g) dB.
verifyLessThan(tc, abs(kq.snrBo - (20 + 20*log10(p.gPhat))), 1);
verifyLessThan(tc, abs(kq.snrSim - kq.snrBo), 0.5);
verifyLessThan(tc, abs(kq.evmSim - kq.evmBo) / kq.evmBo, 0.10);
verifyLessThan(tc, kq.berBo, 1e-3);
verifyLessThan(tc, kq.berSim, 1e-3);
end

function testD2ChiRaVachNhieu(tc)
[rx, p, bits] = banGhi(tc, 20);
% Vạch sin đúng tần số sóng mang con thấp nhất (hàng 1 của lưới = bin p.scIdx(1) của FFT),
% biên độ ngang một ô dữ liệu: đủ phá ô đó mà không đụng ô khác.
n = (0:numel(rx)-1).';
f = (p.scIdx(1) - 1 - p.Nfft) / p.Nfft;           % tần số chuẩn hoá (âm, nửa dưới băng)
rx = rx + rms(tc.TestData.tx) / sqrt(p.nSC) * exp(1j*2*pi*f*n);   % công suất ~ một ô
kq = doiChieuMoPhong(rx, p, bits);
verifyGreaterThan(tc, kq.evmScBo(1), 3 * kq.evmScSim(1));
verifyLessThan(tc, abs(median(kq.evmScBo(2:end)) - median(kq.evmScSim(2:end))) / median(kq.evmScSim(2:end)), 0.15);
end

function testD3DuTruong(tc)
[rx, p, bits] = banGhi(tc, 20);
kq = doiChieuMoPhong(rx, p, bits);
for ten = {'snrBo', 'snrSim', 'evmBo', 'evmSim', 'berBo', 'berSim', 'evmScBo', 'evmScSim'}
    verifyTrue(tc, isfield(kq, ten{1}), ten{1});
end
verifyEqual(tc, numel(kq.evmScBo), p.nSC);
verifyEqual(tc, numel(kq.evmScSim), p.nSC);
end
