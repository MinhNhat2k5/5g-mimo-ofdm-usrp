function viTri = dongBo(rx, p)
% dongBo  Tìm vị trí khung trong tín hiệu thu bằng tương quan với preamble đã biết.
%   viTri = dongBo(rx, p)   viTri: chỉ số mẫu đầu tiên của slot (ngay sau preamble) trong rx
%   rx: [nMau x nRx]; nhiều anten thu thì cộng năng lượng tương quan của các anten.
pre = taoPreamble(p);
cp  = p.cpLen(2);
mau = pre(cp+1:end);                          % 512 mẫu [z; z], bỏ CP
% Tương quan chéo = lọc rx qua bộ lọc phối hợp (đảo ngược, liên hợp của mẫu).
% c(n) lớn nhất khi 512 mẫu kết thúc tại n trùng với [z; z] trong rx.
c = filter(flipud(conj(mau)), 1, rx);
nangLuong = sum(abs(c).^2, 2);
[~, nDinh] = max(nangLuong);
batDauZZ = nDinh - numel(mau) + 1;            % mẫu đầu của [z; z]
viTri = batDauZZ + numel(mau);                % slot bắt đầu ngay sau preamble
end
