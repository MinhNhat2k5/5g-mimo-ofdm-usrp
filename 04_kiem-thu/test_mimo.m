function tests = test_mimo
% Test các khối MIMO 2x2, bước 2f (testplan_buoc2f D5, M1-M8).
tests = functiontests(localfunctions);
end

function [x, p] = kyHieu2Lop(modOrder)
% Ký hiệu QAM ngẫu nhiên cho 2 lớp, [nData x 2].
p = themDMRS(nrParams('modOrder', modOrder), 2);
x = reshape(qamMod(randi([0 1], p.nData*2*log2(modOrder), 1), p), p.nData, 2);
end

function testDMRS2Cong(tc)           % D5
p = themDMRS(nrParams(), 2);
verifySize(tc, p.idxDMRS, [144 2]);
verifySize(tc, p.symDMRS, [144 2]);
verifyEqual(tc, p.idxDMRS(:,2), p.idxDMRS(:,1) + p.nSC*p.nSym);   % cùng ô, lớp 2
[~, l] = ind2sub([p.nSC p.nSym], p.idxDMRS(:,1));
verifyEqual(tc, unique(l), 3);
w = repmat([1; -1], 72, 1);                          % OCC tần số của cổng 1001
verifyEqual(tc, p.symDMRS(:,2), p.symDMRS(:,1) .* w, 'AbsTol', 1e-12);
verifyEqual(tc, p.nData, 3744);
end

function testOFDM2Anten(tc)          % M1
[x, p] = kyHieu2Lop(4);
p.luiFFT = 0;                        % lùi FFT làm quay pha, khứ hồi chỉ đúng khi không lùi (như O1)
g = chenDMRS(x, p);
s = ofdmMod(g, p);
verifySize(tc, s, [7680 2]);
verifyEqual(tc, s(:,2), ofdmMod(g(:,:,2), p), 'AbsTol', 1e-12);
verifyEqual(tc, ofdmDemod(s, p), g, 'AbsTol', 1e-10);
end

function testTaoKhung(tc)            % M2
[x, p] = kyHieu2Lop(4);
g = chenDMRS(x, p);
tx = taoKhung(g, p);
pre = taoPreamble(p);
verifySize(tc, tx, [548+7680 2]);
verifyEqual(tc, tx(1:548, 1), pre);
verifyEqual(tc, tx(1:548, 2), zeros(548, 1));
verifyEqual(tc, tx(549:end, :), ofdmMod(g, p) / sqrt(2), 'AbsTol', 1e-12);
% SISO: như các bước trước
p1 = themDMRS(nrParams(), 1);
g1 = chenDMRS(x(:,1), p1);
verifyEqual(tc, taoKhung(g1, p1), [pre; ofdmMod(g1, p1)]);
end

function testCongSuat(tc)            % M3
rng(71);
[~, p] = kyHieu2Lop(4);  p1 = themDMRS(nrParams(), 1);
P2 = 0; P1 = 0;
for i = 1:200
    x = reshape(qamMod(randi([0 1], p.nData*4, 1), p), p.nData, 2);
    t2 = taoKhung(chenDMRS(x, p), p);
    t1 = taoKhung(chenDMRS(x(:,1), p1), p1);
    P2 = P2 + mean(sum(abs(t2(549:end, :)).^2, 2));
    P1 = P1 + mean(abs(t1(549:end)).^2);
end
verifyEqual(tc, P2, P1, 'RelTol', 0.02);
end

function testUocLuongPhang(tc)       % M4
rng(72);
[x, p] = kyHieu2Lop(4);
p.luiFFT = 0;                        % Y dựng tay không qua ofdmDemod nên không có dốc pha do lùi FFT
G = complex(randn(2), randn(2));                     % G(r, t): anten phát t -> anten thu r
g = chenDMRS(x, p);
Y = zeros(p.nSC, p.nSym, 2);
for r = 1:2
    Y(:,:,r) = G(r,1)*g(:,:,1) + G(r,2)*g(:,:,2);
