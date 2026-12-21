function tests = test_nang_cap_may_phat
% Test nâng cấp máy phát MIMO 2x2 H1-H4 (testplan_nang-cap-may-phat.md, P1-P14).
tests = functiontests(localfunctions);
end

% ---------- Hàm phụ ----------
function H = Hchuan()
H = [1 0.5; 0.4 1];
end

function sigma2 = nhieuCoDinh()
% Nhiễu cố định ứng với SNR 25 dB khi gPhat = 0.5 (cùng cách đo với bảng H1 của đề xuất).
sigma2 = (0.5^2/2) * sum(abs(Hchuan()).^2, 'all')/2 / 10^(25/10);
end

function [khung, bits, p] = khungMau(modOrder, varargin)
% Một khung 2 anten đã co biên độ; varargin ghi đè nrParams (gPhat, soLanPAPR...).
p = themDMRS(nrParams('modOrder', modOrder, 'preambleMoiAnten', true, varargin{:}), 2);
bits = randi([0 1], p.nData*2*log2(modOrder), 1);
khung = chuanHoaPhat(taoKhung(giamPAPR(chenDMRS(qamMod(bits, p), p), p), p), p);
end

function rx = quaKenh(x, p, sigma2)
% Kênh phẳng chuẩn, CFO 3 kHz, bắt đầu ghi ở chỗ ngẫu nhiên, nhiễu công suất sigma2 mỗi mẫu.
rx = kenhTruyen(x(randi([1 4000]):end, :) * Hchuan().', struct('fs', p.fs, 'cfoHz', 3e3));
rx = rx + sqrt(sigma2/2) * complex(randn(size(rx)), randn(size(rx)));
end

function tl = tiLeCat(x)
tl = mean(abs([real(x(:)); imag(x(:))]) > 1);
end

function chayPhat(thuMuc, luaChon) %#ok<INUSL> script đọc biến thuMuc
% Chạy ghi_tx_mimo.m vào thư mục tạm với file nhỏ; luaChon là struct các biến đặt trước khi chạy.
nLap = 3;  nLang = 1000; %#ok<NASGU>
if nargin < 2, luaChon = struct(); end
if isfield(luaChon, 'modOrder'),  modOrder  = luaChon.modOrder;  end %#ok<NASGU>
if isfield(luaChon, 'gPhat'),     gPhat     = luaChon.gPhat;     end %#ok<NASGU>
if isfield(luaChon, 'soLanPAPR'), soLanPAPR = luaChon.soLanPAPR; end %#ok<NASGU>
if isfield(luaChon, 'hauTo'),     hauTo     = luaChon.hauTo;     end %#ok<NASGU>
if isfield(luaChon, 'maKenh'),    maKenh    = luaChon.maKenh;    end %#ok<NASGU>
run(duongDan('ghi_tx_mimo.m'));
end

function ten = duongDan(script)
goc = fileparts(fileparts(mfilename('fullpath')));
ten = fullfile(goc, '07_lo-trinh-5-buoc', 'buoc-4_usrp-cap', script);
end

function thuMuc = thuMucTam(tc)
f = tc.applyFixture(matlab.unittest.fixtures.TemporaryFolderFixture);
thuMuc = f.Folder;
end

function x = docHaiFile(thuMuc, hauTo)
if nargin < 2, hauTo = ''; end
x = [docFileIQ(fullfile(thuMuc, ['tx0' hauTo '.dat'])), docFileIQ(fullfile(thuMuc, ['tx1' hauTo '.dat']))];
end

function b = docByte(ten)
f = fopen(ten, 'r');  b = fread(f, Inf, 'uint8=>uint8');  fclose(f);
end

function evm = evmQuaNhieu(p, khung, bits, sigma2)
% EVM trung bình hai luồng sau máy thu của Nhật (ZF), 10 khung, nhiễu cố định.
kq = giaiDong(quaKenh(taoDongPhat(khung, 10, 5000), p, sigma2), p, bits);
evm = mean(kq.evm, 'all');
end

% ---------- H1: tăng biên độ ----------
function testBienDoH1(tc)                    % P1
thuMoi = thuMucTam(tc);  thuCu = thuMucTam(tc);
chayPhat(thuMoi);                            % mặc định mới
chayPhat(thuCu, struct('gPhat', 0.5));       % bản cũ
r = load(fullfile(thuMoi, 'mimo_ref.mat'));
verifyEqual(tc, r.p.gPhat, 1/sqrt(2), 'AbsTol', 1e-12);
xMoi = docHaiFile(thuMoi);  xCu = docHaiFile(thuCu);
lai = 20*log10(rms(xMoi(1001:end, :)) ./ rms(xCu(1001:end, :)));
verifyEqual(tc, lai, [3 3], 'AbsTol', 0.1);
verifyLessThan(tc, tiLeCat(docHaiFile(thuMoi) / (1 - 1e-6)), 1e-3);   % chạm ±1 = đã bị cắt
end

function testH1EVM(tc)                       % P2
rng(402);
[khung, bits, p] = khungMau(4);              % gPhat 0.5
evmCu = evmQuaNhieu(p, khung, bits, nhieuCoDinh());
pMoi = p;  pMoi.gPhat = 1/sqrt(2);
evmMoi = evmQuaNhieu(pMoi, chuanHoaPhat(khung / p.gPhat, pMoi), bits, nhieuCoDinh());
verifyLessThan(tc, evmMoi, 0.8 * evmCu);     % kỳ vọng khoảng 0.7 lần (3 dB)
end

% ---------- H2: giảm PAPR ----------
function testPAPRTat(tc)                     % P3
rng(403);
p = themDMRS(nrParams('modOrder', 4), 2);
g = chenDMRS(qamMod(randi([0 1], p.nData*4, 1), p), p);
verifyEqual(tc, giamPAPR(g, p), g);          % soLanPAPR mặc định 0
verifyEqual(tc, giamPAPR(g, p, 0, 0.5), g);
end

function testPAPRGiuDMRS(tc)                 % P4
rng(404);
p = themDMRS(nrParams('modOrder', 16, 'gPhat', 0.85), 2);
g = chenDMRS(qamMod(randi([0 1], p.nData*8, 1), p), p);
gMoi = giamPAPR(g, p, 2, 0.95);
khongPhaiDL = true(size(g));  khongPhaiDL(p.idxData) = false;
verifyEqual(tc, gMoi(khongPhaiDL), g(khongPhaiDL));        % DMRS và ô trống giữ đúng từng bit
verifyGreaterThan(tc, norm(gMoi(p.idxData) - g(p.idxData)), 0);
verifySize(tc, gMoi, size(g));
end

function testPAPRDinh(tc)                    % P5
rng(405);
nKhong = 0;  nCo = 0;  nTong = 0;
for s = 1:50
    [k0, ~, ~] = khungMau(4, 'gPhat', 0.85);
    rng(1000 + s);  [k2, ~, ~] = khungMau(4, 'gPhat', 0.85, 'soLanPAPR', 2);
    nKhong = nKhong + sum(abs([real(k0(:)); imag(k0(:))]) > 1);
    nCo    = nCo    + sum(abs([real(k2(:)); imag(k2(:))]) > 1);
    nTong  = nTong + 2*numel(k0);
end
verifyLessThan(tc, nCo / nTong, 1e-3);       % đạt ngưỡng cắt của nhóm
verifyLessThan(tc, nCo, nKhong / 5);         % ít hơn hẳn khi không giảm PAPR
end

function testPAPRPhoSach(tc)                 % P6
rng(406);
p = themDMRS(nrParams('modOrder', 4, 'preambleMoiAnten', true, 'gPhat', 0.85), 2);
ngoai = setdiff(1:p.Nfft, p.scIdx);          % dải bảo vệ và ô DC
pNgoai = [0 0];
for lan = [0 2]
    for s = 1:20
        rng(2000 + s);
        bits = randi([0 1], p.nData*4, 1);
        pp = p;  pp.soLanPAPR = lan;
        k = chuanHoaPhat(taoKhung(giamPAPR(chenDMRS(qamMod(bits, pp), pp), pp), pp), pp);
        [x, ~] = taoDongPhat(k(549:end, :), 1, 0);          % slot sau DAC (đã cắt ±1)
        Y = ofdmDemodToanBo(x(:, 1), p);
        pNgoai(1 + (lan > 0)) = pNgoai(1 + (lan > 0)) + sum(abs(Y(ngoai, :)).^2, 'all');
    end
end
verifyLessThan(tc, pNgoai(2), 0.5 * pNgoai(1));            % DAC cắt ít hơn -> ít tràn phổ hơn
end

function Y = ofdmDemodToanBo(x, p)
% FFT từng symbol, giữ mọi ô (kể cả dải bảo vệ), không lùi cửa sổ.
Y = zeros(p.Nfft, p.nSym);  dau = 0;
for l = 1:p.nSym
    dau = dau + p.cpLen(l);
    Y(:, l) = fft(x(dau + (1:p.Nfft))) / sqrt(p.Nfft);
    dau = dau + p.Nfft;
end
end

function testPAPREVM(tc)                     % P7
rng(407);
[k1, bits, p1] = khungMau(4);                % H1: gPhat 0.707 (đặt dưới), không giảm PAPR
p1.gPhat = 1/sqrt(2);  k1 = chuanHoaPhat(k1 / 0.5, p1);
pH2 = p1;  pH2.gPhat = 0.85;  pH2.soLanPAPR = 2;
k2 = chuanHoaPhat(taoKhung(giamPAPR(chenDMRS(qamMod(bits, pH2), pH2), pH2), pH2), pH2);
evmH1 = evmQuaNhieu(p1, k1, bits, nhieuCoDinh());
evmH2 = evmQuaNhieu(pH2, k2, bits, nhieuCoDinh());
fprintf('P7: EVM H1 %.2f%%, H2 %.2f%%\n', 100*evmH1, 100*evmH2);
verifyLessThan(tc, evmH2, evmH1);            % tiêu chí đạt của H2 trong đề xuất
end

function testPAPRScript(tc)                  % P8
rng(408);
thuMuc = thuMucTam(tc);
chayPhat(thuMuc, struct('gPhat', 0.85, 'soLanPAPR', 2));
x = docHaiFile(thuMuc);
r = load(fullfile(thuMuc, 'mimo_ref.mat'));
verifyEqual(tc, [r.p.gPhat r.p.soLanPAPR], [0.85 2]);
khung = chuanHoaPhat(taoKhung(giamPAPR(chenDMRS(qamMod(r.bits, r.p), r.p), r.p), r.p), r.p);
verifyEqual(tc, x, taoDongPhat(khung, r.nLap, r.nLang), 'AbsTol', 1e-6);   % dựng lại được từ ref
% Không cắt đầu bản ghi như quaKenh: file chỉ có 3 khung, cắt tới 4000 mẫu thì chỉ còn 1 slot để giải.
rx = kenhTruyen(x * Hchuan().', struct('fs', r.p.fs, 'cfoHz', 3e3));
kq = giaiDong(rx, r.p, r.bits);
verifyGreaterThanOrEqual(tc, size(kq.nLoi, 2), 2);
verifyEqual(tc, kq.nLoi, zeros(size(kq.nLoi)));
end

% ---------- H3: bộ file 16QAM riêng ----------
function testHauTo(tc)                       % P9
thuMuc = thuMucTam(tc);
chayPhat(thuMuc);
ten = {'tx0.dat', 'tx1.dat', 'mimo_ref.mat'};
truoc = cellfun(@(t) docByte(fullfile(thuMuc, t)), ten, 'UniformOutput', false);
chayPhat(thuMuc, struct('modOrder', 16, 'hauTo', '_16qam'));
for i = 1:3
    verifyEqual(tc, docByte(fullfile(thuMuc, ten{i})), truoc{i}, ten{i});   % không đổi một byte
end
r16 = load(fullfile(thuMuc, 'mimo_ref_16qam.mat'));
verifyEqual(tc, r16.modOrder, 16);
verifyEqual(tc, numel(docFileIQ(fullfile(thuMuc, 'tx1_16qam.dat'))), 1000 + 3*8228);
verifyFalse(tc, isfield(load(fullfile(thuMuc, 'mimo_ref.mat')), 'ldpc'));
end

function testXoaLuaChon(tc)                  % P10
thuMuc = thuMucTam(tc);
chayHaiLan(thuMuc);
r = load(fullfile(thuMuc, 'mimo_ref.mat'));
verifyEqual(tc, r.modOrder, 4);
verifyTrue(tc, isfile(fullfile(thuMuc, 'tx0_16qam.dat')));
end

function chayHaiLan(thuMuc) %#ok<INUSD>
% Cùng một workspace: lần 1 có lựa chọn, lần 2 không. Lần 2 phải ra bộ mặc định.
nLap = 3;  nLang = 1000;  modOrder = 16;  hauTo = '_16qam'; %#ok<NASGU>
run(duongDan('ghi_tx_mimo.m'));
run(duongDan('ghi_tx_mimo.m'));
end

% ---------- H4: mã LDPC ----------
function testLDPCKhongNhieu(tc)              % P11
for M = [4 16]
    p = themDMRS(nrParams('modOrder', M), 2);
    [cw, ldpc] = maHoaLDPC(p, 0.5, 7);
    verifySize(tc, cw, [p.nData*2*log2(M), 1]);
    verifyTrue(tc, all(cw == 0 | cw == 1));
    verifyGreaterThan(tc, ldpc.tbs, 0.4 * numel(cw));       % tốc độ mã gần 0.5
    verifyLessThan(tc, ldpc.tbs, 0.55 * numel(cw));
    x = reshape(qamMod(cw, p), [], 2);
    [tbHat, loi] = giaiMaLDPC(x, p, ldpc);
    verifyFalse(tc, loi);
    verifyEqual(tc, tbHat, ldpc.tb);
end
end

function testLDPCSuaLoi(tc)                  % P12
rng(412);
p = themDMRS(nrParams('modOrder', 4, 'preambleMoiAnten', true, 'gPhat', 1/sqrt(2)), 2);
[cw, ldpc] = maHoaLDPC(p, 0.5, 8);
khung = chuanHoaPhat(taoKhung(chenDMRS(qamMod(cw, p), p), p), p);
sigma2 = (p.gPhat^2/2) * sum(abs(Hchuan()).^2, 'all')/2 / 10^(12/10);   % SNR 12 dB
kq = giaiDong(quaKenh(taoDongPhat(khung, 10, 5000), p, sigma2), p, cw);
berTho = sum(kq.nLoi, 'all') / (size(kq.nLoi, 2) * numel(cw));
fprintf('P12: BER thô %.2e trên %d slot\n', berTho, size(kq.nLoi, 2));
verifyGreaterThanOrEqual(tc, size(kq.nLoi, 2), 8);
verifyGreaterThan(tc, berTho, 1e-3);         % có lỗi thật để sửa
for s = 1:size(kq.xSlot, 3)
    [tbHat, loi] = giaiMaLDPC(kq.xSlot(:, :, s), p, ldpc);
    verifyFalse(tc, loi, sprintf('slot %d', s));
    verifyEqual(tc, tbHat, ldpc.tb, sprintf('slot %d', s));
end
end

function testLDPCScript(tc)                  % P13
rng(413);
thuMuc = thuMucTam(tc);
chayPhat(thuMuc, struct('maKenh', true));
r = load(fullfile(thuMuc, 'mimo_ref.mat'));
verifyTrue(tc, isfield(r, 'ldpc'));
x = docHaiFile(thuMuc);
rx = 0.02 * quaKenh(x, r.p, 0);
ghiFileIQ(fullfile(thuMuc, 'rx0.dat'), rx(:, 1));
ghiFileIQ(fullfile(thuMuc, 'rx1.dat'), rx(:, 2));
kq = verifyWarningFree(tc, @() chayThu(thuMuc));
verifyEqual(tc, kq.loiKhoi, false(1, size(kq.nLoi, 2)));
verifyEqual(tc, kq.nLoiTin, zeros(1, size(kq.nLoi, 2)));
end

function kq = chayThu(thuMuc)
thuMucHinh = thuMuc; %#ok<NASGU> không đè hình thật
kq = [];
run(duongDan('thu_mimo.m'));
close all
end

function testXSlot(tc)                       % P14
rng(414);
[khung, bits, p] = khungMau(4);
kq = giaiDong(quaKenh(taoDongPhat(khung, 6, 5000), p, 0), p, bits);
verifySize(tc, kq.xSlot, [p.nData, 2, size(kq.nLoi, 2)]);
verifyEqual(tc, kq.xSlot(:, :, end), kq.x);
end
