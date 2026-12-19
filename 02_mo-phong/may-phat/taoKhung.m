function tx = taoKhung(grid, p)
% taoKhung  Ghép preamble và slot OFDM thành khung phát, 1 hoặc nhiều anten (bước 2f).
%   tx = taoKhung(grid, p)   grid [nSC x nSym x nLop] -> tx [548+7680 x nLop]
% p.preambleMoiAnten = false (mặc định, bước 2f): preamble chỉ ở anten 1.
% p.preambleMoiAnten = true  (bước 4b, hai bo thật): cùng một preamble ở mọi anten, mỗi anten
% cũng x 1/sqrt(nLop) nên tổng công suất preamble bằng SISO và mạnh ngang phần slot từng anten.
% Vì sao mặc định chỉ ở anten 1: đơn giản, dongBoCFO (2c, 2d) giữ nguyên, anten 2 chưa cần.
% Đo (bài tự thử 2): phát cả 2 anten thì CFO chính xác hơn (RMS 181 so với 272 Hz, TDL-C 10 dB)
% vì preamble mạnh thêm 3 dB; 2f giữ một anten để kết quả cũ không đổi.
% Vì sao chia 1/sqrt(nLop): tổng công suất phát bằng SISO, để so BER SISO - MIMO công bằng.
nLop = size(grid, 3);
pre = taoPreamble(p);
if p.preambleMoiAnten
    dauKhung = repmat(pre, 1, nLop) / sqrt(nLop);
else
    dauKhung = [pre, zeros(numel(pre), nLop-1)];
end
tx = [dauKhung;
      ofdmMod(grid, p) / sqrt(nLop)];
end
