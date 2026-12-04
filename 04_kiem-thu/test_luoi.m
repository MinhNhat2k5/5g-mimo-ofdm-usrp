function tests = test_luoi
% Test xếp/lấy lưới tài nguyên (testplan L1-L2).
tests = functiontests(localfunctions);
end

function testKhuHoi(tc)             % L1
p = nrParams();
sym = complex(randn(p.nSC*p.nSym,1), randn(p.nSC*p.nSym,1));
grid = taoLuoi(sym, p);
verifySize(tc, grid, [p.nSC p.nSym]);
verifyEqual(tc, layLuoi(grid, p), sym);
end

function testSaiSoKyHieu(tc)        % L2
p = nrParams();
verifyError(tc, @() taoLuoi(ones(10,1), p), 'taoLuoi:soKyHieu');
end
