function tx_out = resample_tx(tx_in, targetFs, sourceFs)
% resample_tx - Đổi tốc độ lấy mẫu từ chuẩn NR (7.68 MS/s) lên tốc độ phần cứng.
%   targetFs mặc định 10e6 (GNU Radio), hoặc truyền p.fs_usrp (6.25e6 cho N210).
    if nargin < 2 || isempty(targetFs)
        targetFs = 10e6;
    end
    if nargin < 3 || isempty(sourceFs)
        sourceFs = 7.68e6;
    end
    [P, Q] = rat(targetFs / sourceFs);
    tx_out = resample(tx_in, P, Q);
end