end
H = uocLuongKenh(Y, p);
verifySize(tc, H, [p.nSC p.nSym 2 2]);
for r = 1:2
    for t = 1:2
        verifyEqual(tc, H(:,:,r,t), G(r,t)*ones(p.nSC, p.nSym), 'AbsTol', 1e-10);
    end
end
end

function testUocLuongTDL(tc)         % M5
rng(73);
[x, p] = kyHieu2Lop(4);
k = struct('fs', p.fs, 'tdl', struct('loai', 'TDL-C', 'traiTre', 100e-9));
[rx, tt] = kenhTruyen(taoKhung(chenDMRS(x, p), p), k);
Hc = uocLuongKenh(ofdmDemod(rx(549:end, :), p), p);
% Đáp ứng thật: DFT của đáp ứng xung từng cặp (t, r), tính cả lùi FFT; nhân 1/sqrt(2) của taoKhung.
n = (0:size(tt.cir,1)-1).' + tt.n0 + p.luiFFT;
E = exp(-1j*2*pi*(p.scIdx-1) * n.' / p.Nfft);
saiSo = 0; tong = 0;
[kD, ~] = ind2sub([p.nSC p.nSym], p.idxData(:,1));
for r = 1:2
    for t = 1:2
        h = E * tt.cir(:, t, r) / sqrt(2);
        hHat = Hc(kD, 1, r, t);        % kênh tĩnh: lấy symbol 1 tại hàng dữ liệu
        saiSo = saiSo + sum(abs(hHat - h(kD)).^2);
        tong  = tong  + sum(abs(h(kD)).^2);
    end
end
% 200 kênh: lớn nhất 0.08%, trung bình 0.017% (SISO 0.003%). 0.2% = -27 dB, nhỏ hơn nhiễu mọi SNR dùng.
verifyLessThan(tc, saiSo / tong, 0.002);
end

function [Y, H, x, p] = oNgauNhien(sigma2)
% Mỗi ô dữ liệu một ma trận H 2x2 Rayleigh riêng, y = H*x + n.
[x, p] = kyHieu2Lop(4);
H = complex(randn(p.nSC, p.nSym, 2, 2), randn(p.nSC, p.nSym, 2, 2)) / sqrt(2);
g = chenDMRS(x, p);
Y = zeros(p.nSC, p.nSym, 2);
for r = 1:2
    Y(:,:,r) = H(:,:,r,1).*g(:,:,1) + H(:,:,r,2).*g(:,:,2) ...
        + sqrt(sigma2/2) * complex(randn(p.nSC, p.nSym), randn(p.nSC, p.nSym));
end
end

function testZF(tc)                  % M6
rng(74);
[Y, H, x, p] = oNgauNhien(0);
verifyEqual(tc, canBang(Y, H, p, 'ZF', 0), x, 'AbsTol', 1e-10);
verifyEqual(tc, canBang(Y, H, p, 'MMSE', 0), x, 'AbsTol', 1e-10);
end

function testMMSE(tc)                % M7
rng(75);
eZF = 0; eMM = 0;
for i = 1:20
    [Y, H, x, p] = oNgauNhien(1);                    % SNR 0 dB
    eZF = eZF + sum(abs(canBang(Y, H, p, 'ZF', 1) - x).^2, 'all');
    eMM = eMM + sum(abs(canBang(Y, H, p, 'MMSE', 1) - x).^2, 'all');
end
verifyLessThan(tc, eMM, eZF);
end

function testCPE2Lop(tc)             % M8
rng(76);
[x, p] = kyHieu2Lop(4);
[~, l] = ind2sub([p.nSC p.nSym], p.idxData(:,1));
xq = x .* exp(1j*0.2*(l - 3));                       % DMRS ở symbol 3
verifyEqual(tc, buPhaCPE(xq, p), x, 'AbsTol', 1e-10);
end
