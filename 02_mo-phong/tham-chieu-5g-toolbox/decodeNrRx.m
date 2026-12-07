function rxResult = decodeNrRx(rxSlot, p, txInfo, eqType)
% decodeNrRx - Giải điều chế OFDM, ước lượng kênh DMRS, cân bằng ZF/MMSE và tính BER/EVM.
%   rxResult = decodeNrRx(rxSlot, p, txInfo, eqType)
%   eqType: 'MMSE' (mặc định) hoặc 'ZF'

    if nargin < 4 || isempty(eqType)
        eqType = 'MMSE';
    end

    rxGridFull = nrOFDMDemodulate(p.carrier, rxSlot);
    rxGrid = rxGridFull(:, 1:p.symbolsPerSlot, :);

    [estH, noiseEst] = nrChannelEstimate(p.carrier, rxGrid, txInfo.dmrsInd, txInfo.dmrsSym);
    [rxPdsch, H_pdsch] = nrExtractResources(txInfo.pdschInd, rxGrid, estH);

    switch upper(char(eqType))
        case 'MMSE'
            eqSym = nrEqualizeMMSE(rxPdsch, H_pdsch, noiseEst);
            decodeNoise = max(noiseEst, 1e-10);
        case 'ZF'
            eqSym = nrEqualizeMMSE(rxPdsch, H_pdsch, 0);
            decodeNoise = 1e-6;
        otherwise
            error('decodeNrRx:UnsupportedEqualizer', 'Không hỗ trợ bộ cân bằng: %s', eqType);
    end

    rxLLR = nrPDSCHDecode(p.carrier, p.pdsch, eqSym, decodeNoise);
    rxBits = rxLLR{1} < 0;
    ber = biterr(txInfo.cw, rxBits) / length(txInfo.cw);

    evmMeasure = comm.EVM;
    rmsEVM = evmMeasure(txInfo.pdschSym, eqSym);

    rxResult.eqSym = eqSym;
    rxResult.rxBits = rxBits;
    rxResult.ber = ber;
    rxResult.evm = rmsEVM;
    rxResult.estH = estH;
    rxResult.noiseEst = noiseEst;
end
