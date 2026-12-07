function [txWaveform, txInfo] = generateNrTx(p, bits)
% generateNrTx - Tạo tín hiệu phát 5G NR OFDM (hỗ trợ SISO và MIMO 2x2).
%   [txWaveform, txInfo] = generateNrTx(p)
%   [txWaveform, txInfo] = generateNrTx(p, bits)

    txGrid = nrResourceGrid(p.carrier, p.numLayers);

    % 1. Chèn DMRS trước
    dmrsSym = nrPDSCHDMRS(p.carrier, p.pdsch);
    dmrsInd = nrPDSCHDMRSIndices(p.carrier, p.pdsch);
    txGrid(dmrsInd) = dmrsSym;

    % 2. Chèn dữ liệu PDSCH
    pdschInd = nrPDSCHIndices(p.carrier, p.pdsch);
    bitCapacity = numel(pdschInd) * p.bitsPerSymbol;
    if nargin < 2 || isempty(bits)
        cw = randi([0 1], bitCapacity, 1);
    else
        assert(length(bits) == bitCapacity, ...
            'generateNrTx:BitLengthMismatch', ...
            'Số bit (%d) không khớp dung lượng PDSCH (%d).', length(bits), bitCapacity);
        cw = bits(:);
    end

    pdschSym = nrPDSCH(p.carrier, p.pdsch, cw);
    txGrid(pdschInd) = pdschSym;

    % 3. Điều chế OFDM
    [txWaveform, ofdmInfo] = nrOFDMModulate(p.carrier, txGrid);

    txInfo.cw = cw;
    txInfo.pdschSym = pdschSym;
    txInfo.pdschInd = pdschInd;
    txInfo.dmrsSym = dmrsSym;
    txInfo.dmrsInd = dmrsInd;
    txInfo.txGrid = txGrid;
    txInfo.ofdmInfo = ofdmInfo;
end
