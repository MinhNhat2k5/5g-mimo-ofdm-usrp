function tx = taoKhung(grid, p)
% taoKhung  Ghép preamble và slot OFDM thành khung phát, 1 hoặc nhiều anten (bước 2f).
%   tx = taoKhung(grid, p)   grid [nSC x nSym x nLop] -> tx [548+7680 x nLop]
% Vì sao preamble chỉ ở anten 1: đơn giản, dongBoCFO (2c, 2d) giữ nguyên, anten 2 chưa cần.
% Đo (bài tự thử 2): phát cả 2 anten thì CFO chính xác hơn (RMS 181 so với 272 Hz, TDL-C 10 dB)
% vì preamble mạnh thêm 3 dB; chưa đổi vì tổng công suất preamble sẽ khác SISO.
% Vì sao chia 1/sqrt(nLop): tổng công suất phát bằng SISO, để so BER SISO - MIMO công bằng.
nLop = size(grid, 3);
pre = taoPreamble(p);
tx = [pre, zeros(numel(pre), nLop-1);
      ofdmMod(grid, p) / sqrt(nLop)];
end
