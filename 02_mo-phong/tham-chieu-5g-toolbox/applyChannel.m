function [rxWaveform, timingOffset] = applyChannel(txWaveform, p, snrDb, channelType)
% applyChannel - Mô phỏng kênh truyền AWGN hoặc 3GPP TDL-C cho SISO/MIMO.
%   [rxWaveform, timingOffset] = applyChannel(txWaveform, p, snrDb, channelType)

    if nargin < 4 || isempty(channelType)
        channelType = 'awgn';
    end

    switch lower(char(channelType))
        case 'awgn'
            rxWaveform = awgn(txWaveform, snrDb, 'measured');
            timingOffset = 0;

        case 'tdl'
            channel = nrTDLChannel;
            channel.DelayProfile = 'TDL-C';
            channel.DelaySpread = 100e-9;
            channel.MaximumDopplerShift = 5;
            channel.NumTransmitAntennas = p.numLayers;
            channel.NumReceiveAntennas = p.numLayers;
            channel.SampleRate = p.fs;

            numAnt = size(txWaveform, 2);
            [rxFaded, pathGains] = channel([txWaveform; zeros(50, numAnt)]);
            rxWaveform = awgn(rxFaded, snrDb, 'measured');
            pathFilters = getPathFilters(channel);
            timingOffset = nrPerfectTimingEstimate(pathGains, pathFilters);

        otherwise
            error('applyChannel:UnsupportedChannel', 'Kênh không hỗ trợ: %s', channelType);
    end
end
