function tests = test_nang_cap_may_thu
% Test nâng cấp máy thu MIMO 2x2: T1 (canHaiAnten), T2 (loc kenh), T3 (loai slot rac).
% Tham chiếu: 04_kiem-thu/testplan_nang-cap-may-thu.md (N1-N6, C1-C5, L1-L5).
tests = functiontests(localfunctions);
end

% ---------- Hàm phụ ----------
function [khung, bits, p] = khungMau(modOrder, varargin)
p = themDMRS(nrParams('modOrder', modOrder, 'preambleMoiAnten', true, varargin{:}), 2);
bits = randi([0 1], p.nData*2*log2(modOrder), 1);
khung = chuanHoaPhat(taoKhung(chenDMRS(qamMod(bits, p), p), p), p);
end

function H = Hchuan()
H = [1 0.5; 0.4 1];
end

function [rx, bits, p] = dongKenhPhang(H, snrdB, nLap, nLang, cfoHz)
[khung, bits, p] = khungMau(4);
x = taoDongPhat(khung, nLap, nLang) * H.';
k = struct('fs', p.fs, 'cfoHz', cfoHz);
sach = kenhTruyen(x, k);
if isinf(snrdB)
    rx = sach;
else
    sigma2 = (p.gPhat^2/2) * sum(abs(H(:)).^2)/2 / 10^(snrdB/10);
    rx = sach + sqrt(sigma2/2) * complex(randn(size(sach)), randn(size(sach)));
end
end

% ---------- Nhóm T3: Loại slot rác & đỉnh tương quan ----------
function testDinhTuongQuan(tc)               % N1
rng(201);
[khung, ~, p] = khungMau(4);
rxSach = khung * Hchuan().';
[~, dinh1] = dongBo(rxSach, p);
[~, ~, dinh2] = dongBoCFO(rxSach, p);
verifyGreaterThan(tc, dinh1, 0.99);
verifyLessThanOrEqual(tc, dinh1, 1 + 1e-12);
verifyGreaterThan(tc, dinh2, 0.99);
verifyLessThanOrEqual(tc, dinh2, 1 + 1e-12);

nhieu = complex(randn(8775, 2), randn(8775, 2));
[~, dn1] = dongBo(nhieu, p);
[~, ~, dn2] = dongBoCFO(nhieu, p);
verifyLessThan(tc, dn1, 0.05);
verifyLessThan(tc, dn2, 0.05);
end

