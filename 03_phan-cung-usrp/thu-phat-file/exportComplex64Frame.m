function exportComplex64Frame(txWaveform, outFiles, targetFs, sourceFs)
% exportComplex64Frame - Chuẩn hóa biên độ 0.7, lặp 10 lần, đệm 0 và ghi file complex64.
%   exportComplex64Frame(txWaveform, {'05_du-lieu/iq-tho/tx.dat'}, p.fs_gnuradio, p.fs)

    if ischar(outFiles) || isstring(outFiles)
        outFiles = {char(outFiles)};
    end

    peakVal = max(abs(txWaveform), [], 'all');
    if peakVal > 0
        txNorm = (txWaveform / peakVal) * 0.7;
    else
        txNorm = txWaveform;
    end

    txRep = repmat(txNorm, 10, 1);
    txPadded = [txRep; zeros(size(txRep))];

    for k = 1:numel(outFiles)
        txResampled = resample_tx(txPadded(:, k), targetFs, sourceFs);
        write_complex64(outFiles{k}, txResampled);
    end
end
