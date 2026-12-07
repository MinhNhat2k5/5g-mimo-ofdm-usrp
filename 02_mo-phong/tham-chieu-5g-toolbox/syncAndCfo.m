function [rxSlotComp, syncInfo] = syncAndCfo(rxWaveform, p, txInfo)
% syncAndCfo - Đồng bộ khung (tương quan DMRS) và ước lượng/bù CFO (dùng CP).
%   Hỗ trợ cả SISO (1 nhánh thu) và MIMO (nhiều nhánh thu).

    refGrid = nrResourceGrid(p.carrier, p.numLayers);
    refGrid(txInfo.dmrsInd) = txInfo.dmrsSym;
    refWave = nrOFDMModulate(p.carrier, refGrid);
    slotLen = size(refWave, 1);

    % Cộng biên độ tương quan chéo trên các nhánh thu với chuỗi DMRS port 0
    numRx = size(rxWaveform, 2);
    [c0, lags] = xcorr(rxWaveform(:, 1), refWave(:, 1));
    corrMag = abs(c0);
    for ant = 2:numRx
        [cAnt, ~] = xcorr(rxWaveform(:, ant), refWave(:, 1));
        corrMag = corrMag + abs(cAnt);
    end

    [~, peakIdx] = max(corrMag);
    startIdx = lags(peakIdx) + 1;

    if startIdx < 1 || (startIdx + slotLen - 1) > size(rxWaveform, 1)
        error('syncAndCfo:IncompleteFrame', ...
            'Không tìm thấy khung tín hiệu trọn vẹn (startIdx=%d, len=%d).', ...
            startIdx, size(rxWaveform, 1));
    end

    rxSlot = rxWaveform(startIdx : startIdx + slotLen - 1, :);

    % Ước lượng và bù CFO phân số dựa trên Cyclic Prefix của symbol thứ 2
    Nfft = p.ofdmInfo.Nfft;
    cpLen = p.cpLen;
    symStart = p.ofdmInfo.SymbolLengths(1) + 1;

    cpPart = rxSlot(symStart : symStart + cpLen - 1, :);
    tailPart = rxSlot(symStart + Nfft : symStart + Nfft + cpLen - 1, :);
    corrCP = sum(conj(cpPart) .* tailPart, 'all');
    cfoOffset = (angle(corrCP) / (2 * pi)) * p.scs;

    t = (0 : slotLen - 1).' / p.fs;
    rxSlotComp = rxSlot .* exp(-1i * 2 * pi * cfoOffset * t);

    syncInfo.startIdx = startIdx;
    syncInfo.cfoOffset = cfoOffset;
    syncInfo.corrMag = corrMag;
    syncInfo.lags = lags;
    syncInfo.peakIdx = peakIdx;
end
