function x = ofdmMod(grid, p)
% ofdmMod  Lưới tài nguyên -> mẫu IQ miền thời gian (IFFT + thêm CP), từng symbol.
%   grid [nSC x nSym x nLop] -> x [nMau x nLop] (MIMO bước 2f: mỗi anten một cột).
if size(grid, 3) > 1
    % Mỗi anten điều chế lưới của lớp mình, độc lập, nên gọi lại chính hàm cho từng lớp.
    x = zeros(p.nSym*p.Nfft + sum(p.cpLen), size(grid, 3));
    for i = 1:size(grid, 3), x(:, i) = ofdmMod(grid(:, :, i), p); end
    return
end
x = zeros(p.nSym*p.Nfft + sum(p.cpLen), 1);
dau = 0;
for l = 1:p.nSym
    % 1. Đặt 288 sóng mang con vào đúng ô FFT, các ô khác = 0 (dải bảo vệ + DC).
    X = zeros(p.Nfft, 1);
    X(p.scIdx) = grid(:, l);

    % 2. IFFT. Nhân sqrt(Nfft) để biến đổi là unitary: năng lượng giữ nguyên.
    s = ifft(X) * sqrt(p.Nfft);

    % 3. CP = chép đoạn cuối lên đầu, làm vùng đệm chống tiếng vọng đa đường.
    cp = p.cpLen(l);
    x(dau+1 : dau+cp+p.Nfft) = [s(end-cp+1:end); s];
    dau = dau + cp + p.Nfft;
end
end
