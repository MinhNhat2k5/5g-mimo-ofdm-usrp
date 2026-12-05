function slot = catKhung(rx, viTri, p)
% catKhung  Cắt đúng 1 slot (7680 mẫu) từ tín hiệu thu, bắt đầu tại viTri.
%   slot = catKhung(rx, viTri, p)   rx: [nMau x nRx]
% Nếu bản ghi không đủ dài (khung nằm sát cuối bản ghi) thì đệm 0, để ofdmDemod không lỗi chỉ số.
nMau = p.nSym*p.Nfft + sum(p.cpLen);
cuoi = min(viTri + nMau - 1, size(rx, 1));
slot = rx(viTri:cuoi, :);
slot = [slot; zeros(nMau - size(slot, 1), size(rx, 2))];
end
