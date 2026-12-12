function tests = test_khuhoi_mimo
% Test bước 4d - khứ hồi MIMO 2x2 qua kênh có nhiễu (testplan_buoc4d K1-K12).
tests = functiontests(localfunctions);
end

% ---------- Hàm phụ ----------
function H = Hcond(c)
% Ma trận đối xứng có cond(H) = c.
a = (c - 1) / (c + 1);
H = [1 a; a 1];
end

function kq = chay(seed, H, snrdB, nSlot, modOrder, kieu)
if nargin < 5, modOrder = 4; end
if nargin < 6, kieu = 'ZF'; end
rng(seed);
kq = motDiemMimo(struct('H', H, 'snrdB', snrdB, 'nSlot', nSlot, 'modOrder', modOrder, ...
    'kieu', kieu, 'cfoHz', 3e3));
end

function [slot, p, snrThat] = slotNhieu(H, sigma2)
% Một slot thu 2 anten; snrThat [2 x 1] (dB) tính từ định nghĩa: công suất mỗi ô, g^2/2 mỗi lớp.
p = themDMRS(nrParams('preambleMoiAnten', true), 2);
bits = randi([0 1], p.nData*4, 1);
khung = chuanHoaPhat(taoKhung(chenDMRS(qamMod(bits, p), p), p), p);
slot = khung(549:end, :) * H.';
slot = slot + sqrt(sigma2/2) * complex(randn(size(slot)), randn(size(slot)));
snrThat = 10*log10(sum(abs(H).^2, 2) * p.gPhat^2/2 / sigma2);
end

% ---------- Một điểm khảo sát ----------
function testDungSNR(tc)                     % K1
for s = [10 20 30]
    kq = chay(91, Hcond(2.63), s, 20);
    verifyEqual(tc, kq.snrThat, s, 'AbsTol', 0.2);
end
end

function testKhongNhieu(tc)                  % K2
for c = [1 2.63 10]
    for M = [4 16]
        kq = chay(92, Hcond(c), Inf, 5, M);
        verifyEqual(tc, kq.ber, [0; 0], sprintf('cond %g, M %d', c, M));
        verifyEqual(tc, kq.nSaiViTri, 0);
    end
end
end

function testCongThucEVM(tc)                 % K3
H = Hcond(2.63);
G = diag(inv(H'*H));
for s = [25 30]
    kq = chay(93, H, s, 50);
    % sigma2 so với công suất mỗi lớp = (tổng |H|^2 / 2 anten thu) / SNR
    sigma2 = sum(abs(H(:)).^2) / 2 / 10^(s/10);
    k = kq.evm.^2 ./ (sigma2 * G);
    verifyGreaterThanOrEqual(tc, k, 1, sprintf('SNR %d', s));
    verifyLessThanOrEqual(tc, k, 2.1, sprintf('SNR %d', s));
end
end

function testEVMGiamTheoSNR(tc)              % K4
evm = zeros(2, 0);
for s = 10:5:30
    kq = chay(94, Hcond(2.63), s, 20);
    evm(:, end+1) = kq.evm; %#ok<AGROW>
end
verifyLessThan(tc, diff(evm, 1, 2), 0);
end

function testEVMTangTheoCond(tc)             % K5
evm = zeros(2, 0);
for c = [1 2.63 5 10]
    kq = chay(95, Hcond(c), 25, 20);
    evm(:, end+1) = kq.evm; %#ok<AGROW>
end
verifyGreaterThan(tc, diff(evm, 1, 2), 0);
end

function testDatNguong(tc)                   % K6
kq = chay(96, Hcond(2.63), 24, 50);
verifyLessThan(tc, kq.evm, 0.15);
end

function testMMSE(tc)                        % K7
zf = chay(97, Hcond(10), 15, 50, 16, 'ZF');
mm = chay(97, Hcond(10), 15, 50, 16, 'MMSE');
verifyGreaterThan(tc, mean(zf.ber), 0);      % có lỗi thì so mới có nghĩa
verifyLessThanOrEqual(tc, mean(mm.ber), mean(zf.ber));
end

function testDongBo(tc)                      % K8
kq = chay(98, [1 0.5; 0.4 1], 15, 200);
verifyEqual(tc, kq.nSaiViTri, 0);
end

function testDongBoTrietTieu(tc)             % K9
kq = chay(99, [1 -1; 1 1], 15, 200);
verifyEqual(tc, kq.nSaiViTri, 0);
end

% ---------- Đo SNR ----------
function testDoSNR(tc)                       % K10
rng(100);
for s = 10:5:30
    d = zeros(2, 20);
    for i = 1:20
        [slot, p, that] = slotNhieu(Hcond(2.63), 0.125 * (1 + 0.449^2) / 10^(s/10));
        d(:, i) = doSNR(slot, p) - that;
    end
    verifyLessThan(tc, abs(mean(d, 2)), 1, sprintf('SNR %d', s));
end
end

function testDoSNRTungAnten(tc)              % K11
rng(101);
H = diag([1 10^(-10/20)]) * Hcond(2.63);
d = zeros(1, 20);
for i = 1:20
    [slot, p] = slotNhieu(H, 1e-4);
    s = doSNR(slot, p);
    d(i) = s(1) - s(2);
end
verifyEqual(tc, mean(d), 10, 'AbsTol', 1);
end

function testSNRTrongGiaiDong(tc)            % K12
rng(102);
for nLop = 1:2
    p = themDMRS(nrParams('preambleMoiAnten', true), nLop);
    bits = randi([0 1], p.nData*nLop*2, 1);
    khung = chuanHoaPhat(taoKhung(chenDMRS(qamMod(bits, p), p), p), p);
    x = taoDongPhat(khung, 10, 5000);        % kênh đơn vị: mỗi anten thu một lớp
    sigma2 = p.gPhat^2 / nLop / 10^(25/10);
    x = x + sqrt(sigma2/2) * complex(randn(size(x)), randn(size(x)));
    kq = giaiDong(x, p, bits);
    verifySize(tc, kq.snrdB, [nLop size(kq.nLoi, 2)]);
    verifyEqual(tc, mean(kq.snrdB, 2), 25*ones(nLop, 1), 'AbsTol', 1);
end
end
