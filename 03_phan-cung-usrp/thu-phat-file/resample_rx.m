function rx_out = resample_rx(rx_in, sourceFs, targetFs)
% resample_rx - Đổi tốc độ lấy mẫu từ phần cứng về chuẩn NR (7.68 MS/s).
%   sourceFs mặc định 10e6 (GNU Radio), hoặc truyền p.fs_usrp (6.25e6 cho N210).
    if nargin < 2 || isempty(sourceFs)
        sourceFs = 10e6;
    end
    if nargin < 3 || isempty(targetFs)
        targetFs = 7.68e6;
    end
    [P, Q] = rat(targetFs / sourceFs);
    rx_out = resample(rx_in, P, Q);
end
