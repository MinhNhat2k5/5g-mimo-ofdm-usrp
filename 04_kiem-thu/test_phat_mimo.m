function tests = test_phat_mimo
% Test bước 4b - máy phát 2 luồng cho hai bo N210 (testplan_buoc4b T1-T12).
tests = functiontests(localfunctions);
end

% ---------- Hàm phụ ----------
function [khung, grid, bits, p] = khungMau(modOrder, haiPreamble)
% Một khung 2 anten, dữ liệu ngẫu nhiên, CHƯA co biên độ.
p = themDMRS(nrParams('modOrder', modOrder, 'preambleMoiAnten', haiPreamble), 2);
bits = randi([0 1], p.nData*2*log2(modOrder), 1);
grid = chenDMRS(qamMod(bits, p), p);
khung = taoKhung(grid, p);
end

function y = cat1(x)
% Cắt I, Q riêng ở ±1 (định nghĩa độc lập với code cần kiểm).
y = complex(min(max(real(x), -1), 1), min(max(imag(x), -1), 1));
end

function chayScript(thuMuc) %#ok<INUSD> script đọc biến thuMuc, không đè file thật
goc = fileparts(fileparts(mfilename('fullpath')));
nLap = 3;  nLang = 1000; %#ok<NASGU> script đọc, để file nhỏ và chạy nhanh
run(fullfile(goc, '07_lo-trinh-5-buoc', 'buoc-4_usrp-cap', 'ghi_tx_mimo.m'));
end

function [x, ref, thuMuc] = fileMau(tc)
% Chạy script vào thư mục tạm (tự xoá khi test xong), đọc lại ba file.
f = tc.applyFixture(matlab.unittest.fixtures.TemporaryFolderFixture);
thuMuc = f.Folder;
chayScript(thuMuc);
x = [docFileIQ(fullfile(thuMuc, 'tx0.dat')), docFileIQ(fullfile(thuMuc, 'tx1.dat'))];
ref = load(fullfile(thuMuc, 'mimo_ref.mat'));
end

% ---------- Khung ----------
function testPreambleHaiAnten(tc)            % T1
rng(51);
[khung, grid, ~, p] = khungMau(4, true);
pre = taoPreamble(p);
verifySize(tc, khung, [8228 2]);
for i = 1:2
    verifyEqual(tc, khung(1:548, i), pre/sqrt(2), 'AbsTol', 1e-12);
    verifyEqual(tc, khung(549:end, i), ofdmMod(grid(:,:,i), p)/sqrt(2), 'AbsTol', 1e-12);
end
end

function testCongSuatPreamble(tc)            % T2
rng(52);
[khung, ~, ~, p] = khungMau(4, true);
verifyEqual(tc, sum(mean(abs(khung(1:548, :)).^2)), mean(abs(taoPreamble(p)).^2), 'AbsTol', 1e-12);
end

function testMacDinhKhongDoi(tc)             % T3
rng(53);
p = themDMRS(nrParams(), 2);                 % không đặt preambleMoiAnten
g = chenDMRS(qamMod(randi([0 1], p.nData*4, 1), p), p);
khung = taoKhung(g, p);
verifyEqual(tc, khung(1:548, :), [taoPreamble(p), zeros(548, 1)]);
p = themDMRS(nrParams(), 1);
g = chenDMRS(qamMod(randi([0 1], p.nData*2, 1), p), p);
pCo = p;  pCo.preambleMoiAnten = true;
verifyEqual(tc, taoKhung(g, pCo), taoKhung(g, p));
end

% ---------- Dòng phát ----------
function testDongPhatHaiCot(tc)              % T4
khung = [complex((1:50).'/40, 0.1), complex(-0.2, (1:50).'/30)];   % hai cột khác nhau, có mẫu > 1
x = taoDongPhat(khung, 4, 30);
verifySize(tc, x, [30 + 4*50, 2]);
verifyEqual(tc, x(1:30, :), zeros(30, 2));
for i = 1:2
    verifyEqual(tc, reshape(x(31:end, i), 50, 4), repmat(cat1(khung(:, i)), 1, 4));
end
end

function testDemMauBiCat(tc)                 % T5
khung = complex(zeros(50, 2), zeros(50, 2));
khung(3, 1) = 1.5;                           % cột 1: 1 giá trị vượt
khung(7, 2) = complex(-2, 1.1);              % cột 2: 2 giá trị vượt (I và Q)
[x, nCat] = taoDongPhat(khung, 4, 10);
verifyEqual(tc, nCat, 3*4);
verifyLessThanOrEqual(tc, max(abs([real(x(:)); imag(x(:))])), 1);
end

