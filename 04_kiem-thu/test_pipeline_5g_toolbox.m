function tests = test_pipeline_5g_toolbox
% test_pipeline_5g_toolbox - Unit test cho chuỗi SISO/MIMO 5G NR (5G Toolbox, đóng góp bởi Thành).
% Chạy: runtests('04_kiem-thu')
    tests = functiontests(localfunctions);
end

function testNrParamsDefaults(testCase)
    testCase.assumeTrue(~isempty(ver('5g')), 'Cần 5G Toolbox để chạy test đối chiếu 5G Toolbox.');
    p = nrParams5G();
    verifyEqual(testCase, p.NSizeGrid, 24);
    verifyEqual(testCase, p.NscUsed, 288);
    verifyEqual(testCase, p.Nfft, 512);
    verifyEqual(testCase, p.fs, 7.68e6);
    verifyEqual(testCase, p.fs_usrp, 6.25e6);
end

function testSisoNoiselessLoopback(testCase)
    testCase.assumeTrue(~isempty(ver('5g')), 'Cần 5G Toolbox để chạy test đối chiếu 5G Toolbox.');
    p = nrParams5G('NumLayers', 1, 'Modulation', 'QPSK');
    [txWaveform, txInfo] = generateNrTx(p);
    res = decodeNrRx(txWaveform, p, txInfo, 'MMSE');
    verifyEqual(testCase, res.ber, 0);
end

function testMimoNoiselessLoopback(testCase)
    testCase.assumeTrue(~isempty(ver('5g')), 'Cần 5G Toolbox để chạy test đối chiếu 5G Toolbox.');
    p = nrParams5G('NumLayers', 2, 'Modulation', 'QPSK');
    [txWaveform, txInfo] = generateNrTx(p);
    res = decodeNrRx(txWaveform, p, txInfo, 'MMSE');
    verifyEqual(testCase, res.ber, 0);
end

function testSyncAndCfoRecovery(testCase)
    testCase.assumeTrue(~isempty(ver('5g')), 'Cần 5G Toolbox để chạy test đối chiếu 5G Toolbox.');
    p = nrParams5G('NumLayers', 1, 'Modulation', 'QPSK');
    [txWaveform, txInfo] = generateNrTx(p);

    % Thêm độ trễ mẫu + CFO giả 1500 Hz
    txPadded = [zeros(200, 1); txWaveform; zeros(200, 1)];
    t = (0:length(txPadded)-1).' / p.fs;
    rxWithCfo = txPadded .* exp(1i * 2 * pi * 1500 * t);

    [rxSlotComp, ~] = syncAndCfo(rxWithCfo, p, txInfo);
    res = decodeNrRx(rxSlotComp, p, txInfo, 'MMSE');
    verifyEqual(testCase, res.ber, 0);
end

function testComplex64RoundTrip(testCase)
    tmpFile = [tempname '.dat'];
    cleanup = onCleanup(@() delete(tmpFile)); %#ok<NASGU>
    x = complex(single(randn(128, 1)), single(randn(128, 1)));
    write_complex64(tmpFile, x);
    y = read_complex64(tmpFile);
    verifyLessThan(testCase, max(abs(double(x) - double(y))), 1e-6);
end
