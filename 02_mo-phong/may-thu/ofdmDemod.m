function grid = ofdmDemod(rx, p)
% ofdmDemod  Mẫu IQ -> lưới tài nguyên nSC x nSym (bỏ CP + FFT). Ngược với ofdmMod.
% Giả sử rx bắt đầu đúng ở mẫu đầu slot (bước 2 sẽ thêm khối đồng bộ để tìm điểm này).
%   rx [nMau x nRx] -> grid [nSC x nSym x nRx] (MIMO bước 2f: mỗi anten thu một lưới).
if ~isvector(rx)
    grid = zeros(p.nSC, p.nSym, size(rx, 2));
    for r = 1:size(rx, 2), grid(:, :, r) = ofdmDemod(rx(:, r), p); end
    return
end
rx = rx(:);
grid = zeros(p.nSC, p.nSym);
dau = 0;
for l = 1:p.nSym
    dau = dau + p.cpLen(l);                 % bỏ CP
    lui = 0; if isfield(p, 'luiFFT'), lui = p.luiFFT; end
    s = rx(dau+1-lui : dau+p.Nfft-lui);     % đọc sớm lui mẫu (nằm trong CP)
    X = fft(s) / sqrt(p.Nfft);              % cùng hệ số với ofdmMod để khử nhau
    grid(:, l) = X(p.scIdx);                % chỉ lấy ô chở dữ liệu
    dau = dau + p.Nfft;
end
end
