function H = dapUngTanSo(tt, p)
% dapUngTanSo  Đáp ứng tần số THẬT của kênh trên lưới (dùng làm "perfect CSI" để so sánh).
%   H = dapUngTanSo(tt, p)   tt: thông tin kênh do kenhTruyen trả về (đáp ứng xung tt.cir)
%   H : [nSC x nSym] (SISO)
% Máy thu thật không biết H này; chỉ mô phỏng mới có. Dùng để đo ước lượng LS mất bao nhiêu.
n = (0:size(tt.cir,1)-1).' + tt.n0 + p.luiFFT;            % chỉ số tap, tính cả việc lùi cửa sổ FFT
E = exp(-1j*2*pi*(p.scIdx-1) * n.' / p.Nfft);            % DFT tại đúng 288 ô FFT dùng
H = repmat(E * tt.cir(:,1,1), 1, p.nSym);                % kênh tĩnh trong slot
end