function testKhongBoNhamSNR10dB(tc)         % N2
rng(202);
[khung, ~, p] = khungMau(4);
H = Hchuan();
sigma2 = (p.gPhat^2/2) * sum(abs(H(:)).^2)/2 / 10^(10/10);
for i = 1:200
    k = struct('fs', p.fs, 'treMau', randi([0 400]), 'cfoHz', (2*rand - 1)*3e3);
    sach = kenhTruyen(khung * H.', k);
    rx = sach + sqrt(sigma2/2)*complex(randn(size(sach)), randn(size(sach)));
    [~, ~, dinh] = dongBoCFO(rx, p);
    verifyGreaterThanOrEqual(tc, dinh, p.nguongPreamble, sprintf('Khung %d bi loai nham', i));
end
end

function testDaDuongTDLC(tc)                 % N3
rng(203);
[khung, ~, p] = khungMau(4);
k = struct('fs', p.fs, 'tdl', struct('loai', 'TDL-C', 'traiTre', 100e-9));
sigma2 = (p.gPhat^2/2) * 4/2 / 10^(15/10);
for i = 1:50
    k.treMau = randi([0 400]);
    k.cfoHz = (2*rand - 1)*3e3;
    sach = kenhTruyen(khung, k);
    rx = sach + sqrt(sigma2/2)*complex(randn(size(sach)), randn(size(sach)));
    [~, ~, dinh] = dongBoCFO(rx, p);
    verifyGreaterThanOrEqual(tc, dinh, p.nguongPreamble, sprintf('TDL-C khung %d < nguong', i));
end
end

function testLoaiSlotRacMIMO(tc)             % N4
rng(204);
[khung, bits, p] = khungMau(4);
vong = taoDongPhat(khung, 5, 40000);         % 40000 mau lang + 5 khung
dong = [vong; vong; vong] * Hchuan().';      % 2 khoang lang dai o giua ban ghi
sach = kenhTruyen(dong, struct('fs', p.fs, 'cfoHz', 3e3));
sigma2 = (p.gPhat^2/2) * sum(abs(Hchuan()).^2, 'all')/2 / 10^(25/10);
rx = sach + sqrt(sigma2/2)*complex(randn(size(sach)), randn(size(sach)));
kq = giaiDong(rx, p, bits);
verifyGreaterThan(tc, kq.nBoQua, 0);
verifyGreaterThanOrEqual(tc, size(kq.nLoi, 2), 12);
verifyLessThan(tc, max(sum(kq.nLoi, 1))/numel(bits), 1e-2);
end

function testChiCoNhieu(tc)                  % N5
rng(205);
p = themDMRS(nrParams('preambleMoiAnten', true), 2);
bits = randi([0 1], p.nData*4, 1);
rx = complex(randn(80000, 2), randn(80000, 2));
kq = giaiDong(rx, p, bits);
verifyEmpty(tc, kq.nLoi);
verifyGreaterThan(tc, kq.nBoQua, 0);
end

function testLoaiSlotRacSISO(tc)             % N6
rng(206);
p = themDMRS(nrParams(), 1);
bits = randi([0 1], p.nData*2, 1);
khung = chuanHoaPhat(taoKhung(chenDMRS(qamMod(bits, p), p), p), p);
vong = taoDongPhat(khung, 4, 40000);
dong = kenhTruyen([vong; vong], struct('fs', p.fs, 'cfoHz', 2e3, 'snrdB', 25));
kq = giaiDong(dong, p, bits);
verifyGreaterThan(tc, kq.nBoQua, 0);
verifyGreaterThanOrEqual(tc, numel(kq.nLoi), 6);
verifyLessThan(tc, max(kq.nLoi)/numel(bits), 1e-2);
end

% ---------- Nhóm T1: Bù lệch giờ hai anten ----------
function testCanHaiAntenNhieuMucLech(tc)     % C1
rng(211);
[rxGoc, bits, p] = dongKenhPhang(Hchuan(), 25, 20, 5000, 3e3);
kq0 = giaiDong(rxGoc, p, bits);
evm0 = 100 * mean(kq0.evm, 2);

cacLech = [-60 -30 -10 -3 0 3 10 30 60];
for d = cacLech
    if d >= 0
        rxLech = [rxGoc(1+d:end, 1), rxGoc(1:end-d, 2)]; % rx2 tre hon d mau
    else
        k = -d;
        rxLech = [rxGoc(1:end-k, 1), rxGoc(1+k:end, 2)]; % rx1 tre hon k mau
    end
    [rxCan, lechDo] = canHaiAnten(rxLech, p);
    verifyEqual(tc, lechDo, d, sprintf('Do sai muc lech %d', d));
    kq = giaiDong(rxCan, p, bits);
    evm = 100 * mean(kq.evm, 2);
    verifyLessThanOrEqual(tc, max(evm - evm0), 0.5, sprintf('EVM kem qua 0.5%% o lech %d', d));
end
end

function testBocNuaKhung(tc)                 % C2
rng(212);
[rxGoc, bits, p] = dongKenhPhang(Hchuan(), Inf, 15, 5000, 2e3);
nKhung = numel(taoPreamble(p)) + p.nSym*p.Nfft + sum(p.cpLen);
% Dich rx2 di (nKhung - 25) mau: hai anten se bat vao hai khung khac nhau, nhung hieu thuc te la -25
dDich = nKhung - 25;
rxLech = [rxGoc(1:end-dDich, 1), rxGoc(1+dDich:end, 2)];
[rxCan, lechDo] = canHaiAnten(rxLech, p);
verifyEqual(tc, lechDo, 25);
kq = giaiDong(rxCan, p, bits);
verifyGreaterThanOrEqual(tc, size(kq.nLoi, 2), 6);
verifyEqual(tc, kq.nLoi, zeros(2, size(kq.nLoi, 2)));
end

function testMatPreambleMotAnten(tc)         % C3
rng(213);
[rxGoc, bits, p] = dongKenhPhang([1 -1; 1 1], Inf, 10, 5000, 3e3);
[rxCan, lechDo] = verifyWarning(tc, @() canHaiAnten(rxGoc, p), 'canHaiAnten:matPreamble');
verifyEqual(tc, lechDo, 0);
verifyEqual(tc, rxCan, rxGoc);
kq = giaiDong(rxCan, p, bits);
verifyGreaterThanOrEqual(tc, size(kq.nLoi, 2), 8);
verifyEqual(tc, kq.nLoi, zeros(2, size(kq.nLoi, 2)));
end

function testCanHaiAntenSISO(tc)             % C4
rng(214);
p = themDMRS(nrParams(), 1);
rx = complex(randn(20000, 1), randn(20000, 1));
[rxCan, lechDo] = canHaiAnten(rx, p);
verifyEqual(tc, lechDo, 0);
verifyEqual(tc, rxCan, rx);
end

function chayPhatTmp(thuMuc, nLap, nLang) %#ok<INUSD>
goc = fileparts(fileparts(mfilename('fullpath')));
run(fullfile(goc, '07_lo-trinh-5-buoc', 'buoc-4_usrp-cap', 'ghi_tx_mimo.m'));
end

function kq = chayThuTmp(thuMuc)
thuMucHinh = thuMuc; %#ok<NASGU>
kq = [];
goc = fileparts(fileparts(mfilename('fullpath')));
run(fullfile(goc, '07_lo-trinh-5-buoc', 'buoc-4_usrp-cap', 'thu_mimo.m'));
close all
end

function testThuMimoScriptLech30Mau(tc)      % C5
rng(215);
f = tc.applyFixture(matlab.unittest.fixtures.TemporaryFolderFixture);
thuMuc = f.Folder;
chayPhatTmp(thuMuc, 12, 5000);
x = [docFileIQ(fullfile(thuMuc, 'tx0.dat')), docFileIQ(fullfile(thuMuc, 'tx1.dat'))];
rx = kenhTruyen(0.02 * x * Hchuan().', struct('fs', nrParams().fs, 'cfoHz', 3e3));
rx0 = rx(31:end, 1);
rx1 = rx(1:end-30, 2);                       % rx1 tre hon rx0 30 mau
ghiFileIQ(fullfile(thuMuc, 'rx0.dat'), rx0);
ghiFileIQ(fullfile(thuMuc, 'rx1.dat'), rx1);

kq = verifyWarningFree(tc, @() chayThuTmp(thuMuc));
verifyGreaterThanOrEqual(tc, size(kq.nLoi, 2), 8);
verifyEqual(tc, kq.nLoi, zeros(2, size(kq.nLoi, 2)));
verifyLessThan(tc, max(kq.evm(:)), 0.01);
end

% ---------- Nhóm T2: Lọc nhiễu ước lượng kênh ----------
function testMacDinhSoCapLoc(tc)             % L1
p = nrParams();
verifyEqual(tc, p.soCapLoc, 1);
end

function testLocKenhPhangKhongNhieu(tc)      % L2
rng(221);
[khung, ~, p] = khungMau(4);
p.soCapLoc = 5;
G = complex(randn(2), randn(2));
Y = ofdmDemod(khung(549:end, :) * G.', p);
H = uocLuongKenh(Y, p);
doc = exp(-1j*2*pi*(p.scIdx - 1)*p.luiFFT/p.Nfft);
for r = 1:2
    for t = 1:2
        HkyVong = repmat(p.gPhat * (G(r, t)/sqrt(2)) * doc, 1, p.nSym);
        verifyEqual(tc, H(:, :, r, t), HkyVong, 'AbsTol', 1e-10);
    end
end
end

function testLocKenhPhang25dB(tc)            % L3
e1 = zeros(1, 2); e5 = zeros(1, 2);
for w = [1 5]
    rng(222);
    kq = motDiemMimoLoc(Hchuan(), [], 25, 100, w);
    if w == 1, e1 = 100*kq.evm; else, e5 = 100*kq.evm; end
end
verifyLessThanOrEqual(tc, mean(e5), 9.6);
verifyLessThan(tc, mean(e5), mean(e1));
end

function testLocKenhTDLC25dB(tc)             % L4
e1 = zeros(100, 2); e5 = zeros(100, 2);
tdl = struct('loai', 'TDL-C', 'traiTre', 100e-9);
for w = [1 5]
    rng(223);
    p = themDMRS(nrParams('modOrder', 4, 'preambleMoiAnten', true, 'soCapLoc', w), 2);
    k = struct('fs', p.fs, 'tdl', tdl);
    sigma2 = (p.gPhat^2/2) * 4/2 / 10^(25/10);
    for s = 1:100
        bits = randi([0 1], p.nData*4, 1);
        xGoc = reshape(qamMod(bits, p), [], 2);
        tx = chuanHoaPhat(taoKhung(chenDMRS(xGoc, p), p), p);
        k.treMau = randi([0 500]); k.cfoHz = (2*rand - 1)*3e3;
        sach = kenhTruyen(tx, k);
        rx = sach + sqrt(sigma2/2)*complex(randn(size(sach)), randn(size(sach)));
        [viTri, fHat] = dongBoCFO(rx, p);
        Y = ofdmDemod(catKhung(buCFO(rx, fHat, p.fs), viTri, p), p);
        x = buPhaCPE(canBang(Y, uocLuongKenh(Y, p), p, 'ZF'), p);
        evm = sqrt(mean(abs(x - xGoc).^2, 1));
        if w == 1, e1(s, :) = evm; else, e5(s, :) = evm; end
    end
end
verifyLessThan(tc, median(e5(:)), median(e1(:)));
end

function testLocKenhSISO(tc)                 % L5
rng(224);
p1 = themDMRS(nrParams('soCapLoc', 1), 1);
p5 = themDMRS(nrParams('soCapLoc', 5), 1);
Y = complex(randn(p1.nSC, p1.nSym), randn(p1.nSC, p1.nSym));
verifyEqual(tc, uocLuongKenh(Y, p5), uocLuongKenh(Y, p1), 'AbsTol', 1e-12);
end

function kq = motDiemMimoLoc(H, tdl, snrdB, nSlot, soCapLoc)
p = themDMRS(nrParams('modOrder', 4, 'preambleMoiAnten', true, 'soCapLoc', soCapLoc), 2);
k = struct('fs', p.fs);
if isempty(tdl), doLoi = sum(abs(H(:)).^2); else, k.tdl = tdl; doLoi = 4; end
sigma2 = (p.gPhat^2/2) * doLoi/2 / 10^(snrdB/10);
lechBP = [0; 0];
for s = 1:nSlot
    bits = randi([0 1], p.nData*4, 1);
    xGoc = reshape(qamMod(bits, p), [], 2);
    tx = chuanHoaPhat(taoKhung(chenDMRS(xGoc, p), p), p);
    if ~isempty(H), tx = tx * H.'; end
    k.treMau = randi([0 500]); k.cfoHz = (2*rand - 1)*3e3;
    sach = kenhTruyen(tx, k);
    rx = sach + sqrt(sigma2/2)*complex(randn(size(sach)), randn(size(sach)));
    [viTri, fHat] = dongBoCFO(rx, p);
    Y = ofdmDemod(catKhung(buCFO(rx, fHat, p.fs), viTri, p), p);
    x = buPhaCPE(canBang(Y, uocLuongKenh(Y, p), p, 'ZF'), p);
    lechBP = lechBP + mean(abs(x - xGoc).^2, 1).';
end
kq.evm = sqrt(lechBP / nSlot);
end
