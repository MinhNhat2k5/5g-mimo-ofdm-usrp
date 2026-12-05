function tests = test_dmrs
% Test DMRS đúng chuẩn NR, bước 2b (testplan_buoc2b D1-D4).
tests = functiontests(localfunctions);
end

function testViTriDMRS(tc)           % D1
p = themDMRS(nrParams(), 1);
[k, l] = ind2sub([p.nSC p.nSym], double(p.idxDMRS));
verifyEqual(tc, numel(p.idxDMRS), 144);
verifyEqual(tc, unique(l), 3);                       % chỉ symbol 3
verifyEqual(tc, sort(k), (1:2:287).');               % sóng mang con lẻ khi đếm từ 1 = chẵn khi đếm từ 0
end

function testViTriDuLieu(tc)         % D2
p = themDMRS(nrParams(), 1);
verifyEqual(tc, numel(p.idxData), 3744);
verifyEmpty(tc, intersect(p.idxData, p.idxDMRS));
[~, l] = ind2sub([p.nSC p.nSym], double(p.idxData));
verifyFalse(tc, any(l == 3));
verifyEqual(tc, p.nData, 3744);
end

function testBienDoDMRS(tc)          % D3
p = themDMRS(nrParams(), 1);
verifyEqual(tc, abs(p.symDMRS), ones(144,1), 'AbsTol', 1e-12);
end

function testChenLay(tc)             % D4
p = themDMRS(nrParams(), 1);
x = complex(randn(p.nData,1), randn(p.nData,1));
g = chenDMRS(x, p);
verifySize(tc, g, [p.nSC p.nSym]);
verifyEqual(tc, g(p.idxDMRS), p.symDMRS);
verifyEqual(tc, layDuLieu(g, p), x);
end
