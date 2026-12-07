function p = nrParams5G(varargin)
% nrParams5G - Tham số hệ thống 5G NR MIMO-OFDM dùng 5G Toolbox (bản đối chiếu của Thành).
% Đặt tên nrParams5G để không trùng với 02_mo-phong/tham-so/nrParams.m của nhóm.
%   - Numerology mu = 0 (SCS = 15 kHz)
%   - NSizeGrid = 24 PRB (24 * 12 = 288 subcarriers, ~4.3 MHz)
%   - NFFT = 512, Normal CP, 14 OFDM symbols/slot
%   - Sample rate chuẩn NR = 7.68 MS/s; USRP N210 = 6.25 MS/s (100e6/16)
%     (hoặc 10 MS/s nếu dùng luồng GNU Radio)
%   - Điều chế mặc định: 'QPSK' (hỗ trợ '16QAM')
%   - DMRS Type 1, comb-2, 2 port trực giao cho 2 layer
%
% Cách dùng:
%   p = nrParams5G();
%   p = nrParams5G('NumLayers', 2, 'Modulation', '16QAM');

    parser = inputParser;
    addParameter(parser, 'NumLayers', 1, @(x) isnumeric(x) && ismember(x, [1 2]));
    addParameter(parser, 'Modulation', 'QPSK', @(x) ischar(x) || isstring(x));
    addParameter(parser, 'NSizeGrid', 24, @(x) isnumeric(x) && x > 0);
    addParameter(parser, 'CarrierFreq', 2.45e9, @(x) isnumeric(x) && x > 0);
    addParameter(parser, 'UsrpSampleRate', 100e6 / 16, @(x) isnumeric(x) && x > 0);
    addParameter(parser, 'GnuRadioSampleRate', 10e6, @(x) isnumeric(x) && x > 0);
    parse(parser, varargin{:});
    opts = parser.Results;

    % Tham số vật lý cơ bản (theo docs/plan.md)
    p.mu = 0;                               % Numerology 0
    p.scs = 15e3;                           % Subcarrier spacing (Hz)
    p.scs_kHz = 15;                         % SCS (kHz) cho 5G Toolbox
    p.NSizeGrid = opts.NSizeGrid;           % 24 PRB -> 288 subcarriers
    p.NscUsed = p.NSizeGrid * 12;           % 288 subcarriers
    p.Nfft = 512;                           % FFT size
    p.symbolsPerSlot = 14;                  % Normal CP: 14 symbol/slot
    p.fs = p.Nfft * p.scs;                  % 7.68e6 Hz (chuẩn NR)
    p.fs_usrp = opts.UsrpSampleRate;        % 6.25e6 Hz (100 MHz / 16 trên N210)
    p.fs_gnuradio = opts.GnuRadioSampleRate;% 10e6 Hz (nếu chạy qua GNU Radio)
    p.fc = opts.CarrierFreq;                % 2.45 GHz (hoặc 915 MHz)
    p.numLayers = opts.NumLayers;           % 1 (SISO) hoặc 2 (MIMO 2x2)
    p.modulation = char(opts.Modulation);   % 'QPSK' hoặc '16QAM'
    p.bitsPerSymbol = bitsPerModSymbol(p.modulation);

    % Cấu hình 5G Toolbox (nrCarrierConfig & nrPDSCHConfig)
    carrier = nrCarrierConfig;
    carrier.SubcarrierSpacing = p.scs_kHz;
    carrier.NSizeGrid = p.NSizeGrid;
    carrier.CyclicPrefix = 'normal';

    pdsch = nrPDSCHConfig;
    pdsch.PRBSet = 0:(p.NSizeGrid - 1);
    pdsch.Modulation = p.modulation;
    pdsch.NumLayers = p.numLayers;
    pdsch.DMRS.DMRSConfigurationType = 1;
    pdsch.DMRS.DMRSTypeAPosition = 2;
    if p.numLayers > 1
        % Tránh nhiễu chéo giữa 2 port DMRS (comb-2, 2 CDM groups)
        pdsch.DMRS.NumCDMGroupsWithoutData = 2;
    else
        pdsch.DMRS.NumCDMGroupsWithoutData = 1;
    end

    ofdmInfo = nrOFDMInfo(carrier);
    p.carrier = carrier;
    p.pdsch = pdsch;
    p.ofdmInfo = ofdmInfo;
    p.slotLength = sum(ofdmInfo.SymbolLengths); % 7680 mẫu ở 7.68 MS/s
    p.cpLen = ofdmInfo.CyclicPrefixLengths(2);  % 36 mẫu cho symbol thường
end

function bps = bitsPerModSymbol(modName)
    switch upper(char(modName))
        case 'QPSK'
            bps = 2;
        case '16QAM'
            bps = 4;
        case '64QAM'
            bps = 6;
        otherwise
            error('nrParams5G:UnsupportedModulation', 'Chưa hỗ trợ điều chế: %s', modName);
    end
end
