function snrdB = doSNR(slot, p)
% doSNR  Đo SNR mỗi ô của từng anten thu, ngay trên slot đã cắt (bước 4d).
%   snrdB = doSNR(slot, p)   slot [7680 x nRx] -> snrdB [nRx x 1]
% Vì sao đo nhiễu ở ô trống: ngoài 288 ô có tín hiệu, các ô FFT khác chỉ chứa nhiễu, nên đo được
% cả khi không biết bit phát. Bỏ 9 ô sát mép băng (145-153) để tránh tín hiệu rò sang khi CFO còn dư.
% Trên bo, bộ lọc CIC làm nhiễu ở xa tâm nhỏ hơn ở giữa băng, nên số đo này cao hơn thật.
xa = 154:190;                                     % khoảng cách tới ô DC
q = p;
q.scIdx = [1 + xa, p.Nfft + 1 - xa].';            % hai phía của băng tín hiệu
q.nSC = numel(q.scIdx);
nhieu = mean(abs(ofdmDemod(slot, q)).^2, [1 2]);  % [1 x 1 x nRx]

% Tín hiệu + nhiễu: chỉ lấy ô dữ liệu, vì symbol DMRS để trống một nửa số ô.
Y = reshape(ofdmDemod(slot, p), [], size(slot, 2));
tong = mean(abs(Y(p.idxData(:, 1), :)).^2, 1);
snrdB = 10*log10(max(tong(:) - nhieu(:), eps) ./ max(nhieu(:), eps));   % eps: tránh log(0)
end
