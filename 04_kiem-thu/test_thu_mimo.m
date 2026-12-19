function tests = test_thu_mimo
% Test bước 4c - máy thu 2 luồng cho hai bo N210 (testplan_buoc4c R1-R15).
tests = functiontests(localfunctions);
end

% ---------- Hàm phụ ----------
function [khung, bits, p] = khungMau(modOrder)
p = themDMRS(nrParams('modOrder', modOrder, 'preambleMoiAnten', true), 2);
bits = randi([0 1], p.nData*2*log2(modOrder), 1);
khung = chuanHoaPhat(taoKhung(chenDMRS(qamMod(bits, p), p), p), p);
end

function rx = quaBoGia(x, H, p, snr)
% x [nMau x 2] -> hai "bo" giả: kênh H, gain nhỏ + pha, CFO 3 kHz, bắt đầu ghi ở chỗ ngẫu nhiên.
k = struct('fs', p.fs, 'cfoHz', 3e3);
if ~isinf(snr), k.snrdB = snr - 20*log10(0.02); end   % SNR so với tín hiệu ĐÃ suy hao 0.02
rx = kenhTruyen(0.02 * exp(1j*2.1) * x(randi([1 4000]):end, :) * H.', k);
end

function [kq, p] = giaiMau(H, modOrder)
[khung, bits, p] = khungMau(modOrder);
kq = giaiDong(quaBoGia(taoDongPhat(khung, 10, 5000), H, p, Inf), p, bits);
end

function kiemSach(tc, kq)
verifyGreaterThanOrEqual(tc, size(kq.nLoi, 2), 8);
verifyEqual(tc, kq.nLoi, zeros(2, size(kq.nLoi, 2)));
end

function H = Hchuan()
H = [1 0.5; 0.4 1];
end

% ---------- Cắt khung ----------
function testCatChung(tc)                    % R1
rng(71);
[khung, ~, p] = khungMau(4);
dong = repmat(khung, 3, 1) * Hchuan().';
[slot, conLai] = layKhungTuDong(dong(1235:end, :), p);
verifyEqual(tc, slot, khung(549:end, :) * Hchuan().', 'AbsTol', 1e-9);
verifyEqual(tc, size(conLai, 2), 2);
end

function testChuaDuMau(tc)                   % R2
p = themDMRS(nrParams('preambleMoiAnten', true), 2);
buf = complex(randn(10000, 2), randn(10000, 2));     % 10000 < 2*8228 < 20000 phần tử
[slot, conLai] = layKhungTuDong(buf, p);
verifyEmpty(tc, slot);
verifyEqual(tc, conLai, buf);
end

% ---------- Giải dòng ----------
function testQPSK(tc)                        % R3
rng(73);  kq = giaiMau(Hchuan(), 4);
kiemSach(tc, kq);
verifySize(tc, kq.evm, size(kq.nLoi));
verifyLessThan(tc, max(kq.evm(:)), 0.01);
verifySize(tc, kq.x, [3744 2]);
end

function test16QAM(tc)                       % R4
rng(74);  kiemSach(tc, giaiMau(Hchuan(), 16));
end

function testKhongNhamLop(tc)                % R5
rng(75);
[khung, bits, p] = khungMau(4);
nBitLop = numel(bits)/2;
bits(nBitLop+1:end) = 1 - bits(nBitLop+1:end);       % tham chiếu của riêng lớp 2 bị đảo
kq = giaiDong(quaBoGia(taoDongPhat(khung, 10, 5000), Hchuan(), p, Inf), p, bits);
N = size(kq.nLoi, 2);
verifyEqual(tc, kq.nLoi, [zeros(1, N); nBitLop*ones(1, N)]);
end

function testCondVaH(tc)                     % R6
rng(76);  kq = giaiMau(Hchuan(), 4);
verifyEqual(tc, kq.condH, cond(Hchuan())*ones(1, size(kq.nLoi, 2)), 'RelTol', 0.01);
verifyEqual(tc, kq.H / kq.H(1,1), Hchuan(), 'RelTol', 0.01);
end

function testKenhXau(tc)                     % R7
rng(77);  H = [1 0.95; 0.95 1];  kq = giaiMau(H, 4);
kiemSach(tc, kq);
verifyEqual(tc, median(kq.condH), cond(H), 'RelTol', 0.05);
end

function testMucThuLech(tc)                  % R8
rng(78);  kiemSach(tc, giaiMau(diag([1 0.1]) * Hchuan(), 4));
end

function testPreambleTrietTieu(tc)           % R9
rng(79);  kiemSach(tc, giaiMau([1 -1; 1 1], 4));
end

function testDoanLangDau(tc)                 % R10
rng(80);
[khung, bits, p] = khungMau(4);
x = 0.02 * taoDongPhat(khung, 10, 80000) * Hchuan().';
kq = giaiDong(kenhTruyen(x, struct('snrdB', 30 - 20*log10(0.02))), p, bits);
verifyGreaterThanOrEqual(tc, size(kq.nLoi, 2), 8);
verifyLessThan(tc, max(sum(kq.nLoi, 1)) / numel(bits), 1e-2);
end

function testLechHaiBo(tc)                   % R11
rng(81);
[khung, bits, p] = khungMau(4);
rx = quaBoGia(taoDongPhat(khung, 10, 5000), Hchuan(), p, Inf);
rx = [rx(4:end, 1), rx(1:end-3, 2)];                 % anten thu 2 trễ hơn 3 mẫu
kiemSach(tc, giaiDong(rx, p, bits));
end

function testSISO(tc)                        % R12
rng(82);
p = themDMRS(nrParams(), 1);
bits = randi([0 1], p.nData*2, 1);
khung = chuanHoaPhat(taoKhung(chenDMRS(qamMod(bits, p), p), p), p);
kq = giaiDong(0.02 * taoDongPhat(khung, 10, 5000), p, bits);
N = numel(kq.nLoi);
verifyGreaterThanOrEqual(tc, N, 8);
verifyEqual(tc, kq.nLoi, zeros(1, N));
verifySize(tc, kq.evm, [1 N]);
verifySize(tc, kq.x, [3744 1]);
verifyEqual(tc, kq.condH, ones(1, N), 'AbsTol', 1e-12);
end

% ---------- Script ----------
function thuMuc = taoFileThu(tc, H, gain, boCuoi)
% Phát bằng ghi_tx_mimo.m vào thư mục tạm rồi tạo rx0.dat, rx1.dat qua bo giả.
f = tc.applyFixture(matlab.unittest.fixtures.TemporaryFolderFixture);
thuMuc = f.Folder;
chayPhat(thuMuc);
x = [docFileIQ(fullfile(thuMuc, 'tx0.dat')), docFileIQ(fullfile(thuMuc, 'tx1.dat'))];
rx = quaBoGia(x, H, nrParams(), Inf) * gain;
rx = complex(min(max(real(rx), -1), 1), min(max(imag(rx), -1), 1));   % ADC cắt ở ±1
ghiFileIQ(fullfile(thuMuc, 'rx0.dat'), rx(:, 1));
ghiFileIQ(fullfile(thuMuc, 'rx1.dat'), rx(1:end-boCuoi, 2));
end

function chayPhat(thuMuc) %#ok<INUSD> script đọc biến
nLap = 10;  nLang = 5000; %#ok<NASGU>
run(duongDan('ghi_tx_mimo.m'));
end

function kq = chayThu(thuMuc)
thuMucHinh = thuMuc; %#ok<NASGU> không đè hình thật trong 06_ket-qua
kq = [];
run(duongDan('thu_mimo.m'));
close all
end

function ten = duongDan(script)
goc = fileparts(fileparts(mfilename('fullpath')));
ten = fullfile(goc, '07_lo-trinh-5-buoc', 'buoc-4_usrp-cap', script);
end

function testScript(tc)                      % R13
rng(83);
goc = fileparts(fileparts(mfilename('fullpath')));
truoc = dir(fullfile(goc, '05_du-lieu', 'iq-tho'));
thuMuc = taoFileThu(tc, Hchuan(), 1, 0);
kq = verifyWarningFree(tc, @() chayThu(thuMuc));
kiemSach(tc, kq);
verifyTrue(tc, isfile(fullfile(thuMuc, 'buoc4_chom-sao-mimo.png')));
verifyEqual(tc, dir(fullfile(goc, '05_du-lieu', 'iq-tho')), truoc);
end

function testHaiFileLechDoDai(tc)            % R14
rng(84);
thuMuc = taoFileThu(tc, Hchuan(), 1, 5000);
kq = verifyWarning(tc, @() chayThu(thuMuc), 'thu_mimo:doDai');
verifyGreaterThanOrEqual(tc, size(kq.nLoi, 2), 7);   % mất tối đa một khung cuối
verifyEqual(tc, kq.nLoi, zeros(2, size(kq.nLoi, 2)));
end

function testCanhBao(tc)                     % R15
rng(85);
thuMuc = taoFileThu(tc, [1 0.95; 0.95 1], 1, 0);
verifyWarning(tc, @() chayThu(thuMuc), 'thu_mimo:condH');
thuMuc = taoFileThu(tc, Hchuan(), 200, 0);           % gain thu quá cao
verifyWarning(tc, @() chayThu(thuMuc), 'thu_mimo:baoHoa');
end
