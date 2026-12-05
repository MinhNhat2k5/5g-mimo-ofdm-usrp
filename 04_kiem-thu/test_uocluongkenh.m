function tests = test_uocluongkenh
% Test ước lượng kênh LS và cân bằng ZF, bước 2b (testplan_buoc2b H1, H2, C1).
tests = functiontests(localfunctions);
end

function [g, p] = luoiMau()
p = themDMRS(nrParams(), 1);
x = qamMod(randi([0 1], p.nData*2, 1), p);
g = chenDMRS(x, p);
end

function testKenhPhang(tc)           % H1
[g, p] = luoiMau();
h = 0.6 - 0.8j;
H = uocLuongKenh(h * g, p);
verifyEqual(tc, H, h * ones(p.nSC, p.nSym), 'AbsTol', 1e-10);
end

function testKenhTuyenTinh(tc)       % H2
[g, p] = luoiMau();
hk = linspace(0.5+0.2j, 1.2-0.7j, p.nSC).';          % tuyến tính theo tần số
H = uocLuongKenh(hk .* g, p);
verifyEqual(tc, H, repmat(hk, 1, p.nSym), 'AbsTol', 1e-10);
end

function testCanBangZF(tc)           % C1
p = themDMRS(nrParams(), 1);
x = qamMod(randi([0 1], p.nData*2, 1), p);
H = complex(randn(p.nSC,1), randn(p.nSC,1)) * ones(1, p.nSym);
xHat = canBang(H .* chenDMRS(x, p), H, p, 'ZF');
verifyEqual(tc, xHat, x, 'AbsTol', 1e-10);
end
