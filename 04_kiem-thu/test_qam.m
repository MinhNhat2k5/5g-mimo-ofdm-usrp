function tests = test_qam
% Test điều chế/giải điều chế QAM (testplan Q1-Q3).
tests = functiontests(localfunctions);
end

function testKhuHoi(tc)             % Q1
for M = [4 16]
    p = nrParams('modOrder', M);
    bits = randi([0 1], 1200*log2(M), 1);
    verifyEqual(tc, qamDemod(qamMod(bits, p), p), bits);
end
end

function testCongSuat(tc)           % Q2
for M = [4 16]
    p = nrParams('modOrder', M);
    bits = randi([0 1], 20000*log2(M), 1);
    s = qamMod(bits, p);
    verifyEqual(tc, mean(abs(s).^2), 1, 'RelTol', 0.05);
end
end

function testSoDiem(tc)             % Q3
for M = [4 16]
    p = nrParams('modOrder', M);
    bits = randi([0 1], 5000*log2(M), 1);
    s = qamMod(bits, p);
    verifyEqual(tc, numel(unique(round(s, 8))), M);
end
end
