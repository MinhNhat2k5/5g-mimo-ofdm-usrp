function tests = test_nrParams
% Test tham số 5G NR, numerology mu = 0 (testplan P1-P5).
tests = functiontests(localfunctions);
end

function testNumerology(tc)          % P1
p = nrParams();
verifyEqual(tc, p.scs, 15e3);
verifyEqual(tc, p.Nfft, 512);
verifyEqual(tc, p.fs, 7.68e6);
end

function testSoSongMangCon(tc)      % P2
p = nrParams();
verifyEqual(tc, p.nSC, 288);
verifyLessThan(tc, p.nSC, p.Nfft);
end

function testCP(tc)                 % P3
p = nrParams();
verifyEqual(tc, numel(p.cpLen), 14);
verifyEqual(tc, p.cpLen([1 8]), [40 40]);
verifyEqual(tc, p.cpLen([2:7 9:14]), 36*ones(1,12));
end

function testDoDaiSlot(tc)          % P4
p = nrParams();
nMau = p.nSym*p.Nfft + sum(p.cpLen);
verifyEqual(tc, nMau, 7680);
verifyEqual(tc, nMau/p.fs, 1e-3, 'AbsTol', 1e-12);
end

function testChiSoSongMangCon(tc)   % P5
p = nrParams();
verifyEqual(tc, numel(unique(p.scIdx)), p.nSC);
verifyFalse(tc, any(p.scIdx == 1));          % ô 1 trong MATLAB là tần số DC
verifyTrue(tc, all(p.scIdx >= 1 & p.scIdx <= p.Nfft));
end