function testTiLeCat(tc)                     % T6
rng(56);
for M = [4 16]
    nVuot = 0;
    for s = 1:200
        [khung, ~, ~, p] = khungMau(M, true);
        [~, n] = taoDongPhat(chuanHoaPhat(khung, p), 1, 0);
        nVuot = nVuot + n;
    end
    verifyLessThan(tc, nVuot / (200 * 2*numel(khung)), 1e-3, sprintf('M = %d', M));
end
end

% ---------- File ----------
function testBaFile(tc)                      % T7
[x, ~, thuMuc] = fileMau(tc);
for ten = {'tx0.dat', 'tx1.dat'}
    d = dir(fullfile(thuMuc, ten{1}));
    verifyEqual(tc, d.bytes, 8*(1000 + 3*8228), ten{1});
end
verifyLessThanOrEqual(tc, max(abs([real(x(:)); imag(x(:))])), 1);
end

function testThamChieu(tc)                   % T8
[x, r] = fileMau(tc);
khung = chuanHoaPhat(taoKhung(chenDMRS(qamMod(r.bits, r.p), r.p), r.p), r.p);
xLai = taoDongPhat(khung, r.nLap, r.nLang);
verifyTrue(tc, r.p.preambleMoiAnten);        % Nhật chốt: preamble ở cả hai anten
verifyEqual(tc, r.p.modOrder, r.modOrder);
verifyEqual(tc, x, xLai, 'AbsTol', 1e-6);
end

function testDungLuong(tc)                   % T9
[x, r] = fileMau(tc);
grid = chenDMRS(qamMod(r.bits, r.p), r.p);
verifyGreaterThan(tc, norm(grid(:,:,1) - grid(:,:,2), 'fro'), 1);
p = r.p;  p.luiFFT = 0;                      % khứ hồi không ước lượng kênh: không lùi cửa sổ FFT
for i = 1:2
    slot = x(1000 + 548 + (1:7680), i);
    Y = ofdmDemod(slot, p) * sqrt(2) / p.gPhat;
    evm = norm(Y - grid(:,:,i), 'fro') / norm(grid(:,:,i), 'fro');
    verifyLessThan(tc, evm, 0.01, sprintf('tx%d.dat', i-1));
end
end

% ---------- Máy thu hiện có hiểu được khung mới ----------
function testDongBoKenhNgauNhien(tc)         % T10
rng(60);
[khung, ~, ~, p] = khungMau(4, true);
dung = 0;
for s = 1:100
    H = complex(randn(2), randn(2)) / sqrt(2);
    tre = randi([0 2000]);
    rx = kenhTruyen(khung * H.', struct('fs', p.fs, 'treMau', tre, 'cfoHz', 3e3));
    dung = dung + (dongBoCFO(rx, p) == tre + 549);
end
verifyEqual(tc, dung, 100);
end

function testPreambleTrietTieu(tc)           % T11
rng(61);
[khung, ~, ~, p] = khungMau(4, true);
H = [1 -1; 1 1];                             % anten thu 1 nhận preamble - preamble = 0
rx = kenhTruyen(khung * H.', struct('fs', p.fs, 'treMau', 500, 'cfoHz', 3e3));
verifyEqual(tc, rx(501:500+548, 1), complex(zeros(548, 1)), 'AbsTol', 1e-12);   % đúng là mất hẳn
verifyEqual(tc, dongBoCFO(rx, p), 500 + 549);
end

function testGiaiTuFile(tc)                  % T12
[x, r] = fileMau(tc);
p = r.p;
H = [1 0.5; 0.4 1];
khung = x(1001 : 1000+8228, :);
rx = kenhTruyen(khung * H.', struct('fs', p.fs, 'treMau', 777, 'cfoHz', 3e3));
[viTri, fHat] = dongBoCFO(rx, p);
Y = ofdmDemod(catKhung(buCFO(rx, fHat, p.fs), viTri, p), p);
s = buPhaCPE(canBang(Y, uocLuongKenh(Y, p), p, 'ZF'), p);
loi = reshape(qamDemod(s, p) ~= r.bits, [], 2);      % cột i = lớp i
verifyEqual(tc, sum(loi), [0 0]);
end
