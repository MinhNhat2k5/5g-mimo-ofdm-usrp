function tests = test_ofdm
% Test điều chế/giải điều chế OFDM (testplan O1-O5).
tests = functiontests(localfunctions);
end

function grid = luoiNgauNhien(p)
grid = complex(randn(p.nSC,p.nSym), randn(p.nSC,p.nSym)) / sqrt(2);
end

function testKhuHoi(tc)             % O1
p = nrParams();
grid = luoiNgauNhien(p);
verifyEqual(tc, ofdmDemod(ofdmMod(grid, p), p), grid, 'AbsTol', 1e-10);
end

function testDoDai(tc)              % O2
p = nrParams();
verifyEqual(tc, numel(ofdmMod(luoiNgauNhien(p), p)), 7680);
end

function testCP(tc)                 % O3
p = nrParams();
x = ofdmMod(luoiNgauNhien(p), p);
dau = 0;
for l = 1:p.nSym
    cp  = p.cpLen(l);
    seg = x(dau+1 : dau+cp+p.Nfft);
    verifyEqual(tc, seg(1:cp), seg(end-cp+1:end), 'AbsTol', 1e-12);
    dau = dau + cp + p.Nfft;
end
end

function testCongSuat(tc)           % O4
p = nrParams();
grid = luoiNgauNhien(p);
x = ofdmMod(grid, p);
% Bỏ CP, so năng lượng từng symbol trong miền thời gian và miền tần số.
dau = 0;
for l = 1:p.nSym
    dau = dau + p.cpLen(l);
    sym = x(dau+1 : dau+p.Nfft);
    verifyEqual(tc, sum(abs(sym).^2), sum(abs(grid(:,l)).^2), 'RelTol', 1e-10);
    dau = dau + p.Nfft;
end
end

function testViTriPho(tc)           % O5
p = nrParams();
x = ofdmMod(luoiNgauNhien(p), p);
sym = x(p.cpLen(1)+1 : p.cpLen(1)+p.Nfft);     % symbol đầu, bỏ CP
X = fft(sym);
tat = true(p.Nfft,1);
tat(p.scIdx) = false;                          % các ô không chở dữ liệu
verifyLessThan(tc, max(abs(X(tat))), 1e-9);
end
