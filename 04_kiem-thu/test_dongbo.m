function tests = test_dongbo
% Test preamble Zadoff-Chu và đồng bộ thời gian, bước 2c (testplan_buoc2c P1, P2, S1-S3, K1).
tests = functiontests(localfunctions);
end

function testCauTrucPreamble(tc)     % P1
p = themDMRS(nrParams(), 1);
pre = taoPreamble(p);
verifyEqual(tc, numel(pre), 548);
verifyEqual(tc, abs(pre), 0.75*ones(548,1), 'AbsTol', 1e-12);
verifyEqual(tc, pre(37:292), pre(293:548), 'AbsTol', 1e-12);   % hai nửa giống nhau
verifyEqual(tc, pre(1:36), pre(end-35:end), 'AbsTol', 1e-12);  % CP
end

function testTuTuongQuanZC(tc)       % P2
p = themDMRS(nrParams(), 1);
pre = taoPreamble(p);
z = pre(37:292);
r = ifft(fft(z) .* conj(fft(z)));          % tự tương quan vòng
verifyLessThan(tc, max(abs(r(2:end))) / abs(r(1)), 1e-9);
end

function [rx, d] = khungTre(p, k)
% Tạo 1 khung [preamble; slot], cho qua kênh có trễ ngẫu nhiên.
bits = randi([0 1], p.nData*2, 1);
tx = [taoPreamble(p); ofdmMod(chenDMRS(qamMod(bits, p), p), p)];
d = randi([0 2000]);
k.treMau = d;
rx = kenhTruyen(tx, k);
end

function testKhongNhieu(tc)          % S1
p = themDMRS(nrParams(), 1);
for i = 1:20
    [rx, d] = khungTre(p, struct());
    verifyEqual(tc, dongBo(rx, p), d + 549);
end
end

function testNhieu0dB(tc)            % S2
rng(31);
p = themDMRS(nrParams(), 1);
for i = 1:50
    [rx, d] = khungTre(p, struct('snrdB', 0));
    verifyEqual(tc, dongBo(rx, p), d + 549);
end
end

function testDaDuong(tc)             % S3
rng(32);
p = themDMRS(nrParams(), 1);
k = struct('fs', p.fs, 'tdl', struct('loai', 'TDL-C', 'traiTre', 100e-9), 'snrdB', 10);
for i = 1:100
    [rx, d] = khungTre(p, k);
    lech = dongBo(rx, p) - (d + 549);
    % Cho phép lệch âm tới -p.luiFFT: đỉnh có thể rơi trước tia đầu vài mẫu do bộ lọc nội suy
    % của kênh; cửa sổ FFT đã lùi 8 mẫu nên lệch trong -8..7 vẫn nằm trong CP (Nhật chốt).
    verifyGreaterThanOrEqual(tc, lech, -p.luiFFT);
    verifyLessThanOrEqual(tc, lech, 7);
end
end

function testCatKhungThieuMau(tc)    % K1
% Bản ghi chỉ còn 51 mẫu sau viTri: giống đồng bộ bắt nhầm sát cuối bản ghi.
p = themDMRS(nrParams(), 1);
slot = catKhung(ones(100, 1), 50, p);
verifyEqual(tc, size(slot), [7680 1]);
verifyEqual(tc, slot(1:51), ones(51, 1));
verifyEqual(tc, slot(52:end), zeros(7629, 1));
end
