function tests = test_file_iq
% Test bước 4a - phát/thu qua file IQ cho GNU Radio + N210 (testplan_buoc4a B1-B5).
tests = functiontests(localfunctions);
end

function [khung, bits, p] = khungMau()
p = themDMRS(nrParams('modOrder', 4), 1);
s = rng;  rng(1);  bits = randi([0 1], p.nData*2, 1);  rng(s);
khung = chuanHoaPhat(taoKhung(chenDMRS(qamMod(bits, p), p), p), p);
end

function testGhiDoc(tc)              % B1
x = complex(randn(5000, 1), randn(5000, 1));
ten = [tempname '.dat'];  xoa = onCleanup(@() delete(ten));
ghiFileIQ(ten, x);
d = dir(ten);
verifyEqual(tc, d.bytes, 8*5000);
verifyEqual(tc, docFileIQ(ten), x, 'AbsTol', 1e-6 * max(abs(x)));
end

function testDongPhat(tc)            % B2
[khung, ~, ~] = khungMau();
[x, nCat] = taoDongPhat(khung, 5, 1000);
verifySize(tc, x, [1000 + 5*8228, 1]);
verifyEqual(tc, x(1:1000), zeros(1000, 1));
kCat = complex(min(max(real(khung), -1), 1), min(max(imag(khung), -1), 1));   % khung sau cắt DAC
verifyEqual(tc, reshape(x(1001:end), 8228, 5), repmat(kCat, 1, 5));
verifyLessThanOrEqual(tc, max(abs([real(x); imag(x)])), 1);
verifyLessThan(tc, nCat / (2*numel(x)), 1e-3);       % cắt hiếm như 2e
end

function kq = quaBoGia(snr)
% Dòng phát -> "bo" giả: gain nhỏ + pha tuỳ ý, CFO 3 kHz, bắt đầu ghi ở chỗ ngẫu nhiên trong vùng lặng.
[khung, bits, p] = khungMau();
x = taoDongPhat(khung, 10, 5000);
x = 0.02 * exp(1j*2.1) * x;
k = struct('fs', p.fs, 'cfoHz', 3e3);
if ~isinf(snr), k.snrdB = snr - 20*log10(0.02); end   % nhiễu so với tín hiệu ĐÃ suy hao 0.02
rx = kenhTruyen(x(randi([1 4000]) : end), k);
kq = giaiDong(rx, p, bits);
end

function testQuaBoGia(tc)            % B3
rng(41);
kq = quaBoGia(Inf);
verifyGreaterThanOrEqual(tc, numel(kq.nLoi), 8);
verifyEqual(tc, kq.nLoi, zeros(size(kq.nLoi)));
verifyLessThan(tc, max(kq.evm), 0.01);
end

function testCoNhieu(tc)             % B4
rng(42);
kq = quaBoGia(25);
verifyLessThan(tc, sum(kq.nLoi) / (numel(kq.nLoi) * 3744*2), 1e-3);
end

function testDoanLangDau(tc)         % B6
rng(43);
[khung, bits, p] = khungMau();
x = 0.02 * taoDongPhat(khung, 10, 80000);            % 80 000 mẫu lặng đầu, chỉ còn nhiễu
rx = kenhTruyen(x, struct('snrdB', 25 - 20*log10(0.02)));
kq = giaiDong(rx, p, bits);
verifyGreaterThanOrEqual(tc, numel(kq.nLoi), 8);
verifyLessThan(tc, max(kq.nLoi) / numel(bits), 1e-2);
end

function testBaoHoa(tc)              % B5
x = 0.1 * complex(randn(10000, 1), randn(10000, 1));
verifyEqual(tc, tiLeBaoHoa(x), 0);
x(1:200) = 1 - 1j;                   % 2% mẫu chạm biên
verifyEqual(tc, tiLeBaoHoa(x), 0.02, 'AbsTol', 1e-3);
end
